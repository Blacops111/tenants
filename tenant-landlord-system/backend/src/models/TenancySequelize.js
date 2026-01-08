const { DataTypes } = require('sequelize');
const { sequelize } = require('../../config/database');

const Tenancy = sequelize.define('Tenancy', {
  id: {
    type: DataTypes.INTEGER,
    primaryKey: true,
    autoIncrement: true
  },
  unitId: {
    type: DataTypes.INTEGER,
    allowNull: false,
    references: {
      model: 'units',
      key: 'id'
    }
  },
  tenantId: {
    type: DataTypes.INTEGER,
    allowNull: false,
    references: {
      model: 'users',
      key: 'id'
    }
  },
  startDate: {
    type: DataTypes.DATE,
    allowNull: false
  },
  endDate: {
    type: DataTypes.DATE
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
  tableName: 'tenancies',
  paranoid: true,
  hooks: {
    beforeUpdate: (tenancy) => {
      tenancy.updatedAt = new Date();
    }
  }
});

// Define associations
Tenancy.associate = (models) => {
  Tenancy.belongsTo(models.User, { foreignKey: 'tenantId', as: 'tenant' });
  Tenancy.belongsTo(models.Unit, { foreignKey: 'unitId', as: 'unit' });
  Tenancy.hasMany(models.RentPayment, { foreignKey: 'tenancyId', as: 'rentPayments' });
};

module.exports = Tenancy;
