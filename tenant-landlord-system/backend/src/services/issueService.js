const models = require('../models');
const { Op } = require('sequelize');
const { logger } = require('../utils/logger');

class IssueService {
  async getIssues(userId, userRole) {
    try {
      let whereClause = { isActive: true };

      if (userRole === 'Tenant') {
        whereClause.tenantId = userId;
      } else if (userRole === 'Landlord') {
        // Get issues for landlord's properties
        const properties = await models.Property.findAll({ where: { landlordId: userId } });
        const propertyIds = properties.map(p => p.id);
        whereClause.propertyId = { [Op.in]: propertyIds };
      } else if (userRole === 'Caretaker') {
        // Caretakers might have access to specific properties, but for now, return all
        whereClause = { isActive: true };
      }

      const issues = await models.Issue.findAll({
        where: whereClause,
        include: [
          { model: models.Property, as: 'property', attributes: ['name', 'address'] },
          { model: models.Unit, as: 'unit', attributes: ['unitNumber', 'status'] },
          { model: models.User, as: 'tenant', attributes: ['name', 'email'] }
        ],
        order: [['createdAt', 'DESC']]
      });
      return issues;
    } catch (error) {
      logger.error('Error getting issues:', error);
      throw error;
    }
  }

  async getIssue(issueId, userId, userRole) {
    try {
      const issue = await models.Issue.findByPk(issueId, {
        include: [
          { model: models.Property, as: 'property', attributes: ['name', 'address', 'landlordId'] },
          { model: models.Unit, as: 'unit', attributes: ['unitNumber', 'status'] },
          { model: models.User, as: 'tenant', attributes: ['name', 'email'] }
        ]
      });

      if (!issue) {
        throw new Error('Issue not found');
      }

      // Check permissions
      if (userRole === 'Tenant' && issue.tenant.id.toString() !== userId) {
        throw new Error('Access denied');
      } else if (userRole === 'Landlord' && issue.property.landlordId.toString() !== userId) {
        throw new Error('Access denied');
      }

      return issue;
    } catch (error) {
      logger.error('Error getting issue:', error);
      throw error;
    }
  }

  async createIssue(issueData, userId, userRole) {
    try {
      // Only tenants can create issues
      if (userRole !== 'Tenant') {
        throw new Error('Only tenants can create issues');
      }

      // Verify tenant has tenancy for the unit
      const tenancy = await models.Tenancy.findOne({
        where: {
          tenantId: userId,
          unitId: issueData.unitId,
          isActive: true
        }
      });

      if (!tenancy) {
        throw new Error('You do not have an active tenancy for this unit');
      }

      const issue = await models.Issue.create({
        ...issueData,
        tenantId: userId,
        propertyId: tenancy.unitId // Will be set from tenancy
      });

      logger.info(`Issue created: ${issue.id} by ${userId}`);
      return issue;
    } catch (error) {
      logger.error('Error creating issue:', error);
      throw error;
    }
  }

  async updateIssue(issueId, updateData, userId, userRole) {
    try {
      const issue = await models.Issue.findByPk(issueId, {
        include: [
          { model: models.Property, as: 'property' },
          { model: models.User, as: 'tenant' }
        ]
      });

      if (!issue) {
        throw new Error('Issue not found');
      }

      // Check permissions
      if (userRole === 'Tenant' && issue.tenant.id.toString() !== userId) {
        throw new Error('Access denied');
      } else if (userRole === 'Landlord' && issue.property.landlordId.toString() !== userId) {
        throw new Error('Access denied');
      }

      const [affectedRows] = await models.Issue.update(
        { ...updateData, updatedAt: new Date() },
        { where: { id: issueId }, returning: true }
      );

      const updatedIssue = await models.Issue.findByPk(issueId);

      logger.info(`Issue updated: ${issueId} by ${userId}`);
      return updatedIssue;
    } catch (error) {
      logger.error('Error updating issue:', error);
      throw error;
    }
  }

  async deleteIssue(issueId, userId, userRole) {
    try {
      const issue = await models.Issue.findByPk(issueId, {
        include: [
          { model: models.Property, as: 'property' },
          { model: models.User, as: 'tenant' }
        ]
      });

      if (!issue) {
        throw new Error('Issue not found');
      }

      // Check permissions
      if (userRole === 'Tenant' && issue.tenant.id.toString() !== userId) {
        throw new Error('Access denied');
      } else if (userRole === 'Landlord' && issue.property.landlordId.toString() !== userId) {
        throw new Error('Access denied');
      }

      // Soft delete
      await models.Issue.update(
        { isActive: false, deletedAt: new Date() },
        { where: { id: issueId } }
      );

      logger.info(`Issue deleted: ${issueId} by ${userId}`);
      return { message: 'Issue deleted successfully' };
    } catch (error) {
      logger.error('Error deleting issue:', error);
      throw error;
    }
  }
}

module.exports = new IssueService();
