const router = require('express').Router();
const auth = require('../middleware/auth');

router.use(auth);

// List/search. Query: q, label, difficulty, maxMinutes, category (Objectives 3, 7)
router.get('/', (req, res) => res.status(501).json({ error: 'Not implemented' }));

// Body: { ingredientIds: [] } -> { recommended: [...ML-ranked safe recipes], flagged: [...with warnings], mlUsed }
// Use services/recommendation.service.js (rules decide what is safe, ML decides the order). Objective 1
router.post('/match', (req, res) => res.status(501).json({ error: 'Not implemented' }));

// Detail: ingredients, steps, nutrition, labels, allergy + condition warnings
router.get('/:id', (req, res) => res.status(501).json({ error: 'Not implemented' }));

module.exports = router;
