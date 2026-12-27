/* ARSNH — Service worker PWA hors connexion, version 8 */
"use strict";
const ROOT = "/arsnh/";
const CACHE_PREFIX = "arsnh-offline-";
const CACHE_NAME = CACHE_PREFIX + "v8";
const CORE = [
  "/arsnh/",
  "/arsnh/index.html",
  "/arsnh/manifest.json",
  "/arsnh/offline.html",
  "/arsnh/logo_EwMO.svg",
  "/arsnh/icon-192.png",
  "/arsnh/icon-512.png",
  "/arsnh/arsnh-visual.css",
  "/arsnh/arsnh-visual.js",
  "/arsnh/navigation-retour.js",
  "/arsnh/a-propos.html",
  "/arsnh/formations.html",
  "/arsnh/recherche-scientifique.html",
  "/arsnh/skills.html",
  "/arsnh/ressources.html",
  "/arsnh/contact.html",
  "/arsnh/laboratoire-donnees.html",
  "/arsnh/outils-calcul.html",
  "/arsnh/evaluation-anthropometrique.html",
  "/arsnh/diversite-alimentaire.html",
  "/arsnh/data-hub.html",
  "/arsnh/repertoire-panafricain.html",
  "/arsnh/repertoire-afrique.json",
  "/arsnh/plateforme-attestations.html",
  "/arsnh/analyse-descriptive.html",
  "/arsnh/portail-arsnh.html",
  "/arsnh/espace-pedagogique.html",
  "/arsnh/nutriverse-africa.html",
  "/arsnh/acsp.html",
  "/arsnh/arsnh-services.html",
  "/arsnh/verifier-attestation.html",
  "/arsnh/academie-arsnh.html",
  "/arsnh/centre-connaissances.html",
  "/arsnh/module-03.html",
  "/arsnh/module-04.html",
  "/arsnh/module-05.html",
  "/arsnh/module-07.html",
  "/arsnh/bibliotheque-videos.html",
  "/arsnh/domaines-scientifiques.html",
  "/arsnh/portail-scientifique.html",
  "/arsnh/charte-scientifique.html",
  "/arsnh/bibliotheque-references.html",
  "/arsnh/enseignements.html",
  "/arsnh/boite-a-outils.html",
  "/arsnh/references-oms.js",
  "/arsnh/demande-attestation.html",
  "/arsnh/boite-a-outils-methodologiques.html",
  "/arsnh/module-direct.js",
  "/arsnh/administration-credits-ia.html",
  "/arsnh/recherche.html"
];* ARSNH — Service worker PWA hors connexion, version 8 */
"use strict";
const ROOT = "/arsnh/";
const CACHE_PREFIX = "arsnh-offline-";
const CACHE_NAME = CACHE_PREFIX + "v8";
const CORE = [
  "", "index.html", "manifest.json", "offline.html", "logo_EwMO.svg",
  "arsnh-visual.css", "arsnh-visual.js", "navigation-retour.js",
  "a-propos.html", "formations.html", "recherche-scientifique.html",
  "skills.html", "ressources.html", "contact.html",
  "laboratoire-donnees.html", "outils-calcul.html",
  "evaluation-anthropometrique.html", "diversite-alimentaire.html",
  "data-hub.html", "repertoire-panafricain.html", "repertoire-afrique.json",
  "plateforme-attestations.html", "analyse-descriptive.html",
  "portail-arsnh.html", "espace-pedagogique.html", "nutriverse-africa.html",
  "acsp.html", "arsnh-services.html", "verifier-attestation.html",
  "academie-arsnh.html", "centre-connaissances.html",
  "module-03.html", "module-04.html", "module-05.html", "module-07.html",
  "bibliotheque-videos.html", "domaines-scientifiques.html",
  "portail-scientifique.html", "charte-scientifique.html",
  "bibliotheque-references.html", "enseignements.html",
  "boite-a-outils.html", "references-oms.js", "demande-attestation.html",
  "boite-a-outils-methodologiques.html", "module-direct.js"
].map(path => ROOT + path);

const EXTERNAL_HOSTS = new Set([
  "cdn.jsdelivr.net", "cdnjs.cloudflare.com",
  "fonts.googleapis.com", "fonts.gstatic.com",
  "images.unsplash.com", "plus.unsplash.com"
]);

async function cacheCore() {
  const cache = await caches.open(CACHE_NAME);
  const results = await Promise.allSettled(CORE.map(async url => {
    const response = await fetch(url, { cache: "reload" });
    if (!response.ok) throw new Error("HTTP " + response.status + " — " + url);
    await cache.put(url, response);
  }));
  return {
    cached: results.filter(x => x.status === "fulfilled").length,
    failed: results.filter(x => x.status === "rejected").length
  };
}

self.addEventListener("install", event => {
  event.waitUntil((async () => {
    await cacheCore();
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
  if (event.data === "SKIP_WAITING") {
    self.skipWaiting();
    return;
  }
  if (event.data === "ARSNH_PRECACHE") {
    event.waitUntil((async () => {
      const result = await cacheCore();
      if (event.source) event.source.postMessage({
        type: "ARSNH_PRECACHE_DONE",
        cached: result.cached,
        failed: result.failed
      });
    })());
  }
});

self.addEventListener("fetch", event => {
  const request = event.request;
  if (request.method !== "GET") return;
  const url = new URL(request.url);

  // Cache hors-ligne des bibliothèques CDN utilisées par les outils.
  if (url.origin !== self.location.origin) {
    if (!EXTERNAL_HOSTS.has(url.hostname) ||
        !["script", "style", "font", "image"].includes(request.destination)) return;
    event.respondWith((async () => {
      const cache = await caches.open(CACHE_NAME);
      const cached = await cache.match(request);
      if (cached) return cached;
      try {
        const response = await fetch(request);
        if (response && (response.ok || response.type === "opaque")) {
          await cache.put(request, response.clone());
        }
        return response;
      } catch (_) {
        return new Response("Bibliothèque non disponible hors connexion. Ouvrez cette fonction une fois avec Internet.", {
          status: 503,
          headers: { "Content-Type": "text/plain; charset=utf-8" }
        });
      }
    })());
    return;
  }

  if (!url.pathname.startsWith(ROOT)) return;
  const navigation = request.mode === "navigate";
  const staticAsset = /\.(?:html|css|js|json|svg|png|jpe?g|webp|ico|woff2?|pdf|csv|xlsx?)$/i.test(url.pathname);
  if (!navigation && !staticAsset) return;

  event.respondWith((async () => {
    const cache = await caches.open(CACHE_NAME);

    if (navigation) {
      try {
        const response = await fetch(request);
        if (response && response.ok) {
          await cache.put(request, response.clone());
          return response;
        }
      } catch (_) {}
      const cached = await cache.match(request, { ignoreSearch: true });
      if (cached) return cached;
      const home = await cache.match(ROOT) || await cache.match(ROOT + "index.html");
      if (home) return home;
      const offline = await cache.match(ROOT + "offline.html");
      if (offline) return offline;
      return new Response("ARSNH est hors connexion. Retournez à l'accueil ou reconnectez-vous.", {
        status: 503, headers: { "Content-Type": "text/plain; charset=utf-8" }
      });
    }

    const cached = await cache.match(request, { ignoreSearch: true });
    if (cached) {
      // Actualisation silencieuse en arrière-plan ; ne bloque jamais l'accès hors ligne.
      event.waitUntil((async () => {
        try {
          const fresh = await fetch(request);
          if (fresh && fresh.ok) await cache.put(request, fresh.clone());
        } catch (_) {}
      })());
      return cached;
    }
    try {
      const response = await fetch(request);
      if (response && response.ok) await cache.put(request, response.clone());
      return response;
    } catch (_) {
      return new Response("Cette ressource n'a pas encore été enregistrée. Connectez-vous et ouvrez-la une fois pour l'utiliser hors ligne.", {
        status: 503, headers: { "Content-Type": "text/plain; charset=utf-8" }
      });
    }
  })());
});
