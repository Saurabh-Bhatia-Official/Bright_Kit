import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/state/app_providers.dart';
import '../../core/utils/pdf_report_generator.dart';
import '../../core/utils/share_helper.dart';

/// Displays previously saved Full Check reports with one-tap PDF export.
class SavedReportsScreen extends ConsumerWidget {
  const SavedReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reports = ref.watch(testReportsProvider);
    final fmt = DateFormat('dd MMM yyyy, HH:mm');

    return Scaffold(
      appBar: AppBar(title: const Text('Saved Test Reports')),
      body: reports.isEmpty
          ? const Center(
              child: Text('No saved reports yet. Run a Full Check to create one.'),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: reports.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (_, i) {
                final r = reports[i];
                return Card(
                  child: ListTile(
                    leading: const Icon(Icons.assignment_turned_in_outlined),
                    title: Text(r.deviceModel),
                    subtitle: Text(
                      '${fmt.format(r.createdAt)}\n'
                      'Pass: ${r.passCount} · Fail: ${r.failCount} · Skipped: ${r.skippedCount}',
                    ),
                    isThreeLine: true,
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'Export PDF',
                          icon: const Icon(Icons.picture_as_pdf_rounded),
                          onPressed: () async {
                            final bytes = await PdfReportGenerator.generate(r);
                            await ShareHelper.shareBytes(
                              bytes: bytes,
                              filename: 'device_check_${r.id}.pdf',
                              mimeType: 'application/pdf',
                            );
                          },
                        ),
                        IconButton(
                          tooltip: 'Delete report',
                          icon: const Icon(Icons.delete_outline_rounded),
                          onPressed: () =>
                              ref.read(testReportsProvider.notifier).delete(r.id),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
