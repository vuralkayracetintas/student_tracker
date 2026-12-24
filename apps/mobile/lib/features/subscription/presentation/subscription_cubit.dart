import 'package:flutter_bloc/flutter_bloc.dart';

import '../../auth/domain/session_repository.dart';
import '../domain/subscription.dart';

typedef SubscriptionState = ({
  bool loading,
  Subscription? value,
  Failure? failure,
});

class SubscriptionCubit extends Cubit<SubscriptionState> {
  SubscriptionCubit(this.repository)
    : super((loading: true, value: null, failure: null)) {
    load();
  }
  final SubscriptionRepository repository;

  Future<void> load() async {
    emit((loading: true, value: null, failure: null));
    SubscriptionState next;
    try {
      next = (loading: false, value: await repository.read(), failure: null);
    } catch (e) {
      next = (
        loading: false,
        value: null,
        failure: e is Failure ? e : Failure.unavailable,
      );
    }
    if (!isClosed) emit(next);
  }
}
