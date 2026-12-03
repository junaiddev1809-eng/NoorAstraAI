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

/** Gemini rejects application/octet-stream — sniff real image mime. */
function resolveImageMime(buffer, declared, filename = '') {
  const name = String(filename || '').toLowerCase();
  if (buffer && buffer.length >= 3) {
    if (buffer[0] === 0xff && buffer[1] === 0xd8 && buffer[2] === 0xff) {
      return 'image/jpeg';
    }
    if (
      buffer[0] === 0x89 &&
      buffer[1] === 0x50 &&
      buffer[2] === 0x4e &&
      buffer[3] === 0x47
    ) {
      return 'image/png';
    }
    if (buffer[0] === 0x47 && buffer[1] === 0x49 && buffer[2] === 0x46) {
      return 'image/gif';
    }
    if (
      buffer[0] === 0x52 &&
      buffer[1] === 0x49 &&
      buffer[2] === 0x46 &&
      buffer[3] === 0x46
    ) {
      return 'image/webp';
    }
  }
  if (name.endsWith('.png')) return 'image/png';
  if (name.endsWith('.webp')) return 'image/webp';
  if (name.endsWith('.gif')) return 'image/gif';
  if (name.endsWith('.jpg') || name.endsWith('.jpeg')) return 'image/jpeg';

  const d = String(declared || '').toLowerCase();
  if (d.startsWith('image/')) return d;
  return 'image/jpeg';
}

router.post('/analyze', upload.single('image'), async (req, res, next) => {
  try {
    let imageBase64;
    let mimeType = 'image/jpeg';

    if (req.file) {
      if (!req.file.buffer || req.file.buffer.length < 1500) {
        return res.status(400).json({
          error: 'Palm photo is too small or empty. Retake a clear open-palm photo.',
        });
      }
      imageBase64 = req.file.buffer.toString('base64');
      mimeType = resolveImageMime(
        req.file.buffer,
        req.file.mimetype,
        req.file.originalname
      );
      console.log(
        `[palm] received image ${req.file.buffer.length} bytes mime=${mimeType} declared=${req.file.mimetype}`
      );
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
      const buf = Buffer.from(imageBase64, 'base64');
      mimeType = resolveImageMime(buf, mimeType, 'palm.jpg');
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
