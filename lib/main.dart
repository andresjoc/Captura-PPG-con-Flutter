import 'package:flutter/material.dart'; // Importa una biblioteca/paquete con la sintaxis `import` de Dart, haciendo disponibles sus símbolos en este archivo.
import 'features/ppg_capture/ui/scan_page.dart'; // Importa una biblioteca/paquete con la sintaxis `import` de Dart, haciendo disponibles sus símbolos en este archivo.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
/// Entry-point de la app (demo). // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
void main() { // Define la función `main`, punto de entrada de la app Flutter; el runtime inicia aquí.
  runApp(const MyApp()); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
} // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
/// App raíz. // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
class MyApp extends StatelessWidget { // Declara una clase con la palabra clave `class`; en Dart define un tipo de objeto y su comportamiento.
  const MyApp({super.key}); // Declara una constante con `const`, que se evalúa en tiempo de compilación en Dart.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
  @override // Aplica una anotación/metadata de Dart (por ejemplo `@override`) que guía al compilador y al IDE.
  Widget build(BuildContext context) { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
    return MaterialApp( // Devuelve un valor desde una función con `return`, finalizando su ejecución.
      title: 'PPG Capture', // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
      theme: ThemeData(useMaterial3: true), // Configura o consulta el tema visual de Flutter con `Theme`/`ThemeData`.
      home: const ScanPage(), // Línea de lógica en Dart/Flutter; forma parte del flujo de control o construcción de objetos/widgets.
    ); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
  } // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
} // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
