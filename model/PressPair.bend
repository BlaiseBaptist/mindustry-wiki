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

# The print of 5 by 2 for two graphite presses, and what its blocks hand over.
# Written by explore/graphite/proof/pre.py from pair.src.
#
# Blocks 0 and 1 are the presses, left and right. 2 is the sorter between them, set
# to graphite: it shares out the coal that belt 4 brings from above. Belt 3 below it
# takes the graphite of both. 5 is the belt outside that would bring the coal (always
# empty; a feed holds the coal itself), 6 takes the graphite. Any order of updates,
# any order of a press's neighbours, both timings.

def west(+o: P.Order2) -> +List<B.Way>:
  P.two(o, B.Way{2n, Game.East{}}, B.Way{3n, Game.East{}})

def east(+o: P.Order2) -> +List<B.Way>:
  P.two(o, B.Way{2n, Game.West{}}, B.Way{3n, Game.West{}})

def around() -> B.Four:
  B.Four{Some{1n}, Some{4n}, Some{0n}, Some{3n}}

def parts(+t: M.Timing, +oa: P.Order2, +ob: P.Order2, +s: U32, +sf: U32, +f5: Maybe<&2, Nat>, +al: Bool) -> +List<G.Part>:
  [G.Oven{True{}, False{}, C.gain(t), C.full(t), west(oa)}, G.Oven{True{}, False{}, C.gain(t), C.full(t), east(ob)}, G.Gate{B.Sort{}, Some{0n}, around()},
    G.Track{s, False{}, Game.South{}, Some{6n}, False{}}, G.Track{sf, False{}, Game.South{}, Some{2n}, False{}}, G.Track{s, False{}, Game.South{}, f5, al}, G.Sink{0n}]

# ---- What is where ----

def load_of(+item: Nat, r: P.Ride) -> G.Load:
  match r:
    case P.R0{}:
      G.Empty{}
    case P.R1{p}:
      G.One{item, p}
    case P.R2{p, q}:
      G.Two{item, p, item, q}
    case P.R3{p, q, z}:
      G.Three{item, p, item, q, item, z}

# An empty belt counts how long it has been so; one with items doesn't.
def low_of(r: P.Ride, +low: U32) -> U32:
  match r:
    case P.R0{}:
      M.one()
    case P.R1{p}:
      low
    case P.R2{p, q}:
      low
    case P.R3{p, q, z}:
      low

def nap_of(r: P.Ride, +nap: Nat) -> Nat:
  match r:
    case P.R0{}:
      nap
    case P.R1{p}:
      0n
    case P.R2{p, q}:
      0n
    case P.R3{p, q, z}:
      0n

def belt(+item: Nat, r: P.Ride, +low: U32, +nap: Nat) -> G.Cell:
  match r:
    case P.R0{}:
      G.Belt{G.Empty{}, M.one(), nap}
    case P.R1{p}:
      G.Belt{G.One{item, p}, low, 0n}
    case P.R2{p, q}:
      G.Belt{G.Two{item, p, item, q}, low, 0n}
    case P.R3{p, q, z}:
      G.Belt{G.Three{item, p, item, q, item, z}, low, 0n}

# One more item at y, the last.
def more(r: P.Ride, +y: U32) -> P.Ride:
  match r:
    case P.R0{}:
      P.R1{y}
    case P.R1{p}:
      P.R2{p, y}
    case P.R2{p, q}:
      P.R3{p, q, y}
    case P.R3{p, q, z}:
      P.R3{p, q, z}

# a: coal. m: graphite it holds.
def oven(+a: Nat, +m: Nat, +p: U32, +turn: Nat) -> G.Cell:
  G.Craft{P.press(), [m, a], p, turn}

# b: the sorter's bit, whether the next coal that both presses would take goes to the right one.
def cells(+a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +u: P.Ride, +low3: U32, +n3: Nat, +r: P.Ride, +low4: U32, +n4: Nat, +n5: Nat) -> +List<G.Cell>:
  [oven(a0, m0, p0, t0), oven(a1, m1, p1, t1), G.Flips{False{}, False{}, False{}, b}, belt(0n, u, low3, n3), belt(1n, r, low4, n4), G.Belt{G.Empty{}, M.one(), n5}, G.Still{}]

# ---- Graphite onto the belt out ----

def next_turn(o: P.Order2) -> Nat:
  match o:
    case P.T12{}:
      2n
    case P.T21{}:
      1n

# Whether the belt takes one from the side.
def lets_in(r: P.Ride, +c: Bool) -> Bool:
  match r:
    case P.R0{}:
      True{}
    case P.R1{p}:
      c
    case P.R2{p, q}:
      c
    case P.R3{p, q, z}:
      False{}

def sent_if(c: Bool, +o: P.Order2, +w: G.Work) -> Maybe<&2, G.Sent>:
  match c:
    case True{}:
      Some{G.Sent{next_turn(o), 0n, w}}
    case False{}:
      None{}


def seen(c: Bool, +o: P.Order2, +dir: Game.Rot) -> Maybe<&2, G.Found>:
  match c:
    case True{}:
      Some{G.Found{A.pred(next_turn(o)), 3n, dir, 0n}}
    case False{}:
      None{}

def scans0(c: Bool, +t: M.Timing, +oa: P.Order2, +ob: P.Order2, +tk: B.Tick, +s: U32, +sf: U32, +f5: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +u: P.Ride, +low3: U32, +n3: Nat, +r: P.Ride, +low4: U32, +n4: Nat, +n5: Nat, turn: Nat, +ec: {U32.is_lt(M.side_gap(), low3) == c : Bool}) -> {G.scan(west(oa), turn, parts(t, oa, ob, s, sf, f5, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), B.plain(0n), G.only(0n, None{})) == seen(lets_in(u, c), oa, Game.East{}) : Maybe<&2, G.Found>}:
  match c oa u turn:
    case True{} P.T12{} P.R0{} 0n:
      {==}
    case True{} P.T12{} P.R0{} 1n:
      {==}
    case True{} P.T12{} P.R0{} 2n++x:
      {==}
    case True{} P.T12{} P.R1{+x1} 0n:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), low3), True{}, ec) : {G.or_early(G.found(G.first_taken(G.taken(G.belt_in(_ && True{}, load_of(0n, P.R1{x1}), 0n, M.middle(), low3)), 0n, w => None{}), B.Way{3n, Game.East{}}, 1n, w => None{}), west(P.T12{}), 0n, parts(t, P.T12{}, ob, s, sf, f5, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, b, P.R1{x1}, low3, n3, r, low4, n4, n5), B.plain(0n), G.only(0n, None{})) == seen(lets_in(P.R1{x1}, True{}), P.T12{}, Game.East{}) : Maybe<&2, G.Found>}
        {==}
    case True{} P.T12{} P.R1{+x1} 1n:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), low3), True{}, ec) : {G.or_early(G.found(G.first_taken(G.taken(G.belt_in(_ && True{}, load_of(0n, P.R1{x1}), 0n, M.middle(), low3)), 0n, w => None{}), B.Way{3n, Game.East{}}, 1n, w => None{}), west(P.T12{}), 1n, parts(t, P.T12{}, ob, s, sf, f5, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, b, P.R1{x1}, low3, n3, r, low4, n4, n5), B.plain(0n), G.only(0n, None{})) == seen(lets_in(P.R1{x1}, True{}), P.T12{}, Game.East{}) : Maybe<&2, G.Found>}
        {==}
    case True{} P.T12{} P.R1{+x1} 2n++x:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), low3), True{}, ec) : {G.found(G.first_taken(G.taken(G.belt_in(_ && True{}, load_of(0n, P.R1{x1}), 0n, M.middle(), low3)), 0n, w => None{}), B.Way{3n, Game.East{}}, 1n, w => None{}) == seen(lets_in(P.R1{x1}, True{}), P.T12{}, Game.East{}) : Maybe<&2, G.Found>}
        {==}
    case True{} P.T12{} P.R2{+x1, +x2} 0n:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), low3), True{}, ec) : {G.or_early(G.found(G.first_taken(G.taken(G.belt_in(_ && True{}, load_of(0n, P.R2{x1, x2}), 0n, M.middle(), low3)), 0n, w => None{}), B.Way{3n, Game.East{}}, 1n, w => None{}), west(P.T12{}), 0n, parts(t, P.T12{}, ob, s, sf, f5, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, b, P.R2{x1, x2}, low3, n3, r, low4, n4, n5), B.plain(0n), G.only(0n, None{})) == seen(lets_in(P.R2{x1, x2}, True{}), P.T12{}, Game.East{}) : Maybe<&2, G.Found>}
        {==}
    case True{} P.T12{} P.R2{+x1, +x2} 1n:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), low3), True{}, ec) : {G.or_early(G.found(G.first_taken(G.taken(G.belt_in(_ && True{}, load_of(0n, P.R2{x1, x2}), 0n, M.middle(), low3)), 0n, w => None{}), B.Way{3n, Game.East{}}, 1n, w => None{}), west(P.T12{}), 1n, parts(t, P.T12{}, ob, s, sf, f5, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, b, P.R2{x1, x2}, low3, n3, r, low4, n4, n5), B.plain(0n), G.only(0n, None{})) == seen(lets_in(P.R2{x1, x2}, True{}), P.T12{}, Game.East{}) : Maybe<&2, G.Found>}
        {==}
    case True{} P.T12{} P.R2{+x1, +x2} 2n++x:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), low3), True{}, ec) : {G.found(G.first_taken(G.taken(G.belt_in(_ && True{}, load_of(0n, P.R2{x1, x2}), 0n, M.middle(), low3)), 0n, w => None{}), B.Way{3n, Game.East{}}, 1n, w => None{}) == seen(lets_in(P.R2{x1, x2}, True{}), P.T12{}, Game.East{}) : Maybe<&2, G.Found>}
        {==}
    case True{} P.T12{} P.R3{+x1, +x2, +x3} 0n:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), low3), True{}, ec) : {G.or_early(G.found(G.first_taken(G.taken(G.belt_in(_ && True{}, load_of(0n, P.R3{x1, x2, x3}), 0n, M.middle(), low3)), 0n, w => None{}), B.Way{3n, Game.East{}}, 1n, w => None{}), west(P.T12{}), 0n, parts(t, P.T12{}, ob, s, sf, f5, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, b, P.R3{x1, x2, x3}, low3, n3, r, low4, n4, n5), B.plain(0n), G.only(0n, None{})) == seen(lets_in(P.R3{x1, x2, x3}, True{}), P.T12{}, Game.East{}) : Maybe<&2, G.Found>}
        {==}
    case True{} P.T12{} P.R3{+x1, +x2, +x3} 1n:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), low3), True{}, ec) : {G.or_early(G.found(G.first_taken(G.taken(G.belt_in(_ && True{}, load_of(0n, P.R3{x1, x2, x3}), 0n, M.middle(), low3)), 0n, w => None{}), B.Way{3n, Game.East{}}, 1n, w => None{}), west(P.T12{}), 1n, parts(t, P.T12{}, ob, s, sf, f5, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, b, P.R3{x1, x2, x3}, low3, n3, r, low4, n4, n5), B.plain(0n), G.only(0n, None{})) == seen(lets_in(P.R3{x1, x2, x3}, True{}), P.T12{}, Game.East{}) : Maybe<&2, G.Found>}
        {==}
    case True{} P.T12{} P.R3{+x1, +x2, +x3} 2n++x:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), low3), True{}, ec) : {G.found(G.first_taken(G.taken(G.belt_in(_ && True{}, load_of(0n, P.R3{x1, x2, x3}), 0n, M.middle(), low3)), 0n, w => None{}), B.Way{3n, Game.East{}}, 1n, w => None{}) == seen(lets_in(P.R3{x1, x2, x3}, True{}), P.T12{}, Game.East{}) : Maybe<&2, G.Found>}
        {==}
    case True{} P.T21{} P.R0{} 0n:
      {==}
    case True{} P.T21{} P.R0{} 1n:
      {==}
    case True{} P.T21{} P.R0{} 2n++x:
      {==}
    case True{} P.T21{} P.R1{+x1} 0n:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), low3), True{}, ec) : {G.or_early(G.found(G.first_taken(G.taken(G.belt_in(_ && True{}, load_of(0n, P.R1{x1}), 0n, M.middle(), low3)), 0n, w => None{}), B.Way{3n, Game.East{}}, 0n, w => None{}), west(P.T21{}), 0n, parts(t, P.T21{}, ob, s, sf, f5, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, b, P.R1{x1}, low3, n3, r, low4, n4, n5), B.plain(0n), G.only(0n, None{})) == seen(lets_in(P.R1{x1}, True{}), P.T21{}, Game.East{}) : Maybe<&2, G.Found>}
        {==}
    case True{} P.T21{} P.R1{+x1} 1n:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), low3), True{}, ec) : {G.found(G.first_taken(G.taken(G.belt_in(_ && True{}, load_of(0n, P.R1{x1}), 0n, M.middle(), low3)), 0n, w => None{}), B.Way{3n, Game.East{}}, 0n, w => None{}) == seen(lets_in(P.R1{x1}, True{}), P.T21{}, Game.East{}) : Maybe<&2, G.Found>}
        {==}
    case True{} P.T21{} P.R1{+x1} 2n++x:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), low3), True{}, ec) : {G.found(G.first_taken(G.taken(G.belt_in(_ && True{}, load_of(0n, P.R1{x1}), 0n, M.middle(), low3)), 0n, w => None{}), B.Way{3n, Game.East{}}, 0n, w => None{}) == seen(lets_in(P.R1{x1}, True{}), P.T21{}, Game.East{}) : Maybe<&2, G.Found>}
        {==}
    case True{} P.T21{} P.R2{+x1, +x2} 0n:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), low3), True{}, ec) : {G.or_early(G.found(G.first_taken(G.taken(G.belt_in(_ && True{}, load_of(0n, P.R2{x1, x2}), 0n, M.middle(), low3)), 0n, w => None{}), B.Way{3n, Game.East{}}, 0n, w => None{}), west(P.T21{}), 0n, parts(t, P.T21{}, ob, s, sf, f5, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, b, P.R2{x1, x2}, low3, n3, r, low4, n4, n5), B.plain(0n), G.only(0n, None{})) == seen(lets_in(P.R2{x1, x2}, True{}), P.T21{}, Game.East{}) : Maybe<&2, G.Found>}
        {==}
    case True{} P.T21{} P.R2{+x1, +x2} 1n:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), low3), True{}, ec) : {G.found(G.first_taken(G.taken(G.belt_in(_ && True{}, load_of(0n, P.R2{x1, x2}), 0n, M.middle(), low3)), 0n, w => None{}), B.Way{3n, Game.East{}}, 0n, w => None{}) == seen(lets_in(P.R2{x1, x2}, True{}), P.T21{}, Game.East{}) : Maybe<&2, G.Found>}
        {==}
    case True{} P.T21{} P.R2{+x1, +x2} 2n++x:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), low3), True{}, ec) : {G.found(G.first_taken(G.taken(G.belt_in(_ && True{}, load_of(0n, P.R2{x1, x2}), 0n, M.middle(), low3)), 0n, w => None{}), B.Way{3n, Game.East{}}, 0n, w => None{}) == seen(lets_in(P.R2{x1, x2}, True{}), P.T21{}, Game.East{}) : Maybe<&2, G.Found>}
        {==}
    case True{} P.T21{} P.R3{+x1, +x2, +x3} 0n:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), low3), True{}, ec) : {G.or_early(G.found(G.first_taken(G.taken(G.belt_in(_ && True{}, load_of(0n, P.R3{x1, x2, x3}), 0n, M.middle(), low3)), 0n, w => None{}), B.Way{3n, Game.East{}}, 0n, w => None{}), west(P.T21{}), 0n, parts(t, P.T21{}, ob, s, sf, f5, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, b, P.R3{x1, x2, x3}, low3, n3, r, low4, n4, n5), B.plain(0n), G.only(0n, None{})) == seen(lets_in(P.R3{x1, x2, x3}, True{}), P.T21{}, Game.East{}) : Maybe<&2, G.Found>}
        {==}
    case True{} P.T21{} P.R3{+x1, +x2, +x3} 1n:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), low3), True{}, ec) : {G.found(G.first_taken(G.taken(G.belt_in(_ && True{}, load_of(0n, P.R3{x1, x2, x3}), 0n, M.middle(), low3)), 0n, w => None{}), B.Way{3n, Game.East{}}, 0n, w => None{}) == seen(lets_in(P.R3{x1, x2, x3}, True{}), P.T21{}, Game.East{}) : Maybe<&2, G.Found>}
        {==}
    case True{} P.T21{} P.R3{+x1, +x2, +x3} 2n++x:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), low3), True{}, ec) : {G.found(G.first_taken(G.taken(G.belt_in(_ && True{}, load_of(0n, P.R3{x1, x2, x3}), 0n, M.middle(), low3)), 0n, w => None{}), B.Way{3n, Game.East{}}, 0n, w => None{}) == seen(lets_in(P.R3{x1, x2, x3}, True{}), P.T21{}, Game.East{}) : Maybe<&2, G.Found>}
        {==}
    case False{} P.T12{} P.R0{} 0n:
      {==}
    case False{} P.T12{} P.R0{} 1n:
      {==}
    case False{} P.T12{} P.R0{} 2n++x:
      {==}
    case False{} P.T12{} P.R1{+x1} 0n:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), low3), False{}, ec) : {G.or_early(G.found(G.first_taken(G.taken(G.belt_in(_ && True{}, load_of(0n, P.R1{x1}), 0n, M.middle(), low3)), 0n, w => None{}), B.Way{3n, Game.East{}}, 1n, w => None{}), west(P.T12{}), 0n, parts(t, P.T12{}, ob, s, sf, f5, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, b, P.R1{x1}, low3, n3, r, low4, n4, n5), B.plain(0n), G.only(0n, None{})) == seen(lets_in(P.R1{x1}, False{}), P.T12{}, Game.East{}) : Maybe<&2, G.Found>}
        {==}
    case False{} P.T12{} P.R1{+x1} 1n:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), low3), False{}, ec) : {G.or_early(G.found(G.first_taken(G.taken(G.belt_in(_ && True{}, load_of(0n, P.R1{x1}), 0n, M.middle(), low3)), 0n, w => None{}), B.Way{3n, Game.East{}}, 1n, w => None{}), west(P.T12{}), 1n, parts(t, P.T12{}, ob, s, sf, f5, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, b, P.R1{x1}, low3, n3, r, low4, n4, n5), B.plain(0n), G.only(0n, None{})) == seen(lets_in(P.R1{x1}, False{}), P.T12{}, Game.East{}) : Maybe<&2, G.Found>}
        {==}
    case False{} P.T12{} P.R1{+x1} 2n++x:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), low3), False{}, ec) : {G.found(G.first_taken(G.taken(G.belt_in(_ && True{}, load_of(0n, P.R1{x1}), 0n, M.middle(), low3)), 0n, w => None{}), B.Way{3n, Game.East{}}, 1n, w => None{}) == seen(lets_in(P.R1{x1}, False{}), P.T12{}, Game.East{}) : Maybe<&2, G.Found>}
        {==}
    case False{} P.T12{} P.R2{+x1, +x2} 0n:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), low3), False{}, ec) : {G.or_early(G.found(G.first_taken(G.taken(G.belt_in(_ && True{}, load_of(0n, P.R2{x1, x2}), 0n, M.middle(), low3)), 0n, w => None{}), B.Way{3n, Game.East{}}, 1n, w => None{}), west(P.T12{}), 0n, parts(t, P.T12{}, ob, s, sf, f5, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, b, P.R2{x1, x2}, low3, n3, r, low4, n4, n5), B.plain(0n), G.only(0n, None{})) == seen(lets_in(P.R2{x1, x2}, False{}), P.T12{}, Game.East{}) : Maybe<&2, G.Found>}
        {==}
    case False{} P.T12{} P.R2{+x1, +x2} 1n:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), low3), False{}, ec) : {G.or_early(G.found(G.first_taken(G.taken(G.belt_in(_ && True{}, load_of(0n, P.R2{x1, x2}), 0n, M.middle(), low3)), 0n, w => None{}), B.Way{3n, Game.East{}}, 1n, w => None{}), west(P.T12{}), 1n, parts(t, P.T12{}, ob, s, sf, f5, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, b, P.R2{x1, x2}, low3, n3, r, low4, n4, n5), B.plain(0n), G.only(0n, None{})) == seen(lets_in(P.R2{x1, x2}, False{}), P.T12{}, Game.East{}) : Maybe<&2, G.Found>}
        {==}
    case False{} P.T12{} P.R2{+x1, +x2} 2n++x:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), low3), False{}, ec) : {G.found(G.first_taken(G.taken(G.belt_in(_ && True{}, load_of(0n, P.R2{x1, x2}), 0n, M.middle(), low3)), 0n, w => None{}), B.Way{3n, Game.East{}}, 1n, w => None{}) == seen(lets_in(P.R2{x1, x2}, False{}), P.T12{}, Game.East{}) : Maybe<&2, G.Found>}
        {==}
    case False{} P.T12{} P.R3{+x1, +x2, +x3} 0n:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), low3), False{}, ec) : {G.or_early(G.found(G.first_taken(G.taken(G.belt_in(_ && True{}, load_of(0n, P.R3{x1, x2, x3}), 0n, M.middle(), low3)), 0n, w => None{}), B.Way{3n, Game.East{}}, 1n, w => None{}), west(P.T12{}), 0n, parts(t, P.T12{}, ob, s, sf, f5, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, b, P.R3{x1, x2, x3}, low3, n3, r, low4, n4, n5), B.plain(0n), G.only(0n, None{})) == seen(lets_in(P.R3{x1, x2, x3}, False{}), P.T12{}, Game.East{}) : Maybe<&2, G.Found>}
        {==}
    case False{} P.T12{} P.R3{+x1, +x2, +x3} 1n:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), low3), False{}, ec) : {G.or_early(G.found(G.first_taken(G.taken(G.belt_in(_ && True{}, load_of(0n, P.R3{x1, x2, x3}), 0n, M.middle(), low3)), 0n, w => None{}), B.Way{3n, Game.East{}}, 1n, w => None{}), west(P.T12{}), 1n, parts(t, P.T12{}, ob, s, sf, f5, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, b, P.R3{x1, x2, x3}, low3, n3, r, low4, n4, n5), B.plain(0n), G.only(0n, None{})) == seen(lets_in(P.R3{x1, x2, x3}, False{}), P.T12{}, Game.East{}) : Maybe<&2, G.Found>}
        {==}
    case False{} P.T12{} P.R3{+x1, +x2, +x3} 2n++x:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), low3), False{}, ec) : {G.found(G.first_taken(G.taken(G.belt_in(_ && True{}, load_of(0n, P.R3{x1, x2, x3}), 0n, M.middle(), low3)), 0n, w => None{}), B.Way{3n, Game.East{}}, 1n, w => None{}) == seen(lets_in(P.R3{x1, x2, x3}, False{}), P.T12{}, Game.East{}) : Maybe<&2, G.Found>}
        {==}
    case False{} P.T21{} P.R0{} 0n:
      {==}
    case False{} P.T21{} P.R0{} 1n:
      {==}
    case False{} P.T21{} P.R0{} 2n++x:
      {==}
    case False{} P.T21{} P.R1{+x1} 0n:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), low3), False{}, ec) : {G.or_early(G.found(G.first_taken(G.taken(G.belt_in(_ && True{}, load_of(0n, P.R1{x1}), 0n, M.middle(), low3)), 0n, w => None{}), B.Way{3n, Game.East{}}, 0n, w => None{}), west(P.T21{}), 0n, parts(t, P.T21{}, ob, s, sf, f5, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, b, P.R1{x1}, low3, n3, r, low4, n4, n5), B.plain(0n), G.only(0n, None{})) == seen(lets_in(P.R1{x1}, False{}), P.T21{}, Game.East{}) : Maybe<&2, G.Found>}
        {==}
    case False{} P.T21{} P.R1{+x1} 1n:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), low3), False{}, ec) : {G.found(G.first_taken(G.taken(G.belt_in(_ && True{}, load_of(0n, P.R1{x1}), 0n, M.middle(), low3)), 0n, w => None{}), B.Way{3n, Game.East{}}, 0n, w => None{}) == seen(lets_in(P.R1{x1}, False{}), P.T21{}, Game.East{}) : Maybe<&2, G.Found>}
        {==}
    case False{} P.T21{} P.R1{+x1} 2n++x:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), low3), False{}, ec) : {G.found(G.first_taken(G.taken(G.belt_in(_ && True{}, load_of(0n, P.R1{x1}), 0n, M.middle(), low3)), 0n, w => None{}), B.Way{3n, Game.East{}}, 0n, w => None{}) == seen(lets_in(P.R1{x1}, False{}), P.T21{}, Game.East{}) : Maybe<&2, G.Found>}
        {==}
    case False{} P.T21{} P.R2{+x1, +x2} 0n:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), low3), False{}, ec) : {G.or_early(G.found(G.first_taken(G.taken(G.belt_in(_ && True{}, load_of(0n, P.R2{x1, x2}), 0n, M.middle(), low3)), 0n, w => None{}), B.Way{3n, Game.East{}}, 0n, w => None{}), west(P.T21{}), 0n, parts(t, P.T21{}, ob, s, sf, f5, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, b, P.R2{x1, x2}, low3, n3, r, low4, n4, n5), B.plain(0n), G.only(0n, None{})) == seen(lets_in(P.R2{x1, x2}, False{}), P.T21{}, Game.East{}) : Maybe<&2, G.Found>}
        {==}
    case False{} P.T21{} P.R2{+x1, +x2} 1n:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), low3), False{}, ec) : {G.found(G.first_taken(G.taken(G.belt_in(_ && True{}, load_of(0n, P.R2{x1, x2}), 0n, M.middle(), low3)), 0n, w => None{}), B.Way{3n, Game.East{}}, 0n, w => None{}) == seen(lets_in(P.R2{x1, x2}, False{}), P.T21{}, Game.East{}) : Maybe<&2, G.Found>}
        {==}
    case False{} P.T21{} P.R2{+x1, +x2} 2n++x:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), low3), False{}, ec) : {G.found(G.first_taken(G.taken(G.belt_in(_ && True{}, load_of(0n, P.R2{x1, x2}), 0n, M.middle(), low3)), 0n, w => None{}), B.Way{3n, Game.East{}}, 0n, w => None{}) == seen(lets_in(P.R2{x1, x2}, False{}), P.T21{}, Game.East{}) : Maybe<&2, G.Found>}
        {==}
    case False{} P.T21{} P.R3{+x1, +x2, +x3} 0n:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), low3), False{}, ec) : {G.or_early(G.found(G.first_taken(G.taken(G.belt_in(_ && True{}, load_of(0n, P.R3{x1, x2, x3}), 0n, M.middle(), low3)), 0n, w => None{}), B.Way{3n, Game.East{}}, 0n, w => None{}), west(P.T21{}), 0n, parts(t, P.T21{}, ob, s, sf, f5, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, b, P.R3{x1, x2, x3}, low3, n3, r, low4, n4, n5), B.plain(0n), G.only(0n, None{})) == seen(lets_in(P.R3{x1, x2, x3}, False{}), P.T21{}, Game.East{}) : Maybe<&2, G.Found>}
        {==}
    case False{} P.T21{} P.R3{+x1, +x2, +x3} 1n:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), low3), False{}, ec) : {G.found(G.first_taken(G.taken(G.belt_in(_ && True{}, load_of(0n, P.R3{x1, x2, x3}), 0n, M.middle(), low3)), 0n, w => None{}), B.Way{3n, Game.East{}}, 0n, w => None{}) == seen(lets_in(P.R3{x1, x2, x3}, False{}), P.T21{}, Game.East{}) : Maybe<&2, G.Found>}
        {==}
    case False{} P.T21{} P.R3{+x1, +x2, +x3} 2n++x:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), low3), False{}, ec) : {G.found(G.first_taken(G.taken(G.belt_in(_ && True{}, load_of(0n, P.R3{x1, x2, x3}), 0n, M.middle(), low3)), 0n, w => None{}), B.Way{3n, Game.East{}}, 0n, w => None{}) == seen(lets_in(P.R3{x1, x2, x3}, False{}), P.T21{}, Game.East{}) : Maybe<&2, G.Found>}
        {==}

def lands0(c: Bool, +t: M.Timing, +oa: P.Order2, +ob: P.Order2, +tk: B.Tick, +s: U32, +sf: U32, +f5: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +u: P.Ride, +low3: U32, +n3: Nat, +r: P.Ride, +low4: U32, +n4: Nat, +n5: Nat, turn: Nat, +rest: +List<Nat>, +done: +List<Nat>, +sold: Nat, +ec: {U32.is_lt(M.side_gap(), low3) == c : Bool}) ->
    {G.emit(seen(lets_in(u, c), oa, Game.East{}), parts(t, oa, ob, s, sf, f5, al), tk, B.plain(0n), G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), done, rest, sold, False{}, False{}}) == sent_if(lets_in(u, c), oa, G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, b, more(u, M.middle()), low_of(u, low3), 0n, r, low4, n4, n5), done, M.wake(Nat.is_eq(nap_of(u, n3), 60n), 3n, rest), sold, False{}, False{}}) : Maybe<&2, G.Sent>}:
  match c oa u:
    case True{} P.T12{} P.R0{}:
      {==}
    case True{} P.T12{} P.R1{+x1}:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), low3), True{}, ec) : {Some{G.Sent{next_turn(P.T12{}), 0n, G.stored(G.belt_in(_ && True{}, load_of(0n, P.R1{x1}), 0n, M.middle(), low3), False{}, Some{3n}, G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, b, P.R1{x1}, low3, n3, r, low4, n4, n5), done, rest, sold, False{}, False{}})}} == Some{G.Sent{next_turn(P.T12{}), 0n, G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, b, more(P.R1{x1}, M.middle()), low3, 0n, r, low4, n4, n5), done, rest, sold, False{}, False{}}}} : Maybe<&2, G.Sent>}
        {==}
    case True{} P.T12{} P.R2{+x1, +x2}:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), low3), True{}, ec) : {Some{G.Sent{next_turn(P.T12{}), 0n, G.stored(G.belt_in(_ && True{}, load_of(0n, P.R2{x1, x2}), 0n, M.middle(), low3), False{}, Some{3n}, G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, b, P.R2{x1, x2}, low3, n3, r, low4, n4, n5), done, rest, sold, False{}, False{}})}} == Some{G.Sent{next_turn(P.T12{}), 0n, G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, b, more(P.R2{x1, x2}, M.middle()), low3, 0n, r, low4, n4, n5), done, rest, sold, False{}, False{}}}} : Maybe<&2, G.Sent>}
        {==}
    case True{} P.T12{} P.R3{+x1, +x2, +x3}:
      {==}
    case True{} P.T21{} P.R0{}:
      {==}
    case True{} P.T21{} P.R1{+x1}:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), low3), True{}, ec) : {Some{G.Sent{next_turn(P.T21{}), 0n, G.stored(G.belt_in(_ && True{}, load_of(0n, P.R1{x1}), 0n, M.middle(), low3), False{}, Some{3n}, G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, b, P.R1{x1}, low3, n3, r, low4, n4, n5), done, rest, sold, False{}, False{}})}} == Some{G.Sent{next_turn(P.T21{}), 0n, G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, b, more(P.R1{x1}, M.middle()), low3, 0n, r, low4, n4, n5), done, rest, sold, False{}, False{}}}} : Maybe<&2, G.Sent>}
        {==}
    case True{} P.T21{} P.R2{+x1, +x2}:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), low3), True{}, ec) : {Some{G.Sent{next_turn(P.T21{}), 0n, G.stored(G.belt_in(_ && True{}, load_of(0n, P.R2{x1, x2}), 0n, M.middle(), low3), False{}, Some{3n}, G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, b, P.R2{x1, x2}, low3, n3, r, low4, n4, n5), done, rest, sold, False{}, False{}})}} == Some{G.Sent{next_turn(P.T21{}), 0n, G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, b, more(P.R2{x1, x2}, M.middle()), low3, 0n, r, low4, n4, n5), done, rest, sold, False{}, False{}}}} : Maybe<&2, G.Sent>}
        {==}
    case True{} P.T21{} P.R3{+x1, +x2, +x3}:
      {==}
    case False{} P.T12{} P.R0{}:
      {==}
    case False{} P.T12{} P.R1{+x1}:
      {==}
    case False{} P.T12{} P.R2{+x1, +x2}:
      {==}
    case False{} P.T12{} P.R3{+x1, +x2, +x3}:
      {==}
    case False{} P.T21{} P.R0{}:
      {==}
    case False{} P.T21{} P.R1{+x1}:
      {==}
    case False{} P.T21{} P.R2{+x1, +x2}:
      {==}
    case False{} P.T21{} P.R3{+x1, +x2, +x3}:
      {==}

# Whoever's turn it is: the sorter passes graphite only to the other press, which takes none.
def lays0(+t: M.Timing, +oa: P.Order2, +ob: P.Order2, +tk: B.Tick, +s: U32, +sf: U32, +f5: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +u: P.Ride, +low3: U32, +n3: Nat, +r: P.Ride, +low4: U32, +n4: Nat, +n5: Nat, +turn: Nat, +rest: +List<Nat>, +done: +List<Nat>, +sold: Nat) -> {G.unload(parts(t, oa, ob, s, sf, f5, al), tk, 0n, west(oa), turn, G.only(0n, None{}), G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), done, rest, sold, False{}, False{}}) == sent_if(lets_in(u, U32.is_lt(M.side_gap(), low3)), oa, G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, b, more(u, M.middle()), low_of(u, low3), 0n, r, low4, n4, n5), done, M.wake(Nat.is_eq(nap_of(u, n3), 60n), 3n, rest), sold, False{}, False{}}) : Maybe<&2, G.Sent>}:
  +c = {U32.is_lt(M.side_gap(), low3) : Bool}
  %Equal.sym(Maybe<&2, G.Found>, G.scan(west(oa), turn, parts(t, oa, ob, s, sf, f5, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), B.plain(0n), G.only(0n, None{})), seen(lets_in(u, c), oa, Game.East{}), scans0(c, t, oa, ob, tk, s, sf, f5, al, a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5, turn, {==})) : {G.emit(_, parts(t, oa, ob, s, sf, f5, al), tk, B.plain(0n), G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), done, rest, sold, False{}, False{}}) == sent_if(lets_in(u, c), oa, G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, b, more(u, M.middle()), low_of(u, low3), 0n, r, low4, n4, n5), done, M.wake(Nat.is_eq(nap_of(u, n3), 60n), 3n, rest), sold, False{}, False{}}) : Maybe<&2, G.Sent>}
  lands0(c, t, oa, ob, tk, s, sf, f5, al, a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5, turn, rest, done, sold, {==})

def scans1(c: Bool, +t: M.Timing, +oa: P.Order2, +ob: P.Order2, +tk: B.Tick, +s: U32, +sf: U32, +f5: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +u: P.Ride, +low3: U32, +n3: Nat, +r: P.Ride, +low4: U32, +n4: Nat, +n5: Nat, turn: Nat, +ec: {U32.is_lt(M.side_gap(), low3) == c : Bool}) -> {G.scan(east(ob), turn, parts(t, oa, ob, s, sf, f5, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), B.plain(1n), G.only(0n, None{})) == seen(lets_in(u, c), ob, Game.West{}) : Maybe<&2, G.Found>}:
  match c ob u turn:
    case True{} P.T12{} P.R0{} 0n:
      {==}
    case True{} P.T12{} P.R0{} 1n:
      {==}
    case True{} P.T12{} P.R0{} 2n++x:
      {==}
    case True{} P.T12{} P.R1{+x1} 0n:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), low3), True{}, ec) : {G.or_early(G.found(G.first_taken(G.taken(G.belt_in(_ && True{}, load_of(0n, P.R1{x1}), 0n, M.middle(), low3)), 0n, w => None{}), B.Way{3n, Game.West{}}, 1n, w => None{}), east(P.T12{}), 0n, parts(t, oa, P.T12{}, s, sf, f5, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, b, P.R1{x1}, low3, n3, r, low4, n4, n5), B.plain(1n), G.only(0n, None{})) == seen(lets_in(P.R1{x1}, True{}), P.T12{}, Game.West{}) : Maybe<&2, G.Found>}
        {==}
    case True{} P.T12{} P.R1{+x1} 1n:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), low3), True{}, ec) : {G.or_early(G.found(G.first_taken(G.taken(G.belt_in(_ && True{}, load_of(0n, P.R1{x1}), 0n, M.middle(), low3)), 0n, w => None{}), B.Way{3n, Game.West{}}, 1n, w => None{}), east(P.T12{}), 1n, parts(t, oa, P.T12{}, s, sf, f5, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, b, P.R1{x1}, low3, n3, r, low4, n4, n5), B.plain(1n), G.only(0n, None{})) == seen(lets_in(P.R1{x1}, True{}), P.T12{}, Game.West{}) : Maybe<&2, G.Found>}
        {==}
    case True{} P.T12{} P.R1{+x1} 2n++x:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), low3), True{}, ec) : {G.found(G.first_taken(G.taken(G.belt_in(_ && True{}, load_of(0n, P.R1{x1}), 0n, M.middle(), low3)), 0n, w => None{}), B.Way{3n, Game.West{}}, 1n, w => None{}) == seen(lets_in(P.R1{x1}, True{}), P.T12{}, Game.West{}) : Maybe<&2, G.Found>}
        {==}
    case True{} P.T12{} P.R2{+x1, +x2} 0n:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), low3), True{}, ec) : {G.or_early(G.found(G.first_taken(G.taken(G.belt_in(_ && True{}, load_of(0n, P.R2{x1, x2}), 0n, M.middle(), low3)), 0n, w => None{}), B.Way{3n, Game.West{}}, 1n, w => None{}), east(P.T12{}), 0n, parts(t, oa, P.T12{}, s, sf, f5, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, b, P.R2{x1, x2}, low3, n3, r, low4, n4, n5), B.plain(1n), G.only(0n, None{})) == seen(lets_in(P.R2{x1, x2}, True{}), P.T12{}, Game.West{}) : Maybe<&2, G.Found>}
        {==}
    case True{} P.T12{} P.R2{+x1, +x2} 1n:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), low3), True{}, ec) : {G.or_early(G.found(G.first_taken(G.taken(G.belt_in(_ && True{}, load_of(0n, P.R2{x1, x2}), 0n, M.middle(), low3)), 0n, w => None{}), B.Way{3n, Game.West{}}, 1n, w => None{}), east(P.T12{}), 1n, parts(t, oa, P.T12{}, s, sf, f5, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, b, P.R2{x1, x2}, low3, n3, r, low4, n4, n5), B.plain(1n), G.only(0n, None{})) == seen(lets_in(P.R2{x1, x2}, True{}), P.T12{}, Game.West{}) : Maybe<&2, G.Found>}
        {==}
    case True{} P.T12{} P.R2{+x1, +x2} 2n++x:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), low3), True{}, ec) : {G.found(G.first_taken(G.taken(G.belt_in(_ && True{}, load_of(0n, P.R2{x1, x2}), 0n, M.middle(), low3)), 0n, w => None{}), B.Way{3n, Game.West{}}, 1n, w => None{}) == seen(lets_in(P.R2{x1, x2}, True{}), P.T12{}, Game.West{}) : Maybe<&2, G.Found>}
        {==}
    case True{} P.T12{} P.R3{+x1, +x2, +x3} 0n:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), low3), True{}, ec) : {G.or_early(G.found(G.first_taken(G.taken(G.belt_in(_ && True{}, load_of(0n, P.R3{x1, x2, x3}), 0n, M.middle(), low3)), 0n, w => None{}), B.Way{3n, Game.West{}}, 1n, w => None{}), east(P.T12{}), 0n, parts(t, oa, P.T12{}, s, sf, f5, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, b, P.R3{x1, x2, x3}, low3, n3, r, low4, n4, n5), B.plain(1n), G.only(0n, None{})) == seen(lets_in(P.R3{x1, x2, x3}, True{}), P.T12{}, Game.West{}) : Maybe<&2, G.Found>}
        {==}
    case True{} P.T12{} P.R3{+x1, +x2, +x3} 1n:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), low3), True{}, ec) : {G.or_early(G.found(G.first_taken(G.taken(G.belt_in(_ && True{}, load_of(0n, P.R3{x1, x2, x3}), 0n, M.middle(), low3)), 0n, w => None{}), B.Way{3n, Game.West{}}, 1n, w => None{}), east(P.T12{}), 1n, parts(t, oa, P.T12{}, s, sf, f5, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, b, P.R3{x1, x2, x3}, low3, n3, r, low4, n4, n5), B.plain(1n), G.only(0n, None{})) == seen(lets_in(P.R3{x1, x2, x3}, True{}), P.T12{}, Game.West{}) : Maybe<&2, G.Found>}
        {==}
    case True{} P.T12{} P.R3{+x1, +x2, +x3} 2n++x:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), low3), True{}, ec) : {G.found(G.first_taken(G.taken(G.belt_in(_ && True{}, load_of(0n, P.R3{x1, x2, x3}), 0n, M.middle(), low3)), 0n, w => None{}), B.Way{3n, Game.West{}}, 1n, w => None{}) == seen(lets_in(P.R3{x1, x2, x3}, True{}), P.T12{}, Game.West{}) : Maybe<&2, G.Found>}
        {==}
    case True{} P.T21{} P.R0{} 0n:
      {==}
    case True{} P.T21{} P.R0{} 1n:
      {==}
    case True{} P.T21{} P.R0{} 2n++x:
      {==}
    case True{} P.T21{} P.R1{+x1} 0n:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), low3), True{}, ec) : {G.or_early(G.found(G.first_taken(G.taken(G.belt_in(_ && True{}, load_of(0n, P.R1{x1}), 0n, M.middle(), low3)), 0n, w => None{}), B.Way{3n, Game.West{}}, 0n, w => None{}), east(P.T21{}), 0n, parts(t, oa, P.T21{}, s, sf, f5, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, b, P.R1{x1}, low3, n3, r, low4, n4, n5), B.plain(1n), G.only(0n, None{})) == seen(lets_in(P.R1{x1}, True{}), P.T21{}, Game.West{}) : Maybe<&2, G.Found>}
        {==}
    case True{} P.T21{} P.R1{+x1} 1n:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), low3), True{}, ec) : {G.found(G.first_taken(G.taken(G.belt_in(_ && True{}, load_of(0n, P.R1{x1}), 0n, M.middle(), low3)), 0n, w => None{}), B.Way{3n, Game.West{}}, 0n, w => None{}) == seen(lets_in(P.R1{x1}, True{}), P.T21{}, Game.West{}) : Maybe<&2, G.Found>}
        {==}
    case True{} P.T21{} P.R1{+x1} 2n++x:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), low3), True{}, ec) : {G.found(G.first_taken(G.taken(G.belt_in(_ && True{}, load_of(0n, P.R1{x1}), 0n, M.middle(), low3)), 0n, w => None{}), B.Way{3n, Game.West{}}, 0n, w => None{}) == seen(lets_in(P.R1{x1}, True{}), P.T21{}, Game.West{}) : Maybe<&2, G.Found>}
        {==}
    case True{} P.T21{} P.R2{+x1, +x2} 0n:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), low3), True{}, ec) : {G.or_early(G.found(G.first_taken(G.taken(G.belt_in(_ && True{}, load_of(0n, P.R2{x1, x2}), 0n, M.middle(), low3)), 0n, w => None{}), B.Way{3n, Game.West{}}, 0n, w => None{}), east(P.T21{}), 0n, parts(t, oa, P.T21{}, s, sf, f5, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, b, P.R2{x1, x2}, low3, n3, r, low4, n4, n5), B.plain(1n), G.only(0n, None{})) == seen(lets_in(P.R2{x1, x2}, True{}), P.T21{}, Game.West{}) : Maybe<&2, G.Found>}
        {==}
    case True{} P.T21{} P.R2{+x1, +x2} 1n:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), low3), True{}, ec) : {G.found(G.first_taken(G.taken(G.belt_in(_ && True{}, load_of(0n, P.R2{x1, x2}), 0n, M.middle(), low3)), 0n, w => None{}), B.Way{3n, Game.West{}}, 0n, w => None{}) == seen(lets_in(P.R2{x1, x2}, True{}), P.T21{}, Game.West{}) : Maybe<&2, G.Found>}
        {==}
    case True{} P.T21{} P.R2{+x1, +x2} 2n++x:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), low3), True{}, ec) : {G.found(G.first_taken(G.taken(G.belt_in(_ && True{}, load_of(0n, P.R2{x1, x2}), 0n, M.middle(), low3)), 0n, w => None{}), B.Way{3n, Game.West{}}, 0n, w => None{}) == seen(lets_in(P.R2{x1, x2}, True{}), P.T21{}, Game.West{}) : Maybe<&2, G.Found>}
        {==}
    case True{} P.T21{} P.R3{+x1, +x2, +x3} 0n:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), low3), True{}, ec) : {G.or_early(G.found(G.first_taken(G.taken(G.belt_in(_ && True{}, load_of(0n, P.R3{x1, x2, x3}), 0n, M.middle(), low3)), 0n, w => None{}), B.Way{3n, Game.West{}}, 0n, w => None{}), east(P.T21{}), 0n, parts(t, oa, P.T21{}, s, sf, f5, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, b, P.R3{x1, x2, x3}, low3, n3, r, low4, n4, n5), B.plain(1n), G.only(0n, None{})) == seen(lets_in(P.R3{x1, x2, x3}, True{}), P.T21{}, Game.West{}) : Maybe<&2, G.Found>}
        {==}
    case True{} P.T21{} P.R3{+x1, +x2, +x3} 1n:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), low3), True{}, ec) : {G.found(G.first_taken(G.taken(G.belt_in(_ && True{}, load_of(0n, P.R3{x1, x2, x3}), 0n, M.middle(), low3)), 0n, w => None{}), B.Way{3n, Game.West{}}, 0n, w => None{}) == seen(lets_in(P.R3{x1, x2, x3}, True{}), P.T21{}, Game.West{}) : Maybe<&2, G.Found>}
        {==}
    case True{} P.T21{} P.R3{+x1, +x2, +x3} 2n++x:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), low3), True{}, ec) : {G.found(G.first_taken(G.taken(G.belt_in(_ && True{}, load_of(0n, P.R3{x1, x2, x3}), 0n, M.middle(), low3)), 0n, w => None{}), B.Way{3n, Game.West{}}, 0n, w => None{}) == seen(lets_in(P.R3{x1, x2, x3}, True{}), P.T21{}, Game.West{}) : Maybe<&2, G.Found>}
        {==}
    case False{} P.T12{} P.R0{} 0n:
      {==}
    case False{} P.T12{} P.R0{} 1n:
      {==}
    case False{} P.T12{} P.R0{} 2n++x:
      {==}
    case False{} P.T12{} P.R1{+x1} 0n:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), low3), False{}, ec) : {G.or_early(G.found(G.first_taken(G.taken(G.belt_in(_ && True{}, load_of(0n, P.R1{x1}), 0n, M.middle(), low3)), 0n, w => None{}), B.Way{3n, Game.West{}}, 1n, w => None{}), east(P.T12{}), 0n, parts(t, oa, P.T12{}, s, sf, f5, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, b, P.R1{x1}, low3, n3, r, low4, n4, n5), B.plain(1n), G.only(0n, None{})) == seen(lets_in(P.R1{x1}, False{}), P.T12{}, Game.West{}) : Maybe<&2, G.Found>}
        {==}
    case False{} P.T12{} P.R1{+x1} 1n:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), low3), False{}, ec) : {G.or_early(G.found(G.first_taken(G.taken(G.belt_in(_ && True{}, load_of(0n, P.R1{x1}), 0n, M.middle(), low3)), 0n, w => None{}), B.Way{3n, Game.West{}}, 1n, w => None{}), east(P.T12{}), 1n, parts(t, oa, P.T12{}, s, sf, f5, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, b, P.R1{x1}, low3, n3, r, low4, n4, n5), B.plain(1n), G.only(0n, None{})) == seen(lets_in(P.R1{x1}, False{}), P.T12{}, Game.West{}) : Maybe<&2, G.Found>}
        {==}
    case False{} P.T12{} P.R1{+x1} 2n++x:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), low3), False{}, ec) : {G.found(G.first_taken(G.taken(G.belt_in(_ && True{}, load_of(0n, P.R1{x1}), 0n, M.middle(), low3)), 0n, w => None{}), B.Way{3n, Game.West{}}, 1n, w => None{}) == seen(lets_in(P.R1{x1}, False{}), P.T12{}, Game.West{}) : Maybe<&2, G.Found>}
        {==}
    case False{} P.T12{} P.R2{+x1, +x2} 0n:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), low3), False{}, ec) : {G.or_early(G.found(G.first_taken(G.taken(G.belt_in(_ && True{}, load_of(0n, P.R2{x1, x2}), 0n, M.middle(), low3)), 0n, w => None{}), B.Way{3n, Game.West{}}, 1n, w => None{}), east(P.T12{}), 0n, parts(t, oa, P.T12{}, s, sf, f5, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, b, P.R2{x1, x2}, low3, n3, r, low4, n4, n5), B.plain(1n), G.only(0n, None{})) == seen(lets_in(P.R2{x1, x2}, False{}), P.T12{}, Game.West{}) : Maybe<&2, G.Found>}
        {==}
    case False{} P.T12{} P.R2{+x1, +x2} 1n:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), low3), False{}, ec) : {G.or_early(G.found(G.first_taken(G.taken(G.belt_in(_ && True{}, load_of(0n, P.R2{x1, x2}), 0n, M.middle(), low3)), 0n, w => None{}), B.Way{3n, Game.West{}}, 1n, w => None{}), east(P.T12{}), 1n, parts(t, oa, P.T12{}, s, sf, f5, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, b, P.R2{x1, x2}, low3, n3, r, low4, n4, n5), B.plain(1n), G.only(0n, None{})) == seen(lets_in(P.R2{x1, x2}, False{}), P.T12{}, Game.West{}) : Maybe<&2, G.Found>}
        {==}
    case False{} P.T12{} P.R2{+x1, +x2} 2n++x:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), low3), False{}, ec) : {G.found(G.first_taken(G.taken(G.belt_in(_ && True{}, load_of(0n, P.R2{x1, x2}), 0n, M.middle(), low3)), 0n, w => None{}), B.Way{3n, Game.West{}}, 1n, w => None{}) == seen(lets_in(P.R2{x1, x2}, False{}), P.T12{}, Game.West{}) : Maybe<&2, G.Found>}
        {==}
    case False{} P.T12{} P.R3{+x1, +x2, +x3} 0n:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), low3), False{}, ec) : {G.or_early(G.found(G.first_taken(G.taken(G.belt_in(_ && True{}, load_of(0n, P.R3{x1, x2, x3}), 0n, M.middle(), low3)), 0n, w => None{}), B.Way{3n, Game.West{}}, 1n, w => None{}), east(P.T12{}), 0n, parts(t, oa, P.T12{}, s, sf, f5, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, b, P.R3{x1, x2, x3}, low3, n3, r, low4, n4, n5), B.plain(1n), G.only(0n, None{})) == seen(lets_in(P.R3{x1, x2, x3}, False{}), P.T12{}, Game.West{}) : Maybe<&2, G.Found>}
        {==}
    case False{} P.T12{} P.R3{+x1, +x2, +x3} 1n:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), low3), False{}, ec) : {G.or_early(G.found(G.first_taken(G.taken(G.belt_in(_ && True{}, load_of(0n, P.R3{x1, x2, x3}), 0n, M.middle(), low3)), 0n, w => None{}), B.Way{3n, Game.West{}}, 1n, w => None{}), east(P.T12{}), 1n, parts(t, oa, P.T12{}, s, sf, f5, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, b, P.R3{x1, x2, x3}, low3, n3, r, low4, n4, n5), B.plain(1n), G.only(0n, None{})) == seen(lets_in(P.R3{x1, x2, x3}, False{}), P.T12{}, Game.West{}) : Maybe<&2, G.Found>}
        {==}
    case False{} P.T12{} P.R3{+x1, +x2, +x3} 2n++x:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), low3), False{}, ec) : {G.found(G.first_taken(G.taken(G.belt_in(_ && True{}, load_of(0n, P.R3{x1, x2, x3}), 0n, M.middle(), low3)), 0n, w => None{}), B.Way{3n, Game.West{}}, 1n, w => None{}) == seen(lets_in(P.R3{x1, x2, x3}, False{}), P.T12{}, Game.West{}) : Maybe<&2, G.Found>}
        {==}
    case False{} P.T21{} P.R0{} 0n:
      {==}
    case False{} P.T21{} P.R0{} 1n:
      {==}
    case False{} P.T21{} P.R0{} 2n++x:
      {==}
    case False{} P.T21{} P.R1{+x1} 0n:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), low3), False{}, ec) : {G.or_early(G.found(G.first_taken(G.taken(G.belt_in(_ && True{}, load_of(0n, P.R1{x1}), 0n, M.middle(), low3)), 0n, w => None{}), B.Way{3n, Game.West{}}, 0n, w => None{}), east(P.T21{}), 0n, parts(t, oa, P.T21{}, s, sf, f5, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, b, P.R1{x1}, low3, n3, r, low4, n4, n5), B.plain(1n), G.only(0n, None{})) == seen(lets_in(P.R1{x1}, False{}), P.T21{}, Game.West{}) : Maybe<&2, G.Found>}
        {==}
    case False{} P.T21{} P.R1{+x1} 1n:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), low3), False{}, ec) : {G.found(G.first_taken(G.taken(G.belt_in(_ && True{}, load_of(0n, P.R1{x1}), 0n, M.middle(), low3)), 0n, w => None{}), B.Way{3n, Game.West{}}, 0n, w => None{}) == seen(lets_in(P.R1{x1}, False{}), P.T21{}, Game.West{}) : Maybe<&2, G.Found>}
        {==}
    case False{} P.T21{} P.R1{+x1} 2n++x:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), low3), False{}, ec) : {G.found(G.first_taken(G.taken(G.belt_in(_ && True{}, load_of(0n, P.R1{x1}), 0n, M.middle(), low3)), 0n, w => None{}), B.Way{3n, Game.West{}}, 0n, w => None{}) == seen(lets_in(P.R1{x1}, False{}), P.T21{}, Game.West{}) : Maybe<&2, G.Found>}
        {==}
    case False{} P.T21{} P.R2{+x1, +x2} 0n:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), low3), False{}, ec) : {G.or_early(G.found(G.first_taken(G.taken(G.belt_in(_ && True{}, load_of(0n, P.R2{x1, x2}), 0n, M.middle(), low3)), 0n, w => None{}), B.Way{3n, Game.West{}}, 0n, w => None{}), east(P.T21{}), 0n, parts(t, oa, P.T21{}, s, sf, f5, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, b, P.R2{x1, x2}, low3, n3, r, low4, n4, n5), B.plain(1n), G.only(0n, None{})) == seen(lets_in(P.R2{x1, x2}, False{}), P.T21{}, Game.West{}) : Maybe<&2, G.Found>}
        {==}
    case False{} P.T21{} P.R2{+x1, +x2} 1n:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), low3), False{}, ec) : {G.found(G.first_taken(G.taken(G.belt_in(_ && True{}, load_of(0n, P.R2{x1, x2}), 0n, M.middle(), low3)), 0n, w => None{}), B.Way{3n, Game.West{}}, 0n, w => None{}) == seen(lets_in(P.R2{x1, x2}, False{}), P.T21{}, Game.West{}) : Maybe<&2, G.Found>}
        {==}
    case False{} P.T21{} P.R2{+x1, +x2} 2n++x:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), low3), False{}, ec) : {G.found(G.first_taken(G.taken(G.belt_in(_ && True{}, load_of(0n, P.R2{x1, x2}), 0n, M.middle(), low3)), 0n, w => None{}), B.Way{3n, Game.West{}}, 0n, w => None{}) == seen(lets_in(P.R2{x1, x2}, False{}), P.T21{}, Game.West{}) : Maybe<&2, G.Found>}
        {==}
    case False{} P.T21{} P.R3{+x1, +x2, +x3} 0n:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), low3), False{}, ec) : {G.or_early(G.found(G.first_taken(G.taken(G.belt_in(_ && True{}, load_of(0n, P.R3{x1, x2, x3}), 0n, M.middle(), low3)), 0n, w => None{}), B.Way{3n, Game.West{}}, 0n, w => None{}), east(P.T21{}), 0n, parts(t, oa, P.T21{}, s, sf, f5, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, b, P.R3{x1, x2, x3}, low3, n3, r, low4, n4, n5), B.plain(1n), G.only(0n, None{})) == seen(lets_in(P.R3{x1, x2, x3}, False{}), P.T21{}, Game.West{}) : Maybe<&2, G.Found>}
        {==}
    case False{} P.T21{} P.R3{+x1, +x2, +x3} 1n:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), low3), False{}, ec) : {G.found(G.first_taken(G.taken(G.belt_in(_ && True{}, load_of(0n, P.R3{x1, x2, x3}), 0n, M.middle(), low3)), 0n, w => None{}), B.Way{3n, Game.West{}}, 0n, w => None{}) == seen(lets_in(P.R3{x1, x2, x3}, False{}), P.T21{}, Game.West{}) : Maybe<&2, G.Found>}
        {==}
    case False{} P.T21{} P.R3{+x1, +x2, +x3} 2n++x:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), low3), False{}, ec) : {G.found(G.first_taken(G.taken(G.belt_in(_ && True{}, load_of(0n, P.R3{x1, x2, x3}), 0n, M.middle(), low3)), 0n, w => None{}), B.Way{3n, Game.West{}}, 0n, w => None{}) == seen(lets_in(P.R3{x1, x2, x3}, False{}), P.T21{}, Game.West{}) : Maybe<&2, G.Found>}
        {==}

def lands1(c: Bool, +t: M.Timing, +oa: P.Order2, +ob: P.Order2, +tk: B.Tick, +s: U32, +sf: U32, +f5: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +u: P.Ride, +low3: U32, +n3: Nat, +r: P.Ride, +low4: U32, +n4: Nat, +n5: Nat, turn: Nat, +rest: +List<Nat>, +done: +List<Nat>, +sold: Nat, +ec: {U32.is_lt(M.side_gap(), low3) == c : Bool}) ->
    {G.emit(seen(lets_in(u, c), ob, Game.West{}), parts(t, oa, ob, s, sf, f5, al), tk, B.plain(1n), G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), done, rest, sold, False{}, False{}}) == sent_if(lets_in(u, c), ob, G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, b, more(u, M.middle()), low_of(u, low3), 0n, r, low4, n4, n5), done, M.wake(Nat.is_eq(nap_of(u, n3), 60n), 3n, rest), sold, False{}, False{}}) : Maybe<&2, G.Sent>}:
  match c ob u:
    case True{} P.T12{} P.R0{}:
      {==}
    case True{} P.T12{} P.R1{+x1}:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), low3), True{}, ec) : {Some{G.Sent{next_turn(P.T12{}), 0n, G.stored(G.belt_in(_ && True{}, load_of(0n, P.R1{x1}), 0n, M.middle(), low3), False{}, Some{3n}, G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, b, P.R1{x1}, low3, n3, r, low4, n4, n5), done, rest, sold, False{}, False{}})}} == Some{G.Sent{next_turn(P.T12{}), 0n, G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, b, more(P.R1{x1}, M.middle()), low3, 0n, r, low4, n4, n5), done, rest, sold, False{}, False{}}}} : Maybe<&2, G.Sent>}
        {==}
    case True{} P.T12{} P.R2{+x1, +x2}:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), low3), True{}, ec) : {Some{G.Sent{next_turn(P.T12{}), 0n, G.stored(G.belt_in(_ && True{}, load_of(0n, P.R2{x1, x2}), 0n, M.middle(), low3), False{}, Some{3n}, G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, b, P.R2{x1, x2}, low3, n3, r, low4, n4, n5), done, rest, sold, False{}, False{}})}} == Some{G.Sent{next_turn(P.T12{}), 0n, G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, b, more(P.R2{x1, x2}, M.middle()), low3, 0n, r, low4, n4, n5), done, rest, sold, False{}, False{}}}} : Maybe<&2, G.Sent>}
        {==}
    case True{} P.T12{} P.R3{+x1, +x2, +x3}:
      {==}
    case True{} P.T21{} P.R0{}:
      {==}
    case True{} P.T21{} P.R1{+x1}:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), low3), True{}, ec) : {Some{G.Sent{next_turn(P.T21{}), 0n, G.stored(G.belt_in(_ && True{}, load_of(0n, P.R1{x1}), 0n, M.middle(), low3), False{}, Some{3n}, G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, b, P.R1{x1}, low3, n3, r, low4, n4, n5), done, rest, sold, False{}, False{}})}} == Some{G.Sent{next_turn(P.T21{}), 0n, G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, b, more(P.R1{x1}, M.middle()), low3, 0n, r, low4, n4, n5), done, rest, sold, False{}, False{}}}} : Maybe<&2, G.Sent>}
        {==}
    case True{} P.T21{} P.R2{+x1, +x2}:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), low3), True{}, ec) : {Some{G.Sent{next_turn(P.T21{}), 0n, G.stored(G.belt_in(_ && True{}, load_of(0n, P.R2{x1, x2}), 0n, M.middle(), low3), False{}, Some{3n}, G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, b, P.R2{x1, x2}, low3, n3, r, low4, n4, n5), done, rest, sold, False{}, False{}})}} == Some{G.Sent{next_turn(P.T21{}), 0n, G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, b, more(P.R2{x1, x2}, M.middle()), low3, 0n, r, low4, n4, n5), done, rest, sold, False{}, False{}}}} : Maybe<&2, G.Sent>}
        {==}
    case True{} P.T21{} P.R3{+x1, +x2, +x3}:
      {==}
    case False{} P.T12{} P.R0{}:
      {==}
    case False{} P.T12{} P.R1{+x1}:
      {==}
    case False{} P.T12{} P.R2{+x1, +x2}:
      {==}
    case False{} P.T12{} P.R3{+x1, +x2, +x3}:
      {==}
    case False{} P.T21{} P.R0{}:
      {==}
    case False{} P.T21{} P.R1{+x1}:
      {==}
    case False{} P.T21{} P.R2{+x1, +x2}:
      {==}
    case False{} P.T21{} P.R3{+x1, +x2, +x3}:
      {==}

# Whoever's turn it is: the sorter passes graphite only to the other press, which takes none.
def lays1(+t: M.Timing, +oa: P.Order2, +ob: P.Order2, +tk: B.Tick, +s: U32, +sf: U32, +f5: Maybe<&2, Nat>, +al: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +u: P.Ride, +low3: U32, +n3: Nat, +r: P.Ride, +low4: U32, +n4: Nat, +n5: Nat, +turn: Nat, +rest: +List<Nat>, +done: +List<Nat>, +sold: Nat) -> {G.unload(parts(t, oa, ob, s, sf, f5, al), tk, 1n, east(ob), turn, G.only(0n, None{}), G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), done, rest, sold, False{}, False{}}) == sent_if(lets_in(u, U32.is_lt(M.side_gap(), low3)), ob, G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, b, more(u, M.middle()), low_of(u, low3), 0n, r, low4, n4, n5), done, M.wake(Nat.is_eq(nap_of(u, n3), 60n), 3n, rest), sold, False{}, False{}}) : Maybe<&2, G.Sent>}:
  +c = {U32.is_lt(M.side_gap(), low3) : Bool}
  %Equal.sym(Maybe<&2, G.Found>, G.scan(east(ob), turn, parts(t, oa, ob, s, sf, f5, al), cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), B.plain(1n), G.only(0n, None{})), seen(lets_in(u, c), ob, Game.West{}), scans1(c, t, oa, ob, tk, s, sf, f5, al, a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5, turn, {==})) : {G.emit(_, parts(t, oa, ob, s, sf, f5, al), tk, B.plain(1n), G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), done, rest, sold, False{}, False{}}) == sent_if(lets_in(u, c), ob, G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, b, more(u, M.middle()), low_of(u, low3), 0n, r, low4, n4, n5), done, M.wake(Nat.is_eq(nap_of(u, n3), 60n), 3n, rest), sold, False{}, False{}}) : Maybe<&2, G.Sent>}
  lands1(c, t, oa, ob, tk, s, sf, f5, al, a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5, turn, rest, done, sold, {==})
