import 'package:device_calendar_plus/device_calendar_plus.dart';

import '../domain/connections.dart';

/// The calendar that holds the lessons, and whether the app made it.
typedef CalendarMark = ({String id, bool own});

abstract interface class CalendarMarkStore {
  Future<CalendarMark?> readMark();
  Future<void> writeMark(CalendarMark? mark);
}

/// Writes the lessons to a calendar of the phone.
///
/// Each event carries the id of its lesson in the description. That way the
/// app finds its own events again after a crash or a new installation, and
/// never changes an event of the user.
class PhoneLessonCalendar implements LessonCalendar {
  PhoneLessonCalendar(this._marks, {required this.name, DeviceCalendar? device})
    : _device = device ?? DeviceCalendar.instance;
  final CalendarMarkStore _marks;
  final DeviceCalendar _device;

  /// The title of the own calendar.
  final String name;

  static const _prefix = 'dersdefteri:';
  static final _reference = RegExp('$_prefix([0-9a-f-]{36})');
  // iOS reads at most four years at once.
  static const _reach = Duration(days: 700);

  @override
  Future<bool> allowed() async =>
      await _device.hasPermissions() == CalendarPermissionStatus.granted;
  @override
  Future<bool> request() async =>
      await _device.requestPermissions() == CalendarPermissionStatus.granted;
  @override
  Future<void> openSettings() => _device.openAppSettings();

  Future<List<Calendar>> _writable() async => [
    for (final c in await _device.listCalendars())
      if (!c.readOnly) c,
  ];

  @override
  Future<List<PhoneCalendar>> calendars() async {
    final mark = await _marks.readMark();
    return [
      for (final c in await _writable())
        if (mark == null || !mark.own || mark.id != c.id)
          (id: c.id, name: c.name, account: c.accountName ?? ''),
    ];
  }

  Future<List<Event>> _events(String calendarId) {
    final now = DateTime.now();
    return _device.listEvents(
      now.subtract(_reach),
      now.add(_reach),
      calendarIds: [calendarId],
    );
  }

  static String? _lesson(Event event) =>
      _reference.firstMatch(event.description ?? '')?.group(1);

  static int _second(DateTime time) => time.millisecondsSinceEpoch ~/ 1000;

  /// The own calendar of an earlier installation is used again.
  Future<String> _own(List<Calendar> calendars, CalendarMark? mark) async {
    if (mark != null && calendars.any((c) => c.id == mark.id)) return mark.id;
    for (final c in calendars.where((c) => c.name == name)) {
      if ((await _events(c.id)).any((e) => _lesson(e) != null)) return c.id;
    }
    return _device.createCalendar(name: name, colorHex: '#B589DF');
  }

  @override
  Future<void> show(PhoneCalendar? target, List<CalendarEntry> entries) async {
    var mark = await _marks.readMark();
    if (mark != null &&
        (mark.own != (target == null) ||
            target != null && mark.id != target.id)) {
      await clear();
      mark = null;
    }
    final calendars = await _writable();
    if (target != null && !calendars.any((c) => c.id == target.id)) {
      throw const CalendarGone();
    }
    final id = target?.id ?? await _own(calendars, mark);
    // Remembered before the first event, so that nothing is left behind.
    await _marks.writeMark((id: id, own: target == null));
    final missing = {for (final e in entries) e.lesson: e};
    for (final event in await _events(id)) {
      final lesson = _lesson(event);
      if (lesson == null) continue;
      final entry = missing[lesson];
      if (entry != null &&
          event.title == entry.title &&
          _second(event.startDate) == _second(entry.start) &&
          _second(event.endDate) == _second(entry.end)) {
        missing.remove(lesson);
      } else {
        await _device.deleteEvent(instanceId: event.instanceId);
      }
    }
    for (final entry in missing.values) {
      await _device.createEvent(
        calendarId: id,
        title: entry.title,
        startDate: entry.start,
        endDate: entry.end,
        description: '$name\n$_prefix${entry.lesson}',
      );
    }
  }

  @override
  Future<void> clear() async {
    final mark = await _marks.readMark();
    if (mark == null) return;
    if ((await _device.listCalendars()).any((c) => c.id == mark.id)) {
      var foreign = false;
      for (final event in await _events(mark.id)) {
        if (_lesson(event) == null) {
          foreign = true;
        } else {
          await _device.deleteEvent(instanceId: event.instanceId);
        }
      }
      // An event that the user added keeps the calendar.
      if (mark.own && !foreign) await _device.deleteCalendar(mark.id);
    }
    await _marks.writeMark(null);
  }
}
