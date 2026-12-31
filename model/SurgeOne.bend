import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Machine.bend as M
import ./PyraLine.bend as Li

# The 5x3 for one surge smelter on the tick model of GenBlocks.bend.
#
#     > S S S <      >, <  conveyors: left copper (below) and lead (above), right silicon
#     N S S S >            (below) and titanium (above), in the middle the outlet
#     > S S S <      N  power node
#
# Blocks: 0 smelter, 1 to 4 the inlets' belts for copper, lead, titanium and
# silicon, 5 the outlet belt, 6 the node, 7 to 10 the belts that the supply stands
# on, 11 the sink behind the outlet. Items: 0 copper, 1 lead, 2 titanium,
# 3 silicon, 4 surge alloy. Written by explore/surge/gen/gen_steps.py and fill.py.

# ---- The state in short ----

# A belt with items of one kind: their places, the last item's place at the last visit, idle visits.
type Bt is Data:
  Bt{b: Li.Pos, low: U32, nap: Nat}

def belt(+i: Nat, x: Bt) -> G.Cell:
  match x:
    case Bt{b, low, nap}:
      G.Belt{Li.load(i, b), low, nap}

# The smelter: what it holds of the four items, the craft's progress, the turn.
type Mx is Data:
  Mx{a1: Nat, a2: Nat, a3: Nat, a4: Nat, p: U32, tn: Nat}

def mix(x: Mx) -> G.Cell:
  match x:
    case Mx{a1, a2, a3, a4, p, tn}:
      G.Craft{Rs.surge_smelter(), [a1, a2, a3, a4, 0n], p, tn}

def bare(nap: Nat) -> G.Cell:
  G.Belt{G.Empty{}, M.one(), nap}

def cells(m: Mx, B1: Bt, B2: Bt, B3: Bt, B4: Bt, O: Bt, x1: Nat, x2: Nat, x3: Nat, x4: Nat) -> +List<G.Cell>:
  [mix(m), belt(0n, B1), belt(1n, B2), belt(2n, B3), belt(3n, B4), belt(4n, O), G.Still{}, bare(x1), bare(x2), bare(x3), bare(x4), G.Still{}]

def work(m: Mx, B1: Bt, B2: Bt, B3: Bt, B4: Bt, O: Bt, x1: Nat, x2: Nat, x3: Nat, x4: Nat, done: +List<Nat>, todo: +List<Nat>, sold: Nat) -> G.Work:
  G.Work{cells(m, B1, B2, B3, B4, O, x1, x2, x3, x4), done, todo, sold, False{}, False{}}

def slow() -> U32:
  18790482

# late, gain, full: the timing's craft clock. near: the smelter's neighbours in the order of the luck.
def parts(late: Bool, gain: U32, full: U32, near: +List<B.Way>) -> +List<G.Part>:
  [G.Oven{True{}, late, gain, full, near},
   G.Track{slow(), False{}, Game.East{}, Some{0n}, False{}},
   G.Track{slow(), False{}, Game.East{}, Some{0n}, False{}},
   G.Track{slow(), False{}, Game.West{}, Some{0n}, False{}},
   G.Track{slow(), False{}, Game.West{}, Some{0n}, False{}},
   G.Track{slow(), False{}, Game.East{}, Some{11n}, False{}},
   G.Fixed{},
   G.Track{slow(), False{}, Game.East{}, Some{1n}, True{}},
   G.Track{slow(), False{}, Game.East{}, Some{2n}, True{}},
   G.Track{slow(), False{}, Game.West{}, Some{3n}, True{}},
   G.Track{slow(), False{}, Game.West{}, Some{4n}, True{}},
   G.Sink{4n}]

def lane(i: Nat, front: Nat, rot: Game.Rot) -> B.Lane:
  B.Lane{i, Some{front}, rot}

# ---- What the smelter takes ----

def gave(ok: Bool, w: G.Work) -> Maybe<&2, G.Work>:
  match ok:
    case True{}:
      Some{w}
    case False{}:
      None{}

def offer_1(room: Bool, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: Bt, +B2: Bt, +B3: Bt, +B4: Bt, +O: Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +late: Bool, +gain: U32, +full: U32, +near: +List<B.Way>, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +e: {Nat.is_lt(a1, 20n) == room : Bool}) ->
    {Li.offer(0n, parts(late, gain, full, near), t, lane(1n, 0n, Game.East{}), work(Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold)) == gave(room, work(Mx{1n+a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold)) : Maybe<&2, G.Work>}:
  match room:
    case True{}:
      %Equal.sym(Bool, Nat.is_lt(a1, 20n), True{}, e) : {G.sent(G.taken(G.guard(_, G.Craft{Rs.surge_smelter(), [1n+a1, a2, a3, a4, 0n], p, tn})), parts(late, gain, full, near), t, Some{0n}, Game.East{}, B.From{1n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold)) == Some{work(Mx{1n+a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold)} : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a1, 20n), True{}, e) : {Some{G.stored(G.guard(_, G.Craft{Rs.surge_smelter(), [1n+a1, a2, a3, a4, 0n], p, tn}), False{}, Some{0n}, work(Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold))} == Some{work(Mx{1n+a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold)} : Maybe<&2, G.Work>}
      {==}
    case False{}:
      %Equal.sym(Bool, Nat.is_lt(a1, 20n), False{}, e) : {G.sent(G.taken(G.guard(_, G.Craft{Rs.surge_smelter(), [1n+a1, a2, a3, a4, 0n], p, tn})), parts(late, gain, full, near), t, Some{0n}, Game.East{}, B.From{1n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold)) == None{} : Maybe<&2, G.Work>}
      {==}

def offer_2(room: Bool, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: Bt, +B2: Bt, +B3: Bt, +B4: Bt, +O: Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +late: Bool, +gain: U32, +full: U32, +near: +List<B.Way>, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +e: {Nat.is_lt(a2, 20n) == room : Bool}) ->
    {Li.offer(1n, parts(late, gain, full, near), t, lane(2n, 0n, Game.East{}), work(Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold)) == gave(room, work(Mx{a1, 1n+a2, a3, a4, p, tn}, B1, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold)) : Maybe<&2, G.Work>}:
  match room:
    case True{}:
      %Equal.sym(Bool, Nat.is_lt(a2, 20n), True{}, e) : {G.sent(G.taken(G.guard(_, G.Craft{Rs.surge_smelter(), [a1, 1n+a2, a3, a4, 0n], p, tn})), parts(late, gain, full, near), t, Some{0n}, Game.East{}, B.From{2n, True{}, False{}, False{}, False{}, False{}}, 1n, work(Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold)) == Some{work(Mx{a1, 1n+a2, a3, a4, p, tn}, B1, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold)} : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a2, 20n), True{}, e) : {Some{G.stored(G.guard(_, G.Craft{Rs.surge_smelter(), [a1, 1n+a2, a3, a4, 0n], p, tn}), False{}, Some{0n}, work(Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold))} == Some{work(Mx{a1, 1n+a2, a3, a4, p, tn}, B1, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold)} : Maybe<&2, G.Work>}
      {==}
    case False{}:
      %Equal.sym(Bool, Nat.is_lt(a2, 20n), False{}, e) : {G.sent(G.taken(G.guard(_, G.Craft{Rs.surge_smelter(), [a1, 1n+a2, a3, a4, 0n], p, tn})), parts(late, gain, full, near), t, Some{0n}, Game.East{}, B.From{2n, True{}, False{}, False{}, False{}, False{}}, 1n, work(Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold)) == None{} : Maybe<&2, G.Work>}
      {==}

def offer_3(room: Bool, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: Bt, +B2: Bt, +B3: Bt, +B4: Bt, +O: Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +late: Bool, +gain: U32, +full: U32, +near: +List<B.Way>, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +e: {Nat.is_lt(a3, 20n) == room : Bool}) ->
    {Li.offer(2n, parts(late, gain, full, near), t, lane(3n, 0n, Game.West{}), work(Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold)) == gave(room, work(Mx{a1, a2, 1n+a3, a4, p, tn}, B1, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold)) : Maybe<&2, G.Work>}:
  match room:
    case True{}:
      %Equal.sym(Bool, Nat.is_lt(a3, 20n), True{}, e) : {G.sent(G.taken(G.guard(_, G.Craft{Rs.surge_smelter(), [a1, a2, 1n+a3, a4, 0n], p, tn})), parts(late, gain, full, near), t, Some{0n}, Game.West{}, B.From{3n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold)) == Some{work(Mx{a1, a2, 1n+a3, a4, p, tn}, B1, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold)} : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a3, 20n), True{}, e) : {Some{G.stored(G.guard(_, G.Craft{Rs.surge_smelter(), [a1, a2, 1n+a3, a4, 0n], p, tn}), False{}, Some{0n}, work(Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold))} == Some{work(Mx{a1, a2, 1n+a3, a4, p, tn}, B1, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold)} : Maybe<&2, G.Work>}
      {==}
    case False{}:
      %Equal.sym(Bool, Nat.is_lt(a3, 20n), False{}, e) : {G.sent(G.taken(G.guard(_, G.Craft{Rs.surge_smelter(), [a1, a2, 1n+a3, a4, 0n], p, tn})), parts(late, gain, full, near), t, Some{0n}, Game.West{}, B.From{3n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold)) == None{} : Maybe<&2, G.Work>}
      {==}

def offer_4(room: Bool, +a1: Nat, +a2: Nat, +a3: Nat, +a4: Nat, +p: U32, +tn: Nat, +B1: Bt, +B2: Bt, +B3: Bt, +B4: Bt, +O: Bt, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +late: Bool, +gain: U32, +full: U32, +near: +List<B.Way>, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +e: {Nat.is_lt(a4, 20n) == room : Bool}) ->
    {Li.offer(3n, parts(late, gain, full, near), t, lane(4n, 0n, Game.West{}), work(Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold)) == gave(room, work(Mx{a1, a2, a3, 1n+a4, p, tn}, B1, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold)) : Maybe<&2, G.Work>}:
  match room:
    case True{}:
      %Equal.sym(Bool, Nat.is_lt(a4, 20n), True{}, e) : {G.sent(G.taken(G.guard(_, G.Craft{Rs.surge_smelter(), [a1, a2, a3, 1n+a4, 0n], p, tn})), parts(late, gain, full, near), t, Some{0n}, Game.West{}, B.From{4n, True{}, False{}, False{}, False{}, False{}}, 3n, work(Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold)) == Some{work(Mx{a1, a2, a3, 1n+a4, p, tn}, B1, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold)} : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a4, 20n), True{}, e) : {Some{G.stored(G.guard(_, G.Craft{Rs.surge_smelter(), [a1, a2, a3, 1n+a4, 0n], p, tn}), False{}, Some{0n}, work(Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold))} == Some{work(Mx{a1, a2, a3, 1n+a4, p, tn}, B1, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold)} : Maybe<&2, G.Work>}
      {==}
    case False{}:
      %Equal.sym(Bool, Nat.is_lt(a4, 20n), False{}, e) : {G.sent(G.taken(G.guard(_, G.Craft{Rs.surge_smelter(), [a1, a2, a3, 1n+a4, 0n], p, tn})), parts(late, gain, full, near), t, Some{0n}, Game.West{}, B.From{4n, True{}, False{}, False{}, False{}, False{}}, 3n, work(Mx{a1, a2, a3, a4, p, tn}, B1, B2, B3, B4, O, x1, x2, x3, x4, done, todo, sold)) == None{} : Maybe<&2, G.Work>}
      {==}

