import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Machine.bend as M
import ./PyraGate.bend as Ga
import ./PyraLine.bend as Li
import ./PyraOut.bend as Ou
import ./PyraTable.bend as Ta
import ./Rate.bend as R
import ./Timing.bend as T

# The 4x2 for one pyratite mixer on the tick model of GenBlocks.bend.
#
#     I M M N      C  conveyor pointing east: left the sand inlet (from the west), right the outlet
#     C M M C      I  inverted sorter for coal: lead comes in from the west, coal from the north
#
# Blocks: 0 mixer, 1 sand belt, 2 sorter, 3 outlet belt, 4 node, 5 and 6 the
# titanium belts outside that bring lead and coal, 7, 8 and 9 the belts that
# the supply stands on, 10 the sink behind the outlet.
# Items: 0 lead, 1 sand, 2 coal, 3 pyratite.

# ---- The state in short ----

# A belt with items of one kind: their places, the last item's place at the last visit, idle visits.
type Bt is Data:
  Bt{b: Li.Pos, low: U32, nap: Nat}

def belt(+i: Nat, x: Bt) -> G.Cell:
  match x:
    case Bt{b, low, nap}:
      G.Belt{Li.load(i, b), low, nap}

# The mixer: lead, sand and coal, the craft's progress, the turn.
type Mx is Data:
  Mx{a: Nat, s: Nat, c: Nat, p: U32, tn: Nat}

def mix(x: Mx) -> G.Cell:
  match x:
    case Mx{a, s, c, p, tn}:
      G.Craft{Rs.pyratite_mixer(), [a, s, c, 0n], p, tn}

def bare(nap: Nat) -> G.Cell:
  G.Belt{G.Empty{}, M.one(), nap}

def cells(m: Mx, S: Bt, O: Bt, L: Bt, C: Bt, x: Nat, y: Nat, z: Nat) -> +List<G.Cell>:
  [mix(m), belt(1n, S), G.Flips{False{}, False{}, False{}, False{}}, belt(3n, O), G.Still{}, belt(0n, L), belt(2n, C),
   bare(x), bare(y), bare(z), G.Still{}]

def work(m: Mx, S: Bt, O: Bt, L: Bt, C: Bt, x: Nat, y: Nat, z: Nat, done: +List<Nat>, todo: +List<Nat>, sold: Nat) -> G.Work:
  G.Work{cells(m, S, O, L, C, x, y, z), done, todo, sold, False{}, False{}}

def slow() -> U32:
  18790482

def quick() -> U32:
  43003360

def four(e: Maybe<&2, Nat>, n: Maybe<&2, Nat>, w: Maybe<&2, Nat>, s: Maybe<&2, Nat>) -> B.Four:
  B.Four{e, n, w, s}

# late, gain, full: the timing's craft clock. near: the mixer's neighbours in the order of the luck.
def parts(late: Bool, gain: U32, full: U32, near: +List<B.Way>) -> +List<G.Part>:
  [G.Oven{True{}, late, gain, full, near},
   G.Track{slow(), False{}, Game.East{}, Some{0n}, False{}},
   G.Gate{B.Invert{}, Some{2n}, four(Some{0n}, Some{6n}, Some{5n}, Some{1n})},
   G.Track{slow(), False{}, Game.East{}, Some{10n}, False{}},
   G.Fixed{},
   G.Track{quick(), False{}, Game.East{}, Some{2n}, False{}},
   G.Track{quick(), False{}, Game.South{}, Some{2n}, False{}},
   G.Track{slow(), False{}, Game.East{}, Some{5n}, True{}},
   G.Track{slow(), False{}, Game.East{}, Some{1n}, True{}},
   G.Track{slow(), False{}, Game.South{}, Some{6n}, True{}},
   G.Sink{3n}]

def lane(i: Nat, front: Nat, rot: Game.Rot) -> B.Lane:
  B.Lane{i, Some{front}, rot}

# ---- What the mixer takes ----

def gave(ok: Bool, w: G.Work) -> Maybe<&2, G.Work>:
  match ok:
    case True{}:
      Some{w}
    case False{}:
      None{}

def offer_sand.at(room: Bool, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: Bt, +O: Bt, +L: Bt, +C: Bt, +x: Nat, +y: Nat, +z: Nat, +late: Bool, +gain: U32, +full: U32, +near: +List<B.Way>, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +e: {Nat.is_lt(s, 10n) == room : Bool}) ->
    {Li.offer(1n, parts(late, gain, full, near), t, lane(1n, 0n, Game.East{}), work(Mx{a, s, c, p, tn}, S, O, L, C, x, y, z, done, todo, sold)) == gave(room, work(Mx{a, 1n+s, c, p, tn}, S, O, L, C, x, y, z, done, todo, sold)) : Maybe<&2, G.Work>}:
  match room:
    case True{}:
      %Equal.sym(Bool, Nat.is_lt(s, 10n), True{}, e) :
        {G.sent(G.taken(G.guard(_, G.Craft{Rs.pyratite_mixer(), [a, 1n+s, c, 0n], p, tn})), parts(late, gain, full, near), t, Some{0n}, Game.East{}, B.From{1n, True{}, False{}, False{}, False{}, False{}}, 1n, work(Mx{a, s, c, p, tn}, S, O, L, C, x, y, z, done, todo, sold)) == Some{work(Mx{a, 1n+s, c, p, tn}, S, O, L, C, x, y, z, done, todo, sold)} : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s, 10n), True{}, e) :
        {Some{G.stored(G.guard(_, G.Craft{Rs.pyratite_mixer(), [a, 1n+s, c, 0n], p, tn}), False{}, Some{0n}, work(Mx{a, s, c, p, tn}, S, O, L, C, x, y, z, done, todo, sold))} == Some{work(Mx{a, 1n+s, c, p, tn}, S, O, L, C, x, y, z, done, todo, sold)} : Maybe<&2, G.Work>}
      {==}
    case False{}:
      %Equal.sym(Bool, Nat.is_lt(s, 10n), False{}, e) :
        {G.sent(G.taken(G.guard(_, G.Craft{Rs.pyratite_mixer(), [a, 1n+s, c, 0n], p, tn})), parts(late, gain, full, near), t, Some{0n}, Game.East{}, B.From{1n, True{}, False{}, False{}, False{}, False{}}, 1n, work(Mx{a, s, c, p, tn}, S, O, L, C, x, y, z, done, todo, sold)) == None{} : Maybe<&2, G.Work>}
      {==}

def offer_lead.at(room: Bool, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: Bt, +O: Bt, +L: Bt, +C: Bt, +x: Nat, +y: Nat, +z: Nat, +late: Bool, +gain: U32, +full: U32, +near: +List<B.Way>, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +e: {Nat.is_lt(a, 10n) == room : Bool}) ->
    {Li.offer(0n, parts(late, gain, full, near), t, lane(5n, 2n, Game.East{}), work(Mx{a, s, c, p, tn}, S, O, L, C, x, y, z, done, todo, sold)) == gave(room, work(Mx{1n+a, s, c, p, tn}, S, O, L, C, x, y, z, done, todo, sold)) : Maybe<&2, G.Work>}:
  match room:
    case True{}:
      %Equal.sym(Maybe<&2, G.Work>, Li.offer(0n, parts(late, gain, full, near), t, lane(5n, 2n, Game.East{}), work(Mx{a, s, c, p, tn}, S, O, L, C, x, y, z, done, todo, sold)), Ga.via(B.Go{Game.East{}, None{}}, parts(late, gain, full, near), t, 2n, B.Invert{}, four(Some{0n}, Some{6n}, Some{5n}, Some{1n}), B.Sides{False{}, False{}, False{}, False{}}, Game.East{}, B.From{5n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Mx{a, s, c, p, tn}, S, O, L, C, x, y, z, done, todo, sold)), Ga.gate_gives(B.Sides{False{}, False{}, False{}, False{}}, B.Go{Game.East{}, None{}}, parts(late, gain, full, near), t, 2n, B.Invert{}, Some{2n}, four(Some{0n}, Some{6n}, Some{5n}, Some{1n}), Game.East{}, B.From{5n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Mx{a, s, c, p, tn}, S, O, L, C, x, y, z, done, todo, sold), (%Equal.sym(Bool, Nat.is_lt(a, 10n), True{}, e) : {B.or_front(B.Stay{}, G.taken(G.guard(_, G.Craft{Rs.pyratite_mixer(), [1n+a, s, c, 0n], p, tn})), Game.East{}) == B.Go{Game.East{}, None{}} : B.Pick}; {==}), {==}, {==}, {==})) :
        {_ == Some{work(Mx{1n+a, s, c, p, tn}, S, O, L, C, x, y, z, done, todo, sold)} : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a, 10n), True{}, e) :
        {Some{G.stored(G.guard(_, G.Craft{Rs.pyratite_mixer(), [1n+a, s, c, 0n], p, tn}), False{}, Some{0n}, work(Mx{a, s, c, p, tn}, S, O, L, C, x, y, z, done, todo, sold))} == Some{work(Mx{1n+a, s, c, p, tn}, S, O, L, C, x, y, z, done, todo, sold)} : Maybe<&2, G.Work>}
      {==}
    case False{}:
      Ga.gate_gives(B.Sides{False{}, False{}, False{}, False{}}, B.Stay{}, parts(late, gain, full, near), t, 2n, B.Invert{}, Some{2n}, four(Some{0n}, Some{6n}, Some{5n}, Some{1n}), Game.East{}, B.From{5n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Mx{a, s, c, p, tn}, S, O, L, C, x, y, z, done, todo, sold), (%Equal.sym(Bool, Nat.is_lt(a, 10n), False{}, e) : {B.or_front(B.Stay{}, G.taken(G.guard(_, G.Craft{Rs.pyratite_mixer(), [1n+a, s, c, 0n], p, tn})), Game.East{}) == B.Stay{} : B.Pick}; {==}), {==}, {==}, {==})

def offer_coal.at(room: Bool, +a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat, +S: Bt, +O: Bt, +lb: Li.Pos, +ll: U32, +ln: Nat, +C: Bt, +x: Nat, +y: Nat, +z: Nat, +late: Bool, +gain: U32, +full: U32, +near: +List<B.Way>, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +e: {Nat.is_lt(c, 10n) == room : Bool}) ->
    {Li.offer(2n, parts(late, gain, full, near), t, lane(6n, 2n, Game.South{}), work(Mx{a, s, c, p, tn}, S, O, Bt{lb, ll, ln}, C, x, y, z, done, todo, sold)) == gave(room, work(Mx{a, s, 1n+c, p, tn}, S, O, Bt{lb, ll, ln}, C, x, y, z, done, todo, sold)) : Maybe<&2, G.Work>}:
  match room:
    case True{}:
      %Equal.sym(Maybe<&2, G.Work>, Li.offer(2n, parts(late, gain, full, near), t, lane(6n, 2n, Game.South{}), work(Mx{a, s, c, p, tn}, S, O, Bt{lb, ll, ln}, C, x, y, z, done, todo, sold)), Ga.via(B.Go{Game.East{}, None{}}, parts(late, gain, full, near), t, 2n, B.Invert{}, four(Some{0n}, Some{6n}, Some{5n}, Some{1n}), B.Sides{False{}, False{}, False{}, False{}}, Game.South{}, B.From{6n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Mx{a, s, c, p, tn}, S, O, Bt{lb, ll, ln}, C, x, y, z, done, todo, sold)), Ga.gate_gives(B.Sides{False{}, False{}, False{}, False{}}, B.Go{Game.East{}, None{}}, parts(late, gain, full, near), t, 2n, B.Invert{}, Some{2n}, four(Some{0n}, Some{6n}, Some{5n}, Some{1n}), Game.South{}, B.From{6n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Mx{a, s, c, p, tn}, S, O, Bt{lb, ll, ln}, C, x, y, z, done, todo, sold), (%Equal.sym(Bool, Nat.is_lt(c, 10n), True{}, e) : {B.split(Game.West{}, False{}, Game.East{}, G.taken(G.guard(_, G.Craft{Rs.pyratite_mixer(), [a, s, 1n+c, 0n], p, tn})), Game.South{}, False{}) == B.Go{Game.East{}, None{}} : B.Pick}; {==}), {==}, {==}, {==})) :
        {_ == Some{work(Mx{a, s, 1n+c, p, tn}, S, O, Bt{lb, ll, ln}, C, x, y, z, done, todo, sold)} : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(c, 10n), True{}, e) :
        {Some{G.stored(G.guard(_, G.Craft{Rs.pyratite_mixer(), [a, s, 1n+c, 0n], p, tn}), False{}, Some{0n}, work(Mx{a, s, c, p, tn}, S, O, Bt{lb, ll, ln}, C, x, y, z, done, todo, sold))} == Some{work(Mx{a, s, 1n+c, p, tn}, S, O, Bt{lb, ll, ln}, C, x, y, z, done, todo, sold)} : Maybe<&2, G.Work>}
      {==}
    case False{}:
      Ga.gate_gives(B.Sides{False{}, False{}, False{}, False{}}, B.Stay{}, parts(late, gain, full, near), t, 2n, B.Invert{}, Some{2n}, four(Some{0n}, Some{6n}, Some{5n}, Some{1n}), Game.South{}, B.From{6n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Mx{a, s, c, p, tn}, S, O, Bt{lb, ll, ln}, C, x, y, z, done, todo, sold), (%Equal.sym(Bool, Nat.is_lt(c, 10n), False{}, e) : {B.split(Game.West{}, False{}, Game.East{}, G.taken(G.guard(_, G.Craft{Rs.pyratite_mixer(), [a, s, 1n+c, 0n], p, tn})), Game.South{}, False{}) == B.Stay{} : B.Pick}; {==}), {==}, {==}, {==})

# The three offers
