const { DataTypes } = require('sequelize');
const { sequelize } = require('../../config/database');

const Property = sequelize.define('Property', {
  id: {
    type: DataTypes.INTEGER,
    primaryKey: true,
    autoIncrement: true
  },
  landlordId: {
    type: DataTypes.INTEGER,
    allowNull: false,
    references: {
      model: 'users',
      key: 'id'
    }
  },
  name: {
    type: DataTypes.STRING,
    allowNull: false
  },
  address: {
    type: DataTypes.TEXT,
    allowNull: false
  },
  totalUnits: {
    type: DataTypes.INTEGER,
    allowNull: false,
    defaultValue: 0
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
  tableName: 'properties',
  paranoid: true, // Enable soft deletes
  hooks: {
    beforeUpdate: (property) => {
      property.updatedAt = new Date();
    }
  }
});

// Define associations
Property.associate = (models) => {
  Property.belongsTo(models.User, { foreignKey: 'landlordId', as: 'landlord' });
  Property.hasMany(models.Unit, { foreignKey: 'propertyId', as: 'units' });
  Property.hasMany(models.Issue, { foreignKey: 'propertyId', as: 'issues' });
};

module.exports = Property;
