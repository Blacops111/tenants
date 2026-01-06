const Unit = require('../models/Unit');
const logger = require('../utils/logger');

class UnitService {
  async getUnits(userId, userRole, propertyId = null) {
    try {
      let query = { isActive: true };

      if (propertyId) {
        query.propertyId = propertyId;
      }

      if (userRole === 'Tenant') {
        // Tenants can only see units they have tenancies in
        // This would require joining with Tenancy model
        query = {};
      } else if (userRole === 'Landlord') {
        // Landlords can see units in their properties
        if (propertyId) {
          query.propertyId = propertyId;
        } else {
          // Get units from landlord's properties
          const properties = await require('../models/Property').find({ landlordId: userId });
          const propertyIds = properties.map(p => p._id);
          query.propertyId = { $in: propertyIds };
        }
      }

      const units = await Unit.find(query).populate('propertyId', 'name address');
      return units;
    } catch (error) {
      logger.error('Error getting units:', error);
      throw error;
    }
  }

  async getUnit(unitId, userId, userRole) {
    try {
      const unit = await Unit.findById(unitId).populate('propertyId', 'name address landlordId');

      if (!unit) {
        throw new Error('Unit not found');
      }

      // Check permissions
      if (userRole === 'Landlord' && unit.propertyId.landlordId.toString() !== userId) {
        throw new Error('Access denied');
      }

      return unit;
    } catch (error) {
      logger.error('Error getting unit:', error);
      throw error;
    }
  }

  async createUnit(unitData, userId, userRole) {
    try {
      if (userRole !== 'Landlord' && userRole !== 'Admin') {
        throw new Error('Only landlords and admins can create units');
      }

      // Verify property ownership
      const property = await require('../models/Property').findById(unitData.propertyId);
      if (!property) {
        throw new Error('Property not found');
      }

      if (userRole === 'Landlord' && property.landlordId.toString() !== userId) {
        throw new Error('Access denied');
      }

      const unit = new Unit(unitData);
      await unit.save();
      logger.info(`Unit created: ${unit._id} by ${userId}`);
      return unit;
    } catch (error) {
      logger.error('Error creating unit:', error);
      throw error;
    }
  }

  async updateUnit(unitId, updateData, userId, userRole) {
    try {
      const unit = await Unit.findById(unitId).populate('propertyId');

      if (!unit) {
        throw new Error('Unit not found');
      }

      // Check permissions
      if (userRole === 'Landlord' && unit.propertyId.landlordId.toString() !== userId) {
        throw new Error('Access denied');
      }

      const updatedUnit = await Unit.findByIdAndUpdate(
        unitId,
        { ...updateData, updatedAt: new Date() },
        { new: true }
      );

      logger.info(`Unit updated: ${unitId} by ${userId}`);
      return updatedUnit;
    } catch (error) {
      logger.error('Error updating unit:', error);
      throw error;
    }
  }

  async deleteUnit(unitId, userId, userRole) {
    try {
      const unit = await Unit.findById(unitId).populate('propertyId');

      if (!unit) {
        throw new Error('Unit not found');
      }

      // Check permissions
      if (userRole === 'Landlord' && unit.propertyId.landlordId.toString() !== userId) {
        throw new Error('Access denied');
      }

      // Soft delete
      await Unit.findByIdAndUpdate(unitId, { isActive: false, deletedAt: new Date() });

      logger.info(`Unit deleted: ${unitId} by ${userId}`);
      return { message: 'Unit deleted successfully' };
    } catch (error) {
      logger.error('Error deleting unit:', error);
      throw error;
    }
  }
}

module.exports = new UnitService();
