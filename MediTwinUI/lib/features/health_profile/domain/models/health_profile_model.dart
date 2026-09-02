class HealthProfileModel {
  final String id;
  final String userId;
  final double height; // in cm
  final double weight; // in kg
  final String bloodType;
  final List<String> allergies;
  final List<String> conditions;
  final DateTime lastUpdated;

  const HealthProfileModel({
    required this.id,
    required this.userId,
    required this.height,
    required this.weight,
    required this.bloodType,
    required this.allergies,
    required this.conditions,
    required this.lastUpdated,
  });

  double get bmi {
    if (height <= 0) return 0;
    final heightInMeters = height / 100;
    return weight / (heightInMeters * heightInMeters);
  }

  HealthProfileModel copyWith({
    String? id,
    String? userId,
    double? height,
    double? weight,
    String? bloodType,
    List<String>? allergies,
    List<String>? conditions,
    DateTime? lastUpdated,
  }) {
    return HealthProfileModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      height: height ?? this.height,
      weight: weight ?? this.weight,
      bloodType: bloodType ?? this.bloodType,
      allergies: allergies ?? this.allergies,
      conditions: conditions ?? this.conditions,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }
}
