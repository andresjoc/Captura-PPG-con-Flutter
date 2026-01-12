import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_reactive_ble/flutter_reactive_ble.dart';
import 'package:permission_handler/permission_handler.dart';

import '../data/ble_service.dart';
import 'ppg_page.dart';

/// UI demo: escanear BLE y abrir la pantalla de captura.
class ScanPage extends StatefulWidget {
  const ScanPage({super.key});
  @override
  State<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends State<ScanPage> {
  final BleService ble = BleService();
  StreamSubscription<DiscoveredDevice>? _sub;

  final Map<String, DiscoveredDevice> _devices = {};
  bool scanning = false;

  @override
  void initState() {
    super.initState();
    _requestPermsThenScan();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  Future<void> _requestPermsThenScan() async {
    await [
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
      Permission.locationWhenInUse,
    ].request();

    await _startScan();
  }

  Future<void> _startScan() async {
    await _sub?.cancel();
    setState(() {
      scanning = true;
      _devices.clear();
    });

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
