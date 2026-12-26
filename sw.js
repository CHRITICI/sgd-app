const CACHE_NAME = 'sgd-cache-v8';
const ASSETS = [
  '/',
  '/index.html',
  '/manifest.json',
  '/icon.svg',
  '/assets/promo-wallet.png',
  '/assets/activity-banner.jpg',
  '/assets/video-poster.jpg',
  '/assets/orders-cal.png',
  '/assets/vip-emblem.png',
  '/assets/prod-vase.jpg',
  '/assets/prod-gamepad.jpg',
  '/assets/prod-shampoo.jpg',
  '/assets/prod-watch.jpg',
  '/assets/prod-earbuds.jpg',
  '/assets/prod-lamp.jpg'
];

self.addEventListener('install', (event) => {
  event.waitUntil(
    caches.open(CACHE_NAME).then((cache) => cache.addAll(ASSETS)).then(() => self.skipWaiting())
  );
});

self.addEventListener('activate', (event) => {
  event.waitUntil(
    caches.keys().then((keys) =>
      Promise.all(keys.filter((k) => k !== CACHE_NAME).map((k) => caches.delete(k)))
    ).then(() => self.clients.claim())
  );
});

self.addEventListener('fetch', (event) => {
  if (event.request.method !== 'GET') return;
  const url = event.request.url || '';
  if (url.includes('supabase.co') || url.includes('jsdelivr.net')) return;
  event.respondWith(
    fetch(event.request)
      .then((res) => {
        const clone = res.clone();
        caches.open(CACHE_NAME).then((cache) => cache.put(event.request, clone));
        return res;
      })
      .catch(() => caches.match(event.request).then((cached) => cached || caches.match('/index.html')))
  );
});
