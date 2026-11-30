// Loads database/seed/ into MySQL:  npm run seed
//   allergens, conditions, condition_rules, ingredients (+ allergens, description, nutrition per 100 g),
//   recipes (+ ingredients, steps, nutrition, labels)
// Safe to run again: existing rows are kept. A recipe whose name is already in the database is skipped.
// Uses the connection settings in backend/.env (DB_HOST, DB_PORT, DB_USER, DB_PASSWORD, DB_NAME).
require('dotenv').config({ path: require('path').join(__dirname, '..', '.env') });
const pool = require('../src/config/db');
const { loadSeed, INGREDIENT_NUTRITION } = require('./seedData');

async function main() {
  const seed = loadSeed();
  if (seed.errors.length) {
    console.error('The seed files have problems, nothing was imported:');
    seed.errors.forEach((e) => console.error(' - ' + e));
    process.exit(1);
  }

  const conn = await pool.getConnection();
  const count = { ingredients: 0, recipes: 0, skipped: [], rules: 0 };
  try {
    await conn.beginTransaction();

    await conn.query('INSERT IGNORE INTO allergens (name) VALUES ?', [seed.allergens.map((a) => [a])]);
    await conn.query('INSERT IGNORE INTO conditions (name) VALUES ?', [seed.conditions.map((c) => [c])]);

    // Condition rules: added only when that condition + nutrient has no rule yet,
    // so a limit the dietitian changed in the database is never overwritten.
    for (const r of seed.conditionRules) {
      const [found] = await conn.query(
        `SELECT cr.id FROM condition_rules cr JOIN conditions c ON c.id = cr.condition_id
          WHERE c.name = ? AND cr.nutrient = ?`,
        [r.condition, r.nutrient]
      );
      if (found.length) continue;
      await conn.query(
        `INSERT INTO condition_rules (condition_id, nutrient, max_percent_dv)
         SELECT id, ?, ? FROM conditions WHERE name = ?`,
        [r.nutrient, r.maxPercentDV, r.condition]
      );
      count.rules++;
    }

    const nutrientColumns = Object.keys(INGREDIENT_NUTRITION);
    for (const i of seed.ingredients) {
      const columns = ['name', 'category', 'input_mode', 'animal_source', 'yolo_class', 'description', 'nutrition_note',
        ...nutrientColumns];
      await conn.query(
        `INSERT INTO ingredients (${columns.join(', ')}) VALUES (?)
         ON DUPLICATE KEY UPDATE ${columns.slice(1).map((c) => `${c} = VALUES(${c})`).join(', ')}`,
        [[i.name, i.category, i.input_mode, i.animal_source, i.yolo_class, i.description, i.nutrition_note,
          ...nutrientColumns.map((c) => i.nutrition?.[c] ?? null)]]
      );
      for (const a of i.allergens) {
        await conn.query(
          `INSERT IGNORE INTO ingredient_allergens (ingredient_id, allergen_id)
           SELECT i.id, a.id FROM ingredients i, allergens a WHERE i.name = ? AND a.name = ?`,
          [i.name, a]
        );
      }
      count.ingredients++;
    }

    const [ingRows] = await conn.query('SELECT id, name FROM ingredients');
    const ingId = new Map(ingRows.map((r) => [r.name.toLowerCase(), r.id]));

    for (const r of seed.recipes) {
      const [exists] = await conn.query('SELECT id FROM recipes WHERE name = ?', [r.name]);
      if (exists.length) {
        count.skipped.push(r.name);
        continue;
      }
      const [ins] = await conn.query(
        `INSERT INTO recipes (name, description, category, difficulty, prep_minutes, cook_minutes, servings, image_url)
         VALUES (?, ?, ?, ?, ?, ?, ?, ?)`,
        [r.name, r.description, r.category, r.difficulty, r.prepMinutes, r.cookMinutes, r.servings, r.image]
      );
      const id = ins.insertId;
      await conn.query(
        'INSERT INTO recipe_ingredients (recipe_id, ingredient_id, amount, unit, note, position) VALUES ?',
        [r.ingredients.map((i) => [id, ingId.get(i.name), i.amount, i.unit, i.note, i.position])]
      );
      if (r.steps.length) {
        await conn.query('INSERT INTO recipe_steps (recipe_id, step_no, instruction) VALUES ?', [
          r.steps.map((s, n) => [id, n + 1, s]),
        ]);
      }
      const n = r.nutrition;
      await conn.query(
        `INSERT INTO recipe_nutrition (recipe_id, calories, protein_g, carbs_g, fat_g, saturated_fat_g, sodium_mg, sugar_g, fiber_g)
         VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)`,
        [id, n.calories, n.protein_g, n.carbs_g, n.fat_g, n.saturated_fat_g, n.sodium_mg, n.sugar_g, n.fiber_g]
      );
      if (r.labels.length) {
        await conn.query('INSERT INTO recipe_labels (recipe_id, label) VALUES ?', [r.labels.map((l) => [id, l])]);
      }
      count.recipes++;
    }

    await conn.commit();
  } catch (err) {
    await conn.rollback();
    throw err;
  } finally {
    conn.release();
  }

  console.log(`Ingredients: ${count.ingredients} added or updated`);
  console.log(`Condition rules: ${count.rules} added`);
  console.log(`Recipes: ${count.recipes} added` + (count.skipped.length ? `, ${count.skipped.length} already there (skipped)` : ''));
  await pool.end();
}

main().catch(async (err) => {
  console.error('Import failed:', err.message);
  if (/Unknown column '(description|nutrition_note|cholesterol_mg)'/.test(err.message)) {
    console.error('Your database is from before ingredient descriptions. Run database/migrations/002_ingredient_descriptions.sql once, then try again.');
  } else if (/Unknown column 'position'|Unknown column 'fiber_g'/.test(err.message)) {
    console.error('Your database is from the older schema. Run database/migrations/001_rules_backend.sql once, then try again.');
  }
  await pool.end().catch(() => {});
  process.exit(1);
});
