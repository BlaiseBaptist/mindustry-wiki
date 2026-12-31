import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Machine.bend as M
import ./PyraLine.bend as Li
import ./Rate.bend as R
import ./Timing.bend as T

# The 4x2 for one phase weaver on the tick model of GenBlocks.bend.
#
#     T W W N      C  conveyor pointing east: left the thorium inlet, right the outlet
#     C W W C      T  titanium conveyor pointing east: the sand inlet
#
# Blocks: 0 weaver, 1 thorium belt, 2 sand belt, 3 outlet belt, 4 node, 5 and 6
# the belts that the supply of sand and of thorium stands on, 7 the sink behind
# the outlet. Items: 0 sand, 1 thorium, 2 phase fabric.

# ---- The state in short ----

# A belt with items of one kind: their places, the last item's place at the last visit, idle visits.
type Bt is Data:
  Bt{b: Li.Pos, low: U32, nap: Nat}

def belt(+i: Nat, x: Bt) -> G.Cell:
  match x:
    case Bt{b, low, nap}:
      G.Belt{Li.load(i, b), low, nap}

# The weaver: sand and thorium, the craft's progress, the turn.
type Mx is Data:
  Mx{a: Nat, s: Nat, p: U32, tn: Nat}

def mix(x: Mx) -> G.Cell:
  match x:
    case Mx{a, s, p, tn}:
      G.Craft{Rs.phase_weaver(), [a, s, 0n], p, tn}

def bare(nap: Nat) -> G.Cell:
  G.Belt{G.Empty{}, M.one(), nap}

# S: thorium belt, O: outlet belt, L: sand belt.
def cells(m: Mx, S: Bt, O: Bt, L: Bt, x: Nat, y: Nat) -> +List<G.Cell>:
  [mix(m), belt(1n, S), belt(0n, L), belt(2n, O), G.Still{}, bare(x), bare(y), G.Still{}]

def work(m: Mx, S: Bt, O: Bt, L: Bt, x: Nat, y: Nat, done: +List<Nat>, todo: +List<Nat>, sold: Nat) -> G.Work:
  G.Work{cells(m, S, O, L, x, y), done, todo, sold, False{}, False{}}

def slow() -> U32:
  18790482

def quick() -> U32:
  43003360

# late, gain, full: the timing's craft clock. near: the weaver's neighbours in the order of the luck.
def parts(late: Bool, gain: U32, full: U32, near: +List<B.Way>) -> +List<G.Part>:
  [G.Oven{True{}, late, gain, full, near},
   G.Track{slow(), False{}, Game.East{}, Some{0n}, False{}},
   G.Track{quick(), False{}, Game.East{}, Some{0n}, False{}},
   G.Track{slow(), False{}, Game.East{}, Some{7n}, False{}},
   G.Fixed{},
   G.Track{slow(), False{}, Game.East{}, Some{2n}, True{}},
   G.Track{slow(), False{}, Game.East{}, Some{1n}, True{}},
   G.Sink{2n}]

def lane(i: Nat, front: Nat, rot: Game.Rot) -> B.Lane:
  B.Lane{i, Some{front}, rot}

# ---- What the weaver takes ----

def gave(ok: Bool, w: G.Work) -> Maybe<&2, G.Work>:
  match ok:
    case True{}:
      Some{w}
    case False{}:
      None{}

def offer_thorium.at(room: Bool, +a: Nat, +s: Nat, +p: U32, +tn: Nat, +S: Bt, +O: Bt, +L: Bt, +x: Nat, +y: Nat, +late: Bool, +gain: U32, +full: U32, +near: +List<B.Way>, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +e: {Nat.is_lt(s, 30n) == room : Bool}) ->
    {Li.offer(1n, parts(late, gain, full, near), t, lane(1n, 0n, Game.East{}), work(Mx{a, s, p, tn}, S, O, L, x, y, done, todo, sold)) == gave(room, work(Mx{a, 1n+s, p, tn}, S, O, L, x, y, done, todo, sold)) : Maybe<&2, G.Work>}:
  match room:
    case True{}:
      %Equal.sym(Bool, Nat.is_lt(s, 30n), True{}, e) :
        {G.sent(G.taken(G.guard(_, G.Craft{Rs.phase_weaver(), [a, 1n+s, 0n], p, tn})), parts(late, gain, full, near), t, Some{0n}, Game.East{}, B.From{1n, True{}, False{}, False{}, False{}, False{}}, 1n, work(Mx{a, s, p, tn}, S, O, L, x, y, done, todo, sold)) == Some{work(Mx{a, 1n+s, p, tn}, S, O, L, x, y, done, todo, sold)} : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s, 30n), True{}, e) :
        {Some{G.stored(G.guard(_, G.Craft{Rs.phase_weaver(), [a, 1n+s, 0n], p, tn}), False{}, Some{0n}, work(Mx{a, s, p, tn}, S, O, L, x, y, done, todo, sold))} == Some{work(Mx{a, 1n+s, p, tn}, S, O, L, x, y, done, todo, sold)} : Maybe<&2, G.Work>}
      {==}
    case False{}:
      %Equal.sym(Bool, Nat.is_lt(s, 30n), False{}, e) :
        {G.sent(G.taken(G.guard(_, G.Craft{Rs.phase_weaver(), [a, 1n+s, 0n], p, tn})), parts(late, gain, full, near), t, Some{0n}, Game.East{}, B.From{1n, True{}, False{}, False{}, False{}, False{}}, 1n, work(Mx{a, s, p, tn}, S, O, L, x, y, done, todo, sold)) == None{} : Maybe<&2, G.Work>}
      {==}

def offer_sand.at(room: Bool, +a: Nat, +s: Nat, +p: U32, +tn: Nat, +S: Bt, +O: Bt, +L: Bt, +x: Nat, +y: Nat, +late: Bool, +gain: U32, +full: U32, +near: +List<B.Way>, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +e: {Nat.is_lt(a, 30n) == room : Bool}) ->
    {Li.offer(0n, parts(late, gain, full, near), t, lane(2n, 0n, Game.East{}), work(Mx{a, s, p, tn}, S, O, L, x, y, done, todo, sold)) == gave(room, work(Mx{1n+a, s, p, tn}, S, O, L, x, y, done, todo, sold)) : Maybe<&2, G.Work>}:
  match room:
    case True{}:
      %Equal.sym(Bool, Nat.is_lt(a, 30n), True{}, e) :
        {G.sent(G.taken(G.guard(_, G.Craft{Rs.phase_weaver(), [1n+a, s, 0n], p, tn})), parts(late, gain, full, near), t, Some{0n}, Game.East{}, B.From{2n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Mx{a, s, p, tn}, S, O, L, x, y, done, todo, sold)) == Some{work(Mx{1n+a, s, p, tn}, S, O, L, x, y, done, todo, sold)} : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a, 30n), True{}, e) :
        {Some{G.stored(G.guard(_, G.Craft{Rs.phase_weaver(), [1n+a, s, 0n], p, tn}), False{}, Some{0n}, work(Mx{a, s, p, tn}, S, O, L, x, y, done, todo, sold))} == Some{work(Mx{1n+a, s, p, tn}, S, O, L, x, y, done, todo, sold)} : Maybe<&2, G.Work>}
      {==}
    case False{}:
      %Equal.sym(Bool, Nat.is_lt(a, 30n), False{}, e) :
        {G.sent(G.taken(G.guard(_, G.Craft{Rs.phase_weaver(), [1n+a, s, 0n], p, tn})), parts(late, gain, full, near), t, Some{0n}, Game.East{}, B.From{2n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Mx{a, s, p, tn}, S, O, L, x, y, done, todo, sold)) == None{} : Maybe<&2, G.Work>}
      {==}

