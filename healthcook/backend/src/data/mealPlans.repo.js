// meal_plans (one per user per week) and meal_plan_items.
// day: 0 = Monday ... 6 = Sunday.  weekStart: "YYYY-MM-DD" of the Monday.
module.exports = (pool) => {
  async function planId(userId, weekStart, create) {
    const [rows] = await pool.query('SELECT id FROM meal_plans WHERE user_id = ? AND week_start = ?', [userId, weekStart]);
    if (rows[0]) return rows[0].id;
    if (!create) return null;
    // Two requests for a new week at the same time: the second one gets the first one's plan
    // instead of a "duplicate key" error (UNIQUE one_plan_per_week).
    const [r] = await pool.query(
      'INSERT INTO meal_plans (user_id, week_start) VALUES (?, ?) ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id)',
      [userId, weekStart]
    );
    return r.insertId;
  }

  return {
    /** @returns [{ id, recipeId, day, mealType, isEaten }] */
    async getWeek(userId, weekStart) {
      const id = await planId(userId, weekStart, false);
      if (!id) return [];
      const [rows] = await pool.query(
        `SELECT id, recipe_id AS recipeId, day_of_week AS day, meal_type AS mealType, is_eaten AS isEaten
           FROM meal_plan_items WHERE plan_id = ?
          ORDER BY day_of_week, FIELD(meal_type, 'breakfast', 'lunch', 'dinner', 'snack'), id`,
        [id]
      );
      return rows.map((r) => ({ ...r, isEaten: Boolean(r.isEaten) }));
    },

    /** items: [{ day, mealType, recipeId }] */
    async addItems(userId, weekStart, items) {
      if (!items.length) return;
      const id = await planId(userId, weekStart, true);
      await pool.query('INSERT INTO meal_plan_items (plan_id, recipe_id, day_of_week, meal_type) VALUES ?', [
        items.map((i) => [id, i.recipeId, i.day, i.mealType]),
      ]);
    },

    /** @returns the new item id */
    async addItem(userId, weekStart, { day, mealType, recipeId }) {
      const id = await planId(userId, weekStart, true);
      const [r] = await pool.query(
        'INSERT INTO meal_plan_items (plan_id, recipe_id, day_of_week, meal_type) VALUES (?, ?, ?, ?)',
        [id, recipeId, day, mealType]
      );
      return r.insertId;
    },

    /** Only removes an item from the user's OWN plan. @returns true if something was removed */
    async removeItem(userId, itemId) {
      const [r] = await pool.query(
        `DELETE mpi FROM meal_plan_items mpi JOIN meal_plans mp ON mp.id = mpi.plan_id
          WHERE mpi.id = ? AND mp.user_id = ?`,
        [itemId, userId]
      );
      return r.affectedRows > 0;
    },
  };
};
