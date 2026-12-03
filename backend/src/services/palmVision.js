const { generateVision } = require('./gemini');

const PALM_SYSTEM = `You are AllAstrologyAI's palmistry specialist using classical Hast Rekha with careful visual analysis.
Be culturally respectful and SPECIFIC to what you actually see in THIS photograph.
Never invent a generic "Balanced Earth & Air" template. Every line description must reference visible geometry in the image (curve depth, breaks, forks, chain, islands, length relative to palm).
If the image is blurry, cropped, not a palm, or lines are unclear, say so clearly and lower confidence.
Always respond with valid JSON only.`;

function buildPalmPrompt({ hand = 'left', tradition = 'Hindu / Vedic', profile = {} }) {
  return `Analyze THIS unique ${hand}-hand palm photograph for palmistry. Do not reuse stock interpretations.

Seeker context:
- Name: ${profile.fullName || 'Seeker'}
- Active tradition: ${tradition}
- Birth place: ${profile.placeOfBirth || 'unknown'}

Look carefully at the image and describe what YOU see for:
1) Life Line (Jeevan Rekha)
2) Head Line (Mastishka Rekha)
3) Heart Line (Hridaya Rekha)
4) Fate Line (Bhagya Rekha) if visible

Rules:
- Each "body" must mention at least one concrete visual cue from this photo (e.g. "deep curve hugging the thumb mount", "faint break near mid-palm").
- summaryTitle must be unique to this hand (not a generic phrase).
- If you cannot see a clear open palm, set confidence below 0.35 and explain in summaryBody + warnings.

Return JSON exactly in this shape:
{
  "hand": "${hand}",
  "confidence": 0.0,
  "summaryTitle": "unique short summary for THIS palm",
  "summaryBody": "1-2 sentences grounded in visible features",
  "traditionSyncLabel": "Synced with ${tradition}",
  "linesDetected": 4,
  "overlayHints": {
    "heart": "geometry note from image",
    "head": "geometry note from image",
    "life": "geometry note from image",
    "fate": "geometry note from image"
  },
  "lines": [
    {
      "id": "life",
      "title": "Life Line (Jeevan Rekha)",
      "badge": "short badge from image",
      "colorKey": "mint",
      "body": "interpretation grounded in visible features"
    },
    {
      "id": "head",
      "title": "Head Line (Mastishka Rekha)",
      "badge": "short badge from image",
      "colorKey": "copper",
      "body": "interpretation grounded in visible features"
    },
    {
      "id": "heart",
      "title": "Heart Line (Hridaya Rekha)",
      "badge": "short badge from image",
      "colorKey": "mint",
      "body": "interpretation grounded in visible features"
    },
    {
      "id": "fate",
      "title": "Fate Line (Bhagya Rekha)",
      "badge": "short badge from image",
      "colorKey": "copper",
      "body": "interpretation grounded in visible features"
    }
  ],
  "checklist": [
    "Detecting major palm lines",
    "Cross-referencing with your active tradition",
    "Preparing AI insights"
  ],
  "warnings": []
}`;
}

async function analyzePalmImage({
  imageBase64,
  mimeType = 'image/jpeg',
  hand = 'left',
  tradition = 'Hindu / Vedic',
  profile = {},
}) {
  if (!imageBase64 || String(imageBase64).length < 200) {
    const err = new Error(
      'Palm image missing or too small. Capture a clear open-palm photo and try again.'
    );
    err.status = 400;
    throw err;
  }

  const prompt = buildPalmPrompt({ hand, tradition, profile });
  console.log(
    `[palmVision] analyzing hand=${hand} bytes~${Math.round(String(imageBase64).length * 0.75)} mime=${mimeType}`
  );

  try {
    const { json, text, model } = await generateVision({
      prompt,
      imageBase64,
      mimeType,
      systemInstruction: PALM_SYSTEM,
      temperature: 0.45,
    });

    if (json?.lines?.length) {
      console.log(
        `[palmVision] ok model=${model || 'unknown'} title=${json.summaryTitle} confidence=${json.confidence}`
      );
      return {
        ...json,
        hand: json.hand || hand,
        traditionSyncLabel:
          json.traditionSyncLabel ||
          (tradition.includes('Vedic') || tradition.includes('Hindu')
            ? 'Synced with Vedic Hast Rekha'
            : `Synced with ${tradition}`),
        linesDetected: json.linesDetected || json.lines.length,
        checklist: json.checklist || [
          'Detecting major palm lines',
          'Cross-referencing with your active tradition',
          'Preparing AI insights',
        ],
        model: model || undefined,
        fallback: false,
      };
    }

    const err = new Error(
      'Gemini Vision returned an unreadable response. Please retake the palm photo in bright light.'
    );
    err.status = 502;
    err.details = text?.slice(0, 400);
    throw err;
  } catch (err) {
    if (err.status) throw err;
    console.warn('[palmVision] vision failed:', err.message || err);
    const wrapped = new Error(
      err.message || 'Gemini Vision analysis failed. Try again in a moment.'
    );
    wrapped.status = 503;
    throw wrapped;
  }
}

module.exports = { analyzePalmImage };
