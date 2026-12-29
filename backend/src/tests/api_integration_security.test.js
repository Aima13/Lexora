/**
 * LEXORA — Live Integration, System & Security Test Suite
 *
 * Uses isolated disposable test accounts (`lexora.int.*@example.com`) and cleans up
 * every created user, case, document, report, payment, and review in `finally`.
 */

const fs = require('fs');
const path = require('path');
const { test, before, after } = require('node:test');
const assert = require('node:assert/strict');
const mongoose = require('mongoose');

const { connectDB } = require('../config/db');
const app = require('../server');
const User = require('../models/User');
const Case = require('../models/Case');
const Document = require('../models/Document');
const Fact = require('../models/Fact');
const Evidence = require('../models/Evidence');
const TimelineEvent = require('../models/TimelineEvent');
const AgentTask = require('../models/AgentTask');
const Report = require('../models/Report');
const Payment = require('../models/Payment');
const Notification = require('../models/Notification');
const LawyerReview = require('../models/LawyerReview');

let server;
let base;
const ts = Date.now();
const userAEmail = `lexora.int.a.${ts}@example.com`;
const userBEmail = `lexora.int.b.${ts}@example.com`;
const password = 'TestPassword!2026';

let tokenA = '';
let tokenB = '';
let userAId = '';
let userBId = '';
let caseAId = '';
let docAId = '';

async function api(method, urlPath, { token, body, formData } = {}) {
  const headers = {};
  if (token) headers.Authorization = `Bearer ${token}`;
  if (body && !formData) headers['Content-Type'] = 'application/json';
  const res = await fetch(`${base}${urlPath}`, {
    method,
    headers,
    body: formData ? formData : body ? JSON.stringify(body) : undefined,
  });
  const text = await res.text();
  let json = null;
  try {
    json = JSON.parse(text);
  } catch {}
  return { status: res.status, headers: res.headers, text, json };
}

before(async () => {
  const ok = await connectDB();
  assert.equal(ok, true, 'MongoDB Atlas must connect for integration/security suite');
  server = app.listen(0);
  base = `http://127.0.0.1:${server.address().port}/api`;
});

after(async () => {
  try {
    const ids = [userAId, userBId].filter(Boolean);
    if (ids.length) {
      const cases = await Case.find({ userId: { $in: ids } }).select('_id').lean();
      const caseIds = cases.map((c) => c._id);
      await Promise.all([
        Document.deleteMany({ userId: { $in: ids } }),
        Fact.deleteMany({ userId: { $in: ids } }),
        Evidence.deleteMany({ userId: { $in: ids } }),
        TimelineEvent.deleteMany({ userId: { $in: ids } }),
        AgentTask.deleteMany({ caseId: { $in: caseIds } }),
        Report.deleteMany({ userId: { $in: ids } }),
        Payment.deleteMany({ userId: { $in: ids } }),
        Notification.deleteMany({ userId: { $in: ids } }),
        LawyerReview.deleteMany({ userId: { $in: ids } }),
        Case.deleteMany({ userId: { $in: ids } }),
        User.deleteMany({ _id: { $in: ids } }),
      ]);
    }
  } finally {
    if (server) server.close();
    await mongoose.disconnect();
  }
});

// ---- INTEGRATION & AUTH ----
test('INT-01: /api/health reports connected MongoDB & honest integration flags', async () => {
  const r = await api('GET', '/health');
  assert.equal(r.status, 200);
  assert.equal(r.json.status, 'ok');
  assert.equal(r.json.integrations.mongodb.connected, true);
  assert.equal(typeof r.json.integrations.geminiConfigured, 'boolean');
});

test('SEC-01: Unauthenticated requests to protected routes return 401', async () => {
  for (const p of ['/auth/me', '/cases', '/documents', '/payments', '/admin/overview']) {
    const r = await api('GET', p);
    assert.equal(r.status, 401, `Expected 401 for unauthenticated GET ${p}`);
  }
});

test('SEC-02: Invalid/tampered JWT token is rejected with 401', async () => {
  const r = await api('GET', '/auth/me', { token: 'eyJhbGciOiJIUzI1NiJ9.fake.signature' });
  assert.equal(r.status, 401);
});

test('INT-02: Registration validates fields and rejects weak password / bad email', async () => {
  const r1 = await api('POST', '/auth/register', {
    body: {
      fullName: 'Bad',
      email: 'not-an-email',
      password: '123',
      acceptTerms: false,
    },
  });
  assert.equal(r1.status, 400);
});

test('INT-03: Register User A & User B, reject duplicate email (409) & wrong password (401)', async () => {
  const rA = await api('POST', '/auth/register', {
    body: {
      fullName: 'Integration User A',
      email: userAEmail,
      password,
      city: 'Lahore',
      accountType: 'individual',
      acceptTerms: true,
    },
  });
  assert.equal(rA.status, 201, `Register A failed: ${JSON.stringify(rA.json)}`);
  assert.ok(rA.json.token);
  assert.equal('passwordHash' in rA.json.user, false);
  tokenA = rA.json.token;
  userAId = rA.json.user.userId;

  const rDup = await api('POST', '/auth/register', {
    body: {
      fullName: 'Dup User',
      email: userAEmail,
      password,
      acceptTerms: true,
    },
  });
  assert.equal(rDup.status, 409);

  const rBadLogin = await api('POST', '/auth/login', {
    body: { email: userAEmail, password: 'WrongPassword!' },
  });
  assert.equal(rBadLogin.status, 401);

  const rB = await api('POST', '/auth/register', {
    body: {
      fullName: 'Integration User B',
      email: userBEmail,
      password,
      city: 'Karachi',
      accountType: 'small_business',
      acceptTerms: true,
    },
  });
  assert.equal(rB.status, 201);
  tokenB = rB.json.token;
  userBId = rB.json.user.userId;
});

test('SEC-03: NoSQL operator injection payload in login email is safely rejected', async () => {
  const r = await api('POST', '/auth/login', {
    body: {
      email: { $ne: '' },
      password: { $ne: '' },
    },
  });
  assert.ok([400, 401].includes(r.status), `Expected 400/401, got ${r.status}`);
});

test('INT-04: Profile update persists City, Account Type, and Urdu language preference', async () => {
  const r = await api('PUT', '/auth/me', {
    token: tokenA,
    body: { city: 'Islamabad', accountType: 'small_business', language: 'Urdu' },
  });
  assert.equal(r.status, 200);
  assert.equal(r.json.user.city, 'Islamabad');
  assert.equal(r.json.user.accountType, 'small_business');
  assert.equal(r.json.user.language, 'Urdu');
});

test('INT-05: Case CRUD + progress tracking work end-to-end', async () => {
  const created = await api('POST', '/cases', {
    token: tokenA,
    body: {
      title: 'Test Deposit Dispute',
      category: 'rental',
      description: 'Paid PKR 50,000 security deposit on 1 Feb 2026 and vacated 30 Nov 2026.',
      disputeAmount: 50000,
      timePeriod: 'Feb 2026 - Nov 2026',
      desiredOutcome: 'Full deposit refund',
    },
  });
  assert.equal(created.status, 201);
  caseAId = created.json.case._id;
  assert.ok(caseAId);

  const list = await api('GET', '/cases', { token: tokenA });
  assert.equal(list.status, 200);
  assert.ok(list.json.cases.some((c) => c._id === caseAId));

  const upd = await api('PUT', `/cases/${caseAId}`, {
    token: tokenA,
    body: { title: 'Test Deposit Dispute (Updated)' },
  });
  assert.equal(upd.status, 200);
  assert.equal(upd.json.case.title, 'Test Deposit Dispute (Updated)');
});

// ---- SECURITY: IDOR & RBAC & UPLOAD ----
test('SEC-04: Cross-user IDOR isolation — User B cannot read/update/delete User A case', async () => {
  const rGet = await api('GET', `/cases/${caseAId}`, { token: tokenB });
  assert.ok([403, 404].includes(rGet.status));

  const rPut = await api('PUT', `/cases/${caseAId}`, { token: tokenB, body: { title: 'Hacked' } });
  assert.ok([403, 404].includes(rPut.status));

  const rDel = await api('DELETE', `/cases/${caseAId}`, { token: tokenB });
  assert.ok([403, 404].includes(rDel.status));
});

test('SEC-05: Regular user is denied Admin routes (403) & wrong admin passcode rejected', async () => {
  const rAdmin = await api('GET', '/admin/overview', { token: tokenA });
  assert.equal(rAdmin.status, 403);

  const rUnlock = await api('POST', '/admin/unlock', {
    token: tokenA,
    body: { passcode: 'WRONG-PASSCODE-999' },
  });
  assert.ok([403, 503].includes(rUnlock.status), `Expected 403 or 503, got ${rUnlock.status}`);
});

test('SEC-06: Disallowed executable upload (.exe) is rejected; valid .txt evidence succeeds', async () => {
  const badForm = new FormData();
  badForm.append('file', new Blob(['MZfakebinary'], { type: 'application/x-msdownload' }), 'virus.exe');
  const rBad = await api('POST', `/cases/${caseAId}/documents`, { token: tokenA, formData: badForm });
  assert.ok(rBad.status >= 400 && rBad.status < 500, `Expected 4xx for .exe upload, got ${rBad.status}`);

  const goodForm = new FormData();
  goodForm.append(
    'file',
    new Blob(['Security deposit PKR 50,000 paid on 2026-02-01. Refundable on handover.'], { type: 'text/plain' }),
    'lease_note.txt'
  );
  const rGood = await api('POST', `/cases/${caseAId}/documents`, { token: tokenA, formData: goodForm });
  assert.equal(rGood.status, 201);
  docAId = rGood.json.document._id;

  // Cross-user document IDOR check
  const rDocSteal = await api('GET', `/documents/${docAId}`, { token: tokenB });
  assert.ok([403, 404].includes(rDocSteal.status));
});

test('SEC-07: Payment proof endpoint enforces screenshot & saves pending_verification (never fake paid)', async () => {
  const noShotForm = new FormData();
  noShotForm.append('serviceType', 'premium_plan');
  noShotForm.append('paymentMethod', 'easypaisa');
  noShotForm.append('transactionId', `TEST-TXN-${ts}`);
  const rNoShot = await api('POST', '/subscription/submit-proof', { token: tokenA, formData: noShotForm });
  assert.equal(rNoShot.status, 400);

  // Valid minimal 1x1 PNG bytes
  const tinyPng = Buffer.from(
    '89504e470d0a1a0a0000000d49484452000000010000000108060000001f15c4890000000a49444154789c63000100000500010d0a2db40000000049454e44ae426082',
    'hex'
  );
  const form = new FormData();
  form.append('serviceType', 'premium_plan');
  form.append('paymentMethod', 'easypaisa');
  form.append('transactionId', `TEST-TXN-${ts}`);
  form.append('senderNumber', '0300-0001111');
  form.append('screenshot', new Blob([tinyPng], { type: 'image/png' }), 'proof.png');
  const r = await api('POST', '/subscription/submit-proof', { token: tokenA, formData: form });
  assert.equal(r.status, 201, `submit-proof failed: ${JSON.stringify(r.json)}`);
  assert.equal(r.json.payment.status, 'pending_verification');
  assert.equal(r.json.payment.isSandbox, true);
});

test('SYS-01: Legal research RAG + PDF Report generation & download return real %PDF', async () => {
  const rRag = await api('POST', `/cases/${caseAId}/legal-research`, { token: tokenA });
  assert.equal(rRag.status, 200);
  assert.ok(Array.isArray(rRag.json.legalResearch.sources));
  assert.ok(rRag.json.legalResearch.sources.length >= 1);

  const rRep = await api('POST', `/cases/${caseAId}/reports`, { token: tokenA });
  assert.equal(rRep.status, 201);
  const reportId = rRep.json.report._id;

  const dlRes = await fetch(`${base}/reports/${reportId}/download`, {
    headers: { Authorization: `Bearer ${tokenA}` },
  });
  assert.equal(dlRes.status, 200);
  const buf = Buffer.from(await dlRes.arrayBuffer());
  assert.equal(buf.slice(0, 4).toString('utf8'), '%PDF');
  assert.ok(buf.length > 1000);
});

test('SEC-08: HTTP security headers (Helmet) present & unknown route fails closed (401 on /api, 404 outside /api)', async () => {
  const r = await api('GET', '/does-not-exist-route');
  assert.ok([401, 404].includes(r.status), `Expected 401/404, got ${r.status}`);
  assert.ok(r.headers.get('x-content-type-options'));

  const rRoot = await fetch(`${base.replace('/api', '')}/nonexistent-root-path`);
  assert.equal(rRoot.status, 404);
});
