/* ARSNH — Service worker hors ligne
   Les pages et fichiers de base sont préchargés à l'installation.
   Les ressources consultées ensuite sont conservées automatiquement.
*/
const APP_ROOT = "/arsnh/";
const CACHE_PREFIX = "arsnh-offline-";
const CACHE_NAME = CACHE_PREFIX + "v7";

const CORE_FILES = [
  APP_ROOT,
  APP_ROOT + "index.html",
  APP_ROOT + "manifest.json",
  APP_ROOT + "offline.html",
  APP_ROOT + "a-propos.html",
  APP_ROOT + "formations.html",
  APP_ROOT + "recherche-scientifique.html",
  APP_ROOT + "skills.html",
  APP_ROOT + "ressources.html",
  APP_ROOT + "contact.html",
  APP_ROOT + "laboratoire-donnees.html",
  APP_ROOT + "outils-calcul.html",
  APP_ROOT + "evaluation-anthropometrique.html",
  APP_ROOT + "diversite-alimentaire.html",
  APP_ROOT + "data-hub.html",
  APP_ROOT + "repertoire-panafricain.html",
  APP_ROOT + "repertoire-afrique.json",
  APP_ROOT + "plateforme-attestations.html",
  APP_ROOT + "navigation-retour.js",
  APP_ROOT + "arsnh-visual.js"
];

self.addEventListener("install", event => {
  event.waitUntil((async () => {
    const cache = await caches.open(CACHE_NAME);
    // Une ressource indisponible ne doit pas empêcher toute l'installation.
    await Promise.allSettled(CORE_FILES.map(async path => {
      try {
        const response = await fetch(path, { cache: "reload" });
        if (response.ok && response.type === "basic") {
          await cache.put(path, response);
        }
      } catch (error) {
        console.warn("ARSNH : ressource non préchargée", path, error);
      }
    }));
    await self.skipWaiting();
  })());
});

self.addEventListener("activate", event => {
  event.waitUntil((async () => {
    const keys = await caches.keys();
    await Promise.all(keys
      .filter(key => key.startsWith(CACHE_PREFIX) && key !== CACHE_NAME)
      .map(key => caches.delete(key)));
    await self.clients.claim();
  })());
});

self.addEventListener("message", event => {
  if (event.data === "SKIP_WAITING") self.skipWaiting();
  if (event.data === "ARSNH_CLEAR_OFFLINE_CACHE") {
    event.waitUntil(caches.delete(CACHE_NAME));
  }
});

self.addEventListener("fetch", event => {
  const request = event.request;
  if (request.method !== "GET") return;

  const url = new URL(request.url);
  if (url.origin !== self.location.origin ||
      !url.pathname.startsWith(APP_ROOT)) return;

  const isNavigation = request.mode === "navigate";
  const isStatic = /\.(?:html|css|js|json|svg|png|jpe?g|webp|ico|woff2?|pdf|csv|xlsx?)$/i.test(url.pathname);
  if (!isNavigation && !isStatic) return;

  event.respondWith((async () => {
    const cache = await caches.open(CACHE_NAME);

    if (isNavigation) {
      try {
        const response = await fetch(request);
        if (response && response.ok) {
          await cache.put(request, response.clone());
          return response;
        }
      } catch (_) {
        // Réseau absent : utiliser la copie locale.
      }
      const cachedPage = await cache.match(request, { ignoreSearch: true });
      if (cachedPage) return cachedPage;
      const rootPage = await cache.match(APP_ROOT);
      if (rootPage) return rootPage;
      const offlinePage = await cache.match(APP_ROOT + "offline.html");
      if (offlinePage) return offlinePage;
      return new Response("ARSNH est hors ligne. Reconnectez-vous pour charger cette page.", {
        status: 503,
        headers: { "Content-Type": "text/plain; charset=utf-8" }
      });
    }

    // Fichiers statiques : réponse locale immédiate, mise à jour réseau ensuite.
    const cached = await cache.match(request, { ignoreSearch: true });
    if (cached) {
      event.waitUntil((async () => {
        try {
          const fresh = await fetch(request);
          if (fresh && fresh.ok && fresh.type === "basic") {
            await cache.put(request, fresh.clone());
          }
        } catch (_) {}
      })());
      return cached;
    }

    try {
      const response = await fetch(request);
      if (response && response.ok && response.type === "basic") {
        await cache.put(request, response.clone());
      }
      return response;
    } catch (_) {
      return new Response("Cette ressource n'est pas encore disponible hors connexion. Ouvrez-la une fois avec Internet pour la conserver sur cet appareil.", {
        status: 503,
        headers: { "Content-Type": "text/plain; charset=utf-8" }
      });
    }
  })());
});
