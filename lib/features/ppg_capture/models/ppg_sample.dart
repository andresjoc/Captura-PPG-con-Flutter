/// Representa una muestra PPG (cruda). // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
/// // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
/// Nota: // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
/// - `t` se construye internamente usando un `dt` aproximado (ej. 50 ms). // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
/// - `value` es un entero (uint16 decodificado). // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
class PpgSample { // Declara una clase con la palabra clave `class`; en Dart define un tipo de objeto y su comportamiento.
  /// Tiempo “de señal” en segundos (no necesariamente timestamp real del sensor). // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
  final double t; // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  /// Valor crudo del PPG (uint16). // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
  final int value; // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  const PpgSample({required this.t, required this.value}); // Declara una constante con `const`, que se evalúa en tiempo de compilación en Dart.
} // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
