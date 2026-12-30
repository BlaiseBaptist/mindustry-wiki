import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./PyraBeat.bend as Be
import ./PyraIn.bend as In
import ./PyraLine.bend as Li
import ./PyraOne.bend as On
import ./PyraOrder.bend as Or
import ./PyraSteps.bend as Se
import ./PyraSums.bend as Su
import ./PyraTable.bend as Ta
import ./PyraTurns.bend as Tu
import ./Timing.bend as T

# The invariant of the update loop of the 4x2 of PyraOne.bend, and that every visit
# keeps it, whatever the neighbour order (codes) and the timing (tm).
# Written by explore/pyratite/gen_loop.py and fill.py.
#
# N: the work asked in a tick. D: a step of work. q, qc: what a lead or sand item
# and a coal item are worth. lag: the work asked and not done. lagS: the same for
# what is sold. top: the most the mixer may be behind. r: steps left of the craft.
# u0 to u6: visits still to come of the mixer and the four belts.

def nap(x: On.Bt) -> Nat:
  match x:
    case On.Bt{b, low, n}:
      n

def held(x: On.Bt) -> Nat:
  match x:
    case On.Bt{b, low, n}:
      Li.count(b)

def naps(S: On.Bt, O: On.Bt, L: On.Bt, C: On.Bt, x: Nat, y: Nat, z: Nat) -> Nat:
  Nat.add(Or.slept(nap(S)), Nat.add(Or.slept(nap(O)), Nat.add(Or.slept(nap(L)), Nat.add(Or.slept(nap(C)), Nat.add(Or.slept(x), Nat.add(Or.slept(y), Or.slept(z)))))))

def In_b(x: On.Bt, +rs: +List<Ta.Page>, +N: Nat, +q: Nat, +C: Nat, +E: Nat, +R: Nat, +lag: Nat, +a: Nat, +u: Nat) -> Data:
  match x:
    case On.Bt{b, low, n}:
      In.In(rs, N, q, C, E, R, lag, a, u, b, low, n)

# The outlet belt is empty when the craft ends.
def Out(x: On.Bt, +rs: +List<Ta.Page>, +r: Nat, +u0: Nat, +u3: Nat) -> Data:
  match x:
    case On.Bt{Li.P0{}, low, n}:
      M.Both({low == M.one() : U32}, T.Le(n, 60n))
    case On.Bt{b, low, n}:
      M.Both({n == 0n : Nat}, Sigma<&2, &2, Nat, v => M.Both(Ta.K(rs, b, low, v), T.Le(Nat.add(v, u0), Nat.add(r, u3)))>)

def wind(+tm: M.Timing, +p: U32) -> U32:
  M.lower(M.pick(U32.is_lt(p, Be.full(tm)), p, (p - Be.full(tm) : U32)), Be.whole())

# wk: the mixer has worked in this tick.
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
      T.Le(Nat.add(lagS, Nat.mul(r, D)), Nat.add(lag, Nat.add(Nat.mul(n, V), Nat.mul(79n, D))))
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

def Inv(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +L: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat) -> Data:
  M.Both(Or.Ord(f, done, todo, u0, u1, u3, u5, u6, Or.awake(nap(S)), Or.awake(nap(O)), Or.awake(nap(L)), Or.awake(nap(C)), naps(S, O, L, C, x, y, z), Or.slept(nap(O))),
    M.Both(In_b(L, rsI, N, q, C1, E0, Nat.mul(r, D), lag, a, u5),
      M.Both(In_b(S, rsS, N, q, C1, E1, Nat.mul(r, D), lag, s, u1),
        M.Both(In_b(C, rsI, N, qc, C2, E2, Nat.mul(r, D), lag, c, u6),
          M.Both(Be.Left(tm, r, p),
            M.Both(Out(O, rsO, r, u0, u3),
              M.Both(T.Le(lag, Nat.add(top, Nat.mul(u0, N))),
                M.Both(Cold(power(late, t), lag, top),
                  M.Both(Sell(tm, lagS, r, D, lag, held(O), V),
                    M.Both(T.Le(sum0, Nat.add(lagS, Nat.mul(sold, V))),
                      M.Both(T.Le(lag0, Nat.add(lag, Nat.mul(wk, D))), Did(u0, wk, p, p0, tm))))))))))))

type St is Data:
  St{a: Nat, s: Nat, c: Nat, p: U32, tn: Nat, S: On.Bt, O: On.Bt, L: On.Bt, C: On.Bt, x: Nat, y: Nat, z: Nat, done: +List<Nat>, todo: +List<Nat>, sold: Nat, r: Nat, lag: Nat, lagS: Nat, wk: Nat, u0: Nat, u1: Nat, u3: Nat, u5: Nat, u6: Nat}

def work_st(x: St) -> G.Work:
  match x:
    case St{a, s, c, p, tn, S, O, L, C, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6}:
      On.work(On.Mx{a, s, c, p, tn}, S, O, L, C, x, y, z, done, todo, sold)

def Inv_st(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, x: St) -> Data:
  match x:
    case St{+a, +s, +c, +p, +tn, +S, +O, +L, +C, +x, +y, +z, +done, +todo, +sold, +r, +lag, +lagS, +wk, +u0, +u1, +u3, +u5, +u6}:
      Inv(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, a, s, c, p, tn, S, O, L, C, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6)

# After a visit there is a state in short form again.
def Res(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +w: G.Work) -> Data:
  Sigma<&2, &2, St, x => M.Both({w == work_st(x) : G.Work}, Inv_st(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, x))>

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

def ord_less(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, +v1: Nat, +v3: Nat, +v5: Nat, +v6: Nat, +s: Nat, +o: Nat, +s2: Nat, +o2: Nat, h: Or.Ord(f, done, todo, u0, u1, u3, u5, u6, v1, v3, v5, v6, s, o), +g: T.Le(s2, s), +k: T.Le(o2, o)) ->
    Or.Ord(f, done, todo, u0, u1, u3, u5, u6, v1, v3, v5, v6, s2, o2):
  (h0, r0) = h
  (h1, r1) = r0
  (h3, r3) = r1
  (h5, r5) = r3
  (h6, r6) = r5
  (hp, r7) = r6
  (hr, hf) = r7
  (h0, (h1, (h3, (h5, (h6, (hp, (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.K{9n}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{3n}}}, T.K{9n}}, T.Claim{T.V{2n}, T.V{3n}}], [Tu.tally(done, Tu.Each{}), Tu.tally(todo, Tu.Each{}), s2, s], (hr, (g, Unit{})), {==}),
    T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{0n}, T.K{0n}}}, T.V{1n}}, T.V{2n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{0n}, T.K{0n}}}, T.V{3n}}, T.V{2n}}, T.Claim{T.V{1n}, T.V{3n}}], [Tu.tally(todo, Tu.Each{}), o2, f, o], (hf, (k, Unit{})), {==}))))))))

def vis_2(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +L: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, inv: Inv(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, O, L, C, x, y, z, done, 2n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6)) -> Res(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 2n, On.work(On.Mx{a, s, c, p, tn}, S, O, L, C, x, y, z, done, todo, sold))):
  (vo, r0) = inv
  (vl, r1) = r0
  (vs, r2) = r1
  (vc, r3) = r2
  (vk, r4) = r3
  (vu, r5) = r4
  (vw, r6) = r5
  (vh, r7) = r6
  (ve, r8) = r7
  (vm, r9) = r8
  (vn, vd) = r9
  (St{a, s, c, p, tn, S, O, L, C, x, y, z, 2n <> done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6}, (Se.still_2(tm, late, codes, t, a, s, c, p, tn, S, O, L, C, x, y, z, done, todo, sold),
    (Or.ord_go(2n, f, done, todo, u0, u1, u3, u5, u6, u0, u1, u3, u5, u6, Or.awake(nap(S)), Or.awake(nap(O)), Or.awake(nap(L)), Or.awake(nap(C)), naps(S, O, L, C, x, y, z), Or.slept(nap(O)), vo, {==}, {==}, {==}, {==}, {==}, {==}), (vl, (vs, (vc, (vk, (vu, (vw, (vh, (ve, (vm, (vn, vd)))))))))))))

def vis_4(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +L: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, inv: Inv(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, O, L, C, x, y, z, done, 4n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6)) -> Res(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 4n, On.work(On.Mx{a, s, c, p, tn}, S, O, L, C, x, y, z, done, todo, sold))):
  (vo, r0) = inv
  (vl, r1) = r0
  (vs, r2) = r1
  (vc, r3) = r2
  (vk, r4) = r3
  (vu, r5) = r4
  (vw, r6) = r5
  (vh, r7) = r6
  (ve, r8) = r7
  (vm, r9) = r8
  (vn, vd) = r9
  (St{a, s, c, p, tn, S, O, L, C, x, y, z, 4n <> done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6}, (Se.still_4(tm, late, codes, t, a, s, c, p, tn, S, O, L, C, x, y, z, done, todo, sold),
    (Or.ord_go(4n, f, done, todo, u0, u1, u3, u5, u6, u0, u1, u3, u5, u6, Or.awake(nap(S)), Or.awake(nap(O)), Or.awake(nap(L)), Or.awake(nap(C)), naps(S, O, L, C, x, y, z), Or.slept(nap(O)), vo, {==}, {==}, {==}, {==}, {==}, {==}), (vl, (vs, (vc, (vk, (vu, (vw, (vh, (ve, (vm, (vn, vd)))))))))))))

def vis_10(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +L: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, inv: Inv(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, O, L, C, x, y, z, done, 10n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6)) -> Res(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 10n, On.work(On.Mx{a, s, c, p, tn}, S, O, L, C, x, y, z, done, todo, sold))):
  (vo, r0) = inv
  (vl, r1) = r0
  (vs, r2) = r1
  (vc, r3) = r2
  (vk, r4) = r3
  (vu, r5) = r4
  (vw, r6) = r5
  (vh, r7) = r6
  (ve, r8) = r7
  (vm, r9) = r8
  (vn, vd) = r9
  (St{a, s, c, p, tn, S, O, L, C, x, y, z, 10n <> done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6}, (Se.still_10(tm, late, codes, t, a, s, c, p, tn, S, O, L, C, x, y, z, done, todo, sold),
    (Or.ord_go(10n, f, done, todo, u0, u1, u3, u5, u6, u0, u1, u3, u5, u6, Or.awake(nap(S)), Or.awake(nap(O)), Or.awake(nap(L)), Or.awake(nap(C)), naps(S, O, L, C, x, y, z), Or.slept(nap(O)), vo, {==}, {==}, {==}, {==}, {==}, {==}), (vl, (vs, (vc, (vk, (vu, (vw, (vh, (ve, (vm, (vn, vd)))))))))))))

def vis_7.at(cc: Bool, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +L: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, inv: Inv(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, O, L, C, x, y, z, done, 7n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6), +g: {Nat.is_eq(Se.tire(x), 60n) == cc : Bool}) -> Res(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 7n, On.work(On.Mx{a, s, c, p, tn}, S, O, L, C, x, y, z, done, todo, sold))):
  match cc:
    case True{}:
      (vo, r0) = inv
      (vl, r1) = r0
      (vs, r2) = r1
      (vc, r3) = r2
      (vk, r4) = r3
      (vu, r5) = r4
      (vw, r6) = r5
      (vh, r7) = r6
      (ve, r8) = r7
      (vm, r9) = r8
      (vn, vd) = r9
      (St{a, s, c, p, tn, S, O, L, C, Se.tire(x), y, z, done, M.swap(todo), sold, r, lag, lagS, wk, u0, u1, u3, u5, u6}, (Se.sleep_7(tm, late, codes, t, a, s, c, p, tn, S, O, L, C, x, y, z, done, todo, sold, g),
        (Or.ord_nap(7n, f, done, todo, u0, u1, u3, u5, u6, u0, u1, u3, u5, u6, Or.awake(nap(S)), Or.awake(nap(O)), Or.awake(nap(L)), Or.awake(nap(C)), Or.awake(nap(S)), Or.awake(nap(O)), Or.awake(nap(L)), Or.awake(nap(C)), naps(S, O, L, C, x, y, z), Or.slept(nap(O)), naps(S, O, L, C, Se.tire(x), y, z), Or.slept(nap(O)), vo, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}}}}, T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{7n}, T.Plus{T.V{5n}, T.V{6n}}}}}}}}}, [T.Claim{T.V{4n}, T.K{1n}}], [Or.slept(nap(S)), Or.slept(nap(O)), Or.slept(nap(L)), Or.slept(nap(C)), Or.slept(Se.tire(x)), Or.slept(y), Or.slept(z), Or.slept(x)], (slept_most(Nat.is_eq(Se.tire(x), 60n)), Unit{}), {==}), A.le_succ(Or.slept(nap(O)))), (vl, (vs, (vc, (vk, (vu, (vw, (vh, (ve, (vm, (vn, vd)))))))))))))
    case False{}:
      (vo, r0) = inv
      (vl, r1) = r0
      (vs, r2) = r1
      (vc, r3) = r2
      (vk, r4) = r3
      (vu, r5) = r4
      (vw, r6) = r5
      (vh, r7) = r6
      (ve, r8) = r7
      (vm, r9) = r8
      (vn, vd) = r9
      (St{a, s, c, p, tn, S, O, L, C, Se.tire(x), y, z, 7n <> done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6}, (Se.idle_7(tm, late, codes, t, a, s, c, p, tn, S, O, L, C, x, y, z, done, todo, sold, g),
        (ord_less(f, 7n <> done, todo, u0, u1, u3, u5, u6, Or.awake(nap(S)), Or.awake(nap(O)), Or.awake(nap(L)), Or.awake(nap(C)), naps(S, O, L, C, x, y, z), Or.slept(nap(O)), naps(S, O, L, C, Se.tire(x), y, z), Or.slept(nap(O)), Or.ord_go(7n, f, done, todo, u0, u1, u3, u5, u6, u0, u1, u3, u5, u6, Or.awake(nap(S)), Or.awake(nap(O)), Or.awake(nap(L)), Or.awake(nap(C)), naps(S, O, L, C, x, y, z), Or.slept(nap(O)), vo, {==}, {==}, {==}, {==}, {==}, {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}}}}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{7n}, T.Plus{T.V{5n}, T.V{6n}}}}}}}}, [T.Claim{T.V{4n}, T.K{0n}}], [Or.slept(nap(S)), Or.slept(nap(O)), Or.slept(nap(L)), Or.slept(nap(C)), Or.slept(Se.tire(x)), Or.slept(y), Or.slept(z), Or.slept(x)], (ones_of(Nat.is_eq(Se.tire(x), 60n), False{}, g, 0n, {==}), Unit{}), {==}), A.le_refl(Or.slept(nap(O)))), (vl, (vs, (vc, (vk, (vu, (vw, (vh, (ve, (vm, (vn, vd)))))))))))))

def vis_7(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +L: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, inv: Inv(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, O, L, C, x, y, z, done, 7n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6)) -> Res(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 7n, On.work(On.Mx{a, s, c, p, tn}, S, O, L, C, x, y, z, done, todo, sold))):
  vis_7.at(Nat.is_eq(Se.tire(x), 60n), tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, a, s, c, p, tn, S, O, L, C, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, inv, {==})

def vis_8.at(cc: Bool, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +L: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, inv: Inv(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, O, L, C, x, y, z, done, 8n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6), +g: {Nat.is_eq(Se.tire(y), 60n) == cc : Bool}) -> Res(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 8n, On.work(On.Mx{a, s, c, p, tn}, S, O, L, C, x, y, z, done, todo, sold))):
  match cc:
    case True{}:
      (vo, r0) = inv
      (vl, r1) = r0
      (vs, r2) = r1
      (vc, r3) = r2
      (vk, r4) = r3
      (vu, r5) = r4
      (vw, r6) = r5
      (vh, r7) = r6
      (ve, r8) = r7
      (vm, r9) = r8
      (vn, vd) = r9
      (St{a, s, c, p, tn, S, O, L, C, x, Se.tire(y), z, done, M.swap(todo), sold, r, lag, lagS, wk, u0, u1, u3, u5, u6}, (Se.sleep_8(tm, late, codes, t, a, s, c, p, tn, S, O, L, C, x, y, z, done, todo, sold, g),
        (Or.ord_nap(8n, f, done, todo, u0, u1, u3, u5, u6, u0, u1, u3, u5, u6, Or.awake(nap(S)), Or.awake(nap(O)), Or.awake(nap(L)), Or.awake(nap(C)), Or.awake(nap(S)), Or.awake(nap(O)), Or.awake(nap(L)), Or.awake(nap(C)), naps(S, O, L, C, x, y, z), Or.slept(nap(O)), naps(S, O, L, C, x, Se.tire(y), z), Or.slept(nap(O)), vo, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}}}}, T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{7n}, T.V{6n}}}}}}}}}, [T.Claim{T.V{5n}, T.K{1n}}], [Or.slept(nap(S)), Or.slept(nap(O)), Or.slept(nap(L)), Or.slept(nap(C)), Or.slept(x), Or.slept(Se.tire(y)), Or.slept(z), Or.slept(y)], (slept_most(Nat.is_eq(Se.tire(y), 60n)), Unit{}), {==}), A.le_succ(Or.slept(nap(O)))), (vl, (vs, (vc, (vk, (vu, (vw, (vh, (ve, (vm, (vn, vd)))))))))))))
    case False{}:
      (vo, r0) = inv
      (vl, r1) = r0
      (vs, r2) = r1
      (vc, r3) = r2
      (vk, r4) = r3
      (vu, r5) = r4
      (vw, r6) = r5
      (vh, r7) = r6
      (ve, r8) = r7
      (vm, r9) = r8
      (vn, vd) = r9
      (St{a, s, c, p, tn, S, O, L, C, x, Se.tire(y), z, 8n <> done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6}, (Se.idle_8(tm, late, codes, t, a, s, c, p, tn, S, O, L, C, x, y, z, done, todo, sold, g),
        (ord_less(f, 8n <> done, todo, u0, u1, u3, u5, u6, Or.awake(nap(S)), Or.awake(nap(O)), Or.awake(nap(L)), Or.awake(nap(C)), naps(S, O, L, C, x, y, z), Or.slept(nap(O)), naps(S, O, L, C, x, Se.tire(y), z), Or.slept(nap(O)), Or.ord_go(8n, f, done, todo, u0, u1, u3, u5, u6, u0, u1, u3, u5, u6, Or.awake(nap(S)), Or.awake(nap(O)), Or.awake(nap(L)), Or.awake(nap(C)), naps(S, O, L, C, x, y, z), Or.slept(nap(O)), vo, {==}, {==}, {==}, {==}, {==}, {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}}}}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{7n}, T.V{6n}}}}}}}}, [T.Claim{T.V{5n}, T.K{0n}}], [Or.slept(nap(S)), Or.slept(nap(O)), Or.slept(nap(L)), Or.slept(nap(C)), Or.slept(x), Or.slept(Se.tire(y)), Or.slept(z), Or.slept(y)], (ones_of(Nat.is_eq(Se.tire(y), 60n), False{}, g, 0n, {==}), Unit{}), {==}), A.le_refl(Or.slept(nap(O)))), (vl, (vs, (vc, (vk, (vu, (vw, (vh, (ve, (vm, (vn, vd)))))))))))))

def vis_8(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +L: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, inv: Inv(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, O, L, C, x, y, z, done, 8n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6)) -> Res(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 8n, On.work(On.Mx{a, s, c, p, tn}, S, O, L, C, x, y, z, done, todo, sold))):
  vis_8.at(Nat.is_eq(Se.tire(y), 60n), tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, a, s, c, p, tn, S, O, L, C, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, inv, {==})

def vis_9.at(cc: Bool, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +L: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, inv: Inv(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, O, L, C, x, y, z, done, 9n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6), +g: {Nat.is_eq(Se.tire(z), 60n) == cc : Bool}) -> Res(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 9n, On.work(On.Mx{a, s, c, p, tn}, S, O, L, C, x, y, z, done, todo, sold))):
  match cc:
    case True{}:
      (vo, r0) = inv
      (vl, r1) = r0
      (vs, r2) = r1
      (vc, r3) = r2
      (vk, r4) = r3
      (vu, r5) = r4
      (vw, r6) = r5
      (vh, r7) = r6
      (ve, r8) = r7
      (vm, r9) = r8
      (vn, vd) = r9
      (St{a, s, c, p, tn, S, O, L, C, x, y, Se.tire(z), done, M.swap(todo), sold, r, lag, lagS, wk, u0, u1, u3, u5, u6}, (Se.sleep_9(tm, late, codes, t, a, s, c, p, tn, S, O, L, C, x, y, z, done, todo, sold, g),
        (Or.ord_nap(9n, f, done, todo, u0, u1, u3, u5, u6, u0, u1, u3, u5, u6, Or.awake(nap(S)), Or.awake(nap(O)), Or.awake(nap(L)), Or.awake(nap(C)), Or.awake(nap(S)), Or.awake(nap(O)), Or.awake(nap(L)), Or.awake(nap(C)), naps(S, O, L, C, x, y, z), Or.slept(nap(O)), naps(S, O, L, C, x, y, Se.tire(z)), Or.slept(nap(O)), vo, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}}}}, T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{7n}}}}}}}}}, [T.Claim{T.V{6n}, T.K{1n}}], [Or.slept(nap(S)), Or.slept(nap(O)), Or.slept(nap(L)), Or.slept(nap(C)), Or.slept(x), Or.slept(y), Or.slept(Se.tire(z)), Or.slept(z)], (slept_most(Nat.is_eq(Se.tire(z), 60n)), Unit{}), {==}), A.le_succ(Or.slept(nap(O)))), (vl, (vs, (vc, (vk, (vu, (vw, (vh, (ve, (vm, (vn, vd)))))))))))))
    case False{}:
      (vo, r0) = inv
      (vl, r1) = r0
      (vs, r2) = r1
      (vc, r3) = r2
      (vk, r4) = r3
      (vu, r5) = r4
      (vw, r6) = r5
      (vh, r7) = r6
      (ve, r8) = r7
      (vm, r9) = r8
      (vn, vd) = r9
      (St{a, s, c, p, tn, S, O, L, C, x, y, Se.tire(z), 9n <> done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6}, (Se.idle_9(tm, late, codes, t, a, s, c, p, tn, S, O, L, C, x, y, z, done, todo, sold, g),
        (ord_less(f, 9n <> done, todo, u0, u1, u3, u5, u6, Or.awake(nap(S)), Or.awake(nap(O)), Or.awake(nap(L)), Or.awake(nap(C)), naps(S, O, L, C, x, y, z), Or.slept(nap(O)), naps(S, O, L, C, x, y, Se.tire(z)), Or.slept(nap(O)), Or.ord_go(9n, f, done, todo, u0, u1, u3, u5, u6, u0, u1, u3, u5, u6, Or.awake(nap(S)), Or.awake(nap(O)), Or.awake(nap(L)), Or.awake(nap(C)), naps(S, O, L, C, x, y, z), Or.slept(nap(O)), vo, {==}, {==}, {==}, {==}, {==}, {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}}}}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{7n}}}}}}}}, [T.Claim{T.V{6n}, T.K{0n}}], [Or.slept(nap(S)), Or.slept(nap(O)), Or.slept(nap(L)), Or.slept(nap(C)), Or.slept(x), Or.slept(y), Or.slept(Se.tire(z)), Or.slept(z)], (ones_of(Nat.is_eq(Se.tire(z), 60n), False{}, g, 0n, {==}), Unit{}), {==}), A.le_refl(Or.slept(nap(O)))), (vl, (vs, (vc, (vk, (vu, (vw, (vh, (ve, (vm, (vn, vd)))))))))))))

def vis_9(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +L: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, inv: Inv(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, O, L, C, x, y, z, done, 9n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6)) -> Res(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 9n, On.work(On.Mx{a, s, c, p, tn}, S, O, L, C, x, y, z, done, todo, sold))):
  vis_9.at(Nat.is_eq(Se.tire(z), 60n), tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, a, s, c, p, tn, S, O, L, C, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, inv, {==})

# ---- What the order says ----

def seat_0(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, +v1: Nat, +v3: Nat, +v5: Nat, +v6: Nat, +s: Nat, +o: Nat, h: Or.Ord(f, done, todo, u0, u1, u3, u5, u6, v1, v3, v5, v6, s, o)) -> Or.Seat(Tu.Of{0n}, done, todo, 1n, u0):
  (h0, r0) = h
  h0

def seat_1(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, +v1: Nat, +v3: Nat, +v5: Nat, +v6: Nat, +s: Nat, +o: Nat, h: Or.Ord(f, done, todo, u0, u1, u3, u5, u6, v1, v3, v5, v6, s, o)) -> Or.Seat(Tu.Of{1n}, done, todo, v1, u1):
  (h0, r0) = h
  (h1, r1) = r0
  h1

def seat_3(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, +v1: Nat, +v3: Nat, +v5: Nat, +v6: Nat, +s: Nat, +o: Nat, h: Or.Ord(f, done, todo, u0, u1, u3, u5, u6, v1, v3, v5, v6, s, o)) -> Or.Seat(Tu.Of{3n}, done, todo, v3, u3):
  (h0, r0) = h
  (h1, r1) = r0
  (h2, r2) = r1
  h2

def seat_5(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, +v1: Nat, +v3: Nat, +v5: Nat, +v6: Nat, +s: Nat, +o: Nat, h: Or.Ord(f, done, todo, u0, u1, u3, u5, u6, v1, v3, v5, v6, s, o)) -> Or.Seat(Tu.Of{5n}, done, todo, v5, u5):
  (h0, r0) = h
  (h1, r1) = r0
  (h2, r2) = r1
  (h3, r3) = r2
  h3

def seat_6(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, +v1: Nat, +v3: Nat, +v5: Nat, +v6: Nat, +s: Nat, +o: Nat, h: Or.Ord(f, done, todo, u0, u1, u3, u5, u6, v1, v3, v5, v6, s, o)) -> Or.Seat(Tu.Of{6n}, done, todo, v6, u6):
  (h0, r0) = h
  (h1, r1) = r0
  (h2, r2) = r1
  (h3, r3) = r2
  (h4, r4) = r3
  h4

def seat_most(+k: Tu.Meter, +done: +List<Nat>, +todo: +List<Nat>, +v: Nat, +u: Nat, +n: Nat, h: Or.Seat(k, done, todo, v, u), +g: T.Le(v, n)) -> T.Le(u, n):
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

def awake_as(+n: Nat, +m: Nat, +c: Bool, +h: {Nat.is_eq(n, 60n) == c : Bool}, +g: {Nat.is_eq(m, 60n) == c : Bool}) -> {Or.awake(n) == Or.awake(m) : Nat}:
  %Equal.sym(Bool, Nat.is_eq(n, 60n), c, h) : {M.ones(Bool.not(_)) == Or.awake(m) : Nat}
  %Equal.sym(Bool, Nat.is_eq(m, 60n), c, g) : {M.ones(Bool.not(c)) == M.ones(Bool.not(_)) : Nat}
  {==}

def awake_off(+n: Nat, +m: Nat, +h: {Nat.is_eq(n, 60n) == False{} : Bool}, +g: {Nat.is_eq(m, 60n) == True{} : Bool}) -> {Or.awake(n) == 1n+Or.awake(m) : Nat}:
  %Equal.sym(Bool, Nat.is_eq(n, 60n), False{}, h) : {M.ones(Bool.not(_)) == 1n+Or.awake(m) : Nat}
  %Equal.sym(Bool, Nat.is_eq(m, 60n), True{}, g) : {1n == 1n+M.ones(Bool.not(_)) : Nat}
  {==}

def dry_le(+rs: +List<Ta.Page>, +N: Nat, +q: Nat, +C: Nat, +E: Nat, +R: Nat, +lag: Nat, +a: Nat, +u: Nat, +low: U32, +n: Nat, i: In.In(rs, N, q, C, E, R, lag, a, u, Li.P0{}, low, n)) -> T.Le(n, 60n):
  (w, r) = i
  (k, r2) = r
  (it, dr) = r2
  dr

def dry_zero(b: Li.Pos, +n: Nat, +so: M.Yes(Li.some(b)), +d: In.Dry(b, n)) -> {n == 0n : Nat}:
  match b:
    case Li.P0{}:
      Empty.absurd({n == 0n : Nat}, M.clash(so))
    case Li.P1{p}:
      d
    case Li.P2{p, q}:
      d
    case Li.P3{p, q, r}:
      d

def slid_b(v: Li.Slid, +rs: +List<Ta.Page>, +N: Nat, +q: Nat, +C: Nat, +E: Nat, +R: Nat, +lag: Nat, +a: Nat, +u: Nat, i: In.In_s(v, rs, N, q, C, E, R, lag, a, u)) -> In_b(Se.bt(v), rs, N, q, C, E, R, lag, a, u):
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

def coal_all(+room: Bool, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, L: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +late: Bool, +gain: U32, +full: U32, +near: +List<B.Way>, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +e: {Nat.is_lt(c, 10n) == room : Bool}) ->
    {Li.offer(2n, On.parts(late, gain, full, near), t, On.lane(6n, 2n, Game.South{}), On.work(On.Mx{a, s, c, p, tn}, S, O, L, C, x, y, z, done, todo, sold)) == On.gave(room, On.work(On.Mx{a, s, 1n+c, p, tn}, S, O, L, C, x, y, z, done, todo, sold)) : Maybe<&2, G.Work>}:
  match L:
    case On.Bt{+lb, +ll, +ln}:
      On.offer_coal.at(room, a, s, c, p, tn, S, O, lb, ll, ln, C, x, y, z, late, gain, full, near, t, done, todo, sold, e)

# ---- Block 1 ----

def dry_1.at(cc: Bool, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +mI: Nat, +mS: Nat, +mO: Nat, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), mI, True{})), +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fD: T.Le(N, D), +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, q)), +fE2: T.Le(E2, Nat.mul(5n, qc)), +f5I: T.Le(Nat.mul(mI, N), Nat.mul(5n, q)), +f5S: T.Le(Nat.mul(mS, N), Nat.mul(5n, q)), +f5C: T.Le(Nat.mul(mI, N), Nat.mul(5n, qc)), +f4I: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, q), C1)), +f4S: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(16n, q), C1)), +f4C: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, qc), C2)), +f9: T.Le(Nat.add(Nat.mul(1n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(79n, D), C1))), top), +f9C: T.Le(Nat.add(Nat.mul(0n, qc), Nat.add(Nat.mul(8n, qc), Nat.add(Nat.mul(79n, D), C2))), top), +fq: T.Le(Nat.mul(2n, q), Nat.mul(80n, D)), +fc: T.Le(Nat.mul(1n, qc), Nat.mul(80n, D)), +fV: T.Le(Nat.mul(80n, D), V), +fO: T.Le(mO, 79n), +f: Nat, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +O: On.Bt, +L: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, +low: U32, +n: Nat, inv: Inv(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, On.Bt{Li.P0{}, low, n}, O, L, C, x, y, z, done, 1n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6), +g: {Nat.is_eq(1n+n, 60n) == cc : Bool}, +o1: {Nat.is_eq(n, 60n) == False{} : Bool}, +o2: {u1 == 1n : Nat}, +le: T.Le(1n+n, 60n)) -> Res(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 1n, On.work(On.Mx{a, s, c, p, tn}, On.Bt{Li.P0{}, low, n}, O, L, C, x, y, z, done, todo, sold))):
  match cc:
    case True{}:
      (vo, r0) = inv
      (vl, r1) = r0
      (vs, r2) = r1
      (vc, r3) = r2
      (vk, r4) = r3
      (vu, r5) = r4
      (vw, r6) = r5
      (vh, r7) = r6
      (ve, r8) = r7
      (vm, r9) = r8
      (vn, vd) = r9
      (St{a, s, c, p, tn, On.Bt{Li.P0{}, M.one(), 1n+n}, O, L, C, x, y, z, done, M.swap(todo), sold, r, lag, lagS, wk, u0, 0n, u3, u5, u6}, (Se.sleep_1(tm, late, codes, t, a, s, c, p, tn, O, L, C, x, y, z, done, todo, sold, low, n, A.lt_of_succ_le(n, 60n, le), g),
        (Or.ord_nap(1n, f, done, todo, u0, u1, u3, u5, u6, u0, 0n, u3, u5, u6, Or.awake(nap(On.Bt{Li.P0{}, low, n})), Or.awake(nap(O)), Or.awake(nap(L)), Or.awake(nap(C)), Or.awake(nap(On.Bt{Li.P0{}, M.one(), 1n+n})), Or.awake(nap(O)), Or.awake(nap(L)), Or.awake(nap(C)), naps(On.Bt{Li.P0{}, low, n}, O, L, C, x, y, z), Or.slept(nap(O)), naps(On.Bt{Li.P0{}, M.one(), 1n+n}, O, L, C, x, y, z), Or.slept(nap(O)), vo, {==}, o2, {==}, {==}, {==}, {==}, {==}, awake_off(n, 1n+n, o1, g), {==}, {==}, {==}, T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}}}}, T.Plus{T.K{1n}, T.Plus{T.V{7n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}}}}}}, [T.Claim{T.V{0n}, T.K{1n}}], [Or.slept(nap(On.Bt{Li.P0{}, M.one(), 1n+n})), Or.slept(nap(O)), Or.slept(nap(L)), Or.slept(nap(C)), Or.slept(x), Or.slept(y), Or.slept(z), Or.slept(nap(On.Bt{Li.P0{}, low, n}))], (slept_most(Nat.is_eq(1n+n, 60n)), Unit{}), {==}), A.le_succ(Or.slept(nap(O)))), (vl, (In.in_nap(rsS, N, q, C1, E1, Nat.mul(r, D), lag, s, 0n, low, n, 1n+n, fE1, (%o2 : In.In(rsS, N, q, C1, E1, Nat.mul(r, D), lag, s, _, Li.P0{}, low, n); vs), iS, jS, le), (vc, (vk, (vu, (vw, (vh, (ve, (vm, (vn, vd)))))))))))))
    case False{}:
      (vo, r0) = inv
      (vl, r1) = r0
      (vs, r2) = r1
      (vc, r3) = r2
      (vk, r4) = r3
      (vu, r5) = r4
      (vw, r6) = r5
      (vh, r7) = r6
      (ve, r8) = r7
      (vm, r9) = r8
      (vn, vd) = r9
      (St{a, s, c, p, tn, On.Bt{Li.P0{}, M.one(), 1n+n}, O, L, C, x, y, z, 1n <> done, todo, sold, r, lag, lagS, wk, u0, 0n, u3, u5, u6}, (Se.idle_1(tm, late, codes, t, a, s, c, p, tn, O, L, C, x, y, z, done, todo, sold, low, n, A.lt_of_succ_le(n, 60n, le), g),
        ((%awake_as(n, 1n+n, False{}, o1, g) : Or.Ord(f, 1n <> done, todo, u0, 0n, u3, u5, u6, _, Or.awake(nap(O)), Or.awake(nap(L)), Or.awake(nap(C)), naps(On.Bt{Li.P0{}, M.one(), 1n+n}, O, L, C, x, y, z), Or.slept(nap(O))); ord_less(f, 1n <> done, todo, u0, 0n, u3, u5, u6, Or.awake(nap(On.Bt{Li.P0{}, low, n})), Or.awake(nap(O)), Or.awake(nap(L)), Or.awake(nap(C)), naps(On.Bt{Li.P0{}, low, n}, O, L, C, x, y, z), Or.slept(nap(O)), naps(On.Bt{Li.P0{}, M.one(), 1n+n}, O, L, C, x, y, z), Or.slept(nap(O)), Or.ord_go(1n, f, done, todo, u0, u1, u3, u5, u6, u0, 0n, u3, u5, u6, Or.awake(nap(On.Bt{Li.P0{}, low, n})), Or.awake(nap(O)), Or.awake(nap(L)), Or.awake(nap(C)), naps(On.Bt{Li.P0{}, low, n}, O, L, C, x, y, z), Or.slept(nap(O)), vo, {==}, o2, {==}, {==}, {==}, {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}}}}, T.Plus{T.V{7n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}}}}}, [T.Claim{T.V{0n}, T.K{0n}}], [Or.slept(nap(On.Bt{Li.P0{}, M.one(), 1n+n})), Or.slept(nap(O)), Or.slept(nap(L)), Or.slept(nap(C)), Or.slept(x), Or.slept(y), Or.slept(z), Or.slept(nap(On.Bt{Li.P0{}, low, n}))], (ones_of(Nat.is_eq(1n+n, 60n), False{}, g, 0n, {==}), Unit{}), {==}), A.le_refl(Or.slept(nap(O))))), (vl, (In.in_nap(rsS, N, q, C1, E1, Nat.mul(r, D), lag, s, 0n, low, n, 1n+n, fE1, (%o2 : In.In(rsS, N, q, C1, E1, Nat.mul(r, D), lag, s, _, Li.P0{}, low, n); vs), iS, jS, le), (vc, (vk, (vu, (vw, (vh, (ve, (vm, (vn, vd)))))))))))))

def dry_1.go(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +mI: Nat, +mS: Nat, +mO: Nat, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), mI, True{})), +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fD: T.Le(N, D), +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, q)), +fE2: T.Le(E2, Nat.mul(5n, qc)), +f5I: T.Le(Nat.mul(mI, N), Nat.mul(5n, q)), +f5S: T.Le(Nat.mul(mS, N), Nat.mul(5n, q)), +f5C: T.Le(Nat.mul(mI, N), Nat.mul(5n, qc)), +f4I: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, q), C1)), +f4S: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(16n, q), C1)), +f4C: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, qc), C2)), +f9: T.Le(Nat.add(Nat.mul(1n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(79n, D), C1))), top), +f9C: T.Le(Nat.add(Nat.mul(0n, qc), Nat.add(Nat.mul(8n, qc), Nat.add(Nat.mul(79n, D), C2))), top), +fq: T.Le(Nat.mul(2n, q), Nat.mul(80n, D)), +fc: T.Le(Nat.mul(1n, qc), Nat.mul(80n, D)), +fV: T.Le(Nat.mul(80n, D), V), +fO: T.Le(mO, 79n), +f: Nat, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +O: On.Bt, +L: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, +low: U32, +n: Nat, inv: Inv(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, On.Bt{Li.P0{}, low, n}, O, L, C, x, y, z, done, 1n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6), own: M.Both({Nat.is_eq(n, 60n) == False{} : Bool}, {u1 == 1n : Nat}), +le: T.Le(n, 60n)) -> Res(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 1n, On.work(On.Mx{a, s, c, p, tn}, On.Bt{Li.P0{}, low, n}, O, L, C, x, y, z, done, todo, sold))):
  (+o1, +o2) = own
  dry_1.at(Nat.is_eq(1n+n, 60n), tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, mI, mS, mO, okI, okS, okO, iI, iS, iO, jI, jS, jO, fD, fE0, fE1, fE2, f5I, f5S, f5C, f4I, f4S, f4C, f9, f9C, fq, fc, fV, fO, f, a, s, c, p, tn, O, L, C, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, low, n, inv, {==}, o1, o2, below(n, 60n, le, o1))

def seat_of_1(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +L: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, inv: Inv(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, a, s, c, p, tn, S, O, L, C, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6)) -> Or.Seat(Tu.Of{1n}, done, todo, Or.awake(nap(S)), u1):
  (vo, r0) = inv
  (vl, r1) = r0
  (vs, r2) = r1
  (vc, r3) = r2
  (vk, r4) = r3
  (vu, r5) = r4
  (vw, r6) = r5
  (vh, r7) = r6
  (ve, r8) = r7
  (vm, r9) = r8
  (vn, vd) = r9
  seat_1(f, done, todo, u0, u1, u3, u5, u6, Or.awake(nap(S)), Or.awake(nap(O)), Or.awake(nap(L)), Or.awake(nap(C)), naps(S, O, L, C, x, y, z), Or.slept(nap(O)), vo)

def in_of_1(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +L: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, inv: Inv(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, a, s, c, p, tn, S, O, L, C, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6)) -> In_b(S, rsS, N, q, C1, E1, Nat.mul(r, D), lag, s, u1):
  (vo, r0) = inv
  (vl, r1) = r0
  (vs, r2) = r1
  (vc, r3) = r2
  (vk, r4) = r3
  (vu, r5) = r4
  (vw, r6) = r5
  (vh, r7) = r6
  (ve, r8) = r7
  (vm, r9) = r8
  (vn, vd) = r9
  vs

def dry_1(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +mI: Nat, +mS: Nat, +mO: Nat, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), mI, True{})), +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fD: T.Le(N, D), +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, q)), +fE2: T.Le(E2, Nat.mul(5n, qc)), +f5I: T.Le(Nat.mul(mI, N), Nat.mul(5n, q)), +f5S: T.Le(Nat.mul(mS, N), Nat.mul(5n, q)), +f5C: T.Le(Nat.mul(mI, N), Nat.mul(5n, qc)), +f4I: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, q), C1)), +f4S: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(16n, q), C1)), +f4C: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, qc), C2)), +f9: T.Le(Nat.add(Nat.mul(1n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(79n, D), C1))), top), +f9C: T.Le(Nat.add(Nat.mul(0n, qc), Nat.add(Nat.mul(8n, qc), Nat.add(Nat.mul(79n, D), C2))), top), +fq: T.Le(Nat.mul(2n, q), Nat.mul(80n, D)), +fc: T.Le(Nat.mul(1n, qc), Nat.mul(80n, D)), +fV: T.Le(Nat.mul(80n, D), V), +fO: T.Le(mO, 79n), +f: Nat, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +O: On.Bt, +L: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, +low: U32, +n: Nat, +inv: Inv(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, On.Bt{Li.P0{}, low, n}, O, L, C, x, y, z, done, 1n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6)) -> Res(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 1n, On.work(On.Mx{a, s, c, p, tn}, On.Bt{Li.P0{}, low, n}, O, L, C, x, y, z, done, todo, sold))):
  dry_1.go(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, mI, mS, mO, okI, okS, okO, iI, iS, iO, jI, jS, jO, fD, fE0, fE1, fE2, f5I, f5S, f5C, f4I, f4S, f4C, f9, f9C, fq, fc, fV, fO, f, a, s, c, p, tn, O, L, C, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, low, n, inv,
    Or.seat_own(1n, done, todo, n, u1, seat_of_1(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, On.Bt{Li.P0{}, low, n}, O, L, C, x, y, z, done, 1n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, inv), {==}),
    dry_le(rsS, N, q, C1, E1, Nat.mul(r, D), lag, s, u1, low, n, in_of_1(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, On.Bt{Li.P0{}, low, n}, O, L, C, x, y, z, done, 1n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, inv)))

# ---- Block 5 ----

def dry_5.at(cc: Bool, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +mI: Nat, +mS: Nat, +mO: Nat, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), mI, True{})), +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fD: T.Le(N, D), +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, q)), +fE2: T.Le(E2, Nat.mul(5n, qc)), +f5I: T.Le(Nat.mul(mI, N), Nat.mul(5n, q)), +f5S: T.Le(Nat.mul(mS, N), Nat.mul(5n, q)), +f5C: T.Le(Nat.mul(mI, N), Nat.mul(5n, qc)), +f4I: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, q), C1)), +f4S: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(16n, q), C1)), +f4C: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, qc), C2)), +f9: T.Le(Nat.add(Nat.mul(1n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(79n, D), C1))), top), +f9C: T.Le(Nat.add(Nat.mul(0n, qc), Nat.add(Nat.mul(8n, qc), Nat.add(Nat.mul(79n, D), C2))), top), +fq: T.Le(Nat.mul(2n, q), Nat.mul(80n, D)), +fc: T.Le(Nat.mul(1n, qc), Nat.mul(80n, D)), +fV: T.Le(Nat.mul(80n, D), V), +fO: T.Le(mO, 79n), +f: Nat, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, +low: U32, +n: Nat, inv: Inv(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, O, On.Bt{Li.P0{}, low, n}, C, x, y, z, done, 5n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6), +g: {Nat.is_eq(1n+n, 60n) == cc : Bool}, +o1: {Nat.is_eq(n, 60n) == False{} : Bool}, +o2: {u5 == 1n : Nat}, +le: T.Le(1n+n, 60n)) -> Res(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 5n, On.work(On.Mx{a, s, c, p, tn}, S, O, On.Bt{Li.P0{}, low, n}, C, x, y, z, done, todo, sold))):
  match cc:
    case True{}:
      (vo, r0) = inv
      (vl, r1) = r0
      (vs, r2) = r1
      (vc, r3) = r2
      (vk, r4) = r3
      (vu, r5) = r4
      (vw, r6) = r5
      (vh, r7) = r6
      (ve, r8) = r7
      (vm, r9) = r8
      (vn, vd) = r9
      (St{a, s, c, p, tn, S, O, On.Bt{Li.P0{}, M.one(), 1n+n}, C, x, y, z, done, M.swap(todo), sold, r, lag, lagS, wk, u0, u1, u3, 0n, u6}, (Se.sleep_5(tm, late, codes, t, a, s, c, p, tn, S, O, C, x, y, z, done, todo, sold, low, n, A.lt_of_succ_le(n, 60n, le), g),
        (Or.ord_nap(5n, f, done, todo, u0, u1, u3, u5, u6, u0, u1, u3, 0n, u6, Or.awake(nap(S)), Or.awake(nap(O)), Or.awake(nap(On.Bt{Li.P0{}, low, n})), Or.awake(nap(C)), Or.awake(nap(S)), Or.awake(nap(O)), Or.awake(nap(On.Bt{Li.P0{}, M.one(), 1n+n})), Or.awake(nap(C)), naps(S, O, On.Bt{Li.P0{}, low, n}, C, x, y, z), Or.slept(nap(O)), naps(S, O, On.Bt{Li.P0{}, M.one(), 1n+n}, C, x, y, z), Or.slept(nap(O)), vo, {==}, {==}, {==}, o2, {==}, {==}, {==}, {==}, {==}, awake_off(n, 1n+n, o1, g), {==}, T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}}}}, T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{7n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}}}}}}, [T.Claim{T.V{2n}, T.K{1n}}], [Or.slept(nap(S)), Or.slept(nap(O)), Or.slept(nap(On.Bt{Li.P0{}, M.one(), 1n+n})), Or.slept(nap(C)), Or.slept(x), Or.slept(y), Or.slept(z), Or.slept(nap(On.Bt{Li.P0{}, low, n}))], (slept_most(Nat.is_eq(1n+n, 60n)), Unit{}), {==}), A.le_succ(Or.slept(nap(O)))), (In.in_nap(rsI, N, q, C1, E0, Nat.mul(r, D), lag, a, 0n, low, n, 1n+n, fE0, (%o2 : In.In(rsI, N, q, C1, E0, Nat.mul(r, D), lag, a, _, Li.P0{}, low, n); vl), iI, jI, le), (vs, (vc, (vk, (vu, (vw, (vh, (ve, (vm, (vn, vd)))))))))))))
    case False{}:
      (vo, r0) = inv
      (vl, r1) = r0
      (vs, r2) = r1
      (vc, r3) = r2
      (vk, r4) = r3
      (vu, r5) = r4
      (vw, r6) = r5
      (vh, r7) = r6
      (ve, r8) = r7
      (vm, r9) = r8
      (vn, vd) = r9
      (St{a, s, c, p, tn, S, O, On.Bt{Li.P0{}, M.one(), 1n+n}, C, x, y, z, 5n <> done, todo, sold, r, lag, lagS, wk, u0, u1, u3, 0n, u6}, (Se.idle_5(tm, late, codes, t, a, s, c, p, tn, S, O, C, x, y, z, done, todo, sold, low, n, A.lt_of_succ_le(n, 60n, le), g),
        ((%awake_as(n, 1n+n, False{}, o1, g) : Or.Ord(f, 5n <> done, todo, u0, u1, u3, 0n, u6, Or.awake(nap(S)), Or.awake(nap(O)), _, Or.awake(nap(C)), naps(S, O, On.Bt{Li.P0{}, M.one(), 1n+n}, C, x, y, z), Or.slept(nap(O))); ord_less(f, 5n <> done, todo, u0, u1, u3, 0n, u6, Or.awake(nap(S)), Or.awake(nap(O)), Or.awake(nap(On.Bt{Li.P0{}, low, n})), Or.awake(nap(C)), naps(S, O, On.Bt{Li.P0{}, low, n}, C, x, y, z), Or.slept(nap(O)), naps(S, O, On.Bt{Li.P0{}, M.one(), 1n+n}, C, x, y, z), Or.slept(nap(O)), Or.ord_go(5n, f, done, todo, u0, u1, u3, u5, u6, u0, u1, u3, 0n, u6, Or.awake(nap(S)), Or.awake(nap(O)), Or.awake(nap(On.Bt{Li.P0{}, low, n})), Or.awake(nap(C)), naps(S, O, On.Bt{Li.P0{}, low, n}, C, x, y, z), Or.slept(nap(O)), vo, {==}, {==}, {==}, o2, {==}, {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}}}}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{7n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}}}}}, [T.Claim{T.V{2n}, T.K{0n}}], [Or.slept(nap(S)), Or.slept(nap(O)), Or.slept(nap(On.Bt{Li.P0{}, M.one(), 1n+n})), Or.slept(nap(C)), Or.slept(x), Or.slept(y), Or.slept(z), Or.slept(nap(On.Bt{Li.P0{}, low, n}))], (ones_of(Nat.is_eq(1n+n, 60n), False{}, g, 0n, {==}), Unit{}), {==}), A.le_refl(Or.slept(nap(O))))), (In.in_nap(rsI, N, q, C1, E0, Nat.mul(r, D), lag, a, 0n, low, n, 1n+n, fE0, (%o2 : In.In(rsI, N, q, C1, E0, Nat.mul(r, D), lag, a, _, Li.P0{}, low, n); vl), iI, jI, le), (vs, (vc, (vk, (vu, (vw, (vh, (ve, (vm, (vn, vd)))))))))))))

def dry_5.go(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +mI: Nat, +mS: Nat, +mO: Nat, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), mI, True{})), +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fD: T.Le(N, D), +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, q)), +fE2: T.Le(E2, Nat.mul(5n, qc)), +f5I: T.Le(Nat.mul(mI, N), Nat.mul(5n, q)), +f5S: T.Le(Nat.mul(mS, N), Nat.mul(5n, q)), +f5C: T.Le(Nat.mul(mI, N), Nat.mul(5n, qc)), +f4I: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, q), C1)), +f4S: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(16n, q), C1)), +f4C: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, qc), C2)), +f9: T.Le(Nat.add(Nat.mul(1n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(79n, D), C1))), top), +f9C: T.Le(Nat.add(Nat.mul(0n, qc), Nat.add(Nat.mul(8n, qc), Nat.add(Nat.mul(79n, D), C2))), top), +fq: T.Le(Nat.mul(2n, q), Nat.mul(80n, D)), +fc: T.Le(Nat.mul(1n, qc), Nat.mul(80n, D)), +fV: T.Le(Nat.mul(80n, D), V), +fO: T.Le(mO, 79n), +f: Nat, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, +low: U32, +n: Nat, inv: Inv(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, O, On.Bt{Li.P0{}, low, n}, C, x, y, z, done, 5n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6), own: M.Both({Nat.is_eq(n, 60n) == False{} : Bool}, {u5 == 1n : Nat}), +le: T.Le(n, 60n)) -> Res(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 5n, On.work(On.Mx{a, s, c, p, tn}, S, O, On.Bt{Li.P0{}, low, n}, C, x, y, z, done, todo, sold))):
  (+o1, +o2) = own
  dry_5.at(Nat.is_eq(1n+n, 60n), tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, mI, mS, mO, okI, okS, okO, iI, iS, iO, jI, jS, jO, fD, fE0, fE1, fE2, f5I, f5S, f5C, f4I, f4S, f4C, f9, f9C, fq, fc, fV, fO, f, a, s, c, p, tn, S, O, C, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, low, n, inv, {==}, o1, o2, below(n, 60n, le, o1))

def seat_of_5(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +L: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, inv: Inv(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, a, s, c, p, tn, S, O, L, C, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6)) -> Or.Seat(Tu.Of{5n}, done, todo, Or.awake(nap(L)), u5):
  (vo, r0) = inv
  (vl, r1) = r0
  (vs, r2) = r1
  (vc, r3) = r2
  (vk, r4) = r3
  (vu, r5) = r4
  (vw, r6) = r5
  (vh, r7) = r6
  (ve, r8) = r7
  (vm, r9) = r8
  (vn, vd) = r9
  seat_5(f, done, todo, u0, u1, u3, u5, u6, Or.awake(nap(S)), Or.awake(nap(O)), Or.awake(nap(L)), Or.awake(nap(C)), naps(S, O, L, C, x, y, z), Or.slept(nap(O)), vo)

def in_of_5(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +L: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, inv: Inv(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, a, s, c, p, tn, S, O, L, C, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6)) -> In_b(L, rsI, N, q, C1, E0, Nat.mul(r, D), lag, a, u5):
  (vo, r0) = inv
  (vl, r1) = r0
  (vs, r2) = r1
  (vc, r3) = r2
  (vk, r4) = r3
  (vu, r5) = r4
  (vw, r6) = r5
  (vh, r7) = r6
  (ve, r8) = r7
  (vm, r9) = r8
  (vn, vd) = r9
  vl

def dry_5(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +mI: Nat, +mS: Nat, +mO: Nat, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), mI, True{})), +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fD: T.Le(N, D), +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, q)), +fE2: T.Le(E2, Nat.mul(5n, qc)), +f5I: T.Le(Nat.mul(mI, N), Nat.mul(5n, q)), +f5S: T.Le(Nat.mul(mS, N), Nat.mul(5n, q)), +f5C: T.Le(Nat.mul(mI, N), Nat.mul(5n, qc)), +f4I: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, q), C1)), +f4S: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(16n, q), C1)), +f4C: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, qc), C2)), +f9: T.Le(Nat.add(Nat.mul(1n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(79n, D), C1))), top), +f9C: T.Le(Nat.add(Nat.mul(0n, qc), Nat.add(Nat.mul(8n, qc), Nat.add(Nat.mul(79n, D), C2))), top), +fq: T.Le(Nat.mul(2n, q), Nat.mul(80n, D)), +fc: T.Le(Nat.mul(1n, qc), Nat.mul(80n, D)), +fV: T.Le(Nat.mul(80n, D), V), +fO: T.Le(mO, 79n), +f: Nat, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, +low: U32, +n: Nat, +inv: Inv(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, O, On.Bt{Li.P0{}, low, n}, C, x, y, z, done, 5n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6)) -> Res(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 5n, On.work(On.Mx{a, s, c, p, tn}, S, O, On.Bt{Li.P0{}, low, n}, C, x, y, z, done, todo, sold))):
  dry_5.go(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, mI, mS, mO, okI, okS, okO, iI, iS, iO, jI, jS, jO, fD, fE0, fE1, fE2, f5I, f5S, f5C, f4I, f4S, f4C, f9, f9C, fq, fc, fV, fO, f, a, s, c, p, tn, S, O, C, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, low, n, inv,
    Or.seat_own(5n, done, todo, n, u5, seat_of_5(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, O, On.Bt{Li.P0{}, low, n}, C, x, y, z, done, 5n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, inv), {==}),
    dry_le(rsI, N, q, C1, E0, Nat.mul(r, D), lag, a, u5, low, n, in_of_5(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, O, On.Bt{Li.P0{}, low, n}, C, x, y, z, done, 5n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, inv)))

# ---- Block 6 ----

def dry_6.at(cc: Bool, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +mI: Nat, +mS: Nat, +mO: Nat, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), mI, True{})), +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fD: T.Le(N, D), +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, q)), +fE2: T.Le(E2, Nat.mul(5n, qc)), +f5I: T.Le(Nat.mul(mI, N), Nat.mul(5n, q)), +f5S: T.Le(Nat.mul(mS, N), Nat.mul(5n, q)), +f5C: T.Le(Nat.mul(mI, N), Nat.mul(5n, qc)), +f4I: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, q), C1)), +f4S: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(16n, q), C1)), +f4C: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, qc), C2)), +f9: T.Le(Nat.add(Nat.mul(1n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(79n, D), C1))), top), +f9C: T.Le(Nat.add(Nat.mul(0n, qc), Nat.add(Nat.mul(8n, qc), Nat.add(Nat.mul(79n, D), C2))), top), +fq: T.Le(Nat.mul(2n, q), Nat.mul(80n, D)), +fc: T.Le(Nat.mul(1n, qc), Nat.mul(80n, D)), +fV: T.Le(Nat.mul(80n, D), V), +fO: T.Le(mO, 79n), +f: Nat, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +L: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, +low: U32, +n: Nat, inv: Inv(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, O, L, On.Bt{Li.P0{}, low, n}, x, y, z, done, 6n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6), +g: {Nat.is_eq(1n+n, 60n) == cc : Bool}, +o1: {Nat.is_eq(n, 60n) == False{} : Bool}, +o2: {u6 == 1n : Nat}, +le: T.Le(1n+n, 60n)) -> Res(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 6n, On.work(On.Mx{a, s, c, p, tn}, S, O, L, On.Bt{Li.P0{}, low, n}, x, y, z, done, todo, sold))):
  match cc:
    case True{}:
      (vo, r0) = inv
      (vl, r1) = r0
      (vs, r2) = r1
      (vc, r3) = r2
      (vk, r4) = r3
      (vu, r5) = r4
      (vw, r6) = r5
      (vh, r7) = r6
      (ve, r8) = r7
      (vm, r9) = r8
      (vn, vd) = r9
      (St{a, s, c, p, tn, S, O, L, On.Bt{Li.P0{}, M.one(), 1n+n}, x, y, z, done, M.swap(todo), sold, r, lag, lagS, wk, u0, u1, u3, u5, 0n}, (Se.sleep_6(tm, late, codes, t, a, s, c, p, tn, S, O, L, x, y, z, done, todo, sold, low, n, A.lt_of_succ_le(n, 60n, le), g),
        (Or.ord_nap(6n, f, done, todo, u0, u1, u3, u5, u6, u0, u1, u3, u5, 0n, Or.awake(nap(S)), Or.awake(nap(O)), Or.awake(nap(L)), Or.awake(nap(On.Bt{Li.P0{}, low, n})), Or.awake(nap(S)), Or.awake(nap(O)), Or.awake(nap(L)), Or.awake(nap(On.Bt{Li.P0{}, M.one(), 1n+n})), naps(S, O, L, On.Bt{Li.P0{}, low, n}, x, y, z), Or.slept(nap(O)), naps(S, O, L, On.Bt{Li.P0{}, M.one(), 1n+n}, x, y, z), Or.slept(nap(O)), vo, {==}, {==}, {==}, {==}, o2, {==}, {==}, {==}, {==}, {==}, awake_off(n, 1n+n, o1, g), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}}}}, T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{7n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}}}}}}, [T.Claim{T.V{3n}, T.K{1n}}], [Or.slept(nap(S)), Or.slept(nap(O)), Or.slept(nap(L)), Or.slept(nap(On.Bt{Li.P0{}, M.one(), 1n+n})), Or.slept(x), Or.slept(y), Or.slept(z), Or.slept(nap(On.Bt{Li.P0{}, low, n}))], (slept_most(Nat.is_eq(1n+n, 60n)), Unit{}), {==}), A.le_succ(Or.slept(nap(O)))), (vl, (vs, (In.in_nap(rsI, N, qc, C2, E2, Nat.mul(r, D), lag, c, 0n, low, n, 1n+n, fE2, (%o2 : In.In(rsI, N, qc, C2, E2, Nat.mul(r, D), lag, c, _, Li.P0{}, low, n); vc), iI, jI, le), (vk, (vu, (vw, (vh, (ve, (vm, (vn, vd)))))))))))))
    case False{}:
      (vo, r0) = inv
      (vl, r1) = r0
      (vs, r2) = r1
      (vc, r3) = r2
      (vk, r4) = r3
      (vu, r5) = r4
      (vw, r6) = r5
      (vh, r7) = r6
      (ve, r8) = r7
      (vm, r9) = r8
      (vn, vd) = r9
      (St{a, s, c, p, tn, S, O, L, On.Bt{Li.P0{}, M.one(), 1n+n}, x, y, z, 6n <> done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, 0n}, (Se.idle_6(tm, late, codes, t, a, s, c, p, tn, S, O, L, x, y, z, done, todo, sold, low, n, A.lt_of_succ_le(n, 60n, le), g),
        ((%awake_as(n, 1n+n, False{}, o1, g) : Or.Ord(f, 6n <> done, todo, u0, u1, u3, u5, 0n, Or.awake(nap(S)), Or.awake(nap(O)), Or.awake(nap(L)), _, naps(S, O, L, On.Bt{Li.P0{}, M.one(), 1n+n}, x, y, z), Or.slept(nap(O))); ord_less(f, 6n <> done, todo, u0, u1, u3, u5, 0n, Or.awake(nap(S)), Or.awake(nap(O)), Or.awake(nap(L)), Or.awake(nap(On.Bt{Li.P0{}, low, n})), naps(S, O, L, On.Bt{Li.P0{}, low, n}, x, y, z), Or.slept(nap(O)), naps(S, O, L, On.Bt{Li.P0{}, M.one(), 1n+n}, x, y, z), Or.slept(nap(O)), Or.ord_go(6n, f, done, todo, u0, u1, u3, u5, u6, u0, u1, u3, u5, 0n, Or.awake(nap(S)), Or.awake(nap(O)), Or.awake(nap(L)), Or.awake(nap(On.Bt{Li.P0{}, low, n})), naps(S, O, L, On.Bt{Li.P0{}, low, n}, x, y, z), Or.slept(nap(O)), vo, {==}, {==}, {==}, {==}, o2, {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}}}}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{7n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}}}}}, [T.Claim{T.V{3n}, T.K{0n}}], [Or.slept(nap(S)), Or.slept(nap(O)), Or.slept(nap(L)), Or.slept(nap(On.Bt{Li.P0{}, M.one(), 1n+n})), Or.slept(x), Or.slept(y), Or.slept(z), Or.slept(nap(On.Bt{Li.P0{}, low, n}))], (ones_of(Nat.is_eq(1n+n, 60n), False{}, g, 0n, {==}), Unit{}), {==}), A.le_refl(Or.slept(nap(O))))), (vl, (vs, (In.in_nap(rsI, N, qc, C2, E2, Nat.mul(r, D), lag, c, 0n, low, n, 1n+n, fE2, (%o2 : In.In(rsI, N, qc, C2, E2, Nat.mul(r, D), lag, c, _, Li.P0{}, low, n); vc), iI, jI, le), (vk, (vu, (vw, (vh, (ve, (vm, (vn, vd)))))))))))))

def dry_6.go(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +mI: Nat, +mS: Nat, +mO: Nat, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), mI, True{})), +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fD: T.Le(N, D), +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, q)), +fE2: T.Le(E2, Nat.mul(5n, qc)), +f5I: T.Le(Nat.mul(mI, N), Nat.mul(5n, q)), +f5S: T.Le(Nat.mul(mS, N), Nat.mul(5n, q)), +f5C: T.Le(Nat.mul(mI, N), Nat.mul(5n, qc)), +f4I: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, q), C1)), +f4S: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(16n, q), C1)), +f4C: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, qc), C2)), +f9: T.Le(Nat.add(Nat.mul(1n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(79n, D), C1))), top), +f9C: T.Le(Nat.add(Nat.mul(0n, qc), Nat.add(Nat.mul(8n, qc), Nat.add(Nat.mul(79n, D), C2))), top), +fq: T.Le(Nat.mul(2n, q), Nat.mul(80n, D)), +fc: T.Le(Nat.mul(1n, qc), Nat.mul(80n, D)), +fV: T.Le(Nat.mul(80n, D), V), +fO: T.Le(mO, 79n), +f: Nat, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +L: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, +low: U32, +n: Nat, inv: Inv(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, O, L, On.Bt{Li.P0{}, low, n}, x, y, z, done, 6n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6), own: M.Both({Nat.is_eq(n, 60n) == False{} : Bool}, {u6 == 1n : Nat}), +le: T.Le(n, 60n)) -> Res(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 6n, On.work(On.Mx{a, s, c, p, tn}, S, O, L, On.Bt{Li.P0{}, low, n}, x, y, z, done, todo, sold))):
  (+o1, +o2) = own
  dry_6.at(Nat.is_eq(1n+n, 60n), tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, mI, mS, mO, okI, okS, okO, iI, iS, iO, jI, jS, jO, fD, fE0, fE1, fE2, f5I, f5S, f5C, f4I, f4S, f4C, f9, f9C, fq, fc, fV, fO, f, a, s, c, p, tn, S, O, L, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, low, n, inv, {==}, o1, o2, below(n, 60n, le, o1))

def seat_of_6(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +L: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, inv: Inv(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, a, s, c, p, tn, S, O, L, C, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6)) -> Or.Seat(Tu.Of{6n}, done, todo, Or.awake(nap(C)), u6):
  (vo, r0) = inv
  (vl, r1) = r0
  (vs, r2) = r1
  (vc, r3) = r2
  (vk, r4) = r3
  (vu, r5) = r4
  (vw, r6) = r5
  (vh, r7) = r6
  (ve, r8) = r7
  (vm, r9) = r8
  (vn, vd) = r9
  seat_6(f, done, todo, u0, u1, u3, u5, u6, Or.awake(nap(S)), Or.awake(nap(O)), Or.awake(nap(L)), Or.awake(nap(C)), naps(S, O, L, C, x, y, z), Or.slept(nap(O)), vo)

def in_of_6(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +L: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, inv: Inv(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, a, s, c, p, tn, S, O, L, C, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6)) -> In_b(C, rsI, N, qc, C2, E2, Nat.mul(r, D), lag, c, u6):
  (vo, r0) = inv
  (vl, r1) = r0
  (vs, r2) = r1
  (vc, r3) = r2
  (vk, r4) = r3
  (vu, r5) = r4
  (vw, r6) = r5
  (vh, r7) = r6
  (ve, r8) = r7
  (vm, r9) = r8
  (vn, vd) = r9
  vc

def dry_6(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +mI: Nat, +mS: Nat, +mO: Nat, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), mI, True{})), +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fD: T.Le(N, D), +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, q)), +fE2: T.Le(E2, Nat.mul(5n, qc)), +f5I: T.Le(Nat.mul(mI, N), Nat.mul(5n, q)), +f5S: T.Le(Nat.mul(mS, N), Nat.mul(5n, q)), +f5C: T.Le(Nat.mul(mI, N), Nat.mul(5n, qc)), +f4I: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, q), C1)), +f4S: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(16n, q), C1)), +f4C: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, qc), C2)), +f9: T.Le(Nat.add(Nat.mul(1n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(79n, D), C1))), top), +f9C: T.Le(Nat.add(Nat.mul(0n, qc), Nat.add(Nat.mul(8n, qc), Nat.add(Nat.mul(79n, D), C2))), top), +fq: T.Le(Nat.mul(2n, q), Nat.mul(80n, D)), +fc: T.Le(Nat.mul(1n, qc), Nat.mul(80n, D)), +fV: T.Le(Nat.mul(80n, D), V), +fO: T.Le(mO, 79n), +f: Nat, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +L: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, +low: U32, +n: Nat, +inv: Inv(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, O, L, On.Bt{Li.P0{}, low, n}, x, y, z, done, 6n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6)) -> Res(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 6n, On.work(On.Mx{a, s, c, p, tn}, S, O, L, On.Bt{Li.P0{}, low, n}, x, y, z, done, todo, sold))):
  dry_6.go(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, mI, mS, mO, okI, okS, okO, iI, iS, iO, jI, jS, jO, fD, fE0, fE1, fE2, f5I, f5S, f5C, f4I, f4S, f4C, f9, f9C, fq, fc, fV, fO, f, a, s, c, p, tn, S, O, L, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, low, n, inv,
    Or.seat_own(6n, done, todo, n, u6, seat_of_6(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, O, L, On.Bt{Li.P0{}, low, n}, x, y, z, done, 6n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, inv), {==}),
    dry_le(rsI, N, qc, C2, E2, Nat.mul(r, D), lag, c, u6, low, n, in_of_6(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, O, L, On.Bt{Li.P0{}, low, n}, x, y, z, done, 6n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, inv)))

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

def behind(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +L: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, inv: Inv(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, a, s, c, p, tn, S, O, L, C, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6)) -> T.Le(lag, Nat.add(top, N)):
  (vo, r0) = inv
  (vl, r1) = r0
  (vs, r2) = r1
  (vc, r3) = r2
  (vk, r4) = r3
  (vu, r5) = r4
  (vw, r6) = r5
  (vh, r7) = r6
  (ve, r8) = r7
  (vm, r9) = r8
  (vn, vd) = r9
  late_most(u0, N, lag, top, vw, seat_most(Tu.Of{0n}, done, todo, 1n, u0, 1n, seat_0(f, done, todo, u0, u1, u3, u5, u6, Or.awake(nap(S)), Or.awake(nap(O)), Or.awake(nap(L)), Or.awake(nap(C)), naps(S, O, L, C, x, y, z), Or.slept(nap(O)), vo), {==}))

def in_dry(+rs: +List<Ta.Page>, +N: Nat, +q: Nat, +C: Nat, +E: Nat, +R: Nat, +lag: Nat, +a: Nat, +u: Nat, +b: Li.Pos, +low: U32, +n: Nat, i: In.In(rs, N, q, C, E, R, lag, a, u, b, low, n)) -> In.Dry(b, n):
  (w, r) = i
  (k, r2) = r
  (it, dr) = r2
  dr

def wet_1.end(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +mI: Nat, +mS: Nat, +mO: Nat, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), mI, True{})), +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fD: T.Le(N, D), +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, q)), +fE2: T.Le(E2, Nat.mul(5n, qc)), +f5I: T.Le(Nat.mul(mI, N), Nat.mul(5n, q)), +f5S: T.Le(Nat.mul(mS, N), Nat.mul(5n, q)), +f5C: T.Le(Nat.mul(mI, N), Nat.mul(5n, qc)), +f4I: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, q), C1)), +f4S: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(16n, q), C1)), +f4C: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, qc), C2)), +f9: T.Le(Nat.add(Nat.mul(1n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(79n, D), C1))), top), +f9C: T.Le(Nat.add(Nat.mul(0n, qc), Nat.add(Nat.mul(8n, qc), Nat.add(Nat.mul(79n, D), C2))), top), +fq: T.Le(Nat.mul(2n, q), Nat.mul(80n, D)), +fc: T.Le(Nat.mul(1n, qc), Nat.mul(80n, D)), +fV: T.Le(Nat.mul(80n, D), V), +fO: T.Le(mO, 79n), +f: Nat, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +O: On.Bt, +L: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, +b: Li.Pos, +low: U32, +n: Nat, inv: Inv(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, On.Bt{b, low, n}, O, L, C, x, y, z, done, 1n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6), +o1: {Nat.is_eq(n, 60n) == False{} : Bool}, +o2: {u1 == 1n : Nat}, +v: Li.Slid, +st2: Nat, +h: {G.roll(Li.load(1n, b), n, On.slow(), M.one(), Se.parts(tm, late, codes), t, On.lane(1n, 0n, Game.East{}), On.work(On.Mx{a, s, c, p, tn}, On.Bt{b, low, n}, O, L, C, x, y, z, done, todo, sold)) == G.Moved{Li.cell_of(1n, v), On.work(On.Mx{a, st2, c, p, tn}, On.Bt{b, low, n}, O, L, C, x, y, z, done, todo, sold)} : G.Moved},
  +i2: In.In_s(v, rsS, N, q, C1, E1, Nat.mul(r, D), lag, st2, 0n)) -> Res(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 1n, On.work(On.Mx{a, s, c, p, tn}, On.Bt{b, low, n}, O, L, C, x, y, z, done, todo, sold))):
  (vo, r0) = inv
  (vl, r1) = r0
  (vs, r2) = r1
  (vc, r3) = r2
  (vk, r4) = r3
  (vu, r5) = r4
  (vw, r6) = r5
  (vh, r7) = r6
  (ve, r8) = r7
  (vm, r9) = r8
  (vn, vd) = r9
  (St{a, st2, c, p, tn, Se.bt(v), O, L, C, x, y, z, 1n <> done, todo, sold, r, lag, lagS, wk, u0, 0n, u3, u5, u6}, (Se.rolls_1(tm, late, codes, t, a, s, c, p, tn, O, L, C, x, y, z, done, todo, sold, b, low, n, v, a, st2, c, sold, h),
    ((%awake_as(n, nap(Se.bt(v)), False{}, o1, slid_nap(v)) : Or.Ord(f, 1n <> done, todo, u0, 0n, u3, u5, u6, _, Or.awake(nap(O)), Or.awake(nap(L)), Or.awake(nap(C)), naps(Se.bt(v), O, L, C, x, y, z), Or.slept(nap(O))); ord_less(f, 1n <> done, todo, u0, 0n, u3, u5, u6, Or.awake(nap(On.Bt{b, low, n})), Or.awake(nap(O)), Or.awake(nap(L)), Or.awake(nap(C)), naps(On.Bt{b, low, n}, O, L, C, x, y, z), Or.slept(nap(O)), naps(Se.bt(v), O, L, C, x, y, z), Or.slept(nap(O)), Or.ord_go(1n, f, done, todo, u0, u1, u3, u5, u6, u0, 0n, u3, u5, u6, Or.awake(nap(On.Bt{b, low, n})), Or.awake(nap(O)), Or.awake(nap(L)), Or.awake(nap(C)), naps(On.Bt{b, low, n}, O, L, C, x, y, z), Or.slept(nap(O)), vo, {==}, o2, {==}, {==}, {==}, {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}}}}, T.Plus{T.V{7n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}}}}}, [T.Claim{T.V{0n}, T.K{0n}}], [Or.slept(nap(Se.bt(v))), Or.slept(nap(O)), Or.slept(nap(L)), Or.slept(nap(C)), Or.slept(x), Or.slept(y), Or.slept(z), Or.slept(nap(On.Bt{b, low, n}))], (ones_of(Nat.is_eq(nap(Se.bt(v)), 60n), False{}, slid_nap(v), 0n, {==}), Unit{}), {==}), A.le_refl(Or.slept(nap(O))))), (vl, (slid_b(v, rsS, N, q, C1, E1, Nat.mul(r, D), lag, st2, 0n, i2), (vc, (vk, (vu, (vw, (vh, (ve, (vm, (vn, vd)))))))))))))

def wet_1.at(c1: Bool, c2: Bool, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +mI: Nat, +mS: Nat, +mO: Nat, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), mI, True{})), +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fD: T.Le(N, D), +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, q)), +fE2: T.Le(E2, Nat.mul(5n, qc)), +f5I: T.Le(Nat.mul(mI, N), Nat.mul(5n, q)), +f5S: T.Le(Nat.mul(mS, N), Nat.mul(5n, q)), +f5C: T.Le(Nat.mul(mI, N), Nat.mul(5n, qc)), +f4I: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, q), C1)), +f4S: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(16n, q), C1)), +f4C: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, qc), C2)), +f9: T.Le(Nat.add(Nat.mul(1n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(79n, D), C1))), top), +f9C: T.Le(Nat.add(Nat.mul(0n, qc), Nat.add(Nat.mul(8n, qc), Nat.add(Nat.mul(79n, D), C2))), top), +fq: T.Le(Nat.mul(2n, q), Nat.mul(80n, D)), +fc: T.Le(Nat.mul(1n, qc), Nat.mul(80n, D)), +fV: T.Le(Nat.mul(80n, D), V), +fO: T.Le(mO, 79n), +f: Nat, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +O: On.Bt, +L: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, +b: Li.Pos, +low: U32, +n: Nat, inv: Inv(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, On.Bt{b, low, n}, O, L, C, x, y, z, done, 1n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6), +o1: {Nat.is_eq(n, 60n) == False{} : Bool}, +o2: {u1 == 1n : Nat}, +so: M.Yes(Li.some(b)), +ii: In.In(rsS, N, q, C1, E1, Nat.mul(r, D), lag, s, 1n, b, low, n), +e1: {Li.at_end(b, On.slow()) == c1 : Bool}, +e2: {Nat.is_lt(s, 10n) == c2 : Bool}, +tt: T.Le(lag, Nat.add(top, N))) -> Res(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 1n, On.work(On.Mx{a, s, c, p, tn}, On.Bt{b, low, n}, O, L, C, x, y, z, done, todo, sold))):
  match c1 c2:
    case False{} c2:
      wet_1.end(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, mI, mS, mO, okI, okS, okO, iI, iS, iO, jI, jS, jO, fD, fE0, fE1, fE2, f5I, f5S, f5C, f4I, f4S, f4C, f9, f9C, fq, fc, fV, fO, f, a, s, c, p, tn, O, L, C, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, b, low, n, inv, o1, o2, Li.stay(b, On.slow()), s, Li.roll_stay(b, 1n, n, On.slow(), Se.parts(tm, late, codes), t, On.lane(1n, 0n, Game.East{}), On.work(On.Mx{a, s, c, p, tn}, On.Bt{b, low, n}, O, L, C, x, y, z, done, todo, sold), so, (%Equal.sym(Bool, Li.at_end(b, On.slow()), False{}, e1) : M.Yes(Bool.not(_) || Bool.not(Li.is_given(Li.offer(1n, Se.parts(tm, late, codes), t, On.lane(1n, 0n, Game.East{}), On.work(On.Mx{a, s, c, p, tn}, On.Bt{b, low, n}, O, L, C, x, y, z, done, todo, sold))))); {==})),
        In.in_on(rsS, On.slow(), mS, okS, N, q, C1, E1, Nat.mul(r, D), lag, s, 0n, b, low, n, fE1, ii, e1))
    case True{} False{}:
      wet_1.end(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, mI, mS, mO, okI, okS, okO, iI, iS, iO, jI, jS, jO, fD, fE0, fE1, fE2, f5I, f5S, f5C, f4I, f4S, f4C, f9, f9C, fq, fc, fV, fO, f, a, s, c, p, tn, O, L, C, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, b, low, n, inv, o1, o2, Li.stay(b, On.slow()), s, Li.roll_stay(b, 1n, n, On.slow(), Se.parts(tm, late, codes), t, On.lane(1n, 0n, Game.East{}), On.work(On.Mx{a, s, c, p, tn}, On.Bt{b, low, n}, O, L, C, x, y, z, done, todo, sold), so, (%Equal.sym(Maybe<&2, G.Work>, Li.offer(1n, Se.parts(tm, late, codes), t, On.lane(1n, 0n, Game.East{}), On.work(On.Mx{a, s, c, p, tn}, On.Bt{b, low, n}, O, L, C, x, y, z, done, todo, sold)), None{}, On.offer_sand.at(False{}, a, s, c, p, tn, On.Bt{b, low, n}, O, L, C, x, y, z, late, Be.gain(tm), Be.full(tm), Se.near(codes), t, done, todo, sold, e2)) : M.Yes(Bool.not(Li.at_end(b, On.slow())) || Bool.not(Li.is_given(_))); or_right(Bool.not(Li.at_end(b, On.slow())), True{}, {==}))),
        In.in_held(rsS, On.slow(), mS, okS, N, q, C1, E1, Nat.mul(r, D), lag, s, 0n, b, low, n, ii, so, not_ten(s, 10n, e2), top, tt, f5S, f4S))
    case True{} True{}:
      wet_1.end(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, mI, mS, mO, okI, okS, okO, iI, iS, iO, jI, jS, jO, fD, fE0, fE1, fE2, f5I, f5S, f5C, f4I, f4S, f4C, f9, f9C, fq, fc, fV, fO, f, a, s, c, p, tn, O, L, C, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, b, low, n, inv, o1, o2, Li.pass(b, On.slow()), 1n+s, Li.roll_pass(b, 1n, n, On.slow(), Se.parts(tm, late, codes), t, On.lane(1n, 0n, Game.East{}), On.work(On.Mx{a, s, c, p, tn}, On.Bt{b, low, n}, O, L, C, x, y, z, done, todo, sold), On.work(On.Mx{a, 1n+s, c, p, tn}, On.Bt{b, low, n}, O, L, C, x, y, z, done, todo, sold), so, two_of(rsS, On.slow(), mS, True{}, okS, N, q, C1, E1, Nat.mul(r, D), lag, s, 1n, b, low, n, ii), e1, On.offer_sand.at(True{}, a, s, c, p, tn, On.Bt{b, low, n}, O, L, C, x, y, z, late, Be.gain(tm), Be.full(tm), Se.near(codes), t, done, todo, sold, e2)),
        In.in_pass(rsS, On.slow(), mS, okS, N, q, C1, E1, Nat.mul(r, D), lag, s, 0n, b, low, n, fE1, ii, so, e1))

def wet_1.go(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +mI: Nat, +mS: Nat, +mO: Nat, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), mI, True{})), +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fD: T.Le(N, D), +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, q)), +fE2: T.Le(E2, Nat.mul(5n, qc)), +f5I: T.Le(Nat.mul(mI, N), Nat.mul(5n, q)), +f5S: T.Le(Nat.mul(mS, N), Nat.mul(5n, q)), +f5C: T.Le(Nat.mul(mI, N), Nat.mul(5n, qc)), +f4I: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, q), C1)), +f4S: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(16n, q), C1)), +f4C: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, qc), C2)), +f9: T.Le(Nat.add(Nat.mul(1n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(79n, D), C1))), top), +f9C: T.Le(Nat.add(Nat.mul(0n, qc), Nat.add(Nat.mul(8n, qc), Nat.add(Nat.mul(79n, D), C2))), top), +fq: T.Le(Nat.mul(2n, q), Nat.mul(80n, D)), +fc: T.Le(Nat.mul(1n, qc), Nat.mul(80n, D)), +fV: T.Le(Nat.mul(80n, D), V), +fO: T.Le(mO, 79n), +f: Nat, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +O: On.Bt, +L: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, +b: Li.Pos, +low: U32, +n: Nat, +inv: Inv(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, On.Bt{b, low, n}, O, L, C, x, y, z, done, 1n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6), own: M.Both({Nat.is_eq(n, 60n) == False{} : Bool}, {u1 == 1n : Nat}), +so: M.Yes(Li.some(b)), +ii: In.In(rsS, N, q, C1, E1, Nat.mul(r, D), lag, s, u1, b, low, n)) -> Res(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 1n, On.work(On.Mx{a, s, c, p, tn}, On.Bt{b, low, n}, O, L, C, x, y, z, done, todo, sold))):
  (+o1, +o2) = own
  wet_1.at(Li.at_end(b, On.slow()), Nat.is_lt(s, 10n), tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, mI, mS, mO, okI, okS, okO, iI, iS, iO, jI, jS, jO, fD, fE0, fE1, fE2, f5I, f5S, f5C, f4I, f4S, f4C, f9, f9C, fq, fc, fV, fO, f, a, s, c, p, tn, O, L, C, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, b, low, n, inv, o1, o2, so, (%o2 : In.In(rsS, N, q, C1, E1, Nat.mul(r, D), lag, s, _, b, low, n); ii), {==}, {==}, behind(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, On.Bt{b, low, n}, O, L, C, x, y, z, done, 1n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, inv))

def wet_1(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +mI: Nat, +mS: Nat, +mO: Nat, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), mI, True{})), +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fD: T.Le(N, D), +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, q)), +fE2: T.Le(E2, Nat.mul(5n, qc)), +f5I: T.Le(Nat.mul(mI, N), Nat.mul(5n, q)), +f5S: T.Le(Nat.mul(mS, N), Nat.mul(5n, q)), +f5C: T.Le(Nat.mul(mI, N), Nat.mul(5n, qc)), +f4I: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, q), C1)), +f4S: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(16n, q), C1)), +f4C: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, qc), C2)), +f9: T.Le(Nat.add(Nat.mul(1n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(79n, D), C1))), top), +f9C: T.Le(Nat.add(Nat.mul(0n, qc), Nat.add(Nat.mul(8n, qc), Nat.add(Nat.mul(79n, D), C2))), top), +fq: T.Le(Nat.mul(2n, q), Nat.mul(80n, D)), +fc: T.Le(Nat.mul(1n, qc), Nat.mul(80n, D)), +fV: T.Le(Nat.mul(80n, D), V), +fO: T.Le(mO, 79n), +f: Nat, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +O: On.Bt, +L: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, +b: Li.Pos, +low: U32, +n: Nat, +inv: Inv(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, On.Bt{b, low, n}, O, L, C, x, y, z, done, 1n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6), +so: M.Yes(Li.some(b))) -> Res(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 1n, On.work(On.Mx{a, s, c, p, tn}, On.Bt{b, low, n}, O, L, C, x, y, z, done, todo, sold))):
  wet_1.go(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, mI, mS, mO, okI, okS, okO, iI, iS, iO, jI, jS, jO, fD, fE0, fE1, fE2, f5I, f5S, f5C, f4I, f4S, f4C, f9, f9C, fq, fc, fV, fO, f, a, s, c, p, tn, O, L, C, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, b, low, n, inv,
    Or.seat_own(1n, done, todo, n, u1, seat_of_1(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, On.Bt{b, low, n}, O, L, C, x, y, z, done, 1n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, inv), {==}), so, in_of_1(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, On.Bt{b, low, n}, O, L, C, x, y, z, done, 1n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, inv))

def vis_1(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +mI: Nat, +mS: Nat, +mO: Nat, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), mI, True{})), +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fD: T.Le(N, D), +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, q)), +fE2: T.Le(E2, Nat.mul(5n, qc)), +f5I: T.Le(Nat.mul(mI, N), Nat.mul(5n, q)), +f5S: T.Le(Nat.mul(mS, N), Nat.mul(5n, q)), +f5C: T.Le(Nat.mul(mI, N), Nat.mul(5n, qc)), +f4I: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, q), C1)), +f4S: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(16n, q), C1)), +f4C: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, qc), C2)), +f9: T.Le(Nat.add(Nat.mul(1n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(79n, D), C1))), top), +f9C: T.Le(Nat.add(Nat.mul(0n, qc), Nat.add(Nat.mul(8n, qc), Nat.add(Nat.mul(79n, D), C2))), top), +fq: T.Le(Nat.mul(2n, q), Nat.mul(80n, D)), +fc: T.Le(Nat.mul(1n, qc), Nat.mul(80n, D)), +fV: T.Le(Nat.mul(80n, D), V), +fO: T.Le(mO, 79n), +f: Nat, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, S: On.Bt, +O: On.Bt, +L: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, +inv: Inv(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, O, L, C, x, y, z, done, 1n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6)) -> Res(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 1n, On.work(On.Mx{a, s, c, p, tn}, S, O, L, C, x, y, z, done, todo, sold))):
  match S:
    case On.Bt{Li.P0{}, +low, +n}:
      dry_1(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, mI, mS, mO, okI, okS, okO, iI, iS, iO, jI, jS, jO, fD, fE0, fE1, fE2, f5I, f5S, f5C, f4I, f4S, f4C, f9, f9C, fq, fc, fV, fO, f, a, s, c, p, tn, O, L, C, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, low, n, inv)
    case On.Bt{Li.P1{+h0}, +low, +n}:
      wet_1(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, mI, mS, mO, okI, okS, okO, iI, iS, iO, jI, jS, jO, fD, fE0, fE1, fE2, f5I, f5S, f5C, f4I, f4S, f4C, f9, f9C, fq, fc, fV, fO, f, a, s, c, p, tn, O, L, C, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, Li.P1{h0}, low, n, inv, {==})
    case On.Bt{Li.P2{+h0, +h1}, +low, +n}:
      wet_1(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, mI, mS, mO, okI, okS, okO, iI, iS, iO, jI, jS, jO, fD, fE0, fE1, fE2, f5I, f5S, f5C, f4I, f4S, f4C, f9, f9C, fq, fc, fV, fO, f, a, s, c, p, tn, O, L, C, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, Li.P2{h0, h1}, low, n, inv, {==})
    case On.Bt{Li.P3{+h0, +h1, +h2}, +low, +n}:
      wet_1(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, mI, mS, mO, okI, okS, okO, iI, iS, iO, jI, jS, jO, fD, fE0, fE1, fE2, f5I, f5S, f5C, f4I, f4S, f4C, f9, f9C, fq, fc, fV, fO, f, a, s, c, p, tn, O, L, C, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, Li.P3{h0, h1, h2}, low, n, inv, {==})

def wet_5.end(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +mI: Nat, +mS: Nat, +mO: Nat, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), mI, True{})), +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fD: T.Le(N, D), +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, q)), +fE2: T.Le(E2, Nat.mul(5n, qc)), +f5I: T.Le(Nat.mul(mI, N), Nat.mul(5n, q)), +f5S: T.Le(Nat.mul(mS, N), Nat.mul(5n, q)), +f5C: T.Le(Nat.mul(mI, N), Nat.mul(5n, qc)), +f4I: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, q), C1)), +f4S: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(16n, q), C1)), +f4C: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, qc), C2)), +f9: T.Le(Nat.add(Nat.mul(1n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(79n, D), C1))), top), +f9C: T.Le(Nat.add(Nat.mul(0n, qc), Nat.add(Nat.mul(8n, qc), Nat.add(Nat.mul(79n, D), C2))), top), +fq: T.Le(Nat.mul(2n, q), Nat.mul(80n, D)), +fc: T.Le(Nat.mul(1n, qc), Nat.mul(80n, D)), +fV: T.Le(Nat.mul(80n, D), V), +fO: T.Le(mO, 79n), +f: Nat, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, +b: Li.Pos, +low: U32, +n: Nat, inv: Inv(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, O, On.Bt{b, low, n}, C, x, y, z, done, 5n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6), +o1: {Nat.is_eq(n, 60n) == False{} : Bool}, +o2: {u5 == 1n : Nat}, +v: Li.Slid, +st2: Nat, +h: {G.roll(Li.load(0n, b), n, On.quick(), M.one(), Se.parts(tm, late, codes), t, On.lane(5n, 2n, Game.East{}), On.work(On.Mx{a, s, c, p, tn}, S, O, On.Bt{b, low, n}, C, x, y, z, done, todo, sold)) == G.Moved{Li.cell_of(0n, v), On.work(On.Mx{st2, s, c, p, tn}, S, O, On.Bt{b, low, n}, C, x, y, z, done, todo, sold)} : G.Moved},
  +i2: In.In_s(v, rsI, N, q, C1, E0, Nat.mul(r, D), lag, st2, 0n)) -> Res(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 5n, On.work(On.Mx{a, s, c, p, tn}, S, O, On.Bt{b, low, n}, C, x, y, z, done, todo, sold))):
  (vo, r0) = inv
  (vl, r1) = r0
  (vs, r2) = r1
  (vc, r3) = r2
  (vk, r4) = r3
  (vu, r5) = r4
  (vw, r6) = r5
  (vh, r7) = r6
  (ve, r8) = r7
  (vm, r9) = r8
  (vn, vd) = r9
  (St{st2, s, c, p, tn, S, O, Se.bt(v), C, x, y, z, 5n <> done, todo, sold, r, lag, lagS, wk, u0, u1, u3, 0n, u6}, (Se.rolls_5(tm, late, codes, t, a, s, c, p, tn, S, O, C, x, y, z, done, todo, sold, b, low, n, v, st2, s, c, sold, h),
    ((%awake_as(n, nap(Se.bt(v)), False{}, o1, slid_nap(v)) : Or.Ord(f, 5n <> done, todo, u0, u1, u3, 0n, u6, Or.awake(nap(S)), Or.awake(nap(O)), _, Or.awake(nap(C)), naps(S, O, Se.bt(v), C, x, y, z), Or.slept(nap(O))); ord_less(f, 5n <> done, todo, u0, u1, u3, 0n, u6, Or.awake(nap(S)), Or.awake(nap(O)), Or.awake(nap(On.Bt{b, low, n})), Or.awake(nap(C)), naps(S, O, On.Bt{b, low, n}, C, x, y, z), Or.slept(nap(O)), naps(S, O, Se.bt(v), C, x, y, z), Or.slept(nap(O)), Or.ord_go(5n, f, done, todo, u0, u1, u3, u5, u6, u0, u1, u3, 0n, u6, Or.awake(nap(S)), Or.awake(nap(O)), Or.awake(nap(On.Bt{b, low, n})), Or.awake(nap(C)), naps(S, O, On.Bt{b, low, n}, C, x, y, z), Or.slept(nap(O)), vo, {==}, {==}, {==}, o2, {==}, {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}}}}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{7n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}}}}}, [T.Claim{T.V{2n}, T.K{0n}}], [Or.slept(nap(S)), Or.slept(nap(O)), Or.slept(nap(Se.bt(v))), Or.slept(nap(C)), Or.slept(x), Or.slept(y), Or.slept(z), Or.slept(nap(On.Bt{b, low, n}))], (ones_of(Nat.is_eq(nap(Se.bt(v)), 60n), False{}, slid_nap(v), 0n, {==}), Unit{}), {==}), A.le_refl(Or.slept(nap(O))))), (slid_b(v, rsI, N, q, C1, E0, Nat.mul(r, D), lag, st2, 0n, i2), (vs, (vc, (vk, (vu, (vw, (vh, (ve, (vm, (vn, vd)))))))))))))

def wet_5.at(c1: Bool, c2: Bool, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +mI: Nat, +mS: Nat, +mO: Nat, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), mI, True{})), +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fD: T.Le(N, D), +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, q)), +fE2: T.Le(E2, Nat.mul(5n, qc)), +f5I: T.Le(Nat.mul(mI, N), Nat.mul(5n, q)), +f5S: T.Le(Nat.mul(mS, N), Nat.mul(5n, q)), +f5C: T.Le(Nat.mul(mI, N), Nat.mul(5n, qc)), +f4I: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, q), C1)), +f4S: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(16n, q), C1)), +f4C: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, qc), C2)), +f9: T.Le(Nat.add(Nat.mul(1n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(79n, D), C1))), top), +f9C: T.Le(Nat.add(Nat.mul(0n, qc), Nat.add(Nat.mul(8n, qc), Nat.add(Nat.mul(79n, D), C2))), top), +fq: T.Le(Nat.mul(2n, q), Nat.mul(80n, D)), +fc: T.Le(Nat.mul(1n, qc), Nat.mul(80n, D)), +fV: T.Le(Nat.mul(80n, D), V), +fO: T.Le(mO, 79n), +f: Nat, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, +b: Li.Pos, +low: U32, +n: Nat, inv: Inv(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, O, On.Bt{b, low, n}, C, x, y, z, done, 5n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6), +o1: {Nat.is_eq(n, 60n) == False{} : Bool}, +o2: {u5 == 1n : Nat}, +so: M.Yes(Li.some(b)), +ii: In.In(rsI, N, q, C1, E0, Nat.mul(r, D), lag, a, 1n, b, low, n), +e1: {Li.at_end(b, On.quick()) == c1 : Bool}, +e2: {Nat.is_lt(a, 10n) == c2 : Bool}, +tt: T.Le(lag, Nat.add(top, N))) -> Res(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 5n, On.work(On.Mx{a, s, c, p, tn}, S, O, On.Bt{b, low, n}, C, x, y, z, done, todo, sold))):
  match c1 c2:
    case False{} c2:
      wet_5.end(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, mI, mS, mO, okI, okS, okO, iI, iS, iO, jI, jS, jO, fD, fE0, fE1, fE2, f5I, f5S, f5C, f4I, f4S, f4C, f9, f9C, fq, fc, fV, fO, f, a, s, c, p, tn, S, O, C, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, b, low, n, inv, o1, o2, Li.stay(b, On.quick()), a, Li.roll_stay(b, 0n, n, On.quick(), Se.parts(tm, late, codes), t, On.lane(5n, 2n, Game.East{}), On.work(On.Mx{a, s, c, p, tn}, S, O, On.Bt{b, low, n}, C, x, y, z, done, todo, sold), so, (%Equal.sym(Bool, Li.at_end(b, On.quick()), False{}, e1) : M.Yes(Bool.not(_) || Bool.not(Li.is_given(Li.offer(0n, Se.parts(tm, late, codes), t, On.lane(5n, 2n, Game.East{}), On.work(On.Mx{a, s, c, p, tn}, S, O, On.Bt{b, low, n}, C, x, y, z, done, todo, sold))))); {==})),
        In.in_on(rsI, On.quick(), mI, okI, N, q, C1, E0, Nat.mul(r, D), lag, a, 0n, b, low, n, fE0, ii, e1))
    case True{} False{}:
      wet_5.end(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, mI, mS, mO, okI, okS, okO, iI, iS, iO, jI, jS, jO, fD, fE0, fE1, fE2, f5I, f5S, f5C, f4I, f4S, f4C, f9, f9C, fq, fc, fV, fO, f, a, s, c, p, tn, S, O, C, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, b, low, n, inv, o1, o2, Li.stay(b, On.quick()), a, Li.roll_stay(b, 0n, n, On.quick(), Se.parts(tm, late, codes), t, On.lane(5n, 2n, Game.East{}), On.work(On.Mx{a, s, c, p, tn}, S, O, On.Bt{b, low, n}, C, x, y, z, done, todo, sold), so, (%Equal.sym(Maybe<&2, G.Work>, Li.offer(0n, Se.parts(tm, late, codes), t, On.lane(5n, 2n, Game.East{}), On.work(On.Mx{a, s, c, p, tn}, S, O, On.Bt{b, low, n}, C, x, y, z, done, todo, sold)), None{}, On.offer_lead.at(False{}, a, s, c, p, tn, S, O, On.Bt{b, low, n}, C, x, y, z, late, Be.gain(tm), Be.full(tm), Se.near(codes), t, done, todo, sold, e2)) : M.Yes(Bool.not(Li.at_end(b, On.quick())) || Bool.not(Li.is_given(_))); or_right(Bool.not(Li.at_end(b, On.quick())), True{}, {==}))),
        In.in_held(rsI, On.quick(), mI, okI, N, q, C1, E0, Nat.mul(r, D), lag, a, 0n, b, low, n, ii, so, not_ten(a, 10n, e2), top, tt, f5I, f4I))
    case True{} True{}:
      wet_5.end(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, mI, mS, mO, okI, okS, okO, iI, iS, iO, jI, jS, jO, fD, fE0, fE1, fE2, f5I, f5S, f5C, f4I, f4S, f4C, f9, f9C, fq, fc, fV, fO, f, a, s, c, p, tn, S, O, C, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, b, low, n, inv, o1, o2, Li.pass(b, On.quick()), 1n+a, Li.roll_pass(b, 0n, n, On.quick(), Se.parts(tm, late, codes), t, On.lane(5n, 2n, Game.East{}), On.work(On.Mx{a, s, c, p, tn}, S, O, On.Bt{b, low, n}, C, x, y, z, done, todo, sold), On.work(On.Mx{1n+a, s, c, p, tn}, S, O, On.Bt{b, low, n}, C, x, y, z, done, todo, sold), so, two_of(rsI, On.quick(), mI, True{}, okI, N, q, C1, E0, Nat.mul(r, D), lag, a, 1n, b, low, n, ii), e1, On.offer_lead.at(True{}, a, s, c, p, tn, S, O, On.Bt{b, low, n}, C, x, y, z, late, Be.gain(tm), Be.full(tm), Se.near(codes), t, done, todo, sold, e2)),
        In.in_pass(rsI, On.quick(), mI, okI, N, q, C1, E0, Nat.mul(r, D), lag, a, 0n, b, low, n, fE0, ii, so, e1))

def wet_5.go(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +mI: Nat, +mS: Nat, +mO: Nat, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), mI, True{})), +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fD: T.Le(N, D), +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, q)), +fE2: T.Le(E2, Nat.mul(5n, qc)), +f5I: T.Le(Nat.mul(mI, N), Nat.mul(5n, q)), +f5S: T.Le(Nat.mul(mS, N), Nat.mul(5n, q)), +f5C: T.Le(Nat.mul(mI, N), Nat.mul(5n, qc)), +f4I: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, q), C1)), +f4S: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(16n, q), C1)), +f4C: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, qc), C2)), +f9: T.Le(Nat.add(Nat.mul(1n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(79n, D), C1))), top), +f9C: T.Le(Nat.add(Nat.mul(0n, qc), Nat.add(Nat.mul(8n, qc), Nat.add(Nat.mul(79n, D), C2))), top), +fq: T.Le(Nat.mul(2n, q), Nat.mul(80n, D)), +fc: T.Le(Nat.mul(1n, qc), Nat.mul(80n, D)), +fV: T.Le(Nat.mul(80n, D), V), +fO: T.Le(mO, 79n), +f: Nat, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, +b: Li.Pos, +low: U32, +n: Nat, +inv: Inv(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, O, On.Bt{b, low, n}, C, x, y, z, done, 5n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6), own: M.Both({Nat.is_eq(n, 60n) == False{} : Bool}, {u5 == 1n : Nat}), +so: M.Yes(Li.some(b)), +ii: In.In(rsI, N, q, C1, E0, Nat.mul(r, D), lag, a, u5, b, low, n)) -> Res(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 5n, On.work(On.Mx{a, s, c, p, tn}, S, O, On.Bt{b, low, n}, C, x, y, z, done, todo, sold))):
  (+o1, +o2) = own
  wet_5.at(Li.at_end(b, On.quick()), Nat.is_lt(a, 10n), tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, mI, mS, mO, okI, okS, okO, iI, iS, iO, jI, jS, jO, fD, fE0, fE1, fE2, f5I, f5S, f5C, f4I, f4S, f4C, f9, f9C, fq, fc, fV, fO, f, a, s, c, p, tn, S, O, C, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, b, low, n, inv, o1, o2, so, (%o2 : In.In(rsI, N, q, C1, E0, Nat.mul(r, D), lag, a, _, b, low, n); ii), {==}, {==}, behind(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, O, On.Bt{b, low, n}, C, x, y, z, done, 5n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, inv))

def wet_5(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +mI: Nat, +mS: Nat, +mO: Nat, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), mI, True{})), +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fD: T.Le(N, D), +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, q)), +fE2: T.Le(E2, Nat.mul(5n, qc)), +f5I: T.Le(Nat.mul(mI, N), Nat.mul(5n, q)), +f5S: T.Le(Nat.mul(mS, N), Nat.mul(5n, q)), +f5C: T.Le(Nat.mul(mI, N), Nat.mul(5n, qc)), +f4I: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, q), C1)), +f4S: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(16n, q), C1)), +f4C: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, qc), C2)), +f9: T.Le(Nat.add(Nat.mul(1n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(79n, D), C1))), top), +f9C: T.Le(Nat.add(Nat.mul(0n, qc), Nat.add(Nat.mul(8n, qc), Nat.add(Nat.mul(79n, D), C2))), top), +fq: T.Le(Nat.mul(2n, q), Nat.mul(80n, D)), +fc: T.Le(Nat.mul(1n, qc), Nat.mul(80n, D)), +fV: T.Le(Nat.mul(80n, D), V), +fO: T.Le(mO, 79n), +f: Nat, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, +b: Li.Pos, +low: U32, +n: Nat, +inv: Inv(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, O, On.Bt{b, low, n}, C, x, y, z, done, 5n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6), +so: M.Yes(Li.some(b))) -> Res(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 5n, On.work(On.Mx{a, s, c, p, tn}, S, O, On.Bt{b, low, n}, C, x, y, z, done, todo, sold))):
  wet_5.go(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, mI, mS, mO, okI, okS, okO, iI, iS, iO, jI, jS, jO, fD, fE0, fE1, fE2, f5I, f5S, f5C, f4I, f4S, f4C, f9, f9C, fq, fc, fV, fO, f, a, s, c, p, tn, S, O, C, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, b, low, n, inv,
    Or.seat_own(5n, done, todo, n, u5, seat_of_5(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, O, On.Bt{b, low, n}, C, x, y, z, done, 5n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, inv), {==}), so, in_of_5(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, O, On.Bt{b, low, n}, C, x, y, z, done, 5n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, inv))

def vis_5(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +mI: Nat, +mS: Nat, +mO: Nat, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), mI, True{})), +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fD: T.Le(N, D), +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, q)), +fE2: T.Le(E2, Nat.mul(5n, qc)), +f5I: T.Le(Nat.mul(mI, N), Nat.mul(5n, q)), +f5S: T.Le(Nat.mul(mS, N), Nat.mul(5n, q)), +f5C: T.Le(Nat.mul(mI, N), Nat.mul(5n, qc)), +f4I: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, q), C1)), +f4S: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(16n, q), C1)), +f4C: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, qc), C2)), +f9: T.Le(Nat.add(Nat.mul(1n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(79n, D), C1))), top), +f9C: T.Le(Nat.add(Nat.mul(0n, qc), Nat.add(Nat.mul(8n, qc), Nat.add(Nat.mul(79n, D), C2))), top), +fq: T.Le(Nat.mul(2n, q), Nat.mul(80n, D)), +fc: T.Le(Nat.mul(1n, qc), Nat.mul(80n, D)), +fV: T.Le(Nat.mul(80n, D), V), +fO: T.Le(mO, 79n), +f: Nat, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, L: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, +inv: Inv(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, O, L, C, x, y, z, done, 5n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6)) -> Res(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 5n, On.work(On.Mx{a, s, c, p, tn}, S, O, L, C, x, y, z, done, todo, sold))):
  match L:
    case On.Bt{Li.P0{}, +low, +n}:
      dry_5(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, mI, mS, mO, okI, okS, okO, iI, iS, iO, jI, jS, jO, fD, fE0, fE1, fE2, f5I, f5S, f5C, f4I, f4S, f4C, f9, f9C, fq, fc, fV, fO, f, a, s, c, p, tn, S, O, C, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, low, n, inv)
    case On.Bt{Li.P1{+h0}, +low, +n}:
      wet_5(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, mI, mS, mO, okI, okS, okO, iI, iS, iO, jI, jS, jO, fD, fE0, fE1, fE2, f5I, f5S, f5C, f4I, f4S, f4C, f9, f9C, fq, fc, fV, fO, f, a, s, c, p, tn, S, O, C, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, Li.P1{h0}, low, n, inv, {==})
    case On.Bt{Li.P2{+h0, +h1}, +low, +n}:
      wet_5(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, mI, mS, mO, okI, okS, okO, iI, iS, iO, jI, jS, jO, fD, fE0, fE1, fE2, f5I, f5S, f5C, f4I, f4S, f4C, f9, f9C, fq, fc, fV, fO, f, a, s, c, p, tn, S, O, C, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, Li.P2{h0, h1}, low, n, inv, {==})
    case On.Bt{Li.P3{+h0, +h1, +h2}, +low, +n}:
      wet_5(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, mI, mS, mO, okI, okS, okO, iI, iS, iO, jI, jS, jO, fD, fE0, fE1, fE2, f5I, f5S, f5C, f4I, f4S, f4C, f9, f9C, fq, fc, fV, fO, f, a, s, c, p, tn, S, O, C, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, Li.P3{h0, h1, h2}, low, n, inv, {==})

def wet_6.end(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +mI: Nat, +mS: Nat, +mO: Nat, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), mI, True{})), +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fD: T.Le(N, D), +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, q)), +fE2: T.Le(E2, Nat.mul(5n, qc)), +f5I: T.Le(Nat.mul(mI, N), Nat.mul(5n, q)), +f5S: T.Le(Nat.mul(mS, N), Nat.mul(5n, q)), +f5C: T.Le(Nat.mul(mI, N), Nat.mul(5n, qc)), +f4I: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, q), C1)), +f4S: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(16n, q), C1)), +f4C: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, qc), C2)), +f9: T.Le(Nat.add(Nat.mul(1n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(79n, D), C1))), top), +f9C: T.Le(Nat.add(Nat.mul(0n, qc), Nat.add(Nat.mul(8n, qc), Nat.add(Nat.mul(79n, D), C2))), top), +fq: T.Le(Nat.mul(2n, q), Nat.mul(80n, D)), +fc: T.Le(Nat.mul(1n, qc), Nat.mul(80n, D)), +fV: T.Le(Nat.mul(80n, D), V), +fO: T.Le(mO, 79n), +f: Nat, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +L: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, +b: Li.Pos, +low: U32, +n: Nat, inv: Inv(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, O, L, On.Bt{b, low, n}, x, y, z, done, 6n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6), +o1: {Nat.is_eq(n, 60n) == False{} : Bool}, +o2: {u6 == 1n : Nat}, +v: Li.Slid, +st2: Nat, +h: {G.roll(Li.load(2n, b), n, On.quick(), M.one(), Se.parts(tm, late, codes), t, On.lane(6n, 2n, Game.South{}), On.work(On.Mx{a, s, c, p, tn}, S, O, L, On.Bt{b, low, n}, x, y, z, done, todo, sold)) == G.Moved{Li.cell_of(2n, v), On.work(On.Mx{a, s, st2, p, tn}, S, O, L, On.Bt{b, low, n}, x, y, z, done, todo, sold)} : G.Moved},
  +i2: In.In_s(v, rsI, N, qc, C2, E2, Nat.mul(r, D), lag, st2, 0n)) -> Res(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 6n, On.work(On.Mx{a, s, c, p, tn}, S, O, L, On.Bt{b, low, n}, x, y, z, done, todo, sold))):
  (vo, r0) = inv
  (vl, r1) = r0
  (vs, r2) = r1
  (vc, r3) = r2
  (vk, r4) = r3
  (vu, r5) = r4
  (vw, r6) = r5
  (vh, r7) = r6
  (ve, r8) = r7
  (vm, r9) = r8
  (vn, vd) = r9
  (St{a, s, st2, p, tn, S, O, L, Se.bt(v), x, y, z, 6n <> done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, 0n}, (Se.rolls_6(tm, late, codes, t, a, s, c, p, tn, S, O, L, x, y, z, done, todo, sold, b, low, n, v, a, s, st2, sold, h),
    ((%awake_as(n, nap(Se.bt(v)), False{}, o1, slid_nap(v)) : Or.Ord(f, 6n <> done, todo, u0, u1, u3, u5, 0n, Or.awake(nap(S)), Or.awake(nap(O)), Or.awake(nap(L)), _, naps(S, O, L, Se.bt(v), x, y, z), Or.slept(nap(O))); ord_less(f, 6n <> done, todo, u0, u1, u3, u5, 0n, Or.awake(nap(S)), Or.awake(nap(O)), Or.awake(nap(L)), Or.awake(nap(On.Bt{b, low, n})), naps(S, O, L, On.Bt{b, low, n}, x, y, z), Or.slept(nap(O)), naps(S, O, L, Se.bt(v), x, y, z), Or.slept(nap(O)), Or.ord_go(6n, f, done, todo, u0, u1, u3, u5, u6, u0, u1, u3, u5, 0n, Or.awake(nap(S)), Or.awake(nap(O)), Or.awake(nap(L)), Or.awake(nap(On.Bt{b, low, n})), naps(S, O, L, On.Bt{b, low, n}, x, y, z), Or.slept(nap(O)), vo, {==}, {==}, {==}, {==}, o2, {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}}}}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{7n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}}}}}, [T.Claim{T.V{3n}, T.K{0n}}], [Or.slept(nap(S)), Or.slept(nap(O)), Or.slept(nap(L)), Or.slept(nap(Se.bt(v))), Or.slept(x), Or.slept(y), Or.slept(z), Or.slept(nap(On.Bt{b, low, n}))], (ones_of(Nat.is_eq(nap(Se.bt(v)), 60n), False{}, slid_nap(v), 0n, {==}), Unit{}), {==}), A.le_refl(Or.slept(nap(O))))), (vl, (vs, (slid_b(v, rsI, N, qc, C2, E2, Nat.mul(r, D), lag, st2, 0n, i2), (vk, (vu, (vw, (vh, (ve, (vm, (vn, vd)))))))))))))

def wet_6.at(c1: Bool, c2: Bool, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +mI: Nat, +mS: Nat, +mO: Nat, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), mI, True{})), +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fD: T.Le(N, D), +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, q)), +fE2: T.Le(E2, Nat.mul(5n, qc)), +f5I: T.Le(Nat.mul(mI, N), Nat.mul(5n, q)), +f5S: T.Le(Nat.mul(mS, N), Nat.mul(5n, q)), +f5C: T.Le(Nat.mul(mI, N), Nat.mul(5n, qc)), +f4I: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, q), C1)), +f4S: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(16n, q), C1)), +f4C: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, qc), C2)), +f9: T.Le(Nat.add(Nat.mul(1n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(79n, D), C1))), top), +f9C: T.Le(Nat.add(Nat.mul(0n, qc), Nat.add(Nat.mul(8n, qc), Nat.add(Nat.mul(79n, D), C2))), top), +fq: T.Le(Nat.mul(2n, q), Nat.mul(80n, D)), +fc: T.Le(Nat.mul(1n, qc), Nat.mul(80n, D)), +fV: T.Le(Nat.mul(80n, D), V), +fO: T.Le(mO, 79n), +f: Nat, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +L: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, +b: Li.Pos, +low: U32, +n: Nat, inv: Inv(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, O, L, On.Bt{b, low, n}, x, y, z, done, 6n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6), +o1: {Nat.is_eq(n, 60n) == False{} : Bool}, +o2: {u6 == 1n : Nat}, +so: M.Yes(Li.some(b)), +ii: In.In(rsI, N, qc, C2, E2, Nat.mul(r, D), lag, c, 1n, b, low, n), +e1: {Li.at_end(b, On.quick()) == c1 : Bool}, +e2: {Nat.is_lt(c, 10n) == c2 : Bool}, +tt: T.Le(lag, Nat.add(top, N))) -> Res(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 6n, On.work(On.Mx{a, s, c, p, tn}, S, O, L, On.Bt{b, low, n}, x, y, z, done, todo, sold))):
  match c1 c2:
    case False{} c2:
      wet_6.end(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, mI, mS, mO, okI, okS, okO, iI, iS, iO, jI, jS, jO, fD, fE0, fE1, fE2, f5I, f5S, f5C, f4I, f4S, f4C, f9, f9C, fq, fc, fV, fO, f, a, s, c, p, tn, S, O, L, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, b, low, n, inv, o1, o2, Li.stay(b, On.quick()), c, Li.roll_stay(b, 2n, n, On.quick(), Se.parts(tm, late, codes), t, On.lane(6n, 2n, Game.South{}), On.work(On.Mx{a, s, c, p, tn}, S, O, L, On.Bt{b, low, n}, x, y, z, done, todo, sold), so, (%Equal.sym(Bool, Li.at_end(b, On.quick()), False{}, e1) : M.Yes(Bool.not(_) || Bool.not(Li.is_given(Li.offer(2n, Se.parts(tm, late, codes), t, On.lane(6n, 2n, Game.South{}), On.work(On.Mx{a, s, c, p, tn}, S, O, L, On.Bt{b, low, n}, x, y, z, done, todo, sold))))); {==})),
        In.in_on(rsI, On.quick(), mI, okI, N, qc, C2, E2, Nat.mul(r, D), lag, c, 0n, b, low, n, fE2, ii, e1))
    case True{} False{}:
      wet_6.end(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, mI, mS, mO, okI, okS, okO, iI, iS, iO, jI, jS, jO, fD, fE0, fE1, fE2, f5I, f5S, f5C, f4I, f4S, f4C, f9, f9C, fq, fc, fV, fO, f, a, s, c, p, tn, S, O, L, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, b, low, n, inv, o1, o2, Li.stay(b, On.quick()), c, Li.roll_stay(b, 2n, n, On.quick(), Se.parts(tm, late, codes), t, On.lane(6n, 2n, Game.South{}), On.work(On.Mx{a, s, c, p, tn}, S, O, L, On.Bt{b, low, n}, x, y, z, done, todo, sold), so, (%Equal.sym(Maybe<&2, G.Work>, Li.offer(2n, Se.parts(tm, late, codes), t, On.lane(6n, 2n, Game.South{}), On.work(On.Mx{a, s, c, p, tn}, S, O, L, On.Bt{b, low, n}, x, y, z, done, todo, sold)), None{}, coal_all(False{}, a, s, c, p, tn, S, O, L, On.Bt{b, low, n}, x, y, z, late, Be.gain(tm), Be.full(tm), Se.near(codes), t, done, todo, sold, e2)) : M.Yes(Bool.not(Li.at_end(b, On.quick())) || Bool.not(Li.is_given(_))); or_right(Bool.not(Li.at_end(b, On.quick())), True{}, {==}))),
        In.in_held(rsI, On.quick(), mI, okI, N, qc, C2, E2, Nat.mul(r, D), lag, c, 0n, b, low, n, ii, so, not_ten(c, 10n, e2), top, tt, f5C, f4C))
    case True{} True{}:
      wet_6.end(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, mI, mS, mO, okI, okS, okO, iI, iS, iO, jI, jS, jO, fD, fE0, fE1, fE2, f5I, f5S, f5C, f4I, f4S, f4C, f9, f9C, fq, fc, fV, fO, f, a, s, c, p, tn, S, O, L, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, b, low, n, inv, o1, o2, Li.pass(b, On.quick()), 1n+c, Li.roll_pass(b, 2n, n, On.quick(), Se.parts(tm, late, codes), t, On.lane(6n, 2n, Game.South{}), On.work(On.Mx{a, s, c, p, tn}, S, O, L, On.Bt{b, low, n}, x, y, z, done, todo, sold), On.work(On.Mx{a, s, 1n+c, p, tn}, S, O, L, On.Bt{b, low, n}, x, y, z, done, todo, sold), so, two_of(rsI, On.quick(), mI, True{}, okI, N, qc, C2, E2, Nat.mul(r, D), lag, c, 1n, b, low, n, ii), e1, coal_all(True{}, a, s, c, p, tn, S, O, L, On.Bt{b, low, n}, x, y, z, late, Be.gain(tm), Be.full(tm), Se.near(codes), t, done, todo, sold, e2)),
        In.in_pass(rsI, On.quick(), mI, okI, N, qc, C2, E2, Nat.mul(r, D), lag, c, 0n, b, low, n, fE2, ii, so, e1))

def wet_6.go(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +mI: Nat, +mS: Nat, +mO: Nat, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), mI, True{})), +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fD: T.Le(N, D), +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, q)), +fE2: T.Le(E2, Nat.mul(5n, qc)), +f5I: T.Le(Nat.mul(mI, N), Nat.mul(5n, q)), +f5S: T.Le(Nat.mul(mS, N), Nat.mul(5n, q)), +f5C: T.Le(Nat.mul(mI, N), Nat.mul(5n, qc)), +f4I: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, q), C1)), +f4S: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(16n, q), C1)), +f4C: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, qc), C2)), +f9: T.Le(Nat.add(Nat.mul(1n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(79n, D), C1))), top), +f9C: T.Le(Nat.add(Nat.mul(0n, qc), Nat.add(Nat.mul(8n, qc), Nat.add(Nat.mul(79n, D), C2))), top), +fq: T.Le(Nat.mul(2n, q), Nat.mul(80n, D)), +fc: T.Le(Nat.mul(1n, qc), Nat.mul(80n, D)), +fV: T.Le(Nat.mul(80n, D), V), +fO: T.Le(mO, 79n), +f: Nat, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +L: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, +b: Li.Pos, +low: U32, +n: Nat, +inv: Inv(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, O, L, On.Bt{b, low, n}, x, y, z, done, 6n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6), own: M.Both({Nat.is_eq(n, 60n) == False{} : Bool}, {u6 == 1n : Nat}), +so: M.Yes(Li.some(b)), +ii: In.In(rsI, N, qc, C2, E2, Nat.mul(r, D), lag, c, u6, b, low, n)) -> Res(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 6n, On.work(On.Mx{a, s, c, p, tn}, S, O, L, On.Bt{b, low, n}, x, y, z, done, todo, sold))):
  (+o1, +o2) = own
  wet_6.at(Li.at_end(b, On.quick()), Nat.is_lt(c, 10n), tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, mI, mS, mO, okI, okS, okO, iI, iS, iO, jI, jS, jO, fD, fE0, fE1, fE2, f5I, f5S, f5C, f4I, f4S, f4C, f9, f9C, fq, fc, fV, fO, f, a, s, c, p, tn, S, O, L, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, b, low, n, inv, o1, o2, so, (%o2 : In.In(rsI, N, qc, C2, E2, Nat.mul(r, D), lag, c, _, b, low, n); ii), {==}, {==}, behind(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, O, L, On.Bt{b, low, n}, x, y, z, done, 6n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, inv))

def wet_6(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +mI: Nat, +mS: Nat, +mO: Nat, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), mI, True{})), +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fD: T.Le(N, D), +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, q)), +fE2: T.Le(E2, Nat.mul(5n, qc)), +f5I: T.Le(Nat.mul(mI, N), Nat.mul(5n, q)), +f5S: T.Le(Nat.mul(mS, N), Nat.mul(5n, q)), +f5C: T.Le(Nat.mul(mI, N), Nat.mul(5n, qc)), +f4I: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, q), C1)), +f4S: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(16n, q), C1)), +f4C: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, qc), C2)), +f9: T.Le(Nat.add(Nat.mul(1n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(79n, D), C1))), top), +f9C: T.Le(Nat.add(Nat.mul(0n, qc), Nat.add(Nat.mul(8n, qc), Nat.add(Nat.mul(79n, D), C2))), top), +fq: T.Le(Nat.mul(2n, q), Nat.mul(80n, D)), +fc: T.Le(Nat.mul(1n, qc), Nat.mul(80n, D)), +fV: T.Le(Nat.mul(80n, D), V), +fO: T.Le(mO, 79n), +f: Nat, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +L: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, +b: Li.Pos, +low: U32, +n: Nat, +inv: Inv(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, O, L, On.Bt{b, low, n}, x, y, z, done, 6n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6), +so: M.Yes(Li.some(b))) -> Res(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 6n, On.work(On.Mx{a, s, c, p, tn}, S, O, L, On.Bt{b, low, n}, x, y, z, done, todo, sold))):
  wet_6.go(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, mI, mS, mO, okI, okS, okO, iI, iS, iO, jI, jS, jO, fD, fE0, fE1, fE2, f5I, f5S, f5C, f4I, f4S, f4C, f9, f9C, fq, fc, fV, fO, f, a, s, c, p, tn, S, O, L, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, b, low, n, inv,
    Or.seat_own(6n, done, todo, n, u6, seat_of_6(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, O, L, On.Bt{b, low, n}, x, y, z, done, 6n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, inv), {==}), so, in_of_6(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, O, L, On.Bt{b, low, n}, x, y, z, done, 6n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, inv))

def vis_6(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +mI: Nat, +mS: Nat, +mO: Nat, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), mI, True{})), +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fD: T.Le(N, D), +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, q)), +fE2: T.Le(E2, Nat.mul(5n, qc)), +f5I: T.Le(Nat.mul(mI, N), Nat.mul(5n, q)), +f5S: T.Le(Nat.mul(mS, N), Nat.mul(5n, q)), +f5C: T.Le(Nat.mul(mI, N), Nat.mul(5n, qc)), +f4I: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, q), C1)), +f4S: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(16n, q), C1)), +f4C: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, qc), C2)), +f9: T.Le(Nat.add(Nat.mul(1n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(79n, D), C1))), top), +f9C: T.Le(Nat.add(Nat.mul(0n, qc), Nat.add(Nat.mul(8n, qc), Nat.add(Nat.mul(79n, D), C2))), top), +fq: T.Le(Nat.mul(2n, q), Nat.mul(80n, D)), +fc: T.Le(Nat.mul(1n, qc), Nat.mul(80n, D)), +fV: T.Le(Nat.mul(80n, D), V), +fO: T.Le(mO, 79n), +f: Nat, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +L: On.Bt, C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, +inv: Inv(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, O, L, C, x, y, z, done, 6n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6)) -> Res(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 6n, On.work(On.Mx{a, s, c, p, tn}, S, O, L, C, x, y, z, done, todo, sold))):
  match C:
    case On.Bt{Li.P0{}, +low, +n}:
      dry_6(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, mI, mS, mO, okI, okS, okO, iI, iS, iO, jI, jS, jO, fD, fE0, fE1, fE2, f5I, f5S, f5C, f4I, f4S, f4C, f9, f9C, fq, fc, fV, fO, f, a, s, c, p, tn, S, O, L, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, low, n, inv)
    case On.Bt{Li.P1{+h0}, +low, +n}:
      wet_6(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, mI, mS, mO, okI, okS, okO, iI, iS, iO, jI, jS, jO, fD, fE0, fE1, fE2, f5I, f5S, f5C, f4I, f4S, f4C, f9, f9C, fq, fc, fV, fO, f, a, s, c, p, tn, S, O, L, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, Li.P1{h0}, low, n, inv, {==})
    case On.Bt{Li.P2{+h0, +h1}, +low, +n}:
      wet_6(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, mI, mS, mO, okI, okS, okO, iI, iS, iO, jI, jS, jO, fD, fE0, fE1, fE2, f5I, f5S, f5C, f4I, f4S, f4C, f9, f9C, fq, fc, fV, fO, f, a, s, c, p, tn, S, O, L, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, Li.P2{h0, h1}, low, n, inv, {==})
    case On.Bt{Li.P3{+h0, +h1, +h2}, +low, +n}:
      wet_6(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, mI, mS, mO, okI, okS, okO, iI, iS, iO, jI, jS, jO, fD, fE0, fE1, fE2, f5I, f5S, f5C, f4I, f4S, f4C, f9, f9C, fq, fc, fV, fO, f, a, s, c, p, tn, S, O, L, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, Li.P3{h0, h1, h2}, low, n, inv, {==})

# ---- The outlet belt ----

def out_open(b: Li.Pos, +low: U32, +n: Nat, +rs: +List<Ta.Page>, +r: Nat, +u0: Nat, +u3: Nat, +so: M.Yes(Li.some(b)), o: Out(On.Bt{b, low, n}, rs, r, u0, u3)) -> M.Both({n == 0n : Nat}, Sigma<&2, &2, Nat, v => M.Both(Ta.K(rs, b, low, v), T.Le(Nat.add(v, u0), Nat.add(r, u3)))>):
  match b:
    case Li.P0{}:
      Empty.absurd(M.Both({n == 0n : Nat}, Sigma<&2, &2, Nat, v => M.Both(Ta.K(rs, Li.P0{},  low, v), T.Le(Nat.add(v, u0), Nat.add(r, u3)))>), M.clash(so))
    case Li.P1{h0}:
      o
    case Li.P2{h0, h1}:
      o
    case Li.P3{h0, h1, h2}:
      o

# An empty one has its rearmost item at the end.
def Clear(v: Li.Slid) -> Data:
  match v:
    case Li.Slid{Li.P0{}, low, g}:
      {low == M.one() : U32}
    case Li.Slid{b, low, g}:
      Unit

def clear_stay(b: Li.Pos, +speed: U32) -> Clear(Li.stay(b, speed)):
  match b:
    case Li.P0{}:
      {==}
    case Li.P1{h0}:
      Unit{}
    case Li.P2{h0, h1}:
      Unit{}
    case Li.P3{h0, h1, h2}:
      Unit{}

def clear_pass(b: Li.Pos, +speed: U32) -> Clear(Li.pass(b, speed)):
  match b:
    case Li.P0{}:
      {==}
    case Li.P1{p}:
      {==}
    case Li.P2{p, q}:
      Unit{}
    case Li.P3{p, q, r}:
      Unit{}

def out_slid(v: Li.Slid, +rs: +List<Ta.Page>, +r: Nat, +u0: Nat, +u3: Nat, +w: Nat, +k: Ta.Slid_k(v, rs, w), +c: Clear(v), +g: T.Le(Nat.add(w, u0), Nat.add(r, u3))) -> Out(Se.bt(v), rs, r, u0, u3):
  match v:
    case Li.Slid{Li.P0{}, low, h}:
      (c, {==})
    case Li.Slid{Li.P1{h0}, low, h}:
      ({==}, (w, (k, g)))
    case Li.Slid{Li.P2{h0, h1}, low, h}:
      ({==}, (w, (k, g)))
    case Li.Slid{Li.P3{h0, h1, h2}, low, h}:
      ({==}, (w, (k, g)))

def and_no(a: Bool) -> {(a && False{}) == False{} : Bool}:
  match a:
    case True{}:
      {==}
    case False{}:
      {==}

# A belt with an item needs at least one more visit.
def waits(b: Li.Pos, +low: U32, +so: M.Yes(Li.some(b))) -> M.No(Li.takes(b, low) && Ta.comes(b, False{})):
  match b:
    case Li.P0{}:
      Empty.absurd(M.No(Li.takes(Li.P0{}, low) && True{}), M.clash(so))
    case Li.P1{+h0}:
      and_no(Li.takes(Li.P1{h0}, low))
    case Li.P2{+h0, +h1}:
      and_no(Li.takes(Li.P2{h0, h1}, low))
    case Li.P3{+h0, +h1, +h2}:
      and_no(Li.takes(Li.P3{h0, h1, h2}, low))

def one_less(+v: Nat, +u0: Nat, +r: Nat, +h: T.Le(1n, v), +g: T.Le(Nat.add(v, u0), Nat.add(r, 1n))) -> T.Le(Nat.add(Nat.sub(v, 1n), u0), Nat.add(r, 0n)):
  +e = {A.le_of_eq(Nat.add(1n, Nat.sub(v, 1n)), v, A.add_sub_of_le(1n, v, h)) : T.Le(1n+Nat.sub(v, 1n), v)}
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.K{0n}}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{3n}}, T.Claim{T.Plus{T.V{3n}, T.V{1n}}, T.Plus{T.V{2n}, T.K{1n}}}], [Nat.sub(v, 1n), u0, r, v], (e, (g, Unit{})), {==})

def sell_off(tm: M.Timing, +lagS: Nat, +r: Nat, +D: Nat, +lag: Nat, +n: Nat, +V: Nat, +h: T.Le(r, 79n), +s: Sell(tm, lagS, r, D, lag, 1n+n, V)) -> Sell(tm, Nat.sub(lagS, V), r, D, lag, n, V):
  match tm:
    case M.Nominal{}:
      +m = {A.mul_le_mul_r(r, 79n, D, h) : T.Le(Nat.mul(r, D), Nat.mul(79n, D))}
      Su.down2(lagS, V, Nat.mul(r, D), Nat.add(lag, Nat.add(Nat.mul(n, V), Nat.mul(79n, D))),
        T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Times{79n, T.V{5n}}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{3n}, T.Plus{T.Plus{T.V{2n}, T.V{4n}}, T.Times{79n, T.V{5n}}}}}], [lagS, Nat.mul(r, D), V, lag, Nat.mul(n, V), D], (s, Unit{}), {==}),
        T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Times{79n, T.V{3n}}}}}, [T.Claim{T.V{0n}, T.Times{79n, T.V{3n}}}], [Nat.mul(r, D), lag, Nat.mul(n, V), D], (m, Unit{}), {==}))
    case M.Float{}:
      Unit{}

def sold_up(+sum0: Nat, +lagS: Nat, +sold: Nat, +V: Nat, +h: T.Le(sum0, Nat.add(lagS, Nat.mul(sold, V)))) -> T.Le(sum0, Nat.add(Nat.sub(lagS, V), Nat.mul(1n+sold, V))):
  +e = {Su.up(lagS, V) : T.Le(lagS, Nat.add(Nat.sub(lagS, V), V))}
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{4n}, T.V{3n}}}, T.Claim{T.V{4n}, T.Plus{T.V{1n}, T.V{2n}}}], [sum0, Nat.sub(lagS, V), V, Nat.mul(sold, V), lagS], (h, (e, Unit{})), {==})

def held_left(v: Li.Slid) -> {In.left(v) == held(Se.bt(v)) : Nat}:
  match v:
    case Li.Slid{b, low, g}:
      {==}

def dry_3.at(cc: Bool, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +mI: Nat, +mS: Nat, +mO: Nat, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), mI, True{})), +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fD: T.Le(N, D), +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, q)), +fE2: T.Le(E2, Nat.mul(5n, qc)), +f5I: T.Le(Nat.mul(mI, N), Nat.mul(5n, q)), +f5S: T.Le(Nat.mul(mS, N), Nat.mul(5n, q)), +f5C: T.Le(Nat.mul(mI, N), Nat.mul(5n, qc)), +f4I: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, q), C1)), +f4S: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(16n, q), C1)), +f4C: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, qc), C2)), +f9: T.Le(Nat.add(Nat.mul(1n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(79n, D), C1))), top), +f9C: T.Le(Nat.add(Nat.mul(0n, qc), Nat.add(Nat.mul(8n, qc), Nat.add(Nat.mul(79n, D), C2))), top), +fq: T.Le(Nat.mul(2n, q), Nat.mul(80n, D)), +fc: T.Le(Nat.mul(1n, qc), Nat.mul(80n, D)), +fV: T.Le(Nat.mul(80n, D), V), +fO: T.Le(mO, 79n), +f: Nat, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +L: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, +low: U32, +n: Nat, inv: Inv(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, On.Bt{Li.P0{}, low, n}, L, C, x, y, z, done, 3n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6), +g: {Nat.is_eq(1n+n, 60n) == cc : Bool}, +o1: {Nat.is_eq(n, 60n) == False{} : Bool}, +o2: {u3 == 1n : Nat}, +le: T.Le(1n+n, 60n)) -> Res(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 3n, On.work(On.Mx{a, s, c, p, tn}, S, On.Bt{Li.P0{}, low, n}, L, C, x, y, z, done, todo, sold))):
  match cc:
    case True{}:
      (vo, r0) = inv
      (vl, r1) = r0
      (vs, r2) = r1
      (vc, r3) = r2
      (vk, r4) = r3
      (vu, r5) = r4
      (vw, r6) = r5
      (vh, r7) = r6
      (ve, r8) = r7
      (vm, r9) = r8
      (vn, vd) = r9
      (St{a, s, c, p, tn, S, On.Bt{Li.P0{}, M.one(), 1n+n}, L, C, x, y, z, done, M.swap(todo), sold, r, lag, lagS, wk, u0, u1, 0n, u5, u6}, (Se.sleep_3(tm, late, codes, t, a, s, c, p, tn, S, L, C, x, y, z, done, todo, sold, low, n, A.lt_of_succ_le(n, 60n, le), g),
        (Or.ord_nap(3n, f, done, todo, u0, u1, u3, u5, u6, u0, u1, 0n, u5, u6, Or.awake(nap(S)), Or.awake(nap(On.Bt{Li.P0{}, low, n})), Or.awake(nap(L)), Or.awake(nap(C)), Or.awake(nap(S)), Or.awake(nap(On.Bt{Li.P0{}, M.one(), 1n+n})), Or.awake(nap(L)), Or.awake(nap(C)), naps(S, On.Bt{Li.P0{}, low, n}, L, C, x, y, z), Or.slept(n), naps(S, On.Bt{Li.P0{}, M.one(), 1n+n}, L, C, x, y, z), Or.slept(1n+n), vo, {==}, {==}, o2, {==}, {==}, {==}, {==}, {==}, awake_off(n, 1n+n, o1, g), {==}, {==}, T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}}}}, T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{7n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}}}}}}, [T.Claim{T.V{1n}, T.K{1n}}], [Or.slept(nap(S)), Or.slept(nap(On.Bt{Li.P0{}, M.one(), 1n+n})), Or.slept(nap(L)), Or.slept(nap(C)), Or.slept(x), Or.slept(y), Or.slept(z), Or.slept(nap(On.Bt{Li.P0{}, low, n}))], (slept_most(Nat.is_eq(1n+n, 60n)), Unit{}), {==}), A.le_trans(Or.slept(1n+n), 1n, 1n+Or.slept(n), slept_most(Nat.is_eq(1n+n, 60n)), A.zero_le(Or.slept(n)))), (vl, (vs, (vc, (vk, (({==}, le), (vw, (vh, (ve, (vm, (vn, vd)))))))))))))
    case False{}:
      (vo, r0) = inv
      (vl, r1) = r0
      (vs, r2) = r1
      (vc, r3) = r2
      (vk, r4) = r3
      (vu, r5) = r4
      (vw, r6) = r5
      (vh, r7) = r6
      (ve, r8) = r7
      (vm, r9) = r8
      (vn, vd) = r9
      (St{a, s, c, p, tn, S, On.Bt{Li.P0{}, M.one(), 1n+n}, L, C, x, y, z, 3n <> done, todo, sold, r, lag, lagS, wk, u0, u1, 0n, u5, u6}, (Se.idle_3(tm, late, codes, t, a, s, c, p, tn, S, L, C, x, y, z, done, todo, sold, low, n, A.lt_of_succ_le(n, 60n, le), g),
        ((%awake_as(n, nap(On.Bt{Li.P0{}, M.one(), 1n+n}), False{}, o1, g) : Or.Ord(f, 3n <> done, todo, u0, u1, 0n, u5, u6, Or.awake(nap(S)), _, Or.awake(nap(L)), Or.awake(nap(C)), naps(S, On.Bt{Li.P0{}, M.one(), 1n+n}, L, C, x, y, z), Or.slept(nap(On.Bt{Li.P0{}, M.one(), 1n+n}))); ord_less(f, 3n <> done, todo, u0, u1, 0n, u5, u6, Or.awake(nap(S)), Or.awake(nap(On.Bt{Li.P0{}, low, n})), Or.awake(nap(L)), Or.awake(nap(C)), naps(S, On.Bt{Li.P0{}, low, n}, L, C, x, y, z), Or.slept(nap(On.Bt{Li.P0{}, low, n})), naps(S, On.Bt{Li.P0{}, M.one(), 1n+n}, L, C, x, y, z), Or.slept(nap(On.Bt{Li.P0{}, M.one(), 1n+n})), Or.ord_go(3n, f, done, todo, u0, u1, u3, u5, u6, u0, u1, 0n, u5, u6, Or.awake(nap(S)), Or.awake(nap(On.Bt{Li.P0{}, low, n})), Or.awake(nap(L)), Or.awake(nap(C)), naps(S, On.Bt{Li.P0{}, low, n}, L, C, x, y, z), Or.slept(nap(On.Bt{Li.P0{}, low, n})), vo, {==}, {==}, o2, {==}, {==}, {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}}}}, T.Plus{T.V{0n}, T.Plus{T.V{7n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}}}}}, [T.Claim{T.V{1n}, T.K{0n}}], [Or.slept(nap(S)), Or.slept(nap(On.Bt{Li.P0{}, M.one(), 1n+n})), Or.slept(nap(L)), Or.slept(nap(C)), Or.slept(x), Or.slept(y), Or.slept(z), Or.slept(nap(On.Bt{Li.P0{}, low, n}))], (ones_of(Nat.is_eq(nap(On.Bt{Li.P0{}, M.one(), 1n+n}), 60n), False{}, g, 0n, {==}), Unit{}), {==}), A.le_trans(Or.slept(nap(On.Bt{Li.P0{}, M.one(), 1n+n})), 0n, Or.slept(nap(On.Bt{Li.P0{}, low, n})), ones_of(Nat.is_eq(nap(On.Bt{Li.P0{}, M.one(), 1n+n}), 60n), False{}, g, 0n, {==}), A.zero_le(Or.slept(nap(On.Bt{Li.P0{}, low, n})))))), (vl, (vs, (vc, (vk, (({==}, le), (vw, (vh, (ve, (vm, (vn, vd)))))))))))))

def dry_3.go(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +mI: Nat, +mS: Nat, +mO: Nat, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), mI, True{})), +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fD: T.Le(N, D), +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, q)), +fE2: T.Le(E2, Nat.mul(5n, qc)), +f5I: T.Le(Nat.mul(mI, N), Nat.mul(5n, q)), +f5S: T.Le(Nat.mul(mS, N), Nat.mul(5n, q)), +f5C: T.Le(Nat.mul(mI, N), Nat.mul(5n, qc)), +f4I: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, q), C1)), +f4S: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(16n, q), C1)), +f4C: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, qc), C2)), +f9: T.Le(Nat.add(Nat.mul(1n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(79n, D), C1))), top), +f9C: T.Le(Nat.add(Nat.mul(0n, qc), Nat.add(Nat.mul(8n, qc), Nat.add(Nat.mul(79n, D), C2))), top), +fq: T.Le(Nat.mul(2n, q), Nat.mul(80n, D)), +fc: T.Le(Nat.mul(1n, qc), Nat.mul(80n, D)), +fV: T.Le(Nat.mul(80n, D), V), +fO: T.Le(mO, 79n), +f: Nat, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +L: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, +low: U32, +n: Nat, inv: Inv(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, On.Bt{Li.P0{}, low, n}, L, C, x, y, z, done, 3n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6), own: M.Both({Nat.is_eq(n, 60n) == False{} : Bool}, {u3 == 1n : Nat}), +le: M.Both({low == M.one() : U32}, T.Le(n, 60n))) -> Res(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 3n, On.work(On.Mx{a, s, c, p, tn}, S, On.Bt{Li.P0{}, low, n}, L, C, x, y, z, done, todo, sold))):
  (+o1, +o2) = own
  (l1, +l2) = le
  dry_3.at(Nat.is_eq(1n+n, 60n), tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, mI, mS, mO, okI, okS, okO, iI, iS, iO, jI, jS, jO, fD, fE0, fE1, fE2, f5I, f5S, f5C, f4I, f4S, f4C, f9, f9C, fq, fc, fV, fO, f, a, s, c, p, tn, S, L, C, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, low, n, inv, {==}, o1, o2, below(n, 60n, l2, o1))

def seat_of_3(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +L: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, inv: Inv(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, a, s, c, p, tn, S, O, L, C, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6)) -> Or.Seat(Tu.Of{3n}, done, todo, Or.awake(nap(O)), u3):
  (vo, r0) = inv
  (vl, r1) = r0
  (vs, r2) = r1
  (vc, r3) = r2
  (vk, r4) = r3
  (vu, r5) = r4
  (vw, r6) = r5
  (vh, r7) = r6
  (ve, r8) = r7
  (vm, r9) = r8
  (vn, vd) = r9
  seat_3(f, done, todo, u0, u1, u3, u5, u6, Or.awake(nap(S)), Or.awake(nap(O)), Or.awake(nap(L)), Or.awake(nap(C)), naps(S, O, L, C, x, y, z), Or.slept(nap(O)), vo)

def out_of(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +L: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, inv: Inv(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, a, s, c, p, tn, S, O, L, C, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6)) -> Out(O, rsO, r, u0, u3):
  (vo, r0) = inv
  (vl, r1) = r0
  (vs, r2) = r1
  (vc, r3) = r2
  (vk, r4) = r3
  (vu, r5) = r4
  (vw, r6) = r5
  (vh, r7) = r6
  (ve, r8) = r7
  (vm, r9) = r8
  (vn, vd) = r9
  vu

def left_of(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +L: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, inv: Inv(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, a, s, c, p, tn, S, O, L, C, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6)) -> Be.Left(tm, r, p):
  (vo, r0) = inv
  (vl, r1) = r0
  (vs, r2) = r1
  (vc, r3) = r2
  (vk, r4) = r3
  (vu, r5) = r4
  (vw, r6) = r5
  (vh, r7) = r6
  (ve, r8) = r7
  (vm, r9) = r8
  (vn, vd) = r9
  vk

def dry_3(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +mI: Nat, +mS: Nat, +mO: Nat, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), mI, True{})), +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fD: T.Le(N, D), +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, q)), +fE2: T.Le(E2, Nat.mul(5n, qc)), +f5I: T.Le(Nat.mul(mI, N), Nat.mul(5n, q)), +f5S: T.Le(Nat.mul(mS, N), Nat.mul(5n, q)), +f5C: T.Le(Nat.mul(mI, N), Nat.mul(5n, qc)), +f4I: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, q), C1)), +f4S: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(16n, q), C1)), +f4C: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, qc), C2)), +f9: T.Le(Nat.add(Nat.mul(1n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(79n, D), C1))), top), +f9C: T.Le(Nat.add(Nat.mul(0n, qc), Nat.add(Nat.mul(8n, qc), Nat.add(Nat.mul(79n, D), C2))), top), +fq: T.Le(Nat.mul(2n, q), Nat.mul(80n, D)), +fc: T.Le(Nat.mul(1n, qc), Nat.mul(80n, D)), +fV: T.Le(Nat.mul(80n, D), V), +fO: T.Le(mO, 79n), +f: Nat, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +L: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, +low: U32, +n: Nat, +inv: Inv(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, On.Bt{Li.P0{}, low, n}, L, C, x, y, z, done, 3n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6)) -> Res(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 3n, On.work(On.Mx{a, s, c, p, tn}, S, On.Bt{Li.P0{}, low, n}, L, C, x, y, z, done, todo, sold))):
  dry_3.go(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, mI, mS, mO, okI, okS, okO, iI, iS, iO, jI, jS, jO, fD, fE0, fE1, fE2, f5I, f5S, f5C, f4I, f4S, f4C, f9, f9C, fq, fc, fV, fO, f, a, s, c, p, tn, S, L, C, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, low, n, inv,
    Or.seat_own(3n, done, todo, n, u3, seat_of_3(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, On.Bt{Li.P0{}, low, n}, L, C, x, y, z, done, 3n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, inv), {==}),
    out_of(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, On.Bt{Li.P0{}, low, n}, L, C, x, y, z, done, 3n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, inv))

def wet_3.end(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +mI: Nat, +mS: Nat, +mO: Nat, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), mI, True{})), +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fD: T.Le(N, D), +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, q)), +fE2: T.Le(E2, Nat.mul(5n, qc)), +f5I: T.Le(Nat.mul(mI, N), Nat.mul(5n, q)), +f5S: T.Le(Nat.mul(mS, N), Nat.mul(5n, q)), +f5C: T.Le(Nat.mul(mI, N), Nat.mul(5n, qc)), +f4I: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, q), C1)), +f4S: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(16n, q), C1)), +f4C: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, qc), C2)), +f9: T.Le(Nat.add(Nat.mul(1n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(79n, D), C1))), top), +f9C: T.Le(Nat.add(Nat.mul(0n, qc), Nat.add(Nat.mul(8n, qc), Nat.add(Nat.mul(79n, D), C2))), top), +fq: T.Le(Nat.mul(2n, q), Nat.mul(80n, D)), +fc: T.Le(Nat.mul(1n, qc), Nat.mul(80n, D)), +fV: T.Le(Nat.mul(80n, D), V), +fO: T.Le(mO, 79n), +f: Nat, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +L: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, +b: Li.Pos, +low: U32, +n: Nat, inv: Inv(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, On.Bt{b, low, n}, L, C, x, y, z, done, 3n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6), +o1: {Nat.is_eq(n, 60n) == False{} : Bool}, +o2: {u3 == 1n : Nat}, +v: Li.Slid, +sold2: Nat, +lagS2: Nat, +h: {G.roll(Li.load(3n, b), n, On.slow(), M.one(), Se.parts(tm, late, codes), t, On.lane(3n, 10n, Game.East{}), On.work(On.Mx{a, s, c, p, tn}, S, On.Bt{b, low, n}, L, C, x, y, z, done, todo, sold)) == G.Moved{Li.cell_of(3n, v), On.work(On.Mx{a, s, c, p, tn}, S, On.Bt{b, low, n}, L, C, x, y, z, done, todo, sold2)} : G.Moved},
  +ou: Out(Se.bt(v), rsO, r, u0, 0n), +se: Sell(tm, lagS2, r, D, lag, held(Se.bt(v)), V), +ac: T.Le(sum0, Nat.add(lagS2, Nat.mul(sold2, V)))) -> Res(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 3n, On.work(On.Mx{a, s, c, p, tn}, S, On.Bt{b, low, n}, L, C, x, y, z, done, todo, sold))):
  (vo, r0) = inv
  (vl, r1) = r0
  (vs, r2) = r1
  (vc, r3) = r2
  (vk, r4) = r3
  (vu, r5) = r4
  (vw, r6) = r5
  (vh, r7) = r6
  (ve, r8) = r7
  (vm, r9) = r8
  (vn, vd) = r9
  (St{a, s, c, p, tn, S, Se.bt(v), L, C, x, y, z, 3n <> done, todo, sold2, r, lag, lagS2, wk, u0, u1, 0n, u5, u6}, (Se.rolls_3(tm, late, codes, t, a, s, c, p, tn, S, L, C, x, y, z, done, todo, sold, b, low, n, v, a, s, c, sold2, h),
    ((%awake_as(n, nap(Se.bt(v)), False{}, o1, slid_nap(v)) : Or.Ord(f, 3n <> done, todo, u0, u1, 0n, u5, u6, Or.awake(nap(S)), _, Or.awake(nap(L)), Or.awake(nap(C)), naps(S, Se.bt(v), L, C, x, y, z), Or.slept(nap(Se.bt(v)))); ord_less(f, 3n <> done, todo, u0, u1, 0n, u5, u6, Or.awake(nap(S)), Or.awake(nap(On.Bt{b, low, n})), Or.awake(nap(L)), Or.awake(nap(C)), naps(S, On.Bt{b, low, n}, L, C, x, y, z), Or.slept(nap(On.Bt{b, low, n})), naps(S, Se.bt(v), L, C, x, y, z), Or.slept(nap(Se.bt(v))), Or.ord_go(3n, f, done, todo, u0, u1, u3, u5, u6, u0, u1, 0n, u5, u6, Or.awake(nap(S)), Or.awake(nap(On.Bt{b, low, n})), Or.awake(nap(L)), Or.awake(nap(C)), naps(S, On.Bt{b, low, n}, L, C, x, y, z), Or.slept(nap(On.Bt{b, low, n})), vo, {==}, {==}, o2, {==}, {==}, {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}}}}, T.Plus{T.V{0n}, T.Plus{T.V{7n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}}}}}, [T.Claim{T.V{1n}, T.K{0n}}], [Or.slept(nap(S)), Or.slept(nap(Se.bt(v))), Or.slept(nap(L)), Or.slept(nap(C)), Or.slept(x), Or.slept(y), Or.slept(z), Or.slept(nap(On.Bt{b, low, n}))], (ones_of(Nat.is_eq(nap(Se.bt(v)), 60n), False{}, slid_nap(v), 0n, {==}), Unit{}), {==}), A.le_trans(Or.slept(nap(Se.bt(v))), 0n, Or.slept(nap(On.Bt{b, low, n})), ones_of(Nat.is_eq(nap(Se.bt(v)), 60n), False{}, slid_nap(v), 0n, {==}), A.zero_le(Or.slept(nap(On.Bt{b, low, n})))))), (vl, (vs, (vc, (vk, (ou, (vw, (vh, (se, (ac, (vn, vd)))))))))))))

def sell_of(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +L: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, inv: Inv(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, a, s, c, p, tn, S, O, L, C, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6)) -> Sell(tm, lagS, r, D, lag, held(O), V):
  (vo, r0) = inv
  (vl, r1) = r0
  (vs, r2) = r1
  (vc, r3) = r2
  (vk, r4) = r3
  (vu, r5) = r4
  (vw, r6) = r5
  (vh, r7) = r6
  (ve, r8) = r7
  (vm, r9) = r8
  (vn, vd) = r9
  ve

def acc_of(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +L: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, inv: Inv(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, a, s, c, p, tn, S, O, L, C, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6)) -> T.Le(sum0, Nat.add(lagS, Nat.mul(sold, V))):
  (vo, r0) = inv
  (vl, r1) = r0
  (vs, r2) = r1
  (vc, r3) = r2
  (vk, r4) = r3
  (vu, r5) = r4
  (vw, r6) = r5
  (vh, r7) = r6
  (ve, r8) = r7
  (vm, r9) = r8
  (vn, vd) = r9
  vm

def wet_3.at(c1: Bool, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +mI: Nat, +mS: Nat, +mO: Nat, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), mI, True{})), +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fD: T.Le(N, D), +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, q)), +fE2: T.Le(E2, Nat.mul(5n, qc)), +f5I: T.Le(Nat.mul(mI, N), Nat.mul(5n, q)), +f5S: T.Le(Nat.mul(mS, N), Nat.mul(5n, q)), +f5C: T.Le(Nat.mul(mI, N), Nat.mul(5n, qc)), +f4I: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, q), C1)), +f4S: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(16n, q), C1)), +f4C: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, qc), C2)), +f9: T.Le(Nat.add(Nat.mul(1n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(79n, D), C1))), top), +f9C: T.Le(Nat.add(Nat.mul(0n, qc), Nat.add(Nat.mul(8n, qc), Nat.add(Nat.mul(79n, D), C2))), top), +fq: T.Le(Nat.mul(2n, q), Nat.mul(80n, D)), +fc: T.Le(Nat.mul(1n, qc), Nat.mul(80n, D)), +fV: T.Le(Nat.mul(80n, D), V), +fO: T.Le(mO, 79n), +f: Nat, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +L: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, +b: Li.Pos, +low: U32, +n: Nat, +inv: Inv(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, On.Bt{b, low, n}, L, C, x, y, z, done, 3n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6), +o1: {Nat.is_eq(n, 60n) == False{} : Bool}, +o2: {u3 == 1n : Nat}, +so: M.Yes(Li.some(b)), +e1: {Li.at_end(b, On.slow()) == c1 : Bool}, +v: Nat, +k: Ta.K(rsO, b, low, v), +g: T.Le(Nat.add(v, u0), Nat.add(r, 1n))) -> Res(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 3n, On.work(On.Mx{a, s, c, p, tn}, S, On.Bt{b, low, n}, L, C, x, y, z, done, todo, sold))):
  match c1:
    case False{}:
      wet_3.end(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, mI, mS, mO, okI, okS, okO, iI, iS, iO, jI, jS, jO, fD, fE0, fE1, fE2, f5I, f5S, f5C, f4I, f4S, f4C, f9, f9C, fq, fc, fV, fO, f, a, s, c, p, tn, S, L, C, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, b, low, n, inv, o1, o2, Li.stay(b, On.slow()), sold, lagS, Li.roll_stay(b, 3n, n, On.slow(), Se.parts(tm, late, codes), t, On.lane(3n, 10n, Game.East{}), On.work(On.Mx{a, s, c, p, tn}, S, On.Bt{b, low, n}, L, C, x, y, z, done, todo, sold), so, (%Equal.sym(Bool, Li.at_end(b, On.slow()), False{}, e1) : M.Yes(Bool.not(_) || Bool.not(Li.is_given(Li.offer(3n, Se.parts(tm, late, codes), t, On.lane(3n, 10n, Game.East{}), On.work(On.Mx{a, s, c, p, tn}, S, On.Bt{b, low, n}, L, C, x, y, z, done, todo, sold))))); {==})),
        out_slid(Li.stay(b, On.slow()), rsO, r, u0, 0n, Nat.sub(v, 1n), Ta.k_on(rsO, On.slow(), mO, False{}, okO, b, low, v, k, e1), clear_stay(b, On.slow()), one_less(v, u0, r, Ta.k_shut(rsO, On.slow(), mO, False{}, okO, b, low, v, k, waits(b, low, so)), g)),
        (%held_left(Li.stay(b, On.slow())) : Sell(tm, lagS, r, D, lag, _, V); %In.stay_left(b, On.slow()) : Sell(tm, lagS, r, D, lag, _, V); sell_of(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, On.Bt{b, low, n}, L, C, x, y, z, done, 3n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, inv)), acc_of(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, On.Bt{b, low, n}, L, C, x, y, z, done, 3n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, inv))
    case True{}:
      wet_3.end(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, mI, mS, mO, okI, okS, okO, iI, iS, iO, jI, jS, jO, fD, fE0, fE1, fE2, f5I, f5S, f5C, f4I, f4S, f4C, f9, f9C, fq, fc, fV, fO, f, a, s, c, p, tn, S, L, C, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, b, low, n, inv, o1, o2, Li.pass(b, On.slow()), 1n+sold, Nat.sub(lagS, V), Li.roll_pass(b, 3n, n, On.slow(), Se.parts(tm, late, codes), t, On.lane(3n, 10n, Game.East{}), On.work(On.Mx{a, s, c, p, tn}, S, On.Bt{b, low, n}, L, C, x, y, z, done, todo, sold), On.work(On.Mx{a, s, c, p, tn}, S, On.Bt{b, low, n}, L, C, x, y, z, done, todo, 1n+sold), so, Ta.k_two(rsO, On.slow(), mO, False{}, okO, b, low, v, k), e1, {==}),
        out_slid(Li.pass(b, On.slow()), rsO, r, u0, 0n, Nat.sub(v, 1n), Ta.k_pass(rsO, On.slow(), mO, False{}, okO, b, low, v, k, e1), clear_pass(b, On.slow()), one_less(v, u0, r, Ta.k_shut(rsO, On.slow(), mO, False{}, okO, b, low, v, k, waits(b, low, so)), g)),
        (%held_left(Li.pass(b, On.slow())) : Sell(tm, Nat.sub(lagS, V), r, D, lag, _, V); %In.pass_left(b, On.slow()) : Sell(tm, Nat.sub(lagS, V), r, D, lag, _, V);
          sell_off(tm, lagS, r, D, lag, A.pred(Li.count(b)), V, Be.left_most(tm, r, p, left_of(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, On.Bt{b, low, n}, L, C, x, y, z, done, 3n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, inv)), (%In.full_count(b, so) : Sell(tm, lagS, r, D, lag, _, V); sell_of(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, On.Bt{b, low, n}, L, C, x, y, z, done, 3n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, inv)))),
        sold_up(sum0, lagS, sold, V, acc_of(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, On.Bt{b, low, n}, L, C, x, y, z, done, 3n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, inv)))

def wet_3.go2(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +mI: Nat, +mS: Nat, +mO: Nat, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), mI, True{})), +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fD: T.Le(N, D), +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, q)), +fE2: T.Le(E2, Nat.mul(5n, qc)), +f5I: T.Le(Nat.mul(mI, N), Nat.mul(5n, q)), +f5S: T.Le(Nat.mul(mS, N), Nat.mul(5n, q)), +f5C: T.Le(Nat.mul(mI, N), Nat.mul(5n, qc)), +f4I: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, q), C1)), +f4S: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(16n, q), C1)), +f4C: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, qc), C2)), +f9: T.Le(Nat.add(Nat.mul(1n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(79n, D), C1))), top), +f9C: T.Le(Nat.add(Nat.mul(0n, qc), Nat.add(Nat.mul(8n, qc), Nat.add(Nat.mul(79n, D), C2))), top), +fq: T.Le(Nat.mul(2n, q), Nat.mul(80n, D)), +fc: T.Le(Nat.mul(1n, qc), Nat.mul(80n, D)), +fV: T.Le(Nat.mul(80n, D), V), +fO: T.Le(mO, 79n), +f: Nat, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +L: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, +b: Li.Pos, +low: U32, +n: Nat, +inv: Inv(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, On.Bt{b, low, n}, L, C, x, y, z, done, 3n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6), +o1: {Nat.is_eq(n, 60n) == False{} : Bool}, +o2: {u3 == 1n : Nat}, +so: M.Yes(Li.some(b)), sg: Sigma<&2, &2, Nat, v => M.Both(Ta.K(rsO, b, low, v), T.Le(Nat.add(v, u0), Nat.add(r, u3)))>) -> Res(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 3n, On.work(On.Mx{a, s, c, p, tn}, S, On.Bt{b, low, n}, L, C, x, y, z, done, todo, sold))):
  (+v, kg) = sg
  (+k, +g) = kg
  wet_3.at(Li.at_end(b, On.slow()), tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, mI, mS, mO, okI, okS, okO, iI, iS, iO, jI, jS, jO, fD, fE0, fE1, fE2, f5I, f5S, f5C, f4I, f4S, f4C, f9, f9C, fq, fc, fV, fO, f, a, s, c, p, tn, S, L, C, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, b, low, n, inv, o1, o2, so, {==}, v, k, (%o2 : T.Le(Nat.add(v, u0), Nat.add(r, _)); g))

def wet_3.go(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +mI: Nat, +mS: Nat, +mO: Nat, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), mI, True{})), +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fD: T.Le(N, D), +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, q)), +fE2: T.Le(E2, Nat.mul(5n, qc)), +f5I: T.Le(Nat.mul(mI, N), Nat.mul(5n, q)), +f5S: T.Le(Nat.mul(mS, N), Nat.mul(5n, q)), +f5C: T.Le(Nat.mul(mI, N), Nat.mul(5n, qc)), +f4I: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, q), C1)), +f4S: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(16n, q), C1)), +f4C: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, qc), C2)), +f9: T.Le(Nat.add(Nat.mul(1n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(79n, D), C1))), top), +f9C: T.Le(Nat.add(Nat.mul(0n, qc), Nat.add(Nat.mul(8n, qc), Nat.add(Nat.mul(79n, D), C2))), top), +fq: T.Le(Nat.mul(2n, q), Nat.mul(80n, D)), +fc: T.Le(Nat.mul(1n, qc), Nat.mul(80n, D)), +fV: T.Le(Nat.mul(80n, D), V), +fO: T.Le(mO, 79n), +f: Nat, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +L: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, +b: Li.Pos, +low: U32, +n: Nat, +inv: Inv(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, On.Bt{b, low, n}, L, C, x, y, z, done, 3n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6), own: M.Both({Nat.is_eq(n, 60n) == False{} : Bool}, {u3 == 1n : Nat}), +so: M.Yes(Li.some(b)), op: M.Both({n == 0n : Nat}, Sigma<&2, &2, Nat, v => M.Both(Ta.K(rsO, b, low, v), T.Le(Nat.add(v, u0), Nat.add(r, u3)))>)) -> Res(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 3n, On.work(On.Mx{a, s, c, p, tn}, S, On.Bt{b, low, n}, L, C, x, y, z, done, todo, sold))):
  (+o1, +o2) = own
  (z0, sg) = op
  wet_3.go2(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, mI, mS, mO, okI, okS, okO, iI, iS, iO, jI, jS, jO, fD, fE0, fE1, fE2, f5I, f5S, f5C, f4I, f4S, f4C, f9, f9C, fq, fc, fV, fO, f, a, s, c, p, tn, S, L, C, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, b, low, n, inv, o1, o2, so, sg)

def wet_3(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +mI: Nat, +mS: Nat, +mO: Nat, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), mI, True{})), +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fD: T.Le(N, D), +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, q)), +fE2: T.Le(E2, Nat.mul(5n, qc)), +f5I: T.Le(Nat.mul(mI, N), Nat.mul(5n, q)), +f5S: T.Le(Nat.mul(mS, N), Nat.mul(5n, q)), +f5C: T.Le(Nat.mul(mI, N), Nat.mul(5n, qc)), +f4I: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, q), C1)), +f4S: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(16n, q), C1)), +f4C: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, qc), C2)), +f9: T.Le(Nat.add(Nat.mul(1n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(79n, D), C1))), top), +f9C: T.Le(Nat.add(Nat.mul(0n, qc), Nat.add(Nat.mul(8n, qc), Nat.add(Nat.mul(79n, D), C2))), top), +fq: T.Le(Nat.mul(2n, q), Nat.mul(80n, D)), +fc: T.Le(Nat.mul(1n, qc), Nat.mul(80n, D)), +fV: T.Le(Nat.mul(80n, D), V), +fO: T.Le(mO, 79n), +f: Nat, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +L: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, +b: Li.Pos, +low: U32, +n: Nat, +inv: Inv(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, On.Bt{b, low, n}, L, C, x, y, z, done, 3n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6), +so: M.Yes(Li.some(b))) -> Res(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 3n, On.work(On.Mx{a, s, c, p, tn}, S, On.Bt{b, low, n}, L, C, x, y, z, done, todo, sold))):
  wet_3.go(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, mI, mS, mO, okI, okS, okO, iI, iS, iO, jI, jS, jO, fD, fE0, fE1, fE2, f5I, f5S, f5C, f4I, f4S, f4C, f9, f9C, fq, fc, fV, fO, f, a, s, c, p, tn, S, L, C, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, b, low, n, inv, Or.seat_own(3n, done, todo, n, u3, seat_of_3(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, On.Bt{b, low, n}, L, C, x, y, z, done, 3n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, inv), {==}), so,
    out_open(b, low, n, rsO, r, u0, u3, so, out_of(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, On.Bt{b, low, n}, L, C, x, y, z, done, 3n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, inv)))

def vis_3(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +mI: Nat, +mS: Nat, +mO: Nat, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), mI, True{})), +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fD: T.Le(N, D), +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, q)), +fE2: T.Le(E2, Nat.mul(5n, qc)), +f5I: T.Le(Nat.mul(mI, N), Nat.mul(5n, q)), +f5S: T.Le(Nat.mul(mS, N), Nat.mul(5n, q)), +f5C: T.Le(Nat.mul(mI, N), Nat.mul(5n, qc)), +f4I: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, q), C1)), +f4S: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(16n, q), C1)), +f4C: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, qc), C2)), +f9: T.Le(Nat.add(Nat.mul(1n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(79n, D), C1))), top), +f9C: T.Le(Nat.add(Nat.mul(0n, qc), Nat.add(Nat.mul(8n, qc), Nat.add(Nat.mul(79n, D), C2))), top), +fq: T.Le(Nat.mul(2n, q), Nat.mul(80n, D)), +fc: T.Le(Nat.mul(1n, qc), Nat.mul(80n, D)), +fV: T.Le(Nat.mul(80n, D), V), +fO: T.Le(mO, 79n), +f: Nat, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, O: On.Bt, +L: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, +inv: Inv(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, O, L, C, x, y, z, done, 3n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6)) -> Res(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 3n, On.work(On.Mx{a, s, c, p, tn}, S, O, L, C, x, y, z, done, todo, sold))):
  match O:
    case On.Bt{Li.P0{}, +low, +n}:
      dry_3(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, mI, mS, mO, okI, okS, okO, iI, iS, iO, jI, jS, jO, fD, fE0, fE1, fE2, f5I, f5S, f5C, f4I, f4S, f4C, f9, f9C, fq, fc, fV, fO, f, a, s, c, p, tn, S, L, C, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, low, n, inv)
    case On.Bt{Li.P1{+h0}, +low, +n}:
      wet_3(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, mI, mS, mO, okI, okS, okO, iI, iS, iO, jI, jS, jO, fD, fE0, fE1, fE2, f5I, f5S, f5C, f4I, f4S, f4C, f9, f9C, fq, fc, fV, fO, f, a, s, c, p, tn, S, L, C, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, Li.P1{h0}, low, n, inv, {==})
    case On.Bt{Li.P2{+h0, +h1}, +low, +n}:
      wet_3(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, mI, mS, mO, okI, okS, okO, iI, iS, iO, jI, jS, jO, fD, fE0, fE1, fE2, f5I, f5S, f5C, f4I, f4S, f4C, f9, f9C, fq, fc, fV, fO, f, a, s, c, p, tn, S, L, C, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, Li.P2{h0, h1}, low, n, inv, {==})
    case On.Bt{Li.P3{+h0, +h1, +h2}, +low, +n}:
      wet_3(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, mI, mS, mO, okI, okS, okO, iI, iS, iO, jI, jS, jO, fD, fE0, fE1, fE2, f5I, f5S, f5C, f4I, f4S, f4C, f9, f9C, fq, fc, fV, fO, f, a, s, c, p, tn, S, L, C, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, Li.P3{h0, h1, h2}, low, n, inv, {==})

# ---- The mixer ----

def works_b(x: On.Bt, +rs: +List<Ta.Page>, +N: Nat, +q: Nat, +C: Nat, +E: Nat, +R: Nat, +lag: Nat, +a: Nat, +u: Nat, +D: Nat, +old: Nat, +old_a: Nat, i: In_b(x, rs, N, q, C, E, old, lag, old_a, u), +g: T.Le(Nat.add(Nat.mul(old_a, q), old), Nat.add(D, Nat.add(Nat.mul(a, q), R)))) -> In_b(x, rs, N, q, C, E, R, Nat.sub(lag, D), a, u):
  match x:
    case On.Bt{+b, +low, +n}:
      In.in_work(rs, N, q, C, E, R, lag, a, u, b, low, n, D, old, old_a, i, g)

def idle_b(x: On.Bt, +rs: +List<Ta.Page>, +N: Nat, +q: Nat, +C: Nat, +E: Nat, +R: Nat, +lag: Nat, +a: Nat, +u: Nat, i: In_b(x, rs, N, q, C, E, R, lag, a, u), +e: T.Le(E, Nat.mul(5n, q)), +few: Nat, +top: Nat, +most: Nat, +ha: T.Le(a, few), +hr: T.Le(R, most),
  +h: T.Le(Nat.add(Nat.mul(few, q), Nat.add(Nat.mul(8n, q), Nat.add(most, C))), top)) -> T.Le(lag, top):
  match x:
    case On.Bt{+b, +low, +n}:
      In.in_idle(rs, N, q, C, E, R, lag, a, u, b, low, n, i, e, few, top, most, ha, hr, h)

def step_on(r: Nat, +a: Nat, +q: Nat, +D: Nat) -> T.Le(Nat.add(Nat.mul(a, q), Nat.mul(r, D)), Nat.add(D, Nat.add(Nat.mul(a, q), Nat.mul(A.pred(r), D)))):
  match r:
    case 0n:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{0n}, T.K{0n}}}}, [], [Nat.mul(a, q), D], Unit{}, {==})
    case 1n++k:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{1n}, T.Plus{T.V{0n}, T.V{2n}}}}, [], [Nat.mul(a, q), D, Nat.mul(k, D)], Unit{}, {==})

# A craft pays with k items of worth q what its 79 steps to come are worth.
def pay(+a: Nat, +k: Nat, +q: Nat, +D: Nat, +h: T.Le(k, a), +g: T.Le(Nat.mul(k, q), Nat.mul(80n, D))) -> T.Le(Nat.add(Nat.mul(a, q), Nat.mul(0n, D)), Nat.add(D, Nat.add(Nat.mul(Nat.sub(a, k), q), Nat.mul(79n, D)))):
  +e = {(%A.add_mul(k, Nat.sub(a, k), q) : T.Le(Nat.mul(a, q), _); A.mul_le_mul_r(a, Nat.add(k, Nat.sub(a, k)), q, A.le_of_eq(a, Nat.add(k, Nat.sub(a, k)), Su.sub_yes(a, k, h)))) : T.Le(Nat.mul(a, q), Nat.add(Nat.mul(k, q), Nat.mul(Nat.sub(a, k), q)))}
  T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Times{79n, T.V{1n}}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{3n}, T.V{2n}}}, T.Claim{T.V{3n}, T.Times{80n, T.V{1n}}}], [Nat.mul(a, q), D, Nat.mul(Nat.sub(a, k), q), Nat.mul(k, q)], (e, (g, Unit{})), {==})

def pred_up(r: Nat) -> T.Le(r, 1n+A.pred(r)):
  match r:
    case 0n:
      {==}
    case 1n++k:
      A.le_refl(k)

def less_top(+lag: Nat, +D: Nat, +N: Nat, +top: Nat, +h: T.Le(lag, Nat.add(top, N)), +g: T.Le(N, D)) -> T.Le(Nat.sub(lag, D), top):
  Su.down(lag, D, top, T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{3n}}}, T.Claim{T.V{3n}, T.V{1n}}], [lag, D, top, N], (h, (g, Unit{})), {==}))

def fewer_step(+rs: +List<Ta.Page>, +b: Li.Pos, +low: U32, +r: Nat, +u3: Nat, +z: Nat, +h: T.Le(r, 1n+z), o: Sigma<&2, &2, Nat, v => M.Both(Ta.K(rs, b, low, v), T.Le(Nat.add(v, 1n), Nat.add(r, u3)))>) -> Sigma<&2, &2, Nat, v => M.Both(Ta.K(rs, b, low, v), T.Le(Nat.add(v, 0n), Nat.add(z, u3)))>:
  (+v, kg) = o
  (k, +g) = kg
  (v, (k, T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.V{3n}, T.V{2n}}}, T.Claim{T.V{3n}, T.Plus{T.K{1n}, T.V{1n}}}], [v, z, u3, r], (g, (h, Unit{})), {==})))

def fewer_pair(b: Li.Pos, +low: U32, +n: Nat, +rs: +List<Ta.Page>, +r: Nat, +u3: Nat, o: M.Both({n == 0n : Nat}, Sigma<&2, &2, Nat, v => M.Both(Ta.K(rs, b, low, v), T.Le(Nat.add(v, 0n), Nat.add(r, u3)))>), +so: M.Yes(Li.some(b))) -> Out(On.Bt{b, low, n}, rs, r, 0n, u3):
  match b:
    case Li.P0{}:
      Empty.absurd(Out(On.Bt{Li.P0{}, low, n}, rs, r, 0n, u3), M.clash(so))
    case Li.P1{h0}:
      o
    case Li.P2{h0, h1}:
      o
    case Li.P3{h0, h1, h2}:
      o

def fewer_at(+b: Li.Pos, +low: U32, +n: Nat, +rs: +List<Ta.Page>, +r: Nat, +u3: Nat, +z: Nat, +h: T.Le(r, 1n+z), +so: M.Yes(Li.some(b)), o: M.Both({n == 0n : Nat}, Sigma<&2, &2, Nat, v => M.Both(Ta.K(rs, b, low, v), T.Le(Nat.add(v, 1n), Nat.add(r, u3)))>)) -> Out(On.Bt{b, low, n}, rs, z, 0n, u3):
  (e, sg) = o
  fewer_pair(b, low, n, rs, z, u3, (e, fewer_step(rs, b, low, r, u3, z, h, sg)), so)

def out_done(x: On.Bt, +rs: +List<Ta.Page>, +r: Nat, +u3: Nat, o: Out(x, rs, r, 1n, u3), +z: Nat, +h: T.Le(r, 1n+z)) -> Out(x, rs, z, 0n, u3):
  match x:
    case On.Bt{Li.P0{}, +low, +n}:
      o
    case On.Bt{Li.P1{+h0}, +low, +n}:
      fewer_at(Li.P1{h0}, low, n, rs, r, u3, z, h, {==}, o)
    case On.Bt{Li.P2{+h0, +h1}, +low, +n}:
      fewer_at(Li.P2{h0, h1}, low, n, rs, r, u3, z, h, {==}, o)
    case On.Bt{Li.P3{+h0, +h1, +h2}, +low, +n}:
      fewer_at(Li.P3{h0, h1, h2}, low, n, rs, r, u3, z, h, {==}, o)

def flat(+u0: Nat, +N: Nat, +lag: Nat, +top: Nat, +h: T.Le(lag, top)) -> T.Le(lag, Nat.add(top, Nat.mul(0n, N))):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.K{0n}}}, [T.Claim{T.V{0n}, T.V{1n}}], [lag, top], (h, Unit{}), {==})

def did_none(wk: Nat, +p: U32, +p0: U32, +tm: M.Timing, d: Did(1n, wk, p, p0, tm)) -> Did(0n, wk, p, p0, tm):
  (+z, +e) = d
  %Equal.sym(Nat, wk, 0n, z) : Did(0n, _, p, p0, tm)
  Unit{}

def did_step(+wk: Nat, +p: U32, +p0: U32, +tm: M.Timing, d: Did(1n, wk, p, p0, tm)) -> Did(0n, 1n, wind(tm, Be.after(tm, p)), p0, tm):
  (+z, +e) = d
  ({==}, (%Equal.sym(U32, p, p0, e) : {wind(tm, Be.after(tm, _)) == wind(tm, Be.after(tm, p0)) : U32}; {==}))

def did_more(+wk: Nat, +p: U32, +p0: U32, +tm: M.Timing, d: Did(1n, wk, p, p0, tm), +lag0: Nat, +lag: Nat, +D: Nat, +h: T.Le(lag0, Nat.add(lag, Nat.mul(wk, D)))) -> T.Le(lag0, Nat.add(Nat.sub(lag, D), Nat.mul(1n, D))):
  (+z, +e) = d
  +g = {(%z : T.Le(lag0, Nat.add(lag, Nat.mul(_, D))); h) : T.Le(lag0, Nat.add(lag, 0n))}
  +k = {Su.up(lag, D) : T.Le(lag, Nat.add(Nat.sub(lag, D), D))}
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.K{0n}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{3n}, T.K{0n}}}, T.Claim{T.V{3n}, T.Plus{T.V{1n}, T.V{2n}}}], [lag0, Nat.sub(lag, D), D, lag], (g, (k, Unit{})), {==})

def wind_yes(+tm: M.Timing, +x: U32, +h: {U32.is_lt(x, Be.full(tm)) == True{} : Bool}) -> {wind(tm, x) == M.lower(x, Be.whole()) : U32}:
  %Equal.sym(Bool, U32.is_lt(x, Be.full(tm)), True{}, h) : {M.lower(M.pick(_, x, (x - Be.full(tm) : U32)), Be.whole()) == M.lower(x, Be.whole()) : U32}
  {==}

def wind_no(+tm: M.Timing, +x: U32, +h: {U32.is_lt(x, Be.full(tm)) == False{} : Bool}) -> {wind(tm, x) == M.lower((x - Be.full(tm) : U32), Be.whole()) : U32}:
  %Equal.sym(Bool, U32.is_lt(x, Be.full(tm)), False{}, h) : {M.lower(M.pick(_, x, (x - Be.full(tm) : U32)), Be.whole()) == M.lower((x - Be.full(tm) : U32), Be.whole()) : U32}
  {==}

def sell_step(tm: M.Timing, +lagS: Nat, r: Nat, +D: Nat, +lag: Nat, +n: Nat, +V: Nat, +h: Be.Real(tm, r), +s: Sell(tm, lagS, r, D, lag, n, V)) -> Sell(tm, lagS, A.pred(r), D, Nat.sub(lag, D), n, V):
  match tm r:
    case M.Nominal{} 0n:
      Empty.absurd(Sell(M.Nominal{}, lagS, 0n, D, Nat.sub(lag, D), n, V), M.clash(h))
    case M.Nominal{} 1n++k:
      +e = {Su.up(lag, D) : T.Le(lag, Nat.add(Nat.sub(lag, D), D))}
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Times{79n, T.V{4n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{4n}, T.V{1n}}}, T.Plus{T.V{5n}, T.Plus{T.V{3n}, T.Times{79n, T.V{4n}}}}}, T.Claim{T.V{5n}, T.Plus{T.V{2n}, T.V{4n}}}], [lagS, Nat.mul(k, D), Nat.sub(lag, D), Nat.mul(n, V), D, lag], (s, (e, Unit{})), {==})
    case M.Float{} r:
      Unit{}

def sell_over(tm: M.Timing, +lagS: Nat, +D: Nat, +lag: Nat, +V: Nat, +h: T.Le(Nat.mul(80n, D), V), +s: Sell(tm, lagS, 0n, D, lag, 0n, V)) -> Sell(tm, lagS, 79n, D, Nat.sub(lag, D), 1n, V):
  match tm:
    case M.Nominal{}:
      +e = {Su.up(lag, D) : T.Le(lag, Nat.add(Nat.sub(lag, D), D))}
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{79n, T.V{1n}}}, T.Plus{T.V{2n}, T.Plus{T.Plus{T.V{3n}, T.K{0n}}, T.Times{79n, T.V{1n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{4n}, T.Plus{T.K{0n}, T.Times{79n, T.V{1n}}}}}, T.Claim{T.V{4n}, T.Plus{T.V{2n}, T.V{1n}}}, T.Claim{T.Times{80n, T.V{1n}}, T.V{3n}}], [lagS, D, Nat.sub(lag, D), V, lag], (s, (e, (h, Unit{}))), {==})
    case M.Float{}:
      Unit{}

def ready_is(+late: Bool, +t: B.Tick, +a: Nat, +s: Nat, +c: Nat, +cp: Bool, +ca: Bool, +cs: Bool, +cc: Bool, +ep: {power(late, t) == cp : Bool}, +ea: {Nat.is_le(2n, a) == ca : Bool}, +es: {Nat.is_le(2n, s) == cs : Bool}, +ec: {Nat.is_le(1n, c) == cc : Bool}) ->
    {Se.ready(late, t, a, s, c) == ((cp && True{}) && (ca && (cs && (cc && True{})))) : Bool}:
  %Equal.sym(Bool, power(late, t), cp, ep) : {((_ && True{}) && (Nat.is_le(2n, a) && (Nat.is_le(2n, s) && (Nat.is_le(1n, c) && True{})))) == ((cp && True{}) && (ca && (cs && (cc && True{})))) : Bool}
  %Equal.sym(Bool, Nat.is_le(2n, a), ca, ea) : {((cp && True{}) && (_ && (Nat.is_le(2n, s) && (Nat.is_le(1n, c) && True{})))) == ((cp && True{}) && (ca && (cs && (cc && True{})))) : Bool}
  %Equal.sym(Bool, Nat.is_le(2n, s), cs, es) : {((cp && True{}) && (ca && (_ && (Nat.is_le(1n, c) && True{})))) == ((cp && True{}) && (ca && (cs && (cc && True{})))) : Bool}
  %Equal.sym(Bool, Nat.is_le(1n, c), cc, ec) : {((cp && True{}) && (ca && (cs && (_ && True{})))) == ((cp && True{}) && (ca && (cs && (cc && True{})))) : Bool}
  {==}

def few(+k: Nat, +a: Nat, +h: {Nat.is_le(1n+k, a) == False{} : Bool}) -> T.Le(a, k):
  A.succ_le_of_lt(a, 1n+k, A.lt_of_le_false(1n+k, a, h))

def cold_of(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +L: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, inv: Inv(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, a, s, c, p, tn, S, O, L, C, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6)) -> Cold(power(late, t), lag, top):
  (vo, r0) = inv
  (vl, r1) = r0
  (vs, r2) = r1
  (vc, r3) = r2
  (vk, r4) = r3
  (vu, r5) = r4
  (vw, r6) = r5
  (vh, r7) = r6
  (ve, r8) = r7
  (vm, r9) = r8
  (vn, vd) = r9
  vh

# It stands still in this tick.
def mix_idle(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +mI: Nat, +mS: Nat, +mO: Nat, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), mI, True{})), +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fD: T.Le(N, D), +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, q)), +fE2: T.Le(E2, Nat.mul(5n, qc)), +f5I: T.Le(Nat.mul(mI, N), Nat.mul(5n, q)), +f5S: T.Le(Nat.mul(mS, N), Nat.mul(5n, q)), +f5C: T.Le(Nat.mul(mI, N), Nat.mul(5n, qc)), +f4I: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, q), C1)), +f4S: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(16n, q), C1)), +f4C: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, qc), C2)), +f9: T.Le(Nat.add(Nat.mul(1n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(79n, D), C1))), top), +f9C: T.Le(Nat.add(Nat.mul(0n, qc), Nat.add(Nat.mul(8n, qc), Nat.add(Nat.mul(79n, D), C2))), top), +fq: T.Le(Nat.mul(2n, q), Nat.mul(80n, D)), +fc: T.Le(Nat.mul(1n, qc), Nat.mul(80n, D)), +fV: T.Le(Nat.mul(80n, D), V), +fO: T.Le(mO, 79n), +f: Nat, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +L: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, inv: Inv(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, O, L, C, x, y, z, done, 0n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6), +o2: {u0 == 1n : Nat}, +rd: {Se.ready(late, t, a, s, c) == False{} : Bool}, +lw: T.Le(lag, top)) -> Res(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 0n, On.work(On.Mx{a, s, c, p, tn}, S, O, L, C, x, y, z, done, todo, sold))):
  (vo, r0) = inv
  (vl, r1) = r0
  (vs, r2) = r1
  (vc, r3) = r2
  (vk, r4) = r3
  (vu, r5) = r4
  (vw, r6) = r5
  (vh, r7) = r6
  (ve, r8) = r7
  (vm, r9) = r8
  (vn, vd) = r9
  (St{a, s, c, p, tn, S, O, L, C, x, y, z, 0n <> done, todo, sold, r, lag, lagS, wk, 0n, u1, u3, u5, u6}, (Se.mix_rest(tm, late, codes, t, a, s, c, p, tn, S, O, L, C, x, y, z, done, todo, sold, rd),
    (Or.ord_go(0n, f, done, todo, u0, u1, u3, u5, u6, 0n, u1, u3, u5, u6, Or.awake(nap(S)), Or.awake(nap(O)), Or.awake(nap(L)), Or.awake(nap(C)), naps(S, O, L, C, x, y, z), Or.slept(nap(O)), vo, o2, {==}, {==}, {==}, {==}, {==}), (vl, (vs, (vc, (vk, (out_done(O, rsO, r, u3, (%o2 : Out(O, rsO, r, _, u3); vu), r, A.le_succ(r)), (flat(u0, N, lag, top, lw), (vh, (ve, (vm, (vn, did_none(wk, p, p0, tm, (%o2 : Did(_, wk, p, p0, tm); vd)))))))))))))))

def did_of(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +L: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, inv: Inv(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, a, s, c, p, tn, S, O, L, C, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6)) -> Did(u0, wk, p, p0, tm):
  (vo, r0) = inv
  (vl, r1) = r0
  (vs, r2) = r1
  (vc, r3) = r2
  (vk, r4) = r3
  (vu, r5) = r4
  (vw, r6) = r5
  (vh, r7) = r6
  (ve, r8) = r7
  (vm, r9) = r8
  (vn, vd) = r9
  vd

# It works and the craft goes on.
def mix_step(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +mI: Nat, +mS: Nat, +mO: Nat, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), mI, True{})), +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fD: T.Le(N, D), +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, q)), +fE2: T.Le(E2, Nat.mul(5n, qc)), +f5I: T.Le(Nat.mul(mI, N), Nat.mul(5n, q)), +f5S: T.Le(Nat.mul(mS, N), Nat.mul(5n, q)), +f5C: T.Le(Nat.mul(mI, N), Nat.mul(5n, qc)), +f4I: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, q), C1)), +f4S: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(16n, q), C1)), +f4C: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, qc), C2)), +f9: T.Le(Nat.add(Nat.mul(1n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(79n, D), C1))), top), +f9C: T.Le(Nat.add(Nat.mul(0n, qc), Nat.add(Nat.mul(8n, qc), Nat.add(Nat.mul(79n, D), C2))), top), +fq: T.Le(Nat.mul(2n, q), Nat.mul(80n, D)), +fc: T.Le(Nat.mul(1n, qc), Nat.mul(80n, D)), +fV: T.Le(Nat.mul(80n, D), V), +fO: T.Le(mO, 79n), +f: Nat, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +L: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, inv: Inv(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, O, L, C, x, y, z, done, 0n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6), +o2: {u0 == 1n : Nat}, +rd: {Se.ready(late, t, a, s, c) == True{} : Bool}, +ep: {power(late, t) == True{} : Bool}, +el: {U32.is_lt(Be.after(tm, p), Be.full(tm)) == True{} : Bool}, bt: M.Both(Be.Real(tm, r), Be.Left(tm, A.pred(r), M.lower(Be.after(tm, p), Be.whole()))), +tt: T.Le(lag, Nat.add(top, N)), +dd: Did(1n, wk, p, p0, tm)) -> Res(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 0n, On.work(On.Mx{a, s, c, p, tn}, S, O, L, C, x, y, z, done, todo, sold))):
  (vo, r0) = inv
  (vl, r1) = r0
  (vs, r2) = r1
  (vc, r3) = r2
  (vk, r4) = r3
  (vu, r5) = r4
  (vw, r6) = r5
  (vh, r7) = r6
  (ve, r8) = r7
  (vm, r9) = r8
  (vn, vd) = r9
  (br, bl) = bt
  (St{a, s, c, M.lower(Be.after(tm, p), Be.whole()), tn, S, O, L, C, x, y, z, 0n <> done, todo, sold, A.pred(r), Nat.sub(lag, D), lagS, 1n, 0n, u1, u3, u5, u6}, (Se.mix_on(tm, late, codes, t, a, s, c, p, tn, S, O, L, C, x, y, z, done, todo, sold, rd, el),
    (Or.ord_go(0n, f, done, todo, u0, u1, u3, u5, u6, 0n, u1, u3, u5, u6, Or.awake(nap(S)), Or.awake(nap(O)), Or.awake(nap(L)), Or.awake(nap(C)), naps(S, O, L, C, x, y, z), Or.slept(nap(O)), vo, o2, {==}, {==}, {==}, {==}, {==}), (works_b(L, rsI, N, q, C1, E0, Nat.mul(A.pred(r), D), lag, a, u5, D, Nat.mul(r, D), a, vl, step_on(r, a, q, D)), (works_b(S, rsS, N, q, C1, E1, Nat.mul(A.pred(r), D), lag, s, u1, D, Nat.mul(r, D), s, vs, step_on(r, s, q, D)), (works_b(C, rsI, N, qc, C2, E2, Nat.mul(A.pred(r), D), lag, c, u6, D, Nat.mul(r, D), c, vc, step_on(r, c, qc, D)), (bl, (out_done(O, rsO, r, u3, (%o2 : Out(O, rsO, r, _, u3); vu), A.pred(r), pred_up(r)), (flat(u0, N, Nat.sub(lag, D), top, less_top(lag, D, N, top, tt, fD)), ((%Equal.sym(Bool, power(late, t), True{}, ep) : Cold(_, Nat.sub(lag, D), top); Unit{}), (sell_step(tm, lagS, r, D, lag, held(O), V, br, ve), (vm, (did_more(wk, p, p0, tm, dd, lag0, lag, D, vn), (%wind_yes(tm, Be.after(tm, p), el) : Did(0n, 1n, _, p0, tm); did_step(wk, p, p0, tm, dd)))))))))))))))

def full_wait(+m: Nat, +u: Nat, +h: T.Le(m, 79n)) -> T.Le(Nat.add(m, 0n), Nat.add(79n, u)):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.K{79n}, T.V{1n}}}, [T.Claim{T.V{0n}, T.K{79n}}], [m, u], (h, Unit{}), {==})

def ones_two(c: Bool) -> {Nat.add(M.ones(Bool.not(c)), M.ones(c)) == 1n : Nat}:
  match c:
    case True{}:
      {==}
    case False{}:
      {==}

# The craft ends: its item goes to the outlet belt, which is empty.
def mix_over(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +mI: Nat, +mS: Nat, +mO: Nat, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), mI, True{})), +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fD: T.Le(N, D), +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, q)), +fE2: T.Le(E2, Nat.mul(5n, qc)), +f5I: T.Le(Nat.mul(mI, N), Nat.mul(5n, q)), +f5S: T.Le(Nat.mul(mS, N), Nat.mul(5n, q)), +f5C: T.Le(Nat.mul(mI, N), Nat.mul(5n, qc)), +f4I: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, q), C1)), +f4S: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(16n, q), C1)), +f4C: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, qc), C2)), +f9: T.Le(Nat.add(Nat.mul(1n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(79n, D), C1))), top), +f9C: T.Le(Nat.add(Nat.mul(0n, qc), Nat.add(Nat.mul(8n, qc), Nat.add(Nat.mul(79n, D), C2))), top), +fq: T.Le(Nat.mul(2n, q), Nat.mul(80n, D)), +fc: T.Le(Nat.mul(1n, qc), Nat.mul(80n, D)), +fV: T.Le(Nat.mul(80n, D), V), +fO: T.Le(mO, 79n), +f: Nat, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +L: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, +n: Nat, inv: Inv(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, On.Bt{Li.P0{}, M.one(), n}, L, C, x, y, z, done, 0n <> todo, sold, 0n, lag, lagS, wk, u0, u1, u3, u5, u6), +o2: {u0 == 1n : Nat}, +ep: {power(late, t) == True{} : Bool}, +el: {U32.is_lt(Be.after(tm, p), Be.full(tm)) == False{} : Bool}, +ha: T.Le(2n, a), +hs: T.Le(2n, s), +hc: T.Le(1n, c), +bl: Be.Left(tm, 79n, M.lower((Be.after(tm, p) - Be.full(tm) : U32), Be.whole())), +tt: T.Le(lag, Nat.add(top, N)), +dd: Did(1n, wk, p, p0, tm), ov: Se.Over(tm, late, codes, t, a, s, c, p, tn, S, n, L, C, x, y, z, done, todo, sold)) -> Res(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 0n, On.work(On.Mx{a, s, c, p, tn}, S, On.Bt{Li.P0{}, M.one(), n}, L, C, x, y, z, done, todo, sold))):
  (vo, r0) = inv
  (vl, r1) = r0
  (vs, r2) = r1
  (vc, r3) = r2
  (vk, r4) = r3
  (vu, r5) = r4
  (vw, r6) = r5
  (vh, r7) = r6
  (ve, r8) = r7
  (vm, r9) = r8
  (vn, vd) = r9
  (+k, +h) = ov
  (St{Nat.sub(a, 2n), Nat.sub(s, 2n), Nat.sub(c, 1n), M.lower((Be.after(tm, p) - Be.full(tm) : U32), Be.whole()), 1n+k, S, On.Bt{Li.P1{0}, M.one(), 0n}, L, C, x, y, z, 0n <> done, M.wake(Nat.is_eq(n, 60n), 3n, todo), sold, 79n, Nat.sub(lag, D), lagS, 1n, 0n, u1, Nat.add(u3, M.ones(Nat.is_eq(n, 60n))), u5, u6}, (h,
    ((%ones_two(Nat.is_eq(n, 60n)) : Or.Ord(f, 0n <> done, M.wake(Nat.is_eq(n, 60n), 3n, todo), 0n, u1, Nat.add(u3, M.ones(Nat.is_eq(n, 60n))), u5, u6, Or.awake(nap(S)), _, Or.awake(nap(L)), Or.awake(nap(C)), naps(S, On.Bt{Li.P1{0}, M.one(), 0n}, L, C, x, y, z), 0n); Or.ord_give(Nat.is_eq(n, 60n), f, done, todo, u0, u1, u3, u5, u6, 0n, Or.awake(nap(S)), Or.awake(nap(On.Bt{Li.P0{}, M.one(), n})), Or.awake(nap(L)), Or.awake(nap(C)), naps(S, On.Bt{Li.P0{}, M.one(), n}, L, C, x, y, z), Or.slept(n), naps(S, On.Bt{Li.P1{0}, M.one(), 0n}, L, C, x, y, z), vo, o2, T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.K{0n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}}}}}, T.Plus{T.V{1n}, T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}}}}}, [], [M.ones(Nat.is_eq(n, 60n)), Or.slept(nap(S)), Or.slept(nap(L)), Or.slept(nap(C)), Or.slept(x), Or.slept(y), Or.slept(z)], Unit{}, {==}), A.le_refl(Or.slept(n)))), (works_b(L, rsI, N, q, C1, E0, Nat.mul(79n, D), lag, Nat.sub(a, 2n), u5, D, Nat.mul(0n, D), a, vl, pay(a, 2n, q, D, ha, fq)), (works_b(S, rsS, N, q, C1, E1, Nat.mul(79n, D), lag, Nat.sub(s, 2n), u1, D, Nat.mul(0n, D), s, vs, pay(s, 2n, q, D, hs, fq)), (works_b(C, rsI, N, qc, C2, E2, Nat.mul(79n, D), lag, Nat.sub(c, 1n), u6, D, Nat.mul(0n, D), c, vc, pay(c, 1n, qc, D, hc, fc)), (bl, (({==}, (mO, (Ta.k_push(rsO, On.slow(), mO, False{}, okO, Li.P0{}, M.one(), 0n, (Ta.Ix{0n, 0n}, (iO, A.le_of_eq(Ta.wait(rsO, Ta.Ix{0n, 0n}), 0n, jO))), {==}), full_wait(mO, Nat.add(u3, M.ones(Nat.is_eq(n, 60n))), fO)))), (flat(u0, N, Nat.sub(lag, D), top, less_top(lag, D, N, top, tt, fD)), ((%Equal.sym(Bool, power(late, t), True{}, ep) : Cold(_, Nat.sub(lag, D), top); Unit{}), (sell_over(tm, lagS, D, lag, V, fV, ve), (vm, (did_more(wk, p, p0, tm, dd, lag0, lag, D, vn), (%wind_no(tm, Be.after(tm, p), el) : Did(0n, 1n, _, p0, tm); did_step(wk, p, p0, tm, dd)))))))))))))))

# The outlet belt can't hold an item when a craft ends.
def jam_no(+rs: +List<Ta.Page>, +b: Li.Pos, +low: U32, +u3: Nat, +mO: Nat, +ok: M.Yes(Ta.pages_fine(rs, rs, On.slow(), mO, False{})), +so: M.Yes(Li.some(b)), +h: T.Le(u3, 1n), o: Sigma<&2, &2, Nat, v => M.Both(Ta.K(rs, b, low, v), T.Le(Nat.add(v, 1n), Nat.add(0n, u3)))>) -> Empty:
  (+v, kg) = o
  (k, +g) = kg
  +w = {Ta.k_shut(rs, On.slow(), mO, False{}, ok, b, low, v, k, waits(b, low, so)) : T.Le(1n, v)}
  M.clash(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.K{0n}, T.V{1n}}}, T.Claim{T.V{1n}, T.K{1n}}, T.Claim{T.K{1n}, T.V{0n}}], [v, u3], (g, (h, (w, Unit{}))), {==}))

def jam_no2(+rs: +List<Ta.Page>, +b: Li.Pos, +low: U32, +n: Nat, +u3: Nat, +mO: Nat, +ok: M.Yes(Ta.pages_fine(rs, rs, On.slow(), mO, False{})), +so: M.Yes(Li.some(b)), +h: T.Le(u3, 1n), o: M.Both({n == 0n : Nat}, Sigma<&2, &2, Nat, v => M.Both(Ta.K(rs, b, low, v), T.Le(Nat.add(v, 1n), Nat.add(0n, u3)))>)) -> Empty:
  (e, sg) = o
  jam_no(rs, b, low, u3, mO, ok, so, h, sg)

def over_0(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +mI: Nat, +mS: Nat, +mO: Nat, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), mI, True{})), +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fD: T.Le(N, D), +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, q)), +fE2: T.Le(E2, Nat.mul(5n, qc)), +f5I: T.Le(Nat.mul(mI, N), Nat.mul(5n, q)), +f5S: T.Le(Nat.mul(mS, N), Nat.mul(5n, q)), +f5C: T.Le(Nat.mul(mI, N), Nat.mul(5n, qc)), +f4I: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, q), C1)), +f4S: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(16n, q), C1)), +f4C: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, qc), C2)), +f9: T.Le(Nat.add(Nat.mul(1n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(79n, D), C1))), top), +f9C: T.Le(Nat.add(Nat.mul(0n, qc), Nat.add(Nat.mul(8n, qc), Nat.add(Nat.mul(79n, D), C2))), top), +fq: T.Le(Nat.mul(2n, q), Nat.mul(80n, D)), +fc: T.Le(Nat.mul(1n, qc), Nat.mul(80n, D)), +fV: T.Le(Nat.mul(80n, D), V), +fO: T.Le(mO, 79n), +f: Nat, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +L: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, +low: U32, +n: Nat, +inv: Inv(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, On.Bt{Li.P0{}, low, n}, L, C, x, y, z, done, 0n <> todo, sold, 0n, lag, lagS, wk, u0, u1, u3, u5, u6), +o2: {u0 == 1n : Nat}, +ep: {power(late, t) == True{} : Bool}, +el: {U32.is_lt(Be.after(tm, p), Be.full(tm)) == False{} : Bool}, +ha: T.Le(2n, a), +hs: T.Le(2n, s), +hc: T.Le(1n, c), +bl: Be.Left(tm, 79n, M.lower((Be.after(tm, p) - Be.full(tm) : U32), Be.whole())), +dd: Did(1n, wk, p, p0, tm), +lo: {M.one() == low : U32}) -> Res(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 0n, On.work(On.Mx{a, s, c, p, tn}, S, On.Bt{Li.P0{}, low, n}, L, C, x, y, z, done, todo, sold))):
  %lo : Res(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 0n, On.work(On.Mx{a, s, c, p, tn}, S, On.Bt{Li.P0{}, _, n}, L, C, x, y, z, done, todo, sold)))
  mix_over(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, mI, mS, mO, okI, okS, okO, iI, iS, iO, jI, jS, jO, fD, fE0, fE1, fE2, f5I, f5S, f5C, f4I, f4S, f4C, f9, f9C, fq, fc, fV, fO, f, a, s, c, p, tn, S, L, C, x, y, z, done, todo, sold, lag, lagS, wk, u0, u1, u3, u5, u6, n, (%Equal.sym(U32, M.one(), low, lo) : Inv(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, On.Bt{Li.P0{}, _, n}, L, C, x, y, z, done, 0n <> todo, sold, 0n, lag, lagS, wk, u0, u1, u3, u5, u6); inv), o2, ep, el, ha, hs, hc, bl, behind(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, On.Bt{Li.P0{}, low, n}, L, C, x, y, z, done, 0n <> todo, sold, 0n, lag, lagS, wk, u0, u1, u3, u5, u6, inv), dd,
    Se.mix_over(tm, late, codes, t, a, s, c, p, tn, S, n, L, C, x, y, z, done, todo, sold, Equal.trans(Bool, Se.ready(late, t, a, s, c), True{}, True{}, ready_is(late, t, a, s, c, True{}, True{}, True{}, True{}, ep, ha, hs, hc), {==}), el))

def low_one(+low: U32, +n: Nat, o: M.Both({low == M.one() : U32}, T.Le(n, 60n))) -> {M.one() == low : U32}:
  (e, g) = o
  Equal.sym(U32, low, M.one(), e)

def three_most(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +L: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, inv: Inv(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, a, s, c, p, tn, S, O, L, C, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6)) -> T.Le(u3, 1n):
  (vo, r0) = inv
  (vl, r1) = r0
  (vs, r2) = r1
  (vc, r3) = r2
  (vk, r4) = r3
  (vu, r5) = r4
  (vw, r6) = r5
  (vh, r7) = r6
  (ve, r8) = r7
  (vm, r9) = r8
  (vn, vd) = r9
  seat_most(Tu.Of{3n}, done, todo, Or.awake(nap(O)), u3, 1n, seat_3(f, done, todo, u0, u1, u3, u5, u6, Or.awake(nap(S)), Or.awake(nap(O)), Or.awake(nap(L)), Or.awake(nap(C)), naps(S, O, L, C, x, y, z), Or.slept(nap(O)), vo), slept_most(Bool.not(Nat.is_eq(nap(O), 60n))))

def over(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +mI: Nat, +mS: Nat, +mO: Nat, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), mI, True{})), +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fD: T.Le(N, D), +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, q)), +fE2: T.Le(E2, Nat.mul(5n, qc)), +f5I: T.Le(Nat.mul(mI, N), Nat.mul(5n, q)), +f5S: T.Le(Nat.mul(mS, N), Nat.mul(5n, q)), +f5C: T.Le(Nat.mul(mI, N), Nat.mul(5n, qc)), +f4I: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, q), C1)), +f4S: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(16n, q), C1)), +f4C: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, qc), C2)), +f9: T.Le(Nat.add(Nat.mul(1n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(79n, D), C1))), top), +f9C: T.Le(Nat.add(Nat.mul(0n, qc), Nat.add(Nat.mul(8n, qc), Nat.add(Nat.mul(79n, D), C2))), top), +fq: T.Le(Nat.mul(2n, q), Nat.mul(80n, D)), +fc: T.Le(Nat.mul(1n, qc), Nat.mul(80n, D)), +fV: T.Le(Nat.mul(80n, D), V), +fO: T.Le(mO, 79n), +f: Nat, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +L: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, O: On.Bt, +inv: Inv(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, O, L, C, x, y, z, done, 0n <> todo, sold, 0n, lag, lagS, wk, u0, u1, u3, u5, u6), +o2: {u0 == 1n : Nat}, +ep: {power(late, t) == True{} : Bool}, +el: {U32.is_lt(Be.after(tm, p), Be.full(tm)) == False{} : Bool}, +ha: T.Le(2n, a), +hs: T.Le(2n, s), +hc: T.Le(1n, c), +bl: Be.Left(tm, 79n, M.lower((Be.after(tm, p) - Be.full(tm) : U32), Be.whole())), +dd: Did(1n, wk, p, p0, tm)) -> Res(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 0n, On.work(On.Mx{a, s, c, p, tn}, S, O, L, C, x, y, z, done, todo, sold))):
  match O:
    case On.Bt{Li.P0{}, +low, +n}:
      over_0(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, mI, mS, mO, okI, okS, okO, iI, iS, iO, jI, jS, jO, fD, fE0, fE1, fE2, f5I, f5S, f5C, f4I, f4S, f4C, f9, f9C, fq, fc, fV, fO, f, a, s, c, p, tn, S, L, C, x, y, z, done, todo, sold, lag, lagS, wk, u0, u1, u3, u5, u6, low, n, inv, o2, ep, el, ha, hs, hc, bl, dd, low_one(low, n, out_of(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, On.Bt{Li.P0{}, low, n}, L, C, x, y, z, done, 0n <> todo, sold, 0n, lag, lagS, wk, u0, u1, u3, u5, u6, inv)))
    case On.Bt{Li.P1{+h0}, +low, +n}:
      Empty.absurd(Res(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 0n, On.work(On.Mx{a, s, c, p, tn}, S, On.Bt{Li.P1{h0}, low, n}, L, C, x, y, z, done, todo, sold))), jam_no2(rsO, Li.P1{h0}, low, n, u3, mO, okO, {==}, three_most(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, On.Bt{Li.P1{h0}, low, n}, L, C, x, y, z, done, 0n <> todo, sold, 0n, lag, lagS, wk, u0, u1, u3, u5, u6, inv), (%o2 : Out(On.Bt{Li.P1{h0}, low, n}, rsO, 0n, _, u3); out_of(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, On.Bt{Li.P1{h0}, low, n}, L, C, x, y, z, done, 0n <> todo, sold, 0n, lag, lagS, wk, u0, u1, u3, u5, u6, inv))))
    case On.Bt{Li.P2{+h0, +h1}, +low, +n}:
      Empty.absurd(Res(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 0n, On.work(On.Mx{a, s, c, p, tn}, S, On.Bt{Li.P2{h0, h1}, low, n}, L, C, x, y, z, done, todo, sold))), jam_no2(rsO, Li.P2{h0, h1}, low, n, u3, mO, okO, {==}, three_most(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, On.Bt{Li.P2{h0, h1}, low, n}, L, C, x, y, z, done, 0n <> todo, sold, 0n, lag, lagS, wk, u0, u1, u3, u5, u6, inv), (%o2 : Out(On.Bt{Li.P2{h0, h1}, low, n}, rsO, 0n, _, u3); out_of(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, On.Bt{Li.P2{h0, h1}, low, n}, L, C, x, y, z, done, 0n <> todo, sold, 0n, lag, lagS, wk, u0, u1, u3, u5, u6, inv))))
    case On.Bt{Li.P3{+h0, +h1, +h2}, +low, +n}:
      Empty.absurd(Res(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 0n, On.work(On.Mx{a, s, c, p, tn}, S, On.Bt{Li.P3{h0, h1, h2}, low, n}, L, C, x, y, z, done, todo, sold))), jam_no2(rsO, Li.P3{h0, h1, h2}, low, n, u3, mO, okO, {==}, three_most(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, On.Bt{Li.P3{h0, h1, h2}, low, n}, L, C, x, y, z, done, 0n <> todo, sold, 0n, lag, lagS, wk, u0, u1, u3, u5, u6, inv), (%o2 : Out(On.Bt{Li.P3{h0, h1, h2}, low, n}, rsO, 0n, _, u3); out_of(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, On.Bt{Li.P3{h0, h1, h2}, low, n}, L, C, x, y, z, done, 0n <> todo, sold, 0n, lag, lagS, wk, u0, u1, u3, u5, u6, inv))))

def over_r(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +mI: Nat, +mS: Nat, +mO: Nat, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), mI, True{})), +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fD: T.Le(N, D), +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, q)), +fE2: T.Le(E2, Nat.mul(5n, qc)), +f5I: T.Le(Nat.mul(mI, N), Nat.mul(5n, q)), +f5S: T.Le(Nat.mul(mS, N), Nat.mul(5n, q)), +f5C: T.Le(Nat.mul(mI, N), Nat.mul(5n, qc)), +f4I: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, q), C1)), +f4S: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(16n, q), C1)), +f4C: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, qc), C2)), +f9: T.Le(Nat.add(Nat.mul(1n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(79n, D), C1))), top), +f9C: T.Le(Nat.add(Nat.mul(0n, qc), Nat.add(Nat.mul(8n, qc), Nat.add(Nat.mul(79n, D), C2))), top), +fq: T.Le(Nat.mul(2n, q), Nat.mul(80n, D)), +fc: T.Le(Nat.mul(1n, qc), Nat.mul(80n, D)), +fV: T.Le(Nat.mul(80n, D), V), +fO: T.Le(mO, 79n), +f: Nat, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +L: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, +inv: Inv(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, O, L, C, x, y, z, done, 0n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6), +o2: {u0 == 1n : Nat}, +ep: {power(late, t) == True{} : Bool}, +el: {U32.is_lt(Be.after(tm, p), Be.full(tm)) == False{} : Bool}, +ha: T.Le(2n, a), +hs: T.Le(2n, s), +hc: T.Le(1n, c), bb: M.Both({r == 0n : Nat}, Be.Left(tm, 79n, M.lower((Be.after(tm, p) - Be.full(tm) : U32), Be.whole()))), +dd: Did(1n, wk, p, p0, tm)) -> Res(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 0n, On.work(On.Mx{a, s, c, p, tn}, S, O, L, C, x, y, z, done, todo, sold))):
  (+re, bl) = bb
  over(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, mI, mS, mO, okI, okS, okO, iI, iS, iO, jI, jS, jO, fD, fE0, fE1, fE2, f5I, f5S, f5C, f4I, f4S, f4C, f9, f9C, fq, fc, fV, fO, f, a, s, c, p, tn, S, L, C, x, y, z, done, todo, sold, lag, lagS, wk, u0, u1, u3, u5, u6, O, (%re : Inv(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, O, L, C, x, y, z, done, 0n <> todo, sold, _, lag, lagS, wk, u0, u1, u3, u5, u6); inv), o2, ep, el, ha, hs, hc, bl, dd)

def works(cl: Bool, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +mI: Nat, +mS: Nat, +mO: Nat, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), mI, True{})), +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fD: T.Le(N, D), +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, q)), +fE2: T.Le(E2, Nat.mul(5n, qc)), +f5I: T.Le(Nat.mul(mI, N), Nat.mul(5n, q)), +f5S: T.Le(Nat.mul(mS, N), Nat.mul(5n, q)), +f5C: T.Le(Nat.mul(mI, N), Nat.mul(5n, qc)), +f4I: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, q), C1)), +f4S: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(16n, q), C1)), +f4C: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, qc), C2)), +f9: T.Le(Nat.add(Nat.mul(1n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(79n, D), C1))), top), +f9C: T.Le(Nat.add(Nat.mul(0n, qc), Nat.add(Nat.mul(8n, qc), Nat.add(Nat.mul(79n, D), C2))), top), +fq: T.Le(Nat.mul(2n, q), Nat.mul(80n, D)), +fc: T.Le(Nat.mul(1n, qc), Nat.mul(80n, D)), +fV: T.Le(Nat.mul(80n, D), V), +fO: T.Le(mO, 79n), +f: Nat, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +L: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, +inv: Inv(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, O, L, C, x, y, z, done, 0n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6), +o2: {u0 == 1n : Nat}, +dd: Did(1n, wk, p, p0, tm), +ep: {power(late, t) == True{} : Bool}, +ha: T.Le(2n, a), +hs: T.Le(2n, s), +hc: T.Le(1n, c), +el: {U32.is_lt(Be.after(tm, p), Be.full(tm)) == cl : Bool}) -> Res(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 0n, On.work(On.Mx{a, s, c, p, tn}, S, O, L, C, x, y, z, done, todo, sold))):
  match cl:
    case True{}:
      mix_step(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, mI, mS, mO, okI, okS, okO, iI, iS, iO, jI, jS, jO, fD, fE0, fE1, fE2, f5I, f5S, f5C, f4I, f4S, f4C, f9, f9C, fq, fc, fV, fO, f, a, s, c, p, tn, S, O, L, C, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, inv, o2, Equal.trans(Bool, Se.ready(late, t, a, s, c), True{}, True{}, ready_is(late, t, a, s, c, True{}, True{}, True{}, True{}, ep, ha, hs, hc), {==}), ep, el, Be.beat_on(tm, r, p, left_of(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, O, L, C, x, y, z, done, 0n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, inv), el), behind(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, O, L, C, x, y, z, done, 0n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, inv), dd)
    case False{}:
      over_r(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, mI, mS, mO, okI, okS, okO, iI, iS, iO, jI, jS, jO, fD, fE0, fE1, fE2, f5I, f5S, f5C, f4I, f4S, f4C, f9, f9C, fq, fc, fV, fO, f, a, s, c, p, tn, S, O, L, C, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, inv, o2, ep, el, ha, hs, hc, Be.beat_over(tm, r, p, left_of(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, O, L, C, x, y, z, done, 0n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, inv), el), dd)

def choose(cp: Bool, ca: Bool, cs: Bool, cc: Bool, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +mI: Nat, +mS: Nat, +mO: Nat, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), mI, True{})), +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fD: T.Le(N, D), +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, q)), +fE2: T.Le(E2, Nat.mul(5n, qc)), +f5I: T.Le(Nat.mul(mI, N), Nat.mul(5n, q)), +f5S: T.Le(Nat.mul(mS, N), Nat.mul(5n, q)), +f5C: T.Le(Nat.mul(mI, N), Nat.mul(5n, qc)), +f4I: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, q), C1)), +f4S: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(16n, q), C1)), +f4C: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, qc), C2)), +f9: T.Le(Nat.add(Nat.mul(1n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(79n, D), C1))), top), +f9C: T.Le(Nat.add(Nat.mul(0n, qc), Nat.add(Nat.mul(8n, qc), Nat.add(Nat.mul(79n, D), C2))), top), +fq: T.Le(Nat.mul(2n, q), Nat.mul(80n, D)), +fc: T.Le(Nat.mul(1n, qc), Nat.mul(80n, D)), +fV: T.Le(Nat.mul(80n, D), V), +fO: T.Le(mO, 79n), +f: Nat, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +L: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, +inv: Inv(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, O, L, C, x, y, z, done, 0n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6), +o2: {u0 == 1n : Nat}, +dd: Did(1n, wk, p, p0, tm), +ep: {power(late, t) == cp : Bool}, +ea: {Nat.is_le(2n, a) == ca : Bool}, +es: {Nat.is_le(2n, s) == cs : Bool}, +ec: {Nat.is_le(1n, c) == cc : Bool}) -> Res(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 0n, On.work(On.Mx{a, s, c, p, tn}, S, O, L, C, x, y, z, done, todo, sold))):
  match cp ca cs cc:
    case False{} +ca +cs +cc:
      mix_idle(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, mI, mS, mO, okI, okS, okO, iI, iS, iO, jI, jS, jO, fD, fE0, fE1, fE2, f5I, f5S, f5C, f4I, f4S, f4C, f9, f9C, fq, fc, fV, fO, f, a, s, c, p, tn, S, O, L, C, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, inv, o2, Equal.trans(Bool, Se.ready(late, t, a, s, c), False{}, False{}, ready_is(late, t, a, s, c, False{}, ca, cs, cc, ep, ea, es, ec), {==}), (%ep : Cold(_, lag, top); cold_of(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, O, L, C, x, y, z, done, 0n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, inv)))
    case True{} False{} +cs +cc:
      mix_idle(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, mI, mS, mO, okI, okS, okO, iI, iS, iO, jI, jS, jO, fD, fE0, fE1, fE2, f5I, f5S, f5C, f4I, f4S, f4C, f9, f9C, fq, fc, fV, fO, f, a, s, c, p, tn, S, O, L, C, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, inv, o2, Equal.trans(Bool, Se.ready(late, t, a, s, c), False{}, False{}, ready_is(late, t, a, s, c, True{}, False{}, cs, cc, ep, ea, es, ec), {==}), idle_b(L, rsI, N, q, C1, E0, Nat.mul(r, D), lag, a, u5, in_of_5(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, O, L, C, x, y, z, done, 0n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, inv), fE0, 1n, top, Nat.mul(79n, D), few(1n, a, ea), A.mul_le_mul_r(r, 79n, D, Be.left_most(tm, r, p, left_of(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, O, L, C, x, y, z, done, 0n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, inv))), f9))
    case True{} True{} False{} +cc:
      mix_idle(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, mI, mS, mO, okI, okS, okO, iI, iS, iO, jI, jS, jO, fD, fE0, fE1, fE2, f5I, f5S, f5C, f4I, f4S, f4C, f9, f9C, fq, fc, fV, fO, f, a, s, c, p, tn, S, O, L, C, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, inv, o2, Equal.trans(Bool, Se.ready(late, t, a, s, c), False{}, False{}, ready_is(late, t, a, s, c, True{}, True{}, False{}, cc, ep, ea, es, ec), {==}), idle_b(S, rsS, N, q, C1, E1, Nat.mul(r, D), lag, s, u1, in_of_1(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, O, L, C, x, y, z, done, 0n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, inv), fE1, 1n, top, Nat.mul(79n, D), few(1n, s, es), A.mul_le_mul_r(r, 79n, D, Be.left_most(tm, r, p, left_of(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, O, L, C, x, y, z, done, 0n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, inv))), f9))
    case True{} True{} True{} False{}:
      mix_idle(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, mI, mS, mO, okI, okS, okO, iI, iS, iO, jI, jS, jO, fD, fE0, fE1, fE2, f5I, f5S, f5C, f4I, f4S, f4C, f9, f9C, fq, fc, fV, fO, f, a, s, c, p, tn, S, O, L, C, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, inv, o2, Equal.trans(Bool, Se.ready(late, t, a, s, c), False{}, False{}, ready_is(late, t, a, s, c, True{}, True{}, True{}, False{}, ep, ea, es, ec), {==}), idle_b(C, rsI, N, qc, C2, E2, Nat.mul(r, D), lag, c, u6, in_of_6(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, O, L, C, x, y, z, done, 0n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, inv), fE2, 0n, top, Nat.mul(79n, D), few(0n, c, ec), A.mul_le_mul_r(r, 79n, D, Be.left_most(tm, r, p, left_of(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, O, L, C, x, y, z, done, 0n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, inv))), f9C))
    case True{} True{} True{} True{}:
      works(U32.is_lt(Be.after(tm, p), Be.full(tm)), tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, mI, mS, mO, okI, okS, okO, iI, iS, iO, jI, jS, jO, fD, fE0, fE1, fE2, f5I, f5S, f5C, f4I, f4S, f4C, f9, f9C, fq, fc, fV, fO, f, a, s, c, p, tn, S, O, L, C, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, inv, o2, dd, ep, ea, es, ec, {==})

def seat_of_0(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +L: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, inv: Inv(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, a, s, c, p, tn, S, O, L, C, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6)) -> Or.Seat(Tu.Of{0n}, done, todo, Or.awake(0n), u0):
  (vo, r0) = inv
  (vl, r1) = r0
  (vs, r2) = r1
  (vc, r3) = r2
  (vk, r4) = r3
  (vu, r5) = r4
  (vw, r6) = r5
  (vh, r7) = r6
  (ve, r8) = r7
  (vm, r9) = r8
  (vn, vd) = r9
  seat_0(f, done, todo, u0, u1, u3, u5, u6, Or.awake(nap(S)), Or.awake(nap(O)), Or.awake(nap(L)), Or.awake(nap(C)), naps(S, O, L, C, x, y, z), Or.slept(nap(O)), vo)

def vis_0.go(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +mI: Nat, +mS: Nat, +mO: Nat, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), mI, True{})), +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fD: T.Le(N, D), +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, q)), +fE2: T.Le(E2, Nat.mul(5n, qc)), +f5I: T.Le(Nat.mul(mI, N), Nat.mul(5n, q)), +f5S: T.Le(Nat.mul(mS, N), Nat.mul(5n, q)), +f5C: T.Le(Nat.mul(mI, N), Nat.mul(5n, qc)), +f4I: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, q), C1)), +f4S: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(16n, q), C1)), +f4C: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, qc), C2)), +f9: T.Le(Nat.add(Nat.mul(1n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(79n, D), C1))), top), +f9C: T.Le(Nat.add(Nat.mul(0n, qc), Nat.add(Nat.mul(8n, qc), Nat.add(Nat.mul(79n, D), C2))), top), +fq: T.Le(Nat.mul(2n, q), Nat.mul(80n, D)), +fc: T.Le(Nat.mul(1n, qc), Nat.mul(80n, D)), +fV: T.Le(Nat.mul(80n, D), V), +fO: T.Le(mO, 79n), +f: Nat, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +L: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, +inv: Inv(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, O, L, C, x, y, z, done, 0n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6), own: M.Both({Nat.is_eq(0n, 60n) == False{} : Bool}, {u0 == 1n : Nat})) -> Res(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 0n, On.work(On.Mx{a, s, c, p, tn}, S, O, L, C, x, y, z, done, todo, sold))):
  (o1, +o2) = own
  choose(power(late, t), Nat.is_le(2n, a), Nat.is_le(2n, s), Nat.is_le(1n, c), tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, mI, mS, mO, okI, okS, okO, iI, iS, iO, jI, jS, jO, fD, fE0, fE1, fE2, f5I, f5S, f5C, f4I, f4S, f4C, f9, f9C, fq, fc, fV, fO, f, a, s, c, p, tn, S, O, L, C, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, inv, o2, (%o2 : Did(_, wk, p, p0, tm); did_of(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, O, L, C, x, y, z, done, 0n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, inv)), {==}, {==}, {==}, {==})

def vis_0(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +mI: Nat, +mS: Nat, +mO: Nat, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), mI, True{})), +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fD: T.Le(N, D), +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, q)), +fE2: T.Le(E2, Nat.mul(5n, qc)), +f5I: T.Le(Nat.mul(mI, N), Nat.mul(5n, q)), +f5S: T.Le(Nat.mul(mS, N), Nat.mul(5n, q)), +f5C: T.Le(Nat.mul(mI, N), Nat.mul(5n, qc)), +f4I: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, q), C1)), +f4S: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(16n, q), C1)), +f4C: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, qc), C2)), +f9: T.Le(Nat.add(Nat.mul(1n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(79n, D), C1))), top), +f9C: T.Le(Nat.add(Nat.mul(0n, qc), Nat.add(Nat.mul(8n, qc), Nat.add(Nat.mul(79n, D), C2))), top), +fq: T.Le(Nat.mul(2n, q), Nat.mul(80n, D)), +fc: T.Le(Nat.mul(1n, qc), Nat.mul(80n, D)), +fV: T.Le(Nat.mul(80n, D), V), +fO: T.Le(mO, 79n), +f: Nat, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +L: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, +inv: Inv(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, O, L, C, x, y, z, done, 0n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6)) -> Res(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 0n, On.work(On.Mx{a, s, c, p, tn}, S, O, L, C, x, y, z, done, todo, sold))):
  vis_0.go(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, mI, mS, mO, okI, okS, okO, iI, iS, iO, jI, jS, jO, fD, fE0, fE1, fE2, f5I, f5S, f5C, f4I, f4S, f4C, f9, f9C, fq, fc, fV, fO, f, a, s, c, p, tn, S, O, L, C, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, inv, Or.seat_own(0n, done, todo, 0n, u0, seat_of_0(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, O, L, C, x, y, z, done, 0n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, inv), {==}))

# ---- The loop ----

def ord_past(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, +v1: Nat, +v3: Nat, +v5: Nat, +v6: Nat, +s: Nat, +o: Nat, h: Or.Ord(f, done, todo, u0, u1, u3, u5, u6, v1, v3, v5, v6, s, o)) -> Or.Cnt(Tu.Past{11n}, done, todo, 0n):
  (h0, z0) = h
  (h1, z1) = z0
  (h3, z3) = z1
  (h5, z5) = z3
  (h6, z6) = z5
  (hp, z7) = z6
  (g1, g2) = hp
  g1

def ord_fuel(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, +v1: Nat, +v3: Nat, +v5: Nat, +v6: Nat, +s: Nat, +o: Nat, h: Or.Ord(f, done, todo, u0, u1, u3, u5, u6, v1, v3, v5, v6, s, o)) -> Or.Fuel(todo, o, f):
  (h0, z0) = h
  (h1, z1) = z0
  (h3, z3) = z1
  (h5, z5) = z3
  (h6, z6) = z5
  (hp, z7) = z6
  (hr, hf) = z7
  hf

def past_of(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +L: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, inv: Inv(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, a, s, c, p, tn, S, O, L, C, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6)) -> Or.Cnt(Tu.Past{11n}, done, todo, 0n):
  (vo, r0) = inv
  (vl, r1) = r0
  (vs, r2) = r1
  (vc, r3) = r2
  (vk, r4) = r3
  (vu, r5) = r4
  (vw, r6) = r5
  (vh, r7) = r6
  (ve, r8) = r7
  (vm, r9) = r8
  (vn, vd) = r9
  ord_past(f, done, todo, u0, u1, u3, u5, u6, Or.awake(nap(S)), Or.awake(nap(O)), Or.awake(nap(L)), Or.awake(nap(C)), naps(S, O, L, C, x, y, z), Or.slept(nap(O)), vo)

def fuel_of(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +L: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, inv: Inv(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, a, s, c, p, tn, S, O, L, C, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6)) -> Or.Fuel(todo, Or.slept(nap(O)), f):
  (vo, r0) = inv
  (vl, r1) = r0
  (vs, r2) = r1
  (vc, r3) = r2
  (vk, r4) = r3
  (vu, r5) = r4
  (vw, r6) = r5
  (vh, r7) = r6
  (ve, r8) = r7
  (vm, r9) = r8
  (vn, vd) = r9
  ord_fuel(f, done, todo, u0, u1, u3, u5, u6, Or.awake(nap(S)), Or.awake(nap(O)), Or.awake(nap(L)), Or.awake(nap(C)), naps(S, O, L, C, x, y, z), Or.slept(nap(O)), vo)

# Whichever block is next.
def any_visit(i: Nat, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +mI: Nat, +mS: Nat, +mO: Nat, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), mI, True{})), +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fD: T.Le(N, D), +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, q)), +fE2: T.Le(E2, Nat.mul(5n, qc)), +f5I: T.Le(Nat.mul(mI, N), Nat.mul(5n, q)), +f5S: T.Le(Nat.mul(mS, N), Nat.mul(5n, q)), +f5C: T.Le(Nat.mul(mI, N), Nat.mul(5n, qc)), +f4I: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, q), C1)), +f4S: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(16n, q), C1)), +f4C: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, qc), C2)), +f9: T.Le(Nat.add(Nat.mul(1n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(79n, D), C1))), top), +f9C: T.Le(Nat.add(Nat.mul(0n, qc), Nat.add(Nat.mul(8n, qc), Nat.add(Nat.mul(79n, D), C2))), top), +fq: T.Le(Nat.mul(2n, q), Nat.mul(80n, D)), +fc: T.Le(Nat.mul(1n, qc), Nat.mul(80n, D)), +fV: T.Le(Nat.mul(80n, D), V), +fO: T.Le(mO, 79n), +f: Nat, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +L: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, +inv: Inv(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, O, L, C, x, y, z, done, Con{i, todo}, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6)) -> Res(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, i, On.work(On.Mx{a, s, c, p, tn}, S, O, L, C, x, y, z, done, todo, sold))):
  match i:
    case 0n:
      vis_0(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, mI, mS, mO, okI, okS, okO, iI, iS, iO, jI, jS, jO, fD, fE0, fE1, fE2, f5I, f5S, f5C, f4I, f4S, f4C, f9, f9C, fq, fc, fV, fO, f, a, s, c, p, tn, S, O, L, C, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, inv)
    case 1n:
      vis_1(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, mI, mS, mO, okI, okS, okO, iI, iS, iO, jI, jS, jO, fD, fE0, fE1, fE2, f5I, f5S, f5C, f4I, f4S, f4C, f9, f9C, fq, fc, fV, fO, f, a, s, c, p, tn, S, O, L, C, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, inv)
    case 2n:
      vis_2(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, a, s, c, p, tn, S, O, L, C, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, inv)
    case 3n:
      vis_3(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, mI, mS, mO, okI, okS, okO, iI, iS, iO, jI, jS, jO, fD, fE0, fE1, fE2, f5I, f5S, f5C, f4I, f4S, f4C, f9, f9C, fq, fc, fV, fO, f, a, s, c, p, tn, S, O, L, C, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, inv)
    case 4n:
      vis_4(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, a, s, c, p, tn, S, O, L, C, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, inv)
    case 5n:
      vis_5(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, mI, mS, mO, okI, okS, okO, iI, iS, iO, jI, jS, jO, fD, fE0, fE1, fE2, f5I, f5S, f5C, f4I, f4S, f4C, f9, f9C, fq, fc, fV, fO, f, a, s, c, p, tn, S, O, L, C, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, inv)
    case 6n:
      vis_6(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, mI, mS, mO, okI, okS, okO, iI, iS, iO, jI, jS, jO, fD, fE0, fE1, fE2, f5I, f5S, f5C, f4I, f4S, f4C, f9, f9C, fq, fc, fV, fO, f, a, s, c, p, tn, S, O, L, C, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, inv)
    case 7n:
      vis_7(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, a, s, c, p, tn, S, O, L, C, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, inv)
    case 8n:
      vis_8(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, a, s, c, p, tn, S, O, L, C, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, inv)
    case 9n:
      vis_9(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, a, s, c, p, tn, S, O, L, C, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, inv)
    case 10n:
      vis_10(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, a, s, c, p, tn, S, O, L, C, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, inv)
    case 11n++j:
      Empty.absurd(Res(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 11n+j, On.work(On.Mx{a, s, c, p, tn}, S, O, L, C, x, y, z, done, todo, sold))), Or.in_range(11n+j, 11n, done, todo, past_of(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, O, L, C, x, y, z, done, Con{11n+j, todo}, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, inv), A.zero_le(j)))

def empty(xs: +List<Nat>) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{x, r}:
      False{}

def todo_of(x: St) -> +List<Nat>:
  match x:
    case St{a, s, c, p, tn, S, O, L, C, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6}:
      todo

# At the end of the loop nothing is left to visit.
def End(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +w: G.Work) -> Data:
  Sigma<&2, &2, Nat, f => Sigma<&2, &2, St, x => M.Both({w == work_st(x) : G.Work}, M.Both(M.Yes(empty(todo_of(x))), Inv_st(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, x)))>>

def onward(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +w: G.Work, rs2: Res(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, w), k: @+x: St -> @+h: Inv_st(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, x) -> End(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, G.run(f, Se.parts(tm, late, codes), t, work_st(x)))) -> End(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, G.run(f, Se.parts(tm, late, codes), t, w)):
  (+x, eh) = rs2
  (+e, +h) = eh
  %Equal.sym(G.Work, w, work_st(x), e) : End(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, G.run(f, Se.parts(tm, late, codes), t, _))
  k(x, h)

def loop(f: Nat, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +mI: Nat, +mS: Nat, +mO: Nat, +okI: M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), mI, True{})), +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iI: M.Yes(Ta.at(rsI, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rsI, Ta.Ix{0n, 0n}) == 0n : Nat}, +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fD: T.Le(N, D), +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, q)), +fE2: T.Le(E2, Nat.mul(5n, qc)), +f5I: T.Le(Nat.mul(mI, N), Nat.mul(5n, q)), +f5S: T.Le(Nat.mul(mS, N), Nat.mul(5n, q)), +f5C: T.Le(Nat.mul(mI, N), Nat.mul(5n, qc)), +f4I: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, q), C1)), +f4S: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(16n, q), C1)), +f4C: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, qc), C2)), +f9: T.Le(Nat.add(Nat.mul(1n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(79n, D), C1))), top), +f9C: T.Le(Nat.add(Nat.mul(0n, qc), Nat.add(Nat.mul(8n, qc), Nat.add(Nat.mul(79n, D), C2))), top), +fq: T.Le(Nat.mul(2n, q), Nat.mul(80n, D)), +fc: T.Le(Nat.mul(1n, qc), Nat.mul(80n, D)), +fV: T.Le(Nat.mul(80n, D), V), +fO: T.Le(mO, 79n), x: St, +inv: Inv_st(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, x)) -> End(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, G.run(f, Se.parts(tm, late, codes), t, work_st(x))):
  match f x:
    case 0n St{+a, +s, +c, +p, +tn, +S, +O, +L, +C, +x, +y, +z, +done, Nil{}, +sold, +r, +lag, +lagS, +wk, +u0, +u1, +u3, +u5, +u6}:
      (0n, (St{a, s, c, p, tn, S, O, L, C, x, y, z, done, Nil{}, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6}, ({==}, ({==}, inv))))
    case 0n St{+a, +s, +c, +p, +tn, +S, +O, +L, +C, +x, +y, +z, +done, Con{+i, +rest}, +sold, +r, +lag, +lagS, +wk, +u0, +u1, +u3, +u5, +u6}:
      Empty.absurd(End(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, G.run(0n, Se.parts(tm, late, codes), t, On.work(On.Mx{a, s, c, p, tn}, S, O, L, C, x, y, z, done, Con{i, rest}, sold))), M.clash(fuel_of(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 0n, a, s, c, p, tn, S, O, L, C, x, y, z, done, Con{i, rest}, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, inv)))
    case 1n++g St{+a, +s, +c, +p, +tn, +S, +O, +L, +C, +x, +y, +z, +done, Nil{}, +sold, +r, +lag, +lagS, +wk, +u0, +u1, +u3, +u5, +u6}:
      (1n+g, (St{a, s, c, p, tn, S, O, L, C, x, y, z, done, Nil{}, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6}, ({==}, ({==}, inv))))
    case 1n++g St{+a, +s, +c, +p, +tn, +S, +O, +L, +C, +x, +y, +z, +done, Con{+i, +rest}, +sold, +r, +lag, +lagS, +wk, +u0, +u1, +u3, +u5, +u6}:
      onward(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, g, Se.visit(tm, late, codes, t, i, On.work(On.Mx{a, s, c, p, tn}, S, O, L, C, x, y, z, done, rest, sold)), any_visit(i, tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, mI, mS, mO, okI, okS, okO, iI, iS, iO, jI, jS, jO, fD, fE0, fE1, fE2, f5I, f5S, f5C, f4I, f4S, f4C, f9, f9C, fq, fc, fV, fO, g, a, s, c, p, tn, S, O, L, C, x, y, z, done, rest, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, inv), x2 => h => loop(g, tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, mI, mS, mO, okI, okS, okO, iI, iS, iO, jI, jS, jO, fD, fE0, fE1, fE2, f5I, f5S, f5C, f4I, f4S, f4C, f9, f9C, fq, fc, fV, fO, x2, h))
