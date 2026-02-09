const models = require('../models');
const { Op } = require('sequelize');
const { logger } = require('../utils/logger');

class RentService {
  async getRentPayments(userId, userRole) {
    try {
      const activeClause = { [Op.or]: [{ isActive: true }, { isActive: null }] };
      let whereClause = { [Op.and]: [activeClause] };

      if (userRole === 'Tenant') {
        // Get rent payments for tenant's tenancies
        const tenancies = await models.Tenancy.findAll({
          where: {
            [Op.and]: [activeClause, { tenantId: userId }]
          }
        });
        const tenancyIds = tenancies.map(t => t.id);
        whereClause[Op.and].push({ tenancyId: { [Op.in]: tenancyIds } });
      } else if (userRole === 'Landlord') {
        // Get rent payments for landlord's properties
        const properties = await models.Property.findAll({ where: { landlordId: userId } });
        const propertyIds = properties.map(p => p.id);
        const units = await models.Unit.findAll({ where: { propertyId: { [Op.in]: propertyIds } } });
        const unitIds = units.map(u => u.id);
        const tenancies = await models.Tenancy.findAll({
          where: {
            [Op.and]: [activeClause, { unitId: { [Op.in]: unitIds } }]
          }
        });
        const tenancyIds = tenancies.map(t => t.id);
        whereClause[Op.and].push({ tenancyId: { [Op.in]: tenancyIds } });
      }

      const rentPayments = await models.RentPayment.findAll({
        where: whereClause,
        include: [
          {
            model: models.Tenancy,
            as: 'tenancy',
            include: [
              { model: models.User, as: 'tenant', attributes: ['name', 'email'] },
              {
                model: models.Unit,
                as: 'unit',
                include: [
                  { model: models.Property, as: 'property', attributes: ['name', 'address'] }
                ]
              }
            ]
          }
        ],
        order: [['dueDate', 'DESC']]
      });
      return rentPayments;
    } catch (error) {
      logger.error('Error getting rent payments:', error);
      throw error;
    }
  }

  async getRentPayment(rentPaymentId, userId, userRole) {
    try {
      const rentPayment = await models.RentPayment.findByPk(rentPaymentId, {
        include: [
          {
            model: models.Tenancy,
            as: 'tenancy',
            include: [
              { model: models.User, as: 'tenant', attributes: ['name', 'email'] },
              {
                model: models.Unit,
                as: 'unit',
                include: [
                  { model: models.Property, as: 'property', attributes: ['name', 'address', 'landlordId'] }
                ]
              }
            ]
          }
        ]
      });

      if (!rentPayment) {
        throw new Error('Rent payment not found');
      }

      // Check permissions
      if (userRole === 'Tenant' && rentPayment.tenancy.tenant.id.toString() !== userId) {
        throw new Error('Access denied');
      } else if (userRole === 'Landlord' && rentPayment.tenancy.unit.property.landlordId.toString() !== userId) {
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
      const rentPayment = await models.RentPayment.findByPk(rentPaymentId, {
        include: [
          {
            model: models.Tenancy,
            as: 'tenancy',
            include: [
              {
                model: models.Unit,
                as: 'unit',
                include: [
                  { model: models.Property, as: 'property' }
                ]
              }
            ]
          }
        ]
      });

      if (!rentPayment) {
        throw new Error('Rent payment not found');
      }

      // Check permissions
      if (userRole === 'Tenant' && rentPayment.tenancy.tenantId.toString() !== userId) {
        throw new Error('Access denied');
      } else if (userRole === 'Landlord' && rentPayment.tenancy.unit.property.landlordId.toString() !== userId) {
        throw new Error('Access denied');
      }

      const [affectedRows] = await models.RentPayment.update(
        { ...updateData, updatedAt: new Date() },
        { where: { id: rentPaymentId }, returning: true }
      );

      const updatedRentPayment = await models.RentPayment.findByPk(rentPaymentId);

      logger.info(`Rent payment updated: ${rentPaymentId} by ${userId}`);
      return updatedRentPayment;
    } catch (error) {
      logger.error('Error updating rent payment:', error);
      throw error;
    }
  }

  async deleteRentPayment(rentPaymentId, userId, userRole) {
    try {
      const rentPayment = await models.RentPayment.findByPk(rentPaymentId, {
        include: [
          {
            model: models.Tenancy,
            as: 'tenancy',
            include: [
              {
                model: models.Unit,
                as: 'unit',
                include: [
                  { model: models.Property, as: 'property' }
                ]
              }
            ]
          }
        ]
      });

      if (!rentPayment) {
        throw new Error('Rent payment not found');
      }

      // Check permissions
      if (userRole === 'Landlord' && rentPayment.tenancy.unit.property.landlordId.toString() !== userId) {
        throw new Error('Access denied');
      }

      // Soft delete
      await models.RentPayment.update(
        { isActive: false, deletedAt: new Date() },
        { where: { id: rentPaymentId } }
      );

      logger.info(`Rent payment deleted: ${rentPaymentId} by ${userId}`);
      return { message: 'Rent payment deleted successfully' };
    } catch (error) {
      logger.error('Error deleting rent payment:', error);
      throw error;
    }
  }
}

module.exports = new RentService();
