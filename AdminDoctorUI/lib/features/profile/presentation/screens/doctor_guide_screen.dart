import 'package:flutter/material.dart';
import '../../../../app/theme/colors.dart';
import '../../../../core/widgets/app_back_button.dart';
import '../../../../core/widgets/app_card.dart';

/// Màn hình Hướng dẫn sử dụng ứng dụng MediTwin dành cho Bác sĩ
class DoctorGuideScreen extends StatelessWidget {
  const DoctorGuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        title: const Text(
          'Hướng dẫn Bác sĩ',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        backgroundColor: AppColors.primary,
        leading: const Padding(
          padding: EdgeInsets.only(left: 12),
          child: Center(
            child: AppBackButton(variant: AppBackButtonVariant.light),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Banner Hero
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.18),
                    blurRadius: 20,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.medical_services_outlined,
                    color: Colors.white,
                    size: 44,
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Cẩm nang Bác sĩ MediTwin',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Quy trình làm việc, trả lời tư vấn và xác thực hồ sơ chuyên môn',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: Colors.white70,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Guide Items
            _buildSectionTitle('1. Quy trình Xác minh & Hồ sơ Bác sĩ'),
            _buildGuideCard(
              icon: Icons.verified_user_outlined,
              iconColor: AppColors.verifiedGreen,
              title: 'Xác minh Chứng chỉ hành nghề',
              content:
                  '• Trường hợp 1: Bệnh viện bảo lãnh trực tiếp, tài khoản được tự động xác minh.\n'
                  '• Trường hợp 2: Bác sĩ tự đăng ký cần tải lên Giấy phép hành nghề & Giấy xác nhận công tác.\n'
                  '• Sau khi Admin phê duyệt, huy hiệu "Bác sĩ đã xác minh" sẽ xuất hiện trên mọi câu trả lời của bạn.',
            ),
            const SizedBox(height: 16),

            _buildSectionTitle('2. Diễn đàn Cộng đồng (Forum)'),
            _buildGuideCard(
              icon: Icons.forum_outlined,
              iconColor: AppColors.primary,
              title: 'Trả lời thắc mắc của bệnh nhân',
              content:
                  '• Chọn câu hỏi theo chủ đề hoặc dùng bộ lọc "Chưa trả lời".\n'
                  '• Mọi câu trả lời của bạn sẽ hiển thị huy hiệu Bác sĩ uy tín.\n'
                  '• Bệnh nhân có thể bấm "Nhắn tin riêng" từ câu trả lời của bạn để bắt đầu tư vấn trực tiếp.',
            ),
            const SizedBox(height: 16),

            _buildSectionTitle('3. Nhắn tin & Tư vấn (Chat)'),
            _buildGuideCard(
              icon: Icons.chat_bubble_outline_rounded,
              iconColor: AppColors.tertiary,
              title: 'Tư vấn trực tiếp & Lời mời trò chuyện',
              content:
                  '• Bác sĩ có thể tìm kiếm bệnh nhân qua Tên/SĐT và gửi lời mời tư vấn.\n'
                  '• Chỉ khi bệnh nhân chấp nhận lời mời, hai bên mới có thể trao đổi chính thức.\n'
                  '• Bấm nút (i) ở góc trên màn hình chat để xem thông tin, xóa cuộc trò chuyện hoặc báo cáo vi phạm.',
            ),
            const SizedBox(height: 16),

            _buildSectionTitle('4. Quyền riêng tư & Bảo mật dữ liệu'),
            _buildGuideCard(
              icon: Icons.shield_outlined,
              iconColor: AppColors.moderateYellow,
              title: 'Bảo mật hồ sơ y tế bệnh nhân',
              content:
                  '• Bác sĩ chỉ xem được thông tin y tế chi tiết (Đơn thuốc, Xét nghiệm, Tiền sử bệnh) khi bệnh nhân cấp quyền qua PROFILE_SHARE.\n'
                  '• Quyền truy cập có thể thu hồi bất cứ lúc nào từ phía người dùng.\n'
                  '• Tuân thủ tuyệt đối quy định bảo mật thông tin y khoa quốc gia.',
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, left: 4),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 14.5,
          fontWeight: FontWeight.bold,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }

  Widget _buildGuideCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String content,
  }) {
    return AppCard(
      padding: const EdgeInsets.all(20),
      borderRadius: 24,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  content,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
