const { getPool, sql } = require('../config/db');
const bcrypt = require('bcryptjs');

const validatePassword = (password) => {
    if (!password || password.length < 8) return 'Password must be at least 8 characters.';
    if (!/[A-Z]/.test(password)) return 'Password must contain an uppercase letter.';
    if (!/[a-z]/.test(password)) return 'Password must contain a lowercase letter.';
    if (!/[0-9]/.test(password)) return 'Password must contain a digit.';
    return null;
};
// ─────────────────────────────────────────
// GET /api/member/profile
// View own profile
// ─────────────────────────────────────────
const viewProfile = async (req, res) => {
    try {
        const userID = req.user.userID;
        const pool = await getPool();

        const result = await pool.request()
            .input('UserId', sql.Int, userID)
            .execute('sp_viewProfile');

        if (!result.recordset || result.recordset.length === 0)
            return res.status(404).json({ error: 'Profile not found' });

        return res.status(200).json(result.recordset[0]);

    } catch (err) {
        return res.status(500).json({ error: err.message });
    }
};

// ─────────────────────────────────────────
// PATCH /api/member/profile
// Update own profile
// ─────────────────────────────────────────
const updateProfile = async (req, res) => {
    try {
        const userID = req.user.userID;
        const { firstName, middleName, lastName, phone, email, password } = req.body;

        let hashedPassword = null;
        if (password) {
            const validationError = validatePassword(password);
            if (validationError)
                return res.status(400).json({ error: validationError });
            hashedPassword = await bcrypt.hash(password, 10);
        }

        const pool = await getPool();
        await pool.request()
            .input('UserID',     sql.Int,     userID)
            .input('FirstName',  sql.VarChar, firstName     || null)
            .input('MiddleName', sql.VarChar, middleName    || null)
            .input('LastName',   sql.VarChar, lastName      || null)
            .input('Phone',      sql.VarChar, phone         || null)
            .input('Email',      sql.VarChar, email         || null)
            .input('Password',   sql.VarChar, hashedPassword)
            .input('updatedBy',  sql.Int,     userID)
            .execute('sp_updateProfile');

        return res.status(200).json({ message: 'Profile updated successfully' });

    } catch (err) {
        return res.status(400).json({ error: err.message });
    }
};

// ─────────────────────────────────────────
// GET /api/member/borrowed
// View currently borrowed books
// ─────────────────────────────────────────
const viewBorrowedBooks = async (req, res) => {
    try {
        const userID = req.user.userID;
        const pool = await getPool();

        const result = await pool.request()
            .input('UserID', sql.Int, userID)
            .execute('sp_viewBorrowedBooks');

        return res.status(200).json(result.recordset);

    } catch (err) {
        return res.status(500).json({ error: err.message });
    }
};

// ─────────────────────────────────────────
// GET /api/member/history
// View borrowing history + fines
// ─────────────────────────────────────────
const viewBorrowingHistory = async (req, res) => {
    try {
        const userID = req.user.userID;
        const pool = await getPool();

        const result = await pool.request()
            .input('UserID', sql.Int, userID)
            .execute('sp_viewBorrowingHistory');

        return res.status(200).json(result.recordset);

    } catch (err) {
        return res.status(500).json({ error: err.message });
    }
};

// ─────────────────────────────────────────
// GET /api/member/reservations
// View own reservations
// ─────────────────────────────────────────
const viewReservations = async (req, res) => {
    try {
        const userID = req.user.userID;
        const pool = await getPool();

        const result = await pool.request()
            .input('UserID', sql.Int, userID)
            .execute('sp_viewReservations');

        return res.status(200).json(result.recordset);

    } catch (err) {
        return res.status(500).json({ error: err.message });
    }
};

// ─────────────────────────────────────────
// GET /api/member/reviews
// View own reviews
// ─────────────────────────────────────────
const viewMyReviews = async (req, res) => {
    try {
        const userID = req.user.userID;
        const pool = await getPool();

        const result = await pool.request()
            .input('UserID', sql.Int, userID)
            .execute('sp_viewMyReviews');

        return res.status(200).json(result.recordset);

    } catch (err) {
        return res.status(500).json({ error: err.message });
    }
};

// ─────────────────────────────────────────
// GET /api/member/fines
// View own fines
// ─────────────────────────────────────────
const viewFines = async (req, res) => {
    try {
        const userID = req.user.userID;
        const pool = await getPool();

        const result = await pool.request()
            .input('UserID',     sql.Int,     userID)
            .input('PaidStatus', sql.VarChar, null)
            .input('FineType',   sql.VarChar, null)
            .execute('sp_getFines');

        return res.status(200).json(result.recordset);

    } catch (err) {
        return res.status(500).json({ error: err.message });
    }
};

// ─────────────────────────────────────────
// POST /api/member/borrow
// Borrow a book
// ─────────────────────────────────────────
const borrowBook = async (req, res) => {
    try {
        const userID = req.user.userID;
        const { bookID } = req.body;

        if (!bookID)
            return res.status(400).json({ error: 'bookID is required' });

        const pool = await getPool();

        await pool.request()
            .input('UserID', sql.Int, userID)
            .input('BookID', sql.Int, bookID)
            .execute('sp_borrowBook');

        return res.status(200).json({ message: 'Book borrowed successfully' });

    } catch (err) {
        if (err.message.includes('Associated statement') ||
            err.message.includes('not prepared')) {
            return res.status(400).json({ error: 'Unable to borrow. Book may be unavailable, non-borrowable, or borrowing limit reached.' });
        }
        return res.status(400).json({ error: err.message });
    }
};

// ─────────────────────────────────────────
// POST /api/member/return
// Return a book
// ─────────────────────────────────────────
const returnBook = async (req, res) => {
    try {
        const userID = req.user.userID;
        const { bookID } = req.body;

        if (!bookID)
            return res.status(400).json({ error: 'bookID is required' });

        const pool = await getPool();

        await pool.request()
            .input('UserID', sql.Int, userID)
            .input('BookID', sql.Int, bookID)
            .execute('sp_returnBook');

        return res.status(200).json({ message: 'Book returned successfully' });

    } catch (err) {
        if (err.message.includes('Associated statement') ||
            err.message.includes('not prepared')) {
            return res.status(400).json({ error: 'Unable to return. No active borrowed transaction found for this book.' });
        }
        return res.status(400).json({ error: err.message });
    }
};

// ─────────────────────────────────────────
// POST /api/member/reserve
// Reserve an unavailable book
// ─────────────────────────────────────────
const reserveBook = async (req, res) => {
    try {
        const userID = req.user.userID;
        const { bookID } = req.body;

        if (!bookID)
            return res.status(400).json({ error: 'bookID is required' });

        const pool = await getPool();

        await pool.request()
            .input('UserID', sql.Int, userID)
            .input('BookID', sql.Int, bookID)
            .execute('sp_reserveBook');

        return res.status(200).json({ message: 'Book reserved successfully' });

    } catch (err) {
        if (err.message.includes('Associated statement') ||
            err.message.includes('not prepared')) {
            return res.status(400).json({ error: 'Unable to reserve. Book may be available for direct borrowing or already reserved by you.' });
        }
        return res.status(400).json({ error: err.message });
    }
};

// ─────────────────────────────────────────
// DELETE /api/member/reservations/:id
// Cancel own reservation
// ─────────────────────────────────────────
const cancelReservation = async (req, res) => {
    try {
        const userID        = req.user.userID;
        const reservationID = parseInt(req.params.id);

        if (!reservationID)
            return res.status(400).json({ error: 'reservationID is required' });

        const pool = await getPool();

        await pool.request()
            .input('UserID',        sql.Int, userID)
            .input('ReservationID', sql.Int, reservationID)
            .execute('sp_cancelReservation');

        return res.status(200).json({ message: 'Reservation cancelled successfully' });

    } catch (err) {
        if (err.message.includes('Associated statement') ||
            err.message.includes('not prepared')) {
            return res.status(400).json({ error: 'Unable to cancel. Reservation not found, already cancelled, or not yours.' });
        }
        return res.status(400).json({ error: err.message });
    }
};

// ─────────────────────────────────────────
// POST /api/member/reviews
// Write a review after returning a book
// ─────────────────────────────────────────
const writeReview = async (req, res) => {
    try {
        const userID = req.user.userID;
        const { bookID, rating, reviewText } = req.body;

        if (!bookID || !rating)
            return res.status(400).json({ error: 'bookID and rating are required' });

        const pool = await getPool();

        await pool.request()
            .input('UserID',     sql.Int,     userID)
            .input('BookID',     sql.Int,     bookID)
            .input('Rating',     sql.Int,     rating)
            .input('ReviewText', sql.VarChar, reviewText || null)
            .execute('sp_writeReview');

        return res.status(201).json({ message: 'Review submitted successfully' });

    } catch (err) {
        if (err.message.includes('Associated statement') ||
            err.message.includes('not prepared')) {
            return res.status(400).json({ error: 'Unable to submit review. You may not have borrowed this book or already reviewed it.' });
        }
        return res.status(400).json({ error: err.message });
    }
};

// ─────────────────────────────────────────
// POST /api/member/report-lost
// Report a borrowed book as lost
// ─────────────────────────────────────────
const reportLostBook = async (req, res) => {
    try {
        const userID = req.user.userID;
        const { bookID } = req.body;

        if (!bookID)
            return res.status(400).json({ error: 'bookID is required' });

        const pool = await getPool();

        await pool.request()
            .input('UserID', sql.Int, userID)
            .input('BookID', sql.Int, bookID)
            .execute('sp_reportLostBook');

        return res.status(200).json({ message: 'Lost book reported successfully' });

    } catch (err) {
        if (err.message.includes('Associated statement') ||
            err.message.includes('not prepared')) {
            return res.status(400).json({ error: 'Unable to report lost. No active borrowed transaction found for this book.' });
        }
        return res.status(400).json({ error: err.message });
    }
};

module.exports = {
    viewProfile,
    updateProfile,
    viewBorrowedBooks,
    viewBorrowingHistory,
    viewReservations,
    viewMyReviews,
    viewFines,
    borrowBook,
    returnBook,
    reserveBook,
    cancelReservation,
    writeReview,
    reportLostBook
};