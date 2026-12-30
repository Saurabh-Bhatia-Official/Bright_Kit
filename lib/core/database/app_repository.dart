import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/converter_models.dart';
import '../models/sensor_models.dart';
import '../models/test_result.dart';

/// Persistence contract backing all 8 local tables defined in `drift_schema.dart`.
///
/// Injecting this interface through Riverpod enables deterministic in-memory
/// storage in widget/unit tests and seamless migration to native Drift SQLite
/// executors when deploying large sensor-sample archives.
abstract class ToolboxRepository {
  Future<Set<String>> loadFavourites();
  Future<void> saveFavourites(Set<String> ids);

  Future<List<String>> loadRecentToolIds();
  Future<void> saveRecentToolIds(List<String> ids);

  Future<List<CalculationHistoryEntry>> loadHistory();
  Future<void> saveHistory(List<CalculationHistoryEntry> entries);

  Future<List<FavoriteUnitPair>> loadFavoritePairs();
  Future<void> saveFavoritePairs(List<FavoriteUnitPair> pairs);

  Future<List<CustomUnit>> loadCustomUnits();
  Future<void> saveCustomUnits(List<CustomUnit> units);

  Future<List<DeviceTestReport>> loadTestReports();
  Future<void> saveTestReports(List<DeviceTestReport> reports);

  Future<({Map<String, double> rates, DateTime updatedAt})?> loadCachedRates();
  Future<void> saveCachedRates(Map<String, double> rates, DateTime updatedAt);

  Future<void> saveSensorSession(SensorSession session);
  Future<List<String>> loadSensorSessionSummaries();
}

/// Cross-platform implementation backed by [SharedPreferences] so it works
/// identically on Android, iOS, Web, Windows, macOS, and Linux with zero native
/// setup friction.
class SharedPrefsToolboxRepository implements ToolboxRepository {
  SharedPrefsToolboxRepository(this._prefs);

  final SharedPreferences _prefs;

  static const _kFavourites = 'tb_favourites';
  static const _kRecents = 'tb_recents';
  static const _kHistory = 'tb_calculation_history';
  static const _kFavPairs = 'tb_favorite_unit_pairs';
  static const _kCustomUnits = 'tb_custom_units';
  static const _kReports = 'tb_test_reports';
  static const _kRates = 'tb_cached_rates';
  static const _kSensorSessions = 'tb_sensor_sessions';

  @override
  Future<Set<String>> loadFavourites() async =>
      (_prefs.getStringList(_kFavourites) ?? const []).toSet();

  @override
  Future<void> saveFavourites(Set<String> ids) =>
      _prefs.setStringList(_kFavourites, ids.toList());

  @override
  Future<List<String>> loadRecentToolIds() async =>
      _prefs.getStringList(_kRecents) ?? const [];

  @override
  Future<void> saveRecentToolIds(List<String> ids) =>
      _prefs.setStringList(_kRecents, ids.take(16).toList());

  @override
  Future<List<CalculationHistoryEntry>> loadHistory() async {
    final raw = _prefs.getString(_kHistory);
    if (raw == null || raw.isEmpty) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) =>
            CalculationHistoryEntry.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  @override
  Future<void> saveHistory(List<CalculationHistoryEntry> entries) =>
      _prefs.setString(
        _kHistory,
        jsonEncode(entries.take(200).map((e) => e.toJson()).toList()),
      );

  @override
  Future<List<FavoriteUnitPair>> loadFavoritePairs() async {
    final raw = _prefs.getString(_kFavPairs);
    if (raw == null || raw.isEmpty) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => FavoriteUnitPair.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  @override
  Future<void> saveFavoritePairs(List<FavoriteUnitPair> pairs) =>
      _prefs.setString(
        _kFavPairs,
        jsonEncode(pairs.map((e) => e.toJson()).toList()),
      );

  @override
  Future<List<CustomUnit>> loadCustomUnits() async {
    final raw = _prefs.getString(_kCustomUnits);
    if (raw == null || raw.isEmpty) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => CustomUnit.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  @override
  Future<void> saveCustomUnits(List<CustomUnit> units) => _prefs.setString(
        _kCustomUnits,
        jsonEncode(units.map((e) => e.toJson()).toList()),
      );

  @override
  Future<List<DeviceTestReport>> loadTestReports() async {
    final raw = _prefs.getString(_kReports);
    if (raw == null || raw.isEmpty) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) =>
            DeviceTestReport.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  @override
  Future<void> saveTestReports(List<DeviceTestReport> reports) =>
      _prefs.setString(
        _kReports,
        jsonEncode(reports.take(50).map((e) => e.toJson()).toList()),
      );

  @override
  Future<({Map<String, double> rates, DateTime updatedAt})?>
      loadCachedRates() async {
    final raw = _prefs.getString(_kRates);
    if (raw == null || raw.isEmpty) return null;
    final map = jsonDecode(raw) as Map<String, dynamic>;
    final ratesRaw = map['rates'] as Map<String, dynamic>;
    final updatedAt = DateTime.parse(map['updatedAt'] as String);
    return (
      rates: ratesRaw.map((k, v) => MapEntry(k, (v as num).toDouble())),
      updatedAt: updatedAt,
    );
  }

  @override
  Future<void> saveCachedRates(
    Map<String, double> rates,
    DateTime updatedAt,
  ) =>
      _prefs.setString(
        _kRates,
        jsonEncode({'rates': rates, 'updatedAt': updatedAt.toIso8601String()}),
      );

  @override
  Future<void> saveSensorSession(SensorSession session) async {
    final existing = _prefs.getStringList(_kSensorSessions) ?? <String>[];
    final summary =
        '${session.title} · ${session.samples.length} samples · ${session.startedAt.toIso8601String()}';
    await _prefs.setStringList(
      _kSensorSessions,
      [summary, ...existing].take(40).toList(),
    );
  }

  @override
  Future<List<String>> loadSensorSessionSummaries() async =>
      _prefs.getStringList(_kSensorSessions) ?? const [];
}

/// Deterministic in-memory repository for unit and widget tests.
class InMemoryToolboxRepository implements ToolboxRepository {
  Set<String> favourites = {};
  List<String> recents = [];
  List<CalculationHistoryEntry> history = [];
  List<FavoriteUnitPair> favPairs = [];
  List<CustomUnit> customUnits = [];
  List<DeviceTestReport> reports = [];
  ({Map<String, double> rates, DateTime updatedAt})? cachedRates;
  List<String> sensorSessions = [];

  @override
  Future<Set<String>> loadFavourites() async => Set.from(favourites);
  @override
  Future<void> saveFavourites(Set<String> ids) async =>
      favourites = Set.from(ids);
  @override
  Future<List<String>> loadRecentToolIds() async => List.from(recents);
  @override
  Future<void> saveRecentToolIds(List<String> ids) async =>
      recents = List.from(ids);
  @override
  Future<List<CalculationHistoryEntry>> loadHistory() async =>
      List.from(history);
  @override
  Future<void> saveHistory(List<CalculationHistoryEntry> entries) async =>
      history = List.from(entries);
  @override
  Future<List<FavoriteUnitPair>> loadFavoritePairs() async =>
      List.from(favPairs);
  @override
  Future<void> saveFavoritePairs(List<FavoriteUnitPair> pairs) async =>
      favPairs = List.from(pairs);
  @override
  Future<List<CustomUnit>> loadCustomUnits() async => List.from(customUnits);
  @override
  Future<void> saveCustomUnits(List<CustomUnit> units) async =>
      customUnits = List.from(units);
  @override
  Future<List<DeviceTestReport>> loadTestReports() async => List.from(reports);
  @override
  Future<void> saveTestReports(List<DeviceTestReport> r) async =>
      reports = List.from(r);
  @override
  Future<({Map<String, double> rates, DateTime updatedAt})?>
      loadCachedRates() async => cachedRates;
  @override
  Future<void> saveCachedRates(
    Map<String, double> rates,
    DateTime updatedAt,
  ) async =>
      cachedRates = (rates: Map.from(rates), updatedAt: updatedAt);
  @override
  Future<void> saveSensorSession(SensorSession session) async =>
      sensorSessions.insert(0, '${session.title}:${session.samples.length}');
  @override
  Future<List<String>> loadSensorSessionSummaries() async =>
      List.from(sensorSessions);
}
