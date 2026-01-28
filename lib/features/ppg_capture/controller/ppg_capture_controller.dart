import 'dart:async';
import 'dart:io';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_reactive_ble/flutter_reactive_ble.dart';
import 'package:share_plus/share_plus.dart';

import '../data/ble_service.dart';
import '../data/csv_recorder.dart';
import '../domain/ppg_aggregator.dart';
import '../drivers/ppg_device_driver.dart';
import '../models/capture_status.dart';

/// Controller genérico para captura PPG.
///
/// Rol en la arquitectura:
/// - Está entre la UI (frontend) y el "backend" BLE (hardware).
/// - Expone Streams para que la UI reaccione sin conocer detalles BLE.
/// - Encapsula lógica de conexión, validación de stream y escritura CSV.
///
/// Se apoya en un `PpgDeviceDriver` para:
/// - obtener el stream raw (READ o NOTIFY)
/// - decodificar bytes a samples
/// - decidir si requiere agregación (solapes) o no
///
/// La UI solo consume:
/// - `status$` (Stream de estado)
/// - `spots$` (Stream de puntos para el gráfico)
/// y llama:
/// - start/resync/stop/share
class PpgCaptureController {
  // ===== configuración común =====
  final int pollMs;
  final int readTimeoutSeconds;

  final int recordSeconds;
  final int maxConsecutiveMisses;
  final int maxSameRaw;

  final int primeMaxTries;
  final int primeIntervalMs;

  final double dt;
  final double windowSeconds;

  // ===== dependencias =====
  final BleService ble;
  final CsvRecorder recorder;

  /// Driver actual (Pinetime hoy, otros mañana).
  final PpgDeviceDriver driver;

  /// Agregador opcional (solo si driver.needsAggregation==true).
  /// Se usa PpgAggregator para PineTime (solapes).
  final PpgAggregator? aggregator;

  PpgCaptureController({
    required this.ble,
    required this.recorder,
    required this.driver,
    this.aggregator,
    this.pollMs = 2000,
    this.readTimeoutSeconds = 3,
    this.recordSeconds = 90,
    this.maxConsecutiveMisses = 4,
    this.maxSameRaw = 3,
    this.primeMaxTries = 20,
    this.primeIntervalMs = 200,
    this.dt = 0.05,
    this.windowSeconds = 30,
  });

  // ===== streams =====
  // StreamController.broadcast permite múltiples listeners.
  // UI + otros consumidores pueden escuchar a la vez.
  final _statusCtrl = StreamController<CaptureStatus>.broadcast();
  final _spotsCtrl = StreamController<List<FlSpot>>.broadcast();

  // En Dart se usan getters para exponer propiedades calculadas/privadas.
  Stream<CaptureStatus> get status$ => _statusCtrl.stream;
  Stream<List<FlSpot>> get spots$ => _spotsCtrl.stream;

  CaptureStatus _status = CaptureStatus.initial(driverName: 'Unknown');

  // ===== conexión BLE =====
  String? _deviceId;
  StreamSubscription<ConnectionStateUpdate>? _connSub;
  StreamSubscription<List<int>>? _rawSub;

  // ===== loop / estado =====
  bool _running = false;
  bool _reading = false; // evita reads concurrentes (importante en Android)

  DateTime? _firstValidWall;
  DateTime? _lastReadWall;
  DateTime? _lastValidWall;

  int _misses = 0;
  int _sameRaw = 0;
  List<int>? _lastRaw;

  // Para incremental:
  int _prevLen = 0; // para agregado
  double _t = 0.0;
  final List<FlSpot> _spots = [];

  String? _csvPath;

  void _emitStatus(CaptureStatus s) {
    _status = s;
    _statusCtrl.add(_status);
  }

  void _emitSpots() {
    _spotsCtrl.add(List<FlSpot>.from(_spots));
  }

  // ===== API pública =====

  Future<void> start({required String deviceId}) async {
    _deviceId = deviceId;

    await _rawSub?.cancel();
    await _connSub?.cancel();

    _resetSession();

    _emitStatus(
      _status.copyWith(
        phase: CapturePhase.connecting,
        driverName: driver.name,
        error: null,
        csvPath: null,
      ),
    );

    // `connect` devuelve un Stream de estados (connected/disconnected).
    // `listen` usa un callback async porque al conectar se inicia lógica extra.
    _connSub = ble
        .connect(deviceId)
        .listen(
          (u) async {
            if (u.connectionState == DeviceConnectionState.connected) {
              await _onConnected();
            } else if (u.connectionState ==
                DeviceConnectionState.disconnected) {
              _running = false;
              await _rawSub?.cancel();
              _emitStatus(_status.copyWith(phase: CapturePhase.disconnected));
            }
          },
          onError: (e) {
            _emitStatus(
              _status.copyWith(
                phase: CapturePhase.error,
                error: 'Error conexión: $e',
              ),
            );
          },
        );
  }

  Future<void> resync() async {
    // Cancela y borra temporal para evitar datasets incompletos.
    _running = false;
    await _rawSub?.cancel();
    await recorder.abort(deleteFile: true);

    _resetSession();

    if (_deviceId != null) {
      await _onConnected(forcePriming: true);
    }
  }

  Future<void> stop({bool abortAndDelete = true}) async {
    _running = false;
    await _rawSub?.cancel();
    await _connSub?.cancel();

    if (abortAndDelete) {
      await recorder.abort(deleteFile: true);
    } else {
      await recorder.abort(deleteFile: false);
    }

    _emitStatus(_status.copyWith(phase: CapturePhase.disconnected));
  }

  Future<void> shareCsvIfAvailable() async {
    final path = _csvPath;
    if (path == null) return;
    final f = File(path);
    if (!await f.exists()) return;

    // share_plus comparte archivos con el sistema operativo.
    await Share.shareXFiles([XFile(path)], text: 'PPG CSV');
  }

  Future<void> dispose() async {
    _running = false;
    await _rawSub?.cancel();
    await _connSub?.cancel();
    await recorder.abort(deleteFile: false);

    await _statusCtrl.close();
    await _spotsCtrl.close();
  }

  // ===== Internos =====

  void _resetSession() {
    _running = false;
    _reading = false;

    _firstValidWall = null;
    _lastReadWall = null;
    _lastValidWall = null;

    _misses = 0;
    _sameRaw = 0;
    _lastRaw = null;

    _prevLen = 0;
    _t = 0.0;
    _spots.clear();

    _csvPath = null;

    aggregator?.reset();

    _status = CaptureStatus.initial(driverName: driver.name);
  }

  Future<void> _onConnected({bool forcePriming = false}) async {
    _emitStatus(
      _status.copyWith(
        phase: CapturePhase.priming,
        error: null,
        lastReadWall: _lastReadWall,
        lastValidWall: _lastValidWall,
        misses: 0,
        sameRaw: 0,
      ),
    );

    // Priming: se ejecuta siempre (o cuando se fuerce resync),
    // porque es útil para READ y también para NOTIFY cuando el stream está “frío”.
    final ok = await driver.prime(
      ble: ble,
      deviceId: _deviceId!,
      pollMs: pollMs,
      primeMaxTries: primeMaxTries,
      primeIntervalMs: primeIntervalMs,
      readOnceWithTimeout: _readOnceWithTimeout,
    );

    if (!ok) {
      _emitStatus(
        _status.copyWith(
          phase: CapturePhase.error,
          error:
              'No fue posible enganchar el stream. Verifica el sensor y usa Re-sincronizar.',
          lastReadWall: _lastReadWall,
          lastValidWall: _lastValidWall,
        ),
      );
      return;
    }

    // Listo para escuchar data.
    _emitStatus(
      _status.copyWith(
        phase: CapturePhase.waitingFirstData,
        error: null,
        lastReadWall: _lastReadWall,
        lastValidWall: _lastValidWall,
      ),
    );

    _startRawStream();
  }

  Future<List<int>> _readOnceWithTimeout() async {
    // Algunas implementaciones de prime hacen reads rápidos.
    // Para NOTIFY, esto puede no usarse, pero se deja disponible.
    if (driver.usesNotify) {
      // No hay “read once” en notify puro. Se intenta un read igual (si el device lo soporta),
      // o se fuerza a fallar. Para PineTime (READ) sí se usa.
      final raw = await ble.readChar(
        deviceId: _deviceId!,
        serviceId: driver.serviceUuid,
        characteristicId: driver.characteristicUuid,
      );
      _lastReadWall = DateTime.now();
      return raw;
    }

    // READ driver
    final readFuture = ble.readChar(
      deviceId: _deviceId!,
      serviceId: driver.serviceUuid,
      characteristicId: driver.characteristicUuid,
    );

    final timeoutFuture = Future<List<int>>.delayed(
      Duration(seconds: readTimeoutSeconds),
      () => throw TimeoutException('BLE read timeout (${readTimeoutSeconds}s)'),
    );

    final raw = await Future.any([readFuture, timeoutFuture]);
    _lastReadWall = DateTime.now();
    return raw;
  }

  void _startRawStream() async {
    await _rawSub?.cancel();
    _running = true;

    // Para READ: rawStream es un async* loop.
    // Para NOTIFY: rawStream es la suscripción al characteristic.
    final raw$ = driver.rawStream(
      ble: ble,
      deviceId: _deviceId!,
      pollMs: pollMs,
    );

    _rawSub = raw$.listen(
      (raw) async {
        // Se procesa cada paquete (raw) aquí.
        await _handleRaw(raw);
      },
      onError: (e) async {
        _misses++;
        if (_firstValidWall != null && _misses >= maxConsecutiveMisses) {
          await _abortWithError(
            'No está llegando info (errores/misses=$_misses).',
          );
        } else {
          _emitStatus(
            _status.copyWith(
              phase: _status.phase == CapturePhase.disconnected
                  ? CapturePhase.error
                  : _status.phase,
              error: 'Error stream: $e',
              misses: _misses,
              sameRaw: _sameRaw,
              lastReadWall: _lastReadWall,
              lastValidWall: _lastValidWall,
            ),
          );
        }
      },
      cancelOnError: false,
    );
  }

  Future<void> _handleRaw(List<int> raw) async {
    if (!_running) return;

    // Para drivers READ, es común que “lleguen” raw repetidos si algo se congela.
    // Para drivers NOTIFY también puede pasar si el firmware repite.
    _lastReadWall = DateTime.now();

    // Paquete inválido:
    if (raw.length < driver.minPayloadBytes) {
      _misses++;
      if (_firstValidWall != null && _misses >= maxConsecutiveMisses) {
        await _abortWithError('No está llegando info (misses=$_misses).');
      }
      return;
    }

    // Paquete válido:
    _lastValidWall = DateTime.now();
    _misses = 0;

    // Detectar stream "pegado": mismos bytes repetidos.
    if (_lastRaw != null && _sameBytes(_lastRaw!, raw)) {
      _sameRaw++;
    } else {
      _sameRaw = 0;
      _lastRaw = raw;
    }

    if (_sameRaw >= maxSameRaw) {
      await _abortWithError(
        'Stream pegado (paquete repetido). Usa Re-sincronizar.',
      );
      return;
    }

    // Primer dato válido => inicia grabación.
    if (_firstValidWall == null) {
      await recorder.startTemp(prefix: 'ppg');
      _firstValidWall = DateTime.now();
      _emitStatus(
        _status.copyWith(
          phase: CapturePhase.recording,
          error: null,
          remainingSeconds: recordSeconds,
          misses: _misses,
          sameRaw: _sameRaw,
          lastReadWall: _lastReadWall,
          lastValidWall: _lastValidWall,
        ),
      );
    }

    // Chequeo de tiempo (90s) por wall clock.
    final elapsed = DateTime.now().difference(_firstValidWall!).inSeconds;
    final remaining = (recordSeconds - elapsed).clamp(0, recordSeconds);

    if (elapsed >= recordSeconds) {
      await _completeAndCommit();
      return;
    }

    // Emitir estado actualizado (contador + métricas).
    _emitStatus(
      _status.copyWith(
        phase: CapturePhase.recording,
        error: null,
        remainingSeconds: remaining,
        misses: _misses,
        sameRaw: _sameRaw,
        lastReadWall: _lastReadWall,
        lastValidWall: _lastValidWall,
      ),
    );

    // Decodificación específica del dispositivo:
    final decodedSamples = driver.decodeSamples(raw);

    // Obtención de "segmento nuevo":
    List<int> newSegment;

    if (driver.needsAggregation) {
      final agg = aggregator!.push(decodedSamples);

      // safetyTail del driver (PineTime=10) para evitar cola inestable.
      final safeEnd = agg.length - driver.safetyTail;
      if (safeEnd <= 0) return;

      final start = _prevLen.clamp(0, safeEnd);
      final end = safeEnd;
      if (end <= start) return;

      newSegment = agg.sublist(start, end);
      _prevLen = end;
    } else {
      // Dispositivos sin solape:
      // el payload ya es "nuevo" y se trata como segmento incremental.
      newSegment = decodedSamples;
    }

    // CSV incremental:
    final t0 = DateTime.now().millisecondsSinceEpoch / 1000.0;
    await recorder.writeSegment(t0: t0, dt: dt, values: newSegment);

    // Gráfica:
    for (final v in newSegment) {
      _spots.add(FlSpot(_t, v.toDouble()));
      _t += dt;
    }

    // Ventana:
    final minKeepX = _t - windowSeconds;
    while (_spots.isNotEmpty && _spots.first.x < minKeepX) {
      _spots.removeAt(0);
    }
    _emitSpots();
  }

  Future<void> _completeAndCommit() async {
    _running = false;
    await _rawSub?.cancel();

    _csvPath = await recorder.commit();

    _emitStatus(
      _status.copyWith(
        phase: CapturePhase.completed,
        error: null,
        remainingSeconds: 0,
        csvPath: _csvPath,
        misses: _misses,
        sameRaw: _sameRaw,
        lastReadWall: _lastReadWall,
        lastValidWall: _lastValidWall,
      ),
    );
  }

  Future<void> _abortWithError(String reason) async {
    _running = false;
    await _rawSub?.cancel();
    await recorder.abort(deleteFile: true);

    _csvPath = null;

    _emitStatus(
      _status.copyWith(
        phase: CapturePhase.error,
        error: reason,
        csvPath: null,
        misses: _misses,
        sameRaw: _sameRaw,
        lastReadWall: _lastReadWall,
        lastValidWall: _lastValidWall,
      ),
    );
  }

  bool _sameBytes(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
