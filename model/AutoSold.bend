import Base
import ./Arith.bend as A
import ./AutoSell.bend as Sl
import ./Blocks.bend as B
import ./Drift.bend as Dr
import ./Game.bend as Game
import ./Machine.bend as M
import ./Moves.bend as Mo
import ./Timing.bend as T

# What was sold stays sold, wherever an item lands.

def put_sold(+i: Nat, +c: B.Cell, +woke: Bool, w: B.Work) -> T.Le(Sl.sold_of(w), Sl.sold_of(B.put(i, c, woke, w))):
  match w:
    case B.Work{cells, done, todo, +sold, wrong, lost}:
      A.le_refl(sold)

def lose_sold(w: B.Work) -> T.Le(Sl.sold_of(w), Sl.sold_of(B.lose(w))):
  match w:
    case B.Work{cells, done, todo, +sold, wrong, lost}:
      A.le_refl(sold)

def stored_sold(got: Maybe<&2, B.Cell>, +woke: Bool, me: Maybe<&2, Nat>, +w: B.Work) -> T.Le(Sl.sold_of(w), Sl.sold_of(B.stored(got, woke, me, w))):
  match got me:
    case None{} me:
      lose_sold(w)
    case Some{c} None{}:
      lose_sold(w)
    case Some{+c} Some{+i}:
      put_sold(i, c, woke, w)

def ship_sold(item: M.Item, w: B.Work) -> T.Le(Sl.sold_of(w), Sl.sold_of(B.ship(item, w))):
  match item w:
    case M.Silicon{} B.Work{cells, done, todo, +sold, wrong, lost}:
      A.le_succ(sold)
    case M.Coal{} B.Work{cells, done, todo, +sold, wrong, lost}:
      A.le_refl(sold)
    case M.Sand{} B.Work{cells, done, todo, +sold, wrong, lost}:
      A.le_refl(sold)

def arrive_sold(part: Maybe<&2, B.Part>, +to: Maybe<&2, Nat>, +cell: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, +item: M.Item, +t: B.Tick, +w: B.Work) -> T.Le(Sl.sold_of(w), Sl.sold_of(Mo.arrive(part, to, cell, dir, f, item, t, w))):
  match part:
    case Some{B.Sink{}}:
      ship_sold(item, w)
    case None{}:
      stored_sold(B.take(None{}, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), to, w)
    case Some{B.Track{+y0, +y1, +y2, +y3, +y4}}:
      stored_sold(B.take(Some{B.Track{y0, y1, y2, y3, y4}}, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), to, w)
    case Some{B.Oven{+y0, +y1, +y2, +y3}}:
      stored_sold(B.take(Some{B.Oven{y0, y1, y2, y3}}, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), to, w)
    case Some{B.Hub{+y0}}:
      stored_sold(B.take(Some{B.Hub{y0}}, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), to, w)
    case Some{B.Cross{+y0}}:
      stored_sold(B.take(Some{B.Cross{y0}}, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), to, w)
    case Some{B.Gate{+y0, +y1, +y2}}:
      stored_sold(B.take(Some{B.Gate{y0, y1, y2}}, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), to, w)
    case Some{B.Span{+y0, +y1, +y2, +y3, +y4}}:
      stored_sold(B.take(Some{B.Span{y0, y1, y2, y3, y4}}, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), to, w)
    case Some{B.Lifter{+y0, +y1, +y2}}:
      stored_sold(B.take(Some{B.Lifter{y0, y1, y2}}, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), to, w)
    case Some{B.Stack{+y0, +y1, +y2}}:
      stored_sold(B.take(Some{B.Stack{y0, y1, y2}}, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), to, w)
    case Some{B.Fixed{}}:
      stored_sold(B.take(Some{B.Fixed{}}, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), to, w)

def land_sold(d: Mo.Door, +item: M.Item, +t: B.Tick, +w: B.Work) -> T.Le(Sl.sold_of(w), Sl.sold_of(Mo.land(d, item, t, w))):
  match d:
    case Mo.Door{+to, +dir, +f, +part}:
      arrive_sold(part, to, B.cell_at(B.cells_of(w), to), dir, f, item, t, w)

def pass_with(+had: Nat, +parts: +List<B.Part>, +t: B.Tick, +item: M.Item, +es: +List<Mo.Door>, +w: B.Work, +v: B.Work, +ds: +List<B.Cell>, +d: Mo.Door, +h: T.Le(had, Sl.sold_of(w)), +fl: Mo.Flipped(parts, B.cells_of(w), ds), in: Mo.In(d, es),
  +tk: {Mo.takes(B.cells_of(w), item, d) == True{} : Bool}, +eq: {v == Mo.land(d, item, t, Mo.recell(w, ds)) : B.Work}) -> T.Le(had, Sl.sold_of(v)) & Mo.Landing(parts, t, item, es, w, v):
  ((%Equal.sym(B.Work, v, Mo.land(d, item, t, Mo.recell(w, ds)), eq) : T.Le(had, Sl.sold_of(_))
    A.le_trans(had, Sl.sold_of(w), Sl.sold_of(Mo.land(d, item, t, Mo.recell(w, ds))), h,
      (%Sl.sold_same(w, ds) : T.Le(_, Sl.sold_of(Mo.land(d, item, t, Mo.recell(w, ds))))
        land_sold(d, item, t, Mo.recell(w, ds))))), (ds, (d, (fl, (in, (tk, eq))))))

# An item landed: no less was sold.
law pass_sold:
  for +had: Nat
  for +parts: +List<B.Part>
  for +t: B.Tick
  for +item: M.Item
  for +es: +List<Mo.Door>
  for +w: B.Work
  for +v: B.Work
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
