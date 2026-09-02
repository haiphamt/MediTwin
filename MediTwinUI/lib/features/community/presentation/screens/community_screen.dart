import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../health_profile/presentation/screens/doctor_center_view.dart';
import '../providers/community_provider.dart';
import '../../domain/models/community_post_model.dart';
import '../../../../l10n/app_localizations.dart';

class CommunityScreen extends ConsumerStatefulWidget {
  const CommunityScreen({super.key});

  @override
  ConsumerState<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends ConsumerState<CommunityScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  late TabController _tabController;
  String _searchQuery = '';
  String _selectedFilter = 'all';
  int _currentSection = 0; // 0 = Tin nhắn, 1 = Bài viết
  bool _showDoctorExplore = false; // toggles doctor explore overlay in messages

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this, initialIndex: 0);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    // Section label for dropdown
    final sectionLabels = [
      l10n?.communityMessagesTab ?? 'Tin nhắn',
      l10n?.communityPostsTab ?? 'Bài viết',
    ];
    final sectionIcons = [
      Icons.chat_bubble_outline_rounded,
      Icons.article_outlined,
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n?.navCommunity ?? 'Cộng đồng',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        scrolledUnderElevation: 0,
        elevation: 0,
        actions: [
          // Section dropdown
          PopupMenuButton<int>(
            icon: Icon(
              sectionIcons[_currentSection],
              color: theme.colorScheme.primary,
            ),
            tooltip: sectionLabels[_currentSection],
            onSelected: (index) {
              setState(() {
                _currentSection = index;
                _showDoctorExplore = false;
                _searchQuery = '';
                _searchController.clear();
              });
            },
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            elevation: 8,
            itemBuilder: (context) =>
                List.generate(sectionLabels.length, (index) {
                  final isSelected = _currentSection == index;
                  return PopupMenuItem<int>(
                    value: index,
                    child: Row(
                      children: [
                        Icon(
                          sectionIcons[index],
                          size: 20,
                          color: isSelected
                              ? theme.colorScheme.primary
                              : theme.colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            sectionLabels[index],
                            style: TextStyle(
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.w500,
                              color: isSelected
                                  ? theme.colorScheme.primary
                                  : theme.colorScheme.onSurface,
                            ),
                          ),
                        ),
                        if (isSelected)
                          Icon(
                            Icons.check_rounded,
                            size: 18,
                            color: theme.colorScheme.primary,
                          ),
                      ],
                    ),
                  );
                }),
          ),
        ],
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        child: _currentSection == 0
            ? _buildMessagesSection(context)
            : KeyedSubtree(
                key: const ValueKey('posts'),
                child: _buildPostListTab(context),
              ),
      ),
      // FAB for creating group (messages) or post (bài viết)
      floatingActionButton: _currentSection == 0
          ? FloatingActionButton.small(
              heroTag: 'create_group',
              onPressed: () => _showCreateGroupDialog(context),
              backgroundColor: theme.colorScheme.primary,
              foregroundColor: Colors.white,
              tooltip: l10n?.communityCreateGroup ?? 'Tạo nhóm mới',
              child: const Icon(Icons.group_add_rounded),
            )
          : null,
    );
  }

  /// Messages section: search bar + doctor explore toggle + conversations list
  Widget _buildMessagesSection(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    return Column(
      key: const ValueKey('messages_section'),
      children: [
        // ── Inline search bar (Zalo-style) ──
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
          child: Container(
            height: 44,
            decoration: BoxDecoration(
              color: theme.colorScheme.onSurface.withAlpha(10),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.border.withAlpha(80)),
            ),
            child: Row(
              children: [
                const SizedBox(width: 12),
                const Icon(
                  Icons.search_rounded,
                  size: 20,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    onChanged: (val) {
                      setState(() {
                        _searchQuery = val.trim().toLowerCase();
                      });
                    },
                    style: theme.textTheme.bodyMedium,
                    decoration: InputDecoration(
                      hintText:
                          l10n?.communitySearchPlaceholder ??
                          'Tìm bác sĩ hoặc tin nhắn...',
                      hintStyle: TextStyle(
                        color: AppColors.textSecondary.withAlpha(160),
                        fontSize: 14,
                      ),
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),
                if (_searchQuery.isNotEmpty)
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _searchQuery = '';
                        _searchController.clear();
                      });
                    },
                    child: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 10),
                      child: Icon(
                        Icons.close_rounded,
                        size: 18,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  )
                else
                  const SizedBox(width: 12),
              ],
            ),
          ),
        ),
        // ── Doctor explore toggle banner ──
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: GestureDetector(
            onTap: () {
              setState(() {
                _showDoctorExplore = !_showDoctorExplore;
              });
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: _showDoctorExplore
                    ? theme.colorScheme.primary.withAlpha(15)
                    : theme.colorScheme.onSurface.withAlpha(8),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: _showDoctorExplore
                      ? theme.colorScheme.primary.withAlpha(60)
                      : AppColors.border.withAlpha(100),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    _showDoctorExplore
                        ? Icons.chat_rounded
                        : Icons.person_search_rounded,
                    size: 20,
                    color: _showDoctorExplore
                        ? theme.colorScheme.primary
                        : AppColors.textSecondary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _showDoctorExplore
                          ? (l10n?.back ?? 'Quay lại danh sách tin nhắn')
                          : (l10n?.communityExploreDoctors ??
                                'Tìm bác sĩ để kết nối & tư vấn'),
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: _showDoctorExplore
                            ? theme.colorScheme.primary
                            : AppColors.textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Icon(
                    _showDoctorExplore
                        ? Icons.arrow_back_rounded
                        : Icons.arrow_forward_ios_rounded,
                    size: 16,
                    color: _showDoctorExplore
                        ? theme.colorScheme.primary
                        : AppColors.textSecondary,
                  ),
                ],
              ),
            ),
          ),
        ),
        // ── Content ──
        Expanded(
          child: _showDoctorExplore
              ? const DoctorCenterView(
                  key: ValueKey('doctor_explore'),
                  isNested: true,
                  showExploreOnly: true,
                )
              : const DoctorCenterView(
                  key: ValueKey('conversations'),
                  isNested: true,
                  showConversationsOnly: true,
                ),
        ),
      ],
    );
  }

  /// Create group dialog – modern redesign
  void _showCreateGroupDialog(BuildContext context) {
    final groupNameController = TextEditingController();
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final isEn = Localizations.localeOf(context).languageCode == 'en';
    // Track selected members with StatefulBuilder
    final Set<String> selectedMembers = {'BS. Nguyễn Văn An', 'Tiền Lê'};

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Container(
              decoration: const BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // ── Drag handle ────────────────────────────────────────
                  const SizedBox(height: 12),
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.border,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),

                  // ── Gradient header ─────────────────────────────────────
                  Container(
                    margin: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF5B8DEF), Color(0xFF7BA7F7)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            color: Colors.white.withAlpha(51),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Icon(
                            Icons.group_add_rounded,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n?.communityCreateGroupTitle ??
                                    'Tạo nhóm trò chuyện',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                isEn
                                    ? 'Connect doctors & family in one group'
                                    : 'Kết nối bác sĩ & gia đình trong một nhóm',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: Colors.white.withAlpha(204),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // ── Scrollable form body ────────────────────────────────
                  Flexible(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.only(
                        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
                        left: 20,
                        right: 20,
                        top: 20,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Group name field
                          Text(
                            l10n?.communityGroupName ?? 'Tên nhóm',
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: groupNameController,
                            textCapitalization: TextCapitalization.sentences,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: AppColors.textPrimary,
                            ),
                            decoration: InputDecoration(
                              hintText: isEn
                                  ? 'e.g. Family Health Care'
                                  : 'VD: Tư vấn sức khỏe gia đình',
                              hintStyle: TextStyle(
                                color: AppColors.textSecondary.withAlpha(153),
                              ),
                              filled: true,
                              fillColor: AppColors.background,
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: const BorderSide(
                                  color: AppColors.border,
                                  width: 1.5,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: const BorderSide(
                                  color: AppColors.primary,
                                  width: 2,
                                ),
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 14,
                              ),
                            ),
                          ),

                          const SizedBox(height: 22),

                          // Members section
                          Row(
                            children: [
                              Text(
                                l10n?.members ?? 'Thành viên',
                                style: theme.textTheme.labelLarge?.copyWith(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withAlpha(20),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  isEn
                                      ? '${selectedMembers.length} selected'
                                      : '${selectedMembers.length} đã chọn',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _buildMemberChip(
                                'BS. Nguyễn Văn An',
                                Icons.verified_rounded,
                                selectedMembers.contains('BS. Nguyễn Văn An'),
                                onTap: (val) => setSheetState(() {
                                  if (val) {
                                    selectedMembers.add('BS. Nguyễn Văn An');
                                  } else {
                                    selectedMembers.remove('BS. Nguyễn Văn An');
                                  }
                                }),
                              ),
                              _buildMemberChip(
                                'BS. Trần Thị Mai',
                                Icons.verified_rounded,
                                selectedMembers.contains('BS. Trần Thị Mai'),
                                onTap: (val) => setSheetState(() {
                                  if (val) {
                                    selectedMembers.add('BS. Trần Thị Mai');
                                  } else {
                                    selectedMembers.remove('BS. Trần Thị Mai');
                                  }
                                }),
                              ),
                              _buildMemberChip(
                                'Tiền Lê',
                                Icons.person_rounded,
                                selectedMembers.contains('Tiền Lê'),
                                onTap: (val) => setSheetState(() {
                                  if (val) {
                                    selectedMembers.add('Tiền Lê');
                                  } else {
                                    selectedMembers.remove('Tiền Lê');
                                  }
                                }),
                              ),
                            ],
                          ),

                          const SizedBox(height: 28),

                          // Create button
                          SizedBox(
                            width: double.infinity,
                            height: 52,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFF5B8DEF),
                                    Color(0xFF7BA7F7),
                                  ],
                                  begin: Alignment.centerLeft,
                                  end: Alignment.centerRight,
                                ),
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.primary.withAlpha(80),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: ElevatedButton.icon(
                                onPressed: () {
                                  final name = groupNameController.text.trim();
                                  if (name.isEmpty) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          isEn
                                              ? 'Please enter group name'
                                              : 'Vui lòng nhập tên nhóm',
                                        ),
                                        behavior: SnackBarBehavior.floating,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                      ),
                                    );
                                    return;
                                  }
                                  Navigator.pop(context);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        isEn
                                            ? '✓ Group "$name" created successfully!'
                                            : '✓ Đã tạo nhóm "$name" thành công!',
                                        style: const TextStyle(
                                          color: Colors.white,
                                        ),
                                      ),
                                      backgroundColor: AppColors.success,
                                      behavior: SnackBarBehavior.floating,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                  );
                                },
                                icon: const Icon(
                                  Icons.group_add_rounded,
                                  size: 20,
                                ),
                                label: Text(
                                  l10n?.communityCreateGroup ?? 'Tạo nhóm',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.transparent,
                                  foregroundColor: Colors.white,
                                  shadowColor: Colors.transparent,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 8),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildMemberChip(
    String name,
    IconData icon,
    bool isSelected, {
    required void Function(bool) onTap,
  }) {
    return GestureDetector(
      onTap: () => onTap(!isSelected),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.transparent,
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
            width: 1.5,
          ),
          borderRadius: BorderRadius.circular(30),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isSelected ? Icons.check_circle_rounded : icon,
              size: 15,
              color: isSelected ? Colors.white : AppColors.textSecondary,
            ),
            const SizedBox(width: 6),
            Text(
              name,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: isSelected ? Colors.white : AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showCreatePostDialog(BuildContext context, String defaultTag) {
    final titleController = TextEditingController();
    final contentController = TextEditingController();
    final l10n = AppLocalizations.of(context);
    final isEn = Localizations.localeOf(context).languageCode == 'en';
    final qaTag = l10n?.communityDiscussionTab ?? 'Hỏi đáp';
    final shareTag = l10n?.communityExperienceTab ?? 'Chia sẻ';
    String selectedTag = defaultTag == 'Hình ảnh'
        ? shareTag
        : (defaultTag == 'Chia sẻ' ? shareTag : qaTag);

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: Theme.of(context).colorScheme.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: Text(
                l10n?.communityCreatePostTitle ?? 'Tạo bài viết mới',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: titleController,
                      decoration: InputDecoration(
                        labelText: l10n?.communityPostTitleLabel ?? 'Tiêu đề *',
                        hintText: isEn
                            ? 'Enter question or share title'
                            : 'Nhập tiêu đề câu hỏi/chia sẻ',
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: contentController,
                      decoration: InputDecoration(
                        labelText:
                            l10n?.communityPostContentLabel ?? 'Nội dung *',
                        hintText: isEn
                            ? 'What would you like to write...'
                            : 'Bạn muốn viết gì...',
                      ),
                      maxLines: 4,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      l10n?.communitySelectCategory ?? 'Phân loại:',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        ChoiceChip(
                          label: Text(qaTag),
                          selected: selectedTag == qaTag,
                          selectedColor: AppColors.primary.withAlpha(50),
                          onSelected: (selected) {
                            if (selected) {
                              setDialogState(() => selectedTag = qaTag);
                            }
                          },
                        ),
                        ChoiceChip(
                          label: Text(shareTag),
                          selected: selectedTag == shareTag,
                          selectedColor: AppColors.primary.withAlpha(50),
                          onSelected: (selected) {
                            if (selected) {
                              setDialogState(() => selectedTag = shareTag);
                            }
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    l10n?.cancel ?? 'Hủy',
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                ),
                TextButton(
                  onPressed: () {
                    final title = titleController.text.trim();
                    final content = contentController.text.trim();
                    if (title.isNotEmpty && content.isNotEmpty) {
                      final lowercaseTitle = title.toLowerCase();
                      final lowercaseContent = content.toLowerCase();
                      final sensitiveWords = [
                        'uống thuốc',
                        'bệnh án',
                        'đơn thuốc',
                        'xét nghiệm',
                        'huyết áp',
                        'tiểu đường',
                        'hen phế quản',
                        'sức khỏe cá nhân',
                        'chỉ số',
                      ];

                      bool containsSensitive = false;
                      for (var word in sensitiveWords) {
                        if (lowercaseTitle.contains(word) ||
                            lowercaseContent.contains(word)) {
                          containsSensitive = true;
                          break;
                        }
                      }

                      void doPublish() {
                        final newPost = CommunityPost(
                          id: 'p_${DateTime.now().millisecondsSinceEpoch}',
                          authorName: 'Tiền Lê',
                          authorRole: isEn ? 'Member' : 'Thành viên',
                          time: isEn ? 'Just now' : 'Vừa xong',
                          tag: selectedTag,
                          title: title,
                          content: content,
                          likes: 0,
                          comments: [],
                        );

                        ref
                            .read(communityPostsProvider.notifier)
                            .addPost(newPost);
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              isEn
                                  ? 'Post published successfully!'
                                  : 'Đăng bài viết thành công!',
                              style: const TextStyle(color: Colors.white),
                            ),
                            backgroundColor: Colors.green,
                          ),
                        );
                      }

                      if (containsSensitive) {
                        showDialog(
                          context: context,
                          builder: (context) {
                            return AlertDialog(
                              backgroundColor: Theme.of(
                                context,
                              ).colorScheme.surface,
                              title: Text(
                                isEn
                                    ? 'Privacy Warning'
                                    : 'Cảnh báo bảo mật thông tin',
                              ),
                              content: Text(
                                isEn
                                    ? 'Your post may contain sensitive personal health information. Are you sure you want to share this publicly?'
                                    : 'Bài viết của bạn có thể chứa thông tin sức khỏe cá nhân nhạy cảm. Bạn có chắc chắn muốn chia sẻ công khai nội dung này trên Cộng đồng không?',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: Text(l10n?.cancel ?? 'Hủy'),
                                ),
                                TextButton(
                                  onPressed: () {
                                    Navigator.pop(context);
                                    doPublish();
                                  },
                                  child: Text(
                                    isEn ? 'Publish Anyway' : 'Vẫn đăng',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.orange,
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        );
                      } else {
                        doPublish();
                      }
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            isEn
                                ? 'Please enter title and content'
                                : 'Vui lòng nhập đầy đủ tiêu đề và nội dung',
                          ),
                        ),
                      );
                    }
                  },
                  child: Text(
                    l10n?.communityCreatePost ?? 'Đăng',
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showPostOptions(BuildContext context, CommunityPost post) {
    final l10n = AppLocalizations.of(context);
    final isEn = Localizations.localeOf(context).languageCode == 'en';
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.copy_rounded),
                title: Text(
                  l10n?.communityCopyPostLink ?? 'Sao chép liên kết bài viết',
                ),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        l10n?.communityPostLinkCopied ??
                            'Đã sao chép liên kết vào bộ nhớ tạm',
                      ),
                    ),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.hide_source_rounded),
                title: Text(isEn ? 'Hide this post' : 'Ẩn bài viết này'),
                onTap: () {
                  Navigator.pop(context);
                  ref.read(communityPostsProvider.notifier).deletePost(post.id);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(isEn ? 'Post hidden' : 'Đã ẩn bài viết'),
                    ),
                  );
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.report_gmailerrorred_rounded,
                  color: Colors.red,
                ),
                title: Text(
                  l10n?.communityReportPost ?? 'Báo cáo vi phạm',
                  style: const TextStyle(color: Colors.red),
                ),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        l10n?.communityReportThanks ??
                            'Cảm ơn bạn đã báo cáo. Chúng tôi sẽ xem xét bài viết này.',
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPostListTab(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final postsAsync = ref.watch(communityPostsProvider);

    return RefreshIndicator(
      onRefresh: () => ref.read(communityPostsProvider.notifier).loadPosts(),
      child: Column(
        children: [
          // ── Inline search bar (Zalo-style) for posts ──
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
            child: Container(
              height: 44,
              decoration: BoxDecoration(
                color: theme.colorScheme.onSurface.withAlpha(10),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: AppColors.border.withAlpha(80)),
              ),
              child: Row(
                children: [
                  const SizedBox(width: 12),
                  const Icon(
                    Icons.search_rounded,
                    size: 20,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      onChanged: (val) {
                        setState(() {
                          _searchQuery = val.trim().toLowerCase();
                        });
                      },
                      style: theme.textTheme.bodyMedium,
                      decoration: InputDecoration(
                        hintText:
                            l10n?.communitySearchPosts ??
                            'Tìm kiếm bài viết...',
                        hintStyle: TextStyle(
                          color: AppColors.textSecondary.withAlpha(160),
                          fontSize: 14,
                        ),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ),
                  if (_searchQuery.isNotEmpty)
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          _searchQuery = '';
                          _searchController.clear();
                        });
                      },
                      child: const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 10),
                        child: Icon(
                          Icons.close_rounded,
                          size: 18,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    )
                  else
                    const SizedBox(width: 12),
                ],
              ),
            ),
          ),
          _buildFilterBar(),
          Expanded(
            child: postsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => Center(
                child: Text(l10n?.errorGeneric ?? 'Lỗi tải bài viết cộng đồng'),
              ),
              data: (posts) {
                // 1. Filter by search query
                var filtered = posts;
                if (_searchQuery.isNotEmpty) {
                  filtered = filtered.where((p) {
                    return p.title.toLowerCase().contains(_searchQuery) ||
                        p.content.toLowerCase().contains(_searchQuery);
                  }).toList();
                }

                // 2. Filter by category chip
                if (_selectedFilter == 'qa') {
                  filtered = filtered
                      .where(
                        (p) =>
                            p.tag == 'Hỏi đáp' ||
                            p.tag == 'Q&A' ||
                            p.tag ==
                                (l10n?.communityDiscussionTab ?? 'Hỏi đáp'),
                      )
                      .toList();
                } else if (_selectedFilter == 'share') {
                  filtered = filtered
                      .where(
                        (p) =>
                            p.tag == 'Chia sẻ' ||
                            p.tag == 'Share' ||
                            p.tag ==
                                (l10n?.communityExperienceTab ?? 'Chia sẻ'),
                      )
                      .toList();
                } else if (_selectedFilter == 'mine') {
                  filtered = filtered
                      .where((p) => p.authorName == 'Tiền Lê')
                      .toList();
                }

                if (filtered.isEmpty) {
                  if (_searchQuery.isNotEmpty) {
                    return _buildEmptySearchState();
                  } else {
                    return ListView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                      children: [
                        _buildCreatePostSection(context),
                        _buildEmptyState(),
                      ],
                    );
                  }
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                  itemCount: filtered.length + 1,
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return _buildCreatePostSection(context);
                    }
                    return _buildFeedItem(context, filtered[index - 1]);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterBar() {
    final l10n = AppLocalizations.of(context);
    final isEn = Localizations.localeOf(context).languageCode == 'en';
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      color: AppColors.background,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _buildFilterChip(l10n?.communityFilterAll ?? 'Tất cả', 'all'),
            const SizedBox(width: 8),
            _buildFilterChip(l10n?.communityDiscussionTab ?? 'Hỏi đáp', 'qa'),
            const SizedBox(width: 8),
            _buildFilterChip(
              l10n?.communityExperienceTab ?? 'Chia sẻ',
              'share',
            ),
            const SizedBox(width: 8),
            _buildFilterChip(isEn ? 'Mine' : 'Của tôi', 'mine'),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, String value) {
    final isSelected = _selectedFilter == value;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        if (selected) {
          setState(() {
            _selectedFilter = value;
          });
        }
      },
      selectedColor: AppColors.primary.withAlpha(40),
      labelStyle: TextStyle(
        color: isSelected ? AppColors.primary : AppColors.textSecondary,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: isSelected ? AppColors.primary : AppColors.border,
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final isEn = Localizations.localeOf(context).languageCode == 'en';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48.0, horizontal: 24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.post_add_rounded,
            size: 64,
            color: theme.colorScheme.onSurfaceVariant.withAlpha(120),
          ),
          const SizedBox(height: 16),
          Text(
            _selectedFilter == 'mine'
                ? (isEn
                      ? 'You haven\'t posted anything yet'
                      : 'Bạn chưa đăng bài viết nào')
                : (_selectedFilter == 'qa'
                      ? (isEn ? 'No questions yet' : 'Chưa có câu hỏi nào')
                      : (l10n?.communityNoPosts ?? 'Chưa có bài viết nào')),
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _selectedFilter == 'mine'
                ? (isEn
                      ? 'Share your health questions or experiences with the community!'
                      : 'Hãy chia sẻ thắc mắc hoặc kinh nghiệm của bạn với cộng đồng!')
                : (l10n?.communityBeFirstPost ??
                      'Trở thành người đầu tiên viết bài đăng tại đây.'),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptySearchState() {
    final theme = Theme.of(context);
    final isEn = Localizations.localeOf(context).languageCode == 'en';
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 64.0, horizontal: 24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.search_off_rounded,
                size: 64,
                color: theme.colorScheme.onSurfaceVariant.withValues(
                  alpha: 0.5,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                isEn
                    ? 'No matching posts found'
                    : 'Không tìm thấy bài viết phù hợp',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                isEn
                    ? 'Please try searching with different keywords.'
                    : 'Vui lòng thử tìm kiếm bằng từ khóa khác.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCreatePostSection(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final isEn = Localizations.localeOf(context).languageCode == 'en';
    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border.withAlpha(100)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: theme.colorScheme.primaryContainer,
                child: const Icon(Icons.person, color: AppColors.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: GestureDetector(
                  onTap: () => _showCreatePostDialog(
                    context,
                    l10n?.communityDiscussionTab ?? 'Hỏi đáp',
                  ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Text(
                      l10n?.communityAskPrompt ??
                          'Bạn có câu hỏi hay muốn chia sẻ điều gì?',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildPostAction(
                  context,
                  Icons.question_answer_rounded,
                  l10n?.communityDiscussionTab ?? 'Hỏi đáp',
                  Colors.orange,
                  () => _showCreatePostDialog(
                    context,
                    l10n?.communityDiscussionTab ?? 'Hỏi đáp',
                  ),
                ),
              ),
              Expanded(
                child: _buildPostAction(
                  context,
                  Icons.article_rounded,
                  l10n?.communityExperienceTab ?? 'Chia sẻ',
                  Colors.green,
                  () => _showCreatePostDialog(
                    context,
                    l10n?.communityExperienceTab ?? 'Chia sẻ',
                  ),
                ),
              ),
              Expanded(
                child: _buildPostAction(
                  context,
                  Icons.photo_library_rounded,
                  isEn ? 'Photo' : 'Hình ảnh',
                  Colors.blue,
                  () => _showCreatePostDialog(
                    context,
                    l10n?.communityExperienceTab ?? 'Chia sẻ',
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPostAction(
    BuildContext context,
    IconData icon,
    String label,
    Color color,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeedItem(BuildContext context, CommunityPost post) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final isEn = Localizations.localeOf(context).languageCode == 'en';
    final isDoctor =
        post.authorRole.contains('Bác sĩ') || post.authorRole.contains('Dr.');

    return GestureDetector(
      onTap: () {
        context.push('/post-detail/${post.id}');
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border.withAlpha(150)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: theme.colorScheme.primaryContainer,
                  child: const Icon(Icons.person, color: AppColors.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              post.authorName,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (isDoctor) ...[
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.verified,
                              color: AppColors.primary,
                              size: 12,
                            ),
                          ],
                        ],
                      ),
                      Text(
                        post.time,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.more_horiz),
                  onPressed: () => _showPostOptions(context, post),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.primary.withAlpha(20),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                post.tag,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              post.title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8),
            Text(
              post.content,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
                height: 1.4,
              ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 16),
            const Divider(height: 1, color: AppColors.border),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildInteractionButton(
                    context,
                    post.isLiked
                        ? Icons.thumb_up_rounded
                        : Icons.thumb_up_outlined,
                    isEn
                        ? '${post.likes} ${l10n?.like ?? 'Likes'}'
                        : '${post.likes} Thích',
                    isActive: post.isLiked,
                    onTap: () {
                      ref
                          .read(communityPostsProvider.notifier)
                          .toggleLike(post.id);
                    },
                  ),
                ),
                Expanded(
                  child: _buildInteractionButton(
                    context,
                    Icons.chat_bubble_outline_rounded,
                    isEn
                        ? '${post.comments.length} ${l10n?.comment ?? 'Comments'}'
                        : '${post.comments.length} Bình luận',
                    onTap: () {
                      context.push('/post-detail/${post.id}');
                    },
                  ),
                ),
                Expanded(
                  child: _buildInteractionButton(
                    context,
                    Icons.share_rounded,
                    l10n?.sharePost ?? 'Chia sẻ',
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            l10n?.communityPostLinkCopied ??
                                'Liên kết bài viết đã được sao chép!',
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInteractionButton(
    BuildContext context,
    IconData icon,
    String label, {
    required VoidCallback onTap,
    bool isActive = false,
  }) {
    final color = isActive ? AppColors.primary : AppColors.textSecondary;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
