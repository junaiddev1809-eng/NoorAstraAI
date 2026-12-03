const express = require('express');
const { z } = require('zod');
const { computeCompatibility } = require('../services/match');
const { profiles } = require('../store/memoryStore');

const router = express.Router();

const personSchema = z.object({
  fullName: z.string().min(1),
  dateOfBirth: z.string().min(1),
  birthTime: z.string().optional(),
  unknownBirthTime: z.boolean().optional(),
  placeOfBirth: z.string().min(1),
  latitude: z.number().optional(),
  longitude: z.number().optional(),
  tradition: z.string().optional(),
});

const bodySchema = z.object({
  profileId: z.string().optional(),
  tradition: z.string().optional(),
  you: personSchema.optional(),
  other: personSchema,
});

router.post('/compatibility', async (req, res, next) => {
  try {
    const data = bodySchema.parse(req.body);
    let you = data.you;
    if (!you && data.profileId) {
      const record = profiles.get(data.profileId);
      if (!record) return res.status(404).json({ error: 'Your profile was not found. Re-generate birth details.' });
      you = record.profile;
    }
    if (!you) {
      return res.status(400).json({ error: 'Provide your profileId or birth details.' });
    }
    const tradition = data.tradition || you.tradition || data.other.tradition || 'Western Astrology';
    const result = await computeCompatibility({
      you,
      other: { ...data.other, tradition: data.other.tradition || tradition },
      tradition,
    });
    return res.json(result);
  } catch (err) {
    if (err.name === 'ZodError') {
      err.status = 400;
      err.message = err.errors?.map((e) => e.message).join(', ') || 'Invalid compatibility request';
    }
    return next(err);
  }
});

module.exports = router;
