import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_vi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('vi'),
  ];

  /// No description provided for @navHome.
  ///
  /// In vi, this message translates to:
  /// **'Trang chủ'**
  String get navHome;

  /// No description provided for @navHealth.
  ///
  /// In vi, this message translates to:
  /// **'Sức khỏe'**
  String get navHealth;

  /// No description provided for @navFamily.
  ///
  /// In vi, this message translates to:
  /// **'Gia đình'**
  String get navFamily;

  /// No description provided for @navCommunity.
  ///
  /// In vi, this message translates to:
  /// **'Cộng đồng'**
  String get navCommunity;

  /// No description provided for @navAI.
  ///
  /// In vi, this message translates to:
  /// **'Trợ lý AI'**
  String get navAI;

  /// No description provided for @navProfile.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản'**
  String get navProfile;

  /// No description provided for @welcomeBack.
  ///
  /// In vi, this message translates to:
  /// **'Chào buổi sáng, {name}'**
  String welcomeBack(String name);

  /// No description provided for @todayReminders.
  ///
  /// In vi, this message translates to:
  /// **'Lịch uống thuốc hôm nay'**
  String get todayReminders;

  /// No description provided for @healthSummary.
  ///
  /// In vi, this message translates to:
  /// **'Tổng quan sức khỏe'**
  String get healthSummary;

  /// No description provided for @emptyReminders.
  ///
  /// In vi, this message translates to:
  /// **'Tuyệt vời! Bạn không có lịch uống thuốc nào hôm nay.'**
  String get emptyReminders;

  /// No description provided for @errorLoadingData.
  ///
  /// In vi, this message translates to:
  /// **'Đã xảy ra lỗi khi tải dữ liệu. Vui lòng thử lại.'**
  String get errorLoadingData;

  /// No description provided for @save.
  ///
  /// In vi, this message translates to:
  /// **'Lưu lại'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In vi, this message translates to:
  /// **'Hủy'**
  String get cancel;

  /// No description provided for @edit.
  ///
  /// In vi, this message translates to:
  /// **'Chỉnh sửa'**
  String get edit;

  /// No description provided for @delete.
  ///
  /// In vi, this message translates to:
  /// **'Xóa'**
  String get delete;

  /// No description provided for @add.
  ///
  /// In vi, this message translates to:
  /// **'Thêm mới'**
  String get add;

  /// No description provided for @share.
  ///
  /// In vi, this message translates to:
  /// **'Chia sẻ'**
  String get share;

  /// No description provided for @search.
  ///
  /// In vi, this message translates to:
  /// **'Tìm kiếm...'**
  String get search;

  /// No description provided for @loading.
  ///
  /// In vi, this message translates to:
  /// **'Đang tải dữ liệu...'**
  String get loading;

  /// No description provided for @error.
  ///
  /// In vi, this message translates to:
  /// **'Đã có lỗi xảy ra'**
  String get error;

  /// No description provided for @tryAgain.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get tryAgain;

  /// No description provided for @retry.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get retry;

  /// No description provided for @success.
  ///
  /// In vi, this message translates to:
  /// **'Thành công'**
  String get success;

  /// No description provided for @confirm.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận'**
  String get confirm;

  /// No description provided for @close.
  ///
  /// In vi, this message translates to:
  /// **'Đóng'**
  String get close;

  /// No description provided for @back.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại'**
  String get back;

  /// No description provided for @next.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục'**
  String get next;

  /// No description provided for @finish.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn tất'**
  String get finish;

  /// No description provided for @update.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật'**
  String get update;

  /// No description provided for @submit.
  ///
  /// In vi, this message translates to:
  /// **'Gửi đi'**
  String get submit;

  /// No description provided for @clear.
  ///
  /// In vi, this message translates to:
  /// **'Xóa hết'**
  String get clear;

  /// No description provided for @filter.
  ///
  /// In vi, this message translates to:
  /// **'Bộ lọc'**
  String get filter;

  /// No description provided for @all.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả'**
  String get all;

  /// No description provided for @viewAll.
  ///
  /// In vi, this message translates to:
  /// **'Xem tất cả'**
  String get viewAll;

  /// No description provided for @details.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết'**
  String get details;

  /// No description provided for @status.
  ///
  /// In vi, this message translates to:
  /// **'Trạng thái'**
  String get status;

  /// No description provided for @notes.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú'**
  String get notes;

  /// No description provided for @optional.
  ///
  /// In vi, this message translates to:
  /// **'Không bắt buộc'**
  String get optional;

  /// No description provided for @required.
  ///
  /// In vi, this message translates to:
  /// **'Bắt buộc'**
  String get required;

  /// No description provided for @yes.
  ///
  /// In vi, this message translates to:
  /// **'Có'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In vi, this message translates to:
  /// **'Không'**
  String get no;

  /// No description provided for @create.
  ///
  /// In vi, this message translates to:
  /// **'Tạo mới'**
  String get create;

  /// No description provided for @date.
  ///
  /// In vi, this message translates to:
  /// **'Ngày'**
  String get date;

  /// No description provided for @summary.
  ///
  /// In vi, this message translates to:
  /// **'Tóm tắt & Kết luận'**
  String get summary;

  /// No description provided for @members.
  ///
  /// In vi, this message translates to:
  /// **'Thành viên'**
  String get members;

  /// No description provided for @permissions.
  ///
  /// In vi, this message translates to:
  /// **'Phân quyền'**
  String get permissions;

  /// No description provided for @send.
  ///
  /// In vi, this message translates to:
  /// **'Gửi'**
  String get send;

  /// No description provided for @loginTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập'**
  String get loginTitle;

  /// No description provided for @loginWelcome.
  ///
  /// In vi, this message translates to:
  /// **'Chào mừng trở lại!'**
  String get loginWelcome;

  /// No description provided for @loginSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Nhập số điện thoại và mật khẩu của bạn để tiếp tục'**
  String get loginSubtitle;

  /// No description provided for @phoneNumber.
  ///
  /// In vi, this message translates to:
  /// **'Số điện thoại'**
  String get phoneNumber;

  /// No description provided for @password.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu'**
  String get password;

  /// No description provided for @rememberMe.
  ///
  /// In vi, this message translates to:
  /// **'Ghi nhớ đăng nhập'**
  String get rememberMe;

  /// No description provided for @forgotPassword.
  ///
  /// In vi, this message translates to:
  /// **'Quên mật khẩu?'**
  String get forgotPassword;

  /// No description provided for @orLoginWith.
  ///
  /// In vi, this message translates to:
  /// **'Hoặc đăng nhập bằng'**
  String get orLoginWith;

  /// No description provided for @dontHaveAccount.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có tài khoản?'**
  String get dontHaveAccount;

  /// No description provided for @registerNow.
  ///
  /// In vi, this message translates to:
  /// **'Đăng ký ngay'**
  String get registerNow;

  /// No description provided for @loginButton.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập'**
  String get loginButton;

  /// No description provided for @loginAsPatient.
  ///
  /// In vi, this message translates to:
  /// **'Bệnh nhân / Người dùng'**
  String get loginAsPatient;

  /// No description provided for @loginAsDoctor.
  ///
  /// In vi, this message translates to:
  /// **'Bác sĩ Chuyên khoa'**
  String get loginAsDoctor;

  /// No description provided for @loginAsCaregiver.
  ///
  /// In vi, this message translates to:
  /// **'Người chăm sóc'**
  String get loginAsCaregiver;

  /// No description provided for @registerTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tạo tài khoản mới'**
  String get registerTitle;

  /// No description provided for @registerSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Đăng ký để bắt đầu quản lý sức khỏe gia đình bạn'**
  String get registerSubtitle;

  /// No description provided for @fullName.
  ///
  /// In vi, this message translates to:
  /// **'Họ và tên'**
  String get fullName;

  /// No description provided for @confirmPassword.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận mật khẩu'**
  String get confirmPassword;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In vi, this message translates to:
  /// **'Đã có tài khoản?'**
  String get alreadyHaveAccount;

  /// No description provided for @agreeToTerms.
  ///
  /// In vi, this message translates to:
  /// **'Tôi đồng ý với Điều khoản dịch vụ và Chính sách bảo mật'**
  String get agreeToTerms;

  /// No description provided for @forgotPasswordTitle.
  ///
  /// In vi, this message translates to:
  /// **'Khôi phục mật khẩu'**
  String get forgotPasswordTitle;

  /// No description provided for @forgotPasswordSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Nhập số điện thoại đã đăng ký để nhận mã OTP xác thực'**
  String get forgotPasswordSubtitle;

  /// No description provided for @sendOtp.
  ///
  /// In vi, this message translates to:
  /// **'Gửi mã OTP'**
  String get sendOtp;

  /// No description provided for @enterOtp.
  ///
  /// In vi, this message translates to:
  /// **'Nhập mã OTP'**
  String get enterOtp;

  /// No description provided for @verifyOtp.
  ///
  /// In vi, this message translates to:
  /// **'Xác thực OTP'**
  String get verifyOtp;

  /// No description provided for @resetPassword.
  ///
  /// In vi, this message translates to:
  /// **'Đặt lại mật khẩu'**
  String get resetPassword;

  /// No description provided for @newPassword.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu mới'**
  String get newPassword;

  /// No description provided for @otpResendIn.
  ///
  /// In vi, this message translates to:
  /// **'Gửi lại sau {seconds}s'**
  String otpResendIn(int seconds);

  /// No description provided for @resendOtp.
  ///
  /// In vi, this message translates to:
  /// **'Gửi lại mã OTP'**
  String get resendOtp;

  /// No description provided for @invalidPhoneError.
  ///
  /// In vi, this message translates to:
  /// **'Số điện thoại không hợp lệ.'**
  String get invalidPhoneError;

  /// No description provided for @invalidPasswordError.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu phải có ít nhất 8 ký tự.'**
  String get invalidPasswordError;

  /// No description provided for @serverConnectionError.
  ///
  /// In vi, this message translates to:
  /// **'Không thể kết nối đến máy chủ.\nVui lòng kiểm tra lại kết nối mạng.'**
  String get serverConnectionError;

  /// No description provided for @accountLockedError.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản của bạn tạm thời bị khóa.\nVui lòng liên hệ bộ phận hỗ trợ.'**
  String get accountLockedError;

  /// No description provided for @invalidCredentialsError.
  ///
  /// In vi, this message translates to:
  /// **'Số điện thoại hoặc mật khẩu không chính xác.'**
  String get invalidCredentialsError;

  /// No description provided for @cabinetTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tủ thuốc'**
  String get cabinetTitle;

  /// No description provided for @familyCabinetTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tủ thuốc chung'**
  String get familyCabinetTitle;

  /// No description provided for @prescriptionsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đơn thuốc'**
  String get prescriptionsTitle;

  /// No description provided for @prescriptionTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đơn thuốc'**
  String get prescriptionTitle;

  /// No description provided for @otcMedicinesTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thuốc không kê đơn'**
  String get otcMedicinesTitle;

  /// No description provided for @emptyCabinet.
  ///
  /// In vi, this message translates to:
  /// **'Tủ thuốc trống'**
  String get emptyCabinet;

  /// No description provided for @emptyCabinetTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tủ thuốc trống'**
  String get emptyCabinetTitle;

  /// No description provided for @emptyCabinetDesc.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có loại thuốc nào được thêm vào.'**
  String get emptyCabinetDesc;

  /// No description provided for @emptyPrescriptions.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có đơn thuốc nào được lưu.'**
  String get emptyPrescriptions;

  /// No description provided for @medicinePrescription.
  ///
  /// In vi, this message translates to:
  /// **'Thuốc kê đơn'**
  String get medicinePrescription;

  /// No description provided for @medicineOTC.
  ///
  /// In vi, this message translates to:
  /// **'Thuốc không kê đơn & TPCN'**
  String get medicineOTC;

  /// No description provided for @medicineCustom.
  ///
  /// In vi, this message translates to:
  /// **'Thuốc tự tạo'**
  String get medicineCustom;

  /// No description provided for @medicineType.
  ///
  /// In vi, this message translates to:
  /// **'Loại thuốc'**
  String get medicineType;

  /// No description provided for @typePrescription.
  ///
  /// In vi, this message translates to:
  /// **'Thuốc kê đơn'**
  String get typePrescription;

  /// No description provided for @typeOTC.
  ///
  /// In vi, this message translates to:
  /// **'Thuốc không kê đơn'**
  String get typeOTC;

  /// No description provided for @addMedicineTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thêm thuốc mới'**
  String get addMedicineTitle;

  /// No description provided for @medicineDetailTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết thuốc'**
  String get medicineDetailTitle;

  /// No description provided for @medicineNotFound.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy thuốc'**
  String get medicineNotFound;

  /// No description provided for @selectType.
  ///
  /// In vi, this message translates to:
  /// **'Chọn loại thuốc'**
  String get selectType;

  /// No description provided for @medicineName.
  ///
  /// In vi, this message translates to:
  /// **'Tên thuốc'**
  String get medicineName;

  /// No description provided for @quantity.
  ///
  /// In vi, this message translates to:
  /// **'Số lượng trong tủ'**
  String get quantity;

  /// No description provided for @unit.
  ///
  /// In vi, this message translates to:
  /// **'Đơn vị tính'**
  String get unit;

  /// No description provided for @dosage.
  ///
  /// In vi, this message translates to:
  /// **'Liều dùng mỗi lần'**
  String get dosage;

  /// No description provided for @frequency.
  ///
  /// In vi, this message translates to:
  /// **'Tần suất uống'**
  String get frequency;

  /// No description provided for @duration.
  ///
  /// In vi, this message translates to:
  /// **'Thời gian dùng (ngày)'**
  String get duration;

  /// No description provided for @reminders.
  ///
  /// In vi, this message translates to:
  /// **'Lịch nhắc uống thuốc'**
  String get reminders;

  /// No description provided for @saveMedicine.
  ///
  /// In vi, this message translates to:
  /// **'Lưu thông tin thuốc'**
  String get saveMedicine;

  /// No description provided for @scanPrescription.
  ///
  /// In vi, this message translates to:
  /// **'Quét đơn thuốc (AI OCR)'**
  String get scanPrescription;

  /// No description provided for @scanOCR.
  ///
  /// In vi, this message translates to:
  /// **'Quét tài liệu / OCR'**
  String get scanOCR;

  /// No description provided for @ocrScanDescription.
  ///
  /// In vi, this message translates to:
  /// **'Tự động nhận diện đơn thuốc qua Camera AI'**
  String get ocrScanDescription;

  /// No description provided for @ocrScanningSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Tự động quét và điền thông tin'**
  String get ocrScanningSubtitle;

  /// No description provided for @ocrExtracting.
  ///
  /// In vi, this message translates to:
  /// **'AI đang trích xuất đơn thuốc...'**
  String get ocrExtracting;

  /// No description provided for @ocrReviewTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận kết quả OCR'**
  String get ocrReviewTitle;

  /// No description provided for @ocrExtractedDesc.
  ///
  /// In vi, this message translates to:
  /// **'AI đã trích xuất các thông tin dưới đây từ tài liệu. Vui lòng kiểm tra kỹ trước khi điền.'**
  String get ocrExtractedDesc;

  /// No description provided for @ocrSuccess.
  ///
  /// In vi, this message translates to:
  /// **'Đã trích xuất thông tin đơn thuốc thành công.'**
  String get ocrSuccess;

  /// No description provided for @confirmOcrTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận kết quả nhận diện'**
  String get confirmOcrTitle;

  /// No description provided for @confirmOcrDescription.
  ///
  /// In vi, this message translates to:
  /// **'AI đã trích xuất các thông tin bên dưới. Bạn có thể chỉnh sửa lại trước khi lưu.'**
  String get confirmOcrDescription;

  /// No description provided for @lowStockWarning.
  ///
  /// In vi, this message translates to:
  /// **'Sắp hết! Còn lại:'**
  String get lowStockWarning;

  /// No description provided for @stockWarning.
  ///
  /// In vi, this message translates to:
  /// **'Thuốc sắp hết (còn {count} {unit})'**
  String stockWarning(int count, String unit);

  /// No description provided for @expiredWarning.
  ///
  /// In vi, this message translates to:
  /// **'ĐÃ HẾT HẠN - KHÔNG ĐƯỢC UỐNG'**
  String get expiredWarning;

  /// No description provided for @nearExpiryWarning.
  ///
  /// In vi, this message translates to:
  /// **'Sắp hết hạn (còn {days} ngày)'**
  String nearExpiryWarning(int days);

  /// No description provided for @inStock.
  ///
  /// In vi, this message translates to:
  /// **'Còn hàng'**
  String get inStock;

  /// No description provided for @outOfStock.
  ///
  /// In vi, this message translates to:
  /// **'Hết hàng'**
  String get outOfStock;

  /// No description provided for @expiryDate.
  ///
  /// In vi, this message translates to:
  /// **'Hạn sử dụng'**
  String get expiryDate;

  /// No description provided for @mfgDate.
  ///
  /// In vi, this message translates to:
  /// **'Ngày sản xuất'**
  String get mfgDate;

  /// No description provided for @instructions.
  ///
  /// In vi, this message translates to:
  /// **'Hướng dẫn sử dụng'**
  String get instructions;

  /// No description provided for @sideEffects.
  ///
  /// In vi, this message translates to:
  /// **'Tác dụng phụ & Lưu ý'**
  String get sideEffects;

  /// No description provided for @storageLocation.
  ///
  /// In vi, this message translates to:
  /// **'Vị trí bảo quản'**
  String get storageLocation;

  /// No description provided for @addStock.
  ///
  /// In vi, this message translates to:
  /// **'Thêm thuốc vào tủ'**
  String get addStock;

  /// No description provided for @addStockSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Nhập số lượng bạn mới mua thêm.'**
  String get addStockSubtitle;

  /// No description provided for @editStock.
  ///
  /// In vi, this message translates to:
  /// **'Chỉnh sửa số lượng'**
  String get editStock;

  /// No description provided for @historyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lịch sử dùng thuốc'**
  String get historyTitle;

  /// No description provided for @subtractStock.
  ///
  /// In vi, this message translates to:
  /// **'Trừ số lượng tồn'**
  String get subtractStock;

  /// No description provided for @stockUpdated.
  ///
  /// In vi, this message translates to:
  /// **'Đã cập nhật số lượng thuốc trong kho.'**
  String get stockUpdated;

  /// No description provided for @deleteMedicineConfirmTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xóa thuốc này khỏi tủ?'**
  String get deleteMedicineConfirmTitle;

  /// No description provided for @deleteMedicineConfirmDesc.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có chắc chắn muốn xóa loại thuốc này? Mọi lịch nhắc nhở liên quan sẽ bị hủy bỏ.'**
  String get deleteMedicineConfirmDesc;

  /// No description provided for @addPrescriptionTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thêm đơn thuốc mới'**
  String get addPrescriptionTitle;

  /// No description provided for @prescriptionDetailTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết đơn thuốc'**
  String get prescriptionDetailTitle;

  /// No description provided for @prescriptionDate.
  ///
  /// In vi, this message translates to:
  /// **'Ngày kê đơn'**
  String get prescriptionDate;

  /// No description provided for @prescriptionName.
  ///
  /// In vi, this message translates to:
  /// **'Tên đơn thuốc'**
  String get prescriptionName;

  /// No description provided for @doctor.
  ///
  /// In vi, this message translates to:
  /// **'Bác sĩ'**
  String get doctor;

  /// No description provided for @doctorName.
  ///
  /// In vi, this message translates to:
  /// **'Bác sĩ kê đơn'**
  String get doctorName;

  /// No description provided for @hospitalName.
  ///
  /// In vi, this message translates to:
  /// **'Bệnh viện / Phòng khám'**
  String get hospitalName;

  /// No description provided for @diagnosis.
  ///
  /// In vi, this message translates to:
  /// **'Chẩn đoán bệnh'**
  String get diagnosis;

  /// No description provided for @examDate.
  ///
  /// In vi, this message translates to:
  /// **'Ngày khám'**
  String get examDate;

  /// No description provided for @prescriptionDetails.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết đơn thuốc'**
  String get prescriptionDetails;

  /// No description provided for @drugList.
  ///
  /// In vi, this message translates to:
  /// **'Danh sách thuốc trong đơn'**
  String get drugList;

  /// No description provided for @addDrugToPrescription.
  ///
  /// In vi, this message translates to:
  /// **'+ Thêm thuốc vào đơn'**
  String get addDrugToPrescription;

  /// No description provided for @editPrescription.
  ///
  /// In vi, this message translates to:
  /// **'Chỉnh sửa đơn thuốc'**
  String get editPrescription;

  /// No description provided for @deletePrescriptionConfirmTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xóa đơn thuốc này?'**
  String get deletePrescriptionConfirmTitle;

  /// No description provided for @deletePrescriptionConfirmDesc.
  ///
  /// In vi, this message translates to:
  /// **'Hành động này không thể hoàn tác.'**
  String get deletePrescriptionConfirmDesc;

  /// No description provided for @takeNow.
  ///
  /// In vi, this message translates to:
  /// **'Đã uống'**
  String get takeNow;

  /// No description provided for @skipDose.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ qua'**
  String get skipDose;

  /// No description provided for @snooze10Min.
  ///
  /// In vi, this message translates to:
  /// **'Nhắc lại sau 10p'**
  String get snooze10Min;

  /// No description provided for @morning.
  ///
  /// In vi, this message translates to:
  /// **'Sáng'**
  String get morning;

  /// No description provided for @noon.
  ///
  /// In vi, this message translates to:
  /// **'Trưa'**
  String get noon;

  /// No description provided for @afternoon.
  ///
  /// In vi, this message translates to:
  /// **'Chiều'**
  String get afternoon;

  /// No description provided for @evening.
  ///
  /// In vi, this message translates to:
  /// **'Tối'**
  String get evening;

  /// No description provided for @takenAt.
  ///
  /// In vi, this message translates to:
  /// **'Đã uống lúc {time}'**
  String takenAt(String time);

  /// No description provided for @scheduledAt.
  ///
  /// In vi, this message translates to:
  /// **'Lịch uống lúc {time}'**
  String scheduledAt(String time);

  /// No description provided for @takenLate.
  ///
  /// In vi, this message translates to:
  /// **'Uống trễ'**
  String get takenLate;

  /// No description provided for @missedDose.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ lỡ'**
  String get missedDose;

  /// No description provided for @streakDays.
  ///
  /// In vi, this message translates to:
  /// **'{days} ngày'**
  String streakDays(int days);

  /// No description provided for @streakTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chuỗi tuân thủ'**
  String get streakTitle;

  /// No description provided for @streakSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Uống thuốc đúng giờ để duy trì chuỗi kỷ lục của bạn'**
  String get streakSubtitle;

  /// No description provided for @moodTitle.
  ///
  /// In vi, this message translates to:
  /// **'Hôm nay bạn cảm thấy thế nào?'**
  String get moodTitle;

  /// No description provided for @moodGreat.
  ///
  /// In vi, this message translates to:
  /// **'Rất tốt'**
  String get moodGreat;

  /// No description provided for @moodGood.
  ///
  /// In vi, this message translates to:
  /// **'Tốt'**
  String get moodGood;

  /// No description provided for @moodOkay.
  ///
  /// In vi, this message translates to:
  /// **'Bình thường'**
  String get moodOkay;

  /// No description provided for @moodBad.
  ///
  /// In vi, this message translates to:
  /// **'Mệt mỏi'**
  String get moodBad;

  /// No description provided for @moodAwful.
  ///
  /// In vi, this message translates to:
  /// **'Đau ốm'**
  String get moodAwful;

  /// No description provided for @upcomingSchedules.
  ///
  /// In vi, this message translates to:
  /// **'Lịch uống sắp tới'**
  String get upcomingSchedules;

  /// No description provided for @quickActions.
  ///
  /// In vi, this message translates to:
  /// **'Phím tắt nhanh'**
  String get quickActions;

  /// No description provided for @addMedicineAction.
  ///
  /// In vi, this message translates to:
  /// **'Thêm thuốc'**
  String get addMedicineAction;

  /// No description provided for @scanPrescriptionAction.
  ///
  /// In vi, this message translates to:
  /// **'Quét đơn'**
  String get scanPrescriptionAction;

  /// No description provided for @createScheduleAction.
  ///
  /// In vi, this message translates to:
  /// **'Tạo lịch'**
  String get createScheduleAction;

  /// No description provided for @addMemberAction.
  ///
  /// In vi, this message translates to:
  /// **'Thêm người'**
  String get addMemberAction;

  /// No description provided for @doctorsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bác sĩ của tôi'**
  String get doctorsTitle;

  /// No description provided for @emptyDoctors.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có bác sĩ hoạt động trong chuyên khoa này.'**
  String get emptyDoctors;

  /// No description provided for @viewProfile.
  ///
  /// In vi, this message translates to:
  /// **'Xem hồ sơ'**
  String get viewProfile;

  /// No description provided for @chat.
  ///
  /// In vi, this message translates to:
  /// **'Tin nhắn & Tư vấn'**
  String get chat;

  /// No description provided for @chatPlaceholder.
  ///
  /// In vi, this message translates to:
  /// **'Nhập tin nhắn...'**
  String get chatPlaceholder;

  /// No description provided for @searchPlaceholder.
  ///
  /// In vi, this message translates to:
  /// **'Tìm bác sĩ, chuyên khoa, bệnh viện...'**
  String get searchPlaceholder;

  /// No description provided for @shareRecord.
  ///
  /// In vi, this message translates to:
  /// **'Chia sẻ hồ sơ'**
  String get shareRecord;

  /// No description provided for @verifiedDoctor.
  ///
  /// In vi, this message translates to:
  /// **'Bác sĩ chuyên khoa đã xác thực'**
  String get verifiedDoctor;

  /// No description provided for @chatUnavailable.
  ///
  /// In vi, this message translates to:
  /// **'Chưa mở chat'**
  String get chatUnavailable;

  /// No description provided for @lockChatDescription.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chỉ có thể gửi tin nhắn khi kết nối ở trạng thái Hoạt động.'**
  String get lockChatDescription;

  /// No description provided for @requestConnection.
  ///
  /// In vi, this message translates to:
  /// **'Gửi yêu cầu kết nối'**
  String get requestConnection;

  /// No description provided for @pendingRequest.
  ///
  /// In vi, this message translates to:
  /// **'Đang chờ bác sĩ xác nhận...'**
  String get pendingRequest;

  /// No description provided for @updatePermissions.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật phân quyền dữ liệu'**
  String get updatePermissions;

  /// No description provided for @consentTitle.
  ///
  /// In vi, this message translates to:
  /// **'Quyền truy cập & Chia sẻ dữ liệu'**
  String get consentTitle;

  /// No description provided for @disconnect.
  ///
  /// In vi, this message translates to:
  /// **'Ngắt kết nối'**
  String get disconnect;

  /// No description provided for @confirmDisconnectTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ngắt kết nối với Bác sĩ?'**
  String get confirmDisconnectTitle;

  /// No description provided for @confirmDisconnectDesc.
  ///
  /// In vi, this message translates to:
  /// **'Bác sĩ sẽ mất toàn bộ quyền xem hồ sơ và cuộc trò chuyện sẽ đóng lại.'**
  String get confirmDisconnectDesc;

  /// No description provided for @shareMedicalRecord.
  ///
  /// In vi, this message translates to:
  /// **'Chia sẻ hồ sơ bệnh án'**
  String get shareMedicalRecord;

  /// No description provided for @shareMedications.
  ///
  /// In vi, this message translates to:
  /// **'Chia sẻ tủ thuốc cá nhân'**
  String get shareMedications;

  /// No description provided for @shareLabResults.
  ///
  /// In vi, this message translates to:
  /// **'Chia sẻ kết quả xét nghiệm'**
  String get shareLabResults;

  /// No description provided for @addMember.
  ///
  /// In vi, this message translates to:
  /// **'Thêm thành viên'**
  String get addMember;

  /// No description provided for @editMember.
  ///
  /// In vi, this message translates to:
  /// **'Sửa thành viên'**
  String get editMember;

  /// No description provided for @deleteMember.
  ///
  /// In vi, this message translates to:
  /// **'Xóa thành viên'**
  String get deleteMember;

  /// No description provided for @roleManager.
  ///
  /// In vi, this message translates to:
  /// **'Người quản lý gia đình'**
  String get roleManager;

  /// No description provided for @roleMember.
  ///
  /// In vi, this message translates to:
  /// **'Thành viên'**
  String get roleMember;

  /// No description provided for @roleCaregiver.
  ///
  /// In vi, this message translates to:
  /// **'Người chăm sóc'**
  String get roleCaregiver;

  /// No description provided for @roleDependent.
  ///
  /// In vi, this message translates to:
  /// **'Người phụ thuộc'**
  String get roleDependent;

  /// No description provided for @appSettings.
  ///
  /// In vi, this message translates to:
  /// **'Cài đặt ứng dụng'**
  String get appSettings;

  /// No description provided for @textSize.
  ///
  /// In vi, this message translates to:
  /// **'Cỡ chữ hiển thị'**
  String get textSize;

  /// No description provided for @textSizeSmall.
  ///
  /// In vi, this message translates to:
  /// **'Nhỏ'**
  String get textSizeSmall;

  /// No description provided for @textSizeMedium.
  ///
  /// In vi, this message translates to:
  /// **'Vừa'**
  String get textSizeMedium;

  /// No description provided for @textSizeLarge.
  ///
  /// In vi, this message translates to:
  /// **'Lớn'**
  String get textSizeLarge;

  /// No description provided for @language.
  ///
  /// In vi, this message translates to:
  /// **'Ngôn ngữ'**
  String get language;

  /// No description provided for @languageVi.
  ///
  /// In vi, this message translates to:
  /// **'Tiếng Việt (VI)'**
  String get languageVi;

  /// No description provided for @languageEn.
  ///
  /// In vi, this message translates to:
  /// **'English (EN)'**
  String get languageEn;

  /// No description provided for @messagesTab.
  ///
  /// In vi, this message translates to:
  /// **'Tin nhắn'**
  String get messagesTab;

  /// No description provided for @doctorsTab.
  ///
  /// In vi, this message translates to:
  /// **'Bác sĩ'**
  String get doctorsTab;

  /// No description provided for @postsTab.
  ///
  /// In vi, this message translates to:
  /// **'Diễn đàn'**
  String get postsTab;

  /// No description provided for @healthProfileTitle.
  ///
  /// In vi, this message translates to:
  /// **'Sức khỏe'**
  String get healthProfileTitle;

  /// No description provided for @vitalsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ số sinh tồn'**
  String get vitalsTitle;

  /// No description provided for @bloodPressure.
  ///
  /// In vi, this message translates to:
  /// **'Huyết áp'**
  String get bloodPressure;

  /// No description provided for @heartRate.
  ///
  /// In vi, this message translates to:
  /// **'Nhịp tim'**
  String get heartRate;

  /// No description provided for @bloodSugar.
  ///
  /// In vi, this message translates to:
  /// **'Đường huyết'**
  String get bloodSugar;

  /// No description provided for @bloodType.
  ///
  /// In vi, this message translates to:
  /// **'Nhóm máu'**
  String get bloodType;

  /// No description provided for @allergies.
  ///
  /// In vi, this message translates to:
  /// **'Dị ứng / Chống chỉ định'**
  String get allergies;

  /// No description provided for @weight.
  ///
  /// In vi, this message translates to:
  /// **'Cân nặng'**
  String get weight;

  /// No description provided for @height.
  ///
  /// In vi, this message translates to:
  /// **'Chiều cao'**
  String get height;

  /// No description provided for @bmi.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ số BMI'**
  String get bmi;

  /// No description provided for @spo2.
  ///
  /// In vi, this message translates to:
  /// **'Nồng độ oxy SpO2'**
  String get spo2;

  /// No description provided for @temperature.
  ///
  /// In vi, this message translates to:
  /// **'Thân nhiệt'**
  String get temperature;

  /// No description provided for @vaccinesTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lịch sử tiêm chủng'**
  String get vaccinesTitle;

  /// No description provided for @vaccineScheduleTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lịch hẹn tiêm chủng'**
  String get vaccineScheduleTitle;

  /// No description provided for @vaccineHistoryTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lịch sử tiêm chủng'**
  String get vaccineHistoryTitle;

  /// No description provided for @vaccineDetailTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết tiêm chủng'**
  String get vaccineDetailTitle;

  /// No description provided for @emptyVaccines.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có dữ liệu tiêm chủng.'**
  String get emptyVaccines;

  /// No description provided for @addVaccineTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thêm mũi tiêm mới'**
  String get addVaccineTitle;

  /// No description provided for @vaccineName.
  ///
  /// In vi, this message translates to:
  /// **'Tên vắc xin'**
  String get vaccineName;

  /// No description provided for @vaccineDate.
  ///
  /// In vi, this message translates to:
  /// **'Ngày tiêm'**
  String get vaccineDate;

  /// No description provided for @nextDoseDate.
  ///
  /// In vi, this message translates to:
  /// **'Ngày tiêm mũi tiếp theo'**
  String get nextDoseDate;

  /// No description provided for @batchNumber.
  ///
  /// In vi, this message translates to:
  /// **'Số lô (Batch)'**
  String get batchNumber;

  /// No description provided for @location.
  ///
  /// In vi, this message translates to:
  /// **'Nơi tiêm chủng'**
  String get location;

  /// No description provided for @reactions.
  ///
  /// In vi, this message translates to:
  /// **'Phản ứng sau tiêm'**
  String get reactions;

  /// No description provided for @statusScheduled.
  ///
  /// In vi, this message translates to:
  /// **'Hẹn lịch tiêm'**
  String get statusScheduled;

  /// No description provided for @statusCompleted.
  ///
  /// In vi, this message translates to:
  /// **'Đã tiêm'**
  String get statusCompleted;

  /// No description provided for @statusNormal.
  ///
  /// In vi, this message translates to:
  /// **'Bình thường'**
  String get statusNormal;

  /// No description provided for @statusWarning.
  ///
  /// In vi, this message translates to:
  /// **'Bất thường'**
  String get statusWarning;

  /// No description provided for @labResultsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Kết quả xét nghiệm'**
  String get labResultsTitle;

  /// No description provided for @emptyLabResults.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có kết quả xét nghiệm nào.'**
  String get emptyLabResults;

  /// No description provided for @emptyLabResultsDesc.
  ///
  /// In vi, this message translates to:
  /// **'Nhấn vào biểu tượng \'+\' để thêm kết quả hoặc quét tài liệu.'**
  String get emptyLabResultsDesc;

  /// No description provided for @addLabResultTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thêm kết quả xét nghiệm'**
  String get addLabResultTitle;

  /// No description provided for @labResultName.
  ///
  /// In vi, this message translates to:
  /// **'Tên xét nghiệm'**
  String get labResultName;

  /// No description provided for @testName.
  ///
  /// In vi, this message translates to:
  /// **'Tên xét nghiệm'**
  String get testName;

  /// No description provided for @testDate.
  ///
  /// In vi, this message translates to:
  /// **'Ngày làm xét nghiệm'**
  String get testDate;

  /// No description provided for @resultValue.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ số kết quả'**
  String get resultValue;

  /// No description provided for @normalRange.
  ///
  /// In vi, this message translates to:
  /// **'Khoảng tham chiếu chuẩn'**
  String get normalRange;

  /// No description provided for @doctorCenterTitle.
  ///
  /// In vi, this message translates to:
  /// **'Trung tâm Bác sĩ'**
  String get doctorCenterTitle;

  /// No description provided for @specialtyDoctorsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bác sĩ theo Chuyên khoa'**
  String get specialtyDoctorsTitle;

  /// No description provided for @allergiesTitle.
  ///
  /// In vi, this message translates to:
  /// **'Dị ứng thuốc & Thực phẩm'**
  String get allergiesTitle;

  /// No description provided for @noAllergies.
  ///
  /// In vi, this message translates to:
  /// **'Không ghi nhận dị ứng'**
  String get noAllergies;

  /// No description provided for @medicalConditionsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bệnh lý nền'**
  String get medicalConditionsTitle;

  /// No description provided for @familyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Gia đình của tôi'**
  String get familyTitle;

  /// No description provided for @emptyFamilyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tham gia gia đình nào'**
  String get emptyFamilyTitle;

  /// No description provided for @emptyFamilyDesc.
  ///
  /// In vi, this message translates to:
  /// **'Tạo hoặc tham gia nhóm gia đình để chia sẻ tủ thuốc và theo dõi sức khỏe người thân.'**
  String get emptyFamilyDesc;

  /// No description provided for @addFamily.
  ///
  /// In vi, this message translates to:
  /// **'Tạo nhóm gia đình'**
  String get addFamily;

  /// No description provided for @createFamilyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tạo nhóm Gia đình mới'**
  String get createFamilyTitle;

  /// No description provided for @familyMembers.
  ///
  /// In vi, this message translates to:
  /// **'Danh sách thành viên'**
  String get familyMembers;

  /// No description provided for @addMemberTitle.
  ///
  /// In vi, this message translates to:
  /// **'Mời thành viên mới'**
  String get addMemberTitle;

  /// No description provided for @inviteCode.
  ///
  /// In vi, this message translates to:
  /// **'Mã mời tham gia'**
  String get inviteCode;

  /// No description provided for @copyCode.
  ///
  /// In vi, this message translates to:
  /// **'Sao chép mã'**
  String get copyCode;

  /// No description provided for @shareCode.
  ///
  /// In vi, this message translates to:
  /// **'Chia sẻ mã mời'**
  String get shareCode;

  /// No description provided for @dependentProfile.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ Người phụ thuộc'**
  String get dependentProfile;

  /// No description provided for @sharedCabinetTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tủ thuốc chung gia đình'**
  String get sharedCabinetTitle;

  /// No description provided for @managePermissionsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Phân quyền quản lý'**
  String get managePermissionsTitle;

  /// No description provided for @canManage.
  ///
  /// In vi, this message translates to:
  /// **'Quyền đại diện quản lý thuốc'**
  String get canManage;

  /// No description provided for @canView.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ xem'**
  String get canView;

  /// No description provided for @permissionUpdated.
  ///
  /// In vi, this message translates to:
  /// **'Đã cập nhật phân quyền thành công.'**
  String get permissionUpdated;

  /// No description provided for @removeMemberConfirmTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xóa thành viên khỏi gia đình?'**
  String get removeMemberConfirmTitle;

  /// No description provided for @removeMemberConfirmDesc.
  ///
  /// In vi, this message translates to:
  /// **'Thành viên này sẽ không còn quyền truy cập tủ thuốc chung.'**
  String get removeMemberConfirmDesc;

  /// No description provided for @caregiverAlertTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cảnh báo Người thân Khẩn cấp'**
  String get caregiverAlertTitle;

  /// No description provided for @caregiverAlertDesc.
  ///
  /// In vi, this message translates to:
  /// **'Người thân của bạn đã bỏ lỡ 2 liều thuốc liên tiếp!'**
  String get caregiverAlertDesc;

  /// No description provided for @aiTitle.
  ///
  /// In vi, this message translates to:
  /// **'Trợ lý Dược AI'**
  String get aiTitle;

  /// No description provided for @aiAssistant.
  ///
  /// In vi, this message translates to:
  /// **'Trợ lý Sức khỏe AI'**
  String get aiAssistant;

  /// No description provided for @aiPlaceholder.
  ///
  /// In vi, this message translates to:
  /// **'Nhập câu hỏi cho AI về sức khỏe hoặc thuốc...'**
  String get aiPlaceholder;

  /// No description provided for @aiSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Giải đáp thắc mắc về thuốc từ Dược thư chính thống'**
  String get aiSubtitle;

  /// No description provided for @aiConsentTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cấp quyền Dữ liệu Phiên (24 Giờ)'**
  String get aiConsentTitle;

  /// No description provided for @aiConsentDesc.
  ///
  /// In vi, this message translates to:
  /// **'Để hỗ trợ chính xác, Trợ lý AI cần quyền truy cập tạm thời vào các thông tin sức khỏe sau:'**
  String get aiConsentDesc;

  /// No description provided for @aiConsent24hNotice.
  ///
  /// In vi, this message translates to:
  /// **'Quyền truy cập chỉ có hiệu lực trong 24 giờ và mặc định là TẮT (Privacy-by-Default).'**
  String get aiConsent24hNotice;

  /// No description provided for @scopeMedicines.
  ///
  /// In vi, this message translates to:
  /// **'Danh mục thuốc đang dùng trong Tủ thuốc'**
  String get scopeMedicines;

  /// No description provided for @scopePrescriptions.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin các Đơn thuốc điều trị'**
  String get scopePrescriptions;

  /// No description provided for @scopeLabResults.
  ///
  /// In vi, this message translates to:
  /// **'Kết quả xét nghiệm gần đây'**
  String get scopeLabResults;

  /// No description provided for @scopeConditions.
  ///
  /// In vi, this message translates to:
  /// **'Bệnh lý nền và tiền sử dị ứng'**
  String get scopeConditions;

  /// No description provided for @startSession24h.
  ///
  /// In vi, this message translates to:
  /// **'Bắt đầu phiên hỏi đáp (24h)'**
  String get startSession24h;

  /// No description provided for @aiDisclaimer.
  ///
  /// In vi, this message translates to:
  /// **'Lưu ý: Trợ lý AI chỉ cung cấp thông tin tham khảo từ Dược thư, không thay thế chẩn đoán và chỉ định của Bác sĩ.'**
  String get aiDisclaimer;

  /// No description provided for @aiInputPlaceholder.
  ///
  /// In vi, this message translates to:
  /// **'Hỏi về cách dùng, tương tác thuốc...'**
  String get aiInputPlaceholder;

  /// No description provided for @aiSuggestedQuestion1.
  ///
  /// In vi, this message translates to:
  /// **'Thuốc này nên uống trước hay sau khi ăn?'**
  String get aiSuggestedQuestion1;

  /// No description provided for @aiSuggestedQuestion2.
  ///
  /// In vi, this message translates to:
  /// **'Tôi bị quên một liều thì phải làm sao?'**
  String get aiSuggestedQuestion2;

  /// No description provided for @aiSuggestedQuestion3.
  ///
  /// In vi, this message translates to:
  /// **'Tác dụng phụ thường gặp của thuốc này là gì?'**
  String get aiSuggestedQuestion3;

  /// No description provided for @aiThinking.
  ///
  /// In vi, this message translates to:
  /// **'AI đang tra cứu Dược thư...'**
  String get aiThinking;

  /// No description provided for @consentRequired.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng cấp quyền dữ liệu phiên để bắt đầu hỏi đáp.'**
  String get consentRequired;

  /// No description provided for @communityTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cộng đồng & Tư vấn'**
  String get communityTitle;

  /// No description provided for @forumTab.
  ///
  /// In vi, this message translates to:
  /// **'Hỏi đáp Y tế'**
  String get forumTab;

  /// No description provided for @specialty.
  ///
  /// In vi, this message translates to:
  /// **'Chuyên khoa'**
  String get specialty;

  /// No description provided for @workplace.
  ///
  /// In vi, this message translates to:
  /// **'Nơi công tác'**
  String get workplace;

  /// No description provided for @consultationChat.
  ///
  /// In vi, this message translates to:
  /// **'Tư vấn 1-1 với Bác sĩ'**
  String get consultationChat;

  /// No description provided for @sharePrescription.
  ///
  /// In vi, this message translates to:
  /// **'Chia sẻ Thẻ Đơn thuốc'**
  String get sharePrescription;

  /// No description provided for @shareLabResult.
  ///
  /// In vi, this message translates to:
  /// **'Chia sẻ Kết quả Xét nghiệm'**
  String get shareLabResult;

  /// No description provided for @postQuestionTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đặt câu hỏi cho Bác sĩ'**
  String get postQuestionTitle;

  /// No description provided for @postPlaceholder.
  ///
  /// In vi, this message translates to:
  /// **'Mô tả triệu chứng hoặc thắc mắc của bạn...'**
  String get postPlaceholder;

  /// No description provided for @doctorAnswers.
  ///
  /// In vi, this message translates to:
  /// **'Bác sĩ chuyên khoa trả lời'**
  String get doctorAnswers;

  /// No description provided for @like.
  ///
  /// In vi, this message translates to:
  /// **'Hữu ích'**
  String get like;

  /// No description provided for @comment.
  ///
  /// In vi, this message translates to:
  /// **'Bình luận'**
  String get comment;

  /// No description provided for @sharePost.
  ///
  /// In vi, this message translates to:
  /// **'Chia sẻ'**
  String get sharePost;

  /// No description provided for @profileTitle.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ cá nhân'**
  String get profileTitle;

  /// No description provided for @personalInfo.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin cá nhân'**
  String get personalInfo;

  /// No description provided for @logout.
  ///
  /// In vi, this message translates to:
  /// **'Đăng xuất'**
  String get logout;

  /// No description provided for @logoutConfirmTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đăng xuất tài khoản?'**
  String get logoutConfirmTitle;

  /// No description provided for @logoutConfirmDesc.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có chắc chắn muốn đăng xuất khỏi MediTwin?'**
  String get logoutConfirmDesc;

  /// No description provided for @notificationsSettings.
  ///
  /// In vi, this message translates to:
  /// **'Cài đặt Thông báo & Báo thức'**
  String get notificationsSettings;

  /// No description provided for @darkMode.
  ///
  /// In vi, this message translates to:
  /// **'Chế độ tối'**
  String get darkMode;

  /// No description provided for @helpAndSupport.
  ///
  /// In vi, this message translates to:
  /// **'Trợ giúp & Hỗ trợ'**
  String get helpAndSupport;

  /// No description provided for @privacyPolicy.
  ///
  /// In vi, this message translates to:
  /// **'Chính sách Bảo mật'**
  String get privacyPolicy;

  /// No description provided for @termsOfService.
  ///
  /// In vi, this message translates to:
  /// **'Điều khoản Sử dụng'**
  String get termsOfService;

  /// No description provided for @version.
  ///
  /// In vi, this message translates to:
  /// **'Phiên bản {ver}'**
  String version(String ver);

  /// No description provided for @helpAndFaq.
  ///
  /// In vi, this message translates to:
  /// **'Hỗ trợ & FAQ'**
  String get helpAndFaq;

  /// No description provided for @helpBtn.
  ///
  /// In vi, this message translates to:
  /// **'Trợ giúp'**
  String get helpBtn;

  /// No description provided for @helpFaqQ1.
  ///
  /// In vi, this message translates to:
  /// **'1. MediTwin là gì?'**
  String get helpFaqQ1;

  /// No description provided for @helpFaqA1.
  ///
  /// In vi, this message translates to:
  /// **'MediTwin là ứng dụng chăm sóc sức khỏe thông minh giúp bạn quản lý tủ thuốc cá nhân, lịch tiêm chủng, kết quả xét nghiệm và kết nối với bác sĩ chuyên khoa.'**
  String get helpFaqA1;

  /// No description provided for @helpFaqQ2.
  ///
  /// In vi, this message translates to:
  /// **'2. Làm sao để đăng nhập tài khoản?'**
  String get helpFaqQ2;

  /// No description provided for @helpFaqA2.
  ///
  /// In vi, this message translates to:
  /// **'Nhập số điện thoại hợp lệ (độ dài 10 chữ số) và mật khẩu của bạn để đăng nhập hệ thống.'**
  String get helpFaqA2;

  /// No description provided for @helpFaqQ3.
  ///
  /// In vi, this message translates to:
  /// **'3. Bảo mật thông tin như thế nào?'**
  String get helpFaqQ3;

  /// No description provided for @helpFaqA3.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin sức khỏe cá nhân của bạn được lưu trữ an toàn. Trợ lý AI và bác sĩ chỉ có thể truy cập khi bạn chủ động cấp quyền.'**
  String get helpFaqA3;

  /// No description provided for @securityBadgeMedical.
  ///
  /// In vi, this message translates to:
  /// **'Bảo mật Y tế'**
  String get securityBadgeMedical;

  /// No description provided for @securityBadgeEncryption.
  ///
  /// In vi, this message translates to:
  /// **'Mã hóa 256-bit'**
  String get securityBadgeEncryption;

  /// No description provided for @loginSubtitleHeader.
  ///
  /// In vi, this message translates to:
  /// **'Chào mừng bạn trở lại với MediTwin'**
  String get loginSubtitleHeader;

  /// No description provided for @phoneHint.
  ///
  /// In vi, this message translates to:
  /// **'Nhập số điện thoại'**
  String get phoneHint;

  /// No description provided for @passwordHint.
  ///
  /// In vi, this message translates to:
  /// **'Nhập mật khẩu'**
  String get passwordHint;

  /// No description provided for @showPassword.
  ///
  /// In vi, this message translates to:
  /// **'Hiện mật khẩu'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In vi, this message translates to:
  /// **'Ẩn mật khẩu'**
  String get hidePassword;

  /// No description provided for @rememberMeShort.
  ///
  /// In vi, this message translates to:
  /// **'Ghi nhớ'**
  String get rememberMeShort;

  /// No description provided for @mealTimingBefore.
  ///
  /// In vi, this message translates to:
  /// **'Trước ăn'**
  String get mealTimingBefore;

  /// No description provided for @mealTimingAfter.
  ///
  /// In vi, this message translates to:
  /// **'Sau ăn'**
  String get mealTimingAfter;

  /// No description provided for @mealTimingWithMeal.
  ///
  /// In vi, this message translates to:
  /// **'Trong bữa ăn'**
  String get mealTimingWithMeal;

  /// No description provided for @mealTimingNone.
  ///
  /// In vi, this message translates to:
  /// **'Không quan trọng'**
  String get mealTimingNone;

  /// No description provided for @shapePill.
  ///
  /// In vi, this message translates to:
  /// **'Viên nén'**
  String get shapePill;

  /// No description provided for @shapeCapsule.
  ///
  /// In vi, this message translates to:
  /// **'Viên nang'**
  String get shapeCapsule;

  /// No description provided for @shapeLiquid.
  ///
  /// In vi, this message translates to:
  /// **'Dạng lỏng / Siro'**
  String get shapeLiquid;

  /// No description provided for @shapeOther.
  ///
  /// In vi, this message translates to:
  /// **'Dạng khác'**
  String get shapeOther;

  /// No description provided for @timesPerDay.
  ///
  /// In vi, this message translates to:
  /// **'Số lần uống mỗi ngày'**
  String get timesPerDay;

  /// No description provided for @timesPerDaySubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Số cữ thuốc trong một ngày'**
  String get timesPerDaySubtitle;

  /// No description provided for @tapToEditTime.
  ///
  /// In vi, this message translates to:
  /// **'Các khung giờ (Chạm để sửa)'**
  String get tapToEditTime;

  /// No description provided for @mealRelation.
  ///
  /// In vi, this message translates to:
  /// **'Thời điểm dùng thuốc'**
  String get mealRelation;

  /// No description provided for @unknownDrugName.
  ///
  /// In vi, this message translates to:
  /// **'Tôi không biết tên thuốc'**
  String get unknownDrugName;

  /// No description provided for @unknownDrugNameDesc.
  ///
  /// In vi, this message translates to:
  /// **'Tự nhập hình dáng, màu sắc hoặc chụp ảnh'**
  String get unknownDrugNameDesc;

  /// No description provided for @drugShape.
  ///
  /// In vi, this message translates to:
  /// **'Hình dạng thuốc'**
  String get drugShape;

  /// No description provided for @drugColor.
  ///
  /// In vi, this message translates to:
  /// **'Màu sắc thuốc'**
  String get drugColor;

  /// No description provided for @uploadPhoto.
  ///
  /// In vi, this message translates to:
  /// **'Chụp / Tải ảnh thuốc'**
  String get uploadPhoto;

  /// No description provided for @startDate.
  ///
  /// In vi, this message translates to:
  /// **'Ngày bắt đầu'**
  String get startDate;

  /// No description provided for @endDate.
  ///
  /// In vi, this message translates to:
  /// **'Ngày kết thúc'**
  String get endDate;

  /// No description provided for @useDateRange.
  ///
  /// In vi, this message translates to:
  /// **'Dùng theo khoảng ngày'**
  String get useDateRange;

  /// No description provided for @useDurationDays.
  ///
  /// In vi, this message translates to:
  /// **'Dùng theo số ngày'**
  String get useDurationDays;

  /// No description provided for @genderMale.
  ///
  /// In vi, this message translates to:
  /// **'Nam'**
  String get genderMale;

  /// No description provided for @genderFemale.
  ///
  /// In vi, this message translates to:
  /// **'Nữ'**
  String get genderFemale;

  /// No description provided for @genderOther.
  ///
  /// In vi, this message translates to:
  /// **'Khác'**
  String get genderOther;

  /// No description provided for @basicInfo.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin cơ bản'**
  String get basicInfo;

  /// No description provided for @ageLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tuổi'**
  String get ageLabel;

  /// No description provided for @genderLabel.
  ///
  /// In vi, this message translates to:
  /// **'Giới tính'**
  String get genderLabel;

  /// No description provided for @changePassword.
  ///
  /// In vi, this message translates to:
  /// **'Đổi mật khẩu'**
  String get changePassword;

  /// No description provided for @oldPassword.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu cũ'**
  String get oldPassword;

  /// No description provided for @changeAvatar.
  ///
  /// In vi, this message translates to:
  /// **'Đổi ảnh đại diện'**
  String get changeAvatar;

  /// No description provided for @editProfile.
  ///
  /// In vi, this message translates to:
  /// **'Chỉnh sửa thông tin'**
  String get editProfile;

  /// No description provided for @readAll.
  ///
  /// In vi, this message translates to:
  /// **'Đọc hết'**
  String get readAll;

  /// No description provided for @noNotifications.
  ///
  /// In vi, this message translates to:
  /// **'Không có thông báo nào'**
  String get noNotifications;

  /// No description provided for @notifications.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo'**
  String get notifications;

  /// No description provided for @addLabResult.
  ///
  /// In vi, this message translates to:
  /// **'Thêm kết quả xét nghiệm'**
  String get addLabResult;

  /// No description provided for @addVaccine.
  ///
  /// In vi, this message translates to:
  /// **'Thêm lịch tiêm'**
  String get addVaccine;

  /// No description provided for @saveChanges.
  ///
  /// In vi, this message translates to:
  /// **'Lưu thay đổi'**
  String get saveChanges;

  /// No description provided for @remindersEnabled.
  ///
  /// In vi, this message translates to:
  /// **'Đang bật lịch nhắc nhở'**
  String get remindersEnabled;

  /// No description provided for @remindersDisabled.
  ///
  /// In vi, this message translates to:
  /// **'Bật để nhận thông báo uống thuốc'**
  String get remindersDisabled;

  /// No description provided for @doseNumber.
  ///
  /// In vi, this message translates to:
  /// **'Cữ {num}'**
  String doseNumber(int num);

  /// No description provided for @guest.
  ///
  /// In vi, this message translates to:
  /// **'Khách'**
  String get guest;

  /// No description provided for @copyrightYear.
  ///
  /// In vi, this message translates to:
  /// **'© 2026 MediTwin Vietnam'**
  String get copyrightYear;

  /// No description provided for @statusUpcoming.
  ///
  /// In vi, this message translates to:
  /// **'Sắp tới'**
  String get statusUpcoming;

  /// No description provided for @askNow.
  ///
  /// In vi, this message translates to:
  /// **'Hỏi ngay'**
  String get askNow;

  /// No description provided for @taken.
  ///
  /// In vi, this message translates to:
  /// **'Đã uống'**
  String get taken;

  /// No description provided for @prescription.
  ///
  /// In vi, this message translates to:
  /// **'Đơn thuốc'**
  String get prescription;

  /// No description provided for @valRequired.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập trường này.'**
  String get valRequired;

  /// No description provided for @valPhoneEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Số điện thoại không được để trống.'**
  String get valPhoneEmpty;

  /// No description provided for @valPhoneDigitsOnly.
  ///
  /// In vi, this message translates to:
  /// **'Số điện thoại chỉ được chứa số.'**
  String get valPhoneDigitsOnly;

  /// No description provided for @valPhoneLength.
  ///
  /// In vi, this message translates to:
  /// **'Số điện thoại phải gồm đúng 10 chữ số.'**
  String get valPhoneLength;

  /// No description provided for @valEmailEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập địa chỉ email.'**
  String get valEmailEmpty;

  /// No description provided for @valEmailInvalid.
  ///
  /// In vi, this message translates to:
  /// **'Địa chỉ email không hợp lệ.'**
  String get valEmailInvalid;

  /// No description provided for @valUsernameEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập tên đăng nhập.'**
  String get valUsernameEmpty;

  /// No description provided for @valUsernameInvalid.
  ///
  /// In vi, this message translates to:
  /// **'Tên đăng nhập không được chứa khoảng trắng.'**
  String get valUsernameInvalid;

  /// No description provided for @valUsernameLength.
  ///
  /// In vi, this message translates to:
  /// **'Tên đăng nhập phải có ít nhất 3 ký tự.'**
  String get valUsernameLength;

  /// No description provided for @valPasswordEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập mật khẩu.'**
  String get valPasswordEmpty;

  /// No description provided for @valPasswordLength.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu phải có ít nhất 8 ký tự.'**
  String get valPasswordLength;

  /// No description provided for @valPasswordComplexity.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu phải chứa ít nhất một chữ cái và một chữ số.'**
  String get valPasswordComplexity;

  /// No description provided for @valConfirmPasswordEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng xác nhận lại mật khẩu.'**
  String get valConfirmPasswordEmpty;

  /// No description provided for @valConfirmPasswordMismatch.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu xác nhận không khớp.'**
  String get valConfirmPasswordMismatch;

  /// No description provided for @valOtpEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập mã OTP.'**
  String get valOtpEmpty;

  /// No description provided for @valOtpInvalid.
  ///
  /// In vi, this message translates to:
  /// **'Mã OTP không hợp lệ.'**
  String get valOtpInvalid;

  /// No description provided for @valPositiveNumberEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập giá trị.'**
  String get valPositiveNumberEmpty;

  /// No description provided for @valPositiveNumberNotNum.
  ///
  /// In vi, this message translates to:
  /// **'Giá trị phải là chữ số.'**
  String get valPositiveNumberNotNum;

  /// No description provided for @valPositiveNumberNegative.
  ///
  /// In vi, this message translates to:
  /// **'Giá trị không được âm.'**
  String get valPositiveNumberNegative;

  /// No description provided for @valPositiveNumberZero.
  ///
  /// In vi, this message translates to:
  /// **'Giá trị phải lớn hơn 0.'**
  String get valPositiveNumberZero;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'vi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'vi':
      return AppLocalizationsVi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
