const express = require('express');
const router = express.Router();
const authController = require('../controllers/authController');
const { authenticate, authorize, auditLog } = require('../middlewares/auth');

// PUBLIC ROUTES
router.post('/register', authController.register);
router.get('/me', authenticate, authController.getMe);

// PROTECTED ROUTES
router.get('/user/:id', authenticate, authController.getUser);

// ADMIN ONLY
router.get(
  '/users',
  authenticate,
  authorize(['Admin']),
  authController.getUsers
);

router.put(
  '/role',
  authenticate,
  authorize(['Admin']),
  auditLog('UPDATE_USER_ROLE'),
  authController.updateRole
);

module.exports = router;
