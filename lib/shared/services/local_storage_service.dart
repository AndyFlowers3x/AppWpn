import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/user_profile.dart';

// Stub for local storage. In a real app, this would use Hive or SharedPreferences.
class LocalStorageService {
  UserProfile? _cachedProfile;
  bool _isFirstTime = true;

  Future<void> init() async {
    // Initialize Hive here
    await Future.delayed(const Duration(milliseconds: 100));
  }

  Future<void> saveUserProfile(UserProfile profile) async {
    _cachedProfile = profile;
  }

  Future<UserProfile?> getUserProfile() async {
    return _cachedProfile;
  }

  Future<void> setFirstTimeCompleted() async {
    _isFirstTime = false;
  }

  bool isFirstTime() {
    return _isFirstTime;
  }

  Future<void> clearAll() async {
    _cachedProfile = null;
    _isFirstTime = true;
  }
}

final localStorageProvider = Provider<LocalStorageService>((ref) {
  return LocalStorageService();
});
