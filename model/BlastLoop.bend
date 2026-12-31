import Base
import ./Arith.bend as A
import ./BlastOne.bend as Bl
import ./BlastOrder.bend as Bo
import ./BlastSteps.bend as Se
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./PyraBeat.bend as Be
import ./PyraIn.bend as In
import ./PyraLine.bend as Li
import ./PyraLoop.bend as Lo
import ./PyraOne.bend as On
import ./PyraOrder.bend as Or
import ./PyraSteps.bend as Ps
import ./PyraSums.bend as Su
import ./PyraTable.bend as Ta
import ./PyraTurns.bend as Tu
import ./Timing.bend as T

# The invariant of the update loop of the 4x2 of BlastOne.bend, and that every visit
# keeps it, whatever the neighbour order (codes) and the timing (tm).
# Written by explore/blast/gen_loop.py and fill.py, after PyraLoop.bend.
#
# N: the work asked in a tick. D: a step of work. q: what an item is worth. lag: the
# work asked and not done. lagS: the same for what is sold. top: the most the mixer
# may be behind. r: steps left of the craft. u0 to u3: visits still to come of the
# mixer, the spore belt, the pyratite belt and the outlet belt.

def naps(S: On.Bt, C: On.Bt, O: On.Bt, x: Nat, y: Nat) -> Nat:
  Nat.add(Or.slept(Lo.nap(S)), Nat.add(Or.slept(Lo.nap(C)), Nat.add(Or.slept(Lo.nap(O)), Nat.add(Or.slept(x), Or.slept(y)))))

def Inv(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +C1: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat) -> Data:
  M.Both(Bo.Ord(f, done, todo, u0, u1, u2, u3, Or.awake(Lo.nap(S)), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), naps(S, C, O, x, y), Or.slept(Lo.nap(O))), M.Both(Lo.In_b(S, rsS, N, q, C1, E0, Nat.mul(r, D), lag, s, u1), M.Both(Lo.In_b(C, rsS, N, q, C1, E1, Nat.mul(r, D), lag, c, u2), M.Both(Be.Left(tm, r, p), M.Both(Lo.Out(O, rsO, r, u0, u3), M.Both(T.Le(lag, Nat.add(top, Nat.mul(u0, N))), M.Both(Lo.Cold(Lo.power(late, t), lag, top), M.Both(Lo.Sell(tm, lagS, r, D, lag, Lo.held(O), V), M.Both(T.Le(sum0, Nat.add(lagS, Nat.mul(sold, V))), M.Both(T.Le(lag0, Nat.add(lag, Nat.mul(wk, D))), Lo.Did(u0, wk, p, p0, tm)))))))))))

type St is Data:
  St{s: Nat, c: Nat, p: U32, tn: Nat, S: On.Bt, C: On.Bt, O: On.Bt, x: Nat, y: Nat, done: +List<Nat>, todo: +List<Nat>, sold: Nat, r: Nat, lag: Nat, lagS: Nat, wk: Nat, u0: Nat, u1: Nat, u2: Nat, u3: Nat}

def work_st(x: St) -> G.Work:
  match x:
    case St{s, c, p, tn, S, C, O, x, y, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3}:
      Bl.work(Bl.Mx{s, c, p, tn}, S, C, O, x, y, done, todo, sold)

def Inv_st(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +C1: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, x: St) -> Data:
  match x:
    case St{+s, +c, +p, +tn, +S, +C, +O, +x, +y, +done, +todo, +sold, +r, +lag, +lagS, +wk, +u0, +u1, +u2, +u3}:
      Inv(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, f, s, c, p, tn, S, C, O, x, y, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3)

# After a visit there is a state in short form again.
def Res(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +C1: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +w: G.Work) -> Data:
  Sigma<&2, &2, St, x => M.Both({w == work_st(x) : G.Work}, Inv_st(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, f, x))>

def ord_less(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +v1: Nat, +v2: Nat, +v3: Nat, +s: Nat, +o: Nat, +s2: Nat, +o2: Nat, h: Bo.Ord(f, done, todo, u0, u1, u2, u3, v1, v2, v3, s, o), +g: T.Le(s2, s), +k: T.Le(o2, o)) ->
    Bo.Ord(f, done, todo, u0, u1, u2, u3, v1, v2, v3, s2, o2):
  (h0, r0) = h
  (h1, r1) = r0
  (h2, r2) = r1
  (h3, r3) = r2
  (hp, r7) = r3
  (hr, hf) = r7
  (h0, (h1, (h2, (h3, (hp, (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.K{6n}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{3n}}}, T.K{6n}}, T.Claim{T.V{2n}, T.V{3n}}], [Tu.tally(done, Tu.Each{}), Tu.tally(todo, Tu.Each{}), s2, s], (hr, (g, Unit{})), {==}),
    T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{0n}, T.K{0n}}}, T.V{1n}}, T.V{2n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{0n}, T.K{0n}}}, T.V{3n}}, T.V{2n}}, T.Claim{T.V{1n}, T.V{3n}}], [Tu.tally(todo, Tu.Each{}), o2, f, o], (hf, (k, Unit{})), {==})))))))

def vis_4(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +C1: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, inv: Inv(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, 1n+f, s, c, p, tn, S, C, O, x, y, done, 4n <> todo, sold, r, lag, lagS, wk, u0, u1, u2, u3)) -> Res(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 4n, Bl.work(Bl.Mx{s, c, p, tn}, S, C, O, x, y, done, todo, sold))):
  (vo, r0) = inv
  (vs, r1) = r0
  (vc, r2) = r1
  (vk, r3) = r2
  (vu, r4) = r3
  (vw, r5) = r4
  (vh, r6) = r5
  (ve, r7) = r6
  (vm, r8) = r7
  (vn, vd) = r8
  (St{s, c, p, tn, S, C, O, x, y, 4n <> done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3}, (Se.still_4(tm, late, codes, t, s, c, p, tn, S, C, O, x, y, done, todo, sold),
    (Bo.ord_go(4n, f, done, todo, u0, u1, u2, u3, u0, u1, u2, u3, Or.awake(Lo.nap(S)), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), naps(S, C, O, x, y), Or.slept(Lo.nap(O)), vo, {==}, {==}, {==}, {==}, {==}), (vs, (vc, (vk, (vu, (vw, (vh, (ve, (vm, (vn, vd))))))))))))

def vis_7(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +C1: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, inv: Inv(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, 1n+f, s, c, p, tn, S, C, O, x, y, done, 7n <> todo, sold, r, lag, lagS, wk, u0, u1, u2, u3)) -> Res(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 7n, Bl.work(Bl.Mx{s, c, p, tn}, S, C, O, x, y, done, todo, sold))):
  (vo, r0) = inv
  (vs, r1) = r0
  (vc, r2) = r1
  (vk, r3) = r2
  (vu, r4) = r3
  (vw, r5) = r4
  (vh, r6) = r5
  (ve, r7) = r6
  (vm, r8) = r7
  (vn, vd) = r8
  (St{s, c, p, tn, S, C, O, x, y, 7n <> done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3}, (Se.still_7(tm, late, codes, t, s, c, p, tn, S, C, O, x, y, done, todo, sold),
    (Bo.ord_go(7n, f, done, todo, u0, u1, u2, u3, u0, u1, u2, u3, Or.awake(Lo.nap(S)), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), naps(S, C, O, x, y), Or.slept(Lo.nap(O)), vo, {==}, {==}, {==}, {==}, {==}), (vs, (vc, (vk, (vu, (vw, (vh, (ve, (vm, (vn, vd))))))))))))

def vis_5.at(cc: Bool, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +C1: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, inv: Inv(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, 1n+f, s, c, p, tn, S, C, O, x, y, done, 5n <> todo, sold, r, lag, lagS, wk, u0, u1, u2, u3), +g: {Nat.is_eq(Ps.tire(x), 60n) == cc : Bool}) -> Res(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 5n, Bl.work(Bl.Mx{s, c, p, tn}, S, C, O, x, y, done, todo, sold))):
  match cc:
    case True{}:
      (vo, r0) = inv
      (vs, r1) = r0
      (vc, r2) = r1
      (vk, r3) = r2
      (vu, r4) = r3
      (vw, r5) = r4
      (vh, r6) = r5
      (ve, r7) = r6
      (vm, r8) = r7
      (vn, vd) = r8
      (St{s, c, p, tn, S, C, O, Ps.tire(x), y, done, M.swap(todo), sold, r, lag, lagS, wk, u0, u1, u2, u3}, (Se.sleep_5(tm, late, codes, t, s, c, p, tn, S, C, O, x, y, done, todo, sold, g),
        (Bo.ord_nap(5n, f, done, todo, u0, u1, u2, u3, u0, u1, u2, u3, Or.awake(Lo.nap(S)), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), naps(S, C, O, x, y), Or.slept(Lo.nap(O)), naps(S, C, O, Ps.tire(x), y), Or.slept(Lo.nap(O)), vo, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{5n}, T.V{4n}}}}}}}, [T.Claim{T.V{3n}, T.K{1n}}], [Or.slept(Lo.nap(S)), Or.slept(Lo.nap(C)), Or.slept(Lo.nap(O)), Or.slept(Ps.tire(x)), Or.slept(y), Or.slept(x)], (Lo.slept_most(Nat.is_eq(Ps.tire(x), 60n)), Unit{}), {==}), A.le_succ(Or.slept(Lo.nap(O)))), (vs, (vc, (vk, (vu, (vw, (vh, (ve, (vm, (vn, vd))))))))))))
    case False{}:
      (vo, r0) = inv
      (vs, r1) = r0
      (vc, r2) = r1
      (vk, r3) = r2
      (vu, r4) = r3
      (vw, r5) = r4
      (vh, r6) = r5
      (ve, r7) = r6
      (vm, r8) = r7
      (vn, vd) = r8
      (St{s, c, p, tn, S, C, O, Ps.tire(x), y, 5n <> done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3}, (Se.idle_5(tm, late, codes, t, s, c, p, tn, S, C, O, x, y, done, todo, sold, g),
        (ord_less(f, 5n <> done, todo, u0, u1, u2, u3, Or.awake(Lo.nap(S)), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), naps(S, C, O, x, y), Or.slept(Lo.nap(O)), naps(S, C, O, Ps.tire(x), y), Or.slept(Lo.nap(O)), Bo.ord_go(5n, f, done, todo, u0, u1, u2, u3, u0, u1, u2, u3, Or.awake(Lo.nap(S)), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), naps(S, C, O, x, y), Or.slept(Lo.nap(O)), vo, {==}, {==}, {==}, {==}, {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{5n}, T.V{4n}}}}}}, [T.Claim{T.V{3n}, T.K{0n}}], [Or.slept(Lo.nap(S)), Or.slept(Lo.nap(C)), Or.slept(Lo.nap(O)), Or.slept(Ps.tire(x)), Or.slept(y), Or.slept(x)], (Lo.ones_of(Nat.is_eq(Ps.tire(x), 60n), False{}, g, 0n, {==}), Unit{}), {==}), A.le_refl(Or.slept(Lo.nap(O)))), (vs, (vc, (vk, (vu, (vw, (vh, (ve, (vm, (vn, vd))))))))))))

def vis_5(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +C1: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, inv: Inv(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, 1n+f, s, c, p, tn, S, C, O, x, y, done, 5n <> todo, sold, r, lag, lagS, wk, u0, u1, u2, u3)) -> Res(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 5n, Bl.work(Bl.Mx{s, c, p, tn}, S, C, O, x, y, done, todo, sold))):
  vis_5.at(Nat.is_eq(Ps.tire(x), 60n), tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, f, s, c, p, tn, S, C, O, x, y, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, inv, {==})

def vis_6.at(cc: Bool, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +C1: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, inv: Inv(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, 1n+f, s, c, p, tn, S, C, O, x, y, done, 6n <> todo, sold, r, lag, lagS, wk, u0, u1, u2, u3), +g: {Nat.is_eq(Ps.tire(y), 60n) == cc : Bool}) -> Res(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 6n, Bl.work(Bl.Mx{s, c, p, tn}, S, C, O, x, y, done, todo, sold))):
  match cc:
    case True{}:
      (vo, r0) = inv
      (vs, r1) = r0
      (vc, r2) = r1
      (vk, r3) = r2
      (vu, r4) = r3
      (vw, r5) = r4
      (vh, r6) = r5
      (ve, r7) = r6
      (vm, r8) = r7
      (vn, vd) = r8
      (St{s, c, p, tn, S, C, O, x, Ps.tire(y), done, M.swap(todo), sold, r, lag, lagS, wk, u0, u1, u2, u3}, (Se.sleep_6(tm, late, codes, t, s, c, p, tn, S, C, O, x, y, done, todo, sold, g),
        (Bo.ord_nap(6n, f, done, todo, u0, u1, u2, u3, u0, u1, u2, u3, Or.awake(Lo.nap(S)), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), naps(S, C, O, x, y), Or.slept(Lo.nap(O)), naps(S, C, O, x, Ps.tire(y)), Or.slept(Lo.nap(O)), vo, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{5n}}}}}}}, [T.Claim{T.V{4n}, T.K{1n}}], [Or.slept(Lo.nap(S)), Or.slept(Lo.nap(C)), Or.slept(Lo.nap(O)), Or.slept(x), Or.slept(Ps.tire(y)), Or.slept(y)], (Lo.slept_most(Nat.is_eq(Ps.tire(y), 60n)), Unit{}), {==}), A.le_succ(Or.slept(Lo.nap(O)))), (vs, (vc, (vk, (vu, (vw, (vh, (ve, (vm, (vn, vd))))))))))))
    case False{}:
      (vo, r0) = inv
      (vs, r1) = r0
      (vc, r2) = r1
      (vk, r3) = r2
      (vu, r4) = r3
      (vw, r5) = r4
      (vh, r6) = r5
      (ve, r7) = r6
      (vm, r8) = r7
      (vn, vd) = r8
      (St{s, c, p, tn, S, C, O, x, Ps.tire(y), 6n <> done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3}, (Se.idle_6(tm, late, codes, t, s, c, p, tn, S, C, O, x, y, done, todo, sold, g),
        (ord_less(f, 6n <> done, todo, u0, u1, u2, u3, Or.awake(Lo.nap(S)), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), naps(S, C, O, x, y), Or.slept(Lo.nap(O)), naps(S, C, O, x, Ps.tire(y)), Or.slept(Lo.nap(O)), Bo.ord_go(6n, f, done, todo, u0, u1, u2, u3, u0, u1, u2, u3, Or.awake(Lo.nap(S)), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), naps(S, C, O, x, y), Or.slept(Lo.nap(O)), vo, {==}, {==}, {==}, {==}, {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{5n}}}}}}, [T.Claim{T.V{4n}, T.K{0n}}], [Or.slept(Lo.nap(S)), Or.slept(Lo.nap(C)), Or.slept(Lo.nap(O)), Or.slept(x), Or.slept(Ps.tire(y)), Or.slept(y)], (Lo.ones_of(Nat.is_eq(Ps.tire(y), 60n), False{}, g, 0n, {==}), Unit{}), {==}), A.le_refl(Or.slept(Lo.nap(O)))), (vs, (vc, (vk, (vu, (vw, (vh, (ve, (vm, (vn, vd))))))))))))

def vis_6(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +C1: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, inv: Inv(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, 1n+f, s, c, p, tn, S, C, O, x, y, done, 6n <> todo, sold, r, lag, lagS, wk, u0, u1, u2, u3)) -> Res(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 6n, Bl.work(Bl.Mx{s, c, p, tn}, S, C, O, x, y, done, todo, sold))):
  vis_6.at(Nat.is_eq(Ps.tire(y), 60n), tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, f, s, c, p, tn, S, C, O, x, y, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, inv, {==})

# ---- What the order says ----

def seat_0(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +v1: Nat, +v2: Nat, +v3: Nat, +s: Nat, +o: Nat, h: Bo.Ord(f, done, todo, u0, u1, u2, u3, v1, v2, v3, s, o)) -> Or.Seat(Tu.Of{0n}, done, todo, 1n, u0):
  (h0, r0) = h
  h0

def seat_1(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +v1: Nat, +v2: Nat, +v3: Nat, +s: Nat, +o: Nat, h: Bo.Ord(f, done, todo, u0, u1, u2, u3, v1, v2, v3, s, o)) -> Or.Seat(Tu.Of{1n}, done, todo, v1, u1):
  (h0, r0) = h
  (h1, r1) = r0
  h1

def seat_2(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +v1: Nat, +v2: Nat, +v3: Nat, +s: Nat, +o: Nat, h: Bo.Ord(f, done, todo, u0, u1, u2, u3, v1, v2, v3, s, o)) -> Or.Seat(Tu.Of{2n}, done, todo, v2, u2):
  (h0, r0) = h
  (h1, r1) = r0
  (h2, r2) = r1
  h2

def seat_3(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +v1: Nat, +v2: Nat, +v3: Nat, +s: Nat, +o: Nat, h: Bo.Ord(f, done, todo, u0, u1, u2, u3, v1, v2, v3, s, o)) -> Or.Seat(Tu.Of{3n}, done, todo, v3, u3):
  (h0, r0) = h
  (h1, r1) = r0
  (h2, r2) = r1
  (h3, r3) = r2
  h3

def seat_of_0(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +C1: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, inv: Inv(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, f, s, c, p, tn, S, C, O, x, y, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3)) -> Or.Seat(Tu.Of{0n}, done, todo, Or.awake(0n), u0):
  (vo, r0) = inv
  (vs, r1) = r0
  (vc, r2) = r1
  (vk, r3) = r2
  (vu, r4) = r3
  (vw, r5) = r4
  (vh, r6) = r5
  (ve, r7) = r6
  (vm, r8) = r7
  (vn, vd) = r8
  seat_0(f, done, todo, u0, u1, u2, u3, Or.awake(Lo.nap(S)), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), naps(S, C, O, x, y), Or.slept(Lo.nap(O)), vo)

def behind(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +C1: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, inv: Inv(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, f, s, c, p, tn, S, C, O, x, y, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3)) -> T.Le(lag, Nat.add(top, N)):
  (vo, r0) = inv
  (vs, r1) = r0
  (vc, r2) = r1
  (vk, r3) = r2
  (vu, r4) = r3
  (vw, r5) = r4
  (vh, r6) = r5
  (ve, r7) = r6
  (vm, r8) = r7
  (vn, vd) = r8
  Lo.late_most(u0, N, lag, top, vw, Lo.seat_most(Tu.Of{0n}, done, todo, 1n, u0, 1n, seat_0(f, done, todo, u0, u1, u2, u3, Or.awake(Lo.nap(S)), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), naps(S, C, O, x, y), Or.slept(Lo.nap(O)), vo), {==}))

# ---- Block 1 ----

def dry_1.at(cc: Bool, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +C1: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +mS: Nat, +mO: Nat, +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fD: T.Le(N, D), +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, q)), +f5: T.Le(Nat.mul(mS, N), Nat.mul(5n, q)), +f4: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(16n, q), C1)), +f9: T.Le(Nat.add(Nat.mul(0n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(79n, D), C1))), top), +fq: T.Le(Nat.mul(1n, q), Nat.mul(80n, D)), +fV: T.Le(Nat.mul(80n, D), V), +fO: T.Le(mO, 79n), +f: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +low: U32, +n: Nat, inv: Inv(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, 1n+f, s, c, p, tn, On.Bt{Li.P0{}, low, n}, C, O, x, y, done, 1n <> todo, sold, r, lag, lagS, wk, u0, u1, u2, u3), +g: {Nat.is_eq(1n+n, 60n) == cc : Bool}, +o1: {Nat.is_eq(n, 60n) == False{} : Bool}, +o2: {u1 == 1n : Nat}, +le: T.Le(1n+n, 60n)) -> Res(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 1n, Bl.work(Bl.Mx{s, c, p, tn}, On.Bt{Li.P0{}, low, n}, C, O, x, y, done, todo, sold))):
  match cc:
    case True{}:
      (vo, r0) = inv
      (vs, r1) = r0
      (vc, r2) = r1
      (vk, r3) = r2
      (vu, r4) = r3
      (vw, r5) = r4
      (vh, r6) = r5
      (ve, r7) = r6
      (vm, r8) = r7
      (vn, vd) = r8
      (St{s, c, p, tn, On.Bt{Li.P0{}, M.one(), 1n+n}, C, O, x, y, done, M.swap(todo), sold, r, lag, lagS, wk, u0, 0n, u2, u3}, (Se.sleep_1(tm, late, codes, t, s, c, p, tn, C, O, x, y, done, todo, sold, low, n, A.lt_of_succ_le(n, 60n, le), g),
        (Bo.ord_nap(1n, f, done, todo, u0, u1, u2, u3, u0, 0n, u2, u3, Or.awake(Lo.nap(On.Bt{Li.P0{}, low, n})), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), Or.awake(Lo.nap(On.Bt{Li.P0{}, M.one(), 1n+n})), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), naps(On.Bt{Li.P0{}, low, n}, C, O, x, y), Or.slept(Lo.nap(O)), naps(On.Bt{Li.P0{}, M.one(), 1n+n}, C, O, x, y), Or.slept(Lo.nap(O)), vo, {==}, o2, {==}, {==}, {==}, {==}, Lo.awake_off(n, 1n+n, o1, g), {==}, {==}, T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Plus{T.K{1n}, T.Plus{T.V{5n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}}, [T.Claim{T.V{0n}, T.K{1n}}], [Or.slept(Lo.nap(On.Bt{Li.P0{}, M.one(), 1n+n})), Or.slept(Lo.nap(C)), Or.slept(Lo.nap(O)), Or.slept(x), Or.slept(y), Or.slept(Lo.nap(On.Bt{Li.P0{}, low, n}))], (Lo.slept_most(Nat.is_eq(1n+n, 60n)), Unit{}), {==}), A.le_succ(Or.slept(Lo.nap(O)))), (In.in_nap(rsS, N, q, C1, E0, Nat.mul(r, D), lag, s, 0n, low, n, 1n+n, fE0, (%o2 : In.In(rsS, N, q, C1, E0, Nat.mul(r, D), lag, s, _, Li.P0{}, low, n); vs), iS, jS, le), (vc, (vk, (vu, (vw, (vh, (ve, (vm, (vn, vd))))))))))))
    case False{}:
      (vo, r0) = inv
      (vs, r1) = r0
      (vc, r2) = r1
      (vk, r3) = r2
      (vu, r4) = r3
      (vw, r5) = r4
      (vh, r6) = r5
      (ve, r7) = r6
      (vm, r8) = r7
      (vn, vd) = r8
      (St{s, c, p, tn, On.Bt{Li.P0{}, M.one(), 1n+n}, C, O, x, y, 1n <> done, todo, sold, r, lag, lagS, wk, u0, 0n, u2, u3}, (Se.idle_1(tm, late, codes, t, s, c, p, tn, C, O, x, y, done, todo, sold, low, n, A.lt_of_succ_le(n, 60n, le), g),
        ((%Lo.awake_as(n, Lo.nap(On.Bt{Li.P0{}, M.one(), 1n+n}), False{}, o1, g) : Bo.Ord(f, 1n <> done, todo, u0, 0n, u2, u3, _, Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), naps(On.Bt{Li.P0{}, M.one(), 1n+n}, C, O, x, y), Or.slept(Lo.nap(O))); ord_less(f, 1n <> done, todo, u0, 0n, u2, u3, Or.awake(Lo.nap(On.Bt{Li.P0{}, low, n})), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), naps(On.Bt{Li.P0{}, low, n}, C, O, x, y), Or.slept(Lo.nap(O)), naps(On.Bt{Li.P0{}, M.one(), 1n+n}, C, O, x, y), Or.slept(Lo.nap(O)), Bo.ord_go(1n, f, done, todo, u0, u1, u2, u3, u0, 0n, u2, u3, Or.awake(Lo.nap(On.Bt{Li.P0{}, low, n})), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), naps(On.Bt{Li.P0{}, low, n}, C, O, x, y), Or.slept(Lo.nap(O)), vo, {==}, o2, {==}, {==}, {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Plus{T.V{5n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, [T.Claim{T.V{0n}, T.K{0n}}], [Or.slept(Lo.nap(On.Bt{Li.P0{}, M.one(), 1n+n})), Or.slept(Lo.nap(C)), Or.slept(Lo.nap(O)), Or.slept(x), Or.slept(y), Or.slept(Lo.nap(On.Bt{Li.P0{}, low, n}))], (Lo.ones_of(Nat.is_eq(Lo.nap(On.Bt{Li.P0{}, M.one(), 1n+n}), 60n), False{}, g, 0n, {==}), Unit{}), {==}), A.le_refl(Or.slept(Lo.nap(O))))), (In.in_nap(rsS, N, q, C1, E0, Nat.mul(r, D), lag, s, 0n, low, n, 1n+n, fE0, (%o2 : In.In(rsS, N, q, C1, E0, Nat.mul(r, D), lag, s, _, Li.P0{}, low, n); vs), iS, jS, le), (vc, (vk, (vu, (vw, (vh, (ve, (vm, (vn, vd))))))))))))

def dry_1.go(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +C1: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +mS: Nat, +mO: Nat, +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fD: T.Le(N, D), +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, q)), +f5: T.Le(Nat.mul(mS, N), Nat.mul(5n, q)), +f4: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(16n, q), C1)), +f9: T.Le(Nat.add(Nat.mul(0n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(79n, D), C1))), top), +fq: T.Le(Nat.mul(1n, q), Nat.mul(80n, D)), +fV: T.Le(Nat.mul(80n, D), V), +fO: T.Le(mO, 79n), +f: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +low: U32, +n: Nat, inv: Inv(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, 1n+f, s, c, p, tn, On.Bt{Li.P0{}, low, n}, C, O, x, y, done, 1n <> todo, sold, r, lag, lagS, wk, u0, u1, u2, u3), own: M.Both({Nat.is_eq(n, 60n) == False{} : Bool}, {u1 == 1n : Nat}), +l2: T.Le(n, 60n)) -> Res(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 1n, Bl.work(Bl.Mx{s, c, p, tn}, On.Bt{Li.P0{}, low, n}, C, O, x, y, done, todo, sold))):
  (+o1, +o2) = own
  dry_1.at(Nat.is_eq(1n+n, 60n), tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, mS, mO, okS, okO, iS, iO, jS, jO, fD, fE0, fE1, f5, f4, f9, fq, fV, fO, f, s, c, p, tn, C, O, x, y, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, low, n, inv, {==}, o1, o2, Lo.below(n, 60n, l2, o1))

def seat_of_1(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +C1: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, inv: Inv(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, f, s, c, p, tn, S, C, O, x, y, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3)) -> Or.Seat(Tu.Of{1n}, done, todo, Or.awake(Lo.nap(S)), u1):
  (vo, r0) = inv
  (vs, r1) = r0
  (vc, r2) = r1
  (vk, r3) = r2
  (vu, r4) = r3
  (vw, r5) = r4
  (vh, r6) = r5
  (ve, r7) = r6
  (vm, r8) = r7
  (vn, vd) = r8
  seat_1(f, done, todo, u0, u1, u2, u3, Or.awake(Lo.nap(S)), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), naps(S, C, O, x, y), Or.slept(Lo.nap(O)), vo)

def in_of_1(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +C1: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, inv: Inv(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, f, s, c, p, tn, S, C, O, x, y, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3)) -> Lo.In_b(S, rsS, N, q, C1, E0, Nat.mul(r, D), lag, s, u1):
  (vo, r0) = inv
  (vs, r1) = r0
  (vc, r2) = r1
  (vk, r3) = r2
  (vu, r4) = r3
  (vw, r5) = r4
  (vh, r6) = r5
  (ve, r7) = r6
  (vm, r8) = r7
  (vn, vd) = r8
  vs

def dry_1(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +C1: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +mS: Nat, +mO: Nat, +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fD: T.Le(N, D), +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, q)), +f5: T.Le(Nat.mul(mS, N), Nat.mul(5n, q)), +f4: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(16n, q), C1)), +f9: T.Le(Nat.add(Nat.mul(0n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(79n, D), C1))), top), +fq: T.Le(Nat.mul(1n, q), Nat.mul(80n, D)), +fV: T.Le(Nat.mul(80n, D), V), +fO: T.Le(mO, 79n), +f: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +low: U32, +n: Nat, +inv: Inv(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, 1n+f, s, c, p, tn, On.Bt{Li.P0{}, low, n}, C, O, x, y, done, 1n <> todo, sold, r, lag, lagS, wk, u0, u1, u2, u3)) -> Res(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 1n, Bl.work(Bl.Mx{s, c, p, tn}, On.Bt{Li.P0{}, low, n}, C, O, x, y, done, todo, sold))):
  dry_1.go(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, mS, mO, okS, okO, iS, iO, jS, jO, fD, fE0, fE1, f5, f4, f9, fq, fV, fO, f, s, c, p, tn, C, O, x, y, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, low, n, inv,
    Or.seat_own(1n, done, todo, n, u1, seat_of_1(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, 1n+f, s, c, p, tn, On.Bt{Li.P0{}, low, n}, C, O, x, y, done, 1n <> todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, inv), {==}),
    Lo.dry_le(rsS, N, q, C1, E0, Nat.mul(r, D), lag, s, u1, low, n, in_of_1(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, 1n+f, s, c, p, tn, On.Bt{Li.P0{}, low, n}, C, O, x, y, done, 1n <> todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, inv)))

def wet_1.end(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +C1: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +mS: Nat, +mO: Nat, +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fD: T.Le(N, D), +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, q)), +f5: T.Le(Nat.mul(mS, N), Nat.mul(5n, q)), +f4: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(16n, q), C1)), +f9: T.Le(Nat.add(Nat.mul(0n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(79n, D), C1))), top), +fq: T.Le(Nat.mul(1n, q), Nat.mul(80n, D)), +fV: T.Le(Nat.mul(80n, D), V), +fO: T.Le(mO, 79n), +f: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +b: Li.Pos, +low: U32, +n: Nat, inv: Inv(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, 1n+f, s, c, p, tn, On.Bt{b, low, n}, C, O, x, y, done, 1n <> todo, sold, r, lag, lagS, wk, u0, u1, u2, u3), +o1: {Nat.is_eq(n, 60n) == False{} : Bool}, +o2: {u1 == 1n : Nat}, +v: Li.Slid, +st2: Nat, +h: {G.roll(Li.load(0n, b), n, On.slow(), M.one(), Se.parts(tm, late, codes), t, On.lane(1n, 0n, Game.East{}), Bl.work(Bl.Mx{s, c, p, tn}, On.Bt{b, low, n}, C, O, x, y, done, todo, sold)) == G.Moved{Li.cell_of(0n, v), Bl.work(Bl.Mx{st2, c, p, tn}, On.Bt{b, low, n}, C, O, x, y, done, todo, sold)} : G.Moved},
  +i2: In.In_s(v, rsS, N, q, C1, E0, Nat.mul(r, D), lag, st2, 0n)) -> Res(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 1n, Bl.work(Bl.Mx{s, c, p, tn}, On.Bt{b, low, n}, C, O, x, y, done, todo, sold))):
  (vo, r0) = inv
  (vs, r1) = r0
  (vc, r2) = r1
  (vk, r3) = r2
  (vu, r4) = r3
  (vw, r5) = r4
  (vh, r6) = r5
  (ve, r7) = r6
  (vm, r8) = r7
  (vn, vd) = r8
  (St{st2, c, p, tn, Ps.bt(v), C, O, x, y, 1n <> done, todo, sold, r, lag, lagS, wk, u0, 0n, u2, u3}, (Se.rolls_1(tm, late, codes, t, s, c, p, tn, C, O, x, y, done, todo, sold, b, low, n, v, st2, c, sold, h),
    ((%Lo.awake_as(n, Lo.nap(Ps.bt(v)), False{}, o1, Lo.slid_nap(v)) : Bo.Ord(f, 1n <> done, todo, u0, 0n, u2, u3, _, Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), naps(Ps.bt(v), C, O, x, y), Or.slept(Lo.nap(O))); ord_less(f, 1n <> done, todo, u0, 0n, u2, u3, Or.awake(Lo.nap(On.Bt{b, low, n})), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), naps(On.Bt{b, low, n}, C, O, x, y), Or.slept(Lo.nap(O)), naps(Ps.bt(v), C, O, x, y), Or.slept(Lo.nap(O)), Bo.ord_go(1n, f, done, todo, u0, u1, u2, u3, u0, 0n, u2, u3, Or.awake(Lo.nap(On.Bt{b, low, n})), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), naps(On.Bt{b, low, n}, C, O, x, y), Or.slept(Lo.nap(O)), vo, {==}, o2, {==}, {==}, {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Plus{T.V{5n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, [T.Claim{T.V{0n}, T.K{0n}}], [Or.slept(Lo.nap(Ps.bt(v))), Or.slept(Lo.nap(C)), Or.slept(Lo.nap(O)), Or.slept(x), Or.slept(y), Or.slept(Lo.nap(On.Bt{b, low, n}))], (Lo.ones_of(Nat.is_eq(Lo.nap(Ps.bt(v)), 60n), False{}, Lo.slid_nap(v), 0n, {==}), Unit{}), {==}), A.le_refl(Or.slept(Lo.nap(O))))), (Lo.slid_b(v, rsS, N, q, C1, E0, Nat.mul(r, D), lag, st2, 0n, i2), (vc, (vk, (vu, (vw, (vh, (ve, (vm, (vn, vd))))))))))))

def wet_1.at(c1: Bool, c2: Bool, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +C1: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +mS: Nat, +mO: Nat, +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fD: T.Le(N, D), +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, q)), +f5: T.Le(Nat.mul(mS, N), Nat.mul(5n, q)), +f4: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(16n, q), C1)), +f9: T.Le(Nat.add(Nat.mul(0n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(79n, D), C1))), top), +fq: T.Le(Nat.mul(1n, q), Nat.mul(80n, D)), +fV: T.Le(Nat.mul(80n, D), V), +fO: T.Le(mO, 79n), +f: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +b: Li.Pos, +low: U32, +n: Nat, inv: Inv(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, 1n+f, s, c, p, tn, On.Bt{b, low, n}, C, O, x, y, done, 1n <> todo, sold, r, lag, lagS, wk, u0, u1, u2, u3), +o1: {Nat.is_eq(n, 60n) == False{} : Bool}, +o2: {u1 == 1n : Nat}, +so: M.Yes(Li.some(b)), +ii: In.In(rsS, N, q, C1, E0, Nat.mul(r, D), lag, s, 1n, b, low, n), +e1: {Li.at_end(b, On.slow()) == c1 : Bool}, +e2: {Nat.is_lt(s, 10n) == c2 : Bool}, +tt: T.Le(lag, Nat.add(top, N))) -> Res(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 1n, Bl.work(Bl.Mx{s, c, p, tn}, On.Bt{b, low, n}, C, O, x, y, done, todo, sold))):
  match c1 c2:
    case False{} c2:
      wet_1.end(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, mS, mO, okS, okO, iS, iO, jS, jO, fD, fE0, fE1, f5, f4, f9, fq, fV, fO, f, s, c, p, tn, C, O, x, y, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, b, low, n, inv, o1, o2, Li.stay(b, On.slow()), s, Li.roll_stay(b, 0n, n, On.slow(), Se.parts(tm, late, codes), t, On.lane(1n, 0n, Game.East{}), Bl.work(Bl.Mx{s, c, p, tn}, On.Bt{b, low, n}, C, O, x, y, done, todo, sold), so, (%Equal.sym(Bool, Li.at_end(b, On.slow()), False{}, e1) : M.Yes(Bool.not(_) || Bool.not(Li.is_given(Li.offer(0n, Se.parts(tm, late, codes), t, On.lane(1n, 0n, Game.East{}), Bl.work(Bl.Mx{s, c, p, tn}, On.Bt{b, low, n}, C, O, x, y, done, todo, sold))))); {==})),
        In.in_on(rsS, On.slow(), mS, okS, N, q, C1, E0, Nat.mul(r, D), lag, s, 0n, b, low, n, fE0, ii, e1))
    case True{} False{}:
      wet_1.end(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, mS, mO, okS, okO, iS, iO, jS, jO, fD, fE0, fE1, f5, f4, f9, fq, fV, fO, f, s, c, p, tn, C, O, x, y, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, b, low, n, inv, o1, o2, Li.stay(b, On.slow()), s, Li.roll_stay(b, 0n, n, On.slow(), Se.parts(tm, late, codes), t, On.lane(1n, 0n, Game.East{}), Bl.work(Bl.Mx{s, c, p, tn}, On.Bt{b, low, n}, C, O, x, y, done, todo, sold), so, (%Equal.sym(Maybe<&2, G.Work>, Li.offer(0n, Se.parts(tm, late, codes), t, On.lane(1n, 0n, Game.East{}), Bl.work(Bl.Mx{s, c, p, tn}, On.Bt{b, low, n}, C, O, x, y, done, todo, sold)), None{}, Bl.offer_spore.at(False{}, s, c, p, tn, On.Bt{b, low, n}, C, O, x, y, late, Be.gain(tm), Be.full(tm), Se.near(codes), t, done, todo, sold, e2)) : M.Yes(Bool.not(Li.at_end(b, On.slow())) || Bool.not(Li.is_given(_))); Lo.or_right(Bool.not(Li.at_end(b, On.slow())), True{}, {==}))),
        In.in_held(rsS, On.slow(), mS, okS, N, q, C1, E0, Nat.mul(r, D), lag, s, 0n, b, low, n, ii, so, Lo.not_ten(s, 10n, e2), top, tt, f5, f4))
    case True{} True{}:
      wet_1.end(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, mS, mO, okS, okO, iS, iO, jS, jO, fD, fE0, fE1, f5, f4, f9, fq, fV, fO, f, s, c, p, tn, C, O, x, y, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, b, low, n, inv, o1, o2, Li.pass(b, On.slow()), 1n+s, Li.roll_pass(b, 0n, n, On.slow(), Se.parts(tm, late, codes), t, On.lane(1n, 0n, Game.East{}), Bl.work(Bl.Mx{s, c, p, tn}, On.Bt{b, low, n}, C, O, x, y, done, todo, sold), Bl.work(Bl.Mx{1n+s, c, p, tn}, On.Bt{b, low, n}, C, O, x, y, done, todo, sold), so, Lo.two_of(rsS, On.slow(), mS, True{}, okS, N, q, C1, E0, Nat.mul(r, D), lag, s, 1n, b, low, n, ii), e1, Bl.offer_spore.at(True{}, s, c, p, tn, On.Bt{b, low, n}, C, O, x, y, late, Be.gain(tm), Be.full(tm), Se.near(codes), t, done, todo, sold, e2)),
        In.in_pass(rsS, On.slow(), mS, okS, N, q, C1, E0, Nat.mul(r, D), lag, s, 0n, b, low, n, fE0, ii, so, e1))

def wet_1.go(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +C1: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +mS: Nat, +mO: Nat, +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fD: T.Le(N, D), +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, q)), +f5: T.Le(Nat.mul(mS, N), Nat.mul(5n, q)), +f4: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(16n, q), C1)), +f9: T.Le(Nat.add(Nat.mul(0n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(79n, D), C1))), top), +fq: T.Le(Nat.mul(1n, q), Nat.mul(80n, D)), +fV: T.Le(Nat.mul(80n, D), V), +fO: T.Le(mO, 79n), +f: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +b: Li.Pos, +low: U32, +n: Nat, +inv: Inv(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, 1n+f, s, c, p, tn, On.Bt{b, low, n}, C, O, x, y, done, 1n <> todo, sold, r, lag, lagS, wk, u0, u1, u2, u3), own: M.Both({Nat.is_eq(n, 60n) == False{} : Bool}, {u1 == 1n : Nat}), +so: M.Yes(Li.some(b)), +ii: In.In(rsS, N, q, C1, E0, Nat.mul(r, D), lag, s, u1, b, low, n)) -> Res(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 1n, Bl.work(Bl.Mx{s, c, p, tn}, On.Bt{b, low, n}, C, O, x, y, done, todo, sold))):
  (+o1, +o2) = own
  wet_1.at(Li.at_end(b, On.slow()), Nat.is_lt(s, 10n), tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, mS, mO, okS, okO, iS, iO, jS, jO, fD, fE0, fE1, f5, f4, f9, fq, fV, fO, f, s, c, p, tn, C, O, x, y, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, b, low, n, inv, o1, o2, so, (%o2 : In.In(rsS, N, q, C1, E0, Nat.mul(r, D), lag, s, _, b, low, n); ii), {==}, {==}, behind(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, 1n+f, s, c, p, tn, On.Bt{b, low, n}, C, O, x, y, done, 1n <> todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, inv))

def wet_1(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +C1: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +mS: Nat, +mO: Nat, +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fD: T.Le(N, D), +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, q)), +f5: T.Le(Nat.mul(mS, N), Nat.mul(5n, q)), +f4: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(16n, q), C1)), +f9: T.Le(Nat.add(Nat.mul(0n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(79n, D), C1))), top), +fq: T.Le(Nat.mul(1n, q), Nat.mul(80n, D)), +fV: T.Le(Nat.mul(80n, D), V), +fO: T.Le(mO, 79n), +f: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +b: Li.Pos, +low: U32, +n: Nat, +inv: Inv(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, 1n+f, s, c, p, tn, On.Bt{b, low, n}, C, O, x, y, done, 1n <> todo, sold, r, lag, lagS, wk, u0, u1, u2, u3), +so: M.Yes(Li.some(b))) -> Res(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 1n, Bl.work(Bl.Mx{s, c, p, tn}, On.Bt{b, low, n}, C, O, x, y, done, todo, sold))):
  wet_1.go(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, mS, mO, okS, okO, iS, iO, jS, jO, fD, fE0, fE1, f5, f4, f9, fq, fV, fO, f, s, c, p, tn, C, O, x, y, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, b, low, n, inv,
    Or.seat_own(1n, done, todo, n, u1, seat_of_1(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, 1n+f, s, c, p, tn, On.Bt{b, low, n}, C, O, x, y, done, 1n <> todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, inv), {==}), so, in_of_1(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, 1n+f, s, c, p, tn, On.Bt{b, low, n}, C, O, x, y, done, 1n <> todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, inv))

def vis_1(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +C1: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +mS: Nat, +mO: Nat, +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fD: T.Le(N, D), +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, q)), +f5: T.Le(Nat.mul(mS, N), Nat.mul(5n, q)), +f4: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(16n, q), C1)), +f9: T.Le(Nat.add(Nat.mul(0n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(79n, D), C1))), top), +fq: T.Le(Nat.mul(1n, q), Nat.mul(80n, D)), +fV: T.Le(Nat.mul(80n, D), V), +fO: T.Le(mO, 79n), +f: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +inv: Inv(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, 1n+f, s, c, p, tn, S, C, O, x, y, done, 1n <> todo, sold, r, lag, lagS, wk, u0, u1, u2, u3)) -> Res(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 1n, Bl.work(Bl.Mx{s, c, p, tn}, S, C, O, x, y, done, todo, sold))):
  match S:
    case On.Bt{Li.P0{}, +low, +n}:
      dry_1(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, mS, mO, okS, okO, iS, iO, jS, jO, fD, fE0, fE1, f5, f4, f9, fq, fV, fO, f, s, c, p, tn, C, O, x, y, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, low, n, inv)
    case On.Bt{Li.P1{+h0}, +low, +n}:
      wet_1(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, mS, mO, okS, okO, iS, iO, jS, jO, fD, fE0, fE1, f5, f4, f9, fq, fV, fO, f, s, c, p, tn, C, O, x, y, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, Li.P1{h0}, low, n, inv, {==})
    case On.Bt{Li.P2{+h0, +h1}, +low, +n}:
      wet_1(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, mS, mO, okS, okO, iS, iO, jS, jO, fD, fE0, fE1, f5, f4, f9, fq, fV, fO, f, s, c, p, tn, C, O, x, y, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, Li.P2{h0, h1}, low, n, inv, {==})
    case On.Bt{Li.P3{+h0, +h1, +h2}, +low, +n}:
      wet_1(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, mS, mO, okS, okO, iS, iO, jS, jO, fD, fE0, fE1, f5, f4, f9, fq, fV, fO, f, s, c, p, tn, C, O, x, y, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, Li.P3{h0, h1, h2}, low, n, inv, {==})

# ---- Block 2 ----

def dry_2.at(cc: Bool, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +C1: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +mS: Nat, +mO: Nat, +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fD: T.Le(N, D), +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, q)), +f5: T.Le(Nat.mul(mS, N), Nat.mul(5n, q)), +f4: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(16n, q), C1)), +f9: T.Le(Nat.add(Nat.mul(0n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(79n, D), C1))), top), +fq: T.Le(Nat.mul(1n, q), Nat.mul(80n, D)), +fV: T.Le(Nat.mul(80n, D), V), +fO: T.Le(mO, 79n), +f: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +low: U32, +n: Nat, inv: Inv(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, 1n+f, s, c, p, tn, S, On.Bt{Li.P0{}, low, n}, O, x, y, done, 2n <> todo, sold, r, lag, lagS, wk, u0, u1, u2, u3), +g: {Nat.is_eq(1n+n, 60n) == cc : Bool}, +o1: {Nat.is_eq(n, 60n) == False{} : Bool}, +o2: {u2 == 1n : Nat}, +le: T.Le(1n+n, 60n)) -> Res(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 2n, Bl.work(Bl.Mx{s, c, p, tn}, S, On.Bt{Li.P0{}, low, n}, O, x, y, done, todo, sold))):
  match cc:
    case True{}:
      (vo, r0) = inv
      (vs, r1) = r0
      (vc, r2) = r1
      (vk, r3) = r2
      (vu, r4) = r3
      (vw, r5) = r4
      (vh, r6) = r5
      (ve, r7) = r6
      (vm, r8) = r7
      (vn, vd) = r8
      (St{s, c, p, tn, S, On.Bt{Li.P0{}, M.one(), 1n+n}, O, x, y, done, M.swap(todo), sold, r, lag, lagS, wk, u0, u1, 0n, u3}, (Se.sleep_2(tm, late, codes, t, s, c, p, tn, S, O, x, y, done, todo, sold, low, n, A.lt_of_succ_le(n, 60n, le), g),
        (Bo.ord_nap(2n, f, done, todo, u0, u1, u2, u3, u0, u1, 0n, u3, Or.awake(Lo.nap(S)), Or.awake(Lo.nap(On.Bt{Li.P0{}, low, n})), Or.awake(Lo.nap(O)), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(On.Bt{Li.P0{}, M.one(), 1n+n})), Or.awake(Lo.nap(O)), naps(S, On.Bt{Li.P0{}, low, n}, O, x, y), Or.slept(Lo.nap(O)), naps(S, On.Bt{Li.P0{}, M.one(), 1n+n}, O, x, y), Or.slept(Lo.nap(O)), vo, {==}, {==}, o2, {==}, {==}, {==}, {==}, Lo.awake_off(n, 1n+n, o1, g), {==}, T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{5n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}}, [T.Claim{T.V{1n}, T.K{1n}}], [Or.slept(Lo.nap(S)), Or.slept(Lo.nap(On.Bt{Li.P0{}, M.one(), 1n+n})), Or.slept(Lo.nap(O)), Or.slept(x), Or.slept(y), Or.slept(Lo.nap(On.Bt{Li.P0{}, low, n}))], (Lo.slept_most(Nat.is_eq(1n+n, 60n)), Unit{}), {==}), A.le_succ(Or.slept(Lo.nap(O)))), (vs, (In.in_nap(rsS, N, q, C1, E1, Nat.mul(r, D), lag, c, 0n, low, n, 1n+n, fE1, (%o2 : In.In(rsS, N, q, C1, E1, Nat.mul(r, D), lag, c, _, Li.P0{}, low, n); vc), iS, jS, le), (vk, (vu, (vw, (vh, (ve, (vm, (vn, vd))))))))))))
    case False{}:
      (vo, r0) = inv
      (vs, r1) = r0
      (vc, r2) = r1
      (vk, r3) = r2
      (vu, r4) = r3
      (vw, r5) = r4
      (vh, r6) = r5
      (ve, r7) = r6
      (vm, r8) = r7
      (vn, vd) = r8
      (St{s, c, p, tn, S, On.Bt{Li.P0{}, M.one(), 1n+n}, O, x, y, 2n <> done, todo, sold, r, lag, lagS, wk, u0, u1, 0n, u3}, (Se.idle_2(tm, late, codes, t, s, c, p, tn, S, O, x, y, done, todo, sold, low, n, A.lt_of_succ_le(n, 60n, le), g),
        ((%Lo.awake_as(n, Lo.nap(On.Bt{Li.P0{}, M.one(), 1n+n}), False{}, o1, g) : Bo.Ord(f, 2n <> done, todo, u0, u1, 0n, u3, Or.awake(Lo.nap(S)), _, Or.awake(Lo.nap(O)), naps(S, On.Bt{Li.P0{}, M.one(), 1n+n}, O, x, y), Or.slept(Lo.nap(O))); ord_less(f, 2n <> done, todo, u0, u1, 0n, u3, Or.awake(Lo.nap(S)), Or.awake(Lo.nap(On.Bt{Li.P0{}, low, n})), Or.awake(Lo.nap(O)), naps(S, On.Bt{Li.P0{}, low, n}, O, x, y), Or.slept(Lo.nap(O)), naps(S, On.Bt{Li.P0{}, M.one(), 1n+n}, O, x, y), Or.slept(Lo.nap(O)), Bo.ord_go(2n, f, done, todo, u0, u1, u2, u3, u0, u1, 0n, u3, Or.awake(Lo.nap(S)), Or.awake(Lo.nap(On.Bt{Li.P0{}, low, n})), Or.awake(Lo.nap(O)), naps(S, On.Bt{Li.P0{}, low, n}, O, x, y), Or.slept(Lo.nap(O)), vo, {==}, {==}, o2, {==}, {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Plus{T.V{0n}, T.Plus{T.V{5n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, [T.Claim{T.V{1n}, T.K{0n}}], [Or.slept(Lo.nap(S)), Or.slept(Lo.nap(On.Bt{Li.P0{}, M.one(), 1n+n})), Or.slept(Lo.nap(O)), Or.slept(x), Or.slept(y), Or.slept(Lo.nap(On.Bt{Li.P0{}, low, n}))], (Lo.ones_of(Nat.is_eq(Lo.nap(On.Bt{Li.P0{}, M.one(), 1n+n}), 60n), False{}, g, 0n, {==}), Unit{}), {==}), A.le_refl(Or.slept(Lo.nap(O))))), (vs, (In.in_nap(rsS, N, q, C1, E1, Nat.mul(r, D), lag, c, 0n, low, n, 1n+n, fE1, (%o2 : In.In(rsS, N, q, C1, E1, Nat.mul(r, D), lag, c, _, Li.P0{}, low, n); vc), iS, jS, le), (vk, (vu, (vw, (vh, (ve, (vm, (vn, vd))))))))))))

def dry_2.go(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +C1: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +mS: Nat, +mO: Nat, +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fD: T.Le(N, D), +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, q)), +f5: T.Le(Nat.mul(mS, N), Nat.mul(5n, q)), +f4: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(16n, q), C1)), +f9: T.Le(Nat.add(Nat.mul(0n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(79n, D), C1))), top), +fq: T.Le(Nat.mul(1n, q), Nat.mul(80n, D)), +fV: T.Le(Nat.mul(80n, D), V), +fO: T.Le(mO, 79n), +f: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +low: U32, +n: Nat, inv: Inv(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, 1n+f, s, c, p, tn, S, On.Bt{Li.P0{}, low, n}, O, x, y, done, 2n <> todo, sold, r, lag, lagS, wk, u0, u1, u2, u3), own: M.Both({Nat.is_eq(n, 60n) == False{} : Bool}, {u2 == 1n : Nat}), +l2: T.Le(n, 60n)) -> Res(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 2n, Bl.work(Bl.Mx{s, c, p, tn}, S, On.Bt{Li.P0{}, low, n}, O, x, y, done, todo, sold))):
  (+o1, +o2) = own
  dry_2.at(Nat.is_eq(1n+n, 60n), tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, mS, mO, okS, okO, iS, iO, jS, jO, fD, fE0, fE1, f5, f4, f9, fq, fV, fO, f, s, c, p, tn, S, O, x, y, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, low, n, inv, {==}, o1, o2, Lo.below(n, 60n, l2, o1))

def seat_of_2(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +C1: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, inv: Inv(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, f, s, c, p, tn, S, C, O, x, y, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3)) -> Or.Seat(Tu.Of{2n}, done, todo, Or.awake(Lo.nap(C)), u2):
  (vo, r0) = inv
  (vs, r1) = r0
  (vc, r2) = r1
  (vk, r3) = r2
  (vu, r4) = r3
  (vw, r5) = r4
  (vh, r6) = r5
  (ve, r7) = r6
  (vm, r8) = r7
  (vn, vd) = r8
  seat_2(f, done, todo, u0, u1, u2, u3, Or.awake(Lo.nap(S)), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), naps(S, C, O, x, y), Or.slept(Lo.nap(O)), vo)

def in_of_2(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +C1: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, inv: Inv(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, f, s, c, p, tn, S, C, O, x, y, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3)) -> Lo.In_b(C, rsS, N, q, C1, E1, Nat.mul(r, D), lag, c, u2):
  (vo, r0) = inv
  (vs, r1) = r0
  (vc, r2) = r1
  (vk, r3) = r2
  (vu, r4) = r3
  (vw, r5) = r4
  (vh, r6) = r5
  (ve, r7) = r6
  (vm, r8) = r7
  (vn, vd) = r8
  vc

def dry_2(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +C1: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +mS: Nat, +mO: Nat, +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fD: T.Le(N, D), +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, q)), +f5: T.Le(Nat.mul(mS, N), Nat.mul(5n, q)), +f4: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(16n, q), C1)), +f9: T.Le(Nat.add(Nat.mul(0n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(79n, D), C1))), top), +fq: T.Le(Nat.mul(1n, q), Nat.mul(80n, D)), +fV: T.Le(Nat.mul(80n, D), V), +fO: T.Le(mO, 79n), +f: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +low: U32, +n: Nat, +inv: Inv(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, 1n+f, s, c, p, tn, S, On.Bt{Li.P0{}, low, n}, O, x, y, done, 2n <> todo, sold, r, lag, lagS, wk, u0, u1, u2, u3)) -> Res(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 2n, Bl.work(Bl.Mx{s, c, p, tn}, S, On.Bt{Li.P0{}, low, n}, O, x, y, done, todo, sold))):
  dry_2.go(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, mS, mO, okS, okO, iS, iO, jS, jO, fD, fE0, fE1, f5, f4, f9, fq, fV, fO, f, s, c, p, tn, S, O, x, y, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, low, n, inv,
    Or.seat_own(2n, done, todo, n, u2, seat_of_2(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, 1n+f, s, c, p, tn, S, On.Bt{Li.P0{}, low, n}, O, x, y, done, 2n <> todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, inv), {==}),
    Lo.dry_le(rsS, N, q, C1, E1, Nat.mul(r, D), lag, c, u2, low, n, in_of_2(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, 1n+f, s, c, p, tn, S, On.Bt{Li.P0{}, low, n}, O, x, y, done, 2n <> todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, inv)))

def wet_2.end(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +C1: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +mS: Nat, +mO: Nat, +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fD: T.Le(N, D), +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, q)), +f5: T.Le(Nat.mul(mS, N), Nat.mul(5n, q)), +f4: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(16n, q), C1)), +f9: T.Le(Nat.add(Nat.mul(0n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(79n, D), C1))), top), +fq: T.Le(Nat.mul(1n, q), Nat.mul(80n, D)), +fV: T.Le(Nat.mul(80n, D), V), +fO: T.Le(mO, 79n), +f: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +b: Li.Pos, +low: U32, +n: Nat, inv: Inv(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, 1n+f, s, c, p, tn, S, On.Bt{b, low, n}, O, x, y, done, 2n <> todo, sold, r, lag, lagS, wk, u0, u1, u2, u3), +o1: {Nat.is_eq(n, 60n) == False{} : Bool}, +o2: {u2 == 1n : Nat}, +v: Li.Slid, +st2: Nat, +h: {G.roll(Li.load(2n, b), n, On.slow(), M.one(), Se.parts(tm, late, codes), t, On.lane(2n, 0n, Game.East{}), Bl.work(Bl.Mx{s, c, p, tn}, S, On.Bt{b, low, n}, O, x, y, done, todo, sold)) == G.Moved{Li.cell_of(2n, v), Bl.work(Bl.Mx{s, st2, p, tn}, S, On.Bt{b, low, n}, O, x, y, done, todo, sold)} : G.Moved},
  +i2: In.In_s(v, rsS, N, q, C1, E1, Nat.mul(r, D), lag, st2, 0n)) -> Res(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 2n, Bl.work(Bl.Mx{s, c, p, tn}, S, On.Bt{b, low, n}, O, x, y, done, todo, sold))):
  (vo, r0) = inv
  (vs, r1) = r0
  (vc, r2) = r1
  (vk, r3) = r2
  (vu, r4) = r3
  (vw, r5) = r4
  (vh, r6) = r5
  (ve, r7) = r6
  (vm, r8) = r7
  (vn, vd) = r8
  (St{s, st2, p, tn, S, Ps.bt(v), O, x, y, 2n <> done, todo, sold, r, lag, lagS, wk, u0, u1, 0n, u3}, (Se.rolls_2(tm, late, codes, t, s, c, p, tn, S, O, x, y, done, todo, sold, b, low, n, v, s, st2, sold, h),
    ((%Lo.awake_as(n, Lo.nap(Ps.bt(v)), False{}, o1, Lo.slid_nap(v)) : Bo.Ord(f, 2n <> done, todo, u0, u1, 0n, u3, Or.awake(Lo.nap(S)), _, Or.awake(Lo.nap(O)), naps(S, Ps.bt(v), O, x, y), Or.slept(Lo.nap(O))); ord_less(f, 2n <> done, todo, u0, u1, 0n, u3, Or.awake(Lo.nap(S)), Or.awake(Lo.nap(On.Bt{b, low, n})), Or.awake(Lo.nap(O)), naps(S, On.Bt{b, low, n}, O, x, y), Or.slept(Lo.nap(O)), naps(S, Ps.bt(v), O, x, y), Or.slept(Lo.nap(O)), Bo.ord_go(2n, f, done, todo, u0, u1, u2, u3, u0, u1, 0n, u3, Or.awake(Lo.nap(S)), Or.awake(Lo.nap(On.Bt{b, low, n})), Or.awake(Lo.nap(O)), naps(S, On.Bt{b, low, n}, O, x, y), Or.slept(Lo.nap(O)), vo, {==}, {==}, o2, {==}, {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Plus{T.V{0n}, T.Plus{T.V{5n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, [T.Claim{T.V{1n}, T.K{0n}}], [Or.slept(Lo.nap(S)), Or.slept(Lo.nap(Ps.bt(v))), Or.slept(Lo.nap(O)), Or.slept(x), Or.slept(y), Or.slept(Lo.nap(On.Bt{b, low, n}))], (Lo.ones_of(Nat.is_eq(Lo.nap(Ps.bt(v)), 60n), False{}, Lo.slid_nap(v), 0n, {==}), Unit{}), {==}), A.le_refl(Or.slept(Lo.nap(O))))), (vs, (Lo.slid_b(v, rsS, N, q, C1, E1, Nat.mul(r, D), lag, st2, 0n, i2), (vk, (vu, (vw, (vh, (ve, (vm, (vn, vd))))))))))))

def wet_2.at(c1: Bool, c2: Bool, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +C1: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +mS: Nat, +mO: Nat, +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fD: T.Le(N, D), +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, q)), +f5: T.Le(Nat.mul(mS, N), Nat.mul(5n, q)), +f4: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(16n, q), C1)), +f9: T.Le(Nat.add(Nat.mul(0n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(79n, D), C1))), top), +fq: T.Le(Nat.mul(1n, q), Nat.mul(80n, D)), +fV: T.Le(Nat.mul(80n, D), V), +fO: T.Le(mO, 79n), +f: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +b: Li.Pos, +low: U32, +n: Nat, inv: Inv(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, 1n+f, s, c, p, tn, S, On.Bt{b, low, n}, O, x, y, done, 2n <> todo, sold, r, lag, lagS, wk, u0, u1, u2, u3), +o1: {Nat.is_eq(n, 60n) == False{} : Bool}, +o2: {u2 == 1n : Nat}, +so: M.Yes(Li.some(b)), +ii: In.In(rsS, N, q, C1, E1, Nat.mul(r, D), lag, c, 1n, b, low, n), +e1: {Li.at_end(b, On.slow()) == c1 : Bool}, +e2: {Nat.is_lt(c, 10n) == c2 : Bool}, +tt: T.Le(lag, Nat.add(top, N))) -> Res(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 2n, Bl.work(Bl.Mx{s, c, p, tn}, S, On.Bt{b, low, n}, O, x, y, done, todo, sold))):
  match c1 c2:
    case False{} c2:
      wet_2.end(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, mS, mO, okS, okO, iS, iO, jS, jO, fD, fE0, fE1, f5, f4, f9, fq, fV, fO, f, s, c, p, tn, S, O, x, y, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, b, low, n, inv, o1, o2, Li.stay(b, On.slow()), c, Li.roll_stay(b, 2n, n, On.slow(), Se.parts(tm, late, codes), t, On.lane(2n, 0n, Game.East{}), Bl.work(Bl.Mx{s, c, p, tn}, S, On.Bt{b, low, n}, O, x, y, done, todo, sold), so, (%Equal.sym(Bool, Li.at_end(b, On.slow()), False{}, e1) : M.Yes(Bool.not(_) || Bool.not(Li.is_given(Li.offer(2n, Se.parts(tm, late, codes), t, On.lane(2n, 0n, Game.East{}), Bl.work(Bl.Mx{s, c, p, tn}, S, On.Bt{b, low, n}, O, x, y, done, todo, sold))))); {==})),
        In.in_on(rsS, On.slow(), mS, okS, N, q, C1, E1, Nat.mul(r, D), lag, c, 0n, b, low, n, fE1, ii, e1))
    case True{} False{}:
      wet_2.end(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, mS, mO, okS, okO, iS, iO, jS, jO, fD, fE0, fE1, f5, f4, f9, fq, fV, fO, f, s, c, p, tn, S, O, x, y, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, b, low, n, inv, o1, o2, Li.stay(b, On.slow()), c, Li.roll_stay(b, 2n, n, On.slow(), Se.parts(tm, late, codes), t, On.lane(2n, 0n, Game.East{}), Bl.work(Bl.Mx{s, c, p, tn}, S, On.Bt{b, low, n}, O, x, y, done, todo, sold), so, (%Equal.sym(Maybe<&2, G.Work>, Li.offer(2n, Se.parts(tm, late, codes), t, On.lane(2n, 0n, Game.East{}), Bl.work(Bl.Mx{s, c, p, tn}, S, On.Bt{b, low, n}, O, x, y, done, todo, sold)), None{}, Bl.offer_pyra.at(False{}, s, c, p, tn, S, On.Bt{b, low, n}, O, x, y, late, Be.gain(tm), Be.full(tm), Se.near(codes), t, done, todo, sold, e2)) : M.Yes(Bool.not(Li.at_end(b, On.slow())) || Bool.not(Li.is_given(_))); Lo.or_right(Bool.not(Li.at_end(b, On.slow())), True{}, {==}))),
        In.in_held(rsS, On.slow(), mS, okS, N, q, C1, E1, Nat.mul(r, D), lag, c, 0n, b, low, n, ii, so, Lo.not_ten(c, 10n, e2), top, tt, f5, f4))
    case True{} True{}:
      wet_2.end(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, mS, mO, okS, okO, iS, iO, jS, jO, fD, fE0, fE1, f5, f4, f9, fq, fV, fO, f, s, c, p, tn, S, O, x, y, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, b, low, n, inv, o1, o2, Li.pass(b, On.slow()), 1n+c, Li.roll_pass(b, 2n, n, On.slow(), Se.parts(tm, late, codes), t, On.lane(2n, 0n, Game.East{}), Bl.work(Bl.Mx{s, c, p, tn}, S, On.Bt{b, low, n}, O, x, y, done, todo, sold), Bl.work(Bl.Mx{s, 1n+c, p, tn}, S, On.Bt{b, low, n}, O, x, y, done, todo, sold), so, Lo.two_of(rsS, On.slow(), mS, True{}, okS, N, q, C1, E1, Nat.mul(r, D), lag, c, 1n, b, low, n, ii), e1, Bl.offer_pyra.at(True{}, s, c, p, tn, S, On.Bt{b, low, n}, O, x, y, late, Be.gain(tm), Be.full(tm), Se.near(codes), t, done, todo, sold, e2)),
        In.in_pass(rsS, On.slow(), mS, okS, N, q, C1, E1, Nat.mul(r, D), lag, c, 0n, b, low, n, fE1, ii, so, e1))

def wet_2.go(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +C1: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +mS: Nat, +mO: Nat, +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fD: T.Le(N, D), +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, q)), +f5: T.Le(Nat.mul(mS, N), Nat.mul(5n, q)), +f4: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(16n, q), C1)), +f9: T.Le(Nat.add(Nat.mul(0n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(79n, D), C1))), top), +fq: T.Le(Nat.mul(1n, q), Nat.mul(80n, D)), +fV: T.Le(Nat.mul(80n, D), V), +fO: T.Le(mO, 79n), +f: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +b: Li.Pos, +low: U32, +n: Nat, +inv: Inv(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, 1n+f, s, c, p, tn, S, On.Bt{b, low, n}, O, x, y, done, 2n <> todo, sold, r, lag, lagS, wk, u0, u1, u2, u3), own: M.Both({Nat.is_eq(n, 60n) == False{} : Bool}, {u2 == 1n : Nat}), +so: M.Yes(Li.some(b)), +ii: In.In(rsS, N, q, C1, E1, Nat.mul(r, D), lag, c, u2, b, low, n)) -> Res(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 2n, Bl.work(Bl.Mx{s, c, p, tn}, S, On.Bt{b, low, n}, O, x, y, done, todo, sold))):
  (+o1, +o2) = own
  wet_2.at(Li.at_end(b, On.slow()), Nat.is_lt(c, 10n), tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, mS, mO, okS, okO, iS, iO, jS, jO, fD, fE0, fE1, f5, f4, f9, fq, fV, fO, f, s, c, p, tn, S, O, x, y, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, b, low, n, inv, o1, o2, so, (%o2 : In.In(rsS, N, q, C1, E1, Nat.mul(r, D), lag, c, _, b, low, n); ii), {==}, {==}, behind(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, 1n+f, s, c, p, tn, S, On.Bt{b, low, n}, O, x, y, done, 2n <> todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, inv))

def wet_2(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +C1: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +mS: Nat, +mO: Nat, +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fD: T.Le(N, D), +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, q)), +f5: T.Le(Nat.mul(mS, N), Nat.mul(5n, q)), +f4: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(16n, q), C1)), +f9: T.Le(Nat.add(Nat.mul(0n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(79n, D), C1))), top), +fq: T.Le(Nat.mul(1n, q), Nat.mul(80n, D)), +fV: T.Le(Nat.mul(80n, D), V), +fO: T.Le(mO, 79n), +f: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +b: Li.Pos, +low: U32, +n: Nat, +inv: Inv(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, 1n+f, s, c, p, tn, S, On.Bt{b, low, n}, O, x, y, done, 2n <> todo, sold, r, lag, lagS, wk, u0, u1, u2, u3), +so: M.Yes(Li.some(b))) -> Res(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 2n, Bl.work(Bl.Mx{s, c, p, tn}, S, On.Bt{b, low, n}, O, x, y, done, todo, sold))):
  wet_2.go(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, mS, mO, okS, okO, iS, iO, jS, jO, fD, fE0, fE1, f5, f4, f9, fq, fV, fO, f, s, c, p, tn, S, O, x, y, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, b, low, n, inv,
    Or.seat_own(2n, done, todo, n, u2, seat_of_2(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, 1n+f, s, c, p, tn, S, On.Bt{b, low, n}, O, x, y, done, 2n <> todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, inv), {==}), so, in_of_2(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, 1n+f, s, c, p, tn, S, On.Bt{b, low, n}, O, x, y, done, 2n <> todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, inv))

def vis_2(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +C1: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +mS: Nat, +mO: Nat, +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fD: T.Le(N, D), +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, q)), +f5: T.Le(Nat.mul(mS, N), Nat.mul(5n, q)), +f4: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(16n, q), C1)), +f9: T.Le(Nat.add(Nat.mul(0n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(79n, D), C1))), top), +fq: T.Le(Nat.mul(1n, q), Nat.mul(80n, D)), +fV: T.Le(Nat.mul(80n, D), V), +fO: T.Le(mO, 79n), +f: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +inv: Inv(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, 1n+f, s, c, p, tn, S, C, O, x, y, done, 2n <> todo, sold, r, lag, lagS, wk, u0, u1, u2, u3)) -> Res(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 2n, Bl.work(Bl.Mx{s, c, p, tn}, S, C, O, x, y, done, todo, sold))):
  match C:
    case On.Bt{Li.P0{}, +low, +n}:
      dry_2(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, mS, mO, okS, okO, iS, iO, jS, jO, fD, fE0, fE1, f5, f4, f9, fq, fV, fO, f, s, c, p, tn, S, O, x, y, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, low, n, inv)
    case On.Bt{Li.P1{+h0}, +low, +n}:
      wet_2(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, mS, mO, okS, okO, iS, iO, jS, jO, fD, fE0, fE1, f5, f4, f9, fq, fV, fO, f, s, c, p, tn, S, O, x, y, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, Li.P1{h0}, low, n, inv, {==})
    case On.Bt{Li.P2{+h0, +h1}, +low, +n}:
      wet_2(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, mS, mO, okS, okO, iS, iO, jS, jO, fD, fE0, fE1, f5, f4, f9, fq, fV, fO, f, s, c, p, tn, S, O, x, y, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, Li.P2{h0, h1}, low, n, inv, {==})
    case On.Bt{Li.P3{+h0, +h1, +h2}, +low, +n}:
      wet_2(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, mS, mO, okS, okO, iS, iO, jS, jO, fD, fE0, fE1, f5, f4, f9, fq, fV, fO, f, s, c, p, tn, S, O, x, y, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, Li.P3{h0, h1, h2}, low, n, inv, {==})

# ---- The outlet belt ----

def left_of(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +C1: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, inv: Inv(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, f, s, c, p, tn, S, C, O, x, y, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3)) -> Be.Left(tm, r, p):
  (vo, r0) = inv
  (vs, r1) = r0
  (vc, r2) = r1
  (vk, r3) = r2
  (vu, r4) = r3
  (vw, r5) = r4
  (vh, r6) = r5
  (ve, r7) = r6
  (vm, r8) = r7
  (vn, vd) = r8
  vk

def sell_of(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +C1: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, inv: Inv(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, f, s, c, p, tn, S, C, O, x, y, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3)) -> Lo.Sell(tm, lagS, r, D, lag, Lo.held(O), V):
  (vo, r0) = inv
  (vs, r1) = r0
  (vc, r2) = r1
  (vk, r3) = r2
  (vu, r4) = r3
  (vw, r5) = r4
  (vh, r6) = r5
  (ve, r7) = r6
  (vm, r8) = r7
  (vn, vd) = r8
  ve

def acc_of(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +C1: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, inv: Inv(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, f, s, c, p, tn, S, C, O, x, y, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3)) -> T.Le(sum0, Nat.add(lagS, Nat.mul(sold, V))):
  (vo, r0) = inv
  (vs, r1) = r0
  (vc, r2) = r1
  (vk, r3) = r2
  (vu, r4) = r3
  (vw, r5) = r4
  (vh, r6) = r5
  (ve, r7) = r6
  (vm, r8) = r7
  (vn, vd) = r8
  vm

def dry_3.at(cc: Bool, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +C1: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +mS: Nat, +mO: Nat, +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fD: T.Le(N, D), +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, q)), +f5: T.Le(Nat.mul(mS, N), Nat.mul(5n, q)), +f4: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(16n, q), C1)), +f9: T.Le(Nat.add(Nat.mul(0n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(79n, D), C1))), top), +fq: T.Le(Nat.mul(1n, q), Nat.mul(80n, D)), +fV: T.Le(Nat.mul(80n, D), V), +fO: T.Le(mO, 79n), +f: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +low: U32, +n: Nat, inv: Inv(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, 1n+f, s, c, p, tn, S, C, On.Bt{Li.P0{}, low, n}, x, y, done, 3n <> todo, sold, r, lag, lagS, wk, u0, u1, u2, u3), +g: {Nat.is_eq(1n+n, 60n) == cc : Bool}, +o1: {Nat.is_eq(n, 60n) == False{} : Bool}, +o2: {u3 == 1n : Nat}, +le: T.Le(1n+n, 60n)) -> Res(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 3n, Bl.work(Bl.Mx{s, c, p, tn}, S, C, On.Bt{Li.P0{}, low, n}, x, y, done, todo, sold))):
  match cc:
    case True{}:
      (vo, r0) = inv
      (vs, r1) = r0
      (vc, r2) = r1
      (vk, r3) = r2
      (vu, r4) = r3
      (vw, r5) = r4
      (vh, r6) = r5
      (ve, r7) = r6
      (vm, r8) = r7
      (vn, vd) = r8
      (St{s, c, p, tn, S, C, On.Bt{Li.P0{}, M.one(), 1n+n}, x, y, done, M.swap(todo), sold, r, lag, lagS, wk, u0, u1, u2, 0n}, (Se.sleep_3(tm, late, codes, t, s, c, p, tn, S, C, x, y, done, todo, sold, low, n, A.lt_of_succ_le(n, 60n, le), g),
        (Bo.ord_nap(3n, f, done, todo, u0, u1, u2, u3, u0, u1, u2, 0n, Or.awake(Lo.nap(S)), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(On.Bt{Li.P0{}, low, n})), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(On.Bt{Li.P0{}, M.one(), 1n+n})), naps(S, C, On.Bt{Li.P0{}, low, n}, x, y), Or.slept(n), naps(S, C, On.Bt{Li.P0{}, M.one(), 1n+n}, x, y), Or.slept(1n+n), vo, {==}, {==}, {==}, o2, {==}, {==}, {==}, {==}, Lo.awake_off(n, 1n+n, o1, g), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{5n}, T.Plus{T.V{3n}, T.V{4n}}}}}}}, [T.Claim{T.V{2n}, T.K{1n}}], [Or.slept(Lo.nap(S)), Or.slept(Lo.nap(C)), Or.slept(Lo.nap(On.Bt{Li.P0{}, M.one(), 1n+n})), Or.slept(x), Or.slept(y), Or.slept(Lo.nap(On.Bt{Li.P0{}, low, n}))], (Lo.slept_most(Nat.is_eq(1n+n, 60n)), Unit{}), {==}), A.le_trans(Or.slept(1n+n), 1n, 1n+Or.slept(n), Lo.slept_most(Nat.is_eq(1n+n, 60n)), A.zero_le(Or.slept(n)))), (vs, (vc, (vk, (({==}, le), (vw, (vh, (ve, (vm, (vn, vd))))))))))))
    case False{}:
      (vo, r0) = inv
      (vs, r1) = r0
      (vc, r2) = r1
      (vk, r3) = r2
      (vu, r4) = r3
      (vw, r5) = r4
      (vh, r6) = r5
      (ve, r7) = r6
      (vm, r8) = r7
      (vn, vd) = r8
      (St{s, c, p, tn, S, C, On.Bt{Li.P0{}, M.one(), 1n+n}, x, y, 3n <> done, todo, sold, r, lag, lagS, wk, u0, u1, u2, 0n}, (Se.idle_3(tm, late, codes, t, s, c, p, tn, S, C, x, y, done, todo, sold, low, n, A.lt_of_succ_le(n, 60n, le), g),
        ((%Lo.awake_as(n, Lo.nap(On.Bt{Li.P0{}, M.one(), 1n+n}), False{}, o1, g) : Bo.Ord(f, 3n <> done, todo, u0, u1, u2, 0n, Or.awake(Lo.nap(S)), Or.awake(Lo.nap(C)), _, naps(S, C, On.Bt{Li.P0{}, M.one(), 1n+n}, x, y), Or.slept(Lo.nap(On.Bt{Li.P0{}, M.one(), 1n+n}))); ord_less(f, 3n <> done, todo, u0, u1, u2, 0n, Or.awake(Lo.nap(S)), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(On.Bt{Li.P0{}, low, n})), naps(S, C, On.Bt{Li.P0{}, low, n}, x, y), Or.slept(Lo.nap(On.Bt{Li.P0{}, low, n})), naps(S, C, On.Bt{Li.P0{}, M.one(), 1n+n}, x, y), Or.slept(Lo.nap(On.Bt{Li.P0{}, M.one(), 1n+n})), Bo.ord_go(3n, f, done, todo, u0, u1, u2, u3, u0, u1, u2, 0n, Or.awake(Lo.nap(S)), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(On.Bt{Li.P0{}, low, n})), naps(S, C, On.Bt{Li.P0{}, low, n}, x, y), Or.slept(Lo.nap(On.Bt{Li.P0{}, low, n})), vo, {==}, {==}, {==}, o2, {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{5n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, [T.Claim{T.V{2n}, T.K{0n}}], [Or.slept(Lo.nap(S)), Or.slept(Lo.nap(C)), Or.slept(Lo.nap(On.Bt{Li.P0{}, M.one(), 1n+n})), Or.slept(x), Or.slept(y), Or.slept(Lo.nap(On.Bt{Li.P0{}, low, n}))], (Lo.ones_of(Nat.is_eq(Lo.nap(On.Bt{Li.P0{}, M.one(), 1n+n}), 60n), False{}, g, 0n, {==}), Unit{}), {==}), A.le_trans(Or.slept(Lo.nap(On.Bt{Li.P0{}, M.one(), 1n+n})), 0n, Or.slept(Lo.nap(On.Bt{Li.P0{}, low, n})), Lo.ones_of(Nat.is_eq(Lo.nap(On.Bt{Li.P0{}, M.one(), 1n+n}), 60n), False{}, g, 0n, {==}), A.zero_le(Or.slept(Lo.nap(On.Bt{Li.P0{}, low, n})))))), (vs, (vc, (vk, (({==}, le), (vw, (vh, (ve, (vm, (vn, vd))))))))))))

def dry_3.go(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +C1: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +mS: Nat, +mO: Nat, +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fD: T.Le(N, D), +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, q)), +f5: T.Le(Nat.mul(mS, N), Nat.mul(5n, q)), +f4: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(16n, q), C1)), +f9: T.Le(Nat.add(Nat.mul(0n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(79n, D), C1))), top), +fq: T.Le(Nat.mul(1n, q), Nat.mul(80n, D)), +fV: T.Le(Nat.mul(80n, D), V), +fO: T.Le(mO, 79n), +f: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +low: U32, +n: Nat, inv: Inv(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, 1n+f, s, c, p, tn, S, C, On.Bt{Li.P0{}, low, n}, x, y, done, 3n <> todo, sold, r, lag, lagS, wk, u0, u1, u2, u3), own: M.Both({Nat.is_eq(n, 60n) == False{} : Bool}, {u3 == 1n : Nat}), +le: M.Both({low == M.one() : U32}, T.Le(n, 60n))) -> Res(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 3n, Bl.work(Bl.Mx{s, c, p, tn}, S, C, On.Bt{Li.P0{}, low, n}, x, y, done, todo, sold))):
  (+o1, +o2) = own
  (l1, +l2) = le
  dry_3.at(Nat.is_eq(1n+n, 60n), tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, mS, mO, okS, okO, iS, iO, jS, jO, fD, fE0, fE1, f5, f4, f9, fq, fV, fO, f, s, c, p, tn, S, C, x, y, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, low, n, inv, {==}, o1, o2, Lo.below(n, 60n, l2, o1))

def seat_of_3(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +C1: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, inv: Inv(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, f, s, c, p, tn, S, C, O, x, y, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3)) -> Or.Seat(Tu.Of{3n}, done, todo, Or.awake(Lo.nap(O)), u3):
  (vo, r0) = inv
  (vs, r1) = r0
  (vc, r2) = r1
  (vk, r3) = r2
  (vu, r4) = r3
  (vw, r5) = r4
  (vh, r6) = r5
  (ve, r7) = r6
  (vm, r8) = r7
  (vn, vd) = r8
  seat_3(f, done, todo, u0, u1, u2, u3, Or.awake(Lo.nap(S)), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), naps(S, C, O, x, y), Or.slept(Lo.nap(O)), vo)

def out_of(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +C1: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, inv: Inv(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, f, s, c, p, tn, S, C, O, x, y, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3)) -> Lo.Out(O, rsO, r, u0, u3):
  (vo, r0) = inv
  (vs, r1) = r0
  (vc, r2) = r1
  (vk, r3) = r2
  (vu, r4) = r3
  (vw, r5) = r4
  (vh, r6) = r5
  (ve, r7) = r6
  (vm, r8) = r7
  (vn, vd) = r8
  vu

def dry_3(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +C1: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +mS: Nat, +mO: Nat, +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fD: T.Le(N, D), +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, q)), +f5: T.Le(Nat.mul(mS, N), Nat.mul(5n, q)), +f4: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(16n, q), C1)), +f9: T.Le(Nat.add(Nat.mul(0n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(79n, D), C1))), top), +fq: T.Le(Nat.mul(1n, q), Nat.mul(80n, D)), +fV: T.Le(Nat.mul(80n, D), V), +fO: T.Le(mO, 79n), +f: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +low: U32, +n: Nat, +inv: Inv(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, 1n+f, s, c, p, tn, S, C, On.Bt{Li.P0{}, low, n}, x, y, done, 3n <> todo, sold, r, lag, lagS, wk, u0, u1, u2, u3)) -> Res(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 3n, Bl.work(Bl.Mx{s, c, p, tn}, S, C, On.Bt{Li.P0{}, low, n}, x, y, done, todo, sold))):
  dry_3.go(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, mS, mO, okS, okO, iS, iO, jS, jO, fD, fE0, fE1, f5, f4, f9, fq, fV, fO, f, s, c, p, tn, S, C, x, y, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, low, n, inv,
    Or.seat_own(3n, done, todo, n, u3, seat_of_3(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, 1n+f, s, c, p, tn, S, C, On.Bt{Li.P0{}, low, n}, x, y, done, 3n <> todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, inv), {==}),
    out_of(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, 1n+f, s, c, p, tn, S, C, On.Bt{Li.P0{}, low, n}, x, y, done, 3n <> todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, inv))

def wet_3.end(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +C1: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +mS: Nat, +mO: Nat, +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fD: T.Le(N, D), +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, q)), +f5: T.Le(Nat.mul(mS, N), Nat.mul(5n, q)), +f4: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(16n, q), C1)), +f9: T.Le(Nat.add(Nat.mul(0n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(79n, D), C1))), top), +fq: T.Le(Nat.mul(1n, q), Nat.mul(80n, D)), +fV: T.Le(Nat.mul(80n, D), V), +fO: T.Le(mO, 79n), +f: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +b: Li.Pos, +low: U32, +n: Nat, inv: Inv(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, 1n+f, s, c, p, tn, S, C, On.Bt{b, low, n}, x, y, done, 3n <> todo, sold, r, lag, lagS, wk, u0, u1, u2, u3), +o1: {Nat.is_eq(n, 60n) == False{} : Bool}, +o2: {u3 == 1n : Nat}, +v: Li.Slid, +sold2: Nat, +lagS2: Nat, +h: {G.roll(Li.load(1n, b), n, On.slow(), M.one(), Se.parts(tm, late, codes), t, On.lane(3n, 7n, Game.East{}), Bl.work(Bl.Mx{s, c, p, tn}, S, C, On.Bt{b, low, n}, x, y, done, todo, sold)) == G.Moved{Li.cell_of(1n, v), Bl.work(Bl.Mx{s, c, p, tn}, S, C, On.Bt{b, low, n}, x, y, done, todo, sold2)} : G.Moved},
  +ou: Lo.Out(Ps.bt(v), rsO, r, u0, 0n), +se: Lo.Sell(tm, lagS2, r, D, lag, Lo.held(Ps.bt(v)), V), +ac: T.Le(sum0, Nat.add(lagS2, Nat.mul(sold2, V)))) -> Res(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 3n, Bl.work(Bl.Mx{s, c, p, tn}, S, C, On.Bt{b, low, n}, x, y, done, todo, sold))):
  (vo, r0) = inv
  (vs, r1) = r0
  (vc, r2) = r1
  (vk, r3) = r2
  (vu, r4) = r3
  (vw, r5) = r4
  (vh, r6) = r5
  (ve, r7) = r6
  (vm, r8) = r7
  (vn, vd) = r8
  (St{s, c, p, tn, S, C, Ps.bt(v), x, y, 3n <> done, todo, sold2, r, lag, lagS2, wk, u0, u1, u2, 0n}, (Se.rolls_3(tm, late, codes, t, s, c, p, tn, S, C, x, y, done, todo, sold, b, low, n, v, s, c, sold2, h),
    ((%Lo.awake_as(n, Lo.nap(Ps.bt(v)), False{}, o1, Lo.slid_nap(v)) : Bo.Ord(f, 3n <> done, todo, u0, u1, u2, 0n, Or.awake(Lo.nap(S)), Or.awake(Lo.nap(C)), _, naps(S, C, Ps.bt(v), x, y), Or.slept(Lo.nap(Ps.bt(v)))); ord_less(f, 3n <> done, todo, u0, u1, u2, 0n, Or.awake(Lo.nap(S)), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(On.Bt{b, low, n})), naps(S, C, On.Bt{b, low, n}, x, y), Or.slept(Lo.nap(On.Bt{b, low, n})), naps(S, C, Ps.bt(v), x, y), Or.slept(Lo.nap(Ps.bt(v))), Bo.ord_go(3n, f, done, todo, u0, u1, u2, u3, u0, u1, u2, 0n, Or.awake(Lo.nap(S)), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(On.Bt{b, low, n})), naps(S, C, On.Bt{b, low, n}, x, y), Or.slept(Lo.nap(On.Bt{b, low, n})), vo, {==}, {==}, {==}, o2, {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{5n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, [T.Claim{T.V{2n}, T.K{0n}}], [Or.slept(Lo.nap(S)), Or.slept(Lo.nap(C)), Or.slept(Lo.nap(Ps.bt(v))), Or.slept(x), Or.slept(y), Or.slept(Lo.nap(On.Bt{b, low, n}))], (Lo.ones_of(Nat.is_eq(Lo.nap(Ps.bt(v)), 60n), False{}, Lo.slid_nap(v), 0n, {==}), Unit{}), {==}), A.le_trans(Or.slept(Lo.nap(Ps.bt(v))), 0n, Or.slept(Lo.nap(On.Bt{b, low, n})), Lo.ones_of(Nat.is_eq(Lo.nap(Ps.bt(v)), 60n), False{}, Lo.slid_nap(v), 0n, {==}), A.zero_le(Or.slept(Lo.nap(On.Bt{b, low, n})))))), (vs, (vc, (vk, (ou, (vw, (vh, (se, (ac, (vn, vd))))))))))))

def wet_3.at(c1: Bool, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +C1: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +mS: Nat, +mO: Nat, +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fD: T.Le(N, D), +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, q)), +f5: T.Le(Nat.mul(mS, N), Nat.mul(5n, q)), +f4: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(16n, q), C1)), +f9: T.Le(Nat.add(Nat.mul(0n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(79n, D), C1))), top), +fq: T.Le(Nat.mul(1n, q), Nat.mul(80n, D)), +fV: T.Le(Nat.mul(80n, D), V), +fO: T.Le(mO, 79n), +f: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +b: Li.Pos, +low: U32, +n: Nat, +inv: Inv(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, 1n+f, s, c, p, tn, S, C, On.Bt{b, low, n}, x, y, done, 3n <> todo, sold, r, lag, lagS, wk, u0, u1, u2, u3), +o1: {Nat.is_eq(n, 60n) == False{} : Bool}, +o2: {u3 == 1n : Nat}, +so: M.Yes(Li.some(b)), +e1: {Li.at_end(b, On.slow()) == c1 : Bool}, +v: Nat, +k: Ta.K(rsO, b, low, v), +g: T.Le(Nat.add(v, u0), Nat.add(r, 1n))) -> Res(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 3n, Bl.work(Bl.Mx{s, c, p, tn}, S, C, On.Bt{b, low, n}, x, y, done, todo, sold))):
  match c1:
    case False{}:
      wet_3.end(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, mS, mO, okS, okO, iS, iO, jS, jO, fD, fE0, fE1, f5, f4, f9, fq, fV, fO, f, s, c, p, tn, S, C, x, y, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, b, low, n, inv, o1, o2, Li.stay(b, On.slow()), sold, lagS, Li.roll_stay(b, 1n, n, On.slow(), Se.parts(tm, late, codes), t, On.lane(3n, 7n, Game.East{}), Bl.work(Bl.Mx{s, c, p, tn}, S, C, On.Bt{b, low, n}, x, y, done, todo, sold), so, (%Equal.sym(Bool, Li.at_end(b, On.slow()), False{}, e1) : M.Yes(Bool.not(_) || Bool.not(Li.is_given(Li.offer(1n, Se.parts(tm, late, codes), t, On.lane(3n, 7n, Game.East{}), Bl.work(Bl.Mx{s, c, p, tn}, S, C, On.Bt{b, low, n}, x, y, done, todo, sold))))); {==})),
        Lo.out_slid(Li.stay(b, On.slow()), rsO, r, u0, 0n, Nat.sub(v, 1n), Ta.k_on(rsO, On.slow(), mO, False{}, okO, b, low, v, k, e1), In.clear_stay(b, On.slow()), Lo.one_less(v, u0, r, Ta.k_shut(rsO, On.slow(), mO, False{}, okO, b, low, v, k, Lo.waits(b, low, so)), g)),
        (%Lo.held_left(Li.stay(b, On.slow())) : Lo.Sell(tm, lagS, r, D, lag, _, V); %In.stay_left(b, On.slow()) : Lo.Sell(tm, lagS, r, D, lag, _, V); sell_of(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, 1n+f, s, c, p, tn, S, C, On.Bt{b, low, n}, x, y, done, 3n <> todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, inv)), acc_of(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, 1n+f, s, c, p, tn, S, C, On.Bt{b, low, n}, x, y, done, 3n <> todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, inv))
    case True{}:
      wet_3.end(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, mS, mO, okS, okO, iS, iO, jS, jO, fD, fE0, fE1, f5, f4, f9, fq, fV, fO, f, s, c, p, tn, S, C, x, y, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, b, low, n, inv, o1, o2, Li.pass(b, On.slow()), 1n+sold, Nat.sub(lagS, V), Li.roll_pass(b, 1n, n, On.slow(), Se.parts(tm, late, codes), t, On.lane(3n, 7n, Game.East{}), Bl.work(Bl.Mx{s, c, p, tn}, S, C, On.Bt{b, low, n}, x, y, done, todo, sold), Bl.work(Bl.Mx{s, c, p, tn}, S, C, On.Bt{b, low, n}, x, y, done, todo, 1n+sold), so, Ta.k_two(rsO, On.slow(), mO, False{}, okO, b, low, v, k), e1, {==}),
        Lo.out_slid(Li.pass(b, On.slow()), rsO, r, u0, 0n, Nat.sub(v, 1n), Ta.k_pass(rsO, On.slow(), mO, False{}, okO, b, low, v, k, e1), In.clear_pass(b, On.slow()), Lo.one_less(v, u0, r, Ta.k_shut(rsO, On.slow(), mO, False{}, okO, b, low, v, k, Lo.waits(b, low, so)), g)),
        (%Lo.held_left(Li.pass(b, On.slow())) : Lo.Sell(tm, Nat.sub(lagS, V), r, D, lag, _, V); %In.pass_left(b, On.slow()) : Lo.Sell(tm, Nat.sub(lagS, V), r, D, lag, _, V);
          Lo.sell_off(tm, lagS, r, D, lag, A.pred(Li.count(b)), V, Be.left_most(tm, r, p, left_of(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, 1n+f, s, c, p, tn, S, C, On.Bt{b, low, n}, x, y, done, 3n <> todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, inv)), (%In.full_count(b, so) : Lo.Sell(tm, lagS, r, D, lag, _, V); sell_of(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, 1n+f, s, c, p, tn, S, C, On.Bt{b, low, n}, x, y, done, 3n <> todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, inv)))),
        Lo.sold_up(sum0, lagS, sold, V, acc_of(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, 1n+f, s, c, p, tn, S, C, On.Bt{b, low, n}, x, y, done, 3n <> todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, inv)))

def wet_3.go2(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +C1: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +mS: Nat, +mO: Nat, +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fD: T.Le(N, D), +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, q)), +f5: T.Le(Nat.mul(mS, N), Nat.mul(5n, q)), +f4: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(16n, q), C1)), +f9: T.Le(Nat.add(Nat.mul(0n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(79n, D), C1))), top), +fq: T.Le(Nat.mul(1n, q), Nat.mul(80n, D)), +fV: T.Le(Nat.mul(80n, D), V), +fO: T.Le(mO, 79n), +f: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +b: Li.Pos, +low: U32, +n: Nat, +inv: Inv(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, 1n+f, s, c, p, tn, S, C, On.Bt{b, low, n}, x, y, done, 3n <> todo, sold, r, lag, lagS, wk, u0, u1, u2, u3), +o1: {Nat.is_eq(n, 60n) == False{} : Bool}, +o2: {u3 == 1n : Nat}, +so: M.Yes(Li.some(b)), sg: Sigma<&2, &2, Nat, v => M.Both(Ta.K(rsO, b, low, v), T.Le(Nat.add(v, u0), Nat.add(r, u3)))>) -> Res(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 3n, Bl.work(Bl.Mx{s, c, p, tn}, S, C, On.Bt{b, low, n}, x, y, done, todo, sold))):
  (+v, kg) = sg
  (+k, +g) = kg
  wet_3.at(Li.at_end(b, On.slow()), tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, mS, mO, okS, okO, iS, iO, jS, jO, fD, fE0, fE1, f5, f4, f9, fq, fV, fO, f, s, c, p, tn, S, C, x, y, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, b, low, n, inv, o1, o2, so, {==}, v, k, (%o2 : T.Le(Nat.add(v, u0), Nat.add(r, _)); g))

def wet_3.go(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +C1: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +mS: Nat, +mO: Nat, +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fD: T.Le(N, D), +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, q)), +f5: T.Le(Nat.mul(mS, N), Nat.mul(5n, q)), +f4: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(16n, q), C1)), +f9: T.Le(Nat.add(Nat.mul(0n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(79n, D), C1))), top), +fq: T.Le(Nat.mul(1n, q), Nat.mul(80n, D)), +fV: T.Le(Nat.mul(80n, D), V), +fO: T.Le(mO, 79n), +f: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +b: Li.Pos, +low: U32, +n: Nat, +inv: Inv(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, 1n+f, s, c, p, tn, S, C, On.Bt{b, low, n}, x, y, done, 3n <> todo, sold, r, lag, lagS, wk, u0, u1, u2, u3), own: M.Both({Nat.is_eq(n, 60n) == False{} : Bool}, {u3 == 1n : Nat}), +so: M.Yes(Li.some(b)), op: M.Both({n == 0n : Nat}, Sigma<&2, &2, Nat, v => M.Both(Ta.K(rsO, b, low, v), T.Le(Nat.add(v, u0), Nat.add(r, u3)))>)) -> Res(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 3n, Bl.work(Bl.Mx{s, c, p, tn}, S, C, On.Bt{b, low, n}, x, y, done, todo, sold))):
  (+o1, +o2) = own
  (z0, sg) = op
  wet_3.go2(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, mS, mO, okS, okO, iS, iO, jS, jO, fD, fE0, fE1, f5, f4, f9, fq, fV, fO, f, s, c, p, tn, S, C, x, y, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, b, low, n, inv, o1, o2, so, sg)

def wet_3(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +C1: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +mS: Nat, +mO: Nat, +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fD: T.Le(N, D), +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, q)), +f5: T.Le(Nat.mul(mS, N), Nat.mul(5n, q)), +f4: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(16n, q), C1)), +f9: T.Le(Nat.add(Nat.mul(0n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(79n, D), C1))), top), +fq: T.Le(Nat.mul(1n, q), Nat.mul(80n, D)), +fV: T.Le(Nat.mul(80n, D), V), +fO: T.Le(mO, 79n), +f: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +b: Li.Pos, +low: U32, +n: Nat, +inv: Inv(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, 1n+f, s, c, p, tn, S, C, On.Bt{b, low, n}, x, y, done, 3n <> todo, sold, r, lag, lagS, wk, u0, u1, u2, u3), +so: M.Yes(Li.some(b))) -> Res(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 3n, Bl.work(Bl.Mx{s, c, p, tn}, S, C, On.Bt{b, low, n}, x, y, done, todo, sold))):
  wet_3.go(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, mS, mO, okS, okO, iS, iO, jS, jO, fD, fE0, fE1, f5, f4, f9, fq, fV, fO, f, s, c, p, tn, S, C, x, y, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, b, low, n, inv, Or.seat_own(3n, done, todo, n, u3, seat_of_3(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, 1n+f, s, c, p, tn, S, C, On.Bt{b, low, n}, x, y, done, 3n <> todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, inv), {==}), so,
    Lo.out_open(b, low, n, rsO, r, u0, u3, so, out_of(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, 1n+f, s, c, p, tn, S, C, On.Bt{b, low, n}, x, y, done, 3n <> todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, inv)))

def vis_3(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +C1: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +mS: Nat, +mO: Nat, +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fD: T.Le(N, D), +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, q)), +f5: T.Le(Nat.mul(mS, N), Nat.mul(5n, q)), +f4: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(16n, q), C1)), +f9: T.Le(Nat.add(Nat.mul(0n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(79n, D), C1))), top), +fq: T.Le(Nat.mul(1n, q), Nat.mul(80n, D)), +fV: T.Le(Nat.mul(80n, D), V), +fO: T.Le(mO, 79n), +f: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +C: On.Bt, O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +inv: Inv(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, 1n+f, s, c, p, tn, S, C, O, x, y, done, 3n <> todo, sold, r, lag, lagS, wk, u0, u1, u2, u3)) -> Res(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 3n, Bl.work(Bl.Mx{s, c, p, tn}, S, C, O, x, y, done, todo, sold))):
  match O:
    case On.Bt{Li.P0{}, +low, +n}:
      dry_3(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, mS, mO, okS, okO, iS, iO, jS, jO, fD, fE0, fE1, f5, f4, f9, fq, fV, fO, f, s, c, p, tn, S, C, x, y, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, low, n, inv)
    case On.Bt{Li.P1{+h0}, +low, +n}:
      wet_3(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, mS, mO, okS, okO, iS, iO, jS, jO, fD, fE0, fE1, f5, f4, f9, fq, fV, fO, f, s, c, p, tn, S, C, x, y, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, Li.P1{h0}, low, n, inv, {==})
    case On.Bt{Li.P2{+h0, +h1}, +low, +n}:
      wet_3(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, mS, mO, okS, okO, iS, iO, jS, jO, fD, fE0, fE1, f5, f4, f9, fq, fV, fO, f, s, c, p, tn, S, C, x, y, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, Li.P2{h0, h1}, low, n, inv, {==})
    case On.Bt{Li.P3{+h0, +h1, +h2}, +low, +n}:
      wet_3(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, mS, mO, okS, okO, iS, iO, jS, jO, fD, fE0, fE1, f5, f4, f9, fq, fV, fO, f, s, c, p, tn, S, C, x, y, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, Li.P3{h0, h1, h2}, low, n, inv, {==})

# ---- The mixer ----

def ready_is(+late: Bool, +t: B.Tick, +s: Nat, +c: Nat, +cp: Bool, +cs: Bool, +cc: Bool, +ep: {Lo.power(late, t) == cp : Bool}, +es: {Nat.is_le(1n, s) == cs : Bool}, +ec: {Nat.is_le(1n, c) == cc : Bool}) ->
    {Se.ready(late, t, s, c) == ((cp && True{}) && (cs && (True{} && (cc && True{})))) : Bool}:
  %Equal.sym(Bool, Lo.power(late, t), cp, ep) : {((_ && True{}) && (Nat.is_le(1n, s) && (True{} && (Nat.is_le(1n, c) && True{})))) == ((cp && True{}) && (cs && (True{} && (cc && True{})))) : Bool}
  %Equal.sym(Bool, Nat.is_le(1n, s), cs, es) : {((cp && True{}) && (_ && (True{} && (Nat.is_le(1n, c) && True{})))) == ((cp && True{}) && (cs && (True{} && (cc && True{})))) : Bool}
  %Equal.sym(Bool, Nat.is_le(1n, c), cc, ec) : {((cp && True{}) && (cs && (True{} && (_ && True{})))) == ((cp && True{}) && (cs && (True{} && (cc && True{})))) : Bool}
  {==}

def cold_of(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +C1: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, inv: Inv(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, f, s, c, p, tn, S, C, O, x, y, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3)) -> Lo.Cold(Lo.power(late, t), lag, top):
  (vo, r0) = inv
  (vs, r1) = r0
  (vc, r2) = r1
  (vk, r3) = r2
  (vu, r4) = r3
  (vw, r5) = r4
  (vh, r6) = r5
  (ve, r7) = r6
  (vm, r8) = r7
  (vn, vd) = r8
  vh

def did_of(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +C1: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, inv: Inv(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, f, s, c, p, tn, S, C, O, x, y, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3)) -> Lo.Did(u0, wk, p, p0, tm):
  (vo, r0) = inv
  (vs, r1) = r0
  (vc, r2) = r1
  (vk, r3) = r2
  (vu, r4) = r3
  (vw, r5) = r4
  (vh, r6) = r5
  (ve, r7) = r6
  (vm, r8) = r7
  (vn, vd) = r8
  vd

# It stands still in this tick.
def mix_idle(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +C1: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +mS: Nat, +mO: Nat, +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fD: T.Le(N, D), +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, q)), +f5: T.Le(Nat.mul(mS, N), Nat.mul(5n, q)), +f4: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(16n, q), C1)), +f9: T.Le(Nat.add(Nat.mul(0n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(79n, D), C1))), top), +fq: T.Le(Nat.mul(1n, q), Nat.mul(80n, D)), +fV: T.Le(Nat.mul(80n, D), V), +fO: T.Le(mO, 79n), +f: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, inv: Inv(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, 1n+f, s, c, p, tn, S, C, O, x, y, done, 0n <> todo, sold, r, lag, lagS, wk, u0, u1, u2, u3), +o2: {u0 == 1n : Nat}, +rd: {Se.ready(late, t, s, c) == False{} : Bool}, +lw: T.Le(lag, top)) -> Res(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 0n, Bl.work(Bl.Mx{s, c, p, tn}, S, C, O, x, y, done, todo, sold))):
  (vo, r0) = inv
  (vs, r1) = r0
  (vc, r2) = r1
  (vk, r3) = r2
  (vu, r4) = r3
  (vw, r5) = r4
  (vh, r6) = r5
  (ve, r7) = r6
  (vm, r8) = r7
  (vn, vd) = r8
  (St{s, c, p, tn, S, C, O, x, y, 0n <> done, todo, sold, r, lag, lagS, wk, 0n, u1, u2, u3}, (Se.mix_rest(tm, late, codes, t, s, c, p, tn, S, C, O, x, y, done, todo, sold, rd),
    (Bo.ord_go(0n, f, done, todo, u0, u1, u2, u3, 0n, u1, u2, u3, Or.awake(Lo.nap(S)), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), naps(S, C, O, x, y), Or.slept(Lo.nap(O)), vo, o2, {==}, {==}, {==}, {==}), (vs, (vc, (vk, (Lo.out_done(O, rsO, r, u3, (%o2 : Lo.Out(O, rsO, r, _, u3); vu), r, A.le_succ(r)), (Lo.flat(u0, N, lag, top, lw), (vh, (ve, (vm, (vn, Lo.did_none(wk, p, p0, tm, (%o2 : Lo.Did(_, wk, p, p0, tm); vd))))))))))))))

# It works and the craft goes on.
def mix_step(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +C1: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +mS: Nat, +mO: Nat, +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fD: T.Le(N, D), +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, q)), +f5: T.Le(Nat.mul(mS, N), Nat.mul(5n, q)), +f4: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(16n, q), C1)), +f9: T.Le(Nat.add(Nat.mul(0n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(79n, D), C1))), top), +fq: T.Le(Nat.mul(1n, q), Nat.mul(80n, D)), +fV: T.Le(Nat.mul(80n, D), V), +fO: T.Le(mO, 79n), +f: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, inv: Inv(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, 1n+f, s, c, p, tn, S, C, O, x, y, done, 0n <> todo, sold, r, lag, lagS, wk, u0, u1, u2, u3), +o2: {u0 == 1n : Nat}, +rd: {Se.ready(late, t, s, c) == True{} : Bool}, +ep: {Lo.power(late, t) == True{} : Bool}, +el: {U32.is_lt(Be.after(tm, p), Be.full(tm)) == True{} : Bool}, bt: M.Both(Be.Real(tm, r), Be.Left(tm, A.pred(r), M.lower(Be.after(tm, p), Be.whole()))), +tt: T.Le(lag, Nat.add(top, N)), +dd: Lo.Did(1n, wk, p, p0, tm)) -> Res(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 0n, Bl.work(Bl.Mx{s, c, p, tn}, S, C, O, x, y, done, todo, sold))):
  (vo, r0) = inv
  (vs, r1) = r0
  (vc, r2) = r1
  (vk, r3) = r2
  (vu, r4) = r3
  (vw, r5) = r4
  (vh, r6) = r5
  (ve, r7) = r6
  (vm, r8) = r7
  (vn, vd) = r8
  (br, bl) = bt
  (St{s, c, M.lower(Be.after(tm, p), Be.whole()), tn, S, C, O, x, y, 0n <> done, todo, sold, A.pred(r), Nat.sub(lag, D), lagS, 1n, 0n, u1, u2, u3}, (Se.mix_on(tm, late, codes, t, s, c, p, tn, S, C, O, x, y, done, todo, sold, rd, el),
    (Bo.ord_go(0n, f, done, todo, u0, u1, u2, u3, 0n, u1, u2, u3, Or.awake(Lo.nap(S)), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), naps(S, C, O, x, y), Or.slept(Lo.nap(O)), vo, o2, {==}, {==}, {==}, {==}), (Lo.works_b(S, rsS, N, q, C1, E0, Nat.mul(A.pred(r), D), lag, s, u1, D, Nat.mul(r, D), s, vs, Lo.step_on(r, s, q, D)), (Lo.works_b(C, rsS, N, q, C1, E1, Nat.mul(A.pred(r), D), lag, c, u2, D, Nat.mul(r, D), c, vc, Lo.step_on(r, c, q, D)), (bl, (Lo.out_done(O, rsO, r, u3, (%o2 : Lo.Out(O, rsO, r, _, u3); vu), A.pred(r), Lo.pred_up(r)), (Lo.flat(u0, N, Nat.sub(lag, D), top, Lo.less_top(lag, D, N, top, tt, fD)), ((%Equal.sym(Bool, Lo.power(late, t), True{}, ep) : Lo.Cold(_, Nat.sub(lag, D), top); Unit{}), (Lo.sell_step(tm, lagS, r, D, lag, Lo.held(O), V, br, ve), (vm, (Lo.did_more(wk, p, p0, tm, dd, lag0, lag, D, vn), (%Lo.wind_yes(tm, Be.after(tm, p), el) : Lo.Did(0n, 1n, _, p0, tm); Lo.did_step(wk, p, p0, tm, dd))))))))))))))

# The craft ends: its item goes to the outlet belt, which is empty.
def mix_over(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +C1: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +mS: Nat, +mO: Nat, +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fD: T.Le(N, D), +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, q)), +f5: T.Le(Nat.mul(mS, N), Nat.mul(5n, q)), +f4: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(16n, q), C1)), +f9: T.Le(Nat.add(Nat.mul(0n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(79n, D), C1))), top), +fq: T.Le(Nat.mul(1n, q), Nat.mul(80n, D)), +fV: T.Le(Nat.mul(80n, D), V), +fO: T.Le(mO, 79n), +f: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +n: Nat, inv: Inv(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, 1n+f, s, c, p, tn, S, C, On.Bt{Li.P0{}, M.one(), n}, x, y, done, 0n <> todo, sold, 0n, lag, lagS, wk, u0, u1, u2, u3), +o2: {u0 == 1n : Nat}, +ep: {Lo.power(late, t) == True{} : Bool}, +el: {U32.is_lt(Be.after(tm, p), Be.full(tm)) == False{} : Bool}, +hs: T.Le(1n, s), +hc: T.Le(1n, c), +bl: Be.Left(tm, 79n, M.lower((Be.after(tm, p) - Be.full(tm) : U32), Be.whole())), +tt: T.Le(lag, Nat.add(top, N)), +dd: Lo.Did(1n, wk, p, p0, tm), ov: Se.Over(tm, late, codes, t, s, c, p, tn, S, C, n, x, y, done, todo, sold)) -> Res(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 0n, Bl.work(Bl.Mx{s, c, p, tn}, S, C, On.Bt{Li.P0{}, M.one(), n}, x, y, done, todo, sold))):
  (vo, r0) = inv
  (vs, r1) = r0
  (vc, r2) = r1
  (vk, r3) = r2
  (vu, r4) = r3
  (vw, r5) = r4
  (vh, r6) = r5
  (ve, r7) = r6
  (vm, r8) = r7
  (vn, vd) = r8
  (+k, +h) = ov
  (St{Nat.sub(s, 1n), Nat.sub(c, 1n), M.lower((Be.after(tm, p) - Be.full(tm) : U32), Be.whole()), 1n+k, S, C, On.Bt{Li.P1{0}, M.one(), 0n}, x, y, 0n <> done, M.wake(Nat.is_eq(n, 60n), 3n, todo), sold, 79n, Nat.sub(lag, D), lagS, 1n, 0n, u1, u2, Nat.add(u3, M.ones(Nat.is_eq(n, 60n)))}, (h,
    ((%Lo.ones_two(Nat.is_eq(n, 60n)) : Bo.Ord(f, 0n <> done, M.wake(Nat.is_eq(n, 60n), 3n, todo), 0n, u1, u2, Nat.add(u3, M.ones(Nat.is_eq(n, 60n))), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(C)), _, naps(S, C, On.Bt{Li.P1{0}, M.one(), 0n}, x, y), 0n); Bo.ord_give(Nat.is_eq(n, 60n), f, done, todo, u0, u1, u2, u3, 0n, Or.awake(Lo.nap(S)), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(On.Bt{Li.P0{}, M.one(), n})), naps(S, C, On.Bt{Li.P0{}, M.one(), n}, x, y), Or.slept(n), naps(S, C, On.Bt{Li.P1{0}, M.one(), 0n}, x, y), vo, o2, T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.K{0n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{0n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, [], [M.ones(Nat.is_eq(n, 60n)), Or.slept(Lo.nap(S)), Or.slept(Lo.nap(C)), Or.slept(x), Or.slept(y)], Unit{}, {==}), A.le_refl(Or.slept(n)))), (Lo.works_b(S, rsS, N, q, C1, E0, Nat.mul(79n, D), lag, Nat.sub(s, 1n), u1, D, Nat.mul(0n, D), s, vs, Lo.pay(s, 1n, q, D, hs, fq)), (Lo.works_b(C, rsS, N, q, C1, E1, Nat.mul(79n, D), lag, Nat.sub(c, 1n), u2, D, Nat.mul(0n, D), c, vc, Lo.pay(c, 1n, q, D, hc, fq)), (bl, (({==}, (mO, (Ta.k_push(rsO, On.slow(), mO, False{}, okO, Li.P0{}, M.one(), 0n, (Ta.Ix{0n, 0n}, (iO, A.le_of_eq(Ta.wait(rsO, Ta.Ix{0n, 0n}), 0n, jO))), {==}), Lo.full_wait(mO, Nat.add(u3, M.ones(Nat.is_eq(n, 60n))), fO)))), (Lo.flat(u0, N, Nat.sub(lag, D), top, Lo.less_top(lag, D, N, top, tt, fD)), ((%Equal.sym(Bool, Lo.power(late, t), True{}, ep) : Lo.Cold(_, Nat.sub(lag, D), top); Unit{}), (Lo.sell_over(tm, lagS, D, lag, V, fV, ve), (vm, (Lo.did_more(wk, p, p0, tm, dd, lag0, lag, D, vn), (%Lo.wind_no(tm, Be.after(tm, p), el) : Lo.Did(0n, 1n, _, p0, tm); Lo.did_step(wk, p, p0, tm, dd))))))))))))))

def over_0(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +C1: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +mS: Nat, +mO: Nat, +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fD: T.Le(N, D), +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, q)), +f5: T.Le(Nat.mul(mS, N), Nat.mul(5n, q)), +f4: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(16n, q), C1)), +f9: T.Le(Nat.add(Nat.mul(0n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(79n, D), C1))), top), +fq: T.Le(Nat.mul(1n, q), Nat.mul(80n, D)), +fV: T.Le(Nat.mul(80n, D), V), +fO: T.Le(mO, 79n), +f: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +low: U32, +n: Nat, +inv: Inv(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, 1n+f, s, c, p, tn, S, C, On.Bt{Li.P0{}, low, n}, x, y, done, 0n <> todo, sold, 0n, lag, lagS, wk, u0, u1, u2, u3), +o2: {u0 == 1n : Nat}, +ep: {Lo.power(late, t) == True{} : Bool}, +el: {U32.is_lt(Be.after(tm, p), Be.full(tm)) == False{} : Bool}, +hs: T.Le(1n, s), +hc: T.Le(1n, c), +bl: Be.Left(tm, 79n, M.lower((Be.after(tm, p) - Be.full(tm) : U32), Be.whole())), +dd: Lo.Did(1n, wk, p, p0, tm), +lo: {M.one() == low : U32}) -> Res(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 0n, Bl.work(Bl.Mx{s, c, p, tn}, S, C, On.Bt{Li.P0{}, low, n}, x, y, done, todo, sold))):
  %lo : Res(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 0n, Bl.work(Bl.Mx{s, c, p, tn}, S, C, On.Bt{Li.P0{}, _, n}, x, y, done, todo, sold)))
  mix_over(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, mS, mO, okS, okO, iS, iO, jS, jO, fD, fE0, fE1, f5, f4, f9, fq, fV, fO, f, s, c, p, tn, S, C, x, y, done, todo, sold, lag, lagS, wk, u0, u1, u2, u3, n, (%Equal.sym(U32, M.one(), low, lo) : Inv(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, 1n+f, s, c, p, tn, S, C, On.Bt{Li.P0{}, _, n}, x, y, done, 0n <> todo, sold, 0n, lag, lagS, wk, u0, u1, u2, u3); inv), o2, ep, el, hs, hc, bl, behind(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, 1n+f, s, c, p, tn, S, C, On.Bt{Li.P0{}, low, n}, x, y, done, 0n <> todo, sold, 0n, lag, lagS, wk, u0, u1, u2, u3, inv), dd,
    Se.mix_over(tm, late, codes, t, s, c, p, tn, S, C, n, x, y, done, todo, sold, Equal.trans(Bool, Se.ready(late, t, s, c), True{}, True{}, ready_is(late, t, s, c, True{}, True{}, True{}, ep, hs, hc), {==}), el))

def three_most(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +C1: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, inv: Inv(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, f, s, c, p, tn, S, C, O, x, y, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3)) -> T.Le(u3, 1n):
  (vo, r0) = inv
  (vs, r1) = r0
  (vc, r2) = r1
  (vk, r3) = r2
  (vu, r4) = r3
  (vw, r5) = r4
  (vh, r6) = r5
  (ve, r7) = r6
  (vm, r8) = r7
  (vn, vd) = r8
  Lo.seat_most(Tu.Of{3n}, done, todo, Or.awake(Lo.nap(O)), u3, 1n, seat_3(f, done, todo, u0, u1, u2, u3, Or.awake(Lo.nap(S)), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), naps(S, C, O, x, y), Or.slept(Lo.nap(O)), vo), Lo.slept_most(Bool.not(Nat.is_eq(Lo.nap(O), 60n))))

def over(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +C1: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +mS: Nat, +mO: Nat, +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fD: T.Le(N, D), +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, q)), +f5: T.Le(Nat.mul(mS, N), Nat.mul(5n, q)), +f4: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(16n, q), C1)), +f9: T.Le(Nat.add(Nat.mul(0n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(79n, D), C1))), top), +fq: T.Le(Nat.mul(1n, q), Nat.mul(80n, D)), +fV: T.Le(Nat.mul(80n, D), V), +fO: T.Le(mO, 79n), +f: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +C: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, O: On.Bt, +inv: Inv(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, 1n+f, s, c, p, tn, S, C, O, x, y, done, 0n <> todo, sold, 0n, lag, lagS, wk, u0, u1, u2, u3), +o2: {u0 == 1n : Nat}, +ep: {Lo.power(late, t) == True{} : Bool}, +el: {U32.is_lt(Be.after(tm, p), Be.full(tm)) == False{} : Bool}, +hs: T.Le(1n, s), +hc: T.Le(1n, c), +bl: Be.Left(tm, 79n, M.lower((Be.after(tm, p) - Be.full(tm) : U32), Be.whole())), +dd: Lo.Did(1n, wk, p, p0, tm)) -> Res(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 0n, Bl.work(Bl.Mx{s, c, p, tn}, S, C, O, x, y, done, todo, sold))):
  match O:
    case On.Bt{Li.P0{}, +low, +n}:
      over_0(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, mS, mO, okS, okO, iS, iO, jS, jO, fD, fE0, fE1, f5, f4, f9, fq, fV, fO, f, s, c, p, tn, S, C, x, y, done, todo, sold, lag, lagS, wk, u0, u1, u2, u3, low, n, inv, o2, ep, el, hs, hc, bl, dd, Lo.low_one(low, n, out_of(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, 1n+f, s, c, p, tn, S, C, On.Bt{Li.P0{}, low, n}, x, y, done, 0n <> todo, sold, 0n, lag, lagS, wk, u0, u1, u2, u3, inv)))
    case On.Bt{Li.P1{+h0}, +low, +n}:
      Empty.absurd(Res(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 0n, Bl.work(Bl.Mx{s, c, p, tn}, S, C, On.Bt{Li.P1{h0}, low, n}, x, y, done, todo, sold))), Lo.jam_no2(rsO, Li.P1{h0}, low, n, u3, mO, okO, {==}, three_most(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, 1n+f, s, c, p, tn, S, C, On.Bt{Li.P1{h0}, low, n}, x, y, done, 0n <> todo, sold, 0n, lag, lagS, wk, u0, u1, u2, u3, inv), (%o2 : Lo.Out(On.Bt{Li.P1{h0}, low, n}, rsO, 0n, _, u3); out_of(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, 1n+f, s, c, p, tn, S, C, On.Bt{Li.P1{h0}, low, n}, x, y, done, 0n <> todo, sold, 0n, lag, lagS, wk, u0, u1, u2, u3, inv))))
    case On.Bt{Li.P2{+h0, +h1}, +low, +n}:
      Empty.absurd(Res(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 0n, Bl.work(Bl.Mx{s, c, p, tn}, S, C, On.Bt{Li.P2{h0, h1}, low, n}, x, y, done, todo, sold))), Lo.jam_no2(rsO, Li.P2{h0, h1}, low, n, u3, mO, okO, {==}, three_most(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, 1n+f, s, c, p, tn, S, C, On.Bt{Li.P2{h0, h1}, low, n}, x, y, done, 0n <> todo, sold, 0n, lag, lagS, wk, u0, u1, u2, u3, inv), (%o2 : Lo.Out(On.Bt{Li.P2{h0, h1}, low, n}, rsO, 0n, _, u3); out_of(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, 1n+f, s, c, p, tn, S, C, On.Bt{Li.P2{h0, h1}, low, n}, x, y, done, 0n <> todo, sold, 0n, lag, lagS, wk, u0, u1, u2, u3, inv))))
    case On.Bt{Li.P3{+h0, +h1, +h2}, +low, +n}:
      Empty.absurd(Res(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 0n, Bl.work(Bl.Mx{s, c, p, tn}, S, C, On.Bt{Li.P3{h0, h1, h2}, low, n}, x, y, done, todo, sold))), Lo.jam_no2(rsO, Li.P3{h0, h1, h2}, low, n, u3, mO, okO, {==}, three_most(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, 1n+f, s, c, p, tn, S, C, On.Bt{Li.P3{h0, h1, h2}, low, n}, x, y, done, 0n <> todo, sold, 0n, lag, lagS, wk, u0, u1, u2, u3, inv), (%o2 : Lo.Out(On.Bt{Li.P3{h0, h1, h2}, low, n}, rsO, 0n, _, u3); out_of(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, 1n+f, s, c, p, tn, S, C, On.Bt{Li.P3{h0, h1, h2}, low, n}, x, y, done, 0n <> todo, sold, 0n, lag, lagS, wk, u0, u1, u2, u3, inv))))

def over_r(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +C1: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +mS: Nat, +mO: Nat, +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fD: T.Le(N, D), +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, q)), +f5: T.Le(Nat.mul(mS, N), Nat.mul(5n, q)), +f4: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(16n, q), C1)), +f9: T.Le(Nat.add(Nat.mul(0n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(79n, D), C1))), top), +fq: T.Le(Nat.mul(1n, q), Nat.mul(80n, D)), +fV: T.Le(Nat.mul(80n, D), V), +fO: T.Le(mO, 79n), +f: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +inv: Inv(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, 1n+f, s, c, p, tn, S, C, O, x, y, done, 0n <> todo, sold, r, lag, lagS, wk, u0, u1, u2, u3), +o2: {u0 == 1n : Nat}, +ep: {Lo.power(late, t) == True{} : Bool}, +el: {U32.is_lt(Be.after(tm, p), Be.full(tm)) == False{} : Bool}, +hs: T.Le(1n, s), +hc: T.Le(1n, c), bb: M.Both({r == 0n : Nat}, Be.Left(tm, 79n, M.lower((Be.after(tm, p) - Be.full(tm) : U32), Be.whole()))), +dd: Lo.Did(1n, wk, p, p0, tm)) -> Res(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 0n, Bl.work(Bl.Mx{s, c, p, tn}, S, C, O, x, y, done, todo, sold))):
  (+re, bl) = bb
  over(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, mS, mO, okS, okO, iS, iO, jS, jO, fD, fE0, fE1, f5, f4, f9, fq, fV, fO, f, s, c, p, tn, S, C, x, y, done, todo, sold, lag, lagS, wk, u0, u1, u2, u3, O, (%re : Inv(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, 1n+f, s, c, p, tn, S, C, O, x, y, done, 0n <> todo, sold, _, lag, lagS, wk, u0, u1, u2, u3); inv), o2, ep, el, hs, hc, bl, dd)

def works(cl: Bool, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +C1: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +mS: Nat, +mO: Nat, +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fD: T.Le(N, D), +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, q)), +f5: T.Le(Nat.mul(mS, N), Nat.mul(5n, q)), +f4: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(16n, q), C1)), +f9: T.Le(Nat.add(Nat.mul(0n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(79n, D), C1))), top), +fq: T.Le(Nat.mul(1n, q), Nat.mul(80n, D)), +fV: T.Le(Nat.mul(80n, D), V), +fO: T.Le(mO, 79n), +f: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +inv: Inv(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, 1n+f, s, c, p, tn, S, C, O, x, y, done, 0n <> todo, sold, r, lag, lagS, wk, u0, u1, u2, u3), +o2: {u0 == 1n : Nat}, +dd: Lo.Did(1n, wk, p, p0, tm), +ep: {Lo.power(late, t) == True{} : Bool}, +hs: T.Le(1n, s), +hc: T.Le(1n, c), +el: {U32.is_lt(Be.after(tm, p), Be.full(tm)) == cl : Bool}) -> Res(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 0n, Bl.work(Bl.Mx{s, c, p, tn}, S, C, O, x, y, done, todo, sold))):
  match cl:
    case True{}:
      mix_step(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, mS, mO, okS, okO, iS, iO, jS, jO, fD, fE0, fE1, f5, f4, f9, fq, fV, fO, f, s, c, p, tn, S, C, O, x, y, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, inv, o2, Equal.trans(Bool, Se.ready(late, t, s, c), True{}, True{}, ready_is(late, t, s, c, True{}, True{}, True{}, ep, hs, hc), {==}), ep, el, Be.beat_on(tm, r, p, left_of(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, 1n+f, s, c, p, tn, S, C, O, x, y, done, 0n <> todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, inv), el), behind(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, 1n+f, s, c, p, tn, S, C, O, x, y, done, 0n <> todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, inv), dd)
    case False{}:
      over_r(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, mS, mO, okS, okO, iS, iO, jS, jO, fD, fE0, fE1, f5, f4, f9, fq, fV, fO, f, s, c, p, tn, S, C, O, x, y, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, inv, o2, ep, el, hs, hc, Be.beat_over(tm, r, p, left_of(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, 1n+f, s, c, p, tn, S, C, O, x, y, done, 0n <> todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, inv), el), dd)

def choose(cp: Bool, cs: Bool, cc: Bool, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +C1: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +mS: Nat, +mO: Nat, +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fD: T.Le(N, D), +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, q)), +f5: T.Le(Nat.mul(mS, N), Nat.mul(5n, q)), +f4: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(16n, q), C1)), +f9: T.Le(Nat.add(Nat.mul(0n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(79n, D), C1))), top), +fq: T.Le(Nat.mul(1n, q), Nat.mul(80n, D)), +fV: T.Le(Nat.mul(80n, D), V), +fO: T.Le(mO, 79n), +f: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +inv: Inv(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, 1n+f, s, c, p, tn, S, C, O, x, y, done, 0n <> todo, sold, r, lag, lagS, wk, u0, u1, u2, u3), +o2: {u0 == 1n : Nat}, +dd: Lo.Did(1n, wk, p, p0, tm), +ep: {Lo.power(late, t) == cp : Bool}, +es: {Nat.is_le(1n, s) == cs : Bool}, +ec: {Nat.is_le(1n, c) == cc : Bool}) -> Res(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 0n, Bl.work(Bl.Mx{s, c, p, tn}, S, C, O, x, y, done, todo, sold))):
  match cp cs cc:
    case False{} +cs +cc:
      mix_idle(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, mS, mO, okS, okO, iS, iO, jS, jO, fD, fE0, fE1, f5, f4, f9, fq, fV, fO, f, s, c, p, tn, S, C, O, x, y, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, inv, o2, Equal.trans(Bool, Se.ready(late, t, s, c), False{}, False{}, ready_is(late, t, s, c, False{}, cs, cc, ep, es, ec), {==}), (%ep : Lo.Cold(_, lag, top); cold_of(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, 1n+f, s, c, p, tn, S, C, O, x, y, done, 0n <> todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, inv)))
    case True{} False{} +cc:
      mix_idle(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, mS, mO, okS, okO, iS, iO, jS, jO, fD, fE0, fE1, f5, f4, f9, fq, fV, fO, f, s, c, p, tn, S, C, O, x, y, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, inv, o2, Equal.trans(Bool, Se.ready(late, t, s, c), False{}, False{}, ready_is(late, t, s, c, True{}, False{}, cc, ep, es, ec), {==}), Lo.idle_b(S, rsS, N, q, C1, E0, Nat.mul(r, D), lag, s, u1, in_of_1(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, 1n+f, s, c, p, tn, S, C, O, x, y, done, 0n <> todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, inv), fE0, 0n, top, Nat.mul(79n, D), Lo.few(0n, s, es), A.mul_le_mul_r(r, 79n, D, Be.left_most(tm, r, p, left_of(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, 1n+f, s, c, p, tn, S, C, O, x, y, done, 0n <> todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, inv))), f9))
    case True{} True{} False{}:
      mix_idle(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, mS, mO, okS, okO, iS, iO, jS, jO, fD, fE0, fE1, f5, f4, f9, fq, fV, fO, f, s, c, p, tn, S, C, O, x, y, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, inv, o2, Equal.trans(Bool, Se.ready(late, t, s, c), False{}, False{}, ready_is(late, t, s, c, True{}, True{}, False{}, ep, es, ec), {==}), Lo.idle_b(C, rsS, N, q, C1, E1, Nat.mul(r, D), lag, c, u2, in_of_2(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, 1n+f, s, c, p, tn, S, C, O, x, y, done, 0n <> todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, inv), fE1, 0n, top, Nat.mul(79n, D), Lo.few(0n, c, ec), A.mul_le_mul_r(r, 79n, D, Be.left_most(tm, r, p, left_of(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, 1n+f, s, c, p, tn, S, C, O, x, y, done, 0n <> todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, inv))), f9))
    case True{} True{} True{}:
      works(U32.is_lt(Be.after(tm, p), Be.full(tm)), tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, mS, mO, okS, okO, iS, iO, jS, jO, fD, fE0, fE1, f5, f4, f9, fq, fV, fO, f, s, c, p, tn, S, C, O, x, y, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, inv, o2, dd, ep, es, ec, {==})

def vis_0.go(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +C1: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +mS: Nat, +mO: Nat, +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fD: T.Le(N, D), +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, q)), +f5: T.Le(Nat.mul(mS, N), Nat.mul(5n, q)), +f4: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(16n, q), C1)), +f9: T.Le(Nat.add(Nat.mul(0n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(79n, D), C1))), top), +fq: T.Le(Nat.mul(1n, q), Nat.mul(80n, D)), +fV: T.Le(Nat.mul(80n, D), V), +fO: T.Le(mO, 79n), +f: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +inv: Inv(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, 1n+f, s, c, p, tn, S, C, O, x, y, done, 0n <> todo, sold, r, lag, lagS, wk, u0, u1, u2, u3), own: M.Both({Nat.is_eq(0n, 60n) == False{} : Bool}, {u0 == 1n : Nat})) -> Res(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 0n, Bl.work(Bl.Mx{s, c, p, tn}, S, C, O, x, y, done, todo, sold))):
  (o1, +o2) = own
  choose(Lo.power(late, t), Nat.is_le(1n, s), Nat.is_le(1n, c), tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, mS, mO, okS, okO, iS, iO, jS, jO, fD, fE0, fE1, f5, f4, f9, fq, fV, fO, f, s, c, p, tn, S, C, O, x, y, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, inv, o2, (%o2 : Lo.Did(_, wk, p, p0, tm); did_of(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, 1n+f, s, c, p, tn, S, C, O, x, y, done, 0n <> todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, inv)), {==}, {==}, {==})

def vis_0(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +C1: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +mS: Nat, +mO: Nat, +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fD: T.Le(N, D), +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, q)), +f5: T.Le(Nat.mul(mS, N), Nat.mul(5n, q)), +f4: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(16n, q), C1)), +f9: T.Le(Nat.add(Nat.mul(0n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(79n, D), C1))), top), +fq: T.Le(Nat.mul(1n, q), Nat.mul(80n, D)), +fV: T.Le(Nat.mul(80n, D), V), +fO: T.Le(mO, 79n), +f: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +inv: Inv(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, 1n+f, s, c, p, tn, S, C, O, x, y, done, 0n <> todo, sold, r, lag, lagS, wk, u0, u1, u2, u3)) -> Res(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 0n, Bl.work(Bl.Mx{s, c, p, tn}, S, C, O, x, y, done, todo, sold))):
  vis_0.go(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, mS, mO, okS, okO, iS, iO, jS, jO, fD, fE0, fE1, f5, f4, f9, fq, fV, fO, f, s, c, p, tn, S, C, O, x, y, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, inv, Or.seat_own(0n, done, todo, 0n, u0, seat_of_0(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, 1n+f, s, c, p, tn, S, C, O, x, y, done, 0n <> todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, inv), {==}))

# ---- The loop ----

def ord_past(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +v1: Nat, +v2: Nat, +v3: Nat, +s: Nat, +o: Nat, h: Bo.Ord(f, done, todo, u0, u1, u2, u3, v1, v2, v3, s, o)) -> Or.Cnt(Tu.Past{8n}, done, todo, 0n):
  (h0, z0) = h
  (h1, z1) = z0
  (h2, z2) = z1
  (h3, z3) = z2
  (hp, z7) = z3
  (g1, g2) = hp
  g1

def ord_fuel(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +v1: Nat, +v2: Nat, +v3: Nat, +s: Nat, +o: Nat, h: Bo.Ord(f, done, todo, u0, u1, u2, u3, v1, v2, v3, s, o)) -> Or.Fuel(todo, o, f):
  (h0, z0) = h
  (h1, z1) = z0
  (h2, z2) = z1
  (h3, z3) = z2
  (hp, z7) = z3
  (hr, hf) = z7
  hf

def past_of(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +C1: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, inv: Inv(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, f, s, c, p, tn, S, C, O, x, y, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3)) -> Or.Cnt(Tu.Past{8n}, done, todo, 0n):
  (vo, r0) = inv
  (vs, r1) = r0
  (vc, r2) = r1
  (vk, r3) = r2
  (vu, r4) = r3
  (vw, r5) = r4
  (vh, r6) = r5
  (ve, r7) = r6
  (vm, r8) = r7
  (vn, vd) = r8
  ord_past(f, done, todo, u0, u1, u2, u3, Or.awake(Lo.nap(S)), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), naps(S, C, O, x, y), Or.slept(Lo.nap(O)), vo)

def fuel_of(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +C1: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, inv: Inv(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, f, s, c, p, tn, S, C, O, x, y, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3)) -> Or.Fuel(todo, Or.slept(Lo.nap(O)), f):
  (vo, r0) = inv
  (vs, r1) = r0
  (vc, r2) = r1
  (vk, r3) = r2
  (vu, r4) = r3
  (vw, r5) = r4
  (vh, r6) = r5
  (ve, r7) = r6
  (vm, r8) = r7
  (vn, vd) = r8
  ord_fuel(f, done, todo, u0, u1, u2, u3, Or.awake(Lo.nap(S)), Or.awake(Lo.nap(C)), Or.awake(Lo.nap(O)), naps(S, C, O, x, y), Or.slept(Lo.nap(O)), vo)

# Whichever block is next.
def any_visit(i: Nat, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +C1: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +mS: Nat, +mO: Nat, +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fD: T.Le(N, D), +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, q)), +f5: T.Le(Nat.mul(mS, N), Nat.mul(5n, q)), +f4: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(16n, q), C1)), +f9: T.Le(Nat.add(Nat.mul(0n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(79n, D), C1))), top), +fq: T.Le(Nat.mul(1n, q), Nat.mul(80n, D)), +fV: T.Le(Nat.mul(80n, D), V), +fO: T.Le(mO, 79n), +f: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +wk: Nat, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +inv: Inv(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, 1n+f, s, c, p, tn, S, C, O, x, y, done, Con{i, todo}, sold, r, lag, lagS, wk, u0, u1, u2, u3)) -> Res(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, i, Bl.work(Bl.Mx{s, c, p, tn}, S, C, O, x, y, done, todo, sold))):
  match i:
    case 0n:
      vis_0(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, mS, mO, okS, okO, iS, iO, jS, jO, fD, fE0, fE1, f5, f4, f9, fq, fV, fO, f, s, c, p, tn, S, C, O, x, y, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, inv)
    case 1n:
      vis_1(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, mS, mO, okS, okO, iS, iO, jS, jO, fD, fE0, fE1, f5, f4, f9, fq, fV, fO, f, s, c, p, tn, S, C, O, x, y, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, inv)
    case 2n:
      vis_2(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, mS, mO, okS, okO, iS, iO, jS, jO, fD, fE0, fE1, f5, f4, f9, fq, fV, fO, f, s, c, p, tn, S, C, O, x, y, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, inv)
    case 3n:
      vis_3(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, mS, mO, okS, okO, iS, iO, jS, jO, fD, fE0, fE1, f5, f4, f9, fq, fV, fO, f, s, c, p, tn, S, C, O, x, y, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, inv)
    case 4n:
      vis_4(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, f, s, c, p, tn, S, C, O, x, y, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, inv)
    case 5n:
      vis_5(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, f, s, c, p, tn, S, C, O, x, y, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, inv)
    case 6n:
      vis_6(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, f, s, c, p, tn, S, C, O, x, y, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, inv)
    case 7n:
      vis_7(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, f, s, c, p, tn, S, C, O, x, y, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3, inv)
    case 8n++j:
      Empty.absurd(Res(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, f, Se.visit(tm, late, codes, t, 8n+j, Bl.work(Bl.Mx{s, c, p, tn}, S, C, O, x, y, done, todo, sold))), Or.in_range(8n+j, 8n, done, todo, past_of(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, 1n+f, s, c, p, tn, S, C, O, x, y, done, Con{8n+j, todo}, sold, r, lag, lagS, wk, u0, u1, u2, u3, inv), A.zero_le(j)))

def todo_of(x: St) -> +List<Nat>:
  match x:
    case St{s, c, p, tn, S, C, O, x, y, done, todo, sold, r, lag, lagS, wk, u0, u1, u2, u3}:
      todo

# At the end of the loop nothing is left to visit.
def End(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +C1: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +w: G.Work) -> Data:
  Sigma<&2, &2, Nat, f => Sigma<&2, &2, St, x => M.Both({w == work_st(x) : G.Work}, M.Both(M.Yes(Lo.empty(todo_of(x))), Inv_st(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, f, x)))>>

def onward(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +C1: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +f: Nat, +w: G.Work, rs2: Res(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, f, w), k: @+x: St -> @+h: Inv_st(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, f, x) -> End(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, G.run(f, Se.parts(tm, late, codes), t, work_st(x)))) -> End(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, G.run(f, Se.parts(tm, late, codes), t, w)):
  (+x, eh) = rs2
  (+e, +h) = eh
  %Equal.sym(G.Work, w, work_st(x), e) : End(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, G.run(f, Se.parts(tm, late, codes), t, _))
  k(x, h)

def loop(f: Nat, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +C1: Nat, +V: Nat, +top: Nat, +E0: Nat, +E1: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +mS: Nat, +mO: Nat, +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{})), +okO: M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{})), +iS: M.Yes(Ta.at(rsS, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +iO: M.Yes(Ta.at(rsO, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jS: {Ta.wait(rsS, Ta.Ix{0n, 0n}) == 0n : Nat}, +jO: {Ta.wait(rsO, Ta.Ix{0n, 0n}) == 0n : Nat}, +fD: T.Le(N, D), +fE0: T.Le(E0, Nat.mul(5n, q)), +fE1: T.Le(E1, Nat.mul(5n, q)), +f5: T.Le(Nat.mul(mS, N), Nat.mul(5n, q)), +f4: T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(16n, q), C1)), +f9: T.Le(Nat.add(Nat.mul(0n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(79n, D), C1))), top), +fq: T.Le(Nat.mul(1n, q), Nat.mul(80n, D)), +fV: T.Le(Nat.mul(80n, D), V), +fO: T.Le(mO, 79n), x: St, +inv: Inv_st(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, f, x)) -> End(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, G.run(f, Se.parts(tm, late, codes), t, work_st(x))):
  match f x:
    case 0n St{+s, +c, +p, +tn, +S, +C, +O, +x, +y, +done, Nil{}, +sold, +r, +lag, +lagS, +wk, +u0, +u1, +u2, +u3}:
      (0n, (St{s, c, p, tn, S, C, O, x, y, done, Nil{}, sold, r, lag, lagS, wk, u0, u1, u2, u3}, ({==}, ({==}, inv))))
    case 0n St{+s, +c, +p, +tn, +S, +C, +O, +x, +y, +done, Con{+i, +rest}, +sold, +r, +lag, +lagS, +wk, +u0, +u1, +u2, +u3}:
      Empty.absurd(End(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, G.run(0n, Se.parts(tm, late, codes), t, Bl.work(Bl.Mx{s, c, p, tn}, S, C, O, x, y, done, Con{i, rest}, sold))), M.clash(fuel_of(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, 0n, s, c, p, tn, S, C, O, x, y, done, Con{i, rest}, sold, r, lag, lagS, wk, u0, u1, u2, u3, inv)))
    case 1n++g St{+s, +c, +p, +tn, +S, +C, +O, +x, +y, +done, Nil{}, +sold, +r, +lag, +lagS, +wk, +u0, +u1, +u2, +u3}:
      (1n+g, (St{s, c, p, tn, S, C, O, x, y, done, Nil{}, sold, r, lag, lagS, wk, u0, u1, u2, u3}, ({==}, ({==}, inv))))
    case 1n++g St{+s, +c, +p, +tn, +S, +C, +O, +x, +y, +done, Con{+i, +rest}, +sold, +r, +lag, +lagS, +wk, +u0, +u1, +u2, +u3}:
      onward(tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, g, Se.visit(tm, late, codes, t, i, Bl.work(Bl.Mx{s, c, p, tn}, S, C, O, x, y, done, rest, sold)), any_visit(i, tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, mS, mO, okS, okO, iS, iO, jS, jO, fD, fE0, fE1, f5, f4, f9, fq, fV, fO, g, s, c, p, tn, S, C, O, x, y, done, rest, sold, r, lag, lagS, wk, u0, u1, u2, u3, inv), x2 => h => loop(g, tm, late, codes, t, rsS, rsO, N, D, q, C1, V, top, E0, E1, p0, sum0, lag0, mS, mO, okS, okO, iS, iO, jS, jO, fD, fE0, fE1, f5, f4, f9, fq, fV, fO, x2, h))
