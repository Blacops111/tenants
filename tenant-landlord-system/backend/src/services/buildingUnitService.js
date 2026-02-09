const models = require('../models');
const { logger } = require('../utils/logger');

class BuildingUnitService {
  async createUnit(data) {
    try {
      const building = await models.Building.findByPk(data.buildingId);
      if (!building) {
        throw new Error('Building not found');
      }

      const unit = await models.BuildingUnit.create(data);
      logger.info(`Building unit created: ${unit.id}`);
      return unit;
    } catch (error) {
      logger.error('Error creating building unit:', error);
      throw error;
    }
  }

  async listUnits(buildingId) {
    try {
      return await models.BuildingUnit.findAll({
        where: { buildingId },
        order: [['unitNumber', 'ASC']]
      });
    } catch (error) {
      logger.error('Error listing building units:', error);
      throw error;
    }
  }

  async updateStatus(unitId, status) {
    try {
      const unit = await models.BuildingUnit.findByPk(unitId);
      if (!unit) {
        throw new Error('Unit not found');
      }

      await unit.update({ status });
      logger.info(`Building unit status updated: ${unitId} => ${status}`);
      return unit;
    } catch (error) {
      logger.error('Error updating building unit status:', error);
      throw error;
    }
  }
}

module.exports = new BuildingUnitService();
