const issueService = require('../services/issueService');
const { logger } = require('../utils/logger');

class IssueController {
  async getIssues(req, res) {
    try {
      const { userId, role } = req.user;
      const issues = await issueService.getIssues(userId, role);
      res.json({ issues });
    } catch (error) {
      logger.error('Error in getIssues:', error);
      res.status(500).json({ error: error.message });
    }
  }

  async getIssue(req, res) {
    try {
      const { id } = req.params;
      const { userId, role } = req.user;
      const issue = await issueService.getIssue(id, userId, role);
      res.json({ issue });
    } catch (error) {
      logger.error('Error in getIssue:', error);
      res.status(error.message === 'Issue not found' ? 404 : 403).json({ error: error.message });
    }
  }

  async createIssue(req, res) {
    try {
      const { propertyId, unitId, title, description, priority, images } = req.body;
      const { userId, role } = req.user;

      if (!propertyId || !unitId || !title || !description) {
        return res.status(400).json({ error: 'Property ID, unit ID, title, and description are required' });
      }

      const issue = await issueService.createIssue({
        propertyId,
        unitId,
        title,
        description,
        priority,
        images
      }, userId, role);
      res.status(201).json({ issue });
    } catch (error) {
      logger.error('Error in createIssue:', error);
      res.status(500).json({ error: error.message });
    }
  }

  async updateIssue(req, res) {
    try {
      const { id } = req.params;
      const { title, description, status, priority, images } = req.body;
      const { userId, role } = req.user;

      const updateData = {};
      if (title !== undefined) updateData.title = title;
      if (description !== undefined) updateData.description = description;
      if (status !== undefined) updateData.status = status;
      if (priority !== undefined) updateData.priority = priority;
      if (images !== undefined) updateData.images = images;

      const issue = await issueService.updateIssue(id, updateData, userId, role);
      res.json({ issue });
    } catch (error) {
      logger.error('Error in updateIssue:', error);
      res.status(error.message === 'Issue not found' ? 404 : 403).json({ error: error.message });
    }
  }

  async deleteIssue(req, res) {
    try {
      const { id } = req.params;
      const { userId, role } = req.user;
      const result = await issueService.deleteIssue(id, userId, role);
      res.json(result);
    } catch (error) {
      logger.error('Error in deleteIssue:', error);
      res.status(error.message === 'Issue not found' ? 404 : 403).json({ error: error.message });
    }
  }
}

module.exports = new IssueController();
