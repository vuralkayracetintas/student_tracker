import 'package:device_calendar_plus/device_calendar_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:home_widget/home_widget.dart';
import 'package:integration_test/integration_test.dart';
import 'package:student_tracker/features/connections/data/home_board.dart';
import 'package:student_tracker/features/connections/data/phone_calendar.dart';
import 'package:student_tracker/features/connections/data/sharing_storage.dart';
import 'package:student_tracker/features/connections/domain/connections.dart';

/// Changes the real calendar. Run only on a throwaway simulator or emulator
/// that already grants the app access to the calendar.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  const store = SharingStorage();
  final phone = DeviceCalendar.instance;
  final now = DateTime.now();
  final start = DateTime(now.year, now.month, now.day, now.hour + 2);
  AgendaLesson lesson(int n) => (
    id: '00000000-0000-4000-8000-00000000000$n',
    start: start.add(Duration(hours: n)),
    end: start.add(Duration(hours: n, minutes: 45)),
    done: false,
    title: 'Matematik',
    person: 'Elif Test',
  );
  final agenda = Agenda(
    lessons: [lesson(1), lesson(2)],
    tasks: [
      (
        title: 'Türev testi',
        due: start.add(const Duration(days: 1)),
        person: 'Elif Test',
      ),
    ],
  );
  Sharing sharing({bool names = false}) => (
    calendar: CalendarMode.own,
    target: null,
    calendarNames: names,
    small: true,
    medium: true,
    widgetNames: names,
  );
  const name = 'Ders Defteri Test';
  Future<List<Event>> events() async {
    final ids = [
      for (final c in await phone.listCalendars())
        if (c.name == name) c.id,
    ];
    if (ids.isEmpty) return const [];
    return phone.listEvents(
      now.subtract(const Duration(days: 1)),
      now.add(const Duration(days: 3)),
      calendarIds: ids,
    );
  }

  testWidgets('lessons follow the choices on the real calendar', (_) async {
    final calendar = PhoneLessonCalendar(store, name: name);
    expect(await calendar.allowed(), isTrue, reason: 'Grant access first');
    await calendar.clear();
    await calendar.show(null, calendarEntries(agenda, sharing(names: true)));
    var found = await events();
    expect(found.map((e) => e.title).toSet(), {'Matematik · Elif Test'});
    expect(found.map((e) => e.startDate), [lesson(1).start, lesson(2).start]);
    final kept = found.map((e) => e.eventId).toList();
    await calendar.show(null, calendarEntries(agenda, sharing(names: true)));
    expect((await events()).map((e) => e.eventId), kept);
    // Hidden names, and one lesson was cancelled.
    await calendar.show(
      null,
      calendarEntries(Agenda(lessons: [lesson(2)]), sharing()),
    );
    found = await events();
    expect(found.single.title, 'Matematik');
    expect(found.single.description, isNot(contains('Elif')));
    await calendar.clear();
    expect((await phone.listCalendars()).where((c) => c.name == name), isEmpty);
  });

  testWidgets('the board reaches the storage of the widgets', (_) async {
    final home = DeviceHomeBoard();
    await home.show(widgetBoard(agenda, sharing(names: true), now));
    expect(
      await HomeWidget.getWidgetData<String>(DeviceHomeBoard.key),
      contains('Elif'),
    );
    await home.show(null);
    expect(await HomeWidget.getWidgetData<String>(DeviceHomeBoard.key), isNull);
    await home.show(widgetBoard(agenda, sharing(), now));
    expect(
      await HomeWidget.getWidgetData<String>(DeviceHomeBoard.key),
      isNot(contains('Elif')),
    );
  });
}
