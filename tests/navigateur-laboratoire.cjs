"use strict";
const fs = require("node:fs/promises");
const { chromium } = require("playwright");
const { execFileSync } = require("node:child_process");
const assert = require("node:assert/strict");

async function verifyDownload(download, kind) {
  const filePath = await download.path();
  assert.ok(filePath, "Le fichier téléchargé doit être disponible.");
  const data = await fs.readFile(filePath);
  assert.ok(data.length > 32, "Le fichier exporté ne doit pas être vide ou tronqué.");
  if (kind === "xlsx" || kind === "docx") {
    assert.equal(data[0], 0x50, "Signature ZIP (P) absente.");
    assert.equal(data[1], 0x4b, "Signature ZIP (K) absente.");
    const listing = execFileSync("unzip", ["-Z1", filePath], { encoding: "utf8" });
    assert.match(listing, /\[Content_Types\]\.xml/, "Conteneur Office incomplet.");
    if (kind === "xlsx") {
      assert.match(listing, /xl\/workbook\.xml/, "Classeur XLSX sans workbook.xml.");
      assert.match(listing, /xl\/worksheets\/sheet1\.xml/, "Classeur XLSX sans première feuille.");
      const workbook = execFileSync("unzip", ["-p", filePath, "xl/workbook.xml"], { encoding: "utf8" });
      assert.match(workbook, /<workbook[\s>]/, "XML workbook invalide ou absent.");
      assert.match(workbook, /name="Base de travail"/, "La feuille source doit être présente.");
      assert.match(workbook, /name="Rapport descriptif"/, "La feuille descriptive doit être présente.");
      assert.match(workbook, /name="Lisez-moi"/, "La feuille de documentation doit être présente.");
      const sheet = execFileSync("unzip", ["-p", filePath, "xl/worksheets/sheet1.xml"], { encoding: "utf8" });
      assert.match(sheet, /<sheetData[\s>]/, "Feuille Excel sans données structurées.");
      assert.match(sheet, /<dimension ref="A1:AA61"/, "La feuille source doit contenir 27 variables et 60 observations, plus l'en-tête.");
      const rowCount = (sheet.match(/<row[\s>]/g) || []).length;
      assert.equal(rowCount, 61, "Le nombre de lignes de la feuille source doit correspondre à 60 observations et un en-tête.");
      const firstRow = sheet.match(/<row[^>]*r="1"[^>]*>([\s\S]*?)<\/row>/);
      assert.ok(firstRow && (firstRow[1].match(/<c[\s>]/g) || []).length === 27, "La ligne d'en-tête doit contenir 27 variables.");
    } else {
      assert.match(listing, /word\/document\.xml/, "Document DOCX sans document.xml.");
      const document = execFileSync("unzip", ["-p", filePath, "word/document.xml"], { encoding: "utf8" });
      assert.match(document, /<w:document[\s>]/, "XML principal Word invalide ou absent.");
      assert.match(document, /<w:body[\s>]/, "Corps du document Word absent.");
    }
    execFileSync("unzip", ["-t", filePath], { stdio: "pipe" });
  } else if (kind === "png") {
    assert.deepEqual([...data.subarray(0, 8)], [137,80,78,71,13,10,26,10], "Signature PNG invalide.");
    assert.equal(data.toString("ascii", 12, 16), "IHDR", "En-tête IHDR PNG absent.");
  } else if (kind === "csv") {
    const text = data.toString("utf8").replace(/^\uFEFF/, "");
    assert.match(text, /[,;\t]/, "Le CSV doit contenir un séparateur.");
    assert.match(text, /\r?\n/, "Le CSV doit contenir au moins deux lignes.");
  }
  return data;
}

(async () => {
  const browser = await chromium.launch({ headless: true, args: ["--no-sandbox"] });
  const page = await browser.newPage({ acceptDownloads: true });
  const pageErrors = [];
  page.on("pageerror", error => pageErrors.push(error.message));
  page.on("response", response => { if (response.status() >= 400) pageErrors.push("HTTP " + response.status() + ": " + response.url()); });
  page.on("console", message => { if (message.type() === "error") pageErrors.push("console: " + message.text()); });

  try {
    const response = await page.goto("http://127.0.0.1:4173/laboratoire-donnees.html", { waitUntil: "domcontentloaded", timeout: 60000 });
    assert.ok(response && response.ok(), "La page du laboratoire doit répondre en HTTP 200.");
    assert.match(await page.title(), /Laboratoire des données/i);
    await page.locator("#sampleBtn").click();
    await page.locator("#analysisArea").waitFor({ state: "visible" });
    await page.waitForFunction(() => document.querySelector("#rowCount")?.textContent === "60", { timeout: 60000 });
    assert.equal(await page.locator("#columnCount").innerText(), "27");
    assert.equal(await page.locator("#missingCount").innerText(), "1");
    assert.match(await page.locator("#status").innerText(), /60 observations fictives/);
    assert.ok(await page.locator("#numericTable table").count(), "Le tableau descriptif doit être généré.");

    // Parcours d'interface des modules avancés sur la base pédagogique.
    await page.locator("#aqContent").waitFor({ state: "visible" });
    assert.ok(await page.locator("#aqTable table").count(), "Le rapport qualité doit afficher un tableau descriptif.");
    assert.match(await page.locator("#aqCards").innerText(), /Observations|Variables|Valeurs manquantes/i);
    await page.locator("#aqRefresh").click();
    assert.ok(await page.locator("#aqTable table").count(), "L’actualisation du rapport qualité doit conserver le tableau.");
    
    await page.locator("#acpWork").waitFor({ state: "visible" });
    assert.ok(await page.locator("#acpRow option").count() > 1, "Le module croisé doit proposer les variables en lignes.");
    assert.ok(await page.locator("#acpCol option").count() > 1, "Le module croisé doit proposer les variables en colonnes.");
    await page.locator("#acpRow").selectOption({ index: 1 });
    await page.locator("#acpCol").selectOption({ index: 2 });
    await page.locator("#acpRun").click();
    await page.waitForFunction(() => /Cramér|Chi|effectif/i.test(document.querySelector("#acpResults")?.innerText || ""));
    assert.ok(await page.locator("#acpResults table").count(), "Le tableau croisé avancé doit être rendu.");
    const [crossDownload] = await Promise.all([page.waitForEvent("download"),page.locator("#acpExport").click()]);
    assert.match(crossDownload.suggestedFilename(), /tableau_croise_.*_arsnh\.csv/);
    await verifyDownload(crossDownload, "csv");

    await page.locator("#avWork").waitFor({ state: "visible" });
    assert.ok(await page.locator("#avNum option").count() > 1, "Le module graphique doit proposer une variable quantitative.");
    await page.locator("#avNum").selectOption({ index: 1 });
    await page.locator("#avGroup").selectOption({ index: 1 });
    await page.locator("#avDraw").click();
    await page.waitForFunction(() => document.querySelectorAll("#avHist svg, #avBox svg, #avQQ svg").length >= 3);
    assert.ok(await page.locator("#avHist svg").count(), "Histogramme absent.");
    assert.ok(await page.locator("#avBox svg").count(), "Diagramme en boîte absent.");
    assert.ok(await page.locator("#avQQ svg").count(), "Graphique Q-Q absent.");

    const [xlsxDownload] = await Promise.all([page.waitForEvent("download"),page.locator("#exportXlsxBtn").click()]);
    assert.match(xlsxDownload.suggestedFilename(), /resultats_arsnh_.*\.xlsx/i);
    await verifyDownload(xlsxDownload, "xlsx");
    const [wordDownload] = await Promise.all([page.waitForEvent("download",{timeout:90000}),page.locator("#exportDocxBtn").click()]);
    assert.match(wordDownload.suggestedFilename(), /rapport_analyse_arsnh_.*\.docx/i);
    await verifyDownload(wordDownload, "docx");
    await page.locator("#exportChartSelect").selectOption({ index: 1 });
    const [pngDownload] = await Promise.all([page.waitForEvent("download"),page.locator("#exportPngBtn").click()]);
    assert.match(pngDownload.suggestedFilename(), /graphique_arsnh_.*\.png/i);
    await verifyDownload(pngDownload, "png");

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
    // Sécurité XSS : les en-têtes et cellules importés doivent rester du texte.
    await page.evaluate(() => { window.__arsnhXss = 0; });
    const hostileCsv = '<img src=x onerror=window.__arsnhXss=1>;valeur\n<script>window.__arsnhXss=2</script>;test';
    await page.locator("#fileInput").setInputFiles({
      name:"xss_probe_arsnh.csv",mimeType:"text/csv",buffer:Buffer.from(hostileCsv,"utf8")
    });
    await page.waitForFunction(() => /Fichier importé/.test(document.querySelector("#status")?.textContent || ""));
    await page.waitForTimeout(100);
    assert.equal(await page.evaluate(() => window.__arsnhXss),0,"Une donnée importée ne doit pas exécuter de JavaScript.");
    assert.equal(await page.locator("#preview img, #preview script").count(),0,"Le contenu importé doit être échappé dans l’aperçu.");


    await page.locator("#sampleBtn").click();
    await page.waitForFunction(() => document.querySelector("#rowCount")?.textContent === "60");
    const [download] = await Promise.all([
      page.waitForEvent("download"),
      page.locator("#exportDataBtn").click()
    ]);
    assert.match(download.suggestedFilename(), /base_arsnh_nettoyee_.*\.csv/);
    const csvBytes = await verifyDownload(download, "csv");
    const csvText = csvBytes.toString("utf8").replace(/^\uFEFF/, "");
    const csvLines = csvText.split(/\r?\n/).filter(Boolean);
    assert.equal(csvLines.length, 61, "L'export CSV doit contenir l'en-tête et les 60 observations.");
    assert.equal(csvLines[0].split(";").length, 27, "L'export CSV doit conserver les 27 variables.");

    // Parcours des analyses avancées sur un jeu synthétique contrôlé.
    const rows = ["x;z;y;outcome;group"];
    for (let i = 1; i <= 120; i++) {
      const z = (i * 13) % 17;
      const noise = (i % 5) - 2;
      const y = 8 + 1.75 * i - 0.8 * z + noise;
      const outcome = ((i * 7) % 13) < 6 ? "Oui" : "Non";
      const group = ["A", "B", "C"][i % 3];
      rows.push([i, z, y.toFixed(3), outcome, group].join(";"));
    }
    await page.locator("#fileInput").setInputFiles({
      name: "regression_reference_arsnh.csv",
      mimeType: "text/csv",
      buffer: Buffer.from(rows.join("\n"), "utf8")
    });
    await page.waitForFunction(() => document.querySelector("#rowCount")?.textContent === "120");
    await page.locator("#corrX").selectOption("0");
    await page.locator("#corrY").selectOption("2");
    await page.locator("#runCorr").click();
    await page.locator("#corrResult").waitFor({ state: "visible" });
    assert.match(await page.locator("#corrResult").innerText(), /Pearson/);
    assert.match(await page.locator("#corrResult").innerText(), /Spearman/);

    await page.locator("#lmY").selectOption("2");
    await page.locator('#lmPredictors input[value="0"]').check();
    await page.locator('#lmPredictors input[value="1"]').check();
    await page.locator("#runLM").click();
    await page.locator("#lmResult").waitFor({ state: "visible" });
    assert.match(await page.locator("#lmResult").innerText(), /R² ajusté/);
    assert.match(await page.locator("#lmResult").innerText(), /Coefficient B/);

    await page.locator("#logitY").selectOption("3");
    await page.locator('#logitPredictors input[value="0"]').check();
    await page.locator("#runLogit").click();
    await page.locator("#logitResult").waitFor({ state: "visible" });
    assert.match(await page.locator("#logitResult").innerText(), /OR ajusté/);

    await page.locator("#aVariable").selectOption("2");
    await page.locator("#aGroup").selectOption("4");
    await page.locator("#runA").click();
    await page.locator("#aResult .result-box").waitFor({ state: "visible" });
    assert.match(await page.locator("#aResult").innerText(), /ANOVA de Welch/);
    assert.match(await page.locator("#aResult").innerText(), /Holm/);

    await page.locator("#npVariable").selectOption("2");
    await page.locator("#npGroup").selectOption("4");
    await page.locator("#runNP").click();
    await page.waitForFunction(() => (document.querySelector("#npResult")?.innerText || "").length > 0, null, { timeout: 30000 }).catch(async error => { throw new Error("Le test non paramétrique ne produit aucun résultat. Sélections : Y=" + await page.locator("#npVariable").inputValue() + ", groupe=" + await page.locator("#npGroup").inputValue() + ". Erreurs navigateur : " + pageErrors.join(" | ") + ". " + error.message); });
    const npText = await page.locator("#npResult").innerText();
    assert.match(npText, /Kruskal–Wallis|Mann–Whitney/, "Résultat non paramétrique attendu. Contenu : " + npText);

    // Test d'intégration du module de concordance mère-enfant.
    const dyadHeaders = ["id", ...Array.from({length:10}, (_,i) => "m"+(i+1)), ...Array.from({length:8}, (_,i) => "c"+(i+1)), "age_mere", "age_enfant_mois", "grossesse"];
    const dyadRows = [dyadHeaders.join(";")];
    const makeDyad = i => [String(i),
      ...Array.from({length:10}, (_,j) => ((i*3+j*5+Math.floor(i/4))%11)<6 ? 1 : 0),
      ...Array.from({length:8}, (_,j) => ((i*5+j*3+Math.floor(i/3))%9)<5 ? 1 : 0),
      30, 12, 0
    ].join(";");
    for (let i=1;i<=40;i++) dyadRows.push(makeDyad(i));
    dyadRows.push(makeDyad(1)); // identifiant dupliqué : les deux lignes doivent être exclues.
    const missingDyad = makeDyad(41).split(";");
    missingDyad[5] = "";
    dyadRows.push(missingDyad.join(";"));
    const addIneligible = (id, motherAge, childAge, pregnant) =>
      [id, ...Array(10).fill(1), ...Array(8).fill(1), motherAge, childAge, pregnant].join(";");
    dyadRows.push(
      addIneligible("AGE14",14,12,0),
      addIneligible("AGE50",50,12,0),
      addIneligible("CHILD5",30,5,0),
      addIneligible("CHILD24",30,24,0),
      addIneligible("PREG",30,12,1)
    );
    await page.locator("#fileInput").setInputFiles({
      name:"concordance_mere_enfant_reference.csv",
      mimeType:"text/csv",
      buffer:Buffer.from(dyadRows.join("\n"),"utf8")
    });
    await page.waitForFunction(() => document.querySelector("#rowCount")?.textContent === "47");
    await page.locator("#dyadIdCol").waitFor({state:"visible"});
    assert.equal(await page.locator("#dyadIdCol").inputValue(),"0");
    assert.equal(await page.locator("#dyad_m1").inputValue(),"1");
    assert.equal(await page.locator("#dyad_m10").inputValue(),"10");
    for (let i=1;i<=10;i++) assert.equal(await page.locator("#dyad_m"+i).inputValue(),String(i),"Correspondance maternelle m"+i+" incorrecte.");
    assert.equal(await page.locator("#dyad_c1").inputValue(),"11");
    assert.equal(await page.locator("#dyad_c8").inputValue(),"18");
    await page.locator("#runDyadAnalysis").click();
    await page.waitForFunction(() => /Analyse terminée/.test(document.querySelector("#dyadStatus")?.textContent || ""));
    const dyadText = await page.locator("#dyadResults").innerText();
    assert.match(await page.locator("#dyadStatus").innerText(), /39 couples éligibles et complets sur 47 lignes/);
    assert.match(dyadText, /Kappa de Cohen/);
    assert.match(dyadText, /Spearman/);
    assert.match(dyadText, /2 ligne\(s\).*identifiants dupliqués/);
    assert.match(dyadText, /1 ligne\(s\).*identifiant manquant/);
    assert.match(dyadText, /5 ligne.*critères d’éligibilité/);
    const [dyadDownload] = await Promise.all([
      page.waitForEvent("download"),
      page.locator("#exportDyadResults").click()
    ]);
    assert.equal(dyadDownload.suggestedFilename(), "analyse_concordance_mere_enfant_arsnh.csv");
    await verifyDownload(dyadDownload, "csv");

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
    console.log("BROWSER VALIDATION OK: page, descriptifs, regression, ANOVA, nonparametric, dyad eligibility, CSV import/export, WebR calculation and plot.");
  } finally {
    await browser.close();
  }
})().catch(error => { console.error(error); process.exit(1); });
