import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:nutri_app/core/constants/app_constants.dart';
import 'package:nutri_app/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:nutri_app/features/questionnaire/presentation/screens/questionnaire_screen.dart';
import 'package:nutri_app/features/settings/domain/models/settings_model.dart';
import 'package:nutri_app/features/shell/main_shell.dart';
import 'package:nutri_app/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:nutri_app/features/meals/presentation/screens/meals_screen.dart';
import 'package:nutri_app/features/meal_plan/presentation/screens/meal_plan_screen.dart';
import 'package:nutri_app/features/settings/presentation/screens/settings_screen.dart';
import 'package:nutri_app/features/food_search/presentation/screens/food_search_screen.dart';
import 'package:nutri_app/features/meal_plan/presentation/screens/shopping_cart_screen.dart';
import 'package:nutri_app/features/assistant/presentation/screens/ai_chat_screen.dart';
import 'package:nutri_app/features/premium/presentation/screens/premium_screen.dart';
import 'package:nutri_app/features/auth/presentation/providers/auth_provider.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);

  return GoRouter(
    initialLocation: AppConstants.routeLogin,
    redirect: (context, state) {
      final isAuth = authState.isAuthenticated;
      final isGoingToLogin = state.matchedLocation == AppConstants.routeLogin;
      final hasCompletedQuestionnaire = authState.hasCompletedQuestionnaire;
      
      if (!isAuth && !isGoingToLogin) {
        return AppConstants.routeLogin;
      }
      
      if (isAuth && isGoingToLogin) {
        if (!hasCompletedQuestionnaire) {
          return AppConstants.routeQuestionnaire;
        }
        return AppConstants.routeDashboard;
      }
      
      if (isAuth && !hasCompletedQuestionnaire && state.matchedLocation != AppConstants.routeQuestionnaire) {
         return AppConstants.routeQuestionnaire;
      }

      if (isAuth && hasCompletedQuestionnaire && state.matchedLocation == AppConstants.routeQuestionnaire) {
        return AppConstants.routeDashboard;
      }

      return null;
    },
    routes: [
      // Onboarding replaces the old login
      GoRoute(
        path: AppConstants.routeLogin,
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: AppConstants.routeQuestionnaire,
        builder: (context, state) => const QuestionnaireScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
  return MainShell(
  navigationShell: navigationShell,
);
},
        branches: [
          // Tab 0: Dashboard (Inicio)
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppConstants.routeDashboard,
                builder: (context, state) => const DashboardScreen(),
              ),
            ],
          ),
          // Tab 1: Comidas
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppConstants.routeMeals,
                builder: (context, state) => const MealsScreen(),
              ),
            ],
          ),
          // Tab 2: Plan
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppConstants.routeMealPlan,
                builder: (context, state) => const MealPlanScreen(),
              ),
            ],
          ),
          // Tab 3: Asistente IA (Chatbot)
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppConstants.routeAssistant,
                builder: (context, state) => const AIChatScreen(),
              ),
            ],
          ),
          // Tab 4: Ajustes
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppConstants.routeSettings,
                builder: (context, state) => const SettingsScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: AppConstants.routeFoodSearch,
        builder: (context, state) => const FoodSearchScreen(),
      ),
      GoRoute(
        path: AppConstants.routeShopping,
        builder: (context, state) => const ShoppingCartScreen(),
      ),
      GoRoute(
        path: '/premium',
        builder: (context, state) => const PremiumScreen(),
      ),
    ],
  );
});
