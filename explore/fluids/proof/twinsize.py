"""Prints explore/fluids/proof/twinsize.src from podsize.end: python3 explore/fluids/proof/twinsize.py > explore/fluids/proof/twinsize.src"""
import os
here = os.path.dirname(os.path.abspath(__file__))
s = open(os.path.join(here, 'podsize.end')).read()
i, j = s.index('#= Dry = '), s.index('# EVERY PRINT THAT MAKES COAL')
body = s[i:j]
for a, b in [('def print_least(+z', 'def print_twelve(+z'), ('+h: Yes(L.legal($Dry, $Ask))) -> T.Le(8n,', '+h: Yes(L.legal($Dry, $Ask)), +both: T.Le(2n, X.held(0n, ts))) -> T.Le(12n,'),
             ('Fz.summed(2n, ts, ps, F.area_of($Box), sd, M.fst(T.Le(1n, X.held(0n, ts)), Yes(L.needs_power(ts)), pw),', 'summed(ts, ps, F.area_of($Box), sd, both,'),
             (': T.Le(7n, F.area_of($Box))}', ': T.Le(11n, F.area_of($Box))}'), ('T.Le(8n, _)', 'T.Le(12n, _)'), ('T.Le(7n, _)', 'T.Le(11n, _)'), ('Fz.seven(', 'eleven('),
             ('leaves(', 'Ps.leaves('), ('piped(', 'Ps.piped('), ('sides(', 'Ps.sides('), ('powers(', 'Ps.powers(')]:
    assert a in body, a
    body = body.replace(a, b)
cases = ''
for w in range(2, 6):
    for h in range(2, 6):
        if w * h < 12:
            cases += f'    case {w}n {h}n:\n      Empty.absurd(T.Le(12n, {w*h}n), M.clash(c))\n' if w * h < 11 else ''
kinds = 'Node Large Conveyor Titanium Armored Plastanium Junction Bridge Phase Sorter Inverted Router Distributor Overflow Underflow Unloader Driver Void'.split()
top = open(os.path.join(here, 'twinsize.top')).read().replace('KINDS', '\n'.join(f'    case G.{k}{{}}:\n      A.zero_le(M.ones(Z.kind(0n, G.{k}{{}})))' for k in kinds))
print(top + body + open(os.path.join(here, 'twinsize.end')).read(), end='')
