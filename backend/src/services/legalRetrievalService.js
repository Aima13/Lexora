const mongoose = require('mongoose');
const LegalSource = require('../models/LegalSource');
const { PAKISTAN_LEGAL_SOURCES } = require('../knowledge/pakistanLegalSources');

async function seedLegalSources() {
  for (const src of PAKISTAN_LEGAL_SOURCES) {
    await LegalSource.findOneAndUpdate(
      { sourceKey: src.sourceKey },
      { $set: src },
      { upsert: true, new: true }
    );
  }
}

/**
 * Simple, deterministic indexed passage retrieval over curated LegalSource entries.
 * Never fabricates citations or section numbers.
 */
async function retrieveRelevantLegalSources({ category, queryText, maxResults = 3 }) {
  let pool = [];
  if (mongoose.connection.readyState === 1) {
    try {
      pool = await LegalSource.find({}).lean();
    } catch {
      pool = [];
    }
  }
  if (!pool.length) {
    pool = PAKISTAN_LEGAL_SOURCES;
  }

  const normalizedQuery = `${category || ''} ${queryText || ''}`.toLowerCase();
  const tokens = normalizedQuery
    .split(/[^a-z0-9]+/)
    .filter((t) => t.length >= 3);

  const scored = pool.map((src) => {
    let score = 0;
    if (src.category === category) score += 6;
    if (src.category === 'general') score += 1;

    const haystack = `${src.title} ${src.excerpt} ${(src.keywords || []).join(' ')}`.toLowerCase();
    for (const kw of src.keywords || []) {
      if (normalizedQuery.includes(kw.toLowerCase())) {
        score += 3;
      }
    }
    for (const t of tokens) {
      if (haystack.includes(t)) score += 0.5;
    }

    return { src, score };
  });

  const top = scored
    .filter((item) => item.score >= 3)
    .sort((a, b) => b.score - a.score)
    .slice(0, maxResults)
    .map(({ src }) => ({
      title: src.title,
      reference: src.reference,
      jurisdiction: src.jurisdiction,
      excerpt: src.excerpt,
      verificationNote: src.verificationNote,
    }));

  if (!top.length) {
    return {
      status: 'pending_verification',
      summary:
        'No closely matching verified source was found in the current Lexora knowledge base. This legal issue requires verification by a qualified lawyer.',
      sources: [],
    };
  }

  return {
    status: 'pending_verification',
    summary:
      'Relevant Pakistani statutory framework overviews were retrieved from Lexora’s curated knowledge base. Exact section numbers, provincial applicability, and filing deadlines are pending verification by a qualified lawyer.',
    sources: top,
  };
}

module.exports = { seedLegalSources, retrieveRelevantLegalSources };
