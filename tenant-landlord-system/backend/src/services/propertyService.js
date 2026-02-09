const { Op } = require('sequelize');
const models = require('../models');
const { logger } = require('../utils/logger');

class PropertyService {
  async getProperties(userId, userRole) {
    try {
      const activeClause = { [Op.or]: [{ isActive: true }, { isActive: null }] };
      let where = { [Op.and]: [activeClause] };

      if (userRole === 'Tenant') {
        // Tenants can only see properties they have tenancies in
        // This would require joining with Tenancy model, but for simplicity, return all for now
        // In a real app, you'd filter based on user's tenancies
        // keep activeClause only
      } else if (userRole === 'Landlord') {
        where[Op.and].push({ landlordId: userId });
      } else if (userRole === 'Caretaker') {
        // Caretakers might have access to specific properties, but for now, return all
        // keep activeClause only
      } else if (userRole === 'Admin') {
        // admins can see all, including inactive
        where = {};
      }

      const properties = await models.Property.findAll({
        where,
        include: [
          { model: models.User, as: 'landlord', attributes: ['id', 'name', 'email'] }
        ]
      });
      return properties;
    } catch (error) {
      logger.error('Error getting properties:', error);
      throw error;
    }
  }

  async getProperty(propertyId, userId, userRole) {
    try {
      const property = await models.Property.findByPk(propertyId, {
        include: [
          { model: models.User, as: 'landlord', attributes: ['id', 'name', 'email'] }
        ]
      });

      if (!property) {
        throw new Error('Property not found');
      }

      // Check permissions
      if (userRole === 'Landlord' && property.landlordId.toString() !== userId) {
        throw new Error('Access denied');
      }

      return property;
    } catch (error) {
      logger.error('Error getting property:', error);
      throw error;
    }
  }

  async createProperty(propertyData, userId, userRole) {
    try {
      if (userRole !== 'Landlord' && userRole !== 'Admin') {
        throw new Error('Only landlords and admins can create properties');
      }

      const property = await models.Property.create({
        ...propertyData,
        landlordId: userId,
      });

      logger.info(`Property created: ${property.id} by ${userId}`);
      return property;
    } catch (error) {
      logger.error('Error creating property:', error);
      throw error;
    }
  }

  async updateProperty(propertyId, updateData, userId, userRole) {
    try {
      const property = await models.Property.findByPk(propertyId);

      if (!property) {
        throw new Error('Property not found');
      }

      // Check permissions
      if (userRole === 'Landlord' && property.landlordId.toString() !== userId) {
        throw new Error('Access denied');
      }

      await property.update({ ...updateData, updatedAt: new Date() });

      logger.info(`Property updated: ${propertyId} by ${userId}`);
      return property;
    } catch (error) {
      logger.error('Error updating property:', error);
      throw error;
    }
  }

  async deleteProperty(propertyId, userId, userRole) {
    try {
      const property = await models.Property.findByPk(propertyId);

      if (!property) {
        throw new Error('Property not found');
      }

      // Check permissions
      if (userRole === 'Landlord' && property.landlordId.toString() !== userId) {
        throw new Error('Access denied');
      }

      // Soft delete
      await property.update({ isActive: false, deletedAt: new Date() });

      logger.info(`Property deleted: ${propertyId} by ${userId}`);
      return { message: 'Property deleted successfully' };
    } catch (error) {
      logger.error('Error deleting property:', error);
      throw error;
    }
  }
}

module.exports = new PropertyService();
