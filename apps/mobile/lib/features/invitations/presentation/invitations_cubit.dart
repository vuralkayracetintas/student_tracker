import 'package:flutter_bloc/flutter_bloc.dart';

import '../../auth/domain/session_repository.dart';
import '../domain/invitation_repository.dart';

class InvitationsState {
  const InvitationsState({
    this.items = const [],
    this.issued,
    this.busy = false,
    this.error,
  });
  final List<Invitation> items;
  final Issued? issued;
  final bool busy;
  final Failure? error;
}

class InvitationsCubit extends Cubit<InvitationsState> {
  InvitationsCubit(this._repository, this.studentId)
    : super(const InvitationsState());
  final InvitationRepository _repository;
  final String studentId;

  Future<void> _run(Future<InvitationsState> Function() work) async {
    if (isClosed || state.busy) return;
    emit(InvitationsState(items: state.items, busy: true));
    try {
      final result = await work();
      if (!isClosed) emit(result);
    } catch (error) {
      if (!isClosed) {
        emit(
          InvitationsState(
            items: error == Failure.notFound ? const [] : state.items,
            error: error is Failure ? error : Failure.unavailable,
          ),
        );
      }
    }
  }

  Future<void> load() => _run(
    () async => InvitationsState(items: await _repository.list(studentId)),
  );

  Future<void> issue(InviteRole role, String email) => _run(() async {
    final issued = await _repository.create(studentId, role, email.trim());
    final current = issued.invitation;
    return InvitationsState(
      issued: issued,
      items: [
        current,
        ...state.items.where(
          (row) =>
              row.linked ||
              row.role != current.role ||
              row.email != current.email,
        ),
      ],
    );
  });

  Future<void> revoke(Invitation item) => _run(() async {
    await _repository.revoke(studentId, item);
    return InvitationsState(
      items: state.items.where((row) => row.id != item.id).toList(),
    );
  });
}
