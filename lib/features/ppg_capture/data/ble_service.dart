import 'package:flutter_reactive_ble/flutter_reactive_ble.dart';

/// Wrapper para BLE.
/// Centraliza el uso del plugin y facilita migrar a otro en el futuro.
class BleService {
  /// Instancia del plugin (capa de acceso al hardware BLE).
  final FlutterReactiveBle _ble = FlutterReactiveBle();

  /// Escaneo BLE: devuelve un Stream de dispositivos hallados.
  Stream<DiscoveredDevice> scan() {
    return _ble.scanForDevices(
      withServices: const [],
      scanMode: ScanMode.lowLatency,
    );
  }

  /// Conexión BLE: emite cambios de estado (conectando, conectado, etc.).
  Stream<ConnectionStateUpdate> connect(String deviceId) {
    return _ble.connectToDevice(
      id: deviceId,
      connectionTimeout: const Duration(seconds: 12),
    );
  }

  /// Lectura puntual de característica (READ).
  Future<List<int>> readChar({
    required String deviceId,
    required Uuid serviceId,
    required Uuid characteristicId,
  }) async {
    final q = QualifiedCharacteristic(
      serviceId: serviceId,
      characteristicId: characteristicId,
      deviceId: deviceId,
    );
    return _ble.readCharacteristic(q);
  }

  /// Stream de NOTIFY / INDICATE para dispositivos que expongan data por suscripción.
  /// En Flutter, un `Stream` permite reaccionar a cada paquete entrante sin polling.
  Stream<List<int>> subscribeChar({
    required String deviceId,
    required Uuid serviceId,
    required Uuid characteristicId,
  }) {
    final q = QualifiedCharacteristic(
      serviceId: serviceId,
      characteristicId: characteristicId,
      deviceId: deviceId,
    );
    return _ble.subscribeToCharacteristic(q);
  }
}
