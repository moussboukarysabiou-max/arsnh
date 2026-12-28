"use strict";
const assert = require("node:assert/strict");
const { chromium } = require("playwright");
const BASE = process.env.ARSNH_TEST_BASE || "http://127.0.0.1:4173";
(async () => {
  const browser = await chromium.launch({ headless: true });
  const page = await browser.newPage();
  const errors = [];
  page.on("pageerror", e => errors.push(e.message));
  try {
    const response = await page.goto(BASE + "/nutri-equity-africa.html", { waitUntil: "domcontentloaded" });
    assert(response && response.ok(), "La page NUTRI-EQUITY doit répondre en HTTP 200");
    const csv = [
      "country,iso3,indicator_id,year,subgroup,subgroup_value,value,unit,population,definition,source",
      "Niger,NER,MDD,2024,residence,Rural,40,%,Enfants 6-23 mois,Définition identique,Source test",
      "Niger,NER,MDD,2024,residence,Urban,30,%,Enfants 6-23 mois,Définition identique,Source test"
    ].join("\n");
    await page.locator("#file").setInputFiles({ name: "test-nutri-equity.csv", mimeType: "text/csv", buffer: Buffer.from(csv) });
    await page.locator("#load").click();
    await page.locator("#analysis").waitFor({ state: "visible" });
    assert.match(await page.locator("#importStatus").innerText(), /2 observation\(s\) valides sur 2/);
    await page.locator("#groupA").selectOption("Rural");
    await page.locator("#groupB").selectOption("Urban");
    await page.locator("#direction").selectOption("higher");
    await page.locator("#compare").click();
    const result = await page.locator("#result").innerText();
    assert.match(result, /plus élevée/);
    const metrics = await page.locator("#metrics").innerText();
    assert.match(metrics, /10\.0000 %/);
    assert.match(metrics, /1\.3333/);
    assert.deepEqual(errors, [], "Aucune erreur JavaScript ne doit survenir");
    console.log("NUTRI-EQUITY : import CSV, validation, comparaison et calculs — SUCCÈS");
  } finally {
    await browser.close();
  }
})().catch(error => { console.error(error); process.exit(1); });
