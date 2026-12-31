import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Machine.bend as M
import ./PyraLine.bend as Li
import ./PyraOne.bend as On
import ./Timing.bend as T

# The 4x2 for one blast mixer on the tick model of GenBlocks.bend.
#
#     C M M N      C  conveyor pointing east: left the inlets for pyratite (top) and
#     C M M C         spore pods (bottom), right the outlet. N  power node
#
# Blocks: 0 mixer, 1 spore belt, 2 pyratite belt, 3 outlet belt, 4 node, 5 and 6
# the belts that the supply stands on, 7 the sink behind the outlet.
# Items: 0 spore pod, 1 blast compound, 2 pyratite.
# Belts in short (On.Bt) are those of PyraOne.bend.

# The mixer: spore pods and pyratite, the craft's progress, the turn.
type Mx is Data:
  Mx{s: Nat, c: Nat, p: U32, tn: Nat}

def mix(x: Mx) -> G.Cell:
  match x:
    case Mx{s, c, p, tn}:
      G.Craft{Rs.blast_mixer(), [s, 0n, c], p, tn}

def cells(m: Mx, S: On.Bt, C: On.Bt, O: On.Bt, x: Nat, y: Nat) -> +List<G.Cell>:
  [mix(m), On.belt(0n, S), On.belt(2n, C), On.belt(1n, O), G.Still{}, On.bare(x), On.bare(y), G.Still{}]

def work(m: Mx, S: On.Bt, C: On.Bt, O: On.Bt, x: Nat, y: Nat, done: +List<Nat>, todo: +List<Nat>, sold: Nat) -> G.Work:
  G.Work{cells(m, S, C, O, x, y), done, todo, sold, False{}, False{}}

# late, gain, full: the timing's craft clock. near: the mixer's neighbours in the order of the luck.
def parts(late: Bool, gain: U32, full: U32, near: +List<B.Way>) -> +List<G.Part>:
  [G.Oven{True{}, late, gain, full, near},
   G.Track{On.slow(), False{}, Game.East{}, Some{0n}, False{}},
   G.Track{On.slow(), False{}, Game.East{}, Some{0n}, False{}},
   G.Track{On.slow(), False{}, Game.East{}, Some{7n}, False{}},
   G.Fixed{},
   G.Track{On.slow(), False{}, Game.East{}, Some{1n}, True{}},
   G.Track{On.slow(), False{}, Game.East{}, Some{2n}, True{}},
   G.Sink{1n}]

# ---- What the mixer takes ----

def offer_spore.at(room: Bool, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +late: Bool, +gain: U32, +full: U32, +near: +List<B.Way>, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +e: {Nat.is_lt(s, 10n) == room : Bool}) ->
    {Li.offer(0n, parts(late, gain, full, near), t, On.lane(1n, 0n, Game.East{}), work(Mx{s, c, p, tn}, S, C, O, x, y, done, todo, sold)) == On.gave(room, work(Mx{1n+s, c, p, tn}, S, C, O, x, y, done, todo, sold)) : Maybe<&2, G.Work>}:
  match room:
    case True{}:
      %Equal.sym(Bool, Nat.is_lt(s, 10n), True{}, e) :
        {G.sent(G.taken(G.guard(_, G.Craft{Rs.blast_mixer(), [1n+s, 0n, c], p, tn})), parts(late, gain, full, near), t, Some{0n}, Game.East{}, B.From{1n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Mx{s, c, p, tn}, S, C, O, x, y, done, todo, sold)) == Some{work(Mx{1n+s, c, p, tn}, S, C, O, x, y, done, todo, sold)} : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s, 10n), True{}, e) :
        {Some{G.stored(G.guard(_, G.Craft{Rs.blast_mixer(), [1n+s, 0n, c], p, tn}), False{}, Some{0n}, work(Mx{s, c, p, tn}, S, C, O, x, y, done, todo, sold))} == Some{work(Mx{1n+s, c, p, tn}, S, C, O, x, y, done, todo, sold)} : Maybe<&2, G.Work>}
      {==}
    case False{}:
      %Equal.sym(Bool, Nat.is_lt(s, 10n), False{}, e) :
        {G.sent(G.taken(G.guard(_, G.Craft{Rs.blast_mixer(), [1n+s, 0n, c], p, tn})), parts(late, gain, full, near), t, Some{0n}, Game.East{}, B.From{1n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Mx{s, c, p, tn}, S, C, O, x, y, done, todo, sold)) == None{} : Maybe<&2, G.Work>}
      {==}

def offer_pyra.at(room: Bool, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +late: Bool, +gain: U32, +full: U32, +near: +List<B.Way>, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +e: {Nat.is_lt(c, 10n) == room : Bool}) ->
    {Li.offer(2n, parts(late, gain, full, near), t, On.lane(2n, 0n, Game.East{}), work(Mx{s, c, p, tn}, S, C, O, x, y, done, todo, sold)) == On.gave(room, work(Mx{s, 1n+c, p, tn}, S, C, O, x, y, done, todo, sold)) : Maybe<&2, G.Work>}:
  match room:
    case True{}:
      %Equal.sym(Bool, Nat.is_lt(c, 10n), True{}, e) :
        {G.sent(G.taken(G.guard(_, G.Craft{Rs.blast_mixer(), [s, 0n, 1n+c], p, tn})), parts(late, gain, full, near), t, Some{0n}, Game.East{}, B.From{2n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Mx{s, c, p, tn}, S, C, O, x, y, done, todo, sold)) == Some{work(Mx{s, 1n+c, p, tn}, S, C, O, x, y, done, todo, sold)} : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(c, 10n), True{}, e) :
        {Some{G.stored(G.guard(_, G.Craft{Rs.blast_mixer(), [s, 0n, 1n+c], p, tn}), False{}, Some{0n}, work(Mx{s, c, p, tn}, S, C, O, x, y, done, todo, sold))} == Some{work(Mx{s, 1n+c, p, tn}, S, C, O, x, y, done, todo, sold)} : Maybe<&2, G.Work>}
      {==}
    case False{}:
      %Equal.sym(Bool, Nat.is_lt(c, 10n), False{}, e) :
        {G.sent(G.taken(G.guard(_, G.Craft{Rs.blast_mixer(), [s, 0n, 1n+c], p, tn})), parts(late, gain, full, near), t, Some{0n}, Game.East{}, B.From{2n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Mx{s, c, p, tn}, S, C, O, x, y, done, todo, sold)) == None{} : Maybe<&2, G.Work>}
      {==}

