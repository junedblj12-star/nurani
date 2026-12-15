/**
 * Cloudflare Worker untuk aplikasi Nurani (Q-08 Audio Murottal).
 *
 * Tugas tunggal: memegang OAuth2 client credentials Quran Foundation secara aman
 * di environment variable server (QF_CLIENT_ID & QF_CLIENT_SECRET) dan menyediakan
 * endpoint publik `GET /recitations/{qariId}/surah/{n}` yang mengembalikan daftar
 * URL audio per ayat. Tidak menyimpan atau meng-host ulang rekaman audio.
 */

const DEFAULT_OAUTH_URL = 'https://oauth2.quran.foundation/oauth2/token';
const DEFAULT_API_BASE = 'https://apis.quran.foundation/content/api/v4';
const DEFAULT_AUDIO_CDN = 'https://verses.quran.foundation/';

const ALLOWED_QARIS = new Map([
  [7, 'Mishary Rashid Alafasy'],
  [2, 'Abdul Basit Abdus Samad (Murattal)'],
  [6, 'Mahmoud Khalil Al-Husary'],
  [3, 'Abdurrahman As-Sudais'],
]);

let cachedToken = null;
let cachedTokenExpiresAtMs = 0;

export function resetTokenCacheForTesting() {
  cachedToken = null;
  cachedTokenExpiresAtMs = 0;
}

function jsonResponse(payload, status = 200, extraHeaders = {}) {
  return new Response(JSON.stringify(payload), {
    status,
    headers: {
      'content-type': 'application/json; charset=utf-8',
      'access-control-allow-origin': '*',
      'access-control-allow-methods': 'GET, OPTIONS',
      ...extraHeaders,
    },
  });
}

export function resolveAudioUrl(rawUrl, cdnBase = DEFAULT_AUDIO_CDN) {
  if (!rawUrl || typeof rawUrl !== 'string') return '';
  if (rawUrl.startsWith('https://') || rawUrl.startsWith('http://')) {
    return rawUrl;
  }
  const normalizedBase = cdnBase.endsWith('/') ? cdnBase : `${cdnBase}/`;
  const normalizedPath = rawUrl.startsWith('/') ? rawUrl.slice(1) : rawUrl;
  return `${normalizedBase}${normalizedPath}`;
}

async function getAccessToken(env, fetchImpl) {
  const now = Date.now();
  if (cachedToken && now < cachedTokenExpiresAtMs) {
    return cachedToken;
  }

  const clientId = (env.QF_CLIENT_ID || '').trim();
  const clientSecret = (env.QF_CLIENT_SECRET || '').trim();
  if (!clientId || !clientSecret) {
    throw new Error('QF_CREDENTIALS_MISSING');
  }

  const oauthUrl = env.QF_OAUTH_URL || DEFAULT_OAUTH_URL;
  const basicAuth = btoa(`${clientId}:${clientSecret}`);
  const tokenResp = await fetchImpl(oauthUrl, {
    method: 'POST',
    headers: {
      authorization: `Basic ${basicAuth}`,
      'content-type': 'application/x-www-form-urlencoded',
    },
    body: 'grant_type=client_credentials&scope=content',
  });

  if (!tokenResp.ok) {
    throw new Error(`QF_OAUTH_HTTP_${tokenResp.status}`);
  }

  const tokenData = await tokenResp.json();
  if (!tokenData.access_token) {
    throw new Error('QF_OAUTH_NO_TOKEN');
  }

  const expiresInSec = Number(tokenData.expires_in || 3600);
  cachedToken = tokenData.access_token;
  cachedTokenExpiresAtMs = now + Math.max(60, expiresInSec - 60) * 1000;
  return cachedToken;
}

async function fetchChapterRecitation({ qariId, surahId, env, fetchImpl }) {
  const token = await getAccessToken(env, fetchImpl);
  const apiBase = (env.QF_API_BASE_URL || DEFAULT_API_BASE).replace(/\/+$/, '');
  const cdnBase = env.QF_AUDIO_CDN_BASE || DEFAULT_AUDIO_CDN;

  const ayahs = [];
  let page = 1;
  let totalPages = 1;

  while (page <= totalPages) {
    const url = `${apiBase}/recitations/${qariId}/by_chapter/${surahId}?per_page=300&page=${page}`;
    const resp = await fetchImpl(url, {
      method: 'GET',
      headers: {
        'x-auth-token': token,
        'x-client-id': env.QF_CLIENT_ID,
        accept: 'application/json',
      },
    });
    if (!resp.ok) {
      throw new Error(`QF_API_HTTP_${resp.status}`);
    }
    const body = await resp.json();
    const audioFiles = Array.isArray(body.audio_files) ? body.audio_files : [];
    for (const item of audioFiles) {
      const verseKey = String(item.verse_key || '');
      const parts = verseKey.split(':');
      const ayahNumber = Number.parseInt(parts[1] || '0', 10);
      const audioUrl = resolveAudioUrl(item.url, cdnBase);
      if (ayahNumber > 0 && audioUrl) {
        ayahs.push({
          ayah_number: ayahNumber,
          verse_key: verseKey,
          url: audioUrl,
        });
      }
    }
    const pagination = body.pagination || {};
    totalPages = Number(pagination.total_pages || 1);
    page += 1;
  }

  ayahs.sort((a, b) => a.ayah_number - b.ayah_number);
  return {
    qari_id: qariId,
    qari_name: ALLOWED_QARIS.get(qariId) || `Qari #${qariId}`,
    surah_id: surahId,
    source_name: 'Quran Foundation',
    ayahs,
  };
}

export async function handleRequest(request, env, fetchImpl = fetch) {
  if (request.method === 'OPTIONS') {
    return new Response(null, {
      status: 204,
      headers: {
        'access-control-allow-origin': '*',
        'access-control-allow-methods': 'GET, OPTIONS',
      },
    });
  }

  if (request.method !== 'GET') {
    return jsonResponse({ error: 'Method not allowed' }, 405);
  }

  const url = new URL(request.url);
  if (url.pathname === '/health') {
    return jsonResponse({
      status: 'ok',
      service: 'nurani-audio-backend',
      source: 'Quran Foundation',
    });
  }

  const match = /^\/recitations\/(\d+)\/surah\/(\d+)$/.exec(url.pathname);
  if (!match) {
    return jsonResponse(
      {
        error: 'Not found',
        expected: 'GET /recitations/{qariId}/surah/{surahId}',
      },
      404,
    );
  }

  const qariId = Number.parseInt(match[1], 10);
  const surahId = Number.parseInt(match[2], 10);
  if (surahId < 1 || surahId > 114) {
    return jsonResponse({ error: 'surahId harus antara 1 sampai 114' }, 400);
  }
  if (!ALLOWED_QARIS.has(qariId)) {
    return jsonResponse(
      {
        error: 'qariId tidak terdaftar',
        supported_qaris: Array.from(ALLOWED_QARIS.keys()),
      },
      400,
    );
  }

  try {
    const manifest = await fetchChapterRecitation({
      qariId,
      surahId,
      env,
      fetchImpl,
    });
    return jsonResponse(manifest, 200, {
      'cache-control': 'public, max-age=86400',
    });
  } catch (err) {
    const code = err instanceof Error ? err.message : 'UNKNOWN_ERROR';
    if (code === 'QF_CREDENTIALS_MISSING') {
      return jsonResponse(
        { error: 'Server belum dikonfigurasi dengan kredensial Quran Foundation.' },
        503,
      );
    }
    return jsonResponse({ error: 'Gagal mengambil daftar audio dari Quran Foundation', detail: code }, 502);
  }
}

export default {
  fetch(request, env) {
    return handleRequest(request, env, fetch);
  },
};
