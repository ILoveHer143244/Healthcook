import 'nutrition.dart';

/// An ingredient with its wellness information (Ingredient Information screen).
class Ingredient {
  final String name;
  final String image; // file name in assets/images/ingredients/
  final List<String> tags; // e.g. "Diabetic Friendly"
  final String guide; // "Guide & Wellness Tips" paragraph
  final String? storageTip;
  final String? diabeticTip;
  final List<HealthBenefit> benefits;
  final Nutrition per100g;

  const Ingredient({
    required this.name,
    required this.image,
    required this.per100g,
    this.tags = const [],
    this.guide = '',
    this.storageTip,
    this.diabeticTip,
    this.benefits = const [],
  });

  String get imagePath => 'assets/images/ingredients/$image';
}

/// One line of the "Essential Health Benefits" box.
class HealthBenefit {
  final String title;
  final String text;
  const HealthBenefit(this.title, this.text);
}
