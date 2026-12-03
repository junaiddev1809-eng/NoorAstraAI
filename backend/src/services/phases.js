const { createNatalChart, createTransitSnapshot } = require('./astrology');

const WEEKDAY = ['Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday'];

function planetaryDayRuler(date) {
  // Classical Chaldean weekday rulers
  const rulers = ['Sun', 'Moon', 'Mars', 'Mercury', 'Jupiter', 'Venus', 'Saturn'];
  return rulers[date.getDay()];
}

function localSolarWindows(now) {
  // Approximate civil windows — not precise sunrise without ephemeris location math.
  const hour = now.getHours();
  const windows = [
    {
      id: 'dawn',
      label: 'Dawn Focus',
      startHour: 5,
      endHour: 9,
      theme: 'Intention & quiet planning',
    },
    {
      id: 'midday',
      label: 'Midday Momentum',
      startHour: 9,
      endHour: 15,
      theme: 'Visible work & conversations',
    },
    {
      id: 'dusk',
      label: 'Dusk Integration',
      startHour: 15,
      endHour: 20,
      theme: 'Review, repair, soft closings',
    },
    {
      id: 'night',
      label: 'Night Rest',
      startHour: 20,
      endHour: 5,
      theme: 'Dream, restore, release',
    },
  ];

  return windows.map((w) => {
    let active = false;
    if (w.startHour < w.endHour) {
      active = hour >= w.startHour && hour < w.endHour;
    } else {
      active = hour >= w.startHour || hour < w.endHour;
    }
    return { ...w, active };
  });
}

function traditionPhaseCopy(tradition, transit, natal) {
  const phase = transit.lunarPhase?.detail || transit.lunarPhase?.name || 'Lunar phase';
  const moon = transit.moon?.sign || '—';
  if (/Hindu|Vedic/i.test(tradition)) {
    return {
      title: 'Tithi & Chandra Rhythm',
      body: `${natal.nakshatra?.name || 'Your'} natal Moon meets a ${phase.toLowerCase()} sky with transit Moon in ${moon}. Favor steady, tangible moves before emotional spikes.`,
    };
  }
  if (/Islamic|Lunar/i.test(tradition)) {
    return {
      title: 'Lunar Timing',
      body: `Under a ${phase.toLowerCase()} Moon in ${moon}, keep intentions clear and speech measured — lunar mansions favor sincerity over haste.`,
    };
  }
  if (/Chinese|BaZi/i.test(tradition)) {
    return {
      title: 'Day Master Weather',
      body: `Today’s elemental weather is colored by a ${phase.toLowerCase()} Moon in ${moon}. Balance output with rest; protect your Qi in crowded hours.`,
    };
  }
  return {
    title: 'Lunar & Solar Hours',
    body: `A ${phase.toLowerCase()} Moon in ${moon} sets the emotional tempo. Use solar daylight for outreach and evening for integration.`,
  };
}

async function buildDailyPhases(profile) {
  const natalBundle = await createNatalChart(profile);
  const transit = await createTransitSnapshot(natalBundle.profile);
  const now = new Date();
  const tradition = natalBundle.chart.tradition;
  const copy = traditionPhaseCopy(tradition, transit, natalBundle.chart);
  const windows = localSolarWindows(now);
  const active = windows.find((w) => w.active) || windows[0];

  return {
    tradition,
    generatedAt: now.toISOString(),
    calendar: {
      weekday: WEEKDAY[now.getDay()],
      dateLabel: now.toLocaleDateString('en-GB', {
        day: 'numeric',
        month: 'short',
        year: 'numeric',
      }),
      planetaryDay: planetaryDayRuler(now),
    },
    lunar: {
      phase: transit.lunarPhase?.name,
      detail: transit.lunarPhase?.detail,
      illumination: transit.lunarPhase?.illumination,
      moonSign: transit.moon?.sign,
      moonDegree: transit.moon?.degree,
      sunSign: transit.sun?.sign,
    },
    natalAnchor: {
      rising: natalBundle.chart.lagna?.sign,
      moon: natalBundle.chart.moon?.sign,
      nakshatra: natalBundle.chart.nakshatra?.name,
      sun: natalBundle.chart.sun?.sign,
    },
    guidance: copy,
    windows,
    activeWindow: active,
    doList: [
      active.theme,
      `Lean into ${transit.lunarPhase?.name || 'lunar'} pacing`,
      `Notice Moon-in-${transit.moon?.sign || 'sky'} moods without overreacting`,
    ],
    dontList: [
      'Force major decisions in low-energy windows',
      'Ignore body cues around dusk fatigue',
      'Compare your timing to someone else’s chart',
    ],
  };
}

module.exports = { buildDailyPhases };
