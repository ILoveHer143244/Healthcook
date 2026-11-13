const router = require('express').Router();
const auth = require('../middleware/auth');
const requireRole = require('../middleware/role');

const notYet = (req, res) => res.status(501).json({ error: 'Not implemented' });

router.use(auth);

// ---- Dietitian reviewer: review queue only ----
router.get('/review/recipes', requireRole('reviewer', 'admin', 'super_admin'), notYet);   // pending recipes
router.put('/review/recipes/:id', requireRole('reviewer'), notYet);                       // approve / return with comment

// ---- Admin + Super-admin ----
const staff = requireRole('admin', 'super_admin');
router.get('/stats', staff, notYet);              // dashboard + analytics (aggregated, no health data)
router.get('/users', staff, notYet);              // list users (never return health conditions/allergies)
router.put('/users/:id/status', staff, notYet);   // deactivate / ban (prefer over delete)
router.get('/logs', staff, notYet);

router.get('/recipes', staff, notYet);
router.post('/recipes', staff, notYet);           // Add recipe (ingredients, steps, nutrition, labels, allergens)
router.put('/recipes/:id', staff, notYet);
router.get('/ingredients', staff, notYet);
router.post('/ingredients', staff, notYet);
router.put('/ingredients/:id', staff, notYet);
router.get('/wellness', staff, notYet);
router.put('/wellness/:id', staff, notYet);

// ---- Super-admin ONLY: staff accounts ----
// Creates admin/reviewer with a temporary password and must_change_password = 1.
router.get('/staff', requireRole('super_admin'), notYet);
router.post('/staff', requireRole('super_admin'), notYet);
router.put('/staff/:id', requireRole('super_admin'), notYet);   // change role / deactivate

module.exports = router;
