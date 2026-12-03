import assert from 'node:assert/strict';
import test from 'node:test';

import {
  audioUrlFromAyahResponse,
  mapRecitations,
  handleMurattal,
  resetMurattalTokenCache,
} from '../site/murattal.js';

test('relative ayah URLs resolve against the Quran CDN', () => {
  assert.equal(
    audioUrlFromAyahResponse({
      audio_files: [{ url: 'Alafasy/mp3/001001.mp3' }],
    }),
    'https://audio.qurancdn.com/Alafasy/mp3/001001.mp3',
  );
  assert.equal(
    audioUrlFromAyahResponse({
      audio_files: [
        { url: 'https://verses.quran.foundation/Alafasy/mp3/001001.mp3' },
      ],
    }),
    'https://verses.quran.foundation/Alafasy/mp3/001001.mp3',
  );
  assert.equal(audioUrlFromAyahResponse({ audio_files: [] }), null);
});

test('recitations map keeps string ids and names', () => {
  assert.deepEqual(
    mapRecitations({
      recitations: [
        { id: 7, reciter_name: 'Mishari Rashid al-Afasy', style: 'Murattal' },
      ],
    }),
    [{ id: '7', reciterName: 'Mishari Rashid al-Afasy', style: 'Murattal' }],
  );
});

test('murattal routes reject bad query and missing secrets', async () => {
  resetMurattalTokenCache();
  const bad = await handleMurattal(
    new Request('https://bedug.ardeman.com/api/murattal/ayah?recitationId=x&surah=1&ayah=1'),
    {},
  );
  assert.equal(bad.status, 400);

  const missing = await handleMurattal(
    new Request(
      'https://bedug.ardeman.com/api/murattal/ayah?recitationId=7&surah=1&ayah=1',
    ),
    {},
  );
  assert.equal(missing.status, 503);
  const body = await missing.json();
  assert.equal(body.error, 'misconfigured');

  assert.equal(
    await handleMurattal(new Request('https://bedug.ardeman.com/other'), {}),
    null,
  );
});
