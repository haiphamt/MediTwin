import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../health_profile/presentation/screens/doctor_center_view.dart';
import '../providers/community_provider.dart';
import '../../domain/models/community_post_model.dart';

class CommunityScreen extends ConsumerStatefulWidget {
  const CommunityScreen({super.key});

  @override
  ConsumerState<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends ConsumerState<CommunityScreen> with SingleTickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  late TabController _tabController;
  bool _isSearching = false;
  String _searchQuery = '';
  String _selectedFilter = 'all';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        setState(() {
          if (_tabController.index != 0) {
            _isSearching = false;
            _searchQuery = '';
            _searchController.clear();
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _showCreatePostDialog(BuildContext context, String defaultTag) {
    final titleController = TextEditingController();
    final contentController = TextEditingController();
    String selectedTag = defaultTag == 'Hình ảnh' ? 'Chia sẻ' : defaultTag;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: Theme.of(context).colorScheme.surface,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: const Text('Tạo bài viết mới', style: TextStyle(fontWeight: FontWeight.bold)),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: titleController,
                      decoration: const InputDecoration(
                        labelText: 'Tiêu đề *',
                        hintText: 'Nhập tiêu đề câu hỏi/chia sẻ',
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: contentController,
                      decoration: const InputDecoration(
                        labelText: 'Nội dung *',
                        hintText: 'Bạn muốn viết gì...',
                      ),
                      maxLines: 4,
                    ),
                    const SizedBox(height: 16),
                    const Text('Phân loại:', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        ChoiceChip(
                          label: const Text('Hỏi đáp'),
                          selected: selectedTag == 'Hỏi đáp',
                          selectedColor: AppColors.primary.withAlpha(50),
                          onSelected: (selected) {
                            if (selected) setDialogState(() => selectedTag = 'Hỏi đáp');
                          },
                        ),
                        ChoiceChip(
                          label: const Text('Chia sẻ'),
                          selected: selectedTag == 'Chia sẻ',
                          selectedColor: AppColors.primary.withAlpha(50),
                          onSelected: (selected) {
                            if (selected) setDialogState(() => selectedTag = 'Chia sẻ');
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
                  child: const Text('Hủy', style: TextStyle(color: AppColors.textSecondary)),
                ),
                TextButton(
                  onPressed: () {
                    final title = titleController.text.trim();
                    final content = contentController.text.trim();
                    if (title.isNotEmpty && content.isNotEmpty) {
                      final lowercaseTitle = title.toLowerCase();
                      final lowercaseContent = content.toLowerCase();
                      final sensitiveWords = ['uống thuốc', 'bệnh án', 'đơn thuốc', 'xét nghiệm', 'huyết áp', 'tiểu đường', 'hen phế quản', 'sức khỏe cá nhân', 'chỉ số'];
                      
                      bool containsSensitive = false;
                      for (var word in sensitiveWords) {
                        if (lowercaseTitle.contains(word) || lowercaseContent.contains(word)) {
                          containsSensitive = true;
                          break;
                        }
                      }
                      
                      void doPublish() {
                        final newPost = CommunityPost(
                          id: 'p_${DateTime.now().millisecondsSinceEpoch}',
                          authorName: 'Tiền Lê',
                          authorRole: 'Thành viên',
                          time: 'Vừa xong',
                          tag: selectedTag,
                          title: title,
                          content: content,
                          likes: 0,
                          comments: [],
                        );

                        ref.read(communityPostsProvider.notifier).addPost(newPost);
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Đăng bài viết thành công!', style: TextStyle(color: Colors.white)), backgroundColor: Colors.green),
                        );
                      }

                      if (containsSensitive) {
                        showDialog(
                          context: context,
                          builder: (context) {
                            return AlertDialog(
                              backgroundColor: Theme.of(context).colorScheme.surface,
                              title: const Text('Cảnh báo bảo mật thông tin'),
                              content: const Text('Bài viết của bạn có thể chứa thông tin sức khỏe cá nhân nhạy cảm. Bạn có chắc chắn muốn chia sẻ công khai nội dung này trên Cộng đồng không?'),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: const Text('Hủy'),
                                ),
                                TextButton(
                                  onPressed: () {
                                    Navigator.pop(context);
                                    doPublish();
                                  },
                                  child: const Text('Vẫn đăng', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.orange)),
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
                        const SnackBar(content: Text('Vui lòng nhập đầy đủ tiêu đề và nội dung')),
                      );
                    }
                  },
                  child: const Text('Đăng', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showPostOptions(BuildContext context, CommunityPost post) {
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
                title: const Text('Sao chép liên kết bài viết'),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Đã sao chép liên kết vào bộ nhớ tạm')),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.hide_source_rounded),
                title: const Text('Ẩn bài viết này'),
                onTap: () {
                  Navigator.pop(context);
                  ref.read(communityPostsProvider.notifier).deletePost(post.id);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Đã ẩn bài viết')),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.report_gmailerrorred_rounded, color: Colors.red),
                title: const Text('Báo cáo vi phạm', style: TextStyle(color: Colors.red)),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Cảm ơn bạn đã báo cáo. Chúng tôi sẽ xem xét bài viết này.')),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: 'Tìm kiếm bài viết...',
                  border: InputBorder.none,
                ),
                onChanged: (val) {
                  setState(() {
                    _searchQuery = val.trim().toLowerCase();
                  });
                },
              )
            : const Text('Cộng đồng', style: TextStyle(fontWeight: FontWeight.w600)),
        centerTitle: true,
        scrolledUnderElevation: 0,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          labelColor: theme.colorScheme.primary,
          unselectedLabelColor: theme.colorScheme.onSurfaceVariant,
          indicatorColor: theme.colorScheme.primary,
          indicatorSize: TabBarIndicatorSize.label,
          tabs: const [
            Tab(text: 'Bài viết'),
            Tab(text: 'Tin nhắn'),
            Tab(text: 'Bác sĩ'),
          ],
        ),
        actions: [
          if (_tabController.index == 0)
            IconButton(
              icon: Icon(_isSearching ? Icons.close_rounded : Icons.search_rounded),
              onPressed: () {
                setState(() {
                  if (_isSearching) {
                    _isSearching = false;
                    _searchQuery = '';
                    _searchController.clear();
                  } else {
                    _isSearching = true;
                  }
                });
              },
            ),
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildPostListTab(context),
          const DoctorCenterView(isNested: true, showConversationsOnly: true),
          const DoctorCenterView(isNested: true, showExploreOnly: true),
        ],
      ),
    );
  }

  Widget _buildPostListTab(BuildContext context) {
    final postsAsync = ref.watch(communityPostsProvider);

    return RefreshIndicator(
      onRefresh: () => ref.read(communityPostsProvider.notifier).loadPosts(),
      child: Column(
        children: [
          _buildFilterBar(),
          Expanded(
            child: postsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => const Center(child: Text('Lỗi tải bài viết cộng đồng')),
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
                  filtered = filtered.where((p) => p.tag == 'Hỏi đáp').toList();
                } else if (_selectedFilter == 'share') {
                  filtered = filtered.where((p) => p.tag == 'Chia sẻ').toList();
                } else if (_selectedFilter == 'mine') {
                  filtered = filtered.where((p) => p.authorName == 'Tiền Lê').toList();
                }

                if (filtered.isEmpty) {
                  if (_searchQuery.isNotEmpty) {
                    return _buildEmptySearchState();
                  } else {
                    return ListView(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                      children: [
                        _buildCreatePostSection(context),
                        _buildEmptyState(),
                      ],
                    );
                  }
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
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
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      color: AppColors.background,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _buildFilterChip('Tất cả', 'all'),
            const SizedBox(width: 8),
            _buildFilterChip('Hỏi đáp', 'qa'),
            const SizedBox(width: 8),
            _buildFilterChip('Chia sẻ', 'share'),
            const SizedBox(width: 8),
            _buildFilterChip('Của tôi', 'mine'),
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
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48.0, horizontal: 24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.post_add_rounded, size: 64, color: theme.colorScheme.onSurfaceVariant.withAlpha(120)),
          const SizedBox(height: 16),
          Text(
            _selectedFilter == 'mine' 
                ? 'Bạn chưa đăng bài viết nào'
                : (_selectedFilter == 'qa' ? 'Chưa có câu hỏi nào' : 'Chưa có bài viết nào'),
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _selectedFilter == 'mine'
                ? 'Hãy chia sẻ thắc mắc hoặc kinh nghiệm của bạn với cộng đồng!'
                : 'Trở thành người đầu tiên viết bài đăng tại đây.',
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
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 64.0, horizontal: 24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.search_off_rounded, size: 64, color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.5)),
              const SizedBox(height: 16),
              Text(
                'Không tìm thấy bài viết phù hợp',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Vui lòng thử tìm kiếm bằng từ khóa khác.',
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
                  onTap: () => _showCreatePostDialog(context, 'Hỏi đáp'),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Text(
                      'Bạn có câu hỏi hay muốn chia sẻ điều gì?',
                      style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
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
              Expanded(child: _buildPostAction(context, Icons.question_answer_rounded, 'Hỏi đáp', Colors.orange, () => _showCreatePostDialog(context, 'Hỏi đáp'))),
              Expanded(child: _buildPostAction(context, Icons.article_rounded, 'Chia sẻ', Colors.green, () => _showCreatePostDialog(context, 'Chia sẻ'))),
              Expanded(child: _buildPostAction(context, Icons.photo_library_rounded, 'Hình ảnh', Colors.blue, () => _showCreatePostDialog(context, 'Chia sẻ'))),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPostAction(BuildContext context, IconData icon, String label, Color color, VoidCallback onTap) {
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
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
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
    final isDoctor = post.authorRole.contains('Bác sĩ');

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
                              style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (isDoctor) ...[
                            const SizedBox(width: 4),
                            const Icon(Icons.verified, color: AppColors.primary, size: 12),
                          ],
                        ],
                      ),
                      Text(post.time, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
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
                style: const TextStyle(fontSize: 11, color: AppColors.primary, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              post.title,
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8),
            Text(
              post.content,
              style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary, height: 1.4),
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
                    post.isLiked ? Icons.thumb_up_rounded : Icons.thumb_up_outlined,
                    '${post.likes} Thích',
                    isActive: post.isLiked,
                    onTap: () {
                      ref.read(communityPostsProvider.notifier).toggleLike(post.id);
                    },
                  ),
                ),
                Expanded(
                  child: _buildInteractionButton(
                    context,
                    Icons.chat_bubble_outline_rounded,
                    '${post.comments.length} Bình luận',
                    onTap: () {
                      context.push('/post-detail/${post.id}');
                    },
                  ),
                ),
                Expanded(
                  child: _buildInteractionButton(
                    context,
                    Icons.share_rounded,
                    'Chia sẻ',
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Liên kết bài viết đã được sao chép!')),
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

  Widget _buildInteractionButton(BuildContext context, IconData icon, String label, {required VoidCallback onTap, bool isActive = false}) {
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
                style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 12),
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
