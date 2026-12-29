const fs = require('fs');
const path = require('path');
const crypto = require('crypto');
const multer = require('multer');
const env = require('../config/env');

const uploadRoot = path.resolve(process.cwd(), env.uploadDir);
const docsDir = path.join(uploadRoot, 'documents');
const reportsDir = path.join(uploadRoot, 'reports');
const paymentsDir = path.join(uploadRoot, 'payments');

fs.mkdirSync(docsDir, { recursive: true });
fs.mkdirSync(reportsDir, { recursive: true });
fs.mkdirSync(paymentsDir, { recursive: true });

const ALLOWED_MIME_TYPES = new Set([
  'application/pdf',
  'image/jpeg',
  'image/jpg',
  'image/png',
  'image/webp',
  'text/plain',
]);

const ALLOWED_EXTENSIONS = new Set(['.pdf', '.jpg', '.jpeg', '.png', '.webp', '.txt']);

const storage = multer.diskStorage({
  destination: (_req, _file, cb) => cb(null, docsDir),
  filename: (_req, file, cb) => {
    const ext = path.extname(file.originalname || '').toLowerCase();
    const safeExt = ALLOWED_EXTENSIONS.has(ext) ? ext : '';
    const unique = `${Date.now()}-${crypto.randomBytes(12).toString('hex')}${safeExt}`;
    cb(null, unique);
  },
});

const fileFilter = (_req, file, cb) => {
  const ext = path.extname(file.originalname || '').toLowerCase();
  if (ALLOWED_MIME_TYPES.has(file.mimetype) || ALLOWED_EXTENSIONS.has(ext)) {
    return cb(null, true);
  }
  const err = new Error(
    'Unsupported file type. Upload PDF, JPG, PNG, WEBP, or TXT files.'
  );
  err.statusCode = 400;
  cb(err, false);
};

const upload = multer({
  storage,
  fileFilter,
  limits: {
    fileSize: env.maxFileSizeMb * 1024 * 1024,
  },
});

function detectFileType(mimeType, originalName) {
  const ext = path.extname(originalName || '').toLowerCase();
  if (mimeType === 'application/pdf' || ext === '.pdf') return 'pdf';
  if ((mimeType || '').startsWith('image/') || ['.jpg', '.jpeg', '.png', '.webp'].includes(ext)) {
    return 'image';
  }
  if (mimeType === 'text/plain' || ext === '.txt') return 'text';
  return 'other';
}

const paymentStorage = multer.diskStorage({
  destination: (_req, _file, cb) => cb(null, paymentsDir),
  filename: (_req, file, cb) => {
    const ext = path.extname(file.originalname || '').toLowerCase();
    const safeExt = ['.jpg', '.jpeg', '.png', '.webp'].includes(ext) ? ext : '.png';
    cb(null, `proof-${Date.now()}-${crypto.randomBytes(10).toString('hex')}${safeExt}`);
  },
});

const uploadPaymentScreenshot = multer({
  storage: paymentStorage,
  fileFilter: (_req, file, cb) => {
    const ext = path.extname(file.originalname || '').toLowerCase();
    if ((file.mimetype || '').startsWith('image/') || ['.jpg', '.jpeg', '.png', '.webp'].includes(ext)) {
      return cb(null, true);
    }
    const err = new Error('Upload an image screenshot (JPG, PNG, or WEBP).');
    err.statusCode = 400;
    cb(err, false);
  },
  limits: { fileSize: env.maxFileSizeMb * 1024 * 1024 },
});

module.exports = {
  upload,
  uploadPaymentScreenshot,
  uploadRoot,
  docsDir,
  reportsDir,
  paymentsDir,
  detectFileType,
};
