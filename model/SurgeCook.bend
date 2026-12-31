import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./PyraIn.bend as In
import ./PyraLine.bend as Li
import ./PyraOrder.bend as Oc
import ./PyraSums.bend as Su
import ./PyraTable.bend as Ta
import ./PyraTurns.bend as Tu
import ./SurgeBeat.bend as Be
import ./SurgeInv.bend as Iv
import ./SurgeOne.bend as On
import ./SurgeOrder.bend as Or
import ./SurgeSteps.bend as Se
import ./Timing.bend as T

# What the smelter's visit does to the invariant of SurgeInv.bend while no craft ends.
# Written by explore/surge/gen/gen_cook.py and fill.py.

def pred_up(r: Nat) -> T.Le(r, 1n+A.pred(r)):
  match r:
    case 0n:
      {==}
    case 1n+k:
      A.le_refl(k)

def less_top(+lag: Nat, +D: Nat, +N: Nat, +top: Nat, +h: T.Le(lag, Nat.add(top, N)), +g: T.Le(N, D)) -> T.Le(Nat.sub(lag, D), top):
  Su.down(lag, D, top, T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{3n}}}, T.Claim{T.V{3n}, T.V{1n}}], [lag, D, top, N], (h, (g, Unit{})), {==}))

def works_b(x: On.Bt, +rs: +List<Ta.Page>, +N: Nat, +q: Nat, +E: Nat, +R: Nat, +lag: Nat, +a: Nat, +u: Nat, +D: Nat, +old: Nat, +old_a: Nat, i: Iv.In_b(x, rs, N, q, E, old, lag, old_a, u), +g: T.Le(Nat.add(Nat.mul(old_a, q), old), Nat.add(D, Nat.add(Nat.mul(a, q), R)))) -> Iv.In_b(x, rs, N, q, E, R, Nat.sub(lag, D), a, u):
  match x:
    case On.Bt{+b, +low, +n}:
      In.in_work(rs, N, q, 0n, E, R, lag, a, u, b, low, n, D, old, old_a, i, g)

def idle_b(x: On.Bt, +rs: +List<Ta.Page>, +N: Nat, +q: Nat, +E: Nat, +R: Nat, +lag: Nat, +a: Nat, +u: Nat, i: Iv.In_b(x, rs, N, q, E, R, lag, a, u), +e: T.Le(E, Nat.mul(5n, q)), +few: Nat, +top: Nat, +most: Nat, +ha: T.Le(a, few), +hr: T.Le(R, most),
  +h: T.Le(Nat.add(Nat.mul(few, q), Nat.add(Nat.mul(8n, q), Nat.add(most, 0n))), top)) -> T.Le(lag, top):
  match x:
    case On.Bt{+b, +low, +n}:
      In.in_idle(rs, N, q, 0n, E, R, lag, a, u, b, low, n, i, e, few, top, most, ha, hr, h)

def step_on(r: Nat, +a: Nat, +q: Nat, +D: Nat) -> T.Le(Nat.add(Nat.mul(a, q), Nat.mul(r, D)), Nat.add(D, Nat.add(Nat.mul(a, q), Nat.mul(A.pred(r), D)))):
  match r:
    case 0n:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{0n}, T.K{0n}}}}, [], [Nat.mul(a, q), D], Unit{}, {==})
    case 1n+k:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{1n}, T.Plus{T.V{0n}, T.V{2n}}}}, [], [Nat.mul(a, q), D, Nat.mul(k, D)], Unit{}, {==})

# A craft pays with k items of worth q what its 74 steps to come are worth.
def pay(+a: Nat, +k: Nat, +q: Nat, +D: Nat, +h: T.Le(k, a), +g: T.Le(Nat.mul(k, q), Nat.mul(75n, D))) -> T.Le(Nat.add(Nat.mul(a, q), Nat.mul(0n, D)), Nat.add(D, Nat.add(Nat.mul(Nat.sub(a, k), q), Nat.mul(74n, D)))):
  +e = {(%A.add_mul(k, Nat.sub(a, k), q) : T.Le(Nat.mul(a, q), _); A.mul_le_mul_r(a, Nat.add(k, Nat.sub(a, k)), q, A.le_of_eq(a, Nat.add(k, Nat.sub(a, k)), Su.sub_yes(a, k, h)))) : T.Le(Nat.mul(a, q), Nat.add(Nat.mul(k, q), Nat.mul(Nat.sub(a, k), q)))}
  T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Times{74n, T.V{1n}}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{3n}, T.V{2n}}}, T.Claim{T.V{3n}, T.Times{75n, T.V{1n}}}], [Nat.mul(a, q), D, Nat.mul(Nat.sub(a, k), q), Nat.mul(k, q)], (e, (g, Unit{})), {==})

def fewer_step(+rs: +List<Ta.Page>, +b: Li.Pos, +low: U32, +r: Nat, +u5: Nat, +z: Nat, +h: T.Le(r, 1n+z), o: Sigma<&2, &2, Nat, v => M.Both(Ta.K(rs, b, low, v), T.Le(Nat.add(v, 1n), Nat.add(r, u5)))>) -> Sigma<&2, &2, Nat, v => M.Both(Ta.K(rs, b, low, v), T.Le(Nat.add(v, 0n), Nat.add(z, u5)))>:
  (+v, kg) = o
  (k, +g) = kg
  (v, (k, T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.V{3n}, T.V{2n}}}, T.Claim{T.V{3n}, T.Plus{T.K{1n}, T.V{1n}}}], [v, z, u5, r], (g, (h, Unit{})), {==})))

def fewer_pair(b: Li.Pos, +low: U32, +n: Nat, +rs: +List<Ta.Page>, +r: Nat, +u5: Nat, o: M.Both({n == 0n : Nat}, Sigma<&2, &2, Nat, v => M.Both(Ta.K(rs, b, low, v), T.Le(Nat.add(v, 0n), Nat.add(r, u5)))>), +so: M.Yes(Li.some(b))) -> Iv.Out(On.Bt{b, low, n}, rs, r, 0n, u5):
  match b:
    case Li.P0{}:
      Empty.absurd(Iv.Out(On.Bt{Li.P0{}, low, n}, rs, r, 0n, u5), M.clash(so))
    case Li.P1{h0}:
      o
    case Li.P2{h0, h1}:
      o
    case Li.P3{h0, h1, h2}:
      o

def fewer_at(+b: Li.Pos, +low: U32, +n: Nat, +rs: +List<Ta.Page>, +r: Nat, +u5: Nat, +z: Nat, +h: T.Le(r, 1n+z), +so: M.Yes(Li.some(b)), o: M.Both({n == 0n : Nat}, Sigma<&2, &2, Nat, v => M.Both(Ta.K(rs, b, low, v), T.Le(Nat.add(v, 1n), Nat.add(r, u5)))>)) -> Iv.Out(On.Bt{b, low, n}, rs, z, 0n, u5):
  (e, sg) = o
  fewer_pair(b, low, n, rs, z, u5, (e, fewer_step(rs, b, low, r, u5, z, h, sg)), so)

def out_done(x: On.Bt, +rs: +List<Ta.Page>, +r: Nat, +u5: Nat, o: Iv.Out(x, rs, r, 1n, u5), +z: Nat, +h: T.Le(r, 1n+z)) -> Iv.Out(x, rs, z, 0n, u5):
  match x:
    case On.Bt{Li.P0{}, +low, +n}:
      o
    case On.Bt{Li.P1{+h0}, +low, +n}:
      fewer_at(Li.P1{h0}, low, n, rs, r, u5, z, h, {==}, o)
    case On.Bt{Li.P2{+h0, +h1}, +low, +n}:
      fewer_at(Li.P2{h0, h1}, low, n, rs, r, u5, z, h, {==}, o)
    case On.Bt{Li.P3{+h0, +h1, +h2}, +low, +n}:
      fewer_at(Li.P3{h0, h1, h2}, low, n, rs, r, u5, z, h, {==}, o)

def flat(+u0: Nat, +N: Nat, +lag: Nat, +top: Nat, +h: T.Le(lag, top)) -> T.Le(lag, Nat.add(top, Nat.mul(0n, N))):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.K{0n}}}, [T.Claim{T.V{0n}, T.V{1n}}], [lag, top], (h, Unit{}), {==})

def did_none(wk: Nat, +p: U32, +p0: U32, +tm: M.Timing, d: Iv.Did(1n, wk, p, p0, tm)) -> Iv.Did(0n, wk, p, p0, tm):
  (+z, +e) = d
  %Equal.sym(Nat, wk, 0n, z) : Iv.Did(0n, _, p, p0, tm)
  Unit{}

def did_step(+wk: Nat, +p: U32, +p0: U32, +tm: M.Timing, d: Iv.Did(1n, wk, p, p0, tm)) -> Iv.Did(0n, 1n, Iv.wind(tm, Be.after(tm, p)), p0, tm):
  (+z, +e) = d
  ({==}, (%Equal.sym(U32, p, p0, e) : {Iv.wind(tm, Be.after(tm, _)) == Iv.wind(tm, Be.after(tm, p0)) : U32}; {==}))

def did_more(+wk: Nat, +p: U32, +p0: U32, +tm: M.Timing, d: Iv.Did(1n, wk, p, p0, tm), +lag0: Nat, +lag: Nat, +D: Nat, +h: T.Le(lag0, Nat.add(lag, Nat.mul(wk, D)))) -> T.Le(lag0, Nat.add(Nat.sub(lag, D), Nat.mul(1n, D))):
  (+z, +e) = d
  +g = {(%z : T.Le(lag0, Nat.add(lag, Nat.mul(_, D))); h) : T.Le(lag0, Nat.add(lag, 0n))}
  +k = {Su.up(lag, D) : T.Le(lag, Nat.add(Nat.sub(lag, D), D))}
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.K{0n}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{3n}, T.K{0n}}}, T.Claim{T.V{3n}, T.Plus{T.V{1n}, T.V{2n}}}], [lag0, Nat.sub(lag, D), D, lag], (g, (k, Unit{})), {==})

def wind_yes(+tm: M.Timing, +x: U32, +h: {U32.is_lt(x, Be.full(tm)) == True{} : Bool}) -> {Iv.wind(tm, x) == M.lower(x, Be.whole()) : U32}:
  %Equal.sym(Bool, U32.is_lt(x, Be.full(tm)), True{}, h) : {M.lower(M.pick(_, x, (x - Be.full(tm) : U32)), Be.whole()) == M.lower(x, Be.whole()) : U32}
  {==}

def wind_no(+tm: M.Timing, +x: U32, +h: {U32.is_lt(x, Be.full(tm)) == False{} : Bool}) -> {Iv.wind(tm, x) == M.lower((x - Be.full(tm) : U32), Be.whole()) : U32}:
  %Equal.sym(Bool, U32.is_lt(x, Be.full(tm)), False{}, h) : {M.lower(M.pick(_, x, (x - Be.full(tm) : U32)), Be.whole()) == M.lower((x - Be.full(tm) : U32), Be.whole()) : U32}
  {==}

def sell_step(tm: M.Timing, +lagS: Nat, r: Nat, +D: Nat, +lag: Nat, +n: Nat, +V: Nat, +h: Be.Real(tm, r), +s: Iv.Sell(tm, lagS, r, D, lag, n, V)) -> Iv.Sell(tm, lagS, A.pred(r), D, Nat.sub(lag, D), n, V):
  match tm r:
    case M.Nominal{} 0n:
      Empty.absurd(Iv.Sell(M.Nominal{}, lagS, 0n, D, Nat.sub(lag, D), n, V), M.clash(h))
    case M.Nominal{} 1n+k:
      +e = {Su.up(lag, D) : T.Le(lag, Nat.add(Nat.sub(lag, D), D))}
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Times{74n, T.V{4n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{4n}, T.V{1n}}}, T.Plus{T.V{5n}, T.Plus{T.V{3n}, T.Times{74n, T.V{4n}}}}}, T.Claim{T.V{5n}, T.Plus{T.V{2n}, T.V{4n}}}], [lagS, Nat.mul(k, D), Nat.sub(lag, D), Nat.mul(n, V), D, lag], (s, (e, Unit{})), {==})
    case M.Float{} r:
      Unit{}

def sell_over(tm: M.Timing, +lagS: Nat, +D: Nat, +lag: Nat, +V: Nat, +h: T.Le(Nat.mul(75n, D), V), +s: Iv.Sell(tm, lagS, 0n, D, lag, 0n, V)) -> Iv.Sell(tm, lagS, 74n, D, Nat.sub(lag, D), 1n, V):
  match tm:
    case M.Nominal{}:
      +e = {Su.up(lag, D) : T.Le(lag, Nat.add(Nat.sub(lag, D), D))}
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{74n, T.V{1n}}}, T.Plus{T.V{2n}, T.Plus{T.Plus{T.V{3n}, T.K{0n}}, T.Times{74n, T.V{1n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{4n}, T.Plus{T.K{0n}, T.Times{74n, T.V{1n}}}}}, T.Claim{T.V{4n}, T.Plus{T.V{2n}, T.V{1n}}}, T.Claim{T.Times{75n, T.V{1n}}, T.V{3n}}], [lagS, D, Nat.sub(lag, D), V, lag], (s, (e, (h, Unit{}))), {==})
    case M.Float{}:
      Unit{}

def ready_is(+late: Bool, +t: B.Tick, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +cp: Bool, +k1: Bool, +k2: Bool, +k3: Bool, +k4: Bool, +ep: {Iv.power(late, t) == cp : Bool}, +e1: {Nat.is_le(3n, a1) == k1 : Bool}, +e2: {Nat.is_le(4n, a2) == k2 : Bool}, +e3: {Nat.is_le(2n, a3) == k3 : Bool}, +e4: {Nat.is_le(3n, a4) == k4 : Bool}) ->
    {Se.ready(late, t, a1, a2, a3, a4) == ((cp && True{}) && (k1 && (k2 && (k3 && (k4 && True{}))))) : Bool}:
  %Equal.sym(Bool, Iv.power(late, t), cp, ep) : {((_ && True{}) && (Nat.is_le(3n, a1) && (Nat.is_le(4n, a2) && (Nat.is_le(2n, a3) && (Nat.is_le(3n, a4) && True{}))))) == ((cp && True{}) && (k1 && (k2 && (k3 && (k4 && True{}))))) : Bool}
  %Equal.sym(Bool, Nat.is_le(3n, a1), k1, e1) : {((cp && True{}) && (_ && (Nat.is_le(4n, a2) && (Nat.is_le(2n, a3) && (Nat.is_le(3n, a4) && True{}))))) == ((cp && True{}) && (k1 && (k2 && (k3 && (k4 && True{}))))) : Bool}
  %Equal.sym(Bool, Nat.is_le(4n, a2), k2, e2) : {((cp && True{}) && (k1 && (_ && (Nat.is_le(2n, a3) && (Nat.is_le(3n, a4) && True{}))))) == ((cp && True{}) && (k1 && (k2 && (k3 && (k4 && True{}))))) : Bool}
  %Equal.sym(Bool, Nat.is_le(2n, a3), k3, e3) : {((cp && True{}) && (k1 && (k2 && (_ && (Nat.is_le(3n, a4) && True{}))))) == ((cp && True{}) && (k1 && (k2 && (k3 && (k4 && True{}))))) : Bool}
  %Equal.sym(Bool, Nat.is_le(3n, a4), k4, e4) : {((cp && True{}) && (k1 && (k2 && (k3 && (_ && True{}))))) == ((cp && True{}) && (k1 && (k2 && (k3 && (k4 && True{}))))) : Bool}
  {==}

def few(+k: Nat, +a: Nat, +h: {Nat.is_le(1n+k, a) == False{} : Bool}) -> T.Le(a, k):
  A.succ_le_of_lt(a, 1n+k, A.lt_of_le_false(1n+k, a, h))

# It stands still in this tick.
def mix_idle(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q1: Nat, +q2: Nat, +q3: Nat, +q4: Nat, +V: Nat, +top: Nat, +E1: Nat, +E2: Nat, +E3: Nat, +E4: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +mI: Nat, +mO: Nat, +ok: M.Yes(Ta.pages_fine(rs, rs, On.slow(), mI, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fE1: T.Le(E1, Nat.mul(5n, q1)), +fE2: T.Le(E2, Nat.mul(5n, q2)), +fE3: T.Le(E3, Nat.mul(5n, q3)), +fE4: T.Le(E4, Nat.mul(5n, q4)), +fD: T.Le(N, D), +f51: T.Le(Nat.mul(mI, N), Nat.mul(5n, q1)), +f52: T.Le(Nat.mul(mI, N), Nat.mul(5n, q2)), +f53: T.Le(Nat.mul(mI, N), Nat.mul(5n, q3)), +f54: T.Le(Nat.mul(mI, N), Nat.mul(5n, q4)), +f41: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(26n, q1), 0n)), +f42: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(26n, q2), 0n)), +f43: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(26n, q3), 0n)), +f44: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(26n, q4), 0n)), +f91: T.Le(Nat.add(Nat.mul(2n, q1), Nat.add(Nat.mul(8n, q1), Nat.add(Nat.mul(74n, D), 0n))), top), +f92: T.Le(Nat.add(Nat.mul(3n, q2), Nat.add(Nat.mul(8n, q2), Nat.add(Nat.mul(74n, D), 0n))), top), +f93: T.Le(Nat.add(Nat.mul(1n, q3), Nat.add(Nat.mul(8n, q3), Nat.add(Nat.mul(74n, D), 0n))), top), +f94: T.Le(Nat.add(Nat.mul(2n, q4), Nat.add(Nat.mul(8n, q4), Nat.add(Nat.mul(74n, D), 0n))), top), +fq1: T.Le(Nat.mul(3n, q1), Nat.mul(75n, D)), +fq2: T.Le(Nat.mul(4n, q2), Nat.mul(75n, D)), +fq3: T.Le(Nat.mul(2n, q3), Nat.mul(75n, D)), +fq4: T.Le(Nat.mul(3n, q4), Nat.mul(75n, D)), +fV: T.Le(Nat.mul(75n, D), V), +fO: T.Le(mO, 74n), +f: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B2: On.Bt, +B3: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u4: Nat, +u5: Nat, inv: Iv.Inv(tm, late, codes, t, rs, rsO, N, D, q1, q2, q3, q4, V, top, E1, E2, E3, E4, p0, sum0, lag0, 1n+f, a1, a2, a3, a4, p, tn, B1, B2, B3, B4, O, x1, x2, x3, x4, done, 0n <> todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, u4, u5), +o2: {u0 == 1n : Nat}, +rd: {Se.ready(late, t, a1, a2, a3, a4) == False{} : Bool}, +lw: T.Le(lag, top)) -> Iv.Res(tm, late, codes, t, rs, rsO, N, D, q1, q2, q3, q4, V, top, E1, E2, E3, E4, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 0n, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold))):
  (vo, y0) = inv
  (i1, y1) = y0
  (i2, y2) = y1
  (i3, y3) = y2
  (i4, y4) = y3
  (vk, y5) = y4
  (vu, y6) = y5
  (vw, y7) = y6
  (vh, y8) = y7
  (ve, y9) = y8
  (vm, y10) = y9
  (vn, vd) = y10
  (Iv.St{a1, a2, a3, a4, p, tn, B1, B2, B3, B4, O, x1, x2, x3, x4, 0n <> done, todo, sold, r, lag, lagS, wk, 0n, u1, u2, u3, u4, u5}, (Se.mix_rest(tm, late, codes, t, a1, a2, a3, a4, p, tn, B1, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold, rd),
    (Or.ord_go(0n, f, done, todo, u0, u1, u2, u3, u4, u5, 0n, u1, u2, u3, u4, u5, Oc.awake(Iv.nap(B1)), Oc.awake(Iv.nap(B2)), Oc.awake(Iv.nap(B3)), Oc.awake(Iv.nap(B4)), Oc.awake(Iv.nap(O)), Iv.naps(B1, B2, B3, B4, O, x1, x2, x3, x4), Oc.slept(Iv.nap(O)), vo, o2, {==}, {==}, {==}, {==}, {==}, {==}), (i1, (i2, (i3, (i4, (vk, (out_done(O, rsO, r, u5, (%o2 : Iv.Out(O, rsO, r, _, u5); vu), r, A.le_succ(r)), (flat(u0, N, lag, top, lw), (vh, (ve, (vm, (vn, did_none(wk, p, p0, tm, (%o2 : Iv.Did(_, wk, p, p0, tm); vd))))))))))))))))

# It works and the craft goes on.
def mix_step(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q1: Nat, +q2: Nat, +q3: Nat, +q4: Nat, +V: Nat, +top: Nat, +E1: Nat, +E2: Nat, +E3: Nat, +E4: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +mI: Nat, +mO: Nat, +ok: M.Yes(Ta.pages_fine(rs, rs, On.slow(), mI, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fE1: T.Le(E1, Nat.mul(5n, q1)), +fE2: T.Le(E2, Nat.mul(5n, q2)), +fE3: T.Le(E3, Nat.mul(5n, q3)), +fE4: T.Le(E4, Nat.mul(5n, q4)), +fD: T.Le(N, D), +f51: T.Le(Nat.mul(mI, N), Nat.mul(5n, q1)), +f52: T.Le(Nat.mul(mI, N), Nat.mul(5n, q2)), +f53: T.Le(Nat.mul(mI, N), Nat.mul(5n, q3)), +f54: T.Le(Nat.mul(mI, N), Nat.mul(5n, q4)), +f41: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(26n, q1), 0n)), +f42: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(26n, q2), 0n)), +f43: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(26n, q3), 0n)), +f44: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(26n, q4), 0n)), +f91: T.Le(Nat.add(Nat.mul(2n, q1), Nat.add(Nat.mul(8n, q1), Nat.add(Nat.mul(74n, D), 0n))), top), +f92: T.Le(Nat.add(Nat.mul(3n, q2), Nat.add(Nat.mul(8n, q2), Nat.add(Nat.mul(74n, D), 0n))), top), +f93: T.Le(Nat.add(Nat.mul(1n, q3), Nat.add(Nat.mul(8n, q3), Nat.add(Nat.mul(74n, D), 0n))), top), +f94: T.Le(Nat.add(Nat.mul(2n, q4), Nat.add(Nat.mul(8n, q4), Nat.add(Nat.mul(74n, D), 0n))), top), +fq1: T.Le(Nat.mul(3n, q1), Nat.mul(75n, D)), +fq2: T.Le(Nat.mul(4n, q2), Nat.mul(75n, D)), +fq3: T.Le(Nat.mul(2n, q3), Nat.mul(75n, D)), +fq4: T.Le(Nat.mul(3n, q4), Nat.mul(75n, D)), +fV: T.Le(Nat.mul(75n, D), V), +fO: T.Le(mO, 74n), +f: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B2: On.Bt, +B3: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u4: Nat, +u5: Nat, inv: Iv.Inv(tm, late, codes, t, rs, rsO, N, D, q1, q2, q3, q4, V, top, E1, E2, E3, E4, p0, sum0, lag0, 1n+f, a1, a2, a3, a4, p, tn, B1, B2, B3, B4, O, x1, x2, x3, x4, done, 0n <> todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, u4, u5), +o2: {u0 == 1n : Nat}, +rd: {Se.ready(late, t, a1, a2, a3, a4) == True{} : Bool}, +ep: {Iv.power(late, t) == True{} : Bool}, +el: {U32.is_lt(Be.after(tm, p), Be.full(tm)) == True{} : Bool}, bt: M.Both(Be.Real(tm, r), Be.Left(tm, A.pred(r), M.lower(Be.after(tm, p), Be.whole()))), +tt: T.Le(lag, Nat.add(top, N)), +dd: Iv.Did(1n, wk, p, p0, tm)) -> Iv.Res(tm, late, codes, t, rs, rsO, N, D, q1, q2, q3, q4, V, top, E1, E2, E3, E4, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 0n, On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold))):
  (vo, y0) = inv
  (i1, y1) = y0
  (i2, y2) = y1
  (i3, y3) = y2
  (i4, y4) = y3
  (vk, y5) = y4
  (vu, y6) = y5
  (vw, y7) = y6
  (vh, y8) = y7
  (ve, y9) = y8
  (vm, y10) = y9
  (vn, vd) = y10
  (br, bl) = bt
  (Iv.St{a1, a2, a3, a4, M.lower(Be.after(tm, p), Be.whole()), tn, B1, B2, B3, B4, O, x1, x2, x3, x4, 0n <> done, todo, sold, A.pred(r), Nat.sub(lag, D), lagS, 1n, 0n, u1, u2, u3, u4, u5}, (Se.mix_on(tm, late, codes, t, a1, a2, a3, a4, p, tn, B1, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold, rd, el),
    (Or.ord_go(0n, f, done, todo, u0, u1, u2, u3, u4, u5, 0n, u1, u2, u3, u4, u5, Oc.awake(Iv.nap(B1)), Oc.awake(Iv.nap(B2)), Oc.awake(Iv.nap(B3)), Oc.awake(Iv.nap(B4)), Oc.awake(Iv.nap(O)), Iv.naps(B1, B2, B3, B4, O, x1, x2, x3, x4), Oc.slept(Iv.nap(O)), vo, o2, {==}, {==}, {==}, {==}, {==}, {==}), (works_b(B1, rs, N, q1, E1, Nat.mul(A.pred(r), D), lag, a1, u1, D, Nat.mul(r, D), a1, i1, step_on(r, a1, q1, D)), (works_b(B2, rs, N, q2, E2, Nat.mul(A.pred(r), D), lag, a2, u2, D, Nat.mul(r, D), a2, i2, step_on(r, a2, q2, D)), (works_b(B3, rs, N, q3, E3, Nat.mul(A.pred(r), D), lag, a3, u3, D, Nat.mul(r, D), a3, i3, step_on(r, a3, q3, D)), (works_b(B4, rs, N, q4, E4, Nat.mul(A.pred(r), D), lag, a4, u4, D, Nat.mul(r, D), a4, i4, step_on(r, a4, q4, D)), (bl, (out_done(O, rsO, r, u5, (%o2 : Iv.Out(O, rsO, r, _, u5); vu), A.pred(r), pred_up(r)), (flat(u0, N, Nat.sub(lag, D), top, less_top(lag, D, N, top, tt, fD)), ((%Equal.sym(Bool, Iv.power(late, t), True{}, ep) : Iv.Cold(_, Nat.sub(lag, D), top); Unit{}), (sell_step(tm, lagS, r, D, lag, Iv.held(O), V, br, ve), (vm, (did_more(wk, p, p0, tm, dd, lag0, lag, D, vn), (%wind_yes(tm, Be.after(tm, p), el) : Iv.Did(0n, 1n, _, p0, tm); did_step(wk, p, p0, tm, dd))))))))))))))))
