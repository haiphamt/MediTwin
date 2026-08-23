import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/shared_widgets/app_chip.dart';
import '../../../../core/shared_widgets/app_text_field.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/app_validators.dart';
import '../../domain/models/medicine_model.dart';
import '../providers/add_medicine_form_provider.dart';

class MedicineInfoSection extends ConsumerWidget {
  final bool isAddingToPrescription;
  
  const MedicineInfoSection({
    super.key,
    required this.isAddingToPrescription,
  });

  String _getShapeName(MedicineShape shape) {
    switch (shape) {
      case MedicineShape.pill: return 'Viên nén';
      case MedicineShape.capsule: return 'Viên nang';
      case MedicineShape.liquid: return 'Nước';
      case MedicineShape.other: return 'Khác';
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
    final formState = ref.watch(addMedicineFormProvider);
    final formNotifier = ref.read(addMedicineFormProvider.notifier);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 16.0, top: 8.0),
          child: Text(
            'Thông tin thuốc',
            style: theme.textTheme.titleLarge,
          ),
        ),
        
        if (!isAddingToPrescription && formState.selectedType == MedicineType.prescription)
          Padding(
            padding: const EdgeInsets.only(bottom: 16.0),
            child: AppTextField(
              controller: formNotifier.prescriptionNameController,
              label: 'Tên đơn thuốc *',
              floatingLabel: true,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              validator: (val) => AppValidators.required(val, message: 'Vui lòng nhập tên đơn thuốc.'),
              onChanged: (_) => formNotifier.notifyListeners(),
            ),
          ),
          
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Tôi không biết tên thuốc'),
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
                    label: 'Tên thuốc *',
                    floatingLabel: true,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    validator: (val) => AppValidators.required(val, message: 'Vui lòng nhập tên thuốc.'),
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
                label: 'Số lượng *',
                floatingLabel: true,
                keyboardType: TextInputType.number,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                validator: (val) => AppValidators.positiveNumber(val, name: 'Số lượng'),
                onChanged: (_) => formNotifier.notifyListeners(),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              flex: 1,
              child: AppTextField(
                controller: formNotifier.unitController,
                label: 'Đơn vị (viên, lọ...) *',
                floatingLabel: true,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                validator: (val) => AppValidators.required(val, message: 'Vui lòng nhập đơn vị.'),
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
                label: 'Liều dùng *',
                floatingLabel: true,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                autovalidateMode: AutovalidateMode.onUserInteraction,
                validator: (val) => AppValidators.positiveNumber(val, name: 'Liều lượng'),
                onChanged: (_) => formNotifier.notifyListeners(),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              flex: 1,
              child: AppTextField(
                controller: formNotifier.frequencyController,
                label: 'Tần suất (lần/ngày) *',
                floatingLabel: true,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                validator: (val) => AppValidators.positiveNumber(val, name: 'Tần suất'),
                onChanged: (_) => formNotifier.notifyListeners(),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        
        AppTextField(
          controller: formNotifier.durationController,
          label: 'Thời gian dùng (số ngày) *',
          floatingLabel: true,
          keyboardType: TextInputType.number,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          validator: (val) => AppValidators.positiveNumber(val, name: 'Thời gian dùng'),
          onChanged: (_) => formNotifier.notifyListeners(),
        ),
        const SizedBox(height: 16),
        AppTextField(
          controller: formNotifier.medicineNoteController,
          label: 'Ghi chú cho thuốc',
          floatingLabel: true,
          hintText: 'Ví dụ: Thuốc gây buồn ngủ...',
          maxLines: 3,
          onChanged: (_) => formNotifier.notifyListeners(),
        ),
      ],
    );
  }

  Widget _buildCustomFields(BuildContext context, AddMedicineFormState formState, AddMedicineFormNotifier formNotifier) {
    final theme = Theme.of(context);
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Hình dáng', style: theme.textTheme.bodyMedium),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8.0,
          runSpacing: 8.0,
          children: MedicineShape.values.map((shape) {
            return AppFilterChip(
              label: _getShapeName(shape),
              isSelected: formState.shape == shape,
              onSelected: (selected) {
                if (selected) formNotifier.setShape(shape);
              },
            );
          }).toList(),
        ),
        const SizedBox(height: 24),
        
        Text('Màu sắc', style: theme.textTheme.bodyMedium),
        const SizedBox(height: 16),
        Wrap(
          spacing: 16.0,
          runSpacing: 16.0,
          children: [
            AppColors.primary, AppColors.error, AppColors.success, AppColors.warning,
            Colors.purple, Colors.pink, Colors.grey, Colors.white,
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
                    color: isSelected ? theme.colorScheme.primary : Colors.grey.shade300,
                    width: isSelected ? 3.0 : 1.0,
                  ),
                  boxShadow: isSelected ? [
                    BoxShadow(color: color.withValues(alpha: 0.3), blurRadius: 8, offset: const Offset(0, 2))
                  ] : null,
                ),
                child: isSelected 
                    ? Icon(Icons.check, color: color == Colors.white ? Colors.black : Colors.white, size: 24)
                    : null,
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 24),
        
        Text('Hình ảnh', style: theme.textTheme.bodyMedium),
        const SizedBox(height: 12),
        Consumer(
          builder: (context, ref, _) {
            return InkWell(
              onTap: () => _pickImage(ref),
              borderRadius: BorderRadius.circular(16),
              child: Container(
                height: 140,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.04),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: formState.imageFile != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: kIsWeb
                            ? Image.network(formState.imageFile!.path, fit: BoxFit.cover, width: double.infinity)
                            : Image.file(File(formState.imageFile!.path), fit: BoxFit.cover, width: double.infinity),
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_a_photo_rounded, size: 40, color: theme.colorScheme.primary),
                          const SizedBox(height: 12),
                          Text(
                            'Thêm ảnh thuốc',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
              ),
            );
          }
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}
