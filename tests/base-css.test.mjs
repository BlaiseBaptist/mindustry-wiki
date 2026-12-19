// Guards the shared design system: gen/base.css must stay palette-free, and the site palette must
// define every variable base.css relies on. Identical in every wiki repo (scripts/sync-shared.sh).
import test from 'node:test';
import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const gen = path.join(path.dirname(fileURLToPath(import.meta.url)), '..', 'gen');
const base = fs.readFileSync(path.join(gen, 'base.css'), 'utf8');
const style = fs.readFileSync(path.join(gen, 'style.css'), 'utf8');
const code = base.replace(/\/\*[\s\S]*?\*\//g, '');

const contract = (() => {
  const m = base.match(/\*\s+core\s+([^\n]+)\n\s*\*\s+derived\s+([^\n]+(?:\n\s*\*\s{3,}[^\n]+)*)/);
  assert.ok(m, 'variable contract comment not found in base.css');
  return [...(m[1] + ' ' + m[2]).matchAll(/--[a-z0-9-]+/g)].map(x => x[0]);
})();

test('base.css has no hard-coded colors', () => {
  assert.deepEqual(code.match(/#[0-9a-fA-F]{3,8}\b|\b(?:rgba?|hsla?)\(/g) ?? [], []);
});

test('every color variable used in base.css is in the contract', () => {
  const own = new Set([...code.matchAll(/(--[a-z0-9-]+)\s*:/g)].map(x => x[1]));
  const used = new Set([...code.matchAll(/var\((--[a-z0-9-]+)/g)].map(x => x[1]));
  for (const v of used) assert.ok(own.has(v) || contract.includes(v), `${v} is not in the contract`);
});

test('style.css palette defines the full contract', () => {
  const root = style.match(/:root\s*\{([\s\S]*?)\n?\}/)[1];
  for (const v of contract) assert.match(root, new RegExp(`${v}\\s*:`), `style.css :root is missing ${v}`);
});

test('gen.mjs links base.css before style.css', () => {
  const genSrc = fs.readFileSync(path.join(gen, 'gen.mjs'), 'utf8');
  const a = genSrc.indexOf("'base.css'"), b = genSrc.indexOf("'style.css'");
  assert.ok(a > -1 && b > -1 && a < b);
});
