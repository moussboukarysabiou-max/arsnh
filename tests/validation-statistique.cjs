#!/usr/bin/env node
"use strict";
const fs = require("node:fs");
const vm = require("node:vm");
const { spawnSync } = require("node:child_process");
const os = require("node:os");
const path = require("node:path");
const assert = require("node:assert/strict");

const html = fs.readFileSync("laboratoire-donnees.html", "utf8");
const start = html.indexOf("function gammaln(");
const end = html.indexOf("function optionsFor(", start);
const extraStart = html.indexOf("function brownForsythe(");
const extraEnd = html.indexOf("function runA(", extraStart);
assert(extraStart >= 0 && extraEnd > extraStart, "Bloc ANOVA introuvable dans laboratoire-donnees.html");
assert(start >= 0 && end > start, "Bloc de fonctions statistiques introuvable dans laboratoire-donnees.html");
const source = html.slice(start, end);
const quantileStart = html.indexOf("function quantileSorted(");
const quantileEnd = html.indexOf(String.fromCharCode(10)+"function ", quantileStart);
assert(quantileStart>=0 && quantileEnd>quantileStart, "Fonction quantileSorted introuvable");
const missingStart = html.indexOf("function missing(");
const escStart = html.indexOf("function esc(", missingStart);
const numberStart = html.indexOf("function number(", escStart);
const csvStart = html.indexOf("function parseCSV(", numberStart);
const normalizeStart = html.indexOf("function normalizeImportRows(", csvStart);
const limitsStart=html.indexOf("const ARSNH_IMPORT_LIMITS=");
const limitsEnd=html.indexOf("function normalizeImportRows(",limitsStart);
assert(limitsStart>=0&&limitsEnd>limitsStart,"Limites d’importation introuvables");
const limitsSource=html.slice(limitsStart,limitsEnd);
const importStart = html.indexOf("function importRows(", normalizeStart);
assert(normalizeStart>csvStart && importStart>normalizeStart, "Normalisation des lignes introuvable");
const csvSafeStart = html.indexOf("function csvSafeValue(");
const csvCellStart = html.indexOf("function csvCell(", csvSafeStart);
const csvSafeEnd = html.indexOf("function parseCSV(", csvCellStart);
assert(csvSafeStart>=0 && csvCellStart>csvSafeStart && csvSafeEnd>csvCellStart, "Fonctions de sécurité CSV introuvables");
const csvSafeSource=html.slice(csvSafeStart,csvSafeEnd);
const detectStart = html.indexOf("function detectDelimiter(", csvStart);
assert(csvStart>numberStart && detectStart>csvStart, "Fonction parseCSV introuvable");
assert(missingStart>=0 && escStart>missingStart && numberStart>escStart && csvStart>numberStart,
  "Fonctions de lecture des données introuvables");
const mannStart=html.indexOf("function mannWhitneyZ(");
const mannEnd=html.indexOf(String.fromCharCode(10)+"function advCorr(",mannStart);
assert(mannStart>=0&&mannEnd>mannStart,"Fonction Mann–Whitney introuvable");
const rankStart = html.indexOf("function advRank(");
const corrStart = html.indexOf("function advCorr(", rankStart);
const scatterStart = html.indexOf("function advScatter(", corrStart);
assert(rankStart>=0 && corrStart>rankStart && scatterStart>corrStart,"Fonctions de corrélation avancée introuvables");
const corrSource=html.slice(rankStart,scatterStart);
const rankTestsStart=html.indexOf("function advRankAll(");
const rankTestsEnd=html.indexOf("function runNP(",rankTestsStart);
assert(rankTestsStart>=0&&rankTestsEnd>rankTestsStart,"Fonctions de tests par rang introuvables");
const rankTestsSource=html.slice(rankTestsStart,rankTestsEnd);
const mannSource=html.slice(mannStart,mannEnd);
const matrixStart=html.indexOf("function advInverse(");
const matrixEnd=html.indexOf("function runLM(",matrixStart);
assert(matrixStart>=0 && matrixEnd>matrixStart,"Fonctions matricielles introuvables");
const matrixSource=html.slice(matrixStart,matrixEnd);
const logitStart=html.indexOf("function fitLogisticModel(");
const logitEnd=html.indexOf("function runLogit(",logitStart);
assert(logitStart>=0&&logitEnd>logitStart,"Fonction de régression logistique introuvable");
const logitSource=html.slice(logitStart,logitEnd);
const dyadStart=html.indexOf("function dyadRank(");
const dyadEnd=html.indexOf("function dyadEscapeSvg(",dyadStart);
assert(dyadStart>=0&&dyadEnd>dyadStart,"Fonctions du module de concordance introuvables");
const dyadSource=html.slice(dyadStart,dyadEnd);
const context = {
  ARSNH_IMPORT_LIMITS: {maxFileBytes:20*1024*1024,maxRows:100000,maxColumns:500,maxCells:2000000,maxCellChars:1000000},
  mean: a => a.reduce((s, v) => s + v, 0) / a.length,
  sd: (a, m) => a.length < 2 ? null : Math.sqrt(a.reduce((s, v) => s + (v-m)**2, 0)/(a.length-1)),
  median: a => { const b=[...a].sort((x,y)=>x-y),m=Math.floor(b.length/2); return b.length%2?b[m]:(b[m-1]+b[m])/2; },
};
vm.createContext(context);
vm.runInContext(source + "\n" + html.slice(quantileStart,quantileEnd) + "\n" + html.slice(extraStart,extraEnd) + "\n" + mannSource + "\n" + corrSource + "\n" + rankTestsSource + "\n" + matrixSource + "\n" + logitSource + "\n" + dyadSource + "\n" + html.slice(missingStart,escStart) + "\n" + html.slice(numberStart,csvStart) + "\n" + html.slice(csvStart,detectStart) + "\n" + html.slice(normalizeStart,importStart) + "\n" + csvSafeSource + ";globalThis.__api={pChi,fisherExact2x2,pT,pF,tCritical95,confidenceInterval,jarqueBera,advRank,advRankAll,rankTestStats,mannWhitneyZ,advCorr,advInverse,advMatVec,fitLinearModel,linearModelDiagnostics,fitLogisticModel,logisticModelDiagnostics,logisticKFoldCV,dyadPreparePairs,dyadAgreementStats,dyadSpearman,dyadBinary,welchAnova,brownForsythe,welchPair,holmAdjust,contingencyStats,number,mean,sd,median,quantileSorted,parseCSV,normalizeImportRows,ARSNH_IMPORT_LIMITS,csvSafeValue,csvCell};", context);
const {pChi,fisherExact2x2,pT,pF,tCritical95,confidenceInterval} = context.__api;
const {fitLinearModel}=context.__api;

const {fitLogisticModel}=context.__api;
let passed = 0;
const cvX=Array.from({length:100},(_,i)=>[1,((i*7)%23)/23]);
const cvY=Array.from({length:100},(_,i)=>((i*13)%17)<7?1:0);
const cv=context.__api.logisticKFoldCV(cvX,cvY,5);
assert.equal(cv.error,undefined,"Validation croisée logistique calculée");
assert.equal(cv.predictions.length,100,"Une prédiction hors pli par observation");
assert.ok(cv.predictions.every(v=>Number.isFinite(v)&&v>=0&&v<=1),"Probabilités CV bornées");
assert.equal(cv.foldResults.length,5,"Cinq plis exécutés");
assert.equal(cv.foldResults.reduce((s,v)=>s+v.nTest,0),100,"Toutes les observations testées une fois");
assert.ok(Number.isFinite(cv.diagnostics.auc),"AUC hors pli calculée");
assert.ok(Number.isFinite(cv.diagnostics.brier),"Brier hors pli calculé");
assert.equal(context.__api.logisticKFoldCV(cvX.slice(0,20),Array.from({length:20},(_,i)=>i<9?1:0),5).error,"effectif","Refus des effectifs trop faibles par classe");
assert.equal(context.__api.logisticKFoldCV(cvX,cvY,1).error,"donnees","Refus d'un nombre de plis invalide");
passed+=10;
const logDiag=context.__api.logisticModelDiagnostics({prob:[0.1,0.4,0.35,0.8],beta:[0,1]},[0,0,1,1],0.5);
close("Logistique — AUC",logDiag.auc,0.75,1e-12);
close("Logistique — Brier",logDiag.brier,0.158125,1e-12);
close("Logistique — sensibilité",logDiag.sensitivity,0.5,1e-12);
close("Logistique — spécificité",logDiag.specificity,1,1e-12);
close("Logistique — exactitude",logDiag.accuracy,0.75,1e-12);
assert.deepEqual(JSON.parse(JSON.stringify(logDiag.confusion)),{tp:1,fp:0,tn:2,fn:1});
assert.equal(logDiag.calibration.length,4,"Calibration en groupes ordonnés");
assert.equal(context.__api.logisticModelDiagnostics({prob:[0.2,0.3]},[0,0]).error,"classe","Refus d'une seule classe");
assert.equal(context.__api.logisticModelDiagnostics({prob:[0.2,1.2]},[0,1]).error,"donnees","Refus d'une probabilité hors bornes");
passed+=9;
const {dyadPreparePairs,dyadAgreementStats,dyadSpearman}=context.__api;
const dyadRows=[];
for(let i=0;i<12;i++){
 const m=Array.from({length:10},(_,j)=>((i+j*3)%7<3?1:0));
 const ch=Array.from({length:8},(_,j)=>((i+j*2)%6<3?1:0));
 dyadRows.push([String(i+1),...m,...ch,30,12,0]);
}
dyadRows.push(["",...Array(18).fill(0),30,12,0]);
dyadRows.push(["DUP",...Array(18).fill(1),30,12,0],["DUP",...Array(18).fill(0),30,12,0]);
dyadRows.push(["MISS",...Array(18).fill(""),30,12,0]);
dyadRows.push(["AGE14",...Array(18).fill(1),14,12,0]);
dyadRows.push(["AGE50",...Array(18).fill(1),50,12,0]);
dyadRows.push(["CHILD5",...Array(18).fill(1),30,5,0]);
dyadRows.push(["CHILD24",...Array(18).fill(1),30,24,0]);
dyadRows.push(["PREG",...Array(18).fill(1),30,12,1]);
dyadRows.push(["BOUND15",...Array(18).fill(1),15,6,0]);
dyadRows.push(["BOUND49",...Array(18).fill(1),49,23,0]);
const preparedDyad=dyadPreparePairs(dyadRows,0,Array.from({length:10},(_,i)=>i+1),Array.from({length:8},(_,i)=>i+11),{motherAgeCol:19,childAgeCol:20,pregnancyCol:21,childAgeUnit:"months"});
assert.equal(preparedDyad.error,undefined);
assert.equal(preparedDyad.pairs.length,14);
assert.equal(preparedDyad.excluded,2);
assert.equal(preparedDyad.notEligible,5);
assert.equal(preparedDyad.missingEligibility,0);
assert.equal(preparedDyad.pairs.find(p=>p.id==="BOUND15").m,10);
assert.equal(preparedDyad.pairs.find(p=>p.id==="BOUND49").c,8);
assert.match(dyadPreparePairs(dyadRows,0,Array.from({length:10},(_,i)=>i+1),Array.from({length:8},(_,i)=>i+11),{motherAgeCol:19,childAgeCol:20,pregnancyCol:21,childAgeUnit:"days"}).error,/unité de l’âge/);


assert.equal(preparedDyad.dups,2);
assert.equal(Array.from(preparedDyad.duplicateIds).join(","),"DUP");
const ag=dyadAgreementStats([{m:5,c:5},{m:6,c:4},{m:3,c:5},{m:2,c:1}]);
assert.equal(ag.n,4);assert.equal(ag.a,1);assert.equal(ag.b,1);assert.equal(ag.c,1);assert.equal(ag.d,1);
close("Accord dyade observé",ag.observedAgreement,0.5,1e-12);
close("Kappa dyade",ag.kappa,0,1e-12);
const sp=dyadSpearman([1,2,3,4,5],[5,4,3,2,1]);
close("Spearman dyade inverse",sp.rho,-1,1e-12);
assert.equal(dyadSpearman([1,1,1],[2,3,4]).rho,null);
passed+=22;


assert.equal(context.__api.ARSNH_IMPORT_LIMITS.maxFileBytes,20*1024*1024);
assert.equal(context.__api.ARSNH_IMPORT_LIMITS.maxRows,100000);
assert.equal(context.__api.ARSNH_IMPORT_LIMITS.maxColumns,500);
assert.throws(()=>context.__api.normalizeImportRows([["a"],...Array.from({length:100001},()=>["1"])]),/100 000 observations/);
assert.throws(()=>context.__api.normalizeImportRows([Array(501).fill("x"),["1"]]),/500 variables/);
assert.throws(()=>context.__api.normalizeImportRows([["a","b"],["1".repeat(1000001),"2"]]),/1 000 000 caractères/);
passed+=6;
const lmX=[[1,1],[1,2],[1,3],[1,4],[1,5],[1,6]],lmY=[2,4,5,4,5,7];
const lm=fitLinearModel(lmX,lmY);
const lmd=context.__api.linearModelDiagnostics(lmX,lmY,lm);
close("Diagnostic OLS — Durbin-Watson",lmd.durbinWatson,2.0291005291005284,1e-10);
close("Diagnostic OLS — levier première observation",lmd.leverage[0],0.5238095238095238,1e-10);
close("Diagnostic OLS — distance de Cook première observation",lmd.cooks[0],0.4888888888888889,1e-10);
close("Diagnostic OLS — résidu studentisé première observation",lmd.studentized[0],-0.9428090415820634,1e-10);
close("Diagnostic OLS — VIF prédicteur simple",lmd.vif[0].value,1,1e-10);
assert.ok(lmd.breuschPagan,"Breusch-Pagan calculé lorsque les résidus² varient");
close("Diagnostic OLS — Breusch-Pagan LM",lmd.breuschPagan.lm,0,1e-10);
close("Diagnostic OLS — Breusch-Pagan p",lmd.breuschPagan.p,0.999999979406944,1e-10);
assert.equal(lmd.influential.length,0,"Aucune observation ne dépasse Cook 4/n");
assert.equal(context.__api.linearModelDiagnostics(lmX.slice(0,2),lmY.slice(0,2),lm).error,"effectif","Diagnostic refuse un effectif insuffisant");
passed+=9;
assert.equal(lm.error,undefined);
close("Régression linéaire — intercept",lm.beta[0],1.8,1e-10);
close("Régression linéaire — pente",lm.beta[1],0.7714285714285714,1e-10);
close("Régression linéaire — R²",lm.r2,0.7714285714285716,1e-10);
close("Régression linéaire — F global",lm.F,13.5,1e-9);
close("Régression linéaire — p globale",lm.p,0.021311641128756696,1e-10);
close("Régression linéaire — ET pente",lm.coefficients[1].se,0.20995626,1e-7);
close("Régression linéaire — p pente",lm.coefficients[1].p,0.021311641128756696,1e-10);
close("Régression linéaire — ET intercept",lm.coefficients[0].se,0.81766217,1e-7);
close("Régression linéaire — borne basse IC pente",lm.coefficients[1].ci.low,0.18849653,1e-7);
close("Régression linéaire — borne haute IC pente",lm.coefficients[1].ci.high,1.35436061,1e-7);
assert.equal(fitLinearModel([[1,1],[1,2],[1,3]],[1,2,3]).error,"effectif");
assert.equal(fitLinearModel([[1,1],[1,1],[1,1],[1,1]],[1,2,3,4]).error,"singuliere");
const lx=[],ly=[];
const eventCounts=[1,2,4,6,7];
for(let gi=0;gi<5;gi++){const xv=gi-2;for(let z=0;z<8;z++){lx.push([1,xv]);ly.push(z<eventCounts[gi]?1:0);}}
const logit=fitLogisticModel(lx,ly);
assert.equal(logit.error,undefined);
close("Logistique — pente",logit.beta[1],1.012001065497741,1e-7);
close("Logistique — OR",logit.coefficients[1].or,2.751100643201572,1e-7);
close("Logistique — ET pente",logit.coefficients[1].se,0.320654825805628,1e-7);
close("Logistique — IC bas OR",logit.coefficients[1].ciLow,1.467454336116204,1e-7);
close("Logistique — IC haut OR",logit.coefficients[1].ciHigh,5.157608358059847,1e-7);
close("Logistique — rapport vraisemblance",logit.lr,14.276756653590176,1e-7);
close("Logistique — p globale",logit.p,0.00015780147072235294,1e-8);
assert.equal(fitLogisticModel([[1,0],[1,1],[1,2],[1,3],[1,4],[1,5],[1,6],[1,7],[1,8],[1,9]], [1,1,1,1,0,0,0,0,0,0]).error,"evenements");
assert.equal(fitLogisticModel(Array.from({length:20},(_,i)=>[1,i]),Array.from({length:20},(_,i)=>i<10?1:0)).error,"convergence");

passed+=9;

const {rankTestStats,advRankAll}=context.__api;
const mw=rankTestStats([[1,2,2,3],[2,3,4,4]]);
assert.equal(mw.method,"mann-whitney");
assert.equal(mw.U,2.5);
close("Mann–Whitney p — référence indépendante",mw.p,0.13416918012812584,1e-10);
const kw=rankTestStats([[1,2,2,3],[2,3,4,4],[5,6,6,7]]);
assert.equal(kw.method,"kruskal-wallis");
close("Kruskal–Wallis H corrigé — référence indépendante",kw.H,8.762544802867387,1e-10);
close("Kruskal–Wallis p — référence indépendante",kw.p,0.012509431471820022,1e-10);
assert.equal(rankTestStats([[1,1],[1,1]]),null,"Valeurs toutes ex æquo : résultat non calculable");
assert.equal(rankTestStats([[1],[2,3]]),null,"Groupe de taille 1 : refus du test");
assert.equal(rankTestStats([[1,2],[3,4,5]]).n,5);
passed+=6;

// Références indépendantes également recalculées par R dans le workflow CI.
close("Fisher exact bilatéral — référence R",fisherExact2x2([[1,9],[11,3]]),0.0027594561852200836,1e-10);
close("Loi t — queue bilatérale, df=10",pT(2.228138851986274,10),0.05,1e-10);
close("Loi F — queue supérieure, F=4.5, df=(2,10)",pF(4.5,2,10),Math.pow(10/19,5),1e-10);
close("Loi Chi-deux — queue supérieure, df=1",pChi(6.666666666666667,1),0.009823274507519235,1e-10);
passed+=4;


const inlineScripts=[...html.matchAll(/<script\b([^>]*)>([\s\S]*?)<\/script\s*>/gi)]
 .filter(m=>!/\bsrc\s*=/.test(m[1]))
 .map((m,i)=>({attributes:m[1],code:m[2],index:i+1}));
assert.ok(inlineScripts.length>0,"Aucun script JavaScript intégré détecté");
const runtimeIds=[...html.matchAll(/<script\b[^>]*\bid=["']arsnh-webr-runtime["'][^>]*>/gi)];
const pdfIds=[...html.matchAll(/<script\b[^>]*\bid=["']arsnh-module-pdf["'][^>]*>/gi)];
assert.equal(runtimeIds.length,1,"Un seul moteur WebR doit être déclaré dans la page");
assert.equal(pdfIds.length,1,"Un seul générateur de fiches PDF doit être déclaré dans la page");
passed+=2;
for(const script of inlineScripts){
 try{
  if(/\btype\s*=\s*["']module["']/i.test(script.attributes)){
   const file=path.join(os.tmpdir(),"arsnh-inline-"+script.index+".mjs");
   fs.writeFileSync(file,script.code,"utf8");
   const checked=spawnSync(process.execPath,["--check",file],{encoding:"utf8"});
   fs.unlinkSync(file);
   if(checked.status!==0)throw new Error(checked.stderr||checked.stdout||"Échec node --check");
  }else new vm.Script(script.code,{filename:"laboratoire-donnees-inline-"+script.index+".js"});
 }catch(error){throw new Error("Erreur de syntaxe JavaScript dans le script intégré "+script.index+" : "+error.message);}
}

function closeRelative(name, actual, expected, tol=1e-8) {
  assert.ok(Number.isFinite(actual), name + ": résultat non fini (" + actual + ")");
  assert.ok(expected === 0 ? actual === 0 : Math.abs(actual-expected) <= tol*Math.abs(expected),
    name + ": obtenu " + actual + ", attendu " + expected);
  passed++;
}
function close(name, actual, expected, tol=1e-8) {
  assert.ok(Number.isFinite(actual), name + ": résultat non fini (" + actual + ")");
  assert.ok(Math.abs(actual-expected) <= tol * Math.max(1,Math.abs(expected)),
    name + ": obtenu " + actual + ", attendu " + expected);
  passed++;
}

assert.equal(context.__api.csvSafeValue("=1+1"),"'=1+1","Neutralisation formule CSV ="); passed++;
assert.equal(context.__api.csvSafeValue("+cmd"),"'+cmd","Neutralisation formule CSV +"); passed++;
assert.equal(context.__api.csvSafeValue("@SUM(A1:A2)"),"'@SUM(A1:A2)","Neutralisation formule CSV @"); passed++;
assert.equal(context.__api.csvSafeValue("-12.5"),"-12.5","Conservation nombre négatif CSV"); passed++;
assert.equal(context.__api.csvCell('a"b'),'"a""b"',"Échappement guillemets CSV"); passed++;


close("Moyenne arithmétique",context.__api.mean([1,2,3,4]),2.5,1e-12);
close("Médiane paire",context.__api.median([1,2,3,4]),2.5,1e-12);
close("Médiane impaire",context.__api.median([1,2,3,4,5]),3,1e-12);
close("Écart-type échantillonnal",context.__api.sd([1,2,3,4],2.5),Math.sqrt(5/3),1e-12);
close("Quantile Q1 méthode type 7",context.__api.quantileSorted([1,2,3,4],.25),1.75,1e-12);
close("Quantile Q3 méthode type 7",context.__api.quantileSorted([1,2,3,4],.75),3.25,1e-12);
close("Nombre décimal français",context.__api.number("12,75"),12.75,1e-12);
close("Nombre décimal international",context.__api.number("12.75"),12.75,1e-12);
close("Milliers français",context.__api.number("1 234,56"),1234.56,1e-12);
close("Milliers insécables français",context.__api.number("1\u202f234,56"),1234.56,1e-12);
close("Milliers anglo-saxons",context.__api.number("1,234.56"),1234.56,1e-12);
close("Milliers français avec point",context.__api.number("1.234.567"),1234567,1e-12);
close("Nombre négatif",context.__api.number("-0,75"),-.75,1e-12);
assert.equal(context.__api.number("12,3,4"),null,"Format numérique mal formé refusé"); passed++;
assert.equal(context.__api.number("1.234,5"),1234.5,"Séparateurs français mixtes"); passed++;
close("Chi-deux, ddl=1", pChi(6.666666666666667,1), 0.009823274507519235, 1e-9);
close("Chi-deux, ddl=2", pChi(10,2), 0.006737946999085467, 1e-9);
close("Chi-deux faible statistique",pChi(.1,1),.7518296340458492,1e-10);
close("Chi-deux seuil 5 %",pChi(3.841458820694124,1),.05,1e-9);
close("Chi-deux ddl=5",pChi(20,5),.0012497305630313773,1e-9);
close("Chi-deux ddl=10",pChi(25,10),.005345505487134069,1e-9);
closeRelative("Chi-deux queue extrême",pChi(100,20),1.2596084591660847e-12,1e-7);
close("Student ddl=1",pT(.5,1),.7048327646991335,1e-9);
close("Student ddl=2",pT(2,2),.18350341907227397,1e-9);
close("Student ddl=10",pT(3.5,10),.00572650542988521,1e-9);
closeRelative("Student queue extrême",pT(10,30),4.575251408229618e-11,1e-7);
close("Student grand ddl",pT(1.2,1000),.23042355232446712,1e-9);
close("F ddl=1,1",pF(.5,1,1),.6081734479693928,1e-9);
close("F ddl=3,12",pF(2.5,3,12),.10915471239500621,1e-9);
close("F ddl=5,20",pF(10,5,20),6.552183141595506e-5,1e-9);
closeRelative("F queue extrême",pF(100,2,100),1.3929555690985346e-24,1e-7);

close("Fisher bilatéral [10,20;20,10]", fisherExact2x2([[10,20],[20,10]]), 0.01938318826178997, 1e-9);
close("Fisher bilatéral [1,9;11,3]", fisherExact2x2([[1,9],[11,3]]), 0.0027594561852200836, 1e-9);
close("Fisher invariance transpose", fisherExact2x2([[1,11],[9,3]]), 0.0027594561852200836, 1e-9);
close("Student bilatéral Welch", pT(1.7320508075688774,4.411764705882353), 0.15158050484530375, 1e-9);
close("Loi F", pF(4.5,2,10), 0.040386107340619266, 1e-9);
close("Quantile t 97,5 %, ddl=10", tCritical95(10), 2.228138851986274, 1e-8);
const ci=confidenceInterval(2,Math.sqrt(2),10);
close("IC t borne basse",ci.low,2-2.228138851986274*Math.sqrt(2),1e-8);
close("IC t borne haute",ci.high,2+2.228138851986274*Math.sqrt(2),1e-8);

const jbRef=context.__api.jarqueBera([1,2,2,3,4,5,7,8,9,12]);
close("Jarque–Bera — asymétrie",jbRef.skew,0.5314556375133483,1e-10);
close("Jarque–Bera — excès de kurtosis",jbRef.kurt,-0.8678743042062544,1e-10);
close("Jarque–Bera — statistique",jbRef.jb,0.7845775777001535,1e-10);
close("Jarque–Bera — valeur p",jbRef.p,0.6755090063203748,1e-10);
assert.equal(context.__api.jarqueBera([1,2,3,4,5,6,7]),null,"Jarque–Bera refuse n inférieur à 8");
assert.equal(context.__api.jarqueBera(Array(10).fill(3)),null,"Jarque–Bera refuse une variance nulle");
passed+=6;

const inv2=context.__api.advInverse([[4,7],[2,6]]);
close("Inverse matrice 2x2 — a11",inv2[0][0],.6,1e-12);
close("Inverse matrice 2x2 — a12",inv2[0][1],-.7,1e-12);
close("Inverse matrice 2x2 — a21",inv2[1][0],-.2,1e-12);
close("Inverse matrice 2x2 — a22",inv2[1][1],.4,1e-12);
assert.equal(context.__api.advInverse([[1,2],[2,4]]),null,"Matrice singulière détectée"); passed++;
const tinyInv=context.__api.advInverse([[1e-12,0],[0,2e-12]]);
closeRelative("Inverse matrice à petite échelle — a11",tinyInv[0][0],1e12,1e-12);
closeRelative("Inverse matrice à petite échelle — a22",tinyInv[1][1],5e11,1e-12);
const scaledInv=context.__api.advInverse([[4e-12,7e-12],[2e-12,6e-12]]);
closeRelative("Inverse matrice mise à l'échelle — a11",scaledInv[0][0],.6e12,1e-12);
closeRelative("Inverse matrice mise à l'échelle — a12",scaledInv[0][1],-.7e12,1e-12);
closeRelative("Inverse matrice mise à l'échelle — a21",scaledInv[1][0],-.2e12,1e-12);
closeRelative("Inverse matrice mise à l'échelle — a22",scaledInv[1][1],.4e12,1e-12);
assert.equal(context.__api.advInverse([[0,0],[0,0]]),null,"Matrice nulle refusée");
passed++;
close("Mann–Whitney — correction continuité, groupes identiques",context.__api.mannWhitneyZ(8,4,4,12),0,1e-12);
close("Mann–Whitney — correction continuité, écart nul",context.__api.mannWhitneyZ(12,4,4,12),3.5/Math.sqrt(12),1e-12);
assert.equal(context.__api.mannWhitneyZ(4,4,4,0),null,"Mann–Whitney refuse variance nulle"); passed++;
const mv=context.__api.advMatVec([[1,2],[3,4]],[5,6]);
close("Produit matrice-vecteur — première composante",mv[0],17,1e-12);
close("Produit matrice-vecteur — deuxième composante",mv[1],39,1e-12);
close("Pearson corrélation parfaite",context.__api.advCorr([1,2,3,4],[2,4,6,8]).r,1,1e-12);
close("Spearman avec ex-aequo",context.__api.advCorr(context.__api.advRank([1,2,2,4]),context.__api.advRank([4,2,2,1])).r,-1,1e-12);
assert.equal(context.__api.advCorr([2,2,2,2],[1,2,3,4]),null,"Corrélation nulle dispersion retourne null"); passed++;
const groupsRef = [[2,4,5,7,8],[1,2,2,3],[6,8,9,12,13,14]];
const wa = context.__api.welchAnova(groupsRef);
close("ANOVA de Welch — statistique F",wa.f,19.616246584953252,1e-9);
close("ANOVA de Welch — ddl numérateur",wa.df1,2,1e-10);
close("ANOVA de Welch — ddl dénominateur",wa.df2,7.077375566098302,1e-9);
close("ANOVA de Welch — valeur p",wa.p,0.0012975792120901329,1e-9);
const bf = context.__api.brownForsythe(groupsRef);
close("Brown-Forsythe — statistique F",bf.f,4.619589977220956,1e-9);
close("Brown-Forsythe — valeur p",bf.p,0.03252827318239261,1e-9);
const pair = context.__api.welchPair([2,4,5,7,8],[1,2,2,3]);
close("Welch pair — statistique t",pair.t,2.7994168488950604,1e-9);
close("Welch pair — ddl",pair.df,5.109473194196602,1e-9);
close("Welch pair — valeur p",pair.p,0.0371221720144714,1e-9);
const holm = context.__api.holmAdjust([{p:.01},{p:.04},{p:.03},{p:.002}]);
[.03,.06,.06,.008].forEach((v,i)=>close("Holm — p ajustée "+(i+1),holm[i].pHolm,v,1e-10));


const ct = context.__api.contingencyStats([[10,20],[20,10]]);
close("Tableau croisé — N",ct.n,60,1e-12);
close("Tableau croisé — Chi-deux",ct.chi,6.666666666666667,1e-10);
close("Tableau croisé — ddl",ct.df,1,1e-12);
close("Tableau croisé — valeur p",ct.p,0.009823274507519235,1e-9);
close("Tableau croisé — V de Cramér",ct.cramersV,Math.sqrt(6.666666666666667/60),1e-9);
close("Tableau croisé — effectif théorique",ct.expected[0][0],15,1e-12);
close("Tableau croisé — résidu ajusté",ct.adjustedResiduals[0][0],-5/Math.sqrt(3.75),1e-9);
assert.equal(context.__api.contingencyStats([[2,0],[0,0]]),null,"Tableau avec ligne vide doit être refusé");
passed++;
assert.equal(context.__api.contingencyStats([[1.5,2],[3,4]]),null,"Effectifs non entiers doivent être refusés");
passed++;




const safeValue=context.__api.csvSafeValue, cell=context.__api.csvCell;
assert.equal(safeValue("=1+1"),"'=1+1","Formule Excel préfixée");
passed++;
assert.equal(safeValue("  =HYPERLINK(\"https://example.com\")"),"'  =HYPERLINK(\"https://example.com\")","Formule après espaces préfixée");
passed++;
assert.equal(safeValue("+SUM(A1:A2)"),"'+SUM(A1:A2)","Formule positive neutralisée");
passed++;
assert.equal(safeValue("@SUM(A1:A2)"),"'@SUM(A1:A2)","Formule avec arobase neutralisée");
passed++;
assert.equal(safeValue("-2.75"),"-2.75","Nombre négatif conservé");
passed++;
assert.equal(safeValue("-cmd|' /C calc'!A0"),"'-cmd|' /C calc'!A0","Expression commençant par tiret neutralisée");
passed++;
assert.equal(cell('Awa; "bonjour"'),'"Awa; ""bonjour"""',"Champ CSV correctement encadré et échappé");
passed++;
assert.equal(cell("=2+2"),'"\'=2+2"',"Cellule de formule neutralisée dans le CSV");
passed++;

const normalize = context.__api.normalizeImportRows;
let normalized=normalize([["ID","Age","Age",""],["001","24","25","X"],["002","30","31",""]]);
assert.deepEqual(JSON.parse(JSON.stringify(normalized.headers)),["ID","Age","Age_2","Variable_4"],"En-têtes vides et doublons normalisés sans collision");
passed++;
assert.deepEqual(JSON.parse(JSON.stringify(normalized.records)),[["001","24","25","X"],["002","30","31",""]],"Lignes normalisées et cellules manquantes conservées");
passed++;
normalized=normalize([["A","B"],["1"],["2","3",""]]);
assert.deepEqual(JSON.parse(JSON.stringify(normalized.records)),[["1",""],["2","3"]],"Cellules manquantes complétées et colonnes finales vides tolérées");
passed++;
assert.throws(()=>normalize([["A","B"],["1","2","EXTRA"]]),/colonnes détectées/,"Colonne supplémentaire non vide refusée");
passed++;
assert.throws(()=>normalize([["A","B"]]),/au moins une observation/,"Fichier avec en-tête seul refusé");
passed++;
assert.throws(()=>normalize([["A","B"],["",""]]),/Aucune observation exploitable/,"Fichier sans observation utile refusé");
passed++;
assert.deepEqual(JSON.parse(JSON.stringify(normalize([["A","A_2","A"],["x","y","z"]]).headers)),["A","A_2","A_3"],"Collision de noms générés évitée");
passed++;

const csv = context.__api.parseCSV;
const bom = String.fromCharCode(0xFEFF);
assert.deepEqual(JSON.parse(JSON.stringify(csv(bom+"Nom;Age\nAwa;24",";"))),[["Nom","Age"],["Awa","24"]],"BOM UTF-8 en début de CSV");
passed++;
assert.deepEqual(JSON.parse(JSON.stringify(csv('Nom,Note\n"Awa, Mariam",12.5',","))),[["Nom","Note"],["Awa, Mariam","12.5"]],"Champ contenant le séparateur");
passed++;
assert.deepEqual(JSON.parse(JSON.stringify(csv('Nom;Commentaire\nAwa;"Il a dit ""bonjour"""',";"))),[["Nom","Commentaire"],["Awa",'Il a dit "bonjour"']],"Guillemets échappés");
passed++;
assert.deepEqual(JSON.parse(JSON.stringify(csv('Nom;Commentaire\nAwa;"ligne 1\nligne 2"',';'))),[["Nom","Commentaire"],["Awa","ligne 1\nligne 2"]],"Champ multiligne");
passed++;
assert.deepEqual(JSON.parse(JSON.stringify(csv("A;B\r\n1;2\r\n",";"))),[["A","B"],["1","2"]],"Retours CRLF et ligne finale");
passed++;
assert.throws(()=>csv('A;B\n"texte;2',';'),/guillemet non fermé/,"CSV avec guillemet non fermé refusé");
passed++;
assert.throws(()=>csv('A;B\nabc"x;2',';'),/guillemet au milieu/,"Guillemet mal placé refusé");
passed++;
assert.throws(()=>csv('A;B\n"abc"x;2',';'),/après un guillemet/,"Caractère après guillemet fermant refusé");
passed++;


assert.equal(context.__api.welchAnova([[1,1,1],[2,2,2]]),null,"ANOVA de Welch refuse les variances nulles");
passed++;
assert.equal(context.__api.welchAnova([[1],[2,3]]),null,"ANOVA de Welch refuse les groupes trop petits");
passed++;
assert.equal(context.__api.welchPair([1,1],[2,2]),null,"Test de Welch refuse une erreur-type nulle");
passed++;
assert.equal(context.__api.brownForsythe([[1,1],[2,2]]),null,"Brown-Forsythe refuse une variance résiduelle nulle");
passed++;
assert.ok(Number.isNaN(pChi(-1,2)),"Khi-deux refuse une statistique négative"); passed++;
assert.ok(Number.isNaN(pChi(1,0)),"Khi-deux refuse des degrés de liberté nuls"); passed++;
assert.equal(context.__api.number("12,3,4"),null,"Nombre à séparateurs incohérents refusé"); passed++;
assert.equal(context.__api.number("Infinity"),null,"Valeur infinie refusée comme donnée numérique"); passed++;
const orderedHolm=context.__api.holmAdjust([{p:.04},{p:.01},{p:.03}]);
[.06,.03,.06].forEach((v,i)=>close("Holm monotone — cas complémentaire "+(i+1),orderedHolm[i].pHolm,v,1e-12));

assert.equal(context.__api.confidenceInterval(1,1,0),null,"IC refusé avec degrés de liberté invalides"); passed++;

// Comparaison réellement croisée : références recalculées par R puis relues ici.
const rReferencePath = path.join("tests","references-statistiques.json");
assert.ok(fs.existsSync(rReferencePath),"Le fichier de références R doit être produit avant les tests JavaScript.");
const rReference = JSON.parse(fs.readFileSync(rReferencePath,"utf8"));
close("R → JavaScript : Fisher exact",fisherExact2x2([[1,9],[11,3]]),rReference.fisher_p,1e-10);
const rWelch = context.__api.welchPair([2,4,5,7,8],[1,2,2,3]);
close("R → JavaScript : Welch t",rWelch.t,rReference.welch_t,1e-9);
close("R → JavaScript : Welch ddl",rWelch.df,rReference.welch_df,1e-9);
close("R → JavaScript : Welch p",rWelch.p,rReference.welch_p,1e-9);
const rAnova = context.__api.welchAnova([[2,4,5,7,8],[1,2,2,3],[6,8,9,12,13,14]]);
close("R → JavaScript : ANOVA Welch F",rAnova.f,rReference.welch_anova_f,1e-9);
close("R → JavaScript : ANOVA Welch ddl",rAnova.df2,rReference.welch_anova_df2,1e-9);
close("R → JavaScript : ANOVA Welch p",rAnova.p,rReference.welch_anova_p,1e-9);
const rKruskal = context.__api.rankTestStats([[2,4,5,7,8],[1,2,2,3],[6,8,9,12,13,14]]);
close("R → JavaScript : Kruskal H",rKruskal.H,rReference.kruskal_h,1e-8);
close("R → JavaScript : Kruskal p",rKruskal.p,rReference.kruskal_p,1e-8);
close("R → JavaScript : Pearson r",context.__api.advCorr([1,2,3,4],[2,4,6,8]).r,rReference.pearson_r,1e-10);
close("R → JavaScript : Spearman rho",context.__api.dyadSpearman([1,2,3,4,5],[5,4,3,2,1]).rho,rReference.spearman_rho,1e-10);
const rOls = context.__api.fitLinearModel([[1,1],[1,2],[1,3],[1,4],[1,5],[1,6]],[2,4,5,4,5,7]);
close("R → JavaScript : OLS intercept",rOls.beta[0],rReference.ols_intercept,1e-9);
close("R → JavaScript : OLS slope",rOls.beta[1],rReference.ols_slope,1e-9);

close("R → JavaScript : OLS R²",rOls.r2,rReference.ols_r2,1e-9);
const logisticXValues = Array.from({length:5},(_,i)=>i-2).flatMap(v=>Array(8).fill(v));
const logisticEvents = [1,2,4,6,7];
const logisticY = logisticEvents.flatMap(e=>[...Array(e).fill(1),...Array(8-e).fill(0)]);
const logisticX = logisticXValues.map(v=>[1,v]);
const rLogit = context.__api.fitLogisticModel(logisticX,logisticY);
assert.equal(rLogit.error,undefined,"Régression logistique convergente sur le jeu R de référence");
close("R → JavaScript : logistique intercept",rLogit.beta[0],rReference.logit_intercept,1e-6);
close("R → JavaScript : logistique pente",rLogit.beta[1],rReference.logit_slope,1e-6);
close("R → JavaScript : logistique OR",rLogit.coefficients[1].or,rReference.logit_or,1e-6);
close("R → JavaScript : logistique rapport de vraisemblance",rLogit.lr,rReference.logit_lr,1e-6);



close("R → JavaScript : logistique p globale",rLogit.p,rReference.logit_p,1e-6);
const logisticDiagEvents=[1,2,3,6,7];
const logisticDiagY=logisticDiagEvents.flatMap(e=>[...Array(e).fill(1),...Array(8-e).fill(0)]);
const logisticDiagX=logisticXValues.map(v=>[1,v]);
const logisticDiagModel=context.__api.fitLogisticModel(logisticDiagX,logisticDiagY);
assert.equal(logisticDiagModel.error,undefined,"Modèle de diagnostic logistique convergent");
const rLogitDiag=context.__api.logisticModelDiagnostics(logisticDiagModel,logisticDiagY,0.5);
assert.equal(rLogitDiag.error,undefined,"Diagnostics logistiques calculés");
close("R → JavaScript : AUC apparente",rLogitDiag.auc,rReference.logit_auc,1e-3);
close("R → JavaScript : Brier apparent",rLogitDiag.brier,rReference.logit_brier,1e-8);
close("R → JavaScript : sensibilité apparente",rLogitDiag.sensitivity,rReference.logit_sens,1e-12);
close("R → JavaScript : spécificité apparente",rLogitDiag.specificity,rReference.logit_spec,1e-12);
close("R → JavaScript : exactitude apparente",rLogitDiag.accuracy,rReference.logit_acc,1e-12);
close("R → JavaScript : calibration groupe 1 prédite",rLogitDiag.calibration[0].meanPredicted,rReference.logit_cal1_pred,1e-8);
close("R → JavaScript : calibration groupe 1 observée",rLogitDiag.calibration[0].observed,rReference.logit_cal1_obs,1e-12);
const rLogitCV=context.__api.logisticKFoldCV(logisticDiagX,logisticDiagY,5);
assert.equal(rLogitCV.error,undefined,"Validation croisée logistique calculée");
const cvFoldReferencePath=path.join("tests","logit-cv-fold-reference.tsv");
assert.ok(fs.existsSync(cvFoldReferencePath),"Les coefficients R par pli doivent être exportés avant comparaison.");
const cvFoldLines=fs.readFileSync(cvFoldReferencePath,"utf8").trim().split(/\r?\n/);
assert.equal(cvFoldLines.length,6,"Cinq lignes de coefficients R, plus l'en-tête.");
for(let f=0;f<5;f++){
 const fields=cvFoldLines[f+1].split("\t");
 assert.equal(fields.length,3,"Deux coefficients R attendus par pli "+(f+1));
 close("R → JavaScript : CV pli "+(f+1)+" intercept",rLogitCV.foldResults[f].beta[0],Number(fields[1]),1e-6);
 close("R → JavaScript : CV pli "+(f+1)+" pente",rLogitCV.foldResults[f].beta[1],Number(fields[2]),1e-6);
}
const cvPredictionPath=path.join("tests","logit-cv-predictions-reference.tsv");
assert.ok(fs.existsSync(cvPredictionPath),"Les prédictions hors pli R doivent être exportées avant comparaison.");
const cvPredictionLines=fs.readFileSync(cvPredictionPath,"utf8").trim().split(/\r?\n/);
assert.equal(cvPredictionLines.length,logisticDiagY.length+1,"Une ligne R par observation, plus l'en-tête.");
for(let i=0;i<logisticDiagY.length;i++){
 const fields=cvPredictionLines[i+1].split("\t");
 assert.equal(fields.length,4,"Quatre champs de référence attendus pour l'observation "+(i+1));
 assert.equal(Number(fields[0]),i+1,"Ordre des observations R conservé");
 assert.equal(Number(fields[1]),logisticDiagY[i],"Cible identique entre R et JavaScript");
 close("R → JavaScript : affectation CV observation "+(i+1),rLogitCV.foldResults.find(x=>x.fold===Number(fields[2]))?.fold,Number(fields[2]),0);
 close("R → JavaScript : prédiction hors pli observation "+(i+1),rLogitCV.predictions[i],Number(fields[3]),1e-6);
}
close("R → JavaScript : AUC hors pli",rLogitCV.diagnostics.auc,rReference.logit_cv_auc,1e-6);
close("R → JavaScript : Brier hors pli",rLogitCV.diagnostics.brier,rReference.logit_cv_brier,1e-8);
close("R → JavaScript : sensibilité hors pli",rLogitCV.diagnostics.sensitivity,rReference.logit_cv_sens,1e-12);
close("R → JavaScript : spécificité hors pli",rLogitCV.diagnostics.specificity,rReference.logit_cv_spec,1e-12);


// Diagnostics de régression linéaire multiple comparés aux valeurs R.
const diagX1=[-3,-2,-1,0,1,2,3,4,5,6,7,8];
const diagX2=[2,1,3,2,5,4,6,5,8,7,9,10];
const diagY=[4,3,5,4,7,6,8,7,11,9,12,13];
const diagX=diagY.map((_,i)=>[1,diagX1[i],diagX2[i]]);
const diagModel=context.__api.fitLinearModel(diagX,diagY);
assert.equal(diagModel.error,undefined,"Modèle multiple de diagnostic calculé");
const diag=context.__api.linearModelDiagnostics(diagX,diagY,diagModel);
assert.equal(diag.error,undefined,"Diagnostics OLS calculés");
close("R → JavaScript : Durbin-Watson",diag.durbinWatson,rReference.ols_dw,1e-8);
close("R → JavaScript : VIF X1",diag.vif[0].value,rReference.ols_vif_x1,1e-8);
close("R → JavaScript : VIF X2",diag.vif[1].value,rReference.ols_vif_x2,1e-8);
close("R → JavaScript : Breusch-Pagan LM",diag.breuschPagan.lm,rReference.ols_bp_lm,1e-7);
close("R → JavaScript : Breusch-Pagan ddl",diag.breuschPagan.df,rReference.ols_bp_df,1e-12);
close("R → JavaScript : Breusch-Pagan p",diag.breuschPagan.p,rReference.ols_bp_p,1e-8);
close("R → JavaScript : levier observation 1",diag.leverage[0],rReference.ols_lev_1,1e-9);
close("R → JavaScript : Cook observation 1",diag.cooks[0],rReference.ols_cook_1,1e-8);
close("R → JavaScript : résidu studentisé observation 1",diag.studentized[0],rReference.ols_rstudent_1,1e-7);

const rMannWhitney = context.__api.rankTestStats([[1,2,2,3],[2,3,4,4]]);
close("R → JavaScript : Mann–Whitney U",rMannWhitney.U,rReference.mw_u,1e-10);
close("R → JavaScript : Mann–Whitney Z corrigé",rMannWhitney.z,rReference.mw_z,1e-8);
close("R → JavaScript : Mann–Whitney p",rMannWhitney.p,rReference.mw_p,1e-8);
const rKruskalTies = context.__api.rankTestStats([[1,2,2,3],[2,3,4,4],[5,6,6,7]]);
close("R → JavaScript : Kruskal H avec ex æquo",rKruskalTies.H,rReference.kw_tie_h,1e-8);
close("R → JavaScript : Kruskal p avec ex æquo",rKruskalTies.p,rReference.kw_tie_p,1e-8);
const rKappa = context.__api.dyadAgreementStats([
 {m:5,c:5},{m:5,c:4},{m:4,c:5},{m:4,c:4}
]);
close("R → JavaScript : accord observé",rKappa.observedAgreement,rReference.agreement,1e-12);

close("R → JavaScript : Kappa de Cohen",rKappa.kappa,rReference.kappa,1e-12);
const rBrown = context.__api.brownForsythe([[2,4,5,7,8],[1,2,2,3],[6,8,9,12,13,14]]);
close("R → JavaScript : Brown-Forsythe F",rBrown.f,rReference.bf_f,1e-9);
close("R → JavaScript : Brown-Forsythe ddl1",rBrown.df1,rReference.bf_df1,1e-12);
close("R → JavaScript : Brown-Forsythe ddl2",rBrown.df2,rReference.bf_df2,1e-12);
close("R → JavaScript : Brown-Forsythe p",rBrown.p,rReference.bf_p,1e-9);
const rCont = context.__api.contingencyStats([[10,20,30],[40,15,25]]);
close("R → JavaScript : Khi-deux Pearson",rCont.chi,rReference.chi2,1e-9);
close("R → JavaScript : Khi-deux p",rCont.p,rReference.chi2_p,1e-9);
close("R → JavaScript : V de Cramer",rCont.cramersV,rReference.cramers_v,1e-9);
close("R → JavaScript : effectif attendu minimum",rCont.minExpected,rReference.chi_expected_min,1e-9);
close("R → JavaScript : résidu ajusté 1,1",rCont.adjustedResiduals[0][0],rReference.chi_stdres_11,1e-8);
close("R → JavaScript : résidu ajusté 2,3",rCont.adjustedResiduals[1][2],rReference.chi_stdres_23,1e-8);






const localScriptSources=[...html.matchAll(/<script\b[^>]*\bsrc=["']([^"']+)["'][^>]*>/gi)]
 .map(m=>m[1]).filter(src=>!src.startsWith("http://") && !src.startsWith("https://") && !src.startsWith("/"));
for(const src of localScriptSources){
 const clean=src.split(/[?#]/,1)[0];
 assert.ok(fs.existsSync(clean),"Script local référencé mais absent : "+clean);
 passed++;
}
assert.ok(html.includes('src="navigation-retour.js"') && fs.existsSync("navigation-retour.js"),
 "Le script de navigation locale doit être présent");
passed++;

// Vérifications structurelles des modules et commandes essentielles.
const requiredIds = [
  "fileInput","exportDataBtn","exportXlsxBtn","exportDocxBtn",
  "arsnhCrosstabPro","arsnhVizPro","arsnhREngine","arsnhQualityReport",
  "arsnhRInit","arsnhRSync","arsnhRRun","avDraw","aqCsv"
];
for (const id of requiredIds) {
  const count = [...html.matchAll(new RegExp('id=["\\x27]' + id + '["\\x27]', "g"))].length;
  assert.equal(count, 1, "Identifiant essentiel présent une seule fois : " + id);
  passed++;
}
assert.match(html, /<input\b[^>]*\bid=["']fileInput["'][^>]*\btype=["']file["']/i,
  "Le sélecteur de fichier doit être un input file");
passed++;
assert.match(html, /id=["']arsnhRStatus["'][^>]*role=["']status["']/i,
  "Le moteur R doit exposer son état aux technologies d'assistance");
passed++;
assert.match(html, /id=["']exportStatus["'][^>]*role=["']status["']/i,
  "Les exports doivent exposer leur état");
passed++;



// Diagnostics OLS : deuxième fixture indépendante R, avec point à fort levier.
const edgeX1=[0,1,2,3,4,5,6,7,8,9,20];
const edgeX2=[2,1,4,3,5,7,6,9,8,10,4];
const edgeY=[2,3,3,5,4,7,6,8,7,10,20];
const edgeX=edgeY.map((_,i)=>[1,edgeX1[i],edgeX2[i]]);
const edgeModel=fitLinearModel(edgeX,edgeY);
assert.equal(edgeModel.error,undefined,"OLS fixture à fort levier estimable");
const edgeDiag=context.__api.linearModelDiagnostics(edgeX,edgeY,edgeModel);
assert.equal(edgeDiag.error,undefined,"Diagnostics OLS fixture à fort levier calculés");
const edgeRows=fs.readFileSync(path.join("tests","ols-diagnostics-reference.tsv"),"utf8").trim().split(/\\r?\\n/);
assert.equal(edgeRows.length,edgeY.length+1,"Une référence R par observation OLS");
for(let i=0;i<edgeY.length;i++){
 const f=edgeRows[i+1].split("\\t");
 assert.equal(Number(f[0]),i+1,"Ordre OLS R conservé");
 close("R → JavaScript : levier OLS observation "+(i+1),edgeDiag.leverage[i],Number(f[1]),1e-8);
 close("R → JavaScript : Cook OLS observation "+(i+1),edgeDiag.cooks[i],Number(f[2]),1e-7);
 close("R → JavaScript : résidu studentisé OLS observation "+(i+1),edgeDiag.studentized[i],Number(f[3]),1e-7);
}
const edgeSummary=fs.readFileSync(path.join("tests","ols-diagnostics-summary.tsv"),"utf8").trim().split(/\\r?\\n/);
assert.equal(edgeSummary.length,2,"Résumé R des diagnostics OLS disponible");
const es=edgeSummary[1].split("\\t");
close("R → JavaScript : Durbin-Watson OLS fixture 2",edgeDiag.durbinWatson,Number(es[0]),1e-8);
close("R → JavaScript : VIF prédicteur 1 OLS fixture 2",edgeDiag.vif[0].value,Number(es[1]),1e-7);
close("R → JavaScript : VIF prédicteur 2 OLS fixture 2",edgeDiag.vif[1].value,Number(es[2]),1e-7);
close("R → JavaScript : Breusch-Pagan LM OLS fixture 2",edgeDiag.breuschPagan.lm,Number(es[3]),1e-7);
close("R → JavaScript : Breusch-Pagan p OLS fixture 2",edgeDiag.breuschPagan.p,Number(es[4]),1e-7);
assert.ok(edgeDiag.influential.length>=1,"Le point à fort levier est signalé selon le seuil Cook 4/n");
passed+=3;

console.log("VALIDATION OK: " + passed + " assertions de référence.");

// Contrôle automatisé de non-régression ARSNH.
