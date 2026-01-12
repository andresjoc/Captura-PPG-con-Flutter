# 📡 PPG Capture (Flutter) — Multi-Watch Architecture (Drivers)

Este repositorio contiene una app Flutter para **capturar PPG crudo** (photoplethysmography) desde relojes vía **Bluetooth Low Energy (BLE)**, **visualizarlo en tiempo real** y **exportar un CSV**.  
El proyecto está diseñado para soportar **múltiples relojes** mediante un sistema de **drivers** (adaptadores por dispositivo).

> ✅ Actualmente incluye driver para **PineTime (InfiniTime)**.  
> 🔜 En el futuro se agregan nuevos relojes creando un driver nuevo sin reescribir el controller ni la UI.

---

## ✨ Funcionalidades

- 🔍 Escaneo BLE y selección de dispositivo
- 🔗 Conexión BLE
- 🧪 Captura de señal PPG cruda:
  - vía **READ polling** (ej. PineTime)
  - o vía **NOTIFY subscription** (para relojes que lo soporten)
- 🔄 “Priming” (enganche inicial) para evitar stream congelado/snapshots
- 🧠 Decodificación y (opcional) reconstrucción de señal:
  - con agregación por solapes (ring-buffer)
  - o sin procesamiento (payload directo)
- 📈 Gráfica en tiempo real (ventana deslizante)
- 💾 Grabación automática por **90 segundos** desde el primer dato válido
- 🔐 Escritura segura: se escribe a `*.tmp.csv` y solo se renombra a `*.csv` si completa
- 📤 Compartir CSV desde la app
- 🔁 Re-sincronización (resync) desde UI

---

## 🧩 Cómo está dividido el proyecto (visión general)

El proyecto está organizado como un mini-SDK dentro de `lib/features/ppg_capture/`:

- `ui/`  
  Pantallas Flutter (Scan + Captura). **No contienen lógica BLE/PPG**, solo consumen streams.

- `controller/`  
  `PpgCaptureController`: “API interna” que coordina conexión, priming, captura, CSV y estados.

- `drivers/`  
  Drivers por reloj: definen UUIDs, método (READ vs NOTIFY), decoder y si necesita agregación.

- `data/`  
  Infraestructura: BLE wrapper y CSV recorder.

- `domain/`  
  Algoritmos puros (decoder / agregador por solapes).

- `models/`  
  Estados y modelos de datos.

---

## 📁 Estructura de carpetas

```text
lib/
  main.dart
  features/
    ppg_capture/
      controller/
        ppg_capture_controller.dart
      data/
        ble_service.dart
        csv_recorder.dart
      domain/
        ppg_aggregator.dart
        ppg_decoder.dart
      drivers/
        ppg_device_driver.dart
        pinetime_driver.dart
      models/
        ppg_sample.dart
        capture_status.dart
      ui/
        scan_page.dart
        ppg_page.dart
```

---

## ✅ Requisitos

### Plataforma

- ✅ Android 8+ (recomendado Android 10+)

### Permisos

- Bluetooth activado
- Ubicación activada (Android requiere esto para escaneo BLE)

### Dispositivo (actual)

- PineTime con firmware InfiniTime versión modificada (https://github.com/andresjoc/InfiniTime) que expone el servicio PPG :
  - Service: `0000180e-0000-1000-8000-00805f9b34fb`
  - Char: `00002a39-0000-1000-8000-00805f9b34fb`
  - Propiedad: `read`

---

## 📦 Dependencias

En `pubspec.yaml`:

```yaml
dependencies:
  flutter:
    sdk: flutter

  flutter_reactive_ble: ^5.3.1
  fl_chart: ^0.68.0
  permission_handler: ^11.3.1
  path_provider: ^2.1.4
  share_plus: ^10.0.2
```

---

## 🔐 Permisos Android (Manifest)

En `android/app/src/main/AndroidManifest.xml`:

```xml
<!-- Android 12+ -->
<uses-permission
    android:name="android.permission.BLUETOOTH_SCAN"
    android:usesPermissionFlags="neverForLocation" />

<uses-permission
    android:name="android.permission.BLUETOOTH_CONNECT" />

<!-- Android <= 11 -->
<uses-permission
    android:name="android.permission.ACCESS_FINE_LOCATION"
    android:maxSdkVersion="30" />

<uses-permission
    android:name="android.permission.BLUETOOTH"
    android:maxSdkVersion="30" />

<uses-permission
    android:name="android.permission.BLUETOOTH_ADMIN"
    android:maxSdkVersion="30" />
```

> Además, los permisos se solicitan en runtime en `ScanPage`.

---

## 🚀 Quick Start

```bash
git clone <repo>
cd <repo>
flutter pub get
flutter run
```

1. Abre la app
2. Otorga permisos
3. Selecciona el reloj BLE (en este caso solamente está desarrollado para PineTime)
4. La captura inicia automáticamente al llegar el primer dato válido
5. Espera 90s para que se genere el CSV (Si no se espera, el archivo no se guarda)
6. Comparte el archivo con el botón de Share

---

## 🧠 Qué es “Priming” y por qué existe

“Priming” es un **enganche inicial**: la app hace lecturas rápidas (o espera notificaciones) hasta verificar que el payload **realmente cambia**, ya que el PineTime maneja un buffer al realizar las lecturas.

Esto evita problemas comunes:

- stream que inicia devolviendo snapshots repetidos
- sincronización incorrecta si el sensor ya estaba activo
- falsa sensación de “no llegan datos”

Si falla, la app marca error y sugiere usar **Re-sincronizar**.

---

## 📄 Formato del CSV

Se genera cuando la captura completa los 90s.

```csv
time,value
1699999999.123456,52341
1699999999.173456,52350
...
```

- `time`: epoch seconds (aproximado con `dt`)
- `value`: sample crudo (int)

⚠️ El timestamp por sample ya que el buffer impide conocer el tiempo exacto de captura de cada muestra.

---

## 🧱 Arquitectura “Drivers” (lo importante)

El sistema de drivers permite agregar relojes sin reescribir el proyecto.

### Driver = Adaptador por reloj

Un driver define:

- UUIDs del servicio y característica
- si usa `READ` (polling) o `NOTIFY` (suscripción)
- tamaño mínimo esperado del payload
- cómo decodificar bytes → samples
- si requiere agregación por solapes (como es el caso del PineTime)
- `safetyTail` (por ejemplo, PineTime ignora los últimos 10 samples por estabilidad)

### Driver incluido: PineTime

Archivo:

- `drivers/pinetime_driver.dart`

---

## ➕ Cómo agregar un reloj nuevo

1. Crear archivo driver:
   `lib/features/ppg_capture/drivers/mi_reloj_driver.dart`

2. Implementar `PpgDeviceDriver`:

- `serviceUuid`, `characteristicUuid`
- `usesNotify`
- `decodeSamples(raw)`
- `needsAggregation` (false si no hay solapes)
- `safetyTail`

3. En `ui/ppg_page.dart` elegir el driver:

```dart
final driver = MiRelojDriver();
controller = PpgCaptureController(
  driver: driver,
  aggregator: driver.needsAggregation ? PpgAggregator() : null,
  ...
);
```

✅ La UI y el controller se mantienen iguales.

---

## 🛠️ Troubleshooting

### “Stream pegado (paquete repetido)”

- Android/BLE puede devolver el mismo payload repetido.
- Solución: usar **Re-sincronizar**.

### “No está llegando info (misses=…)”

- mala conexión BLE
- sensor detenido
- demasiados timeouts/errores seguidos
- Solución: reintentar, acercar el reloj, reiniciar BLE, usar resync.

### No se guardó CSV

El CSV **solo se guarda si completa** los 90s.  
Si hay error o se sale antes, se borra `*.tmp.csv` para evitar datasets corruptos.

---

## 🔧 Configuración útil

En `PpgCaptureController` (creación en `PpgPage`) se puede ajustar:

- `pollMs` (READ polling interval)
- `recordSeconds` (duración dataset)
- `windowSeconds` (ventana gráfica)
- `dt` (delta usado para eje X y CSV)

---

## 📜 Licencia

Pendiente

---
