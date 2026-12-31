import Base
import ./Arith.bend as A
import ./GenAutoCert.bend as C
import ./GenAutoRead.bend as Rd
import ./GenAutoDrop.bend as De
import ./GenAutoEnd.bend as Ed
import ./GenAutoFire.bend as Fi
import ./GenAutoFuel.bend as Fu
import ./GenAutoPut.bend as Pu
import ./GenAutoSpot.bend as Sp
import ./GenAutoOk.bend as Ok
import ./GenAutoDoor.bend as D
import ./GenAutoShut.bend as Sh
import ./GenAutoState.bend as S
import ./GenAutoStep.bend as Se
import ./Blocks.bend as B
import ./Drift.bend as Dr
import ./GenDrift.bend as Gd
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./GenMoves.bend as Mo
import ./ThreeFeed.bend as Fe
import ./Timing.bend as T

# The update of an outlet: what reaches its end is sold.

def sold_of(w: G.Work) -> Nat:
  match w:
    case G.Work{cells, done, todo, sold, wrong, lost}:
      sold

# e: the print, xs: the spots, which stay. had: sold before and on the belt.
type Shop is Data:
  Shop{e: S.Hall, t: B.Tick, i: Nat, front: Maybe<&2, Nat>, rot: Game.Rot, xs: +List<C.Spot>, n: Nat, top: Nat, had: Nat}

def site(u: Shop) -> Gd.Site:
  match u:
    case Shop{+e, t, i, front, rot, xs, n, top, had}:
      Gd.Site{S.h_parts(e), t, i, front, rot, G.makes_of(Sp.r_mk(S.h_r(e)))}

def Selling(+u: Shop, +k: Nat, +w: G.Work) -> Data:
  match u:
    case Shop{+e, +t, +i, +front, +rot, +xs, +n, +top, +had}:
      M.Both(M.Yes(D.every(D.Sells{G.makes_of(Sp.r_mk(S.h_r(e)))}, Gd.doors(Gd.Site{S.h_parts(e), t, i, front, rot, G.makes_of(Sp.r_mk(S.h_r(e)))}))), M.Both(Pu.Stand(e, Some{i}, xs, w), M.Both(Pu.Fuel(n, top, w), {Nat.add(sold_of(w), k) == had : Nat})))

def selling_valves(+u: Shop, +k: Nat, +w: G.Work, +h: Selling(u, k, w)) -> Mo.Valves(Gd.parts_of(site(u)), G.cells_of(w)):
  match u:
    case Shop{+e, +t, +i, +front, +rot, +xs, +n, +top, +had}:
      (l, r) = h
      (+st, r1) = r
      S.b_valves(e, xs, G.cells_of(w), Pu.before(Some{i}, Se.todo_of(w)), Se.done_of(w), Fi.in_todo(e, Some{i}, xs, w, st))

# One is shipped.
def shipped(+e: S.Hall, +i: Nat, +xs: +List<C.Spot>, +n: Nat, +top: Nat, +had: Nat, +k: Nat, w: G.Work, +st: Pu.Stand(e, Some{i}, xs, w), +fu: Pu.Fuel(n, top, w), +s: {Nat.add(sold_of(w), 1n+k) == had : Nat}) ->
    M.Both(Pu.Stand(e, Some{i}, xs, G.ship(True{}, w)), M.Both(Pu.Fuel(n, top, G.ship(True{}, w)), {Nat.add(sold_of(G.ship(True{}, w)), k) == had : Nat})):
  match w:
    case G.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      (st, (fu, Equal.trans(Nat, 1n+Nat.add(sold, k), Nat.add(sold, 1n+k), had, Equal.sym(Nat, Nat.add(sold, 1n+k), 1n+Nat.add(sold, k), A.add_succ(sold, k)), s)))

# ---- An item that leaves ----

def into_sink(+goal: Nat, part: Maybe<&2, G.Part>, +h: M.Yes(D.is_sink(part, goal))) -> {part == Some{G.Sink{goal}} : Maybe<&2, G.Part>}:
  match part:
    case Some{G.Sink{+g}}:
      Equal.cong(Nat, Maybe<&2, G.Part>, z => Some{G.Sink{z}}, g, goal, A.eq_of_is_eq(g, goal, h))
    case None{}:
      Empty.absurd({None{} == Some{G.Sink{goal}} : Maybe<&2, G.Part>}, M.clash(h))
    case Some{G.Track{+y0, +y1, +y2, +y3, +y4}}:
      Empty.absurd({Some{G.Track{y0, y1, y2, y3, y4}} == Some{G.Sink{goal}} : Maybe<&2, G.Part>}, M.clash(h))
    case Some{G.Oven{+y0, +y1l, +y1, +y2, +y3}}:
      Empty.absurd({Some{G.Oven{y0, y1l, y1, y2, y3}} == Some{G.Sink{goal}} : Maybe<&2, G.Part>}, M.clash(h))
    case Some{G.Hub{+y0}}:
      Empty.absurd({Some{G.Hub{y0}} == Some{G.Sink{goal}} : Maybe<&2, G.Part>}, M.clash(h))
    case Some{G.Cross{+y0}}:
      Empty.absurd({Some{G.Cross{y0}} == Some{G.Sink{goal}} : Maybe<&2, G.Part>}, M.clash(h))
    case Some{G.Gate{+y0, +y1, +y2}}:
      Empty.absurd({Some{G.Gate{y0, y1, y2}} == Some{G.Sink{goal}} : Maybe<&2, G.Part>}, M.clash(h))
    case Some{G.Span{+y0, +y1, +y2, +y3, +y4}}:
      Empty.absurd({Some{G.Span{y0, y1, y2, y3, y4}} == Some{G.Sink{goal}} : Maybe<&2, G.Part>}, M.clash(h))
    case Some{G.Lifter{+y0, +y1k, +y1g, +y1, +y2}}:
      Empty.absurd({Some{G.Lifter{y0, y1k, y1g, y1, y2}} == Some{G.Sink{goal}} : Maybe<&2, G.Part>}, M.clash(h))
    case Some{G.Stack{+y0, +y1, +y2}}:
      Empty.absurd({Some{G.Stack{y0, y1, y2}} == Some{G.Sink{goal}} : Maybe<&2, G.Part>}, M.clash(h))
    case Some{G.Fixed{}}:
      Empty.absurd({Some{G.Fixed{}} == Some{G.Sink{goal}} : Maybe<&2, G.Part>}, M.clash(h))

def sink_land(+goal: Nat, d: Mo.Door, +t: B.Tick, +w: G.Work, +h: M.Yes(D.passes(D.Sells{goal}, d))) -> {Mo.land(d, goal, t, w) == G.ship(True{}, w) : G.Work}:
  match d:
    case Mo.Door{+to, +dir, +f, +part}:
      %Equal.sym(Maybe<&2, G.Part>, part, Some{G.Sink{goal}}, into_sink(goal, part, h)) : {Mo.land(Mo.Door{to, dir, f, _}, goal, t, w) == G.ship(True{}, w) : G.Work}
      Equal.cong(Bool, G.Work, z => G.ship(z, w), Nat.is_eq(goal, goal), True{}, A.is_eq_refl(goal))

def sink_takes(+goal: Nat, d: Mo.Door, +cells: +List<G.Cell>, +h: M.Yes(D.passes(D.Sells{goal}, d))) -> M.Yes(Mo.takes(cells, goal, d)):
  match d:
    case Mo.Door{+to, +dir, +f, +part}:
      %Equal.sym(Maybe<&2, G.Part>, part, Some{G.Sink{goal}}, into_sink(goal, part, h)) : M.Yes(Mo.taker(_, G.cell_at(cells, to), dir, f, goal))
      {==}

# An outlet is never stuck.
def never_stuck(+goal: Nat, es: +List<Mo.Door>, +cells: +List<G.Cell>, +some: M.Yes(Ok.is_con(es)), +h: M.Yes(D.every(D.Sells{goal}, es)), +no: {Mo.any(es, cells, goal) == False{} : Bool}) -> Empty:
  match es:
    case Nil{}:
      M.clash(some)
    case Con{+d, +r}:
      A.true_false((%no : {True{} == _ : Bool}
        %Equal.sym(Bool, Mo.takes(cells, goal, d), True{}, sink_takes(goal, d, cells, M.left(D.passes(D.Sells{goal}, d), D.every(D.Sells{goal}, r), h))) : {True{} == (_ || Mo.any(r, cells, goal)) : Bool}
        {==}))

def every_door(+q: D.Test, es: +List<Mo.Door>, +d: Mo.Door, +h: M.Yes(D.every(q, es)), i: Mo.In(d, es)) -> M.Yes(D.passes(q, d)):
  Sh.every_in(q, es, d, h, i)

def sold_same(w: G.Work, +ds: +List<G.Cell>) -> {sold_of(Mo.recell(w, ds)) == sold_of(w) : Nat}:
  match w:
    case G.Work{cells, done, todo, sold, wrong, lost}:
      {==}

def selling_on(+e: S.Hall, +t: B.Tick, +i: Nat, +front: Maybe<&2, Nat>, +rot: Game.Rot, +xs: +List<C.Spot>, +n: Nat, +top: Nat, +had: Nat, +k: Nat, +w: G.Work, +v: G.Work, +ds: +List<G.Cell>, +d: Mo.Door,
  +ev: M.Yes(D.every(D.Sells{G.makes_of(Sp.r_mk(S.h_r(e)))}, Gd.doors(Gd.Site{S.h_parts(e), t, i, front, rot, G.makes_of(Sp.r_mk(S.h_r(e)))}))), +st: Pu.Stand(e, Some{i}, xs, w), +fu: Pu.Fuel(n, top, w), +s: {Nat.add(sold_of(w), 1n+k) == had : Nat},
  +fl: Mo.Flipped(S.h_parts(e), G.cells_of(w), ds), +pa: M.Yes(D.passes(D.Sells{G.makes_of(Sp.r_mk(S.h_r(e)))}, d)), +eq: {v == Mo.land(d, G.makes_of(Sp.r_mk(S.h_r(e))), t, Mo.recell(w, ds)) : G.Work}) -> Selling(Shop{e, t, i, front, rot, xs, n, top, had}, k, v):
  (ev, (%Equal.sym(G.Work, v, G.ship(True{}, Mo.recell(w, ds)), Equal.trans(G.Work, v, Mo.land(d, G.makes_of(Sp.r_mk(S.h_r(e))), t, Mo.recell(w, ds)), G.ship(True{}, Mo.recell(w, ds)), eq, sink_land(G.makes_of(Sp.r_mk(S.h_r(e))), d, t, Mo.recell(w, ds), pa))) :
      M.Both(Pu.Stand(e, Some{i}, xs, _), M.Both(Pu.Fuel(n, top, _), {Nat.add(sold_of(_), k) == had : Nat}))
    shipped(e, i, xs, n, top, had, k, Mo.recell(w, ds), Fu.stand_flip(e, Some{i}, xs, w, ds, fl, st), Fu.fuel_flip(n, top, S.h_parts(e), w, ds, fl, fu),
      (%Equal.sym(Nat, sold_of(Mo.recell(w, ds)), sold_of(w), sold_same(w, ds)) : {Nat.add(_, 1n+k) == had : Nat}
        s))))

def selling_pass(+u: Shop, +k: Nat, +w: G.Work, +v: G.Work, +h: Selling(u, 1n+k, w), l: Gd.Passes(site(u), w, v)) -> Selling(u, k, v):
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
        Sh.every_in(D.Sells{G.makes_of(Sp.r_mk(S.h_r(e)))}, Gd.doors(Gd.Site{S.h_parts(e), t, i, front, rot, G.makes_of(Sp.r_mk(S.h_r(e)))}), d, ev, in), eq)

# ---- The update ends ----

# d: what is on the belt after it.
def Sold(+e: S.Hall, +i: Nat, +quick: Bool, +side: Bool, +s: Nat, +xs: +List<C.Spot>, +n: Nat, +top: Nat, +had: Nat, +out: G.Work) -> Data:
  Sigma<&2, &2, Dr.Due, +d => M.Both(Pu.Stand(e, None{}, List.set(&2, C.Spot, xs, i, C.Drain{False{}, quick, side, d, s}), out), M.Both(Pu.Fuel(n, 1n+top, out), {Nat.add(sold_of(out), Dr.many(d)) == had : Nat}))>

def sold_settle(b: Bool, +d: G.Cell, +i: Nat, w: G.Work) -> {sold_of(G.requeue(b, d, i, w)) == sold_of(w) : Nat}:
  match b w:
    case True{} G.Work{cells, done, todo, sold, wrong, lost}:
      {==}
    case False{} G.Work{cells, done, todo, sold, wrong, lost}:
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

def sell_fit(+r: Sp.Rule, +quick: Bool, +side: Bool, +due: Dr.Due, +d: Dr.Due, +s: Nat, +p: G.Part, +c: G.Cell, +c0: G.Cell, +load: G.Load, +row: Sp.Row(Sp.r_o(r), Sp.r_v(r, quick), C.apart(quick), G.makes_of(Sp.r_mk(r)), d, load), +tall: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), C.whole(quick), C.apart(quick))),
  +le: T.Le(Dr.rear(d), A.pred(Dr.rear(due))), +rp: T.Le(1n, Nat.add(C.room(quick, side), s)), h: Sp.Fit(r, p, C.Drain{True{}, quick, side, due, s}, c, c0)) -> Sp.Fit(r, p, C.Drain{False{}, quick, side, d, s}, G.Belt{load, Sp.lowest(load), 0n}, c0):
  (nm, h1) = h
  (ru, h2) = h1
  (ti, re) = h2
  +rf = {Dr.roof(Dr.many(d), C.whole(quick), C.apart(quick)) : Nat}
  (nm, ((De.part_is(r, G.makes_of(Sp.r_mk(r)), quick, p, c, due, ru), ({==}, (row, (A.le_trans(Dr.rear(d), rf, 1n+rf, tall, A.le_succ(rf)), (A.le_refl(T.val(Sp.lowest(load))), Inl{{==}}))))),
    (sooner(Dr.rear(due), Dr.rear(d), C.room(quick, side), s, rp, ti, le), re)))

# ---- The whole update ----

# A belt with something on it doesn't sleep.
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

def room_some(quick: Bool, side: Bool, +s: Nat) -> T.Le(1n, Nat.add(C.room(quick, side), s)):
  match quick side:
    case True{} True{}:
      A.le_add_r(1n, 2n+s)
    case True{} False{}:
      A.le_add_r(1n, 6n+s)
    case False{} True{}:
      A.le_add_r(1n, 7n+s)
    case False{} False{}:
      A.le_add_r(1n, 16n+s)

def sell_found(+e: S.Hall, +i: Nat, +quick: Bool, +side: Bool, +due: Dr.Due, +s: Nat, +xs: +List<C.Spot>, +n: Nat, +top: Nat, +had: Nat, +w: G.Work, +load: G.Load, +d: Dr.Due, +some: T.Le(1n, Dr.many(due)), +st: Pu.Stand(e, Some{i}, xs, w), +fu: Pu.Fuel(n, top, w), +so: {Nat.add(sold_of(w), Dr.many(d)) == had : Nat},
  +get: {List.get(&2, C.Spot, xs, i) == Some{C.Drain{True{}, quick, side, due, s}} : Maybe<&2, C.Spot>}, +row: Sp.Row(Sp.r_o(S.h_r(e)), Sp.r_v(S.h_r(e), quick), C.apart(quick), G.makes_of(Sp.r_mk(S.h_r(e))), d, load), +tall: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), C.whole(quick), C.apart(quick))), +le: T.Le(Dr.rear(d), A.pred(Dr.rear(due))),
  fo: Rd.Found(S.h_r(e), Pu.before(Some{i}, Se.todo_of(w)), Se.done_of(w), i, i, C.Drain{True{}, quick, side, due, s}, S.h_parts(e), G.cells_of(w), S.h_olds(e))) -> Sold(e, i, quick, side, s, xs, n, top, had, G.settle(i, G.Moved{G.Belt{load, Sp.lowest(load), 0n}, w})):
  (+p, r1) = fo
  (+c, r2) = r1
  (+c0, r3) = r2
  (gs, r4) = r3
  (g1, g23) = gs
  (g2, g3) = g23
  (+fit, q) = r4
  +ru = {De.drain_runs(S.h_r(e), p, c, c0, True{}, quick, side, due, s, fit) : Sp.Runs(S.h_r(e), G.makes_of(Sp.r_mk(S.h_r(e))), quick, p, c, due)}
  +dd = {G.Belt{load, Sp.lowest(load), 0n} : G.Cell}
  (d, (Ed.stand_end(e, xs, w, i, p, c, c0, C.Drain{True{}, quick, side, due, s}, C.Drain{False{}, quick, side, d, s}, dd, get, g1, g3, De.track_plain(quick, p, De.part_is(S.h_r(e), G.makes_of(Sp.r_mk(S.h_r(e))), quick, p, c, due, ru)), {==}, {==}, {==}, {==},
      sell_fit(S.h_r(e), quick, side, due, d, s, p, c, c0, load, row, tall, le, room_some(quick, side, s), fit), q, st),
    (Ed.fuel_end(n, top, w, i, c, dd, g2, awake_belt(S.h_r(e), G.makes_of(Sp.r_mk(S.h_r(e))), quick, p, c, due, some, ru), fu),
      (%Equal.sym(Nat, sold_of(G.requeue(False{}, dd, i, w)), sold_of(w), sold_settle(False{}, dd, i, w)) : {Nat.add(_, Dr.many(d)) == had : Nat}
        so))))

def not_held(+goal: Nat, +es: +List<Mo.Door>, +w: G.Work, +d: Dr.Due, +c: Nat, +j: Nat, +last: Nat, +x: Gd.Site, +con: M.Yes(Ok.is_con(Gd.doors(x))), +ev: M.Yes(D.every(D.Sells{goal}, Gd.doors(x))), +it: {Gd.item_of(x) == goal : Nat}, k: M.Both(T.Le(Dr.rear(d), last), Dr.Alive(d)) | Gd.Held(x, c, j, d, w)) -> T.Le(Dr.rear(d), last):
  match k:
    case Inl{a}:
      (b, c2) = a
      b
    case Inr{a}:
      (ja, a1) = a
      (so, no) = a1
      Empty.absurd(T.Le(Dr.rear(d), last), never_stuck(goal, Gd.doors(x), G.cells_of(w), con, ev, (%it : {Mo.any(Gd.doors(x), G.cells_of(w), _) == False{} : Bool}
        no)))

def sell_left(+e: S.Hall, +t: B.Tick, +i: Nat, +front: Maybe<&2, Nat>, +rot: Game.Rot, +quick: Bool, +side: Bool, +due: Dr.Due, +s: Nat, +xs: +List<C.Spot>, +n: Nat, +top: Nat, +had: Nat, +some: T.Le(1n, Dr.many(due)), +con: M.Yes(Ok.is_con(Gd.doors(Gd.Site{S.h_parts(e), t, i, front, rot, G.makes_of(Sp.r_mk(S.h_r(e)))}))),
  +get: {List.get(&2, C.Spot, xs, i) == Some{C.Drain{True{}, quick, side, due, s}} : Maybe<&2, C.Spot>}, +w: G.Work, +load: G.Load, +low: U32, +nap: Nat, +d: Dr.Due, +row: Sp.Row(Sp.r_o(S.h_r(e)), Sp.r_v(S.h_r(e), quick), C.apart(quick), G.makes_of(Sp.r_mk(S.h_r(e))), d, load), +el: {low == Sp.lowest(load) : U32}, +ez: {nap == 0n : Nat},
  h: Selling(Shop{e, t, i, front, rot, xs, n, top, had}, Dr.many(d), w), +tall: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), C.whole(quick), C.apart(quick))), k: M.Both(T.Le(Dr.rear(d), A.pred(Dr.rear(due))), Dr.Alive(d)) | Gd.Held(Gd.Site{S.h_parts(e), t, i, front, rot, G.makes_of(Sp.r_mk(S.h_r(e)))}, C.apart(quick), C.whole(quick), d, w)) ->
    Sold(e, i, quick, side, s, xs, n, top, had, G.settle(i, G.Moved{G.Belt{load, low, nap}, w})):
  (+ev, r) = h
  (+st, r1) = r
  (fu, so) = r1
  %Equal.sym(U32, low, Sp.lowest(load), el) : Sold(e, i, quick, side, s, xs, n, top, had, G.settle(i, G.Moved{G.Belt{load, _, nap}, w}))
  %Equal.sym(Nat, nap, 0n, ez) : Sold(e, i, quick, side, s, xs, n, top, had, G.settle(i, G.Moved{G.Belt{load, Sp.lowest(load), _}, w}))
  sell_found(e, i, quick, side, due, s, xs, n, top, had, w, load, d, some, st, fu, so, get, row, tall, not_held(G.makes_of(Sp.r_mk(S.h_r(e))), Gd.doors(Gd.Site{S.h_parts(e), t, i, front, rot, G.makes_of(Sp.r_mk(S.h_r(e)))}), w, d, C.apart(quick), C.whole(quick), A.pred(Dr.rear(due)), Gd.Site{S.h_parts(e), t, i, front, rot, G.makes_of(Sp.r_mk(S.h_r(e)))}, con, ev, {==}, k),
    Fi.found(e, Some{i}, xs, w, i, C.Drain{True{}, quick, side, due, s}, get, st))

def sell_after(r: G.Moved, +e: S.Hall, +t: B.Tick, +i: Nat, +front: Maybe<&2, Nat>, +rot: Game.Rot, +quick: Bool, +side: Bool, +due: Dr.Due, +s: Nat, +xs: +List<C.Spot>, +n: Nat, +top: Nat, +had: Nat, +some: T.Le(1n, Dr.many(due)), +con: M.Yes(Ok.is_con(Gd.doors(Gd.Site{S.h_parts(e), t, i, front, rot, G.makes_of(Sp.r_mk(S.h_r(e)))}))),
  +get: {List.get(&2, C.Spot, xs, i) == Some{C.Drain{True{}, quick, side, due, s}} : Maybe<&2, C.Spot>},
  l: Gd.Left(~Shop, ~u => k => w => Selling(u, k, w), ~site, Shop{e, t, i, front, rot, xs, n, top, had}, Sp.r_o(S.h_r(e)), Sp.r_v(S.h_r(e), quick), C.apart(quick), C.whole(quick), A.pred(Dr.rear(due)), r)) -> Sold(e, i, quick, side, s, xs, n, top, had, G.settle(i, r)):
  match r:
    case G.Moved{G.Belt{+load, +low, +nap}, +w}:
      (+d, l1) = l
      (+row, l2) = l1
      (el, l3) = l2
      (ez, l4) = l3
      (go, l5) = l4
      (tall, k) = l5
      sell_left(e, t, i, front, rot, quick, side, due, s, xs, n, top, had, some, con, get, w, load, low, nap, d, row, el, ez, go, tall, k)
    case G.Moved{G.Craft{+y0, +y1, +y3, +y4}, +w}:
      Empty.absurd(Sold(e, i, quick, side, s, xs, n, top, had, G.settle(i, G.Moved{G.Craft{y0, y1, y3, y4}, w})), l)
    case G.Moved{G.Held{+y0, +y1, +y2, +y3, +y4}, +w}:
      Empty.absurd(Sold(e, i, quick, side, s, xs, n, top, had, G.settle(i, G.Moved{G.Held{y0, y1, y2, y3, y4}, w})), l)
    case G.Moved{G.Lanes{+y0, +y1, +y2, +y3, +y4}, +w}:
      Empty.absurd(Sold(e, i, quick, side, s, xs, n, top, had, G.settle(i, G.Moved{G.Lanes{y0, y1, y2, y3, y4}, w})), l)
    case G.Moved{G.Stock{+y0, +y3, +y4, +y5, +y6, +y7}, +w}:
      Empty.absurd(Sold(e, i, quick, side, s, xs, n, top, had, G.settle(i, G.Moved{G.Stock{y0, y3, y4, y5, y6, y7}, w})), l)
    case G.Moved{G.Flips{+y0, +y1, +y2, +y3}, +w}:
      Empty.absurd(Sold(e, i, quick, side, s, xs, n, top, had, G.settle(i, G.Moved{G.Flips{y0, y1, y2, y3}, w})), l)
    case G.Moved{G.Lift{+y0, +y1, +y2}, +w}:
      Empty.absurd(Sold(e, i, quick, side, s, xs, n, top, had, G.settle(i, G.Moved{G.Lift{y0, y1, y2}, w})), l)
    case G.Moved{G.Tray{+y0, +y1, +y2, +y3, +y4, +y5}, +w}:
      Empty.absurd(Sold(e, i, quick, side, s, xs, n, top, had, G.settle(i, G.Moved{G.Tray{y0, y1, y2, y3, y4, y5}, w})), l)
    case G.Moved{G.Still{}, +w}:
      Empty.absurd(Sold(e, i, quick, side, s, xs, n, top, had, G.settle(i, G.Moved{G.Still{}, w})), l)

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
  for +xs: +List<C.Spot>
  for +n: Nat
  for +top: Nat
  for +w: G.Work
  for +load: G.Load
  for +nap: Nat
  for +z: Pu.Sizes
  for +gears: Pu.Gears(S.h_r(e), z)
  for +some: T.Le(1n, Dr.many(due))
  for +con: M.Yes(Ok.is_con(Gd.doors(Gd.Site{S.h_parts(e), t, i, front, rot, G.makes_of(Sp.r_mk(S.h_r(e)))})))
  for +ev: M.Yes(D.every(D.Sells{G.makes_of(Sp.r_mk(S.h_r(e)))}, Gd.doors(Gd.Site{S.h_parts(e), t, i, front, rot, G.makes_of(Sp.r_mk(S.h_r(e)))})))
  for +row: Sp.Row(Sp.r_o(S.h_r(e)), Sp.r_v(S.h_r(e), quick), C.apart(quick), G.makes_of(Sp.r_mk(S.h_r(e))), due, load)
  for +tall: T.Le(Dr.rear(due), 1n+Dr.roof(Dr.many(due), C.whole(quick), C.apart(quick)))
  for +get: {List.get(&2, C.Spot, xs, i) == Some{C.Drain{True{}, quick, side, due, s}} : Maybe<&2, C.Spot>}
  for +st: Pu.Stand(e, Some{i}, xs, w)
  for +fu: Pu.Fuel(n, top, w)
  Sold(e, i, quick, side, s, xs, n, top, Nat.add(sold_of(w), Dr.many(due)), G.settle(i, G.roll(load, nap, C.speed(quick), M.one(), S.h_parts(e), t, B.Lane{i, front, rot}, w)))

def sell_rolls(e, t, i, front, rot, quick, side, due, s, xs, n, top, w, load, nap, z, gears, some, con, ev, row, tall, get, st, fu):
  +had = {Nat.add(sold_of(w), Dr.many(due)) : Nat}
  +be = {Pu.belt_at(quick, S.h_r(e), z, Pu.gear_at(quick, S.h_r(e), z, gears)) : Fe.Belt(Sp.r_o(S.h_r(e)), Rd.r_g(S.h_r(e)), Pu.z_speed(z, quick), Sp.r_v(S.h_r(e), quick), C.apart(quick), C.whole(quick))}
  %Equal.sym(U32, C.speed(quick), Pu.z_speed(z, quick), Pu.speed_at(quick, S.h_r(e), z, gears)) : Sold(e, i, quick, side, s, xs, n, top, had, G.settle(i, G.roll(load, nap, _, M.one(), S.h_parts(e), t, B.Lane{i, front, rot}, w)))
  sell_after(G.roll(load, nap, Pu.z_speed(z, quick), M.one(), S.h_parts(e), t, B.Lane{i, front, rot}, w), e, t, i, front, rot, quick, side, due, s, xs, n, top, had, some, con, get,
    Gd.roll_is(~Shop, ~u => k => w => Selling(u, k, w), ~site, ~+u => +k => +w => +h => selling_valves(u, k, w, h), ~+u => +k => +w => +v => +h => l => selling_pass(u, k, w, v, h, l),
      load, due, Sp.r_o(S.h_r(e)), Rd.r_g(S.h_r(e)), Pu.z_speed(z, quick), Sp.r_v(S.h_r(e), quick), C.apart(quick), C.whole(quick), M.fst(Dr.Speed(Sp.r_o(S.h_r(e)), Rd.r_g(S.h_r(e)), Pu.z_speed(z, quick), Sp.r_v(S.h_r(e), quick), C.apart(quick)), Dr.Wide(Sp.r_o(S.h_r(e)), Sp.r_v(S.h_r(e), quick), C.apart(quick), C.whole(quick)), be), M.snd(Dr.Speed(Sp.r_o(S.h_r(e)), Rd.r_g(S.h_r(e)), Pu.z_speed(z, quick), Sp.r_v(S.h_r(e), quick), C.apart(quick)), Dr.Wide(Sp.r_o(S.h_r(e)), Sp.r_v(S.h_r(e), quick), C.apart(quick), C.whole(quick)), be), Shop{e, t, i, front, rot, xs, n, top, had}, nap, w, some, row, tall,
      (ev, (st, (fu, {==})))))
