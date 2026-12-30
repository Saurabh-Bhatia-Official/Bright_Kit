import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/converter_models.dart';
import '../../../core/state/app_providers.dart';
import '../../../core/utils/expression_parser.dart';
import '../../../core/utils/share_helper.dart';

/// Instant bidirectional unit converter with:
/// - Instant two-way editing (edit either side)
/// - Swap button
/// - Pin favourite pair
/// - Create/delete custom units persisted locally
/// - Quick conversion table for all units in the group
class ConverterView extends ConsumerStatefulWidget {
  const ConverterView({super.key, required this.group});

  final UnitGroup group;

  @override
  ConsumerState<ConverterView> createState() => _ConverterViewState();
}

class _ConverterViewState extends ConsumerState<ConverterView> {
  final _fromCtrl = TextEditingController(text: '1');
  final _toCtrl = TextEditingController();
  late String _fromId;
  late String _toId;
  bool _updating = false;

  @override
  void initState() {
    super.initState();
    _fromId = widget.group.defaultFromId ?? widget.group.units.first.id;
    _toId = widget.group.defaultToId ??
        (widget.group.units.length > 1
            ? widget.group.units[1].id
            : widget.group.units.first.id);
    _recomputeFromLeft();
  }

  @override
  void dispose() {
    _fromCtrl.dispose();
    _toCtrl.dispose();
    super.dispose();
  }

  List<UnitDefinition> _allUnits(List<CustomUnit> custom) {
    final extras = custom
        .where((u) => u.groupId == widget.group.id)
        .map((u) => u.toDefinition());
    return [...widget.group.units, ...extras];
  }

  UnitDefinition _findUnit(List<UnitDefinition> units, String id) =>
      units.firstWhere((u) => u.id == id, orElse: () => units.first);

  void _recomputeFromLeft([List<CustomUnit> custom = const []]) {
    if (_updating) return;
    final units = _allUnits(custom);
    final v = double.tryParse(_fromCtrl.text.trim());
    _updating = true;
    if (v == null) {
      _toCtrl.text = '';
    } else {
      final out = widget.group
          .convert(v, _findUnit(units, _fromId), _findUnit(units, _toId));
      _toCtrl.text = ExpressionParser.formatResult(out, maxDecimals: 8);
    }
    _updating = false;
  }

  void _recomputeFromRight(List<CustomUnit> custom) {
    if (_updating) return;
    final units = _allUnits(custom);
    final v = double.tryParse(_toCtrl.text.trim());
    _updating = true;
    if (v == null) {
      _fromCtrl.text = '';
    } else {
      final out = widget.group
          .convert(v, _findUnit(units, _toId), _findUnit(units, _fromId));
      _fromCtrl.text = ExpressionParser.formatResult(out, maxDecimals: 8);
    }
    _updating = false;
  }

  @override
  Widget build(BuildContext context) {
    final customUnits = ref.watch(customUnitsProvider);
    final favPairs = ref.watch(favoriteUnitPairsProvider);
    final units = _allUnits(customUnits);
    final fromUnit = _findUnit(units, _fromId);
    final toUnit = _findUnit(units, _toId);
    final pair = FavoriteUnitPair(
      groupId: widget.group.id,
      fromId: fromUnit.id,
      toId: toUnit.id,
    );
    final isFav = favPairs.any((p) => p.key == pair.key);
    final inputVal = double.tryParse(_fromCtrl.text.trim()) ?? 0;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Text(
                    'Instant Bidirectional',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  const Spacer(),
                  IconButton(
                    tooltip: isFav ? 'Unpin favourite pair' : 'Pin favourite pair',
                    icon: Icon(
                      isFav ? Icons.push_pin_rounded : Icons.push_pin_outlined,
                    ),
                    onPressed: () =>
                        ref.read(favoriteUnitPairsProvider.notifier).toggle(pair),
                  ),
                  IconButton(
                    tooltip: 'Add custom unit',
                    icon: const Icon(Icons.add_circle_outline_rounded),
                    onPressed: () => _showAddCustomUnitDialog(units.first),
                  ),
                  IconButton(
                    tooltip: 'Copy conversion',
                    icon: const Icon(Icons.copy_rounded),
                    onPressed: () => ShareHelper.copyText(
                      context,
                      '${_fromCtrl.text} ${fromUnit.symbol} = ${_toCtrl.text} ${toUnit.symbol}',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _unitRow(
                        units: units,
                        selectedId: fromUnit.id,
                        controller: _fromCtrl,
                        label: 'From',
                        onUnitChanged: (id) {
                          setState(() {
                            _fromId = id;
                            _recomputeFromLeft(customUnits);
                          });
                        },
                        onTextChanged: (_) {
                          setState(() => _recomputeFromLeft(customUnits));
                        },
                      ),
                      const SizedBox(height: 8),
                      IconButton.filledTonal(
                        tooltip: 'Swap units',
                        onPressed: () {
                          setState(() {
                            final tmp = _fromId;
                            _fromId = _toId;
                            _toId = tmp;
                            _recomputeFromLeft(customUnits);
                          });
                        },
                        icon: const Icon(Icons.swap_vert_rounded),
                      ),
                      const SizedBox(height: 8),
                      _unitRow(
                        units: units,
                        selectedId: toUnit.id,
                        controller: _toCtrl,
                        label: 'To',
                        onUnitChanged: (id) {
                          setState(() {
                            _toId = id;
                            _recomputeFromLeft(customUnits);
                          });
                        },
                        onTextChanged: (_) {
                          setState(() => _recomputeFromRight(customUnits));
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'All ${widget.group.title} Units',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: [
                    for (var i = 0; i < units.length; i++) ...[
                      if (i > 0) const Divider(height: 1),
                      ListTile(
                        dense: true,
                        title: Text(
                          '${units[i].label}${units[i].isCustom ? ' (Custom)' : ''}',
                        ),
                        subtitle: Text(units[i].symbol),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SelectableText(
                              ExpressionParser.formatResult(
                                widget.group.convert(inputVal, fromUnit, units[i]),
                                maxDecimals: 6,
                              ),
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            ),
                            if (units[i].isCustom)
                              IconButton(
                                tooltip: 'Remove custom unit',
                                icon: const Icon(Icons.delete_outline, size: 18),
                                onPressed: () => ref
                                    .read(customUnitsProvider.notifier)
                                    .remove(units[i].id),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _unitRow({
    required List<UnitDefinition> units,
    required String selectedId,
    required TextEditingController controller,
    required String label,
    required ValueChanged<String> onUnitChanged,
    required ValueChanged<String> onTextChanged,
  }) {
    return Row(
      children: [
        Expanded(
          flex: 3,
          child: TextField(
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(
              decimal: true,
              signed: true,
            ),
            onChanged: onTextChanged,
            decoration: InputDecoration(labelText: label),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          flex: 3,
          child: DropdownButtonFormField<String>(
            initialValue: selectedId,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Unit'),
            items: units
                .map(
                  (u) => DropdownMenuItem(
                    value: u.id,
                    child: Text(
                      '${u.label} (${u.symbol})',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                )
                .toList(),
            onChanged: (v) {
              if (v != null) onUnitChanged(v);
            },
          ),
        ),
      ],
    );
  }

  Future<void> _showAddCustomUnitDialog(UnitDefinition refUnit) async {
    final nameCtrl = TextEditingController();
    final symCtrl = TextEditingController();
    final factorCtrl = TextEditingController(text: '1');
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Add Custom ${widget.group.title} Unit'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Unit name'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: symCtrl,
              decoration: const InputDecoration(labelText: 'Symbol'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: factorCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: 'Factor to base unit (1 unit = X × base)',
                helperText: 'Base reference: ${refUnit.label} (${refUnit.toBaseFactor})',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Add'),
          ),
        ],
      ),
    );
    if (saved == true && nameCtrl.text.trim().isNotEmpty) {
      final factor = double.tryParse(factorCtrl.text.trim()) ?? 1.0;
      await ref.read(customUnitsProvider.notifier).add(
            CustomUnit(
              id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
              groupId: widget.group.id,
              label: nameCtrl.text.trim(),
              symbol: symCtrl.text.trim().isEmpty
                  ? nameCtrl.text.trim()
                  : symCtrl.text.trim(),
              toBaseFactor: factor == 0 ? 1.0 : factor,
            ),
          );
    }
    nameCtrl.dispose();
    symCtrl.dispose();
    factorCtrl.dispose();
  }
}
