const router = require('express').Router();
const auth = require('../middleware/auth');

router.use(auth);

// Own profile
router.get('/', (req, res) => res.status(501).json({ error: 'Not implemented' }));

// Update personal info
router.put('/', (req, res) => res.status(501).json({ error: 'Not implemented' }));

// Save conditions, allergies, preferences (Objective 8)
router.put('/health', (req, res) => res.status(501).json({ error: 'Not implemented' }));

// Record consent for health data
router.post('/consent', (req, res) => res.status(501).json({ error: 'Not implemented' }));

// Delete own account and data
router.delete('/', (req, res) => res.status(501).json({ error: 'Not implemented' }));

module.exports = router;
