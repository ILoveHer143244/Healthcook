import 'dart:typed_data';

import '../core/week.dart';
import '../models/ingredient.dart';
import '../models/match_result.dart';
import '../models/meal_plan.dart';
import '../models/recipe.dart';
import '../models/user_profile.dart';
import 'dummy_data.dart';
import 'healthcook_api.dart';

/// HealthCookApi without a server: the sample recipes in dummy_data.dart, kept in memory.
/// Used by the widget tests, and by `flutter run --dart-define=DEMO=true` to work on the UI without the backend.
/// The warnings here are typed into the sample data; the real ones come from the backend rules.
class DemoApi implements HealthCookApi {
  DemoApi();

  UserProfile _user = const UserProfile(
    id: 1,
    fullName: 'Cris Banquil',
    email: 'cris@email.com',
    birthYear: 2008,
    sex: 'Male',
    healthConsent: true,
    health: HealthProfile(conditions: ['Diabetes']),
  );

  final Map<String, List<PlanItem>> _weeks = {};
  int _nextItem = 1;

  @override
  Future<UserProfile> login(String email, String password) async => _user;

  @override
  Future<UserProfile> register({
    required String fullName,
    required String email,
    required String password,
    int? birthYear,
    String? sex,
  }) async =>
      _user = UserProfile(id: 1, fullName: fullName, email: email, birthYear: birthYear, sex: sex, healthConsent: true);

  @override
  void logOut() {}

  @override
  Future<UserProfile> profile() async => _user;

  @override
  Future<UserProfile> updatePersonal({String? fullName, String? email, int? birthYear, String? sex}) async =>
      _user = _user.copyWith(fullName: fullName, email: email, birthYear: birthYear, sex: sex);

  Uint8List? _photo;

  @override
  Future<Uint8List?> profilePhoto() async => _photo;

  @override
  Future<UserProfile> uploadProfilePhoto(Uint8List bytes, String filename) async {
    _photo = bytes;
    return _user = _user.withPhotoVersion((_user.photoVersion ?? 0) + 1);
  }

  @override
  Future<UserProfile> removeProfilePhoto() async {
    _photo = null;
    return _user = _user.withPhotoVersion(null);
  }

  @override
  Future<HealthProfile> saveHealth({List<String>? conditions, List<String>? allergies, List<String>? preferences}) async {
    final h = _user.health;
    List<String>? clean(List<String>? l) => l?.where((x) => x != 'None').toList();
    final saved = HealthProfile(
      conditions: clean(conditions) ?? h.conditions,
      allergies: clean(allergies) ?? h.allergies,
      preferences: clean(preferences) ?? h.preferences,
    );
    _user = _user.copyWith(health: saved);
    return saved;
  }

  @override
  Future<void> giveHealthConsent(bool granted) async => _user = _user.copyWith(healthConsent: granted);

  @override
  Future<List<Recipe>> recipes() async => DummyData.recipes;

  @override
  Future<Recipe> recipeDetail(Recipe recipe) async => DummyData.recipeNamed(recipe.name) ?? recipe;

  @override
  Future<List<Ingredient>> ingredients() async => DummyData.ingredients;

  /// The sample recipes whose ingredients mention it.
  @override
  Future<Ingredient> ingredientDetail(Ingredient ingredient) async {
    final word = ingredient.name.toLowerCase();
    final ids = [
      for (final r in DummyData.recipes)
        if (r.ingredients.any((i) => i.toLowerCase().contains(word))) r.id
    ];
    return Ingredient(
      name: ingredient.name,
      image: ingredient.image,
      per100g: ingredient.per100g,
      description: ingredient.description,
      category: ingredient.category,
      allergens: ingredient.allergens,
      tags: ingredient.tags,
      guide: ingredient.guide,
      storageTip: ingredient.storageTip,
      diabeticTip: ingredient.diabeticTip,
      benefits: ingredient.benefits,
      nutritionNote: ingredient.nutritionNote,
      recipeIds: ids,
    );
  }

  @override
  Future<MatchResult> match(List<String> ingredients) async {
    final found = DummyData.recipesNamed(DummyData.scanResultNames);
    return MatchResult(
      recommended: found.where((r) => !r.isFlagged).toList(),
      flagged: found.where((r) => r.isFlagged).toList(),
    );
  }

  List<PlanItem> _week(String weekStart) => _weeks.putIfAbsent(weekStart, () {
        // Sample plan from the Figma screen: Monday breakfast and lunch of this week.
        if (weekStart != mondayOf(DateTime.now())) return [];
        return [
          _item(0, 'breakfast', DummyData.recipeNamed('Berry Protein Smoothie Bowl')!),
          _item(0, 'lunch', DummyData.recipeNamed('Mediterranean Quinoa Bowl')!),
        ];
      });

  PlanItem _item(int day, String mealType, Recipe r) =>
      PlanItem(id: _nextItem++, day: day, mealType: mealType, recipe: r, warnings: r.warnings);

  @override
  Future<WeekPlan> mealPlan(String weekStart) async => WeekPlan(weekStart: weekStart, items: List.of(_week(weekStart)));

  /// Same idea as the backend: fill the empty slots with recipes that have no warning.
  @override
  Future<WeekPlan> generatePlan(String weekStart) async {
    final items = _week(weekStart);
    final safe = DummyData.recipes.where((r) => !r.isFlagged).toList();
    final breakfasts = safe.where((r) => r.course == 'Breakfast').toList();
    final mains = safe.where((r) => r.course != 'Breakfast').toList();
    var added = 0;
    for (int day = 0; day < 7; day++) {
      final picks = {
        'breakfast': breakfasts[day % breakfasts.length],
        'lunch': mains[day % mains.length],
        'dinner': mains[(day + 2) % mains.length],
        'snack': breakfasts[(day + 1) % breakfasts.length],
      };
      for (final MapEntry(key: meal, value: recipe) in picks.entries) {
        if (items.any((i) => i.day == day && i.mealType == meal)) continue;
        items.add(_item(day, meal, recipe));
        added++;
      }
    }
    final excluded = [
      for (final r in DummyData.recipes.where((r) => r.isFlagged)) (name: r.name, reasons: r.warnings),
    ];
    return WeekPlan(weekStart: weekStart, items: List.of(items), added: added, excluded: excluded);
  }

  @override
  Future<List<String>> addPlanItem(String weekStart, int day, String mealType, int recipeId) async {
    final r = DummyData.recipes.firstWhere((x) => x.id == recipeId);
    _week(weekStart).add(_item(day, mealType, r));
    return r.warnings;
  }

  @override
  Future<void> removePlanItem(int itemId) async {
    for (final items in _weeks.values) {
      items.removeWhere((i) => i.id == itemId);
    }
  }
}
