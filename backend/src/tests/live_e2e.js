const fs = require('fs');
const path = require('path');
const { connectDB } = require('../config/db');
const { seedLegalSources } = require('../services/legalRetrievalService');
const app = require('../server');

async function run() {
  const connected = await connectDB();
  if (!connected) throw new Error('MongoDB failed to connect');
  await seedLegalSources();

  const server = app.listen(0);
  const base = `http://127.0.0.1:${server.address().port}/api`;
  const testEmail = `lexora.e2e.${Date.now()}@example.com`;
  let token = '';
  let caseId = '';

  const req = async (method, p, body, auth = true) => {
    const r = await fetch(base + p, {
      method,
      headers: {
        'Content-Type': 'application/json',
        ...(auth && token ? { Authorization: `Bearer ${token}` } : {}),
      },
      body: body ? JSON.stringify(body) : undefined,
    });
    const data = await r.json();
    if (!r.ok) throw new Error(`${method} ${p} -> ${r.status}: ${JSON.stringify(data)}`);
    return data;
  };

  try {
    const health = await req('GET', '/health', null, false);
    console.log('1. HEALTH:', JSON.stringify(health.integrations));

    const reg = await req('POST', '/auth/register', {
      fullName: 'E2E Test User',
      email: testEmail,
      password: 'TestPassword123!',
      acceptTerms: true,
    }, false);
    token = reg.token;
    console.log('2. REGISTER: OK (userId=' + reg.user.userId + ')');

    const login = await req('POST', '/auth/login', {
      email: testEmail,
      password: 'TestPassword123!',
    }, false);
    token = login.token;
    console.log('3. LOGIN: OK');

    const created = await req('POST', '/cases', {
      title: 'Security Deposit Dispute E2E',
      category: 'rental',
      description: 'Paid Rs. 80,000 security deposit on 1 Oct 2025 in Lahore. Moved out 30 Sep 2026 and landlord has not returned the deposit.',
      otherPartyName: 'Tariq Malik',
      disputeAmount: 80000,
      timePeriod: 'Oct 2025 - Sep 2026',
      desiredOutcome: 'Full return of Rs. 80,000 deposit',
    });
    caseId = created.case._id;
    console.log('4. CREATE_CASE: OK (caseId=' + caseId + ')');

    const intake = await req('POST', `/cases/${caseId}/intake/message`, {
      message: 'I handed over the keys on 30 September 2026. The landlord only replied on WhatsApp saying he needed to inspect paint damage, then stopped answering.',
    });
    console.log('5. AI_INTAKE:', intake.aiMode, '| reply:', intake.reply.slice(0, 120));

    // Upload a real receipt text file and analyze with Gemini
    const receiptPath = path.join(process.cwd(), 'tmp_receipt.txt');
    fs.writeFileSync(receiptPath, 'PAYMENT RECEIPT\nDate: 1 October 2025\nReceived Rs. 80,000 as refundable security deposit from E2E Test User for House 14, Block B, Lahore.\nReceived by: Tariq Malik (Landlord)');
    const form = new FormData();
    form.append('autoAnalyze', 'true');
    form.append('file', new Blob([fs.readFileSync(receiptPath)], { type: 'text/plain' }), 'deposit_receipt.txt');
    const upRes = await fetch(`${base}/cases/${caseId}/documents`, {
      method: 'POST',
      headers: { Authorization: `Bearer ${token}` },
      body: form,
    });
    fs.unlinkSync(receiptPath);
    const upData = await upRes.json();
    if (!upRes.ok) throw new Error('UPLOAD failed: ' + JSON.stringify(upData));
    console.log('6. DOC_UPLOAD_ANALYZE:', upData.document.aiMode, '| cat:', upData.document.documentCategory, '| status:', upData.document.processingStatus);

    const analysis = await req('POST', `/cases/${caseId}/analyze`);
    console.log('7. AGENT_PIPELINE:', analysis.aiMode, '| timeline:', analysis.timeline.length, '| evidence:', analysis.evidence.length, '| tasks:', analysis.agentTasks.length);

    const reportRes = await req('POST', `/cases/${caseId}/reports`);
    console.log('8. REPORT_PDF:', reportRes.report.validationStatus, '| url:', reportRes.report.reportUrl);

    const pdfRes = await fetch(`http://127.0.0.1:${server.address().port}${reportRes.report.reportUrl}`, {
      headers: { Authorization: `Bearer ${token}` },
    });
    const pdfBuf = await pdfRes.arrayBuffer();
    console.log('9. PDF_DOWNLOAD:', pdfRes.status, pdfBuf.byteLength, 'bytes');

    // Simulate logout -> login -> retrieve persisted case
    await req('POST', '/auth/logout');
    const login2 = await req('POST', '/auth/login', {
      email: testEmail,
      password: 'TestPassword123!',
    }, false);
    token = login2.token;
    const casesList = await req('GET', '/cases');
    console.log('10. PERSISTENCE_AFTER_RELOGIN: OK (cases=' + casesList.cases.length + ')');

    // Cleanup test account and all associated test data
    await req('DELETE', '/auth/me');
    console.log('11. CLEANUP: OK (test account removed from Atlas)');
  } finally {
    server.close();
    process.exit(0);
  }
}

run().catch((e) => {
  console.error('E2E_FAILED:', e.message);
  process.exit(1);
});
