"""tests/fixtures/banks/tricks JSON -> the text form `small check` reads."""
import json, sys
D = ((1, 0), (0, 1), (-1, 0), (0, -1)); SIDES = ['east', 'north', 'west', 'south']; IT = {'sand': 0, 'coal': 1, 'silicon': 2}
for f in sys.argv[1:]:
    d = json.load(open(f)); T = [t for t in d['tiles'] if not t.get('outside')]
    out = {(t['x'], t['y']): t for t in d['tiles'] if t.get('outside')}
    X, Y = min(t['x'] for t in T), min(t['y'] for t in T)
    sz = lambda t: 2 if t['block'] == 'silicon-smelter' else 1
    W, H = max(t['x'] + sz(t) for t in T) - X, max(t['y'] + sz(t) for t in T) - Y
    sm = [(t['x'] - X, t['y'] - Y) for t in T if t['block'] == 'silicon-smelter']
    mv = [t for t in T if t['block'] not in ('silicon-smelter', 'power-node')]
    idx = {(t['x'], t['y']): i for i, t in enumerate(mv)}
    ty = []
    for t in mv:
        b, i = t['block'], IT.get(t.get('item'), 3)
        ty.append('%d %d ' % (t['x'] - X, t['y'] - Y) + {'conveyor': 'belt 0 %d' % t['rot'], 'titanium-conveyor': 'belt 1 %d' % t['rot'], 'armored-conveyor': 'belt 2 %d' % t['rot'], 'plastanium-conveyor': 'belt 3 %d' % t['rot'],
            'junction': 'junction', 'router': 'router', 'overflow-gate': 'gate 0', 'underflow-gate': 'gate 1', 'sorter': 'sorter %d 0' % i, 'inverted-sorter': 'sorter %d 1' % i, 'unloader': 'unloader %d' % i,
            'bridge-conveyor': 'span 0 %d' % (idx[tuple(t['to'])] if t.get('to') else 99), 'phase-conveyor': 'span 1 %d' % (idx[tuple(t['to'])] if t.get('to') else 99)}[b])
    if 'print' in d: P = [(i['item'], i['x'], i['y'], i['from']) for i in d['print']['ports']]
    else:            # the inlet is the first block of the print on the way in
        P = []
        for i in d['inlets']:
            x, y, s = i['x'], i['y'], SIDES.index(i['from'])
            for _ in range(4):
                if (x, y) in idx: break
                x, y = x - D[s][0], y - D[s][1]
            P.append((i['item'], x, y, i['from']))
    ports = {i: (idx[x, y], SIDES.index(s)) for i, x, y, s in P}
    print(f.split('/')[-1], '%d %d' % (W, H), ' '.join('%d %d' % s for s in sm), ';'.join(ty), '%d %d %d %d' % (ports['coal'] + ports['sand']), sep='|')
