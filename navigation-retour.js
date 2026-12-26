/* Navigation globale ARSNH — bouton Retour fiable et toujours accessible */
(()=>{'use strict';
if(document.getElementById('arsnh-global-navigation'))return;
const css=document.createElement('style');
css.textContent=`
#arsnh-global-navigation{position:fixed!important;left:18px!important;bottom:calc(18px + env(safe-area-inset-bottom,0px))!important;z-index:2147483000!important;display:flex!important;gap:9px!important;align-items:center!important;visibility:visible!important;opacity:1!important;pointer-events:auto!important;font-family:Arial,sans-serif!important}
#arsnh-global-navigation .arsnh-nav-btn{appearance:none!important;display:inline-flex!important;align-items:center!important;justify-content:center!important;gap:8px!important;min-height:46px!important;padding:0 17px!important;border:2px solid #fff!important;border-radius:999px!important;background:#173b32!important;color:#fff!important;text-decoration:none!important;font:700 13px/1 Arial,sans-serif!important;box-shadow:0 5px 20px rgba(0,0,0,.24)!important;cursor:pointer!important;white-space:nowrap!important;transform:none!important}
#arsnh-global-navigation .arsnh-nav-btn:hover{background:#28634d!important;box-shadow:0 7px 22px rgba(0,0,0,.3)!important}
#arsnh-global-navigation .arsnh-nav-home{background:#d8a94e!important;color:#173b32!important;border-color:#173b32!important}
#arsnh-global-navigation .arsnh-nav-btn:focus-visible{outline:3px solid #d8a94e!important;outline-offset:3px!important}
@media(max-width:600px){#arsnh-global-navigation{left:10px!important;bottom:calc(10px + env(safe-area-inset-bottom,0px))!important;gap:6px!important}#arsnh-global-navigation .arsnh-nav-btn{min-height:44px!important;padding:0 13px!important;font-size:12px!important}}
@media print{#arsnh-global-navigation{display:none!important}}
`;
document.head.appendChild(css);
const nav=document.createElement('nav');nav.id='arsnh-global-navigation';nav.setAttribute('aria-label','Navigation rapide ARSNH');
const back=document.createElement('button');back.type='button';back.className='arsnh-nav-btn';back.textContent='← Retour';back.title='Revenir à la page précédente';
back.addEventListener('click',()=>{
 const ref=document.referrer;
 let internal=false;
 try{internal=!!ref&&new URL(ref).origin===location.origin&&new URL(ref).pathname.startsWith('/arsnh/')}catch(e){}
 if(internal&&history.length>1)history.back();
 else location.assign('/arsnh/');
});
const portal=document.createElement('a');portal.className='arsnh-nav-btn';portal.href='/arsnh/portail-arsnh.html';portal.textContent='☷ Portail';portal.setAttribute('aria-label','Ouvrir le portail central ARSNH');
const home=document.createElement('a');home.className='arsnh-nav-btn arsnh-nav-home';home.href='/arsnh/';home.textContent='⌂ Accueil';home.setAttribute('aria-label','Retour à l’accueil ARSNH');
nav.append(back,portal,home);document.body.appendChild(nav);
})();