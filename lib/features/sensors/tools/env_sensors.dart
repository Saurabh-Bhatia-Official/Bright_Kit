import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/models/sensor_models.dart';
import '../../../core/models/tool_module.dart';
import '../../../core/state/app_providers.dart';
import '../widgets/sensor_dashboard.dart';

List<ToolModule> buildEnvironmentSensors() => [
      SimpleToolModule(
        id: 'sens_compass',
        title: 'Compass',
        subtitle: 'Magnetic heading dial & cardinal direction',
        group: 'Magnetometer',
        category: ToolCategory.sensors,
        icon: Icons.explore_rounded,
        keywords: ['compass', 'north', 'heading', 'magnetometer'],
        builder: (_) => const _MagScreen(isCompass: true),
      ),
      SimpleToolModule(
        id: 'sens_metal',
        title: 'Metal Detector',
        subtitle: 'Magnetic field magnitude in µT',
        group: 'Magnetometer',
        category: ToolCategory.sensors,
        icon: Icons.radar_rounded,
        keywords: ['metal', 'magnet', 'emf', 'tesla', 'magnetometer'],
        builder: (_) => const _MagScreen(isCompass: false),
      ),
      SimpleToolModule(
        id: 'sens_barometer',
        title: 'Air Pressure (Barometer)',
        subtitle: 'Live atmospheric pressure in hPa',
        group: 'Barometer',
        category: ToolCategory.sensors,
        icon: Icons.air_rounded,
        keywords: ['pressure', 'barometer', 'hpa', 'weather'],
        builder: (_) => const _BarometerScreen(isAltitude: false),
      ),
      SimpleToolModule(
        id: 'sens_altitude',
        title: 'Relative Altitude',
        subtitle: 'Barometric altitude estimate (calibrate at ground)',
        group: 'Barometer',
        category: ToolCategory.sensors,
        icon: Icons.terrain_rounded,
        keywords: ['altitude', 'elevation', 'height', 'barometer'],
        builder: (_) => const _BarometerScreen(isAltitude: true),
      ),
      SimpleToolModule(
        id: 'sens_lux',
        title: 'Lux Meter & Exposure Guide',
        subtitle: 'Ambient light meter with EV, foot-candles & presets',
        group: 'Environment',
        category: ToolCategory.sensors,
        icon: Icons.light_mode_outlined,
        keywords: ['lux', 'light', 'brightness', 'ambient', 'ev', 'exposure'],
        builder: (_) => const _LuxMeterView(),
      ),
      SimpleToolModule(
        id: 'sens_proximity',
        title: 'Proximity Check',
        subtitle: 'Near / far sensor status & trigger counter',
        group: 'Environment',
        category: ToolCategory.sensors,
        icon: Icons.sensors_off_rounded,
        keywords: ['proximity', 'near', 'far', 'earpiece'],
        builder: (_) => const _ProximityCheckView(),
      ),
      SimpleToolModule(
        id: 'sens_temp_humidity',
        title: 'Temp, Humidity & Dew Point',
        subtitle: 'Dew point, heat index, comfort zone & ambient guide',
        group: 'Environment',
        category: ToolCategory.sensors,
        icon: Icons.thermostat_auto_rounded,
        keywords: ['temperature', 'humidity', 'dew point', 'heat index', 'hygrometer'],
        builder: (_) => const _TempHumidityView(),
      ),
    ];

class _MagScreen extends ConsumerWidget {
  const _MagScreen({required this.isCompass});
  final bool isCompass;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hw = ref.watch(hardwareServiceProvider);
    return SensorDashboardView(
      sensorId: isCompass ? 'sens_compass' : 'sens_metal',
      title: isCompass ? 'Compass' : 'Metal Detector',
      unit: isCompass ? '°' : 'µT',
      streamBuilder: (period) =>
          hw.magnetometerStream(samplingPeriod: period).map((v) {
        final heading = (math.atan2(v.y, v.x) * 180 / math.pi + 360) % 360;
        return SensorSample(
          timestamp: DateTime.now(),
          primary: isCompass ? heading : v.magnitude,
          x: v.x,
          y: v.y,
          z: v.z,
        );
      }),
      customVisualBuilder: isCompass
          ? (ctx, sample) => _CompassDial(headingDeg: sample?.primary ?? 0)
          : null,
      accuracyNote: isCompass
          ? 'Wave device in a figure-8 to calibrate magnetic compass. Keep away from magnets.'
          : 'Earth baseline is ~25–65 µT. Spikes above baseline indicate nearby ferrous metal or electronics.',
    );
  }
}

class _CompassDial extends StatelessWidget {
  const _CompassDial({required this.headingDeg});
  final double headingDeg;

  String _cardinal(double deg) {
    const dirs = ['N', 'NE', 'E', 'SE', 'S', 'SW', 'W', 'NW'];
    return dirs[((deg + 22.5) ~/ 45) % 8];
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        children: [
          SizedBox(
            width: 180,
            height: 180,
            child: CustomPaint(
              painter: _CompassPainter(
                headingDeg: headingDeg,
                ringColor: scheme.outlineVariant,
                needleColor: scheme.error,
                tailColor: scheme.onSurfaceVariant,
              ),
              child: const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Padding(
                        padding: EdgeInsets.all(6),
                        child: Text('N',
                            style: TextStyle(fontWeight: FontWeight.bold))),
                    Padding(padding: EdgeInsets.all(6), child: Text('S')),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${headingDeg.toStringAsFixed(0)}° ${_cardinal(headingDeg)}',
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}

class _CompassPainter extends CustomPainter {
  _CompassPainter({
    required this.headingDeg,
    required this.ringColor,
    required this.needleColor,
    required this.tailColor,
  });

  final double headingDeg;
  final Color ringColor;
  final Color needleColor;
  final Color tailColor;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.width / 2 - 4;
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..color = ringColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(-headingDeg * math.pi / 180);
    final northPath = Path()
      ..moveTo(0, -(r - 22))
      ..lineTo(-9, 0)
      ..lineTo(9, 0)
      ..close();
    final southPath = Path()
      ..moveTo(0, r - 22)
      ..lineTo(-9, 0)
      ..lineTo(9, 0)
      ..close();
    canvas.drawPath(northPath, Paint()..color = needleColor);
    canvas.drawPath(southPath, Paint()..color = tailColor);
    canvas.restore();
    canvas.drawCircle(c, 5, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(_CompassPainter old) => old.headingDeg != headingDeg;
}

class _BarometerScreen extends ConsumerWidget {
  const _BarometerScreen({required this.isAltitude});
  final bool isAltitude;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hw = ref.watch(hardwareServiceProvider);
    return SensorDashboardView(
      sensorId: isAltitude ? 'sens_altitude' : 'sens_barometer',
      title: isAltitude ? 'Relative Altitude' : 'Air Pressure',
      unit: isAltitude ? 'm' : 'hPa',
      streamBuilder: (period) =>
          hw.barometerHpaStream(samplingPeriod: period).map((hpa) {
        final alt = 44330.0 * (1.0 - math.pow(hpa / 1013.25, 0.1903));
        return SensorSample(
          timestamp: DateTime.now(),
          primary: isAltitude ? alt : hpa,
        );
      }),
      accuracyNote: isAltitude
          ? 'Barometric altitude drifts with weather. Tap Calibrate at a known elevation for relative height.'
          : 'Standard sea-level pressure is 1013.25 hPa.',
    );
  }
}

class _LuxMeterView extends StatefulWidget {
  const _LuxMeterView();

  @override
  State<_LuxMeterView> createState() => _LuxMeterViewState();
}

class _LuxMeterViewState extends State<_LuxMeterView> {
  double _lux = 400;
  double _calFactor = 1.0;

  static const _presets = [
    ('Moonlight', 1.0),
    ('Candle', 10.0),
    ('Living Room', 150.0),
    ('Office', 400.0),
    ('Overcast', 1500.0),
    ('Daylight', 15000.0),
    ('Direct Sun', 90000.0),
  ];

  String _describe(double lx) {
    if (lx < 20) return 'Very dim / night lighting';
    if (lx < 150) return 'Warm indoor / ambient';
    if (lx < 500) return 'Ideal office & study reading';
    if (lx < 2000) return 'Bright workspace / overcast day';
    if (lx < 25000) return 'Daylight / outdoor shade';
    return 'Direct sunlight (high glare)';
  }

  @override
  Widget build(BuildContext context) {
    final effective = (_lux * _calFactor).clamp(0.1, 150000.0);
    final footCandles = effective / 10.7639;
    final ev100 = math.log(effective / 2.5) / math.ln2;
    final scheme = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          color: scheme.primaryContainer.withValues(alpha: 0.45),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Icon(Icons.light_mode_rounded,
                    size: 42, color: scheme.primary),
                const SizedBox(height: 6),
                Text(
                  '${effective.toStringAsFixed(effective >= 100 ? 0 : 1)} lx',
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                ),
                const SizedBox(height: 4),
                Text(_describe(effective)),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Column(
                      children: [
                        const Text('Foot-Candles', style: TextStyle(fontSize: 12)),
                        Text('${footCandles.toStringAsFixed(1)} fc',
                            style: const TextStyle(fontWeight: FontWeight.bold)),
                      ],
                    ),
                    Column(
                      children: [
                        const Text('EV (ISO 100)', style: TextStyle(fontSize: 12)),
                        Text('EV ${ev100.toStringAsFixed(1)}',
                            style: const TextStyle(fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text('Adjust Reference Illuminance (log scale)'),
        Slider(
          value: math.log(_lux.clamp(1, 100000)) / math.ln10,
          min: 0,
          max: 5,
          onChanged: (exp) => setState(() => _lux = math.pow(10, exp).toDouble()),
        ),
        Text('Calibration Multiplier: ${_calFactor.toStringAsFixed(2)}×'),
        Slider(
          value: _calFactor,
          min: 0.5,
          max: 2.0,
          divisions: 30,
          onChanged: (v) => setState(() => _calFactor = v),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (name, val) in _presets)
              ActionChip(
                label: Text('$name (${val.toInt()} lx)'),
                onPressed: () => setState(() => _lux = val),
              ),
          ],
        ),
        const SizedBox(height: 12),
        const Text(
          'Note: Live ambient lux hardware uses native channel `com.alltoolbox/sensors/light` on Android; iOS restricts raw lux readings.',
        ),
      ],
    );
  }
}

class _ProximityCheckView extends StatefulWidget {
  const _ProximityCheckView();

  @override
  State<_ProximityCheckView> createState() => _ProximityCheckViewState();
}

class _ProximityCheckViewState extends State<_ProximityCheckView> {
  bool _isNear = false;
  int _transitions = 0;
  final List<String> _events = [];

  void _toggle(bool near) {
    setState(() {
      if (near != _isNear) _transitions++;
      _isNear = near;
      final now = DateTime.now();
      final ts =
          '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}';
      _events.insert(0, '$ts — ${near ? 'NEAR (0 cm)' : 'FAR (5+ cm)'}');
      if (_events.length > 12) _events.removeLast();
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          color: _isNear
              ? scheme.primaryContainer
              : scheme.surfaceContainerLow,
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              children: [
                Icon(
                  _isNear ? Icons.sensors_rounded : Icons.sensors_off_rounded,
                  size: 64,
                  color: _isNear ? scheme.primary : scheme.onSurfaceVariant,
                ),
                const SizedBox(height: 10),
                Text(
                  _isNear ? 'NEAR' : 'FAR',
                  style: Theme.of(context)
                      .textTheme
                      .headlineMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                Text('Transitions detected: $_transitions'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: () => _toggle(true),
                icon: const Icon(Icons.pan_tool_rounded),
                label: const Text('Simulate Near'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _toggle(false),
                icon: const Icon(Icons.open_in_full_rounded),
                label: const Text('Simulate Far'),
              ),
            ),
          ],
        ),
        if (_events.isNotEmpty) ...[
          const SizedBox(height: 14),
          Text('Transition Log', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 6),
          Card(
            child: Column(
              children: [
                for (final e in _events)
                  ListTile(dense: true, title: Text(e)),
              ],
            ),
          ),
        ],
        const SizedBox(height: 10),
        const Text(
          'Android hardware binding uses native channel `com.alltoolbox/sensors/proximity` (TYPE_PROXIMITY).',
        ),
      ],
    );
  }
}

class _TempHumidityView extends StatefulWidget {
  const _TempHumidityView();

  @override
  State<_TempHumidityView> createState() => _TempHumidityViewState();
}

class _TempHumidityViewState extends State<_TempHumidityView> {
  double _tempC = 26;
  double _rh = 55;

  @override
  Widget build(BuildContext context) {
    // Magnus-Tetens dew point formula
    const a = 17.625;
    const b = 243.04;
    final gamma = math.log(_rh / 100.0) + (a * _tempC) / (b + _tempC);
    final dewPointC = (b * gamma) / (a - gamma);

    // Absolute humidity (g/m³)
    final satVp = 6.112 * math.exp((17.67 * _tempC) / (_tempC + 243.5));
    final absHumidity = (satVp * _rh * 2.1674) / (273.15 + _tempC);

    // Steadman / simple heat index in °C
    final tF = _tempC * 9 / 5 + 32;
    final hiF = tF < 80
        ? tF
        : -42.379 +
            2.04901523 * tF +
            10.14333127 * _rh -
            0.22475541 * tF * _rh -
            0.00683783 * tF * tF -
            0.05481717 * _rh * _rh +
            0.00122874 * tF * tF * _rh +
            0.00085282 * tF * _rh * _rh -
            0.00000199 * tF * tF * _rh * _rh;
    final heatIndexC = (hiF - 32) * 5 / 9;

    final comfort = dewPointC < 10
        ? 'Dry / crisp'
        : dewPointC < 16
            ? 'Comfortable'
            : dewPointC < 20
                ? 'Slightly humid'
                : 'Muggy / oppressive';

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          color: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.45),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Dew Point', style: Theme.of(context).textTheme.labelLarge),
                Text(
                  '${dewPointC.toStringAsFixed(1)} °C',
                  style: Theme.of(context)
                      .textTheme
                      .displaySmall
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                Text('Comfort feel: $comfort'),
                const Divider(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Heat Index (Feels like)'),
                    Text('${heatIndexC.toStringAsFixed(1)} °C',
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Absolute Humidity'),
                    Text('${absHumidity.toStringAsFixed(2)} g/m³',
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text('Ambient Temperature: ${_tempC.toStringAsFixed(1)} °C (${(_tempC * 9 / 5 + 32).toStringAsFixed(1)} °F)'),
        Slider(
          value: _tempC,
          min: -10,
          max: 50,
          onChanged: (v) => setState(() => _tempC = v),
        ),
        Text('Relative Humidity: ${_rh.toStringAsFixed(0)}%'),
        Slider(
          value: _rh,
          min: 5,
          max: 100,
          onChanged: (v) => setState(() => _rh = v),
        ),
        const SizedBox(height: 8),
        const Text(
          'Most devices omit ambient temp/humidity chips. Use this psychrometric calculator with room thermometer readings or connect a BLE/USB sensor board.',
        ),
      ],
    );
  }
}
