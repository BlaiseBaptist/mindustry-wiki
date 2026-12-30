import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as Dr
import ./Enter.bend as Ent
import ./FourBoard.bend as F
import ./Game.bend as Game
import ./Luck.bend as Lu
import ./Machine.bend as M
import ./Moves.bend as Mo
import ./PhaseEnd.bend as En
import ./PhaseLink.bend as Li
import ./Timing.bend as T

# Where the items of the 24-tile print go: ore from an end into one of the four
# smelters, silicon from a smelter onto its half's belt, ore over a link to its
# end; and what it means that nobody takes one. For every luck and timing.

# ---- A fact about every door of a block ----

def every(~Good: Mo.Door -> Bool, es: +List<Mo.Door>) -> Bool:
  match es:
    case Nil{}:
      True{}
    case Con{e, r}:
      Good(e) && every(~Good, r)

def every_in(~Good: Mo.Door -> Bool, es: +List<Mo.Door>, +d: Mo.Door, i: Mo.In(d, es), +h: M.Yes(every(~Good, es))) -> M.Yes(Good(d)):
  match es:
    case Nil{}:
      Empty.absurd(M.Yes(Good(d)), i)
    case Con{+e, +r}:
      match i:
        case Inl{q}:
          %q : M.Yes(Good(_))
          M.left(Good(e), every(~Good, r), h)
        case Inr{j}:
          every_in(~Good, r, d, j, M.right(Good(e), every(~Good, r), h))

def around(~Good: Mo.Door -> Bool, +ps: +List<B.Part>, +i: Nat, +item: M.Item, ws: +List<B.Way>) -> Bool:
  match ws:
    case Nil{}:
      True{}
    case Con{+w, r}:
      every(~Good, Mo.beyond(ps, B.plain(i), item, w)) && around(~Good, ps, i, item, r)

def around_near(~Good: Mo.Door -> Bool, +ps: +List<B.Part>, +i: Nat, +item: M.Item, ws: +List<B.Way>, +y: B.Way, n: Mo.Near(y, ws), +h: M.Yes(around(~Good, ps, i, item, ws))) ->
    M.Yes(every(~Good, Mo.beyond(ps, B.plain(i), item, y))):
  match ws:
    case Nil{}:
      Empty.absurd(M.Yes(every(~Good, Mo.beyond(ps, B.plain(i), item, y))), n)
    case Con{+w, +r}:
      match n:
        case Inl{q}:
          %q : M.Yes(every(~Good, Mo.beyond(ps, B.plain(i), item, _)))
          M.left(every(~Good, Mo.beyond(ps, B.plain(i), item, w)), around(~Good, ps, i, item, r), h)
        case Inr{j}:
          around_near(~Good, ps, i, item, r, y, j, M.right(every(~Good, Mo.beyond(ps, B.plain(i), item, w)), around(~Good, ps, i, item, r), h))

def out_ways(+l: B.Luck, +i: Nat, +ws: +List<B.Way>, +y: B.Way, n: Mo.Near(y, F.near(l, i, ws))) -> Mo.Near(y, ws):
  Lu.from_order(y, B.row_at(B.orders_of(l), i), ws, n)

def in_ways(+l: B.Luck, +i: Nat, +ws: +List<B.Way>, +y: B.Way, n: Mo.Near(y, ws)) -> Mo.Near(y, F.near(l, i, ws)):
  Lu.in_order(y, B.row_at(B.orders_of(l), i), ws, n)

# ---- A block that takes nothing: the end of a link, for any other source ----

def yes_room(b: Bool, +c: B.Cell, h: {B.taken(B.guard(b, c)) == True{} : Bool}) -> {b == True{} : Bool}:
  match b:
    case True{}:
      {==}
    case False{}:
      Empty.absurd({False{} == True{} : Bool}, A.false_true(h))

def no_room(b: Bool, +c: B.Cell, h: {B.taken(B.guard(b, c)) == False{} : Bool}) -> {b == False{} : Bool}:
  match b:
    case False{}:
      {==}
    case True{}:
      Empty.absurd({True{} == False{} : Bool}, A.true_false(h))

def and_right(a: Bool, +b: Bool, h: {a && b == True{} : Bool}) -> {b == True{} : Bool}:
  match a:
    case True{}:
      h
    case False{}:
      Empty.absurd({b == True{} : Bool}, A.false_true(h))

def shut_link(k: Bool, +n: M.Yes(Bool.not(k)), h: {k || False{} == True{} : Bool}) -> Empty:
  match k:
    case True{}:
      A.false_true(n)
    case False{}:
      A.false_true(h)

def span_shut(+u: Bool, +k: Bool, +c: B.Cell, +n: M.Yes(Bool.not(k)), h: {B.taken(B.guard(u && (k || False{}), c)) == True{} : Bool}) -> Empty:
  +a = {and_right(u, k || False{}, yes_room(u && (k || False{}), c, h)) : {k || False{} == True{} : Bool}}
  shut_link(k, n, a)

def closed(to: Maybe<&2, B.Way>, f: B.From) -> Bool:
  match to:
    case None{}:
      Bool.not(B.link_of(f))
    case Some{w}:
      False{}

def span_door(to: Maybe<&2, B.Way>, +ph: Bool, +pw: Bool, +op: B.Sides, +nr: +List<B.Way>, c: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, +item: M.Item,
  +ok: M.Yes(closed(to, f)), h: {B.taken(B.take(Some{B.Span{ph, pw, to, op, nr}}, c, dir, f, item, False{})) == True{} : Bool}) -> Empty:
  match to c:
    case None{} Some{B.Stock{+a, +b, +s, +tk, +tn, +bf, +ct, +hd}}:
      span_shut(Nat.is_lt(Nat.add(a, Nat.add(b, s)), 10n), B.link_of(f), B.stock_add(item, a, b, s, tk, tn, bf, ct, hd), ok, h)
    case None{} None{}:
      A.false_true(h)
    case None{} Some{B.Belt{y0, y1, y2}}:
      A.false_true(h)
    case None{} Some{B.Smelt{y0, y1, y2, y3, y4}}:
      A.false_true(h)
    case None{} Some{B.Held{y0, y1, y2, y3, y4, y5, y6}}:
      A.false_true(h)
    case None{} Some{B.Lanes{y0, y1, y2, y3, y4}}:
      A.false_true(h)
    case None{} Some{B.Flips{y0, y1, y2, y3}}:
      A.false_true(h)
    case None{} Some{B.Lift{y0, y1, y2}}:
      A.false_true(h)
    case None{} Some{B.Tray{y0, y1, y2, y3, y4, y5}}:
      A.false_true(h)
    case None{} Some{B.Still{}}:
      A.false_true(h)
    case Some{w} c:
      A.false_true(ok)

# ---- Ore into a smelter ----

def small(k: Nat) -> Bool:
  match k:
    case 0n:
      True{}
    case 1n:
      True{}
    case 2n:
      True{}
    case 3n:
      True{}
    case o:
      False{}

def first_four(to: Maybe<&2, Nat>) -> Bool:
  match to:
    case None{}:
      False{}
    case Some{k}:
      small(k)

def ore_part(p: B.Part, +to: Maybe<&2, Nat>, +f: B.From) -> Bool:
  match p:
    case B.Oven{a, b, c, d}:
      first_four(to)
    case B.Span{a, b, c, d, e}:
      closed(c, f)
    case o:
      False{}

def ore_ok(e: Mo.Door) -> Bool:
  match e:
    case Mo.Door{to, dir, f, None{}}:
      False{}
    case Mo.Door{to, dir, f, Some{p}}:
      ore_part(p, to, f)

def ore(o: En.Ore, +p: F.Pot) -> Nat:
  match o:
    case En.Coal{}:
      F.p_coal(p)
    case En.Sand{}:
      F.p_sand(p)

def more(o: En.Ore, +p: F.Pot) -> F.Pot:
  match o:
    case En.Coal{}:
      F.Pot{1n+F.p_coal(p), F.p_sand(p), F.p_made(p), F.p_prog(p), F.p_turn(p), F.p_left(p), F.p_seen(p), F.p_did(p), F.p_from(p)}
    case En.Sand{}:
      F.Pot{F.p_coal(p), 1n+F.p_sand(p), F.p_made(p), F.p_prog(p), F.p_turn(p), F.p_left(p), F.p_seen(p), F.p_did(p), F.p_from(p)}

# v: one more ore in one of the smelters, which had room.
def OreIn(+o: En.Ore, +b: F.Beat, +z: F.Z, +todo: +List<Nat>, +v: B.Work) -> Type:
  &w:F.Who -> &g1:B.Sides -> &g2:B.Sides -> (T.Le(1n+ore(o, F.pot(w, z)), 10n) &
    {v == F.work_at(b, F.set_pot(w, more(o, F.pot(w, z)), F.with_flips(g1, g2, z)), todo) : B.Work})

def oven_in(o: En.Ore, w: F.Who, +t2: U32, +t3: U32, +nr: +List<B.Way>, +on: Bool, +dir: Game.Rot, +f: B.From, +b: F.Beat, +z: F.Z, +todo: +List<Nat>, +k: B.Tick, +g1: B.Sides, +g2: B.Sides,
  +h: {Mo.takes(F.cells(b, z), En.item(o), Mo.Door{Some{F.who_at(w)}, dir, f, Some{B.Oven{on, t2, t3, nr}}}) == True{} : Bool}) ->
    OreIn(o, b, z, todo, Mo.land(Mo.Door{Some{F.who_at(w)}, dir, f, Some{B.Oven{on, t2, t3, nr}}}, En.item(o), k, F.work_at(b, F.with_flips(g1, g2, z), todo))):
  match o w:
    case En.Coal{} F.A{}:
      +e = {yes_room(Nat.is_lt(F.p_coal(F.z_a(z)), 10n), F.smelt(more(En.Coal{}, F.z_a(z))), h) : {Nat.is_lt(F.p_coal(F.z_a(z)), 10n) == True{} : Bool}}
      (F.A{}, (g1, (g2, (A.succ_le_of_lt(F.p_coal(F.z_a(z)), 10n, e),
        (%Equal.sym(Bool, Nat.is_lt(F.p_coal(F.z_a(z)), 10n), True{}, e) : {B.stored(B.guard(_, F.smelt(more(En.Coal{}, F.z_a(z)))), False{}, Some{F.who_at(F.A{})}, F.work_at(b, F.with_flips(g1, g2, z), todo)) ==
            F.work_at(b, F.set_pot(F.A{}, more(En.Coal{}, F.pot(F.A{}, z)), F.with_flips(g1, g2, z)), todo) : B.Work}
         {==})))))
    case En.Coal{} F.C{}:
      +e = {yes_room(Nat.is_lt(F.p_coal(F.z_c(z)), 10n), F.smelt(more(En.Coal{}, F.z_c(z))), h) : {Nat.is_lt(F.p_coal(F.z_c(z)), 10n) == True{} : Bool}}
      (F.C{}, (g1, (g2, (A.succ_le_of_lt(F.p_coal(F.z_c(z)), 10n, e),
        (%Equal.sym(Bool, Nat.is_lt(F.p_coal(F.z_c(z)), 10n), True{}, e) : {B.stored(B.guard(_, F.smelt(more(En.Coal{}, F.z_c(z)))), False{}, Some{F.who_at(F.C{})}, F.work_at(b, F.with_flips(g1, g2, z), todo)) ==
            F.work_at(b, F.set_pot(F.C{}, more(En.Coal{}, F.pot(F.C{}, z)), F.with_flips(g1, g2, z)), todo) : B.Work}
         {==})))))
    case En.Coal{} F.D{}:
      +e = {yes_room(Nat.is_lt(F.p_coal(F.z_d(z)), 10n), F.smelt(more(En.Coal{}, F.z_d(z))), h) : {Nat.is_lt(F.p_coal(F.z_d(z)), 10n) == True{} : Bool}}
      (F.D{}, (g1, (g2, (A.succ_le_of_lt(F.p_coal(F.z_d(z)), 10n, e),
        (%Equal.sym(Bool, Nat.is_lt(F.p_coal(F.z_d(z)), 10n), True{}, e) : {B.stored(B.guard(_, F.smelt(more(En.Coal{}, F.z_d(z)))), False{}, Some{F.who_at(F.D{})}, F.work_at(b, F.with_flips(g1, g2, z), todo)) ==
            F.work_at(b, F.set_pot(F.D{}, more(En.Coal{}, F.pot(F.D{}, z)), F.with_flips(g1, g2, z)), todo) : B.Work}
         {==})))))
    case En.Coal{} F.E{}:
      +e = {yes_room(Nat.is_lt(F.p_coal(F.z_e(z)), 10n), F.smelt(more(En.Coal{}, F.z_e(z))), h) : {Nat.is_lt(F.p_coal(F.z_e(z)), 10n) == True{} : Bool}}
      (F.E{}, (g1, (g2, (A.succ_le_of_lt(F.p_coal(F.z_e(z)), 10n, e),
        (%Equal.sym(Bool, Nat.is_lt(F.p_coal(F.z_e(z)), 10n), True{}, e) : {B.stored(B.guard(_, F.smelt(more(En.Coal{}, F.z_e(z)))), False{}, Some{F.who_at(F.E{})}, F.work_at(b, F.with_flips(g1, g2, z), todo)) ==
            F.work_at(b, F.set_pot(F.E{}, more(En.Coal{}, F.pot(F.E{}, z)), F.with_flips(g1, g2, z)), todo) : B.Work}
         {==})))))
    case En.Sand{} F.A{}:
      +e = {yes_room(Nat.is_lt(F.p_sand(F.z_a(z)), 10n), F.smelt(more(En.Sand{}, F.z_a(z))), h) : {Nat.is_lt(F.p_sand(F.z_a(z)), 10n) == True{} : Bool}}
      (F.A{}, (g1, (g2, (A.succ_le_of_lt(F.p_sand(F.z_a(z)), 10n, e),
        (%Equal.sym(Bool, Nat.is_lt(F.p_sand(F.z_a(z)), 10n), True{}, e) : {B.stored(B.guard(_, F.smelt(more(En.Sand{}, F.z_a(z)))), False{}, Some{F.who_at(F.A{})}, F.work_at(b, F.with_flips(g1, g2, z), todo)) ==
            F.work_at(b, F.set_pot(F.A{}, more(En.Sand{}, F.pot(F.A{}, z)), F.with_flips(g1, g2, z)), todo) : B.Work}
         {==})))))
    case En.Sand{} F.C{}:
      +e = {yes_room(Nat.is_lt(F.p_sand(F.z_c(z)), 10n), F.smelt(more(En.Sand{}, F.z_c(z))), h) : {Nat.is_lt(F.p_sand(F.z_c(z)), 10n) == True{} : Bool}}
      (F.C{}, (g1, (g2, (A.succ_le_of_lt(F.p_sand(F.z_c(z)), 10n, e),
        (%Equal.sym(Bool, Nat.is_lt(F.p_sand(F.z_c(z)), 10n), True{}, e) : {B.stored(B.guard(_, F.smelt(more(En.Sand{}, F.z_c(z)))), False{}, Some{F.who_at(F.C{})}, F.work_at(b, F.with_flips(g1, g2, z), todo)) ==
            F.work_at(b, F.set_pot(F.C{}, more(En.Sand{}, F.pot(F.C{}, z)), F.with_flips(g1, g2, z)), todo) : B.Work}
         {==})))))
    case En.Sand{} F.D{}:
      +e = {yes_room(Nat.is_lt(F.p_sand(F.z_d(z)), 10n), F.smelt(more(En.Sand{}, F.z_d(z))), h) : {Nat.is_lt(F.p_sand(F.z_d(z)), 10n) == True{} : Bool}}
      (F.D{}, (g1, (g2, (A.succ_le_of_lt(F.p_sand(F.z_d(z)), 10n, e),
        (%Equal.sym(Bool, Nat.is_lt(F.p_sand(F.z_d(z)), 10n), True{}, e) : {B.stored(B.guard(_, F.smelt(more(En.Sand{}, F.z_d(z)))), False{}, Some{F.who_at(F.D{})}, F.work_at(b, F.with_flips(g1, g2, z), todo)) ==
            F.work_at(b, F.set_pot(F.D{}, more(En.Sand{}, F.pot(F.D{}, z)), F.with_flips(g1, g2, z)), todo) : B.Work}
         {==})))))
    case En.Sand{} F.E{}:
      +e = {yes_room(Nat.is_lt(F.p_sand(F.z_e(z)), 10n), F.smelt(more(En.Sand{}, F.z_e(z))), h) : {Nat.is_lt(F.p_sand(F.z_e(z)), 10n) == True{} : Bool}}
      (F.E{}, (g1, (g2, (A.succ_le_of_lt(F.p_sand(F.z_e(z)), 10n, e),
        (%Equal.sym(Bool, Nat.is_lt(F.p_sand(F.z_e(z)), 10n), True{}, e) : {B.stored(B.guard(_, F.smelt(more(En.Sand{}, F.z_e(z)))), False{}, Some{F.who_at(F.E{})}, F.work_at(b, F.with_flips(g1, g2, z), todo)) ==
            F.work_at(b, F.set_pot(F.E{}, more(En.Sand{}, F.pot(F.E{}, z)), F.with_flips(g1, g2, z)), todo) : B.Work}
         {==})))))

def ore_door(o: En.Ore, d: Mo.Door, +b: F.Beat, +z: F.Z, +todo: +List<Nat>, +k: B.Tick, +g1: B.Sides, +g2: B.Sides, +ok: M.Yes(ore_ok(d)),
  +h: {Mo.takes(F.cells(b, z), En.item(o), d) == True{} : Bool}) -> OreIn(o, b, z, todo, Mo.land(d, En.item(o), k, F.work_at(b, F.with_flips(g1, g2, z), todo))):
  match d:
    case Mo.Door{+to, +dir, +f, None{}}:
      Empty.absurd(OreIn(o, b, z, todo, Mo.land(Mo.Door{to, dir, f, None{}}, En.item(o), k, F.work_at(b, F.with_flips(g1, g2, z), todo))), A.false_true(ok))
    case Mo.Door{+to, +dir, +f, Some{B.Track{+y0, +y1, +y2, +y3, +y4}}}:
      Empty.absurd(OreIn(o, b, z, todo, Mo.land(Mo.Door{to, dir, f, Some{B.Track{y0, y1, y2, y3, y4}}}, En.item(o), k, F.work_at(b, F.with_flips(g1, g2, z), todo))), A.false_true(ok))
    case Mo.Door{Some{0n}, +dir, +f, Some{B.Oven{+y0, +y1, +y2, +y3}}}:
      oven_in(o, F.A{}, y1, y2, y3, y0, dir, f, b, z, todo, k, g1, g2, h)
    case Mo.Door{Some{1n}, +dir, +f, Some{B.Oven{+y0, +y1, +y2, +y3}}}:
      oven_in(o, F.C{}, y1, y2, y3, y0, dir, f, b, z, todo, k, g1, g2, h)
    case Mo.Door{Some{2n}, +dir, +f, Some{B.Oven{+y0, +y1, +y2, +y3}}}:
      oven_in(o, F.D{}, y1, y2, y3, y0, dir, f, b, z, todo, k, g1, g2, h)
    case Mo.Door{Some{3n}, +dir, +f, Some{B.Oven{+y0, +y1, +y2, +y3}}}:
      oven_in(o, F.E{}, y1, y2, y3, y0, dir, f, b, z, todo, k, g1, g2, h)
    case Mo.Door{Some{4n+(+j)}, +dir, +f, Some{B.Oven{+y0, +y1, +y2, +y3}}}:
      Empty.absurd(OreIn(o, b, z, todo, Mo.land(Mo.Door{Some{4n+j}, dir, f, Some{B.Oven{y0, y1, y2, y3}}}, En.item(o), k, F.work_at(b, F.with_flips(g1, g2, z), todo))), A.false_true(ok))
    case Mo.Door{None{}, +dir, +f, Some{B.Oven{+y0, +y1, +y2, +y3}}}:
      Empty.absurd(OreIn(o, b, z, todo, Mo.land(Mo.Door{None{}, dir, f, Some{B.Oven{y0, y1, y2, y3}}}, En.item(o), k, F.work_at(b, F.with_flips(g1, g2, z), todo))), A.false_true(ok))
    case Mo.Door{+to, +dir, +f, Some{B.Hub{+y0}}}:
      Empty.absurd(OreIn(o, b, z, todo, Mo.land(Mo.Door{to, dir, f, Some{B.Hub{y0}}}, En.item(o), k, F.work_at(b, F.with_flips(g1, g2, z), todo))), A.false_true(ok))
    case Mo.Door{+to, +dir, +f, Some{B.Cross{+y0}}}:
      Empty.absurd(OreIn(o, b, z, todo, Mo.land(Mo.Door{to, dir, f, Some{B.Cross{y0}}}, En.item(o), k, F.work_at(b, F.with_flips(g1, g2, z), todo))), A.false_true(ok))
    case Mo.Door{+to, +dir, +f, Some{B.Span{+y0, +y1, +y2, +y3, +y4}}}:
      Empty.absurd(OreIn(o, b, z, todo, Mo.land(Mo.Door{to, dir, f, Some{B.Span{y0, y1, y2, y3, y4}}}, En.item(o), k, F.work_at(b, F.with_flips(g1, g2, z), todo))), span_door(y2, y0, y1, y3, y4, B.cell_at(F.cells(b, z), to), dir, f, En.item(o), ok, h))
    case Mo.Door{+to, +dir, +f, Some{B.Gate{+y0, +y1, +y2}}}:
      Empty.absurd(OreIn(o, b, z, todo, Mo.land(Mo.Door{to, dir, f, Some{B.Gate{y0, y1, y2}}}, En.item(o), k, F.work_at(b, F.with_flips(g1, g2, z), todo))), A.false_true(ok))
    case Mo.Door{+to, +dir, +f, Some{B.Lifter{+y0, +y1, +y2}}}:
      Empty.absurd(OreIn(o, b, z, todo, Mo.land(Mo.Door{to, dir, f, Some{B.Lifter{y0, y1, y2}}}, En.item(o), k, F.work_at(b, F.with_flips(g1, g2, z), todo))), A.false_true(ok))
    case Mo.Door{+to, +dir, +f, Some{B.Stack{+y0, +y1, +y2}}}:
      Empty.absurd(OreIn(o, b, z, todo, Mo.land(Mo.Door{to, dir, f, Some{B.Stack{y0, y1, y2}}}, En.item(o), k, F.work_at(b, F.with_flips(g1, g2, z), todo))), A.false_true(ok))
    case Mo.Door{+to, +dir, +f, Some{B.Sink{}}}:
      Empty.absurd(OreIn(o, b, z, todo, Mo.land(Mo.Door{to, dir, f, Some{B.Sink{}}}, En.item(o), k, F.work_at(b, F.with_flips(g1, g2, z), todo))), A.false_true(ok))
    case Mo.Door{+to, +dir, +f, Some{B.Fixed{}}}:
      Empty.absurd(OreIn(o, b, z, todo, Mo.land(Mo.Door{to, dir, f, Some{B.Fixed{}}}, En.item(o), k, F.work_at(b, F.with_flips(g1, g2, z), todo))), A.false_true(ok))

def ores(+o: En.Ore, +t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, +todo: +List<Nat>, +k: B.Tick, +v: B.Work, +ds: +List<B.Cell>, +d: Mo.Door, +ok: M.Yes(ore_ok(d)),
  +tk: {Mo.takes(F.cells(b, z), En.item(o), d) == True{} : Bool}, end: {v == Mo.land(d, En.item(o), k, Mo.recell(F.work_at(b, z, todo), ds)) : B.Work}, x: F.Turned(b, z, ds)) -> OreIn(o, b, z, todo, v):
  (+g1, y) = x
  (+g2, +e) = y
  %Equal.sym(B.Work, v, Mo.land(d, En.item(o), k, Mo.recell(F.work_at(b, z, todo), ds)), end) : OreIn(o, b, z, todo, _)
  %Equal.sym(+List<B.Cell>, ds, F.cells(b, F.with_flips(g1, g2, z)), e) : OreIn(o, b, z, todo, Mo.land(d, En.item(o), k, Mo.recell(F.work_at(b, z, todo), _)))
  ore_door(o, d, b, z, todo, k, g1, g2, ok, tk)

def ends_ok(o: En.Ore, +t: M.Timing, +l: B.Luck) -> M.Yes(around(~ore_ok, F.parts(t, l), F.end_at(o), En.item(o), F.end_base(o))):
  match o:
    case En.Coal{}:
      {==}
    case En.Sand{}:
      {==}

law ore_lands:
  for +o: En.Ore
  for +t: M.Timing
  for +l: B.Luck
  for +b: F.Beat
  for +z: F.Z
  for +todo: +List<Nat>
  for +k: B.Tick
  for +y: B.Way
  for +v: B.Work
  for n: Mo.Near(y, F.near(l, F.end_at(o), F.end_base(o)))
  for x: Mo.Landing(F.parts(t, l), k, En.item(o), Mo.beyond(F.parts(t, l), B.plain(F.end_at(o)), En.item(o), y), F.work_at(b, z, todo), v)
  OreIn(o, b, z, todo, v)

def ore_lands(o, t, l, b, z, todo, k, y, v, n, x):
  (+ds, x1) = x
  (+d, x2) = x1
  (fl, x3) = x2
  (i, x4) = x3
  (tk, end) = x4
  ores(o, t, l, b, z, todo, k, v, ds, d,
    every_in(~ore_ok, Mo.beyond(F.parts(t, l), B.plain(F.end_at(o)), En.item(o), y), d, i,
      around_near(~ore_ok, F.parts(t, l), F.end_at(o), En.item(o), F.end_base(o), y, out_ways(l, F.end_at(o), F.end_base(o), y, n), ends_ok(o, t, l))),
    tk, end, F.turned(t, l, b, z, ds, fl))

# ---- Nobody takes the ore ----

def or_no_l(a: Bool, -b: Bool, h: {a || b == False{} : Bool}) -> {a == False{} : Bool}:
  match a:
    case True{}:
      Empty.absurd({True{} == False{} : Bool}, A.true_false(h))
    case False{}:
      {==}

def or_no_r(a: Bool, +b: Bool, h: {a || b == False{} : Bool}) -> {b == False{} : Bool}:
  match a:
    case True{}:
      Empty.absurd({b == False{} : Bool}, A.true_false(h))
    case False{}:
      h

def no_in(es: +List<Mo.Door>, +cells: +List<B.Cell>, +item: M.Item, n: Nat, +h: {Mo.any(es, cells, item) == False{} : Bool}) -> {Mo.any(List.drop(&2, Mo.Door, es, n), cells, item) == False{} : Bool}:
  match es n:
    case es 0n:
      h
    case Nil{} 1n+k:
      h
    case Con{+e, +r} 1n+k:
      no_in(r, cells, item, k, or_no_r(Mo.takes(cells, item, e), Mo.any(r, cells, item), h))

def not_way(+t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, +i: Nat, +item: M.Item, +to: Nat, +dir: Game.Rot, +h: {Mo.would(F.parts(t, l), F.cells(b, z), B.plain(i), item, B.Way{to, dir}) == False{} : Bool}) ->
    {Mo.any(Mo.beyond(F.parts(t, l), B.plain(i), item, B.Way{to, dir}), F.cells(b, z), item) == False{} : Bool}:
  %Mo.accepts_is(3n, List.get(&2, B.Part, F.parts(t, l), to), List.get(&2, B.Cell, F.cells(b, z), to), F.parts(t, l), F.cells(b, z), Some{to}, dir, B.plain(i), item,
      F.valves(t, l, b, z), Mo.sound_get(F.parts(t, l), F.cells(b, z), to, F.valves(t, l, b, z)), {==}) : {_ == False{} : Bool}
  h

def ten(+n: Nat, +h: {Nat.is_lt(n, 10n) == False{} : Bool}) -> T.Le(10n, n):
  A.le_of_lt_false(n, 10n, h)

# The gate reaches all four smelters.
def way_up(o: En.Ore) -> B.Way:
  match o:
    case En.Coal{}:
      B.Way{6n, Game.North{}}
    case En.Sand{}:
      B.Way{7n, Game.North{}}

def full_at(o: En.Ore, w: F.Who, +t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z,
  +h: {Mo.any(Mo.beyond(F.parts(t, l), B.plain(F.end_at(o)), En.item(o), way_up(o)), F.cells(b, z), En.item(o)) == False{} : Bool}) -> T.Le(10n, ore(o, F.pot(w, z))):
  match o w:
    case En.Coal{} F.A{}:
      ten(F.p_coal(F.z_a(z)), no_room(Nat.is_lt(F.p_coal(F.z_a(z)), 10n), F.smelt(more(En.Coal{}, F.z_a(z))),
        or_no_l(B.taken(B.guard(Nat.is_lt(F.p_coal(F.z_a(z)), 10n), F.smelt(more(En.Coal{}, F.z_a(z))))), Mo.any(List.drop(&2, Mo.Door, Mo.beyond(F.parts(t, l), B.plain(4n), M.Coal{}, way_up(En.Coal{})), 5n), F.cells(b, z), M.Coal{}),
          no_in(Mo.beyond(F.parts(t, l), B.plain(4n), M.Coal{}, way_up(En.Coal{})), F.cells(b, z), M.Coal{}, 4n, h))))
    case En.Coal{} F.C{}:
      ten(F.p_coal(F.z_c(z)), no_room(Nat.is_lt(F.p_coal(F.z_c(z)), 10n), F.smelt(more(En.Coal{}, F.z_c(z))),
        or_no_l(B.taken(B.guard(Nat.is_lt(F.p_coal(F.z_c(z)), 10n), F.smelt(more(En.Coal{}, F.z_c(z))))), Mo.any(List.drop(&2, Mo.Door, Mo.beyond(F.parts(t, l), B.plain(4n), M.Coal{}, way_up(En.Coal{})), 1n), F.cells(b, z), M.Coal{}),
          no_in(Mo.beyond(F.parts(t, l), B.plain(4n), M.Coal{}, way_up(En.Coal{})), F.cells(b, z), M.Coal{}, 0n, h))))
    case En.Coal{} F.D{}:
      ten(F.p_coal(F.z_d(z)), no_room(Nat.is_lt(F.p_coal(F.z_d(z)), 10n), F.smelt(more(En.Coal{}, F.z_d(z))),
        or_no_l(B.taken(B.guard(Nat.is_lt(F.p_coal(F.z_d(z)), 10n), F.smelt(more(En.Coal{}, F.z_d(z))))), Mo.any(List.drop(&2, Mo.Door, Mo.beyond(F.parts(t, l), B.plain(4n), M.Coal{}, way_up(En.Coal{})), 2n), F.cells(b, z), M.Coal{}),
          no_in(Mo.beyond(F.parts(t, l), B.plain(4n), M.Coal{}, way_up(En.Coal{})), F.cells(b, z), M.Coal{}, 1n, h))))
    case En.Coal{} F.E{}:
      ten(F.p_coal(F.z_e(z)), no_room(Nat.is_lt(F.p_coal(F.z_e(z)), 10n), F.smelt(more(En.Coal{}, F.z_e(z))),
        or_no_l(B.taken(B.guard(Nat.is_lt(F.p_coal(F.z_e(z)), 10n), F.smelt(more(En.Coal{}, F.z_e(z))))), Mo.any(List.drop(&2, Mo.Door, Mo.beyond(F.parts(t, l), B.plain(4n), M.Coal{}, way_up(En.Coal{})), 4n), F.cells(b, z), M.Coal{}),
          no_in(Mo.beyond(F.parts(t, l), B.plain(4n), M.Coal{}, way_up(En.Coal{})), F.cells(b, z), M.Coal{}, 3n, h))))
    case En.Sand{} F.A{}:
      ten(F.p_sand(F.z_a(z)), no_room(Nat.is_lt(F.p_sand(F.z_a(z)), 10n), F.smelt(more(En.Sand{}, F.z_a(z))),
        or_no_l(B.taken(B.guard(Nat.is_lt(F.p_sand(F.z_a(z)), 10n), F.smelt(more(En.Sand{}, F.z_a(z))))), Mo.any(List.drop(&2, Mo.Door, Mo.beyond(F.parts(t, l), B.plain(5n), M.Sand{}, way_up(En.Sand{})), 3n), F.cells(b, z), M.Sand{}),
          no_in(Mo.beyond(F.parts(t, l), B.plain(5n), M.Sand{}, way_up(En.Sand{})), F.cells(b, z), M.Sand{}, 2n, h))))
    case En.Sand{} F.C{}:
      ten(F.p_sand(F.z_c(z)), no_room(Nat.is_lt(F.p_sand(F.z_c(z)), 10n), F.smelt(more(En.Sand{}, F.z_c(z))),
        or_no_l(B.taken(B.guard(Nat.is_lt(F.p_sand(F.z_c(z)), 10n), F.smelt(more(En.Sand{}, F.z_c(z))))), Mo.any(List.drop(&2, Mo.Door, Mo.beyond(F.parts(t, l), B.plain(5n), M.Sand{}, way_up(En.Sand{})), 4n), F.cells(b, z), M.Sand{}),
          no_in(Mo.beyond(F.parts(t, l), B.plain(5n), M.Sand{}, way_up(En.Sand{})), F.cells(b, z), M.Sand{}, 3n, h))))
    case En.Sand{} F.D{}:
      ten(F.p_sand(F.z_d(z)), no_room(Nat.is_lt(F.p_sand(F.z_d(z)), 10n), F.smelt(more(En.Sand{}, F.z_d(z))),
        or_no_l(B.taken(B.guard(Nat.is_lt(F.p_sand(F.z_d(z)), 10n), F.smelt(more(En.Sand{}, F.z_d(z))))), Mo.any(List.drop(&2, Mo.Door, Mo.beyond(F.parts(t, l), B.plain(5n), M.Sand{}, way_up(En.Sand{})), 2n), F.cells(b, z), M.Sand{}),
          no_in(Mo.beyond(F.parts(t, l), B.plain(5n), M.Sand{}, way_up(En.Sand{})), F.cells(b, z), M.Sand{}, 1n, h))))
    case En.Sand{} F.E{}:
      ten(F.p_sand(F.z_e(z)), no_room(Nat.is_lt(F.p_sand(F.z_e(z)), 10n), F.smelt(more(En.Sand{}, F.z_e(z))),
        or_no_l(B.taken(B.guard(Nat.is_lt(F.p_sand(F.z_e(z)), 10n), F.smelt(more(En.Sand{}, F.z_e(z))))), Mo.any(List.drop(&2, Mo.Door, Mo.beyond(F.parts(t, l), B.plain(5n), M.Sand{}, way_up(En.Sand{})), 1n), F.cells(b, z), M.Sand{}),
          no_in(Mo.beyond(F.parts(t, l), B.plain(5n), M.Sand{}, way_up(En.Sand{})), F.cells(b, z), M.Sand{}, 0n, h))))

law ore_full:
  for o: En.Ore
  for +w: F.Who
  for +t: M.Timing
  for +l: B.Luck
  for +b: F.Beat
  for +z: F.Z
  for +no: Mo.Nobody(F.near(l, F.end_at(o), F.end_base(o)), F.parts(t, l), F.cells(b, z), B.plain(F.end_at(o)), En.item(o))
  T.Le(10n, ore(o, F.pot(w, z)))

def ore_full(o, w, t, l, b, z, no):
  match o:
    case En.Coal{}:
      full_at(En.Coal{}, w, t, l, b, z, not_way(t, l, b, z, 4n, M.Coal{}, 6n, Game.North{},
        Lu.not_one(B.Way{6n, Game.North{}}, F.near(l, 4n, F.base_p()), F.parts(t, l), F.cells(b, z), B.plain(4n), M.Coal{}, in_ways(l, 4n, F.base_p(), B.Way{6n, Game.North{}}, Inr{Inr{Inl{{==}}}}), no)))
    case En.Sand{}:
      full_at(En.Sand{}, w, t, l, b, z, not_way(t, l, b, z, 5n, M.Sand{}, 7n, Game.North{},
        Lu.not_one(B.Way{7n, Game.North{}}, F.near(l, 5n, F.base_q()), F.parts(t, l), F.cells(b, z), B.plain(5n), M.Sand{}, in_ways(l, 5n, F.base_q(), B.Way{7n, Game.North{}}, Inr{Inr{Inl{{==}}}}), no)))

# ---- Any landing, with the flips named ----

def Landed(+t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, +todo: +List<Nat>, +k: B.Tick, +item: M.Item, +es: +List<Mo.Door>, +v: B.Work) -> Type:
  &g1:B.Sides -> &g2:B.Sides -> &d:Mo.Door -> (Mo.In(d, es) & ({Mo.takes(F.cells(b, z), item, d) == True{} : Bool} &
    {v == Mo.land(d, item, k, F.work_at(b, F.with_flips(g1, g2, z), todo)) : B.Work}))

def landed_at(+t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, +todo: +List<Nat>, +k: B.Tick, +item: M.Item, +es: +List<Mo.Door>, +v: B.Work, +ds: +List<B.Cell>, +d: Mo.Door,
  i: Mo.In(d, es), tk: {Mo.takes(F.cells(b, z), item, d) == True{} : Bool}, +end: {v == Mo.land(d, item, k, Mo.recell(F.work_at(b, z, todo), ds)) : B.Work}, x: F.Turned(b, z, ds)) ->
    Landed(t, l, b, z, todo, k, item, es, v):
  (+g1, y) = x
  (+g2, +e) = y
  (g1, (g2, (d, (i, (tk,
    (%e : {v == Mo.land(d, item, k, Mo.recell(F.work_at(b, z, todo), _)) : B.Work}
     end))))))

def landed(+t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, +todo: +List<Nat>, +k: B.Tick, +item: M.Item, +es: +List<Mo.Door>, +v: B.Work,
  x: Mo.Landing(F.parts(t, l), k, item, es, F.work_at(b, z, todo), v)) -> Landed(t, l, b, z, todo, k, item, es, v):
  (+ds, x1) = x
  (+d, x2) = x1
  (fl, x3) = x2
  (i, x4) = x3
  (tk, end) = x4
  landed_at(t, l, b, z, todo, k, item, es, v, ds, d, i, tk, end, F.turned(t, l, b, z, ds, fl))

# ---- Silicon onto a belt ----

def alike(a: Bool, b: Bool) -> Bool:
  match a b:
    case True{} True{}:
      True{}
    case False{} False{}:
      True{}
    case _ _:
      False{}

def exit_ok(e: M.Exit, +side: Bool) -> Bool:
  match e:
    case M.Into{k, s}:
      alike(s, side)
    case o:
      False{}

def lane_no(w: F.Who) -> Nat:
  F.half_at(F.half_of(w))

def silicon_part(p: B.Part, +w: F.Who, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From) -> Bool:
  match p:
    case B.Oven{a, b, c, d}:
      True{}
    case B.Span{a, b, c, d, e}:
      closed(c, f)
    case B.Fixed{}:
      True{}
    case B.Track{a, armored, rot, d, e}:
      B.is_place(to, lane_no(w)) && (Bool.not(armored) && exit_ok(M.meet(0n, dir, rot), F.side_of(w)))
    case o:
      False{}

def silicon_ok(+w: F.Who, e: Mo.Door) -> Bool:
  match e:
    case Mo.Door{to, dir, f, None{}}:
      False{}
    case Mo.Door{+to, +dir, +f, Some{p}}:
      silicon_part(p, w, to, dir, f)

# A belt with one more item, behind the others.
def fuller(+s: F.Strip, +next: M.Load) -> F.Strip:
  F.Strip{next, F.s_low(s), 0n, Ent.added(F.s_due(s), 5n, 12n)}

def wakes(+s: F.Strip) -> Bool:
  Nat.is_eq(F.s_nap(s), 60n)

def Pushed(+w: F.Who, +s: F.Strip, +next: M.Load) -> Data:
  {M.push(F.s_load(s), M.Silicon{}, M.entry(F.side_of(w))) == Some{next} : Maybe<&2, M.Load>}

def my_lane(+w: F.Who, +z: F.Z) -> F.Strip:
  F.lane(F.half_of(w), z)

def SiliconIn(+w: F.Who, +b: F.Beat, +z: F.Z, +todo: +List<Nat>, +v: B.Work) -> Type:
  &next:M.Load -> &g1:B.Sides -> &g2:B.Sides -> (Pushed(w, my_lane(w, z), next) &
    {v == F.work_at(b, F.set_lane(F.half_of(w), fuller(my_lane(w, z), next), F.with_flips(g1, g2, z)), M.wake(wakes(my_lane(w, z)), lane_no(w), todo)) : B.Work})

def Taken(+got: Maybe<&2, B.Cell>, +load: M.Load, +side: Bool, +low: U32) -> Data:
  Sigma<&2, &2, M.Load, +next => M.Both({M.push(load, M.Silicon{}, M.entry(side)) == Some{next} : Maybe<&2, M.Load>}, {got == Some{B.Belt{next, low, 0n}} : Maybe<&2, B.Cell>})>

def pushed(got: Maybe<&2, M.Load>, +low: U32, +h: {B.taken(B.belted(got, low)) == True{} : Bool}) ->
    Sigma<&2, &2, M.Load, +next => M.Both({got == Some{next} : Maybe<&2, M.Load>}, {B.belted(got, low) == Some{B.Belt{next, low, 0n}} : Maybe<&2, B.Cell>})>:
  match got:
    case None{}:
      Empty.absurd(Sigma<&2, &2, M.Load, +next => M.Both({None{} == Some{next} : Maybe<&2, M.Load>}, {B.belted(None{}, low) == Some{B.Belt{next, low, 0n}} : Maybe<&2, B.Cell>})>, A.false_true(h))
    case Some{+next}:
      (next, ({==}, {==}))

def belt_got(free: Bool, +load: M.Load, +side: Bool, +low: U32, +h: {B.taken(B.belt_in(free, load, M.Silicon{}, M.entry(side), low)) == True{} : Bool}) ->
    Taken(B.belt_in(free, load, M.Silicon{}, M.entry(side), low), load, side, low):
  match free:
    case False{}:
      Empty.absurd(Taken(None{}, load, side, low), A.false_true(h))
    case True{}:
      pushed(M.push(load, M.Silicon{}, M.entry(side)), low, h)

def track_got(e: M.Exit, armored: Bool, side: Bool, +belt: Bool, +load: M.Load, +low: U32, +ok: M.Yes(Bool.not(armored) && exit_ok(e, side)),
  +h: {B.taken(B.belt_take(e, armored, belt, load, M.Silicon{}, low)) == True{} : Bool}) -> Taken(B.belt_take(e, armored, belt, load, M.Silicon{}, low), load, side, low):
  match e armored side:
    case M.Into{k, True{}} False{} True{}:
      belt_got(M.open(low, True{}) && True{}, load, True{}, low, h)
    case M.Into{k, False{}} False{} False{}:
      belt_got(M.open(low, False{}) && True{}, load, False{}, low, h)
    case M.Wall{} True{} True{}:
      Empty.absurd(Taken(B.belt_take(M.Wall{}, True{}, belt, load, M.Silicon{}, low), load, True{}, low), A.false_true(ok))
    case M.Wall{} True{} False{}:
      Empty.absurd(Taken(B.belt_take(M.Wall{}, True{}, belt, load, M.Silicon{}, low), load, False{}, low), A.false_true(ok))
    case M.Wall{} False{} True{}:
      Empty.absurd(Taken(B.belt_take(M.Wall{}, False{}, belt, load, M.Silicon{}, low), load, True{}, low), A.false_true(ok))
    case M.Wall{} False{} False{}:
      Empty.absurd(Taken(B.belt_take(M.Wall{}, False{}, belt, load, M.Silicon{}, low), load, False{}, low), A.false_true(ok))
    case M.Sink{} True{} True{}:
      Empty.absurd(Taken(B.belt_take(M.Sink{}, True{}, belt, load, M.Silicon{}, low), load, True{}, low), A.false_true(ok))
    case M.Sink{} True{} False{}:
      Empty.absurd(Taken(B.belt_take(M.Sink{}, True{}, belt, load, M.Silicon{}, low), load, False{}, low), A.false_true(ok))
    case M.Sink{} False{} True{}:
      Empty.absurd(Taken(B.belt_take(M.Sink{}, False{}, belt, load, M.Silicon{}, low), load, True{}, low), A.false_true(ok))
    case M.Sink{} False{} False{}:
      Empty.absurd(Taken(B.belt_take(M.Sink{}, False{}, belt, load, M.Silicon{}, low), load, False{}, low), A.false_true(ok))
    case M.Into{+k, True{}} True{} True{}:
      Empty.absurd(Taken(B.belt_take(M.Into{k, True{}}, True{}, belt, load, M.Silicon{}, low), load, True{}, low), A.false_true(ok))
    case M.Into{+k, True{}} True{} False{}:
      Empty.absurd(Taken(B.belt_take(M.Into{k, True{}}, True{}, belt, load, M.Silicon{}, low), load, False{}, low), A.false_true(ok))
    case M.Into{+k, True{}} False{} False{}:
      Empty.absurd(Taken(B.belt_take(M.Into{k, True{}}, False{}, belt, load, M.Silicon{}, low), load, False{}, low), A.false_true(ok))
    case M.Into{+k, False{}} True{} True{}:
      Empty.absurd(Taken(B.belt_take(M.Into{k, False{}}, True{}, belt, load, M.Silicon{}, low), load, True{}, low), A.false_true(ok))
    case M.Into{+k, False{}} True{} False{}:
      Empty.absurd(Taken(B.belt_take(M.Into{k, False{}}, True{}, belt, load, M.Silicon{}, low), load, False{}, low), A.false_true(ok))
    case M.Into{+k, False{}} False{} True{}:
      Empty.absurd(Taken(B.belt_take(M.Into{k, False{}}, False{}, belt, load, M.Silicon{}, low), load, True{}, low), A.false_true(ok))

def place_is(to: Maybe<&2, Nat>, +k: Nat, +h: M.Yes(B.is_place(to, k))) -> {to == Some{k} : Maybe<&2, Nat>}:
  match to:
    case None{}:
      Empty.absurd({None{} == Some{k} : Maybe<&2, Nat>}, A.false_true(h))
    case Some{+x}:
      Equal.cong(Nat, Maybe<&2, Nat>, j => Some{j}, x, k, M.nat_sound(x, k, h))

def track_put(w: F.Who, +sp: U32, +ar: Bool, +rot: Game.Rot, +fr: Maybe<&2, Nat>, +al: Bool, +dir: Game.Rot, +f: B.From, +b: F.Beat, +z: F.Z, +todo: +List<Nat>, +k: B.Tick, +g1: B.Sides, +g2: B.Sides,
  x: Taken(B.belt_take(M.meet(0n, dir, rot), ar, B.belt_of(f), F.s_load(my_lane(w, z)), M.Silicon{}, F.s_low(my_lane(w, z))), F.s_load(my_lane(w, z)), F.side_of(w), F.s_low(my_lane(w, z)))) ->
    SiliconIn(w, b, z, todo, Mo.land(Mo.Door{Some{lane_no(w)}, dir, f, Some{B.Track{sp, ar, rot, fr, al}}}, M.Silicon{}, k, F.work_at(b, F.with_flips(g1, g2, z), todo))):
  match w:
    case F.A{}:
      (+next, y) = x
      (+in, +es) = y
      (next, (g1, (g2, (in,
        (%Equal.sym(Maybe<&2, B.Cell>, B.belt_take(M.meet(0n, dir, rot), ar, B.belt_of(f), F.s_load(F.z_h1(z)), M.Silicon{}, F.s_low(F.z_h1(z))), Some{B.Belt{next, F.s_low(F.z_h1(z)), 0n}}, es) :
           {B.stored(_, Nat.is_eq(F.s_nap(F.z_h1(z)), 60n), Some{8n}, F.work_at(b, F.with_flips(g1, g2, z), todo)) ==
             F.work_at(b, F.set_lane(F.half_of(F.A{}), fuller(F.z_h1(z), next), F.with_flips(g1, g2, z)), M.wake(wakes(F.z_h1(z)), 8n, todo)) : B.Work}
         {==})))))
    case F.C{}:
      (+next, y) = x
      (+in, +es) = y
      (next, (g1, (g2, (in,
        (%Equal.sym(Maybe<&2, B.Cell>, B.belt_take(M.meet(0n, dir, rot), ar, B.belt_of(f), F.s_load(F.z_h1(z)), M.Silicon{}, F.s_low(F.z_h1(z))), Some{B.Belt{next, F.s_low(F.z_h1(z)), 0n}}, es) :
           {B.stored(_, Nat.is_eq(F.s_nap(F.z_h1(z)), 60n), Some{8n}, F.work_at(b, F.with_flips(g1, g2, z), todo)) ==
             F.work_at(b, F.set_lane(F.half_of(F.C{}), fuller(F.z_h1(z), next), F.with_flips(g1, g2, z)), M.wake(wakes(F.z_h1(z)), 8n, todo)) : B.Work}
         {==})))))
    case F.D{}:
      (+next, y) = x
      (+in, +es) = y
      (next, (g1, (g2, (in,
        (%Equal.sym(Maybe<&2, B.Cell>, B.belt_take(M.meet(0n, dir, rot), ar, B.belt_of(f), F.s_load(F.z_h2(z)), M.Silicon{}, F.s_low(F.z_h2(z))), Some{B.Belt{next, F.s_low(F.z_h2(z)), 0n}}, es) :
           {B.stored(_, Nat.is_eq(F.s_nap(F.z_h2(z)), 60n), Some{9n}, F.work_at(b, F.with_flips(g1, g2, z), todo)) ==
             F.work_at(b, F.set_lane(F.half_of(F.D{}), fuller(F.z_h2(z), next), F.with_flips(g1, g2, z)), M.wake(wakes(F.z_h2(z)), 9n, todo)) : B.Work}
         {==})))))
    case F.E{}:
      (+next, y) = x
      (+in, +es) = y
      (next, (g1, (g2, (in,
        (%Equal.sym(Maybe<&2, B.Cell>, B.belt_take(M.meet(0n, dir, rot), ar, B.belt_of(f), F.s_load(F.z_h2(z)), M.Silicon{}, F.s_low(F.z_h2(z))), Some{B.Belt{next, F.s_low(F.z_h2(z)), 0n}}, es) :
           {B.stored(_, Nat.is_eq(F.s_nap(F.z_h2(z)), 60n), Some{9n}, F.work_at(b, F.with_flips(g1, g2, z), todo)) ==
             F.work_at(b, F.set_lane(F.half_of(F.E{}), fuller(F.z_h2(z), next), F.with_flips(g1, g2, z)), M.wake(wakes(F.z_h2(z)), 9n, todo)) : B.Work}
         {==})))))

def track_there(w: F.Who, +sp: U32, +ar: Bool, +rot: Game.Rot, +fr: Maybe<&2, Nat>, +al: Bool, +dir: Game.Rot, +f: B.From, +b: F.Beat, +z: F.Z,
  +ok: M.Yes(Bool.not(ar) && exit_ok(M.meet(0n, dir, rot), F.side_of(w))),
  +h: {Mo.takes(F.cells(b, z), M.Silicon{}, Mo.Door{Some{lane_no(w)}, dir, f, Some{B.Track{sp, ar, rot, fr, al}}}) == True{} : Bool}) ->
    Taken(B.belt_take(M.meet(0n, dir, rot), ar, B.belt_of(f), F.s_load(my_lane(w, z)), M.Silicon{}, F.s_low(my_lane(w, z))), F.s_load(my_lane(w, z)), F.side_of(w), F.s_low(my_lane(w, z))):
  match w:
    case F.A{}:
      track_got(M.meet(0n, dir, rot), ar, F.side_of(F.A{}), B.belt_of(f), F.s_load(F.z_h1(z)), F.s_low(F.z_h1(z)), ok, h)
    case F.C{}:
      track_got(M.meet(0n, dir, rot), ar, F.side_of(F.C{}), B.belt_of(f), F.s_load(F.z_h1(z)), F.s_low(F.z_h1(z)), ok, h)
    case F.D{}:
      track_got(M.meet(0n, dir, rot), ar, F.side_of(F.D{}), B.belt_of(f), F.s_load(F.z_h2(z)), F.s_low(F.z_h2(z)), ok, h)
    case F.E{}:
      track_got(M.meet(0n, dir, rot), ar, F.side_of(F.E{}), B.belt_of(f), F.s_load(F.z_h2(z)), F.s_low(F.z_h2(z)), ok, h)

def track_in(+w: F.Who, +sp: U32, +ar: Bool, +rot: Game.Rot, +fr: Maybe<&2, Nat>, +al: Bool, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +b: F.Beat, +z: F.Z, +todo: +List<Nat>, +k: B.Tick, +g1: B.Sides, +g2: B.Sides,
  +ok: M.Yes(B.is_place(to, lane_no(w)) && (Bool.not(ar) && exit_ok(M.meet(0n, dir, rot), F.side_of(w)))),
  +h: {Mo.takes(F.cells(b, z), M.Silicon{}, Mo.Door{to, dir, f, Some{B.Track{sp, ar, rot, fr, al}}}) == True{} : Bool}) ->
    SiliconIn(w, b, z, todo, Mo.land(Mo.Door{to, dir, f, Some{B.Track{sp, ar, rot, fr, al}}}, M.Silicon{}, k, F.work_at(b, F.with_flips(g1, g2, z), todo))):
  +e = {place_is(to, lane_no(w), M.left(B.is_place(to, lane_no(w)), Bool.not(ar) && exit_ok(M.meet(0n, dir, rot), F.side_of(w)), ok)) : {to == Some{lane_no(w)} : Maybe<&2, Nat>}}
  %Equal.sym(Maybe<&2, Nat>, to, Some{lane_no(w)}, e) : SiliconIn(w, b, z, todo, Mo.land(Mo.Door{_, dir, f, Some{B.Track{sp, ar, rot, fr, al}}}, M.Silicon{}, k, F.work_at(b, F.with_flips(g1, g2, z), todo)))
  track_put(w, sp, ar, rot, fr, al, dir, f, b, z, todo, k, g1, g2,
    track_there(w, sp, ar, rot, fr, al, dir, f, b, z, M.right(B.is_place(to, lane_no(w)), Bool.not(ar) && exit_ok(M.meet(0n, dir, rot), F.side_of(w)), ok),
      (%e : {Mo.takes(F.cells(b, z), M.Silicon{}, Mo.Door{_, dir, f, Some{B.Track{sp, ar, rot, fr, al}}}) == True{} : Bool}
        h)))

def oven_shut(c: Maybe<&2, B.Cell>, +on: Bool, +g: U32, +u: U32, +nr: +List<B.Way>, +dir: Game.Rot, +f: B.From, h: {B.taken(B.take(Some{B.Oven{on, g, u, nr}}, c, dir, f, M.Silicon{}, False{})) == True{} : Bool}) -> Empty:
  match c:
    case None{}:
      A.false_true(h)
    case Some{B.Belt{y0, y1, y2}}:
      A.false_true(h)
    case Some{B.Smelt{y0, y1, y2, y3, y4}}:
      A.false_true(h)
    case Some{B.Held{y0, y1, y2, y3, y4, y5, y6}}:
      A.false_true(h)
    case Some{B.Lanes{y0, y1, y2, y3, y4}}:
      A.false_true(h)
    case Some{B.Stock{y0, y1, y2, y3, y4, y5, y6, y7}}:
      A.false_true(h)
    case Some{B.Flips{y0, y1, y2, y3}}:
      A.false_true(h)
    case Some{B.Lift{y0, y1, y2}}:
      A.false_true(h)
    case Some{B.Tray{y0, y1, y2, y3, y4, y5}}:
      A.false_true(h)
    case Some{B.Still{}}:
      A.false_true(h)

def silicon_door(+w: F.Who, d: Mo.Door, +b: F.Beat, +z: F.Z, +todo: +List<Nat>, +k: B.Tick, +g1: B.Sides, +g2: B.Sides, +ok: M.Yes(silicon_ok(w, d)),
  +h: {Mo.takes(F.cells(b, z), M.Silicon{}, d) == True{} : Bool}) -> SiliconIn(w, b, z, todo, Mo.land(d, M.Silicon{}, k, F.work_at(b, F.with_flips(g1, g2, z), todo))):
  match d:
    case Mo.Door{+to, +dir, +f, None{}}:
      Empty.absurd(SiliconIn(w, b, z, todo, Mo.land(Mo.Door{to, dir, f, None{}}, M.Silicon{}, k, F.work_at(b, F.with_flips(g1, g2, z), todo))), A.false_true(ok))
    case Mo.Door{+to, +dir, +f, Some{B.Track{+y0, +y1, +y2, +y3, +y4}}}:
      track_in(w, y0, y1, y2, y3, y4, to, dir, f, b, z, todo, k, g1, g2, ok, h)
    case Mo.Door{+to, +dir, +f, Some{B.Oven{+y0, +y1, +y2, +y3}}}:
      Empty.absurd(SiliconIn(w, b, z, todo, Mo.land(Mo.Door{to, dir, f, Some{B.Oven{y0, y1, y2, y3}}}, M.Silicon{}, k, F.work_at(b, F.with_flips(g1, g2, z), todo))), oven_shut(B.cell_at(F.cells(b, z), to), y0, y1, y2, y3, dir, f, h))
    case Mo.Door{+to, +dir, +f, Some{B.Hub{+y0}}}:
      Empty.absurd(SiliconIn(w, b, z, todo, Mo.land(Mo.Door{to, dir, f, Some{B.Hub{y0}}}, M.Silicon{}, k, F.work_at(b, F.with_flips(g1, g2, z), todo))), A.false_true(ok))
    case Mo.Door{+to, +dir, +f, Some{B.Cross{+y0}}}:
      Empty.absurd(SiliconIn(w, b, z, todo, Mo.land(Mo.Door{to, dir, f, Some{B.Cross{y0}}}, M.Silicon{}, k, F.work_at(b, F.with_flips(g1, g2, z), todo))), A.false_true(ok))
    case Mo.Door{+to, +dir, +f, Some{B.Span{+y0, +y1, +y2, +y3, +y4}}}:
      Empty.absurd(SiliconIn(w, b, z, todo, Mo.land(Mo.Door{to, dir, f, Some{B.Span{y0, y1, y2, y3, y4}}}, M.Silicon{}, k, F.work_at(b, F.with_flips(g1, g2, z), todo))), span_door(y2, y0, y1, y3, y4, B.cell_at(F.cells(b, z), to), dir, f, M.Silicon{}, ok, h))
    case Mo.Door{+to, +dir, +f, Some{B.Gate{+y0, +y1, +y2}}}:
      Empty.absurd(SiliconIn(w, b, z, todo, Mo.land(Mo.Door{to, dir, f, Some{B.Gate{y0, y1, y2}}}, M.Silicon{}, k, F.work_at(b, F.with_flips(g1, g2, z), todo))), A.false_true(ok))
    case Mo.Door{+to, +dir, +f, Some{B.Lifter{+y0, +y1, +y2}}}:
      Empty.absurd(SiliconIn(w, b, z, todo, Mo.land(Mo.Door{to, dir, f, Some{B.Lifter{y0, y1, y2}}}, M.Silicon{}, k, F.work_at(b, F.with_flips(g1, g2, z), todo))), A.false_true(ok))
    case Mo.Door{+to, +dir, +f, Some{B.Stack{+y0, +y1, +y2}}}:
      Empty.absurd(SiliconIn(w, b, z, todo, Mo.land(Mo.Door{to, dir, f, Some{B.Stack{y0, y1, y2}}}, M.Silicon{}, k, F.work_at(b, F.with_flips(g1, g2, z), todo))), A.false_true(ok))
    case Mo.Door{+to, +dir, +f, Some{B.Sink{}}}:
      Empty.absurd(SiliconIn(w, b, z, todo, Mo.land(Mo.Door{to, dir, f, Some{B.Sink{}}}, M.Silicon{}, k, F.work_at(b, F.with_flips(g1, g2, z), todo))), A.false_true(ok))
    case Mo.Door{+to, +dir, +f, Some{B.Fixed{}}}:
      Empty.absurd(SiliconIn(w, b, z, todo, Mo.land(Mo.Door{to, dir, f, Some{B.Fixed{}}}, M.Silicon{}, k, F.work_at(b, F.with_flips(g1, g2, z), todo))), A.false_true(h))

def silicon_at(+w: F.Who, +b: F.Beat, +z: F.Z, +todo: +List<Nat>, +k: B.Tick, +v: B.Work, +g1: B.Sides, +g2: B.Sides, +d: Mo.Door, +ok: M.Yes(silicon_ok(w, d)),
  +tk: {Mo.takes(F.cells(b, z), M.Silicon{}, d) == True{} : Bool}, end: {v == Mo.land(d, M.Silicon{}, k, F.work_at(b, F.with_flips(g1, g2, z), todo)) : B.Work}) -> SiliconIn(w, b, z, todo, v):
  %Equal.sym(B.Work, v, Mo.land(d, M.Silicon{}, k, F.work_at(b, F.with_flips(g1, g2, z), todo)), end) : SiliconIn(w, b, z, todo, _)
  silicon_door(w, d, b, z, todo, k, g1, g2, ok, tk)

law silicon_lands:
  for w: F.Who
  for +t: M.Timing
  for +l: B.Luck
  for +b: F.Beat
  for +z: F.Z
  for +todo: +List<Nat>
  for +k: B.Tick
  for +y: B.Way
  for +v: B.Work
  for n: Mo.Near(y, F.near(l, F.who_at(w), F.base_of(w)))
  for x: Mo.Landing(F.parts(t, l), k, M.Silicon{}, Mo.beyond(F.parts(t, l), B.plain(F.who_at(w)), M.Silicon{}, y), F.work_at(b, z, todo), v)
  SiliconIn(w, b, z, todo, v)

def lands_a(+t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, +todo: +List<Nat>, +k: B.Tick, +y: B.Way, +v: B.Work, n: Mo.Near(y, F.near(l, 0n, F.base_a())),
  x: Landed(t, l, b, z, todo, k, M.Silicon{}, Mo.beyond(F.parts(t, l), B.plain(0n), M.Silicon{}, y), v)) -> SiliconIn(F.A{}, b, z, todo, v):
  (+g1, x1) = x
  (+g2, x2) = x1
  (+d, x3) = x2
  (i, x4) = x3
  (tk, end) = x4
  silicon_at(F.A{}, b, z, todo, k, v, g1, g2, d,
    every_in(~(e => silicon_ok(F.A{}, e)), Mo.beyond(F.parts(t, l), B.plain(0n), M.Silicon{}, y), d, i,
      around_near(~(e => silicon_ok(F.A{}, e)), F.parts(t, l), 0n, M.Silicon{}, F.base_a(), y, out_ways(l, 0n, F.base_a(), y, n), {==})), tk, end)

def lands_c(+t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, +todo: +List<Nat>, +k: B.Tick, +y: B.Way, +v: B.Work, n: Mo.Near(y, F.near(l, 1n, F.base_c())),
  x: Landed(t, l, b, z, todo, k, M.Silicon{}, Mo.beyond(F.parts(t, l), B.plain(1n), M.Silicon{}, y), v)) -> SiliconIn(F.C{}, b, z, todo, v):
  (+g1, x1) = x
  (+g2, x2) = x1
  (+d, x3) = x2
  (i, x4) = x3
  (tk, end) = x4
  silicon_at(F.C{}, b, z, todo, k, v, g1, g2, d,
    every_in(~(e => silicon_ok(F.C{}, e)), Mo.beyond(F.parts(t, l), B.plain(1n), M.Silicon{}, y), d, i,
      around_near(~(e => silicon_ok(F.C{}, e)), F.parts(t, l), 1n, M.Silicon{}, F.base_c(), y, out_ways(l, 1n, F.base_c(), y, n), {==})), tk, end)

def lands_d(+t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, +todo: +List<Nat>, +k: B.Tick, +y: B.Way, +v: B.Work, n: Mo.Near(y, F.near(l, 2n, F.base_d())),
  x: Landed(t, l, b, z, todo, k, M.Silicon{}, Mo.beyond(F.parts(t, l), B.plain(2n), M.Silicon{}, y), v)) -> SiliconIn(F.D{}, b, z, todo, v):
  (+g1, x1) = x
  (+g2, x2) = x1
  (+d, x3) = x2
  (i, x4) = x3
  (tk, end) = x4
  silicon_at(F.D{}, b, z, todo, k, v, g1, g2, d,
    every_in(~(e => silicon_ok(F.D{}, e)), Mo.beyond(F.parts(t, l), B.plain(2n), M.Silicon{}, y), d, i,
      around_near(~(e => silicon_ok(F.D{}, e)), F.parts(t, l), 2n, M.Silicon{}, F.base_d(), y, out_ways(l, 2n, F.base_d(), y, n), {==})), tk, end)

def lands_e(+t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, +todo: +List<Nat>, +k: B.Tick, +y: B.Way, +v: B.Work, n: Mo.Near(y, F.near(l, 3n, F.base_e())),
  x: Landed(t, l, b, z, todo, k, M.Silicon{}, Mo.beyond(F.parts(t, l), B.plain(3n), M.Silicon{}, y), v)) -> SiliconIn(F.E{}, b, z, todo, v):
  (+g1, x1) = x
  (+g2, x2) = x1
  (+d, x3) = x2
  (i, x4) = x3
  (tk, end) = x4
  silicon_at(F.E{}, b, z, todo, k, v, g1, g2, d,
    every_in(~(e => silicon_ok(F.E{}, e)), Mo.beyond(F.parts(t, l), B.plain(3n), M.Silicon{}, y), d, i,
      around_near(~(e => silicon_ok(F.E{}, e)), F.parts(t, l), 3n, M.Silicon{}, F.base_e(), y, out_ways(l, 3n, F.base_e(), y, n), {==})), tk, end)

def silicon_lands(w, t, l, b, z, todo, k, y, v, n, x):
  match w:
    case F.A{}:
      lands_a(t, l, b, z, todo, k, y, v, n, landed(t, l, b, z, todo, k, M.Silicon{}, Mo.beyond(F.parts(t, l), B.plain(0n), M.Silicon{}, y), v, x))
    case F.C{}:
      lands_c(t, l, b, z, todo, k, y, v, n, landed(t, l, b, z, todo, k, M.Silicon{}, Mo.beyond(F.parts(t, l), B.plain(1n), M.Silicon{}, y), v, x))
    case F.D{}:
      lands_d(t, l, b, z, todo, k, y, v, n, landed(t, l, b, z, todo, k, M.Silicon{}, Mo.beyond(F.parts(t, l), B.plain(2n), M.Silicon{}, y), v, x))
    case F.E{}:
      lands_e(t, l, b, z, todo, k, y, v, n, landed(t, l, b, z, todo, k, M.Silicon{}, Mo.beyond(F.parts(t, l), B.plain(3n), M.Silicon{}, y), v, x))

# Nobody takes the silicon: the belt has no room.
def belt_full(w: F.Who, +t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, +no: Mo.Nobody(F.near(l, F.who_at(w), F.base_of(w)), F.parts(t, l), F.cells(b, z), B.plain(F.who_at(w)), M.Silicon{})) ->
    {B.taken(B.belt_in(M.open(F.s_low(my_lane(w, z)), F.side_of(w)) && True{}, F.s_load(my_lane(w, z)), M.Silicon{}, M.entry(F.side_of(w)), F.s_low(my_lane(w, z)))) == False{} : Bool}:
  match w:
    case F.A{}:
      or_no_l(B.taken(B.belt_in(M.open(F.s_low(F.z_h1(z)), F.side_of(F.A{})) && True{}, F.s_load(F.z_h1(z)), M.Silicon{}, M.entry(F.side_of(F.A{})), F.s_low(F.z_h1(z)))), False{},
        not_way(t, l, b, z, 0n, M.Silicon{}, 8n, Game.North{},
          Lu.not_one(B.Way{8n, Game.North{}}, F.near(l, 0n, F.base_a()), F.parts(t, l), F.cells(b, z), B.plain(0n), M.Silicon{}, in_ways(l, 0n, F.base_a(), B.Way{8n, Game.North{}}, Inr{Inr{Inr{Inl{{==}}}}}), no)))
    case F.C{}:
      or_no_l(B.taken(B.belt_in(M.open(F.s_low(F.z_h1(z)), F.side_of(F.C{})) && True{}, F.s_load(F.z_h1(z)), M.Silicon{}, M.entry(F.side_of(F.C{})), F.s_low(F.z_h1(z)))), False{},
        not_way(t, l, b, z, 1n, M.Silicon{}, 8n, Game.West{},
          Lu.not_one(B.Way{8n, Game.West{}}, F.near(l, 1n, F.base_c()), F.parts(t, l), F.cells(b, z), B.plain(1n), M.Silicon{}, in_ways(l, 1n, F.base_c(), B.Way{8n, Game.West{}}, Inr{Inr{Inr{Inl{{==}}}}}), no)))
    case F.D{}:
      or_no_l(B.taken(B.belt_in(M.open(F.s_low(F.z_h2(z)), F.side_of(F.D{})) && True{}, F.s_load(F.z_h2(z)), M.Silicon{}, M.entry(F.side_of(F.D{})), F.s_low(F.z_h2(z)))), False{},
        not_way(t, l, b, z, 2n, M.Silicon{}, 9n, Game.North{},
          Lu.not_one(B.Way{9n, Game.North{}}, F.near(l, 2n, F.base_d()), F.parts(t, l), F.cells(b, z), B.plain(2n), M.Silicon{}, in_ways(l, 2n, F.base_d(), B.Way{9n, Game.North{}}, Inr{Inr{Inr{Inl{{==}}}}}), no)))
    case F.E{}:
      or_no_l(B.taken(B.belt_in(M.open(F.s_low(F.z_h2(z)), F.side_of(F.E{})) && True{}, F.s_load(F.z_h2(z)), M.Silicon{}, M.entry(F.side_of(F.E{})), F.s_low(F.z_h2(z)))), False{},
        not_way(t, l, b, z, 3n, M.Silicon{}, 9n, Game.East{},
          Lu.not_one(B.Way{9n, Game.East{}}, F.near(l, 3n, F.base_e()), F.parts(t, l), F.cells(b, z), B.plain(3n), M.Silicon{}, in_ways(l, 3n, F.base_e(), B.Way{9n, Game.East{}}, Inr{Inr{Inr{Inl{{==}}}}}), no)))

# ---- Ore over a link, and ore into a link from outside ----

def up(+k: F.Tank) -> F.Tank:
  F.Tank{1n+F.k_n(k), F.k_take(k), F.k_turn(k), F.k_seen(k)}

def true_and(b: Bool) -> {b && True{} == b : Bool}:
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def room_is(+n: Nat) -> {Nat.is_lt(Nat.add(n, 0n), 10n) && True{} == Nat.is_lt(n, 10n) : Bool}:
  %Equal.sym(Nat, Nat.add(n, 0n), n, A.add_zero(n)) : {Nat.is_lt(_, 10n) && True{} == Nat.is_lt(n, 10n) : Bool}
  true_and(Nat.is_lt(n, 10n))

def room_yes(+n: Nat, +c: B.Cell, +h: {B.taken(B.guard(Nat.is_lt(Nat.add(n, 0n), 10n) && True{}, c)) == True{} : Bool}) -> {Nat.is_lt(Nat.add(n, 0n), 10n) && True{} == True{} : Bool}:
  yes_room(Nat.is_lt(Nat.add(n, 0n), 10n) && True{}, c, h)

def room_le(+n: Nat, +e: {Nat.is_lt(Nat.add(n, 0n), 10n) && True{} == True{} : Bool}) -> T.Le(1n+n, 10n):
  A.succ_le_of_lt(n, 10n, (%room_is(n) : {_ == True{} : Bool}
    e))

def room_ten(+n: Nat, +c: B.Cell, +h: {B.taken(B.guard(Nat.is_lt(Nat.add(n, 0n), 10n) && True{}, c)) == False{} : Bool}) -> T.Le(10n, n):
  ten(n, (%room_is(n) : {_ == False{} : Bool}
    no_room(Nat.is_lt(Nat.add(n, 0n), 10n) && True{}, c, h)))

def link_door(+t: M.Timing, +l: B.Luck, +o: En.Ore) -> +List<Mo.Door>:
  Li.door(F.parts(t, l), F.link_no(o), F.end_at(o), Game.North{}, o)

def TailIn(+o: En.Ore, +b: F.Beat, +z: F.Z, +todo: +List<Nat>, +v: B.Work) -> Type:
  &g1:B.Sides -> &g2:B.Sides -> (T.Le(1n+F.k_n(F.tail(o, z)), 10n) & {v == F.work_at(b, F.set_tail(o, up(F.tail(o, z)), F.with_flips(g1, g2, z)), todo) : B.Work})

def link_at(o: En.Ore, +t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, +todo: +List<Nat>, +k: B.Tick, +g1: B.Sides, +g2: B.Sides, +d: Mo.Door, i: Mo.In(d, link_door(t, l, o))) ->
    {Mo.takes(F.cells(b, z), En.item(o), d) == True{} : Bool} -> TailIn(o, b, z, todo, Mo.land(d, En.item(o), k, F.work_at(b, F.with_flips(g1, g2, z), todo))):
  match o i:
    case En.Coal{} Inl{q}:
      %q : {Mo.takes(F.cells(b, z), M.Coal{}, _) == True{} : Bool} -> TailIn(En.Coal{}, b, z, todo, Mo.land(_, M.Coal{}, k, F.work_at(b, F.with_flips(g1, g2, z), todo)))
      (+tk => {(g1, (g2, (room_le(F.k_n(F.z_p(z)), room_yes(F.k_n(F.z_p(z)), F.end_cell(En.Coal{}, up(F.z_p(z))), tk)),
        (%Equal.sym(Bool, Nat.is_lt(Nat.add(F.k_n(F.z_p(z)), 0n), 10n) && True{}, True{}, room_yes(F.k_n(F.z_p(z)), F.end_cell(En.Coal{}, up(F.z_p(z))), tk)) : {B.stored(B.guard(_, F.end_cell(En.Coal{}, up(F.z_p(z)))), False{}, Some{4n}, F.work_at(b, F.with_flips(g1, g2, z), todo)) ==
            F.work_at(b, F.set_tail(En.Coal{}, up(F.z_p(z)), F.with_flips(g1, g2, z)), todo) : B.Work}
         {==})))) : TailIn(En.Coal{}, b, z, todo, B.stored(B.guard(Nat.is_lt(Nat.add(F.k_n(F.z_p(z)), 0n), 10n) && True{}, F.end_cell(En.Coal{}, up(F.z_p(z)))), False{}, Some{4n}, F.work_at(b, F.with_flips(g1, g2, z), todo)))})
    case En.Coal{} Inr{q}:
      Empty.absurd({Mo.takes(F.cells(b, z), M.Coal{}, d) == True{} : Bool} -> TailIn(En.Coal{}, b, z, todo, Mo.land(d, M.Coal{}, k, F.work_at(b, F.with_flips(g1, g2, z), todo))), q)
    case En.Sand{} Inl{q}:
      %q : {Mo.takes(F.cells(b, z), M.Sand{}, _) == True{} : Bool} -> TailIn(En.Sand{}, b, z, todo, Mo.land(_, M.Sand{}, k, F.work_at(b, F.with_flips(g1, g2, z), todo)))
      (+tk => {(g1, (g2, (room_le(F.k_n(F.z_q(z)), room_yes(F.k_n(F.z_q(z)), F.end_cell(En.Sand{}, up(F.z_q(z))), tk)),
        (%Equal.sym(Bool, Nat.is_lt(Nat.add(F.k_n(F.z_q(z)), 0n), 10n) && True{}, True{}, room_yes(F.k_n(F.z_q(z)), F.end_cell(En.Sand{}, up(F.z_q(z))), tk)) : {B.stored(B.guard(_, F.end_cell(En.Sand{}, up(F.z_q(z)))), False{}, Some{5n}, F.work_at(b, F.with_flips(g1, g2, z), todo)) ==
            F.work_at(b, F.set_tail(En.Sand{}, up(F.z_q(z)), F.with_flips(g1, g2, z)), todo) : B.Work}
         {==})))) : TailIn(En.Sand{}, b, z, todo, B.stored(B.guard(Nat.is_lt(Nat.add(F.k_n(F.z_q(z)), 0n), 10n) && True{}, F.end_cell(En.Sand{}, up(F.z_q(z)))), False{}, Some{5n}, F.work_at(b, F.with_flips(g1, g2, z), todo)))})
    case En.Sand{} Inr{q}:
      Empty.absurd({Mo.takes(F.cells(b, z), M.Sand{}, d) == True{} : Bool} -> TailIn(En.Sand{}, b, z, todo, Mo.land(d, M.Sand{}, k, F.work_at(b, F.with_flips(g1, g2, z), todo))), q)

def link_put(+o: En.Ore, +t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, +todo: +List<Nat>, +k: B.Tick, +v: B.Work, x: Landed(t, l, b, z, todo, k, En.item(o), link_door(t, l, o), v)) -> TailIn(o, b, z, todo, v):
  (+g1, x1) = x
  (+g2, x2) = x1
  (+d, x3) = x2
  (i, x4) = x3
  (tk, end) = x4
  %Equal.sym(B.Work, v, Mo.land(d, En.item(o), k, F.work_at(b, F.with_flips(g1, g2, z), todo)), end) : TailIn(o, b, z, todo, _)
  link_at(o, t, l, b, z, todo, k, g1, g2, d, i)(tk)

law link_lands:
  for +o: En.Ore
  for +t: M.Timing
  for +l: B.Luck
  for +b: F.Beat
  for +z: F.Z
  for +todo: +List<Nat>
  for +k: B.Tick
  for +v: B.Work
  for x: Mo.Landing(F.parts(t, l), k, En.item(o), link_door(t, l, o), F.work_at(b, z, todo), v)
  TailIn(o, b, z, todo, v)

def link_lands(o, t, l, b, z, todo, k, v, x):
  link_put(o, t, l, b, z, todo, k, v, landed(t, l, b, z, todo, k, En.item(o), link_door(t, l, o), v, x))

def link_full(o: En.Ore, +t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, +h: {Mo.any(link_door(t, l, o), F.cells(b, z), En.item(o)) == False{} : Bool}) -> T.Le(10n, F.k_n(F.tail(o, z))):
  match o:
    case En.Coal{}:
      room_ten(F.k_n(F.z_p(z)), F.end_cell(En.Coal{}, up(F.z_p(z))), or_no_l(B.taken(B.guard(Nat.is_lt(Nat.add(F.k_n(F.z_p(z)), 0n), 10n) && True{}, F.end_cell(En.Coal{}, up(F.z_p(z))))), False{}, h))
    case En.Sand{}:
      room_ten(F.k_n(F.z_q(z)), F.end_cell(En.Sand{}, up(F.z_q(z))), or_no_l(B.taken(B.guard(Nat.is_lt(Nat.add(F.k_n(F.z_q(z)), 0n), 10n) && True{}, F.end_cell(En.Sand{}, up(F.z_q(z))))), False{}, h))

def back_of(o: En.Ore) -> Nat:
  match o:
    case En.Coal{}:
      13n
    case En.Sand{}:
      14n

def in_door(+t: M.Timing, +l: B.Luck, +o: En.Ore) -> +List<Mo.Door>:
  Mo.outs(3n, F.parts(t, l), Some{F.link_no(o)}, B.part_at(F.parts(t, l), Some{F.link_no(o)}), Game.North{}, B.supply(back_of(o)), En.item(o))

def HeadIn(+o: En.Ore, +b: F.Beat, +z: F.Z, +todo: +List<Nat>, +v: B.Work) -> Type:
  &g1:B.Sides -> &g2:B.Sides -> (T.Le(1n+F.k_n(F.head(o, z)), 10n) & {v == F.work_at(b, F.set_head(o, up(F.head(o, z)), F.with_flips(g1, g2, z)), todo) : B.Work})

def in_at(o: En.Ore, +t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, +todo: +List<Nat>, +k: B.Tick, +g1: B.Sides, +g2: B.Sides, +d: Mo.Door, i: Mo.In(d, in_door(t, l, o))) ->
    {Mo.takes(F.cells(b, z), En.item(o), d) == True{} : Bool} -> HeadIn(o, b, z, todo, Mo.land(d, En.item(o), k, F.work_at(b, F.with_flips(g1, g2, z), todo))):
  match o i:
    case En.Coal{} Inl{q}:
      %q : {Mo.takes(F.cells(b, z), M.Coal{}, _) == True{} : Bool} -> HeadIn(En.Coal{}, b, z, todo, Mo.land(_, M.Coal{}, k, F.work_at(b, F.with_flips(g1, g2, z), todo)))
      (+tk => {(g1, (g2, (room_le(F.k_n(F.z_x(z)), room_yes(F.k_n(F.z_x(z)), F.link_cell(En.Coal{}, b, up(F.z_x(z))), tk)),
        (%Equal.sym(Bool, Nat.is_lt(Nat.add(F.k_n(F.z_x(z)), 0n), 10n) && True{}, True{}, room_yes(F.k_n(F.z_x(z)), F.link_cell(En.Coal{}, b, up(F.z_x(z))), tk)) : {B.stored(B.guard(_, F.link_cell(En.Coal{}, b, up(F.z_x(z)))), False{}, Some{11n}, F.work_at(b, F.with_flips(g1, g2, z), todo)) ==
            F.work_at(b, F.set_head(En.Coal{}, up(F.z_x(z)), F.with_flips(g1, g2, z)), todo) : B.Work}
         {==})))) : HeadIn(En.Coal{}, b, z, todo, B.stored(B.guard(Nat.is_lt(Nat.add(F.k_n(F.z_x(z)), 0n), 10n) && True{}, F.link_cell(En.Coal{}, b, up(F.z_x(z)))), False{}, Some{11n}, F.work_at(b, F.with_flips(g1, g2, z), todo)))})
    case En.Coal{} Inr{q}:
      Empty.absurd({Mo.takes(F.cells(b, z), M.Coal{}, d) == True{} : Bool} -> HeadIn(En.Coal{}, b, z, todo, Mo.land(d, M.Coal{}, k, F.work_at(b, F.with_flips(g1, g2, z), todo))), q)
    case En.Sand{} Inl{q}:
      %q : {Mo.takes(F.cells(b, z), M.Sand{}, _) == True{} : Bool} -> HeadIn(En.Sand{}, b, z, todo, Mo.land(_, M.Sand{}, k, F.work_at(b, F.with_flips(g1, g2, z), todo)))
      (+tk => {(g1, (g2, (room_le(F.k_n(F.z_y(z)), room_yes(F.k_n(F.z_y(z)), F.link_cell(En.Sand{}, b, up(F.z_y(z))), tk)),
        (%Equal.sym(Bool, Nat.is_lt(Nat.add(F.k_n(F.z_y(z)), 0n), 10n) && True{}, True{}, room_yes(F.k_n(F.z_y(z)), F.link_cell(En.Sand{}, b, up(F.z_y(z))), tk)) : {B.stored(B.guard(_, F.link_cell(En.Sand{}, b, up(F.z_y(z)))), False{}, Some{12n}, F.work_at(b, F.with_flips(g1, g2, z), todo)) ==
            F.work_at(b, F.set_head(En.Sand{}, up(F.z_y(z)), F.with_flips(g1, g2, z)), todo) : B.Work}
         {==})))) : HeadIn(En.Sand{}, b, z, todo, B.stored(B.guard(Nat.is_lt(Nat.add(F.k_n(F.z_y(z)), 0n), 10n) && True{}, F.link_cell(En.Sand{}, b, up(F.z_y(z)))), False{}, Some{12n}, F.work_at(b, F.with_flips(g1, g2, z), todo)))})
    case En.Sand{} Inr{q}:
      Empty.absurd({Mo.takes(F.cells(b, z), M.Sand{}, d) == True{} : Bool} -> HeadIn(En.Sand{}, b, z, todo, Mo.land(d, M.Sand{}, k, F.work_at(b, F.with_flips(g1, g2, z), todo))), q)

def in_put(+o: En.Ore, +t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, +todo: +List<Nat>, +k: B.Tick, +v: B.Work, x: Landed(t, l, b, z, todo, k, En.item(o), in_door(t, l, o), v)) -> HeadIn(o, b, z, todo, v):
  (+g1, x1) = x
  (+g2, x2) = x1
  (+d, x3) = x2
  (i, x4) = x3
  (tk, end) = x4
  %Equal.sym(B.Work, v, Mo.land(d, En.item(o), k, F.work_at(b, F.with_flips(g1, g2, z), todo)), end) : HeadIn(o, b, z, todo, _)
  in_at(o, t, l, b, z, todo, k, g1, g2, d, i)(tk)

def in_full(o: En.Ore, +t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, +h: {Mo.any(in_door(t, l, o), F.cells(b, z), En.item(o)) == False{} : Bool}) -> T.Le(10n, F.k_n(F.head(o, z))):
  match o:
    case En.Coal{}:
      room_ten(F.k_n(F.z_x(z)), F.link_cell(En.Coal{}, b, up(F.z_x(z))), or_no_l(B.taken(B.guard(Nat.is_lt(Nat.add(F.k_n(F.z_x(z)), 0n), 10n) && True{}, F.link_cell(En.Coal{}, b, up(F.z_x(z))))), False{}, h))
    case En.Sand{}:
      room_ten(F.k_n(F.z_y(z)), F.link_cell(En.Sand{}, b, up(F.z_y(z))), or_no_l(B.taken(B.guard(Nat.is_lt(Nat.add(F.k_n(F.z_y(z)), 0n), 10n) && True{}, F.link_cell(En.Sand{}, b, up(F.z_y(z))))), False{}, h))

# One item offered to a link from outside.
def Offered(+o: En.Ore, +b: F.Beat, +z: F.Z, +todo: +List<Nat>, +got: Maybe<&2, B.Work>) -> Type:
  ({got == None{} : Maybe<&2, B.Work>} & T.Le(10n, F.k_n(F.head(o, z)))) | (&v:B.Work -> ({got == Some{v} : Maybe<&2, B.Work>} & HeadIn(o, b, z, todo, v)))

law offered_is:
  for +o: En.Ore
  for +t: M.Timing
  for +l: B.Luck
  for +b: F.Beat
  for +z: F.Z
  for +todo: +List<Nat>
  for +k: B.Tick
  Offered(o, b, z, todo, B.give(F.parts(t, l), k, Some{F.link_no(o)}, Game.North{}, B.supply(back_of(o)), En.item(o), F.work_at(b, z, todo)))

def offered_go(+o: En.Ore, +t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, +todo: +List<Nat>, +k: B.Tick, +got: Maybe<&2, B.Work>,
  g: Mo.Given(F.parts(t, l), k, En.item(o), in_door(t, l, o), F.work_at(b, z, todo), got)) -> Offered(o, b, z, todo, got):
  match g:
    case Inl{x}:
      (e, no) = x
      Inl{(e, in_full(o, t, l, b, z, no))}
    case Inr{x}:
      (+v, y) = x
      (e, m) = y
      Inr{(v, (e, in_put(o, t, l, b, z, todo, k, v, landed(t, l, b, z, todo, k, En.item(o), in_door(t, l, o), v, m))))}

def offered_is(o, t, l, b, z, todo, k):
  offered_go(o, t, l, b, z, todo, k, B.give(F.parts(t, l), k, Some{F.link_no(o)}, Game.North{}, B.supply(back_of(o)), En.item(o), F.work_at(b, z, todo)),
    Mo.give_is(F.parts(t, l), k, Some{F.link_no(o)}, Game.North{}, B.supply(back_of(o)), En.item(o), F.work_at(b, z, todo), F.valves(t, l, b, z)))

# ---- Silicon off a belt, into the sink ----

def rot_of(h: F.Half) -> Game.Rot:
  match h:
    case F.West{}:
      Game.West{}
    case F.East{}:
      Game.East{}

def sink_of(h: F.Half) -> Nat:
  match h:
    case F.West{}:
      15n
    case F.East{}:
      16n

def belt_site(+t: M.Timing, +l: B.Luck, +h: F.Half, +k: B.Tick) -> Dr.Site:
  Dr.Site{F.parts(t, l), k, F.half_at(h), Some{sink_of(h)}, rot_of(h), M.Silicon{}}

def Sold(+b: F.Beat, +z: F.Z, +todo: +List<Nat>, +v: B.Work) -> Type:
  &g1:B.Sides -> &g2:B.Sides -> {v == F.work_at(b, F.with_sold(1n+F.z_sold(z), F.with_flips(g1, g2, z)), todo) : B.Work}

def sold_at(h: F.Half, +t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, +todo: +List<Nat>, +k: B.Tick, +g1: B.Sides, +g2: B.Sides, +d: Mo.Door, i: Mo.In(d, Dr.doors(belt_site(t, l, h, k)))) ->
    Sold(b, z, todo, Mo.land(d, M.Silicon{}, k, F.work_at(b, F.with_flips(g1, g2, z), todo))):
  match h i:
    case F.West{} Inl{q}:
      %q : Sold(b, z, todo, Mo.land(_, M.Silicon{}, k, F.work_at(b, F.with_flips(g1, g2, z), todo)))
      (g1, (g2, {==}))
    case F.West{} Inr{q}:
      Empty.absurd(Sold(b, z, todo, Mo.land(d, M.Silicon{}, k, F.work_at(b, F.with_flips(g1, g2, z), todo))), q)
    case F.East{} Inl{q}:
      %q : Sold(b, z, todo, Mo.land(_, M.Silicon{}, k, F.work_at(b, F.with_flips(g1, g2, z), todo)))
      (g1, (g2, {==}))
    case F.East{} Inr{q}:
      Empty.absurd(Sold(b, z, todo, Mo.land(d, M.Silicon{}, k, F.work_at(b, F.with_flips(g1, g2, z), todo))), q)

def sold_put(+h: F.Half, +t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, +todo: +List<Nat>, +k: B.Tick, +v: B.Work,
  x: Landed(t, l, b, z, todo, k, M.Silicon{}, Dr.doors(belt_site(t, l, h, k)), v)) -> Sold(b, z, todo, v):
  (+g1, x1) = x
  (+g2, x2) = x1
  (+d, x3) = x2
  (i, x4) = x3
  (tk, end) = x4
  %Equal.sym(B.Work, v, Mo.land(d, M.Silicon{}, k, F.work_at(b, F.with_flips(g1, g2, z), todo)), end) : Sold(b, z, todo, _)
  sold_at(h, t, l, b, z, todo, k, g1, g2, d, i)

law sold_lands:
  for +h: F.Half
  for +t: M.Timing
  for +l: B.Luck
  for +b: F.Beat
  for +z: F.Z
  for +todo: +List<Nat>
  for +k: B.Tick
  for +v: B.Work
  for x: Dr.Passes(belt_site(t, l, h, k), F.work_at(b, z, todo), v)
  Sold(b, z, todo, v)

def sold_lands(h, t, l, b, z, todo, k, v, x):
  sold_put(h, t, l, b, z, todo, k, v, landed(t, l, b, z, todo, k, M.Silicon{}, Dr.doors(belt_site(t, l, h, k)), v, x))

# The sink never refuses.
def never_stuck(h: F.Half, +t: M.Timing, +l: B.Luck, +k: B.Tick, +cells: +List<B.Cell>, +no: {Mo.any(Dr.doors(belt_site(t, l, h, k)), cells, M.Silicon{}) == False{} : Bool}) -> Empty:
  match h:
    case F.West{}:
      A.true_false(no)
    case F.East{}:
      A.true_false(no)
