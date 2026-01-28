import 'package:flutter_reactive_ble/flutter_reactive_ble.dart'; // Importa una biblioteca/paquete con la sintaxis `import` de Dart, haciendo disponibles sus símbolos en este archivo.
import '../data/ble_service.dart'; // Importa una biblioteca/paquete con la sintaxis `import` de Dart, haciendo disponibles sus símbolos en este archivo.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
/// Driver genérico para un dispositivo PPG. // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
/// // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
/// Objetivo: // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
/// - encapsular "cómo obtener data": // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
///   - READ polling vs NOTIFY subscription // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
/// - encapsular "cómo decodificar": // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
///   - bytes → samples // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
/// - encapsular si necesita o no agregación (buffers solapados). // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
/// // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
/// El controller usa un driver para no acoplarse a un reloj específico. // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
abstract class PpgDeviceDriver { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
  /// Nombre del driver (útil para UI/logs). // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
  String get name; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  /// Servicio BLE donde vive la señal PPG. // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
  Uuid get serviceUuid; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  /// Característica BLE que entrega data. // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
  Uuid get characteristicUuid; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  /// Tamaño mínimo esperado del payload (en bytes). // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
  /// Ej: PineTime raw = 128 bytes. // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
  int get minPayloadBytes; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  /// Si true, el driver usa NOTIFY (subscribe) en vez de READ. // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
  bool get usesNotify; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  /// Decodifica bytes crudos a una lista de samples enteros. // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
  /// Ej: PineTime = 64 uint16 LE. // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
  List<int> decodeSamples(List<int> raw); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  /// Indica si los samples vienen en buffers solapados que requieren agregación. // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
  bool get needsAggregation; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  /// Indica si conviene ignorar cola final (safetyTail) por estabilidad. // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
  /// Para dispositivos sin agregación, típicamente es 0. // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
  int get safetyTail; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  /// Implementación del stream de bytes crudos. // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
  /// // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
  /// - Para READ: un loop que lee y hace delay. // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
  /// - Para NOTIFY: `ble.subscribeChar(...)`. // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
  Stream<List<int>> rawStream({ // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
    required BleService ble, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
    required String deviceId, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
    required int pollMs, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
  }); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  /// Priming opcional: // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
  /// - Por defecto: intenta ver que el payload cambia entre lecturas. // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
  /// - Para NOTIFY: puede bastar recibir dos paquetes distintos. // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
  /// // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
  /// Retorna true si el stream parece “vivo”. // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
  Future<bool> prime({ // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
    required BleService ble, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
    required String deviceId, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
    required int pollMs, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
    required int primeMaxTries, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
    required int primeIntervalMs, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
    required Future<List<int>> Function() readOnceWithTimeout, // Maneja asincronía en Dart usando `Future` (una vez) o `Stream` (múltiples eventos).
  }); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
} // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
