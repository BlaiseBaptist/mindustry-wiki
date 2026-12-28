"""Find and check a witness for one print given as rows (top first).
  python3 adhoc.py K 'row / row / ...' [max_tries] [speed_bits] [random_orders]"""
import json
import sys
from search import Print, simulate
from replay import check


def parse(rows):
    rows = rows.split(' / ')
    w, h = len(rows[0]), len(rows)
    blocks = []
    for r, row in enumerate(rows):
        y = h - 1 - r
        for x, ch in enumerate(row):
            if ch == 'S':
                blocks.append(('S', x, y, 0))
            elif ch == 'N':
                blocks.append(('N', x, y, 0))
            elif ch in '>^<v':
                blocks.append(('B', x, y, '>^<v'.index(ch)))
    return Print(sorted(blocks), w, h)


if __name__ == '__main__':
    k = int(sys.argv[1])
    p = parse(sys.argv[2])
    a = [int(x) for x in sys.argv[3:]] + [5000, 8, 6][len(sys.argv) - 3:]
    wit, tries, complete, reasons = simulate(p, k, dict(max_tries=a[0], speed_bits=a[1], random_orders=a[2]))
    out = dict(grid=sys.argv[2], tries=tries, witness=wit)
    if wit:
        out['blocks'] = p.blocks
        out['check'] = check(p, wit, k, 36000)
    else:
        out['reasons'] = reasons
    print(json.dumps(out))
