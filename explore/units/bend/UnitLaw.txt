import Base
import ../Inventory.bend as I
import ../Objective.bend as O
import ./AnySupply.bend as S
import ./Game.bend as Game
import ./Machine.bend as M
import ./Rate.bend as R
import ./UnitFair.bend as F
import ./UnitMachine.bend as U

# The law for a print that builds a tier 1 unit from bought items: what a
# design is, when it is legal, when it keeps a request, and what best means.
#
# The words are those of Rule.works and the port rules (PORTS.md): inlets on the
# edge of the box, one item each, no two in one block; a power node of the
# print's own, small or large; the whole box counts; every inlet brings at
# least its guarantee in every stretch in which it isn't full.
#
# Legal is about any design, whatever is in it. Whether it keeps its request is
# defined for plain designs only: one conveyor for each item, facing the factory
# and fed from behind. So "best" says more than it has to: the rivals only have
# to be legal, whether they run or not.

# ---- The units (Blocks.java:6302-6418, UNITS.md) ----

type Stuff is Data:
  Silicon{}
  Lead{}
  Coal{}
  Titanium{}
  Metaglass{}

def same(x: Stuff, y: Stuff) -> Bool:
  match x y:
    case Silicon{} Silicon{}:
      True{}
    case Lead{} Lead{}:
      True{}
    case Coal{} Coal{}:
      True{}
    case Titanium{} Titanium{}:
      True{}
    case Metaglass{} Metaglass{}:
      True{}
    case _ _:
      False{}

type Unit1 is Data:
  Dagger{}
  Crawler{}
  Nova{}
  Flare{}
  Mono{}
  Risso{}
  Retusa{}

# room: what the factory holds of the item, twice the most any of its units takes.
type Need is Data:
  Need{item: Stuff, amount: Nat, room: Nat}

def needs(u: Unit1) -> +List<Need>:
  match u:
    case Dagger{}:
      [Need{Silicon{}, 10n, 60n}, Need{Lead{}, 10n, 40n}]
    case Crawler{}:
      [Need{Silicon{}, 8n, 60n}, Need{Coal{}, 10n, 20n}]
    case Nova{}:
      [Need{Silicon{}, 30n, 60n}, Need{Lead{}, 20n, 40n}, Need{Titanium{}, 20n, 40n}]
    case Flare{}:
      [Need{Silicon{}, 15n, 60n}]
    case Mono{}:
      [Need{Silicon{}, 30n, 60n}, Need{Lead{}, 15n, 30n}]
    case Risso{}:
      [Need{Silicon{}, 20n, 40n}, Need{Metaglass{}, 35n, 70n}]
    case Retusa{}:
      [Need{Silicon{}, 15n, 40n}, Need{Titanium{}, 20n, 40n}]

# In ticks.
def time(u: Unit1) -> Nat:
  match u:
    case Dagger{}:
      900n
    case Crawler{}:
      600n
    case Nova{}:
      2400n
    case Flare{}:
      900n
    case Mono{}:
      2100n
    case Risso{}:
      2700n
    case Retusa{}:
      2100n

# The ground, air or naval factory's cost.
def factory_cost(u: Unit1) -> Nat:
  match u:
    case Dagger{}:
      250n
    case Crawler{}:
      250n
    case Nova{}:
      250n
    case Flare{}:
      190n
    case Mono{}:
      190n
    case Risso{}:
      400n
    case Retusa{}:
      400n

def same_unit(u: Unit1, v: Unit1) -> Bool:
  match u v:
    case Dagger{} Dagger{}:
      True{}
    case Crawler{} Crawler{}:
      True{}
    case Nova{} Nova{}:
      True{}
    case Flare{} Flare{}:
      True{}
    case Mono{} Mono{}:
      True{}
    case Risso{} Risso{}:
      True{}
    case Retusa{} Retusa{}:
      True{}
    case _ _:
      False{}

# ---- Designs ----

# Factory: unit is its plan, exit the side units leave by. Inlet: a conveyor or
# another distribution block of size n x n that brings item in; from is the way
# the items travel as they enter. Extra: any other block.
type Block is Data:
  Factory{unit: Unit1, exit: Game.Rot}
  Conveyor{rot: Game.Rot, item: Stuff, from: Game.Rot}
  Inlet{size: Nat, cost: Nat, item: Stuff, from: Game.Rot}
  Node{}
  LargeNode{}
  Extra{size: Nat, cost: Nat}

# x, y: the lower left tile.
type Part is Data:
  Part{block: Block, x: Nat, y: Nat}

type Design is Data:
  Design{width: Nat, height: Nat, parts: +List<Part>}

def size(b: Block) -> Nat:
  match b:
    case Factory{u, r}:
      3n
    case Conveyor{r, i, f}:
      1n
    case Inlet{n, c, i, f}:
      n
    case Node{}:
      1n
    case LargeNode{}:
      2n
    case Extra{n, c}:
      n

def cost(b: Block) -> Nat:
  match b:
    case Factory{u, r}:
      factory_cost(u)
    case Conveyor{r, i, f}:
      1n
    case Inlet{n, c, i, f}:
      c
    case Node{}:
      8n
    case LargeNode{}:
      18n
    case Extra{n, c}:
      c

def costs(ps: +List<Part>) -> Nat:
  match ps:
    case Nil{}:
      0n
    case Con{Part{b, x, y}, r}:
      Nat.add(cost(b), costs(r))

def area(d: Design) -> Nat:
  match d:
    case Design{w, h, ps}:
      Nat.mul(w, h)

def total(d: Design) -> Nat:
  match d:
    case Design{w, h, ps}:
      costs(ps)

def parts_of(d: Design) -> +List<Part>:
  match d:
    case Design{w, h, ps}:
      ps

# ---- Legal ----

# Two spans of n and m tiles that start at x and y share none.
def beside(+x: Nat, +n: Nat, +y: Nat, +m: Nat) -> Bool:
  Nat.is_le(Nat.add(x, n), y) || Nat.is_le(Nat.add(y, m), x)

def apart(p: Part, q: Part) -> Bool:
  match p q:
    case Part{+b, x, y} Part{+c, u, v}:
      beside(x, size(b), u, size(c)) || beside(y, size(b), v, size(c))

def apart_all(+p: Part, qs: +List<Part>) -> Bool:
  match qs:
    case Nil{}:
      True{}
    case Con{q, r}:
      apart(p, q) && apart_all(p, r)

def disjoint(ps: +List<Part>) -> Bool:
  match ps:
    case Nil{}:
      True{}
    case Con{+p, +r}:
      apart_all(p, r) && disjoint(r)

def inside(+w: Nat, +h: Nat, p: Part) -> Bool:
  match p:
    case Part{+b, x, y}:
      Nat.is_le(Nat.add(x, size(b)), w) && Nat.is_le(Nat.add(y, size(b)), h)

# Is the block at the edge that items travelling this way cross?
def at_edge(from: Game.Rot, +w: Nat, +h: Nat, +x: Nat, +y: Nat, +n: Nat) -> Bool:
  match from:
    case Game.East{}:
      Nat.is_eq(x, 0n)
    case Game.North{}:
      Nat.is_eq(y, 0n)
    case Game.West{}:
      Nat.is_eq(Nat.add(x, n), w)
    case Game.South{}:
      Nat.is_eq(Nat.add(y, n), h)

# An inlet is at the edge. Every distribution block costs something and has a tile.
def sound(+w: Nat, +h: Nat, p: Part) -> Bool:
  match p:
    case Part{Conveyor{r, i, f}, +x, +y}:
      at_edge(f, w, h, x, y, 1n)
    case Part{Inlet{+n, c, i, f}, +x, +y}:
      (Nat.is_le(1n, n) && Nat.is_le(1n, c)) && at_edge(f, w, h, x, y, n)
    case _:
      True{}

def placed(ps: +List<Part>, +w: Nat, +h: Nat) -> Bool:
  match ps:
    case Nil{}:
      True{}
    case Con{+p, r}:
      (inside(w, h, p) && sound(w, h, p)) && placed(r, w, h)

def is_factory(+u: Unit1, p: Part) -> Bool:
  match p:
    case Part{Factory{v, r}, x, y}:
      same_unit(u, v)
    case _:
      False{}

def is_node(p: Part) -> Bool:
  match p:
    case Part{Node{}, x, y}:
      True{}
    case Part{LargeNode{}, x, y}:
      True{}
    case _:
      False{}

def brings(+i: Stuff, p: Part) -> Bool:
  match p:
    case Part{Conveyor{r, j, f}, x, y}:
      same(i, j)
    case Part{Inlet{n, c, j, f}, x, y}:
      same(i, j)
    case _:
      False{}

def some_factory(ps: +List<Part>, +u: Unit1) -> Bool:
  match ps:
    case Nil{}:
      False{}
    case Con{p, r}:
      is_factory(u, p) || some_factory(r, u)

def some_node(ps: +List<Part>) -> Bool:
  match ps:
    case Nil{}:
      False{}
    case Con{p, r}:
      is_node(p) || some_node(r)

def some_inlet(ps: +List<Part>, +i: Stuff) -> Bool:
  match ps:
    case Nil{}:
      False{}
    case Con{p, r}:
      brings(i, p) || some_inlet(r, i)

def fed(ns: +List<Need>, +ps: +List<Part>) -> Bool:
  match ns:
    case Nil{}:
      True{}
    case Con{Need{i, a, m}, r}:
      some_inlet(ps, i) && fed(r, ps)

# What every print that builds u from bought items has to have.
def legal(+u: Unit1, d: Design) -> Bool:
  match d:
    case Design{+w, +h, +ps}:
      (placed(ps, w, h) && disjoint(ps)) && ((some_factory(ps, u) && some_node(ps)) && fed(needs(u), ps))

# ---- Plain designs ----

# The tile before a conveyor at x, y is one of the factory's at fx, fy.
def meets(rot: Game.Rot, +x: Nat, +y: Nat, +fx: Nat, +fy: Nat) -> Bool:
  match rot:
    case Game.East{}:
      Nat.is_eq(1n+x, fx) && (Nat.is_le(fy, y) && Nat.is_lt(y, Nat.add(fy, 3n)))
    case Game.North{}:
      Nat.is_eq(1n+y, fy) && (Nat.is_le(fx, x) && Nat.is_lt(x, Nat.add(fx, 3n)))
    case Game.West{}:
      Nat.is_eq(x, Nat.add(fx, 3n)) && (Nat.is_le(fy, y) && Nat.is_lt(y, Nat.add(fy, 3n)))
    case Game.South{}:
      Nat.is_eq(y, Nat.add(fy, 3n)) && (Nat.is_le(fx, x) && Nat.is_lt(x, Nat.add(fx, 3n)))

def same_rot(r: Game.Rot, s: Game.Rot) -> Bool:
  match r s:
    case Game.East{} Game.East{}:
      True{}
    case Game.North{} Game.North{}:
      True{}
    case Game.West{} Game.West{}:
      True{}
    case Game.South{} Game.South{}:
      True{}
    case _ _:
      False{}

# Twice the way from a node's middle, at 2 x + n, to the factory's nearest edge, in one direction.
def way(+mid: Nat, +f: Nat) -> Nat:
  Nat.add(Nat.sub(Nat.double(f), mid), Nat.sub(mid, Nat.add(6n, Nat.double(f))))

def in_reach(+n: Nat, +range: Nat, +x: Nat, +y: Nat, +fx: Nat, +fy: Nat) -> Bool:
  Nat.is_lt(Nat.add(M.square(way(Nat.add(n, Nat.double(x)), fx)), M.square(way(Nat.add(n, Nat.double(y)), fy))), Nat.mul(4n, M.square(range)))

# The unit leaves the box at once. Not to the west: there the first unit that walks or swims
# takes 14 ticks longer (UNITS.md), which UnitMachine doesn't have.
def exits(rot: Game.Rot, +w: Nat, +h: Nat, +fx: Nat, +fy: Nat) -> Bool:
  match rot:
    case Game.East{}:
      Nat.is_eq(Nat.add(fx, 3n), w)
    case Game.North{}:
      Nat.is_eq(Nat.add(fy, 3n), h)
    case Game.West{}:
      False{}
    case Game.South{}:
      Nat.is_eq(fy, 0n)

# After the factory: conveyors for exactly these items in this order, then one
# node within reach (6 or 15 tiles, Blocks.java:2486 and :2495). The grid links to the node.
def served(ns: +List<Need>, ps: +List<Part>, +fx: Nat, +fy: Nat) -> Bool:
  match ns ps:
    case Nil{} Con{Part{Node{}, x, y}, Nil{}}:
      in_reach(1n, 6n, x, y, fx, fy)
    case Nil{} Con{Part{LargeNode{}, x, y}, Nil{}}:
      in_reach(2n, 15n, x, y, fx, fy)
    case Con{Need{i, a, m}, more} Con{Part{Conveyor{+r, j, f}, x, y}, rest}:
      (same(i, j) && (same_rot(r, f) && meets(r, x, y, fx, fy))) && served(more, rest, fx, fy)
    case _ _:
      False{}

def plain(+u: Unit1, d: Design) -> Bool:
  match d:
    case Design{+w, +h, Con{Part{Factory{v, r}, +fx, +fy}, rest}}:
      (same_unit(u, v) && exits(r, w, h, fx, fy)) && served(needs(u), rest, fx, fy)
    case _:
      False{}

# ---- Running ----

def first(es: +List<+List<Bool>>) -> +List<Bool>:
  match es:
    case Nil{}:
      Nil{}
    case Con{e, r}:
      e

def others(es: +List<+List<Bool>>) -> +List<+List<Bool>>:
  match es:
    case Nil{}:
      Nil{}
    case Con{e, r}:
      r

# es: for each conveyor and each tick, whether it updates before the factory.
def lanes(ns: +List<Need>, +es: +List<+List<Bool>>) -> +List<U.Lane>:
  match ns:
    case Nil{}:
      Nil{}
    case Con{Need{i, a, m}, r}:
      U.Lane{first(es), a, m, U.Side{0n, U.B0{}}, 0n} <> lanes(r, others(es))

def start(u: Unit1, +es: +List<+List<Bool>>) -> U.Print:
  U.Print{0n, lanes(needs(u), es)}

# The guarantees gs are enough for r units a tick.
def enough(ns: +List<Need>, gs: +List<R.Rate>, +r: R.Rate) -> Bool:
  match ns gs:
    case Nil{} _:
      True{}
    case Con{n, m} Nil{}:
      False{}
    case Con{Need{i, a, room}, more} Con{g, rest}:
      R.is_le(R.scale(a, r), g) && enough(more, rest, r)

# For any guarantees that are enough, any arrivals that keep them and any order of
# the blocks in each tick: as many units leave as asked for, but for a number that doesn't grow.
def keeps(+u: Unit1, +r: R.Rate) -> Type:
  @+es:+List<+List<Bool>> -> @+gs:+List<R.Rate> -> M.Yes(enough(needs(u), gs, r)) ->
    &c:Nat -> @+w:+List<S.Haul> -> F.Fair(gs, w, time(u), start(u, es)) ->
      I.covers(Nat.mul(R.num(r), S.ticks(w)), Nat.add(Nat.mul(R.den(r), U.left(w, time(u), start(u, es))), c))

# One copy of d serves r units of u a tick.
def works(+u: Unit1, +r: R.Rate, +d: Design) -> Type:
  M.Yes(legal(u, d)) & (M.Yes(plain(u, d)) & keeps(u, r))

# The least score, then the fewest copies, then the least cost: d in one copy
# against every legal design in any number of copies.
def Best(+u: Unit1, +d: Design) -> Type:
  @+e:Design -> @+n:Nat -> M.Yes(Nat.is_le(1n, n)) -> M.Yes(legal(u, e)) ->
    O.no_worse(area(d), 1n, total(d), area(e), n, Nat.mul(n, total(e)))

# ---- The prints ----

# The factory stands on the left, its exit to the south; in the last
# column the conveyors, from below, then the node.
def column(ns: +List<Need>, +y: Nat) -> +List<Part>:
  match ns:
    case Nil{}:
      [Part{Node{}, 3n, y}]
    case Con{Need{i, a, m}, r}:
      Part{Conveyor{Game.West{}, i, Game.West{}}, 3n, y} <> column(r, 1n+y)

def print(+u: Unit1) -> Design:
  Design{4n, 3n, Part{Factory{u, Game.South{}}, 0n, 0n} <> column(needs(u), 0n)}

# At most two items: the conveyors and the node fit in three tiles. Only the nova takes three: UnitNova.bend.
def few(u: Unit1) -> Bool:
  match u:
    case Nova{}:
      False{}
    case _:
      True{}
