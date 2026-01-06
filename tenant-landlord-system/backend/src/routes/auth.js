const express = require('express');
const router = express.Router();
const authController = require('../controllers/authController');
const { authenticate, authorize, auditLog } = require('../middlewares/auth');

// Public routes
router.post('/login', authController.login);
router.post('/logout', authenticate, authController.logout);

// Admin only routes
router.put('/role', authenticate, authorize(['Admin']), auditLog('UPDATE_USER_ROLE'), authController.updateRole);

module.exports = router;
