import '../models/reported_post_model.dart';

class ForumModerationRepository {
  Future<List<ReportedPostModel>> getReports() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return [
      ReportedPostModel(
        id: 'p1',
        type: 'post',
        content: 'Thuốc này mua ở đâu không cần đơn bác sĩ?',
        authorName: 'User X',
        reportReason: 'Hỏi mua thuốc trái phép',
      ),
      ReportedPostModel(
        id: 'p2',
        type: 'reply',
        content: 'Cứ uống đại đi bạn, không sao đâu.',
        authorName: 'User Y',
        reportReason: 'Tư vấn sai lệch y khoa',
      ),
    ];
  }

  Future<void> deletePost(String id) async {
    await Future.delayed(const Duration(milliseconds: 500));
  }

  Future<void> warnUser(String authorName) async {
    await Future.delayed(const Duration(milliseconds: 500));
  }
}
