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
  (o, r0) = inv
  (l, r1) = r0
  (sa, r2) = r1
  (co, r3) = r2
  (k, r4) = r3
  (u, r5) = r4
  (w, r6) = r5
  (h, r7) = r6
  (e, r8) = r7
  (m, r9) = r8
  (n, d) = r9
  (St{a, s, c, p, tn, S, O, L, C, x, y, z, 2n <> done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6}, (Se.still_2(tm, late, codes, t, a, s, c, p, tn, S, O, L, C, x, y, z, done, todo, sold),
    (Or.ord_go(2n, f, done, todo, u0, u1, u3, u5, u6, u0, u1, u3, u5, u6, Or.awake(nap(S)), Or.awake(nap(O)), Or.awake(nap(L)), Or.awake(nap(C)), naps(S, O, L, C, x, y, z), Or.slept(nap(O)), o, {==}, {==}, {==}, {==}, {==}, {==}), (l, (sa, (co, (k, (u, (w, (h, (e, (m, (n, d)))))))))))))

def vis_4(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +L: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, inv: Inv(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, O, L, C, x, y, z, done, 4n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6)) -> Res(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 4n, On.work(On.Mx{a, s, c, p, tn}, S, O, L, C, x, y, z, done, todo, sold))):
  (o, r0) = inv
  (l, r1) = r0
  (sa, r2) = r1
  (co, r3) = r2
  (k, r4) = r3
  (u, r5) = r4
  (w, r6) = r5
  (h, r7) = r6
  (e, r8) = r7
  (m, r9) = r8
  (n, d) = r9
  (St{a, s, c, p, tn, S, O, L, C, x, y, z, 4n <> done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6}, (Se.still_4(tm, late, codes, t, a, s, c, p, tn, S, O, L, C, x, y, z, done, todo, sold),
    (Or.ord_go(4n, f, done, todo, u0, u1, u3, u5, u6, u0, u1, u3, u5, u6, Or.awake(nap(S)), Or.awake(nap(O)), Or.awake(nap(L)), Or.awake(nap(C)), naps(S, O, L, C, x, y, z), Or.slept(nap(O)), o, {==}, {==}, {==}, {==}, {==}, {==}), (l, (sa, (co, (k, (u, (w, (h, (e, (m, (n, d)))))))))))))

def vis_10(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +L: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, inv: Inv(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, O, L, C, x, y, z, done, 10n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6)) -> Res(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 10n, On.work(On.Mx{a, s, c, p, tn}, S, O, L, C, x, y, z, done, todo, sold))):
  (o, r0) = inv
  (l, r1) = r0
  (sa, r2) = r1
  (co, r3) = r2
  (k, r4) = r3
  (u, r5) = r4
  (w, r6) = r5
  (h, r7) = r6
  (e, r8) = r7
  (m, r9) = r8
  (n, d) = r9
  (St{a, s, c, p, tn, S, O, L, C, x, y, z, 10n <> done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6}, (Se.still_10(tm, late, codes, t, a, s, c, p, tn, S, O, L, C, x, y, z, done, todo, sold),
    (Or.ord_go(10n, f, done, todo, u0, u1, u3, u5, u6, u0, u1, u3, u5, u6, Or.awake(nap(S)), Or.awake(nap(O)), Or.awake(nap(L)), Or.awake(nap(C)), naps(S, O, L, C, x, y, z), Or.slept(nap(O)), o, {==}, {==}, {==}, {==}, {==}, {==}), (l, (sa, (co, (k, (u, (w, (h, (e, (m, (n, d)))))))))))))

def vis_7.at(cc: Bool, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +L: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, inv: Inv(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, O, L, C, x, y, z, done, 7n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6), +g: {Nat.is_eq(Se.tire(x), 60n) == cc : Bool}) -> Res(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 7n, On.work(On.Mx{a, s, c, p, tn}, S, O, L, C, x, y, z, done, todo, sold))):
  match cc:
    case True{}:
      (o, r0) = inv
      (l, r1) = r0
      (sa, r2) = r1
      (co, r3) = r2
      (k, r4) = r3
      (u, r5) = r4
      (w, r6) = r5
      (h, r7) = r6
      (e, r8) = r7
      (m, r9) = r8
      (n, d) = r9
      (St{a, s, c, p, tn, S, O, L, C, Se.tire(x), y, z, done, M.swap(todo), sold, r, lag, lagS, wk, u0, u1, u3, u5, u6}, (Se.sleep_7(tm, late, codes, t, a, s, c, p, tn, S, O, L, C, x, y, z, done, todo, sold, g),
        (Or.ord_nap(7n, f, done, todo, u0, u1, u3, u5, u6, u0, u1, u3, u5, u6, Or.awake(nap(S)), Or.awake(nap(O)), Or.awake(nap(L)), Or.awake(nap(C)), Or.awake(nap(S)), Or.awake(nap(O)), Or.awake(nap(L)), Or.awake(nap(C)), naps(S, O, L, C, x, y, z), Or.slept(nap(O)), naps(S, O, L, C, Se.tire(x), y, z), Or.slept(nap(O)), o, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}}}}, T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{7n}, T.Plus{T.V{5n}, T.V{6n}}}}}}}}}, [T.Claim{T.V{4n}, T.K{1n}}], [Or.slept(nap(S)), Or.slept(nap(O)), Or.slept(nap(L)), Or.slept(nap(C)), Or.slept(Se.tire(x)), Or.slept(y), Or.slept(z), Or.slept(x)], (slept_most(Nat.is_eq(Se.tire(x), 60n)), Unit{}), {==}), A.le_succ(Or.slept(nap(O)))), (l, (sa, (co, (k, (u, (w, (h, (e, (m, (n, d)))))))))))))
    case False{}:
      (o, r0) = inv
      (l, r1) = r0
      (sa, r2) = r1
      (co, r3) = r2
      (k, r4) = r3
      (u, r5) = r4
      (w, r6) = r5
      (h, r7) = r6
      (e, r8) = r7
      (m, r9) = r8
      (n, d) = r9
      (St{a, s, c, p, tn, S, O, L, C, Se.tire(x), y, z, 7n <> done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6}, (Se.idle_7(tm, late, codes, t, a, s, c, p, tn, S, O, L, C, x, y, z, done, todo, sold, g),
        (ord_less(f, 7n <> done, todo, u0, u1, u3, u5, u6, Or.awake(nap(S)), Or.awake(nap(O)), Or.awake(nap(L)), Or.awake(nap(C)), naps(S, O, L, C, x, y, z), Or.slept(nap(O)), naps(S, O, L, C, Se.tire(x), y, z), Or.slept(nap(O)), Or.ord_go(7n, f, done, todo, u0, u1, u3, u5, u6, u0, u1, u3, u5, u6, Or.awake(nap(S)), Or.awake(nap(O)), Or.awake(nap(L)), Or.awake(nap(C)), naps(S, O, L, C, x, y, z), Or.slept(nap(O)), o, {==}, {==}, {==}, {==}, {==}, {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}}}}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{7n}, T.Plus{T.V{5n}, T.V{6n}}}}}}}}, [T.Claim{T.V{4n}, T.K{0n}}], [Or.slept(nap(S)), Or.slept(nap(O)), Or.slept(nap(L)), Or.slept(nap(C)), Or.slept(Se.tire(x)), Or.slept(y), Or.slept(z), Or.slept(x)], (ones_of(Nat.is_eq(Se.tire(x), 60n), False{}, g, 0n, {==}), Unit{}), {==}), A.le_refl(Or.slept(nap(O)))), (l, (sa, (co, (k, (u, (w, (h, (e, (m, (n, d)))))))))))))

def vis_7(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +L: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, inv: Inv(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, O, L, C, x, y, z, done, 7n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6)) -> Res(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 7n, On.work(On.Mx{a, s, c, p, tn}, S, O, L, C, x, y, z, done, todo, sold))):
  vis_7.at(Nat.is_eq(Se.tire(x), 60n), tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, a, s, c, p, tn, S, O, L, C, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, inv, {==})

def vis_8.at(cc: Bool, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +L: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, inv: Inv(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, O, L, C, x, y, z, done, 8n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6), +g: {Nat.is_eq(Se.tire(y), 60n) == cc : Bool}) -> Res(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 8n, On.work(On.Mx{a, s, c, p, tn}, S, O, L, C, x, y, z, done, todo, sold))):
  match cc:
    case True{}:
      (o, r0) = inv
      (l, r1) = r0
      (sa, r2) = r1
      (co, r3) = r2
      (k, r4) = r3
      (u, r5) = r4
      (w, r6) = r5
      (h, r7) = r6
      (e, r8) = r7
      (m, r9) = r8
      (n, d) = r9
      (St{a, s, c, p, tn, S, O, L, C, x, Se.tire(y), z, done, M.swap(todo), sold, r, lag, lagS, wk, u0, u1, u3, u5, u6}, (Se.sleep_8(tm, late, codes, t, a, s, c, p, tn, S, O, L, C, x, y, z, done, todo, sold, g),
        (Or.ord_nap(8n, f, done, todo, u0, u1, u3, u5, u6, u0, u1, u3, u5, u6, Or.awake(nap(S)), Or.awake(nap(O)), Or.awake(nap(L)), Or.awake(nap(C)), Or.awake(nap(S)), Or.awake(nap(O)), Or.awake(nap(L)), Or.awake(nap(C)), naps(S, O, L, C, x, y, z), Or.slept(nap(O)), naps(S, O, L, C, x, Se.tire(y), z), Or.slept(nap(O)), o, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}}}}, T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{7n}, T.V{6n}}}}}}}}}, [T.Claim{T.V{5n}, T.K{1n}}], [Or.slept(nap(S)), Or.slept(nap(O)), Or.slept(nap(L)), Or.slept(nap(C)), Or.slept(x), Or.slept(Se.tire(y)), Or.slept(z), Or.slept(y)], (slept_most(Nat.is_eq(Se.tire(y), 60n)), Unit{}), {==}), A.le_succ(Or.slept(nap(O)))), (l, (sa, (co, (k, (u, (w, (h, (e, (m, (n, d)))))))))))))
    case False{}:
      (o, r0) = inv
      (l, r1) = r0
      (sa, r2) = r1
      (co, r3) = r2
      (k, r4) = r3
      (u, r5) = r4
      (w, r6) = r5
      (h, r7) = r6
      (e, r8) = r7
      (m, r9) = r8
      (n, d) = r9
      (St{a, s, c, p, tn, S, O, L, C, x, Se.tire(y), z, 8n <> done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6}, (Se.idle_8(tm, late, codes, t, a, s, c, p, tn, S, O, L, C, x, y, z, done, todo, sold, g),
        (ord_less(f, 8n <> done, todo, u0, u1, u3, u5, u6, Or.awake(nap(S)), Or.awake(nap(O)), Or.awake(nap(L)), Or.awake(nap(C)), naps(S, O, L, C, x, y, z), Or.slept(nap(O)), naps(S, O, L, C, x, Se.tire(y), z), Or.slept(nap(O)), Or.ord_go(8n, f, done, todo, u0, u1, u3, u5, u6, u0, u1, u3, u5, u6, Or.awake(nap(S)), Or.awake(nap(O)), Or.awake(nap(L)), Or.awake(nap(C)), naps(S, O, L, C, x, y, z), Or.slept(nap(O)), o, {==}, {==}, {==}, {==}, {==}, {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}}}}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{7n}, T.V{6n}}}}}}}}, [T.Claim{T.V{5n}, T.K{0n}}], [Or.slept(nap(S)), Or.slept(nap(O)), Or.slept(nap(L)), Or.slept(nap(C)), Or.slept(x), Or.slept(Se.tire(y)), Or.slept(z), Or.slept(y)], (ones_of(Nat.is_eq(Se.tire(y), 60n), False{}, g, 0n, {==}), Unit{}), {==}), A.le_refl(Or.slept(nap(O)))), (l, (sa, (co, (k, (u, (w, (h, (e, (m, (n, d)))))))))))))

def vis_8(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +L: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, inv: Inv(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, O, L, C, x, y, z, done, 8n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6)) -> Res(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 8n, On.work(On.Mx{a, s, c, p, tn}, S, O, L, C, x, y, z, done, todo, sold))):
  vis_8.at(Nat.is_eq(Se.tire(y), 60n), tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, a, s, c, p, tn, S, O, L, C, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, inv, {==})

def vis_9.at(cc: Bool, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +L: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, inv: Inv(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, O, L, C, x, y, z, done, 9n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6), +g: {Nat.is_eq(Se.tire(z), 60n) == cc : Bool}) -> Res(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 9n, On.work(On.Mx{a, s, c, p, tn}, S, O, L, C, x, y, z, done, todo, sold))):
  match cc:
    case True{}:
      (o, r0) = inv
      (l, r1) = r0
      (sa, r2) = r1
      (co, r3) = r2
      (k, r4) = r3
      (u, r5) = r4
      (w, r6) = r5
      (h, r7) = r6
      (e, r8) = r7
      (m, r9) = r8
      (n, d) = r9
      (St{a, s, c, p, tn, S, O, L, C, x, y, Se.tire(z), done, M.swap(todo), sold, r, lag, lagS, wk, u0, u1, u3, u5, u6}, (Se.sleep_9(tm, late, codes, t, a, s, c, p, tn, S, O, L, C, x, y, z, done, todo, sold, g),
        (Or.ord_nap(9n, f, done, todo, u0, u1, u3, u5, u6, u0, u1, u3, u5, u6, Or.awake(nap(S)), Or.awake(nap(O)), Or.awake(nap(L)), Or.awake(nap(C)), Or.awake(nap(S)), Or.awake(nap(O)), Or.awake(nap(L)), Or.awake(nap(C)), naps(S, O, L, C, x, y, z), Or.slept(nap(O)), naps(S, O, L, C, x, y, Se.tire(z)), Or.slept(nap(O)), o, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}}}}, T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{7n}}}}}}}}}, [T.Claim{T.V{6n}, T.K{1n}}], [Or.slept(nap(S)), Or.slept(nap(O)), Or.slept(nap(L)), Or.slept(nap(C)), Or.slept(x), Or.slept(y), Or.slept(Se.tire(z)), Or.slept(z)], (slept_most(Nat.is_eq(Se.tire(z), 60n)), Unit{}), {==}), A.le_succ(Or.slept(nap(O)))), (l, (sa, (co, (k, (u, (w, (h, (e, (m, (n, d)))))))))))))
    case False{}:
      (o, r0) = inv
      (l, r1) = r0
      (sa, r2) = r1
      (co, r3) = r2
      (k, r4) = r3
      (u, r5) = r4
      (w, r6) = r5
      (h, r7) = r6
      (e, r8) = r7
      (m, r9) = r8
      (n, d) = r9
      (St{a, s, c, p, tn, S, O, L, C, x, y, Se.tire(z), 9n <> done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6}, (Se.idle_9(tm, late, codes, t, a, s, c, p, tn, S, O, L, C, x, y, z, done, todo, sold, g),
        (ord_less(f, 9n <> done, todo, u0, u1, u3, u5, u6, Or.awake(nap(S)), Or.awake(nap(O)), Or.awake(nap(L)), Or.awake(nap(C)), naps(S, O, L, C, x, y, z), Or.slept(nap(O)), naps(S, O, L, C, x, y, Se.tire(z)), Or.slept(nap(O)), Or.ord_go(9n, f, done, todo, u0, u1, u3, u5, u6, u0, u1, u3, u5, u6, Or.awake(nap(S)), Or.awake(nap(O)), Or.awake(nap(L)), Or.awake(nap(C)), naps(S, O, L, C, x, y, z), Or.slept(nap(O)), o, {==}, {==}, {==}, {==}, {==}, {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}}}}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{7n}}}}}}}}, [T.Claim{T.V{6n}, T.K{0n}}], [Or.slept(nap(S)), Or.slept(nap(O)), Or.slept(nap(L)), Or.slept(nap(C)), Or.slept(x), Or.slept(y), Or.slept(Se.tire(z)), Or.slept(z)], (ones_of(Nat.is_eq(Se.tire(z), 60n), False{}, g, 0n, {==}), Unit{}), {==}), A.le_refl(Or.slept(nap(O)))), (l, (sa, (co, (k, (u, (w, (h, (e, (m, (n, d)))))))))))))

def vis_9(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +qc: Nat, +C1: Nat, +C2: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +E2: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +L: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +z: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, inv: Inv(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, 1n+f, a, s, c, p, tn, S, O, L, C, x, y, z, done, 9n <> todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6)) -> Res(tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 9n, On.work(On.Mx{a, s, c, p, tn}, S, O, L, C, x, y, z, done, todo, sold))):
  vis_9.at(Nat.is_eq(Se.tire(z), 60n), tm, late, codes, t, rsI, rsS, rsO, N, D, q, qc, C1, C2, V, top, E0, E1, E2, p0, sum0, lag0, f, a, s, c, p, tn, S, O, L, C, x, y, z, done, todo, sold, r, lag, lagS, wk, u0, u1, u3, u5, u6, inv, {==})

