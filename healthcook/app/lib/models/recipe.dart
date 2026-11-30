import 'nutrition.dart';

/// A recipe (from the backend /recipes and /recipes/match responses).
class Recipe {
  final int id;
  final String name;
  final int matchPercent;
  final List<String> missing;
  final List<String> labels; // green tags, e.g. "High Protein"
  final List<String> warnings; // THIS user's warnings (allergy, diet, condition). Not empty = flagged.
  final List<String> highIn; // red tags for everyone, e.g. "High in sodium" (Codex >= 20% daily value)
  final List<String> alerts; // short allergy / diet warnings for the card, e.g. "Contains egg (egg)"
  final String difficulty; // easy | medium | hard
  final int prepMinutes;
  final int calories;

  // Extra details for the recipe screens. They have defaults so older code still works.
  final String description; // a sentence or two about the dish (empty when there is none)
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
    this.highIn = const [],
    this.alerts = const [],
    this.description = '',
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

  /// A recipe as the backend sends it (GET /api/recipes, /api/recipes/:id, POST /api/recipes/match).
  factory Recipe.fromJson(Map<String, dynamic> j) {
    final n = (j['nutrition'] as Map?)?.cast<String, dynamic>() ?? const {};
    double value(String key) => (n[key] as num?)?.toDouble() ?? 0;
    final warnings = [for (final w in (j['warnings'] as List? ?? const [])) (w as Map).cast<String, dynamic>()];
    return Recipe(
      id: j['id'] as int,
      name: j['name'] as String,
      matchPercent: (j['matchPercent'] as num?)?.round() ?? 0,
      missing: _strings(j['missing']),
      labels: _strings(j['labels']),
      warnings: [for (final w in warnings) w['text'] as String],
      highIn: _strings(j['highIn']),
      alerts: [for (final w in warnings) if (w['type'] != 'condition') w['text'] as String],
      description: j['description'] as String? ?? '',
      difficulty: j['difficulty'] as String? ?? '',
      prepMinutes: (j['prepMinutes'] as num?)?.round() ?? 0,
      calories: value('calories').round(),
      image: j['image'] as String? ?? '',
      course: _course(j['category'] as String?),
      servings: (j['servings'] as num?)?.round() ?? 1,
      protein: value('protein_g'),
      carbs: value('carbs_g'),
      fat: value('fat_g'),
      fiber: value('fiber_g'),
      sugar: value('sugar_g'),
      sodium: value('sodium_mg'),
      ingredients: [for (final i in (j['ingredients'] as List? ?? const [])) _ingredientText(i)],
      steps: _strings(j['steps']),
    );
  }

  static List<String> _strings(Object? list) => [for (final s in (list as List? ?? const [])) s.toString()];

  /// "main dish" -> "Main dish"
  static String _course(String? category) =>
      category == null || category.isEmpty ? 'Main dish' : category[0].toUpperCase() + category.substring(1);

  /// Detail ingredients are objects: { name, amount, unit, note } -> "2 pcs egg (beaten)"
  static String _ingredientText(Object? i) {
    if (i is! Map) return i.toString();
    final amount = i['amount'] == null ? '' : '${(i['amount'] as num) % 1 == 0 ? (i['amount'] as num).toInt() : i['amount']} ';
    final unit = i['unit'] == null ? '' : '${i['unit']} ';
    final note = i['note'] == null ? '' : ' (${i['note']})';
    final name = i['name'] as String;
    return '$amount$unit${name[0].toUpperCase()}${name.substring(1)}$note';
  }

  /// Red tags on a recipe card: "High in ..." for everyone + this user's allergy / diet reasons.
  List<String> get redTags => [...highIn, ...alerts];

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
