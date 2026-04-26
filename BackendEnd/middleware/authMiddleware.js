const jwt = require('jsonwebtoken');

// ─────────────────────────────────────────
// verifyToken
// Checks every protected request for a
// valid JWT in the Authorization header
// ─────────────────────────────────────────
const verifyToken = (req, res, next) => {
    try {
        // Header must look like: Authorization: Bearer <token>
        const authHeader = req.headers['authorization'];

        if (!authHeader)
            return res.status(401).json({ error: 'Access denied. No token provided.' });

        const token = authHeader.split(' ')[1]; // grab part after "Bearer "

        if (!token)
            return res.status(401).json({ error: 'Access denied. Token missing.' });

        // Verify and decode the token
        const decoded = jwt.verify(token, process.env.JWT_SECRET);

        // Attach decoded user info to request
        // Now any controller can access req.user.userID, req.user.role etc.
        req.user = decoded;

        next(); // token is valid, move to next middleware or controller

    } catch (err) {
        if (err.name === 'TokenExpiredError')
            return res.status(401).json({ error: 'Token expired. Please login again.' });

        if (err.name === 'JsonWebTokenError')
            return res.status(401).json({ error: 'Invalid token.' });

        return res.status(500).json({ error: err.message });
    }
};

module.exports = { verifyToken };