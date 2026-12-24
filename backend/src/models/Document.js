const mongoose = require('mongoose');

const documentSchema = new mongoose.Schema(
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
    originalFileName: { type: String, required: true, trim: true },
    storedFileName: { type: String, required: true },
    fileUrl: { type: String, required: true },
    mimeType: { type: String, default: 'application/octet-stream' },
    fileType: {
      type: String,
      enum: ['pdf', 'image', 'text', 'other'],
      default: 'other',
    },
    fileSizeBytes: { type: Number, default: 0 },
    documentCategory: {
      type: String,
      enum: [
        'rental_agreement',
        'contract',
        'payment_receipt',
        'whatsapp_screenshot',
        'email',
        'property_photo',
        'notice',
        'identity_document',
        'employment_record',
        'other',
        'unclassified',
      ],
      default: 'unclassified',
    },
    extractedText: { type: String, default: '' },
    ocrMethod: {
      type: String,
      enum: ['none', 'pdf_text', 'tesseract_ocr', 'gemini_vision', 'plain_text'],
      default: 'none',
    },
    extractedFacts: {
      summary: { type: String, default: '' },
      dates: { type: [String], default: [] },
      names: { type: [String], default: [] },
      amounts: { type: [String], default: [] },
      keyTerms: { type: [String], default: [] },
      relevantStatements: { type: [String], default: [] },
      inconsistencies: { type: [String], default: [] },
      sourceReferences: { type: [String], default: [] },
    },
    processingStatus: {
      type: String,
      enum: [
        'uploaded',
        'processing',
        'analysis_complete',
        'needs_review',
        'failed',
      ],
      default: 'uploaded',
      index: true,
    },
    processingError: { type: String, default: '' },
    userConfirmed: { type: Boolean, default: false },
    aiMode: {
      type: String,
      enum: ['none', 'gemini', 'ocr_only', 'unconfigured'],
      default: 'none',
    },
    analyzedAt: { type: Date, default: null },
  },
  { timestamps: true }
);

module.exports = mongoose.model('Document', documentSchema);
