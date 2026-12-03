const { createNatalChart } = require('./astrology');
const { generateText } = require('./gemini');

const SIGN_ELEMENTS = {
  Aries: 'Fire',
  Leo: 'Fire',
  Sagittarius: 'Fire',
  Taurus: 'Earth',
  Virgo: 'Earth',
  Capricorn: 'Earth',
  Gemini: 'Air',
  Libra: 'Air',
  Aquarius: 'Air',
  Cancer: 'Water',
  Scorpio: 'Water',
  Pisces: 'Water',
};

const ELEMENT_SCORE = {
  Fire: { Fire: 78, Air: 86, Earth: 52, Water: 48 },
  Earth: { Earth: 80, Water: 84, Fire: 52, Air: 50 },
  Air: { Air: 76, Fire: 86, Water: 54, Earth: 50 },
  Water: { Water: 82, Earth: 84, Air: 54, Fire: 48 },
};

const CHINESE_ANIMALS = [
  'Rat',
  'Ox',
  'Tiger',
  'Rabbit',
  'Dragon',
  'Snake',
  'Horse',
  'Goat',
  'Monkey',
  'Rooster',
  'Dog',
  'Pig',
];

const CHINESE_AFFINITY = {
  Rat: ['Dragon', 'Monkey', 'Ox'],
  Ox: ['Snake', 'Rooster', 'Rat'],
  Tiger: ['Horse', 'Dog', 'Pig'],
  Rabbit: ['Goat', 'Pig', 'Dog'],
  Dragon: ['Rat', 'Monkey', 'Rooster'],
  Snake: ['Ox', 'Rooster', 'Monkey'],
  Horse: ['Tiger', 'Dog', 'Goat'],
  Goat: ['Rabbit', 'Pig', 'Horse'],
  Monkey: ['Rat', 'Dragon', 'Snake'],
  Rooster: ['Ox', 'Snake', 'Dragon'],
  Dog: ['Tiger', 'Horse', 'Rabbit'],
  Pig: ['Rabbit', 'Goat', 'Tiger'],
};

function chineseAnimal(year) {
  // 1900 was Rat
  const idx = ((year - 1900) % 12 + 12) % 12;
  return CHINESE_ANIMALS[idx];
}

function angleDiff(a, b) {
  let d = Math.abs(a - b) % 360;
  if (d > 180) d = 360 - d;
  return d;
}

function aspectScore(lonA, lonB) {
  if (lonA == null || lonB == null) return 55;
  const d = angleDiff(lonA, lonB);
  const targets = [
    [0, 12, 92],
    [60, 8, 84],
    [90, 8, 48],
    [120, 8, 90],
    [180, 10, 42],
  ];
  let best = 58;
  for (const [target, orb, score] of targets) {
    if (Math.abs(d - target) <= orb) {
      const closeness = 1 - Math.abs(d - target) / orb;
      best = Math.max(best, Math.round(score * (0.75 + 0.25 * closeness)));
    }
  }
  return best;
}

function elementBlend(signA, signB) {
  const e1 = SIGN_ELEMENTS[signA] || 'Air';
  const e2 = SIGN_ELEMENTS[signB] || 'Air';
  return {
    elements: [e1, e2],
    score: ELEMENT_SCORE[e1]?.[e2] ?? 60,
  };
}

function vedicMoonScore(nakA, nakB) {
  if (!nakA || !nakB) return { score: 60, detail: 'Moon nakshatra unavailable' };
  const diff = Math.abs((nakA.index ?? 0) - (nakB.index ?? 0));
  const tara = Math.min(diff, 27 - diff);
  // Rough Tara-style friendliness: closer harmonic bands score higher
  let score = 62;
  if ([0, 1, 2].includes(tara)) score = 88;
  else if ([3, 4].includes(tara)) score = 74;
  else if ([5, 6].includes(tara)) score = 58;
  else score = 50;
  return {
    score,
    detail: `${nakA.name} ↔ ${nakB.name} (span ${tara})`,
  };
}

function islamicLunarScore(moonA, moonB) {
  const mansions = 28;
  const idx = (lon) => Math.floor((((lon % 360) + 360) % 360) / (360 / mansions));
  if (moonA?.absoluteDegree == null || moonB?.absoluteDegree == null) {
    return { score: 60, detail: 'Lunar mansions approximate' };
  }
  const a = idx(moonA.absoluteDegree);
  const b = idx(moonB.absoluteDegree);
  const span = Math.min(Math.abs(a - b), mansions - Math.abs(a - b));
  const score = span <= 3 ? 86 : span <= 7 ? 70 : span <= 11 ? 56 : 48;
  return {
    score,
    detail: `Lunar mansions ${a + 1} ↔ ${b + 1}`,
  };
}

function chineseScore(yearA, yearB) {
  const animalA = chineseAnimal(yearA);
  const animalB = chineseAnimal(yearB);
  const friends = CHINESE_AFFINITY[animalA] || [];
  let score = 58;
  if (animalA === animalB) score = 72;
  else if (friends.includes(animalB)) score = 88;
  else score = 52;
  return { score, detail: `${animalA} ↔ ${animalB}` };
}

function clampScore(n) {
  return Math.max(28, Math.min(98, Math.round(n)));
}

function labelForScore(score) {
  if (score >= 85) return 'Highly Harmonious';
  if (score >= 72) return 'Strong Bond';
  if (score >= 58) return 'Constructive Chemistry';
  if (score >= 45) return 'Growth Edge';
  return 'Challenging Dynamic';
}

async function computeCompatibility({ you, other, tradition }) {
  const a = await createNatalChart({ ...you, tradition: tradition || you.tradition });
  const b = await createNatalChart({ ...other, tradition: tradition || other.tradition || you.tradition });
  const usedTradition = a.chart.tradition;

  const sunBlend = elementBlend(a.chart.sun?.sign, b.chart.sun?.sign);
  const moonBlend = elementBlend(a.chart.moon?.sign, b.chart.moon?.sign);
  const venusBlend = elementBlend(a.chart.venus?.sign, b.chart.venus?.sign);
  const sunAspect = aspectScore(a.chart.sun?.absoluteDegree, b.chart.sun?.absoluteDegree);
  const moonAspect = aspectScore(a.chart.moon?.absoluteDegree, b.chart.moon?.absoluteDegree);
  const venusAspect = aspectScore(a.chart.venus?.absoluteDegree, b.chart.venus?.absoluteDegree);

  const factors = [
    { key: 'sunElements', label: 'Sun Element Blend', score: sunBlend.score, detail: `${sunBlend.elements.join(' / ')}` },
    { key: 'moonElements', label: 'Moon Element Blend', score: moonBlend.score, detail: `${moonBlend.elements.join(' / ')}` },
    { key: 'venusElements', label: 'Venus Style', score: venusBlend.score, detail: `${venusBlend.elements.join(' / ')}` },
    { key: 'sunAspect', label: 'Sun Synastry', score: sunAspect, detail: 'Core identity resonance' },
    { key: 'moonAspect', label: 'Moon Synastry', score: moonAspect, detail: 'Emotional timing' },
    { key: 'venusAspect', label: 'Venus Synastry', score: venusAspect, detail: 'Affection & values' },
  ];

  let traditionFactor = null;
  if (/Hindu|Vedic/i.test(usedTradition)) {
    traditionFactor = {
      key: 'nakshatra',
      label: 'Nakshatra Affinity',
      ...vedicMoonScore(a.chart.nakshatra, b.chart.nakshatra),
    };
  } else if (/Islamic|Lunar/i.test(usedTradition)) {
    traditionFactor = {
      key: 'lunarMansion',
      label: 'Lunar Mansion Affinity',
      ...islamicLunarScore(a.chart.moon, b.chart.moon),
    };
  } else if (/Chinese|BaZi/i.test(usedTradition)) {
    const yA = parseInt(String(a.profile.dateOfBirth).match(/\d{4}/)?.[0] || '1990', 10);
    const yB = parseInt(String(b.profile.dateOfBirth).match(/\d{4}/)?.[0] || '1990', 10);
    traditionFactor = {
      key: 'animal',
      label: 'BaZi Animal Affinity',
      ...chineseScore(yA, yB),
    };
  } else {
    traditionFactor = {
      key: 'rising',
      label: 'Rising Chemistry',
      score: aspectScore(a.chart.lagna?.absoluteDegree, b.chart.lagna?.absoluteDegree),
      detail: `${a.chart.lagna?.sign || '—'} ↔ ${b.chart.lagna?.sign || '—'}`,
    };
  }
  factors.push(traditionFactor);

  const overall = clampScore(
    factors.reduce((sum, f) => sum + f.score, 0) / factors.length
  );

  let narrative = null;
  try {
    const { json } = await generateText({
      prompt: `Write a short worldwide-friendly compatibility note.
Tradition: ${usedTradition}
Person A: ${a.profile.fullName}, Sun ${a.chart.sun?.sign}, Moon ${a.chart.moon?.sign}, Rising ${a.chart.lagna?.sign}
Person B: ${b.profile.fullName}, Sun ${b.chart.sun?.sign}, Moon ${b.chart.moon?.sign}, Rising ${b.chart.lagna?.sign}
Overall score: ${overall}/100 (${labelForScore(overall)})
Factors: ${JSON.stringify(factors)}
Return JSON: {"headline":"...","body":"2-3 sentences","strengths":["..."],"watchouts":["..."]}`,
      systemInstruction:
        'You are AllAstrologyAI. Be culturally respectful, non-fatalistic, and avoid India-only framing unless tradition is Vedic. Valid JSON only.',
      temperature: 0.7,
    });
    if (json?.headline) narrative = json;
  } catch (_) {
    // soft fail
  }

  if (!narrative) {
    narrative = {
      headline: labelForScore(overall),
      body: `Your charts show a ${overall}/100 ${labelForScore(overall).toLowerCase()} under ${usedTradition}. Sun and Moon blends set the emotional weather; use the watch-outs as growth edges, not verdicts.`,
      strengths: factors
        .filter((f) => f.score >= 72)
        .slice(0, 3)
        .map((f) => f.label),
      watchouts: factors
        .filter((f) => f.score < 55)
        .slice(0, 2)
        .map((f) => f.label),
      fallback: true,
    };
  }

  return {
    tradition: usedTradition,
    score: overall,
    label: labelForScore(overall),
    factors,
    narrative,
    you: {
      name: a.profile.fullName,
      sun: a.chart.sun?.sign,
      moon: a.chart.moon?.sign,
      rising: a.chart.lagna?.sign,
      nakshatra: a.chart.nakshatra?.name,
    },
    other: {
      name: b.profile.fullName,
      sun: b.chart.sun?.sign,
      moon: b.chart.moon?.sign,
      rising: b.chart.lagna?.sign,
      nakshatra: b.chart.nakshatra?.name,
    },
  };
}

module.exports = { computeCompatibility };
