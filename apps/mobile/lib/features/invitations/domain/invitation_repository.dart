enum InviteRole { student, guardian }

typedef Preview = ({String workspace, InviteRole role});
typedef Invitation = ({
  String id,
  InviteRole role,
  String email,
  DateTime expiresAt,
  bool linked,
});

typedef Issued = ({Invitation invitation, String code});

abstract interface class InvitationRepository {
  Future<List<Invitation>> list(String studentId);
  Future<Issued> create(String studentId, InviteRole role, String email);
  Future<void> revoke(String studentId, Invitation item);
  Future<Preview> preview(String code);
  Future<void> accept(String code);
}
