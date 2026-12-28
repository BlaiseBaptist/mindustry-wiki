"""Settles the 136 candidates of explore/sat/results/new/k4-2x11.txt with sim2, in every neighbor order.
   python3 k4_2x11.py [more options for sim2 drift]
   TICKS: ticks a run (default 2e8). ONLY=6,7: only these candidates. SAVE=directory: only write the prints there."""
import itertools, json, re, subprocess, sys, tempfile, collections, os
from concurrent.futures import ThreadPoolExecutor
root = os.path.join(os.path.dirname(os.path.abspath(__file__)), '../..')
SIDE = ['east', 'north', 'west', 'south']
ITEM = ['sand', 'coal', 'silicon', None]

def tile(text, at, movers):
    name, args = re.match(r'(\w+)(?:\((.*)\))?$', text).groups()
    a = args.split(',') if args else []
    t = {'x': at[0], 'y': at[1]}
    if name == 'Belt':
        t.update(block=['conveyor', 'titanium-conveyor', 'armored-conveyor', 'plastanium-conveyor'][int(a[0])], rot=int(a[1]))
    elif name == 'Span':
        t['block'] = ['bridge-conveyor', 'phase-conveyor'][int(a[0])]
        if a[1] != '99': t['to'] = list(movers[int(a[1])])
    elif name == 'Router': t['block'] = 'router'
    elif name == 'Gate': t['block'] = 'underflow-gate' if a[0] == 'true' else 'overflow-gate'
    elif name == 'Unloader': t['block'] = 'unloader'
    elif name == 'Sorter': t['block'] = 'inverted-sorter' if a[1] == 'true' else 'sorter'
    else: raise ValueError(text)
    if name in ('Unloader', 'Sorter') and ITEM[int(a[0])]: t['item'] = ITEM[int(a[0])]
    return t

prints = []
for n, line in enumerate(l for l in open(root + '/explore/sat/results/new/k4-2x11.txt') if l.startswith('STATIC')):
    head, types = line.strip().rsplit(': ', 1)
    ports, exits, smelters, movers, inert = map(eval, re.match(r'STATIC ports (.*) exits (.*) smelters (.*) movers (.*) inert (.*)$', head).groups())
    tiles = [{'block': 'silicon-smelter', 'x': x, 'y': y} for x, y in smelters]
    tiles += [tile(t, m, movers) for t, m in zip(types.split(), movers)]
    links = [list(s) for s in smelters if s[1] not in (3, 6)] + [[t['x'], t['y']] for t in tiles if 'to' in t]
    tiles.append({'block': 'power-node', 'x': inert[0][0], 'y': inert[0][1], 'links': links})
    inlets = [{'item': i, 'x': movers[m][0], 'y': movers[m][1], 'from': SIDE[d], 'rate': r} for (m, d), i, r in zip(ports, ['coal', 'sand'], [6, 12])]
    # any choice of outlets
    for size in range(1, len(exits) + 1):
        for some in itertools.combinations(exits, size):
            outlets = [{'x': movers[m][0], 'y': movers[m][1], 'side': SIDE[d]} for m, d in some]
            prints.append((n, types, ports, some, {'name': f'{n}', 'tiles': tiles, 'inlets': inlets, 'outlets': outlets, 'nodes': [list(inert[0])], 'want': 6}))

SUPPLIES = [[], ['--supply', '1.2'], ['--supply', '1.5'], ['--coal', '3'], ['--sand', '1.8']]

if os.environ.get('SAVE'):  # only write the prints, for `sim2 cases`
    for i, p in enumerate(prints):
        json.dump(p[4], open(f"{os.environ['SAVE']}/{i:03}.json", 'w'))
    sys.exit()

if os.environ.get('ONLY'):  # numbers of candidates
    prints = [p for p in prints if str(p[0]) in os.environ['ONLY'].split(',')]

def run(p):
    """Exact supply; if no order comes back to a state exactly with less than full speed, the next supply too."""
    out = []
    with tempfile.NamedTemporaryFile('w', suffix='.json') as f:
        json.dump(p[4], f); f.flush()
        for supply in SUPPLIES:
            # the inlets are phase conveyors, some unlinked: only a phase conveyor outside can feed them
            r = subprocess.run([root + '/explore/sim2/target/release/sim2', 'drift', '--via', 'belt', '--ticks', os.environ.get('TICKS', '200000000'),
                '--limit', '2000', '--past-leaks', *supply, *sys.argv[1:], f.name], capture_output=True, text=True)
            lines = r.stdout.splitlines()
            if not lines: raise RuntimeError(r.stderr)
            out.append((lines[0].split(': ', 1)[-1], [l.strip() for l in lines[1:]]))
            if any('the same: ' in l for l in lines): break
    return p, out

total = collections.Counter()
with ThreadPoolExecutor(4) as pool:
    for (n, types, ports, some, _), out in pool.map(run, prints):
        kinds = {re.sub(r': \d+ in .*', '', v) for v in out[-1][1] if not v.startswith('for example')}
        settled = any('the same: ' in v for v in out[-1][1])
        total['settled: ' + ('coal or sand leaves for ever' if any(', repeats exactly' in k for k in kinds) else 'jams or runs slow for ever') if settled else 'OPEN'] += 1
        print(f'{n:3} ports {ports} outlets {list(some)} {types}')
        for head, verdicts in out:
            print('      ' + head + ''.join('\n        ' + v for v in verdicts))
print(f'{len({p[0] for p in prints})} candidates, {len(prints)} with a choice of outlets:', dict(total))
