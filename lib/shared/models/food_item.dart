import 'macronutrients.dart';
import 'package:nutri_app/features/settings/domain/models/settings_model.dart';

class FoodItem {
  final String id;
  final String name; // fallback
  final Map<AppLanguage, String>? translations; // 👈 NUEVO

  final int calories;
  final double protein;
  final double carbs;
  final double fat;

  final String category;
  final String imageUrl;
  final double servingSize;
  final Map<String, dynamic>? nutritionalInfo;

  FoodItem({
    required this.id,
    required this.name,
    this.translations, // 👈 NUEVO
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    this.category = 'Other',
    this.imageUrl = '',
    this.servingSize = 100.0,
    this.nutritionalInfo,
  });

  factory FoodItem.empty() {
    return FoodItem(
      id: '',
      name: '',
      calories: 0,
      protein: 0,
      carbs: 0,
      fat: 0,
    );
  }

  /// 🔥 MÉTODO CLAVE (usar en toda la app)
  String getName(AppLanguage lang) {
    return translations?[lang] ?? name;
  }

  /// Macros
  Macronutrients get macronutrients => Macronutrients(
        protein: protein,
        carbs: carbs,
        fat: fat,
        calories: calories,
      );

  FoodItem copyWith({
    String? id,
    String? name,
    Map<AppLanguage, String>? translations,
    int? calories,
    double? protein,
    double? carbs,
    double? fat,
    String? category,
    String? imageUrl,
    double? servingSize,
    Map<String, dynamic>? nutritionalInfo,
  }) {
    return FoodItem(
      id: id ?? this.id,
      name: name ?? this.name,
      translations: translations ?? this.translations,
      calories: calories ?? this.calories,
      protein: protein ?? this.protein,
      carbs: carbs ?? this.carbs,
      fat: fat ?? this.fat,
      category: category ?? this.category,
      imageUrl: imageUrl ?? this.imageUrl,
      servingSize: servingSize ?? this.servingSize,
      nutritionalInfo: nutritionalInfo ?? this.nutritionalInfo,
    );
  }

  @override
  String toString() =>
      'FoodItem(${name}, ${calories} cal, P: ${protein.toStringAsFixed(1)}g)';
}