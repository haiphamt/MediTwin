import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../domain/models/family_model.dart';
import '../providers/family_provider.dart';
import '../widgets/family_form_dialog.dart';

class SharedMedicineCabinetScreen extends ConsumerWidget {
  const SharedMedicineCabinetScreen({super.key, required this.familyId});
  final String familyId;

  static const _decimal = TextInputType.numberWithOptions(
    decimal: true,
    signed: true,
  );

  num _quantity(String value) {
    final quantity = num.tryParse(value.replaceAll(',', '.'));
    if (quantity == null || !quantity.isFinite) {
      throw const FormatException('Vui lòng nhập số lượng hợp lệ.');
    }
    return quantity;
  }

  Future<void> _edit(
    BuildContext context,
    WidgetRef ref, [
    FamilyStockItem? item,
  ]) async {
    final repository = ref.read(familyRepositoryProvider);
    final saved = await showFamilyForm<bool>(
      context,
      title: item == null ? 'Thêm thuốc vào tủ chung' : 'Sửa thông tin thuốc',
      fields: [
        (label: 'Tên thuốc', initial: item?.name ?? '', type: null),
        (label: 'Đơn vị', initial: item?.unit ?? 'viên', type: null),
        if (item == null)
          (label: 'Số lượng ban đầu', initial: '0', type: _decimal),
      ],
      submit: (fields) async {
        if (item == null) {
          await repository.addItem(
            familyId,
            fields[0],
            fields[1],
            _quantity(fields[2]),
          );
        } else {
          await repository.editItem(familyId, item.id, fields[0], fields[1]);
        }
        return true;
      },
    );
    if (saved == true && context.mounted) {
      ref.invalidate(familyStockProvider(familyId));
    }
  }

  Future<void> _adjust(
    BuildContext context,
    WidgetRef ref,
    FamilyStockItem item,
  ) async {
    final repository = ref.read(familyRepositoryProvider);
    final saved = await showFamilyForm<bool>(
      context,
      title: 'Điều chỉnh tồn kho',
      fields: [
        (label: 'Thay đổi số lượng (+ hoặc −)', initial: '', type: _decimal),
      ],
      submit: (values) async {
        await repository.adjustItem(
          familyId,
          item.id,
          _quantity(values.single),
        );
        return true;
      },
    );
    if (saved == true && context.mounted) {
      ref.invalidate(familyStockProvider(familyId));
    }
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    FamilyStockItem item,
  ) async {
    if (!await confirmFamilyAction(
          context,
          'Xóa ${item.name} khỏi tủ chung?',
        ) ||
        !context.mounted) {
      return;
    }
    try {
      await ref.read(familyRepositoryProvider).deleteItem(familyId, item.id);
      if (context.mounted) ref.invalidate(familyStockProvider(familyId));
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.toString())));
      }
    }
  }

  Future<void> _history(
    BuildContext context,
    WidgetRef ref,
    FamilyStockItem item,
  ) async {
    try {
      final rows = await ref
          .read(familyRepositoryProvider)
          .getHistory(familyId, item.id);
      if (!context.mounted) return;
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          scrollable: true,
          title: const Text('Lịch sử tồn kho'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (rows.isEmpty) const Text('Chưa có biến động tồn kho.'),
              for (final row in rows)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    '${row.delta > 0 ? '+' : ''}${row.delta} · ${row.actor}',
                  ),
                  subtitle: Text(
                    '${row.reason}\n${DateFormat('dd/MM/yyyy HH:mm').format(row.createdAt)}',
                  ),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Đóng'),
            ),
          ],
        ),
      );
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
    final items = ref.watch(familyStockProvider(familyId));
    return Scaffold(
      appBar: AppBar(title: const Text('Tủ thuốc chung')),
      body: SafeArea(
        child: items.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => FamilyLoadError(
            error: error,
            retry: () => ref.invalidate(familyStockProvider(familyId)),
          ),
          data: (rows) => RefreshIndicator(
            onRefresh: () async =>
                ref.refresh(familyStockProvider(familyId).future),
            child: ListView(
              padding: const EdgeInsets.all(16),
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: FilledButton.icon(
                    onPressed: () => _edit(context, ref),
                    icon: const Icon(Icons.add),
                    label: const Text('Thêm thuốc'),
                  ),
                ),
                const SizedBox(height: 12),
                if (rows.isEmpty) const Text('Tủ thuốc gia đình trống.'),
                for (final item in rows)
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.medication_outlined),
                      title: Text(
                        item.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        '${NumberFormat('0.###').format(item.quantity)} ${item.unit}',
                      ),
                      trailing: PopupMenuButton<String>(
                        tooltip: 'Thao tác với thuốc',
                        onSelected: (action) => switch (action) {
                          'edit' => _edit(context, ref, item),
                          'adjust' => _adjust(context, ref, item),
                          'history' => _history(context, ref, item),
                          _ => _delete(context, ref, item),
                        },
                        itemBuilder: (_) => const [
                          PopupMenuItem(
                            value: 'edit',
                            child: Text('Sửa thông tin'),
                          ),
                          PopupMenuItem(
                            value: 'adjust',
                            child: Text('Điều chỉnh số lượng'),
                          ),
                          PopupMenuItem(
                            value: 'history',
                            child: Text('Lịch sử tồn kho'),
                          ),
                          PopupMenuItem(
                            value: 'delete',
                            child: Text('Xóa thuốc'),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
