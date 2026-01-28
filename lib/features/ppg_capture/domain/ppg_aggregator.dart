int _min(int a, int b) => a < b ? a : b; // Usa la sintaxis de función flecha `=>` en Dart para expresar un retorno en una sola expresión.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
/// Resultado del cálculo de solape. // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
class OverlapResult { // Declara una clase con la palabra clave `class`; en Dart define un tipo de objeto y su comportamiento.
  final int? index; // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
  final int overlappedSize; // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
  OverlapResult(this.index, this.overlappedSize); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
} // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
/// Port del algoritmo Python: busca i con máxima coincidencia // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
/// comparando arr1[i:] con arr2[:-i]. // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
OverlapResult mostOverlapIndex(List<int> arr1, List<int> arr2) { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
  int? ind; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
  var overlappedSize = 20; // Declara una variable con inferencia de tipos usando `var` en Dart.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  final n = _min(arr1.length, arr2.length); // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
  final half = (n / 2).floor(); // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  for (var i = 1; i < half; i++) { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
    final len = n - i; // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
    var zerosCount = 0; // Declara una variable con inferencia de tipos usando `var` en Dart.
    for (var k = 0; k < len; k++) { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
      if (arr1[i + k] == arr2[k]) zerosCount++; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
    } // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
    if (overlappedSize < zerosCount) { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
      ind = i; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
      overlappedSize = zerosCount; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
    } // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
  } // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
  return OverlapResult(ind, overlappedSize); // Devuelve un valor desde una función con `return`, finalizando su ejecución.
} // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
/// Port del diffSubsetRange de Python (ignorando últimos 4 por safety). // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
({int start, int end}) diffSubsetRange(List<int> arr1, List<int> arr2) { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
  final n = _min(arr1.length, arr2.length); // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
  final safeN = (n - 4) < 0 ? 0 : (n - 4); // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  int? start; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
  int? end; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  for (var i = 0; i < safeN; i++) { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
    if (arr1[i] != arr2[i]) { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
      start ??= i; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
      end = i; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
    } // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
  } // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  if (start == null || end == null) return (start: 0, end: -1); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
  return (start: start, end: end); // Devuelve un valor desde una función con `return`, finalizando su ejecución.
} // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
/// Port del add_new_data de Python. // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
List<int> addNewData(List<int> aggregatedData, List<int> arr1, List<int> arr2) { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
  final r = mostOverlapIndex(arr1, arr2); // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
  final ind = r.index; // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
  final zeros = r.overlappedSize; // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  if (ind != null && ind != 0) { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
    final badEndingCount = -(64 - ind - zeros); // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
    final aggregatorStriped = // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
        (badEndingCount < 0 && (aggregatedData.length + badEndingCount) >= 0) // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
        ? aggregatedData.sublist(0, aggregatedData.length + badEndingCount) // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
        : aggregatedData; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
    final newValues = arr2.sublist(arr2.length - ind); // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
    return [...aggregatorStriped, ...newValues]; // Devuelve un valor desde una función con `return`, finalizando su ejecución.
  } else { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
    final range = diffSubsetRange(arr1, arr2); // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
    if (range.end < range.start) return aggregatedData; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
    final newValues = arr2.sublist(range.start, range.end + 1); // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
    return [...aggregatedData, ...newValues]; // Devuelve un valor desde una función con `return`, finalizando su ejecución.
  } // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
} // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
/// Agregador para relojes que entregan buffers solapados (ring-buffer). // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
class PpgAggregator { // Declara una clase con la palabra clave `class`; en Dart define un tipo de objeto y su comportamiento.
  List<int>? _last; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
  List<int> aggregated = []; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  List<int> push(List<int> buffer) { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
    if (_last == null) { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
      _last = buffer; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
      aggregated = [...buffer]; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
      return aggregated; // Devuelve un valor desde una función con `return`, finalizando su ejecución.
    } // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
    final arr1 = _last!; // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
    final arr2 = buffer; // Declara una variable inmutable con `final`, asignable una sola vez en Dart.
    _last = arr2; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
    aggregated = addNewData(aggregated, arr1, arr2); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
    return aggregated; // Devuelve un valor desde una función con `return`, finalizando su ejecución.
  } // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  void reset() { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
    _last = null; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
    aggregated = []; // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
  } // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
} // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
