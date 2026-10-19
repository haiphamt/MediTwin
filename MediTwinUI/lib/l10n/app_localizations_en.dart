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
  String get navAI => 'AI Assistant';

  @override
  String get navProfile => 'Profile';

  @override
  String welcomeBack(String name) {
    return 'Good morning, $name';
  }

  @override
  String get todayReminders => 'Today\'s Schedule';

  @override
  String get healthSummary => 'Health Summary';

  @override
  String get emptyReminders => 'Great! No medications scheduled for today.';

  @override
  String get errorLoadingData => 'Error loading data. Please try again.';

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
  String get retry => 'Retry';

  @override
  String get success => 'Success';

  @override
  String get confirm => 'Confirm';

  @override
  String get close => 'Close';

  @override
  String get back => 'Back';

  @override
  String get next => 'Next';

  @override
  String get finish => 'Finish';

  @override
  String get update => 'Update';

  @override
  String get submit => 'Submit';

  @override
  String get clear => 'Clear';

  @override
  String get filter => 'Filter';

  @override
  String get all => 'All';

  @override
  String get viewAll => 'View All';

  @override
  String get details => 'Details';

  @override
  String get status => 'Status';

  @override
  String get notes => 'Notes';

  @override
  String get optional => 'Optional';

  @override
  String get required => 'Required';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get create => 'Create';

  @override
  String get date => 'Date';

  @override
  String get summary => 'Summary & Conclusion';

  @override
  String get members => 'Members';

  @override
  String get permissions => 'Permissions';

  @override
  String get send => 'Send';

  @override
  String get loginTitle => 'Login';

  @override
  String get loginWelcome => 'Welcome back!';

  @override
  String get loginSubtitle =>
      'Enter your phone number and password to continue';

  @override
  String get phoneNumber => 'Phone Number';

  @override
  String get password => 'Password';

  @override
  String get rememberMe => 'Remember me';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get orLoginWith => 'Or continue with';

  @override
  String get dontHaveAccount => 'Don\'t have an account?';

  @override
  String get registerNow => 'Register now';

  @override
  String get loginButton => 'Login';

  @override
  String get loginAsPatient => 'Patient / User';

  @override
  String get loginAsDoctor => 'Specialist Doctor';

  @override
  String get loginAsCaregiver => 'Caregiver';

  @override
  String get registerTitle => 'Create Account';

  @override
  String get registerSubtitle =>
      'Sign up to start managing your family\'s health';

  @override
  String get fullName => 'Full Name';

  @override
  String get confirmPassword => 'Confirm Password';

  @override
  String get alreadyHaveAccount => 'Already have an account?';

  @override
  String get agreeToTerms =>
      'I agree to the Terms of Service and Privacy Policy';

  @override
  String get forgotPasswordTitle => 'Reset Password';

  @override
  String get forgotPasswordSubtitle =>
      'Enter your registered phone number to receive an OTP';

  @override
  String get sendOtp => 'Send OTP';

  @override
  String get enterOtp => 'Enter OTP Code';

  @override
  String get verifyOtp => 'Verify OTP';

  @override
  String get resetPassword => 'Reset Password';

  @override
  String get newPassword => 'New Password';

  @override
  String otpResendIn(int seconds) {
    return 'Resend in ${seconds}s';
  }

  @override
  String get resendOtp => 'Resend OTP Code';

  @override
  String get invalidPhoneError => 'Invalid phone number.';

  @override
  String get invalidPasswordError => 'Password must be at least 8 characters.';

  @override
  String get serverConnectionError =>
      'Cannot connect to server.\nPlease check your Internet connection.';

  @override
  String get accountLockedError =>
      'Your account has been locked.\nPlease contact support for assistance.';

  @override
  String get invalidCredentialsError => 'Incorrect phone number or password.';

  @override
  String get cabinetTitle => 'Medicine Cabinet';

  @override
  String get familyCabinetTitle => 'Shared Cabinet';

  @override
  String get prescriptionsTitle => 'Prescriptions';

  @override
  String get prescriptionTitle => 'Prescriptions';

  @override
  String get otcMedicinesTitle => 'Over-The-Counter Medicines';

  @override
  String get emptyCabinet => 'Medicine Cabinet is Empty';

  @override
  String get emptyCabinetTitle => 'Medicine Cabinet is Empty';

  @override
  String get emptyCabinetDesc => 'No medicines have been added yet.';

  @override
  String get emptyPrescriptions => 'No prescriptions saved yet.';

  @override
  String get medicinePrescription => 'Prescription Drug';

  @override
  String get medicineOTC => 'OTC & Dietary Supplements';

  @override
  String get medicineCustom => 'Custom Drug';

  @override
  String get medicineType => 'Medicine Type';

  @override
  String get typePrescription => 'Prescription Drug';

  @override
  String get typeOTC => 'OTC & Supplements';

  @override
  String get addMedicineTitle => 'Add Medicine';

  @override
  String get medicineDetailTitle => 'Medicine Details';

  @override
  String get medicineNotFound => 'Medicine not found';

  @override
  String get selectType => 'Select Medicine Type';

  @override
  String get medicineName => 'Medicine Name';

  @override
  String get quantity => 'Stock Quantity';

  @override
  String get unit => 'Unit';

  @override
  String get dosage => 'Dosage per intake';

  @override
  String get frequency => 'Frequency';

  @override
  String get duration => 'Duration (days)';

  @override
  String get reminders => 'Medication Reminders';

  @override
  String get saveMedicine => 'Save Medicine';

  @override
  String get scanPrescription => 'Scan Prescription (AI OCR)';

  @override
  String get scanOCR => 'Scan Document / OCR';

  @override
  String get ocrScanDescription => 'Autofill details using AI Camera Scanner';

  @override
  String get ocrScanningSubtitle => 'Automatically scan and autofill details';

  @override
  String get ocrExtracting => 'AI is extracting prescription details...';

  @override
  String get ocrReviewTitle => 'Confirm OCR Results';

  @override
  String get ocrExtractedDesc =>
      'AI extracted the details below from your document. Please verify before confirming.';

  @override
  String get ocrSuccess => 'Prescription details extracted successfully.';

  @override
  String get confirmOcrTitle => 'Confirm OCR Results';

  @override
  String get confirmOcrDescription =>
      'AI extracted the details below. Please review and edit before saving.';

  @override
  String get lowStockWarning => 'Low stock! Remaining:';

  @override
  String stockWarning(int count, String unit) {
    return 'Low stock ($count $unit left)';
  }

  @override
  String get expiredWarning => 'EXPIRED - DO NOT TAKE';

  @override
  String nearExpiryWarning(int days) {
    return 'Expiring soon ($days days left)';
  }

  @override
  String get inStock => 'In Stock';

  @override
  String get outOfStock => 'Out of Stock';

  @override
  String get expiryDate => 'Expiry Date';

  @override
  String get mfgDate => 'Manufacturing Date';

  @override
  String get instructions => 'Usage Instructions';

  @override
  String get sideEffects => 'Side Effects & Precautions';

  @override
  String get storageLocation => 'Storage Location';

  @override
  String get addStock => 'Add Stock';

  @override
  String get addStockSubtitle => 'Enter the quantity you recently purchased.';

  @override
  String get editStock => 'Edit Quantity';

  @override
  String get historyTitle => 'Medication History';

  @override
  String get subtractStock => 'Deduct Stock';

  @override
  String get stockUpdated => 'Inventory stock updated successfully.';

  @override
  String get deleteMedicineConfirmTitle => 'Delete Medicine?';

  @override
  String get deleteMedicineConfirmDesc =>
      'Are you sure you want to delete this medicine? All linked schedules will be cancelled.';

  @override
  String get addPrescriptionTitle => 'Add New Prescription';

  @override
  String get prescriptionDetailTitle => 'Prescription Details';

  @override
  String get prescriptionDate => 'Prescription Date';

  @override
  String get prescriptionName => 'Prescription Name';

  @override
  String get doctor => 'Doctor';

  @override
  String get doctorName => 'Prescribing Doctor';

  @override
  String get hospitalName => 'Hospital / Clinic';

  @override
  String get diagnosis => 'Clinical Diagnosis';

  @override
  String get examDate => 'Examination Date';

  @override
  String get prescriptionDetails => 'Prescription Details';

  @override
  String get drugList => 'Prescribed Medication List';

  @override
  String get addDrugToPrescription => '+ Add Drug to Prescription';

  @override
  String get editPrescription => 'Edit Prescription';

  @override
  String get deletePrescriptionConfirmTitle => 'Delete Prescription?';

  @override
  String get deletePrescriptionConfirmDesc => 'This action cannot be undone.';

  @override
  String get takeNow => 'Taken';

  @override
  String get skipDose => 'Skip';

  @override
  String get snooze10Min => 'Snooze 10m';

  @override
  String get morning => 'Morning';

  @override
  String get noon => 'Noon';

  @override
  String get afternoon => 'Afternoon';

  @override
  String get evening => 'Evening';

  @override
  String takenAt(String time) {
    return 'Taken at $time';
  }

  @override
  String scheduledAt(String time) {
    return 'Scheduled at $time';
  }

  @override
  String get takenLate => 'Taken Late';

  @override
  String get missedDose => 'Missed';

  @override
  String streakDays(int days) {
    return '$days days';
  }

  @override
  String get streakTitle => 'Adherence Streak';

  @override
  String get streakSubtitle =>
      'Take pills on time to grow your continuous streak';

  @override
  String get moodTitle => 'How are you feeling today?';

  @override
  String get moodGreat => 'Great';

  @override
  String get moodGood => 'Good';

  @override
  String get moodOkay => 'Okay';

  @override
  String get moodBad => 'Tired';

  @override
  String get moodAwful => 'Sick';

  @override
  String get upcomingSchedules => 'Upcoming Doses';

  @override
  String get quickActions => 'Quick Actions';

  @override
  String get addMedicineAction => 'Add Medicine';

  @override
  String get scanPrescriptionAction => 'Scan Rx';

  @override
  String get createScheduleAction => 'Set Schedule';

  @override
  String get addMemberAction => 'Add Member';

  @override
  String get doctorsTitle => 'My Doctors';

  @override
  String get emptyDoctors => 'No active doctors found in this specialty.';

  @override
  String get viewProfile => 'View Profile';

  @override
  String get chat => 'Chat & Messages';

  @override
  String get chatPlaceholder => 'Type a message...';

  @override
  String get searchPlaceholder => 'Search doctors, specialties, hospitals...';

  @override
  String get shareRecord => 'Share Record';

  @override
  String get verifiedDoctor => 'Verified Specialist Doctor';

  @override
  String get chatUnavailable => 'Chat Unavailable';

  @override
  String get lockChatDescription =>
      'You can only send messages when the connection is Active.';

  @override
  String get requestConnection => 'Send Connection Request';

  @override
  String get pendingRequest => 'Waiting for doctor confirmation...';

  @override
  String get updatePermissions => 'Manage Data Sharing Permissions';

  @override
  String get consentTitle => 'Access & Data Sharing';

  @override
  String get disconnect => 'Disconnect';

  @override
  String get confirmDisconnectTitle => 'Disconnect?';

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
  String get roleManager => 'Family Manager';

  @override
  String get roleMember => 'Member';

  @override
  String get roleCaregiver => 'Caregiver';

  @override
  String get roleDependent => 'Dependent';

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
  String get languageVi => 'Tiếng Việt (VI)';

  @override
  String get languageEn => 'English (EN)';

  @override
  String get messagesTab => 'Messages';

  @override
  String get doctorsTab => 'Doctors';

  @override
  String get postsTab => 'Forum';

  @override
  String get healthProfileTitle => 'Health Profile';

  @override
  String get vitalsTitle => 'Health Metrics';

  @override
  String get bloodPressure => 'Blood Pressure';

  @override
  String get heartRate => 'Heart Rate';

  @override
  String get bloodSugar => 'Blood Sugar';

  @override
  String get bloodType => 'Blood Type';

  @override
  String get allergies => 'Allergies & Contraindications';

  @override
  String get weight => 'Weight';

  @override
  String get height => 'Height';

  @override
  String get bmi => 'BMI Index';

  @override
  String get spo2 => 'SpO2 Oxygen';

  @override
  String get temperature => 'Body Temperature';

  @override
  String get vaccinesTitle => 'Vaccination Records';

  @override
  String get vaccineScheduleTitle => 'Upcoming Vaccination Appointments';

  @override
  String get vaccineHistoryTitle => 'Vaccination History';

  @override
  String get vaccineDetailTitle => 'Vaccination Details';

  @override
  String get emptyVaccines => 'No vaccination records yet.';

  @override
  String get addVaccineTitle => 'Add Vaccine Dose';

  @override
  String get vaccineName => 'Vaccine Name';

  @override
  String get vaccineDate => 'Vaccination Date';

  @override
  String get nextDoseDate => 'Next Dose Date';

  @override
  String get batchNumber => 'Batch Number';

  @override
  String get location => 'Location / Clinic';

  @override
  String get reactions => 'Adverse Reactions';

  @override
  String get statusScheduled => 'Scheduled Appointment';

  @override
  String get statusCompleted => 'Completed';

  @override
  String get statusNormal => 'Normal';

  @override
  String get statusWarning => 'Abnormal / Attention';

  @override
  String get labResultsTitle => 'Lab Test Results';

  @override
  String get emptyLabResults => 'No lab test results yet.';

  @override
  String get emptyLabResultsDesc =>
      'Tap \'+\' to add test results or scan document.';

  @override
  String get addLabResultTitle => 'Add Lab Result';

  @override
  String get labResultName => 'Lab Test Name';

  @override
  String get testName => 'Test Name';

  @override
  String get testDate => 'Test Date';

  @override
  String get resultValue => 'Test Result Value';

  @override
  String get normalRange => 'Standard Reference Range';

  @override
  String get doctorCenterTitle => 'Doctor Center';

  @override
  String get specialtyDoctorsTitle => 'Doctors by Specialty';

  @override
  String get allergiesTitle => 'Drug & Food Allergies';

  @override
  String get noAllergies => 'No known allergies recorded';

  @override
  String get medicalConditionsTitle => 'Underlying Conditions';

  @override
  String get familyTitle => 'My Family';

  @override
  String get emptyFamilyTitle => 'No Family Groups Yet';

  @override
  String get emptyFamilyDesc =>
      'Create or join a family group to share medicine cabinets and monitor loved ones.';

  @override
  String get addFamily => 'Create Family Group';

  @override
  String get createFamilyTitle => 'Create New Family Group';

  @override
  String get familyMembers => 'Family Members';

  @override
  String get addMemberTitle => 'Invite New Member';

  @override
  String get inviteCode => 'Invitation Code';

  @override
  String get copyCode => 'Copy Code';

  @override
  String get shareCode => 'Share Invite Code';

  @override
  String get dependentProfile => 'Dependent Profile';

  @override
  String get sharedCabinetTitle => 'Family Shared Cabinet';

  @override
  String get managePermissionsTitle => 'Manage Permissions';

  @override
  String get canManage => 'Proxy Management Access';

  @override
  String get canView => 'View Only';

  @override
  String get permissionUpdated => 'Permissions updated successfully.';

  @override
  String get removeMemberConfirmTitle => 'Remove Family Member?';

  @override
  String get removeMemberConfirmDesc =>
      'This member will lose access to the shared medicine cabinet.';

  @override
  String get caregiverAlertTitle => 'Caregiver Urgent Alert';

  @override
  String get caregiverAlertDesc =>
      'Your family member has missed 2 consecutive medication doses!';

  @override
  String get aiTitle => 'AI Drug Assistant';

  @override
  String get aiAssistant => 'AI Health Assistant';

  @override
  String get aiPlaceholder =>
      'Ask AI anything about your health or medications...';

  @override
  String get aiSubtitle =>
      'Ask questions about medications verified by official pharmacopoeia';

  @override
  String get aiConsentTitle => 'Session Data Consent (24 Hours)';

  @override
  String get aiConsentDesc =>
      'To provide accurate guidance, AI Assistant needs temporary access to the following health records:';

  @override
  String get aiConsent24hNotice =>
      'Access is valid for strictly 24 hours and defaults to OFF (Privacy-by-Default).';

  @override
  String get scopeMedicines => 'Active medications in Medicine Cabinet';

  @override
  String get scopePrescriptions => 'Prescription details and dosages';

  @override
  String get scopeLabResults => 'Recent laboratory test results';

  @override
  String get scopeConditions => 'Underlying medical conditions & allergies';

  @override
  String get startSession24h => 'Start Session (24h)';

  @override
  String get aiDisclaimer =>
      'Note: AI Assistant provides informational guidance only from clinical references and does not replace professional medical diagnosis.';

  @override
  String get aiInputPlaceholder => 'Ask about dosage, drug interactions...';

  @override
  String get aiSuggestedQuestion1 =>
      'Should I take this medicine before or after meals?';

  @override
  String get aiSuggestedQuestion2 =>
      'What should I do if I miss a scheduled dose?';

  @override
  String get aiSuggestedQuestion3 =>
      'What are the common side effects of this medication?';

  @override
  String get aiThinking => 'AI is searching medical references...';

  @override
  String get consentRequired =>
      'Please grant session consent to begin asking questions.';

  @override
  String get communityTitle => 'Community & Consultation';

  @override
  String get forumTab => 'Medical Q&A';

  @override
  String get specialty => 'Specialty';

  @override
  String get workplace => 'Hospital / Workplace';

  @override
  String get consultationChat => '1-on-1 Doctor Consultation';

  @override
  String get sharePrescription => 'Share Prescription Card';

  @override
  String get shareLabResult => 'Share Lab Result';

  @override
  String get postQuestionTitle => 'Ask a Specialist Doctor';

  @override
  String get postPlaceholder =>
      'Describe your symptoms or questions in detail...';

  @override
  String get doctorAnswers => 'Specialist Doctor Answers';

  @override
  String get like => 'Helpful';

  @override
  String get comment => 'Comment';

  @override
  String get sharePost => 'Share';

  @override
  String get profileTitle => 'Personal Profile';

  @override
  String get personalInfo => 'Personal Information';

  @override
  String get logout => 'Log Out';

  @override
  String get logoutConfirmTitle => 'Log Out of Account?';

  @override
  String get logoutConfirmDesc =>
      'Are you sure you want to log out of MediTwin?';

  @override
  String get notificationsSettings => 'Notification & Alarm Settings';

  @override
  String get darkMode => 'Dark Mode';

  @override
  String get helpAndSupport => 'Help & Support';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get termsOfService => 'Terms of Service';

  @override
  String version(String ver) {
    return 'Version $ver';
  }

  @override
  String get helpAndFaq => 'Help & FAQ';

  @override
  String get helpBtn => 'Help';

  @override
  String get helpFaqQ1 => '1. What is MediTwin?';

  @override
  String get helpFaqA1 =>
      'MediTwin is a smart healthcare app helping you manage your medicine cabinet, vaccines, lab results, and connect with specialist doctors.';

  @override
  String get helpFaqQ2 => '2. How to sign in?';

  @override
  String get helpFaqA2 =>
      'Enter your registered 10-digit phone number and password to sign in.';

  @override
  String get helpFaqQ3 => '3. How is my data protected?';

  @override
  String get helpFaqA3 =>
      'Your personal health records are securely encrypted. AI Assistant and doctors only access data when explicitly authorized by you.';

  @override
  String get securityBadgeMedical => 'Medical Security';

  @override
  String get securityBadgeEncryption => '256-bit Encryption';

  @override
  String get loginSubtitleHeader => 'Welcome back to MediTwin';

  @override
  String get phoneHint => 'Enter phone number';

  @override
  String get passwordHint => 'Enter password';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get rememberMeShort => 'Remember';

  @override
  String get mealTimingBefore => 'Before meals';

  @override
  String get mealTimingAfter => 'After meals';

  @override
  String get mealTimingWithMeal => 'With meals';

  @override
  String get mealTimingNone => 'No preference';

  @override
  String get shapePill => 'Tablet / Pill';

  @override
  String get shapeCapsule => 'Capsule';

  @override
  String get shapeLiquid => 'Liquid / Syrup';

  @override
  String get shapeOther => 'Other form';

  @override
  String get timesPerDay => 'Times per day';

  @override
  String get timesPerDaySubtitle => 'Doses scheduled per day';

  @override
  String get tapToEditTime => 'Scheduled Times (Tap to edit)';

  @override
  String get mealRelation => 'Meal Relation';

  @override
  String get unknownDrugName => 'I don\'t know the medicine name';

  @override
  String get unknownDrugNameDesc => 'Enter shape, color or take photo';

  @override
  String get drugShape => 'Medicine Shape';

  @override
  String get drugColor => 'Medicine Color';

  @override
  String get uploadPhoto => 'Take / Upload Photo';

  @override
  String get startDate => 'Start Date';

  @override
  String get endDate => 'End Date';

  @override
  String get useDateRange => 'Use date range';

  @override
  String get useDurationDays => 'Use number of days';

  @override
  String get genderMale => 'Male';

  @override
  String get genderFemale => 'Female';

  @override
  String get genderOther => 'Other';

  @override
  String get basicInfo => 'Basic Information';

  @override
  String get ageLabel => 'Age';

  @override
  String get genderLabel => 'Gender';

  @override
  String get changePassword => 'Change Password';

  @override
  String get oldPassword => 'Old Password';

  @override
  String get changeAvatar => 'Change Avatar';

  @override
  String get editProfile => 'Edit Profile';

  @override
  String get readAll => 'Read all';

  @override
  String get noNotifications => 'No notifications';

  @override
  String get notifications => 'Notifications';

  @override
  String get addLabResult => 'Add Lab Result';

  @override
  String get addVaccine => 'Add Vaccination';

  @override
  String get saveChanges => 'Save Changes';

  @override
  String get remindersEnabled => 'Reminders are active';

  @override
  String get remindersDisabled => 'Enable to receive dose reminders';

  @override
  String doseNumber(int num) {
    return 'Dose $num';
  }

  @override
  String get guest => 'Guest';

  @override
  String get copyrightYear => '© 2026 MediTwin Vietnam';

  @override
  String get statusUpcoming => 'Upcoming';

  @override
  String get askNow => 'Ask Now';

  @override
  String get taken => 'Taken';

  @override
  String get prescription => 'Prescription';

  @override
  String get valRequired => 'This field is required.';

  @override
  String get valPhoneEmpty => 'Phone number cannot be empty.';

  @override
  String get valPhoneDigitsOnly => 'Phone number must contain only numbers.';

  @override
  String get valPhoneLength => 'Phone number must be exactly 10 digits.';

  @override
  String get valEmailEmpty => 'Please enter an email address.';

  @override
  String get valEmailInvalid => 'Invalid email address format.';

  @override
  String get valUsernameEmpty => 'Please enter a username.';

  @override
  String get valUsernameInvalid => 'Username cannot contain spaces.';

  @override
  String get valUsernameLength => 'Username must be at least 3 characters.';

  @override
  String get valPasswordEmpty => 'Please enter a password.';

  @override
  String get valPasswordLength => 'Password must be at least 8 characters.';

  @override
  String get valPasswordComplexity =>
      'Password must contain at least one letter and one number.';

  @override
  String get valConfirmPasswordEmpty => 'Please confirm your password.';

  @override
  String get valConfirmPasswordMismatch => 'Passwords do not match.';

  @override
  String get valOtpEmpty => 'Please enter the OTP code.';

  @override
  String get valOtpInvalid => 'Invalid OTP code format.';

  @override
  String get valPositiveNumberEmpty => 'Please enter a value.';

  @override
  String get valPositiveNumberNotNum => 'Value must be a valid number.';

  @override
  String get valPositiveNumberNegative => 'Value cannot be negative.';

  @override
  String get valPositiveNumberZero => 'Value must be greater than 0.';

  @override
  String aiGreeting(String name) {
    return 'Hello $name';
  }

  @override
  String get aiGreetingSubtitle => 'How can I help with your health today?';

  @override
  String get aiCapabilities => 'AI Capabilities';

  @override
  String get aiCapDrugConsult => 'Sourced medicine\ninformation';

  @override
  String get aiCapLabAnalysis => 'Read medicine\nand prescription images';

  @override
  String get aiCapHealthReminder => 'Enter questions\nby voice';

  @override
  String get aiSuggestedQuestions => 'Suggested Questions';

  @override
  String get aiPromptBloodTest => 'Look up Paracetamol medicine information';

  @override
  String get aiPromptFluMeds => 'What is Panadol 500mg used for?';

  @override
  String get aiPromptDiabetesDiet => 'What are the side effects of Metformin?';

  @override
  String get aiPromptHeadache => 'How can I attach a medicine package image?';

  @override
  String get aiDataSharing => 'Medical Data Sharing';

  @override
  String get aiDataSharingSubtitle =>
      'Select data you want AI to use for more personalized and accurate responses.';

  @override
  String get aiShareMeds => 'Current Medications';

  @override
  String get aiShareMedsSubtitle =>
      'Allow reading the dose and schedule written in your prescription';

  @override
  String get aiShareLabs => 'Lab Test Results';

  @override
  String get aiShareLabsSubtitle => 'Helps AI advise based on health metrics';

  @override
  String get aiSavePreferences => 'Save Preferences';

  @override
  String get aiCopied => 'Copied to clipboard!';

  @override
  String get aiAttachImage => 'Attach Image';

  @override
  String get aiTakePhoto => 'Take New Photo';

  @override
  String get aiPhotoLibrary => 'Photo Library';

  @override
  String get aiImageSupportHint =>
      'Read medicine names and strengths on prescriptions or packages. JPEG/PNG/WebP, up to 10 MB.';

  @override
  String get aiCapturedPhoto => 'Captured photo';

  @override
  String get aiLabPhoto => 'Lab result.jpg';

  @override
  String get aiImageAttachedHint => 'Attached image · Tap X to remove';

  @override
  String aiRecordingWithSec(int seconds) {
    return 'Recording... ${seconds}s';
  }

  @override
  String get aiVoiceRecognizing => 'Recognizing voice...';

  @override
  String get aiInputHint => 'Ask AI Health Assistant...';

  @override
  String get aiChipAnalyze => 'Look up Paracetamol';

  @override
  String get aiChipFlu => 'Panadol 500mg indications';

  @override
  String get aiChipDiabetes => 'Metformin side effects';

  @override
  String get communityMessagesTab => 'Messages';

  @override
  String get communityPostsTab => 'Posts';

  @override
  String get communitySearchPlaceholder => 'Search doctors, messages...';

  @override
  String get communityFilterAll => 'All';

  @override
  String get communityFilterUnread => 'Unread';

  @override
  String get communityFilterDoctors => 'Doctors';

  @override
  String get communityFilterGroups => 'Groups';

  @override
  String get communityNoConversations => 'No conversations yet';

  @override
  String get communityNoConversationsDesc =>
      'Start connecting with doctors or create a chat group';

  @override
  String get communityExploreDoctors => 'Explore Doctors';

  @override
  String get communitySpecialistDoctors => 'Specialist Doctors';

  @override
  String get communityCreateGroup => 'Create New Group';

  @override
  String get communityCreateGroupTitle => 'Create Chat Group';

  @override
  String get communityGroupName => 'Group Name';

  @override
  String get communitySelectMembers => 'Select Members';

  @override
  String get communityDiscussionTab => 'Discussions';

  @override
  String get communityAskDoctorTab => 'Ask Doctor';

  @override
  String get communityExperienceTab => 'Experience';

  @override
  String get communitySearchPosts => 'Search posts, symptoms...';

  @override
  String get communityAskPrompt => 'Any health questions today?';

  @override
  String get communityCreatePost => 'Post';

  @override
  String get communityCreatePostTitle => 'Create New Post';

  @override
  String get communityPostTitleLabel => 'Post Title';

  @override
  String get communityPostContentLabel => 'Detailed Content';

  @override
  String get communitySelectCategory => 'Select Category';

  @override
  String get communityCategoryHealth => 'General Health';

  @override
  String get communityCategoryNutrition => 'Nutrition';

  @override
  String get communityCategoryMeds => 'Medication';

  @override
  String get communityCategoryFitness => 'Fitness & Exercise';

  @override
  String get communityNoPosts => 'No posts in this category yet';

  @override
  String get communityBeFirstPost =>
      'Be the first to share a question or experience!';

  @override
  String get communityPostDetail => 'Post Details';

  @override
  String get communityComments => 'Comments';

  @override
  String get communityWriteComment => 'Write a comment...';

  @override
  String get communityCopyPostLink => 'Copy post link';

  @override
  String get communityPostLinkCopied => 'Post link copied to clipboard';

  @override
  String get communityReportPost => 'Report violation';

  @override
  String get communityReportThanks =>
      'Thank you for reporting. We will review this post.';

  @override
  String get communityShareRecord => 'Share Medical Record';

  @override
  String get communityShareRecordDesc =>
      'Select medical record to share in this chat.';

  @override
  String get communityCurrentCabinet => 'Current Medicine Cabinet';

  @override
  String get communityBloodTestRecord => 'Blood Test Result (10/07/2026)';

  @override
  String get communityUltrasoundRecord =>
      'Abdominal Ultrasound Result (15/06/2026)';

  @override
  String get communitySendRecord => 'Send Record';

  @override
  String get doctorProfileTitle => 'Doctor Profile';

  @override
  String get doctorVerified => 'Verified Doctor';

  @override
  String get doctorSpecialtyLabel => 'Specialty';

  @override
  String get doctorWorkplaceLabel => 'Workplace';

  @override
  String doctorExperienceYears(int years) {
    return '$years years experience';
  }

  @override
  String get doctorBioTitle => 'About & Expertise';

  @override
  String get doctorScheduleTitle => 'Working Hours & Location';

  @override
  String get doctorEducationTitle => 'Education & Experience Timeline';

  @override
  String get doctorVerificationTitle => 'Verification & Privacy';

  @override
  String get doctorConnectBtn => 'Connect for Consultation';

  @override
  String get doctorChatBtn => 'Message Doctor';

  @override
  String get doctorPendingConnection => 'Connection Pending Confirmation';

  @override
  String get doctorConnectionActive => 'Active Connection';

  @override
  String get doctorDisconnect => 'Disconnect';

  @override
  String get doctorDisconnectConfirm =>
      'Are you sure you want to disconnect from this doctor?';

  @override
  String get chatInputPlaceholder => 'Enter question or describe symptoms…';

  @override
  String get chatConnectionEnded =>
      'Connection with doctor has ended. You cannot send new messages.';

  @override
  String get chatSharedRecord => 'Shared medical record';

  @override
  String get chatDoctorGrantedAccess => 'Doctor granted access';

  @override
  String get chatManagePermissions => 'Manage Sharing Permissions';

  @override
  String get chatNoDataShared => 'No data shared';

  @override
  String chatSharingLabels(String labels) {
    return 'Sharing: $labels';
  }

  @override
  String get shareBasicHealthProfile => 'Basic Health Profile';

  @override
  String get shareBasicHealthProfileSubtitle =>
      'Name, age, phone number, and email.';

  @override
  String get shareMedicationList => 'Active Medications';

  @override
  String get shareMedicationListSubtitle => 'List of medications in cabinet.';

  @override
  String get shareAdherenceHistory => 'Adherence History';

  @override
  String get shareAdherenceHistorySubtitle =>
      'Reminder history and actual adherence rate.';

  @override
  String get shareHealthMetrics => 'Health Metrics';

  @override
  String get shareHealthMetricsSubtitle => 'Height, weight, and BMI index.';

  @override
  String get requestConnectionTitle =>
      'Connection Request & Access Permissions';

  @override
  String get requestConnectionSubtitle =>
      'You have full control over what the doctor can view. Doctors do not have default access to your data.';

  @override
  String get connectionPending => 'Connection request pending confirmation';

  @override
  String get connectionRejected => 'Connection request was rejected';

  @override
  String get connectionDisconnected => 'Connection disconnected';

  @override
  String get reconnectCTA => 'Reconnect';

  @override
  String get viewChatHistoryCTA => 'View Message History';

  @override
  String get cancelRequestCTA => 'Cancel Request';

  @override
  String get connectionCancelled => 'Connection request cancelled';

  @override
  String get connectionRequestSent => 'Connection request sent to doctor';

  @override
  String get sendConnectionRequest => 'Send Connection Request';

  @override
  String get permissionsUpdated => 'Sharing permissions updated';

  @override
  String confirmDisconnectContent(String doctorName) {
    return 'This will completely disconnect from $doctorName. The doctor will not be able to view data and the chat will close.';
  }

  @override
  String disconnectedWithDoctor(String doctorName) {
    return 'Disconnected with $doctorName';
  }

  @override
  String get disconnectAction => 'Disconnect';

  @override
  String get chatConsultationCTA => 'Consultation Chat';

  @override
  String get waitingDoctorConfirmation => 'Waiting for doctor confirmation…';

  @override
  String get connectWithDoctorCTA => 'Connect with Doctor';

  @override
  String get aboutAndSpecialty => 'About & Specialty';

  @override
  String get keyStrengths => 'Key Strengths';

  @override
  String get scheduleAndLocation => 'Working Hours & Location';

  @override
  String get consultationHours => 'Working Hours';

  @override
  String get educationAndExperience => 'Education & Experience';

  @override
  String get educationAndDegrees => 'Education & Degrees';

  @override
  String get workHistory => 'Work History';

  @override
  String get notableAchievements => 'Notable Achievements';

  @override
  String get verificationAndPrivacy => 'Verification & Privacy';

  @override
  String get licenseInfo => 'Practicing License Information';

  @override
  String get securityPolicyTitle => 'MediTwin Security Policy';

  @override
  String get securityPolicyText =>
      'Your medical data is your absolute personal property. Doctors can only view medications, health metrics, or specific records you explicitly agree to share.';

  @override
  String get verifiedBadge => 'Verified';

  @override
  String get aiRetry => 'Retry';

  @override
  String get chatInputHint => 'Enter question or describe symptoms…';

  @override
  String get managePermissionsSubtitle =>
      'The doctor can only view categories you enable.';

  @override
  String get errorGeneric => 'An error occurred. Please try again.';

  @override
  String get unavailable => 'Unavailable';

  @override
  String get communityActionError =>
      'Could not complete this action. Your draft has been kept. Please try again.';

  @override
  String get communityLoadError =>
      'Could not load data. Check your connection and try again.';

  @override
  String get communityClearSearch => 'Clear search';

  @override
  String get communityTopicsRetry => 'Reload categories';

  @override
  String get communityNoSearchResults => 'No matching results';

  @override
  String get communityTryAnotherSearch =>
      'Try another search or change the filters.';

  @override
  String get communityInboxEmptyDescription =>
      'Connect with a doctor to start a private conversation.';

  @override
  String get communityPendingRequest => 'Connection request pending';

  @override
  String get communityConnectDoctor => 'Message doctor';

  @override
  String get communityVerifiedDoctor => 'Verified doctor';

  @override
  String get communityLike => 'Like';

  @override
  String get communityDeletePost => 'Delete post';

  @override
  String get communityDeletePostConfirm =>
      'This post and its comments will be deleted. Continue?';

  @override
  String get communityReportReason => 'Reason for reporting';

  @override
  String get communityReportReasonRequired =>
      'Enter a reason with at least 5 characters.';

  @override
  String get communityPostUnavailable => 'Post unavailable';

  @override
  String get communityPostOptions => 'Post options';

  @override
  String get communityNoComments => 'No comments yet. Start the discussion.';

  @override
  String get communityPublicReminder =>
      'Posts are visible to the community. Avoid sharing phone numbers, addresses or medical records with personal information.';

  @override
  String get communityTopicRequired => 'Please select a category.';

  @override
  String get communityTitleRequired => 'Title must have at least 5 characters.';

  @override
  String get communityContentRequired =>
      'Content must have at least 10 characters.';

  @override
  String get communityPublishing => 'Publishing…';

  @override
  String get communityIncomingRequest =>
      'This doctor wants to connect and chat with you. Accept to enable messaging.';

  @override
  String get communityWaitingForDoctor =>
      'Request sent. You can send messages when the doctor accepts.';

  @override
  String get communityAcceptRequest => 'Accept';

  @override
  String get communityRejectRequest => 'Decline';

  @override
  String get communityConversationClosed =>
      'This conversation is closed. New messages cannot be sent.';

  @override
  String get communityNoMessages => 'No messages yet';

  @override
  String get communityMessagePrivacy =>
      'Messages are visible only to you and the doctor in this conversation.';

  @override
  String get communityWriteMessage => 'Write a message…';

  @override
  String get communityPrescriptionShared => 'Shared prescription';

  @override
  String get communityLoadMore => 'Load more posts';

  @override
  String get communityShareConfirmation =>
      'A copy of this record will be sent to this conversation with the doctor. Share it?';

  @override
  String get communityOwnedRecordsOnly =>
      'Select one of your records to share with the doctor in this conversation.';

  @override
  String get communityNoShareableRecords => 'No records available to share';

  @override
  String get communityOlderMessages => 'Older messages';
}
