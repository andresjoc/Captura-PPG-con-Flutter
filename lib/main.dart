// Flutter usa un modelo declarativo: se construye un "árbol de widgets" y
// el framework se encarga de pintar la UI. Los widgets son clases de Dart
// que describen "cómo debería verse" la interfaz para un estado dado.
import 'package:flutter/material.dart';
import 'features/ppg_capture/ui/scan_page.dart';

/// Entry-point de la app (demo).
///
/// Nota de arquitectura (front/back):
/// - Este repo es **frontend móvil** (Flutter). Su "backend" real es el
///   dispositivo BLE (reloj/sensor) que transmite datos PPG.
/// - El frontend "consume el backend" leyendo características BLE.
///   No hay servidor HTTP en este repo.
void main() {
  runApp(const MyApp());
}

/// App raíz.
///
/// `StatelessWidget` es un widget inmutable: no guarda estado interno.
/// Su método `build` devuelve la raíz del árbol de widgets.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  /// `build` es llamado por Flutter cuando necesita pintar o repintar.
  /// - `context` permite acceder a info del árbol (tema, tamaño, etc.).
  /// - Retornamos un `MaterialApp`, que configura el look&feel Material.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // `title` es usado por el SO / task switcher.
      title: 'PPG Capture',
      // `ThemeData` configura colores/estilos globales.
      theme: ThemeData(useMaterial3: true),
      // `home` es la primera pantalla visible.
      home: const ScanPage(),
    );
  }
}
