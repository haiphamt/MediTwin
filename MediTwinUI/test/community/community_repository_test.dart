import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:meditwin/features/community/data/repositories/community_repository_impl.dart';

const author = {
  'id': 'doctor-1',
  'display_name': 'Bác sĩ Ánh',
  'role': 'doctor',
  'is_verified_doctor': true,
};
const post = {
  'id': 'post-1',
  'topic_id': 'topic-1',
  'topic_name': 'Dùng thuốc an toàn',
  'title': 'Câu hỏi của tôi',
  'content': 'Nội dung câu hỏi',
  'author': author,
  'created_at': '2026-10-16T08:00:00Z',
  'likes_count': 2,
  'comments_count': 1,
  'liked_by_me': true,
  'is_answered': true,
  'can_delete': false,
};
const message = {
  'id': 'message-1',
  'sender_user_id': 'doctor-1',
  'sender': author,
  'content': 'Xin chào',
  'created_at': '2026-10-16T08:00:00Z',
  'read_at': null,
  'attachment_type': 'prescription_card',
  'attachment_id': 'prescription-1',
  'attachment': {'title': 'Thẻ đơn thuốc', 'items': []},
};
http.Response jsonResponse(Object body, [int status = 200]) =>
    http.Response.bytes(
      utf8.encode(
        jsonEncode(status < 400 ? {'success': true, 'data': body} : body),
      ),
      status,
    );

void main() {
  test(
    'feed sends server search and pagination and decodes Vietnamese authors',
    () async {
      final repository = CommunityRepositoryImpl(
        baseUrl: 'http://localhost:8000/',
        token: 'signed-test-token',
        client: MockClient((request) async {
          expect(request.url.path, '/api/v1/forum/posts');
          expect(request.url.queryParameters, {
            'filter': 'answered',
            'limit': '30',
            'offset': '30',
            'q': 'huyết áp',
            'topic_id': 'topic-1',
          });
          expect(request.headers['Authorization'], 'Bearer signed-test-token');
          expect(request.headers.containsKey('X-User-Id'), isFalse);
          expect(request.headers.containsKey('X-Role'), isFalse);
          return jsonResponse([post]);
        }),
      );
      addTearDown(repository.dispose);
      final result = await repository.getPosts(
        query: 'huyết áp',
        topicId: 'topic-1',
        filter: 'answered',
        offset: 30,
      );
      expect(result.single.authorName, 'Bác sĩ Ánh');
      expect(result.single.isVerifiedDoctor, isTrue);
      expect(result.single.commentCount, 1);
      expect(result.single.isLiked, isTrue);
    },
  );

  test(
    'detail loads persisted structured comments with server verified badge',
    () async {
      final repository = CommunityRepositoryImpl(
        baseUrl: 'http://localhost:8000',
        client: MockClient((request) async {
          return request.url.path.endsWith('/comments')
              ? jsonResponse([
                  {
                    'id': 'comment-1',
                    'author': author,
                    'content': 'Chào bạn',
                    'created_at': '2026-10-16T08:01:00Z',
                  },
                ])
              : jsonResponse(post);
        }),
      );
      addTearDown(repository.dispose);
      final result = await repository.getPost('post-1');
      expect(result.comments.single.content, 'Chào bạn');
      expect(result.comments.single.isVerifiedDoctor, isTrue);
      expect(result.comments.single.authorId, 'doctor-1');
    },
  );

  test(
    'attachment sends only selected reference and renders server snapshot',
    () async {
      final repository = CommunityRepositoryImpl(
        baseUrl: 'http://localhost:8000',
        client: MockClient((request) async {
          expect(jsonDecode(request.body), {
            'content': '',
            'attachment_type': 'prescription_card',
            'attachment_id': 'prescription-1',
          });
          return jsonResponse(message, 201);
        }),
      );
      addTearDown(repository.dispose);
      final result = await repository.sendMessage(
        'conversation-1',
        '  ',
        attachmentType: 'prescription_card',
        attachmentId: 'prescription-1',
      );
      expect(result.attachmentSnapshot?['title'], 'Thẻ đơn thuốc');
      expect(result.isRead, isFalse);
    },
  );

  test(
    'server refusal reaches caller instead of pretending a write succeeded',
    () async {
      final repository = CommunityRepositoryImpl(
        baseUrl: 'http://localhost:8000',
        client: MockClient(
          (request) async => jsonResponse({
            'detail': 'Cuộc trò chuyện chưa được chấp nhận.',
          }, 409),
        ),
      );
      addTearDown(repository.dispose);
      await expectLater(
        repository.sendMessage('pending', 'Xin chào'),
        throwsA(
          isA<CommunityException>().having(
            (e) => e.message,
            'message',
            'Cuộc trò chuyện chưa được chấp nhận.',
          ),
        ),
      );
    },
  );

  test(
    'malformed and unavailable responses produce actionable errors',
    () async {
      final repository = CommunityRepositoryImpl(
        baseUrl: 'http://localhost:8000',
        client: MockClient(
          (request) async => http.Response('invalid JSON', 200),
        ),
      );
      addTearDown(repository.dispose);
      await expectLater(
        repository.getTopics(),
        throwsA(isA<CommunityException>()),
      );
    },
  );
}
