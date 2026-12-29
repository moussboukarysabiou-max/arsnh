"use strict";
const fs = require("node:fs");
const path = require("node:path");
const { chromium } = require("playwright");
const BASE = process.env.ARSNH_TEST_BASE || "http://127.0.0.1:4173";
const ROOT = process.cwd();
const IGNORE = new Set([".git", "node_modules", ".github"]);
const NON_HTML_PAGES = new Set(["google3b149e91dc6433c6.html"]);
function walk(dir, out = []) {
  for (const entry of fs.readdirSync(dir, { withFileTypes: true })) {
    if (entry.isDirectory()) {
      if (!IGNORE.has(entry.name)) walk(path.join(dir, entry.name), out);
    } else if (entry.isFile() && entry.name.toLowerCase().endsWith(".html") && !NON_HTML_PAGES.has(path.relative(ROOT, path.join(dir, entry.name)).split(path.sep).join("/"))) {
      out.push(path.relative(ROOT, path.join(dir, entry.name)).split(path.sep).join("/"));
    }
  }
  return out;
}
(async () => {
  const files = walk(ROOT).sort();
  const browser = await chromium.launch({ headless: true });
  const failures = [];
  const page = await browser.newPage({ viewport: { width: 1365, height: 900 } });
  page.setDefaultNavigationTimeout(12000);
  for (const file of files) {
    const errors = [];
    const onError = error => errors.push(JSON.stringify({name:error.name,message:error.message,stack:error.stack||""}));
    page.on("pageerror", onError);
    try {
      const response = await page.goto(BASE + "/" + file, { waitUntil: "domcontentloaded" });
      if (!response || !response.ok()) {
        failures.push({ file, check: "HTTP", detail: response ? String(response.status()) : "aucune réponse" });
      }
      await page.waitForSelector("#arsnh-global-navigation", { state: "attached", timeout: 4000 });
      const controls = await page.locator("#arsnh-global-navigation .arsnh-nav-btn").count();
      if (controls !== 3) failures.push({ file, check: "navigation", detail: "3 contrôles attendus, reçus : " + controls });
      const hrefs = await page.locator("#arsnh-global-navigation a").evaluateAll(nodes => nodes.map(n => n.getAttribute("href")));
      if (!hrefs.includes("/arsnh/espace-pedagogique.html") || !hrefs.includes("/arsnh/")) {
        failures.push({ file, check: "liens navigation", detail: JSON.stringify(hrefs) });
      }
      const inlineSyntax = await page.locator("script:not([src])").evaluateAll(nodes => nodes.filter(node => node.type !== "module").map((node, index) => { try { new Function(node.textContent); return null; } catch (error) { return { index, name: error.name, message: error.message, stack: error.stack || "" }; } }).filter(Boolean));
      if (inlineSyntax.length) failures.push({ file, check: "syntaxe script inline", detail: JSON.stringify(inlineSyntax) });
      if (errors.length) failures.push({ file, check: "erreur JavaScript", detail: errors.join(" | ") });
      console.log("OK " + file);
    } catch (error) {
      failures.push({ file, check: "chargement/navigation", detail: error.message });
      console.error("FAIL " + file + " — " + error.message);
    } finally {
      page.off("pageerror", onError);
    }
  }
  await browser.close();
  console.log("Pages testées :", files.length);
  console.log("Anomalies :", failures.length);
  if (failures.length) {
    for (const item of failures) console.error(JSON.stringify(item));
    process.exit(1);
  }
  console.log("Contrôle navigateur de toutes les pages : SUCCÈS");
})().catch(error => { console.error(error); process.exit(1); });
