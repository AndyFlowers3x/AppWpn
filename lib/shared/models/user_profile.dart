class UserProfile {
  final String id;
  final String name;
  final String email;
  final double weight;
  final double height;
  final int age;
  final String activityLevel; // low, medium, high
  final String goal; // lose, maintain, gain
  final List<String> dietaryPreferences;
  final String? photoPath; // 🔥 NUEVO

  UserProfile({
    required this.id,
    required this.name,
    required this.email,
    this.weight = 0.0,
    this.height = 0.0,
    this.age = 0,
    this.activityLevel = 'medium',
    this.goal = 'maintain',
    this.dietaryPreferences = const [],
    this.photoPath, // 🔥 NUEVO
  });

  UserProfile copyWith({
    String? id,
    String? name,
    String? email,
    double? weight,
    double? height,
    int? age,
    String? activityLevel,
    String? goal,
    List<String>? dietaryPreferences,
    String? photoPath, // 🔥 NUEVO
  }) {
    return UserProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      weight: weight ?? this.weight,
      height: height ?? this.height,
      age: age ?? this.age,
      activityLevel: activityLevel ?? this.activityLevel,
      goal: goal ?? this.goal,
      dietaryPreferences: dietaryPreferences ?? this.dietaryPreferences,
      photoPath: photoPath ?? this.photoPath, // 🔥 NUEVO
    );
  }
}