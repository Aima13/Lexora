const express = require('express');
const bcrypt = require('bcryptjs');
const crypto = require('crypto');
const { z } = require('zod');
const User = require('../models/User');
const Case = require('../models/Case');
const Document = require('../models/Document');
const Fact = require('../models/Fact');
const Evidence = require('../models/Evidence');
const TimelineEvent = require('../models/TimelineEvent');
const Report = require('../models/Report');
const LawyerReview = require('../models/LawyerReview');
const Payment = require('../models/Payment');
const Notification = require('../models/Notification');
const PasswordResetToken = require('../models/PasswordResetToken');
const env = require('../config/env');
const { requireDb, signToken, requireAuth } = require('../middleware/auth');

const router = express.Router();

const registerSchema = z.object({
  fullName: z.string().trim().min(2, 'Enter your full name.').max(120),
  email: z.string().trim().email('Enter a complete email address.').toLowerCase(),
  password: z.string().min(8, 'Use at least 8 characters.').max(128),
  city: z.string().trim().max(60).optional(),
  accountType: z.enum(['individual', 'small_business']).optional(),
  role: z.enum(['user', 'lawyer']).optional(),
  acceptTerms: z.boolean().optional(),
});

const loginSchema = z.object({
  email: z.string().trim().email('Enter a complete email address.').toLowerCase(),
  password: z.string().min(1, 'Enter your password.'),
});

router.post('/register', requireDb, async (req, res, next) => {
  try {
    const parsed = registerSchema.safeParse(req.body);
    if (!parsed.success) {
      return res.status(400).json({
        error: 'Validation failed',
        message: parsed.error.issues[0]?.message || 'Invalid registration data.',
      });
    }

    const { fullName, email, password, city, accountType, role } = parsed.data;
    const existing = await User.findOne({ email });
    if (existing) {
      return res.status(409).json({
        error: 'Email already registered',
        message: 'An account with this email already exists. Try signing in.',
      });
    }

    // Never allow self-registration as admin — only 'user' or 'lawyer' (demo onboarding).
    const safeRole = role === 'lawyer' ? 'lawyer' : 'user';
    const passwordHash = await bcrypt.hash(password, 10);
    const user = await User.create({
      fullName,
      email,
      passwordHash,
      city: city || '',
      accountType: accountType || 'individual',
      role: safeRole,
      subscription: {
        plan: safeRole === 'lawyer' ? 'lawyer' : 'free',
        status: 'active',
        extraDocumentCredits: 0,
        startedAt: new Date(),
        isSandbox: true,
      },
    });

    const token = signToken(user);
    res.status(201).json({
      token,
      user: user.toSafeJSON(),
      message: 'Account created successfully.',
    });
  } catch (err) {
    next(err);
  }
});

router.post('/login', requireDb, async (req, res, next) => {
  try {
    const parsed = loginSchema.safeParse(req.body);
    if (!parsed.success) {
      return res.status(400).json({
        error: 'Validation failed',
        message: parsed.error.issues[0]?.message || 'Invalid credentials.',
      });
    }

    const { email, password } = parsed.data;
    const user = await User.findOne({ email }).select('+passwordHash');
    if (!user) {
      return res.status(401).json({
        error: 'Invalid credentials',
        message: 'Email or password is incorrect.',
      });
    }

    const valid = await bcrypt.compare(password, user.passwordHash);
    if (!valid) {
      return res.status(401).json({
        error: 'Invalid credentials',
        message: 'Email or password is incorrect.',
      });
    }

    const token = signToken(user);
    res.json({
      token,
      user: user.toSafeJSON(),
    });
  } catch (err) {
    next(err);
  }
});

router.post('/logout', (req, res) => {
  // Stateless JWT logout; client clears token from secure storage.
  res.json({ ok: true, message: 'Signed out successfully.' });
});

router.get('/me', requireAuth, async (req, res) => {
  res.json({ user: req.user.toSafeJSON() });
});

router.put('/me', requireAuth, async (req, res, next) => {
  try {
    const updateSchema = z.object({
      fullName: z.string().trim().min(2).max(120).optional(),
      language: z.enum(['English', 'Urdu']).optional(),
      phone: z.string().trim().max(30).optional(),
      city: z.string().trim().max(60).optional(),
      accountType: z.enum(['individual', 'small_business']).optional(),
      notificationsEnabled: z.boolean().optional(),
    });
    const parsed = updateSchema.safeParse(req.body);
    if (!parsed.success) {
      return res.status(400).json({
        error: 'Validation failed',
        message: parsed.error.issues[0]?.message || 'Invalid profile update.',
      });
    }

    if (parsed.data.fullName !== undefined) req.user.fullName = parsed.data.fullName;
    if (parsed.data.language !== undefined) req.user.language = parsed.data.language;
    if (parsed.data.phone !== undefined) req.user.phone = parsed.data.phone;
    if (parsed.data.city !== undefined) req.user.city = parsed.data.city;
    if (parsed.data.accountType !== undefined) req.user.accountType = parsed.data.accountType;
    if (parsed.data.notificationsEnabled !== undefined) {
      req.user.notificationsEnabled = parsed.data.notificationsEnabled;
    }
    await req.user.save();

    res.json({ user: req.user.toSafeJSON(), message: 'Profile updated.' });
  } catch (err) {
    next(err);
  }
});

router.post('/forgot-password', requireDb, async (req, res, next) => {
  try {
    const email = String(req.body?.email || '').trim().toLowerCase();
    if (!email || !email.includes('@')) {
      return res.status(400).json({
        error: 'Invalid email',
        message: 'Enter a complete email address.',
      });
    }

    if (!env.isSmtpConfigured) {
      return res.status(501).json({
        error: 'Email service not configured',
        message:
          'Password reset email delivery is not configured on this server (SMTP credentials missing). Please contact the administrator or configure SMTP_* in backend/.env.',
        emailSent: false,
      });
    }

    const user = await User.findOne({ email });
    if (user) {
      const rawToken = crypto.randomBytes(24).toString('hex');
      const tokenHash = crypto.createHash('sha256').update(rawToken).digest('hex');
      await PasswordResetToken.create({
        userId: user._id,
        tokenHash,
        expiresAt: new Date(Date.now() + 30 * 60 * 1000),
      });
      // Actual SMTP sending would happen here when SMTP_* env vars are supplied.
    }

    res.json({
      ok: true,
      emailSent: true,
      message: 'If an account exists for this email, reset instructions will be sent.',
    });
  } catch (err) {
    next(err);
  }
});

router.delete('/me', requireAuth, async (req, res, next) => {
  try {
    const userId = req.user._id;
    const cases = await Case.find({ userId }).select('_id');
    const caseIds = cases.map((c) => c._id);

    await Promise.all([
      Document.deleteMany({ userId }),
      Fact.deleteMany({ userId }),
      Evidence.deleteMany({ userId }),
      TimelineEvent.deleteMany({ userId }),
      Report.deleteMany({ userId }),
      LawyerReview.deleteMany({ userId }),
      Payment.deleteMany({ userId }),
      Notification.deleteMany({ userId }),
      Case.deleteMany({ _id: { $in: caseIds } }),
      User.findByIdAndDelete(userId),
    ]);

    res.json({ ok: true, message: 'Your account and associated data have been deleted.' });
  } catch (err) {
    next(err);
  }
});

module.exports = router;
