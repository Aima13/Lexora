const dns = require('dns');
const mongoose = require('mongoose');
const env = require('./env');

let isConnected = false;

async function connectWithOptions(options) {
  await mongoose.connect(env.mongodbUri, {
    serverSelectionTimeoutMS: 10000,
    ...options,
  });
}

async function connectDB() {
  if (!env.isMongoConfigured) {
    console.warn(
      '[DB] MONGODB_URI is not configured. Database-backed routes will return 503 until MONGODB_URI is set in .env.'
    );
    return false;
  }

  // Use a dedicated `lexora` database unless the URI explicitly specifies another db path.
  const hasDbName = /mongodb(?:\+srv)?:\/\/[^/]+\/[^/?]+/.test(env.mongodbUri);
  const options = hasDbName ? {} : { dbName: 'lexora' };

  try {
    await connectWithOptions(options);
    isConnected = true;
    console.log(`[DB] Connected to MongoDB Atlas (database: ${mongoose.connection.name}).`);
    return true;
  } catch (err) {
    // Handle Windows/ISP local DNS refusing SRV queries for mongodb+srv://
    if (String(err.message || '').includes('querySrv')) {
      try {
        dns.setServers(['8.8.8.8', '1.1.1.1']);
        await connectWithOptions(options);
        isConnected = true;
        console.log(
          `[DB] Connected to MongoDB Atlas via fallback DNS (database: ${mongoose.connection.name}).`
        );
        return true;
      } catch (retryErr) {
        isConnected = false;
        console.error('[DB] Failed to connect to MongoDB after DNS fallback:', retryErr.message);
        return false;
      }
    }

    isConnected = false;
    console.error('[DB] Failed to connect to MongoDB:', err.message);
    return false;
  }
}

function getDbStatus() {
  return {
    configured: env.isMongoConfigured,
    connected: isConnected && mongoose.connection.readyState === 1,
    database: isConnected ? mongoose.connection.name : null,
    readyState: mongoose.connection.readyState,
  };
}

module.exports = { connectDB, getDbStatus };
