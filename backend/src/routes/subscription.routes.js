const express = require('express');
const fs = require('fs');
const path = require('path');
const crypto = require('crypto');
const Payment = require('../models/Payment');
const Notification = require('../models/Notification');
const env = require('../config/env');
const { requireAuth } = require('../middleware/auth');
const { uploadPaymentScreenshot, paymentsDir } = require('../middleware/upload');

const router = express.Router();
router.use(requireAuth);

const PLANS = [
  {
    id: 'free',
    serviceType: null,
    name: 'Free plan (10 days)',
    description: 'Free plan for 10 days · 1 active case · 5 documents · basic intake & timeline',
    pricePkr: 0,
    period: ' / 10 days',
  },
  {
    id: 'premium_plan',
    serviceType: 'premium_plan',
    name: 'Premium preparation',
    description: 'Full AI document analysis, evidence mapping & PDF reports',
    pricePkr: 1499,
    period: '/mo',
  },
  {
    id: 'extra_documents',
    serviceType: 'extra_documents',
    name: 'Extra document analysis',
    description: '10 additional document analyses',
    pricePkr: 499,
    period: 'one-time',
  },
  {
    id: 'lawyer_review',
    serviceType: 'lawyer_review',
    name: 'Lawyer review',
    description: 'Written case file review (demo service pending onboarding)',
    pricePkr: 3500,
    period: 'per case',
  },
];

// Prototype Pakistani mobile wallet accounts for manual payment proof verification.
const PAYMENT_ACCOUNTS = {
  easypaisa: {
    id: 'easypaisa',
    name: 'EasyPaisa',
    accountTitle: 'Lexora LegalTech (Demo)',
    accountNumber: '0345-0001234',
    note: 'Prototype Pakistani number for demonstration — do not send real funds.',
  },
  jazzcash: {
    id: 'jazzcash',
    name: 'JazzCash',
    accountTitle: 'Lexora LegalTech (Demo)',
    accountNumber: '0300-0005678',
    note: 'Prototype Pakistani number for demonstration — do not send real funds.',
  },
};

router.get('/subscription', async (req, res) => {
  res.json({
    subscription: req.user.subscription,
    plans: PLANS,
    paymentAccounts: PAYMENT_ACCOUNTS,
    paymentMode: env.isLivePaymentConfigured ? 'live' : 'manual_proof_demo',
    notice:
      'Pay via EasyPaisa or JazzCash (demo accounts) and upload your transaction ID + payment screenshot for admin verification.',
  });
});

// Submit manual EasyPaisa / JazzCash proof (TRX ID + screenshot) for verification
router.post(
  '/subscription/submit-proof',
  uploadPaymentScreenshot.single('screenshot'),
  async (req, res, next) => {
    try {
      const { serviceType, paymentMethod, transactionId, senderNumber, caseId } = req.body;
      const plan = PLANS.find((p) => p.serviceType === serviceType);
      if (!plan) {
        if (req.file && fs.existsSync(req.file.path)) fs.unlinkSync(req.file.path);
        return res.status(400).json({
          error: 'Invalid plan',
          message: 'Select a valid subscription plan or service.',
        });
      }

      const method = ['easypaisa', 'jazzcash'].includes(paymentMethod)
        ? paymentMethod
        : 'easypaisa';
      const trx = String(transactionId || '').trim();
      if (trx.length < 4) {
        if (req.file && fs.existsSync(req.file.path)) fs.unlinkSync(req.file.path);
        return res.status(400).json({
          error: 'Transaction ID required',
          message: 'Please enter the EasyPaisa / JazzCash transaction (transcript) ID.',
        });
      }

      if (!req.file) {
        return res.status(400).json({
          error: 'Screenshot required',
          message: 'Please attach a screenshot of your payment confirmation.',
        });
      }

      const count = await Payment.countDocuments({});
      const providerReference = `LEX-${method === 'jazzcash' ? 'JC' : 'EP'}-${String(count + 1).padStart(4, '0')}-${crypto
        .randomBytes(2)
        .toString('hex')
        .toUpperCase()}`;

      const payment = await Payment.create({
        userId: req.user._id,
        caseId: caseId || null,
        serviceType: plan.serviceType,
        planLabel: plan.name,
        amount: plan.pricePkr,
        currency: 'PKR',
        paymentMethod: method,
        transactionId: trx,
        senderNumber: String(senderNumber || '').trim(),
        screenshotFileName: req.file.filename,
        screenshotUrl: '/api/payments/pending/screenshot',
        status: 'pending_verification',
        isSandbox: true,
        providerReference,
      });

      payment.screenshotUrl = `/api/payments/${payment._id}/screenshot`;
      await payment.save();

      await Notification.create({
        userId: req.user._id,
        caseId: caseId || null,
        title: 'Payment proof submitted',
        body: `${plan.name} via ${method === 'jazzcash' ? 'JazzCash' : 'EasyPaisa'} (TRX: ${trx}) — pending verification`,
        category: 'billing',
      });

      res.status(201).json({
        payment,
        message:
          'Payment proof submitted for verification. An admin will approve your plan shortly.',
      });
    } catch (err) {
      if (req.file && fs.existsSync(req.file.path)) fs.unlinkSync(req.file.path);
      next(err);
    }
  }
);

router.get('/payments/:paymentId/screenshot', async (req, res, next) => {
  try {
    const payment = await Payment.findById(req.params.paymentId);
    if (!payment || !payment.screenshotFileName) {
      return res.status(404).json({ error: 'Not found', message: 'Screenshot not found.' });
    }
    const isOwner = payment.userId.toString() === req.user._id.toString();
    if (!isOwner && req.user.role !== 'admin') {
      return res.status(403).json({ error: 'Access denied' });
    }
    const fullPath = path.join(paymentsDir, payment.screenshotFileName);
    if (!fs.existsSync(fullPath)) {
      return res.status(404).json({ error: 'File missing', message: 'Screenshot file is no longer available.' });
    }
    res.sendFile(fullPath);
  } catch (err) {
    next(err);
  }
});

// Legacy sandbox endpoint kept for backward compatibility
router.post('/subscription/checkout', async (req, res, next) => {
  try {
    const { serviceType, caseId } = req.body;
    const plan = PLANS.find((p) => p.serviceType === serviceType);
    if (!plan) {
      return res.status(400).json({ error: 'Invalid plan', message: 'Select a valid plan.' });
    }

    const count = await Payment.countDocuments({});
    const providerReference = `TEST-${String(count + 1).padStart(4, '0')}-${crypto
      .randomBytes(2)
      .toString('hex')
      .toUpperCase()}`;

    const payment = await Payment.create({
      userId: req.user._id,
      caseId: caseId || null,
      serviceType: plan.serviceType,
      planLabel: plan.name,
      amount: plan.pricePkr,
      currency: 'PKR',
      paymentMethod: 'sandbox',
      status: 'sandbox_succeeded',
      isSandbox: true,
      providerReference,
    });

    res.status(201).json({
      payment,
      subscription: req.user.subscription,
      isSandbox: true,
      message: 'Sandbox checkout recorded.',
    });
  } catch (err) {
    next(err);
  }
});

router.get('/payments', async (req, res, next) => {
  try {
    const payments = await Payment.find({ userId: req.user._id })
      .sort({ createdAt: -1 })
      .lean();
    res.json({ payments });
  } catch (err) {
    next(err);
  }
});

module.exports = router;
