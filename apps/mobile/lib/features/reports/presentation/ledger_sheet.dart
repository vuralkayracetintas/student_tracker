import 'dart:convert';

import 'package:archive/archive.dart';

import '../../../l10n/app_localizations.dart';
import '../../finance/domain/finance.dart';
import '../../finance/presentation/statement_view.dart' show methodLabels;
import '../domain/report.dart';

/// D78. Debts and payments of one student, for the teacher only. Voided entries
/// are left out, so the columns add up to the balance. Expenses stay on the
/// device and are never passed in.
ReportFile ledgerSheet(AppLocalizations s, Statement statement) {
  final lines = statement.lines.reversed.where((l) => !l.voided).toList();
  bool paid(LedgerLine l) => l.kind == LineKind.payment;
  int sum(bool payments) => lines
      .where((l) => paid(l) == payments)
      .fold(0, (total, l) => total + l.amount);
  final methods = methodLabels(s);
  return _workbook(
    '${fileStem(statement.student.fullName)}-odemeler.xlsx',
    s.repLedger,
    [
      [_text(statement.student.fullName, bold: true)],
      [],
      [
        for (final title in [
          s.repDate,
          s.repKind,
          s.repDetail,
          s.repDebt,
          s.repPaid,
          s.repCredits,
          s.repMethod,
          s.repNote,
        ])
          _text(title, bold: true),
      ],
      for (final l in lines)
        [
          _date(l.day),
          _text(switch (l.kind) {
            LineKind.lesson => s.repLesson,
            LineKind.package => s.finPackage,
            LineKind.period => s.finAddPeriod,
            LineKind.payment => s.finPayment,
          }),
          _text(l.title),
          paid(l) || l.amount == 0 ? _blank : _money(l.amount),
          paid(l) ? _money(l.amount) : _blank,
          l.credits == 0 ? _blank : _number('${l.credits}'),
          _text(methods[l.method] ?? ''),
          _text(l.note),
        ],
      [],
      [
        _text(s.repTotal, bold: true),
        _blank,
        _blank,
        _money(sum(false)),
        _money(sum(true)),
        _number('${statement.credits}'),
      ],
      [
        _text(statement.balance < 0 ? s.finAdvance : s.finBalance, bold: true),
        _blank,
        _blank,
        _money(statement.balance.abs()),
      ],
    ],
  );
}

typedef _Cell = String Function(String at);

String _blank(String at) => '';
// Inline text is never read as a formula, whatever it starts with.
_Cell _text(String value, {bool bold = false}) => value.isEmpty
    ? _blank
    : (at) =>
          '<c r="$at" t="inlineStr"${bold ? ' s="1"' : ''}>'
          '<is><t xml:space="preserve">${_escape(value)}</t></is></c>';
_Cell _number(String value, [int style = 0]) =>
    (at) => '<c r="$at" s="$style"><v>$value</v></c>';
_Cell _money(int kurus) =>
    _number('${kurus ~/ 100}.${'${kurus % 100}'.padLeft(2, '0')}', 2);
_Cell _date(DateTime day) => _number(
  '${DateTime.utc(day.year, day.month, day.day).difference(DateTime.utc(1899, 12, 30)).inDays}',
  3,
);

/// Also drops characters that XML 1.0 forbids.
String _escape(String value) => const HtmlEscape(HtmlEscapeMode.element)
    .convert(
      value.replaceAll(
        RegExp('[\u0000-\u0008\u000B\u000C\u000E-\u001F\uFFFE\uFFFF]'),
        '',
      ),
    );

ReportFile _workbook(String name, String sheet, List<List<_Cell>> rows) {
  const xml = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>';
  const main = 'http://schemas.openxmlformats.org/spreadsheetml/2006/main';
  const rel =
      'http://schemas.openxmlformats.org/officeDocument/2006/relationships';
  const package = 'http://schemas.openxmlformats.org/package/2006';
  const type = 'application/vnd.openxmlformats-officedocument.spreadsheetml';
  final cells = StringBuffer();
  for (final (r, row) in rows.indexed) {
    cells.write('<row r="${r + 1}">');
    for (final (i, cell) in row.indexed) {
      cells.write(cell('${String.fromCharCode(65 + i)}${r + 1}'));
    }
    cells.write('</row>');
  }
  final files = {
    '[Content_Types].xml':
        '<Types xmlns="$package/content-types">'
        '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
        '<Override PartName="/xl/workbook.xml" ContentType="$type.sheet.main+xml"/>'
        '<Override PartName="/xl/worksheets/sheet1.xml" ContentType="$type.worksheet+xml"/>'
        '<Override PartName="/xl/styles.xml" ContentType="$type.styles+xml"/>'
        '</Types>',
    '_rels/.rels':
        '<Relationships xmlns="$package/relationships">'
        '<Relationship Id="rId1" Type="$rel/officeDocument" Target="xl/workbook.xml"/>'
        '</Relationships>',
    'xl/workbook.xml':
        '<workbook xmlns="$main" xmlns:r="$rel"><sheets>'
        '<sheet name="${_escape(sheet)}" sheetId="1" r:id="rId1"/>'
        '</sheets></workbook>',
    'xl/_rels/workbook.xml.rels':
        '<Relationships xmlns="$package/relationships">'
        '<Relationship Id="rId1" Type="$rel/worksheet" Target="worksheets/sheet1.xml"/>'
        '<Relationship Id="rId2" Type="$rel/styles" Target="styles.xml"/>'
        '</Relationships>',
    // Styles: 0 plain, 1 bold, 2 money, 3 date.
    'xl/styles.xml':
        '<styleSheet xmlns="$main">'
        '<numFmts count="1"><numFmt numFmtId="164" formatCode="dd\\.mm\\.yyyy"/></numFmts>'
        '<fonts count="2"><font><sz val="11"/><name val="Calibri"/></font>'
        '<font><b/><sz val="11"/><name val="Calibri"/></font></fonts>'
        '<fills count="2"><fill><patternFill patternType="none"/></fill>'
        '<fill><patternFill patternType="gray125"/></fill></fills>'
        '<borders count="1"><border><left/><right/><top/><bottom/><diagonal/></border></borders>'
        '<cellStyleXfs count="1"><xf numFmtId="0" fontId="0" fillId="0" borderId="0"/></cellStyleXfs>'
        '<cellXfs count="4">'
        '<xf numFmtId="0" fontId="0" fillId="0" borderId="0" xfId="0"/>'
        '<xf numFmtId="0" fontId="1" fillId="0" borderId="0" xfId="0" applyFont="1"/>'
        '<xf numFmtId="4" fontId="0" fillId="0" borderId="0" xfId="0" applyNumberFormat="1"/>'
        '<xf numFmtId="164" fontId="0" fillId="0" borderId="0" xfId="0" applyNumberFormat="1"/>'
        '</cellXfs></styleSheet>',
    'xl/worksheets/sheet1.xml':
        '<worksheet xmlns="$main"><cols>'
        '<col min="1" max="2" width="16" customWidth="1"/>'
        '<col min="3" max="3" width="32" customWidth="1"/>'
        '<col min="4" max="7" width="16" customWidth="1"/>'
        '<col min="8" max="8" width="32" customWidth="1"/>'
        '</cols><sheetData>$cells</sheetData></worksheet>',
  };
  final archive = Archive();
  files.forEach(
    (path, content) => archive.addFile(ArchiveFile.string(path, xml + content)),
  );
  return (
    name: name,
    mime: '$type.sheet',
    bytes: ZipEncoder().encodeBytes(archive),
    pages: null,
  );
}
