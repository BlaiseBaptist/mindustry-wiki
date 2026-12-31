import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./MultiCruBelt.bend as Be
import ./MultiCruOne.bend as Cu
import ./MultiCruOrder.bend as Or
import ./MultiCruSteps.bend as Sc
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

# The rest of a tick of the 3x4 with one crucible, after the crucible: its four
# belts, the supply's belts and the still blocks in any order.
# Written by explore/multi/gen_cru_loop.py.
#
# N: the work asked in a tick. qs, qc, qy: what a sand, a coal, a pyratite is worth.
# lag: the work asked and not done. W: what the craft's steps to come are worth.
# R: the belt outside is open for sure after R more visits than those of this tick.
# top: the most the crucible may be behind. k: silicon in the crucible.



def Way(x: On.Bt, +ro: +List<Ta.Page>, +R: Nat, +u: Nat) -> Data:
  match x:
    case On.Bt{+b, +low, +n}:
      M.Both(Ta.K(ro, b, low, Nat.add(R, u)), In.Dry(b, low, n))

type St is Data:
  St{s: Nat, c: Nat, y: Nat, S: On.Bt, C: On.Bt, Y: On.Bt, O: On.Bt, z0: Nat, z1: Nat, z3: Nat, ds: +List<Nat>, todo: +List<Nat>, sold: Nat}

def work_st(x: St, +k: Nat, +p: U32, +tn: Nat) -> G.Work:
  match x:
    case St{s, c, y, S, C, Y, O, z0, z1, z3, +ds, todo, sold}:
      Cu.work(Cu.Kt{s, c, k, y, p, tn}, S, C, Y, O, z0, z1, z3, Lo.tail(ds), todo, sold)

def Inv(x: St, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R: Nat, +top: Nat, +most: Nat, +k: Nat, +p: U32, +tn: Nat, +sum: Nat) -> Data:
  match x:
    case St{+s, +c, +y, +S, +C, +Y, +O, z0, z1, z3, +ds, +todo, +sold}:
      M.Both(Be.In_b(S, rs, N, qs, Cs, Es, W, lag, s, Tu.tally(todo, Tu.Of{4n})), M.Both(Be.In_b(C, rs, N, qc, Cc, Ec, W, lag, c, Tu.tally(todo, Tu.Of{5n})), M.Both(Be.In_b(Y, rs, N, qy, Cy, Ey, W, lag, y, Tu.tally(todo, Tu.Of{6n})), M.Both(Way(O, ro, R, Tu.tally(todo, Tu.Of{7n})), M.Both(Or.Ord(ds, todo, Lo.nap(S), Lo.nap(C), Lo.nap(Y), Lo.nap(O)), {Nat.add(sold, Lo.held(O)) == sum : Nat})))))

def size_of(x: St) -> Nat:
  match x:
    case St{s, c, y, S, C, Y, O, z0, z1, z3, ds, todo, sold}:
      Tu.tally(todo, Tu.Each{})

# After the visit of block i there is a state in short form again.
def Vis(+i: Nat, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R: Nat, +top: Nat, +most: Nat, +k: Nat, +p: U32, +tn: Nat, +sum: Nat, +s: Nat, +c: Nat, +y: Nat, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +O: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat) -> Data:
  Sigma<&2, &2, St, x => M.Both({Sc.visit(tm, late, codes, t, i, Cu.work(Cu.Kt{s, c, k, y, p, tn}, S, C, Y, O, z0, z1, z3, Lo.tail(ds), rest, sold)) == work_st(x, k, p, tn) : G.Work}, M.Both(Inv(x, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum), {size_of(x) == Tu.tally(rest, Tu.Each{}) : Nat}))>

# ---- Swapping the order changes no count ----

def in_swap(+j: Nat, +rest: +List<Nat>, x: On.Bt, +rs: +List<Ta.Page>, +N: Nat, +q: Nat, +Cq: Nat, +E: Nat, +W: Nat, +lag: Nat, +a: Nat, i: Be.In_b(x, rs, N, q, Cq, E, W, lag, a, Tu.tally(rest, Tu.Of{j}))) -> Be.In_b(x, rs, N, q, Cq, E, W, lag, a, Tu.tally(M.swap(rest), Tu.Of{j})):
  %Equal.sym(Nat, Tu.tally(M.swap(rest), Tu.Of{j}), Tu.tally(rest, Tu.Of{j}), Tu.tally_swap(rest, Tu.Of{j})) : Be.In_b(x, rs, N, q, Cq, E, W, lag, a, _)
  i

def way_swap(+rest: +List<Nat>, x: On.Bt, +ro: +List<Ta.Page>, +R: Nat, i: Way(x, ro, R, Tu.tally(rest, Tu.Of{7n}))) -> Way(x, ro, R, Tu.tally(M.swap(rest), Tu.Of{7n})):
  %Equal.sym(Nat, Tu.tally(M.swap(rest), Tu.Of{7n}), Tu.tally(rest, Tu.Of{7n}), Tu.tally_swap(rest, Tu.Of{7n})) : Way(x, ro, R, _)
  i

# ---- The sorters, the node, the sink and the supply's belts ----

def vis_1(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R: Nat, +top: Nat, +most: Nat, +k: Nat, +p: U32, +tn: Nat, +sum: Nat, +s: Nat, +c: Nat, +y: Nat, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +O: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, inv: Inv(St{s, c, y, S, C, Y, O, z0, z1, z3, ds, Con{1n, rest}, sold}, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum)) -> Vis(1n, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, s, c, y, S, C, Y, O, z0, z1, z3, ds, rest, sold):
  (i4, r1) = inv
  (i5, r2) = r1
  (i6, r3) = r2
  (w7, r4) = r3
  (or, sm) = r4
  (St{s, c, y, S, C, Y, O, z0, z1, z3, 1n <> ds, rest, sold}, (Sc.still_1(tm, late, codes, t, Cu.Kt{s, c, k, y, p, tn}, z0, z1, z3, Lo.tail(ds), rest, sold, S, C, Y, O), ((i4, (i5, (i6, (w7, (Or.ord_go(1n, ds, rest, Lo.nap(S), Lo.nap(C), Lo.nap(Y), Lo.nap(O), or), sm))))), {==})))

def vis_2(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R: Nat, +top: Nat, +most: Nat, +k: Nat, +p: U32, +tn: Nat, +sum: Nat, +s: Nat, +c: Nat, +y: Nat, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +O: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, inv: Inv(St{s, c, y, S, C, Y, O, z0, z1, z3, ds, Con{2n, rest}, sold}, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum)) -> Vis(2n, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, s, c, y, S, C, Y, O, z0, z1, z3, ds, rest, sold):
  (i4, r1) = inv
  (i5, r2) = r1
  (i6, r3) = r2
  (w7, r4) = r3
  (or, sm) = r4
  (St{s, c, y, S, C, Y, O, z0, z1, z3, 2n <> ds, rest, sold}, (Sc.still_2(tm, late, codes, t, Cu.Kt{s, c, k, y, p, tn}, z0, z1, z3, Lo.tail(ds), rest, sold, S, C, Y, O), ((i4, (i5, (i6, (w7, (Or.ord_go(2n, ds, rest, Lo.nap(S), Lo.nap(C), Lo.nap(Y), Lo.nap(O), or), sm))))), {==})))

def vis_3(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R: Nat, +top: Nat, +most: Nat, +k: Nat, +p: U32, +tn: Nat, +sum: Nat, +s: Nat, +c: Nat, +y: Nat, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +O: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, inv: Inv(St{s, c, y, S, C, Y, O, z0, z1, z3, ds, Con{3n, rest}, sold}, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum)) -> Vis(3n, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, s, c, y, S, C, Y, O, z0, z1, z3, ds, rest, sold):
  (i4, r1) = inv
  (i5, r2) = r1
  (i6, r3) = r2
  (w7, r4) = r3
  (or, sm) = r4
  (St{s, c, y, S, C, Y, O, z0, z1, z3, 3n <> ds, rest, sold}, (Sc.still_3(tm, late, codes, t, Cu.Kt{s, c, k, y, p, tn}, z0, z1, z3, Lo.tail(ds), rest, sold, S, C, Y, O), ((i4, (i5, (i6, (w7, (Or.ord_go(3n, ds, rest, Lo.nap(S), Lo.nap(C), Lo.nap(Y), Lo.nap(O), or), sm))))), {==})))

def vis_11(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R: Nat, +top: Nat, +most: Nat, +k: Nat, +p: U32, +tn: Nat, +sum: Nat, +s: Nat, +c: Nat, +y: Nat, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +O: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, inv: Inv(St{s, c, y, S, C, Y, O, z0, z1, z3, ds, Con{11n, rest}, sold}, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum)) -> Vis(11n, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, s, c, y, S, C, Y, O, z0, z1, z3, ds, rest, sold):
  (i4, r1) = inv
  (i5, r2) = r1
  (i6, r3) = r2
  (w7, r4) = r3
  (or, sm) = r4
  (St{s, c, y, S, C, Y, O, z0, z1, z3, 11n <> ds, rest, sold}, (Sc.still_11(tm, late, codes, t, Cu.Kt{s, c, k, y, p, tn}, z0, z1, z3, Lo.tail(ds), rest, sold, S, C, Y, O), ((i4, (i5, (i6, (w7, (Or.ord_go(11n, ds, rest, Lo.nap(S), Lo.nap(C), Lo.nap(Y), Lo.nap(O), or), sm))))), {==})))

def vis_8.at(b: Bool, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R: Nat, +top: Nat, +most: Nat, +k: Nat, +p: U32, +tn: Nat, +sum: Nat, +s: Nat, +c: Nat, +y: Nat, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +O: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +e: {Nat.is_eq(Se.tire(z0), 60n) == b : Bool}, inv: Inv(St{s, c, y, S, C, Y, O, z0, z1, z3, ds, Con{8n, rest}, sold}, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum)) -> Vis(8n, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, s, c, y, S, C, Y, O, z0, z1, z3, ds, rest, sold):
  match b:
    case False{}:
      (i4, r1) = inv
      (i5, r2) = r1
      (i6, r3) = r2
      (w7, r4) = r3
      (or, sm) = r4
      (St{s, c, y, S, C, Y, O, Se.tire(z0), z1, z3, 8n <> ds, rest, sold}, (Sc.supply_8(False{}, tm, late, codes, t, Cu.Kt{s, c, k, y, p, tn}, z0, z1, z3, Lo.tail(ds), rest, sold, S, C, Y, O, e), ((i4, (i5, (i6, (w7, (Or.ord_go(8n, ds, rest, Lo.nap(S), Lo.nap(C), Lo.nap(Y), Lo.nap(O), or), sm))))), {==})))
    case True{}:
      (i4, r1) = inv
      (i5, r2) = r1
      (i6, r3) = r2
      (w7, r4) = r3
      (or, sm) = r4
      (St{s, c, y, S, C, Y, O, Se.tire(z0), z1, z3, ds, M.swap(rest), sold}, (Sc.supply_8(True{}, tm, late, codes, t, Cu.Kt{s, c, k, y, p, tn}, z0, z1, z3, Lo.tail(ds), rest, sold, S, C, Y, O, e), ((in_swap(4n, rest, S, rs, N, qs, Cs, Es, W, lag, s, i4), (in_swap(5n, rest, C, rs, N, qc, Cc, Ec, W, lag, c, i5), (in_swap(6n, rest, Y, rs, N, qy, Cy, Ey, W, lag, y, i6), (way_swap(rest, O, ro, R, w7), (Or.ord_nap_8(ds, rest, Lo.nap(S), Lo.nap(C), Lo.nap(Y), Lo.nap(O), or), sm))))), Tu.tally_swap(rest, Tu.Each{}))))

def vis_8(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R: Nat, +top: Nat, +most: Nat, +k: Nat, +p: U32, +tn: Nat, +sum: Nat, +s: Nat, +c: Nat, +y: Nat, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +O: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, inv: Inv(St{s, c, y, S, C, Y, O, z0, z1, z3, ds, Con{8n, rest}, sold}, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum)) -> Vis(8n, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, s, c, y, S, C, Y, O, z0, z1, z3, ds, rest, sold):
  vis_8.at(Nat.is_eq(Se.tire(z0), 60n), tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, s, c, y, S, C, Y, O, z0, z1, z3, ds, rest, sold, {==}, inv)

def vis_9.at(b: Bool, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R: Nat, +top: Nat, +most: Nat, +k: Nat, +p: U32, +tn: Nat, +sum: Nat, +s: Nat, +c: Nat, +y: Nat, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +O: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +e: {Nat.is_eq(Se.tire(z1), 60n) == b : Bool}, inv: Inv(St{s, c, y, S, C, Y, O, z0, z1, z3, ds, Con{9n, rest}, sold}, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum)) -> Vis(9n, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, s, c, y, S, C, Y, O, z0, z1, z3, ds, rest, sold):
  match b:
    case False{}:
      (i4, r1) = inv
      (i5, r2) = r1
      (i6, r3) = r2
      (w7, r4) = r3
      (or, sm) = r4
      (St{s, c, y, S, C, Y, O, z0, Se.tire(z1), z3, 9n <> ds, rest, sold}, (Sc.supply_9(False{}, tm, late, codes, t, Cu.Kt{s, c, k, y, p, tn}, z0, z1, z3, Lo.tail(ds), rest, sold, S, C, Y, O, e), ((i4, (i5, (i6, (w7, (Or.ord_go(9n, ds, rest, Lo.nap(S), Lo.nap(C), Lo.nap(Y), Lo.nap(O), or), sm))))), {==})))
    case True{}:
      (i4, r1) = inv
      (i5, r2) = r1
      (i6, r3) = r2
      (w7, r4) = r3
      (or, sm) = r4
      (St{s, c, y, S, C, Y, O, z0, Se.tire(z1), z3, ds, M.swap(rest), sold}, (Sc.supply_9(True{}, tm, late, codes, t, Cu.Kt{s, c, k, y, p, tn}, z0, z1, z3, Lo.tail(ds), rest, sold, S, C, Y, O, e), ((in_swap(4n, rest, S, rs, N, qs, Cs, Es, W, lag, s, i4), (in_swap(5n, rest, C, rs, N, qc, Cc, Ec, W, lag, c, i5), (in_swap(6n, rest, Y, rs, N, qy, Cy, Ey, W, lag, y, i6), (way_swap(rest, O, ro, R, w7), (Or.ord_nap_9(ds, rest, Lo.nap(S), Lo.nap(C), Lo.nap(Y), Lo.nap(O), or), sm))))), Tu.tally_swap(rest, Tu.Each{}))))

def vis_9(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R: Nat, +top: Nat, +most: Nat, +k: Nat, +p: U32, +tn: Nat, +sum: Nat, +s: Nat, +c: Nat, +y: Nat, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +O: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, inv: Inv(St{s, c, y, S, C, Y, O, z0, z1, z3, ds, Con{9n, rest}, sold}, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum)) -> Vis(9n, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, s, c, y, S, C, Y, O, z0, z1, z3, ds, rest, sold):
  vis_9.at(Nat.is_eq(Se.tire(z1), 60n), tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, s, c, y, S, C, Y, O, z0, z1, z3, ds, rest, sold, {==}, inv)

def vis_10.at(b: Bool, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R: Nat, +top: Nat, +most: Nat, +k: Nat, +p: U32, +tn: Nat, +sum: Nat, +s: Nat, +c: Nat, +y: Nat, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +O: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +e: {Nat.is_eq(Se.tire(z3), 60n) == b : Bool}, inv: Inv(St{s, c, y, S, C, Y, O, z0, z1, z3, ds, Con{10n, rest}, sold}, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum)) -> Vis(10n, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, s, c, y, S, C, Y, O, z0, z1, z3, ds, rest, sold):
  match b:
    case False{}:
      (i4, r1) = inv
      (i5, r2) = r1
      (i6, r3) = r2
      (w7, r4) = r3
      (or, sm) = r4
      (St{s, c, y, S, C, Y, O, z0, z1, Se.tire(z3), 10n <> ds, rest, sold}, (Sc.supply_10(False{}, tm, late, codes, t, Cu.Kt{s, c, k, y, p, tn}, z0, z1, z3, Lo.tail(ds), rest, sold, S, C, Y, O, e), ((i4, (i5, (i6, (w7, (Or.ord_go(10n, ds, rest, Lo.nap(S), Lo.nap(C), Lo.nap(Y), Lo.nap(O), or), sm))))), {==})))
    case True{}:
      (i4, r1) = inv
      (i5, r2) = r1
      (i6, r3) = r2
      (w7, r4) = r3
      (or, sm) = r4
      (St{s, c, y, S, C, Y, O, z0, z1, Se.tire(z3), ds, M.swap(rest), sold}, (Sc.supply_10(True{}, tm, late, codes, t, Cu.Kt{s, c, k, y, p, tn}, z0, z1, z3, Lo.tail(ds), rest, sold, S, C, Y, O, e), ((in_swap(4n, rest, S, rs, N, qs, Cs, Es, W, lag, s, i4), (in_swap(5n, rest, C, rs, N, qc, Cc, Ec, W, lag, c, i5), (in_swap(6n, rest, Y, rs, N, qy, Cy, Ey, W, lag, y, i6), (way_swap(rest, O, ro, R, w7), (Or.ord_nap_10(ds, rest, Lo.nap(S), Lo.nap(C), Lo.nap(Y), Lo.nap(O), or), sm))))), Tu.tally_swap(rest, Tu.Each{}))))

def vis_10(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R: Nat, +top: Nat, +most: Nat, +k: Nat, +p: U32, +tn: Nat, +sum: Nat, +s: Nat, +c: Nat, +y: Nat, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +O: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, inv: Inv(St{s, c, y, S, C, Y, O, z0, z1, z3, ds, Con{10n, rest}, sold}, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum)) -> Vis(10n, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, s, c, y, S, C, Y, O, z0, z1, z3, ds, rest, sold):
  vis_10.at(Nat.is_eq(Se.tire(z3), 60n), tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, s, c, y, S, C, Y, O, z0, z1, z3, ds, rest, sold, {==}, inv)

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

def way_on(+ro: +List<Ta.Page>, +okO: M.Yes(Ta.pages_fine(ro, ro, On.slow(), 35n, True{})), +R: Nat, +u: Nat, +b: Li.Pos, +low: U32, +n: Nat, i: Way(On.Bt{b, low, n}, ro, R, 1n+u), +h: M.No(Li.at_end(b, On.slow()))) -> Way(Se.bt(Li.stay(b, On.slow())), ro, R, u):
  (k, d) = i
  way_slid(Li.stay(b, On.slow()), ro, R, u, Ta.slid_more(Li.stay(b, On.slow()), ro, Nat.sub(Nat.add(R, 1n+u), 1n), Nat.add(R, u), Ta.k_on(ro, On.slow(), 35n, True{}, okO, b, low, Nat.add(R, 1n+u), k, h), Ou.less(Nat.add(R, 1n+u), R, u, A.le_refl(Nat.add(R, 1n+u)))), In.clear_stay(b, On.slow()))

def way_pass(+ro: +List<Ta.Page>, +okO: M.Yes(Ta.pages_fine(ro, ro, On.slow(), 35n, True{})), +R: Nat, +u: Nat, +b: Li.Pos, +low: U32, +n: Nat, i: Way(On.Bt{b, low, n}, ro, R, 1n+u), +h: M.Yes(Li.at_end(b, On.slow()))) -> Way(Se.bt(Li.pass(b, On.slow())), ro, R, u):
  (k, d) = i
  way_slid(Li.pass(b, On.slow()), ro, R, u, Ta.slid_more(Li.pass(b, On.slow()), ro, Nat.sub(Nat.add(R, 1n+u), 1n), Nat.add(R, u), Ta.k_pass(ro, On.slow(), 35n, True{}, okO, b, low, Nat.add(R, 1n+u), k, h), Ou.less(Nat.add(R, 1n+u), R, u, A.le_refl(Nat.add(R, 1n+u)))), In.clear_pass(b, On.slow()))

def way_two(+ro: +List<Ta.Page>, +okO: M.Yes(Ta.pages_fine(ro, ro, On.slow(), 35n, True{})), +R: Nat, +u: Nat, +b: Li.Pos, +low: U32, +n: Nat, i: Way(On.Bt{b, low, n}, ro, R, u)) -> M.No(U32.is_le(M.one(), Li.second(b, On.slow()))):
  (k, d) = i
  Ta.k_two(ro, On.slow(), 35n, True{}, okO, b, low, Nat.add(R, u), k)

def dry_4(e: Bool, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R: Nat, +top: Nat, +most: Nat, +k: Nat, +p: U32, +tn: Nat, +sum: Nat, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), most, True{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ta.pages_fine(ro, ro, On.slow(), 35n, True{})), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +ht: T.Le(lag, Nat.add(top, N)), +ees: T.Le(Es, Nat.mul(5n, qs)), +h5s: T.Le(Nat.mul(most, N), Nat.mul(5n, qs)), +h4s: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(35n, qs), Cs)), +eec: T.Le(Ec, Nat.mul(5n, qc)), +h5c: T.Le(Nat.mul(most, N), Nat.mul(5n, qc)), +h4c: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(35n, qc), Cc)), +eey: T.Le(Ey, Nat.mul(5n, qy)), +h5y: T.Le(Nat.mul(most, N), Nat.mul(5n, qy)), +h4y: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(35n, qy), Cy)), +s: Nat, +c: Nat, +y: Nat, +C: On.Bt, +Y: On.Bt, +O: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +low: U32, +n: Nat, +g: {Nat.is_eq(1n+n, 60n) == e : Bool}, +l: {Nat.is_lt(n, 60n) == True{} : Bool}, +w: {Nat.is_eq(n, 60n) == False{} : Bool}, inv: Inv(St{s, c, y, On.Bt{Li.P0{}, low, n}, C, Y, O, z0, z1, z3, ds, Con{4n, rest}, sold}, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum)) -> Vis(4n, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, s, c, y, On.Bt{Li.P0{}, low, n}, C, Y, O, z0, z1, z3, ds, rest, sold):
  match e:
    case False{}:
      (i4, r1) = inv
      (i5, r2) = r1
      (i6, r3) = r2
      (w7, r4) = r3
      (or, sm) = r4
      (St{s, c, y, On.Bt{Li.P0{}, M.one(), 1n+n}, C, Y, O, z0, z1, z3, 4n <> ds, rest, sold}, (Sc.idle_4(tm, late, codes, t, Cu.Kt{s, c, k, y, p, tn}, z0, z1, z3, Lo.tail(ds), rest, sold, C, Y, O, low, n, l, g), ((In.in_nap(rs, N, qs, Cs, Es, W, lag, s, Tu.tally(rest, Tu.Of{4n}), low, n, 1n+n, ees, i4, iI, jI, Lo.lt_le(n, 60n, l)), (i5, (i6, (w7, (Or.ord_same(4n <> ds, rest, n, Lo.nap(C), Lo.nap(Y), Lo.nap(O), 1n+n, Lo.nap(C), Lo.nap(Y), Lo.nap(O), Lo.off_two(Nat.is_eq(n, 60n), Nat.is_eq(1n+n, 60n), w, g), {==}, {==}, {==}, Or.ord_go(4n, ds, rest, n, Lo.nap(C), Lo.nap(Y), Lo.nap(O), or)), sm))))), {==})))
    case True{}:
      (i4, r1) = inv
      (i5, r2) = r1
      (i6, r3) = r2
      (w7, r4) = r3
      (or, sm) = r4
      (St{s, c, y, On.Bt{Li.P0{}, M.one(), 1n+n}, C, Y, O, z0, z1, z3, ds, M.swap(rest), sold}, (Sc.sleep_4(tm, late, codes, t, Cu.Kt{s, c, k, y, p, tn}, z0, z1, z3, Lo.tail(ds), rest, sold, C, Y, O, low, n, l, g), ((in_swap(4n, rest, On.Bt{Li.P0{}, M.one(), 1n+n}, rs, N, qs, Cs, Es, W, lag, s, In.in_nap(rs, N, qs, Cs, Es, W, lag, s, Tu.tally(rest, Tu.Of{4n}), low, n, 1n+n, ees, i4, iI, jI, Lo.lt_le(n, 60n, l))), (in_swap(5n, rest, C, rs, N, qc, Cc, Ec, W, lag, c, i5), (in_swap(6n, rest, Y, rs, N, qy, Cy, Ey, W, lag, y, i6), (way_swap(rest, O, ro, R, w7), (Or.ord_nap_4(ds, rest, n, Lo.nap(C), Lo.nap(Y), Lo.nap(O), 1n+n, g, w, or), sm))))), Tu.tally_swap(rest, Tu.Each{}))))

def put_4(+v: Li.Slid, +a2: Nat, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R: Nat, +top: Nat, +most: Nat, +k: Nat, +p: U32, +tn: Nat, +sum: Nat, +s: Nat, +c: Nat, +y: Nat, +C: On.Bt, +Y: On.Bt, +O: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +w: {Nat.is_eq(n, 60n) == False{} : Bool},
  +e: {Sc.visit(tm, late, codes, t, 4n, Cu.work(Cu.Kt{s, c, k, y, p, tn}, On.Bt{b, low, n}, C, Y, O, z0, z1, z3, Lo.tail(ds), rest, sold)) == Cu.work(Cu.Kt{a2, c, k, y, p, tn}, Se.bt(v), C, Y, O, z0, z1, z3, 4n <> Lo.tail(ds), rest, sold) : G.Work}, new: In.In_s(v, rs, N, qs, Cs, Es, W, lag, a2, Tu.tally(rest, Tu.Of{4n})), i5: Be.In_b(C, rs, N, qc, Cc, Ec, W, lag, c, Tu.tally(rest, Tu.Of{5n})), i6: Be.In_b(Y, rs, N, qy, Cy, Ey, W, lag, y, Tu.tally(rest, Tu.Of{6n})), w7: Way(O, ro, R, Tu.tally(rest, Tu.Of{7n})), or: Or.Ord(ds, Con{4n, rest}, n, Lo.nap(C), Lo.nap(Y), Lo.nap(O)), sm: {Nat.add(sold, Lo.held(O)) == sum : Nat}) -> Vis(4n, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, s, c, y, On.Bt{b, low, n}, C, Y, O, z0, z1, z3, ds, rest, sold):
  (St{a2, c, y, Se.bt(v), C, Y, O, z0, z1, z3, 4n <> ds, rest, sold}, (e, ((slid_in(v, rs, N, qs, Cs, Es, W, lag, a2, Tu.tally(rest, Tu.Of{4n}), new), (i5, (i6, (w7, (Or.ord_same(4n <> ds, rest, n, Lo.nap(C), Lo.nap(Y), Lo.nap(O), Lo.nap(Se.bt(v)), Lo.nap(C), Lo.nap(Y), Lo.nap(O), Lo.awake_slid(v, n, w), {==}, {==}, {==}, Or.ord_go(4n, ds, rest, n, Lo.nap(C), Lo.nap(Y), Lo.nap(O), or)), sm))))), {==})))

def wet_4(e1: Bool, e2: Bool, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R: Nat, +top: Nat, +most: Nat, +k: Nat, +p: U32, +tn: Nat, +sum: Nat, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), most, True{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ta.pages_fine(ro, ro, On.slow(), 35n, True{})), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +ht: T.Le(lag, Nat.add(top, N)), +ees: T.Le(Es, Nat.mul(5n, qs)), +h5s: T.Le(Nat.mul(most, N), Nat.mul(5n, qs)), +h4s: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(35n, qs), Cs)), +eec: T.Le(Ec, Nat.mul(5n, qc)), +h5c: T.Le(Nat.mul(most, N), Nat.mul(5n, qc)), +h4c: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(35n, qc), Cc)), +eey: T.Le(Ey, Nat.mul(5n, qy)), +h5y: T.Le(Nat.mul(most, N), Nat.mul(5n, qy)), +h4y: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(35n, qy), Cy)), +s: Nat, +c: Nat, +y: Nat, +C: On.Bt, +Y: On.Bt, +O: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +so: M.Yes(Li.some(b)), +w: {Nat.is_eq(n, 60n) == False{} : Bool}, +mine: In.In(rs, N, qs, Cs, Es, W, lag, s, 1n+Tu.tally(rest, Tu.Of{4n}), b, low, n), i5: Be.In_b(C, rs, N, qc, Cc, Ec, W, lag, c, Tu.tally(rest, Tu.Of{5n})), i6: Be.In_b(Y, rs, N, qy, Cy, Ey, W, lag, y, Tu.tally(rest, Tu.Of{6n})), w7: Way(O, ro, R, Tu.tally(rest, Tu.Of{7n})), or: Or.Ord(ds, Con{4n, rest}, n, Lo.nap(C), Lo.nap(Y), Lo.nap(O)), sm: {Nat.add(sold, Lo.held(O)) == sum : Nat},
  +g1: {Li.at_end(b, On.quick()) == e1 : Bool}, +g2: {Nat.is_lt(s, 30n) == e2 : Bool}) -> Vis(4n, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, s, c, y, On.Bt{b, low, n}, C, Y, O, z0, z1, z3, ds, rest, sold):
  match e1 e2:
    case False{} e2:
      put_4(Li.stay(b, On.quick()), s, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, s, c, y, C, Y, O, z0, z1, z3, ds, rest, sold, b, low, n, w, Sc.stays_4(tm, late, codes, t, Cu.Kt{s, c, k, y, p, tn}, z0, z1, z3, Lo.tail(ds), rest, sold, C, Y, O, b, low, n, so, g1), In.in_on(rs, On.quick(), most, okI, N, qs, Cs, Es, W, lag, s, Tu.tally(rest, Tu.Of{4n}), b, low, n, ees, mine, g1), i5, i6, w7, or, sm)
    case True{} True{}:
      put_4(Li.pass(b, On.quick()), 1n+s, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, s, c, y, C, Y, O, z0, z1, z3, ds, rest, sold, b, low, n, w, Sc.goes_4(tm, late, codes, t, Cu.Kt{s, c, k, y, p, tn}, z0, z1, z3, Lo.tail(ds), rest, sold, C, Y, O, b, low, n, so, g1, two_in(rs, most, okI, N, qs, Cs, Es, W, lag, s, 1n+Tu.tally(rest, Tu.Of{4n}), b, low, n, mine), g2), In.in_pass(rs, On.quick(), most, okI, N, qs, Cs, Es, W, lag, s, Tu.tally(rest, Tu.Of{4n}), b, low, n, ees, mine, so, g1), i5, i6, w7, or, sm)
    case True{} False{}:
      put_4(Li.stay(b, On.quick()), s, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, s, c, y, C, Y, O, z0, z1, z3, ds, rest, sold, b, low, n, w, Sc.waits_4(tm, late, codes, t, Cu.Kt{s, c, k, y, p, tn}, z0, z1, z3, Lo.tail(ds), rest, sold, C, Y, O, b, low, n, so, g2), Be.in_held(rs, On.quick(), most, okI, N, qs, Cs, Es, W, lag, s, Tu.tally(rest, Tu.Of{4n}), b, low, n, mine, Lo.not_lt(s, 30n, g2), top, ht, h5s, h4s), i5, i6, w7, or, sm)

def vis_4.b(b: Li.Pos, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R: Nat, +top: Nat, +most: Nat, +k: Nat, +p: U32, +tn: Nat, +sum: Nat, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), most, True{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ta.pages_fine(ro, ro, On.slow(), 35n, True{})), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +ht: T.Le(lag, Nat.add(top, N)), +ees: T.Le(Es, Nat.mul(5n, qs)), +h5s: T.Le(Nat.mul(most, N), Nat.mul(5n, qs)), +h4s: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(35n, qs), Cs)), +eec: T.Le(Ec, Nat.mul(5n, qc)), +h5c: T.Le(Nat.mul(most, N), Nat.mul(5n, qc)), +h4c: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(35n, qc), Cc)), +eey: T.Le(Ey, Nat.mul(5n, qy)), +h5y: T.Le(Nat.mul(most, N), Nat.mul(5n, qy)), +h4y: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(35n, qy), Cy)), +s: Nat, +c: Nat, +y: Nat, +C: On.Bt, +Y: On.Bt, +O: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +low: U32, +n: Nat, +w: {Nat.is_eq(n, 60n) == False{} : Bool}, inv: Inv(St{s, c, y, On.Bt{b, low, n}, C, Y, O, z0, z1, z3, ds, Con{4n, rest}, sold}, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum)) -> Vis(4n, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, s, c, y, On.Bt{b, low, n}, C, Y, O, z0, z1, z3, ds, rest, sold):
  match b:
    case Li.P0{}:
      (+mine, r1) = inv
      (i5, r2) = r1
      (i6, r3) = r2
      (w7, r4) = r3
      (or, sm) = r4
      +l = {Lo.lt_of(n, in_dry(rs, N, qs, Cs, Es, W, lag, s, 1n+Tu.tally(rest, Tu.Of{4n}), low, n, mine), w) : {Nat.is_lt(n, 60n) == True{} : Bool}}
      dry_4(Nat.is_eq(1n+n, 60n), tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, okI, iI, jI, okO, iO, jO, ht, ees, h5s, h4s, eec, h5c, h4c, eey, h5y, h4y, s, c, y, C, Y, O, z0, z1, z3, ds, rest, sold, low, n, {==}, l, w, (mine, (i5, (i6, (w7, (or, sm))))))
    case Li.P1{+h0}:
      (i4, r1) = inv
      (i5, r2) = r1
      (i6, r3) = r2
      (w7, r4) = r3
      (or, sm) = r4
      wet_4(Li.at_end(Li.P1{h0}, On.quick()), Nat.is_lt(s, 30n), tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, okI, iI, jI, okO, iO, jO, ht, ees, h5s, h4s, eec, h5c, h4c, eey, h5y, h4y, s, c, y, C, Y, O, z0, z1, z3, ds, rest, sold, Li.P1{h0}, low, n, {==}, w, i4, i5, i6, w7, or, sm, {==}, {==})
    case Li.P2{+h0, +h1}:
      (i4, r1) = inv
      (i5, r2) = r1
      (i6, r3) = r2
      (w7, r4) = r3
      (or, sm) = r4
      wet_4(Li.at_end(Li.P2{h0, h1}, On.quick()), Nat.is_lt(s, 30n), tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, okI, iI, jI, okO, iO, jO, ht, ees, h5s, h4s, eec, h5c, h4c, eey, h5y, h4y, s, c, y, C, Y, O, z0, z1, z3, ds, rest, sold, Li.P2{h0, h1}, low, n, {==}, w, i4, i5, i6, w7, or, sm, {==}, {==})
    case Li.P3{+h0, +h1, +h2}:
      (i4, r1) = inv
      (i5, r2) = r1
      (i6, r3) = r2
      (w7, r4) = r3
      (or, sm) = r4
      wet_4(Li.at_end(Li.P3{h0, h1, h2}, On.quick()), Nat.is_lt(s, 30n), tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, okI, iI, jI, okO, iO, jO, ht, ees, h5s, h4s, eec, h5c, h4c, eey, h5y, h4y, s, c, y, C, Y, O, z0, z1, z3, ds, rest, sold, Li.P3{h0, h1, h2}, low, n, {==}, w, i4, i5, i6, w7, or, sm, {==}, {==})

def awake_4(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R: Nat, +top: Nat, +most: Nat, +k: Nat, +p: U32, +tn: Nat, +sum: Nat, +s: Nat, +c: Nat, +y: Nat, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +O: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +n: Nat, +e: {Lo.nap(S) == n : Nat}, inv: Inv(St{s, c, y, S, C, Y, O, z0, z1, z3, ds, Con{4n, rest}, sold}, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum)) -> {Nat.is_eq(n, 60n) == False{} : Bool}:
  (i4, r1) = inv
  (i5, r2) = r1
  (i6, r3) = r2
  (w7, r4) = r3
  (or, sm) = r4
  %e : {Nat.is_eq(_, 60n) == False{} : Bool}
  Or.own_4(ds, rest, Lo.nap(S), Lo.nap(C), Lo.nap(Y), Lo.nap(O), or)

def vis_4(S: On.Bt, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R: Nat, +top: Nat, +most: Nat, +k: Nat, +p: U32, +tn: Nat, +sum: Nat, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), most, True{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ta.pages_fine(ro, ro, On.slow(), 35n, True{})), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +ht: T.Le(lag, Nat.add(top, N)), +ees: T.Le(Es, Nat.mul(5n, qs)), +h5s: T.Le(Nat.mul(most, N), Nat.mul(5n, qs)), +h4s: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(35n, qs), Cs)), +eec: T.Le(Ec, Nat.mul(5n, qc)), +h5c: T.Le(Nat.mul(most, N), Nat.mul(5n, qc)), +h4c: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(35n, qc), Cc)), +eey: T.Le(Ey, Nat.mul(5n, qy)), +h5y: T.Le(Nat.mul(most, N), Nat.mul(5n, qy)), +h4y: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(35n, qy), Cy)), +s: Nat, +c: Nat, +y: Nat, +C: On.Bt, +Y: On.Bt, +O: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +inv: Inv(St{s, c, y, S, C, Y, O, z0, z1, z3, ds, Con{4n, rest}, sold}, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum)) -> Vis(4n, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, s, c, y, S, C, Y, O, z0, z1, z3, ds, rest, sold):
  match S:
    case On.Bt{+b, +low, +n}:
      vis_4.b(b, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, okI, iI, jI, okO, iO, jO, ht, ees, h5s, h4s, eec, h5c, h4c, eey, h5y, h4y, s, c, y, C, Y, O, z0, z1, z3, ds, rest, sold, low, n, awake_4(tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, s, c, y, On.Bt{b, low, n}, C, Y, O, z0, z1, z3, ds, rest, sold, n, {==}, inv), inv)

def dry_5(e: Bool, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R: Nat, +top: Nat, +most: Nat, +k: Nat, +p: U32, +tn: Nat, +sum: Nat, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), most, True{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ta.pages_fine(ro, ro, On.slow(), 35n, True{})), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +ht: T.Le(lag, Nat.add(top, N)), +ees: T.Le(Es, Nat.mul(5n, qs)), +h5s: T.Le(Nat.mul(most, N), Nat.mul(5n, qs)), +h4s: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(35n, qs), Cs)), +eec: T.Le(Ec, Nat.mul(5n, qc)), +h5c: T.Le(Nat.mul(most, N), Nat.mul(5n, qc)), +h4c: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(35n, qc), Cc)), +eey: T.Le(Ey, Nat.mul(5n, qy)), +h5y: T.Le(Nat.mul(most, N), Nat.mul(5n, qy)), +h4y: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(35n, qy), Cy)), +s: Nat, +c: Nat, +y: Nat, +S: On.Bt, +Y: On.Bt, +O: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +low: U32, +n: Nat, +g: {Nat.is_eq(1n+n, 60n) == e : Bool}, +l: {Nat.is_lt(n, 60n) == True{} : Bool}, +w: {Nat.is_eq(n, 60n) == False{} : Bool}, inv: Inv(St{s, c, y, S, On.Bt{Li.P0{}, low, n}, Y, O, z0, z1, z3, ds, Con{5n, rest}, sold}, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum)) -> Vis(5n, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, s, c, y, S, On.Bt{Li.P0{}, low, n}, Y, O, z0, z1, z3, ds, rest, sold):
  match e:
    case False{}:
      (i4, r1) = inv
      (i5, r2) = r1
      (i6, r3) = r2
      (w7, r4) = r3
      (or, sm) = r4
      (St{s, c, y, S, On.Bt{Li.P0{}, M.one(), 1n+n}, Y, O, z0, z1, z3, 5n <> ds, rest, sold}, (Sc.idle_5(tm, late, codes, t, Cu.Kt{s, c, k, y, p, tn}, z0, z1, z3, Lo.tail(ds), rest, sold, S, Y, O, low, n, l, g), ((i4, (In.in_nap(rs, N, qc, Cc, Ec, W, lag, c, Tu.tally(rest, Tu.Of{5n}), low, n, 1n+n, eec, i5, iI, jI, Lo.lt_le(n, 60n, l)), (i6, (w7, (Or.ord_same(5n <> ds, rest, Lo.nap(S), n, Lo.nap(Y), Lo.nap(O), Lo.nap(S), 1n+n, Lo.nap(Y), Lo.nap(O), {==}, Lo.off_two(Nat.is_eq(n, 60n), Nat.is_eq(1n+n, 60n), w, g), {==}, {==}, Or.ord_go(5n, ds, rest, Lo.nap(S), n, Lo.nap(Y), Lo.nap(O), or)), sm))))), {==})))
    case True{}:
      (i4, r1) = inv
      (i5, r2) = r1
      (i6, r3) = r2
      (w7, r4) = r3
      (or, sm) = r4
      (St{s, c, y, S, On.Bt{Li.P0{}, M.one(), 1n+n}, Y, O, z0, z1, z3, ds, M.swap(rest), sold}, (Sc.sleep_5(tm, late, codes, t, Cu.Kt{s, c, k, y, p, tn}, z0, z1, z3, Lo.tail(ds), rest, sold, S, Y, O, low, n, l, g), ((in_swap(4n, rest, S, rs, N, qs, Cs, Es, W, lag, s, i4), (in_swap(5n, rest, On.Bt{Li.P0{}, M.one(), 1n+n}, rs, N, qc, Cc, Ec, W, lag, c, In.in_nap(rs, N, qc, Cc, Ec, W, lag, c, Tu.tally(rest, Tu.Of{5n}), low, n, 1n+n, eec, i5, iI, jI, Lo.lt_le(n, 60n, l))), (in_swap(6n, rest, Y, rs, N, qy, Cy, Ey, W, lag, y, i6), (way_swap(rest, O, ro, R, w7), (Or.ord_nap_5(ds, rest, Lo.nap(S), n, Lo.nap(Y), Lo.nap(O), 1n+n, g, w, or), sm))))), Tu.tally_swap(rest, Tu.Each{}))))

def put_5(+v: Li.Slid, +a2: Nat, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R: Nat, +top: Nat, +most: Nat, +k: Nat, +p: U32, +tn: Nat, +sum: Nat, +s: Nat, +c: Nat, +y: Nat, +S: On.Bt, +Y: On.Bt, +O: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +w: {Nat.is_eq(n, 60n) == False{} : Bool},
  +e: {Sc.visit(tm, late, codes, t, 5n, Cu.work(Cu.Kt{s, c, k, y, p, tn}, S, On.Bt{b, low, n}, Y, O, z0, z1, z3, Lo.tail(ds), rest, sold)) == Cu.work(Cu.Kt{s, a2, k, y, p, tn}, S, Se.bt(v), Y, O, z0, z1, z3, 5n <> Lo.tail(ds), rest, sold) : G.Work}, new: In.In_s(v, rs, N, qc, Cc, Ec, W, lag, a2, Tu.tally(rest, Tu.Of{5n})), i4: Be.In_b(S, rs, N, qs, Cs, Es, W, lag, s, Tu.tally(rest, Tu.Of{4n})), i6: Be.In_b(Y, rs, N, qy, Cy, Ey, W, lag, y, Tu.tally(rest, Tu.Of{6n})), w7: Way(O, ro, R, Tu.tally(rest, Tu.Of{7n})), or: Or.Ord(ds, Con{5n, rest}, Lo.nap(S), n, Lo.nap(Y), Lo.nap(O)), sm: {Nat.add(sold, Lo.held(O)) == sum : Nat}) -> Vis(5n, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, s, c, y, S, On.Bt{b, low, n}, Y, O, z0, z1, z3, ds, rest, sold):
  (St{s, a2, y, S, Se.bt(v), Y, O, z0, z1, z3, 5n <> ds, rest, sold}, (e, ((i4, (slid_in(v, rs, N, qc, Cc, Ec, W, lag, a2, Tu.tally(rest, Tu.Of{5n}), new), (i6, (w7, (Or.ord_same(5n <> ds, rest, Lo.nap(S), n, Lo.nap(Y), Lo.nap(O), Lo.nap(S), Lo.nap(Se.bt(v)), Lo.nap(Y), Lo.nap(O), {==}, Lo.awake_slid(v, n, w), {==}, {==}, Or.ord_go(5n, ds, rest, Lo.nap(S), n, Lo.nap(Y), Lo.nap(O), or)), sm))))), {==})))

def wet_5(e1: Bool, e2: Bool, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R: Nat, +top: Nat, +most: Nat, +k: Nat, +p: U32, +tn: Nat, +sum: Nat, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), most, True{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ta.pages_fine(ro, ro, On.slow(), 35n, True{})), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +ht: T.Le(lag, Nat.add(top, N)), +ees: T.Le(Es, Nat.mul(5n, qs)), +h5s: T.Le(Nat.mul(most, N), Nat.mul(5n, qs)), +h4s: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(35n, qs), Cs)), +eec: T.Le(Ec, Nat.mul(5n, qc)), +h5c: T.Le(Nat.mul(most, N), Nat.mul(5n, qc)), +h4c: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(35n, qc), Cc)), +eey: T.Le(Ey, Nat.mul(5n, qy)), +h5y: T.Le(Nat.mul(most, N), Nat.mul(5n, qy)), +h4y: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(35n, qy), Cy)), +s: Nat, +c: Nat, +y: Nat, +S: On.Bt, +Y: On.Bt, +O: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +so: M.Yes(Li.some(b)), +w: {Nat.is_eq(n, 60n) == False{} : Bool}, +mine: In.In(rs, N, qc, Cc, Ec, W, lag, c, 1n+Tu.tally(rest, Tu.Of{5n}), b, low, n), i4: Be.In_b(S, rs, N, qs, Cs, Es, W, lag, s, Tu.tally(rest, Tu.Of{4n})), i6: Be.In_b(Y, rs, N, qy, Cy, Ey, W, lag, y, Tu.tally(rest, Tu.Of{6n})), w7: Way(O, ro, R, Tu.tally(rest, Tu.Of{7n})), or: Or.Ord(ds, Con{5n, rest}, Lo.nap(S), n, Lo.nap(Y), Lo.nap(O)), sm: {Nat.add(sold, Lo.held(O)) == sum : Nat},
  +g1: {Li.at_end(b, On.quick()) == e1 : Bool}, +g2: {Nat.is_lt(c, 30n) == e2 : Bool}) -> Vis(5n, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, s, c, y, S, On.Bt{b, low, n}, Y, O, z0, z1, z3, ds, rest, sold):
  match e1 e2:
    case False{} e2:
      put_5(Li.stay(b, On.quick()), c, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, s, c, y, S, Y, O, z0, z1, z3, ds, rest, sold, b, low, n, w, Sc.stays_5(tm, late, codes, t, Cu.Kt{s, c, k, y, p, tn}, z0, z1, z3, Lo.tail(ds), rest, sold, S, Y, O, b, low, n, so, g1), In.in_on(rs, On.quick(), most, okI, N, qc, Cc, Ec, W, lag, c, Tu.tally(rest, Tu.Of{5n}), b, low, n, eec, mine, g1), i4, i6, w7, or, sm)
    case True{} True{}:
      put_5(Li.pass(b, On.quick()), 1n+c, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, s, c, y, S, Y, O, z0, z1, z3, ds, rest, sold, b, low, n, w, Sc.goes_5(tm, late, codes, t, Cu.Kt{s, c, k, y, p, tn}, z0, z1, z3, Lo.tail(ds), rest, sold, S, Y, O, b, low, n, so, g1, two_in(rs, most, okI, N, qc, Cc, Ec, W, lag, c, 1n+Tu.tally(rest, Tu.Of{5n}), b, low, n, mine), g2), In.in_pass(rs, On.quick(), most, okI, N, qc, Cc, Ec, W, lag, c, Tu.tally(rest, Tu.Of{5n}), b, low, n, eec, mine, so, g1), i4, i6, w7, or, sm)
    case True{} False{}:
      put_5(Li.stay(b, On.quick()), c, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, s, c, y, S, Y, O, z0, z1, z3, ds, rest, sold, b, low, n, w, Sc.waits_5(tm, late, codes, t, Cu.Kt{s, c, k, y, p, tn}, z0, z1, z3, Lo.tail(ds), rest, sold, S, Y, O, b, low, n, so, g2), Be.in_held(rs, On.quick(), most, okI, N, qc, Cc, Ec, W, lag, c, Tu.tally(rest, Tu.Of{5n}), b, low, n, mine, Lo.not_lt(c, 30n, g2), top, ht, h5c, h4c), i4, i6, w7, or, sm)

def vis_5.b(b: Li.Pos, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R: Nat, +top: Nat, +most: Nat, +k: Nat, +p: U32, +tn: Nat, +sum: Nat, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), most, True{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ta.pages_fine(ro, ro, On.slow(), 35n, True{})), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +ht: T.Le(lag, Nat.add(top, N)), +ees: T.Le(Es, Nat.mul(5n, qs)), +h5s: T.Le(Nat.mul(most, N), Nat.mul(5n, qs)), +h4s: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(35n, qs), Cs)), +eec: T.Le(Ec, Nat.mul(5n, qc)), +h5c: T.Le(Nat.mul(most, N), Nat.mul(5n, qc)), +h4c: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(35n, qc), Cc)), +eey: T.Le(Ey, Nat.mul(5n, qy)), +h5y: T.Le(Nat.mul(most, N), Nat.mul(5n, qy)), +h4y: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(35n, qy), Cy)), +s: Nat, +c: Nat, +y: Nat, +S: On.Bt, +Y: On.Bt, +O: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +low: U32, +n: Nat, +w: {Nat.is_eq(n, 60n) == False{} : Bool}, inv: Inv(St{s, c, y, S, On.Bt{b, low, n}, Y, O, z0, z1, z3, ds, Con{5n, rest}, sold}, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum)) -> Vis(5n, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, s, c, y, S, On.Bt{b, low, n}, Y, O, z0, z1, z3, ds, rest, sold):
  match b:
    case Li.P0{}:
      (i4, r1) = inv
      (+mine, r2) = r1
      (i6, r3) = r2
      (w7, r4) = r3
      (or, sm) = r4
      +l = {Lo.lt_of(n, in_dry(rs, N, qc, Cc, Ec, W, lag, c, 1n+Tu.tally(rest, Tu.Of{5n}), low, n, mine), w) : {Nat.is_lt(n, 60n) == True{} : Bool}}
      dry_5(Nat.is_eq(1n+n, 60n), tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, okI, iI, jI, okO, iO, jO, ht, ees, h5s, h4s, eec, h5c, h4c, eey, h5y, h4y, s, c, y, S, Y, O, z0, z1, z3, ds, rest, sold, low, n, {==}, l, w, (i4, (mine, (i6, (w7, (or, sm))))))
    case Li.P1{+h0}:
      (i4, r1) = inv
      (i5, r2) = r1
      (i6, r3) = r2
      (w7, r4) = r3
      (or, sm) = r4
      wet_5(Li.at_end(Li.P1{h0}, On.quick()), Nat.is_lt(c, 30n), tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, okI, iI, jI, okO, iO, jO, ht, ees, h5s, h4s, eec, h5c, h4c, eey, h5y, h4y, s, c, y, S, Y, O, z0, z1, z3, ds, rest, sold, Li.P1{h0}, low, n, {==}, w, i5, i4, i6, w7, or, sm, {==}, {==})
    case Li.P2{+h0, +h1}:
      (i4, r1) = inv
      (i5, r2) = r1
      (i6, r3) = r2
      (w7, r4) = r3
      (or, sm) = r4
      wet_5(Li.at_end(Li.P2{h0, h1}, On.quick()), Nat.is_lt(c, 30n), tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, okI, iI, jI, okO, iO, jO, ht, ees, h5s, h4s, eec, h5c, h4c, eey, h5y, h4y, s, c, y, S, Y, O, z0, z1, z3, ds, rest, sold, Li.P2{h0, h1}, low, n, {==}, w, i5, i4, i6, w7, or, sm, {==}, {==})
    case Li.P3{+h0, +h1, +h2}:
      (i4, r1) = inv
      (i5, r2) = r1
      (i6, r3) = r2
      (w7, r4) = r3
      (or, sm) = r4
      wet_5(Li.at_end(Li.P3{h0, h1, h2}, On.quick()), Nat.is_lt(c, 30n), tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, okI, iI, jI, okO, iO, jO, ht, ees, h5s, h4s, eec, h5c, h4c, eey, h5y, h4y, s, c, y, S, Y, O, z0, z1, z3, ds, rest, sold, Li.P3{h0, h1, h2}, low, n, {==}, w, i5, i4, i6, w7, or, sm, {==}, {==})

def awake_5(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R: Nat, +top: Nat, +most: Nat, +k: Nat, +p: U32, +tn: Nat, +sum: Nat, +s: Nat, +c: Nat, +y: Nat, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +O: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +n: Nat, +e: {Lo.nap(C) == n : Nat}, inv: Inv(St{s, c, y, S, C, Y, O, z0, z1, z3, ds, Con{5n, rest}, sold}, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum)) -> {Nat.is_eq(n, 60n) == False{} : Bool}:
  (i4, r1) = inv
  (i5, r2) = r1
  (i6, r3) = r2
  (w7, r4) = r3
  (or, sm) = r4
  %e : {Nat.is_eq(_, 60n) == False{} : Bool}
  Or.own_5(ds, rest, Lo.nap(S), Lo.nap(C), Lo.nap(Y), Lo.nap(O), or)

def vis_5(C: On.Bt, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R: Nat, +top: Nat, +most: Nat, +k: Nat, +p: U32, +tn: Nat, +sum: Nat, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), most, True{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ta.pages_fine(ro, ro, On.slow(), 35n, True{})), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +ht: T.Le(lag, Nat.add(top, N)), +ees: T.Le(Es, Nat.mul(5n, qs)), +h5s: T.Le(Nat.mul(most, N), Nat.mul(5n, qs)), +h4s: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(35n, qs), Cs)), +eec: T.Le(Ec, Nat.mul(5n, qc)), +h5c: T.Le(Nat.mul(most, N), Nat.mul(5n, qc)), +h4c: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(35n, qc), Cc)), +eey: T.Le(Ey, Nat.mul(5n, qy)), +h5y: T.Le(Nat.mul(most, N), Nat.mul(5n, qy)), +h4y: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(35n, qy), Cy)), +s: Nat, +c: Nat, +y: Nat, +S: On.Bt, +Y: On.Bt, +O: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +inv: Inv(St{s, c, y, S, C, Y, O, z0, z1, z3, ds, Con{5n, rest}, sold}, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum)) -> Vis(5n, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, s, c, y, S, C, Y, O, z0, z1, z3, ds, rest, sold):
  match C:
    case On.Bt{+b, +low, +n}:
      vis_5.b(b, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, okI, iI, jI, okO, iO, jO, ht, ees, h5s, h4s, eec, h5c, h4c, eey, h5y, h4y, s, c, y, S, Y, O, z0, z1, z3, ds, rest, sold, low, n, awake_5(tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, s, c, y, S, On.Bt{b, low, n}, Y, O, z0, z1, z3, ds, rest, sold, n, {==}, inv), inv)

def dry_6(e: Bool, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R: Nat, +top: Nat, +most: Nat, +k: Nat, +p: U32, +tn: Nat, +sum: Nat, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), most, True{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ta.pages_fine(ro, ro, On.slow(), 35n, True{})), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +ht: T.Le(lag, Nat.add(top, N)), +ees: T.Le(Es, Nat.mul(5n, qs)), +h5s: T.Le(Nat.mul(most, N), Nat.mul(5n, qs)), +h4s: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(35n, qs), Cs)), +eec: T.Le(Ec, Nat.mul(5n, qc)), +h5c: T.Le(Nat.mul(most, N), Nat.mul(5n, qc)), +h4c: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(35n, qc), Cc)), +eey: T.Le(Ey, Nat.mul(5n, qy)), +h5y: T.Le(Nat.mul(most, N), Nat.mul(5n, qy)), +h4y: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(35n, qy), Cy)), +s: Nat, +c: Nat, +y: Nat, +S: On.Bt, +C: On.Bt, +O: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +low: U32, +n: Nat, +g: {Nat.is_eq(1n+n, 60n) == e : Bool}, +l: {Nat.is_lt(n, 60n) == True{} : Bool}, +w: {Nat.is_eq(n, 60n) == False{} : Bool}, inv: Inv(St{s, c, y, S, C, On.Bt{Li.P0{}, low, n}, O, z0, z1, z3, ds, Con{6n, rest}, sold}, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum)) -> Vis(6n, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, s, c, y, S, C, On.Bt{Li.P0{}, low, n}, O, z0, z1, z3, ds, rest, sold):
  match e:
    case False{}:
      (i4, r1) = inv
      (i5, r2) = r1
      (i6, r3) = r2
      (w7, r4) = r3
      (or, sm) = r4
      (St{s, c, y, S, C, On.Bt{Li.P0{}, M.one(), 1n+n}, O, z0, z1, z3, 6n <> ds, rest, sold}, (Sc.idle_6(tm, late, codes, t, Cu.Kt{s, c, k, y, p, tn}, z0, z1, z3, Lo.tail(ds), rest, sold, S, C, O, low, n, l, g), ((i4, (i5, (In.in_nap(rs, N, qy, Cy, Ey, W, lag, y, Tu.tally(rest, Tu.Of{6n}), low, n, 1n+n, eey, i6, iI, jI, Lo.lt_le(n, 60n, l)), (w7, (Or.ord_same(6n <> ds, rest, Lo.nap(S), Lo.nap(C), n, Lo.nap(O), Lo.nap(S), Lo.nap(C), 1n+n, Lo.nap(O), {==}, {==}, Lo.off_two(Nat.is_eq(n, 60n), Nat.is_eq(1n+n, 60n), w, g), {==}, Or.ord_go(6n, ds, rest, Lo.nap(S), Lo.nap(C), n, Lo.nap(O), or)), sm))))), {==})))
    case True{}:
      (i4, r1) = inv
      (i5, r2) = r1
      (i6, r3) = r2
      (w7, r4) = r3
      (or, sm) = r4
      (St{s, c, y, S, C, On.Bt{Li.P0{}, M.one(), 1n+n}, O, z0, z1, z3, ds, M.swap(rest), sold}, (Sc.sleep_6(tm, late, codes, t, Cu.Kt{s, c, k, y, p, tn}, z0, z1, z3, Lo.tail(ds), rest, sold, S, C, O, low, n, l, g), ((in_swap(4n, rest, S, rs, N, qs, Cs, Es, W, lag, s, i4), (in_swap(5n, rest, C, rs, N, qc, Cc, Ec, W, lag, c, i5), (in_swap(6n, rest, On.Bt{Li.P0{}, M.one(), 1n+n}, rs, N, qy, Cy, Ey, W, lag, y, In.in_nap(rs, N, qy, Cy, Ey, W, lag, y, Tu.tally(rest, Tu.Of{6n}), low, n, 1n+n, eey, i6, iI, jI, Lo.lt_le(n, 60n, l))), (way_swap(rest, O, ro, R, w7), (Or.ord_nap_6(ds, rest, Lo.nap(S), Lo.nap(C), n, Lo.nap(O), 1n+n, g, w, or), sm))))), Tu.tally_swap(rest, Tu.Each{}))))

def put_6(+v: Li.Slid, +a2: Nat, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R: Nat, +top: Nat, +most: Nat, +k: Nat, +p: U32, +tn: Nat, +sum: Nat, +s: Nat, +c: Nat, +y: Nat, +S: On.Bt, +C: On.Bt, +O: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +w: {Nat.is_eq(n, 60n) == False{} : Bool},
  +e: {Sc.visit(tm, late, codes, t, 6n, Cu.work(Cu.Kt{s, c, k, y, p, tn}, S, C, On.Bt{b, low, n}, O, z0, z1, z3, Lo.tail(ds), rest, sold)) == Cu.work(Cu.Kt{s, c, k, a2, p, tn}, S, C, Se.bt(v), O, z0, z1, z3, 6n <> Lo.tail(ds), rest, sold) : G.Work}, new: In.In_s(v, rs, N, qy, Cy, Ey, W, lag, a2, Tu.tally(rest, Tu.Of{6n})), i4: Be.In_b(S, rs, N, qs, Cs, Es, W, lag, s, Tu.tally(rest, Tu.Of{4n})), i5: Be.In_b(C, rs, N, qc, Cc, Ec, W, lag, c, Tu.tally(rest, Tu.Of{5n})), w7: Way(O, ro, R, Tu.tally(rest, Tu.Of{7n})), or: Or.Ord(ds, Con{6n, rest}, Lo.nap(S), Lo.nap(C), n, Lo.nap(O)), sm: {Nat.add(sold, Lo.held(O)) == sum : Nat}) -> Vis(6n, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, s, c, y, S, C, On.Bt{b, low, n}, O, z0, z1, z3, ds, rest, sold):
  (St{s, c, a2, S, C, Se.bt(v), O, z0, z1, z3, 6n <> ds, rest, sold}, (e, ((i4, (i5, (slid_in(v, rs, N, qy, Cy, Ey, W, lag, a2, Tu.tally(rest, Tu.Of{6n}), new), (w7, (Or.ord_same(6n <> ds, rest, Lo.nap(S), Lo.nap(C), n, Lo.nap(O), Lo.nap(S), Lo.nap(C), Lo.nap(Se.bt(v)), Lo.nap(O), {==}, {==}, Lo.awake_slid(v, n, w), {==}, Or.ord_go(6n, ds, rest, Lo.nap(S), Lo.nap(C), n, Lo.nap(O), or)), sm))))), {==})))

def wet_6(e1: Bool, e2: Bool, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R: Nat, +top: Nat, +most: Nat, +k: Nat, +p: U32, +tn: Nat, +sum: Nat, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), most, True{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ta.pages_fine(ro, ro, On.slow(), 35n, True{})), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +ht: T.Le(lag, Nat.add(top, N)), +ees: T.Le(Es, Nat.mul(5n, qs)), +h5s: T.Le(Nat.mul(most, N), Nat.mul(5n, qs)), +h4s: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(35n, qs), Cs)), +eec: T.Le(Ec, Nat.mul(5n, qc)), +h5c: T.Le(Nat.mul(most, N), Nat.mul(5n, qc)), +h4c: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(35n, qc), Cc)), +eey: T.Le(Ey, Nat.mul(5n, qy)), +h5y: T.Le(Nat.mul(most, N), Nat.mul(5n, qy)), +h4y: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(35n, qy), Cy)), +s: Nat, +c: Nat, +y: Nat, +S: On.Bt, +C: On.Bt, +O: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +so: M.Yes(Li.some(b)), +w: {Nat.is_eq(n, 60n) == False{} : Bool}, +mine: In.In(rs, N, qy, Cy, Ey, W, lag, y, 1n+Tu.tally(rest, Tu.Of{6n}), b, low, n), i4: Be.In_b(S, rs, N, qs, Cs, Es, W, lag, s, Tu.tally(rest, Tu.Of{4n})), i5: Be.In_b(C, rs, N, qc, Cc, Ec, W, lag, c, Tu.tally(rest, Tu.Of{5n})), w7: Way(O, ro, R, Tu.tally(rest, Tu.Of{7n})), or: Or.Ord(ds, Con{6n, rest}, Lo.nap(S), Lo.nap(C), n, Lo.nap(O)), sm: {Nat.add(sold, Lo.held(O)) == sum : Nat},
  +g1: {Li.at_end(b, On.quick()) == e1 : Bool}, +g2: {Nat.is_lt(y, 30n) == e2 : Bool}) -> Vis(6n, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, s, c, y, S, C, On.Bt{b, low, n}, O, z0, z1, z3, ds, rest, sold):
  match e1 e2:
    case False{} e2:
      put_6(Li.stay(b, On.quick()), y, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, s, c, y, S, C, O, z0, z1, z3, ds, rest, sold, b, low, n, w, Sc.stays_6(tm, late, codes, t, Cu.Kt{s, c, k, y, p, tn}, z0, z1, z3, Lo.tail(ds), rest, sold, S, C, O, b, low, n, so, g1), In.in_on(rs, On.quick(), most, okI, N, qy, Cy, Ey, W, lag, y, Tu.tally(rest, Tu.Of{6n}), b, low, n, eey, mine, g1), i4, i5, w7, or, sm)
    case True{} True{}:
      put_6(Li.pass(b, On.quick()), 1n+y, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, s, c, y, S, C, O, z0, z1, z3, ds, rest, sold, b, low, n, w, Sc.goes_6(tm, late, codes, t, Cu.Kt{s, c, k, y, p, tn}, z0, z1, z3, Lo.tail(ds), rest, sold, S, C, O, b, low, n, so, g1, two_in(rs, most, okI, N, qy, Cy, Ey, W, lag, y, 1n+Tu.tally(rest, Tu.Of{6n}), b, low, n, mine), g2), In.in_pass(rs, On.quick(), most, okI, N, qy, Cy, Ey, W, lag, y, Tu.tally(rest, Tu.Of{6n}), b, low, n, eey, mine, so, g1), i4, i5, w7, or, sm)
    case True{} False{}:
      put_6(Li.stay(b, On.quick()), y, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, s, c, y, S, C, O, z0, z1, z3, ds, rest, sold, b, low, n, w, Sc.waits_6(tm, late, codes, t, Cu.Kt{s, c, k, y, p, tn}, z0, z1, z3, Lo.tail(ds), rest, sold, S, C, O, b, low, n, so, g2), Be.in_held(rs, On.quick(), most, okI, N, qy, Cy, Ey, W, lag, y, Tu.tally(rest, Tu.Of{6n}), b, low, n, mine, Lo.not_lt(y, 30n, g2), top, ht, h5y, h4y), i4, i5, w7, or, sm)

def vis_6.b(b: Li.Pos, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R: Nat, +top: Nat, +most: Nat, +k: Nat, +p: U32, +tn: Nat, +sum: Nat, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), most, True{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ta.pages_fine(ro, ro, On.slow(), 35n, True{})), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +ht: T.Le(lag, Nat.add(top, N)), +ees: T.Le(Es, Nat.mul(5n, qs)), +h5s: T.Le(Nat.mul(most, N), Nat.mul(5n, qs)), +h4s: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(35n, qs), Cs)), +eec: T.Le(Ec, Nat.mul(5n, qc)), +h5c: T.Le(Nat.mul(most, N), Nat.mul(5n, qc)), +h4c: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(35n, qc), Cc)), +eey: T.Le(Ey, Nat.mul(5n, qy)), +h5y: T.Le(Nat.mul(most, N), Nat.mul(5n, qy)), +h4y: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(35n, qy), Cy)), +s: Nat, +c: Nat, +y: Nat, +S: On.Bt, +C: On.Bt, +O: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +low: U32, +n: Nat, +w: {Nat.is_eq(n, 60n) == False{} : Bool}, inv: Inv(St{s, c, y, S, C, On.Bt{b, low, n}, O, z0, z1, z3, ds, Con{6n, rest}, sold}, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum)) -> Vis(6n, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, s, c, y, S, C, On.Bt{b, low, n}, O, z0, z1, z3, ds, rest, sold):
  match b:
    case Li.P0{}:
      (i4, r1) = inv
      (i5, r2) = r1
      (+mine, r3) = r2
      (w7, r4) = r3
      (or, sm) = r4
      +l = {Lo.lt_of(n, in_dry(rs, N, qy, Cy, Ey, W, lag, y, 1n+Tu.tally(rest, Tu.Of{6n}), low, n, mine), w) : {Nat.is_lt(n, 60n) == True{} : Bool}}
      dry_6(Nat.is_eq(1n+n, 60n), tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, okI, iI, jI, okO, iO, jO, ht, ees, h5s, h4s, eec, h5c, h4c, eey, h5y, h4y, s, c, y, S, C, O, z0, z1, z3, ds, rest, sold, low, n, {==}, l, w, (i4, (i5, (mine, (w7, (or, sm))))))
    case Li.P1{+h0}:
      (i4, r1) = inv
      (i5, r2) = r1
      (i6, r3) = r2
      (w7, r4) = r3
      (or, sm) = r4
      wet_6(Li.at_end(Li.P1{h0}, On.quick()), Nat.is_lt(y, 30n), tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, okI, iI, jI, okO, iO, jO, ht, ees, h5s, h4s, eec, h5c, h4c, eey, h5y, h4y, s, c, y, S, C, O, z0, z1, z3, ds, rest, sold, Li.P1{h0}, low, n, {==}, w, i6, i4, i5, w7, or, sm, {==}, {==})
    case Li.P2{+h0, +h1}:
      (i4, r1) = inv
      (i5, r2) = r1
      (i6, r3) = r2
      (w7, r4) = r3
      (or, sm) = r4
      wet_6(Li.at_end(Li.P2{h0, h1}, On.quick()), Nat.is_lt(y, 30n), tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, okI, iI, jI, okO, iO, jO, ht, ees, h5s, h4s, eec, h5c, h4c, eey, h5y, h4y, s, c, y, S, C, O, z0, z1, z3, ds, rest, sold, Li.P2{h0, h1}, low, n, {==}, w, i6, i4, i5, w7, or, sm, {==}, {==})
    case Li.P3{+h0, +h1, +h2}:
      (i4, r1) = inv
      (i5, r2) = r1
      (i6, r3) = r2
      (w7, r4) = r3
      (or, sm) = r4
      wet_6(Li.at_end(Li.P3{h0, h1, h2}, On.quick()), Nat.is_lt(y, 30n), tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, okI, iI, jI, okO, iO, jO, ht, ees, h5s, h4s, eec, h5c, h4c, eey, h5y, h4y, s, c, y, S, C, O, z0, z1, z3, ds, rest, sold, Li.P3{h0, h1, h2}, low, n, {==}, w, i6, i4, i5, w7, or, sm, {==}, {==})

def awake_6(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R: Nat, +top: Nat, +most: Nat, +k: Nat, +p: U32, +tn: Nat, +sum: Nat, +s: Nat, +c: Nat, +y: Nat, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +O: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +n: Nat, +e: {Lo.nap(Y) == n : Nat}, inv: Inv(St{s, c, y, S, C, Y, O, z0, z1, z3, ds, Con{6n, rest}, sold}, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum)) -> {Nat.is_eq(n, 60n) == False{} : Bool}:
  (i4, r1) = inv
  (i5, r2) = r1
  (i6, r3) = r2
  (w7, r4) = r3
  (or, sm) = r4
  %e : {Nat.is_eq(_, 60n) == False{} : Bool}
  Or.own_6(ds, rest, Lo.nap(S), Lo.nap(C), Lo.nap(Y), Lo.nap(O), or)

def vis_6(Y: On.Bt, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R: Nat, +top: Nat, +most: Nat, +k: Nat, +p: U32, +tn: Nat, +sum: Nat, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), most, True{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ta.pages_fine(ro, ro, On.slow(), 35n, True{})), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +ht: T.Le(lag, Nat.add(top, N)), +ees: T.Le(Es, Nat.mul(5n, qs)), +h5s: T.Le(Nat.mul(most, N), Nat.mul(5n, qs)), +h4s: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(35n, qs), Cs)), +eec: T.Le(Ec, Nat.mul(5n, qc)), +h5c: T.Le(Nat.mul(most, N), Nat.mul(5n, qc)), +h4c: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(35n, qc), Cc)), +eey: T.Le(Ey, Nat.mul(5n, qy)), +h5y: T.Le(Nat.mul(most, N), Nat.mul(5n, qy)), +h4y: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(35n, qy), Cy)), +s: Nat, +c: Nat, +y: Nat, +S: On.Bt, +C: On.Bt, +O: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +inv: Inv(St{s, c, y, S, C, Y, O, z0, z1, z3, ds, Con{6n, rest}, sold}, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum)) -> Vis(6n, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, s, c, y, S, C, Y, O, z0, z1, z3, ds, rest, sold):
  match Y:
    case On.Bt{+b, +low, +n}:
      vis_6.b(b, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, okI, iI, jI, okO, iO, jO, ht, ees, h5s, h4s, eec, h5c, h4c, eey, h5y, h4y, s, c, y, S, C, O, z0, z1, z3, ds, rest, sold, low, n, awake_6(tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, s, c, y, S, C, On.Bt{b, low, n}, O, z0, z1, z3, ds, rest, sold, n, {==}, inv), inv)

def dry_7(e: Bool, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R: Nat, +top: Nat, +most: Nat, +k: Nat, +p: U32, +tn: Nat, +sum: Nat, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), most, True{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ta.pages_fine(ro, ro, On.slow(), 35n, True{})), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +ht: T.Le(lag, Nat.add(top, N)), +ees: T.Le(Es, Nat.mul(5n, qs)), +h5s: T.Le(Nat.mul(most, N), Nat.mul(5n, qs)), +h4s: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(35n, qs), Cs)), +eec: T.Le(Ec, Nat.mul(5n, qc)), +h5c: T.Le(Nat.mul(most, N), Nat.mul(5n, qc)), +h4c: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(35n, qc), Cc)), +eey: T.Le(Ey, Nat.mul(5n, qy)), +h5y: T.Le(Nat.mul(most, N), Nat.mul(5n, qy)), +h4y: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(35n, qy), Cy)), +s: Nat, +c: Nat, +y: Nat, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +low: U32, +n: Nat, +g: {Nat.is_eq(1n+n, 60n) == e : Bool}, +l: {Nat.is_lt(n, 60n) == True{} : Bool}, +w: {Nat.is_eq(n, 60n) == False{} : Bool}, inv: Inv(St{s, c, y, S, C, Y, On.Bt{Li.P0{}, low, n}, z0, z1, z3, ds, Con{7n, rest}, sold}, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum)) -> Vis(7n, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, s, c, y, S, C, Y, On.Bt{Li.P0{}, low, n}, z0, z1, z3, ds, rest, sold):
  match e:
    case False{}:
      (i4, r1) = inv
      (i5, r2) = r1
      (i6, r3) = r2
      (w7, r4) = r3
      (or, sm) = r4
      (St{s, c, y, S, C, Y, On.Bt{Li.P0{}, M.one(), 1n+n}, z0, z1, z3, 7n <> ds, rest, sold}, (Sc.idle_7(tm, late, codes, t, Cu.Kt{s, c, k, y, p, tn}, z0, z1, z3, Lo.tail(ds), rest, sold, S, C, Y, low, n, l, g), ((i4, (i5, (i6, (way_none(ro, iO, jO, R, Tu.tally(rest, Tu.Of{7n}), 1n+n, Lo.lt_le(n, 60n, l)), (Or.ord_same(7n <> ds, rest, Lo.nap(S), Lo.nap(C), Lo.nap(Y), n, Lo.nap(S), Lo.nap(C), Lo.nap(Y), 1n+n, {==}, {==}, {==}, Lo.off_two(Nat.is_eq(n, 60n), Nat.is_eq(1n+n, 60n), w, g), Or.ord_go(7n, ds, rest, Lo.nap(S), Lo.nap(C), Lo.nap(Y), n, or)), sm))))), {==})))
    case True{}:
      (i4, r1) = inv
      (i5, r2) = r1
      (i6, r3) = r2
      (w7, r4) = r3
      (or, sm) = r4
      (St{s, c, y, S, C, Y, On.Bt{Li.P0{}, M.one(), 1n+n}, z0, z1, z3, ds, M.swap(rest), sold}, (Sc.sleep_7(tm, late, codes, t, Cu.Kt{s, c, k, y, p, tn}, z0, z1, z3, Lo.tail(ds), rest, sold, S, C, Y, low, n, l, g), ((in_swap(4n, rest, S, rs, N, qs, Cs, Es, W, lag, s, i4), (in_swap(5n, rest, C, rs, N, qc, Cc, Ec, W, lag, c, i5), (in_swap(6n, rest, Y, rs, N, qy, Cy, Ey, W, lag, y, i6), (way_none(ro, iO, jO, R, Tu.tally(M.swap(rest), Tu.Of{7n}), 1n+n, Lo.lt_le(n, 60n, l)), (Or.ord_nap_7(ds, rest, Lo.nap(S), Lo.nap(C), Lo.nap(Y), n, 1n+n, g, w, or), sm))))), Tu.tally_swap(rest, Tu.Each{}))))

def put_7(+v: Li.Slid, +sold2: Nat, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R: Nat, +top: Nat, +most: Nat, +k: Nat, +p: U32, +tn: Nat, +sum: Nat, +s: Nat, +c: Nat, +y: Nat, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +w: {Nat.is_eq(n, 60n) == False{} : Bool},
  +e: {Sc.visit(tm, late, codes, t, 7n, Cu.work(Cu.Kt{s, c, k, y, p, tn}, S, C, Y, On.Bt{b, low, n}, z0, z1, z3, Lo.tail(ds), rest, sold)) == Cu.work(Cu.Kt{s, c, k, y, p, tn}, S, C, Y, Se.bt(v), z0, z1, z3, 7n <> Lo.tail(ds), rest, sold2) : G.Work}, new: Way(Se.bt(v), ro, R, Tu.tally(rest, Tu.Of{7n})), i4: Be.In_b(S, rs, N, qs, Cs, Es, W, lag, s, Tu.tally(rest, Tu.Of{4n})), i5: Be.In_b(C, rs, N, qc, Cc, Ec, W, lag, c, Tu.tally(rest, Tu.Of{5n})), i6: Be.In_b(Y, rs, N, qy, Cy, Ey, W, lag, y, Tu.tally(rest, Tu.Of{6n})), or: Or.Ord(ds, Con{7n, rest}, Lo.nap(S), Lo.nap(C), Lo.nap(Y), n), sm: {Nat.add(sold2, Lo.held(Se.bt(v))) == sum : Nat}) -> Vis(7n, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, s, c, y, S, C, Y, On.Bt{b, low, n}, z0, z1, z3, ds, rest, sold):
  (St{s, c, y, S, C, Y, Se.bt(v), z0, z1, z3, 7n <> ds, rest, sold2}, (e, ((i4, (i5, (i6, (new, (Or.ord_same(7n <> ds, rest, Lo.nap(S), Lo.nap(C), Lo.nap(Y), n, Lo.nap(S), Lo.nap(C), Lo.nap(Y), Lo.nap(Se.bt(v)), {==}, {==}, {==}, Lo.awake_slid(v, n, w), Or.ord_go(7n, ds, rest, Lo.nap(S), Lo.nap(C), Lo.nap(Y), n, or)), sm))))), {==})))

def wet_7(e1: Bool, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R: Nat, +top: Nat, +most: Nat, +k: Nat, +p: U32, +tn: Nat, +sum: Nat, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), most, True{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ta.pages_fine(ro, ro, On.slow(), 35n, True{})), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +ht: T.Le(lag, Nat.add(top, N)), +ees: T.Le(Es, Nat.mul(5n, qs)), +h5s: T.Le(Nat.mul(most, N), Nat.mul(5n, qs)), +h4s: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(35n, qs), Cs)), +eec: T.Le(Ec, Nat.mul(5n, qc)), +h5c: T.Le(Nat.mul(most, N), Nat.mul(5n, qc)), +h4c: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(35n, qc), Cc)), +eey: T.Le(Ey, Nat.mul(5n, qy)), +h5y: T.Le(Nat.mul(most, N), Nat.mul(5n, qy)), +h4y: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(35n, qy), Cy)), +s: Nat, +c: Nat, +y: Nat, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +b: Li.Pos, +low: U32, +n: Nat, +so: M.Yes(Li.some(b)), +w: {Nat.is_eq(n, 60n) == False{} : Bool}, +mine: Way(On.Bt{b, low, n}, ro, R, 1n+Tu.tally(rest, Tu.Of{7n})), i4: Be.In_b(S, rs, N, qs, Cs, Es, W, lag, s, Tu.tally(rest, Tu.Of{4n})), i5: Be.In_b(C, rs, N, qc, Cc, Ec, W, lag, c, Tu.tally(rest, Tu.Of{5n})), i6: Be.In_b(Y, rs, N, qy, Cy, Ey, W, lag, y, Tu.tally(rest, Tu.Of{6n})), or: Or.Ord(ds, Con{7n, rest}, Lo.nap(S), Lo.nap(C), Lo.nap(Y), n), +sm: {Nat.add(sold, Li.count(b)) == sum : Nat},
  +g1: {Li.at_end(b, On.slow()) == e1 : Bool}) -> Vis(7n, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, s, c, y, S, C, Y, On.Bt{b, low, n}, z0, z1, z3, ds, rest, sold):
  match e1:
    case False{}:
      put_7(Li.stay(b, On.slow()), sold, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, s, c, y, S, C, Y, z0, z1, z3, ds, rest, sold, b, low, n, w, Sc.stays_7(tm, late, codes, t, Cu.Kt{s, c, k, y, p, tn}, z0, z1, z3, Lo.tail(ds), rest, sold, S, C, Y, b, low, n, so, g1), way_on(ro, okO, R, Tu.tally(rest, Tu.Of{7n}), b, low, n, mine, g1), i4, i5, i6, or, Lo.stay_sum(Li.stay(b, On.slow()), Li.count(b), sold, sum, In.stay_left(b, On.slow()), sm))
    case True{}:
      put_7(Li.pass(b, On.slow()), 1n+sold, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, s, c, y, S, C, Y, z0, z1, z3, ds, rest, sold, b, low, n, w, Sc.goes_7(tm, late, codes, t, Cu.Kt{s, c, k, y, p, tn}, z0, z1, z3, Lo.tail(ds), rest, sold, S, C, Y, b, low, n, so, g1, way_two(ro, okO, R, 1n+Tu.tally(rest, Tu.Of{7n}), b, low, n, mine)), way_pass(ro, okO, R, Tu.tally(rest, Tu.Of{7n}), b, low, n, mine, g1), i4, i5, i6, or, Lo.pass_sum(Li.pass(b, On.slow()), Li.count(b), sold, sum, In.full_count(b, so), In.pass_left(b, On.slow()), sm))

def vis_7.b(b: Li.Pos, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R: Nat, +top: Nat, +most: Nat, +k: Nat, +p: U32, +tn: Nat, +sum: Nat, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), most, True{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ta.pages_fine(ro, ro, On.slow(), 35n, True{})), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +ht: T.Le(lag, Nat.add(top, N)), +ees: T.Le(Es, Nat.mul(5n, qs)), +h5s: T.Le(Nat.mul(most, N), Nat.mul(5n, qs)), +h4s: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(35n, qs), Cs)), +eec: T.Le(Ec, Nat.mul(5n, qc)), +h5c: T.Le(Nat.mul(most, N), Nat.mul(5n, qc)), +h4c: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(35n, qc), Cc)), +eey: T.Le(Ey, Nat.mul(5n, qy)), +h5y: T.Le(Nat.mul(most, N), Nat.mul(5n, qy)), +h4y: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(35n, qy), Cy)), +s: Nat, +c: Nat, +y: Nat, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +low: U32, +n: Nat, +w: {Nat.is_eq(n, 60n) == False{} : Bool}, inv: Inv(St{s, c, y, S, C, Y, On.Bt{b, low, n}, z0, z1, z3, ds, Con{7n, rest}, sold}, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum)) -> Vis(7n, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, s, c, y, S, C, Y, On.Bt{b, low, n}, z0, z1, z3, ds, rest, sold):
  match b:
    case Li.P0{}:
      (i4, r1) = inv
      (i5, r2) = r1
      (i6, r3) = r2
      (+mine, r4) = r3
      (or, sm) = r4
      +l = {Lo.lt_of(n, way_dry(ro, R, 1n+Tu.tally(rest, Tu.Of{7n}), low, n, mine), w) : {Nat.is_lt(n, 60n) == True{} : Bool}}
      dry_7(Nat.is_eq(1n+n, 60n), tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, okI, iI, jI, okO, iO, jO, ht, ees, h5s, h4s, eec, h5c, h4c, eey, h5y, h4y, s, c, y, S, C, Y, z0, z1, z3, ds, rest, sold, low, n, {==}, l, w, (i4, (i5, (i6, (mine, (or, sm))))))
    case Li.P1{+h0}:
      (i4, r1) = inv
      (i5, r2) = r1
      (i6, r3) = r2
      (w7, r4) = r3
      (or, sm) = r4
      wet_7(Li.at_end(Li.P1{h0}, On.slow()), tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, okI, iI, jI, okO, iO, jO, ht, ees, h5s, h4s, eec, h5c, h4c, eey, h5y, h4y, s, c, y, S, C, Y, z0, z1, z3, ds, rest, sold, Li.P1{h0}, low, n, {==}, w, w7, i4, i5, i6, or, sm, {==})
    case Li.P2{+h0, +h1}:
      (i4, r1) = inv
      (i5, r2) = r1
      (i6, r3) = r2
      (w7, r4) = r3
      (or, sm) = r4
      wet_7(Li.at_end(Li.P2{h0, h1}, On.slow()), tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, okI, iI, jI, okO, iO, jO, ht, ees, h5s, h4s, eec, h5c, h4c, eey, h5y, h4y, s, c, y, S, C, Y, z0, z1, z3, ds, rest, sold, Li.P2{h0, h1}, low, n, {==}, w, w7, i4, i5, i6, or, sm, {==})
    case Li.P3{+h0, +h1, +h2}:
      (i4, r1) = inv
      (i5, r2) = r1
      (i6, r3) = r2
      (w7, r4) = r3
      (or, sm) = r4
      wet_7(Li.at_end(Li.P3{h0, h1, h2}, On.slow()), tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, okI, iI, jI, okO, iO, jO, ht, ees, h5s, h4s, eec, h5c, h4c, eey, h5y, h4y, s, c, y, S, C, Y, z0, z1, z3, ds, rest, sold, Li.P3{h0, h1, h2}, low, n, {==}, w, w7, i4, i5, i6, or, sm, {==})

def awake_7(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R: Nat, +top: Nat, +most: Nat, +k: Nat, +p: U32, +tn: Nat, +sum: Nat, +s: Nat, +c: Nat, +y: Nat, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +O: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +n: Nat, +e: {Lo.nap(O) == n : Nat}, inv: Inv(St{s, c, y, S, C, Y, O, z0, z1, z3, ds, Con{7n, rest}, sold}, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum)) -> {Nat.is_eq(n, 60n) == False{} : Bool}:
  (i4, r1) = inv
  (i5, r2) = r1
  (i6, r3) = r2
  (w7, r4) = r3
  (or, sm) = r4
  %e : {Nat.is_eq(_, 60n) == False{} : Bool}
  Or.own_7(ds, rest, Lo.nap(S), Lo.nap(C), Lo.nap(Y), Lo.nap(O), or)

def vis_7(O: On.Bt, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R: Nat, +top: Nat, +most: Nat, +k: Nat, +p: U32, +tn: Nat, +sum: Nat, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), most, True{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ta.pages_fine(ro, ro, On.slow(), 35n, True{})), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +ht: T.Le(lag, Nat.add(top, N)), +ees: T.Le(Es, Nat.mul(5n, qs)), +h5s: T.Le(Nat.mul(most, N), Nat.mul(5n, qs)), +h4s: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(35n, qs), Cs)), +eec: T.Le(Ec, Nat.mul(5n, qc)), +h5c: T.Le(Nat.mul(most, N), Nat.mul(5n, qc)), +h4c: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(35n, qc), Cc)), +eey: T.Le(Ey, Nat.mul(5n, qy)), +h5y: T.Le(Nat.mul(most, N), Nat.mul(5n, qy)), +h4y: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(35n, qy), Cy)), +s: Nat, +c: Nat, +y: Nat, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +inv: Inv(St{s, c, y, S, C, Y, O, z0, z1, z3, ds, Con{7n, rest}, sold}, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum)) -> Vis(7n, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, s, c, y, S, C, Y, O, z0, z1, z3, ds, rest, sold):
  match O:
    case On.Bt{+b, +low, +n}:
      vis_7.b(b, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, okI, iI, jI, okO, iO, jO, ht, ees, h5s, h4s, eec, h5c, h4c, eey, h5y, h4y, s, c, y, S, C, Y, z0, z1, z3, ds, rest, sold, low, n, awake_7(tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, s, c, y, S, C, Y, On.Bt{b, low, n}, z0, z1, z3, ds, rest, sold, n, {==}, inv), inv)

# ---- Whichever block is next ----

def not_0(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R: Nat, +top: Nat, +most: Nat, +k: Nat, +p: U32, +tn: Nat, +sum: Nat, +s: Nat, +c: Nat, +y: Nat, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +O: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, inv: Inv(St{s, c, y, S, C, Y, O, z0, z1, z3, ds, Con{0n, rest}, sold}, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum)) -> Empty:
  (i4, r1) = inv
  (i5, r2) = r1
  (i6, r3) = r2
  (w7, r4) = r3
  (or, sm) = r4
  (h4, u1) = or
  (h5, u2) = u1
  (h6, u3) = u2
  (h7, u4) = u3
  (h0, u5) = u4
  (hp, hr) = u5
  Po.in_range.at(Tu.tally(ds, Tu.Of{0n}), Tu.tally(rest, Tu.Of{0n}), h0)

def not_12(+j: Nat, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R: Nat, +top: Nat, +most: Nat, +k: Nat, +p: U32, +tn: Nat, +sum: Nat, +s: Nat, +c: Nat, +y: Nat, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +O: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, inv: Inv(St{s, c, y, S, C, Y, O, z0, z1, z3, ds, Con{12n+j, rest}, sold}, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum)) -> Empty:
  (i4, r1) = inv
  (i5, r2) = r1
  (i6, r3) = r2
  (w7, r4) = r3
  (or, sm) = r4
  (h4, u1) = or
  (h5, u2) = u1
  (h6, u3) = u2
  (h7, u4) = u3
  (h0, u5) = u4
  (hp, hr) = u5
  Po.in_range(12n+j, 12n, ds, rest, hp, A.zero_le(j))

def visits(i: Nat, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R: Nat, +top: Nat, +most: Nat, +k: Nat, +p: U32, +tn: Nat, +sum: Nat, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), most, True{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ta.pages_fine(ro, ro, On.slow(), 35n, True{})), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +ht: T.Le(lag, Nat.add(top, N)), +ees: T.Le(Es, Nat.mul(5n, qs)), +h5s: T.Le(Nat.mul(most, N), Nat.mul(5n, qs)), +h4s: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(35n, qs), Cs)), +eec: T.Le(Ec, Nat.mul(5n, qc)), +h5c: T.Le(Nat.mul(most, N), Nat.mul(5n, qc)), +h4c: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(35n, qc), Cc)), +eey: T.Le(Ey, Nat.mul(5n, qy)), +h5y: T.Le(Nat.mul(most, N), Nat.mul(5n, qy)), +h4y: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(35n, qy), Cy)), +s: Nat, +c: Nat, +y: Nat, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +O: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +inv: Inv(St{s, c, y, S, C, Y, O, z0, z1, z3, ds, Con{i, rest}, sold}, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum)) -> Vis(i, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, s, c, y, S, C, Y, O, z0, z1, z3, ds, rest, sold):
  match i:
    case 0n:
      Empty.absurd(Vis(0n, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, s, c, y, S, C, Y, O, z0, z1, z3, ds, rest, sold), not_0(tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, s, c, y, S, C, Y, O, z0, z1, z3, ds, rest, sold, inv))
    case 1n:
      vis_1(tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, s, c, y, S, C, Y, O, z0, z1, z3, ds, rest, sold, inv)
    case 2n:
      vis_2(tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, s, c, y, S, C, Y, O, z0, z1, z3, ds, rest, sold, inv)
    case 3n:
      vis_3(tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, s, c, y, S, C, Y, O, z0, z1, z3, ds, rest, sold, inv)
    case 4n:
      vis_4(S, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, okI, iI, jI, okO, iO, jO, ht, ees, h5s, h4s, eec, h5c, h4c, eey, h5y, h4y, s, c, y, C, Y, O, z0, z1, z3, ds, rest, sold, inv)
    case 5n:
      vis_5(C, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, okI, iI, jI, okO, iO, jO, ht, ees, h5s, h4s, eec, h5c, h4c, eey, h5y, h4y, s, c, y, S, Y, O, z0, z1, z3, ds, rest, sold, inv)
    case 6n:
      vis_6(Y, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, okI, iI, jI, okO, iO, jO, ht, ees, h5s, h4s, eec, h5c, h4c, eey, h5y, h4y, s, c, y, S, C, O, z0, z1, z3, ds, rest, sold, inv)
    case 7n:
      vis_7(O, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, okI, iI, jI, okO, iO, jO, ht, ees, h5s, h4s, eec, h5c, h4c, eey, h5y, h4y, s, c, y, S, C, Y, z0, z1, z3, ds, rest, sold, inv)
    case 8n:
      vis_8(tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, s, c, y, S, C, Y, O, z0, z1, z3, ds, rest, sold, inv)
    case 9n:
      vis_9(tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, s, c, y, S, C, Y, O, z0, z1, z3, ds, rest, sold, inv)
    case 10n:
      vis_10(tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, s, c, y, S, C, Y, O, z0, z1, z3, ds, rest, sold, inv)
    case 11n:
      vis_11(tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, s, c, y, S, C, Y, O, z0, z1, z3, ds, rest, sold, inv)
    case 12n++j:
      Empty.absurd(Vis(12n+j, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, s, c, y, S, C, Y, O, z0, z1, z3, ds, rest, sold), not_12(j, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, s, c, y, S, C, Y, O, z0, z1, z3, ds, rest, sold, inv))

# ---- The loop ----

def todo_of(x: St) -> +List<Nat>:
  match x:
    case St{s, c, y, S, C, Y, O, z0, z1, z3, ds, todo, sold}:
      todo

def End(+f: Nat, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R: Nat, +top: Nat, +most: Nat, +k: Nat, +p: U32, +tn: Nat, +sum: Nat, +x: St) -> Data:
  Sigma<&2, &2, St, v => M.Both({G.run(f, Sc.parts(tm, late, codes), t, work_st(x, k, p, tn)) == work_st(v, k, p, tn) : G.Work}, M.Both(Inv(v, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum), {todo_of(v) == Nil{} : +List<Nat>}))>

def onward(+f: Nat, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R: Nat, +top: Nat, +most: Nat, +k: Nat, +p: U32, +tn: Nat, +sum: Nat, +i: Nat, +s: Nat, +c: Nat, +y: Nat, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +O: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +x: St, +e: {Sc.visit(tm, late, codes, t, i, Cu.work(Cu.Kt{s, c, k, y, p, tn}, S, C, Y, O, z0, z1, z3, Lo.tail(ds), rest, sold)) == work_st(x, k, p, tn) : G.Work}, n: End(f, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, x)) -> End(1n+f, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, St{s, c, y, S, C, Y, O, z0, z1, z3, ds, Con{i, rest}, sold}):
  (+v, r) = n
  (+g, r2) = r
  (v, ((%Equal.sym(G.Work, Sc.visit(tm, late, codes, t, i, Cu.work(Cu.Kt{s, c, k, y, p, tn}, S, C, Y, O, z0, z1, z3, Lo.tail(ds), rest, sold)), work_st(x, k, p, tn), e) : {G.run(f, Sc.parts(tm, late, codes), t, _) == work_st(v, k, p, tn) : G.Work}; g), r2))

def loop.next(+f: Nat, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R: Nat, +top: Nat, +most: Nat, +k: Nat, +p: U32, +tn: Nat, +sum: Nat, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), most, True{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ta.pages_fine(ro, ro, On.slow(), 35n, True{})), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +ht: T.Le(lag, Nat.add(top, N)), +ees: T.Le(Es, Nat.mul(5n, qs)), +h5s: T.Le(Nat.mul(most, N), Nat.mul(5n, qs)), +h4s: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(35n, qs), Cs)), +eec: T.Le(Ec, Nat.mul(5n, qc)), +h5c: T.Le(Nat.mul(most, N), Nat.mul(5n, qc)), +h4c: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(35n, qc), Cc)), +eey: T.Le(Ey, Nat.mul(5n, qy)), +h5y: T.Le(Nat.mul(most, N), Nat.mul(5n, qy)), +h4y: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(35n, qy), Cy)), +i: Nat, +s: Nat, +c: Nat, +y: Nat, +S: On.Bt, +C: On.Bt, +Y: On.Bt, +O: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +sold: Nat, v: Vis(i, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, s, c, y, S, C, Y, O, z0, z1, z3, ds, rest, sold), +l: T.Le(Tu.tally(rest, Tu.Each{}), f), go: @+x:St -> Inv(x, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum) -> T.Le(size_of(x), f) -> End(f, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, x)) -> End(1n+f, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, St{s, c, y, S, C, Y, O, z0, z1, z3, ds, Con{i, rest}, sold}):
  (+x, r) = v
  (+e, r2) = r
  (n, g) = r2
  onward(f, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, i, s, c, y, S, C, Y, O, z0, z1, z3, ds, rest, sold, x, e, go(x, n, Lo.fits(size_of(x), Tu.tally(rest, Tu.Each{}), f, g, l)))

# All the visits that are left. f: fuel.
def loop(f: Nat, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +Es: Nat, +Ec: Nat, +Ey: Nat, +W: Nat, +lag: Nat, +R: Nat, +top: Nat, +most: Nat, +k: Nat, +p: U32, +tn: Nat, +sum: Nat, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), most, True{})), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ta.pages_fine(ro, ro, On.slow(), 35n, True{})), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +ht: T.Le(lag, Nat.add(top, N)), +ees: T.Le(Es, Nat.mul(5n, qs)), +h5s: T.Le(Nat.mul(most, N), Nat.mul(5n, qs)), +h4s: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(35n, qs), Cs)), +eec: T.Le(Ec, Nat.mul(5n, qc)), +h5c: T.Le(Nat.mul(most, N), Nat.mul(5n, qc)), +h4c: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(35n, qc), Cc)), +eey: T.Le(Ey, Nat.mul(5n, qy)), +h5y: T.Le(Nat.mul(most, N), Nat.mul(5n, qy)), +h4y: T.Le(Nat.add(top, Nat.add(N, Nat.mul(most, N))), Nat.add(Nat.mul(35n, qy), Cy)), x: St, +inv: Inv(x, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum), +l: T.Le(size_of(x), f)) -> End(f, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, x):
  match f x:
    case 0n St{+s, +c, +y, +S, +C, +Y, +O, +z0, +z1, +z3, +ds, Nil{}, +sold}:
      (St{s, c, y, S, C, Y, O, z0, z1, z3, ds, Nil{}, sold}, ({==}, (inv, {==})))
    case 0n St{+s, +c, +y, +S, +C, +Y, +O, +z0, +z1, +z3, +ds, Con{+i, +rest}, +sold}:
      Empty.absurd(End(0n, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, St{s, c, y, S, C, Y, O, z0, z1, z3, ds, Con{i, rest}, sold}), A.false_true(l))
    case 1n++f St{+s, +c, +y, +S, +C, +Y, +O, +z0, +z1, +z3, +ds, Nil{}, +sold}:
      (St{s, c, y, S, C, Y, O, z0, z1, z3, ds, Nil{}, sold}, ({==}, (inv, {==})))
    case 1n++f St{+s, +c, +y, +S, +C, +Y, +O, +z0, +z1, +z3, +ds, Con{+i, +rest}, +sold}:
      loop.next(f, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, okI, iI, jI, okO, iO, jO, ht, ees, h5s, h4s, eec, h5c, h4c, eey, h5y, h4y, i, s, c, y, S, C, Y, O, z0, z1, z3, ds, rest, sold, visits(i, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, okI, iI, jI, okO, iO, jO, ht, ees, h5s, h4s, eec, h5c, h4c, eey, h5y, h4y, s, c, y, S, C, Y, O, z0, z1, z3, ds, rest, sold, inv), l, v => m => j => loop(f, tm, late, codes, t, rs, ro, N, qs, qc, qy, Cs, Cc, Cy, Es, Ec, Ey, W, lag, R, top, most, k, p, tn, sum, okI, iI, jI, okO, iO, jO, ht, ees, h5s, h4s, eec, h5c, h4c, eey, h5y, h4y, v, m, j))
