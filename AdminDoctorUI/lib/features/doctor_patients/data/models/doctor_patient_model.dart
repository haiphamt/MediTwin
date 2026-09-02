class DoctorPatientModel {
  final String id;
  final String name;
  final String email;
  final int age;
  final String gender;
  final String lastVisit;
  DoctorPatientModel({
    required this.id,
    required this.name,
    required this.email,
    required this.age,
    required this.gender,
    required this.lastVisit,
  });
  factory DoctorPatientModel.fromJson(Map<String, dynamic> json) =>
      DoctorPatientModel(
        id: json['id'],
        name: json['name'],
        email: json['email'],
        age: json['age'],
        gender: json['gender'],
        lastVisit: json['lastVisit'],
      );
}
