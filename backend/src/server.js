const express = require('express');
const cors = require('cors');
const helmet = require('helmet');
const rateLimit = require('express-rate-limit');
const env = require('./config/env');
const { connectDB, getDbStatus } = require('./config/db');
const { seedLegalSources } = require('./services/legalRetrievalService');
const { notFoundHandler, errorHandler } = require('./middleware/errorHandler');

const authRoutes = require('./routes/auth.routes');
const casesRoutes = require('./routes/cases.routes');
const intakeRoutes = require('./routes/intake.routes');
const documentsRoutes = require('./routes/documents.routes');
const aiRoutes = require('./routes/ai.routes');
const reportsRoutes = require('./routes/reports.routes');
const reviewsRoutes = require('./routes/reviews.routes');
const subscriptionRoutes = require('./routes/subscription.routes');
const notificationsRoutes = require('./routes/notifications.routes');
const assistantRoutes = require('./routes/assistant.routes');
const adminRoutes = require('./routes/admin.routes');

const app = express();

app.use(helmet());
app.use(
  cors({
    origin: env.corsOrigin === '*' ? true : env.corsOrigin.split(','),
    credentials: true,
  })
);
app.use(express.json({ limit: '2mb' }));
app.use(express.urlencoded({ extended: true, limit: '2mb' }));

// Global rate limit
app.use(
  '/api',
  rateLimit({
    windowMs: 15 * 60 * 1000,
    max: 300,
    standardHeaders: true,
    legacyHeaders: false,
    message: { error: 'Too many requests', message: 'Please slow down and try again shortly.' },
  })
);

// Stricter auth rate limit
app.use(
  '/api/auth',
  rateLimit({
    windowMs: 15 * 60 * 1000,
    max: 40,
    standardHeaders: true,
    legacyHeaders: false,
  })
);

// Health & honest integration status endpoint
app.get('/api/health', (_req, res) => {
  res.json({
    service: 'Lexora API',
    status: 'ok',
    timestamp: new Date().toISOString(),
    integrations: {
      mongodb: getDbStatus(),
      geminiConfigured: env.isGeminiConfigured,
      smtpConfigured: env.isSmtpConfigured,
      paymentMode: env.isLivePaymentConfigured ? 'live' : 'sandbox',
    },
  });
});

app.use('/api/auth', authRoutes);
app.use('/api/cases', casesRoutes);
app.use('/api/cases', intakeRoutes);
app.use('/api', documentsRoutes);
app.use('/api/cases', aiRoutes);
app.use('/api', reportsRoutes);
app.use('/api', reviewsRoutes);
app.use('/api', subscriptionRoutes);
app.use('/api/notifications', notificationsRoutes);
app.use('/api/assistant', assistantRoutes);
app.use('/api/admin', adminRoutes);

app.use(notFoundHandler);
app.use(errorHandler);

async function start() {
  const connected = await connectDB();
  if (connected) {
    await seedLegalSources().catch((e) =>
      console.warn('[LegalKB] Seed warning:', e.message)
    );
  }

  app.listen(env.port, '0.0.0.0', () => {
    console.log(`[Lexora API] Listening on http://0.0.0.0:${env.port}`);
    console.log(
      `[Lexora API] MongoDB: ${connected ? 'CONNECTED' : 'NOT CONFIGURED/FAILED'} | Gemini AI: ${
        env.isGeminiConfigured ? 'CONFIGURED' : 'NOT CONFIGURED'
      } | Payments: ${env.isLivePaymentConfigured ? 'LIVE' : 'SANDBOX'}`
    );
  });
}

if (require.main === module) {
  start();
}

module.exports = app;
