import { execFileSync } from 'node:child_process';
import { readFileSync, existsSync } from 'node:fs';
import vm from 'node:vm';

const ROOT = new URL('..', import.meta.url).pathname;
const wasmPath = ROOT + 'packages/nn_packer/target/wasm32-unknown-unknown/release/nn_packer.wasm';
const wasmBytes = existsSync(wasmPath) ? readFileSync(wasmPath) : null;
const blueprintWasm = ROOT + 'packages/blueprint/target/wasm32-unknown-unknown/release/blueprint.wasm';
let blueprintModule;

function loadBlueprintModule() {
  if (!blueprintModule) {
    if (!existsSync(blueprintWasm)) throw new Error(`Build blueprint WASM first: ${blueprintWasm}`);
    blueprintModule = WebAssembly.compile(readFileSync(blueprintWasm));
  }
  return blueprintModule;
}

// Exercise the production calculator with real game data and URL options,
// without duplicating any of its recipe selection or schematic logic.
export function calculator(data, ref, api = 'factoryBlueprint(nodes)', { backend = 'legacy' } = {}) {
  if (!['legacy', 'wasm'].includes(backend)) throw new Error(`Unknown blueprint backend: ${backend}`);
  if (backend === 'wasm' && ref) throw new Error('A git ref is only supported by the legacy backend');
  const read = file => ref ? execFileSync('git', ['show', `${ref}:${file}`], { encoding: 'utf8' }) : readFileSync(file, 'utf8');
  const calc = read('gen/calc.js');
  const start = '  // events\n';
  const end = calc.indexOf(start);
  if (end < 0) throw new Error('Cannot find calculator setup');
  const script = new vm.Script(calc.slice(0, end) +
    `readHash(); const { nodes, T } = compute(); return ${api}; })();`, { filename: 'gen/calc.js' });
  const generator = new vm.Script(read(backend === 'wasm' ? 'gen/blueprint-wasm.js' : 'gen/blueprint.js'));
  return async hash => {
    const context = vm.createContext({
      fetch: async url => {
        if (String(url).includes('nn_packer.wasm') && wasmBytes) {
          return new Response(wasmBytes, { headers: { 'Content-Type': 'application/wasm' } });
        }
        return { ok: true, json: async () => data };
      },
      location: { hash: '#' + hash },
      TextEncoder, TextDecoder, ...(globalThis.WebAssembly ? { WebAssembly } : {}), URLSearchParams, Blob, Response, CompressionStream, btoa, atob, console
    });
    generator.runInContext(context);
    if (backend === 'wasm') {
      // Share compiled code, but not linear memory or retained factory handles.
      context.Blueprint = await context.createBlueprintWasm(await loadBlueprintModule());
    }
    return script.runInContext(context);
  };
}
