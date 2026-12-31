import Base
import ./Arith.bend as A
import ./GenAutoSell.bend as Sl
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./GenMoves.bend as Mo
import ./Timing.bend as T

# What was sold stays sold, wherever an item lands.

def put_sold(+i: Nat, +c: G.Cell, +woke: Bool, w: G.Work) -> T.Le(Sl.sold_of(w), Sl.sold_of(G.put(i, c, woke, w))):
  match w:
    case G.Work{cells, done, todo, +sold, wrong, lost}:
      A.le_refl(sold)

def lose_sold(w: G.Work) -> T.Le(Sl.sold_of(w), Sl.sold_of(G.lose(w))):
  match w:
    case G.Work{cells, done, todo, +sold, wrong, lost}:
      A.le_refl(sold)

def stored_sold(got: Maybe<&2, G.Cell>, +woke: Bool, me: Maybe<&2, Nat>, +w: G.Work) -> T.Le(Sl.sold_of(w), Sl.sold_of(G.stored(got, woke, me, w))):
  match got me:
    case None{} me:
      lose_sold(w)
    case Some{c} None{}:
      lose_sold(w)
    case Some{+c} Some{+i}:
      put_sold(i, c, woke, w)

def ship_sold(goal: Bool, w: G.Work) -> T.Le(Sl.sold_of(w), Sl.sold_of(G.ship(goal, w))):
  match goal w:
    case True{} G.Work{cells, done, todo, +sold, wrong, lost}:
      A.le_succ(sold)
    case False{} G.Work{cells, done, todo, +sold, wrong, lost}:
      A.le_refl(sold)

def arrive_sold(part: Maybe<&2, G.Part>, +to: Maybe<&2, Nat>, +cell: Maybe<&2, G.Cell>, +dir: Game.Rot, +f: B.From, +item: Nat, +t: B.Tick, +w: G.Work) -> T.Le(Sl.sold_of(w), Sl.sold_of(Mo.arrive(part, to, cell, dir, f, item, t, w))):
  match part:
    case Some{G.Sink{+goal}}:
      ship_sold(Nat.is_eq(item, goal), w)
    case None{}:
      stored_sold(G.take(None{}, cell, dir, f, item, B.tock_of(t)), G.asleep(cell), to, w)
    case Some{G.Track{+y0, +y1, +y2, +y3, +y4}}:
      stored_sold(G.take(Some{G.Track{y0, y1, y2, y3, y4}}, cell, dir, f, item, B.tock_of(t)), G.asleep(cell), to, w)
    case Some{G.Oven{+y0, +y1l, +y1, +y2, +y3}}:
      stored_sold(G.take(Some{G.Oven{y0, y1l, y1, y2, y3}}, cell, dir, f, item, B.tock_of(t)), G.asleep(cell), to, w)
    case Some{G.Hub{+y0}}:
      stored_sold(G.take(Some{G.Hub{y0}}, cell, dir, f, item, B.tock_of(t)), G.asleep(cell), to, w)
    case Some{G.Cross{+y0}}:
      stored_sold(G.take(Some{G.Cross{y0}}, cell, dir, f, item, B.tock_of(t)), G.asleep(cell), to, w)
    case Some{G.Gate{+y0, +y1, +y2}}:
      stored_sold(G.take(Some{G.Gate{y0, y1, y2}}, cell, dir, f, item, B.tock_of(t)), G.asleep(cell), to, w)
    case Some{G.Span{+y0, +y1, +y2, +y3, +y4}}:
      stored_sold(G.take(Some{G.Span{y0, y1, y2, y3, y4}}, cell, dir, f, item, B.tock_of(t)), G.asleep(cell), to, w)
    case Some{G.Lifter{+y0, +y1k, +y1g, +y1, +y2}}:
      stored_sold(G.take(Some{G.Lifter{y0, y1k, y1g, y1, y2}}, cell, dir, f, item, B.tock_of(t)), G.asleep(cell), to, w)
    case Some{G.Stack{+y0, +y1, +y2}}:
      stored_sold(G.take(Some{G.Stack{y0, y1, y2}}, cell, dir, f, item, B.tock_of(t)), G.asleep(cell), to, w)
    case Some{G.Fixed{}}:
      stored_sold(G.take(Some{G.Fixed{}}, cell, dir, f, item, B.tock_of(t)), G.asleep(cell), to, w)

def land_sold(d: Mo.Door, +item: Nat, +t: B.Tick, +w: G.Work) -> T.Le(Sl.sold_of(w), Sl.sold_of(Mo.land(d, item, t, w))):
  match d:
    case Mo.Door{+to, +dir, +f, +part}:
      arrive_sold(part, to, G.cell_at(G.cells_of(w), to), dir, f, item, t, w)

def pass_with(+had: Nat, +parts: +List<G.Part>, +t: B.Tick, +item: Nat, +es: +List<Mo.Door>, +w: G.Work, +v: G.Work, +ds: +List<G.Cell>, +d: Mo.Door, +h: T.Le(had, Sl.sold_of(w)), +fl: Mo.Flipped(parts, G.cells_of(w), ds), in: Mo.In(d, es),
  +tk: {Mo.takes(G.cells_of(w), item, d) == True{} : Bool}, +eq: {v == Mo.land(d, item, t, Mo.recell(w, ds)) : G.Work}) -> T.Le(had, Sl.sold_of(v)) & Mo.Landing(parts, t, item, es, w, v):
  ((%Equal.sym(G.Work, v, Mo.land(d, item, t, Mo.recell(w, ds)), eq) : T.Le(had, Sl.sold_of(_))
    A.le_trans(had, Sl.sold_of(w), Sl.sold_of(Mo.land(d, item, t, Mo.recell(w, ds))), h,
      (%Sl.sold_same(w, ds) : T.Le(_, Sl.sold_of(Mo.land(d, item, t, Mo.recell(w, ds))))
        land_sold(d, item, t, Mo.recell(w, ds))))), (ds, (d, (fl, (in, (tk, eq))))))

# An item landed: no less was sold.
law pass_sold:
  for +had: Nat
  for +parts: +List<G.Part>
  for +t: B.Tick
  for +item: Nat
  for +es: +List<Mo.Door>
  for +w: G.Work
  for +v: G.Work
  for +h: T.Le(had, Sl.sold_of(w))
  for l: Mo.Landing(parts, t, item, es, w, v)
  T.Le(had, Sl.sold_of(v)) & Mo.Landing(parts, t, item, es, w, v)

def pass_sold(had, parts, t, item, es, w, v, h, l):
  (+ds, l1) = l
  (+d, l2) = l1
  (+fl, l3) = l2
  (in, l4) = l3
  (+tk, eq) = l4
  pass_with(had, parts, t, item, es, w, v, ds, d, h, fl, in, tk, eq)
