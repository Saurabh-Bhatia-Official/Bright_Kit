import '../models/sensor_models.dart';
import '../models/tool_module.dart';

/// Snapshot of device hardware/OS details shown in System Info & PDF reports.
class DeviceSnapshot {
  const DeviceSnapshot({
    required this.model,
    required this.osName,
    required this.osVersion,
    required this.platform,
    this.details = const {},
  });

  final String model;
  final String osName;
  final String osVersion;
  final String platform;
  final Map<String, String> details;
}

/// Snapshot of battery level and charging state.
class BatterySnapshot {
  const BatterySnapshot({
    required this.levelPercent,
    required this.stateLabel,
    this.temperatureC,
    this.healthLabel,
  });

  final int levelPercent;
  final String stateLabel;
  final double? temperatureC;
  final String? healthLabel;
}

/// Snapshot of GPS/location reading.
class LocationSnapshot {
  const LocationSnapshot({
    required this.latitude,
    required this.longitude,
    required this.altitudeM,
    required this.speedMps,
    required this.accuracyM,
    required this.timestamp,
  });

  final double latitude;
  final double longitude;
  final double altitudeM;
  final double speedMps;
  final double accuracyM;
  final DateTime timestamp;
}

/// Abstract hardware gateway so every plugin is isolated behind an interface.
///
/// Matches PRD section 10 & 16: enables clean mocking in automated tests and
/// shields the app from unmaintained or platform-restricted plugins.
abstract class HardwareService {
  String get platformName;

  Future<Support> accelerometerSupport();
  Stream<Vec3> accelerometerStream({Duration samplingPeriod});

  Future<Support> gyroscopeSupport();
  Stream<Vec3> gyroscopeStream({Duration samplingPeriod});

  Future<Support> magnetometerSupport();
  Stream<Vec3> magnetometerStream({Duration samplingPeriod});

  Future<Support> barometerSupport();
  Stream<double> barometerHpaStream({Duration samplingPeriod});

  Future<Support> ambientLightSupport();
  Future<Support> proximitySupport();
  Future<Support> microphoneSupport();
  Future<Support> cameraSupport();
  Future<Support> locationSupport();
  Future<LocationSnapshot?> getCurrentLocation();
  Stream<LocationSnapshot> locationStream();

  Future<Support> temperatureHumiditySupport();
  Future<Support> wearableHealthSupport();
  Future<Support> nfcSupport();
  Future<Support> bluetoothLeSupport();
  Future<Support> usbSerialSupport();
  Future<Support> biometricsSupport();
  Future<Support> vibrationSupport();
  Future<void> triggerVibration();

  Future<DeviceSnapshot> getDeviceSnapshot();
  Future<BatterySnapshot> getBatterySnapshot();
  Future<List<String>> getConnectivityTypes();
}
