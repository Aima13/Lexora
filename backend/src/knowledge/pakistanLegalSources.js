/**
 * Curated Legal Information Knowledge Base (Pakistan)
 *
 * IMPORTANT ACCURACY POLICY:
 * - We do NOT invent section numbers, case citations, court procedures, or filing deadlines.
 * - Each entry identifies a real Pakistani statutory framework / general legal principle
 *   and explicitly states that exact applicability, sections, amendments, and deadlines
 *   must be verified against official provincial legislation or with a qualified lawyer.
 */

const PAKISTAN_LEGAL_SOURCES = [
  {
    sourceKey: 'pk_punjab_rent_framework',
    title: 'Punjab Rented Premises Act, 2009 (Framework Overview)',
    category: 'rental',
    jurisdiction: 'Pakistan — Punjab',
    reference: 'Provincial Tenancy Statute (exact provisions require verification)',
    excerpt:
      'In Punjab, landlord-tenant relationships and tenancy disputes (such as tenancy registration, written agreements, rent obligations, and security deposits) are governed by the Punjab Rented Premises Act, 2009. Exact rights, remedies, notice requirements, and Rent Tribunal procedures depend on the specific agreement terms and current amended provisions.',
    keywords: [
      'rental',
      'rent',
      'tenant',
      'landlord',
      'security deposit',
      'deposit',
      'lease',
      'tenancy',
      'vacate',
      'move out',
      'punjab',
      'lahore',
    ],
    verificationStatus: 'general_guidance_verify_statute',
    verificationNote:
      'Verify exact section numbers, registration status of the tenancy agreement, and Rent Tribunal jurisdiction with a qualified lawyer in Punjab.',
  },
  {
    sourceKey: 'pk_sindh_rent_framework',
    title: 'Sindh Rented Premises Ordinance, 1979 (Framework Overview)',
    category: 'rental',
    jurisdiction: 'Pakistan — Sindh',
    reference: 'Provincial Tenancy Statute (exact provisions require verification)',
    excerpt:
      'In Sindh, residential and commercial tenancy disputes fall under the Sindh Rented Premises Ordinance, 1979 (as amended). Disputes over rent, advance/security deposits, repairs, or eviction typically turn on the written tenancy agreement, payment proof, and written notices exchanged between landlord and tenant.',
    keywords: [
      'rental',
      'rent',
      'tenant',
      'landlord',
      'security deposit',
      'deposit',
      'sindh',
      'karachi',
      'eviction',
      'lease',
    ],
    verificationStatus: 'general_guidance_verify_statute',
    verificationNote:
      'Verify applicable Rent Controller procedures and exact statutory text for your city/district in Sindh with a qualified advocate.',
  },
  {
    sourceKey: 'pk_ict_rent_framework',
    title: 'Islamabad Rent Restriction Ordinance, 2001 (Framework Overview)',
    category: 'rental',
    jurisdiction: 'Pakistan — Islamabad Capital Territory',
    reference: 'ICT Tenancy Statute (exact provisions require verification)',
    excerpt:
      'Tenancy matters in Islamabad Capital Territory are generally governed by the Islamabad Rent Restriction Ordinance, 2001 (as amended). Maintaining the executed lease agreement, receipts for rent and security deposits, move-in/move-out condition records, and written communication helps establish facts before a lawyer or forum.',
    keywords: [
      'rental',
      'rent',
      'islamabad',
      'ict',
      'tenant',
      'landlord',
      'security deposit',
      'deposit',
    ],
    verificationStatus: 'general_guidance_verify_statute',
    verificationNote:
      'Exact provisions, amendments, and Rent Controller rules must be verified by a qualified lawyer practicing in Islamabad.',
  },
  {
    sourceKey: 'pk_contract_act_framework',
    title: 'Contract Act, 1872 (General Contract Principles)',
    category: 'contract',
    jurisdiction: 'Pakistan (Federal)',
    reference: 'General Statutory Framework (exact sections require verification)',
    excerpt:
      'Written and verifiable agreements in Pakistan are interpreted alongside the Contract Act, 1872. In contract and payment disputes, key evidentiary questions typically include whether an agreement existed, what obligations each party accepted, whether consideration/payment occurred, whether breach occurred, and what loss resulted.',
    keywords: [
      'contract',
      'agreement',
      'breach',
      'payment',
      'advance',
      'invoice',
      'deposit',
      'refund',
      'obligation',
      'terms',
      'written',
      'deduction',
    ],
    verificationStatus: 'general_guidance_verify_statute',
    verificationNote:
      'Exact section references, remedies, and damages calculations require review of the full contract and verification by a lawyer.',
  },
  {
    sourceKey: 'pk_payment_evidence_principle',
    title: 'Payment Dispute Documentation Principles (Pakistan)',
    category: 'payment',
    jurisdiction: 'Pakistan',
    reference: 'Case Preparation Guidance (not a statutory citation)',
    excerpt:
      'For unpaid invoices, withheld deposits, or disputed transfers, legal preparation generally depends on preserving contemporaneous proof: bank transfer receipts, IBFT/Raast confirmations, signed receipts, written invoices, agreed payment terms, and written demand messages requesting repayment.',
    keywords: [
      'payment',
      'receipt',
      'invoice',
      'unpaid',
      'transfer',
      'bank',
      'money',
      'owed',
      'refund',
      'deposit',
      'rs',
      'pkr',
      'amount',
      'salary',
    ],
    verificationStatus: 'general_guidance_verify_statute',
    verificationNote:
      'This is case-preparation guidance only. Limitation periods and appropriate recovery forums must be confirmed by a qualified advocate.',
  },
  {
    sourceKey: 'pk_electronic_evidence_overview',
    title: 'Qanun-e-Shahadat Order, 1984 (Electronic & Documentary Proof)',
    category: 'general',
    jurisdiction: 'Pakistan (Federal)',
    reference: 'Evidence Law Framework (exact admissibility rules require verification)',
    excerpt:
      'Screenshots, WhatsApp messages, emails, and digital photographs are often collected as supporting material in everyday disputes. Under Pakistan’s evidentiary framework, admissibility and weight of electronic records depend on authenticity, preservation of originals, metadata, and procedural requirements — do not alter or crop original messages.',
    keywords: [
      'whatsapp',
      'screenshot',
      'email',
      'photo',
      'photograph',
      'evidence',
      'proof',
      'message',
      'chat',
      'receipt',
      'document',
      'agreement',
    ],
    verificationStatus: 'general_guidance_verify_statute',
    verificationNote:
      'Confirm how electronic records should be authenticated and produced with a qualified lawyer before relying on them in formal proceedings.',
  },
  {
    sourceKey: 'pk_employment_framework',
    title: 'Employment & Unpaid Wages Disputes (Provincial Framework)',
    category: 'employment',
    jurisdiction: 'Pakistan (Provincial)',
    reference: 'General Framework Notice (verify applicable provincial law)',
    excerpt:
      'Employment disputes in Pakistan (including unpaid salary, termination, or final settlement claims) are largely governed by provincial laws depending on the province, nature of the employer, and employee classification. Offer letters, appointment letters, salary slips, bank statements, attendance logs, and termination emails form core preparation records.',
    keywords: [
      'employment',
      'salary',
      'wages',
      'employer',
      'employee',
      'job',
      'terminated',
      'termination',
      'resign',
      'settlement',
      'experience letter',
    ],
    verificationStatus: 'general_guidance_verify_statute',
    verificationNote:
      'Because labour and employment statutes vary significantly by province and worker category, confirm the exact forum and deadlines with a lawyer.',
  },
];

module.exports = { PAKISTAN_LEGAL_SOURCES };
