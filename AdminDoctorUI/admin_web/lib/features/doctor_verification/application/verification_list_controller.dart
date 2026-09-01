import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/repositories/verification_repository.dart';
import 'verification_list_state.dart';

final adminVerificationRepoProvider = Provider(
  (ref) => AdminVerificationRepository(),
);

final verificationListControllerProvider =
    NotifierProvider<VerificationListController, VerificationListState>(
      VerificationListController.new,
    );

class VerificationListController extends Notifier<VerificationListState> {
  late final AdminVerificationRepository _repository;

  @override
  VerificationListState build() {
    _repository = ref.read(adminVerificationRepoProvider);
    _loadData();
    return VerificationListInitial();
  }

  Future<void> _loadData() async {
    state = VerificationListLoading();
    try {
      final data = await _repository.getPendingRequests();
      state = VerificationListLoaded(data);
    } catch (e) {
      state = VerificationListError(e.toString());
    }
  }

  Future<void> processRequest(
    String id,
    String status, {
    String? reason,
  }) async {
    if (state is! VerificationListLoaded) return;

    final currentRequests = (state as VerificationListLoaded).requests;

    try {
      await _repository.updateVerificationStatus(id, status, reason: reason);
      final updatedList = currentRequests.where((r) => r.id != id).toList();
      state = VerificationListLoaded(updatedList);
    } catch (e) {
      // Ignored for mock
    }
  }
}
