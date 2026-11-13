const test = require('node:test');
const assert = require('node:assert');
const { recommend } = require('../src/services/recommendation.service');
const { createMlClient } = require('../src/services/ml/mlClient.service');

const low = { sodium_mg: 100, sugar_g: 2, saturated_fat_g: 1 };
const recipes = [
  { id: 1, name: 'Ginisang Sitaw', ingredients: [{ name: 'sitaw' }, { name: 'garlic' }, { name: 'onion' }], nutrition: low, labels: ['Low-Sodium'] },
  { id: 2, name: 'Ginataang Hipon', ingredients: [{ name: 'shrimp', allergens: ['crustacean'] }, { name: 'garlic' }, { name: 'onion' }], nutrition: low },
  { id: 3, name: 'Adobo', ingredients: [{ name: 'pork belly', animal_source: 'meat' }, { name: 'garlic' }, { name: 'onion' }], nutrition: { sodium_mg: 1500, sugar_g: 3, saturated_fat_g: 5 } },
  { id: 4, name: 'Tortang Talong', ingredients: [{ name: 'eggplant' }, { name: 'egg', animal_source: 'egg' }, { name: 'onion' }], nutrition: low },
  { id: 5, name: 'Pinakbet', ingredients: [{ name: 'ampalaya' }, { name: 'okra' }, { name: 'onion' }], nutrition: low },
];
const mine = ['garlic', 'onion', 'sitaw', 'eggplant', 'egg', 'okra'];

test('allergy recipe is flagged and never sent to the model', async () => {
  let sent = [];
  const ranker = async (u, c) => { sent = c.map((x) => x.id); return c.map((x) => ({ id: x.id, score: 1 })); };
  const r = await recommend({ userIngredients: mine, recipes, profile: { allergens: ['crustacean'] }, ranker });
  assert.ok(r.flagged.some((f) => f.id === 2 && f.warnings[0].type === 'allergen'));
  assert.ok(!sent.includes(2));
  assert.ok(!r.recommended.some((x) => x.id === 2));
});

test('the model order is used for the safe recipes', async () => {
  const ranker = async (u, c) => [...c].reverse().map((x, i) => ({ id: x.id, score: 1 - i * 0.1 }));
  const rule = await recommend({ userIngredients: mine, recipes, profile: {} });          // no model
  const ml = await recommend({ userIngredients: mine, recipes, profile: {}, ranker });
  assert.strictEqual(ml.mlUsed, true);
  assert.deepStrictEqual(ml.recommended.map((x) => x.id), rule.recommended.map((x) => x.id).reverse());
});

test('the model cannot bring back a flagged recipe or invent one', async () => {
  const ranker = async () => [{ id: 2, score: 1 }, { id: 999, score: 0.9 }, { id: 1, score: 0.8 }];
  const r = await recommend({ userIngredients: mine, recipes, profile: { allergens: ['crustacean'] }, ranker });
  const ids = r.recommended.map((x) => x.id);
  assert.ok(!ids.includes(2));
  assert.ok(!ids.includes(999));
  assert.strictEqual(ids[0], 1);
});

test('if the model fails, the rule order (match %) is used', async () => {
  const ranker = async () => { throw new Error('ML service down'); };
  const r = await recommend({ userIngredients: mine, recipes, profile: {}, ranker });
  assert.strictEqual(r.mlUsed, false);
  const pct = r.recommended.map((x) => x.matchPercent);
  assert.deepStrictEqual(pct, [...pct].sort((a, b) => b - a));
});

test('condition limit flags a high-sodium recipe', async () => {
  const r = await recommend({ userIngredients: mine, recipes, profile: { conditions: ['Hypertension'] } });
  const adobo = r.flagged.find((x) => x.id === 3);
  assert.ok(adobo && adobo.warnings.some((w) => w.type === 'condition'));
});

test('vegetarian preference flags meat', async () => {
  const r = await recommend({ userIngredients: mine, recipes, profile: { preferences: ['vegetarian'] } });
  assert.ok(r.flagged.some((x) => x.id === 3 && x.warnings.some((w) => w.type === 'preference')));
});

test('ML client posts to the right URL and returns the ranking', async () => {
  const calls = [];
  const http = { post: async (url, body) => { calls.push([url, body]); return { data: { ranking: [{ id: 1, score: 0.9 }] } }; } };
  const ml = createMlClient(http, 'http://ml:5000');
  const ranking = await ml.rank(['onion'], [{ id: 1, ingredients: ['onion'] }]);
  assert.deepStrictEqual(ranking, [{ id: 1, score: 0.9 }]);
  assert.strictEqual(calls[0][0], 'http://ml:5000/rank');
  assert.deepStrictEqual(calls[0][1].userIngredients, ['onion']);
});
