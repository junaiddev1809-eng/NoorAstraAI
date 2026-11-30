const express = require('express');
const { requireAuth } = require('../middleware/requireAuth');
const { initFirebaseAdmin } = require('../services/firebaseAuth');
const { config } = require('../config');

const router = express.Router();

router.get('/status', (req, res) => {
  res.json({
    firebaseAdminReady: initFirebaseAdmin(),
    authOptional: config.authOptional,
    projectId: config.firebaseProjectId || null,
  });
});

/** Returns the authenticated Firebase user from the Bearer token. */
router.get('/me', requireAuth, (req, res) => {
  if (!req.user) {
    return res.status(401).json({ error: 'Not authenticated' });
  }
  return res.json({ user: req.user });
});

module.exports = router;
