// Keeps the web app on the device: it opens without internet, and later
// visits load from the device instead of the network.
//
// FILES is filled in by tool/offline.dart after each build: every file of
// the app and a short hash of its content. A new release only downloads the
// files whose hash changed. Sign-in, games and payments go to other
// addresses (or /ws) and never pass through this cache.
const FILES = {};

const CACHE = 'licheckers-app';
const ROOT = new URL('./', self.location).href;
const PAGE = 'index.html';

// The drawing engine comes in several versions of up to 7 MB and a browser
// uses one. The page tells us which (see index.html), so only that is kept.
const large = (path) => path.startsWith('canvaskit/') || path === 'assets/NOTICES';

const keyOf = (path) => `${ROOT}${path}?${FILES[path]}`;
// The host sends /index.html on to /, and a page must not be a redirect.
const addressOf = (path) => ROOT + (path === PAGE ? '' : path);

async function keep(cache, path) {
  if (await cache.match(keyOf(path))) return;
  const res = await fetch(addressOf(path), { cache: 'no-cache' });
  if (!res.ok) throw new Error(`${path}: ${res.status}`);
  await cache.put(keyOf(path), res);
}

self.addEventListener('install', (event) => {
  event.waitUntil((async () => {
    const cache = await caches.open(CACHE);
    const had = new Set((await cache.keys()).map((r) => r.url.split('?')[0]));
    await Promise.all(Object.keys(FILES)
      .filter((path) => !large(path) || had.has(ROOT + path))
      .map((path) => keep(cache, path)));
    await self.skipWaiting();
  })());
});

self.addEventListener('activate', (event) => {
  event.waitUntil((async () => {
    const cache = await caches.open(CACHE);
    const now = new Set(Object.keys(FILES).map(keyOf));
    await Promise.all((await cache.keys())
      .filter((r) => !now.has(r.url)).map((r) => cache.delete(r)));
    await self.clients.claim();
  })());
});

self.addEventListener('message', (event) => {
  const used = (event.data && event.data.used) || [];
  const paths = used.map((url) => url.split(/[?#]/)[0])
    .filter((url) => url.startsWith(ROOT)).map((url) => url.slice(ROOT.length))
    .filter((path) => Object.hasOwn(FILES, path));
  event.waitUntil(caches.open(CACHE).then((cache) =>
    Promise.all(paths.map((path) => keep(cache, path)))));
});

self.addEventListener('fetch', (event) => {
  const { request } = event;
  if (request.method !== 'GET' || !request.url.startsWith(ROOT)) return;
  // Every page address (invite links, coming back from sign-in) is the app.
  if (request.url.startsWith(`${ROOT}privacy`)) return; // a page of its own
  const path = request.mode === 'navigate'
    ? PAGE : decodeURI(request.url.slice(ROOT.length).split(/[?#]/)[0]);
  if (!Object.hasOwn(FILES, path)) return;
  event.respondWith((async () => {
    const cache = await caches.open(CACHE);
    return (await cache.match(keyOf(path))) || fetch(request);
  })());
});

// ---- Notifications (supabase/functions/notify) ----

self.addEventListener('push', (event) => {
  const m = event.data ? event.data.json() : {};
  event.waitUntil((async () => {
    const pages = await self.clients.matchAll({ type: 'window' });
    for (const page of pages) page.postMessage({ notice: true });
    await self.registration.showNotification(m.title || 'Licheckers', {
      body: m.body,
      tag: m.tag,
      renotify: Boolean(m.tag),
      icon: 'icons/Icon-192.png',
      data: { open: m.open || '' },
    });
  })());
});

self.addEventListener('notificationclick', (event) => {
  event.notification.close();
  const { open } = event.notification.data;
  event.waitUntil((async () => {
    const [page] = await self.clients.matchAll({ type: 'window' });
    if (page) {
      page.postMessage({ notice: true, open });
      return page.focus();
    }
    return self.clients.openWindow(open ? `${ROOT}?open=${open}` : ROOT);
  })());
});
