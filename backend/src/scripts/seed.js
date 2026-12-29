/**
 * LEXORA — Realistic Demo Database Seeder / Data-Dump Script
 *
 * Usage:
 *   npm run seed            (seeds/refreshes ONLY @lexora.demo records + 7 legal sources)
 *
 * Safety:
 *   - Strictly scoped to accounts with isDemoAccount: true (emails ending in @lexora.demo).
 *   - Never modifies or deletes real user accounts or real case records.
 */

require('dotenv').config();
const bcrypt = require('bcryptjs');
const mongoose = require('mongoose');
const { connectDB } = require('../config/db');
const { seedLegalSources } = require('../services/legalRetrievalService');

const User = require('../models/User');
const Case = require('../models/Case');
const Document = require('../models/Document');
const Fact = require('../models/Fact');
const Evidence = require('../models/Evidence');
const TimelineEvent = require('../models/TimelineEvent');
const AgentTask = require('../models/AgentTask');
const Report = require('../models/Report');
const LawyerReview = require('../models/LawyerReview');
const Payment = require('../models/Payment');
const Notification = require('../models/Notification');
const LegalSource = require('../models/LegalSource');

const DEMO_PASSWORD = process.env.DEMO_SEED_PASSWORD || 'LexoraDemo@2026';

async function cleanupDemoData() {
  const demoUsers = await User.find({ isDemoAccount: true }).select('_id').lean();
  const demoUserIds = demoUsers.map((u) => u._id);
  if (!demoUserIds.length) return;

  const demoCases = await Case.find({ userId: { $in: demoUserIds } }).select('_id').lean();
  const demoCaseIds = demoCases.map((c) => c._id);

  await Promise.all([
    Document.deleteMany({ userId: { $in: demoUserIds } }),
    Fact.deleteMany({ userId: { $in: demoUserIds } }),
    Evidence.deleteMany({ userId: { $in: demoUserIds } }),
    TimelineEvent.deleteMany({ userId: { $in: demoUserIds } }),
    AgentTask.deleteMany({ caseId: { $in: demoCaseIds } }),
    Report.deleteMany({ userId: { $in: demoUserIds } }),
    LawyerReview.deleteMany({ userId: { $in: demoUserIds } }),
    Payment.deleteMany({ userId: { $in: demoUserIds } }),
    Notification.deleteMany({ userId: { $in: demoUserIds } }),
    Case.deleteMany({ userId: { $in: demoUserIds } }),
    User.deleteMany({ _id: { $in: demoUserIds } }),
  ]);
}

async function seed() {
  const connected = await connectDB();
  if (!connected) {
    throw new Error('Could not connect to MongoDB. Check MONGODB_URI in backend/.env.');
  }

  console.log('[Seed] Seeding curated Pakistan Legal Sources...');
  await seedLegalSources();

  console.log('[Seed] Refreshing existing @lexora.demo records (real accounts untouched)...');
  await cleanupDemoData();

  const passwordHash = await bcrypt.hash(DEMO_PASSWORD, 10);
  const now = new Date();
  const in10Days = new Date(now.getTime() + 10 * 24 * 60 * 60 * 1000);
  const in30Days = new Date(now.getTime() + 30 * 24 * 60 * 60 * 1000);

  // 1. Demo Users (clearly marked isDemoAccount: true)
  const [amna, bilal, lawyerDemo] = await User.create([
    {
      fullName: 'Amna Raza (Demo)',
      email: 'amna.demo@lexora.demo',
      passwordHash,
      role: 'user',
      language: 'English',
      phone: '0300-0000101',
      city: 'Lahore',
      accountType: 'individual',
      notificationsEnabled: true,
      isDemoAccount: true,
      subscription: {
        plan: 'free',
        status: 'active',
        extraDocumentCredits: 0,
        startedAt: now,
        expiresAt: in10Days,
        isSandbox: true,
      },
    },
    {
      fullName: 'Bilal Traders (Demo)',
      email: 'bilal.demo@lexora.demo',
      passwordHash,
      role: 'user',
      language: 'English',
      phone: '0345-0000202',
      city: 'Islamabad',
      accountType: 'small_business',
      notificationsEnabled: true,
      isDemoAccount: true,
      subscription: {
        plan: 'premium',
        status: 'active',
        extraDocumentCredits: 10,
        startedAt: now,
        expiresAt: in30Days,
        isSandbox: true,
      },
    },
    {
      fullName: 'Adv. Sample Counsel (Demo)',
      email: 'counsel.demo@lexora.demo',
      passwordHash,
      role: 'lawyer',
      language: 'English',
      phone: '0321-0000303',
      city: 'Islamabad',
      accountType: 'individual',
      notificationsEnabled: true,
      isDemoAccount: true,
      subscription: {
        plan: 'lawyer',
        status: 'active',
        extraDocumentCredits: 0,
        startedAt: now,
        expiresAt: in30Days,
        isSandbox: true,
      },
    },
  ]);

  // 2. Four Realistic Dispute Cases
  const [rentalCase, paymentCase, empCase, contractCase] = await Case.create([
    {
      userId: amna._id,
      title: 'Withheld Apartment Security Deposit (Demo)',
      category: 'rental',
      description:
        'Paid PKR 90,000 refundable security deposit for an apartment in Model Town, Lahore on 1 Jan 2026. Vacated peacefully on 30 Nov 2026 and handed over keys, but landlord has not returned the deposit.',
      claimSummary:
        'Tenant seeks full refund of PKR 90,000 refundable security deposit after handing over vacant possession on 30 Nov 2026.',
      parties: [
        { name: 'Amna Raza (Demo)', role: 'tenant', contact: '0300-0000101' },
        { name: 'Tariq Mahmood (Demo Landlord)', role: 'landlord', contact: '0301-0000999' },
      ],
      disputeAmount: 90000,
      currency: 'PKR',
      timePeriod: 'Jan 2026 - Nov 2026',
      importantDates: [
        { label: 'Lease Signed & Deposit Paid', date: '2026-01-01', source: 'rental_agreement' },
        { label: 'Move-out Notice Sent', date: '2026-10-31', source: 'whatsapp_screenshot' },
        { label: 'Keys Handed Over', date: '2026-11-30', source: 'user_statement' },
      ],
      desiredOutcome: 'Full refund of PKR 90,000 security deposit via bank transfer.',
      status: 'ready_for_report',
      progress: {
        completedSteps: 4,
        totalSteps: 5,
        percent: 80,
        nextActionTitle: 'Generate case brief PDF',
        nextActionDescription: 'Timeline, evidence mapping, and legal research are ready for PDF export.',
        nextActionRoute: 'report',
      },
      intakeMessages: [
        { role: 'user', content: 'My landlord in Lahore kept my PKR 90,000 security deposit after I moved out.', timestamp: now },
        { role: 'assistant', content: 'Do you have a signed rental agreement and proof of the deposit payment?', timestamp: now },
        { role: 'user', content: 'Yes, I have the tenancy agreement PDF, bank transfer receipt, and WhatsApp chats.', timestamp: now },
      ],
      intakeCompleted: true,
      intakeStep: 4,
      missingQuestions: [
        {
          id: 'q-moveout-photos',
          question: 'Do you have move-out photos showing the apartment condition?',
          type: 'document',
          reason: 'Helps address potential deduction claims for wear and tear.',
          status: 'pending',
          answer: '',
        },
        {
          id: 'q-written-demand',
          question: 'Did you send a formal written request specifying a return deadline?',
          type: 'question',
          reason: 'Establishes a clear dated demand for lawyer review.',
          status: 'answered',
          answer: 'Yes, sent a WhatsApp message on 5 Dec 2026 requesting refund within 7 days.',
        },
      ],
      analysis: {
        aiMode: 'gemini',
        generatedAt: now,
        userStatementsSummary: 'Tenant vacated on 30 Nov 2026 after giving 30 days notice and claims full PKR 90,000 refundable deposit.',
        documentFactsSummary: 'Signed tenancy agreement specifies PKR 90,000 refundable deposit; bank receipt confirms transfer on 1 Jan 2026.',
        conflicts: ['Landlord verbally claimed PKR 15,000 paint deduction without providing an itemized invoice.'],
      },
    },
    {
      userId: bilal._id,
      title: 'Unpaid Wholesale Invoice #INV-204 (Demo)',
      category: 'payment',
      description:
        'Supplied packaging cartons worth PKR 245,000 to a retail distributor in Rawalpindi. Partial payment of PKR 95,000 received; PKR 150,000 remains overdue past 30-day credit terms.',
      claimSummary: 'Small business seeks recovery of PKR 150,000 unpaid invoice balance with delivery confirmation.',
      parties: [
        { name: 'Bilal Traders (Demo)', role: 'supplier', contact: '0345-0000202' },
        { name: 'Horizon Mart (Demo Buyer)', role: 'buyer', contact: '0312-0000888' },
      ],
      disputeAmount: 150000,
      currency: 'PKR',
      timePeriod: 'Aug 2026 - Dec 2026',
      importantDates: [
        { label: 'Invoice Issued', date: '2026-08-15', source: 'payment_receipt' },
        { label: 'Partial Payment Received', date: '2026-09-10', source: 'payment_receipt' },
      ],
      desiredOutcome: 'Settlement of PKR 150,000 remaining invoice balance.',
      status: 'gathering_evidence',
      progress: {
        completedSteps: 2,
        totalSteps: 5,
        percent: 40,
        nextActionTitle: 'Run AI case analysis',
        nextActionDescription: 'Upload delivery challan and run reconstruction to link invoice claims.',
        nextActionRoute: 'documents',
      },
      intakeCompleted: true,
      intakeStep: 3,
      missingQuestions: [
        {
          id: 'q-challan',
          question: 'Can you upload the signed delivery challan confirming receipt of cartons?',
          type: 'document',
          reason: 'Corroborates performance of supply obligation under Contract Act principles.',
          status: 'pending',
          answer: '',
        },
      ],
    },
    {
      userId: amna._id,
      title: 'Delayed Two-Month Salary Settlement (Demo)',
      category: 'employment',
      description:
        'Worked as a graphic designer under a written offer letter; resigned with 30 days notice. Final two months salary totaling PKR 120,000 has remained unpaid for 45 days.',
      claimSummary: 'Former employee seeks unpaid salary settlement of PKR 120,000 after completing notice period.',
      parties: [
        { name: 'Amna Raza (Demo)', role: 'employee', contact: '0300-0000101' },
        { name: 'PixelCraft Studio (Demo Employer)', role: 'employer', contact: 'hr@pixelcraft.demo' },
      ],
      disputeAmount: 120000,
      currency: 'PKR',
      timePeriod: 'Sep 2026 - Nov 2026',
      desiredOutcome: 'Payment of two months pending salary and experience letter.',
      status: 'needs_information',
      progress: {
        completedSteps: 2,
        totalSteps: 5,
        percent: 40,
        nextActionTitle: 'Answer missing questions',
        nextActionDescription: 'Provide resignation acknowledgment email to strengthen the timeline.',
        nextActionRoute: 'analysis',
      },
      intakeCompleted: true,
      intakeStep: 3,
    },
    {
      userId: bilal._id,
      title: 'Breach of Software Maintenance Contract (Demo)',
      category: 'contract',
      description:
        'Paid PKR 180,000 advance under a 6-month maintenance agreement. Vendor halted deliverables after 2 months without written notice.',
      claimSummary: 'Client seeks prorated refund of PKR 120,000 or completion of agreed deliverables.',
      parties: [
        { name: 'Bilal Traders (Demo)', role: 'client', contact: '0345-0000202' },
        { name: 'Apex Soft (Demo Vendor)', role: 'vendor', contact: 'support@apexsoft.demo' },
      ],
      disputeAmount: 120000,
      currency: 'PKR',
      timePeriod: 'Jun 2026 - Nov 2026',
      desiredOutcome: 'Prorated refund of PKR 120,000 for undelivered 4 months.',
      status: 'report_generated',
      progress: {
        completedSteps: 5,
        totalSteps: 5,
        percent: 100,
        nextActionTitle: 'Share report for review',
        nextActionDescription: 'Case brief is complete and ready to share with a lawyer.',
        nextActionRoute: 'report',
      },
      intakeCompleted: true,
      intakeStep: 5,
    },
  ]);

  // 3. Six Sample Documents
  const [docAgreement, docReceipt, docChat, docInvoice, docOffer, docContract] = await Document.create([
    {
      caseId: rentalCase._id,
      userId: amna._id,
      originalFileName: 'Sample_Rental_Agreement_Lahore.pdf',
      storedFileName: 'demo-rental-agreement.pdf',
      fileUrl: '/uploads/documents/demo-rental-agreement.pdf',
      mimeType: 'application/pdf',
      fileType: 'pdf',
      fileSizeBytes: 184320,
      documentCategory: 'rental_agreement',
      extractedText: 'Sample tenancy agreement dated 1 Jan 2026. Refundable security deposit PKR 90,000 payable upon vacant possession.',
      ocrMethod: 'pdf_text',
      extractedFacts: {
        summary: 'Signed 11-month lease mentioning PKR 90,000 refundable security deposit and 30-day notice period.',
        dates: ['2026-01-01', '2026-11-30'],
        names: ['Amna Raza (Demo)', 'Tariq Mahmood (Demo Landlord)'],
        amounts: ['PKR 90,000', 'PKR 45,000/month'],
        keyTerms: ['30-day written notice', 'Refundable security deposit upon handover'],
        relevantStatements: ['Security deposit shall be refunded within 15 days of handing over keys.'],
        inconsistencies: [],
        sourceReferences: ['Clause 4, Page 2'],
      },
      processingStatus: 'analysis_complete',
      userConfirmed: true,
      aiMode: 'gemini',
      analyzedAt: now,
    },
    {
      caseId: rentalCase._id,
      userId: amna._id,
      originalFileName: 'Deposit_Transfer_Receipt.jpg',
      storedFileName: 'demo-deposit-receipt.jpg',
      fileUrl: '/uploads/documents/demo-deposit-receipt.jpg',
      mimeType: 'image/jpeg',
      fileType: 'image',
      fileSizeBytes: 96400,
      documentCategory: 'payment_receipt',
      extractedText: 'Bank transfer receipt: PKR 90,000 transferred on 2026-01-01 Ref DEMO-TXN-7781.',
      ocrMethod: 'tesseract_ocr',
      extractedFacts: {
        summary: 'Confirms bank transfer of PKR 90,000 security deposit on 1 Jan 2026.',
        dates: ['2026-01-01'],
        names: ['Amna Raza (Demo)', 'Tariq Mahmood (Demo Landlord)'],
        amounts: ['PKR 90,000'],
        keyTerms: ['Bank transfer reference DEMO-TXN-7781'],
        relevantStatements: ['Transaction Status: Completed'],
        inconsistencies: [],
        sourceReferences: ['Receipt Header'],
      },
      processingStatus: 'analysis_complete',
      userConfirmed: true,
      aiMode: 'gemini',
      analyzedAt: now,
    },
    {
      caseId: rentalCase._id,
      userId: amna._id,
      originalFileName: 'WhatsApp_Notice_Chat.png',
      storedFileName: 'demo-whatsapp-chat.png',
      fileUrl: '/uploads/documents/demo-whatsapp-chat.png',
      mimeType: 'image/png',
      fileType: 'image',
      fileSizeBytes: 122800,
      documentCategory: 'whatsapp_screenshot',
      extractedText: '31 Oct 2026: I am giving 30 days notice and vacating on 30 Nov 2026. 5 Dec 2026: Please refund PKR 90,000 deposit.',
      ocrMethod: 'gemini_vision',
      extractedFacts: {
        summary: 'Shows 30-day notice on 31 Oct 2026 and follow-up refund request on 5 Dec 2026.',
        dates: ['2026-10-31', '2026-12-05'],
        names: ['Amna Raza (Demo)', 'Tariq Mahmood (Demo Landlord)'],
        amounts: ['PKR 90,000'],
        keyTerms: ['30-day notice', 'Deposit follow-up'],
        relevantStatements: ['Landlord acknowledged receipt of keys on 30 Nov 2026.'],
        inconsistencies: ['Verbal deduction claim of PKR 15,000 has no supporting invoice.'],
        sourceReferences: ['Screenshot Lines 3-8'],
      },
      processingStatus: 'analysis_complete',
      userConfirmed: false,
      aiMode: 'gemini',
      analyzedAt: now,
    },
    {
      caseId: paymentCase._id,
      userId: bilal._id,
      originalFileName: 'Invoice_INV_204.pdf',
      storedFileName: 'demo-invoice-204.pdf',
      fileUrl: '/uploads/documents/demo-invoice-204.pdf',
      mimeType: 'application/pdf',
      fileType: 'pdf',
      fileSizeBytes: 74200,
      documentCategory: 'payment_receipt',
      extractedText: 'Invoice INV-204 dated 15 Aug 2026. Total PKR 245,000. Received PKR 95,000. Balance PKR 150,000.',
      ocrMethod: 'pdf_text',
      extractedFacts: {
        summary: 'Wholesale invoice confirming PKR 150,000 overdue balance.',
        dates: ['2026-08-15', '2026-09-10'],
        names: ['Bilal Traders (Demo)', 'Horizon Mart (Demo Buyer)'],
        amounts: ['PKR 245,000', 'PKR 95,000', 'PKR 150,000'],
        keyTerms: ['Net 30 payment terms'],
        relevantStatements: ['Balance due: PKR 150,000'],
        inconsistencies: [],
        sourceReferences: ['Totals Section, Page 1'],
      },
      processingStatus: 'analysis_complete',
      userConfirmed: true,
      aiMode: 'gemini',
      analyzedAt: now,
    },
    {
      caseId: empCase._id,
      userId: amna._id,
      originalFileName: 'Offer_Letter_Sample.pdf',
      storedFileName: 'demo-offer-letter.pdf',
      fileUrl: '/uploads/documents/demo-offer-letter.pdf',
      mimeType: 'application/pdf',
      fileType: 'pdf',
      fileSizeBytes: 110500,
      documentCategory: 'employment_record',
      extractedText: 'Offer letter: Monthly gross salary PKR 60,000. Notice period 30 days.',
      ocrMethod: 'pdf_text',
      extractedFacts: {
        summary: 'Employment offer letter confirming PKR 60,000/month salary and 30-day notice.',
        dates: ['2025-12-10'],
        names: ['Amna Raza (Demo)', 'PixelCraft Studio (Demo Employer)'],
        amounts: ['PKR 60,000/month'],
        keyTerms: ['30-day notice period'],
        relevantStatements: ['Final settlement processed within 15 days of clearance.'],
        inconsistencies: [],
        sourceReferences: ['Section 3, Page 1'],
      },
      processingStatus: 'needs_review',
      userConfirmed: false,
      aiMode: 'gemini',
      analyzedAt: now,
    },
    {
      caseId: contractCase._id,
      userId: bilal._id,
      originalFileName: 'Maintenance_Agreement_2026.pdf',
      storedFileName: 'demo-maintenance-contract.pdf',
      fileUrl: '/uploads/documents/demo-maintenance-contract.pdf',
      mimeType: 'application/pdf',
      fileType: 'pdf',
      fileSizeBytes: 215000,
      documentCategory: 'contract',
      extractedText: '6-month maintenance contract for PKR 180,000 paid upfront. Prorated refund clause upon termination.',
      ocrMethod: 'pdf_text',
      extractedFacts: {
        summary: '6-month software maintenance contract with upfront PKR 180,000 fee and termination clause.',
        dates: ['2026-06-01'],
        names: ['Bilal Traders (Demo)', 'Apex Soft (Demo Vendor)'],
        amounts: ['PKR 180,000'],
        keyTerms: ['Monthly SLA deliverables', 'Prorated refund for unrendered months'],
        relevantStatements: ['Either party may terminate with 14 days written notice.'],
        inconsistencies: [],
        sourceReferences: ['Clause 7, Page 3'],
      },
      processingStatus: 'analysis_complete',
      userConfirmed: true,
      aiMode: 'gemini',
      analyzedAt: now,
    },
  ]);

  // 4. Facts
  await Fact.create([
    {
      caseId: rentalCase._id,
      userId: amna._id,
      description: 'Refundable security deposit of PKR 90,000 was stipulated in Clause 4 of the tenancy agreement.',
      factType: 'document_fact',
      sourceReferences: ['Sample_Rental_Agreement_Lahore.pdf (Clause 4, Page 2)'],
      documentId: docAgreement._id,
      verificationStatus: 'supported',
    },
    {
      caseId: rentalCase._id,
      userId: amna._id,
      description: 'PKR 90,000 was transferred via bank on 1 Jan 2026 (Ref DEMO-TXN-7781).',
      factType: 'document_fact',
      sourceReferences: ['Deposit_Transfer_Receipt.jpg'],
      documentId: docReceipt._id,
      verificationStatus: 'supported',
    },
    {
      caseId: rentalCase._id,
      userId: amna._id,
      description: 'Landlord verbally mentioned a PKR 15,000 paint deduction without an itemized bill.',
      factType: 'user_statement',
      sourceReferences: ['User intake statement'],
      verificationStatus: 'conflicting',
    },
    {
      caseId: paymentCase._id,
      userId: bilal._id,
      description: 'Outstanding invoice balance equals PKR 150,000 after PKR 95,000 partial payment.',
      factType: 'document_fact',
      sourceReferences: ['Invoice_INV_204.pdf'],
      documentId: docInvoice._id,
      verificationStatus: 'supported',
    },
    {
      caseId: empCase._id,
      userId: amna._id,
      description: 'Offer letter lists monthly gross compensation of PKR 60,000 with 30-day notice.',
      factType: 'document_fact',
      sourceReferences: ['Offer_Letter_Sample.pdf'],
      documentId: docOffer._id,
      verificationStatus: 'needs_verification',
    },
    {
      caseId: contractCase._id,
      userId: bilal._id,
      description: 'Advance of PKR 180,000 covered 6 months; 4 months remain undelivered.',
      factType: 'document_fact',
      sourceReferences: ['Maintenance_Agreement_2026.pdf'],
      documentId: docContract._id,
      verificationStatus: 'supported',
    },
  ]);

  // 5. Timeline Events
  await TimelineEvent.create([
    {
      caseId: rentalCase._id,
      userId: amna._id,
      eventDate: '2026-01-01',
      sortTimestamp: Date.parse('2026-01-01'),
      title: 'Tenancy agreement signed & deposit paid',
      description: 'PKR 90,000 refundable security deposit transferred to landlord.',
      sourceReferences: ['Sample_Rental_Agreement_Lahore.pdf', 'Deposit_Transfer_Receipt.jpg'],
      sourceType: 'document',
      verificationStatus: 'supported',
    },
    {
      caseId: rentalCase._id,
      userId: amna._id,
      eventDate: '2026-10-31',
      sortTimestamp: Date.parse('2026-10-31'),
      title: '30-day move-out notice sent',
      description: 'Tenant notified landlord via WhatsApp of planned departure on 30 Nov 2026.',
      sourceReferences: ['WhatsApp_Notice_Chat.png'],
      sourceType: 'document',
      verificationStatus: 'supported',
    },
    {
      caseId: rentalCase._id,
      userId: amna._id,
      eventDate: '2026-11-30',
      sortTimestamp: Date.parse('2026-11-30'),
      title: 'Apartment vacated & keys handed over',
      description: 'Vacant possession completed; deposit refund due within 15 days per lease.',
      sourceReferences: ['WhatsApp_Notice_Chat.png'],
      sourceType: 'document',
      verificationStatus: 'supported',
    },
    {
      caseId: rentalCase._id,
      userId: amna._id,
      eventDate: '2026-12-05',
      sortTimestamp: Date.parse('2026-12-05'),
      title: 'Written refund follow-up sent',
      description: 'Tenant requested full PKR 90,000 transfer within 7 days.',
      sourceReferences: ['WhatsApp_Notice_Chat.png'],
      sourceType: 'user_statement',
      verificationStatus: 'needs_verification',
    },
    {
      caseId: paymentCase._id,
      userId: bilal._id,
      eventDate: '2026-08-15',
      sortTimestamp: Date.parse('2026-08-15'),
      title: 'Invoice #INV-204 issued',
      description: 'PKR 245,000 billed on Net 30 terms.',
      sourceReferences: ['Invoice_INV_204.pdf'],
      sourceType: 'document',
      verificationStatus: 'supported',
    },
    {
      caseId: paymentCase._id,
      userId: bilal._id,
      eventDate: '2026-09-10',
      sortTimestamp: Date.parse('2026-09-10'),
      title: 'Partial payment received',
      description: 'Buyer paid PKR 95,000 leaving PKR 150,000 pending.',
      sourceReferences: ['Invoice_INV_204.pdf'],
      sourceType: 'document',
      verificationStatus: 'supported',
    },
  ]);

  // 6. Evidence Links
  await Evidence.create([
    {
      caseId: rentalCase._id,
      userId: amna._id,
      documentId: docAgreement._id,
      documentLabel: 'Sample_Rental_Agreement_Lahore.pdf',
      claimText: 'Security deposit of PKR 90,000 is refundable upon handover.',
      description: 'Clause 4 establishes refund duty within 15 days of move-out.',
      sourceReference: 'Clause 4, Page 2',
      relevance: 'primary',
      verificationStatus: 'supported',
    },
    {
      caseId: rentalCase._id,
      userId: amna._id,
      documentId: docReceipt._id,
      documentLabel: 'Deposit_Transfer_Receipt.jpg',
      claimText: 'Tenant actually paid PKR 90,000 to landlord.',
      description: 'Bank transfer receipt DEMO-TXN-7781 proves funds left tenant account.',
      sourceReference: 'Receipt Header',
      relevance: 'primary',
      verificationStatus: 'supported',
    },
    {
      caseId: rentalCase._id,
      userId: amna._id,
      documentId: docChat._id,
      documentLabel: 'WhatsApp_Notice_Chat.png',
      claimText: 'Proper 30-day notice was given prior to vacating.',
      description: 'Timestamped message sent 31 Oct 2026 before 30 Nov move-out.',
      sourceReference: 'Lines 3-8',
      relevance: 'supporting',
      verificationStatus: 'supported',
    },
    {
      caseId: paymentCase._id,
      userId: bilal._id,
      documentId: docInvoice._id,
      documentLabel: 'Invoice_INV_204.pdf',
      claimText: 'Balance of PKR 150,000 remains unpaid.',
      description: 'Invoice shows total PKR 245,000 less PKR 95,000 partial payment.',
      sourceReference: 'Totals Section',
      relevance: 'primary',
      verificationStatus: 'supported',
    },
    {
      caseId: contractCase._id,
      userId: bilal._id,
      documentId: docContract._id,
      documentLabel: 'Maintenance_Agreement_2026.pdf',
      claimText: 'Prorated refund applies when services cease early.',
      description: 'Clause 7 governs termination notice and undelivered portion.',
      sourceReference: 'Clause 7, Page 3',
      relevance: 'primary',
      verificationStatus: 'supported',
    },
  ]);

  // 7. Agent Task Audit Records
  const runId = 'demo-run-rental-001';
  await AgentTask.create([
    {
      caseId: rentalCase._id,
      runId,
      agentType: 'case_reconstruction_agent',
      input: { documentCount: 3 },
      output: { eventsBuilt: 4 },
      toolsInvoked: ['timeline_builder'],
      status: 'completed',
      attempts: 1,
      aiMode: 'gemini',
      completedAt: now,
    },
    {
      caseId: rentalCase._id,
      runId,
      agentType: 'evidence_mapping_agent',
      input: { claimCount: 3 },
      output: { mappedEvidence: 3 },
      toolsInvoked: ['claim_document_matcher'],
      status: 'completed',
      attempts: 1,
      aiMode: 'gemini',
      completedAt: now,
    },
    {
      caseId: rentalCase._id,
      runId,
      agentType: 'legal_research_agent',
      input: { category: 'rental' },
      output: { sourcesRetrieved: 3 },
      toolsInvoked: ['pakistan_legal_rag'],
      status: 'completed',
      attempts: 1,
      aiMode: 'gemini',
      completedAt: now,
    },
    {
      caseId: rentalCase._id,
      runId,
      agentType: 'validation_agent',
      input: { checks: ['citations', 'conflicts', 'missing_info'] },
      output: { validationStatus: 'passed_with_warnings' },
      toolsInvoked: ['unsupported_claim_checker'],
      status: 'completed',
      attempts: 1,
      aiMode: 'gemini',
      completedAt: now,
    },
  ]);

  // 8. Sample Report Metadata
  await Report.create([
    {
      caseId: contractCase._id,
      userId: bilal._id,
      title: 'Lexora Case Brief — Software Maintenance Contract (Demo)',
      storedFileName: 'demo-maintenance-report.pdf',
      reportUrl: '/uploads/reports/demo-maintenance-report.pdf',
      content: {
        summary: 'Sample pre-generated report metadata for demonstration.',
        evidenceCount: 1,
      },
      validationStatus: 'passed_with_warnings',
      validationNotes: ['Demo seed report record — regenerate in app to render a fresh PDF file.'],
      generatedAt: now,
    },
  ]);

  // 9. Lawyer Reviews (Demo service clearly labeled)
  await LawyerReview.create([
    {
      caseId: rentalCase._id,
      userId: amna._id,
      lawyerId: lawyerDemo._id,
      serviceType: 'written_review',
      sampleFeePkr: 3500,
      status: 'pending_assignment',
      selectedDocuments: [docAgreement._id, docReceipt._id],
      includeCaseSummary: true,
      includeReport: true,
      consent: true,
      userNotes: 'Please review Clause 4 regarding deposit return deadline.',
      isDemoService: true,
    },
    {
      caseId: contractCase._id,
      userId: bilal._id,
      lawyerId: lawyerDemo._id,
      serviceType: 'written_review',
      sampleFeePkr: 3500,
      status: 'in_review',
      selectedDocuments: [docContract._id],
      includeCaseSummary: true,
      includeReport: true,
      consent: true,
      userNotes: 'Check prorated refund language under Clause 7.',
      isDemoService: true,
    },
  ]);

  // 10. Payments (EasyPaisa / JazzCash sample verification states)
  await Payment.create([
    {
      userId: bilal._id,
      caseId: contractCase._id,
      serviceType: 'premium_plan',
      planLabel: 'Premium preparation',
      amount: 1499,
      currency: 'PKR',
      paymentMethod: 'easypaisa',
      transactionId: 'DEMO-EP-884422',
      senderNumber: '0345-0000202',
      status: 'approved',
      adminNote: 'Seeded demo approved transaction.',
      isSandbox: true,
      providerReference: 'LEX-DEMO-PAY-001',
    },
    {
      userId: amna._id,
      caseId: rentalCase._id,
      serviceType: 'extra_documents',
      planLabel: 'Extra document analysis',
      amount: 499,
      currency: 'PKR',
      paymentMethod: 'jazzcash',
      transactionId: 'DEMO-JC-551199',
      senderNumber: '0300-0000101',
      status: 'pending_verification',
      adminNote: 'Awaiting manual admin check in Admin Console.',
      isSandbox: true,
      providerReference: 'LEX-DEMO-PAY-002',
    },
    {
      userId: amna._id,
      caseId: rentalCase._id,
      serviceType: 'lawyer_review',
      planLabel: 'Lawyer review',
      amount: 3500,
      currency: 'PKR',
      paymentMethod: 'easypaisa',
      transactionId: 'DEMO-EP-000000',
      senderNumber: '0300-0000101',
      status: 'rejected',
      adminNote: 'Screenshot missing transaction timestamp (demo rejected example).',
      isSandbox: true,
      providerReference: 'LEX-DEMO-PAY-003',
    },
  ]);

  // 11. Notifications
  await Notification.create([
    {
      userId: amna._id,
      caseId: rentalCase._id,
      title: 'Document analysis completed',
      body: 'Sample_Rental_Agreement_Lahore.pdf has been analyzed with 2 key dates extracted.',
      category: 'document',
      read: false,
    },
    {
      userId: amna._id,
      caseId: rentalCase._id,
      title: 'Missing evidence suggested',
      body: 'Upload move-out condition photos to strengthen your security deposit claim.',
      category: 'missing',
      read: false,
    },
    {
      userId: bilal._id,
      caseId: contractCase._id,
      title: 'Case brief ready',
      body: 'Your software maintenance contract brief is ready to download or share.',
      category: 'report',
      read: true,
    },
    {
      userId: amna._id,
      caseId: rentalCase._id,
      title: 'Payment pending verification',
      body: 'JazzCash proof DEMO-JC-551199 (PKR 499) is queued for admin review.',
      category: 'billing',
      read: false,
    },
  ]);

  const counts = await Promise.all([
    LegalSource.countDocuments(),
    User.countDocuments({ isDemoAccount: true }),
    Case.countDocuments({ userId: { $in: [amna._id, bilal._id, lawyerDemo._id] } }),
    Document.countDocuments({ userId: { $in: [amna._id, bilal._id] } }),
    Fact.countDocuments({ userId: { $in: [amna._id, bilal._id] } }),
    TimelineEvent.countDocuments({ userId: { $in: [amna._id, bilal._id] } }),
    Evidence.countDocuments({ userId: { $in: [amna._id, bilal._id] } }),
    AgentTask.countDocuments({ runId }),
    Report.countDocuments({ userId: { $in: [amna._id, bilal._id] } }),
    LawyerReview.countDocuments({ userId: { $in: [amna._id, bilal._id] } }),
    Payment.countDocuments({ userId: { $in: [amna._id, bilal._id] } }),
    Notification.countDocuments({ userId: { $in: [amna._id, bilal._id] } }),
  ]);

  const labels = [
    'LegalSources (total)',
    'Users (demo)',
    'Cases (demo)',
    'Documents (demo)',
    'Facts (demo)',
    'TimelineEvents (demo)',
    'Evidence (demo)',
    'AgentTasks (demo)',
    'Reports (demo)',
    'LawyerReviews (demo)',
    'Payments (demo)',
    'Notifications (demo)',
  ];

  console.log('\n[Seed] SUCCESS — Demo dataset populated:');
  labels.forEach((lbl, i) => console.log(`  - ${lbl}: ${counts[i]}`));
  console.log('\nDemo Login Credentials:');
  console.log('  - amna.demo@lexora.demo   (Individual / Free 10-day plan)');
  console.log('  - bilal.demo@lexora.demo  (Small Business / Premium plan)');
  console.log('  - counsel.demo@lexora.demo (Demo Lawyer role)');
  console.log(`  - Password: ${DEMO_PASSWORD}`);

  await mongoose.disconnect();
}

seed().catch(async (err) => {
  console.error('[Seed] FAILED:', err.message);
  try {
    await mongoose.disconnect();
  } catch {}
  process.exit(1);
});
