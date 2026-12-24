import 'package:flutter/services.dart' show rootBundle;
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../l10n/app_localizations.dart';
import '../../classroom/presentation/work_types.dart';
import '../../learning/domain/learning.dart';
import '../../learning/presentation/report_tiles.dart' show summaryRows;
import '../../students/domain/student_repository.dart';
import '../domain/report.dart';

/// The embedded font has no emoji or pictures such as a check mark. Leaving them
/// out reads better than an empty box.
String printable(String value) => value.replaceAll(
  RegExp(
    r'[\u{1F000}-\u{1FAFF}\u{2600}-\u{27BF}\u{2B00}-\u{2BFF}\u200D\uFE0F]',
    unicode: true,
  ),
  '',
);

/// The only input is the guardian's view of one period, for either role.
Future<ReportFile> reportPdf(
  AppLocalizations s, {
  required Student student,
  required LearnerReport report,
  required String period,
  required String stem,
  required DateTime created,
}) async {
  final body = pw.Font.ttf(await rootBundle.load('assets/fonts/DMSans.ttf'));
  final display = pw.Font.ttf(
    await rootBundle.load('assets/fonts/Fraunces.ttf'),
  );
  const ink = PdfColor.fromInt(0xFF251F22),
      muted = PdfColor.fromInt(0xFF655E64);
  const mint = PdfColor.fromInt(0xFFBCE6CF),
      edge = PdfColor.fromInt(0xFFE1D9D3);
  final small = pw.TextStyle(font: body, fontSize: 9, color: muted);
  final normal = pw.TextStyle(font: body, fontSize: 11, color: ink);
  final heading = pw.TextStyle(font: display, fontSize: 15, color: ink);

  // A long note may continue on the next page.
  pw.Widget text(String value, pw.TextStyle style) =>
      pw.Text(printable(value), style: style, overflow: pw.TextOverflow.span);
  List<pw.Widget> entry(String title, String detail, [String? note]) => [
    text(title, normal),
    text(detail, small),
    if (note != null) text(note, normal),
    pw.SizedBox(height: 9),
  ];
  List<pw.Widget> section(String title, List<pw.Widget> rows) => [
    if (rows.isNotEmpty) ...[
      pw.SizedBox(height: 10),
      text(title, heading),
      pw.SizedBox(height: 6),
      ...rows,
    ],
  ];

  final document = pw.Document(title: '${student.fullName} · $period');
  document.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(44),
      maxPages: 1000,
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      footer: (context) => pw.Padding(
        padding: const pw.EdgeInsets.only(top: 12),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              '${s.appTitle} · '
              '${DateFormat('d MMMM yyyy', 'tr').format(created)}',
              style: small,
            ),
            pw.Text(
              '${context.pageNumber} / ${context.pagesCount}',
              style: small,
            ),
          ],
        ),
      ),
      build: (_) => [
        pw.Container(
          width: double.infinity,
          padding: const pw.EdgeInsets.all(18),
          decoration: const pw.BoxDecoration(
            color: mint,
            borderRadius: pw.BorderRadius.all(pw.Radius.circular(14)),
          ),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                printable(student.fullName),
                style: pw.TextStyle(
                  font: display,
                  fontFallback: [body],
                  fontSize: 24,
                  color: ink,
                ),
              ),
              pw.SizedBox(height: 4),
              pw.Text(printable('${student.subject} · $period'), style: normal),
            ],
          ),
        ),
        pw.SizedBox(height: 16),
        if (report.isEmpty)
          text(s.learnNoRecords, normal)
        else ...[
          for (final (title, value) in summaryRows(s, report))
            pw.Container(
              width: double.infinity,
              padding: const pw.EdgeInsets.symmetric(vertical: 7),
              decoration: const pw.BoxDecoration(
                border: pw.Border(bottom: pw.BorderSide(color: edge)),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(title, style: small),
                  pw.Text(value, style: normal),
                ],
              ),
            ),
          ...section(s.ddTopics, [
            for (final t in report.topics)
              ...entry(t.topic, '${t.subject} · ${workDate(t.date)}'),
          ]),
          ...section(s.learnShared, [
            for (final n in report.notes)
              ...entry(n.title, workDate(n.date), n.text),
          ]),
          ...section(s.learnFeedback, [
            for (final f in report.feedback)
              ...entry(f.title, workDate(f.date), f.text),
          ]),
        ],
      ],
    ),
  );
  final bytes = await document.save();
  return (
    name: '$stem.pdf',
    mime: 'application/pdf',
    bytes: bytes,
    pages: document.document.pdfPageList.pages.length,
  );
}
