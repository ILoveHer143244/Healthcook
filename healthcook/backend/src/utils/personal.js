// Checks the personal info the apps send (POST /auth/register and PUT /profile).
// The limits are the users table's column sizes, so MySQL never has to reject (or cut) a value.
const { httpError } = require('./asyncHandler');

const EMAIL = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;

/**
 * Returns only the fields that are in `b`, cleaned: { fullName, email, birthYear, sex }.
 * birthYear and sex may be null (not given). Throws a 400 with a message the app can show.
 */
function readPersonal(b = {}) {
  const out = {};

  if (b.fullName !== undefined) {
    out.fullName = String(b.fullName ?? '').trim();
    if (!out.fullName) throw httpError(400, 'Please enter your name.');
    if (out.fullName.length > 120) throw httpError(400, 'The name is too long (120 characters at most).');
  }

  if (b.email !== undefined) {
    out.email = String(b.email ?? '').trim().toLowerCase();
    if (!EMAIL.test(out.email) || out.email.length > 160) throw httpError(400, 'Please enter a valid email address.');
  }

  if (b.birthYear !== undefined) {
    if (b.birthYear === null || b.birthYear === '') {
      out.birthYear = null;
    } else {
      const year = Number(b.birthYear);
      if (!Number.isInteger(year) || year < 1900 || year > new Date().getFullYear()) {
        throw httpError(400, 'Birth year is not valid.');
      }
      out.birthYear = year;
    }
  }

  if (b.sex !== undefined) {
    out.sex = b.sex === null || String(b.sex).trim() === '' ? null : String(b.sex).trim();
    if (out.sex && out.sex.length > 20) throw httpError(400, 'Gender is too long (20 characters at most).');
  }

  return out;
}

module.exports = { readPersonal };
