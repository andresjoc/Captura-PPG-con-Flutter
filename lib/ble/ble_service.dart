import 'dart:async';
import 'package:flutter_reactive_ble/flutter_reactive_ble.dart';

class BleService {
  final FlutterReactiveBle ble = FlutterReactiveBle();

  Stream<DiscoveredDevice> scan() {
    return ble.scanForDevices(
      withServices: const [],
      scanMode: ScanMode.lowLatency,
    );
  }

  Stream<ConnectionStateUpdate> connect(String deviceId) {
    return ble.connectToDevice(
      id: deviceId,
      connectionTimeout: const Duration(seconds: 10),
    );
  }

  Future<List<int>> readChar({
    required String deviceId,
    required Uuid serviceId,
    required Uuid characteristicId,
  }) {
    final qc = QualifiedCharacteristic(
      deviceId: deviceId,
      serviceId: serviceId,
      characteristicId: characteristicId,
    );
    return ble.readCharacteristic(qc);
  }
}
