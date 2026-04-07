import 'package:nutri_app/features/settings/domain/models/settings_model.dart';

class FoodTranslator {
  static final Map<String, Map<AppLanguage, String>> _translations = {

    'Pechuga de pollo': {
  AppLanguage.en: 'Chicken breast',
},
'Carne de res magra': {
  AppLanguage.en: 'Lean beef',
},
'Atún en lata': {
  AppLanguage.en: 'Canned tuna',
},
'Huevo (1 ud)': {
  AppLanguage.en: 'Egg',
},
'Clara de huevo': {
  AppLanguage.en: 'Egg white',
},
'Salmón': {
  AppLanguage.en: 'Salmon',
},
'Tofu': {
  AppLanguage.en: 'Tofu',
},
'Pavo magro': {
  AppLanguage.en: 'Lean turkey',
},
'Lentejas (100g)': {
  AppLanguage.en: 'Lentils',
},
'Garbanzos': {
  AppLanguage.en: 'Chickpeas',
},
'Camarones': {
  AppLanguage.en: 'Shrimp',
},
'Filete de tilapia': {
  AppLanguage.en: 'Tilapia fillet',
},

    // FRUTAS
    'Manzana': {
      AppLanguage.en: 'Apple',
      AppLanguage.fr: 'Pomme',
      AppLanguage.it: 'Mela',
    },
    'Plátano': {
      AppLanguage.en: 'Banana',
      AppLanguage.fr: 'Banane',
      AppLanguage.it: 'Banana',
    },
    'Naranja': {
      AppLanguage.en: 'Orange',
      AppLanguage.fr: 'Orange',
      AppLanguage.it: 'Arancia',
    },
    'Fresa': {
      AppLanguage.en: 'Strawberry',
      AppLanguage.fr: 'Fraise',
      AppLanguage.it: 'Fragola',
    },
    'Uva': {
      AppLanguage.en: 'Grape',
      AppLanguage.fr: 'Raisin',
      AppLanguage.it: 'Uva',
    },
    'Piña': {
      AppLanguage.en: 'Pineapple',
      AppLanguage.fr: 'Ananas',
      AppLanguage.it: 'Ananas',
    },
    'Mango': {
      AppLanguage.en: 'Mango',
      AppLanguage.fr: 'Mangue',
      AppLanguage.it: 'Mango',
    },
    'Sandía': {
      AppLanguage.en: 'Watermelon',
      AppLanguage.fr: 'Pastèque',
      AppLanguage.it: 'Anguria',
    },
    'Melón': {
      AppLanguage.en: 'Melon',
      AppLanguage.fr: 'Melon',
      AppLanguage.it: 'Melone',
    },
    'Kiwi': {
      AppLanguage.en: 'Kiwi',
      AppLanguage.fr: 'Kiwi',
      AppLanguage.it: 'Kiwi',
    },

    // VERDURAS
    'Zanahoria': {
      AppLanguage.en: 'Carrot',
      AppLanguage.fr: 'Carotte',
      AppLanguage.it: 'Carota',
    },
    'Brócoli': {
      AppLanguage.en: 'Broccoli',
      AppLanguage.fr: 'Brocoli',
      AppLanguage.it: 'Broccoli',
    },
    'Espinaca': {
      AppLanguage.en: 'Spinach',
      AppLanguage.fr: 'Épinard',
      AppLanguage.it: 'Spinaci',
    },
    'Lechuga': {
      AppLanguage.en: 'Lettuce',
      AppLanguage.fr: 'Laitue',
      AppLanguage.it: 'Lattuga',
    },
    'Pepino': {
      AppLanguage.en: 'Cucumber',
      AppLanguage.fr: 'Concombre',
      AppLanguage.it: 'Cetriolo',
    },
    'Tomate': {
      AppLanguage.en: 'Tomato',
      AppLanguage.fr: 'Tomate',
      AppLanguage.it: 'Pomodoro',
    },
    'Cebolla': {
      AppLanguage.en: 'Onion',
      AppLanguage.fr: 'Oignon',
      AppLanguage.it: 'Cipolla',
    },
    'Papa': {
      AppLanguage.en: 'Potato',
      AppLanguage.fr: 'Pomme de terre',
      AppLanguage.it: 'Patata',
    },
    'Calabacín': {
      AppLanguage.en: 'Zucchini',
      AppLanguage.fr: 'Courgette',
      AppLanguage.it: 'Zucchina',
    },
    'Berenjena': {
      AppLanguage.en: 'Eggplant',
      AppLanguage.fr: 'Aubergine',
      AppLanguage.it: 'Melanzana',
    },
    'Arroz blanco': {
  AppLanguage.en: 'White rice',
},
'Arroz integral': {
  AppLanguage.en: 'Brown rice',
},
'Avena (100g)': {
  AppLanguage.en: 'Oats',
},
'Quinoa': {
  AppLanguage.en: 'Quinoa',
},
'Pasta cocida': {
  AppLanguage.en: 'Cooked pasta',
},
'Pan integral': {
  AppLanguage.en: 'Whole bread',
},
'Pan blanco': {
  AppLanguage.en: 'White bread',
},
'Tortilla de maíz': {
  AppLanguage.en: 'Corn tortilla',
},
'Amaranto': {
  AppLanguage.en: 'Amaranth',
},
'Cereal de maíz': {
  AppLanguage.en: 'Corn cereal',
},
'Leche entera': {
  AppLanguage.en: 'Whole milk',
},
'Leche descremada': {
  AppLanguage.en: 'Skim milk',
},
'Yogurt griego': {
  AppLanguage.en: 'Greek yogurt',
},
'Queso panela': {
  AppLanguage.en: 'Panela cheese',
},
'Queso oaxaca': {
  AppLanguage.en: 'Oaxaca cheese',
},
'Requesón': {
  AppLanguage.en: 'Cottage cheese',
},
'Mantequilla': {
  AppLanguage.en: 'Butter',
},
'Almendras': {
  AppLanguage.en: 'Almonds',
},
'Nueces': {
  AppLanguage.en: 'Walnuts',
},
'Barra de proteína': {
  AppLanguage.en: 'Protein bar',
},
'Chocolate oscuro 85%': {
  AppLanguage.en: 'Dark chocolate',
},
'Cacahuates': {
  AppLanguage.en: 'Peanuts',
},
'Palomitas naturales': {
  AppLanguage.en: 'Popcorn',
},
'Gelatina sin azúcar': {
  AppLanguage.en: 'Sugar-free jelly',
},
'Galletas María': {
  AppLanguage.en: 'Cookies',
},
'Agua natural': {
  AppLanguage.en: 'Water',
},
'Café negro': {
  AppLanguage.en: 'Black coffee',
},
'Té verde': {
  AppLanguage.en: 'Green tea',
},
'Jugo de naranja': {
  AppLanguage.en: 'Orange juice',
},
'Batido de proteína': {
  AppLanguage.en: 'Protein shake',
},
'Refresco sin azúcar': {
  AppLanguage.en: 'Diet soda',
},
'Agua de coco': {
  AppLanguage.en: 'Coconut water',
},
'Bebida deportiva': {
  AppLanguage.en: 'Sports drink',
},


  };

  static String translate(String name, AppLanguage lang) {
    return _translations[name]?[lang] ?? name;
  }
}
  