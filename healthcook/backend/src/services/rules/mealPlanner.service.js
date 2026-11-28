// Objective 6: auto-generate a weekly plan (rule-based, no ML).
//   1. Only SAFE recipes are used: no allergy, diet or condition warning for this user (safety.service.js).
//   2. Each recipe goes to the meals that fit its category (breakfast dishes for breakfast/snack, mains for lunch/dinner).
//   3. Recipes rotate through the week, and the same recipe is not used twice on one day when there is another choice.
//   4. Slots the user already filled are kept (like the app's "Auto-Generate Plan" button).
//   5. If no safe recipe fits a slot, the slot stays empty. A flagged recipe is never used to fill it.
const { recipeWarnings } = require('./safety.service');

const MEALS = ['breakfast', 'lunch', 'dinner', 'snack'];

// Spreads the meals so lunch and dinner on the same day are usually different dishes.
const OFFSET = { breakfast: 0, lunch: 0, dinner: 2, snack: 1 };

/** Which meals a recipe category fits. */
function mealTypesFor(category) {
  const c = String(category || '').toLowerCase();
  if (c.includes('breakfast')) return ['breakfast', 'snack'];
  if (['snack', 'dessert', 'merienda', 'kakanin', 'drink', 'smoothie'].some((w) => c.includes(w))) return ['snack'];
  return ['lunch', 'dinner']; // ulam, sabaw, main dish, soup, pancit, ...
}

/**
 * @param recipes  [{ id, name, category, ingredients: [{ name, animal_source, allergens }], nutrition }]
 * @param profile  { allergens, preferences, conditions, conditionRules }
 * @param existing [{ day, mealType, recipeId }] slots already in the plan (kept as they are)
 * @param days     7 = Monday (0) to Sunday (6)
 * @returns { items: [{ day, mealType, recipeId }], excluded: [{ id, name, warnings }], empty: [{ day, mealType }] }
 */
function generatePlan({ recipes, profile = {}, existing = [], days = 7 }) {
  const safe = [];
  const excluded = [];
  for (const r of recipes) {
    const warnings = recipeWarnings(r, profile);
    if (warnings.length) excluded.push({ id: r.id, name: r.name, warnings });
    else safe.push(r);
  }

  const pools = Object.fromEntries(MEALS.map((m) => [m, safe.filter((r) => mealTypesFor(r.category).includes(m))]));
  const filled = new Set(existing.map((e) => `${e.day}|${e.mealType}`));

  const items = [];
  const empty = [];
  for (let day = 0; day < days; day++) {
    const usedToday = new Set(existing.filter((e) => e.day === day).map((e) => e.recipeId));
    for (const meal of MEALS) {
      if (filled.has(`${day}|${meal}`)) continue;
      const pool = pools[meal];
      if (pool.length === 0) {
        empty.push({ day, mealType: meal });
        continue;
      }
      const start = day + OFFSET[meal];
      let pick = null;
      for (let k = 0; k < pool.length && !pick; k++) {
        const candidate = pool[(start + k) % pool.length];
        if (!usedToday.has(candidate.id)) pick = candidate;
      }
      pick ||= pool[start % pool.length]; // only one choice: a repeat is better than an empty slot
      items.push({ day, mealType: meal, recipeId: pick.id });
      usedToday.add(pick.id);
    }
  }
  return { items, excluded, empty };
}

module.exports = { generatePlan, mealTypesFor, MEALS };
