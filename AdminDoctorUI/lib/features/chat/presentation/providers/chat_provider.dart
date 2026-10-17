import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/community_api.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../domain/entities/chat_entities.dart';
import '../../domain/repositories/chat_repository.dart';
import '../../data/repositories/chat_repository_impl.dart';

final communityCurrentUserIdProvider = Provider<String>(
  (ref) => ref.watch(authProvider).user?.userID ?? '',
);
final chatRepoProvider = Provider<ChatRepository>((ref) {
  ref.watch(communityCurrentUserIdProvider);
  return ChatRepositoryImpl(api: ref.watch(communityApiProvider));
});

class ChatListState {
  final bool isLoading;
  final List<Conversation>? conversations;
  final String? error;
  const ChatListState({this.isLoading = false, this.conversations, this.error});
  ChatListState copyWith({
    bool? isLoading,
    List<Conversation>? conversations,
    String? error,
  }) => ChatListState(
    isLoading: isLoading ?? this.isLoading,
    conversations: conversations ?? this.conversations,
    error: error,
  );
}

class ChatListNotifier extends Notifier<ChatListState> {
  int _generation = 0;
  bool _loading = false;
  bool _disposed = false;
  @override
  ChatListState build() {
    ref.watch(chatRepoProvider);
    _disposed = false;
    _loading = false;
    ++_generation;
    ref.onDispose(() => _disposed = true);
    Future.microtask(loadConversations);
    return const ChatListState(isLoading: true);
  }

  Future<void> loadConversations({bool silent = false}) async {
    if (_loading || _disposed) return;
    _loading = true;
    final generation = _generation;
    state = state.copyWith(isLoading: !silent);
    try {
      final conversations = await ref.read(chatRepoProvider).getConversations();
      if (!_disposed && generation == _generation)
        state = state.copyWith(isLoading: false, conversations: conversations);
    } catch (e) {
      if (!_disposed && generation == _generation)
        state = state.copyWith(
          isLoading: false,
          error: e.toString().replaceAll('Exception: ', ''),
        );
    } finally {
      if (generation == _generation) _loading = false;
    }
  }
}

final chatListProvider = NotifierProvider<ChatListNotifier, ChatListState>(
  ChatListNotifier.new,
);

final chatSearchProvider = FutureProvider.autoDispose
    .family<List<PatientSearchResult>, String>((ref, query) async {
      if (query.trim().isEmpty && !CommunityConfig.useApi) return [];
      return ref.watch(chatRepoProvider).searchPatients(query.trim());
    });

class ChatDetailState {
  final bool isLoading;
  final Conversation? conversation;
  final List<Message>? messages;
  final String? error;
  final bool hasOlder;
  final bool isLoadingOlder;
  const ChatDetailState({
    this.isLoading = false,
    this.conversation,
    this.messages,
    this.error,
    this.hasOlder = false,
    this.isLoadingOlder = false,
  });
  ChatDetailState copyWith({
    bool? isLoading,
    Conversation? conversation,
    List<Message>? messages,
    String? error,
    bool? hasOlder,
    bool? isLoadingOlder,
  }) => ChatDetailState(
    isLoading: isLoading ?? this.isLoading,
    conversation: conversation ?? this.conversation,
    messages: messages ?? this.messages,
    error: error,
    hasOlder: hasOlder ?? this.hasOlder,
    isLoadingOlder: isLoadingOlder ?? this.isLoadingOlder,
  );
}

final chatDetailProvider = StateNotifierProvider.autoDispose
    .family<ChatDetailNotifier, ChatDetailState, String>((ref, id) {
      ref.watch(chatRepoProvider);
      return ChatDetailNotifier(ref, id);
    });

class ChatDetailNotifier extends StateNotifier<ChatDetailState> {
  final Ref ref;
  final String conversationID;
  bool _loading = false;
  bool _sending = false;
  ChatDetailNotifier(this.ref, this.conversationID)
    : super(const ChatDetailState(isLoading: true)) {
    loadDetails();
  }

  Future<void> loadDetails({bool silent = false}) async {
    if (_loading || !mounted) return;
    _loading = true;
    state = state.copyWith(isLoading: !silent);
    try {
      final repo = ref.read(chatRepoProvider);
      final conversation = await repo.getConversationDetails(conversationID);
      final messages = await repo.getMessages(conversationID);
      if (!mounted) return;
      final mergedMessages = <String, Message>{
        for (final message in [...?state.messages, ...messages])
          message.messageID: message,
      }.values.toList()..sort((a, b) => a.sentAt.compareTo(b.sentAt));
      state = state.copyWith(
        isLoading: false,
        conversation: conversation.copyWith(unreadCount: 0),
        messages: mergedMessages,
        hasOlder: state.messages == null
            ? CommunityConfig.useApi && messages.length == 100
            : state.hasOlder,
      );
      await repo.markAsRead(conversationID);
      if (!mounted) return;
      if (conversation.unreadCount > 0)
        ref.read(chatListProvider.notifier).loadConversations(silent: true);
    } catch (e) {
      if (mounted)
        state = state.copyWith(
          isLoading: false,
          error: e.toString().replaceAll('Exception: ', ''),
        );
    } finally {
      _loading = false;
    }
  }

  Future<bool> sendMessage(String content) async {
    if (_sending || content.trim().isEmpty) return false;
    _sending = true;
    try {
      final repo = ref.read(chatRepoProvider);
      final message = await repo.sendMessage(conversationID, content.trim());
      if (!mounted) return true;
      state = state.copyWith(
        messages: <String, Message>{
          for (final item in [...?state.messages, message])
            item.messageID: item,
        }.values.toList(),
        conversation: state.conversation?.copyWith(
          lastMessageContent: message.content,
          lastMessageAt: message.sentAt,
        ),
      );
      ref.read(chatListProvider.notifier).loadConversations(silent: true);
      return true;
    } catch (e) {
      if (mounted)
        state = state.copyWith(
          error: e.toString().replaceAll('Exception: ', ''),
        );
      return false;
    } finally {
      _sending = false;
    }
  }

  Future<void> loadOlderMessages() async {
    if (!mounted ||
        _loading ||
        state.isLoadingOlder ||
        !state.hasOlder ||
        state.messages?.isEmpty != false)
      return;
    state = state.copyWith(isLoadingOlder: true);
    try {
      final older = await ref
          .read(chatRepoProvider)
          .getMessages(conversationID, before: state.messages!.first.sentAt);
      if (!mounted) return;
      final merged = <String, Message>{
        for (final message in [...older, ...?state.messages])
          message.messageID: message,
      }.values.toList()..sort((a, b) => a.sentAt.compareTo(b.sentAt));
      state = state.copyWith(
        messages: merged,
        hasOlder: older.length == 100,
        isLoadingOlder: false,
      );
    } catch (error) {
      if (mounted)
        state = state.copyWith(isLoadingOlder: false, error: error.toString());
    }
  }

  Future<void> simulatePatientResponse(bool accept) async {
    if (CommunityConfig.useApi) return;
    try {
      await ref
          .read(chatRepoProvider)
          .simulatePatientResponse(conversationID, accept);
      if (!mounted) return;
      await loadDetails();
      ref.read(chatListProvider.notifier).loadConversations();
    } catch (e) {
      if (mounted)
        state = state.copyWith(
          error: e.toString().replaceAll('Exception: ', ''),
        );
    }
  }
}

final chatNewNotifierProvider = Provider<ChatNewNotifier>(
  (ref) => ChatNewNotifier(ref),
);

class ChatNewNotifier {
  final Ref ref;
  ChatNewNotifier(this.ref);
  Future<Conversation> startConversation(
    String patientID,
    String message,
  ) async {
    final conversation = await ref
        .read(chatRepoProvider)
        .startNewConversation(patientID, message);
    ref.read(chatListProvider.notifier).loadConversations();
    return conversation;
  }
}
