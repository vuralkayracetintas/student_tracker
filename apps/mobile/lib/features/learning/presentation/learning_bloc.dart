import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../../auth/domain/session_repository.dart';
import '../../students/domain/student_repository.dart';
import '../domain/learning.dart';

sealed class LearningEvent {
  const LearningEvent();
}

/// Without an id the current student is read again.
class OpenLearner extends LearningEvent {
  const OpenLearner([this.id]);
  final String? id;
}

class SaveLearning extends LearningEvent {
  SaveLearning(this.action, this.fields, {this.id}) : key = const Uuid().v4();
  final LearningAction action;
  final Map<String, Object> fields;
  final String? id;
  final String key;
}

class LoadPicture extends LearningEvent {
  const LoadPicture(this.ref);
  final PictureRef ref;
}

class LearningState {
  const LearningState({
    this.learners = const [],
    this.board,
    this.busy = false,
    this.recheck = false,
    this.failure,
    this.retry,
    this.saved,
    this.picture,
    this.pictureRef,
  });
  final List<Student> learners;
  final LearnerBoard? board;
  // recheck: the board was reloaded because an earlier entry may be stored.
  final bool busy, recheck;
  final Failure? failure;
  final LearningEvent? retry;
  // Set only in the state that follows a stored change.
  final LearningAction? saved;
  final String? picture;
  final PictureRef? pictureRef;
}

class LearningBloc extends Bloc<LearningEvent, LearningState> {
  LearningBloc(this.repository) : super(const LearningState()) {
    on<LearningEvent>(_handle);
    add(const OpenLearner());
  }
  final LearningRepository repository;
  String? _selected;
  bool _saving = false;
  // A slower answer for the previous child must never replace a newer one.
  int _turn = 0;
  // The server may have stored this new entry although its answer was lost.
  SaveLearning? _unconfirmed;

  bool _same(SaveLearning a, LearningEvent? b) =>
      b is SaveLearning &&
      a.action == b.action &&
      a.id == b.id &&
      jsonEncode(a.fields) == jsonEncode(b.fields);

  /// The user now sees what the server stored for this student.
  void _shown(String studentId) {
    if (_unconfirmed?.fields['studentId'] == studentId) _unconfirmed = null;
  }

  Future<void> _handle(LearningEvent event, Emitter<LearningState> emit) async {
    if (_saving || state.busy && event is! OpenLearner) return;
    final prior = state.retry;
    // Pressing save again after a lost answer must reuse the same receipt.
    if (event is SaveLearning) {
      if (_same(event, prior)) {
        event = prior! as SaveLearning;
      } else if (_same(event, _unconfirmed)) {
        event = _unconfirmed!;
      }
    }
    final turn = ++_turn;
    final learners = state.learners;
    if (event is OpenLearner && event.id != null) {
      final switching = event.id != _selected;
      _selected = event.id;
      emit(
        LearningState(
          learners: learners,
          board: switching ? null : state.board,
          busy: true,
        ),
      );
    } else {
      emit(LearningState(learners: learners, board: state.board, busy: true));
    }
    final board = state.board;
    var stored = false;
    try {
      switch (event) {
        case LoadPicture(:final ref):
          final picture = await repository.picture(ref);
          if (turn != _turn) return;
          emit(
            LearningState(
              learners: learners,
              board: board,
              picture: picture,
              pictureRef: ref,
            ),
          );
        case SaveLearning(:final action, :final id, :final fields, :final key):
          _saving = true;
          final unconfirmed = _unconfirmed;
          // Edited content gets a new key. Show what is stored before adding.
          if (action.adds &&
              unconfirmed != null &&
              unconfirmed.action == action &&
              unconfirmed.key != key &&
              unconfirmed.fields['studentId'] == fields['studentId']) {
            final next = await repository.board(_selected!);
            _shown(_selected!);
            emit(
              LearningState(
                learners: learners,
                board: next,
                failure: Failure.conflict,
                recheck: true,
                retry: const OpenLearner(),
              ),
            );
            return;
          }
          try {
            await repository.save(action, id, fields, key);
          } catch (e) {
            if (action.adds &&
                (e is! Failure ||
                    e == Failure.offline ||
                    e == Failure.unavailable)) {
              _unconfirmed = event;
            }
            rethrow;
          }
          stored = true;
          if (unconfirmed?.key == key) _unconfirmed = null;
          final next = await repository.board(_selected!);
          _shown(_selected!);
          emit(LearningState(learners: learners, board: next, saved: action));
        case OpenLearner():
          final list = await repository.learners();
          if (turn != _turn) return;
          if (list.isEmpty) throw Failure.forbidden;
          final id = list.any((s) => s.id == _selected)
              ? _selected!
              : list.first.id;
          final next = await repository.board(id);
          if (turn != _turn) return;
          _selected = id;
          _shown(id);
          emit(LearningState(learners: list, board: next));
      }
    } catch (e) {
      if (turn != _turn) return;
      final failure = e is Failure ? e : Failure.unavailable;
      final denied = const [
        Failure.expired,
        Failure.forbidden,
      ].contains(failure);
      // An unlinked child answers 404. Read the remaining links again.
      final stale = failure == Failure.notFound || failure == Failure.conflict;
      final hide =
          denied ||
          stored ||
          event is OpenLearner ||
          failure == Failure.notFound;
      emit(
        LearningState(
          learners: denied ? const [] : learners,
          board: hide ? null : board,
          failure: failure,
          retry: stored || stale ? const OpenLearner() : event,
        ),
      );
    } finally {
      if (event is SaveLearning) _saving = false;
    }
  }
}
