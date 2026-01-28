import 'dart:async';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_reactive_ble/flutter_reactive_ble.dart';

import '../controller/ppg_capture_controller.dart';
import '../data/ble_service.dart';
import '../data/csv_recorder.dart';
import '../domain/ppg_aggregator.dart';
import '../drivers/pinetime_driver.dart';
import '../models/capture_status.dart';

/// Pantalla de captura.
///
/// ================== FRONT vs BACK (en ESTA pantalla) ==================
/// FRONT (Flutter UI):
/// - Este archivo es 100% UI: widgets, AppBar, botones, gráfico, textos.
/// - El `build` solo construye la vista, no conoce detalles BLE.
/// - La UI se actualiza escuchando Streams (`status$`, `spots$`).
///
/// BACK (en este repo):
/// - No existe servidor web. El "backend" es el **hardware BLE**.
/// - El acceso al backend está encapsulado en:
///   1) `PpgCaptureController`: orquesta conexión, validación y CSV.
///   2) `PpgDeviceDriver` (y su implementación `PineTimeDriver`): define
///      cómo leer/decodificar la señal del dispositivo.
/// - Esta UI **consume** el backend al llamar:
///   `controller.start(deviceId: ...)`, que dispara conexión BLE y lectura.
///
/// Resumen del flujo:
/// UI (frontend) -> Controller -> Driver -> BLE -> dispositivo físico.
/// ======================================================================
///
/// Importante: aquí se decide qué driver usar.
/// Hoy: PineTimeDriver.
/// Mañana: se cambia por otro driver sin reescribir el controller ni la UI.
class PpgPage extends StatefulWidget {
  const PpgPage({super.key, required this.device});
  final DiscoveredDevice device;

  @override
  State<PpgPage> createState() => _PpgPageState();
}

class _PpgPageState extends State<PpgPage> {
  late final PpgCaptureController controller;

  StreamSubscription<CaptureStatus>? _statusSub;
  CaptureStatus _status = CaptureStatus.initial(driverName: 'PineTime');
  List<FlSpot> _spots = [];

  @override
  void initState() {
    super.initState();

    // Elegir driver:
    final driver = PineTimeDriver();

    // Si el driver requiere agregación (PineTime), se le pasa un agregador.
    controller = PpgCaptureController(
      ble: BleService(),
      recorder: CsvRecorder(),
      driver: driver,
      aggregator: driver.needsAggregation ? PpgAggregator() : null,
      pollMs: 2000,
      recordSeconds: 90,
      windowSeconds: 30,
      dt: 0.05,
    );

    // Suscripción a estado observable del controller.
    // `listen` ejecuta el callback cada vez que llega un evento del Stream.
    // BACKEND CONSUMIDO: `controller.status$` refleja el estado del BLE/driver.
    _statusSub = controller.status$.listen((s) {
      if (!mounted) return;
      setState(() => _status = s);

      if (s.phase == CapturePhase.error && s.error != null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(s.error!)));
      }
      if (s.phase == CapturePhase.completed) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ Grabación completa. CSV listo.')),
        );
      }
    });

    // Suscripción al stream de puntos para el gráfico.
    // BACKEND CONSUMIDO: `controller.spots$` trae los samples decodificados.
    controller.spots$.listen((spots) {
      if (!mounted) return;
      setState(() => _spots = spots);
    });

    // Iniciar captura automáticamente al entrar a la pantalla.
    // BACKEND CONSUMIDO: `start` conecta BLE y comienza lectura del sensor.
    controller.start(deviceId: widget.device.id);
  }

  @override
  void dispose() {
    _statusSub?.cancel();
    controller.dispose();
    super.dispose();
  }

  /// Texto auxiliar para mostrar el estado actual.
  String _subtitle() {
    switch (_status.phase) {
      case CapturePhase.connecting:
        return 'Conectando…';
      case CapturePhase.priming:
        return 'Enganchando al stream… (priming)';
      case CapturePhase.waitingFirstData:
        return 'Esperando primer dato válido…';
      case CapturePhase.recording:
        return 'Grabando… restante: ${_status.remainingSeconds}s';
      case CapturePhase.completed:
        return '✅ Completado. CSV listo para compartir.';
      case CapturePhase.error:
        return _status.error ?? 'Error';
      case CapturePhase.disconnected:
      default:
        return 'Desconectado';
    }
  }

  @override
  Widget build(BuildContext context) {
    // Calculamos el rango visible del gráfico (ventana de 30s).
    final maxX = _spots.isNotEmpty ? _spots.last.x : 0.0;
    final minX = (maxX - 30) < 0 ? 0.0 : (maxX - 30);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.device.name.isNotEmpty ? widget.device.name : widget.device.id,
        ),
        actions: [
          IconButton(
            tooltip: 'Re-sincronizar',
            icon: const Icon(Icons.sync),
            // BACKEND CONSUMIDO: `resync` reinicia el stream BLE/driver.
            onPressed: () => controller.resync(),
          ),
          IconButton(
            tooltip: 'Compartir CSV',
            icon: const Icon(Icons.share),
            // BACKEND CONSUMIDO: `shareCsvIfAvailable` usa el archivo generado.
            onPressed: () => controller.shareCsvIfAvailable(),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Card(
              child: ListTile(
                title: Text('${_status.driverName} • ${_subtitle()}'),
                subtitle: Text(
                  'misses=${_status.misses} • sameRaw=${_status.sameRaw}\n'
                  'lastRead=${_status.lastReadWall?.toIso8601String() ?? "-"}\n'
                  'lastValid=${_status.lastValidWall?.toIso8601String() ?? "-"}\n'
                  'csv=${_status.csvPath ?? "-"}',
                ),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: _spots.isEmpty
                      ? const Center(child: Text('Esperando datos PPG…'))
                      : LineChart(
                          LineChartData(
                            minX: minX,
                            maxX: maxX,
                            titlesData: const FlTitlesData(show: false),
                            gridData: const FlGridData(show: true),
                            borderData: FlBorderData(show: true),
                            lineBarsData: [
                              LineChartBarData(
                                spots: _spots,
                                isCurved: false,
                                dotData: const FlDotData(show: false),
                              ),
                            ],
                          ),
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
