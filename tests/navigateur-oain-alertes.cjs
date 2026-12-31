"use strict";
const fs = require("node:fs/promises");
const { chromium } = require("playwright");
const assert = require("node:assert/strict");

const BASE = process.env.ARSNH_TEST_BASE || "http://127.0.0.1:4173";

(async () => {
  const browser = await chromium.launch({ headless: true, args: ["--no-sandbox"] });
  const page = await browser.newPage({ acceptDownloads: true });
  const errors = [];
  page.on("pageerror", e => errors.push(e.message));
  page.on("console", m => { if (m.type() === "error") errors.push(m.text()); });

  try {
    const response = await page.goto(BASE + "/oain-data.html#moteur-alertes", { waitUntil: "domcontentloaded", timeout: 60000 });
    assert.ok(response && response.ok(), "OAIN DATA doit répondre en HTTP 200.");
    await page.locator("#oainAlertFile").waitFor({ state: "visible" });
    assert.match(await page.locator("#moteur-alertes").innerText(), /fichiers OAIN\/JME précontrôlés sont compatibles/i);

    // Fixture synthétique au schéma JME : champ source_reference multiligne,
    // valeur manquante, série annuelle et observations dupliquées.
    const header = "country_iso3,indicator_code,reference_year,geographic_level,geographic_name,estimate_type,value,unit,numerator,denominator,ci_lower,ci_upper,is_weighted,methodology_version,value_status,source_reference";
    const lines = [
      'NER,WASTING_U5,2020,national,,prevalence,5.0,Pourcentage,,,,,,WHO-CGS-2006,available,"Rapport national 2020',
      'Référence bibliographique complémentaire"',
      'NER,WASTING_U5,2020,national,,prevalence,5.2,Pourcentage,,,,,,WHO-CGS-2006,available,"Autre enquête 2020"',
      'NER,WASTING_U5,2021,national,,prevalence,7.0,Pourcentage,,,,,,WHO-CGS-2006,available,"Source JME 2021"',
      'NER,UNDERWEIGHT_U5,2020,national,,prevalence,10.0,Pourcentage,,,,,,WHO-CGS-2006,available,"Source A"',
      'NER,UNDERWEIGHT_U5,2021,national,,prevalence,15.0,Pourcentage,,,,,,WHO-CGS-2006,available,"Source B"',
      'NER,UNDERWEIGHT_U5,2022,national,,prevalence,,Pourcentage,,,,,,WHO-CGS-2006,missing,"Valeur absente"'
    ];
    const csv = [header, ...lines].join("\n");
    await page.locator("#oainAlertFile").setInputFiles({
      name: "jme-schema-multiline-smoke.csv",
      mimeType: "text/csv",
      buffer: Buffer.from(csv, "utf8")
    });
    await page.locator("#oainAlertThreshold").fill("20");
    await page.locator("#oainAlertRun").click();
    await page.locator("#oainAlertResult").waitFor({ state: "visible" });
    const reportText = await page.locator("#oainAlertResult").innerText();
    assert.match(reportText, /5 observations analysées/i, "Les cinq valeurs disponibles doivent être lues.");
    assert.match(reportText, /2 séries/i, "Les séries doivent être séparées par indicateur.");
    assert.match(reportText, /1 valeurs? manquantes? laissées de côté/i, "La valeur manquante doit être exclue.");
    assert.match(reportText, /Observations multiples pour une même année/i, "Le doublon annuel doit être signalé.");
    assert.match(reportText, /Variation annuelle importante/i, "La variation de la deuxième série doit être détectée.");
    assert.equal(await page.locator("#oainAlertExport").isEnabled(), true);

    const [download] = await Promise.all([
      page.waitForEvent("download"),
      page.locator("#oainAlertExport").click()
    ]);
    assert.match(download.suggestedFilename(), /ARSNH-OAIN-journal-alertes-nutritionnelles\.json/);
    const file = await download.path();
    const data = JSON.parse(await fs.readFile(file, "utf8"));
    assert.equal(data.version, "1.2.0");
    assert.equal(data.records_received, 6);
    assert.equal(data.observations_analyzed, 5);
    assert.equal(data.missing_values_excluded, 1);
    assert.equal(data.series_count, 2);
    assert.equal(data.alerts.length, 2);
    const duplicateAlert = data.alerts.find(a => /Observations multiples/.test(a.signal));
    assert.ok(duplicateAlert, "Le doublon doit être conservé dans le journal.");
    assert.match(duplicateAlert.source, /Référence bibliographique complémentaire/, "Le retour à la ligne dans source_reference doit être préservé.");
    assert.equal(data.parsing_issues.length, 0);
    assert.match(data.methodology, /revue humaine obligatoire/i);

    // Le contenu importé ne doit jamais être injecté comme HTML exécutable.
    assert.equal(await page.locator("#oainAlertResult script, #oainAlertResult img").count(), 0);
    assert.equal(errors.length, 0, "Erreurs navigateur : " + errors.join(" | "));

    // Rejet explicite d'un champ entre guillemets non terminé.
    await page.locator("#oainAlertReset").click();
    await page.locator("#oainAlertFile").setInputFiles({
      name: "csv-malforme.csv",
      mimeType: "text/csv",
      buffer: Buffer.from(header + '\\nNER,WASTING_U5,2020,national,,prevalence,5,Pourcentage,,,,,,WHO-CGS-2006,available,"citation sans fermeture', "utf8")
    });
    await page.locator("#oainAlertRun").click();
    await page.waitForFunction(() => /Champ CSV entre guillemets non terminé/.test(document.querySelector("#oainAlertResult")?.innerText || ""));
    assert.equal(errors.length, 0, "Erreurs navigateur : " + errors.join(" | "));
    console.log("OAIN ALERT ENGINE BROWSER TEST OK: JME aliases, multiline quoted fields, malformed quote rejection, missing values, duplicate-year quarantine, annual variation, JSON export.");
  } finally {
    await browser.close();
  }
})().catch(error => { console.error(error); process.exit(1); });
