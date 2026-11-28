import 'package:flutter/foundation.dart';
import '../core/week.dart';
import '../models/meal_plan.dart';
import '../models/recipe.dart';
import 'healthcook_api.dart';

/// The weekly meal plan, saved in the backend (GET/POST/DELETE /api/meal-plans).
/// One week is loaded at a time. Days are 0 = Monday ... 6 = Sunday, the same as the database.
/// The app shows one recipe per meal; adding to a filled meal replaces it.
class MealPlanStore extends ChangeNotifier {
  MealPlanStore._();
  static final MealPlanStore instance = MealPlanStore._();

  static const List<String> mealTypes = ['breakfast', 'lunch', 'dinner', 'snack'];
  static const List<String> dayNames = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];

  HealthCookApi get _api => HealthCookApi.instance;

  /// Monday of the loaded week ("YYYY-MM-DD"), null before the first load.
  String? weekStart;
  bool loading = false;
  String? error;
  final Map<int, Map<String, PlanItem>> _slots = {};

  PlanItem? itemFor(int day, String mealType) => _slots[day]?[mealType];
  Recipe? recipeFor(int day, String mealType) => itemFor(day, mealType)?.recipe;

  List<Recipe> recipesFor(int day) => [
        for (final m in mealTypes)
          if (_slots[day]?[m] != null) _slots[day]![m]!.recipe,
      ];

  void _fill(WeekPlan plan) {
    weekStart = plan.weekStart;
    _slots.clear();
    for (final i in plan.items) {
      (_slots[i.day] ??= {})[i.mealType] = i; // a later item in the same meal wins
    }
  }

  /// Counts the loads, so only the newest answer is shown (the user may change weeks quickly).
  int _request = 0;

  /// Loads the week that contains [date] (again, if [force]). Never throws: a problem is put in [error].
  Future<void> load(DateTime date, {bool force = false}) async {
    final week = mondayOf(date);
    if (week == weekStart && !force && error == null) return;
    final request = ++_request;
    if (week != weekStart) _slots.clear(); // do not show last week's meals while this week loads
    weekStart = week;
    loading = true;
    error = null;
    notifyListeners();
    try {
      final plan = await _api.mealPlan(week);
      if (request == _request) _fill(plan);
    } catch (e) {
      if (request == _request) {
        error = e.toString();
        _slots.clear();
      }
    } finally {
      if (request == _request) {
        loading = false;
        notifyListeners();
      }
    }
  }

  Future<void> _reload() => load(DateTime.parse(weekStart!), force: true);

  /// Puts [recipe] in a meal of the loaded week (this week if nothing is loaded yet).
  /// Returns this user's warnings for the recipe (empty = fine).
  Future<List<String>> set(int day, String mealType, Recipe recipe) async {
    if (weekStart == null) await load(DateTime.now()); // to know what is already in that meal
    final week = weekStart!;
    final old = itemFor(day, mealType);
    // Add first, then remove the old one: if adding fails, the old meal is still there.
    final warnings = await _api.addPlanItem(week, day, mealType, recipe.id);
    try {
      if (old != null) await _api.removePlanItem(old.id);
    } finally {
      await _reload();
    }
    return warnings;
  }

  Future<void> remove(int day, String mealType) async {
    final item = itemFor(day, mealType);
    if (item == null) return;
    try {
      await _api.removePlanItem(item.id);
    } finally {
      await _reload(); // also when it failed (e.g. removed on another device), so the screen is right
    }
  }

  /// Fills the empty meals of the loaded week with safe recipes (the backend's meal planner rules).
  Future<WeekPlan> autoGenerate() async {
    final plan = await _api.generatePlan(weekStart ?? mondayOf(DateTime.now()));
    if (weekStart == null || plan.weekStart == weekStart) {
      _request++; // newer than any load still on its way
      loading = false;
      error = null;
      _fill(plan);
      notifyListeners();
    }
    return plan;
  }

  /// After log out.
  void clear() {
    _request++;
    weekStart = null;
    error = null;
    loading = false;
    _slots.clear();
  }
}
