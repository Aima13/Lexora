const express = require('express');
const fs = require('fs');
const path = require('path');
const crypto = require('crypto');
const Document = require('../models/Document');
const Fact = require('../models/Fact');
const Evidence = require('../models/Evidence');
const TimelineEvent = require('../models/TimelineEvent');
const Report = require('../models/Report');
const Notification = require('../models/Notification');
const { requireAuth } = require('../middleware/auth');
const { getAuthorizedCase } = require('./cases.routes');
const { reportsDir } = require('../middleware/upload');
const { generateCaseReportPdf } = require('../services/pdfReportService');
const {
  validateReportPayload,
  runWithTaskTracking,
} = require('../services/agentOrchestrator');
const { recomputeCaseProgress } = require('../services/caseHelpers');

const router = express.Router();
router.use(requireAuth);

router.post('/cases/:id/reports', async (req, res, next) => {
  try {
    const caseDoc = await getAuthorizedCase(req, res);
    if (!caseDoc) return;

    const runId = `report-${crypto.randomBytes(6).toString('hex')}`;
    const [documents, facts, evidence, timeline] = await Promise.all([
      Document.find({ caseId: caseDoc._id }).sort({ createdAt: 1 }).lean(),
      Fact.find({ caseId: caseDoc._id }).sort({ createdAt: 1 }).lean(),
      Evidence.find({ caseId: caseDoc._id }).sort({ createdAt: 1 }).lean(),
      TimelineEvent.find({ caseId: caseDoc._id }).sort({ sortTimestamp: 1, createdAt: 1 }).lean(),
    ]);

    const validation = await validateReportPayload({
      caseDoc,
      runId,
      timeline,
      evidence,
      documents,
    });

    const { result: pdfResult } = await runWithTaskTracking({
      caseId: caseDoc._id,
      runId,
      agentType: 'case_report_agent',
      input: { title: caseDoc.title, documentCount: documents.length },
      executor: async () => {
        const pdf = await generateCaseReportPdf({
          caseDoc,
          user: req.user,
          documents,
          facts,
          evidence,
          timeline,
          validation,
        });
        return {
          aiMode: 'none',
          toolsInvoked: ['pdfkit_report_generator'],
          output: { storedFileName: pdf.storedFileName },
        };
      },
    });

    const report = await Report.create({
      caseId: caseDoc._id,
      userId: req.user._id,
      title: `${caseDoc.title} — Case Preparation Report`,
      storedFileName: pdfResult.output.storedFileName,
      reportUrl: `/api/reports/pending/download`,
      content: {
        summary: caseDoc.claimSummary || caseDoc.description,
        parties: caseDoc.parties,
        timelineCount: timeline.length,
        conflictingCount: timeline.filter((t) => t.verificationStatus === 'conflicting').length,
        evidenceIndex: documents.map((d, i) => ({
          exhibit: String.fromCharCode(65 + (i % 26)),
          name: d.originalFileName,
          category: d.documentCategory,
          status: d.processingStatus,
        })),
        missingItems: (caseDoc.missingQuestions || [])
          .filter((q) => q.status === 'pending')
          .map((q) => q.question),
        conflicts: caseDoc.analysis?.conflicts || [],
        legalResearch: caseDoc.analysis?.legalResearch || { status: 'pending_verification', sources: [] },
        lawyerQuestions: caseDoc.analysis?.lawyerQuestions || [],
      },
      validationStatus: validation.validationStatus,
      validationNotes: validation.validationNotes,
      generatedAt: new Date(),
    });

    report.reportUrl = `/api/reports/${report._id}/download`;
    await report.save();

    caseDoc.status = 'report_generated';
    await caseDoc.save();

    await Notification.create({
      userId: req.user._id,
      caseId: caseDoc._id,
      title: 'Report ready',
      body: caseDoc.title,
      category: 'report',
    });

    await recomputeCaseProgress(caseDoc._id);
    res.status(201).json({ report });
  } catch (err) {
    next(err);
  }
});

router.get('/cases/:id/reports', async (req, res, next) => {
  try {
    const caseDoc = await getAuthorizedCase(req, res);
    if (!caseDoc) return;

    const reports = await Report.find({ caseId: caseDoc._id }).sort({ generatedAt: -1 }).lean();
    res.json({ reports });
  } catch (err) {
    next(err);
  }
});

router.get('/reports/:reportId', async (req, res, next) => {
  try {
    const report = await Report.findById(req.params.reportId);
    if (!report) return res.status(404).json({ error: 'Not found', message: 'Report not found.' });

    if (report.userId.toString() !== req.user._id.toString() && req.user.role !== 'admin') {
      return res.status(403).json({ error: 'Access denied' });
    }

    res.json({ report });
  } catch (err) {
    next(err);
  }
});

router.get('/reports/:reportId/download', async (req, res, next) => {
  try {
    const report = await Report.findById(req.params.reportId);
    if (!report) return res.status(404).json({ error: 'Not found', message: 'Report not found.' });

    if (report.userId.toString() !== req.user._id.toString() && req.user.role !== 'admin') {
      return res.status(403).json({ error: 'Access denied' });
    }

    const fullPath = path.join(reportsDir, report.storedFileName);
    if (!fs.existsSync(fullPath)) {
      return res.status(404).json({ error: 'File missing', message: 'PDF file could not be located.' });
    }

    res.setHeader('Content-Type', 'application/pdf');
    res.setHeader(
      'Content-Disposition',
      `attachment; filename="Lexora-Report-${report._id}.pdf"`
    );
    fs.createReadStream(fullPath).pipe(res);
  } catch (err) {
    next(err);
  }
});

module.exports = router;
