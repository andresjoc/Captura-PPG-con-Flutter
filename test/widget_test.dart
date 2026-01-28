// This is a basic Flutter widget test. // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
// // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
// To perform an interaction with a widget in your test, use the WidgetTester // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
// utility in the flutter_test package. For example, you can send tap and scroll // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
// gestures. You can also use WidgetTester to find child widgets in the widget // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
// tree, read text, and verify that the values of widget properties are correct. // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
import 'package:flutter/material.dart'; // Importa una biblioteca/paquete con la sintaxis `import` de Dart, haciendo disponibles sus símbolos en este archivo.
import 'package:flutter_test/flutter_test.dart'; // Importa una biblioteca/paquete con la sintaxis `import` de Dart, haciendo disponibles sus símbolos en este archivo.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
import 'package:testapp/main.dart'; // Importa una biblioteca/paquete con la sintaxis `import` de Dart, haciendo disponibles sus símbolos en este archivo.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
void main() { // Define la función `main`, punto de entrada de la app Flutter; el runtime inicia aquí.
  testWidgets('Counter increments smoke test', (WidgetTester tester) async { // Abre un bloque de código en Dart/Flutter; se usa en clases, métodos, condicionales y widgets.
    // Build our app and trigger a frame. // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
    await tester.pumpWidget(const MyApp()); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
    // Verify that our counter starts at 0. // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
    expect(find.text('0'), findsOneWidget); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
    expect(find.text('1'), findsNothing); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
    // Tap the '+' icon and trigger a frame. // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
    await tester.tap(find.byIcon(Icons.add)); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
    await tester.pump(); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
// Línea en blanco usada para separar bloques y mejorar la legibilidad del código Dart.
    // Verify that our counter has incremented. // Comentario de línea en Dart; no se ejecuta y se usa para documentación o notas.
    expect(find.text('0'), findsNothing); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
    expect(find.text('1'), findsOneWidget); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
  }); // Finaliza una sentencia en Dart con punto y coma, separando instrucciones.
} // Delimita un bloque de código en Dart; `{` abre el bloque y `}` lo cierra.
