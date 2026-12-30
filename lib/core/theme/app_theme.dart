import 'package:material_ui/material_ui.dart';

/// Available theme modes including accessibility high-contrast and Pro accents.
enum AppThemePreset {
  system('System'),
  light('Light'),
  dark('Dark'),
  highContrastLight('High Contrast (Light)'),
  highContrastDark('High Contrast (Dark)'),
  proAmber('Pro · Amber Slate'),
  proEmerald('Pro · Emerald Forest');

  const AppThemePreset(this.label);
  final String label;

  bool get isPro => this == proAmber || this == proEmerald;
}

class AppTheme {
  AppTheme._();

  // Brand palette matched to the Bright Kit icon & wordmark.
  static const brandBlue = Color(0xFF0066EE);
  static const brandNavy = Color(0xFF06285A);
  static const brandGold = Color(0xFFFFB800);

  static const _defaultSeed = brandBlue;
  static const _amberSeed = Color(0xFFD97706);
  static const _emeraldSeed = Color(0xFF047857);

  static ThemeData light({Color seed = _defaultSeed}) {
    final base = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: Brightness.light,
    );
    final scheme = seed == _defaultSeed
        ? base.copyWith(
            primary: brandBlue,
            onPrimary: Colors.white,
            secondary: brandNavy,
            onSecondary: Colors.white,
            tertiary: const Color(0xFFD99000),
            onTertiary: brandNavy,
          )
        : base;
    return _base(scheme);
  }

  static ThemeData dark({Color seed = _defaultSeed}) {
    final base = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: Brightness.dark,
    );
    final scheme = seed == _defaultSeed
        ? base.copyWith(
            primary: const Color(0xFF4DA3FF),
            onPrimary: const Color(0xFF002454),
            secondary: brandGold,
            onSecondary: brandNavy,
          )
        : base;
    return _base(scheme);
  }

  static ThemeData highContrastLight() {
    const scheme = ColorScheme.highContrastLight(
      primary: Color(0xFF003D33),
      onPrimary: Colors.white,
      secondary: Color(0xFF0D47A1),
      onSecondary: Colors.white,
      surface: Colors.white,
      onSurface: Colors.black,
    );
    return _base(scheme, highContrast: true);
  }

  static ThemeData highContrastDark() {
    const scheme = ColorScheme.highContrastDark(
      primary: Color(0xFF64FFDA),
      onPrimary: Colors.black,
      secondary: Color(0xFFFFEA00),
      onSecondary: Colors.black,
      surface: Colors.black,
      onSurface: Colors.white,
    );
    return _base(scheme, highContrast: true);
  }

  static Color seedForPreset(AppThemePreset preset) => switch (preset) {
        AppThemePreset.proAmber => _amberSeed,
        AppThemePreset.proEmerald => _emeraldSeed,
        _ => _defaultSeed,
      };

  static ThemeData _base(ColorScheme scheme, {bool highContrast = false}) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      visualDensity: VisualDensity.standard,
      scaffoldBackgroundColor: scheme.surface,
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: highContrast
                ? scheme.onSurface
                : scheme.outlineVariant.withValues(alpha: 0.65),
            width: highContrast ? 1.5 : 1,
          ),
        ),
        color: scheme.surfaceContainerLow,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerLowest,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: highContrast ? scheme.onSurface : scheme.outlineVariant,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: highContrast ? scheme.onSurface : scheme.outlineVariant,
            width: highContrast ? 1.5 : 1,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.primary, width: 2),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      ),
      // Enforce >= 48dp accessible touch targets on Material buttons.
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(48, 48),
        ),
      ),
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 1,
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}

/// Colour + icon pairing for each tool category.
class CategoryStyle {
  CategoryStyle._();

  static IconData iconFor(String categoryId) => switch (categoryId) {
        'calculators' => Icons.calculate_rounded,
        'converters' => Icons.swap_horiz_rounded,
        'sensors' => Icons.sensors_rounded,
        'device_tests' => Icons.fact_check_rounded,
        _ => Icons.apps_rounded,
      };

  static Color accentFor(String categoryId, ColorScheme scheme) =>
      switch (categoryId) {
        'calculators' => AppTheme.brandBlue,
        'converters' => const Color(0xFF0284C7),
        'sensors' => const Color(0xFF4F46E5),
        'device_tests' => const Color(0xFFE08E00),
        _ => scheme.secondary,
      };
}
