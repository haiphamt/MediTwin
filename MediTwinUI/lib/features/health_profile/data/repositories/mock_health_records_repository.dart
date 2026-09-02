import '../../domain/models/vaccine_model.dart';
import '../../domain/models/lab_result_model.dart';
import '../../domain/repositories/health_records_repository.dart';

class MockHealthRecordsRepositoryImpl implements HealthRecordsRepository {
  // Static lists to ensure in-memory state is preserved across provider refreshes/disposals
  static final List<VaccineModel> _vaccines = [
    VaccineModel(
      id: 'v1',
      name: 'Cúm mùa (Vaxigrip)',
      date: DateTime.now().add(const Duration(days: 64)),
      dose: 'Mũi tiêm nhắc hàng năm',
      location: 'VNVC Hoàng Văn Thụ',
      batch: 'LOT-VXG2026',
      doctor: 'BS. Lê Hoài Nam',
      reactions: 'Chưa tiêm',
      isScheduled: true,
    ),
    VaccineModel(
      id: 'v2',
      name: 'Viêm gan B (Engerix-B)',
      date: DateTime.now().subtract(const Duration(days: 600)),
      dose: 'Mũi 3 (Hoàn thành)',
      location: 'Trung tâm Y tế Dự phòng Q.10',
      batch: 'LOT-ENGB99',
      doctor: 'BS. Nguyễn Thị Minh',
      reactions: 'Sốt nhẹ 37.8 độ C trong ngày đầu, hơi đau bắp tay',
      isScheduled: false,
    ),
    VaccineModel(
      id: 'v3',
      name: 'COVID-19 (Pfizer)',
      date: DateTime.now().subtract(const Duration(days: 1200)),
      dose: 'Mũi 3 (Tăng cường)',
      location: 'Bệnh viện Gia An 115',
      batch: 'LOT-PFI88A',
      doctor: 'BS. Trần Văn Hoàng',
      reactions: 'Hơi mệt mỏi, đau bắp tay 2 ngày',
      isScheduled: false,
    ),
    VaccineModel(
      id: 'v4',
      name: 'Uốn ván (VAT)',
      date: DateTime.now().subtract(const Duration(days: 1500)),
      dose: 'Mũi 1',
      location: 'Bệnh viện Quận 2',
      batch: 'LOT-VAT52',
      doctor: 'BS. Phạm Minh Đức',
      reactions: 'Không có phản ứng bất thường',
      isScheduled: false,
    ),
  ];

  static final List<LabResultModel> _labResults = [
    LabResultModel(
      id: 'lr1',
      title: 'Xét nghiệm Máu Toàn Phần',
      date: DateTime.now().subtract(const Duration(days: 30)),
      summary:
          'Hồng cầu và bạch cầu trong giới hạn bình thường. Đường huyết lúc đói hơi cao (6.4 mmol/L).',
      status: 'Bất thường',
      doctorName: 'BS. Trần Văn A',
      labCenter: 'Bệnh viện Đa khoa Tâm Anh',
    ),
    LabResultModel(
      id: 'lr2',
      title: 'Siêu âm Ổ Bụng',
      date: DateTime.now().subtract(const Duration(days: 56)),
      summary: 'Gan nhiễm mỡ độ 1 nhẹ. Thận, tỳ, tụy bình thường, không sỏi.',
      status: 'Bất thường',
      doctorName: 'BS. Mai Thị Cúc',
      labCenter: 'Bệnh viện Đại học Y Dược TP.HCM',
    ),
    LabResultModel(
      id: 'lr3',
      title: 'Khám sức khỏe tổng quát',
      date: DateTime.now().subtract(const Duration(days: 200)),
      summary:
          'Mọi chỉ số sinh tồn và chức năng các cơ quan tim, phổi, thận đều bình thường.',
      status: 'Bình thường',
      doctorName: 'BS. Nguyễn Văn Hùng',
      labCenter: 'Bệnh viện Chợ Rẫy',
    ),
    LabResultModel(
      id: 'lr4',
      title: 'Xét nghiệm Nước tiểu (Tổng phân tích)',
      date: DateTime.now().subtract(const Duration(days: 250)),
      summary:
          'Các chỉ số pH, protein, đường trong nước tiểu nằm trong giới hạn cho phép.',
      status: 'Bình thường',
      doctorName: 'BS. Hoàng Gia Bảo',
      labCenter: 'Trung tâm Xét nghiệm Diag',
    ),
  ];

  @override
  Future<List<VaccineModel>> getVaccines() async {
    await Future.delayed(const Duration(milliseconds: 400));
    return List.from(_vaccines);
  }

  @override
  Future<void> addVaccine(VaccineModel vaccine) async {
    await Future.delayed(const Duration(milliseconds: 300));
    _vaccines.insert(0, vaccine);
  }

  @override
  Future<void> deleteVaccine(String id) async {
    await Future.delayed(const Duration(milliseconds: 200));
    _vaccines.removeWhere((v) => v.id == id);
  }

  @override
  Future<List<LabResultModel>> getLabResults() async {
    await Future.delayed(const Duration(milliseconds: 400));
    return List.from(_labResults);
  }

  @override
  Future<void> addLabResult(LabResultModel result) async {
    await Future.delayed(const Duration(milliseconds: 300));
    _labResults.insert(0, result);
  }

  @override
  Future<void> deleteLabResult(String id) async {
    await Future.delayed(const Duration(milliseconds: 200));
    _labResults.removeWhere((lr) => lr.id == id);
  }
}
