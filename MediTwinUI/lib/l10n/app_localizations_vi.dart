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
  String get navProfile => 'Tài khoản';

  @override
  String welcomeBack(String name) {
    return 'Chào buổi sáng, $name';
  }

  @override
  String get todayReminders => 'Lịch uống thuốc hôm nay';

  @override
  String get healthSummary => 'Tổng quan sức khỏe';

  @override
  String get emptyReminders =>
      'Tuyệt vời! Bạn không có lịch uống thuốc nào hôm nay.';

  @override
  String get errorLoadingData =>
      'Đã xảy ra lỗi khi tải dữ liệu. Vui lòng thử lại.';

  @override
  String get save => 'Lưu lại';

  @override
  String get cancel => 'Hủy';

  @override
  String get edit => 'Chỉnh sửa';

  @override
  String get delete => 'Xóa';

  @override
  String get add => 'Thêm mới';

  @override
  String get share => 'Chia sẻ';

  @override
  String get search => 'Tìm kiếm...';

  @override
  String get loading => 'Đang tải dữ liệu...';

  @override
  String get error => 'Đã có lỗi xảy ra';

  @override
  String get tryAgain => 'Thử lại';

  @override
  String get retry => 'Thử lại';

  @override
  String get success => 'Thành công';

  @override
  String get confirm => 'Xác nhận';

  @override
  String get close => 'Đóng';

  @override
  String get back => 'Quay lại';

  @override
  String get next => 'Tiếp tục';

  @override
  String get finish => 'Hoàn tất';

  @override
  String get update => 'Cập nhật';

  @override
  String get submit => 'Gửi đi';

  @override
  String get clear => 'Xóa hết';

  @override
  String get filter => 'Bộ lọc';

  @override
  String get all => 'Tất cả';

  @override
  String get viewAll => 'Xem tất cả';

  @override
  String get details => 'Chi tiết';

  @override
  String get status => 'Trạng thái';

  @override
  String get notes => 'Ghi chú';

  @override
  String get optional => 'Không bắt buộc';

  @override
  String get required => 'Bắt buộc';

  @override
  String get yes => 'Có';

  @override
  String get no => 'Không';

  @override
  String get create => 'Tạo mới';

  @override
  String get date => 'Ngày';

  @override
  String get summary => 'Tóm tắt & Kết luận';

  @override
  String get members => 'Thành viên';

  @override
  String get permissions => 'Phân quyền';

  @override
  String get send => 'Gửi';

  @override
  String get loginTitle => 'Đăng nhập';

  @override
  String get loginWelcome => 'Chào mừng trở lại!';

  @override
  String get loginSubtitle =>
      'Nhập số điện thoại và mật khẩu của bạn để tiếp tục';

  @override
  String get phoneNumber => 'Số điện thoại';

  @override
  String get password => 'Mật khẩu';

  @override
  String get rememberMe => 'Ghi nhớ đăng nhập';

  @override
  String get forgotPassword => 'Quên mật khẩu?';

  @override
  String get orLoginWith => 'Hoặc đăng nhập bằng';

  @override
  String get dontHaveAccount => 'Chưa có tài khoản?';

  @override
  String get registerNow => 'Đăng ký ngay';

  @override
  String get loginButton => 'Đăng nhập';

  @override
  String get loginAsPatient => 'Bệnh nhân / Người dùng';

  @override
  String get loginAsDoctor => 'Bác sĩ Chuyên khoa';

  @override
  String get loginAsCaregiver => 'Người chăm sóc';

  @override
  String get registerTitle => 'Tạo tài khoản mới';

  @override
  String get registerSubtitle =>
      'Đăng ký để bắt đầu quản lý sức khỏe gia đình bạn';

  @override
  String get fullName => 'Họ và tên';

  @override
  String get confirmPassword => 'Xác nhận mật khẩu';

  @override
  String get alreadyHaveAccount => 'Đã có tài khoản?';

  @override
  String get agreeToTerms =>
      'Tôi đồng ý với Điều khoản dịch vụ và Chính sách bảo mật';

  @override
  String get forgotPasswordTitle => 'Khôi phục mật khẩu';

  @override
  String get forgotPasswordSubtitle =>
      'Nhập số điện thoại đã đăng ký để nhận mã OTP xác thực';

  @override
  String get sendOtp => 'Gửi mã OTP';

  @override
  String get enterOtp => 'Nhập mã OTP';

  @override
  String get verifyOtp => 'Xác thực OTP';

  @override
  String get resetPassword => 'Đặt lại mật khẩu';

  @override
  String get newPassword => 'Mật khẩu mới';

  @override
  String otpResendIn(int seconds) {
    return 'Gửi lại sau ${seconds}s';
  }

  @override
  String get resendOtp => 'Gửi lại mã OTP';

  @override
  String get invalidPhoneError => 'Số điện thoại không hợp lệ.';

  @override
  String get invalidPasswordError => 'Mật khẩu phải có ít nhất 8 ký tự.';

  @override
  String get serverConnectionError =>
      'Không thể kết nối đến máy chủ.\nVui lòng kiểm tra lại kết nối mạng.';

  @override
  String get accountLockedError =>
      'Tài khoản của bạn tạm thời bị khóa.\nVui lòng liên hệ bộ phận hỗ trợ.';

  @override
  String get invalidCredentialsError =>
      'Số điện thoại hoặc mật khẩu không chính xác.';

  @override
  String get cabinetTitle => 'Tủ thuốc';

  @override
  String get familyCabinetTitle => 'Tủ thuốc chung';

  @override
  String get prescriptionsTitle => 'Đơn thuốc';

  @override
  String get prescriptionTitle => 'Đơn thuốc';

  @override
  String get otcMedicinesTitle => 'Thuốc không kê đơn';

  @override
  String get emptyCabinet => 'Tủ thuốc trống';

  @override
  String get emptyCabinetTitle => 'Tủ thuốc trống';

  @override
  String get emptyCabinetDesc => 'Chưa có loại thuốc nào được thêm vào.';

  @override
  String get emptyPrescriptions => 'Chưa có đơn thuốc nào được lưu.';

  @override
  String get medicinePrescription => 'Thuốc kê đơn';

  @override
  String get medicineOTC => 'Thuốc không kê đơn & TPCN';

  @override
  String get medicineCustom => 'Thuốc tự tạo';

  @override
  String get medicineType => 'Loại thuốc';

  @override
  String get typePrescription => 'Thuốc kê đơn';

  @override
  String get typeOTC => 'Thuốc không kê đơn';

  @override
  String get addMedicineTitle => 'Thêm thuốc mới';

  @override
  String get medicineDetailTitle => 'Chi tiết thuốc';

  @override
  String get medicineNotFound => 'Không tìm thấy thuốc';

  @override
  String get selectType => 'Chọn loại thuốc';

  @override
  String get medicineName => 'Tên thuốc';

  @override
  String get quantity => 'Số lượng trong tủ';

  @override
  String get unit => 'Đơn vị tính';

  @override
  String get dosage => 'Liều dùng mỗi lần';

  @override
  String get frequency => 'Tần suất uống';

  @override
  String get duration => 'Thời gian dùng (ngày)';

  @override
  String get reminders => 'Lịch nhắc uống thuốc';

  @override
  String get saveMedicine => 'Lưu thông tin thuốc';

  @override
  String get scanPrescription => 'Quét đơn thuốc (AI OCR)';

  @override
  String get scanOCR => 'Quét tài liệu / OCR';

  @override
  String get ocrScanDescription => 'Tự động nhận diện đơn thuốc qua Camera AI';

  @override
  String get ocrScanningSubtitle => 'Tự động quét và điền thông tin';

  @override
  String get ocrExtracting => 'AI đang trích xuất đơn thuốc...';

  @override
  String get ocrReviewTitle => 'Xác nhận kết quả OCR';

  @override
  String get ocrExtractedDesc =>
      'AI đã trích xuất các thông tin dưới đây từ tài liệu. Vui lòng kiểm tra kỹ trước khi điền.';

  @override
  String get ocrSuccess => 'Đã trích xuất thông tin đơn thuốc thành công.';

  @override
  String get confirmOcrTitle => 'Xác nhận kết quả nhận diện';

  @override
  String get confirmOcrDescription =>
      'AI đã trích xuất các thông tin bên dưới. Bạn có thể chỉnh sửa lại trước khi lưu.';

  @override
  String get lowStockWarning => 'Sắp hết! Còn lại:';

  @override
  String stockWarning(int count, String unit) {
    return 'Thuốc sắp hết (còn $count $unit)';
  }

  @override
  String get expiredWarning => 'ĐÃ HẾT HẠN - KHÔNG ĐƯỢC UỐNG';

  @override
  String nearExpiryWarning(int days) {
    return 'Sắp hết hạn (còn $days ngày)';
  }

  @override
  String get inStock => 'Còn hàng';

  @override
  String get outOfStock => 'Hết hàng';

  @override
  String get expiryDate => 'Hạn sử dụng';

  @override
  String get mfgDate => 'Ngày sản xuất';

  @override
  String get instructions => 'Hướng dẫn sử dụng';

  @override
  String get sideEffects => 'Tác dụng phụ & Lưu ý';

  @override
  String get storageLocation => 'Vị trí bảo quản';

  @override
  String get addStock => 'Thêm thuốc vào tủ';

  @override
  String get addStockSubtitle => 'Nhập số lượng bạn mới mua thêm.';

  @override
  String get editStock => 'Chỉnh sửa số lượng';

  @override
  String get historyTitle => 'Lịch sử dùng thuốc';

  @override
  String get subtractStock => 'Trừ số lượng tồn';

  @override
  String get stockUpdated => 'Đã cập nhật số lượng thuốc trong kho.';

  @override
  String get deleteMedicineConfirmTitle => 'Xóa thuốc này khỏi tủ?';

  @override
  String get deleteMedicineConfirmDesc =>
      'Bạn có chắc chắn muốn xóa loại thuốc này? Mọi lịch nhắc nhở liên quan sẽ bị hủy bỏ.';

  @override
  String get addPrescriptionTitle => 'Thêm đơn thuốc mới';

  @override
  String get prescriptionDetailTitle => 'Chi tiết đơn thuốc';

  @override
  String get prescriptionDate => 'Ngày kê đơn';

  @override
  String get prescriptionName => 'Tên đơn thuốc';

  @override
  String get doctor => 'Bác sĩ';

  @override
  String get doctorName => 'Bác sĩ kê đơn';

  @override
  String get hospitalName => 'Bệnh viện / Phòng khám';

  @override
  String get diagnosis => 'Chẩn đoán bệnh';

  @override
  String get examDate => 'Ngày khám';

  @override
  String get prescriptionDetails => 'Chi tiết đơn thuốc';

  @override
  String get drugList => 'Danh sách thuốc trong đơn';

  @override
  String get addDrugToPrescription => '+ Thêm thuốc vào đơn';

  @override
  String get editPrescription => 'Chỉnh sửa đơn thuốc';

  @override
  String get deletePrescriptionConfirmTitle => 'Xóa đơn thuốc này?';

  @override
  String get deletePrescriptionConfirmDesc =>
      'Hành động này không thể hoàn tác.';

  @override
  String get takeNow => 'Đã uống';

  @override
  String get skipDose => 'Bỏ qua';

  @override
  String get snooze10Min => 'Nhắc lại sau 10p';

  @override
  String get morning => 'Sáng';

  @override
  String get noon => 'Trưa';

  @override
  String get afternoon => 'Chiều';

  @override
  String get evening => 'Tối';

  @override
  String takenAt(String time) {
    return 'Đã uống lúc $time';
  }

  @override
  String scheduledAt(String time) {
    return 'Lịch uống lúc $time';
  }

  @override
  String get takenLate => 'Uống trễ';

  @override
  String get missedDose => 'Bỏ lỡ';

  @override
  String streakDays(int days) {
    return '$days ngày';
  }

  @override
  String get streakTitle => 'Chuỗi tuân thủ';

  @override
  String get streakSubtitle =>
      'Uống thuốc đúng giờ để duy trì chuỗi kỷ lục của bạn';

  @override
  String get moodTitle => 'Hôm nay bạn cảm thấy thế nào?';

  @override
  String get moodGreat => 'Rất tốt';

  @override
  String get moodGood => 'Tốt';

  @override
  String get moodOkay => 'Bình thường';

  @override
  String get moodBad => 'Mệt mỏi';

  @override
  String get moodAwful => 'Đau ốm';

  @override
  String get upcomingSchedules => 'Lịch uống sắp tới';

  @override
  String get quickActions => 'Phím tắt nhanh';

  @override
  String get addMedicineAction => 'Thêm thuốc';

  @override
  String get scanPrescriptionAction => 'Quét đơn';

  @override
  String get createScheduleAction => 'Tạo lịch';

  @override
  String get addMemberAction => 'Thêm người';

  @override
  String get doctorsTitle => 'Bác sĩ của tôi';

  @override
  String get emptyDoctors => 'Chưa có bác sĩ hoạt động trong chuyên khoa này.';

  @override
  String get viewProfile => 'Xem hồ sơ';

  @override
  String get chat => 'Tin nhắn & Tư vấn';

  @override
  String get chatPlaceholder => 'Nhập tin nhắn...';

  @override
  String get searchPlaceholder => 'Tìm bác sĩ, chuyên khoa, bệnh viện...';

  @override
  String get shareRecord => 'Chia sẻ hồ sơ';

  @override
  String get verifiedDoctor => 'Bác sĩ chuyên khoa đã xác thực';

  @override
  String get chatUnavailable => 'Chưa mở chat';

  @override
  String get lockChatDescription =>
      'Bạn chỉ có thể gửi tin nhắn khi kết nối ở trạng thái Hoạt động.';

  @override
  String get requestConnection => 'Gửi yêu cầu kết nối';

  @override
  String get pendingRequest => 'Đang chờ bác sĩ xác nhận...';

  @override
  String get updatePermissions => 'Cập nhật phân quyền dữ liệu';

  @override
  String get consentTitle => 'Quyền truy cập & Chia sẻ dữ liệu';

  @override
  String get disconnect => 'Ngắt kết nối';

  @override
  String get confirmDisconnectTitle => 'Ngắt kết nối với Bác sĩ?';

  @override
  String get confirmDisconnectDesc =>
      'Bác sĩ sẽ mất toàn bộ quyền xem hồ sơ và cuộc trò chuyện sẽ đóng lại.';

  @override
  String get shareMedicalRecord => 'Chia sẻ hồ sơ bệnh án';

  @override
  String get shareMedications => 'Chia sẻ tủ thuốc cá nhân';

  @override
  String get shareLabResults => 'Chia sẻ kết quả xét nghiệm';

  @override
  String get addMember => 'Thêm thành viên';

  @override
  String get editMember => 'Sửa thành viên';

  @override
  String get deleteMember => 'Xóa thành viên';

  @override
  String get roleManager => 'Người quản lý gia đình';

  @override
  String get roleMember => 'Thành viên';

  @override
  String get roleCaregiver => 'Người chăm sóc';

  @override
  String get roleDependent => 'Người phụ thuộc';

  @override
  String get appSettings => 'Cài đặt ứng dụng';

  @override
  String get textSize => 'Cỡ chữ hiển thị';

  @override
  String get textSizeSmall => 'Nhỏ';

  @override
  String get textSizeMedium => 'Vừa';

  @override
  String get textSizeLarge => 'Lớn';

  @override
  String get language => 'Ngôn ngữ';

  @override
  String get languageVi => 'Tiếng Việt (VI)';

  @override
  String get languageEn => 'English (EN)';

  @override
  String get messagesTab => 'Tin nhắn';

  @override
  String get doctorsTab => 'Bác sĩ';

  @override
  String get postsTab => 'Diễn đàn';

  @override
  String get healthProfileTitle => 'Sức khỏe';

  @override
  String get vitalsTitle => 'Chỉ số sinh tồn';

  @override
  String get bloodPressure => 'Huyết áp';

  @override
  String get heartRate => 'Nhịp tim';

  @override
  String get bloodSugar => 'Đường huyết';

  @override
  String get bloodType => 'Nhóm máu';

  @override
  String get allergies => 'Dị ứng / Chống chỉ định';

  @override
  String get weight => 'Cân nặng';

  @override
  String get height => 'Chiều cao';

  @override
  String get bmi => 'Chỉ số BMI';

  @override
  String get spo2 => 'Nồng độ oxy SpO2';

  @override
  String get temperature => 'Thân nhiệt';

  @override
  String get vaccinesTitle => 'Lịch sử tiêm chủng';

  @override
  String get vaccineScheduleTitle => 'Lịch hẹn tiêm chủng';

  @override
  String get vaccineHistoryTitle => 'Lịch sử tiêm chủng';

  @override
  String get vaccineDetailTitle => 'Chi tiết tiêm chủng';

  @override
  String get emptyVaccines => 'Chưa có dữ liệu tiêm chủng.';

  @override
  String get addVaccineTitle => 'Thêm mũi tiêm mới';

  @override
  String get vaccineName => 'Tên vắc xin';

  @override
  String get vaccineDate => 'Ngày tiêm';

  @override
  String get nextDoseDate => 'Ngày tiêm mũi tiếp theo';

  @override
  String get batchNumber => 'Số lô (Batch)';

  @override
  String get location => 'Nơi tiêm chủng';

  @override
  String get reactions => 'Phản ứng sau tiêm';

  @override
  String get statusScheduled => 'Hẹn lịch tiêm';

  @override
  String get statusCompleted => 'Đã tiêm';

  @override
  String get statusNormal => 'Bình thường';

  @override
  String get statusWarning => 'Bất thường';

  @override
  String get labResultsTitle => 'Kết quả xét nghiệm';

  @override
  String get emptyLabResults => 'Chưa có kết quả xét nghiệm nào.';

  @override
  String get emptyLabResultsDesc =>
      'Nhấn vào biểu tượng \'+\' để thêm kết quả hoặc quét tài liệu.';

  @override
  String get addLabResultTitle => 'Thêm kết quả xét nghiệm';

  @override
  String get labResultName => 'Tên xét nghiệm';

  @override
  String get testName => 'Tên xét nghiệm';

  @override
  String get testDate => 'Ngày làm xét nghiệm';

  @override
  String get resultValue => 'Chỉ số kết quả';

  @override
  String get normalRange => 'Khoảng tham chiếu chuẩn';

  @override
  String get doctorCenterTitle => 'Trung tâm Bác sĩ';

  @override
  String get specialtyDoctorsTitle => 'Bác sĩ theo Chuyên khoa';

  @override
  String get allergiesTitle => 'Dị ứng thuốc & Thực phẩm';

  @override
  String get noAllergies => 'Không ghi nhận dị ứng';

  @override
  String get medicalConditionsTitle => 'Bệnh lý nền';

  @override
  String get familyTitle => 'Gia đình của tôi';

  @override
  String get emptyFamilyTitle => 'Chưa tham gia gia đình nào';

  @override
  String get emptyFamilyDesc =>
      'Tạo hoặc tham gia nhóm gia đình để chia sẻ tủ thuốc và theo dõi sức khỏe người thân.';

  @override
  String get addFamily => 'Tạo nhóm gia đình';

  @override
  String get createFamilyTitle => 'Tạo nhóm Gia đình mới';

  @override
  String get familyMembers => 'Danh sách thành viên';

  @override
  String get addMemberTitle => 'Mời thành viên mới';

  @override
  String get inviteCode => 'Mã mời tham gia';

  @override
  String get copyCode => 'Sao chép mã';

  @override
  String get shareCode => 'Chia sẻ mã mời';

  @override
  String get dependentProfile => 'Hồ sơ Người phụ thuộc';

  @override
  String get sharedCabinetTitle => 'Tủ thuốc chung gia đình';

  @override
  String get managePermissionsTitle => 'Phân quyền quản lý';

  @override
  String get canManage => 'Quyền đại diện quản lý thuốc';

  @override
  String get canView => 'Chỉ xem';

  @override
  String get permissionUpdated => 'Đã cập nhật phân quyền thành công.';

  @override
  String get removeMemberConfirmTitle => 'Xóa thành viên khỏi gia đình?';

  @override
  String get removeMemberConfirmDesc =>
      'Thành viên này sẽ không còn quyền truy cập tủ thuốc chung.';

  @override
  String get caregiverAlertTitle => 'Cảnh báo Người thân Khẩn cấp';

  @override
  String get caregiverAlertDesc =>
      'Người thân của bạn đã bỏ lỡ 2 liều thuốc liên tiếp!';

  @override
  String get aiTitle => 'Trợ lý Dược AI';

  @override
  String get aiAssistant => 'Trợ lý Sức khỏe AI';

  @override
  String get aiPlaceholder => 'Nhập câu hỏi cho AI về sức khỏe hoặc thuốc...';

  @override
  String get aiSubtitle => 'Giải đáp thắc mắc về thuốc từ Dược thư chính thống';

  @override
  String get aiConsentTitle => 'Cấp quyền Dữ liệu Phiên (24 Giờ)';

  @override
  String get aiConsentDesc =>
      'Để hỗ trợ chính xác, Trợ lý AI cần quyền truy cập tạm thời vào các thông tin sức khỏe sau:';

  @override
  String get aiConsent24hNotice =>
      'Quyền truy cập chỉ có hiệu lực trong 24 giờ và mặc định là TẮT (Privacy-by-Default).';

  @override
  String get scopeMedicines => 'Danh mục thuốc đang dùng trong Tủ thuốc';

  @override
  String get scopePrescriptions => 'Thông tin các Đơn thuốc điều trị';

  @override
  String get scopeLabResults => 'Kết quả xét nghiệm gần đây';

  @override
  String get scopeConditions => 'Bệnh lý nền và tiền sử dị ứng';

  @override
  String get startSession24h => 'Bắt đầu phiên hỏi đáp (24h)';

  @override
  String get aiDisclaimer =>
      'Lưu ý: Trợ lý AI chỉ cung cấp thông tin tham khảo từ Dược thư, không thay thế chẩn đoán và chỉ định của Bác sĩ.';

  @override
  String get aiInputPlaceholder => 'Hỏi về cách dùng, tương tác thuốc...';

  @override
  String get aiSuggestedQuestion1 => 'Thuốc này nên uống trước hay sau khi ăn?';

  @override
  String get aiSuggestedQuestion2 => 'Tôi bị quên một liều thì phải làm sao?';

  @override
  String get aiSuggestedQuestion3 =>
      'Tác dụng phụ thường gặp của thuốc này là gì?';

  @override
  String get aiThinking => 'AI đang tra cứu Dược thư...';

  @override
  String get consentRequired =>
      'Vui lòng cấp quyền dữ liệu phiên để bắt đầu hỏi đáp.';

  @override
  String get communityTitle => 'Cộng đồng & Tư vấn';

  @override
  String get forumTab => 'Hỏi đáp Y tế';

  @override
  String get specialty => 'Chuyên khoa';

  @override
  String get workplace => 'Nơi công tác';

  @override
  String get consultationChat => 'Tư vấn 1-1 với Bác sĩ';

  @override
  String get sharePrescription => 'Chia sẻ Thẻ Đơn thuốc';

  @override
  String get shareLabResult => 'Chia sẻ Kết quả Xét nghiệm';

  @override
  String get postQuestionTitle => 'Đặt câu hỏi cho Bác sĩ';

  @override
  String get postPlaceholder => 'Mô tả triệu chứng hoặc thắc mắc của bạn...';

  @override
  String get doctorAnswers => 'Bác sĩ chuyên khoa trả lời';

  @override
  String get like => 'Hữu ích';

  @override
  String get comment => 'Bình luận';

  @override
  String get sharePost => 'Chia sẻ';

  @override
  String get profileTitle => 'Hồ sơ cá nhân';

  @override
  String get personalInfo => 'Thông tin cá nhân';

  @override
  String get logout => 'Đăng xuất';

  @override
  String get logoutConfirmTitle => 'Đăng xuất tài khoản?';

  @override
  String get logoutConfirmDesc =>
      'Bạn có chắc chắn muốn đăng xuất khỏi MediTwin?';

  @override
  String get notificationsSettings => 'Cài đặt Thông báo & Báo thức';

  @override
  String get darkMode => 'Chế độ tối';

  @override
  String get helpAndSupport => 'Trợ giúp & Hỗ trợ';

  @override
  String get privacyPolicy => 'Chính sách Bảo mật';

  @override
  String get termsOfService => 'Điều khoản Sử dụng';

  @override
  String version(String ver) {
    return 'Phiên bản $ver';
  }

  @override
  String get helpAndFaq => 'Hỗ trợ & FAQ';

  @override
  String get helpBtn => 'Trợ giúp';

  @override
  String get helpFaqQ1 => '1. MediTwin là gì?';

  @override
  String get helpFaqA1 =>
      'MediTwin là ứng dụng chăm sóc sức khỏe thông minh giúp bạn quản lý tủ thuốc cá nhân, lịch tiêm chủng, kết quả xét nghiệm và kết nối với bác sĩ chuyên khoa.';

  @override
  String get helpFaqQ2 => '2. Làm sao để đăng nhập tài khoản?';

  @override
  String get helpFaqA2 =>
      'Nhập số điện thoại hợp lệ (độ dài 10 chữ số) và mật khẩu của bạn để đăng nhập hệ thống.';

  @override
  String get helpFaqQ3 => '3. Bảo mật thông tin như thế nào?';

  @override
  String get helpFaqA3 =>
      'Thông tin sức khỏe cá nhân của bạn được lưu trữ an toàn. Trợ lý AI và bác sĩ chỉ có thể truy cập khi bạn chủ động cấp quyền.';

  @override
  String get securityBadgeMedical => 'Bảo mật Y tế';

  @override
  String get securityBadgeEncryption => 'Mã hóa 256-bit';

  @override
  String get loginSubtitleHeader => 'Chào mừng bạn trở lại với MediTwin';

  @override
  String get phoneHint => 'Nhập số điện thoại';

  @override
  String get passwordHint => 'Nhập mật khẩu';

  @override
  String get showPassword => 'Hiện mật khẩu';

  @override
  String get hidePassword => 'Ẩn mật khẩu';

  @override
  String get rememberMeShort => 'Ghi nhớ';

  @override
  String get mealTimingBefore => 'Trước ăn';

  @override
  String get mealTimingAfter => 'Sau ăn';

  @override
  String get mealTimingWithMeal => 'Trong bữa ăn';

  @override
  String get mealTimingNone => 'Không quan trọng';

  @override
  String get shapePill => 'Viên nén';

  @override
  String get shapeCapsule => 'Viên nang';

  @override
  String get shapeLiquid => 'Dạng lỏng / Siro';

  @override
  String get shapeOther => 'Dạng khác';

  @override
  String get timesPerDay => 'Số lần uống mỗi ngày';

  @override
  String get timesPerDaySubtitle => 'Số cữ thuốc trong một ngày';

  @override
  String get tapToEditTime => 'Các khung giờ (Chạm để sửa)';

  @override
  String get mealRelation => 'Thời điểm dùng thuốc';

  @override
  String get unknownDrugName => 'Tôi không biết tên thuốc';

  @override
  String get unknownDrugNameDesc => 'Tự nhập hình dáng, màu sắc hoặc chụp ảnh';

  @override
  String get drugShape => 'Hình dạng thuốc';

  @override
  String get drugColor => 'Màu sắc thuốc';

  @override
  String get uploadPhoto => 'Chụp / Tải ảnh thuốc';

  @override
  String get startDate => 'Ngày bắt đầu';

  @override
  String get endDate => 'Ngày kết thúc';

  @override
  String get useDateRange => 'Dùng theo khoảng ngày';

  @override
  String get useDurationDays => 'Dùng theo số ngày';

  @override
  String get genderMale => 'Nam';

  @override
  String get genderFemale => 'Nữ';

  @override
  String get genderOther => 'Khác';

  @override
  String get basicInfo => 'Thông tin cơ bản';

  @override
  String get ageLabel => 'Tuổi';

  @override
  String get genderLabel => 'Giới tính';

  @override
  String get changePassword => 'Đổi mật khẩu';

  @override
  String get oldPassword => 'Mật khẩu cũ';

  @override
  String get changeAvatar => 'Đổi ảnh đại diện';

  @override
  String get editProfile => 'Chỉnh sửa thông tin';

  @override
  String get readAll => 'Đọc hết';

  @override
  String get noNotifications => 'Không có thông báo nào';

  @override
  String get notifications => 'Thông báo';

  @override
  String get addLabResult => 'Thêm kết quả xét nghiệm';

  @override
  String get addVaccine => 'Thêm lịch tiêm';

  @override
  String get saveChanges => 'Lưu thay đổi';

  @override
  String get remindersEnabled => 'Đang bật lịch nhắc nhở';

  @override
  String get remindersDisabled => 'Bật để nhận thông báo uống thuốc';

  @override
  String doseNumber(int num) {
    return 'Cữ $num';
  }

  @override
  String get guest => 'Khách';

  @override
  String get copyrightYear => '© 2026 MediTwin Vietnam';

  @override
  String get statusUpcoming => 'Sắp tới';

  @override
  String get askNow => 'Hỏi ngay';

  @override
  String get taken => 'Đã uống';

  @override
  String get prescription => 'Đơn thuốc';

  @override
  String get valRequired => 'Vui lòng nhập trường này.';

  @override
  String get valPhoneEmpty => 'Số điện thoại không được để trống.';

  @override
  String get valPhoneDigitsOnly => 'Số điện thoại chỉ được chứa số.';

  @override
  String get valPhoneLength => 'Số điện thoại phải gồm đúng 10 chữ số.';

  @override
  String get valEmailEmpty => 'Vui lòng nhập địa chỉ email.';

  @override
  String get valEmailInvalid => 'Địa chỉ email không hợp lệ.';

  @override
  String get valUsernameEmpty => 'Vui lòng nhập tên đăng nhập.';

  @override
  String get valUsernameInvalid =>
      'Tên đăng nhập không được chứa khoảng trắng.';

  @override
  String get valUsernameLength => 'Tên đăng nhập phải có ít nhất 3 ký tự.';

  @override
  String get valPasswordEmpty => 'Vui lòng nhập mật khẩu.';

  @override
  String get valPasswordLength => 'Mật khẩu phải có ít nhất 8 ký tự.';

  @override
  String get valPasswordComplexity =>
      'Mật khẩu phải chứa ít nhất một chữ cái và một chữ số.';

  @override
  String get valConfirmPasswordEmpty => 'Vui lòng xác nhận lại mật khẩu.';

  @override
  String get valConfirmPasswordMismatch => 'Mật khẩu xác nhận không khớp.';

  @override
  String get valOtpEmpty => 'Vui lòng nhập mã OTP.';

  @override
  String get valOtpInvalid => 'Mã OTP không hợp lệ.';

  @override
  String get valPositiveNumberEmpty => 'Vui lòng nhập giá trị.';

  @override
  String get valPositiveNumberNotNum => 'Giá trị phải là chữ số.';

  @override
  String get valPositiveNumberNegative => 'Giá trị không được âm.';

  @override
  String get valPositiveNumberZero => 'Giá trị phải lớn hơn 0.';
}
