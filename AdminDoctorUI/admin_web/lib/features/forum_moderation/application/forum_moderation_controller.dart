import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/repositories/forum_moderation_repository.dart';
import '../data/models/reported_post_model.dart';

final forumModerationRepoProvider = Provider(
  (ref) => ForumModerationRepository(),
);

class ForumModerationState {
  final bool isLoading;
  final List<ReportedPostModel> reports;
  final String? error;

  ForumModerationState({
    this.isLoading = true,
    this.reports = const [],
    this.error,
  });
}

final forumModerationControllerProvider =
    NotifierProvider<ForumModerationController, ForumModerationState>(
      ForumModerationController.new,
    );

class ForumModerationController extends Notifier<ForumModerationState> {
  late final ForumModerationRepository _repo;

  @override
  ForumModerationState build() {
    _repo = ref.read(forumModerationRepoProvider);
    _loadReports();
    return ForumModerationState();
  }

  Future<void> _loadReports() async {
    try {
      final reports = await _repo.getReports();
      state = ForumModerationState(isLoading: false, reports: reports);
    } catch (e) {
      state = ForumModerationState(isLoading: false, error: e.toString());
    }
  }

  Future<void> deletePost(String id) async {
    try {
      await _repo.deletePost(id);
      final updated = state.reports.where((r) => r.id != id).toList();
      state = ForumModerationState(isLoading: false, reports: updated);
    } catch (e) {
      // Ignore or log error
    }
  }

  Future<void> warnUser(String authorName, String postId) async {
    try {
      await _repo.warnUser(authorName);
      // Optional: remove post or just keep it
    } catch (e) {
      // Ignore or log error
    }
  }
}
