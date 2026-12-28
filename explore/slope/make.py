#!/usr/bin/env python3
"""explore/window/bound/make.py of branch claude/bend-window2 with the one row changed that fails under
model/Law.bend (marked CHANGED; AUDIT.md says why). Needs scipy; check.py checks the certificate without it.
  python3 make.py > slope.cert
  --drop NAME[,NAME]                  leave rows out, to see what each one is worth"""
import re, sys
from fractions import Fraction as Q

COST = {}                      # tiles each unknown stands for
def tiles(cost, names):
    for n in names.split(): COST[n] = cost

tiles(4, 'k'); tiles(1, 'node')
tiles(1, 'L E Vf Vo Vs DO DB DS X Uo Us N IEc IEs'); tiles(9, 'Mt Mr')

ROWS = []                      # (name, {unknown: coefficient}, constant): expression >= 0
def expr(s):
    c, const = {}, Q(0)
    for sign, num, var in re.findall(r'([+-]?)\s*(\d+(?:/\d+)?)?\s*\*?\s*([A-Za-z]\w*)?', s):
        if not num and not var: continue
        v = Q(num or 1) * (-1 if sign == '-' else 1)
        if var: c[var] = c.get(var, 0) + v
        else: const += v
    return c, const
def row(name, s):
    big, small = s.split('>=')
    (a, x), (b, y) = expr(big), expr(small)
    ROWS.append((name, {v: a.get(v, 0) - b.get(v, 0) for v in {**a, **b}}, x - y))

# power
row('nodes', '14 node >= k + 1')
# what every smelter needs
row('coal', 'cE + cI + cV + cO + cB + cM + cU >= 3/2 k')
row('sand', 'sE + sI + sV + sO + sB + sM + sU >= 3 k')
row('silicon', 'gL + gV + gS + gX + gB + gN + gU + gM >= k')
# one contact gives a smelter no more useful coal or sand than it burns
for c, o in (('E', 'oE'), ('V', 'Vf'), ('O', 'oO'), ('B', 'oB'), ('M', 'oM')):
    row('coal-' + c, f'3/2 {o} >= c{c}'); row('sand-' + c, f'3 {o} >= s{c}')
row('coal-I', '3/2 oIc >= cI'); row('sand-I', '3 oIs >= sI')
# inlets: one item each, 30/s, counts from rule P10
row('inlets-coal', 'IEc + ILc + IVc + IDc >= 1/20 k'); row('inlets-sand', 'IEs + ILs + IVs + IDs >= 1/10 k')
row('inlets-coal-max', '1/20 k + 1 >= IEc + ILc + IVc + IDc'); row('inlets-sand-max', '1/10 k + 1 >= IEs + ILs + IVs + IDs')
# only the last inlet of an item may run at 11/s or less and be something else than a phase conveyor
row('small-coal', '1 >= IVc + IDc'); row('small-sand', '1 >= IVs + IDs')
# sides
row('sides-E', '3 E >= oE + eD + eM')
row('edge-Ic', '2 IEc >= oIc'); row('edge-Is', '2 IEs >= oIs')  # an edge tile touches two smelters at most
row('sides-Ic', '3 IEc >= oIc + icD + icM'); row('sides-Is', '3 IEs >= oIs + isD + isM')
row('sides-L', '3 L >= gL + hL + qL')
row('sides-V', '3 Vf + 3 Vo + 3 Vs >= gV + hV + qV'); row('front-V', '3 Vo + 3 Vs >= gV')
row('front-Vo', 'Vo >= vD + vM')
row('sides-Mt', '12 Mt >= gM + hM + qM'); row('sides-Mr', '12 Mr >= oM + mD + mM')
# coal and sand have to come from somewhere: contacts from mover to mover
row('heads', 'eM + icM + isM + vM + uM + mM + wO + wB + ILc + ILs + IVc + IVs >= hL + hV + hM')
row('head-L', 'hL >= E'); row('head-V', 'hV >= Vf + Vo'); row('head-M', 'hM + hL >= Mr'); row('inlet-L', 'hL >= ILc + ILs'); row('inlet-V', 'hV >= IVc + IVs')
row('into-D', 'eD + icD + isD + vD + uD + mD + IDc + IDs >= aO + aB')
row('inlet-D', 'aO + aB >= IDc + IDs')
# clusters of splitters (sorters, gates, routers, junctions, distributors)
row('sides-DO', '2 DO + 2 yO >= oO + aO + wO'); row('count-DO', 'DO >= yO'); row('in-DO', 'aO >= yO')
row('sides-DB', '2 DB + 2 yB >= tB + aB + bB + nB'); row('count-DB', 'DB >= yB'); row('in-DB', 'aB + nB >= yB')  # CHANGED from aB >= yB: an unset unloader brings ore and silicon in through one side
row('out-DB', 'bB >= yB')
row('ore-DB', 'tB >= oB'); row('silicon-DB', 'tB >= gB'); row('w-DB', 'bB >= wB')
row('sides-DS', '2 DS + yS >= gS + qS'); row('count-DS', 'DS >= yS')
row('sides-X', '2 X >= gX + nX')
# unloaders: 11 moves a second, four sides
row('need-N', 'nX + nB >= N'); row('three-N', '3 N >= gN')
row('need-Us', 'qL + qV + qS + qM >= Us'); row('three-Us', '3 Us >= gU')
row('rate-U', '11 Uo + 11 N >= cU + sU + 3/2 gN + fuD + fuM'); row('rate-Us', '11 Us >= 3/2 gU')
row('rate-N', '11 N >= 3/2 gN')
row('uD', '4 Uo + 4 N >= uD + uM')
# flows
row('rate-L', '40 L >= cE + sE + feD + feM'); row('rate-E', '60 E >= cE + sE + feD + feM')
row('rate-Ic', '30 IEc >= cI + ficD + ficM'); row('rate-Is', '30 IEs >= sI + fisD + fisM')
row('rate-Vf', '11 Vf >= cV + sV'); row('rate-vD', '11 vD >= fvD'); row('rate-vM', '11 vM >= fvM')
row('rate-Mt', '36 Mt >= cM + sM + fmD + fmM'); row('rate-Mr', '60 Mr >= cM + sM + fmD + fmM')
for c, a, r in (('feD', 'eD', 60), ('ficD', 'icD', 30), ('fisD', 'isD', 30), ('fuD', 'uD', 11), ('fmD', 'mD', 60),
                ('feM', 'eM', 60), ('ficM', 'icM', 30), ('fisM', 'isM', 30), ('fuM', 'uM', 11), ('fmM', 'mM', 60)):
    row('rate-' + c, f'{r} {a} >= {c}')
row('through-D', 'feD + ficD + fisD + fvD + fuD + fmD + 30 IDc + 30 IDs >= cO + sO + cB + sB + fwD')
row('through-M', 'feM + ficM + fisM + fvM + fuM + fmM + fwD + 30 ILc + 30 ILs + 30 IVc + 30 IVs >= cE + sE + feD + feM + cV + sV + fvD + fvM + cM + sM + fmD + fmM')

def program(drop):
    rows = [r for r in ROWS if r[0] not in drop]
    names = sorted({v for r in rows for v in r[1]} | set(COST), key=lambda v: (v != 'k', v))
    return rows, names

def solve(rows, names, k, whole=False):
    import numpy as np
    from scipy.optimize import linprog, milp, LinearConstraint, Bounds
    A = np.array([[float(r[1].get(v, 0)) for v in names] for r in rows]); b = np.array([-float(r[2]) for r in rows])
    c = np.array([float(COST.get(v, 0)) for v in names]); lo = np.zeros(len(names)); hi = np.full(len(names), np.inf); lo[0] = hi[0] = k
    if whole:
        flow = np.array([0 if re.match(r'[cs](E|I|V|O|B|M|U)$|f', v) else 1 for v in names])
        return milp(c, constraints=LinearConstraint(A, b, np.inf), bounds=Bounds(lo, hi), integrality=flow)
    return linprog(c, A_ub=-A, b_ub=-b, bounds=list(zip(lo, hi)), method='highs-ds')

def certificate(rows, names):
    """Multipliers as fractions: solve the dual with a small margin on every column, then round."""
    import numpy as np
    from scipy.optimize import linprog
    A = np.array([[float(r[1].get(v, 0)) for v in names] for r in rows]); b = np.array([-float(r[2]) for r in rows])
    cost = np.array([float(COST.get(v, 0)) for v in names]); unit = 10**8; margin = np.full(len(names), 1e-6)
    # maximise rho = 4 - (A^T y)_k, and only then the constant
    for _ in range(20):
        s = linprog(A[:, 0] - 1e-6 * b, A_ub=A[:, 1:].T, b_ub=(cost - margin)[1:], bounds=(0, None), method='highs-ds')
        assert s.status == 0, s.message
        y = {i: Q(round(v * unit), unit) for i, v in enumerate(s.x) if round(v * unit) > 0}
        over = [j for j, v in enumerate(names) if j and sum(m * rows[i][1].get(v, 0) for i, m in y.items()) > COST.get(v, 0)]
        if not over: return y, solve(rows, names, 10**6)
        margin[over] *= 4
    raise SystemExit('no certificate found')

def main(arg):
    drop = set(arg[arg.index('--drop') + 1].split(',')) if '--drop' in arg else set()
    rows, names = program(drop)
    if '--table' in arg:
        for k in range(1, int(arg[arg.index('--table') + 1]) + 1):
            s = solve(rows, names, k, True); a = round(s.fun); assert s.status == 0, s.message
            fits = lambda w, h: (w // 2) * (h // 2) >= k
            box = next(n for n in range(a, 9 * k + 9) if any(n % w == 0 and fits(w, n // w) for w in range(2, n + 1)))
            print(f'k={k}: at least {a} tiles, smallest box that can hold them {box}', flush=True)
        return
    y, s = certificate(rows, names)
    if '--show' in arg:
        for v, x in zip(names, s.x):
            if x > 1e-3: print(f'# {v} = {x/1e6:.4f} k', file=sys.stderr)
    rho = 4 - sum(v * rows[i][1].get('k', 0) for i, v in y.items()); const = -sum(v * rows[i][2] for i, v in y.items())
    print('# Certificate for: area >= rho k + const. Format in BOUND.md, checked by check.py.')
    rho = Q(int(rho * 10**5), 10**5)
    print('bound', rho, const)
    print('cost', *(f'{v}={c}' for v, c in COST.items()))
    for i, (name, c, const) in enumerate(rows):
        if i not in y: continue                # rows that aren't needed
        print('row', name, y.get(i, 0), const, *(f'{v}={x}' for v, x in sorted(c.items()) if x))

if __name__ == '__main__': main(sys.argv[1:])
