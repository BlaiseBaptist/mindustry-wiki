// Do the files that were made faster still say the same? Compares every law of
// them, word for word, without the notes, with an earlier commit. A def that isn't a
// law is listed if its type changed or it is new or gone.
//
//   node explore/ci/same.mjs 4bacee4e       (the last one before the change)
import { execFileSync } from 'node:child_process';
import { readFileSync } from 'node:fs';
import { join } from 'node:path';

const root = join(import.meta.dirname, '../..'), ref = process.argv[2];
if (!ref) throw new Error('give the commit to compare with');
const now = f => readFileSync(join(root, 'model', `${f}.bend`), 'utf8');
const was = f => execFileSync('git', ['show', `${ref}:model/${f}.bend`], { cwd: root, encoding: 'utf8', maxBuffer: 1 << 26 });
const clean = p => p.replace(/^\s*#.*$/gm, '').trimEnd();
const parts = (text, kind) => new Map(text.split(/^(?=\S)/m).filter(p => p.startsWith(`${kind} `))
  .map(p => [/^\w+ ([\w.]+)/.exec(p)[1], kind === 'law' ? clean(p) : clean(p).split(/:\n/)[0]]));
let bad = 0;
for (const f of ['RuleCertain', 'RuleNamed', 'RuleStep', 'RuleCertain3', 'RuleCertain4', 'RuleCertain5']) {
  const [a, b] = [was(f), now(f)].map(t => parts(t, 'law')), [c, d] = [was(f), now(f)].map(t => parts(t, 'def'));
  const wrong = [...a].filter(([n, t]) => b.get(n) !== t).map(([n]) => n);
  bad += wrong.length;
  const list = names => names.join(', ') || '-';
  console.log(`${f}: ${a.size - wrong.length} of ${a.size} laws the same${wrong.length ? `; NOT ${wrong.join(', ')}` : ''}; laws added: ${list([...b.keys()].filter(n => !a.has(n)))}; defs changed: ${
    list([...c].filter(([n, t]) => d.has(n) && d.get(n) !== t).map(([n]) => n))}; new: ${list([...d.keys()].filter(n => !c.has(n)))}; gone: ${list([...c.keys()].filter(n => !d.has(n)))}`);
}
// These two repeat a part of another file: all they have must be there word for word, proofs too.
const whole = text => new Map(text.split(/^(?=\S)/m).filter(p => /^(law|def|type) /.test(p)).map(p => [/^\w+ [\w.]+/.exec(p)[0], clean(p)]));
for (const [part, of] of [['RowPick', 'Certain'], ['RuleBest', 'RuleNamed']]) {
  const mine = whole(now(part)), theirs = whole(now(of));
  const wrong = [...mine].filter(([n, t]) => theirs.get(n) !== t).map(([n]) => n);
  bad += wrong.length;
  console.log(`${part}: ${mine.size - wrong.length} of ${mine.size} the same as in ${of}${wrong.length ? `; NOT ${wrong.join(', ')}` : ''}`);
}
process.exit(bad ? 1 : 0);
