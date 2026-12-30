import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../database/app_repository.dart';
import '../hardware/hardware_interfaces.dart';
import '../hardware/mock_hardware.dart';
import '../hardware/real_hardware.dart';
import '../models/converter_models.dart';
import '../models/test_result.dart';
import '../theme/app_theme.dart';

/// Overridden at bootstrap in `main.dart` with the real SharedPreferences.
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('sharedPreferencesProvider must be overridden');
});

final repositoryProvider = Provider<ToolboxRepository>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return SharedPrefsToolboxRepository(prefs);
});

/// When true, sensor screens use deterministic mock streams (great for
/// automated testing and desktop previews).
final useMockHardwareProvider =
    NotifierProvider<UseMockHardwareNotifier, bool>(UseMockHardwareNotifier.new);

class UseMockHardwareNotifier extends Notifier<bool> {
  @override
  bool build() => false;
  void setMock(bool value) => state = value;
}

final hardwareServiceProvider = Provider<HardwareService>((ref) {
  final useMock = ref.watch(useMockHardwareProvider);
  return useMock ? MockHardwareService() : RealHardwareService();
});

/// User preferences state persisted to SharedPreferences.
class AppSettings {
  const AppSettings({
    this.themePreset = AppThemePreset.system,
    this.localeCode = 'en',
    this.samplingMs = 100,
    this.analyticsOptIn = false,
    this.isPro = false,
    this.proBrandName = '',
  });

  final AppThemePreset themePreset;
  final String localeCode;
  final int samplingMs;
  final bool analyticsOptIn;
  final bool isPro;
  final String proBrandName;

  Locale get locale => Locale(localeCode);

  ThemeMode get themeMode => switch (themePreset) {
        AppThemePreset.light || AppThemePreset.highContrastLight => ThemeMode.light,
        AppThemePreset.dark || AppThemePreset.highContrastDark => ThemeMode.dark,
        _ => ThemeMode.system,
      };

  AppSettings copyWith({
    AppThemePreset? themePreset,
    String? localeCode,
    int? samplingMs,
    bool? analyticsOptIn,
    bool? isPro,
    String? proBrandName,
  }) {
    return AppSettings(
      themePreset: themePreset ?? this.themePreset,
      localeCode: localeCode ?? this.localeCode,
      samplingMs: samplingMs ?? this.samplingMs,
      analyticsOptIn: analyticsOptIn ?? this.analyticsOptIn,
      isPro: isPro ?? this.isPro,
      proBrandName: proBrandName ?? this.proBrandName,
    );
  }
}

final appSettingsProvider =
    NotifierProvider<AppSettingsNotifier, AppSettings>(AppSettingsNotifier.new);

class AppSettingsNotifier extends Notifier<AppSettings> {
  static const _kTheme = 'tb_theme_preset';
  static const _kLocale = 'tb_locale';
  static const _kSampling = 'tb_sampling_ms';
  static const _kAnalytics = 'tb_analytics_opt_in';
  static const _kPro = 'tb_is_pro';
  static const _kBrand = 'tb_pro_brand';

  @override
  AppSettings build() {
    try {
      final prefs = ref.read(sharedPreferencesProvider);
      final presetName = prefs.getString(_kTheme);
      final preset = AppThemePreset.values.firstWhere(
        (p) => p.name == presetName,
        orElse: () => AppThemePreset.system,
      );
      return AppSettings(
        themePreset: preset,
        localeCode: prefs.getString(_kLocale) ?? 'en',
        samplingMs: prefs.getInt(_kSampling) ?? 100,
        analyticsOptIn: prefs.getBool(_kAnalytics) ?? false,
        isPro: prefs.getBool(_kPro) ?? false,
        proBrandName: prefs.getString(_kBrand) ?? '',
      );
    } catch (_) {
      return const AppSettings();
    }
  }

  void _persist(AppSettings next) {
    state = next;
    try {
      final prefs = ref.read(sharedPreferencesProvider);
      prefs.setString(_kTheme, next.themePreset.name);
      prefs.setString(_kLocale, next.localeCode);
      prefs.setInt(_kSampling, next.samplingMs);
      prefs.setBool(_kAnalytics, next.analyticsOptIn);
      prefs.setBool(_kPro, next.isPro);
      prefs.setString(_kBrand, next.proBrandName);
    } catch (_) {}
  }

  void setThemePreset(AppThemePreset preset) =>
      _persist(state.copyWith(themePreset: preset));
  void setLocale(String code) => _persist(state.copyWith(localeCode: code));
  void setSamplingMs(int ms) => _persist(state.copyWith(samplingMs: ms));
  void setAnalyticsOptIn(bool value) =>
      _persist(state.copyWith(analyticsOptIn: value));
  void setPro(bool value) => _persist(state.copyWith(isPro: value));
  void setProBrandName(String value) =>
      _persist(state.copyWith(proBrandName: value));
}

/// Favourite tool IDs.
final favouritesProvider =
    NotifierProvider<FavouritesNotifier, Set<String>>(FavouritesNotifier.new);

class FavouritesNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() {
    _hydrate();
    return const {'calc_standard', 'calc_gst', 'conv_length', 'sens_level'};
  }

  Future<void> _hydrate() async {
    final repo = ref.read(repositoryProvider);
    final saved = await repo.loadFavourites();
    if (saved.isNotEmpty) state = saved;
  }

  Future<void> toggle(String toolId) async {
    final next = Set<String>.from(state);
    if (!next.add(toolId)) next.remove(toolId);
    state = next;
    await ref.read(repositoryProvider).saveFavourites(next);
  }
}

/// Recently opened tool IDs.
final recentsProvider =
    NotifierProvider<RecentsNotifier, List<String>>(RecentsNotifier.new);

class RecentsNotifier extends Notifier<List<String>> {
  @override
  List<String> build() {
    _hydrate();
    return const [];
  }

  Future<void> _hydrate() async {
    final saved = await ref.read(repositoryProvider).loadRecentToolIds();
    if (saved.isNotEmpty) state = saved;
  }

  Future<void> recordOpen(String toolId) async {
    final next = [toolId, ...state.where((id) => id != toolId)].take(12).toList();
    state = next;
    await ref.read(repositoryProvider).saveRecentToolIds(next);
  }
}

/// Calculation history shared across all calculator tools.
final calculationHistoryProvider =
    NotifierProvider<HistoryNotifier, List<CalculationHistoryEntry>>(
  HistoryNotifier.new,
);

class HistoryNotifier extends Notifier<List<CalculationHistoryEntry>> {
  @override
  List<CalculationHistoryEntry> build() {
    _hydrate();
    return const [];
  }

  Future<void> _hydrate() async {
    final saved = await ref.read(repositoryProvider).loadHistory();
    state = saved;
  }

  Future<void> add({
    required String toolId,
    required String toolTitle,
    required String expression,
    required String result,
  }) async {
    final entry = CalculationHistoryEntry(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      toolId: toolId,
      toolTitle: toolTitle,
      expression: expression,
      result: result,
      timestamp: DateTime.now(),
    );
    final next = [entry, ...state].take(200).toList();
    state = next;
    await ref.read(repositoryProvider).saveHistory(next);
  }

  Future<void> clear({String? toolId}) async {
    final next = toolId == null
        ? <CalculationHistoryEntry>[]
        : state.where((e) => e.toolId != toolId).toList();
    state = next;
    await ref.read(repositoryProvider).saveHistory(next);
  }
}

/// Pinned favourite converter unit pairs.
final favoriteUnitPairsProvider =
    NotifierProvider<FavoritePairsNotifier, List<FavoriteUnitPair>>(
  FavoritePairsNotifier.new,
);

class FavoritePairsNotifier extends Notifier<List<FavoriteUnitPair>> {
  @override
  List<FavoriteUnitPair> build() {
    _hydrate();
    return const [];
  }

  Future<void> _hydrate() async {
    state = await ref.read(repositoryProvider).loadFavoritePairs();
  }

  Future<void> toggle(FavoriteUnitPair pair) async {
    final exists = state.any((p) => p.key == pair.key);
    final next = exists
        ? state.where((p) => p.key != pair.key).toList()
        : [pair, ...state];
    state = next;
    await ref.read(repositoryProvider).saveFavoritePairs(next);
  }
}

/// User-created custom units.
final customUnitsProvider =
    NotifierProvider<CustomUnitsNotifier, List<CustomUnit>>(
  CustomUnitsNotifier.new,
);

class CustomUnitsNotifier extends Notifier<List<CustomUnit>> {
  @override
  List<CustomUnit> build() {
    _hydrate();
    return const [];
  }

  Future<void> _hydrate() async {
    state = await ref.read(repositoryProvider).loadCustomUnits();
  }

  Future<void> add(CustomUnit unit) async {
    final next = [...state, unit];
    state = next;
    await ref.read(repositoryProvider).saveCustomUnits(next);
  }

  Future<void> remove(String id) async {
    final next = state.where((u) => u.id != id).toList();
    state = next;
    await ref.read(repositoryProvider).saveCustomUnits(next);
  }
}

/// Saved Full Check device test reports.
final testReportsProvider =
    NotifierProvider<TestReportsNotifier, List<DeviceTestReport>>(
  TestReportsNotifier.new,
);

class TestReportsNotifier extends Notifier<List<DeviceTestReport>> {
  @override
  List<DeviceTestReport> build() {
    _hydrate();
    return const [];
  }

  Future<void> _hydrate() async {
    state = await ref.read(repositoryProvider).loadTestReports();
  }

  Future<void> save(DeviceTestReport report) async {
    final next = [report, ...state.where((r) => r.id != report.id)].toList();
    state = next;
    await ref.read(repositoryProvider).saveTestReports(next);
  }

  Future<void> delete(String id) async {
    final next = state.where((r) => r.id != id).toList();
    state = next;
    await ref.read(repositoryProvider).saveTestReports(next);
  }
}
