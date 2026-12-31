#!/usr/bin/env python3
"""Writes src/MultiDuoRounds.bend and src/MultiDuoFill.bend: MultiFeed's and MultiFill's laws for any belt, with five visits an item instead of ten."""
import os, re
H = os.path.dirname(os.path.abspath(__file__))
def five(t):
    t = t.replace('10n', '5n').replace('10 *', '5 *').replace('+ 10', '+ 5').replace('ten_', 'five_').replace('_ten', '_five').replace('ten visits', 'five visits')
    return t.replace('M.Yes(Ro.pages(~Ro.ten, rs, rs))', 'Rises(rs)')
if __name__ == '__main__':
    s = open(f'{H}/src/MultiFeed.bend').read(); s = five(s[:s.index('def gives.at(')])
    i = s.index('def push_five('); j = s.find('\ndef ', i + 5); j = len(s) if j < 0 else j
    s = s[:i] + '''def Rises(+rs: +List<Ta.Page>) -> Data:
  M.Both(M.Yes(Qu.rises(rs, rs)), {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat})

def push_five(+rs: +List<Ta.Page>, +speed: U32, +most: Nat, +okT: M.Yes(Ta.pages_fine(rs, rs, speed, most, True{})), +okN: Rises(rs), +b: Li.Pos, +low: U32, +wt: Nat, k: Ta.K(rs, b, low, wt), +tk: M.Yes(Li.takes(b, low))) -> Ta.K(rs, Li.push(b), low, Nat.add(wt, 5n)):
  (+up, o) = okN
  Ta.k_more(rs, Li.push(b), low, 5n+wt, Nat.add(wt, 5n), Qu.k_rise(rs, speed, most, okT, o, up, b, low, wt, k, tk), @lin{{ 5 + wt <= wt + 5 }})
''' + s[j:]
    s = re.sub(r'(import \./MultiOne\.bend as On\n)', r'\1import ./MultiQuickUp.bend as Qu\n', s).replace('import ./MultiRows.bend as Ro\n', '')
    open(f'{H}/src/MultiDuoRounds.bend', 'w').write(s.replace('explore/multi/fill.py', 'explore/multi/gen_duo_five.py and fill.py'))
    s = five(open(f'{H}/src/MultiFill.bend').read()).replace('import ./MultiFeed.bend as Fe', 'import ./MultiDuoRounds.bend as Fe')
    open(f'{H}/src/MultiDuoFill.bend', 'w').write(s.replace('explore/multi/fill.py', 'explore/multi/gen_duo_five.py and fill.py'))
