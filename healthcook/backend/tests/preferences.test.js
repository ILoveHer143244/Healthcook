const test = require('node:test');
const assert = require('node:assert');
const { checkPreferences } = require('../src/services/rules/dietaryPreferences.service');

const adobo = [
  { name: 'pork belly', animal_source: 'meat', allergens: [] },
  { name: 'soy sauce', animal_source: 'none', allergens: ['soy', 'wheat/gluten'] },
  { name: 'garlic', animal_source: 'none', allergens: [] },
];

test('vegetarian rejects meat', () => {
  const r = checkPreferences(['vegetarian'], adobo);
  assert.strictEqual(r.ok, false);
  assert.deepStrictEqual(r.conflicts[0].ingredients, ['pork belly']);
});

test('gluten-free rejects wheat/gluten ingredients', () => {
  const r = checkPreferences(['gluten_free'], adobo);
  assert.deepStrictEqual(r.conflicts[0].ingredients, ['soy sauce']);
});

test('vegan rejects egg and dairy', () => {
  const r = checkPreferences(['vegan'], [
    { name: 'egg', animal_source: 'egg' },
    { name: 'milk', animal_source: 'dairy' },
    { name: 'ampalaya', animal_source: 'none' },
  ]);
  assert.deepStrictEqual(r.conflicts[0].ingredients, ['egg', 'milk']);
});

test('dairy-free accepts a recipe without milk', () => {
  assert.strictEqual(checkPreferences(['dairy_free'], adobo).ok, true);
});

test('no preferences means everything is fine', () => {
  assert.strictEqual(checkPreferences([], adobo).ok, true);
});
