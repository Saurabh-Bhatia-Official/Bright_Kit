import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/catalog/tool_catalog.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/models/tool_module.dart';
import '../../core/state/app_providers.dart';
import '../../core/theme/app_theme.dart';
import '../device_tests/full_check_screen.dart';
import '../device_tests/reports_screen.dart';
import 'tool_host_screen.dart';

/// Displays all tools in a single [ToolCategory], grouped cleanly and greying
/// out unsupported tools with a short platform-specific reason.
class CategoryScreen extends ConsumerWidget {
  const CategoryScreen({super.key, required this.category});
  final ToolCategory category;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final hw = ref.watch(hardwareServiceProvider);
    final tools = ToolCatalog.instance.byCategory(category);
    final favIds = ref.watch(favouritesProvider);

    return Column(
      children: [
        Expanded(
          child: FutureBuilder<Map<String, Support>>(
            future: ToolCatalog.instance.checkAllSupport(hw),
            builder: (ctx, snap) {
              final supportMap = snap.data ?? const {};
              final groups = <String, List<ToolModule>>{};
              for (final t in tools) {
                final key = t.group.isEmpty ? 'Tools' : t.group;
                groups.putIfAbsent(key, () => []).add(t);
              }
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.categoryName(category.id),
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ),
                      if (category == ToolCategory.deviceTests) ...[
                        OutlinedButton.icon(
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const SavedReportsScreen(),
                            ),
                          ),
                          icon: const Icon(Icons.history_rounded, size: 18),
                          label: const Text('Reports'),
                        ),
                        const SizedBox(width: 8),
                        FilledButton.icon(
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const FullCheckScreen(),
                            ),
                          ),
                          icon: const Icon(Icons.play_arrow_rounded, size: 18),
                          label: const Text('Full Check'),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 12),
                  for (final entry in groups.entries) ...[
                    Padding(
                      padding: const EdgeInsets.only(top: 8, bottom: 8),
                      child: Text(
                        entry.key,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              color: Theme.of(context).colorScheme.primary,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ),
                    for (final tool in entry.value)
                      _buildTile(
                        context,
                        ref,
                        tool,
                        supportMap[tool.id],
                        favIds.contains(tool.id),
                      ),
                  ],
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildTile(
    BuildContext context,
    WidgetRef ref,
    ToolModule tool,
    Support? support,
    bool isFav,
  ) {
    final scheme = Theme.of(context).colorScheme;
    final unsupported = support?.isUnsupported ?? false;
    final accent = CategoryStyle.accentFor(category.id, scheme);

    return Opacity(
      opacity: unsupported ? 0.58 : 1.0,
      child: Card(
        margin: const EdgeInsets.only(bottom: 8),
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: (unsupported ? Colors.grey : accent)
                .withValues(alpha: 0.14),
            foregroundColor: unsupported ? Colors.grey : accent,
            child: Icon(tool.icon),
          ),
          title: Text(tool.title),
          subtitle: Text(
            unsupported
                ? 'Not supported: ${support?.reason ?? ''}'
                : (support?.isPartial == true
                    ? 'Partial: ${support?.reason ?? tool.subtitle}'
                    : tool.subtitle),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: IconButton(
            tooltip: isFav ? 'Remove favourite' : 'Add favourite',
            icon: Icon(
              isFav ? Icons.star_rounded : Icons.star_border_rounded,
              color: isFav ? Colors.amber.shade700 : null,
            ),
            onPressed: () =>
                ref.read(favouritesProvider.notifier).toggle(tool.id),
          ),
          onTap: () => openToolModule(context, ref, tool),
        ),
      ),
    );
  }
}
