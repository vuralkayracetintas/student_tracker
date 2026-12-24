import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../../auth/domain/session_repository.dart';
import '../domain/summary.dart';

class SummaryState {
  const SummaryState({
    this.value,
    this.audience,
    this.busy = false,
    this.failure,
    this.retry,
  });

  /// The text on the screen. It can be ahead of the server after a failure.
  final LessonSummary? value;

  /// Chosen for the next approval. Nothing is chosen for the teacher.
  final Audience? audience;
  final bool busy;
  final Failure? failure;
  final Future<void> Function()? retry;
}

class SummaryCubit extends Cubit<SummaryState> {
  SummaryCubit(this.repository, this.lessonId)
    : super(const SummaryState(busy: true)) {
    _read();
  }
  final SummaryRepository repository;
  final String lessonId;

  Future<void> load() async {
    if (isClosed || state.busy) return;
    emit(SummaryState(audience: state.audience, busy: true));
    await _read();
  }

  Future<void> _read() async {
    final audience = state.audience;
    try {
      final value = await repository.read(lessonId);
      _show(SummaryState(value: value, audience: audience));
    } catch (e) {
      _show(
        SummaryState(audience: audience, failure: _failure(e), retry: load),
      );
    }
  }

  void choose(Audience audience) {
    if (isClosed || state.busy) return;
    emit(
      SummaryState(
        value: state.value,
        audience: audience,
        failure: state.failure,
        retry: state.retry,
      ),
    );
  }

  Future<void> edit({String? evaluation, String? practice}) async {
    final value = state.value;
    if (value == null || state.busy) return;
    final next = value.edited(evaluation: evaluation, practice: practice);
    if (next.evaluation == value.evaluation &&
        next.practice == value.practice) {
      return;
    }
    await _write(next, (key) => repository.draft(lessonId, next, key));
  }

  Future<void> share() async {
    final value = state.value, audience = state.audience;
    if (value == null || audience == null || value.isEmpty || state.busy) {
      return;
    }
    await _write(
      value,
      (key) => repository.share(lessonId, value, audience, key),
      // Approve what the screen shows then, not an earlier choice of reader.
      retry: share,
    );
  }

  Future<void> revoke() async {
    final value = state.value;
    if (value == null || !value.shared || state.busy) return;
    await _write(
      value,
      (key) => repository.revoke(lessonId, value.version, key),
    );
  }

  Future<void> _write(
    LessonSummary shown,
    Future<void> Function(String key) send, {
    Future<void> Function()? retry,
  }) async {
    // A repeat after a lost answer keeps the key, so it cannot write twice.
    final key = const Uuid().v4();
    Future<void> attempt() async {
      // An open dialog can outlive the screen.
      if (isClosed || state.busy) return;
      final audience = state.audience;
      emit(SummaryState(value: shown, audience: audience, busy: true));
      try {
        await send(key);
      } catch (e) {
        final failure = _failure(e);
        _show(
          SummaryState(
            value: shown,
            audience: audience,
            failure: failure,
            // An old version can never succeed. Read the current one instead.
            retry: failure == Failure.conflict ? load : retry ?? attempt,
          ),
        );
        return;
      }
      if (!isClosed) await _read();
    }

    await attempt();
  }

  static Failure _failure(Object error) =>
      error is Failure ? error : Failure.unavailable;

  void _show(SummaryState next) {
    if (!isClosed) emit(next);
  }
}
