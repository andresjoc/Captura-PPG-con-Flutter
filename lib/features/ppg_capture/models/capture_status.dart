/// Estados de alto nivel de la captura. // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
enum CapturePhase { // Declara un enum con valores finitos en Dart; útil para estados o variantes conocidas.
  disconnected, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
  connecting, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
  priming, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
  waitingFirstData, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
  recording, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
  completed, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
  error, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
} // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
/// Estado observable para la UI. // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
/// La UI no debe inferir estados por “si hay datos o no”, // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
/// sino escuchar este objeto. // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
class CaptureStatus { // Declara una clase con la palabra clave `class`; en Dart define un tipo de objeto y su comportamiento.
  final CapturePhase phase; // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  /// Nombre “humano” del driver actual (Pinetime, etc.) // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
  final String driverName; // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  /// Segundos restantes (solo en recording). // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
  final int remainingSeconds; // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  /// Errores/paquetes inválidos consecutivos. // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
  final int misses; // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  /// Paquetes idénticos consecutivos detectados (para “stream pegado”). // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
  final int sameRaw; // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  /// Último instante en que una lectura respondió. // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
  final DateTime? lastReadWall; // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  /// Último instante en que se recibió un paquete válido. // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
  final DateTime? lastValidWall; // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  /// Mensaje de error si phase==error. // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
  final String? error; // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  /// CSV final (solo cuando phase==completed). // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
  final String? csvPath; // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  const CaptureStatus({ // Declara una constante con `const`, que se evalúa en tiempo de compilación en Dart.
    required this.phase, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
    required this.driverName, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
    required this.remainingSeconds, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
    required this.misses, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
    required this.sameRaw, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
    required this.lastReadWall, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
    required this.lastValidWall, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
    required this.error, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
    required this.csvPath, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
  }); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  factory CaptureStatus.initial({String driverName = 'Unknown'}) => // Usa la sintaxis de función flecha `=>` en Dart para expresar un retorno en una sola expresión.
      CaptureStatus( // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
        phase: CapturePhase.disconnected, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
        driverName: driverName, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
        remainingSeconds: 0, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
        misses: 0, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
        sameRaw: 0, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
        lastReadWall: null, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
        lastValidWall: null, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
        error: null, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
        csvPath: null, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
      ); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  CaptureStatus copyWith({ // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
    CapturePhase? phase, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
    String? driverName, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
    int? remainingSeconds, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
    int? misses, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
    int? sameRaw, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
    DateTime? lastReadWall, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
    DateTime? lastValidWall, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
    String? error, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
    String? csvPath, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
  }) { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
    return CaptureStatus( // Devuelve un valor desde una función con `return`, finalizando su ejecución.
      phase: phase ?? this.phase, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
      driverName: driverName ?? this.driverName, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
      remainingSeconds: remainingSeconds ?? this.remainingSeconds, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
      misses: misses ?? this.misses, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
      sameRaw: sameRaw ?? this.sameRaw, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
      lastReadWall: lastReadWall ?? this.lastReadWall, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
      lastValidWall: lastValidWall ?? this.lastValidWall, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
      error: error, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
      csvPath: csvPath ?? this.csvPath, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
    ); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
  } // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
} // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
