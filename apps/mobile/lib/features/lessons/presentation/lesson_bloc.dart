import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../../account/domain/account.dart';
import '../../auth/domain/session_repository.dart';
import '../domain/lessons.dart';

sealed class LessonEvent {
  const LessonEvent();
}

class Refresh extends LessonEvent {
  const Refresh(this.day, [this.id]) : returned = false;
  const Refresh.onReturn(this.day, this.id) : returned = true;
  final bool returned;
  final DateTime day;
  final String? id;
}

class Submit extends LessonEvent {
  Submit(this.operation, this.fields, {this.id}) : key = const Uuid().v4();
  final Operation operation;
  final String? id;
  final String key;
  final Fields fields;
}

class OpenAttachment extends LessonEvent {
  const OpenAttachment(this.id, this.noteId);
  final String id, noteId;
}

class LessonState {
  const LessonState(
    this.day, {
    this.week,
    this.detail,
    this.busy = false,
    this.returned = false,
    this.failure,
    this.retry,
    this.image,
  });
  final DateTime day;
  final CalendarWeek? week;
  final Lesson? detail;
  final bool busy, returned;
  final Failure? failure;
  final LessonEvent? retry;
  final String? image;
}

class LessonBloc extends Bloc<LessonEvent, LessonState> {
  LessonBloc(this.repository, this.role, DateTime day, {String? initialId})
    : super(LessonState(day)) {
    on<LessonEvent>(_handle);
    add(Refresh(day, initialId));
  }
  final LessonRepository repository;
  final Role role;
  bool get teaching => role == Role.teacher;
  bool get requesting => role == Role.student;

  LessonEvent? _activeRead;
  Submit? _afterRefresh;

  Future<void> _handle(LessonEvent event, Emitter<LessonState> emit) async {
    final recheckLinks = !teaching && event is Refresh && event.returned;
    // Revalidate linked content immediately, even if the old file is still loading.
    if (state.busy && !(recheckLinks && _activeRead is OpenAttachment)) {
      // A dialog can still confirm while its underlying detail is reloading.
      if (_activeRead is Refresh &&
          event is Submit &&
          event.id == state.detail?.id &&
          event.id != null) {
        _afterRefresh ??= event;
      }
      return;
    }
    final old = state;
    // A second tap on Save after a lost response must reuse the write receipt.
    final prior = old.retry;
    if (event is Submit &&
        prior is Submit &&
        event.operation == prior.operation &&
        event.id == prior.id &&
        jsonEncode(event.fields) == jsonEncode(prior.fields)) {
      event = prior;
    }
    _activeRead = event is Submit ? null : event;
    final loading = LessonState(
      old.day,
      week: recheckLinks ? null : old.week,
      detail: recheckLinks ? null : old.detail,
      busy: true,
    );
    emit(loading);
    LessonEvent retry = event;
    try {
      var day = old.day;
      String? id;
      if (event is OpenAttachment) {
        final image = await repository.attachment(event.id, event.noteId);
        if (!identical(state, loading)) return;
        emit(
          LessonState(day, week: old.week, detail: old.detail, image: image),
        );
        return;
      }
      if (event is Submit) {
        final result = await repository.save(
          event.operation,
          event.id,
          event.fields,
          event.key,
        );
        if (![
          Operation.hours,
          Operation.request,
          Operation.answer,
        ].contains(event.operation)) {
          id = result;
        }
        retry = Refresh(day, id);
      } else if (event is Refresh) {
        day = event.day;
        id = event.id;
      }
      final detail = id == null ? null : await repository.lesson(id);
      day = detail?.start ?? day;
      final week = await repository.week(day);
      emit(
        LessonState(
          day,
          week: week,
          detail: detail,
          returned: event is Refresh && event.returned,
        ),
      );
    } catch (e) {
      if (!identical(state, loading)) return;
      final error = e is Failure ? e : Failure.unavailable;
      final accessLost = [
        Failure.expired,
        Failure.forbidden,
        Failure.notFound,
      ].contains(error);
      final clear =
          accessLost || recheckLinks || (event is Submit && retry is Refresh);
      emit(
        LessonState(
          old.day,
          week: clear ? null : old.week,
          detail: clear ? null : old.detail,
          failure: error,
          retry: accessLost ? Refresh(old.day) : retry,
        ),
      );
    } finally {
      if (event is Refresh) {
        final pending = _afterRefresh;
        _afterRefresh = null;
        // Keep the original version and key. A conflicting edit must be rejected.
        if (pending != null && !isClosed && state.detail?.id == pending.id) {
          add(pending);
        }
      }
    }
  }
}
