import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/colors.dart';

import '../../../../core/widgets/app_header.dart';
import '../../../../core/widgets/skeleton_widget.dart';
import '../../../../core/widgets/empty_state_widget.dart';
import '../../../../core/widgets/error_state_widget.dart';
import '../../../../core/widgets/app_fade_slide.dart';
import '../../../../core/widgets/community_polling.dart';
import '../providers/chat_provider.dart';
import '../widgets/chat_list_item.dart';

class ChatListScreen extends ConsumerStatefulWidget {
  const ChatListScreen({super.key});

  @override
  ConsumerState<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends ConsumerState<ChatListScreen>
    with CommunityPolling<ChatListScreen> {
  String _query = '';

  @override
  void refreshCommunity() =>
      ref.read(chatListProvider.notifier).loadConversations(silent: true);

  @override
  void dispose() {
    stopCommunityPolling();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    startCommunityPolling();
    // Refresh list when arriving
    Future.microtask(
      () => ref.read(chatListProvider.notifier).loadConversations(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final chatState = ref.watch(chatListProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          AppHeader(
            showNotifications: false,
            title: 'Tin nhắn',
            variant: AppHeaderVariant.simple,
            showProfileIcon: false,
            showSearch: true,
            searchHint: 'Tìm kiếm bệnh nhân...',
            onSearch: (value) =>
                setState(() => _query = value.trim().toLowerCase()),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                await ref.read(chatListProvider.notifier).loadConversations();
              },
              color: AppColors.primary,
              child: _buildBody(chatState),
            ),
          ),
        ],
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 84),
        child: FloatingActionButton(
          heroTag: 'chat_new_fab',
          onPressed: () => context.push('/chat/new'),
          backgroundColor: AppColors.primary,
          elevation: 4,
          child: const Icon(Icons.add_rounded, color: Colors.white, size: 28),
        ),
      ),
    );
  }

  Widget _buildBody(ChatListState state) {
    if (state.isLoading &&
        (state.conversations == null || state.conversations!.isEmpty)) {
      return ListView.builder(
        padding: const EdgeInsets.only(top: 8, bottom: 100),
        itemCount: 5,
        itemBuilder: (context, index) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              const SkeletonWidget(width: 52, height: 52, borderRadius: 26),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    SkeletonWidget(width: 140, height: 16),
                    SizedBox(height: 8),
                    SkeletonWidget(width: 220, height: 12),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (state.error != null && state.conversations == null) {
      return ErrorStateWidget(
        message: state.error!,
        onRetry: () => ref.read(chatListProvider.notifier).loadConversations(),
      );
    }

    if (state.conversations == null || state.conversations!.isEmpty) {
      return EmptyStateWidget(
        icon: Icons.chat_bubble_outline,
        title: 'Chưa có cuộc trò chuyện nào',
        message:
            'Bắt đầu cuộc trò chuyện hoặc gửi tin nhắn cho bệnh nhân từ mục tìm kiếm.',
        buttonText: 'Tạo trò chuyện',
        onButtonPressed: () => context.push('/chat/new'),
      );
    }

    final conversations = state.conversations!
        .where((c) => c.partnerName.toLowerCase().contains(_query))
        .toList();
    final pending = conversations.where((c) => c.status == 'pending').toList();
    final active = conversations.where((c) => c.status == 'active').toList();
    int itemIndex = 0;

    return ListView(
      padding: const EdgeInsets.only(top: 8, bottom: 100),
      children: [
        if (state.error != null)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              state.error!,
              style: const TextStyle(color: AppColors.error),
            ),
          ),
        if (conversations.isEmpty)
          const Padding(
            padding: EdgeInsets.all(32),
            child: Text(
              'Không tìm thấy cuộc trò chuyện phù hợp.',
              textAlign: TextAlign.center,
            ),
          ),
        if (pending.isNotEmpty) ...[
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            child: Text(
              'Đang chờ phản hồi',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: AppColors.textHint,
              ),
            ),
          ),
          ...pending.map((c) {
            final currentIndex = itemIndex++;
            return AppFadeSlide(
              key: ValueKey(c.conversationID),
              index: currentIndex,
              delayMs: 35,
              duration: const Duration(milliseconds: 240),
              child: ChatListItem(
                conversation: c,
                onTap: () => context.push('/chat/${c.conversationID}'),
              ),
            );
          }),
          const Divider(height: 24),
        ],
        if (active.isNotEmpty) ...[
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            child: Text(
              'Đang trò chuyện',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: AppColors.textHint,
              ),
            ),
          ),
          ...active.map((c) {
            final currentIndex = itemIndex++;
            return AppFadeSlide(
              key: ValueKey(c.conversationID),
              index: currentIndex,
              delayMs: 35,
              duration: const Duration(milliseconds: 240),
              child: ChatListItem(
                conversation: c,
                onTap: () => context.push('/chat/${c.conversationID}'),
              ),
            );
          }),
        ],
        if (conversations.any((c) => c.status == 'rejected')) ...[
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            child: Text(
              'Đã từ chối',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: AppColors.textHint,
              ),
            ),
          ),
          ...conversations
              .where((c) => c.status == 'rejected')
              .map(
                (c) => ChatListItem(
                  conversation: c,
                  onTap: () => context.push('/chat/${c.conversationID}'),
                ),
              ),
        ],
      ],
    );
  }
}
