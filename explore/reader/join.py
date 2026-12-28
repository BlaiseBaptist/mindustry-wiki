"""Writes joined.json (two k5-7x4 prints, the second mirrored, as one 14x4) and Joined.bend."""
import json, os
H = os.path.dirname(os.path.abspath(__file__)); R = os.path.join(H, '../..')
d = json.load(open(R + '/tests/fixtures/banks/tricks/k5-7x4.json'))
T = [t for t in d['tiles'] if not t.get('outside')]
sz = lambda t: 2 if t['block'] == 'silicon-smelter' else 1
X, Y = min(t['x'] for t in T), min(t['y'] for t in T); W = max(t['x'] + sz(t) for t in T) - X
corner = {(t['x'], t['y']): sz(t) for t in T}
P = d['print']['ports']
own = {(t['x'], t['y']) for t in T}
outs = []
D = {'east': (1, 0), 'north': (0, 1), 'west': (-1, 0), 'south': (0, -1)}
for o in d['outlets']:      # the block of the print behind the belt outside
    x, y = o['x'], o['y']; a, b = D[o['side']]
    while (x, y) not in own: x, y = x - a, y - b
    outs.append((x, y, o['side']))
def copy(m):
    def f(x, y, s=1): x, y = x - X, y - Y; return ((2 * W - x - s) if m else x, y)
    side = lambda s: {'east': 'west', 'west': 'east'}.get(s, s) if m else s
    ts = []
    for t in T:
        u = dict(t); u['x'], u['y'] = f(t['x'], t['y'], sz(t))
        if m and t['rot'] % 2 == 0 and 'conveyor' in t['block']: u['rot'] = 2 - t['rot']
        if 'links' in t: u['links'] = [f(a, b, corner[a, b]) for a, b in t['links'] if (a, b) in corner]
        if 'to' in t: u['to'] = f(*t['to'])
        ts.append(u)
    ins = [dict(item=i['item'], x=f(i['x'], i['y'])[0], y=i['y'] - Y, **{'from': side(i['from'])}, rate=i['rate']) for i in P]
    return ts, ins, [dict(x=f(x, y)[0], y=y - Y, side=side(s)) for x, y, s in outs], [[t['x'], t['y']] for t in ts if t['block'] == 'power-node']
a, b = copy(False), copy(True)
# sim2 joins the grid to one node only, so two nodes outside stand for the grid and reach both.
N, M = a[3][0], b[3][0]
grid = [dict(block='power-node', x=3, y=-2, rot=0, links=[N], outside=True), dict(block='power-node', x=8, y=-2, rot=0, links=[M, [3, -2]], outside=True)]
j = dict(name='joined', tiles=a[0] + b[0] + grid, inlets=a[1] + b[1], outlets=a[2] + b[2], nodes=[[3, -2]], want=15)
json.dump(j, open(H + '/joined.json', 'w'), indent=1)
B = {'silicon-smelter': 'Smelter', 'power-node': 'Node', 'conveyor': 'Conveyor', 'titanium-conveyor': 'Titanium', 'unloader': 'Unloader', 'inverted-sorter': 'Inverted', 'sorter': 'Sorter', 'overflow-gate': 'Overflow', 'underflow-gate': 'Underflow', 'phase-conveyor': 'Phase', 'armored-conveyor': 'Armored'}
rot = ['East', 'North', 'West', 'South']; cap = str.capitalize
def tile(t):
    i = 'Some{M.%s{}}' % cap(t['item']) if t.get('item') else 'None{}'
    to = 'Some{Game.Link{%dn, %dn}}' % tuple(t['to']) if t.get('to') else 'None{}'
    return 'B.Tile{B.%s{}, %dn, %dn, Game.%s{}, %s, %s, [%s]}' % (B[t['block']], t['x'], t['y'], rot[t['rot']], i, to, ', '.join('Game.Link{%dn, %dn}' % tuple(l) for l in t.get('links', [])))
s = open(H + '/Cases.bend').read(); s = s[:s.index('# k2-2x6-85 of the search')]
s += '\n# Two k5-7x4 prints, one mirrored, as one print for k = 10: two inlets of each item.\ndef joined() -> B.Design:\n  B.Design{B.Layout{14n, 4n, [\n      ' + ',\n      '.join(map(tile, a[0] + b[0])) + ']},\n    [' + ',\n     '.join('P.Inlet{%dn, %dn, Game.%s{}, M.%s{}, halves(%dn)}' % (i['x'], i['y'], cap(i['from']), cap(i['item']), round(2 * i['rate'])) for i in j['inlets']) + '],\n    [' + ', '.join('P.Outlet{%dn, %dn, Game.%s{}}' % (o['x'], o['y'], cap(o['side'])) for o in j['outlets']) + '],\n    [Game.Link{%dn, %dn}, Game.Link{%dn, %dn}]}\n' % tuple(N + M)
s += '''
# k1-2x4-145 of the search: runs for ever at 1.5 and 3 a second, jams at 5 percent more.
def tight(c: R.Rate, s: R.Rate) -> B.Design:
  B.Design{B.Layout{2n, 4n, [at(B.Smelter{}, 0n, 1n, Game.East{}), set(B.Inverted{}, 0n, 0n, M.Coal{}),
      at(B.Router{}, 1n, 0n, Game.East{}), at(B.Conveyor{}, 0n, 3n, Game.East{}), at(B.Node{}, 1n, 3n, Game.East{})]},
    [P.Inlet{1n, 0n, Game.South{}, M.Coal{}, c}, P.Inlet{0n, 0n, Game.South{}, M.Sand{}, s}],
    [P.Outlet{0n, 0n, Game.West{}}], [Game.Link{1n, 3n}]}

def main() -> IO(Unit):
  do IO<Unit>:
    show("joined 14x4, budgets 15 and 30", joined(), ask(30n, 30n, 60n), M.Float{}, 2400n)
    show("joined 14x4, budgets 31 and 31", joined(), ask(30n, 62n, 62n), M.Nominal{}, 2400n)
    show("joined 14x4, budgets 31 and 31, twice as long", joined(), ask(30n, 62n, 62n), M.Nominal{}, 4800n)
    show("joined 14x4 under Float", joined(), ask(30n, 62n, 62n), M.Float{}, 4800n)
    show("P11 print at 1.5 and 3", tight(halves(3n), halves(6n)), ask(3n, 3n, 6n), M.Float{}, 9600n)
    show("P11 print at 5 percent more", tight(R.Rate{63n, 39n}, R.Rate{63n, 19n}), ask(3n, 4n, 7n), M.Float{}, 9600n)
'''
open(H + '/Joined.bend', 'w').write(s)
