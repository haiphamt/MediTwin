import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../medicine/domain/models/prescription_model.dart';
import '../../../medicine/presentation/providers/medicine_list_provider.dart';
import '../../../auth/presentation/providers/user_provider.dart';
import '../../data/repositories/chatbot_repository.dart';
import '../../domain/models/chatbot_models.dart';
import '../providers/ai_chat_provider.dart';
import '../widgets/chat_evidence.dart';
import '../../../../core/shared_widgets/app_text_field.dart';
import '../../../../l10n/app_localizations.dart';

class AiAssistantScreen extends ConsumerStatefulWidget {
  const AiAssistantScreen({super.key});

  @override
  ConsumerState<AiAssistantScreen> createState() => _AiAssistantScreenState();
}

class _AiAssistantScreenState extends ConsumerState<AiAssistantScreen>
    with TickerProviderStateMixin {
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isTyping = false;

  bool _shareMeds = false;
  bool _shareLabs = false;

  // ── Input bar state ─────────────────────────────────────────────────────
  /// Selected image name (null = no attachment).
  String? _attachedImageLabel;
  Uint8List? _attachedImageBytes;
  String? _attachedImageMimeType;
  final ImagePicker _imagePicker = ImagePicker();
  bool _prescriptionMode = false;

  /// Voice recording state
  final SpeechToText _speechToText = SpeechToText();
  bool _isRecording = false;
  bool _speechAvailable = false;
  bool _speechInitialized = false;
  String _voiceTranscript = '';
  String _voicePrefix = '';
  bool _voiceCancelled = true;
  Timer? _voiceTimer;
  int _voiceSeconds = 0;

  /// Wave animation controller
  late AnimationController _waveController;

  bool get _canSend =>
      _textController.text.trim().isNotEmpty || _attachedImageLabel != null;

  @override
  void initState() {
    super.initState();
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _textController.addListener(() => setState(() {}));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _showPrivacyBottomSheet();
    });
  }

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    _waveController.dispose();
    _voiceTimer?.cancel();
    unawaited(_speechToText.cancel().catchError((_) {}));
    super.dispose();
  }

  void _showPrivacyBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          final theme = Theme.of(context);
          final l10n = AppLocalizations.of(context);
          return Container(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom + 24,
              top: 24,
              left: 24,
              right: 24,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          l10n?.aiDataSharing ?? 'Chia sẻ dữ liệu y tế',
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.bold,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.close_rounded,
                          color: AppColors.textSecondary,
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n?.aiDataSharingSubtitle ??
                        'Chọn dữ liệu y tế bạn đồng ý chia sẻ tạm thời để AI phân tích chính xác hơn trong phiên hỏi đáp này.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  // 24h Expiry Notice Banner
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: AppColors.primary.withValues(alpha: 0.25),
                      ),
                    ),
                    child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.schedule_rounded,
                          size: 20,
                          color: AppColors.primary,
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Quyền chia sẻ dữ liệu chỉ có hiệu lực tạm thời trong 24 giờ. Sau 24 giờ, phiên làm việc sẽ tự động hết hạn và không lưu trữ vĩnh viễn.',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.primary,
                              fontWeight: FontWeight.w500,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text(
                      'Tủ thuốc cá nhân',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    subtitle: const Text(
                      'Chia sẻ danh sách thuốc OTC và số lượng tồn kho để kiểm tra tương tác',
                      style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                    ),
                    value: _shareMeds,
                    onChanged: (val) => setModalState(() => _shareMeds = val ?? false),
                    activeColor: AppColors.primary,
                  ),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text(
                      'Đơn thuốc gần nhất',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    subtitle: const Text(
                      'Chia sẻ chẩn đoán và thuốc do bác sĩ kê đơn gần đây',
                      style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                    ),
                    value: _prescriptionMode,
                    onChanged: (val) => setModalState(() => _prescriptionMode = val ?? false),
                    activeColor: AppColors.primary,
                  ),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      l10n?.aiShareLabs ?? 'Kết quả xét nghiệm',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    subtitle: Text(
                      l10n?.aiShareLabsSubtitle ??
                          'Giúp AI tư vấn dựa trên chỉ số xét nghiệm gần nhất',
                      style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                    ),
                    value: _shareLabs,
                    onChanged: (val) => setModalState(() => _shareLabs = val ?? false),
                    activeColor: AppColors.primary,
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.check_circle_outline_rounded, size: 20),
                      label: const Text(
                        'Bắt đầu phiên hỏi đáp (24h)',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(100),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _sendMessage(String text, {AiMessage? retry}) async {
    final isEn = Localizations.localeOf(context).languageCode == 'en';
    if (_isTyping) return;
    if (_isRecording) await _stopVoiceRecording();
    if (!mounted) return;
    final trimmedText = (retry?.text ?? text).trim();
    final imageBytes = retry == null ? _attachedImageBytes : retry.imageBytes;
    final imageName = retry == null ? _attachedImageLabel : retry.imageName;
    final imageMimeType = retry == null
        ? _attachedImageMimeType
        : retry.imageMimeType;
    if (trimmedText.isEmpty && imageBytes == null) {
      return;
    }
    final effectiveText = trimmedText.isNotEmpty
        ? trimmedText
        : (isEn
              ? 'Please read the medicine names and strengths in this image.'
              : 'Hãy đọc tên thuốc và hàm lượng trong ảnh này.');

    if (effectiveText.trim().isEmpty && imageBytes == null) return;
    if (_isTyping) return;

    if (retry == null) _textController.clear();
    FocusScope.of(context).unfocus();
    setState(() {
      if (retry == null) {
        _attachedImageLabel = null;
        _attachedImageBytes = null;
        _attachedImageMimeType = null;
        _voiceTranscript = '';
      }
      _isTyping = true;
    });

    final userMessage =
        retry ??
        AiMessage(
          id: 'user_${DateTime.now().microsecondsSinceEpoch}',
          text: effectiveText,
          isMe: true,
          time: DateTime.now(),
          imageBytes: imageBytes,
          imageName: imageName,
          imageMimeType: imageMimeType,
        );
    if (retry == null) {
      ref.read(aiChatProvider.notifier).addMessage(userMessage);
    }
    _scrollToBottom();

    List<ChatPrescriptionItem>? prescriptionContext;
    if (_shareMeds) {
      final prescriptions = await ref
          .read(prescriptionListProvider.future)
          .catchError((_) => <PrescriptionModel>[]);
      prescriptionContext = [
        for (final prescription in prescriptions)
          for (final medicine in prescription.medicines)
            ChatPrescriptionItem(
              drugName: medicine.name,
              dosage: medicine.dosage,
              frequency: medicine.frequency,
              duration: medicine.duration == null
                  ? null
                  : '${medicine.duration} ngày',
              diagnosis: prescription.diagnosis,
              notes: medicine.note,
            ),
      ];
    }

    try {
      final response = await ref
          .read(chatbotRepositoryProvider)
          .send(
            ChatbotRequest(
              message: effectiveText,
              prescriptionContext: _shareMeds ? prescriptionContext : null,
              revokePrescriptionAccess: !_shareMeds,
              imageBytes: imageBytes,
              imageMimeType: imageMimeType,
              language: isEn ? 'en' : 'vi',
            ),
          );
      if (!mounted) return;
      if (!_shareMeds &&
          response.sources.any((source) => source.kind == 'prescription')) {
        setState(() => _isTyping = false);
        // Consent was revoked while the request was in flight: do not display its private result.
        await _sendMessage(userMessage.text, retry: userMessage);
        return;
      }
      setState(() {
        _isTyping = false;
        _prescriptionMode = response.prescriptionMode;
      });
      _streamAiResponse(
        response.reply,
        intent: response.intent,
        matchedDrug: response.matchedDrug,
        replyTo: userMessage.id,
        sources: response.sources,
        drugChoices: response.drugChoices,
        retrievalStatus: response.retrievalStatus,
        searchSuggestionsHtml: response.searchSuggestionsHtml,
        imageReading: response.imageReading,
      );
    } on ChatbotException catch (error) {
      if (!mounted) return;
      setState(() => _isTyping = false);
      ref
          .read(aiChatProvider.notifier)
          .addMessage(
            AiMessage(
              id: 'error_${DateTime.now().microsecondsSinceEpoch}',
              text: isEn
                  ? 'Unable to contact the health assistant. ${error.message}'
                  : error.message,
              isMe: false,
              time: DateTime.now(),
              isError: true,
              replyTo: userMessage.id,
            ),
          );
      _scrollToBottom();
    }
  }

  void _streamAiResponse(
    String fullText, {
    String? intent,
    String? matchedDrug,
    String? replyTo,
    List<ChatSource> sources = const [],
    List<DrugChoice> drugChoices = const [],
    String? retrievalStatus,
    String? searchSuggestionsHtml,
    String? imageReading,
  }) {
    final aiMsgId = 'ai_${DateTime.now().millisecondsSinceEpoch}';
    final initialMsg = AiMessage(
      id: aiMsgId,
      text: '',
      isMe: false,
      time: DateTime.now(),
      isStreaming: true,
      intent: intent,
      matchedDrug: matchedDrug,
      replyTo: replyTo,
      sources: sources,
      drugChoices: drugChoices,
      retrievalStatus: retrievalStatus,
      searchSuggestionsHtml: searchSuggestionsHtml,
      imageReading: imageReading,
    );
    ref.read(aiChatProvider.notifier).addMessage(initialMsg);

    int charIndex = 0;
    Timer.periodic(const Duration(milliseconds: 15), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      // Read current text
      charIndex += 4; // Add 4 chars per tick for speed and natural feel
      if (charIndex >= fullText.length) {
        charIndex = fullText.length;
        timer.cancel();
        ref
            .read(aiChatProvider.notifier)
            .updateMessageText(aiMsgId, fullText, isStreaming: false);
      } else {
        final currentText = fullText.substring(0, charIndex);
        ref
            .read(aiChatProvider.notifier)
            .updateMessageText(aiMsgId, currentText, isStreaming: true);
      }
      _scrollToBottom();
    });
  }

  void _regenerateResponse(AiMessage response) {
    if (_isTyping || response.replyTo == null) return;
    final messages = ref.read(aiChatProvider);
    final original = messages
        .where((message) => message.id == response.replyTo)
        .firstOrNull;
    if (original == null) return;
    ref.read(aiChatProvider.notifier).deleteMessage(response.id);
    _sendMessage(original.text, retry: original);
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          0.0,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _copyToClipboard(String text) {
    final l10n = AppLocalizations.of(context);
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n?.aiCopied ?? 'Đã sao chép vào bộ nhớ tạm!'),
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final messages = ref.watch(aiChatProvider);
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Column(
          children: [
            Text(
              l10n?.navAI ?? 'Trợ lý AI',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            if (_prescriptionMode)
              Text(
                Localizations.localeOf(context).languageCode == 'en'
                    ? 'Using your prescription'
                    : 'Đang dùng đơn thuốc của bạn',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
          ],
        ),
        centerTitle: true,
        backgroundColor: AppColors.surface,
        scrolledUnderElevation: 0,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.tune_rounded),
            onPressed: _showPrivacyBottomSheet,
            tooltip:
                l10n?.managePermissionsTitle ?? 'Tùy chỉnh dữ liệu chia sẻ',
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 840),
            child: Column(
              children: [
                Expanded(
                  child: messages.isEmpty
                      ? _buildWelcomeScreen()
                      : _buildChatScreen(messages),
                ),
                _buildInputArea(messages),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeScreen() {
    final userName = ref.watch(userProvider)?.fullName ?? 'Tiền Lê';
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    final capabilities = [
      {
        'icon': Icons.medical_services_outlined,
        'title': l10n?.aiCapDrugConsult ?? 'Tư vấn\nthuốc',
      },
      {
        'icon': Icons.photo_library_outlined,
        'title': l10n?.aiCapLabAnalysis ?? 'Phân tích\nxét nghiệm',
      },
      {
        'icon': Icons.mic_none_rounded,
        'title': l10n?.aiCapHealthReminder ?? 'Nhắc nhở\nsức khỏe',
      },
    ];

    final suggestedPrompts = [
      l10n?.aiPromptBloodTest ?? 'Phân tích xét nghiệm máu gần nhất của tôi',
      l10n?.aiPromptFluMeds ??
          'Tôi có thể uống thuốc cúm chung với thuốc huyết áp không?',
      l10n?.aiPromptDiabetesDiet ?? 'Thực đơn ăn kiêng cho người tiểu đường',
      l10n?.aiPromptHeadache ?? 'Làm sao để giảm đau đầu hiệu quả?',
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          Text(
            l10n?.aiGreeting(userName) ?? 'Chào $userName',
            style: theme.textTheme.headlineMedium?.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.bold,
              fontSize: 28,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n?.aiGreetingSubtitle ??
                'Tôi có thể giúp gì cho sức khỏe của bạn hôm nay?',
            style: theme.textTheme.titleMedium?.copyWith(
              color: AppColors.textSecondary,
              height: 1.4,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 32),
          Text(
            l10n?.aiCapabilities ?? 'Khả năng của AI',
            style: theme.textTheme.titleSmall?.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: capabilities
                .map(
                  (cap) => Expanded(
                    child: Container(
                      margin: EdgeInsets.only(
                        right: cap == capabilities.last ? 0 : 12,
                      ),
                      padding: const EdgeInsets.symmetric(
                        vertical: 24,
                        horizontal: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: const Color(0xFFE5E7EB),
                          width: 1.2,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            cap['icon'] as IconData,
                            color: AppColors.primary,
                            size: 32,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            cap['title'] as String,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w600,
                              height: 1.3,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 32),
          Text(
            l10n?.aiSuggestedQuestions ?? 'Gợi ý câu hỏi',
            style: theme.textTheme.titleSmall?.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 16),
          ...suggestedPrompts.map(
            (prompt) => Padding(
              padding: const EdgeInsets.only(bottom: 12.0),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => _sendMessage(prompt),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 16,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3F7FE),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: const Color(0xFFE2ECFF),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            prompt,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w500,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Icon(
                          Icons.chevron_right_rounded,
                          size: 20,
                          color: AppColors.primary,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChatScreen(List<AiMessage> messages) {
    return ListView.separated(
      controller: _scrollController,
      reverse: true,
      padding: const EdgeInsets.all(20),
      itemCount: messages.length + (_isTyping ? 1 : 0),
      separatorBuilder: (context, index) => const SizedBox(height: 20),
      itemBuilder: (context, index) {
        if (_isTyping && index == 0) {
          return _buildTypingIndicator();
        }

        final msgIndex = _isTyping ? index - 1 : index;
        final msg = messages[msgIndex];

        // Find preceding user query for regeneration
        String precedingQuery = '';
        if (!msg.isMe && msgIndex + 1 < messages.length) {
          final nextMsg = messages[msgIndex + 1];
          if (nextMsg.isMe) {
            precedingQuery = nextMsg.text;
          }
        }

        return _buildMessageBubble(msg, precedingQuery);
      },
    );
  }

  Widget _buildTypingIndicator() {
    final l10n = AppLocalizations.of(context);
    return Align(
      alignment: Alignment.centerLeft,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: AppColors.primary.withAlpha(30),
            child: const Icon(
              Icons.auto_awesome_rounded,
              size: 16,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
                bottomRight: Radius.circular(20),
                bottomLeft: Radius.circular(4),
              ),
              border: Border.all(color: AppColors.border, width: 1),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n?.aiThinking ?? 'Đang suy nghĩ',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    fontStyle: FontStyle.italic,
                  ),
                ),
                const SizedBox(width: 8),
                const SizedBox(
                  width: 12,
                  height: 12,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(AiMessage msg, String precedingQuery) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final isMe = msg.isMe;
    final text = msg.text;
    final timeStr = DateFormat('HH:mm').format(msg.time);

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: isMe
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        children: [
          if (!isMe) ...[
            CircleAvatar(
              radius: 16,
              backgroundColor: AppColors.primary.withAlpha(30),
              child: const Icon(
                Icons.auto_awesome_rounded,
                size: 16,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 12),
          ],

          Flexible(
            child: Column(
              crossAxisAlignment: isMe
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: msg.isError
                        ? const Color(0xFFFFF1F2)
                        : (isMe ? AppColors.primary : AppColors.surface),
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(20),
                      topRight: const Radius.circular(20),
                      bottomLeft: Radius.circular(isMe ? 20 : 4),
                      bottomRight: Radius.circular(isMe ? 4 : 20),
                    ),
                    border: isMe
                        ? null
                        : Border.all(
                            color: msg.isError
                                ? const Color(0xFFFDA4AF)
                                : AppColors.border,
                            width: 1,
                          ),
                  ),
                  child: Column(
                    crossAxisAlignment: isMe
                        ? CrossAxisAlignment.end
                        : CrossAxisAlignment.start,
                    children: [
                      if (msg.imageBytes != null) ...[
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.memory(
                            msg.imageBytes!,
                            width: 220,
                            height: 150,
                            fit: BoxFit.cover,
                            semanticLabel: msg.imageName,
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
                      if (!isMe && msg.sources.isNotEmpty)
                        CitedReply(text: text, sources: msg.sources)
                      else
                        _buildParsedContent(text, isMe, theme),
                      if (!isMe && !msg.isStreaming)
                        ChatEvidence(
                          sources: msg.sources,
                          choices: msg.drugChoices,
                          status: msg.retrievalStatus,
                          searchSuggestionsHtml: msg.searchSuggestionsHtml,
                          imageReading: msg.imageReading,
                          onChoose: (choice) {
                            _textController.text =
                                '${precedingQuery.isEmpty ? msg.text : precedingQuery}\n'
                                        'Thuốc đã xác nhận: ${choice.registrationNumber ?? '${choice.name} ${choice.strength ?? ''}'}'
                                    .trim();
                          },
                        ),
                      if (!isMe &&
                          !msg.isStreaming &&
                          (msg.matchedDrug != null || msg.intent != null)) ...[
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            if (msg.matchedDrug != null)
                              _buildResponseTag(
                                Icons.medication_outlined,
                                msg.matchedDrug!,
                              ),
                            if (msg.intent != null && msg.intent != 'unknown')
                              _buildResponseTag(
                                Icons.auto_awesome_outlined,
                                msg.intent == 'expiry'
                                    ? (Localizations.localeOf(
                                                context,
                                              ).languageCode ==
                                              'en'
                                          ? 'Medicine cabinet'
                                          : 'Tủ thuốc')
                                    : (Localizations.localeOf(
                                                context,
                                              ).languageCode ==
                                              'en'
                                          ? 'Health lookup'
                                          : 'Tra cứu sức khỏe'),
                              ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 6),
                      Text(
                        timeStr,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: isMe
                              ? AppColors.onPrimary.withAlpha(150)
                              : AppColors.textSecondary.withAlpha(150),
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
                if (!isMe && !msg.isStreaming) ...[
                  const SizedBox(height: 4),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.copy_rounded, size: 16),
                        onPressed: () => _copyToClipboard(text),
                        tooltip: l10n?.copyCode ?? 'Sao chép',
                        constraints: const BoxConstraints(),
                        padding: const EdgeInsets.all(6),
                        color: AppColors.textSecondary,
                      ),
                      if (msg.replyTo != null)
                        IconButton(
                          icon: const Icon(Icons.refresh_rounded, size: 16),
                          onPressed: () => _regenerateResponse(msg),
                          tooltip: l10n?.aiRetry ?? 'Thử lại',
                          constraints: const BoxConstraints(),
                          padding: const EdgeInsets.all(6),
                          color: AppColors.textSecondary,
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),

          if (isMe) ...[
            const SizedBox(width: 12),
            CircleAvatar(
              radius: 16,
              backgroundColor: AppColors.accent,
              child: const Icon(
                Icons.person_rounded,
                size: 18,
                color: AppColors.primary,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildResponseTag(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.primary.withAlpha(14),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: AppColors.primary),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildParsedContent(String text, bool isMe, ThemeData theme) {
    if (isMe) {
      return Text(
        text,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: AppColors.onPrimary,
          height: 1.5,
        ),
      );
    }

    final lines = text.split('\n');
    final List<Widget> children = [];
    bool inCodeBlock = false;
    List<String> codeBlockLines = [];

    for (final line in lines) {
      if (line.trim().startsWith('```')) {
        if (inCodeBlock) {
          // End of code block
          children.add(
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Text(
                codeBlockLines.join('\n'),
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 12,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          );
          codeBlockLines = [];
          inCodeBlock = false;
        } else {
          // Start of code block
          inCodeBlock = true;
        }
        continue;
      }

      if (inCodeBlock) {
        codeBlockLines.add(line);
        continue;
      }

      // Check for bullet point
      if (line.trim().startsWith('* ') || line.trim().startsWith('- ')) {
        final bulletText = line.trim().substring(2);
        children.add(
          Padding(
            padding: const EdgeInsets.only(left: 8.0, top: 4.0, bottom: 4.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '• ',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
                Expanded(
                  child: RichText(
                    text: _parseBoldText(bulletText, theme, isMe),
                  ),
                ),
              ],
            ),
          ),
        );
      } else {
        // Normal text line
        if (line.trim().isNotEmpty) {
          children.add(
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4.0),
              child: RichText(text: _parseBoldText(line, theme, isMe)),
            ),
          );
        }
      }
    }

    // Handle open code block if any
    if (inCodeBlock && codeBlockLines.isNotEmpty) {
      children.add(
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          margin: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: Text(
            codeBlockLines.join('\n'),
            style: const TextStyle(
              fontFamily: 'monospace',
              fontSize: 12,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children.isEmpty
          ? [
              Text(
                text,
                style: theme.textTheme.bodyMedium?.copyWith(
                  height: 1.5,
                  color: AppColors.textPrimary,
                ),
              ),
            ]
          : children,
    );
  }

  TextSpan _parseBoldText(String text, ThemeData theme, bool isMe) {
    final textColor = isMe ? AppColors.onPrimary : AppColors.textPrimary;
    final textStyle = theme.textTheme.bodyMedium?.copyWith(
      color: textColor,
      height: 1.5,
    );
    final boldStyle = textStyle?.copyWith(fontWeight: FontWeight.bold);

    final parts = text.split('**');
    final List<TextSpan> spans = [];

    for (int i = 0; i < parts.length; i++) {
      final isBold = i % 2 == 1;
      spans.add(
        TextSpan(text: parts[i], style: isBold ? boldStyle : textStyle),
      );
    }

    return TextSpan(children: spans);
  }

  // ── Camera / Gallery sheet ──────────────────────────────────────────────
  void _showImageSourceSheet() {
    final l10n = AppLocalizations.of(context);
    final isEn = Localizations.localeOf(context).languageCode == 'en';
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // drag handle
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              l10n?.aiAttachImage ?? 'Đính kèm ảnh',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: _buildImageSourceTile(
                    icon: Icons.camera_alt_rounded,
                    label: l10n?.aiTakePhoto ?? 'Chụp ảnh mới',
                    color: AppColors.primary,
                    onTap: () async {
                      Navigator.pop(context);
                      await _pickImage(
                        ImageSource.camera,
                        fallbackName: isEn ? 'Captured photo' : 'Ảnh vừa chụp',
                      );
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildImageSourceTile(
                    icon: Icons.photo_library_rounded,
                    label: l10n?.aiPhotoLibrary ?? 'Thư viện ảnh',
                    color: const Color(0xFF7C3AED),
                    onTap: () async {
                      Navigator.pop(context);
                      await _pickImage(
                        ImageSource.gallery,
                        fallbackName: isEn
                            ? 'Health image.jpg'
                            : 'Ảnh sức khỏe.jpg',
                      );
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              l10n?.aiImageSupportHint ??
                  'Hỗ trợ: đơn thuốc, kết quả xét nghiệm, hình ảnh triệu chứng',
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImage(
    ImageSource source, {
    required String fallbackName,
  }) async {
    try {
      final image = await _imagePicker.pickImage(
        source: source,
        imageQuality: 88,
        maxWidth: 1920,
      );
      if (image == null) return;

      final bytes = await image.readAsBytes();
      if (!mounted) return;
      if (bytes.lengthInBytes > 10 * 1024 * 1024) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ảnh không được vượt quá 10 MB.')),
        );
        return;
      }

      final extension = image.name.split('.').last.toLowerCase();
      final mimeType =
          image.mimeType ??
          switch (extension) {
            'png' => 'image/png',
            'webp' => 'image/webp',
            'jpg' || 'jpeg' => 'image/jpeg',
            _ => '',
          };
      if (!{'image/jpeg', 'image/png', 'image/webp'}.contains(mimeType)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Chỉ hỗ trợ ảnh JPEG, PNG hoặc WebP.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      }
      setState(() {
        _attachedImageLabel = image.name.isEmpty ? fallbackName : image.name;
        _attachedImageBytes = bytes;
        _attachedImageMimeType = mimeType;
      });
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Không thể mở camera hoặc thư viện ảnh.')),
      );
    }
  }

  Widget _buildImageSourceTile({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: color.withAlpha(15),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withAlpha(60), width: 1.5),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Voice / STT ─────────────────────────────────────────────────────────
  Future<bool> _ensureSpeechInitialized() async {
    if (_speechInitialized) return _speechAvailable;
    bool available;
    try {
      // The plugin retains initialization across navigation; refresh its listeners.
      _speechToText.statusListener = _handleSpeechStatus;
      _speechToText.errorListener = _handleSpeechError;
      available = await _speechToText.initialize(
        onStatus: _handleSpeechStatus,
        onError: _handleSpeechError,
      );
    } catch (_) {
      available = false;
    }
    if (!mounted) return false;
    setState(() {
      _speechInitialized = available;
      _speechAvailable = available;
    });
    return available;
  }

  Future<void> _toggleVoiceRecording() async {
    if (_isRecording) {
      await _stopVoiceRecording();
      return;
    }

    final isEn = Localizations.localeOf(context).languageCode == 'en';
    final available = await _ensureSpeechInitialized();
    if (!mounted) return;
    if (!available) {
      _showSpeechMessage(
        isEn
            ? 'Speech recognition is unavailable or microphone permission was denied.'
            : 'Thiết bị không hỗ trợ nhận dạng giọng nói hoặc quyền microphone đã bị từ chối.',
      );
      return;
    }

    final locales = await _speechToText.locales().catchError(
      (_) => <LocaleName>[],
    );
    if (!mounted) return;
    final preferredPrefix = isEn ? 'en' : 'vi';
    String? localeId;
    for (final locale in locales) {
      if (locale.localeId.toLowerCase().startsWith(preferredPrefix)) {
        localeId = locale.localeId;
        break;
      }
    }

    // The locale list is unreliable (web reports only the page language, some Android/Windows
    // builds omit installed engines), so try the BCP-47 tag anyway; failures surface via _handleSpeechError.
    localeId ??= isEn ? 'en-US' : 'vi-VN';

    _voicePrefix = _textController.text.trim();
    _voiceCancelled = false;
    _voiceTranscript = '';
    _voiceSeconds = 0;
    _waveController.repeat();
    _voiceTimer?.cancel();
    _voiceTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || !_isRecording) return;
      setState(() => _voiceSeconds++);
      if (_voiceSeconds >= 3 &&
          !_speechToText.isListening &&
          _voiceTranscript.isEmpty) {
        unawaited(_stopVoiceRecording());
        _showSpeechMessage(
          isEn
              ? 'Unable to start speech recognition. Please try again.'
              : 'Không thể bắt đầu nhận dạng giọng nói. Vui lòng thử lại.',
        );
      }
    });
    setState(() => _isRecording = true);

    try {
      await _speechToText.listen(
        onResult: _handleSpeechResult,
        localeId: localeId,
        listenFor: const Duration(minutes: 1),
        pauseFor: const Duration(seconds: 5),
        listenOptions: SpeechListenOptions(
          listenMode: ListenMode.dictation,
          partialResults: true,
          cancelOnError: true,
        ),
      );
    } catch (_) {
      if (!mounted) return;
      _finishVoiceUi();
      _showSpeechMessage(
        isEn
            ? 'Unable to start the microphone. Please try again.'
            : 'Không thể bật microphone. Vui lòng thử lại.',
      );
    }
  }

  void _handleSpeechResult(SpeechRecognitionResult result) {
    if (!mounted || _voiceCancelled) return;
    final recognized = result.recognizedWords.trim();
    final combined = [
      _voicePrefix,
      recognized,
    ].where((part) => part.isNotEmpty).join(' ');
    setState(() {
      _voiceTranscript = recognized;
      _textController.text = combined;
      _textController.selection = TextSelection.collapsed(
        offset: combined.length,
      );
    });
    if (result.finalResult) _finishVoiceUi();
  }

  void _handleSpeechStatus(String status) {
    if (!mounted) return;
    if (status == SpeechToText.doneStatus ||
        status == SpeechToText.notListeningStatus) {
      _finishVoiceUi();
    }
  }

  void _handleSpeechError(SpeechRecognitionError error) {
    if (!mounted) return;
    if (error.permanent) _speechInitialized = false;
    _finishVoiceUi();
    _showSpeechMessage(
      Localizations.localeOf(context).languageCode == 'en'
          ? 'Could not recognize speech. Please try again.'
          : 'Không thể nhận dạng giọng nói. Vui lòng thử lại.',
    );
  }

  Future<void> _stopVoiceRecording() async {
    try {
      await _speechToText.stop();
    } catch (_) {
      if (mounted) {
        _handleSpeechError(SpeechRecognitionError('stop_failed', false));
      }
    } finally {
      if (mounted) _finishVoiceUi();
    }
  }

  Future<void> _cancelVoiceRecording() async {
    // End the UI session before awaiting the platform so late callbacks cannot
    // restore a transcript the user has cancelled.
    _voiceCancelled = true;
    _finishVoiceUi();
    await _speechToText.cancel().catchError((_) {});
    if (!mounted) return;
    _textController.text = _voicePrefix;
    _textController.selection = TextSelection.collapsed(
      offset: _voicePrefix.length,
    );
    _voiceTranscript = '';
    _finishVoiceUi();
  }

  void _finishVoiceUi() {
    _voiceTimer?.cancel();
    _waveController.stop();
    if (mounted) {
      setState(() {
        _isRecording = false;
        _voiceSeconds = 0;
      });
    }
  }

  void _showSpeechMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  // ── Wave bar widget ─────────────────────────────────────────────────────
  Widget _buildWaveBar(int index) {
    return AnimatedBuilder(
      animation: _waveController,
      builder: (_, __) {
        final phase = (_waveController.value + index * 0.15) % 1.0;
        final height = 6.0 + 14.0 * math.sin(phase * 2 * math.pi).abs();
        return Container(
          width: 3,
          height: height,
          margin: const EdgeInsets.symmetric(horizontal: 1.5),
          decoration: BoxDecoration(
            color: Colors.red.shade400,
            borderRadius: BorderRadius.circular(2),
          ),
        );
      },
    );
  }

  Widget _buildInputArea(List<AiMessage> messages) {
    final hasAttachment = _attachedImageLabel != null;
    final l10n = AppLocalizations.of(context);

    return Container(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 8,
        bottom: 12 + MediaQuery.of(context).padding.bottom,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border, width: 1)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ── Quick action chips ────────────────────────────────────────────
          if (messages.isNotEmpty && !_isTyping)
            Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildQuickActionChip(
                      l10n?.aiChipAnalyze ?? 'Phân tích kết quả',
                    ),
                    _buildQuickActionChip(
                      l10n?.aiChipFlu ?? 'Tra cứu thuốc cúm',
                    ),
                    _buildQuickActionChip(
                      l10n?.aiChipDiabetes ?? 'Thực đơn tiểu đường',
                    ),
                  ],
                ),
              ),
            ),

          // ── Attached image preview chip ───────────────────────────────────
          if (hasAttachment)
            Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withAlpha(15),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppColors.primary.withAlpha(60),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.memory(
                          _attachedImageBytes!,
                          width: 52,
                          height: 52,
                          fit: BoxFit.cover,
                          semanticLabel: _attachedImageLabel,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _attachedImageLabel!,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 3),
                            Text(
                              Localizations.localeOf(context).languageCode ==
                                      'en'
                                  ? 'Ready for AI image analysis'
                                  : 'Sẵn sàng để AI phân tích hình ảnh',
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip:
                            Localizations.localeOf(context).languageCode == 'en'
                            ? 'Remove image'
                            : 'Xóa ảnh',
                        onPressed: () => setState(() {
                          _attachedImageLabel = null;
                          _attachedImageBytes = null;
                          _attachedImageMimeType = null;
                        }),
                        icon: Container(
                          padding: const EdgeInsets.all(3),
                          decoration: const BoxDecoration(
                            color: AppColors.border,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.close_rounded,
                            size: 15,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

          // ── Voice recording overlay ────────────────────────────────────────
          if (_isRecording)
            Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.red.shade200, width: 1),
              ),
              child: Row(
                children: [
                  Row(children: List.generate(9, (i) => _buildWaveBar(i))),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n?.aiRecordingWithSec(_voiceSeconds) ??
                              'Đang nghe... ${_voiceSeconds}s',
                          style: TextStyle(
                            color: Colors.red.shade700,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                        if (_voiceTranscript.isNotEmpty)
                          Text(
                            _voiceTranscript,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: l10n?.cancel ?? 'Hủy nhận dạng',
                    onPressed: _cancelVoiceRecording,
                    icon: Icon(
                      Icons.cancel_rounded,
                      color: Colors.red.shade400,
                      size: 22,
                    ),
                  ),
                ],
              ),
            ),

          // ── Horizontal input row (AppTextField + Independent Send Button) ──
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              // Left: AppTextField with Camera & Mic inside
              Expanded(
                child: AppTextField(
                  controller: _textController,
                  hintText: _isRecording
                      ? (l10n?.aiVoiceRecognizing ??
                            'Đang nhận dạng giọng nói...')
                      : (l10n?.aiInputHint ?? 'Hỏi trợ lý AI sức khỏe...'),
                  minLines: 1,
                  maxLines: 5,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (val) => _sendMessage(val),
                  borderRadius: 24,
                  fillColor: AppColors.background,
                  borderColor: _isRecording
                      ? Colors.red.shade300
                      : AppColors.border,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 10,
                  ),
                  prefixIcon: IconButton(
                    icon: Icon(
                      hasAttachment
                          ? Icons.check_circle_rounded
                          : Icons.camera_alt_outlined,
                      color: hasAttachment
                          ? AppColors.primary
                          : AppColors.textSecondary,
                      size: 22,
                    ),
                    tooltip: l10n?.aiAttachImage ?? 'Đính kèm ảnh',
                    onPressed: _showImageSourceSheet,
                    constraints: const BoxConstraints(
                      minWidth: 40,
                      minHeight: 40,
                    ),
                  ),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _isRecording ? Icons.mic_rounded : Icons.mic_none_rounded,
                      color: _isRecording
                          ? Colors.red.shade500
                          : AppColors.textSecondary,
                      size: 22,
                    ),
                    tooltip: _isRecording
                        ? (Localizations.localeOf(context).languageCode == 'en'
                              ? 'Stop recording'
                              : 'Dừng ghi âm')
                        : (Localizations.localeOf(context).languageCode == 'en'
                              ? 'Enter by voice'
                              : 'Nhập bằng giọng nói'),
                    onPressed: _isTyping ? null : _toggleVoiceRecording,
                    constraints: const BoxConstraints(
                      minWidth: 40,
                      minHeight: 40,
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 8),

              // Right: Independent circular Send button
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: _canSend
                      ? AppColors.primary
                      : AppColors.border.withAlpha(120),
                  shape: BoxShape.circle,
                  boxShadow: _canSend
                      ? [
                          BoxShadow(
                            color: AppColors.primary.withAlpha(70),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                child: IconButton(
                  icon: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 180),
                    child: _isRecording
                        ? const Icon(
                            Icons.check_rounded,
                            key: ValueKey('check'),
                            size: 20,
                          )
                        : const Icon(
                            Icons.arrow_upward_rounded,
                            key: ValueKey('send'),
                            size: 20,
                          ),
                  ),
                  onPressed: _canSend
                      ? () {
                          if (_isRecording) {
                            _stopVoiceRecording();
                          } else {
                            _sendMessage(_textController.text);
                          }
                        }
                      : null,
                  color: _canSend
                      ? AppColors.onPrimary
                      : AppColors.textSecondary.withAlpha(140),
                  padding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionChip(String label) {
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: ActionChip(
        label: Text(label),
        labelStyle: const TextStyle(
          color: AppColors.primary,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
        backgroundColor: AppColors.accent.withAlpha(150),
        side: BorderSide(color: AppColors.primary.withAlpha(30)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        onPressed: () => _sendMessage(label),
      ),
    );
  }
}
