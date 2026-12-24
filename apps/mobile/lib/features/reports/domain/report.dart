import 'dart:typed_data';

import '../../classroom/domain/classroom.dart' show WorkStatus;
import '../../learning/domain/learning.dart';

/// Written by the teacher at the end of a lesson. Never part of a file.
typedef Remark = ({DateTime start, String evaluation, String goal});
typedef Completion = ({int done, int total});

class StudentReport {
  const StudentReport(this.record, {this.remarks = const [], this.focus});

  /// Exactly what a linked guardian reads. Files are built only from this.
  final LearnerBoard record;
  // Newest first.
  final List<Remark> remarks;

  /// Focus seconds of each week by month. Null without a student account.
  final Map<DateTime, List<int>>? focus;
}

class MonthReport {
  MonthReport(this.report, DateTime day, this.now)
    : month = DateTime(day.year, day.month);
  final StudentReport report;
  final DateTime month, now;

  DateTime get _end => DateTime(month.year, month.month + 1);
  bool _within(DateTime t) => !t.isBefore(month) && t.isBefore(_end);

  late final summary = LearnerReport(report.record, from: month, until: _end);
  MonthReport get previous =>
      MonthReport(report, DateTime(month.year, month.month - 1), now);

  /// Null when the student has no account, so nothing could be measured.
  List<int>? get focusWeeks => report.focus == null
      ? null
      : report.focus![month] ?? const [0, 0, 0, 0, 0];

  List<Remark> get remarks =>
      report.remarks.where((r) => _within(r.start)).toList();
  List<Homework> get homework =>
      report.record.homework.where((h) => _within(h.due)).toList();

  /// Work that is not due yet counts only once it is completed.
  Completion get completion {
    final counted = homework.where(
      (h) => h.status == WorkStatus.completed || !h.due.isAfter(now),
    );
    return (
      done: counted.where((h) => h.status == WorkStatus.completed).length,
      total: counted.length,
    );
  }
}

int answers(Score v) => v.correct + v.wrong + v.blank;

/// Rounded down, so 100 always means everything. Null without a total.
int? percent(int part, int total) => total == 0 ? null : part * 100 ~/ total;

typedef ReportFile = ({String name, String mime, Uint8List bytes, int? pages});

abstract interface class ReportRepository {
  Future<StudentReport> report(String studentId);
}

abstract interface class FileSaver {
  /// Lets the user choose a place. False when they cancel.
  Future<bool> save(ReportFile file);
}

/// "Işık Öztürk" becomes "Isik-Ozturk", which every file system accepts.
String fileStem(String name) {
  const from = 'çğıöşüâîûÇĞİÖŞÜÂÎÛ', to = 'cgiosuaiuCGIOSUAIU';
  final plain = name.split('').map((char) {
    final i = from.indexOf(char);
    return i < 0 ? char : to[i];
  }).join();
  final stem = plain
      .replaceAll(RegExp('[^A-Za-z0-9]+'), '-')
      .replaceAll(RegExp(r'^-+|-+$'), '');
  return stem.isEmpty ? 'rapor' : stem;
}
