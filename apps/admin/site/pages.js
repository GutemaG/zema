// The public pages as HTML strings. Everything from the catalog goes through
// esc(): lyrics are written by contributors.

const ESCAPES = { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' };
export const esc = (text) => String(text ?? '').replace(/[&<>"']/g, (c) => ESCAPES[c]);

const ETHIOPIC = /[\u1200-\u139F\u2D80-\u2DDF\uAB00-\uAB2F]/;
/** Tells browsers and screen readers a text is in Ethiopic script. */
const lang = (text) => (ETHIOPIC.test(text ?? '') ? ' lang="und-Ethi"' : '');

function layout({ title, description, url, origin, body, script = false, query = '', type = 'website' }) {
  return `<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>${esc(title)}</title>
<meta name="description" content="${esc(description)}">
<meta name="robots" content="noindex">
<link rel="canonical" href="${esc(url)}">
<meta property="og:site_name" content="Zema">
<meta property="og:type" content="${type}">
<meta property="og:title" content="${esc(title)}">
<meta property="og:description" content="${esc(description)}">
<meta property="og:url" content="${esc(url)}">
<meta property="og:image" content="${esc(origin)}/site/share.png">
<meta property="og:image:width" content="1200">
<meta property="og:image:height" content="630">
<meta name="twitter:card" content="summary_large_image">
<meta name="theme-color" content="#f6faf5" media="(prefers-color-scheme: light)">
<meta name="theme-color" content="#0c1712" media="(prefers-color-scheme: dark)">
<link rel="icon" type="image/png" href="/favicon.png">
<link rel="preload" href="/site/noto-serif-ethiopic.woff2" as="font" type="font/woff2" crossorigin>
<link rel="stylesheet" href="/site/site.css">
${script ? '<script src="/site/song.js" defer></script>' : ''}
</head>
<body>
<a class="skip" href="#main">Skip to content</a>
<header class="top">
<div class="wrap">
<a class="brand" href="/songs">Zema <span lang="am">ዜማ</span></a>
<form class="search" action="/songs" role="search">
<label class="hidden" for="q">Search songs</label>
<input id="q" name="q" type="search" value="${esc(query)}" placeholder="Title, singer or a line" maxlength="100" autocomplete="off" enterkeyhint="search">
<button type="submit">Search</button>
</form>
</div>
</header>
<main id="main" class="wrap">
${body}
</main>
<footer class="wrap">
<a href="/songs">Songs</a> <a href="/privacy">Privacy</a> <a href="/terms">Terms</a>
</footer>
</body>
</html>`;
}

const tag = (song) =>
  song.synced ? '<span class="tag synced">Synced video</span>'
    : song.video ? '<span class="tag">Video</span>' : '';

export function songPage(song, { origin }) {
  const url = `${origin}/s/${song.id}`;
  const lines = song.sections.flatMap((s) => s.lines);
  const synced = Boolean(song.video?.synced);
  const by = [song.artist, song.album, song.year].filter(Boolean);
  const hasLatin = lines.some((l) => l.transliteration);
  const line = (l) => {
    const text = `<span${lang(l.text)}>${esc(l.text)}</span>` +
      (l.transliteration ? `<span class="latin">${esc(l.transliteration)}</span>` : '');
    return synced
      ? `<li><button type="button" class="line" data-ms="${l.startMs}">${text}</button></li>`
      : `<li class="line">${text}</li>`;
  };
  const section = (s) => {
    const name = s.kind === 'chorus' ? 'Chorus' : 'Verse';
    const times = s.times > 1 ? ` <span aria-label="sung ${s.times} times">× ${s.times}</span>` : '';
    return `<section class="${s.kind === 'chorus' ? 'chorus' : 'verse'}">` +
      (s.kind === 'chorus' || times ? `<h3>${name}${times}</h3>` : '') + `<ul>${s.lines.map(line).join('')}</ul></section>`;
  };
  const video = song.video && `
<div class="player" id="player" data-video="${esc(song.video.youtubeId)}">
<div class="screen"><button type="button" id="play"><svg viewBox="0 0 24 24" aria-hidden="true"><path d="M7 4.5v15l13-7.5z"/></svg>Play video</button></div>
</div>
<p class="note" id="note" role="status">${synced
    ? 'The lyrics follow this video. Tap a line to jump to it.'
    : 'These lyrics aren’t timed to this video yet, so scroll as you sing.'}</p>`;
  const body = `
<article class="song">
<div class="side">
<h1${lang(song.title)}>${esc(song.title)}</h1>
${song.transliteration && song.transliteration !== song.title ? `<p class="latin-title">${esc(song.transliteration)}</p>` : ''}
${by.length ? `<p class="by">${by.map((b) => `<span${lang(b)}>${esc(b)}</span>`).join(' · ')}</p>` : ''}
${video || ''}
<div class="actions">
<button type="button" id="share" hidden>Share</button>
<a id="open" hidden href="intent://${new URL(url).host}/s/${song.id}#Intent;scheme=https;package=com.zemaapp.zema;S.browser_fallback_url=${encodeURIComponent(`${url}?app=missing`)};end">Open in Zema</a>
${song.video ? `<a href="https://www.youtube.com/watch?v=${esc(song.video.youtubeId)}" rel="noopener">Open in YouTube</a>` : ''}
</div>
<p class="note" id="message" role="status"></p>
</div>
<div class="lyrics" id="lyrics">
<div class="lyrics-head"><h2>Lyrics</h2>${hasLatin
    ? '<button type="button" id="latin" aria-pressed="false" hidden>Latin letters</button>' : ''}</div>
${lines.length ? song.sections.map(section).join('\n') : '<p>No lyrics have been added yet.</p>'}
</div>
</article>`;
  const name = song.artist ? `${song.title} – ${song.artist}` : song.title;
  return layout({
    title: `${name} · Zema`,
    description: lines.slice(0, 3).map((l) => l.text).join(' / ') || `Lyrics to ${name}`,
    url, origin, body, script: true, type: 'music.song',
  });
}

export function songsPage({ songs, more = false, page = 1, video = false, query = '', partial = false, failed = false }, { origin }) {
  const link = (p) => `/songs?${new URLSearchParams({ ...(video && { video: '1' }), page: p })}`;
  const item = (s) => `<li><a href="/s/${s.id}">
<span class="name"${lang(s.title)}>${esc(s.title)}</span>
${s.transliteration && s.transliteration !== s.title ? `<span class="sub">${esc(s.transliteration)}</span>` : ''}
${s.artist ? `<span class="sub"${lang(s.artist)}>${esc(s.artist)}</span>` : ''}
${s.line && s.line !== s.title ? `<span class="match"${lang(s.line)}>${esc(s.line)}</span>` : ''}
${tag(s)}</a></li>`;
  const heading = query ? `Results for “${esc(query)}”` : 'Songs to read and sing';
  const list = songs.length ? `<ul class="songs">${songs.map(item).join('\n')}</ul>`
    : `<p class="empty">${failed ? 'The catalog didn’t answer. Try the search again in a moment.'
      : query ? 'No song matches that. Try fewer words, or a line you remember.' : 'There are no songs on this page.'}</p>`;
  const body = `
<h1 class="page-title">${heading}</h1>
${query ? '' : `<nav class="filter" aria-label="Filter">
<a href="/songs"${video ? '' : ' aria-current="page"'}>Newest</a>
<a href="/songs?video=1"${video ? ' aria-current="page"' : ''}>With video</a>
</nav>`}
${partial ? '<p class="note">Searching inside the lyrics took too long, so these match by title or singer only. Search again to retry.</p>' : ''}
${list}
${!query && (page > 1 || more) ? `<nav class="pages" aria-label="Pages">
${page > 1 ? `<a rel="prev" href="${esc(link(page - 1))}">Newer songs</a>` : ''}
${more ? `<a rel="next" href="${esc(link(page + 1))}">Older songs</a>` : ''}</nav>` : ''}`;
  return layout({
    title: query ? `${query} · Zema` : 'Zema · Mezmur lyrics',
    description: 'Read mezmur lyrics, and follow them while the video plays.',
    url: `${origin}/songs`, origin, body, query,
  });
}

export function messagePage(title, text, { origin }) {
  return layout({
    title: `${title} · Zema`, description: text, url: `${origin}/songs`, origin,
    body: `<h1 class="page-title">${esc(title)}</h1><p>${esc(text)}</p><p><a href="/songs">See all songs</a></p>`,
  });
}
