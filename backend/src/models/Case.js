const mongoose = require('mongoose');

const partySchema = new mongoose.Schema(
  {
    name: { type: String, trim: true, default: '' },
    role: { type: String, trim: true, default: 'party' },
    contact: { type: String, trim: true, default: '' },
  },
  { _id: false }
);

const importantDateSchema = new mongoose.Schema(
  {
    label: { type: String, trim: true, required: true },
    date: { type: String, trim: true, default: '' },
    source: { type: String, trim: true, default: 'user' },
  },
  { _id: false }
);

const intakeMessageSchema = new mongoose.Schema(
  {
    role: { type: String, enum: ['user', 'assistant'], required: true },
    content: { type: String, required: true },
    timestamp: { type: Date, default: Date.now },
  },
  { _id: false }
);

const missingQuestionSchema = new mongoose.Schema(
  {
    id: { type: String, required: true },
    question: { type: String, required: true },
    type: {
      type: String,
      enum: ['document', 'question'],
      default: 'question',
    },
    reason: { type: String, default: '' },
    status: {
      type: String,
      enum: ['pending', 'answered', 'unavailable', 'skipped'],
      default: 'pending',
    },
    answer: { type: String, default: '' },
    createdAt: { type: Date, default: Date.now },
  },
  { _id: false }
);

const caseSchema = new mongoose.Schema(
  {
    userId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      required: true,
      index: true,
    },
    title: {
      type: String,
      required: true,
      trim: true,
      maxlength: 160,
    },
    category: {
      type: String,
      enum: ['rental', 'payment', 'employment', 'contract', 'other'],
      required: true,
      default: 'rental',
    },
    description: {
      type: String,
      default: '',
      maxlength: 4000,
    },
    claimSummary: {
      type: String,
      default: '',
    },
    parties: {
      type: [partySchema],
      default: [],
    },
    disputeAmount: {
      type: Number,
      default: 0,
      min: 0,
    },
    currency: {
      type: String,
      default: 'PKR',
    },
    timePeriod: {
      type: String,
      default: '',
    },
    importantDates: {
      type: [importantDateSchema],
      default: [],
    },
    desiredOutcome: {
      type: String,
      default: '',
    },
    status: {
      type: String,
      enum: [
        'draft',
        'intake_in_progress',
        'gathering_evidence',
        'analyzing',
        'needs_information',
        'ready_for_report',
        'report_generated',
        'under_review',
      ],
      default: 'gathering_evidence',
      index: true,
    },
    progress: {
      completedSteps: { type: Number, default: 1 },
      totalSteps: { type: Number, default: 5 },
      percent: { type: Number, default: 20 },
      nextActionTitle: {
        type: String,
        default: 'Complete case intake details',
      },
      nextActionDescription: {
        type: String,
        default: 'Answer a few targeted questions so Lexora can organize your case.',
      },
      nextActionRoute: {
        type: String,
        default: 'intake',
      },
    },
    intakeMessages: {
      type: [intakeMessageSchema],
      default: [],
    },
    intakeCompleted: {
      type: Boolean,
      default: false,
    },
    intakeStep: {
      type: Number,
      default: 1,
    },
    missingQuestions: {
      type: [missingQuestionSchema],
      default: [],
    },
    analysis: {
      userStatementsSummary: { type: String, default: '' },
      documentFactsSummary: { type: String, default: '' },
      interpretation: { type: String, default: '' },
      conflicts: { type: [String], default: [] },
      unresolved: { type: [String], default: [] },
      legalResearch: {
        status: {
          type: String,
          enum: ['not_run', 'grounded', 'pending_verification'],
          default: 'not_run',
        },
        summary: { type: String, default: '' },
        sources: {
          type: [
            {
              title: String,
              reference: String,
              jurisdiction: String,
              excerpt: String,
              verificationNote: String,
            },
          ],
          default: [],
        },
      },
      lawyerQuestions: { type: [String], default: [] },
      generatedAt: { type: Date, default: null },
      aiMode: {
        type: String,
        enum: ['gemini', 'unconfigured', 'rule_based_fallback'],
        default: 'unconfigured',
      },
    },
    workflowState: {
      currentStage: {
        type: String,
        default: 'intake',
      },
      status: {
        type: String,
        enum: ['idle', 'running', 'paused_needs_info', 'completed', 'failed'],
        default: 'idle',
      },
      lastRunAt: { type: Date, default: null },
    },
    isSampleData: {
      type: Boolean,
      default: false,
    },
  },
  { timestamps: true }
);

caseSchema.index({ userId: 1, updatedAt: -1 });

module.exports = mongoose.model('Case', caseSchema);
