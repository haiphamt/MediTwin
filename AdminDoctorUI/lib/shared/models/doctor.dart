class Doctor {
  final String id;
  final String name;
  final String email;
  final String specialty;
  final bool isVerified;

  const Doctor({
    required this.id,
    required this.name,
    required this.email,
    required this.specialty,
    this.isVerified = false,
  });
}
