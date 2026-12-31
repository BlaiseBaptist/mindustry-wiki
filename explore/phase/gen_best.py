# WeaverSize.bend and WeaverBest.bend from KilnSize.bend and KilnBest.bend of claude/bend2-metaglass (82b6d96): gen_best.py PATH/model
import os, sys
P = sys.argv[1]; O = os.path.dirname(os.path.abspath(__file__)) + '/../../model'
def r(s, a, b, n=1):
    assert s.count(a) == n, (s.count(a), a); return s.replace(a, b)
s = open(f'{P}/KilnSize.bend').read()
s = r(s, "Nat.is_eq(a0, 4n), a1, Nat.is_eq(a2, 120n), a3, Nat.is_eq(a4, 30n) && (U32.is_eq(a5, 17895698) && (U32.is_eq(a6, 536870912) && (Nat.is_eq(a7, 10n) && (Nat.is_eq(a8, 3n) && (L.same_nats(a9, [1n, 0n, 1n]) && (Nat.is_eq(a10, 1n)",
  "Nat.is_eq(a0, 6n), a1, Nat.is_eq(a2, 325n), a3, Nat.is_eq(a4, 120n) && (U32.is_eq(a5, 8947849) && (U32.is_eq(a6, 1073741824) && (Nat.is_eq(a7, 30n) && (Nat.is_eq(a8, 1n) && (L.same_nats(a9, [10n, 4n, 0n]) && (Nat.is_eq(a10, 2n)")
i = s.index("def used("); j = s.index("def granted(")
s = s[:i] + '''def used(+k: Nat, w: R.Rate, +h: Yes(Nat.is_lt(0n, R.num(w)))) -> Yes(Nat.is_lt(0n, R.num(L.times(R.Rate{1n+k, 0n}, w)))):
  match w:
    case R.Rate{n, p}:
      match n:
        case 0n:
          Empty.absurd(Yes(Nat.is_lt(0n, R.num(L.times(R.Rate{1n+k, 0n}, R.Rate{0n, p})))), M.clash(h))
        case 1n+m:
          {==}

''' + s[j:]
s = r(s, 'q, 0n, ok, used(w, want)', 'q, 0n, ok, used(9n, w, want)'); s = r(s, 'q, 2n, ok, used(w, want)', 'q, 1n, ok, used(3n, w, want)')
for a, b in (('L.bounds(ts), 2n)', 'L.bounds(ts), 1n)'), ('here(ins, 2n,', 'here(ins, 1n,'), ('here_as(ins, 2n,', 'here_as(ins, 1n,'), ('grid, n, 0n, 2n, x', 'grid, n, 0n, 1n, x'), ('grid, n, 2n, u', 'grid, n, 1n, u'),
             ('L.within(ins, 2n, S.nth_rate(bs, 2n)) && L.enough(ins, 2n, L.use(q, 2n))', 'L.within(ins, 1n, S.nth_rate(bs, 1n)) && L.enough(ins, 1n, L.use(q, 1n))')):
    assert a in s, a; s = s.replace(a, b)
s = s.replace('an inlet for lead, one for sand', 'an inlet for sand, one for thorium').replace('METAGLASS', 'PHASE FABRIC').replace('that makes metaglass', 'that makes phase fabric').replace('share w of the metaglass', 'share w of the phase fabric')
def names(s): return s.replace('Rs.kiln()', 'Rs.phase_weaver()').replace('metaglass', 'phase_fabric').replace('Kiln', 'Weaver').replace('kiln', 'weaver').replace('KILN', 'WEAVER')
s = names(s)
open(f'{O}/WeaverSize.bend', 'w').write(s)
b = open(f'{P}/KilnBest.bend').read()
b = names(b).replace('phase_fabric', 'phase fabric').replace('Rs.phase fabric', 'Rs.phase_fabric').replace('lead and sand', 'sand and thorium')
b = r(b, 'import ./WeaverRuns.bend as Q\n', ''); b = r(b, 'import ./WeaverAny.bend as Any', 'import ./WeaverAny.bend as Pa\nimport ./WeaverClose.bend as Any'); b = r(b, 'Any.weaver_any()', 'Pa.weaver_any()')
b = r(b, 'phase fabric up to 2 a second', 'phase fabric up to 1/2 a second'); b = r(b, 'up to 2 phase fabric a second', 'up to 1/2 phase fabric a second'); b = r(b, '# What one weaver makes a second: 2.', '# What one weaver makes a second: 1/2.'); b = r(b, 'R.Rate{2n, 0n}', 'R.Rate{1n, 1n}'); b = r(b, '131n', '338n')
open(f'{O}/WeaverBest.bend', 'w').write(b)
