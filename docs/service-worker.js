const CACHE_NAME = "stemlab-missionhq-board-v8";
const CORE_ASSETS = ["./index.html","./manifest.webmanifest","./assets/fonts/Fredoka-SemiBold.ttf","./assets/fonts/Inter-Regular.ttf","./assets/fonts/Inter-Medium.ttf","./assets/fonts/Inter-SemiBold.ttf","./assets/app-icon-v3-192.png","./assets/app-icon-v4-512.png","./assets/app-icon-v4-maskable-512.png","./favicon.ico","./backlog.html","./history.html"];

self.addEventListener("install", event => {
  event.waitUntil(caches.open(CACHE_NAME).then(cache => cache.addAll(CORE_ASSETS)).then(() => self.skipWaiting()));
});

self.addEventListener("activate", event => {
  event.waitUntil(caches.keys().then(keys => Promise.all(keys.filter(key => key.startsWith("stemlab-missionhq-board-") && key !== CACHE_NAME).map(key => caches.delete(key)))).then(() => self.clients.claim()));
});

self.addEventListener("fetch", event => {
  const request = event.request;
  if (request.method !== "GET" || new URL(request.url).origin !== self.location.origin) return;
  event.respondWith((async () => {
    try {
      const response = await fetch(request);
      if (response.ok) {
        const cache = await caches.open(CACHE_NAME);
        cache.put(request, response.clone());
      }
      return response;
    } catch (error) {
      const cached = await caches.match(request);
      if (cached) return cached;
      if (request.mode === "navigate") {
        const shell = await caches.match("./index.html");
        if (shell) return shell;
      }
      throw error;
    }
  })());
});
