// Objective 6: merge ingredients from all planned recipes.
// items: [{ ingredient, amount, unit }]  -> sums amounts for the same ingredient + unit.
function buildShoppingList(items) {
  const map = new Map();
  for (const it of items) {
    const key = `${it.ingredient.toLowerCase()}|${it.unit || ''}`;
    const cur = map.get(key) || { ingredient: it.ingredient, unit: it.unit || '', amount: 0 };
    cur.amount += Number(it.amount) || 0;
    map.set(key, cur);
  }
  return [...map.values()].sort((a, b) => a.ingredient.localeCompare(b.ingredient));
}

module.exports = { buildShoppingList };
