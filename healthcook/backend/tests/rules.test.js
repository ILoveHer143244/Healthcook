// The new rule pieces on their own: vocabulary, ingredient names, diet preferences, condition rules,
// meal planner, labels, plus the small helpers.
const test = require('node:test');
const assert = require('node:assert');
const vocab = require('../src/services/rules/vocabulary.service');
const { aliasesOf, buildAliasIndex, resolveIngredients } = require('../src/services/rules/ingredientNames.service');
const { checkPreferences, conflictText } = require('../src/services/rules/dietaryPreferences.service');
const { conditionFlags, rulesFromRows } = require('../src/services/rules/conditionFlags.service');
const { highNutrients } = require('../src/services/rules/nutritionLabels.service');
const { generatePlan, mealTypesFor } = require('../src/services/rules/mealPlanner.service');
const { recipeWarnings } = require('../src/services/rules/safety.service');
const { parseCsv } = require('../src/utils/csv');
const { mondayOf, parseWeekStart } = require('../src/utils/week');

test('app words <-> database codes', () => {
  assert.deepStrictEqual(vocab.allergyCodes(['Shellfish', 'wheat (gluten)', 'None']).codes, ['crustacean', 'mollusc', 'wheat/gluten']);
  assert.deepStrictEqual(vocab.allergyCodes(['Chocolate']).unknown, ['Chocolate']);
  assert.deepStrictEqual(vocab.preferenceCodes(['Low Sodium', 'ovo vegetarian', 'halal']).codes, ['low_sodium', 'ovo_vegetarian', 'halal']);
  assert.deepStrictEqual(vocab.allergyOptions(['mollusc', 'tree nut']), ['Shellfish', 'Tree nuts']);
  assert.deepStrictEqual(vocab.preferenceOptions(['low_carb']), ['Low Carb']);
  assert.deepStrictEqual(vocab.conditionNames(['Diabetes', 'None', 'diabetes ']).names, ['Diabetes']);
  assert.deepStrictEqual(vocab.conditionNames(['Kidney disease', 'Flu', { x: 1 }]), { names: ['Kidney disease'], unknown: ['Flu', { x: 1 }] });
});

test('ingredient names: aliases, Filipino names and plurals', () => {
  assert.deepStrictEqual(aliasesOf('ampalaya (bitter gourd)'), ['ampalaya (bitter gourd)', 'ampalaya', 'bitter gourd']);
  assert.deepStrictEqual(aliasesOf('green onion / scallion'), ['green onion / scallion', 'green onion', 'scallion']);
  const index = buildAliasIndex(['ampalaya (bitter gourd)', 'egg', 'tomato', 'onion', 'sitaw (string beans)', 'oats / oatmeal']);
  const r = resolveIngredients(['Ampalaya', 'bitter melon', 'Eggs', 'kamatis', 'Sibuyas', 'string beans', 'Oatmeal', 'xyz'], index);
  assert.deepStrictEqual(r.names, ['ampalaya (bitter gourd)', 'egg', 'tomato', 'onion', 'sitaw (string beans)', 'oats / oatmeal']);
  assert.deepStrictEqual(r.unknown, ['xyz']);
});

test('diet preferences beyond vegetarian/vegan', () => {
  const fish = [{ name: 'tilapia', animal_source: 'seafood' }];
  const pork = [{ name: 'pork belly (liempo)', animal_source: 'meat' }];
  const egg = [{ name: 'egg', animal_source: 'egg', allergens: ['egg'] }];
  const milk = [{ name: 'milk', animal_source: 'dairy', allergens: ['milk'] }];
  assert.strictEqual(checkPreferences(['pescatarian'], fish).ok, true);
  assert.strictEqual(checkPreferences(['pescatarian'], pork).ok, false);
  assert.strictEqual(checkPreferences(['lacto_vegetarian'], milk).ok, true);
  assert.strictEqual(checkPreferences(['lacto_vegetarian'], egg).ok, false);
  assert.strictEqual(checkPreferences(['ovo_vegetarian'], egg).ok, true);
  assert.strictEqual(checkPreferences(['ovo_vegetarian'], milk).ok, false);
  assert.strictEqual(checkPreferences(['halal'], pork).ok, false);
  assert.strictEqual(checkPreferences(['halal'], [{ name: 'graham crackers' }]).ok, true); // "ham" is a whole word only

  const salty = checkPreferences(['low_sodium'], [], { sodium_mg: 900 });
  assert.strictEqual(salty.ok, false);
  assert.strictEqual(conflictText(salty.conflicts[0]), 'High in sodium for a Low Sodium diet (45% of daily value)');
  assert.strictEqual(checkPreferences(['low_carb'], [], { carbs_g: 20 }).ok, true);
  assert.strictEqual(checkPreferences(['low_fat'], [], {}).ok, true); // no data -> no claim either way
});

test('condition rules come from the database rows', () => {
  const rules = rulesFromRows([
    { condition: 'Hypertension', nutrient: 'sodium', max_percent_dv: 25 },
    { condition: 'Gout', nutrient: 'purine', max_percent_dv: 10 }, // unknown nutrient is ignored
  ]);
  assert.deepStrictEqual(rules, { Hypertension: [{ nutrient: 'sodium_mg', maxPercentDV: 25 }] });
  assert.strictEqual(conditionFlags(['Hypertension'], { sodium_mg: 450 }, rules).length, 0); // 22.5% < 25%
  assert.strictEqual(conditionFlags(['Hypertension'], { sodium_mg: 600 }, rules).length, 1); // 30%
  assert.strictEqual(conditionFlags(['Hypertension'], {}, rules).length, 0); // no data
  assert.strictEqual(conditionFlags(['Gout'], { sodium_mg: 5000 }, rules).length, 0); // no rule yet
});

test('"High in" information (Codex >= 20% DV)', () => {
  assert.deepStrictEqual(highNutrients({ sodium_mg: 3200, sugar_g: 0, saturated_fat_g: 55 }), ['High in sodium', 'High in saturated fat']);
  assert.deepStrictEqual(highNutrients({ sodium_mg: 300 }), []);
});

test('safety: every kind of warning in one list', () => {
  const recipe = {
    ingredients: [{ name: 'shrimp', animal_source: 'seafood', allergens: ['crustacean'] }],
    nutrition: { sodium_mg: 1200 },
  };
  const w = recipeWarnings(recipe, { allergens: ['crustacean'], preferences: ['vegetarian'], conditions: ['Hypertension'] });
  assert.deepStrictEqual(w.map((x) => x.type), ['allergen', 'preference', 'condition']);
  assert.deepStrictEqual(recipeWarnings(recipe, {}), []);
});

test('meal planner: safe recipes only, right meals, no repeat within a day', () => {
  const r = (id, category, sodium = 100) => ({ id, name: `R${id}`, category, ingredients: [], nutrition: { sodium_mg: sodium } });
  const recipes = [r(1, 'breakfast'), r(2, 'breakfast'), r(3, 'main dish'), r(4, 'main dish'), r(5, 'main dish', 2000)];
  const plan = generatePlan({ recipes, profile: { conditions: ['Hypertension'] } });

  assert.deepStrictEqual(plan.excluded.map((e) => e.id), [5]);
  assert.strictEqual(plan.items.length, 28);
  assert.ok(!plan.items.some((i) => i.recipeId === 5));
  for (const i of plan.items) {
    const fits = mealTypesFor(recipes.find((x) => x.id === i.recipeId).category);
    assert.ok(fits.includes(i.mealType), `${i.mealType} got a ${fits}`);
  }
  for (let day = 0; day < 7; day++) {
    const ids = plan.items.filter((i) => i.day === day).map((i) => i.recipeId);
    assert.strictEqual(new Set(ids).size, ids.length, `day ${day} repeats a recipe`);
  }
});

test('meal planner: keeps filled slots, leaves a slot empty rather than use a flagged recipe', () => {
  const recipes = [{ id: 1, name: 'Salty', category: 'main dish', ingredients: [], nutrition: { sodium_mg: 2000 } }];
  const plan = generatePlan({
    recipes,
    profile: { conditions: ['Hypertension'] },
    existing: [{ day: 0, mealType: 'lunch', recipeId: 1 }],
  });
  assert.strictEqual(plan.items.length, 0);
  assert.strictEqual(plan.empty.length, 27); // every slot except the one the user filled
});

test('csv: quoted values with commas', () => {
  const rows = parseCsv('name,category\r\n"canton (egg noodle, dried)",noodles\nsalt,spices\n');
  assert.deepStrictEqual(rows, [
    { name: 'canton (egg noodle, dried)', category: 'noodles' },
    { name: 'salt', category: 'spices' },
  ]);
});

test('week: any date -> its Monday', () => {
  assert.strictEqual(mondayOf(new Date(2026, 10, 29)), '2026-11-23'); // Sunday
  assert.strictEqual(mondayOf(new Date(2026, 10, 23)), '2026-11-23'); // Monday
  assert.strictEqual(parseWeekStart('2026-11-25'), '2026-11-23');
  assert.strictEqual(parseWeekStart('2026-02-31'), null);
  assert.strictEqual(parseWeekStart('next week'), null);
});
