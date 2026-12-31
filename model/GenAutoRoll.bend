import Base
import ./Arith.bend as A
import ./GenAutoGoes.bend as Go
import ./GenAutoDoor.bend as D
import ./GenAutoCert.bend as C
import ./GenAutoRead.bend as Rd
import ./GenAutoBoard.bend as Bo
import ./GenAutoCount.bend as Co
import ./GenAutoDrop.bend as De
import ./GenAutoFire.bend as Fi
import ./GenAutoFull.bend as Fl
import ./GenAutoHead.bend as He
import ./AutoLine.bend as Li
import ./GenAutoPut.bend as Pu
import ./GenAutoRun.bend as Ru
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
import ./Stock.bend as St
import ./ThreeFeed.bend as Fe
import ./Timing.bend as T

# The head of a line has items and is updated: the whole update.

# ---- From the belt's own update ----

# Everything a landing keeps says what stands at i.
def awake_belt(+r: Sp.Rule, +item: Nat, +quick: Bool, +p: G.Part, +c: G.Cell, +due: Dr.Due, +so: T.Le(1n, Dr.many(due)), h: Sp.Runs(r, item, quick, p, c, due)) -> {G.cell_asleep(c) == False{} : Bool}:
  (a, h1) = h
  (+b, h2) = h1
  (o, h3) = h2
  (l, h4) = h3
  (m, k) = h4
  match k:
    case Inl{+z}:
      %Equal.sym(G.Cell, c, Sp.belt_cell(c), b) : {G.cell_asleep(_) == False{} : Bool}
      %Equal.sym(Nat, Sp.nap_of(c), 0n, z) : {G.cell_asleep(G.Belt{Sp.load_of(c), Sp.low_of(c), _}) == False{} : Bool}
      {==}
    case Inr{+z}:
      Empty.absurd({G.cell_asleep(c) == False{} : Bool}, A.false_true((%z : T.Le(1n, Dr.many(_))
        so)))

def head_found(+e: S.Hall, +i: Nat, +item: Nat, +quick: Bool, +due: Dr.Due, +g: Nat, +xs: +List<C.Spot>, +n: Nat, +top: Nat, +w: G.Work, +ys: +List<C.Spot>, +load: G.Load, +d: Dr.Due, +some: T.Le(1n, Dr.many(due)),
  +so: He.Use(S.h_r(e), item), +st: Pu.Stand(e, Some{i}, ys, w), +sum: {Co.more_here(Nat.mul(Dr.many(d), Sp.item_worth(S.h_r(e))), Co.five(S.h_q(e), ys, item, Sp.r_m(S.h_r(e)))) == Co.more_here(Nat.mul(Dr.many(due), Sp.item_worth(S.h_r(e))), Co.five(S.h_q(e), xs, item, Sp.r_m(S.h_r(e)))) : Co.Five},
  +get: {List.get(&2, C.Spot, ys, i) == Some{C.Head{True{}, item, quick, due, g}} : Maybe<&2, C.Spot>}, +ou: Ta.Outlets(S.h_q(e), S.p_outs(S.h_p(e)), ys, 0n, 0n), +fu: Pu.Fuel(n, top, w),
  +row: Sp.Row(Sp.r_o(S.h_r(e)), Sp.r_v(S.h_r(e), quick), C.apart(quick), item, d, load), +tall: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), C.whole(quick), C.apart(quick))), +cu: Ru.Cutting(S.h_r(e), item, quick, g, d, ys),
  fo: Rd.Found(S.h_r(e), Pu.before(Some{i}, Se.todo_of(w)), Se.done_of(w), i, i, C.Head{True{}, item, quick, due, g}, S.h_parts(e), G.cells_of(w), S.h_olds(e))) ->
    Ru.Headed(e, i, item, quick, g, xs, n, top, G.settle(i, G.Moved{G.Belt{load, Sp.lowest(load), 0n}, w})):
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
def held_full(+e: S.Hall, +i: Nat, +ys: +List<C.Spot>, +w: G.Work, +item: Nat, +quick: Bool, +d: Dr.Due, +last: Nat, +x: Gd.Site, +use: M.Yes(G.needed(C.need(Sp.r_mk(S.h_r(e)), item))), +st: Pu.Stand(e, Some{i}, ys, w), +re: M.Yes(D.reaches(S.p_kinds(S.h_p(e)), 0n, Gd.doors(x))), +it: {Gd.item_of(x) == item : Nat},
  k: M.Both(T.Le(Dr.rear(d), last), Dr.Alive(d)) | Gd.Held(x, C.apart(quick), C.whole(quick), d, w)) -> St.OneOf(T.Le(Dr.rear(d), last), M.Both(T.Le(1n, Dr.many(d)), M.Both({d == Dr.jam(d, C.apart(quick), C.whole(quick)) : Dr.Due}, Fl.Full(ys, Sp.r_mk(S.h_r(e)), item)))):
  match k:
    case Inl{a}:
      (b, c) = a
      Inl{b}
    case Inr{a}:
      (ja, a1) = a
      (so, no) = a1
      Inr{(so, (ja, Fl.full_is(e, Some{i}, ys, w, item, use, Gd.doors(x), st, re, (%it : M.No(Mo.any(Gd.doors(x), G.cells_of(w), _))
        no))))}

def head_left(+e: S.Hall, +t: B.Tick, +i: Nat, +front: Maybe<&2, Nat>, +rot: Game.Rot, +item: Nat, +quick: Bool, +due: Dr.Due, +g: Nat, +xs: +List<C.Spot>, +n: Nat, +top: Nat, +some: T.Le(1n, Dr.many(due)), +long: Bo.Long(S.h_r(e), item, quick),
  +calm: Li.Calm(g, Sp.item_owed(S.h_r(e), item), Sp.item_worth(S.h_r(e)), C.room(quick, False{}), 0n, A.pred(Dr.rear(due))), +re: M.Yes(D.reaches(S.p_kinds(S.h_p(e)), 0n, Gd.doors(He.site(He.Turn{e, t, i, front, rot, item, quick, True{}, due, g, xs, n, top})))),
  +w: G.Work, +load: G.Load, +low: U32, +nap: Nat, +d: Dr.Due, +row: Sp.Row(Sp.r_o(S.h_r(e)), Sp.r_v(S.h_r(e), quick), C.apart(quick), item, d, load), +el: {low == Sp.lowest(load) : U32}, +ez: {nap == 0n : Nat},
  h: He.Going(He.Turn{e, t, i, front, rot, item, quick, True{}, due, g, xs, n, top}, Dr.many(d), w), +tall: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), C.whole(quick), C.apart(quick))),
  k: M.Both(T.Le(Dr.rear(d), A.pred(Dr.rear(due))), Dr.Alive(d)) | Gd.Held(He.site(He.Turn{e, t, i, front, rot, item, quick, True{}, due, g, xs, n, top}), C.apart(quick), C.whole(quick), d, w)) ->
    Ru.Headed(e, i, item, quick, g, xs, n, top, G.settle(i, G.Moved{G.Belt{load, low, nap}, w})):
  (+le, s) = h
  (+ys, r) = s
  (+st, r1) = r
  (+sum, r2) = r1
  (+get, r3) = r2
  (ou, fu) = r3
  +u = {He.Turn{e, t, i, front, rot, item, quick, True{}, due, g, xs, n, top} : He.Turn}
  %Equal.sym(U32, low, Sp.lowest(load), el) : Ru.Headed(e, i, item, quick, g, xs, n, top, G.settle(i, G.Moved{G.Belt{load, _, nap}, w}))
  %Equal.sym(Nat, nap, 0n, ez) : Ru.Headed(e, i, item, quick, g, xs, n, top, G.settle(i, G.Moved{G.Belt{load, Sp.lowest(load), _}, w}))
  head_found(e, i, item, quick, due, g, xs, n, top, w, ys, load, d, some, M.fst(He.Use(S.h_r(e), item), M.Yes(D.every(D.Makes{S.p_kinds(S.h_p(e)), True{}}, Gd.doors(He.site(u)))), le), st, sum, get, ou, fu, row, tall,
    Ru.credit_now(S.h_r(e), item, quick, g, d, Dr.rear(due), ys, calm, long, tall, held_full(e, i, ys, w, item, quick, d, A.pred(Dr.rear(due)), He.site(u), M.snd(Go.Free(Sp.r_mk(S.h_r(e))), M.Yes(G.needed(C.need(Sp.r_mk(S.h_r(e)), item))), M.fst(He.Use(S.h_r(e), item), M.Yes(D.every(D.Makes{S.p_kinds(S.h_p(e)), True{}}, Gd.doors(He.site(u)))), le)), st, re, {==}, k)),
    Fi.found(e, Some{i}, ys, w, i, C.Head{True{}, item, quick, due, g}, get, st))

# r: what G.roll gives.
def head_after(r: G.Moved, +e: S.Hall, +t: B.Tick, +i: Nat, +front: Maybe<&2, Nat>, +rot: Game.Rot, +item: Nat, +quick: Bool, +due: Dr.Due, +g: Nat, +xs: +List<C.Spot>, +n: Nat, +top: Nat, +some: T.Le(1n, Dr.many(due)), +long: Bo.Long(S.h_r(e), item, quick),
  +calm: Li.Calm(g, Sp.item_owed(S.h_r(e), item), Sp.item_worth(S.h_r(e)), C.room(quick, False{}), 0n, A.pred(Dr.rear(due))), +re: M.Yes(D.reaches(S.p_kinds(S.h_p(e)), 0n, Gd.doors(He.site(He.Turn{e, t, i, front, rot, item, quick, True{}, due, g, xs, n, top})))),
  l: Gd.Left(~He.Turn, ~u => k => w => He.Going(u, k, w), ~He.site, He.Turn{e, t, i, front, rot, item, quick, True{}, due, g, xs, n, top}, Sp.r_o(S.h_r(e)), Sp.r_v(S.h_r(e), quick), C.apart(quick), C.whole(quick), A.pred(Dr.rear(due)), r)) ->
    Ru.Headed(e, i, item, quick, g, xs, n, top, G.settle(i, r)):
  match r:
    case G.Moved{G.Belt{+load, +low, +nap}, +w}:
      (+d, l1) = l
      (+row, l2) = l1
      (el, l3) = l2
      (ez, l4) = l3
      (go, l5) = l4
      (tall, k) = l5
      head_left(e, t, i, front, rot, item, quick, due, g, xs, n, top, some, long, calm, re, w, load, low, nap, d, row, el, ez, go, tall, k)
    case G.Moved{G.Craft{+y0, +y1, +y3, +y4}, +w}:
      Empty.absurd(Ru.Headed(e, i, item, quick, g, xs, n, top, G.settle(i, G.Moved{G.Craft{y0, y1, y3, y4}, w})), l)
    case G.Moved{G.Held{+y0, +y1, +y2, +y3, +y4}, +w}:
      Empty.absurd(Ru.Headed(e, i, item, quick, g, xs, n, top, G.settle(i, G.Moved{G.Held{y0, y1, y2, y3, y4}, w})), l)
    case G.Moved{G.Lanes{+y0, +y1, +y2, +y3, +y4}, +w}:
      Empty.absurd(Ru.Headed(e, i, item, quick, g, xs, n, top, G.settle(i, G.Moved{G.Lanes{y0, y1, y2, y3, y4}, w})), l)
    case G.Moved{G.Stock{+y0, +y3, +y4, +y5, +y6, +y7}, +w}:
      Empty.absurd(Ru.Headed(e, i, item, quick, g, xs, n, top, G.settle(i, G.Moved{G.Stock{y0, y3, y4, y5, y6, y7}, w})), l)
    case G.Moved{G.Flips{+y0, +y1, +y2, +y3}, +w}:
      Empty.absurd(Ru.Headed(e, i, item, quick, g, xs, n, top, G.settle(i, G.Moved{G.Flips{y0, y1, y2, y3}, w})), l)
    case G.Moved{G.Lift{+y0, +y1, +y2}, +w}:
      Empty.absurd(Ru.Headed(e, i, item, quick, g, xs, n, top, G.settle(i, G.Moved{G.Lift{y0, y1, y2}, w})), l)
    case G.Moved{G.Tray{+y0, +y1, +y2, +y3, +y4, +y5}, +w}:
      Empty.absurd(Ru.Headed(e, i, item, quick, g, xs, n, top, G.settle(i, G.Moved{G.Tray{y0, y1, y2, y3, y4, y5}, w})), l)
    case G.Moved{G.Still{}, +w}:
      Empty.absurd(Ru.Headed(e, i, item, quick, g, xs, n, top, G.settle(i, G.Moved{G.Still{}, w})), l)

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
  Ru.Headed(e, i, item, quick, g, xs, n, top, G.settle(i, G.roll(load, nap, C.speed(quick), M.one(), S.h_parts(e), t, B.Lane{i, front, rot}, w)))

def head_rolls(e, t, i, front, rot, item, quick, due, g, xs, n, top, w, load, nap, z, gears, some, long, calm, le, re, row, tall, get, st, ou, fu):
  +u = {He.Turn{e, t, i, front, rot, item, quick, True{}, due, g, xs, n, top} : He.Turn}
  +be = {Pu.belt_at(quick, S.h_r(e), z, Pu.gear_at(quick, S.h_r(e), z, gears)) : Fe.Belt(Sp.r_o(S.h_r(e)), Rd.r_g(S.h_r(e)), Pu.z_speed(z, quick), Sp.r_v(S.h_r(e), quick), C.apart(quick), C.whole(quick))}
  %Equal.sym(U32, C.speed(quick), Pu.z_speed(z, quick), Pu.speed_at(quick, S.h_r(e), z, gears)) : Ru.Headed(e, i, item, quick, g, xs, n, top, G.settle(i, G.roll(load, nap, _, M.one(), S.h_parts(e), t, B.Lane{i, front, rot}, w)))
  head_after(G.roll(load, nap, Pu.z_speed(z, quick), M.one(), S.h_parts(e), t, B.Lane{i, front, rot}, w), e, t, i, front, rot, item, quick, due, g, xs, n, top, some, long, calm, re,
    Gd.roll_is(~He.Turn, ~u => k => w => He.Going(u, k, w), ~He.site, ~+u => +k => +w => +h => He.going_valves(u, k, w, h), ~+u => +k => +w => +v => +h => l => He.going_pass(u, k, w, v, h, l),
      load, due, Sp.r_o(S.h_r(e)), Rd.r_g(S.h_r(e)), Pu.z_speed(z, quick), Sp.r_v(S.h_r(e), quick), C.apart(quick), C.whole(quick), M.fst(Dr.Speed(Sp.r_o(S.h_r(e)), Rd.r_g(S.h_r(e)), Pu.z_speed(z, quick), Sp.r_v(S.h_r(e), quick), C.apart(quick)), Dr.Wide(Sp.r_o(S.h_r(e)), Sp.r_v(S.h_r(e), quick), C.apart(quick), C.whole(quick)), be), M.snd(Dr.Speed(Sp.r_o(S.h_r(e)), Rd.r_g(S.h_r(e)), Pu.z_speed(z, quick), Sp.r_v(S.h_r(e), quick), C.apart(quick)), Dr.Wide(Sp.r_o(S.h_r(e)), Sp.r_v(S.h_r(e), quick), C.apart(quick), C.whole(quick)), be), u, nap, w, some, row, tall,
      (le, (xs, (st, ({==}, (get, (ou, fu))))))))
