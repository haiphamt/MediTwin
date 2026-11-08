import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/auth/auth_session.dart';
import '../../../../core/notifications/mobile_sync_service.dart';
import '../../../../core/notifications/notification_service.dart';
import '../../../../core/providers/user_provider.dart';
import '../../../medicine/data/repositories/local_medicine_repository.dart';
import '../../../medicine/data/repositories/mock_medicine_repository.dart';
import '../../../medicine/presentation/providers/medicine_list_provider.dart';
import '../../data/repositories/adherence_repository.dart';
import '../../domain/models/adherence_summary.dart';

final adherenceRepositoryProvider = Provider((ref) => AdherenceRepository());

final adherenceProvider = FutureProvider.autoDispose<AdherenceSummary>((
  ref,
) async {
  final user = ref.watch(userProvider);
  ref.watch(medicineListProvider);
  final timer = Timer.periodic(
    const Duration(minutes: 1),
    (_) => ref.invalidateSelf(),
  );
  final sync = MobileSyncService.changes.stream.listen(
    (_) => ref.invalidateSelf(),
  );
  final notifications = NotificationService.instance.changes.stream.listen(
    (_) => ref.invalidateSelf(),
  );
  ref.onDispose(() {
    timer.cancel();
    sync.cancel();
    notifications.cancel();
  });
  if (user == null || user.profileId == null) {
    throw StateError('Vui lòng đăng nhập lại');
  }
  final medicine = ref.watch(medicineRepositoryProvider);
  final remote = ref.watch(adherenceRepositoryProvider);
  AdherenceSummary? local;
  if (medicine is LocalMedicineRepository) {
    local = await medicine.adherenceSummary();
    if (local.hasPendingChanges) {
      unawaited(MobileSyncService.flush());
      return local;
    }
  }
  try {
    return await remote.fetch(user.profileId!);
  } on SessionException catch (error) {
    if (local == null || const {401, 403}.contains(error.statusCode)) rethrow;
    return local;
  }
});
