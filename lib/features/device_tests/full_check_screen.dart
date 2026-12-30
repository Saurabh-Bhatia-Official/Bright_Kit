import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/catalog/tool_catalog.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/models/test_result.dart';
import '../../../core/models/tool_module.dart';
import '../../../core/state/app_providers.dart';
import '../../../core/utils/pdf_report_generator.dart';
import '../../../core/utils/share_helper.dart';

/// Guided Full Check wizard stepping through every device test registered in
/// the [ToolCatalog]. Records Pass / Fail / Skipped / Not supported with notes
/// and exports a shareable PDF report.
class FullCheckScreen extends ConsumerStatefulWidget {
  const FullCheckScreen({super.key});

  @override
  ConsumerState<FullCheckScreen> createState() => _FullCheckScreenState();
}

class _FullCheckScreenState extends ConsumerState<FullCheckScreen> {
  late final List<ToolModule> _tests;
  final Map<String, DeviceTestResult> _results = {};
  final TextEditingController _notesCtrl = TextEditingController();
  int _index = 0;
  bool _finished = false;
  bool _exporting = false;

  @override
  void initState() {
    super.initState();
    _tests = ToolCatalog.instance.byCategory(ToolCategory.deviceTests);
  }

  @override
  void dispose() {
    _notesCtrl.dispose();
    super.dispose();
  }

  void _record(DeviceTestStatus status) {
    final test = _tests[_index];
    _results[test.id] = DeviceTestResult(
      testId: test.id,
      testTitle: test.title,
      status: status,
      timestamp: DateTime.now(),
    );
    setState(() {
      if (_index + 1 < _tests.length) {
        _index++;
      } else {
        _finished = true;
      }
    });
  }

  Future<void> _saveAndExportPdf() async {
    setState(() => _exporting = true);
    try {
      final hw = ref.read(hardwareServiceProvider);
      final snap = await hw.getDeviceSnapshot();
      final settings = ref.read(appSettingsProvider);
      final report = DeviceTestReport(
        id: 'rep_${DateTime.now().millisecondsSinceEpoch}',
        createdAt: DateTime.now(),
        deviceModel: snap.model,
        osVersion: '${snap.osName} ${snap.osVersion}',
        deviceInfo: snap.details,
        testerNotes: _notesCtrl.text.trim(),
        brandedHeader: settings.isPro && settings.proBrandName.isNotEmpty
            ? settings.proBrandName
            : null,
        results: _tests
            .map(
              (t) =>
                  _results[t.id] ??
                  DeviceTestResult(
                    testId: t.id,
                    testTitle: t.title,
                    status: DeviceTestStatus.skipped,
                    timestamp: DateTime.now(),
                  ),
            )
            .toList(),
      );
      await ref.read(testReportsProvider.notifier).save(report);
      final pdfBytes = await PdfReportGenerator.generate(report);
      await ShareHelper.shareBytes(
        bytes: pdfBytes,
        filename: 'device_check_${report.id}.pdf',
        mimeType: 'application/pdf',
        subject: 'Device Diagnostic Report - ${snap.model}',
      );
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (_finished || _tests.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Full Check Summary')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Diagnostic Complete',
                        style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 6),
                    Text(l10n.hardwareDisclaimer,
                        style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _notesCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Tester Notes (e.g. second-hand buyer observations)',
              ),
            ),
            const SizedBox(height: 12),
            for (final t in _tests) _summaryTile(t),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _exporting ? null : _saveAndExportPdf,
              icon: const Icon(Icons.picture_as_pdf_rounded),
              label: Text(_exporting ? 'Generating PDF…' : 'Save & Export PDF Report'),
            ),
          ],
        ),
      );
    }

    final current = _tests[_index];
    return Scaffold(
      appBar: AppBar(
        title: Text('Full Check (${_index + 1}/${_tests.length}) · ${current.title}'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: LinearProgressIndicator(value: (_index + 1) / _tests.length),
        ),
      ),
      body: Column(
        children: [
          Expanded(child: current.build(context)),
          const Divider(height: 1),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  FilledButton.icon(
                    onPressed: () => _record(DeviceTestStatus.pass),
                    icon: const Icon(Icons.check_circle_outline_rounded),
                    label: const Text('Pass'),
                  ),
                  FilledButton.tonalIcon(
                    onPressed: () => _record(DeviceTestStatus.fail),
                    icon: const Icon(Icons.cancel_outlined),
                    label: const Text('Fail'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => _record(DeviceTestStatus.skipped),
                    icon: const Icon(Icons.skip_next_rounded),
                    label: const Text('Skip'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => _record(DeviceTestStatus.notSupported),
                    icon: const Icon(Icons.block_rounded),
                    label: const Text('Not supported'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryTile(ToolModule t) {
    final res = _results[t.id]?.status ?? DeviceTestStatus.skipped;
    final icon = switch (res) {
      DeviceTestStatus.pass => Icons.check_circle_rounded,
      DeviceTestStatus.fail => Icons.cancel_rounded,
      DeviceTestStatus.skipped => Icons.skip_next_rounded,
      DeviceTestStatus.notSupported => Icons.block_rounded,
    };
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(icon),
        title: Text(t.title),
        trailing: Chip(label: Text(res.label)),
      ),
    );
  }
}
