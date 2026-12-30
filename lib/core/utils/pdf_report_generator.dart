import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../models/test_result.dart';

/// Generates a shareable PDF diagnostic report for a [DeviceTestReport].
///
/// Includes device info, pass/fail/skipped/not-supported summary, per-test
/// details with explicit text labels (never colour alone), tester notes, and
/// the required disclaimer stating that software tests cannot detect every
/// hardware fault.
class PdfReportGenerator {
  PdfReportGenerator._();

  static Future<Uint8List> generate(DeviceTestReport report) async {
    final doc = pw.Document(
      title: 'Bright Kit Device Test Report - ${report.deviceModel}',
      author: 'Bright Kit',
    );
    final dateFmt = DateFormat('dd MMM yyyy, HH:mm');

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        build: (context) => [
          pw.Container(
            padding: const pw.EdgeInsets.all(16),
            decoration: pw.BoxDecoration(
              color: PdfColor.fromInt(0xFF06285A),
              borderRadius: pw.BorderRadius.circular(8),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.RichText(
                      text: report.brandedHeader?.isNotEmpty == true
                          ? pw.TextSpan(
                              text: report.brandedHeader!,
                              style: pw.TextStyle(
                                color: PdfColors.white,
                                fontSize: 18,
                                fontWeight: pw.FontWeight.bold,
                              ),
                            )
                          : pw.TextSpan(
                              style: pw.TextStyle(
                                fontSize: 18,
                                fontWeight: pw.FontWeight.bold,
                              ),
                              children: [
                                const pw.TextSpan(
                                  text: 'Bright ',
                                  style: pw.TextStyle(color: PdfColors.white),
                                ),
                                pw.TextSpan(
                                  text: 'Kit',
                                  style: pw.TextStyle(
                                    color: PdfColor.fromInt(0xFFFFB800),
                                  ),
                                ),
                              ],
                            ),
                    ),
                    pw.SizedBox(height: 2),
                    pw.Text(
                      'One Kit. Many Possibilities. · Device Diagnostic Report',
                      style: const pw.TextStyle(
                        color: PdfColors.blue100,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
                pw.Text(
                  dateFmt.format(report.createdAt),
                  style: const pw.TextStyle(
                    color: PdfColors.white,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 16),
          pw.Text(
            'Device Information',
            style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 6),
          pw.Table(
            border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.6),
            columnWidths: {
              0: const pw.FlexColumnWidth(2),
              1: const pw.FlexColumnWidth(4),
            },
            children: [
              _kvRow('Model', report.deviceModel),
              _kvRow('OS Version', report.osVersion),
              for (final entry in report.deviceInfo.entries)
                _kvRow(entry.key, entry.value),
            ],
          ),
          pw.SizedBox(height: 16),
          pw.Text(
            'Summary',
            style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 6),
          pw.Row(
            children: [
              _summaryChip('PASS', '${report.passCount}', PdfColors.green800),
              pw.SizedBox(width: 8),
              _summaryChip('FAIL', '${report.failCount}', PdfColors.red800),
              pw.SizedBox(width: 8),
              _summaryChip('SKIPPED', '${report.skippedCount}', PdfColors.amber800),
              pw.SizedBox(width: 8),
              _summaryChip(
                'NOT SUPPORTED',
                '${report.notSupportedCount}',
                PdfColors.grey700,
              ),
            ],
          ),
          pw.SizedBox(height: 16),
          pw.Text(
            'Test Results',
            style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 6),
          pw.Table(
            border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.6),
            columnWidths: {
              0: const pw.FlexColumnWidth(2.6),
              1: const pw.FlexColumnWidth(1.6),
              2: const pw.FlexColumnWidth(3.5),
            },
            children: [
              pw.TableRow(
                decoration: const pw.BoxDecoration(color: PdfColors.grey200),
                children: [
                  _cell('Test', bold: true),
                  _cell('Status', bold: true),
                  _cell('Details / Notes', bold: true),
                ],
              ),
              for (final r in report.results)
                pw.TableRow(
                  children: [
                    _cell(r.testTitle),
                    _cell('[${r.status.label.toUpperCase()}]', bold: true),
                    _cell([
                      if (r.details.isNotEmpty) r.details,
                      if (r.notes.isNotEmpty) 'Note: ${r.notes}',
                    ].join('\n')),
                  ],
                ),
            ],
          ),
          if (report.testerNotes.trim().isNotEmpty) ...[
            pw.SizedBox(height: 16),
            pw.Text(
              'Tester Notes',
              style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 4),
            pw.Container(
              width: double.infinity,
              padding: const pw.EdgeInsets.all(10),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: PdfColors.grey400, width: 0.6),
                borderRadius: pw.BorderRadius.circular(4),
              ),
              child: pw.Text(
                report.testerNotes,
                style: const pw.TextStyle(fontSize: 10),
              ),
            ),
          ],
          pw.SizedBox(height: 18),
          pw.Container(
            padding: const pw.EdgeInsets.all(10),
            decoration: pw.BoxDecoration(
              color: PdfColors.amber50,
              border: pw.Border.all(color: PdfColors.amber700, width: 0.6),
              borderRadius: pw.BorderRadius.circular(4),
            ),
            child: pw.Text(
              'Disclaimer: Readings and diagnostics are indicative only and are '
              'not intended for medical, legal, or industrial safety use. '
              'Software tests cannot detect every hardware fault.',
              style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey900),
            ),
          ),
        ],
      ),
    );
    return doc.save();
  }

  static pw.TableRow _kvRow(String k, String v) => pw.TableRow(
        children: [_cell(k, bold: true), _cell(v)],
      );

  static pw.Widget _cell(String text, {bool bold = false}) => pw.Padding(
        padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: pw.Text(
          text,
          style: pw.TextStyle(
            fontSize: 9.5,
            fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
          ),
        ),
      );

  static pw.Widget _summaryChip(String label, String value, PdfColor color) =>
      pw.Expanded(
        child: pw.Container(
          padding: const pw.EdgeInsets.all(8),
          decoration: pw.BoxDecoration(
            border: pw.Border.all(color: color, width: 1),
            borderRadius: pw.BorderRadius.circular(4),
          ),
          child: pw.Column(
            children: [
              pw.Text(
                value,
                style: pw.TextStyle(
                  fontSize: 14,
                  fontWeight: pw.FontWeight.bold,
                  color: color,
                ),
              ),
              pw.Text(
                label,
                style: pw.TextStyle(fontSize: 7.5, color: color),
              ),
            ],
          ),
        ),
      );
}
