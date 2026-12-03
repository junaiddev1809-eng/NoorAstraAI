const express = require('express');
const { z } = require('zod');
const { buildDailyPhases } = require('../services/phases');
const { profiles } = require('../store/memoryStore');

const router = express.Router();

const personSchema = z.object({
  fullName: z.string().optional(),
  dateOfBirth: z.string().min(1),
  birthTime: z.string().optional(),
  unknownBirthTime: z.boolean().optional(),
  placeOfBirth: z.string().min(1),
  latitude: z.number().optional(),
  longitude: z.number().optional(),
  tradition: z.string().optional(),
});

router.get('/:profileId', async (req, res, next) => {
  try {
    const record = profiles.get(req.params.profileId);
    if (!record) return res.status(404).json({ error: 'Profile not found' });
    const tradition = req.query.tradition || record.profile.tradition;
    const phases = await buildDailyPhases({ ...record.profile, tradition });
    return res.json(phases);
  } catch (err) {
    return next(err);
  }
});

router.post('/', async (req, res, next) => {
  try {
    const data = personSchema.parse(req.body);
    const phases = await buildDailyPhases({
      fullName: data.fullName || 'Seeker',
      ...data,
      tradition: data.tradition || 'Western Astrology',
    });
    return res.json(phases);
  } catch (err) {
    if (err.name === 'ZodError') {
      err.status = 400;
      err.message = 'Invalid phases request';
    }
    return next(err);
  }
});

module.exports = router;
