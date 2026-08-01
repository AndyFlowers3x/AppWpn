import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:nutri_app/features/settings/domain/models/settings_model.dart';

final settingsProvider = StateNotifierProvider<SettingsNotifier, AppSettings>((ref) {
  return SettingsNotifier();
});

class SettingsNotifier extends StateNotifier<AppSettings> {
  SettingsNotifier() : super(AppSettings()) {
    _loadSettings();
  }

  static const String _keyTheme = 'setting_theme';
  static const String _keyLanguage = 'setting_language';
  static const String _keyUnit = 'setting_unit';
  static const String _keyNotifications = 'setting_notifications';

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    
    final themeIndex = prefs.getInt(_keyTheme);
    final langIndex = prefs.getInt(_keyLanguage);
    final unitIndex = prefs.getInt(_keyUnit);
    final notifications = prefs.getBool(_keyNotifications);

    state = AppSettings(
      themeMode: themeIndex != null ? ThemeMode.values[themeIndex] : ThemeMode.system,
      language: AppLanguage.en, // Forced English – single-language app
      weightUnit: unitIndex != null ? AppWeightUnit.values[unitIndex] : AppWeightUnit.kg,
      notificationsEnabled: notifications ?? true,
    );
    // Persist English so it doesn't revert
    await prefs.setInt(_keyLanguage, AppLanguage.en.index);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyTheme, mode.index);
  }

  Future<void> setLanguage(AppLanguage language) async {
    state = state.copyWith(language: language);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyLanguage, language.index);
  }

  Future<void> setWeightUnit(AppWeightUnit unit) async {
    state = state.copyWith(weightUnit: unit);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyUnit, unit.index);
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    state = state.copyWith(notificationsEnabled: enabled);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyNotifications, enabled);
  }
}
