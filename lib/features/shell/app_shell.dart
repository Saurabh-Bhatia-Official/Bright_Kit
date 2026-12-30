import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/models/tool_module.dart';
import '../../core/theme/app_theme.dart';
import 'category_screen.dart';
import 'home_screen.dart';
import 'settings_screen.dart';

/// Adaptive navigation shell:
/// - Bottom NavigationBar on phones (< 720dp)
/// - NavigationRail on tablets (720–1100dp)
/// - Extended NavigationRail sidebar on desktop/web (> 1100dp)
///
/// Desktop keyboard shortcut: `Ctrl+K` or `/` focuses global search.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;
  final FocusNode _searchFocusNode = FocusNode();

  @override
  void dispose() {
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _focusSearch() {
    setState(() => _selectedIndex = 0);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _searchFocusNode.requestFocus();
    });
  }

  void _selectCategory(ToolCategory cat) {
    final idx = switch (cat) {
      ToolCategory.calculators => 1,
      ToolCategory.converters => 2,
      ToolCategory.sensors => 3,
      ToolCategory.deviceTests => 4,
    };
    setState(() => _selectedIndex = idx);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final pages = [
      HomeScreen(
        searchFocusNode: _searchFocusNode,
        onSelectCategory: _selectCategory,
      ),
      const CategoryScreen(category: ToolCategory.calculators),
      const CategoryScreen(category: ToolCategory.converters),
      const CategoryScreen(category: ToolCategory.sensors),
      const CategoryScreen(category: ToolCategory.deviceTests),
      const SettingsScreen(),
    ];

    final navItems = [
      (Icons.home_outlined, Icons.home_rounded, l10n.home),
      (Icons.calculate_outlined, Icons.calculate_rounded, l10n.calculators),
      (Icons.swap_horiz_rounded, Icons.swap_horiz_rounded, l10n.converters),
      (Icons.sensors_outlined, Icons.sensors_rounded, l10n.sensors),
      (Icons.fact_check_outlined, Icons.fact_check_rounded, l10n.deviceTests),
      (Icons.settings_outlined, Icons.settings_rounded, l10n.settings),
    ];

    return Shortcuts(
      shortcuts: const {
        SingleActivator(LogicalKeyboardKey.keyK, control: true): _SearchIntent(),
        SingleActivator(LogicalKeyboardKey.slash): _SearchIntent(),
      },
      child: Actions(
        actions: {
          _SearchIntent: CallbackAction<_SearchIntent>(
            onInvoke: (_) {
              _focusSearch();
              return null;
            },
          ),
        },
        child: LayoutBuilder(
          builder: (ctx, constraints) {
            final width = constraints.maxWidth;
            final isPhone = width < 720;
            final isDesktop = width >= 1100;

            if (isPhone) {
              return Scaffold(
                body: SafeArea(child: pages[_selectedIndex]),
                bottomNavigationBar: NavigationBar(
                  selectedIndex: _selectedIndex,
                  onDestinationSelected: (i) =>
                      setState(() => _selectedIndex = i),
                  labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
                  destinations: [
                    for (final item in navItems)
                      NavigationDestination(
                        icon: Icon(item.$1),
                        selectedIcon: Icon(item.$2),
                        label: item.$3,
                      ),
                  ],
                ),
              );
            }

            return Scaffold(
              body: SafeArea(
                child: Row(
                  children: [
                    NavigationRail(
                      extended: isDesktop,
                      selectedIndex: _selectedIndex,
                      onDestinationSelected: (i) =>
                          setState(() => _selectedIndex = i),
                      labelType: isDesktop
                          ? NavigationRailLabelType.none
                          : NavigationRailLabelType.selected,
                      leading: isDesktop
                          ? Padding(
                              padding: const EdgeInsets.fromLTRB(14, 16, 14, 14),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Image.asset(
                                    'assets/images/bright_kit_icon.png',
                                    width: 54,
                                    height: 54,
                                    fit: BoxFit.contain,
                                  ),
                                  const SizedBox(width: 10),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      if (l10n.locale.languageCode == 'en')
                                        RichText(
                                          text: TextSpan(
                                            style: Theme.of(context)
                                                .textTheme
                                                .titleLarge
                                                ?.copyWith(
                                                  fontWeight: FontWeight.w800,
                                                ),
                                            children: [
                                              TextSpan(
                                                text: 'Bright ',
                                                style: TextStyle(
                                                  color: Theme.of(context)
                                                              .brightness ==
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
                                              .titleLarge
                                              ?.copyWith(
                                                fontWeight: FontWeight.bold,
                                              ),
                                        ),
                                      Text(
                                        l10n.appTagline,
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelSmall,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            )
                          : Padding(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              child: Image.asset(
                                'assets/images/bright_kit_icon.png',
                                width: 48,
                                height: 48,
                                fit: BoxFit.contain,
                              ),
                            ),
                      destinations: [
                        for (final item in navItems)
                          NavigationRailDestination(
                            icon: Icon(item.$1),
                            selectedIcon: Icon(item.$2),
                            label: Text(item.$3),
                          ),
                      ],
                    ),
                    const VerticalDivider(width: 1),
                    Expanded(child: pages[_selectedIndex]),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _SearchIntent extends Intent {
  const _SearchIntent();
}
