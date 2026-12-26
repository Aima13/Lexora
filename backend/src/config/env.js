require('dotenv').config();

const crypto = require('crypto');

const env = {
  port: parseInt(process.env.PORT || '5000', 10),
  nodeEnv: process.env.NODE_ENV || 'development',
  corsOrigin: process.env.CORS_ORIGIN || '*',
  publicBaseUrl: process.env.PUBLIC_BASE_URL || '',
  mongodbUri: (process.env.MONGODB_URI || '').trim(),
  jwtSecret:
    (process.env.JWT_SECRET || '').trim() ||
    (process.env.NODE_ENV === 'production'
      ? (() => {
          throw new Error('JWT_SECRET must be set in production');
        })()
      : 'lexora-dev-jwt-secret-' +
        crypto.createHash('sha256').update(process.cwd()).digest('hex').slice(0, 24)),
  jwtExpiresIn: process.env.JWT_EXPIRES_IN || '7d',
  geminiApiKey: (process.env.GEMINI_API_KEY || '').trim(),
  geminiModel: (process.env.GEMINI_MODEL || 'gemini-3.5-flash-lite').trim(),
  uploadDir: process.env.UPLOAD_DIR || 'uploads',
  maxFileSizeMb: parseInt(process.env.MAX_FILE_SIZE_MB || '10', 10),
  smtpHost: (process.env.SMTP_HOST || '').trim(),
  paymentMode: (process.env.PAYMENT_MODE || 'sandbox').trim(),
  stripeSecretKey: (process.env.STRIPE_SECRET_KEY || '').trim(),
  adminAccessCode: (process.env.ADMIN_ACCESS_CODE || '').trim(),
};

env.isMongoConfigured = Boolean(env.mongodbUri);
env.isGeminiConfigured = Boolean(env.geminiApiKey);
env.isSmtpConfigured = Boolean(env.smtpHost);
env.isLivePaymentConfigured =
  env.paymentMode === 'live' && Boolean(env.stripeSecretKey);

module.exports = env;
