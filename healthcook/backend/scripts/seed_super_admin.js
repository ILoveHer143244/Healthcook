// Creates the FIRST super_admin directly in the database (there is no public staff sign-up).
// Usage:  node scripts/seed_super_admin.js <email> <temporary-password> "<full name>"
// The account must change its password at first login (must_change_password = 1).
require('dotenv').config({ path: require('path').join(__dirname, '..', '.env') });
const bcrypt = require('bcrypt');
const pool = require('../src/config/db');

async function main() {
  const [email, password, name] = process.argv.slice(2);
  if (!email || !password) {
    console.log('Usage: node scripts/seed_super_admin.js <email> <temporary-password> "<full name>"');
    process.exit(1);
  }
  const hash = await bcrypt.hash(password, 12);
  await pool.query(
    "INSERT INTO users (full_name, email, password_hash, role, must_change_password) VALUES (?, ?, ?, 'super_admin', 1)",
    [name || 'Super Admin', email, hash]
  );
  console.log('Super-admin created:', email);
  process.exit(0);
}

main().catch((e) => {
  console.error(e.message);
  process.exit(1);
});
