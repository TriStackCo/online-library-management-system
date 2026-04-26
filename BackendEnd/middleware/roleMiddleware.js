// ─────────────────────────────────────────
// isMember
// Runs AFTER verifyToken
// Allows only Members through
// ─────────────────────────────────────────
const isMember = (req, res, next) => {
    if (req.user.role !== 'Member')
        return res.status(403).json({ 
            error: 'Access denied. Members only.' 
        });
    next();
};

// ─────────────────────────────────────────
// isAdmin
// Runs AFTER verifyToken
// Allows only Admins through
// ─────────────────────────────────────────
const isAdmin = (req, res, next) => {
    if (req.user.role !== 'Admin')
        return res.status(403).json({ 
            error: 'Access denied. Admins only.' 
        });
    next();
};

// ─────────────────────────────────────────
// isMemberOrAdmin
// For routes both roles can access
// e.g. admin viewing a member's profile
// ─────────────────────────────────────────
const isMemberOrAdmin = (req, res, next) => {
    if (req.user.role !== 'Member' && req.user.role !== 'Admin')
        return res.status(403).json({ 
            error: 'Access denied.' 
        });
    next();
};

module.exports = { isMember, isAdmin, isMemberOrAdmin };