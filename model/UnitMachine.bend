import Base
import ./AnySupply.bend as S
import ./Machine.bend as M

# One unit factory with its inlets, one tick at a time. The numbers and rules
# are those of UNITS.md; tests/unit-traces.mjs compares this with the game.
#
# The print: a factory for one unit, and for each item it takes a conveyor of
# its own that faces the factory and is fed from behind, from outside.
#
# A tick, in this order:
# 1. Each inlet brings one item or none. If its conveyor has a gap it takes one
#    of the items that wait. At most five go on waiting.
# 2. The conveyors that update before the factory move.
# 3. The factory works, or a finished unit moves out.
# 4. The other conveyors move.
# Which conveyors come first can change from tick to tick: the order is first that in
# which the blocks were built, but a conveyor that was empty for a second sleeps, and
# joins at the end when it wakes (BuildingComp.java:655-672; the last block takes the
# place it left, EntityGroup.java). So any order in any tick is allowed here.

# ---- The conveyor ----
#
# What an item has to go to the end, in 1/200 of a tile, the first item first.
# A conveyor moves 7 of these a tick (Blocks.java:2073, speed 0.035), items keep
# 80 apart (Conveyor.java, itemSpace 0.4) and at most three fit.
type Belt is Data:
  B0{}
  B1{p: Nat}
  B2{p: Nat, q: Nat}
  B3{p: Nat, q: Nat, r: Nat}

# The factory's stock of the item, and the belt.
type Side is Data:
  Side{stock: Nat, belt: Belt}

def count(b: Belt) -> Nat:
  match b:
    case B0{}:
      0n
    case B1{p}:
      1n
    case B2{p, q}:
      2n
    case B3{p, q, r}:
      3n

# Is there room for an item at the start?
def gap(b: Belt) -> Bool:
  match b:
    case B0{}:
      True{}
    case B1{p}:
      Nat.is_le(p, 120n)
    case B2{p, q}:
      Nat.is_le(q, 120n)
    case B3{p, q, r}:
      False{}

def push(b: Belt) -> Belt:
  match b:
    case B0{}:
      B1{200n}
    case B1{p}:
      B2{p, 200n}
    case B2{p, q}:
      B3{p, q, 200n}
    case B3{p, q, r}:
      B3{p, q, r}

def on(p: Nat) -> Nat:
  Nat.sub(p, 7n)

# Behind an item that has u to go.
def after(p: Nat, u: Nat) -> Nat:
  Nat.max(Nat.sub(p, 7n), Nat.add(80n, u))

# goes: the first item has reached the end and the factory takes it.
def moved(goes: Bool, stock: Nat, b: Belt) -> Side:
  match goes:
    case True{}:
      match b:
        case B0{}:
          Side{stock, B0{}}
        case B1{p}:
          Side{1n+stock, B0{}}
        case B2{p, q}:
          Side{1n+stock, B1{on(q)}}
        case B3{p, +q, r}:
          Side{1n+stock, B2{on(q), after(r, on(q))}}
    case False{}:
      match b:
        case B0{}:
          Side{stock, B0{}}
        case B1{p}:
          Side{stock, B1{on(p)}}
        case B2{+p, q}:
          Side{stock, B2{on(p), after(q, on(p))}}
        case B3{+p, +q, r}:
          Side{stock, B3{on(p), after(q, on(p)), after(r, after(q, on(p)))}}

def first(b: Belt) -> Nat:
  match b:
    case B0{}:
      200n
    case B1{p}:
      p
    case B2{p, q}:
      p
    case B3{p, q, r}:
      p

def goes(room: Nat, stock: Nat, b: Belt) -> Bool:
  Nat.is_le(first(b), 7n) && Nat.is_lt(stock, room)

# yes: does it update now?
def move(yes: Bool, +room: Nat, s: Side) -> Side:
  match yes:
    case True{}:
      match s:
        case Side{+stock, +b}:
          moved(goes(room, stock, b), stock, b)
    case False{}:
      s

# ---- An inlet ----
#
# early: for each tick from now on, does the conveyor update before the factory? need: what one unit takes.
# room: what the factory holds at most. level: the items that wait outside.
type Lane is Data:
  Lane{early: +List<Bool>, need: Nat, room: Nat, side: Side, level: Nat}

def stock_of(s: Side) -> Nat:
  match s:
    case Side{stock, b}:
      stock

def belt_of(s: Side) -> Belt:
  match s:
    case Side{stock, b}:
      b

def level_of(l: Lane) -> Nat:
  match l:
    case Lane{early, need, room, side, level}:
      level

def pushed(s: Side) -> Side:
  match s:
    case Side{stock, b}:
      Side{stock, push(b)}

# full: five wait or more.
def capped(full: Bool, level: Nat) -> Nat:
  match full:
    case True{}:
      5n
    case False{}:
      level

def loaded(take: Bool, +early: +List<Bool>, need: Nat, +room: Nat, side: Side, +level: Nat) -> Lane:
  match take:
    case True{}:
      Lane{early, need, room, move(S.head_bool(early), room, pushed(side)), capped(Nat.is_le(5n, Nat.sub(level, 1n)), Nat.sub(level, 1n))}
    case False{}:
      Lane{early, need, room, move(S.head_bool(early), room, side), capped(Nat.is_le(5n, level), level)}

def takes(b: Belt, level: Nat) -> Bool:
  gap(b) && Nat.is_le(1n, level)

# Steps 1 and 2.
def begin(+came: Bool, l: Lane) -> Lane:
  match l:
    case Lane{early, need, room, +side, +level}:
      loaded(takes(belt_of(side), Nat.add(M.ones(came), level)), early, need, room, side, Nat.add(M.ones(came), level))

# made: the factory finishes a unit and takes the items for it.
def used(made: Bool, need: Nat, s: Side) -> Side:
  match made:
    case True{}:
      match s:
        case Side{stock, b}:
          Side{Nat.sub(stock, need), b}
    case False{}:
      s

# Steps 3 and 4 for one inlet.
def end(made: Bool, l: Lane) -> Lane:
  match l:
    case Lane{+early, +need, +room, side, level}:
      Lane{S.tail_bool(early), need, room, move(Bool.not(S.head_bool(early)), room, used(made, need, side)), level}

def begin_all(ls: +List<Lane>, +cs: +List<Bool>) -> +List<Lane>:
  match ls:
    case Nil{}:
      Nil{}
    case Con{l, rest}:
      begin(S.head_bool(cs), l) <> begin_all(rest, S.tail_bool(cs))

def end_all(ls: +List<Lane>, +made: Bool) -> +List<Lane>:
  match ls:
    case Nil{}:
      Nil{}
    case Con{l, rest}:
      end(made, l) <> end_all(rest, made)

def has(l: Lane) -> Bool:
  match l:
    case Lane{early, need, room, side, level}:
      Nat.is_le(need, stock_of(side))

def stocked(ls: +List<Lane>) -> Bool:
  match ls:
    case Nil{}:
      True{}
    case Con{l, rest}:
      has(l) && stocked(rest)

# ---- The factory ----
#
# phase: the ticks it has worked on this unit, then the ticks the finished unit
# has moved. time: what the unit takes. The unit leaves 18 ticks later, the exit
# being free.
type Print is Data:
  Print{phase: Nat, lanes: +List<Lane>}

# works: is it past its time (a unit moves out), or are all items there?
def works(+time: Nat, phase: Nat, ls: +List<Lane>) -> Bool:
  Nat.is_le(time, phase) || stocked(ls)

def made(works: Bool, time: Nat, phase: Nat) -> Bool:
  works && Nat.is_eq(1n+phase, time)

def leaves(works: Bool, time: Nat, phase: Nat) -> Bool:
  works && Nat.is_eq(1n+phase, Nat.add(18n, time))

def turned(works: Bool, leaves: Bool, phase: Nat) -> Nat:
  match works:
    case False{}:
      phase
    case True{}:
      match leaves:
        case True{}:
          0n
        case False{}:
          1n+phase

def lanes_of(p: Print) -> +List<Lane>:
  match p:
    case Print{phase, ls}:
      ls

def ready(+time: Nat, h: S.Haul, p: Print) -> Bool:
  match p:
    case Print{phase, ls}:
      works(time, phase, begin_all(ls, S.brings_of(h)))

def step(+time: Nat, +h: S.Haul, +p: Print) -> Print:
  match p:
    case Print{+phase, +ls}:
      Print{turned(works(time, phase, begin_all(ls, S.brings_of(h))), leaves(works(time, phase, begin_all(ls, S.brings_of(h))), time, phase), phase),
        end_all(begin_all(ls, S.brings_of(h)), made(works(time, phase, begin_all(ls, S.brings_of(h))), time, phase))}

# The units that leave in the coming tick.
def out(+time: Nat, +h: S.Haul, +p: Print) -> Nat:
  match p:
    case Print{+phase, ls}:
      M.ones(leaves(works(time, phase, begin_all(ls, S.brings_of(h))), time, phase))

# ---- Over many ticks, in the words of AnySupply ----

def left(w: +List<S.Haul>, +time: Nat, +p: Print) -> Nat:
  match w:
    case Nil{}:
      0n
    case Con{+h, rest}:
      Nat.add(out(time, h, p), left(rest, time, step(time, h, p)))

def levels(ls: +List<Lane>) -> +List<Nat>:
  match ls:
    case Nil{}:
      Nil{}
    case Con{l, rest}:
      level_of(l) <> levels(rest)

def look(+i: Nat, h: S.Haul, p: Print) -> S.Seen:
  S.Seen{S.nth_bool(S.brings_of(h), i), Nat.is_le(5n, S.nth_nat(levels(lanes_of(p)), i))}

# What inlet i sees of the arrivals.
def seen(w: +List<S.Haul>, +i: Nat, +time: Nat, +p: Print) -> +List<S.Seen>:
  match w:
    case Nil{}:
      Nil{}
    case Con{+h, rest}:
      look(i, h, step(time, h, p)) <> seen(rest, i, time, step(time, h, p))
