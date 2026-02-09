const authService = require('../services/authService');
const User = require('../models/User');
const { logger } = require('../utils/logger');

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

    if (!userId || !role) {
      return res.status(400).json({ error: 'userId and role are required' });
    }

    const user = await authService.updateUserRole(userId, role, updatedBy);
    res.json({
      user: {
        id: user.id,
        email: user.email,
        name: user.name,
        role: user.role,
        createdAt: user.createdAt,
        updatedAt: user.updatedAt,
      },
      message: 'Role updated successfully',
    });
  } catch (error) {
    logger.error('Update role error:', error);
    res.status(400).json({ error: error.message });
  }
};

const getUsers = async (req, res) => {
  try {
    const users = await User.findAll({
      where: { isActive: true },
      attributes: ['id', 'email', 'name', 'role', 'createdAt', 'updatedAt'],
      order: [['createdAt', 'DESC']],
    });

    res.json({ users });
  } catch (error) {
    logger.error('Get users error:', error);
    res.status(500).json({ error: 'Failed to get users' });
  }
};

const register = async (req, res) => {
  try {
    const { firebaseUid, email, name, phone, role } = req.body;

    if (!firebaseUid || !email) {
      return res.status(400).json({ error: 'Missing required fields' });
    }

    const existingUser = await User.findOne({ where: { firebaseUid } });
    if (existingUser) {
      return res.status(200).json(existingUser);
    }

    const user = await User.create({
      firebaseUid,
      email,
      name,
      phone,
      role: role || 'Tenant',
      isActive: true
    });

    return res.status(201).json(user);
  } catch (error) {
    console.error('REGISTER ERROR:', error);
    return res.status(500).json({ error: 'Failed to register user' });
  }
};

const getMe = async (req, res) => {
  try {
    const { firebaseUid } = req.query;

    if (!firebaseUid) {
      logger.warn(`Get me missing firebaseUid. query=${JSON.stringify(req.query)}`);
      return res.status(400).json({ error: 'firebaseUid required' });
    }

    let user = await User.findOne({ where: { firebaseUid } });

    if (!user) {
      const email = req.user?.email;
      const name =
        req.user?.name ||
        (email ? email.split('@')[0] : 'User');
      logger.info(`User not found for firebaseUid=${firebaseUid}. Creating SQL user.`);
      user = await authService.createUser({
        firebaseUid,
        email,
        name,
        role: 'Tenant',
      });
    } else {
      logger.info(`User found for firebaseUid=${firebaseUid}: ${user.id}`);
    }

    return res.json({
      user: {
        id: user.id,
        email: user.email,
        name: user.name,
        role: user.role,
      },
    });
  } catch (error) {
    logger.error('Get me error:', error);
    return res.status(500).json({ error: 'Failed to get user' });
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

module.exports = {
  register,
  getMe,
  getUser,
  getUsers,
  updateRole,
  logout,
};
