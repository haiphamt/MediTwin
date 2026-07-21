import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

class AiAssistantScreen extends StatefulWidget {
  const AiAssistantScreen({super.key});

  @override
  State<AiAssistantScreen> createState() => _AiAssistantScreenState();
}

class _AiAssistantScreenState extends State<AiAssistantScreen> {
  final List<Map<String, dynamic>> _messages = [];
  final TextEditingController _textController = TextEditingController();
  bool _hasStarted = false;
  
  bool _shareMeds = true;
  bool _shareLabs = false;

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _showPrivacyBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          final theme = Theme.of(context);
          return Container(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Quyá»n riÃªng tÆ° AI',
                      style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Chá»n dá»¯ liá»‡u báº¡n muá»‘n AI sá»­ dá»¥ng Ä‘á»ƒ tÆ° váº¥n tá»‘t hÆ¡n. Dá»¯ liá»‡u nÃ y chá»‰ Ä‘Æ°á»£c dÃ¹ng trong phiÃªn báº£n trÃ² chuyá»‡n hiá»‡n táº¡i.',
                  style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
                const SizedBox(height: 24),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Thuá»‘c Ä‘ang dÃ¹ng', style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: const Text('GiÃºp AI kiá»ƒm tra tÆ°Æ¡ng tÃ¡c thuá»‘c'),
                  value: _shareMeds,
                  onChanged: (val) => setModalState(() => _shareMeds = val!),
                  activeColor: theme.colorScheme.primary,
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Káº¿t quáº£ xÃ©t nghiá»‡m', style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: const Text('GiÃºp AI tÆ° váº¥n dá»±a trÃªn chá»‰ sá»‘ sá»©c khá»e'),
                  value: _shareLabs,
                  onChanged: (val) => setModalState(() => _shareLabs = val!),
                  activeColor: theme.colorScheme.primary,
                ),
                const SizedBox(height: 32),
                FilledButton(
                  onPressed: () {
                    Navigator.pop(context);
                    setState(() {
                      _hasStarted = true;
                      _messages.add({
                        'isMe': false,
                        'text': 'ChÃ o báº¡n, tÃ´i lÃ  trá»£ lÃ½ AI. TÃ´i cÃ³ thá»ƒ giÃºp gÃ¬ cho báº¡n hÃ´m nay?',
                      });
                    });
                  },
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: const StadiumBorder(),
                  ),
                  child: const Text('Báº¯t Ä‘áº§u tÆ° váº¥n', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _sendMessage() {
    if (_textController.text.trim().isEmpty) return;
    final text = _textController.text.trim();
    _textController.clear();
    setState(() {
      _messages.insert(0, {'isMe': true, 'text': text});
    });
    
    // Simulate AI response
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        setState(() {
          _messages.insert(0, {'isMe': false, 'text': 'TÃ´i Ä‘Ã£ ghi nháº­n thÃ´ng tin cá»§a báº¡n. (ÄÃ¢y lÃ  pháº£n há»“i máº«u tá»« AI)'});
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Trá»£ lÃ½ AI', style: TextStyle(fontWeight: FontWeight.w600)),
        centerTitle: true,
        backgroundColor: AppColors.background,
        scrolledUnderElevation: 0,
        elevation: 0,
        actions: [
          if (_hasStarted)
            IconButton(
              icon: const Icon(Icons.info_outline_rounded),
              onPressed: _showPrivacyBottomSheet,
            ),
        ],
      ),
      body: !_hasStarted
          ? _buildWelcomeScreen(theme)
          : _buildChatScreen(theme),
    );
  }

  Widget _buildWelcomeScreen(ThemeData theme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.auto_awesome_rounded, size: 64, color: theme.colorScheme.onPrimaryContainer),
            ),
            const SizedBox(height: 32),
            Text(
              'Trá»£ lÃ½ sá»©c khá»e AI',
              style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Text(
              'TÃ´i cÃ³ thá»ƒ giáº£i Ä‘Ã¡p tháº¯c máº¯c vá» sá»©c khá»e, thuá»‘c men vÃ  phÃ¢n tÃ­ch káº¿t quáº£ xÃ©t nghiá»‡m cá»§a báº¡n.',
              style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 48),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _showPrivacyBottomSheet,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: const StadiumBorder(),
                ),
                child: const Text('Báº¯t Ä‘áº§u trÃ² chuyá»‡n', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChatScreen(ThemeData theme) {
    return Column(
      children: [
        Expanded(
          child: ListView.separated(
            reverse: true,
            padding: const EdgeInsets.all(16),
            itemCount: _messages.length,
            separatorBuilder: (context, index) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              final msg = _messages[index];
              final isMe = msg['isMe'];
              return Align(
                alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: isMe ? theme.colorScheme.primary : theme.colorScheme.onSurface.withOpacity(0.04),
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(20),
                      topRight: const Radius.circular(20),
                      bottomLeft: Radius.circular(isMe ? 20 : 4),
                      bottomRight: Radius.circular(isMe ? 4 : 20),
                    ),
                  ),
                  child: Text(
                    msg['text'],
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: isMe ? theme.colorScheme.onPrimary : theme.colorScheme.onSurface,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                offset: const Offset(0, -4),
                blurRadius: 16,
              ),
            ],
          ),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.attach_file_rounded),
                onPressed: () {},
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _textController,
                  decoration: InputDecoration(
                    hintText: 'Há»i AI...',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: theme.colorScheme.onSurface.withOpacity(0.04),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => _sendMessage(),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary,
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  icon: const Icon(Icons.send_rounded),
                  onPressed: _sendMessage,
                  color: theme.colorScheme.onPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
