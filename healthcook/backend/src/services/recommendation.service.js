// The recommendation pipeline.  RULES decide what is safe.  MACHINE LEARNING decides the order.
//
//   1. RULES  match the user's confirmed ingredients to recipes (match %)
//   2. RULES  check allergies, dietary preferences and condition limits
//             -> unsafe recipes go to `flagged` with warnings and are NEVER sent to the model
//   3. ML     ranks only the safe recipes (similarity model in ml-service)
//             -> if the model fails, the rule order (match %) is used instead
//
// recipes: [{ id, name, ingredients: [{ name, animal_source, allergens }], nutrition: {per serving}, labels: [] }]
// profile: { allergens: [], preferences: [], conditions: [] }
// ranker:  async (userIngredients, candidates) => [{ id, score }]   e.g. mlClient.rank
const { matchRecipes } = require('./rules/matching.service');
const { allergenWarnings } = require('./rules/allergenCheck.service');
const { checkPreferences } = require('./rules/dietaryPreferences.service');
const { conditionFlags } = require('./rules/conditionFlags.service');

async function recommend({ userIngredients, recipes, profile = {}, ranker }) {
  const byId = new Map(recipes.map((r) => [r.id, r]));

  // 1. RULES: match score (also the fallback order)
  const matches = matchRecipes(
    userIngredients,
    recipes.map((r) => ({ id: r.id, name: r.name, ingredients: r.ingredients.map((i) => i.name) }))
  );

  // 2. RULES: safety checks
  const safe = [];
  const flagged = [];
  for (const m of matches) {
    const r = byId.get(m.recipeId);
    const warnings = [];

    for (const w of allergenWarnings(profile.allergens || [], r.ingredients)) {
      warnings.push({ type: 'allergen', text: `Contains ${w.ingredient} (${w.allergen})` });
    }
    for (const c of checkPreferences(profile.preferences || [], r.ingredients).conflicts) {
      warnings.push({ type: 'preference', text: `Not ${c.preference.replace('_', '-')}: ${c.ingredients.join(', ')}` });
    }
    for (const f of conditionFlags(profile.conditions || [], r.nutrition || {})) {
      warnings.push({ type: 'condition', text: `${f.message} for ${f.condition} (${f.nutrient} ${f.percentDV}% DV)` });
    }

    const item = {
      id: r.id,
      name: r.name,
      matchPercent: Math.round(m.score * 100),
      missing: m.missing,
      labels: r.labels || [],
      warnings,
    };
    (warnings.length ? flagged : safe).push(item);
  }

  // 3. MACHINE LEARNING: rank only the safe recipes
  let recommended = safe;
  let mlUsed = false;
  if (ranker && safe.length > 1) {
    try {
      const candidates = safe.map((s) => ({
        id: s.id,
        name: s.name,
        ingredients: byId.get(s.id).ingredients.map((i) => i.name),
        nutrition: byId.get(s.id).nutrition || {},
      }));
      const ranking = await ranker(userIngredients, candidates);

      // Only ids we sent can come back. Unknown ids and flagged recipes are ignored.
      const safeById = new Map(safe.map((s) => [s.id, s]));
      const seen = new Set();
      const ranked = [];
      for (const x of ranking) {
        if (safeById.has(x.id) && !seen.has(x.id)) {
          seen.add(x.id);
          ranked.push(safeById.get(x.id));
        }
      }
      recommended = [...ranked, ...safe.filter((s) => !seen.has(s.id))];
      mlUsed = ranked.length > 0;
    } catch (err) {
      recommended = safe; // fallback: rule order
    }
  }

  return { recommended, flagged, mlUsed };
}

module.exports = { recommend };
