import '../../domain/entities/verification.dart';

class VerificationModel {
  final String verificationID;
  final String userID;
  final String? licenseNumber;
  final String? specialty;
  final String? workplace;
  final String? evidenceFileURL;
  final String status;
  final String? reason;

  VerificationModel({
    required this.verificationID,
    required this.userID,
    this.licenseNumber,
    this.specialty,
    this.workplace,
    this.evidenceFileURL,
    required this.status,
    this.reason,
  });

  factory VerificationModel.fromJson(
    Map<String, dynamic> json,
  ) => VerificationModel(
    verificationID: json['VerificationID'] ?? json['verification_id'] ?? '',
    userID: json['UserID'] ?? json['user_id'] ?? '',
    licenseNumber: json['LicenseNumber'] ?? json['license_number'],
    specialty: json['Specialty'] ?? json['specialty'],
    workplace: json['Workplace'] ?? json['workplace'],
    evidenceFileURL: json['EvidenceFileURL'] ?? json['evidence_file_url'],
    status: json['Status'] ?? json['status'] ?? 'pending',
    reason:
        json['reason'], // Or maybe this is stored in another way, but keeping it for UI
  );

  Verification toEntity() => Verification(
    verificationID: verificationID,
    userID: userID,
    licenseNumber: licenseNumber,
    specialty: specialty,
    workplace: workplace,
    evidenceFileURL: evidenceFileURL,
    status: status,
    reason: reason,
  );
}
