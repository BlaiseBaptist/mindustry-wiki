# Writes src_bend/PyraPairInv.bend: what is true at any time in a tick of the 4x3 with two mixers.
from pairlib import *
out = IMP2 + f'''
# What is true at any time of the update loop of the 4x3 with two mixers (PyraPair.bend),
# for any neighbour orders and both timings.
# Written by explore/pyratite/gen_pairinv.py and fill.py.
#
# N: the work asked in a tick. D: a step of work. q, qc: what a lead or sand item and
# a coal item are worth. lag: the work asked and not done by both mixers together.
# lagS: the same for what is sold. top: the most they may be behind. r0, r1: steps
# left of the crafts. m, e: see PyraPairExit.bend. ua to uo: visits still to come.

def naps(L: On.Bt, S: On.Bt, C: On.Bt, O: On.Bt, x: Nat, y: Nat, z: Nat) -> Nat:
  Nat.add(Or.slept(Lo.nap(L)), Nat.add(Or.slept(Lo.nap(S)), Nat.add(Or.slept(Lo.nap(C)), Nat.add(Or.slept(Lo.nap(O)), Nat.add(Or.slept(x), Nat.add(Or.slept(y), Or.slept(z)))))))

def Cap(+a: Nat, +s: Nat, +c: Nat) -> Data:
  M.Both(T.Le(a, 10n), M.Both(T.Le(s, 10n), T.Le(c, 10n)))

def cap_a(+a: Nat, +s: Nat, +c: Nat, h: Cap(a, s, c)) -> T.Le(a, 10n):
  (x, r) = h
  x

def cap_s(+a: Nat, +s: Nat, +c: Nat, h: Cap(a, s, c)) -> T.Le(s, 10n):
  (x, r) = h
  (y, z) = r
  y

def cap_c(+a: Nat, +s: Nat, +c: Nat, h: Cap(a, s, c)) -> T.Le(c, 10n):
  (x, r) = h
  (y, z) = r
  z

def caps_0(+a0: Nat, +s0: Nat, +c0: Nat, +a1: Nat, +s1: Nat, +c1: Nat, h: M.Both(Cap(a0, s0, c0), Cap(a1, s1, c1))) -> Cap(a0, s0, c0):
  (x, y) = h
  x

def caps_1(+a0: Nat, +s0: Nat, +c0: Nat, +a1: Nat, +s1: Nat, +c1: Nat, h: M.Both(Cap(a0, s0, c0), Cap(a1, s1, c1))) -> Cap(a1, s1, c1):
  (x, y) = h
  y

# n: the pyratite on the outlet belt and in the stores.
def Sell(tm: M.Timing, +lagS: Nat, +r: Nat, +D: Nat, +lag: Nat, +n: Nat, +V: Nat) -> Data:
  match tm:
    case M.Nominal{{}}:
      T.Le(Nat.add(lagS, Nat.mul(r, D)), Nat.add(lag, Nat.add(Nat.mul(n, V), Nat.mul(158n, D))))
    case M.Float{{}}:
      Unit

# o: steps that the loop's fuel has to spare.
def Inv({CTX}, +f: Nat, +o: Nat, {SD}) -> Data:
  M.Both(Od.Ord(f, done, todo, {us()}, {aw()}, {naps()}, o),
    M.Both(M.Both(Cap(a0, s0, c0), Cap(a1, s1, c1)),
      M.Both({inb('L')},
        M.Both({inb('S')},
          M.Both({inb('C')},
            M.Both(M.Both(Be.Left(tm, r0, p0), Be.Left(tm, r1, p1)),
              M.Both(Ex.Out(O, rsO, m, e, uo),
                M.Both(Ex.Pend(m, e, k0, k1, r0, r1, ua, ub),
                  M.Both(M.Both(Ex.Calm(m, e, ua, k0), Ex.Calm(m, e, ub, k1)),
                    M.Both(T.Le(lag, Nat.add(top, Nat.mul(Nat.add(ua, ub), D))),
                      M.Both(Lo.Cold(Lo.power(late, t), lag, top),
                        M.Both(Sell(tm, lagS, Nat.add(r0, r1), D, lag, Nat.add(Lo.held(O), Nat.add(k0, k1)), V),
                          M.Both(T.Le(sum0, Nat.add(lagS, Nat.mul(sold, V))),
                            M.Both(T.Le(lag0, Nat.add(lag, Nat.mul(Nat.add(w0, w1), D))), M.Both(Lo.Did(ua, w0, p0, g0, tm), Lo.Did(ub, w1, p1, g1, tm))))))))))))))))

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
PARTS = {'vo': f'Od.Ord(f, done, todo, {us()}, {aw()}, {naps()}, o)', 'vq': 'M.Both(Cap(a0, s0, c0), Cap(a1, s1, c1))', 'vl': inb('L'), 'vs': inb('S'), 'vc': inb('C'),
  'vk': 'M.Both(Be.Left(tm, r0, p0), Be.Left(tm, r1, p1))', 'vu': 'Ex.Out(O, rsO, m, e, uo)', 'vp': 'Ex.Pend(m, e, k0, k1, r0, r1, ua, ub)', 'vw': 'T.Le(lag, Nat.add(top, Nat.mul(Nat.add(ua, ub), D)))',
  'vh': 'Lo.Cold(Lo.power(late, t), lag, top)', 've': 'Sell(tm, lagS, Nat.add(r0, r1), D, lag, Nat.add(Lo.held(O), Nat.add(k0, k1)), V)', 'vm': 'T.Le(sum0, Nat.add(lagS, Nat.mul(sold, V)))',
  'vd': 'M.Both(Lo.Did(ua, w0, p0, g0, tm), Lo.Did(ub, w1, p1, g1, tm))'}
for v, ty in PARTS.items():
    out += f'def get_{v}({ID}) -> {ty}:\n{split()}  {v}\n\n'
SEATS = [(0,'ua','1n'),(1,'ub','1n'),(6,'ul','Or.awake(Lo.nap(L))'),(7,'us','Or.awake(Lo.nap(S))'),(8,'uc','Or.awake(Lo.nap(C))'),(9,'uo','Or.awake(Lo.nap(O))')]
ORDA = f'f, done, todo, {us()}, {aw()}, {naps()}, o'
for i, u, v in SEATS:
    out += f'def seat_{i}({ID}) -> Or.Seat(Tu.Of{{{i}n}}, done, todo, {v}, {u}):\n{split()}  Od.seat_{i}({ORDA}, vo)\n\n'
out += f'''def past_of({ID}) -> Or.Cnt(Tu.Past{{14n}}, done, todo, 0n):
{split()}  Od.ord_past({ORDA}, vo)

def fuel_of({ID}) -> Or.Fuel(todo, o, f):
{split()}  Od.ord_fuel({ORDA}, vo)

def two_visits(+ua: Nat, +ub: Nat, +D: Nat, +lag: Nat, +top: Nat, +h: T.Le(lag, Nat.add(top, Nat.mul(Nat.add(ua, ub), D))), +ha: T.Le(ua, 1n), +hb: T.Le(ub, 1n)) -> T.Le(lag, Nat.add(top, Nat.mul(2n, D))):
  +s = {{@lin{{{{ ua + ub <= 2 ||| ua <= 1 :: ha ||| ub <= 1 :: hb }}}} : T.Le(Nat.add(ua, ub), 2n)}}
  +m = {{A.mul_le_mul_r(Nat.add(ua, ub), 2n, D, s) : T.Le(Nat.mul(Nat.add(ua, ub), D), Nat.mul(2n, D))}}
  @lin{{{{ lag <= top + 2*D ||| lag <= top + x :: h ||| x <= 2*D :: m ||| x := Nat.mul(Nat.add(ua, ub), D) }}}}

# The mixers are at most two steps more behind than top.
def behind({ID.replace('inv:', '+inv:')}) -> T.Le(lag, Nat.add(top, Nat.mul(2n, D))):
  two_visits(ua, ub, D, lag, top, get_vw({CTXA}, f, o, {SA}, inv), Lo.seat_most(Tu.Of{{0n}}, done, todo, 1n, ua, 1n, seat_0({CTXA}, f, o, {SA}, inv), {{==}}), Lo.seat_most(Tu.Of{{1n}}, done, todo, 1n, ub, 1n, seat_1({CTXA}, f, o, {SA}, inv), {{==}}))

# ---- Both mixers are full ----

def item_full(+N: Nat, +q: Nat, +C: Nat, +E: Nat, +R: Nat, +a: Nat, +n: Nat, +lag: Nat, +w: Nat, +u: Nat, +i: Su.Item(N, q, C, E, R, a, 1n+n, lag, w, 1n+u),
  +hi: Nat, +most: Nat, +full: T.Le(20n, a), +t: T.Le(lag, hi), +h5: T.Le(Nat.mul(most, N), Nat.mul(5n, q)), +h4: T.Le(Nat.add(hi, Nat.mul(most, N)), Nat.add(Nat.mul(26n, q), C))) -> Su.Item(N, q, C, E, R, a, 1n+n, lag, most, u):
  (+i1, r) = i
  +ma = {{A.mul_le_mul_r(20n, a, q, full) : T.Le(Nat.mul(20n, q), Nat.mul(a, q))}}
  (i1, (@lin{{{{ lag + mN <= aq + (q + nq + (R + C)) + (5*q + uN) ||| lag <= hi :: t ||| 20*q <= aq :: ma ||| hi + mN <= 26*q + C :: h4 ||| aq := Nat.mul(a, q) ||| nq := Nat.mul(n, q) ||| uN := Nat.mul(u, N) ||| mN := Nat.mul(most, N) }}}}, h5))

def in_full(+rs: {PG}, +speed: U32, +most: Nat, +ok: M.Yes(Ta.pages_fine(rs, rs, speed, most, True{{}})), +N: Nat, +q: Nat, +C: Nat, +E: Nat, +R: Nat, +lag: Nat, +a: Nat, +u: Nat, +b: Li.Pos, +low: U32, +nap: Nat,
  i: In.In(rs, N, q, C, E, R, lag, a, 1n+u, b, low, nap), +n: M.Yes(Li.some(b)), +full: T.Le(20n, a), +hi: Nat, +t: T.Le(lag, hi),
  +h5: T.Le(Nat.mul(most, N), Nat.mul(5n, q)), +h4: T.Le(Nat.add(hi, Nat.mul(most, N)), Nat.add(Nat.mul(26n, q), C))) -> In.In_s(Li.stay(b, speed), rs, N, q, C, E, R, lag, a, u):
  (+w, r) = i
  (+k, r2) = r
  (+it, dr) = r2
  In.in_slid(Li.stay(b, speed), rs, N, q, C, E, R, lag, a, u, most, Li.count(b), Ta.k_held(rs, speed, most, True{{}}, ok, b, low, w, k, {{==}}), In.stay_left(b, speed), In.clear_stay(b, speed),
    (%Equal.sym(Nat, Li.count(b), 1n+A.pred(Li.count(b)), In.full_count(b, n)) : Su.Item(N, q, C, E, R, a, _, lag, most, u);
      item_full(N, q, C, E, R, a, A.pred(Li.count(b)), lag, w, u, (%In.full_count(b, n) : Su.Item(N, q, C, E, R, a, _, lag, w, 1n+u); it), hi, most, full, t, h5, h4)))

def both_ten(+a: Nat, +b: Nat, +h: T.Le(10n, a), +g: T.Le(10n, b)) -> T.Le(20n, Nat.add(a, b)):
  @lin{{{{ 20 <= a + b ||| 10 <= a :: h ||| 10 <= b :: g }}}}
'''
if __name__ == '__main__': open('explore/pyratite/src_bend/PyraPairInv.bend', 'w').write(out)
