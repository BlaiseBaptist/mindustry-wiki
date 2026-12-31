import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./PyraIn.bend as In
import ./PyraLine.bend as Li
import ./PyraOrder.bend as Oc
import ./PyraSums.bend as Su
import ./PyraTable.bend as Ta
import ./PyraTurns.bend as Tu
import ./SurgeBeat.bend as Be
import ./SurgeOne.bend as On
import ./SurgeOrder.bend as Or
import ./SurgeSteps.bend as Se
import ./Timing.bend as T

# The invariant of the update loop of the 5x3 of SurgeOne.bend, whatever the
# neighbour order (codes) and the timing (tm).
# Written by explore/surge/gen/gen_inv.py and fill.py.
#
# N: the work asked in a tick. D: a step of work. q1 to q4: what an item of each
# kind is worth. lag: the work asked and not done. lagS: the same for what is sold.
# top: the most the smelter may be behind. r: steps left of the craft.
# u0 to u5: visits still to come of the smelter and the five belts.

def nap(x: On.Bt) -> Nat:
  match x:
    case On.Bt{b, low, n}:
      n

def held(x: On.Bt) -> Nat:
  match x:
    case On.Bt{b, low, n}:
      Li.count(b)

def naps(B1: On.Bt, B2: On.Bt, B3: On.Bt, B4: On.Bt, O: On.Bt, x1: Nat, x2: Nat, x3: Nat, x4: Nat) -> Nat:
  Nat.add(Oc.slept(nap(B1)), Nat.add(Oc.slept(nap(B2)), Nat.add(Oc.slept(nap(B3)), Nat.add(Oc.slept(nap(B4)), Nat.add(Oc.slept(nap(O)), Nat.add(Oc.slept(x1), Nat.add(Oc.slept(x2), Nat.add(Oc.slept(x3), Oc.slept(x4)))))))))

def In_b(x: On.Bt, +rs: +List<Ta.Page>, +N: Nat, +q: Nat, +E: Nat, +R: Nat, +lag: Nat, +a: Nat, +u: Nat) -> Data:
  match x:
    case On.Bt{b, low, n}:
      In.In(rs, N, q, 0n, E, R, lag, a, u, b, low, n)

# The outlet belt is empty when the craft ends.
def Out(x: On.Bt, +rs: +List<Ta.Page>, +r: Nat, +u0: Nat, +u5: Nat) -> Data:
  match x:
    case On.Bt{Li.P0{}, low, n}:
      M.Both({low == M.one() : U32}, T.Le(n, 60n))
    case On.Bt{b, low, n}:
      M.Both({n == 0n : Nat}, Sigma<&2, &2, Nat, v => M.Both(Ta.K(rs, b, low, v), T.Le(Nat.add(v, u0), Nat.add(r, u5)))>)

def wind(+tm: M.Timing, +p: U32) -> U32:
  M.lower(M.pick(U32.is_lt(p, Be.full(tm)), p, (p - Be.full(tm) : U32)), Be.whole())

# wk: the smelter has worked in this tick.
def Did(u0: Nat, wk: Nat, +p: U32, +p0: U32, +tm: M.Timing) -> Data:
  match u0:
    case 1n+k:
      M.Both({wk == 0n : Nat}, {p == p0 : U32})
    case 0n:
      match wk:
        case 0n:
          Unit
        case 1n+k:
          M.Both({k == 0n : Nat}, {p == wind(tm, Be.after(tm, p0)) : U32})

def Sell(tm: M.Timing, +lagS: Nat, +r: Nat, +D: Nat, +lag: Nat, +n: Nat, +V: Nat) -> Data:
  match tm:
    case M.Nominal{}:
      T.Le(Nat.add(lagS, Nat.mul(r, D)), Nat.add(lag, Nat.add(Nat.mul(n, V), Nat.mul(74n, D))))
    case M.Float{}:
      Unit

# There may be no power yet.
def Cold(on: Bool, +lag: Nat, +top: Nat) -> Data:
  match on:
    case True{}:
      Unit
    case False{}:
      T.Le(lag, top)

def power(+late: Bool, +t: B.Tick) -> Bool:
  Bool.not(late) || B.warm_of(t)

def Inv(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q1: Nat, +q2: Nat, +q3: Nat, +q4: Nat, +V: Nat, +top: Nat, +E1: Nat, +E2: Nat, +E3: Nat, +E4: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B2: On.Bt, +B3: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u4: Nat, +u5: Nat) -> Data:
  M.Both(Or.Ord(f, done, todo, u0, u1, u2, u3, u4, u5, Oc.awake(nap(B1)), Oc.awake(nap(B2)), Oc.awake(nap(B3)), Oc.awake(nap(B4)), Oc.awake(nap(O)), naps(B1, B2, B3, B4, O, x1, x2, x3, x4), Oc.slept(nap(O))), M.Both(In_b(B1, rs, N, q1, E1, Nat.mul(r, D), lag, a1, u1), M.Both(In_b(B2, rs, N, q2, E2, Nat.mul(r, D), lag, a2, u2), M.Both(In_b(B3, rs, N, q3, E3, Nat.mul(r, D), lag, a3, u3), M.Both(In_b(B4, rs, N, q4, E4, Nat.mul(r, D), lag, a4, u4), M.Both(Be.Left(tm, r, p), M.Both(Out(O, rsO, r, u0, u5), M.Both(T.Le(lag, Nat.add(top, Nat.mul(u0, N))), M.Both(Cold(power(late, t), lag, top), M.Both(Sell(tm, lagS, r, D, lag, held(O), V), M.Both(T.Le(sum0, Nat.add(lagS, Nat.mul(sold, V))), M.Both(T.Le(lag0, Nat.add(lag, Nat.mul(wk, D))), Did(u0, wk, p, p0, tm)))))))))))))

type St is Data:
  St{a1: Nat, a2: Nat, a3: Nat, a4: Nat, p: U32, tn: Nat, B1: On.Bt, B2: On.Bt, B3: On.Bt, B4: On.Bt, O: On.Bt, x1: Nat, x2: Nat, x3: Nat, x4: Nat, done: +List<Nat>, todo: +List<Nat>, sold: Nat, r: Nat, lag: Nat, lagS: Nat, wk: Nat, u0: Nat, u1: Nat, u2: Nat, u3: Nat, u4: Nat, u5: Nat}

def work_st(x: St) -> G.Work:
  match x:
    case St{a1, a2, a3, a4, p, tn, B1, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, u4, u5}:
      On.work(On.Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold)

def Inv_st(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q1: Nat, +q2: Nat, +q3: Nat, +q4: Nat, +V: Nat, +top: Nat, +E1: Nat, +E2: Nat, +E3: Nat, +E4: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, x: St) -> Data:
  match x:
    case St{+a1, +a2, +a3, +a4, +p, +tn, +B1, +B2, +B3, +B4, +O, +x1, +x2, +x3, +x4, +done, +todo, +sold, +r, +lag, +lagS, +wk, +u0, +u1, +u2, +u3, +u4, +u5}:
      Inv(tm, late, codes, t, rs, rsO, N, D, q1, q2, q3, q4, V, top, E1, E2, E3, E4, p0, sum0, lag0, f, a1, a2, a3, a4, p, tn, B1, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, u4, u5)

# After a visit there is a state in short form again.
def Res(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q1: Nat, +q2: Nat, +q3: Nat, +q4: Nat, +V: Nat, +top: Nat, +E1: Nat, +E2: Nat, +E3: Nat, +E4: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +w: G.Work) -> Data:
  Sigma<&2, &2, St, x => M.Both({w == work_st(x) : G.Work}, Inv_st(tm, late, codes, t, rs, rsO, N, D, q1, q2, q3, q4, V, top, E1, E2, E3, E4, p0, sum0, lag0, f, x))>

# ---- Small facts ----

def slept_most(n: Bool) -> T.Le(M.ones(n), 1n):
  match n:
    case True{}:
      {==}
    case False{}:
      {==}

def ones_of(+c: Bool, +b: Bool, +h: {c == b : Bool}, +n: Nat, +g: T.Le(M.ones(b), n)) -> T.Le(M.ones(c), n):
  %Equal.sym(Bool, c, b, h) : T.Le(M.ones(_), n)
  g

def ord_less(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u4: Nat, +u5: Nat, +v1: Nat, +v2: Nat, +v3: Nat, +v4: Nat, +v5: Nat, +s: Nat, +o: Nat, +s2: Nat, +o2: Nat, h: Or.Ord(f, done, todo, u0, u1, u2, u3, u4, u5, v1, v2, v3, v4, v5, s, o), +g: T.Le(s2, s), +k: T.Le(o2, o)) -> Or.Ord(f, done, todo, u0, u1, u2, u3, u4, u5, v1, v2, v3, v4, v5, s2, o2):
  (h0, r0) = h
  (h1, r1) = r0
  (h2, r2) = r1
  (h3, r3) = r2
  (h4, r4) = r3
  (h5, r5) = r4
  (hp, r6) = r5
  (hr, hf) = r6
  (h0, (h1, (h2, (h3, (h4, (h5, (hp, (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.K{11n}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{3n}}}, T.K{11n}}, T.Claim{T.V{2n}, T.V{3n}}], [Tu.tally(done, Tu.Each{}), Tu.tally(todo, Tu.Each{}), s2, s], (hr, (g, Unit{})), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{0n}, T.K{0n}}}, T.V{1n}}, T.V{2n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{0n}, T.K{0n}}}, T.V{3n}}, T.V{2n}}, T.Claim{T.V{1n}, T.V{3n}}], [Tu.tally(todo, Tu.Each{}), o2, f, o], (hf, (k, Unit{})), {==})))))))))

# ---- What the order says ----

def seat_0(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u4: Nat, +u5: Nat, +v1: Nat, +v2: Nat, +v3: Nat, +v4: Nat, +v5: Nat, +s: Nat, +o: Nat, h: Or.Ord(f, done, todo, u0, u1, u2, u3, u4, u5, v1, v2, v3, v4, v5, s, o)) -> Oc.Seat(Tu.Of{0n}, done, todo, 1n, u0):
  (h0, r0) = h
  h0

def seat_1(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u4: Nat, +u5: Nat, +v1: Nat, +v2: Nat, +v3: Nat, +v4: Nat, +v5: Nat, +s: Nat, +o: Nat, h: Or.Ord(f, done, todo, u0, u1, u2, u3, u4, u5, v1, v2, v3, v4, v5, s, o)) -> Oc.Seat(Tu.Of{1n}, done, todo, v1, u1):
  (h0, r0) = h
  (h1, r1) = r0
  h1

def seat_2(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u4: Nat, +u5: Nat, +v1: Nat, +v2: Nat, +v3: Nat, +v4: Nat, +v5: Nat, +s: Nat, +o: Nat, h: Or.Ord(f, done, todo, u0, u1, u2, u3, u4, u5, v1, v2, v3, v4, v5, s, o)) -> Oc.Seat(Tu.Of{2n}, done, todo, v2, u2):
  (h0, r0) = h
  (h1, r1) = r0
  (h2, r2) = r1
  h2

def seat_3(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u4: Nat, +u5: Nat, +v1: Nat, +v2: Nat, +v3: Nat, +v4: Nat, +v5: Nat, +s: Nat, +o: Nat, h: Or.Ord(f, done, todo, u0, u1, u2, u3, u4, u5, v1, v2, v3, v4, v5, s, o)) -> Oc.Seat(Tu.Of{3n}, done, todo, v3, u3):
  (h0, r0) = h
  (h1, r1) = r0
  (h2, r2) = r1
  (h3, r3) = r2
  h3

def seat_4(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u4: Nat, +u5: Nat, +v1: Nat, +v2: Nat, +v3: Nat, +v4: Nat, +v5: Nat, +s: Nat, +o: Nat, h: Or.Ord(f, done, todo, u0, u1, u2, u3, u4, u5, v1, v2, v3, v4, v5, s, o)) -> Oc.Seat(Tu.Of{4n}, done, todo, v4, u4):
  (h0, r0) = h
  (h1, r1) = r0
  (h2, r2) = r1
  (h3, r3) = r2
  (h4, r4) = r3
  h4

def seat_5(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u4: Nat, +u5: Nat, +v1: Nat, +v2: Nat, +v3: Nat, +v4: Nat, +v5: Nat, +s: Nat, +o: Nat, h: Or.Ord(f, done, todo, u0, u1, u2, u3, u4, u5, v1, v2, v3, v4, v5, s, o)) -> Oc.Seat(Tu.Of{5n}, done, todo, v5, u5):
  (h0, r0) = h
  (h1, r1) = r0
  (h2, r2) = r1
  (h3, r3) = r2
  (h4, r4) = r3
  (h5, r5) = r4
  h5

def ord_past(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u4: Nat, +u5: Nat, +v1: Nat, +v2: Nat, +v3: Nat, +v4: Nat, +v5: Nat, +s: Nat, +o: Nat, h: Or.Ord(f, done, todo, u0, u1, u2, u3, u4, u5, v1, v2, v3, v4, v5, s, o)) -> Oc.Cnt(Tu.Past{12n}, done, todo, 0n):
  (h0, r0) = h
  (h1, r1) = r0
  (h2, r2) = r1
  (h3, r3) = r2
  (h4, r4) = r3
  (h5, r5) = r4
  (hp, r6) = r5
  (g1, g2) = hp
  g1

def ord_fuel(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u4: Nat, +u5: Nat, +v1: Nat, +v2: Nat, +v3: Nat, +v4: Nat, +v5: Nat, +s: Nat, +o: Nat, h: Or.Ord(f, done, todo, u0, u1, u2, u3, u4, u5, v1, v2, v3, v4, v5, s, o)) -> Oc.Fuel(todo, o, f):
  (h0, r0) = h
  (h1, r1) = r0
  (h2, r2) = r1
  (h3, r3) = r2
  (h4, r4) = r3
  (h5, r5) = r4
  (hp, r6) = r5
  (hr, hf) = r6
  hf

def seat_most(+k: Tu.Meter, +done: +List<Nat>, +todo: +List<Nat>, +v: Nat, +u: Nat, +n: Nat, h: Oc.Seat(k, done, todo, v, u), +g: T.Le(v, n)) -> T.Le(u, n):
  (+h1, +h2) = h
  %h2 : T.Le(_, n)
  +e = {A.le_of_eq(Nat.add(Tu.tally(done, k), Tu.tally(todo, k)), v, h1) : T.Le(Nat.add(Tu.tally(done, k), Tu.tally(todo, k)), v)}
  T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.V{2n}, T.V{0n}}, T.V{3n}}, T.Claim{T.V{3n}, T.V{1n}}], [Tu.tally(todo, k), n, Tu.tally(done, k), v], (e, (g, Unit{})), {==})

def below(n: Nat, m: Nat, +h: T.Le(n, m), +e: {Nat.is_eq(n, m) == False{} : Bool}) -> T.Le(1n+n, m):
  match n m:
    case 0n 0n:
      Empty.absurd(T.Le(1n, 0n), A.true_false(e))
    case 0n 1n+k:
      A.zero_le(k)
    case 1n+j 0n:
      h
    case 1n+j 1n+k:
      below(j, k, h, e)

def awake_as(+n: Nat, +m: Nat, +c: Bool, +h: {Nat.is_eq(n, 60n) == c : Bool}, +g: {Nat.is_eq(m, 60n) == c : Bool}) -> {Oc.awake(n) == Oc.awake(m) : Nat}:
  %Equal.sym(Bool, Nat.is_eq(n, 60n), c, h) : {M.ones(Bool.not(_)) == Oc.awake(m) : Nat}
  %Equal.sym(Bool, Nat.is_eq(m, 60n), c, g) : {M.ones(Bool.not(c)) == M.ones(Bool.not(_)) : Nat}
  {==}

def awake_off(+n: Nat, +m: Nat, +h: {Nat.is_eq(n, 60n) == False{} : Bool}, +g: {Nat.is_eq(m, 60n) == True{} : Bool}) -> {Oc.awake(n) == 1n+Oc.awake(m) : Nat}:
  %Equal.sym(Bool, Nat.is_eq(n, 60n), False{}, h) : {M.ones(Bool.not(_)) == 1n+Oc.awake(m) : Nat}
  %Equal.sym(Bool, Nat.is_eq(m, 60n), True{}, g) : {1n == 1n+M.ones(Bool.not(_)) : Nat}
  {==}

def dry_le(+rs: +List<Ta.Page>, +N: Nat, +q: Nat, +C: Nat, +E: Nat, +R: Nat, +lag: Nat, +a: Nat, +u: Nat, +low: U32, +n: Nat, i: In.In(rs, N, q, C, E, R, lag, a, u, Li.P0{}, low, n)) -> T.Le(n, 60n):
  (w, r) = i
  (k, r2) = r
  (it, dr) = r2
  (lo, le) = dr
  le

def dry_zero(b: Li.Pos, +low: U32, +n: Nat, +so: M.Yes(Li.some(b)), +d: In.Dry(b, low, n)) -> {n == 0n : Nat}:
  match b:
    case Li.P0{}:
      Empty.absurd({n == 0n : Nat}, M.clash(so))
    case Li.P1{p}:
      d
    case Li.P2{p, q}:
      d
    case Li.P3{p, q, r}:
      d

def slid_b(v: Li.Slid, +rs: +List<Ta.Page>, +N: Nat, +q: Nat, +E: Nat, +R: Nat, +lag: Nat, +a: Nat, +u: Nat, i: In.In_s(v, rs, N, q, 0n, E, R, lag, a, u)) -> In_b(Se.bt(v), rs, N, q, E, R, lag, a, u):
  match v:
    case Li.Slid{b, low, g}:
      i

def slid_nap(v: Li.Slid) -> {Nat.is_eq(nap(Se.bt(v)), 60n) == False{} : Bool}:
  match v:
    case Li.Slid{b, low, g}:
      {==}

def late_most(+u0: Nat, +N: Nat, +lag: Nat, +top: Nat, +w: T.Le(lag, Nat.add(top, Nat.mul(u0, N))), +h: T.Le(u0, 1n)) -> T.Le(lag, Nat.add(top, N)):
  +m = {A.mul_le_mul_r(u0, 1n, N, h) : T.Le(Nat.mul(u0, N), Nat.mul(1n, N))}
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{3n}}}, T.Claim{T.V{3n}, T.Plus{T.V{2n}, T.K{0n}}}], [lag, top, N, Nat.mul(u0, N)], (w, (m, Unit{})), {==})

def not_ten(a: Nat, m: Nat, h: M.No(Nat.is_lt(a, m))) -> T.Le(m, a):
  match a m:
    case +a 0n:
      A.zero_le(a)
    case 0n 1n+k:
      Empty.absurd(T.Le(1n+k, 0n), A.true_false(h))
    case 1n+b 1n+k:
      not_ten(b, k, h)

def or_right(a: Bool, +b: Bool, h: M.Yes(b)) -> M.Yes(a || b):
  match a:
    case True{}:
      {==}
    case False{}:
      h

def two_of(+rs: +List<Ta.Page>, +speed: U32, +m: Nat, +jam: Bool, +ok: M.Yes(Ta.pages_fine(rs, rs, speed, m, jam)), +N: Nat, +q: Nat, +C: Nat, +E: Nat, +R: Nat, +lag: Nat, +a: Nat, +u: Nat, +b: Li.Pos, +low: U32, +n: Nat, i: In.In(rs, N, q, C, E, R, lag, a, u, b, low, n)) -> M.No(U32.is_le(M.one(), Li.second(b, speed))):
  (+w, r) = i
  (k, r2) = r
  Ta.k_two(rs, speed, m, jam, ok, b, low, w, k)

# ---- Parts of the invariant ----

def behind(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q1: Nat, +q2: Nat, +q3: Nat, +q4: Nat, +V: Nat, +top: Nat, +E1: Nat, +E2: Nat, +E3: Nat, +E4: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B2: On.Bt, +B3: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u4: Nat, +u5: Nat, inv: Inv(tm, late, codes, t, rs, rsO, N, D, q1, q2, q3, q4, V, top, E1, E2, E3, E4, p0, sum0, lag0, f, a1, a2, a3, a4, p, tn, B1, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, u4, u5)) -> T.Le(lag, Nat.add(top, N)):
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
  late_most(u0, N, lag, top, vw, seat_most(Tu.Of{0n}, done, todo, 1n, u0, 1n, seat_0(f, done, todo, u0, u1, u2, u3, u4, u5, Oc.awake(nap(B1)), Oc.awake(nap(B2)), Oc.awake(nap(B3)), Oc.awake(nap(B4)), Oc.awake(nap(O)), naps(B1, B2, B3, B4, O, x1, x2, x3, x4), Oc.slept(nap(O)), vo), {==}))

def seat_of_0(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q1: Nat, +q2: Nat, +q3: Nat, +q4: Nat, +V: Nat, +top: Nat, +E1: Nat, +E2: Nat, +E3: Nat, +E4: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B2: On.Bt, +B3: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u4: Nat, +u5: Nat, inv: Inv(tm, late, codes, t, rs, rsO, N, D, q1, q2, q3, q4, V, top, E1, E2, E3, E4, p0, sum0, lag0, f, a1, a2, a3, a4, p, tn, B1, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, u4, u5)) -> Oc.Seat(Tu.Of{0n}, done, todo, Oc.awake(0n), u0):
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
  seat_0(f, done, todo, u0, u1, u2, u3, u4, u5, Oc.awake(nap(B1)), Oc.awake(nap(B2)), Oc.awake(nap(B3)), Oc.awake(nap(B4)), Oc.awake(nap(O)), naps(B1, B2, B3, B4, O, x1, x2, x3, x4), Oc.slept(nap(O)), vo)

def seat_of_1(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q1: Nat, +q2: Nat, +q3: Nat, +q4: Nat, +V: Nat, +top: Nat, +E1: Nat, +E2: Nat, +E3: Nat, +E4: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B2: On.Bt, +B3: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u4: Nat, +u5: Nat, inv: Inv(tm, late, codes, t, rs, rsO, N, D, q1, q2, q3, q4, V, top, E1, E2, E3, E4, p0, sum0, lag0, f, a1, a2, a3, a4, p, tn, B1, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, u4, u5)) -> Oc.Seat(Tu.Of{1n}, done, todo, Oc.awake(nap(B1)), u1):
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
  seat_1(f, done, todo, u0, u1, u2, u3, u4, u5, Oc.awake(nap(B1)), Oc.awake(nap(B2)), Oc.awake(nap(B3)), Oc.awake(nap(B4)), Oc.awake(nap(O)), naps(B1, B2, B3, B4, O, x1, x2, x3, x4), Oc.slept(nap(O)), vo)

def seat_of_2(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q1: Nat, +q2: Nat, +q3: Nat, +q4: Nat, +V: Nat, +top: Nat, +E1: Nat, +E2: Nat, +E3: Nat, +E4: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B2: On.Bt, +B3: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u4: Nat, +u5: Nat, inv: Inv(tm, late, codes, t, rs, rsO, N, D, q1, q2, q3, q4, V, top, E1, E2, E3, E4, p0, sum0, lag0, f, a1, a2, a3, a4, p, tn, B1, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, u4, u5)) -> Oc.Seat(Tu.Of{2n}, done, todo, Oc.awake(nap(B2)), u2):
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
  seat_2(f, done, todo, u0, u1, u2, u3, u4, u5, Oc.awake(nap(B1)), Oc.awake(nap(B2)), Oc.awake(nap(B3)), Oc.awake(nap(B4)), Oc.awake(nap(O)), naps(B1, B2, B3, B4, O, x1, x2, x3, x4), Oc.slept(nap(O)), vo)

def seat_of_3(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q1: Nat, +q2: Nat, +q3: Nat, +q4: Nat, +V: Nat, +top: Nat, +E1: Nat, +E2: Nat, +E3: Nat, +E4: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B2: On.Bt, +B3: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u4: Nat, +u5: Nat, inv: Inv(tm, late, codes, t, rs, rsO, N, D, q1, q2, q3, q4, V, top, E1, E2, E3, E4, p0, sum0, lag0, f, a1, a2, a3, a4, p, tn, B1, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, u4, u5)) -> Oc.Seat(Tu.Of{3n}, done, todo, Oc.awake(nap(B3)), u3):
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
  seat_3(f, done, todo, u0, u1, u2, u3, u4, u5, Oc.awake(nap(B1)), Oc.awake(nap(B2)), Oc.awake(nap(B3)), Oc.awake(nap(B4)), Oc.awake(nap(O)), naps(B1, B2, B3, B4, O, x1, x2, x3, x4), Oc.slept(nap(O)), vo)

def seat_of_4(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q1: Nat, +q2: Nat, +q3: Nat, +q4: Nat, +V: Nat, +top: Nat, +E1: Nat, +E2: Nat, +E3: Nat, +E4: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B2: On.Bt, +B3: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u4: Nat, +u5: Nat, inv: Inv(tm, late, codes, t, rs, rsO, N, D, q1, q2, q3, q4, V, top, E1, E2, E3, E4, p0, sum0, lag0, f, a1, a2, a3, a4, p, tn, B1, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, u4, u5)) -> Oc.Seat(Tu.Of{4n}, done, todo, Oc.awake(nap(B4)), u4):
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
  seat_4(f, done, todo, u0, u1, u2, u3, u4, u5, Oc.awake(nap(B1)), Oc.awake(nap(B2)), Oc.awake(nap(B3)), Oc.awake(nap(B4)), Oc.awake(nap(O)), naps(B1, B2, B3, B4, O, x1, x2, x3, x4), Oc.slept(nap(O)), vo)

def seat_of_5(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q1: Nat, +q2: Nat, +q3: Nat, +q4: Nat, +V: Nat, +top: Nat, +E1: Nat, +E2: Nat, +E3: Nat, +E4: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B2: On.Bt, +B3: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u4: Nat, +u5: Nat, inv: Inv(tm, late, codes, t, rs, rsO, N, D, q1, q2, q3, q4, V, top, E1, E2, E3, E4, p0, sum0, lag0, f, a1, a2, a3, a4, p, tn, B1, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, u4, u5)) -> Oc.Seat(Tu.Of{5n}, done, todo, Oc.awake(nap(O)), u5):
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
  seat_5(f, done, todo, u0, u1, u2, u3, u4, u5, Oc.awake(nap(B1)), Oc.awake(nap(B2)), Oc.awake(nap(B3)), Oc.awake(nap(B4)), Oc.awake(nap(O)), naps(B1, B2, B3, B4, O, x1, x2, x3, x4), Oc.slept(nap(O)), vo)

def in_of_1(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q1: Nat, +q2: Nat, +q3: Nat, +q4: Nat, +V: Nat, +top: Nat, +E1: Nat, +E2: Nat, +E3: Nat, +E4: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B2: On.Bt, +B3: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u4: Nat, +u5: Nat, inv: Inv(tm, late, codes, t, rs, rsO, N, D, q1, q2, q3, q4, V, top, E1, E2, E3, E4, p0, sum0, lag0, f, a1, a2, a3, a4, p, tn, B1, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, u4, u5)) -> In_b(B1, rs, N, q1, E1, Nat.mul(r, D), lag, a1, u1):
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
  i1

def in_of_2(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q1: Nat, +q2: Nat, +q3: Nat, +q4: Nat, +V: Nat, +top: Nat, +E1: Nat, +E2: Nat, +E3: Nat, +E4: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B2: On.Bt, +B3: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u4: Nat, +u5: Nat, inv: Inv(tm, late, codes, t, rs, rsO, N, D, q1, q2, q3, q4, V, top, E1, E2, E3, E4, p0, sum0, lag0, f, a1, a2, a3, a4, p, tn, B1, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, u4, u5)) -> In_b(B2, rs, N, q2, E2, Nat.mul(r, D), lag, a2, u2):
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
  i2

def in_of_3(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q1: Nat, +q2: Nat, +q3: Nat, +q4: Nat, +V: Nat, +top: Nat, +E1: Nat, +E2: Nat, +E3: Nat, +E4: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B2: On.Bt, +B3: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u4: Nat, +u5: Nat, inv: Inv(tm, late, codes, t, rs, rsO, N, D, q1, q2, q3, q4, V, top, E1, E2, E3, E4, p0, sum0, lag0, f, a1, a2, a3, a4, p, tn, B1, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, u4, u5)) -> In_b(B3, rs, N, q3, E3, Nat.mul(r, D), lag, a3, u3):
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
  i3

def in_of_4(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q1: Nat, +q2: Nat, +q3: Nat, +q4: Nat, +V: Nat, +top: Nat, +E1: Nat, +E2: Nat, +E3: Nat, +E4: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B2: On.Bt, +B3: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u4: Nat, +u5: Nat, inv: Inv(tm, late, codes, t, rs, rsO, N, D, q1, q2, q3, q4, V, top, E1, E2, E3, E4, p0, sum0, lag0, f, a1, a2, a3, a4, p, tn, B1, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, u4, u5)) -> In_b(B4, rs, N, q4, E4, Nat.mul(r, D), lag, a4, u4):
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
  i4

def out_of(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q1: Nat, +q2: Nat, +q3: Nat, +q4: Nat, +V: Nat, +top: Nat, +E1: Nat, +E2: Nat, +E3: Nat, +E4: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B2: On.Bt, +B3: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u4: Nat, +u5: Nat, inv: Inv(tm, late, codes, t, rs, rsO, N, D, q1, q2, q3, q4, V, top, E1, E2, E3, E4, p0, sum0, lag0, f, a1, a2, a3, a4, p, tn, B1, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, u4, u5)) -> Out(O, rsO, r, u0, u5):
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
  vu

def left_of(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q1: Nat, +q2: Nat, +q3: Nat, +q4: Nat, +V: Nat, +top: Nat, +E1: Nat, +E2: Nat, +E3: Nat, +E4: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B2: On.Bt, +B3: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u4: Nat, +u5: Nat, inv: Inv(tm, late, codes, t, rs, rsO, N, D, q1, q2, q3, q4, V, top, E1, E2, E3, E4, p0, sum0, lag0, f, a1, a2, a3, a4, p, tn, B1, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, u4, u5)) -> Be.Left(tm, r, p):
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
  vk

def sell_of(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q1: Nat, +q2: Nat, +q3: Nat, +q4: Nat, +V: Nat, +top: Nat, +E1: Nat, +E2: Nat, +E3: Nat, +E4: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B2: On.Bt, +B3: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u4: Nat, +u5: Nat, inv: Inv(tm, late, codes, t, rs, rsO, N, D, q1, q2, q3, q4, V, top, E1, E2, E3, E4, p0, sum0, lag0, f, a1, a2, a3, a4, p, tn, B1, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, u4, u5)) -> Sell(tm, lagS, r, D, lag, held(O), V):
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
  ve

def acc_of(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q1: Nat, +q2: Nat, +q3: Nat, +q4: Nat, +V: Nat, +top: Nat, +E1: Nat, +E2: Nat, +E3: Nat, +E4: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B2: On.Bt, +B3: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u4: Nat, +u5: Nat, inv: Inv(tm, late, codes, t, rs, rsO, N, D, q1, q2, q3, q4, V, top, E1, E2, E3, E4, p0, sum0, lag0, f, a1, a2, a3, a4, p, tn, B1, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, u4, u5)) -> T.Le(sum0, Nat.add(lagS, Nat.mul(sold, V))):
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
  vm

def cold_of(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q1: Nat, +q2: Nat, +q3: Nat, +q4: Nat, +V: Nat, +top: Nat, +E1: Nat, +E2: Nat, +E3: Nat, +E4: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B2: On.Bt, +B3: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u4: Nat, +u5: Nat, inv: Inv(tm, late, codes, t, rs, rsO, N, D, q1, q2, q3, q4, V, top, E1, E2, E3, E4, p0, sum0, lag0, f, a1, a2, a3, a4, p, tn, B1, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, u4, u5)) -> Cold(power(late, t), lag, top):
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
  vh

def did_of(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q1: Nat, +q2: Nat, +q3: Nat, +q4: Nat, +V: Nat, +top: Nat, +E1: Nat, +E2: Nat, +E3: Nat, +E4: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B2: On.Bt, +B3: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u4: Nat, +u5: Nat, inv: Inv(tm, late, codes, t, rs, rsO, N, D, q1, q2, q3, q4, V, top, E1, E2, E3, E4, p0, sum0, lag0, f, a1, a2, a3, a4, p, tn, B1, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, u4, u5)) -> Did(u0, wk, p, p0, tm):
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
  vd

def past_of(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q1: Nat, +q2: Nat, +q3: Nat, +q4: Nat, +V: Nat, +top: Nat, +E1: Nat, +E2: Nat, +E3: Nat, +E4: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B2: On.Bt, +B3: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u4: Nat, +u5: Nat, inv: Inv(tm, late, codes, t, rs, rsO, N, D, q1, q2, q3, q4, V, top, E1, E2, E3, E4, p0, sum0, lag0, f, a1, a2, a3, a4, p, tn, B1, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, u4, u5)) -> Oc.Cnt(Tu.Past{12n}, done, todo, 0n):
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
  ord_past(f, done, todo, u0, u1, u2, u3, u4, u5, Oc.awake(nap(B1)), Oc.awake(nap(B2)), Oc.awake(nap(B3)), Oc.awake(nap(B4)), Oc.awake(nap(O)), naps(B1, B2, B3, B4, O, x1, x2, x3, x4), Oc.slept(nap(O)), vo)

def fuel_of(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q1: Nat, +q2: Nat, +q3: Nat, +q4: Nat, +V: Nat, +top: Nat, +E1: Nat, +E2: Nat, +E3: Nat, +E4: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B2: On.Bt, +B3: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u4: Nat, +u5: Nat, inv: Inv(tm, late, codes, t, rs, rsO, N, D, q1, q2, q3, q4, V, top, E1, E2, E3, E4, p0, sum0, lag0, f, a1, a2, a3, a4, p, tn, B1, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, u4, u5)) -> Oc.Fuel(todo, Oc.slept(nap(O)), f):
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
  ord_fuel(f, done, todo, u0, u1, u2, u3, u4, u5, Oc.awake(nap(B1)), Oc.awake(nap(B2)), Oc.awake(nap(B3)), Oc.awake(nap(B4)), Oc.awake(nap(O)), naps(B1, B2, B3, B4, O, x1, x2, x3, x4), Oc.slept(nap(O)), vo)

def five_most(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q1: Nat, +q2: Nat, +q3: Nat, +q4: Nat, +V: Nat, +top: Nat, +E1: Nat, +E2: Nat, +E3: Nat, +E4: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: On.Bt, +B2: On.Bt, +B3: On.Bt, +B4: On.Bt, +O: On.Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +u4: Nat, +u5: Nat, inv: Inv(tm, late, codes, t, rs, rsO, N, D, q1, q2, q3, q4, V, top, E1, E2, E3, E4, p0, sum0, lag0, f, a1, a2, a3, a4, p, tn, B1, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, u4, u5)) -> T.Le(u5, 1n):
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
  seat_most(Tu.Of{5n}, done, todo, Oc.awake(nap(O)), u5, 1n, seat_5(f, done, todo, u0, u1, u2, u3, u4, u5, Oc.awake(nap(B1)), Oc.awake(nap(B2)), Oc.awake(nap(B3)), Oc.awake(nap(B4)), Oc.awake(nap(O)), naps(B1, B2, B3, B4, O, x1, x2, x3, x4), Oc.slept(nap(O)), vo), slept_most(Bool.not(Nat.is_eq(nap(O), 60n))))

