// Service worker: makes the web version open WITHOUT internet.
//
// Registered in index.html. tool/build_web.sh fills in:
//   __BUILD__  = the git commit  → a new version gets a new cache
//   __ENGINE__ = Flutter engine  → CanvasKit (7 MB) is downloaded again only
//                                  when Flutter itself is updated
//
// How it works:
// - install: download the app's core files into the new cache.
// - fetch: answer from the cache; if a file is missing, download it and keep it.
// - activate: delete the caches of old versions.
// A new version arrives by itself: the browser notices this file changed,
// installs it in the background, and the NEXT time the app opens it is new.
'use strict';

const BUILD = '__BUILD__';
const ENGINE = '__ENGINE__';
const APP_CACHE = `gym-app-${BUILD}`;
const ENGINE_CACHE = `gym-engine-${ENGINE}`;

// Not filled in (`flutter run -d chrome` while developing): never cache, so
// every change is seen right away.
const DEVELOPMENT = BUILD.startsWith('__');

const CORE = [
  './',
  'index.html',
  'flutter_bootstrap.js',
  'flutter.js',
  'main.dart.js',
  'manifest.json',
  'favicon.png',
  'icons/Icon-192.png',
  'icons/Icon-maskable-192.png',
  'sqlite3.wasm',
  'drift_worker.js',
  'assets/AssetManifest.bin',
  'assets/AssetManifest.bin.json',
  'assets/FontManifest.json',
  'assets/fonts/MaterialIcons-Regular.otf',
  'assets/fonts/fallback/Roboto-Regular.ttf',
];

self.addEventListener('install', (event) => {
  self.skipWaiting();
  if (DEVELOPMENT) return;
  event.waitUntil(
    caches.open(APP_CACHE).then((cache) =>
      // {cache: 'reload'}: skip the browser's HTTP cache, get fresh files.
      cache.addAll(CORE.map((url) => new Request(url, { cache: 'reload' }))),
    ),
  );
});

self.addEventListener('activate', (event) => {
  event.waitUntil(
    (async () => {
      for (const name of await caches.keys()) {
        if (name.startsWith('gym-') && name !== APP_CACHE && name !== ENGINE_CACHE) {
          await caches.delete(name);
        }
      }
      await self.clients.claim();
    })(),
  );
});

self.addEventListener('fetch', (event) => {
  const request = event.request;
  const url = new URL(request.url);
  // Only our own files (never other sites).
  if (DEVELOPMENT) return;
  if (request.method !== 'GET' || url.origin !== self.location.origin) return;
  if (!url.pathname.startsWith(new URL(self.registration.scope).pathname)) return;

  const cacheName = url.pathname.includes('/canvaskit/') ? ENGINE_CACHE : APP_CACHE;
  event.respondWith(
    (async () => {
      const cache = await caches.open(cacheName);
      const hit =
        (await cache.match(request, { ignoreSearch: true })) ||
        (request.mode === 'navigate' ? await cache.match('./') : undefined);
      if (hit) return hit;
      const response = await fetch(request);
      if (response.ok) cache.put(request, response.clone());
      return response;
    })(),
  );
});
