const express = require('express');
const crypto = require('crypto');
const Payment = require('../models/Payment');
const Notification = require('../models/Notification');
const env = require('../config/env');
const { requireAuth } = require('../middleware/auth');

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

router.get('/subscription', async (req, res) => {
  res.json({
    subscription: req.user.subscription,
    plans: PLANS,
    paymentMode: env.isLivePaymentConfigured ? 'live' : 'sandbox',
    notice: env.isLivePaymentConfigured
      ? null
      : 'Sandbox checkout mode — no real money is charged. Live payment gateway credentials are not configured.',
  });
});

router.post('/subscription/checkout', async (req, res, next) => {
  try {
    const { serviceType, caseId } = req.body;
    const plan = PLANS.find((p) => p.serviceType === serviceType);
    if (!plan) {
      return res.status(400).json({
        error: 'Invalid plan',
        message: 'Select a valid service or subscription plan.',
      });
    }

    if (env.isLivePaymentConfigured) {
      return res.status(501).json({
        error: 'Live gateway integration pending',
        message: 'Configure Stripe webhook verification before accepting live charges.',
      });
    }

    // Clearly labeled sandbox transaction (never claims real money was processed)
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
      status: 'sandbox_succeeded',
      isSandbox: true,
      providerReference,
    });

    if (plan.serviceType === 'premium_plan') {
      req.user.subscription.plan = 'premium';
      req.user.subscription.status = 'active';
      req.user.subscription.startedAt = new Date();
      req.user.subscription.expiresAt = new Date(Date.now() + 30 * 24 * 60 * 60 * 1000);
      req.user.subscription.isSandbox = true;
      await req.user.save();
    } else if (plan.serviceType === 'extra_documents') {
      req.user.subscription.extraDocumentCredits =
        (req.user.subscription.extraDocumentCredits || 0) + 10;
      await req.user.save();
    }

    await Notification.create({
      userId: req.user._id,
      caseId: caseId || null,
      title: 'Sandbox receipt issued',
      body: `${plan.name} · Rs. ${plan.pricePkr.toLocaleString()} (${providerReference})`,
      category: 'billing',
    });

    res.status(201).json({
      payment,
      subscription: req.user.subscription,
      isSandbox: true,
      message: 'Sandbox checkout recorded. No real payment was charged.',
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
