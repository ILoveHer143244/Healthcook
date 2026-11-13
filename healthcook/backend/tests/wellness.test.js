const test = require('node:test');
const assert = require('node:assert');
const { organsForLabels } = require('../src/services/rules/wellnessLinks.service');
const { conditionFlags } = require('../src/services/rules/conditionFlags.service');
const { allergenWarnings } = require('../src/services/rules/allergenCheck.service');

const map = { Heart: ['Low-Sodium', 'Heart-Friendly'], Liver: ['Low-Sugar'], Kidneys: ['Low-Sodium'] };

test('links a Low-Sodium recipe to Heart and Kidneys', () => {
  assert.deepStrictEqual(organsForLabels(['Low-Sodium'], map), ['Heart', 'Kidneys']);
});

test('no labels means no organ links', () => {
  assert.deepStrictEqual(organsForLabels([], map), []);
});

test('flags a high-sodium recipe for hypertension', () => {
  const flags = conditionFlags(['Hypertension'], { sodium_mg: 1500, sugar_g: 1, saturated_fat_g: 1 });
  assert.strictEqual(flags.length, 1);
  assert.strictEqual(flags[0].message, 'May not be suitable');
});

test('does not flag when under the limit', () => {
  assert.deepStrictEqual(conditionFlags(['Hypertension'], { sodium_mg: 100, sugar_g: 1, saturated_fat_g: 1 }), []);
});

test('allergy warning names the ingredient', () => {
  const w = allergenWarnings(['Shellfish', 'milk'], [
    { name: 'shrimp paste', allergens: ['shellfish'] },
    { name: 'onion', allergens: [] },
  ]);
  assert.strictEqual(w.length, 1);
  assert.strictEqual(w[0].ingredient, 'shrimp paste');
});
