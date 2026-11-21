/// Everything the Home and Wellness screens show for one health condition (e.g. Diabetes).
class ConditionGuide {
  final String name; // "Diabetes"
  final String emoji;
  final String tagline; // "Manage blood sugar through smart food choices"
  final String tip;
  final String guideSubtitle; // under "Diabetes Wellness Guide"
  final List<FoodTip> goodFoods;
  final List<FoodTip> avoidFoods;
  final List<Organ> organs;
  final List<HealthCategory> categories;
  final List<HealthRisk> risks;
  final List<HealthPractice> practices;

  const ConditionGuide({
    required this.name,
    required this.emoji,
    required this.tagline,
    required this.tip,
    required this.guideSubtitle,
    required this.goodFoods,
    required this.avoidFoods,
    required this.organs,
    required this.categories,
    required this.risks,
    required this.practices,
  });
}

/// A food in the "Good foods" / "Avoid these" lists on Home.
class FoodTip {
  final String emoji;
  final String name;
  final String reason;
  const FoodTip(this.emoji, this.name, this.reason);
}

/// A body organ card in "My Body & Diabetes".
class Organ {
  final String name;
  final String image; // file name in assets/images/organs/
  final String description;
  const Organ(this.name, this.image, this.description);

  String get imagePath => 'assets/images/organs/$image';
}

/// A health category, e.g. "High-Fiber Veggies". Opens the category (Wellness Tab) screen.
class HealthCategory {
  final String emoji;
  final String title; // in the Wellness Guide list
  final String pageTitle; // at the top of the category screen
  final String description;
  final String intro; // the box under the title on the category screen
  final List<String> recipeNames; // recipes shown on the category screen

  const HealthCategory({
    required this.emoji,
    required this.title,
    required this.pageTitle,
    required this.description,
    required this.intro,
    required this.recipeNames,
  });
}

/// A related health risk, e.g. "High Blood Pressure (Hypertension)".
class HealthRisk {
  final String title; // "High Blood Pressure"
  final String medicalName; // "Hypertension"
  final String summary; // shown in the red list
  final String whatIsIt; // shown on the risk screen
  final List<String> recommendedFoods; // names of WellnessFood

  const HealthRisk({
    required this.title,
    required this.medicalName,
    required this.summary,
    required this.whatIsIt,
    required this.recommendedFoods,
  });
}

/// A line in "Healthy Practices for Diabetes".
class HealthPractice {
  final String title;
  final String text;
  const HealthPractice(this.title, this.text);
}

/// A food in "Recommended Fruits and Foods", e.g. Oatmeal.
class WellnessFood {
  final String chipLabel; // text on the chip, e.g. "Oats"
  final String name; // title on the food screen, e.g. "Oatmeal"
  final String emoji;
  final String goodFor; // "Heart" -> "Good for your Heart", "Back to Heart"
  final String whyItHelps;
  final List<String> dishes; // recipe names; a dish opens its recipe if the recipe exists

  const WellnessFood({
    required this.chipLabel,
    required this.name,
    required this.emoji,
    required this.goodFor,
    required this.whyItHelps,
    required this.dishes,
  });
}
