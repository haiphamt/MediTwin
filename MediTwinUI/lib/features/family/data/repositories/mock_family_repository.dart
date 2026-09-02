import '../../domain/models/family_model.dart';
import '../../domain/models/family_member_model.dart';
import '../../domain/repositories/family_repository.dart';

class MockFamilyRepositoryImpl implements FamilyRepository {
  static final List<FamilyModel> _families = [
    const FamilyModel(
      id: 'f1',
      name: 'Gia đình Nguyễn',
      memberCount: 2,
      role: 'Owner',
    ),
    const FamilyModel(
      id: 'f2',
      name: 'Gia đình Nhà ngoại',
      memberCount: 2,
      role: 'Member',
    ),
    const FamilyModel(
      id: 'f3',
      name: 'Gia đình Ông bà',
      memberCount: 2,
      role: 'Member',
    ),
  ];

  static final Map<String, List<FamilyMemberModel>> _membersMap = {
    'f1': [
      const FamilyMemberModel(
        name: 'Nguyễn Văn A',
        role: 'Quản lý',
        avatarColorHex: '#2196F3',
        isMe: true,
        canViewMedicine: true,
        canViewLabs: true,
        canReceiveReminders: true,
      ),
      const FamilyMemberModel(
        name: 'Trần Thị B',
        role: 'Thành viên',
        avatarColorHex: '#E91E63',
        isMe: false,
        canViewMedicine: true,
        canViewLabs: false,
        canReceiveReminders: true,
        hasSharedMedicine: true,
        hasSharedReminders: true,
        isRemindersEnabled: false,
      ),
    ],
    'f2': [
      const FamilyMemberModel(
        name: 'Trần Văn C',
        role: 'Quản lý',
        avatarColorHex: '#4CAF50',
        isMe: false,
        canViewMedicine: true,
        canViewLabs: false,
      ),
      const FamilyMemberModel(
        name: 'Nguyễn Văn A',
        role: 'Thành viên',
        avatarColorHex: '#2196F3',
        isMe: true,
        canViewMedicine: true,
        canViewLabs: false,
      ),
    ],
    'f3': [
      const FamilyMemberModel(
        name: 'Lê Văn D',
        role: 'Quản lý',
        avatarColorHex: '#FF9800',
        isMe: false,
        canViewMedicine: true,
        canViewLabs: true,
      ),
      const FamilyMemberModel(
        name: 'Nguyễn Văn A',
        role: 'Thành viên',
        avatarColorHex: '#2196F3',
        isMe: true,
        canViewMedicine: true,
        canViewLabs: false,
      ),
    ],
  };

  @override
  Future<List<FamilyModel>> getFamilies() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return List.from(_families);
  }

  @override
  Future<void> addFamily(FamilyModel family) async {
    await Future.delayed(const Duration(milliseconds: 200));
    _families.add(family);
    _membersMap[family.id] = [
      const FamilyMemberModel(
        name: 'Nguyễn Văn A',
        role: 'Quản lý',
        avatarColorHex: '#2196F3',
        isMe: true,
        canViewMedicine: true,
        canViewLabs: true,
      ),
    ];
  }

  @override
  Future<List<FamilyMemberModel>> getMembers(String familyId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return List.from(_membersMap[familyId] ?? []);
  }

  @override
  Future<void> addMember(String familyId, FamilyMemberModel member) async {
    await Future.delayed(const Duration(milliseconds: 100));
    if (!_membersMap.containsKey(familyId)) {
      _membersMap[familyId] = [];
    }
    _membersMap[familyId]!.add(member);

    final idx = _families.indexWhere((f) => f.id == familyId);
    if (idx != -1) {
      _families[idx] = _families[idx].copyWith(
        memberCount: _membersMap[familyId]!.length,
      );
    }
  }

  @override
  Future<void> updateMember(
    String familyId,
    int index,
    FamilyMemberModel member,
  ) async {
    await Future.delayed(const Duration(milliseconds: 100));
    if (_membersMap.containsKey(familyId) &&
        index < _membersMap[familyId]!.length) {
      _membersMap[familyId]![index] = member;
    }
  }

  @override
  Future<void> removeMember(String familyId, int index) async {
    await Future.delayed(const Duration(milliseconds: 100));
    if (_membersMap.containsKey(familyId) &&
        index < _membersMap[familyId]!.length) {
      _membersMap[familyId]!.removeAt(index);

      final idx = _families.indexWhere((f) => f.id == familyId);
      if (idx != -1) {
        _families[idx] = _families[idx].copyWith(
          memberCount: _membersMap[familyId]!.length,
        );
      }
    }
  }

  @override
  Future<void> deleteFamily(String familyId) async {
    await Future.delayed(const Duration(milliseconds: 100));
    _families.removeWhere((f) => f.id == familyId);
    _membersMap.remove(familyId);
  }
}
