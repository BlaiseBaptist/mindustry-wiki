import Base
import ./Arith.bend as A
import ./GenAutoDoor.bend as D
import ./GenAutoCert.bend as C
import ./GenAutoCount.bend as Co
import ./GenAutoFire.bend as Fi
import ./GenAutoGoes.bend as Go
import ./GenAutoPut.bend as Pu
import ./GenAutoSpot.bend as Sp
import ./GenAutoState.bend as S
import ./GenAutoStep.bend as Se
import ./GenAutoTally.bend as Ta
import ./Blocks.bend as B
import ./Drift.bend as Dr
import ./GenDrift.bend as Gd
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./GenMoves.bend as Mo

# The update of the head of a line.

# e: the print. i: the head. xs: the spots when its update starts. n, top: how
# many updates are left.
type Turn is Data:
  Turn{e: S.Hall, t: B.Tick, i: Nat, front: Maybe<&2, Nat>, rot: Game.Rot, item: Nat, quick: Bool, fresh: Bool, due: Dr.Due, g: Nat, xs: +List<C.Spot>, n: Nat, top: Nat}

def t_e(u: Turn) -> S.Hall:
  match u:
    case Turn{e, t, i, front, rot, item, quick, fresh, due, g, xs, n, top}:
      e

def t_i(u: Turn) -> Nat:
  match u:
    case Turn{e, t, i, front, rot, item, quick, fresh, due, g, xs, n, top}:
      i

def t_item(u: Turn) -> Nat:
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

def t_xs(u: Turn) -> +List<C.Spot>:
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
def t_x(u: Turn) -> C.Spot:
  match u:
    case Turn{e, t, i, front, rot, item, quick, fresh, due, g, xs, n, top}:
      C.Head{fresh, item, quick, due, g}

def site(u: Turn) -> Gd.Site:
  match u:
    case Turn{e, t, i, front, rot, item, quick, fresh, due, g, xs, n, top}:
      Gd.Site{S.h_parts(e), t, i, front, rot, item}

def t_m(+u: Turn) -> Nat:
  Sp.r_m(S.h_r(t_e(u)))

# An item in steps of a craft, as finely as credit is counted.
def unit(+u: Turn) -> Nat:
  Nat.mul(t_m(u), G.ticks_of(Sp.r_mk(S.h_r(t_e(u)))))

# The makers need the item, and none needs the goal.
def Use(+r: Sp.Rule, +item: Nat) -> Data:
  M.Both(Go.Free(Sp.r_mk(r)), M.Yes(G.needed(C.need(Sp.r_mk(r), item))))

# What was checked of its way.
def Leads(+u: Turn) -> Data:
  M.Both(Use(S.h_r(t_e(u)), t_item(u)), M.Yes(D.every(D.Makes{S.p_kinds(S.h_p(t_e(u))), True{}}, Gd.doors(site(u)))))

def Now(+u: Turn, +k: Nat, +w: G.Work, +ys: +List<C.Spot>) -> Data:
  M.Both(Pu.Stand(t_e(u), Some{t_i(u)}, ys, w), M.Both({Co.more_here(Nat.mul(k, unit(u)), Co.five(S.h_q(t_e(u)), ys, t_item(u), t_m(u))) == Co.more_here(Nat.mul(Dr.many(t_due(u)), unit(u)), Co.five(S.h_q(t_e(u)), t_xs(u), t_item(u), t_m(u))) : Co.Five},
    M.Both({List.get(&2, C.Spot, ys, t_i(u)) == Some{t_x(u)} : Maybe<&2, C.Spot>}, M.Both(Ta.Outlets(S.h_q(t_e(u)), S.p_outs(S.h_p(t_e(u))), ys, 0n, 0n), Pu.Fuel(t_n(u), t_top(u), w)))))

# k items are still on the belt. Its spot stays as it was until the update ends.
def Going(+u: Turn, +k: Nat, +w: G.Work) -> Data:
  M.Both(Leads(u), Sigma<&2, &2, +List<C.Spot>, +ys => Now(u, k, w, ys)>)

def going_valves(+u: Turn, +k: Nat, +w: G.Work, +h: Going(u, k, w)) -> Mo.Valves(Gd.parts_of(site(u)), G.cells_of(w)):
  match u:
    case Turn{+e, +t, +i, +front, +rot, +item, +quick, +fresh, +due, +g, +xs, +n, +top}:
      (l, s) = h
      (+ys, r) = s
      (+st, r1) = r
      S.b_valves(e, ys, G.cells_of(w), Pu.before(Some{i}, Se.todo_of(w)), Se.done_of(w), Fi.in_todo(e, Some{i}, ys, w, st))

def one_less(+k: Nat, +q: Nat, a: Co.Five) -> {Co.more_here(Nat.mul(k, q), Co.more_here(q, a)) == Co.more_here(Nat.mul(1n+k, q), a) : Co.Five}:
  match a:
    case Co.Five{+h, +o, +y, +d, +w}:
      %Equal.sym(Nat, Nat.add(Nat.add(h, q), Nat.mul(k, q)), Nat.add(h, Nat.add(q, Nat.mul(k, q))), A.add_assoc(h, q, Nat.mul(k, q))) : {Co.Five{_, o, y, d, w} == Co.Five{Nat.add(h, Nat.add(q, Nat.mul(k, q))), o, y, d, w} : Co.Five}
      {==}

def going_on(+e: S.Hall, +t: B.Tick, +i: Nat, +front: Maybe<&2, Nat>, +rot: Game.Rot, +item: Nat, +quick: Bool, +fresh: Bool, +due: Dr.Due, +g: Nat, +xs: +List<C.Spot>, +n: Nat, +top: Nat, +k: Nat, +v: G.Work, +ys: +List<C.Spot>, +l: Leads(Turn{e, t, i, front, rot, item, quick, fresh, due, g, xs, n, top}),
  +sum: {Co.more_here(Nat.mul(1n+k, Sp.item_worth(S.h_r(e))), Co.five(S.h_q(e), ys, item, Sp.r_m(S.h_r(e)))) == Co.more_here(Nat.mul(Dr.many(due), Sp.item_worth(S.h_r(e))), Co.five(S.h_q(e), xs, item, Sp.r_m(S.h_r(e)))) : Co.Five},
  f: Go.Fires(e, Some{i}, ys, i, C.Head{fresh, item, quick, due, g}, item, Sp.r_m(S.h_r(e)), n, top, 0n, 0n, v)) -> Going(Turn{e, t, i, front, rot, item, quick, fresh, due, g, xs, n, top}, k, v):
  (+zs, f1) = f
  (st, f2) = f1
  (+five, rest) = f2
  +q = {Sp.item_worth(S.h_r(e)) : Nat}
  +a = {Co.five(S.h_q(e), ys, item, Sp.r_m(S.h_r(e))) : Co.Five}
  (l, (zs, (st, ((%Equal.sym(Co.Five, Co.five(S.h_q(e), zs, item, Sp.r_m(S.h_r(e))), Co.more_here(q, a), five) : {Co.more_here(Nat.mul(k, q), _) == Co.more_here(Nat.mul(Dr.many(due), q), Co.five(S.h_q(e), xs, item, Sp.r_m(S.h_r(e)))) : Co.Five}
    Equal.trans(Co.Five, Co.more_here(Nat.mul(k, q), Co.more_here(q, a)), Co.more_here(Nat.mul(1n+k, q), a), Co.more_here(Nat.mul(Dr.many(due), q), Co.five(S.h_q(e), xs, item, Sp.r_m(S.h_r(e)))), one_less(k, q, a), sum)), rest))))

def going_pass(+u: Turn, +k: Nat, +w: G.Work, +v: G.Work, +h: Going(u, 1n+k, w), l: Gd.Passes(site(u), w, v)) -> Going(u, k, v):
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
        Go.goes_is(e, Some{i}, ys, i, C.Head{fresh, item, quick, due, g}, item, Sp.r_m(S.h_r(e)), n, top, 0n, 0n, w, t, Gd.doors(site(u2)), v, M.fst(Go.Free(Sp.r_mk(S.h_r(e))), M.Yes(G.needed(C.need(Sp.r_mk(S.h_r(e)), item))), M.fst(Use(S.h_r(e), item), M.Yes(D.every(D.Makes{S.p_kinds(S.h_p(e)), True{}}, Gd.doors(site(u2)))), le)), get, {==}, st, ou, fu,
          Mo.outs_real(3n, G.part_at(S.h_parts(e), front), S.h_parts(e), front, rot, Gd.giver(site(u2)), item, {==}), M.snd(Use(S.h_r(e), item), M.Yes(D.every(D.Makes{S.p_kinds(S.h_p(e)), True{}}, Gd.doors(site(u2)))), le), l))
