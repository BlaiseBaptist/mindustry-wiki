import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Machine.bend as M
import ./PyraGate.bend as Ga
import ./PyraLine.bend as Li
import ./PyraOne.bend as On
import ./Timing.bend as T

# The 4x3 that makes blast compound with its own pyratite, on the tick model of
# GenBlocks.bend.
#
#     I C N D      I  inverted sorter for coal: coal from the west, lead from the north
#     P P B B      C  conveyor pointing south: sand from the north
#     P P B B      D  sorter for spore pods: they come from the north, blast compound leaves east
#                  N  power node.  P  pyratite mixer.  B  blast mixer
#
# Blocks: 0 P, 1 B, 2 I, 3 C, 4 D, 5 N; outside 6, 7 and 8 the titanium belts for coal, lead
# and spore pods, 9 the outlet belt, 10 to 13 the belts that the supply stands on, 14 the sink.
# Items: 0 lead, 1 sand, 2 coal, 3 spore pod, 4 blast compound, 5 pyratite.
# Belts in short (On.Bt) are those of PyraOne.bend. Written by explore/blast/chain/gen_plant.py.

# P: lead, sand, coal, pyratite that waits, the craft's progress, the turn.
type Mp is Data:
  Mp{a: Nat, s: Nat, c: Nat, y: Nat, p: U32, tn: Nat}

# B: spore pods, pyratite.
type Mb is Data:
  Mb{d: Nat, e: Nat, p: U32, tn: Nat}

def mix_p(x: Mp) -> G.Cell:
  match x:
    case Mp{a, s, c, y, p, tn}:
      G.Craft{Rs.pyratite_mixer_in_blast_from_coal(), [a, s, c, 0n, 0n, y], p, tn}

def mix_b(x: Mb) -> G.Cell:
  match x:
    case Mb{d, e, p, tn}:
      G.Craft{Rs.blast_mixer_in_blast_from_coal(), [0n, 0n, 0n, d, 0n, e], p, tn}

def still() -> G.Cell:
  G.Flips{False{}, False{}, False{}, False{}}

def cells(mp: Mp, mb: Mb, S: On.Bt, K: On.Bt, L: On.Bt, D: On.Bt, O: On.Bt, x0: Nat, x1: Nat, x2: Nat, x3: Nat) -> +List<G.Cell>:
  [mix_p(mp), mix_b(mb), still(), On.belt(1n, S), still(), G.Still{}, On.belt(2n, K), On.belt(0n, L), On.belt(3n, D), On.belt(4n, O), On.bare(x0), On.bare(x1), On.bare(x2), On.bare(x3), G.Still{}]

def work(mp: Mp, mb: Mb, S: On.Bt, K: On.Bt, L: On.Bt, D: On.Bt, O: On.Bt, x0: Nat, x1: Nat, x2: Nat, x3: Nat, done: +List<Nat>, todo: +List<Nat>, sold: Nat) -> G.Work:
  G.Work{cells(mp, mb, S, K, L, D, O, x0, x1, x2, x3), done, todo, sold, False{}, False{}}

# late, gain, full: the timing's craft clock. nearP, nearB: the mixers' neighbours in the order of the luck.
def parts(late: Bool, +gain: U32, +full: U32, nearP: +List<B.Way>, nearB: +List<B.Way>) -> +List<G.Part>:
  +l = {late : Bool}
  [G.Oven{True{}, l, gain, full, nearP},
   G.Oven{True{}, l, gain, full, nearB},
   G.Gate{B.Invert{}, Some{2n}, On.four(Some{3n}, Some{7n}, Some{6n}, Some{0n})},
   G.Track{On.slow(), False{}, Game.South{}, Some{0n}, False{}},
   G.Gate{B.Sort{}, Some{3n}, On.four(Some{9n}, Some{8n}, Some{5n}, Some{1n})},
   G.Fixed{},
   G.Track{On.quick(), False{}, Game.East{}, Some{2n}, False{}},
   G.Track{On.quick(), False{}, Game.South{}, Some{2n}, False{}},
   G.Track{On.quick(), False{}, Game.South{}, Some{4n}, False{}},
   G.Track{On.slow(), False{}, Game.East{}, Some{14n}, False{}},
   G.Track{On.slow(), False{}, Game.East{}, Some{6n}, True{}},
   G.Track{On.slow(), False{}, Game.South{}, Some{7n}, True{}},
   G.Track{On.slow(), False{}, Game.South{}, Some{3n}, True{}},
   G.Track{On.slow(), False{}, Game.South{}, Some{8n}, True{}},
   G.Sink{4n}]

# ---- What the mixers take from the belts ----

def offer_S(room: Bool, +a: Nat, +s: Nat, +c: Nat, +y: Nat, +pP: U32, +tP: Nat, +d: Nat, +e: Nat, +pB: U32, +tB: Nat, +S: On.Bt, +K: On.Bt, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +x2: Nat, +x3: Nat, +late: Bool, +gain: U32, +full: U32, +nearP: +List<B.Way>, +nearB: +List<B.Way>, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +ee: {Nat.is_lt(s, 10n) == room : Bool}) ->
    {Li.offer(1n, parts(late, gain, full, nearP, nearB), t, On.lane(3n, 0n, Game.South{}), work(Mp{a, s, c, y, pP, tP}, Mb{d, e, pB, tB}, S, K, L, D, O, x0, x1, x2, x3, done, todo, sold)) == On.gave(room, work(Mp{a, 1n+s, c, y, pP, tP}, Mb{d, e, pB, tB}, S, K, L, D, O, x0, x1, x2, x3, done, todo, sold)) : Maybe<&2, G.Work>}:
  match room:
    case True{}:
      %Equal.sym(Bool, Nat.is_lt(s, 10n), True{}, ee) :
        {G.sent(G.taken(G.guard(_, G.Craft{Rs.pyratite_mixer_in_blast_from_coal(), [a, 1n+s, c, 0n, 0n, y], pP, tP})), parts(late, gain, full, nearP, nearB), t, Some{0n}, Game.South{}, B.From{3n, True{}, False{}, False{}, False{}, False{}}, 1n, work(Mp{a, s, c, y, pP, tP}, Mb{d, e, pB, tB}, S, K, L, D, O, x0, x1, x2, x3, done, todo, sold)) == Some{work(Mp{a, 1n+s, c, y, pP, tP}, Mb{d, e, pB, tB}, S, K, L, D, O, x0, x1, x2, x3, done, todo, sold)} : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s, 10n), True{}, ee) :
        {Some{G.stored(G.guard(_, G.Craft{Rs.pyratite_mixer_in_blast_from_coal(), [a, 1n+s, c, 0n, 0n, y], pP, tP}), False{}, Some{0n}, work(Mp{a, s, c, y, pP, tP}, Mb{d, e, pB, tB}, S, K, L, D, O, x0, x1, x2, x3, done, todo, sold))} == Some{work(Mp{a, 1n+s, c, y, pP, tP}, Mb{d, e, pB, tB}, S, K, L, D, O, x0, x1, x2, x3, done, todo, sold)} : Maybe<&2, G.Work>}
      {==}
    case False{}:
      %Equal.sym(Bool, Nat.is_lt(s, 10n), False{}, ee) :
        {G.sent(G.taken(G.guard(_, G.Craft{Rs.pyratite_mixer_in_blast_from_coal(), [a, 1n+s, c, 0n, 0n, y], pP, tP})), parts(late, gain, full, nearP, nearB), t, Some{0n}, Game.South{}, B.From{3n, True{}, False{}, False{}, False{}, False{}}, 1n, work(Mp{a, s, c, y, pP, tP}, Mb{d, e, pB, tB}, S, K, L, D, O, x0, x1, x2, x3, done, todo, sold)) == None{} : Maybe<&2, G.Work>}
      {==}

def offer_K(room: Bool, +a: Nat, +s: Nat, +c: Nat, +y: Nat, +pP: U32, +tP: Nat, +d: Nat, +e: Nat, +pB: U32, +tB: Nat, +S: On.Bt, +K: On.Bt, +lb: Li.Pos, +ll: U32, +ln: Nat, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +x2: Nat, +x3: Nat, +late: Bool, +gain: U32, +full: U32, +nearP: +List<B.Way>, +nearB: +List<B.Way>, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +ee: {Nat.is_lt(c, 10n) == room : Bool}) ->
    {Li.offer(2n, parts(late, gain, full, nearP, nearB), t, On.lane(6n, 2n, Game.East{}), work(Mp{a, s, c, y, pP, tP}, Mb{d, e, pB, tB}, S, K, On.Bt{lb, ll, ln}, D, O, x0, x1, x2, x3, done, todo, sold)) == On.gave(room, work(Mp{a, s, 1n+c, y, pP, tP}, Mb{d, e, pB, tB}, S, K, On.Bt{lb, ll, ln}, D, O, x0, x1, x2, x3, done, todo, sold)) : Maybe<&2, G.Work>}:
  match room:
    case True{}:
      %Equal.sym(Maybe<&2, G.Work>, Li.offer(2n, parts(late, gain, full, nearP, nearB), t, On.lane(6n, 2n, Game.East{}), work(Mp{a, s, c, y, pP, tP}, Mb{d, e, pB, tB}, S, K, On.Bt{lb, ll, ln}, D, O, x0, x1, x2, x3, done, todo, sold)), Ga.via(B.Go{Game.South{}, None{}}, parts(late, gain, full, nearP, nearB), t, 2n, B.Invert{}, On.four(Some{3n}, Some{7n}, Some{6n}, Some{0n}), B.Sides{False{}, False{}, False{}, False{}}, Game.East{}, B.From{6n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Mp{a, s, c, y, pP, tP}, Mb{d, e, pB, tB}, S, K, On.Bt{lb, ll, ln}, D, O, x0, x1, x2, x3, done, todo, sold)), Ga.gate_gives(B.Sides{False{}, False{}, False{}, False{}}, B.Go{Game.South{}, None{}}, parts(late, gain, full, nearP, nearB), t, 2n, B.Invert{}, Some{2n}, On.four(Some{3n}, Some{7n}, Some{6n}, Some{0n}), Game.East{}, B.From{6n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Mp{a, s, c, y, pP, tP}, Mb{d, e, pB, tB}, S, K, On.Bt{lb, ll, ln}, D, O, x0, x1, x2, x3, done, todo, sold), (%Equal.sym(Bool, Nat.is_lt(c, 10n), True{}, ee) : {B.split(Game.South{}, G.taken(G.guard(_, G.Craft{Rs.pyratite_mixer_in_blast_from_coal(), [a, s, 1n+c, 0n, 0n, y], pP, tP})), Game.North{}, False{}, Game.East{}, False{}) == B.Go{Game.South{}, None{}} : B.Pick}; {==}), {==}, {==}, {==})) :
        {_ == Some{work(Mp{a, s, 1n+c, y, pP, tP}, Mb{d, e, pB, tB}, S, K, On.Bt{lb, ll, ln}, D, O, x0, x1, x2, x3, done, todo, sold)} : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(c, 10n), True{}, ee) :
        {Some{G.stored(G.guard(_, G.Craft{Rs.pyratite_mixer_in_blast_from_coal(), [a, s, 1n+c, 0n, 0n, y], pP, tP}), False{}, Some{0n}, work(Mp{a, s, c, y, pP, tP}, Mb{d, e, pB, tB}, S, K, On.Bt{lb, ll, ln}, D, O, x0, x1, x2, x3, done, todo, sold))} == Some{work(Mp{a, s, 1n+c, y, pP, tP}, Mb{d, e, pB, tB}, S, K, On.Bt{lb, ll, ln}, D, O, x0, x1, x2, x3, done, todo, sold)} : Maybe<&2, G.Work>}
      {==}
    case False{}:
      Ga.gate_gives(B.Sides{False{}, False{}, False{}, False{}}, B.Stay{}, parts(late, gain, full, nearP, nearB), t, 2n, B.Invert{}, Some{2n}, On.four(Some{3n}, Some{7n}, Some{6n}, Some{0n}), Game.East{}, B.From{6n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Mp{a, s, c, y, pP, tP}, Mb{d, e, pB, tB}, S, K, On.Bt{lb, ll, ln}, D, O, x0, x1, x2, x3, done, todo, sold), (%Equal.sym(Bool, Nat.is_lt(c, 10n), False{}, ee) : {B.split(Game.South{}, G.taken(G.guard(_, G.Craft{Rs.pyratite_mixer_in_blast_from_coal(), [a, s, 1n+c, 0n, 0n, y], pP, tP})), Game.North{}, False{}, Game.East{}, False{}) == B.Stay{} : B.Pick}; {==}), {==}, {==}, {==})

def offer_L(room: Bool, +a: Nat, +s: Nat, +c: Nat, +y: Nat, +pP: U32, +tP: Nat, +d: Nat, +e: Nat, +pB: U32, +tB: Nat, +S: On.Bt, +K: On.Bt, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +x2: Nat, +x3: Nat, +late: Bool, +gain: U32, +full: U32, +nearP: +List<B.Way>, +nearB: +List<B.Way>, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +ee: {Nat.is_lt(a, 10n) == room : Bool}) ->
    {Li.offer(0n, parts(late, gain, full, nearP, nearB), t, On.lane(7n, 2n, Game.South{}), work(Mp{a, s, c, y, pP, tP}, Mb{d, e, pB, tB}, S, K, L, D, O, x0, x1, x2, x3, done, todo, sold)) == On.gave(room, work(Mp{1n+a, s, c, y, pP, tP}, Mb{d, e, pB, tB}, S, K, L, D, O, x0, x1, x2, x3, done, todo, sold)) : Maybe<&2, G.Work>}:
  match room:
    case True{}:
      %Equal.sym(Maybe<&2, G.Work>, Li.offer(0n, parts(late, gain, full, nearP, nearB), t, On.lane(7n, 2n, Game.South{}), work(Mp{a, s, c, y, pP, tP}, Mb{d, e, pB, tB}, S, K, L, D, O, x0, x1, x2, x3, done, todo, sold)), Ga.via(B.Go{Game.South{}, None{}}, parts(late, gain, full, nearP, nearB), t, 2n, B.Invert{}, On.four(Some{3n}, Some{7n}, Some{6n}, Some{0n}), B.Sides{False{}, False{}, False{}, False{}}, Game.South{}, B.From{7n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Mp{a, s, c, y, pP, tP}, Mb{d, e, pB, tB}, S, K, L, D, O, x0, x1, x2, x3, done, todo, sold)), Ga.gate_gives(B.Sides{False{}, False{}, False{}, False{}}, B.Go{Game.South{}, None{}}, parts(late, gain, full, nearP, nearB), t, 2n, B.Invert{}, Some{2n}, On.four(Some{3n}, Some{7n}, Some{6n}, Some{0n}), Game.South{}, B.From{7n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Mp{a, s, c, y, pP, tP}, Mb{d, e, pB, tB}, S, K, L, D, O, x0, x1, x2, x3, done, todo, sold), (%Equal.sym(Bool, Nat.is_lt(a, 10n), True{}, ee) : {B.or_front(B.Stay{}, G.taken(G.guard(_, G.Craft{Rs.pyratite_mixer_in_blast_from_coal(), [1n+a, s, c, 0n, 0n, y], pP, tP})), Game.South{}) == B.Go{Game.South{}, None{}} : B.Pick}; {==}), {==}, {==}, {==})) :
        {_ == Some{work(Mp{1n+a, s, c, y, pP, tP}, Mb{d, e, pB, tB}, S, K, L, D, O, x0, x1, x2, x3, done, todo, sold)} : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a, 10n), True{}, ee) :
        {Some{G.stored(G.guard(_, G.Craft{Rs.pyratite_mixer_in_blast_from_coal(), [1n+a, s, c, 0n, 0n, y], pP, tP}), False{}, Some{0n}, work(Mp{a, s, c, y, pP, tP}, Mb{d, e, pB, tB}, S, K, L, D, O, x0, x1, x2, x3, done, todo, sold))} == Some{work(Mp{1n+a, s, c, y, pP, tP}, Mb{d, e, pB, tB}, S, K, L, D, O, x0, x1, x2, x3, done, todo, sold)} : Maybe<&2, G.Work>}
      {==}
    case False{}:
      Ga.gate_gives(B.Sides{False{}, False{}, False{}, False{}}, B.Stay{}, parts(late, gain, full, nearP, nearB), t, 2n, B.Invert{}, Some{2n}, On.four(Some{3n}, Some{7n}, Some{6n}, Some{0n}), Game.South{}, B.From{7n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Mp{a, s, c, y, pP, tP}, Mb{d, e, pB, tB}, S, K, L, D, O, x0, x1, x2, x3, done, todo, sold), (%Equal.sym(Bool, Nat.is_lt(a, 10n), False{}, ee) : {B.or_front(B.Stay{}, G.taken(G.guard(_, G.Craft{Rs.pyratite_mixer_in_blast_from_coal(), [1n+a, s, c, 0n, 0n, y], pP, tP})), Game.South{}) == B.Stay{} : B.Pick}; {==}), {==}, {==}, {==})

def offer_D(room: Bool, +a: Nat, +s: Nat, +c: Nat, +y: Nat, +pP: U32, +tP: Nat, +d: Nat, +e: Nat, +pB: U32, +tB: Nat, +S: On.Bt, +K: On.Bt, +L: On.Bt, +D: On.Bt, +O: On.Bt, +x0: Nat, +x1: Nat, +x2: Nat, +x3: Nat, +late: Bool, +gain: U32, +full: U32, +nearP: +List<B.Way>, +nearB: +List<B.Way>, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +ee: {Nat.is_lt(d, 10n) == room : Bool}) ->
    {Li.offer(3n, parts(late, gain, full, nearP, nearB), t, On.lane(8n, 4n, Game.South{}), work(Mp{a, s, c, y, pP, tP}, Mb{d, e, pB, tB}, S, K, L, D, O, x0, x1, x2, x3, done, todo, sold)) == On.gave(room, work(Mp{a, s, c, y, pP, tP}, Mb{1n+d, e, pB, tB}, S, K, L, D, O, x0, x1, x2, x3, done, todo, sold)) : Maybe<&2, G.Work>}:
  match room:
    case True{}:
      %Equal.sym(Maybe<&2, G.Work>, Li.offer(3n, parts(late, gain, full, nearP, nearB), t, On.lane(8n, 4n, Game.South{}), work(Mp{a, s, c, y, pP, tP}, Mb{d, e, pB, tB}, S, K, L, D, O, x0, x1, x2, x3, done, todo, sold)), Ga.via(B.Go{Game.South{}, None{}}, parts(late, gain, full, nearP, nearB), t, 4n, B.Sort{}, On.four(Some{9n}, Some{8n}, Some{5n}, Some{1n}), B.Sides{False{}, False{}, False{}, False{}}, Game.South{}, B.From{8n, True{}, False{}, False{}, False{}, False{}}, 3n, work(Mp{a, s, c, y, pP, tP}, Mb{d, e, pB, tB}, S, K, L, D, O, x0, x1, x2, x3, done, todo, sold)), Ga.gate_gives(B.Sides{False{}, False{}, False{}, False{}}, B.Go{Game.South{}, None{}}, parts(late, gain, full, nearP, nearB), t, 4n, B.Sort{}, Some{3n}, On.four(Some{9n}, Some{8n}, Some{5n}, Some{1n}), Game.South{}, B.From{8n, True{}, False{}, False{}, False{}, False{}}, 3n, work(Mp{a, s, c, y, pP, tP}, Mb{d, e, pB, tB}, S, K, L, D, O, x0, x1, x2, x3, done, todo, sold), (%Equal.sym(Bool, Nat.is_lt(d, 10n), True{}, ee) : {B.or_front(B.Stay{}, G.taken(G.guard(_, G.Craft{Rs.blast_mixer_in_blast_from_coal(), [0n, 0n, 0n, 1n+d, 0n, e], pB, tB})), Game.South{}) == B.Go{Game.South{}, None{}} : B.Pick}; {==}), {==}, {==}, {==})) :
        {_ == Some{work(Mp{a, s, c, y, pP, tP}, Mb{1n+d, e, pB, tB}, S, K, L, D, O, x0, x1, x2, x3, done, todo, sold)} : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(d, 10n), True{}, ee) :
        {Some{G.stored(G.guard(_, G.Craft{Rs.blast_mixer_in_blast_from_coal(), [0n, 0n, 0n, 1n+d, 0n, e], pB, tB}), False{}, Some{1n}, work(Mp{a, s, c, y, pP, tP}, Mb{d, e, pB, tB}, S, K, L, D, O, x0, x1, x2, x3, done, todo, sold))} == Some{work(Mp{a, s, c, y, pP, tP}, Mb{1n+d, e, pB, tB}, S, K, L, D, O, x0, x1, x2, x3, done, todo, sold)} : Maybe<&2, G.Work>}
      {==}
    case False{}:
      Ga.gate_gives(B.Sides{False{}, False{}, False{}, False{}}, B.Stay{}, parts(late, gain, full, nearP, nearB), t, 4n, B.Sort{}, Some{3n}, On.four(Some{9n}, Some{8n}, Some{5n}, Some{1n}), Game.South{}, B.From{8n, True{}, False{}, False{}, False{}, False{}}, 3n, work(Mp{a, s, c, y, pP, tP}, Mb{d, e, pB, tB}, S, K, L, D, O, x0, x1, x2, x3, done, todo, sold), (%Equal.sym(Bool, Nat.is_lt(d, 10n), False{}, ee) : {B.or_front(B.Stay{}, G.taken(G.guard(_, G.Craft{Rs.blast_mixer_in_blast_from_coal(), [0n, 0n, 0n, 1n+d, 0n, e], pB, tB})), Game.South{}) == B.Stay{} : B.Pick}; {==}), {==}, {==}, {==})
