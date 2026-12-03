# Wearable ECG Prototype

**Ruslan Sitdikov · First-year master's team project · 2026**  
**Role:** Circuit design and Android app development over a seven-month project.

I joined the project to work on the ECG acquisition electronics and took on the Android app as the team moved toward a working prototype. I assembled an ESP32-based test setup, captured a single-channel ECG signal, and built the Flutter app that received and plotted the samples live over Bluetooth Low Energy (BLE).

[Engineering report](docs/project-report.md) · [KiCad schematic (PDF)](hardware/ecg-schematic.pdf) · [PCB render](hardware/pcb-render.png)

## My contributions

- **Circuit design:** Defined acquisition requirements, selected components, and designed a 76 × 40 mm two-layer PCB in KiCad around the ADS1292R analog front end and nRF52832. The design includes battery charging, power regulation and a microSD interface.
- **Prototype testing:** Assembled and brought up a separate ESP32 DevKit and AD8232 bench prototype. Captured and saved ECG data, tested BLE range and reconnection, and verified transfer of a longer recording to a local server over Wi-Fi.
- **Android app:** Built the companion app in Flutter and Dart. Implemented BLE scanning and reconnection, live waveform plotting, local CSV session storage, and a timestamped event log. Added prototype alerts for low battery, signal loss and poor electrode contact, along with settings and troubleshooting screens.

## App screens

<p>
  <img src="docs/app-monitor.png" width="205" alt="ECG monitor screen from the practice report, shown during Bluetooth reconnection">
  <img src="docs/app-event.png" width="205" alt="Event editor with event type, time and optional notes">
  <img src="docs/app-instructions.png" width="205" alt="Troubleshooting menu for electrodes, battery, device memory and signal loss">
</p>

Screenshots are from the practice report. The app offers English during onboarding and in Settings.

## Run on Android

Use the Flutter 3.44.0 toolchain recorded by the project (Dart 3.12), an Android SDK, and an Android phone with USB debugging enabled. From the repository root, run:

```bash
flutter pub get
flutter run
```

Select **English** on the first launch. Use sample values for the local profile when exploring the UI. You can browse the screens and try the event editor without a peripheral. Live plotting and recording require a compatible BLE device running the project's prototype firmware and Bluetooth permissions on the phone.

Run the included Dart and Flutter tests with `flutter test`. The publication copy contains the Android app and hardware design documents. The PCB is documented as a design, while the ESP32/AD8232 bench prototype was used for signal acquisition and integration tests. This is an academic engineering prototype for demonstration and evaluation.
