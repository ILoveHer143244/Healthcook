const router = require('express').Router();
const auth = require('../middleware/auth');

router.use(auth);

// List the user's saved recipes
router.get('/', (req, res) => res.status(501).json({ error: 'Not implemented' }));

// Save a recipe for later. Body: { recipeId }  (from scan results or recipe detail)
router.post('/', (req, res) => res.status(501).json({ error: 'Not implemented' }));

// Remove a saved recipe
router.delete('/:recipeId', (req, res) => res.status(501).json({ error: 'Not implemented' }));

module.exports = router;
