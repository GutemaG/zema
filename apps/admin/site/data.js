// Reads the public catalog. Row level security lets anyone read approved songs
// and nothing else. Tables are read directly, not through get_song, which counts
// every fetch towards the "wanted songs" list: link-preview bots would skew it.

const SLUG = /^[a-z0-9]+(?:-[a-z0-9]+)*$/;
const YOUTUBE = /^[\w-]{11}$/;
export const PAGE_SIZE = 24;

export const isSongId = (id) => typeof id === 'string' && id.length <= 200 && SLUG.test(id);

async function read(config, path, init = {}) {
  const response = await (config.fetch ?? fetch)(`${config.url}/rest/v1/${path}`, {
    ...init,
    headers: {
      apikey: config.key,
      authorization: `Bearer ${config.key}`,
      'content-type': 'application/json',
    },
    signal: AbortSignal.timeout(8000),
  });
  if (!response.ok) throw new Error(`Catalog answered ${response.status}`);
  return response.json();
}

const byPosition = (a, b) => a.position - b.position;
const timingOf = (recording) => [recording.sync_timings ?? []].flat()[0];
const videosOf = (recordings) => (recordings ?? []).filter((r) => YOUTUBE.test(r.youtube_id ?? ''));

/** The song [id] ready to show, or null when it isn't in the public catalog. */
export async function fetchSong(config, id) {
  const fields =
    'id,title,transliteration,artist,album,year,' +
    'sections(id,kind,position,lines(position,text,transliteration)),' +
    'recordings(id,youtube_id,offset_ms,created_at,sync_timings(starts_ms))';
  const [songs, order] = await Promise.all([
    read(config, `songs?id=eq.${id}&select=${fields}`),
    read(config, `play_order?song_id=eq.${id}&select=section_id&order=position`),
  ]);
  return songs[0] ? toSong(songs[0], order.map((row) => row.section_id)) : null;
}

/**
 * Every line comes out as sung, repeats written out: a song can have several
 * choruses, so "repeat chorus" would not say which. A section sung again right
 * away is shown once with how many [times], unless the video is timed for
 * exactly these lines: then each line has its own [startMs].
 */
export function toSong(row, order = []) {
  const sections = [...(row.sections ?? [])].sort(byPosition)
    .map((s) => ({ ...s, lines: [...(s.lines ?? [])].sort(byPosition) }));
  const byId = new Map(sections.map((s) => [s.id, s]));
  const sung = order.length ? order.map((id) => byId.get(id)).filter(Boolean) : sections;
  const lineCount = sung.reduce((n, s) => n + s.lines.length, 0);

  const videos = videosOf(row.recordings)
    .sort((a, b) => (a.created_at ?? '').localeCompare(b.created_at ?? '') || a.id.localeCompare(b.id));
  const timed = videos.find((v) => timingOf(v)?.starts_ms?.length === lineCount && lineCount > 0);
  const video = timed ?? videos[0];
  const starts = timed ? timingOf(timed).starts_ms : null;

  let at = 0;
  const shown = [];
  for (const s of sung) {
    const last = shown.at(-1);
    if (!starts && last?.section === s) last.times++;
    else shown.push({ section: s, times: 1 });
  }
  return {
    id: row.id,
    title: row.title,
    transliteration: row.transliteration,
    artist: row.artist,
    album: row.album,
    year: row.year,
    video: video ? { youtubeId: video.youtube_id, synced: Boolean(timed) } : null,
    sections: shown.map(({ section: s, times }) => {
      return {
        kind: s.kind,
        times,
        lines: s.lines.map((line) => ({
          text: line.text,
          transliteration: line.transliteration,
          // A positive offset shows lines later, as in the app.
          startMs: starts ? Math.max(0, starts[at++] + (timed.offset_ms ?? 0)) : null,
        })),
      };
    }),
  };
}

const toEntry = (row) => {
  const videos = videosOf(row.recordings);
  return {
    id: row.id,
    title: row.title,
    transliteration: row.transliteration,
    artist: row.artist,
    line: row.line,
    video: videos.length > 0,
    synced: videos.some((v) => timingOf(v)),
  };
};

const ENTRY = 'id,title,transliteration,artist';
const VIDEOS = 'recordings(youtube_id,sync_timings(recording_id))';

/** One page of the newest songs, optionally only those with a video. */
export async function fetchNewest(config, { page = 1, video = false } = {}) {
  const embed = video ? VIDEOS.replace('(', '!inner(') : VIDEOS;
  const rows = await read(
    config,
    `songs?select=${ENTRY},${embed}&recordings.youtube_id=not.is.null` +
      `&order=approved_at.desc,id&limit=${PAGE_SIZE + 1}&offset=${(page - 1) * PAGE_SIZE}`,
  );
  return { songs: rows.slice(0, PAGE_SIZE).map(toEntry), more: rows.length > PAGE_SIZE };
}

/**
 * Songs matching [query], best first. The full search (any spelling, and lyric
 * lines) is heavy and the database stops it after a few seconds; then songs
 * whose title or singer contains the words are shown, with [partial] true.
 */
export async function searchSongs(config, query) {
  const byName = findByName(config, query).catch(() => null);
  try {
    return { songs: await fullSearch(config, query), partial: false };
  } catch (error) {
    const songs = await byName;
    if (!songs) throw error;
    return { songs, partial: true };
  }
}

async function findByName(config, query) {
  // Characters with a meaning in a filter are dropped, not escaped.
  const words = query.replace(/[^\p{L}\p{M}\p{N}]+/gu, ' ').trim().replaceAll(' ', '*');
  if (!words) return [];
  const like = encodeURIComponent(`*${words}*`);
  const where = ['title', 'transliteration', 'artist'].map((c) => `${c}.ilike.${like}`).join(',');
  const rows = await read(config, `songs?select=${ENTRY},${VIDEOS}&or=(${where})&order=title,id&limit=30`);
  return rows.map(toEntry);
}

async function fullSearch(config, query) {
  const found = await read(config, 'rpc/search_songs', {
    method: 'POST',
    body: JSON.stringify({ query, max_results: 30 }),
  });
  if (!found.length) return [];
  const ids = found.map((f) => f.song_id).join(',');
  const videos = await read(config, `songs?select=id,${VIDEOS}&id=in.(${ids})`);
  const byId = new Map(videos.map((v) => [v.id, v.recordings]));
  return found.map((f) => toEntry({ ...f, id: f.song_id, line: f.line_text, recordings: byId.get(f.song_id) }));
}
