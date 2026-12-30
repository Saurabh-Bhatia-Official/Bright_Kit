import 'dart:math' as math;

/// A single timestamped sensor reading.
class SensorSample {
  const SensorSample({
    required this.timestamp,
    required this.primary,
    this.x,
    this.y,
    this.z,
  });

  final DateTime timestamp;
  final double primary;
  final double? x;
  final double? y;
  final double? z;

  List<String> toCsvRow() => [
        timestamp.toIso8601String(),
        primary.toStringAsFixed(6),
        x?.toStringAsFixed(6) ?? '',
        y?.toStringAsFixed(6) ?? '',
        z?.toStringAsFixed(6) ?? '',
      ];
}

/// Summary statistics calculated over a rolling or recorded sample window.
class SensorStats {
  const SensorStats({
    required this.count,
    required this.min,
    required this.max,
    required this.avg,
  });

  final int count;
  final double min;
  final double max;
  final double avg;

  static const empty = SensorStats(count: 0, min: 0, max: 0, avg: 0);

  factory SensorStats.fromSamples(List<SensorSample> samples) {
    if (samples.isEmpty) return SensorStats.empty;
    var minV = samples.first.primary;
    var maxV = samples.first.primary;
    var sum = 0.0;
    for (final s in samples) {
      if (s.primary < minV) minV = s.primary;
      if (s.primary > maxV) maxV = s.primary;
      sum += s.primary;
    }
    return SensorStats(
      count: samples.length,
      min: minV,
      max: maxV,
      avg: sum / samples.length,
    );
  }
}

/// Metadata for a recorded sensor logging session.
class SensorSession {
  const SensorSession({
    required this.id,
    required this.sensorId,
    required this.title,
    required this.unit,
    required this.startedAt,
    this.endedAt,
    this.samples = const [],
  });

  final String id;
  final String sensorId;
  final String title;
  final String unit;
  final DateTime startedAt;
  final DateTime? endedAt;
  final List<SensorSample> samples;

  SensorStats get stats => SensorStats.fromSamples(samples);
}

/// 3-axis vector helper for motion & magnetic sensors.
class Vec3 {
  const Vec3(this.x, this.y, this.z);
  final double x;
  final double y;
  final double z;

  double get magnitude => math.sqrt(x * x + y * y + z * z);

  Vec3 operator -(Vec3 other) => Vec3(x - other.x, y - other.y, z - other.z);

  static const zero = Vec3(0, 0, 0);
}
