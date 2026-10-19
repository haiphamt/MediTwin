import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/chatbot_models.dart';

class AiMessage {
  final String id;
  final String text;
  final bool isMe;
  final DateTime time;
  final bool isStreaming;
  final Uint8List? imageBytes;
  final String? imageName;
  final String? imageMimeType;
  final String? replyTo;
  final List<ChatSource> sources;
  final List<DrugChoice> drugChoices;
  final String? retrievalStatus;
  final String? searchSuggestionsHtml;
  final String? imageReading;
  final String? intent;
  final String? matchedDrug;
  final bool isError;

  AiMessage({
    required this.id,
    required this.text,
    required this.isMe,
    required this.time,
    this.isStreaming = false,
    this.imageBytes,
    this.imageName,
    this.imageMimeType,
    this.replyTo,
    this.sources = const [],
    this.drugChoices = const [],
    this.retrievalStatus,
    this.searchSuggestionsHtml,
    this.imageReading,
    this.intent,
    this.matchedDrug,
    this.isError = false,
  });

  AiMessage copyWith({
    String? id,
    String? text,
    bool? isMe,
    DateTime? time,
    bool? isStreaming,
    Uint8List? imageBytes,
    String? imageName,
    String? imageMimeType,
    String? replyTo,
    List<ChatSource>? sources,
    List<DrugChoice>? drugChoices,
    String? retrievalStatus,
    String? searchSuggestionsHtml,
    String? imageReading,
    String? intent,
    String? matchedDrug,
    bool? isError,
  }) {
    return AiMessage(
      id: id ?? this.id,
      text: text ?? this.text,
      isMe: isMe ?? this.isMe,
      time: time ?? this.time,
      isStreaming: isStreaming ?? this.isStreaming,
      imageBytes: imageBytes ?? this.imageBytes,
      imageName: imageName ?? this.imageName,
      imageMimeType: imageMimeType ?? this.imageMimeType,
      replyTo: replyTo ?? this.replyTo,
      sources: sources ?? this.sources,
      drugChoices: drugChoices ?? this.drugChoices,
      retrievalStatus: retrievalStatus ?? this.retrievalStatus,
      searchSuggestionsHtml:
          searchSuggestionsHtml ?? this.searchSuggestionsHtml,
      imageReading: imageReading ?? this.imageReading,
      intent: intent ?? this.intent,
      matchedDrug: matchedDrug ?? this.matchedDrug,
      isError: isError ?? this.isError,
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
