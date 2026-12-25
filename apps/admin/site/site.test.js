import assert from 'node:assert/strict';
import { test } from 'node:test';
import { fetchNewest, isSongId, searchSongs, toSong } from './data.js';
import { songPage, songsPage } from './pages.js';

const origin = 'https://zema.test';
const row = (over = {}) => ({
  id: 'selam', title: 'ሰላም', artist: 'A', recordings: [],
  sections: [
    { id: 'v', kind: 'verse', position: 1, lines: [{ position: 0, text: 'verse' }] },
    { id: 'c', kind: 'chorus', position: 0, lines: [{ position: 1, text: 'two' }, { position: 0, text: 'one' }] },
  ],
  ...over,
});
const video = (id, starts, over = {}) => ({
  id, youtube_id: 'abcdefghij' + id, offset_ms: 0, created_at: '1',
  sync_timings: starts && { starts_ms: starts }, ...over,
});
const texts = (song) => song.sections.flatMap((s) => s.lines.map((l) => l.text));

test('lines come in order, with repeats written out', () => {
  assert.deepEqual(texts(toSong(row())), ['one', 'two', 'verse']);
  assert.deepEqual(texts(toSong(row(), ['c', 'v', 'c'])), ['one', 'two', 'verse', 'one', 'two']);
});

test('a section sung again right away shows once, with how often', () => {
  const song = toSong(row(), ['c', 'c', 'c', 'v', 'c']);
  assert.deepEqual(song.sections.map((s) => s.times), [3, 1, 1]);
  assert.match(songPage(song, { origin }), /Chorus <span aria-label="sung 3 times">× 3</);
  const timed = toSong(row({ recordings: [video('1', [1, 2, 3, 4])] }), ['c', 'c']);
  assert.deepEqual(timed.sections.map((s) => s.times), [1, 1]);
});

test('a timed video is chosen, and repeats are written out with their own times', () => {
  const song = toSong(row({ recordings: [video('1'), video('2', [1, 2, 3, 4, 5], { offset_ms: 500, created_at: '2' })] }), ['c', 'v', 'c']);
  assert.deepEqual(song.video, { youtubeId: 'abcdefghij2', synced: true });
  assert.deepEqual(texts(song), ['one', 'two', 'verse', 'one', 'two']);
  assert.deepEqual(song.sections.flatMap((s) => s.lines.map((l) => l.startMs)), [501, 502, 503, 504, 505]);
});

test('the database may send a timing as a list', () => {
  const r = video('1'); r.sync_timings = [{ starts_ms: [1, 2, 3] }];
  assert.equal(toSong(row({ recordings: [r] })).video.synced, true);
});

test('a timing for another number of lines is not used', () => {
  const song = toSong(row({ recordings: [video('1', [1, 2])] }));
  assert.equal(song.video.synced, false);
  assert.ok(!songPage(song, { origin }).includes('data-ms'));
});

test('a timing for a file on a phone does not make the video synced', () => {
  const file = { id: 'f', youtube_id: null, sync_timings: { starts_ms: [1, 2, 3] } };
  assert.equal(toSong(row({ recordings: [file, video('1')] })).video.synced, false);
  assert.equal(toSong(row({ recordings: [file] })).video, null);
});

test('synced lines can be tapped; without a video there is no player', () => {
  const page = songPage(toSong(row({ recordings: [video('1', [0, 900, 1800])] })), { origin });
  assert.match(page, /<button type="button" class="line" data-ms="900">/);
  assert.match(page, /The lyrics follow this video/);
  assert.ok(!songPage(toSong(row()), { origin }).includes('id="player"'));
});

test('text from the catalog cannot become markup', () => {
  const bad = '"><script>alert(1)</script>';
  const song = toSong(row({ title: bad, artist: bad, sections: [{ id: 'v', kind: 'verse', position: 0, lines: [{ position: 0, text: bad, transliteration: bad }] }] }));
  assert.ok(!songPage(song, { origin }).includes('<script>alert'));
  const list = songsPage({ songs: [{ id: 'a', title: bad, line: bad, artist: bad }], query: bad }, { origin });
  assert.ok(!list.includes('<script>alert'));
});

test('only slugs reach the database', () => {
  for (const id of ['kebur-kebur', '01e78802-a9a9-4dad-8259-cfbfa08581d8']) assert.ok(isSongId(id));
  for (const id of ['', 'A', 'a&select=*', '../x', 'a--b', undefined]) assert.ok(!isSongId(id));
});

test('when the full search is stopped, names are searched instead', async () => {
  const calls = [];
  const config = { url: 'https://db.test', key: 'k', fetch: async (url) => {
    calls.push(url);
    return url.includes('rpc') ? new Response('{}', { status: 500 }) : Response.json([{ id: 'a', title: 'A' }]);
  } };
  const { songs, partial } = await searchSongs(config, 'geta, (x)');
  assert.deepEqual([songs[0].id, partial], ['a', true]);
  assert.match(decodeURIComponent(calls[0]), /or=\(title\.ilike\.\*geta\*x\*,/);
});

const backend = (...answers) => {
  const calls = [];
  return { url: 'https://db.test', key: 'k', calls, fetch: async (url) => { calls.push(url); return Response.json(answers.shift()); } };
};

test('the list knows whether there are more songs and which are synced', async () => {
  const rows = Array.from({ length: 25 }, (_, i) => ({ id: `s${i}`, title: 't', recordings: [video('1', i ? null : [1])] }));
  const { songs, more } = await fetchNewest(backend(rows), { video: true });
  assert.equal(songs.length, 24);
  assert.equal(more, true);
  assert.deepEqual([songs[0].synced, songs[1].synced, songs[1].video], [true, false, true]);
});

test('search keeps the best match first and adds the videos', async () => {
  const { songs, partial } = await searchSongs(backend(
    [],
    [{ song_id: 'b', title: 'B', line_text: 'x' }, { song_id: 'a', title: 'A' }],
    [{ id: 'a', recordings: [video('1')] }, { id: 'b', recordings: [] }],
  ), 'q');
  assert.equal(partial, false);
  assert.deepEqual(songs.map((s) => [s.id, s.video]), [['b', false], ['a', true]]);
});
