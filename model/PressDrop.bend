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

# What the unloader's hand-over through the second sorter comes to, and straight into an
# empty press. Written by explore/graphite/proof/pre.py from drop.src.

# Where a coal from the unloader goes, and the sorter's bit after it.
type Falls is Data:
  ToB{z: Bool}
  ToC{z: Bool}
  Stays{}

def falls(x: Bool, y: Bool, z: Bool) -> Falls:
  match x y z:
    case True{} True{} False{}:
      ToB{True{}}
    case True{} True{} True{}:
      ToC{False{}}
    case True{} False{} z:
      ToB{z}
    case False{} True{} z:
      ToC{z}
    case False{} False{} z:
      Stays{}

def pick_of(x: Bool, y: Bool, z: Bool) -> B.Pick:
  match x y z:
    case True{} True{} False{}:
      B.Go{Game.West{}, Some{Game.South{}}}
    case True{} True{} True{}:
      B.Go{Game.East{}, Some{Game.South{}}}
    case True{} False{} z:
      B.Go{Game.West{}, None{}}
    case False{} True{} z:
      B.Go{Game.East{}, None{}}
    case False{} False{} z:
      B.Stay{}

def picked(x: Bool, y: Bool, z: Bool, +h: G.Cell, +k: G.Cell) -> {B.split(Game.West{}, G.taken(G.guard(x, h)), Game.East{}, G.taken(G.guard(y, k)), Game.South{}, z) == pick_of(x, y, z) : B.Pick}:
  match x y z:
    case True{} True{} True{}:
      {==}
    case True{} True{} False{}:
      {==}
    case True{} False{} True{}:
      {==}
    case True{} False{} False{}:
      {==}
    case False{} True{} True{}:
      {==}
    case False{} True{} False{}:
      {==}
    case False{} False{} True{}:
      {==}
    case False{} False{} False{}:
      {==}


def landed(f: Falls, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +m2: Nat, +p2: U32, +t2: Nat, +b: Bool, +u: P.Ride, +low4: U32, +n4: Nat, +b2: Bool, +tm: U32, +last: Nat, +ps: +List<B.Partner>, +r: P.Ride, +low7: U32, +n7: Nat, +v: P.Ride, +low8: U32, +n8: Nat, +n9: Nat, +rest: +List<Nat>, +done: +List<Nat>, +sold: Nat) -> Maybe<&2, G.Work>:
  match f:
    case ToB{+z}:
      Some{G.Work{Tr.cells3(a0, m0, p0, t0, 1n+a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, z, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}}}
    case ToC{+z}:
      Some{G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, 1n+a2, m2, p2, t2, b, u, low4, n4, z, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}}}
    case Stays{}:
      None{}

def coal_down(x: Bool, y: Bool, +t: M.Timing, +wa: +List<B.Way>, +wb: +List<B.Way>, +wc: +List<B.Way>, +s: U32, +sf: U32, +f9: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +m2: Nat, +p2: U32, +t2: Nat, +b: Bool, +u: P.Ride, +low4: U32, +n4: Nat, b2: Bool, +tm: U32, +last: Nat, +ps: +List<B.Partner>, +r: P.Ride, +low7: U32, +n7: Nat, +v: P.Ride, +low8: U32, +n8: Nat, +n9: Nat, +tk: B.Tick, +rest: +List<Nat>, +done: +List<Nat>, +sold: Nat, +ex: {Tr.room(a1) == x : Bool}, +ey: {Tr.room(a2) == y : Bool}, +some: {x || y == True{} : Bool}) ->
    {Some{G.hand(2n, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), tk, B.target(Tr.around2(), pick_of(x, y, b2)), G.part_at(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), B.target(Tr.around2(), pick_of(x, y, b2))), G.cell_at(G.cells_of(G.flip(Some{5n}, pick_of(x, y, b2), B.Sides{False{}, False{}, False{}, b2}, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}})), B.target(Tr.around2(), pick_of(x, y, b2))), B.heading(pick_of(x, y, b2), Game.South{}), B.onward(Some{5n}, B.Sort{}, B.plain(6n)), 1n, G.flip(Some{5n}, pick_of(x, y, b2), B.Sides{False{}, False{}, False{}, b2}, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}}))} == landed(falls(x, y, b2), a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, rest, done, sold) : Maybe<&2, G.Work>}:
  match x y b2:
    case True{} True{} True{}:
      %Equal.sym(Bool, Tr.room(a2), True{}, ey) : {Some{G.stored(G.guard(_, Q.oven(1n+a2, m2, p2, t2)), False{}, Some{2n}, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, False{}, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}})} == landed(ToC{False{}}, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, True{}, tm, last, ps, r, low7, n7, v, low8, n8, n9, rest, done, sold) : Maybe<&2, G.Work>}
      {==}
    case True{} True{} False{}:
      %Equal.sym(Bool, Tr.room(a1), True{}, ex) : {Some{G.stored(G.guard(_, Q.oven(1n+a1, m1, p1, t1)), False{}, Some{1n}, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, True{}, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}})} == landed(ToB{True{}}, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, False{}, tm, last, ps, r, low7, n7, v, low8, n8, n9, rest, done, sold) : Maybe<&2, G.Work>}
      {==}
    case True{} False{} True{}:
      %Equal.sym(Bool, Tr.room(a1), True{}, ex) : {Some{G.stored(G.guard(_, Q.oven(1n+a1, m1, p1, t1)), False{}, Some{1n}, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, True{}, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}})} == landed(ToB{True{}}, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, True{}, tm, last, ps, r, low7, n7, v, low8, n8, n9, rest, done, sold) : Maybe<&2, G.Work>}
      {==}
    case True{} False{} False{}:
      %Equal.sym(Bool, Tr.room(a1), True{}, ex) : {Some{G.stored(G.guard(_, Q.oven(1n+a1, m1, p1, t1)), False{}, Some{1n}, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, False{}, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}})} == landed(ToB{False{}}, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, False{}, tm, last, ps, r, low7, n7, v, low8, n8, n9, rest, done, sold) : Maybe<&2, G.Work>}
      {==}
    case False{} True{} True{}:
      %Equal.sym(Bool, Tr.room(a2), True{}, ey) : {Some{G.stored(G.guard(_, Q.oven(1n+a2, m2, p2, t2)), False{}, Some{2n}, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, True{}, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}})} == landed(ToC{True{}}, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, True{}, tm, last, ps, r, low7, n7, v, low8, n8, n9, rest, done, sold) : Maybe<&2, G.Work>}
      {==}
    case False{} True{} False{}:
      %Equal.sym(Bool, Tr.room(a2), True{}, ey) : {Some{G.stored(G.guard(_, Q.oven(1n+a2, m2, p2, t2)), False{}, Some{2n}, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, False{}, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}})} == landed(ToC{False{}}, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, False{}, tm, last, ps, r, low7, n7, v, low8, n8, n9, rest, done, sold) : Maybe<&2, G.Work>}
      {==}
    case False{} False{} True{}:
      Empty.absurd({Some{G.hand(2n, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), tk, B.target(Tr.around2(), pick_of(False{}, False{}, True{})), G.part_at(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), B.target(Tr.around2(), pick_of(False{}, False{}, True{}))), G.cell_at(G.cells_of(G.flip(Some{5n}, pick_of(False{}, False{}, True{}), B.Sides{False{}, False{}, False{}, True{}}, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}})), B.target(Tr.around2(), pick_of(False{}, False{}, True{}))), B.heading(pick_of(False{}, False{}, True{}), Game.South{}), B.onward(Some{5n}, B.Sort{}, B.plain(6n)), 1n, G.flip(Some{5n}, pick_of(False{}, False{}, True{}), B.Sides{False{}, False{}, False{}, True{}}, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}}))} == None{} : Maybe<&2, G.Work>}, M.clash(some))
    case False{} False{} False{}:
      Empty.absurd({Some{G.hand(2n, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), tk, B.target(Tr.around2(), pick_of(False{}, False{}, False{})), G.part_at(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), B.target(Tr.around2(), pick_of(False{}, False{}, False{}))), G.cell_at(G.cells_of(G.flip(Some{5n}, pick_of(False{}, False{}, False{}), B.Sides{False{}, False{}, False{}, False{}}, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}})), B.target(Tr.around2(), pick_of(False{}, False{}, False{}))), B.heading(pick_of(False{}, False{}, False{}), Game.South{}), B.onward(Some{5n}, B.Sort{}, B.plain(6n)), 1n, G.flip(Some{5n}, pick_of(False{}, False{}, False{}), B.Sides{False{}, False{}, False{}, False{}}, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}}))} == None{} : Maybe<&2, G.Work>}, M.clash(some))

# THE UNLOADER'S COAL THROUGH THE SECOND SORTER.
def gives_coal(+x: Bool, +y: Bool, +t: M.Timing, +wa: +List<B.Way>, +wb: +List<B.Way>, +wc: +List<B.Way>, +s: U32, +sf: U32, +f9: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +m2: Nat, +p2: U32, +t2: Nat, +b: Bool, +u: P.Ride, +low4: U32, +n4: Nat, +b2: Bool, +tm: U32, +last: Nat, +ps: +List<B.Partner>, +r: P.Ride, +low7: U32, +n7: Nat, +v: P.Ride, +low8: U32, +n8: Nat, +n9: Nat, +tk: B.Tick, +rest: +List<Nat>, +done: +List<Nat>, +sold: Nat, +ex: {Tr.room(a1) == x : Bool}, +ey: {Tr.room(a2) == y : Bool}, +some: {x || y == True{} : Bool}) ->
    {G.give(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), tk, Some{5n}, Game.South{}, B.plain(6n), 1n, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}}) == landed(falls(x, y, b2), a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, rest, done, sold) : Maybe<&2, G.Work>}:
  %Equal.sym(Bool, G.accepts(3n, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), Some{5n}, G.part_at(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), Some{5n}), G.cell_at(Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), Some{5n}), Game.South{}, B.plain(6n), 1n), Tr.room(a1) || Tr.room(a2), Tr.takes_coal(t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9)) :
    {G.sent(_, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), tk, Some{5n}, Game.South{}, B.plain(6n), 1n, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}}) == landed(falls(x, y, b2), a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, rest, done, sold) : Maybe<&2, G.Work>}
  %Equal.sym(Bool, Tr.room(a1) || Tr.room(a2), True{}, (%Equal.sym(Bool, Tr.room(a1), x, ex) : {_ || Tr.room(a2) == True{} : Bool}; %Equal.sym(Bool, Tr.room(a2), y, ey) : {x || _ == True{} : Bool}; some)) :
    {G.sent(_, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), tk, Some{5n}, Game.South{}, B.plain(6n), 1n, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}}) == landed(falls(x, y, b2), a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, rest, done, sold) : Maybe<&2, G.Work>}
  %Equal.sym(B.Pick, B.split(Game.West{}, G.taken(G.guard(Tr.room(a1), Q.oven(1n+a1, m1, p1, t1))), Game.East{}, G.taken(G.guard(Tr.room(a2), Q.oven(1n+a2, m2, p2, t2))), Game.South{}, b2), pick_of(x, y, b2), (%ex : {B.split(Game.West{}, G.taken(G.guard(Tr.room(a1), Q.oven(1n+a1, m1, p1, t1))), Game.East{}, G.taken(G.guard(Tr.room(a2), Q.oven(1n+a2, m2, p2, t2))), Game.South{}, b2) == pick_of(_, y, b2) : B.Pick}; %ey : {B.split(Game.West{}, G.taken(G.guard(Tr.room(a1), Q.oven(1n+a1, m1, p1, t1))), Game.East{}, G.taken(G.guard(Tr.room(a2), Q.oven(1n+a2, m2, p2, t2))), Game.South{}, b2) == pick_of(Tr.room(a1), _, b2) : B.Pick}; picked(Tr.room(a1), Tr.room(a2), b2, Q.oven(1n+a1, m1, p1, t1), Q.oven(1n+a2, m2, p2, t2)))) :
    {Some{G.hand(2n, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), tk, B.target(Tr.around2(), _), G.part_at(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), B.target(Tr.around2(), _)), G.cell_at(G.cells_of(G.flip(Some{5n}, _, B.Sides{False{}, False{}, False{}, b2}, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}})), B.target(Tr.around2(), _)), B.heading(_, Game.South{}), B.onward(Some{5n}, B.Sort{}, B.plain(6n)), 1n, G.flip(Some{5n}, _, B.Sides{False{}, False{}, False{}, b2}, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}}))} == landed(falls(x, y, b2), a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, rest, done, sold) : Maybe<&2, G.Work>}
  coal_down(x, y, t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9, tk, rest, done, sold, ex, ey, some)

# ---- Graphite, and coal straight into an empty press ----

# The belt behind the second sorter with one more, at its start.
def made_down1(+t: M.Timing, +wa: +List<B.Way>, +wb: +List<B.Way>, +wc: +List<B.Way>, +s: U32, +sf: U32, +f9: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +m2: Nat, +p2: U32, +t2: Nat, +b: Bool, +u: P.Ride, +low4: U32, +n4: Nat, +b2: Bool, +tm: U32, +last: Nat, +ps: +List<B.Partner>, +r: P.Ride, +low7: U32, +n7: Nat, +low8: U32, +n8: Nat, +n9: Nat, +tk: B.Tick, +rest: +List<Nat>, +done: +List<Nat>, +sold: Nat, +x1: U32, +e: {U32.is_le(M.gap(), low8) == True{} : Bool}) ->
    {G.give(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), tk, Some{5n}, Game.South{}, B.plain(6n), 0n, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, P.R1{x1}, low8, n8, n9), done, rest, sold, False{}, False{}}) == Some{G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, Q.more(P.R1{x1}, 0), low8, 0n, n9), done, rest, sold, False{}, False{}}} : Maybe<&2, G.Work>}:
  %Equal.sym(Bool, U32.is_le(M.gap(), low8), True{}, e) : {G.sent(B.going(B.or_front(B.Stay{}, G.taken(G.belt_in(_ && True{}, G.One{0n, x1}, 0n, 0, low8)), Game.South{})), Tr.parts3(t, wa, wb, wc, s, sf, f9, al), tk, Some{5n}, Game.South{}, B.plain(6n), 0n, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, P.R1{x1}, low8, n8, n9), done, rest, sold, False{}, False{}}) == Some{G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, Q.more(P.R1{x1}, 0), low8, 0n, n9), done, rest, sold, False{}, False{}}} : Maybe<&2, G.Work>}
  %Equal.sym(Bool, U32.is_le(M.gap(), low8), True{}, e) : {Some{G.hand(2n, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), tk, B.target(Tr.around2(), B.or_front(B.Stay{}, G.taken(G.belt_in(_ && True{}, G.One{0n, x1}, 0n, 0, low8)), Game.South{})), G.part_at(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), B.target(Tr.around2(), B.or_front(B.Stay{}, G.taken(G.belt_in(_ && True{}, G.One{0n, x1}, 0n, 0, low8)), Game.South{}))), G.cell_at(G.cells_of(G.flip(Some{5n}, B.or_front(B.Stay{}, G.taken(G.belt_in(_ && True{}, G.One{0n, x1}, 0n, 0, low8)), Game.South{}), B.Sides{False{}, False{}, False{}, b2}, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, P.R1{x1}, low8, n8, n9), done, rest, sold, False{}, False{}})), B.target(Tr.around2(), B.or_front(B.Stay{}, G.taken(G.belt_in(_ && True{}, G.One{0n, x1}, 0n, 0, low8)), Game.South{}))), B.heading(B.or_front(B.Stay{}, G.taken(G.belt_in(_ && True{}, G.One{0n, x1}, 0n, 0, low8)), Game.South{}), Game.South{}), B.onward(Some{5n}, B.Sort{}, B.plain(6n)), 0n, G.flip(Some{5n}, B.or_front(B.Stay{}, G.taken(G.belt_in(_ && True{}, G.One{0n, x1}, 0n, 0, low8)), Game.South{}), B.Sides{False{}, False{}, False{}, b2}, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, P.R1{x1}, low8, n8, n9), done, rest, sold, False{}, False{}}))} == Some{G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, Q.more(P.R1{x1}, 0), low8, 0n, n9), done, rest, sold, False{}, False{}}} : Maybe<&2, G.Work>}
  %Equal.sym(Bool, U32.is_le(M.gap(), low8), True{}, e) : {Some{G.stored(G.belt_in(_ && True{}, G.One{0n, x1}, 0n, 0, low8), False{}, Some{8n}, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, P.R1{x1}, low8, n8, n9), done, rest, sold, False{}, False{}})} == Some{G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, Q.more(P.R1{x1}, 0), low8, 0n, n9), done, rest, sold, False{}, False{}}} : Maybe<&2, G.Work>}
  {==}

def made_down2(+t: M.Timing, +wa: +List<B.Way>, +wb: +List<B.Way>, +wc: +List<B.Way>, +s: U32, +sf: U32, +f9: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +m2: Nat, +p2: U32, +t2: Nat, +b: Bool, +u: P.Ride, +low4: U32, +n4: Nat, +b2: Bool, +tm: U32, +last: Nat, +ps: +List<B.Partner>, +r: P.Ride, +low7: U32, +n7: Nat, +low8: U32, +n8: Nat, +n9: Nat, +tk: B.Tick, +rest: +List<Nat>, +done: +List<Nat>, +sold: Nat, +x1: U32, +x2: U32, +e: {U32.is_le(M.gap(), low8) == True{} : Bool}) ->
    {G.give(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), tk, Some{5n}, Game.South{}, B.plain(6n), 0n, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, P.R2{x1, x2}, low8, n8, n9), done, rest, sold, False{}, False{}}) == Some{G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, Q.more(P.R2{x1, x2}, 0), low8, 0n, n9), done, rest, sold, False{}, False{}}} : Maybe<&2, G.Work>}:
  %Equal.sym(Bool, U32.is_le(M.gap(), low8), True{}, e) : {G.sent(B.going(B.or_front(B.Stay{}, G.taken(G.belt_in(_ && True{}, G.Two{0n, x1, 0n, x2}, 0n, 0, low8)), Game.South{})), Tr.parts3(t, wa, wb, wc, s, sf, f9, al), tk, Some{5n}, Game.South{}, B.plain(6n), 0n, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, P.R2{x1, x2}, low8, n8, n9), done, rest, sold, False{}, False{}}) == Some{G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, Q.more(P.R2{x1, x2}, 0), low8, 0n, n9), done, rest, sold, False{}, False{}}} : Maybe<&2, G.Work>}
  %Equal.sym(Bool, U32.is_le(M.gap(), low8), True{}, e) : {Some{G.hand(2n, Tr.parts3(t, wa, wb, wc, s, sf, f9, al), tk, B.target(Tr.around2(), B.or_front(B.Stay{}, G.taken(G.belt_in(_ && True{}, G.Two{0n, x1, 0n, x2}, 0n, 0, low8)), Game.South{})), G.part_at(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), B.target(Tr.around2(), B.or_front(B.Stay{}, G.taken(G.belt_in(_ && True{}, G.Two{0n, x1, 0n, x2}, 0n, 0, low8)), Game.South{}))), G.cell_at(G.cells_of(G.flip(Some{5n}, B.or_front(B.Stay{}, G.taken(G.belt_in(_ && True{}, G.Two{0n, x1, 0n, x2}, 0n, 0, low8)), Game.South{}), B.Sides{False{}, False{}, False{}, b2}, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, P.R2{x1, x2}, low8, n8, n9), done, rest, sold, False{}, False{}})), B.target(Tr.around2(), B.or_front(B.Stay{}, G.taken(G.belt_in(_ && True{}, G.Two{0n, x1, 0n, x2}, 0n, 0, low8)), Game.South{}))), B.heading(B.or_front(B.Stay{}, G.taken(G.belt_in(_ && True{}, G.Two{0n, x1, 0n, x2}, 0n, 0, low8)), Game.South{}), Game.South{}), B.onward(Some{5n}, B.Sort{}, B.plain(6n)), 0n, G.flip(Some{5n}, B.or_front(B.Stay{}, G.taken(G.belt_in(_ && True{}, G.Two{0n, x1, 0n, x2}, 0n, 0, low8)), Game.South{}), B.Sides{False{}, False{}, False{}, b2}, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, P.R2{x1, x2}, low8, n8, n9), done, rest, sold, False{}, False{}}))} == Some{G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, Q.more(P.R2{x1, x2}, 0), low8, 0n, n9), done, rest, sold, False{}, False{}}} : Maybe<&2, G.Work>}
  %Equal.sym(Bool, U32.is_le(M.gap(), low8), True{}, e) : {Some{G.stored(G.belt_in(_ && True{}, G.Two{0n, x1, 0n, x2}, 0n, 0, low8), False{}, Some{8n}, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, P.R2{x1, x2}, low8, n8, n9), done, rest, sold, False{}, False{}})} == Some{G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, Q.more(P.R2{x1, x2}, 0), low8, 0n, n9), done, rest, sold, False{}, False{}}} : Maybe<&2, G.Work>}
  {==}

# THE UNLOADER'S GRAPHITE THROUGH THE SECOND SORTER.
def gives_made(+t: M.Timing, +wa: +List<B.Way>, +wb: +List<B.Way>, +wc: +List<B.Way>, +s: U32, +sf: U32, +f9: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +m2: Nat, +p2: U32, +t2: Nat, +b: Bool, +u: P.Ride, +low4: U32, +n4: Nat, +b2: Bool, +tm: U32, +last: Nat, +ps: +List<B.Partner>, +r: P.Ride, +low7: U32, +n7: Nat, v: P.Ride, +low8: U32, +n8: Nat, +n9: Nat, +tk: B.Tick, +rest: +List<Nat>, +done: +List<Nat>, +sold: Nat, +e: {Tr.roomy(v, low8) == True{} : Bool}) ->
    {G.give(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), tk, Some{5n}, Game.South{}, B.plain(6n), 0n, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}}) == Some{G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, Q.more(v, 0), Q.low_of(v, low8), 0n, n9), done, M.wake(Nat.is_eq(Q.nap_of(v, n8), 60n), 8n, rest), sold, False{}, False{}}} : Maybe<&2, G.Work>}:
  match v:
    case P.R0{}:
      {==}
    case P.R1{+x1}:
      made_down1(t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, low8, n8, n9, tk, rest, done, sold, x1, e)
    case P.R2{+x1, +x2}:
      made_down2(t, wa, wb, wc, s, sf, f9, al, a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, low8, n8, n9, tk, rest, done, sold, x1, x2, e)
    case P.R3{+x1, +x2, +x3}:
      Empty.absurd({G.give(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), tk, Some{5n}, Game.South{}, B.plain(6n), 0n, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, P.R3{x1, x2, x3}, low8, n8, n9), done, rest, sold, False{}, False{}}) == Some{G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, P.R3{x1, x2, x3}, low8, 0n, n9), done, rest, sold, False{}, False{}}} : Maybe<&2, G.Work>}, M.clash(e))

# Straight into an empty press.
def straight_b(+t: M.Timing, +wa: +List<B.Way>, +wb: +List<B.Way>, +wc: +List<B.Way>, +s: U32, +sf: U32, +f9: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +m1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +m2: Nat, +p2: U32, +t2: Nat, +b: Bool, +u: P.Ride, +low4: U32, +n4: Nat, +b2: Bool, +tm: U32, +last: Nat, +ps: +List<B.Partner>, +r: P.Ride, +low7: U32, +n7: Nat, +v: P.Ride, +low8: U32, +n8: Nat, +n9: Nat, +tk: B.Tick, +rest: +List<Nat>, +done: +List<Nat>, +sold: Nat) ->
    {G.give(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), tk, Some{1n}, Game.West{}, B.plain(6n), 1n, G.Work{Tr.cells3(a0, m0, p0, t0, 0n, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}}) ==
      Some{G.Work{Tr.cells3(a0, m0, p0, t0, 1n, m1, p1, t1, a2, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}}} : Maybe<&2, G.Work>}:
  {==}

def straight_c(+t: M.Timing, +wa: +List<B.Way>, +wb: +List<B.Way>, +wc: +List<B.Way>, +s: U32, +sf: U32, +f9: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +b: Bool, +u: P.Ride, +low4: U32, +n4: Nat, +b2: Bool, +tm: U32, +last: Nat, +ps: +List<B.Partner>, +r: P.Ride, +low7: U32, +n7: Nat, +v: P.Ride, +low8: U32, +n8: Nat, +n9: Nat, +tk: B.Tick, +rest: +List<Nat>, +done: +List<Nat>, +sold: Nat) ->
    {G.give(Tr.parts3(t, wa, wb, wc, s, sf, f9, al), tk, Some{2n}, Game.East{}, B.plain(6n), 1n, G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, 0n, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}}) ==
      Some{G.Work{Tr.cells3(a0, m0, p0, t0, a1, m1, p1, t1, 1n, m2, p2, t2, b, u, low4, n4, b2, tm, last, ps, r, low7, n7, v, low8, n8, n9), done, rest, sold, False{}, False{}}} : Maybe<&2, G.Work>}:
  {==}
