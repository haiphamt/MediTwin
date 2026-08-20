import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../auth/presentation/providers/user_provider.dart';
import '../providers/ai_chat_provider.dart';
import '../../../../core/shared_widgets/primary_button.dart';

class AiAssistantScreen extends ConsumerStatefulWidget {
  const AiAssistantScreen({super.key});

  @override
  ConsumerState<AiAssistantScreen> createState() => _AiAssistantScreenState();
}

class _AiAssistantScreenState extends ConsumerState<AiAssistantScreen> {
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isTyping = false;
  
  bool _shareMeds = false;
  bool _shareLabs = false;

  final List<String> _suggestedPrompts = [
    'Phân tích xét nghiệm máu gần nhất của tôi',
    'Tôi có thể uống thuốc cúm chung với thuốc huyết áp không?',
    'Thực đơn ăn kiêng cho người tiểu đường',
    'Làm sao để giảm đau đầu hiệu quả?',
  ];

  final List<Map<String, dynamic>> _capabilities = [
    {'icon': Icons.medical_services_outlined, 'title': 'Tư vấn\nthuốc'},
    {'icon': Icons.bar_chart_rounded, 'title': 'Phân tích\nxét nghiệm'},
    {'icon': Icons.calendar_today_outlined, 'title': 'Nhắc nhở\nsức khỏe'},
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _showPrivacyBottomSheet();
    });
  }

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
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
                          'Chia sẻ dữ liệu y tế',
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.bold,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded, color: AppColors.textSecondary),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Chọn dữ liệu bạn muốn AI sử dụng để cung cấp câu trả lời cá nhân hóa chính xác hơn.',
                    style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 24),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Thuốc đang dùng', style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                    subtitle: const Text('Giúp AI kiểm tra tương tác thuốc', style: TextStyle(color: AppColors.textSecondary)),
                    value: _shareMeds,
                    onChanged: (val) => setModalState(() => _shareMeds = val!),
                    activeColor: AppColors.primary,
                  ),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Kết quả xét nghiệm', style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                    subtitle: const Text('Giúp AI tư vấn dựa trên chỉ số sức khỏe', style: TextStyle(color: AppColors.textSecondary)),
                    value: _shareLabs,
                    onChanged: (val) => setModalState(() => _shareLabs = val!),
                    activeColor: AppColors.primary,
                  ),
                  const SizedBox(height: 32),
                  SizedBox(
                    height: 50,
                    child: PrimaryButton(
                      text: 'Lưu tùy chọn',
                      onPressed: () => Navigator.pop(context),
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

  void _sendMessage(String text) {
    if (text.trim().isEmpty) return;
    _textController.clear();
    FocusScope.of(context).unfocus();

    // 1. Add User Message to Riverpod
    final userMsg = AiMessage(
      id: 'user_${DateTime.now().millisecondsSinceEpoch}',
      text: text.trim(),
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
    
    if (query.contains('xét nghiệm') || query.contains('glucose') || query.contains('máu')) {
      if (!_shareLabs) {
        aiResponseText = 'Chào bạn, bạn chưa chia sẻ dữ liệu xét nghiệm của mình. Để tôi phân tích chỉ số xét nghiệm, vui lòng chọn cấp quyền truy cập "Kết quả xét nghiệm" trong bảng cài đặt riêng tư.';
      } else {
        aiResponseText = 'Dựa trên kết quả xét nghiệm máu gần nhất của bạn:\n'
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
    } else if (query.contains('thuốc cúm') || query.contains('huyết áp')) {
      if (!_shareMeds) {
        aiResponseText = 'Chào bạn, bạn chưa chia sẻ dữ liệu thuốc của mình. Để tôi kiểm tra tương tác thuốc, vui lòng chọn cấp quyền truy cập "Thuốc đang dùng" trong bảng cài đặt riêng tư.';
      } else {
        aiResponseText = 'Việc kết hợp thuốc cảm cúm với thuốc điều trị tăng huyết áp cần đặc biệt thận trọng:\n'
            '* **Cảnh báo tương tác**: Các dòng thuốc cảm cúm (như Panadol cảm cúm, Decolgen) thường chứa hoạt chất co mạch **Phenylephrine** hoặc **Pseudoephedrine**. Các chất này có thể làm **co mạch máu** gây tăng huyết áp đột ngột và giảm hiệu lực của thuốc huyết áp bạn đang uống.\n'
            '* **Giải pháp khuyên dùng**:\n'
            '  1. Nên chọn Paracetamol đơn chất để hạ sốt/giảm đau đầu thông thường.\n'
            '  2. Tránh các chế phẩm cảm cúm phối hợp có nhãn chứa chữ "Co-congestant" hoặc "chất co mạch".\n'
            '  3. Kiểm tra huyết áp thường xuyên hơn trong thời gian cảm cúm.\n\n'
            '```\n'
            'Phenylephrine / Pseudoephedrine + Anti-hypertensives = Risk of hypertensive crisis\n'
            '```';
      }
    } else if (query.contains('ăn kiêng') || query.contains('tiểu đường')) {
      if (!_shareLabs && !_shareMeds) {
        aiResponseText = 'Chào bạn, chế độ ăn kiêng cho bệnh tiểu đường cần dựa trên chỉ số đường huyết và các thuốc bạn đang dùng. Vui lòng cấp quyền truy cập "Thuốc đang dùng" hoặc "Kết quả xét nghiệm" để tôi tư vấn chính xác nhất.';
      } else {
        aiResponseText = 'Chế độ dinh dưỡng lành mạnh cho người bệnh tiểu đường/tiền tiểu đường:\n'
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
      aiResponseText = 'Chào bạn! Tôi là Trợ lý AI chăm sóc sức khỏe của bạn. Tôi có thể hỗ trợ các thông tin sau:\n'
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

  void _streamAiResponse(String fullText) {
    final aiMsgId = 'ai_${DateTime.now().millisecondsSinceEpoch}';
    final initialMsg = AiMessage(
      id: aiMsgId,
      text: '',
      isMe: false,
      time: DateTime.now(),
      isStreaming: true,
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
        ref.read(aiChatProvider.notifier).updateMessageText(aiMsgId, fullText, isStreaming: false);
      } else {
        final currentText = fullText.substring(0, charIndex);
        ref.read(aiChatProvider.notifier).updateMessageText(aiMsgId, currentText, isStreaming: true);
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
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Đã sao chép vào bộ nhớ tạm!'), backgroundColor: Colors.green),
    );
  }

  @override
  Widget build(BuildContext context) {
    final messages = ref.watch(aiChatProvider);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppColors.primary.withAlpha(30),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.auto_awesome_rounded, color: AppColors.primary, size: 20),
            ),
            const SizedBox(width: 8),
            const Flexible(
              child: Text(
                'Trợ lý AI',
                style: TextStyle(fontWeight: FontWeight.w600),
                overflow: TextOverflow.ellipsis,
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
            tooltip: 'Tùy chỉnh dữ liệu chia sẻ',
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: messages.isEmpty ? _buildWelcomeScreen() : _buildChatScreen(messages),
          ),
          _buildInputArea(messages),
        ],
      ),
    );
  }

  Widget _buildWelcomeScreen() {
    final userName = ref.watch(userProvider)?.fullName ?? 'Tiền Lê';
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          Text(
            'Chào $userName',
            style: theme.textTheme.headlineMedium?.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.bold,
              fontSize: 28,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tôi có thể giúp gì cho sức khỏe của bạn hôm nay?',
            style: theme.textTheme.titleMedium?.copyWith(
              color: AppColors.textSecondary,
              height: 1.4,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 32),
          Text(
            'Khả năng của AI',
            style: theme.textTheme.titleSmall?.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: _capabilities.map((cap) => Expanded(
                  child: Container(
                    margin: EdgeInsets.only(right: cap == _capabilities.last ? 0 : 12),
                    padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 8),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFE5E7EB), width: 1.2),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(cap['icon'] as IconData, color: AppColors.primary, size: 32),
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
                )).toList(),
          ),
          const SizedBox(height: 32),
          Text(
            'Gợi ý câu hỏi',
            style: theme.textTheme.titleSmall?.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 16),
          ..._suggestedPrompts.map((prompt) => Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => _sendMessage(prompt),
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3F7FE),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFE2ECFF), width: 1),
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
                          const Icon(Icons.chevron_right_rounded, size: 20, color: AppColors.primary),
                        ],
                      ),
                    ),
                  ),
                ),
              )),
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
    return Align(
      alignment: Alignment.centerLeft,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: AppColors.primary.withAlpha(30),
            child: const Icon(Icons.auto_awesome_rounded, size: 16, color: AppColors.primary),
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
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Đang suy nghĩ', style: TextStyle(color: AppColors.textSecondary, fontSize: 13, fontStyle: FontStyle.italic)),
                SizedBox(width: 8),
                SizedBox(width: 12, height: 12, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(AiMessage msg, String precedingQuery) {
    final theme = Theme.of(context);
    final isMe = msg.isMe;
    final text = msg.text;
    final timeStr = DateFormat('HH:mm').format(msg.time);

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          if (!isMe) ...[
            CircleAvatar(
              radius: 16,
              backgroundColor: AppColors.primary.withAlpha(30),
              child: const Icon(Icons.auto_awesome_rounded, size: 16, color: AppColors.primary),
            ),
            const SizedBox(width: 12),
          ],
          
          Flexible(
            child: Column(
              crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: isMe ? AppColors.primary : AppColors.surface,
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(20),
                      topRight: const Radius.circular(20),
                      bottomLeft: Radius.circular(isMe ? 20 : 4),
                      bottomRight: Radius.circular(isMe ? 4 : 20),
                    ),
                    border: isMe ? null : Border.all(color: AppColors.border, width: 1),
                  ),
                  child: Column(
                    crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                    children: [
                      _buildParsedContent(text, isMe, theme),
                      const SizedBox(height: 6),
                      Text(
                        timeStr,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: isMe ? AppColors.onPrimary.withAlpha(150) : AppColors.textSecondary.withAlpha(150),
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
                        tooltip: 'Sao chép',
                        constraints: const BoxConstraints(),
                        padding: const EdgeInsets.all(6),
                        color: AppColors.textSecondary,
                      ),
                      if (precedingQuery.isNotEmpty)
                        IconButton(
                          icon: const Icon(Icons.refresh_rounded, size: 16),
                          onPressed: () => _regenerateResponse(msg.id, precedingQuery),
                          tooltip: 'Thử lại',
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
              child: const Icon(Icons.person_rounded, size: 18, color: AppColors.primary),
            ),
          ]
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
                const Text('• ', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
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
              child: RichText(
                text: _parseBoldText(line, theme, isMe),
              ),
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
          ? [Text(text, style: theme.textTheme.bodyMedium?.copyWith(height: 1.5, color: AppColors.textPrimary))]
          : children,
    );
  }

  TextSpan _parseBoldText(String text, ThemeData theme, bool isMe) {
    final textColor = isMe ? AppColors.onPrimary : AppColors.textPrimary;
    final textStyle = theme.textTheme.bodyMedium?.copyWith(color: textColor, height: 1.5);
    final boldStyle = textStyle?.copyWith(fontWeight: FontWeight.bold);

    final parts = text.split('**');
    final List<TextSpan> spans = [];

    for (int i = 0; i < parts.length; i++) {
      final isBold = i % 2 == 1;
      spans.add(
        TextSpan(
          text: parts[i],
          style: isBold ? boldStyle : textStyle,
        ),
      );
    }

    return TextSpan(children: spans);
  }

  Widget _buildInputArea(List<AiMessage> messages) {
    return Container(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: 16 + MediaQuery.of(context).padding.bottom,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border, width: 1)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Quick actions if needed
          if (messages.isNotEmpty && !_isTyping)
            Padding(
              padding: const EdgeInsets.only(bottom: 12.0),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildQuickActionChip('Phân tích kết quả'),
                    _buildQuickActionChip('Tra cứu thuốc cúm'),
                    _buildQuickActionChip('Thực đơn tiểu đường'),
                  ],
                ),
              ),
            ),
          
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              IconButton(
                icon: const Icon(Icons.tune_rounded),
                onPressed: _showPrivacyBottomSheet,
                color: AppColors.textSecondary,
                padding: const EdgeInsets.all(12),
              ),
              Expanded(
                child: Container(
                  constraints: const BoxConstraints(maxHeight: 120),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: AppColors.border.withAlpha(150)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _textController,
                          maxLines: null,
                          textInputAction: TextInputAction.send,
                          onSubmitted: (val) => _sendMessage(val),
                          decoration: InputDecoration(
                            hintText: 'Hỏi AI sức khỏe...',
                            hintStyle: TextStyle(color: AppColors.textSecondary.withAlpha(150), fontSize: 15),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                margin: const EdgeInsets.only(bottom: 2),
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  icon: const Icon(Icons.send_rounded, size: 20),
                  onPressed: () => _sendMessage(_textController.text),
                  color: AppColors.onPrimary,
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
        labelStyle: const TextStyle(color: AppColors.primary, fontSize: 13, fontWeight: FontWeight.w600),
        backgroundColor: AppColors.accent.withAlpha(150),
        side: BorderSide(color: AppColors.primary.withAlpha(30)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        onPressed: () => _sendMessage(label),
      ),
    );
  }
}
