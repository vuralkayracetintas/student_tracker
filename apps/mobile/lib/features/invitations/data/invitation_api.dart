import '../../auth/data/session_api.dart';
import '../domain/invitation_repository.dart';

class InvitationApi implements InvitationRepository {
  InvitationApi(this._session);
  final SessionApi _session;

  String _path(String studentId) =>
      '/students/${Uri.encodeComponent(studentId)}/invitations';
  Invitation _parse(Map<String, dynamic> item) => (
    id: item['id'] as String,
    role: InviteRole.values.byName(item['role']),
    email: item['email'] as String,
    linked: item['linked'] as bool,
    expiresAt: DateTime.parse(item['expiresAt'] as String),
  );

  @override
  Future<List<Invitation>> list(String studentId) async {
    final result = await _session.authenticated(_path(studentId));
    return [for (final row in result['items'] as List) _parse(row)];
  }

  @override
  Future<Issued> create(String studentId, InviteRole role, String email) async {
    final result = await _session.authenticated(
      _path(studentId),
      body: {'role': role.name, 'email': email},
    );
    return (
      invitation: _parse(result['invitation']),
      code: result['code'] as String,
    );
  }

  @override
  Future<void> revoke(String studentId, Invitation item) async {
    await _session.authenticated(
      '${_path(studentId)}/${Uri.encodeComponent(item.id)}/revoke',
      body: {'linked': item.linked},
    );
  }

  @override
  Future<Preview> preview(String code) async {
    final data = await _session.authenticated(
      '/invitations/preview',
      body: {'code': code},
    );
    return (
      workspace: data['workspace'] as String,
      role: InviteRole.values.byName(data['role']),
    );
  }

  @override
  Future<void> accept(String code) async {
    await _session.authenticated('/invitations/accept', body: {'code': code});
  }
}
