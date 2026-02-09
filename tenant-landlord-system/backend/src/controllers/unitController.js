const unitService = require('../services/unitService');
const { logger } = require('../utils/logger');

class UnitController {
  async getUnits(req, res) {
    try {
      const { userId, role } = req.user;
      const { propertyId } = req.query;
      const units = await unitService.getUnits(userId, role, propertyId);
      res.json({ units });
    } catch (error) {
      logger.error('Error in getUnits:', error);
      res.status(500).json({ error: error.message });
    }
  }

  async getUnit(req, res) {
    try {
      const { id } = req.params;
      const { userId, role } = req.user;
      const unit = await unitService.getUnit(id, userId, role);
      res.json({ unit });
    } catch (error) {
      logger.error('Error in getUnit:', error);
      res.status(error.message === 'Unit not found' ? 404 : 403).json({ error: error.message });
    }
  }

  async createUnit(req, res) {
    try {
      const { propertyId, unitNumber, type, rentAmount, description } = req.body;
      const { userId, role } = req.user;

      if (!propertyId || !unitNumber || !type) {
        return res.status(400).json({ error: 'Property ID, unit number, and type are required' });
      }

      const unit = await unitService.createUnit({
        propertyId,
        unitNumber,
        type,
        rentAmount,
        description
      }, userId, role);
      res.status(201).json({ unit });
    } catch (error) {
      logger.error('Error in createUnit:', error);
      res.status(500).json({ error: error.message });
    }
  }

  async updateUnit(req, res) {
    try {
      const { id } = req.params;
      const { unitNumber, type, rentAmount, description, isOccupied } = req.body;
      const { userId, role } = req.user;

      const updateData = {};
      if (unitNumber !== undefined) updateData.unitNumber = unitNumber;
      if (type !== undefined) updateData.type = type;
      if (rentAmount !== undefined) updateData.rentAmount = rentAmount;
      if (description !== undefined) updateData.description = description;
      if (isOccupied !== undefined) updateData.isOccupied = isOccupied;

      const unit = await unitService.updateUnit(id, updateData, userId, role);
      res.json({ unit });
    } catch (error) {
      logger.error('Error in updateUnit:', error);
      res.status(error.message === 'Unit not found' ? 404 : 403).json({ error: error.message });
    }
  }

  async deleteUnit(req, res) {
    try {
      const { id } = req.params;
      const { userId, role } = req.user;
      const result = await unitService.deleteUnit(id, userId, role);
      res.json(result);
    } catch (error) {
      logger.error('Error in deleteUnit:', error);
      res.status(error.message === 'Unit not found' ? 404 : 403).json({ error: error.message });
    }
  }
}

module.exports = new UnitController();
