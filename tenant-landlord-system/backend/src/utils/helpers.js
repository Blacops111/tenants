const crypto = require('crypto');
const { logger } = require('./logger');

// Function to generate a random string
const generateRandomString = (length = 32) => {
  return crypto.randomBytes(length).toString('hex');
};

// Function to validate email format
const isValidEmail = (email) => {
  const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
  return emailRegex.test(email);
};

// Function to validate phone number (basic validation)
const isValidPhoneNumber = (phone) => {
  const phoneRegex = /^\+?[\d\s\-\(\)]+$/;
  return phoneRegex.test(phone);
};

// Function to format date to YYYY-MM-DD
const formatDate = (date) => {
  const d = new Date(date);
  const year = d.getFullYear();
  const month = String(d.getMonth() + 1).padStart(2, '0');
  const day = String(d.getDate()).padStart(2, '0');
  return `${year}-${month}-${day}`;
};

// Function to calculate days between two dates
const daysBetween = (date1, date2) => {
  const oneDay = 24 * 60 * 60 * 1000; // hours*minutes*seconds*milliseconds
  const firstDate = new Date(date1);
  const secondDate = new Date(date2);
  return Math.round(Math.abs((firstDate - secondDate) / oneDay));
};

// Function to check if a date is in the past
const isDateInPast = (date) => {
  const today = new Date();
  today.setHours(0, 0, 0, 0);
  const checkDate = new Date(date);
  checkDate.setHours(0, 0, 0, 0);
  return checkDate < today;
};

// Function to sanitize string input
const sanitizeString = (str) => {
  return str.replace(/[<>]/g, '').trim();
};

// Function to generate a unique ID
const generateUniqueId = () => {
  return crypto.randomUUID();
};

// Function to handle async errors in routes
const asyncHandler = (fn) => (req, res, next) => {
  Promise.resolve(fn(req, res, next)).catch((error) => {
    logger.error('Async error:', error);
    next(error);
  });
};

// Function to paginate results
const paginate = (page, limit) => {
  const currentPage = parseInt(page, 10) || 1;
  const currentLimit = parseInt(limit, 10) || 10;
  const skip = (currentPage - 1) * currentLimit;

  return { skip, limit: currentLimit, page: currentPage };
};

module.exports = {
  generateRandomString,
  isValidEmail,
  isValidPhoneNumber,
  formatDate,
  daysBetween,
  isDateInPast,
  sanitizeString,
  generateUniqueId,
  asyncHandler,
  paginate,
};
