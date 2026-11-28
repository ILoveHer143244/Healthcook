const router = require('express').Router();
const auth = require('../middleware/auth');
const { asyncHandler } = require('../utils/asyncHandler');
const plans = require('../controllers/mealPlans.controller');

router.use(auth);

// Current week plan (?weekStart=YYYY-MM-DD for another week)
router.get('/', asyncHandler(plans.getWeek));

// Add a recipe to a day/meal: { day: 0-6, mealType, recipeId } -> 201 { item, warnings }
router.post('/items', asyncHandler(plans.addItem));

// Remove an item
router.delete('/items/:id', asyncHandler(plans.removeItem));

// Auto-generate a plan: fills empty slots with SAFE recipes only (services/rules/mealPlanner.service.js)
router.post('/generate', asyncHandler(plans.generate));

// OPTIONAL: Mark as eaten (sets meal_plan_items.is_eaten). Keep it tiny; this is not a full tracker.
router.put('/items/:id/eaten', (req, res) => res.status(501).json({ error: 'Not implemented' }));

module.exports = router;
