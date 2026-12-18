// Plans drills on a real sector patch, encodes the schematic and runs DrillCheck on the same terrain.
// Needs a full build (build/data.json, build/sectors.json, vendor jars); see tests/drill-planner-sim.mjs.
import { execFileSync } from 'node:child_process';
import { mkdtempSync, readFileSync, writeFileSync } from 'node:fs';
import { deflateSync } from 'node:zlib';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import vm from 'node:vm';

const bpModule = { exports: {} };
vm.runInNewContext(readFileSync(new URL('../../gen/blueprint.js', import.meta.url), 'utf8'), { module: bpModule, TextEncoder });
export const Blueprint = bpModule.exports;

export async function encodePlan(plan, name = 'drills') {
  const bytes = await Blueprint.encode(plan, { name, description: '' }, {}, async b => new Uint8Array(deflateSync(b)));
  return Buffer.from(bytes).toString('base64');
}

// root: a built checkout with vendor/server-release.jar and vendor/assets; classes: where DrillCheck was compiled.
// b64 overrides the encoded schematic (e.g. one exported by the browser).
export async function simulate(map, plan, { planet, boost, root, classes = `${root}/build/classes`, seconds = 240, margin = 6, b64 = null }) {
  const dir = mkdtempSync(join(tmpdir(), 'drillcheck-'));
  const [ox, oy] = plan.origin;
  const W = plan.width + 2 * margin, H = plan.height + 2 * margin, tiles = [];
  for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) {
    const gx = ox - margin + x, gy = oy - margin + y;
    if (gx < 0 || gy < 0 || gx >= map.w || gy >= map.h) tiles.push(['stone', 'air', 'stone-wall']);
    else { const k = map.kind(gx, gy); tiles.push([k[0], k[1], k[2]]); }
  }
  const spec = { planet, item: plan.item, rate: plan.delivered, saturated: plan.delivered < plan.rate - 1e-6, drills: plan.drills, boost, unboosted: plan.unboosted, margin, w: W, h: H, tiles,
    ports: plan.ports.map(p => ({ kind: p.kind, res: p.res ?? '', sx: p.sx, sy: p.sy })) };
  writeFileSync(join(dir, 'plan.b64'), b64 ?? await encodePlan(plan));
  writeFileSync(join(dir, 'spec.json'), JSON.stringify(spec));
  try {
    const out = execFileSync('java', ['--enable-native-access=ALL-UNNAMED', '-cp', `${classes}:${root}/vendor/server-release.jar`, ...(process.env.JAVA_OPTS ? process.env.JAVA_OPTS.split(' ') : []), 'DrillCheck',
      join(dir, 'plan.b64'), join(dir, 'spec.json'), String(seconds)], { cwd: root, encoding: 'utf8', stdio: ['ignore', 'pipe', 'pipe'] });
    return { ok: true, out };
  } catch (e) {
    return { ok: false, out: (e.stdout ?? '') + (e.stderr ?? '') };
  }
}
