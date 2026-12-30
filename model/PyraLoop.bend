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

