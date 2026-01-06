const { DataTypes } = require('sequelize');
const { sequelize } = require('../../config/database');

const Unit = sequelize.define('Unit', {
  id: {
    type: DataTypes.INTEGER,
    primaryKey: true,
    autoIncrement: true
  },
  propertyId: {
    type: DataTypes.INTEGER,
    allowNull: false,
    references: {
      model: 'properties',
      key: 'id'
    }
  },
  unitNumber: {
    type: DataTypes.STRING,
    allowNull: false
  },
  status: {
    type: DataTypes.ENUM('Occupied', 'Vacant'),
    defaultValue: 'Vacant'
  },
  isActive: {
    type: DataTypes.BOOLEAN,
    defaultValue: true
  },
  deletedAt: {
    type: DataTypes.DATE,
    allowNull: true
  },
  createdAt: {
    type: DataTypes.DATE,
    defaultValue: DataTypes.NOW
  },
  updatedAt: {
    type: DataTypes.DATE,
    defaultValue: DataTypes.NOW
  }
}, {
  tableName: 'units',
  paranoid: true, // Enable soft deletes
  hooks: {
    beforeUpdate: (unit) => {
      unit.updatedAt = new Date();
    }
  }
});

// Define associations
Unit.associate = (models) => {
  Unit.belongsTo(models.Property, { foreignKey: 'propertyId', as: 'property' });
  Unit.hasMany(models.Tenancy, { foreignKey: 'unitId', as: 'tenancies' });
  Unit.hasMany(models.Issue, { foreignKey: 'unitId', as: 'issues' });
  Unit.hasMany(models.RentPayment, { foreignKey: 'unitId', as: 'rentPayments' });
};

module.exports = Unit;
