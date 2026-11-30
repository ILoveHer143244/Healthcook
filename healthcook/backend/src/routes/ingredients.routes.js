const router = require('express').Router();
const auth = require('../middleware/auth');
const { asyncHandler } = require('../utils/asyncHandler');
const ingredients = require('../controllers/ingredients.controller');

router.use(auth);

// All ingredients: description, nutrition per 100 g, allergens, input_mode (detect vs checklist).
// Query: q (name or description), category, inputMode=checklist
router.get('/', asyncHandler(ingredients.listIngredients));

// Ingredient Information screen: the same + the recipes that use it ({ id, name })
router.get('/:id', asyncHandler(ingredients.getIngredient));

module.exports = router;
