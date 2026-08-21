// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get navHome => 'Home';

  @override
  String get navHealth => 'Health';

  @override
  String get navFamily => 'Family';

  @override
  String get navCommunity => 'Community';

  @override
  String get navAI => 'AI';

  @override
  String welcomeBack(String name) {
    return 'Good morning, $name';
  }

  @override
  String get todayReminders => 'Medication Schedule';

  @override
  String get healthSummary => 'Health Summary';

  @override
  String get emptyReminders => 'No medications scheduled for today.';

  @override
  String get errorLoadingData => 'Error loading data';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get edit => 'Edit';

  @override
  String get delete => 'Delete';

  @override
  String get add => 'Add';

  @override
  String get share => 'Share';

  @override
  String get search => 'Search...';

  @override
  String get loading => 'Loading...';

  @override
  String get error => 'An error occurred';

  @override
  String get tryAgain => 'Try Again';

  @override
  String get cabinetTitle => 'Medicine Cabinet';

  @override
  String get familyCabinetTitle => 'Shared Cabinet';

  @override
  String get prescriptionTitle => 'Prescriptions';

  @override
  String get emptyCabinet => 'Cabinet Empty';

  @override
  String get emptyCabinetDesc => 'No medicines have been added yet.';

  @override
  String get emptyPrescriptions => 'No prescriptions added yet.';

  @override
  String get medicinePrescription => 'Prescription Medicine';

  @override
  String get medicineOTC => 'OTC & Supplements';

  @override
  String get medicineCustom => 'Custom Medicine';

  @override
  String get addMedicineTitle => 'Add Medicine';

  @override
  String get selectType => 'Select Medicine Type';

  @override
  String get medicineName => 'Medicine Name';

  @override
  String get quantity => 'Quantity';

  @override
  String get unit => 'Unit';

  @override
  String get dosage => 'Dosage';

  @override
  String get frequency => 'Frequency';

  @override
  String get duration => 'Duration (days)';

  @override
  String get reminders => 'Medication Reminders';

  @override
  String get saveMedicine => 'Save Medicine';

  @override
  String get scanPrescription => 'Scan Prescription (OCR)';

  @override
  String get ocrScanDescription => 'Autofill information using AI';

  @override
  String get ocrSuccess => 'Information extracted successfully.';

  @override
  String get confirmOcrTitle => 'Confirm OCR Results';

  @override
  String get confirmOcrDescription =>
      'AI extracted the following details. Please review and edit before saving.';

  @override
  String get doctorsTitle => 'My Doctors';

  @override
  String get verifiedDoctor => 'Verified Doctor';

  @override
  String get chatUnavailable => 'Chat Unavailable';

  @override
  String get lockChatDescription =>
      'You can only message when the connection is Active.';

  @override
  String get requestConnection => 'Connect with Doctor';

  @override
  String get pendingRequest => 'Waiting for doctor confirmation...';

  @override
  String get updatePermissions => 'Manage Permissions';

  @override
  String get consentTitle => 'Access & Data Sharing';

  @override
  String get disconnect => 'Disconnect';

  @override
  String get confirmDisconnectTitle => 'Disconnect from Doctor?';

  @override
  String get confirmDisconnectDesc =>
      'This will completely unlink the doctor. The doctor will lose access to your data and the chat will close.';

  @override
  String get shareMedicalRecord => 'Share Medical Record';

  @override
  String get shareMedications => 'Share Medicine Cabinet';

  @override
  String get shareLabResults => 'Share Lab Results';

  @override
  String get addMember => 'Add Member';

  @override
  String get editMember => 'Edit Member';

  @override
  String get deleteMember => 'Delete Member';

  @override
  String get roleManager => 'Manager';

  @override
  String get roleMember => 'Member';

  @override
  String get appSettings => 'App Settings';

  @override
  String get textSize => 'Text Size';

  @override
  String get textSizeSmall => 'Small';

  @override
  String get textSizeMedium => 'Medium';

  @override
  String get textSizeLarge => 'Large';

  @override
  String get language => 'Language';

  @override
  String get messagesTab => 'Messages';

  @override
  String get doctorsTab => 'Doctors';

  @override
  String get postsTab => 'Posts';

  @override
  String get addPrescriptionTitle => 'Add Prescription';

  @override
  String get prescriptionName => 'Prescription Name';

  @override
  String get doctorName => 'Doctor Name';

  @override
  String get diagnosis => 'Diagnosis';

  @override
  String get examDate => 'Examination Date';

  @override
  String get takeNow => 'Take Now';
}
