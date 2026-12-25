import 'dart:async';

import '../features/account/domain/account.dart';
import '../features/auth/domain/session_repository.dart';
import 'session_cubit.dart';

typedef Owner = (String email, Choice choice);

/// Tells what is kept on this device which account and role it belongs to.
class OwnerFollower {
  OwnerFollower(
    this._session, {
    required this.steps,
    required this.onOwner,
    required this.onReturn,
  });
  final SessionCubit _session;

  /// Opening one of these screens is also a reason to refresh.
  final Set<StepId> steps;

  /// Called at the start and on every change. Null means signed out.
  final void Function(Owner? owner) onOwner;

  /// The same owner came back to the app or to one of the [steps].
  final void Function() onReturn;

  late final StreamSubscription<void> _subscription;
  bool _known = false;
  Owner? _owner;
  (StepId, int)? _place;

  void start() {
    _subscription = _session.stream.listen(_follow);
    _follow(_session.state);
  }

  void _follow(SessionState session) {
    final account = session.account;
    // An unfinished or offline check says nothing about who is signed in.
    // A refused one ends the access.
    if (account == null &&
        session.step == StepId.checking &&
        session.error != Failure.forbidden) {
      return;
    }
    final current = account?.current;
    final owner = current == null ? null : (account!.email, current);
    final revision = _session.resumeRevision;
    final resumed = _place?.$2 != revision;
    final moved = _place?.$1 != session.step;
    if (!session.busy) _place = (session.step, revision);
    if (!_known || owner != _owner) {
      _known = true;
      _owner = owner;
      onOwner(owner);
    } else if (!session.busy &&
        (resumed || moved && steps.contains(session.step))) {
      onReturn();
    }
  }

  Future<void> stop() => _subscription.cancel();
}
