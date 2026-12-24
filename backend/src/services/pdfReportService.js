const fs = require('fs');
const path = require('path');
const crypto = require('crypto');
const PDFDocument = require('pdfkit');
const { reportsDir } = require('../middleware/upload');

const NAVY = '#172B4D';
const SLATE = '#202B3C';
const MUTED = '#5F6A7D';
const GOLD = '#B89A63';
const BORDER = '#E4E1D9';
const IVORY = '#F7F6F2';
const AMBER = '#8A5A17';
const RED = '#A53C3C';

function drawSectionHeading(doc, text) {
  if (doc.y > 700) doc.addPage();
  doc.moveDown(0.9);
  doc
    .font('Helvetica-Bold')
    .fontSize(12)
    .fillColor(NAVY)
    .text(text);
  const y = doc.y + 3;
  doc
    .strokeColor(GOLD)
    .lineWidth(1.2)
    .moveTo(48, y)
    .lineTo(130, y)
    .stroke();
  doc
    .strokeColor(BORDER)
    .lineWidth(0.5)
    .moveTo(130, y)
    .lineTo(547, y)
    .stroke();
  doc.y = y + 8;
}

function drawBodyText(doc, text, color = SLATE) {
  doc
    .font('Helvetica')
    .fontSize(10)
    .fillColor(color)
    .text(text || 'Not provided.', { lineGap: 3 });
}

async function generateCaseReportPdf({
  caseDoc,
  user,
  documents,
  facts,
  evidence,
  timeline,
  validation,
}) {
  const storedFileName = `lexora-report-${caseDoc._id}-${Date.now()}-${crypto
    .randomBytes(4)
    .toString('hex')}.pdf`;
  const outputPath = path.join(reportsDir, storedFileName);

  await new Promise((resolve, reject) => {
    const doc = new PDFDocument({
      size: 'A4',
      margins: { top: 48, bottom: 52, left: 48, right: 48 },
      info: {
        Title: `Lexora Case Preparation Report — ${caseDoc.title}`,
        Author: 'Lexora Legal Case Preparation Platform',
      },
    });

    const stream = fs.createWriteStream(outputPath);
    doc.pipe(stream);

    // Header band (Navy + Concept 2 "Case file" gold mark)
    doc.rect(0, 0, 595.28, 92).fill(NAVY);
    doc.save();
    doc.translate(48, 22);
    doc.scale(0.46);
    doc
      .path('M41 16H53L59 22V78H41ZM53 16V22H59M30 86H70M41 78V86M59 78V86M12 34H41M59 34H88M22 34L12 56H32ZM78 34L68 56H88ZM12 56A10 10 0 0 0 32 56M68 56A10 10 0 0 0 88 56')
      .lineWidth(4.2)
      .lineCap('round')
      .lineJoin('round')
      .stroke(GOLD);
    doc.restore();

    doc
      .font('Helvetica-Bold')
      .fontSize(20)
      .fillColor(GOLD)
      .text('LEXORA', 102, 26, { characterSpacing: 4 });
    doc
      .font('Helvetica')
      .fontSize(9.5)
      .fillColor('#D5DBE6')
      .text('Case Preparation Report — Not a Legal Opinion', 98, 50);

    const dateStr = new Date().toLocaleDateString('en-GB', {
      day: 'numeric',
      month: 'long',
      year: 'numeric',
    });
    doc
      .font('Helvetica')
      .fontSize(9)
      .fillColor(GOLD)
      .text(`Generated: ${dateStr}`, 390, 32, { width: 157, align: 'right' });
    doc
      .font('Helvetica')
      .fontSize(8.5)
      .fillColor('#D5DBE6')
      .text(`Validation: ${(validation.validationStatus || 'needs_review').replace(/_/g, ' ')}`, 390, 48, {
        width: 157,
        align: 'right',
      });

    doc.y = 112;

    // Case Title & Meta Box
    doc.font('Helvetica-Bold').fontSize(17).fillColor(NAVY).text(caseDoc.title);
    doc.moveDown(0.2);
    doc
      .font('Helvetica')
      .fontSize(9.5)
      .fillColor(MUTED)
      .text(
        `Category: ${caseDoc.category.toUpperCase()}   •   Prepared for: ${user.fullName}   •   Amount: ${caseDoc.currency} ${(caseDoc.disputeAmount || 0).toLocaleString()}`
      );

    // 1. Claim Summary
    drawSectionHeading(doc, '1. Claim Summary');
    drawBodyText(doc, caseDoc.claimSummary || caseDoc.description);
    if (caseDoc.desiredOutcome) {
      doc.moveDown(0.3);
      doc
        .font('Helvetica-Bold')
        .fontSize(9.5)
        .fillColor(NAVY)
        .text('Desired outcome: ', { continued: true });
      doc.font('Helvetica').fillColor(SLATE).text(caseDoc.desiredOutcome);
    }

    // 2. Parties Involved
    drawSectionHeading(doc, '2. Parties Involved');
    if (caseDoc.parties && caseDoc.parties.length > 0) {
      for (const p of caseDoc.parties) {
        drawBodyText(doc, `• ${p.name || 'Unnamed'} — ${p.role || 'Party'}${p.contact ? ` (${p.contact})` : ''}`);
      }
    } else {
      drawBodyText(doc, `• ${user.fullName} (Claimant / User)`);
      drawBodyText(doc, '• Opposing party details not yet added.', MUTED);
    }

    // 3. Key Facts
    drawSectionHeading(doc, '3. Important Facts (Source-Labeled)');
    if (facts && facts.length > 0) {
      for (const f of facts.slice(0, 15)) {
        const tag = f.factType === 'document_fact' ? '[DOCUMENT FACT]' : '[USER STATEMENT]';
        const src = (f.sourceReferences || []).join(', ');
        doc
          .font('Helvetica-Bold')
          .fontSize(8.5)
          .fillColor(f.factType === 'document_fact' ? '#2F6A50' : MUTED)
          .text(`${tag} `, { continued: true });
        doc
          .font('Helvetica')
          .fontSize(9.5)
          .fillColor(SLATE)
          .text(`${f.description}${src ? ` (Source: ${src})` : ''}`);
        doc.moveDown(0.2);
      }
    } else {
      drawBodyText(doc, 'No structured facts recorded yet.', MUTED);
    }

    // 4. Chronological Timeline
    drawSectionHeading(doc, '4. Chronological Timeline');
    if (timeline && timeline.length > 0) {
      for (const ev of timeline) {
        if (doc.y > 720) doc.addPage();
        const statusColor =
          ev.verificationStatus === 'conflicting'
            ? RED
            : ev.verificationStatus === 'supported'
            ? '#2F6A50'
            : AMBER;
        doc
          .font('Helvetica-Bold')
          .fontSize(9.5)
          .fillColor(NAVY)
          .text(`${ev.eventDate} — ${ev.title}`);
        doc
          .font('Helvetica')
          .fontSize(9)
          .fillColor(SLATE)
          .text(`   ${ev.description || ''}`);
        doc
          .font('Helvetica')
          .fontSize(8)
          .fillColor(statusColor)
          .text(
            `   Source: ${(ev.sourceReferences || []).join(', ') || 'Unreferenced'} · Status: ${ev.verificationStatus.replace(/_/g, ' ')}`
          );
        doc.moveDown(0.35);
      }
    } else {
      drawBodyText(doc, 'No timeline events generated yet.', MUTED);
    }

    // 5. Evidence Index
    drawSectionHeading(doc, '5. Evidence Index & Claim Mapping');
    if (documents && documents.length > 0) {
      documents.forEach((d, idx) => {
        const label = String.fromCharCode(65 + (idx % 26));
        drawBodyText(
          doc,
          `Exhibit ${label}: ${d.originalFileName} [${d.documentCategory.replace(/_/g, ' ')}] — ${d.processingStatus.replace(/_/g, ' ')}`
        );
        if (d.extractedFacts?.summary) {
          doc
            .font('Helvetica')
            .fontSize(8.8)
            .fillColor(MUTED)
            .text(`   Summary: ${d.extractedFacts.summary}`);
        }
      });
    } else {
      drawBodyText(doc, 'No documents uploaded yet.', MUTED);
    }

    if (evidence && evidence.length > 0) {
      doc.moveDown(0.4);
      doc.font('Helvetica-Bold').fontSize(9.5).fillColor(NAVY).text('Claim-to-Evidence Links:');
      for (const e of evidence.slice(0, 15)) {
        drawBodyText(
          doc,
          `• ${e.claimText} → ${e.documentLabel || 'No supporting document yet'} (${e.relevance.replace(/_/g, ' ')})`
        );
      }
    }

    // 6. Conflicts & Missing Information
    drawSectionHeading(doc, '6. Conflicting & Missing Information');
    const conflicts = caseDoc.analysis?.conflicts || [];
    if (conflicts.length > 0) {
      doc.font('Helvetica-Bold').fontSize(9.5).fillColor(RED).text('Flagged inconsistencies:');
      for (const c of conflicts) {
        drawBodyText(doc, `• ${c}`, RED);
      }
      doc.moveDown(0.3);
    }
    const pendingMissing = (caseDoc.missingQuestions || []).filter((q) => q.status === 'pending');
    if (pendingMissing.length > 0) {
      doc.font('Helvetica-Bold').fontSize(9.5).fillColor(AMBER).text('Missing / unanswered items:');
      for (const m of pendingMissing) {
        drawBodyText(doc, `• ${m.question}`, AMBER);
      }
    } else if (conflicts.length === 0) {
      drawBodyText(doc, 'No open conflicts or unanswered items flagged.');
    }

    // 7. Relevant Legal Information & Verification Status
    drawSectionHeading(doc, '7. Legal Information & Sources');
    const legal = caseDoc.analysis?.legalResearch || {};
    drawBodyText(
      doc,
      legal.summary ||
        'No legal citations are asserted until verified against official statutes by a qualified lawyer.',
      MUTED
    );
    for (const s of legal.sources || []) {
      doc.moveDown(0.25);
      doc.font('Helvetica-Bold').fontSize(9.5).fillColor(NAVY).text(`• ${s.title} (${s.jurisdiction})`);
      drawBodyText(doc, `  ${s.excerpt}`, SLATE);
      doc
        .font('Helvetica-Oblique')
        .fontSize(8)
        .fillColor(AMBER)
        .text(`  Note: ${s.verificationNote}`);
    }

    // 8. Suggested Questions for a Lawyer
    drawSectionHeading(doc, '8. Suggested Questions for a Lawyer');
    const lawyerQs =
      caseDoc.analysis?.lawyerQuestions && caseDoc.analysis.lawyerQuestions.length > 0
        ? caseDoc.analysis.lawyerQuestions
        : [
            'Which specific law and provincial forum applies to this dispute?',
            'What written notice requirements and limitation deadlines apply?',
            'What additional evidence would strengthen this file before formal action?',
          ];
    for (const q of lawyerQs) {
      drawBodyText(doc, `• ${q}`);
    }

    // 9. Validation Notes
    if (validation.validationNotes && validation.validationNotes.length > 0) {
      drawSectionHeading(doc, '9. Automated Quality Check Notes');
      for (const note of validation.validationNotes) {
        drawBodyText(doc, `• ${note}`, MUTED);
      }
    }

    // Disclaimer box
    if (doc.y > 690) doc.addPage();
    doc.moveDown(1);
    const boxY = doc.y;
    doc.rect(48, boxY, 499, 54).fillAndStroke(IVORY, BORDER);
    doc
      .font('Helvetica-Bold')
      .fontSize(8.5)
      .fillColor(NAVY)
      .text('IMPORTANT DISCLAIMER', 58, boxY + 9);
    doc
      .font('Helvetica')
      .fontSize(8)
      .fillColor(MUTED)
      .text(
        'Lexora provides case-preparation organization and general legal information only. It does not provide legal advice, create an advocate-client relationship, or guarantee any legal outcome. Consult a qualified lawyer licensed in your jurisdiction before acting.',
        58,
        boxY + 21,
        { width: 479, lineGap: 2 }
      );

    doc.end();
    stream.on('finish', resolve);
    stream.on('error', reject);
  });

  return { storedFileName, outputPath };
}

module.exports = { generateCaseReportPdf };
