import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/models/tool_module.dart';
import '../calculator_engines.dart';
import '../widgets/calculator_scaffold.dart';

List<ToolModule> buildEngineeringCalculators() => [
      SimpleToolModule(
        id: 'calc_ohms_law',
        title: "Ohm's Law",
        subtitle: 'Solve Voltage, Current, Resistance & Power',
        group: 'Engineering',
        category: ToolCategory.calculators,
        icon: Icons.bolt_rounded,
        keywords: ['ohm', 'voltage', 'current', 'resistance', 'amps', 'electronics'],
        builder: (_) => const _OhmsLawView(),
      ),
      SimpleToolModule(
        id: 'calc_resistor_color',
        title: 'Resistor Colour Code',
        subtitle: '4-band visual resistor decoder',
        group: 'Engineering',
        category: ToolCategory.calculators,
        icon: Icons.palette_outlined,
        keywords: ['resistor', 'bands', 'ohms', 'color code', 'electronics'],
        builder: (_) => const _ResistorCodeView(),
      ),
      SimpleToolModule(
        id: 'calc_electrical_power',
        title: 'Electrical Power',
        subtitle: 'Watts, VA, power factor & energy cost',
        group: 'Engineering',
        category: ToolCategory.calculators,
        icon: Icons.electric_bolt_rounded,
        keywords: ['watt', 'kwh', 'power', 'electricity', 'bill'],
        builder: (_) => const _ElectricalPowerView(),
      ),
      SimpleToolModule(
        id: 'calc_led_resistor',
        title: 'LED Resistor',
        subtitle: 'Series resistor & nearest standard E12 value',
        group: 'Engineering',
        category: ToolCategory.calculators,
        icon: Icons.lightbulb_outline_rounded,
        keywords: ['led', 'resistor', 'e12', 'electronics'],
        builder: (_) => const _LedResistorView(),
      ),
    ];

class _OhmsLawView extends StatefulWidget {
  const _OhmsLawView();

  @override
  State<_OhmsLawView> createState() => _OhmsLawViewState();
}

class _OhmsLawViewState extends State<_OhmsLawView> {
  final _v = TextEditingController(text: '12');
  final _r = TextEditingController(text: '470');
  String _solveFor = 'I';

  @override
  void dispose() {
    _v.dispose();
    _r.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a = double.tryParse(_v.text) ?? 0;
    final b = double.tryParse(_r.text) ?? 0;
    double v = 0, i = 0, r = 0, p = 0;
    if (_solveFor == 'I') {
      v = a;
      r = b;
      i = r == 0 ? 0 : v / r;
      p = v * i;
    } else if (_solveFor == 'V') {
      i = a;
      r = b;
      v = i * r;
      p = v * i;
    } else {
      v = a;
      i = b;
      r = i == 0 ? 0 : v / i;
      p = v * i;
    }
    final mainVal = switch (_solveFor) {
      'I' => '${(i * 1000).toStringAsFixed(2)} mA',
      'V' => '${v.toStringAsFixed(3)} V',
      _ => '${r.toStringAsFixed(2)} Ω',
    };

    return CalculatorScaffold(
      toolId: 'calc_ohms_law',
      toolTitle: "Ohm's Law",
      latestResult: mainVal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'I', label: Text('Solve I')),
              ButtonSegment(value: 'V', label: Text('Solve V')),
              ButtonSegment(value: 'R', label: Text('Solve R')),
            ],
            selected: {_solveFor},
            onSelectionChanged: (s) => setState(() => _solveFor = s.first),
          ),
          const SizedBox(height: 12),
          CalcNumberField(
            controller: _v,
            label: _solveFor == 'V' ? 'Current (A)' : 'Voltage (V)',
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          CalcNumberField(
            controller: _r,
            label: _solveFor == 'R' ? 'Current (A)' : 'Resistance (Ω)',
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 16),
          ResultHighlightCard(
            label: 'Solved $_solveFor',
            value: mainVal,
            rows: [
              ('Voltage (V)', '${v.toStringAsFixed(3)} V'),
              ('Current (I)', '${i.toStringAsFixed(4)} A (${(i * 1000).toStringAsFixed(2)} mA)'),
              ('Resistance (R)', '${r.toStringAsFixed(2)} Ω'),
              ('Power (P)', '${p.toStringAsFixed(3)} W'),
            ],
          ),
        ],
      ),
    );
  }
}

class _ResistorCodeView extends StatefulWidget {
  const _ResistorCodeView();

  @override
  State<_ResistorCodeView> createState() => _ResistorCodeViewState();
}

class _ResistorCodeViewState extends State<_ResistorCodeView> {
  static const _bands = [
    ('Black', Color(0xFF111827), 0),
    ('Brown', Color(0xFF78350F), 1),
    ('Red', Color(0xFFDC2626), 2),
    ('Orange', Color(0xFFEA580C), 3),
    ('Yellow', Color(0xFFEAB308), 4),
    ('Green', Color(0xFF16A34A), 5),
    ('Blue', Color(0xFF2563EB), 6),
    ('Violet', Color(0xFF7C3AED), 7),
    ('Grey', Color(0xFF6B7280), 8),
    ('White', Color(0xFFF3F4F6), 9),
  ];

  static const _tolerances = [
    ('Brown ±1%', Color(0xFF78350F), '±1%'),
    ('Red ±2%', Color(0xFFDC2626), '±2%'),
    ('Gold ±5%', Color(0xFFD97706), '±5%'),
    ('Silver ±10%', Color(0xFF9CA3AF), '±10%'),
  ];

  int _b1 = 4; // Yellow
  int _b2 = 7; // Violet
  int _mul = 1; // Brown (x10)
  int _tol = 2; // Gold ±5%

  String _formatOhms(double ohms) {
    if (ohms >= 1e6) return '${(ohms / 1e6).toStringAsFixed(2)} MΩ';
    if (ohms >= 1e3) return '${(ohms / 1e3).toStringAsFixed(2)} kΩ';
    return '${ohms.toStringAsFixed(0)} Ω';
  }

  @override
  Widget build(BuildContext context) {
    final ohms = ((_b1 * 10) + _b2) * math.pow(10, _mul).toDouble();
    final label = '${_formatOhms(ohms)} ${_tolerances[_tol].$3}';

    return CalculatorScaffold(
      toolId: 'calc_resistor_color',
      toolTitle: 'Resistor Colour Code',
      latestResult: label,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Visual resistor body
          Center(
            child: Container(
              height: 76,
              constraints: const BoxConstraints(maxWidth: 360),
              decoration: BoxDecoration(
                color: const Color(0xFFE5C9A1),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.brown.shade400, width: 1.5),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _bandStripe(_bands[_b1].$2),
                  _bandStripe(_bands[_b2].$2),
                  _bandStripe(_bands[_mul].$2),
                  const SizedBox(width: 18),
                  _bandStripe(_tolerances[_tol].$2),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          ResultHighlightCard(label: 'Resistance Value', value: label),
          const SizedBox(height: 14),
          _dropdown('Band 1 (1st digit)', _b1, (v) => setState(() => _b1 = v)),
          const SizedBox(height: 10),
          _dropdown('Band 2 (2nd digit)', _b2, (v) => setState(() => _b2 = v)),
          const SizedBox(height: 10),
          _dropdown('Band 3 (Multiplier 10ⁿ)', _mul, (v) => setState(() => _mul = v)),
          const SizedBox(height: 10),
          DropdownButtonFormField<int>(
            initialValue: _tol,
            decoration: const InputDecoration(labelText: 'Band 4 (Tolerance)'),
            items: [
              for (var i = 0; i < _tolerances.length; i++)
                DropdownMenuItem(value: i, child: Text(_tolerances[i].$1)),
            ],
            onChanged: (v) => setState(() => _tol = v ?? 2),
          ),
        ],
      ),
    );
  }

  Widget _bandStripe(Color color) => Container(
        width: 22,
        height: 76,
        color: color,
      );

  Widget _dropdown(String label, int val, ValueChanged<int> onChanged) =>
      DropdownButtonFormField<int>(
        initialValue: val,
        decoration: InputDecoration(labelText: label),
        items: [
          for (var i = 0; i < _bands.length; i++)
            DropdownMenuItem(
              value: i,
              child: Row(
                children: [
                  Container(
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      color: _bands[i].$2,
                      border: Border.all(color: Colors.grey),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text('${_bands[i].$1} (${_bands[i].$3})'),
                ],
              ),
            ),
        ],
        onChanged: (v) => onChanged(v ?? 0),
      );
}

class _ElectricalPowerView extends StatefulWidget {
  const _ElectricalPowerView();

  @override
  State<_ElectricalPowerView> createState() => _ElectricalPowerViewState();
}

class _ElectricalPowerViewState extends State<_ElectricalPowerView> {
  final _watts = TextEditingController(text: '1500');
  final _hours = TextEditingController(text: '2');
  final _rate = TextEditingController(text: '8');

  @override
  void dispose() {
    _watts.dispose();
    _hours.dispose();
    _rate.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final w = double.tryParse(_watts.text) ?? 0;
    final h = double.tryParse(_hours.text) ?? 0;
    final rate = double.tryParse(_rate.text) ?? 0;
    final dailyKwh = (w * h) / 1000.0;
    final monthlyCost = dailyKwh * 30 * rate;
    return CalculatorScaffold(
      toolId: 'calc_electrical_power',
      toolTitle: 'Electrical Power',
      latestResult: '${dailyKwh.toStringAsFixed(2)} kWh/day',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CalcNumberField(
              controller: _watts,
              label: 'Appliance Power',
              suffix: 'W',
              onChanged: (_) => setState(() {})),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: CalcNumberField(
                    controller: _hours,
                    label: 'Hours / Day',
                    onChanged: (_) => setState(() {})),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: CalcNumberField(
                    controller: _rate,
                    label: 'Rate / kWh',
                    prefix: '₹ ',
                    onChanged: (_) => setState(() {})),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ResultHighlightCard(
            label: 'Estimated Monthly Cost',
            value: '₹${monthlyCost.toStringAsFixed(2)}',
            rows: [
              ('Daily Energy', '${dailyKwh.toStringAsFixed(2)} kWh'),
              ('Monthly Energy (30d)', '${(dailyKwh * 30).toStringAsFixed(2)} kWh'),
              ('Current @ 230V', '${(w / 230).toStringAsFixed(2)} A'),
            ],
          ),
        ],
      ),
    );
  }
}

class _LedResistorView extends StatefulWidget {
  const _LedResistorView();

  @override
  State<_LedResistorView> createState() => _LedResistorViewState();
}

class _LedResistorViewState extends State<_LedResistorView> {
  final _vs = TextEditingController(text: '9');
  final _vf = TextEditingController(text: '2.0');
  final _ma = TextEditingController(text: '20');

  @override
  void dispose() {
    _vs.dispose();
    _vf.dispose();
    _ma.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final res = CalculatorEngines.ledResistor(
      supplyVoltage: double.tryParse(_vs.text) ?? 0,
      forwardVoltage: double.tryParse(_vf.text) ?? 0,
      currentMa: double.tryParse(_ma.text) ?? 0,
    );
    return CalculatorScaffold(
      toolId: 'calc_led_resistor',
      toolTitle: 'LED Resistor',
      latestResult: '${res.nearestE12} Ω (E12)',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CalcNumberField(
              controller: _vs,
              label: 'Supply Voltage (Vs)',
              suffix: 'V',
              onChanged: (_) => setState(() {})),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: CalcNumberField(
                    controller: _vf,
                    label: 'LED Forward Voltage (Vf)',
                    suffix: 'V',
                    onChanged: (_) => setState(() {})),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: CalcNumberField(
                    controller: _ma,
                    label: 'Target Current',
                    suffix: 'mA',
                    onChanged: (_) => setState(() {})),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ResultHighlightCard(
            label: 'Nearest Standard E12 Resistor',
            value: '${res.nearestE12} Ω',
            rows: [
              ('Exact Resistance', '${res.resistanceOhm.toStringAsFixed(1)} Ω'),
              ('Resistor Power', '${(res.powerWatt * 1000).toStringAsFixed(1)} mW'),
            ],
          ),
        ],
      ),
    );
  }
}
