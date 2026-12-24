import 'package:flutter_bloc/flutter_bloc.dart';

import '../../auth/domain/session_repository.dart';
import '../domain/report.dart';

typedef ReportState = ({StudentReport? report, Failure? failure});

class ReportCubit extends Cubit<ReportState> {
  ReportCubit(this.repository, this.studentId)
    : super((report: null, failure: null)) {
    load();
  }
  final ReportRepository repository;
  final String studentId;

  Future<void> load() async {
    emit((report: null, failure: null));
    ReportState next;
    try {
      next = (report: await repository.report(studentId), failure: null);
    } catch (e) {
      next = (report: null, failure: e is Failure ? e : Failure.unavailable);
    }
    if (!isClosed) emit(next);
  }
}

/// [file] is null while it is prepared, or when that failed. [saved] is the
/// outcome of the last save, and stays when fresher data replaces the file.
class ExportState {
  const ExportState({
    this.file,
    this.failed = false,
    this.failure,
    this.saving = false,
    this.saved,
  });
  final ReportFile? file;
  final bool failed, saving;
  final Failure? failure;
  final bool? saved;
  bool get preparing => file == null && !failed;
}

/// Prepares one file at a time and hands it to the device's save dialog.
class ExportCubit extends Cubit<ExportState> {
  ExportCubit(this.saver) : super(const ExportState());
  final FileSaver saver;
  // A slower earlier file must never replace the one chosen last.
  int _turn = 0;

  Future<void> prepare(
    Future<ReportFile> Function() build, {
    bool refresh = false,
  }) async {
    final turn = ++_turn;
    emit(
      ExportState(saving: state.saving, saved: refresh ? state.saved : null),
    );
    ReportFile? file;
    Failure? failure;
    try {
      file = await build();
    } catch (e) {
      if (e is Failure) failure = e;
    }
    if (isClosed || turn != _turn) return;
    emit(
      ExportState(
        file: file,
        failed: file == null,
        failure: failure,
        saving: state.saving,
        saved: state.saved,
      ),
    );
  }

  Future<void> save() async {
    final file = state.file;
    if (file == null || state.saving) return;
    emit(ExportState(file: file, saving: true));
    bool? saved;
    try {
      // Null after cancelling: nothing happened, so nothing is reported.
      saved = await saver.save(file) ? true : null;
    } catch (_) {
      saved = false;
    }
    if (isClosed) return;
    emit(
      ExportState(
        file: state.file,
        failed: state.failed,
        failure: state.failure,
        saved: saved,
      ),
    );
  }
}
