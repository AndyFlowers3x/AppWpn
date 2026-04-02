import 'package:flutter/material.dart';

class AppConstants {
  // Routes
  static const String routeLogin = '/login';
  static const String routeQuestionnaire = '/questionnaire';
  static const String routeDashboard = '/dashboard';
  static const String routeMeals = '/meals';
  static const String routeAddMeal = '/add-meal';
  static const String routeFoodSearch = '/food-search';
  static const String routeMealPlan = '/meal-plan';
  static const String routeProgress = '/progress';
  static const String routeShopping = '/shopping';
  static const String routeAssistant = '/assistant';
  static const String routeSettings = '/settings';

  // Nutrition Constants
  static const int caloriesPerGramProtein = 4;
  static const int caloriesPerGramCarbs = 4;
  static const int caloriesPerGramFat = 9;

  // Default Goals
  static const int defaultDailyCalories = 2000;
  static const double defaultProteinGoal = 150.0;
  static const double defaultCarbsGoal = 200.0;
  static const double defaultFatGoal = 65.0;
}
