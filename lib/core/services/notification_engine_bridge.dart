import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nutri_app/core/services/notification_service.dart';
import 'package:nutri_app/features/meals/presentation/providers/meals_provider.dart';
import 'package:nutri_app/features/hydration/presentation/providers/hydration_provider.dart';
import 'package:nutri_app/features/meal_plan/presentation/providers/meal_plan_provider.dart';
import 'package:nutri_app/features/progress/presentation/providers/weekly_summary_provider.dart';

// ══════════════════════════════════════════
// NOTIFICATION ENGINE BRIDGE
// Connects the SmartNotificationEngine to
// actual app providers so it can read
// real-time user state.
// ══════════════════════════════════════════

/// A controller widget that initializes and manages the SmartNotificationEngine.
/// Wrap your app shell with this widget to enable dynamic notifications.
class NotificationEngineController extends ConsumerStatefulWidget {
  final Widget child;

  const NotificationEngineController({
    super.key,
    required this.child,
  });

  @override
  ConsumerState<NotificationEngineController> createState() =>
      _NotificationEngineControllerState();
}

class _NotificationEngineControllerState
    extends ConsumerState<NotificationEngineController>
    with WidgetsBindingObserver {
  late final _BridgedNotificationEngine _engine;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _engine = _BridgedNotificationEngine(ref);
    
    // Initialize the notification plugin
    AppNotificationService.initialize();

    // Start monitoring after the first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _engine.start();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _engine.stop();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.resumed) {
      // When app comes to foreground, re-evaluate
      _engine.onAppResumed();
    } else if (state == AppLifecycleState.paused) {
      // App goes to background — record last interaction time
      _engine.onAppPaused();
    }
  }

  @override
  Widget build(BuildContext context) {
    // Listen to meal changes to feed the engine
    ref.listen<List<ConsumedFood>>(dailyMealsProvider, (prev, next) {
      if (prev != null && next.length > prev.length) {
        _engine.onMealLogged();
      }
    });

    // Listen to hydration changes
    ref.listen<HydrationState>(hydrationProvider, (prev, next) {
      if (prev != null && next.currentMl > prev.currentMl) {
        _engine.onHydrationLogged();
      }
    });

    return widget.child;
  }
}

// ══════════════════════════════════════════
// BRIDGED ENGINE
// Uses WidgetRef to read live provider data
// ══════════════════════════════════════════
class _BridgedNotificationEngine {
  Timer? _timer;
  final WidgetRef _ref;
  
  DateTime? _lastMealLogTime;
  DateTime? _lastHydrationTime;
  DateTime? _lastNotificationTime;
  DateTime? _appOpenTime;
  bool _morningGreetingSent = false;
  String _lastDateKey = '';
  
  // Track which notification categories have been sent today
  final Set<String> _sentToday = {};

  _BridgedNotificationEngine(this._ref);

  void start() {
    _appOpenTime = DateTime.now();
    _timer?.cancel();
    _resetDailyState();

    // Initial evaluation after a short delay
    Future.delayed(const Duration(minutes: 1), () => _evaluate());

    // Periodic check every 12 minutes
    _timer = Timer.periodic(const Duration(minutes: 12), (_) => _evaluate());
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  void onMealLogged() {
    _lastMealLogTime = DateTime.now();
  }

  void onHydrationLogged() {
    _lastHydrationTime = DateTime.now();
  }

  void onAppResumed() {
    _appOpenTime = DateTime.now();
    _resetDailyState();
    // Re-evaluate after a brief pause
    Future.delayed(const Duration(seconds: 30), () => _evaluate());
  }

  void onAppPaused() {
    // Engine continues running; re-evaluation happens on resume
  }

  void _resetDailyState() {
    final today = _todayKey();
    if (_lastDateKey != today) {
      _morningGreetingSent = false;
      _lastDateKey = today;
      _sentToday.clear();
    }
  }

  String _todayKey() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  /// Core evaluation logic
  Future<void> _evaluate() async {
    _resetDailyState();

    final now = DateTime.now();
    final hour = now.hour;

    // Rate limit: at least 20 minutes between notifications
    if (_lastNotificationTime != null &&
        now.difference(_lastNotificationTime!).inMinutes < 20) {
      return;
    }

    // Only during reasonable hours (7 AM - 10 PM)
    if (hour < 7 || hour > 22) return;

    // Read real-time state from providers
    final mealCount = _getMealCount();
    final hydrationProgress = _getHydrationProgress();
    final progressPercent = _getDailyProgressPercent();
    final streak = _getStreak();
    final hasPlan = _hasPendingPlan();

    // ────────────────────────────────────────
    // 1. MORNING GREETING (7-9 AM, once/day)
    // ────────────────────────────────────────
    if (!_morningGreetingSent && hour >= 7 && hour <= 9 && !_sentToday.contains('morning')) {
      _morningGreetingSent = true;
      _sentToday.add('morning');
      await AppNotificationService.sendMorningGreeting();
      _lastNotificationTime = now;
      return;
    }

    // ────────────────────────────────────────
    // 2. MEAL REMINDERS
    // ────────────────────────────────────────
    if (!_sentToday.contains('breakfast') && hour >= 9 && hour <= 10 && mealCount == 0) {
      _sentToday.add('breakfast');
      await AppNotificationService.sendMealReminder('Breakfast');
      _lastNotificationTime = now;
      return;
    }

    if (!_sentToday.contains('lunch') && hour >= 13 && hour <= 14 && mealCount < 2) {
      _sentToday.add('lunch');
      await AppNotificationService.sendMealReminder('Lunch');
      _lastNotificationTime = now;
      return;
    }

    if (!_sentToday.contains('dinner') && hour >= 19 && hour <= 20 && mealCount < 3) {
      _sentToday.add('dinner');
      await AppNotificationService.sendMealReminder('Dinner');
      _lastNotificationTime = now;
      return;
    }

    // ────────────────────────────────────────
    // 3. HYDRATION
    // ────────────────────────────────────────
    final timeSinceHydration = _lastHydrationTime != null
        ? now.difference(_lastHydrationTime!).inMinutes
        : 180;

    if (hydrationProgress < 0.7 && timeSinceHydration >= 120 && !_sentToday.contains('hydration_$hour')) {
      _sentToday.add('hydration_$hour');
      await AppNotificationService.sendHydrationReminder();
      _lastNotificationTime = now;
      _lastHydrationTime = now;
      return;
    }

    // ────────────────────────────────────────
    // 4. PROGRESS NUDGE & COMPLETION
    // ────────────────────────────────────────
    if (progressPercent >= 100 && !_sentToday.contains('completion')) {
      _sentToday.add('completion');
      await AppNotificationService.sendCompletionNotification();
      _lastNotificationTime = now;
      return;
    }

    if (!_sentToday.contains('progress_mid') && hour >= 14 && hour <= 15 && progressPercent < 50) {
      _sentToday.add('progress_mid');
      await AppNotificationService.sendProgressReminder(progressPercent);
      _lastNotificationTime = now;
      return;
    }

    if (!_sentToday.contains('progress_evening') && hour >= 20 && hour <= 21 && progressPercent < 85 && progressPercent > 0) {
      _sentToday.add('progress_evening');
      await AppNotificationService.sendEndOfDayReminder(progressPercent);
      _lastNotificationTime = now;
      return;
    }

    // ────────────────────────────────────────
    // 5. INACTIVITY
    // ────────────────────────────────────────
    final timeSinceMeal = _lastMealLogTime != null
        ? now.difference(_lastMealLogTime!).inMinutes
        : (_appOpenTime != null ? now.difference(_appOpenTime!).inMinutes : 0);

    if (!_sentToday.contains('inactivity') && timeSinceMeal >= 150 && mealCount < 3 && hour >= 10 && hour <= 20) {
      _sentToday.add('inactivity');
      await AppNotificationService.sendInactivityReminder();
      _lastNotificationTime = now;
      return;
    }

    // ────────────────────────────────────────
    // 6. STREAK PROTECTION
    // ────────────────────────────────────────
    if (!_sentToday.contains('streak') && hour >= 17 && hour <= 19 && mealCount == 0 && streak > 0) {
      _sentToday.add('streak');
      await AppNotificationService.sendStreakReminder(streak);
      _lastNotificationTime = now;
      return;
    }

    // ────────────────────────────────────────
    // 7. PLAN PENDING
    // ────────────────────────────────────────
    if (!_sentToday.contains('plan') && hour >= 11 && hour <= 12 && hasPlan && mealCount == 0) {
      _sentToday.add('plan');
      await AppNotificationService.sendPlanPendingReminder();
      _lastNotificationTime = now;
      return;
    }
  }

  // ── State readers using live providers ──

  int _getMealCount() {
    try {
      return _ref.read(dailyMealsProvider).length;
    } catch (_) {
      return 0;
    }
  }

  double _getHydrationProgress() {
    try {
      return _ref.read(hydrationProvider).progress;
    } catch (_) {
      return 0.0;
    }
  }

  int _getDailyProgressPercent() {
    try {
      final computed = _ref.read(computedProvider);
      final targets = _ref.read(dailyTargetsProvider);
      return (computed.dailyProgress(targets) * 100).round();
    } catch (_) {
      return 0;
    }
  }

  int _getStreak() {
    try {
      return _ref.read(validStreakProvider).count;
    } catch (_) {
      return 0;
    }
  }

  bool _hasPendingPlan() {
    try {
      final plan = _ref.read(mealPlanProvider);
      if (plan == null) return false;
      final activeDay = _ref.read(activeDayIndexProvider);
      final completed = _ref.read(completedDaysProvider);
      return !completed.contains(activeDay);
    } catch (_) {
      return false;
    }
  }
}
