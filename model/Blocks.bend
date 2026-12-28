import Base
import ../Inventory.bend as I
import ./Game.bend as Game
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate
import ./Repeat.bend as Rep
import ./Service.bend as Service
import ./Arith.bend as A

# A tick model of silicon prints built from Serpulo's whole Distribution
# category, restated from the v160.9 source (core/src/mindustry/...):
# Conveyor, ArmoredConveyor, Junction, BufferedItemBridge, ItemBridge, Sorter,
# OverflowGate, Router, Unloader, GenericCrafter and BuildingComp.
# It keeps Machine's floats, belts and smelters and Ports' feeds and service.
# Not modelled yet: plastanium conveyors and mass drivers (a print with one
# faults from the start). BLOCKS.md is still to be written; REPORT.md lists
# what was compared with what.

# ---- Vocabulary ----

type Block is Data:
  Smelter{}
  Node{}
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
  # The outside's item sink behind an outlet. Not a block of a print.
  Void{}

# x, y is the lower left tile. item is the setting of a sorter or unloader,
# to the absolute target of a bridge, links those of a node.
type Tile is Data:
  Tile{block: Block, x: Nat, y: Nat, rot: Game.Rot, item: Maybe<&2, M.Item>, to: Maybe<&2, Game.Link>,
    links: +List<Game.Link>}

type Layout is Data:
  Layout{width: Nat, height: Nat, tiles: +List<Tile>}

def size(b: Block) -> Nat:
  match b:
    case Smelter{}:
      2n
    case Distributor{}:
      2n
    case Driver{}:
      3n
    case o:
      1n

# Construction items, summed over item types (Blocks.java).
def cost(b: Block) -> Nat:
  match b:
    case Smelter{}:
      55n
    case Node{}:
      8n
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

# ---- Directions ----

def left(r: Game.Rot) -> Game.Rot:
  match r:
    case Game.East{}:
      Game.North{}
    case Game.North{}:
      Game.West{}
    case Game.West{}:
      Game.South{}
    case Game.South{}:
      Game.East{}

def back(r: Game.Rot) -> Game.Rot:
  left(left(r))

def right(r: Game.Rot) -> Game.Rot:
  left(left(left(r)))

# ---- The fixed machine ----

# A neighbour and the side it is on.
type Way is Data:
  Way{to: Nat, dir: Game.Rot}

# nearby(dir) of a 1x1 block.
type Four is Data:
  Four{e: Maybe<&2, Nat>, n: Maybe<&2, Nat>, w: Maybe<&2, Nat>, s: Maybe<&2, Nat>}

type Sides is Data:
  Sides{e: Bool, n: Bool, w: Bool, s: Bool}

type Valve is Data:
  Sort{}
  Invert{}
  Over{}
  Under{}

# What a plastanium conveyor does: carry stacks on, take items in, or hand them out.
type Dock is Data:
  Hauls{}
  Loads{}
  Unloads{}

type Part is Data:
  # front is the block it faces; aligned: that is a belt facing the same way.
  Track{speed: U32, armored: Bool, rot: Game.Rot, front: Maybe<&2, Nat>, aligned: Bool}
  Oven{powered: Bool, gain: U32, full: U32, near: +List<Way>}
  # Router and distributor.
  Hub{near: +List<Way>}
  Cross{near: Four}
  # Bridge and phase conveyor. to: the valid link. open: sides no link comes in from.
  Span{phase: Bool, powered: Bool, to: Maybe<&2, Way>, open: Sides, near: +List<Way>}
  Gate{kind: Valve, item: Maybe<&2, M.Item>, near: Four}
  # unit is added each tick; a move costs full.
  Lifter{item: Maybe<&2, M.Item>, unit: U32, full: U32}
  # Plastanium conveyor. front: the block it points at.
  Stack{dock: Dock, front: Maybe<&2, Nat>, near: +List<Way>}
  Sink{}
  Fixed{}

# An item in a queue and its age at the owner's next update.
type Parcel is Data:
  Parcel{item: M.Item, age: Nat}

type Partner is Data:
  Partner{to: Nat, dir: Game.Rot, used: Nat}

type Cell is Data:
  Belt{load: M.Load, low: U32, nap: Nat}
  Smelt{coal: Nat, sand: Nat, made: Nat, progress: U32, turn: Nat}
  # sand, coal, silicon: where the next search of the neighbours starts, per item.
  Held{item: Maybe<&2, M.Item>, from: Nat, gate: Bool, age: Nat, sand: Nat, coal: Nat, silicon: Nat}
  # seen: the tick's parity at the last update.
  Lanes{seen: Bool, e: +List<Parcel>, n: +List<Parcel>, w: +List<Parcel>, s: +List<Parcel>}
  # take: the item the next take starts at. count and had are the phase conveyor's.
  Stock{sand: Nat, coal: Nat, silicon: Nat, take: M.Item, turn: Nat, buffer: +List<Parcel>, count: Nat, had: Bool}
  Flips{e: Bool, n: Bool, w: Bool, s: Bool}
  Lift{timer: U32, last: M.Item, partners: +List<Partner>}
  # A stack of count items of the kind last. cool: updates until the cooldown is 0; warm: how many
  # more looks find it above 1 (2 after sending a stack, 1 after getting one, 4/60 less each update).
  Tray{last: Maybe<&2, M.Item>, count: Nat, full: Bool, cool: Nat, warm: Nat, turn: Nat}
  Still{}

# Who hands an item over: its index, whether it is a conveyor, a sorter or
# gate, one of those fed by another, an overflow gate, a bridge along its link.
type From is Data:
  From{index: Nat, belt: Bool, inst: Bool, third: Bool, over: Bool, link: Bool}

# What is the same for every update of a tick: the smelters' 5-tick timer, the
# bridges' 4-tick timer, the parity, and that power has started.
type Tick is Data:
  Tick{fire: Bool, beat: Bool, tock: Bool, warm: Bool}

type Work is Data:
  Work{cells: +List<Cell>, done: +List<Nat>, todo: +List<Nat>, sold: Nat, wrong: Bool, lost: Bool}

type Moved is Data:
  Moved{cell: Cell, work: Work}

def plain(i: Nat) -> From:
  From{i, False{}, False{}, False{}, False{}, False{}}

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

def pick4(f: Four, d: Game.Rot) -> Maybe<&2, Nat>:
  match f:
    case Four{e, n, w, s}:
      match d:
        case Game.East{}:
          e
        case Game.North{}:
          n
        case Game.West{}:
          w
        case Game.South{}:
          s

def bit(f: Sides, d: Game.Rot) -> Bool:
  match f:
    case Sides{e, n, w, s}:
      match d:
        case Game.East{}:
          e
        case Game.North{}:
          n
        case Game.West{}:
          w
        case Game.South{}:
          s

def is_some(m: Maybe<&2, Nat>) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{k}:
      True{}

def same_set(set: Maybe<&2, M.Item>, item: M.Item) -> Bool:
  match set:
    case None{}:
      False{}
    case Some{i}:
      M.same_item(i, item)

# ---- Accepting: acceptItem ----

def qlen(w: +List<Parcel>) -> Nat:
  match w:
    case Nil{}:
      0n
    case Con{h, t}:
      1n+qlen(t)

def fresh_age(seen: Bool, tock: Bool) -> Nat:
  M.ones(Bool.not(Bool.xor(seen, tock)))

def queued(ok: Bool, q: +List<Parcel>, item: M.Item, age: Nat) -> Maybe<&2, +List<Parcel>>:
  match ok:
    case True{}:
      Some{List.append(&2, Parcel, q, [Parcel{item, age}])}
    case False{}:
      None{}

def belted(l: Maybe<&2, M.Load>, low: U32) -> Maybe<&2, Cell>:
  match l:
    case None{}:
      None{}
    case Some{v}:
      Some{Belt{v, low, 0n}}

def belt_in(free: Bool, load: M.Load, item: M.Item, y: U32, low: U32) -> Maybe<&2, Cell>:
  match free:
    case False{}:
      None{}
    case True{}:
      belted(M.push(load, item, y), low)

# Conveyor.acceptItem and ArmoredConveyor's: from behind or the side, never
# head-on; an armored belt takes a side entry only from a conveyor.
def belt_take(e: M.Exit, +armored: Bool, +belt: Bool, load: M.Load, item: M.Item, +low: U32) -> Maybe<&2, Cell>:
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

# GenericCrafter.acceptItem: coal and sand, fewer than 10 of each.
def oven_take(+coal: Nat, +sand: Nat, made: Nat, progress: U32, turn: Nat, item: M.Item) -> Maybe<&2, Cell>:
  match item:
    case M.Coal{}:
      guard(Nat.is_lt(coal, 10n), Smelt{1n+coal, sand, made, progress, turn})
    case M.Sand{}:
      guard(Nat.is_lt(sand, 10n), Smelt{coal, 1n+sand, made, progress, turn})
    case M.Silicon{}:
      None{}

def index_of(f: From) -> Nat:
  match f:
    case From{index, belt, inst, third, over, link}:
      index

def belt_of(f: From) -> Bool:
  match f:
    case From{index, belt, inst, third, over, link}:
      belt

def inst_of(f: From) -> Bool:
  match f:
    case From{index, belt, inst, third, over, link}:
      inst

def third_of(f: From) -> Bool:
  match f:
    case From{index, belt, inst, third, over, link}:
      third

def over_of(f: From) -> Bool:
  match f:
    case From{index, belt, inst, third, over, link}:
      over

def link_of(f: From) -> Bool:
  match f:
    case From{index, belt, inst, third, over, link}:
      link

# Router.acceptItem: only when empty.
def hub_take(held: Maybe<&2, M.Item>, +f: From, item: M.Item, sand: Nat, coal: Nat, silicon: Nat) -> Maybe<&2, Cell>:
  match held:
    case None{}:
      Some{Held{Some{item}, index_of(f), over_of(f), 0n, sand, coal, silicon}}
    case Some{i}:
      None{}

def lane_ok(q: +List<Parcel>, to: Maybe<&2, Nat>) -> Bool:
  Nat.is_lt(qlen(q), 6n) && is_some(to)

def add(q: +List<Parcel>, item: M.Item, age: Nat) -> +List<Parcel>:
  List.append(&2, Parcel, q, [Parcel{item, age}])

# Junction.acceptItem: room in the lane of this direction and some block beyond.
def cross_take(+near: Four, +seen: Bool, +e: +List<Parcel>, +n: +List<Parcel>, +w: +List<Parcel>, +s: +List<Parcel>,
  dir: Game.Rot, item: M.Item, tock: Bool) -> Maybe<&2, Cell>:
  match dir:
    case Game.East{}:
      guard(lane_ok(e, pick4(near, Game.East{})), Lanes{seen, add(e, item, fresh_age(seen, tock)), n, w, s})
    case Game.North{}:
      guard(lane_ok(n, pick4(near, Game.North{})), Lanes{seen, e, add(n, item, fresh_age(seen, tock)), w, s})
    case Game.West{}:
      guard(lane_ok(w, pick4(near, Game.West{})), Lanes{seen, e, n, add(w, item, fresh_age(seen, tock)), s})
    case Game.South{}:
      guard(lane_ok(s, pick4(near, Game.South{})), Lanes{seen, e, n, w, add(s, item, fresh_age(seen, tock))})

# checkAccept: a linked bridge takes from every side but the one its link points to.
def not_ahead(to: Maybe<&2, Way>, dir: Game.Rot) -> Bool:
  match to:
    case None{}:
      False{}
    case Some{Way{k, d}}:
      Bool.not(P.same_rot(back(dir), d))

def stock_add(item: M.Item, sand: Nat, coal: Nat, silicon: Nat, take: M.Item, turn: Nat, buffer: +List<Parcel>,
  count: Nat, had: Bool) -> Cell:
  match item:
    case M.Sand{}:
      Stock{1n+sand, coal, silicon, take, turn, buffer, count, had}
    case M.Coal{}:
      Stock{sand, 1n+coal, silicon, take, turn, buffer, count, had}
    case M.Silicon{}:
      Stock{sand, coal, 1n+silicon, take, turn, buffer, count, had}

# ItemBridge.acceptItem: fewer than 10 items (those on the link don't count),
# from a bridge linked to it, or from the sides if it has a link itself.
def span_take(to: Maybe<&2, Way>, +sand: Nat, +coal: Nat, +silicon: Nat, take: M.Item, turn: Nat,
  buffer: +List<Parcel>, count: Nat, had: Bool, dir: Game.Rot, f: From, item: M.Item) -> Maybe<&2, Cell>:
  guard(Nat.is_lt(Nat.add(sand, Nat.add(coal, silicon)), 10n) && (link_of(f) || not_ahead(to, dir)),
    stock_add(item, sand, coal, silicon, take, turn, buffer, count, had))

def loads(d: Dock) -> Bool:
  match d:
    case Loads{}:
      True{}
    case o:
      False{}

def unloads(d: Dock) -> Bool:
  match d:
    case Unloads{}:
      True{}
    case o:
      False{}

def is_item(a: Maybe<&2, M.Item>, item: M.Item) -> Bool:
  match a:
    case None{}:
      False{}
    case Some{i}:
      M.same_item(i, item)

def is_place(a: Maybe<&2, Nat>, k: Nat) -> Bool:
  match a:
    case None{}:
      False{}
    case Some{x}:
      Nat.is_eq(x, k)

def tray_in(ok: Bool, item: M.Item, count: Nat, cool: Nat, warm: Nat, turn: Nat) -> Maybe<&2, Cell>:
  match ok:
    case True{}:
      Some{Tray{Some{item}, 1n+count, True{}, cool, warm, turn}}
    case False{}:
      None{}

# StackConveyor.acceptItem: only a loading one, cooled to 1, with room, holding nothing else, and
# not from the block it points at.
def tray_take(dock: Dock, front: Maybe<&2, Nat>, last: Maybe<&2, M.Item>, +count: Nat, cool: Nat, +warm: Nat,
  turn: Nat, f: From, +item: M.Item) -> Maybe<&2, Cell>:
  tray_in(loads(dock) && (Nat.is_eq(warm, 0n) && ((Nat.is_eq(count, 0n) || is_item(last, item)) &&
    (Nat.is_lt(count, 10n) && Bool.not(is_place(front, index_of(f)))))), item, count, cool, warm, turn)

# acceptItem and handleItem of a block that holds items: its cell with the item added.
def take(part: Maybe<&2, Part>, cell: Maybe<&2, Cell>, +dir: Game.Rot, +f: From, item: M.Item, tock: Bool) ->
    Maybe<&2, Cell>:
  match part:
    case Some{Track{speed, armored, rot, front, aligned}}:
      match cell:
        case Some{Belt{load, low, nap}}:
          belt_take(M.meet(0n, dir, rot), armored, belt_of(f), load, item, low)
        case o:
          None{}
    case Some{Oven{powered, gain, full, near}}:
      match cell:
        case Some{Smelt{coal, sand, made, progress, turn}}:
          oven_take(coal, sand, made, progress, turn, item)
        case o:
          None{}
    case Some{Hub{near}}:
      match cell:
        case Some{Held{held, from, gate, age, sand, coal, silicon}}:
          hub_take(held, f, item, sand, coal, silicon)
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
        case Some{Stock{sand, coal, silicon, tk, turn, buffer, count, had}}:
          span_take(to, sand, coal, silicon, tk, turn, buffer, count, had, dir, f, item)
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

# ---- Sorters and gates: getTileTarget ----

# Where a sorter or gate sends an item, and the flip bit it toggles.
type Pick is Data:
  Stay{}
  Go{turn: Game.Rot, flip: Maybe<&2, Game.Rot>}

# Both sides accept: they take turns, by the bit.
def split(first: Game.Rot, okf: Bool, second: Game.Rot, oks: Bool, at: Game.Rot, flipped: Bool) -> Pick:
  match okf oks:
    case True{} True{}:
      match flipped:
        case False{}:
          Go{first, Some{at}}
        case True{}:
          Go{second, Some{at}}
    case True{} False{}:
      Go{first, None{}}
    case False{} True{}:
      Go{second, None{}}
    case False{} False{}:
      Stay{}

def or_front(p: Pick, ok: Bool, dir: Game.Rot) -> Pick:
  match p:
    case Stay{}:
      match ok:
        case True{}:
          Go{dir, None{}}
        case False{}:
          Stay{}
    case o:
      o

# A sorter sends its item straight on; an inverted one every other item.
def straight(kind: Valve, set: Maybe<&2, M.Item>, item: M.Item) -> Bool:
  match kind:
    case Sort{}:
      same_set(set, item)
    case Invert{}:
      Bool.not(same_set(set, item))
    case o:
      False{}

# okf, oka, okb: whether the block ahead, to the right and to the left would
# take the item. A sorter's bit is named by the direction of travel and its
# right side comes first; a gate's by the side the item came from, left first.
def plan(kind: Valve, +ahead: Bool, +dir: Game.Rot, +okf: Bool, +oka: Bool, +okb: Bool, +flips: Sides) -> Pick:
  match kind:
    case Over{}:
      match okf:
        case True{}:
          Go{dir, None{}}
        case False{}:
          split(left(dir), okb, right(dir), oka, back(dir), bit(flips, back(dir)))
    case Under{}:
      or_front(split(left(dir), okb, right(dir), oka, back(dir), bit(flips, back(dir))), okf, dir)
    case o:
      match ahead:
        case True{}:
          or_front(Stay{}, okf, dir)
        case False{}:
          split(right(dir), oka, left(dir), okb, dir, bit(flips, dir))

def going(p: Pick) -> Bool:
  match p:
    case Stay{}:
      False{}
    case Go{turn, flip}:
      True{}

def heading(p: Pick, dir: Game.Rot) -> Game.Rot:
  match p:
    case Stay{}:
      dir
    case Go{turn, flip}:
      turn

def target(near: Four, p: Pick) -> Maybe<&2, Nat>:
  match p:
    case Stay{}:
      None{}
    case Go{turn, flip}:
      pick4(near, turn)

def or0(m: Maybe<&2, Nat>) -> Nat:
  match m:
    case None{}:
      0n
    case Some{k}:
      k

def is_over(kind: Valve) -> Bool:
  match kind:
    case Over{}:
      True{}
    case o:
      False{}

# What a sorter or gate looks like to the block it hands on to.
def onward(me: Maybe<&2, Nat>, kind: Valve, f: From) -> From:
  From{or0(me), False{}, True{}, inst_of(f), is_over(kind), False{}}

def taken(c: Maybe<&2, Cell>) -> Bool:
  match c:
    case None{}:
      False{}
    case Some{v}:
      True{}

# acceptItem(source, item) of the block `me`. A sorter or gate asks the blocks
# it could hand on to; two in a row work and a third refuses, so fuel 3 is enough.
def accepts(fuel: Nat, +parts: +List<Part>, +cells: +List<Cell>, +me: Maybe<&2, Nat>, part: Maybe<&2, Part>,
  cell: Maybe<&2, Cell>, +dir: Game.Rot, +f: From, +item: M.Item) -> Bool:
  match fuel:
    case 0n:
      False{}
    case 1n++p:
      match part:
        case Some{Gate{+kind, set, +near}}:
          match cell:
            case Some{Flips{e, n, w, s}}:
              Bool.not(third_of(f)) && going(plan(kind, straight(kind, set, item), dir,
                accepts(p, parts, cells, pick4(near, dir), part_at(parts, pick4(near, dir)),
                  cell_at(cells, pick4(near, dir)), dir, onward(me, kind, f), item),
                accepts(p, parts, cells, pick4(near, right(dir)), part_at(parts, pick4(near, right(dir))),
                  cell_at(cells, pick4(near, right(dir))), right(dir), onward(me, kind, f), item),
                accepts(p, parts, cells, pick4(near, left(dir)), part_at(parts, pick4(near, left(dir))),
                  cell_at(cells, pick4(near, left(dir))), left(dir), onward(me, kind, f), item),
                Sides{e, n, w, s}))
            case o:
              False{}
        case Some{Sink{}}:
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

# The outside takes silicon; anything else is a fault.
def ship(item: M.Item, w: Work) -> Work:
  match item w:
    case M.Silicon{} Work{cells, done, todo, sold, wrong, lost}:
      Work{cells, done, todo, 1n+sold, wrong, lost}
    case o Work{cells, done, todo, sold, wrong, lost}:
      Work{cells, done, todo, sold, True{}, lost}

def toggle(f: Sides, d: Game.Rot) -> Cell:
  match f:
    case Sides{e, n, w, s}:
      match d:
        case Game.East{}:
          Flips{Bool.not(e), n, w, s}
        case Game.North{}:
          Flips{e, Bool.not(n), w, s}
        case Game.West{}:
          Flips{e, n, Bool.not(w), s}
        case Game.South{}:
          Flips{e, n, w, Bool.not(s)}

def flip(me: Maybe<&2, Nat>, p: Pick, f: Sides, w: Work) -> Work:
  match p:
    case Go{turn, Some{d}}:
      stored(Some{toggle(f, d)}, False{}, me, w)
    case o:
      w

def tock_of(t: Tick) -> Bool:
  match t:
    case Tick{fire, beat, tock, warm}:
      tock

# handleItem(source, item) of the block `me`, which accepted it.
def hand(fuel: Nat, +parts: +List<Part>, +t: Tick, +me: Maybe<&2, Nat>, part: Maybe<&2, Part>,
  +cell: Maybe<&2, Cell>, +dir: Game.Rot, +f: From, +item: M.Item, +w: Work) -> Work:
  match fuel:
    case 0n:
      lose(w)
    case 1n++p:
      match part:
        case Some{Gate{+kind, set, +near}}:
          match cell:
            case Some{Flips{e, n, w2, s}}:
              +pick = plan(kind, straight(kind, set, item), dir,
                accepts(p, parts, cells_of(w), pick4(near, dir), part_at(parts, pick4(near, dir)),
                  cell_at(cells_of(w), pick4(near, dir)), dir, onward(me, kind, f), item),
                accepts(p, parts, cells_of(w), pick4(near, right(dir)), part_at(parts, pick4(near, right(dir))),
                  cell_at(cells_of(w), pick4(near, right(dir))), right(dir), onward(me, kind, f), item),
                accepts(p, parts, cells_of(w), pick4(near, left(dir)), part_at(parts, pick4(near, left(dir))),
                  cell_at(cells_of(w), pick4(near, left(dir))), left(dir), onward(me, kind, f), item),
                Sides{e, n, w2, s})
              +v = flip(me, pick, Sides{e, n, w2, s}, w)
              hand(p, parts, t, target(near, pick), part_at(parts, target(near, pick)),
                cell_at(cells_of(v), target(near, pick)), heading(pick, dir), onward(me, kind, f), item, v)
            case o:
              lose(w)
        case Some{Sink{}}:
          ship(item, w)
        case o:
          stored(take(o, cell, dir, f, item, tock_of(t)), asleep(cell), me, w)

def sent(ok: Bool, +parts: +List<Part>, +t: Tick, +to: Maybe<&2, Nat>, dir: Game.Rot, f: From, item: M.Item,
  +w: Work) -> Maybe<&2, Work>:
  match ok:
    case True{}:
      Some{hand(3n, parts, t, to, part_at(parts, to), cell_at(cells_of(w), to), dir, f, item, w)}
    case False{}:
      None{}

# acceptItem, then handleItem. None: refused, and nothing changed.
def give(+parts: +List<Part>, +t: Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: From, +item: M.Item, +w: Work) ->
    Maybe<&2, Work>:
  sent(accepts(3n, parts, cells_of(w), to, part_at(parts, to), cell_at(cells_of(w), to), dir, f, item),
    parts, t, to, dir, f, item, w)

# ---- Belts: ConveyorBuild.updateTile, as Machine's ----

type Lane is Data:
  Lane{me: Nat, front: Maybe<&2, Nat>, rot: Game.Rot}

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

def exits(end: Bool, +parts: +List<Part>, +t: Tick, ln: Lane, item: M.Item, w: Work) -> Maybe<&2, Work>:
  match end:
    case True{}:
      match ln:
        case Lane{me, front, rot}:
          give(parts, t, front, rot, From{me, True{}, False{}, False{}, False{}, False{}}, item, w)
    case False{}:
      None{}

def leave(+p: U32, +parts: +List<Part>, +t: Tick, ln: Lane, item: M.Item, w: Work) -> Maybe<&2, Work>:
  exits(U32.is_le(M.one(), p), parts, t, ln, item, w)

def one.go(gone: Maybe<&2, Work>, a: M.Item, +p: U32, w: Work) -> Moved:
  match gone:
    case Some{v}:
      Moved{Belt{M.Empty{}, M.one(), 0n}, v}
    case None{}:
      Moved{Belt{M.One{a, p}, p, 0n}, w}

def move1(+a: M.Item, +p: U32, +parts: +List<Part>, +t: Tick, ln: Lane, +w: Work) -> Moved:
  one.go(leave(p, parts, t, ln, a, w), a, p, w)

def two.go(gone: Maybe<&2, Work>, a: M.Item, +p: U32, b: M.Item, +q: U32, +speed: U32, +lim: U32,
  +parts: +List<Part>, +t: Tick, ln: Lane, w: Work) -> Moved:
  match gone:
    case Some{v}:
      move1(b, M.lead(q, speed, lim), parts, t, ln, v)
    case None{}:
      +q1 = M.follow(q, p, speed, lim)
      Moved{Belt{M.Two{a, p, b, q1}, M.lower(p, q1), 0n}, w}

def move2(+a: M.Item, +p: U32, b: M.Item, q: U32, speed: U32, lim: U32, +parts: +List<Part>, +t: Tick,
  +ln: Lane, +w: Work) -> Moved:
  two.go(leave(p, parts, t, ln, a, w), a, p, b, q, speed, lim, parts, t, ln, w)

def three.go(gone: Maybe<&2, Work>, a: M.Item, +p: U32, b: M.Item, +q: U32, c: M.Item, +r: U32, +speed: U32,
  +lim: U32, +parts: +List<Part>, +t: Tick, ln: Lane, w: Work) -> Moved:
  match gone:
    case Some{v}:
      move2(b, M.lead(q, speed, lim), c, r, speed, lim, parts, t, ln, v)
    case None{}:
      +q1 = M.follow(q, p, speed, lim)
      +r1 = M.follow(r, q1, speed, lim)
      Moved{Belt{M.Three{a, p, b, q1, c, r1}, M.lower(M.lower(p, q1), r1), 0n}, w}

def move3(+a: M.Item, +p: U32, b: M.Item, q: U32, c: M.Item, r: U32, speed: U32, lim: U32,
  +parts: +List<Part>, +t: Tick, +ln: Lane, +w: Work) -> Moved:
  three.go(leave(p, parts, t, ln, a, w), a, p, b, q, c, r, speed, lim, parts, t, ln, w)

def roll(load: M.Load, +nap: Nat, +speed: U32, +lim: U32, +parts: +List<Part>, +t: Tick, ln: Lane, w: Work) ->
    Moved:
  match load:
    case M.Empty{}:
      Moved{Belt{M.Empty{}, M.one(), M.doze(Nat.is_lt(nap, 60n), nap)}, w}
    case M.One{a, p}:
      move1(a, M.lead(p, speed, lim), parts, t, ln, w)
    case M.Two{a, p, b, q}:
      move2(a, M.lead(p, speed, lim), b, q, speed, lim, parts, t, ln, w)
    case M.Three{a, p, b, q, c, r}:
      move3(a, M.lead(p, speed, lim), b, q, c, r, speed, lim, parts, t, ln, w)

# ---- Offering to the neighbours in turn: offload, dump and Router.getTileTarget ----

# Which items are offered (tried in the order sand, coal, silicon), on which
# sides, and a neighbour that is left out.
type Offer is Data:
  Offer{sand: Bool, coal: Bool, silicon: Bool, open: Sides, skip: Maybe<&2, Nat>}

# The neighbour that accepts, its place in the list, and the item it takes.
type Found is Data:
  Found{k: Nat, to: Nat, dir: Game.Rot, item: M.Item}

def all_sides() -> Sides:
  Sides{True{}, True{}, True{}, True{}}

def only(item: M.Item, skip: Maybe<&2, Nat>) -> Offer:
  match item:
    case M.Sand{}:
      Offer{True{}, False{}, False{}, all_sides(), skip}
    case M.Coal{}:
      Offer{False{}, True{}, False{}, all_sides(), skip}
    case M.Silicon{}:
      Offer{False{}, False{}, True{}, all_sides(), skip}

def first3(a: Bool, b: Bool, c: Bool) -> Maybe<&2, M.Item>:
  match a b c:
    case True{} y z:
      Some{M.Sand{}}
    case False{} True{} z:
      Some{M.Coal{}}
    case False{} False{} True{}:
      Some{M.Silicon{}}
    case False{} False{} False{}:
      None{}

def skipped(skip: Maybe<&2, Nat>, to: Nat) -> Bool:
  match skip:
    case None{}:
      False{}
    case Some{k}:
      Nat.is_eq(k, to)

def wants(+parts: +List<Part>, +cells: +List<Cell>, +f: From, o: Offer, way: Way) -> Maybe<&2, M.Item>:
  match o:
    case Offer{sand, coal, silicon, open, skip}:
      match way:
        case Way{+to, +dir}:
          +ok = bit(open, dir) && Bool.not(skipped(skip, to))
          first3(
            ok && (sand && accepts(3n, parts, cells, Some{to}, List.get(&2, Part, parts, to),
              List.get(&2, Cell, cells, to), dir, f, M.Sand{})),
            ok && (coal && accepts(3n, parts, cells, Some{to}, List.get(&2, Part, parts, to),
              List.get(&2, Cell, cells, to), dir, f, M.Coal{})),
            ok && (silicon && accepts(3n, parts, cells, Some{to}, List.get(&2, Part, parts, to),
              List.get(&2, Cell, cells, to), dir, f, M.Silicon{})))

def due(now: Bool, +parts: +List<Part>, +cells: +List<Cell>, +f: From, o: Offer, way: Way) -> Maybe<&2, M.Item>:
  match now:
    case True{}:
      wants(parts, cells, f, o, way)
    case False{}:
      None{}

def found(item: Maybe<&2, M.Item>, way: Way, k: Nat, rest: Unit -> Maybe<&2, Found>) -> Maybe<&2, Found>:
  match item:
    case Some{i}:
      match way:
        case Way{to, dir}:
          Some{Found{k, to, dir, i}}
    case None{}:
      rest(Unit{})

# late: the neighbours from turn on; otherwise the ones before it.
def seek(ways: +List<Way>, +k: Nat, +turn: Nat, +late: Bool, +parts: +List<Part>, +cells: +List<Cell>, +f: From,
  +o: Offer) -> Maybe<&2, Found>:
  match ways:
    case Nil{}:
      None{}
    case Con{+way, rest}:
      found(due(Bool.not(Bool.xor(Nat.is_le(turn, k), late)), parts, cells, f, o, way), way, k,
        u => seek(rest, 1n+k, turn, late, parts, cells, f, o))

def or_early(got: Maybe<&2, Found>, ways: +List<Way>, turn: Nat, +parts: +List<Part>, +cells: +List<Cell>,
  +f: From, +o: Offer) -> Maybe<&2, Found>:
  match got:
    case Some{x}:
      Some{x}
    case None{}:
      seek(ways, 0n, turn, False{}, parts, cells, f, o)

# The first neighbour, from turn on and round again, that takes an offered item.
def scan(+ways: +List<Way>, +turn: Nat, +parts: +List<Part>, +cells: +List<Cell>, +f: From, +o: Offer) ->
    Maybe<&2, Found>:
  or_early(seek(ways, 0n, turn, True{}, parts, cells, f, o), ways, turn, parts, cells, f, o)

# The next turn, the item that went and the work after it.
type Sent is Data:
  Sent{turn: Nat, item: M.Item, work: Work}

def emit(got: Maybe<&2, Found>, +parts: +List<Part>, +t: Tick, f: From, +w: Work) -> Maybe<&2, Sent>:
  match got:
    case None{}:
      None{}
    case Some{Found{k, +to, dir, +item}}:
      Some{Sent{1n+k, item, hand(3n, parts, t, Some{to}, List.get(&2, Part, parts, to),
        List.get(&2, Cell, cells_of(w), to), dir, f, item, w)}}

def unload(+parts: +List<Part>, +t: Tick, +me: Nat, near: +List<Way>, turn: Nat, o: Offer, +w: Work) ->
    Maybe<&2, Sent>:
  emit(scan(near, turn, parts, cells_of(w), plain(me), o), parts, t, plain(me), w)

# ---- Smelters: GenericCrafter, as Machine's ----

def silicon_only() -> Offer:
  only(M.Silicon{}, None{})

# A new silicon goes straight out if a neighbour takes it, else into the buffer.
def crafted(out: Maybe<&2, Sent>, coal: Nat, sand: Nat, made: Nat, progress: U32, turn: Nat, w: Work) -> Moved:
  match out:
    case Some{Sent{k, item, v}}:
      Moved{Smelt{coal, sand, made, progress, k}, v}
    case None{}:
      Moved{Smelt{coal, sand, 1n+made, progress, turn}, w}

def heat(unfinished: Bool, coal: Nat, sand: Nat, made: Nat, +progress: U32, full: U32, +turn: Nat,
  +parts: +List<Part>, +t: Tick, +me: Nat, near: +List<Way>, +w: Work) -> Moved:
  match unfinished:
    case True{}:
      Moved{Smelt{1n+coal, 2n+sand, made, M.within(progress), turn}, w}
    case False{}:
      crafted(unload(parts, t, me, near, turn, silicon_only(), w), coal, sand, made,
        M.within((progress - full : U32)), turn, w)

def cook(ready: Bool, coal: Nat, sand: Nat, made: Nat, +progress: U32, turn: Nat, gain: U32, +full: U32,
  +parts: +List<Part>, +t: Tick, +me: Nat, near: +List<Way>, w: Work) -> Moved:
  match ready coal sand:
    case True{} 1n+c 2n+s:
      +p = M.rounded((progress + gain : U32))
      heat(U32.is_lt(p, full), c, s, made, p, full, turn, parts, t, me, near, w)
    case _ c s:
      Moved{Smelt{c, s, made, progress, turn}, w}

def dumped(out: Maybe<&2, Sent>, coal: Nat, sand: Nat, made: Nat, progress: U32, turn: Nat, w: Work) -> Moved:
  match out:
    case Some{Sent{k, item, v}}:
      Moved{Smelt{coal, sand, made, progress, k}, v}
    case None{}:
      Moved{Smelt{coal, sand, 1n+made, progress, turn}, w}

# Every 5 ticks one silicon from the buffer is offered.
def dump(fire: Bool, +parts: +List<Part>, +t: Tick, +me: Nat, near: +List<Way>, r: Moved) -> Moved:
  match fire:
    case False{}:
      r
    case True{}:
      match r:
        case Moved{Smelt{coal, sand, 1n+made, progress, +turn}, +w}:
          dumped(unload(parts, t, me, near, turn, silicon_only(), w), coal, sand, made, progress, turn, w)
        case Moved{c, w}:
          Moved{c, w}

def fire_of(t: Tick) -> Bool:
  match t:
    case Tick{fire, beat, tock, warm}:
      fire

def beat_of(t: Tick) -> Bool:
  match t:
    case Tick{fire, beat, tock, warm}:
      beat

def warm_of(t: Tick) -> Bool:
  match t:
    case Tick{fire, beat, tock, warm}:
      warm

# ---- Routers and distributors: RouterBuild.updateTile ----

def cycle(item: M.Item, sand: Nat, coal: Nat, silicon: Nat) -> Nat:
  match item:
    case M.Sand{}:
      sand
    case M.Coal{}:
      coal
    case M.Silicon{}:
      silicon

def emptied(item: M.Item, k: Nat, sand: Nat, coal: Nat, silicon: Nat) -> Cell:
  match item:
    case M.Sand{}:
      Held{None{}, 0n, False{}, 0n, k, coal, silicon}
    case M.Coal{}:
      Held{None{}, 0n, False{}, 0n, sand, k, silicon}
    case M.Silicon{}:
      Held{None{}, 0n, False{}, 0n, sand, coal, k}

# Routers, distributors, sorters and gates get an item only after 8 ticks.
def slow(p: Maybe<&2, Part>) -> Bool:
  match p:
    case Some{Hub{near}}:
      True{}
    case Some{Gate{kind, item, near}}:
      True{}
    case o:
      False{}

def hub_send(go: Bool, +parts: +List<Part>, +t: Tick, +me: Nat, +item: M.Item, from: Nat, gate: Bool, age: Nat,
  sand: Nat, coal: Nat, silicon: Nat, k: Nat, +to: Nat, dir: Game.Rot, +w: Work) -> Moved:
  match go:
    case True{}:
      Moved{emptied(item, 1n+k, sand, coal, silicon), hand(3n, parts, t, Some{to}, List.get(&2, Part, parts, to),
        List.get(&2, Cell, cells_of(w), to), dir, plain(me), item, w)}
    case False{}:
      Moved{Held{Some{item}, from, gate, age, sand, coal, silicon}, w}

def hub_go(got: Maybe<&2, Found>, +parts: +List<Part>, +t: Tick, me: Nat, item: M.Item, from: Nat, gate: Bool,
  +age: Nat, sand: Nat, coal: Nat, silicon: Nat, w: Work) -> Moved:
  match got:
    case None{}:
      Moved{Held{Some{item}, from, gate, age, sand, coal, silicon}, w}
    case Some{Found{k, +to, dir, it}}:
      hub_send(Nat.is_le(8n, age) || Bool.not(slow(List.get(&2, Part, parts, to))), parts, t, me, item, from,
        gate, age, sand, coal, silicon, k, to, dir, w)

# The giver is left out if it is an overflow gate.
def skip_if(gate: Bool, from: Nat) -> Maybe<&2, Nat>:
  match gate:
    case True{}:
      Some{from}
    case False{}:
      None{}

def hub(held: Maybe<&2, M.Item>, +from: Nat, +gate: Bool, age: Nat, +sand: Nat, +coal: Nat, +silicon: Nat,
  +parts: +List<Part>, +t: Tick, +me: Nat, near: +List<Way>, +w: Work) -> Moved:
  match held:
    case None{}:
      Moved{Held{None{}, from, gate, age, sand, coal, silicon}, w}
    case Some{+i}:
      hub_go(scan(near, cycle(i, sand, coal, silicon), parts, cells_of(w), plain(me), only(i, skip_if(gate, from))),
        parts, t, me, i, from, gate, Nat.min(8n, 1n+age), sand, coal, silicon, w)

# ---- Junctions: JunctionBuild.updateTile ----

type Passed is Data:
  Passed{rest: +List<Parcel>, work: Work}

def ripe_give(ripe: Bool, +parts: +List<Part>, +t: Tick, to: Maybe<&2, Nat>, dir: Game.Rot, f: From, item: M.Item,
  w: Work) -> Maybe<&2, Work>:
  match ripe:
    case True{}:
      give(parts, t, to, dir, f, item, w)
    case False{}:
      None{}

def lane_go(got: Maybe<&2, Work>, item: M.Item, age: Nat, rest: +List<Parcel>, w: Work) -> Passed:
  match got:
    case Some{v}:
      Passed{rest, v}
    case None{}:
      Passed{Parcel{item, age} <> rest, w}

# The front item of a lane leaves once it has waited `wait` ticks and is accepted.
def lane(q: +List<Parcel>, wait: Nat, +parts: +List<Part>, +t: Tick, to: Maybe<&2, Nat>, dir: Game.Rot, f: From,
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

def cross_s(ps: Passed, e: +List<Parcel>, n: +List<Parcel>, w: +List<Parcel>, +t: Tick) -> Moved:
  match ps:
    case Passed{s, v}:
      Moved{Lanes{tock_of(t), older(e, 26n), older(n, 26n), older(w, 26n), older(s, 26n)}, v}

def cross_w(pw: Passed, e: +List<Parcel>, n: +List<Parcel>, s: +List<Parcel>, +parts: +List<Part>, +t: Tick,
  +me: Nat, near: Four) -> Moved:
  match pw:
    case Passed{w, v}:
      cross_s(lane(s, 26n, parts, t, pick4(near, Game.South{}), Game.South{}, plain(me), v), e, n, w, t)

def cross_n(pn: Passed, e: +List<Parcel>, w: +List<Parcel>, s: +List<Parcel>, +parts: +List<Part>, +t: Tick,
  +me: Nat, +near: Four) -> Moved:
  match pn:
    case Passed{n, v}:
      cross_w(lane(w, 26n, parts, t, pick4(near, Game.West{}), Game.West{}, plain(me), v), e, n, s, parts, t, me,
        near)

def cross_e(pe: Passed, n: +List<Parcel>, w: +List<Parcel>, s: +List<Parcel>, +parts: +List<Part>, +t: Tick,
  +me: Nat, +near: Four) -> Moved:
  match pe:
    case Passed{e, v}:
      cross_n(lane(n, 26n, parts, t, pick4(near, Game.North{}), Game.North{}, plain(me), v), e, w, s, parts, t, me,
        near)

def cross(e: +List<Parcel>, n: +List<Parcel>, w: +List<Parcel>, s: +List<Parcel>, +parts: +List<Part>, +t: Tick,
  +me: Nat, +near: Four, v: Work) -> Moved:
  cross_e(lane(e, 26n, parts, t, pick4(near, Game.East{}), Game.East{}, plain(me), v), n, w, s, parts, t, me, near)

# ---- Bridges and phase conveyors: ItemBridge, BufferedItemBridge ----

# ItemModule.take: the next item held, in id order from the last one taken.
type Taken is Data:
  Taken{item: Maybe<&2, M.Item>, sand: Nat, coal: Nat, silicon: Nat, take: M.Item}

def take_sand(sand: Nat, coal: Nat, silicon: Nat) -> Taken:
  match sand coal silicon:
    case 1n+p c s:
      Taken{Some{M.Sand{}}, p, c, s, M.Coal{}}
    case 0n 1n+p s:
      Taken{Some{M.Coal{}}, 0n, p, s, M.Silicon{}}
    case 0n 0n 1n+p:
      Taken{Some{M.Silicon{}}, 0n, 0n, p, M.Sand{}}
    case 0n 0n 0n:
      Taken{None{}, 0n, 0n, 0n, M.Sand{}}

def take_coal(coal: Nat, silicon: Nat, sand: Nat) -> Taken:
  match coal silicon sand:
    case 1n+p s a:
      Taken{Some{M.Coal{}}, a, p, s, M.Silicon{}}
    case 0n 1n+p a:
      Taken{Some{M.Silicon{}}, a, 0n, p, M.Sand{}}
    case 0n 0n 1n+p:
      Taken{Some{M.Sand{}}, p, 0n, 0n, M.Coal{}}
    case 0n 0n 0n:
      Taken{None{}, 0n, 0n, 0n, M.Coal{}}

def take_silicon(silicon: Nat, sand: Nat, coal: Nat) -> Taken:
  match silicon sand coal:
    case 1n+p a c:
      Taken{Some{M.Silicon{}}, a, c, p, M.Sand{}}
    case 0n 1n+p c:
      Taken{Some{M.Sand{}}, p, c, 0n, M.Coal{}}
    case 0n 0n 1n+p:
      Taken{Some{M.Coal{}}, 0n, p, 0n, M.Silicon{}}
    case 0n 0n 0n:
      Taken{None{}, 0n, 0n, 0n, M.Silicon{}}

def take3(take: M.Item, sand: Nat, coal: Nat, silicon: Nat) -> Taken:
  match take:
    case M.Sand{}:
      take_sand(sand, coal, silicon)
    case M.Coal{}:
      take_coal(coal, silicon, sand)
    case M.Silicon{}:
      take_silicon(silicon, sand, coal)

def room_take(room: Bool, take: M.Item, sand: Nat, coal: Nat, silicon: Nat) -> Taken:
  match room:
    case True{}:
      take3(take, sand, coal, silicon)
    case False{}:
      Taken{None{}, sand, coal, silicon, take}

def pushed(item: Maybe<&2, M.Item>, buffer: +List<Parcel>) -> +List<Parcel>:
  match item:
    case Some{i}:
      add(buffer, i, 0n)
    case None{}:
      buffer

def linked(me: Nat) -> From:
  From{me, False{}, False{}, False{}, False{}, True{}}

def bridge_out(beat: Bool, q: +List<Parcel>, +parts: +List<Part>, +t: Tick, me: Nat, to: Nat, dir: Game.Rot,
  w: Work) -> Passed:
  match beat:
    case True{}:
      lane(q, 74n, parts, t, Some{to}, dir, linked(me), w)
    case False{}:
      Passed{q, w}

def bridge_done(ps: Passed, sand: Nat, coal: Nat, silicon: Nat, take: M.Item, turn: Nat) -> Moved:
  match ps:
    case Passed{rest, v}:
      Moved{Stock{sand, coal, silicon, take, turn, rest, 0n, False{}}, v}

# One item a tick goes onto the link (at most 14 there); 74 ticks later it can
# leave, on every fourth tick.
def bridge(tk: Taken, buffer: +List<Parcel>, turn: Nat, +parts: +List<Part>, +t: Tick, me: Nat, to: Nat,
  dir: Game.Rot, w: Work) -> Moved:
  match tk:
    case Taken{item, sand, coal, silicon, take}:
      bridge_done(bridge_out(beat_of(t), pushed(item, buffer), parts, t, me, to, dir, w), sand, coal, silicon, take,
        turn)

def phase_back(got: Maybe<&2, Work>, i: M.Item, sand: Nat, coal: Nat, silicon: Nat, take: M.Item, turn: Nat,
  count: Nat, w: Work) -> Moved:
  match got:
    case Some{v}:
      Moved{Stock{sand, coal, silicon, take, turn, Nil{}, count, True{}}, v}
    case None{}:
      Moved{stock_add(i, sand, coal, silicon, take, turn, Nil{}, count, True{}), w}

def phase_sent(tk: Taken, count: Nat, turn: Nat, +parts: +List<Part>, +t: Tick, me: Nat, to: Nat, dir: Game.Rot,
  +w: Work) -> Moved:
  match tk:
    case Taken{item, sand, coal, silicon, take}:
      match item:
        case None{}:
          Moved{Stock{sand, coal, silicon, take, turn, Nil{}, count, True{}}, w}
        case Some{+i}:
          phase_back(give(parts, t, Some{to}, dir, linked(me), i, w), i, sand, coal, silicon, take, turn, count, w)

# A powered phase conveyor sends one item every second tick.
def phase_go(now: Bool, +count: Nat, take: M.Item, sand: Nat, coal: Nat, silicon: Nat, turn: Nat,
  +parts: +List<Part>, +t: Tick, me: Nat, to: Nat, dir: Game.Rot, w: Work) -> Moved:
  match now:
    case False{}:
      Moved{Stock{sand, coal, silicon, take, turn, Nil{}, count, True{}}, w}
    case True{}:
      phase_sent(take3(take, sand, coal, silicon), Nat.sub(count, 2n), turn, parts, t, me, to, dir, w)

def stock_less(item: M.Item, sand: Nat, coal: Nat, silicon: Nat, take: M.Item, turn: Nat, buffer: +List<Parcel>,
  count: Nat) -> Cell:
  match item:
    case M.Sand{}:
      Stock{Nat.sub(sand, 1n), coal, silicon, take, turn, buffer, count, False{}}
    case M.Coal{}:
      Stock{sand, Nat.sub(coal, 1n), silicon, take, turn, buffer, count, False{}}
    case M.Silicon{}:
      Stock{sand, coal, Nat.sub(silicon, 1n), take, turn, buffer, count, False{}}

def out_go(s: Maybe<&2, Sent>, sand: Nat, coal: Nat, silicon: Nat, take: M.Item, turn: Nat, buffer: +List<Parcel>,
  count: Nat, w: Work) -> Moved:
  match s:
    case None{}:
      Moved{Stock{sand, coal, silicon, take, turn, buffer, count, False{}}, w}
    case Some{Sent{k, item, v}}:
      Moved{stock_less(item, sand, coal, silicon, take, k, buffer, count), v}

def has(n: Nat) -> Bool:
  Nat.is_lt(0n, n)

# An end without a link hands one item a tick to a neighbour, not on a side
# where a link comes in.
def hand_out(+sand: Nat, +coal: Nat, +silicon: Nat, take: M.Item, +turn: Nat, buffer: +List<Parcel>, count: Nat,
  +parts: +List<Part>, +t: Tick, +me: Nat, open: Sides, near: +List<Way>, +w: Work) -> Moved:
  out_go(emit(scan(near, turn, parts, cells_of(w), plain(me), Offer{has(sand), has(coal), has(silicon), open, None{}}),
    parts, t, plain(me), w), sand, coal, silicon, take, turn, buffer, count, w)

def span(to: Maybe<&2, Way>, phase: Bool, +powered: Bool, open: Sides, near: +List<Way>, sand: Nat, coal: Nat,
  silicon: Nat, take: M.Item, turn: Nat, +buffer: +List<Parcel>, +count: Nat, +had: Bool, +parts: +List<Part>,
  +t: Tick, +me: Nat, w: Work) -> Moved:
  match to:
    case None{}:
      hand_out(sand, coal, silicon, take, turn, buffer, count, parts, t, me, open, near, w)
    case Some{Way{k, d}}:
      match phase:
        case False{}:
          bridge(room_take(Nat.is_lt(qlen(buffer), 14n), take, sand, coal, silicon), older(buffer, 74n), turn, parts,
            t, me, k, d, w)
        case True{}:
          phase_go(Nat.is_le(2n, Nat.add(count, M.ones(warm_of(t) && (powered && had)))),
            Nat.add(count, M.ones(warm_of(t) && (powered && had))), take, sand, coal, silicon, turn, parts, t, me, k,
            d, w)

# ---- One update ----

# ---- Unloaders: UnloaderBuild.updateTile ----

# A neighbour during one step: how full it is of the item (in thirtieths of
# its capacity), whether it can give one, and whether it takes one.
type Stat is Data:
  Stat{to: Nat, dir: Game.Rot, used: Nat, load: Nat, gives: Bool, takes: Bool}

type Chosen is Data:
  Chosen{item: M.Item, stats: +List<Stat>}

def pick3(item: M.Item, sand: Nat, coal: Nat, silicon: Nat) -> Nat:
  match item:
    case M.Sand{}:
      sand
    case M.Coal{}:
      coal
    case M.Silicon{}:
      silicon

# canUnload and items.has: of the blocks here only smelters can be unloaded.
def gives(c: Maybe<&2, Cell>, item: M.Item) -> Bool:
  match c:
    case Some{Smelt{coal, sand, made, progress, turn}}:
      Bool.not(Nat.is_eq(pick3(item, sand, coal, made), 0n))
    case o:
      False{}

def count_if(yes: Bool, n: Nat) -> Nat:
  match yes:
    case True{}:
      n
    case False{}:
      0n

def tray_count(last: Maybe<&2, M.Item>, count: Nat, item: M.Item) -> Nat:
  count_if(is_item(last, item), count)

# The same with the block: a plastanium conveyor that does not load can be unloaded too.
def gives_at(p: Maybe<&2, Part>, c: Maybe<&2, Cell>, +item: M.Item) -> Bool:
  match p:
    case Some{Stack{dock, front, near}}:
      match c:
        case Some{Tray{last, count, full, cool, warm, turn}}:
          Bool.not(loads(dock)) && Bool.not(Nat.is_eq(tray_count(last, count, item), 0n))
        case o:
          False{}
    case o:
      gives(c, item)

def belt_count(l: M.Load, +item: M.Item) -> Nat:
  match l:
    case M.Empty{}:
      0n
    case M.One{a, p}:
      M.ones(M.same_item(a, item))
    case M.Two{a, p, b, q}:
      Nat.add(M.ones(M.same_item(a, item)), M.ones(M.same_item(b, item)))
    case M.Three{a, p, b, q, c, r}:
      Nat.add(M.ones(M.same_item(a, item)), Nat.add(M.ones(M.same_item(b, item)), M.ones(M.same_item(c, item))))

def held_count(held: Maybe<&2, M.Item>, item: M.Item) -> Nat:
  match held:
    case None{}:
      0n
    case Some{i}:
      M.ones(M.same_item(i, item))

# items.get(item) / itemCapacity, times 30: a belt holds 3, a router 1, a
# smelter or a bridge 10 of each item. Blocks without items count as empty.
def load_of(c: Maybe<&2, Cell>, +item: M.Item) -> Nat:
  match c:
    case Some{Belt{load, low, nap}}:
      Nat.mul(10n, belt_count(load, item))
    case Some{Smelt{coal, sand, made, progress, turn}}:
      Nat.mul(3n, pick3(item, sand, coal, made))
    case Some{Held{held, from, gate, age, sand, coal, silicon}}:
      Nat.mul(30n, held_count(held, item))
    case Some{Stock{sand, coal, silicon, take, turn, buffer, count, had}}:
      Nat.mul(3n, pick3(item, sand, coal, silicon))
    case Some{Tray{last, count, full, cool, warm, turn}}:
      Nat.mul(3n, tray_count(last, count, item))
    case o:
      0n

def stats(ps: +List<Partner>, +parts: +List<Part>, +cells: +List<Cell>, +me: Nat, +item: M.Item) -> +List<Stat>:
  match ps:
    case Nil{}:
      Nil{}
    case Con{Partner{+to, +dir, used}, rest}:
      Stat{to, dir, used, load_of(List.get(&2, Cell, cells, to), item),
        gives_at(List.get(&2, Part, parts, to), List.get(&2, Cell, cells, to), item),
        accepts(3n, parts, cells, Some{to}, List.get(&2, Part, parts, to), List.get(&2, Cell, cells, to), dir,
          plain(me), item)} <> stats(rest, parts, cells, me, item)

# isPossibleItem: one neighbour gives and another takes.
def distinct(ss: +List<Stat>, +giver: Bool, +taker: Bool) -> Bool:
  match ss:
    case Nil{}:
      False{}
    case Con{Stat{to, dir, used, load, +gives, +takes}, rest}:
      ((giver && takes) || (taker && gives)) || distinct(rest, giver || gives, taker || takes)

def chosen(yes: Bool, item: M.Item, ss: +List<Stat>) -> Maybe<&2, Chosen>:
  match yes:
    case True{}:
      Some{Chosen{item, ss}}
    case False{}:
      None{}

def try(+ps: +List<Partner>, +parts: +List<Part>, +cells: +List<Cell>, +me: Nat, +item: M.Item) -> Maybe<&2, Chosen>:
  chosen(distinct(stats(ps, parts, cells, me, item), False{}, False{}), item, stats(ps, parts, cells, me, item))

def or_try(a: Maybe<&2, Chosen>, b: Unit -> Maybe<&2, Chosen>) -> Maybe<&2, Chosen>:
  match a:
    case Some{c}:
      Some{c}
    case None{}:
      b(Unit{})

# The items in the order of their ids: sand, coal, silicon, and round.
def after_item(i: M.Item) -> M.Item:
  match i:
    case M.Sand{}:
      M.Coal{}
    case M.Coal{}:
      M.Silicon{}
    case M.Silicon{}:
      M.Sand{}

# A set unloader moves its item; an unset one the first possible item after
# the one it moved last.
def choose(set: Maybe<&2, M.Item>, +last: M.Item, +ps: +List<Partner>, +parts: +List<Part>, +cells: +List<Cell>,
  +me: Nat) -> Maybe<&2, Chosen>:
  match set:
    case Some{+item}:
      try(ps, parts, cells, me, item)
    case None{}:
      or_try(try(ps, parts, cells, me, after_item(last)), u =>
        or_try(try(ps, parts, cells, me, after_item(after_item(last))), v => try(ps, parts, cells, me, last)))

def bump(ss: +List<Stat>) -> +List<Stat>:
  match ss:
    case Nil{}:
      Nil{}
    case Con{Stat{to, dir, used, load, gives, takes}, rest}:
      Stat{to, dir, 1n+used, load, gives, takes} <> bump(rest)

# The sort key but for the counters: those that can only give last, those
# that can only take first, then the emptier first.
def key(load: Nat, +gives: Bool, +takes: Bool) -> Nat:
  Nat.add(Nat.mul(62n, M.ones(gives && Bool.not(takes))), Nat.add(Nat.mul(31n, M.ones(gives || Bool.not(takes))), load))

# Whether a sorts before b: by the key, then the one unused for longer.
def before(a: Stat, b: Stat) -> Bool:
  match a:
    case Stat{at, ad, au, al, +ag, +ak}:
      match b:
        case Stat{bt, bd, bu, bl, +bg, +bk}:
          +x = key(al, ag, ak)
          +y = key(bl, bg, bk)
          Nat.is_lt(x, y) || (Nat.is_eq(x, y) && Nat.is_lt(bu, au))

def ins(yes: Bool, x: Stat, e: Stat, rest: +List<Stat>, more: Unit -> +List<Stat>) -> +List<Stat>:
  match yes:
    case True{}:
      x <> e <> rest
    case False{}:
      e <> more(Unit{})

# After everything that does not sort after it: the sort is stable.
def insert(+x: Stat, sorted: +List<Stat>) -> +List<Stat>:
  match sorted:
    case Nil{}:
      [x]
    case Con{+e, +rest}:
      ins(before(x, e), x, e, rest, u => insert(x, rest))

def sort(ss: +List<Stat>, acc: +List<Stat>) -> +List<Stat>:
  match ss:
    case Nil{}:
      acc
    case Con{+s, rest}:
      sort(rest, insert(s, acc))

def takes_of(s: Stat) -> Bool:
  match s:
    case Stat{to, dir, used, load, gives, takes}:
      takes

def gives_of(s: Stat) -> Bool:
  match s:
    case Stat{to, dir, used, load, gives, takes}:
      gives

def first_if(yes: Bool, s: Stat, rest: Unit -> Maybe<&2, Stat>) -> Maybe<&2, Stat>:
  match yes:
    case True{}:
      Some{s}
    case False{}:
      rest(Unit{})

def first_taker(ss: +List<Stat>) -> Maybe<&2, Stat>:
  match ss:
    case Nil{}:
      None{}
    case Con{+s, rest}:
      first_if(takes_of(s), s, u => first_taker(rest))

def last_if(later: Maybe<&2, Stat>, yes: Bool, s: Stat) -> Maybe<&2, Stat>:
  match later yes:
    case Some{x} _:
      Some{x}
    case None{} True{}:
      Some{s}
    case None{} False{}:
      None{}

def last_giver(ss: +List<Stat>) -> Maybe<&2, Stat>:
  match ss:
    case Nil{}:
      None{}
    case Con{+s, rest}:
      last_if(last_giver(rest), gives_of(s), s)

def zero_if(yes: Bool, used: Nat) -> Nat:
  match yes:
    case True{}:
      0n
    case False{}:
      used

def is_at(a: Maybe<&2, Nat>, k: Nat) -> Bool:
  match a:
    case None{}:
      False{}
    case Some{x}:
      Nat.is_eq(x, k)

# The neighbours as they are kept, the two that just moved an item unused for 0 steps.
def kept(ss: +List<Stat>, +a: Maybe<&2, Nat>, +b: Maybe<&2, Nat>) -> +List<Partner>:
  match ss:
    case Nil{}:
      Nil{}
    case Con{Stat{+to, dir, used, load, gives, takes}, rest}:
      Partner{to, dir, zero_if(is_at(a, to) || is_at(b, to), used)} <> kept(rest, a, b)

def below(ps: +List<Partner>, +u: Nat) -> Nat:
  match ps:
    case Nil{}:
      0n
    case Con{Partner{to, dir, used}, rest}:
      Nat.add(M.ones(Nat.is_lt(used, u)), below(rest, u))

def ranks.go(ps: +List<Partner>, +all: +List<Partner>) -> +List<Partner>:
  match ps:
    case Nil{}:
      Nil{}
    case Con{Partner{to, dir, used}, rest}:
      Partner{to, dir, below(all, used)} <> ranks.go(rest, all)

# Only the order of the counters matters, so each is kept as the number of
# smaller ones. This keeps the states finite and changes no step.
def ranks(+ps: +List<Partner>) -> +List<Partner>:
  ranks.go(ps, ps)

# removeStack(item, 1)
def less_one(c: Maybe<&2, Cell>, item: M.Item) -> Maybe<&2, Cell>:
  match c:
    case Some{Smelt{coal, sand, made, progress, turn}}:
      match item:
        case M.Coal{}:
          Some{Smelt{Nat.sub(coal, 1n), sand, made, progress, turn}}
        case M.Sand{}:
          Some{Smelt{coal, Nat.sub(sand, 1n), made, progress, turn}}
        case M.Silicon{}:
          Some{Smelt{coal, sand, Nat.sub(made, 1n), progress, turn}}
    case Some{Tray{last, +count, full, cool, warm, turn}}:
      Some{Tray{last, Nat.sub(count, 1n), Nat.is_lt(1n, count), cool, warm, turn}}
    case o:
      None{}

def lifted(got: Maybe<&2, Work>, +from: Nat, to: Nat, +item: M.Item, +sorted: +List<Stat>, +now: U32, +full: U32,
  w: Work) -> Moved:
  match got:
    case None{}:
      Moved{Lift{M.lower(now, full), item, ranks(kept(sorted, None{}, None{}))}, lose(w)}
    case Some{+v}:
      Moved{Lift{(now - full : U32), item, ranks(kept(sorted, Some{from}, Some{to}))},
        stored(less_one(cell_at(cells_of(v), Some{from}), item), False{}, Some{from}, v)}

def moving(yes: Bool, +to: Nat, dir: Game.Rot, from: Nat, +item: M.Item, +sorted: +List<Stat>, +now: U32, +full: U32,
  +parts: +List<Part>, +t: Tick, me: Nat, +w: Work) -> Moved:
  match yes:
    case True{}:
      lifted(give(parts, t, Some{to}, dir, plain(me), item, w), from, to, item, sorted, now, full, w)
    case False{}:
      Moved{Lift{M.lower(now, full), item, ranks(kept(sorted, None{}, None{}))}, w}

# To the first that takes from the last that gives, unless they are equally
# full and the giver also takes.
def move(to: Maybe<&2, Stat>, from: Maybe<&2, Stat>, +item: M.Item, +sorted: +List<Stat>, +now: U32, +full: U32,
  +parts: +List<Part>, +t: Tick, me: Nat, w: Work) -> Moved:
  match to from:
    case Some{Stat{tk, td, tu, tl, tg, tt}} Some{Stat{fk, fd, fu, fl, fg, ft}}:
      moving(Bool.not(Nat.is_eq(fl, tl)) || Bool.not(ft), tk, td, fk, item, sorted, now, full, parts, t, me, w)
    case _ _:
      Moved{Lift{M.lower(now, full), item, ranks(kept(sorted, None{}, None{}))}, w}

def sorted_move(+item: M.Item, +sorted: +List<Stat>, now: U32, full: U32, parts: +List<Part>, t: Tick, me: Nat,
  w: Work) -> Moved:
  move(first_taker(sorted), last_giver(sorted), item, sorted, now, full, parts, t, me, w)

def act(c: Maybe<&2, Chosen>, +now: U32, +full: U32, last: M.Item, ps: +List<Partner>, parts: +List<Part>, t: Tick,
  me: Nat, w: Work) -> Moved:
  match c:
    case None{}:
      Moved{Lift{M.lower(now, full), last, ps}, w}
    case Some{Chosen{item, ss}}:
      sorted_move(item, sort(bump(ss), Nil{}), now, full, parts, t, me, w)

# With fewer than two neighbours nothing happens. A step is due each time
# the timer reaches the full count.
def lifting(few: Bool, wait: Bool, set: Maybe<&2, M.Item>, timer: U32, +now: U32, full: U32, +last: M.Item,
  +ps: +List<Partner>, +parts: +List<Part>, t: Tick, +me: Nat, +w: Work) -> Moved:
  match few wait:
    case True{} _:
      Moved{Lift{timer, last, ps}, w}
    case False{} True{}:
      Moved{Lift{now, last, ps}, w}
    case False{} False{}:
      act(choose(set, last, ps, parts, cells_of(w), me), now, full, last, ps, parts, t, me, w)

def lifter(set: Maybe<&2, M.Item>, unit: U32, +full: U32, +timer: U32, last: M.Item, +ps: +List<Partner>,
  parts: +List<Part>, t: Tick, me: Nat, w: Work) -> Moved:
  +now = (timer + unit : U32)
  lifting(Nat.is_lt(List.length(&2, Partner, ps), 2n), U32.is_lt(now, full), set, timer, now, full, last, ps, parts,
    t, me, w)

# ---- Plastanium conveyors: StackConveyorBuild.updateTile ----

def tray_offer(last: Maybe<&2, M.Item>) -> Offer:
  match last:
    case None{}:
      Offer{False{}, False{}, False{}, all_sides(), None{}}
    case Some{i}:
      only(i, None{})

def tray_done(done: Bool, k: Nat, v: Work, more: Nat -> Work -> Moved) -> Moved:
  match done:
    case True{}:
      Moved{Tray{None{}, 0n, False{}, 0n, 0n, k}, v}
    case False{}:
      more(k, v)

def poured(out: Maybe<&2, Sent>, last: Maybe<&2, M.Item>, +count: Nat, turn: Nat, w: Work,
  more: Nat -> Work -> Moved) -> Moved:
  match out:
    case None{}:
      Moved{Tray{last, count, True{}, 0n, 0n, turn}, w}
    case Some{Sent{k, item, v}}:
      tray_done(Nat.is_eq(count, 1n), k, v, more)

# An unloading one hands out item after item, as dump() does, until a round finds no taker.
def pour_out(fuel: Nat, +last: Maybe<&2, M.Item>, +count: Nat, +turn: Nat, +parts: +List<Part>, +t: Tick, +i: Nat,
  +near: +List<Way>, +w: Work) -> Moved:
  match fuel:
    case 0n:
      Moved{Tray{last, count, True{}, 0n, 0n, turn}, w}
    case 1n++p:
      poured(unload(parts, t, i, near, turn, tray_offer(last), w), last, count, turn, w,
        k => v => pour_out(p, last, Nat.sub(count, 1n), k, parts, t, i, near, v))

# The whole stack moves to the next plastanium conveyor if that holds none.
def pass_to(front: Maybe<&2, Nat>, part: Maybe<&2, Part>, cell: Maybe<&2, Cell>, +last: Maybe<&2, M.Item>,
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

def pass_on(go: Bool, +front: Maybe<&2, Nat>, last: Maybe<&2, M.Item>, count: Nat, warm: Nat, turn: Nat,
  +parts: +List<Part>, +w: Work) -> Moved:
  match go:
    case False{}:
      Moved{Tray{last, count, True{}, 0n, warm, turn}, w}
    case True{}:
      pass_to(front, part_at(parts, front), cell_at(cells_of(w), front), last, count, warm, turn, w)

def hauling(go: Bool, dock: Dock, front: Maybe<&2, Nat>, near: +List<Way>, last: Maybe<&2, M.Item>, +count: Nat,
  full: Bool, cool: Nat, warm: Nat, turn: Nat, parts: +List<Part>, t: Tick, i: Nat, w: Work) -> Moved:
  match go:
    case False{}:
      Moved{Tray{last, count, full, cool, warm, turn}, w}
    case True{}:
      match dock:
        case Unloads{}:
          pour_out(count, last, count, turn, parts, t, i, near, w)
        case Loads{}:
          pass_on(Nat.is_lt(9n, count), front, last, count, warm, turn, parts, w)
        case Hauls{}:
          pass_on(True{}, front, last, count, warm, turn, parts, w)

# cool and warm are already one update further.
def haul(dock: Dock, front: Maybe<&2, Nat>, near: +List<Way>, last: Maybe<&2, M.Item>, count: Nat, +full: Bool,
  +cool: Nat, warm: Nat, turn: Nat, parts: +List<Part>, t: Tick, i: Nat, w: Work) -> Moved:
  hauling(full && Nat.is_eq(cool, 0n), dock, front, near, last, count, full, cool, warm, turn, parts, t, i, w)

def update(part: Maybe<&2, Part>, c: Cell, +parts: +List<Part>, +t: Tick, +i: Nat, +w: Work) -> Moved:
  match part:
    case Some{Track{speed, armored, rot, +front, aligned}}:
      match c:
        case Belt{load, low, nap}:
          roll(load, nap, speed, limit(aligned, front, cells_of(w)), parts, t, Lane{i, front, rot}, w)
        case o:
          Moved{o, w}
    case Some{Oven{powered, gain, full, +near}}:
      match c:
        case Smelt{coal, sand, +made, progress, turn}:
          dump(fire_of(t), parts, t, i, near, cook(powered && (warm_of(t) && Nat.is_lt(made, 10n)), coal, sand, made,
            progress, turn, gain, full, parts, t, i, near, w))
        case o:
          Moved{o, w}
    case Some{Hub{near}}:
      match c:
        case Held{held, from, gate, age, sand, coal, silicon}:
          hub(held, from, gate, age, sand, coal, silicon, parts, t, i, near, w)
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
        case Stock{sand, coal, silicon, take, turn, buffer, count, had}:
          span(to, phase, powered, open, near, sand, coal, silicon, take, turn, buffer, count, had, parts, t, i, w)
        case o:
          Moved{o, w}
    case Some{Lifter{set, unit, full}}:
      match c:
        case Lift{timer, last, ps}:
          lifter(set, unit, full, timer, last, ps, parts, t, i, w)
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

def visit(cell: Maybe<&2, Cell>, part: Maybe<&2, Part>, +parts: +List<Part>, +t: Tick, +i: Nat, w: Work) -> Work:
  match cell:
    case None{}:
      match w:
        case Work{cells, done, todo, sold, wrong, lost}:
          Work{cells, i <> done, todo, sold, wrong, True{}}
    case Some{c}:
      settle(i, update(part, c, parts, t, i, w))

def run(fuel: Nat, +parts: +List<Part>, +t: Tick, w: Work) -> Work:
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
  Feed{entry: Maybe<&2, Nat>, dir: Game.Rot, back: Nat, item: M.Item, rate: Rate.Rate}

type Plant is Data:
  Plant{parts: +List<Part>, feeds: +List<Feed>}

# warm: a tick has passed, so power is on. clock counts to 20.
type State is Data:
  State{cells: +List<Cell>, order: +List<Nat>, levels: +List<Nat>, clock: Nat, warm: Bool, fault: Bool}

type After is Data:
  After{state: State, report: M.Report}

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

def supply(back: Nat) -> From:
  From{back, True{}, False{}, False{}, False{}, False{}}

def fill.go(n: Nat, +parts: +List<Part>, +t: Tick, +entry: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +unit: Nat,
  +item: M.Item, f: Fill) -> Fill:
  match n:
    case 0n:
      f
    case 1n+p:
      match f:
        case Fill{+level, count, +w}:
          fill.go(p, parts, t, entry, dir, back, unit, item,
            fed(ripe_give(Nat.is_le(unit, level), parts, t, entry, dir, supply(back), item, w), level, unit, count, w))

def capped(unit: Nat, f: Fill) -> Fill:
  match f:
    case Fill{level, count, w}:
      Fill{Nat.min(level, Nat.mul(5n, unit)), count, w}

# At most five items wait, so six rounds are as good as the trial's while loop
# for a feed of at most one item a tick.
def fill(f: Feed, +parts: +List<Part>, +t: Tick, level: Nat, w: Work) -> Fill:
  match f:
    case Feed{entry, dir, back, item, +rate}:
      capped(Rate.den(rate), fill.go(6n, parts, t, entry, dir, back, Rate.den(rate), item,
        Fill{Nat.add(Rate.num(rate), level), 0n, w}))

# The feeds so far: their new backlogs, the coal and sand they placed, the work.
type Pour is Data:
  Pour{levels: +List<Nat>, coal: Nat, sand: Nat, work: Work}

def absorb(f: Fill, acc: Pour, item: M.Item) -> Pour:
  match f:
    case Fill{level, count, w}:
      match acc:
        case Pour{levels, coal, sand, old}:
          match item:
            case M.Coal{}:
              Pour{List.append(&2, Nat, levels, [level]), P.plus(count, coal), sand, w}
            case M.Sand{}:
              Pour{List.append(&2, Nat, levels, [level]), coal, P.plus(count, sand), w}
            case M.Silicon{}:
              Pour{List.append(&2, Nat, levels, [level]), coal, sand, w}

def work_of(p: Pour) -> Work:
  match p:
    case Pour{levels, coal, sand, w}:
      w

def item_of(f: Feed) -> M.Item:
  match f:
    case Feed{entry, dir, back, item, rate}:
      item

# Each feed in turn.
def pour(feeds: +List<Feed>, +parts: +List<Part>, +t: Tick, +levels: +List<Nat>, +acc: Pour) -> Pour:
  match feeds:
    case Nil{}:
      acc
    case Con{+f, rest}:
      pour(rest, parts, t, P.tail0(levels),
        absorb(fill(f, parts, t, P.head0(levels), work_of(acc)), acc, item_of(f)))

def load_pure(l: M.Load, +item: M.Item) -> Bool:
  match l:
    case M.Empty{}:
      True{}
    case M.One{a, p}:
      M.same_item(a, item)
    case M.Two{a, p, b, q}:
      M.same_item(a, item) && M.same_item(b, item)
    case M.Three{a, p, b, q, c, r}:
      M.same_item(a, item) && (M.same_item(b, item) && M.same_item(c, item))

def all_are(q: +List<Parcel>, +item: M.Item) -> Bool:
  match q:
    case Nil{}:
      True{}
    case Con{Parcel{i, age}, rest}:
      M.same_item(i, item) && all_are(rest, item)

def none_but(item: M.Item, sand: Nat, coal: Nat, silicon: Nat) -> Bool:
  match item:
    case M.Sand{}:
      Nat.is_eq(coal, 0n) && Nat.is_eq(silicon, 0n)
    case M.Coal{}:
      Nat.is_eq(sand, 0n) && Nat.is_eq(silicon, 0n)
    case M.Silicon{}:
      Nat.is_eq(sand, 0n) && Nat.is_eq(coal, 0n)

def held_pure(held: Maybe<&2, M.Item>, item: M.Item) -> Bool:
  match held:
    case None{}:
      True{}
    case Some{i}:
      M.same_item(i, item)

# The block a feed hands to holds nothing but the feed's item.
def pure(c: Maybe<&2, Cell>, +item: M.Item) -> Bool:
  match c:
    case Some{Belt{load, low, nap}}:
      load_pure(load, item)
    case Some{Held{held, from, gate, age, sand, coal, silicon}}:
      held_pure(held, item)
    case Some{Lanes{seen, e, n, w, s}}:
      all_are(e, item) && (all_are(n, item) && (all_are(w, item) && all_are(s, item)))
    case Some{Stock{sand, coal, silicon, take, turn, buffer, count, had}}:
      none_but(item, sand, coal, silicon) && all_are(buffer, item)
    case o:
      True{}

def pure_all(feeds: +List<Feed>, +cells: +List<Cell>) -> Bool:
  match feeds:
    case Nil{}:
      True{}
    case Con{Feed{entry, dir, back, item, rate}, rest}:
      pure(cell_at(cells, entry), item) && pure_all(rest, cells)

def finish(+fault: Bool, cells: +List<Cell>, order: +List<Nat>, levels: +List<Nat>, clock: Nat, sold: Nat,
  coal_in: Nat, sand_in: Nat) -> After:
  After{State{cells, order, levels, clock, True{}, fault}, M.Report{M.deliver(fault, sold), coal_in, sand_in}}

# A fault: the update loop failed (never, see REPORT), something other than
# silicon left, or another item reached a block that a feed hands to.
def close(feeds: +List<Feed>, p: Pour, clock: Nat, fault: Bool) -> After:
  match p:
    case Pour{levels, coal, sand, w}:
      match w:
        case Work{+cells, done, todo, sold, wrong, lost}:
          finish(fault || (lost || (wrong || Bool.not(pure_all(feeds, cells)))),
            cells, List.reverse.go(&2, Nat, done, todo), levels, clock, sold, coal, sand)

def ran(+parts: +List<Part>, +t: Tick, p: Pour) -> Pour:
  match p:
    case Pour{levels, coal, sand, w}:
      Pour{levels, coal, sand, run(Nat.mul(4n, List.length(&2, Part, parts)), parts, t, w)}

def later(clock: Nat) -> Nat:
  match clock:
    case 19n+c:
      0n
    case c:
      1n+c

def rem5(n: Nat) -> Nat:
  match n:
    case 5n+p:
      rem5(p)
    case c:
      c

def rem4(n: Nat) -> Nat:
  match n:
    case 4n+p:
      rem4(p)
    case c:
      c

def rem2(n: Nat) -> Nat:
  match n:
    case 2n+p:
      rem2(p)
    case c:
      c

# The smelters' timer fires when the tick number divides by 5, the bridges' by 4.
def tick_of(+now: Nat, warm: Bool) -> Tick:
  Tick{Nat.is_eq(rem5(now), 0n), Nat.is_eq(rem4(now), 0n), Nat.is_eq(rem2(now), 0n), warm}

def tick(+m: Plant, s: State) -> After:
  match m:
    case Plant{+parts, +feeds}:
      match s:
        case State{cells, order, +levels, clock, warm, fault}:
          +now = later(clock)
          +t = tick_of(now, warm)
          close(feeds, ran(parts, t, pour(feeds, parts, t, levels,
            Pour{Nil{}, 0n, 0n, Work{cells, Nil{}, order, 0n, False{}, False{}}})), now, fault)

# ---- The design and what stands outside it ----

# The grid connects to the nodes at the positions in grid.
type Design is Data:
  Design{layout: Layout, inlets: +List<P.Inlet>, outlets: +List<P.Outlet>, grid: +List<Game.Link>}

type Row is Data:
  Row{xs: +List<Nat>}

# What the game leaves open (rule P12). orders: per building of the site, a
# code for the order of its neighbours (each number picks one of those left;
# none: placement order). used: per building, the starting counters of an
# unloader's neighbours.
type Luck is Data:
  Luck{orders: +List<Row>, used: +List<Row>}

type Job is Data:
  Job{design: Design, timing: M.Timing, luck: Luck}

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
    case o:
      False{}

def uses_power(b: Block) -> Bool:
  match b:
    case Smelter{}:
      True{}
    case Phase{}:
      True{}
    case Driver{}:
      True{}
    case o:
      False{}

# Sorters and gates never update; nor do nodes.
def updates(b: Block) -> Bool:
  match b:
    case Node{}:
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

# Coordinates in the site are 4 more than the layout's, so that what stands
# outside the print has room.
def shift_link(k: Game.Link) -> Game.Link:
  match k:
    case Game.Link{x, y}:
      Game.Link{4n+x, 4n+y}

def shift_links(ks: +List<Game.Link>) -> +List<Game.Link>:
  match ks:
    case Nil{}:
      Nil{}
    case Con{k, rest}:
      shift_link(k) <> shift_links(rest)

def shift_to(to: Maybe<&2, Game.Link>) -> Maybe<&2, Game.Link>:
  match to:
    case None{}:
      None{}
    case Some{k}:
      Some{shift_link(k)}

def shift(ts: +List<Tile>) -> +List<Tile>:
  match ts:
    case Nil{}:
      Nil{}
    case Con{Tile{b, x, y, rot, item, to, links}, rest}:
      Tile{b, 4n+x, 4n+y, rot, item, shift_to(to), shift_links(links)} <> shift(rest)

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

def ahead(x: Nat, y: Nat, d: Game.Rot, n: Nat) -> Game.Link:
  match d:
    case Game.East{}:
      Game.Link{Nat.add(n, x), y}
    case Game.North{}:
      Game.Link{x, Nat.add(n, y)}
    case Game.West{}:
      Game.Link{Nat.sub(x, n), y}
    case Game.South{}:
      Game.Link{x, Nat.sub(y, n)}

def outside(b: Block, at: Game.Link, rot: Game.Rot, to: Maybe<&2, Game.Link>) -> Tile:
  match at:
    case Game.Link{x, y}:
      Tile{b, x, y, rot, None{}, to, Nil{}}

# How an inlet is supplied (the calculator's test, tests/model-banks.mjs):
# a belt that points away from the supply takes it directly; any other block
# from a belt just outside, of its own kind if it is a belt and titanium
# otherwise; a phase conveyor asked for more than 11 items a second from an
# outside phase conveyor two tiles away with power of its own.
type Entry is Data:
  Direct{}
  Pushed{b: Block}
  Beamed{}

def belt_entry(aligned: Bool, b: Block) -> Entry:
  match aligned:
    case True{}:
      Direct{}
    case False{}:
      Pushed{b}

def phase_entry(fast: Bool) -> Entry:
  match fast:
    case True{}:
      Beamed{}
    case False{}:
      Pushed{Titanium{}}

def entry_of(b: Block, aligned: Bool, fast: Bool) -> Entry:
  match b:
    case Conveyor{}:
      belt_entry(aligned, Conveyor{})
    case Titanium{}:
      belt_entry(aligned, Titanium{})
    case Armored{}:
      belt_entry(aligned, Armored{})
    case Phase{}:
      phase_entry(fast)
    case o:
      Pushed{Titanium{}}

# More than 11 items a second.
def fast(r: Rate.Rate) -> Bool:
  match r:
    case Rate.Rate{n, p}:
      Nat.is_lt(Nat.mul(11n, 1n+p), n)

def entry_kind(s: Maybe<&2, Spot>, from: Game.Rot, rate: Rate.Rate) -> Entry:
  match s:
    case None{}:
      Pushed{Titanium{}}
    case Some{Spot{k, Tile{b, x, y, rot, item, to, links}}}:
      entry_of(b, P.same_rot(rot, back(from)), fast(rate))

def spot_index(s: Maybe<&2, Spot>) -> Maybe<&2, Nat>:
  match s:
    case None{}:
      None{}
    case Some{Spot{k, t}}:
      Some{k}

# A feed before its outside belt has a number: the block it hands to, where
# that belt stands, and the direction the items move.
type Lead is Data:
  Lead{item: M.Item, entry: Maybe<&2, Nat>, at: Game.Link, dir: Game.Rot, rate: Rate.Rate}

# What one inlet adds: maybe a block outside, its feed, and whether that
# block has power of its own.
type Led is Data:
  Led{extra: Maybe<&2, Tile>, lead: Lead, own: Bool}

def led(e: Entry, s: Maybe<&2, Spot>, +k: Nat, +x: Nat, +y: Nat, +from: Game.Rot, item: M.Item, rate: Rate.Rate) ->
    Led:
  match e:
    case Direct{}:
      Led{None{}, Lead{item, spot_index(s), ahead(x, y, from, 1n), back(from), rate}, False{}}
    case Pushed{b}:
      Led{Some{outside(b, ahead(x, y, from, 1n), back(from), None{})},
        Lead{item, Some{k}, ahead(x, y, from, 2n), back(from), rate}, False{}}
    case Beamed{}:
      Led{Some{outside(Phase{}, ahead(x, y, from, 2n), back(from), Some{Game.Link{x, y}})},
        Lead{item, Some{k}, ahead(x, y, from, 3n), back(from), rate}, True{}}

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

def cons_if(yes: Bool, k: Nat, ks: +List<Nat>) -> +List<Nat>:
  match yes:
    case True{}:
      k <> ks
    case False{}:
      ks

def join(l: Led, k: Nat, rest: Leads) -> Leads:
  match l:
    case Led{extra, lead, own}:
      match rest:
        case Leads{es, ls, gs}:
          Leads{cons_tile(extra, es), lead <> ls, cons_if(own, k, gs)}

# k: the number the next outside block gets.
def leads(ins: +List<P.Inlet>, +tiles: +List<Tile>, +k: Nat) -> Leads:
  match ins:
    case Nil{}:
      Leads{Nil{}, Nil{}, Nil{}}
    case Con{P.Inlet{+x, +y, +from, item, +rate}, rest}:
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
          Drains{es, outside(Void{}, ahead(x, y, dir, 1n), dir, None{}) <> vs}
    case False{}:
      match rest:
        case Drains{es, vs}:
          Drains{outside(Conveyor{}, ahead(x, y, dir, 1n), dir, None{}) <> es,
            outside(Void{}, ahead(x, y, dir, 2n), dir, None{}) <> vs}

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

def lead_item(l: Lead) -> M.Item:
  match l:
    case Lead{item, entry, at, dir, rate}:
      item

# The leads of one item, or all the others.
def group(ls: +List<Lead>, +item: M.Item, +want: Bool) -> +List<Lead>:
  match ls:
    case Nil{}:
      Nil{}
    case Con{+l, rest}:
      keep(Bool.not(Bool.xor(M.same_item(lead_item(l), item), want)), l, group(rest, item, want))

def first_item(ls: +List<Lead>) -> M.Item:
  match ls:
    case Nil{}:
      M.Coal{}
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

def is_node_spot(s: Maybe<&2, Spot>) -> Maybe<&2, Nat>:
  match s:
    case Some{Spot{k, Tile{Node{}, x, y, rot, item, to, links}}}:
      Some{k}
    case o:
      None{}

def cons_some(k: Maybe<&2, Nat>, ks: +List<Nat>) -> +List<Nat>:
  match k:
    case None{}:
      ks
    case Some{x}:
      x <> ks

def grid_nodes(gs: +List<Game.Link>, +tiles: +List<Tile>) -> +List<Nat>:
  match gs:
    case Nil{}:
      Nil{}
    case Con{Game.Link{x, y}, rest}:
      cons_some(is_node_spot(find(tiles, 0n, 4n+x, 4n+y)), grid_nodes(rest, tiles))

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

def way_if(side: Maybe<&2, Game.Rot>, k: Nat, rest: +List<Way>) -> +List<Way>:
  match side:
    case None{}:
      rest
    case Some{d}:
      Way{k, d} <> rest

# The buildings that touch p, in placement order.
def near(qs: +List<Tile>, +k: Nat, +p: Tile) -> +List<Way>:
  match qs:
    case Nil{}:
      Nil{}
    case Con{q, rest}:
      way_if(touching(p, q), k, near(rest, 1n+k, p))

# The n-th element, or the last.
def nth(ws: +List<Way>, n: Nat) -> Maybe<&2, Way>:
  match ws:
    case Nil{}:
      None{}
    case Con{h, Nil{}}:
      Some{h}
    case Con{h, t}:
      match n:
        case 0n:
          Some{h}
        case 1n+p:
          nth(t, p)

def drop(ws: +List<Way>, n: Nat) -> +List<Way>:
  match ws:
    case Nil{}:
      Nil{}
    case Con{h, Nil{}}:
      Nil{}
    case Con{h, t}:
      match n:
        case 0n:
          t
        case 1n+p:
          h <> drop(t, p)

def cons_way(w: Maybe<&2, Way>, ws: +List<Way>) -> +List<Way>:
  match w:
    case None{}:
      ws
    case Some{x}:
      x <> ws

# Any code gives an order of all the neighbours, and every order has a code.
def permute(codes: +List<Nat>, +ws: +List<Way>) -> +List<Way>:
  match codes:
    case Nil{}:
      ws
    case Con{+c, cs}:
      cons_way(nth(ws, c), permute(cs, drop(ws, c)))

def row_get(r: Maybe<&2, Row>) -> +List<Nat>:
  match r:
    case None{}:
      Nil{}
    case Some{Row{xs}}:
      xs

def row_at(rs: +List<Row>, i: Nat) -> +List<Nat>:
  row_get(List.get(&2, Row, rs, i))

def set4(f: Four, d: Game.Rot, k: Nat) -> Four:
  match f:
    case Four{e, n, w, s}:
      match d:
        case Game.East{}:
          Four{Some{k}, n, w, s}
        case Game.North{}:
          Four{e, Some{k}, w, s}
        case Game.West{}:
          Four{e, n, Some{k}, s}
        case Game.South{}:
          Four{e, n, w, Some{k}}

def four(ws: +List<Way>) -> Four:
  match ws:
    case Nil{}:
      Four{None{}, None{}, None{}, None{}}
    case Con{Way{k, d}, rest}:
      set4(four(rest), d, k)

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

def dist(+a: Nat, +b: Nat) -> Nat:
  Nat.add(Nat.sub(a, b), Nat.sub(b, a))

def points_at(to: Maybe<&2, Game.Link>, x: Nat, y: Nat) -> Bool:
  match to:
    case None{}:
      False{}
    case Some{Game.Link{a, b}}:
      Nat.is_eq(a, x) && Nat.is_eq(b, y)

def rot_or(m: Maybe<&2, Game.Rot>) -> Game.Rot:
  match m:
    case Some{d}:
      d
    case None{}:
      Game.South{}

def link_dir(+x: Nat, +y: Nat, +tx: Nat, +ty: Nat) -> Game.Rot:
  rot_or(M.toward(Nat.is_lt(x, tx), Nat.is_lt(y, ty), Nat.is_lt(tx, x), True{}))

def way_or(yes: Bool, w: Way) -> Maybe<&2, Way>:
  match yes:
    case True{}:
      Some{w}
    case False{}:
      None{}

# The target must be the same kind of bridge, in line, in range, and must not
# link back.
def link_hit(s: Maybe<&2, Spot>, +b: Block, +x: Nat, +y: Nat, +tx: Nat, +ty: Nat) -> Maybe<&2, Way>:
  match s:
    case None{}:
      None{}
    case Some{Spot{k, Tile{qb, qx, qy, qrot, qitem, qto, qlinks}}}:
      way_or(same_span(b, qb) && (Nat.is_eq(qx, tx) && (Nat.is_eq(qy, ty) &&
        ((Nat.is_eq(x, tx) || Nat.is_eq(y, ty)) && (Nat.is_le(dist(x, tx), reach(b)) &&
        (Nat.is_le(dist(y, ty), reach(b)) && Bool.not(points_at(qto, x, y))))))),
        Way{k, link_dir(x, y, tx, ty)})

def link_way(+places: +List<Tile>, t: Tile) -> Maybe<&2, Way>:
  match t:
    case Tile{b, +x, +y, rot, item, to, links}:
      match to:
        case None{}:
          None{}
        case Some{Game.Link{+tx, +ty}}:
          link_hit(find(places, 0n, tx, ty), b, x, y, tx, ty)

def comes(w: Maybe<&2, Way>, i: Nat, d: Game.Rot) -> Bool:
  match w:
    case None{}:
      False{}
    case Some{Way{k, e}}:
      Nat.is_eq(k, i) && P.same_rot(back(e), d)

# Whether some link arrives at building i on its side d.
def any_comes(ps: +List<Tile>, +places: +List<Tile>, +i: Nat, +d: Game.Rot) -> Bool:
  match ps:
    case Nil{}:
      False{}
    case Con{p, rest}:
      comes(link_way(places, p), i, d) || any_comes(rest, places, i, d)

def open_sides(+places: +List<Tile>, +i: Nat) -> Sides:
  Sides{Bool.not(any_comes(places, places, i, Game.East{})), Bool.not(any_comes(places, places, i, Game.North{})),
    Bool.not(any_comes(places, places, i, Game.West{})), Bool.not(any_comes(places, places, i, Game.South{}))}

# ---- Power: PowerNode ----

def has_nat(xs: +List<Nat>, +b: Nat) -> Bool:
  match xs:
    case Nil{}:
      False{}
    case Con{x, rest}:
      Nat.is_eq(x, b) || has_nat(rest, b)

def drop_if(yes: Bool, x: Nat, rest: +List<Nat>) -> +List<Nat>:
  match yes:
    case True{}:
      rest
    case False{}:
      x <> rest

def without(xs: +List<Nat>, +b: Nat) -> +List<Nat>:
  match xs:
    case Nil{}:
      Nil{}
    case Con{+x, rest}:
      drop_if(Nat.is_eq(x, b), x, without(rest, b))

def add_new(has: Bool, xs: +List<Nat>, b: Nat) -> +List<Nat>:
  match has:
    case True{}:
      xs
    case False{}:
      List.append(&2, Nat, xs, [b])

def with(+xs: +List<Nat>, +b: Nat) -> +List<Nat>:
  add_new(has_nat(xs, b), xs, b)

def set_row(rs: +List<Row>, i: Nat, xs: +List<Nat>) -> +List<Row>:
  List.set(&2, Row, rs, i, Row{xs})

def unlink_one(+rs: +List<Row>, +a: Nat, b: Nat) -> +List<Row>:
  set_row(rs, a, without(row_at(rs, a), b))

def unlink(rs: +List<Row>, +a: Nat, +b: Nat) -> +List<Row>:
  unlink_one(unlink_one(rs, a, b), b, a)

def link_one(+rs: +List<Row>, +a: Nat, b: Nat) -> +List<Row>:
  set_row(rs, a, with(row_at(rs, a), b))

def link(rs: +List<Row>, +a: Nat, +b: Nat) -> +List<Row>:
  link_one(link_one(rs, a, b), b, a)

def block_of(t: Tile) -> Block:
  match t:
    case Tile{b, x, y, rot, item, to, links}:
      b

# In half tiles: how far the nearest edge of a block from lo, of the given
# size, is from c on one axis.
def gap(+c: Nat, +lo: Nat, s: Nat) -> Nat:
  Nat.add(Nat.sub(Nat.mul(2n, lo), c), Nat.sub(c, Nat.mul(2n, Nat.add(lo, s))))

def square(+a: Nat) -> Nat:
  Nat.mul(a, a)

# PowerNode.overlaps: the target's edge is less than 6 tiles from the node's centre.
def laser(node: Tile, other: Tile) -> Bool:
  match node:
    case Tile{+nb, nx, ny, nr, ni, nt, nl}:
      match other:
        case Tile{+ob, ox, oy, orr, oi, ot, ol}:
          Nat.is_lt(Nat.add(square(gap(Nat.add(Nat.mul(2n, nx), size(nb)), ox, size(ob))),
            square(gap(Nat.add(Nat.mul(2n, ny), size(nb)), oy, size(ob)))), 144n)

def has_power(+b: Block) -> Bool:
  uses_power(b) || is_node(b)

def rlen(xs: +List<Nat>) -> Nat:
  List.length(&2, Nat, xs)

# The building's own tile: the middle of a 3x3 block, else the lower left.
def own_tile(t: Tile, tx: Nat, ty: Nat) -> Bool:
  match t:
    case Tile{Driver{}, x, y, rot, item, to, links}:
      Nat.is_eq(1n+x, tx) && Nat.is_eq(1n+y, ty)
    case Tile{b, x, y, rot, item, to, links}:
      Nat.is_eq(x, tx) && Nat.is_eq(y, ty)

def toggle_go(undo: Bool, ok: Bool, rs: +List<Row>, a: Nat, b: Nat) -> +List<Row>:
  match undo ok:
    case True{} _:
      unlink(rs, a, b)
    case False{} True{}:
      link(rs, a, b)
    case False{} False{}:
      rs

# A node's configured link. Naming a linked building's own tile removes the
# link; otherwise it is made if the target takes power, is in range (from
# either end, for two nodes) and both have a slot free.
def relink(hit: Maybe<&2, Spot>, +rs: +List<Row>, +a: Nat, +pa: Tile, +tx: Nat, +ty: Nat) -> +List<Row>:
  match hit:
    case None{}:
      rs
    case Some{Spot{+b, +q}}:
      toggle_go(own_tile(q, tx, ty) && has_nat(row_at(rs, a), b),
        Bool.not(Nat.is_eq(a, b)) && (has_power(block_of(q)) &&
          ((laser(pa, q) || (is_node(block_of(q)) && laser(q, pa))) &&
          ((Bool.not(is_node(block_of(q))) || (Nat.is_lt(rlen(row_at(rs, b)), 10n) || has_nat(row_at(rs, b), a))) &&
          Nat.is_lt(rlen(row_at(rs, a)), 10n)))),
        rs, a, b)

def clear(olds: +List<Nat>, +rs: +List<Row>, +a: Nat) -> +List<Row>:
  match olds:
    case Nil{}:
      rs
    case Con{o, rest}:
      clear(rest, unlink(rs, a, o), a)

def node_links(ks: +List<Game.Link>, +places: +List<Tile>, +rs: +List<Row>, +a: Nat, +pa: Tile) -> +List<Row>:
  match ks:
    case Nil{}:
      rs
    case Con{Game.Link{+tx, +ty}, rest}:
      node_links(rest, places, relink(find(places, 0n, tx, ty), rs, a, pa, tx, ty), a, pa)

def node_of(t: Tile) -> Maybe<&2, +List<Game.Link>>:
  match t:
    case Tile{Node{}, x, y, rot, item, to, links}:
      Some{links}
    case o:
      None{}

def wire_one(ks: Maybe<&2, +List<Game.Link>>, +places: +List<Tile>, +rs: +List<Row>, +k: Nat, +t: Tile) ->
    +List<Row>:
  match ks:
    case None{}:
      rs
    case Some{links}:
      node_links(links, places, clear(row_at(rs, k), rs, k), k, t)

# The nodes' configurations, applied in placement order. A node's
# configuration first drops the links other nodes made to it.
def wire(ps: +List<Tile>, +k: Nat, +places: +List<Tile>, +rs: +List<Row>) -> +List<Row>:
  match ps:
    case Nil{}:
      rs
    case Con{+t, rest}:
      wire(rest, 1n+k, places, wire_one(node_of(t), places, rs, k, t))

def no_rows(ps: +List<Tile>) -> +List<Row>:
  match ps:
    case Nil{}:
      Nil{}
    case Con{t, rest}:
      Row{Nil{}} <> no_rows(rest)

# A node and anything it touches share power; two users that touch don't.
def is_side(m: Maybe<&2, Game.Rot>) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{d}:
      True{}

def near_power(+p: Tile, +q: Tile) -> Bool:
  is_side(touching(p, q)) && (has_power(block_of(p)) && (has_power(block_of(q)) &&
    (is_node(block_of(p)) || is_node(block_of(q)))))

def any_on(ps: +List<Tile>, on: +List<Bool>, +k: Nat, +pi: Tile, +mine: +List<Nat>) -> Bool:
  match ps on:
    case Con{pj, rest} Con{o, os}:
      (o && (has_nat(mine, k) || near_power(pi, pj))) || any_on(rest, os, 1n+k, pi, mine)
    case _ _:
      False{}

def round(ps: +List<Tile>, old: +List<Bool>, +k: Nat, +places: +List<Tile>, +on: +List<Bool>, +rs: +List<Row>) ->
    +List<Bool>:
  match ps old:
    case Con{+p, rest} Con{o, os}:
      (o || any_on(places, on, 0n, p, row_at(rs, k))) <> round(rest, os, 1n+k, places, on, rs)
    case _ _:
      Nil{}

def spread(fuel: Nat, +places: +List<Tile>, +rs: +List<Row>, +on: +List<Bool>) -> +List<Bool>:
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
def lit_first(ps: +List<Tile>, +k: Nat, +nodes: +List<Nat>, +own: +List<Nat>, +rs: +List<Row>) -> +List<Bool>:
  match ps:
    case Nil{}:
      Nil{}
    case Con{t, rest}:
      ((has_nat(nodes, k) && Nat.is_lt(rlen(row_at(rs, k)), 10n)) || has_nat(own, k)) <>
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

# Float adds 1f / 40f to the progress each tick; Nominal counts 40 ticks.
def oven(t: M.Timing, on: Bool, ws: +List<Way>) -> Part:
  match t:
    case M.Float{}:
      Oven{on, 13421773, M.one(), ws}
    case M.Nominal{}:
      Oven{on, 1, 40, ws}

# Float: a tick and 60f / 11f in units of 2^-21, both exact. Nominal: 11 moves in 60 ticks.
def lifter_part(t: M.Timing, item: Maybe<&2, M.Item>) -> Part:
  match t:
    case M.Float{}:
      Lifter{item, 2097152, 11439011}
    case M.Nominal{}:
      Lifter{item, 11, 60}

def part_of(b: Block, +rot: Game.Rot, item: Maybe<&2, M.Item>, +t: Tile, timing: M.Timing, +places: +List<Tile>,
  +i: Nat, on: Bool, +ws: +List<Way>) -> Part:
  match b:
    case Smelter{}:
      oven(timing, on, ws)
    case Conveyor{}:
      track(18790482, False{}, rot, pick4(four(ws), rot), places)
    case Titanium{}:
      track(43003360, False{}, rot, pick4(four(ws), rot), places)
    case Armored{}:
      track(43003360, True{}, rot, pick4(four(ws), rot), places)
    case Junction{}:
      Cross{four(ws)}
    case Bridge{}:
      Span{False{}, on, link_way(places, t), open_sides(places, i), ws}
    case Phase{}:
      Span{True{}, on, link_way(places, t), open_sides(places, i), ws}
    case Sorter{}:
      Gate{Sort{}, item, four(ws)}
    case Inverted{}:
      Gate{Invert{}, item, four(ws)}
    case Overflow{}:
      Gate{Over{}, item, four(ws)}
    case Underflow{}:
      Gate{Under{}, item, four(ws)}
    case Router{}:
      Hub{ws}
    case Distributor{}:
      Hub{ws}
    case Unloader{}:
      lifter_part(timing, item)
    case Void{}:
      Sink{}
    case o:
      Fixed{}

def rot_of(t: Tile) -> Game.Rot:
  match t:
    case Tile{b, x, y, rot, item, to, links}:
      rot

def set_of(t: Tile) -> Maybe<&2, M.Item>:
  match t:
    case Tile{b, x, y, rot, item, to, links}:
      item

def bool_at(bs: +List<Bool>, k: Nat) -> Bool:
  match bs:
    case Nil{}:
      False{}
    case Con{b, rest}:
      match k:
        case 0n:
          b
        case 1n+p:
          bool_at(rest, p)

def parts(ps: +List<Tile>, +k: Nat, +places: +List<Tile>, +timing: M.Timing, +on: +List<Bool>, +orders: +List<Row>) ->
    +List<Part>:
  match ps:
    case Nil{}:
      Nil{}
    case Con{+t, rest}:
      part_of(block_of(t), rot_of(t), set_of(t), t, timing, places, k, bool_at(on, k),
        permute(row_at(orders, k), near(places, 0n, t))) <> parts(rest, 1n+k, places, timing, on, orders)

def partners(ws: +List<Way>, +used: +List<Nat>) -> +List<Partner>:
  match ws:
    case Nil{}:
      Nil{}
    case Con{Way{to, dir}, rest}:
      Partner{to, dir, P.head0(used)} <> partners(rest, P.tail0(used))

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

def fresh(b: Block, rot: Game.Rot, ws: +List<Way>, used: +List<Nat>) -> Cell:
  match b:
    case Smelter{}:
      Smelt{0n, 0n, 0n, 0, 0n}
    case Conveyor{}:
      Belt{M.Empty{}, M.one(), 0n}
    case Titanium{}:
      Belt{M.Empty{}, M.one(), 0n}
    case Armored{}:
      Belt{M.Empty{}, M.one(), 0n}
    case Junction{}:
      Lanes{True{}, Nil{}, Nil{}, Nil{}, Nil{}}
    case Bridge{}:
      Stock{0n, 0n, 0n, M.Sand{}, 0n, Nil{}, 0n, False{}}
    case Phase{}:
      Stock{0n, 0n, 0n, M.Sand{}, 0n, Nil{}, 0n, False{}}
    case Sorter{}:
      flips_of(rot)
    case Inverted{}:
      flips_of(rot)
    case Overflow{}:
      flips_of(rot)
    case Underflow{}:
      flips_of(rot)
    case Router{}:
      Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}
    case Distributor{}:
      Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}
    case Unloader{}:
      Lift{0, M.Silicon{}, ranks(partners(ws, used))}
    case Plastanium{}:
      Tray{None{}, 0n, False{}, 0n, 0n, 0n}
    case o:
      Still{}

def cells(ps: +List<Tile>, +k: Nat, +places: +List<Tile>, +orders: +List<Row>, +used: +List<Row>) -> +List<Cell>:
  match ps:
    case Nil{}:
      Nil{}
    case Con{+t, rest}:
      fresh(block_of(t), rot_of(t), permute(row_at(orders, k), near(places, 0n, t)), row_at(used, k)) <>
        cells(rest, 1n+k, places, orders, used)

def cons_nat(yes: Bool, k: Nat, ks: +List<Nat>) -> +List<Nat>:
  match yes:
    case True{}:
      k <> ks
    case False{}:
      ks

# The update order starts as the placement order of the blocks that update.
def order(ps: +List<Tile>, +k: Nat) -> +List<Nat>:
  match ps:
    case Nil{}:
      Nil{}
    case Con{t, rest}:
      cons_nat(updates(block_of(t)), k, order(rest, 1n+k))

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

# ---- Plastanium conveyors: which load, carry or unload ----
# The game decides it whenever a neighbour is placed (StackConveyorBuild.onProximityUpdate), from
# the neighbours' choices at that moment, so this replays the placements in order.

type Ring is Data:
  Ring{ways: +List<Way>}

# busy: the ones in the middle of telling their neighbours. short: the fuel ran out.
type Net is Data:
  Net{docks: +List<Dock>, busy: +List<Bool>, short: Bool}

# A block being refreshed and the neighbours it has still to tell.
type Frame is Data:
  Frame{at: Nat, todo: +List<Way>}

type Walk is Data:
  Walk{stack: +List<Frame>, net: Net}

def rings(ps: +List<Tile>, +k: Nat, +places: +List<Tile>, +orders: +List<Row>) -> +List<Ring>:
  match ps:
    case Nil{}:
      Nil{}
    case Con{+t, rest}:
      Ring{permute(row_at(orders, k), near(places, 0n, t))} <> rings(rest, 1n+k, places, orders)

def ring_get(r: Maybe<&2, Ring>) -> +List<Way>:
  match r:
    case None{}:
      Nil{}
    case Some{Ring{ws}}:
      ws

def ring_at(rs: +List<Ring>, i: Nat) -> +List<Way>:
  ring_get(List.get(&2, Ring, rs, i))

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

def dock_get(d: Maybe<&2, Dock>) -> Dock:
  match d:
    case None{}:
      Hauls{}
    case Some{v}:
      v

def dock_at(ds: +List<Dock>, k: Maybe<&2, Nat>) -> Dock:
  match k:
    case None{}:
      Hauls{}
    case Some{i}:
      dock_get(List.get(&2, Dock, ds, i))

def docks_of(n: Net) -> +List<Dock>:
  match n:
    case Net{docks, busy, short}:
      docks

def busy_of(n: Net) -> +List<Bool>:
  match n:
    case Net{docks, busy, short}:
      busy

def short_of(n: Net) -> Bool:
  match n:
    case Net{docks, busy, short}:
      short

def set_busy(n: Net, i: Nat, b: Bool) -> Net:
  match n:
    case Net{docks, busy, short}:
      Net{docks, List.set(&2, Bool, busy, i, b), short}

def set_dock(n: Net, i: Nat, d: Dock) -> Net:
  match n:
    case Net{docks, busy, short}:
      Net{List.set(&2, Dock, docks, i, d), busy, short}

def ran_short(n: Net) -> Net:
  match n:
    case Net{docks, busy, short}:
      Net{docks, busy, True{}}

def keep_placed(yes: Bool, j: Nat) -> Maybe<&2, Nat>:
  match yes:
    case True{}:
      Some{j}
    case False{}:
      None{}

def earlier(k: Maybe<&2, Nat>, placed: Nat) -> Maybe<&2, Nat>:
  match k:
    case None{}:
      None{}
    case Some{+j}:
      keep_placed(Nat.is_lt(j, placed), j)

# The block already placed on side d of a 1x1 block.
def beside(ws: +List<Way>, d: Game.Rot, placed: Nat) -> Maybe<&2, Nat>:
  earlier(pick4(four(ws), d), placed)

def turned(a: Game.Rot, b: Game.Rot) -> Bool:
  P.same_rot(a, b)

# blends(tile, rotation, 2): the plastanium conveyor behind unloads or points here.
def blend_back(+places: +List<Tile>, docks: +List<Dock>, +o: Maybe<&2, Nat>, rot: Game.Rot) -> Bool:
  is_tray(places, o) && (unloads(dock_at(docks, o)) || turned(rot_at(places, o), rot))

# blends(tile, rotation, 1 or 3): the one at that side does not unload and points here.
def blend_side(+places: +List<Tile>, docks: +List<Dock>, +o: Maybe<&2, Nat>, side: Game.Rot) -> Bool:
  is_tray(places, o) && (Bool.not(unloads(dock_at(docks, o))) && turned(rot_at(places, o), back(side)))

# Some placed plastanium conveyor points at this block.
def faced(ws: +List<Way>, +places: +List<Tile>, +placed: Nat) -> Bool:
  match ws:
    case Nil{}:
      False{}
    case Con{Way{+to, dir}, rest}:
      (Nat.is_lt(to, placed) && (is_tray(places, Some{to}) && turned(rot_at(places, Some{to}), back(dir)))) ||
        faced(rest, places, placed)

def dock_if(yes: Bool) -> Dock:
  match yes:
    case True{}:
      Loads{}
    case False{}:
      Hauls{}

# straight: nothing blends in from a side. front: a plastanium conveyor ahead. behind: one blends
# in from behind. Loading needs nothing behind (or an unloading one) and nothing pointing here.
def choose_dock(straight: Bool, front: Bool, behind: Bool, free: Bool) -> Dock:
  match straight:
    case False{}:
      Hauls{}
    case True{}:
      match front:
        case True{}:
          dock_if(free)
        case False{}:
          match behind:
            case True{}:
              Unloads{}
            case False{}:
              Hauls{}

def new_dock(+places: +List<Tile>, +ws: +List<Way>, +rot: Game.Rot, +placed: Nat, +docks: +List<Dock>) -> Dock:
  +o = beside(ws, back(rot), placed)
  +behind = blend_back(places, docks, o, rot)
  choose_dock(
    Bool.not(blend_side(places, docks, beside(ws, right(rot), placed), right(rot))) &&
      Bool.not(blend_side(places, docks, beside(ws, left(rot), placed), left(rot))),
    is_tray(places, beside(ws, rot, placed)), behind,
    (Bool.not(behind) || (is_tray(places, o) && unloads(dock_at(docks, o)))) && Bool.not(faced(ws, places, placed)))

def same_docks(a: Dock, +b: Dock) -> Bool:
  match a:
    case Hauls{}:
      Bool.not(loads(b)) && Bool.not(unloads(b))
    case Loads{}:
      loads(b)
    case Unloads{}:
      unloads(b)

# The block `to` works out its choice again; if it changed, it tells its own neighbours next.
def entered(changed: Bool, +to: Nat, d: Dock, ws: +List<Way>, stack: +List<Frame>, net: Net) -> Walk:
  match changed:
    case False{}:
      Walk{stack, net}
    case True{}:
      Walk{Frame{to, ws} <> stack, set_busy(set_dock(net, to, d), to, True{})}

def enter(tray: Bool, +to: Nat, +places: +List<Tile>, +rings: +List<Ring>, placed: Nat, stack: +List<Frame>,
  +net: Net) -> Walk:
  match tray:
    case False{}:
      Walk{stack, net}
    case True{}:
      +d = new_dock(places, ring_at(rings, to), rot_at(places, Some{to}), placed, docks_of(net))
      entered(Bool.not(same_docks(d, dock_at(docks_of(net), Some{to}))), to, d, ring_at(rings, to), stack, net)

# A neighbour is told unless it is not placed yet, or is a busy plastanium conveyor that does not unload.
def call_on(ok: Bool, to: Nat, places: +List<Tile>, rings: +List<Ring>, placed: Nat, stack: +List<Frame>, net: Net) ->
    Walk:
  match ok:
    case False{}:
      Walk{stack, net}
    case True{}:
      enter(True{}, to, places, rings, placed, stack, net)

def stack_of(r: Walk) -> +List<Frame>:
  match r:
    case Walk{stack, net}:
      stack

def net_of(r: Walk) -> Net:
  match r:
    case Walk{stack, net}:
      net

def told(+to: Nat, +places: +List<Tile>, +placed: Nat, +net: Net) -> Bool:
  Nat.is_lt(to, placed) && (is_tray(places, Some{to}) &&
    Bool.not(bool_at(busy_of(net), to) && Bool.not(unloads(dock_at(docks_of(net), Some{to})))))

def walk(fuel: Nat, stack: +List<Frame>, +places: +List<Tile>, +rings: +List<Ring>, +placed: Nat, +net: Net) -> Net:
  match fuel:
    case 0n:
      match stack:
        case Nil{}:
          net
        case Con{f, more}:
          ran_short(net)
    case 1n++p:
      match stack:
        case Nil{}:
          net
        case Con{Frame{+at, todo}, more}:
          match todo:
            case Nil{}:
              walk(p, more, places, rings, placed, set_busy(net, at, False{}))
            case Con{Way{+to, dir}, rest}:
              +r = call_on(told(to, places, placed, net), to, places, rings, placed, Frame{at, rest} <> more, net)
              walk(p, stack_of(r), places, rings, placed, net_of(r))

# Each block in turn is placed: it and then its earlier neighbours work out their choice.
def lay(ps: +List<Tile>, +i: Nat, +places: +List<Tile>, +rings: +List<Ring>, +fuel: Nat, net: Net) -> Net:
  match ps:
    case Nil{}:
      net
    case Con{t, rest}:
      lay(rest, 1n+i, places, rings, fuel,
        walk(fuel, [Frame{i, Way{i, Game.East{}} <> ring_at(rings, i)}], places, rings, 1n+i, net))

def has_tray(ps: +List<Tile>) -> Bool:
  match ps:
    case Nil{}:
      False{}
    case Con{t, rest}:
      tray_tile(Some{t}) || has_tray(rest)

def hauls(ps: +List<Tile>) -> +List<Dock>:
  match ps:
    case Nil{}:
      Nil{}
    case Con{t, rest}:
      Hauls{} <> hauls(rest)

def idle(ps: +List<Tile>) -> +List<Bool>:
  match ps:
    case Nil{}:
      Nil{}
    case Con{t, rest}:
      False{} <> idle(rest)

def docked(any: Bool, +places: +List<Tile>, orders: +List<Row>) -> Net:
  match any:
    case False{}:
      Net{Nil{}, Nil{}, False{}}
    case True{}:
      lay(places, 0n, places, rings(places, 0n, places, orders), Nat.mul(64n, 1n+tlen(places)),
        Net{hauls(places), idle(places), False{}})

def docks(+places: +List<Tile>, orders: +List<Row>) -> Net:
  docked(has_tray(places), places, orders)

def stacked(tray: Bool, p: Part, dock: Dock, front: Maybe<&2, Nat>, ws: +List<Way>) -> Part:
  match tray:
    case True{}:
      Stack{dock, front, ws}
    case False{}:
      p

def stacks(ps: +List<Part>, +k: Nat, +places: +List<Tile>, +rings: +List<Ring>, +ds: +List<Dock>) -> +List<Part>:
  match ps:
    case Nil{}:
      Nil{}
    case Con{p, rest}:
      stacked(is_tray(places, Some{k}), p, dock_at(ds, Some{k}),
        pick4(four(ring_at(rings, k)), rot_at(places, Some{k})), ring_at(rings, k)) <>
        stacks(rest, 1n+k, places, rings, ds)

# The parts, with the plastanium conveyors put in.
def trays(any: Bool, ps: +List<Part>, +places: +List<Tile>, +orders: +List<Row>) -> +List<Part>:
  match any:
    case False{}:
      ps
    case True{}:
      stacks(ps, 0n, places, rings(places, 0n, places, orders), docks_of(docks(places, orders)))

def plant_of(s: Site, timing: M.Timing, luck: Luck) -> Plant:
  match s:
    case Site{+places, feeds, nodes, own}:
      match luck:
        case Luck{+orders, used}:
          Plant{trays(has_tray(places), parts(places, 0n, places, timing, power(places, nodes, own), orders), places,
            orders), feeds}

def orders_of(l: Luck) -> +List<Row>:
  match l:
    case Luck{orders, used}:
      orders

# The replay of the plastanium conveyors ran out of fuel: such a print faults.
def dock_short(s: Site, l: Luck) -> Bool:
  short_of(docks(places_of(s), orders_of(l)))

def compile(j: Job) -> Plant:
  match j:
    case Job{d, t, luck}:
      plant_of(site(d), t, luck)

def start(s: Site, luck: Luck, fault: Bool) -> State:
  match s:
    case Site{+places, feeds, nodes, own}:
      match luck:
        case Luck{orders, used}:
          State{cells(places, 0n, places, orders, used), order(places, 0n), zeros(feeds), 0n, False{}, fault}

def design_of(j: Job) -> Design:
  match j:
    case Job{d, t, luck}:
      d

def luck_of(j: Job) -> Luck:
  match j:
    case Job{d, t, luck}:
      luck

# A design that can't be placed faults from the start; every other rule is
# legal's, checked apart from the ticks.
def init(+j: Job) -> Live:
  Live{compile(j), start(site(design_of(j)), luck_of(j),
    Bool.not(placed(design_of(j))) || dock_short(site(design_of(j)), luck_of(j)))}

def after(m: Plant, r: After) -> Live:
  match r:
    case After{s, report}:
      Live{m, s}

def step(x: Live) -> Live:
  match x:
    case Live{+m, s}:
      after(m, tick(m, s))

def report_of(r: After) -> M.Report:
  match r:
    case After{s, report}:
      report

# What the coming tick delivers and takes.
def report(x: Live) -> M.Report:
  match x:
    case Live{+m, s}:
      report_of(tick(m, s))

def silicon(x: Live) -> Nat:
  M.silicon_in(report(x))

def coal(x: Live) -> Nat:
  M.coal_in(report(x))

def sand(x: Live) -> Nat:
  M.sand_in(report(x))

# Placement order of the neighbours and counters at zero.
def no_luck() -> Luck:
  Luck{Nil{}, Nil{}}

def job(+d: Design) -> Job:
  Job{d, M.Nominal{}, no_luck()}

def serves(+j: Job, q: Rate.Request, +n: Nat) -> Type:
  Service.serves(~Live, ~step, ~silicon, ~coal, ~sand, q, init(j), n)

def tally(m: Plant, r: After) -> Service.Tally<Live>:
  match r:
    case After{s, M.Report{a, b, c}}:
      Service.Tally{a, b, c, Live{m, s}}

# One tick with its counts, computed once.
def beat(x: Live) -> Service.Tally<Live>:
  match x:
    case Live{+m, s}:
      tally(m, tick(m, s))

# ---- Equality ----
# Written by explore/fable-flow/eqgen.py, checked like everything else.
# BEGIN eqgen
def same_rot(x: Game.Rot, y: Game.Rot) -> Bool:
  match x y:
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

def rot_sound(x: Game.Rot, y: Game.Rot, +ok: M.Yes(same_rot(x, y))) -> {x == y : Game.Rot}:
  match x y:
    case Game.East{} Game.East{}:
      {==}
    case Game.East{} Game.North{}:
      Empty.absurd({Game.East{} == Game.North{} : Game.Rot}, M.clash(ok))
    case Game.East{} Game.West{}:
      Empty.absurd({Game.East{} == Game.West{} : Game.Rot}, M.clash(ok))
    case Game.East{} Game.South{}:
      Empty.absurd({Game.East{} == Game.South{} : Game.Rot}, M.clash(ok))
    case Game.North{} Game.East{}:
      Empty.absurd({Game.North{} == Game.East{} : Game.Rot}, M.clash(ok))
    case Game.North{} Game.North{}:
      {==}
    case Game.North{} Game.West{}:
      Empty.absurd({Game.North{} == Game.West{} : Game.Rot}, M.clash(ok))
    case Game.North{} Game.South{}:
      Empty.absurd({Game.North{} == Game.South{} : Game.Rot}, M.clash(ok))
    case Game.West{} Game.East{}:
      Empty.absurd({Game.West{} == Game.East{} : Game.Rot}, M.clash(ok))
    case Game.West{} Game.North{}:
      Empty.absurd({Game.West{} == Game.North{} : Game.Rot}, M.clash(ok))
    case Game.West{} Game.West{}:
      {==}
    case Game.West{} Game.South{}:
      Empty.absurd({Game.West{} == Game.South{} : Game.Rot}, M.clash(ok))
    case Game.South{} Game.East{}:
      Empty.absurd({Game.South{} == Game.East{} : Game.Rot}, M.clash(ok))
    case Game.South{} Game.North{}:
      Empty.absurd({Game.South{} == Game.North{} : Game.Rot}, M.clash(ok))
    case Game.South{} Game.West{}:
      Empty.absurd({Game.South{} == Game.West{} : Game.Rot}, M.clash(ok))
    case Game.South{} Game.South{}:
      {==}

def rot_same(x: Game.Rot) -> M.Yes(same_rot(x, x)):
  match x:
    case Game.East{}:
      {==}
    case Game.North{}:
      {==}
    case Game.West{}:
      {==}
    case Game.South{}:
      {==}

def same_held(x: Maybe<&2, M.Item>, y: Maybe<&2, M.Item>) -> Bool:
  match x y:
    case None{} None{}:
      True{}
    case Some{a0} Some{b0}:
      M.same_item(a0, b0)
    case _ _:
      False{}

def held_sound(x: Maybe<&2, M.Item>, y: Maybe<&2, M.Item>, +ok: M.Yes(same_held(x, y))) -> {x == y : Maybe<&2, M.Item>}:
  match x y:
    case None{} None{}:
      {==}
    case None{} Some{b0}:
      Empty.absurd({None{} == Some{b0} : Maybe<&2, M.Item>}, M.clash(ok))
    case Some{a0} None{}:
      Empty.absurd({Some{a0} == None{} : Maybe<&2, M.Item>}, M.clash(ok))
    case Some{+a0} Some{+b0}:
      %M.item_sound(a0, b0, ok) : {Some{a0} == Some{_} : Maybe<&2, M.Item>}
      {==}

def held_same(x: Maybe<&2, M.Item>) -> M.Yes(same_held(x, x)):
  match x:
    case None{}:
      {==}
    case Some{+a0}:
      M.item_same(a0)

def same_parcel(x: Parcel, y: Parcel) -> Bool:
  match x y:
    case Parcel{a0, a1} Parcel{b0, b1}:
      M.same_item(a0, b0) && (Nat.is_eq(a1, b1))

def parcel_sound(x: Parcel, y: Parcel, +ok: M.Yes(same_parcel(x, y))) -> {x == y : Parcel}:
  match x y:
    case Parcel{+a0, +a1} Parcel{+b0, +b1}:
      s0 = M.left(M.same_item(a0, b0), Nat.is_eq(a1, b1), ok)
      r0 = M.right(M.same_item(a0, b0), Nat.is_eq(a1, b1), ok)
      %M.item_sound(a0, b0, s0) : {Parcel{a0, a1} == Parcel{_, b1} : Parcel}
      %M.nat_sound(a1, b1, r0) : {Parcel{a0, a1} == Parcel{a0, _} : Parcel}
      {==}

def parcel_same(x: Parcel) -> M.Yes(same_parcel(x, x)):
  match x:
    case Parcel{+a0, +a1}:
      M.joined(M.same_item(a0, a0), Nat.is_eq(a1, a1), M.item_same(a0), M.nat_same(a1))

def same_parcels(x: +List<Parcel>, y: +List<Parcel>) -> Bool:
  match x y:
    case Nil{} Nil{}:
      True{}
    case Con{a, b} Con{u, v}:
      same_parcel(a, u) && same_parcels(b, v)
    case _ _:
      False{}

def parcels_sound(x: +List<Parcel>, y: +List<Parcel>, +ok: M.Yes(same_parcels(x, y))) -> {x == y : +List<Parcel>}:
  match x y:
    case Nil{} Nil{}:
      {==}
    case Nil{} Con{u, v}:
      Empty.absurd({Nil{} == Con{u, v} : +List<Parcel>}, M.clash(ok))
    case Con{a, b} Nil{}:
      Empty.absurd({Con{a, b} == Nil{} : +List<Parcel>}, M.clash(ok))
    case Con{+a, +b} Con{+u, +v}:
      s0 = M.left(same_parcel(a, u), same_parcels(b, v), ok)
      r0 = M.right(same_parcel(a, u), same_parcels(b, v), ok)
      %parcel_sound(a, u, s0) : {Con{a, b} == Con{_, v} : +List<Parcel>}
      %parcels_sound(b, v, r0) : {Con{a, b} == Con{a, _} : +List<Parcel>}
      {==}

def parcels_same(x: +List<Parcel>) -> M.Yes(same_parcels(x, x)):
  match x:
    case Nil{}:
      {==}
    case Con{+a, +b}:
      M.joined(same_parcel(a, a), same_parcels(b, b), parcel_same(a), parcels_same(b))

def same_partner(x: Partner, y: Partner) -> Bool:
  match x y:
    case Partner{a0, a1, a2} Partner{b0, b1, b2}:
      Nat.is_eq(a0, b0) && (same_rot(a1, b1) && (Nat.is_eq(a2, b2)))

def partner_sound(x: Partner, y: Partner, +ok: M.Yes(same_partner(x, y))) -> {x == y : Partner}:
  match x y:
    case Partner{+a0, +a1, +a2} Partner{+b0, +b1, +b2}:
      s0 = M.left(Nat.is_eq(a0, b0), same_rot(a1, b1) && (Nat.is_eq(a2, b2)), ok)
      +r0 = M.right(Nat.is_eq(a0, b0), same_rot(a1, b1) && (Nat.is_eq(a2, b2)), ok)
      s1 = M.left(same_rot(a1, b1), Nat.is_eq(a2, b2), r0)
      r1 = M.right(same_rot(a1, b1), Nat.is_eq(a2, b2), r0)
      %M.nat_sound(a0, b0, s0) : {Partner{a0, a1, a2} == Partner{_, b1, b2} : Partner}
      %rot_sound(a1, b1, s1) : {Partner{a0, a1, a2} == Partner{a0, _, b2} : Partner}
      %M.nat_sound(a2, b2, r1) : {Partner{a0, a1, a2} == Partner{a0, a1, _} : Partner}
      {==}

def partner_same(x: Partner) -> M.Yes(same_partner(x, x)):
  match x:
    case Partner{+a0, +a1, +a2}:
      M.joined(Nat.is_eq(a0, a0), same_rot(a1, a1) && (Nat.is_eq(a2, a2)), M.nat_same(a0), M.joined(same_rot(a1, a1), Nat.is_eq(a2, a2), rot_same(a1), M.nat_same(a2)))

def same_partners(x: +List<Partner>, y: +List<Partner>) -> Bool:
  match x y:
    case Nil{} Nil{}:
      True{}
    case Con{a, b} Con{u, v}:
      same_partner(a, u) && same_partners(b, v)
    case _ _:
      False{}

def partners_sound(x: +List<Partner>, y: +List<Partner>, +ok: M.Yes(same_partners(x, y))) -> {x == y : +List<Partner>}:
  match x y:
    case Nil{} Nil{}:
      {==}
    case Nil{} Con{u, v}:
      Empty.absurd({Nil{} == Con{u, v} : +List<Partner>}, M.clash(ok))
    case Con{a, b} Nil{}:
      Empty.absurd({Con{a, b} == Nil{} : +List<Partner>}, M.clash(ok))
    case Con{+a, +b} Con{+u, +v}:
      s0 = M.left(same_partner(a, u), same_partners(b, v), ok)
      r0 = M.right(same_partner(a, u), same_partners(b, v), ok)
      %partner_sound(a, u, s0) : {Con{a, b} == Con{_, v} : +List<Partner>}
      %partners_sound(b, v, r0) : {Con{a, b} == Con{a, _} : +List<Partner>}
      {==}

def partners_same(x: +List<Partner>) -> M.Yes(same_partners(x, x)):
  match x:
    case Nil{}:
      {==}
    case Con{+a, +b}:
      M.joined(same_partner(a, a), same_partners(b, b), partner_same(a), partners_same(b))

def same_cell(x: Cell, y: Cell) -> Bool:
  match x y:
    case Belt{a0, a1, a2} Belt{b0, b1, b2}:
      M.same_load(a0, b0) && (U32.is_eq(a1, b1) && (Nat.is_eq(a2, b2)))
    case Smelt{a0, a1, a2, a3, a4} Smelt{b0, b1, b2, b3, b4}:
      Nat.is_eq(a0, b0) && (Nat.is_eq(a1, b1) && (Nat.is_eq(a2, b2) && (U32.is_eq(a3, b3) && (Nat.is_eq(a4, b4)))))
    case Held{a0, a1, a2, a3, a4, a5, a6} Held{b0, b1, b2, b3, b4, b5, b6}:
      same_held(a0, b0) && (Nat.is_eq(a1, b1) && (M.same_bool(a2, b2) && (Nat.is_eq(a3, b3) && (Nat.is_eq(a4, b4) && (Nat.is_eq(a5, b5) && (Nat.is_eq(a6, b6)))))))
    case Lanes{a0, a1, a2, a3, a4} Lanes{b0, b1, b2, b3, b4}:
      M.same_bool(a0, b0) && (same_parcels(a1, b1) && (same_parcels(a2, b2) && (same_parcels(a3, b3) && (same_parcels(a4, b4)))))
    case Stock{a0, a1, a2, a3, a4, a5, a6, a7} Stock{b0, b1, b2, b3, b4, b5, b6, b7}:
      Nat.is_eq(a0, b0) && (Nat.is_eq(a1, b1) && (Nat.is_eq(a2, b2) && (M.same_item(a3, b3) && (Nat.is_eq(a4, b4) && (same_parcels(a5, b5) && (Nat.is_eq(a6, b6) && (M.same_bool(a7, b7))))))))
    case Flips{a0, a1, a2, a3} Flips{b0, b1, b2, b3}:
      M.same_bool(a0, b0) && (M.same_bool(a1, b1) && (M.same_bool(a2, b2) && (M.same_bool(a3, b3))))
    case Lift{a0, a1, a2} Lift{b0, b1, b2}:
      U32.is_eq(a0, b0) && (M.same_item(a1, b1) && (same_partners(a2, b2)))
    case Tray{a0, a1, a2, a3, a4, a5} Tray{b0, b1, b2, b3, b4, b5}:
      same_held(a0, b0) && (Nat.is_eq(a1, b1) && (M.same_bool(a2, b2) && (Nat.is_eq(a3, b3) && (Nat.is_eq(a4, b4) && (Nat.is_eq(a5, b5))))))
    case Still{} Still{}:
      True{}
    case _ _:
      False{}

def cell_sound(x: Cell, y: Cell, +ok: M.Yes(same_cell(x, y))) -> {x == y : Cell}:
  match x y:
    case Belt{+a0, +a1, +a2} Belt{+b0, +b1, +b2}:
      s0 = M.left(M.same_load(a0, b0), U32.is_eq(a1, b1) && (Nat.is_eq(a2, b2)), ok)
      +r0 = M.right(M.same_load(a0, b0), U32.is_eq(a1, b1) && (Nat.is_eq(a2, b2)), ok)
      s1 = M.left(U32.is_eq(a1, b1), Nat.is_eq(a2, b2), r0)
      r1 = M.right(U32.is_eq(a1, b1), Nat.is_eq(a2, b2), r0)
      %M.load_sound(a0, b0, s0) : {Belt{a0, a1, a2} == Belt{_, b1, b2} : Cell}
      %M.u32_sound(a1, b1, s1) : {Belt{a0, a1, a2} == Belt{a0, _, b2} : Cell}
      %M.nat_sound(a2, b2, r1) : {Belt{a0, a1, a2} == Belt{a0, a1, _} : Cell}
      {==}
    case Belt{a0, a1, a2} Smelt{b0, b1, b2, b3, b4}:
      Empty.absurd({Belt{a0, a1, a2} == Smelt{b0, b1, b2, b3, b4} : Cell}, M.clash(ok))
    case Belt{a0, a1, a2} Held{b0, b1, b2, b3, b4, b5, b6}:
      Empty.absurd({Belt{a0, a1, a2} == Held{b0, b1, b2, b3, b4, b5, b6} : Cell}, M.clash(ok))
    case Belt{a0, a1, a2} Lanes{b0, b1, b2, b3, b4}:
      Empty.absurd({Belt{a0, a1, a2} == Lanes{b0, b1, b2, b3, b4} : Cell}, M.clash(ok))
    case Belt{a0, a1, a2} Stock{b0, b1, b2, b3, b4, b5, b6, b7}:
      Empty.absurd({Belt{a0, a1, a2} == Stock{b0, b1, b2, b3, b4, b5, b6, b7} : Cell}, M.clash(ok))
    case Belt{a0, a1, a2} Flips{b0, b1, b2, b3}:
      Empty.absurd({Belt{a0, a1, a2} == Flips{b0, b1, b2, b3} : Cell}, M.clash(ok))
    case Belt{a0, a1, a2} Lift{b0, b1, b2}:
      Empty.absurd({Belt{a0, a1, a2} == Lift{b0, b1, b2} : Cell}, M.clash(ok))
    case Belt{a0, a1, a2} Tray{b0, b1, b2, b3, b4, b5}:
      Empty.absurd({Belt{a0, a1, a2} == Tray{b0, b1, b2, b3, b4, b5} : Cell}, M.clash(ok))
    case Belt{a0, a1, a2} Still{}:
      Empty.absurd({Belt{a0, a1, a2} == Still{} : Cell}, M.clash(ok))
    case Smelt{a0, a1, a2, a3, a4} Belt{b0, b1, b2}:
      Empty.absurd({Smelt{a0, a1, a2, a3, a4} == Belt{b0, b1, b2} : Cell}, M.clash(ok))
    case Smelt{+a0, +a1, +a2, +a3, +a4} Smelt{+b0, +b1, +b2, +b3, +b4}:
      s0 = M.left(Nat.is_eq(a0, b0), Nat.is_eq(a1, b1) && (Nat.is_eq(a2, b2) && (U32.is_eq(a3, b3) && (Nat.is_eq(a4, b4)))), ok)
      +r0 = M.right(Nat.is_eq(a0, b0), Nat.is_eq(a1, b1) && (Nat.is_eq(a2, b2) && (U32.is_eq(a3, b3) && (Nat.is_eq(a4, b4)))), ok)
      s1 = M.left(Nat.is_eq(a1, b1), Nat.is_eq(a2, b2) && (U32.is_eq(a3, b3) && (Nat.is_eq(a4, b4))), r0)
      +r1 = M.right(Nat.is_eq(a1, b1), Nat.is_eq(a2, b2) && (U32.is_eq(a3, b3) && (Nat.is_eq(a4, b4))), r0)
      s2 = M.left(Nat.is_eq(a2, b2), U32.is_eq(a3, b3) && (Nat.is_eq(a4, b4)), r1)
      +r2 = M.right(Nat.is_eq(a2, b2), U32.is_eq(a3, b3) && (Nat.is_eq(a4, b4)), r1)
      s3 = M.left(U32.is_eq(a3, b3), Nat.is_eq(a4, b4), r2)
      r3 = M.right(U32.is_eq(a3, b3), Nat.is_eq(a4, b4), r2)
      %M.nat_sound(a0, b0, s0) : {Smelt{a0, a1, a2, a3, a4} == Smelt{_, b1, b2, b3, b4} : Cell}
      %M.nat_sound(a1, b1, s1) : {Smelt{a0, a1, a2, a3, a4} == Smelt{a0, _, b2, b3, b4} : Cell}
      %M.nat_sound(a2, b2, s2) : {Smelt{a0, a1, a2, a3, a4} == Smelt{a0, a1, _, b3, b4} : Cell}
      %M.u32_sound(a3, b3, s3) : {Smelt{a0, a1, a2, a3, a4} == Smelt{a0, a1, a2, _, b4} : Cell}
      %M.nat_sound(a4, b4, r3) : {Smelt{a0, a1, a2, a3, a4} == Smelt{a0, a1, a2, a3, _} : Cell}
      {==}
    case Smelt{a0, a1, a2, a3, a4} Held{b0, b1, b2, b3, b4, b5, b6}:
      Empty.absurd({Smelt{a0, a1, a2, a3, a4} == Held{b0, b1, b2, b3, b4, b5, b6} : Cell}, M.clash(ok))
    case Smelt{a0, a1, a2, a3, a4} Lanes{b0, b1, b2, b3, b4}:
      Empty.absurd({Smelt{a0, a1, a2, a3, a4} == Lanes{b0, b1, b2, b3, b4} : Cell}, M.clash(ok))
    case Smelt{a0, a1, a2, a3, a4} Stock{b0, b1, b2, b3, b4, b5, b6, b7}:
      Empty.absurd({Smelt{a0, a1, a2, a3, a4} == Stock{b0, b1, b2, b3, b4, b5, b6, b7} : Cell}, M.clash(ok))
    case Smelt{a0, a1, a2, a3, a4} Flips{b0, b1, b2, b3}:
      Empty.absurd({Smelt{a0, a1, a2, a3, a4} == Flips{b0, b1, b2, b3} : Cell}, M.clash(ok))
    case Smelt{a0, a1, a2, a3, a4} Lift{b0, b1, b2}:
      Empty.absurd({Smelt{a0, a1, a2, a3, a4} == Lift{b0, b1, b2} : Cell}, M.clash(ok))
    case Smelt{a0, a1, a2, a3, a4} Tray{b0, b1, b2, b3, b4, b5}:
      Empty.absurd({Smelt{a0, a1, a2, a3, a4} == Tray{b0, b1, b2, b3, b4, b5} : Cell}, M.clash(ok))
    case Smelt{a0, a1, a2, a3, a4} Still{}:
      Empty.absurd({Smelt{a0, a1, a2, a3, a4} == Still{} : Cell}, M.clash(ok))
    case Held{a0, a1, a2, a3, a4, a5, a6} Belt{b0, b1, b2}:
      Empty.absurd({Held{a0, a1, a2, a3, a4, a5, a6} == Belt{b0, b1, b2} : Cell}, M.clash(ok))
    case Held{a0, a1, a2, a3, a4, a5, a6} Smelt{b0, b1, b2, b3, b4}:
      Empty.absurd({Held{a0, a1, a2, a3, a4, a5, a6} == Smelt{b0, b1, b2, b3, b4} : Cell}, M.clash(ok))
    case Held{+a0, +a1, +a2, +a3, +a4, +a5, +a6} Held{+b0, +b1, +b2, +b3, +b4, +b5, +b6}:
      s0 = M.left(same_held(a0, b0), Nat.is_eq(a1, b1) && (M.same_bool(a2, b2) && (Nat.is_eq(a3, b3) && (Nat.is_eq(a4, b4) && (Nat.is_eq(a5, b5) && (Nat.is_eq(a6, b6)))))), ok)
      +r0 = M.right(same_held(a0, b0), Nat.is_eq(a1, b1) && (M.same_bool(a2, b2) && (Nat.is_eq(a3, b3) && (Nat.is_eq(a4, b4) && (Nat.is_eq(a5, b5) && (Nat.is_eq(a6, b6)))))), ok)
      s1 = M.left(Nat.is_eq(a1, b1), M.same_bool(a2, b2) && (Nat.is_eq(a3, b3) && (Nat.is_eq(a4, b4) && (Nat.is_eq(a5, b5) && (Nat.is_eq(a6, b6))))), r0)
      +r1 = M.right(Nat.is_eq(a1, b1), M.same_bool(a2, b2) && (Nat.is_eq(a3, b3) && (Nat.is_eq(a4, b4) && (Nat.is_eq(a5, b5) && (Nat.is_eq(a6, b6))))), r0)
      s2 = M.left(M.same_bool(a2, b2), Nat.is_eq(a3, b3) && (Nat.is_eq(a4, b4) && (Nat.is_eq(a5, b5) && (Nat.is_eq(a6, b6)))), r1)
      +r2 = M.right(M.same_bool(a2, b2), Nat.is_eq(a3, b3) && (Nat.is_eq(a4, b4) && (Nat.is_eq(a5, b5) && (Nat.is_eq(a6, b6)))), r1)
      s3 = M.left(Nat.is_eq(a3, b3), Nat.is_eq(a4, b4) && (Nat.is_eq(a5, b5) && (Nat.is_eq(a6, b6))), r2)
      +r3 = M.right(Nat.is_eq(a3, b3), Nat.is_eq(a4, b4) && (Nat.is_eq(a5, b5) && (Nat.is_eq(a6, b6))), r2)
      s4 = M.left(Nat.is_eq(a4, b4), Nat.is_eq(a5, b5) && (Nat.is_eq(a6, b6)), r3)
      +r4 = M.right(Nat.is_eq(a4, b4), Nat.is_eq(a5, b5) && (Nat.is_eq(a6, b6)), r3)
      s5 = M.left(Nat.is_eq(a5, b5), Nat.is_eq(a6, b6), r4)
      r5 = M.right(Nat.is_eq(a5, b5), Nat.is_eq(a6, b6), r4)
      %held_sound(a0, b0, s0) : {Held{a0, a1, a2, a3, a4, a5, a6} == Held{_, b1, b2, b3, b4, b5, b6} : Cell}
      %M.nat_sound(a1, b1, s1) : {Held{a0, a1, a2, a3, a4, a5, a6} == Held{a0, _, b2, b3, b4, b5, b6} : Cell}
      %M.bool_sound(a2, b2, s2) : {Held{a0, a1, a2, a3, a4, a5, a6} == Held{a0, a1, _, b3, b4, b5, b6} : Cell}
      %M.nat_sound(a3, b3, s3) : {Held{a0, a1, a2, a3, a4, a5, a6} == Held{a0, a1, a2, _, b4, b5, b6} : Cell}
      %M.nat_sound(a4, b4, s4) : {Held{a0, a1, a2, a3, a4, a5, a6} == Held{a0, a1, a2, a3, _, b5, b6} : Cell}
      %M.nat_sound(a5, b5, s5) : {Held{a0, a1, a2, a3, a4, a5, a6} == Held{a0, a1, a2, a3, a4, _, b6} : Cell}
      %M.nat_sound(a6, b6, r5) : {Held{a0, a1, a2, a3, a4, a5, a6} == Held{a0, a1, a2, a3, a4, a5, _} : Cell}
      {==}
    case Held{a0, a1, a2, a3, a4, a5, a6} Lanes{b0, b1, b2, b3, b4}:
      Empty.absurd({Held{a0, a1, a2, a3, a4, a5, a6} == Lanes{b0, b1, b2, b3, b4} : Cell}, M.clash(ok))
    case Held{a0, a1, a2, a3, a4, a5, a6} Stock{b0, b1, b2, b3, b4, b5, b6, b7}:
      Empty.absurd({Held{a0, a1, a2, a3, a4, a5, a6} == Stock{b0, b1, b2, b3, b4, b5, b6, b7} : Cell}, M.clash(ok))
    case Held{a0, a1, a2, a3, a4, a5, a6} Flips{b0, b1, b2, b3}:
      Empty.absurd({Held{a0, a1, a2, a3, a4, a5, a6} == Flips{b0, b1, b2, b3} : Cell}, M.clash(ok))
    case Held{a0, a1, a2, a3, a4, a5, a6} Lift{b0, b1, b2}:
      Empty.absurd({Held{a0, a1, a2, a3, a4, a5, a6} == Lift{b0, b1, b2} : Cell}, M.clash(ok))
    case Held{a0, a1, a2, a3, a4, a5, a6} Tray{b0, b1, b2, b3, b4, b5}:
      Empty.absurd({Held{a0, a1, a2, a3, a4, a5, a6} == Tray{b0, b1, b2, b3, b4, b5} : Cell}, M.clash(ok))
    case Held{a0, a1, a2, a3, a4, a5, a6} Still{}:
      Empty.absurd({Held{a0, a1, a2, a3, a4, a5, a6} == Still{} : Cell}, M.clash(ok))
    case Lanes{a0, a1, a2, a3, a4} Belt{b0, b1, b2}:
      Empty.absurd({Lanes{a0, a1, a2, a3, a4} == Belt{b0, b1, b2} : Cell}, M.clash(ok))
    case Lanes{a0, a1, a2, a3, a4} Smelt{b0, b1, b2, b3, b4}:
      Empty.absurd({Lanes{a0, a1, a2, a3, a4} == Smelt{b0, b1, b2, b3, b4} : Cell}, M.clash(ok))
    case Lanes{a0, a1, a2, a3, a4} Held{b0, b1, b2, b3, b4, b5, b6}:
      Empty.absurd({Lanes{a0, a1, a2, a3, a4} == Held{b0, b1, b2, b3, b4, b5, b6} : Cell}, M.clash(ok))
    case Lanes{+a0, +a1, +a2, +a3, +a4} Lanes{+b0, +b1, +b2, +b3, +b4}:
      s0 = M.left(M.same_bool(a0, b0), same_parcels(a1, b1) && (same_parcels(a2, b2) && (same_parcels(a3, b3) && (same_parcels(a4, b4)))), ok)
      +r0 = M.right(M.same_bool(a0, b0), same_parcels(a1, b1) && (same_parcels(a2, b2) && (same_parcels(a3, b3) && (same_parcels(a4, b4)))), ok)
      s1 = M.left(same_parcels(a1, b1), same_parcels(a2, b2) && (same_parcels(a3, b3) && (same_parcels(a4, b4))), r0)
      +r1 = M.right(same_parcels(a1, b1), same_parcels(a2, b2) && (same_parcels(a3, b3) && (same_parcels(a4, b4))), r0)
      s2 = M.left(same_parcels(a2, b2), same_parcels(a3, b3) && (same_parcels(a4, b4)), r1)
      +r2 = M.right(same_parcels(a2, b2), same_parcels(a3, b3) && (same_parcels(a4, b4)), r1)
      s3 = M.left(same_parcels(a3, b3), same_parcels(a4, b4), r2)
      r3 = M.right(same_parcels(a3, b3), same_parcels(a4, b4), r2)
      %M.bool_sound(a0, b0, s0) : {Lanes{a0, a1, a2, a3, a4} == Lanes{_, b1, b2, b3, b4} : Cell}
      %parcels_sound(a1, b1, s1) : {Lanes{a0, a1, a2, a3, a4} == Lanes{a0, _, b2, b3, b4} : Cell}
      %parcels_sound(a2, b2, s2) : {Lanes{a0, a1, a2, a3, a4} == Lanes{a0, a1, _, b3, b4} : Cell}
      %parcels_sound(a3, b3, s3) : {Lanes{a0, a1, a2, a3, a4} == Lanes{a0, a1, a2, _, b4} : Cell}
      %parcels_sound(a4, b4, r3) : {Lanes{a0, a1, a2, a3, a4} == Lanes{a0, a1, a2, a3, _} : Cell}
      {==}
    case Lanes{a0, a1, a2, a3, a4} Stock{b0, b1, b2, b3, b4, b5, b6, b7}:
      Empty.absurd({Lanes{a0, a1, a2, a3, a4} == Stock{b0, b1, b2, b3, b4, b5, b6, b7} : Cell}, M.clash(ok))
    case Lanes{a0, a1, a2, a3, a4} Flips{b0, b1, b2, b3}:
      Empty.absurd({Lanes{a0, a1, a2, a3, a4} == Flips{b0, b1, b2, b3} : Cell}, M.clash(ok))
    case Lanes{a0, a1, a2, a3, a4} Lift{b0, b1, b2}:
      Empty.absurd({Lanes{a0, a1, a2, a3, a4} == Lift{b0, b1, b2} : Cell}, M.clash(ok))
    case Lanes{a0, a1, a2, a3, a4} Tray{b0, b1, b2, b3, b4, b5}:
      Empty.absurd({Lanes{a0, a1, a2, a3, a4} == Tray{b0, b1, b2, b3, b4, b5} : Cell}, M.clash(ok))
    case Lanes{a0, a1, a2, a3, a4} Still{}:
      Empty.absurd({Lanes{a0, a1, a2, a3, a4} == Still{} : Cell}, M.clash(ok))
    case Stock{a0, a1, a2, a3, a4, a5, a6, a7} Belt{b0, b1, b2}:
      Empty.absurd({Stock{a0, a1, a2, a3, a4, a5, a6, a7} == Belt{b0, b1, b2} : Cell}, M.clash(ok))
    case Stock{a0, a1, a2, a3, a4, a5, a6, a7} Smelt{b0, b1, b2, b3, b4}:
      Empty.absurd({Stock{a0, a1, a2, a3, a4, a5, a6, a7} == Smelt{b0, b1, b2, b3, b4} : Cell}, M.clash(ok))
    case Stock{a0, a1, a2, a3, a4, a5, a6, a7} Held{b0, b1, b2, b3, b4, b5, b6}:
      Empty.absurd({Stock{a0, a1, a2, a3, a4, a5, a6, a7} == Held{b0, b1, b2, b3, b4, b5, b6} : Cell}, M.clash(ok))
    case Stock{a0, a1, a2, a3, a4, a5, a6, a7} Lanes{b0, b1, b2, b3, b4}:
      Empty.absurd({Stock{a0, a1, a2, a3, a4, a5, a6, a7} == Lanes{b0, b1, b2, b3, b4} : Cell}, M.clash(ok))
    case Stock{+a0, +a1, +a2, +a3, +a4, +a5, +a6, +a7} Stock{+b0, +b1, +b2, +b3, +b4, +b5, +b6, +b7}:
      s0 = M.left(Nat.is_eq(a0, b0), Nat.is_eq(a1, b1) && (Nat.is_eq(a2, b2) && (M.same_item(a3, b3) && (Nat.is_eq(a4, b4) && (same_parcels(a5, b5) && (Nat.is_eq(a6, b6) && (M.same_bool(a7, b7))))))), ok)
      +r0 = M.right(Nat.is_eq(a0, b0), Nat.is_eq(a1, b1) && (Nat.is_eq(a2, b2) && (M.same_item(a3, b3) && (Nat.is_eq(a4, b4) && (same_parcels(a5, b5) && (Nat.is_eq(a6, b6) && (M.same_bool(a7, b7))))))), ok)
      s1 = M.left(Nat.is_eq(a1, b1), Nat.is_eq(a2, b2) && (M.same_item(a3, b3) && (Nat.is_eq(a4, b4) && (same_parcels(a5, b5) && (Nat.is_eq(a6, b6) && (M.same_bool(a7, b7)))))), r0)
      +r1 = M.right(Nat.is_eq(a1, b1), Nat.is_eq(a2, b2) && (M.same_item(a3, b3) && (Nat.is_eq(a4, b4) && (same_parcels(a5, b5) && (Nat.is_eq(a6, b6) && (M.same_bool(a7, b7)))))), r0)
      s2 = M.left(Nat.is_eq(a2, b2), M.same_item(a3, b3) && (Nat.is_eq(a4, b4) && (same_parcels(a5, b5) && (Nat.is_eq(a6, b6) && (M.same_bool(a7, b7))))), r1)
      +r2 = M.right(Nat.is_eq(a2, b2), M.same_item(a3, b3) && (Nat.is_eq(a4, b4) && (same_parcels(a5, b5) && (Nat.is_eq(a6, b6) && (M.same_bool(a7, b7))))), r1)
      s3 = M.left(M.same_item(a3, b3), Nat.is_eq(a4, b4) && (same_parcels(a5, b5) && (Nat.is_eq(a6, b6) && (M.same_bool(a7, b7)))), r2)
      +r3 = M.right(M.same_item(a3, b3), Nat.is_eq(a4, b4) && (same_parcels(a5, b5) && (Nat.is_eq(a6, b6) && (M.same_bool(a7, b7)))), r2)
      s4 = M.left(Nat.is_eq(a4, b4), same_parcels(a5, b5) && (Nat.is_eq(a6, b6) && (M.same_bool(a7, b7))), r3)
      +r4 = M.right(Nat.is_eq(a4, b4), same_parcels(a5, b5) && (Nat.is_eq(a6, b6) && (M.same_bool(a7, b7))), r3)
      s5 = M.left(same_parcels(a5, b5), Nat.is_eq(a6, b6) && (M.same_bool(a7, b7)), r4)
      +r5 = M.right(same_parcels(a5, b5), Nat.is_eq(a6, b6) && (M.same_bool(a7, b7)), r4)
      s6 = M.left(Nat.is_eq(a6, b6), M.same_bool(a7, b7), r5)
      r6 = M.right(Nat.is_eq(a6, b6), M.same_bool(a7, b7), r5)
      %M.nat_sound(a0, b0, s0) : {Stock{a0, a1, a2, a3, a4, a5, a6, a7} == Stock{_, b1, b2, b3, b4, b5, b6, b7} : Cell}
      %M.nat_sound(a1, b1, s1) : {Stock{a0, a1, a2, a3, a4, a5, a6, a7} == Stock{a0, _, b2, b3, b4, b5, b6, b7} : Cell}
      %M.nat_sound(a2, b2, s2) : {Stock{a0, a1, a2, a3, a4, a5, a6, a7} == Stock{a0, a1, _, b3, b4, b5, b6, b7} : Cell}
      %M.item_sound(a3, b3, s3) : {Stock{a0, a1, a2, a3, a4, a5, a6, a7} == Stock{a0, a1, a2, _, b4, b5, b6, b7} : Cell}
      %M.nat_sound(a4, b4, s4) : {Stock{a0, a1, a2, a3, a4, a5, a6, a7} == Stock{a0, a1, a2, a3, _, b5, b6, b7} : Cell}
      %parcels_sound(a5, b5, s5) : {Stock{a0, a1, a2, a3, a4, a5, a6, a7} == Stock{a0, a1, a2, a3, a4, _, b6, b7} : Cell}
      %M.nat_sound(a6, b6, s6) : {Stock{a0, a1, a2, a3, a4, a5, a6, a7} == Stock{a0, a1, a2, a3, a4, a5, _, b7} : Cell}
      %M.bool_sound(a7, b7, r6) : {Stock{a0, a1, a2, a3, a4, a5, a6, a7} == Stock{a0, a1, a2, a3, a4, a5, a6, _} : Cell}
      {==}
    case Stock{a0, a1, a2, a3, a4, a5, a6, a7} Flips{b0, b1, b2, b3}:
      Empty.absurd({Stock{a0, a1, a2, a3, a4, a5, a6, a7} == Flips{b0, b1, b2, b3} : Cell}, M.clash(ok))
    case Stock{a0, a1, a2, a3, a4, a5, a6, a7} Lift{b0, b1, b2}:
      Empty.absurd({Stock{a0, a1, a2, a3, a4, a5, a6, a7} == Lift{b0, b1, b2} : Cell}, M.clash(ok))
    case Stock{a0, a1, a2, a3, a4, a5, a6, a7} Tray{b0, b1, b2, b3, b4, b5}:
      Empty.absurd({Stock{a0, a1, a2, a3, a4, a5, a6, a7} == Tray{b0, b1, b2, b3, b4, b5} : Cell}, M.clash(ok))
    case Stock{a0, a1, a2, a3, a4, a5, a6, a7} Still{}:
      Empty.absurd({Stock{a0, a1, a2, a3, a4, a5, a6, a7} == Still{} : Cell}, M.clash(ok))
    case Flips{a0, a1, a2, a3} Belt{b0, b1, b2}:
      Empty.absurd({Flips{a0, a1, a2, a3} == Belt{b0, b1, b2} : Cell}, M.clash(ok))
    case Flips{a0, a1, a2, a3} Smelt{b0, b1, b2, b3, b4}:
      Empty.absurd({Flips{a0, a1, a2, a3} == Smelt{b0, b1, b2, b3, b4} : Cell}, M.clash(ok))
    case Flips{a0, a1, a2, a3} Held{b0, b1, b2, b3, b4, b5, b6}:
      Empty.absurd({Flips{a0, a1, a2, a3} == Held{b0, b1, b2, b3, b4, b5, b6} : Cell}, M.clash(ok))
    case Flips{a0, a1, a2, a3} Lanes{b0, b1, b2, b3, b4}:
      Empty.absurd({Flips{a0, a1, a2, a3} == Lanes{b0, b1, b2, b3, b4} : Cell}, M.clash(ok))
    case Flips{a0, a1, a2, a3} Stock{b0, b1, b2, b3, b4, b5, b6, b7}:
      Empty.absurd({Flips{a0, a1, a2, a3} == Stock{b0, b1, b2, b3, b4, b5, b6, b7} : Cell}, M.clash(ok))
    case Flips{+a0, +a1, +a2, +a3} Flips{+b0, +b1, +b2, +b3}:
      s0 = M.left(M.same_bool(a0, b0), M.same_bool(a1, b1) && (M.same_bool(a2, b2) && (M.same_bool(a3, b3))), ok)
      +r0 = M.right(M.same_bool(a0, b0), M.same_bool(a1, b1) && (M.same_bool(a2, b2) && (M.same_bool(a3, b3))), ok)
      s1 = M.left(M.same_bool(a1, b1), M.same_bool(a2, b2) && (M.same_bool(a3, b3)), r0)
      +r1 = M.right(M.same_bool(a1, b1), M.same_bool(a2, b2) && (M.same_bool(a3, b3)), r0)
      s2 = M.left(M.same_bool(a2, b2), M.same_bool(a3, b3), r1)
      r2 = M.right(M.same_bool(a2, b2), M.same_bool(a3, b3), r1)
      %M.bool_sound(a0, b0, s0) : {Flips{a0, a1, a2, a3} == Flips{_, b1, b2, b3} : Cell}
      %M.bool_sound(a1, b1, s1) : {Flips{a0, a1, a2, a3} == Flips{a0, _, b2, b3} : Cell}
      %M.bool_sound(a2, b2, s2) : {Flips{a0, a1, a2, a3} == Flips{a0, a1, _, b3} : Cell}
      %M.bool_sound(a3, b3, r2) : {Flips{a0, a1, a2, a3} == Flips{a0, a1, a2, _} : Cell}
      {==}
    case Flips{a0, a1, a2, a3} Lift{b0, b1, b2}:
      Empty.absurd({Flips{a0, a1, a2, a3} == Lift{b0, b1, b2} : Cell}, M.clash(ok))
    case Flips{a0, a1, a2, a3} Tray{b0, b1, b2, b3, b4, b5}:
      Empty.absurd({Flips{a0, a1, a2, a3} == Tray{b0, b1, b2, b3, b4, b5} : Cell}, M.clash(ok))
    case Flips{a0, a1, a2, a3} Still{}:
      Empty.absurd({Flips{a0, a1, a2, a3} == Still{} : Cell}, M.clash(ok))
    case Lift{a0, a1, a2} Belt{b0, b1, b2}:
      Empty.absurd({Lift{a0, a1, a2} == Belt{b0, b1, b2} : Cell}, M.clash(ok))
    case Lift{a0, a1, a2} Smelt{b0, b1, b2, b3, b4}:
      Empty.absurd({Lift{a0, a1, a2} == Smelt{b0, b1, b2, b3, b4} : Cell}, M.clash(ok))
    case Lift{a0, a1, a2} Held{b0, b1, b2, b3, b4, b5, b6}:
      Empty.absurd({Lift{a0, a1, a2} == Held{b0, b1, b2, b3, b4, b5, b6} : Cell}, M.clash(ok))
    case Lift{a0, a1, a2} Lanes{b0, b1, b2, b3, b4}:
      Empty.absurd({Lift{a0, a1, a2} == Lanes{b0, b1, b2, b3, b4} : Cell}, M.clash(ok))
    case Lift{a0, a1, a2} Stock{b0, b1, b2, b3, b4, b5, b6, b7}:
      Empty.absurd({Lift{a0, a1, a2} == Stock{b0, b1, b2, b3, b4, b5, b6, b7} : Cell}, M.clash(ok))
    case Lift{a0, a1, a2} Flips{b0, b1, b2, b3}:
      Empty.absurd({Lift{a0, a1, a2} == Flips{b0, b1, b2, b3} : Cell}, M.clash(ok))
    case Lift{+a0, +a1, +a2} Lift{+b0, +b1, +b2}:
      s0 = M.left(U32.is_eq(a0, b0), M.same_item(a1, b1) && (same_partners(a2, b2)), ok)
      +r0 = M.right(U32.is_eq(a0, b0), M.same_item(a1, b1) && (same_partners(a2, b2)), ok)
      s1 = M.left(M.same_item(a1, b1), same_partners(a2, b2), r0)
      r1 = M.right(M.same_item(a1, b1), same_partners(a2, b2), r0)
      %M.u32_sound(a0, b0, s0) : {Lift{a0, a1, a2} == Lift{_, b1, b2} : Cell}
      %M.item_sound(a1, b1, s1) : {Lift{a0, a1, a2} == Lift{a0, _, b2} : Cell}
      %partners_sound(a2, b2, r1) : {Lift{a0, a1, a2} == Lift{a0, a1, _} : Cell}
      {==}
    case Lift{a0, a1, a2} Tray{b0, b1, b2, b3, b4, b5}:
      Empty.absurd({Lift{a0, a1, a2} == Tray{b0, b1, b2, b3, b4, b5} : Cell}, M.clash(ok))
    case Lift{a0, a1, a2} Still{}:
      Empty.absurd({Lift{a0, a1, a2} == Still{} : Cell}, M.clash(ok))
    case Tray{a0, a1, a2, a3, a4, a5} Belt{b0, b1, b2}:
      Empty.absurd({Tray{a0, a1, a2, a3, a4, a5} == Belt{b0, b1, b2} : Cell}, M.clash(ok))
    case Tray{a0, a1, a2, a3, a4, a5} Smelt{b0, b1, b2, b3, b4}:
      Empty.absurd({Tray{a0, a1, a2, a3, a4, a5} == Smelt{b0, b1, b2, b3, b4} : Cell}, M.clash(ok))
    case Tray{a0, a1, a2, a3, a4, a5} Held{b0, b1, b2, b3, b4, b5, b6}:
      Empty.absurd({Tray{a0, a1, a2, a3, a4, a5} == Held{b0, b1, b2, b3, b4, b5, b6} : Cell}, M.clash(ok))
    case Tray{a0, a1, a2, a3, a4, a5} Lanes{b0, b1, b2, b3, b4}:
      Empty.absurd({Tray{a0, a1, a2, a3, a4, a5} == Lanes{b0, b1, b2, b3, b4} : Cell}, M.clash(ok))
    case Tray{a0, a1, a2, a3, a4, a5} Stock{b0, b1, b2, b3, b4, b5, b6, b7}:
      Empty.absurd({Tray{a0, a1, a2, a3, a4, a5} == Stock{b0, b1, b2, b3, b4, b5, b6, b7} : Cell}, M.clash(ok))
    case Tray{a0, a1, a2, a3, a4, a5} Flips{b0, b1, b2, b3}:
      Empty.absurd({Tray{a0, a1, a2, a3, a4, a5} == Flips{b0, b1, b2, b3} : Cell}, M.clash(ok))
    case Tray{a0, a1, a2, a3, a4, a5} Lift{b0, b1, b2}:
      Empty.absurd({Tray{a0, a1, a2, a3, a4, a5} == Lift{b0, b1, b2} : Cell}, M.clash(ok))
    case Tray{+a0, +a1, +a2, +a3, +a4, +a5} Tray{+b0, +b1, +b2, +b3, +b4, +b5}:
      s0 = M.left(same_held(a0, b0), Nat.is_eq(a1, b1) && (M.same_bool(a2, b2) && (Nat.is_eq(a3, b3) && (Nat.is_eq(a4, b4) && (Nat.is_eq(a5, b5))))), ok)
      +r0 = M.right(same_held(a0, b0), Nat.is_eq(a1, b1) && (M.same_bool(a2, b2) && (Nat.is_eq(a3, b3) && (Nat.is_eq(a4, b4) && (Nat.is_eq(a5, b5))))), ok)
      s1 = M.left(Nat.is_eq(a1, b1), M.same_bool(a2, b2) && (Nat.is_eq(a3, b3) && (Nat.is_eq(a4, b4) && (Nat.is_eq(a5, b5)))), r0)
      +r1 = M.right(Nat.is_eq(a1, b1), M.same_bool(a2, b2) && (Nat.is_eq(a3, b3) && (Nat.is_eq(a4, b4) && (Nat.is_eq(a5, b5)))), r0)
      s2 = M.left(M.same_bool(a2, b2), Nat.is_eq(a3, b3) && (Nat.is_eq(a4, b4) && (Nat.is_eq(a5, b5))), r1)
      +r2 = M.right(M.same_bool(a2, b2), Nat.is_eq(a3, b3) && (Nat.is_eq(a4, b4) && (Nat.is_eq(a5, b5))), r1)
      s3 = M.left(Nat.is_eq(a3, b3), Nat.is_eq(a4, b4) && (Nat.is_eq(a5, b5)), r2)
      +r3 = M.right(Nat.is_eq(a3, b3), Nat.is_eq(a4, b4) && (Nat.is_eq(a5, b5)), r2)
      s4 = M.left(Nat.is_eq(a4, b4), Nat.is_eq(a5, b5), r3)
      r4 = M.right(Nat.is_eq(a4, b4), Nat.is_eq(a5, b5), r3)
      %held_sound(a0, b0, s0) : {Tray{a0, a1, a2, a3, a4, a5} == Tray{_, b1, b2, b3, b4, b5} : Cell}
      %M.nat_sound(a1, b1, s1) : {Tray{a0, a1, a2, a3, a4, a5} == Tray{a0, _, b2, b3, b4, b5} : Cell}
      %M.bool_sound(a2, b2, s2) : {Tray{a0, a1, a2, a3, a4, a5} == Tray{a0, a1, _, b3, b4, b5} : Cell}
      %M.nat_sound(a3, b3, s3) : {Tray{a0, a1, a2, a3, a4, a5} == Tray{a0, a1, a2, _, b4, b5} : Cell}
      %M.nat_sound(a4, b4, s4) : {Tray{a0, a1, a2, a3, a4, a5} == Tray{a0, a1, a2, a3, _, b5} : Cell}
      %M.nat_sound(a5, b5, r4) : {Tray{a0, a1, a2, a3, a4, a5} == Tray{a0, a1, a2, a3, a4, _} : Cell}
      {==}
    case Tray{a0, a1, a2, a3, a4, a5} Still{}:
      Empty.absurd({Tray{a0, a1, a2, a3, a4, a5} == Still{} : Cell}, M.clash(ok))
    case Still{} Belt{b0, b1, b2}:
      Empty.absurd({Still{} == Belt{b0, b1, b2} : Cell}, M.clash(ok))
    case Still{} Smelt{b0, b1, b2, b3, b4}:
      Empty.absurd({Still{} == Smelt{b0, b1, b2, b3, b4} : Cell}, M.clash(ok))
    case Still{} Held{b0, b1, b2, b3, b4, b5, b6}:
      Empty.absurd({Still{} == Held{b0, b1, b2, b3, b4, b5, b6} : Cell}, M.clash(ok))
    case Still{} Lanes{b0, b1, b2, b3, b4}:
      Empty.absurd({Still{} == Lanes{b0, b1, b2, b3, b4} : Cell}, M.clash(ok))
    case Still{} Stock{b0, b1, b2, b3, b4, b5, b6, b7}:
      Empty.absurd({Still{} == Stock{b0, b1, b2, b3, b4, b5, b6, b7} : Cell}, M.clash(ok))
    case Still{} Flips{b0, b1, b2, b3}:
      Empty.absurd({Still{} == Flips{b0, b1, b2, b3} : Cell}, M.clash(ok))
    case Still{} Lift{b0, b1, b2}:
      Empty.absurd({Still{} == Lift{b0, b1, b2} : Cell}, M.clash(ok))
    case Still{} Tray{b0, b1, b2, b3, b4, b5}:
      Empty.absurd({Still{} == Tray{b0, b1, b2, b3, b4, b5} : Cell}, M.clash(ok))
    case Still{} Still{}:
      {==}

def cell_same(x: Cell) -> M.Yes(same_cell(x, x)):
  match x:
    case Belt{+a0, +a1, +a2}:
      M.joined(M.same_load(a0, a0), U32.is_eq(a1, a1) && (Nat.is_eq(a2, a2)), M.load_same(a0), M.joined(U32.is_eq(a1, a1), Nat.is_eq(a2, a2), M.u32_same(a1), M.nat_same(a2)))
    case Smelt{+a0, +a1, +a2, +a3, +a4}:
      M.joined(Nat.is_eq(a0, a0), Nat.is_eq(a1, a1) && (Nat.is_eq(a2, a2) && (U32.is_eq(a3, a3) && (Nat.is_eq(a4, a4)))), M.nat_same(a0), M.joined(Nat.is_eq(a1, a1), Nat.is_eq(a2, a2) && (U32.is_eq(a3, a3) && (Nat.is_eq(a4, a4))), M.nat_same(a1), M.joined(Nat.is_eq(a2, a2), U32.is_eq(a3, a3) && (Nat.is_eq(a4, a4)), M.nat_same(a2), M.joined(U32.is_eq(a3, a3), Nat.is_eq(a4, a4), M.u32_same(a3), M.nat_same(a4)))))
    case Held{+a0, +a1, +a2, +a3, +a4, +a5, +a6}:
      M.joined(same_held(a0, a0), Nat.is_eq(a1, a1) && (M.same_bool(a2, a2) && (Nat.is_eq(a3, a3) && (Nat.is_eq(a4, a4) && (Nat.is_eq(a5, a5) && (Nat.is_eq(a6, a6)))))), held_same(a0), M.joined(Nat.is_eq(a1, a1), M.same_bool(a2, a2) && (Nat.is_eq(a3, a3) && (Nat.is_eq(a4, a4) && (Nat.is_eq(a5, a5) && (Nat.is_eq(a6, a6))))), M.nat_same(a1), M.joined(M.same_bool(a2, a2), Nat.is_eq(a3, a3) && (Nat.is_eq(a4, a4) && (Nat.is_eq(a5, a5) && (Nat.is_eq(a6, a6)))), M.bool_same(a2), M.joined(Nat.is_eq(a3, a3), Nat.is_eq(a4, a4) && (Nat.is_eq(a5, a5) && (Nat.is_eq(a6, a6))), M.nat_same(a3), M.joined(Nat.is_eq(a4, a4), Nat.is_eq(a5, a5) && (Nat.is_eq(a6, a6)), M.nat_same(a4), M.joined(Nat.is_eq(a5, a5), Nat.is_eq(a6, a6), M.nat_same(a5), M.nat_same(a6)))))))
    case Lanes{+a0, +a1, +a2, +a3, +a4}:
      M.joined(M.same_bool(a0, a0), same_parcels(a1, a1) && (same_parcels(a2, a2) && (same_parcels(a3, a3) && (same_parcels(a4, a4)))), M.bool_same(a0), M.joined(same_parcels(a1, a1), same_parcels(a2, a2) && (same_parcels(a3, a3) && (same_parcels(a4, a4))), parcels_same(a1), M.joined(same_parcels(a2, a2), same_parcels(a3, a3) && (same_parcels(a4, a4)), parcels_same(a2), M.joined(same_parcels(a3, a3), same_parcels(a4, a4), parcels_same(a3), parcels_same(a4)))))
    case Stock{+a0, +a1, +a2, +a3, +a4, +a5, +a6, +a7}:
      M.joined(Nat.is_eq(a0, a0), Nat.is_eq(a1, a1) && (Nat.is_eq(a2, a2) && (M.same_item(a3, a3) && (Nat.is_eq(a4, a4) && (same_parcels(a5, a5) && (Nat.is_eq(a6, a6) && (M.same_bool(a7, a7))))))), M.nat_same(a0), M.joined(Nat.is_eq(a1, a1), Nat.is_eq(a2, a2) && (M.same_item(a3, a3) && (Nat.is_eq(a4, a4) && (same_parcels(a5, a5) && (Nat.is_eq(a6, a6) && (M.same_bool(a7, a7)))))), M.nat_same(a1), M.joined(Nat.is_eq(a2, a2), M.same_item(a3, a3) && (Nat.is_eq(a4, a4) && (same_parcels(a5, a5) && (Nat.is_eq(a6, a6) && (M.same_bool(a7, a7))))), M.nat_same(a2), M.joined(M.same_item(a3, a3), Nat.is_eq(a4, a4) && (same_parcels(a5, a5) && (Nat.is_eq(a6, a6) && (M.same_bool(a7, a7)))), M.item_same(a3), M.joined(Nat.is_eq(a4, a4), same_parcels(a5, a5) && (Nat.is_eq(a6, a6) && (M.same_bool(a7, a7))), M.nat_same(a4), M.joined(same_parcels(a5, a5), Nat.is_eq(a6, a6) && (M.same_bool(a7, a7)), parcels_same(a5), M.joined(Nat.is_eq(a6, a6), M.same_bool(a7, a7), M.nat_same(a6), M.bool_same(a7))))))))
    case Flips{+a0, +a1, +a2, +a3}:
      M.joined(M.same_bool(a0, a0), M.same_bool(a1, a1) && (M.same_bool(a2, a2) && (M.same_bool(a3, a3))), M.bool_same(a0), M.joined(M.same_bool(a1, a1), M.same_bool(a2, a2) && (M.same_bool(a3, a3)), M.bool_same(a1), M.joined(M.same_bool(a2, a2), M.same_bool(a3, a3), M.bool_same(a2), M.bool_same(a3))))
    case Lift{+a0, +a1, +a2}:
      M.joined(U32.is_eq(a0, a0), M.same_item(a1, a1) && (same_partners(a2, a2)), M.u32_same(a0), M.joined(M.same_item(a1, a1), same_partners(a2, a2), M.item_same(a1), partners_same(a2)))
    case Tray{+a0, +a1, +a2, +a3, +a4, +a5}:
      M.joined(same_held(a0, a0), Nat.is_eq(a1, a1) && (M.same_bool(a2, a2) && (Nat.is_eq(a3, a3) && (Nat.is_eq(a4, a4) && (Nat.is_eq(a5, a5))))), held_same(a0), M.joined(Nat.is_eq(a1, a1), M.same_bool(a2, a2) && (Nat.is_eq(a3, a3) && (Nat.is_eq(a4, a4) && (Nat.is_eq(a5, a5)))), M.nat_same(a1), M.joined(M.same_bool(a2, a2), Nat.is_eq(a3, a3) && (Nat.is_eq(a4, a4) && (Nat.is_eq(a5, a5))), M.bool_same(a2), M.joined(Nat.is_eq(a3, a3), Nat.is_eq(a4, a4) && (Nat.is_eq(a5, a5)), M.nat_same(a3), M.joined(Nat.is_eq(a4, a4), Nat.is_eq(a5, a5), M.nat_same(a4), M.nat_same(a5))))))
    case Still{}:
      {==}

def same_cells(x: +List<Cell>, y: +List<Cell>) -> Bool:
  match x y:
    case Nil{} Nil{}:
      True{}
    case Con{a, b} Con{u, v}:
      same_cell(a, u) && same_cells(b, v)
    case _ _:
      False{}

def cells_sound(x: +List<Cell>, y: +List<Cell>, +ok: M.Yes(same_cells(x, y))) -> {x == y : +List<Cell>}:
  match x y:
    case Nil{} Nil{}:
      {==}
    case Nil{} Con{u, v}:
      Empty.absurd({Nil{} == Con{u, v} : +List<Cell>}, M.clash(ok))
    case Con{a, b} Nil{}:
      Empty.absurd({Con{a, b} == Nil{} : +List<Cell>}, M.clash(ok))
    case Con{+a, +b} Con{+u, +v}:
      s0 = M.left(same_cell(a, u), same_cells(b, v), ok)
      r0 = M.right(same_cell(a, u), same_cells(b, v), ok)
      %cell_sound(a, u, s0) : {Con{a, b} == Con{_, v} : +List<Cell>}
      %cells_sound(b, v, r0) : {Con{a, b} == Con{a, _} : +List<Cell>}
      {==}

def cells_same(x: +List<Cell>) -> M.Yes(same_cells(x, x)):
  match x:
    case Nil{}:
      {==}
    case Con{+a, +b}:
      M.joined(same_cell(a, a), same_cells(b, b), cell_same(a), cells_same(b))

def same_state(x: State, y: State) -> Bool:
  match x y:
    case State{a0, a1, a2, a3, a4, a5} State{b0, b1, b2, b3, b4, b5}:
      same_cells(a0, b0) && (M.same_nats(a1, b1) && (M.same_nats(a2, b2) && (Nat.is_eq(a3, b3) && (M.same_bool(a4, b4) && (M.same_bool(a5, b5))))))

def state_sound(x: State, y: State, +ok: M.Yes(same_state(x, y))) -> {x == y : State}:
  match x y:
    case State{+a0, +a1, +a2, +a3, +a4, +a5} State{+b0, +b1, +b2, +b3, +b4, +b5}:
      s0 = M.left(same_cells(a0, b0), M.same_nats(a1, b1) && (M.same_nats(a2, b2) && (Nat.is_eq(a3, b3) && (M.same_bool(a4, b4) && (M.same_bool(a5, b5))))), ok)
      +r0 = M.right(same_cells(a0, b0), M.same_nats(a1, b1) && (M.same_nats(a2, b2) && (Nat.is_eq(a3, b3) && (M.same_bool(a4, b4) && (M.same_bool(a5, b5))))), ok)
      s1 = M.left(M.same_nats(a1, b1), M.same_nats(a2, b2) && (Nat.is_eq(a3, b3) && (M.same_bool(a4, b4) && (M.same_bool(a5, b5)))), r0)
      +r1 = M.right(M.same_nats(a1, b1), M.same_nats(a2, b2) && (Nat.is_eq(a3, b3) && (M.same_bool(a4, b4) && (M.same_bool(a5, b5)))), r0)
      s2 = M.left(M.same_nats(a2, b2), Nat.is_eq(a3, b3) && (M.same_bool(a4, b4) && (M.same_bool(a5, b5))), r1)
      +r2 = M.right(M.same_nats(a2, b2), Nat.is_eq(a3, b3) && (M.same_bool(a4, b4) && (M.same_bool(a5, b5))), r1)
      s3 = M.left(Nat.is_eq(a3, b3), M.same_bool(a4, b4) && (M.same_bool(a5, b5)), r2)
      +r3 = M.right(Nat.is_eq(a3, b3), M.same_bool(a4, b4) && (M.same_bool(a5, b5)), r2)
      s4 = M.left(M.same_bool(a4, b4), M.same_bool(a5, b5), r3)
      r4 = M.right(M.same_bool(a4, b4), M.same_bool(a5, b5), r3)
      %cells_sound(a0, b0, s0) : {State{a0, a1, a2, a3, a4, a5} == State{_, b1, b2, b3, b4, b5} : State}
      %M.nats_sound(a1, b1, s1) : {State{a0, a1, a2, a3, a4, a5} == State{a0, _, b2, b3, b4, b5} : State}
      %M.nats_sound(a2, b2, s2) : {State{a0, a1, a2, a3, a4, a5} == State{a0, a1, _, b3, b4, b5} : State}
      %M.nat_sound(a3, b3, s3) : {State{a0, a1, a2, a3, a4, a5} == State{a0, a1, a2, _, b4, b5} : State}
      %M.bool_sound(a4, b4, s4) : {State{a0, a1, a2, a3, a4, a5} == State{a0, a1, a2, a3, _, b5} : State}
      %M.bool_sound(a5, b5, r4) : {State{a0, a1, a2, a3, a4, a5} == State{a0, a1, a2, a3, a4, _} : State}
      {==}

def state_same(x: State) -> M.Yes(same_state(x, x)):
  match x:
    case State{+a0, +a1, +a2, +a3, +a4, +a5}:
      M.joined(same_cells(a0, a0), M.same_nats(a1, a1) && (M.same_nats(a2, a2) && (Nat.is_eq(a3, a3) && (M.same_bool(a4, a4) && (M.same_bool(a5, a5))))), cells_same(a0), M.joined(M.same_nats(a1, a1), M.same_nats(a2, a2) && (Nat.is_eq(a3, a3) && (M.same_bool(a4, a4) && (M.same_bool(a5, a5)))), M.nats_same(a1), M.joined(M.same_nats(a2, a2), Nat.is_eq(a3, a3) && (M.same_bool(a4, a4) && (M.same_bool(a5, a5))), M.nats_same(a2), M.joined(Nat.is_eq(a3, a3), M.same_bool(a4, a4) && (M.same_bool(a5, a5)), M.nat_same(a3), M.joined(M.same_bool(a4, a4), M.same_bool(a5, a5), M.bool_same(a4), M.bool_same(a5))))))

def same_way(x: Way, y: Way) -> Bool:
  match x y:
    case Way{a0, a1} Way{b0, b1}:
      Nat.is_eq(a0, b0) && (same_rot(a1, b1))

def way_sound(x: Way, y: Way, +ok: M.Yes(same_way(x, y))) -> {x == y : Way}:
  match x y:
    case Way{+a0, +a1} Way{+b0, +b1}:
      s0 = M.left(Nat.is_eq(a0, b0), same_rot(a1, b1), ok)
      r0 = M.right(Nat.is_eq(a0, b0), same_rot(a1, b1), ok)
      %M.nat_sound(a0, b0, s0) : {Way{a0, a1} == Way{_, b1} : Way}
      %rot_sound(a1, b1, r0) : {Way{a0, a1} == Way{a0, _} : Way}
      {==}

def way_same(x: Way) -> M.Yes(same_way(x, x)):
  match x:
    case Way{+a0, +a1}:
      M.joined(Nat.is_eq(a0, a0), same_rot(a1, a1), M.nat_same(a0), rot_same(a1))

def same_ways(x: +List<Way>, y: +List<Way>) -> Bool:
  match x y:
    case Nil{} Nil{}:
      True{}
    case Con{a, b} Con{u, v}:
      same_way(a, u) && same_ways(b, v)
    case _ _:
      False{}

def ways_sound(x: +List<Way>, y: +List<Way>, +ok: M.Yes(same_ways(x, y))) -> {x == y : +List<Way>}:
  match x y:
    case Nil{} Nil{}:
      {==}
    case Nil{} Con{u, v}:
      Empty.absurd({Nil{} == Con{u, v} : +List<Way>}, M.clash(ok))
    case Con{a, b} Nil{}:
      Empty.absurd({Con{a, b} == Nil{} : +List<Way>}, M.clash(ok))
    case Con{+a, +b} Con{+u, +v}:
      s0 = M.left(same_way(a, u), same_ways(b, v), ok)
      r0 = M.right(same_way(a, u), same_ways(b, v), ok)
      %way_sound(a, u, s0) : {Con{a, b} == Con{_, v} : +List<Way>}
      %ways_sound(b, v, r0) : {Con{a, b} == Con{a, _} : +List<Way>}
      {==}

def ways_same(x: +List<Way>) -> M.Yes(same_ways(x, x)):
  match x:
    case Nil{}:
      {==}
    case Con{+a, +b}:
      M.joined(same_way(a, a), same_ways(b, b), way_same(a), ways_same(b))

def same_link(x: Maybe<&2, Way>, y: Maybe<&2, Way>) -> Bool:
  match x y:
    case None{} None{}:
      True{}
    case Some{a0} Some{b0}:
      same_way(a0, b0)
    case _ _:
      False{}

def link_sound(x: Maybe<&2, Way>, y: Maybe<&2, Way>, +ok: M.Yes(same_link(x, y))) -> {x == y : Maybe<&2, Way>}:
  match x y:
    case None{} None{}:
      {==}
    case None{} Some{b0}:
      Empty.absurd({None{} == Some{b0} : Maybe<&2, Way>}, M.clash(ok))
    case Some{a0} None{}:
      Empty.absurd({Some{a0} == None{} : Maybe<&2, Way>}, M.clash(ok))
    case Some{+a0} Some{+b0}:
      %way_sound(a0, b0, ok) : {Some{a0} == Some{_} : Maybe<&2, Way>}
      {==}

def link_same(x: Maybe<&2, Way>) -> M.Yes(same_link(x, x)):
  match x:
    case None{}:
      {==}
    case Some{+a0}:
      way_same(a0)

def same_four(x: Four, y: Four) -> Bool:
  match x y:
    case Four{a0, a1, a2, a3} Four{b0, b1, b2, b3}:
      M.same_port(a0, b0) && (M.same_port(a1, b1) && (M.same_port(a2, b2) && (M.same_port(a3, b3))))

def four_sound(x: Four, y: Four, +ok: M.Yes(same_four(x, y))) -> {x == y : Four}:
  match x y:
    case Four{+a0, +a1, +a2, +a3} Four{+b0, +b1, +b2, +b3}:
      s0 = M.left(M.same_port(a0, b0), M.same_port(a1, b1) && (M.same_port(a2, b2) && (M.same_port(a3, b3))), ok)
      +r0 = M.right(M.same_port(a0, b0), M.same_port(a1, b1) && (M.same_port(a2, b2) && (M.same_port(a3, b3))), ok)
      s1 = M.left(M.same_port(a1, b1), M.same_port(a2, b2) && (M.same_port(a3, b3)), r0)
      +r1 = M.right(M.same_port(a1, b1), M.same_port(a2, b2) && (M.same_port(a3, b3)), r0)
      s2 = M.left(M.same_port(a2, b2), M.same_port(a3, b3), r1)
      r2 = M.right(M.same_port(a2, b2), M.same_port(a3, b3), r1)
      %M.port_sound(a0, b0, s0) : {Four{a0, a1, a2, a3} == Four{_, b1, b2, b3} : Four}
      %M.port_sound(a1, b1, s1) : {Four{a0, a1, a2, a3} == Four{a0, _, b2, b3} : Four}
      %M.port_sound(a2, b2, s2) : {Four{a0, a1, a2, a3} == Four{a0, a1, _, b3} : Four}
      %M.port_sound(a3, b3, r2) : {Four{a0, a1, a2, a3} == Four{a0, a1, a2, _} : Four}
      {==}

def four_same(x: Four) -> M.Yes(same_four(x, x)):
  match x:
    case Four{+a0, +a1, +a2, +a3}:
      M.joined(M.same_port(a0, a0), M.same_port(a1, a1) && (M.same_port(a2, a2) && (M.same_port(a3, a3))), M.port_same(a0), M.joined(M.same_port(a1, a1), M.same_port(a2, a2) && (M.same_port(a3, a3)), M.port_same(a1), M.joined(M.same_port(a2, a2), M.same_port(a3, a3), M.port_same(a2), M.port_same(a3))))

def same_sides(x: Sides, y: Sides) -> Bool:
  match x y:
    case Sides{a0, a1, a2, a3} Sides{b0, b1, b2, b3}:
      M.same_bool(a0, b0) && (M.same_bool(a1, b1) && (M.same_bool(a2, b2) && (M.same_bool(a3, b3))))

def sides_sound(x: Sides, y: Sides, +ok: M.Yes(same_sides(x, y))) -> {x == y : Sides}:
  match x y:
    case Sides{+a0, +a1, +a2, +a3} Sides{+b0, +b1, +b2, +b3}:
      s0 = M.left(M.same_bool(a0, b0), M.same_bool(a1, b1) && (M.same_bool(a2, b2) && (M.same_bool(a3, b3))), ok)
      +r0 = M.right(M.same_bool(a0, b0), M.same_bool(a1, b1) && (M.same_bool(a2, b2) && (M.same_bool(a3, b3))), ok)
      s1 = M.left(M.same_bool(a1, b1), M.same_bool(a2, b2) && (M.same_bool(a3, b3)), r0)
      +r1 = M.right(M.same_bool(a1, b1), M.same_bool(a2, b2) && (M.same_bool(a3, b3)), r0)
      s2 = M.left(M.same_bool(a2, b2), M.same_bool(a3, b3), r1)
      r2 = M.right(M.same_bool(a2, b2), M.same_bool(a3, b3), r1)
      %M.bool_sound(a0, b0, s0) : {Sides{a0, a1, a2, a3} == Sides{_, b1, b2, b3} : Sides}
      %M.bool_sound(a1, b1, s1) : {Sides{a0, a1, a2, a3} == Sides{a0, _, b2, b3} : Sides}
      %M.bool_sound(a2, b2, s2) : {Sides{a0, a1, a2, a3} == Sides{a0, a1, _, b3} : Sides}
      %M.bool_sound(a3, b3, r2) : {Sides{a0, a1, a2, a3} == Sides{a0, a1, a2, _} : Sides}
      {==}

def sides_same(x: Sides) -> M.Yes(same_sides(x, x)):
  match x:
    case Sides{+a0, +a1, +a2, +a3}:
      M.joined(M.same_bool(a0, a0), M.same_bool(a1, a1) && (M.same_bool(a2, a2) && (M.same_bool(a3, a3))), M.bool_same(a0), M.joined(M.same_bool(a1, a1), M.same_bool(a2, a2) && (M.same_bool(a3, a3)), M.bool_same(a1), M.joined(M.same_bool(a2, a2), M.same_bool(a3, a3), M.bool_same(a2), M.bool_same(a3))))

def same_valve(x: Valve, y: Valve) -> Bool:
  match x y:
    case Sort{} Sort{}:
      True{}
    case Invert{} Invert{}:
      True{}
    case Over{} Over{}:
      True{}
    case Under{} Under{}:
      True{}
    case _ _:
      False{}

def valve_sound(x: Valve, y: Valve, +ok: M.Yes(same_valve(x, y))) -> {x == y : Valve}:
  match x y:
    case Sort{} Sort{}:
      {==}
    case Sort{} Invert{}:
      Empty.absurd({Sort{} == Invert{} : Valve}, M.clash(ok))
    case Sort{} Over{}:
      Empty.absurd({Sort{} == Over{} : Valve}, M.clash(ok))
    case Sort{} Under{}:
      Empty.absurd({Sort{} == Under{} : Valve}, M.clash(ok))
    case Invert{} Sort{}:
      Empty.absurd({Invert{} == Sort{} : Valve}, M.clash(ok))
    case Invert{} Invert{}:
      {==}
    case Invert{} Over{}:
      Empty.absurd({Invert{} == Over{} : Valve}, M.clash(ok))
    case Invert{} Under{}:
      Empty.absurd({Invert{} == Under{} : Valve}, M.clash(ok))
    case Over{} Sort{}:
      Empty.absurd({Over{} == Sort{} : Valve}, M.clash(ok))
    case Over{} Invert{}:
      Empty.absurd({Over{} == Invert{} : Valve}, M.clash(ok))
    case Over{} Over{}:
      {==}
    case Over{} Under{}:
      Empty.absurd({Over{} == Under{} : Valve}, M.clash(ok))
    case Under{} Sort{}:
      Empty.absurd({Under{} == Sort{} : Valve}, M.clash(ok))
    case Under{} Invert{}:
      Empty.absurd({Under{} == Invert{} : Valve}, M.clash(ok))
    case Under{} Over{}:
      Empty.absurd({Under{} == Over{} : Valve}, M.clash(ok))
    case Under{} Under{}:
      {==}

def valve_same(x: Valve) -> M.Yes(same_valve(x, x)):
  match x:
    case Sort{}:
      {==}
    case Invert{}:
      {==}
    case Over{}:
      {==}
    case Under{}:
      {==}

def same_dock(x: Dock, y: Dock) -> Bool:
  match x y:
    case Hauls{} Hauls{}:
      True{}
    case Loads{} Loads{}:
      True{}
    case Unloads{} Unloads{}:
      True{}
    case _ _:
      False{}

def dock_sound(x: Dock, y: Dock, +ok: M.Yes(same_dock(x, y))) -> {x == y : Dock}:
  match x y:
    case Hauls{} Hauls{}:
      {==}
    case Hauls{} Loads{}:
      Empty.absurd({Hauls{} == Loads{} : Dock}, M.clash(ok))
    case Hauls{} Unloads{}:
      Empty.absurd({Hauls{} == Unloads{} : Dock}, M.clash(ok))
    case Loads{} Hauls{}:
      Empty.absurd({Loads{} == Hauls{} : Dock}, M.clash(ok))
    case Loads{} Loads{}:
      {==}
    case Loads{} Unloads{}:
      Empty.absurd({Loads{} == Unloads{} : Dock}, M.clash(ok))
    case Unloads{} Hauls{}:
      Empty.absurd({Unloads{} == Hauls{} : Dock}, M.clash(ok))
    case Unloads{} Loads{}:
      Empty.absurd({Unloads{} == Loads{} : Dock}, M.clash(ok))
    case Unloads{} Unloads{}:
      {==}

def dock_same(x: Dock) -> M.Yes(same_dock(x, x)):
  match x:
    case Hauls{}:
      {==}
    case Loads{}:
      {==}
    case Unloads{}:
      {==}

def same_part(x: Part, y: Part) -> Bool:
  match x y:
    case Track{a0, a1, a2, a3, a4} Track{b0, b1, b2, b3, b4}:
      U32.is_eq(a0, b0) && (M.same_bool(a1, b1) && (same_rot(a2, b2) && (M.same_port(a3, b3) && (M.same_bool(a4, b4)))))
    case Oven{a0, a1, a2, a3} Oven{b0, b1, b2, b3}:
      M.same_bool(a0, b0) && (U32.is_eq(a1, b1) && (U32.is_eq(a2, b2) && (same_ways(a3, b3))))
    case Hub{a0} Hub{b0}:
      same_ways(a0, b0)
    case Cross{a0} Cross{b0}:
      same_four(a0, b0)
    case Span{a0, a1, a2, a3, a4} Span{b0, b1, b2, b3, b4}:
      M.same_bool(a0, b0) && (M.same_bool(a1, b1) && (same_link(a2, b2) && (same_sides(a3, b3) && (same_ways(a4, b4)))))
    case Gate{a0, a1, a2} Gate{b0, b1, b2}:
      same_valve(a0, b0) && (same_held(a1, b1) && (same_four(a2, b2)))
    case Lifter{a0, a1, a2} Lifter{b0, b1, b2}:
      same_held(a0, b0) && (U32.is_eq(a1, b1) && (U32.is_eq(a2, b2)))
    case Stack{a0, a1, a2} Stack{b0, b1, b2}:
      same_dock(a0, b0) && (M.same_port(a1, b1) && (same_ways(a2, b2)))
    case Sink{} Sink{}:
      True{}
    case Fixed{} Fixed{}:
      True{}
    case _ _:
      False{}

def part_sound(x: Part, y: Part, +ok: M.Yes(same_part(x, y))) -> {x == y : Part}:
  match x y:
    case Track{+a0, +a1, +a2, +a3, +a4} Track{+b0, +b1, +b2, +b3, +b4}:
      s0 = M.left(U32.is_eq(a0, b0), M.same_bool(a1, b1) && (same_rot(a2, b2) && (M.same_port(a3, b3) && (M.same_bool(a4, b4)))), ok)
      +r0 = M.right(U32.is_eq(a0, b0), M.same_bool(a1, b1) && (same_rot(a2, b2) && (M.same_port(a3, b3) && (M.same_bool(a4, b4)))), ok)
      s1 = M.left(M.same_bool(a1, b1), same_rot(a2, b2) && (M.same_port(a3, b3) && (M.same_bool(a4, b4))), r0)
      +r1 = M.right(M.same_bool(a1, b1), same_rot(a2, b2) && (M.same_port(a3, b3) && (M.same_bool(a4, b4))), r0)
      s2 = M.left(same_rot(a2, b2), M.same_port(a3, b3) && (M.same_bool(a4, b4)), r1)
      +r2 = M.right(same_rot(a2, b2), M.same_port(a3, b3) && (M.same_bool(a4, b4)), r1)
      s3 = M.left(M.same_port(a3, b3), M.same_bool(a4, b4), r2)
      r3 = M.right(M.same_port(a3, b3), M.same_bool(a4, b4), r2)
      %M.u32_sound(a0, b0, s0) : {Track{a0, a1, a2, a3, a4} == Track{_, b1, b2, b3, b4} : Part}
      %M.bool_sound(a1, b1, s1) : {Track{a0, a1, a2, a3, a4} == Track{a0, _, b2, b3, b4} : Part}
      %rot_sound(a2, b2, s2) : {Track{a0, a1, a2, a3, a4} == Track{a0, a1, _, b3, b4} : Part}
      %M.port_sound(a3, b3, s3) : {Track{a0, a1, a2, a3, a4} == Track{a0, a1, a2, _, b4} : Part}
      %M.bool_sound(a4, b4, r3) : {Track{a0, a1, a2, a3, a4} == Track{a0, a1, a2, a3, _} : Part}
      {==}
    case Track{a0, a1, a2, a3, a4} Oven{b0, b1, b2, b3}:
      Empty.absurd({Track{a0, a1, a2, a3, a4} == Oven{b0, b1, b2, b3} : Part}, M.clash(ok))
    case Track{a0, a1, a2, a3, a4} Hub{b0}:
      Empty.absurd({Track{a0, a1, a2, a3, a4} == Hub{b0} : Part}, M.clash(ok))
    case Track{a0, a1, a2, a3, a4} Cross{b0}:
      Empty.absurd({Track{a0, a1, a2, a3, a4} == Cross{b0} : Part}, M.clash(ok))
    case Track{a0, a1, a2, a3, a4} Span{b0, b1, b2, b3, b4}:
      Empty.absurd({Track{a0, a1, a2, a3, a4} == Span{b0, b1, b2, b3, b4} : Part}, M.clash(ok))
    case Track{a0, a1, a2, a3, a4} Gate{b0, b1, b2}:
      Empty.absurd({Track{a0, a1, a2, a3, a4} == Gate{b0, b1, b2} : Part}, M.clash(ok))
    case Track{a0, a1, a2, a3, a4} Lifter{b0, b1, b2}:
      Empty.absurd({Track{a0, a1, a2, a3, a4} == Lifter{b0, b1, b2} : Part}, M.clash(ok))
    case Track{a0, a1, a2, a3, a4} Stack{b0, b1, b2}:
      Empty.absurd({Track{a0, a1, a2, a3, a4} == Stack{b0, b1, b2} : Part}, M.clash(ok))
    case Track{a0, a1, a2, a3, a4} Sink{}:
      Empty.absurd({Track{a0, a1, a2, a3, a4} == Sink{} : Part}, M.clash(ok))
    case Track{a0, a1, a2, a3, a4} Fixed{}:
      Empty.absurd({Track{a0, a1, a2, a3, a4} == Fixed{} : Part}, M.clash(ok))
    case Oven{a0, a1, a2, a3} Track{b0, b1, b2, b3, b4}:
      Empty.absurd({Oven{a0, a1, a2, a3} == Track{b0, b1, b2, b3, b4} : Part}, M.clash(ok))
    case Oven{+a0, +a1, +a2, +a3} Oven{+b0, +b1, +b2, +b3}:
      s0 = M.left(M.same_bool(a0, b0), U32.is_eq(a1, b1) && (U32.is_eq(a2, b2) && (same_ways(a3, b3))), ok)
      +r0 = M.right(M.same_bool(a0, b0), U32.is_eq(a1, b1) && (U32.is_eq(a2, b2) && (same_ways(a3, b3))), ok)
      s1 = M.left(U32.is_eq(a1, b1), U32.is_eq(a2, b2) && (same_ways(a3, b3)), r0)
      +r1 = M.right(U32.is_eq(a1, b1), U32.is_eq(a2, b2) && (same_ways(a3, b3)), r0)
      s2 = M.left(U32.is_eq(a2, b2), same_ways(a3, b3), r1)
      r2 = M.right(U32.is_eq(a2, b2), same_ways(a3, b3), r1)
      %M.bool_sound(a0, b0, s0) : {Oven{a0, a1, a2, a3} == Oven{_, b1, b2, b3} : Part}
      %M.u32_sound(a1, b1, s1) : {Oven{a0, a1, a2, a3} == Oven{a0, _, b2, b3} : Part}
      %M.u32_sound(a2, b2, s2) : {Oven{a0, a1, a2, a3} == Oven{a0, a1, _, b3} : Part}
      %ways_sound(a3, b3, r2) : {Oven{a0, a1, a2, a3} == Oven{a0, a1, a2, _} : Part}
      {==}
    case Oven{a0, a1, a2, a3} Hub{b0}:
      Empty.absurd({Oven{a0, a1, a2, a3} == Hub{b0} : Part}, M.clash(ok))
    case Oven{a0, a1, a2, a3} Cross{b0}:
      Empty.absurd({Oven{a0, a1, a2, a3} == Cross{b0} : Part}, M.clash(ok))
    case Oven{a0, a1, a2, a3} Span{b0, b1, b2, b3, b4}:
      Empty.absurd({Oven{a0, a1, a2, a3} == Span{b0, b1, b2, b3, b4} : Part}, M.clash(ok))
    case Oven{a0, a1, a2, a3} Gate{b0, b1, b2}:
      Empty.absurd({Oven{a0, a1, a2, a3} == Gate{b0, b1, b2} : Part}, M.clash(ok))
    case Oven{a0, a1, a2, a3} Lifter{b0, b1, b2}:
      Empty.absurd({Oven{a0, a1, a2, a3} == Lifter{b0, b1, b2} : Part}, M.clash(ok))
    case Oven{a0, a1, a2, a3} Stack{b0, b1, b2}:
      Empty.absurd({Oven{a0, a1, a2, a3} == Stack{b0, b1, b2} : Part}, M.clash(ok))
    case Oven{a0, a1, a2, a3} Sink{}:
      Empty.absurd({Oven{a0, a1, a2, a3} == Sink{} : Part}, M.clash(ok))
    case Oven{a0, a1, a2, a3} Fixed{}:
      Empty.absurd({Oven{a0, a1, a2, a3} == Fixed{} : Part}, M.clash(ok))
    case Hub{a0} Track{b0, b1, b2, b3, b4}:
      Empty.absurd({Hub{a0} == Track{b0, b1, b2, b3, b4} : Part}, M.clash(ok))
    case Hub{a0} Oven{b0, b1, b2, b3}:
      Empty.absurd({Hub{a0} == Oven{b0, b1, b2, b3} : Part}, M.clash(ok))
    case Hub{+a0} Hub{+b0}:
      %ways_sound(a0, b0, ok) : {Hub{a0} == Hub{_} : Part}
      {==}
    case Hub{a0} Cross{b0}:
      Empty.absurd({Hub{a0} == Cross{b0} : Part}, M.clash(ok))
    case Hub{a0} Span{b0, b1, b2, b3, b4}:
      Empty.absurd({Hub{a0} == Span{b0, b1, b2, b3, b4} : Part}, M.clash(ok))
    case Hub{a0} Gate{b0, b1, b2}:
      Empty.absurd({Hub{a0} == Gate{b0, b1, b2} : Part}, M.clash(ok))
    case Hub{a0} Lifter{b0, b1, b2}:
      Empty.absurd({Hub{a0} == Lifter{b0, b1, b2} : Part}, M.clash(ok))
    case Hub{a0} Stack{b0, b1, b2}:
      Empty.absurd({Hub{a0} == Stack{b0, b1, b2} : Part}, M.clash(ok))
    case Hub{a0} Sink{}:
      Empty.absurd({Hub{a0} == Sink{} : Part}, M.clash(ok))
    case Hub{a0} Fixed{}:
      Empty.absurd({Hub{a0} == Fixed{} : Part}, M.clash(ok))
    case Cross{a0} Track{b0, b1, b2, b3, b4}:
      Empty.absurd({Cross{a0} == Track{b0, b1, b2, b3, b4} : Part}, M.clash(ok))
    case Cross{a0} Oven{b0, b1, b2, b3}:
      Empty.absurd({Cross{a0} == Oven{b0, b1, b2, b3} : Part}, M.clash(ok))
    case Cross{a0} Hub{b0}:
      Empty.absurd({Cross{a0} == Hub{b0} : Part}, M.clash(ok))
    case Cross{+a0} Cross{+b0}:
      %four_sound(a0, b0, ok) : {Cross{a0} == Cross{_} : Part}
      {==}
    case Cross{a0} Span{b0, b1, b2, b3, b4}:
      Empty.absurd({Cross{a0} == Span{b0, b1, b2, b3, b4} : Part}, M.clash(ok))
    case Cross{a0} Gate{b0, b1, b2}:
      Empty.absurd({Cross{a0} == Gate{b0, b1, b2} : Part}, M.clash(ok))
    case Cross{a0} Lifter{b0, b1, b2}:
      Empty.absurd({Cross{a0} == Lifter{b0, b1, b2} : Part}, M.clash(ok))
    case Cross{a0} Stack{b0, b1, b2}:
      Empty.absurd({Cross{a0} == Stack{b0, b1, b2} : Part}, M.clash(ok))
    case Cross{a0} Sink{}:
      Empty.absurd({Cross{a0} == Sink{} : Part}, M.clash(ok))
    case Cross{a0} Fixed{}:
      Empty.absurd({Cross{a0} == Fixed{} : Part}, M.clash(ok))
    case Span{a0, a1, a2, a3, a4} Track{b0, b1, b2, b3, b4}:
      Empty.absurd({Span{a0, a1, a2, a3, a4} == Track{b0, b1, b2, b3, b4} : Part}, M.clash(ok))
    case Span{a0, a1, a2, a3, a4} Oven{b0, b1, b2, b3}:
      Empty.absurd({Span{a0, a1, a2, a3, a4} == Oven{b0, b1, b2, b3} : Part}, M.clash(ok))
    case Span{a0, a1, a2, a3, a4} Hub{b0}:
      Empty.absurd({Span{a0, a1, a2, a3, a4} == Hub{b0} : Part}, M.clash(ok))
    case Span{a0, a1, a2, a3, a4} Cross{b0}:
      Empty.absurd({Span{a0, a1, a2, a3, a4} == Cross{b0} : Part}, M.clash(ok))
    case Span{+a0, +a1, +a2, +a3, +a4} Span{+b0, +b1, +b2, +b3, +b4}:
      s0 = M.left(M.same_bool(a0, b0), M.same_bool(a1, b1) && (same_link(a2, b2) && (same_sides(a3, b3) && (same_ways(a4, b4)))), ok)
      +r0 = M.right(M.same_bool(a0, b0), M.same_bool(a1, b1) && (same_link(a2, b2) && (same_sides(a3, b3) && (same_ways(a4, b4)))), ok)
      s1 = M.left(M.same_bool(a1, b1), same_link(a2, b2) && (same_sides(a3, b3) && (same_ways(a4, b4))), r0)
      +r1 = M.right(M.same_bool(a1, b1), same_link(a2, b2) && (same_sides(a3, b3) && (same_ways(a4, b4))), r0)
      s2 = M.left(same_link(a2, b2), same_sides(a3, b3) && (same_ways(a4, b4)), r1)
      +r2 = M.right(same_link(a2, b2), same_sides(a3, b3) && (same_ways(a4, b4)), r1)
      s3 = M.left(same_sides(a3, b3), same_ways(a4, b4), r2)
      r3 = M.right(same_sides(a3, b3), same_ways(a4, b4), r2)
      %M.bool_sound(a0, b0, s0) : {Span{a0, a1, a2, a3, a4} == Span{_, b1, b2, b3, b4} : Part}
      %M.bool_sound(a1, b1, s1) : {Span{a0, a1, a2, a3, a4} == Span{a0, _, b2, b3, b4} : Part}
      %link_sound(a2, b2, s2) : {Span{a0, a1, a2, a3, a4} == Span{a0, a1, _, b3, b4} : Part}
      %sides_sound(a3, b3, s3) : {Span{a0, a1, a2, a3, a4} == Span{a0, a1, a2, _, b4} : Part}
      %ways_sound(a4, b4, r3) : {Span{a0, a1, a2, a3, a4} == Span{a0, a1, a2, a3, _} : Part}
      {==}
    case Span{a0, a1, a2, a3, a4} Gate{b0, b1, b2}:
      Empty.absurd({Span{a0, a1, a2, a3, a4} == Gate{b0, b1, b2} : Part}, M.clash(ok))
    case Span{a0, a1, a2, a3, a4} Lifter{b0, b1, b2}:
      Empty.absurd({Span{a0, a1, a2, a3, a4} == Lifter{b0, b1, b2} : Part}, M.clash(ok))
    case Span{a0, a1, a2, a3, a4} Stack{b0, b1, b2}:
      Empty.absurd({Span{a0, a1, a2, a3, a4} == Stack{b0, b1, b2} : Part}, M.clash(ok))
    case Span{a0, a1, a2, a3, a4} Sink{}:
      Empty.absurd({Span{a0, a1, a2, a3, a4} == Sink{} : Part}, M.clash(ok))
    case Span{a0, a1, a2, a3, a4} Fixed{}:
      Empty.absurd({Span{a0, a1, a2, a3, a4} == Fixed{} : Part}, M.clash(ok))
    case Gate{a0, a1, a2} Track{b0, b1, b2, b3, b4}:
      Empty.absurd({Gate{a0, a1, a2} == Track{b0, b1, b2, b3, b4} : Part}, M.clash(ok))
    case Gate{a0, a1, a2} Oven{b0, b1, b2, b3}:
      Empty.absurd({Gate{a0, a1, a2} == Oven{b0, b1, b2, b3} : Part}, M.clash(ok))
    case Gate{a0, a1, a2} Hub{b0}:
      Empty.absurd({Gate{a0, a1, a2} == Hub{b0} : Part}, M.clash(ok))
    case Gate{a0, a1, a2} Cross{b0}:
      Empty.absurd({Gate{a0, a1, a2} == Cross{b0} : Part}, M.clash(ok))
    case Gate{a0, a1, a2} Span{b0, b1, b2, b3, b4}:
      Empty.absurd({Gate{a0, a1, a2} == Span{b0, b1, b2, b3, b4} : Part}, M.clash(ok))
    case Gate{+a0, +a1, +a2} Gate{+b0, +b1, +b2}:
      s0 = M.left(same_valve(a0, b0), same_held(a1, b1) && (same_four(a2, b2)), ok)
      +r0 = M.right(same_valve(a0, b0), same_held(a1, b1) && (same_four(a2, b2)), ok)
      s1 = M.left(same_held(a1, b1), same_four(a2, b2), r0)
      r1 = M.right(same_held(a1, b1), same_four(a2, b2), r0)
      %valve_sound(a0, b0, s0) : {Gate{a0, a1, a2} == Gate{_, b1, b2} : Part}
      %held_sound(a1, b1, s1) : {Gate{a0, a1, a2} == Gate{a0, _, b2} : Part}
      %four_sound(a2, b2, r1) : {Gate{a0, a1, a2} == Gate{a0, a1, _} : Part}
      {==}
    case Gate{a0, a1, a2} Lifter{b0, b1, b2}:
      Empty.absurd({Gate{a0, a1, a2} == Lifter{b0, b1, b2} : Part}, M.clash(ok))
    case Gate{a0, a1, a2} Stack{b0, b1, b2}:
      Empty.absurd({Gate{a0, a1, a2} == Stack{b0, b1, b2} : Part}, M.clash(ok))
    case Gate{a0, a1, a2} Sink{}:
      Empty.absurd({Gate{a0, a1, a2} == Sink{} : Part}, M.clash(ok))
    case Gate{a0, a1, a2} Fixed{}:
      Empty.absurd({Gate{a0, a1, a2} == Fixed{} : Part}, M.clash(ok))
    case Lifter{a0, a1, a2} Track{b0, b1, b2, b3, b4}:
      Empty.absurd({Lifter{a0, a1, a2} == Track{b0, b1, b2, b3, b4} : Part}, M.clash(ok))
    case Lifter{a0, a1, a2} Oven{b0, b1, b2, b3}:
      Empty.absurd({Lifter{a0, a1, a2} == Oven{b0, b1, b2, b3} : Part}, M.clash(ok))
    case Lifter{a0, a1, a2} Hub{b0}:
      Empty.absurd({Lifter{a0, a1, a2} == Hub{b0} : Part}, M.clash(ok))
    case Lifter{a0, a1, a2} Cross{b0}:
      Empty.absurd({Lifter{a0, a1, a2} == Cross{b0} : Part}, M.clash(ok))
    case Lifter{a0, a1, a2} Span{b0, b1, b2, b3, b4}:
      Empty.absurd({Lifter{a0, a1, a2} == Span{b0, b1, b2, b3, b4} : Part}, M.clash(ok))
    case Lifter{a0, a1, a2} Gate{b0, b1, b2}:
      Empty.absurd({Lifter{a0, a1, a2} == Gate{b0, b1, b2} : Part}, M.clash(ok))
    case Lifter{+a0, +a1, +a2} Lifter{+b0, +b1, +b2}:
      s0 = M.left(same_held(a0, b0), U32.is_eq(a1, b1) && (U32.is_eq(a2, b2)), ok)
      +r0 = M.right(same_held(a0, b0), U32.is_eq(a1, b1) && (U32.is_eq(a2, b2)), ok)
      s1 = M.left(U32.is_eq(a1, b1), U32.is_eq(a2, b2), r0)
      r1 = M.right(U32.is_eq(a1, b1), U32.is_eq(a2, b2), r0)
      %held_sound(a0, b0, s0) : {Lifter{a0, a1, a2} == Lifter{_, b1, b2} : Part}
      %M.u32_sound(a1, b1, s1) : {Lifter{a0, a1, a2} == Lifter{a0, _, b2} : Part}
      %M.u32_sound(a2, b2, r1) : {Lifter{a0, a1, a2} == Lifter{a0, a1, _} : Part}
      {==}
    case Lifter{a0, a1, a2} Stack{b0, b1, b2}:
      Empty.absurd({Lifter{a0, a1, a2} == Stack{b0, b1, b2} : Part}, M.clash(ok))
    case Lifter{a0, a1, a2} Sink{}:
      Empty.absurd({Lifter{a0, a1, a2} == Sink{} : Part}, M.clash(ok))
    case Lifter{a0, a1, a2} Fixed{}:
      Empty.absurd({Lifter{a0, a1, a2} == Fixed{} : Part}, M.clash(ok))
    case Stack{a0, a1, a2} Track{b0, b1, b2, b3, b4}:
      Empty.absurd({Stack{a0, a1, a2} == Track{b0, b1, b2, b3, b4} : Part}, M.clash(ok))
    case Stack{a0, a1, a2} Oven{b0, b1, b2, b3}:
      Empty.absurd({Stack{a0, a1, a2} == Oven{b0, b1, b2, b3} : Part}, M.clash(ok))
    case Stack{a0, a1, a2} Hub{b0}:
      Empty.absurd({Stack{a0, a1, a2} == Hub{b0} : Part}, M.clash(ok))
    case Stack{a0, a1, a2} Cross{b0}:
      Empty.absurd({Stack{a0, a1, a2} == Cross{b0} : Part}, M.clash(ok))
    case Stack{a0, a1, a2} Span{b0, b1, b2, b3, b4}:
      Empty.absurd({Stack{a0, a1, a2} == Span{b0, b1, b2, b3, b4} : Part}, M.clash(ok))
    case Stack{a0, a1, a2} Gate{b0, b1, b2}:
      Empty.absurd({Stack{a0, a1, a2} == Gate{b0, b1, b2} : Part}, M.clash(ok))
    case Stack{a0, a1, a2} Lifter{b0, b1, b2}:
      Empty.absurd({Stack{a0, a1, a2} == Lifter{b0, b1, b2} : Part}, M.clash(ok))
    case Stack{+a0, +a1, +a2} Stack{+b0, +b1, +b2}:
      s0 = M.left(same_dock(a0, b0), M.same_port(a1, b1) && (same_ways(a2, b2)), ok)
      +r0 = M.right(same_dock(a0, b0), M.same_port(a1, b1) && (same_ways(a2, b2)), ok)
      s1 = M.left(M.same_port(a1, b1), same_ways(a2, b2), r0)
      r1 = M.right(M.same_port(a1, b1), same_ways(a2, b2), r0)
      %dock_sound(a0, b0, s0) : {Stack{a0, a1, a2} == Stack{_, b1, b2} : Part}
      %M.port_sound(a1, b1, s1) : {Stack{a0, a1, a2} == Stack{a0, _, b2} : Part}
      %ways_sound(a2, b2, r1) : {Stack{a0, a1, a2} == Stack{a0, a1, _} : Part}
      {==}
    case Stack{a0, a1, a2} Sink{}:
      Empty.absurd({Stack{a0, a1, a2} == Sink{} : Part}, M.clash(ok))
    case Stack{a0, a1, a2} Fixed{}:
      Empty.absurd({Stack{a0, a1, a2} == Fixed{} : Part}, M.clash(ok))
    case Sink{} Track{b0, b1, b2, b3, b4}:
      Empty.absurd({Sink{} == Track{b0, b1, b2, b3, b4} : Part}, M.clash(ok))
    case Sink{} Oven{b0, b1, b2, b3}:
      Empty.absurd({Sink{} == Oven{b0, b1, b2, b3} : Part}, M.clash(ok))
    case Sink{} Hub{b0}:
      Empty.absurd({Sink{} == Hub{b0} : Part}, M.clash(ok))
    case Sink{} Cross{b0}:
      Empty.absurd({Sink{} == Cross{b0} : Part}, M.clash(ok))
    case Sink{} Span{b0, b1, b2, b3, b4}:
      Empty.absurd({Sink{} == Span{b0, b1, b2, b3, b4} : Part}, M.clash(ok))
    case Sink{} Gate{b0, b1, b2}:
      Empty.absurd({Sink{} == Gate{b0, b1, b2} : Part}, M.clash(ok))
    case Sink{} Lifter{b0, b1, b2}:
      Empty.absurd({Sink{} == Lifter{b0, b1, b2} : Part}, M.clash(ok))
    case Sink{} Stack{b0, b1, b2}:
      Empty.absurd({Sink{} == Stack{b0, b1, b2} : Part}, M.clash(ok))
    case Sink{} Sink{}:
      {==}
    case Sink{} Fixed{}:
      Empty.absurd({Sink{} == Fixed{} : Part}, M.clash(ok))
    case Fixed{} Track{b0, b1, b2, b3, b4}:
      Empty.absurd({Fixed{} == Track{b0, b1, b2, b3, b4} : Part}, M.clash(ok))
    case Fixed{} Oven{b0, b1, b2, b3}:
      Empty.absurd({Fixed{} == Oven{b0, b1, b2, b3} : Part}, M.clash(ok))
    case Fixed{} Hub{b0}:
      Empty.absurd({Fixed{} == Hub{b0} : Part}, M.clash(ok))
    case Fixed{} Cross{b0}:
      Empty.absurd({Fixed{} == Cross{b0} : Part}, M.clash(ok))
    case Fixed{} Span{b0, b1, b2, b3, b4}:
      Empty.absurd({Fixed{} == Span{b0, b1, b2, b3, b4} : Part}, M.clash(ok))
    case Fixed{} Gate{b0, b1, b2}:
      Empty.absurd({Fixed{} == Gate{b0, b1, b2} : Part}, M.clash(ok))
    case Fixed{} Lifter{b0, b1, b2}:
      Empty.absurd({Fixed{} == Lifter{b0, b1, b2} : Part}, M.clash(ok))
    case Fixed{} Stack{b0, b1, b2}:
      Empty.absurd({Fixed{} == Stack{b0, b1, b2} : Part}, M.clash(ok))
    case Fixed{} Sink{}:
      Empty.absurd({Fixed{} == Sink{} : Part}, M.clash(ok))
    case Fixed{} Fixed{}:
      {==}

def part_same(x: Part) -> M.Yes(same_part(x, x)):
  match x:
    case Track{+a0, +a1, +a2, +a3, +a4}:
      M.joined(U32.is_eq(a0, a0), M.same_bool(a1, a1) && (same_rot(a2, a2) && (M.same_port(a3, a3) && (M.same_bool(a4, a4)))), M.u32_same(a0), M.joined(M.same_bool(a1, a1), same_rot(a2, a2) && (M.same_port(a3, a3) && (M.same_bool(a4, a4))), M.bool_same(a1), M.joined(same_rot(a2, a2), M.same_port(a3, a3) && (M.same_bool(a4, a4)), rot_same(a2), M.joined(M.same_port(a3, a3), M.same_bool(a4, a4), M.port_same(a3), M.bool_same(a4)))))
    case Oven{+a0, +a1, +a2, +a3}:
      M.joined(M.same_bool(a0, a0), U32.is_eq(a1, a1) && (U32.is_eq(a2, a2) && (same_ways(a3, a3))), M.bool_same(a0), M.joined(U32.is_eq(a1, a1), U32.is_eq(a2, a2) && (same_ways(a3, a3)), M.u32_same(a1), M.joined(U32.is_eq(a2, a2), same_ways(a3, a3), M.u32_same(a2), ways_same(a3))))
    case Hub{+a0}:
      ways_same(a0)
    case Cross{+a0}:
      four_same(a0)
    case Span{+a0, +a1, +a2, +a3, +a4}:
      M.joined(M.same_bool(a0, a0), M.same_bool(a1, a1) && (same_link(a2, a2) && (same_sides(a3, a3) && (same_ways(a4, a4)))), M.bool_same(a0), M.joined(M.same_bool(a1, a1), same_link(a2, a2) && (same_sides(a3, a3) && (same_ways(a4, a4))), M.bool_same(a1), M.joined(same_link(a2, a2), same_sides(a3, a3) && (same_ways(a4, a4)), link_same(a2), M.joined(same_sides(a3, a3), same_ways(a4, a4), sides_same(a3), ways_same(a4)))))
    case Gate{+a0, +a1, +a2}:
      M.joined(same_valve(a0, a0), same_held(a1, a1) && (same_four(a2, a2)), valve_same(a0), M.joined(same_held(a1, a1), same_four(a2, a2), held_same(a1), four_same(a2)))
    case Lifter{+a0, +a1, +a2}:
      M.joined(same_held(a0, a0), U32.is_eq(a1, a1) && (U32.is_eq(a2, a2)), held_same(a0), M.joined(U32.is_eq(a1, a1), U32.is_eq(a2, a2), M.u32_same(a1), M.u32_same(a2)))
    case Stack{+a0, +a1, +a2}:
      M.joined(same_dock(a0, a0), M.same_port(a1, a1) && (same_ways(a2, a2)), dock_same(a0), M.joined(M.same_port(a1, a1), same_ways(a2, a2), M.port_same(a1), ways_same(a2)))
    case Sink{}:
      {==}
    case Fixed{}:
      {==}

def same_parts(x: +List<Part>, y: +List<Part>) -> Bool:
  match x y:
    case Nil{} Nil{}:
      True{}
    case Con{a, b} Con{u, v}:
      same_part(a, u) && same_parts(b, v)
    case _ _:
      False{}

def parts_sound(x: +List<Part>, y: +List<Part>, +ok: M.Yes(same_parts(x, y))) -> {x == y : +List<Part>}:
  match x y:
    case Nil{} Nil{}:
      {==}
    case Nil{} Con{u, v}:
      Empty.absurd({Nil{} == Con{u, v} : +List<Part>}, M.clash(ok))
    case Con{a, b} Nil{}:
      Empty.absurd({Con{a, b} == Nil{} : +List<Part>}, M.clash(ok))
    case Con{+a, +b} Con{+u, +v}:
      s0 = M.left(same_part(a, u), same_parts(b, v), ok)
      r0 = M.right(same_part(a, u), same_parts(b, v), ok)
      %part_sound(a, u, s0) : {Con{a, b} == Con{_, v} : +List<Part>}
      %parts_sound(b, v, r0) : {Con{a, b} == Con{a, _} : +List<Part>}
      {==}

def parts_same(x: +List<Part>) -> M.Yes(same_parts(x, x)):
  match x:
    case Nil{}:
      {==}
    case Con{+a, +b}:
      M.joined(same_part(a, a), same_parts(b, b), part_same(a), parts_same(b))

def same_feed(x: Feed, y: Feed) -> Bool:
  match x y:
    case Feed{a0, a1, a2, a3, a4} Feed{b0, b1, b2, b3, b4}:
      M.same_port(a0, b0) && (same_rot(a1, b1) && (Nat.is_eq(a2, b2) && (M.same_item(a3, b3) && (M.same_rate(a4, b4)))))

def feed_sound(x: Feed, y: Feed, +ok: M.Yes(same_feed(x, y))) -> {x == y : Feed}:
  match x y:
    case Feed{+a0, +a1, +a2, +a3, +a4} Feed{+b0, +b1, +b2, +b3, +b4}:
      s0 = M.left(M.same_port(a0, b0), same_rot(a1, b1) && (Nat.is_eq(a2, b2) && (M.same_item(a3, b3) && (M.same_rate(a4, b4)))), ok)
      +r0 = M.right(M.same_port(a0, b0), same_rot(a1, b1) && (Nat.is_eq(a2, b2) && (M.same_item(a3, b3) && (M.same_rate(a4, b4)))), ok)
      s1 = M.left(same_rot(a1, b1), Nat.is_eq(a2, b2) && (M.same_item(a3, b3) && (M.same_rate(a4, b4))), r0)
      +r1 = M.right(same_rot(a1, b1), Nat.is_eq(a2, b2) && (M.same_item(a3, b3) && (M.same_rate(a4, b4))), r0)
      s2 = M.left(Nat.is_eq(a2, b2), M.same_item(a3, b3) && (M.same_rate(a4, b4)), r1)
      +r2 = M.right(Nat.is_eq(a2, b2), M.same_item(a3, b3) && (M.same_rate(a4, b4)), r1)
      s3 = M.left(M.same_item(a3, b3), M.same_rate(a4, b4), r2)
      r3 = M.right(M.same_item(a3, b3), M.same_rate(a4, b4), r2)
      %M.port_sound(a0, b0, s0) : {Feed{a0, a1, a2, a3, a4} == Feed{_, b1, b2, b3, b4} : Feed}
      %rot_sound(a1, b1, s1) : {Feed{a0, a1, a2, a3, a4} == Feed{a0, _, b2, b3, b4} : Feed}
      %M.nat_sound(a2, b2, s2) : {Feed{a0, a1, a2, a3, a4} == Feed{a0, a1, _, b3, b4} : Feed}
      %M.item_sound(a3, b3, s3) : {Feed{a0, a1, a2, a3, a4} == Feed{a0, a1, a2, _, b4} : Feed}
      %M.rate_sound(a4, b4, r3) : {Feed{a0, a1, a2, a3, a4} == Feed{a0, a1, a2, a3, _} : Feed}
      {==}

def feed_same(x: Feed) -> M.Yes(same_feed(x, x)):
  match x:
    case Feed{+a0, +a1, +a2, +a3, +a4}:
      M.joined(M.same_port(a0, a0), same_rot(a1, a1) && (Nat.is_eq(a2, a2) && (M.same_item(a3, a3) && (M.same_rate(a4, a4)))), M.port_same(a0), M.joined(same_rot(a1, a1), Nat.is_eq(a2, a2) && (M.same_item(a3, a3) && (M.same_rate(a4, a4))), rot_same(a1), M.joined(Nat.is_eq(a2, a2), M.same_item(a3, a3) && (M.same_rate(a4, a4)), M.nat_same(a2), M.joined(M.same_item(a3, a3), M.same_rate(a4, a4), M.item_same(a3), M.rate_same(a4)))))

def same_feeds(x: +List<Feed>, y: +List<Feed>) -> Bool:
  match x y:
    case Nil{} Nil{}:
      True{}
    case Con{a, b} Con{u, v}:
      same_feed(a, u) && same_feeds(b, v)
    case _ _:
      False{}

def feeds_sound(x: +List<Feed>, y: +List<Feed>, +ok: M.Yes(same_feeds(x, y))) -> {x == y : +List<Feed>}:
  match x y:
    case Nil{} Nil{}:
      {==}
    case Nil{} Con{u, v}:
      Empty.absurd({Nil{} == Con{u, v} : +List<Feed>}, M.clash(ok))
    case Con{a, b} Nil{}:
      Empty.absurd({Con{a, b} == Nil{} : +List<Feed>}, M.clash(ok))
    case Con{+a, +b} Con{+u, +v}:
      s0 = M.left(same_feed(a, u), same_feeds(b, v), ok)
      r0 = M.right(same_feed(a, u), same_feeds(b, v), ok)
      %feed_sound(a, u, s0) : {Con{a, b} == Con{_, v} : +List<Feed>}
      %feeds_sound(b, v, r0) : {Con{a, b} == Con{a, _} : +List<Feed>}
      {==}

def feeds_same(x: +List<Feed>) -> M.Yes(same_feeds(x, x)):
  match x:
    case Nil{}:
      {==}
    case Con{+a, +b}:
      M.joined(same_feed(a, a), same_feeds(b, b), feed_same(a), feeds_same(b))

def same_plant(x: Plant, y: Plant) -> Bool:
  match x y:
    case Plant{a0, a1} Plant{b0, b1}:
      same_parts(a0, b0) && (same_feeds(a1, b1))

def plant_sound(x: Plant, y: Plant, +ok: M.Yes(same_plant(x, y))) -> {x == y : Plant}:
  match x y:
    case Plant{+a0, +a1} Plant{+b0, +b1}:
      s0 = M.left(same_parts(a0, b0), same_feeds(a1, b1), ok)
      r0 = M.right(same_parts(a0, b0), same_feeds(a1, b1), ok)
      %parts_sound(a0, b0, s0) : {Plant{a0, a1} == Plant{_, b1} : Plant}
      %feeds_sound(a1, b1, r0) : {Plant{a0, a1} == Plant{a0, _} : Plant}
      {==}

def plant_same(x: Plant) -> M.Yes(same_plant(x, x)):
  match x:
    case Plant{+a0, +a1}:
      M.joined(same_parts(a0, a0), same_feeds(a1, a1), parts_same(a0), feeds_same(a1))

def same_live(x: Live, y: Live) -> Bool:
  match x y:
    case Live{a0, a1} Live{b0, b1}:
      same_plant(a0, b0) && (same_state(a1, b1))

def live_sound(x: Live, y: Live, +ok: M.Yes(same_live(x, y))) -> {x == y : Live}:
  match x y:
    case Live{+a0, +a1} Live{+b0, +b1}:
      s0 = M.left(same_plant(a0, b0), same_state(a1, b1), ok)
      r0 = M.right(same_plant(a0, b0), same_state(a1, b1), ok)
      %plant_sound(a0, b0, s0) : {Live{a0, a1} == Live{_, b1} : Live}
      %state_sound(a1, b1, r0) : {Live{a0, a1} == Live{a0, _} : Live}
      {==}

def live_same(x: Live) -> M.Yes(same_live(x, x)):
  match x:
    case Live{+a0, +a1}:
      M.joined(same_plant(a0, a0), same_state(a1, a1), plant_same(a0), state_same(a1))

# END eqgen

# ---- The counts of a tick ----

def tally_ok(m: Plant, r: After) -> {tally(m, r) == Service.Tally{M.silicon_in(report_of(r)),
    M.coal_in(report_of(r)), M.sand_in(report_of(r)), after(m, r)} : Service.Tally<Live>}:
  match r:
    case After{s, M.Report{a, b, c}}:
      {==}

# beat is step with the three counters.
law beats:
  for x: Live
  {beat(x) == Service.Tally{silicon(x), coal(x), sand(x), step(x)} : Service.Tally<Live>}

def beats(x):
  match x:
    case Live{+m, +s}:
      tally_ok(m, tick(m, s))

law live_complete:
  for +x: Live
  for y: Live
  for e: {x == y : Live}
  {same_live(x, y) == True{} : Bool}

def live_complete(x, y, e):
  %e : {same_live(x, _) == True{} : Bool}
  live_same(x)

# ---- Legality: the port rules ----

# The tight box: right and top are one past the last tile.
type Bounds is Data:
  Bounds{left: Nat, bottom: Nat, right: Nat, top: Nat}

def widen(b: Bounds, +x: Nat, +y: Nat, +s: Nat) -> Bounds:
  match b:
    case Bounds{left, bottom, right, top}:
      Bounds{Nat.min(left, x), Nat.min(bottom, y), Nat.max(right, Nat.add(x, s)), Nat.max(top, Nat.add(y, s))}

def bounds(ts: +List<Tile>) -> Bounds:
  match ts:
    case Nil{}:
      Bounds{0n, 0n, 0n, 0n}
    case Con{Tile{+b, +x, +y, rot, item, to, links}, Nil{}}:
      Bounds{x, y, Nat.add(x, size(b)), Nat.add(y, size(b))}
    case Con{Tile{+b, x, y, rot, item, to, links}, rest}:
      widen(bounds(rest), x, y, size(b))

def box_ok(b: Bounds) -> Bool:
  match b:
    case Bounds{left, bottom, right, top}:
      Nat.is_le(Nat.sub(right, left), Game.max_side()) && Nat.is_le(Nat.sub(top, bottom), Game.max_side())

# The tile next to x, y on the given side lies outside the box.
def looks_out(b: Bounds, x: Nat, y: Nat, side: Game.Rot) -> Bool:
  match b:
    case Bounds{left, bottom, right, top}:
      match side:
        case Game.East{}:
          Nat.is_le(right, 1n+x)
        case Game.North{}:
          Nat.is_le(top, 1n+y)
        case Game.West{}:
          Nat.is_le(x, left)
        case Game.South{}:
          Nat.is_le(y, bottom)

# A port is a distribution block: not a smelter and not a node.
def is_port(b: Block) -> Bool:
  match b:
    case Smelter{}:
      False{}
    case Node{}:
      False{}
    case Void{}:
      False{}
    case o:
      True{}

# Items a second an inlet may take: 30 on a phase conveyor, 4 on a plain
# conveyor, 11 on anything else (rule P10).
def carries(b: Block) -> Rate.Rate:
  match b:
    case Phase{}:
      Rate.Rate{30n, 0n}
    case Conveyor{}:
      Rate.Rate{4n, 0n}
    case o:
      Rate.Rate{11n, 0n}

def is_input(i: M.Item) -> Bool:
  match i:
    case M.Silicon{}:
      False{}
    case o:
      True{}

def inlet_at(s: Maybe<&2, Spot>, +b: Bounds, x: Nat, y: Nat, from: Game.Rot, item: M.Item, rate: Rate.Rate) -> Bool:
  match s:
    case None{}:
      False{}
    case Some{Spot{k, Tile{+blk, tx, ty, rot, set, to, links}}}:
      is_port(blk) && (looks_out(b, x, y, from) && (is_input(item) && Rate.is_le(rate, carries(blk))))

def inlets_ok(ins: +List<P.Inlet>, +tiles: +List<Tile>, +b: Bounds) -> Bool:
  match ins:
    case Nil{}:
      True{}
    case Con{P.Inlet{+x, +y, from, item, rate}, rest}:
      inlet_at(find(tiles, 0n, x, y), b, x, y, from, item, rate) && inlets_ok(rest, tiles, b)

# An outlet that is a belt points out.
def outlet_at(s: Maybe<&2, Spot>, +b: Bounds, x: Nat, y: Nat, +dir: Game.Rot) -> Bool:
  match s:
    case None{}:
      False{}
    case Some{Spot{k, Tile{+blk, tx, ty, rot, set, to, links}}}:
      is_port(blk) && (looks_out(b, x, y, dir) && (Bool.not(is_belt(blk)) || P.same_rot(rot, dir)))

def outlets_ok(outs: +List<P.Outlet>, +tiles: +List<Tile>, +b: Bounds) -> Bool:
  match outs:
    case Nil{}:
      True{}
    case Con{P.Outlet{+x, +y, dir}, rest}:
      outlet_at(find(tiles, 0n, x, y), b, x, y, dir) && outlets_ok(rest, tiles, b)

def inlets_of(ins: +List<P.Inlet>, +item: M.Item) -> Nat:
  match ins:
    case Nil{}:
      0n
    case Con{P.Inlet{x, y, from, i, rate}, rest}:
      Nat.add(M.ones(M.same_item(i, item)), inlets_of(rest, item))

# At least one inlet, and no more than the budget needs at 30 items a
# second each: count <= ceil(budget / 30).
def minimal(count: Nat, +budget: Rate.Rate) -> Bool:
  match count:
    case 0n:
      False{}
    case 1n+c:
      Nat.is_lt(Nat.mul(30n, Nat.mul(c, Rate.den(budget))), Rate.num(budget))

def smelters(ts: +List<Tile>) -> Nat:
  match ts:
    case Nil{}:
      0n
    case Con{Tile{Smelter{}, x, y, rot, item, to, links}, rest}:
      1n+smelters(rest)
    case Con{t, rest}:
      smelters(rest)

def all_nodes(gs: +List<Game.Link>, +tiles: +List<Tile>) -> Bool:
  match gs:
    case Nil{}:
      True{}
    case Con{Game.Link{x, y}, rest}:
      is_some(is_node_spot(find(tiles, 0n, x, y))) && all_nodes(rest, tiles)

def some_link(gs: +List<Game.Link>) -> Bool:
  match gs:
    case Nil{}:
      False{}
    case Con{g, rest}:
      True{}

def some_outlet(os: +List<P.Outlet>) -> Bool:
  match os:
    case Nil{}:
      False{}
    case Con{o, rest}:
      True{}

# The port rules that can be read off the design, for the budget q of one
# copy. What only a run shows (only silicon leaves, nothing but its own item
# reaches an inlet block) is a fault of the model instead.
def ports_ok(d: Design, q: Rate.Request) -> Bool:
  match d:
    case Design{Layout{w, h, +tiles}, +ins, +outs, +grid}:
      match q:
        case Rate.Request{wanted, +coal_budget, +sand_budget}:
          +b = bounds(tiles)
          box_ok(b) && (Nat.is_lt(0n, smelters(tiles)) && (some_outlet(outs) &&
            (inlets_ok(ins, tiles, b) && (outlets_ok(outs, tiles, b) &&
            (Rate.is_le(P.total(ins, M.Coal{}), coal_budget) && (Rate.is_le(P.total(ins, M.Sand{}), sand_budget) &&
            (minimal(inlets_of(ins, M.Coal{}), coal_budget) && (minimal(inlets_of(ins, M.Sand{}), sand_budget) &&
            (some_link(grid) && (P.distinct(grid) && all_nodes(grid, tiles)))))))))))

def legal(+d: Design, q: Rate.Request) -> Bool:
  placed(d) && ports_ok(d, q)

# ---- Runs ----

# n copies share the request equally. Nominal timing, the neighbours in
# placement order, the unloaders' counters at zero.
def runs(+q: Rate.Request, +d: Design, +n: Nat) -> Type:
  M.Yes(legal(d, M.split(q, Nat.sub(n, 1n)))) & serves(job(d), q, n)

# Rules P8 and P12: under either timing, for every order of every block's
# neighbours and every start of the unloaders' counters.
def runs_always(+q: Rate.Request, +d: Design, +n: Nat) -> Type:
  M.Yes(legal(d, M.split(q, Nat.sub(n, 1n)))) & (@t:M.Timing -> @l:Luck -> serves(Job{d, t, l}, q, n))

# A repeat that was found: the state after i ticks comes back p + 1 ticks later.
def loop_at(+j: Job, +i: Nat, +p: Nat,
  e: M.Yes(same_live(Rep.run(~Live, ~step, i, init(j)), Rep.run(~Live, ~step, Nat.add(i, 1n+p), init(j))))) ->
    Rep.cycle(~Live, ~step, init(j)):
  (i, 1n+p, Unit{}, live_sound(Rep.run(~Live, ~step, i, init(j)), Rep.run(~Live, ~step, Nat.add(i, 1n+p), init(j)), e))

# Any repeat settles whether the job serves the request.
def serves_from(+j: Job, q: Rate.Request, +n: Nat, loop: Rep.cycle(~Live, ~step, init(j))) ->
    serves(j, q, n) | (serves(j, q, n) -> Empty):
  Service.decide_from(~Live, ~step, ~silicon, ~coal, ~sand, ~beat, ~beats, q, init(j), n, loop)

def fst_of(-A: Type, -B: Type, p: A & B) -> A:
  (a, b) = p
  a

def snd_of(-A: Type, -B: Type, p: A & B) -> B:
  (a, b) = p
  b

def gate(b: Bool, -P: Type, d: P | (P -> Empty)) -> (M.Yes(b) & P) | ((M.Yes(b) & P) -> Empty):
  match b:
    case True{}:
      match d:
        case Inl{p}:
          Inl{({==}, p)}
        case Inr{no}:
          Inr{both => no(snd_of(M.Yes(True{}), P, both))}
    case False{}:
      Inr{both => M.clash(fst_of(M.Yes(False{}), P, both))}

# With a repeat of the one copy, runs is decided.
def decide_from(+q: Rate.Request, +d: Design, +n: Nat, loop: Rep.cycle(~Live, ~step, init(job(d)))) ->
    runs(q, d, n) | (runs(q, d, n) -> Empty):
  gate(legal(d, M.split(q, Nat.sub(n, 1n))), serves(job(d), q, n), serves_from(job(d), q, n, loop))

def loop_if(b: Bool, +j: Job, +i: Nat, +p: Nat,
  e: {same_live(Rep.run(~Live, ~step, i, init(j)), Rep.run(~Live, ~step, Nat.add(i, 1n+p), init(j))) == b : Bool}) ->
    Rep.cycle(~Live, ~step, init(j)) | Unit:
  match b:
    case True{}:
      Inl{loop_at(j, i, p, e)}
    case False{}:
      Inr{Unit{}}

def loop_of(r: Maybe<(Nat & Nat)>, +j: Job) -> Rep.cycle(~Live, ~step, init(j)) | Unit:
  match r:
    case None{}:
      Inr{Unit{}}
    case Some{(+i, +p)}:
      loop_if(same_live(Rep.run(~Live, ~step, i, init(j)), Rep.run(~Live, ~step, Nat.add(i, 1n+p), init(j))), j, i, p,
        {==})

# The first repeat within 2^k ticks, if there is one; checked again, so
# nothing about the search is assumed.
def repeat_within(+k: Nat, +j: Job) -> Rep.cycle(~Live, ~step, init(j)) | Unit:
  loop_of(Rep.search(~Live, ~step, ~same_live, k, init(j)), j)

def decided(+q: Rate.Request, +d: Design, +n: Nat, loop: Rep.cycle(~Live, ~step, init(job(d))) | Unit) ->
    (runs(q, d, n) | (runs(q, d, n) -> Empty)) | Unit:
  match loop:
    case Inl{c}:
      Inl{decide_from(q, d, n, c)}
    case Inr{u}:
      Inr{Unit{}}

# Answers whenever the run repeats within 2^k ticks. That some k is enough
# for every design is not proved here (see REPORT).
def decide(+k: Nat, +q: Rate.Request, +d: Design, +n: Nat) -> (runs(q, d, n) | (runs(q, d, n) -> Empty)) | Unit:
  decided(q, d, n, repeat_within(k, job(d)))

# ---- Codes: a state as bits, read back without loss ----

# BEGIN codegen
def bits_rot(k: Game.Rot, r: M.Bits()) -> M.Bits():
  match k:
    case Game.East{}:
      True{} <> r
    case Game.North{}:
      False{} <> True{} <> r
    case Game.West{}:
      False{} <> False{} <> True{} <> r
    case Game.South{}:
      False{} <> False{} <> False{} <> r

def rot_bits_inj(k: Game.Rot, l: Game.Rot, +r: M.Bits(), +s: M.Bits(), +ok: {bits_rot(k, r) == bits_rot(l, s) : M.Bits()}) ->
    M.Same(Game.Rot, k, l, r, s):
  match k l:
    case Game.East{} Game.East{}:
      ({==}, M.tails(True{}, True{}, r, s, ok))
    case Game.East{} Game.North{}:
      Empty.absurd(M.Same(Game.Rot, Game.East{}, Game.North{}, r, s),
        M.split_tf(r, True{} <> s, ok))
    case Game.East{} Game.West{}:
      Empty.absurd(M.Same(Game.Rot, Game.East{}, Game.West{}, r, s),
        M.split_tf(r, False{} <> True{} <> s, ok))
    case Game.East{} Game.South{}:
      Empty.absurd(M.Same(Game.Rot, Game.East{}, Game.South{}, r, s),
        M.split_tf(r, False{} <> False{} <> s, ok))
    case Game.North{} Game.East{}:
      Empty.absurd(M.Same(Game.Rot, Game.North{}, Game.East{}, r, s),
        M.split_ft(True{} <> r, s, ok))
    case Game.North{} Game.North{}:
      ({==}, M.tails(True{}, True{}, r, s, M.tails(False{}, False{}, True{} <> r, True{} <> s, ok)))
    case Game.North{} Game.West{}:
      Empty.absurd(M.Same(Game.Rot, Game.North{}, Game.West{}, r, s),
        M.split_tf(r, True{} <> s, M.tails(False{}, False{}, True{} <> r, False{} <> True{} <> s, ok)))
    case Game.North{} Game.South{}:
      Empty.absurd(M.Same(Game.Rot, Game.North{}, Game.South{}, r, s),
        M.split_tf(r, False{} <> s, M.tails(False{}, False{}, True{} <> r, False{} <> False{} <> s, ok)))
    case Game.West{} Game.East{}:
      Empty.absurd(M.Same(Game.Rot, Game.West{}, Game.East{}, r, s),
        M.split_ft(False{} <> True{} <> r, s, ok))
    case Game.West{} Game.North{}:
      Empty.absurd(M.Same(Game.Rot, Game.West{}, Game.North{}, r, s),
        M.split_ft(True{} <> r, s, M.tails(False{}, False{}, False{} <> True{} <> r, True{} <> s, ok)))
    case Game.West{} Game.West{}:
      ({==}, M.tails(True{}, True{}, r, s, M.tails(False{}, False{}, True{} <> r, True{} <> s, M.tails(False{}, False{}, False{} <> True{} <> r, False{} <> True{} <> s, ok))))
    case Game.West{} Game.South{}:
      Empty.absurd(M.Same(Game.Rot, Game.West{}, Game.South{}, r, s),
        M.split_tf(r, s, M.tails(False{}, False{}, True{} <> r, False{} <> s, M.tails(False{}, False{}, False{} <> True{} <> r, False{} <> False{} <> s, ok))))
    case Game.South{} Game.East{}:
      Empty.absurd(M.Same(Game.Rot, Game.South{}, Game.East{}, r, s),
        M.split_ft(False{} <> False{} <> r, s, ok))
    case Game.South{} Game.North{}:
      Empty.absurd(M.Same(Game.Rot, Game.South{}, Game.North{}, r, s),
        M.split_ft(False{} <> r, s, M.tails(False{}, False{}, False{} <> False{} <> r, True{} <> s, ok)))
    case Game.South{} Game.West{}:
      Empty.absurd(M.Same(Game.Rot, Game.South{}, Game.West{}, r, s),
        M.split_ft(r, s, M.tails(False{}, False{}, False{} <> r, True{} <> s, M.tails(False{}, False{}, False{} <> False{} <> r, False{} <> True{} <> s, ok))))
    case Game.South{} Game.South{}:
      ({==}, M.tails(False{}, False{}, r, s, M.tails(False{}, False{}, False{} <> r, False{} <> s, M.tails(False{}, False{}, False{} <> False{} <> r, False{} <> False{} <> s, ok))))

def bits_held(k: Maybe<&2, M.Item>, r: M.Bits()) -> M.Bits():
  match k:
    case None{}:
      True{} <> r
    case Some{a0}:
      False{} <> M.put_item(a0, r)

def held_some_bits_inj(+a0: M.Item, +b0: M.Item,
  +r: M.Bits(), +s: M.Bits(), +e0: {M.put_item(a0, r) == M.put_item(b0, s) : M.Bits()}) ->
    M.Same(Maybe<&2, M.Item>, Some{a0}, Some{b0}, r, s):
  +p0 = {M.item_inj(a0, b0, r, s, e0) :
    M.Same(M.Item, a0, b0, r, s)}
  +e1 = {M.snd({a0 == b0 : M.Item}, {r == s : M.Bits()}, p0) : {r == s : M.Bits()}}
  ((
    %M.fst({a0 == b0 : M.Item}, {r == s : M.Bits()}, p0) : {Some{a0} == Some{_} : Maybe<&2, M.Item>};
    {==}), e1)

def held_bits_inj(k: Maybe<&2, M.Item>, l: Maybe<&2, M.Item>, +r: M.Bits(), +s: M.Bits(), +ok: {bits_held(k, r) == bits_held(l, s) : M.Bits()}) ->
    M.Same(Maybe<&2, M.Item>, k, l, r, s):
  match k l:
    case None{} None{}:
      ({==}, M.tails(True{}, True{}, r, s, ok))
    case None{} Some{+b0}:
      Empty.absurd(M.Same(Maybe<&2, M.Item>, None{}, Some{b0}, r, s),
        M.split_tf(r, M.put_item(b0, s), ok))
    case Some{+a0} None{}:
      Empty.absurd(M.Same(Maybe<&2, M.Item>, Some{a0}, None{}, r, s),
        M.split_ft(M.put_item(a0, r), s, ok))
    case Some{+a0} Some{+b0}:
      held_some_bits_inj(a0, b0, r, s, M.tails(False{}, False{}, M.put_item(a0, r), M.put_item(b0, s), ok))

def bits_parcel(k: Parcel, r: M.Bits()) -> M.Bits():
  match k:
    case Parcel{a0, a1}:
      M.put_item(a0, M.put_nat(a1, r))

def parcel_parcel_bits_inj(+a0: M.Item, +a1: Nat, +b0: M.Item, +b1: Nat,
  +r: M.Bits(), +s: M.Bits(), +e0: {M.put_item(a0, M.put_nat(a1, r)) == M.put_item(b0, M.put_nat(b1, s)) : M.Bits()}) ->
    M.Same(Parcel, Parcel{a0, a1}, Parcel{b0, b1}, r, s):
  +p0 = {M.item_inj(a0, b0, M.put_nat(a1, r), M.put_nat(b1, s), e0) :
    M.Same(M.Item, a0, b0, M.put_nat(a1, r), M.put_nat(b1, s))}
  +e1 = {M.snd({a0 == b0 : M.Item}, {M.put_nat(a1, r) == M.put_nat(b1, s) : M.Bits()}, p0) : {M.put_nat(a1, r) == M.put_nat(b1, s) : M.Bits()}}
  +p1 = {M.nat_inj(a1, b1, r, s, e1) :
    M.Same(Nat, a1, b1, r, s)}
  +e2 = {M.snd({a1 == b1 : Nat}, {r == s : M.Bits()}, p1) : {r == s : M.Bits()}}
  ((
    %M.fst({a0 == b0 : M.Item}, {M.put_nat(a1, r) == M.put_nat(b1, s) : M.Bits()}, p0) : {Parcel{a0, a1} == Parcel{_, b1} : Parcel};
    %M.fst({a1 == b1 : Nat}, {r == s : M.Bits()}, p1) : {Parcel{a0, a1} == Parcel{a0, _} : Parcel};
    {==}), e2)

def parcel_bits_inj(k: Parcel, l: Parcel, +r: M.Bits(), +s: M.Bits(), +ok: {bits_parcel(k, r) == bits_parcel(l, s) : M.Bits()}) ->
    M.Same(Parcel, k, l, r, s):
  match k l:
    case Parcel{+a0, +a1} Parcel{+b0, +b1}:
      parcel_parcel_bits_inj(a0, a1, b0, b1, r, s, ok)

def bits_parcels(k: +List<Parcel>, r: M.Bits()) -> M.Bits():
  match k:
    case Nil{}:
      False{} <> r
    case Con{a, b}:
      True{} <> bits_parcel(a, bits_parcels(b, r))

def parcels_con_bits_inj(+a: Parcel, +b: +List<Parcel>, +u: Parcel, +v: +List<Parcel>,
  +r: M.Bits(), +s: M.Bits(), +e0: {bits_parcel(a, bits_parcels(b, r)) == bits_parcel(u, bits_parcels(v, s)) : M.Bits()},
  last: {bits_parcels(b, r) == bits_parcels(v, s) : M.Bits()} -> M.Same(+List<Parcel>, b, v, r, s)) ->
    M.Same(+List<Parcel>, Con{a, b}, Con{u, v}, r, s):
  +p0 = {parcel_bits_inj(a, u, bits_parcels(b, r), bits_parcels(v, s), e0) :
    M.Same(Parcel, a, u, bits_parcels(b, r), bits_parcels(v, s))}
  +e1 = {M.snd({a == u : Parcel}, {bits_parcels(b, r) == bits_parcels(v, s) : M.Bits()}, p0) : {bits_parcels(b, r) == bits_parcels(v, s) : M.Bits()}}
  +p1 = {last(e1) :
    M.Same(+List<Parcel>, b, v, r, s)}
  +e2 = {M.snd({b == v : +List<Parcel>}, {r == s : M.Bits()}, p1) : {r == s : M.Bits()}}
  ((
    %M.fst({a == u : Parcel}, {bits_parcels(b, r) == bits_parcels(v, s) : M.Bits()}, p0) : {Con{a, b} == Con{_, v} : +List<Parcel>};
    %M.fst({b == v : +List<Parcel>}, {r == s : M.Bits()}, p1) : {Con{a, b} == Con{a, _} : +List<Parcel>};
    {==}), e2)

def parcels_bits_inj(k: +List<Parcel>, l: +List<Parcel>, +r: M.Bits(), +s: M.Bits(), +ok: {bits_parcels(k, r) == bits_parcels(l, s) : M.Bits()}) ->
    M.Same(+List<Parcel>, k, l, r, s):
  match k l:
    case Nil{} Nil{}:
      ({==}, M.tails(False{}, False{}, r, s, ok))
    case Nil{} Con{+u, +v}:
      Empty.absurd(M.Same(+List<Parcel>, Nil{}, Con{u, v}, r, s),
        M.split_ft(r, bits_parcel(u, bits_parcels(v, s)), ok))
    case Con{+a, +b} Nil{}:
      Empty.absurd(M.Same(+List<Parcel>, Con{a, b}, Nil{}, r, s),
        M.split_tf(bits_parcel(a, bits_parcels(b, r)), s, ok))
    case Con{+a, +b} Con{+u, +v}:
      parcels_con_bits_inj(a, b, u, v, r, s, M.tails(True{}, True{}, bits_parcel(a, bits_parcels(b, r)), bits_parcel(u, bits_parcels(v, s)), ok), x => parcels_bits_inj(b, v, r, s, x))

def bits_partner(k: Partner, r: M.Bits()) -> M.Bits():
  match k:
    case Partner{a0, a1, a2}:
      M.put_nat(a0, bits_rot(a1, M.put_nat(a2, r)))

def partner_partner_bits_inj(+a0: Nat, +a1: Game.Rot, +a2: Nat, +b0: Nat, +b1: Game.Rot, +b2: Nat,
  +r: M.Bits(), +s: M.Bits(), +e0: {M.put_nat(a0, bits_rot(a1, M.put_nat(a2, r))) == M.put_nat(b0, bits_rot(b1, M.put_nat(b2, s))) : M.Bits()}) ->
    M.Same(Partner, Partner{a0, a1, a2}, Partner{b0, b1, b2}, r, s):
  +p0 = {M.nat_inj(a0, b0, bits_rot(a1, M.put_nat(a2, r)), bits_rot(b1, M.put_nat(b2, s)), e0) :
    M.Same(Nat, a0, b0, bits_rot(a1, M.put_nat(a2, r)), bits_rot(b1, M.put_nat(b2, s)))}
  +e1 = {M.snd({a0 == b0 : Nat}, {bits_rot(a1, M.put_nat(a2, r)) == bits_rot(b1, M.put_nat(b2, s)) : M.Bits()}, p0) : {bits_rot(a1, M.put_nat(a2, r)) == bits_rot(b1, M.put_nat(b2, s)) : M.Bits()}}
  +p1 = {rot_bits_inj(a1, b1, M.put_nat(a2, r), M.put_nat(b2, s), e1) :
    M.Same(Game.Rot, a1, b1, M.put_nat(a2, r), M.put_nat(b2, s))}
  +e2 = {M.snd({a1 == b1 : Game.Rot}, {M.put_nat(a2, r) == M.put_nat(b2, s) : M.Bits()}, p1) : {M.put_nat(a2, r) == M.put_nat(b2, s) : M.Bits()}}
  +p2 = {M.nat_inj(a2, b2, r, s, e2) :
    M.Same(Nat, a2, b2, r, s)}
  +e3 = {M.snd({a2 == b2 : Nat}, {r == s : M.Bits()}, p2) : {r == s : M.Bits()}}
  ((
    %M.fst({a0 == b0 : Nat}, {bits_rot(a1, M.put_nat(a2, r)) == bits_rot(b1, M.put_nat(b2, s)) : M.Bits()}, p0) : {Partner{a0, a1, a2} == Partner{_, b1, b2} : Partner};
    %M.fst({a1 == b1 : Game.Rot}, {M.put_nat(a2, r) == M.put_nat(b2, s) : M.Bits()}, p1) : {Partner{a0, a1, a2} == Partner{a0, _, b2} : Partner};
    %M.fst({a2 == b2 : Nat}, {r == s : M.Bits()}, p2) : {Partner{a0, a1, a2} == Partner{a0, a1, _} : Partner};
    {==}), e3)

def partner_bits_inj(k: Partner, l: Partner, +r: M.Bits(), +s: M.Bits(), +ok: {bits_partner(k, r) == bits_partner(l, s) : M.Bits()}) ->
    M.Same(Partner, k, l, r, s):
  match k l:
    case Partner{+a0, +a1, +a2} Partner{+b0, +b1, +b2}:
      partner_partner_bits_inj(a0, a1, a2, b0, b1, b2, r, s, ok)

def bits_partners(k: +List<Partner>, r: M.Bits()) -> M.Bits():
  match k:
    case Nil{}:
      False{} <> r
    case Con{a, b}:
      True{} <> bits_partner(a, bits_partners(b, r))

def partners_con_bits_inj(+a: Partner, +b: +List<Partner>, +u: Partner, +v: +List<Partner>,
  +r: M.Bits(), +s: M.Bits(), +e0: {bits_partner(a, bits_partners(b, r)) == bits_partner(u, bits_partners(v, s)) : M.Bits()},
  last: {bits_partners(b, r) == bits_partners(v, s) : M.Bits()} -> M.Same(+List<Partner>, b, v, r, s)) ->
    M.Same(+List<Partner>, Con{a, b}, Con{u, v}, r, s):
  +p0 = {partner_bits_inj(a, u, bits_partners(b, r), bits_partners(v, s), e0) :
    M.Same(Partner, a, u, bits_partners(b, r), bits_partners(v, s))}
  +e1 = {M.snd({a == u : Partner}, {bits_partners(b, r) == bits_partners(v, s) : M.Bits()}, p0) : {bits_partners(b, r) == bits_partners(v, s) : M.Bits()}}
  +p1 = {last(e1) :
    M.Same(+List<Partner>, b, v, r, s)}
  +e2 = {M.snd({b == v : +List<Partner>}, {r == s : M.Bits()}, p1) : {r == s : M.Bits()}}
  ((
    %M.fst({a == u : Partner}, {bits_partners(b, r) == bits_partners(v, s) : M.Bits()}, p0) : {Con{a, b} == Con{_, v} : +List<Partner>};
    %M.fst({b == v : +List<Partner>}, {r == s : M.Bits()}, p1) : {Con{a, b} == Con{a, _} : +List<Partner>};
    {==}), e2)

def partners_bits_inj(k: +List<Partner>, l: +List<Partner>, +r: M.Bits(), +s: M.Bits(), +ok: {bits_partners(k, r) == bits_partners(l, s) : M.Bits()}) ->
    M.Same(+List<Partner>, k, l, r, s):
  match k l:
    case Nil{} Nil{}:
      ({==}, M.tails(False{}, False{}, r, s, ok))
    case Nil{} Con{+u, +v}:
      Empty.absurd(M.Same(+List<Partner>, Nil{}, Con{u, v}, r, s),
        M.split_ft(r, bits_partner(u, bits_partners(v, s)), ok))
    case Con{+a, +b} Nil{}:
      Empty.absurd(M.Same(+List<Partner>, Con{a, b}, Nil{}, r, s),
        M.split_tf(bits_partner(a, bits_partners(b, r)), s, ok))
    case Con{+a, +b} Con{+u, +v}:
      partners_con_bits_inj(a, b, u, v, r, s, M.tails(True{}, True{}, bits_partner(a, bits_partners(b, r)), bits_partner(u, bits_partners(v, s)), ok), x => partners_bits_inj(b, v, r, s, x))

def bits_cell(k: Cell, r: M.Bits()) -> M.Bits():
  match k:
    case Belt{a0, a1, a2}:
      True{} <> M.put_load(a0, M.put_u32(a1, M.put_nat(a2, r)))
    case Smelt{a0, a1, a2, a3, a4}:
      False{} <> True{} <> M.put_nat(a0, M.put_nat(a1, M.put_nat(a2, M.put_u32(a3, M.put_nat(a4, r)))))
    case Held{a0, a1, a2, a3, a4, a5, a6}:
      False{} <> False{} <> True{} <> bits_held(a0, M.put_nat(a1, M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, M.put_nat(a6, r)))))))
    case Lanes{a0, a1, a2, a3, a4}:
      False{} <> False{} <> False{} <> True{} <> M.put_bool(a0, bits_parcels(a1, bits_parcels(a2, bits_parcels(a3, bits_parcels(a4, r)))))
    case Stock{a0, a1, a2, a3, a4, a5, a6, a7}:
      False{} <> False{} <> False{} <> False{} <> True{} <> M.put_nat(a0, M.put_nat(a1, M.put_nat(a2, M.put_item(a3, M.put_nat(a4, bits_parcels(a5, M.put_nat(a6, M.put_bool(a7, r))))))))
    case Flips{a0, a1, a2, a3}:
      False{} <> False{} <> False{} <> False{} <> False{} <> True{} <> M.put_bool(a0, M.put_bool(a1, M.put_bool(a2, M.put_bool(a3, r))))
    case Lift{a0, a1, a2}:
      False{} <> False{} <> False{} <> False{} <> False{} <> False{} <> True{} <> M.put_u32(a0, M.put_item(a1, bits_partners(a2, r)))
    case Tray{a0, a1, a2, a3, a4, a5}:
      False{} <> False{} <> False{} <> False{} <> False{} <> False{} <> False{} <> True{} <> bits_held(a0, M.put_nat(a1, M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, r))))))
    case Still{}:
      False{} <> False{} <> False{} <> False{} <> False{} <> False{} <> False{} <> False{} <> r

def cell_belt_bits_inj(+a0: M.Load, +a1: U32, +a2: Nat, +b0: M.Load, +b1: U32, +b2: Nat,
  +r: M.Bits(), +s: M.Bits(), +e0: {M.put_load(a0, M.put_u32(a1, M.put_nat(a2, r))) == M.put_load(b0, M.put_u32(b1, M.put_nat(b2, s))) : M.Bits()}) ->
    M.Same(Cell, Belt{a0, a1, a2}, Belt{b0, b1, b2}, r, s):
  +p0 = {M.load_inj(a0, b0, M.put_u32(a1, M.put_nat(a2, r)), M.put_u32(b1, M.put_nat(b2, s)), e0) :
    M.Same(M.Load, a0, b0, M.put_u32(a1, M.put_nat(a2, r)), M.put_u32(b1, M.put_nat(b2, s)))}
  +e1 = {M.snd({a0 == b0 : M.Load}, {M.put_u32(a1, M.put_nat(a2, r)) == M.put_u32(b1, M.put_nat(b2, s)) : M.Bits()}, p0) : {M.put_u32(a1, M.put_nat(a2, r)) == M.put_u32(b1, M.put_nat(b2, s)) : M.Bits()}}
  +p1 = {M.u32_inj(a1, b1, M.put_nat(a2, r), M.put_nat(b2, s), e1) :
    M.Same(U32, a1, b1, M.put_nat(a2, r), M.put_nat(b2, s))}
  +e2 = {M.snd({a1 == b1 : U32}, {M.put_nat(a2, r) == M.put_nat(b2, s) : M.Bits()}, p1) : {M.put_nat(a2, r) == M.put_nat(b2, s) : M.Bits()}}
  +p2 = {M.nat_inj(a2, b2, r, s, e2) :
    M.Same(Nat, a2, b2, r, s)}
  +e3 = {M.snd({a2 == b2 : Nat}, {r == s : M.Bits()}, p2) : {r == s : M.Bits()}}
  ((
    %M.fst({a0 == b0 : M.Load}, {M.put_u32(a1, M.put_nat(a2, r)) == M.put_u32(b1, M.put_nat(b2, s)) : M.Bits()}, p0) : {Belt{a0, a1, a2} == Belt{_, b1, b2} : Cell};
    %M.fst({a1 == b1 : U32}, {M.put_nat(a2, r) == M.put_nat(b2, s) : M.Bits()}, p1) : {Belt{a0, a1, a2} == Belt{a0, _, b2} : Cell};
    %M.fst({a2 == b2 : Nat}, {r == s : M.Bits()}, p2) : {Belt{a0, a1, a2} == Belt{a0, a1, _} : Cell};
    {==}), e3)

def cell_smelt_bits_inj(+a0: Nat, +a1: Nat, +a2: Nat, +a3: U32, +a4: Nat, +b0: Nat, +b1: Nat, +b2: Nat, +b3: U32, +b4: Nat,
  +r: M.Bits(), +s: M.Bits(), +e0: {M.put_nat(a0, M.put_nat(a1, M.put_nat(a2, M.put_u32(a3, M.put_nat(a4, r))))) == M.put_nat(b0, M.put_nat(b1, M.put_nat(b2, M.put_u32(b3, M.put_nat(b4, s))))) : M.Bits()}) ->
    M.Same(Cell, Smelt{a0, a1, a2, a3, a4}, Smelt{b0, b1, b2, b3, b4}, r, s):
  +p0 = {M.nat_inj(a0, b0, M.put_nat(a1, M.put_nat(a2, M.put_u32(a3, M.put_nat(a4, r)))), M.put_nat(b1, M.put_nat(b2, M.put_u32(b3, M.put_nat(b4, s)))), e0) :
    M.Same(Nat, a0, b0, M.put_nat(a1, M.put_nat(a2, M.put_u32(a3, M.put_nat(a4, r)))), M.put_nat(b1, M.put_nat(b2, M.put_u32(b3, M.put_nat(b4, s)))))}
  +e1 = {M.snd({a0 == b0 : Nat}, {M.put_nat(a1, M.put_nat(a2, M.put_u32(a3, M.put_nat(a4, r)))) == M.put_nat(b1, M.put_nat(b2, M.put_u32(b3, M.put_nat(b4, s)))) : M.Bits()}, p0) : {M.put_nat(a1, M.put_nat(a2, M.put_u32(a3, M.put_nat(a4, r)))) == M.put_nat(b1, M.put_nat(b2, M.put_u32(b3, M.put_nat(b4, s)))) : M.Bits()}}
  +p1 = {M.nat_inj(a1, b1, M.put_nat(a2, M.put_u32(a3, M.put_nat(a4, r))), M.put_nat(b2, M.put_u32(b3, M.put_nat(b4, s))), e1) :
    M.Same(Nat, a1, b1, M.put_nat(a2, M.put_u32(a3, M.put_nat(a4, r))), M.put_nat(b2, M.put_u32(b3, M.put_nat(b4, s))))}
  +e2 = {M.snd({a1 == b1 : Nat}, {M.put_nat(a2, M.put_u32(a3, M.put_nat(a4, r))) == M.put_nat(b2, M.put_u32(b3, M.put_nat(b4, s))) : M.Bits()}, p1) : {M.put_nat(a2, M.put_u32(a3, M.put_nat(a4, r))) == M.put_nat(b2, M.put_u32(b3, M.put_nat(b4, s))) : M.Bits()}}
  +p2 = {M.nat_inj(a2, b2, M.put_u32(a3, M.put_nat(a4, r)), M.put_u32(b3, M.put_nat(b4, s)), e2) :
    M.Same(Nat, a2, b2, M.put_u32(a3, M.put_nat(a4, r)), M.put_u32(b3, M.put_nat(b4, s)))}
  +e3 = {M.snd({a2 == b2 : Nat}, {M.put_u32(a3, M.put_nat(a4, r)) == M.put_u32(b3, M.put_nat(b4, s)) : M.Bits()}, p2) : {M.put_u32(a3, M.put_nat(a4, r)) == M.put_u32(b3, M.put_nat(b4, s)) : M.Bits()}}
  +p3 = {M.u32_inj(a3, b3, M.put_nat(a4, r), M.put_nat(b4, s), e3) :
    M.Same(U32, a3, b3, M.put_nat(a4, r), M.put_nat(b4, s))}
  +e4 = {M.snd({a3 == b3 : U32}, {M.put_nat(a4, r) == M.put_nat(b4, s) : M.Bits()}, p3) : {M.put_nat(a4, r) == M.put_nat(b4, s) : M.Bits()}}
  +p4 = {M.nat_inj(a4, b4, r, s, e4) :
    M.Same(Nat, a4, b4, r, s)}
  +e5 = {M.snd({a4 == b4 : Nat}, {r == s : M.Bits()}, p4) : {r == s : M.Bits()}}
  ((
    %M.fst({a0 == b0 : Nat}, {M.put_nat(a1, M.put_nat(a2, M.put_u32(a3, M.put_nat(a4, r)))) == M.put_nat(b1, M.put_nat(b2, M.put_u32(b3, M.put_nat(b4, s)))) : M.Bits()}, p0) : {Smelt{a0, a1, a2, a3, a4} == Smelt{_, b1, b2, b3, b4} : Cell};
    %M.fst({a1 == b1 : Nat}, {M.put_nat(a2, M.put_u32(a3, M.put_nat(a4, r))) == M.put_nat(b2, M.put_u32(b3, M.put_nat(b4, s))) : M.Bits()}, p1) : {Smelt{a0, a1, a2, a3, a4} == Smelt{a0, _, b2, b3, b4} : Cell};
    %M.fst({a2 == b2 : Nat}, {M.put_u32(a3, M.put_nat(a4, r)) == M.put_u32(b3, M.put_nat(b4, s)) : M.Bits()}, p2) : {Smelt{a0, a1, a2, a3, a4} == Smelt{a0, a1, _, b3, b4} : Cell};
    %M.fst({a3 == b3 : U32}, {M.put_nat(a4, r) == M.put_nat(b4, s) : M.Bits()}, p3) : {Smelt{a0, a1, a2, a3, a4} == Smelt{a0, a1, a2, _, b4} : Cell};
    %M.fst({a4 == b4 : Nat}, {r == s : M.Bits()}, p4) : {Smelt{a0, a1, a2, a3, a4} == Smelt{a0, a1, a2, a3, _} : Cell};
    {==}), e5)

def cell_held_bits_inj(+a0: Maybe<&2, M.Item>, +a1: Nat, +a2: Bool, +a3: Nat, +a4: Nat, +a5: Nat, +a6: Nat, +b0: Maybe<&2, M.Item>, +b1: Nat, +b2: Bool, +b3: Nat, +b4: Nat, +b5: Nat, +b6: Nat,
  +r: M.Bits(), +s: M.Bits(), +e0: {bits_held(a0, M.put_nat(a1, M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, M.put_nat(a6, r))))))) == bits_held(b0, M.put_nat(b1, M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, M.put_nat(b6, s))))))) : M.Bits()}) ->
    M.Same(Cell, Held{a0, a1, a2, a3, a4, a5, a6}, Held{b0, b1, b2, b3, b4, b5, b6}, r, s):
  +p0 = {held_bits_inj(a0, b0, M.put_nat(a1, M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, M.put_nat(a6, r)))))), M.put_nat(b1, M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, M.put_nat(b6, s)))))), e0) :
    M.Same(Maybe<&2, M.Item>, a0, b0, M.put_nat(a1, M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, M.put_nat(a6, r)))))), M.put_nat(b1, M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, M.put_nat(b6, s)))))))}
  +e1 = {M.snd({a0 == b0 : Maybe<&2, M.Item>}, {M.put_nat(a1, M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, M.put_nat(a6, r)))))) == M.put_nat(b1, M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, M.put_nat(b6, s)))))) : M.Bits()}, p0) : {M.put_nat(a1, M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, M.put_nat(a6, r)))))) == M.put_nat(b1, M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, M.put_nat(b6, s)))))) : M.Bits()}}
  +p1 = {M.nat_inj(a1, b1, M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, M.put_nat(a6, r))))), M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, M.put_nat(b6, s))))), e1) :
    M.Same(Nat, a1, b1, M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, M.put_nat(a6, r))))), M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, M.put_nat(b6, s))))))}
  +e2 = {M.snd({a1 == b1 : Nat}, {M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, M.put_nat(a6, r))))) == M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, M.put_nat(b6, s))))) : M.Bits()}, p1) : {M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, M.put_nat(a6, r))))) == M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, M.put_nat(b6, s))))) : M.Bits()}}
  +p2 = {M.bool_inj(a2, b2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, M.put_nat(a6, r)))), M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, M.put_nat(b6, s)))), e2) :
    M.Same(Bool, a2, b2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, M.put_nat(a6, r)))), M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, M.put_nat(b6, s)))))}
  +e3 = {M.snd({a2 == b2 : Bool}, {M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, M.put_nat(a6, r)))) == M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, M.put_nat(b6, s)))) : M.Bits()}, p2) : {M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, M.put_nat(a6, r)))) == M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, M.put_nat(b6, s)))) : M.Bits()}}
  +p3 = {M.nat_inj(a3, b3, M.put_nat(a4, M.put_nat(a5, M.put_nat(a6, r))), M.put_nat(b4, M.put_nat(b5, M.put_nat(b6, s))), e3) :
    M.Same(Nat, a3, b3, M.put_nat(a4, M.put_nat(a5, M.put_nat(a6, r))), M.put_nat(b4, M.put_nat(b5, M.put_nat(b6, s))))}
  +e4 = {M.snd({a3 == b3 : Nat}, {M.put_nat(a4, M.put_nat(a5, M.put_nat(a6, r))) == M.put_nat(b4, M.put_nat(b5, M.put_nat(b6, s))) : M.Bits()}, p3) : {M.put_nat(a4, M.put_nat(a5, M.put_nat(a6, r))) == M.put_nat(b4, M.put_nat(b5, M.put_nat(b6, s))) : M.Bits()}}
  +p4 = {M.nat_inj(a4, b4, M.put_nat(a5, M.put_nat(a6, r)), M.put_nat(b5, M.put_nat(b6, s)), e4) :
    M.Same(Nat, a4, b4, M.put_nat(a5, M.put_nat(a6, r)), M.put_nat(b5, M.put_nat(b6, s)))}
  +e5 = {M.snd({a4 == b4 : Nat}, {M.put_nat(a5, M.put_nat(a6, r)) == M.put_nat(b5, M.put_nat(b6, s)) : M.Bits()}, p4) : {M.put_nat(a5, M.put_nat(a6, r)) == M.put_nat(b5, M.put_nat(b6, s)) : M.Bits()}}
  +p5 = {M.nat_inj(a5, b5, M.put_nat(a6, r), M.put_nat(b6, s), e5) :
    M.Same(Nat, a5, b5, M.put_nat(a6, r), M.put_nat(b6, s))}
  +e6 = {M.snd({a5 == b5 : Nat}, {M.put_nat(a6, r) == M.put_nat(b6, s) : M.Bits()}, p5) : {M.put_nat(a6, r) == M.put_nat(b6, s) : M.Bits()}}
  +p6 = {M.nat_inj(a6, b6, r, s, e6) :
    M.Same(Nat, a6, b6, r, s)}
  +e7 = {M.snd({a6 == b6 : Nat}, {r == s : M.Bits()}, p6) : {r == s : M.Bits()}}
  ((
    %M.fst({a0 == b0 : Maybe<&2, M.Item>}, {M.put_nat(a1, M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, M.put_nat(a6, r)))))) == M.put_nat(b1, M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, M.put_nat(b6, s)))))) : M.Bits()}, p0) : {Held{a0, a1, a2, a3, a4, a5, a6} == Held{_, b1, b2, b3, b4, b5, b6} : Cell};
    %M.fst({a1 == b1 : Nat}, {M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, M.put_nat(a6, r))))) == M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, M.put_nat(b6, s))))) : M.Bits()}, p1) : {Held{a0, a1, a2, a3, a4, a5, a6} == Held{a0, _, b2, b3, b4, b5, b6} : Cell};
    %M.fst({a2 == b2 : Bool}, {M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, M.put_nat(a6, r)))) == M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, M.put_nat(b6, s)))) : M.Bits()}, p2) : {Held{a0, a1, a2, a3, a4, a5, a6} == Held{a0, a1, _, b3, b4, b5, b6} : Cell};
    %M.fst({a3 == b3 : Nat}, {M.put_nat(a4, M.put_nat(a5, M.put_nat(a6, r))) == M.put_nat(b4, M.put_nat(b5, M.put_nat(b6, s))) : M.Bits()}, p3) : {Held{a0, a1, a2, a3, a4, a5, a6} == Held{a0, a1, a2, _, b4, b5, b6} : Cell};
    %M.fst({a4 == b4 : Nat}, {M.put_nat(a5, M.put_nat(a6, r)) == M.put_nat(b5, M.put_nat(b6, s)) : M.Bits()}, p4) : {Held{a0, a1, a2, a3, a4, a5, a6} == Held{a0, a1, a2, a3, _, b5, b6} : Cell};
    %M.fst({a5 == b5 : Nat}, {M.put_nat(a6, r) == M.put_nat(b6, s) : M.Bits()}, p5) : {Held{a0, a1, a2, a3, a4, a5, a6} == Held{a0, a1, a2, a3, a4, _, b6} : Cell};
    %M.fst({a6 == b6 : Nat}, {r == s : M.Bits()}, p6) : {Held{a0, a1, a2, a3, a4, a5, a6} == Held{a0, a1, a2, a3, a4, a5, _} : Cell};
    {==}), e7)

def cell_lanes_bits_inj(+a0: Bool, +a1: +List<Parcel>, +a2: +List<Parcel>, +a3: +List<Parcel>, +a4: +List<Parcel>, +b0: Bool, +b1: +List<Parcel>, +b2: +List<Parcel>, +b3: +List<Parcel>, +b4: +List<Parcel>,
  +r: M.Bits(), +s: M.Bits(), +e0: {M.put_bool(a0, bits_parcels(a1, bits_parcels(a2, bits_parcels(a3, bits_parcels(a4, r))))) == M.put_bool(b0, bits_parcels(b1, bits_parcels(b2, bits_parcels(b3, bits_parcels(b4, s))))) : M.Bits()}) ->
    M.Same(Cell, Lanes{a0, a1, a2, a3, a4}, Lanes{b0, b1, b2, b3, b4}, r, s):
  +p0 = {M.bool_inj(a0, b0, bits_parcels(a1, bits_parcels(a2, bits_parcels(a3, bits_parcels(a4, r)))), bits_parcels(b1, bits_parcels(b2, bits_parcels(b3, bits_parcels(b4, s)))), e0) :
    M.Same(Bool, a0, b0, bits_parcels(a1, bits_parcels(a2, bits_parcels(a3, bits_parcels(a4, r)))), bits_parcels(b1, bits_parcels(b2, bits_parcels(b3, bits_parcels(b4, s)))))}
  +e1 = {M.snd({a0 == b0 : Bool}, {bits_parcels(a1, bits_parcels(a2, bits_parcels(a3, bits_parcels(a4, r)))) == bits_parcels(b1, bits_parcels(b2, bits_parcels(b3, bits_parcels(b4, s)))) : M.Bits()}, p0) : {bits_parcels(a1, bits_parcels(a2, bits_parcels(a3, bits_parcels(a4, r)))) == bits_parcels(b1, bits_parcels(b2, bits_parcels(b3, bits_parcels(b4, s)))) : M.Bits()}}
  +p1 = {parcels_bits_inj(a1, b1, bits_parcels(a2, bits_parcels(a3, bits_parcels(a4, r))), bits_parcels(b2, bits_parcels(b3, bits_parcels(b4, s))), e1) :
    M.Same(+List<Parcel>, a1, b1, bits_parcels(a2, bits_parcels(a3, bits_parcels(a4, r))), bits_parcels(b2, bits_parcels(b3, bits_parcels(b4, s))))}
  +e2 = {M.snd({a1 == b1 : +List<Parcel>}, {bits_parcels(a2, bits_parcels(a3, bits_parcels(a4, r))) == bits_parcels(b2, bits_parcels(b3, bits_parcels(b4, s))) : M.Bits()}, p1) : {bits_parcels(a2, bits_parcels(a3, bits_parcels(a4, r))) == bits_parcels(b2, bits_parcels(b3, bits_parcels(b4, s))) : M.Bits()}}
  +p2 = {parcels_bits_inj(a2, b2, bits_parcels(a3, bits_parcels(a4, r)), bits_parcels(b3, bits_parcels(b4, s)), e2) :
    M.Same(+List<Parcel>, a2, b2, bits_parcels(a3, bits_parcels(a4, r)), bits_parcels(b3, bits_parcels(b4, s)))}
  +e3 = {M.snd({a2 == b2 : +List<Parcel>}, {bits_parcels(a3, bits_parcels(a4, r)) == bits_parcels(b3, bits_parcels(b4, s)) : M.Bits()}, p2) : {bits_parcels(a3, bits_parcels(a4, r)) == bits_parcels(b3, bits_parcels(b4, s)) : M.Bits()}}
  +p3 = {parcels_bits_inj(a3, b3, bits_parcels(a4, r), bits_parcels(b4, s), e3) :
    M.Same(+List<Parcel>, a3, b3, bits_parcels(a4, r), bits_parcels(b4, s))}
  +e4 = {M.snd({a3 == b3 : +List<Parcel>}, {bits_parcels(a4, r) == bits_parcels(b4, s) : M.Bits()}, p3) : {bits_parcels(a4, r) == bits_parcels(b4, s) : M.Bits()}}
  +p4 = {parcels_bits_inj(a4, b4, r, s, e4) :
    M.Same(+List<Parcel>, a4, b4, r, s)}
  +e5 = {M.snd({a4 == b4 : +List<Parcel>}, {r == s : M.Bits()}, p4) : {r == s : M.Bits()}}
  ((
    %M.fst({a0 == b0 : Bool}, {bits_parcels(a1, bits_parcels(a2, bits_parcels(a3, bits_parcels(a4, r)))) == bits_parcels(b1, bits_parcels(b2, bits_parcels(b3, bits_parcels(b4, s)))) : M.Bits()}, p0) : {Lanes{a0, a1, a2, a3, a4} == Lanes{_, b1, b2, b3, b4} : Cell};
    %M.fst({a1 == b1 : +List<Parcel>}, {bits_parcels(a2, bits_parcels(a3, bits_parcels(a4, r))) == bits_parcels(b2, bits_parcels(b3, bits_parcels(b4, s))) : M.Bits()}, p1) : {Lanes{a0, a1, a2, a3, a4} == Lanes{a0, _, b2, b3, b4} : Cell};
    %M.fst({a2 == b2 : +List<Parcel>}, {bits_parcels(a3, bits_parcels(a4, r)) == bits_parcels(b3, bits_parcels(b4, s)) : M.Bits()}, p2) : {Lanes{a0, a1, a2, a3, a4} == Lanes{a0, a1, _, b3, b4} : Cell};
    %M.fst({a3 == b3 : +List<Parcel>}, {bits_parcels(a4, r) == bits_parcels(b4, s) : M.Bits()}, p3) : {Lanes{a0, a1, a2, a3, a4} == Lanes{a0, a1, a2, _, b4} : Cell};
    %M.fst({a4 == b4 : +List<Parcel>}, {r == s : M.Bits()}, p4) : {Lanes{a0, a1, a2, a3, a4} == Lanes{a0, a1, a2, a3, _} : Cell};
    {==}), e5)

def cell_stock_bits_inj(+a0: Nat, +a1: Nat, +a2: Nat, +a3: M.Item, +a4: Nat, +a5: +List<Parcel>, +a6: Nat, +a7: Bool, +b0: Nat, +b1: Nat, +b2: Nat, +b3: M.Item, +b4: Nat, +b5: +List<Parcel>, +b6: Nat, +b7: Bool,
  +r: M.Bits(), +s: M.Bits(), +e0: {M.put_nat(a0, M.put_nat(a1, M.put_nat(a2, M.put_item(a3, M.put_nat(a4, bits_parcels(a5, M.put_nat(a6, M.put_bool(a7, r)))))))) == M.put_nat(b0, M.put_nat(b1, M.put_nat(b2, M.put_item(b3, M.put_nat(b4, bits_parcels(b5, M.put_nat(b6, M.put_bool(b7, s)))))))) : M.Bits()}) ->
    M.Same(Cell, Stock{a0, a1, a2, a3, a4, a5, a6, a7}, Stock{b0, b1, b2, b3, b4, b5, b6, b7}, r, s):
  +p0 = {M.nat_inj(a0, b0, M.put_nat(a1, M.put_nat(a2, M.put_item(a3, M.put_nat(a4, bits_parcels(a5, M.put_nat(a6, M.put_bool(a7, r))))))), M.put_nat(b1, M.put_nat(b2, M.put_item(b3, M.put_nat(b4, bits_parcels(b5, M.put_nat(b6, M.put_bool(b7, s))))))), e0) :
    M.Same(Nat, a0, b0, M.put_nat(a1, M.put_nat(a2, M.put_item(a3, M.put_nat(a4, bits_parcels(a5, M.put_nat(a6, M.put_bool(a7, r))))))), M.put_nat(b1, M.put_nat(b2, M.put_item(b3, M.put_nat(b4, bits_parcels(b5, M.put_nat(b6, M.put_bool(b7, s))))))))}
  +e1 = {M.snd({a0 == b0 : Nat}, {M.put_nat(a1, M.put_nat(a2, M.put_item(a3, M.put_nat(a4, bits_parcels(a5, M.put_nat(a6, M.put_bool(a7, r))))))) == M.put_nat(b1, M.put_nat(b2, M.put_item(b3, M.put_nat(b4, bits_parcels(b5, M.put_nat(b6, M.put_bool(b7, s))))))) : M.Bits()}, p0) : {M.put_nat(a1, M.put_nat(a2, M.put_item(a3, M.put_nat(a4, bits_parcels(a5, M.put_nat(a6, M.put_bool(a7, r))))))) == M.put_nat(b1, M.put_nat(b2, M.put_item(b3, M.put_nat(b4, bits_parcels(b5, M.put_nat(b6, M.put_bool(b7, s))))))) : M.Bits()}}
  +p1 = {M.nat_inj(a1, b1, M.put_nat(a2, M.put_item(a3, M.put_nat(a4, bits_parcels(a5, M.put_nat(a6, M.put_bool(a7, r)))))), M.put_nat(b2, M.put_item(b3, M.put_nat(b4, bits_parcels(b5, M.put_nat(b6, M.put_bool(b7, s)))))), e1) :
    M.Same(Nat, a1, b1, M.put_nat(a2, M.put_item(a3, M.put_nat(a4, bits_parcels(a5, M.put_nat(a6, M.put_bool(a7, r)))))), M.put_nat(b2, M.put_item(b3, M.put_nat(b4, bits_parcels(b5, M.put_nat(b6, M.put_bool(b7, s)))))))}
  +e2 = {M.snd({a1 == b1 : Nat}, {M.put_nat(a2, M.put_item(a3, M.put_nat(a4, bits_parcels(a5, M.put_nat(a6, M.put_bool(a7, r)))))) == M.put_nat(b2, M.put_item(b3, M.put_nat(b4, bits_parcels(b5, M.put_nat(b6, M.put_bool(b7, s)))))) : M.Bits()}, p1) : {M.put_nat(a2, M.put_item(a3, M.put_nat(a4, bits_parcels(a5, M.put_nat(a6, M.put_bool(a7, r)))))) == M.put_nat(b2, M.put_item(b3, M.put_nat(b4, bits_parcels(b5, M.put_nat(b6, M.put_bool(b7, s)))))) : M.Bits()}}
  +p2 = {M.nat_inj(a2, b2, M.put_item(a3, M.put_nat(a4, bits_parcels(a5, M.put_nat(a6, M.put_bool(a7, r))))), M.put_item(b3, M.put_nat(b4, bits_parcels(b5, M.put_nat(b6, M.put_bool(b7, s))))), e2) :
    M.Same(Nat, a2, b2, M.put_item(a3, M.put_nat(a4, bits_parcels(a5, M.put_nat(a6, M.put_bool(a7, r))))), M.put_item(b3, M.put_nat(b4, bits_parcels(b5, M.put_nat(b6, M.put_bool(b7, s))))))}
  +e3 = {M.snd({a2 == b2 : Nat}, {M.put_item(a3, M.put_nat(a4, bits_parcels(a5, M.put_nat(a6, M.put_bool(a7, r))))) == M.put_item(b3, M.put_nat(b4, bits_parcels(b5, M.put_nat(b6, M.put_bool(b7, s))))) : M.Bits()}, p2) : {M.put_item(a3, M.put_nat(a4, bits_parcels(a5, M.put_nat(a6, M.put_bool(a7, r))))) == M.put_item(b3, M.put_nat(b4, bits_parcels(b5, M.put_nat(b6, M.put_bool(b7, s))))) : M.Bits()}}
  +p3 = {M.item_inj(a3, b3, M.put_nat(a4, bits_parcels(a5, M.put_nat(a6, M.put_bool(a7, r)))), M.put_nat(b4, bits_parcels(b5, M.put_nat(b6, M.put_bool(b7, s)))), e3) :
    M.Same(M.Item, a3, b3, M.put_nat(a4, bits_parcels(a5, M.put_nat(a6, M.put_bool(a7, r)))), M.put_nat(b4, bits_parcels(b5, M.put_nat(b6, M.put_bool(b7, s)))))}
  +e4 = {M.snd({a3 == b3 : M.Item}, {M.put_nat(a4, bits_parcels(a5, M.put_nat(a6, M.put_bool(a7, r)))) == M.put_nat(b4, bits_parcels(b5, M.put_nat(b6, M.put_bool(b7, s)))) : M.Bits()}, p3) : {M.put_nat(a4, bits_parcels(a5, M.put_nat(a6, M.put_bool(a7, r)))) == M.put_nat(b4, bits_parcels(b5, M.put_nat(b6, M.put_bool(b7, s)))) : M.Bits()}}
  +p4 = {M.nat_inj(a4, b4, bits_parcels(a5, M.put_nat(a6, M.put_bool(a7, r))), bits_parcels(b5, M.put_nat(b6, M.put_bool(b7, s))), e4) :
    M.Same(Nat, a4, b4, bits_parcels(a5, M.put_nat(a6, M.put_bool(a7, r))), bits_parcels(b5, M.put_nat(b6, M.put_bool(b7, s))))}
  +e5 = {M.snd({a4 == b4 : Nat}, {bits_parcels(a5, M.put_nat(a6, M.put_bool(a7, r))) == bits_parcels(b5, M.put_nat(b6, M.put_bool(b7, s))) : M.Bits()}, p4) : {bits_parcels(a5, M.put_nat(a6, M.put_bool(a7, r))) == bits_parcels(b5, M.put_nat(b6, M.put_bool(b7, s))) : M.Bits()}}
  +p5 = {parcels_bits_inj(a5, b5, M.put_nat(a6, M.put_bool(a7, r)), M.put_nat(b6, M.put_bool(b7, s)), e5) :
    M.Same(+List<Parcel>, a5, b5, M.put_nat(a6, M.put_bool(a7, r)), M.put_nat(b6, M.put_bool(b7, s)))}
  +e6 = {M.snd({a5 == b5 : +List<Parcel>}, {M.put_nat(a6, M.put_bool(a7, r)) == M.put_nat(b6, M.put_bool(b7, s)) : M.Bits()}, p5) : {M.put_nat(a6, M.put_bool(a7, r)) == M.put_nat(b6, M.put_bool(b7, s)) : M.Bits()}}
  +p6 = {M.nat_inj(a6, b6, M.put_bool(a7, r), M.put_bool(b7, s), e6) :
    M.Same(Nat, a6, b6, M.put_bool(a7, r), M.put_bool(b7, s))}
  +e7 = {M.snd({a6 == b6 : Nat}, {M.put_bool(a7, r) == M.put_bool(b7, s) : M.Bits()}, p6) : {M.put_bool(a7, r) == M.put_bool(b7, s) : M.Bits()}}
  +p7 = {M.bool_inj(a7, b7, r, s, e7) :
    M.Same(Bool, a7, b7, r, s)}
  +e8 = {M.snd({a7 == b7 : Bool}, {r == s : M.Bits()}, p7) : {r == s : M.Bits()}}
  ((
    %M.fst({a0 == b0 : Nat}, {M.put_nat(a1, M.put_nat(a2, M.put_item(a3, M.put_nat(a4, bits_parcels(a5, M.put_nat(a6, M.put_bool(a7, r))))))) == M.put_nat(b1, M.put_nat(b2, M.put_item(b3, M.put_nat(b4, bits_parcels(b5, M.put_nat(b6, M.put_bool(b7, s))))))) : M.Bits()}, p0) : {Stock{a0, a1, a2, a3, a4, a5, a6, a7} == Stock{_, b1, b2, b3, b4, b5, b6, b7} : Cell};
    %M.fst({a1 == b1 : Nat}, {M.put_nat(a2, M.put_item(a3, M.put_nat(a4, bits_parcels(a5, M.put_nat(a6, M.put_bool(a7, r)))))) == M.put_nat(b2, M.put_item(b3, M.put_nat(b4, bits_parcels(b5, M.put_nat(b6, M.put_bool(b7, s)))))) : M.Bits()}, p1) : {Stock{a0, a1, a2, a3, a4, a5, a6, a7} == Stock{a0, _, b2, b3, b4, b5, b6, b7} : Cell};
    %M.fst({a2 == b2 : Nat}, {M.put_item(a3, M.put_nat(a4, bits_parcels(a5, M.put_nat(a6, M.put_bool(a7, r))))) == M.put_item(b3, M.put_nat(b4, bits_parcels(b5, M.put_nat(b6, M.put_bool(b7, s))))) : M.Bits()}, p2) : {Stock{a0, a1, a2, a3, a4, a5, a6, a7} == Stock{a0, a1, _, b3, b4, b5, b6, b7} : Cell};
    %M.fst({a3 == b3 : M.Item}, {M.put_nat(a4, bits_parcels(a5, M.put_nat(a6, M.put_bool(a7, r)))) == M.put_nat(b4, bits_parcels(b5, M.put_nat(b6, M.put_bool(b7, s)))) : M.Bits()}, p3) : {Stock{a0, a1, a2, a3, a4, a5, a6, a7} == Stock{a0, a1, a2, _, b4, b5, b6, b7} : Cell};
    %M.fst({a4 == b4 : Nat}, {bits_parcels(a5, M.put_nat(a6, M.put_bool(a7, r))) == bits_parcels(b5, M.put_nat(b6, M.put_bool(b7, s))) : M.Bits()}, p4) : {Stock{a0, a1, a2, a3, a4, a5, a6, a7} == Stock{a0, a1, a2, a3, _, b5, b6, b7} : Cell};
    %M.fst({a5 == b5 : +List<Parcel>}, {M.put_nat(a6, M.put_bool(a7, r)) == M.put_nat(b6, M.put_bool(b7, s)) : M.Bits()}, p5) : {Stock{a0, a1, a2, a3, a4, a5, a6, a7} == Stock{a0, a1, a2, a3, a4, _, b6, b7} : Cell};
    %M.fst({a6 == b6 : Nat}, {M.put_bool(a7, r) == M.put_bool(b7, s) : M.Bits()}, p6) : {Stock{a0, a1, a2, a3, a4, a5, a6, a7} == Stock{a0, a1, a2, a3, a4, a5, _, b7} : Cell};
    %M.fst({a7 == b7 : Bool}, {r == s : M.Bits()}, p7) : {Stock{a0, a1, a2, a3, a4, a5, a6, a7} == Stock{a0, a1, a2, a3, a4, a5, a6, _} : Cell};
    {==}), e8)

def cell_flips_bits_inj(+a0: Bool, +a1: Bool, +a2: Bool, +a3: Bool, +b0: Bool, +b1: Bool, +b2: Bool, +b3: Bool,
  +r: M.Bits(), +s: M.Bits(), +e0: {M.put_bool(a0, M.put_bool(a1, M.put_bool(a2, M.put_bool(a3, r)))) == M.put_bool(b0, M.put_bool(b1, M.put_bool(b2, M.put_bool(b3, s)))) : M.Bits()}) ->
    M.Same(Cell, Flips{a0, a1, a2, a3}, Flips{b0, b1, b2, b3}, r, s):
  +p0 = {M.bool_inj(a0, b0, M.put_bool(a1, M.put_bool(a2, M.put_bool(a3, r))), M.put_bool(b1, M.put_bool(b2, M.put_bool(b3, s))), e0) :
    M.Same(Bool, a0, b0, M.put_bool(a1, M.put_bool(a2, M.put_bool(a3, r))), M.put_bool(b1, M.put_bool(b2, M.put_bool(b3, s))))}
  +e1 = {M.snd({a0 == b0 : Bool}, {M.put_bool(a1, M.put_bool(a2, M.put_bool(a3, r))) == M.put_bool(b1, M.put_bool(b2, M.put_bool(b3, s))) : M.Bits()}, p0) : {M.put_bool(a1, M.put_bool(a2, M.put_bool(a3, r))) == M.put_bool(b1, M.put_bool(b2, M.put_bool(b3, s))) : M.Bits()}}
  +p1 = {M.bool_inj(a1, b1, M.put_bool(a2, M.put_bool(a3, r)), M.put_bool(b2, M.put_bool(b3, s)), e1) :
    M.Same(Bool, a1, b1, M.put_bool(a2, M.put_bool(a3, r)), M.put_bool(b2, M.put_bool(b3, s)))}
  +e2 = {M.snd({a1 == b1 : Bool}, {M.put_bool(a2, M.put_bool(a3, r)) == M.put_bool(b2, M.put_bool(b3, s)) : M.Bits()}, p1) : {M.put_bool(a2, M.put_bool(a3, r)) == M.put_bool(b2, M.put_bool(b3, s)) : M.Bits()}}
  +p2 = {M.bool_inj(a2, b2, M.put_bool(a3, r), M.put_bool(b3, s), e2) :
    M.Same(Bool, a2, b2, M.put_bool(a3, r), M.put_bool(b3, s))}
  +e3 = {M.snd({a2 == b2 : Bool}, {M.put_bool(a3, r) == M.put_bool(b3, s) : M.Bits()}, p2) : {M.put_bool(a3, r) == M.put_bool(b3, s) : M.Bits()}}
  +p3 = {M.bool_inj(a3, b3, r, s, e3) :
    M.Same(Bool, a3, b3, r, s)}
  +e4 = {M.snd({a3 == b3 : Bool}, {r == s : M.Bits()}, p3) : {r == s : M.Bits()}}
  ((
    %M.fst({a0 == b0 : Bool}, {M.put_bool(a1, M.put_bool(a2, M.put_bool(a3, r))) == M.put_bool(b1, M.put_bool(b2, M.put_bool(b3, s))) : M.Bits()}, p0) : {Flips{a0, a1, a2, a3} == Flips{_, b1, b2, b3} : Cell};
    %M.fst({a1 == b1 : Bool}, {M.put_bool(a2, M.put_bool(a3, r)) == M.put_bool(b2, M.put_bool(b3, s)) : M.Bits()}, p1) : {Flips{a0, a1, a2, a3} == Flips{a0, _, b2, b3} : Cell};
    %M.fst({a2 == b2 : Bool}, {M.put_bool(a3, r) == M.put_bool(b3, s) : M.Bits()}, p2) : {Flips{a0, a1, a2, a3} == Flips{a0, a1, _, b3} : Cell};
    %M.fst({a3 == b3 : Bool}, {r == s : M.Bits()}, p3) : {Flips{a0, a1, a2, a3} == Flips{a0, a1, a2, _} : Cell};
    {==}), e4)

def cell_lift_bits_inj(+a0: U32, +a1: M.Item, +a2: +List<Partner>, +b0: U32, +b1: M.Item, +b2: +List<Partner>,
  +r: M.Bits(), +s: M.Bits(), +e0: {M.put_u32(a0, M.put_item(a1, bits_partners(a2, r))) == M.put_u32(b0, M.put_item(b1, bits_partners(b2, s))) : M.Bits()}) ->
    M.Same(Cell, Lift{a0, a1, a2}, Lift{b0, b1, b2}, r, s):
  +p0 = {M.u32_inj(a0, b0, M.put_item(a1, bits_partners(a2, r)), M.put_item(b1, bits_partners(b2, s)), e0) :
    M.Same(U32, a0, b0, M.put_item(a1, bits_partners(a2, r)), M.put_item(b1, bits_partners(b2, s)))}
  +e1 = {M.snd({a0 == b0 : U32}, {M.put_item(a1, bits_partners(a2, r)) == M.put_item(b1, bits_partners(b2, s)) : M.Bits()}, p0) : {M.put_item(a1, bits_partners(a2, r)) == M.put_item(b1, bits_partners(b2, s)) : M.Bits()}}
  +p1 = {M.item_inj(a1, b1, bits_partners(a2, r), bits_partners(b2, s), e1) :
    M.Same(M.Item, a1, b1, bits_partners(a2, r), bits_partners(b2, s))}
  +e2 = {M.snd({a1 == b1 : M.Item}, {bits_partners(a2, r) == bits_partners(b2, s) : M.Bits()}, p1) : {bits_partners(a2, r) == bits_partners(b2, s) : M.Bits()}}
  +p2 = {partners_bits_inj(a2, b2, r, s, e2) :
    M.Same(+List<Partner>, a2, b2, r, s)}
  +e3 = {M.snd({a2 == b2 : +List<Partner>}, {r == s : M.Bits()}, p2) : {r == s : M.Bits()}}
  ((
    %M.fst({a0 == b0 : U32}, {M.put_item(a1, bits_partners(a2, r)) == M.put_item(b1, bits_partners(b2, s)) : M.Bits()}, p0) : {Lift{a0, a1, a2} == Lift{_, b1, b2} : Cell};
    %M.fst({a1 == b1 : M.Item}, {bits_partners(a2, r) == bits_partners(b2, s) : M.Bits()}, p1) : {Lift{a0, a1, a2} == Lift{a0, _, b2} : Cell};
    %M.fst({a2 == b2 : +List<Partner>}, {r == s : M.Bits()}, p2) : {Lift{a0, a1, a2} == Lift{a0, a1, _} : Cell};
    {==}), e3)

def cell_tray_bits_inj(+a0: Maybe<&2, M.Item>, +a1: Nat, +a2: Bool, +a3: Nat, +a4: Nat, +a5: Nat, +b0: Maybe<&2, M.Item>, +b1: Nat, +b2: Bool, +b3: Nat, +b4: Nat, +b5: Nat,
  +r: M.Bits(), +s: M.Bits(), +e0: {bits_held(a0, M.put_nat(a1, M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, r)))))) == bits_held(b0, M.put_nat(b1, M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, s)))))) : M.Bits()}) ->
    M.Same(Cell, Tray{a0, a1, a2, a3, a4, a5}, Tray{b0, b1, b2, b3, b4, b5}, r, s):
  +p0 = {held_bits_inj(a0, b0, M.put_nat(a1, M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, r))))), M.put_nat(b1, M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, s))))), e0) :
    M.Same(Maybe<&2, M.Item>, a0, b0, M.put_nat(a1, M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, r))))), M.put_nat(b1, M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, s))))))}
  +e1 = {M.snd({a0 == b0 : Maybe<&2, M.Item>}, {M.put_nat(a1, M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, r))))) == M.put_nat(b1, M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, s))))) : M.Bits()}, p0) : {M.put_nat(a1, M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, r))))) == M.put_nat(b1, M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, s))))) : M.Bits()}}
  +p1 = {M.nat_inj(a1, b1, M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, r)))), M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, s)))), e1) :
    M.Same(Nat, a1, b1, M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, r)))), M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, s)))))}
  +e2 = {M.snd({a1 == b1 : Nat}, {M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, r)))) == M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, s)))) : M.Bits()}, p1) : {M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, r)))) == M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, s)))) : M.Bits()}}
  +p2 = {M.bool_inj(a2, b2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, r))), M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, s))), e2) :
    M.Same(Bool, a2, b2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, r))), M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, s))))}
  +e3 = {M.snd({a2 == b2 : Bool}, {M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, r))) == M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, s))) : M.Bits()}, p2) : {M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, r))) == M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, s))) : M.Bits()}}
  +p3 = {M.nat_inj(a3, b3, M.put_nat(a4, M.put_nat(a5, r)), M.put_nat(b4, M.put_nat(b5, s)), e3) :
    M.Same(Nat, a3, b3, M.put_nat(a4, M.put_nat(a5, r)), M.put_nat(b4, M.put_nat(b5, s)))}
  +e4 = {M.snd({a3 == b3 : Nat}, {M.put_nat(a4, M.put_nat(a5, r)) == M.put_nat(b4, M.put_nat(b5, s)) : M.Bits()}, p3) : {M.put_nat(a4, M.put_nat(a5, r)) == M.put_nat(b4, M.put_nat(b5, s)) : M.Bits()}}
  +p4 = {M.nat_inj(a4, b4, M.put_nat(a5, r), M.put_nat(b5, s), e4) :
    M.Same(Nat, a4, b4, M.put_nat(a5, r), M.put_nat(b5, s))}
  +e5 = {M.snd({a4 == b4 : Nat}, {M.put_nat(a5, r) == M.put_nat(b5, s) : M.Bits()}, p4) : {M.put_nat(a5, r) == M.put_nat(b5, s) : M.Bits()}}
  +p5 = {M.nat_inj(a5, b5, r, s, e5) :
    M.Same(Nat, a5, b5, r, s)}
  +e6 = {M.snd({a5 == b5 : Nat}, {r == s : M.Bits()}, p5) : {r == s : M.Bits()}}
  ((
    %M.fst({a0 == b0 : Maybe<&2, M.Item>}, {M.put_nat(a1, M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, r))))) == M.put_nat(b1, M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, s))))) : M.Bits()}, p0) : {Tray{a0, a1, a2, a3, a4, a5} == Tray{_, b1, b2, b3, b4, b5} : Cell};
    %M.fst({a1 == b1 : Nat}, {M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, r)))) == M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, s)))) : M.Bits()}, p1) : {Tray{a0, a1, a2, a3, a4, a5} == Tray{a0, _, b2, b3, b4, b5} : Cell};
    %M.fst({a2 == b2 : Bool}, {M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, r))) == M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, s))) : M.Bits()}, p2) : {Tray{a0, a1, a2, a3, a4, a5} == Tray{a0, a1, _, b3, b4, b5} : Cell};
    %M.fst({a3 == b3 : Nat}, {M.put_nat(a4, M.put_nat(a5, r)) == M.put_nat(b4, M.put_nat(b5, s)) : M.Bits()}, p3) : {Tray{a0, a1, a2, a3, a4, a5} == Tray{a0, a1, a2, _, b4, b5} : Cell};
    %M.fst({a4 == b4 : Nat}, {M.put_nat(a5, r) == M.put_nat(b5, s) : M.Bits()}, p4) : {Tray{a0, a1, a2, a3, a4, a5} == Tray{a0, a1, a2, a3, _, b5} : Cell};
    %M.fst({a5 == b5 : Nat}, {r == s : M.Bits()}, p5) : {Tray{a0, a1, a2, a3, a4, a5} == Tray{a0, a1, a2, a3, a4, _} : Cell};
    {==}), e6)

def cell_bits_inj(k: Cell, l: Cell, +r: M.Bits(), +s: M.Bits(), +ok: {bits_cell(k, r) == bits_cell(l, s) : M.Bits()}) ->
    M.Same(Cell, k, l, r, s):
  match k l:
    case Belt{+a0, +a1, +a2} Belt{+b0, +b1, +b2}:
      cell_belt_bits_inj(a0, a1, a2, b0, b1, b2, r, s, M.tails(True{}, True{}, M.put_load(a0, M.put_u32(a1, M.put_nat(a2, r))), M.put_load(b0, M.put_u32(b1, M.put_nat(b2, s))), ok))
    case Belt{+a0, +a1, +a2} Smelt{+b0, +b1, +b2, +b3, +b4}:
      Empty.absurd(M.Same(Cell, Belt{a0, a1, a2}, Smelt{b0, b1, b2, b3, b4}, r, s),
        M.split_tf(M.put_load(a0, M.put_u32(a1, M.put_nat(a2, r))), True{} <> M.put_nat(b0, M.put_nat(b1, M.put_nat(b2, M.put_u32(b3, M.put_nat(b4, s))))), ok))
    case Belt{+a0, +a1, +a2} Held{+b0, +b1, +b2, +b3, +b4, +b5, +b6}:
      Empty.absurd(M.Same(Cell, Belt{a0, a1, a2}, Held{b0, b1, b2, b3, b4, b5, b6}, r, s),
        M.split_tf(M.put_load(a0, M.put_u32(a1, M.put_nat(a2, r))), False{} <> True{} <> bits_held(b0, M.put_nat(b1, M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, M.put_nat(b6, s))))))), ok))
    case Belt{+a0, +a1, +a2} Lanes{+b0, +b1, +b2, +b3, +b4}:
      Empty.absurd(M.Same(Cell, Belt{a0, a1, a2}, Lanes{b0, b1, b2, b3, b4}, r, s),
        M.split_tf(M.put_load(a0, M.put_u32(a1, M.put_nat(a2, r))), False{} <> False{} <> True{} <> M.put_bool(b0, bits_parcels(b1, bits_parcels(b2, bits_parcels(b3, bits_parcels(b4, s))))), ok))
    case Belt{+a0, +a1, +a2} Stock{+b0, +b1, +b2, +b3, +b4, +b5, +b6, +b7}:
      Empty.absurd(M.Same(Cell, Belt{a0, a1, a2}, Stock{b0, b1, b2, b3, b4, b5, b6, b7}, r, s),
        M.split_tf(M.put_load(a0, M.put_u32(a1, M.put_nat(a2, r))), False{} <> False{} <> False{} <> True{} <> M.put_nat(b0, M.put_nat(b1, M.put_nat(b2, M.put_item(b3, M.put_nat(b4, bits_parcels(b5, M.put_nat(b6, M.put_bool(b7, s)))))))), ok))
    case Belt{+a0, +a1, +a2} Flips{+b0, +b1, +b2, +b3}:
      Empty.absurd(M.Same(Cell, Belt{a0, a1, a2}, Flips{b0, b1, b2, b3}, r, s),
        M.split_tf(M.put_load(a0, M.put_u32(a1, M.put_nat(a2, r))), False{} <> False{} <> False{} <> False{} <> True{} <> M.put_bool(b0, M.put_bool(b1, M.put_bool(b2, M.put_bool(b3, s)))), ok))
    case Belt{+a0, +a1, +a2} Lift{+b0, +b1, +b2}:
      Empty.absurd(M.Same(Cell, Belt{a0, a1, a2}, Lift{b0, b1, b2}, r, s),
        M.split_tf(M.put_load(a0, M.put_u32(a1, M.put_nat(a2, r))), False{} <> False{} <> False{} <> False{} <> False{} <> True{} <> M.put_u32(b0, M.put_item(b1, bits_partners(b2, s))), ok))
    case Belt{+a0, +a1, +a2} Tray{+b0, +b1, +b2, +b3, +b4, +b5}:
      Empty.absurd(M.Same(Cell, Belt{a0, a1, a2}, Tray{b0, b1, b2, b3, b4, b5}, r, s),
        M.split_tf(M.put_load(a0, M.put_u32(a1, M.put_nat(a2, r))), False{} <> False{} <> False{} <> False{} <> False{} <> False{} <> True{} <> bits_held(b0, M.put_nat(b1, M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, s)))))), ok))
    case Belt{+a0, +a1, +a2} Still{}:
      Empty.absurd(M.Same(Cell, Belt{a0, a1, a2}, Still{}, r, s),
        M.split_tf(M.put_load(a0, M.put_u32(a1, M.put_nat(a2, r))), False{} <> False{} <> False{} <> False{} <> False{} <> False{} <> False{} <> s, ok))
    case Smelt{+a0, +a1, +a2, +a3, +a4} Belt{+b0, +b1, +b2}:
      Empty.absurd(M.Same(Cell, Smelt{a0, a1, a2, a3, a4}, Belt{b0, b1, b2}, r, s),
        M.split_ft(True{} <> M.put_nat(a0, M.put_nat(a1, M.put_nat(a2, M.put_u32(a3, M.put_nat(a4, r))))), M.put_load(b0, M.put_u32(b1, M.put_nat(b2, s))), ok))
    case Smelt{+a0, +a1, +a2, +a3, +a4} Smelt{+b0, +b1, +b2, +b3, +b4}:
      cell_smelt_bits_inj(a0, a1, a2, a3, a4, b0, b1, b2, b3, b4, r, s, M.tails(True{}, True{}, M.put_nat(a0, M.put_nat(a1, M.put_nat(a2, M.put_u32(a3, M.put_nat(a4, r))))), M.put_nat(b0, M.put_nat(b1, M.put_nat(b2, M.put_u32(b3, M.put_nat(b4, s))))), M.tails(False{}, False{}, True{} <> M.put_nat(a0, M.put_nat(a1, M.put_nat(a2, M.put_u32(a3, M.put_nat(a4, r))))), True{} <> M.put_nat(b0, M.put_nat(b1, M.put_nat(b2, M.put_u32(b3, M.put_nat(b4, s))))), ok)))
    case Smelt{+a0, +a1, +a2, +a3, +a4} Held{+b0, +b1, +b2, +b3, +b4, +b5, +b6}:
      Empty.absurd(M.Same(Cell, Smelt{a0, a1, a2, a3, a4}, Held{b0, b1, b2, b3, b4, b5, b6}, r, s),
        M.split_tf(M.put_nat(a0, M.put_nat(a1, M.put_nat(a2, M.put_u32(a3, M.put_nat(a4, r))))), True{} <> bits_held(b0, M.put_nat(b1, M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, M.put_nat(b6, s))))))), M.tails(False{}, False{}, True{} <> M.put_nat(a0, M.put_nat(a1, M.put_nat(a2, M.put_u32(a3, M.put_nat(a4, r))))), False{} <> True{} <> bits_held(b0, M.put_nat(b1, M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, M.put_nat(b6, s))))))), ok)))
    case Smelt{+a0, +a1, +a2, +a3, +a4} Lanes{+b0, +b1, +b2, +b3, +b4}:
      Empty.absurd(M.Same(Cell, Smelt{a0, a1, a2, a3, a4}, Lanes{b0, b1, b2, b3, b4}, r, s),
        M.split_tf(M.put_nat(a0, M.put_nat(a1, M.put_nat(a2, M.put_u32(a3, M.put_nat(a4, r))))), False{} <> True{} <> M.put_bool(b0, bits_parcels(b1, bits_parcels(b2, bits_parcels(b3, bits_parcels(b4, s))))), M.tails(False{}, False{}, True{} <> M.put_nat(a0, M.put_nat(a1, M.put_nat(a2, M.put_u32(a3, M.put_nat(a4, r))))), False{} <> False{} <> True{} <> M.put_bool(b0, bits_parcels(b1, bits_parcels(b2, bits_parcels(b3, bits_parcels(b4, s))))), ok)))
    case Smelt{+a0, +a1, +a2, +a3, +a4} Stock{+b0, +b1, +b2, +b3, +b4, +b5, +b6, +b7}:
      Empty.absurd(M.Same(Cell, Smelt{a0, a1, a2, a3, a4}, Stock{b0, b1, b2, b3, b4, b5, b6, b7}, r, s),
        M.split_tf(M.put_nat(a0, M.put_nat(a1, M.put_nat(a2, M.put_u32(a3, M.put_nat(a4, r))))), False{} <> False{} <> True{} <> M.put_nat(b0, M.put_nat(b1, M.put_nat(b2, M.put_item(b3, M.put_nat(b4, bits_parcels(b5, M.put_nat(b6, M.put_bool(b7, s)))))))), M.tails(False{}, False{}, True{} <> M.put_nat(a0, M.put_nat(a1, M.put_nat(a2, M.put_u32(a3, M.put_nat(a4, r))))), False{} <> False{} <> False{} <> True{} <> M.put_nat(b0, M.put_nat(b1, M.put_nat(b2, M.put_item(b3, M.put_nat(b4, bits_parcels(b5, M.put_nat(b6, M.put_bool(b7, s)))))))), ok)))
    case Smelt{+a0, +a1, +a2, +a3, +a4} Flips{+b0, +b1, +b2, +b3}:
      Empty.absurd(M.Same(Cell, Smelt{a0, a1, a2, a3, a4}, Flips{b0, b1, b2, b3}, r, s),
        M.split_tf(M.put_nat(a0, M.put_nat(a1, M.put_nat(a2, M.put_u32(a3, M.put_nat(a4, r))))), False{} <> False{} <> False{} <> True{} <> M.put_bool(b0, M.put_bool(b1, M.put_bool(b2, M.put_bool(b3, s)))), M.tails(False{}, False{}, True{} <> M.put_nat(a0, M.put_nat(a1, M.put_nat(a2, M.put_u32(a3, M.put_nat(a4, r))))), False{} <> False{} <> False{} <> False{} <> True{} <> M.put_bool(b0, M.put_bool(b1, M.put_bool(b2, M.put_bool(b3, s)))), ok)))
    case Smelt{+a0, +a1, +a2, +a3, +a4} Lift{+b0, +b1, +b2}:
      Empty.absurd(M.Same(Cell, Smelt{a0, a1, a2, a3, a4}, Lift{b0, b1, b2}, r, s),
        M.split_tf(M.put_nat(a0, M.put_nat(a1, M.put_nat(a2, M.put_u32(a3, M.put_nat(a4, r))))), False{} <> False{} <> False{} <> False{} <> True{} <> M.put_u32(b0, M.put_item(b1, bits_partners(b2, s))), M.tails(False{}, False{}, True{} <> M.put_nat(a0, M.put_nat(a1, M.put_nat(a2, M.put_u32(a3, M.put_nat(a4, r))))), False{} <> False{} <> False{} <> False{} <> False{} <> True{} <> M.put_u32(b0, M.put_item(b1, bits_partners(b2, s))), ok)))
    case Smelt{+a0, +a1, +a2, +a3, +a4} Tray{+b0, +b1, +b2, +b3, +b4, +b5}:
      Empty.absurd(M.Same(Cell, Smelt{a0, a1, a2, a3, a4}, Tray{b0, b1, b2, b3, b4, b5}, r, s),
        M.split_tf(M.put_nat(a0, M.put_nat(a1, M.put_nat(a2, M.put_u32(a3, M.put_nat(a4, r))))), False{} <> False{} <> False{} <> False{} <> False{} <> True{} <> bits_held(b0, M.put_nat(b1, M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, s)))))), M.tails(False{}, False{}, True{} <> M.put_nat(a0, M.put_nat(a1, M.put_nat(a2, M.put_u32(a3, M.put_nat(a4, r))))), False{} <> False{} <> False{} <> False{} <> False{} <> False{} <> True{} <> bits_held(b0, M.put_nat(b1, M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, s)))))), ok)))
    case Smelt{+a0, +a1, +a2, +a3, +a4} Still{}:
      Empty.absurd(M.Same(Cell, Smelt{a0, a1, a2, a3, a4}, Still{}, r, s),
        M.split_tf(M.put_nat(a0, M.put_nat(a1, M.put_nat(a2, M.put_u32(a3, M.put_nat(a4, r))))), False{} <> False{} <> False{} <> False{} <> False{} <> False{} <> s, M.tails(False{}, False{}, True{} <> M.put_nat(a0, M.put_nat(a1, M.put_nat(a2, M.put_u32(a3, M.put_nat(a4, r))))), False{} <> False{} <> False{} <> False{} <> False{} <> False{} <> False{} <> s, ok)))
    case Held{+a0, +a1, +a2, +a3, +a4, +a5, +a6} Belt{+b0, +b1, +b2}:
      Empty.absurd(M.Same(Cell, Held{a0, a1, a2, a3, a4, a5, a6}, Belt{b0, b1, b2}, r, s),
        M.split_ft(False{} <> True{} <> bits_held(a0, M.put_nat(a1, M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, M.put_nat(a6, r))))))), M.put_load(b0, M.put_u32(b1, M.put_nat(b2, s))), ok))
    case Held{+a0, +a1, +a2, +a3, +a4, +a5, +a6} Smelt{+b0, +b1, +b2, +b3, +b4}:
      Empty.absurd(M.Same(Cell, Held{a0, a1, a2, a3, a4, a5, a6}, Smelt{b0, b1, b2, b3, b4}, r, s),
        M.split_ft(True{} <> bits_held(a0, M.put_nat(a1, M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, M.put_nat(a6, r))))))), M.put_nat(b0, M.put_nat(b1, M.put_nat(b2, M.put_u32(b3, M.put_nat(b4, s))))), M.tails(False{}, False{}, False{} <> True{} <> bits_held(a0, M.put_nat(a1, M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, M.put_nat(a6, r))))))), True{} <> M.put_nat(b0, M.put_nat(b1, M.put_nat(b2, M.put_u32(b3, M.put_nat(b4, s))))), ok)))
    case Held{+a0, +a1, +a2, +a3, +a4, +a5, +a6} Held{+b0, +b1, +b2, +b3, +b4, +b5, +b6}:
      cell_held_bits_inj(a0, a1, a2, a3, a4, a5, a6, b0, b1, b2, b3, b4, b5, b6, r, s, M.tails(True{}, True{}, bits_held(a0, M.put_nat(a1, M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, M.put_nat(a6, r))))))), bits_held(b0, M.put_nat(b1, M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, M.put_nat(b6, s))))))), M.tails(False{}, False{}, True{} <> bits_held(a0, M.put_nat(a1, M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, M.put_nat(a6, r))))))), True{} <> bits_held(b0, M.put_nat(b1, M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, M.put_nat(b6, s))))))), M.tails(False{}, False{}, False{} <> True{} <> bits_held(a0, M.put_nat(a1, M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, M.put_nat(a6, r))))))), False{} <> True{} <> bits_held(b0, M.put_nat(b1, M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, M.put_nat(b6, s))))))), ok))))
    case Held{+a0, +a1, +a2, +a3, +a4, +a5, +a6} Lanes{+b0, +b1, +b2, +b3, +b4}:
      Empty.absurd(M.Same(Cell, Held{a0, a1, a2, a3, a4, a5, a6}, Lanes{b0, b1, b2, b3, b4}, r, s),
        M.split_tf(bits_held(a0, M.put_nat(a1, M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, M.put_nat(a6, r))))))), True{} <> M.put_bool(b0, bits_parcels(b1, bits_parcels(b2, bits_parcels(b3, bits_parcels(b4, s))))), M.tails(False{}, False{}, True{} <> bits_held(a0, M.put_nat(a1, M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, M.put_nat(a6, r))))))), False{} <> True{} <> M.put_bool(b0, bits_parcels(b1, bits_parcels(b2, bits_parcels(b3, bits_parcels(b4, s))))), M.tails(False{}, False{}, False{} <> True{} <> bits_held(a0, M.put_nat(a1, M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, M.put_nat(a6, r))))))), False{} <> False{} <> True{} <> M.put_bool(b0, bits_parcels(b1, bits_parcels(b2, bits_parcels(b3, bits_parcels(b4, s))))), ok))))
    case Held{+a0, +a1, +a2, +a3, +a4, +a5, +a6} Stock{+b0, +b1, +b2, +b3, +b4, +b5, +b6, +b7}:
      Empty.absurd(M.Same(Cell, Held{a0, a1, a2, a3, a4, a5, a6}, Stock{b0, b1, b2, b3, b4, b5, b6, b7}, r, s),
        M.split_tf(bits_held(a0, M.put_nat(a1, M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, M.put_nat(a6, r))))))), False{} <> True{} <> M.put_nat(b0, M.put_nat(b1, M.put_nat(b2, M.put_item(b3, M.put_nat(b4, bits_parcels(b5, M.put_nat(b6, M.put_bool(b7, s)))))))), M.tails(False{}, False{}, True{} <> bits_held(a0, M.put_nat(a1, M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, M.put_nat(a6, r))))))), False{} <> False{} <> True{} <> M.put_nat(b0, M.put_nat(b1, M.put_nat(b2, M.put_item(b3, M.put_nat(b4, bits_parcels(b5, M.put_nat(b6, M.put_bool(b7, s)))))))), M.tails(False{}, False{}, False{} <> True{} <> bits_held(a0, M.put_nat(a1, M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, M.put_nat(a6, r))))))), False{} <> False{} <> False{} <> True{} <> M.put_nat(b0, M.put_nat(b1, M.put_nat(b2, M.put_item(b3, M.put_nat(b4, bits_parcels(b5, M.put_nat(b6, M.put_bool(b7, s)))))))), ok))))
    case Held{+a0, +a1, +a2, +a3, +a4, +a5, +a6} Flips{+b0, +b1, +b2, +b3}:
      Empty.absurd(M.Same(Cell, Held{a0, a1, a2, a3, a4, a5, a6}, Flips{b0, b1, b2, b3}, r, s),
        M.split_tf(bits_held(a0, M.put_nat(a1, M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, M.put_nat(a6, r))))))), False{} <> False{} <> True{} <> M.put_bool(b0, M.put_bool(b1, M.put_bool(b2, M.put_bool(b3, s)))), M.tails(False{}, False{}, True{} <> bits_held(a0, M.put_nat(a1, M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, M.put_nat(a6, r))))))), False{} <> False{} <> False{} <> True{} <> M.put_bool(b0, M.put_bool(b1, M.put_bool(b2, M.put_bool(b3, s)))), M.tails(False{}, False{}, False{} <> True{} <> bits_held(a0, M.put_nat(a1, M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, M.put_nat(a6, r))))))), False{} <> False{} <> False{} <> False{} <> True{} <> M.put_bool(b0, M.put_bool(b1, M.put_bool(b2, M.put_bool(b3, s)))), ok))))
    case Held{+a0, +a1, +a2, +a3, +a4, +a5, +a6} Lift{+b0, +b1, +b2}:
      Empty.absurd(M.Same(Cell, Held{a0, a1, a2, a3, a4, a5, a6}, Lift{b0, b1, b2}, r, s),
        M.split_tf(bits_held(a0, M.put_nat(a1, M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, M.put_nat(a6, r))))))), False{} <> False{} <> False{} <> True{} <> M.put_u32(b0, M.put_item(b1, bits_partners(b2, s))), M.tails(False{}, False{}, True{} <> bits_held(a0, M.put_nat(a1, M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, M.put_nat(a6, r))))))), False{} <> False{} <> False{} <> False{} <> True{} <> M.put_u32(b0, M.put_item(b1, bits_partners(b2, s))), M.tails(False{}, False{}, False{} <> True{} <> bits_held(a0, M.put_nat(a1, M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, M.put_nat(a6, r))))))), False{} <> False{} <> False{} <> False{} <> False{} <> True{} <> M.put_u32(b0, M.put_item(b1, bits_partners(b2, s))), ok))))
    case Held{+a0, +a1, +a2, +a3, +a4, +a5, +a6} Tray{+b0, +b1, +b2, +b3, +b4, +b5}:
      Empty.absurd(M.Same(Cell, Held{a0, a1, a2, a3, a4, a5, a6}, Tray{b0, b1, b2, b3, b4, b5}, r, s),
        M.split_tf(bits_held(a0, M.put_nat(a1, M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, M.put_nat(a6, r))))))), False{} <> False{} <> False{} <> False{} <> True{} <> bits_held(b0, M.put_nat(b1, M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, s)))))), M.tails(False{}, False{}, True{} <> bits_held(a0, M.put_nat(a1, M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, M.put_nat(a6, r))))))), False{} <> False{} <> False{} <> False{} <> False{} <> True{} <> bits_held(b0, M.put_nat(b1, M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, s)))))), M.tails(False{}, False{}, False{} <> True{} <> bits_held(a0, M.put_nat(a1, M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, M.put_nat(a6, r))))))), False{} <> False{} <> False{} <> False{} <> False{} <> False{} <> True{} <> bits_held(b0, M.put_nat(b1, M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, s)))))), ok))))
    case Held{+a0, +a1, +a2, +a3, +a4, +a5, +a6} Still{}:
      Empty.absurd(M.Same(Cell, Held{a0, a1, a2, a3, a4, a5, a6}, Still{}, r, s),
        M.split_tf(bits_held(a0, M.put_nat(a1, M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, M.put_nat(a6, r))))))), False{} <> False{} <> False{} <> False{} <> False{} <> s, M.tails(False{}, False{}, True{} <> bits_held(a0, M.put_nat(a1, M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, M.put_nat(a6, r))))))), False{} <> False{} <> False{} <> False{} <> False{} <> False{} <> s, M.tails(False{}, False{}, False{} <> True{} <> bits_held(a0, M.put_nat(a1, M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, M.put_nat(a6, r))))))), False{} <> False{} <> False{} <> False{} <> False{} <> False{} <> False{} <> s, ok))))
    case Lanes{+a0, +a1, +a2, +a3, +a4} Belt{+b0, +b1, +b2}:
      Empty.absurd(M.Same(Cell, Lanes{a0, a1, a2, a3, a4}, Belt{b0, b1, b2}, r, s),
        M.split_ft(False{} <> False{} <> True{} <> M.put_bool(a0, bits_parcels(a1, bits_parcels(a2, bits_parcels(a3, bits_parcels(a4, r))))), M.put_load(b0, M.put_u32(b1, M.put_nat(b2, s))), ok))
    case Lanes{+a0, +a1, +a2, +a3, +a4} Smelt{+b0, +b1, +b2, +b3, +b4}:
      Empty.absurd(M.Same(Cell, Lanes{a0, a1, a2, a3, a4}, Smelt{b0, b1, b2, b3, b4}, r, s),
        M.split_ft(False{} <> True{} <> M.put_bool(a0, bits_parcels(a1, bits_parcels(a2, bits_parcels(a3, bits_parcels(a4, r))))), M.put_nat(b0, M.put_nat(b1, M.put_nat(b2, M.put_u32(b3, M.put_nat(b4, s))))), M.tails(False{}, False{}, False{} <> False{} <> True{} <> M.put_bool(a0, bits_parcels(a1, bits_parcels(a2, bits_parcels(a3, bits_parcels(a4, r))))), True{} <> M.put_nat(b0, M.put_nat(b1, M.put_nat(b2, M.put_u32(b3, M.put_nat(b4, s))))), ok)))
    case Lanes{+a0, +a1, +a2, +a3, +a4} Held{+b0, +b1, +b2, +b3, +b4, +b5, +b6}:
      Empty.absurd(M.Same(Cell, Lanes{a0, a1, a2, a3, a4}, Held{b0, b1, b2, b3, b4, b5, b6}, r, s),
        M.split_ft(True{} <> M.put_bool(a0, bits_parcels(a1, bits_parcels(a2, bits_parcels(a3, bits_parcels(a4, r))))), bits_held(b0, M.put_nat(b1, M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, M.put_nat(b6, s))))))), M.tails(False{}, False{}, False{} <> True{} <> M.put_bool(a0, bits_parcels(a1, bits_parcels(a2, bits_parcels(a3, bits_parcels(a4, r))))), True{} <> bits_held(b0, M.put_nat(b1, M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, M.put_nat(b6, s))))))), M.tails(False{}, False{}, False{} <> False{} <> True{} <> M.put_bool(a0, bits_parcels(a1, bits_parcels(a2, bits_parcels(a3, bits_parcels(a4, r))))), False{} <> True{} <> bits_held(b0, M.put_nat(b1, M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, M.put_nat(b6, s))))))), ok))))
    case Lanes{+a0, +a1, +a2, +a3, +a4} Lanes{+b0, +b1, +b2, +b3, +b4}:
      cell_lanes_bits_inj(a0, a1, a2, a3, a4, b0, b1, b2, b3, b4, r, s, M.tails(True{}, True{}, M.put_bool(a0, bits_parcels(a1, bits_parcels(a2, bits_parcels(a3, bits_parcels(a4, r))))), M.put_bool(b0, bits_parcels(b1, bits_parcels(b2, bits_parcels(b3, bits_parcels(b4, s))))), M.tails(False{}, False{}, True{} <> M.put_bool(a0, bits_parcels(a1, bits_parcels(a2, bits_parcels(a3, bits_parcels(a4, r))))), True{} <> M.put_bool(b0, bits_parcels(b1, bits_parcels(b2, bits_parcels(b3, bits_parcels(b4, s))))), M.tails(False{}, False{}, False{} <> True{} <> M.put_bool(a0, bits_parcels(a1, bits_parcels(a2, bits_parcels(a3, bits_parcels(a4, r))))), False{} <> True{} <> M.put_bool(b0, bits_parcels(b1, bits_parcels(b2, bits_parcels(b3, bits_parcels(b4, s))))), M.tails(False{}, False{}, False{} <> False{} <> True{} <> M.put_bool(a0, bits_parcels(a1, bits_parcels(a2, bits_parcels(a3, bits_parcels(a4, r))))), False{} <> False{} <> True{} <> M.put_bool(b0, bits_parcels(b1, bits_parcels(b2, bits_parcels(b3, bits_parcels(b4, s))))), ok)))))
    case Lanes{+a0, +a1, +a2, +a3, +a4} Stock{+b0, +b1, +b2, +b3, +b4, +b5, +b6, +b7}:
      Empty.absurd(M.Same(Cell, Lanes{a0, a1, a2, a3, a4}, Stock{b0, b1, b2, b3, b4, b5, b6, b7}, r, s),
        M.split_tf(M.put_bool(a0, bits_parcels(a1, bits_parcels(a2, bits_parcels(a3, bits_parcels(a4, r))))), True{} <> M.put_nat(b0, M.put_nat(b1, M.put_nat(b2, M.put_item(b3, M.put_nat(b4, bits_parcels(b5, M.put_nat(b6, M.put_bool(b7, s)))))))), M.tails(False{}, False{}, True{} <> M.put_bool(a0, bits_parcels(a1, bits_parcels(a2, bits_parcels(a3, bits_parcels(a4, r))))), False{} <> True{} <> M.put_nat(b0, M.put_nat(b1, M.put_nat(b2, M.put_item(b3, M.put_nat(b4, bits_parcels(b5, M.put_nat(b6, M.put_bool(b7, s)))))))), M.tails(False{}, False{}, False{} <> True{} <> M.put_bool(a0, bits_parcels(a1, bits_parcels(a2, bits_parcels(a3, bits_parcels(a4, r))))), False{} <> False{} <> True{} <> M.put_nat(b0, M.put_nat(b1, M.put_nat(b2, M.put_item(b3, M.put_nat(b4, bits_parcels(b5, M.put_nat(b6, M.put_bool(b7, s)))))))), M.tails(False{}, False{}, False{} <> False{} <> True{} <> M.put_bool(a0, bits_parcels(a1, bits_parcels(a2, bits_parcels(a3, bits_parcels(a4, r))))), False{} <> False{} <> False{} <> True{} <> M.put_nat(b0, M.put_nat(b1, M.put_nat(b2, M.put_item(b3, M.put_nat(b4, bits_parcels(b5, M.put_nat(b6, M.put_bool(b7, s)))))))), ok)))))
    case Lanes{+a0, +a1, +a2, +a3, +a4} Flips{+b0, +b1, +b2, +b3}:
      Empty.absurd(M.Same(Cell, Lanes{a0, a1, a2, a3, a4}, Flips{b0, b1, b2, b3}, r, s),
        M.split_tf(M.put_bool(a0, bits_parcels(a1, bits_parcels(a2, bits_parcels(a3, bits_parcels(a4, r))))), False{} <> True{} <> M.put_bool(b0, M.put_bool(b1, M.put_bool(b2, M.put_bool(b3, s)))), M.tails(False{}, False{}, True{} <> M.put_bool(a0, bits_parcels(a1, bits_parcels(a2, bits_parcels(a3, bits_parcels(a4, r))))), False{} <> False{} <> True{} <> M.put_bool(b0, M.put_bool(b1, M.put_bool(b2, M.put_bool(b3, s)))), M.tails(False{}, False{}, False{} <> True{} <> M.put_bool(a0, bits_parcels(a1, bits_parcels(a2, bits_parcels(a3, bits_parcels(a4, r))))), False{} <> False{} <> False{} <> True{} <> M.put_bool(b0, M.put_bool(b1, M.put_bool(b2, M.put_bool(b3, s)))), M.tails(False{}, False{}, False{} <> False{} <> True{} <> M.put_bool(a0, bits_parcels(a1, bits_parcels(a2, bits_parcels(a3, bits_parcels(a4, r))))), False{} <> False{} <> False{} <> False{} <> True{} <> M.put_bool(b0, M.put_bool(b1, M.put_bool(b2, M.put_bool(b3, s)))), ok)))))
    case Lanes{+a0, +a1, +a2, +a3, +a4} Lift{+b0, +b1, +b2}:
      Empty.absurd(M.Same(Cell, Lanes{a0, a1, a2, a3, a4}, Lift{b0, b1, b2}, r, s),
        M.split_tf(M.put_bool(a0, bits_parcels(a1, bits_parcels(a2, bits_parcels(a3, bits_parcels(a4, r))))), False{} <> False{} <> True{} <> M.put_u32(b0, M.put_item(b1, bits_partners(b2, s))), M.tails(False{}, False{}, True{} <> M.put_bool(a0, bits_parcels(a1, bits_parcels(a2, bits_parcels(a3, bits_parcels(a4, r))))), False{} <> False{} <> False{} <> True{} <> M.put_u32(b0, M.put_item(b1, bits_partners(b2, s))), M.tails(False{}, False{}, False{} <> True{} <> M.put_bool(a0, bits_parcels(a1, bits_parcels(a2, bits_parcels(a3, bits_parcels(a4, r))))), False{} <> False{} <> False{} <> False{} <> True{} <> M.put_u32(b0, M.put_item(b1, bits_partners(b2, s))), M.tails(False{}, False{}, False{} <> False{} <> True{} <> M.put_bool(a0, bits_parcels(a1, bits_parcels(a2, bits_parcels(a3, bits_parcels(a4, r))))), False{} <> False{} <> False{} <> False{} <> False{} <> True{} <> M.put_u32(b0, M.put_item(b1, bits_partners(b2, s))), ok)))))
    case Lanes{+a0, +a1, +a2, +a3, +a4} Tray{+b0, +b1, +b2, +b3, +b4, +b5}:
      Empty.absurd(M.Same(Cell, Lanes{a0, a1, a2, a3, a4}, Tray{b0, b1, b2, b3, b4, b5}, r, s),
        M.split_tf(M.put_bool(a0, bits_parcels(a1, bits_parcels(a2, bits_parcels(a3, bits_parcels(a4, r))))), False{} <> False{} <> False{} <> True{} <> bits_held(b0, M.put_nat(b1, M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, s)))))), M.tails(False{}, False{}, True{} <> M.put_bool(a0, bits_parcels(a1, bits_parcels(a2, bits_parcels(a3, bits_parcels(a4, r))))), False{} <> False{} <> False{} <> False{} <> True{} <> bits_held(b0, M.put_nat(b1, M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, s)))))), M.tails(False{}, False{}, False{} <> True{} <> M.put_bool(a0, bits_parcels(a1, bits_parcels(a2, bits_parcels(a3, bits_parcels(a4, r))))), False{} <> False{} <> False{} <> False{} <> False{} <> True{} <> bits_held(b0, M.put_nat(b1, M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, s)))))), M.tails(False{}, False{}, False{} <> False{} <> True{} <> M.put_bool(a0, bits_parcels(a1, bits_parcels(a2, bits_parcels(a3, bits_parcels(a4, r))))), False{} <> False{} <> False{} <> False{} <> False{} <> False{} <> True{} <> bits_held(b0, M.put_nat(b1, M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, s)))))), ok)))))
    case Lanes{+a0, +a1, +a2, +a3, +a4} Still{}:
      Empty.absurd(M.Same(Cell, Lanes{a0, a1, a2, a3, a4}, Still{}, r, s),
        M.split_tf(M.put_bool(a0, bits_parcels(a1, bits_parcels(a2, bits_parcels(a3, bits_parcels(a4, r))))), False{} <> False{} <> False{} <> False{} <> s, M.tails(False{}, False{}, True{} <> M.put_bool(a0, bits_parcels(a1, bits_parcels(a2, bits_parcels(a3, bits_parcels(a4, r))))), False{} <> False{} <> False{} <> False{} <> False{} <> s, M.tails(False{}, False{}, False{} <> True{} <> M.put_bool(a0, bits_parcels(a1, bits_parcels(a2, bits_parcels(a3, bits_parcels(a4, r))))), False{} <> False{} <> False{} <> False{} <> False{} <> False{} <> s, M.tails(False{}, False{}, False{} <> False{} <> True{} <> M.put_bool(a0, bits_parcels(a1, bits_parcels(a2, bits_parcels(a3, bits_parcels(a4, r))))), False{} <> False{} <> False{} <> False{} <> False{} <> False{} <> False{} <> s, ok)))))
    case Stock{+a0, +a1, +a2, +a3, +a4, +a5, +a6, +a7} Belt{+b0, +b1, +b2}:
      Empty.absurd(M.Same(Cell, Stock{a0, a1, a2, a3, a4, a5, a6, a7}, Belt{b0, b1, b2}, r, s),
        M.split_ft(False{} <> False{} <> False{} <> True{} <> M.put_nat(a0, M.put_nat(a1, M.put_nat(a2, M.put_item(a3, M.put_nat(a4, bits_parcels(a5, M.put_nat(a6, M.put_bool(a7, r)))))))), M.put_load(b0, M.put_u32(b1, M.put_nat(b2, s))), ok))
    case Stock{+a0, +a1, +a2, +a3, +a4, +a5, +a6, +a7} Smelt{+b0, +b1, +b2, +b3, +b4}:
      Empty.absurd(M.Same(Cell, Stock{a0, a1, a2, a3, a4, a5, a6, a7}, Smelt{b0, b1, b2, b3, b4}, r, s),
        M.split_ft(False{} <> False{} <> True{} <> M.put_nat(a0, M.put_nat(a1, M.put_nat(a2, M.put_item(a3, M.put_nat(a4, bits_parcels(a5, M.put_nat(a6, M.put_bool(a7, r)))))))), M.put_nat(b0, M.put_nat(b1, M.put_nat(b2, M.put_u32(b3, M.put_nat(b4, s))))), M.tails(False{}, False{}, False{} <> False{} <> False{} <> True{} <> M.put_nat(a0, M.put_nat(a1, M.put_nat(a2, M.put_item(a3, M.put_nat(a4, bits_parcels(a5, M.put_nat(a6, M.put_bool(a7, r)))))))), True{} <> M.put_nat(b0, M.put_nat(b1, M.put_nat(b2, M.put_u32(b3, M.put_nat(b4, s))))), ok)))
    case Stock{+a0, +a1, +a2, +a3, +a4, +a5, +a6, +a7} Held{+b0, +b1, +b2, +b3, +b4, +b5, +b6}:
      Empty.absurd(M.Same(Cell, Stock{a0, a1, a2, a3, a4, a5, a6, a7}, Held{b0, b1, b2, b3, b4, b5, b6}, r, s),
        M.split_ft(False{} <> True{} <> M.put_nat(a0, M.put_nat(a1, M.put_nat(a2, M.put_item(a3, M.put_nat(a4, bits_parcels(a5, M.put_nat(a6, M.put_bool(a7, r)))))))), bits_held(b0, M.put_nat(b1, M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, M.put_nat(b6, s))))))), M.tails(False{}, False{}, False{} <> False{} <> True{} <> M.put_nat(a0, M.put_nat(a1, M.put_nat(a2, M.put_item(a3, M.put_nat(a4, bits_parcels(a5, M.put_nat(a6, M.put_bool(a7, r)))))))), True{} <> bits_held(b0, M.put_nat(b1, M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, M.put_nat(b6, s))))))), M.tails(False{}, False{}, False{} <> False{} <> False{} <> True{} <> M.put_nat(a0, M.put_nat(a1, M.put_nat(a2, M.put_item(a3, M.put_nat(a4, bits_parcels(a5, M.put_nat(a6, M.put_bool(a7, r)))))))), False{} <> True{} <> bits_held(b0, M.put_nat(b1, M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, M.put_nat(b6, s))))))), ok))))
    case Stock{+a0, +a1, +a2, +a3, +a4, +a5, +a6, +a7} Lanes{+b0, +b1, +b2, +b3, +b4}:
      Empty.absurd(M.Same(Cell, Stock{a0, a1, a2, a3, a4, a5, a6, a7}, Lanes{b0, b1, b2, b3, b4}, r, s),
        M.split_ft(True{} <> M.put_nat(a0, M.put_nat(a1, M.put_nat(a2, M.put_item(a3, M.put_nat(a4, bits_parcels(a5, M.put_nat(a6, M.put_bool(a7, r)))))))), M.put_bool(b0, bits_parcels(b1, bits_parcels(b2, bits_parcels(b3, bits_parcels(b4, s))))), M.tails(False{}, False{}, False{} <> True{} <> M.put_nat(a0, M.put_nat(a1, M.put_nat(a2, M.put_item(a3, M.put_nat(a4, bits_parcels(a5, M.put_nat(a6, M.put_bool(a7, r)))))))), True{} <> M.put_bool(b0, bits_parcels(b1, bits_parcels(b2, bits_parcels(b3, bits_parcels(b4, s))))), M.tails(False{}, False{}, False{} <> False{} <> True{} <> M.put_nat(a0, M.put_nat(a1, M.put_nat(a2, M.put_item(a3, M.put_nat(a4, bits_parcels(a5, M.put_nat(a6, M.put_bool(a7, r)))))))), False{} <> True{} <> M.put_bool(b0, bits_parcels(b1, bits_parcels(b2, bits_parcels(b3, bits_parcels(b4, s))))), M.tails(False{}, False{}, False{} <> False{} <> False{} <> True{} <> M.put_nat(a0, M.put_nat(a1, M.put_nat(a2, M.put_item(a3, M.put_nat(a4, bits_parcels(a5, M.put_nat(a6, M.put_bool(a7, r)))))))), False{} <> False{} <> True{} <> M.put_bool(b0, bits_parcels(b1, bits_parcels(b2, bits_parcels(b3, bits_parcels(b4, s))))), ok)))))
    case Stock{+a0, +a1, +a2, +a3, +a4, +a5, +a6, +a7} Stock{+b0, +b1, +b2, +b3, +b4, +b5, +b6, +b7}:
      cell_stock_bits_inj(a0, a1, a2, a3, a4, a5, a6, a7, b0, b1, b2, b3, b4, b5, b6, b7, r, s, M.tails(True{}, True{}, M.put_nat(a0, M.put_nat(a1, M.put_nat(a2, M.put_item(a3, M.put_nat(a4, bits_parcels(a5, M.put_nat(a6, M.put_bool(a7, r)))))))), M.put_nat(b0, M.put_nat(b1, M.put_nat(b2, M.put_item(b3, M.put_nat(b4, bits_parcels(b5, M.put_nat(b6, M.put_bool(b7, s)))))))), M.tails(False{}, False{}, True{} <> M.put_nat(a0, M.put_nat(a1, M.put_nat(a2, M.put_item(a3, M.put_nat(a4, bits_parcels(a5, M.put_nat(a6, M.put_bool(a7, r)))))))), True{} <> M.put_nat(b0, M.put_nat(b1, M.put_nat(b2, M.put_item(b3, M.put_nat(b4, bits_parcels(b5, M.put_nat(b6, M.put_bool(b7, s)))))))), M.tails(False{}, False{}, False{} <> True{} <> M.put_nat(a0, M.put_nat(a1, M.put_nat(a2, M.put_item(a3, M.put_nat(a4, bits_parcels(a5, M.put_nat(a6, M.put_bool(a7, r)))))))), False{} <> True{} <> M.put_nat(b0, M.put_nat(b1, M.put_nat(b2, M.put_item(b3, M.put_nat(b4, bits_parcels(b5, M.put_nat(b6, M.put_bool(b7, s)))))))), M.tails(False{}, False{}, False{} <> False{} <> True{} <> M.put_nat(a0, M.put_nat(a1, M.put_nat(a2, M.put_item(a3, M.put_nat(a4, bits_parcels(a5, M.put_nat(a6, M.put_bool(a7, r)))))))), False{} <> False{} <> True{} <> M.put_nat(b0, M.put_nat(b1, M.put_nat(b2, M.put_item(b3, M.put_nat(b4, bits_parcels(b5, M.put_nat(b6, M.put_bool(b7, s)))))))), M.tails(False{}, False{}, False{} <> False{} <> False{} <> True{} <> M.put_nat(a0, M.put_nat(a1, M.put_nat(a2, M.put_item(a3, M.put_nat(a4, bits_parcels(a5, M.put_nat(a6, M.put_bool(a7, r)))))))), False{} <> False{} <> False{} <> True{} <> M.put_nat(b0, M.put_nat(b1, M.put_nat(b2, M.put_item(b3, M.put_nat(b4, bits_parcels(b5, M.put_nat(b6, M.put_bool(b7, s)))))))), ok))))))
    case Stock{+a0, +a1, +a2, +a3, +a4, +a5, +a6, +a7} Flips{+b0, +b1, +b2, +b3}:
      Empty.absurd(M.Same(Cell, Stock{a0, a1, a2, a3, a4, a5, a6, a7}, Flips{b0, b1, b2, b3}, r, s),
        M.split_tf(M.put_nat(a0, M.put_nat(a1, M.put_nat(a2, M.put_item(a3, M.put_nat(a4, bits_parcels(a5, M.put_nat(a6, M.put_bool(a7, r)))))))), True{} <> M.put_bool(b0, M.put_bool(b1, M.put_bool(b2, M.put_bool(b3, s)))), M.tails(False{}, False{}, True{} <> M.put_nat(a0, M.put_nat(a1, M.put_nat(a2, M.put_item(a3, M.put_nat(a4, bits_parcels(a5, M.put_nat(a6, M.put_bool(a7, r)))))))), False{} <> True{} <> M.put_bool(b0, M.put_bool(b1, M.put_bool(b2, M.put_bool(b3, s)))), M.tails(False{}, False{}, False{} <> True{} <> M.put_nat(a0, M.put_nat(a1, M.put_nat(a2, M.put_item(a3, M.put_nat(a4, bits_parcels(a5, M.put_nat(a6, M.put_bool(a7, r)))))))), False{} <> False{} <> True{} <> M.put_bool(b0, M.put_bool(b1, M.put_bool(b2, M.put_bool(b3, s)))), M.tails(False{}, False{}, False{} <> False{} <> True{} <> M.put_nat(a0, M.put_nat(a1, M.put_nat(a2, M.put_item(a3, M.put_nat(a4, bits_parcels(a5, M.put_nat(a6, M.put_bool(a7, r)))))))), False{} <> False{} <> False{} <> True{} <> M.put_bool(b0, M.put_bool(b1, M.put_bool(b2, M.put_bool(b3, s)))), M.tails(False{}, False{}, False{} <> False{} <> False{} <> True{} <> M.put_nat(a0, M.put_nat(a1, M.put_nat(a2, M.put_item(a3, M.put_nat(a4, bits_parcels(a5, M.put_nat(a6, M.put_bool(a7, r)))))))), False{} <> False{} <> False{} <> False{} <> True{} <> M.put_bool(b0, M.put_bool(b1, M.put_bool(b2, M.put_bool(b3, s)))), ok))))))
    case Stock{+a0, +a1, +a2, +a3, +a4, +a5, +a6, +a7} Lift{+b0, +b1, +b2}:
      Empty.absurd(M.Same(Cell, Stock{a0, a1, a2, a3, a4, a5, a6, a7}, Lift{b0, b1, b2}, r, s),
        M.split_tf(M.put_nat(a0, M.put_nat(a1, M.put_nat(a2, M.put_item(a3, M.put_nat(a4, bits_parcels(a5, M.put_nat(a6, M.put_bool(a7, r)))))))), False{} <> True{} <> M.put_u32(b0, M.put_item(b1, bits_partners(b2, s))), M.tails(False{}, False{}, True{} <> M.put_nat(a0, M.put_nat(a1, M.put_nat(a2, M.put_item(a3, M.put_nat(a4, bits_parcels(a5, M.put_nat(a6, M.put_bool(a7, r)))))))), False{} <> False{} <> True{} <> M.put_u32(b0, M.put_item(b1, bits_partners(b2, s))), M.tails(False{}, False{}, False{} <> True{} <> M.put_nat(a0, M.put_nat(a1, M.put_nat(a2, M.put_item(a3, M.put_nat(a4, bits_parcels(a5, M.put_nat(a6, M.put_bool(a7, r)))))))), False{} <> False{} <> False{} <> True{} <> M.put_u32(b0, M.put_item(b1, bits_partners(b2, s))), M.tails(False{}, False{}, False{} <> False{} <> True{} <> M.put_nat(a0, M.put_nat(a1, M.put_nat(a2, M.put_item(a3, M.put_nat(a4, bits_parcels(a5, M.put_nat(a6, M.put_bool(a7, r)))))))), False{} <> False{} <> False{} <> False{} <> True{} <> M.put_u32(b0, M.put_item(b1, bits_partners(b2, s))), M.tails(False{}, False{}, False{} <> False{} <> False{} <> True{} <> M.put_nat(a0, M.put_nat(a1, M.put_nat(a2, M.put_item(a3, M.put_nat(a4, bits_parcels(a5, M.put_nat(a6, M.put_bool(a7, r)))))))), False{} <> False{} <> False{} <> False{} <> False{} <> True{} <> M.put_u32(b0, M.put_item(b1, bits_partners(b2, s))), ok))))))
    case Stock{+a0, +a1, +a2, +a3, +a4, +a5, +a6, +a7} Tray{+b0, +b1, +b2, +b3, +b4, +b5}:
      Empty.absurd(M.Same(Cell, Stock{a0, a1, a2, a3, a4, a5, a6, a7}, Tray{b0, b1, b2, b3, b4, b5}, r, s),
        M.split_tf(M.put_nat(a0, M.put_nat(a1, M.put_nat(a2, M.put_item(a3, M.put_nat(a4, bits_parcels(a5, M.put_nat(a6, M.put_bool(a7, r)))))))), False{} <> False{} <> True{} <> bits_held(b0, M.put_nat(b1, M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, s)))))), M.tails(False{}, False{}, True{} <> M.put_nat(a0, M.put_nat(a1, M.put_nat(a2, M.put_item(a3, M.put_nat(a4, bits_parcels(a5, M.put_nat(a6, M.put_bool(a7, r)))))))), False{} <> False{} <> False{} <> True{} <> bits_held(b0, M.put_nat(b1, M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, s)))))), M.tails(False{}, False{}, False{} <> True{} <> M.put_nat(a0, M.put_nat(a1, M.put_nat(a2, M.put_item(a3, M.put_nat(a4, bits_parcels(a5, M.put_nat(a6, M.put_bool(a7, r)))))))), False{} <> False{} <> False{} <> False{} <> True{} <> bits_held(b0, M.put_nat(b1, M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, s)))))), M.tails(False{}, False{}, False{} <> False{} <> True{} <> M.put_nat(a0, M.put_nat(a1, M.put_nat(a2, M.put_item(a3, M.put_nat(a4, bits_parcels(a5, M.put_nat(a6, M.put_bool(a7, r)))))))), False{} <> False{} <> False{} <> False{} <> False{} <> True{} <> bits_held(b0, M.put_nat(b1, M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, s)))))), M.tails(False{}, False{}, False{} <> False{} <> False{} <> True{} <> M.put_nat(a0, M.put_nat(a1, M.put_nat(a2, M.put_item(a3, M.put_nat(a4, bits_parcels(a5, M.put_nat(a6, M.put_bool(a7, r)))))))), False{} <> False{} <> False{} <> False{} <> False{} <> False{} <> True{} <> bits_held(b0, M.put_nat(b1, M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, s)))))), ok))))))
    case Stock{+a0, +a1, +a2, +a3, +a4, +a5, +a6, +a7} Still{}:
      Empty.absurd(M.Same(Cell, Stock{a0, a1, a2, a3, a4, a5, a6, a7}, Still{}, r, s),
        M.split_tf(M.put_nat(a0, M.put_nat(a1, M.put_nat(a2, M.put_item(a3, M.put_nat(a4, bits_parcels(a5, M.put_nat(a6, M.put_bool(a7, r)))))))), False{} <> False{} <> False{} <> s, M.tails(False{}, False{}, True{} <> M.put_nat(a0, M.put_nat(a1, M.put_nat(a2, M.put_item(a3, M.put_nat(a4, bits_parcels(a5, M.put_nat(a6, M.put_bool(a7, r)))))))), False{} <> False{} <> False{} <> False{} <> s, M.tails(False{}, False{}, False{} <> True{} <> M.put_nat(a0, M.put_nat(a1, M.put_nat(a2, M.put_item(a3, M.put_nat(a4, bits_parcels(a5, M.put_nat(a6, M.put_bool(a7, r)))))))), False{} <> False{} <> False{} <> False{} <> False{} <> s, M.tails(False{}, False{}, False{} <> False{} <> True{} <> M.put_nat(a0, M.put_nat(a1, M.put_nat(a2, M.put_item(a3, M.put_nat(a4, bits_parcels(a5, M.put_nat(a6, M.put_bool(a7, r)))))))), False{} <> False{} <> False{} <> False{} <> False{} <> False{} <> s, M.tails(False{}, False{}, False{} <> False{} <> False{} <> True{} <> M.put_nat(a0, M.put_nat(a1, M.put_nat(a2, M.put_item(a3, M.put_nat(a4, bits_parcels(a5, M.put_nat(a6, M.put_bool(a7, r)))))))), False{} <> False{} <> False{} <> False{} <> False{} <> False{} <> False{} <> s, ok))))))
    case Flips{+a0, +a1, +a2, +a3} Belt{+b0, +b1, +b2}:
      Empty.absurd(M.Same(Cell, Flips{a0, a1, a2, a3}, Belt{b0, b1, b2}, r, s),
        M.split_ft(False{} <> False{} <> False{} <> False{} <> True{} <> M.put_bool(a0, M.put_bool(a1, M.put_bool(a2, M.put_bool(a3, r)))), M.put_load(b0, M.put_u32(b1, M.put_nat(b2, s))), ok))
    case Flips{+a0, +a1, +a2, +a3} Smelt{+b0, +b1, +b2, +b3, +b4}:
      Empty.absurd(M.Same(Cell, Flips{a0, a1, a2, a3}, Smelt{b0, b1, b2, b3, b4}, r, s),
        M.split_ft(False{} <> False{} <> False{} <> True{} <> M.put_bool(a0, M.put_bool(a1, M.put_bool(a2, M.put_bool(a3, r)))), M.put_nat(b0, M.put_nat(b1, M.put_nat(b2, M.put_u32(b3, M.put_nat(b4, s))))), M.tails(False{}, False{}, False{} <> False{} <> False{} <> False{} <> True{} <> M.put_bool(a0, M.put_bool(a1, M.put_bool(a2, M.put_bool(a3, r)))), True{} <> M.put_nat(b0, M.put_nat(b1, M.put_nat(b2, M.put_u32(b3, M.put_nat(b4, s))))), ok)))
    case Flips{+a0, +a1, +a2, +a3} Held{+b0, +b1, +b2, +b3, +b4, +b5, +b6}:
      Empty.absurd(M.Same(Cell, Flips{a0, a1, a2, a3}, Held{b0, b1, b2, b3, b4, b5, b6}, r, s),
        M.split_ft(False{} <> False{} <> True{} <> M.put_bool(a0, M.put_bool(a1, M.put_bool(a2, M.put_bool(a3, r)))), bits_held(b0, M.put_nat(b1, M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, M.put_nat(b6, s))))))), M.tails(False{}, False{}, False{} <> False{} <> False{} <> True{} <> M.put_bool(a0, M.put_bool(a1, M.put_bool(a2, M.put_bool(a3, r)))), True{} <> bits_held(b0, M.put_nat(b1, M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, M.put_nat(b6, s))))))), M.tails(False{}, False{}, False{} <> False{} <> False{} <> False{} <> True{} <> M.put_bool(a0, M.put_bool(a1, M.put_bool(a2, M.put_bool(a3, r)))), False{} <> True{} <> bits_held(b0, M.put_nat(b1, M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, M.put_nat(b6, s))))))), ok))))
    case Flips{+a0, +a1, +a2, +a3} Lanes{+b0, +b1, +b2, +b3, +b4}:
      Empty.absurd(M.Same(Cell, Flips{a0, a1, a2, a3}, Lanes{b0, b1, b2, b3, b4}, r, s),
        M.split_ft(False{} <> True{} <> M.put_bool(a0, M.put_bool(a1, M.put_bool(a2, M.put_bool(a3, r)))), M.put_bool(b0, bits_parcels(b1, bits_parcels(b2, bits_parcels(b3, bits_parcels(b4, s))))), M.tails(False{}, False{}, False{} <> False{} <> True{} <> M.put_bool(a0, M.put_bool(a1, M.put_bool(a2, M.put_bool(a3, r)))), True{} <> M.put_bool(b0, bits_parcels(b1, bits_parcels(b2, bits_parcels(b3, bits_parcels(b4, s))))), M.tails(False{}, False{}, False{} <> False{} <> False{} <> True{} <> M.put_bool(a0, M.put_bool(a1, M.put_bool(a2, M.put_bool(a3, r)))), False{} <> True{} <> M.put_bool(b0, bits_parcels(b1, bits_parcels(b2, bits_parcels(b3, bits_parcels(b4, s))))), M.tails(False{}, False{}, False{} <> False{} <> False{} <> False{} <> True{} <> M.put_bool(a0, M.put_bool(a1, M.put_bool(a2, M.put_bool(a3, r)))), False{} <> False{} <> True{} <> M.put_bool(b0, bits_parcels(b1, bits_parcels(b2, bits_parcels(b3, bits_parcels(b4, s))))), ok)))))
    case Flips{+a0, +a1, +a2, +a3} Stock{+b0, +b1, +b2, +b3, +b4, +b5, +b6, +b7}:
      Empty.absurd(M.Same(Cell, Flips{a0, a1, a2, a3}, Stock{b0, b1, b2, b3, b4, b5, b6, b7}, r, s),
        M.split_ft(True{} <> M.put_bool(a0, M.put_bool(a1, M.put_bool(a2, M.put_bool(a3, r)))), M.put_nat(b0, M.put_nat(b1, M.put_nat(b2, M.put_item(b3, M.put_nat(b4, bits_parcels(b5, M.put_nat(b6, M.put_bool(b7, s)))))))), M.tails(False{}, False{}, False{} <> True{} <> M.put_bool(a0, M.put_bool(a1, M.put_bool(a2, M.put_bool(a3, r)))), True{} <> M.put_nat(b0, M.put_nat(b1, M.put_nat(b2, M.put_item(b3, M.put_nat(b4, bits_parcels(b5, M.put_nat(b6, M.put_bool(b7, s)))))))), M.tails(False{}, False{}, False{} <> False{} <> True{} <> M.put_bool(a0, M.put_bool(a1, M.put_bool(a2, M.put_bool(a3, r)))), False{} <> True{} <> M.put_nat(b0, M.put_nat(b1, M.put_nat(b2, M.put_item(b3, M.put_nat(b4, bits_parcels(b5, M.put_nat(b6, M.put_bool(b7, s)))))))), M.tails(False{}, False{}, False{} <> False{} <> False{} <> True{} <> M.put_bool(a0, M.put_bool(a1, M.put_bool(a2, M.put_bool(a3, r)))), False{} <> False{} <> True{} <> M.put_nat(b0, M.put_nat(b1, M.put_nat(b2, M.put_item(b3, M.put_nat(b4, bits_parcels(b5, M.put_nat(b6, M.put_bool(b7, s)))))))), M.tails(False{}, False{}, False{} <> False{} <> False{} <> False{} <> True{} <> M.put_bool(a0, M.put_bool(a1, M.put_bool(a2, M.put_bool(a3, r)))), False{} <> False{} <> False{} <> True{} <> M.put_nat(b0, M.put_nat(b1, M.put_nat(b2, M.put_item(b3, M.put_nat(b4, bits_parcels(b5, M.put_nat(b6, M.put_bool(b7, s)))))))), ok))))))
    case Flips{+a0, +a1, +a2, +a3} Flips{+b0, +b1, +b2, +b3}:
      cell_flips_bits_inj(a0, a1, a2, a3, b0, b1, b2, b3, r, s, M.tails(True{}, True{}, M.put_bool(a0, M.put_bool(a1, M.put_bool(a2, M.put_bool(a3, r)))), M.put_bool(b0, M.put_bool(b1, M.put_bool(b2, M.put_bool(b3, s)))), M.tails(False{}, False{}, True{} <> M.put_bool(a0, M.put_bool(a1, M.put_bool(a2, M.put_bool(a3, r)))), True{} <> M.put_bool(b0, M.put_bool(b1, M.put_bool(b2, M.put_bool(b3, s)))), M.tails(False{}, False{}, False{} <> True{} <> M.put_bool(a0, M.put_bool(a1, M.put_bool(a2, M.put_bool(a3, r)))), False{} <> True{} <> M.put_bool(b0, M.put_bool(b1, M.put_bool(b2, M.put_bool(b3, s)))), M.tails(False{}, False{}, False{} <> False{} <> True{} <> M.put_bool(a0, M.put_bool(a1, M.put_bool(a2, M.put_bool(a3, r)))), False{} <> False{} <> True{} <> M.put_bool(b0, M.put_bool(b1, M.put_bool(b2, M.put_bool(b3, s)))), M.tails(False{}, False{}, False{} <> False{} <> False{} <> True{} <> M.put_bool(a0, M.put_bool(a1, M.put_bool(a2, M.put_bool(a3, r)))), False{} <> False{} <> False{} <> True{} <> M.put_bool(b0, M.put_bool(b1, M.put_bool(b2, M.put_bool(b3, s)))), M.tails(False{}, False{}, False{} <> False{} <> False{} <> False{} <> True{} <> M.put_bool(a0, M.put_bool(a1, M.put_bool(a2, M.put_bool(a3, r)))), False{} <> False{} <> False{} <> False{} <> True{} <> M.put_bool(b0, M.put_bool(b1, M.put_bool(b2, M.put_bool(b3, s)))), ok)))))))
    case Flips{+a0, +a1, +a2, +a3} Lift{+b0, +b1, +b2}:
      Empty.absurd(M.Same(Cell, Flips{a0, a1, a2, a3}, Lift{b0, b1, b2}, r, s),
        M.split_tf(M.put_bool(a0, M.put_bool(a1, M.put_bool(a2, M.put_bool(a3, r)))), True{} <> M.put_u32(b0, M.put_item(b1, bits_partners(b2, s))), M.tails(False{}, False{}, True{} <> M.put_bool(a0, M.put_bool(a1, M.put_bool(a2, M.put_bool(a3, r)))), False{} <> True{} <> M.put_u32(b0, M.put_item(b1, bits_partners(b2, s))), M.tails(False{}, False{}, False{} <> True{} <> M.put_bool(a0, M.put_bool(a1, M.put_bool(a2, M.put_bool(a3, r)))), False{} <> False{} <> True{} <> M.put_u32(b0, M.put_item(b1, bits_partners(b2, s))), M.tails(False{}, False{}, False{} <> False{} <> True{} <> M.put_bool(a0, M.put_bool(a1, M.put_bool(a2, M.put_bool(a3, r)))), False{} <> False{} <> False{} <> True{} <> M.put_u32(b0, M.put_item(b1, bits_partners(b2, s))), M.tails(False{}, False{}, False{} <> False{} <> False{} <> True{} <> M.put_bool(a0, M.put_bool(a1, M.put_bool(a2, M.put_bool(a3, r)))), False{} <> False{} <> False{} <> False{} <> True{} <> M.put_u32(b0, M.put_item(b1, bits_partners(b2, s))), M.tails(False{}, False{}, False{} <> False{} <> False{} <> False{} <> True{} <> M.put_bool(a0, M.put_bool(a1, M.put_bool(a2, M.put_bool(a3, r)))), False{} <> False{} <> False{} <> False{} <> False{} <> True{} <> M.put_u32(b0, M.put_item(b1, bits_partners(b2, s))), ok)))))))
    case Flips{+a0, +a1, +a2, +a3} Tray{+b0, +b1, +b2, +b3, +b4, +b5}:
      Empty.absurd(M.Same(Cell, Flips{a0, a1, a2, a3}, Tray{b0, b1, b2, b3, b4, b5}, r, s),
        M.split_tf(M.put_bool(a0, M.put_bool(a1, M.put_bool(a2, M.put_bool(a3, r)))), False{} <> True{} <> bits_held(b0, M.put_nat(b1, M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, s)))))), M.tails(False{}, False{}, True{} <> M.put_bool(a0, M.put_bool(a1, M.put_bool(a2, M.put_bool(a3, r)))), False{} <> False{} <> True{} <> bits_held(b0, M.put_nat(b1, M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, s)))))), M.tails(False{}, False{}, False{} <> True{} <> M.put_bool(a0, M.put_bool(a1, M.put_bool(a2, M.put_bool(a3, r)))), False{} <> False{} <> False{} <> True{} <> bits_held(b0, M.put_nat(b1, M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, s)))))), M.tails(False{}, False{}, False{} <> False{} <> True{} <> M.put_bool(a0, M.put_bool(a1, M.put_bool(a2, M.put_bool(a3, r)))), False{} <> False{} <> False{} <> False{} <> True{} <> bits_held(b0, M.put_nat(b1, M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, s)))))), M.tails(False{}, False{}, False{} <> False{} <> False{} <> True{} <> M.put_bool(a0, M.put_bool(a1, M.put_bool(a2, M.put_bool(a3, r)))), False{} <> False{} <> False{} <> False{} <> False{} <> True{} <> bits_held(b0, M.put_nat(b1, M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, s)))))), M.tails(False{}, False{}, False{} <> False{} <> False{} <> False{} <> True{} <> M.put_bool(a0, M.put_bool(a1, M.put_bool(a2, M.put_bool(a3, r)))), False{} <> False{} <> False{} <> False{} <> False{} <> False{} <> True{} <> bits_held(b0, M.put_nat(b1, M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, s)))))), ok)))))))
    case Flips{+a0, +a1, +a2, +a3} Still{}:
      Empty.absurd(M.Same(Cell, Flips{a0, a1, a2, a3}, Still{}, r, s),
        M.split_tf(M.put_bool(a0, M.put_bool(a1, M.put_bool(a2, M.put_bool(a3, r)))), False{} <> False{} <> s, M.tails(False{}, False{}, True{} <> M.put_bool(a0, M.put_bool(a1, M.put_bool(a2, M.put_bool(a3, r)))), False{} <> False{} <> False{} <> s, M.tails(False{}, False{}, False{} <> True{} <> M.put_bool(a0, M.put_bool(a1, M.put_bool(a2, M.put_bool(a3, r)))), False{} <> False{} <> False{} <> False{} <> s, M.tails(False{}, False{}, False{} <> False{} <> True{} <> M.put_bool(a0, M.put_bool(a1, M.put_bool(a2, M.put_bool(a3, r)))), False{} <> False{} <> False{} <> False{} <> False{} <> s, M.tails(False{}, False{}, False{} <> False{} <> False{} <> True{} <> M.put_bool(a0, M.put_bool(a1, M.put_bool(a2, M.put_bool(a3, r)))), False{} <> False{} <> False{} <> False{} <> False{} <> False{} <> s, M.tails(False{}, False{}, False{} <> False{} <> False{} <> False{} <> True{} <> M.put_bool(a0, M.put_bool(a1, M.put_bool(a2, M.put_bool(a3, r)))), False{} <> False{} <> False{} <> False{} <> False{} <> False{} <> False{} <> s, ok)))))))
    case Lift{+a0, +a1, +a2} Belt{+b0, +b1, +b2}:
      Empty.absurd(M.Same(Cell, Lift{a0, a1, a2}, Belt{b0, b1, b2}, r, s),
        M.split_ft(False{} <> False{} <> False{} <> False{} <> False{} <> True{} <> M.put_u32(a0, M.put_item(a1, bits_partners(a2, r))), M.put_load(b0, M.put_u32(b1, M.put_nat(b2, s))), ok))
    case Lift{+a0, +a1, +a2} Smelt{+b0, +b1, +b2, +b3, +b4}:
      Empty.absurd(M.Same(Cell, Lift{a0, a1, a2}, Smelt{b0, b1, b2, b3, b4}, r, s),
        M.split_ft(False{} <> False{} <> False{} <> False{} <> True{} <> M.put_u32(a0, M.put_item(a1, bits_partners(a2, r))), M.put_nat(b0, M.put_nat(b1, M.put_nat(b2, M.put_u32(b3, M.put_nat(b4, s))))), M.tails(False{}, False{}, False{} <> False{} <> False{} <> False{} <> False{} <> True{} <> M.put_u32(a0, M.put_item(a1, bits_partners(a2, r))), True{} <> M.put_nat(b0, M.put_nat(b1, M.put_nat(b2, M.put_u32(b3, M.put_nat(b4, s))))), ok)))
    case Lift{+a0, +a1, +a2} Held{+b0, +b1, +b2, +b3, +b4, +b5, +b6}:
      Empty.absurd(M.Same(Cell, Lift{a0, a1, a2}, Held{b0, b1, b2, b3, b4, b5, b6}, r, s),
        M.split_ft(False{} <> False{} <> False{} <> True{} <> M.put_u32(a0, M.put_item(a1, bits_partners(a2, r))), bits_held(b0, M.put_nat(b1, M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, M.put_nat(b6, s))))))), M.tails(False{}, False{}, False{} <> False{} <> False{} <> False{} <> True{} <> M.put_u32(a0, M.put_item(a1, bits_partners(a2, r))), True{} <> bits_held(b0, M.put_nat(b1, M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, M.put_nat(b6, s))))))), M.tails(False{}, False{}, False{} <> False{} <> False{} <> False{} <> False{} <> True{} <> M.put_u32(a0, M.put_item(a1, bits_partners(a2, r))), False{} <> True{} <> bits_held(b0, M.put_nat(b1, M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, M.put_nat(b6, s))))))), ok))))
    case Lift{+a0, +a1, +a2} Lanes{+b0, +b1, +b2, +b3, +b4}:
      Empty.absurd(M.Same(Cell, Lift{a0, a1, a2}, Lanes{b0, b1, b2, b3, b4}, r, s),
        M.split_ft(False{} <> False{} <> True{} <> M.put_u32(a0, M.put_item(a1, bits_partners(a2, r))), M.put_bool(b0, bits_parcels(b1, bits_parcels(b2, bits_parcels(b3, bits_parcels(b4, s))))), M.tails(False{}, False{}, False{} <> False{} <> False{} <> True{} <> M.put_u32(a0, M.put_item(a1, bits_partners(a2, r))), True{} <> M.put_bool(b0, bits_parcels(b1, bits_parcels(b2, bits_parcels(b3, bits_parcels(b4, s))))), M.tails(False{}, False{}, False{} <> False{} <> False{} <> False{} <> True{} <> M.put_u32(a0, M.put_item(a1, bits_partners(a2, r))), False{} <> True{} <> M.put_bool(b0, bits_parcels(b1, bits_parcels(b2, bits_parcels(b3, bits_parcels(b4, s))))), M.tails(False{}, False{}, False{} <> False{} <> False{} <> False{} <> False{} <> True{} <> M.put_u32(a0, M.put_item(a1, bits_partners(a2, r))), False{} <> False{} <> True{} <> M.put_bool(b0, bits_parcels(b1, bits_parcels(b2, bits_parcels(b3, bits_parcels(b4, s))))), ok)))))
    case Lift{+a0, +a1, +a2} Stock{+b0, +b1, +b2, +b3, +b4, +b5, +b6, +b7}:
      Empty.absurd(M.Same(Cell, Lift{a0, a1, a2}, Stock{b0, b1, b2, b3, b4, b5, b6, b7}, r, s),
        M.split_ft(False{} <> True{} <> M.put_u32(a0, M.put_item(a1, bits_partners(a2, r))), M.put_nat(b0, M.put_nat(b1, M.put_nat(b2, M.put_item(b3, M.put_nat(b4, bits_parcels(b5, M.put_nat(b6, M.put_bool(b7, s)))))))), M.tails(False{}, False{}, False{} <> False{} <> True{} <> M.put_u32(a0, M.put_item(a1, bits_partners(a2, r))), True{} <> M.put_nat(b0, M.put_nat(b1, M.put_nat(b2, M.put_item(b3, M.put_nat(b4, bits_parcels(b5, M.put_nat(b6, M.put_bool(b7, s)))))))), M.tails(False{}, False{}, False{} <> False{} <> False{} <> True{} <> M.put_u32(a0, M.put_item(a1, bits_partners(a2, r))), False{} <> True{} <> M.put_nat(b0, M.put_nat(b1, M.put_nat(b2, M.put_item(b3, M.put_nat(b4, bits_parcels(b5, M.put_nat(b6, M.put_bool(b7, s)))))))), M.tails(False{}, False{}, False{} <> False{} <> False{} <> False{} <> True{} <> M.put_u32(a0, M.put_item(a1, bits_partners(a2, r))), False{} <> False{} <> True{} <> M.put_nat(b0, M.put_nat(b1, M.put_nat(b2, M.put_item(b3, M.put_nat(b4, bits_parcels(b5, M.put_nat(b6, M.put_bool(b7, s)))))))), M.tails(False{}, False{}, False{} <> False{} <> False{} <> False{} <> False{} <> True{} <> M.put_u32(a0, M.put_item(a1, bits_partners(a2, r))), False{} <> False{} <> False{} <> True{} <> M.put_nat(b0, M.put_nat(b1, M.put_nat(b2, M.put_item(b3, M.put_nat(b4, bits_parcels(b5, M.put_nat(b6, M.put_bool(b7, s)))))))), ok))))))
    case Lift{+a0, +a1, +a2} Flips{+b0, +b1, +b2, +b3}:
      Empty.absurd(M.Same(Cell, Lift{a0, a1, a2}, Flips{b0, b1, b2, b3}, r, s),
        M.split_ft(True{} <> M.put_u32(a0, M.put_item(a1, bits_partners(a2, r))), M.put_bool(b0, M.put_bool(b1, M.put_bool(b2, M.put_bool(b3, s)))), M.tails(False{}, False{}, False{} <> True{} <> M.put_u32(a0, M.put_item(a1, bits_partners(a2, r))), True{} <> M.put_bool(b0, M.put_bool(b1, M.put_bool(b2, M.put_bool(b3, s)))), M.tails(False{}, False{}, False{} <> False{} <> True{} <> M.put_u32(a0, M.put_item(a1, bits_partners(a2, r))), False{} <> True{} <> M.put_bool(b0, M.put_bool(b1, M.put_bool(b2, M.put_bool(b3, s)))), M.tails(False{}, False{}, False{} <> False{} <> False{} <> True{} <> M.put_u32(a0, M.put_item(a1, bits_partners(a2, r))), False{} <> False{} <> True{} <> M.put_bool(b0, M.put_bool(b1, M.put_bool(b2, M.put_bool(b3, s)))), M.tails(False{}, False{}, False{} <> False{} <> False{} <> False{} <> True{} <> M.put_u32(a0, M.put_item(a1, bits_partners(a2, r))), False{} <> False{} <> False{} <> True{} <> M.put_bool(b0, M.put_bool(b1, M.put_bool(b2, M.put_bool(b3, s)))), M.tails(False{}, False{}, False{} <> False{} <> False{} <> False{} <> False{} <> True{} <> M.put_u32(a0, M.put_item(a1, bits_partners(a2, r))), False{} <> False{} <> False{} <> False{} <> True{} <> M.put_bool(b0, M.put_bool(b1, M.put_bool(b2, M.put_bool(b3, s)))), ok)))))))
    case Lift{+a0, +a1, +a2} Lift{+b0, +b1, +b2}:
      cell_lift_bits_inj(a0, a1, a2, b0, b1, b2, r, s, M.tails(True{}, True{}, M.put_u32(a0, M.put_item(a1, bits_partners(a2, r))), M.put_u32(b0, M.put_item(b1, bits_partners(b2, s))), M.tails(False{}, False{}, True{} <> M.put_u32(a0, M.put_item(a1, bits_partners(a2, r))), True{} <> M.put_u32(b0, M.put_item(b1, bits_partners(b2, s))), M.tails(False{}, False{}, False{} <> True{} <> M.put_u32(a0, M.put_item(a1, bits_partners(a2, r))), False{} <> True{} <> M.put_u32(b0, M.put_item(b1, bits_partners(b2, s))), M.tails(False{}, False{}, False{} <> False{} <> True{} <> M.put_u32(a0, M.put_item(a1, bits_partners(a2, r))), False{} <> False{} <> True{} <> M.put_u32(b0, M.put_item(b1, bits_partners(b2, s))), M.tails(False{}, False{}, False{} <> False{} <> False{} <> True{} <> M.put_u32(a0, M.put_item(a1, bits_partners(a2, r))), False{} <> False{} <> False{} <> True{} <> M.put_u32(b0, M.put_item(b1, bits_partners(b2, s))), M.tails(False{}, False{}, False{} <> False{} <> False{} <> False{} <> True{} <> M.put_u32(a0, M.put_item(a1, bits_partners(a2, r))), False{} <> False{} <> False{} <> False{} <> True{} <> M.put_u32(b0, M.put_item(b1, bits_partners(b2, s))), M.tails(False{}, False{}, False{} <> False{} <> False{} <> False{} <> False{} <> True{} <> M.put_u32(a0, M.put_item(a1, bits_partners(a2, r))), False{} <> False{} <> False{} <> False{} <> False{} <> True{} <> M.put_u32(b0, M.put_item(b1, bits_partners(b2, s))), ok))))))))
    case Lift{+a0, +a1, +a2} Tray{+b0, +b1, +b2, +b3, +b4, +b5}:
      Empty.absurd(M.Same(Cell, Lift{a0, a1, a2}, Tray{b0, b1, b2, b3, b4, b5}, r, s),
        M.split_tf(M.put_u32(a0, M.put_item(a1, bits_partners(a2, r))), True{} <> bits_held(b0, M.put_nat(b1, M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, s)))))), M.tails(False{}, False{}, True{} <> M.put_u32(a0, M.put_item(a1, bits_partners(a2, r))), False{} <> True{} <> bits_held(b0, M.put_nat(b1, M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, s)))))), M.tails(False{}, False{}, False{} <> True{} <> M.put_u32(a0, M.put_item(a1, bits_partners(a2, r))), False{} <> False{} <> True{} <> bits_held(b0, M.put_nat(b1, M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, s)))))), M.tails(False{}, False{}, False{} <> False{} <> True{} <> M.put_u32(a0, M.put_item(a1, bits_partners(a2, r))), False{} <> False{} <> False{} <> True{} <> bits_held(b0, M.put_nat(b1, M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, s)))))), M.tails(False{}, False{}, False{} <> False{} <> False{} <> True{} <> M.put_u32(a0, M.put_item(a1, bits_partners(a2, r))), False{} <> False{} <> False{} <> False{} <> True{} <> bits_held(b0, M.put_nat(b1, M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, s)))))), M.tails(False{}, False{}, False{} <> False{} <> False{} <> False{} <> True{} <> M.put_u32(a0, M.put_item(a1, bits_partners(a2, r))), False{} <> False{} <> False{} <> False{} <> False{} <> True{} <> bits_held(b0, M.put_nat(b1, M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, s)))))), M.tails(False{}, False{}, False{} <> False{} <> False{} <> False{} <> False{} <> True{} <> M.put_u32(a0, M.put_item(a1, bits_partners(a2, r))), False{} <> False{} <> False{} <> False{} <> False{} <> False{} <> True{} <> bits_held(b0, M.put_nat(b1, M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, s)))))), ok))))))))
    case Lift{+a0, +a1, +a2} Still{}:
      Empty.absurd(M.Same(Cell, Lift{a0, a1, a2}, Still{}, r, s),
        M.split_tf(M.put_u32(a0, M.put_item(a1, bits_partners(a2, r))), False{} <> s, M.tails(False{}, False{}, True{} <> M.put_u32(a0, M.put_item(a1, bits_partners(a2, r))), False{} <> False{} <> s, M.tails(False{}, False{}, False{} <> True{} <> M.put_u32(a0, M.put_item(a1, bits_partners(a2, r))), False{} <> False{} <> False{} <> s, M.tails(False{}, False{}, False{} <> False{} <> True{} <> M.put_u32(a0, M.put_item(a1, bits_partners(a2, r))), False{} <> False{} <> False{} <> False{} <> s, M.tails(False{}, False{}, False{} <> False{} <> False{} <> True{} <> M.put_u32(a0, M.put_item(a1, bits_partners(a2, r))), False{} <> False{} <> False{} <> False{} <> False{} <> s, M.tails(False{}, False{}, False{} <> False{} <> False{} <> False{} <> True{} <> M.put_u32(a0, M.put_item(a1, bits_partners(a2, r))), False{} <> False{} <> False{} <> False{} <> False{} <> False{} <> s, M.tails(False{}, False{}, False{} <> False{} <> False{} <> False{} <> False{} <> True{} <> M.put_u32(a0, M.put_item(a1, bits_partners(a2, r))), False{} <> False{} <> False{} <> False{} <> False{} <> False{} <> False{} <> s, ok))))))))
    case Tray{+a0, +a1, +a2, +a3, +a4, +a5} Belt{+b0, +b1, +b2}:
      Empty.absurd(M.Same(Cell, Tray{a0, a1, a2, a3, a4, a5}, Belt{b0, b1, b2}, r, s),
        M.split_ft(False{} <> False{} <> False{} <> False{} <> False{} <> False{} <> True{} <> bits_held(a0, M.put_nat(a1, M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, r)))))), M.put_load(b0, M.put_u32(b1, M.put_nat(b2, s))), ok))
    case Tray{+a0, +a1, +a2, +a3, +a4, +a5} Smelt{+b0, +b1, +b2, +b3, +b4}:
      Empty.absurd(M.Same(Cell, Tray{a0, a1, a2, a3, a4, a5}, Smelt{b0, b1, b2, b3, b4}, r, s),
        M.split_ft(False{} <> False{} <> False{} <> False{} <> False{} <> True{} <> bits_held(a0, M.put_nat(a1, M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, r)))))), M.put_nat(b0, M.put_nat(b1, M.put_nat(b2, M.put_u32(b3, M.put_nat(b4, s))))), M.tails(False{}, False{}, False{} <> False{} <> False{} <> False{} <> False{} <> False{} <> True{} <> bits_held(a0, M.put_nat(a1, M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, r)))))), True{} <> M.put_nat(b0, M.put_nat(b1, M.put_nat(b2, M.put_u32(b3, M.put_nat(b4, s))))), ok)))
    case Tray{+a0, +a1, +a2, +a3, +a4, +a5} Held{+b0, +b1, +b2, +b3, +b4, +b5, +b6}:
      Empty.absurd(M.Same(Cell, Tray{a0, a1, a2, a3, a4, a5}, Held{b0, b1, b2, b3, b4, b5, b6}, r, s),
        M.split_ft(False{} <> False{} <> False{} <> False{} <> True{} <> bits_held(a0, M.put_nat(a1, M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, r)))))), bits_held(b0, M.put_nat(b1, M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, M.put_nat(b6, s))))))), M.tails(False{}, False{}, False{} <> False{} <> False{} <> False{} <> False{} <> True{} <> bits_held(a0, M.put_nat(a1, M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, r)))))), True{} <> bits_held(b0, M.put_nat(b1, M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, M.put_nat(b6, s))))))), M.tails(False{}, False{}, False{} <> False{} <> False{} <> False{} <> False{} <> False{} <> True{} <> bits_held(a0, M.put_nat(a1, M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, r)))))), False{} <> True{} <> bits_held(b0, M.put_nat(b1, M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, M.put_nat(b6, s))))))), ok))))
    case Tray{+a0, +a1, +a2, +a3, +a4, +a5} Lanes{+b0, +b1, +b2, +b3, +b4}:
      Empty.absurd(M.Same(Cell, Tray{a0, a1, a2, a3, a4, a5}, Lanes{b0, b1, b2, b3, b4}, r, s),
        M.split_ft(False{} <> False{} <> False{} <> True{} <> bits_held(a0, M.put_nat(a1, M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, r)))))), M.put_bool(b0, bits_parcels(b1, bits_parcels(b2, bits_parcels(b3, bits_parcels(b4, s))))), M.tails(False{}, False{}, False{} <> False{} <> False{} <> False{} <> True{} <> bits_held(a0, M.put_nat(a1, M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, r)))))), True{} <> M.put_bool(b0, bits_parcels(b1, bits_parcels(b2, bits_parcels(b3, bits_parcels(b4, s))))), M.tails(False{}, False{}, False{} <> False{} <> False{} <> False{} <> False{} <> True{} <> bits_held(a0, M.put_nat(a1, M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, r)))))), False{} <> True{} <> M.put_bool(b0, bits_parcels(b1, bits_parcels(b2, bits_parcels(b3, bits_parcels(b4, s))))), M.tails(False{}, False{}, False{} <> False{} <> False{} <> False{} <> False{} <> False{} <> True{} <> bits_held(a0, M.put_nat(a1, M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, r)))))), False{} <> False{} <> True{} <> M.put_bool(b0, bits_parcels(b1, bits_parcels(b2, bits_parcels(b3, bits_parcels(b4, s))))), ok)))))
    case Tray{+a0, +a1, +a2, +a3, +a4, +a5} Stock{+b0, +b1, +b2, +b3, +b4, +b5, +b6, +b7}:
      Empty.absurd(M.Same(Cell, Tray{a0, a1, a2, a3, a4, a5}, Stock{b0, b1, b2, b3, b4, b5, b6, b7}, r, s),
        M.split_ft(False{} <> False{} <> True{} <> bits_held(a0, M.put_nat(a1, M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, r)))))), M.put_nat(b0, M.put_nat(b1, M.put_nat(b2, M.put_item(b3, M.put_nat(b4, bits_parcels(b5, M.put_nat(b6, M.put_bool(b7, s)))))))), M.tails(False{}, False{}, False{} <> False{} <> False{} <> True{} <> bits_held(a0, M.put_nat(a1, M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, r)))))), True{} <> M.put_nat(b0, M.put_nat(b1, M.put_nat(b2, M.put_item(b3, M.put_nat(b4, bits_parcels(b5, M.put_nat(b6, M.put_bool(b7, s)))))))), M.tails(False{}, False{}, False{} <> False{} <> False{} <> False{} <> True{} <> bits_held(a0, M.put_nat(a1, M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, r)))))), False{} <> True{} <> M.put_nat(b0, M.put_nat(b1, M.put_nat(b2, M.put_item(b3, M.put_nat(b4, bits_parcels(b5, M.put_nat(b6, M.put_bool(b7, s)))))))), M.tails(False{}, False{}, False{} <> False{} <> False{} <> False{} <> False{} <> True{} <> bits_held(a0, M.put_nat(a1, M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, r)))))), False{} <> False{} <> True{} <> M.put_nat(b0, M.put_nat(b1, M.put_nat(b2, M.put_item(b3, M.put_nat(b4, bits_parcels(b5, M.put_nat(b6, M.put_bool(b7, s)))))))), M.tails(False{}, False{}, False{} <> False{} <> False{} <> False{} <> False{} <> False{} <> True{} <> bits_held(a0, M.put_nat(a1, M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, r)))))), False{} <> False{} <> False{} <> True{} <> M.put_nat(b0, M.put_nat(b1, M.put_nat(b2, M.put_item(b3, M.put_nat(b4, bits_parcels(b5, M.put_nat(b6, M.put_bool(b7, s)))))))), ok))))))
    case Tray{+a0, +a1, +a2, +a3, +a4, +a5} Flips{+b0, +b1, +b2, +b3}:
      Empty.absurd(M.Same(Cell, Tray{a0, a1, a2, a3, a4, a5}, Flips{b0, b1, b2, b3}, r, s),
        M.split_ft(False{} <> True{} <> bits_held(a0, M.put_nat(a1, M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, r)))))), M.put_bool(b0, M.put_bool(b1, M.put_bool(b2, M.put_bool(b3, s)))), M.tails(False{}, False{}, False{} <> False{} <> True{} <> bits_held(a0, M.put_nat(a1, M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, r)))))), True{} <> M.put_bool(b0, M.put_bool(b1, M.put_bool(b2, M.put_bool(b3, s)))), M.tails(False{}, False{}, False{} <> False{} <> False{} <> True{} <> bits_held(a0, M.put_nat(a1, M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, r)))))), False{} <> True{} <> M.put_bool(b0, M.put_bool(b1, M.put_bool(b2, M.put_bool(b3, s)))), M.tails(False{}, False{}, False{} <> False{} <> False{} <> False{} <> True{} <> bits_held(a0, M.put_nat(a1, M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, r)))))), False{} <> False{} <> True{} <> M.put_bool(b0, M.put_bool(b1, M.put_bool(b2, M.put_bool(b3, s)))), M.tails(False{}, False{}, False{} <> False{} <> False{} <> False{} <> False{} <> True{} <> bits_held(a0, M.put_nat(a1, M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, r)))))), False{} <> False{} <> False{} <> True{} <> M.put_bool(b0, M.put_bool(b1, M.put_bool(b2, M.put_bool(b3, s)))), M.tails(False{}, False{}, False{} <> False{} <> False{} <> False{} <> False{} <> False{} <> True{} <> bits_held(a0, M.put_nat(a1, M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, r)))))), False{} <> False{} <> False{} <> False{} <> True{} <> M.put_bool(b0, M.put_bool(b1, M.put_bool(b2, M.put_bool(b3, s)))), ok)))))))
    case Tray{+a0, +a1, +a2, +a3, +a4, +a5} Lift{+b0, +b1, +b2}:
      Empty.absurd(M.Same(Cell, Tray{a0, a1, a2, a3, a4, a5}, Lift{b0, b1, b2}, r, s),
        M.split_ft(True{} <> bits_held(a0, M.put_nat(a1, M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, r)))))), M.put_u32(b0, M.put_item(b1, bits_partners(b2, s))), M.tails(False{}, False{}, False{} <> True{} <> bits_held(a0, M.put_nat(a1, M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, r)))))), True{} <> M.put_u32(b0, M.put_item(b1, bits_partners(b2, s))), M.tails(False{}, False{}, False{} <> False{} <> True{} <> bits_held(a0, M.put_nat(a1, M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, r)))))), False{} <> True{} <> M.put_u32(b0, M.put_item(b1, bits_partners(b2, s))), M.tails(False{}, False{}, False{} <> False{} <> False{} <> True{} <> bits_held(a0, M.put_nat(a1, M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, r)))))), False{} <> False{} <> True{} <> M.put_u32(b0, M.put_item(b1, bits_partners(b2, s))), M.tails(False{}, False{}, False{} <> False{} <> False{} <> False{} <> True{} <> bits_held(a0, M.put_nat(a1, M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, r)))))), False{} <> False{} <> False{} <> True{} <> M.put_u32(b0, M.put_item(b1, bits_partners(b2, s))), M.tails(False{}, False{}, False{} <> False{} <> False{} <> False{} <> False{} <> True{} <> bits_held(a0, M.put_nat(a1, M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, r)))))), False{} <> False{} <> False{} <> False{} <> True{} <> M.put_u32(b0, M.put_item(b1, bits_partners(b2, s))), M.tails(False{}, False{}, False{} <> False{} <> False{} <> False{} <> False{} <> False{} <> True{} <> bits_held(a0, M.put_nat(a1, M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, r)))))), False{} <> False{} <> False{} <> False{} <> False{} <> True{} <> M.put_u32(b0, M.put_item(b1, bits_partners(b2, s))), ok))))))))
    case Tray{+a0, +a1, +a2, +a3, +a4, +a5} Tray{+b0, +b1, +b2, +b3, +b4, +b5}:
      cell_tray_bits_inj(a0, a1, a2, a3, a4, a5, b0, b1, b2, b3, b4, b5, r, s, M.tails(True{}, True{}, bits_held(a0, M.put_nat(a1, M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, r)))))), bits_held(b0, M.put_nat(b1, M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, s)))))), M.tails(False{}, False{}, True{} <> bits_held(a0, M.put_nat(a1, M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, r)))))), True{} <> bits_held(b0, M.put_nat(b1, M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, s)))))), M.tails(False{}, False{}, False{} <> True{} <> bits_held(a0, M.put_nat(a1, M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, r)))))), False{} <> True{} <> bits_held(b0, M.put_nat(b1, M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, s)))))), M.tails(False{}, False{}, False{} <> False{} <> True{} <> bits_held(a0, M.put_nat(a1, M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, r)))))), False{} <> False{} <> True{} <> bits_held(b0, M.put_nat(b1, M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, s)))))), M.tails(False{}, False{}, False{} <> False{} <> False{} <> True{} <> bits_held(a0, M.put_nat(a1, M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, r)))))), False{} <> False{} <> False{} <> True{} <> bits_held(b0, M.put_nat(b1, M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, s)))))), M.tails(False{}, False{}, False{} <> False{} <> False{} <> False{} <> True{} <> bits_held(a0, M.put_nat(a1, M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, r)))))), False{} <> False{} <> False{} <> False{} <> True{} <> bits_held(b0, M.put_nat(b1, M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, s)))))), M.tails(False{}, False{}, False{} <> False{} <> False{} <> False{} <> False{} <> True{} <> bits_held(a0, M.put_nat(a1, M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, r)))))), False{} <> False{} <> False{} <> False{} <> False{} <> True{} <> bits_held(b0, M.put_nat(b1, M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, s)))))), M.tails(False{}, False{}, False{} <> False{} <> False{} <> False{} <> False{} <> False{} <> True{} <> bits_held(a0, M.put_nat(a1, M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, r)))))), False{} <> False{} <> False{} <> False{} <> False{} <> False{} <> True{} <> bits_held(b0, M.put_nat(b1, M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, s)))))), ok)))))))))
    case Tray{+a0, +a1, +a2, +a3, +a4, +a5} Still{}:
      Empty.absurd(M.Same(Cell, Tray{a0, a1, a2, a3, a4, a5}, Still{}, r, s),
        M.split_tf(bits_held(a0, M.put_nat(a1, M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, r)))))), s, M.tails(False{}, False{}, True{} <> bits_held(a0, M.put_nat(a1, M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, r)))))), False{} <> s, M.tails(False{}, False{}, False{} <> True{} <> bits_held(a0, M.put_nat(a1, M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, r)))))), False{} <> False{} <> s, M.tails(False{}, False{}, False{} <> False{} <> True{} <> bits_held(a0, M.put_nat(a1, M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, r)))))), False{} <> False{} <> False{} <> s, M.tails(False{}, False{}, False{} <> False{} <> False{} <> True{} <> bits_held(a0, M.put_nat(a1, M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, r)))))), False{} <> False{} <> False{} <> False{} <> s, M.tails(False{}, False{}, False{} <> False{} <> False{} <> False{} <> True{} <> bits_held(a0, M.put_nat(a1, M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, r)))))), False{} <> False{} <> False{} <> False{} <> False{} <> s, M.tails(False{}, False{}, False{} <> False{} <> False{} <> False{} <> False{} <> True{} <> bits_held(a0, M.put_nat(a1, M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, r)))))), False{} <> False{} <> False{} <> False{} <> False{} <> False{} <> s, M.tails(False{}, False{}, False{} <> False{} <> False{} <> False{} <> False{} <> False{} <> True{} <> bits_held(a0, M.put_nat(a1, M.put_bool(a2, M.put_nat(a3, M.put_nat(a4, M.put_nat(a5, r)))))), False{} <> False{} <> False{} <> False{} <> False{} <> False{} <> False{} <> s, ok)))))))))
    case Still{} Belt{+b0, +b1, +b2}:
      Empty.absurd(M.Same(Cell, Still{}, Belt{b0, b1, b2}, r, s),
        M.split_ft(False{} <> False{} <> False{} <> False{} <> False{} <> False{} <> False{} <> r, M.put_load(b0, M.put_u32(b1, M.put_nat(b2, s))), ok))
    case Still{} Smelt{+b0, +b1, +b2, +b3, +b4}:
      Empty.absurd(M.Same(Cell, Still{}, Smelt{b0, b1, b2, b3, b4}, r, s),
        M.split_ft(False{} <> False{} <> False{} <> False{} <> False{} <> False{} <> r, M.put_nat(b0, M.put_nat(b1, M.put_nat(b2, M.put_u32(b3, M.put_nat(b4, s))))), M.tails(False{}, False{}, False{} <> False{} <> False{} <> False{} <> False{} <> False{} <> False{} <> r, True{} <> M.put_nat(b0, M.put_nat(b1, M.put_nat(b2, M.put_u32(b3, M.put_nat(b4, s))))), ok)))
    case Still{} Held{+b0, +b1, +b2, +b3, +b4, +b5, +b6}:
      Empty.absurd(M.Same(Cell, Still{}, Held{b0, b1, b2, b3, b4, b5, b6}, r, s),
        M.split_ft(False{} <> False{} <> False{} <> False{} <> False{} <> r, bits_held(b0, M.put_nat(b1, M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, M.put_nat(b6, s))))))), M.tails(False{}, False{}, False{} <> False{} <> False{} <> False{} <> False{} <> False{} <> r, True{} <> bits_held(b0, M.put_nat(b1, M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, M.put_nat(b6, s))))))), M.tails(False{}, False{}, False{} <> False{} <> False{} <> False{} <> False{} <> False{} <> False{} <> r, False{} <> True{} <> bits_held(b0, M.put_nat(b1, M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, M.put_nat(b6, s))))))), ok))))
    case Still{} Lanes{+b0, +b1, +b2, +b3, +b4}:
      Empty.absurd(M.Same(Cell, Still{}, Lanes{b0, b1, b2, b3, b4}, r, s),
        M.split_ft(False{} <> False{} <> False{} <> False{} <> r, M.put_bool(b0, bits_parcels(b1, bits_parcels(b2, bits_parcels(b3, bits_parcels(b4, s))))), M.tails(False{}, False{}, False{} <> False{} <> False{} <> False{} <> False{} <> r, True{} <> M.put_bool(b0, bits_parcels(b1, bits_parcels(b2, bits_parcels(b3, bits_parcels(b4, s))))), M.tails(False{}, False{}, False{} <> False{} <> False{} <> False{} <> False{} <> False{} <> r, False{} <> True{} <> M.put_bool(b0, bits_parcels(b1, bits_parcels(b2, bits_parcels(b3, bits_parcels(b4, s))))), M.tails(False{}, False{}, False{} <> False{} <> False{} <> False{} <> False{} <> False{} <> False{} <> r, False{} <> False{} <> True{} <> M.put_bool(b0, bits_parcels(b1, bits_parcels(b2, bits_parcels(b3, bits_parcels(b4, s))))), ok)))))
    case Still{} Stock{+b0, +b1, +b2, +b3, +b4, +b5, +b6, +b7}:
      Empty.absurd(M.Same(Cell, Still{}, Stock{b0, b1, b2, b3, b4, b5, b6, b7}, r, s),
        M.split_ft(False{} <> False{} <> False{} <> r, M.put_nat(b0, M.put_nat(b1, M.put_nat(b2, M.put_item(b3, M.put_nat(b4, bits_parcels(b5, M.put_nat(b6, M.put_bool(b7, s)))))))), M.tails(False{}, False{}, False{} <> False{} <> False{} <> False{} <> r, True{} <> M.put_nat(b0, M.put_nat(b1, M.put_nat(b2, M.put_item(b3, M.put_nat(b4, bits_parcels(b5, M.put_nat(b6, M.put_bool(b7, s)))))))), M.tails(False{}, False{}, False{} <> False{} <> False{} <> False{} <> False{} <> r, False{} <> True{} <> M.put_nat(b0, M.put_nat(b1, M.put_nat(b2, M.put_item(b3, M.put_nat(b4, bits_parcels(b5, M.put_nat(b6, M.put_bool(b7, s)))))))), M.tails(False{}, False{}, False{} <> False{} <> False{} <> False{} <> False{} <> False{} <> r, False{} <> False{} <> True{} <> M.put_nat(b0, M.put_nat(b1, M.put_nat(b2, M.put_item(b3, M.put_nat(b4, bits_parcels(b5, M.put_nat(b6, M.put_bool(b7, s)))))))), M.tails(False{}, False{}, False{} <> False{} <> False{} <> False{} <> False{} <> False{} <> False{} <> r, False{} <> False{} <> False{} <> True{} <> M.put_nat(b0, M.put_nat(b1, M.put_nat(b2, M.put_item(b3, M.put_nat(b4, bits_parcels(b5, M.put_nat(b6, M.put_bool(b7, s)))))))), ok))))))
    case Still{} Flips{+b0, +b1, +b2, +b3}:
      Empty.absurd(M.Same(Cell, Still{}, Flips{b0, b1, b2, b3}, r, s),
        M.split_ft(False{} <> False{} <> r, M.put_bool(b0, M.put_bool(b1, M.put_bool(b2, M.put_bool(b3, s)))), M.tails(False{}, False{}, False{} <> False{} <> False{} <> r, True{} <> M.put_bool(b0, M.put_bool(b1, M.put_bool(b2, M.put_bool(b3, s)))), M.tails(False{}, False{}, False{} <> False{} <> False{} <> False{} <> r, False{} <> True{} <> M.put_bool(b0, M.put_bool(b1, M.put_bool(b2, M.put_bool(b3, s)))), M.tails(False{}, False{}, False{} <> False{} <> False{} <> False{} <> False{} <> r, False{} <> False{} <> True{} <> M.put_bool(b0, M.put_bool(b1, M.put_bool(b2, M.put_bool(b3, s)))), M.tails(False{}, False{}, False{} <> False{} <> False{} <> False{} <> False{} <> False{} <> r, False{} <> False{} <> False{} <> True{} <> M.put_bool(b0, M.put_bool(b1, M.put_bool(b2, M.put_bool(b3, s)))), M.tails(False{}, False{}, False{} <> False{} <> False{} <> False{} <> False{} <> False{} <> False{} <> r, False{} <> False{} <> False{} <> False{} <> True{} <> M.put_bool(b0, M.put_bool(b1, M.put_bool(b2, M.put_bool(b3, s)))), ok)))))))
    case Still{} Lift{+b0, +b1, +b2}:
      Empty.absurd(M.Same(Cell, Still{}, Lift{b0, b1, b2}, r, s),
        M.split_ft(False{} <> r, M.put_u32(b0, M.put_item(b1, bits_partners(b2, s))), M.tails(False{}, False{}, False{} <> False{} <> r, True{} <> M.put_u32(b0, M.put_item(b1, bits_partners(b2, s))), M.tails(False{}, False{}, False{} <> False{} <> False{} <> r, False{} <> True{} <> M.put_u32(b0, M.put_item(b1, bits_partners(b2, s))), M.tails(False{}, False{}, False{} <> False{} <> False{} <> False{} <> r, False{} <> False{} <> True{} <> M.put_u32(b0, M.put_item(b1, bits_partners(b2, s))), M.tails(False{}, False{}, False{} <> False{} <> False{} <> False{} <> False{} <> r, False{} <> False{} <> False{} <> True{} <> M.put_u32(b0, M.put_item(b1, bits_partners(b2, s))), M.tails(False{}, False{}, False{} <> False{} <> False{} <> False{} <> False{} <> False{} <> r, False{} <> False{} <> False{} <> False{} <> True{} <> M.put_u32(b0, M.put_item(b1, bits_partners(b2, s))), M.tails(False{}, False{}, False{} <> False{} <> False{} <> False{} <> False{} <> False{} <> False{} <> r, False{} <> False{} <> False{} <> False{} <> False{} <> True{} <> M.put_u32(b0, M.put_item(b1, bits_partners(b2, s))), ok))))))))
    case Still{} Tray{+b0, +b1, +b2, +b3, +b4, +b5}:
      Empty.absurd(M.Same(Cell, Still{}, Tray{b0, b1, b2, b3, b4, b5}, r, s),
        M.split_ft(r, bits_held(b0, M.put_nat(b1, M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, s)))))), M.tails(False{}, False{}, False{} <> r, True{} <> bits_held(b0, M.put_nat(b1, M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, s)))))), M.tails(False{}, False{}, False{} <> False{} <> r, False{} <> True{} <> bits_held(b0, M.put_nat(b1, M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, s)))))), M.tails(False{}, False{}, False{} <> False{} <> False{} <> r, False{} <> False{} <> True{} <> bits_held(b0, M.put_nat(b1, M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, s)))))), M.tails(False{}, False{}, False{} <> False{} <> False{} <> False{} <> r, False{} <> False{} <> False{} <> True{} <> bits_held(b0, M.put_nat(b1, M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, s)))))), M.tails(False{}, False{}, False{} <> False{} <> False{} <> False{} <> False{} <> r, False{} <> False{} <> False{} <> False{} <> True{} <> bits_held(b0, M.put_nat(b1, M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, s)))))), M.tails(False{}, False{}, False{} <> False{} <> False{} <> False{} <> False{} <> False{} <> r, False{} <> False{} <> False{} <> False{} <> False{} <> True{} <> bits_held(b0, M.put_nat(b1, M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, s)))))), M.tails(False{}, False{}, False{} <> False{} <> False{} <> False{} <> False{} <> False{} <> False{} <> r, False{} <> False{} <> False{} <> False{} <> False{} <> False{} <> True{} <> bits_held(b0, M.put_nat(b1, M.put_bool(b2, M.put_nat(b3, M.put_nat(b4, M.put_nat(b5, s)))))), ok)))))))))
    case Still{} Still{}:
      ({==}, M.tails(False{}, False{}, r, s, M.tails(False{}, False{}, False{} <> r, False{} <> s, M.tails(False{}, False{}, False{} <> False{} <> r, False{} <> False{} <> s, M.tails(False{}, False{}, False{} <> False{} <> False{} <> r, False{} <> False{} <> False{} <> s, M.tails(False{}, False{}, False{} <> False{} <> False{} <> False{} <> r, False{} <> False{} <> False{} <> False{} <> s, M.tails(False{}, False{}, False{} <> False{} <> False{} <> False{} <> False{} <> r, False{} <> False{} <> False{} <> False{} <> False{} <> s, M.tails(False{}, False{}, False{} <> False{} <> False{} <> False{} <> False{} <> False{} <> r, False{} <> False{} <> False{} <> False{} <> False{} <> False{} <> s, M.tails(False{}, False{}, False{} <> False{} <> False{} <> False{} <> False{} <> False{} <> False{} <> r, False{} <> False{} <> False{} <> False{} <> False{} <> False{} <> False{} <> s, ok)))))))))

def bits_cells(k: +List<Cell>, r: M.Bits()) -> M.Bits():
  match k:
    case Nil{}:
      False{} <> r
    case Con{a, b}:
      True{} <> bits_cell(a, bits_cells(b, r))

def cells_con_bits_inj(+a: Cell, +b: +List<Cell>, +u: Cell, +v: +List<Cell>,
  +r: M.Bits(), +s: M.Bits(), +e0: {bits_cell(a, bits_cells(b, r)) == bits_cell(u, bits_cells(v, s)) : M.Bits()},
  last: {bits_cells(b, r) == bits_cells(v, s) : M.Bits()} -> M.Same(+List<Cell>, b, v, r, s)) ->
    M.Same(+List<Cell>, Con{a, b}, Con{u, v}, r, s):
  +p0 = {cell_bits_inj(a, u, bits_cells(b, r), bits_cells(v, s), e0) :
    M.Same(Cell, a, u, bits_cells(b, r), bits_cells(v, s))}
  +e1 = {M.snd({a == u : Cell}, {bits_cells(b, r) == bits_cells(v, s) : M.Bits()}, p0) : {bits_cells(b, r) == bits_cells(v, s) : M.Bits()}}
  +p1 = {last(e1) :
    M.Same(+List<Cell>, b, v, r, s)}
  +e2 = {M.snd({b == v : +List<Cell>}, {r == s : M.Bits()}, p1) : {r == s : M.Bits()}}
  ((
    %M.fst({a == u : Cell}, {bits_cells(b, r) == bits_cells(v, s) : M.Bits()}, p0) : {Con{a, b} == Con{_, v} : +List<Cell>};
    %M.fst({b == v : +List<Cell>}, {r == s : M.Bits()}, p1) : {Con{a, b} == Con{a, _} : +List<Cell>};
    {==}), e2)

def cells_bits_inj(k: +List<Cell>, l: +List<Cell>, +r: M.Bits(), +s: M.Bits(), +ok: {bits_cells(k, r) == bits_cells(l, s) : M.Bits()}) ->
    M.Same(+List<Cell>, k, l, r, s):
  match k l:
    case Nil{} Nil{}:
      ({==}, M.tails(False{}, False{}, r, s, ok))
    case Nil{} Con{+u, +v}:
      Empty.absurd(M.Same(+List<Cell>, Nil{}, Con{u, v}, r, s),
        M.split_ft(r, bits_cell(u, bits_cells(v, s)), ok))
    case Con{+a, +b} Nil{}:
      Empty.absurd(M.Same(+List<Cell>, Con{a, b}, Nil{}, r, s),
        M.split_tf(bits_cell(a, bits_cells(b, r)), s, ok))
    case Con{+a, +b} Con{+u, +v}:
      cells_con_bits_inj(a, b, u, v, r, s, M.tails(True{}, True{}, bits_cell(a, bits_cells(b, r)), bits_cell(u, bits_cells(v, s)), ok), x => cells_bits_inj(b, v, r, s, x))

def bits_state(k: State, r: M.Bits()) -> M.Bits():
  match k:
    case State{a0, a1, a2, a3, a4, a5}:
      bits_cells(a0, M.put_nats(a1, M.put_nats(a2, M.put_nat(a3, M.put_bool(a4, M.put_bool(a5, r))))))

def state_state_bits_inj(+a0: +List<Cell>, +a1: +List<Nat>, +a2: +List<Nat>, +a3: Nat, +a4: Bool, +a5: Bool, +b0: +List<Cell>, +b1: +List<Nat>, +b2: +List<Nat>, +b3: Nat, +b4: Bool, +b5: Bool,
  +r: M.Bits(), +s: M.Bits(), +e0: {bits_cells(a0, M.put_nats(a1, M.put_nats(a2, M.put_nat(a3, M.put_bool(a4, M.put_bool(a5, r)))))) == bits_cells(b0, M.put_nats(b1, M.put_nats(b2, M.put_nat(b3, M.put_bool(b4, M.put_bool(b5, s)))))) : M.Bits()}) ->
    M.Same(State, State{a0, a1, a2, a3, a4, a5}, State{b0, b1, b2, b3, b4, b5}, r, s):
  +p0 = {cells_bits_inj(a0, b0, M.put_nats(a1, M.put_nats(a2, M.put_nat(a3, M.put_bool(a4, M.put_bool(a5, r))))), M.put_nats(b1, M.put_nats(b2, M.put_nat(b3, M.put_bool(b4, M.put_bool(b5, s))))), e0) :
    M.Same(+List<Cell>, a0, b0, M.put_nats(a1, M.put_nats(a2, M.put_nat(a3, M.put_bool(a4, M.put_bool(a5, r))))), M.put_nats(b1, M.put_nats(b2, M.put_nat(b3, M.put_bool(b4, M.put_bool(b5, s))))))}
  +e1 = {M.snd({a0 == b0 : +List<Cell>}, {M.put_nats(a1, M.put_nats(a2, M.put_nat(a3, M.put_bool(a4, M.put_bool(a5, r))))) == M.put_nats(b1, M.put_nats(b2, M.put_nat(b3, M.put_bool(b4, M.put_bool(b5, s))))) : M.Bits()}, p0) : {M.put_nats(a1, M.put_nats(a2, M.put_nat(a3, M.put_bool(a4, M.put_bool(a5, r))))) == M.put_nats(b1, M.put_nats(b2, M.put_nat(b3, M.put_bool(b4, M.put_bool(b5, s))))) : M.Bits()}}
  +p1 = {M.nats_inj(a1, b1, M.put_nats(a2, M.put_nat(a3, M.put_bool(a4, M.put_bool(a5, r)))), M.put_nats(b2, M.put_nat(b3, M.put_bool(b4, M.put_bool(b5, s)))), e1) :
    M.Same(+List<Nat>, a1, b1, M.put_nats(a2, M.put_nat(a3, M.put_bool(a4, M.put_bool(a5, r)))), M.put_nats(b2, M.put_nat(b3, M.put_bool(b4, M.put_bool(b5, s)))))}
  +e2 = {M.snd({a1 == b1 : +List<Nat>}, {M.put_nats(a2, M.put_nat(a3, M.put_bool(a4, M.put_bool(a5, r)))) == M.put_nats(b2, M.put_nat(b3, M.put_bool(b4, M.put_bool(b5, s)))) : M.Bits()}, p1) : {M.put_nats(a2, M.put_nat(a3, M.put_bool(a4, M.put_bool(a5, r)))) == M.put_nats(b2, M.put_nat(b3, M.put_bool(b4, M.put_bool(b5, s)))) : M.Bits()}}
  +p2 = {M.nats_inj(a2, b2, M.put_nat(a3, M.put_bool(a4, M.put_bool(a5, r))), M.put_nat(b3, M.put_bool(b4, M.put_bool(b5, s))), e2) :
    M.Same(+List<Nat>, a2, b2, M.put_nat(a3, M.put_bool(a4, M.put_bool(a5, r))), M.put_nat(b3, M.put_bool(b4, M.put_bool(b5, s))))}
  +e3 = {M.snd({a2 == b2 : +List<Nat>}, {M.put_nat(a3, M.put_bool(a4, M.put_bool(a5, r))) == M.put_nat(b3, M.put_bool(b4, M.put_bool(b5, s))) : M.Bits()}, p2) : {M.put_nat(a3, M.put_bool(a4, M.put_bool(a5, r))) == M.put_nat(b3, M.put_bool(b4, M.put_bool(b5, s))) : M.Bits()}}
  +p3 = {M.nat_inj(a3, b3, M.put_bool(a4, M.put_bool(a5, r)), M.put_bool(b4, M.put_bool(b5, s)), e3) :
    M.Same(Nat, a3, b3, M.put_bool(a4, M.put_bool(a5, r)), M.put_bool(b4, M.put_bool(b5, s)))}
  +e4 = {M.snd({a3 == b3 : Nat}, {M.put_bool(a4, M.put_bool(a5, r)) == M.put_bool(b4, M.put_bool(b5, s)) : M.Bits()}, p3) : {M.put_bool(a4, M.put_bool(a5, r)) == M.put_bool(b4, M.put_bool(b5, s)) : M.Bits()}}
  +p4 = {M.bool_inj(a4, b4, M.put_bool(a5, r), M.put_bool(b5, s), e4) :
    M.Same(Bool, a4, b4, M.put_bool(a5, r), M.put_bool(b5, s))}
  +e5 = {M.snd({a4 == b4 : Bool}, {M.put_bool(a5, r) == M.put_bool(b5, s) : M.Bits()}, p4) : {M.put_bool(a5, r) == M.put_bool(b5, s) : M.Bits()}}
  +p5 = {M.bool_inj(a5, b5, r, s, e5) :
    M.Same(Bool, a5, b5, r, s)}
  +e6 = {M.snd({a5 == b5 : Bool}, {r == s : M.Bits()}, p5) : {r == s : M.Bits()}}
  ((
    %M.fst({a0 == b0 : +List<Cell>}, {M.put_nats(a1, M.put_nats(a2, M.put_nat(a3, M.put_bool(a4, M.put_bool(a5, r))))) == M.put_nats(b1, M.put_nats(b2, M.put_nat(b3, M.put_bool(b4, M.put_bool(b5, s))))) : M.Bits()}, p0) : {State{a0, a1, a2, a3, a4, a5} == State{_, b1, b2, b3, b4, b5} : State};
    %M.fst({a1 == b1 : +List<Nat>}, {M.put_nats(a2, M.put_nat(a3, M.put_bool(a4, M.put_bool(a5, r)))) == M.put_nats(b2, M.put_nat(b3, M.put_bool(b4, M.put_bool(b5, s)))) : M.Bits()}, p1) : {State{a0, a1, a2, a3, a4, a5} == State{a0, _, b2, b3, b4, b5} : State};
    %M.fst({a2 == b2 : +List<Nat>}, {M.put_nat(a3, M.put_bool(a4, M.put_bool(a5, r))) == M.put_nat(b3, M.put_bool(b4, M.put_bool(b5, s))) : M.Bits()}, p2) : {State{a0, a1, a2, a3, a4, a5} == State{a0, a1, _, b3, b4, b5} : State};
    %M.fst({a3 == b3 : Nat}, {M.put_bool(a4, M.put_bool(a5, r)) == M.put_bool(b4, M.put_bool(b5, s)) : M.Bits()}, p3) : {State{a0, a1, a2, a3, a4, a5} == State{a0, a1, a2, _, b4, b5} : State};
    %M.fst({a4 == b4 : Bool}, {M.put_bool(a5, r) == M.put_bool(b5, s) : M.Bits()}, p4) : {State{a0, a1, a2, a3, a4, a5} == State{a0, a1, a2, a3, _, b5} : State};
    %M.fst({a5 == b5 : Bool}, {r == s : M.Bits()}, p5) : {State{a0, a1, a2, a3, a4, a5} == State{a0, a1, a2, a3, a4, _} : State};
    {==}), e6)

def state_bits_inj(k: State, l: State, +r: M.Bits(), +s: M.Bits(), +ok: {bits_state(k, r) == bits_state(l, s) : M.Bits()}) ->
    M.Same(State, k, l, r, s):
  match k l:
    case State{+a0, +a1, +a2, +a3, +a4, +a5} State{+b0, +b1, +b2, +b3, +b4, +b5}:
      state_state_bits_inj(a0, a1, a2, a3, a4, a5, b0, b1, b2, b3, b4, b5, r, s, ok)
# END codegen

# ---- Safety: a machine that cannot outgrow its bits ----
# `step` is the game. `guarded` is the same machine with one more rule: a state whose bits do not
# fit the plant's room becomes the broken state. Every state of the guarded machine fits, so there
# are fewer than 2^bits of them and every run repeats (Rep.first_repeat). While the plain run fits,
# the two runs are equal (calm_run), which carries a repeat back to `step`.

def live_plant(x: Live) -> Plant:
  match x:
    case Live{m, s}:
      m

def live_state(x: Live) -> State:
  match x:
    case Live{m, s}:
      s

def state_bits(s: State) -> M.Bits():
  bits_state(s, Nil{})

def feed_room(fs: +List<Feed>) -> Nat:
  match fs:
    case Nil{}:
      0n
    case Con{Feed{entry, dir, back, item, rate}, rest}:
      Nat.add(Nat.add(2n, Nat.mul(5n, Rate.den(rate))), feed_room(rest))

def spare(m: Plant) -> Nat:
  match m:
    case Plant{+parts, feeds}:
      Nat.add(Nat.mul(1n+List.length(&2, Part, parts), Nat.add(4096n, Nat.mul(32n, List.length(&2, Part, parts)))),
        feed_room(feeds))

# The bits a state may take: 6 for an empty one; 4096 + 32 n for each of the n blocks and once more
# for the update order; 2 + 5 den for the backlog of a feed of num/den items a tick.
def room(m: Plant) -> Nat:
  Nat.add(6n, spare(m))

def fits(x: Live) -> Bool:
  match x:
    case Live{m, s}:
      Nat.is_le(M.blen(state_bits(s)), room(m))

def broken(m: Plant) -> Live:
  Live{m, State{Nil{}, Nil{}, Nil{}, 0n, False{}, True{}}}

def tame_if(ok: Bool, x: Live) -> Live:
  match ok:
    case True{}:
      x
    case False{}:
      broken(live_plant(x))

def tame(+x: Live) -> Live:
  tame_if(fits(x), x)

def guarded(x: Live) -> Live:
  tame(step(x))

def guarded_init(+j: Job) -> Live:
  tame(init(j))

def zero_le(k: Nat) -> {Nat.is_le(0n, k) == True{} : Bool}:
  match k:
    case 0n:
      {==}
    case 1n+p:
      {==}

def broken_fits(m: Plant) -> M.Yes(fits(broken(m))):
  zero_le(spare(m))

def tame_if_fits(ok: Bool, +x: Live, e: {fits(x) == ok : Bool}) -> M.Yes(fits(tame_if(ok, x))):
  match ok:
    case True{}:
      e
    case False{}:
      broken_fits(live_plant(x))

def tame_fits(+x: Live) -> M.Yes(fits(tame(x))):
  tame_if_fits(fits(x), x, {==})

def tame_if_plant(ok: Bool, x: Live) -> {live_plant(tame_if(ok, x)) == live_plant(x) : Plant}:
  match ok:
    case True{}:
      {==}
    case False{}:
      {==}

def tame_plant(+x: Live) -> {live_plant(tame(x)) == live_plant(x) : Plant}:
  tame_if_plant(fits(x), x)

def after_plant(m: Plant, r: After) -> {live_plant(after(m, r)) == m : Plant}:
  match r:
    case After{s, report}:
      {==}

def step_plant(x: Live) -> {live_plant(step(x)) == live_plant(x) : Plant}:
  match x:
    case Live{+m, s}:
      after_plant(m, tick(m, s))

# Safe: the job's plant, and a state that fits.
def Safe(j: Job, x: Live) -> Data:
  M.Both({live_plant(x) == compile(j) : Plant}, M.Yes(fits(x)))

def guarded_safe(+j: Job, +x: Live, ok: Safe(j, x)) -> Safe(j, guarded(x)):
  (pe, fe) = ok
  (Equal.trans(Plant, live_plant(tame(step(x))), live_plant(x), compile(j),
    Equal.trans(Plant, live_plant(tame(step(x))), live_plant(step(x)), live_plant(x), tame_plant(step(x)),
      step_plant(x)), pe), tame_fits(step(x)))

def init_safe(+j: Job) -> Safe(j, guarded_init(j)):
  (tame_plant(init(j)), tame_fits(init(j)))

def code(j: Job, x: Live) -> Nat:
  M.number(state_bits(live_state(x)))

# Safe states of j are fewer than 2^bits(j).
def bits(+j: Job) -> Nat:
  1n+room(compile(j))

def bound(+j: Job) -> Nat:
  Rep.pow2(bits(j))

def coded_at(+m: Plant, +s: State, fe: M.Yes(Nat.is_le(M.blen(state_bits(s)), room(m)))) ->
    I.covers(1n+M.number(state_bits(s)), Rep.pow2(1n+room(m))):
  Rep.le_trans(1n+M.number(state_bits(s)), Rep.pow2(1n+M.blen(state_bits(s))), Rep.pow2(1n+room(m)),
    M.number_below(state_bits(s)),
    M.pow2_mono(1n+M.blen(state_bits(s)), 1n+room(m), A.covers_of_le(M.blen(state_bits(s)), room(m), fe)))

def coded(+j: Job, +x: Live, ok: Safe(j, x)) -> I.covers(1n+code(j, x), bound(j)):
  match x:
    case Live{+m, +s}:
      (pe, fe) = ok
      %pe : I.covers(1n+M.number(state_bits(s)), Rep.pow2(1n+room(_)))
      coded_at(m, s, fe)

def live_joined(-m: Plant, -k: Plant, -s: State, -t: State, a: {m == k : Plant}, b: {s == t : State}) ->
    {Live{m, s} == Live{k, t} : Live}:
  %a : {Live{m, s} == Live{_, t} : Live}
  %b : {Live{m, s} == Live{m, _} : Live}
  {==}

def code_inj(+j: Job, +x: Live, +y: Live, a: Safe(j, x), b: Safe(j, y), e: {code(j, x) == code(j, y) : Nat}) ->
    {x == y : Live}:
  match x y:
    case Live{+m, +s} Live{+k, +t}:
      (ma, sa) = a
      (mb, sb) = b
      live_joined(m, k, s, t, Equal.trans(Plant, m, compile(j), k, ma, Equal.sym(Plant, k, compile(j), mb)),
        M.fst({s == t : State}, {Nil{} == Nil{} : M.Bits()},
          state_bits_inj(s, t, Nil{}, Nil{}, M.number_inj(state_bits(s), state_bits(t), e))))

# The first tick a state of the guarded machine comes back, and the least period from there. Total.
def guarded_repeat(+j: Job) -> Rep.cycle(~Live, ~guarded, guarded_init(j)):
  Rep.first_repeat(~Live, ~guarded, ~same_live, ~(x => y => +e => live_sound(x, y, e)),
    ~(+x => y => e => live_complete(x, y, e)), ~Job, ~code, ~Safe, ~(+j => bound(j)),
    ~(+j => +x => ok => guarded_safe(j, x, ok)), ~(+j => +x => ok => coded(j, x, ok)),
    ~(+j => +x => +y => a => b => e => code_inj(j, x, y, a, b, e)), ~(+j => bits(j)),
    ~(+j => Rep.le_refl(bound(j))), j, guarded_init(j), init_safe(j))

def tame_id(+x: Live, ok: M.Yes(fits(x))) -> {tame(x) == x : Live}:
  %Equal.sym(Bool, fits(x), True{}, ok) : {tame_if(_, x) == x : Live}
  {==}

# Every state of the first n ticks of the plain run fits.
def calm(n: Nat, +x: Live) -> Bool:
  match n:
    case 0n:
      fits(x)
    case 1n+p:
      fits(x) && calm(p, step(x))

def calm_run(n: Nat, +x: Live, +ok: M.Yes(calm(n, x))) ->
    {Rep.run(~Live, ~guarded, n, tame(x)) == Rep.run(~Live, ~step, n, x) : Live}:
  match n:
    case 0n:
      tame_id(x, ok)
    case 1n+p:
      %Equal.sym(Live, tame(x), x, tame_id(x, M.left(fits(x), calm(p, step(x)), ok))) :
        {Rep.run(~Live, ~guarded, p, guarded(_)) == Rep.run(~Live, ~step, p, step(x)) : Live}
      calm_run(p, step(x), M.right(fits(x), calm(p, step(x)), ok))

# A repeat of the guarded machine is one of the game while the plain run fits.
def plain_loop(+j: Job, +i: Nat, +p: Nat, pos: I.covers(1n, p),
  rep: Rep.repeat_at(~Live, ~guarded, guarded_init(j), i, p), a: M.Yes(calm(i, init(j))),
  b: M.Yes(calm(Nat.add(i, p), init(j)))) -> Rep.cycle(~Live, ~step, init(j)):
  (i, p, pos, Equal.trans(Live, Rep.run(~Live, ~step, i, init(j)), Rep.run(~Live, ~guarded, i, guarded_init(j)),
    Rep.run(~Live, ~step, Nat.add(i, p), init(j)),
    Equal.sym(Live, Rep.run(~Live, ~guarded, i, guarded_init(j)), Rep.run(~Live, ~step, i, init(j)),
      calm_run(i, init(j), a)),
    Equal.trans(Live, Rep.run(~Live, ~guarded, i, guarded_init(j)),
      Rep.run(~Live, ~guarded, Nat.add(i, p), guarded_init(j)), Rep.run(~Live, ~step, Nat.add(i, p), init(j)), rep,
      calm_run(Nat.add(i, p), init(j), b))))

# The third answer of decide_all: it is not true that the plain run always fits its room.
def Wild(d: Design) -> Type:
  (@n: Nat -> M.Yes(calm(n, init(job(d))))) -> Empty

def wild_at(+n: Nat, +x: Live, e: {calm(n, x) == False{} : Bool}, all: @k: Nat -> M.Yes(calm(k, x))) -> Empty:
  M.clash(Equal.trans(Bool, False{}, calm(n, x), True{}, Equal.sym(Bool, calm(n, x), False{}, e), all(n)))

def settle_all(a: Bool, b: Bool, +q: Rate.Request, +d: Design, +n: Nat, +i: Nat, +p: Nat, pos: I.covers(1n, p),
  rep: Rep.repeat_at(~Live, ~guarded, guarded_init(job(d)), i, p), ea: {calm(i, init(job(d))) == a : Bool},
  eb: {calm(Nat.add(i, p), init(job(d))) == b : Bool}) -> (runs(q, d, n) | (runs(q, d, n) -> Empty)) | Wild(d):
  match a:
    case False{}:
      Inr{all => wild_at(i, init(job(d)), ea, all)}
    case True{}:
      match b:
        case False{}:
          Inr{all => wild_at(Nat.add(i, p), init(job(d)), eb, all)}
        case True{}:
          Inl{decide_from(q, d, n, plain_loop(job(d), i, p, pos, rep, ea, eb))}

def decide_at(+q: Rate.Request, +d: Design, +n: Nat, +i: Nat, +p: Nat, pos: I.covers(1n, p),
  rep: Rep.repeat_at(~Live, ~guarded, guarded_init(job(d)), i, p)) ->
    (runs(q, d, n) | (runs(q, d, n) -> Empty)) | Wild(d):
  settle_all(calm(i, init(job(d))), calm(Nat.add(i, p), init(job(d))), q, d, n, i, p, pos, rep, {==}, {==})

def decide_with(+q: Rate.Request, +d: Design, +n: Nat, c: Rep.cycle(~Live, ~guarded, guarded_init(job(d)))) ->
    (runs(q, d, n) | (runs(q, d, n) -> Empty)) | Wild(d):
  (i, p, pos, rep) = c
  decide_at(q, d, n, i, p, pos, rep)

# Total: the design runs the request, or it does not, or its state outgrows the room.
def decide_all(+q: Rate.Request, +d: Design, +n: Nat) -> (runs(q, d, n) | (runs(q, d, n) -> Empty)) | Wild(d):
  decide_with(q, d, n, guarded_repeat(job(d)))
