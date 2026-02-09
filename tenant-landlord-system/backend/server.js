require('dotenv').config();
const express = require('express');
const cors = require('cors');
const helmet = require('helmet');
const rateLimit = require('express-rate-limit');
const { logger } = require('./src/utils/logger');
const { connectDB } = require('./config/database'); // Sequelize DB

// Initialize Firebase Admin SDK
require('./config/firebase');

const app = express();
const PORT = process.env.PORT || 5001;

// Middleware
app.use(helmet());
app.use(cors({
  origin: /^http:\/\/localhost:\d+$/,
  credentials: true
}));
app.use(express.json({ limit: '10mb' }));
app.use(express.urlencoded({ extended: true }));

// Rate limiting
const limiter = rateLimit({
  windowMs: 15 * 60 * 1000, // 15 minutes
  max: 100, // limit each IP to 100 requests per windowMs
  message: 'Too many requests from this IP, please try again later.'
});
app.use('/api/', limiter);

// Routes
app.use('/api/v1/auth', require('./src/routes/auth'));
app.use('/api/v1/properties', require('./src/routes/property'));
app.use('/api/v1/units', require('./src/routes/unit'));
app.use('/api/v1/tenancies', require('./src/routes/tenancy'));
app.use('/api/v1/rent', require('./src/routes/rent'));
app.use('/api/v1/rents', require('./src/routes/rent'));
app.use('/api/v1/issues', require('./src/routes/issue'));
app.use('/api/v1/buildings', require('./src/routes/building'));
app.use('/api/v1/building-units', require('./src/routes/buildingUnit'));

// Health check
app.get('/health', (req, res) => {
  res.status(200).json({ status: 'OK', message: 'Server is running' });
});

// Error handling middleware
app.use((err, req, res, next) => {
  logger.error('Unhandled error:', err);
  res.status(500).json({ error: 'Internal server error' });
});

// 404 handler
app.use('*', (req, res) => {
  res.status(404).json({ error: 'Route not found' });
});

// Connect to Sequelize database and then start server
connectDB()
  .then(() => {
    app.listen(PORT, '0.0.0.0', () => {
      logger.info(`Server running on port ${PORT}`);
    });
  })
  .catch(err => {
    logger.error('Failed to connect to database:', err);
    process.exit(1);
  });

module.exports = app;
