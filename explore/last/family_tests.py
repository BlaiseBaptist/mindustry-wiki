#!/usr/bin/env python3
"""Writes tests/model/last_familyN.bend: designs in shuffled orders with a trail, refuted by family_fails for every request, copy count
and inlet rate.

usage: family_tests.py leak.txt TRAILS SEED   (from the top of the repository; TRAILS is the output of trails.py with that SEED)
"""
import re, sys
import cases
HEAD = '''# Law test for model/LastFamily.bend: a design with a trail never works. Written by explore/last/family_tests.py.
import Base
import ../../model/Blocks.bend as B
import ../../model/Game.bend as Game
import ../../model/Last.bend as Last
import ../../model/LastFamily.bend as F
import ../../model/LastSplit.bend as S
import ../../model/Law.bend as L
import ../../model/Machine.bend as M
import ../../model/Ports.bend as P
import ../../model/Rate.bend as Rate

'''
leak, trails, seed = sys.argv[1:4]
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
    open(f'tests/model/last_family{n+1}.bend','w').write(HEAD + f'''# {l.split(" | ")[0]}, shuffled
def d(+a: Rate.Rate, +b: Rate.Rate) -> B.Design:
  {d}

def trail() -> S.Trail:
  S.Trail{{B.Luck{{[{luck}], []}}, {k}n, [{path}]}}

def rushed(+a: Rate.Rate, +b: Rate.Rate) -> M.Yes(S.rushed(d(a, b), trail())):
  {{==}}

def never(+q: Rate.Request, +n: Nat, +a: Rate.Rate, +b: Rate.Rate, +four: Last.Needs_four(q, n), w: L.works(q, d(a, b), n)) -> Empty:
  F.family_fails(q, d(a, b), n, (trail(), rushed(a, b)), four, w)
''')
