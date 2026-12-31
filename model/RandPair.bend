import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FourRuns.bend as F
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLiquids.bend as W
import ./Machine.bend as M
import ./Ports.bend as P
import ./RandBlocks.bend as X
import ./RandCycle.bend as C
import ./RandLaw.bend as L
import ./RandOne.bend as O
import ./RandRecipes.bend as Rs
import ./RandTable.bend as T
import ./Rate.bend as R
import ./Timing.bend as Tm

# The mixed print for two separators, 6x2, and how it starts for every neighbour order.
#
#     s s ^ t t .      ^ a conveyor that takes all items of both and gives them to the north.
#     s s o t t N      o a liquid router with the slag. N the power node.

def place(x: Nat) -> G.Tile:
  G.Tile{G.Factory{Rs.separator()}, x, 0n, Game.East{}, None{}, None{}, []}

def pair() -> G.Design:
  G.Design{G.Layout{6n, 2n, [place(0n), place(3n), G.Tile{G.Conveyor{}, 2n, 1n, Game.North{}, None{}, None{}, []},
    G.Tile{G.Node{}, 5n, 0n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{3n, 0n}]}]},
    [], [P.Outlet{2n, 1n, Game.North{}}], [Game.Link{5n, 0n}]}

def begin(t: M.Timing, l: B.Luck) -> X.Live:
  X.init([Rs.separator_mix()], G.Job{Rs.separating(), pair(), t, l})

# Two machines at full speed: 24 crafts in 7 seconds on 8 slag a second.
def ask() -> L.Ask:
  L.Ask{Rs.separating(), [Rs.separator_mix()], Rs.separator_drinks(), None{}, R.Rate{24n, 6n}, [], [R.Rate{8n, 0n}]}

# The work of both: 70 ticks of work in 35 ticks. The rate r of n copies is one they can do.
def Can(+r: R.Rate, +n: Nat) -> Data:
  Tm.Le(Nat.mul(R.num(r), 35n), Nat.mul(R.den(r), Nat.mul(n, 70n)))

# ---- What stands there ----

def ways(o: F.Two) -> +List<B.Way>:
  F.two(o, O.way(2n, Game.West{}), O.way(3n, Game.East{}))

def draws() -> +List<+List<Nat>>:
  O.draws([[0n, 0n, 0n, 0n, 0n, 1n, 1n, 1n, 2n, 2n, 3n, 3n], [], [], []])

def plant(+t: M.Timing, near: +List<B.Way>, front: Maybe<&2, Nat>) -> G.Plant:
  G.Plant{[O.oven(t, [O.way(2n, Game.East{})]), O.oven(t, near), O.belt(Game.North{}, front), G.Fixed{}, O.jar()], [], 0n}

def start(+t: M.Timing, o: F.Two) -> X.Live:
  X.Live{draws(), plant(t, ways(o), Some{4n}),
    O.state([O.craft([0n, 0n, 0n, 0n], 0, 0n), O.craft([0n, 0n, 0n, 0n], 0, 0n), O.new_belt(), G.Still{}, O.empty()], [0n, 1n, 2n, 4n], 0n, False{}), []}

# ---- The start, for every neighbour order ----

def places() -> +List<G.Tile>:
  [O.stands(G.Factory{Rs.separator()}, 4n, 4n, Game.East{}, None{}), O.stands(G.Factory{Rs.separator()}, 7n, 4n, Game.East{}, None{}), O.stands(G.Conveyor{}, 6n, 5n, Game.North{}, None{}),
    G.Tile{G.Node{}, 9n, 4n, Game.East{}, None{}, None{}, [Game.Link{4n, 4n}, Game.Link{7n, 4n}]}, O.stands(G.Void{}, 6n, 6n, Game.North{}, None{})]

# As the start above, before it is known what the belt faces.
def from(+t: M.Timing, one: +List<B.Way>, near: +List<B.Way>, front: Maybe<&2, Nat>) -> X.Live:
  X.Live{draws(), G.Plant{[O.oven(t, one), O.oven(t, near), G.track(18790482, False{}, Game.North{}, front, places()), G.Fixed{}, O.jar()], [], 0n},
    O.state([O.craft([0n, 0n, 0n, 0n], 0, 0n), O.craft([0n, 0n, 0n, 0n], 0, 0n), O.new_belt(), G.Still{}, O.empty()], [0n, 1n, 2n, 4n], 0n, False{}), []}

def north_all(k: F.Three) -> {B.pick4(B.four(F.three(k, O.way(0n, Game.West{}), O.way(1n, Game.East{}), O.way(4n, Game.North{}))), Game.North{}) == Some{4n} : Maybe<&2, Nat>}:
  match k:
    case F.H1{F.T12{}}:
      {==}
    case F.H1{F.T21{}}:
      {==}
    case F.H2{F.T12{}}:
      {==}
    case F.H2{F.T21{}}:
      {==}
    case F.H3{F.T12{}}:
      {==}
    case F.H3{F.T21{}}:
      {==}

def compiled(t: M.Timing, +o: +List<B.Row>, u: +List<B.Row>) -> {begin(t, B.Luck{o, u}) == from(t, B.permute(B.row_at(o, 0n), [O.way(2n, Game.East{})]), B.permute(B.row_at(o, 1n), [O.way(2n, Game.West{}), O.way(3n, Game.East{})]),
      B.pick4(B.four(B.permute(B.row_at(o, 2n), [O.way(0n, Game.West{}), O.way(1n, Game.East{}), O.way(4n, Game.North{})])), Game.North{})) : X.Live}:
  match t:
    case M.Float{}:
      {==}
    case M.Nominal{}:
      {==}

def started.at(+t: M.Timing, +near: +List<B.Way>, p: &o:F.Two -> {near == ways(o) : +List<B.Way>}) -> O.Starts(from(t, [O.way(2n, Game.East{})], near, Some{4n}), o => start(t, o)):
  (+o, e) = p
  (o, (%Equal.sym(+List<B.Way>, near, ways(o), e) : {from(t, [O.way(2n, Game.East{})], _, Some{4n}) == start(t, o) : X.Live}
    {==}))

law started:
  for +t: M.Timing
  for l: B.Luck
  O.Starts(begin(t, l), o => start(t, o))

def started(t, l):
  match l:
    case B.Luck{+o, u}:
      +z = B.permute(B.row_at(o, 0n), [O.way(2n, Game.East{})])
      +a = B.permute(B.row_at(o, 1n), [O.way(2n, Game.West{}), O.way(3n, Game.East{})])
      +c = B.pick4(B.four(B.permute(B.row_at(o, 2n), [O.way(0n, Game.West{}), O.way(1n, Game.East{}), O.way(4n, Game.North{})])), Game.North{})
      %Equal.sym(X.Live, begin(t, B.Luck{o, u}), from(t, z, a, c), compiled(t, o, u)) : O.Starts(_, o => start(t, o))
      %Equal.sym(+List<B.Way>, z, [O.way(2n, Game.East{})], F.permute_one(B.row_at(o, 0n), O.way(2n, Game.East{}))) : O.Starts(from(t, _, a, c), o => start(t, o))
      %Equal.sym(Maybe<&2, Nat>, c, Some{4n}, F.front_three(B.row_at(o, 2n), O.way(0n, Game.West{}), O.way(1n, Game.East{}), O.way(4n, Game.North{}), Game.North{}, Some{4n}, north_all)) :
        O.Starts(from(t, [O.way(2n, Game.East{})], a, _), o => start(t, o))
      started.at(t, a, F.permute_two(B.row_at(o, 1n), O.way(2n, Game.West{}), O.way(3n, Game.East{})))

# ---- The sixteen draws ----

# A number for each of the four items, for both machines.
def rolls() -> +List<+List<Nat>>:
  [[0n, 0n], [0n, 5n], [0n, 8n], [0n, 10n], [5n, 0n], [5n, 5n], [5n, 8n], [5n, 10n], [8n, 0n], [8n, 5n], [8n, 8n], [8n, 10n], [10n, 0n], [10n, 5n], [10n, 8n], [10n, 10n]]

def items(a: Nat, b: Nat) -> +List<Maybe<&2, Nat>>:
  [Some{a}, Some{b}, None{}, None{}, None{}]

def among_all(a: Nat, b: Nat, x: M.Yes(Nat.is_lt(a, 4n)), y: M.Yes(Nat.is_lt(b, 4n))) -> T.Among(draws(), items(a, b), rolls()):
  match a b:
    case 0n 0n:
      Inl{{==}}
    case 0n 1n:
      Inr{Inl{{==}}}
    case 0n 2n:
      Inr{Inr{Inl{{==}}}}
    case 0n 3n:
      Inr{Inr{Inr{Inl{{==}}}}}
    case 0n 4n++j:
      Empty.absurd(T.Among(draws(), items(0n, 4n+j), rolls()), A.not_lt_zero(j, y))
    case 1n 0n:
      Inr{Inr{Inr{Inr{Inl{{==}}}}}}
    case 1n 1n:
      Inr{Inr{Inr{Inr{Inr{Inl{{==}}}}}}}
    case 1n 2n:
      Inr{Inr{Inr{Inr{Inr{Inr{Inl{{==}}}}}}}}
    case 1n 3n:
      Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inl{{==}}}}}}}}}
    case 1n 4n++j:
      Empty.absurd(T.Among(draws(), items(1n, 4n+j), rolls()), A.not_lt_zero(j, y))
    case 2n 0n:
      Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inl{{==}}}}}}}}}}
    case 2n 1n:
      Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inl{{==}}}}}}}}}}}
    case 2n 2n:
      Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inl{{==}}}}}}}}}}}}
    case 2n 3n:
      Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inl{{==}}}}}}}}}}}}}
    case 2n 4n++j:
      Empty.absurd(T.Among(draws(), items(2n, 4n+j), rolls()), A.not_lt_zero(j, y))
    case 3n 0n:
      Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inl{{==}}}}}}}}}}}}}}
    case 3n 1n:
      Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inl{{==}}}}}}}}}}}}}}}
    case 3n 2n:
      Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inl{{==}}}}}}}}}}}}}}}}
    case 3n 3n:
      Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inl{{==}}}}}}}}}}}}}}}}}
    case 3n 4n++j:
      Empty.absurd(T.Among(draws(), items(3n, 4n+j), rolls()), A.not_lt_zero(j, y))
    case 4n++j +b:
      Empty.absurd(T.Among(draws(), items(4n+j, b), rolls()), A.not_lt_zero(j, x))

def odds() -> +List<Nat>:
  [0n, 0n, 0n, 0n, 0n, 1n, 1n, 1n, 2n, 2n, 3n, 3n]

# Whatever the numbers of a tick are, the draw is one of the sixteen.
def among(+rs: +List<Nat>) -> T.Among(draws(), X.dealt(draws(), rs), rolls()):
  +ts = P.tail0(rs)
  %Equal.sym(+List<Maybe<&2, Nat>>, X.dealt([[], [], []], P.tail0(ts)), O.nones([[], [], []]), O.dealt_nil([[], [], []], P.tail0(ts), {==})) :
    T.Among(draws(), Some{X.drawn(odds(), P.head0(rs))} <> (Some{X.drawn(odds(), P.head0(ts))} <> _), rolls())
  among_all(X.drawn(odds(), P.head0(rs)), X.drawn(odds(), P.head0(ts)), O.cycle_under(P.head0(rs), odds(), odds(), {==}, {==}), O.cycle_under(P.head0(ts), odds(), odds(), {==}, {==}))
