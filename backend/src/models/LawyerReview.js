const mongoose = require('mongoose');

const lawyerReviewSchema = new mongoose.Schema(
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
    lawyerId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      default: null,
      index: true,
    },
    serviceType: {
      type: String,
      enum: ['written_review', 'consultation'],
      default: 'written_review',
    },
    sampleFeePkr: { type: Number, default: 3500 },
    status: {
      type: String,
      enum: ['pending_assignment', 'assigned', 'in_review', 'completed', 'cancelled'],
      default: 'pending_assignment',
    },
    selectedDocuments: {
      type: [{ type: mongoose.Schema.Types.ObjectId, ref: 'Document' }],
      default: [],
    },
    includeCaseSummary: { type: Boolean, default: true },
    includeReport: { type: Boolean, default: true },
    consent: { type: Boolean, required: true },
    consentTimestamp: { type: Date, default: Date.now },
    userNotes: { type: String, default: '' },
    comments: { type: String, default: '' },
    isDemoService: { type: Boolean, default: true },
  },
  { timestamps: true }
);

module.exports = mongoose.model('LawyerReview', lawyerReviewSchema);
