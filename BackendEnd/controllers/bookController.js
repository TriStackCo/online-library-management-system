const { getPool, sql } = require('../config/db');

// ─────────────────────────────────────────
// GET /api/books?title=&author=&category=
// Home page — search/filter books
// ─────────────────────────────────────────
const getBooks = async (req, res) => {
    try {
        const { title, author, category } = req.query;
        const pool = await getPool();

        // Only title provided → use sp_searchBooksByTitle
        if (title && !author && !category) {
            const result = await pool.request()
                .input('Title', sql.VarChar, title)
                .execute('sp_searchBooksByTitle');
            return res.json(result.recordset);
        }

        // Only author provided → use sp_searchBooksByAuthor
        if (author && !title && !category) {
            const result = await pool.request()
                .input('Author', sql.VarChar, author)
                .execute('sp_searchBooksByAuthor');
            return res.json(result.recordset);
        }

        // Only category provided → use sp_searchBooksByCategory
        if (category && !title && !author) {
            const result = await pool.request()
                .input('CategoryName', sql.VarChar, category)
                .execute('sp_searchBooksByCategory');
            return res.json(result.recordset);
        }

        // Combination of filters OR nothing → query vw_searchBooks directly
        const request = pool.request();
        let query = `SELECT * FROM vw_searchBooks WHERE 1=1`;

        if (title) {
            request.input('title', sql.VarChar, `%${title}%`);
            query += ` AND Title LIKE @title`;
        }
        if (author) {
            request.input('author', sql.VarChar, `%${author}%`);
            query += ` AND Author LIKE @author`;
        }
        if (category) {
            request.input('category', sql.VarChar, `%${category}%`);
            query += ` AND CategoryName LIKE @category`;
        }

        query += ` ORDER BY Title ASC`;

        const result = await request.query(query);
        res.json(result.recordset);

    } catch (err) {
        res.status(500).json({ error: err.message });
    }
};

// ─────────────────────────────────────────
// GET /api/books/:id
// Book detail page — full book info
// ─────────────────────────────────────────
const getBookById = async (req, res) => {
    try {
        const pool = await getPool();
        const result = await pool.request()
            .input('BookID', sql.Int, req.params.id)
            .execute('sp_viewBookDetails');

        if (!result.recordset || result.recordset.length === 0)
            return res.status(404).json({ error: 'Book not found' });

        res.json(result.recordset[0]);

    } catch (err) {
        // msnodesqlv8 wraps RAISERROR messages like this
        if (err.message.includes('does not exist') || 
            err.message.includes('not prepared') ||
            err.message.includes('Associated statement')) {
            return res.status(404).json({ error: 'Book not found' });
        }
        res.status(500).json({ error: err.message });
    }
};

// ─────────────────────────────────────────
// GET /api/books/no-reviews
// Books with no reviews
// ─────────────────────────────────────────
const getBooksWithNoReviews = async (req, res) => {
    try {
        const pool = await getPool();
        const result = await pool.request()
            .execute('sp_showBooksWithNoReviews');
        res.json(result.recordset);
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
};

// ─────────────────────────────────────────
// GET /api/books/:id/availability
// How many copies left + people waiting
// ─────────────────────────────────────────
const checkAvailability = async (req, res) => {
    try {
        const pool = await getPool();
        const result = await pool.request()
            .input('BookID', sql.Int, req.params.id)
            .execute('sp_checkAvailability');

        if (!result.recordset || result.recordset.length === 0)
            return res.status(404).json({ error: 'Book not found' });

        res.json(result.recordset[0]);

    } catch (err) {
        if (err.message.includes('does not exist') ||
            err.message.includes('Associated statement')) {
            return res.status(404).json({ error: 'Book not found' });
        }
        res.status(500).json({ error: err.message });
    }
};

// ─────────────────────────────────────────
// GET /api/books/:id/reviews
// All reviews for a book
// ─────────────────────────────────────────
const getBookReviews = async (req, res) => {
    try {
        const pool = await getPool();
        const result = await pool.request()
            .input('BookID', sql.Int, req.params.id)
            .execute('sp_viewBookReviews');

        // Return empty array if no reviews (not an error)
        res.json(result.recordset);

    } catch (err) {
        // If SP throws "Book does not exist" return 404
        if (err.message.includes('does not exist'))
            return res.status(404).json({ error: err.message });
        res.status(500).json({ error: err.message });
    }
};

// ─────────────────────────────────────────
// GET /api/books/categories/all
// All categories (for dropdown in search)
// ─────────────────────────────────────────
const getAllCategories = async (req, res) => {
    try {
        const pool = await getPool();
        const result = await pool.request()
            .execute('sp_showAllCategories');

        res.json(result.recordset);

    } catch (err) {
        res.status(500).json({ error: err.message });
    }
};

// ─────────────────────────────────────────
// GET /api/books/:id/rating
// Average rating of a book
// ─────────────────────────────────────────
const getBookRating = async (req, res) => {
    try {
        const pool = await getPool();
        const result = await pool.request()
            .input('BookID', sql.Int, req.params.id)
            .execute('sp_showAverageRating');

        if (!result.recordset || result.recordset.length === 0)
            return res.status(404).json({ error: 'No reviews found for this book' });

        res.json(result.recordset[0]);

    } catch (err) {
        if (err.message.includes('does not exist') ||
            err.message.includes('No reviews') ||
            err.message.includes('Associated statement')) {
            return res.status(404).json({ error: 'No reviews found for this book' });
        }
        res.status(500).json({ error: err.message });
    }
};

// ─────────────────────────────────────────
// GET /api/books/categories/borrowable
// Borrowable vs non-borrowable categories
// ─────────────────────────────────────────
const getBorrowableCategories = async (req, res) => {
    try {
        const pool = await getPool();
        const result = await pool.request()
            .execute('sp_showBorrowableCategories');
        res.json(result.recordset);
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
};

// ─────────────────────────────────────────
// GET /api/books/categories/:name/books
// All books in a specific category
// ─────────────────────────────────────────
const getBooksByCategory = async (req, res) => {
    try {
        const pool = await getPool();
        const result = await pool.request()
            .input('CategoryName', sql.VarChar, req.params.name)
            .execute('sp_showBooksByCategory');
        res.json(result.recordset);
    } catch (err) {
        if (err.message.includes('does not exist') ||
            err.message.includes('Associated statement'))
            return res.status(404).json({ error: 'Category not found' });
        res.status(500).json({ error: err.message });
    }
};

// ─────────────────────────────────────────
// GET /api/books/top-rated?n=5
// Top N rated books
// ─────────────────────────────────────────
const getTopRatedBooks = async (req, res) => {
    try {
        const topN = parseInt(req.query.n) || 5;
        const pool = await getPool();
        const result = await pool.request()
            .input('TopN', sql.Int, topN)
            .execute('sp_showTopRatedBooks');
        res.json(result.recordset);
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
};

module.exports = {
    getBooks,
    getBookById,
    checkAvailability,
    getBookReviews,
    getAllCategories,
    getBookRating,
    getBorrowableCategories,
    getBooksByCategory,
    getBooksWithNoReviews,
    getTopRatedBooks
};