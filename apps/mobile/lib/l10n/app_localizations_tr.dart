// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'Ders Defteri';

  @override
  String get hello => 'Merhaba';

  @override
  String helloTeacher(String teacher) {
    return 'Merhaba, $teacher';
  }

  @override
  String get notifications => 'Bildirimler';

  @override
  String get dayTitle => 'Bugün\nneler var?';

  @override
  String dayLabel(DateTime day) {
    final intl.DateFormat dayDateFormat = intl.DateFormat.MMMMd(localeName);
    final String dayString = dayDateFormat.format(day);

    return '$dayString';
  }

  @override
  String get loading => 'Program yükleniyor…';

  @override
  String get loadFailed => 'Program yüklenemedi.';

  @override
  String get retry => 'Yeniden dene';

  @override
  String get noLessons => 'Bugün planlanmış ders yok.';

  @override
  String get noMoreLessons => 'Bugün başka ders yok.';

  @override
  String get todaysSchedule => 'Bugünkü program';

  @override
  String lessonCount(int count) {
    return '$count ders';
  }

  @override
  String get students => 'Öğrenciler';

  @override
  String get weeklyLessons => 'Haftalık ders';

  @override
  String get nextLesson => 'Sıradaki ders';

  @override
  String lessonTitle(DateTime time, String participant) {
    final intl.DateFormat timeDateFormat = intl.DateFormat('HH.mm', localeName);
    final String timeString = timeDateFormat.format(time);

    return '$timeString · $participant';
  }

  @override
  String lessonDetails(String subject, String topic) {
    return '$subject  ·  $topic';
  }

  @override
  String get home => 'Ana sayfa';

  @override
  String get add => 'Ekle';

  @override
  String get calendar => 'Takvim';

  @override
  String get wallet => 'Cüzdan';
}
