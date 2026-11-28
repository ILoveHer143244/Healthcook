// Register and log in (mobile app and web use the same endpoints).
const bcrypt = require('bcrypt');
const jwt = require('jsonwebtoken');
const { httpError } = require('../utils/asyncHandler');
const { readPersonal } = require('../utils/personal');

function signToken(user) {
  if (!process.env.JWT_SECRET) throw httpError(500, 'JWT_SECRET is not set in backend/.env');
  return jwt.sign({ id: user.id, role: user.role }, process.env.JWT_SECRET, { expiresIn: '7d' });
}

const publicUser = (u) => ({ id: u.id, fullName: u.fullName, email: u.email, role: u.role });

/** Logging must never break a login, so errors are only printed. */
async function log(repos, level, event, userId) {
  try {
    await repos.logs.add(level, 'Auth', event, userId);
  } catch (err) {
    console.error('Could not write system log:', err.message);
  }
}

// POST /api/auth/register
// { fullName | firstName + lastName, email, password, healthConsent: true/false }
async function register(req, res) {
  const { repos } = req.app.locals;
  const b = req.body || {};
  const { fullName, email, birthYear = null, sex = null } = readPersonal({
    fullName: b.fullName || [b.firstName, b.lastName].filter(Boolean).join(' '),
    email: b.email ?? '',
    birthYear: b.birthYear,
    sex: b.sex,
  });
  const password = String(b.password || '');

  if (password.length < 8) throw httpError(400, 'The password needs at least 8 characters.');
  // bcrypt only uses the first 72 bytes; a longer password would silently match any password with the same start.
  if (Buffer.byteLength(password) > 72) throw httpError(400, 'The password is too long (72 characters at most).');
  if (await repos.users.findByEmail(email)) throw httpError(409, 'An account with this email already exists.');

  const passwordHash = await bcrypt.hash(password, 12);
  const id = await repos.users.create({ fullName, email, passwordHash, birthYear, sex });
  if (b.healthConsent !== undefined) await repos.users.addConsent(id, 'health_data', Boolean(b.healthConsent));
  await log(repos, 'info', 'New user registered', id);

  const user = { id, fullName, email, role: 'user' };
  res.status(201).json({ token: signToken(user), user });
}

// POST /api/auth/login  { email, password } -> { token, role, mustChangePassword, user }
async function login(req, res) {
  const { repos } = req.app.locals;
  const email = String((req.body || {}).email || '').trim().toLowerCase();
  const password = String((req.body || {}).password || '');

  const user = email ? await repos.users.findByEmail(email) : null;
  const ok = user ? await bcrypt.compare(password, user.passwordHash) : false;
  if (!ok) {
    await log(repos, 'warning', 'Failed login attempt', user ? user.id : null);
    throw httpError(401, 'Wrong email or password.');
  }
  if (user.status !== 'active') {
    await log(repos, 'warning', `Login blocked (${user.status} account)`, user.id);
    throw httpError(403, `This account is ${user.status}.`);
  }

  await repos.users.touchLogin(user.id);
  await log(repos, 'success', 'User login successful', user.id);
  res.json({
    token: signToken(user),
    role: user.role,
    mustChangePassword: user.mustChangePassword,
    user: publicUser(user),
  });
}

module.exports = { register, login };
