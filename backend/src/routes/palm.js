const express = require('express');
const multer = require('multer');
const { z } = require('zod');
const { v4: uuidv4 } = require('uuid');
const { analyzePalmImage } = require('../services/palmVision');
const { profiles, palmReadings } = require('../store/memoryStore');

const router = express.Router();

const upload = multer({
  storage: multer.memoryStorage(),
  limits: { fileSize: 12 * 1024 * 1024 },
});

const metaSchema = z.object({
  hand: z.enum(['left', 'right']).default('left'),
  tradition: z.string().default('Hindu / Vedic'),
  profileId: z.string().optional(),
  fullName: z.string().optional(),
  placeOfBirth: z.string().optional(),
});

router.post('/analyze', upload.single('image'), async (req, res, next) => {
  try {
    let imageBase64;
    let mimeType = 'image/jpeg';

    if (req.file) {
      imageBase64 = req.file.buffer.toString('base64');
      mimeType = req.file.mimetype || 'image/jpeg';
    } else if (req.body?.imageBase64) {
      // Support data URL or raw base64
      const raw = String(req.body.imageBase64);
      const match = raw.match(/^data:(.+);base64,(.+)$/);
      if (match) {
        mimeType = match[1];
        imageBase64 = match[2];
      } else {
        imageBase64 = raw;
        mimeType = req.body.mimeType || 'image/jpeg';
      }
    } else {
      return res.status(400).json({
        error: 'Provide palm image as multipart field "image" or JSON "imageBase64"',
      });
    }

    const meta = metaSchema.parse({
      hand: req.body?.hand || 'left',
      tradition: req.body?.tradition || 'Hindu / Vedic',
      profileId: req.body?.profileId,
      fullName: req.body?.fullName,
      placeOfBirth: req.body?.placeOfBirth,
    });

    let profile = {
      fullName: meta.fullName || 'Seeker',
      placeOfBirth: meta.placeOfBirth,
    };
    if (meta.profileId && profiles.has(meta.profileId)) {
      profile = profiles.get(meta.profileId).profile;
      meta.tradition = profile.tradition || meta.tradition;
    }

    const reading = await analyzePalmImage({
      imageBase64,
      mimeType,
      hand: meta.hand,
      tradition: meta.tradition,
      profile,
    });

    const id = uuidv4();
    const record = {
      id,
      profileId: meta.profileId || null,
      createdAt: new Date().toISOString(),
      progress: {
        percent: 100,
        label: 'Mapping Palm Geometry',
        checklist: (reading.checklist || []).map((label) => ({
          label,
          done: true,
        })),
      },
      reading,
    };
    palmReadings.set(id, record);

    res.status(201).json(record);
  } catch (err) {
    if (err.name === 'ZodError') {
      err.status = 400;
      err.message = 'Invalid palm analyze request';
    }
    next(err);
  }
});

router.get('/:id', (req, res) => {
  const record = palmReadings.get(req.params.id);
  if (!record) return res.status(404).json({ error: 'Palm reading not found' });
  return res.json(record);
});

module.exports = router;
