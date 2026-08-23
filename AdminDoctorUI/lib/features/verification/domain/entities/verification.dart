class Verification {
  final String verificationID;
  final String userID;
  final String? licenseNumber;
  final String? specialty;
  final String? workplace;
  final String? evidenceFileURL;
  final String status; // pending, approved, rejected
  final String? reason; // For rejected status

  const Verification({
    required this.verificationID,
    required this.userID,
    this.licenseNumber,
    this.specialty,
    this.workplace,
    this.evidenceFileURL,
    required this.status,
    this.reason,
  });
}
