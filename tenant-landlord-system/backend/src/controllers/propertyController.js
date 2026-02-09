const propertyService = require('../services/propertyService');
const { logger } = require('../utils/logger');

class PropertyController {
  async getProperties(req, res) {
    try {
      const { userId, role } = req.user;
      const properties = await propertyService.getProperties(userId, role);
      res.json({ properties });
    } catch (error) {
      logger.error('Error in getProperties:', error);
      res.status(500).json({ error: error.message });
    }
  }

  async getProperty(req, res) {
    try {
      const { id } = req.params;
      const { userId, role } = req.user;
      const property = await propertyService.getProperty(id, userId, role);
      res.json({ property });
    } catch (error) {
      logger.error('Error in getProperty:', error);
      res.status(error.message === 'Property not found' ? 404 : 403).json({ error: error.message });
    }
  }

  async createProperty(req, res) {
    try {
      const { name, address, totalUnits } = req.body;
      const { userId, role } = req.user;

      if (!name || !address || totalUnits === undefined) {
        return res.status(400).json({ error: 'Name, address, and totalUnits are required' });
      }

      const property = await propertyService.createProperty({ name, address, totalUnits }, userId, role);
      res.status(201).json({ property });
    } catch (error) {
      logger.error('Error in createProperty:', error);
      res.status(500).json({ error: error.message });
    }
  }

  async updateProperty(req, res) {
    try {
      const { id } = req.params;
      const { name, address, totalUnits } = req.body;
      const { userId, role } = req.user;

      const updateData = {};
      if (name !== undefined) updateData.name = name;
      if (address !== undefined) updateData.address = address;
      if (totalUnits !== undefined) updateData.totalUnits = totalUnits;

      const property = await propertyService.updateProperty(id, updateData, userId, role);
      res.json({ property });
    } catch (error) {
      logger.error('Error in updateProperty:', error);
      res.status(error.message === 'Property not found' ? 404 : 403).json({ error: error.message });
    }
  }

  async deleteProperty(req, res) {
    try {
      const { id } = req.params;
      const { userId, role } = req.user;
      const result = await propertyService.deleteProperty(id, userId, role);
      res.json(result);
    } catch (error) {
      logger.error('Error in deleteProperty:', error);
      res.status(error.message === 'Property not found' ? 404 : 403).json({ error: error.message });
    }
  }
}

module.exports = new PropertyController();
