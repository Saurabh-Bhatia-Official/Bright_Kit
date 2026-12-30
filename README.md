# Bright Kit

> **One Kit. Many Possibilities.**

Offline-first, cross-platform Flutter toolbox containing **95 self-contained tools** across Calculators, Unit Converters, Sensor Tools, and Device Diagnostics.

## Architecture

- **UI**: Flutter, Material 3 (Light, Dark, High-Contrast Light/Dark, plus Pro themes)
- **State management**: Riverpod 3 (`Notifier` / `NotifierProvider`)
- **Responsive shell**: Bottom `NavigationBar` (phones `< 720dp`), `NavigationRail` (tablets), extended sidebar rail (desktop/web `>= 1100dp`) + desktop `Ctrl+K` / `/` search shortcut
- **Tool catalogue**: Single `ToolCatalog` registry using the PRD `ToolModule` contract (`id`, `title`, `category`, `checkSupport()`, `build()`) — powers Home, Search, Category lists, and guided Full Check
- **Local storage**:
  - Canonical Drift SQLite schema for all 8 PRD tables in [drift_schema.dart](lib/core/database/drift_schema.dart): `favourites`, `calculation_history`, `sensor_sessions`, `sensor_samples`, `test_reports`, `test_results`, `custom_units`, `cached_rates`
  - Cross-platform `ToolboxRepository` backed by `SharedPreferences` for zero-friction Web/Desktop/Mobile runtime, with `InMemoryToolboxRepository` for tests
- **Precision math**: All finance/currency calculations use `Decimal` arithmetic (`decimal` + `rational`), never floating point
- **Localization**: English (`en`), Hindi (`hi`), and Marathi (`mr`)
- **Hardware abstraction**: Every plugin is isolated behind `HardwareService` with `RealHardwareService` (`sensors_plus`, `geolocator`, `device_info_plus`, `battery_plus`, `connectivity_plus`) and `MockHardwareService` (used in tests and desktop/web simulation mode)

## Feature Modules

| Category | Count | Highlights |
| --- | --- | --- |
| Calculators | 31 | Standard, Scientific, Programmer (BIN/OCT/DEC/HEX/bitwise), Expression Evaluator, Percentage, Fraction, Ratio, Average, Equation Solver, Matrix, Statistics, Graph Plotter (`fl_chart`), EMI, SI, CI, SIP, GST, Discount, Margin, Tip/Split, BMI, BMR, Water Intake (with non-medical disclaimer), Age, Date Diff, Add/Subtract Days, Work Hours, Ohm's Law, Resistor Colour Code, Electrical Power, LED Resistor |
| Converters | 26 | 12 Physical, 5 Digital (Data Size, Data Rate, Number Base, Base64/URL, HEX/RGB/HSL), 5 Everyday, 3 Regional (State-specific Indian Land Units, Lakh/Crore Formatter, Number to Words in EN/HI/MR), Currency with offline cache & live refresh + custom units + pinned favourite pairs |
| Sensors | 25 | Live `fl_chart` graph, min/max/avg, pause/resume, calibrate, configurable sampling rate, CSV export, Spirit Level bubble, Compass dial, Vibration, G-Force, Steps, Gyro, Barometer/Altitude, GPS Trip Log, Sound/FFT/Tuner & native plugin adapter cards (Lux, Proximity, Temp/Humidity, Camera/QR/Magnifier/Colour Picker, Health Connect/HealthKit, NFC, BLE, USB Serial) |
| Device Tests | 13 | Display (dead pixel/gradient/burn-in), Touch grid + multi-touch, Speaker, Microphone, Cameras & Flash, Vibration, Buttons & Keyboard, Sensors health, Connectivity & ping, Battery, Biometrics, System Info, CPU/Mem/Sort Performance Benchmark + guided **Full Check** wizard & shareable **PDF Report** |

## Optional Mobile/Native Plugin Adapters

To keep all 6 platforms (`android`, `ios`, `web`, `windows`, `macos`, `linux`) compiling cleanly out of the box, platform-restricted or mobile-only capabilities are routed through clean interfaces in `lib/core/hardware/`:

- `camera` / `mobile_scanner` — Live QR, magnifier, colour picker & camera test
- `record` / `audioplayers` — Live microphone FFT, dB meter, recorder & stereo sweep
- `flutter_blue_plus` — Bluetooth LE scanner & GATT reads
- `nfc_manager` — NFC tag details
- `health` — Health Connect (Android) / HealthKit (iOS)
- `local_auth` — System biometrics prompt
- `flutter_libserialport` / `usb_serial` — USB & serial sensor boards
- Native platform channels for Android `TYPE_LIGHT` & `TYPE_PROXIMITY`

## Development

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

## Privacy & Disclaimers

- Offline-first; no account required.
- Permission rationale dialog shown before opening sensitive tools.
- Sensors automatically pause when screens close or the app moves to the background.
- Readings are indicative only, not for medical, legal, or industrial safety use. Software tests cannot detect every hardware fault.
