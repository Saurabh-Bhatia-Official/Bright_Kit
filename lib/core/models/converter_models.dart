/// A single unit in a conversion group.
///
/// Linear units convert via `base = value * toBaseFactor` and
/// `value = base / toBaseFactor`. Non-linear units (like temperature)
/// provide custom [toBase] and [fromBase] callbacks.
class UnitDefinition {
  const UnitDefinition({
    required this.id,
    required this.label,
    required this.symbol,
    this.toBaseFactor = 1.0,
    this.toBaseFn,
    this.fromBaseFn,
    this.isCustom = false,
  });

  final String id;
  final String label;
  final String symbol;
  final double toBaseFactor;
  final double Function(double)? toBaseFn;
  final double Function(double)? fromBaseFn;
  final bool isCustom;

  double toBase(double value) =>
      toBaseFn != null ? toBaseFn!(value) : value * toBaseFactor;

  double fromBase(double baseValue) =>
      fromBaseFn != null ? fromBaseFn!(baseValue) : baseValue / toBaseFactor;
}

/// A family of compatible units (e.g. Length, Area, Temperature).
class UnitGroup {
  const UnitGroup({
    required this.id,
    required this.title,
    required this.units,
    this.defaultFromId,
    this.defaultToId,
  });

  final String id;
  final String title;
  final List<UnitDefinition> units;
  final String? defaultFromId;
  final String? defaultToId;

  double convert(double value, UnitDefinition from, UnitDefinition to) {
    final base = from.toBase(value);
    return to.fromBase(base);
  }
}

/// User-created custom unit persisted in local storage.
class CustomUnit {
  const CustomUnit({
    required this.id,
    required this.groupId,
    required this.label,
    required this.symbol,
    required this.toBaseFactor,
  });

  final String id;
  final String groupId;
  final String label;
  final String symbol;
  final double toBaseFactor;

  UnitDefinition toDefinition() => UnitDefinition(
        id: id,
        label: label,
        symbol: symbol,
        toBaseFactor: toBaseFactor,
        isCustom: true,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'groupId': groupId,
        'label': label,
        'symbol': symbol,
        'toBaseFactor': toBaseFactor,
      };

  factory CustomUnit.fromJson(Map<String, dynamic> json) => CustomUnit(
        id: json['id'] as String,
        groupId: json['groupId'] as String,
        label: json['label'] as String,
        symbol: json['symbol'] as String,
        toBaseFactor: (json['toBaseFactor'] as num).toDouble(),
      );
}

/// A pinned favourite conversion pair.
class FavoriteUnitPair {
  const FavoriteUnitPair({
    required this.groupId,
    required this.fromId,
    required this.toId,
  });

  final String groupId;
  final String fromId;
  final String toId;

  String get key => '$groupId:$fromId->$toId';

  Map<String, dynamic> toJson() => {
        'groupId': groupId,
        'fromId': fromId,
        'toId': toId,
      };

  factory FavoriteUnitPair.fromJson(Map<String, dynamic> json) =>
      FavoriteUnitPair(
        groupId: json['groupId'] as String,
        fromId: json['fromId'] as String,
        toId: json['toId'] as String,
      );
}

/// Stored calculation history entry.
class CalculationHistoryEntry {
  const CalculationHistoryEntry({
    required this.id,
    required this.toolId,
    required this.toolTitle,
    required this.expression,
    required this.result,
    required this.timestamp,
  });

  final String id;
  final String toolId;
  final String toolTitle;
  final String expression;
  final String result;
  final DateTime timestamp;

  Map<String, dynamic> toJson() => {
        'id': id,
        'toolId': toolId,
        'toolTitle': toolTitle,
        'expression': expression,
        'result': result,
        'timestamp': timestamp.toIso8601String(),
      };

  factory CalculationHistoryEntry.fromJson(Map<String, dynamic> json) =>
      CalculationHistoryEntry(
        id: json['id'] as String,
        toolId: json['toolId'] as String,
        toolTitle: json['toolTitle'] as String,
        expression: json['expression'] as String,
        result: json['result'] as String,
        timestamp: DateTime.parse(json['timestamp'] as String),
      );
}
