// Recipe Library "Popular Ingredients" / "View All" and the Ingredient Information page.
const { httpError } = require('../utils/asyncHandler');

/** Query filters: q (name or description), category, inputMode */
function filterIngredients(list, q = {}) {
  const text = String(q.q || '').trim().toLowerCase();
  return list.filter(
    (i) =>
      (!text || i.name.toLowerCase().includes(text) || String(i.description || '').toLowerCase().includes(text)) &&
      (!q.category || i.category === String(q.category)) &&
      (!q.inputMode || i.inputMode === String(q.inputMode))
  );
}

// GET /api/ingredients
async function listIngredients(req, res) {
  const list = filterIngredients(await req.app.locals.repos.ingredients.listAll(), req.query);
  res.json({ count: list.length, ingredients: list });
}

// GET /api/ingredients/:id
async function getIngredient(req, res) {
  const id = Number(req.params.id);
  if (!Number.isInteger(id)) throw httpError(400, 'Ingredient id must be a number.');
  const ingredient = await req.app.locals.repos.ingredients.getById(id);
  if (!ingredient) throw httpError(404, 'Ingredient not found.');
  res.json(ingredient);
}

module.exports = { listIngredients, getIngredient, filterIngredients };
