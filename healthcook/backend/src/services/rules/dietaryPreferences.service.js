// Rule-based check for the diet preferences chosen at onboarding / in Profile (no ML).
// ingredient: { name, animal_source: 'none'|'meat'|'seafood'|'egg'|'dairy', allergens: ['milk', 'wheat/gluten', ...] }
// nutrition (per serving) is only needed for the low_carb / low_fat / low_sodium preferences.
//
// !! Review the halal word list and the "high" thresholds with your dietitian / adviser. !!
const { DAILY_VALUES, NUTRIENT_NAMES, percentDV, levelFor, hasValue } = require('./nutritionLabels.service');

// Halal: no pork and no alcohol. Whole words, so "graham" does not match "ham".
const NOT_HALAL = /\b(pork|liempo|lechon|bacon|ham|lard|chicharon|chicharr[oó]n|tocino|longganisa|wine|beer|rum|alcohol)\b/i;

// Ingredient rules: returns true when the ingredient breaks the preference.
const INGREDIENT_RULES = {
  vegetarian: (src) => src === 'meat' || src === 'seafood',
  vegan: (src) => src !== 'none',
  lacto_vegetarian: (src) => src === 'meat' || src === 'seafood' || src === 'egg', // dairy is fine
  ovo_vegetarian: (src, allergens) => ['meat', 'seafood', 'dairy'].includes(src) || allergens.includes('milk'), // eggs are fine
  pescatarian: (src) => src === 'meat', // fish and seafood are fine
  dairy_free: (src, allergens) => src === 'dairy' || allergens.includes('milk'),
  gluten_free: (src, allergens) => allergens.includes('wheat/gluten'),
  halal: (src, allergens, name) => NOT_HALAL.test(name),
};

// Nutrient rules: the preference is broken when a serving is HIGH (>= 20% DV) in this nutrient.
const NUTRIENT_RULES = {
  low_carb: 'carbs_g',
  low_fat: 'fat_g',
  low_sodium: 'sodium_mg',
};

const KNOWN_PREFERENCES = [...Object.keys(INGREDIENT_RULES), ...Object.keys(NUTRIENT_RULES)];

function conflictsFor(preference, ingredients) {
  const rule = INGREDIENT_RULES[preference];
  if (!rule) return [];
  const bad = [];
  for (const ing of ingredients) {
    const src = ing.animal_source || 'none';
    const allergens = (ing.allergens || []).map((a) => a.toLowerCase());
    if (rule(src, allergens, ing.name || '')) bad.push(ing.name);
  }
  return bad;
}

/**
 * @returns { ok, conflicts: [{ preference, ingredients: [] } | { preference, nutrient, percentDV }] }
 */
function checkPreferences(preferences, ingredients, nutrition) {
  const conflicts = [];
  for (const p of preferences) {
    const list = conflictsFor(p, ingredients);
    if (list.length) conflicts.push({ preference: p, ingredients: list });

    const key = NUTRIENT_RULES[p];
    if (key && hasValue(nutrition, key)) {
      const pct = percentDV(Number(nutrition[key]), DAILY_VALUES[key]);
      if (levelFor(pct) === 'high') conflicts.push({ preference: p, nutrient: key, percentDV: Math.round(pct) });
    }
  }
  return { ok: conflicts.length === 0, conflicts };
}

/** "low_sodium" -> "Low Sodium" */
function preferenceName(p) {
  return p
    .split('_')
    .map((w) => w[0].toUpperCase() + w.slice(1))
    .join(' ');
}

/** Sentence for one conflict, e.g. "Not Vegetarian: pork belly" or "High in sodium for a Low Sodium diet (26% of daily value)". */
function conflictText(c) {
  if (c.nutrient) {
    return `High in ${NUTRIENT_NAMES[c.nutrient]} for a ${preferenceName(c.preference)} diet (${c.percentDV}% of daily value)`;
  }
  return `Not ${preferenceName(c.preference)}: ${c.ingredients.join(', ')}`;
}

module.exports = { checkPreferences, conflictsFor, conflictText, preferenceName, KNOWN_PREFERENCES };
