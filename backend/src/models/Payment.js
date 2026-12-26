const mongoose = require('mongoose');

const paymentSchema = new mongoose.Schema(
  {
    userId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      required: true,
      index: true,
    },
    caseId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'Case',
      default: null,
    },
    serviceType: {
      type: String,
      enum: ['premium_plan', 'extra_documents', 'lawyer_review', 'lawyer_subscription'],
      required: true,
    },
    planLabel: { type: String, required: true },
    amount: { type: Number, required: true, min: 0 },
    currency: { type: String, default: 'PKR' },
    paymentMethod: {
      type: String,
      enum: ['easypaisa', 'jazzcash', 'sandbox'],
      default: 'easypaisa',
    },
    transactionId: { type: String, default: '', trim: true },
    senderNumber: { type: String, default: '', trim: true },
    screenshotFileName: { type: String, default: '' },
    screenshotUrl: { type: String, default: '' },
    status: {
      type: String,
      enum: [
        'pending_verification',
        'approved',
        'rejected',
        'pending',
        'sandbox_succeeded',
        'succeeded',
        'failed',
        'refunded',
      ],
      default: 'pending_verification',
    },
    adminNote: { type: String, default: '' },
    isSandbox: { type: Boolean, default: true },
    providerReference: { type: String, required: true, unique: true },
  },
  { timestamps: true }
);

module.exports = mongoose.model('Payment', paymentSchema);
