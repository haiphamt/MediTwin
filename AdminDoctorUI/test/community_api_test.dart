import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:meditwin/core/network/community_api.dart';
import 'package:meditwin/features/forum/data/repositories/forum_repository_impl.dart';
import 'package:meditwin/features/chat/data/repositories/chat_repository_impl.dart';

const doctor = {
  'id': 'doctor',
  'display_name': 'Bác sĩ Minh',
  'role': 'doctor',
  'is_verified_doctor': true,
};
const patient = {
  'id': 'patient',
  'display_name': 'Nguyễn Lan',
  'role': 'patient',
  'is_verified_doctor': false,
};
const timestamp = '2026-10-16T07:30:00Z';
Map<String, dynamic> postJson(String id) => {
  'id': id,
  'author': patient,
  'topic_id': 'topic',
  'topic_name': 'Sức khỏe',
  'title': 'Câu hỏi',
  'content': 'Nội dung tiếng Việt',
  'created_at': timestamp,
  'updated_at': timestamp,
  'comments_count': 2,
  'likes_count': 3,
  'liked_by_me': true,
  'is_answered': true,
  'is_answered_by_me': true,
};
Map<String, dynamic> commentJson(String id, {String? parentId}) => {
  'id': id,
  'post_id': 'post',
  'parent_comment_id': parentId,
  'author': doctor,
  'content': 'Câu trả lời',
  'created_at': timestamp,
};
Map<String, dynamic> messageJson() => {
  'id': 'message',
  'conversation_id': 'conversation',
  'sender_user_id': 'patient',
  'sender': patient,
  'content': 'Cảm ơn bác sĩ',
  'created_at': timestamp,
  'read_at': timestamp,
};
Map<String, dynamic> conversationJson() => {
  'id': 'conversation',
  'patient_user_id': 'patient',
  'doctor_user_id': 'doctor',
  'initiated_by_user_id': 'patient',
  'status': 'active',
  'source_type': 'forum',
  'participant': patient,
  'last_message': messageJson(),
  'unread_count': 1,
  'created_at': timestamp,
  'updated_at': timestamp,
};

http.Response utf8Response(String body, int status) => http.Response.bytes(
  utf8.encode(
    body.startsWith('<')
        ? body
        : jsonEncode({
            'success': status < 400,
            'data': jsonDecode(body),
            if (status >= 400) 'detail': jsonDecode(body)['detail'],
          }),
  ),
  status,
);

void main() {
  test(
    'forum sends bearer and pagination, preserves Vietnamese and verified nested comments',
    () async {
      final requests = <http.Request>[];
      final api = CommunityApi(
        token: 'signed-test-token',
        baseUrl: 'http://test.local/',
        client: MockClient((request) async {
          requests.add(request);
          expect(request.headers['Authorization'], 'Bearer signed-test-token');
          expect(request.headers.containsKey('X-User-Id'), isFalse);
          if (request.method == 'POST')
            return utf8Response(
              jsonEncode(commentJson('new', parentId: 'root')),
              201,
            );
          if (request.url.path.endsWith('/comments'))
            return utf8Response(
              jsonEncode([
                commentJson('child', parentId: 'root'),
                commentJson('root'),
                commentJson('grandchild', parentId: 'child'),
              ]),
              200,
            );
          return utf8Response(jsonEncode([postJson('post')]), 200);
        }),
      );
      final repository = ForumRepositoryImpl(api: api);
      final posts = await repository.getPosts(
        filter: 'answered',
        query: 'sức khỏe',
        offset: 30,
      );
      expect(posts.single.content, 'Nội dung tiếng Việt');
      expect(posts.single.likedByMe, isTrue);
      expect(posts.single.isAnsweredByMe, isTrue);
      expect(requests.first.url.queryParameters, containsPair('offset', '30'));
      expect(requests.first.url.queryParameters, containsPair('q', 'sức khỏe'));
      final comments = await repository.getComments('post');
      expect(
        comments.single.replies.single.replies.single.commentID,
        'grandchild',
      );
      expect(comments.single.isAuthorVerified, isTrue);
      await repository.submitComment(
        'post',
        '  Trả lời mới  ',
        parentCommentID: 'root',
      );
      expect(jsonDecode(requests.last.body), {
        'content': 'Trả lời mới',
        'parent_comment_id': 'root',
      });
    },
  );

  test(
    'chat maps patient initiated conversation and read receipts; posts real invite payload',
    () async {
      final requests = <http.Request>[];
      final api = CommunityApi(
        token: 'signed-test-token',
        client: MockClient((request) async {
          requests.add(request);
          if (request.url.path.endsWith('/messages'))
            return utf8Response(jsonEncode([messageJson()]), 200);
          if (request.url.path.endsWith('/read'))
            return utf8Response('{"unread_count":0}', 200);
          if (request.url.path.endsWith('/patients'))
            return utf8Response(jsonEncode([patient]), 200);
          return utf8Response(jsonEncode(conversationJson()), 201);
        }),
      );
      final repository = ChatRepositoryImpl(api: api);
      final conversation = await repository.startNewConversation(
        'patient',
        '  Xin chào  ',
      );
      expect(conversation.initiatorUserID, 'patient');
      expect(conversation.recipientUserID, 'doctor');
      expect(conversation.partnerName, 'Nguyễn Lan');
      expect(conversation.lastMessageContent, 'Cảm ơn bác sĩ');
      expect(jsonDecode(requests.single.body), {
        'recipient_user_id': 'patient',
        'initial_message': 'Xin chào',
      });
      final messages = await repository.getMessages(
        'conversation',
        before: DateTime.parse(timestamp),
      );
      expect(messages.single.isRead, isTrue);
      expect(
        requests.last.url.queryParameters['before'],
        DateTime.parse(timestamp).toIso8601String(),
      );
      await repository.markAsRead('conversation');
      expect(requests.last.method, 'POST');
      expect((await repository.searchPatients('Lan')).single.userID, 'patient');
    },
  );

  test(
    'missing signed session stops before network and server errors are actionable',
    () async {
      final noIdentity = CommunityApi(
        token: null,
        client: MockClient((_) async => fail('Network should not be called')),
      );
      await expectLater(
        noIdentity.get('/forum/topics'),
        throwsA(
          isA<CommunityApiException>().having(
            (e) => e.message,
            'message',
            contains('đăng nhập'),
          ),
        ),
      );
      final forbidden = CommunityApi(
        token: 'signed-test-token',
        client: MockClient(
          (_) async =>
              utf8Response('{"detail":"Doctor verification required"}', 403),
        ),
      );
      await expectLater(
        forbidden.get('/forum/posts'),
        throwsA(
          isA<CommunityApiException>()
              .having((e) => e.statusCode, 'status', 403)
              .having(
                (e) => e.message,
                'message',
                'Doctor verification required',
              ),
        ),
      );
      final malformed = CommunityApi(
        token: 'signed-test-token',
        client: MockClient((_) async => utf8Response('<html>Oops</html>', 502)),
      );
      await expectLater(
        malformed.get('/forum/posts'),
        throwsA(
          isA<CommunityApiException>().having(
            (e) => e.message,
            'message',
            contains('không hợp lệ'),
          ),
        ),
      );
    },
  );
}
