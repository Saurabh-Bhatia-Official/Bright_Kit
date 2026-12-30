import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/state/app_providers.dart';
import '../../core/theme/app_theme.dart';

/// App settings: Theme (Light/Dark/High-Contrast/Pro), Language (en/hi/mr),
/// sensor sampling rate, simulation mode, privacy & opt-in analytics, and
/// Toolbox Pro options (branded PDF reports, ad removal, extra themes).
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(appSettingsProvider);
    final notifier = ref.read(appSettingsProvider.notifier);
    final useMock = ref.watch(useMockHardwareProvider);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          l10n.settings,
          style: Theme.of(context)
              .textTheme
              .headlineSmall
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            child: Theme.of(context).brightness == Brightness.light
                ? Column(
                    children: [
                      Image.asset(
                        'assets/images/bright_kit_logo.png',
                        height: 170,
                        fit: BoxFit.contain,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Version 1.0.0 · ${l10n.offlineReady}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  )
                : Column(
                    children: [
                      Image.asset(
                        'assets/images/bright_kit_icon.png',
                        height: 112,
                        fit: BoxFit.contain,
                      ),
                      const SizedBox(height: 8),
                      RichText(
                        text: TextSpan(
                          style: Theme.of(context)
                              .textTheme
                              .headlineMedium
                              ?.copyWith(fontWeight: FontWeight.w800),
                          children: const [
                            TextSpan(
                              text: 'Bright ',
                              style: TextStyle(color: Colors.white),
                            ),
                            TextSpan(
                              text: 'Kit',
                              style: TextStyle(color: AppTheme.brandGold),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.appTagline,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontStyle: FontStyle.italic,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Version 1.0.0 · ${l10n.offlineReady}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.palette_outlined),
                title: Text(l10n.theme),
                trailing: DropdownButton<AppThemePreset>(
                  value: settings.themePreset,
                  underline: const SizedBox.shrink(),
                  items: AppThemePreset.values
                      .map(
                        (p) => DropdownMenuItem(
                          value: p,
                          child: Text(
                            p.isPro && !settings.isPro
                                ? '${p.label} (Pro)'
                                : p.label,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (p) {
                    if (p == null) return;
                    if (p.isPro && !settings.isPro) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Enable Bright Kit Pro below to unlock extra themes.'),
                        ),
                      );
                      return;
                    }
                    notifier.setThemePreset(p);
                  },
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.translate_rounded),
                title: Text(l10n.language),
                trailing: DropdownButton<String>(
                  value: settings.localeCode,
                  underline: const SizedBox.shrink(),
                  items: const [
                    DropdownMenuItem(value: 'en', child: Text('English')),
                    DropdownMenuItem(value: 'hi', child: Text('हिन्दी (Hindi)')),
                    DropdownMenuItem(value: 'mr', child: Text('मराठी (Marathi)')),
                  ],
                  onChanged: (code) {
                    if (code != null) notifier.setLocale(code);
                  },
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.speed_rounded),
                title: const Text('Default Sensor Sampling Rate'),
                trailing: DropdownButton<int>(
                  value: settings.samplingMs,
                  underline: const SizedBox.shrink(),
                  items: const [
                    DropdownMenuItem(value: 20, child: Text('50 Hz')),
                    DropdownMenuItem(value: 50, child: Text('20 Hz')),
                    DropdownMenuItem(value: 100, child: Text('10 Hz')),
                    DropdownMenuItem(value: 250, child: Text('4 Hz')),
                  ],
                  onChanged: (ms) {
                    if (ms != null) notifier.setSamplingMs(ms);
                  },
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Column(
            children: [
              SwitchListTile.adaptive(
                secondary: const Icon(Icons.science_outlined),
                title: const Text('Simulate Hardware Sensors'),
                subtitle: const Text(
                  'Use synthetic sensor streams on desktop, web, or emulators',
                ),
                value: useMock,
                onChanged: (v) =>
                    ref.read(useMockHardwareProvider.notifier).setMock(v),
              ),
              const Divider(height: 1),
              SwitchListTile.adaptive(
                secondary: const Icon(Icons.privacy_tip_outlined),
                title: const Text('Opt-in Anonymous Analytics'),
                subtitle: const Text(
                  'Off by default. Never contains sensor readings, locations or calculations.',
                ),
                value: settings.analyticsOptIn,
                onChanged: notifier.setAnalyticsOptIn,
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  secondary: const Icon(Icons.workspace_premium_outlined),
                  title: Text(l10n.proTitle),
                  subtitle: const Text(
                    'One-time unlock demo: extra themes, unlimited logging & branded PDF reports',
                  ),
                  value: settings.isPro,
                  onChanged: notifier.setPro,
                ),
                if (settings.isPro) ...[
                  const SizedBox(height: 8),
                  TextFormField(
                    initialValue: settings.proBrandName,
                    decoration: const InputDecoration(
                      labelText: 'Branded PDF Header (e.g. Shop / Dealer Name)',
                    ),
                    onChanged: notifier.setProBrandName,
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.privacy,
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 6),
                Text(
                  '• No account required.\n'
                  '• Sensor, camera, audio and location data stay on your device unless you export.\n'
                  '• Permissions are requested only when you open a tool that needs them.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.hardwareDisclaimer,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
