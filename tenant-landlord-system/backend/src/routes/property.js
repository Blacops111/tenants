const express = require('express');
const router = express.Router();
const propertyController = require('../controllers/propertyController');
const { authenticate, authorize, auditLog } = require('../middlewares/auth');

// All routes require authentication
router.use(authenticate);

// Get all properties
router.get('/', propertyController.getProperties);

// Get property by ID
router.get('/:id', propertyController.getProperty);

// Create new property (Landlord/Admin only)
router.post('/', authorize(['Landlord', 'Admin']), auditLog('CREATE_PROPERTY'), propertyController.createProperty);

// Update property (Landlord/Admin only)
router.put('/:id', authorize(['Landlord', 'Admin']), auditLog('UPDATE_PROPERTY'), propertyController.updateProperty);

// Delete property (Landlord/Admin only)
router.delete('/:id', authorize(['Landlord', 'Admin']), auditLog('DELETE_PROPERTY'), propertyController.deleteProperty);

module.exports = router;
