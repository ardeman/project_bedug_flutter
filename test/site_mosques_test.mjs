import assert from 'node:assert/strict';
import test from 'node:test';

import {
  buildOverpassQl,
  distanceMeters,
  handleMosques,
  mapMosqueElements,
  parseMosquesQuery,
} from '../site/mosques.js';

test('parseMosquesQuery rejects bad coords and clamps radius', () => {
  assert.deepEqual(parseMosquesQuery(new URLSearchParams('lat=x&lon=106')), {
    error: 'bad_request',
  });
  assert.deepEqual(parseMosquesQuery(new URLSearchParams('lat=-6.2&lon=200')), {
    error: 'bad_request',
  });
  const defaults = parseMosquesQuery(
    new URLSearchParams('lat=-6.2088&lon=106.8456'),
  );
  assert.equal(defaults.radiusMeters, 2000);
  const clamped = parseMosquesQuery(
    new URLSearchParams('lat=-6.2&lon=106.8&radiusMeters=99999'),
  );
  assert.equal(clamped.radiusMeters, 5000);
  const floor = parseMosquesQuery(
    new URLSearchParams('lat=-6.2&lon=106.8&radiusMeters=1'),
  );
  assert.equal(floor.radiusMeters, 100);
});

test('buildOverpassQl asks for muslim places of worship around the point', () => {
  const ql = buildOverpassQl(-6.2088, 106.8456, 2000);
  assert.match(ql, /amenity"="place_of_worship"/);
  assert.match(ql, /religion"="muslim"/);
  assert.match(ql, /around:2000,-6\.2088,106\.8456/);
  assert.match(ql, /out center/);
});

test('mapMosqueElements sorts by distance and drops duplicates', () => {
  const originLat = -6.2;
  const originLon = 106.8;
  const rows = mapMosqueElements(
    [
      {
        type: 'node',
        id: 1,
        lat: -6.21,
        lon: 106.81,
        tags: { name: 'Far' },
      },
      {
        type: 'way',
        id: 2,
        center: { lat: -6.201, lon: 106.801 },
        tags: { name: 'Near' },
      },
      {
        type: 'node',
        id: 1,
        lat: -6.21,
        lon: 106.81,
        tags: { name: 'Far dup' },
      },
      {
        type: 'node',
        id: 3,
        lat: -6.205,
        lon: 106.805,
        tags: {},
      },
    ],
    originLat,
    originLon,
  );
  assert.equal(rows.length, 3);
  assert.equal(rows[0].name, 'Near');
  assert.equal(rows[1].name, null);
  assert.equal(rows[2].name, 'Far');
  assert.ok(rows[0].distanceMeters <= rows[1].distanceMeters);
  assert.ok(rows[1].distanceMeters <= rows[2].distanceMeters);
});

test('distanceMeters is zero at the same point', () => {
  assert.equal(distanceMeters(-6.2, 106.8, -6.2, 106.8), 0);
});

test('mosques routes reject bad query and ignore other paths', async () => {
  const bad = await handleMosques(
    new Request('https://bedug.ardeman.com/api/mosques?lat=x&lon=106'),
    {},
  );
  assert.equal(bad.status, 400);

  assert.equal(
    await handleMosques(new Request('https://bedug.ardeman.com/other'), {}),
    null,
  );

  const missing = await handleMosques(
    new Request('https://bedug.ardeman.com/api/mosques/extra'),
    {},
  );
  assert.equal(missing.status, 404);
});
