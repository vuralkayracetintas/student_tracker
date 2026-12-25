import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/owner_follower.dart';
import '../../../app/session_cubit.dart';
import '../../auth/domain/session_repository.dart';
import '../domain/connections.dart';

enum CalendarProblem { blocked, gone, failed }

class ConnectionsState {
  const ConnectionsState({
    this.sharing,
    this.agenda,
    this.problem,
    this.homeFailed = false,
    this.failure,
    this.busy = false,
  });
  final Sharing? sharing;

  /// Null until the lessons were read once.
  final Agenda? agenda;

  /// Why the calendar of the phone does not match the lessons.
  final CalendarProblem? problem;

  /// The widgets may still show what was chosen before.
  final bool homeFailed;
  final Failure? failure;
  final bool busy;
}

/// Keeps the calendar and the home screen of this phone in step with the
/// signed-in account. Another account or role never inherits its lessons.
class ConnectionsCubit extends Cubit<ConnectionsState> {
  ConnectionsCubit(
    this._repo,
    this._store,
    this._calendar,
    this._home,
    SessionCubit session, {
    this.now = DateTime.now,
    this.settle = const Duration(seconds: 2),
  }) : super(const ConnectionsState()) {
    _changes = _repo.changes.listen((_) {
      _timer?.cancel();
      _timer = Timer(settle, refresh);
    });
    _follower = OwnerFollower(
      session,
      steps: const {StepId.dashboard, StepId.learning, StepId.connections},
      onOwner: _onOwner,
      onReturn: refresh,
    )..start();
  }
  final AgendaRepository _repo;
  final SharingStore _store;
  final LessonCalendar _calendar;
  final HomeBoard _home;
  final DateTime Function() now;

  /// Several saves in a row cause one reload.
  final Duration settle;
  late final OwnerFollower _follower;
  late final StreamSubscription<void> _changes;
  Timer? _timer;
  String? _owner;
  int _epoch = 0, _run = 0;
  Future<void> _queue = Future.value();

  void _onOwner(Owner? owner) {
    // A membership belongs to one account, so the email is not needed.
    final next = owner == null
        ? null
        : '${owner.$2.membershipId}.${owner.$2.role.name}';
    _owner = next;
    _epoch++;
    _run++;
    _timer?.cancel();
    emit(const ConnectionsState());
    _enqueue(() async {
      // After a restart without a connection the same owner keeps the lessons.
      if (next == null || await _store.holder() != next) await _clear();
    });
    refresh();
  }

  /// Device calls run one after another, so a clear is never overtaken.
  Future<void> _enqueue(Future<void> Function() action) =>
      _queue = _queue.then((_) => action()).catchError((_) {
        // What could not be removed is tried again with the next change.
      });

  /// The widget is emptied even when the calendar refuses.
  Future<void> _clear() async {
    try {
      await _home.show(null);
    } finally {
      await _calendar.clear();
      await _store.hold(null);
    }
  }

  Future<void> refresh() async {
    final owner = _owner;
    if (owner == null || isClosed) return;
    final run = ++_run;
    _emit(busy: true);
    try {
      final sharing = await _store.read(owner);
      if (run != _run || isClosed) return;
      // The choices can be changed without a connection.
      _emit(sharing: sharing, busy: true);
      final agenda = await _repo.agenda();
      if (run != _run || isClosed) return;
      await _apply(owner, sharing, agenda);
    } catch (error) {
      if (run == _run && !isClosed) _fail(error);
    }
  }

  void _emit({
    Sharing? sharing,
    Agenda? agenda,
    CalendarProblem? problem,
    Failure? failure,
    bool busy = false,
  }) => emit(
    ConnectionsState(
      sharing: sharing ?? state.sharing,
      agenda: agenda ?? state.agenda,
      problem: problem ?? state.problem,
      homeFailed: state.homeFailed,
      failure: failure,
      busy: busy,
    ),
  );

  /// Without [agenda] the lessons on the phone cannot be rewritten. A surface
  /// whose choices changed is then emptied until the next connection.
  Future<void> _apply(
    String owner,
    Sharing sharing,
    Agenda? agenda, {
    bool calendar = true,
    bool home = true,
    Failure? failure,
  }) async {
    final epoch = _epoch;
    _emit(sharing: sharing, agenda: agenda, busy: true);
    // Reported unless the calls below succeed.
    CalendarProblem? problem = calendar ? CalendarProblem.failed : null;
    var homeFailed = home;
    await _enqueue(() async {
      if (epoch != _epoch) return;
      await _store.hold(owner);
      if (home) {
        try {
          await _home.show(
            agenda == null ? null : widgetBoard(agenda, sharing, now()),
          );
          homeFailed = false;
        } catch (_) {
          // The calendar does not depend on the widget.
        }
      }
      if (calendar) {
        problem = await _write(
          sharing,
          agenda == null ? const [] : calendarEntries(agenda, sharing),
        );
      }
    });
    if (epoch != _epoch || isClosed) return;
    emit(
      ConnectionsState(
        sharing: sharing,
        agenda: agenda,
        problem: problem,
        homeFailed: homeFailed,
        failure: failure,
      ),
    );
  }

  Future<CalendarProblem?> _write(
    Sharing sharing,
    List<CalendarEntry> entries,
  ) async {
    try {
      if (sharing.calendar == CalendarMode.off) {
        await _calendar.clear();
      } else if (!await _calendar.allowed()) {
        return CalendarProblem.blocked;
      } else {
        await _calendar.show(
          sharing.calendar == CalendarMode.own ? null : sharing.target,
          entries,
        );
      }
      return null;
    } on CalendarGone {
      return CalendarProblem.gone;
    } catch (_) {
      // Lessons cannot be removed either while the access is off.
      final allowed = await _calendar.allowed().catchError((_) => true);
      return allowed ? CalendarProblem.failed : CalendarProblem.blocked;
    }
  }

  void _fail(Object error) {
    final failure = error is Failure ? error : Failure.unavailable;
    if (failure == Failure.expired || failure == Failure.forbidden) {
      // The access is gone, so nothing may stay on the device.
      _epoch++;
      _enqueue(_clear);
      emit(ConnectionsState(failure: failure));
    } else {
      _emit(failure: failure);
    }
  }

  /// Null when the phone does not allow the calendar.
  Future<List<PhoneCalendar>?> calendars() async {
    try {
      if (await _calendar.request()) return await _calendar.calendars();
    } catch (_) {
      // Shown like a missing permission, the settings are the way out.
    }
    if (!isClosed) _emit(problem: CalendarProblem.blocked);
    return null;
  }

  Future<void> openSettings() => _calendar.openSettings();

  /// Returns whether the choices were stored and are visible on the phone.
  Future<bool> save(Sharing sharing) async {
    final owner = _owner;
    final before = state.sharing;
    if (state.busy || owner == null || before == null) return false;
    final epoch = _epoch;
    final run = ++_run;
    _emit(busy: true);
    try {
      if (sharing.calendar != CalendarMode.off &&
          (sharing.calendar != before.calendar ||
              sharing.target != before.target) &&
          !await _calendar.request()) {
        if (epoch != _epoch || isClosed) return false;
        _emit(problem: CalendarProblem.blocked);
        return false;
      }
      if (epoch != _epoch || isClosed) return false;
      await _store.write(owner, sharing);
    } catch (_) {
      if (run == _run && !isClosed) _emit(failure: Failure.storage);
      return false;
    }
    // Hiding a name must also work without a connection.
    var agenda = state.agenda;
    Object? error;
    try {
      agenda = await _repo.agenda();
    } catch (e) {
      error = e;
    }
    if (epoch != _epoch || isClosed) return false;
    if (error == Failure.expired || error == Failure.forbidden) {
      _fail(error!);
      return false;
    }
    _run++;
    final known = agenda != null;
    await _apply(
      owner,
      sharing,
      agenda,
      calendar:
          known ||
          state.problem != null ||
          sharing.calendar != before.calendar ||
          sharing.target != before.target ||
          sharing.calendarNames != before.calendarNames,
      home:
          known ||
          state.homeFailed ||
          sharing.small != before.small ||
          sharing.medium != before.medium ||
          sharing.widgetNames != before.widgetNames,
      failure: known
          ? null
          : error is Failure
          ? error
          : Failure.unavailable,
    );
    return epoch == _epoch &&
        !isClosed &&
        state.problem == null &&
        !state.homeFailed;
  }

  @override
  Future<void> close() async {
    _timer?.cancel();
    await _follower.stop();
    await _changes.cancel();
    return super.close();
  }
}
