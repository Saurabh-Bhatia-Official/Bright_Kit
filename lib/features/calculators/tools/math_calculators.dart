import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/tool_module.dart';
import '../../../core/state/app_providers.dart';
import '../../../core/utils/expression_parser.dart';
import '../calculator_engines.dart';
import '../widgets/calculator_scaffold.dart';

List<ToolModule> buildMathCalculators() => [
      SimpleToolModule(
        id: 'calc_percentage',
        title: 'Percentage Calculator',
        subtitle: '% of value, % change, increase & decrease',
        group: 'Math',
        category: ToolCategory.calculators,
        icon: Icons.percent_rounded,
        keywords: ['percent', 'increase', 'decrease', 'change'],
        builder: (_) => const _PercentageView(),
      ),
      SimpleToolModule(
        id: 'calc_fraction',
        title: 'Fraction Calculator',
        subtitle: 'Add, subtract, multiply, divide & simplify',
        group: 'Math',
        category: ToolCategory.calculators,
        icon: Icons.horizontal_split_rounded,
        keywords: ['fraction', 'numerator', 'denominator', 'simplify'],
        builder: (_) => const _FractionView(),
      ),
      SimpleToolModule(
        id: 'calc_ratio',
        title: 'Ratio Calculator',
        subtitle: 'Simplify ratios & solve proportions',
        group: 'Math',
        category: ToolCategory.calculators,
        icon: Icons.aspect_ratio_rounded,
        keywords: ['ratio', 'proportion', 'aspect', 'scale'],
        builder: (_) => const _RatioView(),
      ),
      SimpleToolModule(
        id: 'calc_average',
        title: 'Average Calculator',
        subtitle: 'Arithmetic, geometric & harmonic mean',
        group: 'Math',
        category: ToolCategory.calculators,
        icon: Icons.linear_scale_rounded,
        keywords: ['mean', 'average', 'sum'],
        builder: (_) => const _StatisticsView(
          toolId: 'calc_average',
          toolTitle: 'Average Calculator',
          compact: true,
        ),
      ),
      SimpleToolModule(
        id: 'calc_equation',
        title: 'Equation Solver',
        subtitle: 'Linear (ax + b = 0) & quadratic (ax² + bx + c = 0)',
        group: 'Math',
        category: ToolCategory.calculators,
        icon: Icons.auto_graph_rounded,
        keywords: ['quadratic', 'linear', 'roots', 'algebra', 'discriminant'],
        builder: (_) => const _EquationSolverView(),
      ),
      SimpleToolModule(
        id: 'calc_matrix',
        title: 'Matrix Calculator',
        subtitle: '2×2 determinant, inverse & multiply',
        group: 'Math',
        category: ToolCategory.calculators,
        icon: Icons.grid_on_rounded,
        keywords: ['matrix', 'determinant', 'inverse', 'linear algebra'],
        builder: (_) => const _MatrixView(),
      ),
      SimpleToolModule(
        id: 'calc_statistics',
        title: 'Statistics Calculator',
        subtitle: 'Mean, median, mode, variance, SD, Q1/Q3 & IQR',
        group: 'Math',
        category: ToolCategory.calculators,
        icon: Icons.bar_chart_rounded,
        keywords: ['stats', 'median', 'mode', 'stddev', 'variance', 'iqr'],
        builder: (_) => const _StatisticsView(
          toolId: 'calc_statistics',
          toolTitle: 'Statistics Calculator',
          compact: false,
        ),
      ),
      SimpleToolModule(
        id: 'calc_graph',
        title: 'Graph Plotter',
        subtitle: 'Plot any f(x) interactively with fl_chart',
        group: 'Math',
        category: ToolCategory.calculators,
        icon: Icons.show_chart_rounded,
        keywords: ['plot', 'graph', 'chart', 'function', 'curve'],
        builder: (_) => const _GraphPlotterView(),
      ),
    ];

class _PercentageView extends ConsumerStatefulWidget {
  const _PercentageView();

  @override
  ConsumerState<_PercentageView> createState() => _PercentageViewState();
}

class _PercentageViewState extends ConsumerState<_PercentageView> {
  final _a = TextEditingController(text: '18');
  final _b = TextEditingController(text: '2500');

  @override
  void dispose() {
    _a.dispose();
    _b.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a = double.tryParse(_a.text) ?? 0;
    final b = double.tryParse(_b.text) ?? 0;
    final xPercentOfY = (a / 100) * b;
    final whatPercent = b == 0 ? 0.0 : (a / b) * 100;
    final pctChange = a == 0 ? 0.0 : ((b - a) / a) * 100;
    final res = ExpressionParser.formatResult(xPercentOfY, maxDecimals: 4);

    return CalculatorScaffold(
      toolId: 'calc_percentage',
      toolTitle: 'Percentage Calculator',
      latestExpression: '$a% of $b',
      latestResult: res,
      onSaveHistory: () => ref.read(calculationHistoryProvider.notifier).add(
            toolId: 'calc_percentage',
            toolTitle: 'Percentage Calculator',
            expression: '$a% of $b',
            result: res,
          ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CalcNumberField(
            controller: _a,
            label: 'Value A / Percentage',
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          CalcNumberField(
            controller: _b,
            label: 'Value B / Base',
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 16),
          ResultHighlightCard(
            label: '$a% of $b',
            value: res,
            rows: [
              ('A is what % of B?', '${whatPercent.toStringAsFixed(2)}%'),
              ('% change from A to B', '${pctChange >= 0 ? '+' : ''}${pctChange.toStringAsFixed(2)}%'),
              ('B increased by A%', (b + xPercentOfY).toStringAsFixed(2)),
              ('B decreased by A%', (b - xPercentOfY).toStringAsFixed(2)),
            ],
          ),
        ],
      ),
    );
  }
}

class _FractionView extends ConsumerStatefulWidget {
  const _FractionView();

  @override
  ConsumerState<_FractionView> createState() => _FractionViewState();
}

class _FractionViewState extends ConsumerState<_FractionView> {
  final _n1 = TextEditingController(text: '3');
  final _d1 = TextEditingController(text: '4');
  final _n2 = TextEditingController(text: '2');
  final _d2 = TextEditingController(text: '5');
  String _op = '+';

  @override
  void dispose() {
    _n1.dispose();
    _d1.dispose();
    _n2.dispose();
    _d2.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final n1 = int.tryParse(_n1.text) ?? 0;
    final d1 = int.tryParse(_d1.text) ?? 1;
    final n2 = int.tryParse(_n2.text) ?? 0;
    final d2 = int.tryParse(_d2.text) ?? 1;
    final r = CalculatorEngines.fractionOp(n1, d1, n2, d2, _op);
    final result = r.den == 0 ? 'Undefined' : '${r.num} / ${r.den}';
    final decimal = r.den == 0 ? '—' : (r.num / r.den).toStringAsFixed(6);

    return CalculatorScaffold(
      toolId: 'calc_fraction',
      toolTitle: 'Fraction Calculator',
      latestExpression: '$n1/$d1 $_op $n2/$d2',
      latestResult: result,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    CalcNumberField(
                        controller: _n1,
                        label: 'Num 1',
                        onChanged: (_) => setState(() {})),
                    const SizedBox(height: 8),
                    CalcNumberField(
                        controller: _d1,
                        label: 'Den 1',
                        onChanged: (_) => setState(() {})),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: DropdownButton<String>(
                  value: _op,
                  items: const ['+', '-', '*', '/']
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: (v) => setState(() => _op = v ?? '+'),
                ),
              ),
              Expanded(
                child: Column(
                  children: [
                    CalcNumberField(
                        controller: _n2,
                        label: 'Num 2',
                        onChanged: (_) => setState(() {})),
                    const SizedBox(height: 8),
                    CalcNumberField(
                        controller: _d2,
                        label: 'Den 2',
                        onChanged: (_) => setState(() {})),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ResultHighlightCard(
            label: 'Simplified Fraction',
            value: result,
            subtitle: 'Decimal: $decimal',
          ),
        ],
      ),
    );
  }
}

class _RatioView extends StatefulWidget {
  const _RatioView();

  @override
  State<_RatioView> createState() => _RatioViewState();
}

class _RatioViewState extends State<_RatioView> {
  final _a = TextEditingController(text: '1920');
  final _b = TextEditingController(text: '1080');
  final _c = TextEditingController(text: '1280');

  @override
  void dispose() {
    _a.dispose();
    _b.dispose();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a = int.tryParse(_a.text) ?? 0;
    final b = int.tryParse(_b.text) ?? 0;
    final c = double.tryParse(_c.text) ?? 0;
    final s = CalculatorEngines.simplifyFraction(a, b);
    final scaledD = a == 0 ? 0.0 : (b * c) / a;

    return CalculatorScaffold(
      toolId: 'calc_ratio',
      toolTitle: 'Ratio Calculator',
      latestExpression: '$a : $b',
      latestResult: '${s.num} : ${s.den}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: CalcNumberField(
                    controller: _a,
                    label: 'A',
                    onChanged: (_) => setState(() {})),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 10),
                child: Text(':', style: TextStyle(fontSize: 22)),
              ),
              Expanded(
                child: CalcNumberField(
                    controller: _b,
                    label: 'B',
                    onChanged: (_) => setState(() {})),
              ),
            ],
          ),
          const SizedBox(height: 12),
          CalcNumberField(
            controller: _c,
            label: 'Scale A to C (find D in A:B = C:D)',
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 16),
          ResultHighlightCard(
            label: 'Simplified Ratio',
            value: b == 0 ? 'Invalid' : '${s.num} : ${s.den}',
            rows: [
              ('Unit ratio (1 : x)', a == 0 ? '—' : '1 : ${(b / a).toStringAsFixed(4)}'),
              ('Proportion D', ExpressionParser.formatResult(scaledD, maxDecimals: 4)),
            ],
          ),
        ],
      ),
    );
  }
}

class _EquationSolverView extends ConsumerStatefulWidget {
  const _EquationSolverView();

  @override
  ConsumerState<_EquationSolverView> createState() =>
      _EquationSolverViewState();
}

class _EquationSolverViewState extends ConsumerState<_EquationSolverView> {
  final _a = TextEditingController(text: '1');
  final _b = TextEditingController(text: '-5');
  final _c = TextEditingController(text: '6');

  @override
  void dispose() {
    _a.dispose();
    _b.dispose();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a = double.tryParse(_a.text) ?? 0;
    final b = double.tryParse(_b.text) ?? 0;
    final c = double.tryParse(_c.text) ?? 0;
    final res = CalculatorEngines.solveQuadratic(a, b, c);
    return CalculatorScaffold(
      toolId: 'calc_equation',
      toolTitle: 'Equation Solver',
      latestExpression: '${a}x² + ${b}x + $c = 0',
      latestResult: res.summary.replaceAll('\n', ', '),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Solve ax² + bx + c = 0 (set a = 0 for linear)',
              style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: CalcNumberField(
                    controller: _a,
                    label: 'a',
                    onChanged: (_) => setState(() {})),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: CalcNumberField(
                    controller: _b,
                    label: 'b',
                    onChanged: (_) => setState(() {})),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: CalcNumberField(
                    controller: _c,
                    label: 'c',
                    onChanged: (_) => setState(() {})),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ResultHighlightCard(
            label: 'Solution',
            value: res.summary,
            subtitle: 'Discriminant (b² − 4ac) = ${ExpressionParser.formatResult(res.discriminant, maxDecimals: 4)}',
          ),
        ],
      ),
    );
  }
}

class _MatrixView extends StatefulWidget {
  const _MatrixView();

  @override
  State<_MatrixView> createState() => _MatrixViewState();
}

class _MatrixViewState extends State<_MatrixView> {
  final _a = List.generate(4, (i) => TextEditingController(text: ['4', '7', '2', '6'][i]));
  final _b = List.generate(4, (i) => TextEditingController(text: ['1', '0', '0', '1'][i]));

  @override
  void dispose() {
    for (final c in [..._a, ..._b]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a = _a.map((c) => double.tryParse(c.text) ?? 0).toList();
    final b = _b.map((c) => double.tryParse(c.text) ?? 0).toList();
    final det = CalculatorEngines.det2x2(a);
    final inv = CalculatorEngines.inv2x2(a);
    final prod = CalculatorEngines.mul2x2(a, b);

    String fmtMat(List<double> m) =>
        '[ ${ExpressionParser.formatResult(m[0], maxDecimals: 3)}, ${ExpressionParser.formatResult(m[1], maxDecimals: 3)} ]\n'
        '[ ${ExpressionParser.formatResult(m[2], maxDecimals: 3)}, ${ExpressionParser.formatResult(m[3], maxDecimals: 3)} ]';

    return CalculatorScaffold(
      toolId: 'calc_matrix',
      toolTitle: 'Matrix Calculator',
      latestExpression: 'det(A)',
      latestResult: ExpressionParser.formatResult(det, maxDecimals: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Matrix A (2×2)', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          _grid2x2(_a),
          const SizedBox(height: 14),
          Text('Matrix B (2×2)', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          _grid2x2(_b),
          const SizedBox(height: 16),
          ResultHighlightCard(
            label: 'Determinant det(A)',
            value: ExpressionParser.formatResult(det, maxDecimals: 4),
            rows: [
              ('Inverse A⁻¹', inv == null ? 'Singular (det = 0)' : fmtMat(inv)),
              ('Product A × B', fmtMat(prod)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _grid2x2(List<TextEditingController> ctrls) => Column(
        children: [
          Row(
            children: [
              Expanded(
                child: CalcNumberField(
                    controller: ctrls[0],
                    label: 'r1c1',
                    onChanged: (_) => setState(() {})),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: CalcNumberField(
                    controller: ctrls[1],
                    label: 'r1c2',
                    onChanged: (_) => setState(() {})),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: CalcNumberField(
                    controller: ctrls[2],
                    label: 'r2c1',
                    onChanged: (_) => setState(() {})),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: CalcNumberField(
                    controller: ctrls[3],
                    label: 'r2c2',
                    onChanged: (_) => setState(() {})),
              ),
            ],
          ),
        ],
      );
}

class _StatisticsView extends StatefulWidget {
  const _StatisticsView({
    required this.toolId,
    required this.toolTitle,
    required this.compact,
  });

  final String toolId;
  final String toolTitle;
  final bool compact;

  @override
  State<_StatisticsView> createState() => _StatisticsViewState();
}

class _StatisticsViewState extends State<_StatisticsView> {
  final _ctrl = TextEditingController(text: '12, 15, 18, 22, 22, 25, 30, 34');

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final values = _ctrl.text
        .split(RegExp(r'[\s,;]+'))
        .map(double.tryParse)
        .whereType<double>()
        .toList();
    final s = CalculatorEngines.computeStats(values);

    return CalculatorScaffold(
      toolId: widget.toolId,
      toolTitle: widget.toolTitle,
      latestExpression: '${s.count} values',
      latestResult: 'Mean = ${s.mean.toStringAsFixed(4)}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _ctrl,
            maxLines: 3,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              labelText: 'Numbers (comma, space or newline separated)',
            ),
          ),
          const SizedBox(height: 16),
          ResultHighlightCard(
            label: 'Mean (Average)',
            value: s.count == 0 ? '—' : s.mean.toStringAsFixed(4),
            rows: [
              ('Count', '${s.count}'),
              ('Sum', s.sum.toStringAsFixed(4)),
              ('Median', s.median.toStringAsFixed(4)),
              (
                'Mode',
                s.modes.isEmpty
                    ? 'None'
                    : s.modes.map((e) => e.toString()).join(', ')
              ),
              ('Min / Max', '${s.min} / ${s.max}'),
              if (!widget.compact) ...[
                ('Range', s.range.toStringAsFixed(4)),
                ('Variance (pop)', s.variancePop.toStringAsFixed(4)),
                ('Std Dev (pop)', s.stdDevPop.toStringAsFixed(4)),
                ('Std Dev (sample)', s.stdDevSample.toStringAsFixed(4)),
                ('Q1 / Q3 / IQR',
                    '${s.q1.toStringAsFixed(2)} / ${s.q3.toStringAsFixed(2)} / ${s.iqr.toStringAsFixed(2)}'),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _GraphPlotterView extends StatefulWidget {
  const _GraphPlotterView();

  @override
  State<_GraphPlotterView> createState() => _GraphPlotterViewState();
}

class _GraphPlotterViewState extends State<_GraphPlotterView> {
  final _fnCtrl = TextEditingController(text: 'sin(x) * x / 2');
  double _range = 10;

  @override
  void dispose() {
    _fnCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final spots = <FlSpot>[];
    final expr = _fnCtrl.text.trim();
    if (expr.isNotEmpty) {
      final steps = 160;
      for (var i = 0; i <= steps; i++) {
        final x = -_range + (2 * _range * i) / steps;
        final parser = ExpressionParser(variables: {'x': x});
        final y = parser.tryEvaluate(expr);
        if (y != null && y.abs() < 1e4) {
          spots.add(FlSpot(x, y));
        }
      }
    }

    return CalculatorScaffold(
      toolId: 'calc_graph',
      toolTitle: 'Graph Plotter',
      latestExpression: 'f(x) = $expr',
      latestResult: '${spots.length} plotted points',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _fnCtrl,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              labelText: 'f(x)',
              hintText: 'e.g. x^2 - 4, sin(x), cos(x) + 0.5*x',
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text('Domain: ±${_range.toInt()}'),
              Expanded(
                child: Slider(
                  value: _range,
                  min: 2,
                  max: 30,
                  divisions: 28,
                  onChanged: (v) => setState(() => _range = v),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                height: 300,
                child: spots.length < 2
                    ? const Center(
                        child: Text('Enter a valid function of x to plot.'),
                      )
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
                          ),
                          lineBarsData: [
                            LineChartBarData(
                              spots: spots,
                              isCurved: true,
                              color: scheme.primary,
                              barWidth: 2.5,
                              dotData: const FlDotData(show: false),
                            ),
                          ],
                        ),
                      ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final preset in [
                'x^2 - 4',
                'sin(x)',
                'sin(x) * x / 2',
                'cos(x) + 0.2*x',
                'sqrt(abs(x))',
              ])
                ActionChip(
                  label: Text(preset),
                  onPressed: () {
                    _fnCtrl.text = preset;
                    setState(() {});
                  },
                ),
            ],
          ),
        ],
      ),
    );
  }
}
