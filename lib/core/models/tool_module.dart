import 'package:flutter/widgets.dart';

/// Top-level categories shown on the home grid and navigation.
enum ToolCategory {
  calculators('calculators'),
  converters('converters'),
  sensors('sensors'),
  deviceTests('device_tests');

  const ToolCategory(this.id);
  final String id;
}

/// Support level reported by a device capability check.
enum SupportStatus {
  supported,
  partial,
  unsupported,
}

/// Result of [ToolModule.checkSupport] for the current device/platform.
class Support {
  const Support._(this.status, {this.reason});

  const Support.supported() : this._(SupportStatus.supported);

  const Support.partial(String reason)
      : this._(SupportStatus.partial, reason: reason);

  const Support.unsupported(String reason)
      : this._(SupportStatus.unsupported, reason: reason);

  final SupportStatus status;
  final String? reason;

  bool get isAvailable => status != SupportStatus.unsupported;
  bool get isFullySupported => status == SupportStatus.supported;
  bool get isPartial => status == SupportStatus.partial;
  bool get isUnsupported => status == SupportStatus.unsupported;
}

/// Self-contained module registered in the single tool catalogue.
///
/// Matches the PRD contract so search, home grid, categories, and Full Check
/// all discover tools dynamically without modification.
abstract class ToolModule {
  String get id;
  String get title;
  String get subtitle => '';
  String get group => '';
  ToolCategory get category;
  IconData get icon;
  List<String> get keywords => const [];
  bool get isDeviceTest => category == ToolCategory.deviceTests;
  bool get isLiveMeasurement =>
      category == ToolCategory.sensors || category == ToolCategory.deviceTests;
  bool get requiresPermission => false;
  String? get permissionRationale => null;

  Future<Support> checkSupport();

  Widget build(BuildContext context);
}

/// Simple concrete [ToolModule] adapter for concise catalogue registration.
class SimpleToolModule extends ToolModule {
  SimpleToolModule({
    required this.id,
    required this.title,
    required this.category,
    required this.icon,
    required this.builder,
    this.supportCheck,
    this.subtitle = '',
    this.group = '',
    this.keywords = const [],
    this.requiresPermission = false,
    this.permissionRationale,
    this.isLiveMeasurementOverride,
  });

  @override
  final String id;

  @override
  final String title;

  @override
  final String subtitle;

  @override
  final String group;

  @override
  final ToolCategory category;

  @override
  final IconData icon;

  @override
  final List<String> keywords;

  @override
  final bool requiresPermission;

  @override
  final String? permissionRationale;

  final bool? isLiveMeasurementOverride;
  final WidgetBuilder builder;
  final Future<Support> Function()? supportCheck;

  @override
  bool get isLiveMeasurement =>
      isLiveMeasurementOverride ?? super.isLiveMeasurement;

  @override
  Future<Support> checkSupport() async {
    if (supportCheck != null) {
      return supportCheck!();
    }
    return const Support.supported();
  }

  @override
  Widget build(BuildContext context) => builder(context);
}
