const express = require('express');
const { z } = require('zod');
const { v4: uuidv4 } = require('uuid');
const {
  createNatalChart,
  createTransitSnapshot,
  generateDailyGuidance,
} = require('../services/astrology');
const { profiles } = require('../store/memoryStore');

const router = express.Router();

const profileSchema = z.object({
  fullName: z.string().min(1),
  dateOfBirth: z.string().min(1),
  birthTime: z.string().optional(),
  unknownBirthTime: z.boolean().optional(),
  placeOfBirth: z.string().min(1),
  latitude: z.number().optional(),
  longitude: z.number().optional(),
  tradition: z.string().default('Hindu / Vedic'),
});

router.post('/', async (req, res, next) => {
  try {
    const data = profileSchema.parse(req.body);
    const natalBundle = await createNatalChart(data);
    const transit = await createTransitSnapshot(natalBundle.profile);

    let guidance;
    try {
      guidance = await generateDailyGuidance({
        profile: natalBundle.profile,
        natal: natalBundle.chart,
        transit,
      });
    } catch (err) {
      guidance = {
        headline: 'Clarity arrives through quiet observation',
        body: `With ${natalBundle.chart.nakshatra?.name} Moon and ${natalBundle.chart.lagna?.sign || 'your'} Lagna, step back from urgent decisions and anchor creative priorities before midday.`,
        tag: `${natalBundle.chart.nakshatra?.name} • ${transit.lunarPhase?.name}`,
        fallback: true,
        warning: err.message,
      };
    }

    const id = uuidv4();
    const record = {
      id,
      uid: req.user?.uid || null,
      email: req.user?.email || null,
      ...natalBundle,
      transit,
      guidance,
      createdAt: new Date().toISOString(),
    };
    profiles.set(id, record);

    res.status(201).json(record);
  } catch (err) {
    if (err.name === 'ZodError') {
      err.status = 400;
      err.message = err.errors?.map((e) => e.message).join(', ') || 'Invalid profile';
    }
    next(err);
  }
});

router.get('/:id', (req, res) => {
  const record = profiles.get(req.params.id);
  if (!record) return res.status(404).json({ error: 'Profile not found' });
  return res.json(record);
});

router.get('/:id/guidance', async (req, res, next) => {
  try {
    const record = profiles.get(req.params.id);
    if (!record) return res.status(404).json({ error: 'Profile not found' });

    const transit = await createTransitSnapshot(record.profile);
    const guidance = await generateDailyGuidance({
      profile: record.profile,
      natal: record.chart,
      transit,
    });
    record.guidance = guidance;
    record.transit = transit;
    profiles.set(record.id, record);
    return res.json({ guidance, transit, chart: record.chart });
  } catch (err) {
    return next(err);
  }
});

module.exports = router;
