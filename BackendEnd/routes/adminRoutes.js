const express = require('express');
const router  = express.Router();
const adminController = require('../controllers/adminController');
const { verifyToken } = require('../middleware/authMiddleware');
const { isAdmin }     = require('../middleware/roleMiddleware');

// Both middleware run on every route here
router.use(verifyToken, isAdmin);

// ── Users ──
router.post  ('/users',                 adminController.addUser);
router.patch ('/users/:id/status',      adminController.changeUserStatus);

// ── Books ──
router.post  ('/books',                 adminController.addBook);
router.patch ('/books/:id',             adminController.updateBookDetails);
router.patch ('/books/:id/copies',      adminController.manageBookCopies);

// ── Categories ──
router.post  ('/categories',            adminController.addCategory);
router.patch ('/categories/:id',        adminController.updateCategory);

// ── Policies ──
router.post  ('/policies',              adminController.defineBorrowingPolicy);
router.patch ('/policies/:id',          adminController.updateBorrowingPolicy);

// ── Monitoring ──
router.get   ('/users/overdue',         adminController.viewOverdueUsers);
router.get   ('/reservations',          adminController.viewActiveReservations);
router.get   ('/fines',                 adminController.viewAllFines);

module.exports = router;