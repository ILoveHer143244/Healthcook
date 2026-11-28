import 'package:flutter_test/flutter_test.dart';
import 'package:healthcook/models/meal_plan.dart';
import 'package:healthcook/models/recipe.dart';
import 'package:healthcook/models/user_profile.dart';

/// The JSON below has the same shape as the backend's answers (backend/src/controllers/).
void main() {
  test('Recipe.fromJson: a match result with personal warnings', () {
    final r = Recipe.fromJson({
      'id': 5,
      'name': 'Lechon',
      'category': 'main dish',
      'difficulty': 'hard',
      'prepMinutes': 90,
      'servings': 1,
      'image': 'lechon.jpg',
      'nutrition': {'calories': 2420, 'protein_g': 270, 'carbs_g': 0, 'fat_g': 150, 'sodium_mg': 3200, 'sugar_g': 0, 'fiber_g': null},
      'labels': ['High Protein', 'Low-Sugar'],
      'highIn': ['High in sodium', 'High in saturated fat'],
      'warnings': [
        {'type': 'preference', 'text': 'Not Halal: pork belly (liempo)'},
        {'type': 'condition', 'text': 'High in sodium for Hypertension (160% of daily value)'},
      ],
      'isFlagged': true,
      'ingredients': ['pork belly (liempo)', 'garlic'],
      'matchPercent': 50,
      'missing': ['pork belly (liempo)', 'lemongrass (tanglad)'],
    });
    expect(r.isFlagged, isTrue);
    expect(r.matchPercent, 50);
    expect(r.course, 'Main dish');
    expect(r.calories, 2420);
    expect(r.sodium, 3200);
    expect(r.fiber, 0); // null -> 0
    expect(r.warnings, hasLength(2));
    // Card: everyone's "High in ..." + this user's diet reason (the condition text is for the detail page).
    expect(r.redTags, ['High in sodium', 'High in saturated fat', 'Not Halal: pork belly (liempo)']);
    expect(r.timeLabel, '1 hr 30 min');
  });

  test('Recipe.fromJson: detail ingredients with amounts and notes', () {
    final r = Recipe.fromJson({
      'id': 7,
      'name': 'Ampalaya with Eggs',
      'nutrition': {'calories': 180},
      'warnings': [],
      'ingredients': [
        {'name': 'ampalaya (bitter gourd)', 'amount': 2, 'unit': 'pcs', 'note': null},
        {'name': 'egg', 'amount': null, 'unit': null, 'note': 'beaten'},
        {'name': 'salt', 'amount': 0.5, 'unit': 'tsp', 'note': null},
      ],
      'steps': ['Slice the ampalaya.', 'Add the eggs.'],
    });
    expect(r.isFlagged, isFalse);
    expect(r.ingredients, ['2 pcs Ampalaya (bitter gourd)', 'Egg (beaten)', '0.5 tsp Salt']);
    expect(r.steps, hasLength(2));
  });

  test('UserProfile and WeekPlan', () {
    final u = UserProfile.fromJson({
      'id': 1,
      'fullName': 'Juan Dela Cruz',
      'email': 'juan@email.com',
      'role': 'user',
      'birthYear': DateTime.now().year - 18,
      'sex': 'Male',
      'healthConsent': true,
      'health': {
        'conditions': ['Diabetes'],
        'allergies': ['Shellfish'],
        'preferences': ['Low Sodium'],
      },
    });
    expect(u.firstName, 'Juan Dela');
    expect(u.lastName, 'Cruz');
    expect(u.age, 18);
    expect(u.health.allergies, ['Shellfish']);

    final plan = WeekPlan.fromJson({
      'weekStart': '2026-11-23',
      'items': [
        {
          'id': 3,
          'day': 0,
          'mealType': 'lunch',
          'isEaten': false,
          'recipe': {
            'id': 5,
            'name': 'Lechon',
            'image': 'lechon.jpg',
            'calories': 2420,
            'prepMinutes': 90,
            'nutrition': {'calories': 2420, 'protein_g': 270, 'sodium_mg': 3200},
          },
          'warnings': [
            {'type': 'condition', 'text': 'High in sodium for Hypertension (160% of daily value)'},
          ],
        },
      ],
      'added': 27,
      'excluded': [
        {
          'id': 5,
          'name': 'Lechon',
          'warnings': [
            {'type': 'condition', 'text': 'High in sodium'},
          ],
        },
      ],
      'empty': [],
    });
    expect(plan.items.single.recipe.protein, 270);
    expect(plan.items.single.recipe.isFlagged, isTrue);
    expect(plan.added, 27);
    expect(plan.excluded.single.reasons, ['High in sodium']);
  });
}
