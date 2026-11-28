import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:healthcook/core/api_client.dart';
import 'package:healthcook/core/week.dart';
import 'package:healthcook/models/meal_plan.dart';
import 'package:healthcook/services/demo_api.dart';
import 'package:healthcook/services/dummy_data.dart';
import 'package:healthcook/services/healthcook_api.dart';
import 'package:healthcook/services/meal_plan_store.dart';

/// The demo data, but a week's answer can be held back (a slow network) and adding can fail.
class _ControlledApi extends DemoApi {
  final Map<String, Completer<void>> hold = {};
  bool failAdd = false;
  final List<String> calls = [];

  @override
  Future<WeekPlan> mealPlan(String weekStart) async {
    await hold[weekStart]?.future;
    return super.mealPlan(weekStart);
  }

  @override
  Future<List<String>> addPlanItem(String weekStart, int day, String mealType, int recipeId) async {
    calls.add('add $recipeId');
    if (failAdd) throw const ApiException('Cannot reach the HealthCook server.');
    return super.addPlanItem(weekStart, day, mealType, recipeId);
  }

  @override
  Future<void> removePlanItem(int itemId) {
    calls.add('remove');
    return super.removePlanItem(itemId);
  }
}

void main() {
  // Weeks far from today, so the demo's sample meals for this week are not in them.
  const weekA = '2030-01-07', weekB = '2030-01-14';
  late _ControlledApi api;
  final store = MealPlanStore.instance;

  setUp(() {
    api = _ControlledApi();
    HealthCookApi.instance = api;
    store.clear();
  });

  test('mondayOf: any day -> the Monday of its week', () {
    expect(mondayOf(DateTime(2026, 11, 29)), '2026-11-23'); // Sunday
    expect(mondayOf(DateTime(2026, 11, 23)), '2026-11-23'); // Monday
    expect(mondayOf(DateTime(2026, 12, 2)), '2026-11-30'); // Wednesday
    expect(mondayOf(DateTime(2027, 1, 1, 23, 59)), '2026-12-28'); // across the new year
  });

  test('a slow answer for the old week does not replace the new week', () async {
    await api.addPlanItem(weekA, 0, 'lunch', DummyData.recipes.first.id);
    api.hold[weekA] = Completer();

    final slowA = store.load(DateTime.parse(weekA));
    await store.load(DateTime.parse(weekB)); // the user moved on to the next week
    api.hold[weekA]!.complete();
    await slowA; // week A's answer arrives late

    expect(store.weekStart, weekB);
    expect(store.itemFor(0, 'lunch'), isNull);
    expect(store.loading, isFalse);
  });

  test('changing a meal: if adding fails, the old meal stays', () async {
    final first = DummyData.recipes[0], second = DummyData.recipes[1];
    await store.load(DateTime.parse(weekA));
    await store.set(0, 'dinner', first);
    expect(store.recipeFor(0, 'dinner')!.id, first.id);

    api.failAdd = true;
    await expectLater(store.set(0, 'dinner', second), throwsA(isA<ApiException>()));
    expect(store.recipeFor(0, 'dinner')!.id, first.id);
    expect(api.calls.where((c) => c == 'remove'), isEmpty); // the old meal was not removed

    api.failAdd = false;
    await store.set(0, 'dinner', second);
    expect(store.recipeFor(0, 'dinner')!.id, second.id);
    final saved = (await api.mealPlan(weekA)).items.where((i) => i.day == 0 && i.mealType == 'dinner');
    expect(saved, hasLength(1)); // replaced, not added twice
  });
}
