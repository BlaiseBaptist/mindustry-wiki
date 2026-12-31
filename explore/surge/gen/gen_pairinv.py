# Writes src_bend/SurgePairInv.bend: what is true at any time in a tick of the 6x4 with two smelters.
from pairlib import *
nap4 = 'Nat.add'
CPS = ', '.join(f'+{STK[X]}: Nat' for X in LET); CPA = ', '.join(STK[X] for X in LET)
CP2 = ', '.join(f'+{STK[X]}{i}: Nat' for i in '01' for X in LET)
out = f'''{open(f'{HERE}/pyra_pairin.src').read()}
def naps({', '.join(f'{b}: On.Bt' for b in LET + 'O')}, x: Nat, y: Nat, z: Nat, j: Nat) -> Nat:
  {tup([f'Or.slept(Lo.nap({b}))' for b in LET + 'O'] + [f'Or.slept({x})' for x in 'xyzj'], 'Nat.add')}

def Cap({CPS}) -> Data:
  {tup([f'T.Le({STK[X]}, 20n)' for X in LET], 'M.Both')}

'''
for i, X in enumerate(LET):
    s_, pv = '', 'h'
    for q in range(min(i + 1, 3)): s_ += f'  (h{q}, r{q}) = {pv}\n'; pv = f'r{q}'
    out += f'def cap_{STK[X]}({CPS}, h: Cap({CPA})) -> T.Le({STK[X]}, 20n):\n{s_}  {f"h{i}" if i < 3 else "r2"}\n\n'
for i, r in (('0', 'x'), ('1', 'y')):
    out += f"def caps_{i}({CP2}, h: M.Both({cap('0')}, {cap('1')})) -> {cap(i)}:\n  (x, y) = h\n  {r}\n\n"
out += f'''# n: the surge alloy on the outlet belt and in the stores.
def Sell(tm: M.Timing, +lagS: Nat, +r: Nat, +D: Nat, +lag: Nat, +n: Nat, +V: Nat) -> Data:
  match tm:
    case M.Nominal{{}}:
      T.Le(Nat.add(lagS, Nat.mul(r, D)), Nat.add(lag, Nat.add(Nat.mul(n, V), Nat.mul(148n, D))))
    case M.Float{{}}:
      Unit

# o: steps that the loop's fuel has to spare.
def Inv({CTX}, +f: Nat, +o: Nat, {SD}) -> Data:
{body()}

type St is Data:
  St{{{', '.join(f'{n}: {t}' for n, t in ST)}}}

def work_st(x: St) -> G.Work:
  match x:
    case St{{{SA}}}:
      {work()}

def Inv_st({CTX}, +f: Nat, x: St) -> Data:
  match x:
    case St{{{', '.join('+'+n for n, _ in ST)}}}:
      {inv('f')}

# After a visit there is a state in short form again.
def Res({CTX}, +f: Nat, +w: G.Work) -> Data:
  Sigma<&2, &2, St, x => M.Both({{w == work_st(x) : G.Work}}, Inv_st({CTXA}, f, x))>

# ---- Its parts ----

'''
IT = inv('f', o='o'); ID = f'{CTX}, +f: Nat, +o: Nat, {SD}, inv: {IT}'
PARTS = {'vo': f'Od.Ord(f, done, todo, {us()}, {aw()}, {naps()}, o)', 'vq': f"M.Both({cap('0')}, {cap('1')})", **{'v' + X.lower(): inb(X) for X in LET},
  'vk': 'M.Both(Be.Left(tm, r0, p0), Be.Left(tm, r1, p1))', 'vu': 'Ex.Out(O, rsO, m, e, uo)', 'vp': 'Ex.Pend(m, e, k0, k1, r0, r1, ua, ub)', 'vw': 'T.Le(lag, Nat.add(top, Nat.mul(Nat.add(ua, ub), D)))',
  'vh': 'Lo.Cold(Lo.power(late, t), lag, top)', 've': 'Sell(tm, lagS, Nat.add(r0, r1), D, lag, Nat.add(Lo.held(O), Nat.add(k0, k1)), V)', 'vm': 'T.Le(sum0, Nat.add(lagS, Nat.mul(sold, V)))',
  'vd': 'M.Both(Lo.Did(ua, w0, p0, g0, tm), Lo.Did(ub, w1, p1, g1, tm))'}
for v, ty in PARTS.items():
    out += f'def get_{v}({ID}) -> {ty}:\n{split()}  {v}\n\n'
SEATS = [(0,'ua','1n'),(1,'ub','1n')] + [(BLK[X], U[X], f'Or.awake(Lo.nap({X}))') for X in LET + 'O']
ORDA = f'f, done, todo, {us()}, {aw()}, {naps()}, o'
for i, u, v in SEATS:
    out += f'def seat_{i}({ID}) -> Or.Seat(Tu.Of{{{i}n}}, done, todo, {v}, {u}):\n{split()}  Od.seat_{i}({ORDA}, vo)\n\n'
s2 = open('/root/pyra/explore/pyratite/src_bend/PyraPairInv.bend').read() if 0 else open(f'{HERE}/pyra_pairinv.src').read()
tail = s2
out += f'''def past_of({ID}) -> Or.Cnt(Tu.Past{{17n}}, done, todo, 0n):
{split()}  Od.ord_past({ORDA}, vo)

def fuel_of({ID}) -> Or.Fuel(todo, o, f):
{split()}  Od.ord_fuel({ORDA}, vo)

def two_visits(+ua: Nat, +ub: Nat, +D: Nat, +lag: Nat, +top: Nat, +h: T.Le(lag, Nat.add(top, Nat.mul(Nat.add(ua, ub), D))), +ha: T.Le(ua, 1n), +hb: T.Le(ub, 1n)) -> T.Le(lag, Nat.add(top, Nat.mul(2n, D))):
  +s = {{@lin{{{{ ua + ub <= 2 ||| ua <= 1 :: ha ||| ub <= 1 :: hb }}}} : T.Le(Nat.add(ua, ub), 2n)}}
  +m = {{A.mul_le_mul_r(Nat.add(ua, ub), 2n, D, s) : T.Le(Nat.mul(Nat.add(ua, ub), D), Nat.mul(2n, D))}}
  @lin{{{{ lag <= top + 2*D ||| lag <= top + x :: h ||| x <= 2*D :: m ||| x := Nat.mul(Nat.add(ua, ub), D) }}}}

# The smelters are at most two steps more behind than top.
def behind({ID.replace('inv:', '+inv:')}) -> T.Le(lag, Nat.add(top, Nat.mul(2n, D))):
  two_visits(ua, ub, D, lag, top, get_vw({CTXA}, f, o, {SA}, inv), Lo.seat_most(Tu.Of{{0n}}, done, todo, 1n, ua, 1n, seat_0({CTXA}, f, o, {SA}, inv), {{==}}), Lo.seat_most(Tu.Of{{1n}}, done, todo, 1n, ub, 1n, seat_1({CTXA}, f, o, {SA}, inv), {{==}}))

''' + tail
if __name__ == '__main__': write('SurgePairInv', '''
# What is true at any time of the update loop of the 6x4 with two smelters (SurgePair.bend),
# for any neighbour orders and both timings.
# Written by explore/surge/gen/gen_pairinv.py and fill.py.
#
# N: the work asked in a tick. D: a step of work. qC to qS: what an item of copper, lead,
# titanium and silicon is worth. CC to CS: constants. lag: the work asked and not done by
# both smelters together. lagS: the same for what is sold. top: the most they may be
# behind. r0, r1: steps left of the crafts. m, e: see SurgePairExit.bend. ua to uo: visits
# still to come.''', out, own=('Iv',))
