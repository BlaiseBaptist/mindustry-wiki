// Checks the files of gen/prints. The build and tests/prints.test.mjs call this.
export const STATUSES = ['proved best', 'proved to keep the rate', 'tested'];

const number = v => { const [a, b = 1] = v.split('/').map(Number); return a / b; };
const recipe = row => `${row.planet}: ${row.product} from ${[...row.recipes].sort().join(' + ')}`;

/** files: [[name, rows], ...]. Throws at the first thing that is wrong. */
export function checkPrints(files) {
  const seen = new Map();
  for (const [file, rows] of files) {
    if (!Array.isArray(rows)) throw new Error(`gen/prints/${file}: not a list of rows`);
    for (const row of rows) {
      const fail = why => { throw new Error(`gen/prints/${file}, ${row.product} up to ${row.upTo}: ${why}`); };
      for (const k of ['above', 'upTo']) if (!/^\d+(\.\d+)?(\/[1-9]\d*)?$/.test(row[k])) fail(`${k} is not a rate`);
      if (!(number(row.above) < number(row.upTo))) fail('the range is empty');
      if (!(Number.isInteger(row.copies) && row.copies > 0)) fail('copies is not a whole number');
      if (typeof row.on !== 'boolean') fail('"on" says true or false');
      if (!STATUSES.includes(row.status)) fail(`status is one of: ${STATUSES.join(', ')}`);
      for (const k of ['runs', 'best', 'cheapest']) if (Object.keys(row[k] ?? {}).length !== 1 || !(row[k].proved || row[k].open)) fail(`${k} is {"proved": ...} or {"open": ...}`);
      if (row.status !== 'tested' && !row.runs.proved) fail(`"${row.status}" needs a law in runs`);
      if (row.status === 'proved best' && !row.best.proved) fail('"proved best" needs a law in best');
      if (recipe(row) !== recipe(rows[0])) fail(`a file is about one recipe, here ${recipe(rows[0])}`);
      for (const other of rows) if (other !== row && number(row.above) < number(other.upTo) && number(other.above) < number(row.upTo)) fail(`overlaps the row up to ${other.upTo}`);
    }
    if (!rows.length) continue;
    if (seen.has(recipe(rows[0]))) throw new Error(`gen/prints/${file} and ${seen.get(recipe(rows[0]))} are both about ${recipe(rows[0])}`);
    seen.set(recipe(rows[0]), file);
  }
}
