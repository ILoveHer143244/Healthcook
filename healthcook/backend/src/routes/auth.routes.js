const router = require('express').Router();

// Create a user account + consent (Objective 9)
router.post('/register', (req, res) => res.status(501).json({ error: 'Not implemented' }));

// Return { token, role, mustChangePassword }. The app opens the staff screens only for admin / super_admin / reviewer,
// and sends the user to Change password first when mustChangePassword is true. Update last_login_at; log to system_logs.
router.post('/login', (req, res) => res.status(501).json({ error: 'Not implemented' }));

// Required at first login when users.must_change_password = 1
router.post('/change-password', (req, res) => res.status(501).json({ error: 'Not implemented' }));

// Send reset link / code
router.post('/forgot-password', (req, res) => res.status(501).json({ error: 'Not implemented' }));

// Set a new password
router.post('/reset-password', (req, res) => res.status(501).json({ error: 'Not implemented' }));

module.exports = router;
