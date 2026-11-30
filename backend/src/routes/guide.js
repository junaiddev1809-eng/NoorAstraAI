const express = require('express');
const { z } = require('zod');
const {
  createNatalChart,
  createTransitSnapshot,
  generateGuideReply,
} = require('../services/astrology');
const { profiles } = require('../store/memoryStore');

const router = express.Router();

const chatSchema = z.object({
  profileId: z.string().optional(),
  message: z.string().min(1),
  history: z
    .array(
      z.object({
        role: z.enum(['user', 'assistant', 'guide']),
        content: z.string(),
      })
    )
    .optional(),
  profile: z
    .object({
      fullName: z.string(),
      dateOfBirth: z.string(),
      birthTime: z.string().optional(),
      unknownBirthTime: z.boolean().optional(),
      placeOfBirth: z.string(),
      latitude: z.number().optional(),
      longitude: z.number().optional(),
      tradition: z.string().optional(),
    })
    .optional(),
});

router.post('/chat', async (req, res, next) => {
  try {
    const data = chatSchema.parse(req.body);

    let profile;
    let natal;
    let transit;

    if (data.profileId && profiles.has(data.profileId)) {
      const record = profiles.get(data.profileId);
      profile = record.profile;
      natal = record.chart;
      transit = await createTransitSnapshot(profile);
    } else if (data.profile) {
      const natalBundle = await createNatalChart({
        tradition: 'Hindu / Vedic',
        ...data.profile,
      });
      profile = natalBundle.profile;
      natal = natalBundle.chart;
      transit = await createTransitSnapshot(profile);
    } else {
      // Demo seeker matching Flutter UI defaults
      const natalBundle = await createNatalChart({
        fullName: 'Alex Rivera',
        dateOfBirth: 'May 14, 1994',
        birthTime: '06:42 AM',
        placeOfBirth: 'San Francisco, CA',
        tradition: 'Hindu / Vedic',
      });
      profile = natalBundle.profile;
      natal = natalBundle.chart;
      transit = await createTransitSnapshot(profile);
    }

    const reply = await generateGuideReply({
      profile,
      natal,
      transit,
      message: data.message,
      history: data.history || [],
    });

    res.json({
      ...reply,
      meta: {
        lagna: natal.lagna,
        nakshatra: natal.nakshatra,
        lunarPhase: transit.lunarPhase,
        tradition: natal.tradition,
      },
      timestamp: new Date().toISOString(),
    });
  } catch (err) {
    if (err.name === 'ZodError') {
      err.status = 400;
      err.message = 'Invalid chat request';
    }
    next(err);
  }
});

module.exports = router;
