const { verifyIdToken, initFirebaseAdmin } = require('../services/firebaseAuth');
const { config } = require('../config');

/**
 * Verifies Firebase ID token from Authorization: Bearer <token>
 * In development, set AUTH_OPTIONAL=true to allow unauthenticated calls.
 */
async function requireAuth(req, res, next) {
  const header = req.headers.authorization || '';
  const match = header.match(/^Bearer\s+(.+)$/i);
  const optional = config.authOptional;

  if (!match) {
    if (optional) {
      req.user = null;
      return next();
    }
    return res.status(401).json({ error: 'Missing Authorization Bearer token' });
  }

  try {
    const decoded = await verifyIdToken(match[1]);
    req.user = {
      uid: decoded.uid,
      email: decoded.email || null,
      name: decoded.name || null,
      picture: decoded.picture || null,
    };
    return next();
  } catch (err) {
    if (optional && !initFirebaseAdmin()) {
      // Dev mode without admin credentials
      req.user = null;
      return next();
    }
    err.status = err.status || 401;
    return next(err);
  }
}

module.exports = { requireAuth };
