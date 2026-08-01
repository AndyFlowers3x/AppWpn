import 'package:flutter/material.dart';

enum AppLanguage { es, en, fr, it }

enum AppWeightUnit { kg, lb }

class AppSettings {
  final ThemeMode themeMode;
  final AppLanguage language;
  final AppWeightUnit weightUnit;
  final bool notificationsEnabled;

  AppSettings({
    this.themeMode = ThemeMode.system,
    this.language = AppLanguage.en,
    this.weightUnit = AppWeightUnit.kg,
    this.notificationsEnabled = true,
  });

  AppSettings copyWith({
    ThemeMode? themeMode,
    AppLanguage? language,
    AppWeightUnit? weightUnit,
    bool? notificationsEnabled,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      language: language ?? this.language,
      weightUnit: weightUnit ?? this.weightUnit,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
    );
  }
}
