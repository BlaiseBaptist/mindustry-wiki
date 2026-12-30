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

# ItemBridge.acceptItem: fewer than 10 items (those on the link don't count),
# from a bridge linked to it, or from the sides if it has a link itself.
def span_take(to: Maybe<&2, B.Way>, +held: +List<Nat>, take: Nat, turn: Nat, buffer: +List<Parcel>, count: Nat, had: Bool,
  dir: Game.Rot, f: B.From, item: Nat) -> Maybe<&2, Cell>:
  guard(Nat.is_lt(sum(held), 10n) && (B.link_of(f) || B.not_ahead(to, dir)),
    Stock{more_at(held, item), take, turn, buffer, count, had})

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

# The outside takes the goal; anything else is a fault.
def ship(goal: Bool, w: Work) -> Work:
  match goal w:
    case True{} Work{cells, done, todo, sold, wrong, lost}:
      Work{cells, done, todo, 1n+sold, wrong, lost}
    case False{} Work{cells, done, todo, sold, wrong, lost}:
      Work{cells, done, todo, sold, True{}, lost}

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

# Which items are offered (tried in this order), on which sides, and a neighbour
# that is left out.
type Offer is Data:
  Offer{items: +List<Nat>, open: B.Sides, skip: Maybe<&2, Nat>}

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

# canUnload and items.has: of the blocks here only makers can be unloaded.
def gives(c: Maybe<&2, Cell>, item: Nat) -> Bool:
  match c:
    case Some{Craft{k, held, progress, turn}}:
      Bool.not(Nat.is_eq(nth0(held, item), 0n))
    case o:
      False{}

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

def try(+ps: +List<B.Partner>, +parts: +List<Part>, +cells: +List<Cell>, +me: Nat, +item: Nat, +g: Grain) -> Maybe<&2, Chosen>:
  chosen(B.distinct(stats(ps, parts, cells, me, item, g), False{}, False{}), item, stats(ps, parts, cells, me, item, g))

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

# removeStack(item, 1)
def less_one(c: Maybe<&2, Cell>, item: Nat) -> Maybe<&2, Cell>:
  match c:
    case Some{Craft{k, held, progress, turn}}:
      Some{Craft{k, less_at(held, item), progress, turn}}
    case Some{Tray{last, +count, full, cool, warm, turn}}:
      Some{Tray{last, Nat.sub(count, 1n), Nat.is_lt(1n, count), cool, warm, turn}}
    case o:
      None{}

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

# gauge: the name of the makers whose work is counted (GenLaw.work). It has no
# effect on what happens.
type Plant is Data:
  Plant{parts: +List<Part>, feeds: +List<Feed>, gauge: Nat}

# sold: how many of the goal left in the tick.
type After is Data:
  After{state: State, sold: Nat}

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

def is_node(b: Block) -> Bool:
  match b:
    case Node{}:
      True{}
    case Large{}:
      True{}
    case o:
      False{}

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

# PowerNode.overlaps: the target's edge is nearer to the node's centre than its range.
def laser(node: Tile, other: Tile) -> Bool:
  match node:
    case Tile{+nb, nx, ny, nr, ni, nt, nl}:
      match other:
        case Tile{+ob, ox, oy, orr, oi, ot, ol}:
          Nat.is_lt(Nat.add(B.square(B.gap(Nat.add(Nat.mul(2n, nx), size(nb)), ox, size(ob))),
            B.square(B.gap(Nat.add(Nat.mul(2n, ny), size(nb)), oy, size(ob)))), range2(nb))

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

def node_of(t: Tile) -> Maybe<&2, +List<Game.Link>>:
  match t:
    case Tile{Node{}, x, y, rot, item, to, links}:
      Some{links}
    case Tile{Large{}, x, y, rot, item, to, links}:
      Some{links}
    case o:
      None{}

# The grid's own link needs a free slot on its node.
def lit_first(ps: +List<Tile>, +k: Nat, +nodes: +List<Nat>, +own: +List<Nat>, +rs: +List<B.Row>) -> +List<Bool>:
  match ps:
    case Nil{}:
      Nil{}
    case Con{t, rest}:
      ((B.has_nat(nodes, k) && Nat.is_lt(B.rlen(B.row_at(rs, k)), slots(block_of(t)))) || B.has_nat(own, k)) <>
        lit_first(rest, 1n+k, nodes, own, rs)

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

def first_item(ls: +List<Lead>) -> Nat:
  match ls:
    case Nil{}:
      1n
    case Con{l, rest}:
      lead_item(l)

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

def parts(ps: +List<Tile>, +k: Nat, +r: Recipe, +places: +List<Tile>, +timing: M.Timing, +on: +List<Bool>, +orders: +List<B.Row>) ->
    +List<Part>:
  match ps:
    case Nil{}:
      Nil{}
    case Con{+t, rest}:
      part_of(block_of(t), rot_of(t), set_of(t), t, r, timing, places, k, B.bool_at(on, k),
        B.permute(B.row_at(orders, k), near(places, 0n, t))) <> parts(rest, 1n+k, r, places, timing, on, orders)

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

def plant_of(+r: Recipe, s: Site, timing: M.Timing, luck: B.Luck) -> Plant:
  match s:
    case Site{+places, feeds, nodes, own}:
      match luck:
        case B.Luck{+orders, used}:
          Plant{trays(has_tray(places), parts(places, 0n, r, places, timing, power(places, nodes, own), orders), places,
            orders), feeds, 0n}

# The recipe says which item is wanted and what the items are.
type Job is Data:
  Job{recipe: Recipe, design: Design, timing: M.Timing, luck: B.Luck}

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

def init(+j: Job) -> Live:
  Live{compile(j), start(recipe_of(j), site(design_of(j)), luck_of(j),
    Bool.not(placed(design_of(j))) || dock_short(site(design_of(j)), luck_of(j)))}

def after(m: Plant, r: After) -> Live:
  match r:
    case After{s, sold}:
      Live{m, s}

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
