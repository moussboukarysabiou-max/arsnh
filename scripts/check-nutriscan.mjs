import { readFileSync } from 'node:fs';
import vm from 'node:vm';
import assert from 'node:assert/strict';

const files = ['nutriscan-africa.html', 'nutriscan-passeport-preuve.html'];
for (const file of files) {
  const html = readFileSync(file, 'utf8');
  const blocks = [...html.matchAll(/<script>([\s\S]*?)<\/script>/gi)];
  assert.ok(blocks.length, `Aucun script trouvé dans ${file}`);
  for (const [, source] of blocks) new vm.Script(source, { filename: file });
  console.log(`OK syntaxe JavaScript : ${file}`);
}
const main = readFileSync(files[0], 'utf8');
const passport = readFileSync(files[1], 'utf8');
assert.match(main, /nutriscan\.evidence-passport\.v1/);
assert.match(main, /evidencePassport:evidencePassport\?/);
assert.match(main, /Les notes IRE restent à évaluer manuellement/);
assert.match(passport, /schema:'nutriscan\.evidence-passport\.v1'/);
assert.match(passport, /JSON\.stringify\(data,null,2\)/);
assert.doesNotMatch(main, /\bfetch\s*\(|XMLHttpRequest|sendBeacon/);
assert.doesNotMatch(passport, /\bfetch\s*\(|XMLHttpRequest|sendBeacon/);
assert.match(main, /Minimum requis : 8 observations valides par série/);
assert.match(main, /if\\s*\\(mad===0\\)/);
assert.match(main, /URL\\.createObjectURL/);
assert.match(main, /exportCsv/);
assert.match(passport, /required/);
assert.match(passport, /new Date/);
console.log('OK garde-fous SVN, cas MAD nul, exports CSV/JSON et champs requis du passeport.');\nconsole.log('OK intégration passeport/IFANT, export JSON et traitement local sans requête réseau.');
