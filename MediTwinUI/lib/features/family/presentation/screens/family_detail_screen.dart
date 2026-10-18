import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/shared_widgets/app_text_field.dart';
import '../../../../core/shared_widgets/app_chip.dart';
import '../widgets/family_member_card.dart';
import '../widgets/permission_bottom_sheet.dart';
import '../../domain/models/family_model.dart';
import '../../domain/models/family_member_model.dart';
import '../providers/family_provider.dart';

class FamilyDetailScreen extends ConsumerStatefulWidget {
  final String familyId;

  const FamilyDetailScreen({super.key, required this.familyId});

  @override
  ConsumerState<FamilyDetailScreen> createState() => _FamilyDetailScreenState();
}

class _FamilyDetailScreenState extends ConsumerState<FamilyDetailScreen> {
  Color _parseHexColor(String hex) {
    final buffer = StringBuffer();
    if (hex.length == 6 || hex.length == 7) buffer.write('ff');
    buffer.write(hex.replaceFirst('#', ''));
    return Color(int.parse(buffer.toString(), radix: 16));
  }

  @override
  Widget build(BuildContext context) {
    final familyListAsync = ref.watch(familyListProvider);
    final membersAsync = ref.watch(familyMembersProvider(widget.familyId));

    return familyListAsync.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (err, stack) =>
          const Scaffold(body: Center(child: Text('Lỗi tải dữ liệu gia đình'))),
      data: (families) {
        final family = families.firstWhere(
          (f) => f.id == widget.familyId,
          orElse: () => FamilyModel(
            id: widget.familyId,
            name: 'Gia đình',
            memberCount: 0,
            role: 'Member',
          ),
        );
        final isOwner =
            family.role.toLowerCase() == 'owner' ||
            family.role.toLowerCase() == 'quản lý';

        return membersAsync.when(
          loading: () =>
              const Scaffold(body: Center(child: CircularProgressIndicator())),
          error: (err, stack) =>
              const Scaffold(body: Center(child: Text('Lỗi tải thành viên'))),
          data: (members) {
            final memberCount = members.length;

            return Scaffold(
              appBar: AppBar(
                title: Text(family.name),
                centerTitle: true,
                scrolledUnderElevation: 0,
                elevation: 0,
                actions: [
                  IconButton(
                    icon: Icon(
                      isOwner
                          ? Icons.delete_outline_rounded
                          : Icons.logout_rounded,
                      color: Colors.red,
                    ),
                    tooltip: isOwner ? 'Giải tán gia đình' : 'Rời gia đình',
                    onPressed: () =>
                        _showDeleteConfirmDialog(family.name, isOwner),
                  ),
                  const SizedBox(width: 8),
                ],
              ),
              body: SingleChildScrollView(
                padding: const EdgeInsets.only(
                  left: 20,
                  right: 20,
                  bottom: 40,
                  top: 8,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildOverviewCard(family.name, family.role, memberCount),
                    const SizedBox(height: 20),
                    _buildMembersHeader(isOwner),
                    const SizedBox(height: 12),
                    _buildMembersList(isOwner, members),
                    const SizedBox(height: 20),
                    _buildSectionHeader('Chia sẻ của bạn'),
                    const SizedBox(height: 12),
                    _buildPrivacyCard(members),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showDeleteConfirmDialog(String familyName, bool isOwner) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.warning_amber_rounded,
                  color: Colors.red.shade600,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                isOwner ? 'Giải tán nhóm' : 'Rời nhóm',
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ],
          ),
          content: Text(
            isOwner
                ? 'Bạn có chắc chắn muốn giải tán "$familyName"? Hành động này không thể hoàn tác và toàn bộ dữ liệu chia sẻ sẽ bị xóa.'
                : 'Bạn có chắc chắn muốn rời khỏi "$familyName"? Bạn sẽ không thể xem tủ thuốc hay dữ liệu chia sẻ nữa.',
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 14,
              height: 1.4,
            ),
          ),
          actionsPadding: const EdgeInsets.only(
            left: 20,
            right: 20,
            bottom: 20,
          ),
          actions: [
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.border),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: const Text(
                      'Hủy',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () async {
                      Navigator.pop(context); // Close dialog

                      if (isOwner) {
                        await ref
                            .read(familyRepositoryProvider)
                            .deleteFamily(widget.familyId);
                        ref.invalidate(familyListProvider);
                      }

                      if (mounted) {
                        context.pop(); // Go back from detail screen
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              isOwner
                                  ? 'Đã giải tán nhóm thành công'
                                  : 'Đã rời khỏi nhóm thành công',
                            ),
                            backgroundColor: AppColors.success,
                          ),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red.shade600,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: Text(
                      isOwner ? 'Giải tán' : 'Rời nhóm',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  void _showAddMemberDialog() {
    final nameController = TextEditingController();
    String selectedRole = 'Thành viên';

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: AppColors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppConstants.radiusCard),
              ),
              title: const Text(
                'Thêm thành viên',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppTextField(
                      controller: nameController,
                      label: 'Tên thành viên',
                      isRequired: true,
                      hintText: 'VD: Nguyễn Văn A...',
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Vai trò',
                      style: AppTypography.textTheme.titleSmall?.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: AppChoiceChip(
                            icon: Icons.person_rounded,
                            label: 'Thành viên',
                            isSelected: selectedRole == 'Thành viên',
                            onSelected: (selected) {
                              if (selected) {
                                setDialogState(
                                  () => selectedRole = 'Thành viên',
                                );
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: AppChoiceChip(
                            icon: Icons.admin_panel_settings_rounded,
                            label: 'Quản lý',
                            isSelected: selectedRole == 'Quản lý',
                            onSelected: (selected) {
                              if (selected) {
                                setDialogState(() => selectedRole = 'Quản lý');
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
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
                  onPressed: () async {
                    final name = nameController.text.trim();
                    if (name.isNotEmpty) {
                      final randomColors = [
                        '#2196F3',
                        '#E91E63',
                        '#4CAF50',
                        '#FF9800',
                        '#9C27B0',
                        '#00BCD4',
                      ];
                      final colorHex =
                          randomColors[name.length % randomColors.length];

                      Navigator.pop(context); // Close dialog

                      await ref
                          .read(familyRepositoryProvider)
                          .addMember(
                            widget.familyId,
                            FamilyMemberModel(
                              name: name,
                              role: selectedRole,
                              avatarColorHex: colorHex,
                              isMe: false,
                            ),
                          );
                      ref.invalidate(familyMembersProvider(widget.familyId));
                      ref.invalidate(familyListProvider);

                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Đã thêm $name vào gia đình')),
                        );
                      }
                    }
                  },
                  child: const Text(
                    'Thêm',
                    style: TextStyle(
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

  void _showEditMemberDialog(FamilyMemberModel member, int index) {
    final nameController = TextEditingController(text: member.name);
    String selectedRole = member.role;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: AppColors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppConstants.radiusCard),
              ),
              title: const Text(
                'Sửa thành viên',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppTextField(
                      controller: nameController,
                      label: 'Tên thành viên',
                      isRequired: true,
                      hintText: 'VD: Nguyễn Văn A...',
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Vai trò',
                      style: AppTypography.textTheme.titleSmall?.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: AppChoiceChip(
                            icon: Icons.person_rounded,
                            label: 'Thành viên',
                            isSelected: selectedRole == 'Thành viên',
                            onSelected: (selected) {
                              if (selected) {
                                setDialogState(
                                  () => selectedRole = 'Thành viên',
                                );
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: AppChoiceChip(
                            icon: Icons.admin_panel_settings_rounded,
                            label: 'Quản lý',
                            isSelected: selectedRole == 'Quản lý',
                            onSelected: (selected) {
                              if (selected) {
                                setDialogState(() => selectedRole = 'Quản lý');
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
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
                  onPressed: () async {
                    final name = nameController.text.trim();
                    if (name.isNotEmpty) {
                      Navigator.pop(context); // Close dialog

                      await ref
                          .read(familyRepositoryProvider)
                          .updateMember(
                            widget.familyId,
                            index,
                            member.copyWith(name: name, role: selectedRole),
                          );
                      ref.invalidate(familyMembersProvider(widget.familyId));

                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Đã cập nhật thông tin thành viên'),
                          ),
                        );
                      }
                    }
                  },
                  child: const Text(
                    'Lưu',
                    style: TextStyle(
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

  void _showMemberOptionsBottomSheet(FamilyMemberModel member, int index) {
    bool canViewMedicine = member.canViewMedicine;
    bool canViewLabs = member.canViewLabs;
    final avatarColor = _parseHexColor(member.avatarColorHex);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return SafeArea(
              child: Padding(
                padding: EdgeInsets.only(
                  left: 20,
                  right: 20,
                  top: 12,
                  bottom: MediaQuery.of(context).viewInsets.bottom + 20,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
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
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 22,
                            backgroundColor: avatarColor,
                            child: Text(
                              member.name.isNotEmpty
                                  ? member.name[0].toUpperCase()
                                  : 'M',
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
                                  member.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  member.role,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.edit_outlined,
                              color: AppColors.primary,
                              size: 22,
                            ),
                            tooltip: 'Chỉnh sửa',
                            onPressed: () {
                              Navigator.pop(context);
                              _showEditMemberDialog(member, index);
                            },
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.delete_outline_rounded,
                              color: Colors.red,
                              size: 22,
                            ),
                            tooltip: 'Xóa thành viên',
                            onPressed: () {
                              Navigator.pop(context);
                              _showDeleteMemberConfirmDialog(member, index);
                            },
                          ),
                        ],
                      ),
                      const Divider(
                        height: 24,
                        thickness: 1,
                        color: AppColors.border,
                      ),
                      const Text(
                        'Phân quyền truy cập',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Material(
                        color: Colors.transparent,
                        child: Column(
                          children: [
                            SwitchListTile(
                              contentPadding: EdgeInsets.zero,
                              title: const Text(
                                'Xem Tủ thuốc & Đơn thuốc',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              subtitle: const Text(
                                'Cho phép thành viên này xem các loại thuốc bạn đang dùng',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              value: canViewMedicine,
                              onChanged: (val) {
                                setSheetState(() => canViewMedicine = val);
                              },
                              activeThumbColor: AppColors.primary,
                              activeTrackColor: AppColors.primary.withAlpha(40),
                            ),
                            SwitchListTile(
                              contentPadding: EdgeInsets.zero,
                              title: const Text(
                                'Xem Kết quả xét nghiệm',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              subtitle: const Text(
                                'Cho phép thành viên này xem hồ sơ xét nghiệm của bạn',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              value: canViewLabs,
                              onChanged: (val) {
                                setSheetState(() => canViewLabs = val);
                              },
                              activeThumbColor: AppColors.primary,
                              activeTrackColor: AppColors.primary.withAlpha(40),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          onPressed: () async {
                            Navigator.pop(context); // Close bottom sheet

                            await ref
                                .read(familyRepositoryProvider)
                                .updateMember(
                                  widget.familyId,
                                  index,
                                  member.copyWith(
                                    canViewMedicine: canViewMedicine,
                                    canViewLabs: canViewLabs,
                                  ),
                                );
                            ref.invalidate(
                              familyMembersProvider(widget.familyId),
                            );

                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Đã cập nhật quyền truy cập thành viên',
                                  ),
                                ),
                              );
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            elevation: 0,
                          ),
                          child: const Text(
                            'Lưu thay đổi',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                        ),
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

  void _showDeleteMemberConfirmDialog(FamilyMemberModel member, int index) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            'Xóa thành viên',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: Text(
            'Bạn có chắc chắn muốn xóa ${member.name} khỏi gia đình này không?',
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
              onPressed: () async {
                Navigator.pop(context); // Close dialog

                await ref
                    .read(familyRepositoryProvider)
                    .removeMember(widget.familyId, index);
                ref.invalidate(familyMembersProvider(widget.familyId));
                ref.invalidate(familyListProvider);

                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Đã xóa ${member.name} khỏi gia đình'),
                    ),
                  );
                }
              },
              child: const Text(
                'Xóa',
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildOverviewCard(String familyName, String role, int memberCount) {
    final isOwner =
        role.toLowerCase() == 'owner' || role.toLowerCase() == 'quản lý';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border.withAlpha(120)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(8),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.primary, AppColors.primary.withAlpha(180)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              familyName.isNotEmpty ? familyName[0].toUpperCase() : 'G',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  familyName,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$memberCount thành viên',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: isOwner
                  ? AppColors.primary.withAlpha(20)
                  : AppColors.border.withAlpha(150),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              isOwner ? 'Quản lý' : 'Thành viên',
              style: TextStyle(
                color: isOwner ? AppColors.primary : AppColors.textSecondary,
                fontWeight: FontWeight.bold,
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildMembersHeader(bool isOwner) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _buildSectionHeader('Thành viên'),
        if (isOwner)
          IconButton(
            icon: const Icon(
              Icons.person_add_alt_1_outlined,
              color: AppColors.primary,
              size: 20,
            ),
            onPressed: _showAddMemberDialog,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
      ],
    );
  }

  Widget _buildMembersList(bool isOwner, List<FamilyMemberModel> members) {
    return Column(
      children: List.generate(members.length, (index) {
        final member = members[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12.0),
          child: FamilyMemberCard(
            member: member,
            onMoreTap: () {
              if (isOwner && !member.isMe) {
                _showMemberOptionsBottomSheet(member, index);
              } else {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: AppColors.surface,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(20),
                    ),
                  ),
                  builder: (context) => PermissionBottomSheet(member: member),
                );
              }
            },
            onViewCabinetTap: member.hasSharedMedicine
                ? () {
                    context.push(
                      '/shared-cabinet?familyId=${widget.familyId}',
                      extra: member,
                    );
                  }
                : null,
          ),
        );
      }),
    );
  }

  Widget _buildPrivacyCard(List<FamilyMemberModel> members) {
    final meIndex = members.indexWhere((m) => m.isMe);
    if (meIndex == -1) return const SizedBox.shrink();
    final me = members[meIndex];

    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: AppColors.border.withAlpha(120)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          SwitchListTile(
            title: const Text(
              'Tủ thuốc & Đơn thuốc',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
                color: AppColors.textPrimary,
              ),
            ),
            subtitle: const Text(
              'Cho phép xem thuốc bạn đang dùng',
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
            value: me.canViewMedicine,
            onChanged: (val) async {
              await ref
                  .read(familyRepositoryProvider)
                  .updateMember(
                    widget.familyId,
                    meIndex,
                    me.copyWith(canViewMedicine: val),
                  );
              ref.invalidate(familyMembersProvider(widget.familyId));
            },
            activeThumbColor: AppColors.primary,
            activeTrackColor: AppColors.primary.withAlpha(40),
            inactiveThumbColor: AppColors.textSecondary.withAlpha(150),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 4,
            ),
          ),
          Divider(
            height: 1,
            color: AppColors.border.withAlpha(100),
            indent: 16,
            endIndent: 16,
          ),
          SwitchListTile(
            title: const Text(
              'Kết quả xét nghiệm',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
                color: AppColors.textPrimary,
              ),
            ),
            subtitle: const Text(
              'Cho phép xem hồ sơ xét nghiệm',
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
            value: me.canViewLabs,
            onChanged: (val) async {
              await ref
                  .read(familyRepositoryProvider)
                  .updateMember(
                    widget.familyId,
                    meIndex,
                    me.copyWith(canViewLabs: val),
                  );
              ref.invalidate(familyMembersProvider(widget.familyId));
            },
            activeThumbColor: AppColors.primary,
            activeTrackColor: AppColors.primary.withAlpha(40),
            inactiveThumbColor: AppColors.textSecondary.withAlpha(150),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 4,
            ),
          ),
        ],
      ),
    );
  }
}
