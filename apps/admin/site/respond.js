import { backend } from './config.generated.js';
import { messagePage } from './pages.js';

export { backend };

const HEADERS = {
  'content-type': 'text/html; charset=utf-8',
  'content-security-policy':
    "default-src 'none'; style-src 'self'; font-src 'self'; img-src 'self'; connect-src 'self'; " +
    "script-src 'self' https://www.youtube.com; frame-src https://www.youtube-nocookie.com; " +
    "form-action 'self'; base-uri 'none'; frame-ancestors 'none'",
  // YouTube's player refuses to play without a referrer.
  'referrer-policy': 'strict-origin-when-cross-origin',
  'x-content-type-options': 'nosniff',
};

export const html = (body, { status = 200, cache = true } = {}) =>
  new Response(body, {
    status,
    headers: { ...HEADERS, 'cache-control': cache ? 'public, max-age=60, s-maxage=600' : 'no-store' },
  });

/**
 * Answers from Cloudflare's cache when it can (10 minutes, so a hidden song is
 * gone soon), else with [render]. [key] holds only what changes the page, so
 * tracking parameters don't fill the cache.
 */
export async function cached(context, key, render) {
  const origin = new URL(context.request.url).origin;
  const cacheKey = new Request(origin + key);
  const cache = caches.default;
  const hit = await cache.match(cacheKey);
  if (hit) return hit;
  let response;
  try {
    response = await render(origin);
  } catch (error) {
    console.error(error);
    return html(messagePage('Zema can’t load this right now', 'The song catalog didn’t answer. Try again in a moment.', { origin }), { status: 503, cache: false });
  }
  if (response.status === 200 && response.headers.get('cache-control') !== 'no-store') {
    context.waitUntil(cache.put(cacheKey, response.clone()));
  }
  return response;
}
