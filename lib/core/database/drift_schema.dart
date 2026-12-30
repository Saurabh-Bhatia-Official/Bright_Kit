import 'package:drift/drift.dart';

/// Relational SQLite schema matching all 8 tables listed in PRD section 10:
/// `favourites`, `calculation_history`, `sensor_sessions`, `sensor_samples`,
/// `test_reports`, `test_results`, `custom_units`, `cached_rates`.
///
/// Used as the canonical Drift table contract alongside the cross-platform
/// repository abstraction in `app_repository.dart`.
class FavouritesTable extends Table {
  @override
  String get tableName => 'favourites';

  TextColumn get toolId => text()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {toolId};
}

class CalculationHistoryTable extends Table {
  @override
  String get tableName => 'calculation_history';

  TextColumn get id => text()();
  TextColumn get toolId => text()();
  TextColumn get toolTitle => text()();
  TextColumn get expression => text()();
  TextColumn get result => text()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class SensorSessionsTable extends Table {
  @override
  String get tableName => 'sensor_sessions';

  TextColumn get id => text()();
  TextColumn get sensorId => text()();
  TextColumn get title => text()();
  TextColumn get unit => text()();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get endedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class SensorSamplesTable extends Table {
  @override
  String get tableName => 'sensor_samples';

  IntColumn get rowId => integer().autoIncrement()();
  TextColumn get sessionId =>
      text().references(SensorSessionsTable, #id)();
  DateTimeColumn get timestamp => dateTime()();
  RealColumn get primaryValue => real()();
  RealColumn get x => real().nullable()();
  RealColumn get y => real().nullable()();
  RealColumn get z => real().nullable()();
}

class TestReportsTable extends Table {
  @override
  String get tableName => 'test_reports';

  TextColumn get id => text()();
  DateTimeColumn get createdAt => dateTime()();
  TextColumn get deviceModel => text()();
  TextColumn get osVersion => text()();
  TextColumn get testerNotes => text().withDefault(const Constant(''))();

  @override
  Set<Column> get primaryKey => {id};
}

class TestResultsTable extends Table {
  @override
  String get tableName => 'test_results';

  IntColumn get rowId => integer().autoIncrement()();
  TextColumn get reportId => text().references(TestReportsTable, #id)();
  TextColumn get testId => text()();
  TextColumn get testTitle => text()();
  TextColumn get status => text()();
  TextColumn get details => text().withDefault(const Constant(''))();
  TextColumn get notes => text().withDefault(const Constant(''))();
  DateTimeColumn get testedAt => dateTime()();
}

class CustomUnitsTable extends Table {
  @override
  String get tableName => 'custom_units';

  TextColumn get id => text()();
  TextColumn get groupId => text()();
  TextColumn get label => text()();
  TextColumn get symbol => text()();
  RealColumn get toBaseFactor => real()();

  @override
  Set<Column> get primaryKey => {id};
}

class CachedRatesTable extends Table {
  @override
  String get tableName => 'cached_rates';

  TextColumn get currencyCode => text()();
  RealColumn get ratePerUsd => real()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {currencyCode};
}
