// users + consents tables.
module.exports = (pool) => ({
  async findByEmail(email) {
    const [rows] = await pool.query(
      `SELECT id, full_name AS fullName, email, password_hash AS passwordHash, role, status,
              must_change_password AS mustChangePassword
         FROM users WHERE email = ?`,
      [email]
    );
    return rows[0] ? { ...rows[0], mustChangePassword: Boolean(rows[0].mustChangePassword) } : null;
  },

  async findById(id) {
    const [rows] = await pool.query(
      `SELECT u.id, u.full_name AS fullName, u.email, u.role, u.status, u.birth_year AS birthYear, u.sex,
              u.must_change_password AS mustChangePassword, p.version AS photoVersion
         FROM users u LEFT JOIN user_photos p ON p.user_id = u.id
        WHERE u.id = ?`,
      [id]
    );
    return rows[0] ? { ...rows[0], mustChangePassword: Boolean(rows[0].mustChangePassword) } : null;
  },

  /** Profile photo: { contentType, data (Buffer) } or null. */
  async getPhoto(userId) {
    const [rows] = await pool.query('SELECT content_type AS contentType, data FROM user_photos WHERE user_id = ?', [userId]);
    return rows[0] || null;
  },

  /** Saves (or replaces) the profile photo; the version goes up so the apps load the new one. */
  async savePhoto(userId, contentType, data) {
    await pool.query(
      `INSERT INTO user_photos (user_id, content_type, data) VALUES (?, ?, ?)
       ON DUPLICATE KEY UPDATE content_type = VALUES(content_type), data = VALUES(data), version = version + 1`,
      [userId, contentType, data]
    );
  },

  async deletePhoto(userId) {
    await pool.query('DELETE FROM user_photos WHERE user_id = ?', [userId]);
  },

  /** @returns the new user id */
  async create({ fullName, email, passwordHash, birthYear = null, sex = null }) {
    const [r] = await pool.query(
      'INSERT INTO users (full_name, email, password_hash, birth_year, sex) VALUES (?, ?, ?, ?, ?)',
      [fullName, email, passwordHash, birthYear, sex]
    );
    return r.insertId;
  },

  /** Personal info from the Profile screen. Only the fields that are given are changed. */
  async updatePersonal(id, { fullName, email, birthYear, sex }) {
    const columns = { full_name: fullName, email, birth_year: birthYear, sex };
    const given = Object.entries(columns).filter(([, value]) => value !== undefined);
    if (!given.length) return;
    await pool.query(`UPDATE users SET ${given.map(([col]) => `${col} = ?`).join(', ')} WHERE id = ?`, [
      ...given.map(([, value]) => value),
      id,
    ]);
  },

  async touchLogin(id) {
    await pool.query('UPDATE users SET last_login_at = NOW() WHERE id = ?', [id]);
  },

  async addConsent(userId, purpose, granted) {
    await pool.query('INSERT INTO consents (user_id, purpose, granted) VALUES (?, ?, ?)', [userId, purpose, granted ? 1 : 0]);
  },

  /** The latest answer counts (a user can withdraw consent later). */
  async hasConsent(userId, purpose) {
    const [rows] = await pool.query(
      'SELECT granted FROM consents WHERE user_id = ? AND purpose = ? ORDER BY granted_at DESC, id DESC LIMIT 1',
      [userId, purpose]
    );
    return Boolean(rows[0] && rows[0].granted);
  },
});
