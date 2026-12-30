import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/tool_module.dart';
import '../../../core/state/app_providers.dart';
import '../../../core/utils/expression_parser.dart';
import '../widgets/calculator_scaffold.dart';

List<ToolModule> buildBasicCalculators() => [
      SimpleToolModule(
        id: 'calc_standard',
        title: 'Standard Calculator',
        subtitle: 'Everyday arithmetic with live preview & history',
        group: 'Basic',
        category: ToolCategory.calculators,
        icon: Icons.calculate_rounded,
        keywords: ['basic', 'add', 'subtract', 'multiply', 'divide', 'history'],
        builder: (_) => const _KeypadCalculatorView(
          toolId: 'calc_standard',
          toolTitle: 'Standard Calculator',
          scientific: false,
        ),
      ),
      SimpleToolModule(
        id: 'calc_scientific',
        title: 'Scientific Calculator',
        subtitle: 'Trig, logs, powers, roots, factorial & DEG/RAD',
        group: 'Basic',
        category: ToolCategory.calculators,
        icon: Icons.functions_rounded,
        keywords: ['sin', 'cos', 'tan', 'log', 'ln', 'sqrt', 'power', 'trig'],
        builder: (_) => const _KeypadCalculatorView(
          toolId: 'calc_scientific',
          toolTitle: 'Scientific Calculator',
          scientific: true,
        ),
      ),
      SimpleToolModule(
        id: 'calc_programmer',
        title: 'Programmer Calculator',
        subtitle: 'BIN, OCT, DEC, HEX & bitwise operations',
        group: 'Basic',
        category: ToolCategory.calculators,
        icon: Icons.code_rounded,
        keywords: ['binary', 'hex', 'octal', 'bitwise', 'and', 'or', 'xor', 'shift'],
        builder: (_) => const _ProgrammerCalculatorView(),
      ),
      SimpleToolModule(
        id: 'calc_expression',
        title: 'Expression Evaluator',
        subtitle: 'Type full formulas with parentheses, trig & constants',
        group: 'Basic',
        category: ToolCategory.calculators,
        icon: Icons.keyboard_alt_outlined,
        keywords: ['formula', 'expression', 'parser', 'evaluate', 'pi', 'e'],
        builder: (_) => const _ExpressionEvaluatorView(),
      ),
    ];

class _KeypadCalculatorView extends ConsumerStatefulWidget {
  const _KeypadCalculatorView({
    required this.toolId,
    required this.toolTitle,
    required this.scientific,
  });

  final String toolId;
  final String toolTitle;
  final bool scientific;

  @override
  ConsumerState<_KeypadCalculatorView> createState() =>
      _KeypadCalculatorViewState();
}

class _KeypadCalculatorViewState extends ConsumerState<_KeypadCalculatorView> {
  String _expr = '';
  String _result = '';
  String _error = '';
  bool _degMode = true;

  void _press(String key) {
    setState(() {
      _error = '';
      if (key == 'C') {
        _expr = '';
        _result = '';
        return;
      }
      if (key == '⌫') {
        if (_expr.isNotEmpty) {
          _expr = _expr.substring(0, _expr.length - 1);
          _livePreview();
        }
        return;
      }
      if (key == '=') {
        if (_expr.trim().isEmpty) return;
        try {
          final parser = ExpressionParser(useDegrees: _degMode);
          final val = parser.evaluate(_expr);
          final formatted = ExpressionParser.formatResult(val);
          ref.read(calculationHistoryProvider.notifier).add(
                toolId: widget.toolId,
                toolTitle: widget.toolTitle,
                expression: _expr,
                result: formatted,
              );
          _result = formatted;
          _expr = formatted;
        } catch (e) {
          _error = e.toString().replaceFirst('FormatException: ', '');
        }
        return;
      }
      _expr += key;
      _livePreview();
    });
  }

  void _livePreview() {
    if (_expr.trim().isEmpty) {
      _result = '';
      return;
    }
    final parser = ExpressionParser(useDegrees: _degMode);
    final v = parser.tryEvaluate(_expr);
    if (v != null) {
      _result = ExpressionParser.formatResult(v);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final basicRows = [
      ['C', '(', ')', '⌫'],
      ['7', '8', '9', '÷'],
      ['4', '5', '6', '×'],
      ['1', '2', '3', '−'],
      ['0', '.', '%', '+'],
    ];
    final sciRows = [
      ['sin(', 'cos(', 'tan(', '√(', 'π'],
      ['ln(', 'log(', '^', '!', 'e'],
    ];

    return CalculatorScaffold(
      toolId: widget.toolId,
      toolTitle: widget.toolTitle,
      latestExpression: _expr,
      latestResult: _result,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.scientific)
            Align(
              alignment: Alignment.centerLeft,
              child: SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(value: true, label: Text('DEG')),
                  ButtonSegment(value: false, label: Text('RAD')),
                ],
                selected: {_degMode},
                onSelectionChanged: (s) {
                  setState(() {
                    _degMode = s.first;
                    _livePreview();
                  });
                },
              ),
            ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  SelectableText(
                    _expr.isEmpty ? '0' : _expr,
                    textAlign: TextAlign.right,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                  ),
                  const SizedBox(height: 8),
                  SelectableText(
                    _error.isNotEmpty ? _error : (_result.isEmpty ? ' ' : '= $_result'),
                    textAlign: TextAlign.right,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: _error.isNotEmpty ? scheme.error : scheme.primary,
                          fontWeight: FontWeight.w600,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (widget.scientific)
            for (final row in sciRows) ...[
              Row(
                children: [
                  for (final k in row)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(3),
                        child: FilledButton.tonal(
                          onPressed: () => _press(k),
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          child: Text(k, style: const TextStyle(fontSize: 13)),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          const SizedBox(height: 4),
          for (final row in basicRows)
            Row(
              children: [
                for (final k in row)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: _isOperator(k)
                          ? FilledButton.tonal(
                              onPressed: () => _press(k),
                              style: FilledButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 18),
                              ),
                              child: Text(k, style: const TextStyle(fontSize: 19)),
                            )
                          : OutlinedButton(
                              onPressed: () => _press(k),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 18),
                              ),
                              child: Text(k, style: const TextStyle(fontSize: 19)),
                            ),
                    ),
                  ),
              ],
            ),
          Padding(
            padding: const EdgeInsets.all(4),
            child: FilledButton(
              onPressed: () => _press('='),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 18),
              ),
              child: const Text('=', style: TextStyle(fontSize: 22)),
            ),
          ),
        ],
      ),
    );
  }

  bool _isOperator(String k) =>
      const {'C', '(', ')', '⌫', '÷', '×', '−', '+', '%'}.contains(k);
}

class _ProgrammerCalculatorView extends ConsumerStatefulWidget {
  const _ProgrammerCalculatorView();

  @override
  ConsumerState<_ProgrammerCalculatorView> createState() =>
      _ProgrammerCalculatorViewState();
}

class _ProgrammerCalculatorViewState
    extends ConsumerState<_ProgrammerCalculatorView> {
  final _aCtrl = TextEditingController(text: '42');
  final _bCtrl = TextEditingController(text: '15');
  int _base = 10;
  String _op = 'AND';

  int _parse(String raw) => int.tryParse(raw.trim(), radix: _base) ?? 0;

  @override
  void dispose() {
    _aCtrl.dispose();
    _bCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a = _parse(_aCtrl.text);
    final b = _parse(_bCtrl.text);
    final res = switch (_op) {
      'AND' => a & b,
      'OR' => a | b,
      'XOR' => a ^ b,
      'NOT A' => ~a & 0xFFFFFFFF,
      'SHL' => a << (b.clamp(0, 31)),
      'SHR' => a >> (b.clamp(0, 31)),
      '+' => a + b,
      '-' => a - b,
      _ => a & b,
    };

    return CalculatorScaffold(
      toolId: 'calc_programmer',
      toolTitle: 'Programmer Calculator',
      latestExpression: '$a $_op $b (base $_base)',
      latestResult: '$res (0x${res.toRadixString(16).toUpperCase()})',
      onSaveHistory: () => ref.read(calculationHistoryProvider.notifier).add(
            toolId: 'calc_programmer',
            toolTitle: 'Programmer Calculator',
            expression: '$a $_op $b',
            result: 'DEC $res · HEX ${res.toRadixString(16).toUpperCase()}',
          ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SegmentedButton<int>(
            segments: const [
              ButtonSegment(value: 2, label: Text('BIN')),
              ButtonSegment(value: 8, label: Text('OCT')),
              ButtonSegment(value: 10, label: Text('DEC')),
              ButtonSegment(value: 16, label: Text('HEX')),
            ],
            selected: {_base},
            onSelectionChanged: (s) => setState(() => _base = s.first),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _aCtrl,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(labelText: 'Value A (Base $_base)'),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final op in ['AND', 'OR', 'XOR', 'NOT A', 'SHL', 'SHR', '+', '-'])
                ChoiceChip(
                  label: Text(op),
                  selected: _op == op,
                  onSelected: (_) => setState(() => _op = op),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (_op != 'NOT A')
            TextField(
              controller: _bCtrl,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(labelText: 'Value B (Base $_base)'),
            ),
          const SizedBox(height: 16),
          ResultHighlightCard(
            label: 'DEC Result',
            value: '$res',
            rows: [
              ('HEX', '0x${res.toUnsigned(32).toRadixString(16).toUpperCase()}'),
              ('OCT', '0o${res.toUnsigned(32).toRadixString(8)}'),
              ('BIN', res.toUnsigned(32).toRadixString(2)),
              ('Input A (DEC)', '$a'),
              ('Input B (DEC)', '$b'),
            ],
          ),
        ],
      ),
    );
  }
}

class _ExpressionEvaluatorView extends ConsumerStatefulWidget {
  const _ExpressionEvaluatorView();

  @override
  ConsumerState<_ExpressionEvaluatorView> createState() =>
      _ExpressionEvaluatorViewState();
}

class _ExpressionEvaluatorViewState
    extends ConsumerState<_ExpressionEvaluatorView> {
  final _ctrl = TextEditingController(text: '2 * pi * sqrt(16) + 3^2');
  bool _deg = false;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final parser = ExpressionParser(useDegrees: _deg);
    String result = '';
    String? error;
    if (_ctrl.text.trim().isNotEmpty) {
      try {
        result = ExpressionParser.formatResult(parser.evaluate(_ctrl.text));
      } catch (e) {
        error = e.toString().replaceFirst('FormatException: ', '');
      }
    }

    return CalculatorScaffold(
      toolId: 'calc_expression',
      toolTitle: 'Expression Evaluator',
      latestExpression: _ctrl.text,
      latestResult: result,
      onSaveHistory: result.isEmpty
          ? null
          : () => ref.read(calculationHistoryProvider.notifier).add(
                toolId: 'calc_expression',
                toolTitle: 'Expression Evaluator',
                expression: _ctrl.text,
                result: result,
              ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _ctrl,
            maxLines: 3,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              labelText: 'Expression',
              hintText: 'e.g. sin(30) + log(100) * 2^3',
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(value: false, label: Text('RAD')),
                  ButtonSegment(value: true, label: Text('DEG')),
                ],
                selected: {_deg},
                onSelectionChanged: (s) => setState(() => _deg = s.first),
              ),
              const Spacer(),
              if (result.isNotEmpty)
                FilledButton.tonalIcon(
                  onPressed: () {
                    ref.read(calculationHistoryProvider.notifier).add(
                          toolId: 'calc_expression',
                          toolTitle: 'Expression Evaluator',
                          expression: _ctrl.text,
                          result: result,
                        );
                  },
                  icon: const Icon(Icons.bookmark_add_outlined),
                  label: const Text('Save'),
                ),
            ],
          ),
          const SizedBox(height: 16),
          ResultHighlightCard(
            label: error != null ? 'Syntax / Domain Error' : 'Result',
            value: error ?? (result.isEmpty ? '—' : result),
            subtitle:
                'Supported: + − * / % ^ !, sin, cos, tan, asin, acos, atan, sqrt, cbrt, ln, log, log2, exp, abs, pi, e, tau',
          ),
        ],
      ),
    );
  }
}
