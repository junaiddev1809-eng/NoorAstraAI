const express = require('express');
const { config } = require('../config');

const router = express.Router();

router.get('/', (req, res) => {
  res.json({
    ok: true,
    service: 'astraveda-backend',
    geminiConfigured: Boolean(config.geminiApiKey),
    models: {
      text: config.geminiModel,
      vision: config.geminiVisionModel,
    },
    time: new Date().toISOString(),
  });
});

module.exports = router;
