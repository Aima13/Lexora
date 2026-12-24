const { test } = require('node:test');
const assert = require('node:assert/strict');
const { retrieveRelevantLegalSources } = require('../services/legalRetrievalService');
const { PAKISTAN_LEGAL_SOURCES } = require('../knowledge/pakistanLegalSources');
const { detectFileType } = require('../middleware/upload');

test('Legal sources never claim fabricated verification status', () => {
  assert.ok(PAKISTAN_LEGAL_SOURCES.length >= 5);
  for (const src of PAKISTAN_LEGAL_SOURCES) {
    assert.ok(src.title && src.excerpt && src.verificationNote);
    assert.equal(src.verificationStatus, 'general_guidance_verify_statute');
  }
});

test('Legal retrieval returns rental sources for Pakistan security deposit dispute', async () => {
  const res = await retrieveRelevantLegalSources({
    category: 'rental',
    queryText: 'landlord kept security deposit after move out in Lahore',
    maxResults: 3,
  });
  assert.equal(res.status, 'pending_verification');
  assert.ok(res.sources.length >= 1);
  assert.match(res.sources[0].title.toLowerCase(), /rent|contract/);
});

test('detectFileType classifies PDF, images, and text accurately', () => {
  assert.equal(detectFileType('application/pdf', 'lease.pdf'), 'pdf');
  assert.equal(detectFileType('image/jpeg', 'receipt.jpg'), 'image');
  assert.equal(detectFileType('image/png', 'whatsapp.png'), 'image');
  assert.equal(detectFileType('text/plain', 'notes.txt'), 'text');
  assert.equal(detectFileType('application/octet-stream', 'unknown.bin'), 'other');
});
