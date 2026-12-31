// Writes the faster copies of RuleStep and RuleCertain3 to 5: the files as they
// are, but with RuleBest and RowPick in place of RuleNamed and Certain.
//
//   node explore/ci/faster/renew.mjs
import { readFileSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';

const here = import.meta.dirname;
const mine = { RuleNamed: 'RuleBest', Certain: 'RowPick', RuleStep: 'RuleStep', RuleCertain3: 'RuleCertain3', RuleCertain4: 'RuleCertain4' };
for (const f of ['RuleStep', 'RuleCertain3', 'RuleCertain4', 'RuleCertain5']) {
  const text = readFileSync(join(here, '../../../model', `${f}.bend`), 'utf8')
    .replace(/^import \.\/(\w+)\.bend/gm, (_, n) => mine[n] ? `import ./${mine[n]}.bend` : `import ../../../model/${n}.bend`)
    .replace(/^import \.\.\/(\w+)\.bend/gm, 'import ../../../$1.bend');
  writeFileSync(join(here, `${f}.bend`), text);
}
