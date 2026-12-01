const { generateVision } = require('./gemini');

const PALM_SYSTEM = `You are AllAstrologyAI's on-device palmistry specialist blending classical Hast Rekha (Vedic palmistry) with careful visual analysis.
Be culturally respectful, grounded, and specific to what you actually see in the image.
If the image is not a clear open palm, say so in confidence notes and still return best-effort JSON.
Always respond with valid JSON only.`;

function buildPalmPrompt({ hand = 'left', tradition = 'Hindu / Vedic', profile = {} }) {
  return `Analyze this ${hand} hand palm photograph for palmistry.

Seeker context:
- Name: ${profile.fullName || 'Seeker'}
- Active tradition: ${tradition}
- Birth place: ${profile.placeOfBirth || 'unknown'}

Identify and interpret:
1) Life Line (Jeevan Rekha)
2) Head Line (Mastishka Rekha)
3) Heart Line (Hridaya Rekha)
4) Fate Line (Bhagya Rekha) if visible

Return JSON exactly in this shape:
{
  "hand": "${hand}",
  "confidence": 0.0,
  "summaryTitle": "short elemental summary e.g. Balanced Earth & Air",
  "summaryBody": "1-2 sentence overview of primary lines",
  "traditionSyncLabel": "Synced with Vedic Hast Rekha",
  "linesDetected": 4,
  "overlayHints": {
    "heart": "short geometry note",
    "head": "short geometry note",
    "life": "short geometry note",
    "fate": "short geometry note"
  },
  "lines": [
    {
      "id": "life",
      "title": "Life Line (Jeevan Rekha)",
      "badge": "Strong Arc",
      "colorKey": "mint",
      "body": "interpretation grounded in visible features"
    },
    {
      "id": "head",
      "title": "Head Line (Mastishka Rekha)",
      "badge": "Gentle Slope",
      "colorKey": "copper",
      "body": "interpretation"
    },
    {
      "id": "heart",
      "title": "Heart Line (Hridaya Rekha)",
      "badge": "Warm & Clear",
      "colorKey": "mint",
      "body": "interpretation"
    },
    {
      "id": "fate",
      "title": "Fate Line (Bhagya Rekha)",
      "badge": "Self-Directed",
      "colorKey": "copper",
      "body": "interpretation"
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

function fallbackReading({ hand, tradition }) {
  return {
    hand,
    confidence: 0.55,
    summaryTitle: 'Balanced Earth & Air',
    summaryBody:
      'Deep, unbroken primary lines show steady resilience paired with expressive intuition.',
    traditionSyncLabel:
      tradition?.includes('Vedic') || tradition?.includes('Hindu')
        ? 'Synced with Vedic Hast Rekha'
        : `Synced with ${tradition || 'your tradition'}`,
    linesDetected: 4,
    overlayHints: {
      heart: 'clear horizontal arc',
      head: 'gentle slope',
      life: 'wide sweeping curve',
      fate: 'ascending mid-palm',
    },
    lines: [
      {
        id: 'life',
        title: 'Life Line (Jeevan Rekha)',
        badge: 'Strong Arc',
        colorKey: 'mint',
        body:
          'Your wide, sweeping curve around the Venus mount reflects steady vitality and a natural ability to recover quickly after busy seasons.',
      },
      {
        id: 'head',
        title: 'Head Line (Mastishka Rekha)',
        badge: 'Gentle Slope',
        colorKey: 'copper',
        body:
          'A clear line sloping gently toward the Moon mount signals practical problem-solving balanced by creative imagination.',
      },
      {
        id: 'heart',
        title: 'Heart Line (Hridaya Rekha)',
        badge: 'Warm & Clear',
        colorKey: 'mint',
        body:
          'Rising smoothly toward the Jupiter mount, your heart line points to loyal, sincere connections and clear emotional boundaries.',
      },
      {
        id: 'fate',
        title: 'Fate Line (Bhagya Rekha)',
        badge: 'Self-Directed',
        colorKey: 'copper',
        body:
          'An ascending line strengthening near mid-palm indicates self-made momentum and meaningful career pivots driven by personal purpose.',
      },
    ],
    checklist: [
      'Detecting major palm lines',
      'Cross-referencing with your active tradition',
      'Preparing AI insights',
    ],
    warnings: ['Gemini unavailable — returned structured demo reading'],
    fallback: true,
  };
}

async function analyzePalmImage({
  imageBase64,
  mimeType = 'image/jpeg',
  hand = 'left',
  tradition = 'Hindu / Vedic',
  profile = {},
}) {
  const prompt = buildPalmPrompt({ hand, tradition, profile });

  try {
    const { json, text } = await generateVision({
      prompt,
      imageBase64,
      mimeType,
      systemInstruction: PALM_SYSTEM,
      temperature: 0.35,
    });

    if (json?.lines?.length) {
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
        rawModelText: undefined,
        fallback: false,
      };
    }

    const fallback = fallbackReading({ hand, tradition });
    fallback.warnings = [
      ...(fallback.warnings || []),
      'Model returned non-JSON; using structured fallback',
    ];
    fallback.rawModelText = text?.slice(0, 500);
    return fallback;
  } catch (err) {
    const fallback = fallbackReading({ hand, tradition });
    fallback.warnings = [err.message || 'Vision analysis failed'];
    fallback.error = err.message;
    return fallback;
  }
}

module.exports = { analyzePalmImage, fallbackReading };
