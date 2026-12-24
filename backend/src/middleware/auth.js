const jwt = require('jsonwebtoken');
const mongoose = require('mongoose');
const env = require('../config/env');
const User = require('../models/User');

function requireDb(req, res, next) {
  if (mongoose.connection.readyState !== 1) {
    return res.status(503).json({
      error: 'Database unavailable',
      message:
        'MongoDB is not connected. Configure MONGODB_URI in backend/.env and restart the server.',
      code: 'DB_UNAVAILABLE',
    });
  }
  next();
}

function signToken(user) {
  return jwt.sign(
    {
      sub: user._id.toString(),
      email: user.email,
      role: user.role,
    },
    env.jwtSecret,
    { expiresIn: env.jwtExpiresIn }
  );
}

async function requireAuth(req, res, next) {
  try {
    const authHeader = req.headers.authorization || '';
    const token = authHeader.startsWith('Bearer ')
      ? authHeader.slice(7).trim()
      : '';

    if (!token) {
      return res.status(401).json({
        error: 'Authentication required',
        message: 'Please sign in to continue.',
      });
    }

    const payload = jwt.verify(token, env.jwtSecret);
    if (mongoose.connection.readyState !== 1) {
      return res.status(503).json({
        error: 'Database unavailable',
        code: 'DB_UNAVAILABLE',
      });
    }

    const user = await User.findById(payload.sub);
    if (!user) {
      return res.status(401).json({
        error: 'Invalid session',
        message: 'Your account could not be found. Please sign in again.',
      });
    }

    req.user = user;
    req.token = token;
    next();
  } catch (err) {
    return res.status(401).json({
      error: 'Invalid or expired token',
      message: 'Please sign in again.',
    });
  }
}

function requireRole(...roles) {
  return (req, res, next) => {
    if (!req.user || !roles.includes(req.user.role)) {
      return res.status(403).json({
        error: 'Access denied',
        message: 'You do not have permission to perform this action.',
      });
    }
    next();
  };
}

module.exports = { requireDb, signToken, requireAuth, requireRole };
