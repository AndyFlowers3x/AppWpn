import 'package:flutter/material.dart';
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
import 'dart:io';
import 'package:flutter/foundation.dart';

// --- Helper Functions for Calculations ---
class NutritionCalculator {
  static double getBMR(UserProfile profile) {
    return (10 * profile.weight) + (6.25 * profile.height) - (5 * profile.age) + 5;
  }

  static double getTDEE(UserProfile profile) {
    final bmr = getBMR(profile);
    final act = profile.activityLevel.toLowerCase();
    
    double multiplier = 1.2; // Sedentario / Bajo
    if (act.contains('medio') || act.contains('moderado')) multiplier = 1.55;
    if (act.contains('alto') || act.contains('activo')) multiplier = 1.725;
    return bmr * multiplier;
  }

  static int getDailyCalories(UserProfile profile) {
    double tdee = getTDEE(profile);
    final goal = profile.goal.toLowerCase();
    if (goal.contains('perder') || goal.contains('pérdida')) return (tdee - 500).round();
    if (goal.contains('ganar') || goal.contains('aumento')) return (tdee + 500).round();
    return tdee.round();
  }

  static double getProteinGrams(UserProfile profile) {
    return profile.weight * 2.2;
  }

  static double getFatGrams(UserProfile profile) {
    final cals = getDailyCalories(profile);
    return (cals * 0.25) / 9.0;
  }

  static double getCarbsGrams(UserProfile profile) {
    final cals = getDailyCalories(profile);
    final p = getProteinGrams(profile) * 4;
    final f = getFatGrams(profile) * 9;
    return (cals - p - f) / 4.0;
  }

  static double getIMC(UserProfile profile) {
    if (profile.height == 0) return 0;
    final hMeters = profile.height / 100;
    return profile.weight / (hMeters * hMeters);
  }

  static String getIMCClassification(double imc) {
    if (imc < 18.5) return 'Bajo peso';
    if (imc < 25) return 'Normal';
    if (imc < 30) return 'Sobrepeso';
    return 'Obesidad';
  }
}


class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({Key? key}) : super(key: key);



  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(settingsProvider).language;
    final authState = ref.watch(authProvider);
    final user = authState.user;
    

    // *** REACTIVE: Watch the computed totals from meals ***
    final computed = ref.watch(computedProvider);
    final targets = ref.watch(dailyTargetsProvider);
    final streak = ref.watch(streakProvider);

    if (user == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final targetCalories = targets.targetCalories;
    final targetProtein = targets.targetProtein;
    final targetCarbs = targets.targetCarbs;
    final targetFat = targets.targetFat;
    

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: FadeInWidget(
                child: _buildHeader(context, user,lang),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              sliver: SliverGrid.count(
                crossAxisCount: 2,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: 0.95,
                children: [
                  FadeInWidget(
                    delay: const Duration(milliseconds: 100),
                    child: _buildCalorieCard(context, computed.currentCalories, targetCalories, lang),
                  ),
                  FadeInWidget(
                    delay: const Duration(milliseconds: 200),
                    child: _buildProteinCard(context, computed.currentProtein, targetProtein, lang),
                  ),
                  FadeInWidget(
                    delay: const Duration(milliseconds: 300),
                    child: _buildStreakCard(context, streak, lang),
                  ),
                  FadeInWidget(
                    delay: const Duration(milliseconds: 400),
                    child: _buildMealsCard(context, computed.mealCount,lang),
                  ),
                ],
              ),
            ),
            SliverToBoxAdapter(
              child: FadeInWidget(
                delay: const Duration(milliseconds: 500),
                child: Column(
                  children: [
                    _buildQuickActions(context,lang),
                    _buildNutritionalProfile(context, user,lang),
                    _buildMacrosBreakdown(context, computed, targetProtein, targetCarbs, targetFat, lang),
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

  // --- HEADER ---
  Widget _buildHeader(BuildContext context, UserProfile user, AppLanguage lang) {
    final now = DateTime.now();
    final months = AppStrings.dash.months(lang);
    final dateStr = '${now.day} de ${months[now.month - 1]}, ${now.year}';
    final theme = Theme.of(context);
final firstName = user.name.split(' ').first;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
      child: Row(
        children: [
          CircleAvatar(
  radius: 28,
  backgroundColor: theme.colorScheme.primary.withOpacity(0.1),
  backgroundImage: user.photoPath != null
      ? (kIsWeb
          ? NetworkImage(user.photoPath!)
          : FileImage(File(user.photoPath!)) as ImageProvider)
      : null,
  child: user.photoPath == null
      ? Text(
          user.name.isNotEmpty ? user.name[0].toUpperCase() : 'U',
          style: TextStyle(
            color: theme.colorScheme.primary,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        )
      : null,
),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              
              children: [
                Text(
                  '¡'+AppStrings.dash.greeting(lang, firstName),
  style: theme.textTheme.titleLarge,
                ),
                Text(
                  dateStr,
                  style: theme.textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          _buildRoundedIconButton(context, Icons.notifications_none_rounded, () {}),
        ],
      ),
    );
  }

  Widget _buildRoundedIconButton(BuildContext context, IconData icon, VoidCallback onTap) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.withOpacity(0.1)),
      ),
      child: IconButton(
        onPressed: onTap,
        icon: Icon(icon, color: theme.colorScheme.onSurface, size: 24),
      ),
    );
  }

  // --- CARDS (GRID) --- FULLY REACTIVE ---
  Widget _buildCalorieCard(BuildContext context, int consumed, int target, AppLanguage lang) {
    final theme = Theme.of(context);
    final progress = target > 0 ? (consumed / target).clamp(0.0, 1.0) : 0.0;

    return _buildBaseCard(
      context,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                height: 70,
                width: 70,
                child: CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 8,
                  backgroundColor: theme.colorScheme.surface,
                  valueColor: AlwaysStoppedAnimation(theme.colorScheme.primary),
                  strokeCap: StrokeCap.round,
                ),
              ),
              const Icon(Icons.local_fire_department_rounded, color: Colors.orange, size: 32),
            ],
          ),
          const SizedBox(height: 12),
          Text(AppStrings.dash.calories(lang), style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurface,
          )),
          Text('$consumed / $target', style: theme.textTheme.titleMedium?.copyWith(
            color: theme.colorScheme.onSurface,
          )),
        ],
      ),
    );
  }

  Widget _buildProteinCard(BuildContext context, double consumed, double target, AppLanguage lang) {
    final theme = Theme.of(context);
    final progress = target > 0 ? (consumed / target).clamp(0.0, 1.0) : 0.0;

    return _buildBaseCard(
      context,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                height: 70,
                width: 70,
                child: CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 8,
                  backgroundColor: theme.colorScheme.surface,
                  valueColor: const AlwaysStoppedAnimation(Colors.blueAccent),
                  strokeCap: StrokeCap.round,
                ),
              ),
              const Icon(Icons.fitness_center_rounded, color: Colors.blueAccent, size: 32),
            ],
          ),
          const SizedBox(height: 12),
          Text(AppStrings.dash.protein(lang), style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurface,
          )),
          Text('${consumed.round()}g / ${target.round()}g', style: theme.textTheme.titleMedium?.copyWith(
            color: theme.colorScheme.onSurface,
          )),
          const SizedBox(height: 2),
          Text(
            '${(progress * 100).round()}%',
            style: TextStyle(
              color: theme.colorScheme.primary,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStreakCard(BuildContext context, int streak,AppLanguage lang) {
    final theme = Theme.of(context);
    return _buildBaseCard(
      context,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.orange.withOpacity(0.1), shape: BoxShape.circle),
            child: const Icon(Icons.whatshot_rounded, color: Colors.orange, size: 32),
          ),
          const SizedBox(height: 12),
          Text(AppStrings.dash.streak(lang), style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurface,
          )),
          Text('$streak ${streak == 1 ? AppStrings.dash.day(lang) : AppStrings.dash.days(lang)}', style: theme.textTheme.titleMedium?.copyWith(
            color: theme.colorScheme.onSurface,
          )),
        ],
      ),
    );
  }

  Widget _buildMealsCard(BuildContext context, int mealCount, AppLanguage lang) {
    final theme = Theme.of(context);
    String nextMeal;
    if (mealCount == 0) {
      nextMeal = AppStrings.dash.nextBreakfast(lang);
    } else if (mealCount < 3) {
      nextMeal = AppStrings.dash.nextLunch(lang);
    } else if (mealCount < 5) {
      nextMeal = AppStrings.dash.nextDinner(lang);
    } else {
      nextMeal = AppStrings.dash.completed(lang);
    }

    return _buildBaseCard(
      context,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: theme.colorScheme.primary.withOpacity(0.1), shape: BoxShape.circle),
            child: Icon(Icons.restaurant_menu_rounded, color: theme.colorScheme.primary, size: 32),
          ),
          const SizedBox(height: 12),
          Text(AppStrings.dash.meals(lang), style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurface,
          )),
          Text('$mealCount', style: theme.textTheme.titleMedium?.copyWith(
            color: theme.colorScheme.onSurface,
          )),
          const SizedBox(height: 4),
          Text(nextMeal, style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurface.withOpacity(0.6),
          ), textAlign: TextAlign.center),
        ],
      ),
    );
  }

  Widget _buildBaseCard(BuildContext context, {required Widget child}) {
    return Card(
      margin: EdgeInsets.zero,
      child: child,
    );
  }

  // --- ACCIONES RÁPIDAS ---
  Widget _buildQuickActions(BuildContext context, AppLanguage lang) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppStrings.dash.quickActions(lang), style: theme.textTheme.titleMedium?.copyWith(
            color: theme.colorScheme.onSurface,
          )),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: [
                _buildActionItem(context, Icons.add_rounded, AppStrings.dash.register(lang), theme.colorScheme.primary, AppConstants.routeMeals),
                _buildActionItem(context, Icons.calendar_month_rounded,AppStrings.dash.plan(lang) , Colors.blue, AppConstants.routeMealPlan),
                _buildActionItem(context, Icons.search_rounded, AppStrings.dash.search(lang), Colors.teal, AppConstants.routeFoodSearch),
                _buildActionItem(context, Icons.smart_toy_rounded, AppStrings.dash.assistant(lang), Colors.pink, AppConstants.routeAssistant),
                _buildActionItem(context, Icons.settings_rounded, AppStrings.settings.title(lang) , Colors.grey, AppConstants.routeSettings),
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
      padding: const EdgeInsets.only(right: 12.0),
      child: Column(
        children: [
          Material(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              onTap: () => context.go(route),
              borderRadius: BorderRadius.circular(16),
              child: Container(
                height: 60,
                width: 60,
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(16)),
                child: Icon(icon, color: color, size: 28),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(label, style: theme.textTheme.bodySmall?.copyWith(
            fontWeight: FontWeight.w600,
            color: theme.colorScheme.onSurface,
          )),
        ],
      ),
    );
  }

  // --- PERFIL NUTRICIONAL ---
  Widget _buildNutritionalProfile(BuildContext context, UserProfile user, AppLanguage lang) {
    final imc = NutritionCalculator.getIMC(user);
    final classification = NutritionCalculator.getIMCClassification(imc);
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppStrings.dash.nutritionalProfile(lang), style: theme.textTheme.titleMedium?.copyWith(
            color: theme.colorScheme.onSurface,
          )),
          const SizedBox(height: 12),
          _buildBaseCard(
            context,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildProfileStat(context, AppStrings.profile.weight(lang), '${user.weight.round()} kg'),
                      _buildProfileVerticalDivider(context,lang),
                      _buildProfileStat(context, 'IMC', imc.toStringAsFixed(1)),
                      _buildProfileVerticalDivider(context,lang),
                      _buildProfileStat(context, AppStrings.profile.height(lang), user.goal),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: _getIMCColor(imc).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      classification,
                      style: TextStyle(
                        color: _getIMCColor(imc),
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getIMCColor(double imc) {
    if (imc < 18.5) return Colors.blue;
    if (imc < 25) return Colors.green;
    if (imc < 30) return Colors.orange;
    return Colors.red;
  }

  Widget _buildProfileStat(BuildContext context, String label, String value) {
    final theme = Theme.of(context);
    return Expanded(
      child: Column(
        children: [
          Text(label, style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurface.withOpacity(0.6),
          )),
          const SizedBox(height: 4),
          Text(value, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.onSurface,
              )),
        ],
      ),
    );
  }

  Widget _buildProfileVerticalDivider(BuildContext context,AppLanguage lang) {
    return Container(height: 32, width: 1, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.1));
  }

  // --- MACROS --- REACTIVE ---
  Widget _buildMacrosBreakdown(BuildContext context, ComputedTotals computed, double p, double c, double f,AppLanguage lang) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppStrings.dash.macros(lang), style: theme.textTheme.titleMedium?.copyWith(
            color: theme.colorScheme.onSurface,
          )),
          const SizedBox(height: 12),
          _buildBaseCard(
            context,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _buildMacroBar(context, AppStrings.dash.protein(lang), computed.currentProtein, p, Colors.blueAccent),
                  const SizedBox(height: 12),
                  _buildMacroBar(context, AppStrings.dash.carb(lang), computed.currentCarbs, c, Colors.green),
                  const SizedBox(height: 12),
                  _buildMacroBar(context, AppStrings.dash.fat(lang), computed.currentFat, f, Colors.orange),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildMacroBar(BuildContext context, String label, double current, double targetGrams, Color color) {
    final theme = Theme.of(context);
    final progress = targetGrams > 0 ? (current / targetGrams).clamp(0.0, 1.0) : 0.0;

    return Row(
      children: [
        SizedBox(width: 100, child: Text(label, style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurface,
        ))),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: theme.colorScheme.surface,
              valueColor: AlwaysStoppedAnimation(color),
              minHeight: 8,
            ),
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(width: 80, child: Text(
          '${current.round()}/${targetGrams.round()}g',
          textAlign: TextAlign.right,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.onSurface,
          ),
        )),
      ],
    );
  }
}
