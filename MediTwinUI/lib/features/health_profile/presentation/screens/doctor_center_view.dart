import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/shared_widgets/offline_banner_wrapper.dart';
import '../../../../core/shared_widgets/app_text_field.dart';
import '../../../community/presentation/providers/doctor_connection_provider.dart'
    as doc_conn;
import '../widgets/health_dropdown_menu.dart';

class DoctorCenterView extends ConsumerStatefulWidget {
  final ValueChanged<HealthViewType>? onSwitchView;
  final bool isNested;
  final bool showConversationsOnly;
  final bool showExploreOnly;

  const DoctorCenterView({
    super.key,
    this.onSwitchView,
    this.isNested = false,
    this.showConversationsOnly = false,
    this.showExploreOnly = false,
  });

  @override
  ConsumerState<DoctorCenterView> createState() => _DoctorCenterViewState();
}

class _DoctorCenterViewState extends ConsumerState<DoctorCenterView> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final connState = ref.watch(doc_conn.doctorConnectionProvider);
    final connNotifier = ref.read(doc_conn.doctorConnectionProvider.notifier);

    // Filter doctors based on search query
    final filteredDoctors = connState.doctors.where((d) {
      final nameMatches = d.name.toLowerCase().contains(
        _searchQuery.toLowerCase(),
      );
      final specialtyMatches = d.specialty.toLowerCase().contains(
        _searchQuery.toLowerCase(),
      );
      final hospitalMatches = d.hospital.toLowerCase().contains(
        _searchQuery.toLowerCase(),
      );
      return nameMatches || specialtyMatches || hospitalMatches;
    }).toList();

    // Filter active conversations (status is active or revoked, or messages not empty)
    final conversationDocs = connState.doctors.where((doc) {
      final conn = connNotifier.getConnection(doc.id);
      final messages = connState.messages[doc.id] ?? [];
      return conn.state == doc_conn.DoctorConnectionStatus.active ||
          conn.state == doc_conn.DoctorConnectionStatus.revoked ||
          messages.isNotEmpty;
    }).toList();

    // Sort conversations: unread first, then by last message time (newest first)
    conversationDocs.sort((a, b) {
      final aMessages = connState.messages[a.id] ?? [];
      final bMessages = connState.messages[b.id] ?? [];

      final aUnreadCount = aMessages
          .where((m) => !m.isMe && !m.isSystem && !m.isRead)
          .length;
      final bUnreadCount = bMessages
          .where((m) => !m.isMe && !m.isSystem && !m.isRead)
          .length;

      if (aUnreadCount > 0 && bUnreadCount == 0) return -1;
      if (bUnreadCount > 0 && aUnreadCount == 0) return 1;

      final aLastTime = aMessages.isNotEmpty
          ? aMessages.last.time
          : DateTime.fromMillisecondsSinceEpoch(0);
      final bLastTime = bMessages.isNotEmpty
          ? bMessages.last.time
          : DateTime.fromMillisecondsSinceEpoch(0);

      if (aLastTime.isAfter(bLastTime)) return -1;
      if (bLastTime.isAfter(aLastTime)) return 1;

      return 0;
    });

    // Explore / Featured doctors: non-connected or pending
    final featuredDocsList = connState.doctors.where((doc) {
      final conn = connNotifier.getConnection(doc.id);
      return conn.state == doc_conn.DoctorConnectionStatus.none ||
          conn.state == doc_conn.DoctorConnectionStatus.requested ||
          conn.state == doc_conn.DoctorConnectionStatus.rejected;
    }).toList();

    final specialties = [
      {
        'name': 'Nội khoa',
        'icon': Icons.healing_rounded,
        'color': const Color(0xFFE0F2FE),
      },
      {
        'name': 'Tim mạch',
        'icon': Icons.favorite_rounded,
        'color': const Color(0xFFFCE7F3),
      },
      {
        'name': 'Nhi khoa',
        'icon': Icons.child_care_rounded,
        'color': const Color(0xFFFEF3C7),
      },
      {
        'name': 'Da liễu',
        'icon': Icons.clean_hands_rounded,
        'color': const Color(0xFFD1FAE5),
      },
      {
        'name': 'Răng hàm mặt',
        'icon': Icons.mood_rounded,
        'color': const Color(0xFFEDE9FE),
      },
      {
        'name': 'Nhãn khoa',
        'icon': Icons.visibility_rounded,
        'color': const Color(0xFFE2E8F0),
      },
    ];

    final mainContent = OfflineBannerWrapper(
      child: SafeArea(
        child: Column(
          children: [
            // Search Input (Minimal, Calm, healthcare)
            if (!widget.showConversationsOnly)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical: 12.0,
                ),
                child: AppTextField(
                  controller: _searchController,
                  onChanged: (val) {
                    setState(() {
                      _searchQuery = val.trim();
                    });
                  },
                  hintText: 'Tìm theo tên, chuyên khoa hoặc bệnh viện...',
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: AppColors.textSecondary,
                  ),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.close_rounded, size: 18),
                          onPressed: () {
                            setState(() {
                              _searchQuery = '';
                              _searchController.clear();
                            });
                          },
                        )
                      : null,
                  borderRadius: 14,
                  fillColor: AppColors.surface,
                  borderColor: AppColors.border,
                ),
              ),

            // Content
            Expanded(
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_searchQuery.isNotEmpty &&
                        !widget.showConversationsOnly) ...[
                      Text(
                        'KẾT QUẢ TÌM KIẾM (${filteredDoctors.length})',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (filteredDoctors.isEmpty)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.border),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            'Không tìm thấy bác sĩ phù hợp.',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        )
                      else
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: filteredDoctors.length,
                          separatorBuilder: (context, index) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final doc = filteredDoctors[index];
                            final conn = connNotifier.getConnection(doc.id);
                            return _buildDoctorCard(
                              context,
                              ref,
                              doc,
                              conn.state,
                            );
                          },
                        ),
                    ] else ...[
                      if (!widget.showExploreOnly) ...[
                        if (!widget.showConversationsOnly) ...[
                          // Bác sĩ đã kết nối & Quyền riêng tư Card
                          GestureDetector(
                            onTap: () =>
                                _showConnectedDoctorsPrivacyScreen(context),
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 24),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 16,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.privacy_tip_outlined,
                                    color: AppColors.primary,
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'Bác sĩ đã kết nối & Quyền riêng tư',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 15,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          'Xem bác sĩ đã kết nối và điều chỉnh quyền chia sẻ dữ liệu.',
                                          style: TextStyle(
                                            color: AppColors.textSecondary
                                                .withValues(alpha: 0.8),
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Icon(
                                    Icons.chevron_right_rounded,
                                    color: AppColors.textSecondary,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],

                        // Section 1: Cuộc trò chuyện với bác sĩ (Chat history)
                        if (!widget.showConversationsOnly) ...[
                          Text(
                            'CUỘC TRÒ CHUYỆN VỚI BÁC SĨ',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.2,
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                        if (conversationDocs.isEmpty)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppColors.border),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              'Chưa có cuộc trò chuyện với bác sĩ.',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          )
                        else
                          ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: conversationDocs.length,
                            separatorBuilder: (context, index) =>
                                const SizedBox(height: 12),
                            itemBuilder: (context, index) {
                              final doc = conversationDocs[index];
                              final conn = connNotifier.getConnection(doc.id);
                              return _buildConversationItem(
                                context,
                                doc,
                                conn.state,
                              );
                            },
                          ),
                      ],

                      if (!widget.showConversationsOnly) ...[
                        const SizedBox(height: 28),

                        // Section 2: Khám phá bác sĩ - Bác sĩ nổi bật (Curated Featured slider)
                        Text(
                          'BÁC SĨ NỔI BẬT',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2,
                          ),
                        ),
                        const SizedBox(height: 12),
                        if (featuredDocsList.isEmpty)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppColors.border),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              'Không có đề xuất bác sĩ mới nào.',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          )
                        else
                          SizedBox(
                            height: 185,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: featuredDocsList.length,
                              separatorBuilder: (context, index) =>
                                  const SizedBox(width: 12),
                              itemBuilder: (context, index) {
                                final doc = featuredDocsList[index];
                                final conn = connNotifier.getConnection(doc.id);
                                return _buildFeaturedDoctorCard(
                                  context,
                                  doc,
                                  conn.state,
                                );
                              },
                            ),
                          ),

                        const SizedBox(height: 28),

                        // Section 3: Chuyên khoa
                        Text(
                          'CHUYÊN KHOA Y KHOA',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2,
                          ),
                        ),
                        const SizedBox(height: 12),
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: specialties.length,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 3,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                                childAspectRatio: 1.1,
                              ),
                          itemBuilder: (context, index) {
                            return _buildSpecialtyCard(
                              context,
                              specialties[index],
                            );
                          },
                        ),
                      ],
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );

    if (widget.isNested) {
      return mainContent;
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Bác sĩ của tôi'),
        centerTitle: true,
        automaticallyImplyLeading: false,
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          if (widget.onSwitchView != null)
            HealthDropdownMenu(
              currentView: HealthViewType.doctor,
              onSelected: widget.onSwitchView!,
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: mainContent,
    );
  }

  // ── Conversation List Item Widget (Messenger style) ──

  Widget _buildConversationItem(
    BuildContext context,
    doc_conn.DoctorModel doc,
    doc_conn.DoctorConnectionStatus connState,
  ) {
    final theme = Theme.of(context);
    final connStateData = ref.watch(doc_conn.doctorConnectionProvider);
    final messages = connStateData.messages[doc.id] ?? [];
    final lastMessage = messages.isNotEmpty ? messages.last : null;
    final unreadCount = messages
        .where((m) => !m.isMe && !m.isSystem && !m.isRead)
        .length;

    final lastMsgText = lastMessage != null
        ? (lastMessage.isSystem
              ? lastMessage.text
              : (lastMessage.isMe
                    ? 'Bạn: ${lastMessage.text}'
                    : lastMessage.text))
        : 'Bắt đầu cuộc trò chuyện...';

    final lastMsgTimeStr = lastMessage != null
        ? '${lastMessage.time.hour.toString().padLeft(2, '0')}:${lastMessage.time.minute.toString().padLeft(2, '0')}'
        : '';

    return InkWell(
      onTap: () {
        context.push(
          '/chat',
          extra: {'doctorId': doc.id, 'title': doc.name, 'isGroup': false},
        );
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            // Doctor Avatar
            CircleAvatar(
              radius: 26,
              backgroundColor: AppColors.accent,
              child: Text(
                doc.avatar,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                  fontSize: 18,
                ),
              ),
            ),
            const SizedBox(width: 12),

            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          doc.name,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.verified_rounded,
                        color: AppColors.primary,
                        size: 16,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    lastMsgText,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: unreadCount > 0
                          ? AppColors.textPrimary
                          : AppColors.textSecondary,
                      fontWeight: unreadCount > 0
                          ? FontWeight.w600
                          : FontWeight.normal,
                      fontSize: 13,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),

            // Time & Unread Badge
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (lastMsgTimeStr.isNotEmpty)
                  Text(
                    lastMsgTimeStr,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                if (unreadCount > 0) ...[
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 18,
                      minHeight: 18,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '$unreadCount',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ── Curated Featured Doctor Card ──────────────────────

  Widget _buildFeaturedDoctorCard(
    BuildContext context,
    doc_conn.DoctorModel doc,
    doc_conn.DoctorConnectionStatus connState,
  ) {
    return InkWell(
      onTap: () {
        context.push(
          '/doctor-profile',
          extra: {'id': doc.id, 'name': doc.name, 'specialty': doc.specialty},
        );
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 160,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: AppColors.accent,
                child: Text(
                  doc.avatar,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                    fontSize: 16,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                doc.name,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  color: AppColors.textPrimary,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                doc.specialty,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 11,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: () {
                  context.push(
                    '/doctor-profile',
                    extra: {
                      'id': doc.id,
                      'name': doc.name,
                      'specialty': doc.specialty,
                    },
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary.withAlpha(20),
                  foregroundColor: AppColors.primary,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  minimumSize: const Size(80, 28),
                ),
                child: Text(
                  connState == doc_conn.DoctorConnectionStatus.requested
                      ? 'Đang chờ'
                      : 'Kết nối',
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Specialty Category Card ───────────────────────────

  Widget _buildSpecialtyCard(BuildContext context, Map<String, dynamic> spec) {
    return InkWell(
      onTap: () {
        context.push(
          '/specialty-doctors',
          extra: {'specialtyName': spec['name']},
        );
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: SingleChildScrollView(
          physics: const NeverScrollableScrollPhysics(),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: spec['color'] as Color,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  spec['icon'] as IconData,
                  color: AppColors.primary,
                  size: 22,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                spec['name'] as String,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDoctorCard(
    BuildContext context,
    WidgetRef ref,
    doc_conn.DoctorModel doc,
    doc_conn.DoctorConnectionStatus connState,
  ) {
    final theme = Theme.of(context);
    final connStateData = ref.watch(doc_conn.doctorConnectionProvider);
    final messages = connStateData.messages[doc.id] ?? [];
    final lastMessage = messages.isNotEmpty ? messages.last : null;
    final unreadCount = messages
        .where((m) => !m.isMe && !m.isSystem && !m.isRead)
        .length;

    final lastMsgText = lastMessage != null
        ? (lastMessage.isSystem
              ? lastMessage.text
              : (lastMessage.isMe
                    ? 'Bạn: ${lastMessage.text}'
                    : lastMessage.text))
        : null;

    final lastMsgTimeStr = lastMessage != null
        ? '${lastMessage.time.hour.toString().padLeft(2, '0')}:${lastMessage.time.minute.toString().padLeft(2, '0')}'
        : '';

    return InkWell(
      onTap: () {
        context.push(
          '/doctor-profile',
          extra: {'id': doc.id, 'name': doc.name, 'specialty': doc.specialty},
        );
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Avatar (Calm colors, no decorative borders)
            CircleAvatar(
              radius: 24,
              backgroundColor: AppColors.accent,
              child: Text(
                doc.avatar,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                  fontSize: 18,
                ),
              ),
            ),
            const SizedBox(width: 16),

            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    doc.name,
                                    style: theme.textTheme.titleMedium
                                        ?.copyWith(
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.textPrimary,
                                        ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                const Icon(
                                  Icons.verified_rounded,
                                  color: AppColors.primary,
                                  size: 16,
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              doc.specialty,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: AppColors.textSecondary,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (lastMessage != null) ...[
                        const SizedBox(width: 8),
                        Text(
                          lastMsgTimeStr,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppColors.textSecondary,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (doc.hospital.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      doc.hospital,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],

                  // Last message and Unread badge
                  if (lastMsgText != null) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            lastMsgText,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: unreadCount > 0
                                  ? AppColors.textPrimary
                                  : AppColors.textSecondary,
                              fontWeight: unreadCount > 0
                                  ? FontWeight.w600
                                  : FontWeight.normal,
                              fontSize: 13,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (unreadCount > 0) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            constraints: const BoxConstraints(
                              minWidth: 16,
                              minHeight: 16,
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              '$unreadCount',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                  const SizedBox(height: 12),

                  // Contextual action button depending on connection state
                  _buildActionBar(context, ref, doc, connState),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionBar(
    BuildContext context,
    WidgetRef ref,
    doc_conn.DoctorModel doc,
    doc_conn.DoctorConnectionStatus connState,
  ) {
    final connNotifier = ref.read(doc_conn.doctorConnectionProvider.notifier);

    switch (connState) {
      case doc_conn.DoctorConnectionStatus.active:
        return Row(
          children: [
            ElevatedButton.icon(
              onPressed: () {
                context.push(
                  '/chat',
                  extra: {
                    'doctorId': doc.id,
                    'title': doc.name,
                    'isGroup': false,
                  },
                );
              },
              icon: const Icon(Icons.chat_rounded, size: 16),
              label: const Text('Nhắn tin'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.onPrimary,
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
              ),
            ),
            const SizedBox(width: 8),
            OutlinedButton(
              onPressed: () {
                _showPermissionsBottomSheet(context, ref, doc.id);
              },
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.border),
                foregroundColor: AppColors.textPrimary,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
              ),
              child: const Text('Quyền'),
            ),
          ],
        );

      case doc_conn.DoctorConnectionStatus.requested:
        return Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.warning.withAlpha(20),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'Đang chờ...',
                style: TextStyle(
                  color: AppColors.warning,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 8),
            TextButton(
              onPressed: () => connNotifier.cancelRequest(doc.id),
              child: const Text(
                'Hủy yêu cầu',
                style: TextStyle(color: AppColors.error, fontSize: 13),
              ),
            ),
          ],
        );

      case doc_conn.DoctorConnectionStatus.rejected:
      case doc_conn.DoctorConnectionStatus.revoked:
      case doc_conn.DoctorConnectionStatus.none:
      case doc_conn.DoctorConnectionStatus.blocked:
        return OutlinedButton.icon(
          onPressed: connState == doc_conn.DoctorConnectionStatus.blocked
              ? null
              : () {
                  context.push(
                    '/doctor-profile',
                    extra: {
                      'id': doc.id,
                      'name': doc.name,
                      'specialty': doc.specialty,
                    },
                  );
                },
          icon: const Icon(Icons.person_add_rounded, size: 16),
          label: Text(
            connState == doc_conn.DoctorConnectionStatus.blocked
                ? 'Đã chặn'
                : 'Xem & Kết nối',
          ),
          style: OutlinedButton.styleFrom(
            side: BorderSide(
              color: connState == doc_conn.DoctorConnectionStatus.blocked
                  ? AppColors.border
                  : AppColors.primary,
            ),
            foregroundColor:
                connState == doc_conn.DoctorConnectionStatus.blocked
                ? AppColors.textSecondary
                : AppColors.primary,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          ),
        );
    }
  }

  // Opens the permissions editor bottom sheet for active doctors
  void _showPermissionsBottomSheet(
    BuildContext context,
    WidgetRef ref,
    String doctorId,
  ) {
    final connNotifier = ref.read(doc_conn.doctorConnectionProvider.notifier);
    final conn = connNotifier.getConnection(doctorId);
    final doc = connNotifier.getDoctor(doctorId);

    bool shareProfile = conn.permissions.shareProfile;
    bool shareMedications = conn.permissions.shareMedications;
    bool shareAdherence = conn.permissions.shareAdherence;
    bool shareMetrics = conn.permissions.shareMetrics;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(
                  24.0,
                ).copyWith(bottom: MediaQuery.of(context).padding.bottom + 16),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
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
                        'Quản lý quyền chia sẻ dữ liệu',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Bác sĩ ${doc.name} chỉ được phép xem các danh mục thông tin mà bạn chọn chia sẻ bên dưới.',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 20),

                      _buildPermissionSwitchTile(
                        title: 'Hồ sơ sức khỏe cơ bản',
                        subtitle: 'Họ tên, tuổi, số điện thoại, email của bạn.',
                        value: shareProfile,
                        onChanged: (val) {
                          setModalState(() => shareProfile = val);
                        },
                      ),
                      const Divider(height: 1),
                      _buildPermissionSwitchTile(
                        title: 'Thuốc đang sử dụng',
                        subtitle:
                            'Danh sách và thông tin chi tiết các loại thuốc trong tủ thuốc của bạn.',
                        value: shareMedications,
                        onChanged: (val) {
                          setModalState(() => shareMedications = val);
                        },
                      ),
                      const Divider(height: 1),
                      _buildPermissionSwitchTile(
                        title: 'Lịch sử uống thuốc',
                        subtitle:
                            'Lịch nhắc thuốc và mức độ tuân thủ uống thuốc hằng ngày.',
                        value: shareAdherence,
                        onChanged: (val) {
                          setModalState(() => shareAdherence = val);
                        },
                      ),
                      const Divider(height: 1),
                      _buildPermissionSwitchTile(
                        title: 'Chỉ số sức khỏe',
                        subtitle:
                            'Các chỉ số chiều cao, cân nặng, BMI hiện tại.',
                        value: shareMetrics,
                        onChanged: (val) {
                          setModalState(() => shareMetrics = val);
                        },
                      ),

                      const SizedBox(height: 24),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () {
                                Navigator.pop(context);
                                _confirmRevokeConnection(
                                  context,
                                  ref,
                                  doctorId,
                                );
                              },
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: AppColors.error),
                                foregroundColor: AppColors.error,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                              ),
                              child: const Text('Ngắt kết nối'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () {
                                connNotifier.updatePermissions(
                                  doctorId,
                                  doc_conn.ConnectionPermissions(
                                    shareProfile: shareProfile,
                                    shareMedications: shareMedications,
                                    shareAdherence: shareAdherence,
                                    shareMetrics: shareMetrics,
                                  ),
                                );
                                Navigator.pop(context);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Đã cập nhật quyền thành công',
                                    ),
                                  ),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: AppColors.onPrimary,
                                elevation: 0,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                              ),
                              child: const Text('Lưu thay đổi'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildPermissionSwitchTile({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: AppColors.primary,
          ),
        ],
      ),
    );
  }

  void _confirmRevokeConnection(
    BuildContext context,
    WidgetRef ref,
    String doctorId,
  ) {
    final connNotifier = ref.read(doc_conn.doctorConnectionProvider.notifier);
    final doc = connNotifier.getDoctor(doctorId);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          title: const Text('Ngắt kết nối với bác sĩ?'),
          content: Text(
            'Hành động này sẽ ngắt kết nối hoàn toàn với bác sĩ ${doc.name}. Bác sĩ sẽ không thể xem bất kỳ dữ liệu nào của bạn và cuộc trò chuyện sẽ bị đóng.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Hủy',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
            TextButton(
              onPressed: () {
                connNotifier.revokeConnection(doctorId);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Đã ngắt kết nối với bác sĩ ${doc.name}'),
                  ),
                );
              },
              child: const Text(
                'Ngắt kết nối',
                style: TextStyle(
                  color: AppColors.error,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // ── Connected Doctors & Sharing Privacy Screen ───────

  void _showConnectedDoctorsPrivacyScreen(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final connState = ref.watch(doc_conn.doctorConnectionProvider);
            final connNotifier = ref.read(
              doc_conn.doctorConnectionProvider.notifier,
            );

            // Show active and pending connections
            final activeConnList = connState.connections
                .where(
                  (c) =>
                      c.state == doc_conn.DoctorConnectionStatus.active ||
                      c.state == doc_conn.DoctorConnectionStatus.requested,
                )
                .toList();

            return SafeArea(
              child: Container(
                padding: const EdgeInsets.all(
                  24,
                ).copyWith(bottom: MediaQuery.of(context).padding.bottom + 16),
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.85,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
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
                    const Text(
                      'Bác sĩ đã kết nối & Quyền riêng tư',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Xem danh sách bác sĩ đã kết nối và điều chỉnh quyền truy cập thông tin sức khỏe của bạn.',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 24),

                    if (activeConnList.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 40.0),
                        child: Center(
                          child: Column(
                            children: [
                              const Icon(
                                Icons.privacy_tip_outlined,
                                size: 44,
                                color: AppColors.textSecondary,
                              ),
                              const SizedBox(height: 16),
                              const Text(
                                'Chưa có kết nối bác sĩ nào',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'Bạn có thể gửi yêu cầu kết nối từ hồ sơ bác sĩ.',
                                style: TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 12,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 24),
                              ElevatedButton(
                                onPressed: () => Navigator.pop(context),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                ),
                                child: const Text('Đóng'),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      Flexible(
                        child: ListView.separated(
                          shrinkWrap: true,
                          itemCount: activeConnList.length,
                          separatorBuilder: (context, index) =>
                              const Divider(height: 28),
                          itemBuilder: (context, index) {
                            final conn = activeConnList[index];
                            final doc = connNotifier.getDoctor(conn.doctorId);
                            final isPending =
                                conn.state ==
                                doc_conn.DoctorConnectionStatus.requested;

                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 20,
                                      backgroundColor: AppColors.accent,
                                      child: Text(
                                        doc.avatar,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            doc.name,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: AppColors.textPrimary,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          Text(
                                            doc.specialty,
                                            style: const TextStyle(
                                              color: AppColors.textSecondary,
                                              fontSize: 12,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (isPending)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.warning.withAlpha(
                                            20,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            4,
                                          ),
                                        ),
                                        child: const Text(
                                          'Chờ duyệt',
                                          style: TextStyle(
                                            color: AppColors.warning,
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      )
                                    else
                                      const Icon(
                                        Icons.verified_user_outlined,
                                        color: AppColors.success,
                                        size: 18,
                                      ),
                                  ],
                                ),

                                const SizedBox(height: 12),

                                if (isPending)
                                  OutlinedButton(
                                    onPressed: () {
                                      connNotifier.cancelRequest(doc.id);
                                      setModalState(() {});
                                    },
                                    style: OutlinedButton.styleFrom(
                                      side: const BorderSide(
                                        color: AppColors.error,
                                      ),
                                      foregroundColor: AppColors.error,
                                      visualDensity: VisualDensity.compact,
                                    ),
                                    child: const Text('Hủy yêu cầu'),
                                  )
                                else ...[
                                  const Text(
                                    'Quyền truy cập:',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: [
                                      _buildPermissionChip(
                                        doc.id,
                                        'Hồ sơ sức khỏe cơ bản',
                                        conn.permissions.shareProfile,
                                        (val) {
                                          connNotifier.updatePermissions(
                                            doc.id,
                                            conn.permissions.copyWith(
                                              shareProfile: val,
                                            ),
                                          );
                                          setModalState(() {});
                                        },
                                      ),
                                      _buildPermissionChip(
                                        doc.id,
                                        'Thuốc đang sử dụng',
                                        conn.permissions.shareMedications,
                                        (val) {
                                          connNotifier.updatePermissions(
                                            doc.id,
                                            conn.permissions.copyWith(
                                              shareMedications: val,
                                            ),
                                          );
                                          setModalState(() {});
                                        },
                                      ),
                                      _buildPermissionChip(
                                        doc.id,
                                        'Lịch sử uống thuốc',
                                        conn.permissions.shareAdherence,
                                        (val) {
                                          connNotifier.updatePermissions(
                                            doc.id,
                                            conn.permissions.copyWith(
                                              shareAdherence: val,
                                            ),
                                          );
                                          setModalState(() {});
                                        },
                                      ),
                                      _buildPermissionChip(
                                        doc.id,
                                        'Chỉ số sức khỏe',
                                        conn.permissions.shareMetrics,
                                        (val) {
                                          connNotifier.updatePermissions(
                                            doc.id,
                                            conn.permissions.copyWith(
                                              shareMetrics: val,
                                            ),
                                          );
                                          setModalState(() {});
                                        },
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  TextButton.icon(
                                    onPressed: () {
                                      _confirmRevokeInSettings(
                                        context,
                                        doc.id,
                                        doc.name,
                                        () {
                                          setModalState(() {});
                                        },
                                      );
                                    },
                                    icon: const Icon(
                                      Icons.link_off_rounded,
                                      size: 16,
                                      color: AppColors.error,
                                    ),
                                    label: const Text(
                                      'Ngắt kết nối hoàn toàn',
                                      style: TextStyle(
                                        color: AppColors.error,
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    style: TextButton.styleFrom(
                                      padding: EdgeInsets.zero,
                                      minimumSize: Size.zero,
                                    ),
                                  ),
                                ],
                              ],
                            );
                          },
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildPermissionChip(
    String docId,
    String label,
    bool isActive,
    ValueChanged<bool> onChanged,
  ) {
    return FilterChip(
      label: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          color: isActive ? Colors.white : AppColors.textPrimary,
          fontWeight: FontWeight.bold,
        ),
      ),
      selected: isActive,
      onSelected: onChanged,
      selectedColor: AppColors.primary,
      backgroundColor: AppColors.background,
      checkmarkColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(6),
        side: BorderSide(
          color: isActive ? Colors.transparent : AppColors.border,
        ),
      ),
      visualDensity: VisualDensity.compact,
    );
  }

  void _confirmRevokeInSettings(
    BuildContext context,
    String doctorId,
    String doctorName,
    VoidCallback onRevokedCallback,
  ) {
    final connNotifier = ref.read(doc_conn.doctorConnectionProvider.notifier);
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          title: const Text('Ngắt kết nối với bác sĩ?'),
          content: Text(
            'Hành động này sẽ hủy kết nối hoàn toàn với bác sĩ $doctorName. Bác sĩ sẽ không thể truy cập dữ liệu và kênh chat sẽ đóng.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Hủy',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
            TextButton(
              onPressed: () {
                connNotifier.revokeConnection(doctorId);
                Navigator.pop(context);
                onRevokedCallback();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Đã ngắt kết nối với bác sĩ $doctorName'),
                  ),
                );
              },
              child: const Text(
                'Ngắt kết nối',
                style: TextStyle(
                  color: AppColors.error,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
