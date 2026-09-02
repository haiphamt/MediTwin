import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../medicine/presentation/providers/medicine_list_provider.dart';
import '../../../medicine/presentation/widgets/medicine_card.dart';
import '../../../medicine/presentation/widgets/prescription_card.dart';
import '../../../home/presentation/providers/notification_provider.dart';
import '../../domain/models/family_member_model.dart';
import '../providers/family_provider.dart';

class SharedMedicineCabinetScreen extends ConsumerStatefulWidget {
  final FamilyMemberModel member;
  final String familyId;

  const SharedMedicineCabinetScreen({
    super.key,
    required this.member,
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
    final avatarColor = _parseHexColor(widget.member.avatarColorHex);

    final medicineListAsync = ref.watch(medicineListProvider);
    final prescriptionListAsync = ref.watch(prescriptionListProvider);
    final membersAsync = ref.watch(familyMembersProvider(widget.familyId));

    // Resolve the current state of this member from the provider to keep it reactive
    final currentMember =
        membersAsync.value?.firstWhere(
          (m) => m.name == widget.member.name,
          orElse: () => widget.member,
        ) ??
        widget.member;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Tủ thuốc của ${currentMember.name}'),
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
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Member Info & Reminders Option
                    Material(
                      color: AppColors.surface,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: BorderSide(
                          color: AppColors.border.withAlpha(120),
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  radius: 24,
                                  backgroundColor: avatarColor,
                                  child: Text(
                                    currentMember.name.isNotEmpty
                                        ? currentMember.name[0].toUpperCase()
                                        : 'M',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        currentMember.name,
                                        style: const TextStyle(
                                          color: AppColors.textPrimary,
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        currentMember.role,
                                        style: const TextStyle(
                                          color: AppColors.textSecondary,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const Divider(
                              height: 24,
                              thickness: 1,
                              color: AppColors.border,
                            ),

                            // Toggle Reminders
                            SwitchListTile(
                              contentPadding: EdgeInsets.zero,
                              title: const Text(
                                'Nhận nhắc nhở uống thuốc',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              subtitle: Text(
                                'Nhận thông báo khi ${currentMember.name} đến giờ hoặc quên uống thuốc.',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              value: currentMember.isRemindersEnabled,
                              onChanged: (val) =>
                                  _toggleReminders(currentMember, val),
                              activeThumbColor: AppColors.primary,
                              activeTrackColor: AppColors.primary.withAlpha(40),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Medicines and Prescriptions list
                    medicineListAsync.when(
                      loading: () =>
                          const Center(child: CircularProgressIndicator()),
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
                            // Filter medicines and prescriptions for this specific member name
                            final memberMeds = medicines
                                .where(
                                  (m) =>
                                      m.ownerName == currentMember.name &&
                                      m.prescriptionId == null,
                                )
                                .toList();
                            final memberPrescriptions = prescriptions
                                .where((p) => p.ownerName == currentMember.name)
                                .toList();

                            if (memberMeds.isEmpty &&
                                memberPrescriptions.isEmpty) {
                              return _buildEmptyState(theme);
                            }

                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Prescriptions section
                                if (memberPrescriptions.isNotEmpty) ...[
                                  Row(
                                    children: [
                                      Text(
                                        'Đơn thuốc',
                                        style: theme.textTheme.titleLarge
                                            ?.copyWith(
                                              fontWeight: FontWeight.bold,
                                              color: AppColors.textPrimary,
                                            ),
                                      ),
                                      const SizedBox(width: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.primary.withAlpha(
                                            25,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        child: Text(
                                          '${memberPrescriptions.length}',
                                          style: theme.textTheme.bodyMedium
                                              ?.copyWith(
                                                color: AppColors.primary,
                                                fontWeight: FontWeight.bold,
                                              ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  ...memberPrescriptions.map(
                                    (p) => Padding(
                                      padding: const EdgeInsets.only(
                                        bottom: 12.0,
                                      ),
                                      child: PrescriptionCard(
                                        prescription: p,
                                        isReadOnly: true,
                                        onMedicineTap: (id) => context.push(
                                          '/medicine-detail/$id',
                                          extra: {'isReadOnly': true},
                                        ),
                                        onTap: () => context.push(
                                          '/prescription-detail/${p.id}',
                                          extra: {'isReadOnly': true},
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                ],

                                // OTC Section
                                if (memberMeds.isNotEmpty) ...[
                                  Row(
                                    children: [
                                      Text(
                                        'Thuốc không kê đơn',
                                        style: theme.textTheme.titleLarge
                                            ?.copyWith(
                                              fontWeight: FontWeight.bold,
                                              color: AppColors.textPrimary,
                                            ),
                                      ),
                                      const SizedBox(width: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.primary.withAlpha(
                                            25,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        child: Text(
                                          '${memberMeds.length}',
                                          style: theme.textTheme.bodyMedium
                                              ?.copyWith(
                                                color: AppColors.primary,
                                                fontWeight: FontWeight.bold,
                                              ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  ...memberMeds.map(
                                    (m) => Padding(
                                      padding: const EdgeInsets.only(
                                        bottom: 12.0,
                                      ),
                                      child: MedicineCard(
                                        medicine: m,
                                        isReadOnly: true,
                                        onTap: () => context.push(
                                          '/medicine-detail/${m.id}',
                                          extra: {'isReadOnly': true},
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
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

  void _toggleReminders(FamilyMemberModel member, bool val) async {
    final membersAsync = ref.read(familyMembersProvider(widget.familyId));
    if (membersAsync.value != null) {
      final index = membersAsync.value!.indexWhere(
        (m) => m.name == member.name,
      );
      if (index != -1) {
        // Save reminder enable state in mock repo
        await ref
            .read(familyRepositoryProvider)
            .updateMember(
              widget.familyId,
              index,
              member.copyWith(isRemindersEnabled: val),
            );
        ref.invalidate(familyMembersProvider(widget.familyId));

        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              val
                  ? 'Đã bật nhận nhắc nhở từ ${member.name}'
                  : 'Đã tắt nhận nhắc nhở từ ${member.name}',
            ),
            backgroundColor: val ? AppColors.success : AppColors.textSecondary,
            duration: const Duration(seconds: 2),
          ),
        );

        // Simulating constraint 4: triggers a push alert from A's cabinet after a small delay
        if (val) {
          Future.delayed(const Duration(seconds: 3), () {
            ref
                .read(notificationProvider.notifier)
                .addNotification(
                  AppNotification(
                    id: 'notif_shared_${DateTime.now().millisecondsSinceEpoch}',
                    title: 'Nhắc thuốc từ ${member.name}',
                    body:
                        'Đến giờ uống Esomeprazole 40mg (1 viên) của ${member.name}. Hãy hỗ trợ nhắc nhở nếu cần nhé!',
                    time: DateTime.now(),
                    icon: Icons.medication_outlined,
                    color: AppColors.primary,
                    routePath: '/family',
                  ),
                );
          });
        }
      }
    }
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 40.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.medication_rounded,
              size: 64,
              color: AppColors.textSecondary.withAlpha(80),
            ),
            const SizedBox(height: 16),
            const Text(
              'Tủ thuốc trống',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Thành viên này chưa thêm thuốc cá nhân nào.',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
