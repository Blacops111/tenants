const { DataTypes } = require('sequelize');
const { sequelize } = require('../../config/database');

const Tenancy = sequelize.define('Tenancy', {
  id: {
    type: DataTypes.INTEGER,
    autoIncrement: true,
    primaryKey: true
  },

  unitId: {
    type: DataTypes.INTEGER,
    allowNull: false
  },

  tenantId: {
    type: DataTypes.INTEGER,
    allowNull: false
  },

  startDate: {
    type: DataTypes.DATE,
    allowNull: false
  },

  endDate: {
    type: DataTypes.DATE,
    allowNull: true
  },

  rentAmount: {
    type: DataTypes.DECIMAL(10, 2),
    allowNull: false
  },

  status: {
    type: DataTypes.ENUM('Active', 'Inactive'),
    defaultValue: 'Active'
  },

  isActive: {
    type: DataTypes.BOOLEAN,
    defaultValue: true
  },

  createdAt: {
    type: DataTypes.DATE,
    defaultValue: DataTypes.NOW
  },

  updatedAt: {
    type: DataTypes.DATE,
    defaultValue: DataTypes.NOW
  },

  deletedAt: {
    type: DataTypes.DATE,
    allowNull: true
  }
}, {
  tableName: 'tenancies',
  paranoid: true,       // enables soft deletes using deletedAt
  timestamps: true      // handles createdAt & updatedAt automatically
});

module.exports = Tenancy;

