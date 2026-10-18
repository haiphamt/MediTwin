import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../medicine/domain/models/prescription_model.dart';
import '../../../medicine/presentation/providers/medicine_list_provider.dart';
import '../../../auth/presentation/providers/user_provider.dart';
import '../../data/repositories/chatbot_repository.dart';
import '../../domain/models/chatbot_models.dart';
import '../providers/ai_chat_provider.dart';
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
  bool _isRecording = false;
  String _voiceTranscript = '';
  Timer? _voiceTimer;
  int _voiceSeconds = 0;

  /// Wave animation controller
  late AnimationController _waveController;

  bool get _canSend =>
      _textController.text.trim().isNotEmpty ||
      _attachedImageLabel != null ||
      _voiceTranscript.isNotEmpty;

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

  Future<void> _sendMessage(String text) async {
    final isEn = Localizations.localeOf(context).languageCode == 'en';
    final trimmedText = text.trim();
    final imageBytes = _attachedImageBytes;
    final imageName = _attachedImageLabel;
    final imageMimeType = _attachedImageMimeType;
    final effectiveText = trimmedText.isNotEmpty
        ? trimmedText
        : (_voiceTranscript.isNotEmpty
              ? _voiceTranscript
              : (isEn
                    ? 'Please analyze this health image.'
                    : 'Hãy phân tích hình ảnh sức khỏe này.'));

    if (effectiveText.trim().isEmpty && imageBytes == null) return;
    if (_isTyping) return;

    _textController.clear();
    FocusScope.of(context).unfocus();
    setState(() {
      _attachedImageLabel = null;
      _attachedImageBytes = null;
      _attachedImageMimeType = null;
      _voiceTranscript = '';
      _isTyping = true;
    });

    ref
        .read(aiChatProvider.notifier)
        .addMessage(
          AiMessage(
            id: 'user_${DateTime.now().microsecondsSinceEpoch}',
            text: effectiveText,
            isMe: true,
            time: DateTime.now(),
            imageBytes: imageBytes,
            imageName: imageName,
          ),
        );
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
              prescriptionContext: prescriptionContext,
              revokePrescriptionAccess: !_shareMeds,
              imageBytes: imageBytes,
              imageMimeType: imageMimeType,
            ),
          );
      if (!mounted) return;
      setState(() {
        _isTyping = false;
        _prescriptionMode = response.prescriptionMode;
      });
      _streamAiResponse(
        response.reply,
        intent: response.intent,
        matchedDrug: response.matchedDrug,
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
            ),
          );
      _scrollToBottom();
    }
  }

  // Kept as reference for the original prototype response scenarios.
  // ignore: unused_element
  void _sendMockMessage(String text) {
    final isEn = Localizations.localeOf(context).languageCode == 'en';
    final hasContent =
        text.trim().isNotEmpty ||
        _attachedImageLabel != null ||
        _voiceTranscript.isNotEmpty;
    if (!hasContent) return;

    // Build effective message text
    final effectiveText = text.trim().isNotEmpty
        ? text.trim()
        : (_voiceTranscript.isNotEmpty
              ? _voiceTranscript
              : (isEn
                    ? '[Sent photo: $_attachedImageLabel]'
                    : '[Đã gửi ảnh: $_attachedImageLabel]'));

    _textController.clear();
    // Reset attachment & voice state
    setState(() {
      _attachedImageLabel = null;
      _voiceTranscript = '';
    });
    FocusScope.of(context).unfocus();

    // 1. Add User Message to Riverpod
    final userMsg = AiMessage(
      id: 'user_${DateTime.now().millisecondsSinceEpoch}',
      text: effectiveText,
      isMe: true,
      time: DateTime.now(),
    );
    ref.read(aiChatProvider.notifier).addMessage(userMsg);

    // 2. Show thinking state
    setState(() {
      _isTyping = true;
    });

    _scrollToBottom();

    // 3. Generate response and simulate streaming
    String aiResponseText = '';
    final query = text.toLowerCase();

    if (query.contains('xét nghiệm') ||
        query.contains('glucose') ||
        query.contains('máu') ||
        query.contains('blood') ||
        query.contains('lab')) {
      if (!_shareLabs) {
        aiResponseText = isEn
            ? 'Hello, you have not shared your lab test data. To analyze lab metrics, please enable "Lab Test Results" in privacy settings.'
            : 'Chào bạn, bạn chưa chia sẻ dữ liệu xét nghiệm của mình. Để tôi phân tích chỉ số xét nghiệm, vui lòng chọn cấp quyền truy cập "Kết quả xét nghiệm" trong bảng cài đặt riêng tư.';
      } else {
        aiResponseText = isEn
            ? 'Based on your latest blood test results:\n'
                  '* **Glucose (Fasting Blood Sugar)**: **6.4 mmol/L** (Higher than normal reference 3.9 - 5.6 mmol/L). This indicates *pre-diabetes* stage.\n'
                  '* **Lifestyle Recommendations**:\n'
                  '  1. Restrict refined carbohydrates (white rice, white bread) and sweetened beverages.\n'
                  '  2. Increase fresh green vegetables, lean proteins, and fiber.\n'
                  '  3. Engage in moderate physical exercise for at least 30 minutes daily.\n'
                  '  4. Retest fasting blood glucose in 3 months to monitor progress.\n\n'
                  '```\n'
                  'Glucose: 6.4 mmol/L (Normal: 3.9 - 5.6)\n'
                  '```'
            : 'Dựa trên kết quả xét nghiệm máu gần nhất của bạn:\n'
                  '* **Glucose (Đường huyết lúc đói)**: **6.4 mmol/L** (Cao hơn mức bình thường 3.9 - 5.6 mmol/L). Đây là dấu hiệu của giai đoạn *tiền tiểu đường*.\n'
                  '* **Khuyến nghị lối sống**:\n'
                  '  1. Hạn chế tinh bột tinh chế (cơm trắng, bánh mì), đồ uống có đường.\n'
                  '  2. Tăng cường rau xanh, protein sạch và chất xơ.\n'
                  '  3. Tập thể dục nhẹ nhàng ít nhất 30 phút mỗi ngày.\n'
                  '  4. Đo lại Glucose máu sau 3 tháng để đánh giá tiến triển.\n\n'
                  '```\n'
                  'Glucose: 6.4 mmol/L (Normal: 3.9 - 5.6)\n'
                  '```';
      }
    } else if (query.contains('thuốc cúm') ||
        query.contains('huyết áp') ||
        query.contains('flu') ||
        query.contains('blood pressure') ||
        query.contains('hypertension')) {
      if (!_shareMeds) {
        aiResponseText = isEn
            ? 'Hello, you have not shared your medication data. To check drug interactions, please enable "Current Medications" in privacy settings.'
            : 'Chào bạn, bạn chưa chia sẻ dữ liệu thuốc của mình. Để tôi kiểm tra tương tác thuốc, vui lòng chọn cấp quyền truy cập "Thuốc đang dùng" trong bảng cài đặt riêng tư.';
      } else {
        aiResponseText = isEn
            ? 'Combining common cold/flu drugs with antihypertensives requires caution:\n'
                  '* **Interaction Warning**: Multi-symptom cold medications frequently contain vasoconstrictors like **Phenylephrine** or **Pseudoephedrine**. These constrict blood vessels, causing sudden blood pressure spikes and reducing the efficacy of your hypertension medication.\n'
                  '* **Recommendations**:\n'
                  '  1. Use single-ingredient Paracetamol / Acetaminophen for fever and mild headache.\n'
                  '  2. Avoid combination products labeled "Decongestant" or containing vasoconstrictors.\n'
                  '  3. Monitor your blood pressure regularly while managing flu symptoms.\n\n'
                  '```\n'
                  'Phenylephrine / Pseudoephedrine + Anti-hypertensives = Risk of hypertensive crisis\n'
                  '```'
            : 'Việc kết hợp thuốc cảm cúm với thuốc điều trị tăng huyết áp cần đặc biệt thận trọng:\n'
                  '* **Cảnh báo tương tác**: Các dòng thuốc cảm cúm (như Panadol cảm cúm, Decolgen) thường chứa hoạt chất co mạch **Phenylephrine** hoặc **Pseudoephedrine**. Các chất này có thể làm **co mạch máu** gây tăng huyết áp đột ngột và giảm hiệu lực của thuốc huyết áp bạn đang uống.\n'
                  '* **Giải pháp khuyên dùng**:\n'
                  '  1. Nên chọn Paracetamol đơn chất để hạ sốt/giảm đau đầu thông thường.\n'
                  '  2. Tránh các chế phẩm cảm cúm phối hợp có nhãn chứa chữ "Co-congestant" hoặc "chất co mạch".\n'
                  '  3. Kiểm tra huyết áp thường xuyên hơn trong thời gian cảm cúm.\n\n'
                  '```\n'
                  'Phenylephrine / Pseudoephedrine + Anti-hypertensives = Risk of hypertensive crisis\n'
                  '```';
      }
    } else if (query.contains('ăn kiêng') ||
        query.contains('tiểu đường') ||
        query.contains('diet') ||
        query.contains('diabetes')) {
      if (!_shareLabs && !_shareMeds) {
        aiResponseText = isEn
            ? 'Hello, dietary advice for diabetes requires knowing your blood sugar and medications. Please grant access to "Current Medications" or "Lab Test Results" for the most accurate guidance.'
            : 'Chào bạn, chế độ ăn kiêng cho bệnh tiểu đường cần dựa trên chỉ số đường huyết và các thuốc bạn đang dùng. Vui lòng cấp quyền truy cập "Thuốc đang dùng" hoặc "Kết quả xét nghiệm" để tôi tư vấn chính xác nhất.';
      } else {
        aiResponseText = isEn
            ? 'Healthy dietary guidelines for diabetes / pre-diabetes:\n'
                  '* **Core Principles**:\n'
                  '  1. Eat meals on a consistent schedule to prevent hypoglycemia.\n'
                  '  2. Divide your food into smaller, balanced portions throughout the day.\n'
                  '  3. Replace simple carbs with complex, low-GI whole grains (brown rice, oats, quinoa).\n'
                  '  4. Choose low-sugar fruits (grapefruit, guava, berries) and avoid dried fruits.\n\n'
                  '```\n'
                  'Balanced Nutrition = Effective Blood Glucose Management\n'
                  '```'
            : 'Chế độ dinh dưỡng lành mạnh cho người bệnh tiểu đường/tiền tiểu đường:\n'
                  '* **Nguyên tắc ăn uống**:\n'
                  '  1. Ăn đúng giờ, không bỏ bữa để tránh hạ đường huyết.\n'
                  '  2. Chia nhỏ khẩu phần ăn thành nhiều bữa phụ trong ngày.\n'
                  '  3. Thay thế tinh bột nhanh bằng tinh bột hấp thu chậm (gạo lứt, yến mạch).\n'
                  '  4. Ăn trái cây ít ngọt (bưởi, ổi, táo) và tránh hoa quả sấy khô.\n\n'
                  '```\n'
                  'Ăn uống khoa học = Kiểm soát đường huyết hiệu quả\n'
                  '```';
      }
    } else {
      aiResponseText = isEn
          ? 'Hello! I am your AI Health Assistant. I can support you with:\n'
                '* **Medication Advice**: Safe administration and interaction checks.\n'
                '* **Lab Analysis**: Explaining hematology and biochemistry metrics.\n'
                '* **Medical Consultation**: Symptom guidance and preventive care.\n\n'
                'What health questions can I answer for you today?'
          : 'Chào bạn! Tôi là Trợ lý AI chăm sóc sức khỏe của bạn. Tôi có thể hỗ trợ các thông tin sau:\n'
                '* **Nhắc nhở uống thuốc**: Hướng dẫn dùng thuốc an toàn.\n'
                '* **Phân tích chỉ số**: Giải thích các chỉ số xét nghiệm huyết học, sinh hóa.\n'
                '* **Chăm sóc y tế**: Tư vấn triệu chứng và hướng dẫn phòng ngừa.\n\n'
                'Bạn cần tôi giải đáp thắc mắc nào hôm nay?';
    }

    Future.delayed(const Duration(milliseconds: 1200), () {
      if (!mounted) return;
      setState(() {
        _isTyping = false;
      });

      _streamAiResponse(aiResponseText);
    });
  }

  void _streamAiResponse(
    String fullText, {
    String? intent,
    String? matchedDrug,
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

  void _regenerateResponse(String aiMsgId, String userQuery) {
    ref.read(aiChatProvider.notifier).deleteMessage(aiMsgId);
    setState(() {
      _isTyping = true;
    });
    _scrollToBottom();

    // Simulate AI response delay
    Future.delayed(const Duration(milliseconds: 1000), () {
      if (!mounted) return;
      setState(() {
        _isTyping = false;
      });
      _sendMessage(userQuery);
    });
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
        'icon': Icons.bar_chart_rounded,
        'title': l10n?.aiCapLabAnalysis ?? 'Phân tích\nxét nghiệm',
      },
      {
        'icon': Icons.calendar_today_outlined,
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
                      _buildParsedContent(text, isMe, theme),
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
                                msg.intent!,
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
                      if (precedingQuery.isNotEmpty)
                        IconButton(
                          icon: const Icon(Icons.refresh_rounded, size: 16),
                          onPressed: () =>
                              _regenerateResponse(msg.id, precedingQuery),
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
      final mimeType = switch (extension) {
        'png' => 'image/png',
        'webp' => 'image/webp',
        'gif' => 'image/gif',
        _ => 'image/jpeg',
      };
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
  void _toggleVoiceRecording() {
    final isEn = Localizations.localeOf(context).languageCode == 'en';
    if (_isRecording) {
      // Stop recording → commit transcript
      _voiceTimer?.cancel();
      _waveController.stop();
      final transcript = isEn
          ? 'Analyze my latest blood test results'
          : 'Phân tích kết quả xét nghiệm gần nhất của tôi';
      setState(() {
        _isRecording = false;
        _voiceTranscript = transcript;
        _textController.text = transcript;
        _textController.selection = TextSelection.collapsed(
          offset: transcript.length,
        );
        _voiceSeconds = 0;
      });
    } else {
      // Start recording
      _waveController.repeat();
      _voiceSeconds = 0;
      _voiceTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() => _voiceSeconds++);
      });
      setState(() {
        _isRecording = true;
        _voiceTranscript = '';
      });
    }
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
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.image_rounded,
                        size: 20,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          _attachedImageLabel!,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () => setState(() {
                          _attachedImageLabel = null;
                          _attachedImageBytes = null;
                          _attachedImageMimeType = null;
                        }),
                        child: Container(
                          padding: const EdgeInsets.all(2),
                          decoration: const BoxDecoration(
                            color: AppColors.border,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.close_rounded,
                            size: 14,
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
                    child: Text(
                      l10n?.aiRecordingWithSec(_voiceSeconds) ??
                          'Đang ghi âm... ${_voiceSeconds}s',
                      style: TextStyle(
                        color: Colors.red.shade700,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      _voiceTimer?.cancel();
                      _waveController.stop();
                      setState(() {
                        _isRecording = false;
                        _voiceSeconds = 0;
                      });
                    },
                    child: Icon(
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
                        ? (l10n?.cancel ?? 'Dừng ghi âm')
                        : (l10n?.aiVoiceRecognizing ?? 'Ghi âm giọng nói'),
                    onPressed: _toggleVoiceRecording,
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
                            _toggleVoiceRecording();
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
