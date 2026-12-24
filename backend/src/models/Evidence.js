const mongoose = require('mongoose');

const evidenceSchema = new mongoose.Schema(
  {
    caseId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'Case',
      required: true,
      index: true,
    },
    userId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      required: true,
      index: true,
    },
    documentId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'Document',
      default: null,
    },
    documentLabel: { type: String, default: '' },
    claimText: { type: String, required: true },
    description: { type: String, default: '' },
    sourceReference: { type: String, default: '' },
    relevance: {
      type: String,
      enum: ['primary', 'supporting', 'needs_review', 'conflicting', 'missing'],
      default: 'supporting',
    },
    verificationStatus: {
      type: String,
      enum: ['supported', 'needs_verification', 'conflicting', 'user_confirmed'],
      default: 'needs_verification',
    },
  },
  { timestamps: true }
);

module.exports = mongoose.model('Evidence', evidenceSchema);
