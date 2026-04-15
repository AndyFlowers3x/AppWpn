class UserProfile {
  final String id;
  final String name;
  final String email;
  final double weight;       // lb
  final double height;       // total inches (e.g., 68.0 for 5'8")
  final int age;
  final String activityLevel;
  final String goal;
  final List<String> dietaryPreferences;
  final String? photoPath;

  UserProfile({
    required this.id,
    required this.name,
    required this.email,
    this.weight = 0.0,
    this.height = 0.0,
    this.age = 0,
    this.activityLevel = 'Medio',
    this.goal = 'Mantenimiento',
    this.dietaryPreferences = const [],
    this.photoPath,
  });

  // Display helpers for height (stored as total inches)
  int get heightFt => height > 0 ? (height / 12).floor() : 0;
  int get heightIn => height > 0 ? (height % 12).round() : 0;
  String get heightDisplay => height > 0 ? "$heightFt'$heightIn\"" : "0'0\"";

  /// Migrate height from old format (feet.decimal, e.g., 5.8) to total inches (68)
  static double migrateHeight(double stored) {
    if (stored <= 0) return 0;
    if (stored >= 12) return stored; // Already in total inches
    // Old format: feet.decimal (e.g., 5.8 = 5 ft 8 in)
    final feet = stored.truncate();
    final inches = ((stored - feet) * 10).round();
    return (feet * 12 + inches).toDouble();
  }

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
    String? photoPath,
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
      photoPath: photoPath ?? this.photoPath,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'weight': weight,
        'height': height,
        'age': age,
        'activityLevel': activityLevel,
        'goal': goal,
        'dietaryPreferences': dietaryPreferences,
        'photoPath': photoPath,
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
        id: json['id'] ?? '',
        name: json['name'] ?? 'Usuario',
        email: json['email'] ?? '',
        weight: (json['weight'] ?? 0.0).toDouble(),
        height: migrateHeight((json['height'] ?? 0.0).toDouble()),
        age: json['age'] ?? 0,
        activityLevel: json['activityLevel'] ?? 'Medio',
        goal: json['goal'] ?? 'Mantenimiento',
        dietaryPreferences:
            List<String>.from(json['dietaryPreferences'] ?? []),
        photoPath: json['photoPath'],
      );
}