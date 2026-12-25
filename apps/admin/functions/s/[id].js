import { fetchSong, isSongId } from '../../site/data.js';
import { messagePage, songPage } from '../../site/pages.js';
import { backend, cached, html } from '../../site/respond.js';

/** /s/<song id>: one song, its video and lyrics. */
export const onRequestGet = (context) => {
  const id = context.params.id;
  return cached(context, `/s/${encodeURIComponent(id)}`, async (origin) => {
    const song = isSongId(id) ? await fetchSong(backend, id) : null;
    return song
      ? html(songPage(song, { origin }))
      : html(messagePage('Song not found', 'This song isn’t in Zema’s catalog. The link may be wrong, or the song was removed.', { origin }), { status: 404, cache: false });
  });
};
