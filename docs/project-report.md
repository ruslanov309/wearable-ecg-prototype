# Wearable ECG Prototype — Engineering Report

**Ruslan Sitdikov · First-year master's practice project · 2026**

The team set out to build a wearable recorder that could acquire ECG, save measurements, and relay data to a phone or computer. I worked on the acquisition electronics and component selection, then developed the Android companion app. The project combined two hardware tracks and a mobile client.

## Hardware development

| Work | Components | Outcome |
| --- | --- | --- |
| Experimental bench prototype | ESP32 DevKit, AD8232 ECG module, electrodes and a TP4056 charger module in the component shortlist | Assembled and brought up the prototype, captured and saved a single-channel ECG signal, and used the setup to test wireless transfer. |
| Custom PCB design | ADS1292R analog front end, nRF52832 wireless SoC, USB-C power input, battery charging and regulation, and microSD | Created the KiCad schematic and a 76 × 40 mm two-layer board design sized for the enclosure. Checked footprints, decoupling placement and connector access. |

I reviewed five international ECG devices and used the comparison to help define acquisition requirements. I considered electrode contact, input protection, rejection of common-mode interference and retention of recordings during a connection drop. On the bench, I checked how contact quality, movement and electrical interference affected the signal. I saved samples for subsequent digital filtering by the team.

[View schematic (PDF)](../hardware/ecg-schematic.pdf)

![KiCad render of the custom ECG PCB](../hardware/pcb-render.png)

*KiCad PCB render from the practice report. The board design and the ESP32-based test setup were separate stages of the project.*

## Mobile app and integration

The Flutter app subscribes to BLE notifications, parses incoming samples and updates a scrolling chart. It keeps a local recording history and saves completed sessions as CSV files. The event editor supports timestamped entries with optional durations and notes. Preferences control language, accessibility and notifications. I implemented the screens using the team's interface mockups and used ChatGPT to help learn and troubleshoot Flutter and Dart during development.

I tested connection loss and recovery at different distances and with obstacles, then worked on automatic reconnection in the Android app. I also tested saving a recording fragment on the ESP32 while disconnected and transferring a longer recording to a local Wi-Fi server. These were system-level experiments. The recording path in this source snapshot saves CSV files locally on Android.

## Selected work from the team tracker

| Area | Work assigned to me | Tracker rows |
| --- | --- | --- |
| Research and requirements | Reviewed international devices, specified acquisition requirements and selected components. | 4, 11, 25, 40 |
| Hardware bring-up | Assembled the test setup, programmed the microcontroller for bring-up, captured ECG and saved the signal for filtering. | 42–43, 47 |
| Flutter implementation | Built and refined the home, events, profile, settings and instructions screens. | 56, 58–61, 87–91, 95–97 |
| Wireless integration and testing | Transferred and plotted ECG samples, tested offline device storage, BLE range and reconnection, and transferred a longer recording over Wi-Fi. | 65–66, 76, 78–81 |
| Error handling | Documented alert conditions and implemented handling for prototype failure states in Dart. | 67–69, 71–74 |

The tracker records 34 completed tasks assigned individually to me and three completed tasks assigned to the whole team. The project also drew on teammates' work in firmware, enclosure and interface design, and signal processing. The schematic PDF and 3D render are the hardware artifacts available in this repository. The test outcomes here describe the practice project and cover bench-level acquisition and integration.
