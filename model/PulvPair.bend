import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as D
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Law.bend as L
import ./Machine.bend as M
import ./PressOrder.bend as O
import ./PressSeats.bend as U
import ./PulvClock.bend as C
import ./PulvExit.bend as E
import ./PulvLane.bend as La
import ./PulvOne.bend as P
import ./PulvSplit.bend as X
import ./PulvSums.bend as S
import ./Timing.bend as T

# The print of 4 by 1 for two pulverizers, and what its blocks hand over.
# Written by explore/pulver/proof/pre.py from pair.src, after PressPair and PressSort of
# claude/bend2-graphite.
#
# Blocks 0 and 1 are the pulverizers, left and right. 2 is the unset sorter between them:
# it shares out the scrap that belt 4 brings from above, and lets the sand of both
# through to belt 5 below it. 3 is the power node. 6 is the belt outside before 4 (always
# empty; a feed holds the scrap itself), 7 takes the sand. Any order of updates, any
# order of a pulverizer's neighbours, both timings.

type Order2 is Data:
  T12{}
  T21{}

def west() -> +List<B.Way>:
  [B.Way{2n, Game.East{}}]

def east(o: Order2) -> +List<B.Way>:
  match o:
    case T12{}:
      [B.Way{2n, Game.West{}}, B.Way{3n, Game.East{}}]
    case T21{}:
      [B.Way{3n, Game.East{}}, B.Way{2n, Game.West{}}]

def around() -> B.Four:
  B.Four{Some{1n}, Some{4n}, Some{0n}, Some{5n}}

def parts(+t: M.Timing, +ob: Order2, +s: U32, +sf: U32) -> +List<G.Part>:
  [G.Oven{True{}, True{}, C.gain(t), C.full(t), west()}, G.Oven{True{}, True{}, C.gain(t), C.full(t), east(ob)}, G.Gate{B.Sort{}, None{}, around()}, G.Fixed{},
    G.Track{sf, False{}, Game.South{}, Some{2n}, False{}}, G.Track{s, False{}, Game.South{}, Some{7n}, False{}}, G.Track{s, False{}, Game.South{}, Some{4n}, True{}}, G.Sink{0n}]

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

def belt(+item: Nat, +r: P.Ride, +low: U32, +nap: Nat) -> G.Cell:
  G.Belt{load_of(item, r), low_of(r, low), nap_of(r, nap)}

# a: scrap. m: sand it holds.
def crusher(+a: Nat, +m: Nat, +p: U32, +turn: Nat) -> G.Cell:
  G.Craft{P.oven(), [m, a], p, turn}

# b: the sorter's bit, whether the next scrap that both would take goes to the right one.
def cells(+a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +r: P.Ride, +low4: U32, +n4: Nat, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat) -> +List<G.Cell>:
  [crusher(a0, m0, p0, t0), crusher(a1, m1, p1, t1), G.Flips{False{}, False{}, False{}, b}, G.Still{}, belt(1n, r, low4, n4), belt(0n, u, low5, n5), G.Belt{G.Empty{}, M.one(), n6}, G.Still{}]

# ---- Sand onto the belt out ----

# Whether the belt takes one from behind. c: what it says of its room.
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


def taken_one(c: Bool, +x: U32, +low5: U32) -> {G.taken(G.belt_in(c && True{}, G.One{0n, x}, 0n, 0, low5)) == c : Bool}:
  match c:
    case True{}:
      {==}
    case False{}:
      {==}

def taken_two(c: Bool, +x: U32, +y: U32, +low5: U32) -> {G.taken(G.belt_in(c && True{}, G.Two{0n, x, 0n, y}, 0n, 0, low5)) == c : Bool}:
  match c:
    case True{}:
      {==}
    case False{}:
      {==}

def taken_none(c: Bool, +x: U32, +y: U32, +z: U32, +low5: U32) -> {G.taken(G.belt_in(c && True{}, G.Three{0n, x, 0n, y, 0n, z}, 0n, 0, low5)) == False{} : Bool}:
  match c:
    case True{}:
      {==}
    case False{}:
      {==}

def takes(u: P.Ride, +low5: U32, +c: Bool, +ec: {U32.is_le(M.gap(), low5) == c : Bool}) -> {G.taken(G.belt_in(U32.is_le(M.gap(), low_of(u, low5)) && True{}, load_of(0n, u), 0n, 0, low_of(u, low5))) == lets_in(u, c) : Bool}:
  match u:
    case P.R0{}:
      {==}
    case P.R1{+x}:
      %Equal.sym(Bool, U32.is_le(M.gap(), low5), c, ec) : {G.taken(G.belt_in(_ && True{}, G.One{0n, x}, 0n, 0, low5)) == c : Bool}
      taken_one(c, x, low5)
    case P.R2{+x, +y}:
      %Equal.sym(Bool, U32.is_le(M.gap(), low5), c, ec) : {G.taken(G.belt_in(_ && True{}, G.Two{0n, x, 0n, y}, 0n, 0, low5)) == c : Bool}
      taken_two(c, x, y, low5)
    case P.R3{+x, +y, +z}:
      %Equal.sym(Bool, U32.is_le(M.gap(), low5), c, ec) : {G.taken(G.belt_in(_ && True{}, G.Three{0n, x, 0n, y, 0n, z}, 0n, 0, low5)) == False{} : Bool}
      taken_none(c, x, y, z, low5)

def puts(u: P.Ride, +low5: U32, +c: Bool, +ec: {U32.is_le(M.gap(), low5) == c : Bool}, +yes: {lets_in(u, c) == True{} : Bool}) -> {G.belt_in(U32.is_le(M.gap(), low_of(u, low5)) && True{}, load_of(0n, u), 0n, 0, low_of(u, low5)) == Some{belt(0n, La.more(u), low_of(u, low5), 0n)} : Maybe<&2, G.Cell>}:
  match u:
    case P.R0{}:
      {==}
    case P.R1{+x}:
      %Equal.sym(Bool, U32.is_le(M.gap(), low5), True{}, Equal.trans(Bool, U32.is_le(M.gap(), low5), c, True{}, ec, yes)) : {G.belt_in(_ && True{}, G.One{0n, x}, 0n, 0, low5) == Some{G.Belt{G.Two{0n, x, 0n, 0}, low5, 0n}} : Maybe<&2, G.Cell>}
      {==}
    case P.R2{+x, +y}:
      %Equal.sym(Bool, U32.is_le(M.gap(), low5), True{}, Equal.trans(Bool, U32.is_le(M.gap(), low5), c, True{}, ec, yes)) : {G.belt_in(_ && True{}, G.Two{0n, x, 0n, y}, 0n, 0, low5) == Some{G.Belt{G.Three{0n, x, 0n, y, 0n, 0}, low5, 0n}} : Maybe<&2, G.Cell>}
      {==}
    case P.R3{x, y, z}:
      Empty.absurd({G.belt_in(U32.is_le(M.gap(), low_of(u, low5)) && True{}, load_of(0n, u), 0n, 0, low_of(u, low5)) == Some{belt(0n, La.more(u), low_of(u, low5), 0n)} : Maybe<&2, G.Cell>}, A.false_true(yes))

# The place of the sorter among a pulverizer's neighbours.
def place(o: Order2) -> Nat:
  match o:
    case T12{}:
      0n
    case T21{}:
      1n

def seen(d: Bool, +k: Nat, +dir: Game.Rot) -> Maybe<&2, G.Found>:
  match d:
    case True{}:
      Some{G.Found{k, 2n, dir, 0n}}
    case False{}:
      None{}

def sent_if(d: Bool, +k: Nat, +w: G.Work) -> Maybe<&2, G.Sent>:
  match d:
    case True{}:
      Some{G.Sent{1n+k, 0n, w}}
    case False{}:
      None{}


# What the sorter does with it, once it is known where it goes.
def onto(+pick: B.Pick, +dir: Game.Rot, +f: B.From, +item: Nat, +t: M.Timing, +ob: Order2, +tk: B.Tick, +s: U32, +sf: U32, +b: Bool, +w: G.Work) -> G.Work:
  +w2 = {G.flip(Some{2n}, pick, B.Sides{False{}, False{}, False{}, b}, w) : G.Work}
  G.hand(2n, parts(t, ob, s, sf), tk, B.target(around(), pick), G.part_at(parts(t, ob, s, sf), B.target(around(), pick)), G.cell_at(G.cells_of(w2), B.target(around(), pick)), B.heading(pick, dir), B.onward(Some{2n}, B.Sort{}, f), item, w2)

def ends0_00(d: Bool, +t: M.Timing, +ob: Order2, +tk: B.Tick, +s: U32, +sf: U32, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +r: P.Ride, +low4: U32, +n4: Nat, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat) -> {G.or_early(G.found(G.first_taken(B.going(B.split(Game.South{}, d, Game.North{}, False{}, Game.East{}, False{})), 0n, w => None{}), B.Way{2n, Game.East{}}, 0n, w => None{}), west(), 0n, parts(t, ob, s, sf), cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), B.plain(0n), G.only(0n, None{})) == seen(d, 0n, Game.East{}) : Maybe<&2, G.Found>}:
  match d:
    case True{}:
      {==}
    case False{}:
      {==}

def ends0_01(d: Bool, +t: M.Timing, +ob: Order2, +tk: B.Tick, +s: U32, +sf: U32, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +r: P.Ride, +low4: U32, +n4: Nat, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat, +x: Nat) -> {G.found(G.first_taken(B.going(B.split(Game.South{}, d, Game.North{}, False{}, Game.East{}, False{})), 0n, w => None{}), B.Way{2n, Game.East{}}, 0n, w => None{}) == seen(d, 0n, Game.East{}) : Maybe<&2, G.Found>}:
  match d:
    case True{}:
      {==}
    case False{}:
      {==}

def scans0(+t: M.Timing, +ob: Order2, +tk: B.Tick, +s: U32, +sf: U32, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +r: P.Ride, +low4: U32, +n4: Nat, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat, turn: Nat, +d: Bool, +ed: {G.taken(G.belt_in(U32.is_le(M.gap(), low_of(u, low5)) && True{}, load_of(0n, u), 0n, 0, low_of(u, low5))) == d : Bool}) -> {G.scan(west(), turn, parts(t, ob, s, sf), cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), B.plain(0n), G.only(0n, None{})) == seen(d, 0n, Game.East{}) : Maybe<&2, G.Found>}:
  match turn:
    case 0n:
      %Equal.sym(Bool, G.taken(G.belt_in(U32.is_le(M.gap(), low_of(u, low5)) && True{}, load_of(0n, u), 0n, 0, low_of(u, low5))), d, ed) : {G.or_early(G.found(G.first_taken(B.going(B.split(Game.South{}, _, Game.North{}, False{}, Game.East{}, False{})), 0n, w => None{}), B.Way{2n, Game.East{}}, 0n, w => None{}), west(), 0n, parts(t, ob, s, sf), cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), B.plain(0n), G.only(0n, None{})) == seen(d, 0n, Game.East{}) : Maybe<&2, G.Found>}
      ends0_00(d, t, ob, tk, s, sf, a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6)
    case 1n++x:
      %Equal.sym(Bool, G.taken(G.belt_in(U32.is_le(M.gap(), low_of(u, low5)) && True{}, load_of(0n, u), 0n, 0, low_of(u, low5))), d, ed) : {G.found(G.first_taken(B.going(B.split(Game.South{}, _, Game.North{}, False{}, Game.East{}, False{})), 0n, w => None{}), B.Way{2n, Game.East{}}, 0n, w => None{}) == seen(d, 0n, Game.East{}) : Maybe<&2, G.Found>}
      ends0_01(d, t, ob, tk, s, sf, a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, x)

def lands0(d: Bool, +t: M.Timing, +ob: Order2, +tk: B.Tick, +s: U32, +sf: U32, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +r: P.Ride, +low4: U32, +n4: Nat, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat, +rest: +List<Nat>, +done: +List<Nat>, +sold: Nat, +c: Bool, +ec: {U32.is_le(M.gap(), low5) == c : Bool}, +ed: {lets_in(u, c) == d : Bool}) ->
    {G.emit(seen(d, 0n, Game.East{}), parts(t, ob, s, sf), tk, B.plain(0n), G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}}) == sent_if(d, 0n, G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, La.more(u), low_of(u, low5), 0n, n6), done, M.wake(Nat.is_eq(nap_of(u, n5), 60n), 5n, rest), sold, False{}, False{}}) : Maybe<&2, G.Sent>}:
  match d:
    case True{}:
      %Equal.sym(Bool, G.taken(G.belt_in(U32.is_le(M.gap(), low_of(u, low5)) && True{}, load_of(0n, u), 0n, 0, low_of(u, low5))), True{}, Equal.trans(Bool, G.taken(G.belt_in(U32.is_le(M.gap(), low_of(u, low5)) && True{}, load_of(0n, u), 0n, 0, low_of(u, low5))), lets_in(u, c), True{}, takes(u, low5, c, ec), ed)) : {Some{G.Sent{1n+0n, 0n, onto(B.split(Game.South{}, _, Game.North{}, False{}, Game.East{}, False{}), Game.East{}, B.plain(0n), 0n, t, ob, tk, s, sf, b, G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}})}} == Some{G.Sent{1n+0n, 0n, G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, La.more(u), low_of(u, low5), 0n, n6), done, M.wake(Nat.is_eq(nap_of(u, n5), 60n), 5n, rest), sold, False{}, False{}}}} : Maybe<&2, G.Sent>}
      %Equal.sym(Maybe<&2, G.Cell>, G.belt_in(U32.is_le(M.gap(), low_of(u, low5)) && True{}, load_of(0n, u), 0n, 0, low_of(u, low5)), Some{belt(0n, La.more(u), low_of(u, low5), 0n)}, puts(u, low5, c, ec, ed)) : {Some{G.Sent{1n+0n, 0n, G.stored(_, Nat.is_eq(nap_of(u, n5), 60n), Some{5n}, G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}})}} == Some{G.Sent{1n+0n, 0n, G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, La.more(u), low_of(u, low5), 0n, n6), done, M.wake(Nat.is_eq(nap_of(u, n5), 60n), 5n, rest), sold, False{}, False{}}}} : Maybe<&2, G.Sent>}
      {==}
    case False{}:
      {==}

# Whoever's turn it is: the sorter lets sand through to belt 5 only.
def lays0(+t: M.Timing, +ob: Order2, +tk: B.Tick, +s: U32, +sf: U32, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +r: P.Ride, +low4: U32, +n4: Nat, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat, +turn: Nat, +rest: +List<Nat>, +done: +List<Nat>, +sold: Nat) -> {G.unload(parts(t, ob, s, sf), tk, 0n, west(), turn, G.only(0n, None{}), G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}}) == sent_if(lets_in(u, U32.is_le(M.gap(), low5)), 0n, G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, La.more(u), low_of(u, low5), 0n, n6), done, M.wake(Nat.is_eq(nap_of(u, n5), 60n), 5n, rest), sold, False{}, False{}}) : Maybe<&2, G.Sent>}:
  +d = {lets_in(u, U32.is_le(M.gap(), low5)) : Bool}
  %Equal.sym(Maybe<&2, G.Found>, G.scan(west(), turn, parts(t, ob, s, sf), cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), B.plain(0n), G.only(0n, None{})), seen(d, 0n, Game.East{}), scans0(t, ob, tk, s, sf, a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, turn, d, takes(u, low5, U32.is_le(M.gap(), low5), {==}))) : {G.emit(_, parts(t, ob, s, sf), tk, B.plain(0n), G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}}) == sent_if(d, 0n, G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, La.more(u), low_of(u, low5), 0n, n6), done, M.wake(Nat.is_eq(nap_of(u, n5), 60n), 5n, rest), sold, False{}, False{}}) : Maybe<&2, G.Sent>}
  lands0(d, t, ob, tk, s, sf, a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, rest, done, sold, U32.is_le(M.gap(), low5), {==}, {==})

def ends1_00(d: Bool, +t: M.Timing, +tk: B.Tick, +s: U32, +sf: U32, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +r: P.Ride, +low4: U32, +n4: Nat, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat) -> {G.or_early(G.found(G.first_taken(B.going(B.split(Game.North{}, False{}, Game.South{}, d, Game.West{}, False{})), 0n, w => None{}), B.Way{2n, Game.West{}}, 0n, w => None{}), east(T12{}), 0n, parts(t, T12{}, s, sf), cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), B.plain(1n), G.only(0n, None{})) == seen(d, 0n, Game.West{}) : Maybe<&2, G.Found>}:
  match d:
    case True{}:
      {==}
    case False{}:
      {==}

def ends1_01(d: Bool, +t: M.Timing, +tk: B.Tick, +s: U32, +sf: U32, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +r: P.Ride, +low4: U32, +n4: Nat, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat) -> {G.found(G.first_taken(B.going(B.split(Game.North{}, False{}, Game.South{}, d, Game.West{}, False{})), 0n, w => None{}), B.Way{2n, Game.West{}}, 0n, w => None{}) == seen(d, 0n, Game.West{}) : Maybe<&2, G.Found>}:
  match d:
    case True{}:
      {==}
    case False{}:
      {==}

def ends1_02(d: Bool, +t: M.Timing, +tk: B.Tick, +s: U32, +sf: U32, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +r: P.Ride, +low4: U32, +n4: Nat, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat, +x: Nat) -> {G.found(G.first_taken(B.going(B.split(Game.North{}, False{}, Game.South{}, d, Game.West{}, False{})), 0n, w => None{}), B.Way{2n, Game.West{}}, 0n, w => None{}) == seen(d, 0n, Game.West{}) : Maybe<&2, G.Found>}:
  match d:
    case True{}:
      {==}
    case False{}:
      {==}

def ends1_10(d: Bool, +t: M.Timing, +tk: B.Tick, +s: U32, +sf: U32, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +r: P.Ride, +low4: U32, +n4: Nat, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat) -> {G.or_early(G.found(G.first_taken(B.going(B.split(Game.North{}, False{}, Game.South{}, d, Game.West{}, False{})), 0n, w => None{}), B.Way{2n, Game.West{}}, 1n, w => None{}), east(T21{}), 0n, parts(t, T21{}, s, sf), cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), B.plain(1n), G.only(0n, None{})) == seen(d, 1n, Game.West{}) : Maybe<&2, G.Found>}:
  match d:
    case True{}:
      {==}
    case False{}:
      {==}

def ends1_11(d: Bool, +t: M.Timing, +tk: B.Tick, +s: U32, +sf: U32, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +r: P.Ride, +low4: U32, +n4: Nat, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat) -> {G.or_early(G.found(G.first_taken(B.going(B.split(Game.North{}, False{}, Game.South{}, d, Game.West{}, False{})), 0n, w => None{}), B.Way{2n, Game.West{}}, 1n, w => None{}), east(T21{}), 1n, parts(t, T21{}, s, sf), cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), B.plain(1n), G.only(0n, None{})) == seen(d, 1n, Game.West{}) : Maybe<&2, G.Found>}:
  match d:
    case True{}:
      {==}
    case False{}:
      {==}

def ends1_12(d: Bool, +t: M.Timing, +tk: B.Tick, +s: U32, +sf: U32, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +r: P.Ride, +low4: U32, +n4: Nat, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat, +x: Nat) -> {G.found(G.first_taken(B.going(B.split(Game.North{}, False{}, Game.South{}, d, Game.West{}, False{})), 0n, w => None{}), B.Way{2n, Game.West{}}, 1n, w => None{}) == seen(d, 1n, Game.West{}) : Maybe<&2, G.Found>}:
  match d:
    case True{}:
      {==}
    case False{}:
      {==}

def scans1(+t: M.Timing, +ob: Order2, +tk: B.Tick, +s: U32, +sf: U32, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +r: P.Ride, +low4: U32, +n4: Nat, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat, turn: Nat, +d: Bool, +ed: {G.taken(G.belt_in(U32.is_le(M.gap(), low_of(u, low5)) && True{}, load_of(0n, u), 0n, 0, low_of(u, low5))) == d : Bool}) -> {G.scan(east(ob), turn, parts(t, ob, s, sf), cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), B.plain(1n), G.only(0n, None{})) == seen(d, place(ob), Game.West{}) : Maybe<&2, G.Found>}:
  match ob turn:
    case T12{} 0n:
      %Equal.sym(Bool, G.taken(G.belt_in(U32.is_le(M.gap(), low_of(u, low5)) && True{}, load_of(0n, u), 0n, 0, low_of(u, low5))), d, ed) : {G.or_early(G.found(G.first_taken(B.going(B.split(Game.North{}, False{}, Game.South{}, _, Game.West{}, False{})), 0n, w => None{}), B.Way{2n, Game.West{}}, 0n, w => None{}), east(T12{}), 0n, parts(t, T12{}, s, sf), cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), B.plain(1n), G.only(0n, None{})) == seen(d, 0n, Game.West{}) : Maybe<&2, G.Found>}
      ends1_00(d, t, tk, s, sf, a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6)
    case T12{} 1n:
      %Equal.sym(Bool, G.taken(G.belt_in(U32.is_le(M.gap(), low_of(u, low5)) && True{}, load_of(0n, u), 0n, 0, low_of(u, low5))), d, ed) : {G.found(G.first_taken(B.going(B.split(Game.North{}, False{}, Game.South{}, _, Game.West{}, False{})), 0n, w => None{}), B.Way{2n, Game.West{}}, 0n, w => None{}) == seen(d, 0n, Game.West{}) : Maybe<&2, G.Found>}
      ends1_01(d, t, tk, s, sf, a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6)
    case T12{} 2n++x:
      %Equal.sym(Bool, G.taken(G.belt_in(U32.is_le(M.gap(), low_of(u, low5)) && True{}, load_of(0n, u), 0n, 0, low_of(u, low5))), d, ed) : {G.found(G.first_taken(B.going(B.split(Game.North{}, False{}, Game.South{}, _, Game.West{}, False{})), 0n, w => None{}), B.Way{2n, Game.West{}}, 0n, w => None{}) == seen(d, 0n, Game.West{}) : Maybe<&2, G.Found>}
      ends1_02(d, t, tk, s, sf, a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, x)
    case T21{} 0n:
      %Equal.sym(Bool, G.taken(G.belt_in(U32.is_le(M.gap(), low_of(u, low5)) && True{}, load_of(0n, u), 0n, 0, low_of(u, low5))), d, ed) : {G.or_early(G.found(G.first_taken(B.going(B.split(Game.North{}, False{}, Game.South{}, _, Game.West{}, False{})), 0n, w => None{}), B.Way{2n, Game.West{}}, 1n, w => None{}), east(T21{}), 0n, parts(t, T21{}, s, sf), cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), B.plain(1n), G.only(0n, None{})) == seen(d, 1n, Game.West{}) : Maybe<&2, G.Found>}
      ends1_10(d, t, tk, s, sf, a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6)
    case T21{} 1n:
      %Equal.sym(Bool, G.taken(G.belt_in(U32.is_le(M.gap(), low_of(u, low5)) && True{}, load_of(0n, u), 0n, 0, low_of(u, low5))), d, ed) : {G.or_early(G.found(G.first_taken(B.going(B.split(Game.North{}, False{}, Game.South{}, _, Game.West{}, False{})), 0n, w => None{}), B.Way{2n, Game.West{}}, 1n, w => None{}), east(T21{}), 1n, parts(t, T21{}, s, sf), cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), B.plain(1n), G.only(0n, None{})) == seen(d, 1n, Game.West{}) : Maybe<&2, G.Found>}
      ends1_11(d, t, tk, s, sf, a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6)
    case T21{} 2n++x:
      %Equal.sym(Bool, G.taken(G.belt_in(U32.is_le(M.gap(), low_of(u, low5)) && True{}, load_of(0n, u), 0n, 0, low_of(u, low5))), d, ed) : {G.found(G.first_taken(B.going(B.split(Game.North{}, False{}, Game.South{}, _, Game.West{}, False{})), 0n, w => None{}), B.Way{2n, Game.West{}}, 1n, w => None{}) == seen(d, 1n, Game.West{}) : Maybe<&2, G.Found>}
      ends1_12(d, t, tk, s, sf, a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, x)

def lands1(d: Bool, +t: M.Timing, +ob: Order2, +tk: B.Tick, +s: U32, +sf: U32, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +r: P.Ride, +low4: U32, +n4: Nat, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat, +rest: +List<Nat>, +done: +List<Nat>, +sold: Nat, +c: Bool, +ec: {U32.is_le(M.gap(), low5) == c : Bool}, +ed: {lets_in(u, c) == d : Bool}) ->
    {G.emit(seen(d, place(ob), Game.West{}), parts(t, ob, s, sf), tk, B.plain(1n), G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}}) == sent_if(d, place(ob), G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, La.more(u), low_of(u, low5), 0n, n6), done, M.wake(Nat.is_eq(nap_of(u, n5), 60n), 5n, rest), sold, False{}, False{}}) : Maybe<&2, G.Sent>}:
  match d:
    case True{}:
      %Equal.sym(Bool, G.taken(G.belt_in(U32.is_le(M.gap(), low_of(u, low5)) && True{}, load_of(0n, u), 0n, 0, low_of(u, low5))), True{}, Equal.trans(Bool, G.taken(G.belt_in(U32.is_le(M.gap(), low_of(u, low5)) && True{}, load_of(0n, u), 0n, 0, low_of(u, low5))), lets_in(u, c), True{}, takes(u, low5, c, ec), ed)) : {Some{G.Sent{1n+place(ob), 0n, onto(B.split(Game.North{}, False{}, Game.South{}, _, Game.West{}, False{}), Game.West{}, B.plain(1n), 0n, t, ob, tk, s, sf, b, G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}})}} == Some{G.Sent{1n+place(ob), 0n, G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, La.more(u), low_of(u, low5), 0n, n6), done, M.wake(Nat.is_eq(nap_of(u, n5), 60n), 5n, rest), sold, False{}, False{}}}} : Maybe<&2, G.Sent>}
      %Equal.sym(Maybe<&2, G.Cell>, G.belt_in(U32.is_le(M.gap(), low_of(u, low5)) && True{}, load_of(0n, u), 0n, 0, low_of(u, low5)), Some{belt(0n, La.more(u), low_of(u, low5), 0n)}, puts(u, low5, c, ec, ed)) : {Some{G.Sent{1n+place(ob), 0n, G.stored(_, Nat.is_eq(nap_of(u, n5), 60n), Some{5n}, G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}})}} == Some{G.Sent{1n+place(ob), 0n, G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, La.more(u), low_of(u, low5), 0n, n6), done, M.wake(Nat.is_eq(nap_of(u, n5), 60n), 5n, rest), sold, False{}, False{}}}} : Maybe<&2, G.Sent>}
      {==}
    case False{}:
      {==}

# Whoever's turn it is: the sorter lets sand through to belt 5 only.
def lays1(+t: M.Timing, +ob: Order2, +tk: B.Tick, +s: U32, +sf: U32, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +r: P.Ride, +low4: U32, +n4: Nat, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat, +turn: Nat, +rest: +List<Nat>, +done: +List<Nat>, +sold: Nat) -> {G.unload(parts(t, ob, s, sf), tk, 1n, east(ob), turn, G.only(0n, None{}), G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}}) == sent_if(lets_in(u, U32.is_le(M.gap(), low5)), place(ob), G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, La.more(u), low_of(u, low5), 0n, n6), done, M.wake(Nat.is_eq(nap_of(u, n5), 60n), 5n, rest), sold, False{}, False{}}) : Maybe<&2, G.Sent>}:
  +d = {lets_in(u, U32.is_le(M.gap(), low5)) : Bool}
  %Equal.sym(Maybe<&2, G.Found>, G.scan(east(ob), turn, parts(t, ob, s, sf), cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), B.plain(1n), G.only(0n, None{})), seen(d, place(ob), Game.West{}), scans1(t, ob, tk, s, sf, a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, turn, d, takes(u, low5, U32.is_le(M.gap(), low5), {==}))) : {G.emit(_, parts(t, ob, s, sf), tk, B.plain(1n), G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}}) == sent_if(d, place(ob), G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, La.more(u), low_of(u, low5), 0n, n6), done, M.wake(Nat.is_eq(nap_of(u, n5), 60n), 5n, rest), sold, False{}, False{}}) : Maybe<&2, G.Sent>}
  lands1(d, t, ob, tk, s, sf, a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, rest, done, sold, U32.is_le(M.gap(), low5), {==}, {==})

# ---- Scrap into the pulverizers ----

def room(+a: Nat) -> Bool:
  Nat.is_lt(a, 10n)

# What comes of it: to whom it goes, and the bit after it.
type Goes is Data:
  Left{b: Bool}
  Right{b: Bool}
  Stays{}

def goes(c0: Bool, c1: Bool, b: Bool) -> Goes:
  match c0 c1 b:
    case True{} True{} False{}:
      Left{True{}}
    case True{} True{} True{}:
      Right{False{}}
    case True{} False{} b:
      Left{b}
    case False{} True{} b:
      Right{b}
    case False{} False{} b:
      Stays{}

def after(g: Goes, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +r: P.Ride, +low4: U32, +n4: Nat, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat, +rest: +List<Nat>, +done: +List<Nat>, +sold: Nat) -> Maybe<&2, G.Work>:
  match g:
    case Left{+b}:
      Some{G.Work{cells(1n+a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}}}
    case Right{+b}:
      Some{G.Work{cells(a0, m0, p0, t0, 1n+a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}}}
    case Stays{}:
      None{}


def guard_is(c: Bool, +x: G.Cell) -> {G.taken(G.guard(c, x)) == c : Bool}:
  match c:
    case True{}:
      {==}
    case False{}:
      {==}

def guard_yes(+c: Bool, +x: G.Cell, +e: {c == True{} : Bool}) -> {G.guard(c, x) == Some{x} : Maybe<&2, G.Cell>}:
  %Equal.sym(Bool, c, True{}, e) : {G.guard(_, x) == Some{x} : Maybe<&2, G.Cell>}
  {==}

def to_left(+b2: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +r: P.Ride, +low4: U32, +n4: Nat, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat, +rest: +List<Nat>, +done: +List<Nat>, +sold: Nat, +e0: {room(a0) == True{} : Bool}) -> {Some{G.stored(G.guard(room(a0), crusher(1n+a0, m0, p0, t0)), False{}, Some{0n}, G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, b2, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}})} == after(Left{b2}, a0, m0, p0, t0, a1, m1, p1, t1, r, low4, n4, u, low5, n5, n6, rest, done, sold) : Maybe<&2, G.Work>}:
  %Equal.sym(Maybe<&2, G.Cell>, G.guard(room(a0), crusher(1n+a0, m0, p0, t0)), Some{crusher(1n+a0, m0, p0, t0)}, guard_yes(room(a0), crusher(1n+a0, m0, p0, t0), e0)) : {Some{G.stored(_, False{}, Some{0n}, G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, b2, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}})} == after(Left{b2}, a0, m0, p0, t0, a1, m1, p1, t1, r, low4, n4, u, low5, n5, n6, rest, done, sold) : Maybe<&2, G.Work>}
  {==}

def to_right(+b2: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +r: P.Ride, +low4: U32, +n4: Nat, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat, +rest: +List<Nat>, +done: +List<Nat>, +sold: Nat, +e1: {room(a1) == True{} : Bool}) -> {Some{G.stored(G.guard(room(a1), crusher(1n+a1, m1, p1, t1)), False{}, Some{1n}, G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, b2, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}})} == after(Right{b2}, a0, m0, p0, t0, a1, m1, p1, t1, r, low4, n4, u, low5, n5, n6, rest, done, sold) : Maybe<&2, G.Work>}:
  %Equal.sym(Maybe<&2, G.Cell>, G.guard(room(a1), crusher(1n+a1, m1, p1, t1)), Some{crusher(1n+a1, m1, p1, t1)}, guard_yes(room(a1), crusher(1n+a1, m1, p1, t1), e1)) : {Some{G.stored(_, False{}, Some{1n}, G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, b2, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}})} == after(Right{b2}, a0, m0, p0, t0, a1, m1, p1, t1, r, low4, n4, u, low5, n5, n6, rest, done, sold) : Maybe<&2, G.Work>}
  {==}

def given_if(ok: Bool, +w: G.Work) -> Maybe<&2, G.Work>:
  match ok:
    case True{}:
      Some{w}
    case False{}:
      None{}

def sent_is(ok: Bool, +t: M.Timing, +ob: Order2, +tk: B.Tick, +s: U32, +sf: U32, +w: G.Work) -> {G.sent(ok, parts(t, ob, s, sf), tk, Some{2n}, Game.South{}, B.From{4n, True{}, False{}, False{}, False{}, False{}}, 1n, w) == given_if(ok, G.hand(3n, parts(t, ob, s, sf), tk, Some{2n}, G.part_at(parts(t, ob, s, sf), Some{2n}), G.cell_at(G.cells_of(w), Some{2n}), Game.South{}, B.From{4n, True{}, False{}, False{}, False{}, False{}}, 1n, w)) : Maybe<&2, G.Work>}:
  match ok:
    case True{}:
      {==}
    case False{}:
      {==}

# The sorter with the answers of both.
def given(+c0: Bool, +c1: Bool, +t: M.Timing, +ob: Order2, +tk: B.Tick, +s: U32, +sf: U32, +b: Bool, +w: G.Work) -> Maybe<&2, G.Work>:
  +pick = {B.split(Game.West{}, c0, Game.East{}, c1, Game.South{}, b) : B.Pick}
  given_if(B.going(pick), onto(pick, Game.South{}, B.From{4n, True{}, False{}, False{}, False{}, False{}}, 1n, t, ob, tk, s, sf, b, w))

def gives_by(c0: Bool, c1: Bool, +t: M.Timing, +ob: Order2, +tk: B.Tick, +s: U32, +sf: U32, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, b: Bool, +r: P.Ride, +low4: U32, +n4: Nat, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat, +rest: +List<Nat>, +done: +List<Nat>, +sold: Nat, +e0: {room(a0) == c0 : Bool}, +e1: {room(a1) == c1 : Bool}) ->
    {given(c0, c1, t, ob, tk, s, sf, b, G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}}) == after(goes(c0, c1, b), a0, m0, p0, t0, a1, m1, p1, t1, r, low4, n4, u, low5, n5, n6, rest, done, sold) : Maybe<&2, G.Work>}:
  match c0 c1 b:
    case True{} True{} False{}:
      to_left(True{}, a0, m0, p0, t0, a1, m1, p1, t1, False{}, r, low4, n4, u, low5, n5, n6, rest, done, sold, e0)
    case True{} True{} True{}:
      to_right(False{}, a0, m0, p0, t0, a1, m1, p1, t1, True{}, r, low4, n4, u, low5, n5, n6, rest, done, sold, e1)
    case True{} False{} +b:
      to_left(b, a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, rest, done, sold, e0)
    case False{} True{} +b:
      to_right(b, a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, rest, done, sold, e1)
    case False{} False{} b:
      {==}

def gives(+c0: Bool, +c1: Bool, +t: M.Timing, +ob: Order2, +tk: B.Tick, +s: U32, +sf: U32, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +r: P.Ride, +low4: U32, +n4: Nat, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat, +rest: +List<Nat>, +done: +List<Nat>, +sold: Nat, +e0: {room(a0) == c0 : Bool}, +e1: {room(a1) == c1 : Bool}) ->
    {G.exits(True{}, parts(t, ob, s, sf), tk, B.Lane{4n, Some{2n}, Game.South{}}, 1n, G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}}) == after(goes(c0, c1, b), a0, m0, p0, t0, a1, m1, p1, t1, r, low4, n4, u, low5, n5, n6, rest, done, sold) : Maybe<&2, G.Work>}:
  +ok = {G.accepts(3n, parts(t, ob, s, sf), cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), Some{2n}, G.part_at(parts(t, ob, s, sf), Some{2n}), G.cell_at(cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), Some{2n}), Game.South{}, B.From{4n, True{}, False{}, False{}, False{}, False{}}, 1n) : Bool}
  +w = {G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}} : G.Work}
  %Equal.sym(Maybe<&2, G.Work>, G.sent(ok, parts(t, ob, s, sf), tk, Some{2n}, Game.South{}, B.From{4n, True{}, False{}, False{}, False{}, False{}}, 1n, w), given_if(ok, G.hand(3n, parts(t, ob, s, sf), tk, Some{2n}, G.part_at(parts(t, ob, s, sf), Some{2n}), G.cell_at(G.cells_of(w), Some{2n}), Game.South{}, B.From{4n, True{}, False{}, False{}, False{}, False{}}, 1n, w)), sent_is(ok, t, ob, tk, s, sf, w)) : {_ == after(goes(c0, c1, b), a0, m0, p0, t0, a1, m1, p1, t1, r, low4, n4, u, low5, n5, n6, rest, done, sold) : Maybe<&2, G.Work>}
  %Equal.sym(Bool, G.taken(G.guard(room(a0), crusher(1n+a0, m0, p0, t0))), c0, Equal.trans(Bool, G.taken(G.guard(room(a0), crusher(1n+a0, m0, p0, t0))), room(a0), c0, guard_is(room(a0), crusher(1n+a0, m0, p0, t0)), e0)) :
    {given(_, G.taken(G.guard(room(a1), crusher(1n+a1, m1, p1, t1))), t, ob, tk, s, sf, b, G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}}) == after(goes(c0, c1, b), a0, m0, p0, t0, a1, m1, p1, t1, r, low4, n4, u, low5, n5, n6, rest, done, sold) : Maybe<&2, G.Work>}
  %Equal.sym(Bool, G.taken(G.guard(room(a1), crusher(1n+a1, m1, p1, t1))), c1, Equal.trans(Bool, G.taken(G.guard(room(a1), crusher(1n+a1, m1, p1, t1))), room(a1), c1, guard_is(room(a1), crusher(1n+a1, m1, p1, t1)), e1)) :
    {given(c0, _, t, ob, tk, s, sf, b, G.Work{cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), done, rest, sold, False{}, False{}}) == after(goes(c0, c1, b), a0, m0, p0, t0, a1, m1, p1, t1, r, low4, n4, u, low5, n5, n6, rest, done, sold) : Maybe<&2, G.Work>}
  gives_by(c0, c1, t, ob, tk, s, sf, a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, rest, done, sold, e0, e1)
