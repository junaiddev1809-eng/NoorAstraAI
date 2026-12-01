require('dotenv').config();
const path = require('path');

const serviceAccountPath = process.env.FIREBASE_SERVICE_ACCOUNT_PATH
  ? path.resolve(process.cwd(), process.env.FIREBASE_SERVICE_ACCOUNT_PATH)
  : '';

const config = {
  port: Number(process.env.PORT || 3000),
  geminiApiKey: process.env.GEMINI_API_KEY || process.env.GOOGLE_API_KEY || '',
  geminiModel: process.env.GEMINI_MODEL || 'gemini-3.5-flash',
  geminiVisionModel: process.env.GEMINI_VISION_MODEL || 'gemini-3.5-flash',
  geminiFallbackModels: (
    process.env.GEMINI_FALLBACK_MODELS ||
    'gemini-3.5-flash,gemini-3-flash-preview,gemini-flash-latest,gemini-3.1-flash-lite'
  )
    .split(',')
    .map((s) => s.trim())
    .filter(Boolean),
  corsOrigin: process.env.CORS_ORIGIN || '*',
  firebaseProjectId: process.env.FIREBASE_PROJECT_ID || '',
  firebaseServiceAccountPath: serviceAccountPath,
  firebaseServiceAccountJson: process.env.FIREBASE_SERVICE_ACCOUNT_JSON || '',
  // Keep true while you finish Firebase Admin setup so local API still works
  authOptional: String(process.env.AUTH_OPTIONAL || 'true').toLowerCase() !== 'false',
};

module.exports = { config };
