// Rule-based check for the preferences chosen at onboarding (no ML).
// ingredient: { name, animal_source: 'none'|'meat'|'seafood'|'egg'|'dairy', allergens: ['milk', 'wheat/gluten', ...] }

function conflictsFor(preference, ingredients) {
  const bad = [];
  for (const ing of ingredients) {
    const src = ing.animal_source || 'none';
    const allergens = (ing.allergens || []).map((a) => a.toLowerCase());
    let violates = false;
    if (preference === 'vegetarian') violates = src === 'meat' || src === 'seafood';
    else if (preference === 'vegan') violates = src !== 'none';
    else if (preference === 'dairy_free') violates = src === 'dairy' || allergens.includes('milk');
    else if (preference === 'gluten_free') violates = allergens.includes('wheat/gluten');
    if (violates) bad.push(ing.name);
  }
  return bad;
}

/** @returns { ok, conflicts: [{ preference, ingredients: [] }] } */
function checkPreferences(preferences, ingredients) {
  const conflicts = [];
  for (const p of preferences) {
    const list = conflictsFor(p, ingredients);
    if (list.length) conflicts.push({ preference: p, ingredients: list });
  }
  return { ok: conflicts.length === 0, conflicts };
}

module.exports = { checkPreferences, conflictsFor };
