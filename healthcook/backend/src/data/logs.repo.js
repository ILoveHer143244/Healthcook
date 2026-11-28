// system_logs: what the Admin "Logs" page will show. Never put health data in a log.
module.exports = (pool) => ({
  /** level: info | success | warning | error */
  async add(level, source, event, userId = null) {
    await pool.query('INSERT INTO system_logs (level, source, event, user_id) VALUES (?, ?, ?, ?)', [
      level,
      source,
      event,
      userId,
    ]);
  },
});
