const { initializeApp, getApps, cert } = require('firebase-admin/app');
const { getAuth } = require('firebase-admin/auth');
const path = require('path');
const { config } = require('../config');

let ready = false;

function initFirebaseAdmin() {
  if (ready && getApps().length > 0) return true;

  try {
    if (getApps().length > 0) {
      ready = true;
      return true;
    }

    if (config.firebaseServiceAccountJson) {
      const sa = JSON.parse(config.firebaseServiceAccountJson);
      initializeApp({
        credential: cert(sa),
        projectId: sa.project_id || config.firebaseProjectId,
      });
      ready = true;
      return true;
    }

    if (config.firebaseServiceAccountPath) {
      const sa = require(path.resolve(config.firebaseServiceAccountPath));
      initializeApp({
        credential: cert(sa),
        projectId: sa.project_id || config.firebaseProjectId,
      });
      ready = true;
      return true;
    }

    if (config.firebaseProjectId) {
      initializeApp({ projectId: config.firebaseProjectId });
      ready = true;
      return true;
    }
  } catch (err) {
    console.error('[firebase-admin] init failed:', err.message);
    ready = false;
  }

  return false;
}

async function verifyIdToken(token) {
  if (!initFirebaseAdmin()) {
    const err = new Error(
      'Firebase Admin is not configured. Set FIREBASE_PROJECT_ID and FIREBASE_SERVICE_ACCOUNT_PATH (or FIREBASE_SERVICE_ACCOUNT_JSON).'
    );
    err.status = 503;
    throw err;
  }
  return getAuth().verifyIdToken(token);
}

module.exports = { initFirebaseAdmin, verifyIdToken };
