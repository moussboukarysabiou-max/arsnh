/* ARSNH — gestion unique du menu responsive */
(()=>{'use strict';
const toggle=document.querySelector('.menu-toggle');
const nav=document.querySelector('.nav');
if(!toggle||!nav||toggle.dataset.arsnhMenuBound==='true')return;
toggle.dataset.arsnhMenuBound='true';
const close=()=>{nav.classList.remove('is-open');toggle.setAttribute('aria-expanded','false');toggle.textContent=toggle.dataset.closedLabel||'Menu';};
const open=()=>{nav.classList.add('is-open');toggle.setAttribute('aria-expanded','true');toggle.textContent=toggle.dataset.openLabel||'Fermer';};
toggle.addEventListener('click',()=>nav.classList.contains('is-open')?close():open());
nav.querySelectorAll('a').forEach(a=>a.addEventListener('click',close));
document.addEventListener('keydown',e=>{if(e.key==='Escape')close();});
window.addEventListener('resize',()=>{if(window.innerWidth>960)close();});
})();
