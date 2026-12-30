import 'dart:async';
import 'dart:math' as math;

import '../models/sensor_models.dart';
import '../models/tool_module.dart';
import 'hardware_interfaces.dart';

/// Deterministic mock hardware service used for automated tests and desktop
/// sensor demos when real hardware sensors are unavailable.
class MockHardwareService implements HardwareService {
  @override
  String get platformName => 'Simulated';

  @override
  Future<Support> accelerometerSupport() async => const Support.supported();

  @override
  Stream<Vec3> accelerometerStream({
    Duration samplingPeriod = const Duration(milliseconds: 50),
  }) {
    var t = 0.0;
    return Stream.periodic(samplingPeriod, (_) {
      t += 0.12;
      return Vec3(
        math.sin(t) * 1.4,
        math.cos(t * 0.7) * 0.9,
        9.81 + math.sin(t * 1.8) * 0.25,
      );
    });
  }

  @override
  Future<Support> gyroscopeSupport() async => const Support.supported();

  @override
  Stream<Vec3> gyroscopeStream({
    Duration samplingPeriod = const Duration(milliseconds: 50),
  }) {
    var t = 0.0;
    return Stream.periodic(samplingPeriod, (_) {
      t += 0.1;
      return Vec3(
        math.sin(t) * 0.45,
        math.cos(t * 1.1) * 0.35,
        math.sin(t * 0.5) * 0.2,
      );
    });
  }

  @override
  Future<Support> magnetometerSupport() async => const Support.supported();

  @override
  Stream<Vec3> magnetometerStream({
    Duration samplingPeriod = const Duration(milliseconds: 50),
  }) {
    var t = 0.0;
    return Stream.periodic(samplingPeriod, (_) {
      t += 0.06;
      return Vec3(
        math.cos(t) * 32.0,
        math.sin(t) * 32.0,
        -24.0 + math.sin(t * 2) * 1.8,
      );
    });
  }

  @override
  Future<Support> barometerSupport() async => const Support.supported();

  @override
  Stream<double> barometerHpaStream({
    Duration samplingPeriod = const Duration(milliseconds: 200),
  }) {
    var t = 0.0;
    return Stream.periodic(samplingPeriod, (_) {
      t += 0.1;
      return 1013.25 + math.sin(t) * 0.35;
    });
  }

  @override
  Future<Support> ambientLightSupport() async => const Support.supported();
  @override
  Future<Support> proximitySupport() async => const Support.supported();
  @override
  Future<Support> microphoneSupport() async => const Support.supported();
  @override
  Future<Support> cameraSupport() async => const Support.supported();
  @override
  Future<Support> locationSupport() async => const Support.supported();

  @override
  Future<LocationSnapshot?> getCurrentLocation() async => LocationSnapshot(
        latitude: 18.5204,
        longitude: 73.8567,
        altitudeM: 560.0,
        speedMps: 0.0,
        accuracyM: 6.5,
        timestamp: DateTime.now(),
      );

  @override
  Stream<LocationSnapshot> locationStream() {
    var step = 0;
    return Stream.periodic(const Duration(seconds: 1), (_) {
      step++;
      return LocationSnapshot(
        latitude: 18.5204 + step * 0.0001,
        longitude: 73.8567 + step * 0.0001,
        altitudeM: 560.0 + math.sin(step * 0.2) * 2.0,
        speedMps: 1.4,
        accuracyM: 5.0,
        timestamp: DateTime.now(),
      );
    });
  }

  @override
  Future<Support> temperatureHumiditySupport() async =>
      const Support.supported();
  @override
  Future<Support> wearableHealthSupport() async => const Support.supported();
  @override
  Future<Support> nfcSupport() async => const Support.supported();
  @override
  Future<Support> bluetoothLeSupport() async => const Support.supported();
  @override
  Future<Support> usbSerialSupport() async => const Support.supported();
  @override
  Future<Support> biometricsSupport() async => const Support.supported();
  @override
  Future<Support> vibrationSupport() async => const Support.supported();

  @override
  Future<void> triggerVibration() async {}

  @override
  Future<DeviceSnapshot> getDeviceSnapshot() async => const DeviceSnapshot(
        model: 'Toolbox Reference Device',
        osName: 'Simulated OS',
        osVersion: '1.0',
        platform: 'Simulated',
        details: {
          'CPU Cores': '8',
          'RAM': '8 GB',
          'Storage': '128 GB',
          'Refresh Rate': '60 Hz',
        },
      );

  @override
  Future<BatterySnapshot> getBatterySnapshot() async => const BatterySnapshot(
        levelPercent: 84,
        stateLabel: 'Discharging',
        temperatureC: 31.2,
        healthLabel: 'Good',
      );

  @override
  Future<List<String>> getConnectivityTypes() async => const ['WIFI'];
}
