const express = require('express');
const router  = express.Router();
const memberController = require('../controllers/memberController');
const { verifyToken }      = require('../middleware/authMiddleware');
const { isMemberOrAdmin }  = require('../middleware/roleMiddleware');

// isMemberOrAdmin allows both Member AND Admin
router.use(verifyToken, isMemberOrAdmin);

// all routes stay exactly the same
router.get  ('/profile',            memberController.viewProfile);
router.patch('/profile',            memberController.updateProfile);
router.post ('/borrow',             memberController.borrowBook);
router.post ('/return',             memberController.returnBook);
router.get  ('/borrowed',           memberController.viewBorrowedBooks);
router.get  ('/history',            memberController.viewBorrowingHistory);
router.get  ('/reservations',       memberController.viewReservations);
router.post ('/reserve',            memberController.reserveBook);
router.delete('/reservations/:id',  memberController.cancelReservation);
router.get ('/reviews',             memberController.viewMyReviews);
router.post('/reviews',             memberController.writeReview);
router.get ('/fines',               memberController.viewFines);
router.post('/report-lost',         memberController.reportLostBook);

module.exports = router;