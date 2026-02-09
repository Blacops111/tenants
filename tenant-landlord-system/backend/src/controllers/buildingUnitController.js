const buildingUnitService = require('../services/buildingUnitService');
const { logger } = require('../utils/logger');

class BuildingUnitController {
  async createUnit(req, res) {
    try {
      const { buildingId, unitNumber, price, status } = req.body;

      if (!buildingId || !unitNumber || price === undefined) {
        return res.status(400).json({ error: 'buildingId, unitNumber, and price are required' });
      }

      const unit = await buildingUnitService.createUnit({
        buildingId,
        unitNumber,
        price,
        status
      });

      res.status(201).json({ unit });
    } catch (error) {
      logger.error('Error in createUnit:', error);
      res.status(500).json({ error: error.message });
    }
  }

  async listUnits(req, res) {
    try {
      const { buildingId } = req.params;
      if (!buildingId) {
        return res.status(400).json({ error: 'buildingId is required' });
      }

      const units = await buildingUnitService.listUnits(buildingId);
      res.json({ units });
    } catch (error) {
      logger.error('Error in listUnits:', error);
      res.status(500).json({ error: error.message });
    }
  }

  async updateStatus(req, res) {
    try {
      const { unitId, status } = req.body;
      if (!unitId || !status) {
        return res.status(400).json({ error: 'unitId and status are required' });
      }

      const unit = await buildingUnitService.updateStatus(unitId, status);
      res.json({ unit });
    } catch (error) {
      logger.error('Error in updateStatus:', error);
      res.status(500).json({ error: error.message });
    }
  }
}

module.exports = new BuildingUnitController();
