import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nutri_app/core/constants/app_constants.dart';
import 'package:nutri_app/core/constants/app_strings.dart';
import 'package:nutri_app/features/auth/presentation/providers/auth_provider.dart';
import 'package:nutri_app/features/settings/domain/models/settings_model.dart';
import 'package:nutri_app/features/settings/presentation/providers/settings_provider.dart';
import 'package:nutri_app/shared/models/user_profile.dart';
import 'package:nutri_app/shared/widgets/animations/fade_in_widget.dart';
import 'package:nutri_app/features/meals/presentation/providers/meals_provider.dart';
import 'package:nutri_app/features/hydration/presentation/providers/hydration_provider.dart';
import 'dart:io';
import 'package:nutri_app/core/utils/nutrition_logic.dart';
import 'package:nutri_app/features/progress/presentation/providers/weekly_summary_provider.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkDailyReset();
    });
  }

  Future<void> _checkDailyReset() async {
    final failedTargets = await ref.read(dailyResetProvider).checkAndResetDaily();
    if (failedTargets && mounted) {
      final lang = ref.read(settingsProvider).language;
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(AppStrings.goals.title(lang)),
          content: Text("Daily targets were not met yesterday. All progress has been reset to start fresh! Keep trying!"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text("OK"),
            )
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final lang = settings.language;
    final authState = ref.watch(authProvider);
    final user = authState.user;

    final computed = ref.watch(computedProvider);
    final targets = ref.watch(dailyTargetsProvider);
    final streak = ref.watch(validStreakProvider);

    if (user == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: FadeInWidget(
                child: _buildHeader(context, user, lang),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              sliver: SliverGrid.count(
                crossAxisCount: 2,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: 0.85,
                children: [
                  FadeInWidget(
                    delay: const Duration(milliseconds: 100),
                    child: _buildDailyProgressCard(context, computed, targets, lang),
                  ),
                  FadeInWidget(
                    delay: const Duration(milliseconds: 200),
                    child: _buildProteinCard(context, computed.currentProtein, targets.targetProtein, lang),
                  ),
                  FadeInWidget(
                    delay: const Duration(milliseconds: 300),
                    child: _buildHydrationCard(context, ref, lang),
                  ),
                  FadeInWidget(
                    delay: const Duration(milliseconds: 400),
                    child: _buildStreakCard(context, streak, lang),
                  ),
                ],
              ),
            ),
            SliverToBoxAdapter(
              child: FadeInWidget(
                delay: const Duration(milliseconds: 500),
                child: Column(
                  children: [
                    _buildQuickActions(context, lang),
                    _buildNutritionalProfile(context, user, lang),
                    _buildMacrosBreakdown(context, computed, targets, lang),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, UserProfile user, AppLanguage lang) {
    final theme = Theme.of(context);
    final firstName = user.name.split(' ').first;
    
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
      child: Row(
        children: [
          CircleAvatar(
            radius: 26,
            backgroundColor: theme.colorScheme.primary.withOpacity(0.1),
            backgroundImage: user.photoPath != null 
              ? (user.photoPath!.startsWith('http') || kIsWeb 
                ? NetworkImage(user.photoPath!) 
                : FileImage(File(user.photoPath!)) as ImageProvider)
              : null,
            child: user.photoPath == null ? Text(user.name.isNotEmpty ? user.name[0] : 'U') : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(AppStrings.dash.greeting(lang, firstName), style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                Text(AppStrings.dash.summary(lang), style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurface.withOpacity(0.6))),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBaseCard(BuildContext context, {required Widget child}) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black.withOpacity(0.3) : Colors.black.withOpacity(0.06),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildDailyProgressCard(BuildContext context, ComputedTotals computed, DailyTargets targets, AppLanguage lang) {
    final theme = Theme.of(context);
    final progress = computed.dailyProgress(targets);
    final percent = (progress * 100).round();
    
    // Color based on progress level
    Color progressColor;
    if (progress >= 0.85) {
      progressColor = Colors.green;
    } else if (progress >= 0.5) {
      progressColor = theme.colorScheme.primary;
    } else {
      progressColor = Colors.orange;
    }
    
    return _buildBaseCard(
      context,
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
        physics: const BouncingScrollPhysics(),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  height: 100, 
                  width: 100, 
                  child: CircularProgressIndicator(
                    value: progress, 
                    strokeWidth: 10, 
                    backgroundColor: progressColor.withOpacity(0.12), 
                    valueColor: AlwaysStoppedAnimation(progressColor), 
                    strokeCap: StrokeCap.round
                  )
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('$percent%', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900, fontSize: 20)),
                    Text(
                      AppStrings.dash.goalAchievement(lang), 
                      style: TextStyle(fontSize: 8, letterSpacing: 1, color: theme.colorScheme.onSurface.withOpacity(0.4), fontWeight: FontWeight.bold)
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(AppStrings.dash.dailyProgress(lang), 
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w800, color: theme.colorScheme.onSurface.withOpacity(0.7))),
            const SizedBox(height: 2),
            Text(AppStrings.dash.lifeResult(lang), 
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(fontSize: 10, fontWeight: FontWeight.w500, color: theme.colorScheme.onSurface.withOpacity(0.5))),
          ],
        ),
      ),
    );
  }

  Widget _buildProteinCard(BuildContext context, double current, double target, AppLanguage lang) {
    final theme = Theme.of(context);
    final progress = target > 0 ? (current / target).clamp(0.0, 1.0) : 0.0;
    
    return _buildBaseCard(
      context,
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 8),
        physics: const BouncingScrollPhysics(),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(height: 56, width: 56, child: CircularProgressIndicator(value: progress, strokeWidth: 8, backgroundColor: theme.colorScheme.surface, valueColor: const AlwaysStoppedAnimation(Colors.blueAccent), strokeCap: StrokeCap.round)),
                const Icon(Icons.fitness_center_rounded, color: Colors.blueAccent, size: 20),
              ],
            ),
            const SizedBox(height: 12),
            Text(AppStrings.dash.protein(lang), textAlign: TextAlign.center, style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold)),
            Text('${current.round()} / ${target.round()}g', textAlign: TextAlign.center, style: theme.textTheme.bodySmall?.copyWith(fontSize: 11)),
          ],
        ),
      ),
    );
  }

  Widget _buildHydrationCard(BuildContext context, WidgetRef ref, AppLanguage lang) {
    final hydration = ref.watch(hydrationProvider);
    final theme = Theme.of(context);
    final progress = hydration.progress.clamp(0.0, 1.0);
    final percent = (progress * 100).round();
    
    return _buildBaseCard(
      context,
      child: Stack(
        children: [
          Positioned.fill(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(12, 16, 12, 12),
              physics: const BouncingScrollPhysics(),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.local_drink_rounded, color: Colors.lightBlue, size: 24),
                  const SizedBox(height: 6),
                  Text(AppStrings.hydration.title(lang), textAlign: TextAlign.center, style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold, fontSize: 11)),
                  Text(AppStrings.dash.glasses(lang, hydration.glassCount), textAlign: TextAlign.center, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold)),
                  Text('${hydration.currentMl.round()} / ${hydration.targetMl.round()} ml', textAlign: TextAlign.center, style: theme.textTheme.bodySmall?.copyWith(fontSize: 9, color: theme.colorScheme.onSurface.withOpacity(0.5))),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(value: progress, backgroundColor: theme.colorScheme.surface, valueColor: const AlwaysStoppedAnimation(Colors.lightBlue), minHeight: 6),
                  ),
                  const SizedBox(height: 4),
                  Text('$percent%', textAlign: TextAlign.center, style: theme.textTheme.bodySmall?.copyWith(fontSize: 10, fontWeight: FontWeight.w600, color: Colors.lightBlue)),
                ],
              ),
            ),
          ),
          Positioned(
            right: 4, top: 4,
            child: IconButton(
              icon: const Icon(Icons.add_circle_outline_rounded, color: Colors.lightBlue, size: 20),
              onPressed: () => ref.read(hydrationProvider.notifier).addGlass(),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildStreakCard(BuildContext context, StreakData streak, AppLanguage lang) {
    final theme = Theme.of(context);
    final isActive = streak.count > 0;
    
    Color iconColor;
    if (streak.count == 0) {
      iconColor = Colors.grey.withOpacity(0.5);
    } else if (streak.missedDays >= 5) {
      iconColor = Colors.grey;
    } else if (streak.missedDays >= 2) {
      iconColor = Colors.amber; // Amarillo
    } else {
      iconColor = Colors.orange;
    }

    return _buildBaseCard(
      context,
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 24),
        physics: const BouncingScrollPhysics(),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            isActive && streak.missedDays < 2
              ? _PulseIcon(icon: Icons.whatshot_rounded, color: iconColor, size: 32)
              : Icon(Icons.whatshot_rounded, color: iconColor, size: 28),
            const SizedBox(height: 8),
            Text(AppStrings.dash.streak(lang), textAlign: TextAlign.center, style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold)),
            Text('${streak.count} ${AppStrings.dash.days(lang)}', textAlign: TextAlign.center, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context, AppLanguage lang) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppStrings.dash.quickActions(lang), style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildActionItem(context, Icons.add_rounded, AppStrings.dash.register(lang), theme.colorScheme.primary, AppConstants.routeMeals),
                _buildActionItem(context, Icons.calendar_today_rounded, AppStrings.dash.plan(lang), Colors.blue, AppConstants.routeMealPlan),
                _buildActionItem(context, Icons.search_rounded, AppStrings.dash.search(lang), Colors.teal, AppConstants.routeFoodSearch),
                _buildActionItem(context, Icons.smart_toy_rounded, AppStrings.dash.assistant(lang), Colors.pink, AppConstants.routeAssistant),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildActionItem(BuildContext context, IconData icon, String label, Color color, String route) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(right: 16.0),
      child: Column(
        children: [
          InkWell(
            onTap: () => context.go(route),
            borderRadius: BorderRadius.circular(16),
            child: Container(
              height: 56, width: 56,
              decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(16)),
              child: Icon(icon, color: color, size: 24),
            ),
          ),
          const SizedBox(height: 8),
          Text(label, style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildNutritionalProfile(BuildContext context, UserProfile user, AppLanguage lang) {
    final theme = Theme.of(context);
    final imc = NutritionLogic.getIMC(user);
    
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: _buildBaseCard(
        context,
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _statItem(context, '${user.weight.toStringAsFixed(1)} lb', AppStrings.profile.weight(lang)),
                    const SizedBox(width: 24),
                    _statItem(context, imc.toStringAsFixed(1), 'IMC'),
                    const SizedBox(width: 24),
                    _statItem(context, user.heightDisplay, AppStrings.profile.height(lang)),
                  ],
                ),
              ),
              const SizedBox(height: 16),
               Text(NutritionLogic.getIMCClassification(imc, lang), style: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statItem(BuildContext context, String value, String label) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(value, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
        Text(label, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withOpacity(0.5))),
      ],
    );
  }

  Widget _buildMacrosBreakdown(BuildContext context, ComputedTotals computed, DailyTargets targets, AppLanguage lang) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppStrings.dash.macros(lang), style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          _buildBaseCard(
            context,
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                children: [
                  _macroBar(context, AppStrings.dash.protein(lang), computed.currentProtein, targets.targetProtein, Colors.blueAccent),
                  const SizedBox(height: 16),
                  _macroBar(context, AppStrings.dash.carbs(lang), computed.currentCarbs, targets.targetCarbs, Colors.green),
                  const SizedBox(height: 16),
                  _macroBar(context, AppStrings.dash.fat(lang), computed.currentFat, targets.targetFat, Colors.orange),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _macroBar(BuildContext context, String label, double current, double target, Color color) {
    final progress = target > 0 ? (current / target).clamp(0.0, 1.0) : 0.0;
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
            Text('${current.round()} / ${target.round()}g', style: const TextStyle(fontSize: 12)),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(value: progress, backgroundColor: Theme.of(context).colorScheme.surface, valueColor: AlwaysStoppedAnimation(color), minHeight: 8),
        ),
      ],
    );
  }
}

class _PulseIcon extends StatefulWidget {
  final IconData icon;
  final Color color;
  final double size;

  const _PulseIcon({required this.icon, required this.color, required this.size});

  @override
  State<_PulseIcon> createState() => _PulseIconState();
}

class _PulseIconState extends State<_PulseIcon> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 800))..repeat(reverse: true);
    _animation = Tween<double>(begin: 1.0, end: 1.2).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _animation,
      child: Icon(widget.icon, color: widget.color, size: widget.size),
    );
  }
}
