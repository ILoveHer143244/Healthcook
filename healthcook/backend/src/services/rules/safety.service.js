// One place that decides if a recipe is safe for a user. Used by every feature that shows recipes:
// scan results (match), Recipe Library, Recipe Detail, Meal Planner (generate + add).
//
// recipe:  { ingredients: [{ name, animal_source, allergens }], nutrition: { sodium_mg, sugar_g, ... } }
// profile: { allergens: ['crustacean'], preferences: ['vegetarian'], conditions: ['Hypertension'], conditionRules }
// returns: [{ type: 'allergen' | 'preference' | 'condition', text }]   empty = safe
const { allergenWarnings } = require('./allergenCheck.service');
const { checkPreferences, conflictText } = require('./dietaryPreferences.service');
const { conditionFlags } = require('./conditionFlags.service');

function recipeWarnings(recipe, profile = {}) {
  const warnings = [];
  const ingredients = recipe.ingredients || [];
  const nutrition = recipe.nutrition || {};

  for (const w of allergenWarnings(profile.allergens || [], ingredients)) {
    warnings.push({ type: 'allergen', text: `Contains ${w.ingredient} (${w.allergen})` });
  }
  for (const c of checkPreferences(profile.preferences || [], ingredients, nutrition).conflicts) {
    warnings.push({ type: 'preference', text: conflictText(c) });
  }
  const flags = profile.conditionRules
    ? conditionFlags(profile.conditions || [], nutrition, profile.conditionRules)
    : conditionFlags(profile.conditions || [], nutrition);
  for (const f of flags) {
    warnings.push({ type: 'condition', text: f.text });
  }
  return warnings;
}

module.exports = { recipeWarnings };
