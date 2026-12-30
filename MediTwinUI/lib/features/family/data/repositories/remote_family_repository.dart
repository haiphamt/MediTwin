import '../../../../core/auth/auth_session.dart';
import '../../domain/models/family_model.dart';
import '../../domain/models/family_member_model.dart';
import '../../domain/repositories/family_repository.dart';

class RemoteFamilyRepository implements FamilyRepository {
  RemoteFamilyRepository({AuthSession? session})
    : _session = session ?? authSession;
  final AuthSession _session;

  Future<List<T>> _list<T>(
    String path,
    T Function(Map<String, dynamic>) decode,
  ) async {
    final data = await _session.request('GET', path) as List;
    return data.map((entry) => decode(entry as Map<String, dynamic>)).toList();
  }

  @override
  Future<List<FamilyModel>> getFamilies() =>
      _list('/family', FamilyModel.fromJson);

  @override
  Future<FamilyModel> createFamily(String name) async => FamilyModel.fromJson(
    await _session.request('POST', '/family', body: {'familyName': name})
        as Map<String, dynamic>,
  );

  @override
  Future<List<FamilyMemberModel>> getMembers(String familyId) =>
      _list('/family/$familyId/members', FamilyMemberModel.fromJson);

  @override
  Future<String> inviteMember(String familyId, String email) async {
    final data =
        await _session.request(
              'POST',
              '/family/$familyId/invitations',
              body: {'inviteeEmail': email},
            )
            as Map;
    return data['invitationCode'] as String;
  }

  @override
  Future<String> acceptInvitation(String code) async {
    final data =
        await _session.request(
              'POST',
              '/family/invitations/accept',
              body: {'invitationCode': code},
            )
            as Map;
    return data['familyId'] as String;
  }

  @override
  Future<void> removeMember(String familyId, String memberId) async {
    await _session.request('DELETE', '/family/$familyId/members/$memberId');
  }

  @override
  Future<void> setCaregiver(
    String familyId,
    String memberId,
    bool enabled,
  ) async {
    await _session.request(
      enabled ? 'PUT' : 'DELETE',
      '/family/$familyId/members/$memberId/caregiver',
    );
  }

  @override
  Future<void> leaveFamily(String familyId) async {
    await _session.request('DELETE', '/family/$familyId/membership');
  }

  @override
  Future<void> deleteFamily(String familyId) async {
    await _session.request('DELETE', '/family/$familyId');
  }

  String _cabinet(String familyId) => '/family/$familyId/cabinet/items';

  @override
  Future<List<FamilyStockItem>> getItems(String familyId) =>
      _list(_cabinet(familyId), FamilyStockItem.fromJson);

  @override
  Future<void> addItem(
    String familyId,
    String name,
    String unit,
    num quantity,
  ) async {
    await _session.request(
      'POST',
      _cabinet(familyId),
      body: {'name': name, 'unit': unit, 'quantity': quantity},
    );
  }

  @override
  Future<void> editItem(
    String familyId,
    String id,
    String name,
    String unit,
  ) async {
    await _session.request(
      'PATCH',
      '${_cabinet(familyId)}/$id',
      body: {'name': name, 'unit': unit},
    );
  }

  @override
  Future<void> adjustItem(String familyId, String id, num delta) async {
    await _session.request(
      'PATCH',
      '${_cabinet(familyId)}/$id/stock',
      body: {'delta': delta},
    );
  }

  @override
  Future<void> deleteItem(String familyId, String id) async {
    await _session.request('DELETE', '${_cabinet(familyId)}/$id');
  }

  @override
  Future<List<FamilyStockMovement>> getHistory(String familyId, String id) =>
      _list('${_cabinet(familyId)}/$id/history', FamilyStockMovement.fromJson);
}
