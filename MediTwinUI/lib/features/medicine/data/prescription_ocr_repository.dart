import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/auth/auth_session.dart';
import '../domain/models/medicine_model.dart';

class PrescriptionReading {
  PrescriptionReading(Map<String, dynamic> json)
    : title = json['prescription_name'] as String?,
      doctor = json['doctor_name'] as String?,
      diagnosis = json['diagnosis'] as String?,
      date = DateTime.tryParse(json['prescribed_on'] as String? ?? ''),
      warnings = List<String>.from(json['warnings'] as List? ?? []),
      medicines = (json['medications'] as List).asMap().entries.map((entry) {
        final item = entry.value as Map;
        final name = item['name'] as String;
        final strength = item['strength'] as String?;
        return MedicineModel(
          id: 'ocr-${DateTime.now().microsecondsSinceEpoch}-${entry.key}',
          name:
              strength == null ||
                  name.toLowerCase().contains(strength.toLowerCase())
              ? name
              : '$name $strength',
          type: MedicineType.prescription,
          quantity: item['quantity'] as int?,
          unit: item['unit'] as String?,
          note: item['directions'] as String?,
        );
      }).toList();

  final String? title, doctor, diagnosis;
  final DateTime? date;
  final List<String> warnings;
  final List<MedicineModel> medicines;
}

class PrescriptionOcrRepository {
  PrescriptionOcrRepository({AuthSession? session})
    : _session = session ?? authSession;
  final AuthSession _session;

  Future<XFile?> pickImage() =>
      ImagePicker().pickImage(source: ImageSource.gallery);

  Future<PrescriptionReading> scan(Uint8List bytes) async {
    if (bytes.length > 10 * 1024 * 1024) {
      throw const SessionException('Ảnh không được vượt quá 10 MB.');
    }
    final String mime;
    if (bytes.length >= 8 &&
        bytes[0] == 137 &&
        bytes[1] == 80 &&
        bytes[2] == 78) {
      mime = 'image/png';
    } else if (bytes.length >= 3 && bytes[0] == 255 && bytes[1] == 216) {
      mime = 'image/jpeg';
    } else if (bytes.length >= 12 &&
        ascii.decode(bytes.sublist(8, 12), allowInvalid: true) == 'WEBP') {
      mime = 'image/webp';
    } else {
      throw const SessionException('Vui lòng chọn ảnh PNG, JPEG hoặc WebP.');
    }
    final data = await _session.request(
      'POST',
      '/assistant/prescription-ocr',
      body: {'image_data': base64Encode(bytes), 'image_mime_type': mime},
    );
    return PrescriptionReading(Map<String, dynamic>.from(data as Map));
  }
}

final prescriptionOcrProvider = Provider((ref) => PrescriptionOcrRepository());
