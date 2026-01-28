import 'package:flutter_reactive_ble/flutter_reactive_ble.dart'; // Importa una biblioteca/paquete con la sintaxis `import` de Dart, haciendo disponibles sus símbolos en este archivo.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
/// Wrapper para BLE. // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
/// Centraliza el uso del plugin y facilita migrar a otro en el futuro. // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
class BleService { // Declara una clase con la palabra clave `class`; en Dart define un tipo de objeto y su comportamiento.
  final FlutterReactiveBle _ble = FlutterReactiveBle(); // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  Stream<DiscoveredDevice> scan() { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
    return _ble.scanForDevices( // Devuelve un valor desde una función con `return`, finalizando su ejecución.
      withServices: const [], // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
      scanMode: ScanMode.lowLatency, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
    ); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
  } // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  Stream<ConnectionStateUpdate> connect(String deviceId) { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
    return _ble.connectToDevice( // Devuelve un valor desde una función con `return`, finalizando su ejecución.
      id: deviceId, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
      connectionTimeout: const Duration(seconds: 12), // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
    ); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
  } // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  Future<List<int>> readChar({ // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
    required String deviceId, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
    required Uuid serviceId, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
    required Uuid characteristicId, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
  }) async { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
    final q = QualifiedCharacteristic( // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
      serviceId: serviceId, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
      characteristicId: characteristicId, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
      deviceId: deviceId, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
    ); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
    return _ble.readCharacteristic(q); // Devuelve un valor desde una función con `return`, finalizando su ejecución.
  } // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  /// Stream de NOTIFY / INDICATE para dispositivos que expongan data por suscripción. // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
  Stream<List<int>> subscribeChar({ // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
    required String deviceId, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
    required Uuid serviceId, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
    required Uuid characteristicId, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
  }) { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
    final q = QualifiedCharacteristic( // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
      serviceId: serviceId, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
      characteristicId: characteristicId, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
      deviceId: deviceId, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
    ); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
    return _ble.subscribeToCharacteristic(q); // Devuelve un valor desde una función con `return`, finalizando su ejecución.
  } // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
} // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
