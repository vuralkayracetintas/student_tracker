/// One conversation between the teacher and the account of one link.
typedef MessageThread = ({
  String id,

  /// True when the teacher writes to a guardian, false for the student.
  bool guardian,
  String student,
  String subject,
  String workspace,

  /// The linked account. Known only to the teacher.
  String? email,
});

typedef Message = ({
  String id,
  bool mine,
  String text,
  bool hasImage,
  bool withdrawn,
  DateTime at,
});

typedef Conversation = ({MessageThread thread, Message? last, int unread});

/// Items are oldest first. [more] tells that older ones exist.
typedef MessagePage = ({MessageThread thread, List<Message> items, bool more});

abstract interface class MessageRepository {
  Future<List<Conversation>> threads();
  Future<MessagePage> read(String thread, {String? before});

  /// Repeating a [key] never sends twice.
  Future<void> send(String thread, String text, String? image, String key);
  Future<void> seen(String thread, String until);
  Future<void> withdraw(String thread, String message);
  Future<String> image(String thread, String message);
}
