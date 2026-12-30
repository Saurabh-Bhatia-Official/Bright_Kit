import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

/// Cross-platform copy & share utilities used across calculators, converters,
/// sensors (CSV export), and device tests (PDF report).
class ShareHelper {
  ShareHelper._();

  static Future<void> copyText(
    BuildContext context,
    String text, {
    String message = 'Copied to clipboard',
  }) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
        );
    }
  }

  static Future<void> shareText(String text, {String? subject}) async {
    await SharePlus.instance.share(
      ShareParams(text: text, subject: subject),
    );
  }

  static Future<void> shareBytes({
    required Uint8List bytes,
    required String filename,
    required String mimeType,
    String? subject,
  }) async {
    final file = XFile.fromData(
      bytes,
      name: filename,
      mimeType: mimeType,
    );
    await SharePlus.instance.share(
      ShareParams(files: [file], subject: subject),
    );
  }
}
