const express = require('express');
const { requireAuth } = require('../middleware/auth');
const { runAssistantTurn } = require('../services/assistantAgentService');

const router = express.Router();
router.use(requireAuth);

router.post('/chat', async (req, res, next) => {
  try {
    const message = String(req.body?.message || '').trim();
    if (!message) {
      return res.status(400).json({
        error: 'Empty message',
        message: 'Please enter a message for the Lexora Assistant.',
      });
    }

    const result = await runAssistantTurn({
      user: req.user,
      message,
      history: req.body?.history || [],
    });

    res.json(result);
  } catch (err) {
    next(err);
  }
});

module.exports = router;
