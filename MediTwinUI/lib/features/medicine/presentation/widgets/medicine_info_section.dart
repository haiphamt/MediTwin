import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/shared_widgets/app_chip.dart';
import '../../../../core/shared_widgets/app_text_field.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/app_validators.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/models/medicine_model.dart';
import '../providers/add_medicine_form_provider.dart';

class MedicineInfoSection extends ConsumerWidget {
  final bool isAddingToPrescription;

  const MedicineInfoSection({super.key, required this.isAddingToPrescription});

  String _getShapeName(BuildContext context, MedicineShape shape) {
    final l10n = AppLocalizations.of(context);
    switch (shape) {
      case MedicineShape.pill:
        return l10n?.shapePill ?? 'Viên nén';
      case MedicineShape.capsule:
        return l10n?.shapeCapsule ?? 'Viên nang';
      case MedicineShape.liquid:
        return l10n?.shapeLiquid ?? 'Dạng lỏng';
      case MedicineShape.other:
        return l10n?.shapeOther ?? 'Khác';
    }
  }

  IconData _getShapeIcon(MedicineShape shape) {
    switch (shape) {
      case MedicineShape.pill:
        return Icons.circle_outlined;
      case MedicineShape.capsule:
        return Icons.medication_liquid_rounded;
      case MedicineShape.liquid:
        return Icons.water_drop_outlined;
      case MedicineShape.other:
        return Icons.more_horiz_rounded;
    }
  }

  Future<void> _pickImage(WidgetRef ref) async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      ref.read(addMedicineFormProvider.notifier).setImage(image);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final formState = ref.watch(addMedicineFormProvider);
    final formNotifier = ref.read(addMedicineFormProvider.notifier);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 16.0, top: 4.0),
          child: Text(
            l10n?.medicineName ?? 'Thông tin thuốc',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ),

        // BR-MED-005: Only OTC self-added medicines can be marked unknown name
        if (formState.selectedType == MedicineType.otc && !isAddingToPrescription)
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            activeColor: AppColors.primary,
            checkColor: Colors.white,
            title: Text(
              l10n?.unknownDrugName ?? 'Tôi không biết tên thuốc',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w500,
              ),
            ),
            controlAffinity: ListTileControlAffinity.leading,
            value: formState.isUnknownName,
            onChanged: (val) {
              formNotifier.toggleUnknownName(val ?? false);
            },
          ),

        AnimatedSize(
          duration: const Duration(milliseconds: 300),
          child: formState.isUnknownName
              ? _buildCustomFields(context, formState, formNotifier)
              : Padding(
                  padding: const EdgeInsets.only(top: 8.0, bottom: 16.0),
                  child: AppTextField(
                    controller: formNotifier.nameController,
                    label: l10n?.medicineName ?? "Tên thuốc",
                    hintText:
                        l10n?.medicineName ?? 'VD: Panadol Extra, Augmentin...',
                    isRequired: true,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    validator: (val) =>
                        AppValidators.required(val, context: context),
                    onChanged: (_) => formNotifier.notifyListeners(),
                  ),
                ),
        ),

        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 1,
              child: AppTextField(
                controller: formNotifier.quantityController,
                label: l10n?.quantity ?? "Số lượng",
                hintText: 'VD: 10, 30...',
                isRequired: true,
                keyboardType: TextInputType.number,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                validator: (val) =>
                    AppValidators.positiveNumber(val, context: context),
                onChanged: (_) => formNotifier.notifyListeners(),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              flex: 1,
              child: AppTextField(
                controller: formNotifier.unitController,
                label: l10n?.unit ?? "Đơn vị",
                hintText: 'VD: Viên, Gói...',
                isRequired: true,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                validator: (val) =>
                    AppValidators.required(val, context: context),
                onChanged: (_) => formNotifier.notifyListeners(),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 1,
              child: AppTextField(
                controller: formNotifier.dosageController,
                label: l10n?.dosage ?? "Liều dùng",
                hintText: '1, 2...',
                isRequired: true,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                autovalidateMode: AutovalidateMode.onUserInteraction,
                validator: (val) =>
                    AppValidators.positiveNumber(val, context: context),
                onChanged: (_) => formNotifier.notifyListeners(),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              flex: 1,
              child: AppTextField(
                controller: formNotifier.frequencyController,
                label: l10n?.frequency ?? "Tần suất",
                hintText: '2 lần/ngày',
                isRequired: true,
                keyboardType: TextInputType.number,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                validator: (val) =>
                    AppValidators.positiveNumber(val, context: context),
                onChanged: (_) => formNotifier.notifyListeners(),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        AppTextField(
          controller: formNotifier.durationController,
          label: l10n?.duration ?? "Thời gian dùng",
          hintText: '5, 7, 10 ngày',
          isRequired: true,
          keyboardType: TextInputType.number,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          validator: (val) =>
              AppValidators.positiveNumber(val, context: context),
          onChanged: (_) => formNotifier.notifyListeners(),
        ),
        const SizedBox(height: 16),
        AppTextField(
          controller: formNotifier.medicineNoteController,
          label: l10n?.notes ?? 'Ghi chú cho thuốc',
          hintText: 'Lời dặn, cách dùng, uống sau ăn...',
          isExpandable: true,
          minHeight: 76,
          maxHeight: 140,
          onChanged: (_) => formNotifier.notifyListeners(),
        ),
      ],
    );
  }

  Widget _buildCustomFields(
    BuildContext context,
    AddMedicineFormState formState,
    AddMedicineFormNotifier formNotifier,
  ) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 8.0, bottom: 8.0),
          child: Text(
            l10n?.drugShape ?? 'Hình dáng',
            style: theme.textTheme.titleSmall?.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Wrap(
          spacing: 8.0,
          runSpacing: 8.0,
          children: MedicineShape.values.map((shape) {
            return AppChoiceChip(
              icon: _getShapeIcon(shape),
              label: _getShapeName(context, shape),
              isSelected: formState.shape == shape,
              onSelected: (selected) {
                if (selected) formNotifier.setShape(shape);
              },
            );
          }).toList(),
        ),
        if (formState.shape == MedicineShape.liquid) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.2),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.water_drop_rounded,
                      size: 20,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Theo dõi hạn sau khi mở nắp (BR-MED-003)',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: formState.openedDate ?? DateTime.now(),
                            firstDate: DateTime.now().subtract(const Duration(days: 365)),
                            lastDate: DateTime.now(),
                          );
                          if (picked != null) {
                            formNotifier.setOpenedDate(picked);
                          }
                        },
                        icon: const Icon(Icons.calendar_today_rounded, size: 16),
                        label: Text(
                          formState.openedDate != null
                              ? 'Mở nắp: ${formState.openedDate!.day}/${formState.openedDate!.month}/${formState.openedDate!.year}'
                              : 'Chọn ngày mở nắp',
                          style: const TextStyle(fontSize: 12),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Text(
                        'Hạn: ${formState.openShelfLifeDays ?? 30} ngày',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 20),

        Padding(
          padding: const EdgeInsets.only(bottom: 8.0),
          child: Text(
            l10n?.drugColor ?? 'Màu sắc',
            style: theme.textTheme.titleSmall?.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Wrap(
          spacing: 12.0,
          runSpacing: 12.0,
          children:
              [
                AppColors.primary,
                AppColors.error,
                AppColors.success,
                AppColors.warning,
                Colors.purple,
                Colors.pink,
                Colors.grey,
                Colors.white,
              ].map((color) {
                final isSelected = formState.color == color;
                return GestureDetector(
                  onTap: () => formNotifier.setColor(color),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected
                            ? theme.colorScheme.primary
                            : Colors.grey.shade300,
                        width: isSelected ? 3.0 : 1.0,
                      ),
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: color.withValues(alpha: 0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ]
                          : null,
                    ),
                    child: isSelected
                        ? Icon(
                            Icons.check,
                            color: color == Colors.white
                                ? Colors.black
                                : Colors.white,
                            size: 24,
                          )
                        : null,
                  ),
                );
              }).toList(),
        ),
        const SizedBox(height: 20),

        Padding(
          padding: const EdgeInsets.only(bottom: 8.0),
          child: Text(
            l10n?.uploadPhoto ?? 'Hình ảnh',
            style: theme.textTheme.titleSmall?.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Consumer(
          builder: (context, ref, _) {
            return InkWell(
              onTap: () => _pickImage(ref),
              borderRadius: BorderRadius.circular(16),
              child: Container(
                height: 140,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border, width: 1),
                ),
                child: formState.imageFile != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: kIsWeb
                            ? Image.network(
                                formState.imageFile!.path,
                                fit: BoxFit.cover,
                                width: double.infinity,
                              )
                            : Image.file(
                                File(formState.imageFile!.path),
                                fit: BoxFit.cover,
                                width: double.infinity,
                              ),
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.add_a_photo_rounded,
                            size: 36,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            l10n?.uploadPhoto ?? 'Thêm ảnh thuốc',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
              ),
            );
          },
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}
