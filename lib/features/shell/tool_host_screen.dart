import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/catalog/tool_catalog.dart';
import '../../core/models/tool_module.dart';
import '../../core/state/app_providers.dart';
import '../../core/utils/permission_helper.dart';

/// Opens any [ToolModule] with:
/// - Privacy-first permission rationale dialog where needed
/// - Recent tool tracking
/// - Zero ads during live measurement or tests (PRD section 13)
Future<void> openToolModule(
  BuildContext context,
  WidgetRef ref,
  ToolModule tool,
) async {
  if (tool.requiresPermission && tool.permissionRationale != null) {
    final accepted = await PermissionHelper.showRationaleDialog(
      context,
      toolTitle: tool.title,
      rationale: tool.permissionRationale!,
      icon: tool.icon,
    );
    if (!accepted || !context.mounted) return;
  }
  await ref.read(recentsProvider.notifier).recordOpen(tool.id);
  if (!context.mounted) return;
  await Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => ToolHostScreen(tool: tool),
    ),
  );
}

class ToolHostScreen extends ConsumerWidget {
  const ToolHostScreen({super.key, required this.tool});
  final ToolModule tool;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isFav = ref.watch(favouritesProvider).contains(tool.id);
    final hw = ref.watch(hardwareServiceProvider);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(tool.title),
            if (tool.group.isNotEmpty)
              Text(
                tool.group,
                style: Theme.of(context).textTheme.labelSmall,
              ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: isFav ? 'Remove from favourites' : 'Add to favourites',
            icon: Icon(
              isFav ? Icons.star_rounded : Icons.star_border_rounded,
              color: isFav ? Colors.amber.shade700 : null,
            ),
            onPressed: () =>
                ref.read(favouritesProvider.notifier).toggle(tool.id),
          ),
        ],
      ),
      body: FutureBuilder<Support>(
        future: ToolCatalog.instance.resolveSupportFor(tool, hw),
        builder: (ctx, snap) {
          final support = snap.data;
          return Column(
            children: [
              if (support != null && support.isPartial)
                Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  color: Theme.of(context)
                      .colorScheme
                      .secondaryContainer
                      .withValues(alpha: 0.7),
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline_rounded, size: 16),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Partial support: ${support.reason ?? ''}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ),
              if (support != null && support.isUnsupported)
                Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  color: Theme.of(context)
                      .colorScheme
                      .errorContainer
                      .withValues(alpha: 0.65),
                  child: Row(
                    children: [
                      const Icon(Icons.block_rounded, size: 16),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Not supported on ${hw.platformName}: ${support.reason ?? ''}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ),
              Expanded(child: tool.build(context)),
            ],
          );
        },
      ),
    );
  }
}
