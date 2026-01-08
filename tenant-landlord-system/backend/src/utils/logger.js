const winston = require('winston');
const { AuditLog } = require('../models');

const logger = winston.createLogger({
  level: process.env.LOG_LEVEL || 'info',
  format: winston.format.combine(
    winston.format.timestamp(),
    winston.format.errors({ stack: true }),
    winston.format.json()
  ),
  defaultMeta: { service: 'tenant-landlord-backend' },
  transports: [
    // Write all logs with importance level of `error` or less to `error.log`
    new winston.transports.File({ filename: 'logs/error.log', level: 'error' }),
    // Write all logs with importance level of `info` or less to `combined.log`
    new winston.transports.File({ filename: 'logs/combined.log' }),
  ],
});

// If we're not in production then log to the console with a simple format
if (process.env.NODE_ENV !== 'production') {
  logger.add(new winston.transports.Console({
    format: winston.format.combine(
      winston.format.colorize(),
      winston.format.simple()
    )
  }));
}

// Function to create an audit log entry
const createAuditLog = async (userId, action, details = {}, propertyId = null) => {
  try {
    await AuditLog.create({
      userId,
      propertyId,
      action,
      details: JSON.stringify(details), // Sequelize stores as JSON
      timestamp: new Date(),
    });
    logger.info(`Audit log created: ${action} by user ${userId}`);
  } catch (error) {
    logger.error('Error creating audit log:', error);
  }
};

module.exports = {
  logger,
  createAuditLog,
};
