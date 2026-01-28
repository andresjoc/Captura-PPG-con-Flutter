/// Decodifica 128 bytes como 64 uint16 little-endian. // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
/// Equivalente a Python: struct.unpack('<64H', raw) // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
List<int> decode64U16LE(List<int> raw) { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
  final out = List<int>.filled(64, 0); // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
  for (var i = 0; i < 64; i++) { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
    final lo = raw[i * 2]; // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
    final hi = raw[i * 2 + 1]; // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
    out[i] = (hi << 8) | lo; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
  } // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
  return out; // Devuelve un valor desde una función con `return`, finalizando su ejecución.
} // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
