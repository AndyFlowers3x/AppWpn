import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:nutri_app/features/auth/presentation/providers/auth_provider.dart';
import 'package:nutri_app/features/meals/presentation/providers/meals_provider.dart';
import 'package:nutri_app/shared/services/nutrition/nutrition_providers.dart';

class WeeklySummaryNotifier extends StateNotifier<Map<String, double>> {
  final Ref ref;
  final String? _userId;

  String get _weeklyKey => 'weekly_summary_v2_${_userId ?? "default"}';

  WeeklySummaryNotifier(this.ref, this._userId) : super({}) {
    _loadSummary();
    
    // Listen to changes in computed totals to constantly save today's progress
    ref.listen(computedProvider, (previous, next) {
      final targets = ref.read(dailyTargetsProvider);
      final progress = next.dailyProgress(targets);
      _updateTodayProgress(progress);
    });
  }

  Future<void> _loadSummary() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonStr = prefs.getString(_weeklyKey);
      if (jsonStr != null) {
        final decoded = jsonDecode(jsonStr) as Map<String, dynamic>;
        state = decoded.map((key, value) => MapEntry(key, (value as num).toDouble()));
      }
    } catch (_) {
      state = {};
    }
    
    // Initialize today's progress immediately
    Future.microtask(() {
      final targets = ref.read(dailyTargetsProvider);
      final computed = ref.read(computedProvider);
      _updateTodayProgress(computed.dailyProgress(targets));
    });
  }

  Future<void> _updateTodayProgress(double progress) async {
    final today = _getDateKey(DateTime.now());
    final newState = Map<String, double>.from(state);
    
    // Check if we just crossed the 1.0 threshold
    bool crossedThreshold = (state[today] ?? 0.0) < 1.0 && progress >= 1.0;
    
    newState[today] = progress;
    state = newState;
    await _saveSummary(newState);
    
    if (crossedThreshold) {
      ref.read(validStreakProvider.notifier).incrementStreakToday();
    }
  }

  Future<void> _saveSummary(Map<String, double> summary) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_weeklyKey, jsonEncode(summary));
    } catch (_) {}
  }

  String _getDateKey(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  // Gets the last 7 days including today
  Map<String, double> getLast7Days() {
    final Map<String, double> result = {};
    final now = DateTime.now();
    for (int i = 6; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      final key = _getDateKey(date);
      result[key] = state[key] ?? 0.0;
    }
    return result;
  }
}

final weeklySummaryProvider = StateNotifierProvider<WeeklySummaryNotifier, Map<String, double>>((ref) {
  final userId = ref.watch(authProvider.select((s) => s.user?.id));
  return WeeklySummaryNotifier(ref, userId);
});

// A provider that handles daily reset and streak evaluation
class DailyResetManager {
  final Ref ref;

  String get _lastLoginKey {
    final user = ref.read(authProvider).user;
    return 'last_login_date_${user?.id ?? "default"}';
  }
  
  String get _streakKey {
    final user = ref.read(authProvider).user;
    return 'streak_count_v2_${user?.id ?? "default"}';
  }

  DailyResetManager(this.ref);

  Future<bool> checkAndResetDaily() async {
    final prefs = await SharedPreferences.getInstance();
    final today = _getDateKey(DateTime.now());
    final lastLogin = prefs.getString(_lastLoginKey);
    bool failedTargets = false;

    if (lastLogin != null && lastLogin != today) {
      // It's a new day! We must evaluate the previous days.
      final weeklySummary = ref.read(weeklySummaryProvider.notifier).state;
      
      final lastDate = DateTime.parse(lastLogin);
      final now = DateTime.now();
      final todayDate = DateTime(now.year, now.month, now.day);
      final diffDays = todayDate.difference(lastDate).inDays;
      
      if (diffDays == 1) {
        final yesterday = _getDateKey(now.subtract(const Duration(days: 1)));
        final yesterdayProgress = weeklySummary[yesterday] ?? 0.0;
        if (yesterdayProgress < 1.0) {
           await ref.read(validStreakProvider.notifier).incrementMissedDays(1);
           failedTargets = true;
        }
      } else if (diffDays > 1) {
        await ref.read(validStreakProvider.notifier).incrementMissedDays(diffDays);
        failedTargets = true;
      }

      // Reset Daily Data
      await _resetDailyData();
    } else if (lastLogin == null) {
      // First time login
      await prefs.setInt(_streakKey, 0);
    }

    // Update last login
    await prefs.setString(_lastLoginKey, today);
    ref.read(validStreakProvider.notifier).refresh();
    
    return failedTargets;
  }

  Future<void> _resetDailyData() async {
    // We can clear meals by changing date in dailyNutritionProvider, 
    // but the DailyNutritionNotifier creates a new Day if it's a new date anyway.
    // However, we should also reset hydration.
    // Let's just force the DailyNutritionNotifier to the new date.
    final dailyNotifier = ref.read(dailyNutritionProvider.notifier);
    await dailyNotifier.changeDate(DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day));
  }

  String _getDateKey(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
}

final dailyResetProvider = Provider((ref) => DailyResetManager(ref));

class StreakData {
  final int count;
  final int missedDays;
  StreakData({required this.count, required this.missedDays});
}

final enhancedStreakProvider = Provider<StreakData>((ref) {
  return ref.watch(validStreakProvider);
});

class EnhancedStreakNotifier extends StateNotifier<StreakData> {
  final Ref ref;
  final String? _userId;
  String get _streakKey => 'streak_count_v2_${_userId ?? "default"}';
  String get _missedKey => 'missed_days_v2_${_userId ?? "default"}';

  EnhancedStreakNotifier(this.ref, this._userId) : super(StreakData(count: 0, missedDays: 0)) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    state = StreakData(
      count: prefs.getInt(_streakKey) ?? 0,
      missedDays: prefs.getInt(_missedKey) ?? 0,
    );
  }
  
  Future<void> incrementStreakToday() async {
    final prefs = await SharedPreferences.getInstance();
    final today = '${DateTime.now().year}-${DateTime.now().month}-${DateTime.now().day}';
    final lastIncrement = prefs.getString('last_streak_increment_${_userId ?? "default"}');
    
    if (lastIncrement != today) {
       final newStreak = state.count + 1;
       state = StreakData(count: newStreak, missedDays: 0);
       await prefs.setInt(_streakKey, newStreak);
       await prefs.setInt(_missedKey, 0);
       await prefs.setString('last_streak_increment_${_userId ?? "default"}', today);
    }
  }

  Future<void> incrementMissedDays(int days) async {
    final prefs = await SharedPreferences.getInstance();
    final newMissed = state.missedDays + days;
    
    if (newMissed >= 6) {
      state = StreakData(count: 0, missedDays: 0);
      await prefs.setInt(_streakKey, 0);
      await prefs.setInt(_missedKey, 0);
    } else {
      state = StreakData(count: state.count, missedDays: newMissed);
      await prefs.setInt(_missedKey, newMissed);
    }
  }
  
  void refresh() {
    _load();
  }
}

final validStreakProvider = StateNotifierProvider<EnhancedStreakNotifier, StreakData>((ref) {
  final userId = ref.watch(authProvider.select((s) => s.user?.id));
  return EnhancedStreakNotifier(ref, userId);
});
