const nodemailer = require('nodemailer');
const { logger } = require('./logger');

// Create transporter
const transporter = nodemailer.createTransporter({
  host: process.env.EMAIL_HOST || 'smtp.gmail.com',
  port: process.env.EMAIL_PORT || 587,
  secure: false, // true for 465, false for other ports
  auth: {
    user: process.env.EMAIL_USER,
    pass: process.env.EMAIL_PASS,
  },
});

// Function to send email
const sendEmail = async (to, subject, text, html = null) => {
  try {
    const mailOptions = {
      from: process.env.EMAIL_FROM || process.env.EMAIL_USER,
      to,
      subject,
      text,
      html,
    };

    const info = await transporter.sendMail(mailOptions);
    logger.info(`Email sent: ${info.messageId}`);
    return { success: true, messageId: info.messageId };
  } catch (error) {
    logger.error('Error sending email:', error);
    throw new Error('Failed to send email');
  }
};

// Function to send welcome email to new user
const sendWelcomeEmail = async (to, userName) => {
  const subject = 'Welcome to Tenant-Landlord Management System';
  const text = `Hello ${userName},\n\nWelcome to our platform! Your account has been created successfully.\n\nBest regards,\nTenant-Landlord Team`;
  const html = `<p>Hello ${userName},</p><p>Welcome to our platform! Your account has been created successfully.</p><p>Best regards,<br>Tenant-Landlord Team</p>`;

  return await sendEmail(to, subject, text, html);
};

// Function to send rent reminder email
const sendRentReminderEmail = async (to, tenantName, amount, dueDate) => {
  const subject = 'Rent Payment Reminder';
  const text = `Dear ${tenantName},\n\nThis is a reminder that your rent payment of $${amount} is due on ${dueDate}.\n\nPlease ensure timely payment to avoid any penalties.\n\nBest regards,\nTenant-Landlord Team`;
  const html = `<p>Dear ${tenantName},</p><p>This is a reminder that your rent payment of <strong>$${amount}</strong> is due on <strong>${dueDate}</strong>.</p><p>Please ensure timely payment to avoid any penalties.</p><p>Best regards,<br>Tenant-Landlord Team</p>`;

  return await sendEmail(to, subject, text, html);
};

module.exports = {
  sendEmail,
  sendWelcomeEmail,
  sendRentReminderEmail,
};
