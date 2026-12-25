import { fetchNewest, searchSongs } from '../site/data.js';
import { songsPage } from '../site/pages.js';
import { backend, cached, html } from '../site/respond.js';

/** /songs: the newest songs, or search results with ?q=. */
export const onRequestGet = (context) => {
  const params = new URL(context.request.url).searchParams;
  const query = (params.get('q') ?? '').trim().slice(0, 100);
  if (query) {
    return cached(context, `/songs?${new URLSearchParams({ q: query })}`, async (origin) => {
      try {
        const found = await searchSongs(backend, query);
        return html(songsPage({ ...found, query }, { origin }), { cache: !found.partial });
      } catch (error) {
        console.error(error);
        return html(songsPage({ songs: [], query, failed: true }, { origin }), { status: 503, cache: false });
      }
    });
  }
  const video = params.get('video') === '1';
  const page = Math.min(Math.max(Number.parseInt(params.get('page'), 10) || 1, 1), 1000);
  return cached(context, `/songs?video=${video ? 1 : 0}&page=${page}`, async (origin) =>
    html(songsPage({ ...(await fetchNewest(backend, { page, video })), page, video }, { origin })));
};
