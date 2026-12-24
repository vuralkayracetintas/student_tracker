import '../../auth/data/session_api.dart';
import '../domain/notifications.dart';

typedef _Json = Map<String, dynamic>;

class NotificationApi implements NotificationRepository {
  NotificationApi(this.api);
  final SessionApi api;
  static const path = '/notifications';

  static DateTime _time(dynamic value) => DateTime.parse(value).toLocal();

  @override
  Stream<void> get changes =>
      api.changes.where((changed) => !changed.startsWith(path));

  @override
  Future<AlertFeed> feed() async {
    final data = await api.authenticated(path);
    final settings = data['settings'] as _Json;
    final kinds = AlertKind.values.asNameMap();
    return AlertFeed(
      data['now'],
      (
        lessonLead: settings['lessonLead'],
        homeworkLead: settings['homeworkLead'],
        payments: settings['payments'],
        requests: settings['requests'],
        quietStart: settings['quietStart'],
        quietEnd: settings['quietEnd'],
      ),
      items: [
        for (final row in (data['items'] as List).cast<_Json>())
          // An older app skips news it does not know.
          if (kinds[row['kind']] case final kind?)
            (
              kind: kind,
              at: _time(row['at']),
              person: row['person'],
              title: row['title'],
              when: row['when'] == null ? null : _time(row['when']),
              late: row['late'],
              target: row['target'],
              unread: row['unread'],
            ),
      ],
      reminders: [
        for (final row in (data['reminders'] as List).cast<_Json>())
          if (kinds[row['kind']] case final kind?)
            (
              kind: kind,
              at: _time(row['at']),
              title: row['title'],
              when: _time(row['when']),
            ),
      ],
    );
  }

  @override
  Future<void> save(AlertSettings settings) async {
    await api.authenticated(
      '$path/settings',
      body: {
        'lessonLead': settings.lessonLead,
        'homeworkLead': settings.homeworkLead,
        'payments': settings.payments,
        'requests': settings.requests,
        'quietStart': settings.quietStart,
        'quietEnd': settings.quietEnd,
      },
    );
  }

  @override
  Future<void> read(String until) async {
    await api.authenticated('$path/read', body: {'until': until});
  }
}
