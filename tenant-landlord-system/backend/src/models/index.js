const User = require('./User');
const Property = require('./Property');
const Unit = require('./Unit');
const Building = require('./Building');
const BuildingUnit = require('./BuildingUnit');
const Maintenance = require('./Maintenance');
const Tenancy = require('./TenancySequelize');
const RentPayment = require('./RentPaymentSequelize');
const Issue = require('./IssueSequelize');
const AuditLog = require('./AuditLogSequelize');

const models = {
  User,
  Property,
  Unit,
  Building,
  BuildingUnit,
  Maintenance,
  Tenancy,
  RentPayment, // TODO: Convert to Sequelize
  Issue,
  AuditLog
};

Object.keys(models).forEach(modelName => {
  if (models[modelName].associate) {
    models[modelName].associate(models);
  }
});

module.exports = models;
