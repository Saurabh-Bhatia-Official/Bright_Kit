import 'package:material_ui/material_ui.dart';

/// Privacy-first permission helper.
///
/// Per PRD section 12: Ask for a permission only when a tool that needs it is
/// opened, and explain why before proceeding.
class PermissionHelper {
  PermissionHelper._();

  static Future<bool> showRationaleDialog(
    BuildContext context, {
    required String toolTitle,
    required String rationale,
    IconData icon = Icons.privacy_tip_outlined,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: Icon(icon, size: 32),
        title: Text('$toolTitle Permission'),
        content: Text(
          '$rationale\n\nAll readings stay on your device unless you choose to export them.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Not now'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Continue'),
          ),
        ],
      ),
    );
    return result ?? false;
  }
}
