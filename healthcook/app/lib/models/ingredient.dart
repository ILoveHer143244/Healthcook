import 'nutrition.dart';

/// An ingredient with its wellness information (Ingredient Information screen).
/// From the backend (GET /api/ingredients): name, description, nutrition per 100 g, allergens.
/// The guide, tips, tags and benefits are only in the sample data (dummy_data.dart) for now.
class Ingredient {
  final int? id; // backend id (null for the sample data)
  final String name;
  final String image; // file name in assets/images/ingredients/
  final String description; // a sentence or two: what it is and which dishes use it
  final String category; // vegetables, seafood, ... (backend categories)
  final List<String> allergens; // crustacean, fish, milk, ...
  final List<String> tags; // e.g. "Diabetic Friendly"
  final String guide; // "Guide & Wellness Tips" paragraph
  final String? storageTip;
  final String? diabeticTip;
  final List<HealthBenefit> benefits;
  final Nutrition? per100g; // null when there is no nutrition data yet
  final String? nutritionNote; // e.g. "approximate - verify against PhilFCT/USDA"
  final List<int> recipeIds; // recipes that use it (only on the detail)

  const Ingredient({
    required this.name,
    required this.image,
    required this.per100g,
    this.id,
    this.description = '',
    this.category = '',
    this.allergens = const [],
    this.tags = const [],
    this.guide = '',
    this.storageTip,
    this.diabeticTip,
    this.benefits = const [],
    this.nutritionNote,
    this.recipeIds = const [],
  });

  String get imagePath => 'assets/images/ingredients/$image';

  /// The nutrition values are estimates still to be checked (the backend's note says so).
  bool get isApproximate => (nutritionNote ?? '').toLowerCase().contains('approximate');

  /// Backend JSON: { id, name, category, description, nutritionNote, allergens, per100g: {...}, recipes: [{id, name}] }
  factory Ingredient.fromJson(Map<String, dynamic> j) {
    final name = j['name'] as String;
    final n = j['per100g'] as Map?;
    double v(String key) => (n?[key] as num?)?.toDouble() ?? 0;
    return Ingredient(
      id: j['id'] as int?,
      name: displayName(name),
      image: '${fileName(name)}.png',
      description: j['description'] as String? ?? '',
      category: j['category'] as String? ?? '',
      allergens: [for (final a in (j['allergens'] as List? ?? const [])) a.toString()],
      nutritionNote: j['nutritionNote'] as String?,
      per100g: n == null
          ? null
          : Nutrition(
              calories: v('calories'),
              fat: v('fat_g'),
              carbs: v('carbs_g'),
              sugar: v('sugar_g'),
              protein: v('protein_g'),
              sodium: v('sodium_mg'),
              fiber: v('fiber_g'),
            ),
      recipeIds: [for (final r in (j['recipes'] as List? ?? const [])) (r as Map)['id'] as int],
    );
  }

  /// "ampalaya (bitter gourd)" -> "Ampalaya (bitter gourd)"
  static String displayName(String name) => name.isEmpty ? name : name[0].toUpperCase() + name.substring(1);

  /// Picture file name: "ampalaya (bitter gourd)" -> "ampalaya_bitter_gourd" (+ ".png")
  static String fileName(String name) =>
      name.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_').replaceAll(RegExp(r'^_+|_+$'), '');

  /// "rice_grains_noodles" -> "Rice, grains & noodles"
  static String categoryLabel(String category) => switch (category) {
        'meat_poultry' => 'Meat & poultry',
        'rice_grains_noodles' => 'Rice, grains & noodles',
        'spices_dry_seasonings' => 'Spices & seasonings',
        'sauces_condiments_liquids' => 'Sauces & condiments',
        'dairy_eggs' => 'Dairy & eggs',
        'baking_desserts' => 'Baking & desserts',
        'nuts_seeds' => 'Nuts & seeds',
        '' => 'Other',
        _ => displayName(category.replaceAll('_', ' ')),
      };
}

/// One line of the "Essential Health Benefits" box.
class HealthBenefit {
  final String title;
  final String text;
  const HealthBenefit(this.title, this.text);
}
