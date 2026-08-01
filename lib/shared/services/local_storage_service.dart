import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_profile.dart';

class LocalStorageService {
  final String _userId;
  String get _userKey => 'user_profile_v2_$_userId';

  LocalStorageService(this._userId);

  Future<void> saveUserProfile(UserProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userKey, jsonEncode(profile.toJson()));
  }

  Future<UserProfile?> getUserProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_userKey);
    if (data == null) return null;
    try {
      return UserProfile.fromJson(jsonDecode(data));
    } catch (_) {
      return null;
    }
  }

  Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userKey);
    await prefs.remove('weekly_summary_v2_$_userId');
    await prefs.remove('last_login_date_$_userId');
    await prefs.remove('streak_count_v2_$_userId');
    await prefs.remove('hydration_logs_$_userId'); // Just in case
    await prefs.remove('saved_weekly_plan_$_userId');
    await prefs.remove('completed_days_set_$_userId');
    await prefs.remove('active_day_index_$_userId');
    await prefs.remove('completion_timestamps_$_userId');
    await prefs.remove('meal_plan_streak_$_userId');
    await prefs.remove('meal_plan_last_completion_$_userId');
  }
}

final localStorageProvider = Provider.family<LocalStorageService, String>((ref, userId) {
  return LocalStorageService(userId);
});