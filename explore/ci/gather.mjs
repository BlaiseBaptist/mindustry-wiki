// Puts the Bend files of all claude/bend2-* branches into one folder, over those
// of the shared branch, to look at or check them together before they are merged.
//
//   git fetch origin && node explore/ci/gather.mjs build/all
//   node explore/ci/graph.mjs --root build/all --suffix=-all
//   node tests/general-proofs.mjs --root build/all --joint
//
// Where branches differ on a file, one that changed the other's version further
// counts, else the one that changed it last; those files are listed. The folder must be new or one that this script made.
import { execFileSync } from 'node:child_process';
import { existsSync, mkdirSync, readdirSync, rmSync, writeFileSync } from 'node:fs';
import { dirname, join, resolve } from 'node:path';

const dir = resolve(process.argv[2] || 'build/all'), mark = join(dir, 'gathered.txt');
const git = (...args) => execFileSync('git', args, { encoding: 'utf8', maxBuffer: 1 << 28 });
const base = 'origin/t3/finish-bend-proof';
if (existsSync(dir) && readdirSync(dir).length && !existsSync(mark)) throw new Error(`${dir} holds other things`);
const tree = ref => new Map(git('ls-tree', '-r', ref).split('\n').filter(l => l.endsWith('.bend')).map(l => [l.split('\t')[1], l.split(/\s/)[2]]));
const shared = tree(base), start = git('merge-base', '--octopus', base, ...git('for-each-ref', '--format=%(refname:short)', 'refs/remotes/origin/claude/bend2-*').trim().split('\n')).trim();
const past = (ref, file) => new Set(git('log', '--format=', '--raw', '--no-abbrev', ref, '--', file).split('\n').filter(Boolean).map(l => l.split(' ')[3]));
const old = tree(start), found = new Map(), differ = [];
for (const ref of git('for-each-ref', '--format=%(refname:short)', 'refs/remotes/origin/claude/bend2-*').trim().split('\n')) {
  for (const [file, sha] of tree(ref)) {
    if (sha === shared.get(file) || sha === old.get(file)) continue;
    const had = found.get(file);
    if (had?.sha === sha) continue;
    // The shared branch has a newer one, unless this branch started from that.
    if (shared.has(file) && past(base, file).has(sha)) continue;
    if (shared.has(file) && !past(ref, file).has(shared.get(file))) { differ.push(`${file}: ${base} taken, not ${ref}`); continue; }
    const time = +git('log', '-1', '--format=%ct', ref, '--', file);
    const wins = !had || (past(ref, file).has(had.sha) ? true : past(had.ref, file).has(sha) ? false : time > had.time);
    if (had) differ.push(`${file}: ${(wins ? [ref, had.ref] : [had.ref, ref]).join(' taken, not ')}`);
    if (wins) found.set(file, { sha, ref, time });
  }
}
rmSync(dir, { recursive: true, force: true });
for (const [file, sha] of [...shared, ...[...found].map(([f, v]) => [f, v.sha])]) {
  mkdirSync(dirname(join(dir, file)), { recursive: true });
  writeFileSync(join(dir, file), git('cat-file', 'blob', sha));
}
const heads = [...new Set([...found.values()].map(v => v.ref))].sort().map(r => `${r} ${git('rev-parse', '--short', r).trim()}: ${[...found].filter(([, v]) => v.ref === r).length} files`);
writeFileSync(mark, [`${base} ${git('rev-parse', '--short', base).trim()}: ${shared.size} files`, ...heads, ...(differ.length ? ['', 'Not the same on two branches:', ...differ] : []), ''].join('\n'));
console.log(`${shared.size + [...found.keys()].filter(f => !shared.has(f)).length} files in ${dir}\n${heads.join('\n')}\n${differ.join('\n')}`);
