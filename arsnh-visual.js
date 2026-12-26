/* ARSNH — interactions sûres, sans masquer les contenus */
(()=>{'use strict';
const reduced=window.matchMedia('(prefers-reduced-motion: reduce)').matches;
const path=location.pathname.split('/').pop()||'index.html';
const visuals={
'index.html':['ARSNH · Académie de Recherche en Nutrition Humaine','photo-1576091160399-112ba8d25d1d'],
'a-propos.html':['Notre vision scientifique','photo-1532094349884-543bc11b234d'],
'formations.html':['Former les compétences en nutrition humaine','photo-1516321318423-f06f85e504b3'],
'recherche-scientifique.html':['Explorer les preuves scientifiques','photo-1532094349884-543bc11b234d'],
'data-hub.html':['Données et ressources pour l’Afrique','photo-1551288049-bebda4e38f71'],
'centre-connaissances.html':['Comprendre · apprendre · approfondir','photo-1507842217343-583bb7270b66'],
'bibliotheque-documentaire.html':['Une bibliothèque au service de la rigueur','photo-1507842217343-583bb7270b66'],
'bibliotheque-references.html':['Références scientifiques et documentation','photo-1507842217343-583bb7270b66'],
'ressources.html':['Ressources scientifiques et professionnelles','photo-1456513080510-7bf3a84b82f8'],
'laboratoire-donnees.html':['Transformer les données en résultats fiables','photo-1551288049-bebda4e38f71'],
'outils-calcul.html':['Des outils méthodologiques pour la pratique','photo-1516321318423-f06f85e504b3'],
'diversite-alimentaire.html':['Mesurer la diversité alimentaire','photo-1490645935967-10de6ba17061'],
'evaluation-anthropometrique.html':['Évaluation nutritionnelle et anthropométrie','photo-1576091160399-112ba8d25d1d'],
'veille-scientifique.html':['Suivre les avancées de la science','photo-1434030216411-0b793f4b4173'],
'repertoire-panafricain.html':['Répertoire panafricain des données','photo-1529101091764-c3526bcf6c26'],
'atelier-recherche.html':['Méthodes et pratiques de recherche','photo-1531482615713-2afd69097998'],
'portail-scientifique.html':['Le portail des ressources ARSNH','photo-1451187580459-43490279c0fa']
};
const v=visuals[path];
if(v&&!document.querySelector('.arsnh-visual-banner')){
 const header=document.querySelector('header,.site-header,[role="banner"]');
 const main=document.querySelector('main');
 const banner=document.createElement('section');banner.className='arsnh-visual-banner';banner.setAttribute('aria-label',v[0]);
 const img=document.createElement('img');img.src='https://images.unsplash.com/'+v[1]+'?auto=format&fit=crop&w=1800&q=78';img.alt='';img.loading='eager';img.decoding='async';img.onerror=()=>img.remove();
 const caption=document.createElement('div');caption.className='arsnh-visual-caption';caption.append(document.createTextNode('ACADÉMIE DE RECHERCHE EN NUTRITION HUMAINE'));
 const strong=document.createElement('strong');strong.textContent=v[0];caption.append(strong);banner.append(img,caption);
 if(header&&header.parentNode)header.parentNode.insertBefore(banner,header.nextSibling);else if(main&&main.parentNode)main.parentNode.insertBefore(banner,main);
}
const progress=document.createElement('div');progress.className='arsnh-progress';document.body.append(progress);
const update=()=>{const max=document.documentElement.scrollHeight-window.innerHeight;progress.style.width=(max>0?Math.min(100,window.scrollY/max*100):0)+'%'};window.addEventListener('scroll',update,{passive:true});window.addEventListener('resize',update);update();
/* Ne jamais appliquer opacity:0 aux sections, panneaux d'onglets ou zones fonctionnelles. */
const selector='.card,.module-card,.domain-card,.resource-card,.tool-card,.feature-card,.stat-card,.quick-card,.step-card';
const cards=[...document.querySelectorAll(selector)].filter(el=>!el.closest('[hidden],[aria-hidden="true"],.hidden,[style*="display: none"]')&&el.getClientRects().length>0);
if(!reduced&&'IntersectionObserver'in window){
 const observer=new IntersectionObserver(entries=>entries.forEach(entry=>{if(entry.isIntersecting){entry.target.classList.add('arsnh-visible');observer.unobserve(entry.target)}}),{threshold:.06,rootMargin:'0px 0px -24px 0px'});
 cards.forEach(el=>{el.classList.add('arsnh-reveal');observer.observe(el)});
}else cards.forEach(el=>el.classList.add('arsnh-visible'));
})();