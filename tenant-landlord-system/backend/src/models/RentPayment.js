const mongoose = require('mongoose');

const rentPaymentSchema = new mongoose.Schema({
  tenancyId: { type: mongoose.Schema.Types.ObjectId, ref: 'Tenancy', required: true },
  amount: { type: mongoose.Schema.Types.Decimal128, required: true },
  dueDate: { type: Date, required: true },
  paidDate: { type: Date },
  status: { type: String, enum: ['Pending', 'Paid', 'Overdue'], default: 'Pending' },
  paymentMethod: { type: String },
  transactionId: { type: String },
  createdAt: { type: Date, default: Date.now },
  updatedAt: { type: Date, default: Date.now },
  isActive: { type: Boolean, default: true },
  deletedAt: { type: Date, default: null } // Soft delete
});

rentPaymentSchema.pre('save', function(next) {
  this.updatedAt = Date.now();
  next();
});

module.exports = mongoose.model('RentPayment', rentPaymentSchema);
