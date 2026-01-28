import 'dart:async';
import 'package:flutter_reactive_ble/flutter_reactive_ble.dart';

/// Servicio BLE "genérico" fuera del feature.
///
/// Este archivo vive en `lib/ble` (capa compartida). Expone operaciones
/// básicas (scan/connect/read). En Flutter, el `Stream<T>` es una secuencia
/// asíncrona de eventos: se puede `listen(...)` y reaccionar cada vez que
/// llega un evento (ej. un dispositivo encontrado).
class BleService {
  /// Instancia del plugin; encapsula el acceso a Bluetooth.
  final FlutterReactiveBle ble = FlutterReactiveBle();

  /// Inicia un escaneo y devuelve un Stream de dispositivos detectados.
  ///
  /// `withServices: const []` = no filtra por UUID.
  /// `ScanMode.lowLatency` prioriza rapidez sobre consumo.
  Stream<DiscoveredDevice> scan() {
    return ble.scanForDevices(
      withServices: const [],
      scanMode: ScanMode.lowLatency,
    );
  }

  /// Intenta conectar a un dispositivo; emite actualizaciones de estado.
  Stream<ConnectionStateUpdate> connect(String deviceId) {
    return ble.connectToDevice(
      id: deviceId,
      connectionTimeout: const Duration(seconds: 10),
    );
  }

  /// Lee una característica BLE una sola vez (READ).
  ///
  /// `required` en Dart indica parámetros obligatorios (nombrados).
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
