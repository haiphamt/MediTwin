import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../medicine/presentation/providers/medicine_list_provider.dart';
import '../../../medicine/presentation/widgets/medicine_card.dart';
import '../../../medicine/presentation/widgets/prescription_card.dart';
import '../../domain/models/family_member_model.dart';
import '../providers/family_provider.dart';

class SharedMedicineCabinetScreen extends ConsumerStatefulWidget {
  final FamilyMemberModel? member;
  final String familyId;

  const SharedMedicineCabinetScreen({
    super.key,
    this.member,
    required this.familyId,
  });

  @override
  ConsumerState<SharedMedicineCabinetScreen> createState() =>
      _SharedMedicineCabinetScreenState();
}

class _SharedMedicineCabinetScreenState
    extends ConsumerState<SharedMedicineCabinetScreen> {
  Color _parseHexColor(String hex) {
    final buffer = StringBuffer();
    if (hex.length == 6 || hex.length == 7) buffer.write('ff');
    buffer.write(hex.replaceFirst('#', ''));
    return Color(int.parse(buffer.toString(), radix: 16));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final medicineListAsync = ref.watch(medicineListProvider);
    final prescriptionListAsync = ref.watch(prescriptionListProvider);
    final membersAsync = ref.watch(familyMembersProvider(widget.familyId));
    final familyListAsync = ref.watch(familyListProvider);

    // Resolve current family
    final currentFamily = familyListAsync.value?.firstWhere(
      (f) => f.id == widget.familyId,
      orElse: () => null as dynamic,
    );
    final familyName = currentFamily?.name ?? 'Gia đình';

    // Resolve member if specified
    final currentMember = widget.member != null
        ? membersAsync.value?.firstWhere(
            (m) => m.name == widget.member!.name,
            orElse: () => widget.member!,
          ) ?? widget.member!
        : null;

    final avatarColor = currentMember != null
        ? _parseHexColor(currentMember.avatarColorHex)
        : AppColors.primary;

    final pageTitle = currentMember != null
        ? 'Tủ thuốc của ${currentMember.name}'
        : 'Tủ thuốc chung $familyName';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          pageTitle,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        centerTitle: true,
        scrolledUnderElevation: 0,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Column(
        children: [
          Expanded(
            child: RefreshIndicator(
              onRefresh: () =>
                  ref.read(medicineListProvider.notifier).loadMedicines(),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ─── 1. GIÁM SÁT SỨC KHỎE TÍCH HỢP (TỐI GIẢN & HIỆN ĐẠI) ───
                    _buildHealthMonitorCard(
                      context,
                      currentMember: currentMember,
                      familyName: familyName,
                      avatarColor: avatarColor,
                    ),
                    const SizedBox(height: 16),

                    // ─── 2. DANH MỤC THUỐC (ĐƠN THUỐC & OTC) ───
                    medicineListAsync.when(
                      loading: () =>
                          const Center(child: Padding(
                            padding: EdgeInsets.all(32.0),
                            child: CircularProgressIndicator(),
                          )),
                      error: (err, stack) =>
                          const Center(child: Text('Lỗi tải dữ liệu tủ thuốc')),
                      data: (medicines) {
                        return prescriptionListAsync.when(
                          loading: () =>
                              const Center(child: CircularProgressIndicator()),
                          error: (err, stack) => const Center(
                            child: Text('Lỗi tải dữ liệu đơn thuốc'),
                          ),
                          data: (prescriptions) {
                            final targetMeds = currentMember != null
                                ? medicines
                                    .where(
                                      (m) =>
                                          m.ownerName == currentMember.name &&
                                          m.prescriptionId == null,
                                    )
                                    .toList()
                                : medicines
                                    .where((m) => m.prescriptionId == null)
                                    .toList();

                            final targetPrescriptions = currentMember != null
                                ? prescriptions
                                    .where((p) => p.ownerName == currentMember.name)
                                    .toList()
                                : prescriptions;

                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Prescriptions section
                                if (targetPrescriptions.isNotEmpty) ...[
                                  _buildSectionHeader(
                                    title: 'Đơn thuốc',
                                    count: targetPrescriptions.length,
                                    theme: theme,
                                  ),
                                  const SizedBox(height: 10),
                                  ...targetPrescriptions.map(
                                    (p) => Padding(
                                      padding: const EdgeInsets.only(bottom: 12.0),
                                      child: PrescriptionCard(
                                        prescription: p,
                                        isReadOnly: false,
                                        onMedicineTap: (id) => context.push(
                                          '/medicine-detail/$id',
                                          extra: {'isReadOnly': false},
                                        ),
                                        onTap: () => context.push(
                                          '/prescription-detail/${p.id}',
                                          extra: {'isReadOnly': false},
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                ],

                                // OTC Section
                                if (targetMeds.isNotEmpty) ...[
                                  _buildSectionHeader(
                                    title: 'Thuốc không kê đơn',
                                    count: targetMeds.length,
                                    theme: theme,
                                  ),
                                  const SizedBox(height: 10),
                                  ...targetMeds.map(
                                    (med) => Padding(
                                      padding: const EdgeInsets.only(bottom: 12.0),
                                      child: MedicineCard(
                                        medicine: med,
                                        isReadOnly: false,
                                        onTap: () => context.push(
                                          '/medicine-detail/${med.id}',
                                          extra: {'isReadOnly': false},
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 20),
                                ],

                                if (targetMeds.isEmpty &&
                                    targetPrescriptions.isEmpty) ...[
                                  _buildEmptyState(theme),
                                  const SizedBox(height: 20),
                                ],

                                // ─── 3. LỊCH SỬ THUỐC GIA ĐÌNH (THEO QUY TẮC BR-FAM-001) ───
                                _buildFamilyMedicineHistorySection(theme),
                                const SizedBox(height: 32),
                              ],
                            );
                          },
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHealthMonitorCard(
    BuildContext context, {
    required FamilyMemberModel? currentMember,
    required String familyName,
    required Color avatarColor,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border.withAlpha(120)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Member / Family Header
          Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: avatarColor,
                child: Text(
                  currentMember != null
                      ? (currentMember.name.isNotEmpty
                          ? currentMember.name[0].toUpperCase()
                          : 'M')
                      : familyName[0].toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      currentMember != null
                          ? currentMember.name
                          : 'Tủ thuốc chung $familyName',
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      currentMember != null
                          ? 'Vai trò: ${currentMember.role}'
                          : 'Quản lý dùng chung cả nhà',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: 14),

          // Health Adherence Stats Row
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.success.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.verified_rounded, color: AppColors.success, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text(
                              '95% Tuân thủ',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                                color: AppColors.success,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              'Đạt chuẩn y tế',
                              style: TextStyle(fontSize: 10, color: AppColors.textSecondary),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF59E0B).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.local_fire_department_rounded, color: Color(0xFFF59E0B), size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text(
                              '12 Ngày Streak',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                                color: Color(0xFFB45309),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              'Uống đều đặn',
                              style: TextStyle(fontSize: 10, color: AppColors.textSecondary),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // Caregiver Alert Banner (BR-ALT-001: 2 cữ bỏ lỡ liên tiếp)
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.error.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                const Icon(Icons.warning_amber_rounded, color: AppColors.error, size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'Cảnh báo: Bỏ lỡ cữ thuốc',
                        style: TextStyle(
                          color: AppColors.error,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Chưa xác nhận uống cữ trưa nay. Hãy liên hệ hỗ trợ!',
                        style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Đang kích hoạt cuộc gọi cho người thân...')),
                    );
                  },
                  icon: const Icon(Icons.phone, size: 14),
                  label: const Text('Gọi ngay', style: TextStyle(fontSize: 11)),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.error,
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    visualDensity: VisualDensity.compact,
                  ),
                ),
              ],
            ),
          ),

          // Toggle Nhận nhắc nhở định kỳ (BR-ALT-003)
          if (currentMember != null) ...[
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text(
                'Nhận thông báo nhắc cữ thuốc định kỳ',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: AppColors.textPrimary),
              ),
              subtitle: Text(
                'Báo thức khi ${currentMember.name} đến giờ uống thuốc.',
                style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
              ),
              value: currentMember.isRemindersEnabled,
              onChanged: (val) => _toggleReminders(currentMember, val),
              activeThumbColor: AppColors.primary,
              activeTrackColor: AppColors.primary.withAlpha(40),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSectionHeader({
    required String title,
    required int count,
    required ThemeData theme,
  }) {
    return Row(
      children: [
        Flexible(
          child: Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: AppColors.primary.withAlpha(25),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            '$count',
            style: const TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFamilyMedicineHistorySection(ThemeData theme) {
    final historyLogs = [
      {'user': 'Bố', 'action': 'Đã cập nhật tồn kho', 'detail': 'Panadol Extra: 20 ➔ 30 viên (+10)', 'time': 'Hôm qua 18:30'},
      {'user': 'Mẹ', 'action': 'Đã uống 1 cữ', 'detail': 'Amlodipine 5mg (-1 viên)', 'time': 'Hôm nay 08:00'},
      {'user': 'Con gái', 'action': 'Thêm đơn thuốc mới', 'detail': 'Khám nhi khoa BV Nhi Đồng', 'time': '2 ngày trước'},
    ];

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border.withAlpha(120)),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.history_rounded, size: 20, color: AppColors.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Lịch sử thay đổi thuốc gia đình',
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...historyLogs.map((log) => Padding(
                padding: const EdgeInsets.only(bottom: 10.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      margin: const EdgeInsets.only(top: 3),
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Flexible(
                                child: Text(
                                  '${log['user']} • ${log['action']}',
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              Text(
                                log['time']!,
                                style: const TextStyle(color: AppColors.textSecondary, fontSize: 10),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            log['detail']!,
                            style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 24.0),
        child: Column(
          children: [
            Icon(Icons.medication_outlined, size: 48, color: AppColors.textSecondary.withAlpha(80)),
            const SizedBox(height: 12),
            const Text(
              'Chưa có thuốc nào trong tủ thuốc này.',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  void _toggleReminders(FamilyMemberModel member, bool value) async {
    final members = await ref.read(familyMembersProvider(widget.familyId).future);
    final index = members.indexWhere((m) => m.name == member.name);
    if (index != -1) {
      await ref.read(familyRepositoryProvider).updateMember(
        widget.familyId,
        index,
        member.copyWith(isRemindersEnabled: value),
      );
      ref.invalidate(familyMembersProvider(widget.familyId));
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            value
                ? 'Đã bật nhận nhắc nhở uống thuốc của ${member.name}'
                : 'Đã tắt nhận nhắc nhở của ${member.name}',
          ),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }
}
