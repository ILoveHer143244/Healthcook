const router = require('express').Router();
const auth = require('../middleware/auth');

router.use(auth);

// All ingredients, incl. input_mode (detect vs checklist) for the pantry checklist. Optional ?inputMode=checklist
router.get('/', (req, res) => res.status(501).json({ error: 'Not implemented' }));

// Ingredient Information screen: nutrition per 100 g, allergen group, animal_source, recipes that use it
router.get('/:id', (req, res) => res.status(501).json({ error: 'Not implemented' }));

module.exports = router;
