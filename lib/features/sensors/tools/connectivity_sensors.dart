import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/hardware/hardware_interfaces.dart';
import '../../../core/models/tool_module.dart';
import '../../../core/state/app_providers.dart';
import '../../../core/utils/share_helper.dart';

List<ToolModule> buildConnectivitySensors() => [
      SimpleToolModule(
        id: 'sens_gps',
        title: 'GPS & Trip Log',
        subtitle: 'Coordinates, speed, altitude & live trip recorder',
        group: 'GPS',
        category: ToolCategory.sensors,
        icon: Icons.gps_fixed_rounded,
        keywords: ['gps', 'coordinates', 'latitude', 'longitude', 'speed', 'trip'],
        requiresPermission: true,
        permissionRationale:
            'Location access is used on-device for coordinates, speed, altitude, and trip logging.',
        builder: (_) => const _GpsTripScreen(),
      ),
      SimpleToolModule(
        id: 'sens_heart_rate',
        title: 'Heart Rate & BPM Tap Tool',
        subtitle: 'Tap-to-measure BPM, zones & Health Connect/HealthKit ready',
        group: 'Wearable',
        category: ToolCategory.sensors,
        icon: Icons.favorite_outline_rounded,
        keywords: ['heart rate', 'bpm', 'pulse', 'wearable', 'health connect'],
        builder: (_) => const _HeartRateTapView(),
      ),
      SimpleToolModule(
        id: 'sens_nfc',
        title: 'NFC NDEF Studio',
        subtitle: 'Build & inspect NDEF URI / Text / Wi-Fi tag payloads',
        group: 'External',
        category: ToolCategory.sensors,
        icon: Icons.nfc_rounded,
        keywords: ['nfc', 'rfid', 'ndef', 'tag', 'payload'],
        builder: (_) => const _NfcStudioView(),
      ),
      SimpleToolModule(
        id: 'sens_ble',
        title: 'Bluetooth LE & RSSI Estimator',
        subtitle: 'Path-loss distance estimator & beacon scanner preview',
        group: 'External',
        category: ToolCategory.sensors,
        icon: Icons.bluetooth_searching_rounded,
        keywords: ['bluetooth', 'ble', 'rssi', 'distance', 'beacon', 'iot'],
        builder: (_) => const _BleEstimatorView(),
      ),
      SimpleToolModule(
        id: 'sens_usb_serial',
        title: 'USB & Serial Console',
        subtitle: 'Baud framing, TX/RX terminal & CRC-8 / LRC checksum',
        group: 'External',
        category: ToolCategory.sensors,
        icon: Icons.usb_rounded,
        keywords: ['usb', 'serial', 'uart', 'baud', 'crc', 'arduino'],
        builder: (_) => const _SerialConsoleView(),
      ),
    ];

class _GpsTripScreen extends ConsumerStatefulWidget {
  const _GpsTripScreen();

  @override
  ConsumerState<_GpsTripScreen> createState() => _GpsTripScreenState();
}

class _GpsTripScreenState extends ConsumerState<_GpsTripScreen> {
  LocationSnapshot? _latest;
  StreamSubscription<LocationSnapshot>? _sub;
  bool _recording = false;
  final List<LocationSnapshot> _trip = [];
  String _status = 'Tap "Get Fix" or enable recording.';

  Future<void> _getFix() async {
    setState(() => _status = 'Acquiring location…');
    final loc = await ref.read(hardwareServiceProvider).getCurrentLocation();
    if (!mounted) return;
    setState(() {
      _latest = loc;
      _status = loc == null
          ? 'Location unavailable or permission denied.'
          : 'Fix acquired (±${loc.accuracyM.toStringAsFixed(1)} m)';
    });
  }

  void _toggleTrip() {
    if (_recording) {
      _sub?.cancel();
      _sub = null;
      setState(() => _recording = false);
      return;
    }
    setState(() {
      _trip.clear();
      _recording = true;
      _status = 'Recording trip log…';
    });
    _sub = ref.read(hardwareServiceProvider).locationStream().listen((snap) {
      if (!mounted) return;
      setState(() {
        _latest = snap;
        _trip.add(snap);
      });
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = _latest;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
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
                Text(_status, style: Theme.of(context).textTheme.labelLarge),
                const SizedBox(height: 8),
                SelectableText(
                  loc == null
                      ? 'Lat: —  ,  Lng: —'
                      : '${loc.latitude.toStringAsFixed(6)}, ${loc.longitude.toStringAsFixed(6)}',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  loc == null
                      ? 'Altitude: —   Speed: —'
                      : 'Altitude: ${loc.altitudeM.toStringAsFixed(1)} m   '
                          'Speed: ${(loc.speedMps * 3.6).toStringAsFixed(1)} km/h',
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilledButton.icon(
              onPressed: _getFix,
              icon: const Icon(Icons.my_location_rounded),
              label: const Text('Get Fix'),
            ),
            FilledButton.tonalIcon(
              onPressed: _toggleTrip,
              icon: Icon(_recording
                  ? Icons.stop_rounded
                  : Icons.fiber_manual_record_rounded),
              label: Text(
                  _recording ? 'Stop Trip (${_trip.length})' : 'Start Trip Log'),
            ),
            if (loc != null)
              OutlinedButton.icon(
                onPressed: () => ShareHelper.copyText(
                  context,
                  '${loc.latitude.toStringAsFixed(6)}, ${loc.longitude.toStringAsFixed(6)}',
                ),
                icon: const Icon(Icons.copy_rounded),
                label: const Text('Copy Coords'),
              ),
          ],
        ),
        const SizedBox(height: 12),
        const Text(
          'Per privacy policy, GPS coordinates stay on your device unless you export or copy them.',
        ),
      ],
    );
  }
}

class _HeartRateTapView extends StatefulWidget {
  const _HeartRateTapView();

  @override
  State<_HeartRateTapView> createState() => _HeartRateTapViewState();
}

class _HeartRateTapViewState extends State<_HeartRateTapView> {
  final List<DateTime> _taps = [];

  void _tapBeat() {
    setState(() {
      final now = DateTime.now();
      if (_taps.isNotEmpty &&
          now.difference(_taps.last).inSeconds > 4) {
        _taps.clear();
      }
      _taps.add(now);
      if (_taps.length > 12) _taps.removeAt(0);
    });
  }

  double? _bpm() {
    if (_taps.length < 2) return null;
    final totalMs = _taps.last.difference(_taps.first).inMilliseconds;
    if (totalMs <= 0) return null;
    return ((_taps.length - 1) * 60000.0) / totalMs;
  }

  @override
  Widget build(BuildContext context) {
    final bpm = _bpm();
    final zone = bpm == null
        ? 'Tap in rhythm with your pulse'
        : bpm < 60
            ? 'Below typical resting (athletes can be lower)'
            : bpm <= 100
                ? 'Typical resting range'
                : bpm <= 140
                    ? 'Elevated / light activity'
                    : 'High intensity';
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
                const Icon(Icons.favorite_rounded, size: 48, color: Colors.redAccent),
                const SizedBox(height: 6),
                Text(
                  bpm == null ? '-- BPM' : '${bpm.round()} BPM',
                  style: Theme.of(context)
                      .textTheme
                      .displaySmall
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                Text(zone),
                Text('Beats logged: ${_taps.length}',
                    style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        FilledButton.icon(
          onPressed: _tapBeat,
          style: FilledButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 20),
          ),
          icon: const Icon(Icons.touch_app_rounded),
          label: const Text('TAP ON BEAT', style: TextStyle(fontSize: 16)),
        ),
        const SizedBox(height: 8),
        OutlinedButton(
          onPressed: () => setState(_taps.clear),
          child: const Text('Reset'),
        ),
        const SizedBox(height: 10),
        const Text(
          'Indicative estimate only — not medical advice. Wearable sync uses Health Connect (Android) / HealthKit (iOS).',
        ),
      ],
    );
  }
}

class _NfcStudioView extends StatefulWidget {
  const _NfcStudioView();

  @override
  State<_NfcStudioView> createState() => _NfcStudioViewState();
}

class _NfcStudioViewState extends State<_NfcStudioView> {
  String _type = 'URI';
  final _payloadCtrl = TextEditingController(text: 'https://brightkit.app');

  @override
  void dispose() {
    _payloadCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final raw = _payloadCtrl.text.trim();
    final payloadBytes = raw.codeUnits.length;
    final ndefOverhead = _type == 'URI' ? 5 : 7;
    final totalBytes = payloadBytes + ndefOverhead;
    final fitsNtag213 = totalBytes <= 144;
    final fitsNtag215 = totalBytes <= 504;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SegmentedButton<String>(
          segments: const [
            ButtonSegment(value: 'URI', label: Text('URI')),
            ButtonSegment(value: 'Text', label: Text('Text')),
            ButtonSegment(value: 'Wi-Fi', label: Text('Wi-Fi')),
          ],
          selected: {_type},
          onSelectionChanged: (s) => setState(() => _type = s.first),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _payloadCtrl,
          maxLines: 3,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(labelText: 'NDEF $_type Payload'),
        ),
        const SizedBox(height: 12),
        Card(
          child: Column(
            children: [
              ListTile(
                title: const Text('Estimated NDEF Size'),
                trailing: Text('$totalBytes bytes',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
              ),
              const Divider(height: 1),
              ListTile(
                title: const Text('NTAG213 (144 B)'),
                trailing: Chip(label: Text(fitsNtag213 ? 'Fits' : 'Too large')),
              ),
              const Divider(height: 1),
              ListTile(
                title: const Text('NTAG215 (504 B)'),
                trailing: Chip(label: Text(fitsNtag215 ? 'Fits' : 'Too large')),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        FilledButton.tonalIcon(
          onPressed: () => ShareHelper.copyText(context, raw),
          icon: const Icon(Icons.copy_rounded),
          label: const Text('Copy Payload'),
        ),
        const SizedBox(height: 8),
        const Text(
          'Live tag reading uses `nfc_manager` on NFC-capable Android & CoreNFC iOS devices.',
        ),
      ],
    );
  }
}

class _BleEstimatorView extends StatefulWidget {
  const _BleEstimatorView();

  @override
  State<_BleEstimatorView> createState() => _BleEstimatorViewState();
}

class _BleEstimatorViewState extends State<_BleEstimatorView> {
  double _rssi = -68;
  double _txPower = -59;
  double _envFactor = 2.4;

  static const _sampleBeacons = [
    ('BrightKit Sensor Node A', 'D4:3A:2C:11:09:4F', -58),
    ('Office Env Beacon', 'A0:B1:C2:33:44:55', -71),
    ('BLE Thermometer #2', 'F2:18:7E:9A:01:22', -84),
  ];

  double _distanceM(double rssi) =>
      math.pow(10, (_txPower - rssi) / (10 * _envFactor)).toDouble();

  @override
  Widget build(BuildContext context) {
    final dist = _distanceM(_rssi);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          color: Theme.of(context)
              .colorScheme
              .primaryContainer
              .withValues(alpha: 0.45),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Text('Estimated BLE Distance',
                    style: Theme.of(context).textTheme.labelLarge),
                Text(
                  '${dist.toStringAsFixed(2)} m',
                  style: Theme.of(context)
                      .textTheme
                      .displaySmall
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                Text('RSSI ${_rssi.round()} dBm · TxPower ${_txPower.round()} dBm'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text('Measured RSSI: ${_rssi.round()} dBm'),
        Slider(
          value: _rssi,
          min: -100,
          max: -30,
          onChanged: (v) => setState(() => _rssi = v),
        ),
        Text('TxPower @ 1m: ${_txPower.round()} dBm'),
        Slider(
          value: _txPower,
          min: -80,
          max: -40,
          onChanged: (v) => setState(() => _txPower = v),
        ),
        Text('Environment Factor n: ${_envFactor.toStringAsFixed(1)}'),
        Slider(
          value: _envFactor,
          min: 2.0,
          max: 4.0,
          divisions: 20,
          onChanged: (v) => setState(() => _envFactor = v),
        ),
        const SizedBox(height: 10),
        Text('Sample Beacons (tap to measure)',
            style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 6),
        for (final (name, mac, rssi) in _sampleBeacons)
          Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: const Icon(Icons.bluetooth_rounded),
              title: Text(name),
              subtitle: Text('$mac · ~${_distanceM(rssi.toDouble()).toStringAsFixed(1)} m'),
              trailing: Text('$rssi dBm'),
              onTap: () => setState(() => _rssi = rssi.toDouble()),
            ),
          ),
      ],
    );
  }
}

class _SerialConsoleView extends StatefulWidget {
  const _SerialConsoleView();

  @override
  State<_SerialConsoleView> createState() => _SerialConsoleViewState();
}

class _SerialConsoleViewState extends State<_SerialConsoleView> {
  final _txCtrl = TextEditingController(text: 'AT+VER?');
  int _baud = 115200;
  String _ending = 'CRLF';
  final List<String> _log = ['[READY] Simulated UART 115200 8N1'];

  int _crc8(List<int> bytes) {
    var crc = 0;
    for (final b in bytes) {
      crc ^= b;
      for (var i = 0; i < 8; i++) {
        crc = (crc & 0x80) != 0 ? ((crc << 1) ^ 0x07) & 0xFF : (crc << 1) & 0xFF;
      }
    }
    return crc;
  }

  void _send() {
    final msg = _txCtrl.text;
    if (msg.isEmpty) return;
    final bytes = msg.codeUnits;
    final crc = _crc8(bytes).toRadixString(16).padLeft(2, '0').toUpperCase();
    final lrc = ((~bytes.fold<int>(0, (a, b) => a + b) + 1) & 0xFF)
        .toRadixString(16)
        .padLeft(2, '0')
        .toUpperCase();
    setState(() {
      _log.insert(0, 'TX ($_ending) > $msg  [CRC8:0x$crc LRC:0x$lrc]');
      if (msg.toUpperCase().contains('AT')) {
        _log.insert(0, 'RX < OK (Bright Kit Virtual Serial)');
      }
      if (_log.length > 20) _log.removeRange(20, _log.length);
    });
  }

  @override
  void dispose() {
    _txCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<int>(
                initialValue: _baud,
                decoration: const InputDecoration(labelText: 'Baud Rate'),
                items: const [9600, 19200, 38400, 57600, 115200, 921600]
                    .map((b) => DropdownMenuItem(value: b, child: Text('$b')))
                    .toList(),
                onChanged: (v) => setState(() => _baud = v ?? 115200),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: DropdownButtonFormField<String>(
                initialValue: _ending,
                decoration: const InputDecoration(labelText: 'Line Ending'),
                items: const ['None', 'LF', 'CR', 'CRLF']
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (v) => setState(() => _ending = v ?? 'CRLF'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _txCtrl,
                decoration: const InputDecoration(labelText: 'Command (ASCII)'),
              ),
            ),
            const SizedBox(width: 8),
            FilledButton.icon(
              onPressed: _send,
              icon: const Icon(Icons.send_rounded),
              label: const Text('Send'),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final line in _log)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: SelectableText(
                      line,
                      style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
