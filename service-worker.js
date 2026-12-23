
const CACHE_NAME = "arsnh-static-v6";
const APP_ROOT = "/arsnh/";
const CACHE_PREFIX = "arsnh-static-";

const LEGACY_CACHES = [
  "arsnh-v1",
  "arsnh-static-v2"
];

const FILES_TO_CACHE = [
  APP_ROOT,
  `${APP_ROOT}manifest.json`,
  `${APP_ROOT}oain-data.html`
];

// Installation de la nouvelle version
self.addEventListener("install", (event) => {
  event.waitUntil(
    caches.open(CACHE_NAME)
      .then((cache) => cache.addAll(FILES_TO_CACHE))
  );
});

// Activation et nettoyage des anciens caches ARSNH
self.addEventListener("activate", (event) => {
  event.waitUntil(
    caches.keys()
      .then((keys) => Promise.all(
        keys
          .filter((key) =>
            (key.startsWith(CACHE_PREFIX) ||
             LEGACY_CACHES.includes(key)) &&
            key !== CACHE_NAME
          )
          .map((key) => caches.delete(key))
      ))
      .then(() => self.clients.claim())
  );
});

// Autoriser l'activation après validation par l'utilisateur
self.addEventListener("message", (event) => {
  if (event.data === "SKIP_WAITING") {
    self.skipWaiting();
  }
});

// Réseau prioritaire, cache en secours
self.addEventListener("fetch", (event) => {
  const request = event.request;

  if (request.method !== "GET") return;

  const url = new URL(request.url);

  if (
    url.origin !== self.location.origin ||
    !url.pathname.startsWith(APP_ROOT)
  ) return;

  const isNavigation = request.mode === "navigate";

  const isStaticFile =
    /\.(html|css|js|json|svg|png|jpg|jpeg|webp|ico|woff2?)$/i
      .test(url.pathname);

  if (!isNavigation && !isStaticFile) return;

  event.respondWith((async () => {
    try {
      const response = await fetch(request, {
        cache: "no-cache"
      });

      if (response.ok && response.type === "basic") {
        const cache = await caches.open(CACHE_NAME);
        await cache.put(request, response.clone());
      }

      return response;

    } catch (error) {
      const cached = await caches.match(request);

      if (cached) return cached;

      if (isNavigation) {
        return await caches.match(APP_ROOT) || Response.error();
      }

      return Response.error();
    }
  })());
});
