import '../../domain/entities/forum_entities.dart';
import '../../domain/repositories/forum_repository.dart';

class ForumRepositoryImpl implements ForumRepository {
  @override
  Future<List<Post>> getPosts({String filter = 'all'}) async {
    // TODO: implement real API call
    throw UnimplementedError('API chưa sẵn sàng');
  }

  @override
  Future<Post> getPostDetails(String postID) async {
    // TODO: implement real API call
    throw UnimplementedError('API chưa sẵn sàng');
  }

  @override
  Future<List<Comment>> getComments(String postID) async {
    // TODO: implement real API call
    throw UnimplementedError('API chưa sẵn sàng');
  }

  @override
  Future<Comment> submitComment(
    String postID,
    String content, {
    String? parentCommentID,
  }) async {
    // TODO: implement real API call
    throw UnimplementedError('API chưa sẵn sàng');
  }
}
