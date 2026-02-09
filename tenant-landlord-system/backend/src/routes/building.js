const express = require('express');
const router = express.Router();
const buildingController = require('../controllers/buildingController');
const { authenticate, authorize, auditLog } = require('../middlewares/auth');

router.use(authenticate);
router.use(authorize(['Admin']));

router.post('/', auditLog('CREATE_BUILDING'), buildingController.createBuilding);
router.get('/', buildingController.listBuildings);

module.exports = router;
