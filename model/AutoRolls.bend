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
import ./AutoRoll.bend as Rl
import ./AutoRun.bend as Ru
import ./AutoSell.bend as Sl
import ./AutoSold.bend as Sd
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

# The whole update of the first belt of a line once more (AutoRoll), and what was sold stays sold.

# ---- What was sold stays sold meanwhile ----

type Rolls is Data:
  Rolls{u: He.Turn, had: Nat}

def r_site(u: Rolls) -> Dr.Site:
  match u:
    case Rolls{u, had}:
      He.site(u)

def Rolling(+x: Rolls, +k: Nat, +w: B.Work) -> Data:
  match x:
    case Rolls{+u, +had}:
      M.Both(He.Going(u, k, w), T.Le(had, Sl.sold_of(w)))

def rolling_valves(+x: Rolls, +k: Nat, +w: B.Work, +h: Rolling(x, k, w)) -> Mo.Valves(Dr.parts_of(r_site(x)), B.cells_of(w)):
  match x:
    case Rolls{+u, +had}:
      He.going_valves(u, k, w, M.fst(He.Going(u, k, w), T.Le(had, Sl.sold_of(w)), h))

def rolling_go(+u: He.Turn, +had: Nat, +k: Nat, +w: B.Work, +v: B.Work, +h: He.Going(u, 1n+k, w), l: T.Le(had, Sl.sold_of(v)) & Dr.Passes(He.site(u), w, v)) -> M.Both(He.Going(u, k, v), T.Le(had, Sl.sold_of(v))):
  (le, l1) = l
  (He.going_pass(u, k, w, v, h, l1), le)

def rolling_pass(+x: Rolls, +k: Nat, +w: B.Work, +v: B.Work, +h: Rolling(x, 1n+k, w), l: Dr.Passes(r_site(x), w, v)) -> Rolling(x, k, v):
  match x:
    case Rolls{+u, +had}:
      rolling_go(u, had, k, w, v, M.fst(He.Going(u, 1n+k, w), T.Le(had, Sl.sold_of(w)), h),
        Sd.pass_sold(had, Dr.parts_of(He.site(u)), Dr.tick_of(He.site(u)), Dr.item_of(He.site(u)), Dr.doors(He.site(u)), w, v, M.snd(He.Going(u, 1n+k, w), T.Le(had, Sl.sold_of(w)), h), l))

def settle_sold(+had: Nat, +b: Bool, +d: B.Cell, +i: Nat, +w: B.Work, +h: T.Le(had, Sl.sold_of(w))) -> T.Le(had, Sl.sold_of(B.requeue(b, d, i, w))):
  %Equal.sym(Nat, Sl.sold_of(B.requeue(b, d, i, w)), Sl.sold_of(w), Sl.sold_settle(b, d, i, w)) : T.Le(had, _)
  h

# r: what B.roll gives.
def head_after(r: B.Moved, +e: S.Hall, +t: B.Tick, +i: Nat, +front: Maybe<&2, Nat>, +rot: Game.Rot, +item: M.Item, +quick: Bool, +due: Dr.Due, +g: Nat, +xs: +List<Sp.Spot>, +n: Nat, +top: Nat, +had: Nat, +some: T.Le(1n, Dr.many(due)), +long: Bo.Long(S.h_r(e), item, quick),
  +calm: Li.Calm(g, Sp.r_owed(S.h_r(e)), Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item)), Sp.room(quick, False{}), 0n, A.pred(Dr.rear(due))), +re: M.Yes(Pl.reaches(Pl.p_kinds(S.h_p(e)), 0n, Dr.doors(He.site(He.Turn{e, t, i, front, rot, item, quick, True{}, due, g, xs, n, top})))),
  l: Dr.Left(~Rolls, ~u => k => w => Rolling(u, k, w), ~r_site, Rolls{He.Turn{e, t, i, front, rot, item, quick, True{}, due, g, xs, n, top}, had}, Sp.r_o(S.h_r(e)), Sp.r_v(S.h_r(e), quick), Sp.apart(quick), Sp.whole(quick), A.pred(Dr.rear(due)), r)) ->
    M.Both(Ru.Headed(e, i, item, quick, g, xs, n, top, B.settle(i, r)), T.Le(had, Sl.sold_of(B.settle(i, r)))):
  match r:
    case B.Moved{B.Belt{+load, +low, +nap}, +w}:
      (+d, l1) = l
      (+row, l2) = l1
      (el, l3) = l2
      (ez, l4) = l3
      (gh, l5) = l4
      (go, hs) = gh
      (tall, k) = l5
      (Rl.head_left(e, t, i, front, rot, item, quick, due, g, xs, n, top, some, long, calm, re, w, load, low, nap, d, row, el, ez, go, tall, k),
        settle_sold(had, B.cell_asleep(B.Belt{load, low, nap}), B.Belt{load, low, nap}, i, w, hs))
    case B.Moved{B.Smelt{+y0, +y1, +y2, +y3, +y4}, +w}:
      Empty.absurd(M.Both(Ru.Headed(e, i, item, quick, g, xs, n, top, B.settle(i, B.Moved{B.Smelt{y0, y1, y2, y3, y4}, w})), T.Le(had, Sl.sold_of(B.settle(i, B.Moved{B.Smelt{y0, y1, y2, y3, y4}, w})))), l)
    case B.Moved{B.Held{+y0, +y1, +y2, +y3, +y4, +y5, +y6}, +w}:
      Empty.absurd(M.Both(Ru.Headed(e, i, item, quick, g, xs, n, top, B.settle(i, B.Moved{B.Held{y0, y1, y2, y3, y4, y5, y6}, w})), T.Le(had, Sl.sold_of(B.settle(i, B.Moved{B.Held{y0, y1, y2, y3, y4, y5, y6}, w})))), l)
    case B.Moved{B.Lanes{+y0, +y1, +y2, +y3, +y4}, +w}:
      Empty.absurd(M.Both(Ru.Headed(e, i, item, quick, g, xs, n, top, B.settle(i, B.Moved{B.Lanes{y0, y1, y2, y3, y4}, w})), T.Le(had, Sl.sold_of(B.settle(i, B.Moved{B.Lanes{y0, y1, y2, y3, y4}, w})))), l)
    case B.Moved{B.Stock{+y0, +y1, +y2, +y3, +y4, +y5, +y6, +y7}, +w}:
      Empty.absurd(M.Both(Ru.Headed(e, i, item, quick, g, xs, n, top, B.settle(i, B.Moved{B.Stock{y0, y1, y2, y3, y4, y5, y6, y7}, w})), T.Le(had, Sl.sold_of(B.settle(i, B.Moved{B.Stock{y0, y1, y2, y3, y4, y5, y6, y7}, w})))), l)
    case B.Moved{B.Flips{+y0, +y1, +y2, +y3}, +w}:
      Empty.absurd(M.Both(Ru.Headed(e, i, item, quick, g, xs, n, top, B.settle(i, B.Moved{B.Flips{y0, y1, y2, y3}, w})), T.Le(had, Sl.sold_of(B.settle(i, B.Moved{B.Flips{y0, y1, y2, y3}, w})))), l)
    case B.Moved{B.Lift{+y0, +y1, +y2}, +w}:
      Empty.absurd(M.Both(Ru.Headed(e, i, item, quick, g, xs, n, top, B.settle(i, B.Moved{B.Lift{y0, y1, y2}, w})), T.Le(had, Sl.sold_of(B.settle(i, B.Moved{B.Lift{y0, y1, y2}, w})))), l)
    case B.Moved{B.Tray{+y0, +y1, +y2, +y3, +y4, +y5}, +w}:
      Empty.absurd(M.Both(Ru.Headed(e, i, item, quick, g, xs, n, top, B.settle(i, B.Moved{B.Tray{y0, y1, y2, y3, y4, y5}, w})), T.Le(had, Sl.sold_of(B.settle(i, B.Moved{B.Tray{y0, y1, y2, y3, y4, y5}, w})))), l)
    case B.Moved{B.Still{}, +w}:
      Empty.absurd(M.Both(Ru.Headed(e, i, item, quick, g, xs, n, top, B.settle(i, B.Moved{B.Still{}, w})), T.Le(had, Sl.sold_of(B.settle(i, B.Moved{B.Still{}, w})))), l)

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
  for +had: Nat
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
  for +hv: T.Le(had, Sl.sold_of(w))
  M.Both(Ru.Headed(e, i, item, quick, g, xs, n, top, B.settle(i, B.roll(load, nap, Sp.speed(quick), M.one(), S.h_parts(e), t, B.Lane{i, front, rot}, w))), T.Le(had, Sl.sold_of(B.settle(i, B.roll(load, nap, Sp.speed(quick), M.one(), S.h_parts(e), t, B.Lane{i, front, rot}, w)))))

def head_rolls(e, t, i, front, rot, item, quick, due, g, xs, n, top, had, w, load, nap, z, gears, some, long, calm, le, re, row, tall, get, st, ou, fu, hv):
  +u = {Rolls{He.Turn{e, t, i, front, rot, item, quick, True{}, due, g, xs, n, top}, had} : Rolls}
  +be = {Pu.belt_at(quick, S.h_r(e), z, Pu.gear_at(quick, S.h_r(e), z, gears)) : Fe.Belt(Sp.r_o(S.h_r(e)), Sp.r_g(S.h_r(e)), Pu.z_speed(z, quick), Sp.r_v(S.h_r(e), quick), Sp.apart(quick), Sp.whole(quick))}
  %Equal.sym(U32, Sp.speed(quick), Pu.z_speed(z, quick), Pu.speed_at(quick, S.h_r(e), z, gears)) : M.Both(Ru.Headed(e, i, item, quick, g, xs, n, top, B.settle(i, B.roll(load, nap, _, M.one(), S.h_parts(e), t, B.Lane{i, front, rot}, w))), T.Le(had, Sl.sold_of(B.settle(i, B.roll(load, nap, _, M.one(), S.h_parts(e), t, B.Lane{i, front, rot}, w)))))
  head_after(B.roll(load, nap, Pu.z_speed(z, quick), M.one(), S.h_parts(e), t, B.Lane{i, front, rot}, w), e, t, i, front, rot, item, quick, due, g, xs, n, top, had, some, long, calm, re,
    Dr.roll_is(~Rolls, ~u => k => w => Rolling(u, k, w), ~r_site, ~+u => +k => +w => +h => rolling_valves(u, k, w, h), ~+u => +k => +w => +v => +h => l => rolling_pass(u, k, w, v, h, l),
      load, due, Sp.r_o(S.h_r(e)), Sp.r_g(S.h_r(e)), Pu.z_speed(z, quick), Sp.r_v(S.h_r(e), quick), Sp.apart(quick), Sp.whole(quick), M.fst(Dr.Speed(Sp.r_o(S.h_r(e)), Sp.r_g(S.h_r(e)), Pu.z_speed(z, quick), Sp.r_v(S.h_r(e), quick), Sp.apart(quick)), Dr.Wide(Sp.r_o(S.h_r(e)), Sp.r_v(S.h_r(e), quick), Sp.apart(quick), Sp.whole(quick)), be), M.snd(Dr.Speed(Sp.r_o(S.h_r(e)), Sp.r_g(S.h_r(e)), Pu.z_speed(z, quick), Sp.r_v(S.h_r(e), quick), Sp.apart(quick)), Dr.Wide(Sp.r_o(S.h_r(e)), Sp.r_v(S.h_r(e), quick), Sp.apart(quick), Sp.whole(quick)), be), u, nap, w, some, row, tall,
      ((le, (xs, (st, ({==}, (get, (ou, fu)))))), hv)))
