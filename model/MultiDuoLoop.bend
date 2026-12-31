import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./MultiCruBelt.bend as Be
import ./MultiCruOne.bend as Cu
import ./MultiCruSteps.bend as Sc
import ./MultiDuoBelt.bend as Db
import ./MultiDuoOne.bend as D
import ./MultiDuoOrder.bend as Or
import ./MultiDuoSteps.bend as Sd
import ./MultiLoop.bend as Lo
import ./MultiOne.bend as On
import ./MultiOutlet.bend as Ou
import ./MultiSteps.bend as Se
import ./PyraIn.bend as In
import ./PyraLine.bend as Li
import ./PyraOrder.bend as Po
import ./PyraTable.bend as Ta
import ./PyraTurns.bend as Tu
import ./Timing.bend as T

# The rest of a tick of the 6x4 with two crucibles (MultiDuoOne.bend), after them: the
# five belts, the supply's belts and the still blocks in any order.
# Written by explore/multi/gen_duo_loop.py and fill.py.
#
# N: the work asked in a tick. qs, qc, qy: what a sand, a coal, a pyratite is worth.
# lag: the work asked and not done by both. W: what the steps to come of both are worth.
# R0, R1: the way out of A, of B is open for sure after so many visits more than those of
# this tick. top: the most both may be behind.



def tail2(+ds: +List<Nat>) -> +List<Nat>:
  List.append(&2, Nat, ds, [1n, 0n])

def Way(x: On.Bt, +ro: +List<Ta.Page>, +R: Nat, +u: Nat) -> Data:
  match x:
    case On.Bt{+b, +low, +n}:
      M.Both(Ta.K(ro, b, low, Nat.add(R, u)), In.Dry(b, low, n))

def Three(+s: Nat, +c: Nat, +y: Nat) -> Data:
  M.Both(T.Le(s, 30n), M.Both(T.Le(c, 30n), T.Le(y, 30n)))

type St is Data:
  St{s0: Nat, c0: Nat, y0: Nat, s1: Nat, c1: Nat, y1: Nat, O: On.Bt, Q: On.Bt, S: On.Bt, C: On.Bt, Y: On.Bt, z0: Nat, z1: Nat, z3: Nat, ds: +List<Nat>, todo: +List<Nat>, sold: Nat}

def work_st(x: St, +k0: Nat, +p0: U32, +t0: Nat, +k1: Nat, +p1: U32, +t1: Nat) -> G.Work:
  match x:
    case St{s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, z0, z1, z3, +ds, todo, sold}:
      D.work(Cu.Kt{s0, c0, k0, y0, p0, t0}, Cu.Kt{s1, c1, k1, y1, p1, t1}, O, Q, S, C, Y, z0, z1, z3, tail2(ds), todo, sold)

def Inv(x: St, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +k0: Nat, +p0: U32, +t0: Nat, +k1: Nat, +p1: U32, +t1: Nat, +sum: Nat) -> Data:
  match x:
    case St{+s0, +c0, +y0, +s1, +c1, +y1, +O, +Q, +S, +C, +Y, z0, z1, z3, +ds, +todo, +sold}:
      M.Both(Way(O, ro, R0, Tu.tally(todo, Tu.Of{6n})), M.Both(Way(Q, ro, R1, Tu.tally(todo, Tu.Of{7n})), M.Both(Be.In_b(S, rs, N, qs, Cs, Es, W, lag, Nat.add(s0, s1), Tu.tally(todo, Tu.Of{8n})), M.Both(Be.In_b(C, rs, N, qc, Cc, Ec, W, lag, Nat.add(c0, c1), Tu.tally(todo, Tu.Of{9n})), M.Both(Be.In_b(Y, rs, N, qy, Cy, Ey, W, lag, Nat.add(y0, y1), Tu.tally(todo, Tu.Of{10n})), M.Both(M.Both(Three(s0, c0, y0), Three(s1, c1, y1)), M.Both(Or.Ord(ds, todo, Lo.nap(O), Lo.nap(Q), Lo.nap(S), Lo.nap(C), Lo.nap(Y)), {Nat.add(sold, Nat.add(Lo.held(O), Lo.held(Q))) == sum : Nat})))))))

def size_of(x: St) -> Nat:
  match x:
    case St{s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, z0, z1, z3, ds, todo, sold}:
      Tu.tally(todo, Tu.Each{})

# After the visit of block i there is a state in short form again.
def Vis(+i: Nat, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +k0: Nat, +p0: U32, +t0: Nat, +k1: Nat, +p1: U32, +t1: Nat, +sum: Nat, +s0: Nat, +c0: Nat, +y0: Nat, +s1: Nat, +c1: Nat, +y1: Nat, +O: On.Bt, +Q: On.Bt, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat) -> Data:
  Sigma<&2, &2, St, x => M.Both({Sd.visit(tm, late, na, nb, t, i, D.work(Cu.Kt{s0, c0, k0, y0, p0, t0}, Cu.Kt{s1, c1, k1, y1, p1, t1}, O, Q, S, C, Y, z0, z1, z3, tail2(ds), rest, sold)) == work_st(x, k0, p0, t0, k1, p1, t1) : G.Work}, M.Both(Inv(x, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum), {size_of(x) == Tu.tally(rest, Tu.Each{}) : Nat}))>

# ---- Swapping the order changes no count ----

def in_swap(+j: Nat, +rest: +List<Nat>, x: On.Bt, +rs: +List<Ta.Page>, +N: Nat, +q: Nat, +Cq: Nat, +E: Nat, +W: Nat, +lag: Nat, +a: Nat, i: Be.In_b(x, rs, N, q, Cq, E, W, lag, a, Tu.tally(rest, Tu.Of{j}))) -> Be.In_b(x, rs, N, q, Cq, E, W, lag, a, Tu.tally(M.swap(rest), Tu.Of{j})):
  %Equal.sym(Nat, Tu.tally(M.swap(rest), Tu.Of{j}), Tu.tally(rest, Tu.Of{j}), Tu.tally_swap(rest, Tu.Of{j})) : Be.In_b(x, rs, N, q, Cq, E, W, lag, a, _)
  i

def way_swap(+j: Nat, +rest: +List<Nat>, x: On.Bt, +ro: +List<Ta.Page>, +R: Nat, i: Way(x, ro, R, Tu.tally(rest, Tu.Of{j}))) -> Way(x, ro, R, Tu.tally(M.swap(rest), Tu.Of{j})):
  %Equal.sym(Nat, Tu.tally(M.swap(rest), Tu.Of{j}), Tu.tally(rest, Tu.Of{j}), Tu.tally_swap(rest, Tu.Of{j})) : Way(x, ro, R, _)
  i

# ---- The gates, the sorter, the node, the sinks and the supply's belts ----

def vis_2(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +k0: Nat, +p0: U32, +t0: Nat, +k1: Nat, +p1: U32, +t1: Nat, +sum: Nat, +s0: Nat, +c0: Nat, +y0: Nat, +s1: Nat, +c1: Nat, +y1: Nat, +O: On.Bt, +Q: On.Bt, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, inv: Inv(St{s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, z0, z1, z3, ds, Con{2n, rest}, sold}, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum)) -> Vis(2n, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, z0, z1, z3, ds, rest, sold):
  (w6, r0) = inv
  (w7, r1) = r0
  (i8, r2) = r1
  (i9, r3) = r2
  (i10, r4) = r3
  (cp, r5) = r4
  (or, sm) = r5
  (St{s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, z0, z1, z3, 2n <> ds, rest, sold}, (Sd.still_2(tm, late, na, nb, t, Cu.Kt{s0, c0, k0, y0, p0, t0}, Cu.Kt{s1, c1, k1, y1, p1, t1}, z0, z1, z3, tail2(ds), rest, sold, O, Q, S, C, Y), ((w6, (w7, (i8, (i9, (i10, (cp, (Or.ord_go(2n, ds, rest, Lo.nap(O), Lo.nap(Q), Lo.nap(S), Lo.nap(C), Lo.nap(Y), or), sm))))))), {==})))

def vis_3(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +k0: Nat, +p0: U32, +t0: Nat, +k1: Nat, +p1: U32, +t1: Nat, +sum: Nat, +s0: Nat, +c0: Nat, +y0: Nat, +s1: Nat, +c1: Nat, +y1: Nat, +O: On.Bt, +Q: On.Bt, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, inv: Inv(St{s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, z0, z1, z3, ds, Con{3n, rest}, sold}, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum)) -> Vis(3n, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, z0, z1, z3, ds, rest, sold):
  (w6, r0) = inv
  (w7, r1) = r0
  (i8, r2) = r1
  (i9, r3) = r2
  (i10, r4) = r3
  (cp, r5) = r4
  (or, sm) = r5
  (St{s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, z0, z1, z3, 3n <> ds, rest, sold}, (Sd.still_3(tm, late, na, nb, t, Cu.Kt{s0, c0, k0, y0, p0, t0}, Cu.Kt{s1, c1, k1, y1, p1, t1}, z0, z1, z3, tail2(ds), rest, sold, O, Q, S, C, Y), ((w6, (w7, (i8, (i9, (i10, (cp, (Or.ord_go(3n, ds, rest, Lo.nap(O), Lo.nap(Q), Lo.nap(S), Lo.nap(C), Lo.nap(Y), or), sm))))))), {==})))

def vis_4(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +k0: Nat, +p0: U32, +t0: Nat, +k1: Nat, +p1: U32, +t1: Nat, +sum: Nat, +s0: Nat, +c0: Nat, +y0: Nat, +s1: Nat, +c1: Nat, +y1: Nat, +O: On.Bt, +Q: On.Bt, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, inv: Inv(St{s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, z0, z1, z3, ds, Con{4n, rest}, sold}, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum)) -> Vis(4n, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, z0, z1, z3, ds, rest, sold):
  (w6, r0) = inv
  (w7, r1) = r0
  (i8, r2) = r1
  (i9, r3) = r2
  (i10, r4) = r3
  (cp, r5) = r4
  (or, sm) = r5
  (St{s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, z0, z1, z3, 4n <> ds, rest, sold}, (Sd.still_4(tm, late, na, nb, t, Cu.Kt{s0, c0, k0, y0, p0, t0}, Cu.Kt{s1, c1, k1, y1, p1, t1}, z0, z1, z3, tail2(ds), rest, sold, O, Q, S, C, Y), ((w6, (w7, (i8, (i9, (i10, (cp, (Or.ord_go(4n, ds, rest, Lo.nap(O), Lo.nap(Q), Lo.nap(S), Lo.nap(C), Lo.nap(Y), or), sm))))))), {==})))

def vis_5(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +k0: Nat, +p0: U32, +t0: Nat, +k1: Nat, +p1: U32, +t1: Nat, +sum: Nat, +s0: Nat, +c0: Nat, +y0: Nat, +s1: Nat, +c1: Nat, +y1: Nat, +O: On.Bt, +Q: On.Bt, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, inv: Inv(St{s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, z0, z1, z3, ds, Con{5n, rest}, sold}, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum)) -> Vis(5n, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, z0, z1, z3, ds, rest, sold):
  (w6, r0) = inv
  (w7, r1) = r0
  (i8, r2) = r1
  (i9, r3) = r2
  (i10, r4) = r3
  (cp, r5) = r4
  (or, sm) = r5
  (St{s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, z0, z1, z3, 5n <> ds, rest, sold}, (Sd.still_5(tm, late, na, nb, t, Cu.Kt{s0, c0, k0, y0, p0, t0}, Cu.Kt{s1, c1, k1, y1, p1, t1}, z0, z1, z3, tail2(ds), rest, sold, O, Q, S, C, Y), ((w6, (w7, (i8, (i9, (i10, (cp, (Or.ord_go(5n, ds, rest, Lo.nap(O), Lo.nap(Q), Lo.nap(S), Lo.nap(C), Lo.nap(Y), or), sm))))))), {==})))

def vis_14(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +k0: Nat, +p0: U32, +t0: Nat, +k1: Nat, +p1: U32, +t1: Nat, +sum: Nat, +s0: Nat, +c0: Nat, +y0: Nat, +s1: Nat, +c1: Nat, +y1: Nat, +O: On.Bt, +Q: On.Bt, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, inv: Inv(St{s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, z0, z1, z3, ds, Con{14n, rest}, sold}, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum)) -> Vis(14n, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, z0, z1, z3, ds, rest, sold):
  (w6, r0) = inv
  (w7, r1) = r0
  (i8, r2) = r1
  (i9, r3) = r2
  (i10, r4) = r3
  (cp, r5) = r4
  (or, sm) = r5
  (St{s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, z0, z1, z3, 14n <> ds, rest, sold}, (Sd.still_14(tm, late, na, nb, t, Cu.Kt{s0, c0, k0, y0, p0, t0}, Cu.Kt{s1, c1, k1, y1, p1, t1}, z0, z1, z3, tail2(ds), rest, sold, O, Q, S, C, Y), ((w6, (w7, (i8, (i9, (i10, (cp, (Or.ord_go(14n, ds, rest, Lo.nap(O), Lo.nap(Q), Lo.nap(S), Lo.nap(C), Lo.nap(Y), or), sm))))))), {==})))

def vis_15(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +k0: Nat, +p0: U32, +t0: Nat, +k1: Nat, +p1: U32, +t1: Nat, +sum: Nat, +s0: Nat, +c0: Nat, +y0: Nat, +s1: Nat, +c1: Nat, +y1: Nat, +O: On.Bt, +Q: On.Bt, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, inv: Inv(St{s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, z0, z1, z3, ds, Con{15n, rest}, sold}, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum)) -> Vis(15n, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, z0, z1, z3, ds, rest, sold):
  (w6, r0) = inv
  (w7, r1) = r0
  (i8, r2) = r1
  (i9, r3) = r2
  (i10, r4) = r3
  (cp, r5) = r4
  (or, sm) = r5
  (St{s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, z0, z1, z3, 15n <> ds, rest, sold}, (Sd.still_15(tm, late, na, nb, t, Cu.Kt{s0, c0, k0, y0, p0, t0}, Cu.Kt{s1, c1, k1, y1, p1, t1}, z0, z1, z3, tail2(ds), rest, sold, O, Q, S, C, Y), ((w6, (w7, (i8, (i9, (i10, (cp, (Or.ord_go(15n, ds, rest, Lo.nap(O), Lo.nap(Q), Lo.nap(S), Lo.nap(C), Lo.nap(Y), or), sm))))))), {==})))

def vis_11.at(b: Bool, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +k0: Nat, +p0: U32, +t0: Nat, +k1: Nat, +p1: U32, +t1: Nat, +sum: Nat, +s0: Nat, +c0: Nat, +y0: Nat, +s1: Nat, +c1: Nat, +y1: Nat, +O: On.Bt, +Q: On.Bt, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +e: {Nat.is_eq(Se.tire(z0), 60n) == b : Bool}, inv: Inv(St{s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, z0, z1, z3, ds, Con{11n, rest}, sold}, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum)) -> Vis(11n, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, z0, z1, z3, ds, rest, sold):
  match b:
    case False{}:
      (w6, r0) = inv
      (w7, r1) = r0
      (i8, r2) = r1
      (i9, r3) = r2
      (i10, r4) = r3
      (cp, r5) = r4
      (or, sm) = r5
      (St{s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, Se.tire(z0), z1, z3, 11n <> ds, rest, sold}, (Sd.supply_11(False{}, tm, late, na, nb, t, Cu.Kt{s0, c0, k0, y0, p0, t0}, Cu.Kt{s1, c1, k1, y1, p1, t1}, z0, z1, z3, tail2(ds), rest, sold, O, Q, S, C, Y, e), ((w6, (w7, (i8, (i9, (i10, (cp, (Or.ord_go(11n, ds, rest, Lo.nap(O), Lo.nap(Q), Lo.nap(S), Lo.nap(C), Lo.nap(Y), or), sm))))))), {==})))
    case True{}:
      (w6, r0) = inv
      (w7, r1) = r0
      (i8, r2) = r1
      (i9, r3) = r2
      (i10, r4) = r3
      (cp, r5) = r4
      (or, sm) = r5
      (St{s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, Se.tire(z0), z1, z3, ds, M.swap(rest), sold}, (Sd.supply_11(True{}, tm, late, na, nb, t, Cu.Kt{s0, c0, k0, y0, p0, t0}, Cu.Kt{s1, c1, k1, y1, p1, t1}, z0, z1, z3, tail2(ds), rest, sold, O, Q, S, C, Y, e), ((way_swap(6n, rest, O, ro, R0, w6), (way_swap(7n, rest, Q, ro, R1, w7), (in_swap(8n, rest, S, rs, N, qs, Cs, Es, W, lag, Nat.add(s0, s1), i8), (in_swap(9n, rest, C, rs, N, qc, Cc, Ec, W, lag, Nat.add(c0, c1), i9), (in_swap(10n, rest, Y, rs, N, qy, Cy, Ey, W, lag, Nat.add(y0, y1), i10), (cp, (Or.ord_nap_11(ds, rest, Lo.nap(O), Lo.nap(Q), Lo.nap(S), Lo.nap(C), Lo.nap(Y), or), sm))))))), Tu.tally_swap(rest, Tu.Each{}))))

def vis_11(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +k0: Nat, +p0: U32, +t0: Nat, +k1: Nat, +p1: U32, +t1: Nat, +sum: Nat, +s0: Nat, +c0: Nat, +y0: Nat, +s1: Nat, +c1: Nat, +y1: Nat, +O: On.Bt, +Q: On.Bt, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, inv: Inv(St{s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, z0, z1, z3, ds, Con{11n, rest}, sold}, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum)) -> Vis(11n, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, z0, z1, z3, ds, rest, sold):
  vis_11.at(Nat.is_eq(Se.tire(z0), 60n), tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, z0, z1, z3, ds, rest, sold, {==}, inv)

def vis_12.at(b: Bool, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +k0: Nat, +p0: U32, +t0: Nat, +k1: Nat, +p1: U32, +t1: Nat, +sum: Nat, +s0: Nat, +c0: Nat, +y0: Nat, +s1: Nat, +c1: Nat, +y1: Nat, +O: On.Bt, +Q: On.Bt, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +e: {Nat.is_eq(Se.tire(z1), 60n) == b : Bool}, inv: Inv(St{s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, z0, z1, z3, ds, Con{12n, rest}, sold}, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum)) -> Vis(12n, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, z0, z1, z3, ds, rest, sold):
  match b:
    case False{}:
      (w6, r0) = inv
      (w7, r1) = r0
      (i8, r2) = r1
      (i9, r3) = r2
      (i10, r4) = r3
      (cp, r5) = r4
      (or, sm) = r5
      (St{s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, z0, Se.tire(z1), z3, 12n <> ds, rest, sold}, (Sd.supply_12(False{}, tm, late, na, nb, t, Cu.Kt{s0, c0, k0, y0, p0, t0}, Cu.Kt{s1, c1, k1, y1, p1, t1}, z0, z1, z3, tail2(ds), rest, sold, O, Q, S, C, Y, e), ((w6, (w7, (i8, (i9, (i10, (cp, (Or.ord_go(12n, ds, rest, Lo.nap(O), Lo.nap(Q), Lo.nap(S), Lo.nap(C), Lo.nap(Y), or), sm))))))), {==})))
    case True{}:
      (w6, r0) = inv
      (w7, r1) = r0
      (i8, r2) = r1
      (i9, r3) = r2
      (i10, r4) = r3
      (cp, r5) = r4
      (or, sm) = r5
      (St{s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, z0, Se.tire(z1), z3, ds, M.swap(rest), sold}, (Sd.supply_12(True{}, tm, late, na, nb, t, Cu.Kt{s0, c0, k0, y0, p0, t0}, Cu.Kt{s1, c1, k1, y1, p1, t1}, z0, z1, z3, tail2(ds), rest, sold, O, Q, S, C, Y, e), ((way_swap(6n, rest, O, ro, R0, w6), (way_swap(7n, rest, Q, ro, R1, w7), (in_swap(8n, rest, S, rs, N, qs, Cs, Es, W, lag, Nat.add(s0, s1), i8), (in_swap(9n, rest, C, rs, N, qc, Cc, Ec, W, lag, Nat.add(c0, c1), i9), (in_swap(10n, rest, Y, rs, N, qy, Cy, Ey, W, lag, Nat.add(y0, y1), i10), (cp, (Or.ord_nap_12(ds, rest, Lo.nap(O), Lo.nap(Q), Lo.nap(S), Lo.nap(C), Lo.nap(Y), or), sm))))))), Tu.tally_swap(rest, Tu.Each{}))))

def vis_12(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +k0: Nat, +p0: U32, +t0: Nat, +k1: Nat, +p1: U32, +t1: Nat, +sum: Nat, +s0: Nat, +c0: Nat, +y0: Nat, +s1: Nat, +c1: Nat, +y1: Nat, +O: On.Bt, +Q: On.Bt, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, inv: Inv(St{s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, z0, z1, z3, ds, Con{12n, rest}, sold}, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum)) -> Vis(12n, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, z0, z1, z3, ds, rest, sold):
  vis_12.at(Nat.is_eq(Se.tire(z1), 60n), tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, z0, z1, z3, ds, rest, sold, {==}, inv)

def vis_13.at(b: Bool, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +k0: Nat, +p0: U32, +t0: Nat, +k1: Nat, +p1: U32, +t1: Nat, +sum: Nat, +s0: Nat, +c0: Nat, +y0: Nat, +s1: Nat, +c1: Nat, +y1: Nat, +O: On.Bt, +Q: On.Bt, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +e: {Nat.is_eq(Se.tire(z3), 60n) == b : Bool}, inv: Inv(St{s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, z0, z1, z3, ds, Con{13n, rest}, sold}, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum)) -> Vis(13n, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, z0, z1, z3, ds, rest, sold):
  match b:
    case False{}:
      (w6, r0) = inv
      (w7, r1) = r0
      (i8, r2) = r1
      (i9, r3) = r2
      (i10, r4) = r3
      (cp, r5) = r4
      (or, sm) = r5
      (St{s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, z0, z1, Se.tire(z3), 13n <> ds, rest, sold}, (Sd.supply_13(False{}, tm, late, na, nb, t, Cu.Kt{s0, c0, k0, y0, p0, t0}, Cu.Kt{s1, c1, k1, y1, p1, t1}, z0, z1, z3, tail2(ds), rest, sold, O, Q, S, C, Y, e), ((w6, (w7, (i8, (i9, (i10, (cp, (Or.ord_go(13n, ds, rest, Lo.nap(O), Lo.nap(Q), Lo.nap(S), Lo.nap(C), Lo.nap(Y), or), sm))))))), {==})))
    case True{}:
      (w6, r0) = inv
      (w7, r1) = r0
      (i8, r2) = r1
      (i9, r3) = r2
      (i10, r4) = r3
      (cp, r5) = r4
      (or, sm) = r5
      (St{s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, z0, z1, Se.tire(z3), ds, M.swap(rest), sold}, (Sd.supply_13(True{}, tm, late, na, nb, t, Cu.Kt{s0, c0, k0, y0, p0, t0}, Cu.Kt{s1, c1, k1, y1, p1, t1}, z0, z1, z3, tail2(ds), rest, sold, O, Q, S, C, Y, e), ((way_swap(6n, rest, O, ro, R0, w6), (way_swap(7n, rest, Q, ro, R1, w7), (in_swap(8n, rest, S, rs, N, qs, Cs, Es, W, lag, Nat.add(s0, s1), i8), (in_swap(9n, rest, C, rs, N, qc, Cc, Ec, W, lag, Nat.add(c0, c1), i9), (in_swap(10n, rest, Y, rs, N, qy, Cy, Ey, W, lag, Nat.add(y0, y1), i10), (cp, (Or.ord_nap_13(ds, rest, Lo.nap(O), Lo.nap(Q), Lo.nap(S), Lo.nap(C), Lo.nap(Y), or), sm))))))), Tu.tally_swap(rest, Tu.Each{}))))

def vis_13(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +k0: Nat, +p0: U32, +t0: Nat, +k1: Nat, +p1: U32, +t1: Nat, +sum: Nat, +s0: Nat, +c0: Nat, +y0: Nat, +s1: Nat, +c1: Nat, +y1: Nat, +O: On.Bt, +Q: On.Bt, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, inv: Inv(St{s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, z0, z1, z3, ds, Con{13n, rest}, sold}, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum)) -> Vis(13n, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, z0, z1, z3, ds, rest, sold):
  vis_13.at(Nat.is_eq(Se.tire(z3), 60n), tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, z0, z1, z3, ds, rest, sold, {==}, inv)

# ---- The belts ----

def in_dry(+rs: +List<Ta.Page>, +N: Nat, +q: Nat, +C: Nat, +E: Nat, +W: Nat, +lag: Nat, +a: Nat, +u: Nat, +low: U32, +n: Nat, i: In.In(rs, N, q, C, E, W, lag, a, u, Li.P0{}, low, n)) -> T.Le(n, 60n):
  (w, r) = i
  (k, r2) = r
  (it, d) = r2
  (d1, d2) = d
  d2

def way_dry(+ro: +List<Ta.Page>, +R: Nat, +u: Nat, +low: U32, +n: Nat, i: Way(On.Bt{Li.P0{}, low, n}, ro, R, u)) -> T.Le(n, 60n):
  (k, d) = i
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

def way_slid(s: Li.Slid, +ro: +List<Ta.Page>, +R: Nat, +u: Nat, k: Ta.Slid_k(s, ro, Nat.add(R, u)), c: In.Clear(s)) -> Way(Se.bt(s), ro, R, u):
  match s:
    case Li.Slid{+b, +low, +gone}:
      (k, In.dry(b, low, gone, c))

def way_none(+ro: +List<Ta.Page>, +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +R: Nat, +u: Nat, +n: Nat, +g: T.Le(n, 60n)) -> Way(On.Bt{Li.P0{}, M.one(), n}, ro, R, u):
  ((Ta.Ix{0n, 0n}, (iO, A.le_trans(Ta.wait(ro, Ta.Ix{0n, 0n}), 0n, Nat.add(R, u), A.le_of_eq(Ta.wait(ro, Ta.Ix{0n, 0n}), 0n, jO), A.zero_le(Nat.add(R, u))))), ({==}, g))

def way_on(+ro: +List<Ta.Page>, +okO: M.Yes(Ta.pages_fine(ro, ro, On.quick(), 15n, True{})), +R: Nat, +u: Nat, +b: Li.Pos, +low: U32, +n: Nat, i: Way(On.Bt{b, low, n}, ro, R, 1n+u), +h: M.No(Li.at_end(b, On.quick()))) -> Way(Se.bt(Li.stay(b, On.quick())), ro, R, u):
  (k, d) = i
  way_slid(Li.stay(b, On.quick()), ro, R, u, Ta.slid_more(Li.stay(b, On.quick()), ro, Nat.sub(Nat.add(R, 1n+u), 1n), Nat.add(R, u), Ta.k_on(ro, On.quick(), 15n, True{}, okO, b, low, Nat.add(R, 1n+u), k, h), Ou.less(Nat.add(R, 1n+u), R, u, A.le_refl(Nat.add(R, 1n+u)))), In.clear_stay(b, On.quick()))

def way_pass(+ro: +List<Ta.Page>, +okO: M.Yes(Ta.pages_fine(ro, ro, On.quick(), 15n, True{})), +R: Nat, +u: Nat, +b: Li.Pos, +low: U32, +n: Nat, i: Way(On.Bt{b, low, n}, ro, R, 1n+u), +h: M.Yes(Li.at_end(b, On.quick()))) -> Way(Se.bt(Li.pass(b, On.quick())), ro, R, u):
  (k, d) = i
  way_slid(Li.pass(b, On.quick()), ro, R, u, Ta.slid_more(Li.pass(b, On.quick()), ro, Nat.sub(Nat.add(R, 1n+u), 1n), Nat.add(R, u), Ta.k_pass(ro, On.quick(), 15n, True{}, okO, b, low, Nat.add(R, 1n+u), k, h), Ou.less(Nat.add(R, 1n+u), R, u, A.le_refl(Nat.add(R, 1n+u)))), In.clear_pass(b, On.quick()))

def way_two(+ro: +List<Ta.Page>, +okO: M.Yes(Ta.pages_fine(ro, ro, On.quick(), 15n, True{})), +R: Nat, +u: Nat, +b: Li.Pos, +low: U32, +n: Nat, i: Way(On.Bt{b, low, n}, ro, R, u)) -> M.No(U32.is_le(M.one(), Li.second(b, On.quick()))):
  (k, d) = i
  Ta.k_two(ro, On.quick(), 15n, True{}, okO, b, low, Nat.add(R, u), k)


# A crucible that takes an item.
def up_s(+s: Nat, +c: Nat, +y: Nat, +l: {Nat.is_lt(s, 30n) == True{} : Bool}, h: Three(s, c, y)) -> Three(1n+s, c, y):
  (x, r) = h
  (Lo.lt_le(s, 30n, l), r)

def up_c(+s: Nat, +c: Nat, +y: Nat, +l: {Nat.is_lt(c, 30n) == True{} : Bool}, h: Three(s, c, y)) -> Three(s, 1n+c, y):
  (x, r) = h
  (z, q) = r
  (x, (Lo.lt_le(c, 30n, l), q))

def up_y(+s: Nat, +c: Nat, +y: Nat, +l: {Nat.is_lt(y, 30n) == True{} : Bool}, h: Three(s, c, y)) -> Three(s, c, 1n+y):
  (x, r) = h
  (z, q) = r
  (x, (z, Lo.lt_le(y, 30n, l)))

def in_a(+s: Nat, +c: Nat, +y: Nat, +s2: Nat, +c2: Nat, +y2: Nat, +n: Nat, +m: Nat, +l: Nat, h: M.Both(Three(s, c, y), Three(n, m, l)), g: Three(s2, c2, y2)) -> M.Both(Three(s2, c2, y2), Three(n, m, l)):
  (x, r) = h
  (g, r)

def in_z(+s: Nat, +c: Nat, +y: Nat, +s2: Nat, +c2: Nat, +y2: Nat, +n: Nat, +m: Nat, +l: Nat, h: M.Both(Three(n, m, l), Three(s, c, y)), g: Three(s2, c2, y2)) -> M.Both(Three(n, m, l), Three(s2, c2, y2)):
  (x, r) = h
  (x, g)

# B takes one: one more in both together.
def slid_b(v: Li.Slid, +rs: +List<Ta.Page>, +N: Nat, +q: Nat, +C: Nat, +E: Nat, +W: Nat, +lag: Nat, +a: Nat, +b: Nat, +u: Nat, i: In.In_s(v, rs, N, q, C, E, W, lag, 1n+Nat.add(a, b), u)) -> In.In_s(v, rs, N, q, C, E, W, lag, Nat.add(a, 1n+b), u):
  %Equal.sym(Nat, Nat.add(a, 1n+b), 1n+Nat.add(a, b), A.add_succ(a, b)) : In.In_s(v, rs, N, q, C, E, W, lag, _, u)
  i

def held_left(v: Li.Slid) -> {Lo.held(Se.bt(v)) == In.left(v) : Nat}:
  match v:
    case Li.Slid{b, low, g}:
      {==}

def full(+a: Nat, +b: Nat, +h: M.No(Nat.is_lt(a, 30n)), +g: M.No(Nat.is_lt(b, 30n))) -> T.Le(60n, Nat.add(a, b)):
  A.add_le_add(30n, a, 30n, b, Lo.not_lt(a, 30n, h), Lo.not_lt(b, 30n, g))

def left_is(+v: Li.Slid, +c: Nat, +e: {c == In.left(v) : Nat}) -> {c == Lo.held(Se.bt(v)) : Nat}:
  Equal.trans(Nat, c, In.left(v), Lo.held(Se.bt(v)), e, Equal.sym(Nat, Lo.held(Se.bt(v)), In.left(v), held_left(v)))

def stay_6(+v: Li.Slid, +c: Nat, +o: Nat, +sold: Nat, +sum: Nat, +e: {c == In.left(v) : Nat}, +s: {Nat.add(sold, Nat.add(c, o)) == sum : Nat}) -> {Nat.add(sold, Nat.add(Lo.held(Se.bt(v)), o)) == sum : Nat}:
  %left_is(v, c, e) : {Nat.add(sold, Nat.add(_, o)) == sum : Nat}
  s

def stay_7(+v: Li.Slid, +c: Nat, +o: Nat, +sold: Nat, +sum: Nat, +e: {c == In.left(v) : Nat}, +s: {Nat.add(sold, Nat.add(o, c)) == sum : Nat}) -> {Nat.add(sold, Nat.add(o, Lo.held(Se.bt(v)))) == sum : Nat}:
  %left_is(v, c, e) : {Nat.add(sold, Nat.add(o, _)) == sum : Nat}
  s

def pass_6(+v: Li.Slid, +c: Nat, +o: Nat, +sold: Nat, +sum: Nat, +f: {c == 1n+A.pred(c) : Nat}, +e: {A.pred(c) == In.left(v) : Nat}, +s: {Nat.add(sold, Nat.add(c, o)) == sum : Nat}) -> {Nat.add(1n+sold, Nat.add(Lo.held(Se.bt(v)), o)) == sum : Nat}:
  %left_is(v, A.pred(c), e) : {1n+Nat.add(sold, Nat.add(_, o)) == sum : Nat}
  +g = {(%f : {Nat.add(sold, Nat.add(_, o)) == sum : Nat}; s) : {Nat.add(sold, 1n+Nat.add(A.pred(c), o)) == sum : Nat}}
  Equal.trans(Nat, 1n+Nat.add(sold, Nat.add(A.pred(c), o)), Nat.add(sold, 1n+Nat.add(A.pred(c), o)), sum, Equal.sym(Nat, Nat.add(sold, 1n+Nat.add(A.pred(c), o)), 1n+Nat.add(sold, Nat.add(A.pred(c), o)), A.add_succ(sold, Nat.add(A.pred(c), o))), g)

def pass_7(+v: Li.Slid, +c: Nat, +o: Nat, +sold: Nat, +sum: Nat, +f: {c == 1n+A.pred(c) : Nat}, +e: {A.pred(c) == In.left(v) : Nat}, +s: {Nat.add(sold, Nat.add(o, c)) == sum : Nat}) -> {Nat.add(1n+sold, Nat.add(o, Lo.held(Se.bt(v)))) == sum : Nat}:
  %left_is(v, A.pred(c), e) : {1n+Nat.add(sold, Nat.add(o, _)) == sum : Nat}
  +g = {(%f : {Nat.add(sold, Nat.add(o, _)) == sum : Nat}; s) : {Nat.add(sold, Nat.add(o, 1n+A.pred(c))) == sum : Nat}}
  +h = {(%A.add_succ(o, A.pred(c)) : {Nat.add(sold, _) == sum : Nat}; g) : {Nat.add(sold, 1n+Nat.add(o, A.pred(c))) == sum : Nat}}
  Equal.trans(Nat, 1n+Nat.add(sold, Nat.add(o, A.pred(c))), Nat.add(sold, 1n+Nat.add(o, A.pred(c))), sum, Equal.sym(Nat, Nat.add(sold, 1n+Nat.add(o, A.pred(c))), 1n+Nat.add(sold, Nat.add(o, A.pred(c))), A.add_succ(sold, Nat.add(o, A.pred(c)))), h)

def dry_6(e: Bool, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +k0: Nat, +p0: U32, +t0: Nat, +k1: Nat, +p1: U32, +t1: Nat, +sum: Nat, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), most, True{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ta.pages_fine(ro, ro, On.quick(), 15n, True{})), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +ht: T.Le(lag, Nat.add(top, N)), +ees: T.Le(Es, Nat.mul(5n, qs)), +h5s: T.Le(Nat.mul(most, N), Nat.mul(5n, qs)), +h4s: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(65n, qs), Cs)), +eec: T.Le(Ec, Nat.mul(5n, qc)), +h5c: T.Le(Nat.mul(most, N), Nat.mul(5n, qc)), +h4c: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(65n, qc), Cc)), +eey: T.Le(Ey, Nat.mul(5n, qy)), +h5y: T.Le(Nat.mul(most, N), Nat.mul(5n, qy)), +h4y: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(65n, qy), Cy)), +s0: Nat, +c0: Nat, +y0: Nat, +s1: Nat, +c1: Nat, +y1: Nat, +Q: On.Bt, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +low: U32, +n: Nat, +g: {Nat.is_eq(1n+n, 60n) == e : Bool}, +l: {Nat.is_lt(n, 60n) == True{} : Bool}, +w: {Nat.is_eq(n, 60n) == False{} : Bool}, inv: Inv(St{s0, c0, y0, s1, c1, y1, On.Bt{Li.P0{}, low, n}, Q, S, C, Y, z0, z1, z3, ds, Con{6n, rest}, sold}, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum)) -> Vis(6n, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, s0, c0, y0, s1, c1, y1, On.Bt{Li.P0{}, low, n}, Q, S, C, Y, z0, z1, z3, ds, rest, sold):
  match e:
    case False{}:
      (w6, r0) = inv
      (w7, r1) = r0
      (i8, r2) = r1
      (i9, r3) = r2
      (i10, r4) = r3
      (cp, r5) = r4
      (or, sm) = r5
      (St{s0, c0, y0, s1, c1, y1, On.Bt{Li.P0{}, M.one(), 1n+n}, Q, S, C, Y, z0, z1, z3, 6n <> ds, rest, sold}, (Sd.idle_6(tm, late, na, nb, t, Cu.Kt{s0, c0, k0, y0, p0, t0}, Cu.Kt{s1, c1, k1, y1, p1, t1}, z0, z1, z3, tail2(ds), rest, sold, Q, S, C, Y, low, n, l, g), ((way_none(ro, iO, jO, R0, Tu.tally(rest, Tu.Of{6n}), 1n+n, Lo.lt_le(n, 60n, l)), (w7, (i8, (i9, (i10, (cp, (Or.ord_same(6n <> ds, rest, n, Lo.nap(Q), Lo.nap(S), Lo.nap(C), Lo.nap(Y), 1n+n, Lo.nap(Q), Lo.nap(S), Lo.nap(C), Lo.nap(Y), Lo.off_two(Nat.is_eq(n, 60n), Nat.is_eq(1n+n, 60n), w, g), {==}, {==}, {==}, {==}, Or.ord_go(6n, ds, rest, n, Lo.nap(Q), Lo.nap(S), Lo.nap(C), Lo.nap(Y), or)), sm))))))), {==})))
    case True{}:
      (w6, r0) = inv
      (w7, r1) = r0
      (i8, r2) = r1
      (i9, r3) = r2
      (i10, r4) = r3
      (cp, r5) = r4
      (or, sm) = r5
      (St{s0, c0, y0, s1, c1, y1, On.Bt{Li.P0{}, M.one(), 1n+n}, Q, S, C, Y, z0, z1, z3, ds, M.swap(rest), sold}, (Sd.sleep_6(tm, late, na, nb, t, Cu.Kt{s0, c0, k0, y0, p0, t0}, Cu.Kt{s1, c1, k1, y1, p1, t1}, z0, z1, z3, tail2(ds), rest, sold, Q, S, C, Y, low, n, l, g), ((way_none(ro, iO, jO, R0, Tu.tally(M.swap(rest), Tu.Of{6n}), 1n+n, Lo.lt_le(n, 60n, l)), (way_swap(7n, rest, Q, ro, R1, w7), (in_swap(8n, rest, S, rs, N, qs, Cs, Es, W, lag, Nat.add(s0, s1), i8), (in_swap(9n, rest, C, rs, N, qc, Cc, Ec, W, lag, Nat.add(c0, c1), i9), (in_swap(10n, rest, Y, rs, N, qy, Cy, Ey, W, lag, Nat.add(y0, y1), i10), (cp, (Or.ord_nap_6(ds, rest, n, Lo.nap(Q), Lo.nap(S), Lo.nap(C), Lo.nap(Y), 1n+n, g, w, or), sm))))))), Tu.tally_swap(rest, Tu.Each{}))))

def put_6(+v: Li.Slid, +sold2: Nat, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +k0: Nat, +p0: U32, +t0: Nat, +k1: Nat, +p1: U32, +t1: Nat, +sum: Nat, +s0: Nat, +c0: Nat, +y0: Nat, +s1: Nat, +c1: Nat, +y1: Nat, +Q: On.Bt, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +w: {Nat.is_eq(n, 60n) == False{} : Bool},
  +e: {Sd.visit(tm, late, na, nb, t, 6n, D.work(Cu.Kt{s0, c0, k0, y0, p0, t0}, Cu.Kt{s1, c1, k1, y1, p1, t1}, On.Bt{b, low, n}, Q, S, C, Y, z0, z1, z3, tail2(ds), rest, sold)) == D.work(Cu.Kt{s0, c0, k0, y0, p0, t0}, Cu.Kt{s1, c1, k1, y1, p1, t1}, Se.bt(v), Q, S, C, Y, z0, z1, z3, 6n <> tail2(ds), rest, sold2) : G.Work}, new: Way(Se.bt(v), ro, R0, Tu.tally(rest, Tu.Of{6n})), w7: Way(Q, ro, R1, Tu.tally(rest, Tu.Of{7n})), i8: Be.In_b(S, rs, N, qs, Cs, Es, W, lag, Nat.add(s0, s1), Tu.tally(rest, Tu.Of{8n})), i9: Be.In_b(C, rs, N, qc, Cc, Ec, W, lag, Nat.add(c0, c1), Tu.tally(rest, Tu.Of{9n})), i10: Be.In_b(Y, rs, N, qy, Cy, Ey, W, lag, Nat.add(y0, y1), Tu.tally(rest, Tu.Of{10n})), cp: M.Both(Three(s0, c0, y0), Three(s1, c1, y1)), or: Or.Ord(ds, Con{6n, rest}, n, Lo.nap(Q), Lo.nap(S), Lo.nap(C), Lo.nap(Y)), sm: {Nat.add(sold2, Nat.add(Lo.held(Se.bt(v)), Lo.held(Q))) == sum : Nat}) -> Vis(6n, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, s0, c0, y0, s1, c1, y1, On.Bt{b, low, n}, Q, S, C, Y, z0, z1, z3, ds, rest, sold):
  (St{s0, c0, y0, s1, c1, y1, Se.bt(v), Q, S, C, Y, z0, z1, z3, 6n <> ds, rest, sold2}, (e, ((new, (w7, (i8, (i9, (i10, (cp, (Or.ord_same(6n <> ds, rest, n, Lo.nap(Q), Lo.nap(S), Lo.nap(C), Lo.nap(Y), Lo.nap(Se.bt(v)), Lo.nap(Q), Lo.nap(S), Lo.nap(C), Lo.nap(Y), Lo.awake_slid(v, n, w), {==}, {==}, {==}, {==}, Or.ord_go(6n, ds, rest, n, Lo.nap(Q), Lo.nap(S), Lo.nap(C), Lo.nap(Y), or)), sm))))))), {==})))

def wet_6(e1: Bool, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +k0: Nat, +p0: U32, +t0: Nat, +k1: Nat, +p1: U32, +t1: Nat, +sum: Nat, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), most, True{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ta.pages_fine(ro, ro, On.quick(), 15n, True{})), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +ht: T.Le(lag, Nat.add(top, N)), +ees: T.Le(Es, Nat.mul(5n, qs)), +h5s: T.Le(Nat.mul(most, N), Nat.mul(5n, qs)), +h4s: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(65n, qs), Cs)), +eec: T.Le(Ec, Nat.mul(5n, qc)), +h5c: T.Le(Nat.mul(most, N), Nat.mul(5n, qc)), +h4c: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(65n, qc), Cc)), +eey: T.Le(Ey, Nat.mul(5n, qy)), +h5y: T.Le(Nat.mul(most, N), Nat.mul(5n, qy)), +h4y: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(65n, qy), Cy)), +s0: Nat, +c0: Nat, +y0: Nat, +s1: Nat, +c1: Nat, +y1: Nat, +Q: On.Bt, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +so: M.Yes(Li.some(b)), +w: {Nat.is_eq(n, 60n) == False{} : Bool}, +mine: Way(On.Bt{b, low, n}, ro, R0, 1n+Tu.tally(rest, Tu.Of{6n})), w7: Way(Q, ro, R1, Tu.tally(rest, Tu.Of{7n})), i8: Be.In_b(S, rs, N, qs, Cs, Es, W, lag, Nat.add(s0, s1), Tu.tally(rest, Tu.Of{8n})), i9: Be.In_b(C, rs, N, qc, Cc, Ec, W, lag, Nat.add(c0, c1), Tu.tally(rest, Tu.Of{9n})), i10: Be.In_b(Y, rs, N, qy, Cy, Ey, W, lag, Nat.add(y0, y1), Tu.tally(rest, Tu.Of{10n})), cp: M.Both(Three(s0, c0, y0), Three(s1, c1, y1)), or: Or.Ord(ds, Con{6n, rest}, n, Lo.nap(Q), Lo.nap(S), Lo.nap(C), Lo.nap(Y)), +sm: {Nat.add(sold, Nat.add(Li.count(b), Lo.held(Q))) == sum : Nat},
  +g1: {Li.at_end(b, On.quick()) == e1 : Bool}) -> Vis(6n, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, s0, c0, y0, s1, c1, y1, On.Bt{b, low, n}, Q, S, C, Y, z0, z1, z3, ds, rest, sold):
  match e1:
    case False{}:
      put_6(Li.stay(b, On.quick()), sold, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, s0, c0, y0, s1, c1, y1, Q, S, C, Y, z0, z1, z3, ds, rest, sold, b, low, n, w, Sd.stays_6(tm, late, na, nb, t, Cu.Kt{s0, c0, k0, y0, p0, t0}, Cu.Kt{s1, c1, k1, y1, p1, t1}, z0, z1, z3, tail2(ds), rest, sold, Q, S, C, Y, b, low, n, so, g1), way_on(ro, okO, R0, Tu.tally(rest, Tu.Of{6n}), b, low, n, mine, g1), w7, i8, i9, i10, cp, or, stay_6(Li.stay(b, On.quick()), Li.count(b), Lo.held(Q), sold, sum, In.stay_left(b, On.quick()), sm))
    case True{}:
      put_6(Li.pass(b, On.quick()), 1n+sold, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, s0, c0, y0, s1, c1, y1, Q, S, C, Y, z0, z1, z3, ds, rest, sold, b, low, n, w, Sd.goes_6(tm, late, na, nb, t, Cu.Kt{s0, c0, k0, y0, p0, t0}, Cu.Kt{s1, c1, k1, y1, p1, t1}, z0, z1, z3, tail2(ds), rest, sold, Q, S, C, Y, b, low, n, so, g1, way_two(ro, okO, R0, 1n+Tu.tally(rest, Tu.Of{6n}), b, low, n, mine)), way_pass(ro, okO, R0, Tu.tally(rest, Tu.Of{6n}), b, low, n, mine, g1), w7, i8, i9, i10, cp, or, pass_6(Li.pass(b, On.quick()), Li.count(b), Lo.held(Q), sold, sum, In.full_count(b, so), In.pass_left(b, On.quick()), sm))

def vis_6.b(b: Li.Pos, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +k0: Nat, +p0: U32, +t0: Nat, +k1: Nat, +p1: U32, +t1: Nat, +sum: Nat, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), most, True{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ta.pages_fine(ro, ro, On.quick(), 15n, True{})), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +ht: T.Le(lag, Nat.add(top, N)), +ees: T.Le(Es, Nat.mul(5n, qs)), +h5s: T.Le(Nat.mul(most, N), Nat.mul(5n, qs)), +h4s: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(65n, qs), Cs)), +eec: T.Le(Ec, Nat.mul(5n, qc)), +h5c: T.Le(Nat.mul(most, N), Nat.mul(5n, qc)), +h4c: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(65n, qc), Cc)), +eey: T.Le(Ey, Nat.mul(5n, qy)), +h5y: T.Le(Nat.mul(most, N), Nat.mul(5n, qy)), +h4y: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(65n, qy), Cy)), +s0: Nat, +c0: Nat, +y0: Nat, +s1: Nat, +c1: Nat, +y1: Nat, +Q: On.Bt, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +low: U32, +n: Nat, +w: {Nat.is_eq(n, 60n) == False{} : Bool}, inv: Inv(St{s0, c0, y0, s1, c1, y1, On.Bt{b, low, n}, Q, S, C, Y, z0, z1, z3, ds, Con{6n, rest}, sold}, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum)) -> Vis(6n, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, s0, c0, y0, s1, c1, y1, On.Bt{b, low, n}, Q, S, C, Y, z0, z1, z3, ds, rest, sold):
  match b:
    case Li.P0{}:
      (+mine, r0) = inv
      (w7, r1) = r0
      (i8, r2) = r1
      (i9, r3) = r2
      (i10, r4) = r3
      (cp, r5) = r4
      (or, sm) = r5
      +l = {Lo.lt_of(n, way_dry(ro, R0, 1n+Tu.tally(rest, Tu.Of{6n}), low, n, mine), w) : {Nat.is_lt(n, 60n) == True{} : Bool}}
      dry_6(Nat.is_eq(1n+n, 60n), tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, okI, iI, jI, okO, iO, jO, ht, ees, h5s, h4s, eec, h5c, h4c, eey, h5y, h4y, s0, c0, y0, s1, c1, y1, Q, S, C, Y, z0, z1, z3, ds, rest, sold, low, n, {==}, l, w, (mine, (w7, (i8, (i9, (i10, (cp, (or, sm))))))))
    case Li.P1{+h0}:
      (w6, r0) = inv
      (w7, r1) = r0
      (i8, r2) = r1
      (i9, r3) = r2
      (i10, r4) = r3
      (cp, r5) = r4
      (or, sm) = r5
      wet_6(Li.at_end(Li.P1{h0}, On.quick()), tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, okI, iI, jI, okO, iO, jO, ht, ees, h5s, h4s, eec, h5c, h4c, eey, h5y, h4y, s0, c0, y0, s1, c1, y1, Q, S, C, Y, z0, z1, z3, ds, rest, sold, Li.P1{h0}, low, n, {==}, w, w6, w7, i8, i9, i10, cp, or, sm, {==})
    case Li.P2{+h0, +h1}:
      (w6, r0) = inv
      (w7, r1) = r0
      (i8, r2) = r1
      (i9, r3) = r2
      (i10, r4) = r3
      (cp, r5) = r4
      (or, sm) = r5
      wet_6(Li.at_end(Li.P2{h0, h1}, On.quick()), tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, okI, iI, jI, okO, iO, jO, ht, ees, h5s, h4s, eec, h5c, h4c, eey, h5y, h4y, s0, c0, y0, s1, c1, y1, Q, S, C, Y, z0, z1, z3, ds, rest, sold, Li.P2{h0, h1}, low, n, {==}, w, w6, w7, i8, i9, i10, cp, or, sm, {==})
    case Li.P3{+h0, +h1, +h2}:
      (w6, r0) = inv
      (w7, r1) = r0
      (i8, r2) = r1
      (i9, r3) = r2
      (i10, r4) = r3
      (cp, r5) = r4
      (or, sm) = r5
      wet_6(Li.at_end(Li.P3{h0, h1, h2}, On.quick()), tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, okI, iI, jI, okO, iO, jO, ht, ees, h5s, h4s, eec, h5c, h4c, eey, h5y, h4y, s0, c0, y0, s1, c1, y1, Q, S, C, Y, z0, z1, z3, ds, rest, sold, Li.P3{h0, h1, h2}, low, n, {==}, w, w6, w7, i8, i9, i10, cp, or, sm, {==})

def awake_6(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +k0: Nat, +p0: U32, +t0: Nat, +k1: Nat, +p1: U32, +t1: Nat, +sum: Nat, +s0: Nat, +c0: Nat, +y0: Nat, +s1: Nat, +c1: Nat, +y1: Nat, +O: On.Bt, +Q: On.Bt, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +n: Nat, +e: {Lo.nap(O) == n : Nat}, inv: Inv(St{s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, z0, z1, z3, ds, Con{6n, rest}, sold}, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum)) -> {Nat.is_eq(n, 60n) == False{} : Bool}:
  (w6, r0) = inv
  (w7, r1) = r0
  (i8, r2) = r1
  (i9, r3) = r2
  (i10, r4) = r3
  (cp, r5) = r4
  (or, sm) = r5
  %e : {Nat.is_eq(_, 60n) == False{} : Bool}
  Or.own_6(ds, rest, Lo.nap(O), Lo.nap(Q), Lo.nap(S), Lo.nap(C), Lo.nap(Y), or)

def vis_6(O: On.Bt, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +k0: Nat, +p0: U32, +t0: Nat, +k1: Nat, +p1: U32, +t1: Nat, +sum: Nat, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), most, True{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ta.pages_fine(ro, ro, On.quick(), 15n, True{})), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +ht: T.Le(lag, Nat.add(top, N)), +ees: T.Le(Es, Nat.mul(5n, qs)), +h5s: T.Le(Nat.mul(most, N), Nat.mul(5n, qs)), +h4s: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(65n, qs), Cs)), +eec: T.Le(Ec, Nat.mul(5n, qc)), +h5c: T.Le(Nat.mul(most, N), Nat.mul(5n, qc)), +h4c: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(65n, qc), Cc)), +eey: T.Le(Ey, Nat.mul(5n, qy)), +h5y: T.Le(Nat.mul(most, N), Nat.mul(5n, qy)), +h4y: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(65n, qy), Cy)), +s0: Nat, +c0: Nat, +y0: Nat, +s1: Nat, +c1: Nat, +y1: Nat, +Q: On.Bt, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +inv: Inv(St{s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, z0, z1, z3, ds, Con{6n, rest}, sold}, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum)) -> Vis(6n, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, z0, z1, z3, ds, rest, sold):
  match O:
    case On.Bt{+b, +low, +n}:
      vis_6.b(b, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, okI, iI, jI, okO, iO, jO, ht, ees, h5s, h4s, eec, h5c, h4c, eey, h5y, h4y, s0, c0, y0, s1, c1, y1, Q, S, C, Y, z0, z1, z3, ds, rest, sold, low, n, awake_6(tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, s0, c0, y0, s1, c1, y1, On.Bt{b, low, n}, Q, S, C, Y, z0, z1, z3, ds, rest, sold, n, {==}, inv), inv)

def dry_7(e: Bool, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +k0: Nat, +p0: U32, +t0: Nat, +k1: Nat, +p1: U32, +t1: Nat, +sum: Nat, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), most, True{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ta.pages_fine(ro, ro, On.quick(), 15n, True{})), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +ht: T.Le(lag, Nat.add(top, N)), +ees: T.Le(Es, Nat.mul(5n, qs)), +h5s: T.Le(Nat.mul(most, N), Nat.mul(5n, qs)), +h4s: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(65n, qs), Cs)), +eec: T.Le(Ec, Nat.mul(5n, qc)), +h5c: T.Le(Nat.mul(most, N), Nat.mul(5n, qc)), +h4c: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(65n, qc), Cc)), +eey: T.Le(Ey, Nat.mul(5n, qy)), +h5y: T.Le(Nat.mul(most, N), Nat.mul(5n, qy)), +h4y: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(65n, qy), Cy)), +s0: Nat, +c0: Nat, +y0: Nat, +s1: Nat, +c1: Nat, +y1: Nat, +O: On.Bt, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +low: U32, +n: Nat, +g: {Nat.is_eq(1n+n, 60n) == e : Bool}, +l: {Nat.is_lt(n, 60n) == True{} : Bool}, +w: {Nat.is_eq(n, 60n) == False{} : Bool}, inv: Inv(St{s0, c0, y0, s1, c1, y1, O, On.Bt{Li.P0{}, low, n}, S, C, Y, z0, z1, z3, ds, Con{7n, rest}, sold}, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum)) -> Vis(7n, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, s0, c0, y0, s1, c1, y1, O, On.Bt{Li.P0{}, low, n}, S, C, Y, z0, z1, z3, ds, rest, sold):
  match e:
    case False{}:
      (w6, r0) = inv
      (w7, r1) = r0
      (i8, r2) = r1
      (i9, r3) = r2
      (i10, r4) = r3
      (cp, r5) = r4
      (or, sm) = r5
      (St{s0, c0, y0, s1, c1, y1, O, On.Bt{Li.P0{}, M.one(), 1n+n}, S, C, Y, z0, z1, z3, 7n <> ds, rest, sold}, (Sd.idle_7(tm, late, na, nb, t, Cu.Kt{s0, c0, k0, y0, p0, t0}, Cu.Kt{s1, c1, k1, y1, p1, t1}, z0, z1, z3, tail2(ds), rest, sold, O, S, C, Y, low, n, l, g), ((w6, (way_none(ro, iO, jO, R1, Tu.tally(rest, Tu.Of{7n}), 1n+n, Lo.lt_le(n, 60n, l)), (i8, (i9, (i10, (cp, (Or.ord_same(7n <> ds, rest, Lo.nap(O), n, Lo.nap(S), Lo.nap(C), Lo.nap(Y), Lo.nap(O), 1n+n, Lo.nap(S), Lo.nap(C), Lo.nap(Y), {==}, Lo.off_two(Nat.is_eq(n, 60n), Nat.is_eq(1n+n, 60n), w, g), {==}, {==}, {==}, Or.ord_go(7n, ds, rest, Lo.nap(O), n, Lo.nap(S), Lo.nap(C), Lo.nap(Y), or)), sm))))))), {==})))
    case True{}:
      (w6, r0) = inv
      (w7, r1) = r0
      (i8, r2) = r1
      (i9, r3) = r2
      (i10, r4) = r3
      (cp, r5) = r4
      (or, sm) = r5
      (St{s0, c0, y0, s1, c1, y1, O, On.Bt{Li.P0{}, M.one(), 1n+n}, S, C, Y, z0, z1, z3, ds, M.swap(rest), sold}, (Sd.sleep_7(tm, late, na, nb, t, Cu.Kt{s0, c0, k0, y0, p0, t0}, Cu.Kt{s1, c1, k1, y1, p1, t1}, z0, z1, z3, tail2(ds), rest, sold, O, S, C, Y, low, n, l, g), ((way_swap(6n, rest, O, ro, R0, w6), (way_none(ro, iO, jO, R1, Tu.tally(M.swap(rest), Tu.Of{7n}), 1n+n, Lo.lt_le(n, 60n, l)), (in_swap(8n, rest, S, rs, N, qs, Cs, Es, W, lag, Nat.add(s0, s1), i8), (in_swap(9n, rest, C, rs, N, qc, Cc, Ec, W, lag, Nat.add(c0, c1), i9), (in_swap(10n, rest, Y, rs, N, qy, Cy, Ey, W, lag, Nat.add(y0, y1), i10), (cp, (Or.ord_nap_7(ds, rest, Lo.nap(O), n, Lo.nap(S), Lo.nap(C), Lo.nap(Y), 1n+n, g, w, or), sm))))))), Tu.tally_swap(rest, Tu.Each{}))))

def put_7(+v: Li.Slid, +sold2: Nat, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +k0: Nat, +p0: U32, +t0: Nat, +k1: Nat, +p1: U32, +t1: Nat, +sum: Nat, +s0: Nat, +c0: Nat, +y0: Nat, +s1: Nat, +c1: Nat, +y1: Nat, +O: On.Bt, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +w: {Nat.is_eq(n, 60n) == False{} : Bool},
  +e: {Sd.visit(tm, late, na, nb, t, 7n, D.work(Cu.Kt{s0, c0, k0, y0, p0, t0}, Cu.Kt{s1, c1, k1, y1, p1, t1}, O, On.Bt{b, low, n}, S, C, Y, z0, z1, z3, tail2(ds), rest, sold)) == D.work(Cu.Kt{s0, c0, k0, y0, p0, t0}, Cu.Kt{s1, c1, k1, y1, p1, t1}, O, Se.bt(v), S, C, Y, z0, z1, z3, 7n <> tail2(ds), rest, sold2) : G.Work}, new: Way(Se.bt(v), ro, R1, Tu.tally(rest, Tu.Of{7n})), w6: Way(O, ro, R0, Tu.tally(rest, Tu.Of{6n})), i8: Be.In_b(S, rs, N, qs, Cs, Es, W, lag, Nat.add(s0, s1), Tu.tally(rest, Tu.Of{8n})), i9: Be.In_b(C, rs, N, qc, Cc, Ec, W, lag, Nat.add(c0, c1), Tu.tally(rest, Tu.Of{9n})), i10: Be.In_b(Y, rs, N, qy, Cy, Ey, W, lag, Nat.add(y0, y1), Tu.tally(rest, Tu.Of{10n})), cp: M.Both(Three(s0, c0, y0), Three(s1, c1, y1)), or: Or.Ord(ds, Con{7n, rest}, Lo.nap(O), n, Lo.nap(S), Lo.nap(C), Lo.nap(Y)), sm: {Nat.add(sold2, Nat.add(Lo.held(O), Lo.held(Se.bt(v)))) == sum : Nat}) -> Vis(7n, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, s0, c0, y0, s1, c1, y1, O, On.Bt{b, low, n}, S, C, Y, z0, z1, z3, ds, rest, sold):
  (St{s0, c0, y0, s1, c1, y1, O, Se.bt(v), S, C, Y, z0, z1, z3, 7n <> ds, rest, sold2}, (e, ((w6, (new, (i8, (i9, (i10, (cp, (Or.ord_same(7n <> ds, rest, Lo.nap(O), n, Lo.nap(S), Lo.nap(C), Lo.nap(Y), Lo.nap(O), Lo.nap(Se.bt(v)), Lo.nap(S), Lo.nap(C), Lo.nap(Y), {==}, Lo.awake_slid(v, n, w), {==}, {==}, {==}, Or.ord_go(7n, ds, rest, Lo.nap(O), n, Lo.nap(S), Lo.nap(C), Lo.nap(Y), or)), sm))))))), {==})))

def wet_7(e1: Bool, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +k0: Nat, +p0: U32, +t0: Nat, +k1: Nat, +p1: U32, +t1: Nat, +sum: Nat, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), most, True{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ta.pages_fine(ro, ro, On.quick(), 15n, True{})), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +ht: T.Le(lag, Nat.add(top, N)), +ees: T.Le(Es, Nat.mul(5n, qs)), +h5s: T.Le(Nat.mul(most, N), Nat.mul(5n, qs)), +h4s: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(65n, qs), Cs)), +eec: T.Le(Ec, Nat.mul(5n, qc)), +h5c: T.Le(Nat.mul(most, N), Nat.mul(5n, qc)), +h4c: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(65n, qc), Cc)), +eey: T.Le(Ey, Nat.mul(5n, qy)), +h5y: T.Le(Nat.mul(most, N), Nat.mul(5n, qy)), +h4y: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(65n, qy), Cy)), +s0: Nat, +c0: Nat, +y0: Nat, +s1: Nat, +c1: Nat, +y1: Nat, +O: On.Bt, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +so: M.Yes(Li.some(b)), +w: {Nat.is_eq(n, 60n) == False{} : Bool}, +mine: Way(On.Bt{b, low, n}, ro, R1, 1n+Tu.tally(rest, Tu.Of{7n})), w6: Way(O, ro, R0, Tu.tally(rest, Tu.Of{6n})), i8: Be.In_b(S, rs, N, qs, Cs, Es, W, lag, Nat.add(s0, s1), Tu.tally(rest, Tu.Of{8n})), i9: Be.In_b(C, rs, N, qc, Cc, Ec, W, lag, Nat.add(c0, c1), Tu.tally(rest, Tu.Of{9n})), i10: Be.In_b(Y, rs, N, qy, Cy, Ey, W, lag, Nat.add(y0, y1), Tu.tally(rest, Tu.Of{10n})), cp: M.Both(Three(s0, c0, y0), Three(s1, c1, y1)), or: Or.Ord(ds, Con{7n, rest}, Lo.nap(O), n, Lo.nap(S), Lo.nap(C), Lo.nap(Y)), +sm: {Nat.add(sold, Nat.add(Lo.held(O), Li.count(b))) == sum : Nat},
  +g1: {Li.at_end(b, On.quick()) == e1 : Bool}) -> Vis(7n, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, s0, c0, y0, s1, c1, y1, O, On.Bt{b, low, n}, S, C, Y, z0, z1, z3, ds, rest, sold):
  match e1:
    case False{}:
      put_7(Li.stay(b, On.quick()), sold, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, s0, c0, y0, s1, c1, y1, O, S, C, Y, z0, z1, z3, ds, rest, sold, b, low, n, w, Sd.stays_7(tm, late, na, nb, t, Cu.Kt{s0, c0, k0, y0, p0, t0}, Cu.Kt{s1, c1, k1, y1, p1, t1}, z0, z1, z3, tail2(ds), rest, sold, O, S, C, Y, b, low, n, so, g1), way_on(ro, okO, R1, Tu.tally(rest, Tu.Of{7n}), b, low, n, mine, g1), w6, i8, i9, i10, cp, or, stay_7(Li.stay(b, On.quick()), Li.count(b), Lo.held(O), sold, sum, In.stay_left(b, On.quick()), sm))
    case True{}:
      put_7(Li.pass(b, On.quick()), 1n+sold, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, s0, c0, y0, s1, c1, y1, O, S, C, Y, z0, z1, z3, ds, rest, sold, b, low, n, w, Sd.goes_7(tm, late, na, nb, t, Cu.Kt{s0, c0, k0, y0, p0, t0}, Cu.Kt{s1, c1, k1, y1, p1, t1}, z0, z1, z3, tail2(ds), rest, sold, O, S, C, Y, b, low, n, so, g1, way_two(ro, okO, R1, 1n+Tu.tally(rest, Tu.Of{7n}), b, low, n, mine)), way_pass(ro, okO, R1, Tu.tally(rest, Tu.Of{7n}), b, low, n, mine, g1), w6, i8, i9, i10, cp, or, pass_7(Li.pass(b, On.quick()), Li.count(b), Lo.held(O), sold, sum, In.full_count(b, so), In.pass_left(b, On.quick()), sm))

def vis_7.b(b: Li.Pos, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +k0: Nat, +p0: U32, +t0: Nat, +k1: Nat, +p1: U32, +t1: Nat, +sum: Nat, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), most, True{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ta.pages_fine(ro, ro, On.quick(), 15n, True{})), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +ht: T.Le(lag, Nat.add(top, N)), +ees: T.Le(Es, Nat.mul(5n, qs)), +h5s: T.Le(Nat.mul(most, N), Nat.mul(5n, qs)), +h4s: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(65n, qs), Cs)), +eec: T.Le(Ec, Nat.mul(5n, qc)), +h5c: T.Le(Nat.mul(most, N), Nat.mul(5n, qc)), +h4c: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(65n, qc), Cc)), +eey: T.Le(Ey, Nat.mul(5n, qy)), +h5y: T.Le(Nat.mul(most, N), Nat.mul(5n, qy)), +h4y: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(65n, qy), Cy)), +s0: Nat, +c0: Nat, +y0: Nat, +s1: Nat, +c1: Nat, +y1: Nat, +O: On.Bt, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +low: U32, +n: Nat, +w: {Nat.is_eq(n, 60n) == False{} : Bool}, inv: Inv(St{s0, c0, y0, s1, c1, y1, O, On.Bt{b, low, n}, S, C, Y, z0, z1, z3, ds, Con{7n, rest}, sold}, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum)) -> Vis(7n, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, s0, c0, y0, s1, c1, y1, O, On.Bt{b, low, n}, S, C, Y, z0, z1, z3, ds, rest, sold):
  match b:
    case Li.P0{}:
      (w6, r0) = inv
      (+mine, r1) = r0
      (i8, r2) = r1
      (i9, r3) = r2
      (i10, r4) = r3
      (cp, r5) = r4
      (or, sm) = r5
      +l = {Lo.lt_of(n, way_dry(ro, R1, 1n+Tu.tally(rest, Tu.Of{7n}), low, n, mine), w) : {Nat.is_lt(n, 60n) == True{} : Bool}}
      dry_7(Nat.is_eq(1n+n, 60n), tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, okI, iI, jI, okO, iO, jO, ht, ees, h5s, h4s, eec, h5c, h4c, eey, h5y, h4y, s0, c0, y0, s1, c1, y1, O, S, C, Y, z0, z1, z3, ds, rest, sold, low, n, {==}, l, w, (w6, (mine, (i8, (i9, (i10, (cp, (or, sm))))))))
    case Li.P1{+h0}:
      (w6, r0) = inv
      (w7, r1) = r0
      (i8, r2) = r1
      (i9, r3) = r2
      (i10, r4) = r3
      (cp, r5) = r4
      (or, sm) = r5
      wet_7(Li.at_end(Li.P1{h0}, On.quick()), tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, okI, iI, jI, okO, iO, jO, ht, ees, h5s, h4s, eec, h5c, h4c, eey, h5y, h4y, s0, c0, y0, s1, c1, y1, O, S, C, Y, z0, z1, z3, ds, rest, sold, Li.P1{h0}, low, n, {==}, w, w7, w6, i8, i9, i10, cp, or, sm, {==})
    case Li.P2{+h0, +h1}:
      (w6, r0) = inv
      (w7, r1) = r0
      (i8, r2) = r1
      (i9, r3) = r2
      (i10, r4) = r3
      (cp, r5) = r4
      (or, sm) = r5
      wet_7(Li.at_end(Li.P2{h0, h1}, On.quick()), tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, okI, iI, jI, okO, iO, jO, ht, ees, h5s, h4s, eec, h5c, h4c, eey, h5y, h4y, s0, c0, y0, s1, c1, y1, O, S, C, Y, z0, z1, z3, ds, rest, sold, Li.P2{h0, h1}, low, n, {==}, w, w7, w6, i8, i9, i10, cp, or, sm, {==})
    case Li.P3{+h0, +h1, +h2}:
      (w6, r0) = inv
      (w7, r1) = r0
      (i8, r2) = r1
      (i9, r3) = r2
      (i10, r4) = r3
      (cp, r5) = r4
      (or, sm) = r5
      wet_7(Li.at_end(Li.P3{h0, h1, h2}, On.quick()), tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, okI, iI, jI, okO, iO, jO, ht, ees, h5s, h4s, eec, h5c, h4c, eey, h5y, h4y, s0, c0, y0, s1, c1, y1, O, S, C, Y, z0, z1, z3, ds, rest, sold, Li.P3{h0, h1, h2}, low, n, {==}, w, w7, w6, i8, i9, i10, cp, or, sm, {==})

def awake_7(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +k0: Nat, +p0: U32, +t0: Nat, +k1: Nat, +p1: U32, +t1: Nat, +sum: Nat, +s0: Nat, +c0: Nat, +y0: Nat, +s1: Nat, +c1: Nat, +y1: Nat, +O: On.Bt, +Q: On.Bt, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +n: Nat, +e: {Lo.nap(Q) == n : Nat}, inv: Inv(St{s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, z0, z1, z3, ds, Con{7n, rest}, sold}, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum)) -> {Nat.is_eq(n, 60n) == False{} : Bool}:
  (w6, r0) = inv
  (w7, r1) = r0
  (i8, r2) = r1
  (i9, r3) = r2
  (i10, r4) = r3
  (cp, r5) = r4
  (or, sm) = r5
  %e : {Nat.is_eq(_, 60n) == False{} : Bool}
  Or.own_7(ds, rest, Lo.nap(O), Lo.nap(Q), Lo.nap(S), Lo.nap(C), Lo.nap(Y), or)

def vis_7(Q: On.Bt, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +k0: Nat, +p0: U32, +t0: Nat, +k1: Nat, +p1: U32, +t1: Nat, +sum: Nat, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), most, True{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ta.pages_fine(ro, ro, On.quick(), 15n, True{})), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +ht: T.Le(lag, Nat.add(top, N)), +ees: T.Le(Es, Nat.mul(5n, qs)), +h5s: T.Le(Nat.mul(most, N), Nat.mul(5n, qs)), +h4s: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(65n, qs), Cs)), +eec: T.Le(Ec, Nat.mul(5n, qc)), +h5c: T.Le(Nat.mul(most, N), Nat.mul(5n, qc)), +h4c: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(65n, qc), Cc)), +eey: T.Le(Ey, Nat.mul(5n, qy)), +h5y: T.Le(Nat.mul(most, N), Nat.mul(5n, qy)), +h4y: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(65n, qy), Cy)), +s0: Nat, +c0: Nat, +y0: Nat, +s1: Nat, +c1: Nat, +y1: Nat, +O: On.Bt, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +inv: Inv(St{s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, z0, z1, z3, ds, Con{7n, rest}, sold}, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum)) -> Vis(7n, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, z0, z1, z3, ds, rest, sold):
  match Q:
    case On.Bt{+b, +low, +n}:
      vis_7.b(b, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, okI, iI, jI, okO, iO, jO, ht, ees, h5s, h4s, eec, h5c, h4c, eey, h5y, h4y, s0, c0, y0, s1, c1, y1, O, S, C, Y, z0, z1, z3, ds, rest, sold, low, n, awake_7(tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, s0, c0, y0, s1, c1, y1, O, On.Bt{b, low, n}, S, C, Y, z0, z1, z3, ds, rest, sold, n, {==}, inv), inv)

def dry_8(e: Bool, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +k0: Nat, +p0: U32, +t0: Nat, +k1: Nat, +p1: U32, +t1: Nat, +sum: Nat, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), most, True{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ta.pages_fine(ro, ro, On.quick(), 15n, True{})), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +ht: T.Le(lag, Nat.add(top, N)), +ees: T.Le(Es, Nat.mul(5n, qs)), +h5s: T.Le(Nat.mul(most, N), Nat.mul(5n, qs)), +h4s: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(65n, qs), Cs)), +eec: T.Le(Ec, Nat.mul(5n, qc)), +h5c: T.Le(Nat.mul(most, N), Nat.mul(5n, qc)), +h4c: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(65n, qc), Cc)), +eey: T.Le(Ey, Nat.mul(5n, qy)), +h5y: T.Le(Nat.mul(most, N), Nat.mul(5n, qy)), +h4y: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(65n, qy), Cy)), +s0: Nat, +c0: Nat, +y0: Nat, +s1: Nat, +c1: Nat, +y1: Nat, +O: On.Bt, +Q: On.Bt, +C: On.Bt, +Y: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +low: U32, +n: Nat, +g: {Nat.is_eq(1n+n, 60n) == e : Bool}, +l: {Nat.is_lt(n, 60n) == True{} : Bool}, +w: {Nat.is_eq(n, 60n) == False{} : Bool}, inv: Inv(St{s0, c0, y0, s1, c1, y1, O, Q, On.Bt{Li.P0{}, low, n}, C, Y, z0, z1, z3, ds, Con{8n, rest}, sold}, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum)) -> Vis(8n, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, s0, c0, y0, s1, c1, y1, O, Q, On.Bt{Li.P0{}, low, n}, C, Y, z0, z1, z3, ds, rest, sold):
  match e:
    case False{}:
      (w6, r0) = inv
      (w7, r1) = r0
      (i8, r2) = r1
      (i9, r3) = r2
      (i10, r4) = r3
      (cp, r5) = r4
      (or, sm) = r5
      (St{s0, c0, y0, s1, c1, y1, O, Q, On.Bt{Li.P0{}, M.one(), 1n+n}, C, Y, z0, z1, z3, 8n <> ds, rest, sold}, (Sd.idle_8(tm, late, na, nb, t, Cu.Kt{s0, c0, k0, y0, p0, t0}, Cu.Kt{s1, c1, k1, y1, p1, t1}, z0, z1, z3, tail2(ds), rest, sold, O, Q, C, Y, low, n, l, g), ((w6, (w7, (In.in_nap(rs, N, qs, Cs, Es, W, lag, Nat.add(s0, s1), Tu.tally(rest, Tu.Of{8n}), low, n, 1n+n, ees, i8, iI, jI, Lo.lt_le(n, 60n, l)), (i9, (i10, (cp, (Or.ord_same(8n <> ds, rest, Lo.nap(O), Lo.nap(Q), n, Lo.nap(C), Lo.nap(Y), Lo.nap(O), Lo.nap(Q), 1n+n, Lo.nap(C), Lo.nap(Y), {==}, {==}, Lo.off_two(Nat.is_eq(n, 60n), Nat.is_eq(1n+n, 60n), w, g), {==}, {==}, Or.ord_go(8n, ds, rest, Lo.nap(O), Lo.nap(Q), n, Lo.nap(C), Lo.nap(Y), or)), sm))))))), {==})))
    case True{}:
      (w6, r0) = inv
      (w7, r1) = r0
      (i8, r2) = r1
      (i9, r3) = r2
      (i10, r4) = r3
      (cp, r5) = r4
      (or, sm) = r5
      (St{s0, c0, y0, s1, c1, y1, O, Q, On.Bt{Li.P0{}, M.one(), 1n+n}, C, Y, z0, z1, z3, ds, M.swap(rest), sold}, (Sd.sleep_8(tm, late, na, nb, t, Cu.Kt{s0, c0, k0, y0, p0, t0}, Cu.Kt{s1, c1, k1, y1, p1, t1}, z0, z1, z3, tail2(ds), rest, sold, O, Q, C, Y, low, n, l, g), ((way_swap(6n, rest, O, ro, R0, w6), (way_swap(7n, rest, Q, ro, R1, w7), (in_swap(8n, rest, On.Bt{Li.P0{}, M.one(), 1n+n}, rs, N, qs, Cs, Es, W, lag, Nat.add(s0, s1), In.in_nap(rs, N, qs, Cs, Es, W, lag, Nat.add(s0, s1), Tu.tally(rest, Tu.Of{8n}), low, n, 1n+n, ees, i8, iI, jI, Lo.lt_le(n, 60n, l))), (in_swap(9n, rest, C, rs, N, qc, Cc, Ec, W, lag, Nat.add(c0, c1), i9), (in_swap(10n, rest, Y, rs, N, qy, Cy, Ey, W, lag, Nat.add(y0, y1), i10), (cp, (Or.ord_nap_8(ds, rest, Lo.nap(O), Lo.nap(Q), n, Lo.nap(C), Lo.nap(Y), 1n+n, g, w, or), sm))))))), Tu.tally_swap(rest, Tu.Each{}))))

def put_8(+v: Li.Slid, +a2: Nat, +b2: Nat, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +k0: Nat, +p0: U32, +t0: Nat, +k1: Nat, +p1: U32, +t1: Nat, +sum: Nat, +s0: Nat, +c0: Nat, +y0: Nat, +s1: Nat, +c1: Nat, +y1: Nat, +O: On.Bt, +Q: On.Bt, +C: On.Bt, +Y: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +w: {Nat.is_eq(n, 60n) == False{} : Bool},
  +e: {Sd.visit(tm, late, na, nb, t, 8n, D.work(Cu.Kt{s0, c0, k0, y0, p0, t0}, Cu.Kt{s1, c1, k1, y1, p1, t1}, O, Q, On.Bt{b, low, n}, C, Y, z0, z1, z3, tail2(ds), rest, sold)) == D.work(Cu.Kt{a2, c0, k0, y0, p0, t0}, Cu.Kt{b2, c1, k1, y1, p1, t1}, O, Q, Se.bt(v), C, Y, z0, z1, z3, 8n <> tail2(ds), rest, sold) : G.Work}, new: In.In_s(v, rs, N, qs, Cs, Es, W, lag, Nat.add(a2, b2), Tu.tally(rest, Tu.Of{8n})), w6: Way(O, ro, R0, Tu.tally(rest, Tu.Of{6n})), w7: Way(Q, ro, R1, Tu.tally(rest, Tu.Of{7n})), i9: Be.In_b(C, rs, N, qc, Cc, Ec, W, lag, Nat.add(c0, c1), Tu.tally(rest, Tu.Of{9n})), i10: Be.In_b(Y, rs, N, qy, Cy, Ey, W, lag, Nat.add(y0, y1), Tu.tally(rest, Tu.Of{10n})), cp: M.Both(Three(a2, c0, y0), Three(b2, c1, y1)), or: Or.Ord(ds, Con{8n, rest}, Lo.nap(O), Lo.nap(Q), n, Lo.nap(C), Lo.nap(Y)), sm: {Nat.add(sold, Nat.add(Lo.held(O), Lo.held(Q))) == sum : Nat}) -> Vis(8n, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, s0, c0, y0, s1, c1, y1, O, Q, On.Bt{b, low, n}, C, Y, z0, z1, z3, ds, rest, sold):
  (St{a2, c0, y0, b2, c1, y1, O, Q, Se.bt(v), C, Y, z0, z1, z3, 8n <> ds, rest, sold}, (e, ((w6, (w7, (slid_in(v, rs, N, qs, Cs, Es, W, lag, Nat.add(a2, b2), Tu.tally(rest, Tu.Of{8n}), new), (i9, (i10, (cp, (Or.ord_same(8n <> ds, rest, Lo.nap(O), Lo.nap(Q), n, Lo.nap(C), Lo.nap(Y), Lo.nap(O), Lo.nap(Q), Lo.nap(Se.bt(v)), Lo.nap(C), Lo.nap(Y), {==}, {==}, Lo.awake_slid(v, n, w), {==}, {==}, Or.ord_go(8n, ds, rest, Lo.nap(O), Lo.nap(Q), n, Lo.nap(C), Lo.nap(Y), or)), sm))))))), {==})))

def wet_8(e1: Bool, e2: Bool, e3: Bool, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +k0: Nat, +p0: U32, +t0: Nat, +k1: Nat, +p1: U32, +t1: Nat, +sum: Nat, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), most, True{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ta.pages_fine(ro, ro, On.quick(), 15n, True{})), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +ht: T.Le(lag, Nat.add(top, N)), +ees: T.Le(Es, Nat.mul(5n, qs)), +h5s: T.Le(Nat.mul(most, N), Nat.mul(5n, qs)), +h4s: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(65n, qs), Cs)), +eec: T.Le(Ec, Nat.mul(5n, qc)), +h5c: T.Le(Nat.mul(most, N), Nat.mul(5n, qc)), +h4c: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(65n, qc), Cc)), +eey: T.Le(Ey, Nat.mul(5n, qy)), +h5y: T.Le(Nat.mul(most, N), Nat.mul(5n, qy)), +h4y: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(65n, qy), Cy)), +s0: Nat, +c0: Nat, +y0: Nat, +s1: Nat, +c1: Nat, +y1: Nat, +O: On.Bt, +Q: On.Bt, +C: On.Bt, +Y: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +so: M.Yes(Li.some(b)), +w: {Nat.is_eq(n, 60n) == False{} : Bool}, +mine: In.In(rs, N, qs, Cs, Es, W, lag, Nat.add(s0, s1), 1n+Tu.tally(rest, Tu.Of{8n}), b, low, n), w6: Way(O, ro, R0, Tu.tally(rest, Tu.Of{6n})), w7: Way(Q, ro, R1, Tu.tally(rest, Tu.Of{7n})), i9: Be.In_b(C, rs, N, qc, Cc, Ec, W, lag, Nat.add(c0, c1), Tu.tally(rest, Tu.Of{9n})), i10: Be.In_b(Y, rs, N, qy, Cy, Ey, W, lag, Nat.add(y0, y1), Tu.tally(rest, Tu.Of{10n})), +cp: M.Both(Three(s0, c0, y0), Three(s1, c1, y1)), or: Or.Ord(ds, Con{8n, rest}, Lo.nap(O), Lo.nap(Q), n, Lo.nap(C), Lo.nap(Y)), sm: {Nat.add(sold, Nat.add(Lo.held(O), Lo.held(Q))) == sum : Nat},
  +g1: {Li.at_end(b, On.quick()) == e1 : Bool}, +g2: {Nat.is_lt(s0, 30n) == e2 : Bool}, +g3: {Nat.is_lt(s1, 30n) == e3 : Bool}) -> Vis(8n, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, s0, c0, y0, s1, c1, y1, O, Q, On.Bt{b, low, n}, C, Y, z0, z1, z3, ds, rest, sold):
  match e1 e2 e3:
    case False{} e2 e3:
      put_8(Li.stay(b, On.quick()), s0, s1, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, s0, c0, y0, s1, c1, y1, O, Q, C, Y, z0, z1, z3, ds, rest, sold, b, low, n, w, Sd.stays_8(tm, late, na, nb, t, Cu.Kt{s0, c0, k0, y0, p0, t0}, Cu.Kt{s1, c1, k1, y1, p1, t1}, z0, z1, z3, tail2(ds), rest, sold, O, Q, C, Y, b, low, n, so, g1), In.in_on(rs, On.quick(), most, okI, N, qs, Cs, Es, W, lag, Nat.add(s0, s1), Tu.tally(rest, Tu.Of{8n}), b, low, n, ees, mine, g1), w6, w7, i9, i10, cp, or, sm)
    case True{} True{} +e3:
      put_8(Li.pass(b, On.quick()), 1n+s0, s1, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, s0, c0, y0, s1, c1, y1, O, Q, C, Y, z0, z1, z3, ds, rest, sold, b, low, n, w, Sd.first_8(e3, tm, late, na, nb, t, Cu.Kt{s0, c0, k0, y0, p0, t0}, Cu.Kt{s1, c1, k1, y1, p1, t1}, z0, z1, z3, tail2(ds), rest, sold, O, Q, C, Y, b, low, n, so, g1, two_in(rs, most, okI, N, qs, Cs, Es, W, lag, Nat.add(s0, s1), 1n+Tu.tally(rest, Tu.Of{8n}), b, low, n, mine), g2, g3), In.in_pass(rs, On.quick(), most, okI, N, qs, Cs, Es, W, lag, Nat.add(s0, s1), Tu.tally(rest, Tu.Of{8n}), b, low, n, ees, mine, so, g1), w6, w7, i9, i10, in_a(s0, c0, y0, 1n+s0, c0, y0, s1, c1, y1, cp, up_s(s0, c0, y0, g2, M.fst(Three(s0, c0, y0), Three(s1, c1, y1), cp))), or, sm)
    case True{} False{} True{}:
      put_8(Li.pass(b, On.quick()), s0, 1n+s1, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, s0, c0, y0, s1, c1, y1, O, Q, C, Y, z0, z1, z3, ds, rest, sold, b, low, n, w, Sd.second_8(tm, late, na, nb, t, Cu.Kt{s0, c0, k0, y0, p0, t0}, Cu.Kt{s1, c1, k1, y1, p1, t1}, z0, z1, z3, tail2(ds), rest, sold, O, Q, C, Y, b, low, n, so, g1, two_in(rs, most, okI, N, qs, Cs, Es, W, lag, Nat.add(s0, s1), 1n+Tu.tally(rest, Tu.Of{8n}), b, low, n, mine), g2, g3), slid_b(Li.pass(b, On.quick()), rs, N, qs, Cs, Es, W, lag, s0, s1, Tu.tally(rest, Tu.Of{8n}), In.in_pass(rs, On.quick(), most, okI, N, qs, Cs, Es, W, lag, Nat.add(s0, s1), Tu.tally(rest, Tu.Of{8n}), b, low, n, ees, mine, so, g1)), w6, w7, i9, i10, in_z(s1, c1, y1, 1n+s1, c1, y1, s0, c0, y0, cp, up_s(s1, c1, y1, g3, M.snd(Three(s0, c0, y0), Three(s1, c1, y1), cp))), or, sm)
    case True{} False{} False{}:
      put_8(Li.stay(b, On.quick()), s0, s1, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, s0, c0, y0, s1, c1, y1, O, Q, C, Y, z0, z1, z3, ds, rest, sold, b, low, n, w, Sd.waits_8(tm, late, na, nb, t, Cu.Kt{s0, c0, k0, y0, p0, t0}, Cu.Kt{s1, c1, k1, y1, p1, t1}, z0, z1, z3, tail2(ds), rest, sold, O, Q, C, Y, b, low, n, so, g2, g3), Db.in_held(rs, On.quick(), most, okI, N, qs, Cs, Es, W, lag, Nat.add(s0, s1), Tu.tally(rest, Tu.Of{8n}), b, low, n, mine, full(s0, s1, g2, g3), top, ht, h5s, h4s), w6, w7, i9, i10, cp, or, sm)

def vis_8.b(b: Li.Pos, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +k0: Nat, +p0: U32, +t0: Nat, +k1: Nat, +p1: U32, +t1: Nat, +sum: Nat, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), most, True{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ta.pages_fine(ro, ro, On.quick(), 15n, True{})), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +ht: T.Le(lag, Nat.add(top, N)), +ees: T.Le(Es, Nat.mul(5n, qs)), +h5s: T.Le(Nat.mul(most, N), Nat.mul(5n, qs)), +h4s: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(65n, qs), Cs)), +eec: T.Le(Ec, Nat.mul(5n, qc)), +h5c: T.Le(Nat.mul(most, N), Nat.mul(5n, qc)), +h4c: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(65n, qc), Cc)), +eey: T.Le(Ey, Nat.mul(5n, qy)), +h5y: T.Le(Nat.mul(most, N), Nat.mul(5n, qy)), +h4y: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(65n, qy), Cy)), +s0: Nat, +c0: Nat, +y0: Nat, +s1: Nat, +c1: Nat, +y1: Nat, +O: On.Bt, +Q: On.Bt, +C: On.Bt, +Y: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +low: U32, +n: Nat, +w: {Nat.is_eq(n, 60n) == False{} : Bool}, inv: Inv(St{s0, c0, y0, s1, c1, y1, O, Q, On.Bt{b, low, n}, C, Y, z0, z1, z3, ds, Con{8n, rest}, sold}, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum)) -> Vis(8n, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, s0, c0, y0, s1, c1, y1, O, Q, On.Bt{b, low, n}, C, Y, z0, z1, z3, ds, rest, sold):
  match b:
    case Li.P0{}:
      (w6, r0) = inv
      (w7, r1) = r0
      (+mine, r2) = r1
      (i9, r3) = r2
      (i10, r4) = r3
      (cp, r5) = r4
      (or, sm) = r5
      +l = {Lo.lt_of(n, in_dry(rs, N, qs, Cs, Es, W, lag, Nat.add(s0, s1), 1n+Tu.tally(rest, Tu.Of{8n}), low, n, mine), w) : {Nat.is_lt(n, 60n) == True{} : Bool}}
      dry_8(Nat.is_eq(1n+n, 60n), tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, okI, iI, jI, okO, iO, jO, ht, ees, h5s, h4s, eec, h5c, h4c, eey, h5y, h4y, s0, c0, y0, s1, c1, y1, O, Q, C, Y, z0, z1, z3, ds, rest, sold, low, n, {==}, l, w, (w6, (w7, (mine, (i9, (i10, (cp, (or, sm))))))))
    case Li.P1{+h0}:
      (w6, r0) = inv
      (w7, r1) = r0
      (i8, r2) = r1
      (i9, r3) = r2
      (i10, r4) = r3
      (cp, r5) = r4
      (or, sm) = r5
      wet_8(Li.at_end(Li.P1{h0}, On.quick()), Nat.is_lt(s0, 30n), Nat.is_lt(s1, 30n), tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, okI, iI, jI, okO, iO, jO, ht, ees, h5s, h4s, eec, h5c, h4c, eey, h5y, h4y, s0, c0, y0, s1, c1, y1, O, Q, C, Y, z0, z1, z3, ds, rest, sold, Li.P1{h0}, low, n, {==}, w, i8, w6, w7, i9, i10, cp, or, sm, {==}, {==}, {==})
    case Li.P2{+h0, +h1}:
      (w6, r0) = inv
      (w7, r1) = r0
      (i8, r2) = r1
      (i9, r3) = r2
      (i10, r4) = r3
      (cp, r5) = r4
      (or, sm) = r5
      wet_8(Li.at_end(Li.P2{h0, h1}, On.quick()), Nat.is_lt(s0, 30n), Nat.is_lt(s1, 30n), tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, okI, iI, jI, okO, iO, jO, ht, ees, h5s, h4s, eec, h5c, h4c, eey, h5y, h4y, s0, c0, y0, s1, c1, y1, O, Q, C, Y, z0, z1, z3, ds, rest, sold, Li.P2{h0, h1}, low, n, {==}, w, i8, w6, w7, i9, i10, cp, or, sm, {==}, {==}, {==})
    case Li.P3{+h0, +h1, +h2}:
      (w6, r0) = inv
      (w7, r1) = r0
      (i8, r2) = r1
      (i9, r3) = r2
      (i10, r4) = r3
      (cp, r5) = r4
      (or, sm) = r5
      wet_8(Li.at_end(Li.P3{h0, h1, h2}, On.quick()), Nat.is_lt(s0, 30n), Nat.is_lt(s1, 30n), tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, okI, iI, jI, okO, iO, jO, ht, ees, h5s, h4s, eec, h5c, h4c, eey, h5y, h4y, s0, c0, y0, s1, c1, y1, O, Q, C, Y, z0, z1, z3, ds, rest, sold, Li.P3{h0, h1, h2}, low, n, {==}, w, i8, w6, w7, i9, i10, cp, or, sm, {==}, {==}, {==})

def awake_8(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +k0: Nat, +p0: U32, +t0: Nat, +k1: Nat, +p1: U32, +t1: Nat, +sum: Nat, +s0: Nat, +c0: Nat, +y0: Nat, +s1: Nat, +c1: Nat, +y1: Nat, +O: On.Bt, +Q: On.Bt, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +n: Nat, +e: {Lo.nap(S) == n : Nat}, inv: Inv(St{s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, z0, z1, z3, ds, Con{8n, rest}, sold}, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum)) -> {Nat.is_eq(n, 60n) == False{} : Bool}:
  (w6, r0) = inv
  (w7, r1) = r0
  (i8, r2) = r1
  (i9, r3) = r2
  (i10, r4) = r3
  (cp, r5) = r4
  (or, sm) = r5
  %e : {Nat.is_eq(_, 60n) == False{} : Bool}
  Or.own_8(ds, rest, Lo.nap(O), Lo.nap(Q), Lo.nap(S), Lo.nap(C), Lo.nap(Y), or)

def vis_8(S: On.Bt, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +k0: Nat, +p0: U32, +t0: Nat, +k1: Nat, +p1: U32, +t1: Nat, +sum: Nat, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), most, True{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ta.pages_fine(ro, ro, On.quick(), 15n, True{})), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +ht: T.Le(lag, Nat.add(top, N)), +ees: T.Le(Es, Nat.mul(5n, qs)), +h5s: T.Le(Nat.mul(most, N), Nat.mul(5n, qs)), +h4s: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(65n, qs), Cs)), +eec: T.Le(Ec, Nat.mul(5n, qc)), +h5c: T.Le(Nat.mul(most, N), Nat.mul(5n, qc)), +h4c: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(65n, qc), Cc)), +eey: T.Le(Ey, Nat.mul(5n, qy)), +h5y: T.Le(Nat.mul(most, N), Nat.mul(5n, qy)), +h4y: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(65n, qy), Cy)), +s0: Nat, +c0: Nat, +y0: Nat, +s1: Nat, +c1: Nat, +y1: Nat, +O: On.Bt, +Q: On.Bt, +C: On.Bt, +Y: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +inv: Inv(St{s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, z0, z1, z3, ds, Con{8n, rest}, sold}, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum)) -> Vis(8n, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, z0, z1, z3, ds, rest, sold):
  match S:
    case On.Bt{+b, +low, +n}:
      vis_8.b(b, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, okI, iI, jI, okO, iO, jO, ht, ees, h5s, h4s, eec, h5c, h4c, eey, h5y, h4y, s0, c0, y0, s1, c1, y1, O, Q, C, Y, z0, z1, z3, ds, rest, sold, low, n, awake_8(tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, s0, c0, y0, s1, c1, y1, O, Q, On.Bt{b, low, n}, C, Y, z0, z1, z3, ds, rest, sold, n, {==}, inv), inv)

def dry_9(e: Bool, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +k0: Nat, +p0: U32, +t0: Nat, +k1: Nat, +p1: U32, +t1: Nat, +sum: Nat, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), most, True{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ta.pages_fine(ro, ro, On.quick(), 15n, True{})), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +ht: T.Le(lag, Nat.add(top, N)), +ees: T.Le(Es, Nat.mul(5n, qs)), +h5s: T.Le(Nat.mul(most, N), Nat.mul(5n, qs)), +h4s: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(65n, qs), Cs)), +eec: T.Le(Ec, Nat.mul(5n, qc)), +h5c: T.Le(Nat.mul(most, N), Nat.mul(5n, qc)), +h4c: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(65n, qc), Cc)), +eey: T.Le(Ey, Nat.mul(5n, qy)), +h5y: T.Le(Nat.mul(most, N), Nat.mul(5n, qy)), +h4y: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(65n, qy), Cy)), +s0: Nat, +c0: Nat, +y0: Nat, +s1: Nat, +c1: Nat, +y1: Nat, +O: On.Bt, +Q: On.Bt, +S: On.Bt, +Y: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +low: U32, +n: Nat, +g: {Nat.is_eq(1n+n, 60n) == e : Bool}, +l: {Nat.is_lt(n, 60n) == True{} : Bool}, +w: {Nat.is_eq(n, 60n) == False{} : Bool}, inv: Inv(St{s0, c0, y0, s1, c1, y1, O, Q, S, On.Bt{Li.P0{}, low, n}, Y, z0, z1, z3, ds, Con{9n, rest}, sold}, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum)) -> Vis(9n, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, s0, c0, y0, s1, c1, y1, O, Q, S, On.Bt{Li.P0{}, low, n}, Y, z0, z1, z3, ds, rest, sold):
  match e:
    case False{}:
      (w6, r0) = inv
      (w7, r1) = r0
      (i8, r2) = r1
      (i9, r3) = r2
      (i10, r4) = r3
      (cp, r5) = r4
      (or, sm) = r5
      (St{s0, c0, y0, s1, c1, y1, O, Q, S, On.Bt{Li.P0{}, M.one(), 1n+n}, Y, z0, z1, z3, 9n <> ds, rest, sold}, (Sd.idle_9(tm, late, na, nb, t, Cu.Kt{s0, c0, k0, y0, p0, t0}, Cu.Kt{s1, c1, k1, y1, p1, t1}, z0, z1, z3, tail2(ds), rest, sold, O, Q, S, Y, low, n, l, g), ((w6, (w7, (i8, (In.in_nap(rs, N, qc, Cc, Ec, W, lag, Nat.add(c0, c1), Tu.tally(rest, Tu.Of{9n}), low, n, 1n+n, eec, i9, iI, jI, Lo.lt_le(n, 60n, l)), (i10, (cp, (Or.ord_same(9n <> ds, rest, Lo.nap(O), Lo.nap(Q), Lo.nap(S), n, Lo.nap(Y), Lo.nap(O), Lo.nap(Q), Lo.nap(S), 1n+n, Lo.nap(Y), {==}, {==}, {==}, Lo.off_two(Nat.is_eq(n, 60n), Nat.is_eq(1n+n, 60n), w, g), {==}, Or.ord_go(9n, ds, rest, Lo.nap(O), Lo.nap(Q), Lo.nap(S), n, Lo.nap(Y), or)), sm))))))), {==})))
    case True{}:
      (w6, r0) = inv
      (w7, r1) = r0
      (i8, r2) = r1
      (i9, r3) = r2
      (i10, r4) = r3
      (cp, r5) = r4
      (or, sm) = r5
      (St{s0, c0, y0, s1, c1, y1, O, Q, S, On.Bt{Li.P0{}, M.one(), 1n+n}, Y, z0, z1, z3, ds, M.swap(rest), sold}, (Sd.sleep_9(tm, late, na, nb, t, Cu.Kt{s0, c0, k0, y0, p0, t0}, Cu.Kt{s1, c1, k1, y1, p1, t1}, z0, z1, z3, tail2(ds), rest, sold, O, Q, S, Y, low, n, l, g), ((way_swap(6n, rest, O, ro, R0, w6), (way_swap(7n, rest, Q, ro, R1, w7), (in_swap(8n, rest, S, rs, N, qs, Cs, Es, W, lag, Nat.add(s0, s1), i8), (in_swap(9n, rest, On.Bt{Li.P0{}, M.one(), 1n+n}, rs, N, qc, Cc, Ec, W, lag, Nat.add(c0, c1), In.in_nap(rs, N, qc, Cc, Ec, W, lag, Nat.add(c0, c1), Tu.tally(rest, Tu.Of{9n}), low, n, 1n+n, eec, i9, iI, jI, Lo.lt_le(n, 60n, l))), (in_swap(10n, rest, Y, rs, N, qy, Cy, Ey, W, lag, Nat.add(y0, y1), i10), (cp, (Or.ord_nap_9(ds, rest, Lo.nap(O), Lo.nap(Q), Lo.nap(S), n, Lo.nap(Y), 1n+n, g, w, or), sm))))))), Tu.tally_swap(rest, Tu.Each{}))))

def put_9(+v: Li.Slid, +a2: Nat, +b2: Nat, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +k0: Nat, +p0: U32, +t0: Nat, +k1: Nat, +p1: U32, +t1: Nat, +sum: Nat, +s0: Nat, +c0: Nat, +y0: Nat, +s1: Nat, +c1: Nat, +y1: Nat, +O: On.Bt, +Q: On.Bt, +S: On.Bt, +Y: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +w: {Nat.is_eq(n, 60n) == False{} : Bool},
  +e: {Sd.visit(tm, late, na, nb, t, 9n, D.work(Cu.Kt{s0, c0, k0, y0, p0, t0}, Cu.Kt{s1, c1, k1, y1, p1, t1}, O, Q, S, On.Bt{b, low, n}, Y, z0, z1, z3, tail2(ds), rest, sold)) == D.work(Cu.Kt{s0, a2, k0, y0, p0, t0}, Cu.Kt{s1, b2, k1, y1, p1, t1}, O, Q, S, Se.bt(v), Y, z0, z1, z3, 9n <> tail2(ds), rest, sold) : G.Work}, new: In.In_s(v, rs, N, qc, Cc, Ec, W, lag, Nat.add(a2, b2), Tu.tally(rest, Tu.Of{9n})), w6: Way(O, ro, R0, Tu.tally(rest, Tu.Of{6n})), w7: Way(Q, ro, R1, Tu.tally(rest, Tu.Of{7n})), i8: Be.In_b(S, rs, N, qs, Cs, Es, W, lag, Nat.add(s0, s1), Tu.tally(rest, Tu.Of{8n})), i10: Be.In_b(Y, rs, N, qy, Cy, Ey, W, lag, Nat.add(y0, y1), Tu.tally(rest, Tu.Of{10n})), cp: M.Both(Three(s0, a2, y0), Three(s1, b2, y1)), or: Or.Ord(ds, Con{9n, rest}, Lo.nap(O), Lo.nap(Q), Lo.nap(S), n, Lo.nap(Y)), sm: {Nat.add(sold, Nat.add(Lo.held(O), Lo.held(Q))) == sum : Nat}) -> Vis(9n, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, s0, c0, y0, s1, c1, y1, O, Q, S, On.Bt{b, low, n}, Y, z0, z1, z3, ds, rest, sold):
  (St{s0, a2, y0, s1, b2, y1, O, Q, S, Se.bt(v), Y, z0, z1, z3, 9n <> ds, rest, sold}, (e, ((w6, (w7, (i8, (slid_in(v, rs, N, qc, Cc, Ec, W, lag, Nat.add(a2, b2), Tu.tally(rest, Tu.Of{9n}), new), (i10, (cp, (Or.ord_same(9n <> ds, rest, Lo.nap(O), Lo.nap(Q), Lo.nap(S), n, Lo.nap(Y), Lo.nap(O), Lo.nap(Q), Lo.nap(S), Lo.nap(Se.bt(v)), Lo.nap(Y), {==}, {==}, {==}, Lo.awake_slid(v, n, w), {==}, Or.ord_go(9n, ds, rest, Lo.nap(O), Lo.nap(Q), Lo.nap(S), n, Lo.nap(Y), or)), sm))))))), {==})))

def wet_9(e1: Bool, e2: Bool, e3: Bool, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +k0: Nat, +p0: U32, +t0: Nat, +k1: Nat, +p1: U32, +t1: Nat, +sum: Nat, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), most, True{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ta.pages_fine(ro, ro, On.quick(), 15n, True{})), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +ht: T.Le(lag, Nat.add(top, N)), +ees: T.Le(Es, Nat.mul(5n, qs)), +h5s: T.Le(Nat.mul(most, N), Nat.mul(5n, qs)), +h4s: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(65n, qs), Cs)), +eec: T.Le(Ec, Nat.mul(5n, qc)), +h5c: T.Le(Nat.mul(most, N), Nat.mul(5n, qc)), +h4c: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(65n, qc), Cc)), +eey: T.Le(Ey, Nat.mul(5n, qy)), +h5y: T.Le(Nat.mul(most, N), Nat.mul(5n, qy)), +h4y: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(65n, qy), Cy)), +s0: Nat, +c0: Nat, +y0: Nat, +s1: Nat, +c1: Nat, +y1: Nat, +O: On.Bt, +Q: On.Bt, +S: On.Bt, +Y: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +so: M.Yes(Li.some(b)), +w: {Nat.is_eq(n, 60n) == False{} : Bool}, +mine: In.In(rs, N, qc, Cc, Ec, W, lag, Nat.add(c0, c1), 1n+Tu.tally(rest, Tu.Of{9n}), b, low, n), w6: Way(O, ro, R0, Tu.tally(rest, Tu.Of{6n})), w7: Way(Q, ro, R1, Tu.tally(rest, Tu.Of{7n})), i8: Be.In_b(S, rs, N, qs, Cs, Es, W, lag, Nat.add(s0, s1), Tu.tally(rest, Tu.Of{8n})), i10: Be.In_b(Y, rs, N, qy, Cy, Ey, W, lag, Nat.add(y0, y1), Tu.tally(rest, Tu.Of{10n})), +cp: M.Both(Three(s0, c0, y0), Three(s1, c1, y1)), or: Or.Ord(ds, Con{9n, rest}, Lo.nap(O), Lo.nap(Q), Lo.nap(S), n, Lo.nap(Y)), sm: {Nat.add(sold, Nat.add(Lo.held(O), Lo.held(Q))) == sum : Nat},
  +g1: {Li.at_end(b, On.quick()) == e1 : Bool}, +g2: {Nat.is_lt(c1, 30n) == e2 : Bool}, +g3: {Nat.is_lt(c0, 30n) == e3 : Bool}) -> Vis(9n, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, s0, c0, y0, s1, c1, y1, O, Q, S, On.Bt{b, low, n}, Y, z0, z1, z3, ds, rest, sold):
  match e1 e2 e3:
    case False{} e2 e3:
      put_9(Li.stay(b, On.quick()), c0, c1, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, s0, c0, y0, s1, c1, y1, O, Q, S, Y, z0, z1, z3, ds, rest, sold, b, low, n, w, Sd.stays_9(tm, late, na, nb, t, Cu.Kt{s0, c0, k0, y0, p0, t0}, Cu.Kt{s1, c1, k1, y1, p1, t1}, z0, z1, z3, tail2(ds), rest, sold, O, Q, S, Y, b, low, n, so, g1), In.in_on(rs, On.quick(), most, okI, N, qc, Cc, Ec, W, lag, Nat.add(c0, c1), Tu.tally(rest, Tu.Of{9n}), b, low, n, eec, mine, g1), w6, w7, i8, i10, cp, or, sm)
    case True{} True{} +e3:
      put_9(Li.pass(b, On.quick()), c0, 1n+c1, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, s0, c0, y0, s1, c1, y1, O, Q, S, Y, z0, z1, z3, ds, rest, sold, b, low, n, w, Sd.first_9(e3, tm, late, na, nb, t, Cu.Kt{s0, c0, k0, y0, p0, t0}, Cu.Kt{s1, c1, k1, y1, p1, t1}, z0, z1, z3, tail2(ds), rest, sold, O, Q, S, Y, b, low, n, so, g1, two_in(rs, most, okI, N, qc, Cc, Ec, W, lag, Nat.add(c0, c1), 1n+Tu.tally(rest, Tu.Of{9n}), b, low, n, mine), g2, g3), slid_b(Li.pass(b, On.quick()), rs, N, qc, Cc, Ec, W, lag, c0, c1, Tu.tally(rest, Tu.Of{9n}), In.in_pass(rs, On.quick(), most, okI, N, qc, Cc, Ec, W, lag, Nat.add(c0, c1), Tu.tally(rest, Tu.Of{9n}), b, low, n, eec, mine, so, g1)), w6, w7, i8, i10, in_z(s1, c1, y1, s1, 1n+c1, y1, s0, c0, y0, cp, up_c(s1, c1, y1, g2, M.snd(Three(s0, c0, y0), Three(s1, c1, y1), cp))), or, sm)
    case True{} False{} True{}:
      put_9(Li.pass(b, On.quick()), 1n+c0, c1, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, s0, c0, y0, s1, c1, y1, O, Q, S, Y, z0, z1, z3, ds, rest, sold, b, low, n, w, Sd.second_9(tm, late, na, nb, t, Cu.Kt{s0, c0, k0, y0, p0, t0}, Cu.Kt{s1, c1, k1, y1, p1, t1}, z0, z1, z3, tail2(ds), rest, sold, O, Q, S, Y, b, low, n, so, g1, two_in(rs, most, okI, N, qc, Cc, Ec, W, lag, Nat.add(c0, c1), 1n+Tu.tally(rest, Tu.Of{9n}), b, low, n, mine), g2, g3), In.in_pass(rs, On.quick(), most, okI, N, qc, Cc, Ec, W, lag, Nat.add(c0, c1), Tu.tally(rest, Tu.Of{9n}), b, low, n, eec, mine, so, g1), w6, w7, i8, i10, in_a(s0, c0, y0, s0, 1n+c0, y0, s1, c1, y1, cp, up_c(s0, c0, y0, g3, M.fst(Three(s0, c0, y0), Three(s1, c1, y1), cp))), or, sm)
    case True{} False{} False{}:
      put_9(Li.stay(b, On.quick()), c0, c1, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, s0, c0, y0, s1, c1, y1, O, Q, S, Y, z0, z1, z3, ds, rest, sold, b, low, n, w, Sd.waits_9(tm, late, na, nb, t, Cu.Kt{s0, c0, k0, y0, p0, t0}, Cu.Kt{s1, c1, k1, y1, p1, t1}, z0, z1, z3, tail2(ds), rest, sold, O, Q, S, Y, b, low, n, so, g2, g3), Db.in_held(rs, On.quick(), most, okI, N, qc, Cc, Ec, W, lag, Nat.add(c0, c1), Tu.tally(rest, Tu.Of{9n}), b, low, n, mine, full(c0, c1, g3, g2), top, ht, h5c, h4c), w6, w7, i8, i10, cp, or, sm)

def vis_9.b(b: Li.Pos, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +k0: Nat, +p0: U32, +t0: Nat, +k1: Nat, +p1: U32, +t1: Nat, +sum: Nat, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), most, True{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ta.pages_fine(ro, ro, On.quick(), 15n, True{})), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +ht: T.Le(lag, Nat.add(top, N)), +ees: T.Le(Es, Nat.mul(5n, qs)), +h5s: T.Le(Nat.mul(most, N), Nat.mul(5n, qs)), +h4s: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(65n, qs), Cs)), +eec: T.Le(Ec, Nat.mul(5n, qc)), +h5c: T.Le(Nat.mul(most, N), Nat.mul(5n, qc)), +h4c: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(65n, qc), Cc)), +eey: T.Le(Ey, Nat.mul(5n, qy)), +h5y: T.Le(Nat.mul(most, N), Nat.mul(5n, qy)), +h4y: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(65n, qy), Cy)), +s0: Nat, +c0: Nat, +y0: Nat, +s1: Nat, +c1: Nat, +y1: Nat, +O: On.Bt, +Q: On.Bt, +S: On.Bt, +Y: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +low: U32, +n: Nat, +w: {Nat.is_eq(n, 60n) == False{} : Bool}, inv: Inv(St{s0, c0, y0, s1, c1, y1, O, Q, S, On.Bt{b, low, n}, Y, z0, z1, z3, ds, Con{9n, rest}, sold}, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum)) -> Vis(9n, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, s0, c0, y0, s1, c1, y1, O, Q, S, On.Bt{b, low, n}, Y, z0, z1, z3, ds, rest, sold):
  match b:
    case Li.P0{}:
      (w6, r0) = inv
      (w7, r1) = r0
      (i8, r2) = r1
      (+mine, r3) = r2
      (i10, r4) = r3
      (cp, r5) = r4
      (or, sm) = r5
      +l = {Lo.lt_of(n, in_dry(rs, N, qc, Cc, Ec, W, lag, Nat.add(c0, c1), 1n+Tu.tally(rest, Tu.Of{9n}), low, n, mine), w) : {Nat.is_lt(n, 60n) == True{} : Bool}}
      dry_9(Nat.is_eq(1n+n, 60n), tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, okI, iI, jI, okO, iO, jO, ht, ees, h5s, h4s, eec, h5c, h4c, eey, h5y, h4y, s0, c0, y0, s1, c1, y1, O, Q, S, Y, z0, z1, z3, ds, rest, sold, low, n, {==}, l, w, (w6, (w7, (i8, (mine, (i10, (cp, (or, sm))))))))
    case Li.P1{+h0}:
      (w6, r0) = inv
      (w7, r1) = r0
      (i8, r2) = r1
      (i9, r3) = r2
      (i10, r4) = r3
      (cp, r5) = r4
      (or, sm) = r5
      wet_9(Li.at_end(Li.P1{h0}, On.quick()), Nat.is_lt(c1, 30n), Nat.is_lt(c0, 30n), tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, okI, iI, jI, okO, iO, jO, ht, ees, h5s, h4s, eec, h5c, h4c, eey, h5y, h4y, s0, c0, y0, s1, c1, y1, O, Q, S, Y, z0, z1, z3, ds, rest, sold, Li.P1{h0}, low, n, {==}, w, i9, w6, w7, i8, i10, cp, or, sm, {==}, {==}, {==})
    case Li.P2{+h0, +h1}:
      (w6, r0) = inv
      (w7, r1) = r0
      (i8, r2) = r1
      (i9, r3) = r2
      (i10, r4) = r3
      (cp, r5) = r4
      (or, sm) = r5
      wet_9(Li.at_end(Li.P2{h0, h1}, On.quick()), Nat.is_lt(c1, 30n), Nat.is_lt(c0, 30n), tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, okI, iI, jI, okO, iO, jO, ht, ees, h5s, h4s, eec, h5c, h4c, eey, h5y, h4y, s0, c0, y0, s1, c1, y1, O, Q, S, Y, z0, z1, z3, ds, rest, sold, Li.P2{h0, h1}, low, n, {==}, w, i9, w6, w7, i8, i10, cp, or, sm, {==}, {==}, {==})
    case Li.P3{+h0, +h1, +h2}:
      (w6, r0) = inv
      (w7, r1) = r0
      (i8, r2) = r1
      (i9, r3) = r2
      (i10, r4) = r3
      (cp, r5) = r4
      (or, sm) = r5
      wet_9(Li.at_end(Li.P3{h0, h1, h2}, On.quick()), Nat.is_lt(c1, 30n), Nat.is_lt(c0, 30n), tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, okI, iI, jI, okO, iO, jO, ht, ees, h5s, h4s, eec, h5c, h4c, eey, h5y, h4y, s0, c0, y0, s1, c1, y1, O, Q, S, Y, z0, z1, z3, ds, rest, sold, Li.P3{h0, h1, h2}, low, n, {==}, w, i9, w6, w7, i8, i10, cp, or, sm, {==}, {==}, {==})

def awake_9(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +k0: Nat, +p0: U32, +t0: Nat, +k1: Nat, +p1: U32, +t1: Nat, +sum: Nat, +s0: Nat, +c0: Nat, +y0: Nat, +s1: Nat, +c1: Nat, +y1: Nat, +O: On.Bt, +Q: On.Bt, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +n: Nat, +e: {Lo.nap(C) == n : Nat}, inv: Inv(St{s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, z0, z1, z3, ds, Con{9n, rest}, sold}, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum)) -> {Nat.is_eq(n, 60n) == False{} : Bool}:
  (w6, r0) = inv
  (w7, r1) = r0
  (i8, r2) = r1
  (i9, r3) = r2
  (i10, r4) = r3
  (cp, r5) = r4
  (or, sm) = r5
  %e : {Nat.is_eq(_, 60n) == False{} : Bool}
  Or.own_9(ds, rest, Lo.nap(O), Lo.nap(Q), Lo.nap(S), Lo.nap(C), Lo.nap(Y), or)

def vis_9(C: On.Bt, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +k0: Nat, +p0: U32, +t0: Nat, +k1: Nat, +p1: U32, +t1: Nat, +sum: Nat, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), most, True{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ta.pages_fine(ro, ro, On.quick(), 15n, True{})), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +ht: T.Le(lag, Nat.add(top, N)), +ees: T.Le(Es, Nat.mul(5n, qs)), +h5s: T.Le(Nat.mul(most, N), Nat.mul(5n, qs)), +h4s: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(65n, qs), Cs)), +eec: T.Le(Ec, Nat.mul(5n, qc)), +h5c: T.Le(Nat.mul(most, N), Nat.mul(5n, qc)), +h4c: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(65n, qc), Cc)), +eey: T.Le(Ey, Nat.mul(5n, qy)), +h5y: T.Le(Nat.mul(most, N), Nat.mul(5n, qy)), +h4y: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(65n, qy), Cy)), +s0: Nat, +c0: Nat, +y0: Nat, +s1: Nat, +c1: Nat, +y1: Nat, +O: On.Bt, +Q: On.Bt, +S: On.Bt, +Y: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +inv: Inv(St{s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, z0, z1, z3, ds, Con{9n, rest}, sold}, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum)) -> Vis(9n, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, z0, z1, z3, ds, rest, sold):
  match C:
    case On.Bt{+b, +low, +n}:
      vis_9.b(b, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, okI, iI, jI, okO, iO, jO, ht, ees, h5s, h4s, eec, h5c, h4c, eey, h5y, h4y, s0, c0, y0, s1, c1, y1, O, Q, S, Y, z0, z1, z3, ds, rest, sold, low, n, awake_9(tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, s0, c0, y0, s1, c1, y1, O, Q, S, On.Bt{b, low, n}, Y, z0, z1, z3, ds, rest, sold, n, {==}, inv), inv)

def dry_10(e: Bool, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +k0: Nat, +p0: U32, +t0: Nat, +k1: Nat, +p1: U32, +t1: Nat, +sum: Nat, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), most, True{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ta.pages_fine(ro, ro, On.quick(), 15n, True{})), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +ht: T.Le(lag, Nat.add(top, N)), +ees: T.Le(Es, Nat.mul(5n, qs)), +h5s: T.Le(Nat.mul(most, N), Nat.mul(5n, qs)), +h4s: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(65n, qs), Cs)), +eec: T.Le(Ec, Nat.mul(5n, qc)), +h5c: T.Le(Nat.mul(most, N), Nat.mul(5n, qc)), +h4c: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(65n, qc), Cc)), +eey: T.Le(Ey, Nat.mul(5n, qy)), +h5y: T.Le(Nat.mul(most, N), Nat.mul(5n, qy)), +h4y: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(65n, qy), Cy)), +s0: Nat, +c0: Nat, +y0: Nat, +s1: Nat, +c1: Nat, +y1: Nat, +O: On.Bt, +Q: On.Bt, +S: On.Bt, +C: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +low: U32, +n: Nat, +g: {Nat.is_eq(1n+n, 60n) == e : Bool}, +l: {Nat.is_lt(n, 60n) == True{} : Bool}, +w: {Nat.is_eq(n, 60n) == False{} : Bool}, inv: Inv(St{s0, c0, y0, s1, c1, y1, O, Q, S, C, On.Bt{Li.P0{}, low, n}, z0, z1, z3, ds, Con{10n, rest}, sold}, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum)) -> Vis(10n, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, s0, c0, y0, s1, c1, y1, O, Q, S, C, On.Bt{Li.P0{}, low, n}, z0, z1, z3, ds, rest, sold):
  match e:
    case False{}:
      (w6, r0) = inv
      (w7, r1) = r0
      (i8, r2) = r1
      (i9, r3) = r2
      (i10, r4) = r3
      (cp, r5) = r4
      (or, sm) = r5
      (St{s0, c0, y0, s1, c1, y1, O, Q, S, C, On.Bt{Li.P0{}, M.one(), 1n+n}, z0, z1, z3, 10n <> ds, rest, sold}, (Sd.idle_10(tm, late, na, nb, t, Cu.Kt{s0, c0, k0, y0, p0, t0}, Cu.Kt{s1, c1, k1, y1, p1, t1}, z0, z1, z3, tail2(ds), rest, sold, O, Q, S, C, low, n, l, g), ((w6, (w7, (i8, (i9, (In.in_nap(rs, N, qy, Cy, Ey, W, lag, Nat.add(y0, y1), Tu.tally(rest, Tu.Of{10n}), low, n, 1n+n, eey, i10, iI, jI, Lo.lt_le(n, 60n, l)), (cp, (Or.ord_same(10n <> ds, rest, Lo.nap(O), Lo.nap(Q), Lo.nap(S), Lo.nap(C), n, Lo.nap(O), Lo.nap(Q), Lo.nap(S), Lo.nap(C), 1n+n, {==}, {==}, {==}, {==}, Lo.off_two(Nat.is_eq(n, 60n), Nat.is_eq(1n+n, 60n), w, g), Or.ord_go(10n, ds, rest, Lo.nap(O), Lo.nap(Q), Lo.nap(S), Lo.nap(C), n, or)), sm))))))), {==})))
    case True{}:
      (w6, r0) = inv
      (w7, r1) = r0
      (i8, r2) = r1
      (i9, r3) = r2
      (i10, r4) = r3
      (cp, r5) = r4
      (or, sm) = r5
      (St{s0, c0, y0, s1, c1, y1, O, Q, S, C, On.Bt{Li.P0{}, M.one(), 1n+n}, z0, z1, z3, ds, M.swap(rest), sold}, (Sd.sleep_10(tm, late, na, nb, t, Cu.Kt{s0, c0, k0, y0, p0, t0}, Cu.Kt{s1, c1, k1, y1, p1, t1}, z0, z1, z3, tail2(ds), rest, sold, O, Q, S, C, low, n, l, g), ((way_swap(6n, rest, O, ro, R0, w6), (way_swap(7n, rest, Q, ro, R1, w7), (in_swap(8n, rest, S, rs, N, qs, Cs, Es, W, lag, Nat.add(s0, s1), i8), (in_swap(9n, rest, C, rs, N, qc, Cc, Ec, W, lag, Nat.add(c0, c1), i9), (in_swap(10n, rest, On.Bt{Li.P0{}, M.one(), 1n+n}, rs, N, qy, Cy, Ey, W, lag, Nat.add(y0, y1), In.in_nap(rs, N, qy, Cy, Ey, W, lag, Nat.add(y0, y1), Tu.tally(rest, Tu.Of{10n}), low, n, 1n+n, eey, i10, iI, jI, Lo.lt_le(n, 60n, l))), (cp, (Or.ord_nap_10(ds, rest, Lo.nap(O), Lo.nap(Q), Lo.nap(S), Lo.nap(C), n, 1n+n, g, w, or), sm))))))), Tu.tally_swap(rest, Tu.Each{}))))

def put_10(+v: Li.Slid, +a2: Nat, +b2: Nat, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +k0: Nat, +p0: U32, +t0: Nat, +k1: Nat, +p1: U32, +t1: Nat, +sum: Nat, +s0: Nat, +c0: Nat, +y0: Nat, +s1: Nat, +c1: Nat, +y1: Nat, +O: On.Bt, +Q: On.Bt, +S: On.Bt, +C: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +w: {Nat.is_eq(n, 60n) == False{} : Bool},
  +e: {Sd.visit(tm, late, na, nb, t, 10n, D.work(Cu.Kt{s0, c0, k0, y0, p0, t0}, Cu.Kt{s1, c1, k1, y1, p1, t1}, O, Q, S, C, On.Bt{b, low, n}, z0, z1, z3, tail2(ds), rest, sold)) == D.work(Cu.Kt{s0, c0, k0, a2, p0, t0}, Cu.Kt{s1, c1, k1, b2, p1, t1}, O, Q, S, C, Se.bt(v), z0, z1, z3, 10n <> tail2(ds), rest, sold) : G.Work}, new: In.In_s(v, rs, N, qy, Cy, Ey, W, lag, Nat.add(a2, b2), Tu.tally(rest, Tu.Of{10n})), w6: Way(O, ro, R0, Tu.tally(rest, Tu.Of{6n})), w7: Way(Q, ro, R1, Tu.tally(rest, Tu.Of{7n})), i8: Be.In_b(S, rs, N, qs, Cs, Es, W, lag, Nat.add(s0, s1), Tu.tally(rest, Tu.Of{8n})), i9: Be.In_b(C, rs, N, qc, Cc, Ec, W, lag, Nat.add(c0, c1), Tu.tally(rest, Tu.Of{9n})), cp: M.Both(Three(s0, c0, a2), Three(s1, c1, b2)), or: Or.Ord(ds, Con{10n, rest}, Lo.nap(O), Lo.nap(Q), Lo.nap(S), Lo.nap(C), n), sm: {Nat.add(sold, Nat.add(Lo.held(O), Lo.held(Q))) == sum : Nat}) -> Vis(10n, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, s0, c0, y0, s1, c1, y1, O, Q, S, C, On.Bt{b, low, n}, z0, z1, z3, ds, rest, sold):
  (St{s0, c0, a2, s1, c1, b2, O, Q, S, C, Se.bt(v), z0, z1, z3, 10n <> ds, rest, sold}, (e, ((w6, (w7, (i8, (i9, (slid_in(v, rs, N, qy, Cy, Ey, W, lag, Nat.add(a2, b2), Tu.tally(rest, Tu.Of{10n}), new), (cp, (Or.ord_same(10n <> ds, rest, Lo.nap(O), Lo.nap(Q), Lo.nap(S), Lo.nap(C), n, Lo.nap(O), Lo.nap(Q), Lo.nap(S), Lo.nap(C), Lo.nap(Se.bt(v)), {==}, {==}, {==}, {==}, Lo.awake_slid(v, n, w), Or.ord_go(10n, ds, rest, Lo.nap(O), Lo.nap(Q), Lo.nap(S), Lo.nap(C), n, or)), sm))))))), {==})))

def wet_10(e1: Bool, e2: Bool, e3: Bool, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +k0: Nat, +p0: U32, +t0: Nat, +k1: Nat, +p1: U32, +t1: Nat, +sum: Nat, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), most, True{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ta.pages_fine(ro, ro, On.quick(), 15n, True{})), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +ht: T.Le(lag, Nat.add(top, N)), +ees: T.Le(Es, Nat.mul(5n, qs)), +h5s: T.Le(Nat.mul(most, N), Nat.mul(5n, qs)), +h4s: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(65n, qs), Cs)), +eec: T.Le(Ec, Nat.mul(5n, qc)), +h5c: T.Le(Nat.mul(most, N), Nat.mul(5n, qc)), +h4c: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(65n, qc), Cc)), +eey: T.Le(Ey, Nat.mul(5n, qy)), +h5y: T.Le(Nat.mul(most, N), Nat.mul(5n, qy)), +h4y: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(65n, qy), Cy)), +s0: Nat, +c0: Nat, +y0: Nat, +s1: Nat, +c1: Nat, +y1: Nat, +O: On.Bt, +Q: On.Bt, +S: On.Bt, +C: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +so: M.Yes(Li.some(b)), +w: {Nat.is_eq(n, 60n) == False{} : Bool}, +mine: In.In(rs, N, qy, Cy, Ey, W, lag, Nat.add(y0, y1), 1n+Tu.tally(rest, Tu.Of{10n}), b, low, n), w6: Way(O, ro, R0, Tu.tally(rest, Tu.Of{6n})), w7: Way(Q, ro, R1, Tu.tally(rest, Tu.Of{7n})), i8: Be.In_b(S, rs, N, qs, Cs, Es, W, lag, Nat.add(s0, s1), Tu.tally(rest, Tu.Of{8n})), i9: Be.In_b(C, rs, N, qc, Cc, Ec, W, lag, Nat.add(c0, c1), Tu.tally(rest, Tu.Of{9n})), +cp: M.Both(Three(s0, c0, y0), Three(s1, c1, y1)), or: Or.Ord(ds, Con{10n, rest}, Lo.nap(O), Lo.nap(Q), Lo.nap(S), Lo.nap(C), n), sm: {Nat.add(sold, Nat.add(Lo.held(O), Lo.held(Q))) == sum : Nat},
  +g1: {Li.at_end(b, On.quick()) == e1 : Bool}, +g2: {Nat.is_lt(y0, 30n) == e2 : Bool}, +g3: {Nat.is_lt(y1, 30n) == e3 : Bool}) -> Vis(10n, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, s0, c0, y0, s1, c1, y1, O, Q, S, C, On.Bt{b, low, n}, z0, z1, z3, ds, rest, sold):
  match e1 e2 e3:
    case False{} e2 e3:
      put_10(Li.stay(b, On.quick()), y0, y1, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, s0, c0, y0, s1, c1, y1, O, Q, S, C, z0, z1, z3, ds, rest, sold, b, low, n, w, Sd.stays_10(tm, late, na, nb, t, Cu.Kt{s0, c0, k0, y0, p0, t0}, Cu.Kt{s1, c1, k1, y1, p1, t1}, z0, z1, z3, tail2(ds), rest, sold, O, Q, S, C, b, low, n, so, g1), In.in_on(rs, On.quick(), most, okI, N, qy, Cy, Ey, W, lag, Nat.add(y0, y1), Tu.tally(rest, Tu.Of{10n}), b, low, n, eey, mine, g1), w6, w7, i8, i9, cp, or, sm)
    case True{} True{} +e3:
      put_10(Li.pass(b, On.quick()), 1n+y0, y1, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, s0, c0, y0, s1, c1, y1, O, Q, S, C, z0, z1, z3, ds, rest, sold, b, low, n, w, Sd.first_10(e3, tm, late, na, nb, t, Cu.Kt{s0, c0, k0, y0, p0, t0}, Cu.Kt{s1, c1, k1, y1, p1, t1}, z0, z1, z3, tail2(ds), rest, sold, O, Q, S, C, b, low, n, so, g1, two_in(rs, most, okI, N, qy, Cy, Ey, W, lag, Nat.add(y0, y1), 1n+Tu.tally(rest, Tu.Of{10n}), b, low, n, mine), g2, g3), In.in_pass(rs, On.quick(), most, okI, N, qy, Cy, Ey, W, lag, Nat.add(y0, y1), Tu.tally(rest, Tu.Of{10n}), b, low, n, eey, mine, so, g1), w6, w7, i8, i9, in_a(s0, c0, y0, s0, c0, 1n+y0, s1, c1, y1, cp, up_y(s0, c0, y0, g2, M.fst(Three(s0, c0, y0), Three(s1, c1, y1), cp))), or, sm)
    case True{} False{} True{}:
      put_10(Li.pass(b, On.quick()), y0, 1n+y1, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, s0, c0, y0, s1, c1, y1, O, Q, S, C, z0, z1, z3, ds, rest, sold, b, low, n, w, Sd.second_10(tm, late, na, nb, t, Cu.Kt{s0, c0, k0, y0, p0, t0}, Cu.Kt{s1, c1, k1, y1, p1, t1}, z0, z1, z3, tail2(ds), rest, sold, O, Q, S, C, b, low, n, so, g1, two_in(rs, most, okI, N, qy, Cy, Ey, W, lag, Nat.add(y0, y1), 1n+Tu.tally(rest, Tu.Of{10n}), b, low, n, mine), g2, g3), slid_b(Li.pass(b, On.quick()), rs, N, qy, Cy, Ey, W, lag, y0, y1, Tu.tally(rest, Tu.Of{10n}), In.in_pass(rs, On.quick(), most, okI, N, qy, Cy, Ey, W, lag, Nat.add(y0, y1), Tu.tally(rest, Tu.Of{10n}), b, low, n, eey, mine, so, g1)), w6, w7, i8, i9, in_z(s1, c1, y1, s1, c1, 1n+y1, s0, c0, y0, cp, up_y(s1, c1, y1, g3, M.snd(Three(s0, c0, y0), Three(s1, c1, y1), cp))), or, sm)
    case True{} False{} False{}:
      put_10(Li.stay(b, On.quick()), y0, y1, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, s0, c0, y0, s1, c1, y1, O, Q, S, C, z0, z1, z3, ds, rest, sold, b, low, n, w, Sd.waits_10(tm, late, na, nb, t, Cu.Kt{s0, c0, k0, y0, p0, t0}, Cu.Kt{s1, c1, k1, y1, p1, t1}, z0, z1, z3, tail2(ds), rest, sold, O, Q, S, C, b, low, n, so, g2, g3), Db.in_held(rs, On.quick(), most, okI, N, qy, Cy, Ey, W, lag, Nat.add(y0, y1), Tu.tally(rest, Tu.Of{10n}), b, low, n, mine, full(y0, y1, g2, g3), top, ht, h5y, h4y), w6, w7, i8, i9, cp, or, sm)

def vis_10.b(b: Li.Pos, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +k0: Nat, +p0: U32, +t0: Nat, +k1: Nat, +p1: U32, +t1: Nat, +sum: Nat, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), most, True{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ta.pages_fine(ro, ro, On.quick(), 15n, True{})), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +ht: T.Le(lag, Nat.add(top, N)), +ees: T.Le(Es, Nat.mul(5n, qs)), +h5s: T.Le(Nat.mul(most, N), Nat.mul(5n, qs)), +h4s: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(65n, qs), Cs)), +eec: T.Le(Ec, Nat.mul(5n, qc)), +h5c: T.Le(Nat.mul(most, N), Nat.mul(5n, qc)), +h4c: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(65n, qc), Cc)), +eey: T.Le(Ey, Nat.mul(5n, qy)), +h5y: T.Le(Nat.mul(most, N), Nat.mul(5n, qy)), +h4y: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(65n, qy), Cy)), +s0: Nat, +c0: Nat, +y0: Nat, +s1: Nat, +c1: Nat, +y1: Nat, +O: On.Bt, +Q: On.Bt, +S: On.Bt, +C: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +low: U32, +n: Nat, +w: {Nat.is_eq(n, 60n) == False{} : Bool}, inv: Inv(St{s0, c0, y0, s1, c1, y1, O, Q, S, C, On.Bt{b, low, n}, z0, z1, z3, ds, Con{10n, rest}, sold}, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum)) -> Vis(10n, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, s0, c0, y0, s1, c1, y1, O, Q, S, C, On.Bt{b, low, n}, z0, z1, z3, ds, rest, sold):
  match b:
    case Li.P0{}:
      (w6, r0) = inv
      (w7, r1) = r0
      (i8, r2) = r1
      (i9, r3) = r2
      (+mine, r4) = r3
      (cp, r5) = r4
      (or, sm) = r5
      +l = {Lo.lt_of(n, in_dry(rs, N, qy, Cy, Ey, W, lag, Nat.add(y0, y1), 1n+Tu.tally(rest, Tu.Of{10n}), low, n, mine), w) : {Nat.is_lt(n, 60n) == True{} : Bool}}
      dry_10(Nat.is_eq(1n+n, 60n), tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, okI, iI, jI, okO, iO, jO, ht, ees, h5s, h4s, eec, h5c, h4c, eey, h5y, h4y, s0, c0, y0, s1, c1, y1, O, Q, S, C, z0, z1, z3, ds, rest, sold, low, n, {==}, l, w, (w6, (w7, (i8, (i9, (mine, (cp, (or, sm))))))))
    case Li.P1{+h0}:
      (w6, r0) = inv
      (w7, r1) = r0
      (i8, r2) = r1
      (i9, r3) = r2
      (i10, r4) = r3
      (cp, r5) = r4
      (or, sm) = r5
      wet_10(Li.at_end(Li.P1{h0}, On.quick()), Nat.is_lt(y0, 30n), Nat.is_lt(y1, 30n), tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, okI, iI, jI, okO, iO, jO, ht, ees, h5s, h4s, eec, h5c, h4c, eey, h5y, h4y, s0, c0, y0, s1, c1, y1, O, Q, S, C, z0, z1, z3, ds, rest, sold, Li.P1{h0}, low, n, {==}, w, i10, w6, w7, i8, i9, cp, or, sm, {==}, {==}, {==})
    case Li.P2{+h0, +h1}:
      (w6, r0) = inv
      (w7, r1) = r0
      (i8, r2) = r1
      (i9, r3) = r2
      (i10, r4) = r3
      (cp, r5) = r4
      (or, sm) = r5
      wet_10(Li.at_end(Li.P2{h0, h1}, On.quick()), Nat.is_lt(y0, 30n), Nat.is_lt(y1, 30n), tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, okI, iI, jI, okO, iO, jO, ht, ees, h5s, h4s, eec, h5c, h4c, eey, h5y, h4y, s0, c0, y0, s1, c1, y1, O, Q, S, C, z0, z1, z3, ds, rest, sold, Li.P2{h0, h1}, low, n, {==}, w, i10, w6, w7, i8, i9, cp, or, sm, {==}, {==}, {==})
    case Li.P3{+h0, +h1, +h2}:
      (w6, r0) = inv
      (w7, r1) = r0
      (i8, r2) = r1
      (i9, r3) = r2
      (i10, r4) = r3
      (cp, r5) = r4
      (or, sm) = r5
      wet_10(Li.at_end(Li.P3{h0, h1, h2}, On.quick()), Nat.is_lt(y0, 30n), Nat.is_lt(y1, 30n), tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, okI, iI, jI, okO, iO, jO, ht, ees, h5s, h4s, eec, h5c, h4c, eey, h5y, h4y, s0, c0, y0, s1, c1, y1, O, Q, S, C, z0, z1, z3, ds, rest, sold, Li.P3{h0, h1, h2}, low, n, {==}, w, i10, w6, w7, i8, i9, cp, or, sm, {==}, {==}, {==})

def awake_10(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +k0: Nat, +p0: U32, +t0: Nat, +k1: Nat, +p1: U32, +t1: Nat, +sum: Nat, +s0: Nat, +c0: Nat, +y0: Nat, +s1: Nat, +c1: Nat, +y1: Nat, +O: On.Bt, +Q: On.Bt, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +n: Nat, +e: {Lo.nap(Y) == n : Nat}, inv: Inv(St{s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, z0, z1, z3, ds, Con{10n, rest}, sold}, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum)) -> {Nat.is_eq(n, 60n) == False{} : Bool}:
  (w6, r0) = inv
  (w7, r1) = r0
  (i8, r2) = r1
  (i9, r3) = r2
  (i10, r4) = r3
  (cp, r5) = r4
  (or, sm) = r5
  %e : {Nat.is_eq(_, 60n) == False{} : Bool}
  Or.own_10(ds, rest, Lo.nap(O), Lo.nap(Q), Lo.nap(S), Lo.nap(C), Lo.nap(Y), or)

def vis_10(Y: On.Bt, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +k0: Nat, +p0: U32, +t0: Nat, +k1: Nat, +p1: U32, +t1: Nat, +sum: Nat, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), most, True{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ta.pages_fine(ro, ro, On.quick(), 15n, True{})), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +ht: T.Le(lag, Nat.add(top, N)), +ees: T.Le(Es, Nat.mul(5n, qs)), +h5s: T.Le(Nat.mul(most, N), Nat.mul(5n, qs)), +h4s: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(65n, qs), Cs)), +eec: T.Le(Ec, Nat.mul(5n, qc)), +h5c: T.Le(Nat.mul(most, N), Nat.mul(5n, qc)), +h4c: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(65n, qc), Cc)), +eey: T.Le(Ey, Nat.mul(5n, qy)), +h5y: T.Le(Nat.mul(most, N), Nat.mul(5n, qy)), +h4y: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(65n, qy), Cy)), +s0: Nat, +c0: Nat, +y0: Nat, +s1: Nat, +c1: Nat, +y1: Nat, +O: On.Bt, +Q: On.Bt, +S: On.Bt, +C: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +inv: Inv(St{s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, z0, z1, z3, ds, Con{10n, rest}, sold}, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum)) -> Vis(10n, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, z0, z1, z3, ds, rest, sold):
  match Y:
    case On.Bt{+b, +low, +n}:
      vis_10.b(b, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, okI, iI, jI, okO, iO, jO, ht, ees, h5s, h4s, eec, h5c, h4c, eey, h5y, h4y, s0, c0, y0, s1, c1, y1, O, Q, S, C, z0, z1, z3, ds, rest, sold, low, n, awake_10(tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, s0, c0, y0, s1, c1, y1, O, Q, S, C, On.Bt{b, low, n}, z0, z1, z3, ds, rest, sold, n, {==}, inv), inv)

# ---- Whichever block is next ----

def not_0(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +k0: Nat, +p0: U32, +t0: Nat, +k1: Nat, +p1: U32, +t1: Nat, +sum: Nat, +s0: Nat, +c0: Nat, +y0: Nat, +s1: Nat, +c1: Nat, +y1: Nat, +O: On.Bt, +Q: On.Bt, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, inv: Inv(St{s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, z0, z1, z3, ds, Con{0n, rest}, sold}, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum)) -> Empty:
  (w6, r0) = inv
  (w7, r1) = r0
  (i8, r2) = r1
  (i9, r3) = r2
  (i10, r4) = r3
  (cp, r5) = r4
  (or, sm) = r5
  (h0, u0) = or
  (h1, u1) = u0
  (h2, u2) = u1
  (h3, u3) = u2
  (h4, u4) = u3
  (h5, u5) = u4
  (h6, u6) = u5
  (h7, u7) = u6
  Po.in_range.at(Tu.tally(ds, Tu.Of{0n}), Tu.tally(rest, Tu.Of{0n}), h5)

def not_1(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +k0: Nat, +p0: U32, +t0: Nat, +k1: Nat, +p1: U32, +t1: Nat, +sum: Nat, +s0: Nat, +c0: Nat, +y0: Nat, +s1: Nat, +c1: Nat, +y1: Nat, +O: On.Bt, +Q: On.Bt, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, inv: Inv(St{s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, z0, z1, z3, ds, Con{1n, rest}, sold}, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum)) -> Empty:
  (w6, r0) = inv
  (w7, r1) = r0
  (i8, r2) = r1
  (i9, r3) = r2
  (i10, r4) = r3
  (cp, r5) = r4
  (or, sm) = r5
  (h0, u0) = or
  (h1, u1) = u0
  (h2, u2) = u1
  (h3, u3) = u2
  (h4, u4) = u3
  (h5, u5) = u4
  (h6, u6) = u5
  (h7, u7) = u6
  Po.in_range.at(Tu.tally(ds, Tu.Of{1n}), Tu.tally(rest, Tu.Of{1n}), h6)

def not_16(+j: Nat, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +k0: Nat, +p0: U32, +t0: Nat, +k1: Nat, +p1: U32, +t1: Nat, +sum: Nat, +s0: Nat, +c0: Nat, +y0: Nat, +s1: Nat, +c1: Nat, +y1: Nat, +O: On.Bt, +Q: On.Bt, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, inv: Inv(St{s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, z0, z1, z3, ds, Con{16n+j, rest}, sold}, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum)) -> Empty:
  (w6, r0) = inv
  (w7, r1) = r0
  (i8, r2) = r1
  (i9, r3) = r2
  (i10, r4) = r3
  (cp, r5) = r4
  (or, sm) = r5
  (h0, u0) = or
  (h1, u1) = u0
  (h2, u2) = u1
  (h3, u3) = u2
  (h4, u4) = u3
  (h5, u5) = u4
  (h6, u6) = u5
  (h7, u7) = u6
  Po.in_range(16n+j, 16n, ds, rest, h7, A.zero_le(j))

def visits(i: Nat, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +k0: Nat, +p0: U32, +t0: Nat, +k1: Nat, +p1: U32, +t1: Nat, +sum: Nat, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), most, True{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ta.pages_fine(ro, ro, On.quick(), 15n, True{})), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +ht: T.Le(lag, Nat.add(top, N)), +ees: T.Le(Es, Nat.mul(5n, qs)), +h5s: T.Le(Nat.mul(most, N), Nat.mul(5n, qs)), +h4s: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(65n, qs), Cs)), +eec: T.Le(Ec, Nat.mul(5n, qc)), +h5c: T.Le(Nat.mul(most, N), Nat.mul(5n, qc)), +h4c: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(65n, qc), Cc)), +eey: T.Le(Ey, Nat.mul(5n, qy)), +h5y: T.Le(Nat.mul(most, N), Nat.mul(5n, qy)), +h4y: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(65n, qy), Cy)), +s0: Nat, +c0: Nat, +y0: Nat, +s1: Nat, +c1: Nat, +y1: Nat, +O: On.Bt, +Q: On.Bt, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +inv: Inv(St{s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, z0, z1, z3, ds, Con{i, rest}, sold}, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum)) -> Vis(i, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, z0, z1, z3, ds, rest, sold):
  match i:
    case 0n:
      Empty.absurd(Vis(0n, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, z0, z1, z3, ds, rest, sold), not_0(tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, z0, z1, z3, ds, rest, sold, inv))
    case 1n:
      Empty.absurd(Vis(1n, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, z0, z1, z3, ds, rest, sold), not_1(tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, z0, z1, z3, ds, rest, sold, inv))
    case 2n:
      vis_2(tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, z0, z1, z3, ds, rest, sold, inv)
    case 3n:
      vis_3(tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, z0, z1, z3, ds, rest, sold, inv)
    case 4n:
      vis_4(tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, z0, z1, z3, ds, rest, sold, inv)
    case 5n:
      vis_5(tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, z0, z1, z3, ds, rest, sold, inv)
    case 6n:
      vis_6(O, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, okI, iI, jI, okO, iO, jO, ht, ees, h5s, h4s, eec, h5c, h4c, eey, h5y, h4y, s0, c0, y0, s1, c1, y1, Q, S, C, Y, z0, z1, z3, ds, rest, sold, inv)
    case 7n:
      vis_7(Q, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, okI, iI, jI, okO, iO, jO, ht, ees, h5s, h4s, eec, h5c, h4c, eey, h5y, h4y, s0, c0, y0, s1, c1, y1, O, S, C, Y, z0, z1, z3, ds, rest, sold, inv)
    case 8n:
      vis_8(S, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, okI, iI, jI, okO, iO, jO, ht, ees, h5s, h4s, eec, h5c, h4c, eey, h5y, h4y, s0, c0, y0, s1, c1, y1, O, Q, C, Y, z0, z1, z3, ds, rest, sold, inv)
    case 9n:
      vis_9(C, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, okI, iI, jI, okO, iO, jO, ht, ees, h5s, h4s, eec, h5c, h4c, eey, h5y, h4y, s0, c0, y0, s1, c1, y1, O, Q, S, Y, z0, z1, z3, ds, rest, sold, inv)
    case 10n:
      vis_10(Y, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, okI, iI, jI, okO, iO, jO, ht, ees, h5s, h4s, eec, h5c, h4c, eey, h5y, h4y, s0, c0, y0, s1, c1, y1, O, Q, S, C, z0, z1, z3, ds, rest, sold, inv)
    case 11n:
      vis_11(tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, z0, z1, z3, ds, rest, sold, inv)
    case 12n:
      vis_12(tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, z0, z1, z3, ds, rest, sold, inv)
    case 13n:
      vis_13(tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, z0, z1, z3, ds, rest, sold, inv)
    case 14n:
      vis_14(tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, z0, z1, z3, ds, rest, sold, inv)
    case 15n:
      vis_15(tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, z0, z1, z3, ds, rest, sold, inv)
    case 16n++j:
      Empty.absurd(Vis(16n+j, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, z0, z1, z3, ds, rest, sold), not_16(j, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, z0, z1, z3, ds, rest, sold, inv))

# ---- The loop ----

def todo_of(x: St) -> +List<Nat>:
  match x:
    case St{s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, z0, z1, z3, ds, todo, sold}:
      todo

def End(+f: Nat, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +k0: Nat, +p0: U32, +t0: Nat, +k1: Nat, +p1: U32, +t1: Nat, +sum: Nat, +x: St) -> Data:
  Sigma<&2, &2, St, v => M.Both({G.run(f, D.parts(tm, late, na, nb), t, work_st(x, k0, p0, t0, k1, p1, t1)) == work_st(v, k0, p0, t0, k1, p1, t1) : G.Work}, M.Both(Inv(v, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum), {todo_of(v) == Nil{} : +List<Nat>}))>

def onward(+f: Nat, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +k0: Nat, +p0: U32, +t0: Nat, +k1: Nat, +p1: U32, +t1: Nat, +sum: Nat, +i: Nat, +s0: Nat, +c0: Nat, +y0: Nat, +s1: Nat, +c1: Nat, +y1: Nat, +O: On.Bt, +Q: On.Bt, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +x: St, +e: {Sd.visit(tm, late, na, nb, t, i, D.work(Cu.Kt{s0, c0, k0, y0, p0, t0}, Cu.Kt{s1, c1, k1, y1, p1, t1}, O, Q, S, C, Y, z0, z1, z3, tail2(ds), rest, sold)) == work_st(x, k0, p0, t0, k1, p1, t1) : G.Work}, n: End(f, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, x)) -> End(1n+f, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, St{s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, z0, z1, z3, ds, Con{i, rest}, sold}):
  (+v, r) = n
  (+g, r2) = r
  (v, ((%Equal.sym(G.Work, Sd.visit(tm, late, na, nb, t, i, D.work(Cu.Kt{s0, c0, k0, y0, p0, t0}, Cu.Kt{s1, c1, k1, y1, p1, t1}, O, Q, S, C, Y, z0, z1, z3, tail2(ds), rest, sold)), work_st(x, k0, p0, t0, k1, p1, t1), e) : {G.run(f, D.parts(tm, late, na, nb), t, _) == work_st(v, k0, p0, t0, k1, p1, t1) : G.Work}; g), r2))

def loop.next(+f: Nat, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +k0: Nat, +p0: U32, +t0: Nat, +k1: Nat, +p1: U32, +t1: Nat, +sum: Nat, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), most, True{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ta.pages_fine(ro, ro, On.quick(), 15n, True{})), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +ht: T.Le(lag, Nat.add(top, N)), +ees: T.Le(Es, Nat.mul(5n, qs)), +h5s: T.Le(Nat.mul(most, N), Nat.mul(5n, qs)), +h4s: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(65n, qs), Cs)), +eec: T.Le(Ec, Nat.mul(5n, qc)), +h5c: T.Le(Nat.mul(most, N), Nat.mul(5n, qc)), +h4c: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(65n, qc), Cc)), +eey: T.Le(Ey, Nat.mul(5n, qy)), +h5y: T.Le(Nat.mul(most, N), Nat.mul(5n, qy)), +h4y: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(65n, qy), Cy)), +i: Nat, +s0: Nat, +c0: Nat, +y0: Nat, +s1: Nat, +c1: Nat, +y1: Nat, +O: On.Bt, +Q: On.Bt, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, v: Vis(i, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, z0, z1, z3, ds, rest, sold), +l: T.Le(Tu.tally(rest, Tu.Each{}), f), go: @+x:St -> Inv(x, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum) -> T.Le(size_of(x), f) -> End(f, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, x)) -> End(1n+f, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, St{s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, z0, z1, z3, ds, Con{i, rest}, sold}):
  (+x, r) = v
  (+e, r2) = r
  (n, g) = r2
  onward(f, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, i, s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, z0, z1, z3, ds, rest, sold, x, e, go(x, n, Lo.fits(size_of(x), Tu.tally(rest, Tu.Each{}), f, g, l)))

# All the visits that are left. f: fuel.
def loop(f: Nat, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R0: Nat, +R1: Nat, +top: Nat, +most: Nat, +k0: Nat, +p0: U32, +t0: Nat, +k1: Nat, +p1: U32, +t1: Nat, +sum: Nat, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), most, True{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ta.pages_fine(ro, ro, On.quick(), 15n, True{})), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +ht: T.Le(lag, Nat.add(top, N)), +ees: T.Le(Es, Nat.mul(5n, qs)), +h5s: T.Le(Nat.mul(most, N), Nat.mul(5n, qs)), +h4s: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(65n, qs), Cs)), +eec: T.Le(Ec, Nat.mul(5n, qc)), +h5c: T.Le(Nat.mul(most, N), Nat.mul(5n, qc)), +h4c: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(65n, qc), Cc)), +eey: T.Le(Ey, Nat.mul(5n, qy)), +h5y: T.Le(Nat.mul(most, N), Nat.mul(5n, qy)), +h4y: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(65n, qy), Cy)), x: St, +inv: Inv(x, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum), +l: T.Le(size_of(x), f)) -> End(f, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, x):
  match f x:
    case 0n St{+s0, +c0, +y0, +s1, +c1, +y1, +O, +Q, +S, +C, +Y, +z0, +z1, +z3, +ds, Nil{}, +sold}:
      (St{s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, z0, z1, z3, ds, Nil{}, sold}, ({==}, (inv, {==})))
    case 0n St{+s0, +c0, +y0, +s1, +c1, +y1, +O, +Q, +S, +C, +Y, +z0, +z1, +z3, +ds, Con{+i, +rest}, +sold}:
      Empty.absurd(End(0n, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, St{s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, z0, z1, z3, ds, Con{i, rest}, sold}), A.false_true(l))
    case 1n++f St{+s0, +c0, +y0, +s1, +c1, +y1, +O, +Q, +S, +C, +Y, +z0, +z1, +z3, +ds, Nil{}, +sold}:
      (St{s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, z0, z1, z3, ds, Nil{}, sold}, ({==}, (inv, {==})))
    case 1n++f St{+s0, +c0, +y0, +s1, +c1, +y1, +O, +Q, +S, +C, +Y, +z0, +z1, +z3, +ds, Con{+i, +rest}, +sold}:
      loop.next(f, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, okI, iI, jI, okO, iO, jO, ht, ees, h5s, h4s, eec, h5c, h4c, eey, h5y, h4y, i, s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, z0, z1, z3, ds, rest, sold, visits(i, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, okI, iI, jI, okO, iO, jO, ht, ees, h5s, h4s, eec, h5c, h4c, eey, h5y, h4y, s0, c0, y0, s1, c1, y1, O, Q, S, C, Y, z0, z1, z3, ds, rest, sold, inv), l, v => m => j => loop(f, tm, late, na, nb, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R0, R1, top, most, k0, p0, t0, k1, p1, t1, sum, okI, iI, jI, okO, iO, jO, ht, ees, h5s, h4s, eec, h5c, h4c, eey, h5y, h4y, v, m, j))
