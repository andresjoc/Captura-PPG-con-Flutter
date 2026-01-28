import 'dart:async'; // Importa una biblioteca/paquete con la sintaxis `import` de Dart, haciendo disponibles sus símbolos en este archivo.
import 'package:flutter_reactive_ble/flutter_reactive_ble.dart'; // Importa una biblioteca/paquete con la sintaxis `import` de Dart, haciendo disponibles sus símbolos en este archivo.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
class BleService { // Declara una clase con la palabra clave `class`; en Dart define un tipo de objeto y su comportamiento.
  final FlutterReactiveBle ble = FlutterReactiveBle(); // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  Stream<DiscoveredDevice> scan() { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
    return ble.scanForDevices( // Devuelve un valor desde una función con `return`, finalizando su ejecución.
      withServices: const [], // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
      scanMode: ScanMode.lowLatency, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
    ); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
  } // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  Stream<ConnectionStateUpdate> connect(String deviceId) { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
    return ble.connectToDevice( // Devuelve un valor desde una función con `return`, finalizando su ejecución.
      id: deviceId, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
      connectionTimeout: const Duration(seconds: 10), // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
    ); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
  } // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  Future<List<int>> readChar({ // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
    required String deviceId, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
    required Uuid serviceId, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
    required Uuid characteristicId, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
  }) { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
    final qc = QualifiedCharacteristic( // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
      deviceId: deviceId, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
      serviceId: serviceId, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
      characteristicId: characteristicId, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
    ); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
    return ble.readCharacteristic(qc); // Devuelve un valor desde una función con `return`, finalizando su ejecución.
  } // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
} // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
