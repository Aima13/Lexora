/**
 * LEXORA — Real Performance & Reliability Benchmark
 *
 * Executes actual HTTP load against:
 *   1. Local Express + live MongoDB Atlas (ephemeral port, disposable user cleaned up)
 *   2. Live Railway HTTPS deployment (/api/health — read-only)
 *
 * Saves real measured JSON metrics to scratch/perf_results.json for the Testing Report.
 */

const fs = require('fs');
const path = require('path');
const { performance } = require('perf_hooks');
const mongoose = require('mongoose');

const { connectDB } = require('../config/db');
const app = require('../server');
const User = require('../models/User');
const Case = require('../models/Case');

const OUT_JSON = path.resolve(
  'C:/Users/aimab/.gemini/antigravity/brain/998408cd-bac1-41c3-9147-c5677985709e/scratch/perf_results.json'
);
const RAILWAY_HEALTH = 'https://lexora-production-20103897.up.railway.app/api/health';

function percentile(sorted, p) {
  if (!sorted.length) return 0;
  const idx = Math.min(sorted.length - 1, Math.ceil((p / 100) * sorted.length) - 1);
  return Number(sorted[idx].toFixed(1));
}

async function benchEndpoint({ label, url, method = 'GET', headers = {}, body, total, concurrency }) {
  const times = [];
  let okCount = 0;
  let errCount = 0;
  const started = performance.now();

  let cursor = 0;
  async function worker() {
    while (true) {
      const i = cursor++;
      if (i >= total) break;
      const t0 = performance.now();
      try {
        const res = await fetch(url, {
          method,
          headers,
          body: body ? JSON.stringify(body) : undefined,
        });
        await res.text();
        if (res.ok) okCount++;
        else errCount++;
      } catch {
        errCount++;
      }
      times.push(performance.now() - t0);
    }
  }

  await Promise.all(Array.from({ length: concurrency }, () => worker()));
  const wallMs = performance.now() - started;
  times.sort((a, b) => a - b);

  return {
    label,
    total,
    concurrency,
    okCount,
    errCount,
    successRatePct: Number(((okCount / total) * 100).toFixed(1)),
    minMs: Number((times[0] || 0).toFixed(1)),
    p50Ms: percentile(times, 50),
    p95Ms: percentile(times, 95),
    maxMs: Number((times[times.length - 1] || 0).toFixed(1)),
    avgMs: Number((times.reduce((a, b) => a + b, 0) / Math.max(1, times.length)).toFixed(1)),
    rps: Number(((total / wallMs) * 1000).toFixed(1)),
  };
}

async function run() {
  const ok = await connectDB();
  if (!ok) throw new Error('MongoDB connection failed');

  const server = app.listen(0);
  const base = `http://127.0.0.1:${server.address().port}/api`;
  const email = `lexora.perf.${Date.now()}@example.com`;
  let userId = '';

  try {
    const regRes = await fetch(`${base}/auth/register`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        fullName: 'Perf Benchmark User',
        email,
        password: 'PerfPassword!2026',
        acceptTerms: true,
      }),
    });
    const reg = await regRes.json();
    if (!regRes.ok) throw new Error(`Register failed: ${JSON.stringify(reg)}`);
    userId = reg.user.userId;
    const authHeaders = { Authorization: `Bearer ${reg.token}`, 'Content-Type': 'application/json' };

    const caseRes = await fetch(`${base}/cases`, {
      method: 'POST',
      headers: authHeaders,
      body: JSON.stringify({
        title: 'Perf Rental Sample',
        category: 'rental',
        description: 'Benchmark case for latency testing.',
        disputeAmount: 60000,
      }),
    });
    const caseJson = await caseRes.json();
    const caseId = caseJson.case._id;

    const benchmarks = [
      await benchEndpoint({
        label: 'Local GET /api/health',
        url: `${base}/health`,
        total: 40,
        concurrency: 10,
      }),
      await benchEndpoint({
        label: 'Local GET /api/subscription',
        url: `${base}/subscription`,
        headers: authHeaders,
        total: 30,
        concurrency: 10,
      }),
      await benchEndpoint({
        label: 'Local GET /api/cases (MongoDB Atlas)',
        url: `${base}/cases`,
        headers: authHeaders,
        total: 20,
        concurrency: 5,
      }),
      await benchEndpoint({
        label: 'Local POST /api/cases/:id/legal-research (RAG)',
        url: `${base}/cases/${caseId}/legal-research`,
        method: 'POST',
        headers: authHeaders,
        total: 10,
        concurrency: 2,
      }),
      await benchEndpoint({
        label: 'Live Railway HTTPS GET /api/health',
        url: RAILWAY_HEALTH,
        total: 12,
        concurrency: 3,
      }),
    ];

    // Reliability & fault-handling probes
    const reliability = [];
    const probes = [
      {
        name: 'Malformed JSON body',
        run: async () => {
          const r = await fetch(`${base}/auth/login`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: '{bad json',
          });
          return { status: r.status, expected: [400], note: 'Clean 400 error without crash' };
        },
      },
      {
        name: 'Unknown API route',
        run: async () => {
          const r = await fetch(`${base}/nonexistent-endpoint`);
          return { status: r.status, expected: [404], note: 'Structured 404 JSON response' };
        },
      },
      {
        name: 'Invalid MongoDB ObjectId',
        run: async () => {
          const r = await fetch(`${base}/cases/not-a-valid-id`, { headers: authHeaders });
          return { status: r.status, expected: [400, 404], note: 'No unhandled CastError 500' };
        },
      },
      {
        name: 'Missing Authorization token',
        run: async () => {
          const r = await fetch(`${base}/cases`);
          return { status: r.status, expected: [401], note: 'Immediate 401 rejection' };
        },
      },
    ];

    for (const p of probes) {
      const res = await p.run();
      reliability.push({
        probe: p.name,
        status: res.status,
        passed: res.expected.includes(res.status),
        note: res.note,
      });
    }

    const payload = {
      executedAt: new Date().toISOString(),
      benchmarks,
      reliability,
    };
    fs.mkdirSync(path.dirname(OUT_JSON), { recursive: true });
    fs.writeFileSync(OUT_JSON, JSON.stringify(payload, null, 2));
    console.log(JSON.stringify(payload, null, 2));
  } finally {
    if (userId) {
      await Promise.all([
        Case.deleteMany({ userId }),
        User.deleteMany({ _id: userId }),
      ]);
    }
    server.close();
    await mongoose.disconnect();
  }
}

run().catch((err) => {
  console.error('[Perf] FAILED:', err.message);
  process.exit(1);
});
