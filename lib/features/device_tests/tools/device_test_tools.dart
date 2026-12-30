import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../../../core/hardware/hardware_interfaces.dart';
import '../../../core/models/tool_module.dart';
import '../../../core/state/app_providers.dart';

List<ToolModule> buildDeviceTestTools() => [
      SimpleToolModule(
        id: 'test_display',
        title: 'Display Test',
        subtitle: 'Dead pixels, solid RGB colours, gradient & burn-in',
        group: 'Screen & Input',
        category: ToolCategory.deviceTests,
        icon: Icons.monitor_rounded,
        keywords: ['display', 'screen', 'dead pixel', 'burn in', 'gradient'],
        builder: (_) => const _DisplayTestView(),
      ),
      SimpleToolModule(
        id: 'test_touch',
        title: 'Touch & Multi-Touch Test',
        subtitle: 'Paint every grid cell & count simultaneous pointers',
        group: 'Screen & Input',
        category: ToolCategory.deviceTests,
        icon: Icons.touch_app_rounded,
        keywords: ['touch', 'multi-touch', 'digitizer', 'grid'],
        builder: (_) => const _TouchTestView(),
      ),
      SimpleToolModule(
        id: 'test_speaker',
        title: 'Speaker & Earpiece',
        subtitle: 'System alert tone, left/right & frequency sweep checklist',
        group: 'Audio & Camera',
        category: ToolCategory.deviceTests,
        icon: Icons.volume_up_rounded,
        keywords: ['speaker', 'earpiece', 'audio', 'sweep', 'stereo'],
        builder: (_) => const _SpeakerTestView(),
      ),
      SimpleToolModule(
        id: 'test_microphone',
        title: 'Microphone Test',
        subtitle: 'Record & playback verification checklist',
        group: 'Audio & Camera',
        category: ToolCategory.deviceTests,
        icon: Icons.mic_rounded,
        keywords: ['mic', 'microphone', 'record', 'audio'],
        requiresPermission: true,
        permissionRationale:
            'Microphone access verifies recording quality locally.',
        builder: (_) => const _InteractiveChecklistTestView(
          icon: Icons.mic_rounded,
          title: 'Microphone Verification',
          subtitle: 'Attach `record` + `audioplayers` for live 3-sec clip playback on device.',
          items: [
            'Primary bottom microphone captures clear voice',
            'Secondary noise-cancelling mic works',
            'No crackling, hum or clipping on playback',
            'Volume reacts smoothly to near vs far speech',
          ],
        ),
      ),
      SimpleToolModule(
        id: 'test_camera',
        title: 'Cameras & Flash',
        subtitle: 'Front/rear preview, capture & torch toggle check',
        group: 'Audio & Camera',
        category: ToolCategory.deviceTests,
        icon: Icons.camera_alt_rounded,
        keywords: ['camera', 'flash', 'torch', 'focus', 'lens'],
        requiresPermission: true,
        permissionRationale:
            'Camera access checks preview, autofocus, and torch LED.',
        builder: (_) => const _InteractiveChecklistTestView(
          icon: Icons.camera_alt_rounded,
          title: 'Cameras & Flash Verification',
          subtitle: 'Connect `camera` plugin on mobile targets to cycle every physical lens.',
          items: [
            'Rear main camera focuses cleanly with no dust spots',
            'Ultrawide / telephoto lenses switch smoothly',
            'Front selfie camera preview is crisp & unclouded',
            'Flash / torch LED toggles on and off reliably',
          ],
        ),
      ),
      SimpleToolModule(
        id: 'test_vibration',
        title: 'Vibration Test',
        subtitle: 'Trigger haptic patterns & confirm motor response',
        group: 'Hardware',
        category: ToolCategory.deviceTests,
        icon: Icons.vibration_rounded,
        keywords: ['vibration', 'haptic', 'motor'],
        builder: (_) => const _VibrationTestView(),
      ),
      SimpleToolModule(
        id: 'test_buttons',
        title: 'Buttons & Keyboard',
        subtitle: 'Live key press detection (mobile buttons & desktop keys)',
        group: 'Screen & Input',
        category: ToolCategory.deviceTests,
        icon: Icons.keyboard_rounded,
        keywords: ['buttons', 'volume', 'keyboard', 'keys'],
        builder: (_) => const _ButtonsKeyboardTestView(),
      ),
      SimpleToolModule(
        id: 'test_sensors',
        title: 'Sensors Health Check',
        subtitle: 'Verify live motion & magnetic sensor response deltas',
        group: 'Hardware',
        category: ToolCategory.deviceTests,
        icon: Icons.sensors_rounded,
        keywords: ['sensors', 'accelerometer', 'gyro', 'magnetometer'],
        builder: (_) => const _SensorsCheckView(),
      ),
      SimpleToolModule(
        id: 'test_connectivity',
        title: 'Connectivity Test',
        subtitle: 'Network type, GPS fix & HTTP latency ping',
        group: 'System',
        category: ToolCategory.deviceTests,
        icon: Icons.wifi_rounded,
        keywords: ['wifi', 'network', 'bluetooth', 'gps', 'ping', 'speed'],
        builder: (_) => const _ConnectivityTestView(),
      ),
      SimpleToolModule(
        id: 'test_battery',
        title: 'Battery & Charging',
        subtitle: 'Live battery level, charging state & health notes',
        group: 'System',
        category: ToolCategory.deviceTests,
        icon: Icons.battery_charging_full_rounded,
        keywords: ['battery', 'charging', 'health', 'temperature'],
        builder: (_) => const _BatteryTestView(),
      ),
      SimpleToolModule(
        id: 'test_biometrics',
        title: 'Biometrics Test',
        subtitle: 'Trigger system fingerprint / face prompt adapter',
        group: 'Hardware',
        category: ToolCategory.deviceTests,
        icon: Icons.fingerprint_rounded,
        keywords: ['fingerprint', 'face id', 'biometrics', 'auth'],
        builder: (_) => const _InteractiveChecklistTestView(
          icon: Icons.fingerprint_rounded,
          title: 'Biometrics Verification',
          subtitle: 'Wire `local_auth` to trigger native fingerprint / Face ID prompt.',
          items: [
            'Sensor wakes immediately on prompt',
            'Enrolled fingerprint / face unlocks cleanly',
            'Unrecognised input is rejected properly',
            'Fallback PIN / passcode works',
          ],
        ),
      ),
      SimpleToolModule(
        id: 'test_system_info',
        title: 'System Info',
        subtitle: 'Model, OS, CPU cores, memory & screen details',
        group: 'System',
        category: ToolCategory.deviceTests,
        icon: Icons.perm_device_info_rounded,
        keywords: ['system', 'info', 'specs', 'cpu', 'ram', 'screen', 'model'],
        builder: (_) => const _SystemInfoView(),
      ),
      SimpleToolModule(
        id: 'test_performance',
        title: 'Performance Benchmark',
        subtitle: 'Short CPU, memory & sorting benchmark',
        group: 'System',
        category: ToolCategory.deviceTests,
        icon: Icons.rocket_launch_rounded,
        keywords: ['benchmark', 'cpu', 'memory', 'speed', 'performance'],
        builder: (_) => const _PerformanceBenchmarkView(),
      ),
    ];

class _DisplayTestView extends StatefulWidget {
  const _DisplayTestView();

  @override
  State<_DisplayTestView> createState() => _DisplayTestViewState();
}

class _DisplayTestViewState extends State<_DisplayTestView> {
  static const _modes = [
    ('Red', Color(0xFFFF0000)),
    ('Green', Color(0xFF00FF00)),
    ('Blue', Color(0xFF0000FF)),
    ('White', Color(0xFFFFFFFF)),
    ('Black', Color(0xFF000000)),
    ('50% Grey (Burn-in)', Color(0xFF808080)),
  ];
  int? _fullScreenIndex;
  bool _showGradient = false;

  void _openOverlay(int index, {bool gradient = false}) {
    setState(() {
      _fullScreenIndex = index;
      _showGradient = gradient;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_fullScreenIndex != null) {
      return GestureDetector(
        onTap: () {
          setState(() {
            if (_showGradient) {
              _fullScreenIndex = null;
              _showGradient = false;
            } else if (_fullScreenIndex! + 1 < _modes.length) {
              _fullScreenIndex = _fullScreenIndex! + 1;
            } else {
              _showGradient = true;
            }
          });
        },
        child: Container(
          color: _showGradient ? null : _modes[_fullScreenIndex!].$2,
          decoration: _showGradient
              ? const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.black, Colors.white],
                  ),
                )
              : null,
          child: Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Chip(
                label: Text(
                  _showGradient
                      ? 'Gradient Banding · Tap to exit'
                      : '${_modes[_fullScreenIndex!].$1} · Tap for next',
                ),
              ),
            ),
          ),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Inspect for dead pixels, tinting, light bleed, gradient banding, or burn-in.',
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (var i = 0; i < _modes.length; i++)
              FilledButton.tonal(
                onPressed: () => _openOverlay(i),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        color: _modes[i].$2,
                        border: Border.all(color: Colors.grey),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(_modes[i].$1),
                  ],
                ),
              ),
            FilledButton.icon(
              onPressed: () => _openOverlay(0, gradient: true),
              icon: const Icon(Icons.gradient_rounded),
              label: const Text('Gradient Banding'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: () => _openOverlay(0),
          icon: const Icon(Icons.fullscreen_rounded),
          label: const Text('Start Full Sequence'),
        ),
      ],
    );
  }
}

class _TouchTestView extends StatefulWidget {
  const _TouchTestView();

  @override
  State<_TouchTestView> createState() => _TouchTestViewState();
}

class _TouchTestViewState extends State<_TouchTestView> {
  static const _cols = 6;
  static const _rows = 8;
  final Set<int> _painted = {};
  final Set<int> _activePointers = {};
  int _maxPointers = 0;

  void _paintAt(Offset localPos, Size size) {
    final cellW = size.width / _cols;
    final cellH = size.height / _rows;
    final c = (localPos.dx ~/ cellW).clamp(0, _cols - 1);
    final r = (localPos.dy ~/ cellH).clamp(0, _rows - 1);
    setState(() => _painted.add(r * _cols + c));
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final total = _cols * _rows;
    final pct = (_painted.length * 100 / total).round();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              Text('Painted: ${_painted.length}/$total ($pct%)'),
              const Spacer(),
              Text('Active: ${_activePointers.length} · Max: $_maxPointers'),
              IconButton(
                tooltip: 'Reset grid',
                onPressed: () => setState(() {
                  _painted.clear();
                  _maxPointers = 0;
                }),
                icon: const Icon(Icons.refresh_rounded),
              ),
            ],
          ),
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (ctx, constraints) {
              final size = Size(constraints.maxWidth, constraints.maxHeight);
              return Listener(
                onPointerDown: (e) {
                  setState(() {
                    _activePointers.add(e.pointer);
                    if (_activePointers.length > _maxPointers) {
                      _maxPointers = _activePointers.length;
                    }
                  });
                  _paintAt(e.localPosition, size);
                },
                onPointerMove: (e) => _paintAt(e.localPosition, size),
                onPointerUp: (e) =>
                    setState(() => _activePointers.remove(e.pointer)),
                onPointerCancel: (e) =>
                    setState(() => _activePointers.remove(e.pointer)),
                child: GridView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: _cols,
                  ),
                  itemCount: total,
                  itemBuilder: (_, i) {
                    final hit = _painted.contains(i);
                    return Container(
                      margin: const EdgeInsets.all(1),
                      decoration: BoxDecoration(
                        color: hit ? scheme.primary : scheme.surfaceContainerHigh,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: hit
                          ? Icon(Icons.check, color: scheme.onPrimary, size: 16)
                          : null,
                    );
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _SpeakerTestView extends StatelessWidget {
  const _SpeakerTestView();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Play system alert audio to confirm output. Attach `audioplayers` with stereo/sweep WAV assets for L/R channel isolation.',
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: () => SystemSound.play(SystemSoundType.alert),
          icon: const Icon(Icons.volume_up_rounded),
          label: const Text('Play System Test Tone'),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: () => SystemSound.play(SystemSoundType.click),
          icon: const Icon(Icons.touch_app_outlined),
          label: const Text('Play Click Pulse'),
        ),
      ],
    );
  }
}

class _VibrationTestView extends ConsumerStatefulWidget {
  const _VibrationTestView();

  @override
  ConsumerState<_VibrationTestView> createState() => _VibrationTestViewState();
}

class _VibrationTestViewState extends ConsumerState<_VibrationTestView> {
  String _status = 'Press a button to test haptic feedback.';

  Future<void> _pulse(String label, Future<void> Function() action) async {
    await action();
    if (mounted) setState(() => _status = 'Triggered: $label');
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(_status, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: () => _pulse('Single Heavy', HapticFeedback.heavyImpact),
          icon: const Icon(Icons.vibration_rounded),
          label: const Text('Single Heavy Pulse'),
        ),
        const SizedBox(height: 10),
        FilledButton.tonalIcon(
          onPressed: () => _pulse('Pattern (3×)', () async {
            for (var i = 0; i < 3; i++) {
              await HapticFeedback.mediumImpact();
              await Future<void>.delayed(const Duration(milliseconds: 180));
            }
          }),
          icon: const Icon(Icons.waves_rounded),
          label: const Text('Triple Pattern Pulse'),
        ),
      ],
    );
  }
}

class _ButtonsKeyboardTestView extends StatefulWidget {
  const _ButtonsKeyboardTestView();

  @override
  State<_ButtonsKeyboardTestView> createState() =>
      _ButtonsKeyboardTestViewState();
}

class _ButtonsKeyboardTestViewState extends State<_ButtonsKeyboardTestView> {
  final FocusNode _focusNode = FocusNode();
  final List<String> _recentKeys = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance
        .addPostFrameCallback((_) => _focusNode.requestFocus());
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return KeyboardListener(
      focusNode: _focusNode,
      autofocus: true,
      onKeyEvent: (event) {
        if (event is KeyDownEvent) {
          setState(() {
            _recentKeys.insert(0, event.logicalKey.keyLabel);
            if (_recentKeys.length > 24) _recentKeys.removeLast();
          });
        }
      },
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Press any physical key or hardware button',
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 6),
                  Text(
                    _recentKeys.isEmpty
                        ? 'Waiting for input…'
                        : 'Last key: ${_recentKeys.first}',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _recentKeys.map((k) => Chip(label: Text(k))).toList(),
          ),
        ],
      ),
    );
  }
}

class _SensorsCheckView extends ConsumerStatefulWidget {
  const _SensorsCheckView();

  @override
  ConsumerState<_SensorsCheckView> createState() => _SensorsCheckViewState();
}

class _SensorsCheckViewState extends ConsumerState<_SensorsCheckView> {
  StreamSubscription<dynamic>? _accelSub;
  StreamSubscription<dynamic>? _gyroSub;
  double _accelMag = 0;
  double _gyroMag = 0;
  int _accelEvents = 0;
  int _gyroEvents = 0;

  @override
  void initState() {
    super.initState();
    final hw = ref.read(hardwareServiceProvider);
    _accelSub = hw.accelerometerStream().listen((v) {
      if (mounted) {
        setState(() {
          _accelMag = v.magnitude;
          _accelEvents++;
        });
      }
    });
    _gyroSub = hw.gyroscopeStream().listen((v) {
      if (mounted) {
        setState(() {
          _gyroMag = v.magnitude;
          _gyroEvents++;
        });
      }
    });
  }

  @override
  void dispose() {
    _accelSub?.cancel();
    _gyroSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Move or rotate the device to confirm sensors report changing values.'),
        const SizedBox(height: 14),
        Card(
          child: ListTile(
            leading: Icon(_accelEvents > 0 ? Icons.check_circle_rounded : Icons.hourglass_empty_rounded),
            title: const Text('Accelerometer'),
            subtitle: Text('Events: $_accelEvents'),
            trailing: Text('${_accelMag.toStringAsFixed(2)} m/s²'),
          ),
        ),
        const SizedBox(height: 10),
        Card(
          child: ListTile(
            leading: Icon(_gyroEvents > 0 ? Icons.check_circle_rounded : Icons.hourglass_empty_rounded),
            title: const Text('Gyroscope'),
            subtitle: Text('Events: $_gyroEvents'),
            trailing: Text('${_gyroMag.toStringAsFixed(2)} rad/s'),
          ),
        ),
      ],
    );
  }
}

class _ConnectivityTestView extends ConsumerStatefulWidget {
  const _ConnectivityTestView();

  @override
  ConsumerState<_ConnectivityTestView> createState() =>
      _ConnectivityTestViewState();
}

class _ConnectivityTestViewState extends ConsumerState<_ConnectivityTestView> {
  List<String> _types = const [];
  String _pingResult = 'Not tested';
  bool _testing = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final t = await ref.read(hardwareServiceProvider).getConnectivityTypes();
    if (mounted) setState(() => _types = t);
  }

  Future<void> _ping() async {
    setState(() {
      _testing = true;
      _pingResult = 'Testing…';
    });
    final sw = Stopwatch()..start();
    try {
      final resp = await http
          .head(Uri.parse('https://www.google.com/generate_204'))
          .timeout(const Duration(seconds: 5));
      sw.stop();
      setState(() => _pingResult =
          'HTTP ${resp.statusCode} · ${sw.elapsedMilliseconds} ms');
    } catch (_) {
      setState(() => _pingResult = 'Offline or unreachable');
    } finally {
      if (mounted) setState(() => _testing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: ListTile(
            leading: const Icon(Icons.wifi_rounded),
            title: const Text('Active Connections'),
            subtitle: Text(_types.isEmpty ? 'Checking…' : _types.join(', ')),
          ),
        ),
        const SizedBox(height: 10),
        Card(
          child: ListTile(
            leading: const Icon(Icons.network_ping_rounded),
            title: const Text('Latency Ping Test'),
            subtitle: Text(_pingResult),
            trailing: FilledButton(
              onPressed: _testing ? null : _ping,
              child: const Text('Run Ping'),
            ),
          ),
        ),
      ],
    );
  }
}

class _BatteryTestView extends ConsumerWidget {
  const _BatteryTestView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return FutureBuilder<BatterySnapshot>(
      future: ref.read(hardwareServiceProvider).getBatterySnapshot(),
      builder: (ctx, snap) {
        final b = snap.data;
        if (b == null) {
          return const Center(child: CircularProgressIndicator());
        }
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.battery_std_rounded),
                    title: const Text('Battery Level'),
                    trailing: Text(
                      b.levelPercent < 0 ? 'N/A' : '${b.levelPercent}%',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.power_rounded),
                    title: const Text('Charging State'),
                    trailing: Text(b.stateLabel),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.health_and_safety_outlined),
                    title: const Text('Health'),
                    trailing: Text(b.healthLabel ?? 'Not exposed'),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _SystemInfoView extends ConsumerWidget {
  const _SystemInfoView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mq = MediaQuery.of(context);
    return FutureBuilder<DeviceSnapshot>(
      future: ref.read(hardwareServiceProvider).getDeviceSnapshot(),
      builder: (ctx, snap) {
        final d = snap.data;
        if (d == null) {
          return const Center(child: CircularProgressIndicator());
        }
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Column(
                children: [
                  ListTile(title: const Text('Model'), trailing: Text(d.model)),
                  const Divider(height: 1),
                  ListTile(title: const Text('OS'), trailing: Text('${d.osName} ${d.osVersion}')),
                  const Divider(height: 1),
                  ListTile(
                    title: const Text('Logical Screen'),
                    trailing: Text(
                      '${mq.size.width.round()}×${mq.size.height.round()} @ ${mq.devicePixelRatio.toStringAsFixed(1)}x',
                    ),
                  ),
                  for (final e in d.details.entries) ...[
                    const Divider(height: 1),
                    ListTile(
                      title: Text(e.key),
                      trailing: Flexible(
                        child: Text(e.value, textAlign: TextAlign.end),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _PerformanceBenchmarkView extends StatefulWidget {
  const _PerformanceBenchmarkView();

  @override
  State<_PerformanceBenchmarkView> createState() =>
      _PerformanceBenchmarkViewState();
}

class _PerformanceBenchmarkViewState extends State<_PerformanceBenchmarkView> {
  bool _running = false;
  int? _cpuMs;
  int? _memMs;
  int? _sortMs;
  int? _score;

  Future<void> _run() async {
    setState(() => _running = true);
    await Future<void>.delayed(const Duration(milliseconds: 50));

    // CPU: prime counting up to 40,000
    final swCpu = Stopwatch()..start();
    var primes = 0;
    for (var n = 2; n < 40000; n++) {
      var isP = true;
      final limit = math.sqrt(n).toInt();
      for (var d = 2; d <= limit; d++) {
        if (n % d == 0) {
          isP = false;
          break;
        }
      }
      if (isP) primes++;
    }
    swCpu.stop();

    // Memory: allocate & sum 500k ints
    final swMem = Stopwatch()..start();
    final list = List<int>.generate(500000, (i) => (i * 1103515245 + 12345) & 0xFFFF);
    final _ = list.fold<int>(0, (a, b) => a + b) + primes;
    swMem.stop();

    // Sort: sort 150k ints
    final swSort = Stopwatch()..start();
    final sub = list.sublist(0, 150000)..sort();
    final _ = sub.first;
    swSort.stop();

    final totalMs = math.max(1, swCpu.elapsedMilliseconds + swMem.elapsedMilliseconds + swSort.elapsedMilliseconds);
    final score = (120000 / totalMs).round();

    if (mounted) {
      setState(() {
        _cpuMs = swCpu.elapsedMilliseconds;
        _memMs = swMem.elapsedMilliseconds;
        _sortMs = swSort.elapsedMilliseconds;
        _score = score;
        _running = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Runs a short CPU (prime sieve), memory allocation, and sorting benchmark locally.',
        ),
        const SizedBox(height: 14),
        FilledButton.icon(
          onPressed: _running ? null : _run,
          icon: const Icon(Icons.play_arrow_rounded),
          label: Text(_running ? 'Running…' : 'Start Benchmark'),
        ),
        const SizedBox(height: 16),
        if (_score != null)
          Card(
            color: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.45),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Indicative Score',
                      style: Theme.of(context).textTheme.labelLarge),
                  Text(
                    '$_score pts',
                    style: Theme.of(context).textTheme.displaySmall?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Text('CPU (primes to 40k): $_cpuMs ms'),
                  Text('Memory (500k ints): $_memMs ms'),
                  Text('Sort (150k ints): $_sortMs ms'),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _InteractiveChecklistTestView extends StatefulWidget {
  const _InteractiveChecklistTestView({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.items,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final List<String> items;

  @override
  State<_InteractiveChecklistTestView> createState() =>
      _InteractiveChecklistTestViewState();
}

class _InteractiveChecklistTestViewState
    extends State<_InteractiveChecklistTestView> {
  final Set<int> _checked = {};

  @override
  Widget build(BuildContext context) {
    final pct = widget.items.isEmpty
        ? 0.0
        : _checked.length / widget.items.length;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(widget.icon, size: 32),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(widget.title,
                              style: Theme.of(context).textTheme.titleLarge),
                          Text(widget.subtitle,
                              style: Theme.of(context).textTheme.bodySmall),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                LinearProgressIndicator(value: pct),
                const SizedBox(height: 4),
                Text('${_checked.length} of ${widget.items.length} verified'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Column(
            children: [
              for (var i = 0; i < widget.items.length; i++) ...[
                if (i > 0) const Divider(height: 1),
                CheckboxListTile(
                  value: _checked.contains(i),
                  title: Text(widget.items[i]),
                  onChanged: (v) => setState(() {
                    if (v == true) {
                      _checked.add(i);
                    } else {
                      _checked.remove(i);
                    }
                  }),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
