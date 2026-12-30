import 'dart:async';

import 'package:battery_plus/battery_plus.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../models/sensor_models.dart';
import '../models/tool_module.dart';
import 'hardware_interfaces.dart';

/// Production hardware adapter backed by verified cross-platform plugins:
/// `sensors_plus`, `geolocator`, `device_info_plus`, `battery_plus`,
/// and `connectivity_plus`.
///
/// Follows the PRD section 8 platform capability matrix cleanly.
class RealHardwareService implements HardwareService {
  final Battery _battery = Battery();
  final DeviceInfoPlugin _deviceInfo = DeviceInfoPlugin();
  final Connectivity _connectivity = Connectivity();

  bool get _isAndroid => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  bool get _isIOS => !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;
  bool get _isWindows => !kIsWeb && defaultTargetPlatform == TargetPlatform.windows;
  bool get _isMacOS => !kIsWeb && defaultTargetPlatform == TargetPlatform.macOS;
  bool get _isLinux => !kIsWeb && defaultTargetPlatform == TargetPlatform.linux;

  @override
  String get platformName {
    if (kIsWeb) return 'Web';
    return switch (defaultTargetPlatform) {
      TargetPlatform.android => 'Android',
      TargetPlatform.iOS => 'iOS',
      TargetPlatform.windows => 'Windows',
      TargetPlatform.macOS => 'macOS',
      TargetPlatform.linux => 'Linux',
      TargetPlatform.fuchsia => 'Fuchsia',
    };
  }

  @override
  Future<Support> accelerometerSupport() async {
    if (_isAndroid || _isIOS) return const Support.supported();
    if (kIsWeb || _isWindows) {
      return const Support.partial('Requires device motion hardware / browser permission');
    }
    return const Support.unsupported('Motion sensors unavailable on this desktop OS');
  }

  @override
  Stream<Vec3> accelerometerStream({
    Duration samplingPeriod = const Duration(milliseconds: 50),
  }) {
    return accelerometerEventStream(samplingPeriod: samplingPeriod)
        .map((e) => Vec3(e.x, e.y, e.z))
        .handleError((_) {});
  }

  @override
  Future<Support> gyroscopeSupport() async {
    if (_isAndroid || _isIOS) return const Support.supported();
    if (kIsWeb || _isWindows) {
      return const Support.partial('Limited support depending on hardware');
    }
    return const Support.unsupported('Gyroscope unavailable on this platform');
  }

  @override
  Stream<Vec3> gyroscopeStream({
    Duration samplingPeriod = const Duration(milliseconds: 50),
  }) {
    return gyroscopeEventStream(samplingPeriod: samplingPeriod)
        .map((e) => Vec3(e.x, e.y, e.z))
        .handleError((_) {});
  }

  @override
  Future<Support> magnetometerSupport() async {
    if (_isAndroid || _isIOS) return const Support.supported();
    if (_isWindows) {
      return const Support.partial('Available only on devices with compass hardware');
    }
    return const Support.unsupported('Magnetometer unavailable on this platform');
  }

  @override
  Stream<Vec3> magnetometerStream({
    Duration samplingPeriod = const Duration(milliseconds: 50),
  }) {
    return magnetometerEventStream(samplingPeriod: samplingPeriod)
        .map((e) => Vec3(e.x, e.y, e.z))
        .handleError((_) {});
  }

  @override
  Future<Support> barometerSupport() async {
    if (_isAndroid || _isIOS) {
      return const Support.partial('Available only if device includes a barometer');
    }
    if (_isWindows) {
      return const Support.partial('Available only on select Windows tablets/laptops');
    }
    return const Support.unsupported('Barometer not exposed on this platform');
  }

  @override
  Stream<double> barometerHpaStream({
    Duration samplingPeriod = const Duration(milliseconds: 200),
  }) {
    return barometerEventStream(samplingPeriod: samplingPeriod)
        .map((e) => e.pressure)
        .handleError((_) {});
  }

  @override
  Future<Support> ambientLightSupport() async {
    if (_isAndroid) {
      return const Support.partial('Requires native platform channel for lux sensor');
    }
    if (_isIOS) {
      return const Support.unsupported('iOS restricts direct ambient lux readings');
    }
    return const Support.unsupported('Ambient light sensor not exposed here');
  }

  @override
  Future<Support> proximitySupport() async {
    if (_isAndroid) {
      return const Support.partial('Requires native platform channel for proximity sensor');
    }
    if (_isIOS) {
      return const Support.unsupported('iOS restricts raw proximity distance readings');
    }
    return const Support.unsupported('Proximity sensor unavailable on this platform');
  }

  @override
  Future<Support> microphoneSupport() async {
    if (_isAndroid || _isIOS || _isMacOS) return const Support.supported();
    if (kIsWeb) {
      return const Support.partial('Requires browser microphone permission');
    }
    return const Support.partial('Depends on connected audio input device');
  }

  @override
  Future<Support> cameraSupport() async {
    if (_isAndroid || _isIOS || _isMacOS) return const Support.supported();
    if (kIsWeb) return const Support.partial('Requires browser camera permission');
    return const Support.partial('Requires webcam & native camera plugin');
  }

  @override
  Future<Support> locationSupport() async {
    if (_isAndroid || _isIOS) return const Support.supported();
    if (kIsWeb) return const Support.partial('Uses browser geolocation API');
    return const Support.partial('Network-based location; GPS rarely present');
  }

  @override
  Future<LocationSnapshot?> getCurrentLocation() async {
    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) return null;
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied ||
          perm == LocationPermission.deniedForever) {
        return null;
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          timeLimit: Duration(seconds: 8),
        ),
      );
      return LocationSnapshot(
        latitude: pos.latitude,
        longitude: pos.longitude,
        altitudeM: pos.altitude,
        speedMps: pos.speed < 0 ? 0 : pos.speed,
        accuracyM: pos.accuracy,
        timestamp: pos.timestamp,
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Stream<LocationSnapshot> locationStream() {
    return Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 2,
      ),
    )
        .map(
          (pos) => LocationSnapshot(
            latitude: pos.latitude,
            longitude: pos.longitude,
            altitudeM: pos.altitude,
            speedMps: pos.speed < 0 ? 0 : pos.speed,
            accuracyM: pos.accuracy,
            timestamp: pos.timestamp,
          ),
        )
        .handleError((_) {});
  }

  @override
  Future<Support> temperatureHumiditySupport() async {
    if (_isAndroid) {
      return const Support.partial('Shown only on rare devices with ambient sensors');
    }
    return const Support.unsupported('Ambient temperature/humidity sensor not exposed');
  }

  @override
  Future<Support> wearableHealthSupport() async {
    if (_isAndroid) {
      return const Support.partial('Connect via Health Connect (optional plugin)');
    }
    if (_isIOS) {
      return const Support.partial('Connect via Apple HealthKit (optional plugin)');
    }
    return const Support.unsupported('Health Connect / HealthKit is mobile-only');
  }

  @override
  Future<Support> nfcSupport() async {
    if (_isAndroid) return const Support.partial('If device includes NFC hardware');
    if (_isIOS) return const Support.partial('Restricted CoreNFC tag reading');
    if (kIsWeb) return const Support.partial('Web NFC only on supported browsers');
    return const Support.unsupported('NFC not supported on desktop OS');
  }

  @override
  Future<Support> bluetoothLeSupport() async {
    if (_isAndroid || _isIOS || _isMacOS) return const Support.supported();
    return const Support.partial('Requires BLE adapter & platform permissions');
  }

  @override
  Future<Support> usbSerialSupport() async {
    if (_isAndroid || _isWindows || _isMacOS || _isLinux) {
      return const Support.supported();
    }
    if (kIsWeb) return const Support.partial('Requires Web Serial browser API');
    return const Support.unsupported('iOS restricts arbitrary USB serial access');
  }

  @override
  Future<Support> biometricsSupport() async {
    if (_isAndroid || _isIOS) return const Support.supported();
    if (_isWindows || _isMacOS) {
      return const Support.partial('Windows Hello / Touch ID via local_auth');
    }
    return const Support.unsupported('Biometric prompt not supported on this platform');
  }

  @override
  Future<Support> vibrationSupport() async {
    if (_isAndroid || _isIOS) return const Support.supported();
    return const Support.unsupported('Haptic motor not available on this platform');
  }

  @override
  Future<void> triggerVibration() async {
    await HapticFeedback.heavyImpact();
  }

  @override
  Future<DeviceSnapshot> getDeviceSnapshot() async {
    try {
      if (kIsWeb) {
        final info = await _deviceInfo.webBrowserInfo;
        return DeviceSnapshot(
          model: info.browserName.name.toUpperCase(),
          osName: 'Web',
          osVersion: info.platform ?? 'Browser',
          platform: 'Web',
          details: {
            'Browser': info.browserName.name,
            'User Agent': info.userAgent ?? 'Unknown',
            'CPU Cores': '${info.hardwareConcurrency ?? 'N/A'}',
            'Vendor': info.vendor ?? 'N/A',
          },
        );
      }
      if (_isAndroid) {
        final info = await _deviceInfo.androidInfo;
        return DeviceSnapshot(
          model: '${info.manufacturer} ${info.model}',
          osName: 'Android',
          osVersion: 'Android ${info.version.release} (SDK ${info.version.sdkInt})',
          platform: 'Android',
          details: {
            'Brand': info.brand,
            'Device': info.device,
            'Hardware': info.hardware,
            'Physical Device': info.isPhysicalDevice ? 'Yes' : 'Emulator',
            'Supported ABIs': info.supportedAbis.join(', '),
          },
        );
      }
      if (_isIOS) {
        final info = await _deviceInfo.iosInfo;
        return DeviceSnapshot(
          model: info.utsname.machine,
          osName: info.systemName,
          osVersion: info.systemVersion,
          platform: 'iOS',
          details: {
            'Name': info.name,
            'Model': info.model,
            'Physical Device': info.isPhysicalDevice ? 'Yes' : 'Simulator',
          },
        );
      }
      if (_isWindows) {
        final info = await _deviceInfo.windowsInfo;
        return DeviceSnapshot(
          model: info.computerName,
          osName: 'Windows',
          osVersion: info.productName,
          platform: 'Windows',
          details: {
            'Edition': info.editionId,
            'Build': '${info.buildNumber}',
            'CPU Cores': '${info.numberOfCores}',
            'RAM (MB)': '${info.systemMemoryInMegabytes}',
          },
        );
      }
      if (_isMacOS) {
        final info = await _deviceInfo.macOsInfo;
        return DeviceSnapshot(
          model: info.model,
          osName: 'macOS',
          osVersion: info.osRelease,
          platform: 'macOS',
          details: {
            'Arch': info.arch,
            'CPU Cores': '${info.activeCPUs}',
            'Memory': '${(info.memorySize / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB',
          },
        );
      }
      if (_isLinux) {
        final info = await _deviceInfo.linuxInfo;
        return DeviceSnapshot(
          model: info.prettyName,
          osName: 'Linux',
          osVersion: info.versionId ?? 'Unknown',
          platform: 'Linux',
          details: {
            'ID': info.id,
            'Variant': info.variant ?? 'N/A',
          },
        );
      }
    } catch (_) {}
    return DeviceSnapshot(
      model: 'Generic $platformName Device',
      osName: platformName,
      osVersion: 'Unknown',
      platform: platformName,
    );
  }

  @override
  Future<BatterySnapshot> getBatterySnapshot() async {
    try {
      final level = await _battery.batteryLevel;
      final state = await _battery.batteryState;
      return BatterySnapshot(
        levelPercent: level,
        stateLabel: switch (state) {
          BatteryState.charging => 'Charging',
          BatteryState.discharging => 'Discharging',
          BatteryState.full => 'Full',
          BatteryState.connectedNotCharging => 'Connected (not charging)',
          BatteryState.unknown => 'Unknown',
        },
        healthLabel: 'Not exposed by OS',
      );
    } catch (_) {
      return const BatterySnapshot(
        levelPercent: -1,
        stateLabel: 'Unavailable on this device',
      );
    }
  }

  @override
  Future<List<String>> getConnectivityTypes() async {
    try {
      final results = await _connectivity.checkConnectivity();
      return results.map((e) => e.name.toUpperCase()).toList();
    } catch (_) {
      return const ['UNKNOWN'];
    }
  }
}
