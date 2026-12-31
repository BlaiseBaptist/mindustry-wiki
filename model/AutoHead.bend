import Base
import ./Arith.bend as A
import ./AutoBoard.bend as Bo
import ./AutoCount.bend as Co
import ./AutoDrop.bend as De
import ./AutoFire.bend as Fi
import ./AutoGoes.bend as Go
import ./AutoLine.bend as Li
import ./AutoPlan.bend as Pl
import ./AutoPut.bend as Pu
import ./AutoSpot.bend as Sp
import ./AutoState.bend as S
import ./AutoStep.bend as Se
import ./AutoTally.bend as Ta
import ./Blocks.bend as B
import ./Drift.bend as Dr
import ./Game.bend as Game
import ./Machine.bend as M
import ./Moves.bend as Mo
import ./Stock.bend as St
import ./Timing.bend as T

# The update of the head of a line.

# e: the print. i: the head. xs: the spots when its update starts. n, top: how
# many updates are left.
type Turn is Data:
  Turn{e: S.Hall, t: B.Tick, i: Nat, front: Maybe<&2, Nat>, rot: Game.Rot, item: M.Item, quick: Bool, fresh: Bool, due: Dr.Due, g: Nat, xs: +List<Sp.Spot>, n: Nat, top: Nat}

def t_e(u: Turn) -> S.Hall:
  match u:
    case Turn{e, t, i, front, rot, item, quick, fresh, due, g, xs, n, top}:
      e

def t_i(u: Turn) -> Nat:
  match u:
    case Turn{e, t, i, front, rot, item, quick, fresh, due, g, xs, n, top}:
      i

def t_item(u: Turn) -> M.Item:
  match u:
    case Turn{e, t, i, front, rot, item, quick, fresh, due, g, xs, n, top}:
      item

def t_quick(u: Turn) -> Bool:
  match u:
    case Turn{e, t, i, front, rot, item, quick, fresh, due, g, xs, n, top}:
      quick

def t_due(u: Turn) -> Dr.Due:
  match u:
    case Turn{e, t, i, front, rot, item, quick, fresh, due, g, xs, n, top}:
      due

def t_xs(u: Turn) -> +List<Sp.Spot>:
  match u:
    case Turn{e, t, i, front, rot, item, quick, fresh, due, g, xs, n, top}:
      xs

def t_n(u: Turn) -> Nat:
  match u:
    case Turn{e, t, i, front, rot, item, quick, fresh, due, g, xs, n, top}:
      n

def t_top(u: Turn) -> Nat:
  match u:
    case Turn{e, t, i, front, rot, item, quick, fresh, due, g, xs, n, top}:
      top

# Its spot before the update.
def t_x(u: Turn) -> Sp.Spot:
  match u:
    case Turn{e, t, i, front, rot, item, quick, fresh, due, g, xs, n, top}:
      Sp.Head{fresh, item, quick, due, g}

def site(u: Turn) -> Dr.Site:
  match u:
    case Turn{e, t, i, front, rot, item, quick, fresh, due, g, xs, n, top}:
      Dr.Site{S.h_parts(e), t, i, front, rot, item}

def t_m(+u: Turn) -> Nat:
  Sp.r_m(S.h_r(t_e(u)))

# An item in steps of a craft, as finely as credit is counted.
def unit(+u: Turn) -> Nat:
  Nat.mul(t_m(u), Sp.worth(t_item(u)))

# What was checked of its way.
def Leads(+u: Turn) -> Data:
  M.Both(M.Yes(Co.solid(t_item(u))), M.Yes(Pl.every(Pl.Melts{Pl.p_kinds(S.h_p(t_e(u))), t_item(u)}, Dr.doors(site(u)))))

def Now(+u: Turn, +k: Nat, +w: B.Work, +ys: +List<Sp.Spot>) -> Data:
  M.Both(Pu.Stand(t_e(u), Some{t_i(u)}, ys, w), M.Both({Co.more_here(Nat.mul(k, unit(u)), Co.five(ys, t_item(u), t_m(u))) == Co.more_here(Nat.mul(Dr.many(t_due(u)), unit(u)), Co.five(t_xs(u), t_item(u), t_m(u))) : Co.Five},
    M.Both({List.get(&2, Sp.Spot, ys, t_i(u)) == Some{t_x(u)} : Maybe<&2, Sp.Spot>}, M.Both(Ta.Outlets(Pl.p_outs(S.h_p(t_e(u))), ys, 0n, 0n), Pu.Fuel(t_n(u), t_top(u), w)))))

# k items are still on the belt. Its spot stays as it was until the update ends.
def Going(+u: Turn, +k: Nat, +w: B.Work) -> Data:
  M.Both(Leads(u), Sigma<&2, &2, +List<Sp.Spot>, +ys => Now(u, k, w, ys)>)

def going_valves(+u: Turn, +k: Nat, +w: B.Work, +h: Going(u, k, w)) -> Mo.Valves(Dr.parts_of(site(u)), B.cells_of(w)):
  match u:
    case Turn{+e, +t, +i, +front, +rot, +item, +quick, +fresh, +due, +g, +xs, +n, +top}:
      (l, s) = h
      (+ys, r) = s
      (+st, r1) = r
      S.b_valves(e, ys, B.cells_of(w), Pu.before(Some{i}, Se.todo_of(w)), Se.done_of(w), Fi.in_todo(e, Some{i}, ys, w, st))

def one_less(+k: Nat, +q: Nat, a: Co.Five) -> {Co.more_here(Nat.mul(k, q), Co.more_here(q, a)) == Co.more_here(Nat.mul(1n+k, q), a) : Co.Five}:
  match a:
    case Co.Five{+h, +o, +y, +d, +w}:
      %Equal.sym(Nat, Nat.add(Nat.add(h, q), Nat.mul(k, q)), Nat.add(h, Nat.add(q, Nat.mul(k, q))), A.add_assoc(h, q, Nat.mul(k, q))) : {Co.Five{_, o, y, d, w} == Co.Five{Nat.add(h, Nat.add(q, Nat.mul(k, q))), o, y, d, w} : Co.Five}
      {==}

def going_on(+e: S.Hall, +t: B.Tick, +i: Nat, +front: Maybe<&2, Nat>, +rot: Game.Rot, +item: M.Item, +quick: Bool, +fresh: Bool, +due: Dr.Due, +g: Nat, +xs: +List<Sp.Spot>, +n: Nat, +top: Nat, +k: Nat, +v: B.Work, +ys: +List<Sp.Spot>, +l: Leads(Turn{e, t, i, front, rot, item, quick, fresh, due, g, xs, n, top}),
  +sum: {Co.more_here(Nat.mul(1n+k, Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item))), Co.five(ys, item, Sp.r_m(S.h_r(e)))) == Co.more_here(Nat.mul(Dr.many(due), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item))), Co.five(xs, item, Sp.r_m(S.h_r(e)))) : Co.Five},
  f: Go.Fires(e, Some{i}, ys, i, Sp.Head{fresh, item, quick, due, g}, item, Sp.r_m(S.h_r(e)), n, top, 0n, 0n, v)) -> Going(Turn{e, t, i, front, rot, item, quick, fresh, due, g, xs, n, top}, k, v):
  (+zs, f1) = f
  (st, f2) = f1
  (+five, rest) = f2
  +q = {Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)) : Nat}
  +a = {Co.five(ys, item, Sp.r_m(S.h_r(e))) : Co.Five}
  (l, (zs, (st, ((%Equal.sym(Co.Five, Co.five(zs, item, Sp.r_m(S.h_r(e))), Co.more_here(q, a), five) : {Co.more_here(Nat.mul(k, q), _) == Co.more_here(Nat.mul(Dr.many(due), q), Co.five(xs, item, Sp.r_m(S.h_r(e)))) : Co.Five}
    Equal.trans(Co.Five, Co.more_here(Nat.mul(k, q), Co.more_here(q, a)), Co.more_here(Nat.mul(1n+k, q), a), Co.more_here(Nat.mul(Dr.many(due), q), Co.five(xs, item, Sp.r_m(S.h_r(e)))), one_less(k, q, a), sum)), rest))))

def going_pass(+u: Turn, +k: Nat, +w: B.Work, +v: B.Work, +h: Going(u, 1n+k, w), l: Dr.Passes(site(u), w, v)) -> Going(u, k, v):
  match u:
    case Turn{+e, +t, +i, +front, +rot, +item, +quick, +fresh, +due, +g, +xs, +n, +top}:
      (+le, s) = h
      (+ys, r) = s
      (st, r1) = r
      (sum, r2) = r1
      (get, r3) = r2
      (ou, fu) = r3
      +u2 = {Turn{e, t, i, front, rot, item, quick, fresh, due, g, xs, n, top} : Turn}
      going_on(e, t, i, front, rot, item, quick, fresh, due, g, xs, n, top, k, v, ys, le, sum,
        Go.goes_is(e, Some{i}, ys, i, Sp.Head{fresh, item, quick, due, g}, item, Sp.r_m(S.h_r(e)), n, top, 0n, 0n, w, t, Dr.doors(site(u2)), v, M.fst(M.Yes(Co.solid(item)), M.Yes(Pl.every(Pl.Melts{Pl.p_kinds(S.h_p(e)), item}, Dr.doors(site(u2)))), le), get, {==}, st, ou, fu,
          Mo.outs_real(3n, B.part_at(S.h_parts(e), front), S.h_parts(e), front, rot, Dr.giver(site(u2)), item, {==}), M.snd(M.Yes(Co.solid(item)), M.Yes(Pl.every(Pl.Melts{Pl.p_kinds(S.h_p(e)), item}, Dr.doors(site(u2)))), le), l))
