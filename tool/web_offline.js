// Keeps the whole app on the device so it opens without internet. Only the
// app's own files pass through here; the cafe's records never do.
//
// A new version is fetched in the background as one set. It waits until the
// page asks for it (see web/index.html) or the app is next opened, so an
// order is never interrupted.
const cacheName = 'cafe-nahum-' + 'VERSION';
const files = ['FILES'];

// Chrome and Edge draw with a smaller CanvasKit of their own.
if (self.navigator.userAgent.includes('Chrome/')) {
  files.push(
    'canvaskit/chromium/canvaskit.js',
    'canvaskit/chromium/canvaskit.wasm',
  );
}

self.addEventListener('install', (event) => {
  event.waitUntil((async () => {
    const cache = await caches.open(cacheName);
    // Straight from the server, so versions are never mixed.
    await cache.addAll(files.map((f) => new Request(f, { cache: 'reload' })));
  })());
});

self.addEventListener('message', (event) => {
  if (event.data === 'use this version') self.skipWaiting();
});

self.addEventListener('activate', (event) => {
  event.waitUntil((async () => {
    for (const name of await caches.keys()) {
      if (name.startsWith('cafe-nahum-') && name !== cacheName) {
        await caches.delete(name);
      }
    }
    await self.clients.claim();
  })());
});

self.addEventListener('fetch', (event) => {
  const { request } = event;
  if (request.method !== 'GET') return;
  if (!request.url.startsWith(self.registration.scope)) return;
  event.respondWith((async () => {
    const cache = await caches.open(cacheName);
    const kept = await cache.match(
      request.mode === 'navigate' ? 'index.html' : request,
      { ignoreSearch: true },
    );
    if (kept) return kept;
    const fresh = await fetch(request);
    if (fresh.ok) event.waitUntil(cache.put(request, fresh.clone()));
    return fresh;
  })());
});
