import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

// ============================================
// HYDRATION STATE
// ============================================
class HydrationState {
  final double currentMl;      // ml consumed today
  final double targetMl;       // daily target (default 2500ml)
  final List<HydrationEntry> entries;
  final String dateKey;        // YYYY-MM-DD for daily reset

  const HydrationState({
    this.currentMl = 0,
    this.targetMl = 2500,
    this.entries = const [],
    this.dateKey = '',
  });

  double get currentOz => currentMl / 29.5735;   // ml → oz
  double get targetOz => targetMl / 29.5735;
  double get progress => targetMl > 0 ? (currentMl / targetMl).clamp(0.0, 1.5) : 0.0;
  int get glassCount => (currentMl / 250).floor(); // ~8oz glasses

  HydrationState copyWith({
    double? currentMl,
    double? targetMl,
    List<HydrationEntry>? entries,
    String? dateKey,
  }) {
    return HydrationState(
      currentMl: currentMl ?? this.currentMl,
      targetMl: targetMl ?? this.targetMl,
      entries: entries ?? this.entries,
      dateKey: dateKey ?? this.dateKey,
    );
  }

  Map<String, dynamic> toJson() => {
    'currentMl': currentMl,
    'targetMl': targetMl,
    'entries': entries.map((e) => e.toJson()).toList(),
    'dateKey': dateKey,
  };

  factory HydrationState.fromJson(Map<String, dynamic> json) {
    return HydrationState(
      currentMl: (json['currentMl'] as num?)?.toDouble() ?? 0,
      targetMl: (json['targetMl'] as num?)?.toDouble() ?? 2500,
      entries: (json['entries'] as List?)
              ?.map((e) => HydrationEntry.fromJson(e))
              .toList() ??
          [],
      dateKey: json['dateKey'] as String? ?? '',
    );
  }
}

// ============================================
// HYDRATION ENTRY
// ============================================
class HydrationEntry {
  final String id;
  final double amountMl;
  final String type; // 'water', 'coffee', 'tea', 'juice', 'other'
  final DateTime timestamp;

  const HydrationEntry({
    required this.id,
    required this.amountMl,
    this.type = 'water',
    required this.timestamp,
  });

  double get amountOz => amountMl / 29.5735;

  Map<String, dynamic> toJson() => {
    'id': id,
    'amountMl': amountMl,
    'type': type,
    'timestamp': timestamp.toIso8601String(),
  };

  factory HydrationEntry.fromJson(Map<String, dynamic> json) {
    return HydrationEntry(
      id: json['id'] as String? ?? '',
      amountMl: (json['amountMl'] as num?)?.toDouble() ?? 0,
      type: json['type'] as String? ?? 'water',
      timestamp: DateTime.tryParse(json['timestamp'] as String? ?? '') ?? DateTime.now(),
    );
  }
}

// ============================================
// NOTIFIER
// ============================================
class HydrationNotifier extends StateNotifier<HydrationState> {
  final String _userId;
  String get _storageKey => 'hydration_data_v1_$_userId';

  HydrationNotifier(this._userId) : super(const HydrationState()) {
    _loadFromStorage();
  }

  String get _todayKey {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  /// Add water or other liquid
  void addLiquid(double amountMl, {String type = 'water'}) {
    final entry = HydrationEntry(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      amountMl: amountMl,
      type: type,
      timestamp: DateTime.now(),
    );
    state = state.copyWith(
      currentMl: state.currentMl + amountMl,
      entries: [...state.entries, entry],
      dateKey: _todayKey,
    );
    _saveToStorage();
  }

  /// Quick-add presets (in ml)
  void addGlass()   => addLiquid(250);  // ~8.5 oz
  void addBottle()  => addLiquid(500);  // ~17 oz
  void addSip()     => addLiquid(100);  // ~3.4 oz

  /// Remove last entry (undo)
  void undoLast() {
    if (state.entries.isEmpty) return;
    final removed = state.entries.last;
    state = state.copyWith(
      currentMl: (state.currentMl - removed.amountMl).clamp(0, double.infinity),
      entries: state.entries.sublist(0, state.entries.length - 1),
    );
    _saveToStorage();
  }

  /// Reset today's hydration
  void resetToday() {
    state = HydrationState(
      targetMl: state.targetMl,
      dateKey: _todayKey,
    );
    _saveToStorage();
  }

  /// Update daily target
  void setTarget(double ml) {
    state = state.copyWith(targetMl: ml);
    _saveToStorage();
  }

  // ── Persistence ────────────────────────────────────────────────
  Future<void> _loadFromStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw == null) {
        state = HydrationState(dateKey: _todayKey);
        return;
      }

      final loaded = HydrationState.fromJson(jsonDecode(raw));

      // If it's a new day, reset consumption but keep the target
      if (loaded.dateKey != _todayKey) {
        state = HydrationState(
          targetMl: loaded.targetMl,
          dateKey: _todayKey,
        );
        _saveToStorage();
      } else {
        state = loaded;
      }
    } catch (_) {
      state = HydrationState(dateKey: _todayKey);
    }
  }

  Future<void> _saveToStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_storageKey, jsonEncode(state.toJson()));
    } catch (_) {
      // Silent fail
    }
  }
}

// ============================================
// PROVIDERS
// ============================================
final hydrationProvider =
    StateNotifierProvider<HydrationNotifier, HydrationState>((ref) {
  final user = ref.watch(authProvider).user;
  return HydrationNotifier(user?.id ?? 'guest');
});

/// Convenience: progress 0.0–1.0+
final hydrationProgressProvider = Provider<double>((ref) {
  return ref.watch(hydrationProvider).progress;
});

/// Weekly history (last 7 days of saved data — simplified version)
final hydrationWeeklyProvider = Provider<List<double>>((ref) {
  // For now returns today's value at position 6 (index=today)
  // A full implementation would read 7 keys from SharedPreferences
  final current = ref.watch(hydrationProvider).currentMl;
  return [0, 0, 0, 0, 0, 0, current];
});
