const { DataTypes } = require('sequelize');
const { sequelize } = require('../../config/database');

const BuildingUnit = sequelize.define('BuildingUnit', {
  id: {
    type: DataTypes.INTEGER,
    primaryKey: true,
    autoIncrement: true
  },
  buildingId: {
    type: DataTypes.INTEGER,
    allowNull: false,
    references: {
      model: 'buildings',
      key: 'id'
    }
  },
  unitNumber: {
    type: DataTypes.STRING,
    allowNull: false
  },
  price: {
    type: DataTypes.DECIMAL(10, 2),
    allowNull: false
  },
  status: {
    type: DataTypes.ENUM('VACANT', 'OCCUPIED'),
    allowNull: false,
    defaultValue: 'VACANT'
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
  tableName: 'building_units',
  hooks: {
    beforeUpdate: (unit) => {
      unit.updatedAt = new Date();
    }
  }
});

BuildingUnit.associate = (models) => {
  BuildingUnit.belongsTo(models.Building, { foreignKey: 'buildingId', as: 'building' });
};

module.exports = BuildingUnit;
