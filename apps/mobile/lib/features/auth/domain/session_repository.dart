import '../../account/domain/account.dart';

enum Failure implements Exception {
  credentials,
  code,
  invalid,
  forbidden,
  expired,
  offline,
  limit,
  conflict,
  packageEmpty,
  durationRequired,
  storage,
  unavailable,
  notFound,
  localLogout,
  incompleteLogout,
}

class PackageEmptyFailure implements Exception {
  const PackageEmptyFailure(this.lessonIds);
  final List<String> lessonIds;
}

abstract interface class SessionRepository {
  Future<Account?> restore();
  Future<void> register(String email, String password);
  Future<void> verify(String code, String password);
  Future<void> forgot(String email);
  Future<void> reset(String code, String password);
  Future<void> login(String email, String password);
  Future<void> createWorkspace(String name);
  Future<void> select(Choice choice);
  Future<void> logout();
}
