import '../../../core/database/enums.dart';
import 'nutrients.dart';

/// A food the user can log: from the Venezuelan catalog or created by them.
class FoodItem {
  const FoodItem({
    required this.id,
    required this.name,
    required this.category,
    required this.servingName,
    required this.perServing,
    this.servingGrams,
    this.isCustom = false,
  });

  final String id;
  final String name;
  final FoodCategory category;

  /// "1 arepa mediana", "1 plato", "1 vaso (250 ml)".
  final String servingName;

  /// Approximate weight of one serving, if known.
  final double? servingGrams;
  final Nutrients perServing;
  final bool isCustom;

  Nutrients nutrientsFor(double servings) => perServing * servings;
}
