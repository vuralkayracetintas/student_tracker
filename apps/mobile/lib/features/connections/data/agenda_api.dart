import '../../auth/data/session_api.dart';
import '../domain/connections.dart';

typedef _Json = Map<String, dynamic>;

class AgendaApi implements AgendaRepository {
  AgendaApi(this.api);
  final SessionApi api;

  static DateTime _time(dynamic value) => DateTime.parse(value).toLocal();

  @override
  Stream<void> get changes => api.changes;

  @override
  Future<Agenda> agenda() async {
    final data = await api.authenticated('/agenda');
    return Agenda(
      lessons: [
        for (final row in (data['lessons'] as List).cast<_Json>())
          (
            id: row['id'],
            start: _time(row['startsAt']),
            end: _time(row['endsAt']),
            done: row['done'],
            title: row['title'],
            person: row['person'],
          ),
      ],
      tasks: [
        for (final row in (data['tasks'] as List).cast<_Json>())
          (
            title: row['title'],
            due: _time(row['dueAt']),
            person: row['person'],
          ),
      ],
    );
  }
}
