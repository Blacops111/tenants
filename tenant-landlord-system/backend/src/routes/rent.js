const express = require('express');
const router = express.Router();
const rentController = require('../controllers/rentController');
const { authenticate, authorize, auditLog } = require('../middlewares/auth');

// All routes require authentication
router.use(authenticate);

// Get all rent payments
router.get('/', rentController.getRentPayments);

// Get rent payment by ID
router.get('/:id', rentController.getRentPayment);

// Create new rent payment (Landlord/Admin only)
router.post('/', authorize(['Landlord', 'Admin']), auditLog('CREATE_RENT_PAYMENT'), rentController.createRentPayment);

// Update rent payment
router.put('/:id', authorize(['Landlord', 'Admin', 'Tenant']), auditLog('UPDATE_RENT_PAYMENT'), rentController.updateRentPayment);

// Delete rent payment (Landlord/Admin only)
router.delete('/:id', authorize(['Landlord', 'Admin']), auditLog('DELETE_RENT_PAYMENT'), rentController.deleteRentPayment);

module.exports = router;
