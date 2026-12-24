import '../../auth/data/session_api.dart';
import '../domain/summary.dart';

class SummaryApi implements SummaryRepository {
  SummaryApi(this.api);
  final SessionApi api;

  @override
  Future<LessonSummary> read(String lessonId) async {
    final row = await api.authenticated(_path(lessonId));
    return LessonSummary(
      name: row['fullName'],
      subject: row['subject'],
      start: DateTime.parse(row['startsAt']).toLocal(),
      plus: row['plus'],
      version: row['version'],
      evaluation: row['evaluation'],
      practice: row['practice'],
      audience: Audience.values.asNameMap()[row['visibility']],
    );
  }

  @override
  Future<void> draft(String lessonId, LessonSummary value, String key) =>
      _write(lessonId, key, 'draft', value.version, _text(value));

  @override
  Future<void> share(
    String lessonId,
    LessonSummary value,
    Audience audience,
    String key,
  ) => _write(lessonId, key, 'share', value.version, {
    ..._text(value),
    'visibility': audience.name,
  });

  @override
  Future<void> revoke(String lessonId, int version, String key) =>
      _write(lessonId, key, 'revoke', version);

  static String _path(String lessonId) => '/lessons/$lessonId/summary';
  static Map<String, Object> _text(LessonSummary value) => {
    'evaluation': value.evaluation,
    'practice': value.practice,
  };

  Future<void> _write(
    String lessonId,
    String key,
    String action,
    int version, [
    Map<String, Object> fields = const {},
  ]) => api.authenticated(
    _path(lessonId),
    body: {'key': key, 'action': action, 'version': version, ...fields},
  );
}
