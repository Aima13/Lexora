const express = require('express');
const { requireAuth } = require('../middleware/auth');
const { getAuthorizedCase } = require('./cases.routes');
const { runIntakeTurn } = require('../services/agentOrchestrator');
const { recomputeCaseProgress } = require('../services/caseHelpers');

const router = express.Router();
router.use(requireAuth);

router.get('/:id/intake', async (req, res, next) => {
  try {
    const caseDoc = await getAuthorizedCase(req, res);
    if (!caseDoc) return;

    // Seed initial welcome question if intake hasn't started yet
    if (!caseDoc.intakeMessages || caseDoc.intakeMessages.length === 0) {
      const opening = `Let’s start with the basics for "${caseDoc.title}". When did the issue begin, and did the other party give you any written explanation?`;
      caseDoc.intakeMessages.push({
        role: 'assistant',
        content: opening,
        timestamp: new Date(),
      });
      await caseDoc.save();
    }

    res.json({
      messages: caseDoc.intakeMessages,
      intakeCompleted: caseDoc.intakeCompleted,
      intakeStep: caseDoc.intakeStep,
    });
  } catch (err) {
    next(err);
  }
});

router.post('/:id/intake/message', async (req, res, next) => {
  try {
    const caseDoc = await getAuthorizedCase(req, res);
    if (!caseDoc) return;

    const message = String(req.body?.message || '').trim();
    if (!message) {
      return res.status(400).json({ error: 'Empty message', message: 'Please enter your response.' });
    }

    const result = await runIntakeTurn({ caseDoc, userMessage: message });
    res.json(result);
  } catch (err) {
    next(err);
  }
});

router.post('/:id/intake/complete', async (req, res, next) => {
  try {
    const caseDoc = await getAuthorizedCase(req, res);
    if (!caseDoc) return;

    caseDoc.intakeCompleted = true;
    caseDoc.status = 'gathering_evidence';
    await caseDoc.save();
    const updated = await recomputeCaseProgress(caseDoc._id);
    res.json({ case: updated, message: 'Intake saved.' });
  } catch (err) {
    next(err);
  }
});

module.exports = router;
