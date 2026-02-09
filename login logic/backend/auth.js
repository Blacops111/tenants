const express = require('express');
const router = express.Router();
const authController = require('../controllers/authController');
const { authenticate, authorize, auditLog } = require('../middlewares/auth');

// Public routes
router.post('/login', authController.login);
router.post('/register', authController.register);
router.get('/verify', authController.verify);
router.get('/me', authController.getMe);
router.post('/logout', authenticate, authController.logout);
router.get('/user/:id', authenticate, authController.getUser);

// Admin only routes
router.put('/role', authenticate, authorize(['Admin']), auditLog('UPDATE_USER_ROLE'), authController.updateRole);

module.exports = router;
