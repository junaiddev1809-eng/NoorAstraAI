const express = require('express');
const { z } = require('zod');
const { createNatalChart, createTransitSnapshot } = require('../services/astrology');
const { profiles } = require('../store/memoryStore');

const router = express.Router();

const chartSchema = z.object({
  fullName: z.string().optional(),
  dateOfBirth: z.string().min(1),
  birthTime: z.string().optional(),
  unknownBirthTime: z.boolean().optional(),
  placeOfBirth: z.string().min(1),
  latitude: z.number().optional(),
  longitude: z.number().optional(),
  tradition: z.string().default('Hindu / Vedic'),
});

router.post('/natal', async (req, res, next) => {
  try {
    const data = chartSchema.parse(req.body);
    const result = await createNatalChart({
      fullName: data.fullName || 'Seeker',
      ...data,
    });
    res.json(result);
  } catch (err) {
    if (err.name === 'ZodError') {
      err.status = 400;
      err.message = 'Invalid chart request';
    }
    next(err);
  }
});

router.get('/:profileId', async (req, res, next) => {
  try {
    const record = profiles.get(req.params.profileId);
    if (!record) return res.status(404).json({ error: 'Profile not found' });

    const tradition = req.query.tradition || record.profile.tradition;
    const natal = await createNatalChart({
      ...record.profile,
      tradition,
    });
    const transit = await createTransitSnapshot({
      ...record.profile,
      tradition,
    });

    return res.json({
      profileId: record.id,
      visualMap: {
        label: 'Natal & Transit Wheel',
        degreeLabel: natal.chart.lagna
          ? `${natal.chart.lagna.degree} ${natal.chart.lagna.sign}`
          : null,
        legends: [
          { key: 'trine', label: 'Trine Aspects' },
          { key: 'nodes', label: 'Lunar Nodes' },
        ],
      },
      dataBreakdown: {
        title: 'Planetary Positions',
        ayanamsa: natal.chart.ayanamsa,
        rows: natal.chart.positions,
      },
      metrics: natal.chart.metrics,
      aspects: natal.chart.aspects,
      transit: {
        lunarPhase: transit.lunarPhase,
        moon: transit.moon,
        sun: transit.sun,
      },
      chart: natal.chart,
    });
  } catch (err) {
    return next(err);
  }
});

module.exports = router;
