"use strict";

const { chromium } = require("playwright");
const assert = require("node:assert/strict");

const BASE = process.env.ARSNH_TEST_BASE || "http://127.0.0.1:4173";

async function main() {
  const browser = await chromium.launch({ headless: true });
  const page = await browser.newPage({ acceptDownloads: true });
  const failures = [];

  async function test(name, fn) {
    try {
      await fn();
      console.log("OK  " + name);
    } catch (error) {
      failures.push({ name, error: error.message });
      console.error("FAIL " + name + " — " + error.message);
    }
  }

  page.on("pageerror", error => failures.push({ name: "Erreur JavaScript navigateur", error: error.message }));

  await test("Import CSV et analyse de concordance", async () => {
    await page.goto(BASE + "/analyse-concordance.html");
    const csv = "ID;DAM_M;DAM_E\n001;6;5\n002;4;3\n003;7;6\n004;5;4\n005;8;6\n006;6;5\n007;4;4\n008;7;6";
    await page.locator("#fileInput").setInputFiles({
      name: "concordance-test.csv",
      mimeType: "text/csv",
      buffer: Buffer.from(csv, "utf8")
    });
    await page.waitForFunction(() => document.querySelector("#status").textContent.includes("lignes importées"));
    await page.locator("#analyseBtn").click();
    await page.waitForFunction(() => !document.querySelector("#results").hidden);
    assert.match(await page.locator("#nPairs").textContent(), /8/);
    assert.match(await page.locator("#status").textContent(), /terminée/i);
  });

  await test("Bouton exemple et analyse de concordance", async () => {
    await page.goto(BASE + "/analyse-concordance.html");
    await page.locator("#sampleBtn").click();
    await page.locator("#analyseBtn").click();
    await page.waitForFunction(() => !document.querySelector("#results").hidden);
    assert.match(await page.locator("#nPairs").textContent(), /12/);
  });

  await test("Import CSV et statistiques descriptives", async () => {
    await page.goto(BASE + "/analyse-descriptive.html");
    const csv = "ID;age;sexe;diversite;securite\n1;25;F;1;0\n2;30;M;0;1\n3;28;F;1;0\n4;35;M;0;1\n5;22;F;1;0\n6;40;M;0;1\n7;32;F;1;0\n8;27;M;0;1";
    await page.locator("#file").setInputFiles({
      name: "descriptif-test.csv",
      mimeType: "text/csv",
      buffer: Buffer.from(csv, "utf8")
    });
    await page.waitForFunction(() => document.querySelector("#status").textContent.includes("lignes"));
    await page.locator("#variable").selectOption("1");
    await page.locator("#describe").click();
    await page.waitForFunction(() => !document.querySelector("#descriptive").hidden);
    assert.match(await page.locator("#descriptive").innerText(), /Moyenne/);
  });

  await test("Tableau croisé et comparaison des moyennes", async () => {
    await page.goto(BASE + "/analyse-descriptive.html");
    await page.locator("#sample").click();
    await page.locator("#rowvar").selectOption("2");
    await page.locator("#colvar").selectOption("3");
    await page.locator("#cross").click();
    await page.waitForFunction(() => !document.querySelector("#crossresults").hidden);
    assert.match(await page.locator("#crossresults").innerText(), /Chi-deux|Fisher/i);

    await page.locator("#quantvar").selectOption("1");
    await page.locator("#groupvar").selectOption("2");
    await page.locator("#compare").click();
    await page.waitForFunction(() => !document.querySelector("#comparison").hidden);
    assert.match(await page.locator("#comparison").innerText(), /Welch/);
  });

  await test("Précontrôle OAIN : import, contrôle et rapport", async () => {
    await page.goto(BASE + "/oain-precontrole-import.html");
    const csv = [
      "country_iso3,indicator_code,reference_year,geographic_level,geographic_name,estimate_type,value,unit,numerator,denominator,ci_lower,ci_upper,is_weighted,methodology_version,value_status,source_reference",
      "NER,WASTING_U5,2024,national,,prevalence,12.5,Pourcentage,,,,,,WHO-CGS-2006,available,TEST AUTOMATISE FICTIF — NE PAS UTILISER COMME DONNEE SCIENTIFIQUE"
    ].join("\n");
    await page.locator("#file").setInputFiles({
      name: "oain-test.csv",
      mimeType: "text/csv",
      buffer: Buffer.from(csv, "utf8")
    });
    await page.waitForFunction(() => !document.querySelector("#check").disabled);
    await page.locator("#check").click();
    await page.waitForFunction(() => !document.querySelector("#results").classList.contains("hidden"));
    assert.equal(await page.locator("#total").textContent(), "1");
    assert.equal(await page.locator("#valid").textContent(), "1");
    assert.equal(await page.locator("#export").isEnabled(), true);
  });

  await test("Assistant IA : import local et état du bouton d'analyse", async () => {
    await page.goto(BASE + "/assistant-analyse-donnees.html");
    const csv = "ID;age;diversite\n1;25;6\n2;30;4\n3;28;7\n4;35;5\n5;22;8";
    await page.locator("#file").setInputFiles({
      name: "assistant-test.csv",
      mimeType: "text/csv",
      buffer: Buffer.from(csv, "utf8")
    });
    await page.waitForFunction(() => document.querySelector("#preview").textContent.includes("Observations : 5"));
    assert.equal(await page.locator("#go").isEnabled(), true);
    await page.locator("#question").fill("Décrire la distribution des scores de diversité alimentaire.");
    await page.locator("#go").click();
    await page.waitForFunction(() => document.querySelector("#status").classList.contains("show"));
    assert.match(await page.locator("#status").innerText(), /Connexion requise|rapport produit|Service indisponible/i);
  });

  await browser.close();
  if (failures.length) {
    console.error(JSON.stringify(failures, null, 2));
    process.exit(1);
  }
  console.log("Tous les tests Parcourir/Analyser ciblés sont réussis.");
}

main().catch(error => {
  console.error(error);
  process.exit(1);
});
