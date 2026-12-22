/* Navigation de retour ARSNH — commune aux pages du site */
(function(){
 if(document.getElementById("arsnh-global-navigation"))return;
 const style=document.createElement("style");
 style.textContent='#arsnh-global-navigation{position:fixed;right:18px;bottom:18px;z-index:99990;display:flex;gap:8px;align-items:center;font-family:Arial,sans-serif}#arsnh-global-navigation a,#arsnh-global-navigation button{display:inline-flex;align-items:center;justify-content:center;gap:7px;min-height:42px;padding:0 14px;border:1px solid rgba(255,255,255,.2);border-radius:24px;background:#173b32;color:#fff;text-decoration:none;font-size:12px;font-weight:700;box-shadow:0 5px 18px rgba(0,0,0,.2);cursor:pointer}#arsnh-global-navigation a:hover,#arsnh-global-navigation button:hover{background:#28634d;transform:translateY(-2px)}#arsnh-global-navigation .arsnh-home{background:#d8a94e;color:#173b32;border-color:#d8a94e}@media(max-width:600px){#arsnh-global-navigation{right:10px;bottom:10px;gap:6px}#arsnh-global-navigation a,#arsnh-global-navigation button{min-height:40px;padding:0 11px;font-size:11px}}';
 document.head.appendChild(style);
 const nav=document.createElement("div");nav.id="arsnh-global-navigation";nav.setAttribute("aria-label","Navigation rapide ARSNH");
 const back=document.createElement("button");back.type="button";back.textContent="← Retour";back.addEventListener("click",function(){if(window.history.length>1)window.history.back();else window.location.href="/arsnh/";});
 const home=document.createElement("a");home.className="arsnh-home";home.href="/arsnh/";home.textContent="⌂ Accueil";
 nav.append(back,home);document.body.appendChild(nav);
})();