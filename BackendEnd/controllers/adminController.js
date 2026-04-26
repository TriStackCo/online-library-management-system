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
// GET /api/admin/users/overdue
// View all users with overdue books
// ─────────────────────────────────────────
const viewOverdueUsers = async (req, res) => {
    try {
        const pool = await getPool();

        const result = await pool.request()
            .execute('sp_viewOverdueUsers');

        return res.status(200).json(result.recordset);

    } catch (err) {
        return res.status(500).json({ error: err.message });
    }
};

// ─────────────────────────────────────────
// GET /api/admin/reservations
// View all active reservations
// ─────────────────────────────────────────
const viewActiveReservations = async (req, res) => {
    try {
        const pool = await getPool();

        const result = await pool.request()
            .execute('sp_viewActiveReservations');

        return res.status(200).json(result.recordset);

    } catch (err) {
        return res.status(500).json({ error: err.message });
    }
};

// ─────────────────────────────────────────
// POST /api/admin/books
// Add a new book
// ─────────────────────────────────────────
const addBook = async (req, res) => {
    try {
        const adminID = req.user.userID;
        const { title, ISBN, author, categoryID, totalCopies } = req.body;

        if (!title || !ISBN || !author || !categoryID || !totalCopies)
            return res.status(400).json({ error: 'All fields are required' });

        const pool = await getPool();

        const result = await pool.request()
            .input('title',       sql.VarChar, title)
            .input('ISBN',        sql.VarChar, ISBN)
            .input('author',      sql.VarChar, author)
            .input('categoryID',  sql.Int,     categoryID)
            .input('totalCopies', sql.Int,     totalCopies)
            .input('addedBy',     sql.Int,     adminID)
            .execute('sp_addBook');

        const newBookID = result.recordset[0]?.NewBookID;

        return res.status(201).json({
            message: 'Book added successfully',
            bookID:  newBookID
        });

    } catch (err) {
        if (err.message.includes('Associated statement') ||
            err.message.includes('not prepared')) {
            return res.status(400).json({ error: 'Unable to add book. ISBN may already exist or copies cannot be 0.' });
        }
        return res.status(400).json({ error: err.message });
    }
};

// ─────────────────────────────────────────
// PATCH /api/admin/books/:id
// Update book info (title, author, category)
// ─────────────────────────────────────────
const updateBookDetails = async (req, res) => {
    try {
        const adminID = req.user.userID;
        const bookID  = parseInt(req.params.id);
        const { title, author, categoryID } = req.body;

        if (!bookID)
            return res.status(400).json({ error: 'bookID is required' });

        const pool = await getPool();

        await pool.request()
            .input('bookID',     sql.Int,     bookID)
            .input('title',      sql.VarChar, title      || null)
            .input('author',     sql.VarChar, author     || null)
            .input('categoryID', sql.Int,     categoryID || null)
            .input('updatedBy',  sql.Int,     adminID)
            .execute('sp_updateBookDetails');

        return res.status(200).json({ message: 'Book updated successfully' });

    } catch (err) {
        if (err.message.includes('Associated statement') ||
            err.message.includes('not prepared')) {
            return res.status(400).json({ error: 'Unable to update book. Book may not exist or category change is not allowed.' });
        }
        return res.status(400).json({ error: err.message });
    }
};

// ─────────────────────────────────────────
// PATCH /api/admin/books/:id/copies
// Manage total copy count of a book
// ─────────────────────────────────────────
const manageBookCopies = async (req, res) => {
    try {
        const adminID     = req.user.userID;
        const bookID      = parseInt(req.params.id);
        const { totalCopies } = req.body;

        if (!bookID)
            return res.status(400).json({ error: 'bookID is required' });

        if (!totalCopies)
            return res.status(400).json({ error: 'totalCopies is required' });

        const pool = await getPool();

        await pool.request()
            .input('bookID',      sql.Int, bookID)
            .input('totalCopies', sql.Int, totalCopies)
            .input('updatedBy',   sql.Int, adminID)
            .execute('sp_manageBookCopies');

        return res.status(200).json({ message: 'Book copies updated successfully' });

    } catch (err) {
        if (err.message.includes('Associated statement') ||
            err.message.includes('not prepared')) {
            return res.status(400).json({ error: 'Unable to update copies. Total copies cannot be less than currently borrowed copies.' });
        }
        return res.status(400).json({ error: err.message });
    }
};

// ─────────────────────────────────────────
// POST /api/admin/categories
// Add a new category
// ─────────────────────────────────────────
const addCategory = async (req, res) => {
    try {
        const adminID = req.user.userID;
        const { categoryName, isBorrowable } = req.body;

        if (!categoryName || isBorrowable === undefined)
            return res.status(400).json({ error: 'categoryName and isBorrowable are required' });

        const pool = await getPool();

        const result = await pool.request()
            .input('categoryName', sql.VarChar, categoryName)
            .input('isBorrowable', sql.Bit,     isBorrowable)
            .input('addedBy',      sql.Int,      adminID)
            .execute('sp_addCategory');

        const newCategoryID = result.recordset[0]?.NewCategoryID;

        return res.status(201).json({
            message:    'Category added successfully',
            categoryID: newCategoryID
        });

    } catch (err) {
        if (err.message.includes('Associated statement') ||
            err.message.includes('not prepared')) {
            return res.status(400).json({ error: 'Unable to add category. Category name may already exist or name cannot be empty.' });
        }
        return res.status(400).json({ error: err.message });
    }
};

// ─────────────────────────────────────────
// PATCH /api/admin/categories/:id
// Update a category
// ─────────────────────────────────────────
const updateCategory = async (req, res) => {
    try {
        const adminID    = req.user.userID;
        const categoryID = parseInt(req.params.id);
        const { categoryName, isBorrowable } = req.body;

        if (!categoryID)
            return res.status(400).json({ error: 'categoryID is required' });

        const pool = await getPool();

        await pool.request()
            .input('categoryID',   sql.Int,     categoryID)
            .input('categoryName', sql.VarChar, categoryName  ?? null)
            .input('isBorrowable', sql.Bit,     isBorrowable  ?? null)
            .input('updatedBy',    sql.Int,     adminID)
            .execute('sp_updateCategory');

        return res.status(200).json({ message: 'Category updated successfully' });

    } catch (err) {
        if (err.message.includes('Associated statement') ||
            err.message.includes('not prepared')) {
            return res.status(400).json({ error: 'Unable to update category. Books in this category may be currently borrowed or reserved.' });
        }
        return res.status(400).json({ error: err.message });
    }
};

// ─────────────────────────────────────────
// POST /api/admin/policies
// Add a new borrowing policy
// ─────────────────────────────────────────
const defineBorrowingPolicy = async (req, res) => {
    try {
        const adminID = req.user.userID;
        const { maxBooksAllowed, maxBorrowDays, finePerDay } = req.body;

        if (!maxBooksAllowed || !maxBorrowDays || !finePerDay)
            return res.status(400).json({ error: 'All policy fields are required' });

        const pool = await getPool();

        const result = await pool.request()
            .input('maxBooksAllowed', sql.Int,           maxBooksAllowed)
            .input('maxBorrowDays',   sql.Int,           maxBorrowDays)
            .input('finePerDay',      sql.Decimal(10,2), finePerDay)
            .input('addedBy',         sql.Int,           adminID)
            .execute('sp_defineBorrowingPolicy');

        const newPolicyID = result.recordset[0]?.NewPolicyID;

        return res.status(201).json({
            message:  'Borrowing policy defined successfully',
            policyID: newPolicyID
        });

    } catch (err) {
        if (err.message.includes('Associated statement') ||
            err.message.includes('not prepared')) {
            return res.status(400).json({ error: 'Unable to define policy. All values must be greater than 0.' });
        }
        return res.status(400).json({ error: err.message });
    }
};

// ─────────────────────────────────────────
// PATCH /api/admin/policies/:id
// Update an existing borrowing policy
// ─────────────────────────────────────────
const updateBorrowingPolicy = async (req, res) => {
    try {
        const adminID  = req.user.userID;
        const policyID = parseInt(req.params.id);
        const { maxBooksAllowed, maxBorrowDays, finePerDay } = req.body;

        if (!policyID)
            return res.status(400).json({ error: 'policyID is required' });

        const pool = await getPool();

        await pool.request()
            .input('policyID',        sql.Int,           policyID)
            .input('maxBooksAllowed', sql.Int,           maxBooksAllowed ?? null)
            .input('maxBorrowDays',   sql.Int,           maxBorrowDays   ?? null)
            .input('finePerDay',      sql.Decimal(10,2), finePerDay      ?? null)
            .input('updatedBy',       sql.Int,           adminID)
            .execute('sp_updateBorrowingPolicy');

        return res.status(200).json({ message: 'Borrowing policy updated successfully' });

    } catch (err) {
        if (err.message.includes('Associated statement') ||
            err.message.includes('not prepared')) {
            return res.status(400).json({ error: 'Unable to update policy. Policy may not exist or values must be greater than 0.' });
        }
        return res.status(400).json({ error: err.message });
    }
};

// ─────────────────────────────────────────
// PATCH /api/admin/users/:id/status
// Suspend or activate a user
// ─────────────────────────────────────────
const changeUserStatus = async (req, res) => {
    try {
        const adminID      = Number(req.user.userID);   // ← force to number
        const targetUserID = parseInt(req.params.id);
        const { status }   = req.body;

        if (!targetUserID)
            return res.status(400).json({ error: 'userID is required' });

        if (!status)
            return res.status(400).json({ error: 'status is required' });

        if (!['Active', 'Suspended'].includes(status))
            return res.status(400).json({ error: 'status must be Active or Suspended' });

        // Now this comparison works correctly — both are numbers
        if (targetUserID === adminID)
            return res.status(400).json({ error: 'You cannot change your own status' });

        const pool = await getPool();

        await pool.request()
            .input('targetUserID', sql.Int,     targetUserID)
            .input('newStatus',    sql.VarChar, status)
            .input('adminID',      sql.Int,     adminID)
            .execute('sp_changeUserStatus');

        return res.status(200).json({ 
            message: `User ${status === 'Suspended' ? 'suspended' : 'activated'} successfully` 
        });

    } catch (err) {
        return res.status(400).json({ error: err.message });
    }
};

// ─────────────────────────────────────────
// POST /api/admin/users
// Admin adding a new user (any role)
// calls sp_addingUser WITH @addedBy
// ─────────────────────────────────────────
const addUser = async (req, res) => {
    try {
        const adminID = req.user.userID;
        const { firstName, middleName, lastName, email, phone, password, userTypeID } = req.body;

        if (!firstName || !lastName || !email || !phone || !password)
            return res.status(400).json({ error: 'All fields are required except middle name' });

        const validationError = validatePassword(password);
        if (validationError)
            return res.status(400).json({ error: validationError });

        // Hash password before sending to DB
        const hashedPassword = await bcrypt.hash(password, 10);

        const pool = await getPool();
        const result = await pool.request()
            .input('firstName',  sql.VarChar(20),  firstName)
            .input('middleName', sql.VarChar(20),  middleName || null)
            .input('lastName',   sql.VarChar(20),  lastName)
            .input('email',      sql.VarChar(50),  email)
            .input('phone',      sql.VarChar(15),  phone)
            .input('password',   sql.VarChar(255), hashedPassword)
            .input('userTypeID', sql.Int,          userTypeID || 2)
            .input('addedBy',    sql.Int,          adminID)
            .query(`
                EXEC sp_addingUser
                    @firstName  = @firstName,
                    @middleName = @middleName,
                    @lastName   = @lastName,
                    @email      = @email,
                    @phone      = @phone,
                    @password   = @password,
                    @userTypeID = @userTypeID,
                    @addedBy    = @addedBy
            `);

        const newUserID = result.recordset?.[0]?.NewUserID;
        return res.status(201).json({ message: 'User added successfully', userID: newUserID });

    } catch (err) {
        if (err.message.includes('already exists'))
            return res.status(400).json({ error: 'An account with this email already exists.' });
        return res.status(400).json({ error: err.message });
    }
};

// ─────────────────────────────────────────
// GET /api/admin/fines
// View all fines (filter by status/type)
// ─────────────────────────────────────────
const viewAllFines = async (req, res) => {
    try {
        const { paidStatus, fineType } = req.query;
        const pool = await getPool();

        const result = await pool.request()
            .input('UserID',     sql.Int,     null)
            .input('PaidStatus', sql.VarChar, paidStatus || null)
            .input('FineType',   sql.VarChar, fineType   || null)
            .execute('sp_getFines');

        return res.status(200).json(result.recordset);

    } catch (err) {
        return res.status(500).json({ error: err.message });
    }
};

module.exports = {
    viewOverdueUsers,
    viewActiveReservations,
    addBook,
    updateBookDetails,
    manageBookCopies,
    addCategory,
    updateCategory,
    defineBorrowingPolicy,
    updateBorrowingPolicy,
    changeUserStatus,
    addUser,
    viewAllFines
};