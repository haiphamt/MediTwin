import '../models/family_model.dart';
import '../models/family_member_model.dart';

abstract class FamilyRepository {
  Future<List<FamilyModel>> getFamilies();
  Future<FamilyModel> createFamily(String name);
  Future<List<FamilyMemberModel>> getMembers(String familyId);
  Future<String> inviteMember(String familyId, String email);
  Future<String> acceptInvitation(String code);
  Future<void> removeMember(String familyId, String memberId);
  Future<void> setCaregiver(String familyId, String memberId, bool enabled);
  Future<void> leaveFamily(String familyId);
  Future<void> deleteFamily(String familyId);
  Future<List<FamilyStockItem>> getItems(String familyId);
  Future<void> addItem(String familyId, String name, String unit, num quantity);
  Future<void> editItem(String familyId, String id, String name, String unit);
  Future<void> adjustItem(String familyId, String id, num delta);
  Future<void> deleteItem(String familyId, String id);
  Future<List<FamilyStockMovement>> getHistory(String familyId, String id);
}
