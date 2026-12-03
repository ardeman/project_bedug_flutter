// Quran Foundation murattal proxy: Worker holds QF client credentials and
// returns only absolute audio URLs to the app (never the secret).

const AUDIO_CDN = 'https://audio.qurancdn.com/';

/** @type {{ token: string, expiresAt: number } | null} */
let cachedToken = null;
/** @type {Promise<string> | null} */
let tokenInFlight = null;

function qfEnv(env) {
  const mode = (env.QF_ENV || 'production').toLowerCase();
  if (mode === 'prelive') {
    return {
      auth: 'https://prelive-oauth2.quran.foundation',
      api: 'https://apis-prelive.quran.foundation',
    };
  }
  return {
    auth: 'https://oauth2.quran.foundation',
    api: 'https://apis.quran.foundation',
  };
}

function json(body, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: {
      'content-type': 'application/json; charset=utf-8',
      'cache-control': 'private, max-age=300',
    },
  });
}

function absoluteAudioUrl(url) {
  if (!url) return null;
  if (/^https?:\/\//i.test(url)) return url;
  return AUDIO_CDN + String(url).replace(/^\//, '');
}

async function fetchAccessToken(env) {
  const id = env.QF_CLIENT_ID;
  const secret = env.QF_CLIENT_SECRET;
  if (!id || !secret) {
    throw new Error('missing_qf_credentials');
  }
  const { auth } = qfEnv(env);
  // New Backend apps use granular scopes; older credentials use `content`.
  const scope = env.QF_SCOPE || 'content.audio.read';
  const basic = btoa(`${id}:${secret}`);
  const response = await fetch(`${auth}/oauth2/token`, {
    method: 'POST',
    headers: {
      authorization: `Basic ${basic}`,
      'content-type': 'application/x-www-form-urlencoded',
    },
    body: `grant_type=client_credentials&scope=${encodeURIComponent(scope)}`,
  });
  if (!response.ok) {
    // Retry once with the legacy `content` scope when granular is rejected.
    if (response.status === 400 && scope !== 'content') {
      const legacy = await fetch(`${auth}/oauth2/token`, {
        method: 'POST',
        headers: {
          authorization: `Basic ${basic}`,
          'content-type': 'application/x-www-form-urlencoded',
        },
        body: 'grant_type=client_credentials&scope=content',
      });
      if (!legacy.ok) {
        throw new Error(`qf_token_${legacy.status}`);
      }
      const legacyBody = await legacy.json();
      return {
        token: legacyBody.access_token,
        expiresIn: Number(legacyBody.expires_in) || 3600,
      };
    }
    throw new Error(`qf_token_${response.status}`);
  }
  const body = await response.json();
  return {
    token: body.access_token,
    expiresIn: Number(body.expires_in) || 3600,
  };
}

async function accessToken(env) {
  const now = Date.now();
  if (cachedToken && cachedToken.expiresAt > now + 30_000) {
    return cachedToken.token;
  }
  if (tokenInFlight) return tokenInFlight;
  tokenInFlight = (async () => {
    try {
      const { token, expiresIn } = await fetchAccessToken(env);
      cachedToken = { token, expiresAt: Date.now() + expiresIn * 1000 };
      return token;
    } finally {
      tokenInFlight = null;
    }
  })();
  return tokenInFlight;
}

async function qfGet(env, path) {
  const { api } = qfEnv(env);
  const token = await accessToken(env);
  const response = await fetch(`${api}/content/api/v4${path}`, {
    headers: {
      'x-auth-token': token,
      'x-client-id': env.QF_CLIENT_ID,
      accept: 'application/json',
    },
  });
  if (response.status === 401) {
    cachedToken = null;
    const retryToken = await accessToken(env);
    const retry = await fetch(`${api}/content/api/v4${path}`, {
      headers: {
        'x-auth-token': retryToken,
        'x-client-id': env.QF_CLIENT_ID,
        accept: 'application/json',
      },
    });
    if (!retry.ok) throw new Error(`qf_api_${retry.status}`);
    return retry.json();
  }
  if (!response.ok) throw new Error(`qf_api_${response.status}`);
  return response.json();
}

/** Absolute CDN URL for one ayah, or null when QF returns nothing. */
export function audioUrlFromAyahResponse(body) {
  const files = body?.audio_files || body?.audioFiles || [];
  const first = files[0];
  if (!first) return null;
  return absoluteAudioUrl(first.audioUrl || first.audio_url || first.url);
}

export function mapRecitations(body) {
  const list = body?.recitations || [];
  return list.map((r) => ({
    id: String(r.id),
    reciterName: r.reciter_name || r.reciterName || '',
    style: r.style || null,
  }));
}

/**
 * Handles GET /api/murattal/ayah and GET /api/murattal/recitations.
 * @returns {Promise<Response | null>} null when the path is not murattal.
 */
export async function handleMurattal(request, env, url = new URL(request.url)) {
  if (!url.pathname.startsWith('/api/murattal')) return null;
  if (request.method !== 'GET') {
    return json({ error: 'method_not_allowed' }, 405);
  }

  try {
    if (url.pathname === '/api/murattal/recitations') {
      const body = await qfGet(env, '/resources/recitations');
      return json({ recitations: mapRecitations(body) });
    }

    if (url.pathname === '/api/murattal/ayah') {
      const recitationId = url.searchParams.get('recitationId') || '';
      const surah = url.searchParams.get('surah') || '';
      const ayah = url.searchParams.get('ayah') || '';
      if (!/^\d+$/.test(recitationId) || !/^\d+$/.test(surah) || !/^\d+$/.test(ayah)) {
        return json({ error: 'bad_request' }, 400);
      }
      const verseKey = `${surah}:${ayah}`;
      const body = await qfGet(
        env,
        `/recitations/${recitationId}/by_ayah/${encodeURIComponent(verseKey)}`,
      );
      const audioUrl = audioUrlFromAyahResponse(body);
      if (!audioUrl) return json({ error: 'not_found' }, 404);
      return json({ audioUrl, verseKey, recitationId });
    }

    return json({ error: 'not_found' }, 404);
  } catch (err) {
    const message = err instanceof Error ? err.message : 'error';
    if (message === 'missing_qf_credentials') {
      return json({ error: 'misconfigured' }, 503);
    }
    return json({ error: 'upstream', detail: message }, 502);
  }
}

/** Test helper to clear the process-wide token cache. */
export function resetMurattalTokenCache() {
  cachedToken = null;
  tokenInFlight = null;
}
