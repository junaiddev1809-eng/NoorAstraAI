const express = require('express');
const cors = require('cors');
const morgan = require('morgan');
const { config } = require('./config');
const { notFound, errorHandler } = require('./middleware/errorHandler');

const healthRouter = require('./routes/health');
const authRouter = require('./routes/auth');
const profileRouter = require('./routes/profile');
const chartRouter = require('./routes/chart');
const guideRouter = require('./routes/guide');
const palmRouter = require('./routes/palm');
const matchRouter = require('./routes/match');
const phasesRouter = require('./routes/phases');
const { requireAuth } = require('./middleware/requireAuth');
const { initFirebaseAdmin } = require('./services/firebaseAuth');

const app = express();

app.use(
  cors({
    origin: config.corsOrigin === '*' ? true : config.corsOrigin.split(','),
  })
);
app.use(morgan('dev'));
app.use(express.json({ limit: '15mb' }));
app.use(express.urlencoded({ extended: true }));

app.get('/', (req, res) => {
  res.json({
    name: 'AllAstrologyAI API',
    version: '1.0.0',
    endpoints: {
      health: 'GET /api/health',
      createProfile: 'POST /api/profile',
      getProfile: 'GET /api/profile/:id',
      guidance: 'GET /api/profile/:id/guidance',
      natalChart: 'POST /api/chart/natal',
      cosmicMap: 'GET /api/chart/:profileId',
      aiGuide: 'POST /api/guide/chat',
      palmAnalyze: 'POST /api/palm/analyze',
      palmReading: 'GET /api/palm/:id',
      compatibility: 'POST /api/match/compatibility',
      dailyPhases: 'GET /api/phases/:profileId | POST /api/phases',
      authStatus: 'GET /api/auth/status',
      me: 'GET /api/auth/me',
    },
  });
});

app.use('/api/health', healthRouter);
app.use('/api/auth', authRouter);

// Protected APIs — send Flutter Firebase ID token as Authorization: Bearer <token>
app.use('/api/profile', requireAuth, profileRouter);
app.use('/api/chart', requireAuth, chartRouter);
app.use('/api/guide', requireAuth, guideRouter);
app.use('/api/palm', requireAuth, palmRouter);
app.use('/api/match', requireAuth, matchRouter);
app.use('/api/phases', requireAuth, phasesRouter);

app.use(notFound);
app.use(errorHandler);

app.listen(config.port, () => {
  console.log(`AllAstrologyAI API listening on http://localhost:${config.port}`);
  console.log(
    config.geminiApiKey
      ? `Gemini ready (${config.geminiVisionModel})`
      : 'WARNING: GEMINI_API_KEY not set — palm vision & AI guide will use fallbacks'
  );
  console.log(
    initFirebaseAdmin()
      ? `Firebase Admin ready (project: ${config.firebaseProjectId || 'from service account'})`
      : `Firebase Admin not configured — AUTH_OPTIONAL=${config.authOptional}`
  );
});
