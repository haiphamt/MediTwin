import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/family_model.dart';
import '../../domain/models/family_member_model.dart';
import '../../domain/repositories/family_repository.dart';
import '../../data/repositories/remote_family_repository.dart';
import '../../../../core/providers/user_provider.dart';

final familyRepositoryProvider = Provider<FamilyRepository>((ref) {
  ref.watch(userProvider.select((user) => user?.id));
  return RemoteFamilyRepository();
});

final familyListProvider = FutureProvider.autoDispose<List<FamilyModel>>((
  ref,
) async {
  return ref.watch(familyRepositoryProvider).getFamilies();
});

final familyMembersProvider = FutureProvider.autoDispose
    .family<List<FamilyMemberModel>, String>((ref, familyId) async {
      return ref.watch(familyRepositoryProvider).getMembers(familyId);
    });

final familyStockProvider = FutureProvider.autoDispose
    .family<List<FamilyStockItem>, String>((ref, id) {
      return ref.watch(familyRepositoryProvider).getItems(id);
    });
