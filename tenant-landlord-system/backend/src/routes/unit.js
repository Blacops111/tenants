const express = require('express');
const router = express.Router();
const unitController = require('../controllers/unitController');
const { authenticate, authorize, auditLog } = require('../middlewares/auth');

// All routes require authentication
router.use(authenticate);

// Get all units (with optional property filter)
router.get('/', unitController.getUnits);

// Get unit by ID
router.get('/:id', unitController.getUnit);

// Create new unit (Landlord/Admin only)
router.post('/', authorize(['Landlord', 'Admin']), auditLog('CREATE_UNIT'), unitController.createUnit);

// Update unit (Landlord/Admin only)
router.put('/:id', authorize(['Landlord', 'Admin']), auditLog('UPDATE_UNIT'), unitController.updateUnit);

// Delete unit (Landlord/Admin only)
router.delete('/:id', authorize(['Landlord', 'Admin']), auditLog('DELETE_UNIT'), unitController.deleteUnit);

module.exports = router;
