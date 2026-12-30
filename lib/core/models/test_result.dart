/// Outcome of an individual device diagnostic test.
///
/// Accessibility requirement: always displayed with icon + text label,
/// never colour alone.
enum DeviceTestStatus {
  pass('pass', 'Pass'),
  fail('fail', 'Fail'),
  skipped('skipped', 'Skipped'),
  notSupported('not_supported', 'Not supported');

  const DeviceTestStatus(this.code, this.label);
  final String code;
  final String label;

  static DeviceTestStatus fromCode(String code) {
    return DeviceTestStatus.values.firstWhere(
      (e) => e.code == code,
      orElse: () => DeviceTestStatus.skipped,
    );
  }
}

/// Stored result for one tool within a [DeviceTestReport].
class DeviceTestResult {
  const DeviceTestResult({
    required this.testId,
    required this.testTitle,
    required this.status,
    required this.timestamp,
    this.details = '',
    this.notes = '',
  });

  final String testId;
  final String testTitle;
  final DeviceTestStatus status;
  final DateTime timestamp;
  final String details;
  final String notes;

  DeviceTestResult copyWith({
    DeviceTestStatus? status,
    String? details,
    String? notes,
    DateTime? timestamp,
  }) {
    return DeviceTestResult(
      testId: testId,
      testTitle: testTitle,
      status: status ?? this.status,
      timestamp: timestamp ?? this.timestamp,
      details: details ?? this.details,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toJson() => {
        'testId': testId,
        'testTitle': testTitle,
        'status': status.code,
        'timestamp': timestamp.toIso8601String(),
        'details': details,
        'notes': notes,
      };

  factory DeviceTestResult.fromJson(Map<String, dynamic> json) {
    return DeviceTestResult(
      testId: json['testId'] as String,
      testTitle: json['testTitle'] as String,
      status: DeviceTestStatus.fromCode(json['status'] as String),
      timestamp: DateTime.parse(json['timestamp'] as String),
      details: (json['details'] as String?) ?? '',
      notes: (json['notes'] as String?) ?? '',
    );
  }
}

/// Full diagnostic check report exportable to PDF.
class DeviceTestReport {
  const DeviceTestReport({
    required this.id,
    required this.createdAt,
    required this.deviceModel,
    required this.osVersion,
    required this.results,
    this.testerNotes = '',
    this.deviceInfo = const {},
    this.brandedHeader,
  });

  final String id;
  final DateTime createdAt;
  final String deviceModel;
  final String osVersion;
  final List<DeviceTestResult> results;
  final String testerNotes;
  final Map<String, String> deviceInfo;
  final String? brandedHeader;

  int get passCount =>
      results.where((r) => r.status == DeviceTestStatus.pass).length;
  int get failCount =>
      results.where((r) => r.status == DeviceTestStatus.fail).length;
  int get skippedCount =>
      results.where((r) => r.status == DeviceTestStatus.skipped).length;
  int get notSupportedCount =>
      results.where((r) => r.status == DeviceTestStatus.notSupported).length;

  Map<String, dynamic> toJson() => {
        'id': id,
        'createdAt': createdAt.toIso8601String(),
        'deviceModel': deviceModel,
        'osVersion': osVersion,
        'testerNotes': testerNotes,
        'deviceInfo': deviceInfo,
        'brandedHeader': brandedHeader,
        'results': results.map((r) => r.toJson()).toList(),
      };

  factory DeviceTestReport.fromJson(Map<String, dynamic> json) {
    return DeviceTestReport(
      id: json['id'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      deviceModel: json['deviceModel'] as String,
      osVersion: json['osVersion'] as String,
      testerNotes: (json['testerNotes'] as String?) ?? '',
      deviceInfo: Map<String, String>.from(
        (json['deviceInfo'] as Map?) ?? const {},
      ),
      brandedHeader: json['brandedHeader'] as String?,
      results: ((json['results'] as List?) ?? const [])
          .map((e) => DeviceTestResult.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
    );
  }
}
