const authService = require('../services/authService');
const logger = require('../utils/logger');

class AuthController {
  async login(req, res) {
    try {
      const { token } = req.body;
      if (!token) {
        return res.status(400).json({ error: 'Token required' });
      }

      const firebaseUser = await authService.verifyToken(token);
      const user = await authService.getOrCreateUser(firebaseUser);

      logger.info(`User logged in: ${user._id}`);
      res.json({
        user: {
          id: user._id,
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
  }

  async logout(req, res) {
    try {
      // In Firebase, logout is handled on client side
      // Here we can perform any server-side cleanup if needed
      logger.info(`User logged out: ${req.userDoc._id}`);
      res.json({ message: 'Logout successful' });
    } catch (error) {
      logger.error('Logout error:', error);
      res.status(500).json({ error: 'Logout failed' });
    }
  }

  async updateRole(req, res) {
    try {
      const { userId, role } = req.body;
      const updatedBy = req.userDoc._id;

      const user = await authService.updateUserRole(userId, role, updatedBy);
      res.json({
        user: {
          id: user._id,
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
  }

  async verify(req, res) {
    try {
      const token = req.headers.authorization?.split(' ')[1];
      if (!token) {
        return res.status(401).json({ error: 'No token provided' });
      }

      const firebaseUser = await authService.verifyToken(token);
      const user = await authService.getOrCreateUser(firebaseUser);

      res.json({
        user: {
          id: user._id,
          email: user.email,
          name: user.name,
          role: user.role,
        },
      });
    } catch (error) {
      logger.error('Token verification error:', error);
      res.status(401).json({ error: 'Invalid token' });
    }
  }
}

module.exports = new AuthController();
