
const CACHE_NAME = "arsnh-static-v2";
const CACHE_PREFIX = "arsnh-static-";

const APP_ROOT = "/arsnh/";

const FILES_TO_CACHE = [
  APP_ROOT,
  `${APP_ROOT}manifest.json`
];

// Installation de la nouvelle version
self.addEventListener("install", (event) => {
  event.waitUntil(
    caches.open(CACHE_NAME)
      .then((cache) => cache.addAll(FILES_TO_CACHE))
      .then(() => self.skipWaiting())
  );
});

// Activation et nettoyage des anciens caches ARSNH uniquement
self.addEventListener("activate", (event) => {
  event.waitUntil(
    caches.keys()
      .then((keys) =>
        Promise.all(
          keys
            .filter((key) =>
              key.startsWith(CACHE_PREFIX) && key !== CACHE_NAME
            )
            .map((key) => caches.delete(key))
        )
      )
      .then(() => self.clients.claim())
  );
});

// Réseau prioritaire : récupérer les dernières versions disponibles
self.addEventListener("fetch", (event) => {
  const request = event.request;

  if (request.method !== "GET") return;

  const url = new URL(request.url);

  if (url.origin !== self.location.origin) return;

  const isNavigation = request.mode === "navigate";

  const isStaticFile =
    /\.(html|css|js|json|svg|png|jpg|jpeg|webp|ico|woff2?)$/i
      .test(url.pathname);

  if (!isNavigation && !isStaticFile) return;

  event.respondWith(
    fetch(request)
      .then((response) => {
        if (
          response.ok &&
          response.type === "basic" &&
          response.headers.get("Cache-Control") !== "no-store"
        ) {
          const copy = response.clone();

          event.waitUntil(
            caches.open(CACHE_NAME)
              .then((cache) => cache.put(request, copy))
          );
        }

        return response;
      })
      .catch(async () => {
        const cached = await caches.match(request);

        if (cached) return cached;

        if (isNavigation) {
          return (
            await caches.match(APP_ROOT) ||
            Response.error()
          );
        }

        return Response.error();
      })
  );
});
