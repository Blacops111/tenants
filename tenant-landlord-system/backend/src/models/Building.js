const { DataTypes } = require('sequelize');
const { sequelize } = require('../../config/database');

const Building = sequelize.define('Building', {
  id: {
    type: DataTypes.INTEGER,
    primaryKey: true,
    autoIncrement: true
  },
  name: {
    type: DataTypes.STRING,
    allowNull: false
  },
  location: {
    type: DataTypes.STRING,
    allowNull: false
  },
  type: {
    type: DataTypes.ENUM('RENTAL', 'BNB'),
    allowNull: false
  },
  caretakerPhone: {
    type: DataTypes.STRING,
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
  tableName: 'buildings',
  hooks: {
    beforeUpdate: (building) => {
      building.updatedAt = new Date();
    }
  }
});

Building.associate = (models) => {
  Building.hasMany(models.BuildingUnit, { foreignKey: 'buildingId', as: 'units' });
};

module.exports = Building;
