import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import 'app_shell.dart';

/// Fast, theme-aware animated splash screen displaying the transparent
/// **Bright Kit** logo and tagline before smoothly transitioning to [AppShell].
///
/// Duration stays under the PRD cold-start target (< 2 seconds), and users can
/// tap anywhere to skip straight into the app.
class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    this.duration = const Duration(milliseconds: 1400),
  });

  final Duration duration;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<double> _scale;
  Timer? _navTimer;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _fade = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    );
    _scale = Tween<double>(begin: 0.88, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutBack,
      ),
    );
    _controller.forward();
    _navTimer = Timer(widget.duration, _goHome);
  }

  void _goHome() {
    if (_navigated || !mounted) return;
    _navigated = true;
    _navTimer?.cancel();
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 350),
        pageBuilder: (_, _, _) => const AppShell(),
        transitionsBuilder: (_, animation, _, child) => FadeTransition(
          opacity: animation,
          child: child,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _navTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isLight = Theme.of(context).brightness == Brightness.light;
    final bgGradient = isLight
        ? const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFF3F8FF),
              Colors.white,
              Color(0xFFEAF2FF),
            ],
          )
        : const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF041736),
              AppTheme.brandNavy,
              Color(0xFF031229),
            ],
          );

    return Scaffold(
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _goHome,
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(gradient: bgGradient),
          child: SafeArea(
            child: Column(
              children: [
                const Spacer(flex: 3),
                FadeTransition(
                  opacity: _fade,
                  child: ScaleTransition(
                    scale: _scale,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      child: isLight && l10n.locale.languageCode == 'en'
                          ? Image.asset(
                              'assets/images/bright_kit_logo.png',
                              height: 240,
                              fit: BoxFit.contain,
                            )
                          : Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Image.asset(
                                  'assets/images/bright_kit_icon.png',
                                  height: 170,
                                  fit: BoxFit.contain,
                                ),
                                const SizedBox(height: 16),
                                if (l10n.locale.languageCode == 'en')
                                  RichText(
                                    text: TextSpan(
                                      style: Theme.of(context)
                                          .textTheme
                                          .displaySmall
                                          ?.copyWith(
                                            fontWeight: FontWeight.w800,
                                            letterSpacing: -0.6,
                                          ),
                                      children: [
                                        TextSpan(
                                          text: 'Bright ',
                                          style: TextStyle(
                                            color: isLight
                                                ? AppTheme.brandNavy
                                                : Colors.white,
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
                                        .displaySmall
                                        ?.copyWith(
                                          fontWeight: FontWeight.w800,
                                          color: isLight
                                              ? AppTheme.brandNavy
                                              : Colors.white,
                                        ),
                                  ),
                                const SizedBox(height: 6),
                                Text(
                                  l10n.appTagline,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(
                                        fontStyle: FontStyle.italic,
                                        color: isLight
                                            ? AppTheme.brandNavy
                                            : Colors.blue.shade100,
                                      ),
                                ),
                              ],
                            ),
                    ),
                  ),
                ),
                const Spacer(flex: 3),
                FadeTransition(
                  opacity: _fade,
                  child: Column(
                    children: [
                      SizedBox(
                        width: 140,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: const LinearProgressIndicator(
                            minHeight: 4,
                            color: AppTheme.brandGold,
                            backgroundColor: Color(0x330066EE),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        '95 tools · ${l10n.offlineReady}',
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                              color: isLight
                                  ? AppTheme.brandNavy.withValues(alpha: 0.72)
                                  : Colors.blue.shade100.withValues(alpha: 0.8),
                            ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
