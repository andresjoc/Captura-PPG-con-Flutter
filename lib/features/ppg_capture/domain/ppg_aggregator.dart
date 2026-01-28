// Función helper de Dart: `=>` es sintaxis de "función de una sola expresión".
int _min(int a, int b) => a < b ? a : b;

/// Resultado del cálculo de solape.
///
/// `index` indica dónde se detectó la superposición y `overlappedSize`
/// indica cuántos elementos coincidieron.
class OverlapResult {
  final int? index;
  final int overlappedSize;
  OverlapResult(this.index, this.overlappedSize);
}

/// Port del algoritmo Python: busca i con máxima coincidencia
/// comparando arr1[i:] con arr2[:-i].
///
/// Este algoritmo "alinea" dos buffers para encontrar el área común
/// cuando el firmware envía buffers solapados (ring-buffer).
OverlapResult mostOverlapIndex(List<int> arr1, List<int> arr2) {
  int? ind;
  var overlappedSize = 20;

  final n = _min(arr1.length, arr2.length);
  final half = (n / 2).floor();

  for (var i = 1; i < half; i++) {
    final len = n - i;
    var zerosCount = 0;
    for (var k = 0; k < len; k++) {
      if (arr1[i + k] == arr2[k]) zerosCount++;
    }
    if (overlappedSize < zerosCount) {
      ind = i;
      overlappedSize = zerosCount;
    }
  }
  return OverlapResult(ind, overlappedSize);
}

/// Port del diffSubsetRange de Python (ignorando últimos 4 por safety).
///
/// Retorna el rango [start, end] donde arr1 y arr2 difieren; se usa para
/// obtener el "segmento nuevo" de datos que aún no estaban agregados.
({int start, int end}) diffSubsetRange(List<int> arr1, List<int> arr2) {
  final n = _min(arr1.length, arr2.length);
  final safeN = (n - 4) < 0 ? 0 : (n - 4);

  int? start;
  int? end;

  for (var i = 0; i < safeN; i++) {
    if (arr1[i] != arr2[i]) {
      start ??= i;
      end = i;
    }
  }

  if (start == null || end == null) return (start: 0, end: -1);
  return (start: start, end: end);
}

/// Port del add_new_data de Python.
///
/// Dado el buffer agregado actual y dos buffers consecutivos (arr1, arr2),
/// agrega solo la porción nueva de arr2 que no estaba en arr1.
List<int> addNewData(List<int> aggregatedData, List<int> arr1, List<int> arr2) {
  final r = mostOverlapIndex(arr1, arr2);
  final ind = r.index;
  final zeros = r.overlappedSize;

  if (ind != null && ind != 0) {
    final badEndingCount = -(64 - ind - zeros);

    final aggregatorStriped =
        (badEndingCount < 0 && (aggregatedData.length + badEndingCount) >= 0)
        ? aggregatedData.sublist(0, aggregatedData.length + badEndingCount)
        : aggregatedData;

    final newValues = arr2.sublist(arr2.length - ind);
    return [...aggregatorStriped, ...newValues];
  } else {
    final range = diffSubsetRange(arr1, arr2);
    if (range.end < range.start) return aggregatedData;
    final newValues = arr2.sublist(range.start, range.end + 1);
    return [...aggregatedData, ...newValues];
  }
}

/// Agregador para relojes que entregan buffers solapados (ring-buffer).
///
/// - `push` recibe un buffer crudo y devuelve el agregado acumulado.
/// - `reset` reinicia el estado entre sesiones.
class PpgAggregator {
  List<int>? _last;
  List<int> aggregated = [];

  List<int> push(List<int> buffer) {
    if (_last == null) {
      _last = buffer;
      aggregated = [...buffer];
      return aggregated;
    }
    final arr1 = _last!;
    final arr2 = buffer;
    _last = arr2;

    aggregated = addNewData(aggregated, arr1, arr2);
    return aggregated;
  }

  void reset() {
    _last = null;
    aggregated = [];
  }
}
