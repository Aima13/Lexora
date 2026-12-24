const mongoose = require('mongoose');

const legalSourceSchema = new mongoose.Schema(
  {
    sourceKey: { type: String, required: true, unique: true },
    title: { type: String, required: true },
    category: {
      type: String,
      enum: ['rental', 'payment', 'employment', 'contract', 'general'],
      required: true,
      index: true,
    },
    jurisdiction: { type: String, default: 'Pakistan' },
    reference: { type: String, required: true },
    excerpt: { type: String, required: true },
    keywords: { type: [String], default: [] },
    verificationStatus: {
      type: String,
      enum: ['verified_reference', 'general_guidance_verify_statute'],
      default: 'general_guidance_verify_statute',
    },
    verificationNote: { type: String, required: true },
  },
  { timestamps: true }
);

module.exports = mongoose.model('LegalSource', legalSourceSchema);
