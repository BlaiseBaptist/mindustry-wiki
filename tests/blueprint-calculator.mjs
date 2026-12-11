import { execFileSync } from 'node:child_process';
import { readFileSync } from 'node:fs';
import vm from 'node:vm';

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
      fetch: async () => ({ json: async () => data }), location: { hash: '#' + hash },
      TextEncoder, URLSearchParams, Blob, Response, CompressionStream, btoa, console
    });
    generator.runInContext(context);
    return script.runInContext(context);
  };
}
