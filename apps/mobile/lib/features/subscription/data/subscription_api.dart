import '../../auth/data/session_api.dart';
import '../domain/subscription.dart';

class SubscriptionApi implements SubscriptionRepository {
  SubscriptionApi(this.api);
  final SessionApi api;

  @override
  Future<Subscription?> read() async {
    final data = await api.authenticated('/subscription');
    final row = data['membership'] as Map<String, dynamic>?;
    if (row == null) return null;
    return (
      plan: Plan.values.byName(row['plan']),
      active: row['active'] as bool,
      renews: row['renews'] as bool,
      endsAt: DateTime.parse(row['endsAt']).toLocal(),
    );
  }
}
