"use strict";
const { chromium } = require("playwright");
const assert = require("node:assert/strict");

(async () => {
  const browser = await chromium.launch({ headless: true, args: ["--no-sandbox"] });
  const page = await browser.newPage({ acceptDownloads: true });
  const pageErrors = [];
  page.on("pageerror", error => pageErrors.push(error.message));
  page.on("console", message => { if (message.type() === "error") pageErrors.push("console: " + message.text()); });

  try {
    const response = await page.goto("http://127.0.0.1:4173/laboratoire-donnees.html", { waitUntil: "domcontentloaded", timeout: 60000 });
    assert.ok(response && response.ok(), "La page du laboratoire doit répondre en HTTP 200.");
    assert.match(await page.title(), /Laboratoire des données/i);
    await page.locator("#sampleBtn").click();
    await page.locator("#analysisArea").waitFor({ state: "visible" });
    await page.waitForFunction(() => document.querySelector("#rowCount")?.textContent === "60");
    assert.equal(await page.locator("#columnCount").innerText(), "27");
    assert.equal(await page.locator("#missingCount").innerText(), "1");
    assert.match(await page.locator("#status").innerText(), /60 observations fictives/);
    assert.ok(await page.locator("#numericTable table").count(), "Le tableau descriptif doit être généré.");

    const row = page.locator("#chiRow");
    const col = page.locator("#chiCol");
    await row.selectOption({ index: 0 });
    await col.selectOption({ index: 1 });
    await page.locator("#runChi").click();
    await page.locator("#chiResult .result-box").waitFor({ state: "visible" });
    assert.match(await page.locator("#chiResult").innerText(), /V de Cramér/);
    assert.match(await page.locator("#chiResult").innerText(), /N analysé/);

    const csv = "groupe;poids\nA;50\nB;60\nA;55\n";
    await page.locator("#fileInput").setInputFiles({ name: "test_arsnh.csv", mimeType: "text/csv", buffer: Buffer.from(csv, "utf8") });
    await page.waitForFunction(() => document.querySelector("#rowCount")?.textContent === "3");
    assert.equal(await page.locator("#columnCount").innerText(), "2");
    assert.match(await page.locator("#status").innerText(), /Fichier importé/);

    await page.locator("#sampleBtn").click();
    await page.waitForFunction(() => document.querySelector("#rowCount")?.textContent === "60");
    const [download] = await Promise.all([
      page.waitForEvent("download"),
      page.locator("#exportDataBtn").click()
    ]);
    assert.match(download.suggestedFilename(), /base_arsnh_nettoyee_.*\.csv/);

    // Test réel du moteur WebR : initialisation WASM, synchronisation et calcul R.
    await page.locator("#arsnhRInit").click();
    await page.waitForFunction(() => /Moteur R prêt/i.test(document.querySelector("#arsnhRStatus")?.textContent || "") ||
      /Échec du démarrage/i.test(document.querySelector("#arsnhRStatus")?.textContent || ""), { timeout: 210000 });
    const rStatus = await page.locator("#arsnhRStatus").innerText();
    assert.match(rStatus, /Moteur R prêt/i, "WebR doit s'initialiser réellement. Statut : " + rStatus);
    await page.locator("#arsnhRSync").click();
    await page.waitForFunction(() => /Base disponible dans la session R/i.test(document.querySelector("#arsnhRStatus")?.textContent || ""), { timeout: 60000 });
    await page.locator("#arsnhRCode").fill('cat("ARSNH_WEBR_OK\\n"); print(mean(c(1, 2, 3))); plot(1:5)');
    await page.locator("#arsnhRRun").click();
    await page.waitForFunction(() => /Exécution terminée|Erreur pendant l’exécution/i.test(document.querySelector("#arsnhRStatus")?.textContent || ""), { timeout: 120000 });
    const output = await page.locator("#arsnhROutput").innerText();
    assert.match(output, /ARSNH_WEBR_OK/, "Le code R doit être exécuté dans WebR.");
    assert.match(output, /2/, "WebR doit retourner la moyenne attendue.");
    await page.waitForFunction(() => document.querySelectorAll("#arsnhRPlots canvas").length > 0, { timeout: 30000 });
    assert.ok(pageErrors.length === 0, "Erreurs navigateur : " + pageErrors.join(" | "));
    console.log("BROWSER VALIDATION OK: page, exemple, descriptifs, tableau croisé, import CSV, export CSV, WebR init, synchronisation, calcul R et graphique.");
  } finally {
    await browser.close();
  }
})().catch(error => { console.error(error); process.exit(1); });
