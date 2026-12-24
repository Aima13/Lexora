const env = require('../config/env');

class AppError extends Error {
  constructor(message, statusCode = 400, code = 'BAD_REQUEST') {
    super(message);
    this.statusCode = statusCode;
    this.code = code;
  }
}

function notFoundHandler(req, res) {
  res.status(404).json({
    error: 'Not found',
    message: `Route ${req.method} ${req.originalUrl} does not exist.`,
  });
}

function errorHandler(err, req, res, _next) {
  if (err.code === 'LIMIT_FILE_SIZE') {
    return res.status(413).json({
      error: 'File too large',
      message: `Maximum upload size is ${env.maxFileSizeMb} MB.`,
    });
  }

  if (err.name === 'ValidationError') {
    return res.status(400).json({
      error: 'Validation failed',
      message: Object.values(err.errors)
        .map((e) => e.message)
        .join(' '),
    });
  }

  if (err.name === 'CastError') {
    return res.status(400).json({
      error: 'Invalid identifier',
      message: 'The requested record ID is not valid.',
    });
  }

  if (err.code === 11000) {
    return res.status(409).json({
      error: 'Duplicate record',
      message: 'A record with this value already exists.',
    });
  }

  const statusCode = err.statusCode || 500;
  if (statusCode >= 500) {
    console.error(`[ERROR] ${req.method} ${req.path}:`, err.message);
  }

  res.status(statusCode).json({
    error: statusCode >= 500 ? 'Internal server error' : err.code || 'Error',
    message:
      statusCode >= 500 && env.nodeEnv === 'production'
        ? 'An unexpected error occurred. Please try again.'
        : err.message || 'An unexpected error occurred.',
  });
}

module.exports = { AppError, notFoundHandler, errorHandler };
