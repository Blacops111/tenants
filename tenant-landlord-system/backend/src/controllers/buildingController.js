const buildingService = require('../services/buildingService');
const { logger } = require('../utils/logger');

class BuildingController {
  async createBuilding(req, res) {
    try {
      const { name, location, type, caretakerPhone } = req.body;

      if (!name || !location || !type) {
        return res.status(400).json({ error: 'name, location, and type are required' });
      }

      const building = await buildingService.createBuilding({
        name,
        location,
        type,
        caretakerPhone
      });

      res.status(201).json({ building });
    } catch (error) {
      logger.error('Error in createBuilding:', error);
      res.status(500).json({ error: error.message });
    }
  }

  async listBuildings(req, res) {
    try {
      const buildings = await buildingService.listBuildings();
      res.json({ buildings });
    } catch (error) {
      logger.error('Error in listBuildings:', error);
      res.status(500).json({ error: error.message });
    }
  }
}

module.exports = new BuildingController();
