// Keeps database/seed/ consistent: every recipe ingredient exists, allergens and rules are valid.
const test = require('node:test');
const assert = require('node:assert');
const { loadSeed } = require('../scripts/seedData');

test('the seed files have no problems', () => {
  const seed = loadSeed();
  assert.deepStrictEqual(seed.errors, []);
  assert.ok(seed.ingredients.length >= 124); // every YOLO class + the recipe extras
  assert.strictEqual(seed.recipes.length, 9);
});

test('allergen tags on common Filipino ingredients', () => {
  const byName = new Map(loadSeed().ingredients.map((i) => [i.name, i]));
  assert.deepStrictEqual(byName.get('bagoong alamang (shrimp paste)').allergens, ['crustacean']);
  assert.deepStrictEqual(byName.get('soy sauce (toyo)').allergens, ['soy', 'wheat/gluten']);
  assert.deepStrictEqual(byName.get('egg').allergens, ['egg']);
  assert.strictEqual(byName.get('pork belly (liempo)').animal_source, 'meat');
});

test('computed labels are added to the recipes', () => {
  const lechon = loadSeed().recipes.find((r) => r.name === 'Lechon');
  assert.ok(lechon.labels.includes('High Protein')); // hand-written
  assert.ok(lechon.labels.includes('Low-Sugar')); // computed: 0 g sugar
  assert.ok(!lechon.labels.includes('Low-Sodium'));
});

test('every row of the nutrition table reaches an ingredient (except water and "zero")', () => {
  const fs = require('fs');
  const path = require('path');
  const { parseCsv } = require('../src/utils/csv');
  const dir = path.join(__dirname, '..', '..', 'database', 'seed');
  const keys = parseCsv(fs.readFileSync(path.join(dir, 'ingredient_nutrition_per_100g.csv'), 'utf8')).map((r) => r.ingredient);
  const used = new Set(parseCsv(fs.readFileSync(path.join(dir, 'ingredient_nutrition_map.csv'), 'utf8')).map((r) => r.nutrition_key));
  assert.deepStrictEqual(keys.filter((k) => !used.has(k)), ['water', 'zero']);

  const byName = new Map(loadSeed().ingredients.map((i) => [i.name, i]));
  const pechay = byName.get('pechay');
  assert.match(pechay.description, /pechay/);
  assert.strictEqual(typeof pechay.nutrition.calories, 'number');
  assert.deepStrictEqual(byName.get('peanuts (mani)').allergens, ['peanut']); // a new ingredient from the table
  assert.strictEqual(byName.get('tilapia').description, null); // not in the table yet
});
