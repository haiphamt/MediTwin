class VerificationRequest {
  final String id;
  final String name;
  final String email;
  final DateTime submittedAt;
  final String certificateUrl;

  VerificationRequest({
    required this.id,
    required this.name,
    required this.email,
    required this.submittedAt,
    required this.certificateUrl,
  });
}
