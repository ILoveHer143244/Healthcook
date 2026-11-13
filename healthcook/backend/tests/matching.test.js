const test = require('node:test');
const assert = require('node:assert');
const { matchRecipes } = require('../src/services/rules/matching.service');
const { computeLabels } = require('../src/services/rules/nutritionLabels.service');
const { buildShoppingList } = require('../src/services/rules/shoppingList.service');

const recipes = [
  { id: 1, name: 'Adobo', ingredients: ['chicken thigh', 'soy sauce', 'vinegar', 'garlic', 'bay leaf'] },
  { id: 2, name: 'Ginisang Sitaw', ingredients: ['sitaw', 'garlic', 'onion', 'tomato', 'salt'] },
  { id: 3, name: 'Tinola', ingredients: ['chicken whole', 'ginger', 'onion', 'sayote', 'malunggay leaves'] },
];

test('ranks the recipe with the most matches first', () => {
  const r = matchRecipes(['sitaw', 'garlic', 'onion', 'tomato'], recipes);
  assert.strictEqual(r[0].name, 'Ginisang Sitaw');
  assert.strictEqual(r[0].score, 1); // salt is a staple, so it is ignored
});

test('lists missing ingredients', () => {
  const r = matchRecipes(['garlic'], recipes);
  const adobo = r.find((x) => x.recipeId === 1);
  assert.ok(adobo.missing.includes('vinegar'));
});

test('understands Filipino names', () => {
  const r = matchRecipes(['sibuyas', 'kamatis', 'bawang', 'sitaw'], recipes);
  assert.strictEqual(r[0].recipeId, 2);
});

test('recipes with no matches are not returned', () => {
  assert.strictEqual(matchRecipes(['durian'], recipes).length, 0);
});

test('Codex-style labels', () => {
  const l = computeLabels({ sodium_mg: 90, saturated_fat_g: 0.5, sugar_g: 2 });
  assert.deepStrictEqual(l, ['Low-Sodium', 'Low-Sugar', 'Heart-Friendly']);
  assert.deepStrictEqual(computeLabels({ sodium_mg: 1200, saturated_fat_g: 9, sugar_g: 30 }), []);
});

test('shopping list merges duplicates', () => {
  const list = buildShoppingList([
    { ingredient: 'Onion', amount: 1, unit: 'pc' },
    { ingredient: 'onion', amount: 2, unit: 'pc' },
  ]);
  assert.strictEqual(list.length, 1);
  assert.strictEqual(list[0].amount, 3);
});
