import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./MultiCruBelt.bend as Be
import ./MultiPairBelt.bend as Db
import ./MultiPairOne.bend as D
import ./MultiPairOrder.bend as Or
import ./MultiPairSteps.bend as Sd
import ./MultiLoop.bend as Lo
import ./MultiOne.bend as On
import ./MultiOutlet.bend as Ou
import ./MultiRows.bend as Ro
import ./MultiSteps.bend as Se
import ./PyraIn.bend as In
import ./PyraLine.bend as Li
import ./PyraOrder.bend as Po
import ./PyraTable.bend as Ta
import ./PyraTurns.bend as Tu
import ./Timing.bend as T

# The rest of a tick of the 6x4 with two multi-presses (MultiPairOne.bend), after them: the
# three belts, the supply's belt and the still blocks in any order.
# Written by explore/multi/gen_pair_loop.py and fill.py.
#
# N: the work asked in a tick. q: what a coal is worth.
# lag: the work asked and not done by both. W: what the steps to come of both are worth.
# R0, R1: the way out of A, of B is open for sure after so many visits more than those of
# this tick. top: the most both may be behind.



def tail2(+ds: +List<Nat>) -> +List<Nat>:
  List.append(&2, Nat, ds, [1n, 0n])

def Way(x: On.Bt, +ro: +List<Ta.Page>, +R: Nat, +u: Nat) -> Data:
  Ou.Out_b(x, ro, R, u)

type St is Data:
  St{a0: Nat, a1: Nat, O: On.Bt, Q: On.Bt, C: On.Bt, z: Nat, ds: +List<Nat>, todo: +List<Nat>, sold: Nat}

def work_st(x: St, +p0: U32, +t0: Nat, +p1: U32, +t1: Nat) -> G.Work:
  match x:
    case St{a0, a1, O, Q, C, z, +ds, todo, sold}:
      D.work(D.Kt{a0, p0, t0}, D.Kt{a1, p1, t1}, O, Q, C, z, tail2(ds), todo, sold)

def Inv(x: St, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +q: Nat, +Kc: Nat, +E: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +p0: U32, +t0: Nat, +p1: U32, +t1: Nat, +sum: Nat) -> Data:
  match x:
    case St{+a0, +a1, +O, +Q, +C, z, +ds, +todo, +sold}:
      M.Both(Way(O, ro, R0, Tu.tally(todo, Tu.Of{4n})), M.Both(Way(Q, ro, R1, Tu.tally(todo, Tu.Of{5n})), M.Both(Be.In_b(C, rs, N, q, Kc, E, W, lag, Nat.add(a0, a1), Tu.tally(todo, Tu.Of{6n})), M.Both(M.Both(T.Le(a0, 20n), T.Le(a1, 20n)), M.Both(Or.Ord(ds, todo, Lo.nap(O), Lo.nap(Q), Lo.nap(C)), {Nat.add(sold, Nat.add(Lo.held(O), Lo.held(Q))) == sum : Nat})))))

def size_of(x: St) -> Nat:
  match x:
    case St{a0, a1, O, Q, C, z, ds, todo, sold}:
      Tu.tally(todo, Tu.Each{})

# After the visit of block i there is a state in short form again.
def Vis(+i: Nat, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +q: Nat, +Kc: Nat, +E: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +p0: U32, +t0: Nat, +p1: U32, +t1: Nat, +sum: Nat, +a0: Nat, +a1: Nat, +O: On.Bt, +Q: On.Bt, +C: On.Bt, +z: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat) -> Data:
  Sigma<&2, &2, St, x => M.Both({Sd.visit(tm, late, na, nb, t, i, D.work(D.Kt{a0, p0, t0}, D.Kt{a1, p1, t1}, O, Q, C, z, tail2(ds), rest, sold)) == work_st(x, p0, t0, p1, t1) : G.Work}, M.Both(Inv(x, tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum), {size_of(x) == Tu.tally(rest, Tu.Each{}) : Nat}))>

# ---- Swapping the order changes no count ----

def in_swap(+j: Nat, +rest: +List<Nat>, x: On.Bt, +rs: +List<Ta.Page>, +N: Nat, +q: Nat, +Cq: Nat, +E: Nat, +W: Nat, +lag: Nat, +a: Nat, i: Be.In_b(x, rs, N, q, Cq, E, W, lag, a, Tu.tally(rest, Tu.Of{j}))) -> Be.In_b(x, rs, N, q, Cq, E, W, lag, a, Tu.tally(M.swap(rest), Tu.Of{j})):
  %Equal.sym(Nat, Tu.tally(M.swap(rest), Tu.Of{j}), Tu.tally(rest, Tu.Of{j}), Tu.tally_swap(rest, Tu.Of{j})) : Be.In_b(x, rs, N, q, Cq, E, W, lag, a, _)
  i

def way_swap(+j: Nat, +rest: +List<Nat>, x: On.Bt, +ro: +List<Ta.Page>, +R: Nat, i: Way(x, ro, R, Tu.tally(rest, Tu.Of{j}))) -> Way(x, ro, R, Tu.tally(M.swap(rest), Tu.Of{j})):
  %Equal.sym(Nat, Tu.tally(M.swap(rest), Tu.Of{j}), Tu.tally(rest, Tu.Of{j}), Tu.tally_swap(rest, Tu.Of{j})) : Way(x, ro, R, _)
  i

# ---- The gates, the sorter, the node, the sinks and the supply's belts ----

def vis_2(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +q: Nat, +Kc: Nat, +E: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +p0: U32, +t0: Nat, +p1: U32, +t1: Nat, +sum: Nat, +a0: Nat, +a1: Nat, +O: On.Bt, +Q: On.Bt, +C: On.Bt, +z: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, inv: Inv(St{a0, a1, O, Q, C, z, ds, Con{2n, rest}, sold}, tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum)) -> Vis(2n, tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum, a0, a1, O, Q, C, z, ds, rest, sold):
  (w4, r0) = inv
  (w5, r1) = r0
  (i6, r2) = r1
  (cp, r3) = r2
  (or, sm) = r3
  (St{a0, a1, O, Q, C, z, 2n <> ds, rest, sold}, (Sd.still_2(tm, late, na, nb, t, D.Kt{a0, p0, t0}, D.Kt{a1, p1, t1}, z, tail2(ds), rest, sold, O, Q, C), ((w4, (w5, (i6, (cp, (Or.ord_go(2n, ds, rest, Lo.nap(O), Lo.nap(Q), Lo.nap(C), or), sm))))), {==})))

def vis_3(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +q: Nat, +Kc: Nat, +E: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +p0: U32, +t0: Nat, +p1: U32, +t1: Nat, +sum: Nat, +a0: Nat, +a1: Nat, +O: On.Bt, +Q: On.Bt, +C: On.Bt, +z: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, inv: Inv(St{a0, a1, O, Q, C, z, ds, Con{3n, rest}, sold}, tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum)) -> Vis(3n, tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum, a0, a1, O, Q, C, z, ds, rest, sold):
  (w4, r0) = inv
  (w5, r1) = r0
  (i6, r2) = r1
  (cp, r3) = r2
  (or, sm) = r3
  (St{a0, a1, O, Q, C, z, 3n <> ds, rest, sold}, (Sd.still_3(tm, late, na, nb, t, D.Kt{a0, p0, t0}, D.Kt{a1, p1, t1}, z, tail2(ds), rest, sold, O, Q, C), ((w4, (w5, (i6, (cp, (Or.ord_go(3n, ds, rest, Lo.nap(O), Lo.nap(Q), Lo.nap(C), or), sm))))), {==})))

def vis_8(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +q: Nat, +Kc: Nat, +E: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +p0: U32, +t0: Nat, +p1: U32, +t1: Nat, +sum: Nat, +a0: Nat, +a1: Nat, +O: On.Bt, +Q: On.Bt, +C: On.Bt, +z: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, inv: Inv(St{a0, a1, O, Q, C, z, ds, Con{8n, rest}, sold}, tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum)) -> Vis(8n, tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum, a0, a1, O, Q, C, z, ds, rest, sold):
  (w4, r0) = inv
  (w5, r1) = r0
  (i6, r2) = r1
  (cp, r3) = r2
  (or, sm) = r3
  (St{a0, a1, O, Q, C, z, 8n <> ds, rest, sold}, (Sd.still_8(tm, late, na, nb, t, D.Kt{a0, p0, t0}, D.Kt{a1, p1, t1}, z, tail2(ds), rest, sold, O, Q, C), ((w4, (w5, (i6, (cp, (Or.ord_go(8n, ds, rest, Lo.nap(O), Lo.nap(Q), Lo.nap(C), or), sm))))), {==})))

def vis_9(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +q: Nat, +Kc: Nat, +E: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +p0: U32, +t0: Nat, +p1: U32, +t1: Nat, +sum: Nat, +a0: Nat, +a1: Nat, +O: On.Bt, +Q: On.Bt, +C: On.Bt, +z: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, inv: Inv(St{a0, a1, O, Q, C, z, ds, Con{9n, rest}, sold}, tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum)) -> Vis(9n, tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum, a0, a1, O, Q, C, z, ds, rest, sold):
  (w4, r0) = inv
  (w5, r1) = r0
  (i6, r2) = r1
  (cp, r3) = r2
  (or, sm) = r3
  (St{a0, a1, O, Q, C, z, 9n <> ds, rest, sold}, (Sd.still_9(tm, late, na, nb, t, D.Kt{a0, p0, t0}, D.Kt{a1, p1, t1}, z, tail2(ds), rest, sold, O, Q, C), ((w4, (w5, (i6, (cp, (Or.ord_go(9n, ds, rest, Lo.nap(O), Lo.nap(Q), Lo.nap(C), or), sm))))), {==})))

def vis_7.at(b: Bool, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +q: Nat, +Kc: Nat, +E: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +p0: U32, +t0: Nat, +p1: U32, +t1: Nat, +sum: Nat, +a0: Nat, +a1: Nat, +O: On.Bt, +Q: On.Bt, +C: On.Bt, +z: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +e: {Nat.is_eq(Se.tire(z), 60n) == b : Bool}, inv: Inv(St{a0, a1, O, Q, C, z, ds, Con{7n, rest}, sold}, tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum)) -> Vis(7n, tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum, a0, a1, O, Q, C, z, ds, rest, sold):
  match b:
    case False{}:
      (w4, r0) = inv
      (w5, r1) = r0
      (i6, r2) = r1
      (cp, r3) = r2
      (or, sm) = r3
      (St{a0, a1, O, Q, C, Se.tire(z), 7n <> ds, rest, sold}, (Sd.supply_7(False{}, tm, late, na, nb, t, D.Kt{a0, p0, t0}, D.Kt{a1, p1, t1}, z, tail2(ds), rest, sold, O, Q, C, e), ((w4, (w5, (i6, (cp, (Or.ord_go(7n, ds, rest, Lo.nap(O), Lo.nap(Q), Lo.nap(C), or), sm))))), {==})))
    case True{}:
      (w4, r0) = inv
      (w5, r1) = r0
      (i6, r2) = r1
      (cp, r3) = r2
      (or, sm) = r3
      (St{a0, a1, O, Q, C, Se.tire(z), ds, M.swap(rest), sold}, (Sd.supply_7(True{}, tm, late, na, nb, t, D.Kt{a0, p0, t0}, D.Kt{a1, p1, t1}, z, tail2(ds), rest, sold, O, Q, C, e), ((way_swap(4n, rest, O, ro, R0, w4), (way_swap(5n, rest, Q, ro, R1, w5), (in_swap(6n, rest, C, rs, N, q, Kc, E, W, lag, Nat.add(a0, a1), i6), (cp, (Or.ord_nap_7(ds, rest, Lo.nap(O), Lo.nap(Q), Lo.nap(C), or), sm))))), Tu.tally_swap(rest, Tu.Each{}))))

def vis_7(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +q: Nat, +Kc: Nat, +E: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +p0: U32, +t0: Nat, +p1: U32, +t1: Nat, +sum: Nat, +a0: Nat, +a1: Nat, +O: On.Bt, +Q: On.Bt, +C: On.Bt, +z: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, inv: Inv(St{a0, a1, O, Q, C, z, ds, Con{7n, rest}, sold}, tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum)) -> Vis(7n, tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum, a0, a1, O, Q, C, z, ds, rest, sold):
  vis_7.at(Nat.is_eq(Se.tire(z), 60n), tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum, a0, a1, O, Q, C, z, ds, rest, sold, {==}, inv)

# ---- The belts ----

def in_dry(+rs: +List<Ta.Page>, +N: Nat, +q: Nat, +C: Nat, +E: Nat, +W: Nat, +lag: Nat, +a: Nat, +u: Nat, +low: U32, +n: Nat, i: In.In(rs, N, q, C, E, W, lag, a, u, Li.P0{}, low, n)) -> T.Le(n, 60n):
  (w, r) = i
  (k, r2) = r
  (it, d) = r2
  (d1, d2) = d
  d2

def slid_in(v: Li.Slid, +rs: +List<Ta.Page>, +N: Nat, +q: Nat, +C: Nat, +E: Nat, +W: Nat, +lag: Nat, +a: Nat, +u: Nat, i: In.In_s(v, rs, N, q, C, E, W, lag, a, u)) -> Be.In_b(Se.bt(v), rs, N, q, C, E, W, lag, a, u):
  match v:
    case Li.Slid{b, low, g}:
      i

def two_in(+rs: +List<Ta.Page>, +most: Nat, +ok: M.Yes(Ta.pages_fine(rs, rs, On.quick(), most, True{})), +N: Nat, +q: Nat, +C: Nat, +E: Nat, +W: Nat, +lag: Nat, +a: Nat, +u: Nat, +b: Li.Pos, +low: U32, +n: Nat, i: In.In(rs, N, q, C, E, W, lag, a, u, b, low, n)) -> M.No(U32.is_le(M.one(), Li.second(b, On.quick()))):
  (+w, r) = i
  (k, r2) = r
  Ta.k_two(rs, On.quick(), most, True{}, ok, b, low, w, k)


def way_dry(+ro: +List<Ta.Page>, +R: Nat, +u: Nat, +low: U32, +n: Nat, i: Way(On.Bt{Li.P0{}, low, n}, ro, R, u)) -> T.Le(n, 60n):
  Lo.dry_le4(ro, R, u, low, n, i)

def way_none(+ro: +List<Ta.Page>, +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +R: Nat, +u: Nat, +n: Nat, +g: T.Le(n, 60n)) -> Way(On.Bt{Li.P0{}, M.one(), n}, ro, R, u):
  Ou.out_empty(ro, iO, jO, R, u, n, g)

def way_on(+ro: +List<Ta.Page>, +okO: M.Yes(Ro.pages(~Ro.fair, ro, ro)), +R: Nat, +u: Nat, +b: Li.Pos, +low: U32, +n: Nat, i: Way(On.Bt{b, low, n}, ro, R, 1n+u), +h: M.No(Li.at_end(b, On.slow()))) -> Way(Se.bt(Li.stay(b, On.slow())), ro, R, u):
  Ou.bt_out(Li.stay(b, On.slow()), ro, R, u, Ou.out_on(ro, okO, R, u, b, low, n, i, h))

def way_pass(+ro: +List<Ta.Page>, +okO: M.Yes(Ro.pages(~Ro.fair, ro, ro)), +R: Nat, +u: Nat, +b: Li.Pos, +low: U32, +n: Nat, i: Way(On.Bt{b, low, n}, ro, R, 1n+u), +h: M.Yes(Li.at_end(b, On.slow()))) -> Way(Se.bt(Li.pass(b, On.slow())), ro, R, u):
  Ou.bt_out(Li.pass(b, On.slow()), ro, R, u, Ou.out_pass(ro, okO, R, u, b, low, n, i, h))

def way_two(+ro: +List<Ta.Page>, +okO: M.Yes(Ro.pages(~Ro.fair, ro, ro)), +R: Nat, +u: Nat, +b: Li.Pos, +low: U32, +n: Nat, i: Way(On.Bt{b, low, n}, ro, R, u)) -> M.No(U32.is_le(M.one(), Li.second(b, On.slow()))):
  Ou.second(ro, okO, R, u, b, low, n, i)

# B takes one: one more in both together.
def slid_b(v: Li.Slid, +rs: +List<Ta.Page>, +N: Nat, +q: Nat, +C: Nat, +E: Nat, +W: Nat, +lag: Nat, +a: Nat, +b: Nat, +u: Nat, i: In.In_s(v, rs, N, q, C, E, W, lag, 1n+Nat.add(a, b), u)) -> In.In_s(v, rs, N, q, C, E, W, lag, Nat.add(a, 1n+b), u):
  %Equal.sym(Nat, Nat.add(a, 1n+b), 1n+Nat.add(a, b), A.add_succ(a, b)) : In.In_s(v, rs, N, q, C, E, W, lag, _, u)
  i

def held_left(v: Li.Slid) -> {Lo.held(Se.bt(v)) == In.left(v) : Nat}:
  match v:
    case Li.Slid{b, low, g}:
      {==}

def full(+a: Nat, +b: Nat, +h: M.No(Nat.is_lt(a, 20n)), +g: M.No(Nat.is_lt(b, 20n))) -> T.Le(40n, Nat.add(a, b)):
  A.add_le_add(20n, a, 20n, b, Lo.not_lt(a, 20n, h), Lo.not_lt(b, 20n, g))

def left_is(+v: Li.Slid, +c: Nat, +e: {c == In.left(v) : Nat}) -> {c == Lo.held(Se.bt(v)) : Nat}:
  Equal.trans(Nat, c, In.left(v), Lo.held(Se.bt(v)), e, Equal.sym(Nat, Lo.held(Se.bt(v)), In.left(v), held_left(v)))

def stay_4(+v: Li.Slid, +c: Nat, +o: Nat, +sold: Nat, +sum: Nat, +e: {c == In.left(v) : Nat}, +s: {Nat.add(sold, Nat.add(c, o)) == sum : Nat}) -> {Nat.add(sold, Nat.add(Lo.held(Se.bt(v)), o)) == sum : Nat}:
  %left_is(v, c, e) : {Nat.add(sold, Nat.add(_, o)) == sum : Nat}
  s

def stay_5(+v: Li.Slid, +c: Nat, +o: Nat, +sold: Nat, +sum: Nat, +e: {c == In.left(v) : Nat}, +s: {Nat.add(sold, Nat.add(o, c)) == sum : Nat}) -> {Nat.add(sold, Nat.add(o, Lo.held(Se.bt(v)))) == sum : Nat}:
  %left_is(v, c, e) : {Nat.add(sold, Nat.add(o, _)) == sum : Nat}
  s

def pass_4(+v: Li.Slid, +c: Nat, +o: Nat, +sold: Nat, +sum: Nat, +f: {c == 1n+A.pred(c) : Nat}, +e: {A.pred(c) == In.left(v) : Nat}, +s: {Nat.add(sold, Nat.add(c, o)) == sum : Nat}) -> {Nat.add(1n+sold, Nat.add(Lo.held(Se.bt(v)), o)) == sum : Nat}:
  %left_is(v, A.pred(c), e) : {1n+Nat.add(sold, Nat.add(_, o)) == sum : Nat}
  +g = {(%f : {Nat.add(sold, Nat.add(_, o)) == sum : Nat}; s) : {Nat.add(sold, 1n+Nat.add(A.pred(c), o)) == sum : Nat}}
  Equal.trans(Nat, 1n+Nat.add(sold, Nat.add(A.pred(c), o)), Nat.add(sold, 1n+Nat.add(A.pred(c), o)), sum, Equal.sym(Nat, Nat.add(sold, 1n+Nat.add(A.pred(c), o)), 1n+Nat.add(sold, Nat.add(A.pred(c), o)), A.add_succ(sold, Nat.add(A.pred(c), o))), g)

def pass_5(+v: Li.Slid, +c: Nat, +o: Nat, +sold: Nat, +sum: Nat, +f: {c == 1n+A.pred(c) : Nat}, +e: {A.pred(c) == In.left(v) : Nat}, +s: {Nat.add(sold, Nat.add(o, c)) == sum : Nat}) -> {Nat.add(1n+sold, Nat.add(o, Lo.held(Se.bt(v)))) == sum : Nat}:
  %left_is(v, A.pred(c), e) : {1n+Nat.add(sold, Nat.add(o, _)) == sum : Nat}
  +g = {(%f : {Nat.add(sold, Nat.add(o, _)) == sum : Nat}; s) : {Nat.add(sold, Nat.add(o, 1n+A.pred(c))) == sum : Nat}}
  +h = {(%A.add_succ(o, A.pred(c)) : {Nat.add(sold, _) == sum : Nat}; g) : {Nat.add(sold, 1n+Nat.add(o, A.pred(c))) == sum : Nat}}
  Equal.trans(Nat, 1n+Nat.add(sold, Nat.add(o, A.pred(c))), Nat.add(sold, 1n+Nat.add(o, A.pred(c))), sum, Equal.sym(Nat, Nat.add(sold, 1n+Nat.add(o, A.pred(c))), 1n+Nat.add(sold, Nat.add(o, A.pred(c))), A.add_succ(sold, Nat.add(o, A.pred(c)))), h)

def dry_4(e: Bool, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +q: Nat, +Kc: Nat, +E: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +p0: U32, +t0: Nat, +p1: U32, +t1: Nat, +sum: Nat, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), most, True{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ro.pages(~Ro.fair, ro, ro)), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +ht: T.Le(lag, Nat.add(top, N)), +eea: T.Le(E, Nat.mul(5n, q)), +h5a: T.Le(Nat.mul(most, N), Nat.mul(5n, q)), +h4a: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(45n, q), Kc)), +a0: Nat, +a1: Nat, +Q: On.Bt, +C: On.Bt, +z: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +low: U32, +n: Nat, +g: {Nat.is_eq(1n+n, 60n) == e : Bool}, +l: {Nat.is_lt(n, 60n) == True{} : Bool}, +w: {Nat.is_eq(n, 60n) == False{} : Bool}, inv: Inv(St{a0, a1, On.Bt{Li.P0{}, low, n}, Q, C, z, ds, Con{4n, rest}, sold}, tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum)) -> Vis(4n, tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum, a0, a1, On.Bt{Li.P0{}, low, n}, Q, C, z, ds, rest, sold):
  match e:
    case False{}:
      (w4, r0) = inv
      (w5, r1) = r0
      (i6, r2) = r1
      (cp, r3) = r2
      (or, sm) = r3
      (St{a0, a1, On.Bt{Li.P0{}, M.one(), 1n+n}, Q, C, z, 4n <> ds, rest, sold}, (Sd.idle_4(tm, late, na, nb, t, D.Kt{a0, p0, t0}, D.Kt{a1, p1, t1}, z, tail2(ds), rest, sold, Q, C, low, n, l, g), ((way_none(ro, iO, jO, R0, Tu.tally(rest, Tu.Of{4n}), 1n+n, Lo.lt_le(n, 60n, l)), (w5, (i6, (cp, (Or.ord_same(4n <> ds, rest, n, Lo.nap(Q), Lo.nap(C), 1n+n, Lo.nap(Q), Lo.nap(C), Lo.off_two(Nat.is_eq(n, 60n), Nat.is_eq(1n+n, 60n), w, g), {==}, {==}, Or.ord_go(4n, ds, rest, n, Lo.nap(Q), Lo.nap(C), or)), sm))))), {==})))
    case True{}:
      (w4, r0) = inv
      (w5, r1) = r0
      (i6, r2) = r1
      (cp, r3) = r2
      (or, sm) = r3
      (St{a0, a1, On.Bt{Li.P0{}, M.one(), 1n+n}, Q, C, z, ds, M.swap(rest), sold}, (Sd.sleep_4(tm, late, na, nb, t, D.Kt{a0, p0, t0}, D.Kt{a1, p1, t1}, z, tail2(ds), rest, sold, Q, C, low, n, l, g), ((way_none(ro, iO, jO, R0, Tu.tally(M.swap(rest), Tu.Of{4n}), 1n+n, Lo.lt_le(n, 60n, l)), (way_swap(5n, rest, Q, ro, R1, w5), (in_swap(6n, rest, C, rs, N, q, Kc, E, W, lag, Nat.add(a0, a1), i6), (cp, (Or.ord_nap_4(ds, rest, n, Lo.nap(Q), Lo.nap(C), 1n+n, g, w, or), sm))))), Tu.tally_swap(rest, Tu.Each{}))))

def put_4(+v: Li.Slid, +sold2: Nat, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +q: Nat, +Kc: Nat, +E: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +p0: U32, +t0: Nat, +p1: U32, +t1: Nat, +sum: Nat, +a0: Nat, +a1: Nat, +Q: On.Bt, +C: On.Bt, +z: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +w: {Nat.is_eq(n, 60n) == False{} : Bool},
  +e: {Sd.visit(tm, late, na, nb, t, 4n, D.work(D.Kt{a0, p0, t0}, D.Kt{a1, p1, t1}, On.Bt{b, low, n}, Q, C, z, tail2(ds), rest, sold)) == D.work(D.Kt{a0, p0, t0}, D.Kt{a1, p1, t1}, Se.bt(v), Q, C, z, 4n <> tail2(ds), rest, sold2) : G.Work}, new: Way(Se.bt(v), ro, R0, Tu.tally(rest, Tu.Of{4n})), w5: Way(Q, ro, R1, Tu.tally(rest, Tu.Of{5n})), i6: Be.In_b(C, rs, N, q, Kc, E, W, lag, Nat.add(a0, a1), Tu.tally(rest, Tu.Of{6n})), cp: M.Both(T.Le(a0, 20n), T.Le(a1, 20n)), or: Or.Ord(ds, Con{4n, rest}, n, Lo.nap(Q), Lo.nap(C)), sm: {Nat.add(sold2, Nat.add(Lo.held(Se.bt(v)), Lo.held(Q))) == sum : Nat}) -> Vis(4n, tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum, a0, a1, On.Bt{b, low, n}, Q, C, z, ds, rest, sold):
  (St{a0, a1, Se.bt(v), Q, C, z, 4n <> ds, rest, sold2}, (e, ((new, (w5, (i6, (cp, (Or.ord_same(4n <> ds, rest, n, Lo.nap(Q), Lo.nap(C), Lo.nap(Se.bt(v)), Lo.nap(Q), Lo.nap(C), Lo.awake_slid(v, n, w), {==}, {==}, Or.ord_go(4n, ds, rest, n, Lo.nap(Q), Lo.nap(C), or)), sm))))), {==})))

def wet_4(e1: Bool, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +q: Nat, +Kc: Nat, +E: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +p0: U32, +t0: Nat, +p1: U32, +t1: Nat, +sum: Nat, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), most, True{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ro.pages(~Ro.fair, ro, ro)), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +ht: T.Le(lag, Nat.add(top, N)), +eea: T.Le(E, Nat.mul(5n, q)), +h5a: T.Le(Nat.mul(most, N), Nat.mul(5n, q)), +h4a: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(45n, q), Kc)), +a0: Nat, +a1: Nat, +Q: On.Bt, +C: On.Bt, +z: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +so: M.Yes(Li.some(b)), +w: {Nat.is_eq(n, 60n) == False{} : Bool}, +mine: Way(On.Bt{b, low, n}, ro, R0, 1n+Tu.tally(rest, Tu.Of{4n})), w5: Way(Q, ro, R1, Tu.tally(rest, Tu.Of{5n})), i6: Be.In_b(C, rs, N, q, Kc, E, W, lag, Nat.add(a0, a1), Tu.tally(rest, Tu.Of{6n})), cp: M.Both(T.Le(a0, 20n), T.Le(a1, 20n)), or: Or.Ord(ds, Con{4n, rest}, n, Lo.nap(Q), Lo.nap(C)), +sm: {Nat.add(sold, Nat.add(Li.count(b), Lo.held(Q))) == sum : Nat},
  +g1: {Li.at_end(b, On.slow()) == e1 : Bool}) -> Vis(4n, tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum, a0, a1, On.Bt{b, low, n}, Q, C, z, ds, rest, sold):
  match e1:
    case False{}:
      put_4(Li.stay(b, On.slow()), sold, tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum, a0, a1, Q, C, z, ds, rest, sold, b, low, n, w, Sd.stays_4(tm, late, na, nb, t, D.Kt{a0, p0, t0}, D.Kt{a1, p1, t1}, z, tail2(ds), rest, sold, Q, C, b, low, n, so, g1), way_on(ro, okO, R0, Tu.tally(rest, Tu.Of{4n}), b, low, n, mine, g1), w5, i6, cp, or, stay_4(Li.stay(b, On.slow()), Li.count(b), Lo.held(Q), sold, sum, In.stay_left(b, On.slow()), sm))
    case True{}:
      put_4(Li.pass(b, On.slow()), 1n+sold, tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum, a0, a1, Q, C, z, ds, rest, sold, b, low, n, w, Sd.goes_4(tm, late, na, nb, t, D.Kt{a0, p0, t0}, D.Kt{a1, p1, t1}, z, tail2(ds), rest, sold, Q, C, b, low, n, so, g1, way_two(ro, okO, R0, 1n+Tu.tally(rest, Tu.Of{4n}), b, low, n, mine)), way_pass(ro, okO, R0, Tu.tally(rest, Tu.Of{4n}), b, low, n, mine, g1), w5, i6, cp, or, pass_4(Li.pass(b, On.slow()), Li.count(b), Lo.held(Q), sold, sum, In.full_count(b, so), In.pass_left(b, On.slow()), sm))

def vis_4.b(b: Li.Pos, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +q: Nat, +Kc: Nat, +E: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +p0: U32, +t0: Nat, +p1: U32, +t1: Nat, +sum: Nat, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), most, True{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ro.pages(~Ro.fair, ro, ro)), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +ht: T.Le(lag, Nat.add(top, N)), +eea: T.Le(E, Nat.mul(5n, q)), +h5a: T.Le(Nat.mul(most, N), Nat.mul(5n, q)), +h4a: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(45n, q), Kc)), +a0: Nat, +a1: Nat, +Q: On.Bt, +C: On.Bt, +z: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +low: U32, +n: Nat, +w: {Nat.is_eq(n, 60n) == False{} : Bool}, inv: Inv(St{a0, a1, On.Bt{b, low, n}, Q, C, z, ds, Con{4n, rest}, sold}, tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum)) -> Vis(4n, tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum, a0, a1, On.Bt{b, low, n}, Q, C, z, ds, rest, sold):
  match b:
    case Li.P0{}:
      (+mine, r0) = inv
      (w5, r1) = r0
      (i6, r2) = r1
      (cp, r3) = r2
      (or, sm) = r3
      +l = {Lo.lt_of(n, way_dry(ro, R0, 1n+Tu.tally(rest, Tu.Of{4n}), low, n, mine), w) : {Nat.is_lt(n, 60n) == True{} : Bool}}
      dry_4(Nat.is_eq(1n+n, 60n), tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum, okI, iI, jI, okO, iO, jO, ht, eea, h5a, h4a, a0, a1, Q, C, z, ds, rest, sold, low, n, {==}, l, w, (mine, (w5, (i6, (cp, (or, sm))))))
    case Li.P1{+h0}:
      (w4, r0) = inv
      (w5, r1) = r0
      (i6, r2) = r1
      (cp, r3) = r2
      (or, sm) = r3
      wet_4(Li.at_end(Li.P1{h0}, On.slow()), tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum, okI, iI, jI, okO, iO, jO, ht, eea, h5a, h4a, a0, a1, Q, C, z, ds, rest, sold, Li.P1{h0}, low, n, {==}, w, w4, w5, i6, cp, or, sm, {==})
    case Li.P2{+h0, +h1}:
      (w4, r0) = inv
      (w5, r1) = r0
      (i6, r2) = r1
      (cp, r3) = r2
      (or, sm) = r3
      wet_4(Li.at_end(Li.P2{h0, h1}, On.slow()), tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum, okI, iI, jI, okO, iO, jO, ht, eea, h5a, h4a, a0, a1, Q, C, z, ds, rest, sold, Li.P2{h0, h1}, low, n, {==}, w, w4, w5, i6, cp, or, sm, {==})
    case Li.P3{+h0, +h1, +h2}:
      (w4, r0) = inv
      (w5, r1) = r0
      (i6, r2) = r1
      (cp, r3) = r2
      (or, sm) = r3
      wet_4(Li.at_end(Li.P3{h0, h1, h2}, On.slow()), tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum, okI, iI, jI, okO, iO, jO, ht, eea, h5a, h4a, a0, a1, Q, C, z, ds, rest, sold, Li.P3{h0, h1, h2}, low, n, {==}, w, w4, w5, i6, cp, or, sm, {==})

def awake_4(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +q: Nat, +Kc: Nat, +E: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +p0: U32, +t0: Nat, +p1: U32, +t1: Nat, +sum: Nat, +a0: Nat, +a1: Nat, +O: On.Bt, +Q: On.Bt, +C: On.Bt, +z: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +n: Nat, +e: {Lo.nap(O) == n : Nat}, inv: Inv(St{a0, a1, O, Q, C, z, ds, Con{4n, rest}, sold}, tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum)) -> {Nat.is_eq(n, 60n) == False{} : Bool}:
  (w4, r0) = inv
  (w5, r1) = r0
  (i6, r2) = r1
  (cp, r3) = r2
  (or, sm) = r3
  %e : {Nat.is_eq(_, 60n) == False{} : Bool}
  Or.own_4(ds, rest, Lo.nap(O), Lo.nap(Q), Lo.nap(C), or)

def vis_4(O: On.Bt, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +q: Nat, +Kc: Nat, +E: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +p0: U32, +t0: Nat, +p1: U32, +t1: Nat, +sum: Nat, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), most, True{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ro.pages(~Ro.fair, ro, ro)), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +ht: T.Le(lag, Nat.add(top, N)), +eea: T.Le(E, Nat.mul(5n, q)), +h5a: T.Le(Nat.mul(most, N), Nat.mul(5n, q)), +h4a: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(45n, q), Kc)), +a0: Nat, +a1: Nat, +Q: On.Bt, +C: On.Bt, +z: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +inv: Inv(St{a0, a1, O, Q, C, z, ds, Con{4n, rest}, sold}, tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum)) -> Vis(4n, tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum, a0, a1, O, Q, C, z, ds, rest, sold):
  match O:
    case On.Bt{+b, +low, +n}:
      vis_4.b(b, tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum, okI, iI, jI, okO, iO, jO, ht, eea, h5a, h4a, a0, a1, Q, C, z, ds, rest, sold, low, n, awake_4(tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum, a0, a1, On.Bt{b, low, n}, Q, C, z, ds, rest, sold, n, {==}, inv), inv)

def dry_5(e: Bool, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +q: Nat, +Kc: Nat, +E: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +p0: U32, +t0: Nat, +p1: U32, +t1: Nat, +sum: Nat, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), most, True{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ro.pages(~Ro.fair, ro, ro)), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +ht: T.Le(lag, Nat.add(top, N)), +eea: T.Le(E, Nat.mul(5n, q)), +h5a: T.Le(Nat.mul(most, N), Nat.mul(5n, q)), +h4a: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(45n, q), Kc)), +a0: Nat, +a1: Nat, +O: On.Bt, +C: On.Bt, +z: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +low: U32, +n: Nat, +g: {Nat.is_eq(1n+n, 60n) == e : Bool}, +l: {Nat.is_lt(n, 60n) == True{} : Bool}, +w: {Nat.is_eq(n, 60n) == False{} : Bool}, inv: Inv(St{a0, a1, O, On.Bt{Li.P0{}, low, n}, C, z, ds, Con{5n, rest}, sold}, tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum)) -> Vis(5n, tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum, a0, a1, O, On.Bt{Li.P0{}, low, n}, C, z, ds, rest, sold):
  match e:
    case False{}:
      (w4, r0) = inv
      (w5, r1) = r0
      (i6, r2) = r1
      (cp, r3) = r2
      (or, sm) = r3
      (St{a0, a1, O, On.Bt{Li.P0{}, M.one(), 1n+n}, C, z, 5n <> ds, rest, sold}, (Sd.idle_5(tm, late, na, nb, t, D.Kt{a0, p0, t0}, D.Kt{a1, p1, t1}, z, tail2(ds), rest, sold, O, C, low, n, l, g), ((w4, (way_none(ro, iO, jO, R1, Tu.tally(rest, Tu.Of{5n}), 1n+n, Lo.lt_le(n, 60n, l)), (i6, (cp, (Or.ord_same(5n <> ds, rest, Lo.nap(O), n, Lo.nap(C), Lo.nap(O), 1n+n, Lo.nap(C), {==}, Lo.off_two(Nat.is_eq(n, 60n), Nat.is_eq(1n+n, 60n), w, g), {==}, Or.ord_go(5n, ds, rest, Lo.nap(O), n, Lo.nap(C), or)), sm))))), {==})))
    case True{}:
      (w4, r0) = inv
      (w5, r1) = r0
      (i6, r2) = r1
      (cp, r3) = r2
      (or, sm) = r3
      (St{a0, a1, O, On.Bt{Li.P0{}, M.one(), 1n+n}, C, z, ds, M.swap(rest), sold}, (Sd.sleep_5(tm, late, na, nb, t, D.Kt{a0, p0, t0}, D.Kt{a1, p1, t1}, z, tail2(ds), rest, sold, O, C, low, n, l, g), ((way_swap(4n, rest, O, ro, R0, w4), (way_none(ro, iO, jO, R1, Tu.tally(M.swap(rest), Tu.Of{5n}), 1n+n, Lo.lt_le(n, 60n, l)), (in_swap(6n, rest, C, rs, N, q, Kc, E, W, lag, Nat.add(a0, a1), i6), (cp, (Or.ord_nap_5(ds, rest, Lo.nap(O), n, Lo.nap(C), 1n+n, g, w, or), sm))))), Tu.tally_swap(rest, Tu.Each{}))))

def put_5(+v: Li.Slid, +sold2: Nat, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +q: Nat, +Kc: Nat, +E: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +p0: U32, +t0: Nat, +p1: U32, +t1: Nat, +sum: Nat, +a0: Nat, +a1: Nat, +O: On.Bt, +C: On.Bt, +z: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +w: {Nat.is_eq(n, 60n) == False{} : Bool},
  +e: {Sd.visit(tm, late, na, nb, t, 5n, D.work(D.Kt{a0, p0, t0}, D.Kt{a1, p1, t1}, O, On.Bt{b, low, n}, C, z, tail2(ds), rest, sold)) == D.work(D.Kt{a0, p0, t0}, D.Kt{a1, p1, t1}, O, Se.bt(v), C, z, 5n <> tail2(ds), rest, sold2) : G.Work}, new: Way(Se.bt(v), ro, R1, Tu.tally(rest, Tu.Of{5n})), w4: Way(O, ro, R0, Tu.tally(rest, Tu.Of{4n})), i6: Be.In_b(C, rs, N, q, Kc, E, W, lag, Nat.add(a0, a1), Tu.tally(rest, Tu.Of{6n})), cp: M.Both(T.Le(a0, 20n), T.Le(a1, 20n)), or: Or.Ord(ds, Con{5n, rest}, Lo.nap(O), n, Lo.nap(C)), sm: {Nat.add(sold2, Nat.add(Lo.held(O), Lo.held(Se.bt(v)))) == sum : Nat}) -> Vis(5n, tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum, a0, a1, O, On.Bt{b, low, n}, C, z, ds, rest, sold):
  (St{a0, a1, O, Se.bt(v), C, z, 5n <> ds, rest, sold2}, (e, ((w4, (new, (i6, (cp, (Or.ord_same(5n <> ds, rest, Lo.nap(O), n, Lo.nap(C), Lo.nap(O), Lo.nap(Se.bt(v)), Lo.nap(C), {==}, Lo.awake_slid(v, n, w), {==}, Or.ord_go(5n, ds, rest, Lo.nap(O), n, Lo.nap(C), or)), sm))))), {==})))

def wet_5(e1: Bool, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +q: Nat, +Kc: Nat, +E: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +p0: U32, +t0: Nat, +p1: U32, +t1: Nat, +sum: Nat, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), most, True{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ro.pages(~Ro.fair, ro, ro)), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +ht: T.Le(lag, Nat.add(top, N)), +eea: T.Le(E, Nat.mul(5n, q)), +h5a: T.Le(Nat.mul(most, N), Nat.mul(5n, q)), +h4a: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(45n, q), Kc)), +a0: Nat, +a1: Nat, +O: On.Bt, +C: On.Bt, +z: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +so: M.Yes(Li.some(b)), +w: {Nat.is_eq(n, 60n) == False{} : Bool}, +mine: Way(On.Bt{b, low, n}, ro, R1, 1n+Tu.tally(rest, Tu.Of{5n})), w4: Way(O, ro, R0, Tu.tally(rest, Tu.Of{4n})), i6: Be.In_b(C, rs, N, q, Kc, E, W, lag, Nat.add(a0, a1), Tu.tally(rest, Tu.Of{6n})), cp: M.Both(T.Le(a0, 20n), T.Le(a1, 20n)), or: Or.Ord(ds, Con{5n, rest}, Lo.nap(O), n, Lo.nap(C)), +sm: {Nat.add(sold, Nat.add(Lo.held(O), Li.count(b))) == sum : Nat},
  +g1: {Li.at_end(b, On.slow()) == e1 : Bool}) -> Vis(5n, tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum, a0, a1, O, On.Bt{b, low, n}, C, z, ds, rest, sold):
  match e1:
    case False{}:
      put_5(Li.stay(b, On.slow()), sold, tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum, a0, a1, O, C, z, ds, rest, sold, b, low, n, w, Sd.stays_5(tm, late, na, nb, t, D.Kt{a0, p0, t0}, D.Kt{a1, p1, t1}, z, tail2(ds), rest, sold, O, C, b, low, n, so, g1), way_on(ro, okO, R1, Tu.tally(rest, Tu.Of{5n}), b, low, n, mine, g1), w4, i6, cp, or, stay_5(Li.stay(b, On.slow()), Li.count(b), Lo.held(O), sold, sum, In.stay_left(b, On.slow()), sm))
    case True{}:
      put_5(Li.pass(b, On.slow()), 1n+sold, tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum, a0, a1, O, C, z, ds, rest, sold, b, low, n, w, Sd.goes_5(tm, late, na, nb, t, D.Kt{a0, p0, t0}, D.Kt{a1, p1, t1}, z, tail2(ds), rest, sold, O, C, b, low, n, so, g1, way_two(ro, okO, R1, 1n+Tu.tally(rest, Tu.Of{5n}), b, low, n, mine)), way_pass(ro, okO, R1, Tu.tally(rest, Tu.Of{5n}), b, low, n, mine, g1), w4, i6, cp, or, pass_5(Li.pass(b, On.slow()), Li.count(b), Lo.held(O), sold, sum, In.full_count(b, so), In.pass_left(b, On.slow()), sm))

def vis_5.b(b: Li.Pos, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +q: Nat, +Kc: Nat, +E: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +p0: U32, +t0: Nat, +p1: U32, +t1: Nat, +sum: Nat, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), most, True{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ro.pages(~Ro.fair, ro, ro)), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +ht: T.Le(lag, Nat.add(top, N)), +eea: T.Le(E, Nat.mul(5n, q)), +h5a: T.Le(Nat.mul(most, N), Nat.mul(5n, q)), +h4a: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(45n, q), Kc)), +a0: Nat, +a1: Nat, +O: On.Bt, +C: On.Bt, +z: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +low: U32, +n: Nat, +w: {Nat.is_eq(n, 60n) == False{} : Bool}, inv: Inv(St{a0, a1, O, On.Bt{b, low, n}, C, z, ds, Con{5n, rest}, sold}, tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum)) -> Vis(5n, tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum, a0, a1, O, On.Bt{b, low, n}, C, z, ds, rest, sold):
  match b:
    case Li.P0{}:
      (w4, r0) = inv
      (+mine, r1) = r0
      (i6, r2) = r1
      (cp, r3) = r2
      (or, sm) = r3
      +l = {Lo.lt_of(n, way_dry(ro, R1, 1n+Tu.tally(rest, Tu.Of{5n}), low, n, mine), w) : {Nat.is_lt(n, 60n) == True{} : Bool}}
      dry_5(Nat.is_eq(1n+n, 60n), tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum, okI, iI, jI, okO, iO, jO, ht, eea, h5a, h4a, a0, a1, O, C, z, ds, rest, sold, low, n, {==}, l, w, (w4, (mine, (i6, (cp, (or, sm))))))
    case Li.P1{+h0}:
      (w4, r0) = inv
      (w5, r1) = r0
      (i6, r2) = r1
      (cp, r3) = r2
      (or, sm) = r3
      wet_5(Li.at_end(Li.P1{h0}, On.slow()), tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum, okI, iI, jI, okO, iO, jO, ht, eea, h5a, h4a, a0, a1, O, C, z, ds, rest, sold, Li.P1{h0}, low, n, {==}, w, w5, w4, i6, cp, or, sm, {==})
    case Li.P2{+h0, +h1}:
      (w4, r0) = inv
      (w5, r1) = r0
      (i6, r2) = r1
      (cp, r3) = r2
      (or, sm) = r3
      wet_5(Li.at_end(Li.P2{h0, h1}, On.slow()), tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum, okI, iI, jI, okO, iO, jO, ht, eea, h5a, h4a, a0, a1, O, C, z, ds, rest, sold, Li.P2{h0, h1}, low, n, {==}, w, w5, w4, i6, cp, or, sm, {==})
    case Li.P3{+h0, +h1, +h2}:
      (w4, r0) = inv
      (w5, r1) = r0
      (i6, r2) = r1
      (cp, r3) = r2
      (or, sm) = r3
      wet_5(Li.at_end(Li.P3{h0, h1, h2}, On.slow()), tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum, okI, iI, jI, okO, iO, jO, ht, eea, h5a, h4a, a0, a1, O, C, z, ds, rest, sold, Li.P3{h0, h1, h2}, low, n, {==}, w, w5, w4, i6, cp, or, sm, {==})

def awake_5(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +q: Nat, +Kc: Nat, +E: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +p0: U32, +t0: Nat, +p1: U32, +t1: Nat, +sum: Nat, +a0: Nat, +a1: Nat, +O: On.Bt, +Q: On.Bt, +C: On.Bt, +z: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +n: Nat, +e: {Lo.nap(Q) == n : Nat}, inv: Inv(St{a0, a1, O, Q, C, z, ds, Con{5n, rest}, sold}, tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum)) -> {Nat.is_eq(n, 60n) == False{} : Bool}:
  (w4, r0) = inv
  (w5, r1) = r0
  (i6, r2) = r1
  (cp, r3) = r2
  (or, sm) = r3
  %e : {Nat.is_eq(_, 60n) == False{} : Bool}
  Or.own_5(ds, rest, Lo.nap(O), Lo.nap(Q), Lo.nap(C), or)

def vis_5(Q: On.Bt, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +q: Nat, +Kc: Nat, +E: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +p0: U32, +t0: Nat, +p1: U32, +t1: Nat, +sum: Nat, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), most, True{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ro.pages(~Ro.fair, ro, ro)), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +ht: T.Le(lag, Nat.add(top, N)), +eea: T.Le(E, Nat.mul(5n, q)), +h5a: T.Le(Nat.mul(most, N), Nat.mul(5n, q)), +h4a: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(45n, q), Kc)), +a0: Nat, +a1: Nat, +O: On.Bt, +C: On.Bt, +z: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +inv: Inv(St{a0, a1, O, Q, C, z, ds, Con{5n, rest}, sold}, tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum)) -> Vis(5n, tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum, a0, a1, O, Q, C, z, ds, rest, sold):
  match Q:
    case On.Bt{+b, +low, +n}:
      vis_5.b(b, tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum, okI, iI, jI, okO, iO, jO, ht, eea, h5a, h4a, a0, a1, O, C, z, ds, rest, sold, low, n, awake_5(tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum, a0, a1, O, On.Bt{b, low, n}, C, z, ds, rest, sold, n, {==}, inv), inv)

def dry_6(e: Bool, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +q: Nat, +Kc: Nat, +E: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +p0: U32, +t0: Nat, +p1: U32, +t1: Nat, +sum: Nat, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), most, True{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ro.pages(~Ro.fair, ro, ro)), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +ht: T.Le(lag, Nat.add(top, N)), +eea: T.Le(E, Nat.mul(5n, q)), +h5a: T.Le(Nat.mul(most, N), Nat.mul(5n, q)), +h4a: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(45n, q), Kc)), +a0: Nat, +a1: Nat, +O: On.Bt, +Q: On.Bt, +z: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +low: U32, +n: Nat, +g: {Nat.is_eq(1n+n, 60n) == e : Bool}, +l: {Nat.is_lt(n, 60n) == True{} : Bool}, +w: {Nat.is_eq(n, 60n) == False{} : Bool}, inv: Inv(St{a0, a1, O, Q, On.Bt{Li.P0{}, low, n}, z, ds, Con{6n, rest}, sold}, tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum)) -> Vis(6n, tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum, a0, a1, O, Q, On.Bt{Li.P0{}, low, n}, z, ds, rest, sold):
  match e:
    case False{}:
      (w4, r0) = inv
      (w5, r1) = r0
      (i6, r2) = r1
      (cp, r3) = r2
      (or, sm) = r3
      (St{a0, a1, O, Q, On.Bt{Li.P0{}, M.one(), 1n+n}, z, 6n <> ds, rest, sold}, (Sd.idle_6(tm, late, na, nb, t, D.Kt{a0, p0, t0}, D.Kt{a1, p1, t1}, z, tail2(ds), rest, sold, O, Q, low, n, l, g), ((w4, (w5, (In.in_nap(rs, N, q, Kc, E, W, lag, Nat.add(a0, a1), Tu.tally(rest, Tu.Of{6n}), low, n, 1n+n, eea, i6, iI, jI, Lo.lt_le(n, 60n, l)), (cp, (Or.ord_same(6n <> ds, rest, Lo.nap(O), Lo.nap(Q), n, Lo.nap(O), Lo.nap(Q), 1n+n, {==}, {==}, Lo.off_two(Nat.is_eq(n, 60n), Nat.is_eq(1n+n, 60n), w, g), Or.ord_go(6n, ds, rest, Lo.nap(O), Lo.nap(Q), n, or)), sm))))), {==})))
    case True{}:
      (w4, r0) = inv
      (w5, r1) = r0
      (i6, r2) = r1
      (cp, r3) = r2
      (or, sm) = r3
      (St{a0, a1, O, Q, On.Bt{Li.P0{}, M.one(), 1n+n}, z, ds, M.swap(rest), sold}, (Sd.sleep_6(tm, late, na, nb, t, D.Kt{a0, p0, t0}, D.Kt{a1, p1, t1}, z, tail2(ds), rest, sold, O, Q, low, n, l, g), ((way_swap(4n, rest, O, ro, R0, w4), (way_swap(5n, rest, Q, ro, R1, w5), (in_swap(6n, rest, On.Bt{Li.P0{}, M.one(), 1n+n}, rs, N, q, Kc, E, W, lag, Nat.add(a0, a1), In.in_nap(rs, N, q, Kc, E, W, lag, Nat.add(a0, a1), Tu.tally(rest, Tu.Of{6n}), low, n, 1n+n, eea, i6, iI, jI, Lo.lt_le(n, 60n, l))), (cp, (Or.ord_nap_6(ds, rest, Lo.nap(O), Lo.nap(Q), n, 1n+n, g, w, or), sm))))), Tu.tally_swap(rest, Tu.Each{}))))

def put_6(+v: Li.Slid, +a2: Nat, +b2: Nat, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +q: Nat, +Kc: Nat, +E: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +p0: U32, +t0: Nat, +p1: U32, +t1: Nat, +sum: Nat, +a0: Nat, +a1: Nat, +O: On.Bt, +Q: On.Bt, +z: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +w: {Nat.is_eq(n, 60n) == False{} : Bool},
  +e: {Sd.visit(tm, late, na, nb, t, 6n, D.work(D.Kt{a0, p0, t0}, D.Kt{a1, p1, t1}, O, Q, On.Bt{b, low, n}, z, tail2(ds), rest, sold)) == D.work(D.Kt{a2, p0, t0}, D.Kt{b2, p1, t1}, O, Q, Se.bt(v), z, 6n <> tail2(ds), rest, sold) : G.Work}, new: In.In_s(v, rs, N, q, Kc, E, W, lag, Nat.add(a2, b2), Tu.tally(rest, Tu.Of{6n})), w4: Way(O, ro, R0, Tu.tally(rest, Tu.Of{4n})), w5: Way(Q, ro, R1, Tu.tally(rest, Tu.Of{5n})), cp: M.Both(T.Le(a2, 20n), T.Le(b2, 20n)), or: Or.Ord(ds, Con{6n, rest}, Lo.nap(O), Lo.nap(Q), n), sm: {Nat.add(sold, Nat.add(Lo.held(O), Lo.held(Q))) == sum : Nat}) -> Vis(6n, tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum, a0, a1, O, Q, On.Bt{b, low, n}, z, ds, rest, sold):
  (St{a2, b2, O, Q, Se.bt(v), z, 6n <> ds, rest, sold}, (e, ((w4, (w5, (slid_in(v, rs, N, q, Kc, E, W, lag, Nat.add(a2, b2), Tu.tally(rest, Tu.Of{6n}), new), (cp, (Or.ord_same(6n <> ds, rest, Lo.nap(O), Lo.nap(Q), n, Lo.nap(O), Lo.nap(Q), Lo.nap(Se.bt(v)), {==}, {==}, Lo.awake_slid(v, n, w), Or.ord_go(6n, ds, rest, Lo.nap(O), Lo.nap(Q), n, or)), sm))))), {==})))

def wet_6(e1: Bool, e2: Bool, e3: Bool, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +q: Nat, +Kc: Nat, +E: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +p0: U32, +t0: Nat, +p1: U32, +t1: Nat, +sum: Nat, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), most, True{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ro.pages(~Ro.fair, ro, ro)), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +ht: T.Le(lag, Nat.add(top, N)), +eea: T.Le(E, Nat.mul(5n, q)), +h5a: T.Le(Nat.mul(most, N), Nat.mul(5n, q)), +h4a: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(45n, q), Kc)), +a0: Nat, +a1: Nat, +O: On.Bt, +Q: On.Bt, +z: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +so: M.Yes(Li.some(b)), +w: {Nat.is_eq(n, 60n) == False{} : Bool}, +mine: In.In(rs, N, q, Kc, E, W, lag, Nat.add(a0, a1), 1n+Tu.tally(rest, Tu.Of{6n}), b, low, n), w4: Way(O, ro, R0, Tu.tally(rest, Tu.Of{4n})), w5: Way(Q, ro, R1, Tu.tally(rest, Tu.Of{5n})), +cp: M.Both(T.Le(a0, 20n), T.Le(a1, 20n)), or: Or.Ord(ds, Con{6n, rest}, Lo.nap(O), Lo.nap(Q), n), sm: {Nat.add(sold, Nat.add(Lo.held(O), Lo.held(Q))) == sum : Nat},
  +g1: {Li.at_end(b, On.quick()) == e1 : Bool}, +g2: {Nat.is_lt(a0, 20n) == e2 : Bool}, +g3: {Nat.is_lt(a1, 20n) == e3 : Bool}) -> Vis(6n, tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum, a0, a1, O, Q, On.Bt{b, low, n}, z, ds, rest, sold):
  match e1 e2 e3:
    case False{} e2 e3:
      put_6(Li.stay(b, On.quick()), a0, a1, tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum, a0, a1, O, Q, z, ds, rest, sold, b, low, n, w, Sd.stays_6(tm, late, na, nb, t, D.Kt{a0, p0, t0}, D.Kt{a1, p1, t1}, z, tail2(ds), rest, sold, O, Q, b, low, n, so, g1), In.in_on(rs, On.quick(), most, okI, N, q, Kc, E, W, lag, Nat.add(a0, a1), Tu.tally(rest, Tu.Of{6n}), b, low, n, eea, mine, g1), w4, w5, cp, or, sm)
    case True{} True{} +e3:
      put_6(Li.pass(b, On.quick()), 1n+a0, a1, tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum, a0, a1, O, Q, z, ds, rest, sold, b, low, n, w, Sd.first_6(e3, tm, late, na, nb, t, D.Kt{a0, p0, t0}, D.Kt{a1, p1, t1}, z, tail2(ds), rest, sold, O, Q, b, low, n, so, g1, two_in(rs, most, okI, N, q, Kc, E, W, lag, Nat.add(a0, a1), 1n+Tu.tally(rest, Tu.Of{6n}), b, low, n, mine), g2, g3), In.in_pass(rs, On.quick(), most, okI, N, q, Kc, E, W, lag, Nat.add(a0, a1), Tu.tally(rest, Tu.Of{6n}), b, low, n, eea, mine, so, g1), w4, w5, (Lo.lt_le(a0, 20n, g2), M.snd(T.Le(a0, 20n), T.Le(a1, 20n), cp)), or, sm)
    case True{} False{} True{}:
      put_6(Li.pass(b, On.quick()), a0, 1n+a1, tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum, a0, a1, O, Q, z, ds, rest, sold, b, low, n, w, Sd.second_6(tm, late, na, nb, t, D.Kt{a0, p0, t0}, D.Kt{a1, p1, t1}, z, tail2(ds), rest, sold, O, Q, b, low, n, so, g1, two_in(rs, most, okI, N, q, Kc, E, W, lag, Nat.add(a0, a1), 1n+Tu.tally(rest, Tu.Of{6n}), b, low, n, mine), g2, g3), slid_b(Li.pass(b, On.quick()), rs, N, q, Kc, E, W, lag, a0, a1, Tu.tally(rest, Tu.Of{6n}), In.in_pass(rs, On.quick(), most, okI, N, q, Kc, E, W, lag, Nat.add(a0, a1), Tu.tally(rest, Tu.Of{6n}), b, low, n, eea, mine, so, g1)), w4, w5, (M.fst(T.Le(a0, 20n), T.Le(a1, 20n), cp), Lo.lt_le(a1, 20n, g3)), or, sm)
    case True{} False{} False{}:
      put_6(Li.stay(b, On.quick()), a0, a1, tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum, a0, a1, O, Q, z, ds, rest, sold, b, low, n, w, Sd.waits_6(tm, late, na, nb, t, D.Kt{a0, p0, t0}, D.Kt{a1, p1, t1}, z, tail2(ds), rest, sold, O, Q, b, low, n, so, g2, g3), Db.in_held(rs, On.quick(), most, okI, N, q, Kc, E, W, lag, Nat.add(a0, a1), Tu.tally(rest, Tu.Of{6n}), b, low, n, mine, full(a0, a1, g2, g3), top, ht, h5a, h4a), w4, w5, cp, or, sm)

def vis_6.b(b: Li.Pos, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +q: Nat, +Kc: Nat, +E: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +p0: U32, +t0: Nat, +p1: U32, +t1: Nat, +sum: Nat, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), most, True{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ro.pages(~Ro.fair, ro, ro)), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +ht: T.Le(lag, Nat.add(top, N)), +eea: T.Le(E, Nat.mul(5n, q)), +h5a: T.Le(Nat.mul(most, N), Nat.mul(5n, q)), +h4a: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(45n, q), Kc)), +a0: Nat, +a1: Nat, +O: On.Bt, +Q: On.Bt, +z: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +low: U32, +n: Nat, +w: {Nat.is_eq(n, 60n) == False{} : Bool}, inv: Inv(St{a0, a1, O, Q, On.Bt{b, low, n}, z, ds, Con{6n, rest}, sold}, tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum)) -> Vis(6n, tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum, a0, a1, O, Q, On.Bt{b, low, n}, z, ds, rest, sold):
  match b:
    case Li.P0{}:
      (w4, r0) = inv
      (w5, r1) = r0
      (+mine, r2) = r1
      (cp, r3) = r2
      (or, sm) = r3
      +l = {Lo.lt_of(n, in_dry(rs, N, q, Kc, E, W, lag, Nat.add(a0, a1), 1n+Tu.tally(rest, Tu.Of{6n}), low, n, mine), w) : {Nat.is_lt(n, 60n) == True{} : Bool}}
      dry_6(Nat.is_eq(1n+n, 60n), tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum, okI, iI, jI, okO, iO, jO, ht, eea, h5a, h4a, a0, a1, O, Q, z, ds, rest, sold, low, n, {==}, l, w, (w4, (w5, (mine, (cp, (or, sm))))))
    case Li.P1{+h0}:
      (w4, r0) = inv
      (w5, r1) = r0
      (i6, r2) = r1
      (cp, r3) = r2
      (or, sm) = r3
      wet_6(Li.at_end(Li.P1{h0}, On.quick()), Nat.is_lt(a0, 20n), Nat.is_lt(a1, 20n), tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum, okI, iI, jI, okO, iO, jO, ht, eea, h5a, h4a, a0, a1, O, Q, z, ds, rest, sold, Li.P1{h0}, low, n, {==}, w, i6, w4, w5, cp, or, sm, {==}, {==}, {==})
    case Li.P2{+h0, +h1}:
      (w4, r0) = inv
      (w5, r1) = r0
      (i6, r2) = r1
      (cp, r3) = r2
      (or, sm) = r3
      wet_6(Li.at_end(Li.P2{h0, h1}, On.quick()), Nat.is_lt(a0, 20n), Nat.is_lt(a1, 20n), tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum, okI, iI, jI, okO, iO, jO, ht, eea, h5a, h4a, a0, a1, O, Q, z, ds, rest, sold, Li.P2{h0, h1}, low, n, {==}, w, i6, w4, w5, cp, or, sm, {==}, {==}, {==})
    case Li.P3{+h0, +h1, +h2}:
      (w4, r0) = inv
      (w5, r1) = r0
      (i6, r2) = r1
      (cp, r3) = r2
      (or, sm) = r3
      wet_6(Li.at_end(Li.P3{h0, h1, h2}, On.quick()), Nat.is_lt(a0, 20n), Nat.is_lt(a1, 20n), tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum, okI, iI, jI, okO, iO, jO, ht, eea, h5a, h4a, a0, a1, O, Q, z, ds, rest, sold, Li.P3{h0, h1, h2}, low, n, {==}, w, i6, w4, w5, cp, or, sm, {==}, {==}, {==})

def awake_6(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +q: Nat, +Kc: Nat, +E: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +p0: U32, +t0: Nat, +p1: U32, +t1: Nat, +sum: Nat, +a0: Nat, +a1: Nat, +O: On.Bt, +Q: On.Bt, +C: On.Bt, +z: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +n: Nat, +e: {Lo.nap(C) == n : Nat}, inv: Inv(St{a0, a1, O, Q, C, z, ds, Con{6n, rest}, sold}, tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum)) -> {Nat.is_eq(n, 60n) == False{} : Bool}:
  (w4, r0) = inv
  (w5, r1) = r0
  (i6, r2) = r1
  (cp, r3) = r2
  (or, sm) = r3
  %e : {Nat.is_eq(_, 60n) == False{} : Bool}
  Or.own_6(ds, rest, Lo.nap(O), Lo.nap(Q), Lo.nap(C), or)

def vis_6(C: On.Bt, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +q: Nat, +Kc: Nat, +E: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +p0: U32, +t0: Nat, +p1: U32, +t1: Nat, +sum: Nat, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), most, True{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ro.pages(~Ro.fair, ro, ro)), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +ht: T.Le(lag, Nat.add(top, N)), +eea: T.Le(E, Nat.mul(5n, q)), +h5a: T.Le(Nat.mul(most, N), Nat.mul(5n, q)), +h4a: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(45n, q), Kc)), +a0: Nat, +a1: Nat, +O: On.Bt, +Q: On.Bt, +z: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +inv: Inv(St{a0, a1, O, Q, C, z, ds, Con{6n, rest}, sold}, tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum)) -> Vis(6n, tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum, a0, a1, O, Q, C, z, ds, rest, sold):
  match C:
    case On.Bt{+b, +low, +n}:
      vis_6.b(b, tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum, okI, iI, jI, okO, iO, jO, ht, eea, h5a, h4a, a0, a1, O, Q, z, ds, rest, sold, low, n, awake_6(tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum, a0, a1, O, Q, On.Bt{b, low, n}, z, ds, rest, sold, n, {==}, inv), inv)

# ---- Whichever block is next ----

def not_0(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +q: Nat, +Kc: Nat, +E: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +p0: U32, +t0: Nat, +p1: U32, +t1: Nat, +sum: Nat, +a0: Nat, +a1: Nat, +O: On.Bt, +Q: On.Bt, +C: On.Bt, +z: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, inv: Inv(St{a0, a1, O, Q, C, z, ds, Con{0n, rest}, sold}, tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum)) -> Empty:
  (w4, r0) = inv
  (w5, r1) = r0
  (i6, r2) = r1
  (cp, r3) = r2
  (or, sm) = r3
  (h0, u0) = or
  (h1, u1) = u0
  (h2, u2) = u1
  (h3, u3) = u2
  (h4, u4) = u3
  (h5, u5) = u4
  Po.in_range.at(Tu.tally(ds, Tu.Of{0n}), Tu.tally(rest, Tu.Of{0n}), h3)

def not_1(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +q: Nat, +Kc: Nat, +E: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +p0: U32, +t0: Nat, +p1: U32, +t1: Nat, +sum: Nat, +a0: Nat, +a1: Nat, +O: On.Bt, +Q: On.Bt, +C: On.Bt, +z: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, inv: Inv(St{a0, a1, O, Q, C, z, ds, Con{1n, rest}, sold}, tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum)) -> Empty:
  (w4, r0) = inv
  (w5, r1) = r0
  (i6, r2) = r1
  (cp, r3) = r2
  (or, sm) = r3
  (h0, u0) = or
  (h1, u1) = u0
  (h2, u2) = u1
  (h3, u3) = u2
  (h4, u4) = u3
  (h5, u5) = u4
  Po.in_range.at(Tu.tally(ds, Tu.Of{1n}), Tu.tally(rest, Tu.Of{1n}), h4)

def not_10(+j: Nat, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +q: Nat, +Kc: Nat, +E: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +p0: U32, +t0: Nat, +p1: U32, +t1: Nat, +sum: Nat, +a0: Nat, +a1: Nat, +O: On.Bt, +Q: On.Bt, +C: On.Bt, +z: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, inv: Inv(St{a0, a1, O, Q, C, z, ds, Con{10n+j, rest}, sold}, tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum)) -> Empty:
  (w4, r0) = inv
  (w5, r1) = r0
  (i6, r2) = r1
  (cp, r3) = r2
  (or, sm) = r3
  (h0, u0) = or
  (h1, u1) = u0
  (h2, u2) = u1
  (h3, u3) = u2
  (h4, u4) = u3
  (h5, u5) = u4
  Po.in_range(10n+j, 10n, ds, rest, h5, A.zero_le(j))

def visits(i: Nat, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +q: Nat, +Kc: Nat, +E: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +p0: U32, +t0: Nat, +p1: U32, +t1: Nat, +sum: Nat, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), most, True{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ro.pages(~Ro.fair, ro, ro)), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +ht: T.Le(lag, Nat.add(top, N)), +eea: T.Le(E, Nat.mul(5n, q)), +h5a: T.Le(Nat.mul(most, N), Nat.mul(5n, q)), +h4a: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(45n, q), Kc)), +a0: Nat, +a1: Nat, +O: On.Bt, +Q: On.Bt, +C: On.Bt, +z: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +inv: Inv(St{a0, a1, O, Q, C, z, ds, Con{i, rest}, sold}, tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum)) -> Vis(i, tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum, a0, a1, O, Q, C, z, ds, rest, sold):
  match i:
    case 0n:
      Empty.absurd(Vis(0n, tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum, a0, a1, O, Q, C, z, ds, rest, sold), not_0(tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum, a0, a1, O, Q, C, z, ds, rest, sold, inv))
    case 1n:
      Empty.absurd(Vis(1n, tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum, a0, a1, O, Q, C, z, ds, rest, sold), not_1(tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum, a0, a1, O, Q, C, z, ds, rest, sold, inv))
    case 2n:
      vis_2(tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum, a0, a1, O, Q, C, z, ds, rest, sold, inv)
    case 3n:
      vis_3(tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum, a0, a1, O, Q, C, z, ds, rest, sold, inv)
    case 4n:
      vis_4(O, tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum, okI, iI, jI, okO, iO, jO, ht, eea, h5a, h4a, a0, a1, Q, C, z, ds, rest, sold, inv)
    case 5n:
      vis_5(Q, tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum, okI, iI, jI, okO, iO, jO, ht, eea, h5a, h4a, a0, a1, O, C, z, ds, rest, sold, inv)
    case 6n:
      vis_6(C, tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum, okI, iI, jI, okO, iO, jO, ht, eea, h5a, h4a, a0, a1, O, Q, z, ds, rest, sold, inv)
    case 7n:
      vis_7(tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum, a0, a1, O, Q, C, z, ds, rest, sold, inv)
    case 8n:
      vis_8(tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum, a0, a1, O, Q, C, z, ds, rest, sold, inv)
    case 9n:
      vis_9(tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum, a0, a1, O, Q, C, z, ds, rest, sold, inv)
    case 10n++j:
      Empty.absurd(Vis(10n+j, tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum, a0, a1, O, Q, C, z, ds, rest, sold), not_10(j, tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum, a0, a1, O, Q, C, z, ds, rest, sold, inv))

# ---- The loop ----

def todo_of(x: St) -> +List<Nat>:
  match x:
    case St{a0, a1, O, Q, C, z, ds, todo, sold}:
      todo

def End(+f: Nat, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +q: Nat, +Kc: Nat, +E: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +p0: U32, +t0: Nat, +p1: U32, +t1: Nat, +sum: Nat, +x: St) -> Data:
  Sigma<&2, &2, St, v => M.Both({G.run(f, D.parts(tm, late, na, nb), t, work_st(x, p0, t0, p1, t1)) == work_st(v, p0, t0, p1, t1) : G.Work}, M.Both(Inv(v, tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum), {todo_of(v) == Nil{} : +List<Nat>}))>

def onward(+f: Nat, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +q: Nat, +Kc: Nat, +E: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +p0: U32, +t0: Nat, +p1: U32, +t1: Nat, +sum: Nat, +i: Nat, +a0: Nat, +a1: Nat, +O: On.Bt, +Q: On.Bt, +C: On.Bt, +z: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +x: St, +e: {Sd.visit(tm, late, na, nb, t, i, D.work(D.Kt{a0, p0, t0}, D.Kt{a1, p1, t1}, O, Q, C, z, tail2(ds), rest, sold)) == work_st(x, p0, t0, p1, t1) : G.Work}, n: End(f, tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum, x)) -> End(1n+f, tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum, St{a0, a1, O, Q, C, z, ds, Con{i, rest}, sold}):
  (+v, r) = n
  (+g, r2) = r
  (v, ((%Equal.sym(G.Work, Sd.visit(tm, late, na, nb, t, i, D.work(D.Kt{a0, p0, t0}, D.Kt{a1, p1, t1}, O, Q, C, z, tail2(ds), rest, sold)), work_st(x, p0, t0, p1, t1), e) : {G.run(f, D.parts(tm, late, na, nb), t, _) == work_st(v, p0, t0, p1, t1) : G.Work}; g), r2))

def loop.next(+f: Nat, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +q: Nat, +Kc: Nat, +E: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +p0: U32, +t0: Nat, +p1: U32, +t1: Nat, +sum: Nat, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), most, True{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ro.pages(~Ro.fair, ro, ro)), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +ht: T.Le(lag, Nat.add(top, N)), +eea: T.Le(E, Nat.mul(5n, q)), +h5a: T.Le(Nat.mul(most, N), Nat.mul(5n, q)), +h4a: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(45n, q), Kc)), +i: Nat, +a0: Nat, +a1: Nat, +O: On.Bt, +Q: On.Bt, +C: On.Bt, +z: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, v: Vis(i, tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum, a0, a1, O, Q, C, z, ds, rest, sold), +l: T.Le(Tu.tally(rest, Tu.Each{}), f), go: @+x:St -> Inv(x, tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum) -> T.Le(size_of(x), f) -> End(f, tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum, x)) -> End(1n+f, tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum, St{a0, a1, O, Q, C, z, ds, Con{i, rest}, sold}):
  (+x, r) = v
  (+e, r2) = r
  (n, g) = r2
  onward(f, tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum, i, a0, a1, O, Q, C, z, ds, rest, sold, x, e, go(x, n, Lo.fits(size_of(x), Tu.tally(rest, Tu.Each{}), f, g, l)))

# All the visits that are left. f: fuel.
def loop(f: Nat, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +q: Nat, +Kc: Nat, +E: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +p0: U32, +t0: Nat, +p1: U32, +t1: Nat, +sum: Nat, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), most, True{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ro.pages(~Ro.fair, ro, ro)), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +ht: T.Le(lag, Nat.add(top, N)), +eea: T.Le(E, Nat.mul(5n, q)), +h5a: T.Le(Nat.mul(most, N), Nat.mul(5n, q)), +h4a: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(45n, q), Kc)), x: St, +inv: Inv(x, tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum), +l: T.Le(size_of(x), f)) -> End(f, tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum, x):
  match f x:
    case 0n St{+a0, +a1, +O, +Q, +C, +z, +ds, Nil{}, +sold}:
      (St{a0, a1, O, Q, C, z, ds, Nil{}, sold}, ({==}, (inv, {==})))
    case 0n St{+a0, +a1, +O, +Q, +C, +z, +ds, Con{+i, +rest}, +sold}:
      Empty.absurd(End(0n, tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum, St{a0, a1, O, Q, C, z, ds, Con{i, rest}, sold}), A.false_true(l))
    case 1n++f St{+a0, +a1, +O, +Q, +C, +z, +ds, Nil{}, +sold}:
      (St{a0, a1, O, Q, C, z, ds, Nil{}, sold}, ({==}, (inv, {==})))
    case 1n++f St{+a0, +a1, +O, +Q, +C, +z, +ds, Con{+i, +rest}, +sold}:
      loop.next(f, tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum, okI, iI, jI, okO, iO, jO, ht, eea, h5a, h4a, i, a0, a1, O, Q, C, z, ds, rest, sold, visits(i, tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum, okI, iI, jI, okO, iO, jO, ht, eea, h5a, h4a, a0, a1, O, Q, C, z, ds, rest, sold, inv), l, v => m => j => loop(f, tm, late, na, nb, t, rs, ro, N, q, Kc, E, W, lag, R0, R1, top, most, p0, t0, p1, t1, sum, okI, iI, jI, okO, iO, jO, ht, eea, h5a, h4a, v, m, j))
