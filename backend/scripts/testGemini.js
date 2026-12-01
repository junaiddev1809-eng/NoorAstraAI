require('dotenv').config();
const { generateText } = require('../src/services/gemini');

(async () => {
  const r = await generateText({
    prompt: 'Return JSON {"reply":"OK"}',
    systemInstruction: 'JSON only',
  });
  console.log('TEXT_OK', r.model, String(r.text || '').slice(0, 120));
})().catch((e) => {
  console.error('TEXT_FAIL', e.message || e);
  process.exit(1);
});
