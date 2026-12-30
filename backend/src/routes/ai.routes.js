const express = require('express');
const AgentTask = require('../models/AgentTask');
const TimelineEvent = require('../models/TimelineEvent');
const Evidence = require('../models/Evidence');
const Document = require('../models/Document');
const { requireAuth } = require('../middleware/auth');
const { getAuthorizedCase } = require('./cases.routes');
const { runCaseAnalysisPipeline } = require('../services/agentOrchestrator');
const { retrieveRelevantLegalSources } = require('../services/legalRetrievalService');

const router = express.Router();
router.use(requireAuth);

async function handleFullAnalysis(req, res, next) {
  try {
    const caseDoc = await getAuthorizedCase(req, res);
    if (!caseDoc) return;

    const result = await runCaseAnalysisPipeline(caseDoc._id);
    const [timeline, evidence, agentTasks] = await Promise.all([
      TimelineEvent.find({ caseId: caseDoc._id }).sort({ sortTimestamp: 1, createdAt: 1 }).lean(),
      Evidence.find({ caseId: caseDoc._id }).sort({ createdAt: 1 }).lean(),
      AgentTask.find({ caseId: caseDoc._id, runId: result.runId }).sort({ createdAt: 1 }).lean(),
    ]);

    res.json({
      runId: result.runId,
      aiMode: result.aiMode,
      aiWarning:
        result.aiMode === 'unconfigured'
          ? 'Live Gemini AI is not configured on this backend. Timeline, evidence mapping, and gap analysis were built deterministically from your saved case data and documents. Add GEMINI_API_KEY in Railway Variables / backend/.env for full generative analysis.'
          : result.aiMode === 'rule_based_fallback'
            ? 'Gemini AI was temporarily unavailable during this run (for example, a transient timeout or rate limit). Results were built safely from your saved case data — tap Retry in a moment for full AI analysis.'
            : null,
      case: result.caseDoc,
      timeline,
      evidence,
      agentTasks,
    });
  } catch (err) {
    next(err);
  }
}

router.post('/:id/analyze', handleFullAnalysis);
router.post('/:id/reconstruct', handleFullAnalysis);
router.post('/:id/evidence-map', handleFullAnalysis);
router.post('/:id/gap-analysis', handleFullAnalysis);

router.post('/:id/legal-research', async (req, res, next) => {
  try {
    const caseDoc = await getAuthorizedCase(req, res);
    if (!caseDoc) return;

    const docs = await Document.find({ caseId: caseDoc._id }).lean();
    const legalResearch = await retrieveRelevantLegalSources({
      category: caseDoc.category,
      queryText: `${caseDoc.title} ${caseDoc.description} ${docs.map((d) => d.documentCategory).join(' ')}`,
      maxResults: 4,
    });

    caseDoc.analysis = {
      ...(caseDoc.analysis || {}),
      legalResearch,
    };
    await caseDoc.save();

    res.json({ legalResearch, case: caseDoc });
  } catch (err) {
    next(err);
  }
});

router.get('/:id/agent-tasks', async (req, res, next) => {
  try {
    const caseDoc = await getAuthorizedCase(req, res);
    if (!caseDoc) return;

    const tasks = await AgentTask.find({ caseId: caseDoc._id })
      .sort({ createdAt: -1 })
      .limit(50)
      .lean();
    res.json({ agentTasks: tasks });
  } catch (err) {
    next(err);
  }
});

module.exports = router;
