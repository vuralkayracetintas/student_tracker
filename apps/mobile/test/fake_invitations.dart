import 'package:student_tracker/features/invitations/domain/invitation_repository.dart';

class FakeInvitations implements InvitationRepository {
  final entries = <Invitation>[];
  static const code = 'ABCD2345EFGH6789';
  int accepts = 0;
  int creates = 0;
  int previews = 0;

  @override
  Future<List<Invitation>> list(String studentId) async => entries.toList();

  @override
  Future<Issued> create(String studentId, InviteRole role, String email) async {
    final invitation = (
      id: 'i${++creates}',
      role: role,
      email: email,
      linked: false,
      expiresAt: DateTime(2027),
    );
    entries.add(invitation);
    return (invitation: invitation, code: code);
  }

  @override
  Future<void> revoke(String studentId, Invitation item) async =>
      entries.removeWhere((e) => e.id == item.id);

  @override
  Future<Preview> preview(String code) async {
    previews++;
    return (workspace: 'Örnek alan', role: InviteRole.guardian);
  }

  @override
  Future<void> accept(String code) async {
    accepts++;
  }
}
