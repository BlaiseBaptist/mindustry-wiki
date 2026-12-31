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
import ./RandRecipes.bend as Rs
import ./RandTable.bend as T
import ./Rate.bend as R
import ./Timing.bend as Tm

# The prints for one separator, 4x2, and how they start for every neighbour order.
#
#     < s s .      sorted: < the sorter, set to the goal: the goal leaves to the west, the rest
#     o s s N      to the north. o the conduit with the slag. N the power node. Cost 68.
#
#     . s s >      mixed: > a conveyor that takes all four items. Cost 65.
#     o s s N

# ---- What is asked for ----

# One separator at full speed: 12 crafts in 7 seconds, on 4 slag a second. The game's own number
# for the slag is 4.0000002; the search and the tests give 1% more. goal: as in RandLaw.
def ask(goal: Maybe<&2, Nat>) -> L.Ask:
  L.Ask{Rs.separating(), [Rs.separator_mix()], Rs.separator_drinks(), goal, R.Rate{12n, 6n}, [], [R.Rate{4n, 0n}]}

# ---- The prints ----

def separator_at() -> G.Tile:
  G.Tile{G.Factory{Rs.separator()}, 1n, 0n, Game.East{}, None{}, None{}, []}

def node_at() -> G.Tile:
  G.Tile{G.Node{}, 3n, 0n, Game.East{}, None{}, None{}, [Game.Link{1n, 0n}]}

def sorted(+g: Nat) -> G.Design:
  G.Design{G.Layout{4n, 2n, [separator_at(), G.Tile{G.Sorter{}, 0n, 1n, Game.East{}, Some{g}, None{}, []}, node_at()]},
    [], [P.Outlet{0n, 1n, Game.West{}}, P.Outlet{0n, 1n, Game.North{}}], [Game.Link{3n, 0n}]}

def mixed() -> G.Design:
  G.Design{G.Layout{4n, 2n, [separator_at(), G.Tile{G.Conveyor{}, 3n, 1n, Game.East{}, None{}, None{}, []}, node_at()]},
    [], [P.Outlet{3n, 1n, Game.East{}}], [Game.Link{3n, 0n}]}

def begin(d: G.Design, t: M.Timing, l: B.Luck) -> X.Live:
  X.init([Rs.separator_mix()], G.Job{Rs.separating(), d, t, l})

# The work: a machine works all 35 ticks of a craft. The rate r of n copies is one they can do.
def Can(+r: R.Rate, +n: Nat) -> Data:
  Tm.Le(Nat.mul(R.num(r), 35n), Nat.mul(R.den(r), Nat.mul(n, 35n)))

# How far a print may be behind: 36 ticks of work, and 18 of each item.
def late(+r: R.Rate) -> Nat:
  C.lag(R.num(r), 35n, 1n, 9n)

# ---- What stands there ----

def draws(more: +List<+List<Nat>>) -> +List<+List<Nat>>:
  [0n, 0n, 0n, 0n, 0n, 1n, 1n, 1n, 2n, 2n, 3n, 3n] <> more

def oven(t: M.Timing, near: +List<B.Way>) -> G.Part:
  match t:
    case M.Float{}:
      G.Oven{True{}, True{}, 30678338, 1073741824, near}
    case M.Nominal{}:
      G.Oven{True{}, True{}, 1, 35, near}

def jar() -> G.Part:
  G.Oven{False{}, False{}, 0, 1, []}

def belt(rot: Game.Rot, front: Maybe<&2, Nat>) -> G.Part:
  G.Track{18790482, False{}, rot, front, False{}}

def way(to: Nat, dir: Game.Rot) -> B.Way:
  B.Way{to, dir}

def ways(o: F.Two, dir: Game.Rot) -> +List<B.Way>:
  F.two(o, way(1n, dir), way(2n, Game.East{}))

def sorted_plant(t: M.Timing, near: +List<B.Way>, four: B.Four, g: Nat, west: Maybe<&2, Nat>, north: Maybe<&2, Nat>) -> G.Plant:
  G.Plant{[oven(t, near), G.Gate{B.Sort{}, Some{g}, four}, G.Fixed{}, belt(Game.West{}, west), belt(Game.North{}, north), jar(), jar()], [], 0n}

def mixed_plant(t: M.Timing, near: +List<B.Way>, front: Maybe<&2, Nat>) -> G.Plant:
  G.Plant{[oven(t, near), belt(Game.East{}, front), G.Fixed{}, jar()], [], 0n}

# ---- States ----

def craft(held: +List<Nat>, progress: U32, turn: Nat) -> G.Cell:
  G.Craft{Rs.separator(), held, progress, turn}

def empty() -> G.Cell:
  G.Craft{X.jar(4n), [0n, 0n, 0n, 0n], 0, 0n}

def flips() -> G.Cell:
  G.Flips{False{}, False{}, False{}, False{}}

def state(cells: +List<G.Cell>, order: +List<Nat>, clock: Nat, warm: Bool) -> G.State:
  G.State{cells, order, [], clock, warm, False{}}

def new_belt() -> G.Cell:
  G.Belt{G.Empty{}, 536870912, 0n}

# ---- The start, for every neighbour order ----

def four_of() -> B.Four:
  B.Four{Some{0n}, Some{4n}, Some{3n}, None{}}

def sorted_start(t: M.Timing, o: F.Two, g: Nat) -> X.Live:
  X.Live{draws([[], [], [], [], [], []]), sorted_plant(t, ways(o, Game.West{}), four_of(), g, Some{5n}, Some{6n}),
    state([craft([0n, 0n, 0n, 0n], 0, 0n), flips(), G.Still{}, new_belt(), new_belt(), empty(), empty()], [0n, 3n, 4n, 5n, 6n], 0n, False{}), []}

def mixed_start(t: M.Timing, o: F.Two) -> X.Live:
  X.Live{draws([[], [], []]), mixed_plant(t, ways(o, Game.East{}), Some{3n}),
    state([craft([0n, 0n, 0n, 0n], 0, 0n), new_belt(), G.Still{}, empty()], [0n, 1n, 3n], 0n, False{}), []}

def stands(b: G.Block, x: Nat, y: Nat, rot: Game.Rot, set: Maybe<&2, Nat>) -> G.Tile:
  G.Tile{b, x, y, rot, set, None{}, []}

def sorted_places(+g: Nat) -> +List<G.Tile>:
  [stands(G.Factory{Rs.separator()}, 5n, 4n, Game.East{}, None{}), stands(G.Sorter{}, 4n, 5n, Game.East{}, Some{g}), G.Tile{G.Node{}, 7n, 4n, Game.East{}, None{}, None{}, [Game.Link{5n, 4n}]},
    stands(G.Conveyor{}, 3n, 5n, Game.West{}, None{}), stands(G.Conveyor{}, 4n, 6n, Game.North{}, None{}), stands(G.Void{}, 2n, 5n, Game.West{}, None{}), stands(G.Void{}, 4n, 7n, Game.North{}, None{})]

def mixed_places() -> +List<G.Tile>:
  [stands(G.Factory{Rs.separator()}, 5n, 4n, Game.East{}, None{}), stands(G.Conveyor{}, 7n, 5n, Game.East{}, None{}), G.Tile{G.Node{}, 7n, 4n, Game.East{}, None{}, None{}, [Game.Link{5n, 4n}]},
    stands(G.Void{}, 8n, 5n, Game.East{}, None{})]

# As the starts above, before it is known what the belts face.
def sorted_from(t: M.Timing, near: +List<B.Way>, four: B.Four, +g: Nat, west: Maybe<&2, Nat>, north: Maybe<&2, Nat>) -> X.Live:
  X.Live{draws([[], [], [], [], [], []]), G.Plant{[oven(t, near), G.Gate{B.Sort{}, Some{g}, four}, G.Fixed{}, G.track(18790482, False{}, Game.West{}, west, sorted_places(g)),
      G.track(18790482, False{}, Game.North{}, north, sorted_places(g)), jar(), jar()], [], 0n},
    state([craft([0n, 0n, 0n, 0n], 0, 0n), flips(), G.Still{}, new_belt(), new_belt(), empty(), empty()], [0n, 3n, 4n, 5n, 6n], 0n, False{}), []}

def mixed_from(t: M.Timing, near: +List<B.Way>, front: Maybe<&2, Nat>) -> X.Live:
  X.Live{draws([[], [], []]), G.Plant{[oven(t, near), G.track(18790482, False{}, Game.East{}, front, mixed_places()), G.Fixed{}, jar()], [], 0n},
    state([craft([0n, 0n, 0n, 0n], 0, 0n), new_belt(), G.Still{}, empty()], [0n, 1n, 3n], 0n, False{}), []}

def Starts(x: X.Live, to: F.Two -> X.Live) -> Data:
  Sigma<&2, &2, F.Two, o => {x == to(o) : X.Live}>

def three_all(k: F.Three) -> {B.four(F.three(k, way(0n, Game.East{}), way(3n, Game.West{}), way(4n, Game.North{}))) == four_of() : B.Four}:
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

def east_all(k: F.Three) -> {B.pick4(B.four(F.three(k, way(0n, Game.West{}), way(2n, Game.South{}), way(3n, Game.East{}))), Game.East{}) == Some{3n} : Maybe<&2, Nat>}:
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

def any_three.at(+cs: +List<Nat>, p: &k:F.Three -> {B.permute(cs, [way(0n, Game.East{}), way(3n, Game.West{}), way(4n, Game.North{})]) == F.three(k, way(0n, Game.East{}), way(3n, Game.West{}), way(4n, Game.North{})) : +List<B.Way>}) ->
    {B.four(B.permute(cs, [way(0n, Game.East{}), way(3n, Game.West{}), way(4n, Game.North{})])) == four_of() : B.Four}:
  (+k, e) = p
  %Equal.sym(+List<B.Way>, B.permute(cs, [way(0n, Game.East{}), way(3n, Game.West{}), way(4n, Game.North{})]), F.three(k, way(0n, Game.East{}), way(3n, Game.West{}), way(4n, Game.North{})), e) : {B.four(_) == four_of() : B.Four}
  three_all(k)

def any_three(+cs: +List<Nat>) -> {B.four(B.permute(cs, [way(0n, Game.East{}), way(3n, Game.West{}), way(4n, Game.North{})])) == four_of() : B.Four}:
  any_three.at(cs, F.permute_three(cs, way(0n, Game.East{}), way(3n, Game.West{}), way(4n, Game.North{})))

def west_all(o: F.Two) -> {B.pick4(B.four(F.two(o, way(1n, Game.East{}), way(5n, Game.West{}))), Game.West{}) == Some{5n} : Maybe<&2, Nat>}:
  match o:
    case F.T12{}:
      {==}
    case F.T21{}:
      {==}

def north_all(o: F.Two) -> {B.pick4(B.four(F.two(o, way(1n, Game.South{}), way(6n, Game.North{}))), Game.North{}) == Some{6n} : Maybe<&2, Nat>}:
  match o:
    case F.T12{}:
      {==}
    case F.T21{}:
      {==}

def sorted_compiled(t: M.Timing, +g: Nat, +o: +List<B.Row>, u: +List<B.Row>) -> {begin(sorted(g), t, B.Luck{o, u}) == sorted_from(t, B.permute(B.row_at(o, 0n), [way(1n, Game.West{}), way(2n, Game.East{})]),
      B.four(B.permute(B.row_at(o, 1n), [way(0n, Game.East{}), way(3n, Game.West{}), way(4n, Game.North{})])), g, B.pick4(B.four(B.permute(B.row_at(o, 3n), [way(1n, Game.East{}), way(5n, Game.West{})])), Game.West{}),
      B.pick4(B.four(B.permute(B.row_at(o, 4n), [way(1n, Game.South{}), way(6n, Game.North{})])), Game.North{})) : X.Live}:
  match t:
    case M.Float{}:
      {==}
    case M.Nominal{}:
      {==}

def mixed_compiled(t: M.Timing, +o: +List<B.Row>, u: +List<B.Row>) -> {begin(mixed(), t, B.Luck{o, u}) == mixed_from(t, B.permute(B.row_at(o, 0n), [way(1n, Game.East{}), way(2n, Game.East{})]),
      B.pick4(B.four(B.permute(B.row_at(o, 1n), [way(0n, Game.West{}), way(2n, Game.South{}), way(3n, Game.East{})])), Game.East{})) : X.Live}:
  match t:
    case M.Float{}:
      {==}
    case M.Nominal{}:
      {==}

def sorted_started.at(+t: M.Timing, +g: Nat, +near: +List<B.Way>, p: &o:F.Two -> {near == ways(o, Game.West{}) : +List<B.Way>}) -> Starts(sorted_from(t, near, four_of(), g, Some{5n}, Some{6n}), o => sorted_start(t, o, g)):
  (+o, e) = p
  (o, (%Equal.sym(+List<B.Way>, near, ways(o, Game.West{}), e) : {sorted_from(t, _, four_of(), g, Some{5n}, Some{6n}) == sorted_start(t, o, g) : X.Live}
    {==}))

# Whatever the neighbour order is, the print starts in one of two ways.
law sorted_started:
  for +t: M.Timing
  for +g: Nat
  for l: B.Luck
  Starts(begin(sorted(g), t, l), o => sorted_start(t, o, g))

def sorted_started(t, g, l):
  match l:
    case B.Luck{+o, u}:
      +a = B.permute(B.row_at(o, 0n), [way(1n, Game.West{}), way(2n, Game.East{})])
      +b = B.four(B.permute(B.row_at(o, 1n), [way(0n, Game.East{}), way(3n, Game.West{}), way(4n, Game.North{})]))
      +c = B.pick4(B.four(B.permute(B.row_at(o, 3n), [way(1n, Game.East{}), way(5n, Game.West{})])), Game.West{})
      +d = B.pick4(B.four(B.permute(B.row_at(o, 4n), [way(1n, Game.South{}), way(6n, Game.North{})])), Game.North{})
      %Equal.sym(X.Live, begin(sorted(g), t, B.Luck{o, u}), sorted_from(t, a, b, g, c, d), sorted_compiled(t, g, o, u)) : Starts(_, o => sorted_start(t, o, g))
      %Equal.sym(B.Four, b, four_of(), any_three(B.row_at(o, 1n))) : Starts(sorted_from(t, a, _, g, c, d), o => sorted_start(t, o, g))
      %Equal.sym(Maybe<&2, Nat>, c, Some{5n}, F.front_two(B.row_at(o, 3n), way(1n, Game.East{}), way(5n, Game.West{}), Game.West{}, Some{5n}, west_all)) : Starts(sorted_from(t, a, four_of(), g, _, d), o => sorted_start(t, o, g))
      %Equal.sym(Maybe<&2, Nat>, d, Some{6n}, F.front_two(B.row_at(o, 4n), way(1n, Game.South{}), way(6n, Game.North{}), Game.North{}, Some{6n}, north_all)) : Starts(sorted_from(t, a, four_of(), g, Some{5n}, _), o => sorted_start(t, o, g))
      sorted_started.at(t, g, a, F.permute_two(B.row_at(o, 0n), way(1n, Game.West{}), way(2n, Game.East{})))

def mixed_started.at(+t: M.Timing, +near: +List<B.Way>, p: &o:F.Two -> {near == ways(o, Game.East{}) : +List<B.Way>}) -> Starts(mixed_from(t, near, Some{3n}), o => mixed_start(t, o)):
  (+o, e) = p
  (o, (%Equal.sym(+List<B.Way>, near, ways(o, Game.East{}), e) : {mixed_from(t, _, Some{3n}) == mixed_start(t, o) : X.Live}
    {==}))

law mixed_started:
  for +t: M.Timing
  for l: B.Luck
  Starts(begin(mixed(), t, l), o => mixed_start(t, o))

def mixed_started(t, l):
  match l:
    case B.Luck{+o, u}:
      +a = B.permute(B.row_at(o, 0n), [way(1n, Game.East{}), way(2n, Game.East{})])
      +c = B.pick4(B.four(B.permute(B.row_at(o, 1n), [way(0n, Game.West{}), way(2n, Game.South{}), way(3n, Game.East{})])), Game.East{})
      %Equal.sym(X.Live, begin(mixed(), t, B.Luck{o, u}), mixed_from(t, a, c), mixed_compiled(t, o, u)) : Starts(_, o => mixed_start(t, o))
      %Equal.sym(Maybe<&2, Nat>, c, Some{3n}, F.front_three(B.row_at(o, 1n), way(0n, Game.West{}), way(2n, Game.South{}), way(3n, Game.East{}), Game.East{}, Some{3n}, east_all)) : Starts(mixed_from(t, a, _), o => mixed_start(t, o))
      mixed_started.at(t, a, F.permute_two(B.row_at(o, 0n), way(1n, Game.East{}), way(2n, Game.East{})))

# ---- The four draws ----

# A number for each of the four items.
def rolls() -> +List<+List<Nat>>:
  [[0n], [5n], [8n], [10n]]

def under4(xs: +List<Nat>) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{x, r}:
      Nat.is_lt(x, 4n) && under4(r)

def first_under(xs: +List<Nat>, h: M.Yes(under4(xs))) -> M.Yes(Nat.is_lt(G.nth0(xs, 0n), 4n)):
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      M.left(Nat.is_lt(x, 4n), under4(r), h)

def tail_under(xs: +List<Nat>, h: M.Yes(under4(xs))) -> M.Yes(under4(P.tail0(xs))):
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      M.right(Nat.is_lt(x, 4n), under4(r), h)

def cycle_under(n: Nat, xs: +List<Nat>, +all: +List<Nat>, h: M.Yes(under4(xs)), +g: M.Yes(under4(all))) -> M.Yes(Nat.is_lt(X.cycle(n, xs, all), 4n)):
  match n xs:
    case 0n Nil{}:
      first_under(all, g)
    case 0n Con{+x, +r}:
      M.left(Nat.is_lt(x, 4n), under4(r), h)
    case 1n+k Nil{}:
      cycle_under(k, P.tail0(all), all, tail_under(all, g), g)
    case 1n+k Con{+x, +r}:
      cycle_under(k, r, all, M.right(Nat.is_lt(x, 4n), under4(r), h), g)

def nones(more: +List<+List<Nat>>) -> +List<Maybe<&2, Nat>>:
  match more:
    case Nil{}:
      Nil{}
    case Con{x, r}:
      None{} <> nones(r)

def all_nil(more: +List<+List<Nat>>) -> Bool:
  match more:
    case Nil{}:
      True{}
    case Con{Nil{}, r}:
      all_nil(r)
    case Con{Con{x, s}, r}:
      False{}

def dealt_nil(more: +List<+List<Nat>>, +rs: +List<Nat>, h: M.Yes(all_nil(more))) -> {X.dealt(more, rs) == nones(more) : +List<Maybe<&2, Nat>>}:
  match more:
    case Nil{}:
      {==}
    case Con{Nil{}, +r}:
      %Equal.sym(+List<Maybe<&2, Nat>>, X.dealt(r, P.tail0(rs)), nones(r), dealt_nil(r, P.tail0(rs), h)) : {None{} <> _ == None{} <> nones(r) : +List<Maybe<&2, Nat>>}
      {==}
    case Con{Con{+x, +s}, +r}:
      Empty.absurd({X.dealt((x <> s) <> r, rs) == nones((x <> s) <> r) : +List<Maybe<&2, Nat>>}, A.false_true(h))

def among_four(i: Nat, +more: +List<+List<Nat>>, +h: M.Yes(all_nil(more)), low: M.Yes(Nat.is_lt(i, 4n))) -> T.Among(draws(more), Some{i} <> nones(more), rolls()):
  match i:
    case 0n:
      Inl{(%dealt_nil(more, Nil{}, h) : {Some{0n} <> _ == Some{0n} <> X.dealt(more, Nil{}) : +List<Maybe<&2, Nat>>}; {==})}
    case 1n:
      Inr{Inl{(%dealt_nil(more, Nil{}, h) : {Some{1n} <> _ == Some{1n} <> X.dealt(more, Nil{}) : +List<Maybe<&2, Nat>>}; {==})}}
    case 2n:
      Inr{Inr{Inl{(%dealt_nil(more, Nil{}, h) : {Some{2n} <> _ == Some{2n} <> X.dealt(more, Nil{}) : +List<Maybe<&2, Nat>>}; {==})}}}
    case 3n:
      Inr{Inr{Inr{Inl{(%dealt_nil(more, Nil{}, h) : {Some{3n} <> _ == Some{3n} <> X.dealt(more, Nil{}) : +List<Maybe<&2, Nat>>}; {==})}}}}
    case 4n++j:
      Empty.absurd(T.Among(draws(more), Some{4n+j} <> nones(more), rolls()), A.not_lt_zero(j, low))

# Whatever the numbers of a tick are, the draw is one of the four.
def one_of_four(+more: +List<+List<Nat>>, +h: M.Yes(all_nil(more)), +rs: +List<Nat>) -> T.Among(draws(more), X.dealt(draws(more), rs), rolls()):
  %Equal.sym(+List<Maybe<&2, Nat>>, X.dealt(more, P.tail0(rs)), nones(more), dealt_nil(more, P.tail0(rs), h)) :
    T.Among(draws(more), Some{X.drawn([0n, 0n, 0n, 0n, 0n, 1n, 1n, 1n, 2n, 2n, 3n, 3n], P.head0(rs))} <> _, rolls())
  among_four(X.drawn([0n, 0n, 0n, 0n, 0n, 1n, 1n, 1n, 2n, 2n, 3n, 3n], P.head0(rs)), more, h,
    cycle_under(P.head0(rs), [0n, 0n, 0n, 0n, 0n, 1n, 1n, 1n, 2n, 2n, 3n, 3n], [0n, 0n, 0n, 0n, 0n, 1n, 1n, 1n, 2n, 2n, 3n, 3n], {==}, {==}))
