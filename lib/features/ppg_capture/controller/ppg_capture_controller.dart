import 'dart:async'; // Importa una biblioteca/paquete con la sintaxis `import` de Dart, haciendo disponibles sus símbolos en este archivo.
import 'dart:io'; // Importa una biblioteca/paquete con la sintaxis `import` de Dart, haciendo disponibles sus símbolos en este archivo.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
import 'package:fl_chart/fl_chart.dart'; // Importa una biblioteca/paquete con la sintaxis `import` de Dart, haciendo disponibles sus símbolos en este archivo.
import 'package:flutter_reactive_ble/flutter_reactive_ble.dart'; // Importa una biblioteca/paquete con la sintaxis `import` de Dart, haciendo disponibles sus símbolos en este archivo.
import 'package:share_plus/share_plus.dart'; // Importa una biblioteca/paquete con la sintaxis `import` de Dart, haciendo disponibles sus símbolos en este archivo.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
import '../data/ble_service.dart'; // Importa una biblioteca/paquete con la sintaxis `import` de Dart, haciendo disponibles sus símbolos en este archivo.
import '../data/csv_recorder.dart'; // Importa una biblioteca/paquete con la sintaxis `import` de Dart, haciendo disponibles sus símbolos en este archivo.
import '../domain/ppg_aggregator.dart'; // Importa una biblioteca/paquete con la sintaxis `import` de Dart, haciendo disponibles sus símbolos en este archivo.
import '../drivers/ppg_device_driver.dart'; // Importa una biblioteca/paquete con la sintaxis `import` de Dart, haciendo disponibles sus símbolos en este archivo.
import '../models/capture_status.dart'; // Importa una biblioteca/paquete con la sintaxis `import` de Dart, haciendo disponibles sus símbolos en este archivo.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
/// Controller genérico para captura PPG. // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
/// Se apoya en un `PpgDeviceDriver` para: // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
/// - obtener el stream raw (READ o NOTIFY) // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
/// - decodificar bytes a samples // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
/// - decidir si requiere agregación (solapes) o no // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
/// // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
/// La UI solo consume: // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
/// - `status$` // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
/// - `spots$` // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
/// y llama: // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
/// - start/resync/stop/share // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
class PpgCaptureController { // Declara una clase con la palabra clave `class`; en Dart define un tipo de objeto y su comportamiento.
  // ===== configuración común ===== // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
  final int pollMs; // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
  final int readTimeoutSeconds; // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  final int recordSeconds; // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
  final int maxConsecutiveMisses; // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
  final int maxSameRaw; // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  final int primeMaxTries; // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
  final int primeIntervalMs; // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  final double dt; // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
  final double windowSeconds; // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  // ===== dependencias ===== // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
  final BleService ble; // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
  final CsvRecorder recorder; // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  /// Driver actual (Pinetime hoy, otros mañana). // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
  final PpgDeviceDriver driver; // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  /// Agregador opcional (solo si driver.needsAggregation==true). // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
  /// Se usa PpgAggregator para PineTime (solapes). // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
  final PpgAggregator? aggregator; // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  PpgCaptureController({ // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
    required this.ble, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
    required this.recorder, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
    required this.driver, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
    this.aggregator, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
    this.pollMs = 2000, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
    this.readTimeoutSeconds = 3, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
    this.recordSeconds = 90, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
    this.maxConsecutiveMisses = 4, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
    this.maxSameRaw = 3, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
    this.primeMaxTries = 20, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
    this.primeIntervalMs = 200, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
    this.dt = 0.05, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
    this.windowSeconds = 30, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
  }); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  // ===== streams ===== // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
  final _statusCtrl = StreamController<CaptureStatus>.broadcast(); // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
  final _spotsCtrl = StreamController<List<FlSpot>>.broadcast(); // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  Stream<CaptureStatus> get status$ => _statusCtrl.stream; // Usa la sintaxis de función flecha `=>` en Dart para expresar un retorno en una sola expresión.
  Stream<List<FlSpot>> get spots$ => _spotsCtrl.stream; // Usa la sintaxis de función flecha `=>` en Dart para expresar un retorno en una sola expresión.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  CaptureStatus _status = CaptureStatus.initial(driverName: 'Unknown'); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  // ===== conexión BLE ===== // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
  String? _deviceId; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
  StreamSubscription<ConnectionStateUpdate>? _connSub; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
  StreamSubscription<List<int>>? _rawSub; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  // ===== loop / estado ===== // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
  bool _running = false; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
  bool _reading = false; // evita reads concurrentes (importante en Android) // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  DateTime? _firstValidWall; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
  DateTime? _lastReadWall; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
  DateTime? _lastValidWall; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  int _misses = 0; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
  int _sameRaw = 0; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
  List<int>? _lastRaw; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  // Para incremental: // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
  int _prevLen = 0; // para agregado // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
  double _t = 0.0; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
  final List<FlSpot> _spots = []; // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  String? _csvPath; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  void _emitStatus(CaptureStatus s) { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
    _status = s; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
    _statusCtrl.add(_status); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
  } // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  void _emitSpots() { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
    _spotsCtrl.add(List<FlSpot>.from(_spots)); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
  } // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  // ===== API pública ===== // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  Future<void> start({required String deviceId}) async { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
    _deviceId = deviceId; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
    await _rawSub?.cancel(); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
    await _connSub?.cancel(); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
    _resetSession(); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
    _emitStatus( // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
      _status.copyWith( // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
        phase: CapturePhase.connecting, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
        driverName: driver.name, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
        error: null, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
        csvPath: null, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
      ), // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
    ); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
    _connSub = ble // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
        .connect(deviceId) // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
        .listen( // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
          (u) async { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
            if (u.connectionState == DeviceConnectionState.connected) { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
              await _onConnected(); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
            } else if (u.connectionState == // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
                DeviceConnectionState.disconnected) { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
              _running = false; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
              await _rawSub?.cancel(); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
              _emitStatus(_status.copyWith(phase: CapturePhase.disconnected)); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
            } // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
          }, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
          onError: (e) { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
            _emitStatus( // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
              _status.copyWith( // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
                phase: CapturePhase.error, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
                error: 'Error conexión: $e', // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
              ), // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
            ); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
          }, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
        ); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
  } // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  Future<void> resync() async { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
    // Cancela y borra temporal para evitar datasets incompletos. // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
    _running = false; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
    await _rawSub?.cancel(); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
    await recorder.abort(deleteFile: true); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
    _resetSession(); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
    if (_deviceId != null) { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
      await _onConnected(forcePriming: true); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
    } // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
  } // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  Future<void> stop({bool abortAndDelete = true}) async { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
    _running = false; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
    await _rawSub?.cancel(); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
    await _connSub?.cancel(); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
    if (abortAndDelete) { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
      await recorder.abort(deleteFile: true); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
    } else { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
      await recorder.abort(deleteFile: false); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
    } // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
    _emitStatus(_status.copyWith(phase: CapturePhase.disconnected)); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
  } // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  Future<void> shareCsvIfAvailable() async { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
    final path = _csvPath; // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
    if (path == null) return; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
    final f = File(path); // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
    if (!await f.exists()) return; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
    await Share.shareXFiles([XFile(path)], text: 'PPG CSV'); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
  } // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  Future<void> dispose() async { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
    _running = false; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
    await _rawSub?.cancel(); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
    await _connSub?.cancel(); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
    await recorder.abort(deleteFile: false); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
    await _statusCtrl.close(); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
    await _spotsCtrl.close(); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
  } // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  // ===== Internos ===== // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  void _resetSession() { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
    _running = false; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
    _reading = false; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
    _firstValidWall = null; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
    _lastReadWall = null; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
    _lastValidWall = null; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
    _misses = 0; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
    _sameRaw = 0; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
    _lastRaw = null; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
    _prevLen = 0; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
    _t = 0.0; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
    _spots.clear(); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
    _csvPath = null; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
    aggregator?.reset(); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
    _status = CaptureStatus.initial(driverName: driver.name); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
  } // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  Future<void> _onConnected({bool forcePriming = false}) async { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
    _emitStatus( // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
      _status.copyWith( // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
        phase: CapturePhase.priming, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
        error: null, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
        lastReadWall: _lastReadWall, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
        lastValidWall: _lastValidWall, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
        misses: 0, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
        sameRaw: 0, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
      ), // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
    ); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
    // Priming: se ejecuta siempre (o cuando se fuerce resync), // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
    // porque es útil para READ y también para NOTIFY cuando el stream está “frío”. // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
    final ok = await driver.prime( // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
      ble: ble, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
      deviceId: _deviceId!, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
      pollMs: pollMs, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
      primeMaxTries: primeMaxTries, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
      primeIntervalMs: primeIntervalMs, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
      readOnceWithTimeout: _readOnceWithTimeout, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
    ); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
    if (!ok) { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
      _emitStatus( // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
        _status.copyWith( // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
          phase: CapturePhase.error, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
          error: // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
              'No fue posible enganchar el stream. Verifica el sensor y usa Re-sincronizar.', // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
          lastReadWall: _lastReadWall, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
          lastValidWall: _lastValidWall, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
        ), // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
      ); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
      return; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
    } // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
    // Listo para escuchar data. // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
    _emitStatus( // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
      _status.copyWith( // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
        phase: CapturePhase.waitingFirstData, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
        error: null, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
        lastReadWall: _lastReadWall, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
        lastValidWall: _lastValidWall, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
      ), // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
    ); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
    _startRawStream(); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
  } // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  Future<List<int>> _readOnceWithTimeout() async { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
    // Algunas implementaciones de prime hacen reads rápidos. // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
    // Para NOTIFY, esto puede no usarse, pero se deja disponible. // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
    if (driver.usesNotify) { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
      // No hay “read once” en notify puro. Se intenta un read igual (si el device lo soporta), // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
      // o se fuerza a fallar. Para PineTime (READ) sí se usa. // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
      final raw = await ble.readChar( // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
        deviceId: _deviceId!, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
        serviceId: driver.serviceUuid, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
        characteristicId: driver.characteristicUuid, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
      ); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
      _lastReadWall = DateTime.now(); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
      return raw; // Devuelve un valor desde una función con `return`, finalizando su ejecución.
    } // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
    // READ driver // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
    final readFuture = ble.readChar( // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
      deviceId: _deviceId!, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
      serviceId: driver.serviceUuid, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
      characteristicId: driver.characteristicUuid, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
    ); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
    final timeoutFuture = Future<List<int>>.delayed( // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
      Duration(seconds: readTimeoutSeconds), // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
      () => throw TimeoutException('BLE read timeout (${readTimeoutSeconds}s)'), // Usa la sintaxis de función flecha `=>` en Dart para expresar un retorno en una sola expresión.
    ); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
    final raw = await Future.any([readFuture, timeoutFuture]); // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
    _lastReadWall = DateTime.now(); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
    return raw; // Devuelve un valor desde una función con `return`, finalizando su ejecución.
  } // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  void _startRawStream() async { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
    await _rawSub?.cancel(); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
    _running = true; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
    // Para READ: rawStream es un async* loop. // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
    // Para NOTIFY: rawStream es la suscripción al characteristic. // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
    final raw$ = driver.rawStream( // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
      ble: ble, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
      deviceId: _deviceId!, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
      pollMs: pollMs, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
    ); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
    _rawSub = raw$.listen( // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
      (raw) async { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
        // Se procesa cada paquete (raw) aquí. // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
        await _handleRaw(raw); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
      }, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
      onError: (e) async { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
        _misses++; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
        if (_firstValidWall != null && _misses >= maxConsecutiveMisses) { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
          await _abortWithError( // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
            'No está llegando info (errores/misses=$_misses).', // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
          ); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
        } else { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
          _emitStatus( // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
            _status.copyWith( // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
              phase: _status.phase == CapturePhase.disconnected // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
                  ? CapturePhase.error // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
                  : _status.phase, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
              error: 'Error stream: $e', // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
              misses: _misses, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
              sameRaw: _sameRaw, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
              lastReadWall: _lastReadWall, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
              lastValidWall: _lastValidWall, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
            ), // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
          ); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
        } // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
      }, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
      cancelOnError: false, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
    ); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
  } // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  Future<void> _handleRaw(List<int> raw) async { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
    if (!_running) return; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
    // Para drivers READ, es común que “lleguen” raw repetidos si algo se congela. // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
    // Para drivers NOTIFY también puede pasar si el firmware repite. // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
    _lastReadWall = DateTime.now(); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
    // Paquete inválido: // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
    if (raw.length < driver.minPayloadBytes) { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
      _misses++; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
      if (_firstValidWall != null && _misses >= maxConsecutiveMisses) { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
        await _abortWithError('No está llegando info (misses=$_misses).'); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
      } // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
      return; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
    } // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
    // Paquete válido: // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
    _lastValidWall = DateTime.now(); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
    _misses = 0; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
    // Detectar stream "pegado": mismos bytes repetidos. // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
    if (_lastRaw != null && _sameBytes(_lastRaw!, raw)) { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
      _sameRaw++; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
    } else { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
      _sameRaw = 0; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
      _lastRaw = raw; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
    } // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
    if (_sameRaw >= maxSameRaw) { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
      await _abortWithError( // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
        'Stream pegado (paquete repetido). Usa Re-sincronizar.', // Maneja asincronía en Dart usando `Future` (una vez) o `Stream` (múltiples eventos).
      ); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
      return; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
    } // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
    // Primer dato válido => inicia grabación. // Usa la sintaxis de función flecha `=>` en Dart para expresar un retorno en una sola expresión.
    if (_firstValidWall == null) { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
      await recorder.startTemp(prefix: 'ppg'); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
      _firstValidWall = DateTime.now(); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
      _emitStatus( // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
        _status.copyWith( // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
          phase: CapturePhase.recording, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
          error: null, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
          remainingSeconds: recordSeconds, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
          misses: _misses, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
          sameRaw: _sameRaw, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
          lastReadWall: _lastReadWall, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
          lastValidWall: _lastValidWall, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
        ), // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
      ); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
    } // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
    // Chequeo de tiempo (90s) por wall clock. // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
    final elapsed = DateTime.now().difference(_firstValidWall!).inSeconds; // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
    final remaining = (recordSeconds - elapsed).clamp(0, recordSeconds); // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
    if (elapsed >= recordSeconds) { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
      await _completeAndCommit(); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
      return; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
    } // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
    // Emitir estado actualizado (contador + métricas). // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
    _emitStatus( // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
      _status.copyWith( // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
        phase: CapturePhase.recording, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
        error: null, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
        remainingSeconds: remaining, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
        misses: _misses, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
        sameRaw: _sameRaw, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
        lastReadWall: _lastReadWall, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
        lastValidWall: _lastValidWall, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
      ), // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
    ); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
    // Decodificación específica del dispositivo: // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
    final decodedSamples = driver.decodeSamples(raw); // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
    // Obtención de "segmento nuevo": // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
    List<int> newSegment; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
    if (driver.needsAggregation) { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
      final agg = aggregator!.push(decodedSamples); // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
      // safetyTail del driver (PineTime=10) para evitar cola inestable. // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
      final safeEnd = agg.length - driver.safetyTail; // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
      if (safeEnd <= 0) return; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
      final start = _prevLen.clamp(0, safeEnd); // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
      final end = safeEnd; // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
      if (end <= start) return; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
      newSegment = agg.sublist(start, end); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
      _prevLen = end; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
    } else { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
      // Dispositivos sin solape: // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
      // el payload ya es "nuevo" y se trata como segmento incremental. // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
      newSegment = decodedSamples; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
    } // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
    // CSV incremental: // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
    final t0 = DateTime.now().millisecondsSinceEpoch / 1000.0; // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
    await recorder.writeSegment(t0: t0, dt: dt, values: newSegment); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
    // Gráfica: // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
    for (final v in newSegment) { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
      _spots.add(FlSpot(_t, v.toDouble())); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
      _t += dt; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
    } // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
    // Ventana: // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
    final minKeepX = _t - windowSeconds; // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
    while (_spots.isNotEmpty && _spots.first.x < minKeepX) { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
      _spots.removeAt(0); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
    } // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
    _emitSpots(); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
  } // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  Future<void> _completeAndCommit() async { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
    _running = false; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
    await _rawSub?.cancel(); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
    _csvPath = await recorder.commit(); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
    _emitStatus( // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
      _status.copyWith( // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
        phase: CapturePhase.completed, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
        error: null, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
        remainingSeconds: 0, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
        csvPath: _csvPath, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
        misses: _misses, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
        sameRaw: _sameRaw, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
        lastReadWall: _lastReadWall, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
        lastValidWall: _lastValidWall, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
      ), // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
    ); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
  } // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  Future<void> _abortWithError(String reason) async { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
    _running = false; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
    await _rawSub?.cancel(); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
    await recorder.abort(deleteFile: true); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
    _csvPath = null; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
    _emitStatus( // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
      _status.copyWith( // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
        phase: CapturePhase.error, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
        error: reason, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
        csvPath: null, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
        misses: _misses, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
        sameRaw: _sameRaw, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
        lastReadWall: _lastReadWall, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
        lastValidWall: _lastValidWall, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
      ), // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
    ); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
  } // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  bool _sameBytes(List<int> a, List<int> b) { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
    if (a.length != b.length) return false; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
    for (var i = 0; i < a.length; i++) { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
      if (a[i] != b[i]) return false; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
    } // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
    return true; // Devuelve un valor desde una función con `return`, finalizando su ejecución.
  } // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
} // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
