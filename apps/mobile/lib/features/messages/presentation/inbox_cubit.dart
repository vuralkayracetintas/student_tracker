import 'package:flutter_bloc/flutter_bloc.dart';

import '../../auth/domain/session_repository.dart';
import '../domain/messages.dart';

typedef InboxState = ({bool busy, List<Conversation>? items, Failure? failure});

class InboxCubit extends Cubit<InboxState> {
  InboxCubit(this.repository)
    : super((busy: true, items: null, failure: null)) {
    _read();
  }
  final MessageRepository repository;

  Future<void> load() async {
    if (isClosed || state.busy) return;
    emit((busy: true, items: state.items, failure: null));
    await _read();
  }

  Future<void> _read() async {
    InboxState next;
    try {
      next = (busy: false, items: await repository.threads(), failure: null);
    } catch (e) {
      final failure = e is Failure ? e : Failure.unavailable;
      final lost = failure == Failure.expired || failure == Failure.forbidden;
      next = (busy: false, items: lost ? null : state.items, failure: failure);
    }
    if (!isClosed) emit(next);
  }
}
