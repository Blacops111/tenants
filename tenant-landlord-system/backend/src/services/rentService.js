const RentPayment = require('../models/RentPayment');
const logger = require('../utils/logger');

class RentService {
  async getRentPayments(userId, userRole) {
    try {
      let query = { isActive: true };

      if (userRole === 'Tenant') {
        // Get rent payments for tenant's tenancies
        const tenancies = await require('../models/Tenancy').find({ tenantId: userId, isActive: true });
        const tenancyIds = tenancies.map(t => t._id);
        query.tenancyId = { $in: tenancyIds };
      } else if (userRole === 'Landlord') {
        // Get rent payments for landlord's properties
        const properties = await require('../models/Property').find({ landlordId: userId });
        const propertyIds = properties.map(p => p._id);
        const units = await require('../models/Unit').find({ propertyId: { $in: propertyIds } });
        const unitIds = units.map(u => u._id);
        const tenancies = await require('../models/Tenancy').find({ unitId: { $in: unitIds }, isActive: true });
        const tenancyIds = tenancies.map(t => t._id);
        query.tenancyId = { $in: tenancyIds };
      }

      const rentPayments = await RentPayment.find(query)
        .populate({
          path: 'tenancyId',
          populate: [
            { path: 'tenantId', select: 'name email' },
            { path: 'unitId', populate: { path: 'propertyId', select: 'name address' } }
          ]
        })
        .sort({ dueDate: -1 });
      return rentPayments;
    } catch (error) {
      logger.error('Error getting rent payments:', error);
      throw error;
    }
  }

  async getRentPayment(rentPaymentId, userId, userRole) {
    try {
      const rentPayment = await RentPayment.findById(rentPaymentId)
        .populate({
          path: 'tenancyId',
          populate: [
            { path: 'tenantId', select: 'name email' },
            { path: 'unitId', populate: { path: 'propertyId', select: 'name address landlordId' } }
          ]
        });

      if (!rentPayment) {
        throw new Error('Rent payment not found');
      }

      // Check permissions
      if (userRole === 'Tenant' && rentPayment.tenancyId.tenantId._id.toString() !== userId) {
        throw new Error('Access denied');
      } else if (userRole === 'Landlord' && rentPayment.tenancyId.unitId.propertyId.landlordId.toString() !== userId) {
        throw new Error('Access denied');
      }

      return rentPayment;
    } catch (error) {
      logger.error('Error getting rent payment:', error);
      throw error;
    }
  }

  async createRentPayment(rentPaymentData, userId, userRole) {
    try {
      if (userRole !== 'Landlord' && userRole !== 'Admin') {
        throw new Error('Only landlords and admins can create rent payments');
      }

      // Verify tenancy exists and belongs to landlord
      const tenancy = await require('../models/Tenancy').findById(rentPaymentData.tenancyId).populate({
        path: 'unitId',
        populate: { path: 'propertyId' }
      });

      if (!tenancy) {
        throw new Error('Tenancy not found');
      }

      if (userRole === 'Landlord' && tenancy.unitId.propertyId.landlordId.toString() !== userId) {
        throw new Error('Access denied');
      }

      const rentPayment = new RentPayment(rentPaymentData);
      await rentPayment.save();

      logger.info(`Rent payment created: ${rentPayment._id} by ${userId}`);
      return rentPayment;
    } catch (error) {
      logger.error('Error creating rent payment:', error);
      throw error;
    }
  }

  async updateRentPayment(rentPaymentId, updateData, userId, userRole) {
    try {
      const rentPayment = await RentPayment.findById(rentPaymentId).populate({
        path: 'tenancyId',
        populate: {
          path: 'unitId',
          populate: { path: 'propertyId' }
        }
      });

      if (!rentPayment) {
        throw new Error('Rent payment not found');
      }

      // Check permissions
      if (userRole === 'Tenant' && rentPayment.tenancyId.tenantId.toString() !== userId) {
        throw new Error('Access denied');
      } else if (userRole === 'Landlord' && rentPayment.tenancyId.unitId.propertyId.landlordId.toString() !== userId) {
        throw new Error('Access denied');
      }

      const updatedRentPayment = await RentPayment.findByIdAndUpdate(
        rentPaymentId,
        { ...updateData, updatedAt: new Date() },
        { new: true }
      );

      logger.info(`Rent payment updated: ${rentPaymentId} by ${userId}`);
      return updatedRentPayment;
    } catch (error) {
      logger.error('Error updating rent payment:', error);
      throw error;
    }
  }

  async deleteRentPayment(rentPaymentId, userId, userRole) {
    try {
      const rentPayment = await RentPayment.findById(rentPaymentId).populate({
        path: 'tenancyId',
        populate: {
          path: 'unitId',
          populate: { path: 'propertyId' }
        }
      });

      if (!rentPayment) {
        throw new Error('Rent payment not found');
      }

      // Check permissions
      if (userRole === 'Landlord' && rentPayment.tenancyId.unitId.propertyId.landlordId.toString() !== userId) {
        throw new Error('Access denied');
      }

      // Soft delete
      await RentPayment.findByIdAndUpdate(rentPaymentId, { isActive: false, deletedAt: new Date() });

      logger.info(`Rent payment deleted: ${rentPaymentId} by ${userId}`);
      return { message: 'Rent payment deleted successfully' };
    } catch (error) {
      logger.error('Error deleting rent payment:', error);
      throw error;
    }
  }
}

module.exports = new RentService();
