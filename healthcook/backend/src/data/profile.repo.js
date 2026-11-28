// Health profile: user_conditions, user_allergens, user_preferences.
// Stores database codes (see services/rules/vocabulary.service.js), e.g. allergens ['crustacean', 'mollusc'].
module.exports = (pool) => ({
  /** @returns { conditions: ['Diabetes'], allergens: ['peanut'], preferences: ['low_sodium'] } */
  async getHealth(userId) {
    const [conditions] = await pool.query(
      `SELECT c.name FROM user_conditions uc JOIN conditions c ON c.id = uc.condition_id
        WHERE uc.user_id = ? ORDER BY c.name`,
      [userId]
    );
    const [allergens] = await pool.query(
      `SELECT a.name FROM user_allergens ua JOIN allergens a ON a.id = ua.allergen_id
        WHERE ua.user_id = ? ORDER BY a.name`,
      [userId]
    );
    const [preferences] = await pool.query(
      'SELECT preference FROM user_preferences WHERE user_id = ? ORDER BY preference',
      [userId]
    );
    return {
      conditions: conditions.map((r) => r.name),
      allergens: allergens.map((r) => r.name),
      preferences: preferences.map((r) => r.preference),
    };
  },

  /** Replaces the three lists in one transaction. */
  async saveHealth(userId, { conditions, allergens, preferences }) {
    const conn = await pool.getConnection();
    try {
      await conn.beginTransaction();

      await conn.query('DELETE FROM user_conditions WHERE user_id = ?', [userId]);
      for (const name of conditions) {
        // A condition the user picked but the dietitian has no rules for yet is still saved (it just never flags).
        await conn.query('INSERT IGNORE INTO conditions (name) VALUES (?)', [name]);
        await conn.query(
          'INSERT INTO user_conditions (user_id, condition_id) SELECT ?, id FROM conditions WHERE name = ?',
          [userId, name]
        );
      }

      await conn.query('DELETE FROM user_allergens WHERE user_id = ?', [userId]);
      for (const name of allergens) {
        await conn.query('INSERT IGNORE INTO allergens (name) VALUES (?)', [name]);
        await conn.query(
          'INSERT INTO user_allergens (user_id, allergen_id) SELECT ?, id FROM allergens WHERE name = ?',
          [userId, name]
        );
      }

      await conn.query('DELETE FROM user_preferences WHERE user_id = ?', [userId]);
      for (const p of preferences) {
        await conn.query('INSERT INTO user_preferences (user_id, preference) VALUES (?, ?)', [userId, p]);
      }

      await conn.commit();
    } catch (err) {
      await conn.rollback();
      throw err;
    } finally {
      conn.release();
    }
  },
});
