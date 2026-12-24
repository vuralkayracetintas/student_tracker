import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/session_cubit.dart';
import '../../account/domain/account.dart';
import '../../auth/domain/session_repository.dart';
import '../domain/notifications.dart';

class AlertState {
  const AlertState({
    this.feed,
    this.failure,
    this.busy = false,
    this.allowed = true,
  });
  final AlertFeed? feed;
  final Failure? failure;
  final bool busy;

  /// Whether the device may show reminders.
  final bool allowed;

  AlertState copy({
    AlertFeed? feed,
    Failure? failure,
    bool busy = false,
    bool? allowed,
  }) => AlertState(
    feed: feed ?? this.feed,
    failure: failure,
    busy: busy,
    allowed: allowed ?? this.allowed,
  );
}

/// Keeps the list and the reminders planned on this device in step with the
/// signed-in account. Another account or role never inherits them.
class NotificationsCubit extends Cubit<AlertState> {
  NotificationsCubit(
    this._repo,
    this._device,
    this._session, {
    required this.describe,
    this.now = DateTime.now,
    this.settle = const Duration(seconds: 2),
  }) : super(const AlertState()) {
    _sessions = _session.stream.listen(_follow);
    _changes = _repo.changes.listen((_) {
      _timer?.cancel();
      _timer = Timer(settle, refresh);
    });
    _follow(_session.state);
  }
  final NotificationRepository _repo;
  final ReminderDevice _device;
  final SessionCubit _session;
  final DeviceNote Function(Reminder) describe;
  final DateTime Function() now;

  /// Several saves in a row cause one reload.
  final Duration settle;
  late final StreamSubscription<void> _sessions, _changes;
  Timer? _timer;

  bool _known = false;
  (String, Choice)? _owner;
  (StepId, int)? _place;
  int _epoch = 0, _run = 0;
  Future<void> _queue = Future.value();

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
      _epoch++;
      _run++;
      _timer?.cancel();
      emit(AlertState(allowed: state.allowed));
      _enqueue(_device.clear);
      refresh();
    } else if (!session.busy &&
        (resumed ||
            moved &&
                const {
                  StepId.dashboard,
                  StepId.learning,
                  StepId.notifications,
                }.contains(session.step))) {
      refresh();
    }
  }

  /// Device calls run one after another, so a clear is never overtaken.
  Future<void> _enqueue(Future<void> Function() action) =>
      _queue = _queue.then((_) => action()).catchError((_) {
        // The list keeps working when the device refuses.
      });

  Future<void> _plan(AlertFeed feed) {
    final epoch = _epoch;
    return _enqueue(() async {
      if (epoch != _epoch) return;
      await _device.plan([for (final r in audible(feed, now())) describe(r)]);
      final allowed = await _device.allowed();
      if (epoch == _epoch && !isClosed) {
        emit(
          state.copy(
            failure: state.failure,
            busy: state.busy,
            allowed: allowed,
          ),
        );
      }
    });
  }

  Future<void> refresh() async {
    if (_owner == null || isClosed) return;
    final run = ++_run;
    emit(state.copy(busy: true));
    try {
      final feed = await _repo.feed();
      if (run != _run || isClosed) return;
      emit(state.copy(feed: feed));
      await _plan(feed);
    } catch (error) {
      if (run != _run || isClosed) return;
      _fail(error);
    }
  }

  void _fail(Object error) {
    final failure = error is Failure ? error : Failure.unavailable;
    if (failure == Failure.expired || failure == Failure.forbidden) {
      // The access is gone, so nothing may stay on the device.
      _epoch++;
      _enqueue(_device.clear);
      emit(AlertState(failure: failure, allowed: state.allowed));
    } else {
      emit(state.copy(failure: failure));
    }
  }

  /// Called while the list is on screen.
  Future<void> markRead() async {
    final feed = state.feed;
    if (feed == null || !feed.unread) return;
    final epoch = _epoch;
    try {
      await _repo.read(feed.now);
    } catch (_) {
      return; // They stay unread until the list is opened again.
    }
    if (epoch == _epoch && !isClosed && identical(state.feed, feed)) {
      emit(
        state.copy(feed: feed.seen, failure: state.failure, busy: state.busy),
      );
    }
  }

  /// Reminders could not be planned without the permission, so plan them now.
  Future<void> allow() async {
    await _ask();
    if (state.allowed) await refresh();
  }

  Future<void> _ask() async {
    final epoch = _epoch;
    await _enqueue(() async {
      final allowed = await _device.request();
      if (epoch == _epoch && !isClosed) emit(state.copy(allowed: allowed));
    });
  }

  /// Returns whether the server stored the settings.
  Future<bool> save(AlertSettings settings) async {
    if (state.busy || _owner == null) return false;
    final epoch = _epoch;
    final run = ++_run;
    emit(state.copy(busy: true));
    try {
      await _repo.save(settings);
    } catch (error) {
      if (run == _run && !isClosed) _fail(error);
      return false;
    }
    if (epoch != _epoch || isClosed) return false;
    if (settings.lessonLead != null || settings.homeworkLead != null) {
      await _ask();
    }
    await refresh();
    return true;
  }

  @override
  Future<void> close() async {
    _timer?.cancel();
    await _sessions.cancel();
    await _changes.cancel();
    return super.close();
  }
}
