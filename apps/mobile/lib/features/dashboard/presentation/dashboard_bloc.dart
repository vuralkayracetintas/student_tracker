import 'package:flutter_bloc/flutter_bloc.dart';

import '../../auth/domain/session_repository.dart';
import '../domain/dashboard.dart';

sealed class DashboardState {
  const DashboardState();
}

final class DashboardLoading extends DashboardState {
  const DashboardLoading();
}

final class DashboardFailure extends DashboardState {
  const DashboardFailure([this.reason]);
  final Failure? reason;
}

final class DashboardLoaded extends DashboardState {
  const DashboardLoaded(this.summary);
  final DashboardSummary summary;
}

final class DashboardEmpty extends DashboardState {
  const DashboardEmpty(this.summary);
  final DashboardSummary summary;
}

final class DashboardRequested {
  const DashboardRequested();
}

class DashboardBloc extends Bloc<DashboardRequested, DashboardState> {
  DashboardBloc(this._repository, this.day) : super(const DashboardLoading()) {
    on<DashboardRequested>(_load);
    add(const DashboardRequested());
  }

  // Longer than the eight-second slow demo. A timed-out response cannot
  // replace a newer retry result, even if the underlying work finishes later.
  static const _requestTimeout = Duration(seconds: 15);

  final DashboardRepository _repository;
  final DateTime day;
  bool _inFlight = false;

  Future<void> _load(
    DashboardRequested event,
    Emitter<DashboardState> emit,
  ) async {
    if (_inFlight) return;
    _inFlight = true;
    emit(const DashboardLoading());
    final DashboardSummary summary;
    try {
      summary = await _repository.load(day).timeout(_requestTimeout);
    } catch (error, stackTrace) {
      if (emit.isDone) return;
      if (error is Failure) {
        emit(DashboardFailure(error));
        return;
      }
      emit(const DashboardFailure());
      addError(error, stackTrace);
      return;
    } finally {
      _inFlight = false;
    }
    if (emit.isDone) return;
    emit(
      summary.todayCount == 0
          ? DashboardEmpty(summary)
          : DashboardLoaded(summary),
    );
  }
}
