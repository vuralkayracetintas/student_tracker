import 'package:flutter_bloc/flutter_bloc.dart';

import '../../auth/domain/session_repository.dart';
import '../domain/invitation_repository.dart';

class JoinState {
  const JoinState({
    this.preview,
    this.busy = false,
    this.joined = false,
    this.refreshRequired = false,
    this.error,
  });
  final Preview? preview;
  final bool busy, joined, refreshRequired;
  final Failure? error;
}

class JoinCubit extends Cubit<JoinState> {
  JoinCubit(this._repository) : super(const JoinState());
  final InvitationRepository _repository;
  String _code = '';

  void edit() {
    if (isClosed || state.busy || state.joined || state.refreshRequired) return;
    _code = '';
    emit(const JoinState());
  }

  Future<void> submit(String text) async {
    if (isClosed || state.busy || state.joined || state.refreshRequired) return;
    final preview = state.preview;
    emit(JoinState(busy: true, preview: preview));
    try {
      if (preview == null) {
        _code = text.replaceAll(RegExp(r'[\s-]'), '').toUpperCase();
        if (!RegExp(r'^[A-HJ-NP-Z2-9]{16}$').hasMatch(_code)) {
          throw Failure.invalid;
        }
        final result = await _repository.preview(_code);
        if (!isClosed) emit(JoinState(preview: result));
      } else {
        // Confirm exactly the code that produced the preview.
        await _repository.accept(_code);
        _code = '';
        if (!isClosed) emit(const JoinState(joined: true));
      }
    } catch (error) {
      _code = '';
      if (isClosed) return;
      // Acceptance may already have committed. Never replay it, or infer
      // success from a role the account could have held before this invite.
      final failure = error is Failure ? error : Failure.unavailable;
      if (preview != null &&
          (failure == Failure.offline || failure == Failure.unavailable)) {
        emit(const JoinState(refreshRequired: true));
      } else {
        emit(JoinState(error: failure));
      }
    }
  }
}
