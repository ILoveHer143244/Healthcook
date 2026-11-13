const router = require('express').Router();
const auth = require('../middleware/auth');

router.use(auth);

// Current week plan
router.get('/', (req, res) => res.status(501).json({ error: 'Not implemented' }));

// Add a recipe to a day/meal
router.post('/items', (req, res) => res.status(501).json({ error: 'Not implemented' }));

// Remove an item
router.delete('/items/:id', (req, res) => res.status(501).json({ error: 'Not implemented' }));

// Auto-generate a plan
router.post('/generate', (req, res) => res.status(501).json({ error: 'Not implemented' }));

// OPTIONAL: Mark as eaten (sets meal_plan_items.is_eaten). Keep it tiny; this is not a full tracker.
router.put('/items/:id/eaten', (req, res) => res.status(501).json({ error: 'Not implemented' }));

module.exports = router;
