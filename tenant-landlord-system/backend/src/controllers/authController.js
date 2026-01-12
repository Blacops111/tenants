const authService = require('../services/authService');
const User = require('../models/User');
const logger = require('../utils/logger');

const login = async (req, res) => {
  try {
    logger.info('Login request received');
    const { token } = req.body;
    if (!token) {
      return res.status(400).json({ error: 'Token required' });
    }

    const firebaseUser = await authService.verifyToken(token);
    const user = await authService.getOrCreateUser(firebaseUser);

    logger.info(`User logged in: ${user.id}`);
    res.json({
      user: {
        id: user.id,
        email: user.email,
        name: user.name,
        role: user.role,
      },
      message: 'Login successful',
    });
  } catch (error) {
    logger.error('Login error:', error);
    res.status(401).json({ error: 'Authentication failed' });
  }
};

const logout = async (req, res) => {
  try {
    // In Firebase, logout is handled on client side
    // Here we can perform any server-side cleanup if needed
    logger.info(`User logged out: ${req.userDoc.id}`);
    res.json({ message: 'Logout successful' });
  } catch (error) {
    logger.error('Logout error:', error);
    res.status(500).json({ error: 'Logout failed' });
  }
};

const updateRole = async (req, res) => {
  try {
    const { userId, role } = req.body;
    const updatedBy = req.userDoc.id;

    const user = await authService.updateUserRole(userId, role, updatedBy);
    res.json({
      user: {
        id: user.id,
        email: user.email,
        name: user.name,
        role: user.role,
      },
      message: 'Role updated successfully',
    });
  } catch (error) {
    logger.error('Update role error:', error);
    res.status(400).json({ error: error.message });
  }
};

const verify = async (req, res) => {
  try {
    const token = req.headers.authorization?.split(' ')[1];
    if (!token) {
      return res.status(401).json({ error: 'No token provided' });
    }

    const firebaseUser = await authService.verifyToken(token);
    const user = await authService.getOrCreateUser(firebaseUser);

    res.json({
      user: {
        id: user.id,
        email: user.email,
        name: user.name,
        role: user.role,
      },
    });
  } catch (error) {
    logger.error('Token verification error:', error);
    res.status(401).json({ error: 'Invalid token' });
  }
};

const register = async (req, res) => {
  try {
    logger.info('Register request received');
    const { token, email, role } = req.body;
    if (!token || !email) {
      return res.status(400).json({ error: 'Token and email required' });
    }

    const firebaseUser = await authService.verifyToken(token);
    const user = await authService.getOrCreateUser(firebaseUser, email, role);

    logger.info(`User registered: ${user.id}`);
    res.status(201).json({
      user: {
        id: user.id,
        email: user.email,
        name: user.name,
        role: user.role,
      },
      message: 'Registration successful',
    });
  } catch (error) {
    logger.error('Register error:', error);
    res.status(400).json({ error: 'Registration failed' });
  }
};

const getUser = async (req, res) => {
  try {
    const { id } = req.params;
    const user = await User.findByPk(id);
    if (!user) {
      return res.status(404).json({ error: 'User not found' });
    }
    res.json({
      user: {
        id: user.id,
        email: user.email,
        name: user.name,
        role: user.role,
      },
    });
  } catch (error) {
    logger.error('Get user error:', error);
    res.status(500).json({ error: 'Failed to get user' });
  }
};

module.exports = { login, logout, updateRole, verify, register, getUser };
