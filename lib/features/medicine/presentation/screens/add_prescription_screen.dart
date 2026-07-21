import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:mediadmin/core/shared_widgets/primary_button.dart';
import 'package:mediadmin/features/medicine/domain/models/medicine_model.dart';
import 'package:mediadmin/features/medicine/domain/models/prescription_model.dart';

class AddPrescriptionScreen extends StatefulWidget {
  const AddPrescriptionScreen({super.key});

  @override
  State<AddPrescriptionScreen> createState() => _AddPrescriptionScreenState();
}

class _AddPrescriptionScreenState extends State<AddPrescriptionScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _prescriptionNameController = TextEditingController();
  final TextEditingController _doctorNameController = TextEditingController();
  final TextEditingController _diagnosisController = TextEditingController();
  DateTime _date = DateTime.now();

  final List<MedicineModel> _medicines = [];
  final DateFormat _dateFormat = DateFormat('dd/MM/yyyy');

  @override
  void dispose() {
    _prescriptionNameController.dispose();
    _doctorNameController.dispose();
    _diagnosisController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null && picked != _date) {
      setState(() {
        _date = picked;
      });
    }
  }

  Future<void> _addMedicine() async {
    final result = await context.push<MedicineModel>('/add-medicine', extra: true);
    if (result != null) {
      setState(() {
        _medicines.add(result);
      });
    }
  }

  void _removeMedicine(int index) {
    setState(() {
      _medicines.removeAt(index);
    });
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    if (_medicines.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lÃ²ng thÃªm Ã­t nháº¥t má»™t loáº¡i thuá»‘c vÃ o Ä‘Æ¡n')),
      );
      return;
    }

    final String id = DateTime.now().millisecondsSinceEpoch.toString();
    final prescription = PrescriptionModel(
      id: id,
      doctorName: _doctorNameController.text.trim(),
      date: _date,
      diagnosis: _diagnosisController.text.trim(),
      medicines: _medicines,
    );

    // TODO: Save to repository

    // print('Saved prescription: ${prescription.id} with ${_medicines.length} medicines');
    context.pop();
  }

  InputDecoration _filledDecoration(String label) {
    final theme = Theme.of(context);
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: theme.colorScheme.onSurface.withOpacity(0.04),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        title: const Text('ThÃªm Ä‘Æ¡n thuá»‘c', style: TextStyle(fontWeight: FontWeight.w600)),
        centerTitle: true,
        backgroundColor: theme.colorScheme.surface,
        scrolledUnderElevation: 0,
        elevation: 0,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'ThÃ´ng tin Ä‘Æ¡n thuá»‘c',
                        style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _prescriptionNameController,
                        decoration: _filledDecoration('TÃªn Ä‘Æ¡n thuá»‘c (VD: ÄÆ¡n khÃ¡m tá»•ng quÃ¡t) *'),
                        validator: (val) => val == null || val.trim().isEmpty ? 'Báº¯t buá»™c' : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _doctorNameController,
                        decoration: _filledDecoration('TÃªn bÃ¡c sÄ© *'),
                        validator: (val) => val == null || val.trim().isEmpty ? 'Báº¯t buá»™c' : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _diagnosisController,
                        decoration: _filledDecoration('Cháº©n Ä‘oÃ¡n *'),
                        validator: (val) => val == null || val.trim().isEmpty ? 'Báº¯t buá»™c' : null,
                      ),
                      const SizedBox(height: 16),
                      InkWell(
                        onTap: _selectDate,
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.onSurface.withOpacity(0.04),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.calendar_today_rounded, color: theme.colorScheme.primary),
                              const SizedBox(width: 12),
                              Text(
                                'NgÃ y khÃ¡m: ${_dateFormat.format(_date)}',
                                style: theme.textTheme.bodyLarge,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Danh sÃ¡ch thuá»‘c (${_medicines.length})',
                            style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          TextButton.icon(
                            onPressed: _addMedicine,
                            icon: const Icon(Icons.add_rounded),
                            label: const Text('ThÃªm thuá»‘c'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      if (_medicines.isEmpty)
                        Container(
                          padding: const EdgeInsets.all(32),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.onSurface.withOpacity(0.02),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: theme.colorScheme.outlineVariant.withOpacity(0.5)),
                          ),
                          child: Column(
                            children: [
                              Icon(Icons.medication_rounded, size: 48, color: theme.colorScheme.outlineVariant),
                              const SizedBox(height: 16),
                              Text(
                                'ChÆ°a cÃ³ thuá»‘c nÃ o trong Ä‘Æ¡n',
                                style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                              ),
                            ],
                          ),
                        )
                      else
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _medicines.length,
                          separatorBuilder: (context, index) => const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final med = _medicines[index];
                            return Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.surface,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: theme.colorScheme.outlineVariant.withOpacity(0.5)),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 48,
                                    height: 48,
                                    decoration: BoxDecoration(
                                      color: theme.colorScheme.primaryContainer,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Icon(Icons.medication, color: theme.colorScheme.onPrimaryContainer),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(med.name, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                                        const SizedBox(height: 4),
                                        Text(
                                          '${med.dosage} â€¢ ${med.frequency}',
                                          style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    icon: Icon(Icons.remove_circle_outline, color: theme.colorScheme.error),
                                    onPressed: () => _removeMedicine(index),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                    ],
                  ),
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    offset: const Offset(0, -4),
                    blurRadius: 16,
                  ),
                ],
              ),
              child: SizedBox(
                height: 52,
                width: double.infinity,
                child: PrimaryButton(
                  text: 'LÆ°u Ä‘Æ¡n thuá»‘c',
                  onPressed: _save,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
