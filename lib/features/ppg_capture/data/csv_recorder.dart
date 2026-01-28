import 'dart:io'; // Importa una biblioteca/paquete con la sintaxis `import` de Dart, haciendo disponibles sus símbolos en este archivo.
import 'package:path_provider/path_provider.dart'; // Importa una biblioteca/paquete con la sintaxis `import` de Dart, haciendo disponibles sus símbolos en este archivo.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
/// Grabador CSV seguro: // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
/// - escribe a *.tmp.csv // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
/// - solo renombra a *.csv al completar la sesión // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
/// - si hay error/salida, se borra el tmp // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
class CsvRecorder { // Declara una clase con la palabra clave `class`; en Dart define un tipo de objeto y su comportamiento.
  File? _file; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
  IOSink? _sink; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
  String? filePath; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  bool get isRecording => _sink != null; // Usa la sintaxis de función flecha `=>` en Dart para expresar un retorno en una sola expresión.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  Future<void> startTemp({String prefix = "ppg"}) async { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
    await abort(deleteFile: true); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
    final dir = await getApplicationDocumentsDirectory(); // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
    final ts = DateTime.now().millisecondsSinceEpoch ~/ 1000; // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
    final path = '${dir.path}/${prefix}_${ts}.tmp.csv'; // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
    _file = File(path); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
    filePath = path; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
    _sink = _file!.openWrite(mode: FileMode.write); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
    _sink!.writeln('time,value'); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
    await _sink!.flush(); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
  } // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  Future<void> writeSegment({ // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
    required double t0, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
    required double dt, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
    required List<int> values, // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
  }) async { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
    final sink = _sink; // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
    if (sink == null) return; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
    for (var i = 0; i < values.length; i++) { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
      final t = t0 + i * dt; // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
      sink.writeln('${t.toStringAsFixed(6)},${values[i]}'); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
    } // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
    await sink.flush(); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
  } // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  Future<String?> commit() async { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
    final f = _file; // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
    final sink = _sink; // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
    if (f == null || sink == null) return null; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
    await sink.flush(); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
    await sink.close(); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
    _sink = null; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
    final finalPath = f.path.replaceAll('.tmp.csv', '.csv'); // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
    final finalFile = await f.rename(finalPath); // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
    _file = finalFile; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
    filePath = finalFile.path; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
    return filePath; // Devuelve un valor desde una función con `return`, finalizando su ejecución.
  } // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  Future<void> abort({bool deleteFile = true}) async { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
    try { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
      await _sink?.flush(); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
      await _sink?.close(); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
    } catch (_) {} // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
    _sink = null; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
    final f = _file; // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
    final path = filePath; // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
    _file = null; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
    filePath = null; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
    if (!deleteFile) return; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
    try { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
      if (f != null && await f.exists()) await f.delete(); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
    } catch (_) {} // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
    if (f == null && path != null) { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
      try { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
        final ff = File(path); // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
        if (await ff.exists()) await ff.delete(); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
      } catch (_) {} // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
    } // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
  } // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
} // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
