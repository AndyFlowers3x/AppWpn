class FoodItem {
  final String es;
  final String en;
  final String fr;
  final String it;

  FoodItem({
    required this.es,
    required this.en,
    required this.fr,
    required this.it,
  });

  String getName(String lang) {
    switch (lang) {
      case 'es': return es;
      case 'en': return en;
      case 'fr': return fr;
      case 'it': return it;
      default: return es;
    }
  }
}

final vegetables = [
  FoodItem(es: 'Zanahoria', en: 'Carrot', fr: 'Carotte', it: 'Carota'),
  FoodItem(es: 'Brócoli', en: 'Broccoli', fr: 'Brocoli', it: 'Broccoli'),
  FoodItem(es: 'Espinaca', en: 'Spinach', fr: 'Épinard', it: 'Spinaci'),
  FoodItem(es: 'Lechuga', en: 'Lettuce', fr: 'Laitue', it: 'Lattuga'),
  FoodItem(es: 'Pepino', en: 'Cucumber', fr: 'Concombre', it: 'Cetriolo'),
  FoodItem(es: 'Tomate', en: 'Tomato', fr: 'Tomate', it: 'Pomodoro'),
  FoodItem(es: 'Cebolla', en: 'Onion', fr: 'Oignon', it: 'Cipolla'),
  FoodItem(es: 'Papa', en: 'Potato', fr: 'Pomme de terre', it: 'Patata'),
  FoodItem(es: 'Calabacín', en: 'Zucchini', fr: 'Courgette', it: 'Zucchina'),
  FoodItem(es: 'Berenjena', en: 'Eggplant', fr: 'Aubergine', it: 'Melanzana'),
];

final fruits = [
  FoodItem(es: 'Manzana', en: 'Apple', fr: 'Pomme', it: 'Mela'),
  FoodItem(es: 'Plátano', en: 'Banana', fr: 'Banane', it: 'Banana'),
  FoodItem(es: 'Naranja', en: 'Orange', fr: 'Orange', it: 'Arancia'),
  FoodItem(es: 'Fresa', en: 'Strawberry', fr: 'Fraise', it: 'Fragola'),
  FoodItem(es: 'Uva', en: 'Grape', fr: 'Raisin', it: 'Uva'),
  FoodItem(es: 'Piña', en: 'Pineapple', fr: 'Ananas', it: 'Ananas'),
  FoodItem(es: 'Mango', en: 'Mango', fr: 'Mangue', it: 'Mango'),
  FoodItem(es: 'Sandía', en: 'Watermelon', fr: 'Pastèque', it: 'Anguria'),
  FoodItem(es: 'Melón', en: 'Melon', fr: 'Melon', it: 'Melone'),
  FoodItem(es: 'Kiwi', en: 'Kiwi', fr: 'Kiwi', it: 'Kiwi'),
];

final proteins = [
  FoodItem(es: 'Pechuga de pollo', en: 'Chicken breast', fr: 'Poulet', it: 'Pollo'),
  FoodItem(es: 'Carne de res', en: 'Beef', fr: 'Boeuf', it: 'Manzo'),
  FoodItem(es: 'Pescado', en: 'Fish', fr: 'Poisson', it: 'Pesce'),
  FoodItem(es: 'Huevo', en: 'Egg', fr: 'Oeuf', it: 'Uovo'),
  FoodItem(es: 'Tofu', en: 'Tofu', fr: 'Tofu', it: 'Tofu'),
];

final grains = [
  FoodItem(es: 'Arroz blanco', en: 'White rice', fr: 'Riz blanc', it: 'Riso bianco'),
  FoodItem(es: 'Avena', en: 'Oats', fr: 'Avoine', it: 'Avena'),
  FoodItem(es: 'Pan', en: 'Bread', fr: 'Pain', it: 'Pane'),
  FoodItem(es: 'Pasta', en: 'Pasta', fr: 'Pâtes', it: 'Pasta'),
];

final dairy = [
  FoodItem(es: 'Leche entera', en: 'Whole milk', fr: 'Lait entier', it: 'Latte'),
  FoodItem(es: 'Yogurt griego', en: 'Greek yogurt', fr: 'Yaourt grec', it: 'Yogurt'),
  FoodItem(es: 'Queso', en: 'Cheese', fr: 'Fromage', it: 'Formaggio'),
];

final snacks = [
  FoodItem(es: 'Galletas', en: 'Cookies', fr: 'Biscuits', it: 'Biscotti'),
  FoodItem(es: 'Papas fritas', en: 'Chips', fr: 'Chips', it: 'Patatine'),
];

final drinks = [
  FoodItem(es: 'Agua', en: 'Water', fr: 'Eau', it: 'Acqua'),
  FoodItem(es: 'Jugo', en: 'Juice', fr: 'Jus', it: 'Succo'),
  FoodItem(es: 'Refresco', en: 'Soda', fr: 'Soda', it: 'Bibita'),
  FoodItem(es: 'Café', en: 'Coffee', fr: 'Café', it: 'Caffè'),
];

