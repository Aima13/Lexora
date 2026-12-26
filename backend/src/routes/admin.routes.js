const express = require('express');
const crypto = require('crypto');
const User = require('../models/User');
const Case = require('../models/Case');
const Document = require('../models/Document');
const Report = require('../models/Report');
const LawyerReview = require('../models/LawyerReview');
const Payment = require('../models/Payment');
const env = require('../config/env');
const { requireAuth, requireRole, signToken } = require('../middleware/auth');

const router = express.Router();
router.use(requireAuth);

function safeCompare(a, b) {
  const ba = Buffer.from(String(a || ''));
  const bb = Buffer.from(String(b || ''));
  if (ba.length !== bb.length || ba.length === 0) return false;
  return crypto.timingSafeEqual(ba, bb);
}

/**
 * Elevate an authenticated account to admin role ONLY when a valid ADMIN_ACCESS_CODE
 * configured on the server matches (constant-time check). Never grants access blindly.
 */
router.post('/unlock', async (req, res, next) => {
  try {
    if (req.user.role === 'admin') {
      return res.json({
        ok: true,
        alreadyAdmin: true,
        user: req.user.toSafeJSON(),
        token: signToken(req.user),
      });
    }

    if (!env.adminAccessCode) {
      return res.status(503).json({
        error: 'Admin code not configured',
        message:
          'Set ADMIN_ACCESS_CODE on the backend (Railway Variables or backend/.env) to enable admin mode unlock.',
      });
    }

    const supplied = String(req.body?.passcode || '').trim();
    if (!safeCompare(supplied, env.adminAccessCode)) {
      return res.status(403).json({
        error: 'Invalid admin code',
        message: 'The admin passcode you entered is incorrect.',
      });
    }

    req.user.role = 'admin';
    await req.user.save();

    res.json({
      ok: true,
      user: req.user.toSafeJSON(),
      token: signToken(req.user),
      message: 'Admin mode activated.',
    });
  } catch (err) {
    next(err);
  }
});

// Everything below requires real server-verified admin role
router.use(requireRole('admin'));

router.get('/overview', async (_req, res, next) => {
  try {
    const [
      usersCount,
      casesCount,
      docsCount,
      reportsCount,
      pendingReviewsCount,
      payments,
      recentUsers,
      recentCases,
      reviews,
    ] = await Promise.all([
      User.countDocuments({}),
      Case.countDocuments({}),
      Document.countDocuments({}),
      Report.countDocuments({}),
      LawyerReview.countDocuments({ status: 'pending_assignment' }),
      Payment.find({}).sort({ createdAt: -1 }).limit(20).populate('userId', 'fullName email').lean(),
      User.find({}).sort({ createdAt: -1 }).limit(30).lean(),
      Case.find({}).sort({ updatedAt: -1 }).limit(25).populate('userId', 'fullName email').lean(),
      LawyerReview.find({})
        .sort({ createdAt: -1 })
        .limit(25)
        .populate('userId', 'fullName email')
        .populate('caseId', 'title category disputeAmount currency')
        .lean(),
    ]);

    const sandboxRevenuePkr = payments.reduce((sum, p) => sum + (p.amount || 0), 0);

    res.json({
      stats: {
        users: usersCount,
        cases: casesCount,
        documents: docsCount,
        reports: reportsCount,
        pendingReviews: pendingReviewsCount,
        sandboxRevenuePkr,
      },
      users: recentUsers.map((u) => ({
        id: u._id.toString(),
        fullName: u.fullName,
        email: u.email,
        role: u.role,
        city: u.city || '',
        accountType: u.accountType || 'individual',
        language: u.language || 'English',
        plan: u.subscription?.plan || 'free',
        createdAt: u.createdAt,
      })),
      cases: recentCases.map((c) => ({
        id: c._id.toString(),
        title: c.title,
        category: c.category,
        status: c.status,
        disputeAmount: c.disputeAmount || 0,
        currency: c.currency || 'PKR',
        ownerName: c.userId?.fullName || 'Unknown',
        ownerEmail: c.userId?.email || '',
        updatedAt: c.updatedAt,
      })),
      reviews: reviews.map((r) => ({
        id: r._id.toString(),
        caseTitle: r.caseId?.title || 'Case',
        category: r.caseId?.category || '',
        userName: r.userId?.fullName || 'User',
        userEmail: r.userId?.email || '',
        status: r.status,
        sampleFeePkr: r.sampleFeePkr || 3500,
        comments: r.comments || '',
        createdAt: r.createdAt,
      })),
      payments: payments.map((p) => ({
        id: p._id.toString(),
        userName: p.userId?.fullName || 'User',
        planLabel: p.planLabel,
        amount: p.amount,
        currency: p.currency,
        status: p.status,
        providerReference: p.providerReference,
        createdAt: p.createdAt,
      })),
    });
  } catch (err) {
    next(err);
  }
});

router.put('/reviews/:reviewId', async (req, res, next) => {
  try {
    const allowed = ['pending_assignment', 'assigned', 'in_review', 'completed', 'cancelled'];
    const status = String(req.body?.status || '').trim();
    const comments = typeof req.body?.comments === 'string' ? req.body.comments.trim().slice(0, 1000) : undefined;

    const review = await LawyerReview.findById(req.params.reviewId);
    if (!review) {
      return res.status(404).json({ error: 'Not found', message: 'Review request not found.' });
    }
    if (status && allowed.includes(status)) review.status = status;
    if (comments !== undefined) review.comments = comments;
    await review.save();

    res.json({ ok: true, review });
  } catch (err) {
    next(err);
  }
});

module.exports = router;
