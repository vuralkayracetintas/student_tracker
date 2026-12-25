/// All times are in the time zone of the device.
typedef AgendaLesson = ({
  String id,
  DateTime start,
  DateTime end,
  bool done,
  String title,
  String person,
});
typedef AgendaTask = ({String title, DateTime due, String person});

class Agenda {
  const Agenda({this.lessons = const [], this.tasks = const []});
  final List<AgendaLesson> lessons;
  final List<AgendaTask> tasks;

  /// The running lesson, otherwise the next one.
  AgendaLesson? next(DateTime now) =>
      lessons.where((l) => !l.done && l.end.isAfter(now)).firstOrNull;
}

enum CalendarMode {
  off,

  /// A calendar of its own, made by the app.
  own,

  /// An existing calendar of an account on the phone, such as Google.
  account,
}

typedef PhoneCalendar = ({String id, String name, String account});

/// Kept on this device for each account, area and role.
typedef Sharing = ({
  CalendarMode calendar,
  PhoneCalendar? target,
  bool calendarNames,
  bool small,
  bool medium,
  bool widgetNames,
});

/// Names of students leave the app only after the user asks for it.
const Sharing defaultSharing = (
  calendar: CalendarMode.off,
  target: null,
  calendarNames: false,
  small: true,
  medium: true,
  widgetNames: false,
);

/// The lesson id finds the event again, everything else is what others can read.
typedef CalendarEntry = ({
  String lesson,
  String title,
  DateTime start,
  DateTime end,
});

List<CalendarEntry> calendarEntries(Agenda agenda, Sharing sharing) => [
  for (final l in agenda.lessons)
    (
      lesson: l.id,
      title: sharing.calendarNames ? '${l.title} · ${l.person}' : l.title,
      start: l.start,
      end: l.end,
    ),
];

/// The widget shows nothing after this many days without an update.
const boardDays = 7;

/// What a widget can read. A person is null when names are hidden, so the
/// widget has nothing to hide by itself.
typedef BoardLesson = ({
  DateTime start,
  DateTime end,
  String title,
  String? person,
});
typedef BoardTask = ({String title, DateTime due, String? person});

class Board {
  const Board({
    required this.until,
    required this.small,
    required this.medium,
    this.lessons = const [],
    this.tasks = const [],
  });
  final DateTime until;
  final bool small, medium;
  final List<BoardLesson> lessons;
  final List<BoardTask> tasks;
}

Board widgetBoard(Agenda agenda, Sharing sharing, DateTime now) {
  final until = DateTime(now.year, now.month, now.day + boardDays);
  String? shown(String person) => sharing.widgetNames ? person : null;
  return Board(
    until: until,
    small: sharing.small,
    medium: sharing.medium,
    lessons: [
      if (sharing.small || sharing.medium)
        for (final l in agenda.lessons)
          if (!l.done && l.end.isAfter(now) && l.start.isBefore(until))
            (
              start: l.start,
              end: l.end,
              title: l.title,
              person: shown(l.person),
            ),
    ],
    tasks: [
      if (sharing.medium)
        for (final t in agenda.tasks.take(3))
          (title: t.title, due: t.due, person: shown(t.person)),
    ],
  );
}

abstract interface class AgendaRepository {
  /// Fires after any record was changed from this device.
  Stream<void> get changes;
  Future<Agenda> agenda();
}

abstract interface class SharingStore {
  Future<Sharing> read(String owner);
  Future<void> write(String owner, Sharing sharing);

  /// Whose lessons are on the calendar and the widget right now.
  Future<String?> holder();
  Future<void> hold(String? owner);
}

/// The chosen calendar was deleted or can no longer be changed.
class CalendarGone implements Exception {
  const CalendarGone();
}

abstract interface class LessonCalendar {
  Future<bool> allowed();

  /// Asks the user once. Later calls only return the stored answer.
  Future<bool> request();
  Future<void> openSettings();

  /// Calendars of the phone that accept new events.
  Future<List<PhoneCalendar>> calendars();

  /// Makes the lessons in the calendar match [entries]. Null uses the own one.
  Future<void> show(PhoneCalendar? target, List<CalendarEntry> entries);

  /// Removes every lesson that this app wrote.
  Future<void> clear();
}

abstract interface class HomeBoard {
  /// Null removes everything, for example after signing out.
  Future<void> show(Board? board);
}

/// What the feature needs from the outside.
typedef Connections = ({
  AgendaRepository agenda,
  SharingStore store,
  LessonCalendar calendar,
  HomeBoard home,
});
