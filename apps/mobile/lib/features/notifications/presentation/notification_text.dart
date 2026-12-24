import 'package:intl/intl.dart';

import '../../../l10n/app_localizations.dart';
import '../domain/notifications.dart';

/// 15 dakika, 1 saat or 1 gün.
String spanText(AppLocalizations s, int minutes) => switch (minutes) {
  < 60 => s.alertMinutes(minutes),
  < 1440 => s.alertHours((minutes / 60).round()),
  _ => s.alertDays((minutes / 1440).round()),
};

String clockText(int minutes) => DateFormat(
  'HH.mm',
  'tr',
).format(DateTime(2000, 1, 1, minutes ~/ 60, minutes % 60));

bool _sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// The clock time, with the date when it is not the given day.
String timeText(DateTime time, DateTime day) => DateFormat(
  _sameDay(time, day) ? 'HH.mm' : 'd MMMM HH.mm',
  'tr',
).format(time);

bool isToday(Alert item, DateTime now) =>
    item.late == null ? _sameDay(item.at, now) : item.late == 0;

DeviceNote deviceNote(AppLocalizations s, Reminder item) {
  final left = spanText(s, item.when.difference(item.at).inMinutes);
  return (
    title: item.kind == AlertKind.lesson
        ? s.alertLessonLeft(left)
        : s.alertDueLeft(left),
    body: '${item.title} · ${timeText(item.when, item.at)}',
    at: item.at,
  );
}

String alertTitle(AppLocalizations s, Alert item, DateTime now) {
  String left() {
    final seconds = item.when!.difference(now).inSeconds;
    return spanText(s, (seconds / 60).ceil());
  }

  final ahead = item.when?.isAfter(now) ?? false;
  return switch (item.kind) {
    AlertKind.lesson => ahead ? s.alertLessonLeft(left()) : s.alertLessonNow,
    AlertKind.due => ahead ? s.alertDueLeft(left()) : s.alertDueNow,
    AlertKind.request => s.alertRequest,
    AlertKind.offer => s.alertOffer,
    AlertKind.accepted => s.alertAccepted,
    AlertKind.rejected => s.alertRejected,
    AlertKind.assigned => s.alertAssigned,
    AlertKind.handedIn => s.alertHandedIn,
    AlertKind.reviewed => s.alertReviewed,
    AlertKind.overdue => s.alertOverdue,
    AlertKind.message => s.alertMessage,
  };
}

/// [named] is false for a student, who only sees their own news.
String alertDetail(
  AppLocalizations s,
  Alert item,
  DateTime now, {
  required bool named,
}) => [
  if (named) item.person,
  if (item.title.isNotEmpty) item.title,
  if (item.late case final days?)
    lateText(s, days)
  else if (item.when case final time?)
    timeText(time, now),
].join(' · ');

String lateText(AppLocalizations s, int days) =>
    days == 0 ? s.finLateToday : s.finLate(days);
