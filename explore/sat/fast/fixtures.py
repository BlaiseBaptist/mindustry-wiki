"""tests/fixtures/banks JSON -> config lines for the Rust tools (stdin of `fixtures`)."""
import json, sys
from fractions import Fraction
SIDES = ['east', 'north', 'west', 'south']


def line(d):
    X = max(t['x'] + (2 if 'smelter' in t['block'] else 1) for t in d['tiles'])
    Y = max(t['y'] + (2 if 'smelter' in t['block'] else 1) for t in d['tiles'])
    g = {}
    for t in d['tiles']:
        x, y = t['x'], t['y']
        if 'smelter' in t['block']:
            for a in (0, 1):
                for b in (0, 1): g[x + a, y + b] = 's'
            g[x, y] = 'S'
        elif 'node' in t['block']: g[x, y] = 'N'
        else: g[x, y] = '>^<v'[t['rot']]
    at = [(t['y'], t['x']) for t in d['tiles']]
    scan = sorted(at)
    fast = ['0'] * len(at)
    for t in d['tiles']:
        if 'titanium' in t['block']: fast[scan.index((t['y'], t['x']))] = '1'
    inl = []
    for i in d['inlets']:
        r = Fraction(str(i['rate'])) / 60
        inl.append('%d,%d,%d,%d,%d/%d' % (i['x'], i['y'], SIDES.index(i['from']), i['item'] == 'sand', r.numerator, r.denominator))
    return '/'.join(''.join(g.get((x, y), '.') for x in range(X)) for y in reversed(range(Y))) + '|' + ';'.join(inl) + '|' + ''.join(fast) + '|' + ','.join(str(scan.index(p)) for p in at)


if __name__ == '__main__':
    for f in sys.argv[1:]:
        d = json.load(open(f))
        print('%s # %s # 72000' % (f.split('banks/')[-1], line(d)))
