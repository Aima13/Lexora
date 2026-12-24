const mongoose = require('mongoose');

const factSchema = new mongoose.Schema(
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
    description: { type: String, required: true, trim: true },
    factType: {
      type: String,
      enum: [
        'user_statement',
        'document_fact',
        'ai_interpretation',
        'verified_legal_info',
      ],
      default: 'user_statement',
    },
    sourceReferences: { type: [String], default: [] },
    documentId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'Document',
      default: null,
    },
    verificationStatus: {
      type: String,
      enum: ['supported', 'needs_verification', 'conflicting', 'user_confirmed'],
      default: 'needs_verification',
    },
  },
  { timestamps: true }
);

module.exports = mongoose.model('Fact', factSchema);
