import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

// ══════════════════════════════════════════
// NOTIFICATION SETTINGS MODEL
// ══════════════════════════════════════════
class NotificationSettings {
  final bool mealsEnabled;
  final bool hydrationEnabled;
  final bool progressEnabled;
  final bool streakEnabled;
  final bool inactivityEnabled;
  final TimeOfDay breakfastTime;
  final TimeOfDay lunchTime;
  final TimeOfDay dinnerTime;
  final int hydrationIntervalMinutes;

  const NotificationSettings({
    this.mealsEnabled = true,
    this.hydrationEnabled = true,
    this.progressEnabled = true,
    this.streakEnabled = true,
    this.inactivityEnabled = true,
    this.breakfastTime = const TimeOfDay(hour: 8, minute: 0),
    this.lunchTime = const TimeOfDay(hour: 13, minute: 0),
    this.dinnerTime = const TimeOfDay(hour: 19, minute: 0),
    this.hydrationIntervalMinutes = 120,
  });

  NotificationSettings copyWith({
    bool? mealsEnabled, bool? hydrationEnabled, bool? progressEnabled,
    bool? streakEnabled, bool? inactivityEnabled,
    TimeOfDay? breakfastTime, TimeOfDay? lunchTime, TimeOfDay? dinnerTime,
    int? hydrationIntervalMinutes,
  }) => NotificationSettings(
    mealsEnabled: mealsEnabled ?? this.mealsEnabled,
    hydrationEnabled: hydrationEnabled ?? this.hydrationEnabled,
    progressEnabled: progressEnabled ?? this.progressEnabled,
    streakEnabled: streakEnabled ?? this.streakEnabled,
    inactivityEnabled: inactivityEnabled ?? this.inactivityEnabled,
    breakfastTime: breakfastTime ?? this.breakfastTime,
    lunchTime: lunchTime ?? this.lunchTime,
    dinnerTime: dinnerTime ?? this.dinnerTime,
    hydrationIntervalMinutes: hydrationIntervalMinutes ?? this.hydrationIntervalMinutes,
  );

  Map<String, dynamic> toJson() => {
    'mealsEnabled': mealsEnabled, 'hydrationEnabled': hydrationEnabled,
    'progressEnabled': progressEnabled, 'streakEnabled': streakEnabled,
    'inactivityEnabled': inactivityEnabled,
    'breakfastHour': breakfastTime.hour, 'breakfastMinute': breakfastTime.minute,
    'lunchHour': lunchTime.hour, 'lunchMinute': lunchTime.minute,
    'dinnerHour': dinnerTime.hour, 'dinnerMinute': dinnerTime.minute,
    'hydrationInterval': hydrationIntervalMinutes,
  };

  factory NotificationSettings.fromJson(Map<String, dynamic> j) => NotificationSettings(
    mealsEnabled: j['mealsEnabled'] ?? true,
    hydrationEnabled: j['hydrationEnabled'] ?? true,
    progressEnabled: j['progressEnabled'] ?? true,
    streakEnabled: j['streakEnabled'] ?? true,
    inactivityEnabled: j['inactivityEnabled'] ?? true,
    breakfastTime: TimeOfDay(hour: j['breakfastHour'] ?? 8, minute: j['breakfastMinute'] ?? 0),
    lunchTime: TimeOfDay(hour: j['lunchHour'] ?? 13, minute: j['lunchMinute'] ?? 0),
    dinnerTime: TimeOfDay(hour: j['dinnerHour'] ?? 19, minute: j['dinnerMinute'] ?? 0),
    hydrationIntervalMinutes: j['hydrationInterval'] ?? 120,
  );
}

// ══════════════════════════════════════════
// NOTIFICATION CHANNELS
// ══════════════════════════════════════════
class _NotificationChannels {
  static const mealReminder = 'wpn_meal_channel';
  static const hydration = 'wpn_hydration_channel';
  static const motivation = 'wpn_motivation_channel';
  static const streak = 'wpn_streak_channel';
  static const inactivity = 'wpn_inactivity_channel';
}

// ══════════════════════════════════════════
// NOTIFICATION IDS (unique per category)
// ══════════════════════════════════════════
class _NotifId {
  static const morningGreeting = 1001;
  static const hydration = 2001;
  static const progressNudge = 3001;
  static const motivational = 3002;
  static const streakReminder = 4001;
  static const inactivity = 5001;
  static const planPending = 5002;
  static const endOfDay = 5003;
}

// ══════════════════════════════════════════
// NOTIFICATION SERVICE — CORE
// ══════════════════════════════════════════
class AppNotificationService {
  static final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  static bool _initialized = false;

  static Future<void> initialize() async {
    if (_initialized) return;

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _plugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    // Request notification permissions on Android 13+
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();

    _initialized = true;
  }

  static void _onNotificationTapped(NotificationResponse response) {
    // Could navigate to specific screens based on payload
    debugPrint('[WPN] Notification tapped: ${response.payload}');
  }

  // ── Generic show method ──
  static Future<void> showInstant({
    required int id,
    required String title,
    required String body,
    String channelId = _NotificationChannels.motivation,
    String channelName = 'WPN Notifications',
    String channelDescription = 'Health and meal reminders',
    String? payload,
  }) async {
    await initialize();
    await _plugin.show(
      id,
      title,
      body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          channelId,
          channelName,
          channelDescription: channelDescription,
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
          styleInformation: BigTextStyleInformation(body),
          color: const Color(0xFFFFA726),
          enableVibration: true,
          playSound: true,
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      payload: payload,
    );
  }

  // ══════════════════════════════════════════
  // SMART CONTEXTUAL NOTIFICATIONS
  // ══════════════════════════════════════════

  /// Morning greeting — first notification of the day
  static Future<void> sendMorningGreeting() async {
    await showInstant(
      id: _NotifId.morningGreeting,
      title: 'Good morning ☀️',
      body: 'Ready to start your healthy day?',
      channelId: _NotificationChannels.motivation,
      channelName: 'Motivation',
      payload: 'morning_greeting',
    );
  }

  /// Meal reminder — dynamic based on which meal is pending
  static Future<void> sendMealReminder(String mealName) async {
    final messages = [
      'Your plan for today is waiting 🥗 Don\'t leave it unfinished!',
      'Time for your next meal 🍎 Have you logged it yet?',
      'Quick reminder ⏰ Your next meal is waiting',
      '🍽️ Time for $mealName! Stay on track with your plan.',
      '⏰ $mealName is ready — fuel your body right!',
      '🥗 Don\'t forget your $mealName. Your goals depend on it!',
    ];
    messages.shuffle();
    await showInstant(
      id: mealName.hashCode.abs() % 9000 + 1000,
      title: '$mealName Reminder 🍽️',
      body: messages.first,
      channelId: _NotificationChannels.mealReminder,
      channelName: 'Meal Reminders',
      channelDescription: 'Reminders to log your meals',
      payload: 'meal_reminder_$mealName',
    );
  }

  /// Hydration reminder
  static Future<void> sendHydrationReminder() async {
    final messages = [
      'Don\'t forget to stay hydrated 💧 Your body needs it!',
      '💧 Time for a glass of water! Stay hydrated.',
      '🚰 Drink water now — your body will thank you.',
      '💦 Hydration check! Have you had water recently?',
    ];
    messages.shuffle();
    await showInstant(
      id: _NotifId.hydration,
      title: 'Hydration 💧',
      body: messages.first,
      channelId: _NotificationChannels.hydration,
      channelName: 'Hydration',
      channelDescription: 'Water intake reminders',
      payload: 'hydration',
    );
  }

  /// Progress reminder — adaptive based on daily completion %
  static Future<void> sendProgressReminder(int progressPercent) async {
    final List<String> highMessages = [
      'You\'re doing great 👍 Finish your day strong!',
      'Almost there! Just a final push to reach 100% today 🔥',
      'Excellent work today! Don\'t stop now, finish your plan 🥗',
      'You are crushing your goals today! Keep that momentum going 💪',
      'Only a little bit left! Your future self will thank you for finishing 🎯',
      'Finish line is in sight! Log your last items and secure that streak 🏆',
      'Your dedication is inspiring. Just one more meal to go! ✨',
      'Stay strong, stay focused. You are moments away from a perfect day! 🌟',
      'Don\'t let today slip away. Complete the final touches on your diet! 🍎',
      'Almost perfect! Let\'s close the day with 100% completion 💯',
    ];

    final List<String> mediumMessages = [
      'Small steps, big changes 💪 Keep going with your diet!',
      'You are halfway there! Let\'s make the rest of the day count ✨',
      'Don\'t give up now! A strong finish makes a successful day 🏃',
      'You\'ve made progress! Keep feeding your body the right nutrients 🥑',
      'Consistency is key. You can still reach your goal today! ⏳',
      'Half the battle is won! Don\'t lose focus now. 🎯',
      'You are building a better version of yourself. Keep logging! 💪',
      'Every bite matters. Make sure to complete your remaining meals! 🥗',
      'The day isn\'t over yet. Let\'s get that progress bar moving! 🚀',
      'Don\'t settle for halfway. Push yourself to finish the plan today! 🔥',
    ];

    final List<String> lowMessages = [
      'You still need to complete your diet today 👀 There\'s still time!',
      'Ready to continue? Your progress depends on you 🔥',
      'Every meal counts! Don\'t forget to log your food 🍽️',
      'A slow start doesn\'t mean a bad day. Let\'s get back on track! 🚀',
      'Your goals are waiting for you. Take action now and finish the day right! 📈',
      'Don\'t ignore your health. Open the app and log your first meal! 🥑',
      'Your body needs fuel to succeed. Have you eaten yet? 🍎',
      'It\'s never too late to turn the day around. Start logging! ✨',
      'A great day starts with a great meal. Let\'s get started! 🥗',
      'Don\'t break your commitment. Your health is your priority! 🏆',
    ];

    highMessages.shuffle();
    mediumMessages.shuffle();
    lowMessages.shuffle();

    String body;
    if (progressPercent >= 80) {
      body = highMessages.first;
    } else if (progressPercent >= 40) {
      body = mediumMessages.first;
    } else {
      body = lowMessages.first;
    }
    await showInstant(
      id: _NotifId.progressNudge,
      title: 'Daily Progress — $progressPercent%',
      body: body,
      channelId: _NotificationChannels.motivation,
      channelName: 'Motivation',
      payload: 'progress',
    );
  }

  /// Streak reminder — protect or build the streak
  static Future<void> sendStreakReminder(int streak) async {
    if (streak > 0) {
      await showInstant(
        id: _NotifId.streakReminder,
        title: 'Don\'t lose your streak 🔥',
        body: '$streak days strong! Your progress matters. Log your meals today to keep it going!',
        channelId: _NotificationChannels.streak,
        channelName: 'Streak',
        channelDescription: 'Streak protection alerts',
        payload: 'streak',
      );
    } else {
      await showInstant(
        id: _NotifId.streakReminder,
        title: 'Want to start today? 🌱',
        body: 'It\'s never too late. Complete 100% of your goals to begin a new streak!',
        channelId: _NotificationChannels.streak,
        channelName: 'Streak',
        payload: 'streak',
      );
    }
  }

  /// Completion notification — when progress hits 100%
  static Future<void> sendCompletionNotification() async {
    final messages = [
      'Congratulations! 🎉 You completed 100% of your diet today!',
      'Perfect score! 💯 Your body thanks you for the great nutrition.',
      'Goal crushed! 🏆 You hit all your targets today. Keep it up!',
      'Amazing discipline! 🌟 You finished your meal plan completely.',
      'Flawless victory! 🥑 All meals logged, all macros hit. Rest well!',
    ];
    messages.shuffle();
    await showInstant(
      id: 9999,
      title: 'Daily Goal Achieved! 🏆',
      body: messages.first,
      channelId: _NotificationChannels.motivation,
      channelName: 'Motivation',
      payload: 'completion',
    );
  }

  /// Inactivity reminder — user hasn't interacted
  static Future<void> sendInactivityReminder() async {
    final messages = [
      'You still need to complete your diet today 👀 There\'s still time!',
      'Ready to continue? Your progress depends on you 🔥',
      'Want to start today? 🌱 It\'s never too late',
      'We miss you! 👋 You haven\'t logged any meals today. Open the app to stay on track.',
    ];
    messages.shuffle();
    await showInstant(
      id: _NotifId.inactivity,
      title: 'We Miss You! 👋',
      body: messages.first,
      channelId: _NotificationChannels.inactivity,
      channelName: 'Inactivity',
      channelDescription: 'Reminders when you haven\'t used the app',
      payload: 'inactivity',
    );
  }

  /// Motivational nudge — general encouragement
  static Future<void> sendMotivationalNudge() async {
    final messages = [
      'Good morning ☀️ Ready to start your healthy day?',
      'Small steps, big changes 💪 Keep going with your diet!',
      'Ready to continue? Your progress depends on you 🔥',
      'You\'re doing great 👍 Finish your day strong!',
      'Don\'t lose your streak 🔥 Your progress matters',
      'Want to start today? 🌱 It\'s never too late',
      'A healthy outside starts from the inside. Eat well today! 🥗',
      'Remember why you started. Keep pushing towards your goal! 🎯',
      'Your body is your temple. Nourish it with the right food 🥑',
      'Discipline is choosing between what you want now and what you want most ⏳',
      'Success is built on daily habits. Keep up the good work! 📈',
      'You are stronger than your cravings! Stick to the plan 💪',
      'Every healthy meal is a step closer to your best version ✨',
      'Don\'t stop until you\'re proud. You got this! 🚀',
      'Believe in yourself! Your dedication will pay off 🙌',
      'Hydrate, eat well, sleep well. The recipe for success! 💧',
      'You have the power to change your life today. 🌟',
      'Your health is an investment, not an expense. 🏆',
      'Make today count! Your future self is watching. 👀',
      'Focus on the process, the results will follow! 🍎',
    ];
    messages.shuffle();
    await showInstant(
      id: _NotifId.motivational,
      title: 'Weightloss Pro Nutrition 💪',
      body: messages.first,
      channelId: _NotificationChannels.motivation,
      channelName: 'Motivation',
      payload: 'motivation',
    );
  }

  /// Plan pending — user has a plan but hasn't completed it
  static Future<void> sendPlanPendingReminder() async {
    await showInstant(
      id: _NotifId.planPending,
      title: 'Your plan for today is waiting 🥗',
      body: 'Don\'t leave it unfinished! Open the app and check your meal plan.',
      channelId: _NotificationChannels.mealReminder,
      channelName: 'Meal Reminders',
      payload: 'plan_pending',
    );
  }

  /// End of day encouragement
  static Future<void> sendEndOfDayReminder(int progressPercent) async {
    String body;
    if (progressPercent >= 90) {
      body = 'You\'re doing great 👍 Finish your day strong! Just a little more to hit 100%.';
    } else {
      body = 'You still need to complete your diet today 👀 There\'s still time!';
    }
    await showInstant(
      id: _NotifId.endOfDay,
      title: 'End of Day Check 🌙',
      body: body,
      channelId: _NotificationChannels.motivation,
      channelName: 'Motivation',
      payload: 'end_of_day',
    );
  }
}

// ══════════════════════════════════════════
// NOTIFICATION SETTINGS PROVIDER
// ══════════════════════════════════════════
class NotificationSettingsNotifier extends StateNotifier<NotificationSettings> {
  final String? _userId;
  String get _key => 'notification_settings_$_userId';

  NotificationSettingsNotifier(this._userId) : super(const NotificationSettings()) {
    _load();
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      if (raw != null) state = NotificationSettings.fromJson(jsonDecode(raw));
    } catch (_) {}
  }

  Future<void> _save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, jsonEncode(state.toJson()));
    } catch (_) {}
  }

  void toggleMeals(bool v) { state = state.copyWith(mealsEnabled: v); _save(); }
  void toggleHydration(bool v) { state = state.copyWith(hydrationEnabled: v); _save(); }
  void toggleProgress(bool v) { state = state.copyWith(progressEnabled: v); _save(); }
  void toggleStreak(bool v) { state = state.copyWith(streakEnabled: v); _save(); }
  void toggleInactivity(bool v) { state = state.copyWith(inactivityEnabled: v); _save(); }
  void setBreakfastTime(TimeOfDay t) { state = state.copyWith(breakfastTime: t); _save(); }
  void setLunchTime(TimeOfDay t) { state = state.copyWith(lunchTime: t); _save(); }
  void setDinnerTime(TimeOfDay t) { state = state.copyWith(dinnerTime: t); _save(); }
  void setHydrationInterval(int m) { state = state.copyWith(hydrationIntervalMinutes: m); _save(); }
}

final notificationSettingsProvider = StateNotifierProvider<NotificationSettingsNotifier, NotificationSettings>((ref) {
  return NotificationSettingsNotifier(null); // Will be overridden with userId in app
});
