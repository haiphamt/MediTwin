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

  /// No description provided for @welcomeBack.
  ///
  /// In vi, this message translates to:
  /// **'Chào buổi sáng, {name}'**
  String welcomeBack(String name);

  /// No description provided for @todayReminders.
  ///
  /// In vi, this message translates to:
  /// **'Lịch uống thuốc'**
  String get todayReminders;

  /// No description provided for @healthSummary.
  ///
  /// In vi, this message translates to:
  /// **'Tóm tắt sức khỏe'**
  String get healthSummary;

  /// No description provided for @emptyReminders.
  ///
  /// In vi, this message translates to:
  /// **'Không có lịch uống thuốc nào hôm nay.'**
  String get emptyReminders;

  /// No description provided for @errorLoadingData.
  ///
  /// In vi, this message translates to:
  /// **'Lỗi tải dữ liệu'**
  String get errorLoadingData;

  /// No description provided for @save.
  ///
  /// In vi, this message translates to:
  /// **'Lưu'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In vi, this message translates to:
  /// **'Hủy'**
  String get cancel;

  /// No description provided for @edit.
  ///
  /// In vi, this message translates to:
  /// **'Sửa'**
  String get edit;

  /// No description provided for @delete.
  ///
  /// In vi, this message translates to:
  /// **'Xóa'**
  String get delete;

  /// No description provided for @add.
  ///
  /// In vi, this message translates to:
  /// **'Thêm'**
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
  /// **'Đang tải...'**
  String get loading;

  /// No description provided for @error.
  ///
  /// In vi, this message translates to:
  /// **'Đã xảy ra lỗi'**
  String get error;

  /// No description provided for @tryAgain.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get tryAgain;

  /// No description provided for @cabinetTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tủ thuốc & Đơn thuốc'**
  String get cabinetTitle;

  /// No description provided for @familyCabinetTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tủ thuốc chung'**
  String get familyCabinetTitle;

  /// No description provided for @prescriptionTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đơn thuốc'**
  String get prescriptionTitle;

  /// No description provided for @emptyCabinet.
  ///
  /// In vi, this message translates to:
  /// **'Tủ thuốc trống'**
  String get emptyCabinet;

  /// No description provided for @emptyCabinetDesc.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có loại thuốc nào được thêm vào.'**
  String get emptyCabinetDesc;

  /// No description provided for @emptyPrescriptions.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có đơn thuốc nào'**
  String get emptyPrescriptions;

  /// No description provided for @medicinePrescription.
  ///
  /// In vi, this message translates to:
  /// **'Thuốc kê đơn'**
  String get medicinePrescription;

  /// No description provided for @medicineOTC.
  ///
  /// In vi, this message translates to:
  /// **'Thuốc bổ & Không kê đơn'**
  String get medicineOTC;

  /// No description provided for @medicineCustom.
  ///
  /// In vi, this message translates to:
  /// **'Thuốc tự nhập'**
  String get medicineCustom;

  /// No description provided for @addMedicineTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thêm thuốc'**
  String get addMedicineTitle;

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
  /// **'Số lượng'**
  String get quantity;

  /// No description provided for @unit.
  ///
  /// In vi, this message translates to:
  /// **'Đơn vị'**
  String get unit;

  /// No description provided for @dosage.
  ///
  /// In vi, this message translates to:
  /// **'Liều dùng'**
  String get dosage;

  /// No description provided for @frequency.
  ///
  /// In vi, this message translates to:
  /// **'Tần suất'**
  String get frequency;

  /// No description provided for @duration.
  ///
  /// In vi, this message translates to:
  /// **'Thời gian dùng (ngày)'**
  String get duration;

  /// No description provided for @reminders.
  ///
  /// In vi, this message translates to:
  /// **'Nhắc nhở uống thuốc'**
  String get reminders;

  /// No description provided for @saveMedicine.
  ///
  /// In vi, this message translates to:
  /// **'Lưu thuốc'**
  String get saveMedicine;

  /// No description provided for @scanPrescription.
  ///
  /// In vi, this message translates to:
  /// **'Quét đơn thuốc (OCR)'**
  String get scanPrescription;

  /// No description provided for @ocrScanDescription.
  ///
  /// In vi, this message translates to:
  /// **'Tự động điền thông tin bằng AI'**
  String get ocrScanDescription;

  /// No description provided for @ocrSuccess.
  ///
  /// In vi, this message translates to:
  /// **'Đã trích xuất thông tin thành công.'**
  String get ocrSuccess;

  /// No description provided for @confirmOcrTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận kết quả OCR'**
  String get confirmOcrTitle;

  /// No description provided for @confirmOcrDescription.
  ///
  /// In vi, this message translates to:
  /// **'AI đã trích xuất các thông tin dưới đây, vui lòng kiểm tra và chỉnh sửa nếu cần thiết trước khi lưu.'**
  String get confirmOcrDescription;

  /// No description provided for @doctorsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bác sĩ của tôi'**
  String get doctorsTitle;

  /// No description provided for @verifiedDoctor.
  ///
  /// In vi, this message translates to:
  /// **'Bác sĩ đã xác minh'**
  String get verifiedDoctor;

  /// No description provided for @chatUnavailable.
  ///
  /// In vi, this message translates to:
  /// **'Cuộc trò chuyện chưa khả dụng'**
  String get chatUnavailable;

  /// No description provided for @lockChatDescription.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ có thể nhắn tin khi kết nối ở trạng thái Hoạt động.'**
  String get lockChatDescription;

  /// No description provided for @requestConnection.
  ///
  /// In vi, this message translates to:
  /// **'Kết nối với bác sĩ'**
  String get requestConnection;

  /// No description provided for @pendingRequest.
  ///
  /// In vi, this message translates to:
  /// **'Đang chờ bác sĩ xác nhận...'**
  String get pendingRequest;

  /// No description provided for @updatePermissions.
  ///
  /// In vi, this message translates to:
  /// **'Quản lý quyền chia sẻ'**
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
  /// **'Ngắt kết nối với bác sĩ?'**
  String get confirmDisconnectTitle;

  /// No description provided for @confirmDisconnectDesc.
  ///
  /// In vi, this message translates to:
  /// **'Hành động này sẽ hủy liên kết hoàn toàn với bác sĩ. Bác sĩ sẽ không thể xem dữ liệu và kênh chat sẽ đóng.'**
  String get confirmDisconnectDesc;

  /// No description provided for @shareMedicalRecord.
  ///
  /// In vi, this message translates to:
  /// **'Chia sẻ hồ sơ y tế'**
  String get shareMedicalRecord;

  /// No description provided for @shareMedications.
  ///
  /// In vi, this message translates to:
  /// **'Chia sẻ Tủ thuốc & Đơn thuốc'**
  String get shareMedications;

  /// No description provided for @shareLabResults.
  ///
  /// In vi, this message translates to:
  /// **'Chia sẻ Kết quả xét nghiệm'**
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
  /// **'Quản lý'**
  String get roleManager;

  /// No description provided for @roleMember.
  ///
  /// In vi, this message translates to:
  /// **'Thành viên'**
  String get roleMember;

  /// No description provided for @appSettings.
  ///
  /// In vi, this message translates to:
  /// **'Cài đặt ứng dụng'**
  String get appSettings;

  /// No description provided for @textSize.
  ///
  /// In vi, this message translates to:
  /// **'Kích thước chữ'**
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
  /// **'Bài viết'**
  String get postsTab;

  /// No description provided for @addPrescriptionTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thêm đơn thuốc'**
  String get addPrescriptionTitle;

  /// No description provided for @prescriptionName.
  ///
  /// In vi, this message translates to:
  /// **'Tên đơn thuốc'**
  String get prescriptionName;

  /// No description provided for @doctorName.
  ///
  /// In vi, this message translates to:
  /// **'Tên bác sĩ'**
  String get doctorName;

  /// No description provided for @diagnosis.
  ///
  /// In vi, this message translates to:
  /// **'Chẩn đoán'**
  String get diagnosis;

  /// No description provided for @examDate.
  ///
  /// In vi, this message translates to:
  /// **'Ngày khám'**
  String get examDate;

  /// No description provided for @takeNow.
  ///
  /// In vi, this message translates to:
  /// **'Uống ngay'**
  String get takeNow;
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
