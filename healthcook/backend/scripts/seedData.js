// Reads and checks the seed files in database/seed/ (no database needed).
// import_recipes.js loads the result into MySQL; tests/seed.test.js checks the files stay consistent.
const fs = require('fs');
const path = require('path');
const { parseCsv } = require('../src/utils/csv');
const { computeLabels } = require('../src/services/rules/nutritionLabels.service');
const { NUTRIENT_KEYS } = require('../src/services/rules/conditionFlags.service');

const DEFAULT_DIR = path.join(__dirname, '..', '..', 'database', 'seed');
const ANIMAL_SOURCES = ['none', 'meat', 'seafood', 'egg', 'dairy'];
const INPUT_MODES = ['detect', 'checklist'];
const DIFFICULTIES = ['easy', 'medium', 'hard'];
const NUTRITION = ['calories', 'protein_g', 'carbs_g', 'fat_g', 'saturated_fat_g', 'sodium_mg', 'sugar_g', 'fiber_g'];

const list = (s) => String(s || '').split(';').map((x) => x.trim()).filter(Boolean);
const numOrNull = (v) => (v === undefined || v === null || String(v).trim() === '' ? null : Number(v));

/** ingredients table column -> ingredient_nutrition_per_100g.csv column (per 100 g) */
const INGREDIENT_NUTRITION = {
  calories: 'calories_kcal',
  protein_g: 'protein_g',
  carbs_g: 'carbohydrates_g',
  fat_g: 'fat_g',
  saturated_fat_g: 'saturated_fat_g',
  sodium_mg: 'sodium_mg',
  sugar_g: 'sugar_g',
  potassium_mg: 'potassium_mg',
  fiber_g: 'fiber_g',
  cholesterol_mg: 'cholesterol_mg',
};

function loadSeed(dir = DEFAULT_DIR) {
  const read = (f) => fs.readFileSync(path.join(dir, f), 'utf8');
  const errors = [];

  const allergens = parseCsv(read('allergens.csv')).map((r) => r.name.toLowerCase());
  const conditions = parseCsv(read('conditions.csv')).map((r) => r.name);

  const conditionRules = parseCsv(read('condition_rules.csv')).map((r) => ({
    condition: r.condition,
    nutrient: r.nutrient,
    maxPercentDV: Number(r.max_percent_dv),
  }));
  for (const r of conditionRules) {
    if (!conditions.includes(r.condition)) errors.push(`condition_rules.csv: "${r.condition}" is not in conditions.csv`);
    if (!NUTRIENT_KEYS[r.nutrient]) errors.push(`condition_rules.csv: unknown nutrient "${r.nutrient}"`);
    if (!(r.maxPercentDV > 0)) errors.push(`condition_rules.csv: max_percent_dv must be a number for ${r.condition}`);
  }

  const ingredients = parseCsv(read('ingredients.csv')).map((r) => ({
    name: r.name.toLowerCase(),
    category: r.category,
    input_mode: r.input_mode || 'checklist',
    animal_source: r.animal_source || 'none',
    allergens: list(r.allergens).map((a) => a.toLowerCase()),
    yolo_class: r.yolo_class || null,
    description: null, // filled below from the nutrition CSV
    nutrition_note: null,
    nutrition: null,
  }));
  const seen = new Set();
  for (const i of ingredients) {
    if (seen.has(i.name)) errors.push(`ingredients.csv: "${i.name}" is listed twice`);
    seen.add(i.name);
    if (!ANIMAL_SOURCES.includes(i.animal_source)) errors.push(`ingredients.csv: "${i.name}" has animal_source "${i.animal_source}"`);
    if (!INPUT_MODES.includes(i.input_mode)) errors.push(`ingredients.csv: "${i.name}" has input_mode "${i.input_mode}"`);
    for (const a of i.allergens) {
      if (!allergens.includes(a)) errors.push(`ingredients.csv: "${i.name}" has allergen "${a}" that is not in allergens.csv`);
    }
  }

  // Description and nutrition per 100 g: ingredient_nutrition_per_100g.csv, joined to the ingredients through
  // ingredient_nutrition_map.csv (ingredient name -> nutrition key). Several ingredients may share one key.
  const nutritionRows = new Map(parseCsv(read('ingredient_nutrition_per_100g.csv')).map((r) => [r.ingredient, r]));
  const byName = new Map(ingredients.map((i) => [i.name, i]));
  const mapped = new Set();
  for (const m of parseCsv(read('ingredient_nutrition_map.csv'))) {
    const name = String(m.ingredient).toLowerCase();
    const ing = byName.get(name);
    const row = nutritionRows.get(m.nutrition_key);
    if (!ing) errors.push(`ingredient_nutrition_map.csv: "${m.ingredient}" is not in ingredients.csv`);
    if (!row) errors.push(`ingredient_nutrition_map.csv: "${m.nutrition_key}" is not in ingredient_nutrition_per_100g.csv`);
    if (mapped.has(name)) errors.push(`ingredient_nutrition_map.csv: "${m.ingredient}" is listed twice`);
    mapped.add(name);
    if (!ing || !row) continue;
    ing.description = row.description || null;
    ing.nutrition_note = row.status || null;
    ing.nutrition = Object.fromEntries(
      Object.entries(INGREDIENT_NUTRITION).map(([column, csvColumn]) => [column, numOrNull(row[csvColumn])])
    );
  }

  const recipes = JSON.parse(read('recipes.json')).recipes.map((r) => {
    const nutrition = Object.fromEntries(NUTRITION.map((n) => [n, r.nutrition?.[n] ?? null]));
    return {
      name: r.name,
      description: r.description || null,
      category: r.category || null,
      difficulty: r.difficulty,
      prepMinutes: r.prepMinutes ?? null,
      cookMinutes: r.cookMinutes ?? null,
      servings: r.servings ?? null,
      image: r.image || null,
      nutrition,
      // Hand-written tags + the labels the rules compute from nutrition (Low-Sodium, Low-Sugar, Heart-Friendly).
      labels: [...new Set([...(r.labels || []), ...computeLabels(nutrition)])],
      ingredients: (r.ingredients || []).map((i, n) => ({
        name: String(i.name).toLowerCase(),
        amount: i.amount ?? null,
        unit: i.unit ?? null,
        note: i.note ?? null,
        position: n + 1,
      })),
      steps: r.steps || [],
    };
  });
  for (const r of recipes) {
    if (!DIFFICULTIES.includes(r.difficulty)) errors.push(`recipes.json: "${r.name}" has difficulty "${r.difficulty}"`);
    for (const i of r.ingredients) {
      if (!seen.has(i.name)) errors.push(`recipes.json: "${r.name}" uses "${i.name}", which is not in ingredients.csv`);
    }
  }

  return { allergens, conditions, conditionRules, ingredients, recipes, errors };
}

module.exports = { loadSeed, DEFAULT_DIR, INGREDIENT_NUTRITION };
