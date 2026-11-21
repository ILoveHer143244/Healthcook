import 'package:flutter/foundation.dart';
import '../models/recipe.dart';
import 'dummy_data.dart';

/// The weekly meal plan, kept in memory while the app is open (it resets when the app restarts).
/// Days are 0 = Monday ... 6 = Sunday, the same as day_of_week in the database.
/// Later: load and save it with GET/POST /api/meal-plans.
class MealPlanStore extends ChangeNotifier {
  MealPlanStore._() {
    // Sample plan from the Figma screen (Monday breakfast and lunch).
    final breakfast = DummyData.recipeNamed('Berry Protein Smoothie Bowl');
    final lunch = DummyData.recipeNamed('Mediterranean Quinoa Bowl');
    if (breakfast != null) _plan[0] = {'breakfast': breakfast};
    if (lunch != null) _plan[0]!['lunch'] = lunch;
  }

  static final MealPlanStore instance = MealPlanStore._();

  static const List<String> mealTypes = ['breakfast', 'lunch', 'dinner', 'snack'];
  static const List<String> dayNames = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];

  final Map<int, Map<String, Recipe>> _plan = {};

  Recipe? recipeFor(int day, String mealType) => _plan[day]?[mealType];

  List<Recipe> recipesFor(int day) => [
        for (final m in mealTypes)
          if (_plan[day]?[m] != null) _plan[day]![m]!,
      ];

  void set(int day, String mealType, Recipe recipe) {
    (_plan[day] ??= {})[mealType] = recipe;
    notifyListeners();
  }

  void remove(int day, String mealType) {
    _plan[day]?.remove(mealType);
    notifyListeners();
  }

  /// Fills every empty slot of the week with recipes that have no warning.
  /// Later this is done by the backend, which also checks allergies and preferences.
  void autoGenerate() {
    final safe = DummyData.recipes.where((r) => !r.isFlagged).toList();
    final breakfasts = safe.where((r) => r.course == 'Breakfast').toList();
    final mains = safe.where((r) => r.course != 'Breakfast').toList();
    for (int day = 0; day < 7; day++) {
      final slots = _plan[day] ??= {};
      slots.putIfAbsent('breakfast', () => breakfasts[day % breakfasts.length]);
      slots.putIfAbsent('lunch', () => mains[day % mains.length]);
      slots.putIfAbsent('dinner', () => mains[(day + 2) % mains.length]);
      slots.putIfAbsent('snack', () => breakfasts[(day + 1) % breakfasts.length]);
    }
    notifyListeners();
  }
}
