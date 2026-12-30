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

/// Home screen featuring global instant search, favourites, recent tools,
/// category overview grid, and quick Full Check CTA.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({
    super.key,
    required this.searchFocusNode,
    required this.onSelectCategory,
  });

  final FocusNode searchFocusNode;
  final ValueChanged<ToolCategory> onSelectCategory;

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final catalog = ToolCatalog.instance;
    final favIds = ref.watch(favouritesProvider);
    final recentIds = ref.watch(recentsProvider);
    final searchResults = _query.trim().isEmpty ? null : catalog.search(_query);

    final favTools = favIds.map(catalog.byId).whereType<ToolModule>().toList();
    final recentTools =
        recentIds.map(catalog.byId).whereType<ToolModule>().toList();

    return Column(
      children: [
        Expanded(
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Brand header with large transparent Bright Kit icon, wordmark & tagline
                      Row(
                        children: [
                          Image.asset(
                            'assets/images/bright_kit_icon.png',
                            width: 72,
                            height: 72,
                            fit: BoxFit.contain,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (l10n.locale.languageCode == 'en')
                                  RichText(
                                    text: TextSpan(
                                      style: Theme.of(context)
                                          .textTheme
                                          .headlineMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.w800,
                                            letterSpacing: -0.5,
                                          ),
                                      children: [
                                        TextSpan(
                                          text: 'Bright ',
                                          style: TextStyle(
                                            color: Theme.of(context).brightness ==
                                                    Brightness.dark
                                                ? Colors.white
                                                : AppTheme.brandNavy,
                                          ),
                                        ),
                                        const TextSpan(
                                          text: 'Kit',
                                          style: TextStyle(
                                            color: AppTheme.brandGold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  )
                                else
                                  Text(
                                    l10n.appTitle,
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineMedium
                                        ?.copyWith(fontWeight: FontWeight.bold),
                                  ),
                                const SizedBox(height: 2),
                                Text(
                                  '${l10n.appTagline} · ${catalog.all.length} tools',
                                  style: Theme.of(context).textTheme.bodyMedium,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: l10n.savedReports,
                            icon: const Icon(Icons.assignment_outlined),
                            onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const SavedReportsScreen(),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      // Global search bar
                      SearchBar(
                        focusNode: widget.searchFocusNode,
                        controller: _searchCtrl,
                        hintText: l10n.searchHint,
                        leading: const Icon(Icons.search_rounded),
                        trailing: [
                          if (_query.isNotEmpty)
                            IconButton(
                              tooltip: 'Clear search',
                              icon: const Icon(Icons.close_rounded),
                              onPressed: () {
                                _searchCtrl.clear();
                                setState(() => _query = '');
                              },
                            ),
                        ],
                        onChanged: (v) => setState(() => _query = v),
                        elevation: const WidgetStatePropertyAll(0),
                        backgroundColor: WidgetStatePropertyAll(
                          scheme.surfaceContainerHigh,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (searchResults != null) ...[
                if (searchResults.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(child: Text(l10n.noResults)),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.all(16),
                    sliver: SliverList.separated(
                      itemCount: searchResults.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (ctx, i) {
                        final tool = searchResults[i];
                        return _ToolListTile(tool: tool);
                      },
                    ),
                  ),
              ] else ...[
                // Quick Full Check Banner
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                    child: Card(
                      color: scheme.primaryContainer,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const FullCheckScreen(),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 24,
                                backgroundColor: scheme.primary,
                                foregroundColor: scheme.onPrimary,
                                child: const Icon(Icons.fact_check_rounded),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      l10n.fullCheck,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                            color: scheme.onPrimaryContainer,
                                          ),
                                    ),
                                    Text(
                                      l10n.fullCheckSubtitle,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            color: scheme.onPrimaryContainer,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(Icons.arrow_forward_rounded,
                                  color: scheme.onPrimaryContainer),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                // Favourites
                if (favTools.isNotEmpty) ...[
                  SliverToBoxAdapter(
                    child: _SectionHeader(title: l10n.favourites),
                  ),
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: 112,
                      child: ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        scrollDirection: Axis.horizontal,
                        itemCount: favTools.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 10),
                        itemBuilder: (ctx, i) => _QuickToolChipCard(tool: favTools[i]),
                      ),
                    ),
                  ),
                ],
                // Recent tools
                if (recentTools.isNotEmpty) ...[
                  SliverToBoxAdapter(
                    child: _SectionHeader(title: l10n.recentTools),
                  ),
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: 52,
                      child: ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        scrollDirection: Axis.horizontal,
                        itemCount: recentTools.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 8),
                        itemBuilder: (ctx, i) {
                          final t = recentTools[i];
                          return ActionChip(
                            avatar: Icon(t.icon, size: 18),
                            label: Text(t.title),
                            onPressed: () => openToolModule(context, ref, t),
                          );
                        },
                      ),
                    ),
                  ),
                ],
                // Category Grid
                SliverToBoxAdapter(
                  child: _SectionHeader(title: l10n.categories),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                  sliver: SliverGrid(
                    gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 260,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 1.22,
                    ),
                    delegate: SliverChildListDelegate([
                      for (final cat in ToolCategory.values)
                        _CategoryCard(
                          category: cat,
                          count: catalog.byCategory(cat).length,
                          onTap: () => widget.onSelectCategory(cat),
                        ),
                    ]),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title,
        style: Theme.of(context)
            .textTheme
            .titleMedium
            ?.copyWith(fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _QuickToolChipCard extends ConsumerWidget {
  const _QuickToolChipCard({required this.tool});
  final ToolModule tool;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final accent = CategoryStyle.accentFor(tool.category.id, scheme);
    return SizedBox(
      width: 148,
      child: Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => openToolModule(context, ref, tool),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(tool.icon, color: accent),
                Text(
                  tool.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context)
                      .textTheme
                      .labelLarge
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.category,
    required this.count,
    required this.onTap,
  });

  final ToolCategory category;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final accent = CategoryStyle.accentFor(category.id, scheme);
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: accent.withValues(alpha: 0.14),
                foregroundColor: accent,
                child: Icon(CategoryStyle.iconFor(category.id), size: 22),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.categoryName(category.id),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    '$count tools',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ToolListTile extends ConsumerWidget {
  const _ToolListTile({required this.tool});
  final ToolModule tool;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isFav = ref.watch(favouritesProvider).contains(tool.id);
    final accent =
        CategoryStyle.accentFor(tool.category.id, Theme.of(context).colorScheme);
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: accent.withValues(alpha: 0.14),
          foregroundColor: accent,
          child: Icon(tool.icon),
        ),
        title: Text(tool.title),
        subtitle: Text(
          tool.subtitle.isNotEmpty ? tool.subtitle : tool.group,
          maxLines: 1,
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
    );
  }
}
