import 'nutrition.dart';

/// A recipe (from the backend /recipes and /recipes/match responses).
class Recipe {
  final int id;
  final String name;
  final int matchPercent;
  final List<String> missing;
  final List<String> labels; // green tags, e.g. "High Protein"
  final List<String> warnings; // red tags: allergy or "may not suit" messages
  final String difficulty; // easy | medium | hard
  final int prepMinutes;
  final int calories;

  // Extra details for the recipe screens. They have defaults so older code still works.
  final String image; // file name in assets/images/recipes/
  final String course; // Main dish, Breakfast, Snack, Soup, Dessert
  final int servings;
  final double protein; // g per serving
  final double carbs; // g
  final double fat; // g
  final double fiber; // g
  final double sugar; // g
  final double sodium; // mg
  final List<String> ingredients;
  final List<String> steps;
  final double rating;
  final int reviewCount;
  final int likes;

  const Recipe({
    required this.id,
    required this.name,
    required this.matchPercent,
    required this.missing,
    required this.labels,
    required this.warnings,
    required this.difficulty,
    required this.prepMinutes,
    required this.calories,
    this.image = '',
    this.course = 'Main dish',
    this.servings = 1,
    this.protein = 0,
    this.carbs = 0,
    this.fat = 0,
    this.fiber = 0,
    this.sugar = 0,
    this.sodium = 0,
    this.ingredients = const [],
    this.steps = const [],
    this.rating = 0,
    this.reviewCount = 0,
    this.likes = 0,
  });

  /// True when the recipe may not suit the user (red badge / red dot).
  bool get isFlagged => warnings.isNotEmpty;

  /// "easy" -> "Easy"
  String get difficultyLabel =>
      difficulty.isEmpty ? '' : difficulty[0].toUpperCase() + difficulty.substring(1).toLowerCase();

  /// 20 -> "20 minutes", 90 -> "1 hr 30 min"
  String get timeLabel {
    if (prepMinutes < 60) return '$prepMinutes minutes';
    final h = prepMinutes ~/ 60, m = prepMinutes % 60;
    return m == 0 ? '$h hr' : '$h hr $m min';
  }

  String get imagePath => 'assets/images/recipes/$image';

  Nutrition get nutrition => Nutrition(
        calories: calories.toDouble(),
        fat: fat,
        carbs: carbs,
        sugar: sugar,
        protein: protein,
        sodium: sodium,
        fiber: fiber,
      );
}
