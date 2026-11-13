const router = require('express').Router();
const auth = require('../middleware/auth');

router.use(auth);

// The user's shopping list. Items come from the meal plan (merged with services/shoppingList.service.js)
// and from "add missing ingredients" on scan results.
router.get('/', (req, res) => res.status(501).json({ error: 'Not implemented' }));

// Add an item or the missing ingredients of a recipe. Body: { ingredientId, amount, unit } or { recipeId, missingOnly: true }
router.post('/items', (req, res) => res.status(501).json({ error: 'Not implemented' }));

// Tick or untick an item. Body: { checked }
router.put('/items/:id', (req, res) => res.status(501).json({ error: 'Not implemented' }));

router.delete('/items/:id', (req, res) => res.status(501).json({ error: 'Not implemented' }));

module.exports = router;
