import 'dart:convert';

import 'package:decimal/decimal.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

import '../../../core/models/converter_models.dart';
import '../../../core/models/tool_module.dart';
import '../../../core/state/app_providers.dart';
import '../../../core/utils/decimal_math.dart';
import '../../../core/utils/expression_parser.dart';
import '../../../core/utils/number_to_words.dart';
import '../../../core/utils/share_helper.dart';
import '../unit_definitions.dart';
import '../widgets/converter_view.dart';

List<ToolModule> buildConverterTools() {
  ToolModule std(String id, String title, String group, IconData icon,
          UnitGroup unitGroup, List<String> keywords) =>
      SimpleToolModule(
        id: id,
        title: title,
        subtitle: '${unitGroup.units.length} units · bidirectional',
        group: group,
        category: ToolCategory.converters,
        icon: icon,
        keywords: keywords,
        builder: (_) => ConverterView(group: unitGroup),
      );

  return [
    // Physical (12)
    std('conv_length', 'Length', 'Physical', Icons.straighten_rounded, UnitCatalog.length, ['m', 'ft', 'inch', 'km', 'mile']),
    std('conv_area', 'Area', 'Physical', Icons.crop_square_rounded, UnitCatalog.area, ['sqft', 'acre', 'hectare', 'sqm']),
    std('conv_volume', 'Volume', 'Physical', Icons.local_drink_outlined, UnitCatalog.volume, ['litre', 'ml', 'gallon', 'cup']),
    std('conv_weight', 'Weight & Mass', 'Physical', Icons.scale_rounded, UnitCatalog.weight, ['kg', 'lb', 'gram', 'tola']),
    std('conv_temperature', 'Temperature', 'Physical', Icons.thermostat_rounded, UnitCatalog.temperature, ['celsius', 'fahrenheit', 'kelvin']),
    std('conv_speed', 'Speed', 'Physical', Icons.speed_rounded, UnitCatalog.speed, ['kmh', 'mph', 'knots', 'mach']),
    std('conv_pressure', 'Pressure', 'Physical', Icons.compress_rounded, UnitCatalog.pressure, ['bar', 'psi', 'pa', 'atm']),
    std('conv_force', 'Force', 'Physical', Icons.fitness_center_rounded, UnitCatalog.force, ['newton', 'kgf', 'lbf']),
    std('conv_energy', 'Energy', 'Physical', Icons.bolt_outlined, UnitCatalog.energy, ['joule', 'calorie', 'kwh', 'btu']),
    std('conv_power', 'Power', 'Physical', Icons.flash_on_outlined, UnitCatalog.power, ['watt', 'kw', 'hp']),
    std('conv_torque', 'Torque', 'Physical', Icons.rotate_right_rounded, UnitCatalog.torque, ['nm', 'lb-ft']),
    std('conv_angle', 'Angle', 'Physical', Icons.architecture_rounded, UnitCatalog.angle, ['degree', 'radian', 'grad']),

    // Digital (5)
    std('conv_data_size', 'Data Size', 'Digital', Icons.storage_rounded, UnitCatalog.dataSize, ['mb', 'gb', 'tb', 'byte', 'kib']),
    std('conv_data_rate', 'Data Rate', 'Digital', Icons.network_check_rounded, UnitCatalog.dataRate, ['mbps', 'bandwidth', 'speed']),
    SimpleToolModule(
      id: 'conv_number_base',
      title: 'Number Base',
      subtitle: 'Convert BIN, OCT, DEC & HEX instantaneously',
      group: 'Digital',
      category: ToolCategory.converters,
      icon: Icons.looks_one_outlined,
      keywords: ['binary', 'hex', 'octal', 'decimal', 'radix'],
      builder: (_) => const _NumberBaseView(),
    ),
    SimpleToolModule(
      id: 'conv_text_encoding',
      title: 'Text Encoding',
      subtitle: 'Base64 & URL encode / decode offline',
      group: 'Digital',
      category: ToolCategory.converters,
      icon: Icons.data_object_rounded,
      keywords: ['base64', 'url', 'encode', 'decode'],
      builder: (_) => const _TextEncodingView(),
    ),
    SimpleToolModule(
      id: 'conv_colour',
      title: 'Colour Converter',
      subtitle: 'HEX, RGB & HSL with live swatch preview',
      group: 'Digital',
      category: ToolCategory.converters,
      icon: Icons.color_lens_outlined,
      keywords: ['hex', 'rgb', 'hsl', 'color', 'colour'],
      builder: (_) => const _ColourConverterView(),
    ),

    // Everyday (5)
    std('conv_time', 'Time Units', 'Everyday', Icons.timer_outlined, UnitCatalog.time, ['sec', 'min', 'hour', 'day', 'week']),
    SimpleToolModule(
      id: 'conv_timezone',
      title: 'Time Zone Converter',
      subtitle: 'Compare IST, UTC, EST, PST, GMT, JST & more',
      group: 'Everyday',
      category: ToolCategory.converters,
      icon: Icons.public_rounded,
      keywords: ['utc', 'ist', 'est', 'pst', 'gmt', 'world clock'],
      builder: (_) => const _TimeZoneView(),
    ),
    std('conv_fuel', 'Fuel Economy', 'Everyday', Icons.local_gas_station_outlined, UnitCatalog.fuelEconomy, ['mileage', 'kml', 'mpg']),
    std('conv_cooking', 'Cooking Units', 'Everyday', Icons.kitchen_outlined, UnitCatalog.cooking, ['cup', 'tbsp', 'tsp', 'ml']),
    SimpleToolModule(
      id: 'conv_clothing',
      title: 'Shoe & Clothing Size',
      subtitle: 'IN / UK / US / EU quick size matrix',
      group: 'Everyday',
      category: ToolCategory.converters,
      icon: Icons.checkroom_outlined,
      keywords: ['shoe', 'shirt', 'size', 'eu', 'us', 'uk', 'india'],
      builder: (_) => const _ClothingSizeView(),
    ),

    // Regional (3)
    SimpleToolModule(
      id: 'conv_indian_land',
      title: 'Indian Land Units',
      subtitle: 'State-specific Bigha, Guntha, Katha, Cent & Kanal',
      group: 'Regional',
      category: ToolCategory.converters,
      icon: Icons.landscape_outlined,
      keywords: ['bigha', 'guntha', 'acre', 'hectare', 'katha', 'marla', 'land', 'india'],
      builder: (_) => const _IndianLandView(),
    ),
    SimpleToolModule(
      id: 'conv_lakh_crore',
      title: 'Lakh & Crore Formatter',
      subtitle: 'Indian vs International number grouping',
      group: 'Regional',
      category: ToolCategory.converters,
      icon: Icons.currency_rupee_rounded,
      keywords: ['lakh', 'crore', 'million', 'billion', 'format'],
      builder: (_) => const _LakhCroreView(),
    ),
    SimpleToolModule(
      id: 'conv_number_words',
      title: 'Number to Words',
      subtitle: 'English, Hindi (हिन्दी) & Marathi (मराठी)',
      group: 'Regional',
      category: ToolCategory.converters,
      icon: Icons.translate_rounded,
      keywords: ['words', 'cheque', 'hindi', 'marathi', 'english'],
      builder: (_) => const _NumberToWordsView(),
    ),

    // Currency (1)
    SimpleToolModule(
      id: 'conv_currency',
      title: 'Currency Converter',
      subtitle: 'Offline cached fallback + optional live refresh',
      group: 'Currency',
      category: ToolCategory.converters,
      icon: Icons.currency_exchange_rounded,
      keywords: ['currency', 'usd', 'inr', 'eur', 'forex', 'exchange'],
      builder: (_) => const _CurrencyConverterView(),
    ),
  ];
}

class _NumberBaseView extends StatefulWidget {
  const _NumberBaseView();

  @override
  State<_NumberBaseView> createState() => _NumberBaseViewState();
}

class _NumberBaseViewState extends State<_NumberBaseView> {
  final _dec = TextEditingController(text: '255');
  final _hex = TextEditingController(text: 'FF');
  final _bin = TextEditingController(text: '11111111');
  final _oct = TextEditingController(text: '377');

  void _updateFrom(int value) {
    _dec.text = value.toString();
    _hex.text = value.toRadixString(16).toUpperCase();
    _bin.text = value.toRadixString(2);
    _oct.text = value.toRadixString(8);
  }

  @override
  void dispose() {
    _dec.dispose();
    _hex.dispose();
    _bin.dispose();
    _oct.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _field(_dec, 'Decimal (DEC)', 10),
        const SizedBox(height: 12),
        _field(_hex, 'Hexadecimal (HEX)', 16),
        const SizedBox(height: 12),
        _field(_bin, 'Binary (BIN)', 2),
        const SizedBox(height: 12),
        _field(_oct, 'Octal (OCT)', 8),
      ],
    );
  }

  Widget _field(TextEditingController c, String label, int radix) => TextField(
        controller: c,
        decoration: InputDecoration(labelText: label),
        onChanged: (v) {
          final parsed = int.tryParse(v.trim(), radix: radix);
          if (parsed != null) {
            setState(() {
              if (radix != 10) _dec.text = parsed.toString();
              if (radix != 16) _hex.text = parsed.toRadixString(16).toUpperCase();
              if (radix != 2) _bin.text = parsed.toRadixString(2);
              if (radix != 8) _oct.text = parsed.toRadixString(8);
            });
          } else if (v.isEmpty) {
            _updateFrom(0);
          }
        },
      );
}

class _TextEncodingView extends StatefulWidget {
  const _TextEncodingView();

  @override
  State<_TextEncodingView> createState() => _TextEncodingViewState();
}

class _TextEncodingViewState extends State<_TextEncodingView> {
  final _input = TextEditingController(text: 'Hello Bright Kit!');
  String _mode = 'Base64';
  bool _encode = true;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    String output;
    try {
      if (_mode == 'Base64') {
        output = _encode
            ? base64Encode(utf8.encode(_input.text))
            : utf8.decode(base64Decode(_input.text.trim()));
      } else {
        output = _encode
            ? Uri.encodeComponent(_input.text)
            : Uri.decodeComponent(_input.text);
      }
    } catch (_) {
      output = 'Invalid encoded input for $_mode decode.';
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SegmentedButton<String>(
          segments: const [
            ButtonSegment(value: 'Base64', label: Text('Base64')),
            ButtonSegment(value: 'URL', label: Text('URL')),
          ],
          selected: {_mode},
          onSelectionChanged: (s) => setState(() => _mode = s.first),
        ),
        const SizedBox(height: 10),
        SegmentedButton<bool>(
          segments: const [
            ButtonSegment(value: true, label: Text('Encode')),
            ButtonSegment(value: false, label: Text('Decode')),
          ],
          selected: {_encode},
          onSelectionChanged: (s) => setState(() => _encode = s.first),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _input,
          maxLines: 4,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(labelText: 'Input Text'),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text('Output', style: Theme.of(context).textTheme.labelLarge),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.copy_rounded),
                      onPressed: () => ShareHelper.copyText(context, output),
                    ),
                  ],
                ),
                SelectableText(output),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ColourConverterView extends StatefulWidget {
  const _ColourConverterView();

  @override
  State<_ColourConverterView> createState() => _ColourConverterViewState();
}

class _ColourConverterViewState extends State<_ColourConverterView> {
  double _r = 15, _g = 118, _b = 110;

  @override
  Widget build(BuildContext context) {
    final c = Color.fromARGB(255, _r.round(), _g.round(), _b.round());
    final hex =
        '#${_r.round().toRadixString(16).padLeft(2, '0')}${_g.round().toRadixString(16).padLeft(2, '0')}${_b.round().toRadixString(16).padLeft(2, '0')}'
            .toUpperCase();
    final hsl = HSLColor.fromColor(c);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          height: 110,
          decoration: BoxDecoration(
            color: c,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.black26),
          ),
        ),
        const SizedBox(height: 16),
        _slider('Red (R)', _r, Colors.red, (v) => setState(() => _r = v)),
        _slider('Green (G)', _g, Colors.green, (v) => setState(() => _g = v)),
        _slider('Blue (B)', _b, Colors.blue, (v) => setState(() => _b = v)),
        const SizedBox(height: 12),
        Card(
          child: Column(
            children: [
              ListTile(
                title: const Text('HEX'),
                trailing: SelectableText(hex, style: const TextStyle(fontWeight: FontWeight.bold)),
              ),
              const Divider(height: 1),
              ListTile(
                title: const Text('RGB'),
                trailing: SelectableText('rgb(${_r.round()}, ${_g.round()}, ${_b.round()})'),
              ),
              const Divider(height: 1),
              ListTile(
                title: const Text('HSL'),
                trailing: SelectableText(
                  'hsl(${hsl.hue.toStringAsFixed(0)}, ${(hsl.saturation * 100).toStringAsFixed(0)}%, ${(hsl.lightness * 100).toStringAsFixed(0)}%)',
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _slider(String label, double v, Color col, ValueChanged<double> onC) =>
      Row(
        children: [
          SizedBox(width: 72, child: Text(label)),
          Expanded(
            child: Slider(
              value: v,
              min: 0,
              max: 255,
              activeColor: col,
              onChanged: onC,
            ),
          ),
          SizedBox(width: 36, child: Text('${v.round()}')),
        ],
      );
}

class _TimeZoneView extends StatefulWidget {
  const _TimeZoneView();

  @override
  State<_TimeZoneView> createState() => _TimeZoneViewState();
}

class _TimeZoneViewState extends State<_TimeZoneView> {
  static const _zones = [
    ('UTC', 0.0),
    ('IST (India)', 5.5),
    ('GMT (London)', 0.0),
    ('CET (Paris)', 1.0),
    ('GST (Dubai)', 4.0),
    ('SGT (Singapore)', 8.0),
    ('JST (Tokyo)', 9.0),
    ('AEST (Sydney)', 10.0),
    ('EST (New York)', -5.0),
    ('PST (Los Angeles)', -8.0),
  ];

  @override
  Widget build(BuildContext context) {
    final nowUtc = DateTime.now().toUtc();
    final fmt = DateFormat('EEE, dd MMM · HH:mm');
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: _zones.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (_, i) {
        final (name, offset) = _zones[i];
        final dt = nowUtc.add(Duration(minutes: (offset * 60).round()));
        final sign = offset >= 0 ? '+' : '';
        return Card(
          child: ListTile(
            title: Text(name),
            subtitle: Text('UTC$sign${offset.toStringAsFixed(offset % 1 == 0 ? 0 : 1)}'),
            trailing: Text(
              fmt.format(dt),
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ClothingSizeView extends StatelessWidget {
  const _ClothingSizeView();

  static const _shoeRows = [
    ['6', '5', '6', '39', '24.6'],
    ['7', '6', '7', '40', '25.4'],
    ['8', '7', '8', '41', '26.2'],
    ['9', '8', '9', '42', '27.0'],
    ['10', '9', '10', '43', '27.9'],
    ['11', '10', '11', '44', '28.7'],
    ['12', '11', '12', '45', '29.5'],
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Card(
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columns: const [
              DataColumn(label: Text('IN')),
              DataColumn(label: Text('UK')),
              DataColumn(label: Text('US (M)')),
              DataColumn(label: Text('EU')),
              DataColumn(label: Text('Foot cm')),
            ],
            rows: _shoeRows
                .map((r) => DataRow(cells: r.map((c) => DataCell(Text(c))).toList()))
                .toList(),
          ),
        ),
      ),
    );
  }
}

class _IndianLandView extends StatefulWidget {
  const _IndianLandView();

  @override
  State<_IndianLandView> createState() => _IndianLandViewState();
}

class _IndianLandViewState extends State<_IndianLandView> {
  String _state = 'Maharashtra';
  String _fromUnit = 'Guntha';
  final _valCtrl = TextEditingController(text: '10');

  @override
  void dispose() {
    _valCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final map = UnitCatalog.indianLandByStateSqFt[_state]!;
    if (!map.containsKey(_fromUnit)) _fromUnit = map.keys.first;
    final val = double.tryParse(_valCtrl.text.trim()) ?? 0;
    final baseSqFt = val * map[_fromUnit]!;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        DropdownButtonFormField<String>(
          initialValue: _state,
          decoration: const InputDecoration(labelText: 'State / Region'),
          items: UnitCatalog.indianLandByStateSqFt.keys
              .map((s) => DropdownMenuItem(value: s, child: Text(s)))
              .toList(),
          onChanged: (v) => setState(() {
            _state = v ?? _state;
            _fromUnit = UnitCatalog.indianLandByStateSqFt[_state]!.keys.first;
          }),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _valCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(labelText: 'Area Value'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: DropdownButtonFormField<String>(
                initialValue: _fromUnit,
                decoration: const InputDecoration(labelText: 'From Unit'),
                items: map.keys
                    .map((k) => DropdownMenuItem(value: k, child: Text(k)))
                    .toList(),
                onChanged: (v) => setState(() => _fromUnit = v ?? _fromUnit),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Card(
          child: Column(
            children: [
              for (final entry in map.entries) ...[
                ListTile(
                  title: Text(entry.key),
                  trailing: SelectableText(
                    ExpressionParser.formatResult(baseSqFt / entry.value, maxDecimals: 5),
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                if (entry.key != map.keys.last) const Divider(height: 1),
              ],
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Note: Traditional units such as Bigha and Katha vary by district; verify locally before legal use.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

class _LakhCroreView extends StatefulWidget {
  const _LakhCroreView();

  @override
  State<_LakhCroreView> createState() => _LakhCroreViewState();
}

class _LakhCroreViewState extends State<_LakhCroreView> {
  final _ctrl = TextEditingController(text: '12345678.50');

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dec = DecimalMath.parseOrZero(_ctrl.text);
    final lakhs = DecimalMath.div(dec, Decimal.fromInt(100000), scale: 4);
    final crores = DecimalMath.div(dec, Decimal.fromInt(10000000), scale: 4);
    final millions = DecimalMath.div(dec, Decimal.fromInt(1000000), scale: 4);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        TextField(
          controller: _ctrl,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(labelText: 'Number'),
        ),
        const SizedBox(height: 16),
        Card(
          child: Column(
            children: [
              ListTile(
                title: const Text('Indian Format'),
                trailing: SelectableText(DecimalMath.formatIndian(dec)),
              ),
              const Divider(height: 1),
              ListTile(
                title: const Text('International Format'),
                trailing: SelectableText(DecimalMath.formatStandard(dec)),
              ),
              const Divider(height: 1),
              ListTile(
                title: const Text('In Lakhs'),
                trailing: SelectableText('$lakhs Lakh'),
              ),
              const Divider(height: 1),
              ListTile(
                title: const Text('In Crores'),
                trailing: SelectableText('$crores Crore'),
              ),
              const Divider(height: 1),
              ListTile(
                title: const Text('In Millions'),
                trailing: SelectableText('$millions M'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _NumberToWordsView extends StatefulWidget {
  const _NumberToWordsView();

  @override
  State<_NumberToWordsView> createState() => _NumberToWordsViewState();
}

class _NumberToWordsViewState extends State<_NumberToWordsView> {
  final _ctrl = TextEditingController(text: '125430');

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final n = int.tryParse(_ctrl.text.replaceAll(',', '').trim()) ?? 0;
    final enIn = NumberToWords.toEnglishIndian(n);
    final enInt = NumberToWords.toEnglishInternational(n);
    final hi = NumberToWords.toHindi(n);
    final mr = NumberToWords.toMarathi(n);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        TextField(
          controller: _ctrl,
          keyboardType: TextInputType.number,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(labelText: 'Whole Number'),
        ),
        const SizedBox(height: 16),
        _wordCard('English (Indian · Lakh/Crore)', enIn),
        const SizedBox(height: 10),
        _wordCard('English (International · Million)', enInt),
        const SizedBox(height: 10),
        _wordCard('हिन्दी (Hindi)', hi),
        const SizedBox(height: 10),
        _wordCard('मराठी (Marathi)', mr),
      ],
    );
  }

  Widget _wordCard(String title, String text) => Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(title, style: Theme.of(context).textTheme.labelLarge),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.copy_rounded, size: 18),
                    onPressed: () => ShareHelper.copyText(context, text),
                  ),
                ],
              ),
              SelectableText(
                text,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
          ),
        ),
      );
}

class _CurrencyConverterView extends ConsumerStatefulWidget {
  const _CurrencyConverterView();

  @override
  ConsumerState<_CurrencyConverterView> createState() =>
      _CurrencyConverterViewState();
}

class _CurrencyConverterViewState
    extends ConsumerState<_CurrencyConverterView> {
  Map<String, double> _rates = Map.from(UnitCatalog.fallbackUsdRates);
  DateTime _updatedAt = DateTime(2026, 12, 31);
  bool _isFallback = true;
  bool _loading = false;
  String _from = 'USD';
  String _to = 'INR';
  final _amtCtrl = TextEditingController(text: '100');

  @override
  void initState() {
    super.initState();
    _loadCached();
  }

  Future<void> _loadCached() async {
    final cached = await ref.read(repositoryProvider).loadCachedRates();
    if (cached != null && mounted) {
      setState(() {
        _rates = cached.rates;
        _updatedAt = cached.updatedAt;
        _isFallback = false;
      });
    }
  }

  Future<void> _refreshOnline() async {
    setState(() => _loading = true);
    try {
      final resp = await http
          .get(Uri.parse('https://open.er-api.com/v6/latest/USD'))
          .timeout(const Duration(seconds: 6));
      if (resp.statusCode == 200) {
        final data = jsonDecode(resp.body) as Map<String, dynamic>;
        final rawRates = data['rates'] as Map<String, dynamic>;
        final parsed = <String, double>{};
        for (final k in UnitCatalog.fallbackUsdRates.keys) {
          final v = rawRates[k];
          if (v is num) parsed[k] = v.toDouble();
        }
        if (parsed.isNotEmpty) {
          final now = DateTime.now();
          await ref.read(repositoryProvider).saveCachedRates(parsed, now);
          if (mounted) {
            setState(() {
              _rates = parsed;
              _updatedAt = now;
              _isFallback = false;
            });
          }
        }
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Offline — using cached fallback rates.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _amtCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final amt = DecimalMath.parseOrZero(_amtCtrl.text);
    final fromRate = Decimal.parse((_rates[_from] ?? 1.0).toStringAsFixed(6));
    final toRate = Decimal.parse((_rates[_to] ?? 1.0).toStringAsFixed(6));
    final usd = DecimalMath.div(amt, fromRate, scale: 8);
    final converted = DecimalMath.round2(usd * toRate);
    final fmt = DateFormat('dd MMM yyyy, HH:mm');

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: ListTile(
            leading: Icon(
              _isFallback ? Icons.cloud_off_rounded : Icons.cloud_done_rounded,
            ),
            title: Text(_isFallback
                ? 'Offline fallback rates'
                : 'Cached live rates'),
            subtitle: Text('Last updated: ${fmt.format(_updatedAt)}'),
            trailing: FilledButton.tonalIcon(
              onPressed: _loading ? null : _refreshOnline,
              icon: _loading
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.refresh_rounded),
              label: const Text('Refresh'),
            ),
          ),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _amtCtrl,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(labelText: 'Amount'),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<String>(
                initialValue: _from,
                decoration: const InputDecoration(labelText: 'From'),
                items: _rates.keys
                    .map((k) => DropdownMenuItem(value: k, child: Text(k)))
                    .toList(),
                onChanged: (v) => setState(() => _from = v ?? _from),
              ),
            ),
            IconButton(
              tooltip: 'Swap currencies',
              icon: const Icon(Icons.swap_horiz_rounded),
              onPressed: () => setState(() {
                final t = _from;
                _from = _to;
                _to = t;
              }),
            ),
            Expanded(
              child: DropdownButtonFormField<String>(
                initialValue: _to,
                decoration: const InputDecoration(labelText: 'To'),
                items: _rates.keys
                    .map((k) => DropdownMenuItem(value: k, child: Text(k)))
                    .toList(),
                onChanged: (v) => setState(() => _to = v ?? _to),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Card(
          color: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.45),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Converted Amount (exact decimal)',
                    style: Theme.of(context).textTheme.labelLarge),
                const SizedBox(height: 6),
                SelectableText(
                  '$converted $_to',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        fontFeatures: const [FontFeature.tabularFigures()],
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
