import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/app_localizations.dart';
import '../providers/family_provider.dart';
import '../widgets/family_card.dart';
import '../widgets/family_form_dialog.dart';

class FamilyListScreen extends ConsumerWidget {
  const FamilyListScreen({super.key});

  Future<void> _openForm(
    BuildContext context,
    WidgetRef ref, {
    required bool joining,
  }) async {
    final repository = ref.read(familyRepositoryProvider);
    final familyId = await showFamilyForm<String>(
      context,
      title: joining ? 'Tham gia bằng mã mời' : 'Tạo nhóm gia đình',
      fields: [
        (
          label: joining ? 'Mã mời' : 'Tên nhóm gia đình',
          initial: '',
          type: null,
        ),
      ],
      submit: (values) async => joining
          ? repository.acceptInvitation(values.single)
          : (await repository.createFamily(values.single)).id,
    );
    if (familyId == null || !context.mounted) return;
    ref.invalidate(familyListProvider);
    context.push('/family-detail/$familyId');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final families = ref.watch(familyListProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)?.familyTitle ?? 'Gia đình'),
      ),
      body: SafeArea(
        child: families.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => FamilyLoadError(
            error: error,
            retry: () => ref.invalidate(familyListProvider),
          ),
          data: (items) => RefreshIndicator(
            onRefresh: () async => ref.refresh(familyListProvider.future),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton.icon(
                      onPressed: () => _openForm(context, ref, joining: false),
                      icon: const Icon(Icons.add),
                      label: const Text('Tạo nhóm'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => _openForm(context, ref, joining: true),
                      icon: const Icon(Icons.group_add_outlined),
                      label: const Text('Nhập mã mời'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (items.isEmpty)
                  const Text('Bạn chưa tham gia nhóm gia đình nào.'),
                for (final family in items)
                  FamilyCard(
                    id: family.id,
                    name: family.name,
                    memberCount: family.memberCount,
                    role: family.canManage ? 'Quản lý' : 'Thành viên',
                    onTap: () => context.push('/family-detail/${family.id}'),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
