// Recipe Library, Recipe Detail and scan results ("Get Recipes").
// Every recipe is checked against the signed-in user's profile by the rules (services/rules/safety.service.js).
const { httpError } = require('../utils/asyncHandler');
const { loadRuleProfile, recipeJson } = require('./shared');
const { recommend } = require('../services/recommendation.service');
const { buildAliasIndex, resolveIngredients } = require('../services/rules/ingredientNames.service');

// Later: show only recipes the dietitian approved (validation_status = 'approved')
// once the admin review queue works. Until then every recipe in the database is listed.

/** Query filters: q (name or ingredient), category, difficulty, maxMinutes, label, safeOnly=true */
function filterRecipes(list, q = {}) {
  const text = String(q.q || '').trim().toLowerCase();
  const maxMinutes = q.maxMinutes ? Number(q.maxMinutes) : null;
  return list.filter(
    (r) =>
      (!text || r.name.toLowerCase().includes(text) || r.ingredients.some((i) => i.toLowerCase().includes(text))) &&
      (!q.category || String(r.category).toLowerCase() === String(q.category).toLowerCase()) &&
      (!q.difficulty || r.difficulty === String(q.difficulty).toLowerCase()) &&
      (!maxMinutes || (r.prepMinutes ?? 0) <= maxMinutes) &&
      (!q.label || r.labels.some((l) => l.toLowerCase() === String(q.label).toLowerCase())) &&
      (q.safeOnly !== 'true' || !r.isFlagged)
  );
}

// GET /api/recipes
async function listRecipes(req, res) {
  const { repos } = req.app.locals;
  const [profile, recipes] = await Promise.all([loadRuleProfile(repos, req.user.id), repos.recipes.listAll()]);
  const list = filterRecipes(
    recipes.map((r) => recipeJson(r, profile)),
    req.query
  );
  res.json({ count: list.length, recipes: list });
}

// GET /api/recipes/:id
async function getRecipe(req, res) {
  const { repos } = req.app.locals;
  const id = Number(req.params.id);
  if (!Number.isInteger(id)) throw httpError(400, 'Recipe id must be a number.');
  const recipe = await repos.recipes.getById(id);
  if (!recipe) throw httpError(404, 'Recipe not found.');
  const profile = await loadRuleProfile(repos, req.user.id);
  res.json(recipeJson(recipe, profile, { detail: true }));
}

// POST /api/recipes/match  { ingredients: ['Ampalaya', 'Egg'] }  and/or  { ingredientIds: [12, 40] }
// -> { recommended: [...safe, ML order or match % order], flagged: [...with warnings], mlUsed, ... }
async function matchRecipes(req, res) {
  const { repos, ranker } = req.app.locals;
  const b = req.body || {};
  const names = Array.isArray(b.ingredients) ? b.ingredients.filter((n) => typeof n === 'string' && n.trim()) : [];
  const ids = Array.isArray(b.ingredientIds) ? b.ingredientIds.map(Number).filter(Number.isInteger) : [];
  if (!names.length && !ids.length) throw httpError(400, 'Send the ingredients you have (ingredients or ingredientIds).');

  const [allNames, idNames, profile, recipes] = await Promise.all([
    repos.recipes.ingredientNames(),
    repos.recipes.ingredientNamesByIds(ids),
    loadRuleProfile(repos, req.user.id),
    repos.recipes.listAll(),
  ]);
  // Rule: turn "Ampalaya" / "bitter gourd" / "Eggs" into the database names before matching.
  const { names: have, unknown } = resolveIngredients([...idNames, ...names], buildAliasIndex(allNames));

  const result = await recommend({ userIngredients: have, recipes, profile, ranker });

  // Add what the recipe cards need (photo, time, calories, difficulty) to each result.
  const byId = new Map(recipes.map((r) => [r.id, r]));
  const card = (item) => {
    const full = recipeJson(byId.get(item.id), profile);
    return { ...full, ...item, warnings: item.warnings, isFlagged: item.warnings.length > 0 };
  };
  res.json({
    ingredients: have,
    unknownIngredients: unknown,
    recommended: result.recommended.map(card),
    flagged: result.flagged.map(card),
    mlUsed: result.mlUsed,
  });
}

module.exports = { listRecipes, getRecipe, matchRecipes, filterRecipes };
