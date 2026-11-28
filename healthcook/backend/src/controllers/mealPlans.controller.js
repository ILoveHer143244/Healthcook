// Weekly Meal Planner. day: 0 = Monday ... 6 = Sunday. ?weekStart=YYYY-MM-DD (any day of that week), default this week.
const { httpError } = require('../utils/asyncHandler');
const { parseWeekStart } = require('../utils/week');
const { withLock } = require('../utils/userLock');
const { loadRuleProfile, recipeJson } = require('./shared');
const { generatePlan, MEALS } = require('../services/rules/mealPlanner.service');

function weekFrom(value) {
  const week = parseWeekStart(value);
  if (!week) throw httpError(400, 'weekStart must be a date like 2026-11-23.');
  return week;
}

/** The plan with each recipe's card info and this user's warnings. */
async function weekJson(repos, userId, weekStart, profile, recipes) {
  const items = await repos.mealPlans.getWeek(userId, weekStart);
  const byId = new Map(recipes.map((r) => [r.id, r]));
  return {
    weekStart,
    items: items
      .filter((i) => byId.has(i.recipeId))
      .map((i) => {
        const r = recipeJson(byId.get(i.recipeId), profile);
        return {
          id: i.id,
          day: i.day,
          mealType: i.mealType,
          isEaten: i.isEaten,
          recipe: {
            id: r.id,
            name: r.name,
            image: r.image,
            calories: r.nutrition.calories,
            prepMinutes: r.prepMinutes,
            nutrition: r.nutrition, // the planner shows the day's totals
          },
          warnings: r.warnings,
        };
      }),
  };
}

async function context(req) {
  const { repos } = req.app.locals;
  const [profile, recipes] = await Promise.all([loadRuleProfile(repos, req.user.id), repos.recipes.listAll()]);
  return { repos, profile, recipes };
}

// GET /api/meal-plans
async function getWeek(req, res) {
  const weekStart = weekFrom(req.query.weekStart);
  const { repos, profile, recipes } = await context(req);
  res.json(await weekJson(repos, req.user.id, weekStart, profile, recipes));
}

// POST /api/meal-plans/generate  { weekStart? }
// Fills the EMPTY slots of the week with safe recipes; what the user already planned is kept.
async function generate(req, res) {
  const weekStart = weekFrom((req.body || {}).weekStart);
  const { repos, profile, recipes } = await context(req);

  // One change at a time per user, so a second tap sees the meals the first one added.
  const plan = await withLock(`plan:${req.user.id}`, async () => {
    const existing = await repos.mealPlans.getWeek(req.user.id, weekStart);
    const p = generatePlan({ recipes, profile, existing });
    await repos.mealPlans.addItems(req.user.id, weekStart, p.items);
    return p;
  });

  res.json({
    ...(await weekJson(repos, req.user.id, weekStart, profile, recipes)),
    added: plan.items.length,
    excluded: plan.excluded, // recipes left out for this user, with the reason
    empty: plan.empty, // slots with no safe recipe that fits
  });
}

// POST /api/meal-plans/items  { day: 0-6, mealType: breakfast|lunch|dinner|snack, recipeId, weekStart? }
// The user may add any recipe; the answer includes this user's warnings so the app can show them.
async function addItem(req, res) {
  const b = req.body || {};
  const weekStart = weekFrom(b.weekStart);
  const day = Number(b.day);
  const recipeId = Number(b.recipeId);
  if (!Number.isInteger(day) || day < 0 || day > 6) throw httpError(400, 'day must be 0 (Monday) to 6 (Sunday).');
  if (!MEALS.includes(b.mealType)) throw httpError(400, `mealType must be one of: ${MEALS.join(', ')}.`);
  if (!Number.isInteger(recipeId)) throw httpError(400, 'recipeId must be a number.');

  const { repos, profile, recipes } = await context(req);
  const recipe = recipes.find((r) => r.id === recipeId);
  if (!recipe) throw httpError(404, 'Recipe not found.');

  const id = await withLock(`plan:${req.user.id}`, () =>
    repos.mealPlans.addItem(req.user.id, weekStart, { day, mealType: b.mealType, recipeId })
  );
  const r = recipeJson(recipe, profile);
  res.status(201).json({
    item: { id, day, mealType: b.mealType, recipe: { id: r.id, name: r.name } },
    warnings: r.warnings,
  });
}

// DELETE /api/meal-plans/items/:id
async function removeItem(req, res) {
  const { repos } = req.app.locals;
  const id = Number(req.params.id);
  if (!Number.isInteger(id)) throw httpError(400, 'Item id must be a number.');
  if (!(await repos.mealPlans.removeItem(req.user.id, id))) throw httpError(404, 'Meal plan item not found.');
  res.status(204).end();
}

module.exports = { getWeek, generate, addItem, removeItem };
