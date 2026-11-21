/// Nutrition values (per 100 g for an ingredient, per serving for a recipe).
/// The "% Daily Value" is worked out from a 2,000-calorie diet.
class Nutrition {
  final double calories;
  final double fat; // g
  final double carbs; // g
  final double sugar; // g
  final double protein; // g
  final double sodium; // mg
  final double fiber; // g

  const Nutrition({
    required this.calories,
    required this.fat,
    required this.carbs,
    required this.sugar,
    required this.protein,
    required this.sodium,
    required this.fiber,
  });

  // Daily Values for a 2,000-calorie diet (the dietitian should confirm these).
  static const _dvCalories = 2000.0;
  static const _dvFat = 78.0;
  static const _dvCarbs = 275.0;
  static const _dvSugar = 50.0;
  static const _dvProtein = 50.0;
  static const _dvSodium = 2300.0;
  static const _dvFiber = 28.0;

  /// The rows of the nutrition table: name, amount, % Daily Value.
  List<NutrientRow> get rows => [
        NutrientRow('Calories', '${_fmt(calories)}kcal', _pct(calories, _dvCalories)),
        NutrientRow('Total Fat', '${_fmt(fat)}g', _pct(fat, _dvFat)),
        NutrientRow('Carbs', '${_fmt(carbs)}g', _pct(carbs, _dvCarbs)),
        NutrientRow('Sugars', '${_fmt(sugar)}g', _pct(sugar, _dvSugar)),
        NutrientRow('Protein', '${_fmt(protein)}g', _pct(protein, _dvProtein)),
        NutrientRow('Sodium', '${_fmt(sodium)}mg', _pct(sodium, _dvSodium)),
        NutrientRow('Fiber', '${_fmt(fiber)}g', _pct(fiber, _dvFiber)),
      ];

  static int _pct(double value, double dailyValue) => (value / dailyValue * 100).round();

  /// 32.72 -> "32.72", 16.0 -> "16"
  static String _fmt(double v) => v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toString();
}

class NutrientRow {
  final String name;
  final String amount;
  final int dailyPercent;
  const NutrientRow(this.name, this.amount, this.dailyPercent);
}
