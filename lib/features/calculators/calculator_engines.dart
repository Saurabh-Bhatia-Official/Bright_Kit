import 'dart:math' as math;

/// Pure-Dart mathematical, statistical, matrix, health, date/time, and
/// engineering calculation engines — fully unit-testable without Flutter UI.
class CalculatorEngines {
  CalculatorEngines._();

  // ---------------- Fraction / Ratio ----------------
  static int gcd(int a, int b) {
    var x = a.abs();
    var y = b.abs();
    while (y != 0) {
      final t = x % y;
      x = y;
      y = t;
    }
    return x == 0 ? 1 : x;
  }

  static ({int num, int den}) simplifyFraction(int numerator, int denominator) {
    if (denominator == 0) return (num: numerator, den: 0);
    final sign = (numerator < 0) ^ (denominator < 0) ? -1 : 1;
    final g = gcd(numerator, denominator);
    return (num: sign * (numerator.abs() ~/ g), den: denominator.abs() ~/ g);
  }

  static ({int num, int den}) fractionOp(
    int n1,
    int d1,
    int n2,
    int d2,
    String op,
  ) {
    if (d1 == 0 || d2 == 0) return (num: 0, den: 0);
    return switch (op) {
      '+' => simplifyFraction(n1 * d2 + n2 * d1, d1 * d2),
      '-' => simplifyFraction(n1 * d2 - n2 * d1, d1 * d2),
      '*' => simplifyFraction(n1 * n2, d1 * d2),
      '/' => n2 == 0
          ? (num: 0, den: 0)
          : simplifyFraction(n1 * d2, d1 * n2),
      _ => (num: 0, den: 0),
    };
  }

  // ---------------- Equation Solver ----------------
  static String solveLinear(double a, double b) {
    if (a == 0) return b == 0 ? 'Infinite solutions' : 'No solution';
    return 'x = ${(-b / a).toStringAsFixed(6).replaceFirst(RegExp(r'\.?0+$'), '')}';
  }

  static ({String summary, List<double> realRoots, double discriminant})
      solveQuadratic(double a, double b, double c) {
    if (a == 0) {
      if (b == 0) {
        return (
          summary: c == 0 ? 'Infinite solutions' : 'No solution',
          realRoots: const [],
          discriminant: 0,
        );
      }
      final root = -c / b;
      return (
        summary: 'Linear root: x = ${_fmt(root)}',
        realRoots: [root],
        discriminant: 0,
      );
    }
    final d = b * b - 4 * a * c;
    if (d > 0) {
      final sqrtD = math.sqrt(d);
      final r1 = (-b + sqrtD) / (2 * a);
      final r2 = (-b - sqrtD) / (2 * a);
      return (
        summary: 'Two real roots:\nx₁ = ${_fmt(r1)}\nx₂ = ${_fmt(r2)}',
        realRoots: [r1, r2],
        discriminant: d,
      );
    } else if (d == 0) {
      final r = -b / (2 * a);
      return (
        summary: 'One repeated root:\nx = ${_fmt(r)}',
        realRoots: [r],
        discriminant: 0,
      );
    } else {
      final real = -b / (2 * a);
      final imag = math.sqrt(-d) / (2 * a);
      return (
        summary:
            'Two complex roots:\nx₁ = ${_fmt(real)} + ${_fmt(imag)}i\nx₂ = ${_fmt(real)} - ${_fmt(imag)}i',
        realRoots: const [],
        discriminant: d,
      );
    }
  }

  // ---------------- Matrix (2x2 & 3x3) ----------------
  static double det2x2(List<double> m) => m[0] * m[3] - m[1] * m[2];

  static List<double>? inv2x2(List<double> m) {
    final det = det2x2(m);
    if (det.abs() < 1e-12) return null;
    return [m[3] / det, -m[1] / det, -m[2] / det, m[0] / det];
  }

  static List<double> mul2x2(List<double> a, List<double> b) => [
        a[0] * b[0] + a[1] * b[2],
        a[0] * b[1] + a[1] * b[3],
        a[2] * b[0] + a[3] * b[2],
        a[2] * b[1] + a[3] * b[3],
      ];

  static double det3x3(List<double> m) {
    return m[0] * (m[4] * m[8] - m[5] * m[7]) -
        m[1] * (m[3] * m[8] - m[5] * m[6]) +
        m[2] * (m[3] * m[7] - m[4] * m[6]);
  }

  // ---------------- Statistics ----------------
  static StatsResult computeStats(List<double> values) {
    if (values.isEmpty) {
      return const StatsResult.empty();
    }
    final sorted = List<double>.from(values)..sort();
    final n = sorted.length;
    final sum = sorted.reduce((a, b) => a + b);
    final mean = sum / n;
    final median = n.isOdd
        ? sorted[n ~/ 2]
        : (sorted[n ~/ 2 - 1] + sorted[n ~/ 2]) / 2.0;
    final freq = <double, int>{};
    var maxFreq = 0;
    for (final v in sorted) {
      final f = (freq[v] ?? 0) + 1;
      freq[v] = f;
      if (f > maxFreq) maxFreq = f;
    }
    final modes = maxFreq <= 1
        ? const <double>[]
        : freq.entries.where((e) => e.value == maxFreq).map((e) => e.key).toList();
    final variancePop =
        sorted.fold<double>(0, (acc, v) => acc + math.pow(v - mean, 2)) / n;
    final varianceSample = n > 1
        ? sorted.fold<double>(0, (acc, v) => acc + math.pow(v - mean, 2)) /
            (n - 1)
        : 0.0;
    final q1 = _percentile(sorted, 0.25);
    final q3 = _percentile(sorted, 0.75);
    return StatsResult(
      count: n,
      sum: sum,
      mean: mean,
      median: median,
      modes: modes,
      min: sorted.first,
      max: sorted.last,
      range: sorted.last - sorted.first,
      variancePop: variancePop,
      stdDevPop: math.sqrt(variancePop),
      stdDevSample: math.sqrt(varianceSample),
      q1: q1,
      q3: q3,
      iqr: q3 - q1,
    );
  }

  static double _percentile(List<double> sorted, double p) {
    if (sorted.length == 1) return sorted.first;
    final pos = p * (sorted.length - 1);
    final lower = pos.floor();
    final upper = pos.ceil();
    if (lower == upper) return sorted[lower];
    return sorted[lower] + (sorted[upper] - sorted[lower]) * (pos - lower);
  }

  // ---------------- Health (Indicative, non-medical) ----------------
  static ({double bmi, String category}) calculateBmi({
    required double weightKg,
    required double heightCm,
  }) {
    if (weightKg <= 0 || heightCm <= 0) return (bmi: 0, category: 'Invalid');
    final hM = heightCm / 100.0;
    final bmi = weightKg / (hM * hM);
    final cat = bmi < 18.5
        ? 'Underweight'
        : bmi < 25
            ? 'Normal range'
            : bmi < 30
                ? 'Overweight'
                : 'Obese';
    return (bmi: bmi, category: cat);
  }

  /// Mifflin-St Jeor equation for BMR estimation.
  static double calculateBmr({
    required double weightKg,
    required double heightCm,
    required int ageYears,
    required bool isMale,
  }) {
    final base = 10 * weightKg + 6.25 * heightCm - 5 * ageYears;
    return isMale ? base + 5 : base - 161;
  }

  static double calculateWaterIntakeLiters({
    required double weightKg,
    required int activeMinutes,
  }) {
    return (weightKg * 0.033) + (activeMinutes / 30.0) * 0.35;
  }

  // ---------------- Date & Time ----------------
  static ({int years, int months, int days, int totalDays}) dateDiff(
    DateTime from,
    DateTime to,
  ) {
    var start = from;
    var end = to;
    if (start.isAfter(end)) {
      start = to;
      end = from;
    }
    var years = end.year - start.year;
    var months = end.month - start.month;
    var days = end.day - start.day;
    if (days < 0) {
      months--;
      final prevMonth = DateTime(end.year, end.month, 0);
      days += prevMonth.day;
    }
    if (months < 0) {
      years--;
      months += 12;
    }
    return (
      years: years,
      months: months,
      days: days,
      totalDays: end.difference(start).inDays,
    );
  }

  // ---------------- Engineering ----------------
  /// Computes missing LED series resistor `R = (Vs - Vf) / I`.
  static ({double resistanceOhm, double powerWatt, int nearestE12})
      ledResistor({
    required double supplyVoltage,
    required double forwardVoltage,
    required double currentMa,
  }) {
    if (supplyVoltage <= forwardVoltage || currentMa <= 0) {
      return (resistanceOhm: 0, powerWatt: 0, nearestE12: 0);
    }
    final iAmps = currentMa / 1000.0;
    final r = (supplyVoltage - forwardVoltage) / iAmps;
    final p = (supplyVoltage - forwardVoltage) * iAmps;
    return (resistanceOhm: r, powerWatt: p, nearestE12: _nearestE12(r));
  }

  static int _nearestE12(double ohms) {
    if (ohms <= 0) return 0;
    const e12 = [10, 12, 15, 18, 22, 27, 33, 39, 47, 56, 68, 82];
    final mag = math.pow(10, (math.log(ohms) / math.ln10).floor() - 1).toDouble();
    for (final v in e12) {
      final candidate = (v * mag).round();
      if (candidate >= ohms) return candidate;
    }
    return (10 * mag * 10).round();
  }

  static String _fmt(double v) =>
      v.toStringAsFixed(4).replaceFirst(RegExp(r'\.?0+$'), '');
}

class StatsResult {
  const StatsResult({
    required this.count,
    required this.sum,
    required this.mean,
    required this.median,
    required this.modes,
    required this.min,
    required this.max,
    required this.range,
    required this.variancePop,
    required this.stdDevPop,
    required this.stdDevSample,
    required this.q1,
    required this.q3,
    required this.iqr,
  });

  const StatsResult.empty()
      : count = 0,
        sum = 0,
        mean = 0,
        median = 0,
        modes = const [],
        min = 0,
        max = 0,
        range = 0,
        variancePop = 0,
        stdDevPop = 0,
        stdDevSample = 0,
        q1 = 0,
        q3 = 0,
        iqr = 0;

  final int count;
  final double sum;
  final double mean;
  final double median;
  final List<double> modes;
  final double min;
  final double max;
  final double range;
  final double variancePop;
  final double stdDevPop;
  final double stdDevSample;
  final double q1;
  final double q3;
  final double iqr;
}
