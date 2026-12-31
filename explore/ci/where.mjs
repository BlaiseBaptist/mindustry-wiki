// Fills the last column of the tables with files in PROVED.md: is each file on the
// shared branch, or on which branch?   git fetch && node explore/ci/where.mjs
import { execFileSync } from 'node:child_process';
import { readFileSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';

const page = join(import.meta.dirname, 'PROVED.md');
const git = (...a) => execFileSync('git', a, { encoding: 'utf8', maxBuffer: 1 << 28 }).trim();
const has = ref => new Set(git('ls-tree', '--name-only', ref, 'model/').split('\n').map(f => f.slice(6, -5)));
const shared = has('origin/t3/finish-bend-proof');
const refs = git('for-each-ref', '--sort=-committerdate', '--format=%(refname:short)', 'refs/remotes/origin/claude/bend2-*').split('\n').filter(r => !r.endsWith('-ci')).map(r => [r.replace('origin/', ''), has(r)]);
let inside = false;
const text = readFileSync(page, 'utf8').split('\n').map(line => {
  if (/^\| .*\| Files \| Where \|$/.test(line)) inside = true;
  else if (!line.startsWith('|')) inside = false;
  if (!inside || /^\| ---|\| Where \|$/.test(line)) return line;
  const cells = line.split('|'), files = cells.at(-3).split(',').map(f => f.trim());
  const away = files.filter(f => !shared.has(f));
  // The branch that has most of them; with equals the one it was made on has the fewest files besides.
  const best = refs.map(([r, s]) => [r, away.filter(f => s.has(f)).length, s.size]).sort((a, b) => b[1] - a[1] || a[2] - b[2])[0];
  const lost = away.filter(f => !refs.some(([, s]) => s.has(f)));
  if (lost.length) throw new Error(`nowhere: ${lost.join(', ')}`);
  cells[cells.length - 2] = !away.length ? ' shared ' : ` ${away.length < files.length ? `${files.filter(f => shared.has(f)).join(', ')} shared; the rest ` : ''}only ${best[0]} `;
  return cells.join('|');
}).join('\n');
writeFileSync(page, text);
