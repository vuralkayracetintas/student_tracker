import 'dart:async';
import 'dart:math';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../auth/domain/session_repository.dart';
import '../domain/student_repository.dart';

enum StudentView { list, form, profile, invitations }

class StudentsState {
  const StudentsState(
    this.view, {
    this.page,
    this.student,
    this.loading = false,
    this.error,
  });
  final StudentView view;
  final StudentPage? page;
  final Student? student;
  final bool loading;
  final Failure? error;
}

class StudentsCubit extends Cubit<StudentsState> {
  StudentsCubit(this._repository)
    : super(const StudentsState(StudentView.list));
  final StudentRepository _repository;
  Timer? _debounce;
  int _revision = 0;
  String _query = '';
  int _page = 1;
  String? _id;
  StudentDraft? _lastDraft;
  String? _requestId;
  String get query => _query;
  bool get saving => state.view == StudentView.form && state.loading;

  int _invalidate() {
    _debounce?.cancel();
    return ++_revision;
  }

  Future<void> _run(
    StudentView view,
    Future<StudentsState> Function() task,
  ) async {
    final revision = _invalidate();
    emit(StudentsState(view, loading: true));
    try {
      final result = await task();
      if (!isClosed && revision == _revision) emit(result);
    } catch (error) {
      if (!isClosed && revision == _revision) {
        emit(
          StudentsState(
            view,
            error: error is Failure ? error : Failure.unavailable,
          ),
        );
      }
    }
  }

  void search(String query) {
    if (state.view != StudentView.list) return;
    _invalidate();
    _query = query;
    _page = 1;
    emit(const StudentsState(StudentView.list, loading: true));
    _debounce = Timer(const Duration(milliseconds: 320), () => load());
  }

  Future<void> load({int? page}) {
    _page = page ?? _page;
    return _run(
      StudentView.list,
      () async => StudentsState(
        StudentView.list,
        page: await _repository.list(_query.trim(), _page),
      ),
    );
  }

  Future<void> show(String id) {
    _id = id;
    return _run(
      StudentView.profile,
      () async => StudentsState(
        StudentView.profile,
        student: await _repository.get(id),
      ),
    );
  }

  void invitations() {
    if (state.view == StudentView.profile && state.student != null) {
      emit(StudentsState(StudentView.invitations, student: state.student));
    }
  }

  void retry() {
    if (state.view == StudentView.profile) {
      show(_id!);
    } else {
      load();
    }
  }

  void add() {
    _invalidate();
    _lastDraft = null;
    _requestId = null;
    emit(const StudentsState(StudentView.form));
  }

  Future<void> save(StudentDraft draft) async {
    if (state.view != StudentView.form || saving) return;
    if (_lastDraft != draft) {
      final random = Random.secure();
      _requestId = List.generate(
        16,
        (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
      ).join();
      _lastDraft = draft;
    }
    await _run(StudentView.form, () async {
      final student = await _repository.create(draft, _requestId!);
      _query = '';
      _page = 1;
      _id = student.id;
      _lastDraft = null;
      _requestId = null;
      return StudentsState(StudentView.profile, student: student);
    });
  }

  void backToList() {
    if (saving) return;
    _lastDraft = null;
    _requestId = null;
    load();
  }

  @override
  Future<void> close() {
    _invalidate();
    return super.close();
  }
}
