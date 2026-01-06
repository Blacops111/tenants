const Tenancy = require('../models/Tenancy');
const logger = require('../utils/logger');

class TenancyService {
  async getTenancies(userId, userRole) {
    try {
      let query = { isActive: true };

      if (userRole === 'Tenant') {
        query.tenantId = userId;
      } else if (userRole === 'Landlord') {
        // Get tenancies for landlord's properties
        const properties = await require('../models/Property').find({ landlordId: userId });
        const propertyIds = properties.map(p => p._id);
        const units = await require('../models/Unit').find({ propertyId: { $in: propertyIds } });
        const unitIds = units.map(u => u._id);
        query.unitId = { $in: unitIds };
      }

      const tenancies = await Tenancy.find(query)
        .populate('tenantId', 'name email')
        .populate({
          path: 'unitId',
          populate: { path: 'propertyId', select: 'name address' }
        });
      return tenancies;
    } catch (error) {
      logger.error('Error getting tenancies:', error);
      throw error;
    }
  }

  async getTenancy(tenancyId, userId, userRole) {
    try {
      const tenancy = await Tenancy.findById(tenancyId)
        .populate('tenantId', 'name email')
        .populate({
          path: 'unitId',
          populate: { path: 'propertyId', select: 'name address landlordId' }
        });

      if (!tenancy) {
        throw new Error('Tenancy not found');
      }

      // Check permissions
      if (userRole === 'Tenant' && tenancy.tenantId._id.toString() !== userId) {
        throw new Error('Access denied');
      } else if (userRole === 'Landlord' && tenancy.unitId.propertyId.landlordId.toString() !== userId) {
        throw new Error('Access denied');
      }

      return tenancy;
    } catch (error) {
      logger.error('Error getting tenancy:', error);
      throw error;
    }
  }

  async createTenancy(tenancyData, userId, userRole) {
    try {
      if (userRole !== 'Landlord' && userRole !== 'Admin') {
        throw new Error('Only landlords and admins can create tenancies');
      }

      // Verify unit exists and belongs to landlord
      const unit = await require('../models/Unit').findById(tenancyData.unitId).populate('propertyId');
      if (!unit) {
        throw new Error('Unit not found');
      }

      if (userRole === 'Landlord' && unit.propertyId.landlordId.toString() !== userId) {
        throw new Error('Access denied');
      }

      // Check if unit is already occupied
      if (unit.isOccupied) {
        throw new Error('Unit is already occupied');
      }

      const tenancy = new Tenancy(tenancyData);
      await tenancy.save();

      // Mark unit as occupied
      await require('../models/Unit').findByIdAndUpdate(unit._id, { isOccupied: true });

      logger.info(`Tenancy created: ${tenancy._id} by ${userId}`);
      return tenancy;
    } catch (error) {
      logger.error('Error creating tenancy:', error);
      throw error;
    }
  }

  async updateTenancy(tenancyId, updateData, userId, userRole) {
    try {
      const tenancy = await Tenancy.findById(tenancyId).populate({
        path: 'unitId',
        populate: { path: 'propertyId' }
      });

      if (!tenancy) {
        throw new Error('Tenancy not found');
      }

      // Check permissions
      if (userRole === 'Tenant' && tenancy.tenantId.toString() !== userId) {
        throw new Error('Access denied');
      } else if (userRole === 'Landlord' && tenancy.unitId.propertyId.landlordId.toString() !== userId) {
        throw new Error('Access denied');
      }

      const updatedTenancy = await Tenancy.findByIdAndUpdate(
        tenancyId,
        { ...updateData, updatedAt: new Date() },
        { new: true }
      );

      logger.info(`Tenancy updated: ${tenancyId} by ${userId}`);
      return updatedTenancy;
    } catch (error) {
      logger.error('Error updating tenancy:', error);
      throw error;
    }
  }

  async deleteTenancy(tenancyId, userId, userRole) {
    try {
      const tenancy = await Tenancy.findById(tenancyId).populate({
        path: 'unitId',
        populate: { path: 'propertyId' }
      });

      if (!tenancy) {
        throw new Error('Tenancy not found');
      }

      // Check permissions
      if (userRole === 'Tenant' && tenancy.tenantId.toString() !== userId) {
        throw new Error('Access denied');
      } else if (userRole === 'Landlord' && tenancy.unitId.propertyId.landlordId.toString() !== userId) {
        throw new Error('Access denied');
      }

      // Mark unit as unoccupied
      await require('../models/Unit').findByIdAndUpdate(tenancy.unitId._id, { isOccupied: false });

      // Soft delete
      await Tenancy.findByIdAndUpdate(tenancyId, { isActive: false, deletedAt: new Date() });

      logger.info(`Tenancy deleted: ${tenancyId} by ${userId}`);
      return { message: 'Tenancy deleted successfully' };
    } catch (error) {
      logger.error('Error deleting tenancy:', error);
      throw error;
    }
  }
}

module.exports = new TenancyService();
