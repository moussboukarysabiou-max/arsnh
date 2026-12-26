/* ARSNH — ouverture directe des modules, indépendante du formulaire de connexion. */
(function () {
  "use strict";
  function requestedCode() {
    var hash = (window.location.hash.match(/^#(M[0-9]{2})$/i) || [])[1];
    var query = new URLSearchParams(window.location.search).get("module");
    var code = String(hash || query || "").trim().toUpperCase();
    return /^M[0-9]{2}$/.test(code) ? code : null;
  }
  function openRequestedModule() {
    var code = requestedCode();
    if (!code) return;
    try {
      if (typeof window.ARSNH_OPEN_MODULE === "function") {
        window.ARSNH_OPEN_MODULE(code, "cours");
        return;
      }
      var button = document.querySelector('[data-open="' + code + '"][data-tab="cours"]');
      if (button) {
        button.click();
        return;
      }
      var notice = document.createElement("div");
      notice.setAttribute("role", "alert");
      notice.style.cssText = "margin:18px;padding:16px;border:2px solid #b45309;background:#fff7ed;color:#7c2d12;border-radius:10px";
      notice.textContent = "Le module " + code + " n'a pas pu être ouvert : le moteur pédagogique n'est pas disponible. Rechargez la page ; si le problème persiste, contactez l'administration ARSNH.";
      var main = document.querySelector("main") || document.body;
      main.prepend(notice);
    } catch (error) {
      console.error("ARSNH module opening error:", error);
    }
  }
  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", openRequestedModule, { once: true });
  } else {
    openRequestedModule();
  }
  window.addEventListener("load", openRequestedModule, { once: true });
  window.setTimeout(openRequestedModule, 500);
})();
