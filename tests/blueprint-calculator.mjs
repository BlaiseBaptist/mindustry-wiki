import { execFileSync } from 'node:child_process';
import { readFileSync, existsSync } from 'node:fs';
import vm from 'node:vm';

const ROOT = new URL('..', import.meta.url).pathname;
const wasmPath = ROOT + 'packages/nn_packer/target/wasm32-unknown-unknown/release/nn_packer.wasm';
const wasmBytes = existsSync(wasmPath) ? readFileSync(wasmPath) : null;

// Exercise the production calculator with real game data and URL options,
// without duplicating any of its recipe selection or schematic logic.
export function calculator(data, ref, api = 'factoryBlueprint(nodes)') {
  const read = file => ref ? execFileSync('git', ['show', `${ref}:${file}`], { encoding: 'utf8' }) : readFileSync(file, 'utf8');
  const calc = read('gen/calc.js');
  const start = '  // events\n';
  const end = calc.indexOf(start);
  if (end < 0) throw new Error('Cannot find calculator setup');
  const script = new vm.Script(calc.slice(0, end) +
    `readHash(); const { nodes, T } = compute(); return ${api}; })();`, { filename: 'gen/calc.js' });
  const generator = new vm.Script(read('gen/blueprint.js'), { filename: 'gen/blueprint.js' });
  return async hash => {
    const context = vm.createContext({
      fetch: async url => {
        if (String(url).includes('nn_packer.wasm') && wasmBytes) {
          return { ok: true, arrayBuffer: async () => wasmBytes.buffer.slice(wasmBytes.byteOffset, wasmBytes.byteOffset + wasmBytes.byteLength) };
        }
        return { ok: true, json: async () => data };
      },
      location: { hash: '#' + hash },
      TextEncoder, TextDecoder, ...(globalThis.WebAssembly ? { WebAssembly } : {}), URLSearchParams, Blob, Response, CompressionStream, btoa, console
    });
    generator.runInContext(context);
    return script.runInContext(context);
  };
}
