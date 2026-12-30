const fs = require('fs');
const path = require('path');
const express = require('express');
const LawyerReview = require('../models/LawyerReview');
const Case = require('../models/Case');
const Document = require('../models/Document');
const Report = require('../models/Report');
const Notification = require('../models/Notification');
const { requireAuth, requireRole } = require('../middleware/auth');
const { getAuthorizedCase } = require('./cases.routes');
const { docsDir, reportsDir } = require('../middleware/upload');

const router = express.Router();
router.use(requireAuth);

function canAccessReview(review, user) {
  if (!review || !user) return false;
  if (user.role === 'admin') return true;
  if (review.userId && review.userId.toString() === user._id.toString()) return true;
  if (user.role === 'lawyer') {
    if (!review.consent) return false;
    if (review.lawyerId && review.lawyerId.toString() === user._id.toString()) return true;
    if (!review.lawyerId && review.status === 'pending_assignment') return true;
  }
  return false;
}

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
        'Review request submitted. Note: Lawyer onboarding is in demonstration mode — licensed bar verification is pending.',
    });
  } catch (err) {
    next(err);
  }
});

router.get('/review-requests', async (req, res, next) => {
  try {
    let filter;
    if (req.user.role === 'admin') {
      filter = {};
    } else if (req.user.role === 'lawyer') {
      // Lawyers ONLY see requests they are assigned to OR open requests with explicit user consent.
      filter = {
        consent: true,
        $or: [
          { lawyerId: req.user._id },
          { lawyerId: null, status: 'pending_assignment' },
        ],
      };
    } else {
      filter = { userId: req.user._id };
    }

    const reviews = await LawyerReview.find(filter)
      .sort({ createdAt: -1 })
      .populate('caseId', 'title category status disputeAmount currency timePeriod')
      .populate('userId', 'fullName city')
      .populate('lawyerId', 'fullName city')
      .populate('selectedDocuments', 'originalFileName documentCategory fileType processingStatus')
      .lean();

    res.json({ reviews });
  } catch (err) {
    next(err);
  }
});

// Strict consent-only preview of a submitted case review (summary, selected docs, report only)
router.get('/review-requests/:reviewId', async (req, res, next) => {
  try {
    const review = await LawyerReview.findById(req.params.reviewId)
      .populate('userId', 'fullName city')
      .populate('lawyerId', 'fullName city')
      .lean();

    if (!review) {
      return res.status(404).json({ error: 'Not found', message: 'Review request not found.' });
    }
    if (!canAccessReview(review, req.user)) {
      return res.status(403).json({
        error: 'Access denied',
        message: 'You do not have permission to view this review request.',
      });
    }

    const caseDoc = await Case.findById(review.caseId).lean();
    const sharedDocs = await Document.find({
      _id: { $in: review.selectedDocuments || [] },
      caseId: review.caseId,
    })
      .select('originalFileName documentCategory fileType mimeType fileSizeBytes processingStatus extractedFacts')
      .lean();

    let latestReport = null;
    if (review.includeReport) {
      latestReport = await Report.findOne({ caseId: review.caseId })
        .sort({ generatedAt: -1 })
        .select('title validationStatus generatedAt')
        .lean();
    }

    res.json({
      review,
      sharedCase: caseDoc
        ? {
            _id: caseDoc._id,
            title: caseDoc.title,
            category: caseDoc.category,
            disputeAmount: caseDoc.disputeAmount,
            currency: caseDoc.currency,
            timePeriod: caseDoc.timePeriod,
            desiredOutcome: review.includeCaseSummary ? caseDoc.desiredOutcome : '',
            description: review.includeCaseSummary ? caseDoc.description : '',
            claimSummary: review.includeCaseSummary ? caseDoc.claimSummary : '',
            parties: review.includeCaseSummary ? caseDoc.parties : [],
          }
        : null,
      sharedDocuments: sharedDocs,
      latestReport,
    });
  } catch (err) {
    next(err);
  }
});

// Lawyer claims an open consent-submitted review request
router.post('/review-requests/:reviewId/claim', requireRole('lawyer', 'admin'), async (req, res, next) => {
  try {
    const review = await LawyerReview.findById(req.params.reviewId);
    if (!review) {
      return res.status(404).json({ error: 'Not found', message: 'Review request not found.' });
    }
    if (!review.consent) {
      return res.status(403).json({ error: 'Consent missing', message: 'User has not consented to share this case.' });
    }
    if (review.lawyerId && review.lawyerId.toString() !== req.user._id.toString() && req.user.role !== 'admin') {
      return res.status(409).json({ error: 'Already claimed', message: 'Another reviewer has already claimed this case.' });
    }

    review.lawyerId = req.user._id;
    review.status = 'in_review';
    await review.save();

    await Notification.create({
      userId: review.userId,
      caseId: review.caseId,
      title: 'Review request claimed',
      body: `${req.user.fullName} started reviewing your submitted case file (demo portal).`,
      category: 'lawyer',
    });

    res.json({ review, message: 'Case claimed for review.' });
  } catch (err) {
    next(err);
  }
});

// Assigned lawyer saves review notes / marks completed
router.post('/review-requests/:reviewId/comment', requireRole('lawyer', 'admin'), async (req, res, next) => {
  try {
    const review = await LawyerReview.findById(req.params.reviewId);
    if (!review) {
      return res.status(404).json({ error: 'Not found', message: 'Review request not found.' });
    }
    if (!review.consent) {
      return res.status(403).json({ error: 'Consent missing', message: 'User has not consented to share this case.' });
    }
    if (review.lawyerId && review.lawyerId.toString() !== req.user._id.toString() && req.user.role !== 'admin') {
      return res.status(403).json({ error: 'Not assigned', message: 'Only the assigned reviewer can comment.' });
    }

    const comments = String(req.body?.comments || '').trim().slice(0, 3000);
    if (!comments) {
      return res.status(400).json({ error: 'Comment required', message: 'Enter your review notes before saving.' });
    }

    review.lawyerId = review.lawyerId || req.user._id;
    review.comments = comments;
    review.status = req.body?.status === 'completed' ? 'completed' : 'in_review';
    await review.save();

    await Notification.create({
      userId: review.userId,
      caseId: review.caseId,
      title: review.status === 'completed' ? 'Lawyer review completed' : 'Reviewer added notes',
      body: `${req.user.fullName}: ${comments.slice(0, 120)}`,
      category: 'lawyer',
    });

    res.json({ review, message: review.status === 'completed' ? 'Review marked completed.' : 'Review notes saved.' });
  } catch (err) {
    next(err);
  }
});

// Download ONLY a document explicitly included in review.selectedDocuments
router.get('/review-requests/:reviewId/documents/:docId/download', async (req, res, next) => {
  try {
    const review = await LawyerReview.findById(req.params.reviewId).lean();
    if (!review || !canAccessReview(review, req.user)) {
      return res.status(403).json({ error: 'Access denied', message: 'Not authorized to download this document.' });
    }
    const allowed = (review.selectedDocuments || []).some((id) => id.toString() === req.params.docId);
    if (!allowed) {
      return res.status(403).json({ error: 'Not shared', message: 'This document was not shared for review.' });
    }
    const doc = await Document.findOne({ _id: req.params.docId, caseId: review.caseId }).lean();
    if (!doc) {
      return res.status(404).json({ error: 'Not found', message: 'Document record not found.' });
    }
    const fullPath = path.join(docsDir, doc.storedFileName);
    if (!fs.existsSync(fullPath)) {
      return res.status(404).json({ error: 'File unavailable', message: 'File is not stored on this server instance.' });
    }
    res.download(fullPath, doc.originalFileName);
  } catch (err) {
    next(err);
  }
});

// Download latest PDF report ONLY if user opted into includeReport
router.get('/review-requests/:reviewId/report/download', async (req, res, next) => {
  try {
    const review = await LawyerReview.findById(req.params.reviewId).lean();
    if (!review || !canAccessReview(review, req.user)) {
      return res.status(403).json({ error: 'Access denied', message: 'Not authorized to download this report.' });
    }
    if (!review.includeReport) {
      return res.status(403).json({ error: 'Not shared', message: 'User did not share the PDF report for this review.' });
    }
    const report = await Report.findOne({ caseId: review.caseId }).sort({ generatedAt: -1 }).lean();
    if (!report) {
      return res.status(404).json({ error: 'Not found', message: 'No generated report exists for this case yet.' });
    }
    const fullPath = path.join(reportsDir, report.storedFileName);
    if (!fs.existsSync(fullPath)) {
      return res.status(404).json({ error: 'File unavailable', message: 'Report PDF is not stored on this server instance.' });
    }
    res.download(fullPath, `${report.title.replace(/[^a-zA-Z0-9_-]/g, '_')}.pdf`);
  } catch (err) {
    next(err);
  }
});

module.exports = router;
