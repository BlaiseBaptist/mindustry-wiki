#!/usr/bin/env python3
"""Looks for a trail with LastSplit.rushed itself (explore/last/trails.py of claude/bend2-last) in listed views. Computed, not proved.

usage: BEND=.../bend set_sorter_real.py LAST LIST OUT [coal|sand]
LAST: a tree of claude/bend2-last. LIST: lines of set_sorter.py's lists, each with "| under [tiles]" for the underflow gates.
With coal or sand each sorter with an item set is replaced by the unset one that does the same to that item. A trail of that
item then is just what a wider law for set sorters could use. Prints how many have a trail; OUT has one line for each.
"""
import collections, os, re, subprocess, sys
last = sys.argv[1]; sys.path.insert(0, f'{last}/explore/last'); sys.path.insert(1, os.path.dirname(os.path.abspath(__file__)))
import trails, set_sorter as V
R = ['East', 'North', 'West', 'South']; I = {1: 'Coal', 2: 'Sand', 4: 'Silicon'}
def design(l, item):
    head, under = l.rsplit('| under ', 1); under = set(map(int, re.findall(r'\d+', under)))
    w, t, ports, _ = V.parse(head.rstrip().rstrip('|'), None); pos, _s = V.strip(w); ov = V.OV[w]; ts = []; pw = [(x, 0) for x in ov]
    ts += [f'B.Tile{{B.Smelter{{}}, {x}n, 0n, Game.East{{}}, None{{}}, None{{}}, []}}' for x in ov]
    for j, (k, a) in enumerate(t):
        x, y = pos[j]; d = 0; it = 'None{}'; to = 'None{}'
        if k == 'Inert': node = (x, y); continue
        if k == 'Hub': b = 'Router'
        elif k == 'Gate': b = 'Underflow' if j in under else 'Overflow'
        elif k == 'Unl': b = 'Unloader'; it = 'None{}' if a[0] == '7' else 'Some{M.%s{}}' % I[int(a[0])]
        elif k == 'Sort':
            s = int(a[0])
            if item and s not in (0, 7): s = 7 if s & item else 0
            b = 'Sorter' if s in (0, 1, 2, 4) else 'Inverted'; s = s if b == 'Sorter' else 7 - s
            it = 'Some{M.%s{}}' % I[s] if s else 'None{}'
        elif k in ('End', 'Link'):
            b = 'Phase' if a[0] == 'true' else 'Bridge'
            if b == 'Phase': pw.append((x, y))
            if k == 'Link': to = 'Some{Game.Link{%dn, %dn}}' % pos[int(a[1])]
        else: sys.exit('not in the list: ' + k)
        ts.append(f'B.Tile{{B.{b}{{}}, {x}n, {y}n, Game.{R[d]}{{}}, {it}, {to}, []}}')
    ts.append(f'B.Tile{{B.Node{{}}, {node[0]}n, {node[1]}n, Game.East{{}}, None{{}}, None{{}}, [%s]}}' % ', '.join('Game.Link{%dn, %dn}' % p for p in pw))
    ins = [f'P.Inlet{{{pos[j][0]}n, {pos[j][1]}n, Game.{R[d]}{{}}, M.{I[v]}{{}}, Rate.Rate{{0n, 0n}}}}' for j, d, v in ports if v != 4]
    outs = [f'P.Outlet{{{pos[j][0]}n, {pos[j][1]}n, Game.{R[d]}{{}}}}' for j, d, v in ports if v == 4]
    return 'B.Design{B.Layout{11n, 2n, [%s]}, [%s], [%s], [Game.Link{%dn, %dn}]}' % (', '.join(ts), ', '.join(ins), ', '.join(outs), *node)
if __name__ == '__main__':
    item = {'coal': 1, 'sand': 2}.get(sys.argv[4]) if len(sys.argv) > 4 else 0
    ls = open(sys.argv[2]).read().splitlines(); out = os.path.abspath(sys.argv[3]); f = f'{last}/explore/last/zz_{os.path.basename(out)}.bend'; exe = out + '.exe'
    open(f, 'w').write(trails.source([design(l, item) for l in ls]))
    r = subprocess.run([os.environ['BEND'], f, '-o', exe], capture_output=True, text=True); os.remove(f)
    if not os.path.exists(exe): sys.exit((r.stdout + r.stderr)[-3000:])
    r = subprocess.run([exe], capture_output=True, text=True); os.remove(exe)
    got = re.findall(r'None\{\}|Some\{\[.*?\]\}', r.stdout.replace('\n', ' '))
    if len(got) != len(ls): sys.exit((r.stdout + r.stderr)[-3000:])
    with open(out, 'w') as o:
        for g, l in zip(got, ls): o.write((' '.join(f'{a}:{c}' for a, c in re.findall(r'Hop\{(\d+)n?, (\d+)n?\}', g)) or 'none').ljust(40) + ' ' + l + '\n')
    print(sys.argv[3], len(ls), dict(collections.Counter('trail' if g != 'None{}' else 'none' for g in got)))
