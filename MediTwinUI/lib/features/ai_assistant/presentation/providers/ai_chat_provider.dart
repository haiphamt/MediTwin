import 'package:flutter_riverpod/flutter_riverpod.dart';

class AiMessage {
  final String id;
  final String text;
  final bool isMe;
  final DateTime time;
  final bool isStreaming;

  AiMessage({
    required this.id,
    required this.text,
    required this.isMe,
    required this.time,
    this.isStreaming = false,
  });

  AiMessage copyWith({
    String? id,
    String? text,
    bool? isMe,
    DateTime? time,
    bool? isStreaming,
  }) {
    return AiMessage(
      id: id ?? this.id,
      text: text ?? this.text,
      isMe: isMe ?? this.isMe,
      time: time ?? this.time,
      isStreaming: isStreaming ?? this.isStreaming,
    );
  }
}

class AiChatNotifier extends Notifier<List<AiMessage>> {
  @override
  List<AiMessage> build() {
    return []; // Persistent list initially empty
  }

  void addMessage(AiMessage message) {
    state = [message, ...state];
  }

  void updateMessageText(String id, String text, {bool isStreaming = false}) {
    state = state
        .map(
          (m) =>
              m.id == id ? m.copyWith(text: text, isStreaming: isStreaming) : m,
        )
        .toList();
  }

  void deleteMessage(String id) {
    state = state.where((m) => m.id != id).toList();
  }

  void clearChat() {
    state = [];
  }
}

final aiChatProvider = NotifierProvider<AiChatNotifier, List<AiMessage>>(() {
  return AiChatNotifier();
});
