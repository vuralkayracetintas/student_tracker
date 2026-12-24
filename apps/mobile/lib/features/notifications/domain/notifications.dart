enum AlertKind {
  lesson,
  due,
  request,
  offer,
  accepted,
  rejected,
  assigned,
  handedIn,
  reviewed,
  overdue,
  message,
}

/// All times are in the time zone of the device.
/// late counts the days of an overdue debt on the calendar of the workspace.
typedef Alert = ({
  AlertKind kind,
  DateTime at,
  String person,
  String title,
  DateTime? when,
  int? late,
  String target,
  bool unread,
});

/// Shown later by the device. It can appear on a lock screen and names nobody.
typedef Reminder = ({AlertKind kind, DateTime at, String title, DateTime when});

/// Null leads and quiet hours are off. All values are minutes.
typedef AlertSettings = ({
  int? lessonLead,
  int? homeworkLead,
  bool payments,
  bool requests,
  int? quietStart,
  int? quietEnd,
});

const lessonLeads = [5, 15, 30, 60, 1440];
const homeworkLeads = [180, 1440, 2880];

class AlertFeed {
  const AlertFeed(
    this.now,
    this.settings, {
    this.items = const [],
    this.reminders = const [],
  });

  /// The server time of the list, sent back when it is marked as read.
  final String now;
  final AlertSettings settings;
  final List<Alert> items;
  final List<Reminder> reminders;
  bool get unread => items.any((item) => item.unread);

  AlertFeed get seen => AlertFeed(
    now,
    settings,
    reminders: reminders,
    items: [
      for (final i in items)
        (
          kind: i.kind,
          at: i.at,
          person: i.person,
          title: i.title,
          when: i.when,
          late: i.late,
          target: i.target,
          unread: false,
        ),
    ],
  );
}

/// The start belongs to the quiet hours, the end does not. They may pass midnight.
bool isQuiet(AlertSettings settings, DateTime time) {
  final (start, end) = (settings.quietStart, settings.quietEnd);
  if (start == null || end == null) return false;
  final minute = time.hour * 60 + time.minute;
  return start < end
      ? minute >= start && minute < end
      : minute >= start || minute < end;
}

/// Reminders in quiet hours are dropped, not moved. The list still shows them.
List<Reminder> audible(AlertFeed feed, DateTime now) => [
  for (final item in feed.reminders)
    if (item.at.isAfter(now) && !isQuiet(feed.settings, item.at)) item,
];

abstract interface class NotificationRepository {
  /// Fires after any other record was changed from this device.
  Stream<void> get changes;
  Future<AlertFeed> feed();
  Future<void> save(AlertSettings settings);
  Future<void> read(String until);
}

typedef DeviceNote = ({String title, String body, DateTime at});

abstract interface class ReminderDevice {
  Future<bool> allowed();

  /// Asks the user once. Later calls only return the stored answer.
  Future<bool> request();

  /// Replaces every planned reminder.
  Future<void> plan(List<DeviceNote> notes);

  /// Removes planned and already shown reminders.
  Future<void> clear();
}
