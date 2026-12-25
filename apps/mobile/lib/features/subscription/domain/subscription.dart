/// A [gift] was given without a purchase and never renews.
enum Plan { monthly, yearly, gift }

/// The app membership of a teacher. Never related to lesson payments.
/// [renews] is false after a cancellation, which keeps access until [endsAt].
typedef Subscription = ({Plan plan, bool active, bool renews, DateTime endsAt});

abstract interface class SubscriptionRepository {
  /// Null when the account never had a membership.
  Future<Subscription?> read();
}
