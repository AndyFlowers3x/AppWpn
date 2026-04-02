import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_profile.dart';

class LocalStorageService {
  static const _userKey = 'user_profile';

  Future<void> saveUserProfile(UserProfile profile) async {
    final prefs = await SharedPreferences.getInstance();

    final data = jsonEncode({
      'id': profile.id,
      'name': profile.name,
      'email': profile.email,
      'weight': profile.weight,
      'height': profile.height,
      'age': profile.age,
      'activityLevel': profile.activityLevel,
      'goal': profile.goal,
      'dietaryPreferences': profile.dietaryPreferences,
      'photoPath': profile.photoPath,
    });

    await prefs.setString(_userKey, data);
  }

  Future<UserProfile?> getUserProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_userKey);

    if (data == null) return null;

    final json = jsonDecode(data);

    return UserProfile(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      weight: (json['weight'] ?? 0).toDouble(),
      height: (json['height'] ?? 0).toDouble(),
      age: json['age'] ?? 0,
      activityLevel: json['activityLevel'] ?? 'medium',
      goal: json['goal'] ?? 'maintain',
      dietaryPreferences: List<String>.from(json['dietaryPreferences'] ?? []),
      photoPath: json['photoPath'],
    );
  }

  Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}

final localStorageProvider = Provider<LocalStorageService>((ref) {
  return LocalStorageService();
});