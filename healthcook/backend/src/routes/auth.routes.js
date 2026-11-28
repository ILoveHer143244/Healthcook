const router = require('express').Router();
const { asyncHandler } = require('../utils/asyncHandler');
const auth = require('../controllers/auth.controller');

// Create a user account + consent (Objective 9)
// { fullName | firstName + lastName, email, password (8+), healthConsent } -> 201 { token, user }
router.post('/register', asyncHandler(auth.register));

// Return { token, role, mustChangePassword }. The app opens the staff screens only for admin / super_admin / reviewer,
// and sends the user to Change password first when mustChangePassword is true. Updates last_login_at; logs to system_logs.
router.post('/login', asyncHandler(auth.login));

// Required at first login when users.must_change_password = 1
router.post('/change-password', (req, res) => res.status(501).json({ error: 'Not implemented' }));

// Send reset link / code
router.post('/forgot-password', (req, res) => res.status(501).json({ error: 'Not implemented' }));

// Set a new password
router.post('/reset-password', (req, res) => res.status(501).json({ error: 'Not implemented' }));

module.exports = router;
