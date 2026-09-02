import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../domain/entities/chat_entities.dart';
import '../../domain/repositories/chat_repository.dart';
import '../../data/repositories/chat_repository_impl.dart';
import '../../data/repositories/chat_repository_mock_impl.dart';

final chatRepoProvider = Provider<ChatRepository>((ref) {
  final user = ref.watch(authProvider).user;
  if (AppConstants.useMockData) {
    return ChatRepositoryMockImpl(currentUserID: user?.userID ?? 'unknown');
  }
  return ChatRepositoryImpl();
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
  }) {
    return ChatListState(
      isLoading: isLoading ?? this.isLoading,
      conversations: conversations ?? this.conversations,
      error: error,
    );
  }
}

class ChatListNotifier extends Notifier<ChatListState> {
  @override
  ChatListState build() {
    Future.microtask(() => loadConversations());
    return const ChatListState(isLoading: true);
  }

  Future<void> loadConversations() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final conversations = await ref.read(chatRepoProvider).getConversations();
      state = state.copyWith(isLoading: false, conversations: conversations);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString().replaceAll('Exception: ', ''),
      );
    }
  }
}

final chatListProvider = NotifierProvider<ChatListNotifier, ChatListState>(
  ChatListNotifier.new,
);

// Search Provider
final chatSearchProvider =
    FutureProvider.family<List<PatientSearchResult>, String>((
      ref,
      query,
    ) async {
      if (query.isEmpty) return [];
      return ref.read(chatRepoProvider).searchPatients(query);
    });

// Detail Provider
class ChatDetailState {
  final bool isLoading;
  final Conversation? conversation;
  final List<Message>? messages;
  final String? error;

  const ChatDetailState({
    this.isLoading = false,
    this.conversation,
    this.messages,
    this.error,
  });

  ChatDetailState copyWith({
    bool? isLoading,
    Conversation? conversation,
    List<Message>? messages,
    String? error,
  }) {
    return ChatDetailState(
      isLoading: isLoading ?? this.isLoading,
      conversation: conversation ?? this.conversation,
      messages: messages ?? this.messages,
      error: error,
    );
  }
}

final chatDetailProvider =
    StateNotifierProvider.family<ChatDetailNotifier, ChatDetailState, String>((
      ref,
      conversationID,
    ) {
      return ChatDetailNotifier(ref, conversationID);
    });

class ChatDetailNotifier extends StateNotifier<ChatDetailState> {
  final Ref ref;
  final String conversationID;

  ChatDetailNotifier(this.ref, this.conversationID)
    : super(const ChatDetailState(isLoading: true)) {
    loadDetails();
  }

  Future<void> loadDetails() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final repo = ref.read(chatRepoProvider);
      final conversation = await repo.getConversationDetails(conversationID);
      final messages = await repo.getMessages(conversationID);
      state = state.copyWith(
        isLoading: false,
        conversation: conversation,
        messages: messages,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString().replaceAll('Exception: ', ''),
      );
    }
  }

  Future<void> sendMessage(String content) async {
    try {
      final repo = ref.read(chatRepoProvider);
      final newMessage = await repo.sendMessage(conversationID, content);

      if (state.messages != null) {
        state = state.copyWith(messages: [...state.messages!, newMessage]);
      }

      // Also update conversation's last message locally
      if (state.conversation != null) {
        state = state.copyWith(
          conversation: state.conversation!.copyWith(
            lastMessageContent: content,
            lastMessageAt: DateTime.now(),
          ),
        );
      }

      // Update the list provider so the main screen shows the new message
      ref.read(chatListProvider.notifier).loadConversations();

      // TODO: WebSocket implementation will just add message on receive instead of polling
      // Mock Realtime Response
      _mockReceiveReply();
    } catch (e) {
      state = state.copyWith(error: e.toString().replaceAll('Exception: ', ''));
    }
  }

  void _mockReceiveReply() {
    if (AppConstants.useMockData) {
      Future.delayed(const Duration(seconds: 3), () async {
        if (!mounted) return;
        // Force refresh from mock database (which might not have anything new,
        // but if it did, this would fetch it. Since we want to inject a mock reply:)
        if (state.conversation != null) {
          final replyMsg = Message(
            messageID: DateTime.now().millisecondsSinceEpoch.toString(),
            conversationID: conversationID,
            senderUserID: state.conversation!.recipientUserID,
            content: 'Tôi đã nhận được tin nhắn của bác sĩ.',
            sentAt: DateTime.now(),
            isRead: false,
          );
          if (mounted && state.messages != null) {
            state = state.copyWith(messages: [...state.messages!, replyMsg]);
            ref.read(chatListProvider.notifier).loadConversations();
          }
        }
      });
    }
  }

  Future<void> simulatePatientResponse(bool accept) async {
    try {
      final repo = ref.read(chatRepoProvider);
      await repo.simulatePatientResponse(conversationID, accept);
      await loadDetails();
      ref.read(chatListProvider.notifier).loadConversations();
    } catch (e) {
      state = state.copyWith(error: e.toString().replaceAll('Exception: ', ''));
    }
  }
}

// Start New Chat Notifier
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
    final repo = ref.read(chatRepoProvider);
    final conv = await repo.startNewConversation(patientID, message);
    ref.read(chatListProvider.notifier).loadConversations();
    return conv;
  }
}
