const router = require('express').Router();
const multer = require('multer');
const auth = require('../middleware/auth');
const { asyncHandler, httpError } = require('../utils/asyncHandler');
const profile = require('../controllers/profile.controller');

router.use(auth);

// The profile photo arrives as form data in the "photo" field. The app makes it small first (512 px).
const photoUpload = multer({ storage: multer.memoryStorage(), limits: { fileSize: 2 * 1024 * 1024, files: 1 } });
function readPhoto(req, res, next) {
  photoUpload.single('photo')(req, res, (err) => {
    if (!err) return next();
    if (err.code === 'LIMIT_FILE_SIZE') return next(httpError(413, 'The photo is too big (2 MB at most).'));
    return next(httpError(400, 'Send the photo as form data in the "photo" field.'));
  });
}

// Own profile + health: { id, fullName, email, role, healthConsent, health: { conditions, allergies, preferences } }
router.get('/', asyncHandler(profile.getProfile));

// Update personal info: { fullName, email, birthYear, sex } (any of them) -> the profile
router.put('/', asyncHandler(profile.updatePersonal));

// Save conditions, allergies, preferences (Objective 8). Uses the same words as the app's options.
// { conditions: ['Diabetes'], allergies: ['Peanuts'], preferences: ['Low Sodium'] }  (needs health consent)
router.put('/health', asyncHandler(profile.saveHealth));

// Profile photo: GET -> the picture (404 when none), PUT (form data "photo": JPG/PNG/WebP, 2 MB at most) and
// DELETE -> the profile. The profile's photoVersion goes up on every new photo (null = no photo).
router.get('/photo', asyncHandler(profile.getPhoto));
router.put('/photo', readPhoto, asyncHandler(profile.savePhoto));
router.delete('/photo', asyncHandler(profile.deletePhoto));

// Record consent for health data: { granted: true }
router.post('/consent', asyncHandler(profile.saveConsent));

// Delete own account and data
router.delete('/', (req, res) => res.status(501).json({ error: 'Not implemented' }));

module.exports = router;
