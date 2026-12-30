import Base
import ./Arith.bend as A
import ./AutoBoard.bend as Bo
import ./AutoDoor.bend as D
import ./AutoDrop.bend as De
import ./AutoEnd.bend as Ed
import ./AutoFire.bend as Fi
import ./AutoFuel.bend as Fu
import ./AutoPlan.bend as Pl
import ./AutoPut.bend as Pu
import ./AutoRoll.bend as Rl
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

# The update of an outlet: what reaches its end is sold.

def sold_of(w: B.Work) -> Nat:
  match w:
    case B.Work{cells, done, todo, sold, wrong, lost}:
      sold

# e: the print, xs: the spots, which stay. had: sold before and on the belt.
type Shop is Data:
  Shop{e: S.Hall, t: B.Tick, i: Nat, front: Maybe<&2, Nat>, rot: Game.Rot, xs: +List<Sp.Spot>, n: Nat, top: Nat, had: Nat}

def site(u: Shop) -> Dr.Site:
  match u:
    case Shop{e, t, i, front, rot, xs, n, top, had}:
      Dr.Site{S.h_parts(e), t, i, front, rot, M.Silicon{}}

def Selling(+u: Shop, +k: Nat, +w: B.Work) -> Data:
  match u:
    case Shop{+e, +t, +i, +front, +rot, +xs, +n, +top, +had}:
      M.Both(M.Yes(Pl.every(Pl.Sells{}, Dr.doors(Dr.Site{S.h_parts(e), t, i, front, rot, M.Silicon{}}))), M.Both(Pu.Stand(e, Some{i}, xs, w), M.Both(Pu.Fuel(n, top, w), {Nat.add(sold_of(w), k) == had : Nat})))

def selling_valves(+u: Shop, +k: Nat, +w: B.Work, +h: Selling(u, k, w)) -> Mo.Valves(Dr.parts_of(site(u)), B.cells_of(w)):
  match u:
    case Shop{+e, +t, +i, +front, +rot, +xs, +n, +top, +had}:
      (l, r) = h
      (+st, r1) = r
      S.b_valves(e, xs, B.cells_of(w), Pu.before(Some{i}, Se.todo_of(w)), Se.done_of(w), Fi.in_todo(e, Some{i}, xs, w, st))

# One silicon is shipped.
def shipped(+e: S.Hall, +i: Nat, +xs: +List<Sp.Spot>, +n: Nat, +top: Nat, +had: Nat, +k: Nat, w: B.Work, +st: Pu.Stand(e, Some{i}, xs, w), +fu: Pu.Fuel(n, top, w), +s: {Nat.add(sold_of(w), 1n+k) == had : Nat}) ->
    M.Both(Pu.Stand(e, Some{i}, xs, B.ship(M.Silicon{}, w)), M.Both(Pu.Fuel(n, top, B.ship(M.Silicon{}, w)), {Nat.add(sold_of(B.ship(M.Silicon{}, w)), k) == had : Nat})):
  match w:
    case B.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      (st, (fu, Equal.trans(Nat, 1n+Nat.add(sold, k), Nat.add(sold, 1n+k), had, Equal.sym(Nat, Nat.add(sold, 1n+k), 1n+Nat.add(sold, k), A.add_succ(sold, k)), s)))

# ---- An item that leaves ----

def into_sink(part: Maybe<&2, B.Part>, +h: M.Yes(Pl.is_sink(part))) -> {part == Some{B.Sink{}} : Maybe<&2, B.Part>}:
  match part:
    case Some{B.Sink{}}:
      {==}
    case None{}:
      Empty.absurd({None{} == Some{B.Sink{}} : Maybe<&2, B.Part>}, M.clash(h))
    case Some{B.Track{+y0, +y1, +y2, +y3, +y4}}:
      Empty.absurd({Some{B.Track{y0, y1, y2, y3, y4}} == Some{B.Sink{}} : Maybe<&2, B.Part>}, M.clash(h))
    case Some{B.Oven{+y0, +y1, +y2, +y3}}:
      Empty.absurd({Some{B.Oven{y0, y1, y2, y3}} == Some{B.Sink{}} : Maybe<&2, B.Part>}, M.clash(h))
    case Some{B.Hub{+y0}}:
      Empty.absurd({Some{B.Hub{y0}} == Some{B.Sink{}} : Maybe<&2, B.Part>}, M.clash(h))
    case Some{B.Cross{+y0}}:
      Empty.absurd({Some{B.Cross{y0}} == Some{B.Sink{}} : Maybe<&2, B.Part>}, M.clash(h))
    case Some{B.Gate{+y0, +y1, +y2}}:
      Empty.absurd({Some{B.Gate{y0, y1, y2}} == Some{B.Sink{}} : Maybe<&2, B.Part>}, M.clash(h))
    case Some{B.Span{+y0, +y1, +y2, +y3, +y4}}:
      Empty.absurd({Some{B.Span{y0, y1, y2, y3, y4}} == Some{B.Sink{}} : Maybe<&2, B.Part>}, M.clash(h))
    case Some{B.Lifter{+y0, +y1, +y2}}:
      Empty.absurd({Some{B.Lifter{y0, y1, y2}} == Some{B.Sink{}} : Maybe<&2, B.Part>}, M.clash(h))
    case Some{B.Stack{+y0, +y1, +y2}}:
      Empty.absurd({Some{B.Stack{y0, y1, y2}} == Some{B.Sink{}} : Maybe<&2, B.Part>}, M.clash(h))
    case Some{B.Fixed{}}:
      Empty.absurd({Some{B.Fixed{}} == Some{B.Sink{}} : Maybe<&2, B.Part>}, M.clash(h))

def sink_land(d: Mo.Door, +t: B.Tick, +w: B.Work, +h: M.Yes(Pl.passes(Pl.Sells{}, d))) -> {Mo.land(d, M.Silicon{}, t, w) == B.ship(M.Silicon{}, w) : B.Work}:
  match d:
    case Mo.Door{+to, +dir, +f, +part}:
      %Equal.sym(Maybe<&2, B.Part>, part, Some{B.Sink{}}, into_sink(part, h)) : {Mo.land(Mo.Door{to, dir, f, _}, M.Silicon{}, t, w) == B.ship(M.Silicon{}, w) : B.Work}
      {==}

def sink_takes(d: Mo.Door, +cells: +List<B.Cell>, +h: M.Yes(Pl.passes(Pl.Sells{}, d))) -> M.Yes(Mo.takes(cells, M.Silicon{}, d)):
  match d:
    case Mo.Door{+to, +dir, +f, +part}:
      %Equal.sym(Maybe<&2, B.Part>, part, Some{B.Sink{}}, into_sink(part, h)) : M.Yes(Mo.taker(_, B.cell_at(cells, to), dir, f, M.Silicon{}))
      {==}

# An outlet is never stuck.
def never_stuck(es: +List<Mo.Door>, +cells: +List<B.Cell>, +some: M.Yes(Pl.is_con(es)), +h: M.Yes(Pl.every(Pl.Sells{}, es)), +no: {Mo.any(es, cells, M.Silicon{}) == False{} : Bool}) -> Empty:
  match es:
    case Nil{}:
      M.clash(some)
    case Con{+d, +r}:
      A.true_false((%no : {True{} == _ : Bool}
        %Equal.sym(Bool, Mo.takes(cells, M.Silicon{}, d), True{}, sink_takes(d, cells, M.left(Pl.passes(Pl.Sells{}, d), Pl.every(Pl.Sells{}, r), h))) : {True{} == (_ || Mo.any(r, cells, M.Silicon{})) : Bool}
        {==}))

def every_door(+q: Pl.Test, es: +List<Mo.Door>, +d: Mo.Door, +h: M.Yes(Pl.every(q, es)), i: Mo.In(d, es)) -> M.Yes(Pl.passes(q, d)):
  Pl.every_in(q, es, d, h, i)

def sold_same(w: B.Work, +ds: +List<B.Cell>) -> {sold_of(Mo.recell(w, ds)) == sold_of(w) : Nat}:
  match w:
    case B.Work{cells, done, todo, sold, wrong, lost}:
      {==}

def selling_on(+e: S.Hall, +t: B.Tick, +i: Nat, +front: Maybe<&2, Nat>, +rot: Game.Rot, +xs: +List<Sp.Spot>, +n: Nat, +top: Nat, +had: Nat, +k: Nat, +w: B.Work, +v: B.Work, +ds: +List<B.Cell>, +d: Mo.Door,
  +ev: M.Yes(Pl.every(Pl.Sells{}, Dr.doors(Dr.Site{S.h_parts(e), t, i, front, rot, M.Silicon{}}))), +st: Pu.Stand(e, Some{i}, xs, w), +fu: Pu.Fuel(n, top, w), +s: {Nat.add(sold_of(w), 1n+k) == had : Nat},
  +fl: Mo.Flipped(S.h_parts(e), B.cells_of(w), ds), +pa: M.Yes(Pl.passes(Pl.Sells{}, d)), +eq: {v == Mo.land(d, M.Silicon{}, t, Mo.recell(w, ds)) : B.Work}) -> Selling(Shop{e, t, i, front, rot, xs, n, top, had}, k, v):
  (ev, (%Equal.sym(B.Work, v, B.ship(M.Silicon{}, Mo.recell(w, ds)), Equal.trans(B.Work, v, Mo.land(d, M.Silicon{}, t, Mo.recell(w, ds)), B.ship(M.Silicon{}, Mo.recell(w, ds)), eq, sink_land(d, t, Mo.recell(w, ds), pa))) :
      M.Both(Pu.Stand(e, Some{i}, xs, _), M.Both(Pu.Fuel(n, top, _), {Nat.add(sold_of(_), k) == had : Nat}))
    shipped(e, i, xs, n, top, had, k, Mo.recell(w, ds), Fu.stand_flip(e, Some{i}, xs, w, ds, fl, st), Fu.fuel_flip(n, top, S.h_parts(e), w, ds, fl, fu),
      (%Equal.sym(Nat, sold_of(Mo.recell(w, ds)), sold_of(w), sold_same(w, ds)) : {Nat.add(_, 1n+k) == had : Nat}
        s))))

def selling_pass(+u: Shop, +k: Nat, +w: B.Work, +v: B.Work, +h: Selling(u, 1n+k, w), l: Dr.Passes(site(u), w, v)) -> Selling(u, k, v):
  match u:
    case Shop{+e, +t, +i, +front, +rot, +xs, +n, +top, +had}:
      (+ev, r) = h
      (st, r1) = r
      (fu, s) = r1
      (+ds, l1) = l
      (+d, l2) = l1
      (fl, l3) = l2
      (in, l4) = l3
      (tk, eq) = l4
      selling_on(e, t, i, front, rot, xs, n, top, had, k, w, v, ds, d, ev, st, fu, s, fl,
        Pl.every_in(Pl.Sells{}, Dr.doors(Dr.Site{S.h_parts(e), t, i, front, rot, M.Silicon{}}), d, ev, in), eq)

# ---- The update ends ----

# d: what is on the belt after it.
def Sold(+e: S.Hall, +i: Nat, +quick: Bool, +side: Bool, +s: Nat, +xs: +List<Sp.Spot>, +n: Nat, +top: Nat, +had: Nat, +out: B.Work) -> Data:
  Sigma<&2, &2, Dr.Due, +d => M.Both(Pu.Stand(e, None{}, List.set(&2, Sp.Spot, xs, i, Sp.Drain{False{}, quick, side, d, s}), out), M.Both(Pu.Fuel(n, 1n+top, out), {Nat.add(sold_of(out), Dr.many(d)) == had : Nat}))>

def sold_settle(b: Bool, +d: B.Cell, +i: Nat, w: B.Work) -> {sold_of(B.requeue(b, d, i, w)) == sold_of(w) : Nat}:
  match b w:
    case True{} B.Work{cells, done, todo, sold, wrong, lost}:
      {==}
    case False{} B.Work{cells, done, todo, sold, wrong, lost}:
      {==}

# rear: how far its last item had to go, now: after the update.
def sooner_go(rear: Nat, +now: Nat, +r: Nat, +s: Nat, +some: T.Le(1n, Nat.add(r, s)), +h: T.Le(1n+rear, Nat.add(Nat.add(r, s), 1n)), +le: T.Le(now, A.pred(rear))) -> T.Le(1n+now, Nat.add(Nat.add(r, s), 0n)):
  match rear:
    case 0n:
      T.lin(T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.K{0n}}}, [T.Claim{T.V{0n}, T.K{0n}}, T.Claim{T.K{1n}, T.Plus{T.V{1n}, T.V{2n}}}], [now, r, s], (le, (some, Unit{})), {==})
    case 1n++k:
      T.lin(T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.K{0n}}}, [T.Claim{T.V{0n}, T.V{3n}}, T.Claim{T.Plus{T.K{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.K{1n}}}], [now, r, s, k], (le, (h, Unit{})), {==})

def sooner(+rear: Nat, +now: Nat, +r: Nat, +s: Nat, +some: T.Le(1n, Nat.add(r, s)), +h: T.Le(1n+rear, Nat.add(Nat.add(r, s), 1n)), +le: T.Le(now, A.pred(rear))) -> T.Le(1n+now, Nat.add(Nat.add(r, s), 0n)):
  sooner_go(rear, now, r, s, some, h, le)

def sell_fit(+r: Sp.Rule, +quick: Bool, +side: Bool, +due: Dr.Due, +d: Dr.Due, +s: Nat, +p: B.Part, +c: B.Cell, +c0: B.Cell, +load: M.Load, +row: Dr.Row(Sp.r_o(r), Sp.r_v(r, quick), Sp.apart(quick), M.Silicon{}, d, load), +tall: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), Sp.whole(quick), Sp.apart(quick))),
  +le: T.Le(Dr.rear(d), A.pred(Dr.rear(due))), +rp: T.Le(1n, Nat.add(Sp.room(quick, side), s)), h: Sp.Fit(r, p, Sp.Drain{True{}, quick, side, due, s}, c, c0)) -> Sp.Fit(r, p, Sp.Drain{False{}, quick, side, d, s}, B.Belt{load, Dr.lowest(load), 0n}, c0):
  (nm, h1) = h
  (ru, h2) = h1
  (ti, re) = h2
  +rf = {Dr.roof(Dr.many(d), Sp.whole(quick), Sp.apart(quick)) : Nat}
  (nm, ((De.part_is(r, M.Silicon{}, quick, p, c, due, ru), ({==}, (row, (A.le_trans(Dr.rear(d), rf, 1n+rf, tall, A.le_succ(rf)), (A.le_refl(T.val(Dr.lowest(load))), Inl{{==}}))))),
    (sooner(Dr.rear(due), Dr.rear(d), Sp.room(quick, side), s, rp, ti, le), re)))

# ---- The whole update ----

def room_some(quick: Bool, side: Bool, +s: Nat) -> T.Le(1n, Nat.add(Sp.room(quick, side), s)):
  match quick side:
    case True{} True{}:
      A.le_add_r(1n, 2n+s)
    case True{} False{}:
      A.le_add_r(1n, 6n+s)
    case False{} True{}:
      A.le_add_r(1n, 7n+s)
    case False{} False{}:
      A.le_add_r(1n, 16n+s)

def sell_found(+e: S.Hall, +i: Nat, +quick: Bool, +side: Bool, +due: Dr.Due, +s: Nat, +xs: +List<Sp.Spot>, +n: Nat, +top: Nat, +had: Nat, +w: B.Work, +load: M.Load, +d: Dr.Due, +some: T.Le(1n, Dr.many(due)), +st: Pu.Stand(e, Some{i}, xs, w), +fu: Pu.Fuel(n, top, w), +so: {Nat.add(sold_of(w), Dr.many(d)) == had : Nat},
  +get: {List.get(&2, Sp.Spot, xs, i) == Some{Sp.Drain{True{}, quick, side, due, s}} : Maybe<&2, Sp.Spot>}, +row: Dr.Row(Sp.r_o(S.h_r(e)), Sp.r_v(S.h_r(e), quick), Sp.apart(quick), M.Silicon{}, d, load), +tall: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), Sp.whole(quick), Sp.apart(quick))), +le: T.Le(Dr.rear(d), A.pred(Dr.rear(due))),
  fo: Sp.Found(S.h_r(e), Pu.before(Some{i}, Se.todo_of(w)), Se.done_of(w), i, i, Sp.Drain{True{}, quick, side, due, s}, S.h_parts(e), B.cells_of(w), S.h_olds(e))) -> Sold(e, i, quick, side, s, xs, n, top, had, B.settle(i, B.Moved{B.Belt{load, Dr.lowest(load), 0n}, w})):
  (+p, r1) = fo
  (+c, r2) = r1
  (+c0, r3) = r2
  (gs, r4) = r3
  (g1, g23) = gs
  (g2, g3) = g23
  (+fit, q) = r4
  +ru = {De.drain_runs(S.h_r(e), p, c, c0, True{}, quick, side, due, s, fit) : Sp.Runs(S.h_r(e), M.Silicon{}, quick, p, c, due)}
  +dd = {B.Belt{load, Dr.lowest(load), 0n} : B.Cell}
  (d, (Ed.stand_end(e, xs, w, i, p, c, c0, Sp.Drain{True{}, quick, side, due, s}, Sp.Drain{False{}, quick, side, d, s}, dd, get, g1, g3, De.track_plain(quick, p, De.part_is(S.h_r(e), M.Silicon{}, quick, p, c, due, ru)), {==}, {==}, {==}, {==},
      sell_fit(S.h_r(e), quick, side, due, d, s, p, c, c0, load, row, tall, le, room_some(quick, side, s), fit), q, st),
    (Ed.fuel_end(n, top, w, i, c, dd, g2, Rl.awake_belt(S.h_r(e), M.Silicon{}, quick, p, c, due, some, ru), fu),
      (%Equal.sym(Nat, sold_of(B.requeue(False{}, dd, i, w)), sold_of(w), sold_settle(False{}, dd, i, w)) : {Nat.add(_, Dr.many(d)) == had : Nat}
        so))))

def not_held(+es: +List<Mo.Door>, +w: B.Work, +d: Dr.Due, +c: Nat, +j: Nat, +last: Nat, +x: Dr.Site, +con: M.Yes(Pl.is_con(Dr.doors(x))), +ev: M.Yes(Pl.every(Pl.Sells{}, Dr.doors(x))), +it: {Dr.item_of(x) == M.Silicon{} : M.Item}, k: M.Both(T.Le(Dr.rear(d), last), Dr.Alive(d)) | Dr.Held(x, c, j, d, w)) -> T.Le(Dr.rear(d), last):
  match k:
    case Inl{a}:
      (b, c2) = a
      b
    case Inr{a}:
      (ja, a1) = a
      (so, no) = a1
      Empty.absurd(T.Le(Dr.rear(d), last), never_stuck(Dr.doors(x), B.cells_of(w), con, ev, (%it : {Mo.any(Dr.doors(x), B.cells_of(w), _) == False{} : Bool}
        no)))

def sell_left(+e: S.Hall, +t: B.Tick, +i: Nat, +front: Maybe<&2, Nat>, +rot: Game.Rot, +quick: Bool, +side: Bool, +due: Dr.Due, +s: Nat, +xs: +List<Sp.Spot>, +n: Nat, +top: Nat, +had: Nat, +some: T.Le(1n, Dr.many(due)), +con: M.Yes(Pl.is_con(Dr.doors(Dr.Site{S.h_parts(e), t, i, front, rot, M.Silicon{}}))),
  +get: {List.get(&2, Sp.Spot, xs, i) == Some{Sp.Drain{True{}, quick, side, due, s}} : Maybe<&2, Sp.Spot>}, +w: B.Work, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +row: Dr.Row(Sp.r_o(S.h_r(e)), Sp.r_v(S.h_r(e), quick), Sp.apart(quick), M.Silicon{}, d, load), +el: {low == Dr.lowest(load) : U32}, +ez: {nap == 0n : Nat},
  h: Selling(Shop{e, t, i, front, rot, xs, n, top, had}, Dr.many(d), w), +tall: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), Sp.whole(quick), Sp.apart(quick))), k: M.Both(T.Le(Dr.rear(d), A.pred(Dr.rear(due))), Dr.Alive(d)) | Dr.Held(Dr.Site{S.h_parts(e), t, i, front, rot, M.Silicon{}}, Sp.apart(quick), Sp.whole(quick), d, w)) ->
    Sold(e, i, quick, side, s, xs, n, top, had, B.settle(i, B.Moved{B.Belt{load, low, nap}, w})):
  (+ev, r) = h
  (+st, r1) = r
  (fu, so) = r1
  %Equal.sym(U32, low, Dr.lowest(load), el) : Sold(e, i, quick, side, s, xs, n, top, had, B.settle(i, B.Moved{B.Belt{load, _, nap}, w}))
  %Equal.sym(Nat, nap, 0n, ez) : Sold(e, i, quick, side, s, xs, n, top, had, B.settle(i, B.Moved{B.Belt{load, Dr.lowest(load), _}, w}))
  sell_found(e, i, quick, side, due, s, xs, n, top, had, w, load, d, some, st, fu, so, get, row, tall, not_held(Dr.doors(Dr.Site{S.h_parts(e), t, i, front, rot, M.Silicon{}}), w, d, Sp.apart(quick), Sp.whole(quick), A.pred(Dr.rear(due)), Dr.Site{S.h_parts(e), t, i, front, rot, M.Silicon{}}, con, ev, {==}, k),
    Fi.found(e, Some{i}, xs, w, i, Sp.Drain{True{}, quick, side, due, s}, get, st))

def sell_after(r: B.Moved, +e: S.Hall, +t: B.Tick, +i: Nat, +front: Maybe<&2, Nat>, +rot: Game.Rot, +quick: Bool, +side: Bool, +due: Dr.Due, +s: Nat, +xs: +List<Sp.Spot>, +n: Nat, +top: Nat, +had: Nat, +some: T.Le(1n, Dr.many(due)), +con: M.Yes(Pl.is_con(Dr.doors(Dr.Site{S.h_parts(e), t, i, front, rot, M.Silicon{}}))),
  +get: {List.get(&2, Sp.Spot, xs, i) == Some{Sp.Drain{True{}, quick, side, due, s}} : Maybe<&2, Sp.Spot>},
  l: Dr.Left(~Shop, ~u => k => w => Selling(u, k, w), ~site, Shop{e, t, i, front, rot, xs, n, top, had}, Sp.r_o(S.h_r(e)), Sp.r_v(S.h_r(e), quick), Sp.apart(quick), Sp.whole(quick), A.pred(Dr.rear(due)), r)) -> Sold(e, i, quick, side, s, xs, n, top, had, B.settle(i, r)):
  match r:
    case B.Moved{B.Belt{+load, +low, +nap}, +w}:
      (+d, l1) = l
      (+row, l2) = l1
      (el, l3) = l2
      (ez, l4) = l3
      (go, l5) = l4
      (tall, k) = l5
      sell_left(e, t, i, front, rot, quick, side, due, s, xs, n, top, had, some, con, get, w, load, low, nap, d, row, el, ez, go, tall, k)
    case B.Moved{B.Smelt{+y0, +y1, +y2, +y3, +y4}, +w}:
      Empty.absurd(Sold(e, i, quick, side, s, xs, n, top, had, B.settle(i, B.Moved{B.Smelt{y0, y1, y2, y3, y4}, w})), l)
    case B.Moved{B.Held{+y0, +y1, +y2, +y3, +y4, +y5, +y6}, +w}:
      Empty.absurd(Sold(e, i, quick, side, s, xs, n, top, had, B.settle(i, B.Moved{B.Held{y0, y1, y2, y3, y4, y5, y6}, w})), l)
    case B.Moved{B.Lanes{+y0, +y1, +y2, +y3, +y4}, +w}:
      Empty.absurd(Sold(e, i, quick, side, s, xs, n, top, had, B.settle(i, B.Moved{B.Lanes{y0, y1, y2, y3, y4}, w})), l)
    case B.Moved{B.Stock{+y0, +y1, +y2, +y3, +y4, +y5, +y6, +y7}, +w}:
      Empty.absurd(Sold(e, i, quick, side, s, xs, n, top, had, B.settle(i, B.Moved{B.Stock{y0, y1, y2, y3, y4, y5, y6, y7}, w})), l)
    case B.Moved{B.Flips{+y0, +y1, +y2, +y3}, +w}:
      Empty.absurd(Sold(e, i, quick, side, s, xs, n, top, had, B.settle(i, B.Moved{B.Flips{y0, y1, y2, y3}, w})), l)
    case B.Moved{B.Lift{+y0, +y1, +y2}, +w}:
      Empty.absurd(Sold(e, i, quick, side, s, xs, n, top, had, B.settle(i, B.Moved{B.Lift{y0, y1, y2}, w})), l)
    case B.Moved{B.Tray{+y0, +y1, +y2, +y3, +y4, +y5}, +w}:
      Empty.absurd(Sold(e, i, quick, side, s, xs, n, top, had, B.settle(i, B.Moved{B.Tray{y0, y1, y2, y3, y4, y5}, w})), l)
    case B.Moved{B.Still{}, +w}:
      Empty.absurd(Sold(e, i, quick, side, s, xs, n, top, had, B.settle(i, B.Moved{B.Still{}, w})), l)

law sell_rolls:
  for +e: S.Hall
  for +t: B.Tick
  for +i: Nat
  for +front: Maybe<&2, Nat>
  for +rot: Game.Rot
  for +quick: Bool
  for +side: Bool
  for +due: Dr.Due
  for +s: Nat
  for +xs: +List<Sp.Spot>
  for +n: Nat
  for +top: Nat
  for +w: B.Work
  for +load: M.Load
  for +nap: Nat
  for +z: Pu.Sizes
  for +gears: Pu.Gears(S.h_r(e), z)
  for +some: T.Le(1n, Dr.many(due))
  for +con: M.Yes(Pl.is_con(Dr.doors(Dr.Site{S.h_parts(e), t, i, front, rot, M.Silicon{}})))
  for +ev: M.Yes(Pl.every(Pl.Sells{}, Dr.doors(Dr.Site{S.h_parts(e), t, i, front, rot, M.Silicon{}})))
  for +row: Dr.Row(Sp.r_o(S.h_r(e)), Sp.r_v(S.h_r(e), quick), Sp.apart(quick), M.Silicon{}, due, load)
  for +tall: T.Le(Dr.rear(due), 1n+Dr.roof(Dr.many(due), Sp.whole(quick), Sp.apart(quick)))
  for +get: {List.get(&2, Sp.Spot, xs, i) == Some{Sp.Drain{True{}, quick, side, due, s}} : Maybe<&2, Sp.Spot>}
  for +st: Pu.Stand(e, Some{i}, xs, w)
  for +fu: Pu.Fuel(n, top, w)
  Sold(e, i, quick, side, s, xs, n, top, Nat.add(sold_of(w), Dr.many(due)), B.settle(i, B.roll(load, nap, Sp.speed(quick), M.one(), S.h_parts(e), t, B.Lane{i, front, rot}, w)))

def sell_rolls(e, t, i, front, rot, quick, side, due, s, xs, n, top, w, load, nap, z, gears, some, con, ev, row, tall, get, st, fu):
  +had = {Nat.add(sold_of(w), Dr.many(due)) : Nat}
  +be = {Pu.belt_at(quick, S.h_r(e), z, Pu.gear_at(quick, S.h_r(e), z, gears)) : Fe.Belt(Sp.r_o(S.h_r(e)), Sp.r_g(S.h_r(e)), Pu.z_speed(z, quick), Sp.r_v(S.h_r(e), quick), Sp.apart(quick), Sp.whole(quick))}
  %Equal.sym(U32, Sp.speed(quick), Pu.z_speed(z, quick), Pu.speed_at(quick, S.h_r(e), z, gears)) : Sold(e, i, quick, side, s, xs, n, top, had, B.settle(i, B.roll(load, nap, _, M.one(), S.h_parts(e), t, B.Lane{i, front, rot}, w)))
  sell_after(B.roll(load, nap, Pu.z_speed(z, quick), M.one(), S.h_parts(e), t, B.Lane{i, front, rot}, w), e, t, i, front, rot, quick, side, due, s, xs, n, top, had, some, con, get,
    Dr.roll_is(~Shop, ~u => k => w => Selling(u, k, w), ~site, ~+u => +k => +w => +h => selling_valves(u, k, w, h), ~+u => +k => +w => +v => +h => l => selling_pass(u, k, w, v, h, l),
      load, due, Sp.r_o(S.h_r(e)), Sp.r_g(S.h_r(e)), Pu.z_speed(z, quick), Sp.r_v(S.h_r(e), quick), Sp.apart(quick), Sp.whole(quick), M.fst(Dr.Speed(Sp.r_o(S.h_r(e)), Sp.r_g(S.h_r(e)), Pu.z_speed(z, quick), Sp.r_v(S.h_r(e), quick), Sp.apart(quick)), Dr.Wide(Sp.r_o(S.h_r(e)), Sp.r_v(S.h_r(e), quick), Sp.apart(quick), Sp.whole(quick)), be), M.snd(Dr.Speed(Sp.r_o(S.h_r(e)), Sp.r_g(S.h_r(e)), Pu.z_speed(z, quick), Sp.r_v(S.h_r(e), quick), Sp.apart(quick)), Dr.Wide(Sp.r_o(S.h_r(e)), Sp.r_v(S.h_r(e), quick), Sp.apart(quick), Sp.whole(quick)), be), Shop{e, t, i, front, rot, xs, n, top, had}, nap, w, some, row, tall,
      (ev, (st, (fu, {==})))))
