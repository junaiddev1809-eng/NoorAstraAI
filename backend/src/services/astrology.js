const { Origin, Horoscope } = require('circular-natal-horoscope-js');
const { parseBirthDate, parseBirthTime } = require('../utils/time');
const { resolvePlace } = require('../utils/geo');
const { generateText } = require('./gemini');

const TRADITION_CONFIG = {
  'Hindu / Vedic': { zodiac: 'sidereal', houseSystem: 'whole-sign', label: 'Hindu / Vedic' },
  'Western Astrology': { zodiac: 'tropical', houseSystem: 'placidus', label: 'Western Astrology' },
  'Islamic / Lunar & Abjad': { zodiac: 'tropical', houseSystem: 'whole-sign', label: 'Islamic / Lunar & Abjad' },
  'Islamic / Lunar': { zodiac: 'tropical', houseSystem: 'whole-sign', label: 'Islamic / Lunar' },
  'Chinese / BaZi': { zodiac: 'tropical', houseSystem: 'equal-house', label: 'Chinese / BaZi' },
};

const NAKSHATRAS = [
  'Ashwini', 'Bharani', 'Krittika', 'Rohini', 'Mrigashira', 'Ardra',
  'Punarvasu', 'Pushya', 'Ashlesha', 'Magha', 'Purva Phalguni', 'Uttara Phalguni',
  'Hasta', 'Chitra', 'Swati', 'Vishakha', 'Anuradha', 'Jyeshtha',
  'Mula', 'Purva Ashadha', 'Uttara Ashadha', 'Shravana', 'Dhanishta', 'Shatabhisha',
  'Purva Bhadrapada', 'Uttara Bhadrapada', 'Revati',
];

function traditionSettings(tradition) {
  return TRADITION_CONFIG[tradition] || TRADITION_CONFIG['Hindu / Vedic'];
}

function formatDegree(absDeg) {
  const d = Math.floor(absDeg);
  const m = Math.floor((absDeg - d) * 60);
  return `${d}°${String(m).padStart(2, '0')}'`;
}

function moonNakshatra(moonLongitude) {
  // Each nakshatra spans 13°20' = 13.333...
  const span = 360 / 27;
  const idx = Math.floor((((moonLongitude % 360) + 360) % 360) / span) % 27;
  const within = (((moonLongitude % 360) + 360) % 360) % span;
  return {
    name: NAKSHATRAS[idx],
    index: idx,
    pada: Math.floor(within / (span / 4)) + 1,
    degreeInNakshatra: formatDegree(within),
  };
}

function lunarPhase(sunLon, moonLon) {
  let elong = ((moonLon - sunLon) % 360 + 360) % 360;
  const illum = (1 - Math.cos((elong * Math.PI) / 180)) / 2;
  const pct = Math.round(illum * 100);
  let name = 'Waxing';
  if (elong < 20) name = 'New';
  else if (elong < 70) name = 'Waxing Crescent';
  else if (elong < 110) name = 'First Quarter';
  else if (elong < 160) name = 'Waxing Gibbous';
  else if (elong < 200) name = 'Full';
  else if (elong < 250) name = 'Waning Gibbous';
  else if (elong < 290) name = 'Last Quarter';
  else if (elong < 340) name = 'Waning Crescent';
  else name = 'New';

  const waxing = elong < 180;
  return {
    name: waxing && elong > 20 && elong < 160 ? 'Waxing' : name,
    detail: name,
    illumination: pct,
    elongation: Math.round(elong * 10) / 10,
  };
}

function bodyLabel(key) {
  const map = {
    sun: 'Surya (Sun)',
    moon: 'Chandra (Moon)',
    mercury: 'Budha (Mercury)',
    venus: 'Shukra (Venus)',
    mars: 'Mangala (Mars)',
    jupiter: 'Guru (Jupiter)',
    saturn: 'Shani (Saturn)',
    uranus: 'Uranus',
    neptune: 'Neptune',
    pluto: 'Pluto',
  };
  return map[key] || key;
}

function summarizeBody(body) {
  if (!body) return null;
  const chart = body.ChartPosition?.Ecliptic || {};
  const abs = chart.DecimalDegrees ?? body.ChartPosition?.Horizon?.DecimalDegrees ?? 0;
  const sign = body.Sign?.label || body.Sign?.name || '—';
  const pretty = formatDegree(((abs % 30) + 30) % 30);
  return {
    key: body.key || body.label?.toLowerCase(),
    name: body.label || body.key,
    sign,
    degree: pretty,
    absoluteDegree: abs,
    retrograde: Boolean(body.isRetrograde),
    house: body.House?.id || body.House?.label || null,
  };
}

function buildChartFromOrigin(origin, tradition) {
  const settings = traditionSettings(tradition);
  const horoscope = new Horoscope({
    origin,
    houseSystem: settings.houseSystem,
    zodiac: settings.zodiac,
    aspectPoints: ['bodies', 'points', 'angles'],
    aspectWithPoints: ['bodies', 'points', 'angles'],
    aspectTypes: ['major'],
  });

  const bodies = horoscope.CelestialBodies || {};
  const angles = horoscope.Angles || {};
  const sun = summarizeBody(bodies.sun);
  const moon = summarizeBody(bodies.moon);
  const venus = summarizeBody(bodies.venus);
  const asc =
    summarizeBody(angles.ascendant) ||
    summarizeBody(angles.Ascendant) ||
    null;

  // Ascendant may live on Angles differently depending on version
  let lagna = asc;
  if (!lagna && horoscope.Ascendant) {
    lagna = {
      key: 'ascendant',
      name: 'Lagna (Ascendant)',
      sign: horoscope.Ascendant.Sign?.label || horoscope.Ascendant.Sign?.name,
      degree: formatDegree((horoscope.Ascendant.ChartPosition?.Ecliptic?.DecimalDegrees || 0) % 30),
      absoluteDegree: horoscope.Ascendant.ChartPosition?.Ecliptic?.DecimalDegrees || 0,
    };
  }

  const moonLon = moon?.absoluteDegree ?? 0;
  const sunLon = sun?.absoluteDegree ?? 0;
  const nakshatra = moonNakshatra(moonLon);
  const phase = lunarPhase(sunLon, moonLon);

  const positions = [
    lagna && {
      label: 'Lagna (Ascendant)',
      value: `${lagna.sign} ${lagna.degree}`,
      accent: 'primary',
    },
    moon && {
      label: bodyLabel('moon'),
      value: `${nakshatra.name} ${moon.degree}`,
      accent: 'secondary',
    },
    sun && {
      label: bodyLabel('sun'),
      value: `${sun.sign} ${sun.degree}`,
      accent: 'muted',
    },
    venus && {
      label: bodyLabel('venus'),
      value: `${venus.sign} ${venus.degree}`,
      accent: 'muted',
    },
  ].filter(Boolean);

  const aspects = (horoscope.Aspects?.all || []).slice(0, 12).map((a) => ({
    point1: a.point1Label || a.point1,
    point2: a.point2Label || a.point2,
    type: a.label || a.type,
    orb: a.orb,
  }));

  return {
    tradition: settings.label,
    zodiac: settings.zodiac,
    houseSystem: settings.houseSystem,
    ayanamsa: settings.zodiac === 'sidereal' ? 'Lahiri Ayanamsa' : 'Tropical',
    lagna,
    sun,
    moon,
    venus,
    nakshatra,
    lunarPhase: phase,
    positions,
    aspects,
    metrics: {
      primaryAlignment: {
        title: lagna?.sign || sun?.sign || '—',
        mono: nakshatra.name,
      },
      lunarPhase: {
        title: phase.name,
        mono: `${phase.illumination}% Illum.`,
      },
      lifeCycle: {
        title: venus?.sign ? 'Venus' : 'Sun',
        mono: venus ? `${venus.sign} focus` : 'Solar year',
      },
    },
    rawBodies: Object.fromEntries(
      Object.entries(bodies)
        .map(([k, v]) => [k, summarizeBody(v)])
        .filter(([, v]) => v)
    ),
  };
}

async function createNatalChart(profile) {
  const date = parseBirthDate(profile.dateOfBirth);
  const time = parseBirthTime(profile.birthTime, profile.unknownBirthTime);
  const place = await resolvePlace(profile.placeOfBirth, profile.latitude, profile.longitude);

  const origin = new Origin({
    year: date.year,
    month: date.month,
    date: date.date,
    hour: time.hour,
    minute: time.minute,
    latitude: place.lat,
    longitude: place.lng,
  });

  const chart = buildChartFromOrigin(origin, profile.tradition);
  return {
    profile: {
      fullName: profile.fullName,
      dateOfBirth: profile.dateOfBirth,
      birthTime: profile.birthTime,
      unknownBirthTime: Boolean(profile.unknownBirthTime || time.approximate),
      placeOfBirth: place.label,
      latitude: place.lat,
      longitude: place.lng,
      tradition: chart.tradition,
    },
    chart,
    computedAt: new Date().toISOString(),
  };
}

async function createTransitSnapshot(profile) {
  const place = await resolvePlace(profile.placeOfBirth, profile.latitude, profile.longitude);
  const now = new Date();
  const origin = new Origin({
    year: now.getFullYear(),
    month: now.getMonth(),
    date: now.getDate(),
    hour: now.getHours(),
    minute: now.getMinutes(),
    latitude: place.lat,
    longitude: place.lng,
  });
  return buildChartFromOrigin(origin, profile.tradition);
}

const GUIDANCE_SYSTEM = `You are AllAstrologyAI, a serene multi-tradition astrology companion.
Tone: warm, poetic yet grounded, culturally respectful. Avoid generic horoscope clichés and tech buzzwords.
Use Title Case for headings. Prefer "Tradition", "Cosmic Map", and "AI Guide" terminology.
Always respond with valid JSON only.`;

async function generateDailyGuidance({ profile, natal, transit }) {
  const prompt = `Create today's guidance for this seeker.

Profile:
${JSON.stringify(profile, null, 2)}

Natal summary:
- Lagna: ${natal.lagna?.sign} ${natal.lagna?.degree}
- Moon nakshatra: ${natal.nakshatra?.name} pada ${natal.nakshatra?.pada}
- Sun: ${natal.sun?.sign} ${natal.sun?.degree}
- Venus: ${natal.venus?.sign} ${natal.venus?.degree}
- Tradition: ${natal.tradition} (${natal.ayanamsa})
- Lunar phase now: ${transit.lunarPhase?.detail} (${transit.lunarPhase?.illumination}% illum.)
- Transit Moon: ${transit.moon?.sign} ${transit.moon?.degree}
- Transit Sun: ${transit.sun?.sign} ${transit.sun?.degree}

Return JSON:
{
  "headline": "short poetic headline",
  "body": "2-3 sentence grounded guidance referencing real chart factors",
  "tag": "e.g. Rohini • Waxing",
  "focusAreas": ["Career", "Creativity"]
}`;

  const { json, text } = await generateText({
    prompt,
    systemInstruction: GUIDANCE_SYSTEM,
    temperature: 0.75,
  });

  if (json?.headline) {
    return {
      headline: json.headline,
      body: json.body,
      tag: json.tag || `${natal.nakshatra?.name} • ${transit.lunarPhase?.name}`,
      focusAreas: json.focusAreas || [],
    };
  }

  // Fallback without Gemini
  return {
    headline: 'Clarity arrives through quiet observation',
    body: `With ${natal.nakshatra?.name} Moon and ${natal.lagna?.sign || 'your'} Lagna active under a ${transit.lunarPhase?.name?.toLowerCase()} sky, anchor creative priorities before midday and delay urgent decisions.`,
    tag: `${natal.nakshatra?.name} • ${transit.lunarPhase?.name}`,
    focusAreas: ['Creativity', 'Home'],
    raw: text,
    fallback: true,
  };
}

async function generateGuideReply({ profile, natal, transit, message, history = [] }) {
  const prompt = `Continue as AllAstrologyAI Guide for tradition "${natal.tradition}".

Profile: ${profile.fullName}, ${profile.placeOfBirth}
Natal: Lagna ${natal.lagna?.sign}, Moon ${natal.nakshatra?.name}, Sun ${natal.sun?.sign}, Venus ${natal.venus?.sign}
Transit lunar phase: ${transit.lunarPhase?.detail}

Recent messages:
${history
  .slice(-6)
  .map((m) => `${m.role}: ${m.content}`)
  .join('\n')}

User: ${message}

Return JSON:
{
  "reply": "helpful tradition-aware answer in 2-4 sentences",
  "insightChip": "optional short timing tip or null",
  "traditionLabel": "${natal.tradition}"
}`;

  try {
    const { json, text } = await generateText({
      prompt,
      systemInstruction: GUIDANCE_SYSTEM,
      temperature: 0.7,
    });

    if (json?.reply) {
      return {
        reply: json.reply,
        insightChip: json.insightChip || null,
        traditionLabel: json.traditionLabel || natal.tradition,
      };
    }

    return {
      reply:
        text ||
        `Given your ${natal.lagna?.sign} Lagna and ${natal.nakshatra?.name} Moon, move with steadiness this week and favor tangible craft over urgency.`,
      insightChip: null,
      traditionLabel: natal.tradition,
      fallback: true,
    };
  } catch (err) {
    return {
      reply: `Given your ${natal.lagna?.sign || 'natal'} Lagna and ${natal.nakshatra?.name || 'current'} Moon, move with steadiness this week and favor tangible craft over urgency.`,
      insightChip: null,
      traditionLabel: natal.tradition,
      fallback: true,
      warning: err.message,
    };
  }
}

module.exports = {
  createNatalChart,
  createTransitSnapshot,
  generateDailyGuidance,
  generateGuideReply,
  traditionSettings,
  buildChartFromOrigin,
};
