const { DataTypes } = require('sequelize');
const { sequelize } = require('../../config/database');

const RentPayment = sequelize.define('RentPayment', {
  id: {
    type: DataTypes.INTEGER,
    primaryKey: true,
    autoIncrement: true
  },
  tenancyId: {
    type: DataTypes.INTEGER,
    allowNull: false,
    references: {
      model: 'tenancies',
      key: 'id'
    }
  },
  amount: {
    type: DataTypes.DECIMAL(10, 2),
    allowNull: false
  },
  dueDate: {
    type: DataTypes.DATE,
    allowNull: false
  },
  paidDate: {
    type: DataTypes.DATE,
    allowNull: true
  },
  status: {
    type: DataTypes.ENUM('Pending', 'Paid', 'Overdue'),
    defaultValue: 'Pending'
  },
  paymentMethod: {
    type: DataTypes.STRING,
    allowNull: true
  },
  transactionId: {
    type: DataTypes.STRING,
    allowNull: true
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
  tableName: 'rent_payments',
  paranoid: true, // Enable soft deletes
  hooks: {
    beforeUpdate: (rentPayment) => {
      rentPayment.updatedAt = new Date();
    }
  }
});

// Define associations
RentPayment.associate = (models) => {
  RentPayment.belongsTo(models.Tenancy, { foreignKey: 'tenancyId', as: 'tenancy' });
};

module.exports = RentPayment;
