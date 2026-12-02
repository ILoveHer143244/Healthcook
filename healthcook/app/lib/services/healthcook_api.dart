import 'dart:typed_data';

import '../core/api_client.dart';
import '../models/ingredient.dart';
import '../models/match_result.dart';
import '../models/meal_plan.dart';
import '../models/recipe.dart';
import '../models/user_profile.dart';
import 'demo_api.dart';

/// Everything the mobile screens ask the backend for. Screens use HealthCookApi.instance.
///
///   HttpHealthCookApi  the real Node.js backend (default)
///   DemoApi            the sample data in dummy_data.dart, no server needed:
///                        flutter run --dart-define=DEMO=true
///                      (the widget tests use it too)
abstract class HealthCookApi {
  static HealthCookApi instance = const bool.fromEnvironment('DEMO') ? DemoApi() : HttpHealthCookApi();

  // ---- Account ----
  Future<UserProfile> login(String email, String password);
  Future<UserProfile> register({
    required String fullName,
    required String email,
    required String password,
    int? birthYear,
    String? sex,
  });
  void logOut();

  // ---- Profile ----
  Future<UserProfile> profile();
  Future<UserProfile> updatePersonal({String? fullName, String? email, int? birthYear, String? sex});

  /// Profile photo: the picture (null = none), upload a new one (JPG/PNG/WebP), remove it.
  Future<Uint8List?> profilePhoto();
  Future<UserProfile> uploadProfilePhoto(Uint8List bytes, String filename);
  Future<UserProfile> removeProfilePhoto();

  /// Throws ApiException with needsConsent when the user has not agreed to the health data consent.
  Future<HealthProfile> saveHealth({List<String>? conditions, List<String>? allergies, List<String>? preferences});
  Future<void> giveHealthConsent(bool granted);

  // ---- Recipes (every recipe comes with THIS user's warnings) ----
  Future<List<Recipe>> recipes();
  Future<Recipe> recipeDetail(Recipe recipe);
  Future<MatchResult> match(List<String> ingredients);

  // ---- Ingredients ----
  /// Every ingredient: description, nutrition per 100 g, allergens.
  Future<List<Ingredient>> ingredients();

  /// One ingredient with the recipes that use it ([Ingredient.recipeIds]).
  Future<Ingredient> ingredientDetail(Ingredient ingredient);

  // ---- Meal plan ----
  Future<WeekPlan> mealPlan(String weekStart);
  Future<WeekPlan> generatePlan(String weekStart);

  /// Returns this user's warnings for the recipe (empty = fine).
  Future<List<String>> addPlanItem(String weekStart, int day, String mealType, int recipeId);
  Future<void> removePlanItem(int itemId);
}

class HttpHealthCookApi implements HealthCookApi {
  Map<String, dynamic> _map(Object? json) => (json as Map).cast<String, dynamic>();

  Future<UserProfile> _signedIn(Object? json) async {
    ApiClient.token = _map(json)['token'] as String;
    return profile();
  }

  @override
  Future<UserProfile> login(String email, String password) async =>
      _signedIn(await ApiClient.post('/auth/login', {'email': email, 'password': password}));

  @override
  Future<UserProfile> register({
    required String fullName,
    required String email,
    required String password,
    int? birthYear,
    String? sex,
  }) async =>
      _signedIn(await ApiClient.post('/auth/register', {
        'fullName': fullName,
        'email': email,
        'password': password,
        'birthYear': birthYear,
        'sex': sex,
      }));

  @override
  void logOut() => ApiClient.token = null;

  @override
  Future<UserProfile> profile() async => UserProfile.fromJson(_map(await ApiClient.get('/profile')));

  @override
  Future<UserProfile> updatePersonal({String? fullName, String? email, int? birthYear, String? sex}) async =>
      UserProfile.fromJson(_map(await ApiClient.put('/profile', {
        if (fullName != null) 'fullName': fullName,
        if (email != null) 'email': email,
        if (birthYear != null) 'birthYear': birthYear,
        if (sex != null) 'sex': sex,
      })));

  @override
  Future<Uint8List?> profilePhoto() => ApiClient.getBytes('/profile/photo');

  @override
  Future<UserProfile> uploadProfilePhoto(Uint8List bytes, String filename) async =>
      UserProfile.fromJson(_map(await ApiClient.putFile('/profile/photo', 'photo', bytes, filename)));

  @override
  Future<UserProfile> removeProfilePhoto() async => UserProfile.fromJson(_map(await ApiClient.delete('/profile/photo')));

  @override
  Future<HealthProfile> saveHealth({List<String>? conditions, List<String>? allergies, List<String>? preferences}) async {
    final json = await ApiClient.put('/profile/health', {
      if (conditions != null) 'conditions': conditions,
      if (allergies != null) 'allergies': allergies,
      if (preferences != null) 'preferences': preferences,
    });
    return HealthProfile.fromJson(_map(_map(json)['health']));
  }

  @override
  Future<void> giveHealthConsent(bool granted) => ApiClient.post('/profile/consent', {'granted': granted});

  @override
  Future<List<Recipe>> recipes() async {
    final json = _map(await ApiClient.get('/recipes'));
    return [for (final r in json['recipes'] as List) Recipe.fromJson(_map(r))];
  }

  /// Full recipe (steps, amounts). Recipes opened from the Wellness pages come from the sample data,
  /// so if the id does not match by name, the recipe is looked up by its name.
  @override
  Future<Recipe> recipeDetail(Recipe recipe) async {
    try {
      final r = Recipe.fromJson(_map(await ApiClient.get('/recipes/${recipe.id}')));
      if (r.name == recipe.name) return r;
    } on ApiException catch (e) {
      if (e.statusCode != 404) rethrow;
    }
    final all = await recipes();
    final same = all.where((r) => r.name.toLowerCase() == recipe.name.toLowerCase());
    if (same.isEmpty) return recipe; // not in the database: show what we have
    return Recipe.fromJson(_map(await ApiClient.get('/recipes/${same.first.id}')));
  }

  @override
  Future<List<Ingredient>> ingredients() async {
    final json = _map(await ApiClient.get('/ingredients'));
    return [for (final i in json['ingredients'] as List) Ingredient.fromJson(_map(i))];
  }

  /// Ingredients opened from the sample data (scanner results) have no id: they are looked up by name.
  @override
  Future<Ingredient> ingredientDetail(Ingredient ingredient) async {
    var id = ingredient.id;
    if (id == null) {
      final same = (await ingredients()).where((i) => i.name.toLowerCase() == ingredient.name.toLowerCase());
      if (same.isEmpty) return ingredient; // not in the database: show what we have
      id = same.first.id;
    }
    return Ingredient.fromJson(_map(await ApiClient.get('/ingredients/$id')));
  }

  @override
  Future<MatchResult> match(List<String> ingredients) async {
    final json = _map(await ApiClient.post('/recipes/match', {'ingredients': ingredients}));
    List<Recipe> list(String key) => [for (final r in json[key] as List) Recipe.fromJson(_map(r))];
    return MatchResult(
      recommended: list('recommended'),
      flagged: list('flagged'),
      unknownIngredients: [for (final u in (json['unknownIngredients'] as List? ?? const [])) u.toString()],
    );
  }

  @override
  Future<WeekPlan> mealPlan(String weekStart) async =>
      WeekPlan.fromJson(_map(await ApiClient.get('/meal-plans?weekStart=$weekStart')));

  @override
  Future<WeekPlan> generatePlan(String weekStart) async =>
      WeekPlan.fromJson(_map(await ApiClient.post('/meal-plans/generate', {'weekStart': weekStart})));

  @override
  Future<List<String>> addPlanItem(String weekStart, int day, String mealType, int recipeId) async {
    final json = _map(await ApiClient.post('/meal-plans/items', {
      'weekStart': weekStart,
      'day': day,
      'mealType': mealType,
      'recipeId': recipeId,
    }));
    return [for (final w in (json['warnings'] as List? ?? const [])) (w as Map)['text'].toString()];
  }

  @override
  Future<void> removePlanItem(int itemId) => ApiClient.delete('/meal-plans/items/$itemId');
}
