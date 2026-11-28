const router = require('express').Router();
const auth = require('../middleware/auth');
const { asyncHandler } = require('../utils/asyncHandler');
const recipes = require('../controllers/recipes.controller');

router.use(auth);

// Recipe Library. Query: q, category, difficulty, maxMinutes, label, safeOnly=true (Objectives 3, 7)
// Each recipe has labels, highIn, and this user's warnings / isFlagged (rules).
router.get('/', asyncHandler(recipes.listRecipes));

// Scan results / "Get Recipes". Body: { ingredients: ['Ampalaya', ...] } and/or { ingredientIds: [] }
// -> { recommended: [...safe, ML-ranked], flagged: [...with warnings], mlUsed }   Objective 1
// Uses services/recommendation.service.js (rules decide what is safe, ML decides the order).
router.post('/match', asyncHandler(recipes.matchRecipes));

// Detail: ingredients (amounts, allergens), steps, nutrition, labels, allergy + condition warnings
router.get('/:id', asyncHandler(recipes.getRecipe));

module.exports = router;
