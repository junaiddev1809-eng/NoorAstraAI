/**
 * Parse flexible birth date/time strings used by the Flutter UI.
 * Supports: "May 14, 1994", "1994-05-14", "06:42 AM", "12:00 PM (Solar Noon)"
 */

const MONTHS = {
  jan: 0, january: 0,
  feb: 1, february: 1,
  mar: 2, march: 2,
  apr: 3, april: 3,
  may: 4,
  jun: 5, june: 5,
  jul: 6, july: 6,
  aug: 7, august: 7,
  sep: 8, sept: 8, september: 8,
  oct: 9, october: 9,
  nov: 10, november: 10,
  dec: 11, december: 11,
};

function parseBirthDate(input) {
  if (!input) throw new Error('Date of birth is required');
  const s = String(input).trim();

  // ISO-ish YYYY-MM-DD
  const iso = s.match(/^(\d{4})-(\d{1,2})-(\d{1,2})$/);
  if (iso) {
    return {
      year: Number(iso[1]),
      month: Number(iso[2]) - 1,
      date: Number(iso[3]),
    };
  }

  // May 14, 1994
  const named = s.match(/^([A-Za-z]+)\s+(\d{1,2}),?\s+(\d{4})$/);
  if (named) {
    const month = MONTHS[named[1].toLowerCase()];
    if (month == null) throw new Error(`Unknown month: ${named[1]}`);
    return {
      year: Number(named[3]),
      month,
      date: Number(named[2]),
    };
  }

  // MM/DD/YYYY
  const slash = s.match(/^(\d{1,2})\/(\d{1,2})\/(\d{4})$/);
  if (slash) {
    return {
      year: Number(slash[3]),
      month: Number(slash[1]) - 1,
      date: Number(slash[2]),
    };
  }

  const d = new Date(s);
  if (Number.isNaN(d.getTime())) throw new Error(`Could not parse date: ${input}`);
  return {
    year: d.getFullYear(),
    month: d.getMonth(),
    date: d.getDate(),
  };
}

function parseBirthTime(input, unknownTime = false) {
  if (unknownTime || !input) {
    return { hour: 12, minute: 0, approximate: true };
  }
  const s = String(input).trim();

  // 06:42 AM / 6:42 pm
  const m = s.match(/^(\d{1,2}):(\d{2})\s*(AM|PM)?/i);
  if (m) {
    let hour = Number(m[1]);
    const minute = Number(m[2]);
    const meridiem = m[3]?.toUpperCase();
    if (meridiem === 'PM' && hour < 12) hour += 12;
    if (meridiem === 'AM' && hour === 12) hour = 0;
    return { hour, minute, approximate: /solar noon/i.test(s) };
  }

  // 24h HH:MM
  const h24 = s.match(/^(\d{1,2}):(\d{2})$/);
  if (h24) {
    return { hour: Number(h24[1]), minute: Number(h24[2]), approximate: false };
  }

  return { hour: 12, minute: 0, approximate: true };
}

module.exports = { parseBirthDate, parseBirthTime };
