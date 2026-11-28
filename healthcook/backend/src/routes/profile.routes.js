const router = require('express').Router();
const auth = require('../middleware/auth');
const { asyncHandler } = require('../utils/asyncHandler');
const profile = require('../controllers/profile.controller');

router.use(auth);

// Own profile + health: { id, fullName, email, role, healthConsent, health: { conditions, allergies, preferences } }
router.get('/', asyncHandler(profile.getProfile));

// Update personal info: { fullName, email, birthYear, sex } (any of them) -> the profile
router.put('/', asyncHandler(profile.updatePersonal));

// Save conditions, allergies, preferences (Objective 8). Uses the same words as the app's options.
// { conditions: ['Diabetes'], allergies: ['Peanuts'], preferences: ['Low Sodium'] }  (needs health consent)
router.put('/health', asyncHandler(profile.saveHealth));

// Record consent for health data: { granted: true }
router.post('/consent', asyncHandler(profile.saveConsent));

// Delete own account and data
router.delete('/', (req, res) => res.status(501).json({ error: 'Not implemented' }));

module.exports = router;
