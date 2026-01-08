// src/routes/tenancy.js
const express = require('express');
const router = express.Router();
const tenancyController = require('../controllers/tenancyController'); // Sequelize version
const { authenticate, authorize, auditLog } = require('../middlewares/auth');

// All routes require authentication
router.use(authenticate);

// Get all tenancies
router.get('/', tenancyController.getTenancies);

// Get tenancy by ID
router.get('/:id', tenancyController.getTenancy);

// Create new tenancy (Landlord/Admin only)
router.post(
  '/',
  authorize(['Landlord', 'Admin']),
  auditLog('CREATE_TENANCY'),
  tenancyController.createTenancy
);

// Update tenancy
router.put(
  '/:id',
  authorize(['Landlord', 'Admin', 'Tenant']),
  auditLog('UPDATE_TENANCY'),
  tenancyController.updateTenancy
);

// Delete tenancy (Landlord/Admin only)
router.delete(
  '/:id',
  authorize(['Landlord', 'Admin']),
  auditLog('DELETE_TENANCY'),
  tenancyController.deleteTenancy
);

module.exports = router;
