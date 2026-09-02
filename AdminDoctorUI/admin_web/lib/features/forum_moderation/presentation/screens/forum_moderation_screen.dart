import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';

class ForumModerationScreen extends ConsumerStatefulWidget {
  const ForumModerationScreen({super.key});

  @override
  ConsumerState<ForumModerationScreen> createState() =>
      _ForumModerationScreenState();
}

class _ForumModerationScreenState extends ConsumerState<ForumModerationScreen> {
  String _activeFilter = 'Chờ duyệt';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // KPI Cards
            Row(
              children: [
                Expanded(
                  child: _buildKpiCard(
                    'Bài viết chờ duyệt',
                    '12',
                    Icons.assignment_late_outlined,
                    false,
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: _buildKpiCard(
                    'Đã duyệt hôm nay',
                    '45',
                    Icons.check_circle_outline_rounded,
                    false,
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: _buildKpiCard(
                    'Báo cáo vi phạm',
                    '8',
                    Icons.warning_amber_rounded,
                    true,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Main Content Layout
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Left Column (70%)
                Expanded(
                  flex: 7,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Filter Pill Bar
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: AppColors.outlineVariant.withValues(
                              alpha: 0.6,
                            ),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(
                                0xFF0F172A,
                              ).withValues(alpha: 0.02),
                              blurRadius: 10,
                              offset: const Offset(0, 2),
                            ),
                          ],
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
                      const SizedBox(height: 20),

                      // Post List
                      _buildPostCard(
                        author: 'Trần Văn A',
                        time: '10 phút trước',
                        specialty: 'Tim mạch',
                        title: 'Đau nhói vùng ngực trái khi hít thở sâu...',
                        content:
                            'Chào bác sĩ, dạo gần đây em hay bị đau nhói ở ngực trái mỗi khi hít thở sâu hoặc vận động mạnh. Không biết triệu chứng này có nguy hiểm không ạ? Em xin cảm ơn.',
                        status: 'pending',
                        avatarUrl:
                            'https://ui-avatars.com/api/?background=00418F&color=fff&name=Tran+Van+A',
                      ),
                      const SizedBox(height: 16),
                      _buildPostCard(
                        author: 'Lê Thị B',
                        time: '45 phút trước',
                        specialty: 'Dinh dưỡng',
                        title: 'Chia sẻ thực đơn giảm cân an toàn...',
                        content:
                            'Mọi người tham khảo thực đơn Eat Clean mình đang áp dụng nhé. Rất dễ ăn và hiệu quả. Sáng: 2 lát bánh mì đen + trứng ốp la...',
                        status: 'pending',
                        avatarUrl:
                            'https://ui-avatars.com/api/?background=0EA5E9&color=fff&name=Le+Thi+B',
                      ),
                      const SizedBox(height: 16),
                      _buildPostCard(
                        author: 'Nguyễn Văn C',
                        time: '2 giờ trước',
                        specialty: 'Nhi khoa',
                        title: 'Trẻ 2 tuổi sốt cao co giật, xử lý thế nào?',
                        content:
                            'Bé nhà em 2 tuổi đang sốt 39.5 độ và có dấu hiệu co giật nhẹ. Em nên làm gì bây giờ ạ?',
                        status: 'approved',
                        avatarUrl:
                            'https://ui-avatars.com/api/?background=10B981&color=fff&name=Nguyen+Van+C',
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
                        icon: Icons.tune_rounded,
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
                            _buildWarnUserItem(
                              context,
                              'Phạm Thị D',
                              '3 cảnh cáo',
                              'https://ui-avatars.com/api/?background=DC2626&color=fff&name=Pham+Thi+D',
                            ),
                            const Divider(
                              height: 24,
                              color: AppColors.outlineVariant,
                            ),
                            _buildWarnUserItem(
                              context,
                              'Hoàng Văn E',
                              '2 cảnh cáo',
                              'https://ui-avatars.com/api/?background=F59E0B&color=fff&name=Hoang+Van+E',
                            ),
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

  Widget _buildKpiCard(
    String title,
    String value,
    IconData icon,
    bool isError,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isError
              ? AppColors.error.withValues(alpha: 0.3)
              : AppColors.outlineVariant.withValues(alpha: 0.6),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.03),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: isError
                      ? AppColors.errorContainer.withValues(alpha: 0.5)
                      : AppColors.primaryContainer.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: isError ? AppColors.error : AppColors.primary,
                  size: 20,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            value,
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: isError ? AppColors.error : AppColors.onSurface,
              letterSpacing: -0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label) {
    final isActive = _activeFilter == label;
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: InkWell(
        onTap: () => setState(() => _activeFilter = label),
        borderRadius: BorderRadius.circular(20),
        mouseCursor: SystemMouseCursors.click,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: isActive ? AppColors.pastelBlueBg : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isActive ? AppColors.pastelBlueBorder : Colors.transparent,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: isActive ? AppColors.primary : AppColors.onSurfaceVariant,
              fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
              fontSize: 13,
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
    final isPending = status == 'pending';
    final statusColor = isPending
        ? AppColors.pastelAmberText
        : AppColors.pastelGreenText;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: AppColors.outlineVariant.withValues(alpha: 0.6),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.03),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(width: 6, color: statusColor),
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
                              CircleAvatar(
                                backgroundImage: NetworkImage(avatarUrl),
                                radius: 20,
                                backgroundColor: AppColors.pastelBlueBg,
                              ),
                              const SizedBox(width: 12),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    author,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                      color: AppColors.onSurface,
                                    ),
                                  ),
                                  Text(
                                    time,
                                    style: const TextStyle(
                                      color: AppColors.outline,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.pastelBlueBg,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: AppColors.pastelBlueBorder,
                              ),
                            ),
                            child: Text(
                              specialty,
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: AppColors.onSurface,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        content,
                        style: const TextStyle(
                          color: AppColors.onSurfaceVariant,
                          fontSize: 14,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 20),
                      if (status == 'pending')
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            InkWell(
                              onTap: () {},
                              borderRadius: BorderRadius.circular(18),
                              mouseCursor: SystemMouseCursors.click,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 18,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.pastelRoseBg,
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(
                                    color: AppColors.pastelRoseBorder,
                                  ),
                                ),
                                child: const Text(
                                  'Từ chối',
                                  style: TextStyle(
                                    color: AppColors.pastelRoseText,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            InkWell(
                              onTap: () {},
                              borderRadius: BorderRadius.circular(18),
                              mouseCursor: SystemMouseCursors.click,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 18,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.pastelGreenBg,
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(
                                    color: AppColors.pastelGreenBorder,
                                  ),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.check_rounded,
                                      size: 16,
                                      color: AppColors.pastelGreenText,
                                    ),
                                    SizedBox(width: 6),
                                    Text(
                                      'Duyệt bài',
                                      style: TextStyle(
                                        color: AppColors.pastelGreenText,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        )
                      else
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.pastelGreenBg,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: AppColors.pastelGreenBorder,
                                ),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.check_circle_rounded,
                                    color: AppColors.pastelGreenText,
                                    size: 16,
                                  ),
                                  SizedBox(width: 6),
                                  Text(
                                    'Đã duyệt hiển thị',
                                    style: TextStyle(
                                      color: AppColors.pastelGreenText,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Spacer(),
                            TextButton(
                              onPressed: () {},
                              style: TextButton.styleFrom(
                                foregroundColor: AppColors.outline,
                              ),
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
      ),
    );
  }

  Widget _buildSidebarCard({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: AppColors.outlineVariant.withValues(alpha: 0.6),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.03),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Icon(icon, color: AppColors.primary, size: 20),
                const SizedBox(width: 10),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.onSurface,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.outlineVariant),
          Padding(padding: const EdgeInsets.all(20), child: child),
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
            width: 20,
            height: 20,
            child: Checkbox(
              value: isChecked,
              onChanged: (val) {},
              activeColor: AppColors.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.onSurface,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '$count',
              style: const TextStyle(
                color: AppColors.outline,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWarnUserItem(
    BuildContext context,
    String name,
    String warning,
    String avatarUrl,
  ) {
    return Row(
      children: [
        CircleAvatar(backgroundImage: NetworkImage(avatarUrl), radius: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: AppColors.onSurface,
                ),
              ),
              Text(
                warning,
                style: const TextStyle(
                  color: AppColors.error,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          icon: const Icon(Icons.more_vert, color: AppColors.outline, size: 20),
          mouseCursor: SystemMouseCursors.click,
          onPressed: () =>
              _showWarnUserDetailDialog(context, name, warning, avatarUrl),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
        ),
      ],
    );
  }

  void _showWarnUserDetailDialog(
    BuildContext context,
    String name,
    String warning,
    String avatarUrl,
  ) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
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
                  CircleAvatar(
                    backgroundImage: NetworkImage(avatarUrl),
                    radius: 24,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.onSurface,
                          ),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'Vai trò: Bệnh nhân (Patient) • ID: USR-9482',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.outline,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const Divider(color: AppColors.outlineVariant),
              const SizedBox(height: 16),

              // Account Status & Violations
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.errorContainer.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AppColors.error.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Trạng thái cảnh báo',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.error,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            warning,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: AppColors.error,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AppColors.outlineVariant.withValues(
                            alpha: 0.6,
                          ),
                        ),
                      ),
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Bài đăng vi phạm',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.outline,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            '3 bài viết bị gỡ',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: AppColors.onSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Activity Detail & Reported Post
              const Text(
                'Chi tiết hoạt động bị báo cáo gần nhất:',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: AppColors.onSurface,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.outlineVariant.withValues(alpha: 0.6),
                  ),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tiêu đề: "Tự điều trị triệu chứng ho sốt bằng thuốc lạ"',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: AppColors.onSurface,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Nội dung: "Tôi mới mua thuốc này dùng thử thấy hết ngay, ai cần thông tin nhắn tin riêng cho tôi..."',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                    SizedBox(height: 10),
                    Row(
                      children: [
                        Icon(
                          Icons.flag_rounded,
                          size: 14,
                          color: AppColors.error,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'Lý do báo cáo: Quảng cáo sản phẩm chưa kiểm chứng / Spam',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.error,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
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
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Đã gửi thông báo nhắc nhở'),
                        ),
                      );
                    },
                    icon: const Icon(Icons.mark_email_unread_rounded, size: 16),
                    label: const Text(
                      'Gửi cảnh cáo',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      enabledMouseCursor: SystemMouseCursors.click,
                    ),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Đã khóa tài khoản vi phạm'),
                        ),
                      );
                    },
                    icon: const Icon(Icons.block_rounded, size: 16),
                    label: const Text(
                      'Tạm khóa tài khoản',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.error,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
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
