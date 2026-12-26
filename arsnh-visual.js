(()=>{'use strict';const reduced=matchMedia('(prefers-reduced-motion: reduce)').matches;const path=location.pathname.split('/').pop()||'index.html';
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
'portail-scientifique.html':['Le portail des ressources ARSNH','photo-1451187580459-43490279c0fa']};
const v=visuals[path];if(v&&!document.querySelector('.arsnh-visual-banner')){const h=document.querySelector('header,.site-header,[role=banner]'),m=document.querySelector('main'),b=document.createElement('section');b.className='arsnh-visual-banner';b.setAttribute('aria-label',v[0]);const i=document.createElement('img');i.src='https://images.unsplash.com/'+v[1]+'?auto=format&fit=crop&w=1800&q=78';i.alt='';i.loading='eager';i.decoding='async';const c=document.createElement('div');c.className='arsnh-visual-caption';c.append(document.createTextNode('ACADÉMIE DE RECHERCHE EN NUTRITION HUMAINE'));const s=document.createElement('strong');s.textContent=v[0];c.append(s);b.append(i,c);if(h?.parentNode)h.parentNode.insertBefore(b,h.nextSibling);else if(m?.parentNode)m.parentNode.insertBefore(b,m)}
const p=document.createElement('div');p.className='arsnh-progress';document.body.append(p);const upd=()=>{const max=document.documentElement.scrollHeight-innerHeight;p.style.width=(max>0?scrollY/max*100:0)+'%'};addEventListener('scroll',upd,{passive:true});upd();
const sel='main section,main article,.card,.module-card,.domain-card,.resource-card,.tool-card,.feature-card,.stat-card,.quick-card,.step-card,.panel,.result-card';const els=document.querySelectorAll(sel);if(!reduced&&'IntersectionObserver'in window){const io=new IntersectionObserver(es=>es.forEach(e=>{if(e.isIntersecting){e.target.classList.add('arsnh-visible');io.unobserve(e.target)}}),{threshold:.08,rootMargin:'0px 0px -30px'});els.forEach(e=>{if(!e.classList.contains('arsnh-reveal')){e.classList.add('arsnh-reveal');io.observe(e)}})}else els.forEach(e=>e.classList.add('arsnh-visible'));
})();