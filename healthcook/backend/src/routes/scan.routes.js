const router = require('express').Router();
const auth = require('../middleware/auth');
const upload = require('../middleware/upload');

router.use(auth);

// Objective 2. multipart field "image" -> forward to ML service POST /detect
// -> map class names to ingredient rows -> return [{ id, name, localName, confidence, notSure }]
// The image stays in memory and is NOT stored by default.
router.post('/detect', upload.single('image'), (req, res) => res.status(501).json({ error: 'Not implemented' }));

// OPTIONAL / PLANNED: store the user's corrections to detections (only with consent).
router.post('/feedback', (req, res) => res.status(501).json({ error: 'Not implemented' }));

module.exports = router;
