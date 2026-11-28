// recipes, their ingredients (with allergens and animal_source), nutrition, labels and steps.
// Every recipe comes back in the shape the rules use:
//   { id, name, category, difficulty, prepMinutes, ..., nutrition: { sodium_mg, ... }, labels: [],
//     ingredients: [{ id, name, animal_source, allergens: [], amount, unit, note }] }

const NUTRIENTS = ['calories', 'protein_g', 'carbs_g', 'fat_g', 'saturated_fat_g', 'sodium_mg', 'sugar_g', 'fiber_g'];

// mysql2 returns DECIMAL columns as strings.
const num = (v) => (v == null ? null : Number(v));

module.exports = (pool) => {
  /** @param ids null = all recipes */
  async function load(ids = null) {
    const where = ids ? 'WHERE r.id IN (?)' : '';
    const params = ids ? [ids] : [];
    const [rows] = await pool.query(
      `SELECT r.id, r.name, r.description, r.category, r.difficulty,
              r.prep_minutes AS prepMinutes, r.cook_minutes AS cookMinutes, r.servings,
              r.image_url AS image, r.validation_status AS validationStatus,
              ${NUTRIENTS.map((n) => `n.${n}`).join(', ')}
         FROM recipes r LEFT JOIN recipe_nutrition n ON n.recipe_id = r.id
         ${where}
        ORDER BY r.name`,
      params
    );
    if (rows.length === 0) return [];
    const recipeIds = rows.map((r) => r.id);

    const [labels] = await pool.query('SELECT recipe_id, label FROM recipe_labels WHERE recipe_id IN (?) ORDER BY label', [
      recipeIds,
    ]);
    const [ings] = await pool.query(
      `SELECT ri.recipe_id, i.id, i.name, i.animal_source, ri.amount, ri.unit, ri.note, ri.position,
              GROUP_CONCAT(a.name ORDER BY a.name SEPARATOR '|') AS allergens
         FROM recipe_ingredients ri
         JOIN ingredients i ON i.id = ri.ingredient_id
         LEFT JOIN ingredient_allergens ia ON ia.ingredient_id = i.id
         LEFT JOIN allergens a ON a.id = ia.allergen_id
        WHERE ri.recipe_id IN (?)
        GROUP BY ri.recipe_id, i.id, i.name, i.animal_source, ri.amount, ri.unit, ri.note, ri.position
        ORDER BY ri.recipe_id, ri.position IS NULL, ri.position, i.name`,
      [recipeIds]
    );

    const byId = new Map();
    for (const r of rows) {
      const nutrition = Object.fromEntries(NUTRIENTS.map((n) => [n, num(r[n])]));
      byId.set(r.id, {
        id: r.id,
        name: r.name,
        description: r.description,
        category: r.category,
        difficulty: r.difficulty,
        prepMinutes: r.prepMinutes,
        cookMinutes: r.cookMinutes,
        servings: r.servings,
        image: r.image,
        validationStatus: r.validationStatus,
        nutrition,
        labels: [],
        ingredients: [],
      });
    }
    for (const l of labels) byId.get(l.recipe_id).labels.push(l.label);
    for (const i of ings) {
      byId.get(i.recipe_id).ingredients.push({
        id: i.id,
        name: i.name,
        animal_source: i.animal_source,
        allergens: i.allergens ? i.allergens.split('|') : [],
        amount: num(i.amount),
        unit: i.unit,
        note: i.note,
      });
    }
    return [...byId.values()];
  }

  return {
    listAll: () => load(),

    async getById(id) {
      const [recipe] = await load([id]);
      if (!recipe) return null;
      const [steps] = await pool.query(
        'SELECT instruction FROM recipe_steps WHERE recipe_id = ? ORDER BY step_no',
        [id]
      );
      recipe.steps = steps.map((s) => s.instruction);
      return recipe;
    },

    /** condition_rules joined with the condition name: [{ condition, nutrient, max_percent_dv }] */
    async conditionRules() {
      const [rows] = await pool.query(
        `SELECT c.name AS condition_name, cr.nutrient, cr.max_percent_dv
           FROM condition_rules cr JOIN conditions c ON c.id = cr.condition_id`
      );
      return rows.map((r) => ({ condition: r.condition_name, nutrient: r.nutrient, max_percent_dv: num(r.max_percent_dv) }));
    },

    async ingredientNames() {
      const [rows] = await pool.query('SELECT name FROM ingredients ORDER BY id');
      return rows.map((r) => r.name);
    },

    async ingredientNamesByIds(ids) {
      if (!ids.length) return [];
      const [rows] = await pool.query('SELECT name FROM ingredients WHERE id IN (?)', [ids]);
      return rows.map((r) => r.name);
    },
  };
};
