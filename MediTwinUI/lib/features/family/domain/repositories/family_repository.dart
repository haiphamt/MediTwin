import '../models/family_model.dart';
import '../models/family_member_model.dart';

abstract class FamilyRepository {
  Future<List<FamilyModel>> getFamilies();
  Future<void> addFamily(FamilyModel family);
  Future<List<FamilyMemberModel>> getMembers(String familyId);
  Future<void> addMember(String familyId, FamilyMemberModel member);
  Future<void> updateMember(
    String familyId,
    int index,
    FamilyMemberModel member,
  );
  Future<void> removeMember(String familyId, int index);
  Future<void> deleteFamily(String familyId);
}
