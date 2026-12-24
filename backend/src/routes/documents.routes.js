const express = require('express');
const fs = require('fs');
const path = require('path');
const Document = require('../models/Document');
const Case = require('../models/Case');
const Fact = require('../models/Fact');
const Evidence = require('../models/Evidence');
const { requireAuth } = require('../middleware/auth');
const { upload, docsDir, detectFileType } = require('../middleware/upload');
const { analyzeDocument } = require('../services/agentOrchestrator');
const { recomputeCaseProgress } = require('../services/caseHelpers');
const { getAuthorizedCase } = require('./cases.routes');

const router = express.Router();
router.use(requireAuth);

// List all documents belonging to the authenticated user (for global Documents tab)
router.get('/documents', async (req, res, next) => {
  try {
    const docs = await Document.find({ userId: req.user._id })
      .sort({ createdAt: -1 })
      .populate('caseId', 'title category status')
      .lean();
    res.json({ documents: docs });
  } catch (err) {
    next(err);
  }
});

// Upload document to a specific case
router.post('/cases/:id/documents', upload.single('file'), async (req, res, next) => {
  try {
    const caseDoc = await getAuthorizedCase(req, res);
    if (!caseDoc) {
      if (req.file && fs.existsSync(req.file.path)) fs.unlinkSync(req.file.path);
      return;
    }

    if (!req.file) {
      return res.status(400).json({ error: 'No file', message: 'Please select a PDF, image, or text file.' });
    }

    const fileType = detectFileType(req.file.mimetype, req.file.originalname);
    const docRecord = await Document.create({
      caseId: caseDoc._id,
      userId: req.user._id,
      originalFileName: req.file.originalname,
      storedFileName: req.file.filename,
      fileUrl: `/api/documents/${req.file.filename}/file`,
      mimeType: req.file.mimetype,
      fileType,
      fileSizeBytes: req.file.size,
      documentCategory: req.body.documentCategory || 'unclassified',
      processingStatus: 'uploaded',
    });

    // Update URL to use document ID for strict authenticated access
    docRecord.fileUrl = `/api/documents/${docRecord._id}/download`;
    await docRecord.save();

    await recomputeCaseProgress(caseDoc._id);

    // Optionally trigger analysis immediately when autoAnalyze=true
    if (req.body.autoAnalyze === 'true' || req.body.autoAnalyze === true) {
      try {
        await analyzeDocument(docRecord);
      } catch (err) {
        // Error already persisted on docRecord
      }
    }

    const fresh = await Document.findById(docRecord._id);
    res.status(201).json({ document: fresh });
  } catch (err) {
    if (req.file && fs.existsSync(req.file.path)) fs.unlinkSync(req.file.path);
    next(err);
  }
});

router.get('/cases/:id/documents', async (req, res, next) => {
  try {
    const caseDoc = await getAuthorizedCase(req, res);
    if (!caseDoc) return;

    const docs = await Document.find({ caseId: caseDoc._id }).sort({ createdAt: -1 }).lean();
    res.json({ documents: docs });
  } catch (err) {
    next(err);
  }
});

router.get('/documents/:docId', async (req, res, next) => {
  try {
    const doc = await Document.findById(req.params.docId);
    if (!doc) return res.status(404).json({ error: 'Not found', message: 'Document not found.' });

    if (doc.userId.toString() !== req.user._id.toString() && req.user.role !== 'admin') {
      return res.status(403).json({ error: 'Access denied', message: 'You do not have access to this document.' });
    }

    res.json({ document: doc });
  } catch (err) {
    next(err);
  }
});

router.get('/documents/:docId/download', async (req, res, next) => {
  try {
    const doc = await Document.findById(req.params.docId);
    if (!doc) return res.status(404).json({ error: 'Not found', message: 'Document not found.' });

    if (doc.userId.toString() !== req.user._id.toString() && req.user.role !== 'admin') {
      return res.status(403).json({ error: 'Access denied', message: 'You do not have access to this file.' });
    }

    const fullPath = path.join(docsDir, doc.storedFileName);
    if (!fs.existsSync(fullPath)) {
      return res.status(404).json({ error: 'File missing', message: 'Stored file could not be located.' });
    }

    res.setHeader('Content-Type', doc.mimeType || 'application/octet-stream');
    res.setHeader('Content-Disposition', `inline; filename="${encodeURIComponent(doc.originalFileName)}"`);
    fs.createReadStream(fullPath).pipe(res);
  } catch (err) {
    next(err);
  }
});

router.post('/documents/:docId/analyze', async (req, res, next) => {
  try {
    const doc = await Document.findById(req.params.docId);
    if (!doc) return res.status(404).json({ error: 'Not found', message: 'Document not found.' });

    if (doc.userId.toString() !== req.user._id.toString() && req.user.role !== 'admin') {
      return res.status(403).json({ error: 'Access denied', message: 'You cannot analyze this document.' });
    }

    const analyzed = await analyzeDocument(doc);
    res.json({ document: analyzed });
  } catch (err) {
    next(err);
  }
});

router.post('/documents/:docId/confirm', async (req, res, next) => {
  try {
    const doc = await Document.findById(req.params.docId);
    if (!doc) return res.status(404).json({ error: 'Not found', message: 'Document not found.' });

    if (doc.userId.toString() !== req.user._id.toString() && req.user.role !== 'admin') {
      return res.status(403).json({ error: 'Access denied' });
    }

    doc.userConfirmed = true;
    if (doc.processingStatus === 'needs_review') {
      doc.processingStatus = 'analysis_complete';
    }
    if (req.body.documentCategory) {
      doc.documentCategory = req.body.documentCategory;
    }
    await doc.save();
    await recomputeCaseProgress(doc.caseId);

    res.json({ document: doc });
  } catch (err) {
    next(err);
  }
});

router.delete('/documents/:docId', async (req, res, next) => {
  try {
    const doc = await Document.findById(req.params.docId);
    if (!doc) return res.status(404).json({ error: 'Not found', message: 'Document not found.' });

    if (doc.userId.toString() !== req.user._id.toString() && req.user.role !== 'admin') {
      return res.status(403).json({ error: 'Access denied' });
    }

    const fullPath = path.join(docsDir, doc.storedFileName);
    if (fs.existsSync(fullPath)) {
      fs.unlinkSync(fullPath);
    }

    await Promise.all([
      Fact.deleteMany({ documentId: doc._id }),
      Evidence.deleteMany({ documentId: doc._id }),
      Document.findByIdAndDelete(doc._id),
    ]);

    await recomputeCaseProgress(doc.caseId);
    res.json({ ok: true, message: 'Document deleted.' });
  } catch (err) {
    next(err);
  }
});

module.exports = router;
