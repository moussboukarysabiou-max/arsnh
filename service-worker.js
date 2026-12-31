/* ARSNH — Service worker PWA hors connexion, cache applicatif v25 */
"use strict";
const ROOT="/arsnh/";
const CACHE_PREFIX="arsnh-offline-";
const CACHE_NAME=CACHE_PREFIX+"v37";
const CORE=[
  "/arsnh/","/arsnh/index.html","/arsnh/presentation-arsnh.html","/arsnh/ai-innovation-studio.html","/arsnh/manifest.json","/arsnh/offline.html",
  "/arsnh/logo_EwMO.svg","/arsnh/icon-192.png","/arsnh/icon-512.png","/arsnh/notification-icon.svg",
  "/arsnh/arsnh-visual.css","/arsnh/arsnh-visual.js","/arsnh/navigation-retour.js",
  "/arsnh/a-propos.html","/arsnh/formations.html","/arsnh/recherche-scientifique.html",
  "/arsnh/skills.html","/arsnh/ressources.html","/arsnh/contact.html",
  "/arsnh/laboratoire-donnees.html","/arsnh/outils-calcul.html","/arsnh/evaluation-anthropometrique.html",
  "/arsnh/diversite-alimentaire.html","/arsnh/data-hub.html","/arsnh/observatoire-donnees-afrique.html",
  "/arsnh/nutri-equity-africa.html","/arsnh/nutri-stat-africa.html","/arsnh/arsnh-evidence-africa.html",
  "/arsnh/nutri-career-africa.html","/arsnh/nutri-policy-africa.html","/arsnh/nutri-country-profiles.html",
  "/arsnh/nutri-intelligence-africa.html","/arsnh/repertoire-panafricain.html","/arsnh/repertoire-afrique.json",
  "/arsnh/plateforme-attestations.html","/arsnh/analyse-descriptive.html","/arsnh/portail-arsnh.html",
  "/arsnh/espace-pedagogique.html","/arsnh/suivi-pedagogique.html","/arsnh/atelier-decisions-apprenants.html","/arsnh/portfolio-competences-apprenant.html","/arsnh/parcours-adaptatif-apprenant.html","/arsnh/nutriverse-africa.html","/arsnh/acsp.html",
  "/arsnh/arsnh-services.html","/arsnh/verifier-attestation.html","/arsnh/academie-arsnh.html",
  "/arsnh/centre-connaissances.html","/arsnh/module-03.html","/arsnh/module-04.html",
  "/arsnh/module-05.html","/arsnh/module-07.html","/arsnh/bibliotheque-videos.html",
  "/arsnh/domaines-scientifiques.html","/arsnh/portail-scientifique.html","/arsnh/workspace-chercheur.html","/arsnh/laboratoire-innovation.html",
  "/arsnh/programmes/sahel-assiette.html","/arsnh/programmes/oaini-afrique.html","/arsnh/programmes/afrifood-trace.html",
  "/arsnh/referentiel-indicateurs-nutrition.html","/arsnh/referentiel-indicateurs-nutrition.json",
  "/arsnh/charte-scientifique.html","/arsnh/bibliotheque-references.html","/arsnh/enseignements.html",
  "/arsnh/boite-a-outils.html","/arsnh/references-oms.js","/arsnh/demande-attestation.html",
  "/arsnh/boite-a-outils-methodologiques.html","/arsnh/module-direct.js",
  "/arsnh/administration-credits-ia.html","/arsnh/recherche.html","/arsnh/gestion-revues.html",
  "/arsnh/revue-systematique-prisma.html"
];
const EXTERNAL_HOSTS=new Set(["cdn.jsdelivr.net","cdnjs.cloudflare.com","fonts.googleapis.com","fonts.gstatic.com","images.unsplash.com","plus.unsplash.com"]);

async function precacheCore(){
 const cache=await caches.open(CACHE_NAME);
 const results=await Promise.allSettled(CORE.map(async url=>{
  const response=await fetch(url,{cache:"reload"});
  if(!response.ok)throw new Error("HTTP "+response.status+" "+url);
  await cache.put(url,response);
 }));
 return {attempted:CORE.length,cached:results.filter(x=>x.status==="fulfilled").length,failed:results.filter(x=>x.status==="rejected").length};
}

self.addEventListener("install",event=>{
 event.waitUntil((async()=>{await precacheCore();await self.skipWaiting();})());
});

self.addEventListener("activate",event=>{
 event.waitUntil((async()=>{
  const keys=await caches.keys();
  await Promise.all(keys.filter(k=>k.startsWith(CACHE_PREFIX)&&k!==CACHE_NAME).map(k=>caches.delete(k)));
  await self.clients.claim();
 })());
});

self.addEventListener("message",event=>{
 if(event.data==="SKIP_WAITING"){self.skipWaiting();return;}
 if(event.data==="ARSNH_PRECACHE"){
  event.waitUntil((async()=>{
   const result=await precacheCore();
   if(event.source)event.source.postMessage({type:"ARSNH_PRECACHE_DONE",attempted:result.attempted,total:result.attempted,cached:result.cached,failed:result.failed});
  })());
 }
});

self.addEventListener("fetch",event=>{
 const request=event.request;
 if(request.method!=="GET")return;
 const url=new URL(request.url);

 if(url.origin!==self.location.origin){
  if(!EXTERNAL_HOSTS.has(url.hostname)||!["script","style","font","image"].includes(request.destination))return;
  event.respondWith((async()=>{
   const cache=await caches.open(CACHE_NAME);
   const cached=await cache.match(request);
   if(cached)return cached;
   try{
    const response=await fetch(request);
    if(response&&(response.ok||response.type==="opaque"))await cache.put(request,response.clone());
    return response;
   }catch(_){
    return new Response("Cette ressource externe n'est pas encore disponible hors connexion.",{status:503,headers:{"Content-Type":"text/plain; charset=utf-8"}});
   }
  })());
  return;
 }

 if(!url.pathname.startsWith(ROOT))return;
 const isNavigation=request.mode==="navigate";
 const isStatic=/\.(?:html|css|js|json|svg|png|jpe?g|webp|ico|woff2?|pdf|csv|xlsx?)$/i.test(url.pathname);
 if(!isNavigation&&!isStatic)return;

 event.respondWith((async()=>{
  const cache=await caches.open(CACHE_NAME);
  if(isNavigation){
   try{
    const fresh=await fetch(request);
    if(fresh&&fresh.ok){await cache.put(request,fresh.clone());return fresh;}
   }catch(_){}
   const saved=await cache.match(request,{ignoreSearch:true});
   if(saved)return saved;
   const home=await cache.match(ROOT)||await cache.match(ROOT+"index.html");
   if(home)return home;
   const fallback=await cache.match(ROOT+"offline.html");
   if(fallback)return fallback;
   return new Response("ARSNH est hors connexion. Retournez à l'accueil ou reconnectez-vous.",{status:503,headers:{"Content-Type":"text/plain; charset=utf-8"}});
  }
  if(/\.html$/i.test(url.pathname)){
   try{
    const fresh=await fetch(request,{cache:"no-store"});
    if(fresh&&fresh.ok){await cache.put(request,fresh.clone());return fresh;}
   }catch(_){}
   const savedHtml=await cache.match(request,{ignoreSearch:true});
   if(savedHtml)return savedHtml;
  }
  const saved=await cache.match(request,{ignoreSearch:true});
  if(saved){
   event.waitUntil((async()=>{try{const fresh=await fetch(request);if(fresh&&fresh.ok)await cache.put(request,fresh.clone());}catch(_){}})());
   return saved;
  }
  try{
   const response=await fetch(request);
   if(response&&response.ok)await cache.put(request,response.clone());
   return response;
  }catch(_){
   return new Response("Cette ressource n'a pas encore été enregistrée. Connectez-vous et ouvrez-la une fois pour l'utiliser hors ligne.",{status:503,headers:{"Content-Type":"text/plain; charset=utf-8"}});
  }
 })());
});

self.addEventListener("push",event=>{
 let data={};
 try{data=event.data?event.data.json():{};}catch(_){data={body:event.data?.text()||""};}
 const options={
  body:data.body||"Vous avez une nouvelle notification.",
  icon:ROOT+"icon-512.png",
  badge:ROOT+"notification-icon.svg",
  image:ROOT+"icon-512.png",
  tag:data.notificationId||"arsnh-notification",
  renotify:true,
  silent:false,
  vibrate:[200,100,200,100,300],
  dir:"auto",
  timestamp:Date.now(),
  data:{url:data.url||ROOT+"espace-pedagogique.html"}
 };
 event.waitUntil(self.registration.showNotification(data.title||"ARSNH",options));
});

self.addEventListener("notificationclick",event=>{
 event.notification.close();
 const target=new URL(event.notification.data?.url||ROOT+"espace-pedagogique.html",self.location.origin).href;
 event.waitUntil((async()=>{
  const clients=await self.clients.matchAll({type:"window",includeUncontrolled:true});
  for(const client of clients){
   if("focus" in client){await client.navigate(target);return client.focus();}
  }
  if(self.clients.openWindow)return self.clients.openWindow(target);
 })());
});
