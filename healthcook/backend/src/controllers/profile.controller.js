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

/** The picture type from the first bytes of the file (the name and the browser's type can be wrong). */
function imageType(buf) {
  if (buf.length > 3 && buf[0] === 0xff && buf[1] === 0xd8 && buf[2] === 0xff) return 'image/jpeg';
  if (buf.length > 8 && buf.subarray(0, 8).equals(Buffer.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]))) {
    return 'image/png';
  }
  if (buf.length > 12 && buf.toString('ascii', 0, 4) === 'RIFF' && buf.toString('ascii', 8, 12) === 'WEBP') return 'image/webp';
  return null;
}

// GET /api/profile/photo -> the picture itself (404 when the user has none)
async function getPhoto(req, res) {
  const photo = await req.app.locals.repos.users.getPhoto(req.user.id);
  if (!photo) throw httpError(404, 'No profile photo yet.');
  res.set({ 'Content-Type': photo.contentType, 'Cache-Control': 'private, no-cache', 'X-Content-Type-Options': 'nosniff' });
  res.send(photo.data);
}

// PUT /api/profile/photo  (form data, the picture in the "photo" field) -> the profile, with the new photoVersion
async function savePhoto(req, res) {
  if (!req.file || !req.file.buffer.length) throw httpError(400, 'Choose a photo first.');
  const type = imageType(req.file.buffer);
  if (!type) throw httpError(400, 'Please choose a JPG, PNG or WebP photo.');
  await req.app.locals.repos.users.savePhoto(req.user.id, type, req.file.buffer);
  return getProfile(req, res);
}

// DELETE /api/profile/photo -> the profile, without a photo
async function deletePhoto(req, res) {
  await req.app.locals.repos.users.deletePhoto(req.user.id);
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

module.exports = { getProfile, updatePersonal, saveHealth, saveConsent, getPhoto, savePhoto, deletePhoto };
