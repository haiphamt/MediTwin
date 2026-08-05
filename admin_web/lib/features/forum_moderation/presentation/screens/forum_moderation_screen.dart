import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';

class ForumModerationScreen extends ConsumerStatefulWidget {
  const ForumModerationScreen({super.key});

  @override
  ConsumerState<ForumModerationScreen> createState() => _ForumModerationScreenState();
}

class _ForumModerationScreenState extends ConsumerState<ForumModerationScreen> {
  String _activeFilter = 'Chờ duyệt';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Kiểm duyệt Forum', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppColors.onBackground)),
                    const SizedBox(height: 8),
                    Text('Quản lý các bài đăng và câu hỏi đang chờ phê duyệt từ người dùng', style: TextStyle(fontSize: 14, color: AppColors.outline)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 32),

            // KPI Cards
            Row(
              children: [
                Expanded(child: _buildKpiCard('Bài viết chờ duyệt', '12', Icons.assignment_late_outlined, false)),
                const SizedBox(width: 24),
                Expanded(child: _buildKpiCard('Đã duyệt hôm nay', '45', Icons.check_circle_outline, false)),
                const SizedBox(width: 24),
                Expanded(child: _buildKpiCard('Báo cáo vi phạm', '8', Icons.warning_amber_rounded, true)),
              ],
            ),
            const SizedBox(height: 32),

            // Main Content
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Left Column (70%)
                Expanded(
                  flex: 7,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Filter Bar
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.outlineVariant.withValues(alpha: 0.3)),
                        ),
                        child: Row(
                          children: [
                            _buildFilterChip('Tất cả'),
                            _buildFilterChip('Chờ duyệt'),
                            _buildFilterChip('Đã duyệt'),
                            _buildFilterChip('Từ chối'),
                            _buildFilterChip('Vi phạm'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Post List
                      _buildPostCard(
                        author: 'Trần Văn A',
                        time: '10 phút trước',
                        specialty: 'Tim mạch',
                        title: 'Đau nhói vùng ngực trái khi hít thở sâu...',
                        content: 'Chào bác sĩ, dạo gần đây em hay bị đau nhói ở ngực trái mỗi khi hít thở sâu hoặc vận động mạnh. Không biết triệu chứng này có nguy hiểm không ạ? Em xin cảm ơn.',
                        status: 'pending',
                        avatarUrl: 'https://ui-avatars.com/api/?background=0D8ABC&color=fff&name=Tran+Van+A',
                      ),
                      const SizedBox(height: 16),
                      _buildPostCard(
                        author: 'Lê Thị B',
                        time: '45 phút trước',
                        specialty: 'Dinh dưỡng',
                        title: 'Chia sẻ thực đơn giảm cân an toàn...',
                        content: 'Mọi người tham khảo thực đơn Eat Clean mình đang áp dụng nhé. Rất dễ ăn và hiệu quả. Sáng: 2 lát bánh mì đen + trứng ốp la...',
                        status: 'pending',
                        avatarUrl: 'https://ui-avatars.com/api/?background=0D8ABC&color=fff&name=Le+Thi+B',
                      ),
                      const SizedBox(height: 16),
                      _buildPostCard(
                        author: 'Nguyễn Văn C',
                        time: '2 giờ trước',
                        specialty: 'Nhi khoa',
                        title: 'Trẻ 2 tuổi sốt cao co giật, xử lý thế nào?',
                        content: 'Bé nhà em 2 tuổi đang sốt 39.5 độ và có dấu hiệu co giật nhẹ. Em nên làm gì bây giờ ạ?',
                        status: 'approved',
                        avatarUrl: 'https://ui-avatars.com/api/?background=0D8ABC&color=fff&name=Nguyen+Van+C',
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 24),
                // Right Column (30%)
                Expanded(
                  flex: 3,
                  child: Column(
                    children: [
                      _buildSidebarCard(
                        title: 'Lọc theo chuyên mục',
                        icon: Icons.filter_list,
                        child: Column(
                          children: [
                            _buildCheckboxItem('Tim mạch', 4, true),
                            _buildCheckboxItem('Dinh dưỡng', 6, true),
                            _buildCheckboxItem('Nhi khoa', 2, false),
                            _buildCheckboxItem('Da liễu', 1, false),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      _buildSidebarCard(
                        title: 'Tài khoản cần chú ý',
                        icon: Icons.warning_amber_rounded,
                        child: Column(
                          children: [
                            _buildWarnUserItem(context, 'Phạm Thị D', '3 cảnh cáo', 'https://ui-avatars.com/api/?background=0D8ABC&color=fff&name=Pham+Thi+D'),
                            const Divider(height: 24),
                            _buildWarnUserItem(context, 'Hoàng Văn E', '2 cảnh cáo', 'https://ui-avatars.com/api/?background=0D8ABC&color=fff&name=Hoang+Van+E'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildKpiCard(String title, String value, IconData icon, bool isError) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
        color: isError ? AppColors.errorContainer.withValues(alpha: 0.2) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isError ? AppColors.error.withValues(alpha: 0.3) : AppColors.outlineVariant.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isError ? AppColors.errorContainer : AppColors.primaryContainer.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: isError ? AppColors.error : AppColors.primary, size: 24),
          ),
          const SizedBox(height: 24),
          Text(title, style: TextStyle(fontSize: 14, color: AppColors.onSurfaceVariant)),
          const SizedBox(height: 8),
          Text(value, style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: isError ? AppColors.error : AppColors.onSurface)),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label) {
    final isActive = _activeFilter == label;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: InkWell(
        onTap: () => setState(() => _activeFilter = label),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          decoration: BoxDecoration(
            color: isActive ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: isActive ? Colors.white : AppColors.onSurfaceVariant,
              fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPostCard({
    required String author,
    required String time,
    required String specialty,
    required String title,
    required String content,
    required String status,
    required String avatarUrl,
  }) {
    Color borderColor = status == 'pending' ? const Color(0xFFFFC107) : const Color(0xFF2E7D32);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outlineVariant.withValues(alpha: 0.3)),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: 6,
              decoration: BoxDecoration(
                color: borderColor,
                borderRadius: const BorderRadius.only(topLeft: Radius.circular(16), bottomLeft: Radius.circular(16)),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(backgroundImage: NetworkImage(avatarUrl), radius: 20),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(author, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                                Text(time, style: TextStyle(color: AppColors.outline, fontSize: 13)),
                              ],
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceContainer,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(specialty, style: const TextStyle(color: AppColors.primary, fontSize: 13, fontWeight: FontWeight.w500)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.onSurface)),
                    const SizedBox(height: 8),
                    Text(content, style: TextStyle(color: AppColors.onSurfaceVariant, fontSize: 14, height: 1.5)),
                    const SizedBox(height: 24),
                    if (status == 'pending')
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          OutlinedButton(
                            onPressed: () {},
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.onSurfaceVariant,
                              side: const BorderSide(color: AppColors.outlineVariant),
                              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            child: const Text('Từ chối'),
                          ),
                          const SizedBox(width: 12),
                          ElevatedButton.icon(
                            onPressed: () {},
                            icon: const Icon(Icons.check, size: 18),
                            label: const Text('Duyệt'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                          ),
                        ],
                      )
                    else
                      Row(
                        children: [
                          const Icon(Icons.check_circle_outline, color: Color(0xFF2E7D32), size: 20),
                          const SizedBox(width: 8),
                          const Text('Đã duyệt', style: TextStyle(color: Color(0xFF2E7D32), fontWeight: FontWeight.w500)),
                          const Spacer(),
                          TextButton(
                            onPressed: () {},
                            style: TextButton.styleFrom(foregroundColor: AppColors.outline),
                            child: const Text('Hoàn tác'),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSidebarCard({required String title, required IconData icon, required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outlineVariant.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Icon(icon, color: AppColors.onSurfaceVariant, size: 20),
                const SizedBox(width: 12),
                Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.onSurface)),
              ],
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(20),
            child: child,
          ),
        ],
      ),
    );
  }

  Widget _buildCheckboxItem(String label, int count, bool isChecked) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          SizedBox(
            width: 24, height: 24,
            child: Checkbox(
              value: isChecked,
              onChanged: (val) {},
              activeColor: AppColors.primary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
            ),
          ),
          const SizedBox(width: 12),
          Text('$label ($count)', style: TextStyle(color: AppColors.onSurfaceVariant, fontSize: 14)),
        ],
      ),
    );
  }

  Widget _buildWarnUserItem(BuildContext context, String name, String warning, String avatarUrl) {
    return Row(
      children: [
        CircleAvatar(backgroundImage: NetworkImage(avatarUrl), radius: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              Text(warning, style: const TextStyle(color: AppColors.error, fontSize: 13, fontWeight: FontWeight.w500)),
            ],
          ),
        ),
        IconButton(
          icon: const Icon(Icons.more_vert, color: AppColors.outline, size: 20),
          mouseCursor: SystemMouseCursors.click,
          onPressed: () => _showWarnUserDetailDialog(context, name, warning, avatarUrl),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
        ),
      ],
    );
  }

  void _showWarnUserDetailDialog(BuildContext context, String name, String warning, String avatarUrl) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          width: 580,
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  CircleAvatar(backgroundImage: NetworkImage(avatarUrl), radius: 24),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 2),
                        const Text('Vai trò: Bệnh nhân (Patient) • ID: USR-9482', style: TextStyle(fontSize: 12, color: AppColors.outline)),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const Divider(),
              const SizedBox(height: 16),

              // Account Status & Violations
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.error.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.error.withValues(alpha: 0.2)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Trạng thái cảnh báo', style: TextStyle(fontSize: 12, color: AppColors.error, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4),
                          Text(warning, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.error)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.outlineVariant.withValues(alpha: 0.4)),
                      ),
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Bài đăng vi phạm', style: TextStyle(fontSize: 12, color: AppColors.outline, fontWeight: FontWeight.bold)),
                          SizedBox(height: 4),
                          Text('3 bài viết bị gỡ', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Activity Detail & Reported Post
              const Text('Chi tiết hoạt động bị báo cáo gần nhất:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.outlineVariant.withValues(alpha: 0.3)),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Tiêu đề: "Tự điều trị triệu chứng ho sốt bằng thuốc lạ"', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    SizedBox(height: 6),
                    Text(
                      'Nội dung: "Tôi mới mua thuốc này dùng thử thấy hết ngay, ai cần thông tin nhắn tin riêng cho tôi..."',
                      style: TextStyle(fontSize: 13, color: AppColors.onSurfaceVariant),
                    ),
                    SizedBox(height: 10),
                    Row(
                      children: [
                        Icon(Icons.flag_rounded, size: 14, color: AppColors.error),
                        SizedBox(width: 6),
                        Text('Lý do báo cáo: Quảng cáo sản phẩm chưa kiểm chứng / Spam', style: TextStyle(fontSize: 12, color: AppColors.error, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              // Moderation Actions
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã gửi thông báo nhắc nhở')));
                    },
                    icon: const Icon(Icons.mark_email_unread_rounded, size: 16),
                    label: const Text('Gửi cảnh cáo'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      enabledMouseCursor: SystemMouseCursors.click,
                    ),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã khóa tài khoản vi phạm')));
                    },
                    icon: const Icon(Icons.block_rounded, size: 16),
                    label: const Text('Tạm khóa tài khoản'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.error,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                      enabledMouseCursor: SystemMouseCursors.click,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
