import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/l10n/app_localizations.dart';
import 'core/state/app_providers.dart';
import 'core/theme/app_theme.dart';
import 'features/shell/app_shell.dart';
import 'features/shell/splash_screen.dart';

class AllInOneToolboxApp extends ConsumerWidget {
  const AllInOneToolboxApp({super.key, this.showSplash = true});

  final bool showSplash;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(appSettingsProvider);
    final seed = AppTheme.seedForPreset(settings.themePreset);

    final lightTheme = switch (settings.themePreset) {
      AppThemePreset.highContrastLight => AppTheme.highContrastLight(),
      _ => AppTheme.light(seed: seed),
    };
    final darkTheme = switch (settings.themePreset) {
      AppThemePreset.highContrastDark => AppTheme.highContrastDark(),
      _ => AppTheme.dark(seed: seed),
    };

    return MaterialApp(
      title: 'Bright Kit',
      debugShowCheckedModeBanner: false,
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: settings.themeMode,
      locale: settings.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      home: showSplash ? const SplashScreen() : const AppShell(),
    );
  }
}
