// Checks that the backend can reach MySQL with the values in backend/.env.
// Usage:  npm run check:db
require('dotenv').config({ path: require('path').join(__dirname, '..', '.env') });
const pool = require('../src/config/db');

async function main() {
  const [[{ tables }]] = await pool.query(
    'SELECT COUNT(*) AS tables FROM information_schema.tables WHERE table_schema = ?',
    [process.env.DB_NAME]
  );
  console.log(`Connected to ${process.env.DB_NAME} on ${process.env.DB_HOST}:${process.env.DB_PORT || 3306}`);
  console.log(`Tables found: ${tables}`);
  process.exit(0);
}

main().catch((e) => {
  console.error('Could not connect:', e.message);
  process.exit(1);
});
