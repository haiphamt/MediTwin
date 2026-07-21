import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/shared_widgets/primary_button.dart';
import '../../../../core/shared_widgets/app_text_field.dart';

import '../../domain/models/medicine_model.dart';
import '../providers/medicine_list_provider.dart';

class AddStockBottomSheet extends ConsumerStatefulWidget {
  final MedicineModel medicine;

  const AddStockBottomSheet({
    super.key,
    required this.medicine,
  });

  @override
  ConsumerState<AddStockBottomSheet> createState() => _AddStockBottomSheetState();
}

class _AddStockBottomSheetState extends ConsumerState<AddStockBottomSheet> {
  int _selectedAmount = 0;
  final TextEditingController _customController = TextEditingController();

  @override
  void dispose() {
    _customController.dispose();
    super.dispose();
  }

  void _handleAdd() {
    int amount = _selectedAmount;
    if (_selectedAmount == 0 && _customController.text.isNotEmpty) {
      amount = int.tryParse(_customController.text) ?? 0;
    }

    if (amount > 0) {
      ref.read(medicineListProvider.notifier).updateQuantity(widget.medicine.id, amount);
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'ThÃªm thuá»‘c vÃ o tá»§',
            style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'Nháº­p sá»‘ lÆ°á»£ng ${widget.medicine.name} báº¡n má»›i mua thÃªm.',
            style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              _buildAmountChip(theme, 5),
              const SizedBox(width: 12),
              _buildAmountChip(theme, 10),
              const SizedBox(width: 12),
              _buildAmountChip(theme, 20),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: AppTextField(
                  controller: _customController,
                  label: 'Sá»‘ lÆ°á»£ng khÃ¡c',
                  keyboardType: TextInputType.number,
                  onChanged: (val) {
                    setState(() {
                      _selectedAmount = 0; // clear chip selection
                    });
                  },
                ),
              ),
              const SizedBox(width: 16),
              Text(
                widget.medicine.unit ?? '',
                style: theme.textTheme.titleMedium,
              ),
            ],
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: PrimaryButton(
              text: 'XÃ¡c nháº­n',
              onPressed: _handleAdd,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAmountChip(ThemeData theme, int amount) {
    final isSelected = _selectedAmount == amount;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedAmount = amount;
            _customController.clear();
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? theme.colorScheme.primaryContainer : theme.colorScheme.onSurface.withOpacity(0.04),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? theme.colorScheme.primary : Colors.transparent,
              width: 1.5,
            ),
          ),
          child: Center(
            child: Text(
              '+$amount',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: isSelected ? theme.colorScheme.primary : theme.colorScheme.onSurface,
                fontSize: 16,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
