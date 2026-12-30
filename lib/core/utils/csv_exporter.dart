import '../models/sensor_models.dart';

/// Exports recorded sensor samples as RFC 4180 CSV.
class CsvExporter {
  CsvExporter._();

  static String fromSamples({
    required String sensorTitle,
    required String unit,
    required List<SensorSample> samples,
  }) {
    final buf = StringBuffer();
    buf.writeln('# Sensor: ${_escape(sensorTitle)}');
    buf.writeln('# Unit: ${_escape(unit)}');
    buf.writeln('timestamp,primary,x,y,z');
    for (final sample in samples) {
      buf.writeln(sample.toCsvRow().map(_escape).join(','));
    }
    return buf.toString();
  }

  static String _escape(String value) {
    if (value.contains(',') || value.contains('"') || value.contains('\n')) {
      return '"${value.replaceAll('"', '""')}"';
    }
    return value;
  }
}
