// Objective 8: warn when a recipe contains an allergen the user listed.
// recipeIngredients: [{ name, allergens: ['milk','egg'] }]
function allergenWarnings(userAllergens, recipeIngredients) {
  const mine = new Set(userAllergens.map((a) => a.toLowerCase()));
  const warnings = [];
  for (const ing of recipeIngredients) {
    for (const a of ing.allergens || []) {
      if (mine.has(a.toLowerCase())) warnings.push({ allergen: a, ingredient: ing.name });
    }
  }
  return warnings;
}

module.exports = { allergenWarnings };
