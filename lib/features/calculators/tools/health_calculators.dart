import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/models/tool_module.dart';
import '../calculator_engines.dart';
import '../widgets/calculator_scaffold.dart';

List<ToolModule> buildHealthCalculators() => [
      SimpleToolModule(
        id: 'calc_bmi',
        title: 'BMI Calculator',
        subtitle: 'Body Mass Index estimate (non-medical)',
        group: 'Health',
        category: ToolCategory.calculators,
        icon: Icons.monitor_weight_outlined,
        keywords: ['bmi', 'weight', 'height', 'health', 'fitness'],
        builder: (_) => const _BmiView(),
      ),
      SimpleToolModule(
        id: 'calc_bmr',
        title: 'BMR Calculator',
        subtitle: 'Daily resting calorie estimate (Mifflin-St Jeor)',
        group: 'Health',
        category: ToolCategory.calculators,
        icon: Icons.local_fire_department_outlined,
        keywords: ['bmr', 'calories', 'metabolism', 'health'],
        builder: (_) => const _BmrView(),
      ),
      SimpleToolModule(
        id: 'calc_water',
        title: 'Water Intake',
        subtitle: 'Daily hydration estimate from weight & activity',
        group: 'Health',
        category: ToolCategory.calculators,
        icon: Icons.water_drop_outlined,
        keywords: ['water', 'hydration', 'liters', 'health'],
        builder: (_) => const _WaterView(),
      ),
    ];

class _BmiView extends StatefulWidget {
  const _BmiView();

  @override
  State<_BmiView> createState() => _BmiViewState();
}

class _BmiViewState extends State<_BmiView> {
  final _w = TextEditingController(text: '70');
  final _h = TextEditingController(text: '175');

  @override
  void dispose() {
    _w.dispose();
    _h.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final res = CalculatorEngines.calculateBmi(
      weightKg: double.tryParse(_w.text) ?? 0,
      heightCm: double.tryParse(_h.text) ?? 0,
    );
    return CalculatorScaffold(
      toolId: 'calc_bmi',
      toolTitle: 'BMI Calculator',
      disclaimer: AppLocalizations.of(context).nonMedicalDisclaimer,
      latestExpression: '${_w.text} kg, ${_h.text} cm',
      latestResult: '${res.bmi.toStringAsFixed(1)} (${res.category})',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CalcNumberField(
              controller: _w,
              label: 'Weight',
              suffix: 'kg',
              onChanged: (_) => setState(() {})),
          const SizedBox(height: 12),
          CalcNumberField(
              controller: _h,
              label: 'Height',
              suffix: 'cm',
              onChanged: (_) => setState(() {})),
          const SizedBox(height: 16),
          ResultHighlightCard(
            label: 'Estimated BMI',
            value: res.bmi.toStringAsFixed(1),
            subtitle: 'Category: ${res.category}',
          ),
        ],
      ),
    );
  }
}

class _BmrView extends StatefulWidget {
  const _BmrView();

  @override
  State<_BmrView> createState() => _BmrViewState();
}

class _BmrViewState extends State<_BmrView> {
  final _w = TextEditingController(text: '70');
  final _h = TextEditingController(text: '175');
  final _age = TextEditingController(text: '28');
  bool _male = true;

  @override
  void dispose() {
    _w.dispose();
    _h.dispose();
    _age.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bmr = CalculatorEngines.calculateBmr(
      weightKg: double.tryParse(_w.text) ?? 0,
      heightCm: double.tryParse(_h.text) ?? 0,
      ageYears: int.tryParse(_age.text) ?? 0,
      isMale: _male,
    );
    return CalculatorScaffold(
      toolId: 'calc_bmr',
      toolTitle: 'BMR Calculator',
      disclaimer: AppLocalizations.of(context).nonMedicalDisclaimer,
      latestResult: '${bmr.toStringAsFixed(0)} kcal/day',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(value: true, label: Text('Male')),
              ButtonSegment(value: false, label: Text('Female')),
            ],
            selected: {_male},
            onSelectionChanged: (s) => setState(() => _male = s.first),
          ),
          const SizedBox(height: 12),
          CalcNumberField(
              controller: _w,
              label: 'Weight',
              suffix: 'kg',
              onChanged: (_) => setState(() {})),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: CalcNumberField(
                    controller: _h,
                    label: 'Height',
                    suffix: 'cm',
                    onChanged: (_) => setState(() {})),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: CalcNumberField(
                    controller: _age,
                    label: 'Age',
                    suffix: 'yrs',
                    onChanged: (_) => setState(() {})),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ResultHighlightCard(
            label: 'Resting BMR',
            value: '${bmr.toStringAsFixed(0)} kcal / day',
            rows: [
              ('Sedentary (×1.2)', '${(bmr * 1.2).toStringAsFixed(0)} kcal'),
              ('Moderate (×1.55)', '${(bmr * 1.55).toStringAsFixed(0)} kcal'),
              ('Very active (×1.725)', '${(bmr * 1.725).toStringAsFixed(0)} kcal'),
            ],
          ),
        ],
      ),
    );
  }
}

class _WaterView extends StatefulWidget {
  const _WaterView();

  @override
  State<_WaterView> createState() => _WaterViewState();
}

class _WaterViewState extends State<_WaterView> {
  final _w = TextEditingController(text: '70');
  final _min = TextEditingController(text: '30');

  @override
  void dispose() {
    _w.dispose();
    _min.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final liters = CalculatorEngines.calculateWaterIntakeLiters(
      weightKg: double.tryParse(_w.text) ?? 0,
      activeMinutes: int.tryParse(_min.text) ?? 0,
    );
    return CalculatorScaffold(
      toolId: 'calc_water',
      toolTitle: 'Water Intake',
      disclaimer: AppLocalizations.of(context).nonMedicalDisclaimer,
      latestResult: '${liters.toStringAsFixed(2)} L/day',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CalcNumberField(
              controller: _w,
              label: 'Weight',
              suffix: 'kg',
              onChanged: (_) => setState(() {})),
          const SizedBox(height: 12),
          CalcNumberField(
              controller: _min,
              label: 'Daily Exercise',
              suffix: 'min',
              onChanged: (_) => setState(() {})),
          const SizedBox(height: 16),
          ResultHighlightCard(
            label: 'Indicative Daily Water',
            value: '${liters.toStringAsFixed(2)} Litres',
            subtitle: '≈ ${(liters * 4).round()} glasses (250 ml each)',
          ),
        ],
      ),
    );
  }
}
