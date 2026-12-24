const Document = require('../models/Document');
const TimelineEvent = require('../models/TimelineEvent');
const Evidence = require('../models/Evidence');
const Report = require('../models/Report');
const Case = require('../models/Case');

/**
 * Recompute real case preparation progress from actual database state.
 */
async function recomputeCaseProgress(caseId) {
  const caseDoc = await Case.findById(caseId);
  if (!caseDoc) return null;

  const [docsCount, analyzedDocsCount, timelineCount, evidenceCount, reportsCount] =
    await Promise.all([
      Document.countDocuments({ caseId }),
      Document.countDocuments({
        caseId,
        processingStatus: { $in: ['analysis_complete', 'needs_review'] },
      }),
      TimelineEvent.countDocuments({ caseId }),
      Evidence.countDocuments({ caseId }),
      Report.countDocuments({ caseId }),
    ]);

  const step1Done = Boolean(caseDoc.title && caseDoc.description);
  const step2Done = caseDoc.intakeCompleted || (caseDoc.intakeMessages || []).length >= 2;
  const step3Done = analyzedDocsCount > 0 || docsCount > 0;
  const step4Done = timelineCount > 0 || evidenceCount > 0 || Boolean(caseDoc.analysis?.generatedAt);
  const step5Done = reportsCount > 0;

  const completedSteps = [step1Done, step2Done, step3Done, step4Done, step5Done].filter(Boolean).length;
  const totalSteps = 5;
  const percent = Math.round((completedSteps / totalSteps) * 100);

  let nextActionTitle = 'Describe what happened';
  let nextActionDescription = 'Share your dispute details so Lexora can start organizing facts.';
  let nextActionRoute = 'intake';

  const pendingMissing = (caseDoc.missingQuestions || []).find((q) => q.status === 'pending');

  if (!step2Done) {
    nextActionTitle = 'Continue case intake';
    nextActionDescription = 'Answer targeted questions about dates, parties, and the amount in dispute.';
    nextActionRoute = 'intake';
  } else if (docsCount === 0) {
    nextActionTitle = 'Upload supporting documents';
    nextActionDescription = 'Add agreements, receipts, or screenshots so Lexora can extract facts.';
    nextActionRoute = 'documents';
  } else if (pendingMissing) {
    nextActionTitle = pendingMissing.type === 'document'
      ? 'Add missing supporting document'
      : 'Answer a follow-up question';
    nextActionDescription = pendingMissing.question;
    nextActionRoute = pendingMissing.type === 'document' ? 'documents' : 'missing';
  } else if (!step4Done) {
    nextActionTitle = 'Run AI case analysis';
    nextActionDescription = 'Build your timeline, evidence map, and gap analysis from your case file.';
    nextActionRoute = 'analysis';
  } else if (!step5Done) {
    nextActionTitle = 'Generate case preparation report';
    nextActionDescription = 'Create a structured PDF report ready to review or share with a lawyer.';
    nextActionRoute = 'report';
  } else {
    nextActionTitle = 'Review report or request lawyer review';
    nextActionDescription = 'Your case preparation report is ready to preview, download, or share.';
    nextActionRoute = 'lawyer';
  }

  caseDoc.progress = {
    completedSteps,
    totalSteps,
    percent,
    nextActionTitle,
    nextActionDescription,
    nextActionRoute,
  };

  await caseDoc.save();
  return caseDoc;
}

module.exports = { recomputeCaseProgress };
