const admin = require('../../config/firebase');
const User = require('../models/User');
const { logger } = require('../utils/logger');

class AuthService {
  async verifyToken(token) {
    try {
      const decodedToken = await admin.auth().verifyIdToken(token);
      return decodedToken;
    } catch (error) {
      logger.error('Token verification failed:', error);
      throw new Error('Invalid token');
    }
  }

  async getOrCreateUser(firebaseUser, email, role = 'Tenant') {
    try {
      let user = await User.findOne({ where: { firebaseUid: firebaseUser.uid } });
      if (!user) {
        // Create new user with provided role or default to 'Tenant'
        user = await User.create({
          email: email || firebaseUser.email,
          name: firebaseUser.name || firebaseUser.email.split('@')[0],
          firebaseUid: firebaseUser.uid,
          role: role,
        });
        logger.info(`New user created: ${user.id}`);
      }
      return user;
    } catch (error) {
      logger.error('Error getting/creating user:', error);
      throw error;
    }
  }

  async createUser({ firebaseUid, email, name, phone, role }) {
    try {
      let user = await User.findOne({ where: { firebaseUid } });
      if (!user) {
        user = await User.create({
          email,
          name,
          firebaseUid,
          phone,
          role,
          isActive: true,
        });
        logger.info(`New user created: ${user.id}`);
      }
      return user;
    } catch (error) {
      logger.error('Error creating user:', error);
      throw error;
    }
  }

  async updateUserRole(userId, newRole, updatedBy) {
    try {
      const allowedRoles = ['Tenant', 'Landlord', 'Caretaker', 'Admin'];
      if (!allowedRoles.includes(newRole)) {
        throw new Error('Invalid role');
      }

      const [affectedRows] = await User.update(
        { role: newRole },
        { where: { id: userId } }
      );

      if (affectedRows === 0) {
        throw new Error('User not found');
      }

      const user = await User.findByPk(userId);
      logger.info(`User role updated: ${userId} to ${newRole} by ${updatedBy}`);
      return user;
    } catch (error) {
      logger.error('Error updating user role:', error);
      throw error;
    }
  }
}

module.exports = new AuthService();
