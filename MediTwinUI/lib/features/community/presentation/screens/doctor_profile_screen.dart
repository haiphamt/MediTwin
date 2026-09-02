import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/shared_widgets/offline_banner_wrapper.dart';
import '../providers/doctor_connection_provider.dart' as doc_conn;
import '../../../../l10n/app_localizations.dart';

// ============================================================
// DoctorProfileScreen
//
// Displays comprehensive and verified doctor information.
// Organized in clear vertical sections (Bio, Schedule, Timeline, Verification).
// Styled professionally following design system tokens.
// ============================================================
class DoctorProfileScreen extends ConsumerWidget {
  final String doctorId;
  final String doctorName;
  final String specialty;

  const DoctorProfileScreen({
    super.key,
    required this.doctorId,
    required this.doctorName,
    required this.specialty,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    // Watch connection provider for reactivity
    ref.watch(doc_conn.doctorConnectionProvider);
    final connNotifier = ref.read(doc_conn.doctorConnectionProvider.notifier);

    final doc = connNotifier.getDoctor(doctorId);
    final conn = connNotifier.getConnection(doctorId);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(l10n?.doctorProfileTitle ?? 'Hồ sơ Bác sĩ'),
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: AppColors.textPrimary,
          ),
          onPressed: () => context.pop(),
        ),
        titleTextStyle: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
      ),
      body: OfflineBannerWrapper(
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Hero Header Block ────────────────────
                _buildHeroHeader(context, doc),

                // ── Main Content Container ───────────────
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppConstants.padding,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Connection Call-to-Actions (CTA)
                      _buildCTA(context, ref, conn, connNotifier),
                      const SizedBox(height: 24),

                      // Section 1: Introduction & Specialty
                      _buildBioAndExpertiseSection(context, doc),

                      // Section 2: Working Hours & Location
                      _buildScheduleAndLocationSection(context, doc),

                      // Section 3: Education & Career Timeline
                      _buildEducationAndCareerSection(context, doc),

                      // Section 4: Verification & Security Policy
                      _buildVerificationAndPrivacySection(context, doc),

                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────
  // Hero Header Widget
  // ─────────────────────────────────────────────
  Widget _buildHeroHeader(BuildContext context, doc_conn.DoctorModel doc) {
    final l10n = AppLocalizations.of(context);
    final isEn = Localizations.localeOf(context).languageCode == 'en';
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.accent.withAlpha(150), AppColors.background],
        ),
      ),
      padding: const EdgeInsets.only(top: 24, bottom: 20),
      child: Column(
        children: [
          // Large Premium Avatar Block
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withAlpha(40),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
              ],
              border: Border.all(color: Colors.white, width: 3),
            ),
            child: CircleAvatar(
              backgroundColor: AppColors.primary,
              child: doc.avatarUrl != null && doc.avatarUrl!.isNotEmpty
                  ? ClipOval(
                      child: Image.network(
                        doc.avatarUrl!,
                        fit: BoxFit.cover,
                        width: 90,
                        height: 90,
                        errorBuilder: (_, __, ___) => _buildInitialsAvatar(doc),
                      ),
                    )
                  : _buildInitialsAvatar(doc),
            ),
          ),
          const SizedBox(height: 16),

          // Name and Verified Checkmark
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  doc.name,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (doc.isVerified) ...[
                const SizedBox(width: 6),
                const Icon(
                  Icons.verified_rounded,
                  color: AppColors.primary,
                  size: 20,
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),

          // Specialty Chip
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.accent,
              borderRadius: BorderRadius.circular(AppConstants.radiusChip),
              border: Border.all(color: AppColors.primary.withAlpha(40)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.medical_services_outlined,
                  size: 14,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 6),
                Text(
                  doc.specialty,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Workplace / Hospital text
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32.0),
            child: Text(
              doc.hospital,
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(height: 12),

          // Quick Credentials Row
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildBadge(
                Icons.history_rounded,
                isEn
                    ? '${doc.yearsOfExperience} yrs exp'
                    : '${doc.yearsOfExperience} năm exp',
              ),
              const SizedBox(width: 8),
              _buildBadge(Icons.language_rounded, doc.languages.first),
              if (doc.isVerified) ...[
                const SizedBox(width: 8),
                _buildBadge(
                  Icons.shield_outlined,
                  l10n?.verifiedBadge ?? 'Đã xác minh',
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInitialsAvatar(doc_conn.DoctorModel doc) {
    return Container(
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primary, AppColors.secondary],
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        doc.avatar,
        style: const TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _buildBadge(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: AppColors.textSecondary),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────
  // Section Cards Builders
  // ─────────────────────────────────────────────

  // Section 1: Giới thiệu & Lĩnh vực Chuyên môn
  Widget _buildBioAndExpertiseSection(
    BuildContext context,
    doc_conn.DoctorModel doc,
  ) {
    final l10n = AppLocalizations.of(context);
    return _buildSectionCard(
      title: l10n?.aboutAndSpecialty ?? 'Giới thiệu & Chuyên khoa',
      icon: Icons.info_outline_rounded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Bio Paragraph
          Text(
            doc.bio,
            style: const TextStyle(
              fontSize: 14.5,
              color: AppColors.textPrimary,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 20),
          const Divider(color: AppColors.border, height: 1),
          const SizedBox(height: 16),

          // Expertise Title
          Text(
            l10n?.keyStrengths ?? 'Thế mạnh chuyên sâu',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),

          // Wrap-based Chips
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: doc.expertise.split(',').map((item) {
              final trimmed = item.trim();
              if (trimmed.isEmpty) return const SizedBox.shrink();
              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(AppConstants.radiusChip),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.check_circle_outline_rounded,
                      size: 13,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      trimmed,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  // Section 2: Lịch hoạt động & Địa điểm phòng khám
  Widget _buildScheduleAndLocationSection(
    BuildContext context,
    doc_conn.DoctorModel doc,
  ) {
    final l10n = AppLocalizations.of(context);
    final isEn = Localizations.localeOf(context).languageCode == 'en';
    return _buildSectionCard(
      title: l10n?.scheduleAndLocation ?? 'Lịch làm việc & Nơi công tác',
      icon: Icons.calendar_today_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Working Schedule Card
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.watch_later_outlined,
                  color: AppColors.primary,
                  size: 18,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            l10n?.consultationHours ?? 'Giờ làm việc',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Row(
                            children: [
                              const CircleAvatar(
                                radius: 4,
                                backgroundColor: AppColors.success,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                isEn ? 'Available' : 'Khả dụng',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: AppColors.success,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        doc.workingHours,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Location Detail
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.location_on_outlined,
                color: AppColors.textSecondary,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isEn ? 'Workplace Address' : 'Địa chỉ công tác',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      doc.clinicAddress,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(color: AppColors.border, height: 1),
          const SizedBox(height: 12),

          // Languages Spoken Row
          Row(
            children: [
              const Icon(
                Icons.translate_rounded,
                size: 18,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 8),
              Text(
                isEn ? 'Consultation languages: ' : 'Ngôn ngữ tư vấn: ',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Wrap(
                  spacing: 6,
                  children: doc.languages
                      .map(
                        (lang) => Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.accent,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            lang,
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Section 3: Học vấn & Kinh nghiệm Timeline
  Widget _buildEducationAndCareerSection(
    BuildContext context,
    doc_conn.DoctorModel doc,
  ) {
    final l10n = AppLocalizations.of(context);
    return _buildSectionCard(
      title: l10n?.educationAndExperience ?? 'Đào tạo & Kinh nghiệm',
      icon: Icons.assignment_ind_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Education Timeline
          _buildTimelineBlock(
            icon: Icons.school_outlined,
            title: l10n?.educationAndDegrees ?? 'Học vấn & Bằng cấp',
            items: doc.education,
          ),
          const SizedBox(height: 16),

          // Experience Timeline
          _buildTimelineBlock(
            icon: Icons.work_outline_rounded,
            title: l10n?.workHistory ?? 'Lịch sử công tác',
            items: doc.experienceTimeline,
          ),

          // Achievements Block (if exists)
          if (doc.achievements.isNotEmpty) ...[
            const SizedBox(height: 16),
            const Divider(color: AppColors.border, height: 1),
            const SizedBox(height: 16),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(5),
                  decoration: const BoxDecoration(
                    color: AppColors.accent,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.emoji_events_outlined,
                    size: 14,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  l10n?.notableAchievements ?? 'Thành tựu nổi bật',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.only(left: 10.0),
              child: Column(
                children: doc.achievements
                    .map(
                      (ach) => Padding(
                        padding: const EdgeInsets.only(bottom: 6.0),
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
                              child: Text(
                                ach,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppColors.textSecondary,
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // Vertical Timeline helper
  Widget _buildTimelineBlock({
    required IconData icon,
    required String title,
    required List<String> items,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: const BoxDecoration(
                color: AppColors.accent,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 15, color: AppColors.primary),
            ),
            const SizedBox(width: 10),
            Text(
              title,
              style: const TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(left: 13.0),
          child: Container(
            padding: const EdgeInsets.only(left: 18.0, top: 8, bottom: 8),
            decoration: const BoxDecoration(
              border: Border(
                left: BorderSide(color: AppColors.border, width: 1.5),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: items
                  .map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(bottom: 8.0),
                      child: Text(
                        item,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                          height: 1.4,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
        ),
      ],
    );
  }

  // Section 4: Xác minh pháp lý & Bảo mật
  Widget _buildVerificationAndPrivacySection(
    BuildContext context,
    doc_conn.DoctorModel doc,
  ) {
    final l10n = AppLocalizations.of(context);
    return _buildSectionCard(
      title: l10n?.verificationAndPrivacy ?? 'Xác thực & Bảo mật',
      icon: Icons.verified_user_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Verified License Details
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.badge_outlined,
                color: AppColors.primary,
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n?.licenseInfo ?? 'Thông tin Giấy phép hành nghề',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      doc.verifiedInfo,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // HIPAA & Security Policy Box
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.accent.withAlpha(100),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.primary.withAlpha(40)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.security_rounded,
                  color: AppColors.primary,
                  size: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n?.securityPolicyTitle ?? 'Quy tắc bảo mật MediTwin',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n?.securityPolicyText ??
                            'Dữ liệu y khoa của bạn là quyền sở hữu cá nhân tuyệt đối. Bác sĩ chỉ có quyền truy cập xem các đơn thuốc, chỉ số sức khỏe hoặc tệp tin y tế cụ thể mà bạn đồng ý chia sẻ qua phòng chat 1-1.',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Helper Section Card Wrapper
  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppConstants.radiusCard),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: AppColors.textPrimary),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────
  // State-driven CTA Buttons Section
  // ─────────────────────────────────────────────
  Widget _buildCTA(
    BuildContext context,
    WidgetRef ref,
    doc_conn.DoctorConnection conn,
    doc_conn.DoctorConnectionNotifier connNotifier,
  ) {
    final l10n = AppLocalizations.of(context);
    switch (conn.state) {
      // ─ ACTIVE: Chat + Manage Permissions ────────
      case doc_conn.DoctorConnectionStatus.active:
        return Column(
          children: [
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: () {
                  context.push(
                    '/chat',
                    extra: {
                      'doctorId': doctorId,
                      'title': doctorName,
                      'isGroup': false,
                    },
                  );
                },
                icon: const Icon(Icons.chat_outlined, size: 18),
                label: Text(l10n?.chatConsultationCTA ?? 'Nhắn tin tư vấn'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.onPrimary,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      AppConstants.radiusButton,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton.icon(
                onPressed: () =>
                    _showConsentSheet(context, ref, connNotifier, isEdit: true),
                icon: const Icon(Icons.tune_rounded, size: 18),
                label: Text(
                  l10n?.managePermissionsTitle ?? 'Quản lý quyền chia sẻ',
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.primary),
                  foregroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      AppConstants.radiusButton,
                    ),
                  ),
                ),
              ),
            ),
          ],
        );

      // ─ REQUESTED: Pending + Cancel ──────────────
      case doc_conn.DoctorConnectionStatus.requested:
        return Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
              decoration: BoxDecoration(
                color: AppColors.warning.withAlpha(25),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.warning.withAlpha(75)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.warning.withAlpha(200),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Text(
                      l10n?.waitingDoctorConfirmation ??
                          'Đang chờ bác sĩ xác nhận…',
                      style: const TextStyle(
                        color: AppColors.warning,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton(
                onPressed: () {
                  connNotifier.cancelRequest(doctorId);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        l10n?.connectionCancelled ?? 'Đã hủy yêu cầu kết nối',
                      ),
                    ),
                  );
                },
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.error),
                  foregroundColor: AppColors.error,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      AppConstants.radiusButton,
                    ),
                  ),
                ),
                child: Text(l10n?.cancelRequestCTA ?? 'Hủy yêu cầu'),
              ),
            ),
          ],
        );

      // ─ BLOCKED: No action ────────────────────────
      case doc_conn.DoctorConnectionStatus.blocked:
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
          decoration: BoxDecoration(
            color: AppColors.border.withAlpha(75),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.block_rounded,
                color: AppColors.textSecondary,
                size: 16,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  l10n?.unavailable ?? 'Không khả dụng',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13.5,
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        );

      // ─ NONE / REJECTED / REVOKED: Connect / Reconnect ──
      case doc_conn.DoctorConnectionStatus.none:
        return SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton(
            onPressed: () =>
                _showConsentSheet(context, ref, connNotifier, isEdit: false),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.onPrimary,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppConstants.radiusButton),
              ),
            ),
            child: Text(l10n?.connectWithDoctorCTA ?? 'Kết nối với bác sĩ'),
          ),
        );

      // ─ REJECTED ──────────────────────────────────
      case doc_conn.DoctorConnectionStatus.rejected:
        return Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
              decoration: BoxDecoration(
                color: AppColors.error.withAlpha(20),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.error.withAlpha(75)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline_rounded,
                    color: AppColors.error,
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      l10n?.connectionRejected ??
                          'Yêu cầu kết nối đã bị từ chối',
                      style: const TextStyle(
                        color: AppColors.error,
                        fontWeight: FontWeight.w600,
                        fontSize: 13.5,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () => _showConsentSheet(
                  context,
                  ref,
                  connNotifier,
                  isEdit: false,
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.onPrimary,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      AppConstants.radiusButton,
                    ),
                  ),
                ),
                child: Text(l10n?.reconnectCTA ?? 'Kết nối lại'),
              ),
            ),
          ],
        );

      // ─ REVOKED ───────────────────────────────────
      case doc_conn.DoctorConnectionStatus.revoked:
        return Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
              decoration: BoxDecoration(
                color: AppColors.border.withAlpha(75),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.info_outline_rounded,
                    color: AppColors.textSecondary,
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      l10n?.connectionDisconnected ?? 'Đã kết thúc kết nối',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                        fontSize: 13.5,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton.icon(
                onPressed: () {
                  context.push(
                    '/chat',
                    extra: {
                      'doctorId': doctorId,
                      'title': doctorName,
                      'isGroup': false,
                    },
                  );
                },
                icon: const Icon(Icons.history_rounded, size: 18),
                label: Text(l10n?.viewChatHistoryCTA ?? 'Xem lịch sử nhắn tin'),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.primary),
                  foregroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      AppConstants.radiusButton,
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
    }
  }

  // ─────────────────────────────────────────────
  // Consent bottom sheet
  // Patient sees and controls 4 permission categories.
  // All start OFF by default on new connection.
  // ─────────────────────────────────────────────
  void _showConsentSheet(
    BuildContext context,
    WidgetRef ref,
    doc_conn.DoctorConnectionNotifier connNotifier, {
    required bool isEdit,
  }) {
    final conn = connNotifier.getConnection(doctorId);
    final l10n = AppLocalizations.of(context);

    bool shareProfile = isEdit ? conn.permissions.shareProfile : false;
    bool shareMedications = isEdit ? conn.permissions.shareMedications : false;
    bool shareAdherence = isEdit ? conn.permissions.shareAdherence : false;
    bool shareMetrics = isEdit ? conn.permissions.shareMetrics : false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppConstants.radiusBottomSheet),
        ),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheet) {
            return Padding(
              padding: EdgeInsets.only(
                left: 24,
                right: 24,
                top: 20,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Slide indicator bar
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
                      isEdit
                          ? (l10n?.managePermissionsTitle ??
                                'Quản lý quyền chia sẻ')
                          : (l10n?.requestConnectionTitle ??
                                'Yêu cầu kết nối & Quyền truy cập'),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l10n?.requestConnectionSubtitle ??
                          'Bạn kiểm soát hoàn toàn những thông tin bác sĩ có thể xem. Bác sĩ không mặc định có quyền truy cập dữ liệu của bạn.',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 20),

                    _consentTile(
                      title:
                          l10n?.shareBasicHealthProfile ??
                          'Hồ sơ sức khỏe cơ bản',
                      subtitle:
                          l10n?.shareBasicHealthProfileSubtitle ??
                          'Họ tên, tuổi, số điện thoại và email.',
                      value: shareProfile,
                      onChanged: (v) => setSheet(() => shareProfile = v),
                    ),
                    const Divider(height: 1, color: AppColors.border),
                    _consentTile(
                      title: l10n?.shareMedicationList ?? 'Thuốc đang sử dụng',
                      subtitle:
                          l10n?.shareMedicationListSubtitle ??
                          'Danh sách thuốc và liều lượng trong tủ thuốc.',
                      value: shareMedications,
                      onChanged: (v) => setSheet(() => shareMedications = v),
                    ),
                    const Divider(height: 1, color: AppColors.border),
                    _consentTile(
                      title:
                          l10n?.shareAdherenceHistory ?? 'Lịch sử uống thuốc',
                      subtitle:
                          l10n?.shareAdherenceHistorySubtitle ??
                          'Lịch báo uống và tỷ lệ tuân thủ thực tế.',
                      value: shareAdherence,
                      onChanged: (v) => setSheet(() => shareAdherence = v),
                    ),
                    const Divider(height: 1, color: AppColors.border),
                    _consentTile(
                      title: l10n?.shareHealthMetrics ?? 'Chỉ số sức khỏe',
                      subtitle:
                          l10n?.shareHealthMetricsSubtitle ??
                          'Chiều cao, cân nặng và chỉ số khối cơ thể (BMI).',
                      value: shareMetrics,
                      onChanged: (v) => setSheet(() => shareMetrics = v),
                    ),

                    const SizedBox(height: 24),

                    if (isEdit) ...[
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () {
                                Navigator.pop(ctx);
                                _confirmRevoke(context, connNotifier);
                              },
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: AppColors.error),
                                foregroundColor: AppColors.error,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                    AppConstants.radiusButton,
                                  ),
                                ),
                              ),
                              child: Text(
                                l10n?.disconnectAction ?? 'Ngắt kết nối',
                              ),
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
                                Navigator.pop(ctx);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      l10n?.permissionsUpdated ??
                                          'Đã cập nhật quyền chia sẻ',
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
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                    AppConstants.radiusButton,
                                  ),
                                ),
                              ),
                              child: Text(l10n?.save ?? 'Lưu'),
                            ),
                          ),
                        ],
                      ),
                    ] else ...[
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          onPressed: () {
                            connNotifier.requestConnection(
                              doctorId,
                              doc_conn.ConnectionPermissions(
                                shareProfile: shareProfile,
                                shareMedications: shareMedications,
                                shareAdherence: shareAdherence,
                                shareMetrics: shareMetrics,
                              ),
                            );
                            Navigator.pop(ctx);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  l10n?.connectionRequestSent ??
                                      'Đã gửi yêu cầu kết nối tới bác sĩ',
                                ),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: AppColors.onPrimary,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                AppConstants.radiusButton,
                              ),
                            ),
                          ),
                          child: Text(
                            l10n?.sendConnectionRequest ??
                                'Gửi yêu cầu kết nối',
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _consentTile({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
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
                    fontSize: 14,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: AppColors.primary,
          ),
        ],
      ),
    );
  }

  void _confirmRevoke(
    BuildContext context,
    doc_conn.DoctorConnectionNotifier connNotifier,
  ) {
    final l10n = AppLocalizations.of(context);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24.0),
        ),
        title: Text(l10n?.confirmDisconnectTitle ?? 'Ngắt kết nối với bác sĩ?'),
        content: Text(
          l10n?.confirmDisconnectContent(doctorName) ??
              'Hành động này sẽ hủy liên kết hoàn toàn với bác sĩ $doctorName. Bác sĩ sẽ không thể xem dữ liệu và kênh chat sẽ đóng.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              l10n?.cancel ?? 'Hủy',
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ),
          TextButton(
            onPressed: () {
              connNotifier.revokeConnection(doctorId);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    l10n?.disconnectedWithDoctor(doctorName) ??
                        'Đã ngắt kết nối với bác sĩ $doctorName',
                  ),
                ),
              );
            },
            child: Text(
              l10n?.disconnectAction ?? 'Ngắt kết nối',
              style: const TextStyle(
                color: AppColors.error,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
