// The signed-in user's profile and health data (conditions, allergies, diet preferences).
const { httpError } = require('../utils/asyncHandler');
const { readPersonal } = require('../utils/personal');
const vocab = require('../services/rules/vocabulary.service');

const HEALTH_CONSENT = 'health_data';

/** Database codes -> what the apps show (same words as the onboarding / Profile options). */
function healthJson(h) {
  return {
    conditions: h.conditions,
    allergies: vocab.allergyOptions(h.allergens),
    preferences: vocab.preferenceOptions(h.preferences),
  };
}

// GET /api/profile
async function getProfile(req, res) {
  const { repos } = req.app.locals;
  const user = await repos.users.findById(req.user.id);
  if (!user) throw httpError(404, 'Account not found.');
  const [health, consent] = await Promise.all([
    repos.profile.getHealth(user.id),
    repos.users.hasConsent(user.id, HEALTH_CONSENT),
  ]);
  res.json({ ...user, healthConsent: consent, health: healthJson(health) });
}

// PUT /api/profile  { fullName, email, birthYear, sex }  (any of them)
async function updatePersonal(req, res) {
  const { repos } = req.app.locals;
  const b = req.body || {};
  const changes = readPersonal({ fullName: b.fullName, email: b.email, birthYear: b.birthYear, sex: b.sex });
  if (changes.email) {
    const other = await repos.users.findByEmail(changes.email);
    if (other && other.id !== req.user.id) throw httpError(409, 'Another account already uses this email.');
  }

  await repos.users.updatePersonal(req.user.id, changes);
  return getProfile(req, res);
}

// PUT /api/profile/health  { conditions: ['Diabetes'], allergies: ['Peanuts'], preferences: ['Low Sodium'] }
// A list that is left out keeps its saved value. Send [] (or ['None']) to clear it.
async function saveHealth(req, res) {
  const { repos } = req.app.locals;
  const userId = req.user.id;
  if (!(await repos.users.hasConsent(userId, HEALTH_CONSENT))) {
    throw httpError(403, 'Please agree to the health data consent first (POST /api/profile/consent).');
  }

  const b = req.body || {};
  for (const field of ['conditions', 'allergies', 'preferences']) {
    if (b[field] !== undefined && !Array.isArray(b[field])) throw httpError(400, `${field} must be a list.`);
  }

  const current = await repos.profile.getHealth(userId);
  const conditions = b.conditions ? vocab.conditionNames(b.conditions) : { names: current.conditions, unknown: [] };
  const allergies = b.allergies ? vocab.allergyCodes(b.allergies) : { codes: current.allergens, unknown: [] };
  const preferences = b.preferences ? vocab.preferenceCodes(b.preferences) : { codes: current.preferences, unknown: [] };
  // Nothing is saved if one option is not known (the user's other choices stay as they were).
  const unknown = [...conditions.unknown, ...allergies.unknown, ...preferences.unknown];
  if (unknown.length) throw httpError(400, `Unknown option: ${unknown.map((u) => String(u).slice(0, 40)).join(', ')}`);

  const saved = {
    conditions: conditions.names,
    allergens: allergies.codes,
    preferences: preferences.codes,
  };
  await repos.profile.saveHealth(userId, saved);
  res.json({ health: healthJson(await repos.profile.getHealth(userId)) });
}

// POST /api/profile/consent  { granted: true }   (purpose defaults to health data)
async function saveConsent(req, res) {
  const { repos } = req.app.locals;
  const b = req.body || {};
  if (typeof b.granted !== 'boolean') throw httpError(400, 'granted must be true or false.');
  const purpose = b.purpose === undefined ? HEALTH_CONSENT : b.purpose;
  if (typeof purpose !== 'string' || !/^[a-z_]{1,80}$/.test(purpose)) {
    throw httpError(400, 'purpose must be a short code like health_data.');
  }
  await repos.users.addConsent(req.user.id, purpose, b.granted);
  res.status(201).json({ purpose, granted: b.granted });
}

module.exports = { getProfile, updatePersonal, saveHealth, saveConsent };
