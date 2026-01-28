import 'dart:async'; // Importa una biblioteca/paquete con la sintaxis `import` de Dart, haciendo disponibles sus símbolos en este archivo.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
import 'package:flutter/material.dart'; // Importa una biblioteca/paquete con la sintaxis `import` de Dart, haciendo disponibles sus símbolos en este archivo.
import 'package:flutter_reactive_ble/flutter_reactive_ble.dart'; // Importa una biblioteca/paquete con la sintaxis `import` de Dart, haciendo disponibles sus símbolos en este archivo.
import 'package:permission_handler/permission_handler.dart'; // Importa una biblioteca/paquete con la sintaxis `import` de Dart, haciendo disponibles sus símbolos en este archivo.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
import '../data/ble_service.dart'; // Importa una biblioteca/paquete con la sintaxis `import` de Dart, haciendo disponibles sus símbolos en este archivo.
import 'ppg_page.dart'; // Importa una biblioteca/paquete con la sintaxis `import` de Dart, haciendo disponibles sus símbolos en este archivo.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
/// UI demo: escanear BLE y abrir la pantalla de captura. // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
class ScanPage extends StatefulWidget { // Declara una clase con la palabra clave `class`; en Dart define un tipo de objeto y su comportamiento.
  const ScanPage({super.key}); // Declara una constante con `const`, que se evalúa en tiempo de compilación en Dart.
  @override // Aplica una anotación/metadata de Dart (por ejemplo `@override`) que guía al compilador y al IDE.
  State<ScanPage> createState() => _ScanPageState(); // Usa la sintaxis de función flecha `=>` en Dart para expresar un retorno en una sola expresión.
} // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
class _ScanPageState extends State<ScanPage> { // Declara una clase con la palabra clave `class`; en Dart define un tipo de objeto y su comportamiento.
  final BleService ble = BleService(); // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
  StreamSubscription<DiscoveredDevice>? _sub; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  final Map<String, DiscoveredDevice> _devices = {}; // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
  bool scanning = false; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  @override // Aplica una anotación/metadata de Dart (por ejemplo `@override`) que guía al compilador y al IDE.
  void initState() { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
    super.initState(); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
    _requestPermsThenScan(); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
  } // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  @override // Aplica una anotación/metadata de Dart (por ejemplo `@override`) que guía al compilador y al IDE.
  void dispose() { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
    _sub?.cancel(); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
    super.dispose(); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
  } // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  Future<void> _requestPermsThenScan() async { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
    await [ // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
      Permission.bluetoothScan, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
      Permission.bluetoothConnect, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
      Permission.locationWhenInUse, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
    ].request(); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
    await _startScan(); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
  } // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  Future<void> _startScan() async { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
    await _sub?.cancel(); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
    setState(() { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
      scanning = true; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
      _devices.clear(); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
    }); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
    _sub = ble.scan().listen( // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
      (d) { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
        setState(() => _devices[d.id] = d); // Usa la sintaxis de función flecha `=>` en Dart para expresar un retorno en una sola expresión.
      }, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
      onError: (e) { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
        setState(() => scanning = false); // Usa la sintaxis de función flecha `=>` en Dart para expresar un retorno en una sola expresión.
        ScaffoldMessenger.of( // Usa `Scaffold` para una estructura base de pantalla con app bar, body, etc. en Flutter.
          context, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
        ).showSnackBar(SnackBar(content: Text('Error escaneando: $e'))); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
      }, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
    ); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
    Future.delayed(const Duration(seconds: 10), () async { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
      if (!mounted) return; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
      await _sub?.cancel(); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
      setState(() => scanning = false); // Usa la sintaxis de función flecha `=>` en Dart para expresar un retorno en una sola expresión.
    }); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
  } // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  @override // Aplica una anotación/metadata de Dart (por ejemplo `@override`) que guía al compilador y al IDE.
  Widget build(BuildContext context) { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
    final list = _devices.values.toList() // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
      ..sort((a, b) => b.rssi.compareTo(a.rssi)); // Usa la sintaxis de función flecha `=>` en Dart para expresar un retorno en una sola expresión.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
    return Scaffold( // Devuelve un valor desde una función con `return`, finalizando su ejecución.
      appBar: AppBar( // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
        title: const Text('Escanear BLE'), // Construye un widget de texto en Flutter, mostrando cadenas en la UI.
        actions: [ // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
          IconButton( // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
            onPressed: scanning ? null : _startScan, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
            icon: const Icon(Icons.refresh), // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
          ), // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
        ], // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
      ), // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
      body: ListView.separated( // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
        itemCount: list.length + 1, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
        separatorBuilder: (_, __) => const Divider(height: 1), // Usa la sintaxis de función flecha `=>` en Dart para expresar un retorno en una sola expresión.
        itemBuilder: (context, i) { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
          if (i == 0) { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
            return ListTile( // Devuelve un valor desde una función con `return`, finalizando su ejecución.
              title: Text(scanning ? 'Escaneando…' : 'Escaneo detenido'), // Construye un widget de texto en Flutter, mostrando cadenas en la UI.
              subtitle: Text('${list.length} dispositivos'), // Construye un widget de texto en Flutter, mostrando cadenas en la UI.
            ); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
          } // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
          final d = list[i - 1]; // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
          final name = d.name.isNotEmpty ? d.name : '(sin nombre)'; // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
          return ListTile( // Devuelve un valor desde una función con `return`, finalizando su ejecución.
            title: Text(name), // Construye un widget de texto en Flutter, mostrando cadenas en la UI.
            subtitle: Text('id: ${d.id} • RSSI: ${d.rssi}'), // Construye un widget de texto en Flutter, mostrando cadenas en la UI.
            trailing: const Icon(Icons.chevron_right), // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
            onTap: () { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
              Navigator.push( // Usa el `Navigator` de Flutter para gestionar rutas/pantallas en una pila de navegación.
                context, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
                MaterialPageRoute(builder: (_) => PpgPage(device: d)), // Usa la sintaxis de función flecha `=>` en Dart para expresar un retorno en una sola expresión.
              ); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
            }, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
          ); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
        }, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
      ), // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
    ); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
  } // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
} // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
