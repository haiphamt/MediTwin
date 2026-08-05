import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../providers/doctor_list_provider.dart';

class AddDoctorDialog extends ConsumerStatefulWidget {
  const AddDoctorDialog({super.key});

  @override
  ConsumerState<AddDoctorDialog> createState() => _AddDoctorDialogState();
}

class _AddDoctorDialogState extends ConsumerState<AddDoctorDialog> {
  final _formKey = GlobalKey<FormState>();
  String _name = '';
  String _email = '';
  String _phone = '';
  String _cchn = '';
  String _specialty = '';
  String _workplace = '';

  void _submit() {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      
      ref.read(doctorListProvider.notifier).addVerifiedDoctor(
        _name, _email, _phone, _cchn, _specialty, _workplace
      ).then((success) {
        if (success && mounted) {
          Navigator.of(context).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Thêm bác sĩ thành công (Đã duyệt tự động)')),
          );
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: 600,
        padding: const EdgeInsets.all(32),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Thêm bác sĩ mới (BV Bảo lãnh)',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'Hồ sơ thêm qua luồng này sẽ tự động ở trạng thái "Đã duyệt" do đã có xác nhận của Bệnh viện.',
                  style: TextStyle(color: AppColors.onSurfaceVariant),
                ),
                const SizedBox(height: 24),
                
                _buildSectionTitle('Thông tin Tài khoản (USER)'),
                const SizedBox(height: 16),
                _buildTextField('Họ và tên', (v) => _name = v!),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(child: _buildTextField('Email', (v) => _email = v!, keyboardType: TextInputType.emailAddress)),
                    const SizedBox(width: 16),
                    Expanded(child: _buildTextField('Số điện thoại', (v) => _phone = v!, keyboardType: TextInputType.phone)),
                  ],
                ),
                const SizedBox(height: 24),
                
                _buildSectionTitle('Thông tin Chuyên môn (DOCTOR_VERIFICATION)'),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(child: _buildTextField('Chuyên khoa', (v) => _specialty = v!)),
                    const SizedBox(width: 16),
                    Expanded(child: _buildTextField('Số CCHN', (v) => _cchn = v!)),
                  ],
                ),
                const SizedBox(height: 16),
                _buildTextField('Nơi công tác (Bệnh viện)', (v) => _workplace = v!),
                
                const SizedBox(height: 32),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Hủy'),
                    ),
                    const SizedBox(width: 16),
                    ElevatedButton(
                      onPressed: _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      ),
                      child: const Text('Thêm và Duyệt', style: TextStyle(color: Colors.white)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.primary),
    );
  }

  Widget _buildTextField(String label, FormFieldSetter<String> onSaved, {TextInputType? keyboardType}) {
    return TextFormField(
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
      keyboardType: keyboardType,
      validator: (v) => v!.trim().isEmpty ? 'Bắt buộc nhập' : null,
      onSaved: onSaved,
    );
  }
}
