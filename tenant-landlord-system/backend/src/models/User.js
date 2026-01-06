const mongoose = require('mongoose');

const userSchema = new mongoose.Schema({
  email: { type: String, required: true, unique: true },
  role: { type: String, enum: ['Tenant', 'Landlord', 'Caretaker', 'Admin'], required: true },
  firebaseUid: { type: String, required: true, unique: true },
  name: { type: String, required: true },
  phone: { type: String },
  createdAt: { type: Date, default: Date.now },
  updatedAt: { type: Date, default: Date.now },
  isActive: { type: Boolean, default: true },
  deletedAt: { type: Date, default: null } // Soft delete
});

userSchema.pre('save', function(next) {
  this.updatedAt = Date.now();
  next();
});

module.exports = mongoose.model('User', userSchema);
