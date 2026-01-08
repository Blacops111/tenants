const { DataTypes } = require('sequelize');
const { sequelize } = require('../../config/database');

const AuditLog = sequelize.define('AuditLog', {
  id: {
    type: DataTypes.INTEGER,
    autoIncrement: true,
    primaryKey: true
  },

  userId: {
    type: DataTypes.INTEGER,
    allowNull: false
  },

  propertyId: {
    type: DataTypes.INTEGER,
    allowNull: true
  },

  action: {
    type: DataTypes.STRING,
    allowNull: false
  },

  details: {
    type: DataTypes.JSON,
    allowNull: true
  },

  timestamp: {
    type: DataTypes.DATE,
    defaultValue: DataTypes.NOW
  }
}, {
  tableName: 'audit_logs',
  timestamps: false
});

module.exports = AuditLog;
