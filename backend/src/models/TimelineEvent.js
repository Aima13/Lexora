const mongoose = require('mongoose');

const timelineEventSchema = new mongoose.Schema(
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
    eventDate: { type: String, required: true, trim: true },
    sortTimestamp: { type: Number, default: 0 },
    title: { type: String, required: true, trim: true },
    description: { type: String, default: '' },
    sourceReferences: { type: [String], default: [] },
    sourceType: {
      type: String,
      enum: ['document', 'user_statement', 'conflict', 'inferred'],
      default: 'user_statement',
    },
    verificationStatus: {
      type: String,
      enum: ['supported', 'needs_verification', 'conflicting', 'user_confirmed'],
      default: 'needs_verification',
    },
  },
  { timestamps: true }
);

timelineEventSchema.index({ caseId: 1, sortTimestamp: 1 });

module.exports = mongoose.model('TimelineEvent', timelineEventSchema);
