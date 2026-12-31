import Base
import ./Arith.bend as A
import ./GenAutoDoor.bend as D
import ./GenAutoCert.bend as C
import ./GenAutoRead.bend as Rd
import ./GenAutoBoard.bend as Bo
import ./GenAutoHead.bend as He
import ./AutoLine.bend as Li
import ./GenAutoPut.bend as Pu
import ./GenAutoRoll.bend as Rl
import ./GenAutoRun.bend as Ru
import ./GenAutoSell.bend as Sl
import ./GenAutoSold.bend as Sd
import ./GenAutoSpot.bend as Sp
import ./GenAutoState.bend as S
import ./GenAutoTally.bend as Ta
import ./Blocks.bend as B
import ./Drift.bend as Dr
import ./GenDrift.bend as Gd
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./GenMoves.bend as Mo
import ./ThreeFeed.bend as Fe
import ./Timing.bend as T

# The whole update of the first belt of a line once more (AutoRoll), and what was sold stays sold.

# ---- What was sold stays sold meanwhile ----

type Rolls is Data:
  Rolls{u: He.Turn, had: Nat}

def r_site(u: Rolls) -> Gd.Site:
  match u:
    case Rolls{u, had}:
      He.site(u)

def Rolling(+x: Rolls, +k: Nat, +w: G.Work) -> Data:
  match x:
    case Rolls{+u, +had}:
      M.Both(He.Going(u, k, w), T.Le(had, Sl.sold_of(w)))

def rolling_valves(+x: Rolls, +k: Nat, +w: G.Work, +h: Rolling(x, k, w)) -> Mo.Valves(Gd.parts_of(r_site(x)), G.cells_of(w)):
  match x:
    case Rolls{+u, +had}:
      He.going_valves(u, k, w, M.fst(He.Going(u, k, w), T.Le(had, Sl.sold_of(w)), h))

def rolling_go(+u: He.Turn, +had: Nat, +k: Nat, +w: G.Work, +v: G.Work, +h: He.Going(u, 1n+k, w), l: T.Le(had, Sl.sold_of(v)) & Gd.Passes(He.site(u), w, v)) -> M.Both(He.Going(u, k, v), T.Le(had, Sl.sold_of(v))):
  (le, l1) = l
  (He.going_pass(u, k, w, v, h, l1), le)

def rolling_pass(+x: Rolls, +k: Nat, +w: G.Work, +v: G.Work, +h: Rolling(x, 1n+k, w), l: Gd.Passes(r_site(x), w, v)) -> Rolling(x, k, v):
  match x:
    case Rolls{+u, +had}:
      rolling_go(u, had, k, w, v, M.fst(He.Going(u, 1n+k, w), T.Le(had, Sl.sold_of(w)), h),
        Sd.pass_sold(had, Gd.parts_of(He.site(u)), Gd.tick_of(He.site(u)), Gd.item_of(He.site(u)), Gd.doors(He.site(u)), w, v, M.snd(He.Going(u, 1n+k, w), T.Le(had, Sl.sold_of(w)), h), l))

def settle_sold(+had: Nat, +b: Bool, +d: G.Cell, +i: Nat, +w: G.Work, +h: T.Le(had, Sl.sold_of(w))) -> T.Le(had, Sl.sold_of(G.requeue(b, d, i, w))):
  %Equal.sym(Nat, Sl.sold_of(G.requeue(b, d, i, w)), Sl.sold_of(w), Sl.sold_settle(b, d, i, w)) : T.Le(had, _)
  h

# r: what G.roll gives.
def head_after(r: G.Moved, +e: S.Hall, +t: B.Tick, +i: Nat, +front: Maybe<&2, Nat>, +rot: Game.Rot, +item: Nat, +quick: Bool, +due: Dr.Due, +g: Nat, +xs: +List<C.Spot>, +n: Nat, +top: Nat, +had: Nat, +some: T.Le(1n, Dr.many(due)), +long: Bo.Long(S.h_r(e), item, quick),
  +calm: Li.Calm(g, Sp.item_owed(S.h_r(e), item), Sp.item_worth(S.h_r(e)), C.room(quick, False{}), 0n, A.pred(Dr.rear(due))), +re: M.Yes(D.reaches(S.p_kinds(S.h_p(e)), 0n, Gd.doors(He.site(He.Turn{e, t, i, front, rot, item, quick, True{}, due, g, xs, n, top})))),
  l: Gd.Left(~Rolls, ~u => k => w => Rolling(u, k, w), ~r_site, Rolls{He.Turn{e, t, i, front, rot, item, quick, True{}, due, g, xs, n, top}, had}, Sp.r_o(S.h_r(e)), Sp.r_v(S.h_r(e), quick), C.apart(quick), C.whole(quick), A.pred(Dr.rear(due)), r)) ->
    M.Both(Ru.Headed(e, i, item, quick, g, xs, n, top, G.settle(i, r)), T.Le(had, Sl.sold_of(G.settle(i, r)))):
  match r:
    case G.Moved{G.Belt{+load, +low, +nap}, +w}:
      (+d, l1) = l
      (+row, l2) = l1
      (el, l3) = l2
      (ez, l4) = l3
      (gh, l5) = l4
      (go, hs) = gh
      (tall, k) = l5
      (Rl.head_left(e, t, i, front, rot, item, quick, due, g, xs, n, top, some, long, calm, re, w, load, low, nap, d, row, el, ez, go, tall, k),
        settle_sold(had, G.cell_asleep(G.Belt{load, low, nap}), G.Belt{load, low, nap}, i, w, hs))
    case G.Moved{G.Craft{+y0, +y1, +y3, +y4}, +w}:
      Empty.absurd(M.Both(Ru.Headed(e, i, item, quick, g, xs, n, top, G.settle(i, G.Moved{G.Craft{y0, y1, y3, y4}, w})), T.Le(had, Sl.sold_of(G.settle(i, G.Moved{G.Craft{y0, y1, y3, y4}, w})))), l)
    case G.Moved{G.Held{+y0, +y1, +y2, +y3, +y4}, +w}:
      Empty.absurd(M.Both(Ru.Headed(e, i, item, quick, g, xs, n, top, G.settle(i, G.Moved{G.Held{y0, y1, y2, y3, y4}, w})), T.Le(had, Sl.sold_of(G.settle(i, G.Moved{G.Held{y0, y1, y2, y3, y4}, w})))), l)
    case G.Moved{G.Lanes{+y0, +y1, +y2, +y3, +y4}, +w}:
      Empty.absurd(M.Both(Ru.Headed(e, i, item, quick, g, xs, n, top, G.settle(i, G.Moved{G.Lanes{y0, y1, y2, y3, y4}, w})), T.Le(had, Sl.sold_of(G.settle(i, G.Moved{G.Lanes{y0, y1, y2, y3, y4}, w})))), l)
    case G.Moved{G.Stock{+y0, +y3, +y4, +y5, +y6, +y7}, +w}:
      Empty.absurd(M.Both(Ru.Headed(e, i, item, quick, g, xs, n, top, G.settle(i, G.Moved{G.Stock{y0, y3, y4, y5, y6, y7}, w})), T.Le(had, Sl.sold_of(G.settle(i, G.Moved{G.Stock{y0, y3, y4, y5, y6, y7}, w})))), l)
    case G.Moved{G.Flips{+y0, +y1, +y2, +y3}, +w}:
      Empty.absurd(M.Both(Ru.Headed(e, i, item, quick, g, xs, n, top, G.settle(i, G.Moved{G.Flips{y0, y1, y2, y3}, w})), T.Le(had, Sl.sold_of(G.settle(i, G.Moved{G.Flips{y0, y1, y2, y3}, w})))), l)
    case G.Moved{G.Lift{+y0, +y1, +y2}, +w}:
      Empty.absurd(M.Both(Ru.Headed(e, i, item, quick, g, xs, n, top, G.settle(i, G.Moved{G.Lift{y0, y1, y2}, w})), T.Le(had, Sl.sold_of(G.settle(i, G.Moved{G.Lift{y0, y1, y2}, w})))), l)
    case G.Moved{G.Tray{+y0, +y1, +y2, +y3, +y4, +y5}, +w}:
      Empty.absurd(M.Both(Ru.Headed(e, i, item, quick, g, xs, n, top, G.settle(i, G.Moved{G.Tray{y0, y1, y2, y3, y4, y5}, w})), T.Le(had, Sl.sold_of(G.settle(i, G.Moved{G.Tray{y0, y1, y2, y3, y4, y5}, w})))), l)
    case G.Moved{G.Still{}, +w}:
      Empty.absurd(M.Both(Ru.Headed(e, i, item, quick, g, xs, n, top, G.settle(i, G.Moved{G.Still{}, w})), T.Le(had, Sl.sold_of(G.settle(i, G.Moved{G.Still{}, w})))), l)

# The site's own facts: what was checked of the head.
law head_rolls:
  for +e: S.Hall
  for +t: B.Tick
  for +i: Nat
  for +front: Maybe<&2, Nat>
  for +rot: Game.Rot
  for +item: Nat
  for +quick: Bool
  for +due: Dr.Due
  for +g: Nat
  for +xs: +List<C.Spot>
  for +n: Nat
  for +top: Nat
  for +had: Nat
  for +w: G.Work
  for +load: G.Load
  for +nap: Nat
  for +z: Pu.Sizes
  for +gears: Pu.Gears(S.h_r(e), z)
  for +some: T.Le(1n, Dr.many(due))
  for +long: Bo.Long(S.h_r(e), item, quick)
  for +calm: Li.Calm(g, Sp.item_owed(S.h_r(e), item), Sp.item_worth(S.h_r(e)), C.room(quick, False{}), 0n, A.pred(Dr.rear(due)))
  for +le: He.Leads(He.Turn{e, t, i, front, rot, item, quick, True{}, due, g, xs, n, top})
  for +re: M.Yes(D.reaches(S.p_kinds(S.h_p(e)), 0n, Gd.doors(He.site(He.Turn{e, t, i, front, rot, item, quick, True{}, due, g, xs, n, top}))))
  for +row: Sp.Row(Sp.r_o(S.h_r(e)), Sp.r_v(S.h_r(e), quick), C.apart(quick), item, due, load)
  for +tall: T.Le(Dr.rear(due), 1n+Dr.roof(Dr.many(due), C.whole(quick), C.apart(quick)))
  for +get: {List.get(&2, C.Spot, xs, i) == Some{C.Head{True{}, item, quick, due, g}} : Maybe<&2, C.Spot>}
  for +st: Pu.Stand(e, Some{i}, xs, w)
  for +ou: Ta.Outlets(S.h_q(e), S.p_outs(S.h_p(e)), xs, 0n, 0n)
  for +fu: Pu.Fuel(n, top, w)
  for +hv: T.Le(had, Sl.sold_of(w))
  M.Both(Ru.Headed(e, i, item, quick, g, xs, n, top, G.settle(i, G.roll(load, nap, C.speed(quick), M.one(), S.h_parts(e), t, B.Lane{i, front, rot}, w))), T.Le(had, Sl.sold_of(G.settle(i, G.roll(load, nap, C.speed(quick), M.one(), S.h_parts(e), t, B.Lane{i, front, rot}, w)))))

def head_rolls(e, t, i, front, rot, item, quick, due, g, xs, n, top, had, w, load, nap, z, gears, some, long, calm, le, re, row, tall, get, st, ou, fu, hv):
  +u = {Rolls{He.Turn{e, t, i, front, rot, item, quick, True{}, due, g, xs, n, top}, had} : Rolls}
  +be = {Pu.belt_at(quick, S.h_r(e), z, Pu.gear_at(quick, S.h_r(e), z, gears)) : Fe.Belt(Sp.r_o(S.h_r(e)), Rd.r_g(S.h_r(e)), Pu.z_speed(z, quick), Sp.r_v(S.h_r(e), quick), C.apart(quick), C.whole(quick))}
  %Equal.sym(U32, C.speed(quick), Pu.z_speed(z, quick), Pu.speed_at(quick, S.h_r(e), z, gears)) : M.Both(Ru.Headed(e, i, item, quick, g, xs, n, top, G.settle(i, G.roll(load, nap, _, M.one(), S.h_parts(e), t, B.Lane{i, front, rot}, w))), T.Le(had, Sl.sold_of(G.settle(i, G.roll(load, nap, _, M.one(), S.h_parts(e), t, B.Lane{i, front, rot}, w)))))
  head_after(G.roll(load, nap, Pu.z_speed(z, quick), M.one(), S.h_parts(e), t, B.Lane{i, front, rot}, w), e, t, i, front, rot, item, quick, due, g, xs, n, top, had, some, long, calm, re,
    Gd.roll_is(~Rolls, ~u => k => w => Rolling(u, k, w), ~r_site, ~+u => +k => +w => +h => rolling_valves(u, k, w, h), ~+u => +k => +w => +v => +h => l => rolling_pass(u, k, w, v, h, l),
      load, due, Sp.r_o(S.h_r(e)), Rd.r_g(S.h_r(e)), Pu.z_speed(z, quick), Sp.r_v(S.h_r(e), quick), C.apart(quick), C.whole(quick), M.fst(Dr.Speed(Sp.r_o(S.h_r(e)), Rd.r_g(S.h_r(e)), Pu.z_speed(z, quick), Sp.r_v(S.h_r(e), quick), C.apart(quick)), Dr.Wide(Sp.r_o(S.h_r(e)), Sp.r_v(S.h_r(e), quick), C.apart(quick), C.whole(quick)), be), M.snd(Dr.Speed(Sp.r_o(S.h_r(e)), Rd.r_g(S.h_r(e)), Pu.z_speed(z, quick), Sp.r_v(S.h_r(e), quick), C.apart(quick)), Dr.Wide(Sp.r_o(S.h_r(e)), Sp.r_v(S.h_r(e), quick), C.apart(quick), C.whole(quick)), be), u, nap, w, some, row, tall,
      ((le, (xs, (st, ({==}, (get, (ou, fu)))))), hv)))
