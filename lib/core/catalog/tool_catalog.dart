import '../../features/calculators/tools/basic_calculators.dart';
import '../../features/calculators/tools/datetime_calculators.dart';
import '../../features/calculators/tools/engineering_calculators.dart';
import '../../features/calculators/tools/finance_calculators.dart';
import '../../features/calculators/tools/health_calculators.dart';
import '../../features/calculators/tools/math_calculators.dart';
import '../../features/converters/tools/converter_tools.dart';
import '../../features/device_tests/tools/device_test_tools.dart';
import '../../features/sensors/tools/connectivity_sensors.dart';
import '../../features/sensors/tools/env_sensors.dart';
import '../../features/sensors/tools/motion_sensors.dart';
import '../../features/sensors/tools/media_sensors.dart';
import '../hardware/hardware_interfaces.dart';
import '../models/tool_module.dart';

/// Single registry containing all 95 self-contained tools.
///
/// Search, home grid, category lists, and guided Full Check all read from
/// this catalogue, so adding a tool never requires changing those screens.
class ToolCatalog {
  ToolCatalog._() {
    _modules = [
      ...buildBasicCalculators(),
      ...buildMathCalculators(),
      ...buildFinanceCalculators(),
      ...buildHealthCalculators(),
      ...buildDateTimeCalculators(),
      ...buildEngineeringCalculators(),
      ...buildConverterTools(),
      ...buildMotionSensors(null),
      ...buildEnvironmentSensors(),
      ...buildMediaSensors(),
      ...buildConnectivitySensors(),
      ...buildDeviceTestTools(),
    ];
  }

  static final ToolCatalog instance = ToolCatalog._();

  late final List<ToolModule> _modules;

  List<ToolModule> get all => List.unmodifiable(_modules);

  ToolModule? byId(String id) {
    for (final m in _modules) {
      if (m.id == id) return m;
    }
    return null;
  }

  List<ToolModule> byCategory(ToolCategory category) =>
      _modules.where((m) => m.category == category).toList();

  List<ToolModule> search(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return all;
    return _modules.where((m) {
      return m.title.toLowerCase().contains(q) ||
          m.subtitle.toLowerCase().contains(q) ||
          m.group.toLowerCase().contains(q) ||
          m.category.id.toLowerCase().contains(q) ||
          m.keywords.any((k) => k.toLowerCase().contains(q));
    }).toList();
  }

  /// Resolves platform capability status for every registered tool.
  Future<Map<String, Support>> checkAllSupport(HardwareService hw) async {
    final results = <String, Support>{};
    for (final m in _modules) {
      results[m.id] = await _resolveSupport(m, hw);
    }
    return results;
  }

  Future<Support> resolveSupportFor(ToolModule m, HardwareService hw) =>
      _resolveSupport(m, hw);

  Future<Support> _resolveSupport(ToolModule m, HardwareService hw) {
    return switch (m.id) {
      'sens_level' || 'sens_vibration' || 'sens_gforce' || 'sens_step' =>
        hw.accelerometerSupport(),
      'sens_gyro' || 'sens_orientation' => hw.gyroscopeSupport(),
      'sens_compass' || 'sens_metal' => hw.magnetometerSupport(),
      'sens_barometer' || 'sens_altitude' => hw.barometerSupport(),
      'sens_lux' => hw.ambientLightSupport(),
      'sens_proximity' => hw.proximitySupport(),
      'sens_temp_humidity' => hw.temperatureHumiditySupport(),
      'sens_sound_db' || 'sens_fft' || 'sens_tuner' || 'test_microphone' =>
        hw.microphoneSupport(),
      'sens_qr' || 'sens_magnifier' || 'sens_colour_picker' || 'test_camera' =>
        hw.cameraSupport(),
      'sens_gps' => hw.locationSupport(),
      'sens_heart_rate' => hw.wearableHealthSupport(),
      'sens_nfc' => hw.nfcSupport(),
      'sens_ble' => hw.bluetoothLeSupport(),
      'sens_usb_serial' => hw.usbSerialSupport(),
      'test_biometrics' => hw.biometricsSupport(),
      'test_vibration' => hw.vibrationSupport(),
      'test_sensors' => hw.accelerometerSupport(),
      _ => m.checkSupport(),
    };
  }
}
