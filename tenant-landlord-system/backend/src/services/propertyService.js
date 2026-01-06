const Property = require('../models/Property');
const logger = require('../utils/logger');

class PropertyService {
  async getProperties(userId, userRole) {
    try {
      let query = {};

      if (userRole === 'Tenant') {
        // Tenants can only see properties they have tenancies in
        // This would require joining with Tenancy model, but for simplicity, return all for now
        // In a real app, you'd filter based on user's tenancies
        query = {};
      } else if (userRole === 'Landlord') {
        query = { landlordId: userId, isActive: true };
      } else if (userRole === 'Caretaker') {
        // Caretakers might have access to specific properties, but for now, return all
        query = { isActive: true };
      } else if (userRole === 'Admin') {
        query = {};
      }

      const properties = await Property.find(query).populate('landlordId', 'name email');
      return properties;
    } catch (error) {
      logger.error('Error getting properties:', error);
      throw error;
    }
  }

  async getProperty(propertyId, userId, userRole) {
    try {
      const property = await Property.findById(propertyId).populate('landlordId', 'name email');

      if (!property) {
        throw new Error('Property not found');
      }

      // Check permissions
      if (userRole === 'Landlord' && property.landlordId._id.toString() !== userId) {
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

      const property = new Property({
        ...propertyData,
        landlordId: userId,
      });

      await property.save();
      logger.info(`Property created: ${property._id} by ${userId}`);
      return property;
    } catch (error) {
      logger.error('Error creating property:', error);
      throw error;
    }
  }

  async updateProperty(propertyId, updateData, userId, userRole) {
    try {
      const property = await Property.findById(propertyId);

      if (!property) {
        throw new Error('Property not found');
      }

      // Check permissions
      if (userRole === 'Landlord' && property.landlordId.toString() !== userId) {
        throw new Error('Access denied');
      }

      const updatedProperty = await Property.findByIdAndUpdate(
        propertyId,
        { ...updateData, updatedAt: new Date() },
        { new: true }
      );

      logger.info(`Property updated: ${propertyId} by ${userId}`);
      return updatedProperty;
    } catch (error) {
      logger.error('Error updating property:', error);
      throw error;
    }
  }

  async deleteProperty(propertyId, userId, userRole) {
    try {
      const property = await Property.findById(propertyId);

      if (!property) {
        throw new Error('Property not found');
      }

      // Check permissions
      if (userRole === 'Landlord' && property.landlordId.toString() !== userId) {
        throw new Error('Access denied');
      }

      // Soft delete
      await Property.findByIdAndUpdate(propertyId, { isActive: false, deletedAt: new Date() });

      logger.info(`Property deleted: ${propertyId} by ${userId}`);
      return { message: 'Property deleted successfully' };
    } catch (error) {
      logger.error('Error deleting property:', error);
      throw error;
    }
  }
}

module.exports = new PropertyService();
