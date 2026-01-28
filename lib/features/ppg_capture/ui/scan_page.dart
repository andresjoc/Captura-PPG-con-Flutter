import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_reactive_ble/flutter_reactive_ble.dart';
import 'package:permission_handler/permission_handler.dart';

import '../data/ble_service.dart';
import 'ppg_page.dart';

/// UI demo: escanear BLE y abrir la pantalla de captura.
///
/// ================== FRONT vs BACK (en ESTA pantalla) ==================
/// FRONT (Flutter UI):
/// - Todo lo que vive en este archivo es **frontend**: widgets, botones,
///   layout, navegación y renderizado de listas.
/// - Flutter es declarativo: el método `build` describe "cómo se ve" la UI
///   según el estado actual (_devices, scanning).
///
/// BACK (en este repo):
/// - No hay backend HTTP aquí. El "backend" efectivo es el **hardware BLE**
///   (el reloj/sensor que emite datos).
/// - Esta pantalla "consume el backend" llamando a `BleService.scan()`,
///   que produce un Stream de dispositivos encontrados.
///
/// Resumen del flujo en esta pantalla:
/// UI (frontend) -> BleService.scan() -> plugin BLE -> dispositivos físicos.
/// ======================================================================
class ScanPage extends StatefulWidget {
  const ScanPage({super.key});
  @override
  State<ScanPage> createState() => _ScanPageState();
}

/// `State` mantiene estado mutable asociado a un `StatefulWidget`.
/// Flutter separa la clase de widget (inmutable) de la clase de estado
/// (mutable) para facilitar la reconstrucción del árbol.
class _ScanPageState extends State<ScanPage> {
  final BleService ble = BleService();
  StreamSubscription<DiscoveredDevice>? _sub;

  final Map<String, DiscoveredDevice> _devices = {};
  bool scanning = false;

  @override
  void initState() {
    super.initState();
    // `initState` es el lugar correcto para iniciar tareas async iniciales.
    _requestPermsThenScan();
  }

  @override
  void dispose() {
    // `dispose` libera recursos (streams, controllers, etc.).
    _sub?.cancel();
    super.dispose();
  }

  Future<void> _requestPermsThenScan() async {
    // `await` pausa la función async hasta completar la Future.
    await [
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
      Permission.locationWhenInUse,
    ].request();

    await _startScan();
  }

  Future<void> _startScan() async {
    await _sub?.cancel();
    // `setState` notifica a Flutter que el estado cambió y debe repintar.
    setState(() {
      scanning = true;
      _devices.clear();
    });

    // `listen` suscribe al Stream: cada dispositivo encontrado actualiza el UI.
    // BACKEND CONSUMIDO: `ble.scan()` inicia el escaneo BLE en el hardware
    // y emite dispositivos detectados (fuera de la UI).
    _sub = ble.scan().listen(
      (d) {
        setState(() => _devices[d.id] = d);
      },
      onError: (e) {
        setState(() => scanning = false);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error escaneando: $e')));
      },
    );

    Future.delayed(const Duration(seconds: 10), () async {
      if (!mounted) return;
      await _sub?.cancel();
      setState(() => scanning = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    // `build` debe ser un método "puro": usa el estado actual para crear UI.
    final list = _devices.values.toList()
      ..sort((a, b) => b.rssi.compareTo(a.rssi));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Escanear BLE'),
        actions: [
          IconButton(
            onPressed: scanning ? null : _startScan,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: ListView.separated(
        itemCount: list.length + 1,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (context, i) {
          if (i == 0) {
            return ListTile(
              title: Text(scanning ? 'Escaneando…' : 'Escaneo detenido'),
              subtitle: Text('${list.length} dispositivos'),
            );
          }

          final d = list[i - 1];
          final name = d.name.isNotEmpty ? d.name : '(sin nombre)';

          return ListTile(
            title: Text(name),
            subtitle: Text('id: ${d.id} • RSSI: ${d.rssi}'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              // FRONT -> BACK (navegación): al seleccionar un dispositivo BLE,
              // se navega a `PpgPage` y se **pasa el objeto `d`** (dispositivo)
              // para que esa pantalla inicie la captura sobre ese hardware.
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => PpgPage(device: d)),
              );
            },
          );
        },
      ),
    );
  }
}
