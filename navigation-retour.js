/* Navigation globale ARSNH — retour interne fiable et accès directs */
(()=>{'use strict';
if(document.getElementById('arsnh-global-navigation'))return;
const css=document.createElement('style');
css.textContent=`
#arsnh-global-navigation{position:fixed!important;left:18px!important;bottom:calc(18px + env(safe-area-inset-bottom,0px))!important;z-index:2147483000!important;display:flex!important;gap:9px!important;align-items:center!important;visibility:visible!important;opacity:1!important;pointer-events:auto!important;font-family:Arial,sans-serif!important}
#arsnh-global-navigation .arsnh-nav-btn{appearance:none!important;display:inline-flex!important;align-items:center!important;justify-content:center!important;gap:8px!important;min-height:46px!important;padding:0 17px!important;border:2px solid #fff!important;border-radius:999px!important;background:#173b32!important;color:#fff!important;text-decoration:none!important;font:700 13px/1 Arial,sans-serif!important;box-shadow:0 5px 20px rgba(0,0,0,.24)!important;cursor:pointer!important;white-space:nowrap!important}
#arsnh-global-navigation .arsnh-nav-btn:hover{background:#28634d!important}
#arsnh-global-navigation .arsnh-nav-home{background:#d8a94e!important;color:#173b32!important;border-color:#173b32!important}
#arsnh-global-navigation .arsnh-nav-btn:focus-visible{outline:3px solid #d8a94e!important;outline-offset:3px!important}
@media(max-width:600px){body{padding-bottom:calc(82px + env(safe-area-inset-bottom,0px))!important}#arsnh-global-navigation{left:0!important;right:0!important;bottom:0!important;width:100%!important;justify-content:space-around!important;gap:5px!important;padding:8px 8px calc(8px + env(safe-area-inset-bottom,0px))!important;background:#102f28!important;border-top:1px solid #ffffff30!important;box-shadow:0 -5px 22px rgba(0,0,0,.18)!important;border-radius:14px 14px 0 0!important}#arsnh-global-navigation .arsnh-nav-btn{flex:1 1 0!important;min-width:0!important;min-height:48px!important;padding:0 6px!important;font-size:11px!important;white-space:normal!important;text-align:center!important;line-height:1.15!important;border-radius:12px!important}#arsnh-global-navigation .arsnh-nav-btn:first-child{flex:0.9 1 0!important}#arsnh-global-navigation .arsnh-nav-home{flex:0.8 1 0!important}}
@media print{#arsnh-global-navigation{display:none!important}}
`;
document.head.appendChild(css);
const nav=document.createElement('nav');nav.id='arsnh-global-navigation';nav.setAttribute('aria-label','Navigation rapide ARSNH');
const back=document.createElement('button');back.type='button';back.className='arsnh-nav-btn';back.textContent='← Retour';back.title='Revenir à la page ARSNH précédente';
back.addEventListener('click',()=>{
 let internal=false;
 try{const previous=new URL(document.referrer);internal=previous.origin===location.origin&&previous.pathname.startsWith('/arsnh/')}catch(e){}
 if(internal&&history.length>1)history.back();
 else location.assign('/arsnh/espace-pedagogique.html');
});
const portal=document.createElement('a');portal.className='arsnh-nav-btn';portal.href='/arsnh/espace-pedagogique.html';portal.textContent='▣ Espace pédagogique';
const home=document.createElement('a');home.className='arsnh-nav-btn arsnh-nav-home';home.href='/arsnh/';home.textContent='⌂ Accueil';
nav.append(back,portal,home);document.body.appendChild(nav);
})();
