const mongoose = require('mongoose');

const reportSchema = new mongoose.Schema(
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
    title: { type: String, required: true },
    storedFileName: { type: String, required: true },
    reportUrl: { type: String, required: true },
    content: { type: mongoose.Schema.Types.Mixed, default: {} },
    validationStatus: {
      type: String,
      enum: ['passed', 'passed_with_warnings', 'needs_review'],
      default: 'needs_review',
    },
    validationNotes: { type: [String], default: [] },
    generatedAt: { type: Date, default: Date.now },
  },
  { timestamps: true }
);

module.exports = mongoose.model('Report', reportSchema);
