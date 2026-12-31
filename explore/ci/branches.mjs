// Which claude/bend2-* branches still check on top of the shared branch as it is
// now, and which files clash. Writes BRANCHES.md. Merges nothing.
//
//   git fetch --prune origin && node explore/ci/branches.mjs [--jobs 2] [--timeout 12] [--only NAME,NAME] [--table]
//
// Each branch is test-merged (git merge-tree) into a folder of its own,
// build/on/NAME, and tests/general-proofs.mjs --joint checks what has no pass yet.
// Passes go by content, so a file that several branches share is checked once.
// First all branches are checked in one folder (gather.mjs), which shares the most.
// Where a file clashes, the shared branch's version is used.
// A result is kept until the merged files change. --table: only write the table.
// What has to change is in branch-notes.json, by hand: { NAME: { at: COMMIT, text } }.
// With mine: true there, the branch's version is used where a file really clashes.
import { execFileSync, spawnSync } from 'node:child_process';
import { closeSync, mkdirSync, openSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { parseArgs } from 'node:util';

const { values: opt } = parseArgs({ options: { jobs: { type: 'string', default: '2' }, timeout: { type: 'string', default: '12' }, only: { type: 'string' }, table: { type: 'boolean' }, 'no-union': { type: 'boolean' } } });
const here = import.meta.dirname, root = join(here, '../..'), out = join(root, 'build/on');
process.chdir(root);
mkdirSync(join(out, 'results'), { recursive: true });
const base = 'origin/t3/finish-bend-proof', max = { encoding: 'utf8', maxBuffer: 1 << 28 };
const git = (...a) => execFileSync('git', a, max).trim();
const bends = tree => new Map(git('ls-tree', '-r', tree).split('\n').filter(l => l.endsWith('.bend')).map(l => [l.split('\t')[1], l.split(/\s/)[2]]));
const read = f => { try { return JSON.parse(readFileSync(f, 'utf8')); } catch { return null; } };
const cache = join(root, 'build/proofs'), runner = join(root, 'tests/general-proofs.mjs');
// A group that takes over 12 minutes is split, so that one endless file doesn't hold up a round.
const check = dir => {
  const log = join(out, 'run.txt'), to = openSync(log, 'w');
  spawnSync(process.execPath, [runner, '--root', dir, '--cache', cache, '--joint', '--jobs', opt.jobs, '--timeout', opt.timeout], { stdio: ['ignore', to, 'inherit'] });
  closeSync(to);
  return readFileSync(log, 'utf8');
};

const noted = read(join(here, 'branch-notes.json')) || {};
const bare = new Map(); // a file's content without its notes
const words = sha => bare.get(sha) ?? (bare.set(sha, execFileSync('git', ['cat-file', 'blob', sha], max).split('\n').map(l => l.replace(/^\s*#.*/, '').trimEnd()).filter(Boolean).join('\n')), bare.get(sha));
const shared = bends(base);
const branches = git('for-each-ref', '--sort=-committerdate', '--format=%(refname:short)', 'refs/remotes/origin/claude/bend2-*').split('\n').map(ref => {
  const r = spawnSync('git', ['merge-tree', '--write-tree', '--name-only', '--no-messages', base, ref], max);
  if (r.status > 1 || !r.stdout) throw new Error(`${ref}: ${r.stderr}`);
  const [tree, ...conflicts] = r.stdout.trim().split('\n');
  const files = bends(tree), theirs = bends(ref), all = conflicts.filter(f => f.endsWith('.bend'));
  const notes = all.filter(f => shared.has(f) && theirs.has(f) && words(shared.get(f)) === words(theirs.get(f))), clash = all.filter(f => !notes.includes(f));
  const mine = noted[ref.replace('origin/claude/bend2-', '')]?.mine;
  for (const f of all) if (shared.has(f)) files.set(f, mine && clash.includes(f) && theirs.has(f) ? theirs.get(f) : shared.get(f));
  const own = [...files].filter(([f, sha]) => shared.get(f) !== sha).map(([f]) => f);
  const [commit, when] = git('log', '-1', '--format=%h|%cd', '--date=format-local:%d %b %H:%M', ref).split('|');
  const gone = [...shared.keys()].filter(f => !files.has(f));
  return { ref, name: ref.replace('origin/claude/bend2-', ''), commit, when, files, clash, notes, own, gone };
});
// The same name with other content on two branches, where neither is the shared one.
for (const b of branches) b.other = b.own.map(f => [f, branches.filter(c => c !== b && c.own.includes(f) && c.files.get(f) !== b.files.get(f) && words(c.files.get(f)) !== words(b.files.get(f))).map(c => c.name)]).filter(([, l]) => l.length);

const id = b => execFileSync('git', ['hash-object', '--stdin'], { input: [...b.files].map(p => p.join(' ')).sort().join('\n'), encoding: 'utf8' }).trim();
const kept = b => { const r = read(join(out, 'results', `${b.name}.json`)); return r?.id === id(b) ? r : null; };
const lay = b => {
  const dir = join(out, b.name);
  rmSync(dir, { recursive: true, force: true });
  for (const [f, sha] of b.files) { mkdirSync(dirname(join(dir, f)), { recursive: true }); writeFileSync(join(dir, f), execFileSync('git', ['cat-file', 'blob', sha], { maxBuffer: 1 << 28 })); }
  return dir;
};
const parse = (b, text) => {
  const failed = (text.split('\nFAILED\n')[1] || '').split(/\n(?=- )/).map(p => p.trim()).filter(p => p.startsWith('- ')).map(p => { const [f, ...rest] = p.slice(2).split('\n'); return { file: f, why: rest.map(l => l.trim()).join('\n') }; });
  if (!/ failed; \d+ s\./.test(text)) throw new Error(`${b.name}: no result\n${text.slice(-500)}`);
  return { id: id(b), commit: b.commit, date: new Date().toISOString(), failed };
};
const chosen = branches.filter(b => !opt.only || opt.only.split(',').includes(b.name));
const todo = opt.table ? [] : chosen.filter(b => b.own.length && !kept(b));
if (todo.length > 3 && !opt['no-union']) {
  console.log(execFileSync(process.execPath, [join(here, 'gather.mjs'), join(out, 'all')], max).split('\n')[0]);
  console.log(check(join(out, 'all')));
}
for (const b of todo) {
  console.log(`== ${b.name} ${b.commit}, ${b.own.length} files of its own`);
  const text = check(lay(b));
  console.log(text);
  const r = parse(b, text);
  writeFileSync(join(out, 'results', `${b.name}.json`), JSON.stringify(r, null, 1));
  rmSync(join(out, b.name), { recursive: true, force: true });
  table();
}
table();

function table() {
  const notes = read(join(here, 'branch-notes.json')) || {};
  const short = f => f.replace(/^model\//, '').replace(/\.bend$/, '');
  const some = (l, n = 6) => l.length > n ? `${l.slice(0, n).join(', ')} and ${l.length - n} more` : l.join(', ');
  const rows = branches.map(b => {
    const r = b.own.length ? kept(b) : null, note = notes[b.name]?.at === b.commit ? notes[b.name].text : '';
    const bad = r?.failed.filter(f => !f.why.startsWith('not checked: it imports')) || [], after = (r?.failed.length || 0) - bad.length;
    const state = !b.own.length ? 'nothing left to take over' : !r ? 'not checked yet' : !r.failed.length ? '**yes**' : `**no**: ${some(bad.map(f => short(f.file)))}${after ? ` (and ${after} that import ${bad.length > 1 ? 'them' : 'it'})` : ''}`;
    const clash = [b.notes.length && `only in their notes: ${b.notes.length}`, b.clash.length && `with the shared branch: ${some(b.clash.map(short))}`, ...b.other.length ? [`with other branches: ${some(b.other.map(([f, l]) => `${short(f)} (${some(l, 3)})`), 4)}`] : [], b.gone.length && `deletes ${some(b.gone.map(short))}`].filter(Boolean).join('; ');
    return `| ${b.name} | ${b.commit}, ${b.when} | ${b.own.length || ''} | ${state} | ${clash || '-'} | ${note || (bad.length || b.clash.length ? 'not looked at yet' : '-')} |`;
  });
  writeFileSync(join(here, 'BRANCHES.md'), `# The branches on top of the shared one

Against t3/finish-bend-proof ${git('rev-parse', '--short=8', base)}, written ${new Date().toISOString().slice(0, 16).replace('T', ' ')} UTC. Newest commit first; the names go without claude/bend2-.

"Checks?" is about the branch merged onto the shared branch as it is now, with bend's own kernel, in groups. Where a file clashes, the shared version was used, or the branch's if the last column says so; "only in their notes" means that nothing but comments differs, so the shared version can simply be kept. "Files" are the Bend files that would be new or different. Sessions still at work push unfinished files, so a "no" there may be nothing to act on.

| Branch | Last commit (UTC) | Files | Checks? | Clashes: same name, other content | What has to change |
| --- | --- | ---: | --- | --- | --- |
${rows.join('\n')}

Made by \`node explore/ci/branches.mjs\`; the last column is written by hand in branch-notes.json.
`);
}
