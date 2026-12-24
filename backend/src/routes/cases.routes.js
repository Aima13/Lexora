const express = require('express');
const { z } = require('zod');
const Case = require('../models/Case');
const Document = require('../models/Document');
const Fact = require('../models/Fact');
const Evidence = require('../models/Evidence');
const TimelineEvent = require('../models/TimelineEvent');
const AgentTask = require('../models/AgentTask');
const Report = require('../models/Report');
const LawyerReview = require('../models/LawyerReview');
const Notification = require('../models/Notification');
const { requireAuth } = require('../middleware/auth');
const { recomputeCaseProgress } = require('../services/caseHelpers');

const router = express.Router();

const createCaseSchema = z.object({
  title: z.string().trim().min(3, 'Enter a short case title.').max(160),
  category: z.enum(['rental', 'payment', 'employment', 'contract', 'other']),
  description: z.string().trim().min(5, 'Briefly describe what happened.').max(4000),
  otherPartyName: z.string().trim().max(120).optional(),
  otherPartyRole: z.string().trim().max(60).optional(),
  disputeAmount: z.number().min(0).optional(),
  currency: z.string().trim().max(8).optional(),
  timePeriod: z.string().trim().max(160).optional(),
  desiredOutcome: z.string().trim().max(600).optional(),
  isDraft: z.boolean().optional(),
});

// Helper: ensure authenticated user owns the case (or assigned lawyer)
async function getAuthorizedCase(req, res) {
  const caseDoc = await Case.findById(req.params.id);
  if (!caseDoc) {
    res.status(404).json({ error: 'Not found', message: 'Case not found.' });
    return null;
  }
  const isOwner = caseDoc.userId.toString() === req.user._id.toString();
  if (!isOwner && req.user.role !== 'admin') {
    if (req.user.role === 'lawyer') {
      const assigned = await LawyerReview.findOne({
        caseId: caseDoc._id,
        lawyerId: req.user._id,
      });
      if (assigned) return caseDoc;
    }
    res.status(403).json({
      error: 'Access denied',
      message: 'You do not have permission to access this case.',
    });
    return null;
  }
  return caseDoc;
}

router.use(requireAuth);

router.post('/', async (req, res, next) => {
  try {
    const body = {
      ...req.body,
      disputeAmount:
        req.body?.disputeAmount !== undefined && req.body?.disputeAmount !== ''
          ? Number(req.body.disputeAmount)
          : 0,
    };
    const parsed = createCaseSchema.safeParse(body);
    if (!parsed.success) {
      return res.status(400).json({
        error: 'Validation failed',
        message: parsed.error.issues[0]?.message || 'Invalid case details.',
      });
    }

    const d = parsed.data;
    const parties = [{ name: req.user.fullName, role: 'Claimant', contact: req.user.email }];
    if (d.otherPartyName) {
      parties.push({
        name: d.otherPartyName,
        role: d.otherPartyRole || (d.category === 'rental' ? 'Landlord' : 'Other party'),
        contact: '',
      });
    }

    const caseDoc = await Case.create({
      userId: req.user._id,
      title: d.title,
      category: d.category,
      description: d.description,
      claimSummary: d.description.slice(0, 400),
      parties,
      disputeAmount: Number.isFinite(d.disputeAmount) ? d.disputeAmount : 0,
      currency: d.currency || 'PKR',
      timePeriod: d.timePeriod || '',
      importantDates: d.timePeriod
        ? [{ label: 'Time period mentioned', date: d.timePeriod, source: 'user_statement' }]
        : [],
      desiredOutcome: d.desiredOutcome || '',
      status: d.isDraft ? 'draft' : 'gathering_evidence',
    });

    await Fact.create({
      caseId: caseDoc._id,
      userId: req.user._id,
      description: d.description.slice(0, 400),
      factType: 'user_statement',
      sourceReferences: ['Case creation form'],
      verificationStatus: 'needs_verification',
    });

    await Notification.create({
      userId: req.user._id,
      caseId: caseDoc._id,
      title: 'Case created',
      body: caseDoc.title,
      category: 'case',
    });

    const updated = await recomputeCaseProgress(caseDoc._id);
    res.status(201).json({ case: updated });
  } catch (err) {
    next(err);
  }
});

router.get('/', async (req, res, next) => {
  try {
    const cases = await Case.find({ userId: req.user._id })
      .sort({ updatedAt: -1 })
      .lean();

    // Attach document counts per case
    const caseIds = cases.map((c) => c._id);
    const docCounts = await Document.aggregate([
      { $match: { caseId: { $in: caseIds } } },
      { $group: { _id: '$caseId', count: { $sum: 1 } } },
    ]);
    const countMap = new Map(docCounts.map((x) => [x._id.toString(), x.count]));

    const enriched = cases.map((c) => ({
      ...c,
      documentCount: countMap.get(c._id.toString()) || 0,
    }));

    res.json({ cases: enriched });
  } catch (err) {
    next(err);
  }
});

router.get('/:id', async (req, res, next) => {
  try {
    const caseDoc = await getAuthorizedCase(req, res);
    if (!caseDoc) return;

    const [documents, facts, evidence, timeline, agentTasks, reports, reviews] =
      await Promise.all([
        Document.find({ caseId: caseDoc._id }).sort({ createdAt: -1 }).lean(),
        Fact.find({ caseId: caseDoc._id }).sort({ createdAt: 1 }).lean(),
        Evidence.find({ caseId: caseDoc._id }).sort({ createdAt: 1 }).lean(),
        TimelineEvent.find({ caseId: caseDoc._id }).sort({ sortTimestamp: 1, createdAt: 1 }).lean(),
        AgentTask.find({ caseId: caseDoc._id }).sort({ createdAt: -1 }).limit(30).lean(),
        Report.find({ caseId: caseDoc._id }).sort({ generatedAt: -1 }).lean(),
        LawyerReview.find({ caseId: caseDoc._id }).sort({ createdAt: -1 }).lean(),
      ]);

    res.json({
      case: caseDoc,
      documents,
      facts,
      evidence,
      timeline,
      agentTasks,
      reports,
      reviews,
    });
  } catch (err) {
    next(err);
  }
});

router.put('/:id', async (req, res, next) => {
  try {
    const caseDoc = await getAuthorizedCase(req, res);
    if (!caseDoc) return;
    if (caseDoc.userId.toString() !== req.user._id.toString()) {
      return res.status(403).json({ error: 'Access denied', message: 'Only the case owner can edit this case.' });
    }

    const allowed = [
      'title',
      'category',
      'description',
      'claimSummary',
      'parties',
      'disputeAmount',
      'timePeriod',
      'importantDates',
      'desiredOutcome',
      'status',
    ];
    for (const key of allowed) {
      if (req.body[key] !== undefined) {
        caseDoc[key] = req.body[key];
      }
    }
    await caseDoc.save();
    const updated = await recomputeCaseProgress(caseDoc._id);
    res.json({ case: updated });
  } catch (err) {
    next(err);
  }
});

router.delete('/:id', async (req, res, next) => {
  try {
    const caseDoc = await getAuthorizedCase(req, res);
    if (!caseDoc) return;
    if (caseDoc.userId.toString() !== req.user._id.toString()) {
      return res.status(403).json({ error: 'Access denied', message: 'Only the case owner can delete this case.' });
    }

    const caseId = caseDoc._id;
    await Promise.all([
      Document.deleteMany({ caseId }),
      Fact.deleteMany({ caseId }),
      Evidence.deleteMany({ caseId }),
      TimelineEvent.deleteMany({ caseId }),
      AgentTask.deleteMany({ caseId }),
      Report.deleteMany({ caseId }),
      LawyerReview.deleteMany({ caseId }),
      Notification.deleteMany({ caseId }),
      Case.findByIdAndDelete(caseId),
    ]);

    res.json({ ok: true, message: 'Case deleted.' });
  } catch (err) {
    next(err);
  }
});

// Update / correct a timeline event
router.put('/:id/timeline/:eventId', async (req, res, next) => {
  try {
    const caseDoc = await getAuthorizedCase(req, res);
    if (!caseDoc) return;

    const event = await TimelineEvent.findOne({ _id: req.params.eventId, caseId: caseDoc._id });
    if (!event) return res.status(404).json({ error: 'Not found', message: 'Timeline event not found.' });

    if (req.body.eventDate !== undefined) event.eventDate = String(req.body.eventDate).trim();
    if (req.body.title !== undefined) event.title = String(req.body.title).trim();
    if (req.body.description !== undefined) event.description = String(req.body.description).trim();
    if (req.body.verificationStatus !== undefined) event.verificationStatus = req.body.verificationStatus;
    await event.save();

    res.json({ event });
  } catch (err) {
    next(err);
  }
});

// Update / verify an evidence or fact item
router.put('/:id/facts/:factId', async (req, res, next) => {
  try {
    const caseDoc = await getAuthorizedCase(req, res);
    if (!caseDoc) return;

    const fact = await Fact.findOne({ _id: req.params.factId, caseId: caseDoc._id });
    if (!fact) return res.status(404).json({ error: 'Not found', message: 'Fact not found.' });

    if (req.body.description !== undefined) fact.description = String(req.body.description).trim();
    if (req.body.verificationStatus !== undefined) fact.verificationStatus = req.body.verificationStatus;
    await fact.save();

    res.json({ fact });
  } catch (err) {
    next(err);
  }
});

// Answer / skip / mark unavailable a missing information item
router.post('/:id/missing/:questionId', async (req, res, next) => {
  try {
    const caseDoc = await getAuthorizedCase(req, res);
    if (!caseDoc) return;

    const q = (caseDoc.missingQuestions || []).find((m) => m.id === req.params.questionId);
    if (!q) return res.status(404).json({ error: 'Not found', message: 'Question not found.' });

    const { status, answer } = req.body;
    if (['answered', 'unavailable', 'skipped', 'pending'].includes(status)) {
      q.status = status;
    }
    if (typeof answer === 'string') {
      q.answer = answer.trim();
      if (q.answer && status === 'answered') {
        await Fact.create({
          caseId: caseDoc._id,
          userId: req.user._id,
          description: `${q.question} — Answer: ${q.answer}`,
          factType: 'user_statement',
          sourceReferences: ['Follow-up question answer'],
          verificationStatus: 'user_confirmed',
        });
      }
    }
    await caseDoc.save();
    const updated = await recomputeCaseProgress(caseDoc._id);
    res.json({ case: updated });
  } catch (err) {
    next(err);
  }
});

module.exports = router;
module.exports.getAuthorizedCase = getAuthorizedCase;
