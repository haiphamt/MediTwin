import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/models/family_model.dart';
import '../../domain/models/family_member_model.dart';
import '../providers/family_provider.dart';
import '../widgets/family_form_dialog.dart';
import '../widgets/family_member_card.dart';

class FamilyDetailScreen extends ConsumerWidget {
  const FamilyDetailScreen({super.key, required this.familyId});
  final String familyId;

  Future<void> _invite(BuildContext context, WidgetRef ref) async {
    final repository = ref.read(familyRepositoryProvider);
    final code = await showFamilyForm<String>(
      context,
      title: 'Mời thành viên',
      fields: [
        (
          label: 'Email tài khoản được mời',
          initial: '',
          type: TextInputType.emailAddress,
        ),
      ],
      submit: (values) => repository.inviteMember(familyId, values.single),
    );
    if (code == null || !context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: const Text('Mã mời gia đình'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SelectableText(
              code,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const Text('Chia sẻ mã với người được mời. Mã hết hạn sau 7 ngày.'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: code));
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Sao chép'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  Future<void> _remove(
    BuildContext context,
    WidgetRef ref,
    FamilyMemberModel member,
  ) async {
    if (!await confirmFamilyAction(
          context,
          'Xóa ${member.name} khỏi gia đình?',
        ) ||
        !context.mounted) {
      return;
    }
    try {
      await ref
          .read(familyRepositoryProvider)
          .removeMember(familyId, member.id);
      if (!context.mounted) return;
      ref.invalidate(familyMembersProvider(familyId));
      ref.invalidate(familyListProvider);
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.toString())));
      }
    }
  }

  Future<void> _setCaregiver(
    BuildContext context,
    WidgetRef ref,
    FamilyMemberModel member,
    bool enabled,
  ) async {
    if (enabled &&
        (!await confirmFamilyAction(
              context,
              'Cho phép ${member.name} xem hồ sơ thuốc của bạn và nhận cảnh '
              'báo khi bạn bỏ lỡ 2 cữ liên tiếp?',
            ) ||
            !context.mounted)) {
      return;
    }
    try {
      await ref
          .read(familyRepositoryProvider)
          .setCaregiver(familyId, member.id, enabled);
      if (!context.mounted) return;
      ref.invalidate(familyMembersProvider(familyId));
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.toString())));
      }
    }
  }

  Future<void> _leave(
    BuildContext context,
    WidgetRef ref,
    FamilyModel family,
  ) async {
    final title = family.canDisband
        ? 'Giải tán nhóm gia đình?'
        : 'Rời nhóm gia đình?';
    if (!await confirmFamilyAction(context, title) || !context.mounted) return;
    try {
      final repository = ref.read(familyRepositoryProvider);
      if (family.canDisband) {
        await repository.deleteFamily(familyId);
      } else {
        await repository.leaveFamily(familyId);
      }
      if (!context.mounted) return;
      ref.invalidate(familyListProvider);
      ref.invalidate(familyMembersProvider(familyId));
      ref.invalidate(familyStockProvider(familyId));
      if (context.canPop()) context.pop();
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.toString())));
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final families = ref.watch(familyListProvider);
    final family = families.value
        ?.where((entry) => entry.id == familyId)
        .firstOrNull;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          family?.name ?? 'Gia đình',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: SafeArea(
        child: families.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => FamilyLoadError(
            error: error,
            retry: () => ref.invalidate(familyListProvider),
          ),
          data: (_) {
            if (family == null) {
              return const Center(child: Text('Không tìm thấy nhóm gia đình.'));
            }
            final members = ref.watch(familyMembersProvider(familyId));
            return members.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => FamilyLoadError(
                error: error,
                retry: () => ref.invalidate(familyMembersProvider(familyId)),
              ),
              data: (items) => RefreshIndicator(
                onRefresh: () async =>
                    ref.refresh(familyMembersProvider(familyId).future),
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(16),
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        FilledButton.icon(
                          icon: const Icon(Icons.medication_outlined),
                          label: const Text('Tủ thuốc chung'),
                          onPressed: () => context.push(
                            '/shared-cabinet?familyId=$familyId',
                          ),
                        ),
                        if (family.canManage)
                          OutlinedButton.icon(
                            onPressed: () => _invite(context, ref),
                            icon: const Icon(Icons.person_add_outlined),
                            label: const Text('Mời thành viên'),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Thành viên (${items.length})',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    for (final member in items)
                      FamilyMemberCard(
                        member: member,
                        onRemove:
                            family.canManage &&
                                !member.isMe &&
                                !member.isCreator
                            ? () => _remove(context, ref, member)
                            : null,
                        onCaregiverChanged: member.isMe
                            ? null
                            : (enabled) =>
                                  _setCaregiver(context, ref, member, enabled),
                      ),
                    TextButton(
                      onPressed: () => _leave(context, ref, family),
                      child: Text(
                        family.canDisband
                            ? 'Giải tán gia đình'
                            : 'Rời gia đình',
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
