import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/family_model.dart';
import '../../domain/models/family_member_model.dart';
import '../../domain/repositories/family_repository.dart';
import '../../data/repositories/mock_family_repository.dart';

final familyRepositoryProvider = Provider<FamilyRepository>((ref) {
  return MockFamilyRepositoryImpl();
});

final familyListProvider = FutureProvider<List<FamilyModel>>((ref) async {
  return ref.watch(familyRepositoryProvider).getFamilies();
});

final familyMembersProvider =
    FutureProvider.family<List<FamilyMemberModel>, String>((
      ref,
      familyId,
    ) async {
      return ref.watch(familyRepositoryProvider).getMembers(familyId);
    });
