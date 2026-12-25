import 'package:flutter_bloc/flutter_bloc.dart';

import '../features/account/domain/account.dart';
import '../features/auth/domain/session_repository.dart';

enum StepId {
  checking,
  welcome,
  login,
  register,
  verify,
  forgot,
  reset,
  choose,
  create,
  account,
  dashboard,
  students,
  classroom,
  lessons,
  learning,
  finance,
  reports,
  notifications,
  connections,
  messages,
  subscription,
  summary,
  invite,
}

enum Notice { verified, changed }

class SessionState {
  const SessionState(
    this.step, {
    this.account,
    this.error,
    this.notice,
    this.busy = false,
  });
  final StepId step;
  final Account? account;
  final Failure? error;
  final Notice? notice;
  final bool busy;
}

class SessionCubit extends Cubit<SessionState> {
  SessionCubit(
    this._repo, {
    this.hasCalendar = false,
    this.hasClassroom = false,
    this.hasLearning = false,
    this.hasFinance = false,
    this.hasReports = false,
    this.hasNotifications = false,
    this.hasConnections = false,
    this.hasSubscription = false,
    this.hasSummaries = false,
    this.hasMessages = false,
  }) : super(const SessionState(StepId.checking));
  final SessionRepository _repo;
  bool _joinAfterLogin = false;
  bool _acceptedDuringResume = false;
  final bool hasCalendar,
      hasClassroom,
      hasLearning,
      hasFinance,
      hasReports,
      hasNotifications,
      hasConnections,
      hasSubscription,
      hasSummaries,
      hasMessages;
  // Students and guardians had no home screen before D03 and D04.
  bool get hasHome {
    final role = state.account?.current?.role;
    return role == Role.teacher || role != null && hasLearning;
  }

  String? fileStudent;
  void classroom([String? studentId]) {
    if (!hasClassroom ||
        state.busy ||
        state.account?.current?.role != Role.teacher) {
      return;
    }
    fileStudent = studentId;
    _show(StepId.classroom, account: state.account);
  }

  String? financeStudent;
  void finance([String? studentId]) {
    if (!hasFinance ||
        state.busy ||
        state.account?.current?.role != Role.teacher) {
      return;
    }
    financeStudent = studentId;
    _show(StepId.finance, account: state.account);
  }

  String? reportStudent;
  void report(String studentId) {
    if (!hasReports ||
        state.busy ||
        state.account?.current?.role != Role.teacher) {
      return;
    }
    reportStudent = studentId;
    _show(StepId.reports, account: state.account);
  }

  void notifications() {
    if (!hasNotifications || state.busy || state.account?.current == null) {
      return;
    }
    _show(StepId.notifications, account: state.account);
  }

  void connections() {
    if (!hasConnections || state.busy || state.account?.current == null) {
      return;
    }
    _show(StepId.connections, account: state.account);
  }

  /// A conversation opened directly, without the list before it.
  String? openThread;
  StepId _beforeMessages = StepId.account;
  void messages([String? thread]) {
    if (!hasMessages || state.busy || state.account?.current == null) return;
    openThread = thread;
    _beforeMessages = state.step;
    _show(StepId.messages, account: state.account);
  }

  StepId _beforeSubscription = StepId.account;
  void subscription() {
    if (!hasSubscription ||
        state.busy ||
        state.account?.current?.role != Role.teacher) {
      return;
    }
    _beforeSubscription = state.step == StepId.summary
        ? StepId.summary
        : StepId.account;
    _show(StepId.subscription, account: state.account);
  }

  String? summaryLesson;
  void summary(String lessonId) {
    if (!hasSummaries ||
        state.busy ||
        state.account?.current?.role != Role.teacher) {
      return;
    }
    summaryLesson = lessonId;
    _show(StepId.summary, account: state.account);
  }

  /// The teacher's first screen, from any main tab.
  void home() {
    if (!state.busy && state.account?.current != null) _home(state.account!);
  }

  int resumeRevision = 0;
  String? initialLesson;
  void calendar([String? id]) {
    if (!hasCalendar || state.busy || state.account?.current == null) return;
    initialLesson = id;
    _show(StepId.lessons, account: state.account);
  }

  StepId _beforeInvite = StepId.welcome;

  void _show(StepId step, {Account? account, Failure? error, Notice? notice}) {
    if (step == StepId.welcome) _joinAfterLogin = false;
    if (!isClosed) {
      emit(SessionState(step, account: account, error: error, notice: notice));
    }
  }

  Future<void> _run(Future<void> Function() action, {bool lock = false}) async {
    if (state.busy || isClosed) return;
    final previous = state;
    if (lock) {
      emit(const SessionState(StepId.checking, busy: true));
    } else {
      emit(SessionState(previous.step, account: previous.account, busy: true));
    }
    try {
      await action();
    } catch (e) {
      // A failed resume must not bring back a dismissed student form.
      if (!lock &&
          (previous.step == StepId.dashboard ||
              previous.step == StepId.lessons ||
              previous.step == StepId.students ||
              previous.step == StepId.classroom ||
              previous.step == StepId.learning ||
              previous.step == StepId.finance ||
              previous.step == StepId.reports ||
              previous.step == StepId.notifications ||
              previous.step == StepId.connections ||
              previous.step == StepId.messages ||
              previous.step == StepId.subscription ||
              previous.step == StepId.summary ||
              previous.step == StepId.invite) &&
          state.step != previous.step) {
        return;
      }
      final error = e is Failure ? e : Failure.unavailable;
      if (error == Failure.expired ||
          error == Failure.localLogout ||
          error == Failure.incompleteLogout) {
        _show(StepId.welcome, error: error);
      } else if (lock ||
          error == Failure.forbidden ||
          error == Failure.conflict ||
          state.step == StepId.checking) {
        _show(StepId.checking, error: error);
      } else {
        _show(previous.step, account: previous.account, error: error);
      }
    }
  }

  void _home(Account account) {
    final selected = account.current;
    if (selected == null) {
      _show(StepId.choose, account: account);
      return;
    }
    _show(
      selected.role == Role.teacher
          ? StepId.dashboard
          : hasLearning
          ? StepId.learning
          : StepId.account,
      account: account,
    );
  }

  Future<void> _load({bool choose = false}) async {
    final account = await _repo.restore();
    if (account == null) {
      _show(StepId.welcome);
      return;
    }
    if (_joinAfterLogin) {
      _joinAfterLogin = false;
      _beforeInvite = StepId.choose;
      _show(StepId.invite, account: account);
      return;
    }
    final choices = account.choices.toList();
    if (!choose && account.current == null && choices.length == 1) {
      await _repo.select(choices.single);
      return _load(choose: true);
    }
    _home(account);
  }

  Future<void> start() => _run(_load, lock: true);

  Future<void> afterJoin() async {
    if (state.step != StepId.invite || isClosed) return;
    if (state.busy) {
      _acceptedDuringResume = true;
      return;
    }
    await _run(() async {
      final account = await _repo.restore();
      if (account == null) throw Failure.expired;
      final choices = account.choices.toList();
      if (choices.length == 1) {
        if (account.current == null) await _repo.select(choices.single);
        await _load(choose: true);
      } else {
        _show(StepId.choose, account: account);
      }
    }, lock: true);
  }

  Future<void> accessLost(Failure reason) async {
    if (state.step != StepId.dashboard &&
        state.step != StepId.lessons &&
        state.step != StepId.students &&
        state.step != StepId.classroom &&
        state.step != StepId.learning &&
        state.step != StepId.finance &&
        state.step != StepId.reports &&
        state.step != StepId.notifications &&
        state.step != StepId.connections &&
        state.step != StepId.messages &&
        state.step != StepId.subscription &&
        state.step != StepId.summary &&
        state.step != StepId.invite) {
      return;
    }
    if (reason == Failure.expired) {
      _show(StepId.welcome, error: reason);
    } else if (reason == Failure.forbidden) {
      if (state.busy) {
        _show(StepId.checking, error: reason);
      } else if (state.step == StepId.dashboard ||
          state.step == StepId.learning) {
        final denied = state.account?.current;
        await _run(() async {
          final account = await _repo.restore();
          if (account == null) {
            _show(StepId.welcome);
          } else if (account.current == denied) {
            // Avoid re-opening a dashboard that still returns 403.
            _show(StepId.checking, error: reason);
          } else {
            _home(account);
          }
        }, lock: true);
      } else {
        await start();
      }
    }
  }

  Future<void> resume() async {
    if (state.account != null && !state.busy) {
      final previous = state;
      await _run(() async {
        final account = await _repo.restore();
        // An access error may already have removed the student screen.
        if (state.step != previous.step) return;
        if (account == null) {
          _show(StepId.welcome);
          return;
        }
        final step = previous.step;
        if (previous.account!.email != account.email ||
            previous.account!.current != account.current ||
            (step == StepId.create && account.ownsWorkspace)) {
          _home(account);
        } else {
          resumeRevision++;
          _show(step, account: account);
        }
      });
      if (_acceptedDuringResume) {
        _acceptedDuringResume = false;
        await afterJoin();
      }
    }
  }

  void open(StepId step) {
    if (state.busy) return;
    if (state.step == StepId.invite &&
        state.account == null &&
        (step == StepId.login || step == StepId.register)) {
      _joinAfterLogin = true;
    }
    if (step == StepId.invite) _beforeInvite = state.step;
    if (state.account == null) {
      if (const {
        StepId.welcome,
        StepId.login,
        StepId.register,
        StepId.verify,
        StepId.reset,
        StepId.forgot,
        StepId.invite,
      }.contains(step)) {
        _show(step);
      }
      return;
    }
    if (step == StepId.create && state.account!.ownsWorkspace) return;
    if (step == StepId.students &&
        (state.step == StepId.dashboard ||
            state.step == StepId.classroom ||
            state.step == StepId.finance ||
            state.step == StepId.lessons) &&
        state.account!.current?.role == Role.teacher) {
      _show(step, account: state.account);
      return;
    }
    if (const {
      StepId.account,
      StepId.choose,
      StepId.create,
      StepId.invite,
    }.contains(step)) {
      _show(step, account: state.account);
    }
  }

  void back() {
    if (state.busy) return;
    final a = state.account;
    switch (state.step) {
      case StepId.invite:
        open(_beforeInvite);
      case StepId.create:
        open(StepId.choose);
      case StepId.lessons || StepId.notifications:
        if (a != null) _home(a);
      case StepId.connections:
        _show(StepId.account, account: a);
      case StepId.messages:
        _show(_beforeMessages, account: a);
      case StepId.subscription:
        _show(_beforeSubscription, account: a);
      case StepId.summary:
        calendar(summaryLesson);
      case StepId.classroom || StepId.reports:
        _show(StepId.students, account: a);
      case StepId.finance:
        if (financeStudent != null) {
          _show(StepId.students, account: a);
        } else if (a != null) {
          _home(a);
        }
      case StepId.students || StepId.account:
        if (hasHome) _home(a!);
      case StepId.choose:
        if (a?.current != null) _home(a!);
      case StepId.verify:
        open(StepId.register);
      case StepId.forgot || StepId.reset:
        open(StepId.login);
      default:
        open(StepId.welcome);
    }
  }

  Future<void> submit({
    String email = '',
    String password = '',
    String code = '',
    String name = '',
  }) => _run(() async {
    switch (state.step) {
      case StepId.register:
        await _repo.register(email, password);
        _show(StepId.verify);
      case StepId.verify:
        await _repo.verify(code, password);
        _show(StepId.login, notice: Notice.verified);
      case StepId.forgot:
        await _repo.forgot(email);
        _show(StepId.reset);
      case StepId.reset:
        await _repo.reset(code, password);
        _show(StepId.login, notice: Notice.changed);
      case StepId.login:
        await _repo.login(email, password);
        _showChecking();
        await _load();
      case StepId.create:
        await _repo.createWorkspace(name);
        _showChecking();
        final account = await _repo.restore();
        if (account == null) throw Failure.expired;
        final teacher = account.choices.singleWhere(
          (c) => c.role == Role.teacher,
        );
        await _repo.select(teacher);
        await _load(choose: true);
      default:
        throw Failure.invalid;
    }
  });

  void _showChecking() {
    if (!isClosed) emit(const SessionState(StepId.checking, busy: true));
  }

  Future<void> select(Choice choice) => _run(() async {
    await _repo.select(choice);
    await _load(choose: true);
  }, lock: true);

  Future<void> logout() => _run(() async {
    await _repo.logout();
    _show(StepId.welcome);
  }, lock: true);
}
