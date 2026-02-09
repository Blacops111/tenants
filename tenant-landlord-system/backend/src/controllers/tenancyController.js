const tenancyService = require('../services/tenancyService');
const { logger } = require('../utils/logger');

class TenancyController {
  async getTenancies(req, res) {
    try {
      const { userId, role } = req.user;
      const tenancies = await tenancyService.getTenancies(userId, role);
      res.json({ tenancies });
    } catch (error) {
      logger.error('Error in getTenancies:', error);
      res.status(500).json({ error: error.message });
    }
  }

  async getTenancy(req, res) {
    try {
      const { id } = req.params;
      const { userId, role } = req.user;
      const tenancy = await tenancyService.getTenancy(id, userId, role);
      res.json({ tenancy });
    } catch (error) {
      logger.error('Error in getTenancy:', error);
      res.status(error.message === 'Tenancy not found' ? 404 : 403).json({ error: error.message });
    }
  }

  async createTenancy(req, res) {
    try {
      const { tenantId, unitId, startDate, endDate, rentAmount, depositAmount, terms } = req.body;
      const { userId, role } = req.user;

      if (!tenantId || !unitId || !startDate || !endDate || rentAmount === undefined) {
        return res.status(400).json({ error: 'Tenant ID, unit ID, dates, and rent amount are required' });
      }

      const tenancy = await tenancyService.createTenancy({
        tenantId,
        unitId,
        startDate: new Date(startDate),
        endDate: new Date(endDate),
        rentAmount: parseFloat(rentAmount),
        depositAmount: depositAmount ? parseFloat(depositAmount) : null,
        terms
      }, userId, role);

      res.status(201).json({ tenancy });
    } catch (error) {
      logger.error('Error in createTenancy:', error);
      res.status(500).json({ error: error.message });
    }
  }

  async updateTenancy(req, res) {
    try {
      const { id } = req.params;
      const { startDate, endDate, rentAmount, depositAmount, terms, status } = req.body;
      const { userId, role } = req.user;

      const updateData = {};
      if (startDate) updateData.startDate = new Date(startDate);
      if (endDate) updateData.endDate = new Date(endDate);
      if (rentAmount !== undefined) updateData.rentAmount = parseFloat(rentAmount);
      if (depositAmount !== undefined) updateData.depositAmount = parseFloat(depositAmount);
      if (terms !== undefined) updateData.terms = terms;
      if (status !== undefined) updateData.status = status;

      const tenancy = await tenancyService.updateTenancy(id, updateData, userId, role);
      res.json({ tenancy });
    } catch (error) {
      logger.error('Error in updateTenancy:', error);
      res.status(error.message === 'Tenancy not found' ? 404 : 403).json({ error: error.message });
    }
  }

  async deleteTenancy(req, res) {
    try {
      const { id } = req.params;
      const { userId, role } = req.user;
      const result = await tenancyService.deleteTenancy(id, userId, role);
      res.json(result);
    } catch (error) {
      logger.error('Error in deleteTenancy:', error);
      res.status(error.message === 'Tenancy not found' ? 404 : 403).json({ error: error.message });
    }
  }
}

module.exports = new TenancyController();
