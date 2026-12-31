import Base
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenWetRecipes.bend as Ws
import ./Machine.bend as M
import ./PyraGate.bend as Ga
import ./PyraLine.bend as Li

# The 3x4 for one multi-press (tests/model/multi-press.bend) on the tick model of
# GenBlocks.bend, in short form, and what the sorter does with a coal and a graphite.
#
#     S N w      S  sorter for coal: coal comes in from the north, graphite leaves to the west
#     M M M      N  node, w  conduit (not in the item model)
#
# Blocks: 0 press, 1 sorter, 2 node, 3 the titanium belt outside that brings
# coal, 4 the conveyor outside that takes graphite, 5 the belt the supply stands
# on, 6 the sink. Items: 0 graphite, 1 coal.

def quick() -> U32:
  43003360

def slow() -> U32:
  18790482

# A belt with items of one kind: their places, the last item's place at the last visit, idle visits.
type Bt is Data:
  Bt{b: Li.Pos, low: U32, nap: Nat}

def belt(+i: Nat, x: Bt) -> G.Cell:
  match x:
    case Bt{b, low, nap}:
      G.Belt{Li.load(i, b), low, nap}

# a: coal in the press. It never holds graphite.
def cells(a: Nat, p: U32, tn: Nat, I: Bt, O: Bt, z: Nat) -> +List<G.Cell>:
  [G.Craft{Ws.multi_press(), [0n, a], p, tn}, G.Flips{False{}, False{}, False{}, False{}}, G.Still{}, belt(1n, I), belt(0n, O), G.Belt{G.Empty{}, M.one(), z}, G.Still{}]

def work(a: Nat, p: U32, tn: Nat, I: Bt, O: Bt, z: Nat, done: +List<Nat>, todo: +List<Nat>, sold: Nat) -> G.Work:
  G.Work{cells(a, p, tn, I, O, z), done, todo, sold, False{}, False{}}

def four(e: Maybe<&2, Nat>, n: Maybe<&2, Nat>, w: Maybe<&2, Nat>, s: Maybe<&2, Nat>) -> B.Four:
  B.Four{e, n, w, s}

def round() -> B.Four:
  four(Some{2n}, Some{3n}, Some{4n}, Some{0n})

def flat() -> B.Sides:
  B.Sides{False{}, False{}, False{}, False{}}

# late, gain, full: the timing's craft clock. near: the press's neighbours in the order of the luck.
def parts(late: Bool, gain: U32, full: U32, near: +List<B.Way>) -> +List<G.Part>:
  [G.Oven{True{}, late, gain, full, near}, G.Gate{B.Sort{}, Some{1n}, round()}, G.Fixed{}, G.Track{quick(), False{}, Game.South{}, Some{1n}, False{}},
   G.Track{slow(), False{}, Game.West{}, Some{6n}, False{}}, G.Track{slow(), False{}, Game.South{}, Some{3n}, True{}}, G.Sink{0n}]

def gave(ok: Bool, w: G.Work) -> Maybe<&2, G.Work>:
  match ok:
    case True{}:
      Some{w}
    case False{}:
      None{}

# ---- A coal from the belt ----

def from3() -> B.From:
  B.From{3n, True{}, False{}, False{}, False{}, False{}}

def go_south(+late: Bool, +gain: U32, +full: U32, +near: +List<B.Way>, +t: B.Tick, +w: G.Work) -> G.Work:
  Ga.pass(parts(late, gain, full, near), t, 1n, B.Sort{}, round(), flat(), Game.South{}, from3(), 1n, w, B.Go{Game.South{}, None{}})

def pick_coal(room: Bool) -> B.Pick:
  match room:
    case True{}:
      B.Go{Game.South{}, None{}}
    case False{}:
      B.Stay{}

def coal_pick(room: Bool, +a: Nat, +p: U32, +tn: Nat, +I: Bt, +O: Bt, +z: Nat, +late: Bool, +gain: U32, +full: U32, +near: +List<B.Way>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +e: {Nat.is_lt(a, 20n) == room : Bool}) ->
    {Ga.picked(parts(late, gain, full, near), work(a, p, tn, I, O, z, done, todo, sold), 1n, B.Sort{}, Some{1n}, round(), flat(), Game.South{}, from3(), 1n) == pick_coal(room) : B.Pick}:
  match room:
    case True{}:
      %Equal.sym(Bool, Nat.is_lt(a, 20n), True{}, e) :
        {B.plan(B.Sort{}, True{}, Game.South{}, G.taken(G.guard(_, G.Craft{Ws.multi_press(), [0n, 1n+a], p, tn})),
          Ga.acc(parts(late, gain, full, near), work(a, p, tn, I, O, z, done, todo, sold), 1n, B.Sort{}, round(), from3(), 1n, Game.West{}),
          Ga.acc(parts(late, gain, full, near), work(a, p, tn, I, O, z, done, todo, sold), 1n, B.Sort{}, round(), from3(), 1n, Game.East{}), flat()) == B.Go{Game.South{}, None{}} : B.Pick}
      {==}
    case False{}:
      %Equal.sym(Bool, Nat.is_lt(a, 20n), False{}, e) :
        {B.plan(B.Sort{}, True{}, Game.South{}, G.taken(G.guard(_, G.Craft{Ws.multi_press(), [0n, 1n+a], p, tn})),
          Ga.acc(parts(late, gain, full, near), work(a, p, tn, I, O, z, done, todo, sold), 1n, B.Sort{}, round(), from3(), 1n, Game.West{}),
          Ga.acc(parts(late, gain, full, near), work(a, p, tn, I, O, z, done, todo, sold), 1n, B.Sort{}, round(), from3(), 1n, Game.East{}), flat()) == B.Stay{} : B.Pick}
      {==}

# THE COAL GOES THROUGH THE SORTER INTO THE PRESS while that holds fewer than 20, and is refused otherwise.
law coal_in:
  for room: Bool
  for +a: Nat
  for +p: U32
  for +tn: Nat
  for +I: Bt
  for +O: Bt
  for +z: Nat
  for +late: Bool
  for +gain: U32
  for +full: U32
  for +near: +List<B.Way>
  for +t: B.Tick
  for +done: +List<Nat>
  for +todo: +List<Nat>
  for +sold: Nat
  for +e: {Nat.is_lt(a, 20n) == room : Bool}
  {Li.offer(1n, parts(late, gain, full, near), t, B.Lane{3n, Some{1n}, Game.South{}}, work(a, p, tn, I, O, z, done, todo, sold)) == gave(room, work(1n+a, p, tn, I, O, z, done, todo, sold)) : Maybe<&2, G.Work>}

def coal_in(room, a, p, tn, I, O, z, late, gain, full, near, t, done, todo, sold, e):
  match room:
    case True{}:
      %Equal.sym(Maybe<&2, G.Work>, Li.offer(1n, parts(late, gain, full, near), t, B.Lane{3n, Some{1n}, Game.South{}}, work(a, p, tn, I, O, z, done, todo, sold)), Some{go_south(late, gain, full, near, t, work(a, p, tn, I, O, z, done, todo, sold))},
        Ga.gate_gives(flat(), B.Go{Game.South{}, None{}}, parts(late, gain, full, near), t, 1n, B.Sort{}, Some{1n}, round(), Game.South{}, from3(), 1n, work(a, p, tn, I, O, z, done, todo, sold),
          coal_pick(True{}, a, p, tn, I, O, z, late, gain, full, near, done, todo, sold, e), {==}, {==}, {==})) :
        {_ == Some{work(1n+a, p, tn, I, O, z, done, todo, sold)} : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a, 20n), True{}, e) :
        {Some{G.stored(G.guard(_, G.Craft{Ws.multi_press(), [0n, 1n+a], p, tn}), False{}, Some{0n}, work(a, p, tn, I, O, z, done, todo, sold))} == Some{work(1n+a, p, tn, I, O, z, done, todo, sold)} : Maybe<&2, G.Work>}
      {==}
    case False{}:
      Ga.gate_gives(flat(), B.Stay{}, parts(late, gain, full, near), t, 1n, B.Sort{}, Some{1n}, round(), Game.South{}, from3(), 1n, work(a, p, tn, I, O, z, done, todo, sold),
        coal_pick(False{}, a, p, tn, I, O, z, late, gain, full, near, done, todo, sold, e), {==}, {==}, {==})
