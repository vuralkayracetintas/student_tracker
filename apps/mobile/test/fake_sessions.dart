import 'package:student_tracker/features/account/domain/account.dart';
import 'package:student_tracker/features/auth/domain/session_repository.dart';

class FakeSessions implements SessionRepository {
  FakeSessions([this.value]);
  static const teacher = Account(
    'teacher@example.test',
    [
      Membership('a', 'Alan A', [Role.teacher]),
    ],
    (membershipId: 'a', role: Role.teacher),
  );
  Account? value;
  int calls = 0;

  @override
  Future<Account?> restore() async => value;
  @override
  Future<void> logout() async {
    value = null;
  }

  @override
  Future<void> select(Choice choice) async {
    calls++;
    if (!value!.choices.contains(choice)) throw Failure.forbidden;
    value = Account(value!.email, value!.memberships, choice);
  }

  @override
  Future<void> createWorkspace(String name) async {
    value = Account(value!.email, [
      Membership('a', name, [Role.teacher]),
    ], null);
  }

  @override
  Future<void> login(String email, String password) async {
    value = Account(email, [], null);
  }

  @override
  Future<void> register(String email, String password) async {}
  @override
  Future<void> verify(String code, String password) async {}
  @override
  Future<void> forgot(String email) async {}
  @override
  Future<void> reset(String code, String password) async {}
}
