#!/usr/bin/env python3
"""Writes tests/model/last_familyN.bend: designs in shuffled orders with a trail, refuted by family_fails for every request, copy count
and inlet rate.

usage: BEND=.../bend family_tests.py leak.txt TRAILS SEED   (from the top of the repository; TRAILS is the output of trails.py with that SEED)
"""
import os, re, subprocess, sys
import cases
HEAD = '''# Law test for model/LastFamily.bend: a design with a trail never works. Written by explore/last/family_tests.py.
import Base
import ../../model/Blocks.bend as B
import ../../model/Game.bend as Game
import ../../model/Last.bend as Last
import ../../model/LastFamily.bend as F
import ../../model/LastGiven.bend as G
import ../../model/LastSplit.bend as S
import ../../model/Law.bend as L
import ../../model/Machine.bend as M
import ../../model/Ports.bend as P
import ../../model/Rate.bend as Rate

'''
leak, trails, seed = sys.argv[1:4]

def show(text, n):
    """Runs main and gives what it prints, with the short module names."""
    f = f'tests/model/family_tmp{n}.bend'; open(f,'w').write(''.join(l for l in HEAD.splitlines(True) if 'LastFamily' not in l and 'LastGiven' not in l) + text)
    exe = os.path.abspath(f[:-5] + '.exe'); r = subprocess.run([os.environ['BEND'], f, '-o', exe], capture_output=True, text=True); os.remove(f)
    if not os.path.exists(exe): sys.exit(r.stdout[-1500:] + r.stderr[-1500:])
    r = subprocess.run([exe], capture_output=True, text=True); os.remove(exe)
    o = r.stdout.strip().split('\n')[0]
    for m,a in re.findall(r'model/(\w+)\.bend as (\w+)', HEAD): o = re.sub(r'(?:\.\./)*model/%s\.' % m, a + '.', o)
    if '{' not in o: sys.exit(r.stdout[-1500:] + r.stderr[-1500:])
    return o

def split(s):
    out = []; d = b = 0
    for i,c in enumerate(s):
        if c in '{[(': d += 1
        elif c in '}])': d -= 1
        elif c == ',' and d == 0: out.append(s[b:i].strip()); b = i+1
    return out + [s[b:].strip()]

rows = [l.rstrip('\n') for l in open(trails)]
picks = [r for r in rows if not r.startswith('none')]
picks = [picks[1], picks[-1]]
for n, r in enumerate(picks):
    l = next(l for l in open(leak) if l.rstrip('\n') == r[r.index('('):]); d = cases.changed(l, seed)
    hops = [tuple(map(int, h.split(':'))) for h in r[:r.index('(')].split()]
    a = iter('ab'); d = re.sub(r'Rate\.Rate\{0n, 0n\}', lambda m: next(a), d)
    codes = dict(hops); luck = ', '.join('B.Row{[%s]}' % (f'{codes[i]}n' if i in codes else '') for i in range(max(codes)+1))
    path = ', '.join(f'{i}n' for i,_ in hops)
    # which feed starts the trail: tried in order
    k = int(sys.argv[4+n]) if len(sys.argv) > 4+n else 0
    base = f'''# {l.split(" | ")[0]}, shuffled
def d(+a: Rate.Rate, +b: Rate.Rate) -> B.Design:
  {d}

def trail() -> S.Trail:
  S.Trail{{B.Luck{{[{luck}], []}}, {k}n, [{path}]}}

'''
    z = 'Rate.Rate{0n, 0n}'
    box = show(base + f'''type Box is Data:
  Box{{d: B.Design, s: B.Site, p: B.Plant}}

def main() -> Box:
  Box{{Last.filled(d({z}, {z})), B.site(Last.filled(d({z}, {z}))), B.compile(S.job_of(d({z}, {z}), S.luck_of(trail())))}}
''', n)
    full, site, plant = split(box[box.index('{')+1:-1])
    open(f'tests/model/last_family{n+1}.bend','w').write(HEAD + base + f'''def full() -> B.Design:
  {full}

def site() -> B.Site:
  {site}

def plant() -> B.Plant:
  {plant}

def is_full(+a: Rate.Rate, +b: Rate.Rate) -> {{full() == Last.filled(d(a, b)) : B.Design}}:
  {{==}}

def is_site() -> {{site() == B.site(full()) : B.Site}}:
  {{==}}

def is_plant() -> {{plant() == B.plant_of(site(), M.Nominal{{}}, S.luck_of(trail())) : B.Plant}}:
  {{==}}

def runs() -> M.Yes(S.rushes(60n, S.parts_of(plant()), S.feeds_of(plant()), trail())):
  {{==}}

def never(+q: Rate.Request, +n: Nat, +a: Rate.Rate, +b: Rate.Rate, +four: Last.Needs_four(q, n), w: L.works(q, d(a, b), n)) -> Empty:
  F.family_fails(q, d(a, b), n, (trail(), G.given(d(a, b), trail(), full(), site(), plant(), is_full(a, b), is_site(), is_plant(), runs())), four, w)
''')
