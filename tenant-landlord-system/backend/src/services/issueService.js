const Issue = require('../models/Issue');
const logger = require('../utils/logger');

class IssueService {
  async getIssues(userId, userRole) {
    try {
      let query = { isActive: true };

      if (userRole === 'Tenant') {
        query.tenantId = userId;
      } else if (userRole === 'Landlord') {
        // Get issues for landlord's properties
        const properties = await require('../models/Property').find({ landlordId: userId });
        const propertyIds = properties.map(p => p._id);
        query.propertyId = { $in: propertyIds };
      } else if (userRole === 'Caretaker') {
        // Caretakers might have access to specific properties, but for now, return all
        query = { isActive: true };
      }

      const issues = await Issue.find(query)
        .populate('propertyId', 'name address')
        .populate('unitId', 'unitNumber type')
        .populate('tenantId', 'name email')
        .sort({ createdAt: -1 });
      return issues;
    } catch (error) {
      logger.error('Error getting issues:', error);
      throw error;
    }
  }

  async getIssue(issueId, userId, userRole) {
    try {
      const issue = await Issue.findById(issueId)
        .populate('propertyId', 'name address landlordId')
        .populate('unitId', 'unitNumber type')
        .populate('tenantId', 'name email');

      if (!issue) {
        throw new Error('Issue not found');
      }

      // Check permissions
      if (userRole === 'Tenant' && issue.tenantId._id.toString() !== userId) {
        throw new Error('Access denied');
      } else if (userRole === 'Landlord' && issue.propertyId.landlordId.toString() !== userId) {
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
      const tenancy = await require('../models/Tenancy').findOne({
        tenantId: userId,
        unitId: issueData.unitId,
        isActive: true
      });

      if (!tenancy) {
        throw new Error('You do not have an active tenancy for this unit');
      }

      const issue = new Issue({
        ...issueData,
        tenantId: userId,
        propertyId: tenancy.unitId // Will be set from tenancy
      });
      await issue.save();

      logger.info(`Issue created: ${issue._id} by ${userId}`);
      return issue;
    } catch (error) {
      logger.error('Error creating issue:', error);
      throw error;
    }
  }

  async updateIssue(issueId, updateData, userId, userRole) {
    try {
      const issue = await Issue.findById(issueId).populate('propertyId tenantId');

      if (!issue) {
        throw new Error('Issue not found');
      }

      // Check permissions
      if (userRole === 'Tenant' && issue.tenantId._id.toString() !== userId) {
        throw new Error('Access denied');
      } else if (userRole === 'Landlord' && issue.propertyId.landlordId.toString() !== userId) {
        throw new Error('Access denied');
      }

      const updatedIssue = await Issue.findByIdAndUpdate(
        issueId,
        { ...updateData, updatedAt: new Date() },
        { new: true }
      );

      logger.info(`Issue updated: ${issueId} by ${userId}`);
      return updatedIssue;
    } catch (error) {
      logger.error('Error updating issue:', error);
      throw error;
    }
  }

  async deleteIssue(issueId, userId, userRole) {
    try {
      const issue = await Issue.findById(issueId).populate('propertyId tenantId');

      if (!issue) {
        throw new Error('Issue not found');
      }

      // Check permissions
      if (userRole === 'Tenant' && issue.tenantId._id.toString() !== userId) {
        throw new Error('Access denied');
      } else if (userRole === 'Landlord' && issue.propertyId.landlordId.toString() !== userId) {
        throw new Error('Access denied');
      }

      // Soft delete
      await Issue.findByIdAndUpdate(issueId, { isActive: false, deletedAt: new Date() });

      logger.info(`Issue deleted: ${issueId} by ${userId}`);
      return { message: 'Issue deleted successfully' };
    } catch (error) {
      logger.error('Error deleting issue:', error);
      throw error;
    }
  }
}

module.exports = new IssueService();
