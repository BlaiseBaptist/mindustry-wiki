import { readFileSync } from 'node:fs'; import { basename, dirname, join } from 'node:path';
import { Reader } from '/home/user/mindustry-wiki/tests/helpers/proofs.mjs'; import { readdirSync } from 'node:fs';
const root = process.argv[2]; const { boxes } = JSON.parse(readFileSync('/home/user/mindustry-wiki/explore/ci/boxes.json'));
const box = n => (boxes.find(b => b.files?.some(p => new RegExp(`^${p}$`).test(n))) || boxes.find(b => b.rest)).name;
const r = new Reader(), E = {};
for (const f of [...readdirSync(root+'/model').map(f=>'model/'+f), ...readdirSync(root)].filter(f=>f.endsWith('.bend'))) for (const p of r.file(join(root, f)).paths) {
  const a = basename(f,'.bend'), b = basename(p,'.bend'); if (box(a)!==box(b)) (E[box(a)+' -> '+box(b)] ??= []).push(a+'>'+b); }
const go = (a, seen=new Set()) => { for (const k in E) { const [x,y]=k.split(' -> '); if (x===a && !seen.has(y)) { seen.add(y); go(y,seen);} } return seen; };
for (const k in E) { const [x,y]=k.split(' -> '); if (go(y).has(x)) console.log(k, E[k].slice(0,9).join(' ')); }
