const rentService = require('../services/rentService');
const { logger } = require('../utils/logger');

class RentController {
  async getRentPayments(req, res) {
    try {
      const { userId, role } = req.user;
      const rentPayments = await rentService.getRentPayments(userId, role);
      res.json({ rentPayments });
    } catch (error) {
      logger.error('Error in getRentPayments:', error);
      res.status(500).json({ error: error.message });
    }
  }

  async getRentPayment(req, res) {
    try {
      const { id } = req.params;
      const { userId, role } = req.user;
      const rentPayment = await rentService.getRentPayment(id, userId, role);
      res.json({ rentPayment });
    } catch (error) {
      logger.error('Error in getRentPayment:', error);
      res.status(error.message === 'Rent payment not found' ? 404 : 403).json({ error: error.message });
    }
  }

  async createRentPayment(req, res) {
    try {
      const { tenancyId, amount, dueDate, description } = req.body;
      const { userId, role } = req.user;

      if (!tenancyId || !amount || !dueDate) {
        return res.status(400).json({ error: 'Tenancy ID, amount, and due date are required' });
      }

      const rentPayment = await rentService.createRentPayment({
        tenancyId,
        amount,
        dueDate,
        description
      }, userId, role);
      res.status(201).json({ rentPayment });
    } catch (error) {
      logger.error('Error in createRentPayment:', error);
      res.status(500).json({ error: error.message });
    }
  }

  async updateRentPayment(req, res) {
    try {
      const { id } = req.params;
      const { amount, dueDate, description, status, paymentDate } = req.body;
      const { userId, role } = req.user;

      const updateData = {};
      if (amount !== undefined) updateData.amount = amount;
      if (dueDate !== undefined) updateData.dueDate = dueDate;
      if (description !== undefined) updateData.description = description;
      if (status !== undefined) updateData.status = status;
      if (paymentDate !== undefined) updateData.paymentDate = paymentDate;

      const rentPayment = await rentService.updateRentPayment(id, updateData, userId, role);
      res.json({ rentPayment });
    } catch (error) {
      logger.error('Error in updateRentPayment:', error);
      res.status(error.message === 'Rent payment not found' ? 404 : 403).json({ error: error.message });
    }
  }

  async deleteRentPayment(req, res) {
    try {
      const { id } = req.params;
      const { userId, role } = req.user;
      const result = await rentService.deleteRentPayment(id, userId, role);
      res.json(result);
    } catch (error) {
      logger.error('Error in deleteRentPayment:', error);
      res.status(error.message === 'Rent payment not found' ? 404 : 403).json({ error: error.message });
    }
  }
}

module.exports = new RentController();
