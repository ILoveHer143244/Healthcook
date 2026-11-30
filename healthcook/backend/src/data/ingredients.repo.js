// Ingredients for the Recipe Library and the Ingredient Information page:
//   { id, name, category, inputMode, animalSource, description, nutritionNote, allergens: [], per100g: {...} }

// Nutrition per 100 g (the same columns scripts/seedData.js fills from ingredient_nutrition_per_100g.csv).
const NUTRIENTS = ['calories', 'protein_g', 'carbs_g', 'fat_g', 'saturated_fat_g', 'sodium_mg', 'sugar_g',
  'potassium_mg', 'fiber_g', 'cholesterol_mg'];

// mysql2 returns DECIMAL columns as strings.
const num = (v) => (v == null ? null : Number(v));

module.exports = (pool) => {
  async function load(id = null) {
    const [rows] = await pool.query(
      `SELECT i.id, i.name, i.category, i.input_mode, i.animal_source, i.description, i.nutrition_note,
              ${NUTRIENTS.map((n) => `i.${n}`).join(', ')},
              GROUP_CONCAT(a.name ORDER BY a.name SEPARATOR '|') AS allergens
         FROM ingredients i
         LEFT JOIN ingredient_allergens ia ON ia.ingredient_id = i.id
         LEFT JOIN allergens a ON a.id = ia.allergen_id
        ${id == null ? '' : 'WHERE i.id = ?'}
        GROUP BY i.id
        ORDER BY i.name`,
      id == null ? [] : [id]
    );
    return rows.map((r) => ({
      id: r.id,
      name: r.name,
      category: r.category,
      inputMode: r.input_mode,
      animalSource: r.animal_source,
      description: r.description,
      nutritionNote: r.nutrition_note,
      allergens: r.allergens ? r.allergens.split('|') : [],
      per100g: NUTRIENTS.some((n) => r[n] != null) ? Object.fromEntries(NUTRIENTS.map((n) => [n, num(r[n])])) : null,
    }));
  }

  return {
    listAll: () => load(),

    /** One ingredient + the recipes that use it ({ id, name }), or null. */
    async getById(id) {
      const [ingredient] = await load(id);
      if (!ingredient) return null;
      const [recipes] = await pool.query(
        `SELECT r.id, r.name FROM recipe_ingredients ri JOIN recipes r ON r.id = ri.recipe_id
          WHERE ri.ingredient_id = ? ORDER BY r.name`,
        [id]
      );
      return { ...ingredient, recipes };
    },
  };
};
