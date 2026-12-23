import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../../auth/domain/session_repository.dart';
import '../domain/classroom.dart';

sealed class ClassroomEvent {}

class LoadClassroom extends ClassroomEvent {
  LoadClassroom({this.saved = false});
  final bool saved;
}

class DismissResult extends ClassroomEvent {}

class LoadImage extends ClassroomEvent {
  LoadImage(this.id, {this.version});
  final String id;
  // Set for a student's hand-in, where the id is the recipient.
  final int? version;
}

class SaveRecord extends ClassroomEvent {
  SaveRecord(this.action, this.fields, {this.id}) : key = const Uuid().v4();
  final ClassroomAction action;
  final Map<String, Object> fields;
  final String? id;
  final String key;
}

class ClassroomState {
  const ClassroomState({
    this.board,
    this.busy = false,
    this.failure,
    this.retry,
    this.saved = false,
    this.recheck = false,
    this.image,
    this.imageId,
    this.imageVersion,
  });
  final Classroom? board;
  // recheck: the list was reloaded because an earlier save may have succeeded.
  final bool busy, saved, recheck;
  final Failure? failure;
  final ClassroomEvent? retry;
  final String? image, imageId;
  final int? imageVersion;
}

class ClassroomBloc extends Bloc<ClassroomEvent, ClassroomState> {
  ClassroomBloc(this.repository) : super(const ClassroomState()) {
    on<ClassroomEvent>(_handle);
    add(LoadClassroom());
  }
  final ClassroomRepository repository;
  // The server may have stored this record although its response was lost.
  SaveRecord? _unconfirmed;

  bool _same(SaveRecord a, ClassroomEvent? b) =>
      b is SaveRecord &&
      a.action == b.action &&
      a.id == b.id &&
      jsonEncode(a.fields) == jsonEncode(b.fields);

  Future<Classroom> _load() async {
    final board = await repository.load();
    _unconfirmed = null;
    return board;
  }

  Future<void> _handle(
    ClassroomEvent event,
    Emitter<ClassroomState> emit,
  ) async {
    if (state.busy) return;
    final board = state.board;
    if (event is DismissResult) {
      if (_unconfirmed == null) {
        emit(ClassroomState(board: board));
        return;
      }
      event = LoadClassroom();
    }
    final prior = state.retry;
    final unconfirmed = _unconfirmed;
    if (event is SaveRecord) {
      if (_same(event, prior)) event = prior as SaveRecord;
      if (_same(event, unconfirmed)) event = unconfirmed!;
    }
    emit(ClassroomState(board: board, busy: true));
    ClassroomEvent retry = event;
    try {
      if (event is LoadImage) {
        emit(
          ClassroomState(
            board: board,
            imageId: event.id,
            imageVersion: event.version,
            image: event.version == null
                ? await repository.image(event.id)
                : await repository.handInImage(event.id, event.version!),
          ),
        );
        return;
      }
      if (event is SaveRecord) {
        // Edited content gets a new key. Show what was stored before adding more.
        if (unconfirmed != null &&
            unconfirmed.id == null &&
            unconfirmed.key != event.key) {
          emit(
            ClassroomState(
              board: await _load(),
              failure: Failure.conflict,
              recheck: true,
              retry: LoadClassroom(),
            ),
          );
          return;
        }
        try {
          await repository.save(
            event.action,
            event.id,
            event.fields,
            event.key,
          );
          if (unconfirmed?.key == event.key) _unconfirmed = null;
        } catch (e) {
          if (e is! Failure ||
              e == Failure.offline ||
              e == Failure.unavailable) {
            _unconfirmed = event;
          }
          rethrow;
        }
        retry = LoadClassroom(saved: true);
      }
      emit(
        ClassroomState(
          board: await _load(),
          saved: (retry as LoadClassroom).saved,
        ),
      );
    } catch (e) {
      final failure = e is Failure ? e : Failure.unavailable;
      final denied = failure == Failure.expired || failure == Failure.forbidden;
      final reload = failure == Failure.conflict || failure == Failure.notFound;
      emit(
        ClassroomState(
          board: denied || retry is LoadClassroom && retry.saved ? null : board,
          failure: failure,
          retry: reload ? LoadClassroom() : retry,
        ),
      );
    }
  }
}
