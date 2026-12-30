import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/models/sensor_models.dart';
import '../../../core/state/app_providers.dart';
import '../../../core/utils/csv_exporter.dart';
import '../../../core/utils/share_helper.dart';

/// Reusable live sensor screen per PRD section 6:
/// live value, `fl_chart` graph, min/max/avg, pause/resume, calibrate,
/// sampling rate selector, CSV export, and automatic disposal on exit.
class SensorDashboardView extends ConsumerStatefulWidget {
  const SensorDashboardView({
    super.key,
    required this.sensorId,
    required this.title,
    required this.unit,
    required this.streamBuilder,
    this.customVisualBuilder,
    this.accuracyNote,
  });

  final String sensorId;
  final String title;
  final String unit;
  final Stream<SensorSample> Function(Duration period) streamBuilder;
  final Widget Function(BuildContext context, SensorSample? latest)?
      customVisualBuilder;
  final String? accuracyNote;

  @override
  ConsumerState<SensorDashboardView> createState() =>
      _SensorDashboardViewState();
}

class _SensorDashboardViewState extends ConsumerState<SensorDashboardView>
    with WidgetsBindingObserver {
  static const _maxPoints = 90;
  StreamSubscription<SensorSample>? _sub;
  final List<SensorSample> _buffer = [];
  final List<SensorSample> _sessionLog = [];
  bool _paused = false;
  double _calibrationOffset = 0;
  double _lastRaw = 0;
  int _samplingMs = 100;
  final DateTime _startedAt = DateTime.now();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _samplingMs = ref.read(appSettingsProvider).samplingMs;
    _subscribe();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // PRD section 11: stop sensors when app goes into the background.
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      _cancelSub();
    } else if (state == AppLifecycleState.resumed && !_paused) {
      _subscribe();
    }
  }

  void _cancelSub() {
    _sub?.cancel();
    _sub = null;
  }

  void _subscribe() {
    _cancelSub();
    final stream = widget.streamBuilder(Duration(milliseconds: _samplingMs));
    _sub = stream.listen(
      (sample) {
        if (!mounted || _paused) return;
        _lastRaw = sample.primary;
        final adjusted = SensorSample(
          timestamp: sample.timestamp,
          primary: sample.primary - _calibrationOffset,
          x: sample.x,
          y: sample.y,
          z: sample.z,
        );
        setState(() {
          _buffer.add(adjusted);
          if (_buffer.length > _maxPoints) {
            _buffer.removeAt(0);
          }
          if (_sessionLog.length < 5000) {
            _sessionLog.add(adjusted);
          }
        });
      },
      onError: (_) {},
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _cancelSub();
    super.dispose();
  }

  Future<void> _exportCsv() async {
    final csv = CsvExporter.fromSamples(
      sensorTitle: widget.title,
      unit: widget.unit,
      samples: _sessionLog,
    );
    await ref.read(repositoryProvider).saveSensorSession(
          SensorSession(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            sensorId: widget.sensorId,
            title: widget.title,
            unit: widget.unit,
            startedAt: _startedAt,
            endedAt: DateTime.now(),
            samples: _sessionLog,
          ),
        );
    final bytes = Uint8List.fromList(utf8.encode(csv));
    await ShareHelper.shareBytes(
      bytes: bytes,
      filename: '${widget.sensorId}_${DateTime.now().millisecondsSinceEpoch}.csv',
      mimeType: 'text/csv',
      subject: '${widget.title} CSV Export',
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final useMock = ref.watch(useMockHardwareProvider);
    final latest = _buffer.isEmpty ? null : _buffer.last;
    final stats = SensorStats.fromSamples(_buffer);

    final spots = <FlSpot>[
      for (var i = 0; i < _buffer.length; i++)
        FlSpot(i.toDouble(), _buffer[i].primary),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Mock preview banner when hardware absent or user toggled demo
              Card(
                color: useMock
                    ? scheme.secondaryContainer.withValues(alpha: 0.6)
                    : scheme.surfaceContainerLow,
                child: SwitchListTile.adaptive(
                  dense: true,
                  title: Text(
                    useMock
                        ? 'Simulated sensor feed active'
                        : 'Live hardware sensor feed',
                  ),
                  subtitle: Text(
                    useMock
                        ? 'Showing synthetic waveform for testing/preview'
                        : 'Toggle simulation if this device lacks this sensor',
                  ),
                  value: useMock,
                  onChanged: (v) {
                    ref.read(useMockHardwareProvider.notifier).setMock(v);
                    setState(() {
                      _buffer.clear();
                      _sessionLog.clear();
                    });
                    Future.microtask(() {
                      if (mounted && !_paused) _subscribe();
                    });
                  },
                ),
              ),
              const SizedBox(height: 12),
              if (widget.customVisualBuilder != null) ...[
                widget.customVisualBuilder!(context, latest),
                const SizedBox(height: 12),
              ],
              // Live primary readout
              Card(
                color: scheme.primaryContainer.withValues(alpha: 0.45),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Live Reading',
                          style: Theme.of(context).textTheme.labelLarge),
                      const SizedBox(height: 4),
                      Text(
                        latest == null
                            ? 'Waiting for sensor data…'
                            : '${latest.primary.toStringAsFixed(2)} ${widget.unit}',
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                      ),
                      if (latest != null && latest.x != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          'X: ${latest.x!.toStringAsFixed(2)}   '
                          'Y: ${(latest.y ?? 0).toStringAsFixed(2)}   '
                          'Z: ${(latest.z ?? 0).toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // Min / Max / Avg cards
              Row(
                children: [
                  _statTile('MIN', stats.count == 0 ? '—' : stats.min.toStringAsFixed(2)),
                  const SizedBox(width: 8),
                  _statTile('AVG', stats.count == 0 ? '—' : stats.avg.toStringAsFixed(2)),
                  const SizedBox(width: 8),
                  _statTile('MAX', stats.count == 0 ? '—' : stats.max.toStringAsFixed(2)),
                ],
              ),
              const SizedBox(height: 12),
              // Real-time chart
              Card(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 16, 16, 12),
                  child: SizedBox(
                    height: 220,
                    child: spots.length < 2
                        ? const Center(child: Text('Collecting samples…'))
                        : LineChart(
                            LineChartData(
                              gridData: const FlGridData(show: true),
                              borderData: FlBorderData(show: true),
                              titlesData: const FlTitlesData(
                                topTitles: AxisTitles(
                                  sideTitles: SideTitles(showTitles: false),
                                ),
                                rightTitles: AxisTitles(
                                  sideTitles: SideTitles(showTitles: false),
                                ),
                                bottomTitles: AxisTitles(
                                  sideTitles: SideTitles(showTitles: false),
                                ),
                              ),
                              lineBarsData: [
                                LineChartBarData(
                                  spots: spots,
                                  isCurved: false,
                                  color: scheme.primary,
                                  barWidth: 2,
                                  dotData: const FlDotData(show: false),
                                  belowBarData: BarAreaData(
                                    show: true,
                                    color: scheme.primary.withValues(alpha: 0.12),
                                  ),
                                ),
                              ],
                            ),
                            duration: Duration.zero,
                          ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // Controls: Pause/Resume, Calibrate, Sampling rate, CSV export
              Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  FilledButton.icon(
                    onPressed: () {
                      setState(() => _paused = !_paused);
                      if (_paused) {
                        _cancelSub();
                      } else {
                        _subscribe();
                      }
                    },
                    icon: Icon(_paused ? Icons.play_arrow_rounded : Icons.pause_rounded),
                    label: Text(_paused ? l10n.resume : l10n.pause),
                  ),
                  FilledButton.tonalIcon(
                    onPressed: () => setState(() {
                      _calibrationOffset = _lastRaw;
                      _buffer.clear();
                    }),
                    icon: const Icon(Icons.tune_rounded),
                    label: Text(l10n.calibrate),
                  ),
                  OutlinedButton.icon(
                    onPressed: _sessionLog.isEmpty ? null : _exportCsv,
                    icon: const Icon(Icons.download_rounded),
                    label: Text('${l10n.exportCsv} (${_sessionLog.length})'),
                  ),
                  DropdownButton<int>(
                    value: _samplingMs,
                    items: const [
                      DropdownMenuItem(value: 20, child: Text('50 Hz (20 ms)')),
                      DropdownMenuItem(value: 50, child: Text('20 Hz (50 ms)')),
                      DropdownMenuItem(value: 100, child: Text('10 Hz (100 ms)')),
                      DropdownMenuItem(value: 250, child: Text('4 Hz (250 ms)')),
                      DropdownMenuItem(value: 500, child: Text('2 Hz (500 ms)')),
                    ],
                    onChanged: (ms) {
                      if (ms == null) return;
                      setState(() => _samplingMs = ms);
                      if (!_paused) _subscribe();
                    },
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                widget.accuracyNote ?? l10n.hardwareDisclaimer,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statTile(String label, String value) => Expanded(
        child: Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
            child: Column(
              children: [
                Text(label, style: Theme.of(context).textTheme.labelSmall),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                ),
              ],
            ),
          ),
        ),
      );
}
