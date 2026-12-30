// Do the faster copies say the same as the files they come from? Compares every
// law, word for word, without the notes. A def that isn't a law is listed if its
// type changed or it is new or gone.
//
//   node explore/ci/faster/same.mjs
import { existsSync, readdirSync, readFileSync } from 'node:fs';
import { join } from 'node:path';

const here = import.meta.dirname, model = join(here, '../../../model');
const parts = (text, kind) => new Map(text.split(/^(?=\S)/m).filter(p => p.startsWith(`${kind} `)).map(p => {
  const clean = p.replace(/^\s*#.*$/gm, '').trimEnd();
  return [/^\w+ ([\w.]+)/.exec(p)[1], kind === 'law' ? clean : clean.split(/:\n/)[0]];
}));
let bad = 0;
for (const f of readdirSync(here).filter(f => f.endsWith('.bend') && existsSync(join(model, f)))) {
  const [was, now] = [model, here].map(d => readFileSync(join(d, f), 'utf8'));
  const [a, b] = [parts(was, 'law'), parts(now, 'law')];
  const wrong = [...a].filter(([n, t]) => b.get(n) !== t).map(([n]) => n);
  const [c, d] = [parts(was, 'def'), parts(now, 'def')];
  bad += wrong.length;
  console.log(`${f}: ${a.size - wrong.length} of ${a.size} laws the same${wrong.length ? `; NOT ${wrong.join(', ')}` : ''}; defs changed: ${[...c].filter(([n, t]) => d.has(n) && d.get(n) !== t).map(([n]) => n).join(', ') || '-'}; new: ${[...d.keys()].filter(n => !c.has(n)).join(', ') || '-'}; gone: ${[...c.keys()].filter(n => !d.has(n)).join(', ') || '-'}`);
}
// These two hold a part of a file: all they have must be there word for word, proofs too.
const whole = text => new Map(['law', 'def', 'type'].flatMap(kind => text.split(/^(?=\S)/m).filter(p => p.startsWith(`${kind} `)).map(p => [/^\w+ [\w.]+/.exec(p)[0], p.replace(/^\s*#.*$/gm, '').trimEnd()])));
for (const [part, of] of [['RowPick', 'Certain'], ['RuleBest', 'RuleNamed']]) {
  const [now, was] = [join(here, `${part}.bend`), join(model, `${of}.bend`)].map(f => whole(readFileSync(f, 'utf8')));
  const wrong = [...now].filter(([n, t]) => was.get(n) !== t).map(([n]) => n);
  bad += wrong.length;
  console.log(`${part}.bend: ${now.size - wrong.length} of ${now.size} the same as in ${of}.bend${wrong.length ? `; NOT ${wrong.join(', ')}` : ''}`);
}
process.exit(bad ? 1 : 0);
