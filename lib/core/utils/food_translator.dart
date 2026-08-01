import 'package:nutri_app/features/settings/domain/models/settings_model.dart';

class FoodTranslator {
  static final Map<String, Map<AppLanguage, String>> _translations = {

    'Pechuga de pollo': {
  AppLanguage.en: 'Chicken breast',
  AppLanguage.fr: 'Blanc de poulet',
  AppLanguage.it: 'Petto di pollo',
},
'Carne de res magra': {
  AppLanguage.en: 'Lean beef',
  AppLanguage.fr: 'Bœuf maigre',
  AppLanguage.it: 'Manzo magro',
},
'Atún en lata': {
  AppLanguage.en: 'Canned tuna',
  AppLanguage.fr: 'Thon en conserve',
  AppLanguage.it: 'Tonno in scatola',
},
'Huevo (1 ud)': {
  AppLanguage.en: 'Egg',
  AppLanguage.fr: 'Œuf',
  AppLanguage.it: 'Uovo',
},
'Clara de huevo': {
  AppLanguage.en: 'Egg white',
  AppLanguage.fr: 'Blanc d’œuf',
  AppLanguage.it: 'Albume',
},
'Salmón': {
  AppLanguage.en: 'Salmon',
  AppLanguage.fr: 'Saumon',
  AppLanguage.it: 'Salmone',
},
'Tofu': {
  AppLanguage.en: 'Tofu',
  AppLanguage.fr: 'Tofu',
  AppLanguage.it: 'Tofu',
},
'Pavo magro': {
  AppLanguage.en: 'Lean turkey',
  AppLanguage.fr: 'Dinde maigre',
  AppLanguage.it: 'Tacchino magro',
},
'Lentejas (100g)': {
  AppLanguage.en: 'Lentils',
  AppLanguage.fr: 'Lentilles',
  AppLanguage.it: 'Lenticchie',
},
'Garbanzos': {
  AppLanguage.en: 'Chickpeas',
  AppLanguage.fr: 'Pois chiches',
  AppLanguage.it: 'Ceci',
},
'Camarones': {
  AppLanguage.en: 'Shrimp',
  AppLanguage.fr: 'Crevettes',
  AppLanguage.it: 'Gamberetti',
},
'Filete de tilapia': {
  AppLanguage.en: 'Tilapia fillet',
  AppLanguage.fr: 'Filet de tilapia',
  AppLanguage.it: 'Filetto di tilapia',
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
  AppLanguage.fr: 'Riz blanc',
  AppLanguage.it: 'Riso bianco',
},
'Arroz integral': {
  AppLanguage.en: 'Brown rice',
  AppLanguage.fr: 'Riz complet',
  AppLanguage.it: 'Riso integrale',
},
'Avena (100g)': {
  AppLanguage.en: 'Oats',
  AppLanguage.fr: 'Avoine',
  AppLanguage.it: 'Avena',
},
'Quinoa': {
  AppLanguage.en: 'Quinoa',
  AppLanguage.fr: 'Quinoa',
  AppLanguage.it: 'Quinoa',
},
'Pasta cocida': {
  AppLanguage.en: 'Cooked pasta',
  AppLanguage.fr: 'Pâtes cuites',
  AppLanguage.it: 'Pasta cotta',
},
'Pan integral': {
  AppLanguage.en: 'Whole bread',
  AppLanguage.fr: 'Pain complet',
  AppLanguage.it: 'Pane integrale',
},
'Pan blanco': {
  AppLanguage.en: 'White bread',
  AppLanguage.fr: 'Pain blanc',
  AppLanguage.it: 'Pane bianco',
},
'Tortilla de maíz': {
  AppLanguage.en: 'Corn tortilla',
  AppLanguage.fr: 'Tortilla de maïs',
  AppLanguage.it: 'Tortilla di mais',
},
'Amaranto': {
  AppLanguage.en: 'Amaranth',
  AppLanguage.fr: 'Amarante',
  AppLanguage.it: 'Amaranto',
},
'Cereal de maíz': {
  AppLanguage.en: 'Corn cereal',
  AppLanguage.fr: 'Céréales de maïs',
  AppLanguage.it: 'Cereali di mais',
},
'Leche entera': {
  AppLanguage.en: 'Whole milk',
  AppLanguage.fr: 'Lait entier',
  AppLanguage.it: 'Latte intero',
},
'Leche descremada': {
  AppLanguage.en: 'Skim milk',
  AppLanguage.fr: 'Lait écrémé',
  AppLanguage.it: 'Latte scremato',
},
'Yogurt griego': {
  AppLanguage.en: 'Greek yogurt',
  AppLanguage.fr: 'Yaourt grec',
  AppLanguage.it: 'Yogurt greco',
},
'Queso panela': {
  AppLanguage.en: 'Panela cheese',
  AppLanguage.fr: 'Fromage panela',
  AppLanguage.it: 'Formaggio panela',
},
'Queso oaxaca': {
  AppLanguage.en: 'Oaxaca cheese',
  AppLanguage.fr: 'Fromage oaxaca',
  AppLanguage.it: 'Formaggio oaxaca',
},
'Requesón': {
  AppLanguage.en: 'Cottage cheese',
  AppLanguage.fr: 'Ricotta',
  AppLanguage.it: 'Ricotta',
},
'Mantequilla': {
  AppLanguage.en: 'Butter',
  AppLanguage.fr: 'Beurre',
  AppLanguage.it: 'Burro',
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
  AppLanguage.fr: 'Eau',
  AppLanguage.it: 'Acqua',
},
'Café negro': {
  AppLanguage.en: 'Black coffee',
  AppLanguage.fr: 'Café noir',
  AppLanguage.it: 'Caffè nero',
},
'Té verde': {
  AppLanguage.en: 'Green tea',
  AppLanguage.fr: 'Thé vert',
  AppLanguage.it: 'Tè verde',
},
'Jugo de naranja': {
  AppLanguage.en: 'Orange juice',
  AppLanguage.fr: 'Jus d’orange',
  AppLanguage.it: 'Succo d’arancia',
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
  