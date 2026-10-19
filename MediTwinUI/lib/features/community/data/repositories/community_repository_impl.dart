import 'dart:async';
import 'dart:convert';
import '../../../../core/auth/auth_session.dart';
import 'package:http/http.dart' as http;
import 'package:web_socket_channel/web_socket_channel.dart';
import '../../domain/models/community_post_model.dart';
import '../../domain/repositories/community_repository.dart';

class CommunityException implements Exception {
  const CommunityException(this.message);
  final String message;
  @override
  String toString() => message;
}

class CommunityRepositoryImpl implements CommunityRepository {
  CommunityRepositoryImpl({
    required String baseUrl,
    this.token = '',
    this.session,
    http.Client? client,
  }) : baseUrl = baseUrl.replaceAll(RegExp(r'/+$'), ''),
       _client = client ?? http.Client();
  final String baseUrl;
  final String token;
  final AuthSession? session;
  final http.Client _client;

  Future<dynamic> _request(
    String method,
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? query,
  }) async {
    try {
      if (session != null) {
        return await session!.request(method, path, body: body, query: query);
      }
      final uri = Uri.parse(
        '$baseUrl/api/v1$path',
      ).replace(queryParameters: query);
      final request = http.Request(method, uri)
        ..headers.addAll({
          'Content-Type': 'application/json',
          if (token.isNotEmpty) 'Authorization': 'Bearer $token',
        });
      if (body != null) request.body = jsonEncode(body);
      final response = await (() async => http.Response.fromStream(
        await _client.send(request),
      ))().timeout(const Duration(seconds: 20));
      final decoded = response.bodyBytes.isEmpty
          ? null
          : jsonDecode(utf8.decode(response.bodyBytes));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        final detail = decoded is Map ? decoded['detail'] : null;
        throw CommunityException(
          detail is String
              ? detail
              : 'Không thể hoàn tất thao tác. Vui lòng thử lại.',
        );
      }
      return decoded is Map && decoded.containsKey('success')
          ? decoded['data']
          : decoded;
    } on SessionException catch (error) {
      throw CommunityException(error.message);
    } on CommunityException {
      rethrow;
    } on FormatException {
      throw const CommunityException(
        'Dữ liệu phản hồi không hợp lệ. Vui lòng tải lại.',
      );
    } catch (_) {
      throw const CommunityException(
        'Không thể kết nối cộng đồng. Kiểm tra kết nối và thử lại.',
      );
    }
  }

  @override
  Future<List<CommunityTopic>> getTopics() async =>
      (await _request('GET', '/forum/topics') as List)
          .map((e) => CommunityTopic.fromJson(e as Map<String, dynamic>))
          .toList();
  @override
  Future<List<CommunityPost>> getPosts({
    String? query,
    String? topicId,
    String filter = 'all',
    int offset = 0,
    int limit = 30,
  }) async =>
      (await _request(
                'GET',
                '/forum/posts',
                query: {
                  'filter': filter,
                  'limit': '$limit',
                  'offset': '$offset',
                  if (query != null && query.isNotEmpty) 'q': query,
                  if (topicId != null && topicId.isNotEmpty)
                    'topic_id': topicId,
                },
              )
              as List)
          .map((e) => CommunityPost.fromJson(e as Map<String, dynamic>))
          .toList();
  @override
  Future<CommunityPost> getPost(String id) async {
    final post = CommunityPost.fromJson(
      await _request('GET', '/forum/posts/$id') as Map<String, dynamic>,
    );
    final comments =
        (await _request(
                  'GET',
                  '/forum/posts/$id/comments',
                  query: {'limit': '100'},
                )
                as List)
            .map((e) => CommunityComment.fromJson(e as Map<String, dynamic>))
            .toList();
    return post.copyWith(comments: comments, commentCount: post.commentCount);
  }

  @override
  Future<CommunityPost> createPost({
    required String topicId,
    required String title,
    required String content,
  }) async => CommunityPost.fromJson(
    await _request(
          'POST',
          '/forum/posts',
          body: {
            'topic_id': topicId,
            'title': title.trim(),
            'content': content.trim(),
          },
        )
        as Map<String, dynamic>,
  );
  @override
  Future<void> deletePost(String id) async {
    await _request('DELETE', '/forum/posts/$id');
  }

  @override
  Future<CommunityComment> addComment(String postId, String content) async =>
      CommunityComment.fromJson(
        await _request(
              'POST',
              '/forum/posts/$postId/comments',
              body: {'content': content.trim()},
            )
            as Map<String, dynamic>,
      );
  @override
  Future<void> toggleLike(String postId) async {
    await _request('POST', '/forum/posts/$postId/like');
  }

  @override
  Future<void> reportPost(String postId, String reason) async {
    await _request(
      'POST',
      '/forum/posts/$postId/report',
      body: {'reason': reason.trim()},
    );
  }

  @override
  Future<void> reportComment(String id, String reason) async {
    await _request(
      'POST',
      '/forum/comments/$id/report',
      body: {'reason': reason.trim()},
    );
  }

  @override
  Future<void> deleteComment(String id) async {
    await _request('DELETE', '/forum/comments/$id');
  }

  @override
  Future<void> editComment(String id, String content) async {
    await _request(
      'PATCH',
      '/forum/comments/$id',
      body: {'content': content.trim()},
    );
  }

  @override
  Future<void> editPost(
    String id, {
    required String title,
    required String content,
  }) async {
    await _request(
      'PATCH',
      '/forum/posts/$id',
      body: {'title': title.trim(), 'content': content.trim()},
    );
  }

  @override
  Future<List<CommunityDoctor>> getDoctors() async =>
      (await _request('GET', '/community/doctors') as List)
          .map((e) => CommunityDoctor.fromJson(e as Map<String, dynamic>))
          .toList();
  @override
  Future<List<CommunityConversation>> getConversations() async =>
      (await _request('GET', '/chat/conversations') as List)
          .map((e) => CommunityConversation.fromJson(e as Map<String, dynamic>))
          .toList();
  @override
  Future<CommunityConversation> getConversation(String id) async =>
      CommunityConversation.fromJson(
        await _request('GET', '/chat/conversations/$id')
            as Map<String, dynamic>,
      );
  @override
  Future<CommunityConversation> startConversation(
    String doctorId, {
    String? initialMessage,
  }) async => CommunityConversation.fromJson(
    await _request(
          'POST',
          '/chat/conversations',
          body: {
            'recipient_user_id': doctorId,
            if (initialMessage != null && initialMessage.trim().isNotEmpty)
              'initial_message': initialMessage.trim(),
          },
        )
        as Map<String, dynamic>,
  );
  @override
  Future<void> respondToConversation(String id, bool accept) async {
    await _request(
      'POST',
      '/chat/conversations/$id/respond',
      body: {'accept': accept},
    );
  }

  @override
  Future<List<CommunityMessage>> getMessages(
    String conversationId, {
    DateTime? before,
    int limit = 100,
  }) async =>
      (await _request(
                'GET',
                '/chat/conversations/$conversationId/messages',
                query: {
                  'limit': '$limit',
                  if (before != null)
                    'before': before.toUtc().toIso8601String(),
                },
              )
              as List)
          .map((e) => CommunityMessage.fromJson(e as Map<String, dynamic>))
          .toList();
  @override
  Future<CommunityMessage> sendMessage(
    String conversationId,
    String content, {
    String? attachmentType,
    String? attachmentId,
  }) async => CommunityMessage.fromJson(
    await _request(
          'POST',
          '/chat/conversations/$conversationId/messages',
          body: {
            'content': content.trim(),
            'attachment_type': ?attachmentType,
            'attachment_id': ?attachmentId,
          },
        )
        as Map<String, dynamic>,
  );
  @override
  Future<void> markRead(String conversationId) async {
    await _request('POST', '/chat/conversations/$conversationId/read');
  }

  @override
  Future<List<CommunityAttachment>> getAttachments() async =>
      (await _request('GET', '/chat/attachments') as List)
          .map((e) => CommunityAttachment.fromJson(e as Map<String, dynamic>))
          .toList();

  @override
  Stream<Map<String, dynamic>> watchEvents() {
    late StreamController<Map<String, dynamic>> controller;
    late void Function() connect;
    WebSocketChannel? channel;
    StreamSubscription<dynamic>? subscription;
    Timer? retry;
    bool closed = false;
    void reconnect() {
      if (closed || retry?.isActive == true) return;
      retry = Timer(const Duration(seconds: 5), () async {
        if (closed) return;
        if (session != null && !await session!.refresh()) return;
        if (!closed) connect();
      });
    }

    void onEvent(dynamic data) {
      try {
        final decoded = jsonDecode(data as String);
        if (decoded is Map<String, dynamic>) controller.add(decoded);
      } on FormatException {
        /* Ignore non-event keepalive frames. */
      }
    }

    Future<void> open() async {
      try {
        final uri = Uri.parse('$baseUrl/api/v1/chat/ws');
        channel = WebSocketChannel.connect(
          uri.replace(scheme: uri.scheme == 'https' ? 'wss' : 'ws'),
          protocols: ['meditwin', 'bearer.${session?.accessToken ?? token}'],
        );
        await channel!.ready;
        if (closed) {
          await channel!.sink.close();
          return;
        }
        // Reload persisted state after reconnecting to recover events missed offline.
        controller.add({'type': 'connection.restored'});
        subscription = channel!.stream.listen(
          onEvent,
          onError: (Object _) => reconnect(),
          onDone: reconnect,
          cancelOnError: true,
        );
      } catch (_) {
        reconnect();
      }
    }

    connect = () {
      open();
    };
    controller = StreamController<Map<String, dynamic>>(
      onListen: connect,
      onCancel: () async {
        closed = true;
        retry?.cancel();
        await subscription?.cancel();
        await channel?.sink.close();
      },
    );
    return controller.stream;
  }

  @override
  void dispose() {
    _client.close();
  }
}
