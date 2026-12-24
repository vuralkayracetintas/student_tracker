import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../../auth/domain/session_repository.dart';
import '../domain/messages.dart';

class ChatState {
  const ChatState({
    this.thread,
    this.items = const [],
    this.more = false,
    this.busy = false,
    this.failure,
    this.pictures = const {},
  });

  /// Null until the conversation was read, and after the access ended.
  final MessageThread? thread;
  final List<Message> items;
  final bool more, busy;
  final Failure? failure;

  /// Opened images by message.
  final Map<String, String> pictures;

  ChatState copy({
    MessageThread? thread,
    List<Message>? items,
    bool? more,
    bool busy = false,
    Failure? failure,
    Map<String, String>? pictures,
  }) => ChatState(
    thread: thread ?? this.thread,
    items: items ?? this.items,
    more: more ?? this.more,
    busy: busy,
    failure: failure,
    pictures: pictures ?? this.pictures,
  );
}

class ChatCubit extends Cubit<ChatState> {
  ChatCubit(this.repository, this.id) : super(const ChatState(busy: true)) {
    _guard(_latest);
  }
  final MessageRepository repository;
  final String id;

  // An answer that was requested before a change must not undo it on screen.
  int _changes = 0;
  bool _polling = false;
  String? _seen;
  ({String text, String? image, String key})? _unsent;

  Future<void> _latest() async {
    final started = _changes;
    final page = await repository.read(id);
    if (isClosed || started != _changes) return;
    final known = page.items.isEmpty
        ? -1
        : state.items.indexWhere((m) => m.id == page.items.first.id);
    emit(
      state.copy(
        thread: page.thread,
        // Keep older pages that are already on the screen when they connect.
        items: [if (known > 0) ...state.items.take(known), ...page.items],
        more: known > 0 ? state.more : page.more,
        busy: state.busy,
        failure: state.failure,
        // The other side may have withdrawn an opened image.
        pictures: {...state.pictures}
          ..removeWhere(
            (id, _) => page.items.any((m) => m.id == id && m.withdrawn),
          ),
      ),
    );
    await _markSeen(page.items);
  }

  Future<void> _markSeen(List<Message> items) async {
    final newest = items.where((m) => !m.mine && !m.withdrawn).lastOrNull?.id;
    if (newest == null || newest == _seen) return;
    _seen = newest;
    try {
      await repository.seen(id, newest);
    } catch (_) {
      _seen = null; // The next look tries again.
    }
  }

  /// Runs one visible action. Returns whether it succeeded.
  Future<bool> _guard(Future<void> Function() action) async {
    try {
      await action();
      if (!isClosed) emit(state.copy(failure: state.failure));
      return true;
    } catch (e) {
      _fail(e);
      return false;
    }
  }

  void _fail(Object error) {
    if (isClosed) return;
    final failure = error is Failure ? error : Failure.unavailable;
    final lost = const [
      Failure.expired,
      Failure.forbidden,
      Failure.notFound,
    ].contains(failure);
    emit(lost ? ChatState(failure: failure) : state.copy(failure: failure));
  }

  Future<bool> _act(Future<void> Function() action) async {
    if (isClosed || state.busy) return false;
    emit(state.copy(busy: true));
    return _guard(action);
  }

  Future<void> load() => _act(_latest);

  /// A quiet look for new messages. Only a lost access is worth a word.
  Future<void> poll() async {
    if (isClosed || _polling || state.busy || state.thread == null) return;
    _polling = true;
    try {
      await _latest();
    } catch (e) {
      if (const [
        Failure.expired,
        Failure.forbidden,
        Failure.notFound,
      ].contains(e)) {
        _fail(e);
      }
    } finally {
      _polling = false;
    }
  }

  Future<void> older() => _act(() async {
    final first = state.items.firstOrNull;
    if (first == null || !state.more) return;
    final page = await repository.read(id, before: first.id);
    // The list may have been replaced by a much newer page meanwhile.
    if (isClosed || state.items.firstOrNull?.id != first.id) return;
    emit(
      state.copy(
        items: [...page.items, ...state.items],
        more: page.more,
        busy: true,
      ),
    );
  });

  /// Returns whether the server stored the message. Repeating the same content
  /// after a lost answer keeps its key, so it cannot arrive twice.
  Future<bool> send(String text, String? image) async {
    final old = _unsent;
    final message = old != null && old.text == text && old.image == image
        ? old
        : (text: text, image: image, key: const Uuid().v4());
    var stored = false;
    await _act(() async {
      _unsent = message;
      await repository.send(id, text, image, message.key);
      stored = true;
      _unsent = null;
      _changes++;
      await _latest();
    });
    return stored;
  }

  void _erase(String message) {
    if (isClosed) return;
    emit(
      state.copy(
        busy: state.busy,
        pictures: {...state.pictures}..remove(message),
        items: [
          for (final m in state.items)
            if (m.id == message)
              (
                id: m.id,
                mine: m.mine,
                text: '',
                hasImage: false,
                withdrawn: true,
                at: m.at,
              )
            else
              m,
        ],
      ),
    );
  }

  Future<void> withdraw(Message message) => _act(() async {
    await repository.withdraw(id, message.id);
    _changes++;
    if (isClosed) return;
    _erase(message.id);
  });

  Future<void> open(Message message) => _act(() async {
    final String image;
    try {
      image = await repository.image(id, message.id);
    } on Failure catch (e) {
      if (e != Failure.notFound) rethrow;
      // Either the chat is closed, which this read tells, or only this message
      // was withdrawn meanwhile.
      await _latest();
      _erase(message.id);
      return;
    }
    // A look at the same time may already have shown it as withdrawn.
    if (isClosed || !state.items.any((m) => m.id == message.id && m.hasImage)) {
      return;
    }
    emit(
      state.copy(busy: true, pictures: {...state.pictures, message.id: image}),
    );
  });
}
