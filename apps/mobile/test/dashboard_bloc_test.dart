import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:student_tracker/features/dashboard/domain/dashboard.dart';
import 'package:student_tracker/features/dashboard/presentation/dashboard_bloc.dart';

class _ControlledRepository implements DashboardRepository {
  final requests = <Completer<DashboardSummary>>[];
  final days = <DateTime>[];

  @override
  Future<DashboardSummary> load(DateTime day) {
    days.add(day);
    final result = Completer<DashboardSummary>();
    requests.add(result);
    return result.future;
  }
}

void main() {
  final day = DateTime(2026, 12, 19);
  late _ControlledRepository repository;
  late DashboardBloc bloc;

  DashboardSummary summary(int count) => DashboardSummary(
    day: day,
    teacher: 'Deniz',
    todayCount: count,
    studentCount: 12,
    weekCount: 18,
  );

  setUp(() async {
    repository = _ControlledRepository();
    bloc = DashboardBloc(repository, day);
    await Future<void>.delayed(Duration.zero);
  });
  tearDown(() => bloc.close());

  test('repository StateError leaves loading and allows retry', () async {
    repository.requests.single.completeError(StateError('bad response'));
    await Future<void>.delayed(Duration.zero);
    expect(bloc.state, isA<DashboardFailure>());
    bloc.add(const DashboardRequested());
    await Future<void>.delayed(Duration.zero);
    expect(repository.days, [day, day]);
    repository.requests.last.complete(summary(3));
    await Future<void>.delayed(Duration.zero);
    expect(bloc.state, isA<DashboardLoaded>());
  });

  test('close during loading ignores a late response', () async {
    await bloc.close();
    repository.requests.single.complete(summary(3));
    await Future<void>.delayed(Duration.zero);
    expect(bloc.isClosed, isTrue);
    expect(bloc.state, isA<DashboardLoading>());
  });

  for (final count in [0, 3]) {
    test('initial load preserves a summary with $count lessons', () async {
      expect(bloc.state, isA<DashboardLoading>());
      final result = summary(count);
      final next = bloc.stream.first;
      repository.requests.single.complete(result);
      final state = await next;
      if (count == 0) {
        expect((state as DashboardEmpty).summary, same(result));
      } else {
        expect((state as DashboardLoaded).summary, same(result));
      }
      expect(repository.days, [day]);
    });
  }

  for (final outcome in ['success', 'empty', 'failure']) {
    test(
      'retry to $outcome keeps day and ignores concurrent requests',
      () async {
        bloc.add(const DashboardRequested());
        await Future<void>.delayed(Duration.zero);
        final failure = bloc.stream.first;
        repository.requests.single.completeError(Exception('offline'));
        expect(await failure, isA<DashboardFailure>());

        final loading = bloc.stream.first;
        bloc
          ..add(const DashboardRequested())
          ..add(const DashboardRequested());
        expect(await loading, isA<DashboardLoading>());
        await Future<void>.delayed(Duration.zero);
        expect(repository.days, [day, day]);
        final retried = bloc.stream.first;
        if (outcome == 'failure') {
          repository.requests.last.completeError(Exception('offline'));
          expect(await retried, isA<DashboardFailure>());
        } else {
          repository.requests.last.complete(
            summary(outcome == 'success' ? 3 : 0),
          );
          expect(
            await retried,
            outcome == 'success'
                ? isA<DashboardLoaded>()
                : isA<DashboardEmpty>(),
          );
        }
      },
    );
  }
}
