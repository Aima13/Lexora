const mongoose = require('mongoose');

const agentTaskSchema = new mongoose.Schema(
  {
    caseId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'Case',
      required: true,
      index: true,
    },
    runId: { type: String, required: true, index: true },
    agentType: {
      type: String,
      enum: [
        'intake_agent',
        'document_intelligence_agent',
        'case_reconstruction_agent',
        'evidence_mapping_agent',
        'gap_analysis_agent',
        'legal_research_agent',
        'case_report_agent',
        'validation_agent',
      ],
      required: true,
    },
    input: { type: mongoose.Schema.Types.Mixed, default: {} },
    output: { type: mongoose.Schema.Types.Mixed, default: {} },
    toolsInvoked: { type: [String], default: [] },
    status: {
      type: String,
      enum: ['pending', 'running', 'completed', 'paused', 'failed', 'skipped'],
      default: 'pending',
    },
    attempts: { type: Number, default: 0 },
    maxAttempts: { type: Number, default: 2 },
    errorMessage: { type: String, default: '' },
    aiMode: { type: String, default: 'none' },
    completedAt: { type: Date, default: null },
  },
  { timestamps: true }
);

module.exports = mongoose.model('AgentTask', agentTaskSchema);
