const scope = new URL(self.registration.scope);
const cachePrefix = `kolpamania:${scope.pathname}:`;
const cacheName = `${cachePrefix}__BUILD_HASH__`;
const files = __BUILD_FILES__.map((file) => new URL(file, scope).href);
const cachedFiles = new Set(files);
const index = new URL('index.html', scope).href;

self.addEventListener('install', (event) => {
    const requests = files.map((file) => new Request(file, {cache: 'no-cache'}));
    event.waitUntil(caches.open(cacheName).then((cache) => cache.addAll(requests)));
});

self.addEventListener('activate', (event) => {
    event.waitUntil((async () => {
        const keys = await caches.keys();
        const old = keys.filter((key) => key.startsWith(cachePrefix) && key !== cacheName);
        await Promise.all(old.map((key) => caches.delete(key)));
        await self.clients.claim();
    })());
});

self.addEventListener('fetch', (event) => {
    if (event.request.method !== 'GET') return;

    const url = new URL(event.request.url);
    if (url.origin !== scope.origin) return;
    url.search = '';
    const key = url.pathname === scope.pathname ? index : url.href;
    if (!cachedFiles.has(key)) return;

    event.respondWith((async () => {
        const cache = await caches.open(cacheName);
        return (await cache.match(key)) ?? fetch(event.request);
    })());
});
