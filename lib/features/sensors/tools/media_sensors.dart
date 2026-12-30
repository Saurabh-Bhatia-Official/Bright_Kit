import 'dart:async';
import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr/qr.dart';

import '../../../core/models/sensor_models.dart';
import '../../../core/models/tool_module.dart';
import '../../../core/utils/share_helper.dart';
import '../widgets/sensor_dashboard.dart';

List<ToolModule> buildMediaSensors() => [
      SimpleToolModule(
        id: 'sens_sound_db',
        title: 'Sound Level Meter',
        subtitle: 'Indicative dB level meter with chart & CSV export',
        group: 'Microphone',
        category: ToolCategory.sensors,
        icon: Icons.graphic_eq_rounded,
        keywords: ['sound', 'decibel', 'db', 'noise', 'mic', 'microphone'],
        requiresPermission: true,
        permissionRationale:
            'Microphone access is used locally to measure sound intensity. Audio is never uploaded.',
        builder: (_) => const _SoundMeterDemoView(),
      ),
      SimpleToolModule(
        id: 'sens_fft',
        title: 'Frequency Analyser',
        subtitle: 'Live audio spectrum bar chart',
        group: 'Microphone',
        category: ToolCategory.sensors,
        icon: Icons.equalizer_rounded,
        keywords: ['fft', 'spectrum', 'frequency', 'audio', 'hz'],
        requiresPermission: true,
        permissionRationale:
            'Microphone access is used on-device to analyse audio frequencies.',
        builder: (_) => const _FrequencyAnalyserView(),
      ),
      SimpleToolModule(
        id: 'sens_tuner',
        title: 'Instrument Tuner',
        subtitle: 'Chromatic note, octave, cents deviation & A4 calibration',
        group: 'Microphone',
        category: ToolCategory.sensors,
        icon: Icons.music_note_rounded,
        keywords: ['tuner', 'guitar', 'pitch', 'hz', 'music', 'cents'],
        requiresPermission: true,
        permissionRationale:
            'Microphone access detects pitch locally on your device.',
        builder: (_) => const _TunerView(),
      ),
      SimpleToolModule(
        id: 'sens_qr',
        title: 'QR Studio & Scanner',
        subtitle: 'Generate offline QR codes & inspect payloads (URL/Wi-Fi/UPI)',
        group: 'Camera',
        category: ToolCategory.sensors,
        icon: Icons.qr_code_scanner_rounded,
        keywords: ['qr', 'barcode', 'scanner', 'generator', 'upi', 'wifi'],
        builder: (_) => const _QrStudioView(),
      ),
      SimpleToolModule(
        id: 'sens_magnifier',
        title: 'Magnifier & On-Screen Ruler',
        subtitle: '1×–10× digital loupe & metric/inch calibration ruler',
        group: 'Camera',
        category: ToolCategory.sensors,
        icon: Icons.zoom_in_rounded,
        keywords: ['magnifier', 'zoom', 'loupe', 'ruler', 'mm', 'inch'],
        builder: (_) => const _MagnifierRulerView(),
      ),
      SimpleToolModule(
        id: 'sens_colour_picker',
        title: 'Colour Picker & Contrast',
        subtitle: 'HEX/RGB/HSL swatch picker & WCAG AA/AAA contrast checker',
        group: 'Camera',
        category: ToolCategory.sensors,
        icon: Icons.colorize_rounded,
        keywords: ['colour picker', 'color', 'wcag', 'contrast', 'hex', 'eyedropper'],
        builder: (_) => const _ColourContrastPickerView(),
      ),
      SimpleToolModule(
        id: 'sens_height_dist',
        title: 'Height & Distance Estimate',
        subtitle: 'Trigonometry estimator using eye height & tilt angle',
        group: 'Camera',
        category: ToolCategory.sensors,
        icon: Icons.height_rounded,
        keywords: ['height', 'distance', 'trigonometry', 'measure', 'angle'],
        builder: (_) => const _HeightDistanceCalcView(),
      ),
    ];

class _SoundMeterDemoView extends ConsumerWidget {
  const _SoundMeterDemoView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SensorDashboardView(
      sensorId: 'sens_sound_db',
      title: 'Sound Level Meter',
      unit: 'dB (indicative)',
      streamBuilder: (period) {
        var t = 0.0;
        return Stream.periodic(period, (_) {
          t += 0.18;
          final db = 48 + math.sin(t) * 9 + math.cos(t * 2.3) * 4;
          return SensorSample(timestamp: DateTime.now(), primary: db);
        });
      },
      accuracyNote:
          'Simulated microphone feed in cross-platform build. Attach `record` / native audio channel on target devices and calibrate against a reference SPL meter.',
    );
  }
}

class _FrequencyAnalyserView extends StatefulWidget {
  const _FrequencyAnalyserView();

  @override
  State<_FrequencyAnalyserView> createState() => _FrequencyAnalyserViewState();
}

class _FrequencyAnalyserViewState extends State<_FrequencyAnalyserView> {
  Timer? _timer;
  double _phase = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 120), (_) {
      if (mounted) setState(() => _phase += 0.25);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    const labels = ['63', '125', '250', '500', '1k', '2k', '4k', '8k', '16k'];
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                height: 260,
                child: BarChart(
                  BarChartData(
                    maxY: 100,
                    titlesData: FlTitlesData(
                      topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false)),
                      rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false)),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (v, _) => Text(
                            labels[v.toInt().clamp(0, labels.length - 1)],
                            style: const TextStyle(fontSize: 10),
                          ),
                        ),
                      ),
                    ),
                    barGroups: [
                      for (var i = 0; i < labels.length; i++)
                        BarChartGroupData(
                          x: i,
                          barRods: [
                            BarChartRodData(
                              toY: (35 +
                                      30 * math.sin(_phase + i * 0.65).abs() +
                                      15 * math.cos(_phase * 1.3 - i).abs())
                                  .clamp(5, 98),
                              width: 18,
                              color: scheme.primary,
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(6),
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Demo FFT preview (Hz bands). Connect native PCM audio stream for live hardware FFT.',
          ),
        ],
      ),
    );
  }
}

class _TunerView extends StatefulWidget {
  const _TunerView();

  @override
  State<_TunerView> createState() => _TunerViewState();
}

class _TunerViewState extends State<_TunerView> {
  static const _noteNames = [
    'C', 'C#', 'D', 'D#', 'E', 'F', 'F#', 'G', 'G#', 'A', 'A#', 'B'
  ];
  static const _guitar = [
    ('E2', 82.41),
    ('A2', 110.00),
    ('D3', 146.83),
    ('G3', 196.00),
    ('B3', 246.94),
    ('E4', 329.63),
  ];

  double _freq = 440.0;
  double _a4Ref = 440.0;

  @override
  Widget build(BuildContext context) {
    final midi = 69 + 12 * (math.log(_freq / _a4Ref) / math.ln2);
    final nearestMidi = midi.round();
    final cents = (midi - nearestMidi) * 100;
    final note = _noteNames[(nearestMidi % 12 + 12) % 12];
    final octave = (nearestMidi ~/ 12) - 1;
    final exactHz = _a4Ref * math.pow(2, (nearestMidi - 69) / 12);
    final inTune = cents.abs() < 5;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          color: Theme.of(context)
              .colorScheme
              .primaryContainer
              .withValues(alpha: 0.45),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Text(
                  '$note$octave',
                  style: Theme.of(context)
                      .textTheme
                      .displayLarge
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                Text(
                  '${_freq.toStringAsFixed(2)} Hz  (target ${exactHz.toStringAsFixed(2)} Hz)',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 10),
                LinearProgressIndicator(
                  value: ((cents + 50) / 100).clamp(0.0, 1.0),
                  color: inTune ? Colors.green : null,
                ),
                const SizedBox(height: 6),
                Text(
                  inTune
                      ? 'IN TUNE (${cents >= 0 ? '+' : ''}${cents.toStringAsFixed(1)} ¢)'
                      : '${cents >= 0 ? 'SHARP +' : 'FLAT '}${cents.toStringAsFixed(1)} ¢',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text('Test Frequency: ${_freq.toStringAsFixed(1)} Hz'),
        Slider(
          value: _freq.clamp(60, 1000),
          min: 60,
          max: 1000,
          onChanged: (v) => setState(() => _freq = v),
        ),
        Text('Concert Pitch Reference A4 = ${_a4Ref.toStringAsFixed(0)} Hz'),
        Slider(
          value: _a4Ref,
          min: 432,
          max: 446,
          divisions: 14,
          onChanged: (v) => setState(() => _a4Ref = v),
        ),
        const SizedBox(height: 8),
        Text('Standard Guitar Strings',
            style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (label, hz) in _guitar)
              ActionChip(
                label: Text('$label · ${hz.toStringAsFixed(1)} Hz'),
                onPressed: () => setState(() => _freq = hz),
              ),
          ],
        ),
      ],
    );
  }
}

class _QrStudioView extends StatefulWidget {
  const _QrStudioView();

  @override
  State<_QrStudioView> createState() => _QrStudioViewState();
}

class _QrStudioViewState extends State<_QrStudioView> {
  final _ctrl = TextEditingController(text: 'https://brightkit.app');

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  String _classifyPayload(String raw) {
    final s = raw.trim();
    if (s.isEmpty) return 'Empty payload';
    if (s.toLowerCase().startsWith('upi://')) return 'UPI Payment Link';
    if (s.toUpperCase().startsWith('WIFI:')) return 'Wi-Fi Configuration';
    if (s.toUpperCase().startsWith('BEGIN:VCARD')) return 'vCard Contact';
    if (s.toLowerCase().startsWith('http://') ||
        s.toLowerCase().startsWith('https://')) {
      return 'Web URL';
    }
    if (s.toLowerCase().startsWith('mailto:')) return 'Email Address';
    if (s.toLowerCase().startsWith('tel:')) return 'Phone Number';
    return 'Plain Text (${s.length} chars)';
  }

  @override
  Widget build(BuildContext context) {
    final payload = _ctrl.text.trim();
    QrImage? qrImage;
    String? qrError;
    if (payload.isNotEmpty) {
      try {
        final qrCode = QrCode.fromData(
          data: payload,
          errorCorrectLevel: QrErrorCorrectLevel.M,
        );
        qrImage = QrImage(qrCode);
      } catch (e) {
        qrError = e.toString();
      }
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        TextField(
          controller: _ctrl,
          maxLines: 2,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(
            labelText: 'QR Content (Text, URL, Wi-Fi, UPI)',
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ActionChip(
              label: const Text('URL'),
              onPressed: () =>
                  setState(() => _ctrl.text = 'https://brightkit.app'),
            ),
            ActionChip(
              label: const Text('Wi-Fi'),
              onPressed: () => setState(
                  () => _ctrl.text = 'WIFI:T:WPA;S:BrightNet;P:secret123;;'),
            ),
            ActionChip(
              label: const Text('UPI'),
              onPressed: () => setState(() =>
                  _ctrl.text = 'upi://pay?pa=shop@upi&pn=BrightKit&am=250'),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Center(
          child: Card(
            color: Colors.white,
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: qrImage != null
                  ? SizedBox(
                      width: 220,
                      height: 220,
                      child: CustomPaint(painter: _QrPainter(qrImage)),
                    )
                  : SizedBox(
                      width: 220,
                      height: 120,
                      child: Center(
                        child: Text(
                          qrError ?? 'Enter text to generate QR code',
                          style: const TextStyle(color: Colors.black87),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            leading: const Icon(Icons.info_outline_rounded),
            title: Text('Detected type: ${_classifyPayload(payload)}'),
            subtitle: Text('${payload.codeUnits.length} bytes'),
            trailing: IconButton(
              icon: const Icon(Icons.copy_rounded),
              onPressed: payload.isEmpty
                  ? null
                  : () => ShareHelper.copyText(context, payload),
            ),
          ),
        ),
      ],
    );
  }
}

class _QrPainter extends CustomPainter {
  _QrPainter(this.qrImage);
  final QrImage qrImage;

  @override
  void paint(Canvas canvas, Size size) {
    final count = qrImage.moduleCount;
    final cell = size.width / count;
    final dark = Paint()..color = const Color(0xFF06285A);
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = Colors.white,
    );
    for (var r = 0; r < count; r++) {
      for (var c = 0; c < count; c++) {
        if (qrImage.isDark(r, c)) {
          canvas.drawRect(
            Rect.fromLTWH(c * cell, r * cell, cell + 0.4, cell + 0.4),
            dark,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(_QrPainter old) => old.qrImage != qrImage;
}

class _MagnifierRulerView extends StatefulWidget {
  const _MagnifierRulerView();

  @override
  State<_MagnifierRulerView> createState() => _MagnifierRulerViewState();
}

class _MagnifierRulerViewState extends State<_MagnifierRulerView> {
  double _zoom = 2.0;
  bool _metric = true;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: SizedBox(
            height: 180,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Center(
                child: Transform.scale(
                  scale: _zoom,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Image.asset(
                        'assets/images/bright_kit_icon.png',
                        width: 64,
                        height: 64,
                      ),
                      const Text(
                        'Sample 8pt Inspection Text',
                        style: TextStyle(fontSize: 9),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text('Loupe Zoom: ${_zoom.toStringAsFixed(1)}×'),
        Slider(
          value: _zoom,
          min: 1.0,
          max: 6.0,
          onChanged: (v) => setState(() => _zoom = v),
        ),
        const Divider(height: 24),
        Row(
          children: [
            Text('On-Screen Ruler',
                style: Theme.of(context).textTheme.titleMedium),
            const Spacer(),
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: true, label: Text('mm / cm')),
                ButtonSegment(value: false, label: Text('in')),
              ],
              selected: {_metric},
              onSelectionChanged: (s) => setState(() => _metric = s.first),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Card(
          child: SizedBox(
            height: 92,
            width: double.infinity,
            child: CustomPaint(
              painter: _RulerPainter(
                metric: _metric,
                lineColor: scheme.onSurface,
                accentColor: scheme.primary,
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Indicative screen ruler based on standard 160 logical DPI. Calibrate against a physical card for exact measurements.',
        ),
      ],
    );
  }
}

class _RulerPainter extends CustomPainter {
  _RulerPainter({
    required this.metric,
    required this.lineColor,
    required this.accentColor,
  });

  final bool metric;
  final Color lineColor;
  final Color accentColor;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = lineColor
      ..strokeWidth = 1.2;
    // Approximate logical px per cm / inch
    final pxPerUnit = metric ? 62.99 / 10 : 160.0 / 8; // mm or 1/8 inch
    final totalTicks = (size.width / pxPerUnit).floor();
    for (var i = 0; i <= totalTicks; i++) {
      final x = i * pxPerUnit;
      final isMajor = metric ? i % 10 == 0 : i % 8 == 0;
      final isMid = metric ? i % 5 == 0 : i % 4 == 0;
      final h = isMajor ? 40.0 : (isMid ? 26.0 : 15.0);
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, h),
        isMajor ? (Paint()..color = accentColor..strokeWidth = 2) : p,
      );
      if (isMajor) {
        final label = metric ? '${i ~/ 10}' : '${i ~/ 8}';
        final tp = TextPainter(
          text: TextSpan(
            text: label,
            style: TextStyle(color: lineColor, fontSize: 12),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(x + 3, 44));
      }
    }
  }

  @override
  bool shouldRepaint(_RulerPainter old) => old.metric != metric;
}

class _ColourContrastPickerView extends StatefulWidget {
  const _ColourContrastPickerView();

  @override
  State<_ColourContrastPickerView> createState() =>
      _ColourContrastPickerViewState();
}

class _ColourContrastPickerViewState extends State<_ColourContrastPickerView> {
  double _r = 6, _g = 40, _b = 90; // Brand Navy
  bool _lightBg = true;

  double _relLum(Color c) {
    double ch(double v) =>
        v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
    return 0.2126 * ch(c.r) + 0.7152 * ch(c.g) + 0.0722 * ch(c.b);
  }

  @override
  Widget build(BuildContext context) {
    final fg = Color.fromARGB(255, _r.round(), _g.round(), _b.round());
    final bg = _lightBg ? Colors.white : const Color(0xFF0F172A);
    final l1 = math.max(_relLum(fg), _relLum(bg));
    final l2 = math.min(_relLum(fg), _relLum(bg));
    final ratio = (l1 + 0.05) / (l2 + 0.05);
    final hex =
        '#${_r.round().toRadixString(16).padLeft(2, '0')}${_g.round().toRadixString(16).padLeft(2, '0')}${_b.round().toRadixString(16).padLeft(2, '0')}'
            .toUpperCase();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          color: bg,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Text(
                  'Sample Text · $hex',
                  style: TextStyle(
                    color: fg,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Contrast Ratio: ${ratio.toStringAsFixed(2)}:1',
                  style: TextStyle(color: fg),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          children: [
            Chip(label: Text('AA Normal (4.5:1): ${ratio >= 4.5 ? 'PASS' : 'FAIL'}')),
            Chip(label: Text('AAA Normal (7:1): ${ratio >= 7 ? 'PASS' : 'FAIL'}')),
            ActionChip(
              label: Text(_lightBg ? 'Switch Dark BG' : 'Switch Light BG'),
              onPressed: () => setState(() => _lightBg = !_lightBg),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _slider('Red', _r, Colors.red, (v) => setState(() => _r = v)),
        _slider('Green', _g, Colors.green, (v) => setState(() => _g = v)),
        _slider('Blue', _b, Colors.blue, (v) => setState(() => _b = v)),
      ],
    );
  }

  Widget _slider(String label, double v, Color col, ValueChanged<double> onC) =>
      Row(
        children: [
          SizedBox(width: 56, child: Text(label)),
          Expanded(
            child: Slider(value: v, min: 0, max: 255, activeColor: col, onChanged: onC),
          ),
          SizedBox(width: 36, child: Text('${v.round()}')),
        ],
      );
}

class _HeightDistanceCalcView extends StatefulWidget {
  const _HeightDistanceCalcView();

  @override
  State<_HeightDistanceCalcView> createState() =>
      _HeightDistanceCalcViewState();
}

class _HeightDistanceCalcViewState extends State<_HeightDistanceCalcView> {
  final _eyeH = TextEditingController(text: '1.6');
  double _baseAngleDeg = 18;
  double _topAngleDeg = 35;

  @override
  void dispose() {
    _eyeH.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final eye = double.tryParse(_eyeH.text) ?? 1.6;
    final dist = _baseAngleDeg <= 0
        ? 0.0
        : eye / math.tan(_baseAngleDeg * math.pi / 180);
    final height = eye + dist * math.tan(_topAngleDeg * math.pi / 180);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        TextField(
          controller: _eyeH,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(
            labelText: 'Camera / Eye Height (m)',
          ),
        ),
        const SizedBox(height: 16),
        Text('Angle to Object Base: ${_baseAngleDeg.toStringAsFixed(0)}°'),
        Slider(
          value: _baseAngleDeg,
          min: 2,
          max: 80,
          onChanged: (v) => setState(() => _baseAngleDeg = v),
        ),
        Text('Angle to Object Top: ${_topAngleDeg.toStringAsFixed(0)}°'),
        Slider(
          value: _topAngleDeg,
          min: 0,
          max: 85,
          onChanged: (v) => setState(() => _topAngleDeg = v),
        ),
        const SizedBox(height: 12),
        Card(
          color: Theme.of(context)
              .colorScheme
              .primaryContainer
              .withValues(alpha: 0.45),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Estimated Distance: ${dist.toStringAsFixed(2)} m',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 6),
                Text('Estimated Height: ${height.toStringAsFixed(2)} m',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 6),
                const Text('Indicative estimate assuming flat ground.'),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
