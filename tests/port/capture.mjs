// Records real inputs and outputs of the generator's internal functions (gen/blueprint.js) for
// every case in tests/blueprint-sim-cases.txt, so each Rust module can be checked on its own.
// node tests/port/capture.mjs <out dir> [per-function cap per case] [case name filter]
import { mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { gzipSync } from 'node:zlib';
import { join } from 'node:path';
import vm from 'node:vm';

const ROOT = new URL('../../', import.meta.url).pathname;
const [out = '/tmp/fixtures', capArg = '25', filter = ''] = process.argv.slice(2);
const CAP = Number(capArg);
const site = process.env.SITE ?? `${process.env.HOME}/mindustry-wiki/build/site`;
const data = JSON.parse(readFileSync(join(site, 'calc/data.json'), 'utf8'));
const wasmPath = ROOT + 'packages/nn_packer/target/wasm32-unknown-unknown/release/nn_packer.wasm';
const wasmBytes = readFileSync(wasmPath);

const WRAP = ['plan', 'feed', 'directPorts', 'layout', 'packInlets', 'tileCopies', 'minimizePhases', 'attachInputVaults',
  'runNnPacker', 'hubAnnealPack', 'unitTreePack', 'factory', 'factoryCore', 'links', 'inletsPacked', 'consolidateHubPorts'];

// Rename each `function NAME(` / `const NAME = (` / `const NAME = ({` and add a recording wrapper.
let src = readFileSync(ROOT + 'gen/blueprint.js', 'utf8');
for (const name of WRAP) {
  const fn = new RegExp(`\\n(  (?:async )?)function ${name}\\(`);
  const arrow = new RegExp(`\\n  const ${name} = `);
  if (fn.test(src)) src = src.replace(fn, `\n  const ${name} = (...a) => __rec('${name}', a, ${name}__impl);\n$1function ${name}__impl(`);
  else if (arrow.test(src)) {
    src = src.replace(arrow, `\n  const ${name} = (...a) => __rec('${name}', a, ${name}__impl);\n  const ${name}__impl = `);
  } else throw new Error(`cannot wrap ${name}`);
}

src = src.replace('const bridgeRate = new WeakMap();', 'const bridgeRate = globalThis.__bridgeRate = new WeakMap();');
if (!src.includes('globalThis.__bridgeRate')) throw new Error('cannot expose bridgeRate');

// JSON with Maps, Sets, Infinity, undefined and shared/cyclic objects made explicit.
function ser(v) {
  const seen = new Map();
  let ids = 0;
  const walk = (x, depth) => {
    if (x === undefined) return { $u: 1 };
    if (typeof x === 'number') return Number.isFinite(x) ? x : { $n: String(x) };
    if (typeof x === 'function') return { $fn: 1 };
    if (x === null || typeof x !== 'object') return x;
    if (seen.has(x)) { const s = seen.get(x); s.id ??= ++ids; return { $ref: s.id }; }
    const rec = {};
    seen.set(x, rec);
    let body;
    // The generator runs in a vm context, so its Maps and Sets come from another realm:
    // `instanceof Map` is false for them. Check the built-in tag instead.
    const tag = Object.prototype.toString.call(x);
    if (tag === '[object Map]') body = { $map: [...x].map(([k, v]) => [walk(k, depth + 1), walk(v, depth + 1)]) };
    else if (tag === '[object Set]') body = { $set: [...x].map(v => walk(v, depth + 1)) };
    else if (tag === '[object WeakMap]') body = { $weakmap: 1 };
    else if (ArrayBuffer.isView(x)) body = { $bytes: Buffer.from(x.buffer, x.byteOffset, x.byteLength).toString('base64') };
    else if (Array.isArray(x)) body = x.map(v => walk(v, depth + 1));
    else {
      body = {};
      for (const k of Object.keys(x)) body[k] = walk(x[k], depth + 1);
      // The hidden belt rate gen/blueprint.js keeps per tile (tagRate/cloneTile).
      const rate = context.__bridgeRate?.get(x);
      if (rate !== undefined) body.$rate = rate;
    }
    rec.body = body;
    return rec;
  };
  const tree = walk(v, 0);
  // Inline bodies, tagging shared ones with $id.
  const fin = r => {
    if (r === null || typeof r !== 'object' || Array.isArray(r) && !r.body) return r;
    if (!('body' in r)) return r; // $u, $n, $fn, $ref
    const b = r.body;
    const inner = Array.isArray(b) ? b.map(fin) : b.$map ? { $map: b.$map.map(([k, v]) => [fin(k), fin(v)]) } :
      b.$set ? { $set: b.$set.map(fin) } : (b.$weakmap || b.$bytes) ? b : Object.fromEntries(Object.entries(b).map(([k, v]) => [k, fin(v)]));
    return r.id ? { $id: r.id, $v: inner } : inner;
  };
  return fin(tree);
}

const cases = readFileSync(ROOT + 'tests/blueprint-sim-cases.txt', 'utf8').split('\n').filter(s => s && !s.startsWith('#'))
  .map(l => l.split('|')).filter(([n]) => n.includes(filter));
const calc = readFileSync(ROOT + 'gen/calc.js', 'utf8');
const cut = calc.indexOf('  // events\n');
const script = new vm.Script(calc.slice(0, cut) + 'readHash(); const { nodes, T } = compute(); return factoryBlueprint(nodes); })();', { filename: 'gen/calc.js' });
const generator = new vm.Script(src, { filename: 'gen/blueprint.js' });
mkdirSync(out, { recursive: true });
const [name, hash] = cases[Number(process.env.CASE_INDEX ?? 0)] ?? [];
if (!name) process.exit(0);
const rows = [], counts = {};
let depth = 0;
const context = vm.createContext({
  __rec(fn, args, impl) {
    const keep = (counts[fn] = (counts[fn] ?? 0) + 1) <= CAP;
    const input = keep ? ser(args) : null;
    const d = depth++;
    let result, error;
    try { result = impl(...args); } catch (e) { error = e; } finally { depth--; }
    const finish = (res, err) => {
      if (keep) rows.push({ fn, depth: d, n: counts[fn], input, after: ser(args), ...(err ? { error: String(err.message ?? err) } : { output: ser(res) }) });
    };
    if (result && typeof result.then === 'function') return result.then(r => { finish(r); return r; }, e => { finish(undefined, e); throw e; });
    finish(result, error);
    if (error) throw error;
    return result;
  },
  // A real Response, as in the browser: initWasm only accepts a Response, Module or Instance,
  // and silently runs without the nn_packer otherwise.
  fetch: async url => String(url).includes('nn_packer.wasm')
    ? new Response(wasmBytes, { headers: { 'content-type': 'application/wasm' } })
    : { ok: true, json: async () => data },
  location: { hash: '#' + hash },
  TextEncoder, TextDecoder, WebAssembly, URLSearchParams, Blob, Response, CompressionStream, btoa, console
});
generator.runInContext(context);
const bp = await script.runInContext(context);
writeFileSync(join(out, `${name}.jsonl.gz`), gzipSync(rows.map(r => JSON.stringify(r)).join('\n') + '\n'));
console.log(name, bp?.lay ? `${bp.lay.width}x${bp.lay.height}x${bp.copies}` : bp?.why, JSON.stringify(counts));
