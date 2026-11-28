// Helpers used by several controllers.
const { rulesFromRows } = require('../services/rules/conditionFlags.service');
const { recipeWarnings } = require('../services/rules/safety.service');
const { highNutrients } = require('../services/rules/nutritionLabels.service');

/** Everything the rules need to know about the signed-in user. */
async function loadRuleProfile(repos, userId) {
  const [health, ruleRows] = await Promise.all([repos.profile.getHealth(userId), repos.recipes.conditionRules()]);
  return {
    allergens: health.allergens,
    preferences: health.preferences,
    conditions: health.conditions,
    conditionRules: rulesFromRows(ruleRows),
  };
}

/**
 * The recipe as the apps receive it.
 *   labels   = good tags (Low-Sodium, High Protein ...)
 *   highIn   = information for everyone (High in sodium ...)  - never hides a recipe
 *   warnings = personal: allergy / diet / condition for THIS user  - isFlagged when not empty
 */
function recipeJson(recipe, profile, { detail = false } = {}) {
  const warnings = recipeWarnings(recipe, profile);
  const json = {
    id: recipe.id,
    name: recipe.name,
    description: recipe.description ?? null,
    category: recipe.category,
    difficulty: recipe.difficulty,
    prepMinutes: recipe.prepMinutes,
    cookMinutes: recipe.cookMinutes ?? null,
    servings: recipe.servings,
    image: recipe.image ?? null,
    nutrition: recipe.nutrition,
    labels: recipe.labels || [],
    highIn: highNutrients(recipe.nutrition),
    warnings,
    isFlagged: warnings.length > 0,
    ingredients: (recipe.ingredients || []).map((i) => i.name),
  };
  if (detail) {
    json.ingredients = (recipe.ingredients || []).map((i) => ({
      name: i.name,
      amount: i.amount ?? null,
      unit: i.unit ?? null,
      note: i.note ?? null,
      allergens: i.allergens || [],
    }));
    json.steps = recipe.steps || [];
  }
  return json;
}

module.exports = { loadRuleProfile, recipeJson };
