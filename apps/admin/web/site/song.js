// The song page: loads YouTube's player when Play is pressed (nothing is sent to
// YouTube before that) and lights up the line being sung when the video is timed.
(() => {
  const $ = (id) => document.getElementById(id);
  const box = $('player');
  const lines = [...document.querySelectorAll('.line[data-ms]')];
  const starts = lines.map((l) => Number(l.dataset.ms));
  const calm = matchMedia('(prefers-reduced-motion: reduce)');
  let player, loading = false, timer, current = -1, handsOff = 0;

  const show = (i) => {
    if (i === current) return;
    lines[current]?.classList.remove('now');
    lines[current]?.removeAttribute('aria-current');
    current = i;
    const line = lines[i];
    if (!line) return;
    line.classList.add('now');
    line.setAttribute('aria-current', 'true');
    // Someone scrolling by hand is reading ahead: leave the page alone a while.
    if (Date.now() < handsOff) return;
    line.scrollIntoView({ block: 'center', behavior: calm.matches ? 'auto' : 'smooth' });
  };
  const tick = () => {
    const ms = player.getCurrentTime() * 1000;
    let i = starts.length - 1;
    while (i >= 0 && starts[i] > ms) i--;
    show(i);
  };
  for (const type of ['wheel', 'touchmove']) {
    addEventListener(type, () => { handsOff = Date.now() + 4000; }, { passive: true });
  }

  const PROBLEMS = {
    100: 'This video was removed or is private.',
    101: 'This video can only be played on YouTube.',
    150: 'This video can only be played on YouTube.',
  };
  const problem = (text) => { $('note').textContent = text; };

  function start(seconds = 0) {
    if (player?.seekTo) { player.seekTo(seconds, true); player.playVideo(); return; }
    if (loading) return;
    loading = true;
    $('play').disabled = true;
    $('play').lastChild.textContent = 'Loading…';
    const fail = () => {
      loading = false;
      $('play').disabled = false;
      $('play').lastChild.textContent = 'Play video';
      problem('The video didn’t load. Check your connection and try again.');
    };
    window.onYouTubeIframeAPIReady = () => {
      const target = document.createElement('div');
      box.querySelector('.screen').replaceChildren(target);
      document.body.classList.add('watching');
      const created = new YT.Player(target, {
        host: 'https://www.youtube-nocookie.com',
        videoId: box.dataset.video,
        playerVars: { autoplay: 1, playsinline: 1, rel: 0, start: Math.floor(seconds) },
        events: {
          onReady: () => { player = created; player.getIframe().title = 'Video of the song'; player.playVideo(); },
          onStateChange: ({ data }) => {
            clearInterval(timer);
            if (!lines.length) return;
            $('lyrics').classList.toggle('following', data !== YT.PlayerState.ENDED);
            if (data === YT.PlayerState.PLAYING) timer = setInterval(tick, 150);
            if (data === YT.PlayerState.ENDED) show(-1);
          },
          onError: ({ data }) => problem(PROBLEMS[data] ?? 'This video couldn’t be played here.'),
        },
      });
    };
    const api = document.createElement('script');
    api.src = 'https://www.youtube.com/iframe_api';
    api.onerror = () => { api.remove(); fail(); };
    document.head.append(api);
  }
  $('play')?.addEventListener('click', () => start());
  lines.forEach((line, i) => line.addEventListener('click', () => {
    handsOff = 0;
    start(starts[i] / 1000);
  }));

  const latin = $('latin');
  if (latin) {
    latin.hidden = false;
    latin.addEventListener('click', () => {
      const on = $('lyrics').classList.toggle('with-latin');
      latin.setAttribute('aria-pressed', on);
    });
  }

  const share = $('share');
  const url = document.querySelector('link[rel=canonical]').href;
  if (navigator.share || navigator.clipboard) {
    share.hidden = false;
    share.addEventListener('click', async () => {
      try {
        if (navigator.share) await navigator.share({ title: document.title, url });
        else { await navigator.clipboard.writeText(url); $('message').textContent = 'Link copied.'; }
      } catch (error) {
        if (error.name !== 'AbortError') $('message').textContent = `Copy this link: ${url}`;
      }
    });
  }
  if (/Android/.test(navigator.userAgent)) $('open').hidden = false;
  if (new URLSearchParams(location.search).get('app') === 'missing') {
    $('open').hidden = true;
    $('message').textContent = 'Zema isn’t on this phone, or needs an update.';
  }
})();
