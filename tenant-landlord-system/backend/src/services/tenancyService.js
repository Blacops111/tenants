const { Op } = require('sequelize');
const models = require('../models');
const { logger } = require('../utils/logger');

class TenancyService {

  async getTenancies(userId, userRole) {
    try {
      if (!userId || !userRole) {
        throw new Error('Missing user context');
      }
      const activeClause = { [Op.or]: [{ isActive: true }, { isActive: null }] };
      const where = { [Op.and]: [activeClause] };

      if (userRole === 'Tenant') {
        where[Op.and].push({ tenantId: userId });
      }

      if (userRole === 'Landlord') {
        // Get landlord properties
        const properties = await models.Property.findAll({
          where: { landlordId: userId },
          attributes: ['id']
        });

        const propertyIds = properties.map(p => p.id);
        if (propertyIds.length === 0) {
          return [];
        }

        // Get units under those properties
        const units = await models.Unit.findAll({
          where: { propertyId: { [Op.in]: propertyIds } },
          attributes: ['id']
        });

        const unitIds = units.map(u => u.id);
        if (unitIds.length === 0) {
          return [];
        }
        where[Op.and].push({ unitId: { [Op.in]: unitIds } });
      }

      return await models.Tenancy.findAll({
        where,
        include: [
          { model: models.User, as: 'tenant', attributes: ['id', 'name', 'email'] },
          {
            model: models.Unit,
            as: 'unit',
            include: [
              {
                model: models.Property,
                as: 'property',
                attributes: ['id', 'name', 'address']
              }
            ]
          }
        ]
      });
    } catch (error) {
      logger.error('Error getting tenancies:', error);
      throw error;
    }
  }

  async getTenancy(tenancyId, userId, userRole) {
    try {
      const tenancy = await models.Tenancy.findByPk(tenancyId, {
        include: [
          { model: models.User, as: 'tenant', attributes: ['id', 'name', 'email'] },
          {
            model: models.Unit,
            as: 'unit',
            include: [
              {
                model: models.Property,
                as: 'property',
                attributes: ['id', 'name', 'address', 'landlordId']
              }
            ]
          }
        ]
      });

      if (!tenancy) throw new Error('Tenancy not found');

      // Permissions
      if (userRole === 'Tenant' && tenancy.tenantId !== userId) {
        throw new Error('Access denied');
      }

      if (
        userRole === 'Landlord' &&
        tenancy.Unit.Property.landlordId !== userId
      ) {
        throw new Error('Access denied');
      }

      return tenancy;
    } catch (error) {
      logger.error('Error getting tenancy:', error);
      throw error;
    }
  }

  async createTenancy(data, userId, userRole) {
    try {
      if (!['Landlord', 'Admin'].includes(userRole)) {
        throw new Error('Only landlords and admins can create tenancies');
      }

      const unit = await Unit.findByPk(data.unitId, {
        include: [Property]
      });

      if (!unit) throw new Error('Unit not found');

      if (
        userRole === 'Landlord' &&
        unit.Property.landlordId !== userId
      ) {
        throw new Error('Access denied');
      }

      if (unit.isOccupied) {
        throw new Error('Unit is already occupied');
      }

      const tenancy = await Tenancy.create(data);

      await unit.update({ isOccupied: true });

      logger.info(`Tenancy created: ${tenancy.id} by ${userId}`);
      return tenancy;
    } catch (error) {
      logger.error('Error creating tenancy:', error);
      throw error;
    }
  }

  async updateTenancy(tenancyId, updateData, userId, userRole) {
    try {
      const tenancy = await models.Tenancy.findByPk(tenancyId, {
        include: [
          {
            model: models.Unit,
            include: [models.Property]
          }
        ]
      });

      if (!tenancy) throw new Error('Tenancy not found');

      if (userRole === 'Tenant' && tenancy.tenantId !== userId) {
        throw new Error('Access denied');
      }

      if (
        userRole === 'Landlord' &&
        tenancy.Unit.Property.landlordId !== userId
      ) {
        throw new Error('Access denied');
      }

      await tenancy.update(updateData);

      logger.info(`Tenancy updated: ${tenancyId} by ${userId}`);
      return tenancy;
    } catch (error) {
      logger.error('Error updating tenancy:', error);
      throw error;
    }
  }

  async deleteTenancy(tenancyId, userId, userRole) {
    try {
      const tenancy = await models.Tenancy.findByPk(tenancyId, {
        include: [
          {
            model: models.Unit,
            include: [models.Property]
          }
        ]
      });

      if (!tenancy) throw new Error('Tenancy not found');

      if (userRole === 'Tenant' && tenancy.tenantId !== userId) {
        throw new Error('Access denied');
      }

      if (
        userRole === 'Landlord' &&
        tenancy.Unit.Property.landlordId !== userId
      ) {
        throw new Error('Access denied');
      }

      await tenancy.Unit.update({ isOccupied: false });
      await tenancy.destroy(); // paranoid soft delete

      logger.info(`Tenancy deleted: ${tenancyId} by ${userId}`);
      return { message: 'Tenancy deleted successfully' };
    } catch (error) {
      logger.error('Error deleting tenancy:', error);
      throw error;
    }
  }
}

module.exports = new TenancyService();
