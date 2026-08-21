// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppLocalizationsVi extends AppLocalizations {
  AppLocalizationsVi([String locale = 'vi']) : super(locale);

  @override
  String get navHome => 'Trang chủ';

  @override
  String get navHealth => 'Sức khỏe';

  @override
  String get navFamily => 'Gia đình';

  @override
  String get navCommunity => 'Cộng đồng';

  @override
  String get navAI => 'Trợ lý AI';

  @override
  String welcomeBack(String name) {
    return 'Chào buổi sáng, $name';
  }

  @override
  String get todayReminders => 'Lịch uống thuốc';

  @override
  String get healthSummary => 'Tóm tắt sức khỏe';

  @override
  String get emptyReminders => 'Không có lịch uống thuốc nào hôm nay.';

  @override
  String get errorLoadingData => 'Lỗi tải dữ liệu';

  @override
  String get save => 'Lưu';

  @override
  String get cancel => 'Hủy';

  @override
  String get edit => 'Sửa';

  @override
  String get delete => 'Xóa';

  @override
  String get add => 'Thêm';

  @override
  String get share => 'Chia sẻ';

  @override
  String get search => 'Tìm kiếm...';

  @override
  String get loading => 'Đang tải...';

  @override
  String get error => 'Đã xảy ra lỗi';

  @override
  String get tryAgain => 'Thử lại';

  @override
  String get cabinetTitle => 'Tủ thuốc & Đơn thuốc';

  @override
  String get familyCabinetTitle => 'Tủ thuốc chung';

  @override
  String get prescriptionTitle => 'Đơn thuốc';

  @override
  String get emptyCabinet => 'Tủ thuốc trống';

  @override
  String get emptyCabinetDesc => 'Chưa có loại thuốc nào được thêm vào.';

  @override
  String get emptyPrescriptions => 'Chưa có đơn thuốc nào';

  @override
  String get medicinePrescription => 'Thuốc kê đơn';

  @override
  String get medicineOTC => 'Thuốc bổ & Không kê đơn';

  @override
  String get medicineCustom => 'Thuốc tự nhập';

  @override
  String get addMedicineTitle => 'Thêm thuốc';

  @override
  String get selectType => 'Chọn loại thuốc';

  @override
  String get medicineName => 'Tên thuốc';

  @override
  String get quantity => 'Số lượng';

  @override
  String get unit => 'Đơn vị';

  @override
  String get dosage => 'Liều dùng';

  @override
  String get frequency => 'Tần suất';

  @override
  String get duration => 'Thời gian dùng (ngày)';

  @override
  String get reminders => 'Nhắc nhở uống thuốc';

  @override
  String get saveMedicine => 'Lưu thuốc';

  @override
  String get scanPrescription => 'Quét đơn thuốc (OCR)';

  @override
  String get ocrScanDescription => 'Tự động điền thông tin bằng AI';

  @override
  String get ocrSuccess => 'Đã trích xuất thông tin thành công.';

  @override
  String get confirmOcrTitle => 'Xác nhận kết quả OCR';

  @override
  String get confirmOcrDescription =>
      'AI đã trích xuất các thông tin dưới đây, vui lòng kiểm tra và chỉnh sửa nếu cần thiết trước khi lưu.';

  @override
  String get doctorsTitle => 'Bác sĩ của tôi';

  @override
  String get verifiedDoctor => 'Bác sĩ đã xác minh';

  @override
  String get chatUnavailable => 'Cuộc trò chuyện chưa khả dụng';

  @override
  String get lockChatDescription =>
      'Chỉ có thể nhắn tin khi kết nối ở trạng thái Hoạt động.';

  @override
  String get requestConnection => 'Kết nối với bác sĩ';

  @override
  String get pendingRequest => 'Đang chờ bác sĩ xác nhận...';

  @override
  String get updatePermissions => 'Quản lý quyền chia sẻ';

  @override
  String get consentTitle => 'Quyền truy cập & Chia sẻ dữ liệu';

  @override
  String get disconnect => 'Ngắt kết nối';

  @override
  String get confirmDisconnectTitle => 'Ngắt kết nối với bác sĩ?';

  @override
  String get confirmDisconnectDesc =>
      'Hành động này sẽ hủy liên kết hoàn toàn với bác sĩ. Bác sĩ sẽ không thể xem dữ liệu và kênh chat sẽ đóng.';

  @override
  String get shareMedicalRecord => 'Chia sẻ hồ sơ y tế';

  @override
  String get shareMedications => 'Chia sẻ Tủ thuốc & Đơn thuốc';

  @override
  String get shareLabResults => 'Chia sẻ Kết quả xét nghiệm';

  @override
  String get addMember => 'Thêm thành viên';

  @override
  String get editMember => 'Sửa thành viên';

  @override
  String get deleteMember => 'Xóa thành viên';

  @override
  String get roleManager => 'Quản lý';

  @override
  String get roleMember => 'Thành viên';

  @override
  String get appSettings => 'Cài đặt ứng dụng';

  @override
  String get textSize => 'Kích thước chữ';

  @override
  String get textSizeSmall => 'Nhỏ';

  @override
  String get textSizeMedium => 'Vừa';

  @override
  String get textSizeLarge => 'Lớn';

  @override
  String get language => 'Ngôn ngữ';

  @override
  String get messagesTab => 'Tin nhắn';

  @override
  String get doctorsTab => 'Bác sĩ';

  @override
  String get postsTab => 'Bài viết';

  @override
  String get addPrescriptionTitle => 'Thêm đơn thuốc';

  @override
  String get prescriptionName => 'Tên đơn thuốc';

  @override
  String get doctorName => 'Tên bác sĩ';

  @override
  String get diagnosis => 'Chẩn đoán';

  @override
  String get examDate => 'Ngày khám';

  @override
  String get takeNow => 'Uống ngay';
}
