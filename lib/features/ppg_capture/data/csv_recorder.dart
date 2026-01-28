import 'dart:io';
import 'package:path_provider/path_provider.dart';

/// Grabador CSV seguro:
/// - escribe a *.tmp.csv
/// - solo renombra a *.csv al completar la sesión
/// - si hay error/salida, se borra el tmp
class CsvRecorder {
  File? _file;
  IOSink? _sink;
  String? filePath;

  /// Indica si hay un sink abierto (grabación activa).
  bool get isRecording => _sink != null;

  /// Crea un archivo temporal en documentos de la app.
  ///
  /// Flutter recomienda escribir en la carpeta de documentos usando
  /// `path_provider`. Esto evita rutas hardcodeadas en Android/iOS.
  Future<void> startTemp({String prefix = "ppg"}) async {
    await abort(deleteFile: true);

    final dir = await getApplicationDocumentsDirectory();
    final ts = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final path = '${dir.path}/${prefix}_${ts}.tmp.csv';

    _file = File(path);
    filePath = path;

    // `openWrite` devuelve un IOSink para escribir por streaming.
    _sink = _file!.openWrite(mode: FileMode.write);
    _sink!.writeln('time,value');
    await _sink!.flush();
  }

  /// Escribe un segmento incremental de la señal.
  ///
  /// - `t0` es el timestamp base (segundos) para el primer sample.
  /// - `dt` es el período entre samples (ej. 0.05s = 20Hz).
  /// - `values` son los samples crudos (uint16).
  Future<void> writeSegment({
    required double t0,
    required double dt,
    required List<int> values,
  }) async {
    final sink = _sink;
    if (sink == null) return;

    for (var i = 0; i < values.length; i++) {
      final t = t0 + i * dt;
      sink.writeln('${t.toStringAsFixed(6)},${values[i]}');
    }
    await sink.flush();
  }

  /// Cierra y renombra el archivo temporal a definitivo.
  ///
  /// Retorna la ruta del CSV final o null si no había sesión.
  Future<String?> commit() async {
    final f = _file;
    final sink = _sink;
    if (f == null || sink == null) return null;

    await sink.flush();
    await sink.close();
    _sink = null;

    final finalPath = f.path.replaceAll('.tmp.csv', '.csv');
    final finalFile = await f.rename(finalPath);

    _file = finalFile;
    filePath = finalFile.path;
    return filePath;
  }

  /// Cancela la grabación y opcionalmente elimina el archivo temporal.
  ///
  /// Se usa en errores o al salir para no dejar archivos corruptos.
  Future<void> abort({bool deleteFile = true}) async {
    try {
      await _sink?.flush();
      await _sink?.close();
    } catch (_) {}
    _sink = null;

    final f = _file;
    final path = filePath;

    _file = null;
    filePath = null;

    if (!deleteFile) return;

    try {
      if (f != null && await f.exists()) await f.delete();
    } catch (_) {}

    if (f == null && path != null) {
      try {
        final ff = File(path);
        if (await ff.exists()) await ff.delete();
      } catch (_) {}
    }
  }
}
