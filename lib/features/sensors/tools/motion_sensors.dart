import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/sensor_models.dart';
import '../../../core/models/tool_module.dart';
import '../../../core/state/app_providers.dart';
import '../widgets/sensor_dashboard.dart';

List<ToolModule> buildMotionSensors(WidgetRef? _) => [
      SimpleToolModule(
        id: 'sens_level',
        title: 'Spirit Level',
        subtitle: 'Dual-axis bubble level from accelerometer',
        group: 'Accelerometer',
        category: ToolCategory.sensors,
        icon: Icons.screen_rotation_alt_rounded,
        keywords: ['level', 'bubble', 'angle', 'tilt', 'accelerometer'],
        builder: (_) => const _MotionSensorScreen(
          sensorId: 'sens_level',
          title: 'Spirit Level',
          unit: '°',
          mode: _MotionMode.level,
        ),
      ),
      SimpleToolModule(
        id: 'sens_vibration',
        title: 'Vibration Meter',
        subtitle: 'Dynamic acceleration variance & tremor graph',
        group: 'Accelerometer',
        category: ToolCategory.sensors,
        icon: Icons.vibration_rounded,
        keywords: ['vibration', 'earthquake', 'seismometer', 'shake'],
        builder: (_) => const _MotionSensorScreen(
          sensorId: 'sens_vibration',
          title: 'Vibration Meter',
          unit: 'm/s²',
          mode: _MotionMode.vibration,
        ),
      ),
      SimpleToolModule(
        id: 'sens_gforce',
        title: 'Shake & G-Force Log',
        subtitle: 'Total acceleration vector in g with CSV export',
        group: 'Accelerometer',
        category: ToolCategory.sensors,
        icon: Icons.speed_rounded,
        keywords: ['g-force', 'acceleration', 'shake', 'physics'],
        builder: (_) => const _MotionSensorScreen(
          sensorId: 'sens_gforce',
          title: 'Shake & G-Force Log',
          unit: 'g',
          mode: _MotionMode.gForce,
        ),
      ),
      SimpleToolModule(
        id: 'sens_step',
        title: 'Step Estimate',
        subtitle: 'Peak-based step counter estimate (indicative)',
        group: 'Accelerometer',
        category: ToolCategory.sensors,
        icon: Icons.directions_walk_rounded,
        keywords: ['steps', 'pedometer', 'walk', 'counter'],
        builder: (_) => const _MotionSensorScreen(
          sensorId: 'sens_step',
          title: 'Step Estimate',
          unit: 'steps',
          mode: _MotionMode.steps,
        ),
      ),
      SimpleToolModule(
        id: 'sens_gyro',
        title: 'Rotation Rate (Gyro)',
        subtitle: '3-axis angular velocity in rad/s',
        group: 'Gyroscope',
        category: ToolCategory.sensors,
        icon: Icons.threesixty_rounded,
        keywords: ['gyroscope', 'rotation', 'angular', 'velocity'],
        builder: (_) => const _GyroScreen(
          sensorId: 'sens_gyro',
          title: 'Rotation Rate',
        ),
      ),
      SimpleToolModule(
        id: 'sens_orientation',
        title: 'Tilt & Orientation Viewer',
        subtitle: 'Live pitch & roll angle estimate',
        group: 'Gyroscope',
        category: ToolCategory.sensors,
        icon: Icons.rotate_90_degrees_cw_rounded,
        keywords: ['tilt', 'pitch', 'roll', 'orientation', 'gyro'],
        builder: (_) => const _MotionSensorScreen(
          sensorId: 'sens_orientation',
          title: 'Tilt & Orientation Viewer',
          unit: '°',
          mode: _MotionMode.tilt,
        ),
      ),
    ];

enum _MotionMode { level, vibration, gForce, steps, tilt }

class _MotionSensorScreen extends ConsumerStatefulWidget {
  const _MotionSensorScreen({
    required this.sensorId,
    required this.title,
    required this.unit,
    required this.mode,
  });

  final String sensorId;
  final String title;
  final String unit;
  final _MotionMode mode;

  @override
  ConsumerState<_MotionSensorScreen> createState() =>
      _MotionSensorScreenState();
}

class _MotionSensorScreenState extends ConsumerState<_MotionSensorScreen> {
  int _steps = 0;
  bool _aboveThreshold = false;

  @override
  Widget build(BuildContext context) {
    final hw = ref.watch(hardwareServiceProvider);
    return SensorDashboardView(
      sensorId: widget.sensorId,
      title: widget.title,
      unit: widget.unit,
      streamBuilder: (period) => hw.accelerometerStream(samplingPeriod: period).map((v) {
        final mag = v.magnitude;
        final primary = switch (widget.mode) {
          _MotionMode.level || _MotionMode.tilt =>
            math.atan2(v.x, math.sqrt(v.y * v.y + v.z * v.z)) * 180 / math.pi,
          _MotionMode.vibration => (mag - 9.81).abs(),
          _MotionMode.gForce => mag / 9.81,
          _MotionMode.steps => () {
              if (mag > 11.4 && !_aboveThreshold) {
                _aboveThreshold = true;
                _steps++;
              } else if (mag < 10.2) {
                _aboveThreshold = false;
              }
              return _steps.toDouble();
            }(),
        };
        return SensorSample(
          timestamp: DateTime.now(),
          primary: primary,
          x: v.x,
          y: v.y,
          z: v.z,
        );
      }),
      customVisualBuilder: widget.mode == _MotionMode.level ||
              widget.mode == _MotionMode.tilt
          ? (ctx, sample) => _BubbleLevelWidget(
                x: sample?.x ?? 0,
                y: sample?.y ?? 0,
              )
          : null,
    );
  }
}

class _BubbleLevelWidget extends StatelessWidget {
  const _BubbleLevelWidget({required this.x, required this.y});
  final double x;
  final double y;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dx = (-x / 9.81).clamp(-1.0, 1.0);
    final dy = (y / 9.81).clamp(-1.0, 1.0);
    final isLevel = dx.abs() < 0.05 && dy.abs() < 0.05;
    return Center(
      child: SizedBox(
        width: 190,
        height: 190,
        child: CustomPaint(
          painter: _BubbleLevelPainter(
            dx: dx,
            dy: dy,
            ringColor: isLevel ? Colors.green : scheme.primary,
            bubbleColor: isLevel ? Colors.green : scheme.primary,
            bgColor: scheme.surfaceContainerLow,
          ),
        ),
      ),
    );
  }
}

class _BubbleLevelPainter extends CustomPainter {
  _BubbleLevelPainter({
    required this.dx,
    required this.dy,
    required this.ringColor,
    required this.bubbleColor,
    required this.bgColor,
  });

  final double dx;
  final double dy;
  final Color ringColor;
  final Color bubbleColor;
  final Color bgColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 4;
    canvas.drawCircle(center, radius, Paint()..color = bgColor);
    final stroke = Paint()
      ..color = ringColor.withValues(alpha: 0.65)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawCircle(center, radius, stroke);
    canvas.drawCircle(center, radius * 0.5, stroke..strokeWidth = 1);
    canvas.drawCircle(center, 18, stroke);
    canvas.drawLine(
      Offset(center.dx - radius, center.dy),
      Offset(center.dx + radius, center.dy),
      stroke,
    );
    canvas.drawLine(
      Offset(center.dx, center.dy - radius),
      Offset(center.dx, center.dy + radius),
      stroke,
    );
    final bubbleCenter = Offset(
      center.dx + dx * (radius - 20),
      center.dy + dy * (radius - 20),
    );
    canvas.drawCircle(bubbleCenter, 16, Paint()..color = bubbleColor);
  }

  @override
  bool shouldRepaint(_BubbleLevelPainter old) =>
      old.dx != dx || old.dy != dy || old.bubbleColor != bubbleColor;
}

class _GyroScreen extends ConsumerWidget {
  const _GyroScreen({required this.sensorId, required this.title});
  final String sensorId;
  final String title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hw = ref.watch(hardwareServiceProvider);
    return SensorDashboardView(
      sensorId: sensorId,
      title: title,
      unit: 'rad/s',
      streamBuilder: (period) => hw.gyroscopeStream(samplingPeriod: period).map(
            (v) => SensorSample(
              timestamp: DateTime.now(),
              primary: v.magnitude,
              x: v.x,
              y: v.y,
              z: v.z,
            ),
          ),
    );
  }
}
