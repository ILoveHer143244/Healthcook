import 'recipe.dart';

/// One meal in the weekly plan (GET /api/meal-plans). day: 0 = Monday ... 6 = Sunday.
class PlanItem {
  final int id;
  final int day;
  final String mealType; // breakfast | lunch | dinner | snack
  final Recipe recipe;
  final List<String> warnings; // this user's warnings for the recipe

  const PlanItem({required this.id, required this.day, required this.mealType, required this.recipe, this.warnings = const []});

  factory PlanItem.fromJson(Map<String, dynamic> j) {
    final r = (j['recipe'] as Map).cast<String, dynamic>();
    final warnings = [for (final w in (j['warnings'] as List? ?? const [])) (w as Map)['text'].toString()];
    return PlanItem(
      id: j['id'] as int,
      day: j['day'] as int,
      mealType: j['mealType'] as String,
      // The plan sends a short recipe (id, name, image, prepMinutes, nutrition); enough for the planner.
      recipe: Recipe.fromJson({...r, 'warnings': j['warnings'] ?? const []}),
      warnings: warnings,
    );
  }
}

/// The week's plan. weekStart = "YYYY-MM-DD" of the Monday.
class WeekPlan {
  final String weekStart;
  final List<PlanItem> items;

  /// Only after Auto-Generate: how many meals were added, and the recipes left out for this user (with the reason).
  final int added;
  final List<({String name, List<String> reasons})> excluded;

  const WeekPlan({required this.weekStart, required this.items, this.added = 0, this.excluded = const []});

  factory WeekPlan.fromJson(Map<String, dynamic> j) => WeekPlan(
        weekStart: j['weekStart'] as String,
        items: [for (final i in (j['items'] as List? ?? const [])) PlanItem.fromJson((i as Map).cast<String, dynamic>())],
        added: (j['added'] as num?)?.toInt() ?? 0,
        excluded: [
          for (final e in (j['excluded'] as List? ?? const []))
            (
              name: (e as Map)['name'] as String,
              reasons: [for (final w in (e['warnings'] as List? ?? const [])) (w as Map)['text'].toString()],
            ),
        ],
      );
}
