const admin = require('firebase-admin');
const User = require('../models/User');
const AuditLog = require('../models/AuditLogSequelize');

const authenticate = async (req, res, next) => {
  try {
    const token = req.headers.authorization?.split(' ')[1];
    if (!token) {
      return res.status(401).json({ error: 'No token provided' });
    }

    const decodedToken = await admin.auth().verifyIdToken(token);
    req.user = decodedToken;

    const user = await User.findOne({
      where: { firebaseUid: decodedToken.uid, isActive: true }
    });

    if (!user) {
      return res.status(401).json({ error: 'User not found' });
    }

    req.userDoc = user;
    // Normalize user data so downstream controllers can rely on req.user.userId/role
    if (!req.user) {
      req.user = {};
    }
    req.user.userId = user.id;
    req.user.role = user.role;
    next();
  } catch (error) {
    console.error('Auth error:', error);
    res.status(401).json({ error: 'Invalid token' });
  }
};

const authorize = (allowedRoles = []) => {
  return (req, res, next) => {
    if (!req.userDoc) {
      return res.status(401).json({ error: 'Unauthorized' });
    }

    if (!allowedRoles.includes(req.userDoc.role)) {
      return res.status(403).json({ error: 'Insufficient permissions' });
    }

    next();
  };
};

const apartmentIsolation = async (req, res, next) => {
  try {
    const propertyId = req.params.propertyId || req.body.propertyId;
    if (!propertyId) return next();

    const user = req.userDoc;

    if (user.role === 'Admin') return next();

    if (user.role === 'Landlord') {
      const Property = require('../models/Property');
      const property = await Property.findOne({
        where: {
          id: propertyId,
          landlordId: user.id,
          isActive: true
        }
      });

      if (!property) {
        return res.status(403).json({ error: 'Access denied to this property' });
      }
    }

    if (user.role === 'Tenant') {
      const { Op } = require('sequelize');
      const models = require('../models');
      const activeClause = { [Op.or]: [{ isActive: true }, { isActive: null }] };
      const tenancy = await models.Tenancy.findOne({
        where: {
          [Op.and]: [activeClause, { tenantId: user.id }]
        }
      });

      if (!tenancy) {
        return res.status(403).json({ error: 'No active tenancy found' });
      }

      req.tenancy = tenancy;
    }

    next();
  } catch (error) {
    console.error('Apartment isolation error:', error);
    res.status(500).json({ error: 'Server error' });
  }
};

const auditLog = (action) => {
  return async (req, res, next) => {
    const originalSend = res.send;

    res.send = function (data) {
      if (res.statusCode >= 200 && res.statusCode < 300 && req.userDoc) {
        AuditLog.create({
          userId: req.userDoc.id,
          propertyId: req.params.propertyId || req.body.propertyId,
          action,
          details: {
            method: req.method,
            url: req.url,
            body: req.body
          }
        }).catch(err => console.error('Audit log error:', err));
      }
      originalSend.call(this, data);
    };

    next();
  };
};

module.exports = { authenticate, authorize, apartmentIsolation, auditLog };
