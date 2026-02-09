const models = require('../models');
const { logger } = require('../utils/logger');

class BuildingService {
  async createBuilding(data) {
    try {
      const building = await models.Building.create(data);
      logger.info(`Building created: ${building.id}`);
      return building;
    } catch (error) {
      logger.error('Error creating building:', error);
      throw error;
    }
  }

  async listBuildings() {
    try {
      return await models.Building.findAll({
        order: [['createdAt', 'DESC']]
      });
    } catch (error) {
      logger.error('Error listing buildings:', error);
      throw error;
    }
  }
}

module.exports = new BuildingService();
