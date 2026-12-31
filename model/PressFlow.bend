import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as D
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Law.bend as L
import ./Machine.bend as M
import ./PressClock.bend as C
import ./PressExit.bend as E
import ./PressOne.bend as P
import ./PressOrder.bend as O
import ./PressSeats.bend as U
import ./PressSplit.bend as X
import ./PressSums.bend as S
import ./Timing.bend as T
import ./PressPair.bend as Q
import ./PressRank.bend as Ra
import ./PressTrio.bend as Tr
import ./PressDrain.bend as Dn
import ./PressDrop.bend as Dp

# The turn of the coal belt of the three-press print: its first coal goes through the first sorter to a
# press with room, by turns if both have; what is on the belt afterwards, as a plain function.
# Written by explore/graphite/proof/flow.py and pre.py. ToB: to press A here, ToC: to press B.


def takes_feed(+t: M.Timing, +wa: +List<B.Way>, +wb: +List<B.Way>, +wc: +List<B.Way>, +s: U32, +sf: U32, +f9: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +m2: Nat, +p2: U32, +t2: Nat, +b: Bool, +u: P.Ride, +low4: U32, +n4: Nat, +b2: Bool, +tm: U32, +last: Nat, +ps: +List<B.Partner>, +r: P.Ride, +low7: U32, +n7: Nat, +v: P.Ride, +low8: U32, +n8: Nat, +n9: Nat) -> {G.accepts(3n, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), Some{3n}, G.part_at(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Some{3n}), G.cell_at(Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), Some{3n}), Game.South{}, B.From{7n, True{}, False{}, False{}, False{}, False{}}, 1n) == Tr.room(a0) || Tr.room(a1) : Bool}:
  Tr.side_table(Tr.room(a0), Tr.room(a1), G.accepts(2n, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), Some{4n}, G.part_at(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Some{4n}), G.cell_at(Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), Some{4n}), Game.South{}, B.onward(Some{3n}, B.Sort{}, B.From{7n, True{}, False{}, False{}, False{}, False{}}), 1n), b, Q.oven(1n+a0, m0, p0, t0), Q.oven(1n+a1, m1, p1, t1))

def landed7(f: Dp.Falls, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +m2: Nat, +p2: U32, +t2: Nat, +b: Bool, +u: P.Ride, +low4: U32, +n4: Nat, +b2: Bool, +tm: U32, +last: Nat, +ps: +List<B.Partner>, +r: P.Ride, +low7: U32, +n7: Nat, +v: P.Ride, +low8: U32, +n8: Nat, +n9: Nat, +rest: +List<Nat>, +done: +List<Nat>, +sold: Nat) -> Maybe<&2, G.Work>:
  match f:
    case Dp.ToB{+z}:
      Some{G.Work{Tr.cells3(1n+a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, z, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}}}
    case Dp.ToC{+z}:
      Some{G.Work{Tr.cells3(a0, m0, p0, t0, 1n+a1, m1, p1, t1, a2, m2, p2, t2, z, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}}}
    case Dp.Stays{}:
      None{}

def feed_down(x: Bool, y: Bool, +t: M.Timing, +wa: +List<B.Way>, +wb: +List<B.Way>, +wc: +List<B.Way>, +s: U32, +sf: U32, +f9: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +m2: Nat, +p2: U32, +t2: Nat, b: Bool, +u: P.Ride, +low4: U32, +n4: Nat, +b2: Bool, +tm: U32, +last: Nat, +ps: +List<B.Partner>, +r: P.Ride, +low7: U32, +n7: Nat, +v: P.Ride, +low8: U32, +n8: Nat, +n9: Nat, +tk: B.Tick, +rest: +List<Nat>, +done: +List<Nat>, +sold: Nat, +ex: {Tr.room(a0) == x : Bool}, +ey: {Tr.room(a1) == y : Bool}, +some: {x || y == True{} : Bool}) ->
    {Some{G.hand(2n, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), tk, B.target(Tr.around1(), Dp.pick_of(x, y, b)), G.part_at(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), B.target(Tr.around1(), Dp.pick_of(x, y, b))), G.cell_at(G.cells_of(G.flip(Some{3n}, Dp.pick_of(x, y, b), B.Sides{False{}, False{}, False{}, b}, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}})), B.target(Tr.around1(), Dp.pick_of(x, y, b))), B.heading(Dp.pick_of(x, y, b), Game.South{}), B.onward(Some{3n}, B.Sort{}, B.From{7n, True{}, False{}, False{}, False{}, False{}}), 1n, G.flip(Some{3n}, Dp.pick_of(x, y, b), B.Sides{False{}, False{}, False{}, b}, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}}))} == landed7(Dp.falls(x, y, b), a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, rest, done, sold) : Maybe<&2, G.Work>}:
  match x y b:
    case True{} True{} True{}:
      %Equal.sym(Bool, Tr.room(a1), True{}, ey) : {Some{G.stored(G.guard(_, Q.oven(1n+a1, m1, p1, t1)), False{}, Some{1n}, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, False{}, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}})} == landed7(Dp.ToC{False{}}, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, True{}, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, rest, done, sold) : Maybe<&2, G.Work>}
      {==}
    case True{} True{} False{}:
      %Equal.sym(Bool, Tr.room(a0), True{}, ex) : {Some{G.stored(G.guard(_, Q.oven(1n+a0, m0, p0, t0)), False{}, Some{0n}, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, True{}, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}})} == landed7(Dp.ToB{True{}}, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, False{}, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, rest, done, sold) : Maybe<&2, G.Work>}
      {==}
    case True{} False{} True{}:
      %Equal.sym(Bool, Tr.room(a0), True{}, ex) : {Some{G.stored(G.guard(_, Q.oven(1n+a0, m0, p0, t0)), False{}, Some{0n}, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, True{}, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}})} == landed7(Dp.ToB{True{}}, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, True{}, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, rest, done, sold) : Maybe<&2, G.Work>}
      {==}
    case True{} False{} False{}:
      %Equal.sym(Bool, Tr.room(a0), True{}, ex) : {Some{G.stored(G.guard(_, Q.oven(1n+a0, m0, p0, t0)), False{}, Some{0n}, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, False{}, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}})} == landed7(Dp.ToB{False{}}, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, False{}, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, rest, done, sold) : Maybe<&2, G.Work>}
      {==}
    case False{} True{} True{}:
      %Equal.sym(Bool, Tr.room(a1), True{}, ey) : {Some{G.stored(G.guard(_, Q.oven(1n+a1, m1, p1, t1)), False{}, Some{1n}, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, True{}, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}})} == landed7(Dp.ToC{True{}}, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, True{}, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, rest, done, sold) : Maybe<&2, G.Work>}
      {==}
    case False{} True{} False{}:
      %Equal.sym(Bool, Tr.room(a1), True{}, ey) : {Some{G.stored(G.guard(_, Q.oven(1n+a1, m1, p1, t1)), False{}, Some{1n}, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, False{}, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}})} == landed7(Dp.ToC{False{}}, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, False{}, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, rest, done, sold) : Maybe<&2, G.Work>}
      {==}
    case False{} False{} True{}:
      Empty.absurd({Some{G.hand(2n, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), tk, B.target(Tr.around1(), Dp.pick_of(False{}, False{}, True{})), G.part_at(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), B.target(Tr.around1(), Dp.pick_of(False{}, False{}, True{}))), G.cell_at(G.cells_of(G.flip(Some{3n}, Dp.pick_of(False{}, False{}, True{}), B.Sides{False{}, False{}, False{}, True{}}, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, True{}, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}})), B.target(Tr.around1(), Dp.pick_of(False{}, False{}, True{}))), B.heading(Dp.pick_of(False{}, False{}, True{}), Game.South{}), B.onward(Some{3n}, B.Sort{}, B.From{7n, True{}, False{}, False{}, False{}, False{}}), 1n, G.flip(Some{3n}, Dp.pick_of(False{}, False{}, True{}), B.Sides{False{}, False{}, False{}, True{}}, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, True{}, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}}))} == None{} : Maybe<&2, G.Work>}, M.clash(some))
    case False{} False{} False{}:
      Empty.absurd({Some{G.hand(2n, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), tk, B.target(Tr.around1(), Dp.pick_of(False{}, False{}, False{})), G.part_at(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), B.target(Tr.around1(), Dp.pick_of(False{}, False{}, False{}))), G.cell_at(G.cells_of(G.flip(Some{3n}, Dp.pick_of(False{}, False{}, False{}), B.Sides{False{}, False{}, False{}, False{}}, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, False{}, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}})), B.target(Tr.around1(), Dp.pick_of(False{}, False{}, False{}))), B.heading(Dp.pick_of(False{}, False{}, False{}), Game.South{}), B.onward(Some{3n}, B.Sort{}, B.From{7n, True{}, False{}, False{}, False{}, False{}}), 1n, G.flip(Some{3n}, Dp.pick_of(False{}, False{}, False{}), B.Sides{False{}, False{}, False{}, False{}}, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, False{}, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}}))} == None{} : Maybe<&2, G.Work>}, M.clash(some))

def gives_feed(+x: Bool, +y: Bool, +t: M.Timing, +wa: +List<B.Way>, +wb: +List<B.Way>, +wc: +List<B.Way>, +s: U32, +sf: U32, +f9: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +m2: Nat, +p2: U32, +t2: Nat, +b: Bool, +u: P.Ride, +low4: U32, +n4: Nat, +b2: Bool, +tm: U32, +last: Nat, +ps: +List<B.Partner>, +r: P.Ride, +low7: U32, +n7: Nat, +v: P.Ride, +low8: U32, +n8: Nat, +n9: Nat, +tk: B.Tick, +rest: +List<Nat>, +done: +List<Nat>, +sold: Nat, +ex: {Tr.room(a0) == x : Bool}, +ey: {Tr.room(a1) == y : Bool}, +some: {x || y == True{} : Bool}) ->
    {G.give(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), tk, Some{3n}, Game.South{}, B.From{7n, True{}, False{}, False{}, False{}, False{}}, 1n, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}}) == landed7(Dp.falls(x, y, b), a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, rest, done, sold) : Maybe<&2, G.Work>}:
  %Equal.sym(Bool, G.accepts(3n, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), Some{3n}, G.part_at(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Some{3n}), G.cell_at(Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), Some{3n}), Game.South{}, B.From{7n, True{}, False{}, False{}, False{}, False{}}, 1n), Tr.room(a0) || Tr.room(a1), takes_feed(t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9)) :
    {G.sent(_, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), tk, Some{3n}, Game.South{}, B.From{7n, True{}, False{}, False{}, False{}, False{}}, 1n, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}}) == landed7(Dp.falls(x, y, b), a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, rest, done, sold) : Maybe<&2, G.Work>}
  %Equal.sym(Bool, Tr.room(a0) || Tr.room(a1), True{}, (%Equal.sym(Bool, Tr.room(a0), x, ex) : {_ || Tr.room(a1) == True{} : Bool}; %Equal.sym(Bool, Tr.room(a1), y, ey) : {x || _ == True{} : Bool}; some)) :
    {G.sent(_, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), tk, Some{3n}, Game.South{}, B.From{7n, True{}, False{}, False{}, False{}, False{}}, 1n, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}}) == landed7(Dp.falls(x, y, b), a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, rest, done, sold) : Maybe<&2, G.Work>}
  %Equal.sym(B.Pick, B.split(Game.West{}, G.taken(G.guard(Tr.room(a0), Q.oven(1n+a0, m0, p0, t0))), Game.East{}, G.taken(G.guard(Tr.room(a1), Q.oven(1n+a1, m1, p1, t1))), Game.South{}, b), Dp.pick_of(x, y, b), (%ex : {B.split(Game.West{}, G.taken(G.guard(Tr.room(a0), Q.oven(1n+a0, m0, p0, t0))), Game.East{}, G.taken(G.guard(Tr.room(a1), Q.oven(1n+a1, m1, p1, t1))), Game.South{}, b) == Dp.pick_of(_, y, b) : B.Pick}; %ey : {B.split(Game.West{}, G.taken(G.guard(Tr.room(a0), Q.oven(1n+a0, m0, p0, t0))), Game.East{}, G.taken(G.guard(Tr.room(a1), Q.oven(1n+a1, m1, p1, t1))), Game.South{}, b) == Dp.pick_of(Tr.room(a0), _, b) : B.Pick}; Dp.picked(Tr.room(a0), Tr.room(a1), b, Q.oven(1n+a0, m0, p0, t0), Q.oven(1n+a1, m1, p1, t1)))) :
    {Some{G.hand(2n, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), tk, B.target(Tr.around1(), _), G.part_at(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), B.target(Tr.around1(), _)), G.cell_at(G.cells_of(G.flip(Some{3n}, _, B.Sides{False{}, False{}, False{}, b}, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}})), B.target(Tr.around1(), _)), B.heading(_, Game.South{}), B.onward(Some{3n}, B.Sort{}, B.From{7n, True{}, False{}, False{}, False{}, False{}}), 1n, G.flip(Some{3n}, _, B.Sides{False{}, False{}, False{}, b}, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}}))} == landed7(Dp.falls(x, y, b), a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, rest, done, sold) : Maybe<&2, G.Work>}
  feed_down(x, y, t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, tk, rest, done, sold, ex, ey, some)

# Nobody has room: refused.
def feed_shut(+t: M.Timing, +wa: +List<B.Way>, +wb: +List<B.Way>, +wc: +List<B.Way>, +s: U32, +sf: U32, +f9: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +m2: Nat, +p2: U32, +t2: Nat, +b: Bool, +u: P.Ride, +low4: U32, +n4: Nat, +b2: Bool, +tm: U32, +last: Nat, +ps: +List<B.Partner>, +r: P.Ride, +low7: U32, +n7: Nat, +v: P.Ride, +low8: U32, +n8: Nat, +n9: Nat, +tk: B.Tick, +rest: +List<Nat>, +done: +List<Nat>, +sold: Nat, +ex: {Tr.room(a0) == False{} : Bool}, +ey: {Tr.room(a1) == False{} : Bool}) ->
    {G.give(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), tk, Some{3n}, Game.South{}, B.From{7n, True{}, False{}, False{}, False{}, False{}}, 1n, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}}) == None{} : Maybe<&2, G.Work>}:
  %Equal.sym(Bool, G.accepts(3n, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), Some{3n}, G.part_at(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Some{3n}), G.cell_at(Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), Some{3n}), Game.South{}, B.From{7n, True{}, False{}, False{}, False{}, False{}}, 1n), Tr.room(a0) || Tr.room(a1), takes_feed(t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9)) :
    {G.sent(_, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), tk, Some{3n}, Game.South{}, B.From{7n, True{}, False{}, False{}, False{}, False{}}, 1n, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}}) == None{} : Maybe<&2, G.Work>}
  %Equal.sym(Bool, Tr.room(a0), False{}, ex) : {G.sent(_ || Tr.room(a1), Tr.parts3(t, wa, wb, wc, s, sf, f9, al), tk, Some{3n}, Game.South{}, B.From{7n, True{}, False{}, False{}, False{}, False{}}, 1n, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}}) == None{} : Maybe<&2, G.Work>}
  %Equal.sym(Bool, Tr.room(a1), False{}, ey) : {G.sent(False{} || _, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), tk, Some{3n}, Game.South{}, B.From{7n, True{}, False{}, False{}, False{}, False{}}, 1n, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}}) == None{} : Maybe<&2, G.Work>}
  {==}

# ---- The first coal of the belt ----

# end: whether it is at the end of the belt.
def tries(end: Bool, +x: Bool, +y: Bool, +z: Bool) -> Dp.Falls:
  match end:
    case True{}:
      Dp.falls(x, y, z)
    case False{}:
      Dp.Stays{}

def leaves_if(x: Bool, y: Bool, +t: M.Timing, +wa: +List<B.Way>, +wb: +List<B.Way>, +wc: +List<B.Way>, +s: U32, +sf: U32, +f9: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +m2: Nat, +p2: U32, +t2: Nat, +b: Bool, +u: P.Ride, +low4: U32, +n4: Nat, +b2: Bool, +tm: U32, +last: Nat, +ps: +List<B.Partner>, +r: P.Ride, +low7: U32, +n7: Nat, +v: P.Ride, +low8: U32, +n8: Nat, +n9: Nat, +tk: B.Tick, +rest: +List<Nat>, +done: +List<Nat>, +sold: Nat, +ex: {Tr.room(a0) == x : Bool}, +ey: {Tr.room(a1) == y : Bool}) ->
    {G.give(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), tk, Some{3n}, Game.South{}, B.From{7n, True{}, False{}, False{}, False{}, False{}}, 1n, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}}) == landed7(Dp.falls(x, y, b), a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, rest, done, sold) : Maybe<&2, G.Work>}:
  match x y:
    case True{} True{}:
      gives_feed(True{}, True{}, t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, tk, rest, done, sold, ex, ey, {==})
    case True{} False{}:
      gives_feed(True{}, False{}, t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, tk, rest, done, sold, ex, ey, {==})
    case False{} True{}:
      gives_feed(False{}, True{}, t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, tk, rest, done, sold, ex, ey, {==})
    case False{} False{}:
      feed_shut(t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, tk, rest, done, sold, ex, ey)

def leaves(end: Bool, +t: M.Timing, +wa: +List<B.Way>, +wb: +List<B.Way>, +wc: +List<B.Way>, +s: U32, +sf: U32, +f9: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +m2: Nat, +p2: U32, +t2: Nat, +b: Bool, +u: P.Ride, +low4: U32, +n4: Nat, +b2: Bool, +tm: U32, +last: Nat, +ps: +List<B.Partner>, +r: P.Ride, +low7: U32, +n7: Nat, +v: P.Ride, +low8: U32, +n8: Nat, +n9: Nat, +tk: B.Tick, +rest: +List<Nat>, +done: +List<Nat>, +sold: Nat) -> {G.exits(end, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), tk, B.Lane{7n, Some{3n}, Game.South{}}, 1n, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}}) == landed7(tries(end, Tr.room(a0), Tr.room(a1), b), a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, rest, done, sold) : Maybe<&2, G.Work>}:
  match end:
    case True{}:
      leaves_if(Tr.room(a0), Tr.room(a1), t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, tk, rest, done, sold, {==}, {==})
    case False{}:
      {==}

# ---- The turn ----

# The coal of A and B, the bit, and what the belt holds.
type Fl is Data:
  Fl{a0: Nat, a1: Nat, b: Bool, r: P.Ride, low: U32}

def flow1(f: Dp.Falls, +y: U32, +low: U32, +a0: Nat, +a1: Nat, +b: Bool) -> Fl:
  match f:
    case Dp.ToB{+z}:
      Fl{1n+a0, a1, z, P.R0{}, low}
    case Dp.ToC{+z}:
      Fl{a0, 1n+a1, z, P.R0{}, low}
    case Dp.Stays{}:
      Fl{a0, a1, b, P.R1{y}, y}

def flow2(f: Dp.Falls, +y: U32, +q: U32, +sf: U32, +low: U32, +a0: Nat, +a1: Nat, +b: Bool) -> Fl:
  match f:
    case Dp.ToB{+z}:
      flow1(tries(U32.is_le(M.one(), M.lead(q, sf, M.one())), Tr.room(1n+a0), Tr.room(a1), z), M.lead(q, sf, M.one()), low, 1n+a0, a1, z)
    case Dp.ToC{+z}:
      flow1(tries(U32.is_le(M.one(), M.lead(q, sf, M.one())), Tr.room(a0), Tr.room(1n+a1), z), M.lead(q, sf, M.one()), low, a0, 1n+a1, z)
    case Dp.Stays{}:
      Fl{a0, a1, b, P.R2{y, M.follow(q, y, sf, M.one())}, M.lower(y, M.follow(q, y, sf, M.one()))}

def flow3(f: Dp.Falls, +y: U32, +q: U32, +q3: U32, +sf: U32, +low: U32, +a0: Nat, +a1: Nat, +b: Bool) -> Fl:
  match f:
    case Dp.ToB{+z}:
      flow2(tries(U32.is_le(M.one(), M.lead(q, sf, M.one())), Tr.room(1n+a0), Tr.room(a1), z), M.lead(q, sf, M.one()), q3, sf, low, 1n+a0, a1, z)
    case Dp.ToC{+z}:
      flow2(tries(U32.is_le(M.one(), M.lead(q, sf, M.one())), Tr.room(a0), Tr.room(1n+a1), z), M.lead(q, sf, M.one()), q3, sf, low, a0, 1n+a1, z)
    case Dp.Stays{}:
      Fl{a0, a1, b, P.R3{y, M.follow(q, y, sf, M.one()), M.follow(q3, M.follow(q, y, sf, M.one()), sf, M.one())},
        M.lower(M.lower(y, M.follow(q, y, sf, M.one())), M.follow(q3, M.follow(q, y, sf, M.one()), sf, M.one()))}

def flow(r: P.Ride, +sf: U32, +low: U32, +a0: Nat, +a1: Nat, +b: Bool) -> Fl:
  match r:
    case P.R0{}:
      Fl{a0, a1, b, P.R0{}, low}
    case P.R1{+x}:
      flow1(tries(U32.is_le(M.one(), M.lead(x, sf, M.one())), Tr.room(a0), Tr.room(a1), b), M.lead(x, sf, M.one()), low, a0, a1, b)
    case P.R2{+x, +q}:
      flow2(tries(U32.is_le(M.one(), M.lead(x, sf, M.one())), Tr.room(a0), Tr.room(a1), b), M.lead(x, sf, M.one()), q, sf, low, a0, a1, b)
    case P.R3{+x, +q, +q3}:
      flow3(tries(U32.is_le(M.one(), M.lead(x, sf, M.one())), Tr.room(a0), Tr.room(a1), b), M.lead(x, sf, M.one()), q, q3, sf, low, a0, a1, b)

def put7(f: Fl, +m0: Nat, +p0: U32, +t0: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +m2: Nat, +p2: U32, +t2: Nat, +u: P.Ride, +low4: U32, +n4: Nat, +b2: Bool, +tm: U32, +last: Nat, +ps: +List<B.Partner>, +v: P.Ride, +low8: U32, +n8: Nat, +n9: Nat, +rest: +List<Nat>, +done: +List<Nat>, +sold: Nat) -> G.Work:
  match f:
    case Fl{+a0, +a1, +b, +r, +low}:
      G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low, 0n, v, low8, n8, n9), 7n <> done, rest, sold, False{}, False{}}

def one7(f: Dp.Falls, +t: M.Timing, +wa: +List<B.Way>, +wb: +List<B.Way>, +wc: +List<B.Way>, +s: U32, +sf: U32, +f9: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +m2: Nat, +p2: U32, +t2: Nat, +b: Bool, +u: P.Ride, +low4: U32, +n4: Nat, +b2: Bool, +tm: U32, +last: Nat, +ps: +List<B.Partner>, +r: P.Ride, +low7: U32, +n7: Nat, +v: P.Ride, +low8: U32, +n8: Nat, +n9: Nat, +tk: B.Tick, +rest: +List<Nat>, +done: +List<Nat>, +sold: Nat, +y: U32) ->
    {G.settle(7n, G.one.go(landed7(f, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, rest, done, sold), 1n, y, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}})) == put7(flow1(f, y, low7, a0, a1, b), m0, p0, t0, m1, p1, t1, a2, m2, p2, t2, u, low4, n4, b2, tm, last, ps, v, low8, n8, n9, rest, done, sold) : G.Work}:
  match f:
    case Dp.ToB{+z}:
      {==}
    case Dp.ToC{+z}:
      {==}
    case Dp.Stays{}:
      {==}

def two7(f: Dp.Falls, +t: M.Timing, +wa: +List<B.Way>, +wb: +List<B.Way>, +wc: +List<B.Way>, +s: U32, +sf: U32, +f9: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +m2: Nat, +p2: U32, +t2: Nat, +b: Bool, +u: P.Ride, +low4: U32, +n4: Nat, +b2: Bool, +tm: U32, +last: Nat, +ps: +List<B.Partner>, +r: P.Ride, +low7: U32, +n7: Nat, +v: P.Ride, +low8: U32, +n8: Nat, +n9: Nat, +tk: B.Tick, +rest: +List<Nat>, +done: +List<Nat>, +sold: Nat, +y: U32, +q: U32) ->
    {G.settle(7n, G.two.go(landed7(f, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, rest, done, sold), 1n, y, 1n, q, sf, M.one(), Tr.parts3(t, wa, wb, wc, s, sf, f9, al), tk, B.Lane{7n, Some{3n}, Game.South{}}, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}})) == put7(flow2(f, y, q, sf, low7, a0, a1, b), m0, p0, t0, m1, p1, t1, a2, m2, p2, t2, u, low4, n4, b2, tm, last, ps, v, low8, n8, n9, rest, done, sold) : G.Work}:
  match f:
    case Dp.ToB{+z}:
      %Equal.sym(Maybe<&2, G.Work>, G.exits(U32.is_le(M.one(), M.lead(q, sf, M.one())), Tr.parts3(t, wa, wb, wc, s, sf, f9, al), tk, B.Lane{7n, Some{3n}, Game.South{}}, 1n, G.Work{Tr.cells3(1n+a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, z, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}}), landed7(tries(U32.is_le(M.one(), M.lead(q, sf, M.one())), Tr.room(1n+a0), Tr.room(a1), z), 1n+a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, z, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, rest, done, sold), leaves(U32.is_le(M.one(), M.lead(q, sf, M.one())), t, wa, wb, wc, s, sf, f9, al, 1n+a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, z, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, tk, rest, done, sold)) :
        {G.settle(7n, G.one.go(_, 1n, M.lead(q, sf, M.one()), G.Work{Tr.cells3(1n+a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, z, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}})) == put7(flow1(tries(U32.is_le(M.one(), M.lead(q, sf, M.one())), Tr.room(1n+a0), Tr.room(a1), z), M.lead(q, sf, M.one()), low7, 1n+a0, a1, z), m0, p0, t0, m1, p1, t1, a2, m2, p2, t2, u, low4, n4, b2, tm, last, ps, v, low8, n8, n9, rest, done, sold) : G.Work}
      one7(tries(U32.is_le(M.one(), M.lead(q, sf, M.one())), Tr.room(1n+a0), Tr.room(a1), z), t, wa, wb, wc, s, sf, f9, al, 1n+a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, z, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, tk, rest, done, sold, M.lead(q, sf, M.one()))
    case Dp.ToC{+z}:
      %Equal.sym(Maybe<&2, G.Work>, G.exits(U32.is_le(M.one(), M.lead(q, sf, M.one())), Tr.parts3(t, wa, wb, wc, s, sf, f9, al), tk, B.Lane{7n, Some{3n}, Game.South{}}, 1n, G.Work{Tr.cells3(a0, m0, p0, t0, 1n+a1, m1, p1, t1, a2, m2, p2, t2, z, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}}), landed7(tries(U32.is_le(M.one(), M.lead(q, sf, M.one())), Tr.room(a0), Tr.room(1n+a1), z), a0, m0, p0, t0, 1n+a1, m1, p1, t1, a2, m2, p2, t2, z, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, rest, done, sold), leaves(U32.is_le(M.one(), M.lead(q, sf, M.one())), t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, 1n+a1, m1, p1, t1, a2, m2, p2, t2, z, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, tk, rest, done, sold)) :
        {G.settle(7n, G.one.go(_, 1n, M.lead(q, sf, M.one()), G.Work{Tr.cells3(a0, m0, p0, t0, 1n+a1, m1, p1, t1, a2, m2, p2, t2, z, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}})) == put7(flow1(tries(U32.is_le(M.one(), M.lead(q, sf, M.one())), Tr.room(a0), Tr.room(1n+a1), z), M.lead(q, sf, M.one()), low7, a0, 1n+a1, z), m0, p0, t0, m1, p1, t1, a2, m2, p2, t2, u, low4, n4, b2, tm, last, ps, v, low8, n8, n9, rest, done, sold) : G.Work}
      one7(tries(U32.is_le(M.one(), M.lead(q, sf, M.one())), Tr.room(a0), Tr.room(1n+a1), z), t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, 1n+a1, m1, p1, t1, a2, m2, p2, t2, z, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, tk, rest, done, sold, M.lead(q, sf, M.one()))
    case Dp.Stays{}:
      {==}

def three7(f: Dp.Falls, +t: M.Timing, +wa: +List<B.Way>, +wb: +List<B.Way>, +wc: +List<B.Way>, +s: U32, +sf: U32, +f9: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +m2: Nat, +p2: U32, +t2: Nat, +b: Bool, +u: P.Ride, +low4: U32, +n4: Nat, +b2: Bool, +tm: U32, +last: Nat, +ps: +List<B.Partner>, +r: P.Ride, +low7: U32, +n7: Nat, +v: P.Ride, +low8: U32, +n8: Nat, +n9: Nat, +tk: B.Tick, +rest: +List<Nat>, +done: +List<Nat>, +sold: Nat, +y: U32, +q: U32, +q3: U32) ->
    {G.settle(7n, G.three.go(landed7(f, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, rest, done, sold), 1n, y, 1n, q, 1n, q3, sf, M.one(), Tr.parts3(t, wa, wb, wc, s, sf, f9, al), tk, B.Lane{7n, Some{3n}, Game.South{}}, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}})) == put7(flow3(f, y, q, q3, sf, low7, a0, a1, b), m0, p0, t0, m1, p1, t1, a2, m2, p2, t2, u, low4, n4, b2, tm, last, ps, v, low8, n8, n9, rest, done, sold) : G.Work}:
  match f:
    case Dp.ToB{+z}:
      %Equal.sym(Maybe<&2, G.Work>, G.exits(U32.is_le(M.one(), M.lead(q, sf, M.one())), Tr.parts3(t, wa, wb, wc, s, sf, f9, al), tk, B.Lane{7n, Some{3n}, Game.South{}}, 1n, G.Work{Tr.cells3(1n+a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, z, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}}), landed7(tries(U32.is_le(M.one(), M.lead(q, sf, M.one())), Tr.room(1n+a0), Tr.room(a1), z), 1n+a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, z, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, rest, done, sold), leaves(U32.is_le(M.one(), M.lead(q, sf, M.one())), t, wa, wb, wc, s, sf, f9, al, 1n+a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, z, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, tk, rest, done, sold)) :
        {G.settle(7n, G.two.go(_, 1n, M.lead(q, sf, M.one()), 1n, q3, sf, M.one(), Tr.parts3(t, wa, wb, wc, s, sf, f9, al), tk, B.Lane{7n, Some{3n}, Game.South{}}, G.Work{Tr.cells3(1n+a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, z, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}})) == put7(flow2(tries(U32.is_le(M.one(), M.lead(q, sf, M.one())), Tr.room(1n+a0), Tr.room(a1), z), M.lead(q, sf, M.one()), q3, sf, low7, 1n+a0, a1, z), m0, p0, t0, m1, p1, t1, a2, m2, p2, t2, u, low4, n4, b2, tm, last, ps, v, low8, n8, n9, rest, done, sold) : G.Work}
      two7(tries(U32.is_le(M.one(), M.lead(q, sf, M.one())), Tr.room(1n+a0), Tr.room(a1), z), t, wa, wb, wc, s, sf, f9, al, 1n+a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, z, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, tk, rest, done, sold, M.lead(q, sf, M.one()), q3)
    case Dp.ToC{+z}:
      %Equal.sym(Maybe<&2, G.Work>, G.exits(U32.is_le(M.one(), M.lead(q, sf, M.one())), Tr.parts3(t, wa, wb, wc, s, sf, f9, al), tk, B.Lane{7n, Some{3n}, Game.South{}}, 1n, G.Work{Tr.cells3(a0, m0, p0, t0, 1n+a1, m1, p1, t1, a2, m2, p2, t2, z, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}}), landed7(tries(U32.is_le(M.one(), M.lead(q, sf, M.one())), Tr.room(a0), Tr.room(1n+a1), z), a0, m0, p0, t0, 1n+a1, m1, p1, t1, a2, m2, p2, t2, z, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, rest, done, sold), leaves(U32.is_le(M.one(), M.lead(q, sf, M.one())), t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, 1n+a1, m1, p1, t1, a2, m2, p2, t2, z, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, tk, rest, done, sold)) :
        {G.settle(7n, G.two.go(_, 1n, M.lead(q, sf, M.one()), 1n, q3, sf, M.one(), Tr.parts3(t, wa, wb, wc, s, sf, f9, al), tk, B.Lane{7n, Some{3n}, Game.South{}}, G.Work{Tr.cells3(a0, m0, p0, t0, 1n+a1, m1, p1, t1, a2, m2, p2, t2, z, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}})) == put7(flow2(tries(U32.is_le(M.one(), M.lead(q, sf, M.one())), Tr.room(a0), Tr.room(1n+a1), z), M.lead(q, sf, M.one()), q3, sf, low7, a0, 1n+a1, z), m0, p0, t0, m1, p1, t1, a2, m2, p2, t2, u, low4, n4, b2, tm, last, ps, v, low8, n8, n9, rest, done, sold) : G.Work}
      two7(tries(U32.is_le(M.one(), M.lead(q, sf, M.one())), Tr.room(a0), Tr.room(1n+a1), z), t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, 1n+a1, m1, p1, t1, a2, m2, p2, t2, z, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, tk, rest, done, sold, M.lead(q, sf, M.one()), q3)
    case Dp.Stays{}:
      {==}

def after7(r: P.Ride, +sf: U32, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +m2: Nat, +p2: U32, +t2: Nat, +b: Bool, +u: P.Ride, +low4: U32, +n4: Nat, +b2: Bool, +tm: U32, +last: Nat, +ps: +List<B.Partner>, +low7: U32, +n7: Nat, +v: P.Ride, +low8: U32, +n8: Nat, +n9: Nat, +rest: +List<Nat>, +done: +List<Nat>, +sold: Nat) -> G.Work:
  match r:
    case P.R0{}:
      G.requeue(Nat.is_eq(Dn.dozed(n7), 60n), G.Belt{G.Empty{}, M.one(), Dn.dozed(n7)}, 7n, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, P.R0{}, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}})
    case P.R1{+x}:
      put7(flow(P.R1{x}, sf, low7, a0, a1, b), m0, p0, t0, m1, p1, t1, a2, m2, p2, t2, u, low4, n4, b2, tm, last, ps, v, low8, n8, n9, rest, done, sold)
    case P.R2{+x, +q}:
      put7(flow(P.R2{x, q}, sf, low7, a0, a1, b), m0, p0, t0, m1, p1, t1, a2, m2, p2, t2, u, low4, n4, b2, tm, last, ps, v, low8, n8, n9, rest, done, sold)
    case P.R3{+x, +q, +q3}:
      put7(flow(P.R3{x, q, q3}, sf, low7, a0, a1, b), m0, p0, t0, m1, p1, t1, a2, m2, p2, t2, u, low4, n4, b2, tm, last, ps, v, low8, n8, n9, rest, done, sold)

def turn7(r: P.Ride, +t: M.Timing, +wa: +List<B.Way>, +wb: +List<B.Way>, +wc: +List<B.Way>, +s: U32, +sf: U32, +f9: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +m2: Nat, +p2: U32, +t2: Nat, +b: Bool, +u: P.Ride, +low4: U32, +n4: Nat, +b2: Bool, +tm: U32, +last: Nat, +ps: +List<B.Partner>, +low7: U32, +n7: Nat, +v: P.Ride, +low8: U32, +n8: Nat, +n9: Nat, +tk: B.Tick, +rest: +List<Nat>, +done: +List<Nat>, +sold: Nat) ->
    {G.visit(Some{Q.belt(1n, r, low7, n7)}, Some{G.Track{sf, False{}, Game.South{}, Some{3n}, False{}}}, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), tk, 7n, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}}) == after7(r, sf, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, low7, n7, v, low8, n8, n9, rest, done, sold) : G.Work}:
  match r:
    case P.R0{}:
      {==}
    case P.R1{+x}:
      %Equal.sym(Maybe<&2, G.Work>, G.exits(U32.is_le(M.one(), M.lead(x, sf, M.one())), Tr.parts3(t, wa, wb, wc, s, sf, f9, al), tk, B.Lane{7n, Some{3n}, Game.South{}}, 1n, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, P.R1{x}, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}}), landed7(tries(U32.is_le(M.one(), M.lead(x, sf, M.one())), Tr.room(a0), Tr.room(a1), b), a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, P.R1{x}, low7, n7, v, low8, n8, n9, rest, done, sold), leaves(U32.is_le(M.one(), M.lead(x, sf, M.one())), t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, P.R1{x}, low7, n7, v, low8, n8, n9, tk, rest, done, sold)) :
        {G.settle(7n, G.one.go(_, 1n, M.lead(x, sf, M.one()), G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, P.R1{x}, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}})) == put7(flow(P.R1{x}, sf, low7, a0, a1, b), m0, p0, t0, m1, p1, t1, a2, m2, p2, t2, u, low4, n4, b2, tm, last, ps, v, low8, n8, n9, rest, done, sold) : G.Work}
      one7(tries(U32.is_le(M.one(), M.lead(x, sf, M.one())), Tr.room(a0), Tr.room(a1), b), t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, P.R1{x}, low7, n7, v, low8, n8, n9, tk, rest, done, sold, M.lead(x, sf, M.one()))
    case P.R2{+x, +q}:
      %Equal.sym(Maybe<&2, G.Work>, G.exits(U32.is_le(M.one(), M.lead(x, sf, M.one())), Tr.parts3(t, wa, wb, wc, s, sf, f9, al), tk, B.Lane{7n, Some{3n}, Game.South{}}, 1n, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, P.R2{x, q}, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}}), landed7(tries(U32.is_le(M.one(), M.lead(x, sf, M.one())), Tr.room(a0), Tr.room(a1), b), a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, P.R2{x, q}, low7, n7, v, low8, n8, n9, rest, done, sold), leaves(U32.is_le(M.one(), M.lead(x, sf, M.one())), t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, P.R2{x, q}, low7, n7, v, low8, n8, n9, tk, rest, done, sold)) :
        {G.settle(7n, G.two.go(_, 1n, M.lead(x, sf, M.one()), 1n, q, sf, M.one(), Tr.parts3(t, wa, wb, wc, s, sf, f9, al), tk, B.Lane{7n, Some{3n}, Game.South{}}, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, P.R2{x, q}, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}})) == put7(flow(P.R2{x, q}, sf, low7, a0, a1, b), m0, p0, t0, m1, p1, t1, a2, m2, p2, t2, u, low4, n4, b2, tm, last, ps, v, low8, n8, n9, rest, done, sold) : G.Work}
      two7(tries(U32.is_le(M.one(), M.lead(x, sf, M.one())), Tr.room(a0), Tr.room(a1), b), t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, P.R2{x, q}, low7, n7, v, low8, n8, n9, tk, rest, done, sold, M.lead(x, sf, M.one()), q)
    case P.R3{+x, +q, +q3}:
      %Equal.sym(Maybe<&2, G.Work>, G.exits(U32.is_le(M.one(), M.lead(x, sf, M.one())), Tr.parts3(t, wa, wb, wc, s, sf, f9, al), tk, B.Lane{7n, Some{3n}, Game.South{}}, 1n, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, P.R3{x, q, q3}, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}}), landed7(tries(U32.is_le(M.one(), M.lead(x, sf, M.one())), Tr.room(a0), Tr.room(a1), b), a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, P.R3{x, q, q3}, low7, n7, v, low8, n8, n9, rest, done, sold), leaves(U32.is_le(M.one(), M.lead(x, sf, M.one())), t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, P.R3{x, q, q3}, low7, n7, v, low8, n8, n9, tk, rest, done, sold)) :
        {G.settle(7n, G.three.go(_, 1n, M.lead(x, sf, M.one()), 1n, q, 1n, q3, sf, M.one(), Tr.parts3(t, wa, wb, wc, s, sf, f9, al), tk, B.Lane{7n, Some{3n}, Game.South{}}, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, P.R3{x, q, q3}, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}})) == put7(flow(P.R3{x, q, q3}, sf, low7, a0, a1, b), m0, p0, t0, m1, p1, t1, a2, m2, p2, t2, u, low4, n4, b2, tm, last, ps, v, low8, n8, n9, rest, done, sold) : G.Work}
      three7(tries(U32.is_le(M.one(), M.lead(x, sf, M.one())), Tr.room(a0), Tr.room(a1), b), t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, P.R3{x, q, q3}, low7, n7, v, low8, n8, n9, tk, rest, done, sold, M.lead(x, sf, M.one()), q, q3)
