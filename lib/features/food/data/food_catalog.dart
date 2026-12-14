import '../../../core/database/enums.dart';
import '../../../core/utils/id_generator.dart';
import '../domain/food_item.dart';
import '../domain/nutrients.dart';

/// Venezuelan food catalog, per typical serving.
///
/// It lives in code, not in the database: correcting a value only needs an
/// app update, no migration. Values are approximate (home recipes vary a
/// lot); the app says so on screen.
///
/// The key (first value) gives the stable id: never change it, because
/// diary entries point to it. Names and values can be edited.
///
/// (key, name, category, serving, grams, kcal, protein, carbs, fat)
// One food per line reads like a table; keep the formatter away.
// dart format off
const _foods = <(String, String, FoodCategory, String, double, double, double, double, double)>[
  // Arepas, cachapas y frituras
  ('arepa_plain', 'Arepa asada sola', FoodCategory.arepas, '1 arepa mediana', 100, 220, 5, 46, 1.5),
  ('arepa_fried', 'Arepa frita sola', FoodCategory.arepas, '1 arepa mediana', 100, 330, 5, 44, 15),
  ('arepa_cheese', 'Arepa con queso blanco', FoodCategory.arepas, '1 arepa', 160, 380, 16, 47, 14),
  ('arepa_reina_pepiada', 'Arepa reina pepiada', FoodCategory.arepas, '1 arepa', 250, 520, 22, 50, 26),
  ('arepa_shredded_beef', 'Arepa de carne mechada', FoodCategory.arepas, '1 arepa', 200, 430, 24, 48, 15),
  ('arepa_domino', 'Arepa dominó (caraotas y queso)', FoodCategory.arepas, '1 arepa', 220, 450, 18, 66, 13),
  ('arepa_perico', 'Arepa de perico', FoodCategory.arepas, '1 arepa', 200, 400, 15, 48, 16),
  ('cachapa_cheese', 'Cachapa con queso de mano', FoodCategory.arepas, '1 cachapa', 250, 600, 24, 70, 25),
  ('cachapa_plain', 'Cachapa sola', FoodCategory.arepas, '1 cachapa', 150, 330, 7, 60, 8),
  ('empanada_beef', 'Empanada de carne', FoodCategory.arepas, '1 empanada', 120, 320, 10, 32, 17),
  ('empanada_cheese', 'Empanada de queso', FoodCategory.arepas, '1 empanada', 110, 330, 10, 30, 19),
  ('empanada_chicken', 'Empanada de pollo', FoodCategory.arepas, '1 empanada', 120, 300, 12, 32, 14),
  ('empanada_cazon', 'Empanada de cazón', FoodCategory.arepas, '1 empanada', 120, 290, 12, 31, 13),
  ('tequeno', 'Tequeño', FoodCategory.arepas, '1 tequeño', 30, 100, 3, 9, 6),
  ('mandoca', 'Mandoca', FoodCategory.arepas, '1 mandoca', 80, 280, 3, 35, 14),
  // Platos
  ('pabellon', 'Pabellón criollo', FoodCategory.dishes, '1 plato', 450, 850, 40, 100, 30),
  ('hallaca', 'Hallaca', FoodCategory.dishes, '1 hallaca', 300, 550, 20, 50, 30),
  ('sancocho', 'Sancocho de res', FoodCategory.dishes, '1 plato', 500, 400, 25, 40, 14),
  ('pasticho', 'Pasticho', FoodCategory.dishes, '1 porción', 300, 600, 30, 45, 33),
  ('chicken_salad', 'Ensalada de gallina', FoodCategory.dishes, '1 taza', 200, 380, 14, 25, 25),
  ('hot_dog', 'Perro caliente (con salsas)', FoodCategory.dishes, '1 perro', 180, 450, 14, 40, 26),
  // Proteínas
  ('shredded_beef', 'Carne mechada', FoodCategory.proteins, '1 porción', 120, 250, 30, 3, 13),
  ('ground_beef', 'Carne molida guisada', FoodCategory.proteins, '1 porción', 120, 260, 24, 4, 16),
  ('asado_negro', 'Asado negro', FoodCategory.proteins, '1 porción', 150, 350, 35, 12, 18),
  ('grilled_steak', 'Bistec a la plancha', FoodCategory.proteins, '1 bistec', 150, 300, 40, 0, 15),
  ('chicken_breast', 'Pechuga de pollo a la plancha', FoodCategory.proteins, '1 pechuga', 150, 250, 46, 0, 6),
  ('rotisserie_chicken', 'Pollo en brasa (con piel)', FoodCategory.proteins, '¼ de pollo', 250, 520, 48, 0, 36),
  ('fried_fish', 'Pescado frito', FoodCategory.proteins, '1 porción', 200, 400, 40, 8, 22),
  ('tuna_water', 'Atún en agua', FoodCategory.proteins, '1 lata', 120, 130, 29, 0, 1),
  ('sardines', 'Sardinas en salsa de tomate', FoodCategory.proteins, '1 lata', 170, 280, 30, 3, 16),
  ('ham', 'Jamón de pierna', FoodCategory.proteins, '2 rebanadas', 40, 60, 7, 1, 3),
  ('mortadella', 'Mortadela', FoodCategory.proteins, '2 rebanadas', 40, 125, 5, 1, 11),
  ('whey', 'Proteína en polvo (whey)', FoodCategory.proteins, '1 medida', 30, 120, 24, 3, 1.5),
  // Huevos y lácteos
  ('egg', 'Huevo', FoodCategory.dairyEggs, '1 huevo', 50, 72, 6, 0.4, 5),
  ('perico', 'Perico (2 huevos)', FoodCategory.dairyEggs, '1 porción', 150, 220, 13, 5, 16),
  ('white_cheese', 'Queso blanco llanero', FoodCategory.dairyEggs, '1 tajada', 30, 90, 6, 1, 7),
  ('queso_de_mano', 'Queso de mano', FoodCategory.dairyEggs, '1 porción', 50, 140, 10, 1, 11),
  ('nata', 'Nata', FoodCategory.dairyEggs, '1 cucharada', 15, 50, 0.3, 0.5, 5),
  ('butter', 'Mantequilla', FoodCategory.dairyEggs, '1 cucharada', 14, 100, 0, 0, 11),
  ('whole_milk', 'Leche completa', FoodCategory.dairyEggs, '1 vaso (250 ml)', 250, 150, 8, 12, 8),
  // Contornos
  ('white_rice', 'Arroz blanco', FoodCategory.sides, '1 taza', 160, 205, 4, 45, 0.5),
  ('black_beans', 'Caraotas negras', FoodCategory.sides, '1 taza', 180, 230, 14, 40, 2),
  ('tajadas', 'Tajadas (plátano frito)', FoodCategory.sides, '1 porción', 100, 260, 1, 40, 11),
  ('tostones', 'Tostones', FoodCategory.sides, '1 porción', 100, 300, 1.5, 48, 12),
  ('boiled_plantain', 'Plátano sancochado', FoodCategory.sides, '½ plátano', 100, 120, 1, 31, 0),
  ('boiled_yuca', 'Yuca sancochada', FoodCategory.sides, '1 porción', 150, 240, 2, 57, 0.5),
  ('pasta', 'Pasta cocida', FoodCategory.sides, '1 taza', 140, 220, 8, 43, 1.3),
  ('avocado', 'Aguacate', FoodCategory.sides, '½ aguacate', 100, 160, 2, 9, 15),
  // Panes
  ('pan_canilla', 'Pan canilla', FoodCategory.breads, '¼ de canilla', 60, 165, 5, 33, 1),
  ('pan_de_jamon', 'Pan de jamón', FoodCategory.breads, '1 rebanada', 80, 280, 9, 35, 11),
  ('cachito', 'Cachito de jamón', FoodCategory.breads, '1 cachito', 120, 400, 13, 45, 18),
  ('oatmeal', 'Avena con leche', FoodCategory.breads, '1 taza', 250, 220, 9, 32, 6),
  // Frutas
  ('banana', 'Cambur', FoodCategory.fruits, '1 mediano', 120, 105, 1.3, 27, 0.4),
  ('mango', 'Mango', FoodCategory.fruits, '1 mediano', 200, 120, 1.6, 30, 0.8),
  ('papaya', 'Lechosa', FoodCategory.fruits, '1 taza', 145, 60, 0.7, 15, 0.4),
  ('watermelon', 'Patilla', FoodCategory.fruits, '1 tajada', 280, 85, 1.7, 21, 0.4),
  // Dulces
  ('golfeado', 'Golfeado', FoodCategory.sweets, '1 golfeado', 120, 420, 7, 65, 14),
  ('quesillo', 'Quesillo', FoodCategory.sweets, '1 porción', 120, 300, 9, 40, 11),
  // Bebidas
  ('coffee_milk', 'Café con leche (con azúcar)', FoodCategory.drinks, '1 taza', 200, 110, 5, 14, 4),
  ('papelon', 'Papelón con limón', FoodCategory.drinks, '1 vaso (250 ml)', 250, 150, 0, 38, 0),
  ('tizana', 'Tizana', FoodCategory.drinks, '1 vaso (250 ml)', 250, 140, 1, 34, 0),
  ('fruit_juice', 'Jugo natural con azúcar', FoodCategory.drinks, '1 vaso (250 ml)', 250, 150, 1, 36, 0),
  ('chicha', 'Chicha', FoodCategory.drinks, '1 vaso (250 ml)', 250, 260, 6, 45, 6),
  ('malta', 'Malta', FoodCategory.drinks, '1 botella (222 ml)', 222, 140, 1, 34, 0),
  ('soda', 'Refresco', FoodCategory.drinks, '1 vaso (250 ml)', 250, 105, 0, 27, 0),
];
// dart format on

/// Ids are stable across devices, like the seeded exercises.
String catalogFoodId(String key) => stableId('food/$key');

/// The whole catalog, built once.
final List<FoodItem> foodCatalog = [
  for (final (key, name, category, serving, grams, kcal, p, c, f) in _foods)
    FoodItem(
      id: catalogFoodId(key),
      name: name,
      category: category,
      servingName: serving,
      servingGrams: grams,
      perServing: Nutrients(kcal: kcal, proteinG: p, carbsG: c, fatG: f),
    ),
];
