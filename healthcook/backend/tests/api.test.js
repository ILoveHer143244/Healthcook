// The API end to end (register -> health profile -> match / library / detail / meal plan), with a fake database
// filled from database/seed/. Shows that every feature applies the user's rules.
const test = require('node:test');
const assert = require('node:assert');
const createApp = require('../src/app');
const { createFakeRepos } = require('./fakeRepos');

process.env.JWT_SECRET = process.env.JWT_SECRET || 'test-secret';

async function startServer(options = {}) {
  const repos = createFakeRepos();
  const app = createApp({ repos, ranker: null, ...options });
  const server = await new Promise((resolve) => {
    const s = app.listen(0, () => resolve(s));
  });
  const base = `http://127.0.0.1:${server.address().port}/api`;
  let token = null;
  const call = async (method, path, body) => {
    const res = await fetch(base + path, {
      method,
      headers: { 'Content-Type': 'application/json', ...(token ? { Authorization: `Bearer ${token}` } : {}) },
      body: body === undefined ? undefined : JSON.stringify(body),
    });
    const text = await res.text();
    return { status: res.status, body: text ? JSON.parse(text) : null };
  };
  const signUp = async (health) => {
    const r = await call('POST', '/auth/register', {
      firstName: 'Cris',
      lastName: 'Banquil',
      email: `cris${Math.random()}@email.com`,
      password: 'secret123',
      healthConsent: true,
    });
    token = r.body.token;
    if (health) await call('PUT', '/profile/health', health);
    return r;
  };
  // A request that is not JSON (e.g. a photo upload), still logged in.
  const raw = (method, path, init = {}) =>
    fetch(base + path, { method, ...init, headers: { ...(init.headers || {}), ...(token ? { Authorization: `Bearer ${token}` } : {}) } });
  return { call, raw, signUp, repos, setToken: (t) => (token = t), close: () => server.close() };
}

const SCAN = ['Ampalaya', 'Egg', 'Tomato', 'Onion', 'Garlic']; // the app's sample scan

test('register, log in, wrong password', async (t) => {
  const api = await startServer();
  t.after(api.close);

  const reg = await api.call('POST', '/auth/register', {
    fullName: 'Mia Santos', email: 'Mia.Santos@email.com', password: 'secret123', healthConsent: true,
  });
  assert.strictEqual(reg.status, 201);
  assert.ok(reg.body.token);

  const dup = await api.call('POST', '/auth/register', { fullName: 'Mia', email: 'mia.santos@email.com', password: 'secret123' });
  assert.strictEqual(dup.status, 409);

  const short = await api.call('POST', '/auth/register', { fullName: 'A', email: 'a@b.co', password: '123' });
  assert.strictEqual(short.status, 400);

  // Values that do not fit the users table are refused (MySQL 8 would answer 500, XAMPP would cut them).
  const ok = { fullName: 'A', email: 'a@b.co', password: 'secret123' };
  for (const bad of [
    { birthYear: 99999 },
    { birthYear: 'abc' },
    { sex: 'x'.repeat(21) },
    { fullName: 'x'.repeat(121) },
    { password: 'p'.repeat(73) },
  ]) {
    const r = await api.call('POST', '/auth/register', { ...ok, ...bad });
    assert.strictEqual(r.status, 400, JSON.stringify(bad));
  }

  const login = await api.call('POST', '/auth/login', { email: 'mia.santos@email.com', password: 'secret123' });
  assert.strictEqual(login.status, 200);
  assert.strictEqual(login.body.role, 'user');
  assert.strictEqual(login.body.mustChangePassword, false);

  const bad = await api.call('POST', '/auth/login', { email: 'mia.santos@email.com', password: 'nope' });
  assert.strictEqual(bad.status, 401);
  assert.deepStrictEqual(
    api.repos._state.logs.map((l) => l.level),
    ['info', 'success', 'warning'] // registered, logged in, failed login (Admin Logs page)
  );
});

test('routes need a login', async (t) => {
  const api = await startServer();
  t.after(api.close);
  assert.strictEqual((await api.call('GET', '/recipes')).status, 401);
  assert.strictEqual((await api.call('POST', '/recipes/match', { ingredients: SCAN })).status, 401);
});

test('health profile uses the app words and needs consent', async (t) => {
  const api = await startServer();
  t.after(api.close);

  await api.call('POST', '/auth/register', { fullName: 'No Consent', email: 'nc@email.com', password: 'secret123' })
    .then((r) => api.setToken(r.body.token));
  const blocked = await api.call('PUT', '/profile/health', { conditions: ['Diabetes'] });
  assert.strictEqual(blocked.status, 403);

  await api.call('POST', '/profile/consent', { granted: true });
  const saved = await api.call('PUT', '/profile/health', {
    conditions: ['Diabetes', 'None'],
    allergies: ['Shellfish', 'Peanuts'],
    preferences: ['Low Sodium'],
  });
  assert.strictEqual(saved.status, 200);
  assert.deepStrictEqual(saved.body.health, {
    conditions: ['Diabetes'],
    allergies: ['Shellfish', 'Peanuts'],
    preferences: ['Low Sodium'],
  });
  // Stored as database codes:
  assert.deepStrictEqual(api.repos._state.health.get(1).allergens.sort(), ['crustacean', 'mollusc', 'peanut']);

  const unknown = await api.call('PUT', '/profile/health', { allergies: ['Chocolate'] });
  assert.strictEqual(unknown.status, 400);
  // An unknown condition is refused too, and nothing else changes.
  const flu = await api.call('PUT', '/profile/health', { conditions: ['Hypertension', 'Flu'] });
  assert.strictEqual(flu.status, 400);
  assert.deepStrictEqual(api.repos._state.health.get(1).conditions, ['Diabetes']);
  assert.strictEqual((await api.call('POST', '/profile/consent', { granted: true, purpose: { a: 1 } })).status, 400);

  const me = await api.call('GET', '/profile');
  assert.strictEqual(me.body.fullName, 'No Consent');
  assert.strictEqual(me.body.healthConsent, true);

  // Personal info (Profile > Personal > Save Changes)
  const upd = await api.call('PUT', '/profile', { fullName: 'Juan Dela Cruz', birthYear: 2008, sex: 'Male' });
  assert.strictEqual(upd.status, 200);
  assert.strictEqual(upd.body.fullName, 'Juan Dela Cruz');
  assert.strictEqual(upd.body.birthYear, 2008);
  assert.strictEqual((await api.call('PUT', '/profile', { birthYear: 1800 })).status, 400);
  await api.call('POST', '/auth/register', { fullName: 'Other', email: 'taken@email.com', password: 'secret123' });
  assert.strictEqual((await api.call('PUT', '/profile', { email: 'taken@email.com' })).status, 409);
});

test('profile photo: upload from the album, show it, replace it', async (t) => {
  const api = await startServer();
  t.after(api.close);
  await api.signUp();
  assert.strictEqual((await api.call('GET', '/profile')).body.photoVersion, null);
  assert.strictEqual((await api.raw('GET', '/profile/photo')).status, 404);

  const png = Buffer.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a, 1, 2, 3, 4]);
  const send = (bytes, name = 'me.png') => {
    const form = new FormData();
    form.append('photo', new Blob([bytes]), name);
    return api.raw('PUT', '/profile/photo', { body: form });
  };

  const first = await send(png);
  assert.strictEqual(first.status, 200);
  assert.strictEqual((await first.json()).photoVersion, 1);
  const got = await api.raw('GET', '/profile/photo');
  assert.strictEqual(got.status, 200);
  assert.strictEqual(got.headers.get('content-type'), 'image/png'); // from the bytes, not the file name
  assert.deepStrictEqual(Buffer.from(await got.arrayBuffer()), png);

  const jpg = Buffer.from([0xff, 0xd8, 0xff, 0xe0, 0, 0x10]);
  assert.strictEqual((await (await send(jpg, 'photo.png')).json()).photoVersion, 2);
  assert.strictEqual((await api.raw('GET', '/profile/photo')).headers.get('content-type'), 'image/jpeg');

  // Not a picture, too big, or nothing sent: refused, the old photo stays.
  assert.strictEqual((await send(Buffer.from('<script>alert(1)</script>'), 'x.jpg')).status, 400);
  assert.strictEqual((await send(Buffer.alloc(2 * 1024 * 1024 + 1, 0xff))).status, 413);
  assert.strictEqual((await api.raw('PUT', '/profile/photo')).status, 400);
  assert.strictEqual((await api.call('GET', '/profile')).body.photoVersion, 2);

  // Only the owner sees it.
  api.setToken(null);
  assert.strictEqual((await api.raw('GET', '/profile/photo')).status, 401);
  await api.signUp();
  assert.strictEqual((await api.raw('GET', '/profile/photo')).status, 404);
});

test('profile photo: remove it', async (t) => {
  const api = await startServer();
  t.after(api.close);
  await api.signUp();
  const form = new FormData();
  form.append('photo', new Blob([Buffer.from([0xff, 0xd8, 0xff, 0xdb])]), 'me.jpg');
  await api.raw('PUT', '/profile/photo', { body: form });
  const removed = await api.raw('DELETE', '/profile/photo');
  assert.strictEqual(removed.status, 200);
  assert.strictEqual((await removed.json()).photoVersion, null);
  assert.strictEqual((await api.raw('GET', '/profile/photo')).status, 404);
});

test('scan match: the sample scan finds the ampalaya recipes at 100%', async (t) => {
  const api = await startServer();
  t.after(api.close);
  await api.signUp();

  const r = await api.call('POST', '/recipes/match', { ingredients: [...SCAN, 'unicorn'] });
  assert.strictEqual(r.status, 200);
  assert.deepStrictEqual(r.body.unknownIngredients, ['unicorn']);
  assert.ok(r.body.ingredients.includes('ampalaya (bitter gourd)')); // "Ampalaya" -> database name
  const top = r.body.recommended.slice(0, 2).map((x) => [x.name, x.matchPercent]);
  assert.deepStrictEqual(top.sort(), [['Ampalaya with Eggs', 100], ['Bitter Melon Scramble', 100]]);
  // Cards have what the app needs.
  const card = r.body.recommended[0];
  for (const k of ['image', 'prepMinutes', 'difficulty', 'nutrition', 'labels', 'missing', 'warnings']) assert.ok(k in card, k);
  assert.strictEqual(r.body.mlUsed, false); // no ML in tests -> match % order
});

test('scan match: the same scan is flagged differently for each user', async (t) => {
  const api = await startServer();
  t.after(api.close);

  // Egg allergy: both ampalaya-and-egg dishes move to "flagged" with the reason.
  await api.signUp({ allergies: ['Eggs'] });
  const eggs = await api.call('POST', '/recipes/match', { ingredients: SCAN });
  const flaggedNames = eggs.body.flagged.map((x) => x.name);
  assert.ok(flaggedNames.includes('Bitter Melon Scramble'));
  assert.ok(flaggedNames.includes('Ampalaya with Eggs'));
  assert.match(eggs.body.flagged[0].warnings[0].text, /Contains egg \(egg\)/);
  assert.ok(!eggs.body.recommended.some((x) => flaggedNames.includes(x.name)));

  // Hypertension: Lechon (3200 mg sodium) is flagged, the ampalaya dishes are fine.
  await api.signUp({ conditions: ['Hypertension'] });
  const hyp = await api.call('POST', '/recipes/match', { ingredients: SCAN });
  const lechon = hyp.body.flagged.find((x) => x.name === 'Lechon');
  assert.ok(lechon);
  assert.match(lechon.warnings[0].text, /High in sodium for Hypertension \(160% of daily value\)/);
  assert.ok(hyp.body.recommended.some((x) => x.name === 'Bitter Melon Scramble'));

  // Halal: pork is flagged.
  await api.signUp({ preferences: ['Halal'] });
  const halal = await api.call('POST', '/recipes/match', { ingredients: SCAN });
  assert.ok(halal.body.flagged.some((x) => x.name === 'Lechon' && /Not Halal: pork belly/.test(x.warnings[0].text)));
});

test('scan match: the ML order is used for safe recipes, flagged ones are never sent to it', async (t) => {
  let sent = [];
  const ranker = async (have, candidates) => {
    sent = candidates.map((c) => c.name);
    return [...candidates].reverse().map((c, i) => ({ id: c.id, score: 1 - i / 10 }));
  };
  const api = await startServer({ ranker });
  t.after(api.close);
  await api.signUp({ conditions: ['Hypertension'] });
  const r = await api.call('POST', '/recipes/match', { ingredients: SCAN });
  assert.strictEqual(r.body.mlUsed, true);
  assert.ok(!sent.includes('Lechon'));
  assert.deepStrictEqual(r.body.recommended.map((x) => x.name), [...sent].reverse());
});

test('Recipe Library: flags and filters for this user', async (t) => {
  const api = await startServer();
  t.after(api.close);
  await api.signUp({ conditions: ['Diabetes'] });

  const all = await api.call('GET', '/recipes');
  assert.strictEqual(all.body.count, 9);
  const flagged = all.body.recipes.filter((r) => r.isFlagged).map((r) => r.name).sort();
  // Sugar over 20% of 50 g per serving:
  assert.deepStrictEqual(flagged, ['Berry Protein Smoothie Bowl', 'Overnight Oats with Mango']);

  const safe = await api.call('GET', '/recipes?safeOnly=true');
  assert.strictEqual(safe.body.count, 7);
  const breakfast = await api.call('GET', '/recipes?category=breakfast');
  assert.strictEqual(breakfast.body.count, 3);
  const search = await api.call('GET', '/recipes?q=ampalaya');
  assert.strictEqual(search.body.count, 2);
  const lowSodium = await api.call('GET', '/recipes?label=Low-Sodium');
  assert.strictEqual(lowSodium.body.count, 3);

  const lechon = all.body.recipes.find((r) => r.name === 'Lechon');
  assert.deepStrictEqual(lechon.highIn, ['High in sodium', 'High in saturated fat']); // info for everyone
  assert.strictEqual(lechon.isFlagged, false); // ...but not a personal warning for a diabetic
});

test('Recipe Detail: steps, ingredient allergens and warnings', async (t) => {
  const api = await startServer();
  t.after(api.close);
  await api.signUp({ allergies: ['Milk'], preferences: ['Vegan'] });

  const all = await api.call('GET', '/recipes');
  const id = all.body.recipes.find((r) => r.name === 'Oatmeal Champorado').id;
  const d = await api.call('GET', `/recipes/${id}`);
  assert.strictEqual(d.status, 200);
  assert.strictEqual(d.body.steps.length, 3);
  assert.deepStrictEqual(d.body.ingredients.find((i) => i.name === 'low-fat milk').allergens, ['milk']);
  assert.deepStrictEqual(
    d.body.warnings.map((w) => w.type),
    ['allergen', 'preference']
  );
  assert.strictEqual((await api.call('GET', '/recipes/9999')).status, 404);
});

test('Ingredients: description, nutrition per 100 g, allergens and the recipes that use it', async (t) => {
  const api = await startServer();
  t.after(api.close);
  assert.strictEqual((await api.call('GET', '/ingredients')).status, 401); // needs a login
  await api.signUp();

  const all = await api.call('GET', '/ingredients');
  assert.strictEqual(all.status, 200);
  assert.ok(all.body.count >= 200); // ingredients.csv + the ones from the nutrition table
  const ampalaya = all.body.ingredients.find((i) => i.name === 'ampalaya (bitter gourd)');
  assert.match(ampalaya.description, /^Bitter melon \(ampalaya\)/);
  assert.strictEqual(ampalaya.per100g.calories, 17);
  assert.match(ampalaya.nutritionNote, /verify/);

  // Search looks in the name and the description; filters by category.
  const found = await api.call('GET', '/ingredients?q=atsuete');
  assert.deepStrictEqual(found.body.ingredients.map((i) => i.name), ['achuete (annatto seeds)']);
  const seafood = await api.call('GET', '/ingredients?category=seafood');
  assert.ok(seafood.body.ingredients.every((i) => i.category === 'seafood'));

  const d = await api.call('GET', `/ingredients/${ampalaya.id}`);
  assert.strictEqual(d.status, 200);
  assert.deepStrictEqual(d.body.recipes.map((r) => r.name).sort(), ['Ampalaya with Eggs', 'Bitter Melon Scramble']);
  const shrimpPaste = all.body.ingredients.find((i) => i.name === 'bagoong alamang (shrimp paste)');
  assert.deepStrictEqual(shrimpPaste.allergens, ['crustacean']);
  assert.strictEqual((await api.call('GET', '/ingredients/99999')).status, 404);
  assert.strictEqual((await api.call('GET', '/ingredients/abc')).status, 400);
});

test('Meal Planner: auto-generate uses only safe recipes and keeps what the user planned', async (t) => {
  const api = await startServer();
  t.after(api.close);
  await api.signUp({ conditions: ['Diabetes', 'Hypertension'], allergies: ['Fish'] });

  const all = (await api.call('GET', '/recipes')).body.recipes;
  const idOf = (name) => all.find((r) => r.name === name).id;

  // The user plans Lechon for Monday lunch themselves: allowed, but the answer warns.
  const add = await api.call('POST', '/meal-plans/items', { day: 0, mealType: 'lunch', recipeId: idOf('Lechon'), weekStart: '2026-11-25' });
  assert.strictEqual(add.status, 201);
  assert.ok(add.body.warnings.length > 0);

  const gen = await api.call('POST', '/meal-plans/generate', { weekStart: '2026-11-25' });
  assert.strictEqual(gen.status, 200);
  assert.strictEqual(gen.body.weekStart, '2026-11-23'); // the Monday of that week
  assert.strictEqual(gen.body.items.length, 28); // 7 days x 4 meals
  const mondayLunch = gen.body.items.find((i) => i.day === 0 && i.mealType === 'lunch');
  assert.strictEqual(mondayLunch.recipe.name, 'Lechon'); // kept

  const excluded = gen.body.excluded.map((e) => e.name).sort();
  assert.deepStrictEqual(excluded, [
    'Asian Chicken Lettuce Wraps', // sodium (hypertension)
    'Berry Protein Smoothie Bowl', // sugar (diabetes)
    'Grilled Salmon with Asparagus', // fish allergy
    'Lechon', // sodium
    'Overnight Oats with Mango', // sugar
  ]);
  const generated = gen.body.items.filter((i) => !(i.day === 0 && i.mealType === 'lunch'));
  assert.ok(generated.every((i) => i.warnings.length === 0)); // nothing unsafe was auto-added

  const week = await api.call('GET', '/meal-plans?weekStart=2026-11-23');
  assert.strictEqual(week.body.items.length, 28);

  const del = await api.call('DELETE', `/meal-plans/items/${mondayLunch.id}`);
  assert.strictEqual(del.status, 204);
  assert.strictEqual((await api.call('DELETE', `/meal-plans/items/${mondayLunch.id}`)).status, 404);

  const bad = await api.call('POST', '/meal-plans/items', { day: 9, mealType: 'lunch', recipeId: 1 });
  assert.strictEqual(bad.status, 400);
});

test('Meal Planner: two Auto-Generate taps at the same time fill each meal once', async (t) => {
  const api = await startServer();
  t.after(api.close);
  await api.signUp();
  // A real database takes a moment to answer; without that the two requests would never overlap here.
  const getWeek = api.repos.mealPlans.getWeek;
  api.repos.mealPlans.getWeek = async (...args) => {
    const items = await getWeek(...args);
    await new Promise((resolve) => setTimeout(resolve, 30));
    return items;
  };
  const both = await Promise.all([1, 2].map(() => api.call('POST', '/meal-plans/generate', { weekStart: '2026-12-07' })));
  assert.deepStrictEqual(both.map((r) => r.status), [200, 200]);
  assert.deepStrictEqual(both.map((r) => r.body.added).sort(), [0, 28]); // the second one found the week full
  const week = await api.call('GET', '/meal-plans?weekStart=2026-12-07');
  assert.strictEqual(week.body.items.length, 28);
});
