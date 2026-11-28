// Objective 1: rank recipes by how many ingredients the user has.
// score = matched ingredients / total ingredients in the recipe.

// Add Filipino/English pairs here so "sibuyas" matches "onion".
const SYNONYMS = {
  sibuyas: 'onion',
  bawang: 'garlic',
  kamatis: 'tomato',
  talong: 'eggplant',
  luya: 'ginger',
  repolyo: 'cabbage',
  'string beans': 'sitaw',
  squash: 'kalabasa',
  itlog: 'egg',
  'bitter melon': 'ampalaya',
  pepper: 'ground pepper',
  paminta: 'ground pepper',
  asin: 'salt',
};

// Optional: pantry basics that should not count against a recipe.
const STAPLES = new Set(['salt', 'water', 'cooking oil', 'ground pepper']);

function normalize(name) {
  const n = String(name).trim().toLowerCase().replace(/\s+/g, ' ');
  return SYNONYMS[n] || n;
}

/**
 * @param {string[]} userIngredients  e.g. ['onion', 'garlic', 'sitaw']
 * @param {{id:number,name:string,ingredients:string[]}[]} recipes
 * @param {{ignoreStaples?:boolean, minScore?:number}} options
 * @returns sorted array: { recipeId, name, score, matched[], missing[] }
 */
function matchRecipes(userIngredients, recipes, options = {}) {
  const { ignoreStaples = true, minScore = 0 } = options;
  const have = new Set(userIngredients.map(normalize));

  const results = recipes.map((r) => {
    let needed = r.ingredients.map(normalize);
    if (ignoreStaples) needed = needed.filter((i) => !STAPLES.has(i));
    const matched = needed.filter((i) => have.has(i));
    const missing = needed.filter((i) => !have.has(i));
    const score = needed.length === 0 ? 0 : matched.length / needed.length;
    return { recipeId: r.id, name: r.name, score, matched, missing };
  });

  return results
    .filter((r) => r.score > minScore)
    .sort((a, b) => b.score - a.score || a.missing.length - b.missing.length);
}

module.exports = { matchRecipes, normalize };
