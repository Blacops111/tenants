const express = require('express');
const router = express.Router();
const issueController = require('../controllers/issueController');
const { authenticate, authorize, auditLog } = require('../middlewares/auth');

// All routes require authentication
router.use(authenticate);

// Get all issues
router.get('/', issueController.getIssues);

// Get issue by ID
router.get('/:id', issueController.getIssue);

// Create new issue (Tenant only)
router.post('/', authorize(['Tenant']), auditLog('CREATE_ISSUE'), issueController.createIssue);

// Update issue
router.put('/:id', authorize(['Tenant', 'Landlord', 'Caretaker']), auditLog('UPDATE_ISSUE'), issueController.updateIssue);

// Delete issue
router.delete('/:id', authorize(['Tenant', 'Landlord']), auditLog('DELETE_ISSUE'), issueController.deleteIssue);

module.exports = router;
