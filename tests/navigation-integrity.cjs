"use strict";
const fs = require("node:fs");
const path = require("node:path");
const ROOT = process.cwd();
const BASE = "https://moussboukarysabiou-max.github.io";
const SITE_PREFIX = "/arsnh/";
const ignoredDirs = new Set([".git", "node_modules", ".github"]);
const htmlFiles = [];
function walk(dir) {
  for (const entry of fs.readdirSync(dir, {withFileTypes:true})) {
    if (entry.isDirectory()) {
      if (!ignoredDirs.has(entry.name)) walk(path.join(dir, entry.name));
    } else if (entry.isFile() && entry.name.toLowerCase().endsWith(".html")) {
      htmlFiles.push(path.join(dir, entry.name));
    }
  }
}
walk(ROOT);
const failures = [];
let checked = 0;
for (const file of htmlFiles) {
  const source = fs.readFileSync(file, "utf8");
  if (!path.basename(file).startsWith("google") && !source.includes("navigation-retour.js")) {
    failures.push({source:path.relative(ROOT,file), reference:"navigation-retour.js absent", resolved:"Ajouter le script de navigation globale"});
  }
  const attr = /\b(?:href|src|poster)\s*=\s*(["'])(.*?)\1/gi;
  let match;
  while ((match = attr.exec(source))) {
    const raw = match[2].trim();
    if (!raw || raw.startsWith("#") || /^(?:data:|javascript:|mailto:|tel:|blob:)/i.test(raw) || raw.includes("${") || raw.includes("'+") || raw.includes("'+")) continue;
    let url;
    try { url = new URL(raw, BASE + SITE_PREFIX + path.relative(ROOT, file).replaceAll(path.sep, "/")); }
    catch { continue; }
    if (url.origin !== BASE) continue;
    let pathname = decodeURIComponent(url.pathname);
    if (pathname.startsWith(SITE_PREFIX)) pathname = pathname.slice(SITE_PREFIX.length);
    else if (pathname.startsWith("/")) pathname = pathname.slice(1);
    let target = path.resolve(ROOT, pathname);
    if (!target.startsWith(ROOT + path.sep) && target !== ROOT) continue;
    if (pathname.endsWith("/") || !path.extname(pathname)) target = path.join(target, "index.html");
    checked++;
    if (!fs.existsSync(target) || !fs.statSync(target).isFile()) {
      failures.push({source:path.relative(ROOT,file), reference:raw, resolved:path.relative(ROOT,target)});
    }
  }
}
console.log("Pages HTML analysées :", htmlFiles.length);
console.log("Références locales vérifiées :", checked);
if (failures.length) {
  console.error("Références locales introuvables :", failures.length);
  for (const item of failures) console.error(`- ${item.source} -> ${item.reference} (attendu: ${item.resolved})`);
  process.exit(1);
}
console.log("Contrôle des références locales : SUCCÈS");
