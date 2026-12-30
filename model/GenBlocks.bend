import Base
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate

# The tick model of Blocks.bend for any recipe that only needs items and power.
# GEN.md explains how to use it.
#
# An item is its place in the recipe's list of items, which is in the order of
# the game's ids. What a block holds is a list with one number for each of them.
# A block that makes something carries its data with it (Maker), so a print can
# hold any of them. All else is as in Blocks.bend: what doesn't deal with items or
# with the blocks that make them is used from there (B.), the rest is restated in
# the same words by explore/recipe/port.py. GenSame.bend proves that with the recipe of
# silicon it is the same machine.
#
# Sources are below core/src/mindustry/ of v160.9.

# ---- One number for each item ----
def nth0(xs: +List<Nat>, i: Nat) -> Nat:
  match xs i:
    case Nil{} _:
      0n
    case Con{x, r} 0n:
      x
    case Con{x, r} 1n+k:
      nth0(r, k)

def set_at(xs: +List<Nat>, i: Nat, v: Nat) -> +List<Nat>:
  match xs i:
    case Nil{} _:
      Nil{}
    case Con{x, r} 0n:
      v <> r
    case Con{x, r} 1n+k:
      x <> set_at(r, k, v)

def more_at(xs: +List<Nat>, i: Nat) -> +List<Nat>:
  match xs i:
    case Nil{} _:
      Nil{}
    case Con{x, r} 0n:
      (1n+x) <> r
    case Con{x, r} 1n+k:
      x <> more_at(r, k)

def less_at(xs: +List<Nat>, i: Nat) -> +List<Nat>:
  match xs i:
    case Nil{} _:
      Nil{}
    case Con{x, r} 0n:
      Nat.sub(x, 1n) <> r
    case Con{x, r} 1n+k:
      x <> less_at(r, k)

def sum(xs: +List<Nat>) -> Nat:
  match xs:
    case Nil{}:
      0n
    case Con{x, Nil{}}:
      x
    case Con{x, r}:
      Nat.add(x, sum(r))

def zeros0(n: Nat) -> +List<Nat>:
  match n:
    case 0n:
      Nil{}
    case 1n+k:
      0n <> zeros0(k)

# ---- The recipe ----

# A block that makes one kind of item (GenericCrafter; the silicon crucible is
# an AttributeCrafter, which is the same on ground without heat).
#
# name:    a number of its own (in GenRecipes its place in explore/facts/facts.json)
# size, cost: tiles a side, and items to build it, summed over item types
# power:   whether it uses power
# ticks:   craftTime
# gain:    1f / craftTime, in units of 1 / whole
# whole:   1f in these units
# cap:     itemCapacity, the same for every item it takes or makes
# fill:    how much of a full block one item is, in the recipe's grain: grain / cap
# needs:   how many of each item a craft takes
# makes, count: the item a craft makes, and how many
type Maker is Data:
  Maker{name: Nat, size: Nat, cost: Nat, power: Bool, ticks: Nat, gain: U32, whole: U32, cap: Nat, fill: Nat,
    needs: +List<Nat>, makes: Nat, count: Nat}

def maker_size(k: Maker) -> Nat:
  match k:
    case Maker{name, size, cost, power, ticks, gain, whole, cap, fill, needs, makes, count}:
      size

def maker_cost(k: Maker) -> Nat:
  match k:
    case Maker{name, size, cost, power, ticks, gain, whole, cap, fill, needs, makes, count}:
      cost

def power_of(k: Maker) -> Bool:
  match k:
    case Maker{name, size, cost, power, ticks, gain, whole, cap, fill, needs, makes, count}:
      power

def whole_of(k: Maker) -> U32:
  match k:
    case Maker{name, size, cost, power, ticks, gain, whole, cap, fill, needs, makes, count}:
      whole

def cap_of(k: Maker) -> Nat:
  match k:
    case Maker{name, size, cost, power, ticks, gain, whole, cap, fill, needs, makes, count}:
      cap

def fill_of(k: Maker) -> Nat:
  match k:
    case Maker{name, size, cost, power, ticks, gain, whole, cap, fill, needs, makes, count}:
      fill

def makes_of(k: Maker) -> Nat:
  match k:
    case Maker{name, size, cost, power, ticks, gain, whole, cap, fill, needs, makes, count}:
      makes

def count_of(k: Maker) -> Nat:
  match k:
    case Maker{name, size, cost, power, ticks, gain, whole, cap, fill, needs, makes, count}:
      count

def gain_of(k: Maker) -> U32:
  match k:
    case Maker{name, size, cost, power, ticks, gain, whole, cap, fill, needs, makes, count}:
      gain

def name_of(k: Maker) -> Nat:
  match k:
    case Maker{name, size, cost, power, ticks, gain, whole, cap, fill, needs, makes, count}:
      name

def ticks_of(k: Maker) -> Nat:
  match k:
    case Maker{name, size, cost, power, ticks, gain, whole, cap, fill, needs, makes, count}:
      ticks

def needs_of(k: Maker) -> +List<Nat>:
  match k:
    case Maker{name, size, cost, power, ticks, gain, whole, cap, fill, needs, makes, count}:
      needs

# How finely an unloader compares how full its neighbours are. full: the common
# multiple of all capacities (1, 3 and 10 of the transport blocks and those of the
# makers); belt: full / 3; bridge: full / 10.
type Grain is Data:
  Grain{full: Nat, belt: Nat, bridge: Nat}

# The work that one item of the goal takes from the makers with this name: ticks.
type Toil is Data:
  Toil{name: Nat, ticks: Rate.Rate}

# items:  the game's ids of the items, in rising order
# goal:   the place of the item that is wanted
# first:  the item an unset unloader starts after (Unloader.rotations is 0, the
#         game's first item, copper: its own place if copper is in the list, else the last place)
# makers: the blocks that may stand in a print
# uses:   how much of each item from outside goes into one item of the goal
# toils:  what the makers have to do for one item of the goal
type Recipe is Data:
  Recipe{items: +List<Nat>, goal: Nat, first: Nat, grain: Grain, makers: +List<Maker>, uses: +List<Rate.Rate>,
    toils: +List<Toil>}

def kinds_of(r: Recipe) -> Nat:
  match r:
    case Recipe{items, goal, first, grain, makers, uses, toils}:
      List.length(&2, Nat, items)

def goal_of(r: Recipe) -> Nat:
  match r:
    case Recipe{items, goal, first, grain, makers, uses, toils}:
      goal

def first_of(r: Recipe) -> Nat:
  match r:
    case Recipe{items, goal, first, grain, makers, uses, toils}:
      first

def grain_of(r: Recipe) -> Grain:
  match r:
    case Recipe{items, goal, first, grain, makers, uses, toils}:
      grain

def recipe_items(r: Recipe) -> +List<Nat>:
  match r:
    case Recipe{items, goal, first, grain, makers, uses, toils}:
      items

def makers_of(r: Recipe) -> +List<Maker>:
  match r:
    case Recipe{items, goal, first, grain, makers, uses, toils}:
      makers

def uses_of(r: Recipe) -> +List<Rate.Rate>:
  match r:
    case Recipe{items, goal, first, grain, makers, uses, toils}:
      uses

def toils_of(r: Recipe) -> +List<Toil>:
  match r:
    case Recipe{items, goal, first, grain, makers, uses, toils}:
      toils

# ---- Vocabulary ----

# Items on a belt, front first.
type Load is Data:
  Empty{}
  One{a: Nat, p: U32}
  Two{a: Nat, p: U32, b: Nat, q: U32}
  Three{a: Nat, p: U32, b: Nat, q: U32, c: Nat, r: U32}

def push(load: Load, item: Nat, y: U32) -> Maybe<&2, Load>:
  match load:
    case Empty{}:
      Some{One{item, y}}
    case One{a, p}:
      Some{Two{a, p, item, y}}
    case Two{a, p, b, q}:
      Some{Three{a, p, b, q, item, y}}
    case Three{a, p, b, q, c, r}:
      None{}

# Factory: a block that makes something. Large: the large power node
# (power-node-large), which Blocks.bend doesn't have. The others as there.
type Block is Data:
  Factory{maker: Maker}
  Node{}
  Large{}
  Conveyor{}
  Titanium{}
  Armored{}
  Plastanium{}
  Junction{}
  Bridge{}
  Phase{}
  Sorter{}
  Inverted{}
  Router{}
  Distributor{}
  Overflow{}
  Underflow{}
  Unloader{}
  Driver{}
  Void{}

# x, y is the lower left tile. item is the setting of a sorter or unloader,
# to the absolute target of a bridge, links those of a node.
type Tile is Data:
  Tile{block: Block, x: Nat, y: Nat, rot: Game.Rot, item: Maybe<&2, Nat>, to: Maybe<&2, Game.Link>,
    links: +List<Game.Link>}

type Layout is Data:
  Layout{width: Nat, height: Nat, tiles: +List<Tile>}

def size(b: Block) -> Nat:
  match b:
    case Factory{k}:
      maker_size(k)
    case Large{}:
      2n
    case Distributor{}:
      2n
    case Driver{}:
      3n
    case o:
      1n

# Construction items, summed over item types (content/Blocks.java).
def cost(b: Block) -> Nat:
  match b:
    case Factory{k}:
      maker_cost(k)
    case Node{}:
      8n
    case Large{}:
      18n
    case Conveyor{}:
      1n
    case Titanium{}:
      3n
    case Armored{}:
      3n
    case Plastanium{}:
      3n
    case Junction{}:
      3n
    case Bridge{}:
      12n
    case Phase{}:
      32n
    case Sorter{}:
      4n
    case Inverted{}:
      4n
    case Router{}:
      3n
    case Distributor{}:
      8n
    case Overflow{}:
      6n
    case Underflow{}:
      6n
    case Unloader{}:
      55n
    case Driver{}:
      375n
    case Void{}:
      0n

type Part is Data:
  # front is the block it faces; aligned: that is a belt facing the same way.
  Track{speed: U32, armored: Bool, rot: Game.Rot, front: Maybe<&2, Nat>, aligned: Bool}
  # powered: it has the power it needs, once power is on (late) or from the start.
  Oven{powered: Bool, late: Bool, gain: U32, full: U32, near: +List<B.Way>}
  # Router and distributor.
  Hub{near: +List<B.Way>}
  Cross{near: B.Four}
  # Bridge and phase conveyor. to: the valid link. open: sides no link comes in from.
  Span{phase: Bool, powered: Bool, to: Maybe<&2, B.Way>, open: B.Sides, near: +List<B.Way>}
  Gate{kind: B.Valve, item: Maybe<&2, Nat>, near: B.Four}
  # unit is added each tick; a move costs full.
  Lifter{item: Maybe<&2, Nat>, kinds: Nat, grain: Grain, unit: U32, full: U32}
  # Plastanium conveyor. front: the block it points at.
  Stack{dock: B.Dock, front: Maybe<&2, Nat>, near: +List<B.Way>}
  # The goal is counted; any other item is a fault.
  Sink{goal: Nat}
  Fixed{}

# An item in a queue and its age at the owner's next update.
type Parcel is Data:
  Parcel{item: Nat, age: Nat}

type Cell is Data:
  Belt{load: Load, low: U32, nap: Nat}
  # held: how much of each item, those it needs and the one it makes.
  Craft{maker: Maker, held: +List<Nat>, progress: U32, turn: Nat}
  # turns: where the next search of the neighbours starts, per item.
  Held{item: Maybe<&2, Nat>, from: Nat, gate: Bool, age: Nat, turns: +List<Nat>}
  # seen: the tick's parity at the last update.
  Lanes{seen: Bool, e: +List<Parcel>, n: +List<Parcel>, w: +List<Parcel>, s: +List<Parcel>}
  # take: the item the next take starts at. count and had are the phase conveyor's.
  Stock{held: +List<Nat>, take: Nat, turn: Nat, buffer: +List<Parcel>, count: Nat, had: Bool}
  Flips{e: Bool, n: Bool, w: Bool, s: Bool}
  Lift{timer: U32, last: Nat, partners: +List<B.Partner>}
  # A stack of count items of the kind last. cool: updates until the cooldown is 0; warm: how many
  # more looks find it above 1 (2 after sending a stack, 1 after getting one, 4/60 less each update).
  Tray{last: Maybe<&2, Nat>, count: Nat, full: Bool, cool: Nat, warm: Nat, turn: Nat}
  Still{}

type Work is Data:
  Work{cells: +List<Cell>, done: +List<Nat>, todo: +List<Nat>, sold: Nat, wrong: Bool, lost: Bool}

type Moved is Data:
  Moved{cell: Cell, work: Work}

def cells_of(w: Work) -> +List<Cell>:
  match w:
    case Work{cells, done, todo, sold, wrong, lost}:
      cells

def lose(w: Work) -> Work:
  match w:
    case Work{cells, done, todo, sold, wrong, lost}:
      Work{cells, done, todo, sold, wrong, True{}}

def part_at(parts: +List<Part>, i: Maybe<&2, Nat>) -> Maybe<&2, Part>:
  match i:
    case None{}:
      None{}
    case Some{k}:
      List.get(&2, Part, parts, k)

def cell_at(cells: +List<Cell>, i: Maybe<&2, Nat>) -> Maybe<&2, Cell>:
  match i:
    case None{}:
      None{}
    case Some{k}:
      List.get(&2, Cell, cells, k)

def same_set(set: Maybe<&2, Nat>, item: Nat) -> Bool:
  match set:
    case None{}:
      False{}
    case Some{i}:
      Nat.is_eq(i, item)

# ---- Accepting: acceptItem ----
def qlen(w: +List<Parcel>) -> Nat:
  match w:
    case Nil{}:
      0n
    case Con{h, t}:
      1n+qlen(t)

def queued(ok: Bool, q: +List<Parcel>, item: Nat, age: Nat) -> Maybe<&2, +List<Parcel>>:
  match ok:
    case True{}:
      Some{List.append(&2, Parcel, q, [Parcel{item, age}])}
    case False{}:
      None{}

def belted(l: Maybe<&2, Load>, low: U32) -> Maybe<&2, Cell>:
  match l:
    case None{}:
      None{}
    case Some{v}:
      Some{Belt{v, low, 0n}}

def belt_in(free: Bool, load: Load, item: Nat, y: U32, low: U32) -> Maybe<&2, Cell>:
  match free:
    case False{}:
      None{}
    case True{}:
      belted(push(load, item, y), low)

# Conveyor.acceptItem and ArmoredConveyor's: from behind or the side, never
# head-on; an armored belt takes a side entry only from a conveyor.
def belt_take(e: M.Exit, +armored: Bool, +belt: Bool, load: Load, item: Nat, +low: U32) -> Maybe<&2, Cell>:
  match e:
    case M.Into{k, +side}:
      belt_in(M.open(low, side) && (Bool.not(armored) || (belt || Bool.not(side))), load, item, M.entry(side), low)
    case o:
      None{}

def guard(ok: Bool, c: Cell) -> Maybe<&2, Cell>:
  match ok:
    case True{}:
      Some{c}
    case False{}:
      None{}

def needed(n: Nat) -> Bool:
  Nat.is_lt(0n, n)

# GenericCrafter.acceptItem: what a craft needs, each below its capacity.
def oven_take(+k: Maker, +held: +List<Nat>, progress: U32, turn: Nat, +item: Nat) -> Maybe<&2, Cell>:
  guard(needed(nth0(needs_of(k), item)) && Nat.is_lt(nth0(held, item), cap_of(k)), Craft{k, more_at(held, item), progress, turn})

# Router.acceptItem: only when empty.
def hub_take(held: Maybe<&2, Nat>, +f: B.From, item: Nat, turns: +List<Nat>) -> Maybe<&2, Cell>:
  match held:
    case None{}:
      Some{Held{Some{item}, B.index_of(f), B.over_of(f), 0n, turns}}
    case Some{i}:
      None{}

def lane_ok(q: +List<Parcel>, to: Maybe<&2, Nat>) -> Bool:
  Nat.is_lt(qlen(q), 6n) && B.is_some(to)

def add(q: +List<Parcel>, item: Nat, age: Nat) -> +List<Parcel>:
  List.append(&2, Parcel, q, [Parcel{item, age}])

# Junction.acceptItem: room in the lane of this direction and some block beyond.
def cross_take(+near: B.Four, +seen: Bool, +e: +List<Parcel>, +n: +List<Parcel>, +w: +List<Parcel>, +s: +List<Parcel>,
  dir: Game.Rot, item: Nat, tock: Bool) -> Maybe<&2, Cell>:
  match dir:
    case Game.East{}:
      guard(lane_ok(e, B.pick4(near, Game.East{})), Lanes{seen, add(e, item, B.fresh_age(seen, tock)), n, w, s})
    case Game.North{}:
      guard(lane_ok(n, B.pick4(near, Game.North{})), Lanes{seen, e, add(n, item, B.fresh_age(seen, tock)), w, s})
    case Game.West{}:
      guard(lane_ok(w, B.pick4(near, Game.West{})), Lanes{seen, e, n, add(w, item, B.fresh_age(seen, tock)), s})
    case Game.South{}:
      guard(lane_ok(s, B.pick4(near, Game.South{})), Lanes{seen, e, n, w, add(s, item, B.fresh_age(seen, tock))})

# ItemBridge.acceptItem: fewer than 10 items (those on the link don't count),
# from a bridge linked to it, or from the sides if it has a link itself.
def span_take(to: Maybe<&2, B.Way>, +held: +List<Nat>, take: Nat, turn: Nat, buffer: +List<Parcel>, count: Nat, had: Bool,
  dir: Game.Rot, f: B.From, item: Nat) -> Maybe<&2, Cell>:
  guard(Nat.is_lt(sum(held), 10n) && (B.link_of(f) || B.not_ahead(to, dir)),
    Stock{more_at(held, item), take, turn, buffer, count, had})

def is_item(a: Maybe<&2, Nat>, item: Nat) -> Bool:
  match a:
    case None{}:
      False{}
    case Some{i}:
      Nat.is_eq(i, item)

def tray_in(ok: Bool, item: Nat, count: Nat, cool: Nat, warm: Nat, turn: Nat) -> Maybe<&2, Cell>:
  match ok:
    case True{}:
      Some{Tray{Some{item}, 1n+count, True{}, cool, warm, turn}}
    case False{}:
      None{}

# StackConveyor.acceptItem: only a loading one, cooled to 1, with room, holding nothing else, and
# not from the block it points at.
def tray_take(dock: B.Dock, front: Maybe<&2, Nat>, last: Maybe<&2, Nat>, +count: Nat, cool: Nat, +warm: Nat,
  turn: Nat, f: B.From, +item: Nat) -> Maybe<&2, Cell>:
  tray_in(B.loads(dock) && (Nat.is_eq(warm, 0n) && ((Nat.is_eq(count, 0n) || is_item(last, item)) &&
    (Nat.is_lt(count, 10n) && Bool.not(B.is_place(front, B.index_of(f)))))), item, count, cool, warm, turn)

# acceptItem and handleItem of a block that holds items: its cell with the item added.
def take(part: Maybe<&2, Part>, cell: Maybe<&2, Cell>, +dir: Game.Rot, +f: B.From, item: Nat, tock: Bool) ->
    Maybe<&2, Cell>:
  match part:
    case Some{Track{speed, armored, rot, front, aligned}}:
      match cell:
        case Some{Belt{load, low, nap}}:
          belt_take(M.meet(0n, dir, rot), armored, B.belt_of(f), load, item, low)
        case o:
          None{}
    case Some{Oven{powered, late, gain, full, near}}:
      match cell:
        case Some{Craft{k, held, progress, turn}}:
          oven_take(k, held, progress, turn, item)
        case o:
          None{}
    case Some{Hub{near}}:
      match cell:
        case Some{Held{held, from, gate, age, turns}}:
          hub_take(held, f, item, turns)
        case o:
          None{}
    case Some{Cross{near}}:
      match cell:
        case Some{Lanes{seen, e, n, w, s}}:
          cross_take(near, seen, e, n, w, s, dir, item, tock)
        case o:
          None{}
    case Some{Span{phase, powered, to, open, near}}:
      match cell:
        case Some{Stock{held, tk, turn, buffer, count, had}}:
          span_take(to, held, tk, turn, buffer, count, had, dir, f, item)
        case o:
          None{}
    case Some{Stack{dock, front, near}}:
      match cell:
        case Some{Tray{last, count, full, cool, warm, turn}}:
          tray_take(dock, front, last, count, cool, warm, turn, f, item)
        case o:
          None{}
    case o:
      None{}

# A sorter sends its item straight on; an inverted one every other item.
def straight(kind: B.Valve, set: Maybe<&2, Nat>, item: Nat) -> Bool:
  match kind:
    case B.Sort{}:
      same_set(set, item)
    case B.Invert{}:
      Bool.not(same_set(set, item))
    case o:
      False{}

def taken(c: Maybe<&2, Cell>) -> Bool:
  match c:
    case None{}:
      False{}
    case Some{v}:
      True{}

# acceptItem(source, item) of the block `me`. A sorter or gate asks the blocks
# it could hand on to; two in a row work and a third refuses, so fuel 3 is enough.
def accepts(fuel: Nat, +parts: +List<Part>, +cells: +List<Cell>, +me: Maybe<&2, Nat>, part: Maybe<&2, Part>,
  cell: Maybe<&2, Cell>, +dir: Game.Rot, +f: B.From, +item: Nat) -> Bool:
  match fuel:
    case 0n:
      False{}
    case 1n++p:
      match part:
        case Some{Gate{+kind, set, +near}}:
          match cell:
            case Some{Flips{e, n, w, s}}:
              Bool.not(B.third_of(f)) && B.going(B.plan(kind, straight(kind, set, item), dir,
                accepts(p, parts, cells, B.pick4(near, dir), part_at(parts, B.pick4(near, dir)),
                  cell_at(cells, B.pick4(near, dir)), dir, B.onward(me, kind, f), item),
                accepts(p, parts, cells, B.pick4(near, B.right(dir)), part_at(parts, B.pick4(near, B.right(dir))),
                  cell_at(cells, B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item),
                accepts(p, parts, cells, B.pick4(near, B.left(dir)), part_at(parts, B.pick4(near, B.left(dir))),
                  cell_at(cells, B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item),
                B.Sides{e, n, w, s}))
            case o:
              False{}
        case Some{Sink{goal}}:
          True{}
        case o:
          taken(take(o, cell, dir, f, item, False{}))

# ---- Handing over: handleItem ----
def asleep(c: Maybe<&2, Cell>) -> Bool:
  match c:
    case Some{Belt{load, low, nap}}:
      Nat.is_eq(nap, 60n)
    case o:
      False{}

def put(+i: Nat, c: Cell, woke: Bool, w: Work) -> Work:
  match w:
    case Work{cells, done, todo, sold, wrong, lost}:
      Work{List.set(&2, Cell, cells, i, c), done, M.wake(woke, i, todo), sold, wrong, lost}

# A belt that was asleep goes to the end of the update order.
def stored(got: Maybe<&2, Cell>, woke: Bool, me: Maybe<&2, Nat>, w: Work) -> Work:
  match got:
    case None{}:
      lose(w)
    case Some{c}:
      match me:
        case None{}:
          lose(w)
        case Some{+i}:
          put(i, c, woke, w)

# The outside takes the goal; anything else is a fault.
def ship(goal: Bool, w: Work) -> Work:
  match goal w:
    case True{} Work{cells, done, todo, sold, wrong, lost}:
      Work{cells, done, todo, 1n+sold, wrong, lost}
    case False{} Work{cells, done, todo, sold, wrong, lost}:
      Work{cells, done, todo, sold, True{}, lost}

def toggle(f: B.Sides, d: Game.Rot) -> Cell:
  match f:
    case B.Sides{e, n, w, s}:
      match d:
        case Game.East{}:
          Flips{Bool.not(e), n, w, s}
        case Game.North{}:
          Flips{e, Bool.not(n), w, s}
        case Game.West{}:
          Flips{e, n, Bool.not(w), s}
        case Game.South{}:
          Flips{e, n, w, Bool.not(s)}

def flip(me: Maybe<&2, Nat>, p: B.Pick, f: B.Sides, w: Work) -> Work:
  match p:
    case B.Go{turn, Some{d}}:
      stored(Some{toggle(f, d)}, False{}, me, w)
    case o:
      w

# handleItem(source, item) of the block `me`, which accepted it.
def hand(fuel: Nat, +parts: +List<Part>, +t: B.Tick, +me: Maybe<&2, Nat>, part: Maybe<&2, Part>,
  +cell: Maybe<&2, Cell>, +dir: Game.Rot, +f: B.From, +item: Nat, +w: Work) -> Work:
  match fuel:
    case 0n:
      lose(w)
    case 1n++p:
      match part:
        case Some{Gate{+kind, set, +near}}:
          match cell:
            case Some{Flips{e, n, w2, s}}:
              +pick = B.plan(kind, straight(kind, set, item), dir,
                accepts(p, parts, cells_of(w), B.pick4(near, dir), part_at(parts, B.pick4(near, dir)),
                  cell_at(cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item),
                accepts(p, parts, cells_of(w), B.pick4(near, B.right(dir)), part_at(parts, B.pick4(near, B.right(dir))),
                  cell_at(cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item),
                accepts(p, parts, cells_of(w), B.pick4(near, B.left(dir)), part_at(parts, B.pick4(near, B.left(dir))),
                  cell_at(cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item),
                B.Sides{e, n, w2, s})
              +v = flip(me, pick, B.Sides{e, n, w2, s}, w)
              hand(p, parts, t, B.target(near, pick), part_at(parts, B.target(near, pick)),
                cell_at(cells_of(v), B.target(near, pick)), B.heading(pick, dir), B.onward(me, kind, f), item, v)
            case o:
              lose(w)
        case Some{Sink{goal}}:
          ship(Nat.is_eq(item, goal), w)
        case o:
          stored(take(o, cell, dir, f, item, B.tock_of(t)), asleep(cell), me, w)

def sent(ok: Bool, +parts: +List<Part>, +t: B.Tick, +to: Maybe<&2, Nat>, dir: Game.Rot, f: B.From, item: Nat,
  +w: Work) -> Maybe<&2, Work>:
  match ok:
    case True{}:
      Some{hand(3n, parts, t, to, part_at(parts, to), cell_at(cells_of(w), to), dir, f, item, w)}
    case False{}:
      None{}

# acceptItem, then handleItem. None: refused, and nothing changed.
def give(+parts: +List<Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: Nat, +w: Work) ->
    Maybe<&2, Work>:
  sent(accepts(3n, parts, cells_of(w), to, part_at(parts, to), cell_at(cells_of(w), to), dir, f, item),
    parts, t, to, dir, f, item, w)

def low_of(c: Maybe<&2, Cell>) -> U32:
  match c:
    case Some{Belt{load, low, nap}}:
      low
    case o:
      M.one()

# An item stops where the gap to the next belt's rearmost item is kept.
def limit(aligned: Bool, front: Maybe<&2, Nat>, cells: +List<Cell>) -> U32:
  match aligned:
    case True{}:
      M.rounded((M.one() - M.above(M.gap(), low_of(cell_at(cells, front))) : U32))
    case False{}:
      M.one()

def exits(end: Bool, +parts: +List<Part>, +t: B.Tick, ln: B.Lane, item: Nat, w: Work) -> Maybe<&2, Work>:
  match end:
    case True{}:
      match ln:
        case B.Lane{me, front, rot}:
          give(parts, t, front, rot, B.From{me, True{}, False{}, False{}, False{}, False{}}, item, w)
    case False{}:
      None{}

def leave(+p: U32, +parts: +List<Part>, +t: B.Tick, ln: B.Lane, item: Nat, w: Work) -> Maybe<&2, Work>:
  exits(U32.is_le(M.one(), p), parts, t, ln, item, w)

def one.go(gone: Maybe<&2, Work>, a: Nat, +p: U32, w: Work) -> Moved:
  match gone:
    case Some{v}:
      Moved{Belt{Empty{}, M.one(), 0n}, v}
    case None{}:
      Moved{Belt{One{a, p}, p, 0n}, w}

def move1(+a: Nat, +p: U32, +parts: +List<Part>, +t: B.Tick, ln: B.Lane, +w: Work) -> Moved:
  one.go(leave(p, parts, t, ln, a, w), a, p, w)

def two.go(gone: Maybe<&2, Work>, a: Nat, +p: U32, b: Nat, +q: U32, +speed: U32, +lim: U32,
  +parts: +List<Part>, +t: B.Tick, ln: B.Lane, w: Work) -> Moved:
  match gone:
    case Some{v}:
      move1(b, M.lead(q, speed, lim), parts, t, ln, v)
    case None{}:
      +q1 = M.follow(q, p, speed, lim)
      Moved{Belt{Two{a, p, b, q1}, M.lower(p, q1), 0n}, w}

def move2(+a: Nat, +p: U32, b: Nat, q: U32, speed: U32, lim: U32, +parts: +List<Part>, +t: B.Tick,
  +ln: B.Lane, +w: Work) -> Moved:
  two.go(leave(p, parts, t, ln, a, w), a, p, b, q, speed, lim, parts, t, ln, w)

def three.go(gone: Maybe<&2, Work>, a: Nat, +p: U32, b: Nat, +q: U32, c: Nat, +r: U32, +speed: U32,
  +lim: U32, +parts: +List<Part>, +t: B.Tick, ln: B.Lane, w: Work) -> Moved:
  match gone:
    case Some{v}:
      move2(b, M.lead(q, speed, lim), c, r, speed, lim, parts, t, ln, v)
    case None{}:
      +q1 = M.follow(q, p, speed, lim)
      +r1 = M.follow(r, q1, speed, lim)
      Moved{Belt{Three{a, p, b, q1, c, r1}, M.lower(M.lower(p, q1), r1), 0n}, w}

def move3(+a: Nat, +p: U32, b: Nat, q: U32, c: Nat, r: U32, speed: U32, lim: U32,
  +parts: +List<Part>, +t: B.Tick, +ln: B.Lane, +w: Work) -> Moved:
  three.go(leave(p, parts, t, ln, a, w), a, p, b, q, c, r, speed, lim, parts, t, ln, w)

def roll(load: Load, +nap: Nat, +speed: U32, +lim: U32, +parts: +List<Part>, +t: B.Tick, ln: B.Lane, w: Work) ->
    Moved:
  match load:
    case Empty{}:
      Moved{Belt{Empty{}, M.one(), M.doze(Nat.is_lt(nap, 60n), nap)}, w}
    case One{a, p}:
      move1(a, M.lead(p, speed, lim), parts, t, ln, w)
    case Two{a, p, b, q}:
      move2(a, M.lead(p, speed, lim), b, q, speed, lim, parts, t, ln, w)
    case Three{a, p, b, q, c, r}:
      move3(a, M.lead(p, speed, lim), b, q, c, r, speed, lim, parts, t, ln, w)

# Which items are offered (tried in this order), on which sides, and a neighbour
# that is left out.
type Offer is Data:
  Offer{items: +List<Nat>, open: B.Sides, skip: Maybe<&2, Nat>}

# The neighbour that accepts, its place in the list, and the item it takes.
type Found is Data:
  Found{k: Nat, to: Nat, dir: Game.Rot, item: Nat}

def only(item: Nat, skip: Maybe<&2, Nat>) -> Offer:
  Offer{[item], B.all_sides(), skip}

def first_taken(ok: Bool, item: Nat, rest: Unit -> Maybe<&2, Nat>) -> Maybe<&2, Nat>:
  match ok:
    case True{}:
      Some{item}
    case False{}:
      rest(Unit{})

def wanted_one(items: +List<Nat>, +parts: +List<Part>, +cells: +List<Cell>, +f: B.From, +to: Nat, +dir: Game.Rot) -> Maybe<&2, Nat>:
  match items:
    case Nil{}:
      None{}
    case Con{+i, rest}:
      first_taken(accepts(3n, parts, cells, Some{to}, List.get(&2, Part, parts, to), List.get(&2, Cell, cells, to), dir, f, i), i,
        u => wanted_one(rest, parts, cells, f, to, dir))

def wants_if(ok: Bool, items: +List<Nat>, +parts: +List<Part>, +cells: +List<Cell>, +f: B.From, +to: Nat, +dir: Game.Rot) -> Maybe<&2, Nat>:
  match ok:
    case True{}:
      wanted_one(items, parts, cells, f, to, dir)
    case False{}:
      None{}

def wants(+parts: +List<Part>, +cells: +List<Cell>, +f: B.From, o: Offer, way: B.Way) -> Maybe<&2, Nat>:
  match o:
    case Offer{items, open, skip}:
      match way:
        case B.Way{+to, +dir}:
          wants_if(B.bit(open, dir) && Bool.not(B.skipped(skip, to)), items, parts, cells, f, to, dir)

def due(now: Bool, +parts: +List<Part>, +cells: +List<Cell>, +f: B.From, o: Offer, way: B.Way) -> Maybe<&2, Nat>:
  match now:
    case True{}:
      wants(parts, cells, f, o, way)
    case False{}:
      None{}

def found(item: Maybe<&2, Nat>, way: B.Way, k: Nat, rest: Unit -> Maybe<&2, Found>) -> Maybe<&2, Found>:
  match item:
    case Some{i}:
      match way:
        case B.Way{to, dir}:
          Some{Found{k, to, dir, i}}
    case None{}:
      rest(Unit{})

# late: the neighbours from turn on; otherwise the ones before it.
def seek(ways: +List<B.Way>, +k: Nat, +turn: Nat, +late: Bool, +parts: +List<Part>, +cells: +List<Cell>, +f: B.From,
  +o: Offer) -> Maybe<&2, Found>:
  match ways:
    case Nil{}:
      None{}
    case Con{+way, rest}:
      found(due(Bool.not(Bool.xor(Nat.is_le(turn, k), late)), parts, cells, f, o, way), way, k,
        u => seek(rest, 1n+k, turn, late, parts, cells, f, o))

def or_early(got: Maybe<&2, Found>, ways: +List<B.Way>, turn: Nat, +parts: +List<Part>, +cells: +List<Cell>,
  +f: B.From, +o: Offer) -> Maybe<&2, Found>:
  match got:
    case Some{x}:
      Some{x}
    case None{}:
      seek(ways, 0n, turn, False{}, parts, cells, f, o)

# The first neighbour, from turn on and round again, that takes an offered item.
def scan(+ways: +List<B.Way>, +turn: Nat, +parts: +List<Part>, +cells: +List<Cell>, +f: B.From, +o: Offer) ->
    Maybe<&2, Found>:
  or_early(seek(ways, 0n, turn, True{}, parts, cells, f, o), ways, turn, parts, cells, f, o)

# The next turn, the item that went and the work after it.
type Sent is Data:
  Sent{turn: Nat, item: Nat, work: Work}

def emit(got: Maybe<&2, Found>, +parts: +List<Part>, +t: B.Tick, f: B.From, +w: Work) -> Maybe<&2, Sent>:
  match got:
    case None{}:
      None{}
    case Some{Found{k, +to, dir, +item}}:
      Some{Sent{1n+k, item, hand(3n, parts, t, Some{to}, List.get(&2, Part, parts, to),
        List.get(&2, Cell, cells_of(w), to), dir, f, item, w)}}

def unload(+parts: +List<Part>, +t: B.Tick, +me: Nat, near: +List<B.Way>, turn: Nat, o: Offer, +w: Work) ->
    Maybe<&2, Sent>:
  emit(scan(near, turn, parts, cells_of(w), B.plain(me), o), parts, t, B.plain(me), w)

# ---- Makers: GenericCrafter ----

# An item that was made goes straight out if a neighbour takes it, else into the store.
def crafted(out: Maybe<&2, Sent>, +k: Maker, held: +List<Nat>, progress: U32, turn: Nat, w: Work) -> Moved:
  match out:
    case Some{Sent{j, item, v}}:
      Moved{Craft{k, held, progress, j}, v}
    case None{}:
      Moved{Craft{k, more_at(held, makes_of(k)), progress, turn}, w}

def offload_one(+parts: +List<Part>, +t: B.Tick, +me: Nat, near: +List<B.Way>, r: Moved) -> Moved:
  match r:
    case Moved{Craft{+k, held, progress, +turn}, +w}:
      crafted(unload(parts, t, me, near, turn, only(makes_of(k), None{}), w), k, held, progress, turn, w)
    case Moved{c, w}:
      Moved{c, w}

# GenericCrafter.craft: one offer for each item made.
def offload(n: Nat, +parts: +List<Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, r: Moved) -> Moved:
  match n:
    case 0n:
      r
    case 1n+m:
      offload(m, parts, t, me, near, offload_one(parts, t, me, near, r))

# Whether everything a craft needs is there.
def affords(held: +List<Nat>, needs: +List<Nat>) -> Bool:
  match held needs:
    case Con{h, hs} Con{n, ns}:
      Nat.is_le(n, h) && affords(hs, ns)
    case _ _:
      True{}

def paid(held: +List<Nat>, needs: +List<Nat>) -> +List<Nat>:
  match held needs:
    case Con{h, hs} Con{n, ns}:
      Nat.sub(h, n) <> paid(hs, ns)
    case Nil{} _:
      Nil{}
    case Con{h, hs} Nil{}:
      h <> hs

def heat(unfinished: Bool, +k: Maker, +held: +List<Nat>, +progress: U32, full: U32, +turn: Nat, +parts: +List<Part>,
  +t: B.Tick, +me: Nat, near: +List<B.Way>, +w: Work) -> Moved:
  match unfinished:
    case True{}:
      Moved{Craft{k, held, M.lower(progress, whole_of(k)), turn}, w}
    case False{}:
      offload(count_of(k), parts, t, me, near,
        Moved{Craft{k, paid(held, needs_of(k)), M.lower((progress - full : U32), whole_of(k)), turn}, w})

def cook(ready: Bool, +k: Maker, +held: +List<Nat>, +progress: U32, turn: Nat, gain: U32, +full: U32,
  +parts: +List<Part>, +t: B.Tick, +me: Nat, near: +List<B.Way>, w: Work) -> Moved:
  match ready:
    case True{}:
      +p = M.rounded((progress + gain : U32))
      heat(U32.is_lt(p, full), k, held, p, full, turn, parts, t, me, near, w)
    case False{}:
      Moved{Craft{k, held, progress, turn}, w}

def dumped(out: Maybe<&2, Sent>, +k: Maker, held: +List<Nat>, progress: U32, turn: Nat, w: Work) -> Moved:
  match out:
    case Some{Sent{j, item, v}}:
      Moved{Craft{k, less_at(held, makes_of(k)), progress, j}, v}
    case None{}:
      Moved{Craft{k, held, progress, turn}, w}

def dump_if(some: Bool, +k: Maker, +held: +List<Nat>, +progress: U32, +turn: Nat, +parts: +List<Part>, +t: B.Tick, +me: Nat,
  near: +List<B.Way>, +w: Work) -> Moved:
  match some:
    case True{}:
      dumped(unload(parts, t, me, near, turn, only(makes_of(k), None{}), w), k, held, progress, turn, w)
    case False{}:
      Moved{Craft{k, held, progress, turn}, w}

# One item from the store is offered.
def dump_one(+parts: +List<Part>, +t: B.Tick, +me: Nat, near: +List<B.Way>, r: Moved) -> Moved:
  match r:
    case Moved{Craft{+k, +held, progress, turn}, w}:
      dump_if(needed(nth0(held, makes_of(k))), k, held, progress, turn, parts, t, me, near, w)
    case Moved{c, w}:
      Moved{c, w}

# As often as a craft makes items. The game stops at the first one that nobody
# takes; the next offers would then change nothing either, since the turn is
# back where it was after a full round of the neighbours.
def dump_all(n: Nat, +parts: +List<Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, r: Moved) -> Moved:
  match n:
    case 0n:
      r
    case 1n+m:
      dump_all(m, parts, t, me, near, dump_one(parts, t, me, near, r))

def moved_count(+r: Moved) -> Nat:
  match r:
    case Moved{Craft{k, held, progress, turn}, w}:
      count_of(k)
    case Moved{c, w}:
      0n

# Every 5 ticks (GenericCrafter.dumpOutputs).
def dump(fire: Bool, +parts: +List<Part>, +t: B.Tick, +me: Nat, near: +List<B.Way>, +r: Moved) -> Moved:
  match fire:
    case False{}:
      r
    case True{}:
      dump_all(moved_count(r), parts, t, me, near, r)

def emptied(item: Nat, k: Nat, turns: +List<Nat>) -> Cell:
  Held{None{}, 0n, False{}, 0n, set_at(turns, item, k)}

# Routers, distributors, sorters and gates get an item only after 8 ticks.
def slow(p: Maybe<&2, Part>) -> Bool:
  match p:
    case Some{Hub{near}}:
      True{}
    case Some{Gate{kind, item, near}}:
      True{}
    case o:
      False{}

def hub_send(go: Bool, +parts: +List<Part>, +t: B.Tick, +me: Nat, +item: Nat, from: Nat, gate: Bool, age: Nat,
  turns: +List<Nat>, k: Nat, +to: Nat, dir: Game.Rot, +w: Work) -> Moved:
  match go:
    case True{}:
      Moved{emptied(item, 1n+k, turns), hand(3n, parts, t, Some{to}, List.get(&2, Part, parts, to),
        List.get(&2, Cell, cells_of(w), to), dir, B.plain(me), item, w)}
    case False{}:
      Moved{Held{Some{item}, from, gate, age, turns}, w}

def hub_go(got: Maybe<&2, Found>, +parts: +List<Part>, +t: B.Tick, me: Nat, item: Nat, from: Nat, gate: Bool,
  +age: Nat, turns: +List<Nat>, w: Work) -> Moved:
  match got:
    case None{}:
      Moved{Held{Some{item}, from, gate, age, turns}, w}
    case Some{Found{k, +to, dir, it}}:
      hub_send(Nat.is_le(8n, age) || Bool.not(slow(List.get(&2, Part, parts, to))), parts, t, me, item, from,
        gate, age, turns, k, to, dir, w)

def hub(held: Maybe<&2, Nat>, +from: Nat, +gate: Bool, age: Nat, +turns: +List<Nat>,
  +parts: +List<Part>, +t: B.Tick, +me: Nat, near: +List<B.Way>, +w: Work) -> Moved:
  match held:
    case None{}:
      Moved{Held{None{}, from, gate, age, turns}, w}
    case Some{+i}:
      hub_go(scan(near, nth0(turns, i), parts, cells_of(w), B.plain(me), only(i, B.skip_if(gate, from))),
        parts, t, me, i, from, gate, Nat.min(8n, 1n+age), turns, w)

# ---- Junctions: JunctionBuild.updateTile ----
type Passed is Data:
  Passed{rest: +List<Parcel>, work: Work}

def ripe_give(ripe: Bool, +parts: +List<Part>, +t: B.Tick, to: Maybe<&2, Nat>, dir: Game.Rot, f: B.From, item: Nat,
  w: Work) -> Maybe<&2, Work>:
  match ripe:
    case True{}:
      give(parts, t, to, dir, f, item, w)
    case False{}:
      None{}

def lane_go(got: Maybe<&2, Work>, item: Nat, age: Nat, rest: +List<Parcel>, w: Work) -> Passed:
  match got:
    case Some{v}:
      Passed{rest, v}
    case None{}:
      Passed{Parcel{item, age} <> rest, w}

# The front item of a lane leaves once it has waited `wait` ticks and is accepted.
def lane(q: +List<Parcel>, wait: Nat, +parts: +List<Part>, +t: B.Tick, to: Maybe<&2, Nat>, dir: Game.Rot, f: B.From,
  +w: Work) -> Passed:
  match q:
    case Nil{}:
      Passed{Nil{}, w}
    case Con{Parcel{+item, +age}, rest}:
      lane_go(ripe_give(Nat.is_le(wait, age), parts, t, to, dir, f, item, w), item, age, rest, w)

def older(q: +List<Parcel>, +cap: Nat) -> +List<Parcel>:
  match q:
    case Nil{}:
      Nil{}
    case Con{Parcel{item, age}, rest}:
      Parcel{item, Nat.min(cap, 1n+age)} <> older(rest, cap)

def cross_s(ps: Passed, e: +List<Parcel>, n: +List<Parcel>, w: +List<Parcel>, +t: B.Tick) -> Moved:
  match ps:
    case Passed{s, v}:
      Moved{Lanes{B.tock_of(t), older(e, 26n), older(n, 26n), older(w, 26n), older(s, 26n)}, v}

def cross_w(pw: Passed, e: +List<Parcel>, n: +List<Parcel>, s: +List<Parcel>, +parts: +List<Part>, +t: B.Tick,
  +me: Nat, near: B.Four) -> Moved:
  match pw:
    case Passed{w, v}:
      cross_s(lane(s, 26n, parts, t, B.pick4(near, Game.South{}), Game.South{}, B.plain(me), v), e, n, w, t)

def cross_n(pn: Passed, e: +List<Parcel>, w: +List<Parcel>, s: +List<Parcel>, +parts: +List<Part>, +t: B.Tick,
  +me: Nat, +near: B.Four) -> Moved:
  match pn:
    case Passed{n, v}:
      cross_w(lane(w, 26n, parts, t, B.pick4(near, Game.West{}), Game.West{}, B.plain(me), v), e, n, s, parts, t, me,
        near)

def cross_e(pe: Passed, n: +List<Parcel>, w: +List<Parcel>, s: +List<Parcel>, +parts: +List<Part>, +t: B.Tick,
  +me: Nat, +near: B.Four) -> Moved:
  match pe:
    case Passed{e, v}:
      cross_n(lane(n, 26n, parts, t, B.pick4(near, Game.North{}), Game.North{}, B.plain(me), v), e, w, s, parts, t, me,
        near)

def cross(e: +List<Parcel>, n: +List<Parcel>, w: +List<Parcel>, s: +List<Parcel>, +parts: +List<Part>, +t: B.Tick,
  +me: Nat, +near: B.Four, v: Work) -> Moved:
  cross_e(lane(e, 26n, parts, t, B.pick4(near, Game.East{}), Game.East{}, B.plain(me), v), n, w, s, parts, t, me, near)

# ItemModule.take: the next item held, in id order from the last one taken.
type Taken is Data:
  Taken{item: Maybe<&2, Nat>, held: +List<Nat>, take: Nat}

def held_or(yes: Bool, k: Nat, rest: Unit -> Maybe<&2, Nat>) -> Maybe<&2, Nat>:
  match yes:
    case True{}:
      Some{k}
    case False{}:
      rest(Unit{})

# The first item held, from the place k on; late: only places from start on, else only those before.
def next_held(held: +List<Nat>, +k: Nat, +start: Nat, +late: Bool) -> Maybe<&2, Nat>:
  match held:
    case Nil{}:
      None{}
    case Con{h, rest}:
      held_or(needed(h) && Bool.not(Bool.xor(Nat.is_le(start, k), late)), k, u => next_held(rest, 1n+k, start, late))

def wrap_if(last: Bool, k: Nat) -> Nat:
  match last:
    case True{}:
      0n
    case False{}:
      k

# The place after i, round.
def wrapped(+i: Nat, kinds: Nat) -> Nat:
  wrap_if(Nat.is_le(kinds, 1n+i), 1n+i)

def taken_at(got: Maybe<&2, Nat>, +held: +List<Nat>, take: Nat) -> Taken:
  match got:
    case None{}:
      Taken{None{}, held, take}
    case Some{+i}:
      Taken{Some{i}, less_at(held, i), wrapped(i, List.length(&2, Nat, held))}

def or_before(got: Maybe<&2, Nat>, held: +List<Nat>, start: Nat) -> Maybe<&2, Nat>:
  match got:
    case Some{i}:
      Some{i}
    case None{}:
      next_held(held, 0n, start, False{})

def take_next(+take: Nat, +held: +List<Nat>) -> Taken:
  taken_at(or_before(next_held(held, 0n, take, True{}), held, take), held, take)

def room_take(room: Bool, take: Nat, held: +List<Nat>) -> Taken:
  match room:
    case True{}:
      take_next(take, held)
    case False{}:
      Taken{None{}, held, take}

def pushed(item: Maybe<&2, Nat>, buffer: +List<Parcel>) -> +List<Parcel>:
  match item:
    case Some{i}:
      add(buffer, i, 0n)
    case None{}:
      buffer

def bridge_out(beat: Bool, q: +List<Parcel>, +parts: +List<Part>, +t: B.Tick, me: Nat, to: Nat, dir: Game.Rot,
  w: Work) -> Passed:
  match beat:
    case True{}:
      lane(q, 74n, parts, t, Some{to}, dir, B.linked(me), w)
    case False{}:
      Passed{q, w}

def bridge_done(ps: Passed, held: +List<Nat>, take: Nat, turn: Nat) -> Moved:
  match ps:
    case Passed{rest, v}:
      Moved{Stock{held, take, turn, rest, 0n, False{}}, v}

# One item a tick goes onto the link (at most 14 there); 74 ticks later it can
# leave, on every fourth tick.
def bridge(tk: Taken, buffer: +List<Parcel>, turn: Nat, +parts: +List<Part>, +t: B.Tick, me: Nat, to: Nat,
  dir: Game.Rot, w: Work) -> Moved:
  match tk:
    case Taken{item, held, take}:
      bridge_done(bridge_out(B.beat_of(t), pushed(item, buffer), parts, t, me, to, dir, w), held, take, turn)

def phase_back(got: Maybe<&2, Work>, i: Nat, held: +List<Nat>, take: Nat, turn: Nat, count: Nat, w: Work) -> Moved:
  match got:
    case Some{v}:
      Moved{Stock{held, take, turn, Nil{}, count, True{}}, v}
    case None{}:
      Moved{Stock{more_at(held, i), take, turn, Nil{}, count, True{}}, w}

def phase_sent(tk: Taken, count: Nat, turn: Nat, +parts: +List<Part>, +t: B.Tick, me: Nat, to: Nat, dir: Game.Rot,
  +w: Work) -> Moved:
  match tk:
    case Taken{item, held, take}:
      match item:
        case None{}:
          Moved{Stock{held, take, turn, Nil{}, count, True{}}, w}
        case Some{+i}:
          phase_back(give(parts, t, Some{to}, dir, B.linked(me), i, w), i, held, take, turn, count, w)

# A powered phase conveyor sends one item every second tick.
def phase_go(now: Bool, +count: Nat, take: Nat, held: +List<Nat>, turn: Nat,
  +parts: +List<Part>, +t: B.Tick, me: Nat, to: Nat, dir: Game.Rot, w: Work) -> Moved:
  match now:
    case False{}:
      Moved{Stock{held, take, turn, Nil{}, count, True{}}, w}
    case True{}:
      phase_sent(take_next(take, held), Nat.sub(count, 2n), turn, parts, t, me, to, dir, w)

def stock_less(item: Nat, held: +List<Nat>, take: Nat, turn: Nat, buffer: +List<Parcel>, count: Nat) -> Cell:
  Stock{less_at(held, item), take, turn, buffer, count, False{}}

def out_go(s: Maybe<&2, Sent>, held: +List<Nat>, take: Nat, turn: Nat, buffer: +List<Parcel>, count: Nat, w: Work) -> Moved:
  match s:
    case None{}:
      Moved{Stock{held, take, turn, buffer, count, False{}}, w}
    case Some{Sent{k, item, v}}:
      Moved{stock_less(item, held, take, k, buffer, count), v}

def item_if(yes: Bool, k: Nat, rest: +List<Nat>) -> +List<Nat>:
  match yes:
    case True{}:
      k <> rest
    case False{}:
      rest

# The items held, in the order of their places.
def held_items(held: +List<Nat>, +k: Nat) -> +List<Nat>:
  match held:
    case Nil{}:
      Nil{}
    case Con{h, rest}:
      item_if(B.has(h), k, held_items(rest, 1n+k))

# An end without a link hands one item a tick to a neighbour, not on a side
# where a link comes in.
def hand_out(+held: +List<Nat>, take: Nat, +turn: Nat, buffer: +List<Parcel>, count: Nat,
  +parts: +List<Part>, +t: B.Tick, +me: Nat, open: B.Sides, near: +List<B.Way>, +w: Work) -> Moved:
  out_go(emit(scan(near, turn, parts, cells_of(w), B.plain(me), Offer{held_items(held, 0n), open, None{}}),
    parts, t, B.plain(me), w), held, take, turn, buffer, count, w)

def span(to: Maybe<&2, B.Way>, phase: Bool, +powered: Bool, open: B.Sides, near: +List<B.Way>, held: +List<Nat>,
  take: Nat, turn: Nat, +buffer: +List<Parcel>, +count: Nat, +had: Bool, +parts: +List<Part>,
  +t: B.Tick, +me: Nat, w: Work) -> Moved:
  match to:
    case None{}:
      hand_out(held, take, turn, buffer, count, parts, t, me, open, near, w)
    case Some{B.Way{k, d}}:
      match phase:
        case False{}:
          bridge(room_take(Nat.is_lt(qlen(buffer), 14n), take, held), older(buffer, 74n), turn, parts,
            t, me, k, d, w)
        case True{}:
          phase_go(Nat.is_le(2n, Nat.add(count, M.ones(B.warm_of(t) && (powered && had)))),
            Nat.add(count, M.ones(B.warm_of(t) && (powered && had))), take, held, turn, parts, t, me, k,
            d, w)

type Chosen is Data:
  Chosen{item: Nat, stats: +List<B.Stat>}

# canUnload and items.has: of the blocks here only makers can be unloaded.
def gives(c: Maybe<&2, Cell>, item: Nat) -> Bool:
  match c:
    case Some{Craft{k, held, progress, turn}}:
      Bool.not(Nat.is_eq(nth0(held, item), 0n))
    case o:
      False{}

def tray_count(last: Maybe<&2, Nat>, count: Nat, item: Nat) -> Nat:
  B.count_if(is_item(last, item), count)

# The same with the block: a plastanium conveyor that does not load can be unloaded too.
def gives_at(p: Maybe<&2, Part>, c: Maybe<&2, Cell>, +item: Nat) -> Bool:
  match p:
    case Some{Stack{dock, front, near}}:
      match c:
        case Some{Tray{last, count, full, cool, warm, turn}}:
          Bool.not(B.loads(dock)) && Bool.not(Nat.is_eq(tray_count(last, count, item), 0n))
        case o:
          False{}
    case o:
      gives(c, item)

def belt_count(l: Load, +item: Nat) -> Nat:
  match l:
    case Empty{}:
      0n
    case One{a, p}:
      M.ones(Nat.is_eq(a, item))
    case Two{a, p, b, q}:
      Nat.add(M.ones(Nat.is_eq(a, item)), M.ones(Nat.is_eq(b, item)))
    case Three{a, p, b, q, c, r}:
      Nat.add(M.ones(Nat.is_eq(a, item)), Nat.add(M.ones(Nat.is_eq(b, item)), M.ones(Nat.is_eq(c, item))))

def held_count(held: Maybe<&2, Nat>, item: Nat) -> Nat:
  match held:
    case None{}:
      0n
    case Some{i}:
      M.ones(Nat.is_eq(i, item))

# items.get(item) / itemCapacity, in the recipe's grain: a belt holds 3, a router
# 1, a bridge 10 of each item. Blocks without items count as empty.
def load_of(g: Grain, c: Maybe<&2, Cell>, +item: Nat) -> Nat:
  match g:
    case Grain{full, belt, bridge}:
      match c:
        case Some{Belt{load, low, nap}}:
          Nat.mul(belt, belt_count(load, item))
        case Some{Craft{k, held, progress, turn}}:
          Nat.mul(fill_of(k), nth0(held, item))
        case Some{Held{held, from, gate, age, turns}}:
          Nat.mul(full, held_count(held, item))
        case Some{Stock{held, take, turn, buffer, count, had}}:
          Nat.mul(bridge, nth0(held, item))
        case Some{Tray{last, count, full2, cool, warm, turn}}:
          Nat.mul(bridge, tray_count(last, count, item))
        case o:
          0n

def stats(ps: +List<B.Partner>, +parts: +List<Part>, +cells: +List<Cell>, +me: Nat, +item: Nat, +g: Grain) -> +List<B.Stat>:
  match ps:
    case Nil{}:
      Nil{}
    case Con{B.Partner{+to, +dir, used}, rest}:
      B.Stat{to, dir, used, load_of(g, List.get(&2, Cell, cells, to), item),
        gives_at(List.get(&2, Part, parts, to), List.get(&2, Cell, cells, to), item),
        accepts(3n, parts, cells, Some{to}, List.get(&2, Part, parts, to), List.get(&2, Cell, cells, to), dir,
          B.plain(me), item)} <> stats(rest, parts, cells, me, item, g)

def chosen(yes: Bool, item: Nat, ss: +List<B.Stat>) -> Maybe<&2, Chosen>:
  match yes:
    case True{}:
      Some{Chosen{item, ss}}
    case False{}:
      None{}

def try(+ps: +List<B.Partner>, +parts: +List<Part>, +cells: +List<Cell>, +me: Nat, +item: Nat, +g: Grain) -> Maybe<&2, Chosen>:
  chosen(B.distinct(stats(ps, parts, cells, me, item, g), False{}, False{}), item, stats(ps, parts, cells, me, item, g))

def or_try(a: Maybe<&2, Chosen>, b: Unit -> Maybe<&2, Chosen>) -> Maybe<&2, Chosen>:
  match a:
    case Some{c}:
      Some{c}
    case None{}:
      b(Unit{})

# n items in the order of their places, from the one at i on, round: the first possible one.
def seek_item(n: Nat, +i: Nat, +kinds: Nat, +ps: +List<B.Partner>, +parts: +List<Part>, +cells: +List<Cell>, +me: Nat, +g: Grain) ->
    Maybe<&2, Chosen>:
  match n:
    case 0n:
      None{}
    case 1n+m:
      or_try(try(ps, parts, cells, me, i, g), u => seek_item(m, wrapped(i, kinds), kinds, ps, parts, cells, me, g))

# A set unloader moves its item; an unset one the first possible item after
# the one it moved last.
def choose(set: Maybe<&2, Nat>, last: Nat, +kinds: Nat, +ps: +List<B.Partner>, +parts: +List<Part>, +cells: +List<Cell>,
  +me: Nat, +g: Grain) -> Maybe<&2, Chosen>:
  match set:
    case Some{+item}:
      try(ps, parts, cells, me, item, g)
    case None{}:
      seek_item(kinds, wrapped(last, kinds), kinds, ps, parts, cells, me, g)

# removeStack(item, 1)
def less_one(c: Maybe<&2, Cell>, item: Nat) -> Maybe<&2, Cell>:
  match c:
    case Some{Craft{k, held, progress, turn}}:
      Some{Craft{k, less_at(held, item), progress, turn}}
    case Some{Tray{last, +count, full, cool, warm, turn}}:
      Some{Tray{last, Nat.sub(count, 1n), Nat.is_lt(1n, count), cool, warm, turn}}
    case o:
      None{}

def lifted(got: Maybe<&2, Work>, +from: Nat, to: Nat, +item: Nat, +sorted: +List<B.Stat>, +now: U32, +full: U32,
  w: Work) -> Moved:
  match got:
    case None{}:
      Moved{Lift{M.lower(now, full), item, B.ranks(B.kept(sorted, None{}, None{}))}, lose(w)}
    case Some{+v}:
      Moved{Lift{(now - full : U32), item, B.ranks(B.kept(sorted, Some{from}, Some{to}))},
        stored(less_one(cell_at(cells_of(v), Some{from}), item), False{}, Some{from}, v)}

def moving(yes: Bool, +to: Nat, dir: Game.Rot, from: Nat, +item: Nat, +sorted: +List<B.Stat>, +now: U32, +full: U32,
  +parts: +List<Part>, +t: B.Tick, me: Nat, +w: Work) -> Moved:
  match yes:
    case True{}:
      lifted(give(parts, t, Some{to}, dir, B.plain(me), item, w), from, to, item, sorted, now, full, w)
    case False{}:
      Moved{Lift{M.lower(now, full), item, B.ranks(B.kept(sorted, None{}, None{}))}, w}

# To the first that takes from the last that gives, unless they are equally
# full and the giver also takes.
def move(to: Maybe<&2, B.Stat>, from: Maybe<&2, B.Stat>, +item: Nat, +sorted: +List<B.Stat>, +now: U32, +full: U32,
  +parts: +List<Part>, +t: B.Tick, me: Nat, w: Work) -> Moved:
  match to from:
    case Some{B.Stat{tk, td, tu, tl, tg, tt}} Some{B.Stat{fk, fd, fu, fl, fg, ft}}:
      moving(Bool.not(Nat.is_eq(fl, tl)) || Bool.not(ft), tk, td, fk, item, sorted, now, full, parts, t, me, w)
    case _ _:
      Moved{Lift{M.lower(now, full), item, B.ranks(B.kept(sorted, None{}, None{}))}, w}

def sorted_move(+item: Nat, +sorted: +List<B.Stat>, now: U32, full: U32, parts: +List<Part>, t: B.Tick, me: Nat,
  w: Work) -> Moved:
  move(B.first_taker(sorted), B.last_giver(sorted), item, sorted, now, full, parts, t, me, w)

def full_of(g: Grain) -> Nat:
  match g:
    case Grain{full, belt, bridge}:
      full

# The sort key but for the counters: those that can only give last, those
# that can only take first, then the emptier first. full: the load of a full block.
def key(+full: Nat, load: Nat, +gives: Bool, +takes: Bool) -> Nat:
  Nat.add(Nat.mul(Nat.mul(2n, 1n+full), M.ones(gives && Bool.not(takes))),
    Nat.add(Nat.mul(1n+full, M.ones(gives || Bool.not(takes))), load))

# Whether a sorts before b: by the key, then the one unused for longer.
def before(+full: Nat, a: B.Stat, b: B.Stat) -> Bool:
  match a:
    case B.Stat{at, ad, au, al, +ag, +ak}:
      match b:
        case B.Stat{bt, bd, bu, bl, +bg, +bk}:
          +x = key(full, al, ag, ak)
          +y = key(full, bl, bg, bk)
          Nat.is_lt(x, y) || (Nat.is_eq(x, y) && Nat.is_lt(bu, au))

# After everything that does not sort after it: the sort is stable.
def insert(+full: Nat, +x: B.Stat, sorted: +List<B.Stat>) -> +List<B.Stat>:
  match sorted:
    case Nil{}:
      [x]
    case Con{+e, +rest}:
      B.ins(before(full, x, e), x, e, rest, u => insert(full, x, rest))

def sort(+full: Nat, ss: +List<B.Stat>, acc: +List<B.Stat>) -> +List<B.Stat>:
  match ss:
    case Nil{}:
      acc
    case Con{+s, rest}:
      sort(full, rest, insert(full, s, acc))

def act(c: Maybe<&2, Chosen>, g: Grain, +now: U32, +full: U32, last: Nat, ps: +List<B.Partner>, parts: +List<Part>, t: B.Tick,
  me: Nat, w: Work) -> Moved:
  match c:
    case None{}:
      Moved{Lift{M.lower(now, full), last, ps}, w}
    case Some{Chosen{item, ss}}:
      sorted_move(item, sort(full_of(g), B.bump(ss), Nil{}), now, full, parts, t, me, w)

# With fewer than two neighbours nothing happens. A step is due each time
# the timer reaches the full count.
def lifting(few: Bool, wait: Bool, set: Maybe<&2, Nat>, kinds: Nat, +g: Grain, timer: U32, +now: U32, full: U32, +last: Nat,
  +ps: +List<B.Partner>, +parts: +List<Part>, t: B.Tick, +me: Nat, +w: Work) -> Moved:
  match few wait:
    case True{} _:
      Moved{Lift{timer, last, ps}, w}
    case False{} True{}:
      Moved{Lift{now, last, ps}, w}
    case False{} False{}:
      act(choose(set, last, kinds, ps, parts, cells_of(w), me, g), g, now, full, last, ps, parts, t, me, w)

def lifter(set: Maybe<&2, Nat>, kinds: Nat, g: Grain, unit: U32, +full: U32, +timer: U32, last: Nat, +ps: +List<B.Partner>,
  parts: +List<Part>, t: B.Tick, me: Nat, w: Work) -> Moved:
  +now = (timer + unit : U32)
  lifting(Nat.is_lt(List.length(&2, B.Partner, ps), 2n), U32.is_lt(now, full), set, kinds, g, timer, now, full, last, ps, parts,
    t, me, w)

def tray_offer(last: Maybe<&2, Nat>) -> Offer:
  match last:
    case None{}:
      Offer{Nil{}, B.all_sides(), None{}}
    case Some{i}:
      only(i, None{})

def tray_done(done: Bool, k: Nat, v: Work, more: Nat -> Work -> Moved) -> Moved:
  match done:
    case True{}:
      Moved{Tray{None{}, 0n, False{}, 0n, 0n, k}, v}
    case False{}:
      more(k, v)

def poured(out: Maybe<&2, Sent>, last: Maybe<&2, Nat>, +count: Nat, turn: Nat, w: Work,
  more: Nat -> Work -> Moved) -> Moved:
  match out:
    case None{}:
      Moved{Tray{last, count, True{}, 0n, 0n, turn}, w}
    case Some{Sent{k, item, v}}:
      tray_done(Nat.is_eq(count, 1n), k, v, more)

# An unloading one hands out item after item, as dump() does, until a round finds no taker.
def pour_out(fuel: Nat, +last: Maybe<&2, Nat>, +count: Nat, +turn: Nat, +parts: +List<Part>, +t: B.Tick, +i: Nat,
  +near: +List<B.Way>, +w: Work) -> Moved:
  match fuel:
    case 0n:
      Moved{Tray{last, count, True{}, 0n, 0n, turn}, w}
    case 1n++p:
      poured(unload(parts, t, i, near, turn, tray_offer(last), w), last, count, turn, w,
        k => v => pour_out(p, last, Nat.sub(count, 1n), k, parts, t, i, near, v))

# The whole stack moves to the next plastanium conveyor if that holds none.
def pass_to(front: Maybe<&2, Nat>, part: Maybe<&2, Part>, cell: Maybe<&2, Cell>, +last: Maybe<&2, Nat>,
  +count: Nat, warm: Nat, turn: Nat, w: Work) -> Moved:
  match front:
    case None{}:
      Moved{Tray{last, count, True{}, 0n, warm, turn}, w}
    case Some{+k}:
      match part:
        case Some{Stack{d2, f2, n2}}:
          match cell:
            case Some{Tray{l2, c2, full2, cool2, warm2, t2}}:
              match full2:
                case True{}:
                  Moved{Tray{last, count, True{}, 0n, warm, turn}, w}
                case False{}:
                  Moved{Tray{last, 0n, False{}, 30n, 15n, turn},
                    put(k, Tray{last, Nat.add(c2, count), True{}, 16n, 0n, t2}, False{}, w)}
            case o:
              Moved{Tray{last, count, True{}, 0n, warm, turn}, w}
        case o:
          Moved{Tray{last, count, True{}, 0n, warm, turn}, w}

def pass_on(go: Bool, +front: Maybe<&2, Nat>, last: Maybe<&2, Nat>, count: Nat, warm: Nat, turn: Nat,
  +parts: +List<Part>, +w: Work) -> Moved:
  match go:
    case False{}:
      Moved{Tray{last, count, True{}, 0n, warm, turn}, w}
    case True{}:
      pass_to(front, part_at(parts, front), cell_at(cells_of(w), front), last, count, warm, turn, w)

def hauling(go: Bool, dock: B.Dock, front: Maybe<&2, Nat>, near: +List<B.Way>, last: Maybe<&2, Nat>, +count: Nat,
  full: Bool, cool: Nat, warm: Nat, turn: Nat, parts: +List<Part>, t: B.Tick, i: Nat, w: Work) -> Moved:
  match go:
    case False{}:
      Moved{Tray{last, count, full, cool, warm, turn}, w}
    case True{}:
      match dock:
        case B.Unloads{}:
          pour_out(count, last, count, turn, parts, t, i, near, w)
        case B.Loads{}:
          pass_on(Nat.is_lt(9n, count), front, last, count, warm, turn, parts, w)
        case B.Hauls{}:
          pass_on(True{}, front, last, count, warm, turn, parts, w)

# cool and warm are already one update further.
def haul(dock: B.Dock, front: Maybe<&2, Nat>, near: +List<B.Way>, last: Maybe<&2, Nat>, count: Nat, +full: Bool,
  +cool: Nat, warm: Nat, turn: Nat, parts: +List<Part>, t: B.Tick, i: Nat, w: Work) -> Moved:
  hauling(full && Nat.is_eq(cool, 0n), dock, front, near, last, count, full, cool, warm, turn, parts, t, i, w)

# GenericCrafter.shouldConsume: there is room for what a craft makes.
def has_room(k: Maker, made: Nat) -> Bool:
  match k:
    case Maker{name, size, cost, power, ticks, gain, whole, cap, fill, needs, makes, count}:
      Nat.is_lt(made, Nat.sub(1n+cap, count))

def update(part: Maybe<&2, Part>, c: Cell, +parts: +List<Part>, +t: B.Tick, +i: Nat, +w: Work) -> Moved:
  match part:
    case Some{Track{speed, armored, rot, +front, aligned}}:
      match c:
        case Belt{load, low, nap}:
          roll(load, nap, speed, limit(aligned, front, cells_of(w)), parts, t, B.Lane{i, front, rot}, w)
        case o:
          Moved{o, w}
    case Some{Oven{powered, late, gain, full, +near}}:
      match c:
        case Craft{+k, +held, progress, turn}:
          dump(B.fire_of(t), parts, t, i, near, cook((powered && ((Bool.not(late) || B.warm_of(t)) && has_room(k, nth0(held, makes_of(k))))) &&
            affords(held, needs_of(k)), k, held, progress, turn, gain, full, parts, t, i, near, w))
        case o:
          Moved{o, w}
    case Some{Hub{near}}:
      match c:
        case Held{held, from, gate, age, turns}:
          hub(held, from, gate, age, turns, parts, t, i, near, w)
        case o:
          Moved{o, w}
    case Some{Cross{near}}:
      match c:
        case Lanes{seen, e, n, w2, s}:
          cross(e, n, w2, s, parts, t, i, near, w)
        case o:
          Moved{o, w}
    case Some{Span{phase, powered, to, open, near}}:
      match c:
        case Stock{held, take, turn, buffer, count, had}:
          span(to, phase, powered, open, near, held, take, turn, buffer, count, had, parts, t, i, w)
        case o:
          Moved{o, w}
    case Some{Lifter{set, kinds, grain, unit, full}}:
      match c:
        case Lift{timer, last, ps}:
          lifter(set, kinds, grain, unit, full, timer, last, ps, parts, t, i, w)
        case o:
          Moved{o, w}
    case Some{Stack{dock, front, near}}:
      match c:
        case Tray{last, count, full, cool, warm, turn}:
          haul(dock, front, near, last, count, full, Nat.sub(cool, 1n), Nat.sub(warm, 1n), turn, parts, t, i, w)
        case o:
          Moved{o, w}
    case o:
      Moved{c, w}

# ---- One tick ----
def cell_asleep(c: Cell) -> Bool:
  match c:
    case Belt{load, low, nap}:
      Nat.is_eq(nap, 60n)
    case o:
      False{}

# Removing a sleeping belt moves the last entry of the order into its place.
def requeue(gone: Bool, c: Cell, +i: Nat, w: Work) -> Work:
  match gone:
    case True{}:
      match w:
        case Work{cells, done, todo, sold, wrong, lost}:
          Work{List.set(&2, Cell, cells, i, c), done, M.swap(todo), sold, wrong, lost}
    case False{}:
      match w:
        case Work{cells, done, todo, sold, wrong, lost}:
          Work{List.set(&2, Cell, cells, i, c), i <> done, todo, sold, wrong, lost}

def settle(i: Nat, r: Moved) -> Work:
  match r:
    case Moved{+c, w}:
      requeue(cell_asleep(c), c, i, w)

def visit(cell: Maybe<&2, Cell>, part: Maybe<&2, Part>, +parts: +List<Part>, +t: B.Tick, +i: Nat, w: Work) -> Work:
  match cell:
    case None{}:
      match w:
        case Work{cells, done, todo, sold, wrong, lost}:
          Work{cells, i <> done, todo, sold, wrong, True{}}
    case Some{c}:
      settle(i, update(part, c, parts, t, i, w))

def run(fuel: Nat, +parts: +List<Part>, +t: B.Tick, w: Work) -> Work:
  match fuel:
    case 0n:
      match w:
        case Work{cells, done, Nil{}, sold, wrong, lost}:
          Work{cells, done, Nil{}, sold, wrong, lost}
        case Work{cells, done, todo, sold, wrong, lost}:
          Work{cells, done, todo, sold, wrong, True{}}
    case 1n+f:
      match w:
        case Work{cells, done, Nil{}, sold, wrong, lost}:
          Work{cells, done, Nil{}, sold, wrong, lost}
        case Work{+cells, done, Con{+i, rest}, sold, wrong, lost}:
          run(f, parts, t, visit(List.get(&2, Cell, cells, i), List.get(&2, Part, parts, i), parts, t, i,
            Work{cells, done, rest, sold, wrong, lost}))

# ---- Feeding ----

# entry is handed items as if the outside belt `back` had them, moving in dir.
type Feed is Data:
  Feed{entry: Maybe<&2, Nat>, dir: Game.Rot, back: Nat, item: Nat, rate: Rate.Rate}

# gauge: the name of the makers whose work is counted (GenLaw.work). It has no
# effect on what happens.
type Plant is Data:
  Plant{parts: +List<Part>, feeds: +List<Feed>, gauge: Nat}

# warm: a tick has passed, so power is on. clock counts to 20.
type State is Data:
  State{cells: +List<Cell>, order: +List<Nat>, levels: +List<Nat>, clock: Nat, warm: Bool, fault: Bool}

# sold: how many of the goal left in the tick.
type After is Data:
  After{state: State, sold: Nat}

type Live is Data:
  Live{plant: Plant, state: State}

# A feed's backlog, the items it placed this tick, and the work so far.
type Fill is Data:
  Fill{level: Nat, count: Nat, work: Work}

def fed(took: Maybe<&2, Work>, level: Nat, unit: Nat, count: Nat, w: Work) -> Fill:
  match took:
    case Some{v}:
      Fill{Nat.sub(level, unit), 1n+count, v}
    case None{}:
      Fill{level, count, w}

def fill.go(n: Nat, +parts: +List<Part>, +t: B.Tick, +entry: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +unit: Nat,
  +item: Nat, f: Fill) -> Fill:
  match n:
    case 0n:
      f
    case 1n+p:
      match f:
        case Fill{+level, count, +w}:
          fill.go(p, parts, t, entry, dir, back, unit, item,
            fed(ripe_give(Nat.is_le(unit, level), parts, t, entry, dir, B.supply(back), item, w), level, unit, count, w))

def capped(unit: Nat, f: Fill) -> Fill:
  match f:
    case Fill{level, count, w}:
      Fill{Nat.min(level, Nat.mul(5n, unit)), count, w}

# At most five items wait, so six rounds are as good as the trial's while loop
# for a feed of at most one item a tick.
def fill(f: Feed, +parts: +List<Part>, +t: B.Tick, level: Nat, w: Work) -> Fill:
  match f:
    case Feed{entry, dir, back, item, +rate}:
      capped(Rate.den(rate), fill.go(6n, parts, t, entry, dir, back, Rate.den(rate), item,
        Fill{Nat.add(Rate.num(rate), level), 0n, w}))

# The feeds so far: their new backlogs, and the work.
type Pour is Data:
  Pour{levels: +List<Nat>, work: Work}

def absorb(f: Fill, acc: Pour) -> Pour:
  match f:
    case Fill{level, count, w}:
      match acc:
        case Pour{levels, old}:
          Pour{List.append(&2, Nat, levels, [level]), w}

def work_of(p: Pour) -> Work:
  match p:
    case Pour{levels, w}:
      w

# Each feed in turn.
def pour(feeds: +List<Feed>, +parts: +List<Part>, +t: B.Tick, +levels: +List<Nat>, +acc: Pour) -> Pour:
  match feeds:
    case Nil{}:
      acc
    case Con{+f, rest}:
      pour(rest, parts, t, P.tail0(levels), absorb(fill(f, parts, t, P.head0(levels), work_of(acc)), acc))

def finish(+fault: Bool, cells: +List<Cell>, order: +List<Nat>, levels: +List<Nat>, clock: Nat, sold: Nat) -> After:
  After{State{cells, order, levels, clock, True{}, fault}, M.deliver(fault, sold)}

# A fault: the update loop failed, or something other than the goal left. What
# comes in is pure because a feed holds one item; the print may let the goal
# pass over the inlet block, whatever block that is.
def close(p: Pour, clock: Nat, fault: Bool) -> After:
  match p:
    case Pour{levels, w}:
      match w:
        case Work{cells, done, todo, sold, wrong, lost}:
          finish(fault || (lost || wrong),
            cells, List.reverse.go(&2, Nat, done, todo), levels, clock, sold)

def ran(+parts: +List<Part>, +t: B.Tick, p: Pour) -> Pour:
  match p:
    case Pour{levels, w}:
      Pour{levels, run(Nat.mul(4n, List.length(&2, Part, parts)), parts, t, w)}

def tick(+m: Plant, s: State) -> After:
  match m:
    case Plant{+parts, +feeds, gauge}:
      match s:
        case State{cells, order, +levels, clock, warm, fault}:
          +now = B.later(clock)
          +t = B.tick_of(now, warm)
          close(ran(parts, t, pour(feeds, parts, t, levels,
            Pour{Nil{}, Work{cells, Nil{}, order, 0n, False{}, False{}}})), now, fault)

# ---- The design and what stands outside it ----

# An inlet: the block at x, y takes one item type from outside the print. from
# is the side the feeder stands on. rate is in items a second.
type Inlet is Data:
  Inlet{x: Nat, y: Nat, from: Game.Rot, item: Nat, rate: Rate.Rate}

# ---- The design and what stands outside it ----

# The grid connects to the nodes at the positions in grid.
type Design is Data:
  Design{layout: Layout, inlets: +List<Inlet>, outlets: +List<P.Outlet>, grid: +List<Game.Link>}

# The recipe says which item is wanted and what the items are.
type Job is Data:
  Job{recipe: Recipe, design: Design, timing: M.Timing, luck: B.Luck}

def is_belt(b: Block) -> Bool:
  match b:
    case Conveyor{}:
      True{}
    case Titanium{}:
      True{}
    case Armored{}:
      True{}
    case o:
      False{}

def is_node(b: Block) -> Bool:
  match b:
    case Node{}:
      True{}
    case Large{}:
      True{}
    case o:
      False{}

def uses_power(b: Block) -> Bool:
  match b:
    case Factory{k}:
      power_of(k)
    case Phase{}:
      True{}
    case Driver{}:
      True{}
    case o:
      False{}

# Nodes and gates have no update of their own (Block.update).
def updates(b: Block) -> Bool:
  match b:
    case Node{}:
      False{}
    case Large{}:
      False{}
    case Sorter{}:
      False{}
    case Inverted{}:
      False{}
    case Overflow{}:
      False{}
    case Underflow{}:
      False{}
    case o:
      True{}

def shift(ts: +List<Tile>) -> +List<Tile>:
  match ts:
    case Nil{}:
      Nil{}
    case Con{Tile{b, x, y, rot, item, to, links}, rest}:
      Tile{b, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)} <> shift(rest)

type Spot is Data:
  Spot{index: Nat, tile: Tile}

def covers(t: Tile, +x: Nat, +y: Nat) -> Bool:
  match t:
    case Tile{+b, tx, ty, rot, item, to, links}:
      M.inside(x, tx, size(b)) && M.inside(y, ty, size(b))

def hit(yes: Bool, k: Nat, t: Tile, rest: Unit -> Maybe<&2, Spot>) -> Maybe<&2, Spot>:
  match yes:
    case True{}:
      Some{Spot{k, t}}
    case False{}:
      rest(Unit{})

# The building that covers a tile.
def find(ts: +List<Tile>, +k: Nat, +x: Nat, +y: Nat) -> Maybe<&2, Spot>:
  match ts:
    case Nil{}:
      None{}
    case Con{+t, rest}:
      hit(covers(t, x, y), k, t, u => find(rest, 1n+k, x, y))

def outside(b: Block, at: Game.Link, rot: Game.Rot, to: Maybe<&2, Game.Link>) -> Tile:
  match at:
    case Game.Link{x, y}:
      Tile{b, x, y, rot, None{}, to, Nil{}}

# How an inlet is supplied (the calculator's test, tests/model-banks.mjs):
# a belt that points away from the supply takes it directly; any other block
# from a belt just outside, of its own kind if it is a belt and titanium
# otherwise. A bridge or phase conveyor without a link takes items only along
# one (ItemBridge.checkAccept), so it gets them from an outside bridge of its
# own kind two tiles away, and so does a phase conveyor asked for more than 11
# items a second. An outside phase conveyor has power of its own.
type Entry is Data:
  Direct{}
  Pushed{b: Block}
  Beamed{b: Block}

def belt_entry(aligned: Bool, b: Block) -> Entry:
  match aligned:
    case True{}:
      Direct{}
    case False{}:
      Pushed{b}

def bridge_entry(beam: Bool, b: Block) -> Entry:
  match beam:
    case True{}:
      Beamed{b}
    case False{}:
      Pushed{Titanium{}}

# bare: the block has no link of its own.
def entry_of(b: Block, aligned: Bool, bare: Bool, fast: Bool) -> Entry:
  match b:
    case Conveyor{}:
      belt_entry(aligned, Conveyor{})
    case Titanium{}:
      belt_entry(aligned, Titanium{})
    case Armored{}:
      belt_entry(aligned, Armored{})
    case Phase{}:
      bridge_entry(bare || fast, Phase{})
    case Bridge{}:
      bridge_entry(bare, Bridge{})
    case o:
      Pushed{Titanium{}}

def entry_kind(s: Maybe<&2, Spot>, from: Game.Rot, rate: Rate.Rate) -> Entry:
  match s:
    case None{}:
      Pushed{Titanium{}}
    case Some{Spot{k, Tile{b, x, y, rot, item, to, links}}}:
      entry_of(b, P.same_rot(rot, B.back(from)), B.no_link(to), B.fast(rate))

def spot_index(s: Maybe<&2, Spot>) -> Maybe<&2, Nat>:
  match s:
    case None{}:
      None{}
    case Some{Spot{k, t}}:
      Some{k}

# A feed before its outside belt has a number: the block it hands to, where
# that belt stands, and the direction the items move.
type Lead is Data:
  Lead{item: Nat, entry: Maybe<&2, Nat>, at: Game.Link, dir: Game.Rot, rate: Rate.Rate}

# What one inlet adds: maybe a block outside, its feed, and whether that
# block has power of its own.
type Led is Data:
  Led{extra: Maybe<&2, Tile>, lead: Lead, own: Bool}

def is_phase(b: Block) -> Bool:
  match b:
    case Phase{}:
      True{}
    case o:
      False{}

def led(e: Entry, s: Maybe<&2, Spot>, +k: Nat, +x: Nat, +y: Nat, +from: Game.Rot, item: Nat, rate: Rate.Rate) ->
    Led:
  match e:
    case Direct{}:
      Led{None{}, Lead{item, spot_index(s), B.ahead(x, y, from, 1n), B.back(from), rate}, False{}}
    case Pushed{b}:
      Led{Some{outside(b, B.ahead(x, y, from, 1n), B.back(from), None{})},
        Lead{item, Some{k}, B.ahead(x, y, from, 2n), B.back(from), rate}, False{}}
    case Beamed{+b}:
      Led{Some{outside(b, B.ahead(x, y, from, 2n), B.back(from), Some{Game.Link{x, y}})},
        Lead{item, Some{k}, B.ahead(x, y, from, 3n), B.back(from), rate}, is_phase(b)}

type Leads is Data:
  Leads{extra: +List<Tile>, leads: +List<Lead>, grid: +List<Nat>}

def next(l: Led, k: Nat) -> Nat:
  match l:
    case Led{None{}, lead, own}:
      k
    case Led{Some{t}, lead, own}:
      1n+k

def cons_tile(t: Maybe<&2, Tile>, ts: +List<Tile>) -> +List<Tile>:
  match t:
    case None{}:
      ts
    case Some{x}:
      x <> ts

def join(l: Led, k: Nat, rest: Leads) -> Leads:
  match l:
    case Led{extra, lead, own}:
      match rest:
        case Leads{es, ls, gs}:
          Leads{cons_tile(extra, es), lead <> ls, B.cons_if(own, k, gs)}

# k: the number the next outside block gets.
def leads(ins: +List<Inlet>, +tiles: +List<Tile>, +k: Nat) -> Leads:
  match ins:
    case Nil{}:
      Leads{Nil{}, Nil{}, Nil{}}
    case Con{Inlet{+x, +y, +from, item, +rate}, rest}:
      +l = led(entry_kind(find(tiles, 0n, 4n+x, 4n+y), from, rate), find(tiles, 0n, 4n+x, 4n+y), k, 4n+x, 4n+y, from,
        item, rate)
      join(l, k, leads(rest, tiles, next(l, k)))

def extra_of(l: Leads) -> +List<Tile>:
  match l:
    case Leads{es, ls, gs}:
      es

def leads_of(l: Leads) -> +List<Lead>:
  match l:
    case Leads{es, ls, gs}:
      ls

def grid_of(l: Leads) -> +List<Nat>:
  match l:
    case Leads{es, ls, gs}:
      gs

# An outlet: a belt that points out hands straight to the outside's sink;
# any other block to a conveyor just outside, pointing away.
def faces_out(s: Maybe<&2, Spot>, dir: Game.Rot) -> Bool:
  match s:
    case None{}:
      False{}
    case Some{Spot{k, Tile{b, x, y, rot, item, to, links}}}:
      is_belt(b) && P.same_rot(rot, dir)

type Drains is Data:
  Drains{extra: +List<Tile>, voids: +List<Tile>}

def drain(direct: Bool, +x: Nat, +y: Nat, +dir: Game.Rot, rest: Drains) -> Drains:
  match direct:
    case True{}:
      match rest:
        case Drains{es, vs}:
          Drains{es, outside(Void{}, B.ahead(x, y, dir, 1n), dir, None{}) <> vs}
    case False{}:
      match rest:
        case Drains{es, vs}:
          Drains{outside(Conveyor{}, B.ahead(x, y, dir, 1n), dir, None{}) <> es,
            outside(Void{}, B.ahead(x, y, dir, 2n), dir, None{}) <> vs}

def drains(outs: +List<P.Outlet>, +tiles: +List<Tile>) -> Drains:
  match outs:
    case Nil{}:
      Drains{Nil{}, Nil{}}
    case Con{P.Outlet{+x, +y, +dir}, rest}:
      drain(faces_out(find(tiles, 0n, 4n+x, 4n+y), dir), 4n+x, 4n+y, dir, drains(rest, tiles))

def drain_extra(d: Drains) -> +List<Tile>:
  match d:
    case Drains{es, vs}:
      es

def voids_of(d: Drains) -> +List<Tile>:
  match d:
    case Drains{es, vs}:
      vs

def keep(yes: Bool, l: Lead, rest: +List<Lead>) -> +List<Lead>:
  match yes:
    case True{}:
      l <> rest
    case False{}:
      rest

def lead_item(l: Lead) -> Nat:
  match l:
    case Lead{item, entry, at, dir, rate}:
      item

# The leads of one item, or all the others.
def group(ls: +List<Lead>, +item: Nat, +want: Bool) -> +List<Lead>:
  match ls:
    case Nil{}:
      Nil{}
    case Con{+l, rest}:
      keep(Bool.not(Bool.xor(Nat.is_eq(lead_item(l), item), want)), l, group(rest, item, want))

def first_item(ls: +List<Lead>) -> Nat:
  match ls:
    case Nil{}:
      1n
    case Con{l, rest}:
      lead_item(l)

# The outside belts stand grouped by item, the first inlet's item first.
def grouped(+ls: +List<Lead>) -> +List<Lead>:
  List.append(&2, Lead, group(ls, first_item(ls), True{}), group(ls, first_item(ls), False{}))

def backs(ls: +List<Lead>) -> +List<Tile>:
  match ls:
    case Nil{}:
      Nil{}
    case Con{Lead{item, entry, at, dir, rate}, rest}:
      outside(Conveyor{}, at, dir, None{}) <> backs(rest)

def feeds_of(ls: +List<Lead>, +k: Nat) -> +List<Feed>:
  match ls:
    case Nil{}:
      Nil{}
    case Con{Lead{item, entry, at, dir, rate}, rest}:
      Feed{entry, dir, k, item, Rate.per_tick(rate)} <> feeds_of(rest, 1n+k)

def spot_if(node: Bool, k: Nat) -> Maybe<&2, Nat>:
  match node:
    case True{}:
      Some{k}
    case False{}:
      None{}

def is_node_spot(s: Maybe<&2, Spot>) -> Maybe<&2, Nat>:
  match s:
    case None{}:
      None{}
    case Some{Spot{k, Tile{b, x, y, rot, item, to, links}}}:
      spot_if(is_node(b), k)

def grid_nodes(gs: +List<Game.Link>, +tiles: +List<Tile>) -> +List<Nat>:
  match gs:
    case Nil{}:
      Nil{}
    case Con{Game.Link{x, y}, rest}:
      B.cons_some(is_node_spot(find(tiles, 0n, 4n+x, 4n+y)), grid_nodes(rest, tiles))

# Everything that is placed: the print, the belts outside the inlets, those
# outside the outlets, the supply belts and the sinks, in this order. nodes:
# the nodes the grid connects to. own: outside blocks with power of their own.
type Site is Data:
  Site{places: +List<Tile>, feeds: +List<Feed>, nodes: +List<Nat>, own: +List<Nat>}

def tlen(ts: +List<Tile>) -> Nat:
  List.length(&2, Tile, ts)

def site_of(+ts: +List<Tile>, +ld: Leads, +dr: Drains, grid: +List<Game.Link>) -> Site:
  Site{
    List.append(&2, Tile, ts, List.append(&2, Tile, extra_of(ld), List.append(&2, Tile, drain_extra(dr),
      List.append(&2, Tile, backs(grouped(leads_of(ld))), voids_of(dr))))),
    feeds_of(grouped(leads_of(ld)), Nat.add(tlen(ts), Nat.add(tlen(extra_of(ld)), tlen(drain_extra(dr))))),
    grid_nodes(grid, ts), grid_of(ld)}

def site(d: Design) -> Site:
  match d:
    case Design{Layout{w, h, tiles}, inlets, outlets, grid}:
      +ts = shift(tiles)
      site_of(ts, leads(inlets, ts, tlen(ts)), drains(outlets, ts), grid)

# ---- Neighbours: proximity ----

# The side of p that touches q.
def touching(p: Tile, q: Tile) -> Maybe<&2, Game.Rot>:
  match p:
    case Tile{+pb, +px, +py, pr, pi, pt, pl}:
      match q:
        case Tile{+qb, +qx, +qy, qr, qi, qt, ql}:
          +ox = Nat.is_lt(px, Nat.add(qx, size(qb))) && Nat.is_lt(qx, Nat.add(px, size(pb)))
          +oy = Nat.is_lt(py, Nat.add(qy, size(qb))) && Nat.is_lt(qy, Nat.add(py, size(pb)))
          M.toward(oy && Nat.is_eq(qx, Nat.add(px, size(pb))), ox && Nat.is_eq(qy, Nat.add(py, size(pb))),
            oy && Nat.is_eq(Nat.add(qx, size(qb)), px), ox && Nat.is_eq(Nat.add(qy, size(qb)), py))

# The buildings that touch p, in placement order.
def near(qs: +List<Tile>, +k: Nat, +p: Tile) -> +List<B.Way>:
  match qs:
    case Nil{}:
      Nil{}
    case Con{q, rest}:
      B.way_if(touching(p, q), k, near(rest, 1n+k, p))

# ---- Bridge links: ItemBridge.linkValid ----
def same_span(a: Block, b: Block) -> Bool:
  match a b:
    case Bridge{} Bridge{}:
      True{}
    case Phase{} Phase{}:
      True{}
    case _ _:
      False{}

def reach(b: Block) -> Nat:
  match b:
    case Bridge{}:
      4n
    case Phase{}:
      12n
    case o:
      0n

# The target must be the same kind of bridge, in line, in range, and must not
# link back.
def link_hit(s: Maybe<&2, Spot>, +b: Block, +x: Nat, +y: Nat, +tx: Nat, +ty: Nat) -> Maybe<&2, B.Way>:
  match s:
    case None{}:
      None{}
    case Some{Spot{k, Tile{qb, qx, qy, qrot, qitem, qto, qlinks}}}:
      B.way_or(same_span(b, qb) && (Nat.is_eq(qx, tx) && (Nat.is_eq(qy, ty) &&
        ((Nat.is_eq(x, tx) || Nat.is_eq(y, ty)) && (Nat.is_le(B.dist(x, tx), reach(b)) &&
        (Nat.is_le(B.dist(y, ty), reach(b)) && Bool.not(B.points_at(qto, x, y))))))),
        B.Way{k, B.link_dir(x, y, tx, ty)})

def link_way(+places: +List<Tile>, t: Tile) -> Maybe<&2, B.Way>:
  match t:
    case Tile{b, +x, +y, rot, item, to, links}:
      match to:
        case None{}:
          None{}
        case Some{Game.Link{+tx, +ty}}:
          link_hit(find(places, 0n, tx, ty), b, x, y, tx, ty)

# Whether some link arrives at building i on its side d.
def any_comes(ps: +List<Tile>, +places: +List<Tile>, +i: Nat, +d: Game.Rot) -> Bool:
  match ps:
    case Nil{}:
      False{}
    case Con{p, rest}:
      B.comes(link_way(places, p), i, d) || any_comes(rest, places, i, d)

def open_sides(+places: +List<Tile>, +i: Nat) -> B.Sides:
  B.Sides{Bool.not(any_comes(places, places, i, Game.East{})), Bool.not(any_comes(places, places, i, Game.North{})),
    Bool.not(any_comes(places, places, i, Game.West{})), Bool.not(any_comes(places, places, i, Game.South{}))}

def block_of(t: Tile) -> Block:
  match t:
    case Tile{b, x, y, rot, item, to, links}:
      b

# PowerNode.maxNodes: 10, large 15 (content/Blocks.java:2485 and 2494).
def slots(b: Block) -> Nat:
  match b:
    case Large{}:
      15n
    case o:
      10n

# PowerNode.laserRange: 6 tiles, large 15 (content/Blocks.java:2486 and 2495),
# here the square of it in half tiles.
def range2(b: Block) -> Nat:
  match b:
    case Large{}:
      900n
    case o:
      144n

# PowerNode.overlaps: the target's edge is nearer to the node's centre than its range.
def laser(node: Tile, other: Tile) -> Bool:
  match node:
    case Tile{+nb, nx, ny, nr, ni, nt, nl}:
      match other:
        case Tile{+ob, ox, oy, orr, oi, ot, ol}:
          Nat.is_lt(Nat.add(B.square(B.gap(Nat.add(Nat.mul(2n, nx), size(nb)), ox, size(ob))),
            B.square(B.gap(Nat.add(Nat.mul(2n, ny), size(nb)), oy, size(ob)))), range2(nb))

def has_power(+b: Block) -> Bool:
  uses_power(b) || is_node(b)

# Block.sizeOffset: how far a building's own tile is from the lower left one.
def middle(s: Nat) -> Nat:
  match s:
    case 3n+r:
      1n+middle(1n+r)
    case o:
      0n

# The building's own tile: the middle of a block of 3x3 or 4x4, else the lower left.
def own_tile(t: Tile, tx: Nat, ty: Nat) -> Bool:
  match t:
    case Tile{Driver{}, x, y, rot, item, to, links}:
      Nat.is_eq(1n+x, tx) && Nat.is_eq(1n+y, ty)
    case Tile{Factory{+k}, x, y, rot, item, to, links}:
      Nat.is_eq(Nat.add(middle(maker_size(k)), x), tx) && Nat.is_eq(Nat.add(middle(maker_size(k)), y), ty)
    case Tile{b, x, y, rot, item, to, links}:
      Nat.is_eq(x, tx) && Nat.is_eq(y, ty)

# A node's configured link. Naming a linked building's own tile removes the
# link; otherwise it is made if the target takes power, is in range (from
# either end, for two nodes) and both have a slot free.
def relink(hit: Maybe<&2, Spot>, +rs: +List<B.Row>, +a: Nat, +pa: Tile, +tx: Nat, +ty: Nat) -> +List<B.Row>:
  match hit:
    case None{}:
      rs
    case Some{Spot{+b, +q}}:
      B.toggle_go(own_tile(q, tx, ty) && B.has_nat(B.row_at(rs, a), b),
        Bool.not(Nat.is_eq(a, b)) && (has_power(block_of(q)) &&
          ((laser(pa, q) || (is_node(block_of(q)) && laser(q, pa))) &&
          ((Bool.not(is_node(block_of(q))) || (Nat.is_lt(B.rlen(B.row_at(rs, b)), slots(block_of(q))) || B.has_nat(B.row_at(rs, b), a))) &&
          Nat.is_lt(B.rlen(B.row_at(rs, a)), slots(block_of(pa)))))),
        rs, a, b)

def node_links(ks: +List<Game.Link>, +places: +List<Tile>, +rs: +List<B.Row>, +a: Nat, +pa: Tile) -> +List<B.Row>:
  match ks:
    case Nil{}:
      rs
    case Con{Game.Link{+tx, +ty}, rest}:
      node_links(rest, places, relink(find(places, 0n, tx, ty), rs, a, pa, tx, ty), a, pa)

def node_of(t: Tile) -> Maybe<&2, +List<Game.Link>>:
  match t:
    case Tile{Node{}, x, y, rot, item, to, links}:
      Some{links}
    case Tile{Large{}, x, y, rot, item, to, links}:
      Some{links}
    case o:
      None{}

def wire_one(ks: Maybe<&2, +List<Game.Link>>, +places: +List<Tile>, +rs: +List<B.Row>, +k: Nat, +t: Tile) ->
    +List<B.Row>:
  match ks:
    case None{}:
      rs
    case Some{links}:
      node_links(links, places, B.clear(B.row_at(rs, k), rs, k), k, t)

# The nodes' configurations, applied in placement order. A node's
# configuration first drops the links other nodes made to it.
def wire(ps: +List<Tile>, +k: Nat, +places: +List<Tile>, +rs: +List<B.Row>) -> +List<B.Row>:
  match ps:
    case Nil{}:
      rs
    case Con{+t, rest}:
      wire(rest, 1n+k, places, wire_one(node_of(t), places, rs, k, t))

def no_rows(ps: +List<Tile>) -> +List<B.Row>:
  match ps:
    case Nil{}:
      Nil{}
    case Con{t, rest}:
      B.Row{Nil{}} <> no_rows(rest)

def near_power(+p: Tile, +q: Tile) -> Bool:
  B.is_side(touching(p, q)) && (has_power(block_of(p)) && (has_power(block_of(q)) &&
    (is_node(block_of(p)) || is_node(block_of(q)))))

def any_on(ps: +List<Tile>, on: +List<Bool>, +k: Nat, +pi: Tile, +mine: +List<Nat>) -> Bool:
  match ps on:
    case Con{pj, rest} Con{o, os}:
      (o && (B.has_nat(mine, k) || near_power(pi, pj))) || any_on(rest, os, 1n+k, pi, mine)
    case _ _:
      False{}

def round(ps: +List<Tile>, old: +List<Bool>, +k: Nat, +places: +List<Tile>, +on: +List<Bool>, +rs: +List<B.Row>) ->
    +List<Bool>:
  match ps old:
    case Con{+p, rest} Con{o, os}:
      (o || any_on(places, on, 0n, p, B.row_at(rs, k))) <> round(rest, os, 1n+k, places, on, rs)
    case _ _:
      Nil{}

def spread(fuel: Nat, +places: +List<Tile>, +rs: +List<B.Row>, +on: +List<Bool>) -> +List<Bool>:
  match fuel:
    case 0n:
      on
    case 1n+f:
      spread(f, places, rs, round(places, on, 0n, places, on, rs))

def members(ps: +List<Tile>) -> Nat:
  match ps:
    case Nil{}:
      0n
    case Con{t, rest}:
      Nat.add(M.ones(has_power(block_of(t))), members(rest))

# The grid's own link needs a free slot on its node.
def lit_first(ps: +List<Tile>, +k: Nat, +nodes: +List<Nat>, +own: +List<Nat>, +rs: +List<B.Row>) -> +List<Bool>:
  match ps:
    case Nil{}:
      Nil{}
    case Con{t, rest}:
      ((B.has_nat(nodes, k) && Nat.is_lt(B.rlen(B.row_at(rs, k)), slots(block_of(t)))) || B.has_nat(own, k)) <>
        lit_first(rest, 1n+k, nodes, own, rs)

# Which buildings have power.
def power(+places: +List<Tile>, nodes: +List<Nat>, own: +List<Nat>) -> +List<Bool>:
  +rs = wire(places, 0n, places, no_rows(places))
  spread(members(places), places, rs, lit_first(places, 0n, nodes, own, rs))

# ---- From the site to the machine ----
def belt_facing(t: Maybe<&2, Tile>, rot: Game.Rot) -> Bool:
  match t:
    case None{}:
      False{}
    case Some{Tile{b, x, y, r, item, to, links}}:
      is_belt(b) && P.same_rot(r, rot)

def tile_at(places: +List<Tile>, i: Maybe<&2, Nat>) -> Maybe<&2, Tile>:
  match i:
    case None{}:
      None{}
    case Some{k}:
      List.get(&2, Tile, places, k)

def track(speed: U32, armored: Bool, +rot: Game.Rot, +front: Maybe<&2, Nat>, places: +List<Tile>) -> Part:
  Track{speed, armored, rot, front, belt_facing(tile_at(places, front), rot)}

# A block that uses no power runs without it.
def oven_on(+uses: Bool, on: Bool) -> Bool:
  Bool.not(uses) || on

# Float adds 1f / craftTime to the progress each tick; Nominal counts the ticks.
def oven(t: M.Timing, +k: Maker, on: Bool, ws: +List<B.Way>) -> Part:
  match t:
    case M.Float{}:
      Oven{oven_on(power_of(k), on), power_of(k), gain_of(k), whole_of(k), ws}
    case M.Nominal{}:
      Oven{oven_on(power_of(k), on), power_of(k), 1, U32.from_nat(ticks_of(k)), ws}

# Float: a tick and 60f / 11f in units of 2^-21, both exact. Nominal: 11 moves in 60 ticks.
def lifter_part(t: M.Timing, item: Maybe<&2, Nat>, +r: Recipe) -> Part:
  match t:
    case M.Float{}:
      Lifter{item, kinds_of(r), grain_of(r), 2097152, 11439011}
    case M.Nominal{}:
      Lifter{item, kinds_of(r), grain_of(r), 11, 60}

def part_of(b: Block, +rot: Game.Rot, item: Maybe<&2, Nat>, +t: Tile, +r: Recipe, timing: M.Timing, +places: +List<Tile>,
  +i: Nat, on: Bool, +ws: +List<B.Way>) -> Part:
  match b:
    case Factory{k}:
      oven(timing, k, on, ws)
    case Conveyor{}:
      track(18790482, False{}, rot, B.pick4(B.four(ws), rot), places)
    case Titanium{}:
      track(43003360, False{}, rot, B.pick4(B.four(ws), rot), places)
    case Armored{}:
      track(43003360, True{}, rot, B.pick4(B.four(ws), rot), places)
    case Junction{}:
      Cross{B.four(ws)}
    case Bridge{}:
      Span{False{}, on, link_way(places, t), open_sides(places, i), ws}
    case Phase{}:
      Span{True{}, on, link_way(places, t), open_sides(places, i), ws}
    case Sorter{}:
      Gate{B.Sort{}, item, B.four(ws)}
    case Inverted{}:
      Gate{B.Invert{}, item, B.four(ws)}
    case Overflow{}:
      Gate{B.Over{}, item, B.four(ws)}
    case Underflow{}:
      Gate{B.Under{}, item, B.four(ws)}
    case Router{}:
      Hub{ws}
    case Distributor{}:
      Hub{ws}
    case Unloader{}:
      lifter_part(timing, item, r)
    case Void{}:
      Sink{goal_of(r)}
    case o:
      Fixed{}

def rot_of(t: Tile) -> Game.Rot:
  match t:
    case Tile{b, x, y, rot, item, to, links}:
      rot

def set_of(t: Tile) -> Maybe<&2, Nat>:
  match t:
    case Tile{b, x, y, rot, item, to, links}:
      item

def parts(ps: +List<Tile>, +k: Nat, +r: Recipe, +places: +List<Tile>, +timing: M.Timing, +on: +List<Bool>, +orders: +List<B.Row>) ->
    +List<Part>:
  match ps:
    case Nil{}:
      Nil{}
    case Con{+t, rest}:
      part_of(block_of(t), rot_of(t), set_of(t), t, r, timing, places, k, B.bool_at(on, k),
        B.permute(B.row_at(orders, k), near(places, 0n, t))) <> parts(rest, 1n+k, r, places, timing, on, orders)

# A sorter or gate keeps its turns in the bits of its rotation.
def flips_of(rot: Game.Rot) -> Cell:
  match rot:
    case Game.East{}:
      Flips{False{}, False{}, False{}, False{}}
    case Game.North{}:
      Flips{True{}, False{}, False{}, False{}}
    case Game.West{}:
      Flips{False{}, True{}, False{}, False{}}
    case Game.South{}:
      Flips{True{}, True{}, False{}, False{}}

def fresh(b: Block, rot: Game.Rot, +r: Recipe, ws: +List<B.Way>, used: +List<Nat>) -> Cell:
  match b:
    case Factory{k}:
      Craft{k, zeros0(kinds_of(r)), 0, 0n}
    case Conveyor{}:
      Belt{Empty{}, M.one(), 0n}
    case Titanium{}:
      Belt{Empty{}, M.one(), 0n}
    case Armored{}:
      Belt{Empty{}, M.one(), 0n}
    case Junction{}:
      Lanes{True{}, Nil{}, Nil{}, Nil{}, Nil{}}
    case Bridge{}:
      Stock{zeros0(kinds_of(r)), 0n, 0n, Nil{}, 0n, False{}}
    case Phase{}:
      Stock{zeros0(kinds_of(r)), 0n, 0n, Nil{}, 0n, False{}}
    case Sorter{}:
      flips_of(rot)
    case Inverted{}:
      flips_of(rot)
    case Overflow{}:
      flips_of(rot)
    case Underflow{}:
      flips_of(rot)
    case Router{}:
      Held{None{}, 0n, False{}, 0n, zeros0(kinds_of(r))}
    case Distributor{}:
      Held{None{}, 0n, False{}, 0n, zeros0(kinds_of(r))}
    case Unloader{}:
      Lift{0, first_of(r), B.ranks(B.partners(ws, used))}
    case Plastanium{}:
      Tray{None{}, 0n, False{}, 0n, 0n, 0n}
    case o:
      Still{}

def cells(ps: +List<Tile>, +k: Nat, +r: Recipe, +places: +List<Tile>, +orders: +List<B.Row>, +used: +List<B.Row>) -> +List<Cell>:
  match ps:
    case Nil{}:
      Nil{}
    case Con{+t, rest}:
      fresh(block_of(t), rot_of(t), r, B.permute(B.row_at(orders, k), near(places, 0n, t)), B.row_at(used, k)) <>
        cells(rest, 1n+k, r, places, orders, used)

# The update order starts as the placement order of the blocks that update.
def order(ps: +List<Tile>, +k: Nat) -> +List<Nat>:
  match ps:
    case Nil{}:
      Nil{}
    case Con{t, rest}:
      B.cons_nat(updates(block_of(t)), k, order(rest, 1n+k))

def zeros(feeds: +List<Feed>) -> +List<Nat>:
  match feeds:
    case Nil{}:
      Nil{}
    case Con{f, rest}:
      0n <> zeros(rest)

def overlap(p: Tile, q: Tile) -> Bool:
  match p:
    case Tile{+pb, +px, +py, pr, pi, pt, pl}:
      match q:
        case Tile{+qb, +qx, +qy, qr, qi, qt, ql}:
          (Nat.is_lt(px, Nat.add(qx, size(qb))) && Nat.is_lt(qx, Nat.add(px, size(pb)))) &&
            (Nat.is_lt(py, Nat.add(qy, size(qb))) && Nat.is_lt(qy, Nat.add(py, size(pb))))

def clear_of(qs: +List<Tile>, +p: Tile) -> Bool:
  match qs:
    case Nil{}:
      True{}
    case Con{q, rest}:
      Bool.not(overlap(p, q)) && clear_of(rest, p)

def apart(ps: +List<Tile>) -> Bool:
  match ps:
    case Nil{}:
      True{}
    case Con{p, +rest}:
      clear_of(rest, p) && apart(rest)

# Mass drivers that shoot are not modelled yet.
def modelled(b: Block) -> Bool:
  match b:
    case Driver{}:
      False{}
    case Void{}:
      False{}
    case o:
      True{}

def unlinked(b: Block, to: Maybe<&2, Game.Link>) -> Bool:
  match b:
    case Driver{}:
      match to:
        case None{}:
          True{}
        case Some{l}:
          False{}
    case o:
      False{}

# A mass driver without a link takes no items (MassDriverBuild.acceptItem needs a valid link) and
# gets none, so it only stands there. No driver of a placed print has a link, so none is shot at.
def idle_driver(t: Tile) -> Bool:
  match t:
    case Tile{b, x, y, rot, item, to, links}:
      unlinked(b, to)

def all_modelled(ts: +List<Tile>) -> Bool:
  match ts:
    case Nil{}:
      True{}
    case Con{+t, rest}:
      (modelled(block_of(t)) || idle_driver(t)) && all_modelled(rest)

def tiles_of(d: Design) -> +List<Tile>:
  match d:
    case Design{Layout{w, h, tiles}, inlets, outlets, grid}:
      tiles

def places_of(s: Site) -> +List<Tile>:
  match s:
    case Site{places, feeds, nodes, own}:
      places

# No two blocks of the site overlap, and every block of the print is modelled.
def placed(+d: Design) -> Bool:
  all_modelled(tiles_of(d)) && apart(places_of(site(d)))

def rings(ps: +List<Tile>, +k: Nat, +places: +List<Tile>, +orders: +List<B.Row>) -> +List<B.Ring>:
  match ps:
    case Nil{}:
      Nil{}
    case Con{+t, rest}:
      B.Ring{B.permute(B.row_at(orders, k), near(places, 0n, t))} <> rings(rest, 1n+k, places, orders)

def stack_block(b: Block) -> Bool:
  match b:
    case Plastanium{}:
      True{}
    case o:
      False{}

def tray_tile(t: Maybe<&2, Tile>) -> Bool:
  match t:
    case None{}:
      False{}
    case Some{Tile{b, x, y, rot, item, to, links}}:
      stack_block(b)

def is_tray(places: +List<Tile>, k: Maybe<&2, Nat>) -> Bool:
  tray_tile(tile_at(places, k))

def rot_get(t: Maybe<&2, Tile>) -> Game.Rot:
  match t:
    case None{}:
      Game.East{}
    case Some{Tile{b, x, y, rot, item, to, links}}:
      rot

def rot_at(places: +List<Tile>, k: Maybe<&2, Nat>) -> Game.Rot:
  rot_get(tile_at(places, k))

# blends(tile, rotation, 2): the plastanium conveyor behind unloads or points here.
def blend_back(+places: +List<Tile>, docks: +List<B.Dock>, +o: Maybe<&2, Nat>, rot: Game.Rot) -> Bool:
  is_tray(places, o) && (B.unloads(B.dock_at(docks, o)) || B.turned(rot_at(places, o), rot))

# blends(tile, rotation, 1 or 3): the one at that side does not unload and points here.
def blend_side(+places: +List<Tile>, docks: +List<B.Dock>, +o: Maybe<&2, Nat>, side: Game.Rot) -> Bool:
  is_tray(places, o) && (Bool.not(B.unloads(B.dock_at(docks, o))) && B.turned(rot_at(places, o), B.back(side)))

# Some placed plastanium conveyor points at this block.
def faced(ws: +List<B.Way>, +places: +List<Tile>, +placed: Nat) -> Bool:
  match ws:
    case Nil{}:
      False{}
    case Con{B.Way{+to, dir}, rest}:
      (Nat.is_lt(to, placed) && (is_tray(places, Some{to}) && B.turned(rot_at(places, Some{to}), B.back(dir)))) ||
        faced(rest, places, placed)

def new_dock(+places: +List<Tile>, +ws: +List<B.Way>, +rot: Game.Rot, +placed: Nat, +docks: +List<B.Dock>) -> B.Dock:
  +o = B.beside(ws, B.back(rot), placed)
  +behind = blend_back(places, docks, o, rot)
  B.choose_dock(
    Bool.not(blend_side(places, docks, B.beside(ws, B.right(rot), placed), B.right(rot))) &&
      Bool.not(blend_side(places, docks, B.beside(ws, B.left(rot), placed), B.left(rot))),
    is_tray(places, B.beside(ws, rot, placed)), behind,
    (Bool.not(behind) || (is_tray(places, o) && B.unloads(B.dock_at(docks, o)))) && Bool.not(faced(ws, places, placed)))

def enter(tray: Bool, +to: Nat, +places: +List<Tile>, +rings: +List<B.Ring>, placed: Nat, stack: +List<B.Frame>,
  +net: B.Net) -> B.Walk:
  match tray:
    case False{}:
      B.Walk{stack, net}
    case True{}:
      +d = new_dock(places, B.ring_at(rings, to), rot_at(places, Some{to}), placed, B.docks_of(net))
      B.entered(Bool.not(B.same_docks(d, B.dock_at(B.docks_of(net), Some{to}))), to, d, B.ring_at(rings, to), stack, net)

# A neighbour is told unless it is not placed yet, or is a busy plastanium conveyor that does not unload.
def call_on(ok: Bool, to: Nat, places: +List<Tile>, rings: +List<B.Ring>, placed: Nat, stack: +List<B.Frame>, net: B.Net) ->
    B.Walk:
  match ok:
    case False{}:
      B.Walk{stack, net}
    case True{}:
      enter(True{}, to, places, rings, placed, stack, net)

def told(+to: Nat, +places: +List<Tile>, +placed: Nat, +net: B.Net) -> Bool:
  Nat.is_lt(to, placed) && (is_tray(places, Some{to}) &&
    Bool.not(B.bool_at(B.busy_of(net), to) && Bool.not(B.unloads(B.dock_at(B.docks_of(net), Some{to})))))

def walk(fuel: Nat, stack: +List<B.Frame>, +places: +List<Tile>, +rings: +List<B.Ring>, +placed: Nat, +net: B.Net) -> B.Net:
  match fuel:
    case 0n:
      match stack:
        case Nil{}:
          net
        case Con{f, more}:
          B.ran_short(net)
    case 1n++p:
      match stack:
        case Nil{}:
          net
        case Con{B.Frame{+at, todo}, more}:
          match todo:
            case Nil{}:
              walk(p, more, places, rings, placed, B.set_busy(net, at, False{}))
            case Con{B.Way{+to, dir}, rest}:
              +r = call_on(told(to, places, placed, net), to, places, rings, placed, B.Frame{at, rest} <> more, net)
              walk(p, B.stack_of(r), places, rings, placed, B.net_of(r))

# Each block in turn is placed: it and then its earlier neighbours work out their choice.
def lay(ps: +List<Tile>, +i: Nat, +places: +List<Tile>, +rings: +List<B.Ring>, +fuel: Nat, net: B.Net) -> B.Net:
  match ps:
    case Nil{}:
      net
    case Con{t, rest}:
      lay(rest, 1n+i, places, rings, fuel,
        walk(fuel, [B.Frame{i, B.Way{i, Game.East{}} <> B.ring_at(rings, i)}], places, rings, 1n+i, net))

def has_tray(ps: +List<Tile>) -> Bool:
  match ps:
    case Nil{}:
      False{}
    case Con{t, rest}:
      tray_tile(Some{t}) || has_tray(rest)

def hauls(ps: +List<Tile>) -> +List<B.Dock>:
  match ps:
    case Nil{}:
      Nil{}
    case Con{t, rest}:
      B.Hauls{} <> hauls(rest)

def idle(ps: +List<Tile>) -> +List<Bool>:
  match ps:
    case Nil{}:
      Nil{}
    case Con{t, rest}:
      False{} <> idle(rest)

def docked(any: Bool, +places: +List<Tile>, orders: +List<B.Row>) -> B.Net:
  match any:
    case False{}:
      B.Net{Nil{}, Nil{}, False{}}
    case True{}:
      lay(places, 0n, places, rings(places, 0n, places, orders), Nat.mul(64n, 1n+tlen(places)),
        B.Net{hauls(places), idle(places), False{}})

def docks(+places: +List<Tile>, orders: +List<B.Row>) -> B.Net:
  docked(has_tray(places), places, orders)

def stacked(tray: Bool, p: Part, dock: B.Dock, front: Maybe<&2, Nat>, ws: +List<B.Way>) -> Part:
  match tray:
    case True{}:
      Stack{dock, front, ws}
    case False{}:
      p

def stacks(ps: +List<Part>, +k: Nat, +places: +List<Tile>, +rings: +List<B.Ring>, +ds: +List<B.Dock>) -> +List<Part>:
  match ps:
    case Nil{}:
      Nil{}
    case Con{p, rest}:
      stacked(is_tray(places, Some{k}), p, B.dock_at(ds, Some{k}),
        B.pick4(B.four(B.ring_at(rings, k)), rot_at(places, Some{k})), B.ring_at(rings, k)) <>
        stacks(rest, 1n+k, places, rings, ds)

# The parts, with the plastanium conveyors put in.
def trays(any: Bool, ps: +List<Part>, +places: +List<Tile>, +orders: +List<B.Row>) -> +List<Part>:
  match any:
    case False{}:
      ps
    case True{}:
      stacks(ps, 0n, places, rings(places, 0n, places, orders), B.docks_of(docks(places, orders)))

def plant_of(+r: Recipe, s: Site, timing: M.Timing, luck: B.Luck) -> Plant:
  match s:
    case Site{+places, feeds, nodes, own}:
      match luck:
        case B.Luck{+orders, used}:
          Plant{trays(has_tray(places), parts(places, 0n, r, places, timing, power(places, nodes, own), orders), places,
            orders), feeds, 0n}

# The replay of the plastanium conveyors ran out of fuel: such a print faults.
def dock_short(s: Site, l: B.Luck) -> Bool:
  B.short_of(docks(places_of(s), B.orders_of(l)))

def compile(j: Job) -> Plant:
  match j:
    case Job{r, d, t, luck}:
      plant_of(r, site(d), t, luck)

def start(+r: Recipe, s: Site, luck: B.Luck, fault: Bool) -> State:
  match s:
    case Site{+places, feeds, nodes, own}:
      match luck:
        case B.Luck{orders, used}:
          State{cells(places, 0n, r, places, orders, used), order(places, 0n), zeros(feeds), 0n, False{}, fault}

def recipe_of(j: Job) -> Recipe:
  match j:
    case Job{r, d, t, luck}:
      r

def design_of(j: Job) -> Design:
  match j:
    case Job{r, d, t, luck}:
      d

def luck_of(j: Job) -> B.Luck:
  match j:
    case Job{r, d, t, luck}:
      luck

def init(+j: Job) -> Live:
  Live{compile(j), start(recipe_of(j), site(design_of(j)), luck_of(j),
    Bool.not(placed(design_of(j))) || dock_short(site(design_of(j)), luck_of(j)))}

def after(m: Plant, r: After) -> Live:
  match r:
    case After{s, sold}:
      Live{m, s}

def step(x: Live) -> Live:
  match x:
    case Live{+m, s}:
      after(m, tick(m, s))

def report_of(r: After) -> Nat:
  match r:
    case After{s, sold}:
      sold

# How many of the goal the coming tick delivers.
def report(x: Live) -> Nat:
  match x:
    case Live{+m, s}:
      report_of(tick(m, s))

# Which makers' work is counted.
def aim(name: Nat, x: Live) -> Live:
  match x:
    case Live{Plant{parts, feeds, old}, s}:
      Live{Plant{parts, feeds, name}, s}
