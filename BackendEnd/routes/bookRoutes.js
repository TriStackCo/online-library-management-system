const express = require('express');
const router = express.Router();
const bookController = require('../controllers/bookController');

// ── Home page ──
router.get('/', bookController.getBooks);

// ── Category routes (must be before /:id) ──
router.get('/categories/all', bookController.getAllCategories);
router.get('/categories/borrowable', bookController.getBorrowableCategories);
router.get('/categories/:name/books', bookController.getBooksByCategory);
router.get('/top-rated', bookController.getTopRatedBooks);
router.get('/no-reviews', bookController.getBooksWithNoReviews);

// ── Single book routes ──
router.get('/:id', bookController.getBookById);
router.get('/:id/availability', bookController.checkAvailability);
router.get('/:id/reviews', bookController.getBookReviews);
router.get('/:id/rating', bookController.getBookRating);

module.exports = router;