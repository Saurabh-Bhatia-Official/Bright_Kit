import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/state/app_providers.dart';
import '../../../core/utils/share_helper.dart';

/// Shared wrapper for every calculator providing:
/// - Copy result action
/// - Share result action
/// - Local History bottom sheet
/// - Optional disclaimer banner (e.g. non-medical notice for Health tools)
class CalculatorScaffold extends ConsumerWidget {
  const CalculatorScaffold({
    super.key,
    required this.toolId,
    required this.toolTitle,
    required this.child,
    this.latestExpression = '',
    this.latestResult = '',
    this.disclaimer,
    this.onSaveHistory,
    this.padding = const EdgeInsets.all(16),
  });

  final String toolId;
  final String toolTitle;
  final Widget child;
  final String latestExpression;
  final String latestResult;
  final String? disclaimer;
  final VoidCallback? onSaveHistory;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final hasResult = latestResult.trim().isNotEmpty;

    return Column(
      children: [
        if (disclaimer != null)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: scheme.tertiaryContainer.withValues(alpha: 0.65),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: scheme.tertiary.withValues(alpha: 0.4)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline_rounded,
                    size: 18, color: scheme.onTertiaryContainer),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    disclaimer!,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: scheme.onTertiaryContainer,
                        ),
                  ),
                ),
              ],
            ),
          ),
        // Action toolbar (Copy, Share, Save, History)
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
          child: Row(
            children: [
              const Spacer(),
              TextButton.icon(
                onPressed: hasResult
                    ? () {
                        final text = latestExpression.isNotEmpty
                            ? '$latestExpression = $latestResult'
                            : latestResult;
                        ShareHelper.copyText(context, text);
                      }
                    : null,
                icon: const Icon(Icons.copy_rounded, size: 18),
                label: Text(l10n.copy),
              ),
              TextButton.icon(
                onPressed: hasResult
                    ? () {
                        final text = latestExpression.isNotEmpty
                            ? '$toolTitle\n$latestExpression = $latestResult'
                            : '$toolTitle: $latestResult';
                        ShareHelper.shareText(text, subject: toolTitle);
                      }
                    : null,
                icon: const Icon(Icons.share_rounded, size: 18),
                label: Text(l10n.share),
              ),
              TextButton.icon(
                onPressed: () {
                  onSaveHistory?.call();
                  _showHistorySheet(context, ref);
                },
                icon: const Icon(Icons.history_rounded, size: 18),
                label: Text(l10n.history),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: SingleChildScrollView(
            padding: padding,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: child,
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _showHistorySheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) {
        return Consumer(
          builder: (ctx, ref, _) {
            final entries = ref
                .watch(calculationHistoryProvider)
                .where((e) => e.toolId == toolId)
                .toList();
            return SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        Text(
                          '$toolTitle · History',
                          style: Theme.of(ctx).textTheme.titleMedium,
                        ),
                        const Spacer(),
                        if (entries.isNotEmpty)
                          TextButton(
                            onPressed: () => ref
                                .read(calculationHistoryProvider.notifier)
                                .clear(toolId: toolId),
                            child: const Text('Clear'),
                          ),
                      ],
                    ),
                  ),
                  const Divider(),
                  if (entries.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(32),
                      child: Text('No saved calculations yet.'),
                    )
                  else
                    Flexible(
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: entries.length,
                        separatorBuilder: (_, _) => const Divider(height: 1),
                        itemBuilder: (_, i) {
                          final e = entries[i];
                          return ListTile(
                            title: Text(
                              e.result,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            ),
                            subtitle: Text(e.expression),
                            trailing: IconButton(
                              tooltip: 'Copy',
                              icon: const Icon(Icons.copy_rounded, size: 18),
                              onPressed: () => ShareHelper.copyText(
                                  ctx, '${e.expression} = ${e.result}'),
                            ),
                          );
                        },
                      ),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

/// Highlighted result card used uniformly across calculators.
class ResultHighlightCard extends StatelessWidget {
  const ResultHighlightCard({
    super.key,
    required this.label,
    required this.value,
    this.subtitle,
    this.rows = const [],
  });

  final String label;
  final String value;
  final String? subtitle;
  final List<(String, String)> rows;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      color: scheme.primaryContainer.withValues(alpha: 0.45),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: scheme.onPrimaryContainer,
                  ),
            ),
            const SizedBox(height: 6),
            SelectableText(
              value,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: scheme.onPrimaryContainer,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 4),
              Text(
                subtitle!,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: scheme.onPrimaryContainer.withValues(alpha: 0.85),
                    ),
              ),
            ],
            if (rows.isNotEmpty) ...[
              const SizedBox(height: 12),
              const Divider(height: 1),
              const SizedBox(height: 10),
              for (final row in rows)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(row.$1,
                          style: Theme.of(context).textTheme.bodyMedium),
                      SelectableText(
                        row.$2,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                      ),
                    ],
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Reusable numeric text input field with accessible touch targets.
class CalcNumberField extends StatelessWidget {
  const CalcNumberField({
    super.key,
    required this.controller,
    required this.label,
    this.suffix,
    this.prefix,
    this.onChanged,
    this.hint,
  });

  final TextEditingController controller;
  final String label;
  final String? suffix;
  final String? prefix;
  final String? hint;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(
        decimal: true,
        signed: true,
      ),
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixText: prefix,
        suffixText: suffix,
      ),
    );
  }
}
