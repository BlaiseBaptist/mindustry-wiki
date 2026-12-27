import Base
import ../Inventory.bend as I
import ./Arith.bend as A
import ./Cycle.bend as Cycle
import ./Game.bend as Game
import ./Place.bend as Place
import ./Rate.bend as Rate
import ./Repeat.bend as Rep
import ./Service.bend as Service

# A tick model of the direct silicon trial, transcribed from the v160.9 source.
# MACHINE.md maps each rule to the source and lists every known difference.
#
# Floats: every belt position and craft progress the game can reach here is a
# multiple of 2^-29 below 2, so a U32 counting those units holds the exact
# 32-bit float. `rounded` reproduces the rounding of each addition.
def one() -> U32:
  536870912

# itemSpace = 0.4f and the 0.7f side-entry threshold.
def gap() -> U32:
  214748368

def side_gap() -> U32:
  375809632

def middle() -> U32:
  268435456

# How a smelter counts a craft. Float adds 1f / 40f a tick as the game does,
# so that one craft in 69905 takes 41 ticks, not 40. Nominal always takes 40: an
# approximation, for requests stated at the block's nominal rate.
type Timing is Data:
  Float{}
  Nominal{}

type Item is Data:
  Coal{}
  Sand{}
  Silicon{}

# Items on a belt, front first. Belts hold at most three.
type Load is Data:
  Empty{}
  One{a: Item, p: U32}
  Two{a: Item, p: U32, b: Item, q: U32}
  Three{a: Item, p: U32, b: Item, q: U32, c: Item, r: U32}

# low is minitem: the rearmost position at the belt's last update, NOT the
# current one. nap counts updates spent empty; at 60 the belt is asleep and
# out of the update order. turn is where the smelter next tries to unload.
type Cell is Data:
  Belt{load: Load, low: U32, nap: Nat}
  Smelt{coal: Nat, sand: Nat, made: Nat, progress: U32, turn: Nat}
  Still{}

# Where an item goes next. side: it enters the target belt from the side.
type Exit is Data:
  Wall{}
  Sink{}
  Into{cell: Nat, side: Bool}

# The fixed part of a cell. aligned: the next block is a belt facing the same way.
type Part is Data:
  Track{speed: U32, exit: Exit, aligned: Bool}
  Oven{powered: Bool, gain: U32, full: U32, outs: +List<Exit>}
  Fixed{}

# One external feed: the belt it fills and its exact rate per tick.
type Feed is Data:
  Feed{port: Maybe<&2, Nat>, rate: Rate.Rate}

type Machine is Data:
  Machine{parts: +List<Part>, coal: Feed, sand: Feed}

# order is the game's update order, which changes as belts sleep and wake.
# coal and sand are the fed but not yet taken items, in units of 1 / den(rate).
# clock is the time since the smelters' last unloading tick. fault never
# clears, and nothing counts as delivered once it is set.
type State is Data:
  State{cells: +List<Cell>, order: +List<Nat>, coal: Nat, sand: Nat, clock: Nat, fault: Bool}

type Report is Data:
  Report{silicon: Nat, coal: Nat, sand: Nat}

# A tick in progress: done (reversed) and todo split the update order. wrong: a
# port got an item the trial throws on. lost: this model ran out of fuel or
# followed a bad index, which never_lost rules out.
type Work is Data:
  Work{cells: +List<Cell>, done: +List<Nat>, todo: +List<Nat>, sold: Nat, wrong: Bool, lost: Bool}

# An updated cell, not yet stored, and the smelter's next turn.
type Moved is Data:
  Moved{cell: Cell, work: Work}

type Sent is Data:
  Sent{turn: Nat, work: Work}

type After is Data:
  After{state: State, report: Report}

# ---- 32-bit float arithmetic in units of 2^-29 ----

def tie(half: U32, even: Bool) -> U32:
  match even:
    case True{}:
      (half - 1 : U32)
    case False{}:
      half

# Nearest multiple of 2 * half, ties to the even multiple.
def nearest(+s: U32, +half: U32) -> U32:
  +bit = (half + half : U32)
  ((s + tie(half, U32.is_zero((s .&. bit : U32))) : U32) .&. U32.not((bit - 1 : U32)) : U32)

def rounded.go(n: Nat, +s: U32, +half: U32, fits: Bool) -> U32:
  match n:
    case 0n:
      nearest(s, half)
    case 1n+p:
      match fits:
        case True{}:
          nearest(s, half)
        case False{}:
          rounded.go(p, s, (half + half : U32), U32.is_lt(s, (half * 67108864 : U32)))

def rounded.if(+s: U32, exact: Bool) -> U32:
  match exact:
    case True{}:
      s
    case False{}:
      rounded.go(7n, s, 1, U32.is_lt(s, 33554432))

# Round an exact sum below 2^32 to 24 significant bits.
def rounded(+s: U32) -> U32:
  rounded.if(s, U32.is_lt(s, 16777216))

def pick(b: Bool, x: U32, y: U32) -> U32:
  match b:
    case True{}:
      x
    case False{}:
      y

def lower(+a: U32, +b: U32) -> U32:
  pick(U32.is_lt(b, a), b, a)

# Never changes a reachable value: it only makes the bounds easy to prove.
def within(+x: U32) -> U32:
  lower(x, one())

# max(a - b, 0)
def above(+a: U32, +b: U32) -> U32:
  pick(U32.is_lt(b, a), rounded((a - b : U32)), 0)

# ---- Accepting items ----

def asleep(c: Cell) -> Bool:
  match c:
    case Belt{load, low, nap}:
      Nat.is_eq(nap, 60n)
    case Smelt{coal, sand, made, progress, turn}:
      False{}
    case Still{}:
      False{}

def entry(side: Bool) -> U32:
  match side:
    case True{}:
      middle()
    case False{}:
      0

def open(low: U32, side: Bool) -> Bool:
  match side:
    case True{}:
      U32.is_lt(side_gap(), low)
    case False{}:
      U32.is_le(gap(), low)

# The new item is always the rearmost, even when it enters at the middle.
def push(load: Load, item: Item, y: U32) -> Maybe<&2, Load>:
  match load:
    case Empty{}:
      Some{One{item, y}}
    case One{a, p}:
      Some{Two{a, p, item, y}}
    case Two{a, p, b, q}:
      Some{Three{a, p, b, q, item, y}}
    case Three{a, p, b, q, c, r}:
      None{}

def woken(low: U32, load: Maybe<&2, Load>) -> Maybe<&2, Cell>:
  match load:
    case None{}:
      None{}
    case Some{l}:
      Some{Belt{l, low, 0n}}

def enter(free: Bool, load: Load, item: Item, y: U32, low: U32) -> Maybe<&2, Cell>:
  match free:
    case True{}:
      woken(low, push(load, item, y))
    case False{}:
      None{}

def add_coal(room: Bool, coal: Nat, sand: Nat, made: Nat, progress: U32, turn: Nat) ->
    Maybe<&2, Cell>:
  match room:
    case True{}:
      Some{Smelt{1n+coal, sand, made, progress, turn}}
    case False{}:
      None{}

def add_sand(room: Bool, coal: Nat, sand: Nat, made: Nat, progress: U32, turn: Nat) ->
    Maybe<&2, Cell>:
  match room:
    case True{}:
      Some{Smelt{coal, 1n+sand, made, progress, turn}}
    case False{}:
      None{}

def receive(c: Cell, +side: Bool, item: Item) -> Maybe<&2, Cell>:
  match c:
    case Belt{load, +low, nap}:
      enter(open(low, side), load, item, entry(side), low)
    case Smelt{+coal, +sand, made, progress, turn}:
      match item:
        case Coal{}:
          add_coal(Nat.is_lt(coal, 10n), coal, sand, made, progress, turn)
        case Sand{}:
          add_sand(Nat.is_lt(sand, 10n), coal, sand, made, progress, turn)
        case Silicon{}:
          None{}
    case Still{}:
      None{}

def wake(woke: Bool, i: Nat, todo: +List<Nat>) -> +List<Nat>:
  match woke:
    case True{}:
      List.append(&2, Nat, todo, [i])
    case False{}:
      todo

def stored(got: Maybe<&2, Cell>, woke: Bool, +i: Nat, w: Work) -> Maybe<&2, Work>:
  match got:
    case None{}:
      None{}
    case Some{c}:
      match w:
        case Work{cells, done, todo, sold, wrong, lost}:
          Some{Work{List.set(&2, Cell, cells, i, c), done, wake(woke, i, todo), sold, wrong, lost}}

def hand(target: Maybe<&2, Cell>, i: Nat, side: Bool, item: Item, w: Work) -> Maybe<&2, Work>:
  match target:
    case None{}:
      None{}
    case Some{+c}:
      stored(receive(c, side, item), asleep(c), i, w)

def ship(item: Item, w: Work) -> Work:
  match item w:
    case Silicon{} Work{cells, done, todo, sold, wrong, lost}:
      Work{cells, done, todo, 1n+sold, wrong, lost}
    case o Work{cells, done, todo, sold, wrong, lost}:
      Work{cells, done, todo, sold, True{}, lost}

# None: refused, and nothing changed.
def offer(exit: Exit, item: Item, w: Work) -> Maybe<&2, Work>:
  match exit:
    case Wall{}:
      None{}
    case Sink{}:
      Some{ship(item, w)}
    case Into{+i, side}:
      match w:
        case Work{+cells, done, todo, sold, wrong, lost}:
          hand(List.get(&2, Cell, cells, i), i, side, item, Work{cells, done, todo, sold, wrong, lost})

# ---- Belts ----

def low_of(c: Maybe<&2, Cell>) -> U32:
  match c:
    case Some{Belt{load, low, nap}}:
      low
    case o:
      one()

def next_low(exit: Exit, cells: +List<Cell>) -> U32:
  match exit:
    case Into{i, side}:
      low_of(List.get(&2, Cell, cells, i))
    case o:
      one()

# An item stops where the gap to the next belt's rearmost item is kept.
def limit(aligned: Bool, exit: Exit, cells: +List<Cell>) -> U32:
  match aligned:
    case True{}:
      rounded((one() - above(gap(), next_low(exit, cells)) : U32))
    case False{}:
      one()

def lead(+p: U32, speed: U32, limit: U32) -> U32:
  within(lower(rounded((p + speed : U32)), limit))

def follow(+q: U32, ahead: U32, speed: U32, limit: U32) -> U32:
  within(lower(rounded((q + lower(above(above(ahead, gap()), q), speed) : U32)), limit))

def exits(end: Bool, exit: Exit, item: Item, w: Work) -> Maybe<&2, Work>:
  match end:
    case True{}:
      offer(exit, item, w)
    case False{}:
      None{}

def leave(+p: U32, exit: Exit, item: Item, w: Work) -> Maybe<&2, Work>:
  exits(U32.is_le(one(), p), exit, item, w)

def one.go(left: Maybe<&2, Work>, a: Item, +p: U32, w: Work) -> Moved:
  match left:
    case Some{v}:
      Moved{Belt{Empty{}, one(), 0n}, v}
    case None{}:
      Moved{Belt{One{a, p}, p, 0n}, w}

def move1(+a: Item, +p: U32, exit: Exit, +w: Work) -> Moved:
  one.go(leave(p, exit, a, w), a, p, w)

def two.go(left: Maybe<&2, Work>, a: Item, +p: U32, b: Item, +q: U32,
  +speed: U32, +limit: U32, exit: Exit, w: Work) -> Moved:
  match left:
    case Some{v}:
      move1(b, lead(q, speed, limit), exit, v)
    case None{}:
      +q1 = follow(q, p, speed, limit)
      Moved{Belt{Two{a, p, b, q1}, lower(p, q1), 0n}, w}

def move2(+a: Item, +p: U32, b: Item, q: U32, speed: U32, limit: U32, +exit: Exit, +w: Work) ->
    Moved:
  two.go(leave(p, exit, a, w), a, p, b, q, speed, limit, exit, w)

def three.go(left: Maybe<&2, Work>, a: Item, +p: U32, b: Item, +q: U32, c: Item, +r: U32,
  +speed: U32, +limit: U32, exit: Exit, w: Work) -> Moved:
  match left:
    case Some{v}:
      move2(b, lead(q, speed, limit), c, r, speed, limit, exit, v)
    case None{}:
      +q1 = follow(q, p, speed, limit)
      +r1 = follow(r, q1, speed, limit)
      Moved{Belt{Three{a, p, b, q1, c, r1}, lower(lower(p, q1), r1), 0n}, w}

def move3(+a: Item, +p: U32, b: Item, q: U32, c: Item, r: U32, speed: U32, limit: U32,
  +exit: Exit, +w: Work) -> Moved:
  three.go(leave(p, exit, a, w), a, p, b, q, c, r, speed, limit, exit, w)

def doze(tired: Bool, nap: Nat) -> Nat:
  match tired:
    case True{}:
      1n+nap
    case False{}:
      nap

def roll(load: Load, +nap: Nat, +speed: U32, exit: Exit, +limit: U32, w: Work) -> Moved:
  match load:
    case Empty{}:
      Moved{Belt{Empty{}, one(), doze(Nat.is_lt(nap, 60n), nap)}, w}
    case One{a, p}:
      move1(a, lead(p, speed, limit), exit, w)
    case Two{a, p, b, q}:
      move2(a, lead(p, speed, limit), b, q, speed, limit, exit, w)
    case Three{a, p, b, q, c, r}:
      move3(a, lead(p, speed, limit), b, q, c, r, speed, limit, exit, w)

# ---- Smelters ----

# A 2x2 block touches at most eight belts, so turn stays below eight. Turning
# past the last exit starts again at the first, as the game's modulus does.
def advance(room: Bool, k: Nat) -> Nat:
  match room:
    case True{}:
      1n+k
    case False{}:
      0n

def try(sent: Maybe<&2, Work>, +k: Nat, rest: Unit -> Maybe<&2, Sent>) ->
    Maybe<&2, Sent>:
  match sent:
    case Some{v}:
      Some{Sent{advance(Nat.is_lt(k, 7n), k), v}}
    case None{}:
      rest(Unit{})

def due(now: Bool, exit: Exit, w: Work) -> Maybe<&2, Work>:
  match now:
    case True{}:
      offer(exit, Silicon{}, w)
    case False{}:
      None{}

# late: the exits from turn on; otherwise the ones before it.
def seek(outs: +List<Exit>, +k: Nat, +turn: Nat, +late: Bool, +w: Work) -> Maybe<&2, Sent>:
  match outs:
    case Nil{}:
      None{}
    case Con{e, rest}:
      try(due(Bool.not(Bool.xor(Nat.is_le(turn, k), late)), e, w), k,
        u => seek(rest, 1n+k, turn, late, w))

def or_early(found: Maybe<&2, Sent>, outs: +List<Exit>, turn: Nat, w: Work) ->
    Maybe<&2, Sent>:
  match found:
    case Some{f}:
      Some{f}
    case None{}:
      seek(outs, 0n, turn, False{}, w)

def unload(+outs: +List<Exit>, +turn: Nat, +w: Work) -> Maybe<&2, Sent>:
  or_early(seek(outs, 0n, turn, True{}, w), outs, turn, w)

# A new silicon goes straight out if a neighbour takes it, else into the buffer.
def crafted(out: Maybe<&2, Sent>, coal: Nat, sand: Nat, made: Nat, progress: U32,
  turn: Nat, w: Work) -> Moved:
  match out:
    case Some{Sent{t, v}}:
      Moved{Smelt{coal, sand, made, progress, t}, v}
    case None{}:
      Moved{Smelt{coal, sand, 1n+made, progress, turn}, w}

def heat(unfinished: Bool, coal: Nat, sand: Nat, made: Nat, +progress: U32, full: U32, +turn: Nat,
  outs: +List<Exit>, +w: Work) -> Moved:
  match unfinished:
    case True{}:
      Moved{Smelt{1n+coal, 2n+sand, made, within(progress), turn}, w}
    case False{}:
      crafted(unload(outs, turn, w), coal, sand, made, within((progress - full : U32)), turn, w)

def cook(ready: Bool, coal: Nat, sand: Nat, made: Nat, +progress: U32, turn: Nat,
  gain: U32, +full: U32, outs: +List<Exit>, w: Work) -> Moved:
  match ready coal sand:
    case True{} 1n+c 2n+s:
      +p = rounded((progress + gain : U32))
      heat(U32.is_lt(p, full), c, s, made, p, full, turn, outs, w)
    case _ c s:
      Moved{Smelt{c, s, made, progress, turn}, w}

def dumped(out: Maybe<&2, Sent>, coal: Nat, sand: Nat, made: Nat, progress: U32,
  turn: Nat, w: Work) -> Moved:
  match out:
    case Some{Sent{t, v}}:
      Moved{Smelt{coal, sand, made, progress, t}, v}
    case None{}:
      Moved{Smelt{coal, sand, 1n+made, progress, turn}, w}

def dump(fire: Bool, outs: +List<Exit>, r: Moved) -> Moved:
  match fire:
    case False{}:
      r
    case True{}:
      match r:
        case Moved{Smelt{coal, sand, 1n+made, progress, +turn}, +w}:
          dumped(unload(outs, turn, w), coal, sand, made, progress, turn, w)
        case Moved{c, w}:
          Moved{c, w}

# ---- One tick ----

def update(part: Maybe<&2, Part>, c: Cell, fire: Bool, w: Work) -> Moved:
  match part:
    case Some{Track{speed, +exit, aligned}}:
      match c:
        case Belt{load, low, nap}:
          match w:
            case Work{+cells, done, todo, sold, wrong, lost}:
              roll(load, nap, speed, exit, limit(aligned, exit, cells),
                Work{cells, done, todo, sold, wrong, lost})
        case o:
          Moved{o, w}
    case Some{Oven{powered, gain, full, +outs}}:
      match c:
        case Smelt{coal, sand, +made, progress, turn}:
          dump(fire, outs, cook(powered && Nat.is_lt(made, 10n), coal, sand, made,
            progress, turn, gain, full, outs, w))
        case o:
          Moved{o, w}
    case o:
      Moved{c, w}

# Removing a sleeping belt moves the last entry of the order into its place.
def swap.go(t: +List<Nat>, h: Nat, acc: +List<Nat>) -> +List<Nat>:
  match t:
    case Nil{}:
      h <> List.reverse(&2, Nat, acc)
    case Con{x, r}:
      swap.go(r, x, h <> acc)

def swap(todo: +List<Nat>) -> +List<Nat>:
  match todo:
    case Nil{}:
      Nil{}
    case Con{h, t}:
      swap.go(t, h, Nil{})

def requeue(gone: Bool, c: Cell, +i: Nat, w: Work) -> Work:
  match gone:
    case True{}:
      match w:
        case Work{cells, done, todo, sold, wrong, lost}:
          Work{List.set(&2, Cell, cells, i, c), done, swap(todo), sold, wrong, lost}
    case False{}:
      match w:
        case Work{cells, done, todo, sold, wrong, lost}:
          Work{List.set(&2, Cell, cells, i, c), i <> done, todo, sold, wrong, lost}

def settle(i: Nat, r: Moved) -> Work:
  match r:
    case Moved{+c, w}:
      requeue(asleep(c), c, i, w)

def visit(cell: Maybe<&2, Cell>, part: Maybe<&2, Part>, i: Nat, fire: Bool, w: Work) -> Work:
  match cell:
    case None{}:
      match w:
        case Work{cells, done, todo, sold, wrong, lost}:
          Work{cells, i <> done, todo, sold, wrong, True{}}
    case Some{c}:
      settle(i, update(part, c, fire, w))

def run(fuel: Nat, +parts: +List<Part>, +fire: Bool, w: Work) -> Work:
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
          run(f, parts, fire, visit(List.get(&2, Cell, cells, i), List.get(&2, Part, parts, i),
            i, fire, Work{cells, done, rest, sold, wrong, lost}))

# A feed's backlog, the items it placed this tick, and the work so far.
type Fill is Data:
  Fill{level: Nat, count: Nat, work: Work}

def fed(took: Maybe<&2, Work>, level: Nat, unit: Nat, count: Nat, w: Work) -> Fill:
  match took:
    case Some{v}:
      Fill{Nat.sub(level, unit), 1n+count, v}
    case None{}:
      Fill{level, count, w}

# A belt holds three items, so three rounds are as good as the trial's while loop.
def fill.go(n: Nat, +port: Nat, +unit: Nat, +item: Item, f: Fill) -> Fill:
  match n:
    case 0n:
      f
    case 1n+p:
      match f:
        case Fill{+level, count, +w}:
          fill.go(p, port, unit, item, fed(exits(Nat.is_le(unit, level), Into{port, False{}}, item, w),
            level, unit, count, w))

# The trial lets at most five items wait.
def capped(unit: Nat, f: Fill) -> Fill:
  match f:
    case Fill{level, count, w}:
      Fill{Nat.min(level, Nat.mul(5n, unit)), count, w}

def fill(f: Feed, item: Item, level: Nat, w: Work) -> Fill:
  match f:
    case Feed{None{}, +rate}:
      capped(Rate.den(rate), Fill{Nat.add(Rate.num(rate), level), 0n, w})
    case Feed{Some{i}, +rate}:
      capped(Rate.den(rate), fill.go(3n, i, Rate.den(rate), item,
        Fill{Nat.add(Rate.num(rate), level), 0n, w}))

def same_item(a: Item, b: Item) -> Bool:
  match a b:
    case Coal{} Coal{}:
      True{}
    case Sand{} Sand{}:
      True{}
    case Silicon{} Silicon{}:
      True{}
    case _ _:
      False{}

def pure(c: Maybe<&2, Cell>, +item: Item) -> Bool:
  match c:
    case Some{Belt{One{a, p}, low, nap}}:
      same_item(a, item)
    case Some{Belt{Two{a, p, b, q}, low, nap}}:
      same_item(a, item) && same_item(b, item)
    case Some{Belt{Three{a, p, b, q, c, r}, low, nap}}:
      same_item(a, item) && (same_item(b, item) && same_item(c, item))
    case o:
      True{}

def port_pure(f: Feed, item: Item, cells: +List<Cell>) -> Bool:
  match f:
    case Feed{None{}, rate}:
      True{}
    case Feed{Some{i}, rate}:
      pure(List.get(&2, Cell, cells, i), item)

def deliver(fault: Bool, sold: Nat) -> Nat:
  match fault:
    case True{}:
      0n
    case False{}:
      sold

def finish(+fault: Bool, cells: +List<Cell>, order: +List<Nat>, coal: Nat, sand: Nat, clock: Nat,
  sold: Nat, coal_in: Nat, sand_in: Nat) -> After:
  After{State{cells, order, coal, sand, clock, fault}, Report{deliver(fault, sold), coal_in, sand_in}}

def close(m: Machine, w: Work, coal: Nat, coal_in: Nat, sand: Nat, sand_in: Nat, clock: Nat,
  fault: Bool) -> After:
  match m:
    case Machine{parts, coal_feed, sand_feed}:
      match w:
        case Work{+cells, done, todo, sold, wrong, lost}:
          finish(fault || (lost || (wrong || Bool.not(port_pure(coal_feed, Coal{}, cells) &&
              port_pure(sand_feed, Sand{}, cells)))),
            cells, List.reverse.go(&2, Nat, done, todo), coal, sand, clock, sold, coal_in, sand_in)

def later(clock: Nat) -> Nat:
  match clock:
    case 4n+c:
      0n
    case c:
      1n+c

# never_lost shows that four updates per part are enough.
def with_sand(+m: Machine, f: Fill, coal: Nat, coal_in: Nat, +clock: Nat, fault: Bool) -> After:
  match m:
    case Machine{+parts, coal_feed, sand_feed}:
      match f:
        case Fill{sand, sand_in, w}:
          close(Machine{parts, coal_feed, sand_feed},
            run(Nat.mul(4n, List.length(&2, Part, parts)), parts, Nat.is_eq(clock, 0n), w),
            coal, coal_in, sand, sand_in, clock, fault)

def with_coal(+m: Machine, f: Fill, sand: Nat, clock: Nat, fault: Bool) -> After:
  match m:
    case Machine{parts, coal_feed, +sand_feed}:
      match f:
        case Fill{coal, coal_in, w}:
          with_sand(Machine{parts, coal_feed, sand_feed}, fill(sand_feed, Sand{}, sand, w),
            coal, coal_in, clock, fault)

def tick(+m: Machine, s: State) -> After:
  match m:
    case Machine{parts, +coal_feed, sand_feed}:
      match s:
        case State{cells, order, coal, sand, clock, fault}:
          with_coal(Machine{parts, coal_feed, sand_feed},
            fill(coal_feed, Coal{}, coal, Work{cells, Nil{}, order, 0n, False{}, False{}}),
            sand, later(clock), fault)

# ---- From a layout to a machine ----

# Coordinates here are one more than the layout's, so west of 0 exists.
type Spot is Data:
  Spot{index: Nat, block: Game.Block, x: Nat, y: Nat, rot: Game.Rot}

def inside(+at: Nat, +from: Nat, size: Nat) -> Bool:
  Nat.is_le(from, at) && Nat.is_lt(at, Nat.add(from, size))

def find.if(hit: Bool, s: Spot, rest: Unit -> Maybe<&2, Spot>) -> Maybe<&2, Spot>:
  match hit:
    case True{}:
      Some{s}
    case False{}:
      rest(Unit{})

# The block covering a tile.
def find(tiles: +List<Game.Tile>, +k: Nat, +x: Nat, +y: Nat) -> Maybe<&2, Spot>:
  match tiles:
    case Nil{}:
      None{}
    case Con{Game.Tile{+b, +tx, +ty, rot, links}, rest}:
      find.if(inside(x, 1n+tx, Game.size(b)) && inside(y, 1n+ty, Game.size(b)),
        Spot{k, b, 1n+tx, 1n+ty, rot}, u => find(rest, 1n+k, x, y))

def front(rot: Game.Rot, x: Nat, y: Nat) -> Nat & Nat:
  match rot:
    case Game.East{}:
      (2n+x, 1n+y)
    case Game.North{}:
      (1n+x, 2n+y)
    case Game.West{}:
      (x, 1n+y)
    case Game.South{}:
      (1n+x, y)

# How an item moving in one direction meets a belt facing another. Head-on is refused.
def meet(k: Nat, moving: Game.Rot, facing: Game.Rot) -> Exit:
  match moving facing:
    case Game.East{} Game.East{}:
      Into{k, False{}}
    case Game.North{} Game.North{}:
      Into{k, False{}}
    case Game.West{} Game.West{}:
      Into{k, False{}}
    case Game.South{} Game.South{}:
      Into{k, False{}}
    case Game.East{} Game.West{}:
      Wall{}
    case Game.West{} Game.East{}:
      Wall{}
    case Game.North{} Game.South{}:
      Wall{}
    case Game.South{} Game.North{}:
      Wall{}
    case _ _:
      Into{k, True{}}

def straight(e: Exit) -> Bool:
  match e:
    case Into{i, False{}}:
      True{}
    case o:
      False{}

def belt_to(speed: U32, +e: Exit) -> Part:
  Track{speed, e, straight(e)}

def track(speed: U32, rot: Game.Rot, target: Maybe<&2, Spot>) -> Part:
  match target:
    case None{}:
      Track{speed, Wall{}, False{}}
    case Some{Spot{k, b, x, y, facing}}:
      match b:
        case Game.Smelter{}:
          Track{speed, Into{k, False{}}, False{}}
        case Game.Node{}:
          Track{speed, Wall{}, False{}}
        case o:
          belt_to(speed, meet(k, rot, facing))

def find_at(tiles: +List<Game.Tile>, at: Nat & Nat) -> Maybe<&2, Spot>:
  match at:
    case (x, y):
      find(tiles, 0n, x, y)

def port_track(port: Bool, speed: U32, +rot: Game.Rot, tiles: +List<Game.Tile>, x: Nat, y: Nat) -> Part:
  match port:
    case True{}:
      Track{speed, Sink{}, False{}}
    case False{}:
      track(speed, rot, find_at(tiles, front(rot, x, y)))

# The lowest column and row, and the highest column.
type Box is Data:
  Box{left: Nat, bottom: Nat, right: Nat}

def box(tiles: +List<Game.Tile>, b: Box) -> Box:
  match tiles:
    case Nil{}:
      b
    case Con{Game.Tile{t, +x, y, rot, links}, rest}:
      match b:
        case Box{left, bottom, right}:
          box(rest, Box{Nat.min(left, x), Nat.min(bottom, y),
            Nat.max(right, Nat.sub(Nat.add(x, Game.size(t)), 1n))})

def is_east(r: Game.Rot) -> Bool:
  match r:
    case Game.East{}:
      True{}
    case o:
      False{}

def is_sink(b: Box, x: Nat, y: Nat, rot: Game.Rot) -> Bool:
  match b:
    case Box{left, bottom, right}:
      is_east(rot) && (Nat.is_eq(x, right) && Nat.is_eq(y, bottom))

# The direction from the smelter at x, y to a belt touching it.
def toward(e: Bool, n: Bool, w: Bool, s: Bool) -> Maybe<&2, Game.Rot>:
  match e n w s:
    case True{} _ _ _:
      Some{Game.East{}}
    case _ True{} _ _:
      Some{Game.North{}}
    case _ _ True{} _:
      Some{Game.West{}}
    case _ _ _ True{}:
      Some{Game.South{}}
    case _ _ _ _:
      None{}

def touch(+x: Nat, +y: Nat, +bx: Nat, +by: Nat) -> Maybe<&2, Game.Rot>:
  toward(Nat.is_eq(bx, 2n+x) && inside(by, y, 2n), Nat.is_eq(by, 2n+y) && inside(bx, x, 2n),
    Nat.is_eq(1n+bx, x) && inside(by, y, 2n), Nat.is_eq(1n+by, y) && inside(bx, x, 2n))

def unless_wall(e: Exit, rest: +List<Exit>) -> +List<Exit>:
  match e:
    case Wall{}:
      rest
    case o:
      o <> rest

def out_of(side: Maybe<&2, Game.Rot>, k: Nat, facing: Game.Rot, rest: +List<Exit>) -> +List<Exit>:
  match side:
    case None{}:
      rest
    case Some{r}:
      unless_wall(meet(k, r, facing), rest)

# Belts that can take silicon, in placement order. See MACHINE.md: for
# neighbours placed before the smelter the game's own order is unspecified.
def outs(tiles: +List<Game.Tile>, +k: Nat, +x: Nat, +y: Nat) -> +List<Exit>:
  match tiles:
    case Nil{}:
      Nil{}
    case Con{Game.Tile{b, bx, by, rot, links}, rest}:
      match b:
        case Game.Smelter{}:
          outs(rest, 1n+k, x, y)
        case Game.Node{}:
          outs(rest, 1n+k, x, y)
        case o:
          out_of(touch(x, y, bx, by), k, rot, outs(rest, 1n+k, x, y))

# ---- Power ----

# Distance between a node and the smelter's edge along one axis, in half
# tiles; the node's centre is at 2n + 1 and the smelter spans 2s to 2s + 4.
def reach(+n: Nat, +s: Nat) -> Nat:
  Nat.add(Nat.sub(Nat.double(s), 1n+Nat.double(n)), Nat.sub(1n+Nat.double(n), 4n+Nat.double(s)))

def square(+n: Nat) -> Nat:
  Nat.mul(n, n)

# laserRange is 6 tiles, exclusive.
def in_range(nx: Nat, ny: Nat, sx: Nat, sy: Nat) -> Bool:
  Nat.is_lt(Nat.add(square(reach(nx, sx)), square(reach(ny, sy))), 144n)

# A smelter's index and position.
type Hub is Data:
  Hub{index: Nat, x: Nat, y: Nat}

def is_at(h: Hub, x: Nat, y: Nat) -> Bool:
  match h:
    case Hub{i, hx, hy}:
      Nat.is_eq(hx, x) && Nat.is_eq(hy, y)

def linked_at(hs: +List<Hub>, +x: Nat, +y: Nat) -> Bool:
  match hs:
    case Nil{}:
      False{}
    case Con{h, t}:
      is_at(h, x, y) || linked_at(t, x, y)

def unlink.if(hit: Bool, h: Hub, t: +List<Hub>, rest: +List<Hub>) -> +List<Hub>:
  match hit:
    case True{}:
      t
    case False{}:
      h <> rest

def unlink(hs: +List<Hub>, +x: Nat, +y: Nat) -> +List<Hub>:
  match hs:
    case Nil{}:
      Nil{}
    case Con{+h, +t}:
      unlink.if(is_at(h, x, y), h, t, unlink(t, x, y))

def join.if(ok: Bool, h: Hub, hs: +List<Hub>) -> +List<Hub>:
  match ok:
    case True{}:
      h <> hs
    case False{}:
      hs

# Up to 10 links; a second link to the same smelter changes nothing.
def join(target: Maybe<&2, Spot>, nx: Nat, ny: Nat, +hs: +List<Hub>) -> +List<Hub>:
  match target:
    case Some{Spot{k, Game.Smelter{}, 1n++x, 1n++y, rot}}:
      join.if(in_range(nx, ny, x, y) && (Nat.is_lt(List.length(&2, Hub, hs), 10n) &&
        Bool.not(linked_at(hs, x, y))), Hub{k, x, y}, hs)
    case o:
      hs

# A config entry naming the origin of a linked block removes that link.
def link.if(again: Bool, tiles: +List<Game.Tile>, nx: Nat, ny: Nat, +x: Nat, +y: Nat,
  hs: +List<Hub>) -> +List<Hub>:
  match again:
    case True{}:
      unlink(hs, x, y)
    case False{}:
      join(find(tiles, 0n, 1n+x, 1n+y), nx, ny, hs)

def link_all(links: +List<Game.Link>, +tiles: +List<Game.Tile>, +nx: Nat, +ny: Nat,
  +hs: +List<Hub>) -> +List<Hub>:
  match links:
    case Nil{}:
      hs
    case Con{Game.Link{+x, +y}, rest}:
      link_all(rest, tiles, nx, ny, link.if(linked_at(hs, x, y), tiles, nx, ny, x, y, hs))

# The node on the grid. The grid's own link needs one of its ten slots.
type Power is Data:
  Off{}
  On{x: Nat, y: Nat, hubs: +List<Hub>}

def energise(+hs: +List<Hub>, room: Bool, x: Nat, y: Nat) -> Power:
  match room:
    case True{}:
      On{x, y, hs}
    case False{}:
      Off{}

def grid.at(+hs: +List<Hub>, x: Nat, y: Nat) -> Power:
  energise(hs, Nat.is_lt(List.length(&2, Hub, hs), 10n), x, y)

def grid(rest: +List<Game.Tile>, +tiles: +List<Game.Tile>) -> Power:
  match rest:
    case Nil{}:
      Off{}
    case Con{Game.Tile{b, +x, +y, rot, links}, more}:
      match b:
        case Game.Node{}:
          grid.at(link_all(links, tiles, x, y, Nil{}), x, y)
        case o:
          grid(more, tiles)

# A node also powers any smelter it touches.
def powered(p: Power, +x: Nat, +y: Nat) -> Bool:
  match p:
    case Off{}:
      False{}
    case On{nx, ny, hs}:
      Maybe.is_some(&2, Game.Rot, touch(x, y, nx, ny)) || linked_at(hs, x, y)

# ---- Assembly ----

# What a machine is built from.
type Job is Data:
  Job{layout: Game.Layout, request: Rate.Request, timing: Timing}

def oven(t: Timing, on: Bool, outs: +List<Exit>) -> Part:
  match t:
    case Float{}:
      Oven{on, 13421773, one(), outs}
    case Nominal{}:
      Oven{on, 1, 40, outs}

# The tiles, then the trial's two feeder belts and its sink.
def parts(rest: +List<Game.Tile>, +tiles: +List<Game.Tile>, +t: Timing, +b: Box, +p: Power) ->
    +List<Part>:
  match rest:
    case Nil{}:
      [Track{18790482, Wall{}, False{}}, Track{18790482, Wall{}, False{}}, Fixed{}]
    case Con{Game.Tile{block, +x, +y, +rot, links}, more}:
      match block:
        case Game.Smelter{}:
          oven(t, powered(p, x, y), outs(tiles, 0n, x, y)) <> parts(more, tiles, t, b, p)
        case Game.Conveyor{}:
          port_track(is_sink(b, x, y, rot), 18790482, rot, tiles, x, y) <> parts(more, tiles, t, b, p)
        case Game.Titanium{}:
          port_track(is_sink(b, x, y, rot), 43003360, rot, tiles, x, y) <> parts(more, tiles, t, b, p)
        case Game.Node{}:
          Fixed{} <> parts(more, tiles, t, b, p)

def port_of(s: Maybe<&2, Spot>) -> Maybe<&2, Nat>:
  match s:
    case Some{Spot{k, Game.Conveyor{}, x, y, Game.East{}}}:
      Some{k}
    case Some{Spot{k, Game.Titanium{}, x, y, Game.East{}}}:
      Some{k}
    case o:
      None{}

def assemble(+tiles: +List<Game.Tile>, b: Box, t: Timing, q: Rate.Request) -> Machine:
  match b:
    case Box{+left, +bottom, right}:
      match q:
        case Rate.Request{wanted, coal, sand}:
          Machine{parts(tiles, tiles, t, Box{left, bottom, right}, grid(tiles, tiles)),
            Feed{port_of(find(tiles, 0n, 1n+left, 1n+bottom)), Rate.per_tick(coal)},
            Feed{port_of(find(tiles, 0n, 1n+left, 2n+bottom)), Rate.per_tick(sand)}}

# Starts at the first tile, so a print may lie anywhere.
def box_of(tiles: +List<Game.Tile>) -> Box:
  match tiles:
    case Nil{}:
      Box{0n, 0n, 0n}
    case Con{Game.Tile{t, +x, y, rot, links}, rest}:
      box(rest, Box{x, y, Nat.sub(Nat.add(x, Game.size(t)), 1n)})

def compile(j: Job) -> Machine:
  match j:
    case Job{Game.Layout{w, h, +tiles}, q, t}:
      assemble(tiles, box_of(tiles), t, q)

def count_smelters(tiles: +List<Game.Tile>) -> Nat:
  match tiles:
    case Nil{}:
      0n
    case Con{Game.Tile{Game.Smelter{}, x, y, r, ls}, rest}:
      1n+count_smelters(rest)
    case Con{t, rest}:
      count_smelters(rest)

def count_nodes(tiles: +List<Game.Tile>) -> Nat:
  match tiles:
    case Nil{}:
      0n
    case Con{Game.Tile{Game.Node{}, x, y, r, ls}, rest}:
      1n+count_nodes(rest)
    case Con{t, rest}:
      count_nodes(rest)

def is_port(+tiles: +List<Game.Tile>, x: Nat, y: Nat) -> Bool:
  Maybe.is_some(&2, Nat, port_of(find(tiles, 0n, 1n+x, 1n+y)))

def ports(+tiles: +List<Game.Tile>, b: Box) -> Bool:
  match b:
    case Box{+left, +bottom, +right}:
      Nat.is_lt(left, right) && (is_port(tiles, left, bottom) &&
        (is_port(tiles, left, 1n+bottom) && is_port(tiles, right, bottom)))

def trial.tiles(+tiles: +List<Game.Tile>) -> Bool:
  Nat.is_eq(count_nodes(tiles), 1n) && (Nat.is_lt(0n, count_smelters(tiles)) &&
    ports(tiles, box_of(tiles)))

# The layouts siliconTrial accepts, whatever the header says. The trial also
# throws on tiles outside the header, but the game builds them.
def trial(+l: Game.Layout) -> Bool:
  Place.placeable(l) && trial.tiles(Place.tiles(l))

def fresh(p: Part) -> Cell:
  match p:
    case Track{speed, exit, aligned}:
      Belt{Empty{}, one(), 0n}
    case Oven{on, gain, full, outs}:
      Smelt{0n, 0n, 0n, 0, 0n}
    case Fixed{}:
      Still{}

def fresh_all(ps: +List<Part>) -> +List<Cell>:
  match ps:
    case Nil{}:
      Nil{}
    case Con{p, rest}:
      fresh(p) <> fresh_all(rest)

# Nodes never update. The two feeder belts and the sink follow the tiles.
def order(tiles: +List<Game.Tile>, +k: Nat) -> +List<Nat>:
  match tiles:
    case Nil{}:
      [k, 1n+k, 2n+k]
    case Con{Game.Tile{Game.Node{}, x, y, rot, links}, rest}:
      order(rest, 1n+k)
    case Con{t, rest}:
      k <> order(rest, 1n+k)

# A machine carries its own fixed part: Repeat and Service need a closed step.
type Live is Data:
  Live{machine: Machine, state: State}

def start(m: Machine) -> +List<Cell>:
  match m:
    case Machine{parts, coal, sand}:
      fresh_all(parts)

def boot(+m: Machine, +l: Game.Layout) -> Live:
  Live{m, State{start(m), order(Place.tiles(l), 0n), 0n, 0n, 0n, Bool.not(trial(l))}}

def layout_of(j: Job) -> Game.Layout:
  match j:
    case Job{l, q, t}:
      l

def init(+j: Job) -> Live:
  boot(compile(j), layout_of(j))

def after(m: Machine, r: After) -> Live:
  match r:
    case After{s, report}:
      Live{m, s}

# One tick.
def step(x: Live) -> Live:
  match x:
    case Live{+m, s}:
      after(m, tick(m, s))

def report_of(r: After) -> Report:
  match r:
    case After{s, report}:
      report

def report(x: Live) -> Report:
  match x:
    case Live{m, s}:
      report_of(tick(m, s))

def silicon_in(r: Report) -> Nat:
  match r:
    case Report{a, b, c}:
      a

def coal_in(r: Report) -> Nat:
  match r:
    case Report{a, b, c}:
      b

def sand_in(r: Report) -> Nat:
  match r:
    case Report{a, b, c}:
      c

# What the coming tick delivers, and what it takes from the feeds.
def silicon(x: Live) -> Nat:
  silicon_in(report(x))

def coal(x: Live) -> Nat:
  coal_in(report(x))

def sand(x: Live) -> Nat:
  sand_in(report(x))

def tally(m: Machine, r: After) -> Service.Tally<Live>:
  match r:
    case After{s, Report{a, b, c}}:
      Service.Tally{a, b, c, Live{m, s}}

# All of a tick at once, as Service.decide wants it.
def beat(x: Live) -> Service.Tally<Live>:
  match x:
    case Live{+m, s}:
      tally(m, tick(m, s))

def tally_ok(m: Machine, r: After) -> {tally(m, r) == Service.Tally{silicon_in(report_of(r)),
    coal_in(report_of(r)), sand_in(report_of(r)), after(m, r)} : Service.Tally<Live>}:
  match r:
    case After{s, Report{a, b, c}}:
      {==}

law beats:
  for x: Live
  {beat(x) == Service.Tally{silicon(x), coal(x), sand(x), step(x)} : Service.Tally<Live>}

def beats(x):
  match x:
    case Live{+m, +s}:
      tally_ok(m, tick(m, s))

# ---- Equality ----

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def is_true(b: Bool) -> Type:
  match b:
    case True{}:
      Empty
    case False{}:
      Unit

def clash(e: {False{} == True{} : Bool}) -> Empty:
  %e : is_true(_)
  Unit{}

def left(a: Bool, -b: Bool, e: Yes(a && b)) -> Yes(a):
  match a:
    case True{}:
      {==}
    case False{}:
      e

def right(a: Bool, -b: Bool, e: Yes(a && b)) -> Yes(b):
  match a:
    case True{}:
      e
    case False{}:
      Empty.absurd(Yes(b), clash(e))

def joined(-a: Bool, -b: Bool, x: Yes(a), y: Yes(b)) -> Yes(a && b):
  %Equal.sym(Bool, a, True{}, x) : Yes(_ && b)
  y

def item_sound(x: Item, y: Item, e: Yes(same_item(x, y))) -> {x == y : Item}:
  match x y:
    case Coal{} Coal{}:
      {==}
    case Coal{} Sand{}:
      Empty.absurd({Coal{} == Sand{} : Item}, clash(e))
    case Coal{} Silicon{}:
      Empty.absurd({Coal{} == Silicon{} : Item}, clash(e))
    case Sand{} Coal{}:
      Empty.absurd({Sand{} == Coal{} : Item}, clash(e))
    case Sand{} Sand{}:
      {==}
    case Sand{} Silicon{}:
      Empty.absurd({Sand{} == Silicon{} : Item}, clash(e))
    case Silicon{} Coal{}:
      Empty.absurd({Silicon{} == Coal{} : Item}, clash(e))
    case Silicon{} Sand{}:
      Empty.absurd({Silicon{} == Sand{} : Item}, clash(e))
    case Silicon{} Silicon{}:
      {==}

def item_same(x: Item) -> Yes(same_item(x, x)):
  match x:
    case Coal{}:
      {==}
    case Sand{}:
      {==}
    case Silicon{}:
      {==}

def same_bool(a: Bool, b: Bool) -> Bool:
  match a b:
    case True{} True{}:
      True{}
    case False{} False{}:
      True{}
    case _ _:
      False{}

def bool_sound(a: Bool, b: Bool, e: Yes(same_bool(a, b))) -> {a == b : Bool}:
  match a b:
    case True{} True{}:
      {==}
    case False{} False{}:
      {==}
    case True{} False{}:
      Empty.absurd({True{} == False{} : Bool}, clash(e))
    case False{} True{}:
      e

def bool_same(a: Bool) -> Yes(same_bool(a, a)):
  match a:
    case True{}:
      {==}
    case False{}:
      {==}

def nat_sound(a: Nat, b: Nat, e: Yes(Nat.is_eq(a, b))) -> {a == b : Nat}:
  match a b:
    case 0n 0n:
      {==}
    case 0n 1n+q:
      Empty.absurd({0n == 1n+q : Nat}, clash(e))
    case 1n+p 0n:
      Empty.absurd({1n+p == 0n : Nat}, clash(e))
    case 1n+p 1n+q:
      Equal.cong(Nat, Nat, n => 1n+n, p, q, nat_sound(p, q, e))

def nat_same(a: Nat) -> Yes(Nat.is_eq(a, a)):
  match a:
    case 0n:
      {==}
    case 1n+p:
      nat_same(p)

# The heads decide a comparison only when the tails are equal.
def word_step(-p: Nat, x: Bool, -s: Word(p), y: Bool, -t: Word(p), c: Cmp,
  rest: Yes(Cmp.is_eq(c)) -> {s == t : Word(p)}, e: Yes(Cmp.is_eq(Word.cmp.fin(x, y, c)))) ->
    {WCon{x, s} == WCon{y, t} : Word.Con<p>}:
  match x y c:
    case x y LT{}:
      Empty.absurd({WCon{x, s} == WCon{y, t} : Word.Con<p>}, clash(e))
    case x y GT{}:
      Empty.absurd({WCon{x, s} == WCon{y, t} : Word.Con<p>}, clash(e))
    case True{} True{} EQ{}:
      Equal.cong(Word(p), Word.Con<p>, w => WCon{True{}, w}, s, t, rest({==}))
    case False{} False{} EQ{}:
      Equal.cong(Word(p), Word.Con<p>, w => WCon{False{}, w}, s, t, rest({==}))
    case True{} False{} EQ{}:
      Empty.absurd({WCon{True{}, s} == WCon{False{}, t} : Word.Con<p>}, clash(e))
    case False{} True{} EQ{}:
      Empty.absurd({WCon{False{}, s} == WCon{True{}, t} : Word.Con<p>}, clash(e))

def word_sound(n: Nat, x: Word(n), y: Word(n), e: Yes(Cmp.is_eq(Word.cmp(n, x, y)))) ->
    {x == y : Word(n)}:
  match n:
    case 0n:
      match x y:
        case WNil{} WNil{}:
          {==}
    case 1n++p:
      match x y:
        case WCon{a, +s} WCon{b, +t}:
          word_step(p, a, s, b, t, Word.cmp(p, s, t), r => word_sound(p, s, t, r), e)

def head_same(a: Bool) -> {Bool.cmp(a, a) == EQ{} : Cmp}:
  match a:
    case True{}:
      {==}
    case False{}:
      {==}

def word_same(n: Nat, x: Word(n)) -> {Word.cmp(n, x, x) == EQ{} : Cmp}:
  match n:
    case 0n:
      {==}
    case 1n+p:
      match x:
        case WCon{a, +s}:
          %Equal.sym(Cmp, Word.cmp(p, s, s), EQ{}, word_same(p, s)) :
            {Word.cmp.fin(a, a, _) == EQ{} : Cmp}
          head_same(a)

def u32_sound(a: U32, b: U32, e: Yes(U32.is_eq(a, b))) -> {a == b : U32}:
  match a b:
    case U32{x} U32{y}:
      Equal.cong(Word(32n), U32, w => U32{w}, x, y, word_sound(32n, x, y, e))

def u32_same(a: U32) -> Yes(U32.is_eq(a, a)):
  match a:
    case U32{+x}:
      %Equal.sym(Cmp, Word.cmp(32n, x, x), EQ{}, word_same(32n, x)) : Yes(Cmp.is_eq(_))
      {==}

def same_load(x: Load, y: Load) -> Bool:
  match x y:
    case Empty{} Empty{}:
      True{}
    case One{a, b} One{u, v}:
      same_item(a, u) && U32.is_eq(b, v)
    case Two{a, b, c, d} Two{u, v, w, x}:
      same_item(a, u) && (U32.is_eq(b, v) && (same_item(c, w) && U32.is_eq(d, x)))
    case Three{a, b, c, d, e, f} Three{u, v, w, x, y, z}:
      same_item(a, u) && (U32.is_eq(b, v) && (same_item(c, w) && (U32.is_eq(d, x) && (same_item(e, y) && U32.is_eq(f, z)))))
    case _ _:
      False{}

def load_sound(x: Load, y: Load, +ok: Yes(same_load(x, y))) -> {x == y : Load}:
  match x y:
    case Empty{} Empty{}:
      {==}
    case Empty{} One{u, v}:
      Empty.absurd({Empty{} == One{u, v} : Load}, clash(ok))
    case Empty{} Two{u, v, w, x}:
      Empty.absurd({Empty{} == Two{u, v, w, x} : Load}, clash(ok))
    case Empty{} Three{u, v, w, x, y, z}:
      Empty.absurd({Empty{} == Three{u, v, w, x, y, z} : Load}, clash(ok))
    case One{a, b} Empty{}:
      Empty.absurd({One{a, b} == Empty{} : Load}, clash(ok))
    case One{+a, +b} One{+u, +v}:
      s0 = left(same_item(a, u), U32.is_eq(b, v), ok)
      r0 = right(same_item(a, u), U32.is_eq(b, v), ok)
      %item_sound(a, u, s0) : {One{a, b} == One{_, v} : Load}
      %u32_sound(b, v, r0) : {One{a, b} == One{a, _} : Load}
      {==}
    case One{a, b} Two{u, v, w, x}:
      Empty.absurd({One{a, b} == Two{u, v, w, x} : Load}, clash(ok))
    case One{a, b} Three{u, v, w, x, y, z}:
      Empty.absurd({One{a, b} == Three{u, v, w, x, y, z} : Load}, clash(ok))
    case Two{a, b, c, d} Empty{}:
      Empty.absurd({Two{a, b, c, d} == Empty{} : Load}, clash(ok))
    case Two{a, b, c, d} One{u, v}:
      Empty.absurd({Two{a, b, c, d} == One{u, v} : Load}, clash(ok))
    case Two{+a, +b, +c, +d} Two{+u, +v, +w, +x}:
      s0 = left(same_item(a, u), U32.is_eq(b, v) && (same_item(c, w) && U32.is_eq(d, x)), ok)
      +r0 = right(same_item(a, u), U32.is_eq(b, v) && (same_item(c, w) && U32.is_eq(d, x)), ok)
      s1 = left(U32.is_eq(b, v), same_item(c, w) && U32.is_eq(d, x), r0)
      +r1 = right(U32.is_eq(b, v), same_item(c, w) && U32.is_eq(d, x), r0)
      s2 = left(same_item(c, w), U32.is_eq(d, x), r1)
      r2 = right(same_item(c, w), U32.is_eq(d, x), r1)
      %item_sound(a, u, s0) : {Two{a, b, c, d} == Two{_, v, w, x} : Load}
      %u32_sound(b, v, s1) : {Two{a, b, c, d} == Two{a, _, w, x} : Load}
      %item_sound(c, w, s2) : {Two{a, b, c, d} == Two{a, b, _, x} : Load}
      %u32_sound(d, x, r2) : {Two{a, b, c, d} == Two{a, b, c, _} : Load}
      {==}
    case Two{a, b, c, d} Three{u, v, w, x, y, z}:
      Empty.absurd({Two{a, b, c, d} == Three{u, v, w, x, y, z} : Load}, clash(ok))
    case Three{a, b, c, d, e, f} Empty{}:
      Empty.absurd({Three{a, b, c, d, e, f} == Empty{} : Load}, clash(ok))
    case Three{a, b, c, d, e, f} One{u, v}:
      Empty.absurd({Three{a, b, c, d, e, f} == One{u, v} : Load}, clash(ok))
    case Three{a, b, c, d, e, f} Two{u, v, w, x}:
      Empty.absurd({Three{a, b, c, d, e, f} == Two{u, v, w, x} : Load}, clash(ok))
    case Three{+a, +b, +c, +d, +e, +f} Three{+u, +v, +w, +x, +y, +z}:
      s0 = left(same_item(a, u), U32.is_eq(b, v) && (same_item(c, w) && (U32.is_eq(d, x) && (same_item(e, y) && U32.is_eq(f, z)))), ok)
      +r0 = right(same_item(a, u), U32.is_eq(b, v) && (same_item(c, w) && (U32.is_eq(d, x) && (same_item(e, y) && U32.is_eq(f, z)))), ok)
      s1 = left(U32.is_eq(b, v), same_item(c, w) && (U32.is_eq(d, x) && (same_item(e, y) && U32.is_eq(f, z))), r0)
      +r1 = right(U32.is_eq(b, v), same_item(c, w) && (U32.is_eq(d, x) && (same_item(e, y) && U32.is_eq(f, z))), r0)
      s2 = left(same_item(c, w), U32.is_eq(d, x) && (same_item(e, y) && U32.is_eq(f, z)), r1)
      +r2 = right(same_item(c, w), U32.is_eq(d, x) && (same_item(e, y) && U32.is_eq(f, z)), r1)
      s3 = left(U32.is_eq(d, x), same_item(e, y) && U32.is_eq(f, z), r2)
      +r3 = right(U32.is_eq(d, x), same_item(e, y) && U32.is_eq(f, z), r2)
      s4 = left(same_item(e, y), U32.is_eq(f, z), r3)
      r4 = right(same_item(e, y), U32.is_eq(f, z), r3)
      %item_sound(a, u, s0) : {Three{a, b, c, d, e, f} == Three{_, v, w, x, y, z} : Load}
      %u32_sound(b, v, s1) : {Three{a, b, c, d, e, f} == Three{a, _, w, x, y, z} : Load}
      %item_sound(c, w, s2) : {Three{a, b, c, d, e, f} == Three{a, b, _, x, y, z} : Load}
      %u32_sound(d, x, s3) : {Three{a, b, c, d, e, f} == Three{a, b, c, _, y, z} : Load}
      %item_sound(e, y, s4) : {Three{a, b, c, d, e, f} == Three{a, b, c, d, _, z} : Load}
      %u32_sound(f, z, r4) : {Three{a, b, c, d, e, f} == Three{a, b, c, d, e, _} : Load}
      {==}

def load_same(x: Load) -> Yes(same_load(x, x)):
  match x:
    case Empty{}:
      {==}
    case One{+a, +b}:
      joined(same_item(a, a), U32.is_eq(b, b), item_same(a), u32_same(b))
    case Two{+a, +b, +c, +d}:
      joined(same_item(a, a), U32.is_eq(b, b) && (same_item(c, c) && U32.is_eq(d, d)), item_same(a), joined(U32.is_eq(b, b), same_item(c, c) && U32.is_eq(d, d), u32_same(b), joined(same_item(c, c), U32.is_eq(d, d), item_same(c), u32_same(d))))
    case Three{+a, +b, +c, +d, +e, +f}:
      joined(same_item(a, a), U32.is_eq(b, b) && (same_item(c, c) && (U32.is_eq(d, d) && (same_item(e, e) && U32.is_eq(f, f)))), item_same(a), joined(U32.is_eq(b, b), same_item(c, c) && (U32.is_eq(d, d) && (same_item(e, e) && U32.is_eq(f, f))), u32_same(b), joined(same_item(c, c), U32.is_eq(d, d) && (same_item(e, e) && U32.is_eq(f, f)), item_same(c), joined(U32.is_eq(d, d), same_item(e, e) && U32.is_eq(f, f), u32_same(d), joined(same_item(e, e), U32.is_eq(f, f), item_same(e), u32_same(f))))))

def same_cell(x: Cell, y: Cell) -> Bool:
  match x y:
    case Belt{a, b, c} Belt{u, v, w}:
      same_load(a, u) && (U32.is_eq(b, v) && Nat.is_eq(c, w))
    case Smelt{a, b, c, d, e} Smelt{u, v, w, x, y}:
      Nat.is_eq(a, u) && (Nat.is_eq(b, v) && (Nat.is_eq(c, w) && (U32.is_eq(d, x) && Nat.is_eq(e, y))))
    case Still{} Still{}:
      True{}
    case _ _:
      False{}

def cell_sound(x: Cell, y: Cell, +ok: Yes(same_cell(x, y))) -> {x == y : Cell}:
  match x y:
    case Belt{+a, +b, +c} Belt{+u, +v, +w}:
      s0 = left(same_load(a, u), U32.is_eq(b, v) && Nat.is_eq(c, w), ok)
      +r0 = right(same_load(a, u), U32.is_eq(b, v) && Nat.is_eq(c, w), ok)
      s1 = left(U32.is_eq(b, v), Nat.is_eq(c, w), r0)
      r1 = right(U32.is_eq(b, v), Nat.is_eq(c, w), r0)
      %load_sound(a, u, s0) : {Belt{a, b, c} == Belt{_, v, w} : Cell}
      %u32_sound(b, v, s1) : {Belt{a, b, c} == Belt{a, _, w} : Cell}
      %nat_sound(c, w, r1) : {Belt{a, b, c} == Belt{a, b, _} : Cell}
      {==}
    case Belt{a, b, c} Smelt{u, v, w, x, y}:
      Empty.absurd({Belt{a, b, c} == Smelt{u, v, w, x, y} : Cell}, clash(ok))
    case Belt{a, b, c} Still{}:
      Empty.absurd({Belt{a, b, c} == Still{} : Cell}, clash(ok))
    case Smelt{a, b, c, d, e} Belt{u, v, w}:
      Empty.absurd({Smelt{a, b, c, d, e} == Belt{u, v, w} : Cell}, clash(ok))
    case Smelt{+a, +b, +c, +d, +e} Smelt{+u, +v, +w, +x, +y}:
      s0 = left(Nat.is_eq(a, u), Nat.is_eq(b, v) && (Nat.is_eq(c, w) && (U32.is_eq(d, x) && Nat.is_eq(e, y))), ok)
      +r0 = right(Nat.is_eq(a, u), Nat.is_eq(b, v) && (Nat.is_eq(c, w) && (U32.is_eq(d, x) && Nat.is_eq(e, y))), ok)
      s1 = left(Nat.is_eq(b, v), Nat.is_eq(c, w) && (U32.is_eq(d, x) && Nat.is_eq(e, y)), r0)
      +r1 = right(Nat.is_eq(b, v), Nat.is_eq(c, w) && (U32.is_eq(d, x) && Nat.is_eq(e, y)), r0)
      s2 = left(Nat.is_eq(c, w), U32.is_eq(d, x) && Nat.is_eq(e, y), r1)
      +r2 = right(Nat.is_eq(c, w), U32.is_eq(d, x) && Nat.is_eq(e, y), r1)
      s3 = left(U32.is_eq(d, x), Nat.is_eq(e, y), r2)
      r3 = right(U32.is_eq(d, x), Nat.is_eq(e, y), r2)
      %nat_sound(a, u, s0) : {Smelt{a, b, c, d, e} == Smelt{_, v, w, x, y} : Cell}
      %nat_sound(b, v, s1) : {Smelt{a, b, c, d, e} == Smelt{a, _, w, x, y} : Cell}
      %nat_sound(c, w, s2) : {Smelt{a, b, c, d, e} == Smelt{a, b, _, x, y} : Cell}
      %u32_sound(d, x, s3) : {Smelt{a, b, c, d, e} == Smelt{a, b, c, _, y} : Cell}
      %nat_sound(e, y, r3) : {Smelt{a, b, c, d, e} == Smelt{a, b, c, d, _} : Cell}
      {==}
    case Smelt{a, b, c, d, e} Still{}:
      Empty.absurd({Smelt{a, b, c, d, e} == Still{} : Cell}, clash(ok))
    case Still{} Belt{u, v, w}:
      Empty.absurd({Still{} == Belt{u, v, w} : Cell}, clash(ok))
    case Still{} Smelt{u, v, w, x, y}:
      Empty.absurd({Still{} == Smelt{u, v, w, x, y} : Cell}, clash(ok))
    case Still{} Still{}:
      {==}

def cell_same(x: Cell) -> Yes(same_cell(x, x)):
  match x:
    case Belt{+a, +b, +c}:
      joined(same_load(a, a), U32.is_eq(b, b) && Nat.is_eq(c, c), load_same(a), joined(U32.is_eq(b, b), Nat.is_eq(c, c), u32_same(b), nat_same(c)))
    case Smelt{+a, +b, +c, +d, +e}:
      joined(Nat.is_eq(a, a), Nat.is_eq(b, b) && (Nat.is_eq(c, c) && (U32.is_eq(d, d) && Nat.is_eq(e, e))), nat_same(a), joined(Nat.is_eq(b, b), Nat.is_eq(c, c) && (U32.is_eq(d, d) && Nat.is_eq(e, e)), nat_same(b), joined(Nat.is_eq(c, c), U32.is_eq(d, d) && Nat.is_eq(e, e), nat_same(c), joined(U32.is_eq(d, d), Nat.is_eq(e, e), u32_same(d), nat_same(e)))))
    case Still{}:
      {==}

def same_exit(x: Exit, y: Exit) -> Bool:
  match x y:
    case Wall{} Wall{}:
      True{}
    case Sink{} Sink{}:
      True{}
    case Into{a, b} Into{u, v}:
      Nat.is_eq(a, u) && same_bool(b, v)
    case _ _:
      False{}

def exit_sound(x: Exit, y: Exit, +ok: Yes(same_exit(x, y))) -> {x == y : Exit}:
  match x y:
    case Wall{} Wall{}:
      {==}
    case Wall{} Sink{}:
      Empty.absurd({Wall{} == Sink{} : Exit}, clash(ok))
    case Wall{} Into{u, v}:
      Empty.absurd({Wall{} == Into{u, v} : Exit}, clash(ok))
    case Sink{} Wall{}:
      Empty.absurd({Sink{} == Wall{} : Exit}, clash(ok))
    case Sink{} Sink{}:
      {==}
    case Sink{} Into{u, v}:
      Empty.absurd({Sink{} == Into{u, v} : Exit}, clash(ok))
    case Into{a, b} Wall{}:
      Empty.absurd({Into{a, b} == Wall{} : Exit}, clash(ok))
    case Into{a, b} Sink{}:
      Empty.absurd({Into{a, b} == Sink{} : Exit}, clash(ok))
    case Into{+a, +b} Into{+u, +v}:
      s0 = left(Nat.is_eq(a, u), same_bool(b, v), ok)
      r0 = right(Nat.is_eq(a, u), same_bool(b, v), ok)
      %nat_sound(a, u, s0) : {Into{a, b} == Into{_, v} : Exit}
      %bool_sound(b, v, r0) : {Into{a, b} == Into{a, _} : Exit}
      {==}

def exit_same(x: Exit) -> Yes(same_exit(x, x)):
  match x:
    case Wall{}:
      {==}
    case Sink{}:
      {==}
    case Into{+a, +b}:
      joined(Nat.is_eq(a, a), same_bool(b, b), nat_same(a), bool_same(b))

def same_exits(x: +List<Exit>, y: +List<Exit>) -> Bool:
  match x y:
    case Nil{} Nil{}:
      True{}
    case Con{a, b} Con{u, v}:
      same_exit(a, u) && same_exits(b, v)
    case _ _:
      False{}

def exits_sound(x: +List<Exit>, y: +List<Exit>, +ok: Yes(same_exits(x, y))) -> {x == y : +List<Exit>}:
  match x y:
    case Nil{} Nil{}:
      {==}
    case Nil{} Con{u, v}:
      Empty.absurd({Nil{} == Con{u, v} : +List<Exit>}, clash(ok))
    case Con{a, b} Nil{}:
      Empty.absurd({Con{a, b} == Nil{} : +List<Exit>}, clash(ok))
    case Con{+a, +b} Con{+u, +v}:
      s0 = left(same_exit(a, u), same_exits(b, v), ok)
      r0 = right(same_exit(a, u), same_exits(b, v), ok)
      %exit_sound(a, u, s0) : {Con{a, b} == Con{_, v} : +List<Exit>}
      %exits_sound(b, v, r0) : {Con{a, b} == Con{a, _} : +List<Exit>}
      {==}

def exits_same(x: +List<Exit>) -> Yes(same_exits(x, x)):
  match x:
    case Nil{}:
      {==}
    case Con{+a, +b}:
      joined(same_exit(a, a), same_exits(b, b), exit_same(a), exits_same(b))

def same_part(x: Part, y: Part) -> Bool:
  match x y:
    case Track{a, b, c} Track{u, v, w}:
      U32.is_eq(a, u) && (same_exit(b, v) && same_bool(c, w))
    case Oven{a, b, c, d} Oven{u, v, w, x}:
      same_bool(a, u) && (U32.is_eq(b, v) && (U32.is_eq(c, w) && same_exits(d, x)))
    case Fixed{} Fixed{}:
      True{}
    case _ _:
      False{}

def part_sound(x: Part, y: Part, +ok: Yes(same_part(x, y))) -> {x == y : Part}:
  match x y:
    case Track{+a, +b, +c} Track{+u, +v, +w}:
      s0 = left(U32.is_eq(a, u), same_exit(b, v) && same_bool(c, w), ok)
      +r0 = right(U32.is_eq(a, u), same_exit(b, v) && same_bool(c, w), ok)
      s1 = left(same_exit(b, v), same_bool(c, w), r0)
      r1 = right(same_exit(b, v), same_bool(c, w), r0)
      %u32_sound(a, u, s0) : {Track{a, b, c} == Track{_, v, w} : Part}
      %exit_sound(b, v, s1) : {Track{a, b, c} == Track{a, _, w} : Part}
      %bool_sound(c, w, r1) : {Track{a, b, c} == Track{a, b, _} : Part}
      {==}
    case Track{a, b, c} Oven{u, v, w, x}:
      Empty.absurd({Track{a, b, c} == Oven{u, v, w, x} : Part}, clash(ok))
    case Track{a, b, c} Fixed{}:
      Empty.absurd({Track{a, b, c} == Fixed{} : Part}, clash(ok))
    case Oven{a, b, c, d} Track{u, v, w}:
      Empty.absurd({Oven{a, b, c, d} == Track{u, v, w} : Part}, clash(ok))
    case Oven{+a, +b, +c, +d} Oven{+u, +v, +w, +x}:
      s0 = left(same_bool(a, u), U32.is_eq(b, v) && (U32.is_eq(c, w) && same_exits(d, x)), ok)
      +r0 = right(same_bool(a, u), U32.is_eq(b, v) && (U32.is_eq(c, w) && same_exits(d, x)), ok)
      s1 = left(U32.is_eq(b, v), U32.is_eq(c, w) && same_exits(d, x), r0)
      +r1 = right(U32.is_eq(b, v), U32.is_eq(c, w) && same_exits(d, x), r0)
      s2 = left(U32.is_eq(c, w), same_exits(d, x), r1)
      r2 = right(U32.is_eq(c, w), same_exits(d, x), r1)
      %bool_sound(a, u, s0) : {Oven{a, b, c, d} == Oven{_, v, w, x} : Part}
      %u32_sound(b, v, s1) : {Oven{a, b, c, d} == Oven{a, _, w, x} : Part}
      %u32_sound(c, w, s2) : {Oven{a, b, c, d} == Oven{a, b, _, x} : Part}
      %exits_sound(d, x, r2) : {Oven{a, b, c, d} == Oven{a, b, c, _} : Part}
      {==}
    case Oven{a, b, c, d} Fixed{}:
      Empty.absurd({Oven{a, b, c, d} == Fixed{} : Part}, clash(ok))
    case Fixed{} Track{u, v, w}:
      Empty.absurd({Fixed{} == Track{u, v, w} : Part}, clash(ok))
    case Fixed{} Oven{u, v, w, x}:
      Empty.absurd({Fixed{} == Oven{u, v, w, x} : Part}, clash(ok))
    case Fixed{} Fixed{}:
      {==}

def part_same(x: Part) -> Yes(same_part(x, x)):
  match x:
    case Track{+a, +b, +c}:
      joined(U32.is_eq(a, a), same_exit(b, b) && same_bool(c, c), u32_same(a), joined(same_exit(b, b), same_bool(c, c), exit_same(b), bool_same(c)))
    case Oven{+a, +b, +c, +d}:
      joined(same_bool(a, a), U32.is_eq(b, b) && (U32.is_eq(c, c) && same_exits(d, d)), bool_same(a), joined(U32.is_eq(b, b), U32.is_eq(c, c) && same_exits(d, d), u32_same(b), joined(U32.is_eq(c, c), same_exits(d, d), u32_same(c), exits_same(d))))
    case Fixed{}:
      {==}

def same_cells(x: +List<Cell>, y: +List<Cell>) -> Bool:
  match x y:
    case Nil{} Nil{}:
      True{}
    case Con{a, b} Con{u, v}:
      same_cell(a, u) && same_cells(b, v)
    case _ _:
      False{}

def cells_sound(x: +List<Cell>, y: +List<Cell>, +ok: Yes(same_cells(x, y))) -> {x == y : +List<Cell>}:
  match x y:
    case Nil{} Nil{}:
      {==}
    case Nil{} Con{u, v}:
      Empty.absurd({Nil{} == Con{u, v} : +List<Cell>}, clash(ok))
    case Con{a, b} Nil{}:
      Empty.absurd({Con{a, b} == Nil{} : +List<Cell>}, clash(ok))
    case Con{+a, +b} Con{+u, +v}:
      s0 = left(same_cell(a, u), same_cells(b, v), ok)
      r0 = right(same_cell(a, u), same_cells(b, v), ok)
      %cell_sound(a, u, s0) : {Con{a, b} == Con{_, v} : +List<Cell>}
      %cells_sound(b, v, r0) : {Con{a, b} == Con{a, _} : +List<Cell>}
      {==}

def cells_same(x: +List<Cell>) -> Yes(same_cells(x, x)):
  match x:
    case Nil{}:
      {==}
    case Con{+a, +b}:
      joined(same_cell(a, a), same_cells(b, b), cell_same(a), cells_same(b))

def same_parts(x: +List<Part>, y: +List<Part>) -> Bool:
  match x y:
    case Nil{} Nil{}:
      True{}
    case Con{a, b} Con{u, v}:
      same_part(a, u) && same_parts(b, v)
    case _ _:
      False{}

def parts_sound(x: +List<Part>, y: +List<Part>, +ok: Yes(same_parts(x, y))) -> {x == y : +List<Part>}:
  match x y:
    case Nil{} Nil{}:
      {==}
    case Nil{} Con{u, v}:
      Empty.absurd({Nil{} == Con{u, v} : +List<Part>}, clash(ok))
    case Con{a, b} Nil{}:
      Empty.absurd({Con{a, b} == Nil{} : +List<Part>}, clash(ok))
    case Con{+a, +b} Con{+u, +v}:
      s0 = left(same_part(a, u), same_parts(b, v), ok)
      r0 = right(same_part(a, u), same_parts(b, v), ok)
      %part_sound(a, u, s0) : {Con{a, b} == Con{_, v} : +List<Part>}
      %parts_sound(b, v, r0) : {Con{a, b} == Con{a, _} : +List<Part>}
      {==}

def parts_same(x: +List<Part>) -> Yes(same_parts(x, x)):
  match x:
    case Nil{}:
      {==}
    case Con{+a, +b}:
      joined(same_part(a, a), same_parts(b, b), part_same(a), parts_same(b))

def same_nats(x: +List<Nat>, y: +List<Nat>) -> Bool:
  match x y:
    case Nil{} Nil{}:
      True{}
    case Con{a, b} Con{u, v}:
      Nat.is_eq(a, u) && same_nats(b, v)
    case _ _:
      False{}

def nats_sound(x: +List<Nat>, y: +List<Nat>, +ok: Yes(same_nats(x, y))) -> {x == y : +List<Nat>}:
  match x y:
    case Nil{} Nil{}:
      {==}
    case Nil{} Con{u, v}:
      Empty.absurd({Nil{} == Con{u, v} : +List<Nat>}, clash(ok))
    case Con{a, b} Nil{}:
      Empty.absurd({Con{a, b} == Nil{} : +List<Nat>}, clash(ok))
    case Con{+a, +b} Con{+u, +v}:
      s0 = left(Nat.is_eq(a, u), same_nats(b, v), ok)
      r0 = right(Nat.is_eq(a, u), same_nats(b, v), ok)
      %nat_sound(a, u, s0) : {Con{a, b} == Con{_, v} : +List<Nat>}
      %nats_sound(b, v, r0) : {Con{a, b} == Con{a, _} : +List<Nat>}
      {==}

def nats_same(x: +List<Nat>) -> Yes(same_nats(x, x)):
  match x:
    case Nil{}:
      {==}
    case Con{+a, +b}:
      joined(Nat.is_eq(a, a), same_nats(b, b), nat_same(a), nats_same(b))

def same_port(x: Maybe<&2, Nat>, y: Maybe<&2, Nat>) -> Bool:
  match x y:
    case None{} None{}:
      True{}
    case Some{a} Some{u}:
      Nat.is_eq(a, u)
    case _ _:
      False{}

def port_sound(x: Maybe<&2, Nat>, y: Maybe<&2, Nat>, +ok: Yes(same_port(x, y))) -> {x == y : Maybe<&2, Nat>}:
  match x y:
    case None{} None{}:
      {==}
    case None{} Some{u}:
      Empty.absurd({None{} == Some{u} : Maybe<&2, Nat>}, clash(ok))
    case Some{a} None{}:
      Empty.absurd({Some{a} == None{} : Maybe<&2, Nat>}, clash(ok))
    case Some{+a} Some{+u}:
      %nat_sound(a, u, ok) : {Some{a} == Some{_} : Maybe<&2, Nat>}
      {==}

def port_same(x: Maybe<&2, Nat>) -> Yes(same_port(x, x)):
  match x:
    case None{}:
      {==}
    case Some{+a}:
      nat_same(a)

def same_rate(x: Rate.Rate, y: Rate.Rate) -> Bool:
  match x y:
    case Rate.Rate{a, b} Rate.Rate{u, v}:
      Nat.is_eq(a, u) && Nat.is_eq(b, v)

def rate_sound(x: Rate.Rate, y: Rate.Rate, +ok: Yes(same_rate(x, y))) -> {x == y : Rate.Rate}:
  match x y:
    case Rate.Rate{+a, +b} Rate.Rate{+u, +v}:
      s0 = left(Nat.is_eq(a, u), Nat.is_eq(b, v), ok)
      r0 = right(Nat.is_eq(a, u), Nat.is_eq(b, v), ok)
      %nat_sound(a, u, s0) : {Rate.Rate{a, b} == Rate.Rate{_, v} : Rate.Rate}
      %nat_sound(b, v, r0) : {Rate.Rate{a, b} == Rate.Rate{a, _} : Rate.Rate}
      {==}

def rate_same(x: Rate.Rate) -> Yes(same_rate(x, x)):
  match x:
    case Rate.Rate{+a, +b}:
      joined(Nat.is_eq(a, a), Nat.is_eq(b, b), nat_same(a), nat_same(b))

def same_feed(x: Feed, y: Feed) -> Bool:
  match x y:
    case Feed{a, b} Feed{u, v}:
      same_port(a, u) && same_rate(b, v)

def feed_sound(x: Feed, y: Feed, +ok: Yes(same_feed(x, y))) -> {x == y : Feed}:
  match x y:
    case Feed{+a, +b} Feed{+u, +v}:
      s0 = left(same_port(a, u), same_rate(b, v), ok)
      r0 = right(same_port(a, u), same_rate(b, v), ok)
      %port_sound(a, u, s0) : {Feed{a, b} == Feed{_, v} : Feed}
      %rate_sound(b, v, r0) : {Feed{a, b} == Feed{a, _} : Feed}
      {==}

def feed_same(x: Feed) -> Yes(same_feed(x, x)):
  match x:
    case Feed{+a, +b}:
      joined(same_port(a, a), same_rate(b, b), port_same(a), rate_same(b))

def same_machine(x: Machine, y: Machine) -> Bool:
  match x y:
    case Machine{a, b, c} Machine{u, v, w}:
      same_parts(a, u) && (same_feed(b, v) && same_feed(c, w))

def machine_sound(x: Machine, y: Machine, +ok: Yes(same_machine(x, y))) -> {x == y : Machine}:
  match x y:
    case Machine{+a, +b, +c} Machine{+u, +v, +w}:
      s0 = left(same_parts(a, u), same_feed(b, v) && same_feed(c, w), ok)
      +r0 = right(same_parts(a, u), same_feed(b, v) && same_feed(c, w), ok)
      s1 = left(same_feed(b, v), same_feed(c, w), r0)
      r1 = right(same_feed(b, v), same_feed(c, w), r0)
      %parts_sound(a, u, s0) : {Machine{a, b, c} == Machine{_, v, w} : Machine}
      %feed_sound(b, v, s1) : {Machine{a, b, c} == Machine{a, _, w} : Machine}
      %feed_sound(c, w, r1) : {Machine{a, b, c} == Machine{a, b, _} : Machine}
      {==}

def machine_same(x: Machine) -> Yes(same_machine(x, x)):
  match x:
    case Machine{+a, +b, +c}:
      joined(same_parts(a, a), same_feed(b, b) && same_feed(c, c), parts_same(a), joined(same_feed(b, b), same_feed(c, c), feed_same(b), feed_same(c)))

def same_state(x: State, y: State) -> Bool:
  match x y:
    case State{a, b, c, d, e, f} State{u, v, w, x, y, z}:
      same_cells(a, u) && (same_nats(b, v) && (Nat.is_eq(c, w) && (Nat.is_eq(d, x) && (Nat.is_eq(e, y) && same_bool(f, z)))))

# The equality test is exact, both ways: see state_complete and live_complete.
law state_sound:
  for x: State
  for y: State
  for +ok: {same_state(x, y) == True{} : Bool}
  {x == y : State}

def state_sound(x, y, ok):
  match x y:
    case State{+a, +b, +c, +d, +e, +f} State{+u, +v, +w, +x, +y, +z}:
      s0 = left(same_cells(a, u), same_nats(b, v) && (Nat.is_eq(c, w) && (Nat.is_eq(d, x) && (Nat.is_eq(e, y) && same_bool(f, z)))), ok)
      +r0 = right(same_cells(a, u), same_nats(b, v) && (Nat.is_eq(c, w) && (Nat.is_eq(d, x) && (Nat.is_eq(e, y) && same_bool(f, z)))), ok)
      s1 = left(same_nats(b, v), Nat.is_eq(c, w) && (Nat.is_eq(d, x) && (Nat.is_eq(e, y) && same_bool(f, z))), r0)
      +r1 = right(same_nats(b, v), Nat.is_eq(c, w) && (Nat.is_eq(d, x) && (Nat.is_eq(e, y) && same_bool(f, z))), r0)
      s2 = left(Nat.is_eq(c, w), Nat.is_eq(d, x) && (Nat.is_eq(e, y) && same_bool(f, z)), r1)
      +r2 = right(Nat.is_eq(c, w), Nat.is_eq(d, x) && (Nat.is_eq(e, y) && same_bool(f, z)), r1)
      s3 = left(Nat.is_eq(d, x), Nat.is_eq(e, y) && same_bool(f, z), r2)
      +r3 = right(Nat.is_eq(d, x), Nat.is_eq(e, y) && same_bool(f, z), r2)
      s4 = left(Nat.is_eq(e, y), same_bool(f, z), r3)
      r4 = right(Nat.is_eq(e, y), same_bool(f, z), r3)
      %cells_sound(a, u, s0) : {State{a, b, c, d, e, f} == State{_, v, w, x, y, z} : State}
      %nats_sound(b, v, s1) : {State{a, b, c, d, e, f} == State{a, _, w, x, y, z} : State}
      %nat_sound(c, w, s2) : {State{a, b, c, d, e, f} == State{a, b, _, x, y, z} : State}
      %nat_sound(d, x, s3) : {State{a, b, c, d, e, f} == State{a, b, c, _, y, z} : State}
      %nat_sound(e, y, s4) : {State{a, b, c, d, e, f} == State{a, b, c, d, _, z} : State}
      %bool_sound(f, z, r4) : {State{a, b, c, d, e, f} == State{a, b, c, d, e, _} : State}
      {==}

def state_same(x: State) -> Yes(same_state(x, x)):
  match x:
    case State{+a, +b, +c, +d, +e, +f}:
      joined(same_cells(a, a), same_nats(b, b) && (Nat.is_eq(c, c) && (Nat.is_eq(d, d) && (Nat.is_eq(e, e) && same_bool(f, f)))), cells_same(a), joined(same_nats(b, b), Nat.is_eq(c, c) && (Nat.is_eq(d, d) && (Nat.is_eq(e, e) && same_bool(f, f))), nats_same(b), joined(Nat.is_eq(c, c), Nat.is_eq(d, d) && (Nat.is_eq(e, e) && same_bool(f, f)), nat_same(c), joined(Nat.is_eq(d, d), Nat.is_eq(e, e) && same_bool(f, f), nat_same(d), joined(Nat.is_eq(e, e), same_bool(f, f), nat_same(e), bool_same(f))))))

def same_live(x: Live, y: Live) -> Bool:
  match x y:
    case Live{a, b} Live{u, v}:
      same_machine(a, u) && same_state(b, v)

law live_sound:
  for x: Live
  for y: Live
  for +ok: {same_live(x, y) == True{} : Bool}
  {x == y : Live}

def live_sound(x, y, ok):
  match x y:
    case Live{+a, +b} Live{+u, +v}:
      s0 = left(same_machine(a, u), same_state(b, v), ok)
      r0 = right(same_machine(a, u), same_state(b, v), ok)
      %machine_sound(a, u, s0) : {Live{a, b} == Live{_, v} : Live}
      %state_sound(b, v, r0) : {Live{a, b} == Live{a, _} : Live}
      {==}

def live_same(x: Live) -> Yes(same_live(x, x)):
  match x:
    case Live{+a, +b}:
      joined(same_machine(a, a), same_state(b, b), machine_same(a), state_same(b))

# ---- Bounds ----

def Both(A: Data, B: Data) -> Data:
  Sigma<&2, &2, A, _ => B>

def No(b: Bool) -> Data:
  {b == False{} : Bool}

# No belt position or craft progress passes one.
def AtMost(x: U32) -> Data:
  No(U32.is_lt(one(), x))

def Placed(l: Load) -> Data:
  match l:
    case Empty{}:
      Unit
    case One{a, p}:
      AtMost(p)
    case Two{a, p, b, q}:
      Both(AtMost(p), AtMost(q))
    case Three{a, p, b, q, c, r}:
      Both(AtMost(p), Both(AtMost(q), AtMost(r)))

def Fine(c: Cell) -> Data:
  match c:
    case Belt{load, low, nap}:
      Both(Placed(load), Both(AtMost(low), I.covers(nap, 60n)))
    case Smelt{coal, sand, made, progress, turn}:
      Both(I.covers(coal, 10n), Both(I.covers(sand, 10n), Both(I.covers(made, 10n),
        Both(AtMost(progress), I.covers(turn, 7n)))))
    case Still{}:
      Unit

# n fine cells.
def Good(n: Nat, cells: +List<Cell>) -> Data:
  match n cells:
    case 0n Nil{}:
      Unit
    case 1n+p Con{c, t}:
      Both(Fine(c), Good(p, t))
    case _ _:
      Empty

# Every entry is below n.
def Listed(+n: Nat, xs: +List<Nat>) -> Data:
  match xs:
    case Nil{}:
      Unit
    case Con{i, t}:
      Both(I.covers(1n+i, n), Listed(n, t))

def len(xs: +List<Nat>) -> Nat:
  match xs:
    case Nil{}:
      0n
    case Con{h, t}:
      1n+len(t)

def ones(b: Bool) -> Nat:
  match b:
    case True{}:
      1n
    case False{}:
      0n

# How many belts sleep.
def naps(cells: +List<Cell>) -> Nat:
  match cells:
    case Nil{}:
      0n
    case Con{c, t}:
      Nat.add(ones(asleep(c)), naps(t))

# Queued updates and sleeping belts together: waking a belt keeps the sum.
def pending(cells: +List<Cell>, todo: +List<Nat>) -> Nat:
  Nat.add(naps(cells), len(todo))

def triple(+n: Nat) -> Nat:
  Nat.add(n, Nat.add(n, n))

# m bounds the updates left this tick. k is 1 while an entry is being updated.
def Held(+n: Nat, k: Nat, m: Nat, w: Work) -> Data:
  match w:
    case Work{+cells, +done, +todo, sold, wrong, lost}:
      Both(Good(n, cells), Both(Listed(n, done), Both(Listed(n, todo),
        Both(I.covers(Nat.add(k, Nat.add(len(done), pending(cells, todo))), n),
          Both(I.covers(Nat.add(len(todo), triple(pending(cells, todo))), m), No(lost))))))

def MaybeHeld(n: Nat, k: Nat, m: Nat, o: Maybe<&2, Work>) -> Data:
  match o:
    case None{}:
      Unit
    case Some{w}:
      Held(n, k, m, w)

# A cell that just took an item is awake.
def MaybeNew(o: Maybe<&2, Cell>) -> Data:
  match o:
    case None{}:
      Unit
    case Some{+c}:
      Both(Fine(c), No(asleep(c)))

def MaybePlaced(o: Maybe<&2, Load>) -> Data:
  match o:
    case None{}:
      Unit
    case Some{l}:
      Placed(l)

# ---- Single cells ----

def pick_ok(b: Bool, -x: U32, -y: U32, a: AtMost(x), c: AtMost(y)) -> AtMost(pick(b, x, y)):
  match b:
    case True{}:
      a
    case False{}:
      c

def cap_ok(b: Bool, -x: U32, e: {U32.is_lt(one(), x) == b : Bool}) -> AtMost(pick(b, one(), x)):
  match b:
    case True{}:
      {==}
    case False{}:
      e

def within_ok(+x: U32) -> AtMost(within(x)):
  cap_ok(U32.is_lt(one(), x), x, {==})

def lower_ok(+a: U32, +b: U32, x: AtMost(a), y: AtMost(b)) -> AtMost(lower(a, b)):
  pick_ok(U32.is_lt(b, a), b, a, y, x)

def lead_ok(+p: U32, +speed: U32, +limit: U32) -> AtMost(lead(p, speed, limit)):
  within_ok(lower(rounded((p + speed : U32)), limit))

def follow_ok(+q: U32, +ahead: U32, +speed: U32, +limit: U32) -> AtMost(follow(q, ahead, speed, limit)):
  within_ok(lower(rounded((q + lower(above(above(ahead, gap()), q), speed) : U32)), limit))

def entry_ok(side: Bool) -> AtMost(entry(side)):
  match side:
    case True{}:
      {==}
    case False{}:
      {==}

def push_ok(load: Load, item: Item, -y: U32, ok: Placed(load), new: AtMost(y)) ->
    MaybePlaced(push(load, item, y)):
  match load:
    case Empty{}:
      new
    case One{a, p}:
      (ok, new)
    case Two{a, p, b, q}:
      (x, z) = ok
      (x, (z, new))
    case Three{a, p, b, q, c, r}:
      Unit{}

def woken_ok(-low: U32, load: Maybe<&2, Load>, ok: MaybePlaced(load), x: AtMost(low)) ->
    MaybeNew(woken(low, load)):
  match load:
    case None{}:
      Unit{}
    case Some{l}:
      ((ok, (x, Unit{})), {==})

def enter_ok(free: Bool, +load: Load, +item: Item, +y: U32, -low: U32, ok: Placed(load),
  new: AtMost(y), x: AtMost(low)) -> MaybeNew(enter(free, load, item, y, low)):
  match free:
    case True{}:
      woken_ok(low, push(load, item, y), push_ok(load, item, y, ok, new), x)
    case False{}:
      Unit{}

def below_ten(+a: Nat, e: Yes(Nat.is_lt(a, 10n))) -> I.covers(1n+a, 10n):
  A.covers_of_le(1n+a, 10n, A.succ_le_of_lt(a, 10n, e))

def add_coal_ok(room: Bool, +coal: Nat, -sand: Nat, -made: Nat, -progress: U32, -turn: Nat,
  e: {Nat.is_lt(coal, 10n) == room : Bool}, ok: Fine(Smelt{coal, sand, made, progress, turn})) ->
    MaybeNew(add_coal(room, coal, sand, made, progress, turn)):
  match room:
    case True{}:
      (x, rest) = ok
      ((below_ten(coal, e), rest), {==})
    case False{}:
      Unit{}

def add_sand_ok(room: Bool, -coal: Nat, +sand: Nat, -made: Nat, -progress: U32, -turn: Nat,
  e: {Nat.is_lt(sand, 10n) == room : Bool}, ok: Fine(Smelt{coal, sand, made, progress, turn})) ->
    MaybeNew(add_sand(room, coal, sand, made, progress, turn)):
  match room:
    case True{}:
      (x, rest) = ok
      (y, more) = rest
      ((x, (below_ten(sand, e), more)), {==})
    case False{}:
      Unit{}

def receive_ok(c: Cell, +side: Bool, +item: Item, ok: Fine(c)) -> MaybeNew(receive(c, side, item)):
  match c:
    case Belt{+load, +low, nap}:
      (x, rest) = ok
      (y, z) = rest
      enter_ok(open(low, side), load, item, entry(side), low, x, entry_ok(side), y)
    case Smelt{+coal, +sand, made, progress, turn}:
      match item:
        case Coal{}:
          add_coal_ok(Nat.is_lt(coal, 10n), coal, sand, made, progress, turn, {==}, ok)
        case Sand{}:
          add_sand_ok(Nat.is_lt(sand, 10n), coal, sand, made, progress, turn, {==}, ok)
        case Silicon{}:
          Unit{}
    case Still{}:
      Unit{}

# ---- Lists of cells and indices ----

def put(cells: +List<Cell>, i: Nat, c: Cell) -> +List<Cell>:
  List.set(&2, Cell, cells, i, c)

def look(cells: +List<Cell>, i: Nat) -> Maybe<&2, Cell>:
  List.get(&2, Cell, cells, i)

def good_put(n: Nat, cells: +List<Cell>, i: Nat, -c: Cell, ok: Good(n, cells), new: Fine(c)) ->
    Good(n, put(cells, i, c)):
  match n cells i:
    case 0n Nil{} i:
      ok
    case 0n Con{h, t} i:
      match ok:
    case 1n+p Nil{} i:
      match ok:
    case 1n+p Con{h, t} 0n:
      (x, rest) = ok
      (new, rest)
    case 1n+p Con{h, t} 1n+j:
      (x, rest) = ok
      (x, good_put(p, t, j, c, rest, new))

def MaybeFine(o: Maybe<&2, Cell>) -> Data:
  match o:
    case None{}:
      Unit
    case Some{c}:
      Fine(c)

def good_look(n: Nat, cells: +List<Cell>, i: Nat, ok: Good(n, cells)) -> MaybeFine(look(cells, i)):
  match n cells i:
    case 0n Nil{} i:
      Unit{}
    case 0n Con{h, t} i:
      match ok:
    case 1n+p Nil{} i:
      match ok:
    case 1n+p Con{h, t} 0n:
      (x, rest) = ok
      x
    case 1n+p Con{h, t} 1n+j:
      (x, rest) = ok
      good_look(p, t, j, rest)

def is_none(o: Maybe<&2, Cell>) -> Type:
  match o:
    case None{}:
      Empty
    case Some{c}:
      Unit

# Some{c} == None{} is impossible.
def not_none(-c: Cell, e: {None{} == Some{c} : Maybe<&2, Cell>}) -> Empty:
  %Equal.sym(Maybe<&2, Cell>, None{}, Some{c}, e) : is_none(_)
  Unit{}

def look_below(n: Nat, cells: +List<Cell>, i: Nat, -c: Cell, ok: Good(n, cells),
  e: {look(cells, i) == Some{c} : Maybe<&2, Cell>}) -> I.covers(1n+i, n):
  match n cells i:
    case 0n Nil{} i:
      Empty.absurd(I.covers(1n+i, 0n), not_none(c, e))
    case 0n Con{h, t} i:
      match ok:
    case 1n+p Nil{} i:
      match ok:
    case 1n+p Con{h, t} 0n:
      Unit{}
    case 1n+p Con{h, t} 1n+j:
      (x, rest) = ok
      look_below(p, t, j, c, rest, e)

def look_some(n: Nat, cells: +List<Cell>, i: Nat, ok: Good(n, cells), lt: I.covers(1n+i, n),
  e: {look(cells, i) == None{} : Maybe<&2, Cell>}) -> Empty:
  match n cells i:
    case 0n Nil{} i:
      match lt:
    case 0n Con{h, t} i:
      match ok:
    case 1n+p Nil{} i:
      match ok:
    case 1n+p Con{h, t} 0n:
      not_none(h, Equal.sym(Maybe<&2, Cell>, Some{h}, None{}, e))
    case 1n+p Con{h, t} 1n+j:
      (x, rest) = ok
      look_some(p, t, j, rest, lt, e)

# Storing a cell adds at most that cell to the sleepers.
def naps_put(cells: +List<Cell>, i: Nat, +c: Cell) ->
    I.covers(naps(put(cells, i, c)), Nat.add(ones(asleep(c)), naps(cells))):
  match cells i:
    case Nil{} i:
      Unit{}
    case Con{+h, +t} 0n:
      I.combine(ones(asleep(c)), ones(asleep(c)), naps(t), Nat.add(ones(asleep(h)), naps(t)),
        Rep.le_refl(ones(asleep(c))), I.prepend(naps(t), ones(asleep(h)), naps(t), Rep.le_refl(naps(t))))
    case Con{+h, +t} 1n++j:
      %A.add_left_comm(ones(asleep(h)), ones(asleep(c)), naps(t)) :
        I.covers(Nat.add(ones(asleep(h)), naps(put(t, j, c))), _)
      I.combine(ones(asleep(h)), ones(asleep(h)), naps(put(t, j, c)), Nat.add(ones(asleep(c)), naps(t)),
        Rep.le_refl(ones(asleep(h))), naps_put(t, j, c))

def naps_awake(+cells: +List<Cell>, +i: Nat, +c: Cell, e: No(asleep(c))) ->
    I.covers(naps(put(cells, i, c)), naps(cells)):
  %e : I.covers(naps(put(cells, i, c)), Nat.add(ones(_), naps(cells)))
  naps_put(cells, i, c)

def some_inj(+x: Cell, -y: Cell, e: {Some{x} == Some{y} : Maybe<&2, Cell>}) -> {x == y : Cell}:
  %e : {x == Maybe.default(&2, Cell, _, x) : Cell}
  {==}

def naps_wake(cells: +List<Cell>, i: Nat, +old: Cell, +c: Cell, +was: Yes(asleep(old)), +e: No(asleep(c)),
  at: {look(cells, i) == Some{old} : Maybe<&2, Cell>}) ->
    I.covers(1n+naps(put(cells, i, c)), naps(cells)):
  match cells i:
    case Nil{} i:
      Empty.absurd(I.covers(1n+0n, 0n), not_none(old, at))
    case Con{+h, +t} 0n:
      %Equal.sym(Cell, h, old, some_inj(h, old, at)) : I.covers(1n+Nat.add(ones(asleep(c)), naps(t)), Nat.add(ones(asleep(_)), naps(t)))
      %Equal.sym(Bool, asleep(old), True{}, was) : I.covers(1n+Nat.add(ones(asleep(c)), naps(t)), Nat.add(ones(_), naps(t)))
      %Equal.sym(Bool, asleep(c), False{}, e) : I.covers(Nat.add(ones(_), naps(t)), naps(t))
      Rep.le_refl(naps(t))
    case Con{+h, +t} 1n++j:
      %A.add_succ(ones(asleep(h)), naps(put(t, j, c))) : I.covers(_, Nat.add(ones(asleep(h)), naps(t)))
      I.combine(ones(asleep(h)), ones(asleep(h)), 1n+naps(put(t, j, c)), naps(t),
        Rep.le_refl(ones(asleep(h))), naps_wake(t, j, old, c, was, e, at))

def len_snoc(xs: +List<Nat>, i: Nat) -> {len(List.append(&2, Nat, xs, [i])) == 1n+len(xs) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{h, t}:
      Equal.cong(Nat, Nat, n => 1n+n, len(List.append(&2, Nat, t, [i])), 1n+len(t), len_snoc(t, i))

def listed_snoc(+n: Nat, xs: +List<Nat>, i: Nat, ok: Listed(n, xs), lt: I.covers(1n+i, n)) ->
    Listed(n, List.append(&2, Nat, xs, [i])):
  match xs:
    case Nil{}:
      (lt, Unit{})
    case Con{h, t}:
      (x, rest) = ok
      (x, listed_snoc(n, t, i, rest, lt))

def listed_wake(woke: Bool, +n: Nat, xs: +List<Nat>, i: Nat, ok: Listed(n, xs), lt: I.covers(1n+i, n)) ->
    Listed(n, wake(woke, i, xs)):
  match woke:
    case True{}:
      listed_snoc(n, xs, i, ok, lt)
    case False{}:
      ok

# ---- Handing over an item ----

def pending_wake(woke: Bool, +cells: +List<Cell>, +i: Nat, +old: Cell, +c: Cell, +todo: +List<Nat>,
  was: {asleep(old) == woke : Bool}, e: No(asleep(c)),
  at: {look(cells, i) == Some{old} : Maybe<&2, Cell>}) ->
    I.covers(pending(put(cells, i, c), wake(woke, i, todo)), pending(cells, todo)):
  match woke:
    case True{}:
      %Equal.sym(Nat, len(List.append(&2, Nat, todo, [i])), 1n+len(todo), len_snoc(todo, i)) :
        I.covers(Nat.add(naps(put(cells, i, c)), _), pending(cells, todo))
      %Equal.sym(Nat, Nat.add(naps(put(cells, i, c)), 1n+len(todo)),
        1n+Nat.add(naps(put(cells, i, c)), len(todo)), A.add_succ(naps(put(cells, i, c)), len(todo))) :
        I.covers(_, pending(cells, todo))
      I.combine(1n+naps(put(cells, i, c)), naps(cells), len(todo), len(todo),
        naps_wake(cells, i, old, c, was, e, at), Rep.le_refl(len(todo)))
    case False{}:
      I.combine(naps(put(cells, i, c)), naps(cells), len(todo), len(todo),
        naps_awake(cells, i, c, e), Rep.le_refl(len(todo)))

def len_wake(woke: Bool, +i: Nat, +todo: +List<Nat>) -> I.covers(len(wake(woke, i, todo)), 1n+len(todo)):
  match woke:
    case True{}:
      %Equal.sym(Nat, len(List.append(&2, Nat, todo, [i])), 1n+len(todo), len_snoc(todo, i)) :
        I.covers(_, 1n+len(todo))
      Rep.le_refl(len(todo))
    case False{}:
      I.grow(len(todo), len(todo), Rep.le_refl(len(todo)))

def triple_mono(+a: Nat, +b: Nat, +x: I.covers(a, b)) -> I.covers(triple(a), triple(b)):
  I.combine(a, b, Nat.add(a, a), Nat.add(b, b), x, I.combine(a, b, a, b, x, x))

def room_mono(+k: Nat, +d: Nat, +a: Nat, +b: Nat, +n: Nat, x: I.covers(a, b),
  room: I.covers(Nat.add(k, Nat.add(d, b)), n)) -> I.covers(Nat.add(k, Nat.add(d, a)), n):
  Rep.le_trans(Nat.add(k, Nat.add(d, a)), Nat.add(k, Nat.add(d, b)), n,
    I.combine(k, k, Nat.add(d, a), Nat.add(d, b), Rep.le_refl(k),
      I.combine(d, d, a, b, Rep.le_refl(d), x)), room)

# l entries and a pending grow to at most j + l and b.
def fuel_mono(+j: Nat, +l2: Nat, +l: Nat, +a: Nat, +b: Nat, +m: Nat, x: I.covers(l2, Nat.add(j, l)),
  y: I.covers(a, b), fuel: I.covers(Nat.add(l, triple(b)), m)) ->
    I.covers(Nat.add(l2, triple(a)), Nat.add(j, m)):
  Rep.le_trans(Nat.add(l2, triple(a)), Nat.add(Nat.add(j, l), triple(b)), Nat.add(j, m),
    I.combine(l2, Nat.add(j, l), triple(a), triple(b), x, triple_mono(a, b, y)),
    (%Equal.sym(Nat, Nat.add(Nat.add(j, l), triple(b)), Nat.add(j, Nat.add(l, triple(b))),
      A.add_assoc(j, l, triple(b))) : I.covers(_, Nat.add(j, m));
     I.combine(j, j, Nat.add(l, triple(b)), m, Rep.le_refl(j), fuel)))

def cells_of(w: Work) -> +List<Cell>:
  match w:
    case Work{cells, done, todo, sold, wrong, lost}:
      cells

def stored_work(+woke: Bool, +old: Cell, +c: Cell, was: {asleep(old) == woke : Bool}, +i: Nat, +n: Nat,
  +k: Nat, +m: Nat, +cells: +List<Cell>, +done: +List<Nat>, +todo: +List<Nat>, sold: Nat, wrong: Bool,
  lost: Bool, new: Both(Fine(c), No(asleep(c))), +at: {look(cells, i) == Some{old} : Maybe<&2, Cell>},
  ok: Held(n, k, m, Work{cells, done, todo, sold, wrong, lost})) ->
    Held(n, k, 1n+m, Work{put(cells, i, c), done, wake(woke, i, todo), sold, wrong, lost}):
  (fine, +awake) = new
  (+good, r1) = ok
  (ld, r2) = r1
  (lt, r3) = r2
  (room, r4) = r3
  (fuel, kept) = r4
  +less = {pending_wake(woke, cells, i, old, c, todo, was, awake, at) :
    I.covers(pending(put(cells, i, c), wake(woke, i, todo)), pending(cells, todo))}
  (good_put(n, cells, i, c, good, fine), (ld,
    (listed_wake(woke, n, todo, i, lt, look_below(n, cells, i, old, good, at)),
      (room_mono(k, len(done), pending(put(cells, i, c), wake(woke, i, todo)),
          pending(cells, todo), n, less, room),
        (fuel_mono(1n, len(wake(woke, i, todo)), len(todo),
            pending(put(cells, i, c), wake(woke, i, todo)), pending(cells, todo), m,
            len_wake(woke, i, todo), less, fuel), kept)))))

def stored_ok(got: Maybe<&2, Cell>, new: MaybeNew(got), +woke: Bool, +old: Cell,
  was: {asleep(old) == woke : Bool}, +i: Nat, +n: Nat, +k: Nat, +m: Nat, w: Work,
  at: {look(cells_of(w), i) == Some{old} : Maybe<&2, Cell>}, ok: Held(n, k, m, w)) ->
    MaybeHeld(n, k, 1n+m, stored(got, woke, i, w)):
  match got:
    case None{}:
      Unit{}
    case Some{+c}:
      match w:
        case Work{+cells, +done, +todo, sold, wrong, lost}:
          stored_work(woke, old, c, was, i, n, k, m, cells, done, todo, sold, wrong, lost, new, at, ok)

def hand_ok(target: Maybe<&2, Cell>, +i: Nat, +side: Bool, +item: Item, +n: Nat, +k: Nat, +m: Nat,
  w: Work, at: {look(cells_of(w), i) == target : Maybe<&2, Cell>}, fine: MaybeFine(target),
  ok: Held(n, k, m, w)) -> MaybeHeld(n, k, 1n+m, hand(target, i, side, item, w)):
  match target:
    case None{}:
      Unit{}
    case Some{+c}:
      stored_ok(receive(c, side, item), receive_ok(c, side, item, fine), asleep(c), c, {==}, i, n, k, m,
        w, at, ok)

# One more unit of fuel is always fine.
def more(+n: Nat, +k: Nat, +m: Nat, w: Work, ok: Held(n, k, m, w)) -> Held(n, k, 1n+m, w):
  match w:
    case Work{+cells, done, +todo, sold, wrong, lost}:
      (good, r1) = ok
      (ld, r2) = r1
      (lt, r3) = r2
      (room, r4) = r3
      (fuel, kept) = r4
      (good, (ld, (lt, (room, (I.grow(Nat.add(len(todo), triple(pending(cells, todo))), m, fuel), kept)))))

def ship_ok(item: Item, w: Work, -n: Nat, -k: Nat, -m: Nat, ok: Held(n, k, m, w)) ->
    Held(n, k, m, ship(item, w)):
  match item w:
    case Silicon{} Work{cells, done, todo, sold, wrong, lost}:
      ok
    case Coal{} Work{cells, done, todo, sold, wrong, lost}:
      ok
    case Sand{} Work{cells, done, todo, sold, wrong, lost}:
      ok

def offer_ok(exit: Exit, +item: Item, +n: Nat, +k: Nat, +m: Nat, w: Work, ok: Held(n, k, m, w)) ->
    MaybeHeld(n, k, 1n+m, offer(exit, item, w)):
  match exit:
    case Wall{}:
      Unit{}
    case Sink{}:
      +v = w
      more(n, k, m, ship(item, v), ship_ok(item, v, n, k, m, ok))
    case Into{+i, +side}:
      match w:
        case Work{+cells, +done, +todo, +sold, +wrong, +lost}:
          (+good, rest) = ok
          hand_ok(look(cells, i), i, side, item, n, k, m, Work{cells, done, todo, sold, wrong, lost},
            {==}, good_look(n, cells, i, good), (good, rest))

def exits_ok(end: Bool, +exit: Exit, +item: Item, +n: Nat, +k: Nat, +m: Nat, +w: Work,
  ok: Held(n, k, m, w)) -> MaybeHeld(n, k, 1n+m, exits(end, exit, item, w)):
  match end:
    case True{}:
      offer_ok(exit, item, n, k, m, w, ok)
    case False{}:
      Unit{}

# ---- Belts and smelters ----

# An updated cell that is awake.
def Went(n: Nat, k: Nat, m: Nat, r: Moved) -> Data:
  match r:
    case Moved{+c, w}:
      Both(Fine(c), Both(No(asleep(c)), Held(n, k, m, w)))

def one_ok(left: Maybe<&2, Work>, a: Item, -p: U32, +n: Nat, +k: Nat, +m: Nat, +w: Work,
  +x: AtMost(p), sent: MaybeHeld(n, k, 1n+m, left), ok: Held(n, k, m, w)) ->
    Went(n, k, 1n+m, one.go(left, a, p, w)):
  match left:
    case Some{v}:
      ((Unit{}, ({==}, Unit{})), ({==}, sent))
    case None{}:
      ((x, (x, Unit{})), ({==}, more(n, k, m, w, ok)))

def move1_ok(+a: Item, +p: U32, +exit: Exit, +n: Nat, +k: Nat, +m: Nat, +w: Work, x: AtMost(p),
  +ok: Held(n, k, m, w)) -> Went(n, k, 1n+m, move1(a, p, exit, w)):
  one_ok(leave(p, exit, a, w), a, p, n, k, m, w, x,
    exits_ok(U32.is_le(one(), p), exit, a, n, k, m, w, ok), ok)

def two_ok(left: Maybe<&2, Work>, a: Item, +p: U32, +b: Item, +q: U32, +speed: U32, +limit: U32,
  +exit: Exit, +n: Nat, +k: Nat, +m: Nat, +w: Work, +x: AtMost(p), sent: MaybeHeld(n, k, 1n+m, left),
  ok: Held(n, k, m, w)) -> Went(n, k, 2n+m, two.go(left, a, p, b, q, speed, limit, exit, w)):
  match left:
    case Some{+v}:
      move1_ok(b, lead(q, speed, limit), exit, n, k, 1n+m, v, lead_ok(q, speed, limit), sent)
    case None{}:
      +y = {follow_ok(q, p, speed, limit) : AtMost(follow(q, p, speed, limit))}
      (((x, y), (lower_ok(p, follow(q, p, speed, limit), x, y), Unit{})),
        ({==}, more(n, k, 1n+m, w, more(n, k, m, w, ok))))

def move2_ok(+a: Item, +p: U32, +b: Item, +q: U32, +speed: U32, +limit: U32, +exit: Exit, +n: Nat,
  +k: Nat, +m: Nat, +w: Work, x: AtMost(p), +ok: Held(n, k, m, w)) ->
    Went(n, k, 2n+m, move2(a, p, b, q, speed, limit, exit, w)):
  two_ok(leave(p, exit, a, w), a, p, b, q, speed, limit, exit, n, k, m, w, x,
    exits_ok(U32.is_le(one(), p), exit, a, n, k, m, w, ok), ok)

def three_ok(left: Maybe<&2, Work>, a: Item, +p: U32, +b: Item, +q: U32, +c: Item, +r: U32,
  +speed: U32, +limit: U32, +exit: Exit, +n: Nat, +k: Nat, +m: Nat, +w: Work, +x: AtMost(p),
  sent: MaybeHeld(n, k, 1n+m, left), ok: Held(n, k, m, w)) ->
    Went(n, k, 3n+m, three.go(left, a, p, b, q, c, r, speed, limit, exit, w)):
  match left:
    case Some{+v}:
      move2_ok(b, lead(q, speed, limit), c, r, speed, limit, exit, n, k, 1n+m, v,
        lead_ok(q, speed, limit), sent)
    case None{}:
      +q1 = {follow(q, p, speed, limit) : U32}
      +y = {follow_ok(q, p, speed, limit) : AtMost(follow(q, p, speed, limit))}
      +z = {follow_ok(r, q1, speed, limit) : AtMost(follow(r, q1, speed, limit))}
      (((x, (y, z)), (lower_ok(lower(p, q1), follow(r, q1, speed, limit), lower_ok(p, q1, x, y), z), Unit{})),
        ({==}, more(n, k, 2n+m, w, more(n, k, 1n+m, w, more(n, k, m, w, ok)))))

def move3_ok(+a: Item, +p: U32, +b: Item, +q: U32, +c: Item, +r: U32, +speed: U32, +limit: U32,
  +exit: Exit, +n: Nat, +k: Nat, +m: Nat, +w: Work, x: AtMost(p), +ok: Held(n, k, m, w)) ->
    Went(n, k, 3n+m, move3(a, p, b, q, c, r, speed, limit, exit, w)):
  three_ok(leave(p, exit, a, w), a, p, b, q, c, r, speed, limit, exit, n, k, m, w, x,
    exits_ok(U32.is_le(one(), p), exit, a, n, k, m, w, ok), ok)

# Falling asleep needs three units of fuel, which such an update has not used.
def lend(gone: Bool, m: Nat) -> Nat:
  match gone:
    case True{}:
      m
    case False{}:
      3n+m

def Updated(n: Nat, k: Nat, m: Nat, r: Moved) -> Data:
  match r:
    case Moved{+c, w}:
      Both(Fine(c), Held(n, k, lend(asleep(c), m), w))

def went(+n: Nat, +k: Nat, +m: Nat, r: Moved, ok: Went(n, k, 3n+m, r)) -> Updated(n, k, m, r):
  match r:
    case Moved{+c, w}:
      (fine, rest) = ok
      (awake, held) = rest
      (fine, (%Equal.sym(Bool, asleep(c), False{}, awake) : Held(n, k, lend(_, m), w); held))

def lent(gone: Bool, +n: Nat, +k: Nat, +m: Nat, +w: Work, ok: Held(n, k, m, w)) ->
    Held(n, k, lend(gone, m), w):
  match gone:
    case True{}:
      ok
    case False{}:
      more(n, k, 2n+m, w, more(n, k, 1n+m, w, more(n, k, m, w, ok)))

def more_went(+n: Nat, +k: Nat, +m: Nat, r: Moved, ok: Went(n, k, m, r)) -> Went(n, k, 1n+m, r):
  match r:
    case Moved{c, w}:
      (fine, rest) = ok
      (awake, held) = rest
      (fine, (awake, more(n, k, m, w, held)))

def doze_ok(tired: Bool, +nap: Nat, e: {Nat.is_lt(nap, 60n) == tired : Bool}, ok: I.covers(nap, 60n)) ->
    I.covers(doze(tired, nap), 60n):
  match tired:
    case True{}:
      A.covers_of_le(1n+nap, 60n, A.succ_le_of_lt(nap, 60n, e))
    case False{}:
      ok

def still_ok(+c: Cell, +n: Nat, +k: Nat, +m: Nat, +w: Work, fine: Fine(c), ok: Held(n, k, m, w)) ->
    Updated(n, k, m, Moved{c, w}):
  (fine, lent(asleep(c), n, k, m, w, ok))

def roll_ok(load: Load, +nap: Nat, +speed: U32, +exit: Exit, +limit: U32, +n: Nat, +k: Nat, +m: Nat,
  +w: Work, rest: I.covers(nap, 60n), ok: Held(n, k, m, w)) ->
    Updated(n, k, m, roll(load, nap, speed, exit, limit, w)):
  match load:
    case Empty{}:
      still_ok(Belt{Empty{}, one(), doze(Nat.is_lt(nap, 60n), nap)}, n, k, m, w,
        (Unit{}, ({==}, doze_ok(Nat.is_lt(nap, 60n), nap, {==}, rest))), ok)
    case One{+a, +p}:
      went(n, k, m, move1(a, lead(p, speed, limit), exit, w),
        more_went(n, k, 2n+m, move1(a, lead(p, speed, limit), exit, w),
          more_went(n, k, 1n+m, move1(a, lead(p, speed, limit), exit, w),
            move1_ok(a, lead(p, speed, limit), exit, n, k, m, w, lead_ok(p, speed, limit), ok))))
    case Two{+a, +p, +b, +q}:
      went(n, k, m, move2(a, lead(p, speed, limit), b, q, speed, limit, exit, w),
        more_went(n, k, 2n+m, move2(a, lead(p, speed, limit), b, q, speed, limit, exit, w),
          move2_ok(a, lead(p, speed, limit), b, q, speed, limit, exit, n, k, m, w,
            lead_ok(p, speed, limit), ok)))
    case Three{+a, +p, +b, +q, +c, +r}:
      went(n, k, m, move3(a, lead(p, speed, limit), b, q, c, r, speed, limit, exit, w),
        move3_ok(a, lead(p, speed, limit), b, q, c, r, speed, limit, exit, n, k, m, w,
          lead_ok(p, speed, limit), ok))

def MaybeSent(n: Nat, k: Nat, m: Nat, o: Maybe<&2, Sent>) -> Data:
  match o:
    case None{}:
      Unit
    case Some{Sent{t, w}}:
      Both(I.covers(t, 7n), Held(n, k, m, w))

def advance_ok(room: Bool, +k: Nat, e: {Nat.is_lt(k, 7n) == room : Bool}) -> I.covers(advance(room, k), 7n):
  match room:
    case True{}:
      A.covers_of_le(1n+k, 7n, A.succ_le_of_lt(k, 7n, e))
    case False{}:
      Unit{}

def try_ok(sent: Maybe<&2, Work>, +j: Nat, -n: Nat, -k: Nat, -m: Nat, rest: Unit -> Maybe<&2, Sent>,
  ok: MaybeHeld(n, k, m, sent), next: @u:Unit -> MaybeSent(n, k, m, rest(u))) ->
    MaybeSent(n, k, m, try(sent, j, rest)):
  match sent:
    case Some{v}:
      (advance_ok(Nat.is_lt(j, 7n), j, {==}), ok)
    case None{}:
      next(Unit{})

def due_ok(now: Bool, +exit: Exit, +n: Nat, +k: Nat, +m: Nat, +w: Work, ok: Held(n, k, m, w)) ->
    MaybeHeld(n, k, 1n+m, due(now, exit, w)):
  match now:
    case True{}:
      offer_ok(exit, Silicon{}, n, k, m, w, ok)
    case False{}:
      Unit{}

def seek_ok(outs: +List<Exit>, +j: Nat, +turn: Nat, +late: Bool, +n: Nat, +k: Nat, +m: Nat, +w: Work,
  +ok: Held(n, k, m, w)) -> MaybeSent(n, k, 1n+m, seek(outs, j, turn, late, w)):
  match outs:
    case Nil{}:
      Unit{}
    case Con{+e, +rest}:
      try_ok(due(Bool.not(Bool.xor(Nat.is_le(turn, j), late)), e, w), j, n, k, 1n+m,
        u => seek(rest, 1n+j, turn, late, w),
        due_ok(Bool.not(Bool.xor(Nat.is_le(turn, j), late)), e, n, k, m, w, ok),
        u => seek_ok(rest, 1n+j, turn, late, n, k, m, w, ok))

def or_early_ok(found: Maybe<&2, Sent>, +outs: +List<Exit>, +turn: Nat, +n: Nat, +k: Nat, +m: Nat,
  +w: Work, sent: MaybeSent(n, k, 1n+m, found), ok: Held(n, k, m, w)) ->
    MaybeSent(n, k, 1n+m, or_early(found, outs, turn, w)):
  match found:
    case Some{f}:
      sent
    case None{}:
      seek_ok(outs, 0n, turn, False{}, n, k, m, w, ok)

def unload_ok(+outs: +List<Exit>, +turn: Nat, +n: Nat, +k: Nat, +m: Nat, +w: Work,
  +ok: Held(n, k, m, w)) -> MaybeSent(n, k, 1n+m, unload(outs, turn, w)):
  or_early_ok(seek(outs, 0n, turn, True{}, w), outs, turn, n, k, m, w,
    seek_ok(outs, 0n, turn, True{}, n, k, m, w, ok), ok)

# made is one less than the smelter's stock before or after.
def crafted_ok(out: Maybe<&2, Sent>, -coal: Nat, -sand: Nat, +made: Nat, -progress: U32, -turn: Nat,
  +n: Nat, +k: Nat, +m: Nat, +w: Work, sent: MaybeSent(n, k, 1n+m, out),
  fine: Fine(Smelt{coal, sand, 1n+made, progress, turn}), ok: Held(n, k, m, w)) ->
    Went(n, k, 1n+m, crafted(out, coal, sand, made, progress, turn, w)):
  match out:
    case Some{Sent{t, v}}:
      (t7, held) = sent
      (c, r1) = fine
      (s, r2) = r1
      (d, r3) = r2
      (p, old) = r3
      ((c, (s, (I.grow(made, 9n, d), (p, t7)))), ({==}, held))
    case None{}:
      (fine, ({==}, more(n, k, m, w, ok)))

def dumped_ok(out: Maybe<&2, Sent>, -coal: Nat, -sand: Nat, +made: Nat, -progress: U32, -turn: Nat,
  +n: Nat, +k: Nat, +m: Nat, +w: Work, sent: MaybeSent(n, k, 1n+m, out),
  fine: Fine(Smelt{coal, sand, 1n+made, progress, turn}), ok: Held(n, k, m, w)) ->
    Went(n, k, 1n+m, dumped(out, coal, sand, made, progress, turn, w)):
  match out:
    case Some{Sent{t, v}}:
      (t7, held) = sent
      (c, r1) = fine
      (s, r2) = r1
      (d, r3) = r2
      (p, old) = r3
      ((c, (s, (I.grow(made, 9n, d), (p, t7)))), ({==}, held))
    case None{}:
      (fine, ({==}, more(n, k, m, w, ok)))

def heat_ok(unfinished: Bool, +coal: Nat, +sand: Nat, +made: Nat, +progress: U32, +full: U32,
  +turn: Nat, +outs: +List<Exit>, +n: Nat, +k: Nat, +m: Nat, +w: Work, c: I.covers(1n+coal, 10n),
  s: I.covers(2n+sand, 10n), d: I.covers(1n+made, 10n), t: I.covers(turn, 7n), +ok: Held(n, k, m, w)) ->
    Went(n, k, 1n+m, heat(unfinished, coal, sand, made, progress, full, turn, outs, w)):
  match unfinished:
    case True{}:
      ((c, (s, (I.grow(made, 9n, d), (within_ok(progress), t)))), ({==}, more(n, k, m, w, ok)))
    case False{}:
      crafted_ok(unload(outs, turn, w), coal, sand, made, within((progress - full : U32)), turn,
        n, k, m, w, unload_ok(outs, turn, n, k, m, w, ok),
        (I.grow(coal, 9n, c), (I.grow(sand, 9n, I.grow(sand, 8n, s)),
          (d, (within_ok((progress - full : U32)), t)))), ok)

def cook_ok(ready: Bool, coal: Nat, sand: Nat, +made: Nat, +progress: U32, +turn: Nat, +gain: U32,
  +full: U32, +outs: +List<Exit>, +n: Nat, +k: Nat, +m: Nat, +w: Work, e: Yes(ready) -> I.covers(1n+made, 10n),
  fine: Fine(Smelt{coal, sand, made, progress, turn}), ok: Held(n, k, m, w)) ->
    Went(n, k, 1n+m, cook(ready, coal, sand, made, progress, turn, gain, full, outs, w)):
  match ready coal sand:
    case True{} 1n++c 2n++s:
      (x, r1) = fine
      (y, r2) = r1
      (z, r3) = r2
      (p, t) = r3
      heat_ok(U32.is_lt(rounded((progress + gain : U32)), full), c, s, made,
        rounded((progress + gain : U32)), full, turn, outs, n, k, m, w, x, y, e({==}), t, ok)
    case True{} 0n s:
      (fine, ({==}, more(n, k, m, w, ok)))
    case True{} 1n+c 0n:
      (fine, ({==}, more(n, k, m, w, ok)))
    case True{} 1n+c 1n:
      (fine, ({==}, more(n, k, m, w, ok)))
    case False{} c s:
      (fine, ({==}, more(n, k, m, w, ok)))

def dump_stock(+outs: +List<Exit>, -coal: Nat, -sand: Nat, +made: Nat, -progress: U32, +turn: Nat,
  +n: Nat, +k: Nat, +m: Nat, +w: Work, fine: Fine(Smelt{coal, sand, 1n+made, progress, turn}),
  +held: Held(n, k, m, w)) -> Went(n, k, 1n+m, dumped(unload(outs, turn, w), coal, sand, made, progress, turn, w)):
  dumped_ok(unload(outs, turn, w), coal, sand, made, progress, turn, n, k, m, w,
    unload_ok(outs, turn, n, k, m, w, held), fine, held)

def dump_ok(fire: Bool, +outs: +List<Exit>, +n: Nat, +k: Nat, +m: Nat, r: Moved, ok: Went(n, k, m, r)) ->
    Went(n, k, 1n+m, dump(fire, outs, r)):
  match fire:
    case False{}:
      more_went(n, k, m, r, ok)
    case True{}:
      match r:
        case Moved{Smelt{coal, sand, 1n++made, progress, +turn}, +w}:
          (fine, rest) = ok
          (awake, held) = rest
          dump_stock(outs, coal, sand, made, progress, turn, n, k, m, w, fine, held)
        case Moved{Smelt{+coal, +sand, 0n, +progress, +turn}, +w}:
          more_went(n, k, m, Moved{Smelt{coal, sand, 0n, progress, turn}, w}, ok)
        case Moved{Belt{+load, +low, +nap}, +w}:
          more_went(n, k, m, Moved{Belt{load, low, nap}, w}, ok)
        case Moved{Still{}, +w}:
          more_went(n, k, m, Moved{Still{}, w}, ok)

# ---- One entry of the update order ----

def has_room(+made: Nat, +on: Bool, e: Yes(on && Nat.is_lt(made, 10n))) -> I.covers(1n+made, 10n):
  below_ten(made, right(on, Nat.is_lt(made, 10n), e))

def smelt_ok(+on: Bool, +gain: U32, +full: U32, +outs: +List<Exit>, +fire: Bool, +coal: Nat, +sand: Nat,
  +made: Nat, +progress: U32, +turn: Nat, +n: Nat, +k: Nat, +m: Nat, +w: Work,
  fine: Fine(Smelt{coal, sand, made, progress, turn}), ok: Held(n, k, m, w)) ->
    Updated(n, k, m, dump(fire, outs, cook(on && Nat.is_lt(made, 10n), coal, sand, made, progress,
      turn, gain, full, outs, w))):
  +r = {cook(on && Nat.is_lt(made, 10n), coal, sand, made, progress, turn, gain, full, outs, w) : Moved}
  went(n, k, m, dump(fire, outs, r), more_went(n, k, 2n+m, dump(fire, outs, r),
    dump_ok(fire, outs, n, k, 1n+m, r,
      cook_ok(on && Nat.is_lt(made, 10n), coal, sand, made, progress, turn, gain, full, outs, n, k, m, w,
        e => has_room(made, on, e), fine, ok))))

def update_ok(part: Maybe<&2, Part>, c: Cell, +fire: Bool, +n: Nat, +k: Nat, +m: Nat, w: Work,
  fine: Fine(c), ok: Held(n, k, m, w)) -> Updated(n, k, m, update(part, c, fire, w)):
  match part:
    case None{}:
      still_ok(c, n, k, m, w, fine, ok)
    case Some{Fixed{}}:
      still_ok(c, n, k, m, w, fine, ok)
    case Some{Track{+speed, +exit, +aligned}}:
      match c:
        case Belt{load, +low, +nap}:
          match w:
            case Work{+cells, +done, +todo, +sold, +wrong, +lost}:
              (p, rest) = fine
              (l, z) = rest
              roll_ok(load, nap, speed, exit, limit(aligned, exit, cells), n, k, m,
                Work{cells, done, todo, sold, wrong, lost}, z, ok)
        case Smelt{coal, sand, made, progress, turn}:
          still_ok(Smelt{coal, sand, made, progress, turn}, n, k, m, w, fine, ok)
        case Still{}:
          still_ok(Still{}, n, k, m, w, fine, ok)
    case Some{Oven{+on, +gain, +full, +outs}}:
      match c:
        case Smelt{+coal, +sand, +made, +progress, +turn}:
          smelt_ok(on, gain, full, outs, fire, coal, sand, made, progress, turn, n, k, m, w, fine, ok)
        case Belt{load, low, nap}:
          still_ok(Belt{load, low, nap}, n, k, m, w, fine, ok)
        case Still{}:
          still_ok(Still{}, n, k, m, w, fine, ok)

def rev_listed(xs: +List<Nat>, +n: Nat, acc: +List<Nat>, a: Listed(n, xs), b: Listed(n, acc)) ->
    Listed(n, List.reverse.go(&2, Nat, xs, acc)):
  match xs:
    case Nil{}:
      b
    case Con{h, t}:
      (x, rest) = a
      rev_listed(t, n, h <> acc, rest, (x, b))

def rev_len(xs: +List<Nat>, +acc: +List<Nat>) ->
    {len(List.reverse.go(&2, Nat, xs, acc)) == Nat.add(len(xs), len(acc)) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{h, +t}:
      Equal.trans(Nat, len(List.reverse.go(&2, Nat, t, h <> acc)), Nat.add(len(t), 1n+len(acc)),
        1n+Nat.add(len(t), len(acc)), rev_len(t, h <> acc), A.add_succ(len(t), len(acc)))

def swap_listed(t: +List<Nat>, h: Nat, acc: +List<Nat>, +n: Nat, a: Listed(n, t), b: I.covers(1n+h, n),
  c: Listed(n, acc)) -> Listed(n, swap.go(t, h, acc)):
  match t:
    case Nil{}:
      (b, rev_listed(acc, n, Nil{}, c, Unit{}))
    case Con{x, r}:
      (y, rest) = a
      swap_listed(r, x, h <> acc, n, rest, y, (b, c))

def swapped_listed(todo: +List<Nat>, +n: Nat, a: Listed(n, todo)) -> Listed(n, swap(todo)):
  match todo:
    case Nil{}:
      Unit{}
    case Con{h, t}:
      (x, rest) = a
      swap_listed(t, h, Nil{}, n, rest, x, Unit{})

def swap_len(t: +List<Nat>, h: Nat, +acc: +List<Nat>) ->
    {len(swap.go(t, h, acc)) == 1n+Nat.add(len(t), len(acc)) : Nat}:
  match t:
    case Nil{}:
      Equal.cong(Nat, Nat, n => 1n+n, len(List.reverse(&2, Nat, acc)), len(acc),
        Equal.trans(Nat, len(List.reverse(&2, Nat, acc)), Nat.add(len(acc), 0n), len(acc),
          rev_len(acc, Nil{}), A.add_zero(len(acc))))
    case Con{x, +r}:
      Equal.trans(Nat, len(swap.go(r, x, h <> acc)), 1n+Nat.add(len(r), 1n+len(acc)),
        2n+Nat.add(len(r), len(acc)), swap_len(r, x, h <> acc),
        Equal.cong(Nat, Nat, n => 1n+n, Nat.add(len(r), 1n+len(acc)), 1n+Nat.add(len(r), len(acc)),
          A.add_succ(len(r), len(acc))))

def swapped_len(todo: +List<Nat>) -> {len(swap(todo)) == len(todo) : Nat}:
  match todo:
    case Nil{}:
      {==}
    case Con{h, +t}:
      Equal.trans(Nat, len(swap.go(t, h, Nil{})), 1n+Nat.add(len(t), 0n), 1n+len(t),
        swap_len(t, h, Nil{}), Equal.cong(Nat, Nat, n => 1n+n, Nat.add(len(t), 0n), len(t), A.add_zero(len(t))))

# Falling asleep: the entry leaves the order and joins the sleepers.
def slept_room(+d: Nat, +a: Nat, +b: Nat, +n: Nat, x: I.covers(a, 1n+b),
  room: I.covers(1n+Nat.add(d, b), n)) -> I.covers(Nat.add(d, a), n):
  Rep.le_trans(Nat.add(d, a), 1n+Nat.add(d, b), n,
    (%A.add_succ(d, b) : I.covers(Nat.add(d, a), _);
     I.combine(d, d, a, 1n+b, Rep.le_refl(d), x)), room)

# triple(1 + b) = 3 + triple(b)
def triple_succ(+b: Nat) -> {triple(1n+b) == 3n+triple(b) : Nat}:
  %Equal.sym(Nat, Nat.add(b, 1n+b), 1n+Nat.add(b, b), A.add_succ(b, b)) :
    {1n+Nat.add(b, 1n+_) == 3n+triple(b) : Nat}
  %Equal.sym(Nat, Nat.add(b, 2n+Nat.add(b, b)), 1n+Nat.add(b, 1n+Nat.add(b, b)),
    A.add_succ(b, 1n+Nat.add(b, b))) : {1n+_ == 3n+triple(b) : Nat}
  %Equal.sym(Nat, Nat.add(b, 1n+Nat.add(b, b)), 1n+Nat.add(b, Nat.add(b, b)),
    A.add_succ(b, Nat.add(b, b))) : {2n+_ == 3n+triple(b) : Nat}
  {==}

def slept_fuel(+l: Nat, +a: Nat, +b: Nat, +m: Nat, x: I.covers(a, 1n+b),
  fuel: I.covers(Nat.add(l, triple(b)), m)) -> I.covers(Nat.add(l, triple(a)), 3n+m):
  Rep.le_trans(Nat.add(l, triple(a)), Nat.add(l, triple(1n+b)), 3n+m,
    I.combine(l, l, triple(a), triple(1n+b), Rep.le_refl(l), triple_mono(a, 1n+b, x)),
    (%Equal.sym(Nat, triple(1n+b), 3n+triple(b), triple_succ(b)) : I.covers(Nat.add(l, _), 3n+m);
     %A.add_left_comm(3n, l, triple(b)) : I.covers(_, 3n+m);
     fuel))

def requeue_ok(gone: Bool, +c: Cell, +i: Nat, +n: Nat, +m: Nat, w: Work, e: {asleep(c) == gone : Bool},
  fine: Fine(c), lt: I.covers(1n+i, n), ok: Held(n, 1n, lend(gone, m), w)) ->
    Held(n, 0n, 3n+m, requeue(gone, c, i, w)):
  match gone:
    case True{}:
      match w:
        case Work{+cells, +done, +todo, sold, wrong, lost}:
          (good, r1) = ok
          (ld, r2) = r1
          (l2, r3) = r2
          (room, r4) = r3
          (fuel, kept) = r4
          +less = {(%swapped_len(todo) : I.covers(Nat.add(naps(put(cells, i, c)), len(swap(todo))), 1n+Nat.add(naps(cells), _));
              I.combine(naps(put(cells, i, c)), 1n+naps(cells), len(swap(todo)), len(swap(todo)),
                (%e : I.covers(naps(put(cells, i, c)), Nat.add(ones(_), naps(cells))); naps_put(cells, i, c)),
                Rep.le_refl(len(swap(todo))))) :
            I.covers(pending(put(cells, i, c), swap(todo)), 1n+pending(cells, todo))}
          (good_put(n, cells, i, c, good, fine), (ld, (swapped_listed(todo, n, l2),
            (slept_room(len(done), pending(put(cells, i, c), swap(todo)), pending(cells, todo), n, less, room),
              ((%Equal.sym(Nat, len(swap(todo)), len(todo), swapped_len(todo)) :
                  I.covers(Nat.add(_, triple(pending(put(cells, i, c), swap(todo)))), 3n+m);
                slept_fuel(len(todo), pending(put(cells, i, c), swap(todo)), pending(cells, todo), m, less, fuel)),
               kept)))))
    case False{}:
      match w:
        case Work{+cells, +done, +todo, sold, wrong, lost}:
          (good, r1) = ok
          (ld, r2) = r1
          (l2, r3) = r2
          (room, r4) = r3
          (fuel, kept) = r4
          +less = {I.combine(naps(put(cells, i, c)), naps(cells), len(todo), len(todo),
              naps_awake(cells, i, c, e), Rep.le_refl(len(todo))) :
            I.covers(pending(put(cells, i, c), todo), pending(cells, todo))}
          (good_put(n, cells, i, c, good, fine), ((lt, ld), (l2,
            (room_mono(1n, len(done), pending(put(cells, i, c), todo), pending(cells, todo), n, less, room),
              (fuel_mono(0n, len(todo), len(todo), pending(put(cells, i, c), todo), pending(cells, todo), 3n+m,
                Rep.le_refl(len(todo)), less, fuel), kept)))))

def settle_ok(+i: Nat, r: Moved, +n: Nat, +m: Nat, lt: I.covers(1n+i, n), ok: Updated(n, 1n, m, r)) ->
    Held(n, 0n, 3n+m, settle(i, r)):
  match r:
    case Moved{+c, w}:
      (fine, held) = ok
      requeue_ok(asleep(c), c, i, n, m, w, {==}, fine, lt, held)

def visit_ok(cell: Maybe<&2, Cell>, +part: Maybe<&2, Part>, +i: Nat, +fire: Bool, +n: Nat, +m: Nat,
  +w: Work, -at: {look(cells_of(w), i) == cell : Maybe<&2, Cell>},
  gone: {look(cells_of(w), i) == cell : Maybe<&2, Cell>}, fine: MaybeFine(cell), +lt: I.covers(1n+i, n),
  no: {look(cells_of(w), i) == None{} : Maybe<&2, Cell>} -> Empty, ok: Held(n, 1n, m, w)) ->
    Held(n, 0n, 3n+m, visit(cell, part, i, fire, w)):
  match cell:
    case None{}:
      Empty.absurd(Held(n, 0n, 3n+m, visit(None{}, part, i, fire, w)), no(gone))
    case Some{+c}:
      settle_ok(i, update(part, c, fire, w), n, m, lt, update_ok(part, c, fire, n, 1n, m, w, fine, ok))

# ---- A whole tick ----

def widen(-n: Nat, -k: Nat, +m: Nat, +m2: Nat, w: Work, le: I.covers(m, m2), ok: Held(n, k, m, w)) ->
    Held(n, k, m2, w):
  match w:
    case Work{+cells, done, +todo, sold, wrong, lost}:
      (good, r1) = ok
      (ld, r2) = r1
      (lt, r3) = r2
      (room, r4) = r3
      (fuel, kept) = r4
      (good, (ld, (lt, (room, (Rep.le_trans(Nat.add(len(todo), triple(pending(cells, todo))), m, m2,
        fuel, le), kept)))))

# Four updates per part are always enough.
def tank(n: Nat) -> Nat:
  Nat.mul(4n, n)

def tank_ok(+n: Nat, +l: Nat, +p: Nat, x: I.covers(l, n), +y: I.covers(p, n)) ->
    I.covers(Nat.add(l, triple(p)), tank(n)):
  %Equal.sym(Nat, Nat.add(n, 0n), n, A.add_zero(n)) :
    I.covers(Nat.add(l, triple(p)), Nat.add(n, Nat.add(n, Nat.add(n, _))))
  I.combine(l, n, triple(p), triple(n), x, triple_mono(p, n, y))

def pending_le(+k: Nat, +d: Nat, +a: Nat, +n: Nat, room: I.covers(Nat.add(k, Nat.add(d, a)), n)) ->
    I.covers(a, n):
  Rep.le_trans(a, Nat.add(k, Nat.add(d, a)), n,
    I.prepend(a, k, Nat.add(d, a), I.prepend(a, d, a, Rep.le_refl(a))), room)

def refuel(+n: Nat, +k: Nat, -m: Nat, w: Work, ok: Held(n, k, m, w)) -> Held(n, k, tank(n), w):
  match w:
    case Work{+cells, +done, +todo, sold, wrong, lost}:
      (good, r1) = ok
      (ld, r2) = r1
      (lt, r3) = r2
      (+room, r4) = r3
      (fuel, kept) = r4
      +le = {pending_le(k, len(done), pending(cells, todo), n, room) : I.covers(pending(cells, todo), n)}
      (good, (ld, (lt, (room, (tank_ok(n, len(todo), pending(cells, todo),
        Rep.le_trans(len(todo), pending(cells, todo), n,
          I.prepend(len(todo), naps(cells), len(todo), Rep.le_refl(len(todo))), le), le), kept)))))

# What is left once entry i leaves the queue.
def pop_fuel(+l: Nat, +a: Nat, +f: Nat, fuel: I.covers(Nat.add(1n+l, triple(1n+a)), 1n+f)) ->
    I.covers(3n+Nat.add(l, triple(a)), f):
  %A.add_left_comm(l, 3n, triple(a)) : I.covers(_, f)
  %triple_succ(a) : I.covers(Nat.add(l, _), f)
  fuel

def pop_room(+d: Nat, +a: Nat, +n: Nat, room: I.covers(Nat.add(d, 1n+a), n)) -> I.covers(1n+Nat.add(d, a), n):
  %A.add_succ(d, a) : I.covers(_, n)
  room

def visited(+parts: +List<Part>, +fire: Bool, +n: Nat, +f: Nat, +cells: +List<Cell>, +done: +List<Nat>, +i: Nat,
  +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool,
  ok: Held(n, 0n, 1n+f, Work{cells, done, i <> rest, sold, wrong, lost})) ->
    Held(n, 0n, f, visit(look(cells, i), List.get(&2, Part, parts, i), i, fire,
      Work{cells, done, rest, sold, wrong, lost})):
  (+good, r1) = ok
  (ld, r2) = r1
  (l2, r3) = r2
  (+lt, lr) = l2
  (room, r4) = r3
  (fuel, kept) = r4
  +succ = {A.add_succ(naps(cells), len(rest)) : {pending(cells, i <> rest) == 1n+pending(cells, rest) : Nat}}
  widen(n, 0n, 3n+Nat.add(len(rest), triple(pending(cells, rest))), f,
    visit(look(cells, i), List.get(&2, Part, parts, i), i, fire, Work{cells, done, rest, sold, wrong, lost}),
    pop_fuel(len(rest), pending(cells, rest), f,
      (%succ : I.covers(Nat.add(1n+len(rest), triple(_)), 1n+f); fuel)),
    visit_ok(look(cells, i), List.get(&2, Part, parts, i), i, fire, n,
      Nat.add(len(rest), triple(pending(cells, rest))), Work{cells, done, rest, sold, wrong, lost},
      {==}, {==}, good_look(n, cells, i, good), lt, e => look_some(n, cells, i, good, lt, e),
      (good, (ld, (lr, (pop_room(len(done), pending(cells, rest), n,
          (%succ : I.covers(Nat.add(len(done), _), n); room)),
        (Rep.le_refl(Nat.add(len(rest), triple(pending(cells, rest)))), kept)))))))

def run_ok(fuel: Nat, +parts: +List<Part>, +fire: Bool, +n: Nat, w: Work, ok: Held(n, 0n, fuel, w)) ->
    Held(n, 0n, tank(n), run(fuel, parts, fire, w)):
  match fuel:
    case 0n:
      match w:
        case Work{cells, done, Nil{}, sold, wrong, lost}:
          refuel(n, 0n, 0n, Work{cells, done, Nil{}, sold, wrong, lost}, ok)
        case Work{cells, done, Con{i, rest}, sold, wrong, lost}:
          (good, r1) = ok
          (ld, r2) = r1
          (lt, r3) = r2
          (room, r4) = r3
          (fuel, kept) = r4
          Empty.absurd(Held(n, 0n, tank(n), Work{cells, done, i <> rest, sold, wrong, True{}}), fuel)
    case 1n++f:
      match w:
        case Work{cells, done, Nil{}, sold, wrong, lost}:
          refuel(n, 0n, 1n+f, Work{cells, done, Nil{}, sold, wrong, lost}, ok)
        case Work{+cells, +done, Con{+i, +rest}, +sold, +wrong, +lost}:
          run_ok(f, parts, fire, n,
            visit(look(cells, i), List.get(&2, Part, parts, i), i, fire, Work{cells, done, rest, sold, wrong, lost}),
            visited(parts, fire, n, f, cells, done, i, rest, sold, wrong, lost, ok))

def lost_of(w: Work) -> Bool:
  match w:
    case Work{cells, done, todo, sold, wrong, lost}:
      lost

def not_lost(-n: Nat, -k: Nat, -m: Nat, w: Work, ok: Held(n, k, m, w)) -> No(lost_of(w)):
  match w:
    case Work{cells, done, todo, sold, wrong, lost}:
      (good, r1) = ok
      (ld, r2) = r1
      (lt, r3) = r2
      (room, r4) = r3
      (fuel, kept) = r4
      kept

# The update loop never runs out of fuel or meets a bad index, so a fault can
# only come from a wrong item at a port or a layout the trial rejects.
law never_lost:
  for +fuel: Nat
  for +parts: +List<Part>
  for +fire: Bool
  for +n: Nat
  for +w: Work
  for ok: Held(n, 0n, fuel, w)
  {lost_of(run(fuel, parts, fire, w)) == False{} : Bool}

def never_lost(fuel, parts, fire, n, w, ok):
  not_lost(n, 0n, tank(n), run(fuel, parts, fire, w), run_ok(fuel, parts, fire, n, w, ok))

def Filled(+n: Nat, f: Fill) -> Data:
  match f:
    case Fill{level, count, w}:
      Held(n, 0n, tank(n), w)

def fed_ok(took: Maybe<&2, Work>, -level: Nat, -unit: Nat, -count: Nat, -w: Work, +n: Nat,
  sent: MaybeHeld(n, 0n, 1n+tank(n), took), ok: Held(n, 0n, tank(n), w)) ->
    Filled(n, fed(took, level, unit, count, w)):
  match took:
    case Some{v}:
      refuel(n, 0n, 1n+tank(n), v, sent)
    case None{}:
      ok

def filled(+port: Nat, +unit: Nat, +item: Item, +level: Nat, +count: Nat, +w: Work, +n: Nat,
  +ok: Held(n, 0n, tank(n), w)) ->
    Filled(n, fed(exits(Nat.is_le(unit, level), Into{port, False{}}, item, w), level, unit, count, w)):
  fed_ok(exits(Nat.is_le(unit, level), Into{port, False{}}, item, w), level, unit, count, w, n,
    exits_ok(Nat.is_le(unit, level), Into{port, False{}}, item, n, 0n, tank(n), w, ok), ok)

def fill_go_ok(r: Nat, +port: Nat, +unit: Nat, +item: Item, f: Fill, +n: Nat, ok: Filled(n, f)) ->
    Filled(n, fill.go(r, port, unit, item, f)):
  match r:
    case 0n:
      ok
    case 1n++p:
      match f:
        case Fill{+level, +count, +w}:
          fill_go_ok(p, port, unit, item,
            fed(exits(Nat.is_le(unit, level), Into{port, False{}}, item, w), level, unit, count, w), n,
            filled(port, unit, item, level, count, w, n, ok))

# The most a feed may owe, in its own units.
def most(f: Feed) -> Nat:
  match f:
    case Feed{port, rate}:
      Nat.mul(5n, Rate.den(rate))

def min_le(a: Nat, b: Nat) -> I.covers(Nat.min(a, b), b):
  match a b:
    case 0n b:
      Unit{}
    case 1n+p 0n:
      Unit{}
    case 1n+p 1n+q:
      min_le(p, q)

def Capped(+n: Nat, top: Nat, f: Fill) -> Data:
  match f:
    case Fill{level, count, w}:
      Both(I.covers(level, top), Held(n, 0n, tank(n), w))

def capped_ok(+unit: Nat, f: Fill, -n: Nat, ok: Filled(n, f)) -> Capped(n, Nat.mul(5n, unit), capped(unit, f)):
  match f:
    case Fill{+level, count, w}:
      (min_le(level, Nat.mul(5n, unit)), ok)

def fill_ok(f: Feed, +item: Item, +level: Nat, +w: Work, +n: Nat, ok: Held(n, 0n, tank(n), w)) ->
    Capped(n, most(f), fill(f, item, level, w)):
  match f:
    case Feed{None{}, +rate}:
      capped_ok(Rate.den(rate), Fill{Nat.add(Rate.num(rate), level), 0n, w}, n, ok)
    case Feed{Some{+i}, +rate}:
      capped_ok(Rate.den(rate), fill.go(3n, i, Rate.den(rate), item, Fill{Nat.add(Rate.num(rate), level), 0n, w}), n,
        fill_go_ok(3n, i, Rate.den(rate), item, Fill{Nat.add(Rate.num(rate), level), 0n, w}, n, ok))

# The bounds of a state between ticks: n fine cells, valid indices, no more
# queued and sleeping entries than cells, and capped counters.
def Steady(+n: Nat, a: Nat, b: Nat, s: State) -> Data:
  match s:
    case State{+cells, +order, coal, sand, clock, fault}:
      Both(Good(n, cells), Both(Listed(n, order), Both(I.covers(Nat.add(naps(cells), len(order)), n),
        Both(I.covers(coal, a), Both(I.covers(sand, b), I.covers(clock, 4n))))))

def later_ok(clock: Nat, ok: I.covers(clock, 4n)) -> I.covers(later(clock), 4n):
  match clock:
    case 0n:
      Unit{}
    case 1n:
      Unit{}
    case 2n:
      Unit{}
    case 3n:
      Unit{}
    case 4n+c:
      Unit{}

def state_after(r: After) -> State:
  match r:
    case After{s, report}:
      s

def close_ok(m: Machine, w: Work, +coal: Nat, +coal_in: Nat, +sand: Nat, +sand_in: Nat, +clock: Nat, +fault: Bool,
  +n: Nat, -a: Nat, -b: Nat, x: I.covers(coal, a), y: I.covers(sand, b), z: I.covers(clock, 4n),
  ok: Held(n, 0n, tank(n), w)) ->
    Steady(n, a, b, state_after(close(m, w, coal, coal_in, sand, sand_in, clock, fault))):
  match m:
    case Machine{parts, coal_feed, sand_feed}:
      match w:
        case Work{+cells, +done, +todo, sold, wrong, lost}:
          (good, r1) = ok
          (ld, r2) = r1
          (lt, r3) = r2
          (room, r4) = r3
          (good, (rev_listed(done, n, todo, ld, lt),
            ((%Equal.sym(Nat, len(List.reverse.go(&2, Nat, done, todo)), Nat.add(len(done), len(todo)),
                rev_len(done, todo)) : I.covers(Nat.add(naps(cells), _), n);
              %A.add_left_comm(len(done), naps(cells), len(todo)) : I.covers(_, n);
              room), (x, (y, z)))))

def with_sand_ok(+parts: +List<Part>, +cf: Feed, +sf: Feed, f: Fill, +coal: Nat, +coal_in: Nat, +clock: Nat,
  +fault: Bool, x: I.covers(coal, most(cf)), z: I.covers(clock, 4n),
  ok: Capped(List.length(&2, Part, parts), most(sf), f)) ->
    Steady(List.length(&2, Part, parts), most(cf), most(sf),
      state_after(with_sand(Machine{parts, cf, sf}, f, coal, coal_in, clock, fault))):
  match f:
    case Fill{+sand, +sand_in, +w}:
      (y, held) = ok
      close_ok(Machine{parts, cf, sf},
        run(tank(List.length(&2, Part, parts)), parts, Nat.is_eq(clock, 0n), w), coal, coal_in, sand, sand_in, clock,
        fault, List.length(&2, Part, parts), most(cf), most(sf), x, y, z,
        run_ok(tank(List.length(&2, Part, parts)), parts, Nat.is_eq(clock, 0n), List.length(&2, Part, parts), w, held))

def with_coal_ok(+parts: +List<Part>, +cf: Feed, +sf: Feed, f: Fill, +sand: Nat, +clock: Nat, +fault: Bool,
  z: I.covers(clock, 4n), ok: Capped(List.length(&2, Part, parts), most(cf), f)) ->
    Steady(List.length(&2, Part, parts), most(cf), most(sf),
      state_after(with_coal(Machine{parts, cf, sf}, f, sand, clock, fault))):
  match f:
    case Fill{+coal, +coal_in, +w}:
      (x, held) = ok
      with_sand_ok(parts, cf, sf, fill(sf, Sand{}, sand, w), coal, coal_in, clock, fault, x, z,
        fill_ok(sf, Sand{}, sand, w, List.length(&2, Part, parts), held))

def size(m: Machine) -> Nat:
  match m:
    case Machine{parts, coal, sand}:
      List.length(&2, Part, parts)

def coal_top(m: Machine) -> Nat:
  match m:
    case Machine{parts, coal, sand}:
      most(coal)

def sand_top(m: Machine) -> Nat:
  match m:
    case Machine{parts, coal, sand}:
      most(sand)

def tick_ok(m: Machine, s: State, ok: Steady(size(m), coal_top(m), sand_top(m), s)) ->
    Steady(size(m), coal_top(m), sand_top(m), state_after(tick(m, s))):
  match m:
    case Machine{+parts, +cf, +sf}:
      match s:
        case State{+cells, +order, +coal, +sand, +clock, +fault}:
          (good, r1) = ok
          (l, r2) = r1
          (+room, r3) = r2
          (x, r4) = r3
          (y, z) = r4
          with_coal_ok(parts, cf, sf, fill(cf, Coal{}, coal, Work{cells, Nil{}, order, 0n, False{}, False{}}),
            sand, later(clock), fault, later_ok(clock, z),
            fill_ok(cf, Coal{}, coal, Work{cells, Nil{}, order, 0n, False{}, False{}}, List.length(&2, Part, parts),
              refuel(List.length(&2, Part, parts), 0n, Nat.add(len(order), triple(pending(cells, order))),
                Work{cells, Nil{}, order, 0n, False{}, False{}},
                (good, (Unit{}, (l, (room, (Rep.le_refl(Nat.add(len(order), triple(pending(cells, order)))), {==}))))))))

# ---- Safe ----

# x is a state of j's machine within every bound. Steps keep it.
def Safe(j: Job, x: Live) -> Data:
  match x:
    case Live{+m, s}:
      Both({m == compile(j) : Machine}, Steady(size(m), coal_top(m), sand_top(m), s))

def after_ok(+j: Job, +m: Machine, r: After, same: {m == compile(j) : Machine},
  ok: Steady(size(m), coal_top(m), sand_top(m), state_after(r))) -> Safe(j, after(m, r)):
  match r:
    case After{s, report}:
      (same, ok)

law step_safe:
  for +j: Job
  for x: Live
  for ok: Safe(j, x)
  Safe(j, step(x))

def step_safe(j, x, ok):
  match x:
    case Live{+m, +s}:
      (same, steady) = ok
      after_ok(j, m, tick(m, s), same, tick_ok(m, s, steady))

# Parts and order of a layout with these tiles left.
def extent(tiles: +List<Game.Tile>) -> Nat:
  match tiles:
    case Nil{}:
      3n
    case Con{t, rest}:
      1n+extent(rest)

def fresh_ok(p: Part) -> Fine(fresh(p)):
  match p:
    case Track{speed, exit, aligned}:
      (Unit{}, ({==}, Unit{}))
    case Oven{on, gain, full, outs}:
      (Unit{}, (Unit{}, (Unit{}, ({==}, Unit{}))))
    case Fixed{}:
      Unit{}

def fresh_good(ps: +List<Part>) -> Good(List.length(&2, Part, ps), fresh_all(ps)):
  match ps:
    case Nil{}:
      Unit{}
    case Con{+p, +rest}:
      (fresh_ok(p), fresh_good(rest))

def fresh_naps(ps: +List<Part>) -> {naps(fresh_all(ps)) == 0n : Nat}:
  match ps:
    case Nil{}:
      {==}
    case Con{Track{speed, exit, aligned}, rest}:
      fresh_naps(rest)
    case Con{Oven{on, gain, full, outs}, rest}:
      fresh_naps(rest)
    case Con{Fixed{}, rest}:
      fresh_naps(rest)

def entry_below(+k: Nat, +r: Nat, +n: Nat, le: I.covers(Nat.add(k, 1n+r), n)) -> I.covers(1n+k, n):
  Rep.le_trans(1n+k, Nat.add(k, 1n+r), n, Rep.below_sum(k, r), le)

def next_entry(+k: Nat, +r: Nat, +n: Nat, le: I.covers(Nat.add(k, 1n+r), n)) ->
    I.covers(Nat.add(1n+k, r), n):
  %A.add_succ(k, r) : I.covers(_, n)
  le

# The entries from k on, for the tiles left and the three extra parts.
def order_listed(tiles: +List<Game.Tile>, +k: Nat, +n: Nat, +le: I.covers(Nat.add(k, extent(tiles)), n)) ->
    Listed(n, order(tiles, k)):
  match tiles:
    case Nil{}:
      (entry_below(k, 2n, n, le), (entry_below(1n+k, 1n, n, next_entry(k, 2n, n, le)),
        (entry_below(2n+k, 0n, n, next_entry(1n+k, 1n, n, next_entry(k, 2n, n, le))), Unit{})))
    case Con{Game.Tile{Game.Node{}, x, y, r, ls}, +rest}:
      order_listed(rest, 1n+k, n, next_entry(k, extent(rest), n, le))
    case Con{Game.Tile{Game.Smelter{}, x, y, r, ls}, +rest}:
      (entry_below(k, extent(rest), n, le), order_listed(rest, 1n+k, n, next_entry(k, extent(rest), n, le)))
    case Con{Game.Tile{Game.Conveyor{}, x, y, r, ls}, +rest}:
      (entry_below(k, extent(rest), n, le), order_listed(rest, 1n+k, n, next_entry(k, extent(rest), n, le)))
    case Con{Game.Tile{Game.Titanium{}, x, y, r, ls}, +rest}:
      (entry_below(k, extent(rest), n, le), order_listed(rest, 1n+k, n, next_entry(k, extent(rest), n, le)))

def order_len(tiles: +List<Game.Tile>, +k: Nat) -> I.covers(len(order(tiles, k)), extent(tiles)):
  match tiles:
    case Nil{}:
      Unit{}
    case Con{Game.Tile{Game.Node{}, x, y, r, ls}, +rest}:
      I.grow(len(order(rest, 1n+k)), extent(rest), order_len(rest, 1n+k))
    case Con{Game.Tile{Game.Smelter{}, x, y, r, ls}, +rest}:
      order_len(rest, 1n+k)
    case Con{Game.Tile{Game.Conveyor{}, x, y, r, ls}, +rest}:
      order_len(rest, 1n+k)
    case Con{Game.Tile{Game.Titanium{}, x, y, r, ls}, +rest}:
      order_len(rest, 1n+k)

def parts_len(rest: +List<Game.Tile>, +tiles: +List<Game.Tile>, +t: Timing, +b: Box, +p: Power) ->
    {List.length(&2, Part, parts(rest, tiles, t, b, p)) == extent(rest) : Nat}:
  match rest:
    case Nil{}:
      {==}
    case Con{Game.Tile{block, x, y, r, ls}, +more}:
      match block:
        case Game.Smelter{}:
          Equal.cong(Nat, Nat, n => 1n+n, List.length(&2, Part, parts(more, tiles, t, b, p)), extent(more),
            parts_len(more, tiles, t, b, p))
        case Game.Conveyor{}:
          Equal.cong(Nat, Nat, n => 1n+n, List.length(&2, Part, parts(more, tiles, t, b, p)), extent(more),
            parts_len(more, tiles, t, b, p))
        case Game.Titanium{}:
          Equal.cong(Nat, Nat, n => 1n+n, List.length(&2, Part, parts(more, tiles, t, b, p)), extent(more),
            parts_len(more, tiles, t, b, p))
        case Game.Node{}:
          Equal.cong(Nat, Nat, n => 1n+n, List.length(&2, Part, parts(more, tiles, t, b, p)), extent(more),
            parts_len(more, tiles, t, b, p))

def started(+ps: +List<Part>, +tiles: +List<Game.Tile>, -a: Nat, -b: Nat, -fault: Bool,
  +long: {List.length(&2, Part, ps) == extent(tiles) : Nat}) ->
    Steady(List.length(&2, Part, ps), a, b, State{fresh_all(ps), order(tiles, 0n), 0n, 0n, 0n, fault}):
  (fresh_good(ps),
    ((%Equal.sym(Nat, List.length(&2, Part, ps), extent(tiles), long) : Listed(_, order(tiles, 0n));
      order_listed(tiles, 0n, extent(tiles), Rep.le_refl(extent(tiles)))),
    ((%Equal.sym(Nat, naps(fresh_all(ps)), 0n, fresh_naps(ps)) :
        I.covers(Nat.add(_, len(order(tiles, 0n))), List.length(&2, Part, ps));
      %Equal.sym(Nat, List.length(&2, Part, ps), extent(tiles), long) : I.covers(len(order(tiles, 0n)), _);
      order_len(tiles, 0n)), (Unit{}, (Unit{}, Unit{})))))

def assembled(+tiles: +List<Game.Tile>, b: Box, +t: Timing, q: Rate.Request, -fault: Bool) ->
    Steady(size(assemble(tiles, b, t, q)), coal_top(assemble(tiles, b, t, q)), sand_top(assemble(tiles, b, t, q)),
      State{start(assemble(tiles, b, t, q)), order(tiles, 0n), 0n, 0n, 0n, fault}):
  match b:
    case Box{+left, +bottom, +right}:
      match q:
        case Rate.Request{wanted, coal, sand}:
          started(parts(tiles, tiles, t, Box{left, bottom, right}, grid(tiles, tiles)), tiles,
            most(Feed{port_of(find(tiles, 0n, 1n+left, 1n+bottom)), Rate.per_tick(coal)}),
            most(Feed{port_of(find(tiles, 0n, 1n+left, 2n+bottom)), Rate.per_tick(sand)}), fault,
            parts_len(tiles, tiles, t, Box{left, bottom, right}, grid(tiles, tiles)))

law init_safe:
  for +j: Job
  Safe(j, init(j))

def init_safe(j):
  match j:
    case Job{Game.Layout{+w, +h, +tiles}, +q, +t}:
      ({==}, assembled(tiles, box_of(tiles), t, q, Bool.not(trial(Game.Layout{w, h, tiles}))))

# ---- Faults ----

def fault_of(s: State) -> Bool:
  match s:
    case State{cells, order, coal, sand, clock, fault}:
      fault

def faulty(x: Live) -> Bool:
  match x:
    case Live{m, s}:
      fault_of(s)

def close_sticks(m: Machine, w: Work, -a: Nat, -b: Nat, -c: Nat, -d: Nat, -k: Nat) ->
    Yes(fault_of(state_after(close(m, w, a, b, c, d, k, True{})))):
  match m w:
    case Machine{parts, cf, sf} Work{cells, done, todo, sold, wrong, lost}:
      {==}

def sand_sticks(+m: Machine, f: Fill, -a: Nat, -b: Nat, +k: Nat) ->
    Yes(fault_of(state_after(with_sand(m, f, a, b, k, True{})))):
  match m f:
    case Machine{+parts, +cf, +sf} Fill{c, d, w}:
      close_sticks(Machine{parts, cf, sf}, run(Nat.mul(4n, List.length(&2, Part, parts)), parts,
        Nat.is_eq(k, 0n), w), a, b, c, d, k)

def coal_sticks(+m: Machine, f: Fill, +c: Nat, +k: Nat) ->
    Yes(fault_of(state_after(with_coal(m, f, c, k, True{})))):
  match m f:
    case Machine{+parts, +cf, +sf} Fill{a, b, w}:
      sand_sticks(Machine{parts, cf, sf}, fill(sf, Sand{}, c, w), a, b, k)

def tick_sticks(+m: Machine, s: State, e: Yes(fault_of(s))) -> Yes(fault_of(state_after(tick(m, s)))):
  match m s:
    case Machine{+parts, +cf, +sf} State{cells, order, coal, sand, +clock, fault}:
      %Equal.sym(Bool, fault, True{}, e) : Yes(fault_of(state_after(with_coal(Machine{parts, cf, sf},
        fill(cf, Coal{}, coal, Work{cells, Nil{}, order, 0n, False{}, False{}}), sand, later(clock), _))))
      coal_sticks(Machine{parts, cf, sf}, fill(cf, Coal{}, coal, Work{cells, Nil{}, order, 0n, False{}, False{}}),
        sand, later(clock))

def after_fault(m: Machine, r: After, e: Yes(fault_of(state_after(r)))) -> Yes(faulty(after(m, r))):
  match r:
    case After{s, report}:
      e

# A fault never clears.
law fault_sticks:
  for x: Live
  for e: {faulty(x) == True{} : Bool}
  {faulty(step(x)) == True{} : Bool}

def fault_sticks(x, e):
  match x:
    case Live{+m, +s}:
      after_fault(m, tick(m, s), tick_sticks(m, s, e))

# Honest: whatever is counted as silicon, the state it leads to has no fault.
def Honest(r: After) -> Data:
  match r:
    case After{s, report}:
      {silicon_in(report) == deliver(fault_of(s), silicon_in(report)) : Nat}

def finish_honest(fault: Bool, -cells: +List<Cell>, -order: +List<Nat>, -a: Nat, -b: Nat, -k: Nat,
  -sold: Nat, -c: Nat, -d: Nat) -> Honest(finish(fault, cells, order, a, b, k, sold, c, d)):
  match fault:
    case True{}:
      {==}
    case False{}:
      {==}

def close_honest(m: Machine, w: Work, -a: Nat, -b: Nat, -c: Nat, -d: Nat, -k: Nat, +fault: Bool) ->
    Honest(close(m, w, a, b, c, d, k, fault)):
  match m w:
    case Machine{parts, cf, sf} Work{+cells, done, todo, sold, wrong, lost}:
      finish_honest(fault || (lost || (wrong || Bool.not(port_pure(cf, Coal{}, cells) &&
        port_pure(sf, Sand{}, cells)))), cells, List.reverse.go(&2, Nat, done, todo), a, c, k, sold, b, d)

def sand_honest(+m: Machine, f: Fill, -a: Nat, -b: Nat, +k: Nat, +fault: Bool) ->
    Honest(with_sand(m, f, a, b, k, fault)):
  match m f:
    case Machine{+parts, +cf, +sf} Fill{c, d, w}:
      close_honest(Machine{parts, cf, sf}, run(Nat.mul(4n, List.length(&2, Part, parts)), parts,
        Nat.is_eq(k, 0n), w), a, b, c, d, k, fault)

def coal_honest(+m: Machine, f: Fill, +c: Nat, +k: Nat, +fault: Bool) -> Honest(with_coal(m, f, c, k, fault)):
  match m f:
    case Machine{+parts, +cf, +sf} Fill{a, b, w}:
      sand_honest(Machine{parts, cf, sf}, fill(sf, Sand{}, c, w), a, b, k, fault)

def tick_honest(+m: Machine, s: State) -> Honest(tick(m, s)):
  match m s:
    case Machine{+parts, +cf, +sf} State{cells, order, coal, sand, +clock, +fault}:
      coal_honest(Machine{parts, cf, sf}, fill(cf, Coal{}, coal, Work{cells, Nil{}, order, 0n, False{}, False{}}),
        sand, later(clock), fault)

def no_credit(-m: Machine, r: After, h: Honest(r), e: Yes(faulty(after(m, r)))) -> {silicon_in(report_of(r)) == 0n : Nat}:
  match r:
    case After{+s, +report}:
      %e : {silicon_in(report) == deliver(_, silicon_in(report)) : Nat}
      h

# A tick that ends in a fault delivers nothing. With fault_sticks: once
# faulted, a machine never delivers again.
law fault_pays_nothing:
  for x: Live
  for e: {faulty(step(x)) == True{} : Bool}
  {silicon(x) == 0n : Nat}

def fault_pays_nothing(x, e):
  match x:
    case Live{+m, +s}:
      no_credit(m, tick(m, s), tick_honest(m, s), e)

# Once faulted, nothing is delivered over any horizon.
law faulted_makes_none:
  for n: Nat
  for +x: Live
  for +e: {faulty(x) == True{} : Bool}
  {Cycle.made(~Live, ~step, ~silicon, n, x) == 0n : Nat}

def faulted_makes_none(n, x, e):
  match n:
    case 0n:
      {==}
    case 1n+p:
      %Equal.sym(Nat, silicon(x), 0n, fault_pays_nothing(x, fault_sticks(x, e))) :
        {Nat.add(_, Cycle.made(~Live, ~step, ~silicon, p, step(x))) == 0n : Nat}
      faulted_makes_none(p, step(x), fault_sticks(x, e))

# ---- Numbering the states ----
# A state is written as bits, one part after another, so that equal bits mean
# equal states. The number is those bits below a leading one. Only proofs use
# it: Repeat never computes a code or the bound.

def Bits() -> Data:
  +List<Bool>

def blen(b: Bits()) -> Nat:
  match b:
    case Nil{}:
      0n
    case Con{h, t}:
      1n+blen(t)

def Same(A: Data, x: A, y: A, r: Bits(), s: Bits()) -> Data:
  Both({x == y : A}, {r == s : Bits()})

def fst(-A: Data, -B: Data, p: Both(A, B)) -> A:
  (a, b) = p
  a

def snd(-A: Data, -B: Data, p: Both(A, B)) -> B:
  (a, b) = p
  b

def rest_of(b: Bits()) -> Bits():
  match b:
    case Nil{}:
      Nil{}
    case Con{h, t}:
      t

def head_of(b: Bits()) -> Bool:
  match b:
    case Nil{}:
      False{}
    case Con{h, t}:
      h

def tails(-a: Bool, -b: Bool, -r: Bits(), -s: Bits(), e: {a <> r == b <> s : Bits()}) -> {r == s : Bits()}:
  Equal.cong(Bits(), Bits(), x => rest_of(x), a <> r, b <> s, e)

def heads(-a: Bool, -b: Bool, -r: Bits(), -s: Bits(), e: {a <> r == b <> s : Bits()}) -> {a == b : Bool}:
  Equal.cong(Bits(), Bool, x => head_of(x), a <> r, b <> s, e)

def split_ft(-r: Bits(), -s: Bits(), e: {False{} <> r == True{} <> s : Bits()}) -> Empty:
  clash(heads(False{}, True{}, r, s, e))

def split_tf(-r: Bits(), -s: Bits(), e: {True{} <> r == False{} <> s : Bits()}) -> Empty:
  clash(Equal.sym(Bool, True{}, False{}, heads(True{}, False{}, r, s, e)))

def put_bool(b: Bool, r: Bits()) -> Bits():
  b <> r

def bool_inj(-x: Bool, -y: Bool, -r: Bits(), -s: Bits(), +e: {put_bool(x, r) == put_bool(y, s) : Bits()}) ->
    Same(Bool, x, y, r, s):
  (heads(x, y, r, s, e), tails(x, y, r, s, e))

def put_nat(n: Nat, r: Bits()) -> Bits():
  match n:
    case 0n:
      False{} <> r
    case 1n+p:
      True{} <> put_nat(p, r)

def nat_succ(-x: Nat, -y: Nat, -r: Bits(), -s: Bits(), p: Same(Nat, x, y, r, s)) -> Same(Nat, 1n+x, 1n+y, r, s):
  (a, b) = p
  (Equal.cong(Nat, Nat, n => 1n+n, x, y, a), b)

def nat_inj(x: Nat, y: Nat, -r: Bits(), -s: Bits(), e: {put_nat(x, r) == put_nat(y, s) : Bits()}) ->
    Same(Nat, x, y, r, s):
  match x y:
    case 0n 0n:
      ({==}, tails(False{}, False{}, r, s, e))
    case 0n 1n+q:
      Empty.absurd(Same(Nat, 0n, 1n+q, r, s), split_ft(r, put_nat(q, s), e))
    case 1n+p 0n:
      Empty.absurd(Same(Nat, 1n+p, 0n, r, s), split_tf(put_nat(p, r), s, e))
    case 1n+p 1n+q:
      nat_succ(p, q, r, s, nat_inj(p, q, r, s, tails(True{}, True{}, put_nat(p, r), put_nat(q, s), e)))

def put_word(n: Nat, w: Word(n), r: Bits()) -> Bits():
  match n:
    case 0n:
      r
    case 1n+p:
      match w:
        case WCon{b, t}:
          b <> put_word(p, t, r)

def word_con(-p: Nat, -a: Bool, -b: Bool, -x: Word(p), -y: Word(p), -r: Bits(), -s: Bits(),
  h: {a == b : Bool}, t: Same(Word(p), x, y, r, s)) -> Same(Word.Con<p>, WCon{a, x}, WCon{b, y}, r, s):
  (u, v) = t
  ((%h : {WCon{a, x} == WCon{_, y} : Word.Con<p>};
    Equal.cong(Word(p), Word.Con<p>, w => WCon{a, w}, x, y, u)), v)

def word_inj(n: Nat, x: Word(n), y: Word(n), -r: Bits(), -s: Bits(),
  +e: {put_word(n, x, r) == put_word(n, y, s) : Bits()}) -> Same(Word(n), x, y, r, s):
  match n:
    case 0n:
      match x y:
        case WNil{} WNil{}:
          ({==}, e)
    case 1n++p:
      match x y:
        case WCon{a, +t} WCon{b, +u}:
          word_con(p, a, b, t, u, r, s, heads(a, b, put_word(p, t, r), put_word(p, u, s), e),
            word_inj(p, t, u, r, s, tails(a, b, put_word(p, t, r), put_word(p, u, s), e)))

def put_u32(x: U32, r: Bits()) -> Bits():
  match x:
    case U32{w}:
      put_word(32n, w, r)

def u32_con(-x: Word(32n), -y: Word(32n), -r: Bits(), -s: Bits(), p: Same(Word(32n), x, y, r, s)) ->
    Same(U32, U32{x}, U32{y}, r, s):
  (a, b) = p
  (Equal.cong(Word(32n), U32, w => U32{w}, x, y, a), b)

def u32_inj(x: U32, y: U32, -r: Bits(), -s: Bits(), e: {put_u32(x, r) == put_u32(y, s) : Bits()}) ->
    Same(U32, x, y, r, s):
  match x y:
    case U32{+a} U32{+b}:
      u32_con(a, b, r, s, word_inj(32n, a, b, r, s, e))

def put_item(k: Item, r: Bits()) -> Bits():
  match k:
    case Coal{}:
      True{} <> True{} <> r
    case Sand{}:
      True{} <> False{} <> r
    case Silicon{}:
      False{} <> r

def item_inj(k: Item, l: Item, +r: Bits(), +s: Bits(), +ok: {put_item(k, r) == put_item(l, s) : Bits()}) ->
    Same(Item, k, l, r, s):
  match k l:
    case Coal{} Coal{}:
      ({==}, tails(True{}, True{}, r, s, tails(True{}, True{}, True{} <> r, True{} <> s, ok)))
    case Coal{} Sand{}:
      Empty.absurd(Same(Item, Coal{}, Sand{}, r, s),
        split_tf(r, s, tails(True{}, True{}, True{} <> r, False{} <> s, ok)))
    case Coal{} Silicon{}:
      Empty.absurd(Same(Item, Coal{}, Silicon{}, r, s),
        split_tf(True{} <> r, s, ok))
    case Sand{} Coal{}:
      Empty.absurd(Same(Item, Sand{}, Coal{}, r, s),
        split_ft(r, s, tails(True{}, True{}, False{} <> r, True{} <> s, ok)))
    case Sand{} Sand{}:
      ({==}, tails(False{}, False{}, r, s, tails(True{}, True{}, False{} <> r, False{} <> s, ok)))
    case Sand{} Silicon{}:
      Empty.absurd(Same(Item, Sand{}, Silicon{}, r, s),
        split_tf(False{} <> r, s, ok))
    case Silicon{} Coal{}:
      Empty.absurd(Same(Item, Silicon{}, Coal{}, r, s),
        split_ft(r, True{} <> s, ok))
    case Silicon{} Sand{}:
      Empty.absurd(Same(Item, Silicon{}, Sand{}, r, s),
        split_ft(r, False{} <> s, ok))
    case Silicon{} Silicon{}:
      ({==}, tails(False{}, False{}, r, s, ok))

def put_load(k: Load, r: Bits()) -> Bits():
  match k:
    case Empty{}:
      False{} <> False{} <> r
    case One{a, b}:
      False{} <> True{} <> put_item(a, put_u32(b, r))
    case Two{a, b, c, d}:
      True{} <> False{} <> put_item(a, put_u32(b, put_item(c, put_u32(d, r))))
    case Three{a, b, c, d, e, f}:
      True{} <> True{} <> put_item(a, put_u32(b, put_item(c, put_u32(d, put_item(e, put_u32(f, r))))))

def one_load_inj(+a: Item, +b: U32, +u: Item, +v: U32,
  +r: Bits(), +s: Bits(), +e0: {put_item(a, put_u32(b, r)) == put_item(u, put_u32(v, s)) : Bits()}) ->
    Same(Load, One{a, b}, One{u, v}, r, s):
  +p0 = {item_inj(a, u, put_u32(b, r), put_u32(v, s), e0) :
    Same(Item, a, u, put_u32(b, r), put_u32(v, s))}
  +e1 = {snd({a == u : Item}, {put_u32(b, r) == put_u32(v, s) : Bits()}, p0) : {put_u32(b, r) == put_u32(v, s) : Bits()}}
  +p1 = {u32_inj(b, v, r, s, e1) :
    Same(U32, b, v, r, s)}
  +e2 = {snd({b == v : U32}, {r == s : Bits()}, p1) : {r == s : Bits()}}
  ((
    %fst({a == u : Item}, {put_u32(b, r) == put_u32(v, s) : Bits()}, p0) : {One{a, b} == One{_, v} : Load};
    %fst({b == v : U32}, {r == s : Bits()}, p1) : {One{a, b} == One{a, _} : Load};
    {==}), e2)

def two_load_inj(+a: Item, +b: U32, +c: Item, +d: U32, +u: Item, +v: U32, +w: Item, +x: U32,
  +r: Bits(), +s: Bits(), +e0: {put_item(a, put_u32(b, put_item(c, put_u32(d, r)))) == put_item(u, put_u32(v, put_item(w, put_u32(x, s)))) : Bits()}) ->
    Same(Load, Two{a, b, c, d}, Two{u, v, w, x}, r, s):
  +p0 = {item_inj(a, u, put_u32(b, put_item(c, put_u32(d, r))), put_u32(v, put_item(w, put_u32(x, s))), e0) :
    Same(Item, a, u, put_u32(b, put_item(c, put_u32(d, r))), put_u32(v, put_item(w, put_u32(x, s))))}
  +e1 = {snd({a == u : Item}, {put_u32(b, put_item(c, put_u32(d, r))) == put_u32(v, put_item(w, put_u32(x, s))) : Bits()}, p0) : {put_u32(b, put_item(c, put_u32(d, r))) == put_u32(v, put_item(w, put_u32(x, s))) : Bits()}}
  +p1 = {u32_inj(b, v, put_item(c, put_u32(d, r)), put_item(w, put_u32(x, s)), e1) :
    Same(U32, b, v, put_item(c, put_u32(d, r)), put_item(w, put_u32(x, s)))}
  +e2 = {snd({b == v : U32}, {put_item(c, put_u32(d, r)) == put_item(w, put_u32(x, s)) : Bits()}, p1) : {put_item(c, put_u32(d, r)) == put_item(w, put_u32(x, s)) : Bits()}}
  +p2 = {item_inj(c, w, put_u32(d, r), put_u32(x, s), e2) :
    Same(Item, c, w, put_u32(d, r), put_u32(x, s))}
  +e3 = {snd({c == w : Item}, {put_u32(d, r) == put_u32(x, s) : Bits()}, p2) : {put_u32(d, r) == put_u32(x, s) : Bits()}}
  +p3 = {u32_inj(d, x, r, s, e3) :
    Same(U32, d, x, r, s)}
  +e4 = {snd({d == x : U32}, {r == s : Bits()}, p3) : {r == s : Bits()}}
  ((
    %fst({a == u : Item}, {put_u32(b, put_item(c, put_u32(d, r))) == put_u32(v, put_item(w, put_u32(x, s))) : Bits()}, p0) : {Two{a, b, c, d} == Two{_, v, w, x} : Load};
    %fst({b == v : U32}, {put_item(c, put_u32(d, r)) == put_item(w, put_u32(x, s)) : Bits()}, p1) : {Two{a, b, c, d} == Two{a, _, w, x} : Load};
    %fst({c == w : Item}, {put_u32(d, r) == put_u32(x, s) : Bits()}, p2) : {Two{a, b, c, d} == Two{a, b, _, x} : Load};
    %fst({d == x : U32}, {r == s : Bits()}, p3) : {Two{a, b, c, d} == Two{a, b, c, _} : Load};
    {==}), e4)

def three_load_inj(+a: Item, +b: U32, +c: Item, +d: U32, +e: Item, +f: U32, +u: Item, +v: U32, +w: Item, +x: U32, +y: Item, +z: U32,
  +r: Bits(), +s: Bits(), +e0: {put_item(a, put_u32(b, put_item(c, put_u32(d, put_item(e, put_u32(f, r)))))) == put_item(u, put_u32(v, put_item(w, put_u32(x, put_item(y, put_u32(z, s)))))) : Bits()}) ->
    Same(Load, Three{a, b, c, d, e, f}, Three{u, v, w, x, y, z}, r, s):
  +p0 = {item_inj(a, u, put_u32(b, put_item(c, put_u32(d, put_item(e, put_u32(f, r))))), put_u32(v, put_item(w, put_u32(x, put_item(y, put_u32(z, s))))), e0) :
    Same(Item, a, u, put_u32(b, put_item(c, put_u32(d, put_item(e, put_u32(f, r))))), put_u32(v, put_item(w, put_u32(x, put_item(y, put_u32(z, s))))))}
  +e1 = {snd({a == u : Item}, {put_u32(b, put_item(c, put_u32(d, put_item(e, put_u32(f, r))))) == put_u32(v, put_item(w, put_u32(x, put_item(y, put_u32(z, s))))) : Bits()}, p0) : {put_u32(b, put_item(c, put_u32(d, put_item(e, put_u32(f, r))))) == put_u32(v, put_item(w, put_u32(x, put_item(y, put_u32(z, s))))) : Bits()}}
  +p1 = {u32_inj(b, v, put_item(c, put_u32(d, put_item(e, put_u32(f, r)))), put_item(w, put_u32(x, put_item(y, put_u32(z, s)))), e1) :
    Same(U32, b, v, put_item(c, put_u32(d, put_item(e, put_u32(f, r)))), put_item(w, put_u32(x, put_item(y, put_u32(z, s)))))}
  +e2 = {snd({b == v : U32}, {put_item(c, put_u32(d, put_item(e, put_u32(f, r)))) == put_item(w, put_u32(x, put_item(y, put_u32(z, s)))) : Bits()}, p1) : {put_item(c, put_u32(d, put_item(e, put_u32(f, r)))) == put_item(w, put_u32(x, put_item(y, put_u32(z, s)))) : Bits()}}
  +p2 = {item_inj(c, w, put_u32(d, put_item(e, put_u32(f, r))), put_u32(x, put_item(y, put_u32(z, s))), e2) :
    Same(Item, c, w, put_u32(d, put_item(e, put_u32(f, r))), put_u32(x, put_item(y, put_u32(z, s))))}
  +e3 = {snd({c == w : Item}, {put_u32(d, put_item(e, put_u32(f, r))) == put_u32(x, put_item(y, put_u32(z, s))) : Bits()}, p2) : {put_u32(d, put_item(e, put_u32(f, r))) == put_u32(x, put_item(y, put_u32(z, s))) : Bits()}}
  +p3 = {u32_inj(d, x, put_item(e, put_u32(f, r)), put_item(y, put_u32(z, s)), e3) :
    Same(U32, d, x, put_item(e, put_u32(f, r)), put_item(y, put_u32(z, s)))}
  +e4 = {snd({d == x : U32}, {put_item(e, put_u32(f, r)) == put_item(y, put_u32(z, s)) : Bits()}, p3) : {put_item(e, put_u32(f, r)) == put_item(y, put_u32(z, s)) : Bits()}}
  +p4 = {item_inj(e, y, put_u32(f, r), put_u32(z, s), e4) :
    Same(Item, e, y, put_u32(f, r), put_u32(z, s))}
  +e5 = {snd({e == y : Item}, {put_u32(f, r) == put_u32(z, s) : Bits()}, p4) : {put_u32(f, r) == put_u32(z, s) : Bits()}}
  +p5 = {u32_inj(f, z, r, s, e5) :
    Same(U32, f, z, r, s)}
  +e6 = {snd({f == z : U32}, {r == s : Bits()}, p5) : {r == s : Bits()}}
  ((
    %fst({a == u : Item}, {put_u32(b, put_item(c, put_u32(d, put_item(e, put_u32(f, r))))) == put_u32(v, put_item(w, put_u32(x, put_item(y, put_u32(z, s))))) : Bits()}, p0) : {Three{a, b, c, d, e, f} == Three{_, v, w, x, y, z} : Load};
    %fst({b == v : U32}, {put_item(c, put_u32(d, put_item(e, put_u32(f, r)))) == put_item(w, put_u32(x, put_item(y, put_u32(z, s)))) : Bits()}, p1) : {Three{a, b, c, d, e, f} == Three{a, _, w, x, y, z} : Load};
    %fst({c == w : Item}, {put_u32(d, put_item(e, put_u32(f, r))) == put_u32(x, put_item(y, put_u32(z, s))) : Bits()}, p2) : {Three{a, b, c, d, e, f} == Three{a, b, _, x, y, z} : Load};
    %fst({d == x : U32}, {put_item(e, put_u32(f, r)) == put_item(y, put_u32(z, s)) : Bits()}, p3) : {Three{a, b, c, d, e, f} == Three{a, b, c, _, y, z} : Load};
    %fst({e == y : Item}, {put_u32(f, r) == put_u32(z, s) : Bits()}, p4) : {Three{a, b, c, d, e, f} == Three{a, b, c, d, _, z} : Load};
    %fst({f == z : U32}, {r == s : Bits()}, p5) : {Three{a, b, c, d, e, f} == Three{a, b, c, d, e, _} : Load};
    {==}), e6)

def load_inj(k: Load, l: Load, +r: Bits(), +s: Bits(), +ok: {put_load(k, r) == put_load(l, s) : Bits()}) ->
    Same(Load, k, l, r, s):
  match k l:
    case Empty{} Empty{}:
      ({==}, tails(False{}, False{}, r, s, tails(False{}, False{}, False{} <> r, False{} <> s, ok)))
    case Empty{} One{+u, +v}:
      Empty.absurd(Same(Load, Empty{}, One{u, v}, r, s),
        split_ft(r, put_item(u, put_u32(v, s)), tails(False{}, False{}, False{} <> r, True{} <> put_item(u, put_u32(v, s)), ok)))
    case Empty{} Two{+u, +v, +w, +x}:
      Empty.absurd(Same(Load, Empty{}, Two{u, v, w, x}, r, s),
        split_ft(False{} <> r, False{} <> put_item(u, put_u32(v, put_item(w, put_u32(x, s)))), ok))
    case Empty{} Three{+u, +v, +w, +x, +y, +z}:
      Empty.absurd(Same(Load, Empty{}, Three{u, v, w, x, y, z}, r, s),
        split_ft(False{} <> r, True{} <> put_item(u, put_u32(v, put_item(w, put_u32(x, put_item(y, put_u32(z, s)))))), ok))
    case One{+a, +b} Empty{}:
      Empty.absurd(Same(Load, One{a, b}, Empty{}, r, s),
        split_tf(put_item(a, put_u32(b, r)), s, tails(False{}, False{}, True{} <> put_item(a, put_u32(b, r)), False{} <> s, ok)))
    case One{+a, +b} One{+u, +v}:
      one_load_inj(a, b, u, v, r, s, tails(True{}, True{}, put_item(a, put_u32(b, r)), put_item(u, put_u32(v, s)), tails(False{}, False{}, True{} <> put_item(a, put_u32(b, r)), True{} <> put_item(u, put_u32(v, s)), ok)))
    case One{+a, +b} Two{+u, +v, +w, +x}:
      Empty.absurd(Same(Load, One{a, b}, Two{u, v, w, x}, r, s),
        split_ft(True{} <> put_item(a, put_u32(b, r)), False{} <> put_item(u, put_u32(v, put_item(w, put_u32(x, s)))), ok))
    case One{+a, +b} Three{+u, +v, +w, +x, +y, +z}:
      Empty.absurd(Same(Load, One{a, b}, Three{u, v, w, x, y, z}, r, s),
        split_ft(True{} <> put_item(a, put_u32(b, r)), True{} <> put_item(u, put_u32(v, put_item(w, put_u32(x, put_item(y, put_u32(z, s)))))), ok))
    case Two{+a, +b, +c, +d} Empty{}:
      Empty.absurd(Same(Load, Two{a, b, c, d}, Empty{}, r, s),
        split_tf(False{} <> put_item(a, put_u32(b, put_item(c, put_u32(d, r)))), False{} <> s, ok))
    case Two{+a, +b, +c, +d} One{+u, +v}:
      Empty.absurd(Same(Load, Two{a, b, c, d}, One{u, v}, r, s),
        split_tf(False{} <> put_item(a, put_u32(b, put_item(c, put_u32(d, r)))), True{} <> put_item(u, put_u32(v, s)), ok))
    case Two{+a, +b, +c, +d} Two{+u, +v, +w, +x}:
      two_load_inj(a, b, c, d, u, v, w, x, r, s, tails(False{}, False{}, put_item(a, put_u32(b, put_item(c, put_u32(d, r)))), put_item(u, put_u32(v, put_item(w, put_u32(x, s)))), tails(True{}, True{}, False{} <> put_item(a, put_u32(b, put_item(c, put_u32(d, r)))), False{} <> put_item(u, put_u32(v, put_item(w, put_u32(x, s)))), ok)))
    case Two{+a, +b, +c, +d} Three{+u, +v, +w, +x, +y, +z}:
      Empty.absurd(Same(Load, Two{a, b, c, d}, Three{u, v, w, x, y, z}, r, s),
        split_ft(put_item(a, put_u32(b, put_item(c, put_u32(d, r)))), put_item(u, put_u32(v, put_item(w, put_u32(x, put_item(y, put_u32(z, s)))))), tails(True{}, True{}, False{} <> put_item(a, put_u32(b, put_item(c, put_u32(d, r)))), True{} <> put_item(u, put_u32(v, put_item(w, put_u32(x, put_item(y, put_u32(z, s)))))), ok)))
    case Three{+a, +b, +c, +d, +e, +f} Empty{}:
      Empty.absurd(Same(Load, Three{a, b, c, d, e, f}, Empty{}, r, s),
        split_tf(True{} <> put_item(a, put_u32(b, put_item(c, put_u32(d, put_item(e, put_u32(f, r)))))), False{} <> s, ok))
    case Three{+a, +b, +c, +d, +e, +f} One{+u, +v}:
      Empty.absurd(Same(Load, Three{a, b, c, d, e, f}, One{u, v}, r, s),
        split_tf(True{} <> put_item(a, put_u32(b, put_item(c, put_u32(d, put_item(e, put_u32(f, r)))))), True{} <> put_item(u, put_u32(v, s)), ok))
    case Three{+a, +b, +c, +d, +e, +f} Two{+u, +v, +w, +x}:
      Empty.absurd(Same(Load, Three{a, b, c, d, e, f}, Two{u, v, w, x}, r, s),
        split_tf(put_item(a, put_u32(b, put_item(c, put_u32(d, put_item(e, put_u32(f, r)))))), put_item(u, put_u32(v, put_item(w, put_u32(x, s)))), tails(True{}, True{}, True{} <> put_item(a, put_u32(b, put_item(c, put_u32(d, put_item(e, put_u32(f, r)))))), False{} <> put_item(u, put_u32(v, put_item(w, put_u32(x, s)))), ok)))
    case Three{+a, +b, +c, +d, +e, +f} Three{+u, +v, +w, +x, +y, +z}:
      three_load_inj(a, b, c, d, e, f, u, v, w, x, y, z, r, s, tails(True{}, True{}, put_item(a, put_u32(b, put_item(c, put_u32(d, put_item(e, put_u32(f, r)))))), put_item(u, put_u32(v, put_item(w, put_u32(x, put_item(y, put_u32(z, s)))))), tails(True{}, True{}, True{} <> put_item(a, put_u32(b, put_item(c, put_u32(d, put_item(e, put_u32(f, r)))))), True{} <> put_item(u, put_u32(v, put_item(w, put_u32(x, put_item(y, put_u32(z, s)))))), ok)))

def put_cell(k: Cell, r: Bits()) -> Bits():
  match k:
    case Belt{a, b, c}:
      True{} <> put_load(a, put_u32(b, put_nat(c, r)))
    case Smelt{a, b, c, d, e}:
      False{} <> True{} <> put_nat(a, put_nat(b, put_nat(c, put_u32(d, put_nat(e, r)))))
    case Still{}:
      False{} <> False{} <> r

def belt_cell_inj(+a: Load, +b: U32, +c: Nat, +u: Load, +v: U32, +w: Nat,
  +r: Bits(), +s: Bits(), +e0: {put_load(a, put_u32(b, put_nat(c, r))) == put_load(u, put_u32(v, put_nat(w, s))) : Bits()}) ->
    Same(Cell, Belt{a, b, c}, Belt{u, v, w}, r, s):
  +p0 = {load_inj(a, u, put_u32(b, put_nat(c, r)), put_u32(v, put_nat(w, s)), e0) :
    Same(Load, a, u, put_u32(b, put_nat(c, r)), put_u32(v, put_nat(w, s)))}
  +e1 = {snd({a == u : Load}, {put_u32(b, put_nat(c, r)) == put_u32(v, put_nat(w, s)) : Bits()}, p0) : {put_u32(b, put_nat(c, r)) == put_u32(v, put_nat(w, s)) : Bits()}}
  +p1 = {u32_inj(b, v, put_nat(c, r), put_nat(w, s), e1) :
    Same(U32, b, v, put_nat(c, r), put_nat(w, s))}
  +e2 = {snd({b == v : U32}, {put_nat(c, r) == put_nat(w, s) : Bits()}, p1) : {put_nat(c, r) == put_nat(w, s) : Bits()}}
  +p2 = {nat_inj(c, w, r, s, e2) :
    Same(Nat, c, w, r, s)}
  +e3 = {snd({c == w : Nat}, {r == s : Bits()}, p2) : {r == s : Bits()}}
  ((
    %fst({a == u : Load}, {put_u32(b, put_nat(c, r)) == put_u32(v, put_nat(w, s)) : Bits()}, p0) : {Belt{a, b, c} == Belt{_, v, w} : Cell};
    %fst({b == v : U32}, {put_nat(c, r) == put_nat(w, s) : Bits()}, p1) : {Belt{a, b, c} == Belt{a, _, w} : Cell};
    %fst({c == w : Nat}, {r == s : Bits()}, p2) : {Belt{a, b, c} == Belt{a, b, _} : Cell};
    {==}), e3)

def smelt_cell_inj(+a: Nat, +b: Nat, +c: Nat, +d: U32, +e: Nat, +u: Nat, +v: Nat, +w: Nat, +x: U32, +y: Nat,
  +r: Bits(), +s: Bits(), +e0: {put_nat(a, put_nat(b, put_nat(c, put_u32(d, put_nat(e, r))))) == put_nat(u, put_nat(v, put_nat(w, put_u32(x, put_nat(y, s))))) : Bits()}) ->
    Same(Cell, Smelt{a, b, c, d, e}, Smelt{u, v, w, x, y}, r, s):
  +p0 = {nat_inj(a, u, put_nat(b, put_nat(c, put_u32(d, put_nat(e, r)))), put_nat(v, put_nat(w, put_u32(x, put_nat(y, s)))), e0) :
    Same(Nat, a, u, put_nat(b, put_nat(c, put_u32(d, put_nat(e, r)))), put_nat(v, put_nat(w, put_u32(x, put_nat(y, s)))))}
  +e1 = {snd({a == u : Nat}, {put_nat(b, put_nat(c, put_u32(d, put_nat(e, r)))) == put_nat(v, put_nat(w, put_u32(x, put_nat(y, s)))) : Bits()}, p0) : {put_nat(b, put_nat(c, put_u32(d, put_nat(e, r)))) == put_nat(v, put_nat(w, put_u32(x, put_nat(y, s)))) : Bits()}}
  +p1 = {nat_inj(b, v, put_nat(c, put_u32(d, put_nat(e, r))), put_nat(w, put_u32(x, put_nat(y, s))), e1) :
    Same(Nat, b, v, put_nat(c, put_u32(d, put_nat(e, r))), put_nat(w, put_u32(x, put_nat(y, s))))}
  +e2 = {snd({b == v : Nat}, {put_nat(c, put_u32(d, put_nat(e, r))) == put_nat(w, put_u32(x, put_nat(y, s))) : Bits()}, p1) : {put_nat(c, put_u32(d, put_nat(e, r))) == put_nat(w, put_u32(x, put_nat(y, s))) : Bits()}}
  +p2 = {nat_inj(c, w, put_u32(d, put_nat(e, r)), put_u32(x, put_nat(y, s)), e2) :
    Same(Nat, c, w, put_u32(d, put_nat(e, r)), put_u32(x, put_nat(y, s)))}
  +e3 = {snd({c == w : Nat}, {put_u32(d, put_nat(e, r)) == put_u32(x, put_nat(y, s)) : Bits()}, p2) : {put_u32(d, put_nat(e, r)) == put_u32(x, put_nat(y, s)) : Bits()}}
  +p3 = {u32_inj(d, x, put_nat(e, r), put_nat(y, s), e3) :
    Same(U32, d, x, put_nat(e, r), put_nat(y, s))}
  +e4 = {snd({d == x : U32}, {put_nat(e, r) == put_nat(y, s) : Bits()}, p3) : {put_nat(e, r) == put_nat(y, s) : Bits()}}
  +p4 = {nat_inj(e, y, r, s, e4) :
    Same(Nat, e, y, r, s)}
  +e5 = {snd({e == y : Nat}, {r == s : Bits()}, p4) : {r == s : Bits()}}
  ((
    %fst({a == u : Nat}, {put_nat(b, put_nat(c, put_u32(d, put_nat(e, r)))) == put_nat(v, put_nat(w, put_u32(x, put_nat(y, s)))) : Bits()}, p0) : {Smelt{a, b, c, d, e} == Smelt{_, v, w, x, y} : Cell};
    %fst({b == v : Nat}, {put_nat(c, put_u32(d, put_nat(e, r))) == put_nat(w, put_u32(x, put_nat(y, s))) : Bits()}, p1) : {Smelt{a, b, c, d, e} == Smelt{a, _, w, x, y} : Cell};
    %fst({c == w : Nat}, {put_u32(d, put_nat(e, r)) == put_u32(x, put_nat(y, s)) : Bits()}, p2) : {Smelt{a, b, c, d, e} == Smelt{a, b, _, x, y} : Cell};
    %fst({d == x : U32}, {put_nat(e, r) == put_nat(y, s) : Bits()}, p3) : {Smelt{a, b, c, d, e} == Smelt{a, b, c, _, y} : Cell};
    %fst({e == y : Nat}, {r == s : Bits()}, p4) : {Smelt{a, b, c, d, e} == Smelt{a, b, c, d, _} : Cell};
    {==}), e5)

def cell_inj(k: Cell, l: Cell, +r: Bits(), +s: Bits(), +ok: {put_cell(k, r) == put_cell(l, s) : Bits()}) ->
    Same(Cell, k, l, r, s):
  match k l:
    case Belt{+a, +b, +c} Belt{+u, +v, +w}:
      belt_cell_inj(a, b, c, u, v, w, r, s, tails(True{}, True{}, put_load(a, put_u32(b, put_nat(c, r))), put_load(u, put_u32(v, put_nat(w, s))), ok))
    case Belt{+a, +b, +c} Smelt{+u, +v, +w, +x, +y}:
      Empty.absurd(Same(Cell, Belt{a, b, c}, Smelt{u, v, w, x, y}, r, s),
        split_tf(put_load(a, put_u32(b, put_nat(c, r))), True{} <> put_nat(u, put_nat(v, put_nat(w, put_u32(x, put_nat(y, s))))), ok))
    case Belt{+a, +b, +c} Still{}:
      Empty.absurd(Same(Cell, Belt{a, b, c}, Still{}, r, s),
        split_tf(put_load(a, put_u32(b, put_nat(c, r))), False{} <> s, ok))
    case Smelt{+a, +b, +c, +d, +e} Belt{+u, +v, +w}:
      Empty.absurd(Same(Cell, Smelt{a, b, c, d, e}, Belt{u, v, w}, r, s),
        split_ft(True{} <> put_nat(a, put_nat(b, put_nat(c, put_u32(d, put_nat(e, r))))), put_load(u, put_u32(v, put_nat(w, s))), ok))
    case Smelt{+a, +b, +c, +d, +e} Smelt{+u, +v, +w, +x, +y}:
      smelt_cell_inj(a, b, c, d, e, u, v, w, x, y, r, s, tails(True{}, True{}, put_nat(a, put_nat(b, put_nat(c, put_u32(d, put_nat(e, r))))), put_nat(u, put_nat(v, put_nat(w, put_u32(x, put_nat(y, s))))), tails(False{}, False{}, True{} <> put_nat(a, put_nat(b, put_nat(c, put_u32(d, put_nat(e, r))))), True{} <> put_nat(u, put_nat(v, put_nat(w, put_u32(x, put_nat(y, s))))), ok)))
    case Smelt{+a, +b, +c, +d, +e} Still{}:
      Empty.absurd(Same(Cell, Smelt{a, b, c, d, e}, Still{}, r, s),
        split_tf(put_nat(a, put_nat(b, put_nat(c, put_u32(d, put_nat(e, r))))), s, tails(False{}, False{}, True{} <> put_nat(a, put_nat(b, put_nat(c, put_u32(d, put_nat(e, r))))), False{} <> s, ok)))
    case Still{} Belt{+u, +v, +w}:
      Empty.absurd(Same(Cell, Still{}, Belt{u, v, w}, r, s),
        split_ft(False{} <> r, put_load(u, put_u32(v, put_nat(w, s))), ok))
    case Still{} Smelt{+u, +v, +w, +x, +y}:
      Empty.absurd(Same(Cell, Still{}, Smelt{u, v, w, x, y}, r, s),
        split_ft(r, put_nat(u, put_nat(v, put_nat(w, put_u32(x, put_nat(y, s))))), tails(False{}, False{}, False{} <> r, True{} <> put_nat(u, put_nat(v, put_nat(w, put_u32(x, put_nat(y, s))))), ok)))
    case Still{} Still{}:
      ({==}, tails(False{}, False{}, r, s, tails(False{}, False{}, False{} <> r, False{} <> s, ok)))

def put_cells(k: +List<Cell>, r: Bits()) -> Bits():
  match k:
    case Nil{}:
      False{} <> r
    case Con{a, b}:
      True{} <> put_cell(a, put_cells(b, r))

def con_cells_inj(+a: Cell, +b: +List<Cell>, +u: Cell, +v: +List<Cell>,
  +r: Bits(), +s: Bits(), +e0: {put_cell(a, put_cells(b, r)) == put_cell(u, put_cells(v, s)) : Bits()},
  last: {put_cells(b, r) == put_cells(v, s) : Bits()} -> Same(+List<Cell>, b, v, r, s)) ->
    Same(+List<Cell>, Con{a, b}, Con{u, v}, r, s):
  +p0 = {cell_inj(a, u, put_cells(b, r), put_cells(v, s), e0) :
    Same(Cell, a, u, put_cells(b, r), put_cells(v, s))}
  +e1 = {snd({a == u : Cell}, {put_cells(b, r) == put_cells(v, s) : Bits()}, p0) : {put_cells(b, r) == put_cells(v, s) : Bits()}}
  +p1 = {last(e1) :
    Same(+List<Cell>, b, v, r, s)}
  +e2 = {snd({b == v : +List<Cell>}, {r == s : Bits()}, p1) : {r == s : Bits()}}
  ((
    %fst({a == u : Cell}, {put_cells(b, r) == put_cells(v, s) : Bits()}, p0) : {Con{a, b} == Con{_, v} : +List<Cell>};
    %fst({b == v : +List<Cell>}, {r == s : Bits()}, p1) : {Con{a, b} == Con{a, _} : +List<Cell>};
    {==}), e2)

def cells_inj(k: +List<Cell>, l: +List<Cell>, +r: Bits(), +s: Bits(), +ok: {put_cells(k, r) == put_cells(l, s) : Bits()}) ->
    Same(+List<Cell>, k, l, r, s):
  match k l:
    case Nil{} Nil{}:
      ({==}, tails(False{}, False{}, r, s, ok))
    case Nil{} Con{+u, +v}:
      Empty.absurd(Same(+List<Cell>, Nil{}, Con{u, v}, r, s),
        split_ft(r, put_cell(u, put_cells(v, s)), ok))
    case Con{+a, +b} Nil{}:
      Empty.absurd(Same(+List<Cell>, Con{a, b}, Nil{}, r, s),
        split_tf(put_cell(a, put_cells(b, r)), s, ok))
    case Con{+a, +b} Con{+u, +v}:
      con_cells_inj(a, b, u, v, r, s, tails(True{}, True{}, put_cell(a, put_cells(b, r)), put_cell(u, put_cells(v, s)), ok), x => cells_inj(b, v, r, s, x))

def put_nats(k: +List<Nat>, r: Bits()) -> Bits():
  match k:
    case Nil{}:
      False{} <> r
    case Con{a, b}:
      True{} <> put_nat(a, put_nats(b, r))

def con_nats_inj(+a: Nat, +b: +List<Nat>, +u: Nat, +v: +List<Nat>,
  +r: Bits(), +s: Bits(), +e0: {put_nat(a, put_nats(b, r)) == put_nat(u, put_nats(v, s)) : Bits()},
  last: {put_nats(b, r) == put_nats(v, s) : Bits()} -> Same(+List<Nat>, b, v, r, s)) ->
    Same(+List<Nat>, Con{a, b}, Con{u, v}, r, s):
  +p0 = {nat_inj(a, u, put_nats(b, r), put_nats(v, s), e0) :
    Same(Nat, a, u, put_nats(b, r), put_nats(v, s))}
  +e1 = {snd({a == u : Nat}, {put_nats(b, r) == put_nats(v, s) : Bits()}, p0) : {put_nats(b, r) == put_nats(v, s) : Bits()}}
  +p1 = {last(e1) :
    Same(+List<Nat>, b, v, r, s)}
  +e2 = {snd({b == v : +List<Nat>}, {r == s : Bits()}, p1) : {r == s : Bits()}}
  ((
    %fst({a == u : Nat}, {put_nats(b, r) == put_nats(v, s) : Bits()}, p0) : {Con{a, b} == Con{_, v} : +List<Nat>};
    %fst({b == v : +List<Nat>}, {r == s : Bits()}, p1) : {Con{a, b} == Con{a, _} : +List<Nat>};
    {==}), e2)

def nats_inj(k: +List<Nat>, l: +List<Nat>, +r: Bits(), +s: Bits(), +ok: {put_nats(k, r) == put_nats(l, s) : Bits()}) ->
    Same(+List<Nat>, k, l, r, s):
  match k l:
    case Nil{} Nil{}:
      ({==}, tails(False{}, False{}, r, s, ok))
    case Nil{} Con{+u, +v}:
      Empty.absurd(Same(+List<Nat>, Nil{}, Con{u, v}, r, s),
        split_ft(r, put_nat(u, put_nats(v, s)), ok))
    case Con{+a, +b} Nil{}:
      Empty.absurd(Same(+List<Nat>, Con{a, b}, Nil{}, r, s),
        split_tf(put_nat(a, put_nats(b, r)), s, ok))
    case Con{+a, +b} Con{+u, +v}:
      con_nats_inj(a, b, u, v, r, s, tails(True{}, True{}, put_nat(a, put_nats(b, r)), put_nat(u, put_nats(v, s)), ok), x => nats_inj(b, v, r, s, x))

def put_state(k: State, r: Bits()) -> Bits():
  match k:
    case State{a, b, c, d, e, f}:
      put_cells(a, put_nats(b, put_nat(c, put_nat(d, put_nat(e, put_bool(f, r))))))

def state_state_inj(+a: +List<Cell>, +b: +List<Nat>, +c: Nat, +d: Nat, +e: Nat, +f: Bool, +u: +List<Cell>, +v: +List<Nat>, +w: Nat, +x: Nat, +y: Nat, +z: Bool,
  +r: Bits(), +s: Bits(), +e0: {put_cells(a, put_nats(b, put_nat(c, put_nat(d, put_nat(e, put_bool(f, r)))))) == put_cells(u, put_nats(v, put_nat(w, put_nat(x, put_nat(y, put_bool(z, s)))))) : Bits()}) ->
    Same(State, State{a, b, c, d, e, f}, State{u, v, w, x, y, z}, r, s):
  +p0 = {cells_inj(a, u, put_nats(b, put_nat(c, put_nat(d, put_nat(e, put_bool(f, r))))), put_nats(v, put_nat(w, put_nat(x, put_nat(y, put_bool(z, s))))), e0) :
    Same(+List<Cell>, a, u, put_nats(b, put_nat(c, put_nat(d, put_nat(e, put_bool(f, r))))), put_nats(v, put_nat(w, put_nat(x, put_nat(y, put_bool(z, s))))))}
  +e1 = {snd({a == u : +List<Cell>}, {put_nats(b, put_nat(c, put_nat(d, put_nat(e, put_bool(f, r))))) == put_nats(v, put_nat(w, put_nat(x, put_nat(y, put_bool(z, s))))) : Bits()}, p0) : {put_nats(b, put_nat(c, put_nat(d, put_nat(e, put_bool(f, r))))) == put_nats(v, put_nat(w, put_nat(x, put_nat(y, put_bool(z, s))))) : Bits()}}
  +p1 = {nats_inj(b, v, put_nat(c, put_nat(d, put_nat(e, put_bool(f, r)))), put_nat(w, put_nat(x, put_nat(y, put_bool(z, s)))), e1) :
    Same(+List<Nat>, b, v, put_nat(c, put_nat(d, put_nat(e, put_bool(f, r)))), put_nat(w, put_nat(x, put_nat(y, put_bool(z, s)))))}
  +e2 = {snd({b == v : +List<Nat>}, {put_nat(c, put_nat(d, put_nat(e, put_bool(f, r)))) == put_nat(w, put_nat(x, put_nat(y, put_bool(z, s)))) : Bits()}, p1) : {put_nat(c, put_nat(d, put_nat(e, put_bool(f, r)))) == put_nat(w, put_nat(x, put_nat(y, put_bool(z, s)))) : Bits()}}
  +p2 = {nat_inj(c, w, put_nat(d, put_nat(e, put_bool(f, r))), put_nat(x, put_nat(y, put_bool(z, s))), e2) :
    Same(Nat, c, w, put_nat(d, put_nat(e, put_bool(f, r))), put_nat(x, put_nat(y, put_bool(z, s))))}
  +e3 = {snd({c == w : Nat}, {put_nat(d, put_nat(e, put_bool(f, r))) == put_nat(x, put_nat(y, put_bool(z, s))) : Bits()}, p2) : {put_nat(d, put_nat(e, put_bool(f, r))) == put_nat(x, put_nat(y, put_bool(z, s))) : Bits()}}
  +p3 = {nat_inj(d, x, put_nat(e, put_bool(f, r)), put_nat(y, put_bool(z, s)), e3) :
    Same(Nat, d, x, put_nat(e, put_bool(f, r)), put_nat(y, put_bool(z, s)))}
  +e4 = {snd({d == x : Nat}, {put_nat(e, put_bool(f, r)) == put_nat(y, put_bool(z, s)) : Bits()}, p3) : {put_nat(e, put_bool(f, r)) == put_nat(y, put_bool(z, s)) : Bits()}}
  +p4 = {nat_inj(e, y, put_bool(f, r), put_bool(z, s), e4) :
    Same(Nat, e, y, put_bool(f, r), put_bool(z, s))}
  +e5 = {snd({e == y : Nat}, {put_bool(f, r) == put_bool(z, s) : Bits()}, p4) : {put_bool(f, r) == put_bool(z, s) : Bits()}}
  +p5 = {bool_inj(f, z, r, s, e5) :
    Same(Bool, f, z, r, s)}
  +e6 = {snd({f == z : Bool}, {r == s : Bits()}, p5) : {r == s : Bits()}}
  ((
    %fst({a == u : +List<Cell>}, {put_nats(b, put_nat(c, put_nat(d, put_nat(e, put_bool(f, r))))) == put_nats(v, put_nat(w, put_nat(x, put_nat(y, put_bool(z, s))))) : Bits()}, p0) : {State{a, b, c, d, e, f} == State{_, v, w, x, y, z} : State};
    %fst({b == v : +List<Nat>}, {put_nat(c, put_nat(d, put_nat(e, put_bool(f, r)))) == put_nat(w, put_nat(x, put_nat(y, put_bool(z, s)))) : Bits()}, p1) : {State{a, b, c, d, e, f} == State{a, _, w, x, y, z} : State};
    %fst({c == w : Nat}, {put_nat(d, put_nat(e, put_bool(f, r))) == put_nat(x, put_nat(y, put_bool(z, s))) : Bits()}, p2) : {State{a, b, c, d, e, f} == State{a, b, _, x, y, z} : State};
    %fst({d == x : Nat}, {put_nat(e, put_bool(f, r)) == put_nat(y, put_bool(z, s)) : Bits()}, p3) : {State{a, b, c, d, e, f} == State{a, b, c, _, y, z} : State};
    %fst({e == y : Nat}, {put_bool(f, r) == put_bool(z, s) : Bits()}, p4) : {State{a, b, c, d, e, f} == State{a, b, c, d, _, z} : State};
    %fst({f == z : Bool}, {r == s : Bits()}, p5) : {State{a, b, c, d, e, f} == State{a, b, c, d, e, _} : State};
    {==}), e6)

def state_inj(k: State, l: State, +r: Bits(), +s: Bits(), +ok: {put_state(k, r) == put_state(l, s) : Bits()}) ->
    Same(State, k, l, r, s):
  match k l:
    case State{+a, +b, +c, +d, +e, +f} State{+u, +v, +w, +x, +y, +z}:
      state_state_inj(a, b, c, d, e, f, u, v, w, x, y, z, r, s, ok)

# How long the bits can get. chain: c more than b, which is at most d.
def chain(+c: Nat, +a: Nat, +b: Nat, +d: Nat, x: I.covers(a, Nat.add(c, b)), y: I.covers(b, d)) ->
    I.covers(a, Nat.add(c, d)):
  Rep.le_trans(a, Nat.add(c, b), Nat.add(c, d), x, I.combine(c, c, b, d, Rep.le_refl(c), y))

def item_len(k: Item, +r: Bits()) -> I.covers(blen(put_item(k, r)), 2n+blen(r)):
  match k:
    case Coal{}:
      Rep.le_refl(blen(r))
    case Sand{}:
      Rep.le_refl(blen(r))
    case Silicon{}:
      I.grow(blen(r), blen(r), Rep.le_refl(blen(r)))

def word_len(n: Nat, w: Word(n), +r: Bits()) -> I.covers(blen(put_word(n, w, r)), Nat.add(n, blen(r))):
  match n:
    case 0n:
      Rep.le_refl(blen(r))
    case 1n+p:
      match w:
        case WCon{b, t}:
          word_len(p, t, r)

def u32_len(x: U32, +r: Bits()) -> I.covers(blen(put_u32(x, r)), 32n+blen(r)):
  match x:
    case U32{w}:
      word_len(32n, w, r)

def nat_len(n: Nat, +top: Nat, +r: Bits(), le: I.covers(n, top)) ->
    I.covers(blen(put_nat(n, r)), 1n+Nat.add(top, blen(r))):
  match n:
    case 0n:
      I.prepend(blen(r), top, blen(r), Rep.le_refl(blen(r)))
    case 1n+p:
      match top:
        case 0n:
          match le:
        case 1n++t:
          nat_len(p, t, r, le)

# One item and its position.
def spot_len(+k: Item, +x: U32, +r: Bits(), +d: Nat, le: I.covers(blen(r), d)) ->
    I.covers(blen(put_item(k, put_u32(x, r))), 34n+d):
  chain(2n, blen(put_item(k, put_u32(x, r))), blen(put_u32(x, r)), 32n+d, item_len(k, put_u32(x, r)),
    chain(32n, blen(put_u32(x, r)), blen(r), d, u32_len(x, r), le))

def load_len(k: Load, +r: Bits()) -> I.covers(blen(put_load(k, r)), 104n+blen(r)):
  match k:
    case Empty{}:
      I.prepend(blen(r), 102n, blen(r), Rep.le_refl(blen(r)))
    case One{+a, +p}:
      Rep.le_trans(blen(put_item(a, put_u32(p, r))), 34n+blen(r), 102n+blen(r),
        spot_len(a, p, r, blen(r), Rep.le_refl(blen(r))),
        I.prepend(blen(r), 68n, blen(r), Rep.le_refl(blen(r))))
    case Two{+a, +p, +b, +q}:
      Rep.le_trans(blen(put_item(a, put_u32(p, put_item(b, put_u32(q, r))))), 68n+blen(r), 102n+blen(r),
        spot_len(a, p, put_item(b, put_u32(q, r)), 34n+blen(r), spot_len(b, q, r, blen(r), Rep.le_refl(blen(r)))),
        I.prepend(blen(r), 34n, blen(r), Rep.le_refl(blen(r))))
    case Three{+a, +p, +b, +q, +c, +u}:
      spot_len(a, p, put_item(b, put_u32(q, put_item(c, put_u32(u, r)))), 68n+blen(r),
        spot_len(b, q, put_item(c, put_u32(u, r)), 34n+blen(r), spot_len(c, u, r, blen(r), Rep.le_refl(blen(r)))))

def cell_len(c: Cell, +r: Bits(), ok: Fine(c)) -> I.covers(blen(put_cell(c, r)), 198n+blen(r)):
  match c:
    case Belt{+load, +low, +nap}:
      (p, rest) = ok
      (l, z) = rest
      chain(104n, blen(put_load(load, put_u32(low, put_nat(nap, r)))), blen(put_u32(low, put_nat(nap, r))),
        93n+blen(r), load_len(load, put_u32(low, put_nat(nap, r))),
        chain(32n, blen(put_u32(low, put_nat(nap, r))), blen(put_nat(nap, r)), 61n+blen(r),
          u32_len(low, put_nat(nap, r)), nat_len(nap, 60n, r, z)))
    case Smelt{+coal, +sand, +made, +progress, +turn}:
      (x, r1) = ok
      (y, r2) = r1
      (z, r3) = r2
      (p, t) = r3
      Rep.le_trans(blen(put_nat(coal, put_nat(sand, put_nat(made, put_u32(progress, put_nat(turn, r)))))),
        73n+blen(r), 196n+blen(r),
        chain(11n, blen(put_nat(coal, put_nat(sand, put_nat(made, put_u32(progress, put_nat(turn, r)))))),
          blen(put_nat(sand, put_nat(made, put_u32(progress, put_nat(turn, r))))), 62n+blen(r),
          nat_len(coal, 10n, put_nat(sand, put_nat(made, put_u32(progress, put_nat(turn, r)))), x),
          chain(11n, blen(put_nat(sand, put_nat(made, put_u32(progress, put_nat(turn, r))))),
            blen(put_nat(made, put_u32(progress, put_nat(turn, r)))), 51n+blen(r),
            nat_len(sand, 10n, put_nat(made, put_u32(progress, put_nat(turn, r))), y),
            chain(11n, blen(put_nat(made, put_u32(progress, put_nat(turn, r)))),
              blen(put_u32(progress, put_nat(turn, r))), 40n+blen(r),
              nat_len(made, 10n, put_u32(progress, put_nat(turn, r)), z),
              chain(32n, blen(put_u32(progress, put_nat(turn, r))), blen(put_nat(turn, r)), 8n+blen(r),
                u32_len(progress, put_nat(turn, r)), nat_len(turn, 7n, r, t))))),
        I.prepend(blen(r), 123n, blen(r), Rep.le_refl(blen(r))))
    case Still{}:
      I.prepend(blen(r), 196n, blen(r), Rep.le_refl(blen(r)))

def cells_len(n: Nat, cells: +List<Cell>, +r: Bits(), +d: Nat, ok: Good(n, cells), le: I.covers(blen(r), d)) ->
    I.covers(blen(put_cells(cells, r)), Nat.add(Nat.mul(n, 199n), 1n+d)):
  match n cells:
    case 0n Nil{}:
      le
    case 0n Con{h, t}:
      match ok:
    case 1n+p Nil{}:
      match ok:
    case 1n++p Con{+h, +t}:
      (fine, rest) = ok
      chain(198n, blen(put_cell(h, put_cells(t, r))), blen(put_cells(t, r)), Nat.add(Nat.mul(p, 199n), 1n+d),
        cell_len(h, put_cells(t, r), fine), cells_len(p, t, r, d, rest, le))

def nats_len(l: Nat, xs: +List<Nat>, +n: Nat, +r: Bits(), +d: Nat, short: I.covers(len(xs), l), ok: Listed(n, xs),
  le: I.covers(blen(r), d)) -> I.covers(blen(put_nats(xs, r)), Nat.add(Nat.mul(l, 1n+n), 1n+d)):
  match l xs:
    case 0n Nil{}:
      le
    case 0n Con{h, t}:
      match short:
    case 1n++q Nil{}:
      I.prepend(1n+blen(r), Nat.mul(1n+q, 1n+n), 1n+d, le)
    case 1n++q Con{+h, +t}:
      (x, rest) = ok
      %Equal.sym(Nat, Nat.add(Nat.add(n, Nat.mul(q, 1n+n)), 1n+d), Nat.add(n, Nat.add(Nat.mul(q, 1n+n), 1n+d)),
        A.add_assoc(n, Nat.mul(q, 1n+n), 1n+d)) : I.covers(blen(put_nat(h, put_nats(t, r))), _)
      Rep.le_trans(blen(put_nat(h, put_nats(t, r))), 1n+Nat.add(h, blen(put_nats(t, r))),
        Nat.add(n, Nat.add(Nat.mul(q, 1n+n), 1n+d)), nat_len(h, h, put_nats(t, r), Rep.le_refl(h)),
        I.combine(1n+h, n, blen(put_nats(t, r)), Nat.add(Nat.mul(q, 1n+n), 1n+d), x,
          nats_len(q, t, n, r, d, short, rest, le)))

# Bits enough for any state with n parts and feed caps a and b.
def width(+n: Nat, a: Nat, b: Nat) -> Nat:
  Nat.add(Nat.mul(n, 199n), 1n+Nat.add(Nat.mul(n, 1n+n), 1n+(1n+Nat.add(a, 1n+Nat.add(b, 6n)))))

def state_len(s: State, +n: Nat, +a: Nat, +b: Nat, ok: Steady(n, a, b, s)) ->
    I.covers(blen(put_state(s, Nil{})), width(n, a, b)):
  match s:
    case State{+cells, +order, +coal, +sand, +clock, +fault}:
      (good, r1) = ok
      (l, r2) = r1
      (room, r3) = r2
      (x, r4) = r3
      (y, z) = r4
      cells_len(n, cells, put_nats(order, put_nat(coal, put_nat(sand, put_nat(clock, [fault])))),
        Nat.add(Nat.mul(n, 1n+n), 1n+(1n+Nat.add(a, 1n+Nat.add(b, 6n)))), good,
        nats_len(n, order, n, put_nat(coal, put_nat(sand, put_nat(clock, [fault]))), 1n+Nat.add(a, 1n+Nat.add(b, 6n)),
          pending_le(naps(cells), 0n, len(order), n, room), l,
          chain(1n+a, blen(put_nat(coal, put_nat(sand, put_nat(clock, [fault])))),
            blen(put_nat(sand, put_nat(clock, [fault]))), 1n+Nat.add(b, 6n),
            nat_len(coal, a, put_nat(sand, put_nat(clock, [fault])), x),
            chain(1n+b, blen(put_nat(sand, put_nat(clock, [fault]))), blen(put_nat(clock, [fault])), 6n,
              nat_len(sand, b, put_nat(clock, [fault]), y), nat_len(clock, 4n, [fault], z)))))

# Bits as a number, below a leading one.
def number(b: Bits()) -> Nat:
  match b:
    case Nil{}:
      1n
    case Con{False{}, t}:
      Nat.double(number(t))
    case Con{True{}, t}:
      1n+Nat.double(number(t))

def double_twice(+n: Nat) -> {Nat.double(n) == Nat.add(n, n) : Nat}:
  match n:
    case 0n:
      {==}
    case 1n++p:
      %Equal.sym(Nat, Nat.add(p, 1n+p), 1n+Nat.add(p, p), A.add_succ(p, p)) : {2n+Nat.double(p) == 1n+_ : Nat}
      Equal.cong(Nat, Nat, n => 2n+n, Nat.double(p), Nat.add(p, p), double_twice(p))

def double_le(a: Nat, b: Nat, x: I.covers(a, b)) -> I.covers(Nat.double(a), Nat.double(b)):
  match a b:
    case 0n b:
      Unit{}
    case 1n+p 0n:
      match x:
    case 1n+p 1n+q:
      double_le(p, q, x)

def number_below(b: Bits()) -> I.covers(1n+number(b), Rep.pow2(1n+blen(b))):
  match b:
    case Nil{}:
      Unit{}
    case Con{False{}, +t}:
      %double_twice(Rep.pow2(1n+blen(t))) : I.covers(1n+Nat.double(number(t)), _)
      Rep.le_trans(1n+Nat.double(number(t)), 2n+Nat.double(number(t)), Nat.double(Rep.pow2(1n+blen(t))),
        I.grow(Nat.double(number(t)), Nat.double(number(t)), Rep.le_refl(Nat.double(number(t)))),
        double_le(1n+number(t), Rep.pow2(1n+blen(t)), number_below(t)))
    case Con{True{}, +t}:
      %double_twice(Rep.pow2(1n+blen(t))) : I.covers(2n+Nat.double(number(t)), _)
      double_le(1n+number(t), Rep.pow2(1n+blen(t)), number_below(t))

def double_inj(a: Nat, b: Nat, e: {Nat.double(a) == Nat.double(b) : Nat}) -> {a == b : Nat}:
  match a b:
    case 0n 0n:
      {==}
    case 0n 1n+q:
      Empty.absurd({0n == 1n+q : Nat}, A.zero_succ(1n+Nat.double(q), e))
    case 1n+p 0n:
      Empty.absurd({1n+p == 0n : Nat}, A.succ_zero(1n+Nat.double(p), e))
    case 1n+p 1n+q:
      Equal.cong(Nat, Nat, n => 1n+n, p, q, double_inj(p, q, A.succ_inj(Nat.double(p), Nat.double(q),
        A.succ_inj(1n+Nat.double(p), 1n+Nat.double(q), e))))

def odd_even(a: Nat, b: Nat, e: {1n+Nat.double(a) == Nat.double(b) : Nat}) -> Empty:
  match a b:
    case a 0n:
      A.succ_zero(Nat.double(a), e)
    case 0n 1n+q:
      A.zero_succ(Nat.double(q), A.succ_inj(0n, 1n+Nat.double(q), e))
    case 1n+p 1n+q:
      odd_even(p, q, A.succ_inj(1n+Nat.double(p), Nat.double(q), A.succ_inj(2n+Nat.double(p), 1n+Nat.double(q), e)))

def double_pos(a: Nat, x: I.covers(1n, a), e: {0n == Nat.double(a) : Nat}) -> Empty:
  match a:
    case 0n:
      match x:
    case 1n+p:
      A.zero_succ(1n+Nat.double(p), e)

def number_pos(b: Bits()) -> I.covers(1n, number(b)):
  match b:
    case Nil{}:
      Unit{}
    case Con{False{}, +t}:
      Rep.le_trans(1n, 2n, Nat.double(number(t)), Unit{}, double_le(1n, number(t), number_pos(t)))
    case Con{True{}, t}:
      Unit{}

def number_inj(a: Bits(), b: Bits(), e: {number(a) == number(b) : Nat}) -> {a == b : Bits()}:
  match a b:
    case Nil{} Nil{}:
      {==}
    case Nil{} Con{False{}, +t}:
      Empty.absurd({Nil{} == False{} <> t : Bits()}, odd_even(0n, number(t), e))
    case Nil{} Con{True{}, +t}:
      Empty.absurd({Nil{} == True{} <> t : Bits()},
        double_pos(number(t), number_pos(t), A.succ_inj(0n, Nat.double(number(t)), e)))
    case Con{False{}, +s} Nil{}:
      Empty.absurd({False{} <> s == Nil{} : Bits()},
        odd_even(0n, number(s), Equal.sym(Nat, Nat.double(number(s)), 1n, e)))
    case Con{True{}, +s} Nil{}:
      Empty.absurd({True{} <> s == Nil{} : Bits()}, double_pos(number(s), number_pos(s),
        Equal.sym(Nat, Nat.double(number(s)), 0n, A.succ_inj(Nat.double(number(s)), 0n, e))))
    case Con{False{}, +s} Con{False{}, +t}:
      Equal.cong(Bits(), Bits(), x => False{} <> x, s, t, number_inj(s, t, double_inj(number(s), number(t), e)))
    case Con{True{}, +s} Con{True{}, +t}:
      Equal.cong(Bits(), Bits(), x => True{} <> x, s, t, number_inj(s, t, double_inj(number(s), number(t),
        A.succ_inj(Nat.double(number(s)), Nat.double(number(t)), e))))
    case Con{False{}, +s} Con{True{}, +t}:
      Empty.absurd({False{} <> s == True{} <> t : Bits()},
        odd_even(number(t), number(s), Equal.sym(Nat, Nat.double(number(s)), 1n+Nat.double(number(t)), e)))
    case Con{True{}, +s} Con{False{}, +t}:
      Empty.absurd({True{} <> s == False{} <> t : Bits()}, odd_even(number(s), number(t), e))

def pow2_mono(a: Nat, b: Nat, x: I.covers(a, b)) -> I.covers(Rep.pow2(a), Rep.pow2(b)):
  match a b:
    case 0n 0n:
      Unit{}
    case 0n 1n++q:
      I.prepend(1n, Rep.pow2(q), Rep.pow2(q), pow2_mono(0n, q, Unit{}))
    case 1n+p 0n:
      match x:
    case 1n++p 1n++q:
      +le = {pow2_mono(p, q, x) : I.covers(Rep.pow2(p), Rep.pow2(q))}
      I.combine(Rep.pow2(p), Rep.pow2(q), Rep.pow2(p), Rep.pow2(q), le, le)

# ---- What Repeat and Service ask for ----

def state_of(x: Live) -> State:
  match x:
    case Live{m, s}:
      s

def code(j: Job, x: Live) -> Nat:
  number(put_state(state_of(x), Nil{}))

def machine_bits(+m: Machine) -> Nat:
  1n+width(size(m), coal_top(m), sand_top(m))

# Reachable states of j are fewer than 2^bits(j).
def bits(+j: Job) -> Nat:
  machine_bits(compile(j))

def bound(+j: Job) -> Nat:
  Rep.pow2(bits(j))

law coded:
  for +j: Job
  for +x: Live
  for ok: Safe(j, x)
  I.covers(1n+code(j, x), bound(j))

def coded(j, x, ok):
  match x:
    case Live{+m, +s}:
      (same, steady) = ok
      %same : I.covers(1n+number(put_state(s, Nil{})), Rep.pow2(machine_bits(_)))
      Rep.le_trans(1n+number(put_state(s, Nil{})), Rep.pow2(1n+blen(put_state(s, Nil{}))), Rep.pow2(machine_bits(m)),
        number_below(put_state(s, Nil{})),
        pow2_mono(1n+blen(put_state(s, Nil{})), machine_bits(m),
          state_len(s, size(m), coal_top(m), sand_top(m), steady)))

def live_eq(-m: Machine, -k: Machine, -s: State, -t: State, a: {m == k : Machine}, b: {s == t : State}) ->
    {Live{m, s} == Live{k, t} : Live}:
  %a : {Live{m, s} == Live{_, t} : Live}
  %b : {Live{m, s} == Live{m, _} : Live}
  {==}

law code_inj:
  for +j: Job
  for +x: Live
  for +y: Live
  for a: Safe(j, x)
  for b: Safe(j, y)
  for e: {code(j, x) == code(j, y) : Nat}
  {x == y : Live}

def code_inj(j, x, y, a, b, e):
  match x y:
    case Live{+m, +s} Live{+k, +t}:
      (ma, sa) = a
      (mb, sb) = b
      live_eq(m, k, s, t, Equal.trans(Machine, m, compile(j), k, ma, Equal.sym(Machine, k, compile(j), mb)),
        fst({s == t : State}, {Nil{} == Nil{} : Bits()},
          state_inj(s, t, Nil{}, Nil{}, number_inj(put_state(s, Nil{}), put_state(t, Nil{}), e))))

law state_complete:
  for +x: State
  for y: State
  for e: {x == y : State}
  {same_state(x, y) == True{} : Bool}

def state_complete(x, y, e):
  %e : {same_state(x, _) == True{} : Bool}
  state_same(x)

law live_complete:
  for +x: Live
  for y: Live
  for e: {x == y : Live}
  {same_live(x, y) == True{} : Bool}

def live_complete(x, y, e):
  %e : {same_live(x, _) == True{} : Bool}
  live_same(x)

# Whether n copies of j's layout, each fed as j says, meet r for ever.
def serves(+j: Job, r: Rate.Request, +n: Nat) -> Type:
  Service.serves(~Live, ~step, ~silicon, ~coal, ~sand, r, init(j), n)

# The first tick a state comes back, and the least period from there. It takes
# time linear in both: short for Nominal, over 10^8 ticks for some Float runs.
def repeat(+j: Job) -> Rep.cycle(~Live, ~step, init(j)):
  Rep.first_repeat(~Live, ~step, ~same_live, ~(x => y => +e => live_sound(x, y, e)),
    ~(+x => y => e => live_complete(x, y, e)), ~Job, ~code, ~Safe, ~(+j => bound(j)),
    ~(+j => x => ok => step_safe(j, x, ok)), ~(+j => +x => ok => coded(j, x, ok)),
    ~(+j => +x => +y => a => b => e => code_inj(j, x, y, a, b, e)), ~(+j => bits(j)),
    ~(+j => Rep.le_refl(bound(j))), j, init(j), init_safe(j))

# Always answers, by finding the repeat.
def decide(+j: Job, r: Rate.Request, +n: Nat) -> serves(j, r, n) | (serves(j, r, n) -> Empty):
  Service.decide_from(~Live, ~step, ~silicon, ~coal, ~sand, ~beat, ~beats, r, init(j), n, repeat(j))

# n prints sharing one supply equally: what each of them is fed. Service feeds
# every copy in full, so a job for n copies needs its request split this way.
def share(r: Rate.Rate, k: Nat) -> Rate.Rate:
  match r:
    case Rate.Rate{n, +p}:
      Rate.Rate{n, Nat.add(p, Nat.mul(k, 1n+p))}

# extra is the number of copies beyond the first.
def split(q: Rate.Request, +extra: Nat) -> Rate.Request:
  match q:
    case Rate.Request{w, c, s}:
      Rate.Request{share(w, extra), share(c, extra), share(s, extra)}
