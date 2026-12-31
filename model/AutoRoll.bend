import Base
import ./Arith.bend as A
import ./AutoBoard.bend as Bo
import ./AutoCount.bend as Co
import ./AutoDrop.bend as De
import ./AutoEnd.bend as Ed
import ./AutoFire.bend as Fi
import ./AutoFlow.bend as Fw
import ./AutoFull.bend as Fl
import ./AutoHead.bend as He
import ./AutoLine.bend as Li
import ./AutoPlan.bend as Pl
import ./AutoPut.bend as Pu
import ./AutoRun.bend as Ru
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
import ./ThreeFeed.bend as Fe
import ./Timing.bend as T

# The head of a line has items and is updated: the whole update.

# ---- From the belt's own update ----

# Everything a landing keeps says what stands at i.
def awake_belt(+r: Sp.Rule, +item: M.Item, +quick: Bool, +p: B.Part, +c: B.Cell, +due: Dr.Due, +so: T.Le(1n, Dr.many(due)), h: Sp.Runs(r, item, quick, p, c, due)) -> {B.cell_asleep(c) == False{} : Bool}:
  (a, h1) = h
  (+b, h2) = h1
  (o, h3) = h2
  (l, h4) = h3
  (m, k) = h4
  match k:
    case Inl{+z}:
      %Equal.sym(B.Cell, c, Sp.belt_cell(c), b) : {B.cell_asleep(_) == False{} : Bool}
      %Equal.sym(Nat, Sp.nap_of(c), 0n, z) : {B.cell_asleep(B.Belt{Sp.load_of(c), Sp.low_of(c), _}) == False{} : Bool}
      {==}
    case Inr{+z}:
      Empty.absurd({B.cell_asleep(c) == False{} : Bool}, A.false_true((%z : T.Le(1n, Dr.many(_))
        so)))

def head_found(+e: S.Hall, +i: Nat, +item: M.Item, +quick: Bool, +due: Dr.Due, +g: Nat, +xs: +List<Sp.Spot>, +n: Nat, +top: Nat, +w: B.Work, +ys: +List<Sp.Spot>, +load: M.Load, +d: Dr.Due, +some: T.Le(1n, Dr.many(due)),
  +so: M.Yes(Co.solid(item)), +st: Pu.Stand(e, Some{i}, ys, w), +sum: {Co.more_here(Nat.mul(Dr.many(d), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item))), Co.five(ys, item, Sp.r_m(S.h_r(e)))) == Co.more_here(Nat.mul(Dr.many(due), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item))), Co.five(xs, item, Sp.r_m(S.h_r(e)))) : Co.Five},
  +get: {List.get(&2, Sp.Spot, ys, i) == Some{Sp.Head{True{}, item, quick, due, g}} : Maybe<&2, Sp.Spot>}, +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), ys, 0n, 0n), +fu: Pu.Fuel(n, top, w),
  +row: Dr.Row(Sp.r_o(S.h_r(e)), Sp.r_v(S.h_r(e), quick), Sp.apart(quick), item, d, load), +tall: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), Sp.whole(quick), Sp.apart(quick))), +cu: Ru.Cutting(S.h_r(e), item, quick, g, d, ys),
  fo: Sp.Found(S.h_r(e), Pu.before(Some{i}, Se.todo_of(w)), Se.done_of(w), i, i, Sp.Head{True{}, item, quick, due, g}, S.h_parts(e), B.cells_of(w), S.h_olds(e))) ->
    Ru.Headed(e, i, item, quick, g, xs, n, top, B.settle(i, B.Moved{B.Belt{load, Dr.lowest(load), 0n}, w})):
  (+p, r1) = fo
  (+c, r2) = r1
  (+c0, r3) = r2
  (gs, r4) = r3
  (g1, g23) = gs
  (g2, g3) = g23
  (+fit, q) = r4
  +ru = {Bo.head_runs(S.h_r(e), p, c, c0, True{}, item, quick, due, g, fit) : Sp.Runs(S.h_r(e), item, quick, p, c, due)}
  Ru.head_close(e, i, item, quick, due, g, xs, n, top, w, ys, p, c, c0, load, d, so, st, sum, get, ou, fu, g1, g2, g3, awake_belt(S.h_r(e), item, quick, p, c, due, some, ru),
    De.part_is(S.h_r(e), item, quick, p, c, due, ru), Bo.head_belt(S.h_r(e), p, c, c0, True{}, item, quick, due, g, fit), Bo.head_under(S.h_r(e), p, c, c0, True{}, item, quick, due, g, fit), q, row, tall, cu)

# What the update kept, and how the last item moved.
def held_full(+e: S.Hall, +i: Nat, +ys: +List<Sp.Spot>, +w: B.Work, +item: M.Item, +quick: Bool, +d: Dr.Due, +last: Nat, +x: Dr.Site, +st: Pu.Stand(e, Some{i}, ys, w), +re: M.Yes(Pl.reaches(Pl.p_kinds(S.h_p(e)), 0n, Dr.doors(x))), +it: {Dr.item_of(x) == item : M.Item},
  k: M.Both(T.Le(Dr.rear(d), last), Dr.Alive(d)) | Dr.Held(x, Sp.apart(quick), Sp.whole(quick), d, w)) -> St.OneOf(T.Le(Dr.rear(d), last), M.Both(T.Le(1n, Dr.many(d)), M.Both({d == Dr.jam(d, Sp.apart(quick), Sp.whole(quick)) : Dr.Due}, Fl.Full(ys, item)))):
  match k:
    case Inl{a}:
      (b, c) = a
      Inl{b}
    case Inr{a}:
      (ja, a1) = a
      (so, no) = a1
      Inr{(so, (ja, Fl.full_is(e, Some{i}, ys, w, item, Dr.doors(x), st, re, (%it : M.No(Mo.any(Dr.doors(x), B.cells_of(w), _))
        no))))}

def head_left(+e: S.Hall, +t: B.Tick, +i: Nat, +front: Maybe<&2, Nat>, +rot: Game.Rot, +item: M.Item, +quick: Bool, +due: Dr.Due, +g: Nat, +xs: +List<Sp.Spot>, +n: Nat, +top: Nat, +some: T.Le(1n, Dr.many(due)), +long: Bo.Long(S.h_r(e), item, quick),
  +calm: Li.Calm(g, Sp.r_owed(S.h_r(e)), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), Sp.room(quick, False{}), 0n, A.pred(Dr.rear(due))), +re: M.Yes(Pl.reaches(Pl.p_kinds(S.h_p(e)), 0n, Dr.doors(He.site(He.Turn{e, t, i, front, rot, item, quick, True{}, due, g, xs, n, top})))),
  +w: B.Work, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +row: Dr.Row(Sp.r_o(S.h_r(e)), Sp.r_v(S.h_r(e), quick), Sp.apart(quick), item, d, load), +el: {low == Dr.lowest(load) : U32}, +ez: {nap == 0n : Nat},
  h: He.Going(He.Turn{e, t, i, front, rot, item, quick, True{}, due, g, xs, n, top}, Dr.many(d), w), +tall: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), Sp.whole(quick), Sp.apart(quick))),
  k: M.Both(T.Le(Dr.rear(d), A.pred(Dr.rear(due))), Dr.Alive(d)) | Dr.Held(He.site(He.Turn{e, t, i, front, rot, item, quick, True{}, due, g, xs, n, top}), Sp.apart(quick), Sp.whole(quick), d, w)) ->
    Ru.Headed(e, i, item, quick, g, xs, n, top, B.settle(i, B.Moved{B.Belt{load, low, nap}, w})):
  (+le, s) = h
  (+ys, r) = s
  (+st, r1) = r
  (+sum, r2) = r1
  (+get, r3) = r2
  (ou, fu) = r3
  +u = {He.Turn{e, t, i, front, rot, item, quick, True{}, due, g, xs, n, top} : He.Turn}
  %Equal.sym(U32, low, Dr.lowest(load), el) : Ru.Headed(e, i, item, quick, g, xs, n, top, B.settle(i, B.Moved{B.Belt{load, _, nap}, w}))
  %Equal.sym(Nat, nap, 0n, ez) : Ru.Headed(e, i, item, quick, g, xs, n, top, B.settle(i, B.Moved{B.Belt{load, Dr.lowest(load), _}, w}))
  head_found(e, i, item, quick, due, g, xs, n, top, w, ys, load, d, some, M.fst(M.Yes(Co.solid(item)), M.Yes(Pl.every(Pl.Melts{Pl.p_kinds(S.h_p(e)), item}, Dr.doors(He.site(u)))), le), st, sum, get, ou, fu, row, tall,
    Ru.credit_now(S.h_r(e), item, quick, g, d, Dr.rear(due), ys, calm, long, tall, held_full(e, i, ys, w, item, quick, d, A.pred(Dr.rear(due)), He.site(u), st, re, {==}, k)),
    Fi.found(e, Some{i}, ys, w, i, Sp.Head{True{}, item, quick, due, g}, get, st))

# r: what B.roll gives.
def head_after(r: B.Moved, +e: S.Hall, +t: B.Tick, +i: Nat, +front: Maybe<&2, Nat>, +rot: Game.Rot, +item: M.Item, +quick: Bool, +due: Dr.Due, +g: Nat, +xs: +List<Sp.Spot>, +n: Nat, +top: Nat, +some: T.Le(1n, Dr.many(due)), +long: Bo.Long(S.h_r(e), item, quick),
  +calm: Li.Calm(g, Sp.r_owed(S.h_r(e)), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), Sp.room(quick, False{}), 0n, A.pred(Dr.rear(due))), +re: M.Yes(Pl.reaches(Pl.p_kinds(S.h_p(e)), 0n, Dr.doors(He.site(He.Turn{e, t, i, front, rot, item, quick, True{}, due, g, xs, n, top})))),
  l: Dr.Left(~He.Turn, ~u => k => w => He.Going(u, k, w), ~He.site, He.Turn{e, t, i, front, rot, item, quick, True{}, due, g, xs, n, top}, Sp.r_o(S.h_r(e)), Sp.r_v(S.h_r(e), quick), Sp.apart(quick), Sp.whole(quick), A.pred(Dr.rear(due)), r)) ->
    Ru.Headed(e, i, item, quick, g, xs, n, top, B.settle(i, r)):
  match r:
    case B.Moved{B.Belt{+load, +low, +nap}, +w}:
      (+d, l1) = l
      (+row, l2) = l1
      (el, l3) = l2
      (ez, l4) = l3
      (go, l5) = l4
      (tall, k) = l5
      head_left(e, t, i, front, rot, item, quick, due, g, xs, n, top, some, long, calm, re, w, load, low, nap, d, row, el, ez, go, tall, k)
    case B.Moved{B.Smelt{+y0, +y1, +y2, +y3, +y4}, +w}:
      Empty.absurd(Ru.Headed(e, i, item, quick, g, xs, n, top, B.settle(i, B.Moved{B.Smelt{y0, y1, y2, y3, y4}, w})), l)
    case B.Moved{B.Held{+y0, +y1, +y2, +y3, +y4, +y5, +y6}, +w}:
      Empty.absurd(Ru.Headed(e, i, item, quick, g, xs, n, top, B.settle(i, B.Moved{B.Held{y0, y1, y2, y3, y4, y5, y6}, w})), l)
    case B.Moved{B.Lanes{+y0, +y1, +y2, +y3, +y4}, +w}:
      Empty.absurd(Ru.Headed(e, i, item, quick, g, xs, n, top, B.settle(i, B.Moved{B.Lanes{y0, y1, y2, y3, y4}, w})), l)
    case B.Moved{B.Stock{+y0, +y1, +y2, +y3, +y4, +y5, +y6, +y7}, +w}:
      Empty.absurd(Ru.Headed(e, i, item, quick, g, xs, n, top, B.settle(i, B.Moved{B.Stock{y0, y1, y2, y3, y4, y5, y6, y7}, w})), l)
    case B.Moved{B.Flips{+y0, +y1, +y2, +y3}, +w}:
      Empty.absurd(Ru.Headed(e, i, item, quick, g, xs, n, top, B.settle(i, B.Moved{B.Flips{y0, y1, y2, y3}, w})), l)
    case B.Moved{B.Lift{+y0, +y1, +y2}, +w}:
      Empty.absurd(Ru.Headed(e, i, item, quick, g, xs, n, top, B.settle(i, B.Moved{B.Lift{y0, y1, y2}, w})), l)
    case B.Moved{B.Tray{+y0, +y1, +y2, +y3, +y4, +y5}, +w}:
      Empty.absurd(Ru.Headed(e, i, item, quick, g, xs, n, top, B.settle(i, B.Moved{B.Tray{y0, y1, y2, y3, y4, y5}, w})), l)
    case B.Moved{B.Still{}, +w}:
      Empty.absurd(Ru.Headed(e, i, item, quick, g, xs, n, top, B.settle(i, B.Moved{B.Still{}, w})), l)

# The site's own facts: what was checked of the head.
law head_rolls:
  for +e: S.Hall
  for +t: B.Tick
  for +i: Nat
  for +front: Maybe<&2, Nat>
  for +rot: Game.Rot
  for +item: M.Item
  for +quick: Bool
  for +due: Dr.Due
  for +g: Nat
  for +xs: +List<Sp.Spot>
  for +n: Nat
  for +top: Nat
  for +w: B.Work
  for +load: M.Load
  for +nap: Nat
  for +z: Pu.Sizes
  for +gears: Pu.Gears(S.h_r(e), z)
  for +some: T.Le(1n, Dr.many(due))
  for +long: Bo.Long(S.h_r(e), item, quick)
  for +calm: Li.Calm(g, Sp.r_owed(S.h_r(e)), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), Sp.room(quick, False{}), 0n, A.pred(Dr.rear(due)))
  for +le: He.Leads(He.Turn{e, t, i, front, rot, item, quick, True{}, due, g, xs, n, top})
  for +re: M.Yes(Pl.reaches(Pl.p_kinds(S.h_p(e)), 0n, Dr.doors(He.site(He.Turn{e, t, i, front, rot, item, quick, True{}, due, g, xs, n, top}))))
  for +row: Dr.Row(Sp.r_o(S.h_r(e)), Sp.r_v(S.h_r(e), quick), Sp.apart(quick), item, due, load)
  for +tall: T.Le(Dr.rear(due), 1n+Dr.roof(Dr.many(due), Sp.whole(quick), Sp.apart(quick)))
  for +get: {List.get(&2, Sp.Spot, xs, i) == Some{Sp.Head{True{}, item, quick, due, g}} : Maybe<&2, Sp.Spot>}
  for +st: Pu.Stand(e, Some{i}, xs, w)
  for +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, 0n, 0n)
  for +fu: Pu.Fuel(n, top, w)
  Ru.Headed(e, i, item, quick, g, xs, n, top, B.settle(i, B.roll(load, nap, Sp.speed(quick), M.one(), S.h_parts(e), t, B.Lane{i, front, rot}, w)))

def head_rolls(e, t, i, front, rot, item, quick, due, g, xs, n, top, w, load, nap, z, gears, some, long, calm, le, re, row, tall, get, st, ou, fu):
  +u = {He.Turn{e, t, i, front, rot, item, quick, True{}, due, g, xs, n, top} : He.Turn}
  +be = {Pu.belt_at(quick, S.h_r(e), z, Pu.gear_at(quick, S.h_r(e), z, gears)) : Fe.Belt(Sp.r_o(S.h_r(e)), Sp.r_g(S.h_r(e)), Pu.z_speed(z, quick), Sp.r_v(S.h_r(e), quick), Sp.apart(quick), Sp.whole(quick))}
  %Equal.sym(U32, Sp.speed(quick), Pu.z_speed(z, quick), Pu.speed_at(quick, S.h_r(e), z, gears)) : Ru.Headed(e, i, item, quick, g, xs, n, top, B.settle(i, B.roll(load, nap, _, M.one(), S.h_parts(e), t, B.Lane{i, front, rot}, w)))
  head_after(B.roll(load, nap, Pu.z_speed(z, quick), M.one(), S.h_parts(e), t, B.Lane{i, front, rot}, w), e, t, i, front, rot, item, quick, due, g, xs, n, top, some, long, calm, re,
    Dr.roll_is(~He.Turn, ~u => k => w => He.Going(u, k, w), ~He.site, ~+u => +k => +w => +h => He.going_valves(u, k, w, h), ~+u => +k => +w => +v => +h => l => He.going_pass(u, k, w, v, h, l),
      load, due, Sp.r_o(S.h_r(e)), Sp.r_g(S.h_r(e)), Pu.z_speed(z, quick), Sp.r_v(S.h_r(e), quick), Sp.apart(quick), Sp.whole(quick), M.fst(Dr.Speed(Sp.r_o(S.h_r(e)), Sp.r_g(S.h_r(e)), Pu.z_speed(z, quick), Sp.r_v(S.h_r(e), quick), Sp.apart(quick)), Dr.Wide(Sp.r_o(S.h_r(e)), Sp.r_v(S.h_r(e), quick), Sp.apart(quick), Sp.whole(quick)), be), M.snd(Dr.Speed(Sp.r_o(S.h_r(e)), Sp.r_g(S.h_r(e)), Pu.z_speed(z, quick), Sp.r_v(S.h_r(e), quick), Sp.apart(quick)), Dr.Wide(Sp.r_o(S.h_r(e)), Sp.r_v(S.h_r(e), quick), Sp.apart(quick), Sp.whole(quick)), be), u, nap, w, some, row, tall,
      (le, (xs, (st, ({==}, (get, (ou, fu))))))))
