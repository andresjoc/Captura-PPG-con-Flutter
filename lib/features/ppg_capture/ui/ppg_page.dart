import 'dart:async'; // Importa una biblioteca/paquete con la sintaxis `import` de Dart, haciendo disponibles sus símbolos en este archivo.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
import 'package:fl_chart/fl_chart.dart'; // Importa una biblioteca/paquete con la sintaxis `import` de Dart, haciendo disponibles sus símbolos en este archivo.
import 'package:flutter/material.dart'; // Importa una biblioteca/paquete con la sintaxis `import` de Dart, haciendo disponibles sus símbolos en este archivo.
import 'package:flutter_reactive_ble/flutter_reactive_ble.dart'; // Importa una biblioteca/paquete con la sintaxis `import` de Dart, haciendo disponibles sus símbolos en este archivo.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
import '../controller/ppg_capture_controller.dart'; // Importa una biblioteca/paquete con la sintaxis `import` de Dart, haciendo disponibles sus símbolos en este archivo.
import '../data/ble_service.dart'; // Importa una biblioteca/paquete con la sintaxis `import` de Dart, haciendo disponibles sus símbolos en este archivo.
import '../data/csv_recorder.dart'; // Importa una biblioteca/paquete con la sintaxis `import` de Dart, haciendo disponibles sus símbolos en este archivo.
import '../domain/ppg_aggregator.dart'; // Importa una biblioteca/paquete con la sintaxis `import` de Dart, haciendo disponibles sus símbolos en este archivo.
import '../drivers/pinetime_driver.dart'; // Importa una biblioteca/paquete con la sintaxis `import` de Dart, haciendo disponibles sus símbolos en este archivo.
import '../models/capture_status.dart'; // Importa una biblioteca/paquete con la sintaxis `import` de Dart, haciendo disponibles sus símbolos en este archivo.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
/// Pantalla de captura. // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
/// Importante: aquí se decide qué driver usar. // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
/// Hoy: PineTimeDriver. // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
/// Mañana: se cambia por otro driver sin reescribir el controller ni la UI. // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
class PpgPage extends StatefulWidget { // Declara una clase con la palabra clave `class`; en Dart define un tipo de objeto y su comportamiento.
  const PpgPage({super.key, required this.device}); // Declara una constante con `const`, que se evalúa en tiempo de compilación en Dart.
  final DiscoveredDevice device; // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  @override // Aplica una anotación/metadata de Dart (por ejemplo `@override`) que guía al compilador y al IDE.
  State<PpgPage> createState() => _PpgPageState(); // Usa la sintaxis de función flecha `=>` en Dart para expresar un retorno en una sola expresión.
} // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
class _PpgPageState extends State<PpgPage> { // Declara una clase con la palabra clave `class`; en Dart define un tipo de objeto y su comportamiento.
  late final PpgCaptureController controller; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  StreamSubscription<CaptureStatus>? _statusSub; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
  CaptureStatus _status = CaptureStatus.initial(driverName: 'PineTime'); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
  List<FlSpot> _spots = []; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  @override // Aplica una anotación/metadata de Dart (por ejemplo `@override`) que guía al compilador y al IDE.
  void initState() { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
    super.initState(); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
    // Elegir driver: // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
    final driver = PineTimeDriver(); // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
    // Si el driver requiere agregación (PineTime), se le pasa un agregador. // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
    controller = PpgCaptureController( // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
      ble: BleService(), // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
      recorder: CsvRecorder(), // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
      driver: driver, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
      aggregator: driver.needsAggregation ? PpgAggregator() : null, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
      pollMs: 2000, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
      recordSeconds: 90, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
      windowSeconds: 30, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
      dt: 0.05, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
    ); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
    _statusSub = controller.status$.listen((s) { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
      if (!mounted) return; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
      setState(() => _status = s); // Usa la sintaxis de función flecha `=>` en Dart para expresar un retorno en una sola expresión.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
      if (s.phase == CapturePhase.error && s.error != null) { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
        ScaffoldMessenger.of( // Usa `Scaffold` para una estructura base de pantalla con app bar, body, etc. en Flutter.
          context, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
        ).showSnackBar(SnackBar(content: Text(s.error!))); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
      } // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
      if (s.phase == CapturePhase.completed) { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
        ScaffoldMessenger.of(context).showSnackBar( // Usa `Scaffold` para una estructura base de pantalla con app bar, body, etc. en Flutter.
          const SnackBar(content: Text('✅ Grabación completa. CSV listo.')), // Declara una constante con `const`, que se evalúa en tiempo de compilación en Dart.
        ); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
      } // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
    }); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
    controller.spots$.listen((spots) { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
      if (!mounted) return; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
      setState(() => _spots = spots); // Usa la sintaxis de función flecha `=>` en Dart para expresar un retorno en una sola expresión.
    }); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
    controller.start(deviceId: widget.device.id); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
  } // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  @override // Aplica una anotación/metadata de Dart (por ejemplo `@override`) que guía al compilador y al IDE.
  void dispose() { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
    _statusSub?.cancel(); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
    controller.dispose(); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
    super.dispose(); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
  } // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  String _subtitle() { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
    switch (_status.phase) { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
      case CapturePhase.connecting: // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
        return 'Conectando…'; // Devuelve un valor desde una función con `return`, finalizando su ejecución.
      case CapturePhase.priming: // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
        return 'Enganchando al stream… (priming)'; // Devuelve un valor desde una función con `return`, finalizando su ejecución.
      case CapturePhase.waitingFirstData: // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
        return 'Esperando primer dato válido…'; // Devuelve un valor desde una función con `return`, finalizando su ejecución.
      case CapturePhase.recording: // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
        return 'Grabando… restante: ${_status.remainingSeconds}s'; // Devuelve un valor desde una función con `return`, finalizando su ejecución.
      case CapturePhase.completed: // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
        return '✅ Completado. CSV listo para compartir.'; // Devuelve un valor desde una función con `return`, finalizando su ejecución.
      case CapturePhase.error: // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
        return _status.error ?? 'Error'; // Devuelve un valor desde una función con `return`, finalizando su ejecución.
      case CapturePhase.disconnected: // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
      default: // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
        return 'Desconectado'; // Devuelve un valor desde una función con `return`, finalizando su ejecución.
    } // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
  } // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  @override // Aplica una anotación/metadata de Dart (por ejemplo `@override`) que guía al compilador y al IDE.
  Widget build(BuildContext context) { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
    final maxX = _spots.isNotEmpty ? _spots.last.x : 0.0; // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
    final minX = (maxX - 30) < 0 ? 0.0 : (maxX - 30); // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
    return Scaffold( // Devuelve un valor desde una función con `return`, finalizando su ejecución.
      appBar: AppBar( // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
        title: Text( // Construye un widget de texto en Flutter, mostrando cadenas en la UI.
          widget.device.name.isNotEmpty ? widget.device.name : widget.device.id, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
        ), // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
        actions: [ // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
          IconButton( // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
            tooltip: 'Re-sincronizar', // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
            icon: const Icon(Icons.sync), // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
            onPressed: () => controller.resync(), // Usa la sintaxis de función flecha `=>` en Dart para expresar un retorno en una sola expresión.
          ), // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
          IconButton( // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
            tooltip: 'Compartir CSV', // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
            icon: const Icon(Icons.share), // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
            onPressed: () => controller.shareCsvIfAvailable(), // Usa la sintaxis de función flecha `=>` en Dart para expresar un retorno en una sola expresión.
          ), // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
        ], // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
      ), // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
      body: Padding( // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
        padding: const EdgeInsets.all(12), // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
        child: Column( // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
          children: [ // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
            Card( // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
              child: ListTile( // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
                title: Text('${_status.driverName} • ${_subtitle()}'), // Construye un widget de texto en Flutter, mostrando cadenas en la UI.
                subtitle: Text( // Construye un widget de texto en Flutter, mostrando cadenas en la UI.
                  'misses=${_status.misses} • sameRaw=${_status.sameRaw}\n' // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
                  'lastRead=${_status.lastReadWall?.toIso8601String() ?? "-"}\n' // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
                  'lastValid=${_status.lastValidWall?.toIso8601String() ?? "-"}\n' // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
                  'csv=${_status.csvPath ?? "-"}', // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
                ), // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
              ), // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
            ), // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
            const SizedBox(height: 12), // Declara una constante con `const`, que se evalúa en tiempo de compilación en Dart.
            Expanded( // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
              child: Card( // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
                child: Padding( // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
                  padding: const EdgeInsets.all(12), // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
                  child: _spots.isEmpty // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
                      ? const Center(child: Text('Esperando datos PPG…')) // Construye un widget de texto en Flutter, mostrando cadenas en la UI.
                      : LineChart( // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
                          LineChartData( // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
                            minX: minX, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
                            maxX: maxX, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
                            titlesData: const FlTitlesData(show: false), // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
                            gridData: const FlGridData(show: true), // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
                            borderData: FlBorderData(show: true), // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
                            lineBarsData: [ // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
                              LineChartBarData( // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
                                spots: _spots, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
                                isCurved: false, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
                                dotData: const FlDotData(show: false), // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
                              ), // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
                            ], // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
                          ), // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
                        ), // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
                ), // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
              ), // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
            ), // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
          ], // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
        ), // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
      ), // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
    ); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
  } // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
} // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
