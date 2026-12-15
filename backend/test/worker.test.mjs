import assert from 'node:assert/strict';
import test from 'node:test';
import {
  handleRequest,
  resetTokenCacheForTesting,
  resolveAudioUrl,
} from '../src/index.js';

test('resolveAudioUrl menggabungkan path relatif dengan CDN Quran Foundation', () => {
  assert.equal(
    resolveAudioUrl('Alafasy/mp3/001001.mp3'),
    'https://verses.quran.foundation/Alafasy/mp3/001001.mp3',
  );
  assert.equal(
    resolveAudioUrl('https://cdn.example/001001.mp3'),
    'https://cdn.example/001001.mp3',
  );
});

test('GET /recitations/7/surah/1 mengambil token OAuth (di-cache) dan mengembalikan daftar URL per ayat', async () => {
  resetTokenCacheForTesting();
  let oauthCalls = 0;
  let apiCalls = 0;

  const fakeFetch = async (url, init) => {
    if (String(url).includes('oauth2/token')) {
      oauthCalls += 1;
      assert.equal(init.method, 'POST');
      assert.ok(String(init.headers.authorization).startsWith('Basic '));
      return new Response(
        JSON.stringify({ access_token: 'tok_test_123', expires_in: 3600 }),
        { status: 200 },
      );
    }
    apiCalls += 1;
    assert.equal(init.headers['x-auth-token'], 'tok_test_123');
    assert.equal(init.headers['x-client-id'], 'client_id_test');
    return new Response(
      JSON.stringify({
        audio_files: [
          { verse_key: '1:2', url: 'Alafasy/mp3/001002.mp3' },
          { verse_key: '1:1', url: 'Alafasy/mp3/001001.mp3' },
        ],
        pagination: { total_pages: 1 },
      }),
      { status: 200 },
    );
  };

  const env = {
    QF_CLIENT_ID: 'client_id_test',
    QF_CLIENT_SECRET: 'client_secret_never_in_apk',
  };

  const resp1 = await handleRequest(
    new Request('https://worker.example/recitations/7/surah/1'),
    env,
    fakeFetch,
  );
  assert.equal(resp1.status, 200);
  const body1 = await resp1.json();
  assert.equal(body1.qari_id, 7);
  assert.equal(body1.surah_id, 1);
  assert.equal(body1.source_name, 'Quran Foundation');
  assert.equal(body1.ayahs.length, 2);
  assert.equal(body1.ayahs[0].ayah_number, 1);
  assert.equal(
    body1.ayahs[0].url,
    'https://verses.quran.foundation/Alafasy/mp3/001001.mp3',
  );

  // Permintaan kedua memakai cache token tanpa memanggil OAuth lagi
  const resp2 = await handleRequest(
    new Request('https://worker.example/recitations/7/surah/1'),
    env,
    fakeFetch,
  );
  assert.equal(resp2.status, 200);
  assert.equal(oauthCalls, 1);
  assert.equal(apiCalls, 2);
});

test('menolak surah di luar 1..114, qari tidak terdaftar, dan kredensial kosong', async () => {
  resetTokenCacheForTesting();
  const env = { QF_CLIENT_ID: 'id', QF_CLIENT_SECRET: 'sec' };

  const badSurah = await handleRequest(
    new Request('https://worker.example/recitations/7/surah/115'),
    env,
  );
  assert.equal(badSurah.status, 400);

  const badQari = await handleRequest(
    new Request('https://worker.example/recitations/999/surah/1'),
    env,
  );
  assert.equal(badQari.status, 400);

  const missingCreds = await handleRequest(
    new Request('https://worker.example/recitations/7/surah/1'),
    {},
  );
  assert.equal(missingCreds.status, 503);
});
