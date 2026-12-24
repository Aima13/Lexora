const express = require('express');
const LawyerReview = require('../models/LawyerReview');
const Document = require('../models/Document');
const Notification = require('../models/Notification');
const { requireAuth } = require('../middleware/auth');
const { getAuthorizedCase } = require('./cases.routes');

const router = express.Router();
router.use(requireAuth);

router.post('/cases/:id/review-request', async (req, res, next) => {
  try {
    const caseDoc = await getAuthorizedCase(req, res);
    if (!caseDoc) return;

    if (!req.body.consent) {
      return res.status(400).json({
        error: 'Consent required',
        message: 'Please confirm your consent to share the selected case files for review.',
      });
    }

    const requestedIds = Array.isArray(req.body.selectedDocuments)
      ? req.body.selectedDocuments
      : [];

    // Verify all shared documents belong to this case
    const validDocs = await Document.find({
      _id: { $in: requestedIds },
      caseId: caseDoc._id,
    }).select('_id');

    const review = await LawyerReview.create({
      caseId: caseDoc._id,
      userId: req.user._id,
      serviceType: req.body.serviceType === 'consultation' ? 'consultation' : 'written_review',
      sampleFeePkr: req.body.serviceType === 'consultation' ? 5000 : 3500,
      status: 'pending_assignment',
      selectedDocuments: validDocs.map((d) => d._id),
      includeCaseSummary: req.body.includeCaseSummary !== false,
      includeReport: req.body.includeReport !== false,
      consent: true,
      consentTimestamp: new Date(),
      userNotes: String(req.body.userNotes || '').trim().slice(0, 1000),
      isDemoService: true,
    });

    caseDoc.status = 'under_review';
    await caseDoc.save();

    await Notification.create({
      userId: req.user._id,
      caseId: caseDoc._id,
      title: 'Lawyer review requested',
      body: `${caseDoc.title} — pending assignment (MVP demo service)`,
      category: 'lawyer',
    });

    res.status(201).json({
      review,
      message:
        'Review request submitted. Note: Lawyer onboarding is in demonstration mode — no real advocate has been assigned yet.',
    });
  } catch (err) {
    next(err);
  }
});

router.get('/review-requests', async (req, res, next) => {
  try {
    const filter =
      req.user.role === 'lawyer'
        ? { lawyerId: req.user._id }
        : { userId: req.user._id };

    const reviews = await LawyerReview.find(filter)
      .sort({ createdAt: -1 })
      .populate('caseId', 'title category status disputeAmount currency')
      .populate('selectedDocuments', 'originalFileName documentCategory')
      .lean();

    res.json({ reviews });
  } catch (err) {
    next(err);
  }
});

module.exports = router;
