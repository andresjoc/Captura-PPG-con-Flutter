import 'package:flutter/material.dart';
import 'features/ppg_capture/ui/scan_page.dart';

/// Entry-point de la app (demo).
void main() {
  runApp(const MyApp());
}

/// App raíz.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PPG Capture',
      theme: ThemeData(useMaterial3: true),
      home: const ScanPage(),
    );
  }
}
