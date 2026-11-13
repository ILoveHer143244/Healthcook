const router = require('express').Router();
const auth = require('../middleware/auth');

router.use(auth);

// Heart, kidneys, lungs, liver
router.get('/organs', (req, res) => res.status(501).json({ error: 'Not implemented' }));

// Function, risks, practices, plus dishes ranked by mlClient.suggestFoods against the dietitian-approved
// organ_target_profiles (Objective 4/5). Dishes with unsafe flags for the user are not suggested.
router.get('/organs/:id', (req, res) => res.status(501).json({ error: 'Not implemented' }));

// Condition detail page
router.get('/conditions/:id', (req, res) => res.status(501).json({ error: 'Not implemented' }));

module.exports = router;
