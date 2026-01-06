const admin = require('firebase-admin');
const User = require('../models/User');
const logger = require('../utils/logger');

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

  async getOrCreateUser(firebaseUser) {
    try {
      let user = await User.findOne({ firebaseUid: firebaseUser.uid });
      if (!user) {
        // Create new user with default role 'Tenant'
        user = new User({
          email: firebaseUser.email,
          name: firebaseUser.name || firebaseUser.email.split('@')[0],
          firebaseUid: firebaseUser.uid,
          role: 'Tenant', // Default role, can be updated by admin
        });
        await user.save();
        logger.info(`New user created: ${user._id}`);
      }
      return user;
    } catch (error) {
      logger.error('Error getting/creating user:', error);
      throw error;
    }
  }

  async updateUserRole(userId, newRole, updatedBy) {
    try {
      const allowedRoles = ['Tenant', 'Landlord', 'Caretaker', 'Admin'];
      if (!allowedRoles.includes(newRole)) {
        throw new Error('Invalid role');
      }

      const user = await User.findByIdAndUpdate(
        userId,
        { role: newRole, updatedAt: new Date() },
        { new: true }
      );

      if (!user) {
        throw new Error('User not found');
      }

      logger.info(`User role updated: ${userId} to ${newRole} by ${updatedBy}`);
      return user;
    } catch (error) {
      logger.error('Error updating user role:', error);
      throw error;
    }
  }
}

module.exports = new AuthService();
