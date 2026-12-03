// Nearby mosques proxy: queries OpenStreetMap via Overpass near the caller's
// coordinates and returns a small JSON list (no tiles, no Google key).

const DEFAULT_OVERPASS_URL = 'https://overpass-api.de/api/interpreter';
const DEFAULT_RADIUS_M = 2000;
const MIN_RADIUS_M = 100;
const MAX_RADIUS_M = 5000;
const MAX_RESULTS = 40;
const EARTH_RADIUS_M = 6371000;
const USER_AGENT = 'Bedug/1.0 (https://bedug.ardeman.com; mail@ardeman.com)';

function json(body, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: {
      'content-type': 'application/json; charset=utf-8',
      'cache-control': 'private, max-age=300',
    },
  });
}

/** Great-circle distance in metres (haversine). */
export function distanceMeters(lat1, lon1, lat2, lon2) {
  const toRad = (d) => (d * Math.PI) / 180;
  const dLat = toRad(lat2 - lat1);
  const dLon = toRad(lon2 - lon1);
  const a =
    Math.sin(dLat / 2) ** 2 +
    Math.cos(toRad(lat1)) * Math.cos(toRad(lat2)) * Math.sin(dLon / 2) ** 2;
  return 2 * EARTH_RADIUS_M * Math.asin(Math.min(1, Math.sqrt(a)));
}

/**
 * @returns {{ lat: number, lon: number, radiusMeters: number } | { error: string }}
 */
export function parseMosquesQuery(searchParams) {
  const lat = Number(searchParams.get('lat'));
  const lon = Number(searchParams.get('lon'));
  if (!Number.isFinite(lat) || lat < -90 || lat > 90) {
    return { error: 'bad_request' };
  }
  if (!Number.isFinite(lon) || lon < -180 || lon > 180) {
    return { error: 'bad_request' };
  }
  const rawRadius = searchParams.get('radiusMeters');
  let radiusMeters = DEFAULT_RADIUS_M;
  if (rawRadius != null && rawRadius !== '') {
    const n = Number(rawRadius);
    if (!Number.isFinite(n)) return { error: 'bad_request' };
    radiusMeters = n;
  }
  radiusMeters = Math.round(
    Math.min(MAX_RADIUS_M, Math.max(MIN_RADIUS_M, radiusMeters)),
  );
  return { lat, lon, radiusMeters };
}

/** Overpass QL for Muslim places of worship around a point. */
export function buildOverpassQl(lat, lon, radiusMeters) {
  const r = Math.round(radiusMeters);
  const around = `around:${r},${lat},${lon}`;
  return `[out:json][timeout:25];
(
  node["amenity"="place_of_worship"]["religion"="muslim"](${around});
  way["amenity"="place_of_worship"]["religion"="muslim"](${around});
  relation["amenity"="place_of_worship"]["religion"="muslim"](${around});
);
out center;`;
}

function elementCoords(el) {
  if (typeof el.lat === 'number' && typeof el.lon === 'number') {
    return { lat: el.lat, lon: el.lon };
  }
  const c = el.center;
  if (c && typeof c.lat === 'number' && typeof c.lon === 'number') {
    return { lat: c.lat, lon: c.lon };
  }
  return null;
}

/**
 * Maps an Overpass `elements` array to sorted mosque rows.
 * @param {unknown[]} elements
 * @param {number} originLat
 * @param {number} originLon
 */
export function mapMosqueElements(elements, originLat, originLon) {
  const list = [];
  const seen = new Set();
  for (const el of elements || []) {
    if (!el || typeof el !== 'object') continue;
    const coords = elementCoords(el);
    if (!coords) continue;
    const id = `${el.type || 'n'}/${el.id}`;
    if (seen.has(id)) continue;
    seen.add(id);
    const tags = el.tags || {};
    const name =
      typeof tags.name === 'string' && tags.name.trim()
        ? tags.name.trim()
        : null;
    const distance = Math.round(
      distanceMeters(originLat, originLon, coords.lat, coords.lon),
    );
    list.push({
      id,
      name,
      lat: coords.lat,
      lon: coords.lon,
      distanceMeters: distance,
    });
  }
  list.sort((a, b) => a.distanceMeters - b.distanceMeters);
  return list.slice(0, MAX_RESULTS);
}

async function queryOverpass(env, ql) {
  const url = env.OVERPASS_URL || DEFAULT_OVERPASS_URL;
  const controller = new AbortController();
  const timer = setTimeout(() => controller.abort(), 28_000);
  try {
    const response = await fetch(url, {
      method: 'POST',
      headers: {
        'content-type': 'application/x-www-form-urlencoded; charset=UTF-8',
        'user-agent': USER_AGENT,
      },
      body: `data=${encodeURIComponent(ql)}`,
      signal: controller.signal,
    });
    if (!response.ok) {
      throw new Error(`overpass_${response.status}`);
    }
    return await response.json();
  } finally {
    clearTimeout(timer);
  }
}

/**
 * Handles GET /api/mosques.
 * @returns {Promise<Response | null>} null when the path is not mosques.
 */
export async function handleMosques(request, env, url = new URL(request.url)) {
  if (!url.pathname.startsWith('/api/mosques')) return null;
  if (url.pathname !== '/api/mosques') {
    return json({ error: 'not_found' }, 404);
  }
  if (request.method !== 'GET') {
    return json({ error: 'method_not_allowed' }, 405);
  }

  const parsed = parseMosquesQuery(url.searchParams);
  if ('error' in parsed) {
    return json({ error: parsed.error }, 400);
  }

  try {
    const ql = buildOverpassQl(parsed.lat, parsed.lon, parsed.radiusMeters);
    const body = await queryOverpass(env, ql);
    const mosques = mapMosqueElements(
      body?.elements || [],
      parsed.lat,
      parsed.lon,
    );
    return json({ mosques, radiusMeters: parsed.radiusMeters });
  } catch (err) {
    const message = err instanceof Error ? err.message : 'error';
    if (message === 'AbortError' || err?.name === 'AbortError') {
      return json({ error: 'timeout' }, 504);
    }
    return json({ error: 'upstream', detail: message }, 502);
  }
}
