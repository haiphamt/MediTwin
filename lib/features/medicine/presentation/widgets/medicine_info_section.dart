import 'dart:io';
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
      case MedicineShape.pill: return 'ViÃªn nÃ©n';
      case MedicineShape.capsule: return 'ViÃªn nang';
      case MedicineShape.liquid: return 'NÆ°á»›c';
      case MedicineShape.other: return 'KhÃ¡c';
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
            'ThÃ´ng tin thuá»‘c',
            style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
        
        if (!isAddingToPrescription && formState.selectedType == MedicineType.prescription)
          Padding(
            padding: const EdgeInsets.only(bottom: 16.0),
            child: AppTextField(
              controller: formNotifier.prescriptionNameController,
              label: 'TÃªn Ä‘Æ¡n thuá»‘c *',
              autovalidateMode: AutovalidateMode.onUserInteraction,
              validator: (val) => AppValidators.required(val, message: 'Vui lÃ²ng nháº­p tÃªn Ä‘Æ¡n thuá»‘c.'),
              onChanged: (_) => formNotifier.notifyListeners(),
            ),
          ),
          
        if (isAddingToPrescription || formState.selectedType == MedicineType.prescription)
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('TÃ´i khÃ´ng biáº¿t tÃªn thuá»‘c'),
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
                    label: 'TÃªn thuá»‘c *',
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    validator: (val) => AppValidators.required(val, message: 'Vui lÃ²ng nháº­p tÃªn thuá»‘c.'),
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
                label: 'Sá»‘ lÆ°á»£ng *',
                keyboardType: TextInputType.number,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                validator: (val) => AppValidators.positiveNumber(val, name: 'Sá»‘ lÆ°á»£ng'),
                onChanged: (_) => formNotifier.notifyListeners(),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              flex: 1,
              child: AppTextField(
                controller: formNotifier.unitController,
                label: 'ÄÆ¡n vá»‹ (viÃªn, lá»...) *',
                autovalidateMode: AutovalidateMode.onUserInteraction,
                validator: (val) => AppValidators.required(val, message: 'Vui lÃ²ng nháº­p Ä‘Æ¡n vá»‹.'),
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
                label: 'Liá»u dÃ¹ng *',
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                autovalidateMode: AutovalidateMode.onUserInteraction,
                validator: (val) => AppValidators.positiveNumber(val, name: 'Liá»u lÆ°á»£ng'),
                onChanged: (_) => formNotifier.notifyListeners(),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              flex: 1,
              child: AppTextField(
                controller: formNotifier.frequencyController,
                label: 'Táº§n suáº¥t (láº§n/ngÃ y) *',
                autovalidateMode: AutovalidateMode.onUserInteraction,
                validator: (val) => AppValidators.positiveNumber(val, name: 'Táº§n suáº¥t'),
                onChanged: (_) => formNotifier.notifyListeners(),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        
        AppTextField(
          controller: formNotifier.durationController,
          label: 'Thá»i gian dÃ¹ng (sá»‘ ngÃ y) *',
          keyboardType: TextInputType.number,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          validator: (val) => AppValidators.positiveNumber(val, name: 'Thá»i gian dÃ¹ng'),
          onChanged: (_) => formNotifier.notifyListeners(),
        ),
        const SizedBox(height: 16),
        AppTextField(
          controller: formNotifier.medicineNoteController,
          label: 'Ghi chÃº cho thuá»‘c',
          hintText: 'VÃ­ dá»¥: Thuá»‘c gÃ¢y buá»“n ngá»§...',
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
        Text('HÃ¬nh dÃ¡ng', style: theme.textTheme.bodyMedium),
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
        
        Text('MÃ u sáº¯c', style: theme.textTheme.bodyMedium),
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
                    BoxShadow(color: color.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 2))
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
        
        Text('HÃ¬nh áº£nh', style: theme.textTheme.bodyMedium),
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
                  color: theme.colorScheme.onSurface.withOpacity(0.04),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: formState.imageFile != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.file(File(formState.imageFile!.path), fit: BoxFit.cover, width: double.infinity),
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_a_photo_rounded, size: 40, color: theme.colorScheme.primary),
                          const SizedBox(height: 12),
                          Text(
                            'ThÃªm áº£nh thuá»‘c',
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
