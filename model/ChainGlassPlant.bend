import Base
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./PyraGate.bend as Ga
import ./PyraLine.bend as Li
import ./PyraOne.bend as On

# The 4x2 that makes metaglass from lead and scrap, on the tick model of GenBlocks.bend.
#
#     P B B N      P  pulverizer.  B  kiln.  N  power node
#     I B B D      I  inverted sorter for lead: scrap comes from the south, metaglass leaves west
#                  D  sorter for lead, which comes from the east
#
# Blocks: 0 P, 1 B, 2 I, 3 D, 4 N; outside 5 and 6 the titanium belts for scrap and lead, 7 the
# outlet belt, 8 and 9 the belts that the supply stands on, 10 the sink.
# Items: 0 lead, 1 metaglass, 2 sand, 3 scrap. Belts in short (On.Bt) are those of PyraOne.bend.
# Written by explore/chains2/gen/gen_plant.py.

# P: scrap, sand that waits, the craft's progress, the turn.
type Mp is Data:
  Mp{q: Nat, y: Nat, p: U32, tn: Nat}

# B: lead, sand.
type Mb is Data:
  Mb{a: Nat, e: Nat, p: U32, tn: Nat}

def mix_p(x: Mp) -> G.Cell:
  match x:
    case Mp{q, y, p, tn}:
      G.Craft{Rs.pulverizer_in_metaglass_from_scrap(), [0n, 0n, y, q], p, tn}

def mix_b(x: Mb) -> G.Cell:
  match x:
    case Mb{a, e, p, tn}:
      G.Craft{Rs.kiln_in_metaglass_from_scrap(), [a, 0n, e, 0n], p, tn}

def still() -> G.Cell:
  G.Flips{False{}, False{}, False{}, False{}}

def cells(mp: Mp, mb: Mb, L: On.Bt, D: On.Bt, O: On.Bt, x0: Nat, x1: Nat) -> +List<G.Cell>:
  [mix_p(mp), mix_b(mb), still(), still(), G.Still{}, On.belt(3n, L), On.belt(0n, D), On.belt(1n, O), On.bare(x0), On.bare(x1), G.Still{}]

def work(mp: Mp, mb: Mb, L: On.Bt, D: On.Bt, O: On.Bt, x0: Nat, x1: Nat, done: +List<Nat>, todo: +List<Nat>, sold: Nat) -> G.Work:
  G.Work{cells(mp, mb, L, D, O, x0, x1), done, todo, sold, False{}, False{}}

# late; gP, fP and gB, fB: the clocks of P and B for the timing. nearP, nearB: their neighbours in the order of the luck.
def parts(late: Bool, gP: U32, fP: U32, gB: U32, fB: U32, nearP: +List<B.Way>, nearB: +List<B.Way>) -> +List<G.Part>:
  +l = {late : Bool}
  [G.Oven{True{}, l, gP, fP, nearP},
   G.Oven{True{}, l, gB, fB, nearB},
   G.Gate{B.Invert{}, Some{0n}, On.four(Some{1n}, Some{0n}, Some{7n}, Some{5n})},
   G.Gate{B.Sort{}, Some{0n}, On.four(Some{6n}, Some{4n}, Some{1n}, None{})},
   G.Fixed{},
   G.Track{On.quick(), False{}, Game.North{}, Some{2n}, False{}},
   G.Track{On.quick(), False{}, Game.West{}, Some{3n}, False{}},
   G.Track{On.slow(), False{}, Game.West{}, Some{10n}, False{}},
   G.Track{On.slow(), False{}, Game.North{}, Some{5n}, True{}},
   G.Track{On.slow(), False{}, Game.West{}, Some{6n}, True{}},
   G.Sink{1n}]

# ---- What the machines take from the belts ----

def offer_L(room: Bool, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +late: Bool, +gP: U32, +fP: U32, +gB: U32, +fB: U32, +nearP: +List<B.Way>, +nearB: +List<B.Way>, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +ee: {Nat.is_lt(q, 10n) == room : Bool}) ->
    {Li.offer(3n, parts(late, gP, fP, gB, fB, nearP, nearB), t, On.lane(5n, 2n, Game.North{}), work(Mp{q, y, pP, tP}, Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)) == On.gave(room, work(Mp{1n+q, y, pP, tP}, Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)) : Maybe<&2, G.Work>}:
  match room:
    case True{}:
      %Equal.sym(Maybe<&2, G.Work>, Li.offer(3n, parts(late, gP, fP, gB, fB, nearP, nearB), t, On.lane(5n, 2n, Game.North{}), work(Mp{q, y, pP, tP}, Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)), Ga.via(B.Go{Game.North{}, None{}}, parts(late, gP, fP, gB, fB, nearP, nearB), t, 2n, B.Invert{}, On.four(Some{1n}, Some{0n}, Some{7n}, Some{5n}), B.Sides{False{}, False{}, False{}, False{}}, Game.North{}, B.From{5n, True{}, False{}, False{}, False{}, False{}}, 3n, work(Mp{q, y, pP, tP}, Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)), Ga.gate_gives(B.Sides{False{}, False{}, False{}, False{}}, B.Go{Game.North{}, None{}}, parts(late, gP, fP, gB, fB, nearP, nearB), t, 2n, B.Invert{}, Some{0n}, On.four(Some{1n}, Some{0n}, Some{7n}, Some{5n}), Game.North{}, B.From{5n, True{}, False{}, False{}, False{}, False{}}, 3n, work(Mp{q, y, pP, tP}, Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold), (%Equal.sym(Bool, Nat.is_lt(q, 10n), True{}, ee) : {B.or_front(B.Stay{}, G.taken(G.guard(_, G.Craft{Rs.pulverizer_in_metaglass_from_scrap(), [0n, 0n, y, 1n+q], pP, tP})), Game.North{}) == B.Go{Game.North{}, None{}} : B.Pick}; {==}), {==}, {==}, {==})) :
        {_ == Some{work(Mp{1n+q, y, pP, tP}, Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)} : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(q, 10n), True{}, ee) :
        {Some{G.stored(G.guard(_, G.Craft{Rs.pulverizer_in_metaglass_from_scrap(), [0n, 0n, y, 1n+q], pP, tP}), False{}, Some{0n}, work(Mp{q, y, pP, tP}, Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold))} == Some{work(Mp{1n+q, y, pP, tP}, Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)} : Maybe<&2, G.Work>}
      {==}
    case False{}:
      Ga.gate_gives(B.Sides{False{}, False{}, False{}, False{}}, B.Stay{}, parts(late, gP, fP, gB, fB, nearP, nearB), t, 2n, B.Invert{}, Some{0n}, On.four(Some{1n}, Some{0n}, Some{7n}, Some{5n}), Game.North{}, B.From{5n, True{}, False{}, False{}, False{}, False{}}, 3n, work(Mp{q, y, pP, tP}, Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold), (%Equal.sym(Bool, Nat.is_lt(q, 10n), False{}, ee) : {B.or_front(B.Stay{}, G.taken(G.guard(_, G.Craft{Rs.pulverizer_in_metaglass_from_scrap(), [0n, 0n, y, 1n+q], pP, tP})), Game.North{}) == B.Stay{} : B.Pick}; {==}), {==}, {==}, {==})

def offer_D(room: Bool, +q: Nat, +y: Nat, +pP: U32, +tP: Nat, +a: Nat, +e: Nat, +pB: U32, +tB: Nat, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +late: Bool, +gP: U32, +fP: U32, +gB: U32, +fB: U32, +nearP: +List<B.Way>, +nearB: +List<B.Way>, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +ee: {Nat.is_lt(a, 10n) == room : Bool}) ->
    {Li.offer(0n, parts(late, gP, fP, gB, fB, nearP, nearB), t, On.lane(6n, 3n, Game.West{}), work(Mp{q, y, pP, tP}, Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)) == On.gave(room, work(Mp{q, y, pP, tP}, Mb{1n+a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)) : Maybe<&2, G.Work>}:
  match room:
    case True{}:
      %Equal.sym(Maybe<&2, G.Work>, Li.offer(0n, parts(late, gP, fP, gB, fB, nearP, nearB), t, On.lane(6n, 3n, Game.West{}), work(Mp{q, y, pP, tP}, Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)), Ga.via(B.Go{Game.West{}, None{}}, parts(late, gP, fP, gB, fB, nearP, nearB), t, 3n, B.Sort{}, On.four(Some{6n}, Some{4n}, Some{1n}, None{}), B.Sides{False{}, False{}, False{}, False{}}, Game.West{}, B.From{6n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Mp{q, y, pP, tP}, Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)), Ga.gate_gives(B.Sides{False{}, False{}, False{}, False{}}, B.Go{Game.West{}, None{}}, parts(late, gP, fP, gB, fB, nearP, nearB), t, 3n, B.Sort{}, Some{0n}, On.four(Some{6n}, Some{4n}, Some{1n}, None{}), Game.West{}, B.From{6n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Mp{q, y, pP, tP}, Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold), (%Equal.sym(Bool, Nat.is_lt(a, 10n), True{}, ee) : {B.or_front(B.Stay{}, G.taken(G.guard(_, G.Craft{Rs.kiln_in_metaglass_from_scrap(), [1n+a, 0n, e, 0n], pB, tB})), Game.West{}) == B.Go{Game.West{}, None{}} : B.Pick}; {==}), {==}, {==}, {==})) :
        {_ == Some{work(Mp{q, y, pP, tP}, Mb{1n+a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)} : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a, 10n), True{}, ee) :
        {Some{G.stored(G.guard(_, G.Craft{Rs.kiln_in_metaglass_from_scrap(), [1n+a, 0n, e, 0n], pB, tB}), False{}, Some{1n}, work(Mp{q, y, pP, tP}, Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold))} == Some{work(Mp{q, y, pP, tP}, Mb{1n+a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold)} : Maybe<&2, G.Work>}
      {==}
    case False{}:
      Ga.gate_gives(B.Sides{False{}, False{}, False{}, False{}}, B.Stay{}, parts(late, gP, fP, gB, fB, nearP, nearB), t, 3n, B.Sort{}, Some{0n}, On.four(Some{6n}, Some{4n}, Some{1n}, None{}), Game.West{}, B.From{6n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Mp{q, y, pP, tP}, Mb{a, e, pB, tB}, L, D, O, x0, x1, done, todo, sold), (%Equal.sym(Bool, Nat.is_lt(a, 10n), False{}, ee) : {B.or_front(B.Stay{}, G.taken(G.guard(_, G.Craft{Rs.kiln_in_metaglass_from_scrap(), [1n+a, 0n, e, 0n], pB, tB})), Game.West{}) == B.Stay{} : B.Pick}; {==}), {==}, {==}, {==})
