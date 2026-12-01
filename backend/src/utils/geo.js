/** Lightweight city → lat/lng lookup with Nominatim fallback. */

const CITY_COORDS = {
  'san francisco': { lat: 37.7749, lng: -122.4194, label: 'San Francisco, CA' },
  'san francisco, ca': { lat: 37.7749, lng: -122.4194, label: 'San Francisco, CA' },
  'new york': { lat: 40.7128, lng: -74.006, label: 'New York, NY' },
  'london': { lat: 51.5074, lng: -0.1278, label: 'London, UK' },
  'delhi': { lat: 28.6139, lng: 77.209, label: 'Delhi, India' },
  'mumbai': { lat: 19.076, lng: 72.8777, label: 'Mumbai, India' },
  'lahore': { lat: 31.5204, lng: 74.3587, label: 'Lahore, Pakistan' },
  'karachi': { lat: 24.8607, lng: 67.0011, label: 'Karachi, Pakistan' },
  'dubai': { lat: 25.2048, lng: 55.2708, label: 'Dubai, UAE' },
  'tokyo': { lat: 35.6762, lng: 139.6503, label: 'Tokyo, Japan' },
  'los angeles': { lat: 34.0522, lng: -118.2437, label: 'Los Angeles, CA' },
  'chicago': { lat: 41.8781, lng: -87.6298, label: 'Chicago, IL' },
  'toronto': { lat: 43.6532, lng: -79.3832, label: 'Toronto, Canada' },
  'sydney': { lat: -33.8688, lng: 151.2093, label: 'Sydney, Australia' },
};

async function resolvePlace(placeOfBirth, latitude, longitude) {
  if (typeof latitude === 'number' && typeof longitude === 'number') {
    return {
      lat: latitude,
      lng: longitude,
      label: placeOfBirth || `${latitude.toFixed(4)}, ${longitude.toFixed(4)}`,
    };
  }

  const key = String(placeOfBirth || '')
    .trim()
    .toLowerCase();
  if (CITY_COORDS[key]) return CITY_COORDS[key];

  // Partial match
  const partial = Object.entries(CITY_COORDS).find(([k]) => key.includes(k) || k.includes(key));
  if (partial) return partial[1];

  // Nominatim fallback
  try {
    const q = encodeURIComponent(placeOfBirth || '');
    const res = await fetch(
      `https://nominatim.openstreetmap.org/search?q=${q}&format=json&limit=1`,
      {
        headers: {
          'User-Agent': 'AllAstrologyAI/1.0 (astrology companion)',
        },
      }
    );
    if (res.ok) {
      const data = await res.json();
      if (data?.[0]) {
        return {
          lat: Number(data[0].lat),
          lng: Number(data[0].lon),
          label: data[0].display_name?.split(',').slice(0, 2).join(',').trim() || placeOfBirth,
        };
      }
    }
  } catch {
    // fall through
  }

  // Default: San Francisco (demo profile)
  return { lat: 37.7749, lng: -122.4194, label: placeOfBirth || 'San Francisco, CA' };
}

module.exports = { resolvePlace };
