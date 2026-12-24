import '../../auth/data/session_api.dart';
import '../domain/messages.dart';

typedef _Json = Map<String, dynamic>;

class MessageApi implements MessageRepository {
  MessageApi(this.api);
  final SessionApi api;
  static const path = '/messages';

  static MessageThread _thread(_Json row) => (
    id: row['id'] as String,
    guardian: row['role'] == 'guardian',
    student: row['fullName'] as String,
    subject: row['subject'] as String,
    workspace: row['workspace'] as String,
    email: row['email'] as String?,
  );

  static Message _message(_Json row) => (
    id: row['id'] as String,
    mine: row['mine'] as bool,
    text: row['text'] as String,
    hasImage: row['hasImage'] as bool,
    withdrawn: row['withdrawn'] as bool,
    at: DateTime.parse(row['createdAt'] as String).toLocal(),
  );

  @override
  Future<List<Conversation>> threads() async {
    final data = await api.authenticated(path);
    return [
      for (final row in (data['threads'] as List).cast<_Json>())
        (
          thread: _thread(row),
          last: row['last'] == null ? null : _message(row['last']),
          unread: row['unread'] as int,
        ),
    ];
  }

  @override
  Future<MessagePage> read(String thread, {String? before}) async {
    final data = await api.authenticated(
      '$path/$thread',
      query: before == null ? null : {'before': before},
    );
    return (
      thread: _thread(data['thread']),
      items: (data['items'] as List).cast<_Json>().map(_message).toList(),
      more: data['more'] as bool,
    );
  }

  @override
  Future<void> send(String thread, String text, String? image, String key) =>
      api.authenticated(
        '$path/$thread',
        body: {'key': key, 'text': text, 'image': ?image},
      );

  @override
  Future<void> seen(String thread, String until) =>
      api.authenticated('$path/$thread/seen', body: {'until': until});

  @override
  Future<void> withdraw(String thread, String message) =>
      api.authenticated('$path/$thread/$message/withdraw', body: const {});

  @override
  Future<String> image(String thread, String message) async =>
      (await api.authenticated('$path/$thread/$message/image'))['image'];
}
