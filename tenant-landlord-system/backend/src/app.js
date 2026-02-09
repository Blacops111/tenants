const express = require('express');
const cors = require('cors');
const helmet = require('helmet');
const rateLimit = require('express-rate-limit');
const admin = require('firebase-admin');
const errorHandler = require('./middlewares/error_handler');

// Initialize Firebase Admin
const serviceAccount = require('../config/firebase-service-account.json'); // You'll need to add this file
admin.initializeApp({
  credential: admin.credential.cert(serviceAccount),
});

const app = express();

// Security middleware
app.use(helmet());
app.use(cors({
  origin: process.env.FRONTEND_URL || 'http://localhost:3000',
  credentials: true,
}));

// Rate limiting
const limiter = rateLimit({
  windowMs: 15 * 60 * 1000, // 15 minutes
  max: 100, // limit each IP to 100 requests per windowMs
});
app.use(limiter);

// Body parsing
app.use(express.json({ limit: '10mb' }));
app.use(express.urlencoded({ extended: true }));

// Routes
app.use('/api/v1/auth', require('./routes/auth'));
app.use('/api/v1/properties', require('./routes/property'));
app.use('/api/v1/units', require('./routes/unit'));
app.use('/api/v1/tenancies', require('./routes/tenancy'));
app.use('/api/v1/rent', require('./routes/rent'));
app.use('/api/v1/issues', require('./routes/issue'));
app.use('/api/v1/buildings', require('./routes/building'));
app.use('/api/v1/building-units', require('./routes/buildingUnit'));

// Health check
app.get('/health', (req, res) => {
  res.json({ status: 'OK', timestamp: new Date().toISOString() });
});

// Error handling middleware
app.use(errorHandler);

// 404 handler
app.use('*', (req, res) => {
  res.status(404).json({ error: 'Route not found' });
});

module.exports = app;
