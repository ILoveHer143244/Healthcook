// Roles: user, admin, super_admin, reviewer
// Usage: router.post('/staff', auth, requireRole('super_admin'), handler)
module.exports = function requireRole(...allowed) {
  return (req, res, next) => {
    if (!req.user || !allowed.includes(req.user.role)) {
      return res.status(403).json({ error: 'You do not have access to this' });
    }
    next();
  };
};
