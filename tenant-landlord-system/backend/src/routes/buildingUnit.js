const express = require('express');
const router = express.Router();
const buildingUnitController = require('../controllers/buildingUnitController');
const { authenticate, authorize, auditLog } = require('../middlewares/auth');

router.use(authenticate);
router.use(authorize(['Admin']));

router.post('/', auditLog('CREATE_BUILDING_UNIT'), buildingUnitController.createUnit);
router.get('/:buildingId', buildingUnitController.listUnits);
router.put('/status', auditLog('UPDATE_BUILDING_UNIT_STATUS'), buildingUnitController.updateStatus);

module.exports = router;
