require('dotenv').config();
const { analyzePalmImage } = require('../src/services/palmVision');

const png = Buffer.from(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==',
  'base64'
);

(async () => {
  const t0 = Date.now();
  const r = await analyzePalmImage({
    imageBase64: png.toString('base64'),
    mimeType: 'image/png',
    hand: 'left',
    tradition: 'Hindu / Vedic',
    profile: { fullName: 'Test' },
  });
  console.log('ms', Date.now() - t0);
  console.log('fallback', r.fallback);
  console.log('title', r.summaryTitle);
  console.log('warnings', r.warnings);
  console.log('error', r.error);
  console.log('life', r.lines?.[0]?.body?.slice(0, 120));
})().catch((e) => {
  console.error('FAIL', e);
  process.exit(1);
});
