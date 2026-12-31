"""Turns a print of tests/fixtures/banks (JSON) into the text of a Table.Print.
usage: bank.py NAME FILE [COST]   prints `def NAME() -> Tb.Print` in Bend
Belts outside the print are left out; an inlet or outlet on one moves to the print's own tile."""
import json, sys
NAMES = {'silicon-smelter': 'Smelter', 'power-node': 'Node', 'conveyor': 'Conveyor', 'titanium-conveyor': 'Titanium', 'armored-conveyor': 'Armored',
  'sorter': 'Sorter', 'inverted-sorter': 'Inverted', 'overflow-gate': 'Overflow', 'underflow-gate': 'Underflow', 'phase-conveyor': 'Phase',
  'junction': 'Junction', 'router': 'Router', 'unloader': 'Unloader', 'bridge-conveyor': 'Bridge'}
ROT = ['East', 'North', 'West', 'South']; SIDE = ['east', 'north', 'west', 'south']; D = [(1, 0), (0, 1), (-1, 0), (0, -1)]
def text(name, d, cost=None):
    ins = [t for t in d['tiles'] if not t.get('outside')]; out = {(t['x'], t['y']): t for t in d['tiles'] if t.get('outside')}
    size = lambda t: 2 if t['block'] == 'silicon-smelter' else 1
    x0 = min(t['x'] for t in ins); y0 = min(t['y'] for t in ins); w = max(t['x'] + size(t) for t in ins) - x0; h = max(t['y'] + size(t) for t in ins) - y0
    L = lambda x, y: 'Game.Link{%dn, %dn}' % (x - x0, y - y0); own = {(t['x'], t['y']) for t in ins}
    def move(p, back):
        t = out.get((p['x'], p['y']))
        if t is None: return p['x'], p['y']
        dx, dy = D[t['rot']]; s = -1 if back else 1; return p['x'] + s * dx, p['y'] + s * dy
    r = []
    for t in ins:
        item = 'Some{M.%s{}}' % t['item'].capitalize() if t.get('item') else 'None{}'
        links = '[%s]' % ', '.join(L(*l) for l in t.get('links', []) if tuple(l) in own)
        to = 'Some{%s}' % L(*t['to']) if t.get('to') else 'None{}'
        r.append('      B.Tile{B.%s{}, %dn, %dn, Game.%s{}, %s, %s, %s}' % (NAMES[t['block']], t['x'] - x0, t['y'] - y0, ROT[t['rot']], item, to, links))
    I = []
    for p in sorted(d['inlets'], key=lambda p: p['item']):
        x, y = move(p, False); I.append('P.Inlet{%dn, %dn, Game.%s{}, M.%s{}, R.Rate{0n, 0n}}' % (x - x0, y - y0, p['from'].capitalize(), p['item'].capitalize()))
    O = []
    for p in d['outlets']:
        x, y = move(p, True); O.append('P.Outlet{%dn, %dn, Game.%s{}}' % (x - x0, y - y0, p['side'].capitalize()))
    c = cost or d.get('print', {}).get('cost') or 0
    return 'def %s() -> Tb.Print:\n  Tb.Print{%dn, %dn, B.Design{B.Layout{%dn, %dn, [\n%s]},\n    [%s],\n    [%s],\n    [%s]}}\n' % (name, w * h, c, w, h, ',\n'.join(r), ',\n     '.join(I), ',\n     '.join(O), ', '.join(L(*n) for n in d['nodes'] if tuple(n) in own))
if __name__ == '__main__': print(text(sys.argv[1], json.load(open(sys.argv[2])), int(sys.argv[3]) if len(sys.argv) > 3 else None))
