const { getPool, sql } = require('../config/db');
const jwt    = require('jsonwebtoken');
const bcrypt = require('bcryptjs');

// ─────────────────────────────────────────
// Helper — password validation (JS side)
// ─────────────────────────────────────────
const validatePassword = (password) => {
    if (!password || password.length < 8)
        return 'Password must be at least 8 characters.';
    if (!/[A-Z]/.test(password))
        return 'Password must contain an uppercase letter.';
    if (!/[a-z]/.test(password))
        return 'Password must contain a lowercase letter.';
    if (!/[0-9]/.test(password))
        return 'Password must contain a digit.';
    return null;
};

// ─────────────────────────────────────────
// Helper — generate JWT token
// ─────────────────────────────────────────
const generateToken = (user) => {
    return jwt.sign(
        {
            userID: Number(user.UserID),
            email:  user.Email,
            role:   user.UserType
        },
        process.env.JWT_SECRET,
        { expiresIn: process.env.JWT_EXPIRES_IN }
    );
};

// ─────────────────────────────────────────
// POST /api/auth/register
// Guest self-signup — no auth needed
// ─────────────────────────────────────────
const register = async (req, res) => {
    try {
        const { firstName, middleName, lastName, email, phone, password } = req.body;

        if (!firstName || !lastName || !email || !phone || !password)
            return res.status(400).json({ error: 'All fields are required except middle name' });

        const validationError = validatePassword(password);
        if (validationError)
            return res.status(400).json({ error: validationError });

        const hashedPassword = await bcrypt.hash(password, 10);

        const pool = await getPool();
        const result = await pool.request()
            .input('firstName',  sql.VarChar(20),  firstName)
            .input('middleName', sql.VarChar(20),  middleName || null)
            .input('lastName',   sql.VarChar(20),  lastName)
            .input('email',      sql.VarChar(50),  email)
            .input('phone',      sql.VarChar(15),  phone)
            .input('password',   sql.VarChar(255), hashedPassword)
            .query(`
                EXEC sp_addingUser
                    @firstName  = @firstName,
                    @middleName = @middleName,
                    @lastName   = @lastName,
                    @email      = @email,
                    @phone      = @phone,
                    @password   = @password
            `);

        const newUserID = result.recordset?.[0]?.NewUserID;
        return res.status(201).json({ message: 'Registration successful', userID: newUserID });

    } catch (err) {
        if (err.message.includes('already exists'))
            return res.status(400).json({ error: 'An account with this email already exists.' });
        if (err.message.includes('Associated statement') ||
            err.message.includes('not prepared'))
            return res.status(400).json({ error: 'Registration failed. Please check your details.' });
        return res.status(400).json({ error: err.message });
    }
};

// ─────────────────────────────────────────
// POST /api/auth/login
// Works for both Member and Admin
// ─────────────────────────────────────────
const login = async (req, res) => {
    try {
        const { email, password } = req.body;

        if (!email || !password)
            return res.status(400).json({ error: 'Email and password are required' });

        const pool = await getPool();

        // Step 1 — get user profile by email using SP
        const userResult = await pool.request()
            .input('Email', sql.VarChar(50), email)
            .execute('sp_getUserByEmail');

        if (!userResult.recordset || userResult.recordset.length === 0)
            return res.status(401).json({ error: 'Invalid email or password' });

        const user = userResult.recordset[0];

        // Step 2 — check if suspended
        if (user.Status === 'Suspended')
            return res.status(403).json({ error: 'Your account is suspended. Contact admin.' });

        // Step 3 — get hashed password using SP
        const hashResult = await pool.request()
            .input('UserID', sql.Int, user.UserID)
            .execute('sp_getPasswordByUserID');

        if (!hashResult.recordset || hashResult.recordset.length === 0)
            return res.status(401).json({ error: 'Invalid email or password' });

        // Step 4 — bcrypt compare (must happen in JS, cannot be done in SQL)
        const passwordMatch = await bcrypt.compare(password, hashResult.recordset[0].Password);
        if (!passwordMatch)
            return res.status(401).json({ error: 'Invalid email or password' });

        // Step 5 — generate token
        const token = generateToken(user);

        return res.status(200).json({
            message: 'Login successful',
            token,
            user: {
                userID:    user.UserID,
                firstName: user.FirstName,
                lastName:  user.LastName,
                email:     user.Email,
                role:      user.UserType
            }
        });

    } catch (err) {
        if (err.message.includes('User not found') ||
            err.message.includes('Associated statement') ||
            err.message.includes('not prepared'))
            return res.status(401).json({ error: 'Invalid email or password' });

        return res.status(500).json({ error: err.message });
    }
};

// ─────────────────────────────────────────
// POST /api/auth/logout
// JWT is stateless — frontend deletes token
// ─────────────────────────────────────────
const logout = async (req, res) => {
    return res.status(200).json({ message: 'Logged out successfully' });
};

module.exports = { register, login, logout };