import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Cycle.bend as C
import ./Game.bend as Game
import ./Law.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate
import ./Service.bend as Service
import ./Timing.bend as T

# Who can hand which item to whom, for ever.
#
# A certificate marks for every block of the site (and for every lane of a
# junction) which items may ever stand there, and whether silicon that is
# there is stuck: it never leaves the print. `closed` checks, on the design
# alone, that no handover of the tick model leads out of the marks.

# ---- Marks ----

# stuck: silicon that stands here never leaves the print.
type Kinds is Data:
  Kinds{coal: Bool, sand: Bool, silicon: Bool, stuck: Bool}

# One entry per direction for a junction; any other block uses the first.
type Mark is Data:
  Mark{e: Kinds, n: Kinds, w: Kinds, s: Kinds}

def imp(a: Bool, b: Bool) -> Bool:
  match a:
    case True{}:
      b
    case False{}:
      True{}

def slot(m: Mark, d: Game.Rot) -> Kinds:
  match m:
    case Mark{e, n, w, s}:
      match d:
        case Game.East{}:
          e
        case Game.North{}:
          n
        case Game.West{}:
          w
        case Game.South{}:
          s

def main_of(m: Mark) -> Kinds:
  slot(m, Game.East{})

def allow(k: Kinds, item: M.Item) -> Bool:
  match k:
    case Kinds{coal, sand, silicon, stuck}:
      match item:
        case M.Coal{}:
          coal
        case M.Sand{}:
          sand
        case M.Silicon{}:
          silicon

def stuck_of(k: Kinds) -> Bool:
  match k:
    case Kinds{coal, sand, silicon, stuck}:
      stuck

# 1 for silicon that may still leave, 0 for anything else.
def worth(k: Kinds, item: M.Item) -> Nat:
  match item:
    case M.Silicon{}:
      M.ones(Bool.not(stuck_of(k)))
    case o:
      0n

# The item may stand here, and does not get unstuck: c is its worth where it comes from.
def land(+k: Kinds, +item: M.Item, c: Nat) -> Bool:
  allow(k, item) && Nat.is_le(worth(k, item), c)

def mark_at(ms: +List<Mark>, i: Maybe<&2, Nat>) -> Maybe<&2, Mark>:
  match i:
    case None{}:
      None{}
    case Some{k}:
      List.get(&2, Mark, ms, k)

# ---- What a block refuses, whatever it holds ----

def enters(e: M.Exit, armored: Bool, belt: Bool) -> Bool:
  match e:
    case M.Into{k, +side}:
      Bool.not(armored) || (belt || Bool.not(side))
    case o:
      False{}

def raw(item: M.Item) -> Bool:
  match item:
    case M.Silicon{}:
      False{}
    case o:
      True{}

# Whether the block can take the item from f, moving in dir, in some state. Gates are not asked:
# they hold nothing. Nor is the outside's sink, which takes everything.
def admits(part: Maybe<&2, B.Part>, dir: Game.Rot, +f: B.From, item: M.Item) -> Bool:
  match part:
    case Some{B.Track{speed, armored, rot, front, aligned}}:
      enters(M.meet(0n, dir, rot), armored, B.belt_of(f))
    case Some{B.Oven{powered, gain, full, near}}:
      raw(item)
    case Some{B.Hub{near}}:
      True{}
    case Some{B.Cross{near}}:
      B.is_some(B.pick4(near, dir))
    case Some{B.Span{phase, powered, to, open, near}}:
      B.link_of(f) || B.not_ahead(to, dir)
    case Some{B.Stack{dock, front, near}}:
      B.loads(dock) && Bool.not(B.is_place(front, B.index_of(f)))
    case o:
      False{}

# ---- One handover ----

def lane_of(part: Maybe<&2, B.Part>, dir: Game.Rot) -> Game.Rot:
  match part:
    case Some{B.Cross{near}}:
      dir
    case o:
      Game.East{}

def lands(m: Maybe<&2, Mark>, lane: Game.Rot, item: M.Item, c: Nat) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{m}:
      land(slot(m, lane), item, c)

# A sorter or gate: ahead, to the right and to the left.
def gate_ways(kind: B.Valve, straight: Bool, a: Bool, b: Bool, c: Bool) -> Bool:
  match kind:
    case B.Over{}:
      a && (b && c)
    case B.Under{}:
      a && (b && c)
    case o:
      match straight:
        case True{}:
          a
        case False{}:
          b && c

# Wherever an item handed to `to` can come to stand, through at most two sorters or gates, it
# lands on a mark. The arguments are those of Blocks.hand.
def spill(fuel: Nat, +parts: +List<B.Part>, +ms: +List<Mark>, +to: Maybe<&2, Nat>, part: Maybe<&2, B.Part>,
  +dir: Game.Rot, +f: B.From, +item: M.Item, +c: Nat) -> Bool:
  match fuel:
    case 0n:
      True{}
    case 1n++p:
      match part:
        case Some{B.Gate{+kind, set, +near}}:
          gate_ways(kind, B.straight(kind, set, item),
            spill(p, parts, ms, B.pick4(near, dir), B.part_at(parts, B.pick4(near, dir)), dir, B.onward(to, kind, f),
              item, c),
            spill(p, parts, ms, B.pick4(near, B.right(dir)), B.part_at(parts, B.pick4(near, B.right(dir))),
              B.right(dir), B.onward(to, kind, f), item, c),
            spill(p, parts, ms, B.pick4(near, B.left(dir)), B.part_at(parts, B.pick4(near, B.left(dir))),
              B.left(dir), B.onward(to, kind, f), item, c))
        case Some{B.Sink{}}:
          (raw(item) || Nat.is_le(1n, c)) && lands(mark_at(ms, to), Game.East{}, item, c)
        case +o:
          Bool.not(admits(o, dir, f, item)) || lands(mark_at(ms, to), lane_of(o, dir), item, c)

# ---- What a block can hand on ----

def flow1(+parts: +List<B.Part>, +ms: +List<Mark>, +k: Kinds, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From,
  +item: M.Item) -> Bool:
  spill(3n, parts, ms, to, B.part_at(parts, to), dir, f, item, worth(k, item))

def per(k: Kinds, coal: Bool, sand: Bool, silicon: Bool) -> Bool:
  match k:
    case Kinds{kc, ks, ksi, stuck}:
      imp(kc, coal) && (imp(ks, sand) && imp(ksi, silicon))

# Every item that may stand at k can be handed to `to`.
def flow(+parts: +List<B.Part>, +ms: +List<Mark>, +k: Kinds, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From) ->
    Bool:
  per(k, flow1(parts, ms, k, to, dir, f, M.Coal{}), flow1(parts, ms, k, to, dir, f, M.Sand{}),
    flow1(parts, ms, k, to, dir, f, M.Silicon{}))

def around(ways: +List<B.Way>, +open: B.Sides, +parts: +List<B.Part>, +ms: +List<Mark>, +k: Kinds, +f: B.From) ->
    Bool:
  match ways:
    case Nil{}:
      True{}
    case Con{B.Way{to, +dir}, rest}:
      imp(B.bit(open, dir), flow(parts, ms, k, Some{to}, dir, f)) && around(rest, open, parts, ms, k, f)

# A smelter with this mark can craft: it has power and both ingredients can come.
def fed(powered: Bool, +k: Kinds) -> Bool:
  powered && (allow(k, M.Coal{}) && allow(k, M.Sand{}))

# A plastanium conveyor hands its whole stack to the next.
def shunt(k: Kinds, front: Maybe<&2, Mark>) -> Bool:
  match front:
    case None{}:
      True{}
    case Some{+m}:
      +a = k
      per(a, land(main_of(m), M.Coal{}, worth(a, M.Coal{})), land(main_of(m), M.Sand{}, worth(a, M.Sand{})),
        land(main_of(m), M.Silicon{}, worth(a, M.Silicon{})))

# A smelter hands out nothing but its silicon.
def output(k: Kinds) -> Kinds:
  match k:
    case Kinds{coal, sand, silicon, stuck}:
      Kinds{False{}, False{}, silicon, stuck}

# The block at i hands nothing to where it is not marked.
def sends(+parts: +List<B.Part>, +ms: +List<Mark>, +i: Nat, p: B.Part, +m: Mark) -> Bool:
  match p:
    case B.Track{speed, armored, rot, front, aligned}:
      flow(parts, ms, main_of(m), front, rot, B.From{i, True{}, False{}, False{}, False{}, False{}})
    case B.Oven{powered, gain, full, near}:
      imp(fed(powered, main_of(m)), allow(main_of(m), M.Silicon{})) &&
        around(near, B.all_sides(), parts, ms, output(main_of(m)), B.plain(i))
    case B.Hub{near}:
      around(near, B.all_sides(), parts, ms, main_of(m), B.plain(i))
    case B.Cross{+near}:
      flow(parts, ms, slot(m, Game.East{}), B.pick4(near, Game.East{}), Game.East{}, B.plain(i)) &&
        (flow(parts, ms, slot(m, Game.North{}), B.pick4(near, Game.North{}), Game.North{}, B.plain(i)) &&
        (flow(parts, ms, slot(m, Game.West{}), B.pick4(near, Game.West{}), Game.West{}, B.plain(i)) &&
        flow(parts, ms, slot(m, Game.South{}), B.pick4(near, Game.South{}), Game.South{}, B.plain(i))))
    case B.Span{phase, powered, to, open, near}:
      match to:
        case Some{B.Way{k, d}}:
          flow(parts, ms, main_of(m), Some{k}, d, B.linked(i))
        case None{}:
          around(near, open, parts, ms, main_of(m), B.plain(i))
    case B.Stack{+dock, front, near}:
      imp(B.unloads(dock), around(near, B.all_sides(), parts, ms, main_of(m), B.plain(i))) &&
        (B.unloads(dock) || shunt(main_of(m), mark_at(ms, front)))
    case o:
      True{}

def all_send(ps: +List<B.Part>, ks: +List<Mark>, +i: Nat, +parts: +List<B.Part>, +ms: +List<Mark>) -> Bool:
  match ps ks:
    case Nil{} Nil{}:
      True{}
    case Con{p, r} Con{m, s}:
      sends(parts, ms, i, p, m) && all_send(r, s, 1n+i, parts, ms)
    case _ _:
      False{}

def feeds_in(fs: +List<B.Feed>, +parts: +List<B.Part>, +ms: +List<Mark>) -> Bool:
  match fs:
    case Nil{}:
      True{}
    case Con{B.Feed{+entry, dir, back, item, rate}, rest}:
      spill(3n, parts, ms, entry, B.part_at(parts, entry), dir, B.supply(back), item, 0n) && feeds_in(rest, parts, ms)

# ---- What stands in a cell ----

def is_oven(p: B.Part) -> Bool:
  match p:
    case B.Oven{powered, gain, full, near}:
      True{}
    case o:
      False{}

# Nominal timing: a craft is 40 ticks of 1.
def timed(p: B.Part) -> Bool:
  match p:
    case B.Oven{powered, gain, full, near}:
      U32.is_eq(gain, 1) && U32.is_eq(full, 40)
    case o:
      False{}

# p is one of the numbers below n.
def seated(n: Nat, +p: U32) -> Bool:
  match n:
    case 0n:
      False{}
    case 1n++m:
      U32.is_eq(p, U32.from_nat(m)) || seated(m, p)

def held_ok(k: Kinds, item: Maybe<&2, M.Item>) -> Bool:
  match item:
    case None{}:
      True{}
    case Some{i}:
      allow(k, i)

def load_ok(+k: Kinds, l: M.Load) -> Bool:
  match l:
    case M.Empty{}:
      True{}
    case M.One{a, p}:
      allow(k, a)
    case M.Two{a, p, b, q}:
      allow(k, a) && allow(k, b)
    case M.Three{a, p, b, q, c, r}:
      allow(k, a) && (allow(k, b) && allow(k, c))

def queue_ok(+k: Kinds, q: +List<B.Parcel>) -> Bool:
  match q:
    case Nil{}:
      True{}
    case Con{B.Parcel{item, age}, rest}:
      allow(k, item) && queue_ok(k, rest)

def some(n: Nat) -> Bool:
  match n:
    case 0n:
      False{}
    case 1n+p:
      True{}

def store_ok(+k: Kinds, coal: Nat, sand: Nat, silicon: Nat) -> Bool:
  imp(some(coal), allow(k, M.Coal{})) && (imp(some(sand), allow(k, M.Sand{})) &&
    imp(some(silicon), allow(k, M.Silicon{})))

def set_of(p: B.Part) -> Maybe<&2, M.Item>:
  match p:
    case B.Lifter{item, unit, full}:
      item
    case o:
      None{}

def lets(set: Maybe<&2, M.Item>, item: M.Item) -> Bool:
  match set:
    case None{}:
      True{}
    case Some{i}:
      M.same_item(i, item)

# What an unloader can take items from.
def source(p: Maybe<&2, B.Part>) -> Bool:
  match p:
    case Some{B.Oven{powered, gain, full, near}}:
      True{}
    case Some{B.Stack{dock, front, near}}:
      Bool.not(B.loads(dock))
    case o:
      False{}

def drawn(m: Maybe<&2, Mark>, +k: Kinds, +item: M.Item) -> Bool:
  match m:
    case None{}:
      True{}
    case Some{+m}:
      imp(allow(main_of(m), item), land(k, item, worth(main_of(m), item)))

# An unloader at i takes from the neighbour `to` only what it is marked with.
def pulls(+parts: +List<B.Part>, +ms: +List<Mark>, +set: Maybe<&2, M.Item>, +k: Kinds, +to: Nat, +item: M.Item) ->
    Bool:
  imp(lets(set, item) && source(List.get(&2, B.Part, parts, to)), drawn(List.get(&2, Mark, ms, to), k, item))

def partners_ok(ps: +List<B.Partner>, +parts: +List<B.Part>, +ms: +List<Mark>, +i: Nat, +set: Maybe<&2, M.Item>,
  +k: Kinds) -> Bool:
  match ps:
    case Nil{}:
      True{}
    case Con{B.Partner{+to, dir, used}, rest}:
      ((pulls(parts, ms, set, k, to, M.Coal{}) && (pulls(parts, ms, set, k, to, M.Sand{}) &&
        pulls(parts, ms, set, k, to, M.Silicon{}))) && flow(parts, ms, k, Some{to}, dir, B.plain(i))) &&
        partners_ok(rest, parts, ms, i, set, k)

# Everything in the cell is marked.
def hold(+parts: +List<B.Part>, +ms: +List<Mark>, i: Nat, +p: B.Part, +m: Mark, c: B.Cell) -> Bool:
  match c:
    case B.Belt{load, low, nap}:
      Bool.not(is_oven(p)) && load_ok(main_of(m), load)
    case B.Smelt{coal, sand, made, progress, turn}:
      is_oven(p) && (store_ok(main_of(m), coal, sand, made) && imp(timed(p), seated(40n, progress)))
    case B.Held{item, from, gate, age, sand, coal, silicon}:
      held_ok(main_of(m), item)
    case B.Lanes{seen, e, n, w, s}:
      queue_ok(slot(m, Game.East{}), e) && (queue_ok(slot(m, Game.North{}), n) &&
        (queue_ok(slot(m, Game.West{}), w) && queue_ok(slot(m, Game.South{}), s)))
    case B.Stock{sand, coal, silicon, take, turn, buffer, count, had}:
      store_ok(main_of(m), coal, sand, silicon) && queue_ok(main_of(m), buffer)
    case B.Flips{e, n, w, s}:
      True{}
    case B.Lift{timer, last, partners}:
      partners_ok(partners, parts, ms, i, set_of(p), main_of(m))
    case B.Tray{last, count, full, cool, warm, turn}:
      held_ok(main_of(m), last) && (full || Nat.is_eq(count, 0n))
    case B.Still{}:
      True{}

def holds(ps: +List<B.Part>, ks: +List<Mark>, cs: +List<B.Cell>, +i: Nat, +parts: +List<B.Part>,
  +ms: +List<Mark>) -> Bool:
  match ps ks cs:
    case Nil{} Nil{} Nil{}:
      True{}
    case Con{p, r} Con{m, s} Con{c, t}:
      hold(parts, ms, i, p, m, c) && holds(r, s, t, 1n+i, parts, ms)
    case _ _ _:
      False{}

# ---- Weights ----
# A cell weighs 40 for each silicon that may still leave, and what is done of a craft whose
# silicon may leave.

def load_worth(+k: Kinds, l: M.Load) -> Nat:
  match l:
    case M.Empty{}:
      0n
    case M.One{a, p}:
      worth(k, a)
    case M.Two{a, p, b, q}:
      Nat.add(worth(k, a), worth(k, b))
    case M.Three{a, p, b, q, c, r}:
      Nat.add(worth(k, a), Nat.add(worth(k, b), worth(k, c)))

def queue_worth(+k: Kinds, q: +List<B.Parcel>) -> Nat:
  match q:
    case Nil{}:
      0n
    case Con{B.Parcel{item, age}, rest}:
      Nat.add(worth(k, item), queue_worth(k, rest))

def held_worth(k: Kinds, item: Maybe<&2, M.Item>) -> Nat:
  match item:
    case None{}:
      0n
    case Some{i}:
      worth(k, i)

def silicons(+m: Mark, c: B.Cell) -> Nat:
  match c:
    case B.Belt{load, low, nap}:
      load_worth(main_of(m), load)
    case B.Smelt{coal, sand, made, progress, turn}:
      Nat.mul(made, worth(main_of(m), M.Silicon{}))
    case B.Held{item, from, gate, age, sand, coal, silicon}:
      held_worth(main_of(m), item)
    case B.Lanes{seen, e, n, w, s}:
      Nat.add(queue_worth(slot(m, Game.East{}), e), Nat.add(queue_worth(slot(m, Game.North{}), n),
        Nat.add(queue_worth(slot(m, Game.West{}), w), queue_worth(slot(m, Game.South{}), s))))
    case B.Stock{sand, coal, silicon, take, turn, buffer, count, had}:
      Nat.add(Nat.mul(silicon, worth(main_of(m), M.Silicon{})), queue_worth(main_of(m), buffer))
    case B.Tray{last, count, full, cool, warm, turn}:
      Nat.mul(count, held_worth(main_of(m), last))
    case o:
      0n

# A smelter that can craft and whose silicon may leave.
def useful(p: B.Part, m: Mark) -> Bool:
  match p:
    case B.Oven{powered, gain, full, near}:
      +k = main_of(m)
      fed(powered, k) && Bool.not(stuck_of(k))
    case o:
      False{}

def when(b: Bool, n: Nat) -> Nat:
  match b:
    case True{}:
      n
    case False{}:
      0n

def forty_unless(b: Bool) -> Nat:
  match b:
    case True{}:
      1n
    case False{}:
      40n

# What one update of the block can add to its weight.
def pay(+p: B.Part, m: Mark) -> Nat:
  when(useful(p, m), forty_unless(timed(p)))

def progress_of(c: B.Cell) -> Nat:
  match c:
    case B.Smelt{coal, sand, made, progress, turn}:
      U32.to_nat(progress)
    case o:
      0n

def mass(+p: B.Part, +m: Mark, +c: B.Cell) -> Nat:
  Nat.add(Nat.mul(40n, silicons(m, c)), when(useful(p, m) && timed(p), progress_of(c)))

# ---- Booleans ----

def imp_get(a: Bool, -b: Bool, e: M.Yes(imp(a, b)), x: M.Yes(a)) -> M.Yes(b):
  match a:
    case True{}:
      e
    case False{}:
      Empty.absurd(M.Yes(b), M.clash(x))

def imp_mk(a: Bool, -b: Bool, e: M.Yes(b)) -> M.Yes(imp(a, b)):
  match a:
    case True{}:
      e
    case False{}:
      {==}

def or_get(a: Bool, -b: Bool, e: M.Yes(Bool.not(a) || b), x: M.Yes(a)) -> M.Yes(b):
  match a:
    case True{}:
      e
    case False{}:
      Empty.absurd(M.Yes(b), M.clash(x))

def choice(item: M.Item, coal: Bool, sand: Bool, silicon: Bool) -> Bool:
  match item:
    case M.Coal{}:
      coal
    case M.Sand{}:
      sand
    case M.Silicon{}:
      silicon

def per_get(k: Kinds, +item: M.Item, +a: Bool, +b: Bool, +c: Bool, +e: M.Yes(per(k, a, b, c)),
  al: M.Yes(allow(k, item))) -> M.Yes(choice(item, a, b, c)):
  match k:
    case Kinds{+kc, +ks, +ksi, stuck}:
      match item:
        case M.Coal{}:
          imp_get(kc, a, M.left(imp(kc, a), imp(ks, b) && imp(ksi, c), e), al)
        case M.Sand{}:
          imp_get(ks, b, M.left(imp(ks, b), imp(ksi, c), M.right(imp(kc, a), imp(ks, b) && imp(ksi, c), e)), al)
        case M.Silicon{}:
          imp_get(ksi, c, M.right(imp(ks, b), imp(ksi, c), M.right(imp(kc, a), imp(ks, b) && imp(ksi, c), e)), al)

# choice(item, g(coal), g(sand), g(silicon)) is g(item).
def flow_get(+parts: +List<B.Part>, +ms: +List<Mark>, +k: Kinds, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From,
  item: M.Item, +e: M.Yes(flow(parts, ms, k, to, dir, f)), al: M.Yes(allow(k, item))) ->
    M.Yes(flow1(parts, ms, k, to, dir, f, item)):
  match item:
    case M.Coal{}:
      per_get(k, M.Coal{}, flow1(parts, ms, k, to, dir, f, M.Coal{}), flow1(parts, ms, k, to, dir, f, M.Sand{}),
        flow1(parts, ms, k, to, dir, f, M.Silicon{}), e, al)
    case M.Sand{}:
      per_get(k, M.Sand{}, flow1(parts, ms, k, to, dir, f, M.Coal{}), flow1(parts, ms, k, to, dir, f, M.Sand{}),
        flow1(parts, ms, k, to, dir, f, M.Silicon{}), e, al)
    case M.Silicon{}:
      per_get(k, M.Silicon{}, flow1(parts, ms, k, to, dir, f, M.Coal{}), flow1(parts, ms, k, to, dir, f, M.Sand{}),
        flow1(parts, ms, k, to, dir, f, M.Silicon{}), e, al)

# ---- One block among all ----

# The block, its mark and its cell belong together, or there is no such block.
def fits(p: Maybe<&2, B.Part>, m: Maybe<&2, Mark>, c: Maybe<&2, B.Cell>, i: Nat, +parts: +List<B.Part>,
  +ms: +List<Mark>) -> Bool:
  match p m c:
    case None{} None{} None{}:
      True{}
    case Some{p} Some{m} Some{c}:
      hold(parts, ms, i, p, m, c)
    case _ _ _:
      False{}

def fine_at(ps: +List<B.Part>, ks: +List<Mark>, cs: +List<B.Cell>, i: Nat, +j: Nat, +parts: +List<B.Part>,
  +ms: +List<Mark>, +e: M.Yes(holds(ps, ks, cs, j, parts, ms))) ->
    M.Yes(fits(List.get(&2, B.Part, ps, i), List.get(&2, Mark, ks, i), List.get(&2, B.Cell, cs, i), Nat.add(i, j),
      parts, ms)):
  match ps ks cs i:
    case Nil{} Nil{} Nil{} i:
      {==}
    case Con{+p, +r} Con{+m, +s} Con{+c, +t} 0n:
      M.left(hold(parts, ms, j, p, m, c), holds(r, s, t, 1n+j, parts, ms), e)
    case Con{+p, +r} Con{+m, +s} Con{+c, +t} 1n++n:
      %A.add_succ(n, j) : M.Yes(fits(List.get(&2, B.Part, r, n), List.get(&2, Mark, s, n), List.get(&2, B.Cell, t, n),
        _, parts, ms))
      fine_at(r, s, t, n, 1n+j, parts, ms, M.right(hold(parts, ms, j, p, m, c), holds(r, s, t, 1n+j, parts, ms), e))
    case Nil{} Nil{} Con{c, t} i:
      Empty.absurd(M.Yes(fits(None{}, None{}, List.get(&2, B.Cell, Con{c, t}, i), Nat.add(i, j), parts, ms)), M.clash(e))
    case Nil{} Con{m, s} cs i:
      Empty.absurd(M.Yes(fits(None{}, List.get(&2, Mark, Con{m, s}, i), List.get(&2, B.Cell, cs, i), Nat.add(i, j), parts, ms)), M.clash(e))
    case Con{p, r} Nil{} cs i:
      Empty.absurd(M.Yes(fits(List.get(&2, B.Part, Con{p, r}, i), None{}, List.get(&2, B.Cell, cs, i), Nat.add(i, j), parts, ms)), M.clash(e))
    case Con{p, r} Con{m, s} Nil{} i:
      Empty.absurd(M.Yes(fits(List.get(&2, B.Part, Con{p, r}, i), List.get(&2, Mark, Con{m, s}, i), None{}, Nat.add(i, j), parts, ms)), M.clash(e))

# A new cell suits the block that is there.
def suits(p: Maybe<&2, B.Part>, m: Maybe<&2, Mark>, i: Nat, +parts: +List<B.Part>, +ms: +List<Mark>, c: B.Cell) ->
    Bool:
  match p m:
    case Some{p} Some{m}:
      hold(parts, ms, i, p, m, c)
    case _ _:
      True{}

def put_fine(ps: +List<B.Part>, ks: +List<Mark>, cs: +List<B.Cell>, i: Nat, +j: Nat, +parts: +List<B.Part>,
  +ms: +List<Mark>, +x: B.Cell, +e: M.Yes(holds(ps, ks, cs, j, parts, ms)),
  +n: M.Yes(suits(List.get(&2, B.Part, ps, i), List.get(&2, Mark, ks, i), Nat.add(i, j), parts, ms, x))) ->
    M.Yes(holds(ps, ks, List.set(&2, B.Cell, cs, i, x), j, parts, ms)):
  match ps ks cs i:
    case Nil{} Nil{} Nil{} i:
      {==}
    case Con{+p, +r} Con{+m, +s} Con{+c, +t} 0n:
      M.joined(hold(parts, ms, j, p, m, x), holds(r, s, t, 1n+j, parts, ms), n,
        M.right(hold(parts, ms, j, p, m, c), holds(r, s, t, 1n+j, parts, ms), e))
    case Con{+p, +r} Con{+m, +s} Con{+c, +t} 1n++k:
      M.joined(hold(parts, ms, j, p, m, c), holds(r, s, List.set(&2, B.Cell, t, k, x), 1n+j, parts, ms),
        M.left(hold(parts, ms, j, p, m, c), holds(r, s, t, 1n+j, parts, ms), e),
        put_fine(r, s, t, k, 1n+j, parts, ms, x,
          M.right(hold(parts, ms, j, p, m, c), holds(r, s, t, 1n+j, parts, ms), e),
          (%Equal.sym(Nat, Nat.add(k, 1n+j), 1n+Nat.add(k, j), A.add_succ(k, j)) :
            M.Yes(suits(List.get(&2, B.Part, r, k), List.get(&2, Mark, s, k), _, parts, ms, x))
          n)))
    case Nil{} Nil{} Con{c, t} i:
      Empty.absurd(M.Yes(holds(Nil{}, Nil{}, List.set(&2, B.Cell, Con{c, t}, i, x), j, parts, ms)), M.clash(e))
    case Nil{} Con{m, s} cs i:
      Empty.absurd(M.Yes(holds(Nil{}, Con{m, s}, List.set(&2, B.Cell, cs, i, x), j, parts, ms)), M.clash(e))
    case Con{p, r} Nil{} cs i:
      Empty.absurd(M.Yes(holds(Con{p, r}, Nil{}, List.set(&2, B.Cell, cs, i, x), j, parts, ms)), M.clash(e))
    case Con{p, r} Con{m, s} Nil{} i:
      Empty.absurd(M.Yes(holds(Con{p, r}, Con{m, s}, Nil{}, j, parts, ms)), M.clash(e))

# ---- The weight of all cells ----

def new_mass(p: Maybe<&2, B.Part>, m: Maybe<&2, Mark>, c: B.Cell) -> Nat:
  match p m:
    case Some{p} Some{m}:
      mass(p, m, c)
    case _ _:
      0n

def old_mass(p: Maybe<&2, B.Part>, m: Maybe<&2, Mark>, c: Maybe<&2, B.Cell>) -> Nat:
  match c:
    case Some{c}:
      new_mass(p, m, c)
    case None{}:
      0n

# All cells but the one at x, if there is an x.
def weight(ps: +List<B.Part>, ks: +List<Mark>, cs: +List<B.Cell>, x: Maybe<&2, Nat>) -> Nat:
  match ps ks cs:
    case Con{p, r} Con{m, s} Con{c, t}:
      match x:
        case None{}:
          Nat.add(mass(p, m, c), weight(r, s, t, None{}))
        case Some{0n}:
          weight(r, s, t, None{})
        case Some{1n+k}:
          Nat.add(mass(p, m, c), weight(r, s, t, Some{k}))
    case _ _ _:
      0n

def mass_at(+ps: +List<B.Part>, +ks: +List<Mark>, +cs: +List<B.Cell>, +i: Nat) -> Nat:
  old_mass(List.get(&2, B.Part, ps, i), List.get(&2, Mark, ks, i), List.get(&2, B.Cell, cs, i))

def none_mark(p: Maybe<&2, B.Part>, c: Maybe<&2, B.Cell>) -> {0n == Nat.add(old_mass(p, None{}, c), 0n) : Nat}:
  match p c:
    case None{} None{}:
      {==}
    case None{} Some{c}:
      {==}
    case Some{p} None{}:
      {==}
    case Some{p} Some{c}:
      {==}

def none_part(m: Maybe<&2, Mark>, c: Maybe<&2, B.Cell>) -> {0n == Nat.add(old_mass(None{}, m, c), 0n) : Nat}:
  match m c:
    case None{} None{}:
      {==}
    case None{} Some{c}:
      {==}
    case Some{m} None{}:
      {==}
    case Some{m} Some{c}:
      {==}

# all = the one at i + the rest
def weight_split(ps: +List<B.Part>, ks: +List<Mark>, cs: +List<B.Cell>, i: Nat) ->
    {weight(ps, ks, cs, None{}) == Nat.add(mass_at(ps, ks, cs, i), weight(ps, ks, cs, Some{i})) : Nat}:
  match ps ks cs i:
    case Con{p, r} Con{m, s} Con{c, t} 0n:
      {==}
    case Con{+p, +r} Con{+m, +s} Con{+c, +t} 1n++k:
      %Equal.sym(Nat, weight(r, s, t, None{}), Nat.add(mass_at(r, s, t, k), weight(r, s, t, Some{k})),
        weight_split(r, s, t, k)) :
        {Nat.add(mass(p, m, c), _) == Nat.add(mass_at(r, s, t, k), Nat.add(mass(p, m, c), weight(r, s, t, Some{k}))) : Nat}
      A.add_left_comm(mass(p, m, c), mass_at(r, s, t, k), weight(r, s, t, Some{k}))
    case Con{p, r} Con{m, s} Nil{} i:
      {==}
    case Con{+p, +r} Nil{} Nil{} i:
      {==}
    case Con{+p, +r} Nil{} Con{c, t} 0n:
      {==}
    case Con{+p, +r} Nil{} Con{+c, +t} 1n++k:
      none_mark(List.get(&2, B.Part, r, k), List.get(&2, B.Cell, t, k))
    case Nil{} ks Nil{} i:
      {==}
    case Nil{} +ks Con{+c, +t} +i:
      none_part(List.get(&2, Mark, ks, i), List.get(&2, B.Cell, Con{c, t}, i))

def put_rest(ps: +List<B.Part>, ks: +List<Mark>, cs: +List<B.Cell>, i: Nat, +x: B.Cell) ->
    {weight(ps, ks, List.set(&2, B.Cell, cs, i, x), Some{i}) == weight(ps, ks, cs, Some{i}) : Nat}:
  match ps ks cs i:
    case Con{p, r} Con{m, s} Con{c, t} 0n:
      {==}
    case Con{+p, +r} Con{+m, +s} Con{+c, +t} 1n++k:
      Equal.cong(Nat, Nat, z => Nat.add(mass(p, m, c), z), weight(r, s, List.set(&2, B.Cell, t, k, x), Some{k}),
        weight(r, s, t, Some{k}), put_rest(r, s, t, k, x))
    case Con{p, r} Con{m, s} Nil{} i:
      {==}
    case Con{p, r} Nil{} cs i:
      {==}
    case Nil{} ks cs i:
      {==}

def none_new(m: Maybe<&2, Mark>, +x: B.Cell) -> {new_mass(None{}, m, x) == 0n : Nat}:
  match m:
    case None{}:
      {==}
    case Some{m}:
      {==}

def none_new_mark(p: Maybe<&2, B.Part>, +x: B.Cell) -> {new_mass(p, None{}, x) == 0n : Nat}:
  match p:
    case None{}:
      {==}
    case Some{m}:
      {==}

def put_mass(ps: +List<B.Part>, ks: +List<Mark>, cs: +List<B.Cell>, i: Nat, +x: B.Cell) ->
    T.Le(mass_at(ps, ks, List.set(&2, B.Cell, cs, i, x), i),
      new_mass(List.get(&2, B.Part, ps, i), List.get(&2, Mark, ks, i), x)):
  match ps ks cs i:
    case Con{+p, r} Con{+m, s} Con{c, t} 0n:
      A.le_refl(mass(p, m, x))
    case Con{+p, +r} Con{+m, +s} Con{+c, +t} 1n++k:
      put_mass(r, s, t, k, x)
    case +ps +ks Nil{} +i:
      A.zero_le(new_mass(List.get(&2, B.Part, ps, i), List.get(&2, Mark, ks, i), x))
    case Con{+p, r} Nil{} Con{c, t} 0n:
      {==}
    case Con{+p, +r} Nil{} Con{+c, +t} 1n++k:
      put_mass(r, Nil{}, t, k, x)
    case Nil{} +ks Con{+c, +t} 0n:
      A.le_of_eq(new_mass(None{}, List.get(&2, Mark, ks, 0n), x), new_mass(None{}, List.get(&2, Mark, ks, 0n), x), {==})
    case Nil{} Con{+m, +s} Con{+c, +t} 1n++k:
      put_mass(Nil{}, s, t, k, x)
    case Nil{} Nil{} Con{+c, +t} 1n++k:
      put_mass(Nil{}, Nil{}, t, k, x)

# Setting one cell: at most the new cell and the rest.
def put_weight(+ps: +List<B.Part>, +ks: +List<Mark>, +cs: +List<B.Cell>, +i: Nat, +x: B.Cell) ->
    T.Le(weight(ps, ks, List.set(&2, B.Cell, cs, i, x), None{}),
      Nat.add(new_mass(List.get(&2, B.Part, ps, i), List.get(&2, Mark, ks, i), x), weight(ps, ks, cs, Some{i}))):
  +ds = List.set(&2, B.Cell, cs, i, x)
  %Equal.sym(Nat, weight(ps, ks, ds, None{}), Nat.add(mass_at(ps, ks, ds, i), weight(ps, ks, ds, Some{i})),
    weight_split(ps, ks, ds, i)) :
    T.Le(_, Nat.add(new_mass(List.get(&2, B.Part, ps, i), List.get(&2, Mark, ks, i), x), weight(ps, ks, cs, Some{i})))
  %Equal.sym(Nat, weight(ps, ks, ds, Some{i}), weight(ps, ks, cs, Some{i}), put_rest(ps, ks, cs, i, x)) :
    T.Le(Nat.add(mass_at(ps, ks, ds, i), _),
      Nat.add(new_mass(List.get(&2, B.Part, ps, i), List.get(&2, Mark, ks, i), x), weight(ps, ks, cs, Some{i})))
  A.add_le_add_r(mass_at(ps, ks, ds, i), new_mass(List.get(&2, B.Part, ps, i), List.get(&2, Mark, ks, i), x),
    weight(ps, ks, cs, Some{i}), put_mass(ps, ks, cs, i, x))

# new + a <= old + b changes the weight of all cells the same way.
def put_all(+ps: +List<B.Part>, +ks: +List<Mark>, +cs: +List<B.Cell>, +i: Nat, +x: B.Cell, +a: Nat, +b: Nat,
  +h: T.Le(Nat.add(new_mass(List.get(&2, B.Part, ps, i), List.get(&2, Mark, ks, i), x), a),
    Nat.add(mass_at(ps, ks, cs, i), b))) ->
    T.Le(Nat.add(weight(ps, ks, List.set(&2, B.Cell, cs, i, x), None{}), a), Nat.add(weight(ps, ks, cs, None{}), b)):
  %Equal.sym(Nat, weight(ps, ks, cs, None{}), Nat.add(mass_at(ps, ks, cs, i), weight(ps, ks, cs, Some{i})),
    weight_split(ps, ks, cs, i)) :
    T.Le(Nat.add(weight(ps, ks, List.set(&2, B.Cell, cs, i, x), None{}), a), Nat.add(_, b))
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.V{4n}}},
    [T.Claim{T.V{0n}, T.Plus{T.V{5n}, T.V{3n}}}, T.Claim{T.Plus{T.V{5n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{4n}}}],
    [weight(ps, ks, List.set(&2, B.Cell, cs, i, x), None{}), a, mass_at(ps, ks, cs, i), weight(ps, ks, cs, Some{i}), b,
      new_mass(List.get(&2, B.Part, ps, i), List.get(&2, Mark, ks, i), x)],
    (put_weight(ps, ks, cs, i, x), (h, Unit{})), {==})

# The same for all cells but one, if the new cell is at most v heavier.
def put_but(ps: +List<B.Part>, ks: +List<Mark>, cs: +List<B.Cell>, i: Nat, x: Maybe<&2, Nat>, +c: B.Cell, +v: Nat,
  +h: T.Le(new_mass(List.get(&2, B.Part, ps, i), List.get(&2, Mark, ks, i), c), Nat.add(mass_at(ps, ks, cs, i), v))) ->
    T.Le(weight(ps, ks, List.set(&2, B.Cell, cs, i, c), x), Nat.add(weight(ps, ks, cs, x), v)):
  match ps ks cs i x:
    case +ps +ks +cs +i None{}:
      T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}},
        [T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{1n}, T.V{2n}}}],
        [weight(ps, ks, List.set(&2, B.Cell, cs, i, c), None{}), weight(ps, ks, cs, None{}), v],
        (put_all(ps, ks, cs, i, c, 0n, v,
          T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}],
            [new_mass(List.get(&2, B.Part, ps, i), List.get(&2, Mark, ks, i), c), mass_at(ps, ks, cs, i), v],
            (h, Unit{}), {==})), Unit{}), {==})
    case Con{+p, +r} Con{+m, +s} Con{+d, +t} 0n Some{0n}:
      A.le_add_r(weight(r, s, t, None{}), v)
    case Con{+p, +r} Con{+m, +s} Con{+d, +t} 0n Some{1n++k}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.V{1n}}, T.V{3n}}},
        [T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{3n}}}], [mass(p, m, c), weight(r, s, t, Some{k}), mass(p, m, d), v],
        (h, Unit{}), {==})
    case Con{+p, +r} Con{+m, +s} Con{+d, +t} 1n++j Some{0n}:
      put_but(r, s, t, j, None{}, c, v, h)
    case Con{+p, +r} Con{+m, +s} Con{+d, +t} 1n++j Some{1n++k}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{0n}, T.V{2n}}, T.V{3n}}},
        [T.Claim{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}],
        [mass(p, m, d), weight(r, s, List.set(&2, B.Cell, t, j, c), Some{k}), weight(r, s, t, Some{k}), v],
        (put_but(r, s, t, j, Some{k}, c, v, h), Unit{}), {==})
    case Con{p, r} Con{m, s} Nil{} i Some{x}:
      A.zero_le(v)
    case Con{p, r} Nil{} cs i Some{x}:
      A.zero_le(v)
    case Nil{} ks cs i Some{x}:
      A.zero_le(v)

# ---- Work in progress ----

def due_of(p: Maybe<&2, B.Part>, m: Maybe<&2, Mark>) -> Nat:
  match p m:
    case Some{p} Some{m}:
      pay(p, m)
    case _ _:
      0n

# What the updates of these blocks can add.
def tally(xs: +List<Nat>, +parts: +List<B.Part>, +ms: +List<Mark>) -> Nat:
  match xs:
    case Nil{}:
      0n
    case Con{+i, rest}:
      Nat.add(due_of(List.get(&2, B.Part, parts, i), List.get(&2, Mark, ms, i)), tally(rest, parts, ms))

# All cells are marked.
def sane(+parts: +List<B.Part>, +ms: +List<Mark>, w: B.Work) -> Bool:
  match w:
    case B.Work{cells, done, todo, sold, wrong, lost}:
      holds(parts, ms, cells, 0n, parts, ms)

# 40 for each silicon sold, the cells' weight (all but x), and what is still to be updated.
def energy(+parts: +List<B.Part>, +ms: +List<Mark>, x: Maybe<&2, Nat>, w: B.Work) -> Nat:
  match w:
    case B.Work{cells, done, todo, sold, wrong, lost}:
      Nat.add(Nat.mul(40n, sold), Nat.add(weight(parts, ms, cells, x), tally(todo, parts, ms)))

def owing(+parts: +List<B.Part>, +ms: +List<Mark>, w: B.Work) -> Nat:
  match w:
    case B.Work{cells, done, todo, sold, wrong, lost}:
      Nat.add(tally(done, parts, ms), tally(todo, parts, ms))

# From w to v: the cells stay marked, and at most c silicon that may leave was added.
def Step(+parts: +List<B.Part>, +ms: +List<Mark>, +x: Maybe<&2, Nat>, +w: B.Work, +c: Nat, +v: B.Work) -> Data:
  M.Both(M.Yes(sane(parts, ms, v)),
    M.Both(T.Le(energy(parts, ms, x, v), Nat.add(energy(parts, ms, x, w), Nat.mul(40n, c))),
      T.Le(owing(parts, ms, v), owing(parts, ms, w))))

def step_none(+parts: +List<B.Part>, +ms: +List<Mark>, +x: Maybe<&2, Nat>, +w: B.Work, +c: Nat,
  ok: M.Yes(sane(parts, ms, w))) -> Step(parts, ms, x, w, c, w):
  (ok, (A.le_add_r(energy(parts, ms, x, w), Nat.mul(40n, c)), A.le_refl(owing(parts, ms, w))))

def lose_ok(+parts: +List<B.Part>, +ms: +List<Mark>, +x: Maybe<&2, Nat>, w: B.Work, +c: Nat,
  ok: M.Yes(sane(parts, ms, w))) -> Step(parts, ms, x, w, c, B.lose(w)):
  match w:
    case B.Work{+cells, +done, +todo, +sold, +wrong, lost}:
      step_none(parts, ms, x, B.Work{cells, done, todo, sold, wrong, True{}}, c, ok)

def step_then(+parts: +List<B.Part>, +ms: +List<Mark>, +x: Maybe<&2, Nat>, +u: B.Work, +v: B.Work, +w: B.Work,
  +c: Nat, a: Step(parts, ms, x, u, 0n, v), b: Step(parts, ms, x, v, c, w)) -> Step(parts, ms, x, u, c, w):
  (s1, r1) = a
  (e1, o1) = r1
  (s2, r2) = b
  (e2, o2) = r2
  (s2, (T.lin(T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.Times{40n, T.V{3n}}}},
    [T.Claim{T.V{1n}, T.Plus{T.V{2n}, T.K{0n}}}, T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Times{40n, T.V{3n}}}}],
    [energy(parts, ms, x, w), energy(parts, ms, x, v), energy(parts, ms, x, u), c], (e1, (e2, Unit{})), {==}),
    A.le_trans(owing(parts, ms, w), owing(parts, ms, v), owing(parts, ms, u), o2, o1)))

# ---- A block takes an item ----

def Got(+parts: +List<B.Part>, +ms: +List<Mark>, +i: Nat, +p: B.Part, +m: Mark, +c: B.Cell, +n: Nat,
  got: Maybe<&2, B.Cell>) -> Data:
  match got:
    case None{}:
      Unit
    case Some{+d}:
      M.Both(M.Yes(hold(parts, ms, i, p, m, d)), T.Le(mass(p, m, d), Nat.add(mass(p, m, c), Nat.mul(40n, n))))

# A fact, 40 times over.
def times_fact(n: Nat, +h: T.Claim) -> +List<T.Claim>:
  match n:
    case 0n:
      Nil{}
    case 1n+p:
      h <> times_fact(p, h)

def times_hold(n: Nat, +h: T.Claim, +xs: +List<Nat>, +f: T.Holds(h, xs)) -> T.Facts(times_fact(n, h), xs):
  match n:
    case 0n:
      Unit{}
    case 1n+p:
      (f, times_hold(p, h, xs, f))

def forty(+h: T.Claim) -> +List<T.Claim>:
  times_fact(40n, h)

def forty_facts(+h: T.Claim, +xs: +List<Nat>, +f: T.Holds(h, xs)) -> T.Facts(forty(h), xs):
  times_hold(40n, h, xs, f)

def mass_up(+p: B.Part, +m: Mark, +c: B.Cell, +d: B.Cell, +n: Nat, +h: T.Le(silicons(m, d), Nat.add(silicons(m, c), n)),
  +e: {progress_of(c) == progress_of(d) : Nat}) -> T.Le(mass(p, m, d), Nat.add(mass(p, m, c), Nat.mul(40n, n))):
  %e : T.Le(Nat.add(Nat.mul(40n, silicons(m, d)), when(useful(p, m) && timed(p), _)), Nat.add(mass(p, m, c), Nat.mul(40n, n)))
  T.lin(T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.V{1n}}, T.Plus{T.Plus{T.Times{40n, T.V{2n}}, T.V{1n}}, T.Times{40n, T.V{3n}}}},
    forty(T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{3n}}}),
    [silicons(m, d), when(useful(p, m) && timed(p), progress_of(c)), silicons(m, c), n],
    forty_facts(T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{3n}}},
      [silicons(m, d), when(useful(p, m) && timed(p), progress_of(c)), silicons(m, c), n], h), {==})

def queue_add(+k: Kinds, q: +List<B.Parcel>, +item: M.Item, +age: Nat) ->
    {queue_worth(k, B.add(q, item, age)) == Nat.add(queue_worth(k, q), worth(k, item)) : Nat}:
  match q:
    case Nil{}:
      A.add_zero(worth(k, item))
    case Con{B.Parcel{+i, +a}, +rest}:
      %Equal.sym(Nat, Nat.add(Nat.add(worth(k, i), queue_worth(k, rest)), worth(k, item)),
        Nat.add(worth(k, i), Nat.add(queue_worth(k, rest), worth(k, item))),
        A.add_assoc(worth(k, i), queue_worth(k, rest), worth(k, item))) :
        {Nat.add(worth(k, i), queue_worth(k, B.add(rest, item, age))) == _ : Nat}
      Equal.cong(Nat, Nat, z => Nat.add(worth(k, i), z), queue_worth(k, B.add(rest, item, age)),
        Nat.add(queue_worth(k, rest), worth(k, item)), queue_add(k, rest, item, age))

def queue_more(+k: Kinds, q: +List<B.Parcel>, +item: M.Item, +age: Nat, +e: M.Yes(queue_ok(k, q)),
  +a: M.Yes(allow(k, item))) -> M.Yes(queue_ok(k, B.add(q, item, age))):
  match q:
    case Nil{}:
      M.joined(allow(k, item), True{}, a, {==})
    case Con{B.Parcel{+i, +g}, +rest}:
      M.joined(allow(k, i), queue_ok(k, B.add(rest, item, age)), M.left(allow(k, i), queue_ok(k, rest), e),
        queue_more(k, rest, item, age, M.right(allow(k, i), queue_ok(k, rest), e), a))

# Taking adds the item's worth.
def worth_le(+k: Kinds, +item: M.Item, +n: Nat, +l: M.Yes(land(k, item, n))) -> T.Le(worth(k, item), n):
  M.right(allow(k, item), Nat.is_le(worth(k, item), n), l)

def allowed(+k: Kinds, +item: M.Item, +n: Nat, +l: M.Yes(land(k, item, n))) -> M.Yes(allow(k, item)):
  M.left(allow(k, item), Nat.is_le(worth(k, item), n), l)

def belted_ok(+parts: +List<B.Part>, +ms: +List<Mark>, +i: Nat, +p: B.Part, +m: Mark, load: M.Load, +low: U32,
  +nap: Nat, +low2: U32, +item: M.Item, +y: U32, +n: Nat,
  +h: M.Yes(hold(parts, ms, i, p, m, B.Belt{load, low, nap})), +l: M.Yes(land(main_of(m), item, n))) ->
    Got(parts, ms, i, p, m, B.Belt{load, low, nap}, n, B.belted(M.push(load, item, y), low2)):
  match load:
    case M.Empty{}:
      (M.joined(Bool.not(is_oven(p)), allow(main_of(m), item), M.left(Bool.not(is_oven(p)), True{}, h),
        allowed(main_of(m), item, n, l)),
        mass_up(p, m, B.Belt{M.Empty{}, low, nap}, B.Belt{M.One{item, y}, low2, 0n}, n, worth_le(main_of(m), item, n, l), {==}))
    case M.One{+a, +q}:
      +k = main_of(m)
      (M.joined(Bool.not(is_oven(p)), allow(k, a) && allow(k, item), M.left(Bool.not(is_oven(p)), allow(k, a), h),
        M.joined(allow(k, a), allow(k, item), M.right(Bool.not(is_oven(p)), allow(k, a), h), allowed(k, item, n, l))),
        mass_up(p, m, B.Belt{M.One{a, q}, low, nap}, B.Belt{M.Two{a, q, item, y}, low2, 0n}, n,
          A.add_le_add_l(worth(k, a), worth(k, item), n, worth_le(k, item, n, l)), {==}))
    case M.Two{+a, +q, +b, +r}:
      +k = main_of(m)
      (M.joined(Bool.not(is_oven(p)), allow(k, a) && (allow(k, b) && allow(k, item)),
        M.left(Bool.not(is_oven(p)), allow(k, a) && allow(k, b), h),
        M.joined(allow(k, a), allow(k, b) && allow(k, item),
          M.left(allow(k, a), allow(k, b), M.right(Bool.not(is_oven(p)), allow(k, a) && allow(k, b), h)),
          M.joined(allow(k, b), allow(k, item),
            M.right(allow(k, a), allow(k, b), M.right(Bool.not(is_oven(p)), allow(k, a) && allow(k, b), h)),
            allowed(k, item, n, l)))),
        mass_up(p, m, B.Belt{M.Two{a, q, b, r}, low, nap}, B.Belt{M.Three{a, q, b, r, item, y}, low2, 0n}, n,
          T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{3n}}},
            [T.Claim{T.V{2n}, T.V{3n}}], [worth(k, a), worth(k, b), worth(k, item), n],
            (worth_le(k, item, n, l), Unit{}), {==}), {==}))
    case M.Three{a, q, b, r, c, s}:
      Unit{}

def no_yes(-P: Data, e: M.Yes(False{})) -> P:
  Empty.absurd(P, M.clash(e))

def belt_ok(+parts: +List<B.Part>, +ms: +List<Mark>, +i: Nat, +p: B.Part, +m: Mark, free: Bool, may: Bool, +load: M.Load,
  +low: U32, +nap: Nat, +low2: U32, +item: M.Item, +y: U32, +n: Nat,
  +h: M.Yes(hold(parts, ms, i, p, m, B.Belt{load, low, nap})),
  +l: M.Yes(Bool.not(may) || land(main_of(m), item, n))) ->
    Got(parts, ms, i, p, m, B.Belt{load, low, nap}, n, B.belt_in(free && may, load, item, y, low2)):
  match free may:
    case False{} x:
      Unit{}
    case True{} False{}:
      Unit{}
    case True{} True{}:
      belted_ok(parts, ms, i, p, m, load, low, nap, low2, item, y, n, h, l)

def track_ok(+parts: +List<B.Part>, +ms: +List<Mark>, +i: Nat, +p: B.Part, +m: Mark, e: M.Exit, +armored: Bool,
  +belt: Bool, +load: M.Load, +low: U32, +nap: Nat, +item: M.Item, +n: Nat,
  +h: M.Yes(hold(parts, ms, i, p, m, B.Belt{load, low, nap})),
  +l: M.Yes(Bool.not(enters(e, armored, belt)) || land(main_of(m), item, n))) ->
    Got(parts, ms, i, p, m, B.Belt{load, low, nap}, n, B.belt_take(e, armored, belt, load, item, low)):
  match e:
    case M.Into{k, +side}:
      belt_ok(parts, ms, i, p, m, M.open(low, side), Bool.not(armored) || (belt || Bool.not(side)), load, low, nap, low,
        item, M.entry(side), n, h, l)
    case M.Wall{}:
      Unit{}
    case M.Sink{}:
      Unit{}

def guard_ok(+parts: +List<B.Part>, +ms: +List<Mark>, +i: Nat, +p: B.Part, +m: Mark, +c: B.Cell, +n: Nat, free: Bool,
  may: Bool, +d: B.Cell, h: M.Yes(may) -> M.Both(M.Yes(hold(parts, ms, i, p, m, d)), T.Le(mass(p, m, d), Nat.add(mass(p, m, c), Nat.mul(40n, n))))) ->
    Got(parts, ms, i, p, m, c, n, B.guard(free && may, d)):
  match free may:
    case False{} x:
      Unit{}
    case True{} False{}:
      Unit{}
    case True{} True{}:
      h({==})

def guard_all(+parts: +List<B.Part>, +ms: +List<Mark>, +i: Nat, +p: B.Part, +m: Mark, +c: B.Cell, +n: Nat, free: Bool,
  +d: B.Cell, h: M.Both(M.Yes(hold(parts, ms, i, p, m, d)), T.Le(mass(p, m, d), Nat.add(mass(p, m, c), Nat.mul(40n, n))))) ->
    Got(parts, ms, i, p, m, c, n, B.guard(free, d)):
  match free:
    case False{}:
      Unit{}
    case True{}:
      h

def one3(+a: Bool, -b: Bool, -c: Bool, e: M.Yes(a && (b && c))) -> M.Yes(a):
  M.left(a, b && c, e)

def two3(+a: Bool, +b: Bool, -c: Bool, e: M.Yes(a && (b && c))) -> M.Yes(b):
  M.left(b, c, M.right(a, b && c, e))

def three3(+a: Bool, +b: Bool, -c: Bool, e: M.Yes(a && (b && c))) -> M.Yes(c):
  M.right(b, c, M.right(a, b && c, e))

def and3(-a: Bool, -b: Bool, -c: Bool, x: M.Yes(a), y: M.Yes(b), z: M.Yes(c)) -> M.Yes(a && (b && c)):
  M.joined(a, b && c, x, M.joined(b, c, y, z))

def oven_ok(+parts: +List<B.Part>, +ms: +List<Mark>, +i: Nat, +p: B.Part, +m: Mark, +coal: Nat, +sand: Nat, +made: Nat,
  +progress: U32, +turn: Nat, item: M.Item, +n: Nat,
  +h: M.Yes(hold(parts, ms, i, p, m, B.Smelt{coal, sand, made, progress, turn})),
  +l: M.Yes(Bool.not(raw(item)) || land(main_of(m), item, n))) ->
    Got(parts, ms, i, p, m, B.Smelt{coal, sand, made, progress, turn}, n, B.oven_take(coal, sand, made, progress, turn, item)):
  match item:
    case M.Coal{}:
      +k = main_of(m)
      +sk = imp(timed(p), seated(40n, progress))
      +so = store_ok(k, coal, sand, made)
      +ic = imp(some(coal), allow(k, M.Coal{}))
      +ia = imp(some(sand), allow(k, M.Sand{}))
      +im = imp(some(made), allow(k, M.Silicon{}))
      h1 = one3(is_oven(p), so, sk, h)
      +st = two3(is_oven(p), so, sk, h)
      h3 = three3(is_oven(p), so, sk, h)
      s1 = one3(ic, ia, im, st)
      s3 = two3(ic, ia, im, st)
      s4 = three3(ic, ia, im, st)
      guard_all(parts, ms, i, p, m, B.Smelt{coal, sand, made, progress, turn}, n, Nat.is_lt(coal, 10n),
        B.Smelt{1n+coal, sand, made, progress, turn},
        (and3(is_oven(p), store_ok(k, 1n+coal, sand, made), sk, h1,
          and3(allow(k, M.Coal{}), imp(some(sand), allow(k, M.Sand{})), imp(some(made), allow(k, M.Silicon{})),
            allowed(k, M.Coal{}, n, l), s3, s4), h3),
          mass_up(p, m, B.Smelt{coal, sand, made, progress, turn}, B.Smelt{1n+coal, sand, made, progress, turn}, n,
            A.le_add_r(Nat.mul(made, worth(k, M.Silicon{})), n), {==})))
    case M.Sand{}:
      +k = main_of(m)
      +sk = imp(timed(p), seated(40n, progress))
      +so = store_ok(k, coal, sand, made)
      +ic = imp(some(coal), allow(k, M.Coal{}))
      +ia = imp(some(sand), allow(k, M.Sand{}))
      +im = imp(some(made), allow(k, M.Silicon{}))
      h1 = one3(is_oven(p), so, sk, h)
      +st = two3(is_oven(p), so, sk, h)
      h3 = three3(is_oven(p), so, sk, h)
      s1 = one3(ic, ia, im, st)
      s3 = two3(ic, ia, im, st)
      s4 = three3(ic, ia, im, st)
      guard_all(parts, ms, i, p, m, B.Smelt{coal, sand, made, progress, turn}, n, Nat.is_lt(sand, 10n),
        B.Smelt{coal, 1n+sand, made, progress, turn},
        (and3(is_oven(p), store_ok(k, coal, 1n+sand, made), sk, h1,
          and3(imp(some(coal), allow(k, M.Coal{})), allow(k, M.Sand{}), imp(some(made), allow(k, M.Silicon{})),
            s1, allowed(k, M.Sand{}, n, l), s4), h3),
          mass_up(p, m, B.Smelt{coal, sand, made, progress, turn}, B.Smelt{coal, 1n+sand, made, progress, turn}, n,
            A.le_add_r(Nat.mul(made, worth(k, M.Silicon{})), n), {==})))
    case M.Silicon{}:
      Unit{}

def hub_ok(+parts: +List<B.Part>, +ms: +List<Mark>, +i: Nat, +p: B.Part, +m: Mark, held: Maybe<&2, M.Item>, +from: Nat,
  +gate: Bool, +age: Nat, +sand: Nat, +coal: Nat, +silicon: Nat, +f: B.From, +item: M.Item, +n: Nat,
  +l: M.Yes(land(main_of(m), item, n))) ->
    Got(parts, ms, i, p, m, B.Held{held, from, gate, age, sand, coal, silicon}, n, B.hub_take(held, f, item, sand, coal, silicon)):
  match held:
    case None{}:
      (allowed(main_of(m), item, n, l), mass_up(p, m, B.Held{None{}, from, gate, age, sand, coal, silicon},
        B.Held{Some{item}, B.index_of(f), B.over_of(f), 0n, sand, coal, silicon}, n, worth_le(main_of(m), item, n, l), {==}))
    case Some{x}:
      Unit{}

# A junction's four lanes are alike.
def lanes4(+m: Mark, +e: +List<B.Parcel>, +n: +List<B.Parcel>, +w: +List<B.Parcel>, +s: +List<B.Parcel>) -> Bool:
  queue_ok(slot(m, Game.East{}), e) && (queue_ok(slot(m, Game.North{}), n) &&
    (queue_ok(slot(m, Game.West{}), w) && queue_ok(slot(m, Game.South{}), s)))

def lanes_e(+m: Mark, +e: +List<B.Parcel>, +n: +List<B.Parcel>, +w: +List<B.Parcel>, +s: +List<B.Parcel>,
  +h: M.Yes(lanes4(m, e, n, w, s))) ->
    M.Yes(queue_ok(slot(m, Game.East{}), e)):
  M.left(queue_ok(slot(m, Game.East{}), e), queue_ok(slot(m, Game.North{}), n) && (queue_ok(slot(m, Game.West{}), w) && queue_ok(slot(m, Game.South{}), s)), h)

def lanes_n(+m: Mark, +e: +List<B.Parcel>, +n: +List<B.Parcel>, +w: +List<B.Parcel>, +s: +List<B.Parcel>,
  +h: M.Yes(lanes4(m, e, n, w, s))) ->
    M.Yes(queue_ok(slot(m, Game.North{}), n)):
  one3(queue_ok(slot(m, Game.North{}), n), queue_ok(slot(m, Game.West{}), w), queue_ok(slot(m, Game.South{}), s),
    M.right(queue_ok(slot(m, Game.East{}), e), queue_ok(slot(m, Game.North{}), n) && (queue_ok(slot(m, Game.West{}), w) && queue_ok(slot(m, Game.South{}), s)), h))

def lanes_w(+m: Mark, +e: +List<B.Parcel>, +n: +List<B.Parcel>, +w: +List<B.Parcel>, +s: +List<B.Parcel>,
  +h: M.Yes(lanes4(m, e, n, w, s))) ->
    M.Yes(queue_ok(slot(m, Game.West{}), w)):
  two3(queue_ok(slot(m, Game.North{}), n), queue_ok(slot(m, Game.West{}), w), queue_ok(slot(m, Game.South{}), s),
    M.right(queue_ok(slot(m, Game.East{}), e), queue_ok(slot(m, Game.North{}), n) && (queue_ok(slot(m, Game.West{}), w) && queue_ok(slot(m, Game.South{}), s)), h))

def lanes_s(+m: Mark, +e: +List<B.Parcel>, +n: +List<B.Parcel>, +w: +List<B.Parcel>, +s: +List<B.Parcel>,
  +h: M.Yes(lanes4(m, e, n, w, s))) ->
    M.Yes(queue_ok(slot(m, Game.South{}), s)):
  three3(queue_ok(slot(m, Game.North{}), n), queue_ok(slot(m, Game.West{}), w), queue_ok(slot(m, Game.South{}), s),
    M.right(queue_ok(slot(m, Game.East{}), e), queue_ok(slot(m, Game.North{}), n) && (queue_ok(slot(m, Game.West{}), w) && queue_ok(slot(m, Game.South{}), s)), h))

def lanes_mk(+m: Mark, +e: +List<B.Parcel>, +n: +List<B.Parcel>, +w: +List<B.Parcel>, +s: +List<B.Parcel>,
  a: M.Yes(queue_ok(slot(m, Game.East{}), e)), b: M.Yes(queue_ok(slot(m, Game.North{}), n)),
  c: M.Yes(queue_ok(slot(m, Game.West{}), w)), d: M.Yes(queue_ok(slot(m, Game.South{}), s))) ->
    M.Yes(lanes4(m, e, n, w, s)):
  M.joined(queue_ok(slot(m, Game.East{}), e), queue_ok(slot(m, Game.North{}), n) &&
    (queue_ok(slot(m, Game.West{}), w) && queue_ok(slot(m, Game.South{}), s)), a,
    and3(queue_ok(slot(m, Game.North{}), n), queue_ok(slot(m, Game.West{}), w), queue_ok(slot(m, Game.South{}), s), b, c, d))

def cross_ok(+parts: +List<B.Part>, +ms: +List<Mark>, +i: Nat, +p: B.Part, +m: Mark, +near: B.Four, +seen: Bool,
  +e: +List<B.Parcel>, +n: +List<B.Parcel>, +w: +List<B.Parcel>, +s: +List<B.Parcel>, dir: Game.Rot, +item: M.Item,
  +tock: Bool, +c: Nat, +h: M.Yes(lanes4(m, e, n, w, s)),
  +l: M.Yes(Bool.not(B.is_some(B.pick4(near, dir))) || land(slot(m, dir), item, c))) ->
    Got(parts, ms, i, p, m, B.Lanes{seen, e, n, w, s}, c, B.cross_take(near, seen, e, n, w, s, dir, item, tock)):
  match dir:
    case Game.East{}:
      +xe = lanes_e(m, e, n, w, s, h)
      +xn = lanes_n(m, e, n, w, s, h)
      +xw = lanes_w(m, e, n, w, s, h)
      +xs = lanes_s(m, e, n, w, s, h)
      guard_ok(parts, ms, i, p, m, B.Lanes{seen, e, n, w, s}, c, Nat.is_lt(B.qlen(e), 6n), B.is_some(B.pick4(near, Game.East{})),
        B.Lanes{seen, B.add(e, item, B.fresh_age(seen, tock)), n, w, s}, +ok => (
        lanes_mk(m, B.add(e, item, B.fresh_age(seen, tock)), n, w, s, queue_more(slot(m, Game.East{}), e, item, B.fresh_age(seen, tock), xe, allowed(slot(m, Game.East{}), item, c, or_get(B.is_some(B.pick4(near, Game.East{})), land(slot(m, Game.East{}), item, c), l, ok))), xn, xw, xs),
        mass_up(p, m, B.Lanes{seen, e, n, w, s}, B.Lanes{seen, B.add(e, item, B.fresh_age(seen, tock)), n, w, s}, c,
          T.lin(T.Claim{T.Plus{T.V{5n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.V{4n}}},
            [T.Claim{T.V{5n}, T.Plus{T.V{0n}, T.V{6n}}}, T.Claim{T.V{6n}, T.V{4n}}],
            [queue_worth(slot(m, Game.East{}), e), queue_worth(slot(m, Game.North{}), n), queue_worth(slot(m, Game.West{}), w), queue_worth(slot(m, Game.South{}), s), c, queue_worth(slot(m, Game.East{}), B.add(e, item, B.fresh_age(seen, tock))), worth(slot(m, Game.East{}), item)],
            (A.le_of_eq(queue_worth(slot(m, Game.East{}), B.add(e, item, B.fresh_age(seen, tock))), Nat.add(queue_worth(slot(m, Game.East{}), e), worth(slot(m, Game.East{}), item)), queue_add(slot(m, Game.East{}), e, item, B.fresh_age(seen, tock))),
              (worth_le(slot(m, Game.East{}), item, c, or_get(B.is_some(B.pick4(near, Game.East{})), land(slot(m, Game.East{}), item, c), l, ok)), Unit{})), {==}), {==})))
    case Game.North{}:
      +xe = lanes_e(m, e, n, w, s, h)
      +xn = lanes_n(m, e, n, w, s, h)
      +xw = lanes_w(m, e, n, w, s, h)
      +xs = lanes_s(m, e, n, w, s, h)
      guard_ok(parts, ms, i, p, m, B.Lanes{seen, e, n, w, s}, c, Nat.is_lt(B.qlen(n), 6n), B.is_some(B.pick4(near, Game.North{})),
        B.Lanes{seen, e, B.add(n, item, B.fresh_age(seen, tock)), w, s}, +ok => (
        lanes_mk(m, e, B.add(n, item, B.fresh_age(seen, tock)), w, s, xe, queue_more(slot(m, Game.North{}), n, item, B.fresh_age(seen, tock), xn, allowed(slot(m, Game.North{}), item, c, or_get(B.is_some(B.pick4(near, Game.North{})), land(slot(m, Game.North{}), item, c), l, ok))), xw, xs),
        mass_up(p, m, B.Lanes{seen, e, n, w, s}, B.Lanes{seen, e, B.add(n, item, B.fresh_age(seen, tock)), w, s}, c,
          T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{5n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.V{4n}}},
            [T.Claim{T.V{5n}, T.Plus{T.V{1n}, T.V{6n}}}, T.Claim{T.V{6n}, T.V{4n}}],
            [queue_worth(slot(m, Game.East{}), e), queue_worth(slot(m, Game.North{}), n), queue_worth(slot(m, Game.West{}), w), queue_worth(slot(m, Game.South{}), s), c, queue_worth(slot(m, Game.North{}), B.add(n, item, B.fresh_age(seen, tock))), worth(slot(m, Game.North{}), item)],
            (A.le_of_eq(queue_worth(slot(m, Game.North{}), B.add(n, item, B.fresh_age(seen, tock))), Nat.add(queue_worth(slot(m, Game.North{}), n), worth(slot(m, Game.North{}), item)), queue_add(slot(m, Game.North{}), n, item, B.fresh_age(seen, tock))),
              (worth_le(slot(m, Game.North{}), item, c, or_get(B.is_some(B.pick4(near, Game.North{})), land(slot(m, Game.North{}), item, c), l, ok)), Unit{})), {==}), {==})))
    case Game.West{}:
      +xe = lanes_e(m, e, n, w, s, h)
      +xn = lanes_n(m, e, n, w, s, h)
      +xw = lanes_w(m, e, n, w, s, h)
      +xs = lanes_s(m, e, n, w, s, h)
      guard_ok(parts, ms, i, p, m, B.Lanes{seen, e, n, w, s}, c, Nat.is_lt(B.qlen(w), 6n), B.is_some(B.pick4(near, Game.West{})),
        B.Lanes{seen, e, n, B.add(w, item, B.fresh_age(seen, tock)), s}, +ok => (
        lanes_mk(m, e, n, B.add(w, item, B.fresh_age(seen, tock)), s, xe, xn, queue_more(slot(m, Game.West{}), w, item, B.fresh_age(seen, tock), xw, allowed(slot(m, Game.West{}), item, c, or_get(B.is_some(B.pick4(near, Game.West{})), land(slot(m, Game.West{}), item, c), l, ok))), xs),
        mass_up(p, m, B.Lanes{seen, e, n, w, s}, B.Lanes{seen, e, n, B.add(w, item, B.fresh_age(seen, tock)), s}, c,
          T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{5n}, T.V{3n}}}}, T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.V{4n}}},
            [T.Claim{T.V{5n}, T.Plus{T.V{2n}, T.V{6n}}}, T.Claim{T.V{6n}, T.V{4n}}],
            [queue_worth(slot(m, Game.East{}), e), queue_worth(slot(m, Game.North{}), n), queue_worth(slot(m, Game.West{}), w), queue_worth(slot(m, Game.South{}), s), c, queue_worth(slot(m, Game.West{}), B.add(w, item, B.fresh_age(seen, tock))), worth(slot(m, Game.West{}), item)],
            (A.le_of_eq(queue_worth(slot(m, Game.West{}), B.add(w, item, B.fresh_age(seen, tock))), Nat.add(queue_worth(slot(m, Game.West{}), w), worth(slot(m, Game.West{}), item)), queue_add(slot(m, Game.West{}), w, item, B.fresh_age(seen, tock))),
              (worth_le(slot(m, Game.West{}), item, c, or_get(B.is_some(B.pick4(near, Game.West{})), land(slot(m, Game.West{}), item, c), l, ok)), Unit{})), {==}), {==})))
    case Game.South{}:
      +xe = lanes_e(m, e, n, w, s, h)
      +xn = lanes_n(m, e, n, w, s, h)
      +xw = lanes_w(m, e, n, w, s, h)
      +xs = lanes_s(m, e, n, w, s, h)
      guard_ok(parts, ms, i, p, m, B.Lanes{seen, e, n, w, s}, c, Nat.is_lt(B.qlen(s), 6n), B.is_some(B.pick4(near, Game.South{})),
        B.Lanes{seen, e, n, w, B.add(s, item, B.fresh_age(seen, tock))}, +ok => (
        lanes_mk(m, e, n, w, B.add(s, item, B.fresh_age(seen, tock)), xe, xn, xw, queue_more(slot(m, Game.South{}), s, item, B.fresh_age(seen, tock), xs, allowed(slot(m, Game.South{}), item, c, or_get(B.is_some(B.pick4(near, Game.South{})), land(slot(m, Game.South{}), item, c), l, ok)))),
        mass_up(p, m, B.Lanes{seen, e, n, w, s}, B.Lanes{seen, e, n, w, B.add(s, item, B.fresh_age(seen, tock))}, c,
          T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{5n}}}}, T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.V{4n}}},
            [T.Claim{T.V{5n}, T.Plus{T.V{3n}, T.V{6n}}}, T.Claim{T.V{6n}, T.V{4n}}],
            [queue_worth(slot(m, Game.East{}), e), queue_worth(slot(m, Game.North{}), n), queue_worth(slot(m, Game.West{}), w), queue_worth(slot(m, Game.South{}), s), c, queue_worth(slot(m, Game.South{}), B.add(s, item, B.fresh_age(seen, tock))), worth(slot(m, Game.South{}), item)],
            (A.le_of_eq(queue_worth(slot(m, Game.South{}), B.add(s, item, B.fresh_age(seen, tock))), Nat.add(queue_worth(slot(m, Game.South{}), s), worth(slot(m, Game.South{}), item)), queue_add(slot(m, Game.South{}), s, item, B.fresh_age(seen, tock))),
              (worth_le(slot(m, Game.South{}), item, c, or_get(B.is_some(B.pick4(near, Game.South{})), land(slot(m, Game.South{}), item, c), l, ok)), Unit{})), {==}), {==})))

def stock_ok(+parts: +List<B.Part>, +ms: +List<Mark>, +i: Nat, +p: B.Part, +m: Mark, +sand: Nat, +coal: Nat,
  +silicon: Nat, +tk: M.Item, +turn: Nat, +buffer: +List<B.Parcel>, +count: Nat, +had: Bool, item: M.Item, +n: Nat,
  +h: M.Yes(hold(parts, ms, i, p, m, B.Stock{sand, coal, silicon, tk, turn, buffer, count, had})),
  +l: M.Yes(land(main_of(m), item, n))) ->
    M.Both(M.Yes(hold(parts, ms, i, p, m, B.stock_add(item, sand, coal, silicon, tk, turn, buffer, count, had))),
      T.Le(mass(p, m, B.stock_add(item, sand, coal, silicon, tk, turn, buffer, count, had)),
        Nat.add(mass(p, m, B.Stock{sand, coal, silicon, tk, turn, buffer, count, had}), Nat.mul(40n, n)))):
  match item:
    case M.Coal{}:
      +k = main_of(m)
      +st = M.left(store_ok(k, coal, sand, silicon), queue_ok(k, buffer), h)
      (M.joined(store_ok(k, 1n+coal, sand, silicon), queue_ok(k, buffer),
        and3(allow(k, M.Coal{}), imp(some(sand), allow(k, M.Sand{})), imp(some(silicon), allow(k, M.Silicon{})),
          allowed(k, M.Coal{}, n, l), two3(imp(some(coal), allow(k, M.Coal{})), imp(some(sand), allow(k, M.Sand{})), imp(some(silicon), allow(k, M.Silicon{})), st), three3(imp(some(coal), allow(k, M.Coal{})), imp(some(sand), allow(k, M.Sand{})), imp(some(silicon), allow(k, M.Silicon{})), st)),
        M.right(store_ok(k, coal, sand, silicon), queue_ok(k, buffer), h)),
        mass_up(p, m, B.Stock{sand, coal, silicon, tk, turn, buffer, count, had}, B.Stock{sand, 1n+coal, silicon, tk, turn, buffer, count, had}, n,
          A.le_add_r(Nat.add(Nat.mul(silicon, worth(k, M.Silicon{})), queue_worth(k, buffer)), n), {==}))
    case M.Sand{}:
      +k = main_of(m)
      +st = M.left(store_ok(k, coal, sand, silicon), queue_ok(k, buffer), h)
      (M.joined(store_ok(k, coal, 1n+sand, silicon), queue_ok(k, buffer),
        and3(imp(some(coal), allow(k, M.Coal{})), allow(k, M.Sand{}), imp(some(silicon), allow(k, M.Silicon{})),
          one3(imp(some(coal), allow(k, M.Coal{})), imp(some(sand), allow(k, M.Sand{})), imp(some(silicon), allow(k, M.Silicon{})), st), allowed(k, M.Sand{}, n, l), three3(imp(some(coal), allow(k, M.Coal{})), imp(some(sand), allow(k, M.Sand{})), imp(some(silicon), allow(k, M.Silicon{})), st)),
        M.right(store_ok(k, coal, sand, silicon), queue_ok(k, buffer), h)),
        mass_up(p, m, B.Stock{sand, coal, silicon, tk, turn, buffer, count, had}, B.Stock{1n+sand, coal, silicon, tk, turn, buffer, count, had}, n,
          A.le_add_r(Nat.add(Nat.mul(silicon, worth(k, M.Silicon{})), queue_worth(k, buffer)), n), {==}))
    case M.Silicon{}:
      +k = main_of(m)
      +st = M.left(store_ok(k, coal, sand, silicon), queue_ok(k, buffer), h)
      (M.joined(store_ok(k, coal, sand, 1n+silicon), queue_ok(k, buffer),
        and3(imp(some(coal), allow(k, M.Coal{})), imp(some(sand), allow(k, M.Sand{})), allow(k, M.Silicon{}),
          one3(imp(some(coal), allow(k, M.Coal{})), imp(some(sand), allow(k, M.Sand{})), imp(some(silicon), allow(k, M.Silicon{})), st), two3(imp(some(coal), allow(k, M.Coal{})), imp(some(sand), allow(k, M.Sand{})), imp(some(silicon), allow(k, M.Silicon{})), st), allowed(k, M.Silicon{}, n, l)),
        M.right(store_ok(k, coal, sand, silicon), queue_ok(k, buffer), h)),
        mass_up(p, m, B.Stock{sand, coal, silicon, tk, turn, buffer, count, had}, B.Stock{sand, coal, 1n+silicon, tk, turn, buffer, count, had}, n,
          T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.V{3n}}},
            [T.Claim{T.V{0n}, T.V{3n}}], [worth(k, M.Silicon{}), Nat.mul(silicon, worth(k, M.Silicon{})), queue_worth(k, buffer), n],
            (worth_le(k, M.Silicon{}, n, l), Unit{}), {==}), {==}))

def span_ok(+parts: +List<B.Part>, +ms: +List<Mark>, +i: Nat, +p: B.Part, +m: Mark, +to: Maybe<&2, B.Way>, +sand: Nat, +coal: Nat,
  +silicon: Nat, +tk: M.Item, +turn: Nat, +buffer: +List<B.Parcel>, +count: Nat, +had: Bool, +dir: Game.Rot, +f: B.From,
  +item: M.Item, +n: Nat,
  +h: M.Yes(hold(parts, ms, i, p, m, B.Stock{sand, coal, silicon, tk, turn, buffer, count, had})),
  +l: M.Yes(Bool.not(B.link_of(f) || B.not_ahead(to, dir)) || land(main_of(m), item, n))) ->
    Got(parts, ms, i, p, m, B.Stock{sand, coal, silicon, tk, turn, buffer, count, had}, n,
      B.span_take(to, sand, coal, silicon, tk, turn, buffer, count, had, dir, f, item)):
  guard_ok(parts, ms, i, p, m, B.Stock{sand, coal, silicon, tk, turn, buffer, count, had}, n,
    Nat.is_lt(Nat.add(sand, Nat.add(coal, silicon)), 10n), B.link_of(f) || B.not_ahead(to, dir),
    B.stock_add(item, sand, coal, silicon, tk, turn, buffer, count, had),
    ok => stock_ok(parts, ms, i, p, m, sand, coal, silicon, tk, turn, buffer, count, had, item, n, h,
      or_get(B.link_of(f) || B.not_ahead(to, dir), land(main_of(m), item, n), l, ok)))

# A plastanium conveyor holds one kind: with no items, or the same kind, one more fits.
def tray_more(+m: Mark, last: Maybe<&2, M.Item>, count: Nat, +item: M.Item, +n: Nat,
  +o: M.Yes(Nat.is_eq(count, 0n) || B.is_item(last, item)), +l: T.Le(worth(main_of(m), item), n)) ->
    T.Le(Nat.mul(1n+count, worth(main_of(m), item)), Nat.add(Nat.mul(count, held_worth(main_of(m), last)), n)):
  match last count:
    case last 0n:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.V{1n}}, [T.Claim{T.V{0n}, T.V{1n}}], [worth(main_of(m), item), n], (l, Unit{}), {==})
    case None{} 1n+c:
      no_yes(T.Le(Nat.mul(2n+c, worth(main_of(m), item)), Nat.add(Nat.mul(1n+c, 0n), n)), o)
    case Some{+a} 1n++c:
      %Equal.sym(M.Item, a, item, M.item_sound(a, item, o)) :
        T.Le(Nat.mul(2n+c, worth(main_of(m), item)), Nat.add(Nat.mul(1n+c, worth(main_of(m), _)), n))
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.Plus{T.V{2n}, T.V{1n}}}, [T.Claim{T.V{0n}, T.V{1n}}],
        [worth(main_of(m), item), n, Nat.mul(1n+c, worth(main_of(m), item))], (l, Unit{}), {==})

def tray_in_ok(+parts: +List<B.Part>, +ms: +List<Mark>, +i: Nat, +p: B.Part, +m: Mark, loads: Bool, cold: Bool, same: Bool,
  few: Bool, behind: Bool, +last: Maybe<&2, M.Item>, +count: Nat, +full: Bool, +cool: Nat, +warm: Nat, +turn: Nat, +item: M.Item,
  +n: Nat, +s: {same == Nat.is_eq(count, 0n) || B.is_item(last, item) : Bool},
  +l: M.Yes(Bool.not(loads && behind) || land(main_of(m), item, n))) ->
    Got(parts, ms, i, p, m, B.Tray{last, count, full, cool, warm, turn}, n,
      B.tray_in(loads && (cold && (same && (few && behind))), item, count, cool, warm, turn)):
  match loads cold same few behind:
    case True{} True{} True{} True{} True{}:
      (M.joined(allow(main_of(m), item), True{}, allowed(main_of(m), item, n, l), {==}), mass_up(p, m, B.Tray{last, count, full, cool, warm, turn},
        B.Tray{Some{item}, 1n+count, True{}, cool, warm, turn}, n,
        tray_more(m, last, count, item, n, Equal.sym(Bool, True{}, Nat.is_eq(count, 0n) || B.is_item(last, item), s),
          worth_le(main_of(m), item, n, l)), {==}))
    case False{} _ _ _ _:
      Unit{}
    case True{} False{} _ _ _:
      Unit{}
    case True{} True{} False{} _ _:
      Unit{}
    case True{} True{} True{} False{} _:
      Unit{}
    case True{} True{} True{} True{} False{}:
      Unit{}

# acceptItem and handleItem of any block that holds items.
def take_ok(+parts: +List<B.Part>, +ms: +List<Mark>, +i: Nat, p: B.Part, +m: Mark, c: B.Cell, +dir: Game.Rot, +f: B.From,
  +item: M.Item, +tock: Bool, +n: Nat, +h: M.Yes(hold(parts, ms, i, p, m, c)),
  +l: M.Yes(Bool.not(admits(Some{p}, dir, f, item)) || lands(Some{m}, lane_of(Some{p}, dir), item, n))) ->
    Got(parts, ms, i, p, m, c, n, B.take(Some{p}, Some{c}, dir, f, item, tock)):
  match p:
    case B.Track{+speed, +armored, +rot, +front, +aligned}:
      match c:
        case B.Belt{+load, +low, +nap}:
          track_ok(parts, ms, i, B.Track{speed, armored, rot, front, aligned}, m, M.meet(0n, dir, rot), armored, B.belt_of(f),
            load, low, nap, item, n, h, l)
        case B.Smelt{+z0, +z1, +z2, +z3, +z4}:
          Unit{}
        case B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}:
          Unit{}
        case B.Lanes{+z0, +z1, +z2, +z3, +z4}:
          Unit{}
        case B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}:
          Unit{}
        case B.Flips{+z0, +z1, +z2, +z3}:
          Unit{}
        case B.Lift{+z0, +z1, +z2}:
          Unit{}
        case B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}:
          Unit{}
        case B.Still{}:
          Unit{}
    case B.Oven{+powered, +gain, +full, +near}:
      match c:
        case B.Smelt{+coal, +sand, +made, +progress, +turn}:
          oven_ok(parts, ms, i, B.Oven{powered, gain, full, near}, m, coal, sand, made, progress, turn, item, n, h, l)
        case B.Belt{+z0, +z1, +z2}:
          Unit{}
        case B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}:
          Unit{}
        case B.Lanes{+z0, +z1, +z2, +z3, +z4}:
          Unit{}
        case B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}:
          Unit{}
        case B.Flips{+z0, +z1, +z2, +z3}:
          Unit{}
        case B.Lift{+z0, +z1, +z2}:
          Unit{}
        case B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}:
          Unit{}
        case B.Still{}:
          Unit{}
    case B.Hub{+near}:
      match c:
        case B.Held{+held, +from, +gate, +age, +sand, +coal, +silicon}:
          hub_ok(parts, ms, i, B.Hub{near}, m, held, from, gate, age, sand, coal, silicon, f, item, n, l)
        case B.Belt{+z0, +z1, +z2}:
          Unit{}
        case B.Smelt{+z0, +z1, +z2, +z3, +z4}:
          Unit{}
        case B.Lanes{+z0, +z1, +z2, +z3, +z4}:
          Unit{}
        case B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}:
          Unit{}
        case B.Flips{+z0, +z1, +z2, +z3}:
          Unit{}
        case B.Lift{+z0, +z1, +z2}:
          Unit{}
        case B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}:
          Unit{}
        case B.Still{}:
          Unit{}
    case B.Cross{+near}:
      match c:
        case B.Lanes{+seen, +e, +nn, +w, +s}:
          cross_ok(parts, ms, i, B.Cross{near}, m, near, seen, e, nn, w, s, dir, item, tock, n, h, l)
        case B.Belt{+z0, +z1, +z2}:
          Unit{}
        case B.Smelt{+z0, +z1, +z2, +z3, +z4}:
          Unit{}
        case B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}:
          Unit{}
        case B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}:
          Unit{}
        case B.Flips{+z0, +z1, +z2, +z3}:
          Unit{}
        case B.Lift{+z0, +z1, +z2}:
          Unit{}
        case B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}:
          Unit{}
        case B.Still{}:
          Unit{}
    case B.Span{+phase, +powered, +to, +open, +near}:
      match c:
        case B.Stock{+sand, +coal, +silicon, +tk, +turn, +buffer, +count, +had}:
          span_ok(parts, ms, i, B.Span{phase, powered, to, open, near}, m, to, sand, coal, silicon, tk, turn, buffer, count,
            had, dir, f, item, n, h, l)
        case B.Belt{+z0, +z1, +z2}:
          Unit{}
        case B.Smelt{+z0, +z1, +z2, +z3, +z4}:
          Unit{}
        case B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}:
          Unit{}
        case B.Lanes{+z0, +z1, +z2, +z3, +z4}:
          Unit{}
        case B.Flips{+z0, +z1, +z2, +z3}:
          Unit{}
        case B.Lift{+z0, +z1, +z2}:
          Unit{}
        case B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}:
          Unit{}
        case B.Still{}:
          Unit{}
    case B.Stack{+dock, +front, +near}:
      match c:
        case B.Tray{+last, +count, +full, +cool, +warm, +turn}:
          tray_in_ok(parts, ms, i, B.Stack{dock, front, near}, m, B.loads(dock), Nat.is_eq(warm, 0n),
            Nat.is_eq(count, 0n) || B.is_item(last, item), Nat.is_lt(count, 10n), Bool.not(B.is_place(front, B.index_of(f))),
            last, count, full, cool, warm, turn, item, n, {==}, l)
        case B.Belt{+z0, +z1, +z2}:
          Unit{}
        case B.Smelt{+z0, +z1, +z2, +z3, +z4}:
          Unit{}
        case B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}:
          Unit{}
        case B.Lanes{+z0, +z1, +z2, +z3, +z4}:
          Unit{}
        case B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}:
          Unit{}
        case B.Flips{+z0, +z1, +z2, +z3}:
          Unit{}
        case B.Lift{+z0, +z1, +z2}:
          Unit{}
        case B.Still{}:
          Unit{}
    case B.Gate{+z0, +z1, +z2}:
      Unit{}
    case B.Lifter{+z0, +z1, +z2}:
      Unit{}
    case B.Sink{}:
      Unit{}
    case B.Fixed{}:
      Unit{}

# ---- handleItem ----

def idle_pay(p: B.Part, m: Mark, h: M.Yes(Bool.not(is_oven(p)))) -> {pay(p, m) == 0n : Nat}:
  match p:
    case B.Oven{a, b, c, d}:
      Empty.absurd({pay(B.Oven{a, b, c, d}, m) == 0n : Nat}, M.clash(h))
    case B.Track{+z0, +z1, +z2, +z3, +z4}:
      {==}
    case B.Hub{+z0}:
      {==}
    case B.Cross{+z0}:
      {==}
    case B.Span{+z0, +z1, +z2, +z3, +z4}:
      {==}
    case B.Gate{+z0, +z1, +z2}:
      {==}
    case B.Lifter{+z0, +z1, +z2}:
      {==}
    case B.Stack{+z0, +z1, +z2}:
      {==}
    case B.Sink{}:
      {==}
    case B.Fixed{}:
      {==}

def asleep_due(+p: B.Part, +m: Mark, c: B.Cell, +i: Nat, +parts: +List<B.Part>, +ms: +List<Mark>,
  +h: M.Yes(hold(parts, ms, i, p, m, c)), a: M.Yes(B.asleep(Some{c}))) -> {pay(p, m) == 0n : Nat}:
  match c:
    case B.Belt{load, low, nap}:
      idle_pay(p, m, M.left(Bool.not(is_oven(p)), load_ok(main_of(m), load), h))
    case B.Smelt{+z0, +z1, +z2, +z3, +z4}:
      Empty.absurd({pay(p, m) == 0n : Nat}, M.clash(a))
    case B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}:
      Empty.absurd({pay(p, m) == 0n : Nat}, M.clash(a))
    case B.Lanes{+z0, +z1, +z2, +z3, +z4}:
      Empty.absurd({pay(p, m) == 0n : Nat}, M.clash(a))
    case B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}:
      Empty.absurd({pay(p, m) == 0n : Nat}, M.clash(a))
    case B.Flips{+z0, +z1, +z2, +z3}:
      Empty.absurd({pay(p, m) == 0n : Nat}, M.clash(a))
    case B.Lift{+z0, +z1, +z2}:
      Empty.absurd({pay(p, m) == 0n : Nat}, M.clash(a))
    case B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}:
      Empty.absurd({pay(p, m) == 0n : Nat}, M.clash(a))
    case B.Still{}:
      Empty.absurd({pay(p, m) == 0n : Nat}, M.clash(a))

def tally_snoc(xs: +List<Nat>, +i: Nat, +parts: +List<B.Part>, +ms: +List<Mark>,
  +z: {due_of(List.get(&2, B.Part, parts, i), List.get(&2, Mark, ms, i)) == 0n : Nat}) ->
    {tally(List.append(&2, Nat, xs, [i]), parts, ms) == tally(xs, parts, ms) : Nat}:
  match xs:
    case Nil{}:
      %Equal.sym(Nat, due_of(List.get(&2, B.Part, parts, i), List.get(&2, Mark, ms, i)), 0n, z) :
        {Nat.add(_, 0n) == 0n : Nat}
      {==}
    case Con{+x, +r}:
      Equal.cong(Nat, Nat, k => Nat.add(due_of(List.get(&2, B.Part, parts, x), List.get(&2, Mark, ms, x)), k),
        tally(List.append(&2, Nat, r, [i]), parts, ms), tally(r, parts, ms), tally_snoc(r, i, parts, ms, z))

def tally_wake(woke: Bool, +xs: +List<Nat>, +i: Nat, +parts: +List<B.Part>, +ms: +List<Mark>,
  z: M.Yes(woke) -> {due_of(List.get(&2, B.Part, parts, i), List.get(&2, Mark, ms, i)) == 0n : Nat}) ->
    {tally(M.wake(woke, i, xs), parts, ms) == tally(xs, parts, ms) : Nat}:
  match woke:
    case True{}:
      tally_snoc(xs, i, parts, ms, z({==}))
    case False{}:
      {==}

# One cell is replaced, by one that weighs at most c silicon more.
def put_ok(+parts: +List<B.Part>, +ms: +List<Mark>, +x: Maybe<&2, Nat>, +i: Nat, +d: B.Cell, +woke: Bool, w: B.Work, +c: Nat,
  +hw: M.Yes(sane(parts, ms, w)),
  +su: M.Yes(suits(List.get(&2, B.Part, parts, i), List.get(&2, Mark, ms, i), i, parts, ms, d)),
  +le: T.Le(new_mass(List.get(&2, B.Part, parts, i), List.get(&2, Mark, ms, i), d),
    Nat.add(mass_at(parts, ms, B.cells_of(w), i), Nat.mul(40n, c))),
  z: M.Yes(woke) -> {due_of(List.get(&2, B.Part, parts, i), List.get(&2, Mark, ms, i)) == 0n : Nat}) ->
    Step(parts, ms, x, w, c, B.put(i, d, woke, w)):
  match w:
    case B.Work{+cells, +done, +todo, +sold, wrong, lost}:
      +e = tally_wake(woke, todo, i, parts, ms, z)
      (put_fine(parts, ms, cells, i, 0n, parts, ms, d, hw,
        (%Equal.sym(Nat, Nat.add(i, 0n), i, A.add_zero(i)) :
          M.Yes(suits(List.get(&2, B.Part, parts, i), List.get(&2, Mark, ms, i), _, parts, ms, d))
        su)),
        ((%Equal.sym(Nat, tally(M.wake(woke, i, todo), parts, ms), tally(todo, parts, ms), e) :
          T.Le(Nat.add(Nat.mul(40n, sold), Nat.add(weight(parts, ms, List.set(&2, B.Cell, cells, i, d), x), _)),
            Nat.add(Nat.add(Nat.mul(40n, sold), Nat.add(weight(parts, ms, cells, x), tally(todo, parts, ms))), Nat.mul(40n, c)))
          T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{3n}, T.V{2n}}}, T.V{4n}}},
            [T.Claim{T.V{1n}, T.Plus{T.V{3n}, T.V{4n}}}],
            [Nat.mul(40n, sold), weight(parts, ms, List.set(&2, B.Cell, cells, i, d), x), tally(todo, parts, ms),
              weight(parts, ms, cells, x), Nat.mul(40n, c)],
            (put_but(parts, ms, cells, i, x, d, Nat.mul(40n, c), le), Unit{}), {==})),
        (%Equal.sym(Nat, tally(M.wake(woke, i, todo), parts, ms), tally(todo, parts, ms), e) :
          T.Le(Nat.add(tally(done, parts, ms), _), Nat.add(tally(done, parts, ms), tally(todo, parts, ms)))
          A.le_refl(Nat.add(tally(done, parts, ms), tally(todo, parts, ms))))))

# The block, its mark and its cell are looked up.
def stored_got(+parts: +List<B.Part>, +ms: +List<Mark>, +x: Maybe<&2, Nat>, +i: Nat, +p: B.Part, +m: Mark, +k: B.Cell,
  got: Maybe<&2, B.Cell>, +w: B.Work, +c: Nat, +hw: M.Yes(sane(parts, ms, w)), +hk: M.Yes(hold(parts, ms, i, p, m, k)),
  +ep: {Some{p} == List.get(&2, B.Part, parts, i) : Maybe<&2, B.Part>},
  +em: {Some{m} == List.get(&2, Mark, ms, i) : Maybe<&2, Mark>},
  +ec: {Some{k} == List.get(&2, B.Cell, B.cells_of(w), i) : Maybe<&2, B.Cell>},
  g: Got(parts, ms, i, p, m, k, c, got)) ->
    Step(parts, ms, x, w, c, B.stored(got, B.asleep(Some{k}), Some{i}, w)):
  match got:
    case None{}:
      lose_ok(parts, ms, x, w, c, hw)
    case Some{+d}:
      (hd, le) = g
      put_ok(parts, ms, x, i, d, B.asleep(Some{k}), w, c, hw,
        (%ep : M.Yes(suits(_, List.get(&2, Mark, ms, i), i, parts, ms, d))
        %em : M.Yes(suits(Some{p}, _, i, parts, ms, d))
        hd),
        (%ep : T.Le(new_mass(_, List.get(&2, Mark, ms, i), d), Nat.add(old_mass(_, List.get(&2, Mark, ms, i),
          List.get(&2, B.Cell, B.cells_of(w), i)), Nat.mul(40n, c)))
        %em : T.Le(new_mass(Some{p}, _, d), Nat.add(old_mass(Some{p}, _,
          List.get(&2, B.Cell, B.cells_of(w), i)), Nat.mul(40n, c)))
        %ec : T.Le(mass(p, m, d), Nat.add(old_mass(Some{p}, Some{m}, _), Nat.mul(40n, c)))
        le),
        a => (%ep : {due_of(_, List.get(&2, Mark, ms, i)) == 0n : Nat}
          %em : {due_of(Some{p}, _) == 0n : Nat}
          asleep_due(p, m, k, i, parts, ms, hk, a)))

def final_at(+parts: +List<B.Part>, +ms: +List<Mark>, +x: Maybe<&2, Nat>, +i: Nat, part: Maybe<&2, B.Part>, mk: Maybe<&2, Mark>,
  cell: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, +item: M.Item, +tock: Bool, +w: B.Work, +c: Nat,
  +hw: M.Yes(sane(parts, ms, w)), +fit: M.Yes(fits(part, mk, cell, i, parts, ms)),
  +ep: {part == List.get(&2, B.Part, parts, i) : Maybe<&2, B.Part>},
  +em: {mk == List.get(&2, Mark, ms, i) : Maybe<&2, Mark>},
  +ec: {cell == List.get(&2, B.Cell, B.cells_of(w), i) : Maybe<&2, B.Cell>},
  +sp: M.Yes(Bool.not(admits(part, dir, f, item)) || lands(mk, lane_of(part, dir), item, c))) ->
    Step(parts, ms, x, w, c, B.stored(B.take(part, cell, dir, f, item, tock), B.asleep(cell), Some{i}, w)):
  match part mk cell:
    case Some{+p} Some{+m} Some{+k}:
      stored_got(parts, ms, x, i, p, m, k, B.take(Some{p}, Some{k}, dir, f, item, tock), w, c, hw, fit, ep, em, ec,
        take_ok(parts, ms, i, p, m, k, dir, f, item, tock, c, fit, sp))
    case None{} mk cell:
      lose_ok(parts, ms, x, w, c, hw)
    case Some{+p} None{} +cell:
      no_yes(Step(parts, ms, x, w, c, B.stored(B.take(Some{p}, cell, dir, f, item, tock), B.asleep(cell), Some{i}, w)), fit)
    case Some{+p} Some{m} None{}:
      no_yes(Step(parts, ms, x, w, c, B.stored(B.take(Some{p}, None{}, dir, f, item, tock), False{}, Some{i}, w)), fit)

def fine_in(+parts: +List<B.Part>, +ms: +List<Mark>, w: B.Work, +i: Nat, +hw: M.Yes(sane(parts, ms, w))) ->
    M.Yes(fits(List.get(&2, B.Part, parts, i), List.get(&2, Mark, ms, i), List.get(&2, B.Cell, B.cells_of(w), i), i, parts, ms)):
  match w:
    case B.Work{+cells, done, todo, sold, wrong, lost}:
      %A.add_zero(i) : M.Yes(fits(List.get(&2, B.Part, parts, i), List.get(&2, Mark, ms, i), List.get(&2, B.Cell, cells, i), _, parts, ms))
      fine_at(parts, ms, cells, i, 0n, parts, ms, hw)

# Any block but a sorter, a gate or the sink.
def final_ok(+parts: +List<B.Part>, +ms: +List<Mark>, +x: Maybe<&2, Nat>, me: Maybe<&2, Nat>, +part: Maybe<&2, B.Part>,
  +cell: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, +item: M.Item, +tock: Bool, +w: B.Work, +c: Nat,
  +hw: M.Yes(sane(parts, ms, w)), +ep: {part == B.part_at(parts, me) : Maybe<&2, B.Part>},
  +ec: {cell == B.cell_at(B.cells_of(w), me) : Maybe<&2, B.Cell>},
  +sp: M.Yes(Bool.not(admits(part, dir, f, item)) || lands(mark_at(ms, me), lane_of(part, dir), item, c))) ->
    Step(parts, ms, x, w, c, B.stored(B.take(part, cell, dir, f, item, tock), B.asleep(cell), me, w)):
  match me:
    case None{}:
      %Equal.sym(Maybe<&2, B.Part>, part, None{}, ep) :
        Step(parts, ms, x, w, c, B.stored(B.take(_, cell, dir, f, item, tock), B.asleep(cell), None{}, w))
      lose_ok(parts, ms, x, w, c, hw)
    case Some{+i}:
      final_at(parts, ms, x, i, part, List.get(&2, Mark, ms, i), cell, dir, f, item, tock, w, c, hw,
        (%Equal.sym(Maybe<&2, B.Part>, part, List.get(&2, B.Part, parts, i), ep) :
          M.Yes(fits(_, List.get(&2, Mark, ms, i), cell, i, parts, ms))
        %Equal.sym(Maybe<&2, B.Cell>, cell, List.get(&2, B.Cell, B.cells_of(w), i), ec) :
          M.Yes(fits(List.get(&2, B.Part, parts, i), List.get(&2, Mark, ms, i), _, i, parts, ms))
        fine_in(parts, ms, w, i, hw)), ep, {==}, ec, sp)

# ---- Sorters and gates ----

def when_zero(b: Bool) -> {when(b, 0n) == 0n : Nat}:
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def toggle_mass(p: Maybe<&2, B.Part>, m: Maybe<&2, Mark>, f: B.Sides, d: Game.Rot) ->
    {new_mass(p, m, B.toggle(f, d)) == 0n : Nat}:
  match p m f d:
    case Some{+p} Some{+m} B.Sides{e, n, w, s} Game.East{}:
      when_zero(useful(p, m) && timed(p))
    case Some{+p} Some{+m} B.Sides{e, n, w, s} Game.North{}:
      when_zero(useful(p, m) && timed(p))
    case Some{+p} Some{+m} B.Sides{e, n, w, s} Game.West{}:
      when_zero(useful(p, m) && timed(p))
    case Some{+p} Some{+m} B.Sides{e, n, w, s} Game.South{}:
      when_zero(useful(p, m) && timed(p))
    case None{} m f d:
      {==}
    case Some{p} None{} f d:
      {==}

def toggle_suits(p: Maybe<&2, B.Part>, m: Maybe<&2, Mark>, +i: Nat, +parts: +List<B.Part>, +ms: +List<Mark>, f: B.Sides,
  d: Game.Rot) -> M.Yes(suits(p, m, i, parts, ms, B.toggle(f, d))):
  match p m f d:
    case Some{+p} Some{+m} B.Sides{e, n, w, s} Game.East{}:
      {==}
    case Some{+p} Some{+m} B.Sides{e, n, w, s} Game.North{}:
      {==}
    case Some{+p} Some{+m} B.Sides{e, n, w, s} Game.West{}:
      {==}
    case Some{+p} Some{+m} B.Sides{e, n, w, s} Game.South{}:
      {==}
    case None{} m f d:
      {==}
    case Some{p} None{} f d:
      {==}

# A flipped bit weighs nothing.
def turned_ok(+parts: +List<B.Part>, +ms: +List<Mark>, +x: Maybe<&2, Nat>, +i: Nat, +mp: Maybe<&2, B.Part>, +mm: Maybe<&2, Mark>,
  +f: B.Sides, +d: Game.Rot, +w: B.Work, +hw: M.Yes(sane(parts, ms, w)),
  +ep: {mp == List.get(&2, B.Part, parts, i) : Maybe<&2, B.Part>},
  +em: {mm == List.get(&2, Mark, ms, i) : Maybe<&2, Mark>}) ->
    Step(parts, ms, x, w, 0n, B.put(i, B.toggle(f, d), False{}, w)):
  put_ok(parts, ms, x, i, B.toggle(f, d), False{}, w, 0n, hw,
    (%ep : M.Yes(suits(_, List.get(&2, Mark, ms, i), i, parts, ms, B.toggle(f, d)))
    %em : M.Yes(suits(mp, _, i, parts, ms, B.toggle(f, d)))
    toggle_suits(mp, mm, i, parts, ms, f, d)),
    (%ep : T.Le(new_mass(_, List.get(&2, Mark, ms, i), B.toggle(f, d)), Nat.add(mass_at(parts, ms, B.cells_of(w), i), 0n))
    %em : T.Le(new_mass(mp, _, B.toggle(f, d)), Nat.add(mass_at(parts, ms, B.cells_of(w), i), 0n))
    %Equal.sym(Nat, new_mass(mp, mm, B.toggle(f, d)), 0n, toggle_mass(mp, mm, f, d)) :
      T.Le(_, Nat.add(mass_at(parts, ms, B.cells_of(w), i), 0n))
    A.zero_le(Nat.add(mass_at(parts, ms, B.cells_of(w), i), 0n))),
    no => Empty.absurd({due_of(List.get(&2, B.Part, parts, i), List.get(&2, Mark, ms, i)) == 0n : Nat}, M.clash(no)))

def flip_ok(+parts: +List<B.Part>, +ms: +List<Mark>, +x: Maybe<&2, Nat>, me: Maybe<&2, Nat>, p: B.Pick, +f: B.Sides,
  +w: B.Work, +hw: M.Yes(sane(parts, ms, w))) -> Step(parts, ms, x, w, 0n, B.flip(me, p, f, w)):
  match me p:
    case me B.Stay{}:
      step_none(parts, ms, x, w, 0n, hw)
    case me B.Go{turn, None{}}:
      step_none(parts, ms, x, w, 0n, hw)
    case None{} B.Go{turn, Some{d}}:
      lose_ok(parts, ms, x, w, 0n, hw)
    case Some{+i} B.Go{turn, Some{+d}}:
      turned_ok(parts, ms, x, i, List.get(&2, B.Part, parts, i), List.get(&2, Mark, ms, i), f, d, w, hw, {==}, {==})

# Where a sorter or gate can send the item it lands on a mark.
def way(+p: Nat, +parts: +List<B.Part>, +ms: +List<Mark>, +near: B.Four, +f: B.From, +item: M.Item, +c: Nat, +d: Game.Rot) ->
    Bool:
  spill(p, parts, ms, B.pick4(near, d), B.part_at(parts, B.pick4(near, d)), d, f, item, c)

def Goes(pk: B.Pick, +p: Nat, +parts: +List<B.Part>, +ms: +List<Mark>, +near: B.Four, +f: B.From, +item: M.Item, +c: Nat) ->
    Data:
  match pk:
    case B.Stay{}:
      Unit
    case B.Go{+turn, flip}:
      M.Yes(way(p, parts, ms, near, f, item, c, turn))

def split_ok(+first: Game.Rot, okf: Bool, +second: Game.Rot, oks: Bool, +at: Game.Rot, flipped: Bool, +p: Nat,
  +parts: +List<B.Part>, +ms: +List<Mark>, +near: B.Four, +f: B.From, +item: M.Item, +c: Nat,
  +a: M.Yes(way(p, parts, ms, near, f, item, c, first)), +b: M.Yes(way(p, parts, ms, near, f, item, c, second))) ->
    Goes(B.split(first, okf, second, oks, at, flipped), p, parts, ms, near, f, item, c):
  match okf oks flipped:
    case True{} True{} False{}:
      a
    case True{} True{} True{}:
      b
    case True{} False{} z:
      a
    case False{} True{} z:
      b
    case False{} False{} z:
      Unit{}

def front_ok(pk: B.Pick, ok: Bool, +dir: Game.Rot, +p: Nat, +parts: +List<B.Part>, +ms: +List<Mark>, +near: B.Four, +f: B.From,
  +item: M.Item, +c: Nat, g: Goes(pk, p, parts, ms, near, f, item, c),
  +a: M.Yes(way(p, parts, ms, near, f, item, c, dir))) -> Goes(B.or_front(pk, ok, dir), p, parts, ms, near, f, item, c):
  match pk:
    case B.Stay{}:
      match ok:
        case True{}:
          a
        case False{}:
          Unit{}
    case B.Go{turn, flip}:
      g

def plan_ok(kind: B.Valve, ahead: Bool, +dir: Game.Rot, okf: Bool, +oka: Bool, +okb: Bool, +flips: B.Sides, +p: Nat,
  +parts: +List<B.Part>, +ms: +List<Mark>, +near: B.Four, +f: B.From, +item: M.Item, +c: Nat,
  +h: M.Yes(gate_ways(kind, ahead, way(p, parts, ms, near, f, item, c, dir), way(p, parts, ms, near, f, item, c, B.right(dir)),
    way(p, parts, ms, near, f, item, c, B.left(dir))))) ->
    Goes(B.plan(kind, ahead, dir, okf, oka, okb, flips), p, parts, ms, near, f, item, c):
  match kind:
    case B.Over{}:
      match okf:
        case True{}:
          one3(way(p, parts, ms, near, f, item, c, dir), way(p, parts, ms, near, f, item, c, B.right(dir)),
            way(p, parts, ms, near, f, item, c, B.left(dir)), h)
        case False{}:
          +a = way(p, parts, ms, near, f, item, c, dir)
          +b = way(p, parts, ms, near, f, item, c, B.right(dir))
          +d = way(p, parts, ms, near, f, item, c, B.left(dir))
          split_ok(B.left(dir), okb, B.right(dir), oka, B.back(dir), B.bit(flips, B.back(dir)), p, parts, ms, near, f, item, c,
            three3(a, b, d, h), two3(a, b, d, h))
    case B.Under{}:
      +a = way(p, parts, ms, near, f, item, c, dir)
      +b = way(p, parts, ms, near, f, item, c, B.right(dir))
      +d = way(p, parts, ms, near, f, item, c, B.left(dir))
      front_ok(B.split(B.left(dir), okb, B.right(dir), oka, B.back(dir), B.bit(flips, B.back(dir))), okf, dir, p, parts, ms,
        near, f, item, c, split_ok(B.left(dir), okb, B.right(dir), oka, B.back(dir), B.bit(flips, B.back(dir)), p, parts, ms, near, f, item, c,
          three3(a, b, d, h), two3(a, b, d, h)), one3(a, b, d, h))
    case B.Sort{}:
      match ahead:
        case True{}:
          front_ok(B.Stay{}, okf, dir, p, parts, ms, near, f, item, c, Unit{}, h)
        case False{}:
          +b = way(p, parts, ms, near, f, item, c, B.right(dir))
          +d = way(p, parts, ms, near, f, item, c, B.left(dir))
          split_ok(B.right(dir), oka, B.left(dir), okb, dir, B.bit(flips, dir), p, parts, ms, near, f, item, c, M.left(b, d, h), M.right(b, d, h))
    case B.Invert{}:
      match ahead:
        case True{}:
          front_ok(B.Stay{}, okf, dir, p, parts, ms, near, f, item, c, Unit{}, h)
        case False{}:
          +b = way(p, parts, ms, near, f, item, c, B.right(dir))
          +d = way(p, parts, ms, near, f, item, c, B.left(dir))
          split_ok(B.right(dir), oka, B.left(dir), okb, dir, B.bit(flips, dir), p, parts, ms, near, f, item, c, M.left(b, d, h), M.right(b, d, h))

def goes_spill(pk: B.Pick, p: Nat, +dir: Game.Rot, +parts: +List<B.Part>, +ms: +List<Mark>, +near: B.Four, +f: B.From, +item: M.Item, +c: Nat,
  g: Goes(pk, p, parts, ms, near, f, item, c)) ->
    M.Yes(spill(p, parts, ms, B.target(near, pk), B.part_at(parts, B.target(near, pk)), B.heading(pk, dir), f, item, c)):
  match pk p:
    case B.Go{turn, flip} p:
      g
    case B.Stay{} 0n:
      {==}
    case B.Stay{} 1n+p:
      {==}

def sane_after(+parts: +List<B.Part>, +ms: +List<Mark>, +x: Maybe<&2, Nat>, +w: B.Work, +c: Nat, +v: B.Work,
  r: Step(parts, ms, x, w, c, v)) -> M.Yes(sane(parts, ms, v)):
  (a, b) = r
  a

# The sink takes silicon that may leave.
def ship_ok(+parts: +List<B.Part>, +ms: +List<Mark>, +x: Maybe<&2, Nat>, item: M.Item, w: B.Work, +c: Nat,
  +hw: M.Yes(sane(parts, ms, w)), +l: M.Yes(raw(item) || Nat.is_le(1n, c))) -> Step(parts, ms, x, w, c, B.ship(item, w)):
  match item w:
    case M.Silicon{} B.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      (hw, (T.lin(T.Claim{T.Plus{T.Times{40n, T.Plus{T.K{1n}, T.V{0n}}}, T.V{1n}}, T.Plus{T.Plus{T.Times{40n, T.V{0n}}, T.V{1n}}, T.Times{40n, T.V{2n}}}},
        forty(T.Claim{T.K{1n}, T.V{2n}}), [sold, Nat.add(weight(parts, ms, cells, x), tally(todo, parts, ms)), c],
        forty_facts(T.Claim{T.K{1n}, T.V{2n}}, [sold, Nat.add(weight(parts, ms, cells, x), tally(todo, parts, ms)), c], l), {==}),
        A.le_refl(Nat.add(tally(done, parts, ms), tally(todo, parts, ms)))))
    case M.Coal{} B.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      step_none(parts, ms, x, B.Work{cells, done, todo, sold, wrong, lost}, c, hw)
    case M.Sand{} B.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      step_none(parts, ms, x, B.Work{cells, done, todo, sold, wrong, lost}, c, hw)

# handleItem moves the item onto a mark, whatever the states.
def hand_ok(fuel: Nat, +parts: +List<B.Part>, +ms: +List<Mark>, +x: Maybe<&2, Nat>, +t: B.Tick, +me: Maybe<&2, Nat>,
  part: Maybe<&2, B.Part>, cell: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, +item: M.Item, +w: B.Work, +c: Nat,
  +hw: M.Yes(sane(parts, ms, w)), +ep: {part == B.part_at(parts, me) : Maybe<&2, B.Part>},
  +ec: {cell == B.cell_at(B.cells_of(w), me) : Maybe<&2, B.Cell>},
  +sp: M.Yes(spill(fuel, parts, ms, me, part, dir, f, item, c))) ->
    Step(parts, ms, x, w, c, B.hand(fuel, parts, t, me, part, cell, dir, f, item, w)):
  match fuel:
    case 0n:
      lose_ok(parts, ms, x, w, c, hw)
    case 1n++p:
      match part:
        case Some{B.Gate{+kind, +set, +near}}:
          match cell:
            case Some{B.Flips{+e, +n, +w2, +s}}:
              +g = B.onward(me, kind, f)
              +pick = B.plan(kind, B.straight(kind, set, item), dir,
                B.accepts(p, parts, B.cells_of(w), B.pick4(near, dir), B.part_at(parts, B.pick4(near, dir)),
                  B.cell_at(B.cells_of(w), B.pick4(near, dir)), dir, g, item),
                B.accepts(p, parts, B.cells_of(w), B.pick4(near, B.right(dir)), B.part_at(parts, B.pick4(near, B.right(dir))),
                  B.cell_at(B.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), g, item),
                B.accepts(p, parts, B.cells_of(w), B.pick4(near, B.left(dir)), B.part_at(parts, B.pick4(near, B.left(dir))),
                  B.cell_at(B.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), g, item),
                B.Sides{e, n, w2, s})
              +v = B.flip(me, pick, B.Sides{e, n, w2, s}, w)
              +r = {flip_ok(parts, ms, x, me, pick, B.Sides{e, n, w2, s}, w, hw) : Step(parts, ms, x, w, 0n, v)}
              step_then(parts, ms, x, w, v,
                B.hand(p, parts, t, B.target(near, pick), B.part_at(parts, B.target(near, pick)),
                  B.cell_at(B.cells_of(v), B.target(near, pick)), B.heading(pick, dir), g, item, v), c, r,
                hand_ok(p, parts, ms, x, t, B.target(near, pick), B.part_at(parts, B.target(near, pick)),
                  B.cell_at(B.cells_of(v), B.target(near, pick)), B.heading(pick, dir), g, item, v, c,
                  sane_after(parts, ms, x, w, 0n, v, r), {==}, {==},
                  goes_spill(pick, p, dir, parts, ms, near, g, item, c,
                    plan_ok(kind, B.straight(kind, set, item), dir,
                      B.accepts(p, parts, B.cells_of(w), B.pick4(near, dir), B.part_at(parts, B.pick4(near, dir)),
                        B.cell_at(B.cells_of(w), B.pick4(near, dir)), dir, g, item),
                      B.accepts(p, parts, B.cells_of(w), B.pick4(near, B.right(dir)), B.part_at(parts, B.pick4(near, B.right(dir))),
                        B.cell_at(B.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), g, item),
                      B.accepts(p, parts, B.cells_of(w), B.pick4(near, B.left(dir)), B.part_at(parts, B.pick4(near, B.left(dir))),
                        B.cell_at(B.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), g, item),
                      B.Sides{e, n, w2, s}, p, parts, ms, near, g, item, c, sp))))
            case None{}:
              lose_ok(parts, ms, x, w, c, hw)
            case Some{B.Belt{+z0, +z1, +z2}}:
              lose_ok(parts, ms, x, w, c, hw)
            case Some{B.Smelt{+z0, +z1, +z2, +z3, +z4}}:
              lose_ok(parts, ms, x, w, c, hw)
            case Some{B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}}:
              lose_ok(parts, ms, x, w, c, hw)
            case Some{B.Lanes{+z0, +z1, +z2, +z3, +z4}}:
              lose_ok(parts, ms, x, w, c, hw)
            case Some{B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}}:
              lose_ok(parts, ms, x, w, c, hw)
            case Some{B.Lift{+z0, +z1, +z2}}:
              lose_ok(parts, ms, x, w, c, hw)
            case Some{B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}}:
              lose_ok(parts, ms, x, w, c, hw)
            case Some{B.Still{}}:
              lose_ok(parts, ms, x, w, c, hw)
        case Some{B.Sink{}}:
          ship_ok(parts, ms, x, item, w, c, hw, M.left(raw(item) || Nat.is_le(1n, c), lands(mark_at(ms, me), Game.East{}, item, c), sp))
        case None{}:
          final_ok(parts, ms, x, me, None{}, cell, dir, f, item, B.tock_of(t), w, c, hw, ep, ec, sp)
        case Some{B.Track{+z0, +z1, +z2, +z3, +z4}}:
          final_ok(parts, ms, x, me, Some{B.Track{z0, z1, z2, z3, z4}}, cell, dir, f, item, B.tock_of(t), w, c, hw, ep, ec, sp)
        case Some{B.Oven{+z0, +z1, +z2, +z3}}:
          final_ok(parts, ms, x, me, Some{B.Oven{z0, z1, z2, z3}}, cell, dir, f, item, B.tock_of(t), w, c, hw, ep, ec, sp)
        case Some{B.Hub{+z0}}:
          final_ok(parts, ms, x, me, Some{B.Hub{z0}}, cell, dir, f, item, B.tock_of(t), w, c, hw, ep, ec, sp)
        case Some{B.Cross{+z0}}:
          final_ok(parts, ms, x, me, Some{B.Cross{z0}}, cell, dir, f, item, B.tock_of(t), w, c, hw, ep, ec, sp)
        case Some{B.Span{+z0, +z1, +z2, +z3, +z4}}:
          final_ok(parts, ms, x, me, Some{B.Span{z0, z1, z2, z3, z4}}, cell, dir, f, item, B.tock_of(t), w, c, hw, ep, ec, sp)
        case Some{B.Lifter{+z0, +z1, +z2}}:
          final_ok(parts, ms, x, me, Some{B.Lifter{z0, z1, z2}}, cell, dir, f, item, B.tock_of(t), w, c, hw, ep, ec, sp)
        case Some{B.Stack{+z0, +z1, +z2}}:
          final_ok(parts, ms, x, me, Some{B.Stack{z0, z1, z2}}, cell, dir, f, item, B.tock_of(t), w, c, hw, ep, ec, sp)
        case Some{B.Fixed{}}:
          final_ok(parts, ms, x, me, Some{B.Fixed{}}, cell, dir, f, item, B.tock_of(t), w, c, hw, ep, ec, sp)

# ---- acceptItem, then handleItem ----

def Maybe_step(+parts: +List<B.Part>, +ms: +List<Mark>, +x: Maybe<&2, Nat>, +w: B.Work, +c: Nat, got: Maybe<&2, B.Work>) ->
    Data:
  match got:
    case None{}:
      Unit
    case Some{+v}:
      Step(parts, ms, x, w, c, v)

def sent_ok(ok: Bool, +parts: +List<B.Part>, +ms: +List<Mark>, +x: Maybe<&2, Nat>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot,
  +f: B.From, +item: M.Item, +w: B.Work, +c: Nat, +hw: M.Yes(sane(parts, ms, w)),
  +sp: M.Yes(spill(3n, parts, ms, to, B.part_at(parts, to), dir, f, item, c))) ->
    Maybe_step(parts, ms, x, w, c, B.sent(ok, parts, t, to, dir, f, item, w)):
  match ok:
    case True{}:
      hand_ok(3n, parts, ms, x, t, to, B.part_at(parts, to), B.cell_at(B.cells_of(w), to), dir, f, item, w, c, hw, {==}, {==}, sp)
    case False{}:
      Unit{}

def give_ok(+parts: +List<B.Part>, +ms: +List<Mark>, +x: Maybe<&2, Nat>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot,
  +f: B.From, +item: M.Item, +w: B.Work, +c: Nat, +hw: M.Yes(sane(parts, ms, w)),
  +sp: M.Yes(spill(3n, parts, ms, to, B.part_at(parts, to), dir, f, item, c))) ->
    Maybe_step(parts, ms, x, w, c, B.give(parts, t, to, dir, f, item, w)):
  sent_ok(B.accepts(3n, parts, B.cells_of(w), to, B.part_at(parts, to), B.cell_at(B.cells_of(w), to), dir, f, item),
    parts, ms, x, t, to, dir, f, item, w, c, hw, sp)

# ---- One update ----

# Block i, which may add b, leaves its new cell and the work marked. Its old cell is not counted.
def Kept(+parts: +List<B.Part>, +ms: +List<Mark>, +i: Nat, +p: B.Part, +m: Mark, +w: B.Work, +b: Nat, r: B.Moved) -> Data:
  match r:
    case B.Moved{+c, +v}:
      M.Both(M.Yes(hold(parts, ms, i, p, m, c)), M.Both(M.Yes(sane(parts, ms, v)),
        M.Both(T.Le(Nat.add(energy(parts, ms, Some{i}, v), mass(p, m, c)), Nat.add(energy(parts, ms, Some{i}, w), b)),
          T.Le(owing(parts, ms, v), owing(parts, ms, w)))))

def flat_mass(+p: B.Part, +m: Mark, +c: B.Cell, +e: {0n == progress_of(c) : Nat}) -> {mass(p, m, c) == Nat.mul(40n, silicons(m, c)) : Nat}:
  %e : {Nat.add(Nat.mul(40n, silicons(m, c)), when(useful(p, m) && timed(p), _)) == Nat.mul(40n, silicons(m, c)) : Nat}
  %Equal.sym(Nat, when(useful(p, m) && timed(p), 0n), 0n, when_zero(useful(p, m) && timed(p))) :
    {Nat.add(Nat.mul(40n, silicons(m, c)), _) == Nat.mul(40n, silicons(m, c)) : Nat}
  A.add_zero(Nat.mul(40n, silicons(m, c)))

# Nothing was handed over; the new cell has no more than s silicon.
def kept_still(+parts: +List<B.Part>, +ms: +List<Mark>, +i: Nat, +p: B.Part, +m: Mark, +w: B.Work, +s: Nat, +c: B.Cell,
  +hw: M.Yes(sane(parts, ms, w)), +hc: M.Yes(hold(parts, ms, i, p, m, c)), +e: {0n == progress_of(c) : Nat},
  +le: T.Le(silicons(m, c), s)) -> Kept(parts, ms, i, p, m, w, Nat.mul(40n, s), B.Moved{c, w}):
  (hc, (hw, ((%Equal.sym(Nat, mass(p, m, c), Nat.mul(40n, silicons(m, c)), flat_mass(p, m, c, e)) :
      T.Le(Nat.add(energy(parts, ms, Some{i}, w), _), Nat.add(energy(parts, ms, Some{i}, w), Nat.mul(40n, s)))
    A.add_le_add_l(energy(parts, ms, Some{i}, w), Nat.mul(40n, silicons(m, c)), Nat.mul(40n, s),
      A.mul_le_mul_l(40n, silicons(m, c), s, le))), A.le_refl(owing(parts, ms, w)))))

def kept_after(+parts: +List<B.Part>, +ms: +List<Mark>, +i: Nat, +p: B.Part, +m: Mark, +w: B.Work, +v: B.Work, +n: Nat, +b: Nat,
  r: B.Moved, a: Step(parts, ms, Some{i}, w, n, v), k: Kept(parts, ms, i, p, m, v, b, r)) ->
    Kept(parts, ms, i, p, m, w, Nat.add(Nat.mul(40n, n), b), r):
  match r:
    case B.Moved{+c, +u}:
      (sv, a2) = a
      (+e1, o1) = a2
      (hc, k2) = k
      (su, k3) = k2
      (+e2, o2) = k3
      (hc, (su, (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}},
        [T.Claim{T.V{5n}, T.Plus{T.V{2n}, T.V{3n}}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{5n}, T.V{4n}}}],
        [energy(parts, ms, Some{i}, u), mass(p, m, c), energy(parts, ms, Some{i}, w), Nat.mul(40n, n), b, energy(parts, ms, Some{i}, v)],
        (e1, (e2, Unit{})), {==}), A.le_trans(owing(parts, ms, u), owing(parts, ms, v), owing(parts, ms, w), o2, o1))))

def kept_more(+parts: +List<B.Part>, +ms: +List<Mark>, +i: Nat, +p: B.Part, +m: Mark, +w: B.Work, +b: Nat, +d: Nat, r: B.Moved,
  +le: T.Le(b, d), k: Kept(parts, ms, i, p, m, w, b, r)) -> Kept(parts, ms, i, p, m, w, d, r):
  match r:
    case B.Moved{+c, +u}:
      (hc, k2) = k
      (su, k3) = k2
      (+e2, o2) = k3
      (hc, (su, (A.le_trans(Nat.add(energy(parts, ms, Some{i}, u), mass(p, m, c)), Nat.add(energy(parts, ms, Some{i}, w), b),
        Nat.add(energy(parts, ms, Some{i}, w), d), e2, A.add_le_add_l(energy(parts, ms, Some{i}, w), b, d, le)), o2)))

# 40 n + 40 s = 40 (n + s)
def kept_join(+parts: +List<B.Part>, +ms: +List<Mark>, +i: Nat, +p: B.Part, +m: Mark, +w: B.Work, +n: Nat, +s: Nat, +r: B.Moved,
  k: Kept(parts, ms, i, p, m, w, Nat.add(Nat.mul(40n, n), Nat.mul(40n, s)), r)) ->
    Kept(parts, ms, i, p, m, w, Nat.mul(40n, Nat.add(n, s)), r):
  %Equal.sym(Nat, Nat.mul(40n, Nat.add(n, s)), Nat.add(Nat.mul(40n, n), Nat.mul(40n, s)), A.mul_add(40n, n, s)) :
    Kept(parts, ms, i, p, m, w, _, r)
  k

# ---- Belts ----

def belt_from(i: Nat) -> B.From:
  B.From{i, True{}, False{}, False{}, False{}, False{}}

def leave_ok(end: Bool, +parts: +List<B.Part>, +ms: +List<Mark>, +t: B.Tick, +i: Nat, +front: Maybe<&2, Nat>, +rot: Game.Rot,
  +k: Kinds, +a: M.Item, +w: B.Work, +hw: M.Yes(sane(parts, ms, w)), +fl: M.Yes(flow(parts, ms, k, front, rot, belt_from(i))),
  +al: M.Yes(allow(k, a))) ->
    Maybe_step(parts, ms, Some{i}, w, worth(k, a), B.exits(end, parts, t, B.Lane{i, front, rot}, a, w)):
  match end:
    case True{}:
      give_ok(parts, ms, Some{i}, t, front, rot, belt_from(i), a, w, worth(k, a), hw, flow_get(parts, ms, k, front, rot, belt_from(i), a, fl, al))
    case False{}:
      Unit{}

def one_ok(gone: Maybe<&2, B.Work>, +parts: +List<B.Part>, +ms: +List<Mark>, +i: Nat, +p: B.Part, +m: Mark, +a: M.Item, +y: U32,
  +w: B.Work, +hw: M.Yes(sane(parts, ms, w)), +no: M.Yes(Bool.not(is_oven(p))), +al: M.Yes(allow(main_of(m), a)),
  g: Maybe_step(parts, ms, Some{i}, w, worth(main_of(m), a), gone)) ->
    Kept(parts, ms, i, p, m, w, Nat.mul(40n, worth(main_of(m), a)), B.one.go(gone, a, y, w)):
  match gone:
    case Some{+v}:
      +e = g
      kept_more(parts, ms, i, p, m, w, Nat.add(Nat.mul(40n, worth(main_of(m), a)), 0n), Nat.mul(40n, worth(main_of(m), a)),
        B.Moved{B.Belt{M.Empty{}, M.one(), 0n}, v},
        A.le_of_eq(Nat.add(Nat.mul(40n, worth(main_of(m), a)), 0n), Nat.mul(40n, worth(main_of(m), a)), A.add_zero(Nat.mul(40n, worth(main_of(m), a)))),
        kept_after(parts, ms, i, p, m, w, v, worth(main_of(m), a), 0n, B.Moved{B.Belt{M.Empty{}, M.one(), 0n}, v}, e,
          kept_still(parts, ms, i, p, m, v, 0n, B.Belt{M.Empty{}, M.one(), 0n}, sane_after(parts, ms, Some{i}, w, worth(main_of(m), a), v, e),
            M.joined(Bool.not(is_oven(p)), True{}, no, {==}), {==}, {==})))
    case None{}:
      kept_still(parts, ms, i, p, m, w, worth(main_of(m), a), B.Belt{M.One{a, y}, y, 0n}, hw,
        M.joined(Bool.not(is_oven(p)), allow(main_of(m), a), no, al), {==}, A.le_refl(worth(main_of(m), a)))

def move1_ok(+parts: +List<B.Part>, +ms: +List<Mark>, +t: B.Tick, +i: Nat, +front: Maybe<&2, Nat>, +rot: Game.Rot, +p: B.Part, +m: Mark,
  +a: M.Item, +y: U32, +w: B.Work, +hw: M.Yes(sane(parts, ms, w)), +no: M.Yes(Bool.not(is_oven(p))), +al: M.Yes(allow(main_of(m), a)),
  +fl: M.Yes(flow(parts, ms, main_of(m), front, rot, belt_from(i)))) ->
    Kept(parts, ms, i, p, m, w, Nat.mul(40n, worth(main_of(m), a)), B.move1(a, y, parts, t, B.Lane{i, front, rot}, w)):
  one_ok(B.leave(y, parts, t, B.Lane{i, front, rot}, a, w), parts, ms, i, p, m, a, y, w, hw, no, al,
    leave_ok(U32.is_le(M.one(), y), parts, ms, t, i, front, rot, main_of(m), a, w, hw, fl, al))

def two_ok(gone: Maybe<&2, B.Work>, +parts: +List<B.Part>, +ms: +List<Mark>, +t: B.Tick, +i: Nat, +front: Maybe<&2, Nat>, +rot: Game.Rot,
  +p: B.Part, +m: Mark, +a: M.Item, +y: U32, +b: M.Item, +q: U32, +speed: U32, +lim: U32, +w: B.Work, +hw: M.Yes(sane(parts, ms, w)),
  +no: M.Yes(Bool.not(is_oven(p))), +al: M.Yes(allow(main_of(m), a)), +bl: M.Yes(allow(main_of(m), b)),
  +fl: M.Yes(flow(parts, ms, main_of(m), front, rot, belt_from(i))),
  g: Maybe_step(parts, ms, Some{i}, w, worth(main_of(m), a), gone)) ->
    Kept(parts, ms, i, p, m, w, Nat.mul(40n, Nat.add(worth(main_of(m), a), worth(main_of(m), b))),
      B.two.go(gone, a, y, b, q, speed, lim, parts, t, B.Lane{i, front, rot}, w)):
  match gone:
    case Some{+v}:
      +e = g
      +r = B.move1(b, M.lead(q, speed, lim), parts, t, B.Lane{i, front, rot}, v)
      kept_join(parts, ms, i, p, m, w, worth(main_of(m), a), worth(main_of(m), b), r,
        kept_after(parts, ms, i, p, m, w, v, worth(main_of(m), a), Nat.mul(40n, worth(main_of(m), b)), r, e,
          move1_ok(parts, ms, t, i, front, rot, p, m, b, M.lead(q, speed, lim), v,
            sane_after(parts, ms, Some{i}, w, worth(main_of(m), a), v, e), no, bl, fl)))
    case None{}:
      +q1 = M.follow(q, y, speed, lim)
      kept_still(parts, ms, i, p, m, w, Nat.add(worth(main_of(m), a), worth(main_of(m), b)), B.Belt{M.Two{a, y, b, q1}, M.lower(y, q1), 0n}, hw,
        M.joined(Bool.not(is_oven(p)), allow(main_of(m), a) && allow(main_of(m), b), no, M.joined(allow(main_of(m), a), allow(main_of(m), b), al, bl)),
        {==}, A.le_refl(Nat.add(worth(main_of(m), a), worth(main_of(m), b))))

def move2_ok(+parts: +List<B.Part>, +ms: +List<Mark>, +t: B.Tick, +i: Nat, +front: Maybe<&2, Nat>, +rot: Game.Rot,
  +p: B.Part, +m: Mark, +a: M.Item, +y: U32, +b: M.Item, +q: U32, +speed: U32, +lim: U32, +w: B.Work, +hw: M.Yes(sane(parts, ms, w)),
  +no: M.Yes(Bool.not(is_oven(p))), +al: M.Yes(allow(main_of(m), a)), +bl: M.Yes(allow(main_of(m), b)),
  +fl: M.Yes(flow(parts, ms, main_of(m), front, rot, belt_from(i)))) ->
    Kept(parts, ms, i, p, m, w, Nat.mul(40n, Nat.add(worth(main_of(m), a), worth(main_of(m), b))),
      B.move2(a, y, b, q, speed, lim, parts, t, B.Lane{i, front, rot}, w)):
  two_ok(B.leave(y, parts, t, B.Lane{i, front, rot}, a, w), parts, ms, t, i, front, rot, p, m, a, y, b, q, speed, lim, w, hw, no, al, bl, fl,
    leave_ok(U32.is_le(M.one(), y), parts, ms, t, i, front, rot, main_of(m), a, w, hw, fl, al))

def three_ok(gone: Maybe<&2, B.Work>, +parts: +List<B.Part>, +ms: +List<Mark>, +t: B.Tick, +i: Nat, +front: Maybe<&2, Nat>, +rot: Game.Rot,
  +p: B.Part, +m: Mark, +a: M.Item, +y: U32, +b: M.Item, +q: U32, +c: M.Item, +z: U32, +speed: U32, +lim: U32, +w: B.Work,
  +hw: M.Yes(sane(parts, ms, w)), +no: M.Yes(Bool.not(is_oven(p))), +al: M.Yes(allow(main_of(m), a)),
  +bl: M.Yes(allow(main_of(m), b)), +cl: M.Yes(allow(main_of(m), c)),
  +fl: M.Yes(flow(parts, ms, main_of(m), front, rot, belt_from(i))),
  g: Maybe_step(parts, ms, Some{i}, w, worth(main_of(m), a), gone)) ->
    Kept(parts, ms, i, p, m, w, Nat.mul(40n, Nat.add(worth(main_of(m), a), Nat.add(worth(main_of(m), b), worth(main_of(m), c)))),
      B.three.go(gone, a, y, b, q, c, z, speed, lim, parts, t, B.Lane{i, front, rot}, w)):
  match gone:
    case Some{+v}:
      +e = g
      +r = B.move2(b, M.lead(q, speed, lim), c, z, speed, lim, parts, t, B.Lane{i, front, rot}, v)
      kept_join(parts, ms, i, p, m, w, worth(main_of(m), a), Nat.add(worth(main_of(m), b), worth(main_of(m), c)), r,
        kept_after(parts, ms, i, p, m, w, v, worth(main_of(m), a), Nat.mul(40n, Nat.add(worth(main_of(m), b), worth(main_of(m), c))), r, e,
          move2_ok(parts, ms, t, i, front, rot, p, m, b, M.lead(q, speed, lim), c, z, speed, lim, v,
            sane_after(parts, ms, Some{i}, w, worth(main_of(m), a), v, e), no, bl, cl, fl)))
    case None{}:
      +q1 = M.follow(q, y, speed, lim)
      +z1 = M.follow(z, q1, speed, lim)
      kept_still(parts, ms, i, p, m, w, Nat.add(worth(main_of(m), a), Nat.add(worth(main_of(m), b), worth(main_of(m), c))),
        B.Belt{M.Three{a, y, b, q1, c, z1}, M.lower(M.lower(y, q1), z1), 0n}, hw,
        M.joined(Bool.not(is_oven(p)), allow(main_of(m), a) && (allow(main_of(m), b) && allow(main_of(m), c)), no,
          and3(allow(main_of(m), a), allow(main_of(m), b), allow(main_of(m), c), al, bl, cl)),
        {==}, A.le_refl(Nat.add(worth(main_of(m), a), Nat.add(worth(main_of(m), b), worth(main_of(m), c)))))

def roll_ok(load: M.Load, +nap: Nat, +speed: U32, +lim: U32, +parts: +List<B.Part>, +ms: +List<Mark>, +t: B.Tick, +i: Nat,
  +front: Maybe<&2, Nat>, +rot: Game.Rot, +p: B.Part, +m: Mark, +w: B.Work, +hw: M.Yes(sane(parts, ms, w)),
  +no: M.Yes(Bool.not(is_oven(p))), +lo: M.Yes(load_ok(main_of(m), load)),
  +fl: M.Yes(flow(parts, ms, main_of(m), front, rot, belt_from(i)))) ->
    Kept(parts, ms, i, p, m, w, Nat.mul(40n, load_worth(main_of(m), load)), B.roll(load, nap, speed, lim, parts, t, B.Lane{i, front, rot}, w)):
  match load:
    case M.Empty{}:
      kept_still(parts, ms, i, p, m, w, 0n, B.Belt{M.Empty{}, M.one(), M.doze(Nat.is_lt(nap, 60n), nap)}, hw,
        M.joined(Bool.not(is_oven(p)), True{}, no, {==}), {==}, {==})
    case M.One{+a, +y}:
      move1_ok(parts, ms, t, i, front, rot, p, m, a, M.lead(y, speed, lim), w, hw, no, lo, fl)
    case M.Two{+a, +y, +b, +q}:
      move2_ok(parts, ms, t, i, front, rot, p, m, a, M.lead(y, speed, lim), b, q, speed, lim, w, hw, no,
        M.left(allow(main_of(m), a), allow(main_of(m), b), lo), M.right(allow(main_of(m), a), allow(main_of(m), b), lo), fl)
    case M.Three{+a, +y, +b, +q, +c, +z}:
      three_ok(B.leave(M.lead(y, speed, lim), parts, t, B.Lane{i, front, rot}, a, w), parts, ms, t, i, front, rot, p, m, a, M.lead(y, speed, lim), b, q, c, z, speed, lim, w, hw, no,
        one3(allow(main_of(m), a), allow(main_of(m), b), allow(main_of(m), c), lo),
        two3(allow(main_of(m), a), allow(main_of(m), b), allow(main_of(m), c), lo),
        three3(allow(main_of(m), a), allow(main_of(m), b), allow(main_of(m), c), lo), fl,
        leave_ok(U32.is_le(M.one(), M.lead(y, speed, lim)), parts, ms, t, i, front, rot, main_of(m), a, w, hw, fl,
          one3(allow(main_of(m), a), allow(main_of(m), b), allow(main_of(m), c), lo)))

# ---- dump(): the first neighbour that takes ----

def offered(o: B.Offer, item: M.Item) -> Bool:
  match o:
    case B.Offer{sand, coal, silicon, open, skip}:
      choice(item, coal, sand, silicon)

def open_of(o: B.Offer) -> B.Sides:
  match o:
    case B.Offer{sand, coal, silicon, open, skip}:
      open

def Picked(got: Maybe<&2, M.Item>, +parts: +List<B.Part>, +ms: +List<Mark>, +k: Kinds, +to: Nat, +dir: Game.Rot, +f: B.From,
  +o: B.Offer) -> Data:
  match got:
    case None{}:
      Unit
    case Some{+item}:
      M.Both(M.Yes(offered(o, item)), M.Yes(imp(allow(k, item), flow1(parts, ms, k, Some{to}, dir, f, item))))

def Spotted(got: Maybe<&2, B.Found>, +parts: +List<B.Part>, +ms: +List<Mark>, +k: Kinds, +f: B.From, +o: B.Offer) -> Data:
  match got:
    case None{}:
      Unit
    case Some{B.Found{j, +to, +dir, +item}}:
      M.Both(M.Yes(offered(o, item)), M.Yes(imp(allow(k, item), flow1(parts, ms, k, Some{to}, dir, f, item))))

def imp_fn(a: Bool, -b: Bool, g: M.Yes(a) -> M.Yes(b)) -> M.Yes(imp(a, b)):
  match a:
    case True{}:
      g({==})
    case False{}:
      {==}

def flow_imp(+parts: +List<B.Part>, +ms: +List<Mark>, +k: Kinds, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From,
  +item: M.Item, +e: M.Yes(flow(parts, ms, k, to, dir, f))) -> M.Yes(imp(allow(k, item), flow1(parts, ms, k, to, dir, f, item))):
  imp_fn(allow(k, item), flow1(parts, ms, k, to, dir, f, item), al => flow_get(parts, ms, k, to, dir, f, item, e, al))

def pick_ok(b: Bool, s: Bool, sand: Bool, x: Bool, coal: Bool, y: Bool, silicon: Bool, z: Bool, +open: B.Sides, +skip: Maybe<&2, Nat>,
  +parts: +List<B.Part>, +ms: +List<Mark>, +k: Kinds, +to: Nat, +dir: Game.Rot, +f: B.From,
  +h: M.Yes(imp(b, flow(parts, ms, k, Some{to}, dir, f)))) ->
    Picked(B.first3((b && s) && (sand && x), (b && s) && (coal && y), (b && s) && (silicon && z)), parts, ms, k, to, dir, f,
      B.Offer{sand, coal, silicon, open, skip}):
  match b s sand x coal y silicon z:
    case False{} s sand x coal y silicon z:
      Unit{}
    case True{} False{} sand x coal y silicon z:
      Unit{}
    case True{} True{} True{} True{} coal y silicon z:
      ({==}, flow_imp(parts, ms, k, Some{to}, dir, f, M.Sand{}, h))
    case True{} True{} True{} False{} True{} True{} silicon z:
      ({==}, flow_imp(parts, ms, k, Some{to}, dir, f, M.Coal{}, h))
    case True{} True{} True{} False{} True{} False{} True{} True{}:
      ({==}, flow_imp(parts, ms, k, Some{to}, dir, f, M.Silicon{}, h))
    case True{} True{} True{} False{} True{} False{} True{} False{}:
      Unit{}
    case True{} True{} True{} False{} True{} False{} False{} z:
      Unit{}
    case True{} True{} True{} False{} False{} y True{} True{}:
      ({==}, flow_imp(parts, ms, k, Some{to}, dir, f, M.Silicon{}, h))
    case True{} True{} True{} False{} False{} y True{} False{}:
      Unit{}
    case True{} True{} True{} False{} False{} y False{} z:
      Unit{}
    case True{} True{} False{} x True{} True{} silicon z:
      ({==}, flow_imp(parts, ms, k, Some{to}, dir, f, M.Coal{}, h))
    case True{} True{} False{} x True{} False{} True{} True{}:
      ({==}, flow_imp(parts, ms, k, Some{to}, dir, f, M.Silicon{}, h))
    case True{} True{} False{} x True{} False{} True{} False{}:
      Unit{}
    case True{} True{} False{} x True{} False{} False{} z:
      Unit{}
    case True{} True{} False{} x False{} y True{} True{}:
      ({==}, flow_imp(parts, ms, k, Some{to}, dir, f, M.Silicon{}, h))
    case True{} True{} False{} x False{} y True{} False{}:
      Unit{}
    case True{} True{} False{} x False{} y False{} z:
      Unit{}

def wants_ok(+parts: +List<B.Part>, +ms: +List<Mark>, +cells: +List<B.Cell>, +k: Kinds, o: B.Offer, +to: Nat, +dir: Game.Rot, +f: B.From,
  +h: M.Yes(imp(B.bit(open_of(o), dir), flow(parts, ms, k, Some{to}, dir, f)))) ->
    Picked(B.wants(parts, cells, f, o, B.Way{to, dir}), parts, ms, k, to, dir, f, o):
  match o:
    case B.Offer{sand, coal, silicon, +open, +skip}:
      pick_ok(B.bit(open, dir), Bool.not(B.skipped(skip, to)),
        sand, B.accepts(3n, parts, cells, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), dir, f, M.Sand{}),
        coal, B.accepts(3n, parts, cells, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), dir, f, M.Coal{}),
        silicon, B.accepts(3n, parts, cells, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), dir, f, M.Silicon{}),
        open, skip, parts, ms, k, to, dir, f, h)

def due_ok(now: Bool, +parts: +List<B.Part>, +ms: +List<Mark>, +cells: +List<B.Cell>, +k: Kinds, +o: B.Offer, +to: Nat, +dir: Game.Rot, +f: B.From,
  +h: M.Yes(imp(B.bit(open_of(o), dir), flow(parts, ms, k, Some{to}, dir, f)))) ->
    Picked(B.due(now, parts, cells, f, o, B.Way{to, dir}), parts, ms, k, to, dir, f, o):
  match now:
    case True{}:
      wants_ok(parts, ms, cells, k, o, to, dir, f, h)
    case False{}:
      Unit{}

def found_ok(got: Maybe<&2, M.Item>, +to: Nat, +dir: Game.Rot, +j: Nat, -rest: Unit -> Maybe<&2, B.Found>, +parts: +List<B.Part>, +ms: +List<Mark>,
  +k: Kinds, +f: B.From, +o: B.Offer, p: Picked(got, parts, ms, k, to, dir, f, o), r: Spotted(rest(Unit{}), parts, ms, k, f, o)) ->
    Spotted(B.found(got, B.Way{to, dir}, j, rest), parts, ms, k, f, o):
  match got:
    case Some{+i}:
      p
    case None{}:
      r

def seek_ok(ways: +List<B.Way>, +j: Nat, +turn: Nat, +late: Bool, +parts: +List<B.Part>, +ms: +List<Mark>, +cells: +List<B.Cell>,
  +k: Kinds, +f: B.From, +o: B.Offer, +h: M.Yes(around(ways, open_of(o), parts, ms, k, f))) ->
    Spotted(B.seek(ways, j, turn, late, parts, cells, f, o), parts, ms, k, f, o):
  match ways:
    case Nil{}:
      Unit{}
    case Con{B.Way{+to, +dir}, +rest}:
      +here = imp(B.bit(open_of(o), dir), flow(parts, ms, k, Some{to}, dir, f))
      +more = around(rest, open_of(o), parts, ms, k, f)
      +now = Bool.not(Bool.xor(Nat.is_le(turn, j), late))
      found_ok(B.due(now, parts, cells, f, o, B.Way{to, dir}), to, dir, j,
        u => B.seek(rest, 1n+j, turn, late, parts, cells, f, o), parts, ms, k, f, o,
        due_ok(now, parts, ms, cells, k, o, to, dir, f, M.left(here, more, h)),
        seek_ok(rest, 1n+j, turn, late, parts, ms, cells, k, f, o, M.right(here, more, h)))

def early_ok(got: Maybe<&2, B.Found>, +ways: +List<B.Way>, +turn: Nat, +parts: +List<B.Part>, +ms: +List<Mark>, +cells: +List<B.Cell>,
  +k: Kinds, +f: B.From, +o: B.Offer, +h: M.Yes(around(ways, open_of(o), parts, ms, k, f)), g: Spotted(got, parts, ms, k, f, o)) ->
    Spotted(B.or_early(got, ways, turn, parts, cells, f, o), parts, ms, k, f, o):
  match got:
    case Some{B.Found{j, +to, +dir, +item}}:
      g
    case None{}:
      seek_ok(ways, 0n, turn, False{}, parts, ms, cells, k, f, o, h)

def scan_ok(+ways: +List<B.Way>, +turn: Nat, +parts: +List<B.Part>, +ms: +List<Mark>, +cells: +List<B.Cell>,
  +k: Kinds, +f: B.From, +o: B.Offer, +h: M.Yes(around(ways, open_of(o), parts, ms, k, f))) ->
    Spotted(B.scan(ways, turn, parts, cells, f, o), parts, ms, k, f, o):
  early_ok(B.seek(ways, 0n, turn, True{}, parts, cells, f, o), ways, turn, parts, ms, cells, k, f, o, h,
    seek_ok(ways, 0n, turn, True{}, parts, ms, cells, k, f, o, h))

# What was sent was on offer, and the work moved by its worth.
def Went(got: Maybe<&2, B.Sent>, +parts: +List<B.Part>, +ms: +List<Mark>, +x: Maybe<&2, Nat>, +k: Kinds, +o: B.Offer, +w: B.Work) -> Data:
  match got:
    case None{}:
      Unit
    case Some{B.Sent{turn, +item, +v}}:
      M.Both(M.Yes(offered(o, item)), Step(parts, ms, x, w, worth(k, item), v))

# Whatever is on offer may stand here.
def offers(o: B.Offer, k: Kinds) -> Bool:
  match o k:
    case B.Offer{sand, coal, silicon, open, skip} Kinds{kc, ks, ksi, stuck}:
      imp(coal, kc) && (imp(sand, ks) && imp(silicon, ksi))

def offers_get(o: B.Offer, k: Kinds, item: M.Item, +e: M.Yes(offers(o, k)), +f: M.Yes(offered(o, item))) -> M.Yes(allow(k, item)):
  match o k item:
    case B.Offer{+sand, +coal, +silicon, open, skip} Kinds{+kc, +ks, +ksi, stuck} M.Coal{}:
      imp_get(coal, kc, one3(imp(coal, kc), imp(sand, ks), imp(silicon, ksi), e), f)
    case B.Offer{+sand, +coal, +silicon, open, skip} Kinds{+kc, +ks, +ksi, stuck} M.Sand{}:
      imp_get(sand, ks, two3(imp(coal, kc), imp(sand, ks), imp(silicon, ksi), e), f)
    case B.Offer{+sand, +coal, +silicon, open, skip} Kinds{+kc, +ks, +ksi, stuck} M.Silicon{}:
      imp_get(silicon, ksi, three3(imp(coal, kc), imp(sand, ks), imp(silicon, ksi), e), f)

def emit_ok(got: Maybe<&2, B.Found>, +parts: +List<B.Part>, +ms: +List<Mark>, +x: Maybe<&2, Nat>, +t: B.Tick, +k: Kinds, +f: B.From, +o: B.Offer,
  +w: B.Work, +hw: M.Yes(sane(parts, ms, w)), +ho: M.Yes(offers(o, k)), g: Spotted(got, parts, ms, k, f, o)) ->
    Went(B.emit(got, parts, t, f, w), parts, ms, x, k, o, w):
  match got:
    case None{}:
      Unit{}
    case Some{B.Found{j, +to, +dir, +item}}:
      (+a, b) = g
      (a, hand_ok(3n, parts, ms, x, t, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, B.cells_of(w), to), dir, f, item, w,
        worth(k, item), hw, {==}, {==}, imp_get(allow(k, item), flow1(parts, ms, k, Some{to}, dir, f, item), b, offers_get(o, k, item, ho, a))))

def unload_ok(+parts: +List<B.Part>, +ms: +List<Mark>, +x: Maybe<&2, Nat>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +turn: Nat, +k: Kinds,
  +o: B.Offer, +w: B.Work, +hw: M.Yes(sane(parts, ms, w)), +ho: M.Yes(offers(o, k)),
  +h: M.Yes(around(near, open_of(o), parts, ms, k, B.plain(i)))) -> Went(B.unload(parts, t, i, near, turn, o, w), parts, ms, x, k, o, w):
  emit_ok(B.scan(near, turn, parts, B.cells_of(w), B.plain(i), o), parts, ms, x, t, k, B.plain(i), o, w, hw, ho,
    scan_ok(near, turn, parts, ms, B.cells_of(w), k, B.plain(i), o, h))

# ---- Routers ----

# The old cell bounds the new one, and nothing else changed.
def kept_same(+parts: +List<B.Part>, +ms: +List<Mark>, +i: Nat, +p: B.Part, +m: Mark, +w: B.Work, +b: Nat, +c: B.Cell,
  +hw: M.Yes(sane(parts, ms, w)), +hc: M.Yes(hold(parts, ms, i, p, m, c)), +le: T.Le(mass(p, m, c), b)) ->
    Kept(parts, ms, i, p, m, w, b, B.Moved{c, w}):
  (hc, (hw, (A.add_le_add_l(energy(parts, ms, Some{i}, w), mass(p, m, c), b, le), A.le_refl(owing(parts, ms, w)))))

# n silicon went and none is left.
def kept_gone(+parts: +List<B.Part>, +ms: +List<Mark>, +i: Nat, +p: B.Part, +m: Mark, +w: B.Work, +v: B.Work, +n: Nat, +c: B.Cell,
  +a: Step(parts, ms, Some{i}, w, n, v), +hc: M.Yes(hold(parts, ms, i, p, m, c)), +e: {0n == progress_of(c) : Nat},
  +le: T.Le(silicons(m, c), 0n)) -> Kept(parts, ms, i, p, m, w, Nat.mul(40n, n), B.Moved{c, v}):
  kept_more(parts, ms, i, p, m, w, Nat.add(Nat.mul(40n, n), 0n), Nat.mul(40n, n), B.Moved{c, v},
    A.le_of_eq(Nat.add(Nat.mul(40n, n), 0n), Nat.mul(40n, n), A.add_zero(Nat.mul(40n, n))),
    kept_after(parts, ms, i, p, m, w, v, n, 0n, B.Moved{c, v}, a,
      kept_still(parts, ms, i, p, m, v, 0n, c, sane_after(parts, ms, Some{i}, w, n, v, a), hc, e, le)))

def hub_sent_ok(go: Bool, item: M.Item, +parts: +List<B.Part>, +ms: +List<Mark>, +t: B.Tick, +i: Nat, +p: B.Part, +m: Mark, +from: Nat, +gate: Bool, +age: Nat,
  +sand: Nat, +coal: Nat, +silicon: Nat, +j: Nat, +to: Nat, +dir: Game.Rot, +w: B.Work, +hw: M.Yes(sane(parts, ms, w)),
  +al: M.Yes(allow(main_of(m), item)), +fl: M.Yes(flow1(parts, ms, main_of(m), Some{to}, dir, B.plain(i), item))) ->
    Kept(parts, ms, i, p, m, w, Nat.mul(40n, worth(main_of(m), item)),
      B.hub_send(go, parts, t, i, item, from, gate, age, sand, coal, silicon, j, to, dir, w)):
  match go item:
    case True{} M.Sand{}:
      kept_gone(parts, ms, i, p, m, w, B.hand(3n, parts, t, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, B.cells_of(w), to), dir, B.plain(i), M.Sand{}, w),
        worth(main_of(m), M.Sand{}), B.Held{None{}, 0n, False{}, 0n, 1n+j, coal, silicon},
        hand_ok(3n, parts, ms, Some{i}, t, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, B.cells_of(w), to), dir, B.plain(i), M.Sand{}, w,
          worth(main_of(m), M.Sand{}), hw, {==}, {==}, fl), {==}, {==}, {==})
    case True{} M.Coal{}:
      kept_gone(parts, ms, i, p, m, w, B.hand(3n, parts, t, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, B.cells_of(w), to), dir, B.plain(i), M.Coal{}, w),
        worth(main_of(m), M.Coal{}), B.Held{None{}, 0n, False{}, 0n, sand, 1n+j, silicon},
        hand_ok(3n, parts, ms, Some{i}, t, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, B.cells_of(w), to), dir, B.plain(i), M.Coal{}, w,
          worth(main_of(m), M.Coal{}), hw, {==}, {==}, fl), {==}, {==}, {==})
    case True{} M.Silicon{}:
      kept_gone(parts, ms, i, p, m, w, B.hand(3n, parts, t, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, B.cells_of(w), to), dir, B.plain(i), M.Silicon{}, w),
        worth(main_of(m), M.Silicon{}), B.Held{None{}, 0n, False{}, 0n, sand, coal, 1n+j},
        hand_ok(3n, parts, ms, Some{i}, t, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, B.cells_of(w), to), dir, B.plain(i), M.Silicon{}, w,
          worth(main_of(m), M.Silicon{}), hw, {==}, {==}, fl), {==}, {==}, {==})
    case False{} +item:
      kept_still(parts, ms, i, p, m, w, worth(main_of(m), item), B.Held{Some{item}, from, gate, age, sand, coal, silicon}, hw, al, {==},
        A.le_refl(worth(main_of(m), item)))

def is_only(item: M.Item, it: M.Item, +skip: Maybe<&2, Nat>, e: M.Yes(offered(B.only(item, skip), it))) -> {item == it : M.Item}:
  match item it:
    case M.Coal{} M.Coal{}:
      {==}
    case M.Coal{} M.Sand{}:
      Empty.absurd({M.Coal{} == M.Sand{} : M.Item}, M.clash(e))
    case M.Coal{} M.Silicon{}:
      Empty.absurd({M.Coal{} == M.Silicon{} : M.Item}, M.clash(e))
    case M.Sand{} M.Coal{}:
      Empty.absurd({M.Sand{} == M.Coal{} : M.Item}, M.clash(e))
    case M.Sand{} M.Sand{}:
      {==}
    case M.Sand{} M.Silicon{}:
      Empty.absurd({M.Sand{} == M.Silicon{} : M.Item}, M.clash(e))
    case M.Silicon{} M.Coal{}:
      Empty.absurd({M.Silicon{} == M.Coal{} : M.Item}, M.clash(e))
    case M.Silicon{} M.Sand{}:
      Empty.absurd({M.Silicon{} == M.Sand{} : M.Item}, M.clash(e))
    case M.Silicon{} M.Silicon{}:
      {==}

def only_offers(item: M.Item, +skip: Maybe<&2, Nat>, k: Kinds, h: M.Yes(allow(k, item))) -> M.Yes(offers(B.only(item, skip), k)):
  match item k:
    case M.Coal{} Kinds{+c, +s, +si, st}:
      M.joined(c, True{}, h, {==})
    case M.Sand{} Kinds{+c, +s, +si, st}:
      M.joined(s, True{}, h, {==})
    case M.Silicon{} Kinds{+c, +s, +si, st}:
      h

def only_open(item: M.Item, +skip: Maybe<&2, Nat>) -> {B.all_sides() == open_of(B.only(item, skip)) : B.Sides}:
  match item:
    case M.Coal{}:
      {==}
    case M.Sand{}:
      {==}
    case M.Silicon{}:
      {==}

def hub_go_ok(got: Maybe<&2, B.Found>, +item: M.Item, +skip: Maybe<&2, Nat>, +parts: +List<B.Part>, +ms: +List<Mark>, +t: B.Tick, +i: Nat, +p: B.Part, +m: Mark, +from: Nat,
  +gate: Bool, +age: Nat, +sand: Nat, +coal: Nat, +silicon: Nat, +w: B.Work, +hw: M.Yes(sane(parts, ms, w)),
  +al: M.Yes(allow(main_of(m), item)), g: Spotted(got, parts, ms, main_of(m), B.plain(i), B.only(item, skip))) ->
    Kept(parts, ms, i, p, m, w, Nat.mul(40n, worth(main_of(m), item)),
      B.hub_go(got, parts, t, i, item, from, gate, age, sand, coal, silicon, w)):
  match got:
    case None{}:
      kept_still(parts, ms, i, p, m, w, worth(main_of(m), item), B.Held{Some{item}, from, gate, age, sand, coal, silicon}, hw, al, {==},
        A.le_refl(worth(main_of(m), item)))
    case Some{B.Found{+j, +to, +dir, +it}}:
      (a, +b) = g
      hub_sent_ok(Nat.is_le(8n, age) || Bool.not(B.slow(List.get(&2, B.Part, parts, to))), item, parts, ms, t, i, p, m, from, gate, age, sand, coal,
        silicon, j, to, dir, w, hw, al, imp_get(allow(main_of(m), item), flow1(parts, ms, main_of(m), Some{to}, dir, B.plain(i), item),
          (%Equal.sym(M.Item, item, it, is_only(item, it, skip, a)) :
            M.Yes(imp(allow(main_of(m), _), flow1(parts, ms, main_of(m), Some{to}, dir, B.plain(i), _)))
          b), al))

def hub_update(held: Maybe<&2, M.Item>, +parts: +List<B.Part>, +ms: +List<Mark>, +t: B.Tick, +i: Nat, +p: B.Part, +m: Mark, +from: Nat,
  +gate: Bool, +age: Nat, +sand: Nat, +coal: Nat, +silicon: Nat, +near: +List<B.Way>, +w: B.Work, +hw: M.Yes(sane(parts, ms, w)),
  +hc: M.Yes(held_ok(main_of(m), held)), +ar: M.Yes(around(near, B.all_sides(), parts, ms, main_of(m), B.plain(i)))) ->
    Kept(parts, ms, i, p, m, w, Nat.mul(40n, held_worth(main_of(m), held)),
      B.hub(held, from, gate, age, sand, coal, silicon, parts, t, i, near, w)):
  match held:
    case None{}:
      kept_still(parts, ms, i, p, m, w, 0n, B.Held{None{}, from, gate, age, sand, coal, silicon}, hw, {==}, {==}, {==})
    case Some{+a}:
      +sk = B.skip_if(gate, from)
      hub_go_ok(B.scan(near, B.cycle(a, sand, coal, silicon), parts, B.cells_of(w), B.plain(i), B.only(a, sk)), a, sk,
        parts, ms, t, i, p, m, from, gate, Nat.min(8n, 1n+age), sand, coal, silicon, w, hw, hc,
        scan_ok(near, B.cycle(a, sand, coal, silicon), parts, ms, B.cells_of(w), main_of(m), B.plain(i), B.only(a, sk),
          (%only_open(a, sk) : M.Yes(around(near, _, parts, ms, main_of(m), B.plain(i)))
          ar)))

# ---- Junctions ----

# A lane or a buffer from which items may have gone. c is what the work and it may weigh.
def Past(+parts: +List<B.Part>, +ms: +List<Mark>, +i: Nat, +k: Kinds, +w: B.Work, +b: Nat, r: B.Passed) -> Data:
  match r:
    case B.Passed{+rest, +v}:
      M.Both(M.Yes(queue_ok(k, rest)), M.Both(M.Yes(sane(parts, ms, v)),
        M.Both(T.Le(Nat.add(energy(parts, ms, Some{i}, v), Nat.mul(40n, queue_worth(k, rest))), Nat.add(energy(parts, ms, Some{i}, w), Nat.mul(40n, b))),
          T.Le(owing(parts, ms, v), owing(parts, ms, w)))))

def past_still(+parts: +List<B.Part>, +ms: +List<Mark>, +i: Nat, +k: Kinds, +w: B.Work, +q: +List<B.Parcel>, +hw: M.Yes(sane(parts, ms, w)),
  +hq: M.Yes(queue_ok(k, q))) -> Past(parts, ms, i, k, w, queue_worth(k, q), B.Passed{q, w}):
  (hq, (hw, (A.le_refl(Nat.add(energy(parts, ms, Some{i}, w), Nat.mul(40n, queue_worth(k, q)))), A.le_refl(owing(parts, ms, w)))))

def lane_go_ok(got: Maybe<&2, B.Work>, +parts: +List<B.Part>, +ms: +List<Mark>, +i: Nat, +k: Kinds, +item: M.Item, +age: Nat, +rest: +List<B.Parcel>, +w: B.Work,
  +hw: M.Yes(sane(parts, ms, w)), +hq: M.Yes(queue_ok(k, Con{B.Parcel{item, age}, rest})), g: Maybe_step(parts, ms, Some{i}, w, worth(k, item), got)) ->
    Past(parts, ms, i, k, w, Nat.add(worth(k, item), queue_worth(k, rest)), B.lane_go(got, item, age, rest, w)):
  match got:
    case Some{+v}:
      (sv, g2) = g
      (+e, o) = g2
      (M.right(allow(k, item), queue_ok(k, rest), hq), (sv, (T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{40n, T.V{1n}}}, T.Plus{T.V{2n}, T.Times{40n, T.Plus{T.V{3n}, T.V{1n}}}}},
        [T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.Times{40n, T.V{3n}}}}], [energy(parts, ms, Some{i}, v), queue_worth(k, rest), energy(parts, ms, Some{i}, w), worth(k, item)],
        (e, Unit{}), {==}), o)))
    case None{}:
      past_still(parts, ms, i, k, w, Con{B.Parcel{item, age}, rest}, hw, hq)

def ripe_ok(ripe: Bool, +parts: +List<B.Part>, +ms: +List<Mark>, +x: Maybe<&2, Nat>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: M.Item,
  +w: B.Work, +c: Nat, +hw: M.Yes(sane(parts, ms, w)), +sp: M.Yes(spill(3n, parts, ms, to, B.part_at(parts, to), dir, f, item, c))) ->
    Maybe_step(parts, ms, x, w, c, B.ripe_give(ripe, parts, t, to, dir, f, item, w)):
  match ripe:
    case True{}:
      give_ok(parts, ms, x, t, to, dir, f, item, w, c, hw, sp)
    case False{}:
      Unit{}

def lane_ok(q: +List<B.Parcel>, +wait: Nat, +parts: +List<B.Part>, +ms: +List<Mark>, +t: B.Tick, +i: Nat, +k: Kinds, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From,
  +w: B.Work, +hw: M.Yes(sane(parts, ms, w)), +hq: M.Yes(queue_ok(k, q)), +fl: M.Yes(flow(parts, ms, k, to, dir, f))) ->
    Past(parts, ms, i, k, w, queue_worth(k, q), B.lane(q, wait, parts, t, to, dir, f, w)):
  match q:
    case Nil{}:
      past_still(parts, ms, i, k, w, Nil{}, hw, hq)
    case Con{B.Parcel{+item, +age}, +rest}:
      lane_go_ok(B.ripe_give(Nat.is_le(wait, age), parts, t, to, dir, f, item, w), parts, ms, i, k, item, age, rest, w, hw, hq,
        ripe_ok(Nat.is_le(wait, age), parts, ms, Some{i}, t, to, dir, f, item, w, worth(k, item), hw,
          flow_get(parts, ms, k, to, dir, f, item, fl, M.left(allow(k, item), queue_ok(k, rest), hq))))

def older_ok(+k: Kinds, q: +List<B.Parcel>, +cap: Nat, +h: M.Yes(queue_ok(k, q))) -> M.Yes(queue_ok(k, B.older(q, cap))):
  match q:
    case Nil{}:
      {==}
    case Con{B.Parcel{+item, age}, +rest}:
      M.joined(allow(k, item), queue_ok(k, B.older(rest, cap)), M.left(allow(k, item), queue_ok(k, rest), h),
        older_ok(k, rest, cap, M.right(allow(k, item), queue_ok(k, rest), h)))

def older_worth(+k: Kinds, q: +List<B.Parcel>, +cap: Nat) -> {queue_worth(k, B.older(q, cap)) == queue_worth(k, q) : Nat}:
  match q:
    case Nil{}:
      {==}
    case Con{B.Parcel{+item, age}, +rest}:
      Equal.cong(Nat, Nat, z => Nat.add(worth(k, item), z), queue_worth(k, B.older(rest, cap)), queue_worth(k, rest), older_worth(k, rest, cap))

# The lanes updated so far hold `have` silicon and held b.
def Ledger(+parts: +List<B.Part>, +ms: +List<Mark>, +i: Nat, +w: B.Work, +v: B.Work, +have: Nat, +b: Nat) -> Data:
  M.Both(M.Yes(sane(parts, ms, v)), M.Both(T.Le(Nat.add(energy(parts, ms, Some{i}, v), Nat.mul(40n, have)),
    Nat.add(energy(parts, ms, Some{i}, w), Nat.mul(40n, b))), T.Le(owing(parts, ms, v), owing(parts, ms, w))))

def ledger_add(+parts: +List<B.Part>, +ms: +List<Mark>, +i: Nat, +w: B.Work, +v: B.Work, +u: B.Work, +have: Nat, +b: Nat, +k: Kinds, +rest: +List<B.Parcel>, +q: Nat,
  a: Ledger(parts, ms, i, w, v, have, b), p: Past(parts, ms, i, k, v, q, B.Passed{rest, u})) ->
    Ledger(parts, ms, i, w, u, Nat.add(have, queue_worth(k, rest)), Nat.add(b, q)):
  (s1, a2) = a
  (+e1, o1) = a2
  (q2, p2) = p
  (s2, p3) = p2
  (+e2, o2) = p3
  (s2, (T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{40n, T.Plus{T.V{1n}, T.V{2n}}}}, T.Plus{T.V{3n}, T.Times{40n, T.Plus{T.V{4n}, T.V{5n}}}}},
    [T.Claim{T.Plus{T.V{6n}, T.Times{40n, T.V{1n}}}, T.Plus{T.V{3n}, T.Times{40n, T.V{4n}}}},
      T.Claim{T.Plus{T.V{0n}, T.Times{40n, T.V{2n}}}, T.Plus{T.V{6n}, T.Times{40n, T.V{5n}}}}],
    [energy(parts, ms, Some{i}, u), have, queue_worth(k, rest), energy(parts, ms, Some{i}, w), b, q, energy(parts, ms, Some{i}, v)],
    (e1, (e2, Unit{})), {==}), A.le_trans(owing(parts, ms, u), owing(parts, ms, v), owing(parts, ms, w), o2, o1)))

def past_sane(+parts: +List<B.Part>, +ms: +List<Mark>, +i: Nat, +k: Kinds, +v: B.Work, +q: Nat, +rest: +List<B.Parcel>, +u: B.Work,
  p: Past(parts, ms, i, k, v, q, B.Passed{rest, u})) -> M.Yes(sane(parts, ms, u)):
  (q2, p2) = p
  (s2, p3) = p2
  s2

def past_queue(+parts: +List<B.Part>, +ms: +List<Mark>, +i: Nat, +k: Kinds, +v: B.Work, +q: Nat, +rest: +List<B.Parcel>, +u: B.Work,
  p: Past(parts, ms, i, k, v, q, B.Passed{rest, u})) -> M.Yes(queue_ok(k, rest)):
  (q2, p2) = p
  q2

def lanes_done(+parts: +List<B.Part>, +ms: +List<Mark>, +i: Nat, +p: B.Part, +m: Mark, +w: B.Work, +u: B.Work, +tock: Bool,
  +e: +List<B.Parcel>, +n: +List<B.Parcel>, +w2: +List<B.Parcel>, +s: +List<B.Parcel>,
  +qe: Nat, +qn: Nat, +qw: Nat, +qs: Nat, +oe: M.Yes(queue_ok(slot(m, Game.East{}), e)), +on: M.Yes(queue_ok(slot(m, Game.North{}), n)),
  +ow: M.Yes(queue_ok(slot(m, Game.West{}), w2)), +os: M.Yes(queue_ok(slot(m, Game.South{}), s)),
  a: Ledger(parts, ms, i, w, u, Nat.add(Nat.add(Nat.add(queue_worth(slot(m, Game.East{}), e), queue_worth(slot(m, Game.North{}), n)),
    queue_worth(slot(m, Game.West{}), w2)), queue_worth(slot(m, Game.South{}), s)), Nat.add(Nat.add(Nat.add(qe, qn), qw), qs))) ->
    Kept(parts, ms, i, p, m, w, Nat.mul(40n, Nat.add(qe, Nat.add(qn, Nat.add(qw, qs)))),
      B.Moved{B.Lanes{tock, B.older(e, 26n), B.older(n, 26n), B.older(w2, 26n), B.older(s, 26n)}, u}):
  (su, a2) = a
  (+le, o) = a2
  +ke = slot(m, Game.East{})
  +kn = slot(m, Game.North{})
  +kw = slot(m, Game.West{})
  +ks = slot(m, Game.South{})
  +c = {B.Lanes{tock, B.older(e, 26n), B.older(n, 26n), B.older(w2, 26n), B.older(s, 26n)} : B.Cell}
  (lanes_mk(m, B.older(e, 26n), B.older(n, 26n), B.older(w2, 26n), B.older(s, 26n), older_ok(ke, e, 26n, oe), older_ok(kn, n, 26n, on),
    older_ok(kw, w2, 26n, ow), older_ok(ks, s, 26n, os)), (su, (
    (%Equal.sym(Nat, mass(p, m, c), Nat.mul(40n, silicons(m, c)), flat_mass(p, m, c, {==})) :
      T.Le(Nat.add(energy(parts, ms, Some{i}, u), _), Nat.add(energy(parts, ms, Some{i}, w), Nat.mul(40n, Nat.add(qe, Nat.add(qn, Nat.add(qw, qs))))))
    %Equal.sym(Nat, queue_worth(ke, B.older(e, 26n)), queue_worth(ke, e), older_worth(ke, e, 26n)) :
      T.Le(Nat.add(energy(parts, ms, Some{i}, u), Nat.mul(40n, Nat.add(_, Nat.add(queue_worth(kn, B.older(n, 26n)), Nat.add(queue_worth(kw, B.older(w2, 26n)), queue_worth(ks, B.older(s, 26n))))))),
        Nat.add(energy(parts, ms, Some{i}, w), Nat.mul(40n, Nat.add(qe, Nat.add(qn, Nat.add(qw, qs))))))
    %Equal.sym(Nat, queue_worth(kn, B.older(n, 26n)), queue_worth(kn, n), older_worth(kn, n, 26n)) :
      T.Le(Nat.add(energy(parts, ms, Some{i}, u), Nat.mul(40n, Nat.add(queue_worth(ke, e), Nat.add(_, Nat.add(queue_worth(kw, B.older(w2, 26n)), queue_worth(ks, B.older(s, 26n))))))),
        Nat.add(energy(parts, ms, Some{i}, w), Nat.mul(40n, Nat.add(qe, Nat.add(qn, Nat.add(qw, qs))))))
    %Equal.sym(Nat, queue_worth(kw, B.older(w2, 26n)), queue_worth(kw, w2), older_worth(kw, w2, 26n)) :
      T.Le(Nat.add(energy(parts, ms, Some{i}, u), Nat.mul(40n, Nat.add(queue_worth(ke, e), Nat.add(queue_worth(kn, n), Nat.add(_, queue_worth(ks, B.older(s, 26n))))))),
        Nat.add(energy(parts, ms, Some{i}, w), Nat.mul(40n, Nat.add(qe, Nat.add(qn, Nat.add(qw, qs))))))
    %Equal.sym(Nat, queue_worth(ks, B.older(s, 26n)), queue_worth(ks, s), older_worth(ks, s, 26n)) :
      T.Le(Nat.add(energy(parts, ms, Some{i}, u), Nat.mul(40n, Nat.add(queue_worth(ke, e), Nat.add(queue_worth(kn, n), Nat.add(queue_worth(kw, w2), _))))),
        Nat.add(energy(parts, ms, Some{i}, w), Nat.mul(40n, Nat.add(qe, Nat.add(qn, Nat.add(qw, qs))))))
    T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{40n, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}},
        T.Plus{T.V{5n}, T.Times{40n, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.Plus{T.V{8n}, T.V{9n}}}}}}},
      [T.Claim{T.Plus{T.V{0n}, T.Times{40n, T.Plus{T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.V{3n}}, T.V{4n}}}},
        T.Plus{T.V{5n}, T.Times{40n, T.Plus{T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.V{8n}}, T.V{9n}}}}}],
      [energy(parts, ms, Some{i}, u), queue_worth(ke, e), queue_worth(kn, n), queue_worth(kw, w2), queue_worth(ks, s), energy(parts, ms, Some{i}, w), qe, qn, qw, qs],
      (le, Unit{}), {==})), o)))

def past_ledger(+parts: +List<B.Part>, +ms: +List<Mark>, +i: Nat, +w: B.Work, +u: B.Work, +k: Kinds, +rest: +List<B.Parcel>, +q: Nat,
  p: Past(parts, ms, i, k, w, q, B.Passed{rest, u})) -> Ledger(parts, ms, i, w, u, queue_worth(k, rest), q):
  (q2, p2) = p
  p2

def cross_s_ok(r: B.Passed, +parts: +List<B.Part>, +ms: +List<Mark>, +t: B.Tick, +i: Nat, +p: B.Part, +m: Mark, +near: B.Four, +w: B.Work, +e: +List<B.Parcel>, +n: +List<B.Parcel>, +w2: +List<B.Parcel>, +v: B.Work, +qe: Nat, +qn: Nat, +qw: Nat, +qs: Nat, +o0: M.Yes(queue_ok(slot(m, Game.East{}), e)), +o1: M.Yes(queue_ok(slot(m, Game.North{}), n)), +o2: M.Yes(queue_ok(slot(m, Game.West{}), w2)), a: Ledger(parts, ms, i, w, v, Nat.add(Nat.add(queue_worth(slot(m, Game.East{}), e), queue_worth(slot(m, Game.North{}), n)), queue_worth(slot(m, Game.West{}), w2)), Nat.add(Nat.add(qe, qn), qw)), g: Past(parts, ms, i, slot(m, Game.South{}), v, qs, r)) ->
    Kept(parts, ms, i, p, m, w, Nat.mul(40n, Nat.add(qe, Nat.add(qn, Nat.add(qw, qs)))), B.cross_s(r, e, n, w2, t)):
  match r:
    case B.Passed{+s, +u}:
      +h = g
      lanes_done(parts, ms, i, p, m, w, u, B.tock_of(t), e, n, w2, s, qe, qn, qw, qs, o0, o1, o2, past_queue(parts, ms, i, slot(m, Game.South{}), v, qs, s, u, h), ledger_add(parts, ms, i, w, v, u, Nat.add(Nat.add(queue_worth(slot(m, Game.East{}), e), queue_worth(slot(m, Game.North{}), n)), queue_worth(slot(m, Game.West{}), w2)), Nat.add(Nat.add(qe, qn), qw), slot(m, Game.South{}), s, qs, a, h))

def cross_w_ok(r: B.Passed, +parts: +List<B.Part>, +ms: +List<Mark>, +t: B.Tick, +i: Nat, +p: B.Part, +m: Mark, +near: B.Four, +w: B.Work, +e: +List<B.Parcel>, +n: +List<B.Parcel>, +v: B.Work, +qe: Nat, +qn: Nat, +qw: Nat, +s: +List<B.Parcel>, +o0: M.Yes(queue_ok(slot(m, Game.East{}), e)), +o1: M.Yes(queue_ok(slot(m, Game.North{}), n)), +o3: M.Yes(queue_ok(slot(m, Game.South{}), s)), +f3: M.Yes(flow(parts, ms, slot(m, Game.South{}), B.pick4(near, Game.South{}), Game.South{}, B.plain(i))), a: Ledger(parts, ms, i, w, v, Nat.add(queue_worth(slot(m, Game.East{}), e), queue_worth(slot(m, Game.North{}), n)), Nat.add(qe, qn)), g: Past(parts, ms, i, slot(m, Game.West{}), v, qw, r)) ->
    Kept(parts, ms, i, p, m, w, Nat.mul(40n, Nat.add(qe, Nat.add(qn, Nat.add(qw, queue_worth(slot(m, Game.South{}), s))))), B.cross_w(r, e, n, s, parts, t, i, near)):
  match r:
    case B.Passed{+w2, +u}:
      +h = g
      cross_s_ok(B.lane(s, 26n, parts, t, B.pick4(near, Game.South{}), Game.South{}, B.plain(i), u), parts, ms, t, i, p, m, near, w, e, n, w2, u, qe, qn, qw, queue_worth(slot(m, Game.South{}), s), o0, o1, past_queue(parts, ms, i, slot(m, Game.West{}), v, qw, w2, u, h), ledger_add(parts, ms, i, w, v, u, Nat.add(queue_worth(slot(m, Game.East{}), e), queue_worth(slot(m, Game.North{}), n)), Nat.add(qe, qn), slot(m, Game.West{}), w2, qw, a, h), lane_ok(s, 26n, parts, ms, t, i, slot(m, Game.South{}), B.pick4(near, Game.South{}), Game.South{}, B.plain(i), u, past_sane(parts, ms, i, slot(m, Game.West{}), v, qw, w2, u, h), o3, f3))

def cross_n_ok(r: B.Passed, +parts: +List<B.Part>, +ms: +List<Mark>, +t: B.Tick, +i: Nat, +p: B.Part, +m: Mark, +near: B.Four, +w: B.Work, +e: +List<B.Parcel>, +v: B.Work, +qe: Nat, +qn: Nat, +w2: +List<B.Parcel>, +s: +List<B.Parcel>, +o0: M.Yes(queue_ok(slot(m, Game.East{}), e)), +o2: M.Yes(queue_ok(slot(m, Game.West{}), w2)), +o3: M.Yes(queue_ok(slot(m, Game.South{}), s)), +f2: M.Yes(flow(parts, ms, slot(m, Game.West{}), B.pick4(near, Game.West{}), Game.West{}, B.plain(i))), +f3: M.Yes(flow(parts, ms, slot(m, Game.South{}), B.pick4(near, Game.South{}), Game.South{}, B.plain(i))), a: Ledger(parts, ms, i, w, v, queue_worth(slot(m, Game.East{}), e), qe), g: Past(parts, ms, i, slot(m, Game.North{}), v, qn, r)) ->
    Kept(parts, ms, i, p, m, w, Nat.mul(40n, Nat.add(qe, Nat.add(qn, Nat.add(queue_worth(slot(m, Game.West{}), w2), queue_worth(slot(m, Game.South{}), s))))), B.cross_n(r, e, w2, s, parts, t, i, near)):
  match r:
    case B.Passed{+n, +u}:
      +h = g
      cross_w_ok(B.lane(w2, 26n, parts, t, B.pick4(near, Game.West{}), Game.West{}, B.plain(i), u), parts, ms, t, i, p, m, near, w, e, n, u, qe, qn, queue_worth(slot(m, Game.West{}), w2), s, o0, past_queue(parts, ms, i, slot(m, Game.North{}), v, qn, n, u, h), o3, f3, ledger_add(parts, ms, i, w, v, u, queue_worth(slot(m, Game.East{}), e), qe, slot(m, Game.North{}), n, qn, a, h), lane_ok(w2, 26n, parts, ms, t, i, slot(m, Game.West{}), B.pick4(near, Game.West{}), Game.West{}, B.plain(i), u, past_sane(parts, ms, i, slot(m, Game.North{}), v, qn, n, u, h), o2, f2))

def cross_e_ok(r: B.Passed, +parts: +List<B.Part>, +ms: +List<Mark>, +t: B.Tick, +i: Nat, +p: B.Part, +m: Mark, +near: B.Four, +w: B.Work, +qe: Nat, +n: +List<B.Parcel>, +w2: +List<B.Parcel>, +s: +List<B.Parcel>, +o1: M.Yes(queue_ok(slot(m, Game.North{}), n)), +o2: M.Yes(queue_ok(slot(m, Game.West{}), w2)), +o3: M.Yes(queue_ok(slot(m, Game.South{}), s)), +f1: M.Yes(flow(parts, ms, slot(m, Game.North{}), B.pick4(near, Game.North{}), Game.North{}, B.plain(i))), +f2: M.Yes(flow(parts, ms, slot(m, Game.West{}), B.pick4(near, Game.West{}), Game.West{}, B.plain(i))), +f3: M.Yes(flow(parts, ms, slot(m, Game.South{}), B.pick4(near, Game.South{}), Game.South{}, B.plain(i))), g: Past(parts, ms, i, slot(m, Game.East{}), w, qe, r)) ->
    Kept(parts, ms, i, p, m, w, Nat.mul(40n, Nat.add(qe, Nat.add(queue_worth(slot(m, Game.North{}), n), Nat.add(queue_worth(slot(m, Game.West{}), w2), queue_worth(slot(m, Game.South{}), s))))), B.cross_e(r, n, w2, s, parts, t, i, near)):
  match r:
    case B.Passed{+e, +u}:
      +h = g
      cross_n_ok(B.lane(n, 26n, parts, t, B.pick4(near, Game.North{}), Game.North{}, B.plain(i), u), parts, ms, t, i, p, m, near, w, e, u, qe, queue_worth(slot(m, Game.North{}), n), w2, s, past_queue(parts, ms, i, slot(m, Game.East{}), w, qe, e, u, h), o2, o3, f2, f3, past_ledger(parts, ms, i, w, u, slot(m, Game.East{}), e, qe, h), lane_ok(n, 26n, parts, ms, t, i, slot(m, Game.North{}), B.pick4(near, Game.North{}), Game.North{}, B.plain(i), u, past_sane(parts, ms, i, slot(m, Game.East{}), w, qe, e, u, h), o1, f1))

def cross_update(+parts: +List<B.Part>, +ms: +List<Mark>, +t: B.Tick, +i: Nat, +p: B.Part, +m: Mark, +near: B.Four, +w: B.Work, +hw: M.Yes(sane(parts, ms, w)),
  +e: +List<B.Parcel>, +n: +List<B.Parcel>, +w2: +List<B.Parcel>, +s: +List<B.Parcel>, +h: M.Yes(lanes4(m, e, n, w2, s)), +sd: M.Yes(sends(parts, ms, i, B.Cross{near}, m))) ->
    Kept(parts, ms, i, p, m, w, Nat.mul(40n, silicons(m, B.Lanes{True{}, e, n, w2, s})), B.cross(e, n, w2, s, parts, t, i, near, w)):
  +fr = M.right(flow(parts, ms, slot(m, Game.East{}), B.pick4(near, Game.East{}), Game.East{}, B.plain(i)), flow(parts, ms, slot(m, Game.North{}), B.pick4(near, Game.North{}), Game.North{}, B.plain(i)) && (flow(parts, ms, slot(m, Game.West{}), B.pick4(near, Game.West{}), Game.West{}, B.plain(i)) && flow(parts, ms, slot(m, Game.South{}), B.pick4(near, Game.South{}), Game.South{}, B.plain(i))), sd)
  cross_e_ok(B.lane(e, 26n, parts, t, B.pick4(near, Game.East{}), Game.East{}, B.plain(i), w), parts, ms, t, i, p, m, near, w, queue_worth(slot(m, Game.East{}), e), n, w2, s, lanes_n(m, e, n, w2, s, h), lanes_w(m, e, n, w2, s, h), lanes_s(m, e, n, w2, s, h), one3(flow(parts, ms, slot(m, Game.North{}), B.pick4(near, Game.North{}), Game.North{}, B.plain(i)), flow(parts, ms, slot(m, Game.West{}), B.pick4(near, Game.West{}), Game.West{}, B.plain(i)), flow(parts, ms, slot(m, Game.South{}), B.pick4(near, Game.South{}), Game.South{}, B.plain(i)), fr), two3(flow(parts, ms, slot(m, Game.North{}), B.pick4(near, Game.North{}), Game.North{}, B.plain(i)), flow(parts, ms, slot(m, Game.West{}), B.pick4(near, Game.West{}), Game.West{}, B.plain(i)), flow(parts, ms, slot(m, Game.South{}), B.pick4(near, Game.South{}), Game.South{}, B.plain(i)), fr), three3(flow(parts, ms, slot(m, Game.North{}), B.pick4(near, Game.North{}), Game.North{}, B.plain(i)), flow(parts, ms, slot(m, Game.West{}), B.pick4(near, Game.West{}), Game.West{}, B.plain(i)), flow(parts, ms, slot(m, Game.South{}), B.pick4(near, Game.South{}), Game.South{}, B.plain(i)), fr),
    lane_ok(e, 26n, parts, ms, t, i, slot(m, Game.East{}), B.pick4(near, Game.East{}), Game.East{}, B.plain(i), w, hw, lanes_e(m, e, n, w2, s, h), M.left(flow(parts, ms, slot(m, Game.East{}), B.pick4(near, Game.East{}), Game.East{}, B.plain(i)), flow(parts, ms, slot(m, Game.North{}), B.pick4(near, Game.North{}), Game.North{}, B.plain(i)) && (flow(parts, ms, slot(m, Game.West{}), B.pick4(near, Game.West{}), Game.West{}, B.plain(i)) && flow(parts, ms, slot(m, Game.South{}), B.pick4(near, Game.South{}), Game.South{}, B.plain(i))), sd)))

# ---- Bridges and phase conveyors ----

def Drew(+k: Kinds, +n: Nat, r: B.Taken) -> Data:
  match r:
    case B.Taken{+item, sand, coal, +silicon, take}:
      M.Both(M.Yes(store_ok(k, coal, sand, silicon)), M.Both(M.Yes(held_ok(k, item)),
        T.Le(Nat.add(held_worth(k, item), Nat.mul(silicon, worth(k, M.Silicon{}))), Nat.mul(n, worth(k, M.Silicon{})))))

def three_of(-a: Bool, -b: Bool, -c: Bool, x: M.Yes(a), y: M.Yes(b), z: M.Yes(c)) -> M.Yes(a && (b && c)):
  and3(a, b, c, x, y, z)

def take_sand_ok(sand: Nat, coal: Nat, silicon: Nat, +k: Kinds, +h: M.Yes(store_ok(k, coal, sand, silicon))) -> Drew(k, silicon, B.take_sand(sand, coal, silicon)):
  match sand coal silicon:
    case 1n++z +coal +silicon:
      (three_of(imp(some(coal), allow(k, M.Coal{})), imp(some(z), allow(k, M.Sand{})), imp(some(silicon), allow(k, M.Silicon{})),
        one3(imp(some(coal), allow(k, M.Coal{})), imp(some(1n+z), allow(k, M.Sand{})), imp(some(silicon), allow(k, M.Silicon{})), h), imp_mk(some(z), allow(k, M.Sand{}), two3(imp(some(coal), allow(k, M.Coal{})), imp(some(1n+z), allow(k, M.Sand{})), imp(some(silicon), allow(k, M.Silicon{})), h)), three3(imp(some(coal), allow(k, M.Coal{})), imp(some(1n+z), allow(k, M.Sand{})), imp(some(silicon), allow(k, M.Silicon{})), h)),
        (two3(imp(some(coal), allow(k, M.Coal{})), imp(some(1n+z), allow(k, M.Sand{})), imp(some(silicon), allow(k, M.Silicon{})), h), A.le_refl(Nat.mul(silicon, worth(k, M.Silicon{})))))
    case 0n 1n++z +silicon:
      (three_of(imp(some(z), allow(k, M.Coal{})), imp(some(0n), allow(k, M.Sand{})), imp(some(silicon), allow(k, M.Silicon{})),
        imp_mk(some(z), allow(k, M.Coal{}), one3(imp(some(1n+z), allow(k, M.Coal{})), imp(some(0n), allow(k, M.Sand{})), imp(some(silicon), allow(k, M.Silicon{})), h)), two3(imp(some(1n+z), allow(k, M.Coal{})), imp(some(0n), allow(k, M.Sand{})), imp(some(silicon), allow(k, M.Silicon{})), h), three3(imp(some(1n+z), allow(k, M.Coal{})), imp(some(0n), allow(k, M.Sand{})), imp(some(silicon), allow(k, M.Silicon{})), h)),
        (one3(imp(some(1n+z), allow(k, M.Coal{})), imp(some(0n), allow(k, M.Sand{})), imp(some(silicon), allow(k, M.Silicon{})), h), A.le_refl(Nat.mul(silicon, worth(k, M.Silicon{})))))
    case 0n 0n 1n++z:
      (three_of(imp(some(0n), allow(k, M.Coal{})), imp(some(0n), allow(k, M.Sand{})), imp(some(z), allow(k, M.Silicon{})),
        one3(imp(some(0n), allow(k, M.Coal{})), imp(some(0n), allow(k, M.Sand{})), imp(some(1n+z), allow(k, M.Silicon{})), h), two3(imp(some(0n), allow(k, M.Coal{})), imp(some(0n), allow(k, M.Sand{})), imp(some(1n+z), allow(k, M.Silicon{})), h), imp_mk(some(z), allow(k, M.Silicon{}), three3(imp(some(0n), allow(k, M.Coal{})), imp(some(0n), allow(k, M.Sand{})), imp(some(1n+z), allow(k, M.Silicon{})), h))),
        (three3(imp(some(0n), allow(k, M.Coal{})), imp(some(0n), allow(k, M.Sand{})), imp(some(1n+z), allow(k, M.Silicon{})), h), A.le_refl(Nat.mul(1n+z, worth(k, M.Silicon{})))))
    case 0n 0n 0n:
      ({==}, ({==}, {==}))

def take_coal_ok(coal: Nat, silicon: Nat, sand: Nat, +k: Kinds, +h: M.Yes(store_ok(k, coal, sand, silicon))) -> Drew(k, silicon, B.take_coal(coal, silicon, sand)):
  match coal silicon sand:
    case 1n++z +silicon +sand:
      (three_of(imp(some(z), allow(k, M.Coal{})), imp(some(sand), allow(k, M.Sand{})), imp(some(silicon), allow(k, M.Silicon{})),
        imp_mk(some(z), allow(k, M.Coal{}), one3(imp(some(1n+z), allow(k, M.Coal{})), imp(some(sand), allow(k, M.Sand{})), imp(some(silicon), allow(k, M.Silicon{})), h)), two3(imp(some(1n+z), allow(k, M.Coal{})), imp(some(sand), allow(k, M.Sand{})), imp(some(silicon), allow(k, M.Silicon{})), h), three3(imp(some(1n+z), allow(k, M.Coal{})), imp(some(sand), allow(k, M.Sand{})), imp(some(silicon), allow(k, M.Silicon{})), h)),
        (one3(imp(some(1n+z), allow(k, M.Coal{})), imp(some(sand), allow(k, M.Sand{})), imp(some(silicon), allow(k, M.Silicon{})), h), A.le_refl(Nat.mul(silicon, worth(k, M.Silicon{})))))
    case 0n 1n++z +sand:
      (three_of(imp(some(0n), allow(k, M.Coal{})), imp(some(sand), allow(k, M.Sand{})), imp(some(z), allow(k, M.Silicon{})),
        one3(imp(some(0n), allow(k, M.Coal{})), imp(some(sand), allow(k, M.Sand{})), imp(some(1n+z), allow(k, M.Silicon{})), h), two3(imp(some(0n), allow(k, M.Coal{})), imp(some(sand), allow(k, M.Sand{})), imp(some(1n+z), allow(k, M.Silicon{})), h), imp_mk(some(z), allow(k, M.Silicon{}), three3(imp(some(0n), allow(k, M.Coal{})), imp(some(sand), allow(k, M.Sand{})), imp(some(1n+z), allow(k, M.Silicon{})), h))),
        (three3(imp(some(0n), allow(k, M.Coal{})), imp(some(sand), allow(k, M.Sand{})), imp(some(1n+z), allow(k, M.Silicon{})), h), A.le_refl(Nat.mul(1n+z, worth(k, M.Silicon{})))))
    case 0n 0n 1n++z:
      (three_of(imp(some(0n), allow(k, M.Coal{})), imp(some(z), allow(k, M.Sand{})), imp(some(0n), allow(k, M.Silicon{})),
        one3(imp(some(0n), allow(k, M.Coal{})), imp(some(1n+z), allow(k, M.Sand{})), imp(some(0n), allow(k, M.Silicon{})), h), imp_mk(some(z), allow(k, M.Sand{}), two3(imp(some(0n), allow(k, M.Coal{})), imp(some(1n+z), allow(k, M.Sand{})), imp(some(0n), allow(k, M.Silicon{})), h)), three3(imp(some(0n), allow(k, M.Coal{})), imp(some(1n+z), allow(k, M.Sand{})), imp(some(0n), allow(k, M.Silicon{})), h)),
        (two3(imp(some(0n), allow(k, M.Coal{})), imp(some(1n+z), allow(k, M.Sand{})), imp(some(0n), allow(k, M.Silicon{})), h), A.le_refl(Nat.mul(0n, worth(k, M.Silicon{})))))
    case 0n 0n 0n:
      ({==}, ({==}, {==}))

def take_silicon_ok(silicon: Nat, sand: Nat, coal: Nat, +k: Kinds, +h: M.Yes(store_ok(k, coal, sand, silicon))) -> Drew(k, silicon, B.take_silicon(silicon, sand, coal)):
  match silicon sand coal:
    case 1n++z +sand +coal:
      (three_of(imp(some(coal), allow(k, M.Coal{})), imp(some(sand), allow(k, M.Sand{})), imp(some(z), allow(k, M.Silicon{})),
        one3(imp(some(coal), allow(k, M.Coal{})), imp(some(sand), allow(k, M.Sand{})), imp(some(1n+z), allow(k, M.Silicon{})), h), two3(imp(some(coal), allow(k, M.Coal{})), imp(some(sand), allow(k, M.Sand{})), imp(some(1n+z), allow(k, M.Silicon{})), h), imp_mk(some(z), allow(k, M.Silicon{}), three3(imp(some(coal), allow(k, M.Coal{})), imp(some(sand), allow(k, M.Sand{})), imp(some(1n+z), allow(k, M.Silicon{})), h))),
        (three3(imp(some(coal), allow(k, M.Coal{})), imp(some(sand), allow(k, M.Sand{})), imp(some(1n+z), allow(k, M.Silicon{})), h), A.le_refl(Nat.mul(1n+z, worth(k, M.Silicon{})))))
    case 0n 1n++z +coal:
      (three_of(imp(some(coal), allow(k, M.Coal{})), imp(some(z), allow(k, M.Sand{})), imp(some(0n), allow(k, M.Silicon{})),
        one3(imp(some(coal), allow(k, M.Coal{})), imp(some(1n+z), allow(k, M.Sand{})), imp(some(0n), allow(k, M.Silicon{})), h), imp_mk(some(z), allow(k, M.Sand{}), two3(imp(some(coal), allow(k, M.Coal{})), imp(some(1n+z), allow(k, M.Sand{})), imp(some(0n), allow(k, M.Silicon{})), h)), three3(imp(some(coal), allow(k, M.Coal{})), imp(some(1n+z), allow(k, M.Sand{})), imp(some(0n), allow(k, M.Silicon{})), h)),
        (two3(imp(some(coal), allow(k, M.Coal{})), imp(some(1n+z), allow(k, M.Sand{})), imp(some(0n), allow(k, M.Silicon{})), h), A.le_refl(Nat.mul(0n, worth(k, M.Silicon{})))))
    case 0n 0n 1n++z:
      (three_of(imp(some(z), allow(k, M.Coal{})), imp(some(0n), allow(k, M.Sand{})), imp(some(0n), allow(k, M.Silicon{})),
        imp_mk(some(z), allow(k, M.Coal{}), one3(imp(some(1n+z), allow(k, M.Coal{})), imp(some(0n), allow(k, M.Sand{})), imp(some(0n), allow(k, M.Silicon{})), h)), two3(imp(some(1n+z), allow(k, M.Coal{})), imp(some(0n), allow(k, M.Sand{})), imp(some(0n), allow(k, M.Silicon{})), h), three3(imp(some(1n+z), allow(k, M.Coal{})), imp(some(0n), allow(k, M.Sand{})), imp(some(0n), allow(k, M.Silicon{})), h)),
        (one3(imp(some(1n+z), allow(k, M.Coal{})), imp(some(0n), allow(k, M.Sand{})), imp(some(0n), allow(k, M.Silicon{})), h), A.le_refl(Nat.mul(0n, worth(k, M.Silicon{})))))
    case 0n 0n 0n:
      ({==}, ({==}, {==}))

def take3_ok(tk: M.Item, +sand: Nat, +coal: Nat, +silicon: Nat, +k: Kinds, +h: M.Yes(store_ok(k, coal, sand, silicon))) ->
    Drew(k, silicon, B.take3(tk, sand, coal, silicon)):
  match tk:
    case M.Sand{}:
      take_sand_ok(sand, coal, silicon, k, h)
    case M.Coal{}:
      take_coal_ok(coal, silicon, sand, k, h)
    case M.Silicon{}:
      take_silicon_ok(silicon, sand, coal, k, h)

def room_ok(room: Bool, +tk: M.Item, +sand: Nat, +coal: Nat, +silicon: Nat, +k: Kinds, +h: M.Yes(store_ok(k, coal, sand, silicon))) ->
    Drew(k, silicon, B.room_take(room, tk, sand, coal, silicon)):
  match room:
    case True{}:
      take3_ok(tk, sand, coal, silicon, k, h)
    case False{}:
      (h, ({==}, A.le_refl(Nat.mul(silicon, worth(k, M.Silicon{})))))

def pushed_ok(item: Maybe<&2, M.Item>, +k: Kinds, +q: +List<B.Parcel>, +hq: M.Yes(queue_ok(k, q)), +hi: M.Yes(held_ok(k, item))) ->
    M.Yes(queue_ok(k, B.pushed(item, q))):
  match item:
    case None{}:
      hq
    case Some{+a}:
      queue_more(k, q, a, 0n, hq, hi)

def pushed_worth(item: Maybe<&2, M.Item>, +k: Kinds, +q: +List<B.Parcel>) ->
    {queue_worth(k, B.pushed(item, q)) == Nat.add(queue_worth(k, q), held_worth(k, item)) : Nat}:
  match item:
    case None{}:
      Equal.sym(Nat, Nat.add(queue_worth(k, q), 0n), queue_worth(k, q), A.add_zero(queue_worth(k, q)))
    case Some{+a}:
      queue_add(k, q, a, 0n)

def out_ok(beat: Bool, +q: +List<B.Parcel>, +parts: +List<B.Part>, +ms: +List<Mark>, +t: B.Tick, +i: Nat, +k: Kinds, +to: Nat, +dir: Game.Rot,
  +w: B.Work, +hw: M.Yes(sane(parts, ms, w)), +hq: M.Yes(queue_ok(k, q)), +fl: M.Yes(flow(parts, ms, k, Some{to}, dir, B.linked(i)))) ->
    Past(parts, ms, i, k, w, queue_worth(k, q), B.bridge_out(beat, q, parts, t, i, to, dir, w)):
  match beat:
    case True{}:
      lane_ok(q, 74n, parts, ms, t, i, k, Some{to}, dir, B.linked(i), w, hw, hq, fl)
    case False{}:
      past_still(parts, ms, i, k, w, q, hw, hq)

def bridge_done_ok(r: B.Passed, +parts: +List<B.Part>, +ms: +List<Mark>, +i: Nat, +p: B.Part, +m: Mark, +w: B.Work, +sand: Nat, +coal: Nat, +silicon: Nat,
  +tk: M.Item, +turn: Nat, +q: Nat, +b: Nat, +st: M.Yes(store_ok(main_of(m), coal, sand, silicon)),
  +le: T.Le(Nat.add(q, Nat.mul(silicon, worth(main_of(m), M.Silicon{}))), b), g: Past(parts, ms, i, main_of(m), w, q, r)) ->
    Kept(parts, ms, i, p, m, w, Nat.mul(40n, b), B.bridge_done(r, sand, coal, silicon, tk, turn)):
  match r:
    case B.Passed{+rest, +v}:
      (q2, g2) = g
      (s2, g3) = g2
      (+e2, o2) = g3
      +si = Nat.mul(silicon, worth(main_of(m), M.Silicon{}))
      (M.joined(store_ok(main_of(m), coal, sand, silicon), queue_ok(main_of(m), rest), st, q2), (s2, (
        (%Equal.sym(Nat, mass(p, m, B.Stock{sand, coal, silicon, tk, turn, rest, 0n, False{}}), Nat.mul(40n, Nat.add(si, queue_worth(main_of(m), rest))),
          flat_mass(p, m, B.Stock{sand, coal, silicon, tk, turn, rest, 0n, False{}}, {==})) :
          T.Le(Nat.add(energy(parts, ms, Some{i}, v), _), Nat.add(energy(parts, ms, Some{i}, w), Nat.mul(40n, b)))
        T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{40n, T.Plus{T.V{1n}, T.V{2n}}}}, T.Plus{T.V{3n}, T.Times{40n, T.V{4n}}}},
          T.Claim{T.Plus{T.V{0n}, T.Times{40n, T.V{2n}}}, T.Plus{T.V{3n}, T.Times{40n, T.V{5n}}}} <> forty(T.Claim{T.Plus{T.V{5n}, T.V{1n}}, T.V{4n}}),
          [energy(parts, ms, Some{i}, v), si, queue_worth(main_of(m), rest), energy(parts, ms, Some{i}, w), b, q],
          (e2, forty_facts(T.Claim{T.Plus{T.V{5n}, T.V{1n}}, T.V{4n}},
            [energy(parts, ms, Some{i}, v), si, queue_worth(main_of(m), rest), energy(parts, ms, Some{i}, w), b, q], le)), {==})), o2)))

def bridge_ok(tk: B.Taken, +buffer: +List<B.Parcel>, +turn: Nat, +parts: +List<B.Part>, +ms: +List<Mark>, +t: B.Tick, +i: Nat, +p: B.Part, +m: Mark,
  +to: Nat, +dir: Game.Rot, +w: B.Work, +n: Nat, +hw: M.Yes(sane(parts, ms, w)), +hq: M.Yes(queue_ok(main_of(m), buffer)),
  +fl: M.Yes(flow(parts, ms, main_of(m), Some{to}, dir, B.linked(i))), g: Drew(main_of(m), n, tk)) ->
    Kept(parts, ms, i, p, m, w, Nat.mul(40n, Nat.add(Nat.mul(n, worth(main_of(m), M.Silicon{})), queue_worth(main_of(m), buffer))),
      B.bridge(tk, buffer, turn, parts, t, i, to, dir, w)):
  match tk:
    case B.Taken{+item, +sand, +coal, +silicon, +take}:
      (st, g2) = g
      (+hi, le) = g2
      +k = main_of(m)
      bridge_done_ok(B.bridge_out(B.beat_of(t), B.pushed(item, buffer), parts, t, i, to, dir, w), parts, ms, i, p, m, w, sand, coal, silicon, take, turn,
        queue_worth(k, B.pushed(item, buffer)), Nat.add(Nat.mul(n, worth(k, M.Silicon{})), queue_worth(k, buffer)), st,
        (%Equal.sym(Nat, queue_worth(k, B.pushed(item, buffer)), Nat.add(queue_worth(k, buffer), held_worth(k, item)), pushed_worth(item, k, buffer)) :
          T.Le(Nat.add(_, Nat.mul(silicon, worth(k, M.Silicon{}))), Nat.add(Nat.mul(n, worth(k, M.Silicon{})), queue_worth(k, buffer)))
        T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.V{3n}, T.V{0n}}}, [T.Claim{T.Plus{T.V{1n}, T.V{2n}}, T.V{3n}}],
          [queue_worth(k, buffer), held_worth(k, item), Nat.mul(silicon, worth(k, M.Silicon{})), Nat.mul(n, worth(k, M.Silicon{}))], (le, Unit{}), {==})),
        out_ok(B.beat_of(t), B.pushed(item, buffer), parts, ms, t, i, k, to, dir, w, hw, pushed_ok(item, k, buffer, hq, hi), fl))

# A phase conveyor uses no buffer.
def kept_stock(+parts: +List<B.Part>, +ms: +List<Mark>, +i: Nat, +p: B.Part, +m: Mark, +w: B.Work, +sand: Nat, +coal: Nat, +silicon: Nat, +tk: M.Item,
  +turn: Nat, +count: Nat, +had: Bool, +s: Nat, +hw: M.Yes(sane(parts, ms, w)), +st: M.Yes(store_ok(main_of(m), coal, sand, silicon)),
  +le: T.Le(Nat.mul(silicon, worth(main_of(m), M.Silicon{})), s)) ->
    Kept(parts, ms, i, p, m, w, Nat.mul(40n, s), B.Moved{B.Stock{sand, coal, silicon, tk, turn, Nil{}, count, had}, w}):
  kept_still(parts, ms, i, p, m, w, s, B.Stock{sand, coal, silicon, tk, turn, Nil{}, count, had}, hw,
    M.joined(store_ok(main_of(m), coal, sand, silicon), True{}, st, {==}), {==},
    T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.V{1n}}, [T.Claim{T.V{0n}, T.V{1n}}], [Nat.mul(silicon, worth(main_of(m), M.Silicon{})), s], (le, Unit{}), {==}))

def self_land(+k: Kinds, +item: M.Item, a: M.Yes(allow(k, item))) -> M.Yes(land(k, item, worth(k, item))):
  M.joined(allow(k, item), Nat.is_le(worth(k, item), worth(k, item)), a, A.le_refl(worth(k, item)))

def plain_mass(+p: B.Part, +m: Mark, +sand: Nat, +coal: Nat, +silicon: Nat, +tk: M.Item, +turn: Nat, +count: Nat, +had: Bool) ->
    {mass(p, m, B.Stock{sand, coal, silicon, tk, turn, Nil{}, count, had}) == Nat.mul(40n, Nat.mul(silicon, worth(main_of(m), M.Silicon{}))) : Nat}:
  %A.add_zero(Nat.mul(silicon, worth(main_of(m), M.Silicon{}))) :
    {mass(p, m, B.Stock{sand, coal, silicon, tk, turn, Nil{}, count, had}) == Nat.mul(40n, _) : Nat}
  flat_mass(p, m, B.Stock{sand, coal, silicon, tk, turn, Nil{}, count, had}, {==})

def kept_stock_add(+parts: +List<B.Part>, +ms: +List<Mark>, +i: Nat, +p: B.Part, +m: Mark, +w: B.Work, +c: B.Cell, +d: B.Cell, +n: Nat, +si: Nat, +s: Nat,
  +hw: M.Yes(sane(parts, ms, w)), +le: T.Le(Nat.add(n, si), s),
  +ce: {mass(p, m, c) == Nat.mul(40n, si) : Nat},
  g: M.Both(M.Yes(hold(parts, ms, i, p, m, d)), T.Le(mass(p, m, d), Nat.add(mass(p, m, c), Nat.mul(40n, n))))) ->
    Kept(parts, ms, i, p, m, w, Nat.mul(40n, s), B.Moved{d, w}):
  (h2, l2) = g
  kept_same(parts, ms, i, p, m, w, Nat.mul(40n, s), d, hw, h2,
    T.lin(T.Claim{T.V{0n}, T.Times{40n, T.V{1n}}}, T.Claim{T.V{0n}, T.Plus{T.Times{40n, T.V{3n}}, T.Times{40n, T.V{2n}}}} <> forty(T.Claim{T.Plus{T.V{2n}, T.V{3n}}, T.V{1n}}),
      [mass(p, m, d), s, n, si],
      ((%ce : T.Le(mass(p, m, d), Nat.add(_, Nat.mul(40n, n)))
        l2), forty_facts(T.Claim{T.Plus{T.V{2n}, T.V{3n}}, T.V{1n}}, [mass(p, m, d), s, n, si], le)), {==}))

def phase_back_ok(got: Maybe<&2, B.Work>, +item: M.Item, +parts: +List<B.Part>, +ms: +List<Mark>, +i: Nat, +p: B.Part, +m: Mark, +w: B.Work, +sand: Nat, +coal: Nat,
  +silicon: Nat, +tk: M.Item, +turn: Nat, +count: Nat, +s: Nat, +hw: M.Yes(sane(parts, ms, w)), +st: M.Yes(store_ok(main_of(m), coal, sand, silicon)),
  +al: M.Yes(allow(main_of(m), item)), +le: T.Le(Nat.add(worth(main_of(m), item), Nat.mul(silicon, worth(main_of(m), M.Silicon{}))), s),
  g: Maybe_step(parts, ms, Some{i}, w, worth(main_of(m), item), got)) ->
    Kept(parts, ms, i, p, m, w, Nat.mul(40n, s), B.phase_back(got, item, sand, coal, silicon, tk, turn, count, w)):
  match got:
    case Some{+v}:
      +e = g
      +k = main_of(m)
      +si = Nat.mul(silicon, worth(k, M.Silicon{}))
      +r = {B.Moved{B.Stock{sand, coal, silicon, tk, turn, Nil{}, count, True{}}, v} : B.Moved}
      kept_more(parts, ms, i, p, m, w, Nat.mul(40n, Nat.add(worth(k, item), si)), Nat.mul(40n, s), r, A.mul_le_mul_l(40n, Nat.add(worth(k, item), si), s, le),
        kept_join(parts, ms, i, p, m, w, worth(k, item), si, r, kept_after(parts, ms, i, p, m, w, v, worth(k, item), Nat.mul(40n, si), r, e,
          kept_stock(parts, ms, i, p, m, v, sand, coal, silicon, tk, turn, count, True{}, si, sane_after(parts, ms, Some{i}, w, worth(k, item), v, e), st, A.le_refl(si)))))
    case None{}:
      +k = main_of(m)
      +si = Nat.mul(silicon, worth(k, M.Silicon{}))
      +c = {B.Stock{sand, coal, silicon, tk, turn, Nil{}, count, True{}} : B.Cell}
      +h = {M.joined(store_ok(k, coal, sand, silicon), True{}, st, {==}) : M.Yes(hold(parts, ms, i, p, m, c))}
      kept_stock_add(parts, ms, i, p, m, w, c, B.stock_add(item, sand, coal, silicon, tk, turn, Nil{}, count, True{}), worth(k, item), si, s, hw, le,
        plain_mass(p, m, sand, coal, silicon, tk, turn, count, True{}),
        stock_ok(parts, ms, i, p, m, sand, coal, silicon, tk, turn, Nil{}, count, True{}, item, worth(k, item), h, self_land(k, item, al)))

def phase_sent_ok(r: B.Taken, +n: Nat, +parts: +List<B.Part>, +ms: +List<Mark>, +t: B.Tick, +i: Nat, +p: B.Part, +m: Mark, +count: Nat, +turn: Nat,
  +to: Nat, +dir: Game.Rot, +w: B.Work, +hw: M.Yes(sane(parts, ms, w)), +fl: M.Yes(flow(parts, ms, main_of(m), Some{to}, dir, B.linked(i))),
  g: Drew(main_of(m), n, r)) ->
    Kept(parts, ms, i, p, m, w, Nat.mul(40n, Nat.mul(n, worth(main_of(m), M.Silicon{}))), B.phase_sent(r, count, turn, parts, t, i, to, dir, w)):
  match r:
    case B.Taken{item, +sand, +coal, +silicon, +take}:
      match item:
        case None{}:
          (st, g2) = g
          (hi, le) = g2
          kept_stock(parts, ms, i, p, m, w, sand, coal, silicon, take, turn, count, True{}, Nat.mul(n, worth(main_of(m), M.Silicon{})), hw, st, le)
        case Some{+a}:
          (st, g2) = g
          (+hi, le) = g2
          phase_back_ok(B.give(parts, t, Some{to}, dir, B.linked(i), a, w), a, parts, ms, i, p, m, w, sand, coal, silicon, take, turn, count,
            Nat.mul(n, worth(main_of(m), M.Silicon{})), hw, st, hi, le,
            give_ok(parts, ms, Some{i}, t, Some{to}, dir, B.linked(i), a, w, worth(main_of(m), a), hw,
              flow_get(parts, ms, main_of(m), Some{to}, dir, B.linked(i), a, fl, hi)))

def phase_go_ok(now: Bool, +parts: +List<B.Part>, +ms: +List<Mark>, +t: B.Tick, +i: Nat, +p: B.Part, +m: Mark, +count: Nat, +tk: M.Item, +sand: Nat,
  +coal: Nat, +silicon: Nat, +turn: Nat, +to: Nat, +dir: Game.Rot, +w: B.Work, +hw: M.Yes(sane(parts, ms, w)),
  +st: M.Yes(store_ok(main_of(m), coal, sand, silicon)), +fl: M.Yes(flow(parts, ms, main_of(m), Some{to}, dir, B.linked(i)))) ->
    Kept(parts, ms, i, p, m, w, Nat.mul(40n, Nat.mul(silicon, worth(main_of(m), M.Silicon{}))),
      B.phase_go(now, count, tk, sand, coal, silicon, turn, parts, t, i, to, dir, w)):
  match now:
    case False{}:
      kept_stock(parts, ms, i, p, m, w, sand, coal, silicon, tk, turn, count, True{}, Nat.mul(silicon, worth(main_of(m), M.Silicon{})), hw, st,
        A.le_refl(Nat.mul(silicon, worth(main_of(m), M.Silicon{}))))
    case True{}:
      phase_sent_ok(B.take3(tk, sand, coal, silicon), silicon, parts, ms, t, i, p, m, Nat.sub(count, 2n), turn, to, dir, w, hw, fl,
        take3_ok(tk, sand, coal, silicon, main_of(m), st))

def less_worth(n: Nat, +v: Nat, h: M.Yes(B.has(n))) -> T.Le(Nat.add(v, Nat.mul(Nat.sub(n, 1n), v)), Nat.mul(n, v)):
  match n:
    case 0n:
      no_yes(T.Le(Nat.add(v, 0n), 0n), h)
    case 1n:
      A.le_refl(Nat.add(v, 0n))
    case 2n++z:
      A.le_refl(Nat.add(v, Nat.mul(1n+z, v)))

def less_some(n: Nat, -b: Bool, h: M.Yes(imp(some(n), b))) -> M.Yes(imp(some(Nat.sub(n, 1n)), b)):
  match n:
    case 0n:
      {==}
    case 1n:
      {==}
    case 2n+z:
      h

def has_some(n: Nat, -b: Bool, h: M.Yes(imp(some(n), b))) -> M.Yes(imp(B.has(n), b)):
  match n:
    case 0n:
      {==}
    case 1n+z:
      h

# An end hands on what it has.
def less_ok(item: M.Item, +parts: +List<B.Part>, +ms: +List<Mark>, +i: Nat, +p: B.Part, +m: Mark, +w: B.Work, +v: B.Work, +sand: Nat, +coal: Nat,
  +silicon: Nat, +tk: M.Item, +j: Nat, +buffer: +List<B.Parcel>, +count: Nat, +hw: M.Yes(sane(parts, ms, w)),
  +st: M.Yes(store_ok(main_of(m), coal, sand, silicon)), +hq: M.Yes(queue_ok(main_of(m), buffer)),
  +o: M.Yes(choice(item, B.has(coal), B.has(sand), B.has(silicon))), +a: Step(parts, ms, Some{i}, w, worth(main_of(m), item), v)) ->
    Kept(parts, ms, i, p, m, w, Nat.mul(40n, Nat.add(Nat.mul(silicon, worth(main_of(m), M.Silicon{})), queue_worth(main_of(m), buffer))),
      B.Moved{B.stock_less(item, sand, coal, silicon, tk, j, buffer, count), v}):
  match item:
    case M.Coal{}:
      +k = main_of(m)
      +c = {B.Stock{sand, Nat.sub(coal, 1n), silicon, tk, j, buffer, count, False{}} : B.Cell}
      +left = Nat.add(Nat.mul(silicon, worth(k, M.Silicon{})), queue_worth(k, buffer))
      kept_more(parts, ms, i, p, m, w, Nat.add(Nat.mul(40n, worth(k, M.Coal{})), Nat.mul(40n, left)), Nat.mul(40n, Nat.add(Nat.mul(silicon, worth(k, M.Silicon{})), queue_worth(k, buffer))), B.Moved{c, v},
        (%A.mul_add(40n, worth(k, M.Coal{}), left) : T.Le(_, Nat.mul(40n, Nat.add(Nat.mul(silicon, worth(k, M.Silicon{})), queue_worth(k, buffer))))
        A.mul_le_mul_l(40n, Nat.add(worth(k, M.Coal{}), left), Nat.add(Nat.mul(silicon, worth(k, M.Silicon{})), queue_worth(k, buffer)),
          T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{3n}, T.V{2n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{3n}}],
            [worth(k, M.Coal{}), Nat.mul(silicon, worth(k, M.Silicon{})), queue_worth(k, buffer), Nat.mul(silicon, worth(k, M.Silicon{}))], (A.le_refl(Nat.mul(silicon, worth(k, M.Silicon{}))), Unit{}), {==}))),
        kept_after(parts, ms, i, p, m, w, v, worth(k, M.Coal{}), Nat.mul(40n, left), B.Moved{c, v}, a,
          kept_still(parts, ms, i, p, m, v, left, c, sane_after(parts, ms, Some{i}, w, worth(k, M.Coal{}), v, a),
            M.joined(store_ok(k, Nat.sub(coal, 1n), sand, silicon), queue_ok(k, buffer), three_of(imp(some(Nat.sub(coal, 1n)), allow(k, M.Coal{})), imp(some(sand), allow(k, M.Sand{})), imp(some(silicon), allow(k, M.Silicon{})),
              less_some(coal, allow(k, M.Coal{}), one3(imp(some(coal), allow(k, M.Coal{})), imp(some(sand), allow(k, M.Sand{})), imp(some(silicon), allow(k, M.Silicon{})), st)), two3(imp(some(coal), allow(k, M.Coal{})), imp(some(sand), allow(k, M.Sand{})), imp(some(silicon), allow(k, M.Silicon{})), st), three3(imp(some(coal), allow(k, M.Coal{})), imp(some(sand), allow(k, M.Sand{})), imp(some(silicon), allow(k, M.Silicon{})), st)), hq), {==}, A.le_refl(left))))
    case M.Sand{}:
      +k = main_of(m)
      +c = {B.Stock{Nat.sub(sand, 1n), coal, silicon, tk, j, buffer, count, False{}} : B.Cell}
      +left = Nat.add(Nat.mul(silicon, worth(k, M.Silicon{})), queue_worth(k, buffer))
      kept_more(parts, ms, i, p, m, w, Nat.add(Nat.mul(40n, worth(k, M.Sand{})), Nat.mul(40n, left)), Nat.mul(40n, Nat.add(Nat.mul(silicon, worth(k, M.Silicon{})), queue_worth(k, buffer))), B.Moved{c, v},
        (%A.mul_add(40n, worth(k, M.Sand{}), left) : T.Le(_, Nat.mul(40n, Nat.add(Nat.mul(silicon, worth(k, M.Silicon{})), queue_worth(k, buffer))))
        A.mul_le_mul_l(40n, Nat.add(worth(k, M.Sand{}), left), Nat.add(Nat.mul(silicon, worth(k, M.Silicon{})), queue_worth(k, buffer)),
          T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{3n}, T.V{2n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{3n}}],
            [worth(k, M.Sand{}), Nat.mul(silicon, worth(k, M.Silicon{})), queue_worth(k, buffer), Nat.mul(silicon, worth(k, M.Silicon{}))], (A.le_refl(Nat.mul(silicon, worth(k, M.Silicon{}))), Unit{}), {==}))),
        kept_after(parts, ms, i, p, m, w, v, worth(k, M.Sand{}), Nat.mul(40n, left), B.Moved{c, v}, a,
          kept_still(parts, ms, i, p, m, v, left, c, sane_after(parts, ms, Some{i}, w, worth(k, M.Sand{}), v, a),
            M.joined(store_ok(k, coal, Nat.sub(sand, 1n), silicon), queue_ok(k, buffer), three_of(imp(some(coal), allow(k, M.Coal{})), imp(some(Nat.sub(sand, 1n)), allow(k, M.Sand{})), imp(some(silicon), allow(k, M.Silicon{})),
              one3(imp(some(coal), allow(k, M.Coal{})), imp(some(sand), allow(k, M.Sand{})), imp(some(silicon), allow(k, M.Silicon{})), st), less_some(sand, allow(k, M.Sand{}), two3(imp(some(coal), allow(k, M.Coal{})), imp(some(sand), allow(k, M.Sand{})), imp(some(silicon), allow(k, M.Silicon{})), st)), three3(imp(some(coal), allow(k, M.Coal{})), imp(some(sand), allow(k, M.Sand{})), imp(some(silicon), allow(k, M.Silicon{})), st)), hq), {==}, A.le_refl(left))))
    case M.Silicon{}:
      +k = main_of(m)
      +c = {B.Stock{sand, coal, Nat.sub(silicon, 1n), tk, j, buffer, count, False{}} : B.Cell}
      +left = Nat.add(Nat.mul(Nat.sub(silicon, 1n), worth(k, M.Silicon{})), queue_worth(k, buffer))
      kept_more(parts, ms, i, p, m, w, Nat.add(Nat.mul(40n, worth(k, M.Silicon{})), Nat.mul(40n, left)), Nat.mul(40n, Nat.add(Nat.mul(silicon, worth(k, M.Silicon{})), queue_worth(k, buffer))), B.Moved{c, v},
        (%A.mul_add(40n, worth(k, M.Silicon{}), left) : T.Le(_, Nat.mul(40n, Nat.add(Nat.mul(silicon, worth(k, M.Silicon{})), queue_worth(k, buffer))))
        A.mul_le_mul_l(40n, Nat.add(worth(k, M.Silicon{}), left), Nat.add(Nat.mul(silicon, worth(k, M.Silicon{})), queue_worth(k, buffer)),
          T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{3n}, T.V{2n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{3n}}],
            [worth(k, M.Silicon{}), Nat.mul(Nat.sub(silicon, 1n), worth(k, M.Silicon{})), queue_worth(k, buffer), Nat.mul(silicon, worth(k, M.Silicon{}))], (less_worth(silicon, worth(k, M.Silicon{}), o), Unit{}), {==}))),
        kept_after(parts, ms, i, p, m, w, v, worth(k, M.Silicon{}), Nat.mul(40n, left), B.Moved{c, v}, a,
          kept_still(parts, ms, i, p, m, v, left, c, sane_after(parts, ms, Some{i}, w, worth(k, M.Silicon{}), v, a),
            M.joined(store_ok(k, coal, sand, Nat.sub(silicon, 1n)), queue_ok(k, buffer), three_of(imp(some(coal), allow(k, M.Coal{})), imp(some(sand), allow(k, M.Sand{})), imp(some(Nat.sub(silicon, 1n)), allow(k, M.Silicon{})),
              one3(imp(some(coal), allow(k, M.Coal{})), imp(some(sand), allow(k, M.Sand{})), imp(some(silicon), allow(k, M.Silicon{})), st), two3(imp(some(coal), allow(k, M.Coal{})), imp(some(sand), allow(k, M.Sand{})), imp(some(silicon), allow(k, M.Silicon{})), st), less_some(silicon, allow(k, M.Silicon{}), three3(imp(some(coal), allow(k, M.Coal{})), imp(some(sand), allow(k, M.Sand{})), imp(some(silicon), allow(k, M.Silicon{})), st))), hq), {==}, A.le_refl(left))))

def out_go_ok(s: Maybe<&2, B.Sent>, +open: B.Sides, +parts: +List<B.Part>, +ms: +List<Mark>, +i: Nat, +p: B.Part, +m: Mark, +w: B.Work, +sand: Nat, +coal: Nat,
  +silicon: Nat, +tk: M.Item, +turn: Nat, +buffer: +List<B.Parcel>, +count: Nat, +hw: M.Yes(sane(parts, ms, w)),
  +st: M.Yes(store_ok(main_of(m), coal, sand, silicon)), +hq: M.Yes(queue_ok(main_of(m), buffer)),
  g: Went(s, parts, ms, Some{i}, main_of(m), B.Offer{B.has(sand), B.has(coal), B.has(silicon), open, None{}}, w)) ->
    Kept(parts, ms, i, p, m, w, Nat.mul(40n, Nat.add(Nat.mul(silicon, worth(main_of(m), M.Silicon{})), queue_worth(main_of(m), buffer))),
      B.out_go(s, sand, coal, silicon, tk, turn, buffer, count, w)):
  match s:
    case None{}:
      kept_still(parts, ms, i, p, m, w, Nat.add(Nat.mul(silicon, worth(main_of(m), M.Silicon{})), queue_worth(main_of(m), buffer)),
        B.Stock{sand, coal, silicon, tk, turn, buffer, count, False{}}, hw, M.joined(store_ok(main_of(m), coal, sand, silicon), queue_ok(main_of(m), buffer), st, hq),
        {==}, A.le_refl(Nat.add(Nat.mul(silicon, worth(main_of(m), M.Silicon{})), queue_worth(main_of(m), buffer))))
    case Some{B.Sent{+j, +item, +v}}:
      (o, a) = g
      less_ok(item, parts, ms, i, p, m, w, v, sand, coal, silicon, tk, j, buffer, count, hw, st, hq, o, a)

def stock_offers(+sand: Nat, +coal: Nat, +silicon: Nat, +open: B.Sides, k: Kinds, +st: M.Yes(store_ok(k, coal, sand, silicon))) ->
    M.Yes(offers(B.Offer{B.has(sand), B.has(coal), B.has(silicon), open, None{}}, k)):
  match k:
    case Kinds{+c, +s, +si, stuck}:
      and3(imp(B.has(coal), c), imp(B.has(sand), s), imp(B.has(silicon), si),
        has_some(coal, c, one3(imp(some(coal), c), imp(some(sand), s), imp(some(silicon), si), st)),
        has_some(sand, s, two3(imp(some(coal), c), imp(some(sand), s), imp(some(silicon), si), st)),
        has_some(silicon, si, three3(imp(some(coal), c), imp(some(sand), s), imp(some(silicon), si), st)))

def end_ok(+parts: +List<B.Part>, +ms: +List<Mark>, +t: B.Tick, +i: Nat, +p: B.Part, +m: Mark, +w: B.Work, +open: B.Sides, +near: +List<B.Way>, +sand: Nat, +coal: Nat,
  +silicon: Nat, +tk: M.Item, +turn: Nat, +buffer: +List<B.Parcel>, +count: Nat, +hw: M.Yes(sane(parts, ms, w)),
  +st: M.Yes(store_ok(main_of(m), coal, sand, silicon)), +hq: M.Yes(queue_ok(main_of(m), buffer)),
  +ar: M.Yes(around(near, open, parts, ms, main_of(m), B.plain(i)))) ->
    Kept(parts, ms, i, p, m, w, Nat.mul(40n, Nat.add(Nat.mul(silicon, worth(main_of(m), M.Silicon{})), queue_worth(main_of(m), buffer))),
      B.hand_out(sand, coal, silicon, tk, turn, buffer, count, parts, t, i, open, near, w)):
  +o = {B.Offer{B.has(sand), B.has(coal), B.has(silicon), open, None{}} : B.Offer}
  out_go_ok(B.emit(B.scan(near, turn, parts, B.cells_of(w), B.plain(i), o), parts, t, B.plain(i), w), open, parts, ms, i, p, m, w, sand, coal, silicon, tk, turn,
    buffer, count, hw, st, hq,
    unload_ok(parts, ms, Some{i}, t, i, near, turn, main_of(m), o, w, hw, stock_offers(sand, coal, silicon, open, main_of(m), st), ar))

def span_update(to: Maybe<&2, B.Way>, phase: Bool, +powered: Bool, +open: B.Sides, +near: +List<B.Way>, +parts: +List<B.Part>, +ms: +List<Mark>, +t: B.Tick, +i: Nat,
  +p: B.Part, +m: Mark, +w: B.Work, +sand: Nat, +coal: Nat, +silicon: Nat, +tk: M.Item, +turn: Nat, +buffer: +List<B.Parcel>, +count: Nat, +had: Bool,
  +hw: M.Yes(sane(parts, ms, w)), +st: M.Yes(store_ok(main_of(m), coal, sand, silicon)), +hq: M.Yes(queue_ok(main_of(m), buffer)),
  +sd: M.Yes(sends(parts, ms, i, B.Span{phase, powered, to, open, near}, m))) ->
    Kept(parts, ms, i, p, m, w, Nat.mul(40n, Nat.add(Nat.mul(silicon, worth(main_of(m), M.Silicon{})), queue_worth(main_of(m), buffer))),
      B.span(to, phase, powered, open, near, sand, coal, silicon, tk, turn, buffer, count, had, parts, t, i, w)):
  match to phase:
    case None{} phase:
      end_ok(parts, ms, t, i, p, m, w, open, near, sand, coal, silicon, tk, turn, buffer, count, hw, st, hq, sd)
    case Some{B.Way{+j, +d}} False{}:
      +k = main_of(m)
      %older_worth(k, buffer, 74n) :
        Kept(parts, ms, i, p, m, w, Nat.mul(40n, Nat.add(Nat.mul(silicon, worth(k, M.Silicon{})), _)),
          B.bridge(B.room_take(Nat.is_lt(B.qlen(buffer), 14n), tk, sand, coal, silicon), B.older(buffer, 74n), turn, parts, t, i, j, d, w))
      bridge_ok(B.room_take(Nat.is_lt(B.qlen(buffer), 14n), tk, sand, coal, silicon), B.older(buffer, 74n), turn, parts, ms, t, i, p, m, j, d, w, silicon, hw,
        older_ok(k, buffer, 74n, hq), sd, room_ok(Nat.is_lt(B.qlen(buffer), 14n), tk, sand, coal, silicon, k, st))
    case Some{B.Way{+j, +d}} True{}:
      +k = main_of(m)
      +c2 = Nat.add(count, M.ones(B.warm_of(t) && (powered && had)))
      +r = B.phase_go(Nat.is_le(2n, c2), c2, tk, sand, coal, silicon, turn, parts, t, i, j, d, w)
      kept_more(parts, ms, i, p, m, w, Nat.mul(40n, Nat.mul(silicon, worth(k, M.Silicon{}))),
        Nat.mul(40n, Nat.add(Nat.mul(silicon, worth(k, M.Silicon{})), queue_worth(k, buffer))), r,
        A.mul_le_mul_l(40n, Nat.mul(silicon, worth(k, M.Silicon{})), Nat.add(Nat.mul(silicon, worth(k, M.Silicon{})), queue_worth(k, buffer)),
          A.le_add_r(Nat.mul(silicon, worth(k, M.Silicon{})), queue_worth(k, buffer))),
        phase_go_ok(Nat.is_le(2n, c2), parts, ms, t, i, p, m, c2, tk, sand, coal, silicon, turn, j, d, w, hw, st, sd))

# ---- Smelters ----

# One tick of a craft of 40 ticks of 1: the clock moves by at most 1, and a full one starts again.
def beats(unfinished: Bool, +p: U32, +r: U32, +full: U32) -> Bool:
  match unfinished:
    case True{}:
      Nat.is_le(U32.to_nat(M.within(r)), 1n+U32.to_nat(p)) && seated(40n, M.within(r))
    case False{}:
      Nat.is_le(Nat.add(40n, U32.to_nat(M.within((r - full : U32)))), 1n+U32.to_nat(p)) && seated(40n, M.within((r - full : U32)))

def beat_at(+p: U32) -> Bool:
  +r = M.rounded((p + 1 : U32))
  beats(U32.is_lt(r, 40), p, r, 40)

def beat_all(n: Nat) -> Bool:
  match n:
    case 0n:
      True{}
    case 1n++z:
      beat_at(U32.from_nat(z)) && beat_all(z)

def beat_or(b: Bool, +z: Nat, +p: U32, +all: M.Yes(beat_all(1n+z)), s: M.Yes(b || seated(z, p)), +e: {b == U32.is_eq(p, U32.from_nat(z)) : Bool},
  more: M.Yes(seated(z, p)) -> M.Yes(beat_at(p))) -> M.Yes(beat_at(p)):
  match b:
    case True{}:
      %Equal.sym(U32, p, U32.from_nat(z), M.u32_sound(p, U32.from_nat(z), Equal.sym(Bool, True{}, U32.is_eq(p, U32.from_nat(z)), e))) : M.Yes(beat_at(_))
      M.left(beat_at(U32.from_nat(z)), beat_all(z), all)
    case False{}:
      more(s)

def beat_get(n: Nat, +p: U32, +all: M.Yes(beat_all(n)), +s: M.Yes(seated(n, p))) -> M.Yes(beat_at(p)):
  match n:
    case 0n:
      no_yes(M.Yes(beat_at(p)), s)
    case 1n++z:
      beat_or(U32.is_eq(p, U32.from_nat(z)), z, p, all, s, {==}, e => beat_get(z, p, M.right(beat_at(U32.from_nat(z)), beat_all(z), all), e))

def timed_beat(+gain: U32, +full: U32, +p: U32, +h: M.Yes(imp(U32.is_eq(gain, 1) && U32.is_eq(full, 40), seated(40n, p)))) ->
    M.Yes(imp(U32.is_eq(gain, 1) && U32.is_eq(full, 40),
      beats(U32.is_lt(M.rounded((p + gain : U32)), full), p, M.rounded((p + gain : U32)), full))):
  imp_fn(U32.is_eq(gain, 1) && U32.is_eq(full, 40), beats(U32.is_lt(M.rounded((p + gain : U32)), full), p, M.rounded((p + gain : U32)), full),
    +e =>
      %Equal.sym(U32, gain, 1, M.u32_sound(gain, 1, M.left(U32.is_eq(gain, 1), U32.is_eq(full, 40), e))) :
        M.Yes(beats(U32.is_lt(M.rounded((p + _ : U32)), full), p, M.rounded((p + _ : U32)), full))
      %Equal.sym(U32, full, 40, M.u32_sound(full, 40, M.right(U32.is_eq(gain, 1), U32.is_eq(full, 40), e))) :
        M.Yes(beats(U32.is_lt(M.rounded((p + 1 : U32)), _), p, M.rounded((p + 1 : U32)), _))
      beat_get(40n, p, {==}, imp_get(U32.is_eq(gain, 1) && U32.is_eq(full, 40), seated(40n, p), h, e)))

def output_worth(k: Kinds, item: M.Item) -> {worth(output(k), item) == worth(k, item) : Nat}:
  match k item:
    case Kinds{c, s, si, st} M.Coal{}:
      {==}
    case Kinds{c, s, si, st} M.Sand{}:
      {==}
    case Kinds{c, s, si, st} M.Silicon{}:
      {==}

def output_offers(k: Kinds, h: M.Yes(allow(k, M.Silicon{}))) -> M.Yes(offers(B.silicon_only(), output(k))):
  match k:
    case Kinds{c, s, si, st}:
      h

# The clock and the stores of a smelter.
def smelt_mass(+p: B.Part, +m: Mark, +made: Nat, +progress: U32) -> Nat:
  Nat.add(Nat.mul(40n, Nat.mul(made, worth(main_of(m), M.Silicon{}))), when(useful(p, m) && timed(p), U32.to_nat(progress)))

def silicon_gone(item: M.Item, +parts: +List<B.Part>, +ms: +List<Mark>, +i: Nat, +p: B.Part, +m: Mark, +w: B.Work, +v: B.Work, +coal: Nat, +sand: Nat, +made: Nat,
  +progress: U32, +turn: Nat, +hc: M.Yes(hold(parts, ms, i, p, m, B.Smelt{coal, sand, made, progress, turn})), +o: M.Yes(offered(B.silicon_only(), item)),
  a: Step(parts, ms, Some{i}, w, worth(output(main_of(m)), item), v)) ->
    Kept(parts, ms, i, p, m, w, smelt_mass(p, m, 1n+made, progress), B.Moved{B.Smelt{coal, sand, made, progress, turn}, v}):
  match item:
    case M.Coal{}:
      no_yes(Kept(parts, ms, i, p, m, w, smelt_mass(p, m, 1n+made, progress), B.Moved{B.Smelt{coal, sand, made, progress, turn}, v}), o)
    case M.Sand{}:
      no_yes(Kept(parts, ms, i, p, m, w, smelt_mass(p, m, 1n+made, progress), B.Moved{B.Smelt{coal, sand, made, progress, turn}, v}), o)
    case M.Silicon{}:
      (sv, a2) = a
      (+e1, o1) = a2
      (hc, (sv, (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Times{40n, T.V{1n}}, T.V{2n}}}, T.Plus{T.V{3n}, T.Plus{T.Times{40n, T.Plus{T.V{4n}, T.V{1n}}}, T.V{2n}}}},
        [T.Claim{T.V{0n}, T.Plus{T.V{3n}, T.Times{40n, T.V{4n}}}}],
        [energy(parts, ms, Some{i}, v), Nat.mul(made, worth(main_of(m), M.Silicon{})), when(useful(p, m) && timed(p), U32.to_nat(progress)),
          energy(parts, ms, Some{i}, w), worth(main_of(m), M.Silicon{})],
        ((%output_worth(main_of(m), M.Silicon{}) : T.Le(energy(parts, ms, Some{i}, v), Nat.add(energy(parts, ms, Some{i}, w), Nat.mul(40n, _)))
          e1), Unit{}), {==}), o1)))

# The hold of a smelter does not look at the turn, and with one silicon less it still holds.
def smelt_less(+parts: +List<B.Part>, +ms: +List<Mark>, +i: Nat, +p: B.Part, +m: Mark, +coal: Nat, +sand: Nat, +made: Nat, +progress: U32, +turn: Nat, +j: Nat,
  +h: M.Yes(hold(parts, ms, i, p, m, B.Smelt{coal, sand, 1n+made, progress, turn}))) ->
    M.Yes(hold(parts, ms, i, p, m, B.Smelt{coal, sand, made, progress, j})):
  +k = main_of(m)
  +a = imp(some(coal), allow(k, M.Coal{}))
  +b = imp(some(sand), allow(k, M.Sand{}))
  +so = store_ok(k, coal, sand, 1n+made)
  +cl = imp(timed(p), seated(40n, progress))
  +st = two3(is_oven(p), so, cl, h)
  and3(is_oven(p), store_ok(k, coal, sand, made), cl, one3(is_oven(p), so, cl, h),
    and3(a, b, imp(some(made), allow(k, M.Silicon{})), one3(a, b, allow(k, M.Silicon{}), st), two3(a, b, allow(k, M.Silicon{}), st),
      imp_mk(some(made), allow(k, M.Silicon{}), three3(a, b, allow(k, M.Silicon{}), st))), three3(is_oven(p), so, cl, h))

def crafted_ok(out: Maybe<&2, B.Sent>, +parts: +List<B.Part>, +ms: +List<Mark>, +i: Nat, +p: B.Part, +m: Mark, +w: B.Work, +coal: Nat, +sand: Nat, +made: Nat,
  +progress: U32, +turn: Nat, +hw: M.Yes(sane(parts, ms, w)), +hc: M.Yes(hold(parts, ms, i, p, m, B.Smelt{coal, sand, 1n+made, progress, turn})),
  g: Went(out, parts, ms, Some{i}, output(main_of(m)), B.silicon_only(), w)) ->
    Kept(parts, ms, i, p, m, w, smelt_mass(p, m, 1n+made, progress), B.crafted(out, coal, sand, made, progress, turn, w)):
  match out:
    case Some{B.Sent{+j, +item, +v}}:
      (o, a) = g
      silicon_gone(item, parts, ms, i, p, m, w, v, coal, sand, made, progress, j, smelt_less(parts, ms, i, p, m, coal, sand, made, progress, turn, j, hc), o, a)
    case None{}:
      kept_same(parts, ms, i, p, m, w, smelt_mass(p, m, 1n+made, progress), B.Smelt{coal, sand, 1n+made, progress, turn}, hw, hc,
        A.le_refl(smelt_mass(p, m, 1n+made, progress)))

def dumped_ok(out: Maybe<&2, B.Sent>, +parts: +List<B.Part>, +ms: +List<Mark>, +i: Nat, +p: B.Part, +m: Mark, +w: B.Work, +coal: Nat, +sand: Nat, +made: Nat,
  +progress: U32, +turn: Nat, +hw: M.Yes(sane(parts, ms, w)), +hc: M.Yes(hold(parts, ms, i, p, m, B.Smelt{coal, sand, 1n+made, progress, turn})),
  g: Went(out, parts, ms, Some{i}, output(main_of(m)), B.silicon_only(), w)) ->
    Kept(parts, ms, i, p, m, w, smelt_mass(p, m, 1n+made, progress), B.dumped(out, coal, sand, made, progress, turn, w)):
  match out:
    case Some{B.Sent{+j, +item, +v}}:
      (o, a) = g
      silicon_gone(item, parts, ms, i, p, m, w, v, coal, sand, made, progress, j, smelt_less(parts, ms, i, p, m, coal, sand, made, progress, turn, j, hc), o, a)
    case None{}:
      kept_same(parts, ms, i, p, m, w, smelt_mass(p, m, 1n+made, progress), B.Smelt{coal, sand, 1n+made, progress, turn}, hw, hc,
        A.le_refl(smelt_mass(p, m, 1n+made, progress)))

def kept_trans(+parts: +List<B.Part>, +ms: +List<Mark>, +i: Nat, +p: B.Part, +m: Mark, +w: B.Work, +b: Nat, +c: B.Cell, +v: B.Work, r: B.Moved,
  k1: Kept(parts, ms, i, p, m, w, b, B.Moved{c, v}), k2: Kept(parts, ms, i, p, m, v, mass(p, m, c), r)) -> Kept(parts, ms, i, p, m, w, b, r):
  match r:
    case B.Moved{+d, +u}:
      (h1, a1) = k1
      (s1, a2) = a1
      (+e1, o1) = a2
      (h2, b1) = k2
      (s2, b2) = b1
      (+e2, o2) = b2
      (h2, (s2, (A.le_trans(Nat.add(energy(parts, ms, Some{i}, u), mass(p, m, d)), Nat.add(energy(parts, ms, Some{i}, v), mass(p, m, c)),
        Nat.add(energy(parts, ms, Some{i}, w), b), e2, e1), A.le_trans(owing(parts, ms, u), owing(parts, ms, v), owing(parts, ms, w), o2, o1))))

def oven_unload(+parts: +List<B.Part>, +ms: +List<Mark>, +t: B.Tick, +i: Nat, +m: Mark, +near: +List<B.Way>, +turn: Nat, +w: B.Work,
  +hw: M.Yes(sane(parts, ms, w)), +al: M.Yes(allow(main_of(m), M.Silicon{})),
  +ar: M.Yes(around(near, B.all_sides(), parts, ms, output(main_of(m)), B.plain(i)))) ->
    Went(B.unload(parts, t, i, near, turn, B.silicon_only(), w), parts, ms, Some{i}, output(main_of(m)), B.silicon_only(), w):
  unload_ok(parts, ms, Some{i}, t, i, near, turn, output(main_of(m)), B.silicon_only(), w, hw, output_offers(main_of(m), al), ar)

def kept_sane(+parts: +List<B.Part>, +ms: +List<Mark>, +i: Nat, +p: B.Part, +m: Mark, +w: B.Work, +b: Nat, +c: B.Cell, +v: B.Work,
  k: Kept(parts, ms, i, p, m, w, b, B.Moved{c, v})) -> M.Yes(sane(parts, ms, v)):
  (h, k2) = k
  (s, k3) = k2
  s

def kept_hold(+parts: +List<B.Part>, +ms: +List<Mark>, +i: Nat, +p: B.Part, +m: Mark, +w: B.Work, +b: Nat, +c: B.Cell, +v: B.Work,
  k: Kept(parts, ms, i, p, m, w, b, B.Moved{c, v})) -> M.Yes(hold(parts, ms, i, p, m, c)):
  (h, k2) = k
  h

def made_some(+parts: +List<B.Part>, +ms: +List<Mark>, +i: Nat, +p: B.Part, +m: Mark, +coal: Nat, +sand: Nat, +made: Nat, +progress: U32, +turn: Nat,
  +h: M.Yes(hold(parts, ms, i, p, m, B.Smelt{coal, sand, 1n+made, progress, turn}))) -> M.Yes(allow(main_of(m), M.Silicon{})):
  +k = main_of(m)
  three3(imp(some(coal), allow(k, M.Coal{})), imp(some(sand), allow(k, M.Sand{})), allow(k, M.Silicon{}),
    two3(is_oven(p), store_ok(k, coal, sand, 1n+made), imp(timed(p), seated(40n, progress)), h))

def dump_ok(fire: Bool, +parts: +List<B.Part>, +ms: +List<Mark>, +t: B.Tick, +i: Nat, +p: B.Part, +m: Mark, +near: +List<B.Way>, +w: B.Work, +b: Nat, r: B.Moved,
  +ar: M.Yes(around(near, B.all_sides(), parts, ms, output(main_of(m)), B.plain(i))), +k: Kept(parts, ms, i, p, m, w, b, r)) ->
    Kept(parts, ms, i, p, m, w, b, B.dump(fire, parts, t, i, near, r)):
  match fire:
    case False{}:
      k
    case True{}:
      match r:
        case B.Moved{B.Smelt{+coal, +sand, 0n, +progress, +turn}, +v}:
          k
        case B.Moved{B.Smelt{+coal, +sand, 1n++made, +progress, +turn}, +v}:
          kept_trans(parts, ms, i, p, m, w, b, B.Smelt{coal, sand, 1n+made, progress, turn}, v,
            B.dumped(B.unload(parts, t, i, near, turn, B.silicon_only(), v), coal, sand, made, progress, turn, v), k,
            dumped_ok(B.unload(parts, t, i, near, turn, B.silicon_only(), v), parts, ms, i, p, m, v, coal, sand, made, progress, turn,
              kept_sane(parts, ms, i, p, m, w, b, B.Smelt{coal, sand, 1n+made, progress, turn}, v, k),
              kept_hold(parts, ms, i, p, m, w, b, B.Smelt{coal, sand, 1n+made, progress, turn}, v, k),
              oven_unload(parts, ms, t, i, m, near, turn, v, kept_sane(parts, ms, i, p, m, w, b, B.Smelt{coal, sand, 1n+made, progress, turn}, v, k),
                made_some(parts, ms, i, p, m, coal, sand, made, progress, turn, kept_hold(parts, ms, i, p, m, w, b, B.Smelt{coal, sand, 1n+made, progress, turn}, v, k)), ar)))
        case B.Moved{B.Belt{+z0, +z1, +z2}, +v}:
          k
        case B.Moved{B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}, +v}:
          k
        case B.Moved{B.Lanes{+z0, +z1, +z2, +z3, +z4}, +v}:
          k
        case B.Moved{B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}, +v}:
          k
        case B.Moved{B.Flips{+z0, +z1, +z2, +z3}, +v}:
          k
        case B.Moved{B.Lift{+z0, +z1, +z2}, +v}:
          k
        case B.Moved{B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}, +v}:
          k
        case B.Moved{B.Still{}, +v}:
          k

def ones_when(b: Bool) -> {Nat.mul(40n, M.ones(b)) == when(b, 40n) : Nat}:
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

# An unfinished craft: the clock moved by at most 1.
def warm_le(u: Bool, td: Bool, +a: Nat, +b: Nat, h: M.Yes(imp(td, Nat.is_le(b, 1n+a)))) ->
    T.Le(when(u && td, b), Nat.add(when(u && td, a), when(u, forty_unless(td)))):
  match u td:
    case True{} True{}:
      T.lin(T.Claim{T.V{1n}, T.Plus{T.V{0n}, T.K{1n}}}, [T.Claim{T.V{1n}, T.Plus{T.K{1n}, T.V{0n}}}], [a, b], (h, Unit{}), {==})
    case True{} False{}:
      {==}
    case False{} td:
      {==}

# A finished one: 40 for its silicon, and the clock starts again.
def done_le(fd: Bool, st: Bool, td: Bool, +a: Nat, +b: Nat, f: M.Yes(fd), h: M.Yes(imp(td, Nat.is_le(Nat.add(40n, b), 1n+a)))) ->
    T.Le(Nat.add(Nat.mul(40n, M.ones(Bool.not(st))), when((fd && Bool.not(st)) && td, b)),
      Nat.add(when((fd && Bool.not(st)) && td, a), when(fd && Bool.not(st), forty_unless(td)))):
  match fd st td:
    case True{} True{} td:
      {==}
    case True{} False{} True{}:
      T.lin(T.Claim{T.Plus{T.K{40n}, T.V{1n}}, T.Plus{T.V{0n}, T.K{1n}}}, [T.Claim{T.Plus{T.K{40n}, T.V{1n}}, T.Plus{T.K{1n}, T.V{0n}}}], [a, b], (h, Unit{}), {==})
    case True{} False{} False{}:
      {==}
    case False{} st td:
      no_yes(T.Le(Nat.add(Nat.mul(40n, M.ones(Bool.not(st))), when(False{} && td, b)), Nat.add(when(False{} && td, a), 0n)), f)

def imp_left(a: Bool, +b: Bool, -c: Bool, h: M.Yes(imp(a, b && c))) -> M.Yes(imp(a, b)):
  match a:
    case True{}:
      M.left(b, c, h)
    case False{}:
      {==}

def imp_right(a: Bool, +b: Bool, -c: Bool, h: M.Yes(imp(a, b && c))) -> M.Yes(imp(a, c)):
  match a:
    case True{}:
      M.right(b, c, h)
    case False{}:
      {==}

def heat_ok(unfinished: Bool, +parts: +List<B.Part>, +ms: +List<Mark>, +t: B.Tick, +i: Nat, +powered: Bool, +gain: U32, +full: U32, +near: +List<B.Way>, +m: Mark, +w: B.Work,
  +coal: Nat, +sand: Nat, +made: Nat, +old: U32, +r: U32, +turn: Nat, +hw: M.Yes(sane(parts, ms, w)),
  +pw: M.Yes(powered), +ac: M.Yes(allow(main_of(m), M.Coal{})), +as: M.Yes(allow(main_of(m), M.Sand{})), +ai: M.Yes(allow(main_of(m), M.Silicon{})),
  +bt: M.Yes(imp(timed(B.Oven{powered, gain, full, near}), beats(unfinished, old, r, full))),
  +ar: M.Yes(around(near, B.all_sides(), parts, ms, output(main_of(m)), B.plain(i)))) ->
    Kept(parts, ms, i, B.Oven{powered, gain, full, near}, m, w,
      Nat.add(smelt_mass(B.Oven{powered, gain, full, near}, m, made, old), pay(B.Oven{powered, gain, full, near}, m)),
      B.heat(unfinished, coal, sand, made, r, full, turn, parts, t, i, near, w)):
  match unfinished:
    case True{}:
      +k = main_of(m)
      +p = {B.Oven{powered, gain, full, near} : B.Part}
      +n = M.within(r)
      +le = Nat.is_le(U32.to_nat(n), 1n+U32.to_nat(old))
      kept_same(parts, ms, i, p, m, w, Nat.add(smelt_mass(p, m, made, old), pay(p, m)), B.Smelt{1n+coal, 2n+sand, made, n, turn}, hw,
        M.joined(store_ok(k, 1n+coal, 2n+sand, made), imp(timed(p), seated(40n, n)),
          and3(allow(k, M.Coal{}), allow(k, M.Sand{}), imp(some(made), allow(k, M.Silicon{})), ac, as, imp_mk(some(made), allow(k, M.Silicon{}), ai)),
          imp_right(timed(p), le, seated(40n, n), bt)),
        T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{0n}, T.V{2n}}, T.V{3n}}}, [T.Claim{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}],
          [Nat.mul(40n, Nat.mul(made, worth(k, M.Silicon{}))), when(useful(p, m) && timed(p), U32.to_nat(n)), when(useful(p, m) && timed(p), U32.to_nat(old)), pay(p, m)],
          (warm_le(useful(p, m), timed(p), U32.to_nat(old), U32.to_nat(n), imp_left(timed(p), le, seated(40n, n), bt)), Unit{}), {==}))
    case False{}:
      +k = main_of(m)
      +p = {B.Oven{powered, gain, full, near} : B.Part}
      +n = M.within((r - full : U32))
      +le = Nat.is_le(Nat.add(40n, U32.to_nat(n)), 1n+U32.to_nat(old))
      +mo = Nat.mul(made, worth(k, M.Silicon{}))
      +hc = {M.joined(store_ok(k, coal, sand, 1n+made), imp(timed(p), seated(40n, n)),
          and3(imp(some(coal), allow(k, M.Coal{})), imp(some(sand), allow(k, M.Sand{})), allow(k, M.Silicon{}),
            imp_mk(some(coal), allow(k, M.Coal{}), ac), imp_mk(some(sand), allow(k, M.Sand{}), as), ai),
          imp_right(timed(p), le, seated(40n, n), bt)) : M.Yes(hold(parts, ms, i, p, m, B.Smelt{coal, sand, 1n+made, n, turn}))}
      +out = B.unload(parts, t, i, near, turn, B.silicon_only(), w)
      kept_more(parts, ms, i, p, m, w, smelt_mass(p, m, 1n+made, n), Nat.add(smelt_mass(p, m, made, old), pay(p, m)), B.crafted(out, coal, sand, made, n, turn, w),
        T.lin(T.Claim{T.Plus{T.Times{40n, T.Plus{T.V{0n}, T.V{1n}}}, T.V{2n}}, T.Plus{T.Plus{T.Times{40n, T.V{1n}}, T.V{3n}}, T.V{4n}}},
          [T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.V{2n}}, T.Plus{T.V{3n}, T.V{4n}}}],
          [worth(k, M.Silicon{}), mo, when(useful(p, m) && timed(p), U32.to_nat(n)), when(useful(p, m) && timed(p), U32.to_nat(old)), pay(p, m)],
          (done_le(fed(powered, k), stuck_of(k), timed(p), U32.to_nat(old), U32.to_nat(n),
            and3(powered, allow(k, M.Coal{}), allow(k, M.Sand{}), pw, ac, as), imp_left(timed(p), le, seated(40n, n), bt)), Unit{}), {==}),
        crafted_ok(out, parts, ms, i, p, m, w, coal, sand, made, n, turn, hw, hc, oven_unload(parts, ms, t, i, m, near, turn, w, hw, ai, ar)))

def cook_ok(ready: Bool, coal: Nat, sand: Nat, +parts: +List<B.Part>, +ms: +List<Mark>, +t: B.Tick, +i: Nat, +powered: Bool, +gain: U32, +full: U32, +near: +List<B.Way>, +m: Mark, +w: B.Work,
  +made: Nat, +progress: U32, +turn: Nat, +hw: M.Yes(sane(parts, ms, w)), +rd: M.Yes(imp(ready, powered)),
  +hc: M.Yes(hold(parts, ms, i, B.Oven{powered, gain, full, near}, m, B.Smelt{coal, sand, made, progress, turn})),
  +sd: M.Yes(sends(parts, ms, i, B.Oven{powered, gain, full, near}, m))) ->
    Kept(parts, ms, i, B.Oven{powered, gain, full, near}, m, w,
      Nat.add(smelt_mass(B.Oven{powered, gain, full, near}, m, made, progress), pay(B.Oven{powered, gain, full, near}, m)),
      B.cook(ready, coal, sand, made, progress, turn, gain, full, parts, t, i, near, w)):
  match ready coal sand:
    case True{} 1n++c 2n++s:
      +k = main_of(m)
      +p = {B.Oven{powered, gain, full, near} : B.Part}
      +so = store_ok(k, 1n+c, 2n+s, made)
      +cl = imp(timed(p), seated(40n, progress))
      +st = {M.left(so, cl, hc) : M.Yes(so)}
      +ac = {one3(allow(k, M.Coal{}), allow(k, M.Sand{}), imp(some(made), allow(k, M.Silicon{})), st) : M.Yes(allow(k, M.Coal{}))}
      +as = {two3(allow(k, M.Coal{}), allow(k, M.Sand{}), imp(some(made), allow(k, M.Silicon{})), st) : M.Yes(allow(k, M.Sand{}))}
      +r = M.rounded((progress + gain : U32))
      +f1 = imp(fed(powered, k), allow(k, M.Silicon{}))
      +ar = around(near, B.all_sides(), parts, ms, output(k), B.plain(i))
      heat_ok(U32.is_lt(r, full), parts, ms, t, i, powered, gain, full, near, m, w, c, s, made, progress, r, turn, hw, rd, ac, as,
        imp_get(fed(powered, k), allow(k, M.Silicon{}), M.left(f1, ar, sd), and3(powered, allow(k, M.Coal{}), allow(k, M.Sand{}), rd, ac, as)),
        timed_beat(gain, full, progress, M.right(so, cl, hc)), M.right(f1, ar, sd))
    case False{} +c +s:
      +p = {B.Oven{powered, gain, full, near} : B.Part}
      kept_same(parts, ms, i, p, m, w, Nat.add(smelt_mass(p, m, made, progress), pay(p, m)), B.Smelt{c, s, made, progress, turn}, hw, hc,
        A.le_add_r(smelt_mass(p, m, made, progress), pay(p, m)))
    case True{} 0n +s:
      +p = {B.Oven{powered, gain, full, near} : B.Part}
      kept_same(parts, ms, i, p, m, w, Nat.add(smelt_mass(p, m, made, progress), pay(p, m)), B.Smelt{0n, s, made, progress, turn}, hw, hc,
        A.le_add_r(smelt_mass(p, m, made, progress), pay(p, m)))
    case True{} 1n++c 0n:
      +p = {B.Oven{powered, gain, full, near} : B.Part}
      kept_same(parts, ms, i, p, m, w, Nat.add(smelt_mass(p, m, made, progress), pay(p, m)), B.Smelt{1n+c, 0n, made, progress, turn}, hw, hc,
        A.le_add_r(smelt_mass(p, m, made, progress), pay(p, m)))
    case True{} 1n++c 1n:
      +p = {B.Oven{powered, gain, full, near} : B.Part}
      kept_same(parts, ms, i, p, m, w, Nat.add(smelt_mass(p, m, made, progress), pay(p, m)), B.Smelt{1n+c, 1n, made, progress, turn}, hw, hc,
        A.le_add_r(smelt_mass(p, m, made, progress), pay(p, m)))

def ready_power(p: Bool, b: Bool) -> M.Yes(imp(p && b, p)):
  match p:
    case True{}:
      imp_mk(b, True{}, {==})
    case False{}:
      {==}

def oven_update(+parts: +List<B.Part>, +ms: +List<Mark>, +t: B.Tick, +i: Nat, +powered: Bool, +gain: U32, +full: U32, +near: +List<B.Way>, +m: Mark, +w: B.Work,
  +coal: Nat, +sand: Nat, +made: Nat, +progress: U32, +turn: Nat, +hw: M.Yes(sane(parts, ms, w)),
  +hc: M.Yes(hold(parts, ms, i, B.Oven{powered, gain, full, near}, m, B.Smelt{coal, sand, made, progress, turn})),
  +sd: M.Yes(sends(parts, ms, i, B.Oven{powered, gain, full, near}, m))) ->
    Kept(parts, ms, i, B.Oven{powered, gain, full, near}, m, w,
      Nat.add(smelt_mass(B.Oven{powered, gain, full, near}, m, made, progress), pay(B.Oven{powered, gain, full, near}, m)),
      B.update(Some{B.Oven{powered, gain, full, near}}, B.Smelt{coal, sand, made, progress, turn}, parts, t, i, w)):
  +p = {B.Oven{powered, gain, full, near} : B.Part}
  +rd = powered && (B.warm_of(t) && Nat.is_lt(made, 10n))
  dump_ok(B.fire_of(t), parts, ms, t, i, p, m, near, w, Nat.add(smelt_mass(p, m, made, progress), pay(p, m)),
    B.cook(rd, coal, sand, made, progress, turn, gain, full, parts, t, i, near, w),
    M.right(imp(fed(powered, main_of(m)), allow(main_of(m), M.Silicon{})), around(near, B.all_sides(), parts, ms, output(main_of(m)), B.plain(i)), sd),
    cook_ok(rd, coal, sand, parts, ms, t, i, powered, gain, full, near, m, w, made, progress, turn, hw, ready_power(powered, B.warm_of(t) && Nat.is_lt(made, 10n)), hc, sd))

# ---- Plastanium conveyors ----

def tray_silicon(+m: Mark, last: Maybe<&2, M.Item>, +count: Nat) -> Nat:
  Nat.mul(count, held_worth(main_of(m), last))

def tray_hold(+m: Mark, +last: Maybe<&2, M.Item>, h: M.Yes(held_ok(main_of(m), last))) -> M.Yes(held_ok(main_of(m), last) && True{}):
  M.joined(held_ok(main_of(m), last), True{}, h, {==})

# A full tray that stays.
def tray_stays(+parts: +List<B.Part>, +ms: +List<Mark>, +i: Nat, +p: B.Part, +m: Mark, +w: B.Work, +last: Maybe<&2, M.Item>, +count: Nat, +cool: Nat, +warm: Nat, +turn: Nat,
  +hw: M.Yes(sane(parts, ms, w)), +hl: M.Yes(held_ok(main_of(m), last))) ->
    Kept(parts, ms, i, p, m, w, Nat.mul(40n, tray_silicon(m, last, count)), B.Moved{B.Tray{last, count, True{}, cool, warm, turn}, w}):
  kept_still(parts, ms, i, p, m, w, tray_silicon(m, last, count), B.Tray{last, count, True{}, cool, warm, turn}, hw, tray_hold(m, last, hl), {==},
    A.le_refl(tray_silicon(m, last, count)))

def no_offer(item: M.Item, o: M.Yes(offered(B.tray_offer(None{}), item))) -> {None{} == Some{item} : Maybe<&2, M.Item>}:
  match item:
    case M.Coal{}:
      Empty.absurd({None{} == Some{M.Coal{}} : Maybe<&2, M.Item>}, M.clash(o))
    case M.Sand{}:
      Empty.absurd({None{} == Some{M.Sand{}} : Maybe<&2, M.Item>}, M.clash(o))
    case M.Silicon{}:
      Empty.absurd({None{} == Some{M.Silicon{}} : Maybe<&2, M.Item>}, M.clash(o))

def none_offers(k: Kinds) -> M.Yes(offers(B.tray_offer(None{}), k)):
  match k:
    case Kinds{c, s, si, st}:
      {==}

def one_less(z: Nat) -> {Nat.sub(1n+z, 1n) == z : Nat}:
  match z:
    case 0n:
      {==}
    case 1n+y:
      {==}

def tray_item(last: Maybe<&2, M.Item>, +item: M.Item, o: M.Yes(offered(B.tray_offer(last), item))) -> {last == Some{item} : Maybe<&2, M.Item>}:
  match last:
    case None{}:
      no_offer(item, o)
    case Some{+a}:
      Equal.cong(M.Item, Maybe<&2, M.Item>, x => Some{x}, a, item, is_only(a, item, None{}, o))

def tray_offers(last: Maybe<&2, M.Item>, +k: Kinds, h: M.Yes(held_ok(k, last))) -> M.Yes(offers(B.tray_offer(last), k)):
  match last:
    case None{}:
      none_offers(k)
    case Some{+a}:
      only_offers(a, None{}, k, h)

def tray_open(last: Maybe<&2, M.Item>) -> {B.all_sides() == open_of(B.tray_offer(last)) : B.Sides}:
  match last:
    case None{}:
      {==}
    case Some{+a}:
      only_open(a, None{})

def tray_done_ok(done: Bool, +parts: +List<B.Part>, +ms: +List<Mark>, +i: Nat, +p: B.Part, +m: Mark, +v: B.Work, +j: Nat, +b: Nat, -more: Nat -> B.Work -> B.Moved,
  +hv: M.Yes(sane(parts, ms, v)), g: Kept(parts, ms, i, p, m, v, Nat.mul(40n, b), more(j)(v))) ->
    Kept(parts, ms, i, p, m, v, Nat.mul(40n, b), B.tray_done(done, j, v, more)):
  match done:
    case True{}:
      kept_still(parts, ms, i, p, m, v, b, B.Tray{None{}, 0n, False{}, 0n, 0n, j}, hv, {==}, {==}, A.zero_le(b))
    case False{}:
      g

def poured_ok(out: Maybe<&2, B.Sent>, +parts: +List<B.Part>, +ms: +List<Mark>, +i: Nat, +p: B.Part, +m: Mark, +w: B.Work, +last: Maybe<&2, M.Item>, +less: Nat, +turn: Nat,
  +t: B.Tick, +near: +List<B.Way>, +hw: M.Yes(sane(parts, ms, w)), +hl: M.Yes(held_ok(main_of(m), last)),
  next: @j:Nat -> @v:B.Work -> M.Yes(sane(parts, ms, v)) -> Kept(parts, ms, i, p, m, v, Nat.mul(40n, tray_silicon(m, last, less)), B.pour_out(less, last, Nat.sub(1n+less, 1n), j, parts, t, i, near, v)),
  g: Went(out, parts, ms, Some{i}, main_of(m), B.tray_offer(last), w)) ->
    Kept(parts, ms, i, p, m, w, Nat.mul(40n, tray_silicon(m, last, 1n+less)), B.poured(out, last, 1n+less, turn, w, k => u => B.pour_out(less, last, Nat.sub(1n+less, 1n), k, parts, t, i, near, u))):
  match out:
    case None{}:
      tray_stays(parts, ms, i, p, m, w, last, 1n+less, 0n, 0n, turn, hw, hl)
    case Some{B.Sent{+j, +item, +v}}:
      (o, +a) = g
      +hv = sane_after(parts, ms, Some{i}, w, worth(main_of(m), item), v, a)
      +r = B.tray_done(Nat.is_eq(1n+less, 1n), j, v, k => u => B.pour_out(less, last, Nat.sub(1n+less, 1n), k, parts, t, i, near, u))
      kept_join(parts, ms, i, p, m, w, held_worth(main_of(m), last), tray_silicon(m, last, less), r,
        kept_after(parts, ms, i, p, m, w, v, held_worth(main_of(m), last), Nat.mul(40n, tray_silicon(m, last, less)), r,
          (%Equal.sym(Maybe<&2, M.Item>, last, Some{item}, tray_item(last, item, o)) : Step(parts, ms, Some{i}, w, held_worth(main_of(m), _), v)
          a),
          tray_done_ok(Nat.is_eq(1n+less, 1n), parts, ms, i, p, m, v, j, tray_silicon(m, last, less), k => u => B.pour_out(less, last, Nat.sub(1n+less, 1n), k, parts, t, i, near, u), hv, next(j)(v)(hv))))

def pour_out_ok(n: Nat, +c: Nat, +last: Maybe<&2, M.Item>, +parts: +List<B.Part>, +ms: +List<Mark>, +t: B.Tick, +i: Nat, +p: B.Part, +m: Mark, +near: +List<B.Way>, +turn: Nat, +w: B.Work,
  +e: {n == c : Nat}, +hw: M.Yes(sane(parts, ms, w)), +hl: M.Yes(held_ok(main_of(m), last)),
  +ar: M.Yes(around(near, B.all_sides(), parts, ms, main_of(m), B.plain(i)))) ->
    Kept(parts, ms, i, p, m, w, Nat.mul(40n, tray_silicon(m, last, c)), B.pour_out(n, last, c, turn, parts, t, i, near, w)):
  match n:
    case 0n:
      tray_stays(parts, ms, i, p, m, w, last, c, 0n, 0n, turn, hw, hl)
    case 1n++z:
      %e : Kept(parts, ms, i, p, m, w, Nat.mul(40n, tray_silicon(m, last, _)), B.pour_out(1n+z, last, _, turn, parts, t, i, near, w))
      poured_ok(B.unload(parts, t, i, near, turn, B.tray_offer(last), w), parts, ms, i, p, m, w, last, z, turn, t, near, hw, hl,
        j => +v => hv =>
          (%Equal.sym(Nat, Nat.sub(1n+z, 1n), z, one_less(z)) :
            Kept(parts, ms, i, p, m, v, Nat.mul(40n, tray_silicon(m, last, z)), B.pour_out(z, last, _, j, parts, t, i, near, v))
          pour_out_ok(z, z, last, parts, ms, t, i, p, m, near, j, v, {==}, hv, hl, ar)),
        unload_ok(parts, ms, Some{i}, t, i, near, turn, main_of(m), B.tray_offer(last), w, hw, tray_offers(last, main_of(m), hl),
          (%tray_open(last) : M.Yes(around(near, _, parts, ms, main_of(m), B.plain(i)))
          ar)))

# The next tray may hold what this one holds, and for silicon only if it is worth no more there.
def shunt_get(+k: Kinds, +m: Mark, last: Maybe<&2, M.Item>, +h: M.Yes(shunt(k, Some{m})), +hl: M.Yes(held_ok(k, last))) ->
    M.Both(M.Yes(held_ok(main_of(m), last)), T.Le(held_worth(main_of(m), last), held_worth(k, last))):
  match last:
    case None{}:
      ({==}, {==})
    case Some{M.Coal{}}:
      +g = {per_get(k, M.Coal{}, land(main_of(m), M.Coal{}, worth(k, M.Coal{})), land(main_of(m), M.Sand{}, worth(k, M.Sand{})), land(main_of(m), M.Silicon{}, worth(k, M.Silicon{})), h, hl) : M.Yes(land(main_of(m), M.Coal{}, worth(k, M.Coal{})))}
      (allowed(main_of(m), M.Coal{}, worth(k, M.Coal{}), g), worth_le(main_of(m), M.Coal{}, worth(k, M.Coal{}), g))
    case Some{M.Sand{}}:
      +g = {per_get(k, M.Sand{}, land(main_of(m), M.Coal{}, worth(k, M.Coal{})), land(main_of(m), M.Sand{}, worth(k, M.Sand{})), land(main_of(m), M.Silicon{}, worth(k, M.Silicon{})), h, hl) : M.Yes(land(main_of(m), M.Sand{}, worth(k, M.Sand{})))}
      (allowed(main_of(m), M.Sand{}, worth(k, M.Sand{}), g), worth_le(main_of(m), M.Sand{}, worth(k, M.Sand{}), g))
    case Some{M.Silicon{}}:
      +g = {per_get(k, M.Silicon{}, land(main_of(m), M.Coal{}, worth(k, M.Coal{})), land(main_of(m), M.Sand{}, worth(k, M.Sand{})), land(main_of(m), M.Silicon{}, worth(k, M.Silicon{})), h, hl) : M.Yes(land(main_of(m), M.Silicon{}, worth(k, M.Silicon{})))}
      (allowed(main_of(m), M.Silicon{}, worth(k, M.Silicon{}), g), worth_le(main_of(m), M.Silicon{}, worth(k, M.Silicon{}), g))

def front_fill(+parts: +List<B.Part>, +ms: +List<Mark>, +j: Nat, +p: B.Part, +m: Mark, +k: Kinds, +last: Maybe<&2, M.Item>, +count: Nat,
  +l2: Maybe<&2, M.Item>, +c2: Nat, +cool: Nat, +warm: Nat, +t2: Nat, +cl: Nat, +wm: Nat, +f: M.Yes(hold(parts, ms, j, p, m, B.Tray{l2, c2, False{}, cl, wm, t2})),
  g: M.Both(M.Yes(held_ok(main_of(m), last)), T.Le(held_worth(main_of(m), last), held_worth(k, last)))) ->
    M.Both(M.Yes(hold(parts, ms, j, p, m, B.Tray{last, Nat.add(c2, count), True{}, cool, warm, t2})),
      T.Le(mass(p, m, B.Tray{last, Nat.add(c2, count), True{}, cool, warm, t2}), Nat.mul(40n, Nat.mul(count, held_worth(k, last))))):
  (a, +b) = g
  +v = held_worth(main_of(m), last)
  +c = {B.Tray{last, Nat.add(c2, count), True{}, cool, warm, t2} : B.Cell}
  (tray_hold(m, last, a),
    (%Equal.sym(Nat, mass(p, m, c), Nat.mul(40n, Nat.mul(Nat.add(c2, count), v)), flat_mass(p, m, c, {==})) :
      T.Le(_, Nat.mul(40n, Nat.mul(count, held_worth(k, last))))
    %Equal.sym(Nat, c2, 0n, M.nat_sound(c2, 0n, M.right(held_ok(main_of(m), l2), Nat.is_eq(c2, 0n), f))) :
      T.Le(Nat.mul(40n, Nat.mul(Nat.add(_, count), v)), Nat.mul(40n, Nat.mul(count, held_worth(k, last))))
    A.mul_le_mul_l(40n, Nat.mul(count, v), Nat.mul(count, held_worth(k, last)), A.mul_le_mul_l(count, v, held_worth(k, last), b))))

# The front one was not full, so it was empty.
def front_takes(cell: Maybe<&2, B.Cell>, mp: Maybe<&2, B.Part>, mk: Maybe<&2, Mark>, +j: Nat, +parts: +List<B.Part>, +ms: +List<Mark>, +k: Kinds, +last: Maybe<&2, M.Item>, +count: Nat,
  +l2: Maybe<&2, M.Item>, +c2: Nat, +cool: Nat, +warm: Nat, +t2: Nat, +cl: Nat, +wm: Nat,
  +ec: {cell == Some{B.Tray{l2, c2, False{}, cl, wm, t2}} : Maybe<&2, B.Cell>},
  +f: M.Yes(fits(mp, mk, cell, j, parts, ms)), +h: M.Yes(shunt(k, mk)), +hl: M.Yes(held_ok(k, last))) ->
    M.Both(M.Yes(suits(mp, mk, j, parts, ms, B.Tray{last, Nat.add(c2, count), True{}, cool, warm, t2})),
      T.Le(new_mass(mp, mk, B.Tray{last, Nat.add(c2, count), True{}, cool, warm, t2}), Nat.mul(40n, Nat.mul(count, held_worth(k, last))))):
  match mp mk:
    case None{} mk:
      ({==}, A.zero_le(Nat.mul(40n, Nat.mul(count, held_worth(k, last)))))
    case Some{+p} None{}:
      ({==}, A.zero_le(Nat.mul(40n, Nat.mul(count, held_worth(k, last)))))
    case Some{+p} Some{+m}:
      front_fill(parts, ms, j, p, m, k, last, count, l2, c2, cool, warm, t2, cl, wm,
        (%ec : M.Yes(fits(Some{p}, Some{m}, _, j, parts, ms))
        f), shunt_get(k, m, last, h, hl))

def passed_ok(+parts: +List<B.Part>, +ms: +List<Mark>, +i: Nat, +p: B.Part, +m: Mark, +w: B.Work, +j: Nat, +last: Maybe<&2, M.Item>, +count: Nat, +warm: Nat, +turn: Nat,
  +l2: Maybe<&2, M.Item>, +c2: Nat, +t2: Nat, +hw: M.Yes(sane(parts, ms, w)), +hl: M.Yes(held_ok(main_of(m), last)),
  g: M.Both(M.Yes(suits(List.get(&2, B.Part, parts, j), List.get(&2, Mark, ms, j), j, parts, ms, B.Tray{last, Nat.add(c2, count), True{}, 16n, 0n, t2})),
    T.Le(new_mass(List.get(&2, B.Part, parts, j), List.get(&2, Mark, ms, j), B.Tray{last, Nat.add(c2, count), True{}, 16n, 0n, t2}),
      Nat.mul(40n, tray_silicon(m, last, count))))) ->
    Kept(parts, ms, i, p, m, w, Nat.mul(40n, tray_silicon(m, last, count)),
      B.Moved{B.Tray{last, 0n, False{}, 30n, 15n, turn}, B.put(j, B.Tray{last, Nat.add(c2, count), True{}, 16n, 0n, t2}, False{}, w)}):
  (a, b) = g
  +d = {B.Tray{last, Nat.add(c2, count), True{}, 16n, 0n, t2} : B.Cell}
  kept_gone(parts, ms, i, p, m, w, B.put(j, d, False{}, w), tray_silicon(m, last, count), B.Tray{last, 0n, False{}, 30n, 15n, turn},
    put_ok(parts, ms, Some{i}, j, d, False{}, w, tray_silicon(m, last, count), hw, a,
      A.le_trans(new_mass(List.get(&2, B.Part, parts, j), List.get(&2, Mark, ms, j), d), Nat.mul(40n, tray_silicon(m, last, count)),
        Nat.add(mass_at(parts, ms, B.cells_of(w), j), Nat.mul(40n, tray_silicon(m, last, count))), b,
        T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{0n}}}, [], [Nat.mul(40n, tray_silicon(m, last, count)), mass_at(parts, ms, B.cells_of(w), j)], Unit{}, {==})),
      no => Empty.absurd({due_of(List.get(&2, B.Part, parts, j), List.get(&2, Mark, ms, j)) == 0n : Nat}, M.clash(no))),
    tray_hold(m, last, hl), {==}, {==})

def pass_to_ok(front: Maybe<&2, Nat>, part: Maybe<&2, B.Part>, cell: Maybe<&2, B.Cell>, +parts: +List<B.Part>, +ms: +List<Mark>, +i: Nat, +p: B.Part, +m: Mark, +w: B.Work,
  +last: Maybe<&2, M.Item>, +count: Nat, +warm: Nat, +turn: Nat, +hw: M.Yes(sane(parts, ms, w)), +hl: M.Yes(held_ok(main_of(m), last)),
  +ec: {cell == B.cell_at(B.cells_of(w), front) : Maybe<&2, B.Cell>}, +h: M.Yes(shunt(main_of(m), mark_at(ms, front)))) ->
    Kept(parts, ms, i, p, m, w, Nat.mul(40n, tray_silicon(m, last, count)), B.pass_to(front, part, cell, last, count, warm, turn, w)):
  match front:
    case None{}:
      tray_stays(parts, ms, i, p, m, w, last, count, 0n, warm, turn, hw, hl)
    case Some{+j}:
      match part:
        case Some{B.Stack{d2, f2, n2}}:
          match cell:
            case Some{B.Tray{+l2, +c2, full2, +cool2, +warm2, +t2}}:
              match full2:
                case True{}:
                  tray_stays(parts, ms, i, p, m, w, last, count, 0n, warm, turn, hw, hl)
                case False{}:
                  passed_ok(parts, ms, i, p, m, w, j, last, count, warm, turn, l2, c2, t2, hw, hl,
                    front_takes(List.get(&2, B.Cell, B.cells_of(w), j), List.get(&2, B.Part, parts, j), List.get(&2, Mark, ms, j), j, parts, ms, main_of(m), last, count,
                      l2, c2, 16n, 0n, t2, cool2, warm2,
                      Equal.sym(Maybe<&2, B.Cell>, Some{B.Tray{l2, c2, False{}, cool2, warm2, t2}}, List.get(&2, B.Cell, B.cells_of(w), j), ec),
                      fine_in(parts, ms, w, j, hw), h, hl))
            case None{}:
              tray_stays(parts, ms, i, p, m, w, last, count, 0n, warm, turn, hw, hl)
            case Some{B.Belt{+z0, +z1, +z2}}:
              tray_stays(parts, ms, i, p, m, w, last, count, 0n, warm, turn, hw, hl)
            case Some{B.Smelt{+z0, +z1, +z2, +z3, +z4}}:
              tray_stays(parts, ms, i, p, m, w, last, count, 0n, warm, turn, hw, hl)
            case Some{B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}}:
              tray_stays(parts, ms, i, p, m, w, last, count, 0n, warm, turn, hw, hl)
            case Some{B.Lanes{+z0, +z1, +z2, +z3, +z4}}:
              tray_stays(parts, ms, i, p, m, w, last, count, 0n, warm, turn, hw, hl)
            case Some{B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}}:
              tray_stays(parts, ms, i, p, m, w, last, count, 0n, warm, turn, hw, hl)
            case Some{B.Flips{+z0, +z1, +z2, +z3}}:
              tray_stays(parts, ms, i, p, m, w, last, count, 0n, warm, turn, hw, hl)
            case Some{B.Lift{+z0, +z1, +z2}}:
              tray_stays(parts, ms, i, p, m, w, last, count, 0n, warm, turn, hw, hl)
            case Some{B.Still{}}:
              tray_stays(parts, ms, i, p, m, w, last, count, 0n, warm, turn, hw, hl)
        case None{}:
          tray_stays(parts, ms, i, p, m, w, last, count, 0n, warm, turn, hw, hl)
        case Some{B.Track{+z0, +z1, +z2, +z3, +z4}}:
          tray_stays(parts, ms, i, p, m, w, last, count, 0n, warm, turn, hw, hl)
        case Some{B.Oven{+z0, +z1, +z2, +z3}}:
          tray_stays(parts, ms, i, p, m, w, last, count, 0n, warm, turn, hw, hl)
        case Some{B.Hub{+z0}}:
          tray_stays(parts, ms, i, p, m, w, last, count, 0n, warm, turn, hw, hl)
        case Some{B.Cross{+z0}}:
          tray_stays(parts, ms, i, p, m, w, last, count, 0n, warm, turn, hw, hl)
        case Some{B.Span{+z0, +z1, +z2, +z3, +z4}}:
          tray_stays(parts, ms, i, p, m, w, last, count, 0n, warm, turn, hw, hl)
        case Some{B.Gate{+z0, +z1, +z2}}:
          tray_stays(parts, ms, i, p, m, w, last, count, 0n, warm, turn, hw, hl)
        case Some{B.Lifter{+z0, +z1, +z2}}:
          tray_stays(parts, ms, i, p, m, w, last, count, 0n, warm, turn, hw, hl)
        case Some{B.Sink{}}:
          tray_stays(parts, ms, i, p, m, w, last, count, 0n, warm, turn, hw, hl)
        case Some{B.Fixed{}}:
          tray_stays(parts, ms, i, p, m, w, last, count, 0n, warm, turn, hw, hl)

def pass_on_ok(go: Bool, +front: Maybe<&2, Nat>, +parts: +List<B.Part>, +ms: +List<Mark>, +i: Nat, +p: B.Part, +m: Mark, +w: B.Work,
  +last: Maybe<&2, M.Item>, +count: Nat, +warm: Nat, +turn: Nat, +hw: M.Yes(sane(parts, ms, w)), +hl: M.Yes(held_ok(main_of(m), last)),
  +h: M.Yes(shunt(main_of(m), mark_at(ms, front)))) ->
    Kept(parts, ms, i, p, m, w, Nat.mul(40n, tray_silicon(m, last, count)), B.pass_on(go, front, last, count, warm, turn, parts, w)):
  match go:
    case False{}:
      tray_stays(parts, ms, i, p, m, w, last, count, 0n, warm, turn, hw, hl)
    case True{}:
      pass_to_ok(front, B.part_at(parts, front), B.cell_at(B.cells_of(w), front), parts, ms, i, p, m, w, last, count, warm, turn, hw, hl, {==}, h)

def stack_update(go: Bool, dock: B.Dock, +front: Maybe<&2, Nat>, +near: +List<B.Way>, +parts: +List<B.Part>, +ms: +List<Mark>, +t: B.Tick, +i: Nat, +p: B.Part, +m: Mark, +w: B.Work,
  +last: Maybe<&2, M.Item>, +count: Nat, +full: Bool, +cool: Nat, +warm: Nat, +turn: Nat, +hw: M.Yes(sane(parts, ms, w)),
  +hc: M.Yes(held_ok(main_of(m), last) && (full || Nat.is_eq(count, 0n))), +sd: M.Yes(sends(parts, ms, i, B.Stack{dock, front, near}, m))) ->
    Kept(parts, ms, i, p, m, w, Nat.mul(40n, tray_silicon(m, last, count)), B.hauling(go, dock, front, near, last, count, full, cool, warm, turn, parts, t, i, w)):
  match go:
    case False{}:
      kept_still(parts, ms, i, p, m, w, tray_silicon(m, last, count), B.Tray{last, count, full, cool, warm, turn}, hw, hc, {==}, A.le_refl(tray_silicon(m, last, count)))
    case True{}:
      match dock:
        case B.Unloads{}:
          pour_out_ok(count, count, last, parts, ms, t, i, p, m, near, turn, w, {==}, hw, M.left(held_ok(main_of(m), last), full || Nat.is_eq(count, 0n), hc),
            M.left(around(near, B.all_sides(), parts, ms, main_of(m), B.plain(i)), True{}, sd))
        case B.Loads{}:
          pass_on_ok(Nat.is_lt(9n, count), front, parts, ms, i, p, m, w, last, count, warm, turn, hw, M.left(held_ok(main_of(m), last), full || Nat.is_eq(count, 0n), hc), sd)
        case B.Hauls{}:
          pass_on_ok(True{}, front, parts, ms, i, p, m, w, last, count, warm, turn, hw, M.left(held_ok(main_of(m), last), full || Nat.is_eq(count, 0n), hc), sd)

# ---- A block that can give an item still can after a handover ----

def Rich(got: Maybe<&2, B.Cell>, +p: Maybe<&2, B.Part>, +item: M.Item) -> Data:
  match got:
    case None{}:
      Unit
    case Some{+d}:
      M.Yes(B.gives_at(p, Some{d}, item))

def guard_rich(ok: Bool, +d: B.Cell, +p: Maybe<&2, B.Part>, +item: M.Item, h: M.Yes(B.gives_at(p, Some{d}, item))) -> Rich(B.guard(ok, d), p, item):
  match ok:
    case True{}:
      h
    case False{}:
      Unit{}

def oven_rich(it: M.Item, item: M.Item, +coal: Nat, +sand: Nat, +made: Nat, +progress: U32, +turn: Nat, +powered: Bool, +gain: U32, +full: U32, +near: +List<B.Way>,
  +h: M.Yes(Bool.not(Nat.is_eq(B.pick3(item, sand, coal, made), 0n)))) ->
    Rich(B.oven_take(coal, sand, made, progress, turn, it), Some{B.Oven{powered, gain, full, near}}, item):
  match it item:
    case M.Coal{} M.Coal{}:
      guard_rich(Nat.is_lt(coal, 10n), B.Smelt{1n+coal, sand, made, progress, turn}, Some{B.Oven{powered, gain, full, near}}, M.Coal{}, {==})
    case M.Coal{} M.Sand{}:
      guard_rich(Nat.is_lt(coal, 10n), B.Smelt{1n+coal, sand, made, progress, turn}, Some{B.Oven{powered, gain, full, near}}, M.Sand{}, h)
    case M.Coal{} M.Silicon{}:
      guard_rich(Nat.is_lt(coal, 10n), B.Smelt{1n+coal, sand, made, progress, turn}, Some{B.Oven{powered, gain, full, near}}, M.Silicon{}, h)
    case M.Sand{} M.Coal{}:
      guard_rich(Nat.is_lt(sand, 10n), B.Smelt{coal, 1n+sand, made, progress, turn}, Some{B.Oven{powered, gain, full, near}}, M.Coal{}, h)
    case M.Sand{} M.Sand{}:
      guard_rich(Nat.is_lt(sand, 10n), B.Smelt{coal, 1n+sand, made, progress, turn}, Some{B.Oven{powered, gain, full, near}}, M.Sand{}, {==})
    case M.Sand{} M.Silicon{}:
      guard_rich(Nat.is_lt(sand, 10n), B.Smelt{coal, 1n+sand, made, progress, turn}, Some{B.Oven{powered, gain, full, near}}, M.Silicon{}, h)
    case M.Silicon{} M.Coal{}:
      Unit{}
    case M.Silicon{} M.Sand{}:
      Unit{}
    case M.Silicon{} M.Silicon{}:
      Unit{}

def take_rich(p: Maybe<&2, B.Part>, c: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, +it: M.Item, +tock: Bool, +item: M.Item, +h: M.Yes(B.gives_at(p, c, item))) ->
    Rich(B.take(p, c, dir, f, it, tock), p, item):
  match p:
    case None{}:
      Unit{}
    case Some{B.Track{+q0, +q1, +q2, +q3, +q4}}:
      match c:
        case None{}:
          Unit{}
        case Some{B.Belt{+z0, +z1, +z2}}:
          no_yes(Rich(B.take(Some{B.Track{q0, q1, q2, q3, q4}}, Some{B.Belt{z0, z1, z2}}, dir, f, it, tock), Some{B.Track{q0, q1, q2, q3, q4}}, item), h)
        case Some{B.Smelt{+z0, +z1, +z2, +z3, +z4}}:
          Unit{}
        case Some{B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}}:
          Unit{}
        case Some{B.Lanes{+z0, +z1, +z2, +z3, +z4}}:
          Unit{}
        case Some{B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}}:
          Unit{}
        case Some{B.Flips{+z0, +z1, +z2, +z3}}:
          Unit{}
        case Some{B.Lift{+z0, +z1, +z2}}:
          Unit{}
        case Some{B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}}:
          Unit{}
        case Some{B.Still{}}:
          Unit{}
    case Some{B.Oven{+q0, +q1, +q2, +q3}}:
      match c:
        case None{}:
          Unit{}
        case Some{B.Belt{+z0, +z1, +z2}}:
          Unit{}
        case Some{B.Smelt{+z0, +z1, +z2, +z3, +z4}}:
          oven_rich(it, item, z0, z1, z2, z3, z4, q0, q1, q2, q3, h)
        case Some{B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}}:
          Unit{}
        case Some{B.Lanes{+z0, +z1, +z2, +z3, +z4}}:
          Unit{}
        case Some{B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}}:
          Unit{}
        case Some{B.Flips{+z0, +z1, +z2, +z3}}:
          Unit{}
        case Some{B.Lift{+z0, +z1, +z2}}:
          Unit{}
        case Some{B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}}:
          Unit{}
        case Some{B.Still{}}:
          Unit{}
    case Some{B.Hub{+q0}}:
      match c:
        case None{}:
          Unit{}
        case Some{B.Belt{+z0, +z1, +z2}}:
          Unit{}
        case Some{B.Smelt{+z0, +z1, +z2, +z3, +z4}}:
          Unit{}
        case Some{B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}}:
          no_yes(Rich(B.take(Some{B.Hub{q0}}, Some{B.Held{z0, z1, z2, z3, z4, z5, z6}}, dir, f, it, tock), Some{B.Hub{q0}}, item), h)
        case Some{B.Lanes{+z0, +z1, +z2, +z3, +z4}}:
          Unit{}
        case Some{B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}}:
          Unit{}
        case Some{B.Flips{+z0, +z1, +z2, +z3}}:
          Unit{}
        case Some{B.Lift{+z0, +z1, +z2}}:
          Unit{}
        case Some{B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}}:
          Unit{}
        case Some{B.Still{}}:
          Unit{}
    case Some{B.Cross{+q0}}:
      match c:
        case None{}:
          Unit{}
        case Some{B.Belt{+z0, +z1, +z2}}:
          Unit{}
        case Some{B.Smelt{+z0, +z1, +z2, +z3, +z4}}:
          Unit{}
        case Some{B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}}:
          Unit{}
        case Some{B.Lanes{+z0, +z1, +z2, +z3, +z4}}:
          no_yes(Rich(B.take(Some{B.Cross{q0}}, Some{B.Lanes{z0, z1, z2, z3, z4}}, dir, f, it, tock), Some{B.Cross{q0}}, item), h)
        case Some{B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}}:
          Unit{}
        case Some{B.Flips{+z0, +z1, +z2, +z3}}:
          Unit{}
        case Some{B.Lift{+z0, +z1, +z2}}:
          Unit{}
        case Some{B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}}:
          Unit{}
        case Some{B.Still{}}:
          Unit{}
    case Some{B.Span{+q0, +q1, +q2, +q3, +q4}}:
      match c:
        case None{}:
          Unit{}
        case Some{B.Belt{+z0, +z1, +z2}}:
          Unit{}
        case Some{B.Smelt{+z0, +z1, +z2, +z3, +z4}}:
          Unit{}
        case Some{B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}}:
          Unit{}
        case Some{B.Lanes{+z0, +z1, +z2, +z3, +z4}}:
          Unit{}
        case Some{B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}}:
          no_yes(Rich(B.take(Some{B.Span{q0, q1, q2, q3, q4}}, Some{B.Stock{z0, z1, z2, z3, z4, z5, z6, z7}}, dir, f, it, tock), Some{B.Span{q0, q1, q2, q3, q4}}, item), h)
        case Some{B.Flips{+z0, +z1, +z2, +z3}}:
          Unit{}
        case Some{B.Lift{+z0, +z1, +z2}}:
          Unit{}
        case Some{B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}}:
          Unit{}
        case Some{B.Still{}}:
          Unit{}
    case Some{B.Gate{+q0, +q1, +q2}}:
      Unit{}
    case Some{B.Lifter{+q0, +q1, +q2}}:
      Unit{}
    case Some{B.Stack{+q0, +q1, +q2}}:
      match q0:
        case B.Loads{}:
          match c:
            case None{}:
              Unit{}
            case Some{B.Belt{+z0, +z1, +z2}}:
              Unit{}
            case Some{B.Smelt{+z0, +z1, +z2, +z3, +z4}}:
              Unit{}
            case Some{B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}}:
              Unit{}
            case Some{B.Lanes{+z0, +z1, +z2, +z3, +z4}}:
              Unit{}
            case Some{B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}}:
              Unit{}
            case Some{B.Flips{+z0, +z1, +z2, +z3}}:
              Unit{}
            case Some{B.Lift{+z0, +z1, +z2}}:
              Unit{}
            case Some{B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}}:
              no_yes(Rich(B.take(Some{B.Stack{B.Loads{}, q1, q2}}, Some{B.Tray{z0, z1, z2, z3, z4, z5}}, dir, f, it, tock), Some{B.Stack{B.Loads{}, q1, q2}}, item), h)
            case Some{B.Still{}}:
              Unit{}
        case B.Unloads{}:
          match c:
            case None{}:
              Unit{}
            case Some{B.Belt{+z0, +z1, +z2}}:
              Unit{}
            case Some{B.Smelt{+z0, +z1, +z2, +z3, +z4}}:
              Unit{}
            case Some{B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}}:
              Unit{}
            case Some{B.Lanes{+z0, +z1, +z2, +z3, +z4}}:
              Unit{}
            case Some{B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}}:
              Unit{}
            case Some{B.Flips{+z0, +z1, +z2, +z3}}:
              Unit{}
            case Some{B.Lift{+z0, +z1, +z2}}:
              Unit{}
            case Some{B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}}:
              Unit{}
            case Some{B.Still{}}:
              Unit{}
        case B.Hauls{}:
          match c:
            case None{}:
              Unit{}
            case Some{B.Belt{+z0, +z1, +z2}}:
              Unit{}
            case Some{B.Smelt{+z0, +z1, +z2, +z3, +z4}}:
              Unit{}
            case Some{B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}}:
              Unit{}
            case Some{B.Lanes{+z0, +z1, +z2, +z3, +z4}}:
              Unit{}
            case Some{B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}}:
              Unit{}
            case Some{B.Flips{+z0, +z1, +z2, +z3}}:
              Unit{}
            case Some{B.Lift{+z0, +z1, +z2}}:
              Unit{}
            case Some{B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}}:
              Unit{}
            case Some{B.Still{}}:
              Unit{}
    case Some{B.Sink{}}:
      Unit{}
    case Some{B.Fixed{}}:
      Unit{}

# Setting a cell keeps what the block at j can give if the new cell does.
def set_rich(cs: +List<B.Cell>, i: Nat, +d: B.Cell, j: Nat, +p: Maybe<&2, B.Part>, +item: M.Item, +h: M.Yes(B.gives_at(p, List.get(&2, B.Cell, cs, j), item)),
  +n: M.Yes(imp(Nat.is_eq(i, j), B.gives_at(p, Some{d}, item)))) -> M.Yes(B.gives_at(p, List.get(&2, B.Cell, List.set(&2, B.Cell, cs, i, d), j), item)):
  match cs i j:
    case Nil{} i j:
      h
    case Con{+c, +r} 0n 0n:
      n
    case Con{+c, +r} 0n 1n++j:
      h
    case Con{+c, +r} 1n++i 0n:
      h
    case Con{+c, +r} 1n++i 1n++j:
      set_rich(r, i, d, j, p, item, h, n)

# The block at j of w can give the item.
def able(+parts: +List<B.Part>, +w: B.Work, +j: Nat, +item: M.Item) -> Bool:
  B.gives_at(List.get(&2, B.Part, parts, j), List.get(&2, B.Cell, B.cells_of(w), j), item)

def put_able(+parts: +List<B.Part>, w: B.Work, +i: Nat, +d: B.Cell, +woke: Bool, +j: Nat, +item: M.Item, +h: M.Yes(able(parts, w, j, item)),
  +n: M.Yes(imp(Nat.is_eq(i, j), B.gives_at(List.get(&2, B.Part, parts, j), Some{d}, item)))) -> M.Yes(able(parts, B.put(i, d, woke, w), j, item)):
  match w:
    case B.Work{+cells, done, todo, sold, wrong, lost}:
      set_rich(cells, i, d, j, List.get(&2, B.Part, parts, j), item, h, n)

def lose_able(+parts: +List<B.Part>, w: B.Work, +j: Nat, +item: M.Item, h: M.Yes(able(parts, w, j, item))) -> M.Yes(able(parts, B.lose(w), j, item)):
  match w:
    case B.Work{cells, done, todo, sold, wrong, lost}:
      h

def ship_able(it: M.Item, +parts: +List<B.Part>, w: B.Work, +j: Nat, +item: M.Item, h: M.Yes(able(parts, w, j, item))) -> M.Yes(able(parts, B.ship(it, w), j, item)):
  match it w:
    case M.Coal{} B.Work{cells, done, todo, sold, wrong, lost}:
      h
    case M.Sand{} B.Work{cells, done, todo, sold, wrong, lost}:
      h
    case M.Silicon{} B.Work{cells, done, todo, sold, wrong, lost}:
      h

def got_able(got: Maybe<&2, B.Cell>, +parts: +List<B.Part>, +w: B.Work, +i: Nat, +woke: Bool, +j: Nat, +item: M.Item, +h: M.Yes(able(parts, w, j, item)),
  g: Rich(got, List.get(&2, B.Part, parts, i), item)) -> M.Yes(able(parts, B.stored(got, woke, Some{i}, w), j, item)):
  match got:
    case None{}:
      lose_able(parts, w, j, item, h)
    case Some{+d}:
      put_able(parts, w, i, d, woke, j, item, h, imp_fn(Nat.is_eq(i, j), B.gives_at(List.get(&2, B.Part, parts, j), Some{d}, item), e =>
        (%M.nat_sound(i, j, e) : M.Yes(B.gives_at(List.get(&2, B.Part, parts, _), Some{d}, item))
        g)))

# Where i is not j, the cell at i need not be able.
def got_other(got: Maybe<&2, B.Cell>, +parts: +List<B.Part>, +w: B.Work, +i: Nat, +woke: Bool, +j: Nat, +item: M.Item, +h: M.Yes(able(parts, w, j, item)),
  +ne: {Nat.is_eq(i, j) == False{} : Bool}) -> M.Yes(able(parts, B.stored(got, woke, Some{i}, w), j, item)):
  match got:
    case None{}:
      lose_able(parts, w, j, item, h)
    case Some{+d}:
      put_able(parts, w, i, d, woke, j, item, h,
        (%Equal.sym(Bool, Nat.is_eq(i, j), False{}, ne) : M.Yes(imp(_, B.gives_at(List.get(&2, B.Part, parts, j), Some{d}, item)))
        {==}))

def take_able(same: Bool, +parts: +List<B.Part>, +w: B.Work, +i: Nat, +part: Maybe<&2, B.Part>, +cell: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, +it: M.Item, +tock: Bool, +j: Nat, +item: M.Item,
  +h: M.Yes(able(parts, w, j, item)), +ep: {part == List.get(&2, B.Part, parts, i) : Maybe<&2, B.Part>}, +ec: {cell == List.get(&2, B.Cell, B.cells_of(w), i) : Maybe<&2, B.Cell>},
  +e: {Nat.is_eq(i, j) == same : Bool}) -> M.Yes(able(parts, B.stored(B.take(part, cell, dir, f, it, tock), B.asleep(cell), Some{i}, w), j, item)):
  match same:
    case False{}:
      got_other(B.take(part, cell, dir, f, it, tock), parts, w, i, B.asleep(cell), j, item, h, e)
    case True{}:
      got_able(B.take(part, cell, dir, f, it, tock), parts, w, i, B.asleep(cell), j, item, h,
        (%ep : Rich(B.take(part, cell, dir, f, it, tock), _, item)
        take_rich(part, cell, dir, f, it, tock, item,
          (%Equal.sym(Maybe<&2, B.Part>, part, List.get(&2, B.Part, parts, i), ep) : M.Yes(B.gives_at(_, cell, item))
          %Equal.sym(Maybe<&2, B.Cell>, cell, List.get(&2, B.Cell, B.cells_of(w), i), ec) : M.Yes(B.gives_at(List.get(&2, B.Part, parts, i), _, item))
          %Equal.sym(Nat, i, j, M.nat_sound(i, j, e)) : M.Yes(B.gives_at(List.get(&2, B.Part, parts, _), List.get(&2, B.Cell, B.cells_of(w), _), item))
          h))))

def final_able(me: Maybe<&2, Nat>, +parts: +List<B.Part>, +w: B.Work, +part: Maybe<&2, B.Part>, +cell: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, +it: M.Item, +tock: Bool, +j: Nat, +item: M.Item,
  +h: M.Yes(able(parts, w, j, item)), +ep: {part == B.part_at(parts, me) : Maybe<&2, B.Part>}, +ec: {cell == B.cell_at(B.cells_of(w), me) : Maybe<&2, B.Cell>}) ->
    M.Yes(able(parts, B.stored(B.take(part, cell, dir, f, it, tock), B.asleep(cell), me, w), j, item)):
  match me:
    case None{}:
      %Equal.sym(Maybe<&2, B.Part>, part, None{}, ep) : M.Yes(able(parts, B.stored(B.take(_, cell, dir, f, it, tock), B.asleep(cell), None{}, w), j, item))
      lose_able(parts, w, j, item, h)
    case Some{+i}:
      take_able(Nat.is_eq(i, j), parts, w, i, part, cell, dir, f, it, tock, j, item, h, ep, ec, {==})

def flips_cell(f: B.Sides) -> B.Cell:
  match f:
    case B.Sides{e, n, w, s}:
      B.Flips{e, n, w, s}

def flips_dead(-P: Data, p: Maybe<&2, B.Part>, +f: B.Sides, item: M.Item, h: M.Yes(B.gives_at(p, Some{flips_cell(f)}, item))) -> P:
  match p f:
    case None{} B.Sides{a, b, c, d}:
      no_yes(P, h)
    case Some{B.Track{z0, z1, z2, z3, z4}} B.Sides{a, b, c, d}:
      no_yes(P, h)
    case Some{B.Oven{z0, z1, z2, z3}} B.Sides{a, b, c, d}:
      no_yes(P, h)
    case Some{B.Hub{z0}} B.Sides{a, b, c, d}:
      no_yes(P, h)
    case Some{B.Cross{z0}} B.Sides{a, b, c, d}:
      no_yes(P, h)
    case Some{B.Span{z0, z1, z2, z3, z4}} B.Sides{a, b, c, d}:
      no_yes(P, h)
    case Some{B.Gate{z0, z1, z2}} B.Sides{a, b, c, d}:
      no_yes(P, h)
    case Some{B.Lifter{z0, z1, z2}} B.Sides{a, b, c, d}:
      no_yes(P, h)
    case Some{B.Stack{z0, z1, z2}} B.Sides{a, b, c, d}:
      no_yes(P, h)
    case Some{B.Sink{}} B.Sides{a, b, c, d}:
      no_yes(P, h)
    case Some{B.Fixed{}} B.Sides{a, b, c, d}:
      no_yes(P, h)

def flip_able(+parts: +List<B.Part>, me: Maybe<&2, Nat>, p: B.Pick, +f: B.Sides, +w: B.Work, +j: Nat, +item: M.Item, +h: M.Yes(able(parts, w, j, item)),
  +ec: {Some{flips_cell(f)} == B.cell_at(B.cells_of(w), me) : Maybe<&2, B.Cell>}) -> M.Yes(able(parts, B.flip(me, p, f, w), j, item)):
  match me p:
    case me B.Stay{}:
      h
    case me B.Go{turn, None{}}:
      h
    case None{} B.Go{turn, Some{d}}:
      lose_able(parts, w, j, item, h)
    case Some{+i} B.Go{turn, Some{+d}}:
      put_able(parts, w, i, B.toggle(f, d), False{}, j, item, h, imp_fn(Nat.is_eq(i, j), B.gives_at(List.get(&2, B.Part, parts, j), Some{B.toggle(f, d)}, item), +e =>
        flips_dead(M.Yes(B.gives_at(List.get(&2, B.Part, parts, j), Some{B.toggle(f, d)}, item)), List.get(&2, B.Part, parts, j), f, item,
          (%Equal.sym(Maybe<&2, B.Cell>, Some{flips_cell(f)}, List.get(&2, B.Cell, B.cells_of(w), j),
            (%M.nat_sound(i, j, e) : {Some{flips_cell(f)} == List.get(&2, B.Cell, B.cells_of(w), _) : Maybe<&2, B.Cell>}
            ec)) : M.Yes(B.gives_at(List.get(&2, B.Part, parts, j), _, item))
          h))))

def hand_able(fuel: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Maybe<&2, Nat>, part: Maybe<&2, B.Part>, cell: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, +it: M.Item,
  +w: B.Work, +j: Nat, +item: M.Item, +h: M.Yes(able(parts, w, j, item)), +ep: {part == B.part_at(parts, me) : Maybe<&2, B.Part>},
  +ec: {cell == B.cell_at(B.cells_of(w), me) : Maybe<&2, B.Cell>}) -> M.Yes(able(parts, B.hand(fuel, parts, t, me, part, cell, dir, f, it, w), j, item)):
  match fuel:
    case 0n:
      lose_able(parts, w, j, item, h)
    case 1n++p:
      match part:
        case Some{B.Gate{+kind, +set, +near}}:
          match cell:
            case Some{B.Flips{+e, +n, +w2, +s}}:
              +g = B.onward(me, kind, f)
              +pick = B.plan(kind, B.straight(kind, set, it), dir,
                B.accepts(p, parts, B.cells_of(w), B.pick4(near, dir), B.part_at(parts, B.pick4(near, dir)),
                  B.cell_at(B.cells_of(w), B.pick4(near, dir)), dir, g, it),
                B.accepts(p, parts, B.cells_of(w), B.pick4(near, B.right(dir)), B.part_at(parts, B.pick4(near, B.right(dir))),
                  B.cell_at(B.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), g, it),
                B.accepts(p, parts, B.cells_of(w), B.pick4(near, B.left(dir)), B.part_at(parts, B.pick4(near, B.left(dir))),
                  B.cell_at(B.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), g, it),
                B.Sides{e, n, w2, s})
              +v = B.flip(me, pick, B.Sides{e, n, w2, s}, w)
              hand_able(p, parts, t, B.target(near, pick), B.part_at(parts, B.target(near, pick)),
                B.cell_at(B.cells_of(v), B.target(near, pick)), B.heading(pick, dir), g, it, v, j, item,
                flip_able(parts, me, pick, B.Sides{e, n, w2, s}, w, j, item, h, ec), {==}, {==})
            case None{}:
              lose_able(parts, w, j, item, h)
            case Some{B.Belt{+z0, +z1, +z2}}:
              lose_able(parts, w, j, item, h)
            case Some{B.Smelt{+z0, +z1, +z2, +z3, +z4}}:
              lose_able(parts, w, j, item, h)
            case Some{B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}}:
              lose_able(parts, w, j, item, h)
            case Some{B.Lanes{+z0, +z1, +z2, +z3, +z4}}:
              lose_able(parts, w, j, item, h)
            case Some{B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}}:
              lose_able(parts, w, j, item, h)
            case Some{B.Lift{+z0, +z1, +z2}}:
              lose_able(parts, w, j, item, h)
            case Some{B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}}:
              lose_able(parts, w, j, item, h)
            case Some{B.Still{}}:
              lose_able(parts, w, j, item, h)
        case Some{B.Sink{}}:
          ship_able(it, parts, w, j, item, h)
        case None{}:
          final_able(me, parts, w, None{}, cell, dir, f, it, B.tock_of(t), j, item, h, ep, ec)
        case Some{B.Track{+z0, +z1, +z2, +z3, +z4}}:
          final_able(me, parts, w, Some{B.Track{z0, z1, z2, z3, z4}}, cell, dir, f, it, B.tock_of(t), j, item, h, ep, ec)
        case Some{B.Oven{+z0, +z1, +z2, +z3}}:
          final_able(me, parts, w, Some{B.Oven{z0, z1, z2, z3}}, cell, dir, f, it, B.tock_of(t), j, item, h, ep, ec)
        case Some{B.Hub{+z0}}:
          final_able(me, parts, w, Some{B.Hub{z0}}, cell, dir, f, it, B.tock_of(t), j, item, h, ep, ec)
        case Some{B.Cross{+z0}}:
          final_able(me, parts, w, Some{B.Cross{z0}}, cell, dir, f, it, B.tock_of(t), j, item, h, ep, ec)
        case Some{B.Span{+z0, +z1, +z2, +z3, +z4}}:
          final_able(me, parts, w, Some{B.Span{z0, z1, z2, z3, z4}}, cell, dir, f, it, B.tock_of(t), j, item, h, ep, ec)
        case Some{B.Lifter{+z0, +z1, +z2}}:
          final_able(me, parts, w, Some{B.Lifter{z0, z1, z2}}, cell, dir, f, it, B.tock_of(t), j, item, h, ep, ec)
        case Some{B.Stack{+z0, +z1, +z2}}:
          final_able(me, parts, w, Some{B.Stack{z0, z1, z2}}, cell, dir, f, it, B.tock_of(t), j, item, h, ep, ec)
        case Some{B.Fixed{}}:
          final_able(me, parts, w, Some{B.Fixed{}}, cell, dir, f, it, B.tock_of(t), j, item, h, ep, ec)

def Maybe_able(got: Maybe<&2, B.Work>, +parts: +List<B.Part>, +j: Nat, +item: M.Item) -> Data:
  match got:
    case None{}:
      Unit
    case Some{+v}:
      M.Yes(able(parts, v, j, item))

def sent_able(ok: Bool, +parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +it: M.Item, +w: B.Work, +j: Nat, +item: M.Item,
  +h: M.Yes(able(parts, w, j, item))) -> Maybe_able(B.sent(ok, parts, t, to, dir, f, it, w), parts, j, item):
  match ok:
    case True{}:
      hand_able(3n, parts, t, to, B.part_at(parts, to), B.cell_at(B.cells_of(w), to), dir, f, it, w, j, item, h, {==}, {==})
    case False{}:
      Unit{}

# ---- Unloaders ----

# A neighbour as an unloader at i sees it: it takes only what is marked, and gives only what it has.
def fair1(st: B.Stat, +parts: +List<B.Part>, +ms: +List<Mark>, +cells: +List<B.Cell>, +i: Nat, +set: Maybe<&2, M.Item>, +k: Kinds, +item: M.Item) -> Bool:
  match st:
    case B.Stat{+to, dir, used, load, gives, takes}:
      ((pulls(parts, ms, set, k, to, M.Coal{}) && (pulls(parts, ms, set, k, to, M.Sand{}) &&
        pulls(parts, ms, set, k, to, M.Silicon{}))) && flow(parts, ms, k, Some{to}, dir, B.plain(i))) &&
        imp(gives, B.gives_at(List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), item))

def fair(ss: +List<B.Stat>, +parts: +List<B.Part>, +ms: +List<Mark>, +cells: +List<B.Cell>, +i: Nat, +set: Maybe<&2, M.Item>, +k: Kinds, +item: M.Item) -> Bool:
  match ss:
    case Nil{}:
      True{}
    case Con{s, r}:
      fair1(s, parts, ms, cells, i, set, k, item) && fair(r, parts, ms, cells, i, set, k, item)

def imp_self(a: Bool) -> M.Yes(imp(a, a)):
  match a:
    case True{}:
      {==}
    case False{}:
      {==}

def stats_fair(ps: +List<B.Partner>, +parts: +List<B.Part>, +ms: +List<Mark>, +cells: +List<B.Cell>, +i: Nat, +set: Maybe<&2, M.Item>, +k: Kinds, +item: M.Item,
  +h: M.Yes(partners_ok(ps, parts, ms, i, set, k))) -> M.Yes(fair(B.stats(ps, parts, cells, i, item), parts, ms, cells, i, set, k, item)):
  match ps:
    case Nil{}:
      {==}
    case Con{B.Partner{+to, +dir, +used}, +rest}:
      +a = (pulls(parts, ms, set, k, to, M.Coal{}) && (pulls(parts, ms, set, k, to, M.Sand{}) &&
        pulls(parts, ms, set, k, to, M.Silicon{}))) && flow(parts, ms, k, Some{to}, dir, B.plain(i))
      +g = B.gives_at(List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), item)
      M.joined(a && imp(g, g), fair(B.stats(rest, parts, cells, i, item), parts, ms, cells, i, set, k, item),
        M.joined(a, imp(g, g), M.left(a, partners_ok(rest, parts, ms, i, set, k), h), imp_self(g)),
        stats_fair(rest, parts, ms, cells, i, set, k, item, M.right(a, partners_ok(rest, parts, ms, i, set, k), h)))

def bump_fair(ss: +List<B.Stat>, +parts: +List<B.Part>, +ms: +List<Mark>, +cells: +List<B.Cell>, +i: Nat, +set: Maybe<&2, M.Item>, +k: Kinds, +item: M.Item,
  +h: M.Yes(fair(ss, parts, ms, cells, i, set, k, item))) -> M.Yes(fair(B.bump(ss), parts, ms, cells, i, set, k, item)):
  match ss:
    case Nil{}:
      {==}
    case Con{B.Stat{+to, +dir, +used, +load, +gives, +takes}, +r}:
      +a = fair1(B.Stat{to, dir, used, load, gives, takes}, parts, ms, cells, i, set, k, item)
      +b = fair(r, parts, ms, cells, i, set, k, item)
      M.joined(a, fair(B.bump(r), parts, ms, cells, i, set, k, item), M.left(a, b, h), bump_fair(r, parts, ms, cells, i, set, k, item, M.right(a, b, h)))

def ins_fair(yes: Bool, +x: B.Stat, +e: B.Stat, +r: +List<B.Stat>, +parts: +List<B.Part>, +ms: +List<Mark>, +cells: +List<B.Cell>, +i: Nat, +set: Maybe<&2, M.Item>, +k: Kinds, +item: M.Item,
  +hx: M.Yes(fair1(x, parts, ms, cells, i, set, k, item)), +h: M.Yes(fair(Con{e, r}, parts, ms, cells, i, set, k, item)),
  +g: M.Yes(fair(B.insert(x, r), parts, ms, cells, i, set, k, item))) ->
    M.Yes(fair(B.ins(yes, x, e, r, u => B.insert(x, r)), parts, ms, cells, i, set, k, item)):
  match yes:
    case True{}:
      M.joined(fair1(x, parts, ms, cells, i, set, k, item), fair(Con{e, r}, parts, ms, cells, i, set, k, item), hx, h)
    case False{}:
      M.joined(fair1(e, parts, ms, cells, i, set, k, item), fair(B.insert(x, r), parts, ms, cells, i, set, k, item),
        M.left(fair1(e, parts, ms, cells, i, set, k, item), fair(r, parts, ms, cells, i, set, k, item), h), g)

def insert_fair(ss: +List<B.Stat>, +x: B.Stat, +parts: +List<B.Part>, +ms: +List<Mark>, +cells: +List<B.Cell>, +i: Nat, +set: Maybe<&2, M.Item>, +k: Kinds, +item: M.Item,
  +hx: M.Yes(fair1(x, parts, ms, cells, i, set, k, item)), +h: M.Yes(fair(ss, parts, ms, cells, i, set, k, item))) ->
    M.Yes(fair(B.insert(x, ss), parts, ms, cells, i, set, k, item)):
  match ss:
    case Nil{}:
      M.joined(fair1(x, parts, ms, cells, i, set, k, item), True{}, hx, {==})
    case Con{+e, +r}:
      ins_fair(B.before(x, e), x, e, r, parts, ms, cells, i, set, k, item, hx, h,
        insert_fair(r, x, parts, ms, cells, i, set, k, item, hx, M.right(fair1(e, parts, ms, cells, i, set, k, item), fair(r, parts, ms, cells, i, set, k, item), h)))

def sort_fair(ss: +List<B.Stat>, +acc: +List<B.Stat>, +parts: +List<B.Part>, +ms: +List<Mark>, +cells: +List<B.Cell>, +i: Nat, +set: Maybe<&2, M.Item>, +k: Kinds, +item: M.Item,
  +h: M.Yes(fair(ss, parts, ms, cells, i, set, k, item)), +g: M.Yes(fair(acc, parts, ms, cells, i, set, k, item))) ->
    M.Yes(fair(B.sort(ss, acc), parts, ms, cells, i, set, k, item)):
  match ss:
    case Nil{}:
      g
    case Con{+s, +r}:
      +a = fair1(s, parts, ms, cells, i, set, k, item)
      +b = fair(r, parts, ms, cells, i, set, k, item)
      sort_fair(r, B.insert(s, acc), parts, ms, cells, i, set, k, item, M.right(a, b, h),
        insert_fair(acc, s, parts, ms, cells, i, set, k, item, M.left(a, b, h), g))

def ranks_fine(ps: +List<B.Partner>, +all: +List<B.Partner>, +parts: +List<B.Part>, +ms: +List<Mark>, +i: Nat, +set: Maybe<&2, M.Item>, +k: Kinds,
  +h: M.Yes(partners_ok(ps, parts, ms, i, set, k))) -> M.Yes(partners_ok(B.ranks.go(ps, all), parts, ms, i, set, k)):
  match ps:
    case Nil{}:
      {==}
    case Con{B.Partner{+to, +dir, +used}, +rest}:
      +a = (pulls(parts, ms, set, k, to, M.Coal{}) && (pulls(parts, ms, set, k, to, M.Sand{}) &&
        pulls(parts, ms, set, k, to, M.Silicon{}))) && flow(parts, ms, k, Some{to}, dir, B.plain(i))
      M.joined(a, partners_ok(B.ranks.go(rest, all), parts, ms, i, set, k), M.left(a, partners_ok(rest, parts, ms, i, set, k), h),
        ranks_fine(rest, all, parts, ms, i, set, k, M.right(a, partners_ok(rest, parts, ms, i, set, k), h)))

def kept_fine(ss: +List<B.Stat>, +x: Maybe<&2, Nat>, +y: Maybe<&2, Nat>, +parts: +List<B.Part>, +ms: +List<Mark>, +cells: +List<B.Cell>, +i: Nat, +set: Maybe<&2, M.Item>, +k: Kinds, +item: M.Item,
  +h: M.Yes(fair(ss, parts, ms, cells, i, set, k, item))) -> M.Yes(partners_ok(B.kept(ss, x, y), parts, ms, i, set, k)):
  match ss:
    case Nil{}:
      {==}
    case Con{B.Stat{+to, +dir, +used, +load, +gives, +takes}, +r}:
      +a = (pulls(parts, ms, set, k, to, M.Coal{}) && (pulls(parts, ms, set, k, to, M.Sand{}) &&
        pulls(parts, ms, set, k, to, M.Silicon{}))) && flow(parts, ms, k, Some{to}, dir, B.plain(i))
      +g = imp(gives, B.gives_at(List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), item))
      +b = fair(r, parts, ms, cells, i, set, k, item)
      M.joined(a, partners_ok(B.kept(r, x, y), parts, ms, i, set, k), M.left(a, g, M.left(a && g, b, h)),
        kept_fine(r, x, y, parts, ms, cells, i, set, k, item, M.right(a && g, b, h)))

def new_list(+ss: +List<B.Stat>, +x: Maybe<&2, Nat>, +y: Maybe<&2, Nat>, +parts: +List<B.Part>, +ms: +List<Mark>, +cells: +List<B.Cell>, +i: Nat, +set: Maybe<&2, M.Item>, +k: Kinds, +item: M.Item,
  +h: M.Yes(fair(ss, parts, ms, cells, i, set, k, item))) -> M.Yes(partners_ok(B.ranks(B.kept(ss, x, y)), parts, ms, i, set, k)):
  ranks_fine(B.kept(ss, x, y), B.kept(ss, x, y), parts, ms, i, set, k, kept_fine(ss, x, y, parts, ms, cells, i, set, k, item, h))

# The chosen taker and giver.
def Fair_some(got: Maybe<&2, B.Stat>, +giver: Bool, +parts: +List<B.Part>, +ms: +List<Mark>, +cells: +List<B.Cell>, +i: Nat, +set: Maybe<&2, M.Item>, +k: Kinds, +item: M.Item) -> Data:
  match got:
    case None{}:
      Unit
    case Some{+s}:
      M.Both(M.Yes(fair1(s, parts, ms, cells, i, set, k, item)), M.Yes(imp(giver, B.gives_of(s))))

def first_if_ok(yes: Bool, +s: B.Stat, -rest: Unit -> Maybe<&2, B.Stat>, +parts: +List<B.Part>, +ms: +List<Mark>, +cells: +List<B.Cell>, +i: Nat, +set: Maybe<&2, M.Item>, +k: Kinds, +item: M.Item,
  a: M.Yes(fair1(s, parts, ms, cells, i, set, k, item)), g: Fair_some(rest(Unit{}), False{}, parts, ms, cells, i, set, k, item)) ->
    Fair_some(B.first_if(yes, s, rest), False{}, parts, ms, cells, i, set, k, item):
  match yes:
    case True{}:
      (a, {==})
    case False{}:
      g

def taker_ok(ss: +List<B.Stat>, +parts: +List<B.Part>, +ms: +List<Mark>, +cells: +List<B.Cell>, +i: Nat, +set: Maybe<&2, M.Item>, +k: Kinds, +item: M.Item,
  +h: M.Yes(fair(ss, parts, ms, cells, i, set, k, item))) -> Fair_some(B.first_taker(ss), False{}, parts, ms, cells, i, set, k, item):
  match ss:
    case Nil{}:
      Unit{}
    case Con{+s, +r}:
      +a = fair1(s, parts, ms, cells, i, set, k, item)
      +b = fair(r, parts, ms, cells, i, set, k, item)
      first_if_ok(B.takes_of(s), s, u => B.first_taker(r), parts, ms, cells, i, set, k, item, M.left(a, b, h),
        taker_ok(r, parts, ms, cells, i, set, k, item, M.right(a, b, h)))

def last_if_ok(later: Maybe<&2, B.Stat>, yes: Bool, +s: B.Stat, +parts: +List<B.Part>, +ms: +List<Mark>, +cells: +List<B.Cell>, +i: Nat, +set: Maybe<&2, M.Item>, +k: Kinds, +item: M.Item,
  +e: {yes == B.gives_of(s) : Bool}, a: M.Yes(fair1(s, parts, ms, cells, i, set, k, item)), g: Fair_some(later, True{}, parts, ms, cells, i, set, k, item)) ->
    Fair_some(B.last_if(later, yes, s), True{}, parts, ms, cells, i, set, k, item):
  match later yes:
    case Some{+x} y:
      g
    case None{} True{}:
      (a, Equal.sym(Bool, True{}, B.gives_of(s), e))
    case None{} False{}:
      Unit{}

def giver_ok(ss: +List<B.Stat>, +parts: +List<B.Part>, +ms: +List<Mark>, +cells: +List<B.Cell>, +i: Nat, +set: Maybe<&2, M.Item>, +k: Kinds, +item: M.Item,
  +h: M.Yes(fair(ss, parts, ms, cells, i, set, k, item))) -> Fair_some(B.last_giver(ss), True{}, parts, ms, cells, i, set, k, item):
  match ss:
    case Nil{}:
      Unit{}
    case Con{+s, +r}:
      +a = fair1(s, parts, ms, cells, i, set, k, item)
      +b = fair(r, parts, ms, cells, i, set, k, item)
      last_if_ok(B.last_giver(r), B.gives_of(s), s, parts, ms, cells, i, set, k, item, {==}, M.left(a, b, h),
        giver_ok(r, parts, ms, cells, i, set, k, item, M.right(a, b, h)))

def some_of(n: Nat, h: M.Yes(Bool.not(Nat.is_eq(n, 0n)))) -> M.Yes(some(n)):
  match n:
    case 0n:
      h
    case 1n+z:
      {==}

def has_of(n: Nat, h: M.Yes(Bool.not(Nat.is_eq(n, 0n)))) -> M.Yes(B.has(n)):
  match n:
    case 0n:
      h
    case 1n+z:
      {==}

def counted(b: Bool, +n: Nat, h: M.Yes(Bool.not(Nat.is_eq(B.count_if(b, n), 0n)))) -> M.Both(M.Yes(b), M.Yes(Bool.not(Nat.is_eq(n, 0n)))):
  match b:
    case True{}:
      ({==}, h)
    case False{}:
      no_yes(M.Both(M.Yes(False{}), M.Yes(Bool.not(Nat.is_eq(n, 0n)))), h)

def held_same(last: Maybe<&2, M.Item>, +item: M.Item, h: M.Yes(B.is_item(last, item))) -> {last == Some{item} : Maybe<&2, M.Item>}:
  match last:
    case None{}:
      no_yes({None{} == Some{item} : Maybe<&2, M.Item>}, h)
    case Some{+a}:
      Equal.cong(M.Item, Maybe<&2, M.Item>, x => Some{x}, a, item, M.item_sound(a, item, h))

# What a block can give is marked there.
def smelt_marked(item: M.Item, +k: Kinds, +coal: Nat, +sand: Nat, +made: Nat, +st: M.Yes(store_ok(k, coal, sand, made)),
  +g: M.Yes(Bool.not(Nat.is_eq(B.pick3(item, sand, coal, made), 0n)))) -> M.Yes(allow(k, item)):
  match item:
    case M.Coal{}:
      imp_get(some(coal), allow(k, M.Coal{}), one3(imp(some(coal), allow(k, M.Coal{})), imp(some(sand), allow(k, M.Sand{})), imp(some(made), allow(k, M.Silicon{})), st), some_of(coal, g))
    case M.Sand{}:
      imp_get(some(sand), allow(k, M.Sand{}), two3(imp(some(coal), allow(k, M.Coal{})), imp(some(sand), allow(k, M.Sand{})), imp(some(made), allow(k, M.Silicon{})), st), some_of(sand, g))
    case M.Silicon{}:
      imp_get(some(made), allow(k, M.Silicon{}), three3(imp(some(coal), allow(k, M.Coal{})), imp(some(sand), allow(k, M.Sand{})), imp(some(made), allow(k, M.Silicon{})), st), some_of(made, g))

def tray_marked(+item: M.Item, +k: Kinds, +last: Maybe<&2, M.Item>, +count: Nat, +hl: M.Yes(held_ok(k, last)),
  g: M.Both(M.Yes(B.is_item(last, item)), M.Yes(Bool.not(Nat.is_eq(count, 0n))))) -> M.Yes(allow(k, item)):
  (a, b) = g
  (%held_same(last, item, a) : M.Yes(held_ok(k, _))
  hl)

def gives_marked(p: B.Part, +m: Mark, c: B.Cell, +item: M.Item, +parts: +List<B.Part>, +ms: +List<Mark>, +j: Nat, +h: M.Yes(hold(parts, ms, j, p, m, c)),
  +g: M.Yes(B.gives_at(Some{p}, Some{c}, item))) -> M.Both(M.Yes(source(Some{p})), M.Yes(allow(main_of(m), item))):
  match p c:
    case B.Track{+q0, +q1, +q2, +q3, +q4} B.Belt{+z0, +z1, +z2}:
      no_yes(M.Both(M.Yes(source(Some{B.Track{q0, q1, q2, q3, q4}})), M.Yes(allow(main_of(m), item))), g)
    case B.Track{+q0, +q1, +q2, +q3, +q4} B.Smelt{+z0, +z1, +z2, +z3, +z4}:
      no_yes(M.Both(M.Yes(source(Some{B.Track{q0, q1, q2, q3, q4}})), M.Yes(allow(main_of(m), item))), h)
    case B.Track{+q0, +q1, +q2, +q3, +q4} B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}:
      no_yes(M.Both(M.Yes(source(Some{B.Track{q0, q1, q2, q3, q4}})), M.Yes(allow(main_of(m), item))), g)
    case B.Track{+q0, +q1, +q2, +q3, +q4} B.Lanes{+z0, +z1, +z2, +z3, +z4}:
      no_yes(M.Both(M.Yes(source(Some{B.Track{q0, q1, q2, q3, q4}})), M.Yes(allow(main_of(m), item))), g)
    case B.Track{+q0, +q1, +q2, +q3, +q4} B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}:
      no_yes(M.Both(M.Yes(source(Some{B.Track{q0, q1, q2, q3, q4}})), M.Yes(allow(main_of(m), item))), g)
    case B.Track{+q0, +q1, +q2, +q3, +q4} B.Flips{+z0, +z1, +z2, +z3}:
      no_yes(M.Both(M.Yes(source(Some{B.Track{q0, q1, q2, q3, q4}})), M.Yes(allow(main_of(m), item))), g)
    case B.Track{+q0, +q1, +q2, +q3, +q4} B.Lift{+z0, +z1, +z2}:
      no_yes(M.Both(M.Yes(source(Some{B.Track{q0, q1, q2, q3, q4}})), M.Yes(allow(main_of(m), item))), g)
    case B.Track{+q0, +q1, +q2, +q3, +q4} B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}:
      no_yes(M.Both(M.Yes(source(Some{B.Track{q0, q1, q2, q3, q4}})), M.Yes(allow(main_of(m), item))), g)
    case B.Track{+q0, +q1, +q2, +q3, +q4} B.Still{}:
      no_yes(M.Both(M.Yes(source(Some{B.Track{q0, q1, q2, q3, q4}})), M.Yes(allow(main_of(m), item))), g)
    case B.Oven{+q0, +q1, +q2, +q3} B.Belt{+z0, +z1, +z2}:
      no_yes(M.Both(M.Yes(source(Some{B.Oven{q0, q1, q2, q3}})), M.Yes(allow(main_of(m), item))), g)
    case B.Oven{+q0, +q1, +q2, +q3} B.Smelt{+z0, +z1, +z2, +z3, +z4}:
      ({==}, smelt_marked(item, main_of(m), z0, z1, z2, M.left(store_ok(main_of(m), z0, z1, z2), imp(timed(B.Oven{q0, q1, q2, q3}), seated(40n, z3)), h), g))
    case B.Oven{+q0, +q1, +q2, +q3} B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}:
      no_yes(M.Both(M.Yes(source(Some{B.Oven{q0, q1, q2, q3}})), M.Yes(allow(main_of(m), item))), g)
    case B.Oven{+q0, +q1, +q2, +q3} B.Lanes{+z0, +z1, +z2, +z3, +z4}:
      no_yes(M.Both(M.Yes(source(Some{B.Oven{q0, q1, q2, q3}})), M.Yes(allow(main_of(m), item))), g)
    case B.Oven{+q0, +q1, +q2, +q3} B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}:
      no_yes(M.Both(M.Yes(source(Some{B.Oven{q0, q1, q2, q3}})), M.Yes(allow(main_of(m), item))), g)
    case B.Oven{+q0, +q1, +q2, +q3} B.Flips{+z0, +z1, +z2, +z3}:
      no_yes(M.Both(M.Yes(source(Some{B.Oven{q0, q1, q2, q3}})), M.Yes(allow(main_of(m), item))), g)
    case B.Oven{+q0, +q1, +q2, +q3} B.Lift{+z0, +z1, +z2}:
      no_yes(M.Both(M.Yes(source(Some{B.Oven{q0, q1, q2, q3}})), M.Yes(allow(main_of(m), item))), g)
    case B.Oven{+q0, +q1, +q2, +q3} B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}:
      no_yes(M.Both(M.Yes(source(Some{B.Oven{q0, q1, q2, q3}})), M.Yes(allow(main_of(m), item))), g)
    case B.Oven{+q0, +q1, +q2, +q3} B.Still{}:
      no_yes(M.Both(M.Yes(source(Some{B.Oven{q0, q1, q2, q3}})), M.Yes(allow(main_of(m), item))), g)
    case B.Hub{+q0} B.Belt{+z0, +z1, +z2}:
      no_yes(M.Both(M.Yes(source(Some{B.Hub{q0}})), M.Yes(allow(main_of(m), item))), g)
    case B.Hub{+q0} B.Smelt{+z0, +z1, +z2, +z3, +z4}:
      no_yes(M.Both(M.Yes(source(Some{B.Hub{q0}})), M.Yes(allow(main_of(m), item))), h)
    case B.Hub{+q0} B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}:
      no_yes(M.Both(M.Yes(source(Some{B.Hub{q0}})), M.Yes(allow(main_of(m), item))), g)
    case B.Hub{+q0} B.Lanes{+z0, +z1, +z2, +z3, +z4}:
      no_yes(M.Both(M.Yes(source(Some{B.Hub{q0}})), M.Yes(allow(main_of(m), item))), g)
    case B.Hub{+q0} B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}:
      no_yes(M.Both(M.Yes(source(Some{B.Hub{q0}})), M.Yes(allow(main_of(m), item))), g)
    case B.Hub{+q0} B.Flips{+z0, +z1, +z2, +z3}:
      no_yes(M.Both(M.Yes(source(Some{B.Hub{q0}})), M.Yes(allow(main_of(m), item))), g)
    case B.Hub{+q0} B.Lift{+z0, +z1, +z2}:
      no_yes(M.Both(M.Yes(source(Some{B.Hub{q0}})), M.Yes(allow(main_of(m), item))), g)
    case B.Hub{+q0} B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}:
      no_yes(M.Both(M.Yes(source(Some{B.Hub{q0}})), M.Yes(allow(main_of(m), item))), g)
    case B.Hub{+q0} B.Still{}:
      no_yes(M.Both(M.Yes(source(Some{B.Hub{q0}})), M.Yes(allow(main_of(m), item))), g)
    case B.Cross{+q0} B.Belt{+z0, +z1, +z2}:
      no_yes(M.Both(M.Yes(source(Some{B.Cross{q0}})), M.Yes(allow(main_of(m), item))), g)
    case B.Cross{+q0} B.Smelt{+z0, +z1, +z2, +z3, +z4}:
      no_yes(M.Both(M.Yes(source(Some{B.Cross{q0}})), M.Yes(allow(main_of(m), item))), h)
    case B.Cross{+q0} B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}:
      no_yes(M.Both(M.Yes(source(Some{B.Cross{q0}})), M.Yes(allow(main_of(m), item))), g)
    case B.Cross{+q0} B.Lanes{+z0, +z1, +z2, +z3, +z4}:
      no_yes(M.Both(M.Yes(source(Some{B.Cross{q0}})), M.Yes(allow(main_of(m), item))), g)
    case B.Cross{+q0} B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}:
      no_yes(M.Both(M.Yes(source(Some{B.Cross{q0}})), M.Yes(allow(main_of(m), item))), g)
    case B.Cross{+q0} B.Flips{+z0, +z1, +z2, +z3}:
      no_yes(M.Both(M.Yes(source(Some{B.Cross{q0}})), M.Yes(allow(main_of(m), item))), g)
    case B.Cross{+q0} B.Lift{+z0, +z1, +z2}:
      no_yes(M.Both(M.Yes(source(Some{B.Cross{q0}})), M.Yes(allow(main_of(m), item))), g)
    case B.Cross{+q0} B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}:
      no_yes(M.Both(M.Yes(source(Some{B.Cross{q0}})), M.Yes(allow(main_of(m), item))), g)
    case B.Cross{+q0} B.Still{}:
      no_yes(M.Both(M.Yes(source(Some{B.Cross{q0}})), M.Yes(allow(main_of(m), item))), g)
    case B.Span{+q0, +q1, +q2, +q3, +q4} B.Belt{+z0, +z1, +z2}:
      no_yes(M.Both(M.Yes(source(Some{B.Span{q0, q1, q2, q3, q4}})), M.Yes(allow(main_of(m), item))), g)
    case B.Span{+q0, +q1, +q2, +q3, +q4} B.Smelt{+z0, +z1, +z2, +z3, +z4}:
      no_yes(M.Both(M.Yes(source(Some{B.Span{q0, q1, q2, q3, q4}})), M.Yes(allow(main_of(m), item))), h)
    case B.Span{+q0, +q1, +q2, +q3, +q4} B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}:
      no_yes(M.Both(M.Yes(source(Some{B.Span{q0, q1, q2, q3, q4}})), M.Yes(allow(main_of(m), item))), g)
    case B.Span{+q0, +q1, +q2, +q3, +q4} B.Lanes{+z0, +z1, +z2, +z3, +z4}:
      no_yes(M.Both(M.Yes(source(Some{B.Span{q0, q1, q2, q3, q4}})), M.Yes(allow(main_of(m), item))), g)
    case B.Span{+q0, +q1, +q2, +q3, +q4} B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}:
      no_yes(M.Both(M.Yes(source(Some{B.Span{q0, q1, q2, q3, q4}})), M.Yes(allow(main_of(m), item))), g)
    case B.Span{+q0, +q1, +q2, +q3, +q4} B.Flips{+z0, +z1, +z2, +z3}:
      no_yes(M.Both(M.Yes(source(Some{B.Span{q0, q1, q2, q3, q4}})), M.Yes(allow(main_of(m), item))), g)
    case B.Span{+q0, +q1, +q2, +q3, +q4} B.Lift{+z0, +z1, +z2}:
      no_yes(M.Both(M.Yes(source(Some{B.Span{q0, q1, q2, q3, q4}})), M.Yes(allow(main_of(m), item))), g)
    case B.Span{+q0, +q1, +q2, +q3, +q4} B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}:
      no_yes(M.Both(M.Yes(source(Some{B.Span{q0, q1, q2, q3, q4}})), M.Yes(allow(main_of(m), item))), g)
    case B.Span{+q0, +q1, +q2, +q3, +q4} B.Still{}:
      no_yes(M.Both(M.Yes(source(Some{B.Span{q0, q1, q2, q3, q4}})), M.Yes(allow(main_of(m), item))), g)
    case B.Gate{+q0, +q1, +q2} B.Belt{+z0, +z1, +z2}:
      no_yes(M.Both(M.Yes(source(Some{B.Gate{q0, q1, q2}})), M.Yes(allow(main_of(m), item))), g)
    case B.Gate{+q0, +q1, +q2} B.Smelt{+z0, +z1, +z2, +z3, +z4}:
      no_yes(M.Both(M.Yes(source(Some{B.Gate{q0, q1, q2}})), M.Yes(allow(main_of(m), item))), h)
    case B.Gate{+q0, +q1, +q2} B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}:
      no_yes(M.Both(M.Yes(source(Some{B.Gate{q0, q1, q2}})), M.Yes(allow(main_of(m), item))), g)
    case B.Gate{+q0, +q1, +q2} B.Lanes{+z0, +z1, +z2, +z3, +z4}:
      no_yes(M.Both(M.Yes(source(Some{B.Gate{q0, q1, q2}})), M.Yes(allow(main_of(m), item))), g)
    case B.Gate{+q0, +q1, +q2} B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}:
      no_yes(M.Both(M.Yes(source(Some{B.Gate{q0, q1, q2}})), M.Yes(allow(main_of(m), item))), g)
    case B.Gate{+q0, +q1, +q2} B.Flips{+z0, +z1, +z2, +z3}:
      no_yes(M.Both(M.Yes(source(Some{B.Gate{q0, q1, q2}})), M.Yes(allow(main_of(m), item))), g)
    case B.Gate{+q0, +q1, +q2} B.Lift{+z0, +z1, +z2}:
      no_yes(M.Both(M.Yes(source(Some{B.Gate{q0, q1, q2}})), M.Yes(allow(main_of(m), item))), g)
    case B.Gate{+q0, +q1, +q2} B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}:
      no_yes(M.Both(M.Yes(source(Some{B.Gate{q0, q1, q2}})), M.Yes(allow(main_of(m), item))), g)
    case B.Gate{+q0, +q1, +q2} B.Still{}:
      no_yes(M.Both(M.Yes(source(Some{B.Gate{q0, q1, q2}})), M.Yes(allow(main_of(m), item))), g)
    case B.Lifter{+q0, +q1, +q2} B.Belt{+z0, +z1, +z2}:
      no_yes(M.Both(M.Yes(source(Some{B.Lifter{q0, q1, q2}})), M.Yes(allow(main_of(m), item))), g)
    case B.Lifter{+q0, +q1, +q2} B.Smelt{+z0, +z1, +z2, +z3, +z4}:
      no_yes(M.Both(M.Yes(source(Some{B.Lifter{q0, q1, q2}})), M.Yes(allow(main_of(m), item))), h)
    case B.Lifter{+q0, +q1, +q2} B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}:
      no_yes(M.Both(M.Yes(source(Some{B.Lifter{q0, q1, q2}})), M.Yes(allow(main_of(m), item))), g)
    case B.Lifter{+q0, +q1, +q2} B.Lanes{+z0, +z1, +z2, +z3, +z4}:
      no_yes(M.Both(M.Yes(source(Some{B.Lifter{q0, q1, q2}})), M.Yes(allow(main_of(m), item))), g)
    case B.Lifter{+q0, +q1, +q2} B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}:
      no_yes(M.Both(M.Yes(source(Some{B.Lifter{q0, q1, q2}})), M.Yes(allow(main_of(m), item))), g)
    case B.Lifter{+q0, +q1, +q2} B.Flips{+z0, +z1, +z2, +z3}:
      no_yes(M.Both(M.Yes(source(Some{B.Lifter{q0, q1, q2}})), M.Yes(allow(main_of(m), item))), g)
    case B.Lifter{+q0, +q1, +q2} B.Lift{+z0, +z1, +z2}:
      no_yes(M.Both(M.Yes(source(Some{B.Lifter{q0, q1, q2}})), M.Yes(allow(main_of(m), item))), g)
    case B.Lifter{+q0, +q1, +q2} B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}:
      no_yes(M.Both(M.Yes(source(Some{B.Lifter{q0, q1, q2}})), M.Yes(allow(main_of(m), item))), g)
    case B.Lifter{+q0, +q1, +q2} B.Still{}:
      no_yes(M.Both(M.Yes(source(Some{B.Lifter{q0, q1, q2}})), M.Yes(allow(main_of(m), item))), g)
    case B.Stack{+q0, +q1, +q2} B.Belt{+z0, +z1, +z2}:
      no_yes(M.Both(M.Yes(source(Some{B.Stack{q0, q1, q2}})), M.Yes(allow(main_of(m), item))), g)
    case B.Stack{+q0, +q1, +q2} B.Smelt{+z0, +z1, +z2, +z3, +z4}:
      no_yes(M.Both(M.Yes(source(Some{B.Stack{q0, q1, q2}})), M.Yes(allow(main_of(m), item))), g)
    case B.Stack{+q0, +q1, +q2} B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}:
      no_yes(M.Both(M.Yes(source(Some{B.Stack{q0, q1, q2}})), M.Yes(allow(main_of(m), item))), g)
    case B.Stack{+q0, +q1, +q2} B.Lanes{+z0, +z1, +z2, +z3, +z4}:
      no_yes(M.Both(M.Yes(source(Some{B.Stack{q0, q1, q2}})), M.Yes(allow(main_of(m), item))), g)
    case B.Stack{+q0, +q1, +q2} B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}:
      no_yes(M.Both(M.Yes(source(Some{B.Stack{q0, q1, q2}})), M.Yes(allow(main_of(m), item))), g)
    case B.Stack{+q0, +q1, +q2} B.Flips{+z0, +z1, +z2, +z3}:
      no_yes(M.Both(M.Yes(source(Some{B.Stack{q0, q1, q2}})), M.Yes(allow(main_of(m), item))), g)
    case B.Stack{+q0, +q1, +q2} B.Lift{+z0, +z1, +z2}:
      no_yes(M.Both(M.Yes(source(Some{B.Stack{q0, q1, q2}})), M.Yes(allow(main_of(m), item))), g)
    case B.Stack{+q0, +q1, +q2} B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}:
      (M.left(Bool.not(B.loads(q0)), Bool.not(Nat.is_eq(B.tray_count(z0, z1, item), 0n)), g), tray_marked(item, main_of(m), z0, z1, M.left(held_ok(main_of(m), z0), z2 || Nat.is_eq(z1, 0n), h), counted(B.is_item(z0, item), z1, M.right(Bool.not(B.loads(q0)), Bool.not(Nat.is_eq(B.tray_count(z0, z1, item), 0n)), g))))
    case B.Stack{+q0, +q1, +q2} B.Still{}:
      no_yes(M.Both(M.Yes(source(Some{B.Stack{q0, q1, q2}})), M.Yes(allow(main_of(m), item))), g)
    case B.Sink{} B.Belt{+z0, +z1, +z2}:
      no_yes(M.Both(M.Yes(source(Some{B.Sink{}})), M.Yes(allow(main_of(m), item))), g)
    case B.Sink{} B.Smelt{+z0, +z1, +z2, +z3, +z4}:
      no_yes(M.Both(M.Yes(source(Some{B.Sink{}})), M.Yes(allow(main_of(m), item))), h)
    case B.Sink{} B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}:
      no_yes(M.Both(M.Yes(source(Some{B.Sink{}})), M.Yes(allow(main_of(m), item))), g)
    case B.Sink{} B.Lanes{+z0, +z1, +z2, +z3, +z4}:
      no_yes(M.Both(M.Yes(source(Some{B.Sink{}})), M.Yes(allow(main_of(m), item))), g)
    case B.Sink{} B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}:
      no_yes(M.Both(M.Yes(source(Some{B.Sink{}})), M.Yes(allow(main_of(m), item))), g)
    case B.Sink{} B.Flips{+z0, +z1, +z2, +z3}:
      no_yes(M.Both(M.Yes(source(Some{B.Sink{}})), M.Yes(allow(main_of(m), item))), g)
    case B.Sink{} B.Lift{+z0, +z1, +z2}:
      no_yes(M.Both(M.Yes(source(Some{B.Sink{}})), M.Yes(allow(main_of(m), item))), g)
    case B.Sink{} B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}:
      no_yes(M.Both(M.Yes(source(Some{B.Sink{}})), M.Yes(allow(main_of(m), item))), g)
    case B.Sink{} B.Still{}:
      no_yes(M.Both(M.Yes(source(Some{B.Sink{}})), M.Yes(allow(main_of(m), item))), g)
    case B.Fixed{} B.Belt{+z0, +z1, +z2}:
      no_yes(M.Both(M.Yes(source(Some{B.Fixed{}})), M.Yes(allow(main_of(m), item))), g)
    case B.Fixed{} B.Smelt{+z0, +z1, +z2, +z3, +z4}:
      no_yes(M.Both(M.Yes(source(Some{B.Fixed{}})), M.Yes(allow(main_of(m), item))), h)
    case B.Fixed{} B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}:
      no_yes(M.Both(M.Yes(source(Some{B.Fixed{}})), M.Yes(allow(main_of(m), item))), g)
    case B.Fixed{} B.Lanes{+z0, +z1, +z2, +z3, +z4}:
      no_yes(M.Both(M.Yes(source(Some{B.Fixed{}})), M.Yes(allow(main_of(m), item))), g)
    case B.Fixed{} B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}:
      no_yes(M.Both(M.Yes(source(Some{B.Fixed{}})), M.Yes(allow(main_of(m), item))), g)
    case B.Fixed{} B.Flips{+z0, +z1, +z2, +z3}:
      no_yes(M.Both(M.Yes(source(Some{B.Fixed{}})), M.Yes(allow(main_of(m), item))), g)
    case B.Fixed{} B.Lift{+z0, +z1, +z2}:
      no_yes(M.Both(M.Yes(source(Some{B.Fixed{}})), M.Yes(allow(main_of(m), item))), g)
    case B.Fixed{} B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}:
      no_yes(M.Both(M.Yes(source(Some{B.Fixed{}})), M.Yes(allow(main_of(m), item))), g)
    case B.Fixed{} B.Still{}:
      no_yes(M.Both(M.Yes(source(Some{B.Fixed{}})), M.Yes(allow(main_of(m), item))), g)

# One item less: what is left is marked and weighs less by the item's worth.
def Shed(+parts: +List<B.Part>, +ms: +List<Mark>, +j: Nat, +p: B.Part, +m: Mark, +b: Nat, +y: Nat, got: Maybe<&2, B.Cell>) -> Data:
  match got:
    case None{}:
      M.Yes(False{})
    case Some{+d}:
      M.Both(M.Yes(hold(parts, ms, j, p, m, d)), T.Le(Nat.add(mass(p, m, d), Nat.mul(40n, y)), b))

def smelt_shed(item: M.Item, +parts: +List<B.Part>, +ms: +List<Mark>, +j: Nat, +p: B.Part, +m: Mark, +coal: Nat, +sand: Nat, +made: Nat, +progress: U32, +turn: Nat,
  +h: M.Yes(hold(parts, ms, j, p, m, B.Smelt{coal, sand, made, progress, turn})), +g: M.Yes(Bool.not(Nat.is_eq(B.pick3(item, sand, coal, made), 0n)))) ->
    Shed(parts, ms, j, p, m, smelt_mass(p, m, made, progress), worth(main_of(m), item), B.less_one(Some{B.Smelt{coal, sand, made, progress, turn}}, item)):
  match item:
    case M.Coal{}:
      +k = main_of(m)
      +so = store_ok(k, coal, sand, made)
      +cl = imp(timed(p), seated(40n, progress))
      +st = two3(is_oven(p), so, cl, h)
      (and3(is_oven(p), store_ok(k, Nat.sub(coal, 1n), sand, made), cl, one3(is_oven(p), so, cl, h), three_of(imp(some(Nat.sub(coal, 1n)), allow(k, M.Coal{})), imp(some(sand), allow(k, M.Sand{})), imp(some(made), allow(k, M.Silicon{})),
        less_some(coal, allow(k, M.Coal{}), one3(imp(some(coal), allow(k, M.Coal{})), imp(some(sand), allow(k, M.Sand{})), imp(some(made), allow(k, M.Silicon{})), st)), two3(imp(some(coal), allow(k, M.Coal{})), imp(some(sand), allow(k, M.Sand{})), imp(some(made), allow(k, M.Silicon{})), st), three3(imp(some(coal), allow(k, M.Coal{})), imp(some(sand), allow(k, M.Sand{})), imp(some(made), allow(k, M.Silicon{})), st)), three3(is_oven(p), so, cl, h)),
        A.le_of_eq(Nat.add(smelt_mass(p, m, made, progress), 0n), smelt_mass(p, m, made, progress), A.add_zero(smelt_mass(p, m, made, progress))))
    case M.Sand{}:
      +k = main_of(m)
      +so = store_ok(k, coal, sand, made)
      +cl = imp(timed(p), seated(40n, progress))
      +st = two3(is_oven(p), so, cl, h)
      (and3(is_oven(p), store_ok(k, coal, Nat.sub(sand, 1n), made), cl, one3(is_oven(p), so, cl, h), three_of(imp(some(coal), allow(k, M.Coal{})), imp(some(Nat.sub(sand, 1n)), allow(k, M.Sand{})), imp(some(made), allow(k, M.Silicon{})),
        one3(imp(some(coal), allow(k, M.Coal{})), imp(some(sand), allow(k, M.Sand{})), imp(some(made), allow(k, M.Silicon{})), st), less_some(sand, allow(k, M.Sand{}), two3(imp(some(coal), allow(k, M.Coal{})), imp(some(sand), allow(k, M.Sand{})), imp(some(made), allow(k, M.Silicon{})), st)), three3(imp(some(coal), allow(k, M.Coal{})), imp(some(sand), allow(k, M.Sand{})), imp(some(made), allow(k, M.Silicon{})), st)), three3(is_oven(p), so, cl, h)),
        A.le_of_eq(Nat.add(smelt_mass(p, m, made, progress), 0n), smelt_mass(p, m, made, progress), A.add_zero(smelt_mass(p, m, made, progress))))
    case M.Silicon{}:
      +k = main_of(m)
      +so = store_ok(k, coal, sand, made)
      +cl = imp(timed(p), seated(40n, progress))
      +st = two3(is_oven(p), so, cl, h)
      (and3(is_oven(p), store_ok(k, coal, sand, Nat.sub(made, 1n)), cl, one3(is_oven(p), so, cl, h), three_of(imp(some(coal), allow(k, M.Coal{})), imp(some(sand), allow(k, M.Sand{})), imp(some(Nat.sub(made, 1n)), allow(k, M.Silicon{})),
        one3(imp(some(coal), allow(k, M.Coal{})), imp(some(sand), allow(k, M.Sand{})), imp(some(made), allow(k, M.Silicon{})), st), two3(imp(some(coal), allow(k, M.Coal{})), imp(some(sand), allow(k, M.Sand{})), imp(some(made), allow(k, M.Silicon{})), st), less_some(made, allow(k, M.Silicon{}), three3(imp(some(coal), allow(k, M.Coal{})), imp(some(sand), allow(k, M.Sand{})), imp(some(made), allow(k, M.Silicon{})), st))), three3(is_oven(p), so, cl, h)),
        T.lin(T.Claim{T.Plus{T.Plus{T.Times{40n, T.V{0n}}, T.V{1n}}, T.Times{40n, T.V{2n}}}, T.Plus{T.Times{40n, T.V{3n}}, T.V{1n}}},
          forty(T.Claim{T.Plus{T.V{2n}, T.V{0n}}, T.V{3n}}),
          [Nat.mul(Nat.sub(made, 1n), worth(k, M.Silicon{})), when(useful(p, m) && timed(p), U32.to_nat(progress)), worth(k, M.Silicon{}), Nat.mul(made, worth(k, M.Silicon{}))],
          forty_facts(T.Claim{T.Plus{T.V{2n}, T.V{0n}}, T.V{3n}},
            [Nat.mul(Nat.sub(made, 1n), worth(k, M.Silicon{})), when(useful(p, m) && timed(p), U32.to_nat(progress)), worth(k, M.Silicon{}), Nat.mul(made, worth(k, M.Silicon{}))],
            less_worth(made, worth(k, M.Silicon{}), has_of(made, g))), {==}))

def last_full(n: Nat) -> M.Yes(Nat.is_lt(1n, n) || Nat.is_eq(Nat.sub(n, 1n), 0n)):
  match n:
    case 0n:
      {==}
    case 1n:
      {==}
    case 2n+z:
      {==}

def tray_shed(+item: M.Item, +parts: +List<B.Part>, +ms: +List<Mark>, +j: Nat, +p: B.Part, +m: Mark, +last: Maybe<&2, M.Item>, +count: Nat, +full: Bool, +cool: Nat, +warm: Nat, +turn: Nat,
  +hl: M.Yes(held_ok(main_of(m), last)), g: M.Both(M.Yes(B.is_item(last, item)), M.Yes(Bool.not(Nat.is_eq(count, 0n))))) ->
    Shed(parts, ms, j, p, m, mass(p, m, B.Tray{last, count, full, cool, warm, turn}), worth(main_of(m), item), B.less_one(Some{B.Tray{last, count, full, cool, warm, turn}}, item)):
  (+a, b) = g
  +d = {B.Tray{last, Nat.sub(count, 1n), Nat.is_lt(1n, count), cool, warm, turn} : B.Cell}
  +c = {B.Tray{last, count, full, cool, warm, turn} : B.Cell}
  +y = held_worth(main_of(m), last)
  (M.joined(held_ok(main_of(m), last), Nat.is_lt(1n, count) || Nat.is_eq(Nat.sub(count, 1n), 0n), hl, last_full(count)),
    (%Equal.sym(Nat, mass(p, m, c), Nat.mul(40n, Nat.mul(count, y)), flat_mass(p, m, c, {==})) : T.Le(Nat.add(mass(p, m, d), Nat.mul(40n, worth(main_of(m), item))), _)
    %Equal.sym(Nat, mass(p, m, d), Nat.mul(40n, Nat.mul(Nat.sub(count, 1n), y)), flat_mass(p, m, d, {==})) : T.Le(Nat.add(_, Nat.mul(40n, worth(main_of(m), item))), Nat.mul(40n, Nat.mul(count, y)))
    %held_same(last, item, a) : T.Le(Nat.add(Nat.mul(40n, Nat.mul(Nat.sub(count, 1n), y)), Nat.mul(40n, held_worth(main_of(m), _))), Nat.mul(40n, Nat.mul(count, y)))
    T.lin(T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.Times{40n, T.V{1n}}}, T.Times{40n, T.V{2n}}}, forty(T.Claim{T.Plus{T.V{1n}, T.V{0n}}, T.V{2n}}),
      [Nat.mul(Nat.sub(count, 1n), y), y, Nat.mul(count, y)], forty_facts(T.Claim{T.Plus{T.V{1n}, T.V{0n}}, T.V{2n}}, [Nat.mul(Nat.sub(count, 1n), y), y, Nat.mul(count, y)],
        less_worth(count, y, has_of(count, b))), {==})))

def shed_ok(p: B.Part, +m: Mark, c: B.Cell, +item: M.Item, +parts: +List<B.Part>, +ms: +List<Mark>, +j: Nat, +h: M.Yes(hold(parts, ms, j, p, m, c)),
  +g: M.Yes(B.gives_at(Some{p}, Some{c}, item))) -> Shed(parts, ms, j, p, m, mass(p, m, c), worth(main_of(m), item), B.less_one(Some{c}, item)):
  match p c:
    case B.Track{+q0, +q1, +q2, +q3, +q4} B.Belt{+z0, +z1, +z2}:
      no_yes(Shed(parts, ms, j, B.Track{q0, q1, q2, q3, q4}, m, mass(B.Track{q0, q1, q2, q3, q4}, m, B.Belt{z0, z1, z2}), worth(main_of(m), item), B.less_one(Some{B.Belt{z0, z1, z2}}, item)), g)
    case B.Track{+q0, +q1, +q2, +q3, +q4} B.Smelt{+z0, +z1, +z2, +z3, +z4}:
      no_yes(Shed(parts, ms, j, B.Track{q0, q1, q2, q3, q4}, m, mass(B.Track{q0, q1, q2, q3, q4}, m, B.Smelt{z0, z1, z2, z3, z4}), worth(main_of(m), item), B.less_one(Some{B.Smelt{z0, z1, z2, z3, z4}}, item)), h)
    case B.Track{+q0, +q1, +q2, +q3, +q4} B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}:
      no_yes(Shed(parts, ms, j, B.Track{q0, q1, q2, q3, q4}, m, mass(B.Track{q0, q1, q2, q3, q4}, m, B.Held{z0, z1, z2, z3, z4, z5, z6}), worth(main_of(m), item), B.less_one(Some{B.Held{z0, z1, z2, z3, z4, z5, z6}}, item)), g)
    case B.Track{+q0, +q1, +q2, +q3, +q4} B.Lanes{+z0, +z1, +z2, +z3, +z4}:
      no_yes(Shed(parts, ms, j, B.Track{q0, q1, q2, q3, q4}, m, mass(B.Track{q0, q1, q2, q3, q4}, m, B.Lanes{z0, z1, z2, z3, z4}), worth(main_of(m), item), B.less_one(Some{B.Lanes{z0, z1, z2, z3, z4}}, item)), g)
    case B.Track{+q0, +q1, +q2, +q3, +q4} B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}:
      no_yes(Shed(parts, ms, j, B.Track{q0, q1, q2, q3, q4}, m, mass(B.Track{q0, q1, q2, q3, q4}, m, B.Stock{z0, z1, z2, z3, z4, z5, z6, z7}), worth(main_of(m), item), B.less_one(Some{B.Stock{z0, z1, z2, z3, z4, z5, z6, z7}}, item)), g)
    case B.Track{+q0, +q1, +q2, +q3, +q4} B.Flips{+z0, +z1, +z2, +z3}:
      no_yes(Shed(parts, ms, j, B.Track{q0, q1, q2, q3, q4}, m, mass(B.Track{q0, q1, q2, q3, q4}, m, B.Flips{z0, z1, z2, z3}), worth(main_of(m), item), B.less_one(Some{B.Flips{z0, z1, z2, z3}}, item)), g)
    case B.Track{+q0, +q1, +q2, +q3, +q4} B.Lift{+z0, +z1, +z2}:
      no_yes(Shed(parts, ms, j, B.Track{q0, q1, q2, q3, q4}, m, mass(B.Track{q0, q1, q2, q3, q4}, m, B.Lift{z0, z1, z2}), worth(main_of(m), item), B.less_one(Some{B.Lift{z0, z1, z2}}, item)), g)
    case B.Track{+q0, +q1, +q2, +q3, +q4} B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}:
      no_yes(Shed(parts, ms, j, B.Track{q0, q1, q2, q3, q4}, m, mass(B.Track{q0, q1, q2, q3, q4}, m, B.Tray{z0, z1, z2, z3, z4, z5}), worth(main_of(m), item), B.less_one(Some{B.Tray{z0, z1, z2, z3, z4, z5}}, item)), g)
    case B.Track{+q0, +q1, +q2, +q3, +q4} B.Still{}:
      no_yes(Shed(parts, ms, j, B.Track{q0, q1, q2, q3, q4}, m, mass(B.Track{q0, q1, q2, q3, q4}, m, B.Still{}), worth(main_of(m), item), B.less_one(Some{B.Still{}}, item)), g)
    case B.Oven{+q0, +q1, +q2, +q3} B.Belt{+z0, +z1, +z2}:
      no_yes(Shed(parts, ms, j, B.Oven{q0, q1, q2, q3}, m, mass(B.Oven{q0, q1, q2, q3}, m, B.Belt{z0, z1, z2}), worth(main_of(m), item), B.less_one(Some{B.Belt{z0, z1, z2}}, item)), g)
    case B.Oven{+q0, +q1, +q2, +q3} B.Smelt{+z0, +z1, +z2, +z3, +z4}:
      smelt_shed(item, parts, ms, j, B.Oven{q0, q1, q2, q3}, m, z0, z1, z2, z3, z4, h, g)
    case B.Oven{+q0, +q1, +q2, +q3} B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}:
      no_yes(Shed(parts, ms, j, B.Oven{q0, q1, q2, q3}, m, mass(B.Oven{q0, q1, q2, q3}, m, B.Held{z0, z1, z2, z3, z4, z5, z6}), worth(main_of(m), item), B.less_one(Some{B.Held{z0, z1, z2, z3, z4, z5, z6}}, item)), g)
    case B.Oven{+q0, +q1, +q2, +q3} B.Lanes{+z0, +z1, +z2, +z3, +z4}:
      no_yes(Shed(parts, ms, j, B.Oven{q0, q1, q2, q3}, m, mass(B.Oven{q0, q1, q2, q3}, m, B.Lanes{z0, z1, z2, z3, z4}), worth(main_of(m), item), B.less_one(Some{B.Lanes{z0, z1, z2, z3, z4}}, item)), g)
    case B.Oven{+q0, +q1, +q2, +q3} B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}:
      no_yes(Shed(parts, ms, j, B.Oven{q0, q1, q2, q3}, m, mass(B.Oven{q0, q1, q2, q3}, m, B.Stock{z0, z1, z2, z3, z4, z5, z6, z7}), worth(main_of(m), item), B.less_one(Some{B.Stock{z0, z1, z2, z3, z4, z5, z6, z7}}, item)), g)
    case B.Oven{+q0, +q1, +q2, +q3} B.Flips{+z0, +z1, +z2, +z3}:
      no_yes(Shed(parts, ms, j, B.Oven{q0, q1, q2, q3}, m, mass(B.Oven{q0, q1, q2, q3}, m, B.Flips{z0, z1, z2, z3}), worth(main_of(m), item), B.less_one(Some{B.Flips{z0, z1, z2, z3}}, item)), g)
    case B.Oven{+q0, +q1, +q2, +q3} B.Lift{+z0, +z1, +z2}:
      no_yes(Shed(parts, ms, j, B.Oven{q0, q1, q2, q3}, m, mass(B.Oven{q0, q1, q2, q3}, m, B.Lift{z0, z1, z2}), worth(main_of(m), item), B.less_one(Some{B.Lift{z0, z1, z2}}, item)), g)
    case B.Oven{+q0, +q1, +q2, +q3} B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}:
      no_yes(Shed(parts, ms, j, B.Oven{q0, q1, q2, q3}, m, mass(B.Oven{q0, q1, q2, q3}, m, B.Tray{z0, z1, z2, z3, z4, z5}), worth(main_of(m), item), B.less_one(Some{B.Tray{z0, z1, z2, z3, z4, z5}}, item)), g)
    case B.Oven{+q0, +q1, +q2, +q3} B.Still{}:
      no_yes(Shed(parts, ms, j, B.Oven{q0, q1, q2, q3}, m, mass(B.Oven{q0, q1, q2, q3}, m, B.Still{}), worth(main_of(m), item), B.less_one(Some{B.Still{}}, item)), g)
    case B.Hub{+q0} B.Belt{+z0, +z1, +z2}:
      no_yes(Shed(parts, ms, j, B.Hub{q0}, m, mass(B.Hub{q0}, m, B.Belt{z0, z1, z2}), worth(main_of(m), item), B.less_one(Some{B.Belt{z0, z1, z2}}, item)), g)
    case B.Hub{+q0} B.Smelt{+z0, +z1, +z2, +z3, +z4}:
      no_yes(Shed(parts, ms, j, B.Hub{q0}, m, mass(B.Hub{q0}, m, B.Smelt{z0, z1, z2, z3, z4}), worth(main_of(m), item), B.less_one(Some{B.Smelt{z0, z1, z2, z3, z4}}, item)), h)
    case B.Hub{+q0} B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}:
      no_yes(Shed(parts, ms, j, B.Hub{q0}, m, mass(B.Hub{q0}, m, B.Held{z0, z1, z2, z3, z4, z5, z6}), worth(main_of(m), item), B.less_one(Some{B.Held{z0, z1, z2, z3, z4, z5, z6}}, item)), g)
    case B.Hub{+q0} B.Lanes{+z0, +z1, +z2, +z3, +z4}:
      no_yes(Shed(parts, ms, j, B.Hub{q0}, m, mass(B.Hub{q0}, m, B.Lanes{z0, z1, z2, z3, z4}), worth(main_of(m), item), B.less_one(Some{B.Lanes{z0, z1, z2, z3, z4}}, item)), g)
    case B.Hub{+q0} B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}:
      no_yes(Shed(parts, ms, j, B.Hub{q0}, m, mass(B.Hub{q0}, m, B.Stock{z0, z1, z2, z3, z4, z5, z6, z7}), worth(main_of(m), item), B.less_one(Some{B.Stock{z0, z1, z2, z3, z4, z5, z6, z7}}, item)), g)
    case B.Hub{+q0} B.Flips{+z0, +z1, +z2, +z3}:
      no_yes(Shed(parts, ms, j, B.Hub{q0}, m, mass(B.Hub{q0}, m, B.Flips{z0, z1, z2, z3}), worth(main_of(m), item), B.less_one(Some{B.Flips{z0, z1, z2, z3}}, item)), g)
    case B.Hub{+q0} B.Lift{+z0, +z1, +z2}:
      no_yes(Shed(parts, ms, j, B.Hub{q0}, m, mass(B.Hub{q0}, m, B.Lift{z0, z1, z2}), worth(main_of(m), item), B.less_one(Some{B.Lift{z0, z1, z2}}, item)), g)
    case B.Hub{+q0} B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}:
      no_yes(Shed(parts, ms, j, B.Hub{q0}, m, mass(B.Hub{q0}, m, B.Tray{z0, z1, z2, z3, z4, z5}), worth(main_of(m), item), B.less_one(Some{B.Tray{z0, z1, z2, z3, z4, z5}}, item)), g)
    case B.Hub{+q0} B.Still{}:
      no_yes(Shed(parts, ms, j, B.Hub{q0}, m, mass(B.Hub{q0}, m, B.Still{}), worth(main_of(m), item), B.less_one(Some{B.Still{}}, item)), g)
    case B.Cross{+q0} B.Belt{+z0, +z1, +z2}:
      no_yes(Shed(parts, ms, j, B.Cross{q0}, m, mass(B.Cross{q0}, m, B.Belt{z0, z1, z2}), worth(main_of(m), item), B.less_one(Some{B.Belt{z0, z1, z2}}, item)), g)
    case B.Cross{+q0} B.Smelt{+z0, +z1, +z2, +z3, +z4}:
      no_yes(Shed(parts, ms, j, B.Cross{q0}, m, mass(B.Cross{q0}, m, B.Smelt{z0, z1, z2, z3, z4}), worth(main_of(m), item), B.less_one(Some{B.Smelt{z0, z1, z2, z3, z4}}, item)), h)
    case B.Cross{+q0} B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}:
      no_yes(Shed(parts, ms, j, B.Cross{q0}, m, mass(B.Cross{q0}, m, B.Held{z0, z1, z2, z3, z4, z5, z6}), worth(main_of(m), item), B.less_one(Some{B.Held{z0, z1, z2, z3, z4, z5, z6}}, item)), g)
    case B.Cross{+q0} B.Lanes{+z0, +z1, +z2, +z3, +z4}:
      no_yes(Shed(parts, ms, j, B.Cross{q0}, m, mass(B.Cross{q0}, m, B.Lanes{z0, z1, z2, z3, z4}), worth(main_of(m), item), B.less_one(Some{B.Lanes{z0, z1, z2, z3, z4}}, item)), g)
    case B.Cross{+q0} B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}:
      no_yes(Shed(parts, ms, j, B.Cross{q0}, m, mass(B.Cross{q0}, m, B.Stock{z0, z1, z2, z3, z4, z5, z6, z7}), worth(main_of(m), item), B.less_one(Some{B.Stock{z0, z1, z2, z3, z4, z5, z6, z7}}, item)), g)
    case B.Cross{+q0} B.Flips{+z0, +z1, +z2, +z3}:
      no_yes(Shed(parts, ms, j, B.Cross{q0}, m, mass(B.Cross{q0}, m, B.Flips{z0, z1, z2, z3}), worth(main_of(m), item), B.less_one(Some{B.Flips{z0, z1, z2, z3}}, item)), g)
    case B.Cross{+q0} B.Lift{+z0, +z1, +z2}:
      no_yes(Shed(parts, ms, j, B.Cross{q0}, m, mass(B.Cross{q0}, m, B.Lift{z0, z1, z2}), worth(main_of(m), item), B.less_one(Some{B.Lift{z0, z1, z2}}, item)), g)
    case B.Cross{+q0} B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}:
      no_yes(Shed(parts, ms, j, B.Cross{q0}, m, mass(B.Cross{q0}, m, B.Tray{z0, z1, z2, z3, z4, z5}), worth(main_of(m), item), B.less_one(Some{B.Tray{z0, z1, z2, z3, z4, z5}}, item)), g)
    case B.Cross{+q0} B.Still{}:
      no_yes(Shed(parts, ms, j, B.Cross{q0}, m, mass(B.Cross{q0}, m, B.Still{}), worth(main_of(m), item), B.less_one(Some{B.Still{}}, item)), g)
    case B.Span{+q0, +q1, +q2, +q3, +q4} B.Belt{+z0, +z1, +z2}:
      no_yes(Shed(parts, ms, j, B.Span{q0, q1, q2, q3, q4}, m, mass(B.Span{q0, q1, q2, q3, q4}, m, B.Belt{z0, z1, z2}), worth(main_of(m), item), B.less_one(Some{B.Belt{z0, z1, z2}}, item)), g)
    case B.Span{+q0, +q1, +q2, +q3, +q4} B.Smelt{+z0, +z1, +z2, +z3, +z4}:
      no_yes(Shed(parts, ms, j, B.Span{q0, q1, q2, q3, q4}, m, mass(B.Span{q0, q1, q2, q3, q4}, m, B.Smelt{z0, z1, z2, z3, z4}), worth(main_of(m), item), B.less_one(Some{B.Smelt{z0, z1, z2, z3, z4}}, item)), h)
    case B.Span{+q0, +q1, +q2, +q3, +q4} B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}:
      no_yes(Shed(parts, ms, j, B.Span{q0, q1, q2, q3, q4}, m, mass(B.Span{q0, q1, q2, q3, q4}, m, B.Held{z0, z1, z2, z3, z4, z5, z6}), worth(main_of(m), item), B.less_one(Some{B.Held{z0, z1, z2, z3, z4, z5, z6}}, item)), g)
    case B.Span{+q0, +q1, +q2, +q3, +q4} B.Lanes{+z0, +z1, +z2, +z3, +z4}:
      no_yes(Shed(parts, ms, j, B.Span{q0, q1, q2, q3, q4}, m, mass(B.Span{q0, q1, q2, q3, q4}, m, B.Lanes{z0, z1, z2, z3, z4}), worth(main_of(m), item), B.less_one(Some{B.Lanes{z0, z1, z2, z3, z4}}, item)), g)
    case B.Span{+q0, +q1, +q2, +q3, +q4} B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}:
      no_yes(Shed(parts, ms, j, B.Span{q0, q1, q2, q3, q4}, m, mass(B.Span{q0, q1, q2, q3, q4}, m, B.Stock{z0, z1, z2, z3, z4, z5, z6, z7}), worth(main_of(m), item), B.less_one(Some{B.Stock{z0, z1, z2, z3, z4, z5, z6, z7}}, item)), g)
    case B.Span{+q0, +q1, +q2, +q3, +q4} B.Flips{+z0, +z1, +z2, +z3}:
      no_yes(Shed(parts, ms, j, B.Span{q0, q1, q2, q3, q4}, m, mass(B.Span{q0, q1, q2, q3, q4}, m, B.Flips{z0, z1, z2, z3}), worth(main_of(m), item), B.less_one(Some{B.Flips{z0, z1, z2, z3}}, item)), g)
    case B.Span{+q0, +q1, +q2, +q3, +q4} B.Lift{+z0, +z1, +z2}:
      no_yes(Shed(parts, ms, j, B.Span{q0, q1, q2, q3, q4}, m, mass(B.Span{q0, q1, q2, q3, q4}, m, B.Lift{z0, z1, z2}), worth(main_of(m), item), B.less_one(Some{B.Lift{z0, z1, z2}}, item)), g)
    case B.Span{+q0, +q1, +q2, +q3, +q4} B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}:
      no_yes(Shed(parts, ms, j, B.Span{q0, q1, q2, q3, q4}, m, mass(B.Span{q0, q1, q2, q3, q4}, m, B.Tray{z0, z1, z2, z3, z4, z5}), worth(main_of(m), item), B.less_one(Some{B.Tray{z0, z1, z2, z3, z4, z5}}, item)), g)
    case B.Span{+q0, +q1, +q2, +q3, +q4} B.Still{}:
      no_yes(Shed(parts, ms, j, B.Span{q0, q1, q2, q3, q4}, m, mass(B.Span{q0, q1, q2, q3, q4}, m, B.Still{}), worth(main_of(m), item), B.less_one(Some{B.Still{}}, item)), g)
    case B.Gate{+q0, +q1, +q2} B.Belt{+z0, +z1, +z2}:
      no_yes(Shed(parts, ms, j, B.Gate{q0, q1, q2}, m, mass(B.Gate{q0, q1, q2}, m, B.Belt{z0, z1, z2}), worth(main_of(m), item), B.less_one(Some{B.Belt{z0, z1, z2}}, item)), g)
    case B.Gate{+q0, +q1, +q2} B.Smelt{+z0, +z1, +z2, +z3, +z4}:
      no_yes(Shed(parts, ms, j, B.Gate{q0, q1, q2}, m, mass(B.Gate{q0, q1, q2}, m, B.Smelt{z0, z1, z2, z3, z4}), worth(main_of(m), item), B.less_one(Some{B.Smelt{z0, z1, z2, z3, z4}}, item)), h)
    case B.Gate{+q0, +q1, +q2} B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}:
      no_yes(Shed(parts, ms, j, B.Gate{q0, q1, q2}, m, mass(B.Gate{q0, q1, q2}, m, B.Held{z0, z1, z2, z3, z4, z5, z6}), worth(main_of(m), item), B.less_one(Some{B.Held{z0, z1, z2, z3, z4, z5, z6}}, item)), g)
    case B.Gate{+q0, +q1, +q2} B.Lanes{+z0, +z1, +z2, +z3, +z4}:
      no_yes(Shed(parts, ms, j, B.Gate{q0, q1, q2}, m, mass(B.Gate{q0, q1, q2}, m, B.Lanes{z0, z1, z2, z3, z4}), worth(main_of(m), item), B.less_one(Some{B.Lanes{z0, z1, z2, z3, z4}}, item)), g)
    case B.Gate{+q0, +q1, +q2} B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}:
      no_yes(Shed(parts, ms, j, B.Gate{q0, q1, q2}, m, mass(B.Gate{q0, q1, q2}, m, B.Stock{z0, z1, z2, z3, z4, z5, z6, z7}), worth(main_of(m), item), B.less_one(Some{B.Stock{z0, z1, z2, z3, z4, z5, z6, z7}}, item)), g)
    case B.Gate{+q0, +q1, +q2} B.Flips{+z0, +z1, +z2, +z3}:
      no_yes(Shed(parts, ms, j, B.Gate{q0, q1, q2}, m, mass(B.Gate{q0, q1, q2}, m, B.Flips{z0, z1, z2, z3}), worth(main_of(m), item), B.less_one(Some{B.Flips{z0, z1, z2, z3}}, item)), g)
    case B.Gate{+q0, +q1, +q2} B.Lift{+z0, +z1, +z2}:
      no_yes(Shed(parts, ms, j, B.Gate{q0, q1, q2}, m, mass(B.Gate{q0, q1, q2}, m, B.Lift{z0, z1, z2}), worth(main_of(m), item), B.less_one(Some{B.Lift{z0, z1, z2}}, item)), g)
    case B.Gate{+q0, +q1, +q2} B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}:
      no_yes(Shed(parts, ms, j, B.Gate{q0, q1, q2}, m, mass(B.Gate{q0, q1, q2}, m, B.Tray{z0, z1, z2, z3, z4, z5}), worth(main_of(m), item), B.less_one(Some{B.Tray{z0, z1, z2, z3, z4, z5}}, item)), g)
    case B.Gate{+q0, +q1, +q2} B.Still{}:
      no_yes(Shed(parts, ms, j, B.Gate{q0, q1, q2}, m, mass(B.Gate{q0, q1, q2}, m, B.Still{}), worth(main_of(m), item), B.less_one(Some{B.Still{}}, item)), g)
    case B.Lifter{+q0, +q1, +q2} B.Belt{+z0, +z1, +z2}:
      no_yes(Shed(parts, ms, j, B.Lifter{q0, q1, q2}, m, mass(B.Lifter{q0, q1, q2}, m, B.Belt{z0, z1, z2}), worth(main_of(m), item), B.less_one(Some{B.Belt{z0, z1, z2}}, item)), g)
    case B.Lifter{+q0, +q1, +q2} B.Smelt{+z0, +z1, +z2, +z3, +z4}:
      no_yes(Shed(parts, ms, j, B.Lifter{q0, q1, q2}, m, mass(B.Lifter{q0, q1, q2}, m, B.Smelt{z0, z1, z2, z3, z4}), worth(main_of(m), item), B.less_one(Some{B.Smelt{z0, z1, z2, z3, z4}}, item)), h)
    case B.Lifter{+q0, +q1, +q2} B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}:
      no_yes(Shed(parts, ms, j, B.Lifter{q0, q1, q2}, m, mass(B.Lifter{q0, q1, q2}, m, B.Held{z0, z1, z2, z3, z4, z5, z6}), worth(main_of(m), item), B.less_one(Some{B.Held{z0, z1, z2, z3, z4, z5, z6}}, item)), g)
    case B.Lifter{+q0, +q1, +q2} B.Lanes{+z0, +z1, +z2, +z3, +z4}:
      no_yes(Shed(parts, ms, j, B.Lifter{q0, q1, q2}, m, mass(B.Lifter{q0, q1, q2}, m, B.Lanes{z0, z1, z2, z3, z4}), worth(main_of(m), item), B.less_one(Some{B.Lanes{z0, z1, z2, z3, z4}}, item)), g)
    case B.Lifter{+q0, +q1, +q2} B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}:
      no_yes(Shed(parts, ms, j, B.Lifter{q0, q1, q2}, m, mass(B.Lifter{q0, q1, q2}, m, B.Stock{z0, z1, z2, z3, z4, z5, z6, z7}), worth(main_of(m), item), B.less_one(Some{B.Stock{z0, z1, z2, z3, z4, z5, z6, z7}}, item)), g)
    case B.Lifter{+q0, +q1, +q2} B.Flips{+z0, +z1, +z2, +z3}:
      no_yes(Shed(parts, ms, j, B.Lifter{q0, q1, q2}, m, mass(B.Lifter{q0, q1, q2}, m, B.Flips{z0, z1, z2, z3}), worth(main_of(m), item), B.less_one(Some{B.Flips{z0, z1, z2, z3}}, item)), g)
    case B.Lifter{+q0, +q1, +q2} B.Lift{+z0, +z1, +z2}:
      no_yes(Shed(parts, ms, j, B.Lifter{q0, q1, q2}, m, mass(B.Lifter{q0, q1, q2}, m, B.Lift{z0, z1, z2}), worth(main_of(m), item), B.less_one(Some{B.Lift{z0, z1, z2}}, item)), g)
    case B.Lifter{+q0, +q1, +q2} B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}:
      no_yes(Shed(parts, ms, j, B.Lifter{q0, q1, q2}, m, mass(B.Lifter{q0, q1, q2}, m, B.Tray{z0, z1, z2, z3, z4, z5}), worth(main_of(m), item), B.less_one(Some{B.Tray{z0, z1, z2, z3, z4, z5}}, item)), g)
    case B.Lifter{+q0, +q1, +q2} B.Still{}:
      no_yes(Shed(parts, ms, j, B.Lifter{q0, q1, q2}, m, mass(B.Lifter{q0, q1, q2}, m, B.Still{}), worth(main_of(m), item), B.less_one(Some{B.Still{}}, item)), g)
    case B.Stack{+q0, +q1, +q2} B.Belt{+z0, +z1, +z2}:
      no_yes(Shed(parts, ms, j, B.Stack{q0, q1, q2}, m, mass(B.Stack{q0, q1, q2}, m, B.Belt{z0, z1, z2}), worth(main_of(m), item), B.less_one(Some{B.Belt{z0, z1, z2}}, item)), g)
    case B.Stack{+q0, +q1, +q2} B.Smelt{+z0, +z1, +z2, +z3, +z4}:
      no_yes(Shed(parts, ms, j, B.Stack{q0, q1, q2}, m, mass(B.Stack{q0, q1, q2}, m, B.Smelt{z0, z1, z2, z3, z4}), worth(main_of(m), item), B.less_one(Some{B.Smelt{z0, z1, z2, z3, z4}}, item)), g)
    case B.Stack{+q0, +q1, +q2} B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}:
      no_yes(Shed(parts, ms, j, B.Stack{q0, q1, q2}, m, mass(B.Stack{q0, q1, q2}, m, B.Held{z0, z1, z2, z3, z4, z5, z6}), worth(main_of(m), item), B.less_one(Some{B.Held{z0, z1, z2, z3, z4, z5, z6}}, item)), g)
    case B.Stack{+q0, +q1, +q2} B.Lanes{+z0, +z1, +z2, +z3, +z4}:
      no_yes(Shed(parts, ms, j, B.Stack{q0, q1, q2}, m, mass(B.Stack{q0, q1, q2}, m, B.Lanes{z0, z1, z2, z3, z4}), worth(main_of(m), item), B.less_one(Some{B.Lanes{z0, z1, z2, z3, z4}}, item)), g)
    case B.Stack{+q0, +q1, +q2} B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}:
      no_yes(Shed(parts, ms, j, B.Stack{q0, q1, q2}, m, mass(B.Stack{q0, q1, q2}, m, B.Stock{z0, z1, z2, z3, z4, z5, z6, z7}), worth(main_of(m), item), B.less_one(Some{B.Stock{z0, z1, z2, z3, z4, z5, z6, z7}}, item)), g)
    case B.Stack{+q0, +q1, +q2} B.Flips{+z0, +z1, +z2, +z3}:
      no_yes(Shed(parts, ms, j, B.Stack{q0, q1, q2}, m, mass(B.Stack{q0, q1, q2}, m, B.Flips{z0, z1, z2, z3}), worth(main_of(m), item), B.less_one(Some{B.Flips{z0, z1, z2, z3}}, item)), g)
    case B.Stack{+q0, +q1, +q2} B.Lift{+z0, +z1, +z2}:
      no_yes(Shed(parts, ms, j, B.Stack{q0, q1, q2}, m, mass(B.Stack{q0, q1, q2}, m, B.Lift{z0, z1, z2}), worth(main_of(m), item), B.less_one(Some{B.Lift{z0, z1, z2}}, item)), g)
    case B.Stack{+q0, +q1, +q2} B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}:
      tray_shed(item, parts, ms, j, B.Stack{q0, q1, q2}, m, z0, z1, z2, z3, z4, z5, M.left(held_ok(main_of(m), z0), z2 || Nat.is_eq(z1, 0n), h), counted(B.is_item(z0, item), z1, M.right(Bool.not(B.loads(q0)), Bool.not(Nat.is_eq(B.tray_count(z0, z1, item), 0n)), g)))
    case B.Stack{+q0, +q1, +q2} B.Still{}:
      no_yes(Shed(parts, ms, j, B.Stack{q0, q1, q2}, m, mass(B.Stack{q0, q1, q2}, m, B.Still{}), worth(main_of(m), item), B.less_one(Some{B.Still{}}, item)), g)
    case B.Sink{} B.Belt{+z0, +z1, +z2}:
      no_yes(Shed(parts, ms, j, B.Sink{}, m, mass(B.Sink{}, m, B.Belt{z0, z1, z2}), worth(main_of(m), item), B.less_one(Some{B.Belt{z0, z1, z2}}, item)), g)
    case B.Sink{} B.Smelt{+z0, +z1, +z2, +z3, +z4}:
      no_yes(Shed(parts, ms, j, B.Sink{}, m, mass(B.Sink{}, m, B.Smelt{z0, z1, z2, z3, z4}), worth(main_of(m), item), B.less_one(Some{B.Smelt{z0, z1, z2, z3, z4}}, item)), h)
    case B.Sink{} B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}:
      no_yes(Shed(parts, ms, j, B.Sink{}, m, mass(B.Sink{}, m, B.Held{z0, z1, z2, z3, z4, z5, z6}), worth(main_of(m), item), B.less_one(Some{B.Held{z0, z1, z2, z3, z4, z5, z6}}, item)), g)
    case B.Sink{} B.Lanes{+z0, +z1, +z2, +z3, +z4}:
      no_yes(Shed(parts, ms, j, B.Sink{}, m, mass(B.Sink{}, m, B.Lanes{z0, z1, z2, z3, z4}), worth(main_of(m), item), B.less_one(Some{B.Lanes{z0, z1, z2, z3, z4}}, item)), g)
    case B.Sink{} B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}:
      no_yes(Shed(parts, ms, j, B.Sink{}, m, mass(B.Sink{}, m, B.Stock{z0, z1, z2, z3, z4, z5, z6, z7}), worth(main_of(m), item), B.less_one(Some{B.Stock{z0, z1, z2, z3, z4, z5, z6, z7}}, item)), g)
    case B.Sink{} B.Flips{+z0, +z1, +z2, +z3}:
      no_yes(Shed(parts, ms, j, B.Sink{}, m, mass(B.Sink{}, m, B.Flips{z0, z1, z2, z3}), worth(main_of(m), item), B.less_one(Some{B.Flips{z0, z1, z2, z3}}, item)), g)
    case B.Sink{} B.Lift{+z0, +z1, +z2}:
      no_yes(Shed(parts, ms, j, B.Sink{}, m, mass(B.Sink{}, m, B.Lift{z0, z1, z2}), worth(main_of(m), item), B.less_one(Some{B.Lift{z0, z1, z2}}, item)), g)
    case B.Sink{} B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}:
      no_yes(Shed(parts, ms, j, B.Sink{}, m, mass(B.Sink{}, m, B.Tray{z0, z1, z2, z3, z4, z5}), worth(main_of(m), item), B.less_one(Some{B.Tray{z0, z1, z2, z3, z4, z5}}, item)), g)
    case B.Sink{} B.Still{}:
      no_yes(Shed(parts, ms, j, B.Sink{}, m, mass(B.Sink{}, m, B.Still{}), worth(main_of(m), item), B.less_one(Some{B.Still{}}, item)), g)
    case B.Fixed{} B.Belt{+z0, +z1, +z2}:
      no_yes(Shed(parts, ms, j, B.Fixed{}, m, mass(B.Fixed{}, m, B.Belt{z0, z1, z2}), worth(main_of(m), item), B.less_one(Some{B.Belt{z0, z1, z2}}, item)), g)
    case B.Fixed{} B.Smelt{+z0, +z1, +z2, +z3, +z4}:
      no_yes(Shed(parts, ms, j, B.Fixed{}, m, mass(B.Fixed{}, m, B.Smelt{z0, z1, z2, z3, z4}), worth(main_of(m), item), B.less_one(Some{B.Smelt{z0, z1, z2, z3, z4}}, item)), h)
    case B.Fixed{} B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}:
      no_yes(Shed(parts, ms, j, B.Fixed{}, m, mass(B.Fixed{}, m, B.Held{z0, z1, z2, z3, z4, z5, z6}), worth(main_of(m), item), B.less_one(Some{B.Held{z0, z1, z2, z3, z4, z5, z6}}, item)), g)
    case B.Fixed{} B.Lanes{+z0, +z1, +z2, +z3, +z4}:
      no_yes(Shed(parts, ms, j, B.Fixed{}, m, mass(B.Fixed{}, m, B.Lanes{z0, z1, z2, z3, z4}), worth(main_of(m), item), B.less_one(Some{B.Lanes{z0, z1, z2, z3, z4}}, item)), g)
    case B.Fixed{} B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}:
      no_yes(Shed(parts, ms, j, B.Fixed{}, m, mass(B.Fixed{}, m, B.Stock{z0, z1, z2, z3, z4, z5, z6, z7}), worth(main_of(m), item), B.less_one(Some{B.Stock{z0, z1, z2, z3, z4, z5, z6, z7}}, item)), g)
    case B.Fixed{} B.Flips{+z0, +z1, +z2, +z3}:
      no_yes(Shed(parts, ms, j, B.Fixed{}, m, mass(B.Fixed{}, m, B.Flips{z0, z1, z2, z3}), worth(main_of(m), item), B.less_one(Some{B.Flips{z0, z1, z2, z3}}, item)), g)
    case B.Fixed{} B.Lift{+z0, +z1, +z2}:
      no_yes(Shed(parts, ms, j, B.Fixed{}, m, mass(B.Fixed{}, m, B.Lift{z0, z1, z2}), worth(main_of(m), item), B.less_one(Some{B.Lift{z0, z1, z2}}, item)), g)
    case B.Fixed{} B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}:
      no_yes(Shed(parts, ms, j, B.Fixed{}, m, mass(B.Fixed{}, m, B.Tray{z0, z1, z2, z3, z4, z5}), worth(main_of(m), item), B.less_one(Some{B.Tray{z0, z1, z2, z3, z4, z5}}, item)), g)
    case B.Fixed{} B.Still{}:
      no_yes(Shed(parts, ms, j, B.Fixed{}, m, mass(B.Fixed{}, m, B.Still{}), worth(main_of(m), item), B.less_one(Some{B.Still{}}, item)), g)

def worth_at(mk: Maybe<&2, Mark>, item: M.Item) -> Nat:
  match mk:
    case None{}:
      0n
    case Some{m}:
      worth(main_of(m), item)

# From v to u: y silicon left the cells.
def Drop(+parts: +List<B.Part>, +ms: +List<Mark>, +v: B.Work, +y: Nat, +u: B.Work) -> Data:
  M.Both(M.Yes(sane(parts, ms, u)), M.Both(T.Le(Nat.add(energy(parts, ms, None{}, u), Nat.mul(40n, y)), energy(parts, ms, None{}, v)),
    T.Le(owing(parts, ms, u), owing(parts, ms, v))))

def put_drop(+parts: +List<B.Part>, +ms: +List<Mark>, v: B.Work, +j: Nat, +d: B.Cell, +y: Nat,
  +le: T.Le(Nat.add(new_mass(List.get(&2, B.Part, parts, j), List.get(&2, Mark, ms, j), d), Nat.mul(40n, y)), mass_at(parts, ms, B.cells_of(v), j))) ->
    T.Le(Nat.add(energy(parts, ms, None{}, B.put(j, d, False{}, v)), Nat.mul(40n, y)), energy(parts, ms, None{}, v)):
  match v:
    case B.Work{+cells, done, +todo, +sold, wrong, lost}:
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.V{3n}}, T.Plus{T.V{0n}, T.Plus{T.V{4n}, T.V{2n}}}},
        [T.Claim{T.Plus{T.V{1n}, T.V{3n}}, T.Plus{T.V{4n}, T.K{0n}}}],
        [Nat.mul(40n, sold), weight(parts, ms, List.set(&2, B.Cell, cells, j, d), None{}), tally(todo, parts, ms), Nat.mul(40n, y), weight(parts, ms, cells, None{})],
        (put_all(parts, ms, cells, j, d, Nat.mul(40n, y), 0n,
          (%Equal.sym(Nat, Nat.add(mass_at(parts, ms, cells, j), 0n), mass_at(parts, ms, cells, j), A.add_zero(mass_at(parts, ms, cells, j))) :
            T.Le(Nat.add(new_mass(List.get(&2, B.Part, parts, j), List.get(&2, Mark, ms, j), d), Nat.mul(40n, y)), _)
          le)), Unit{}), {==})

def put_dropped(+parts: +List<B.Part>, +ms: +List<Mark>, +v: B.Work, +j: Nat, +d: B.Cell, +y: Nat, s: Step(parts, ms, None{}, v, 0n, B.put(j, d, False{}, v)),
  le: T.Le(Nat.add(energy(parts, ms, None{}, B.put(j, d, False{}, v)), Nat.mul(40n, y)), energy(parts, ms, None{}, v))) -> Drop(parts, ms, v, y, B.put(j, d, False{}, v)):
  (a, r) = s
  (e, o) = r
  (a, (le, o))

def stored_drop(got: Maybe<&2, B.Cell>, +p: B.Part, +m: Mark, +c: B.Cell, +parts: +List<B.Part>, +ms: +List<Mark>, +v: B.Work, +j: Nat, +y: Nat, +hv: M.Yes(sane(parts, ms, v)),
  +ep: {List.get(&2, B.Part, parts, j) == Some{p} : Maybe<&2, B.Part>}, +em: {List.get(&2, Mark, ms, j) == Some{m} : Maybe<&2, Mark>},
  +ec: {List.get(&2, B.Cell, B.cells_of(v), j) == Some{c} : Maybe<&2, B.Cell>}, g: Shed(parts, ms, j, p, m, mass(p, m, c), y, got)) ->
    Drop(parts, ms, v, y, B.stored(got, False{}, Some{j}, v)):
  match got:
    case None{}:
      no_yes(Drop(parts, ms, v, y, B.lose(v)), g)
    case Some{+d}:
      (+hd, le0) = g
      +le = le0
      put_dropped(parts, ms, v, j, d, y,
        put_ok(parts, ms, None{}, j, d, False{}, v, 0n, hv,
          (%Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, parts, j), Some{p}, ep) : M.Yes(suits(_, List.get(&2, Mark, ms, j), j, parts, ms, d))
          %Equal.sym(Maybe<&2, Mark>, List.get(&2, Mark, ms, j), Some{m}, em) : M.Yes(suits(Some{p}, _, j, parts, ms, d))
          hd),
          (%Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, parts, j), Some{p}, ep) : T.Le(new_mass(_, List.get(&2, Mark, ms, j), d), Nat.add(old_mass(_, List.get(&2, Mark, ms, j), List.get(&2, B.Cell, B.cells_of(v), j)), 0n))
          %Equal.sym(Maybe<&2, Mark>, List.get(&2, Mark, ms, j), Some{m}, em) : T.Le(new_mass(Some{p}, _, d), Nat.add(old_mass(Some{p}, _, List.get(&2, B.Cell, B.cells_of(v), j)), 0n))
          %Equal.sym(Maybe<&2, B.Cell>, List.get(&2, B.Cell, B.cells_of(v), j), Some{c}, ec) : T.Le(mass(p, m, d), Nat.add(old_mass(Some{p}, Some{m}, _), 0n))
          T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.K{0n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.V{1n}}], [mass(p, m, d), mass(p, m, c), Nat.mul(40n, y)], (le, Unit{}), {==})),
          no => Empty.absurd({due_of(List.get(&2, B.Part, parts, j), List.get(&2, Mark, ms, j)) == 0n : Nat}, M.clash(no))),
        put_drop(parts, ms, v, j, d, y,
          (%Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, parts, j), Some{p}, ep) : T.Le(Nat.add(new_mass(_, List.get(&2, Mark, ms, j), d), Nat.mul(40n, y)), old_mass(_, List.get(&2, Mark, ms, j), List.get(&2, B.Cell, B.cells_of(v), j)))
          %Equal.sym(Maybe<&2, Mark>, List.get(&2, Mark, ms, j), Some{m}, em) : T.Le(Nat.add(new_mass(Some{p}, _, d), Nat.mul(40n, y)), old_mass(Some{p}, _, List.get(&2, B.Cell, B.cells_of(v), j)))
          %Equal.sym(Maybe<&2, B.Cell>, List.get(&2, B.Cell, B.cells_of(v), j), Some{c}, ec) : T.Le(Nat.add(mass(p, m, d), Nat.mul(40n, y)), old_mass(Some{p}, Some{m}, _))
          le)))

# Taking one item out of a block that can give it.
def less_drop(pt: Maybe<&2, B.Part>, mk: Maybe<&2, Mark>, cell: Maybe<&2, B.Cell>, +parts: +List<B.Part>, +ms: +List<Mark>, +v: B.Work, +j: Nat, +item: M.Item, +hv: M.Yes(sane(parts, ms, v)),
  +ep: {List.get(&2, B.Part, parts, j) == pt : Maybe<&2, B.Part>}, +em: {List.get(&2, Mark, ms, j) == mk : Maybe<&2, Mark>},
  +ec: {List.get(&2, B.Cell, B.cells_of(v), j) == cell : Maybe<&2, B.Cell>}, +f: M.Yes(fits(pt, mk, cell, j, parts, ms)), +g: M.Yes(B.gives_at(pt, cell, item))) ->
    Drop(parts, ms, v, worth_at(mk, item), B.stored(B.less_one(cell, item), False{}, Some{j}, v)):
  match pt mk cell:
    case Some{+p} Some{+m} Some{+c}:
      stored_drop(B.less_one(Some{c}, item), p, m, c, parts, ms, v, j, worth(main_of(m), item), hv, ep, em, ec, shed_ok(p, m, c, item, parts, ms, j, f, g))
    case None{} +mk None{}:
      no_yes(Drop(parts, ms, v, worth_at(mk, item), B.stored(None{}, False{}, Some{j}, v)), g)
    case None{} None{} Some{+c}:
      no_yes(Drop(parts, ms, v, 0n, B.stored(B.less_one(Some{c}, item), False{}, Some{j}, v)), f)
    case None{} Some{+m} Some{+c}:
      no_yes(Drop(parts, ms, v, worth(main_of(m), item), B.stored(B.less_one(Some{c}, item), False{}, Some{j}, v)), f)
    case Some{+p} None{} +cell:
      no_yes(Drop(parts, ms, v, 0n, B.stored(B.less_one(cell, item), False{}, Some{j}, v)), f)
    case Some{+p} Some{+m} None{}:
      no_yes(Drop(parts, ms, v, worth(main_of(m), item), B.stored(None{}, False{}, Some{j}, v)), f)

# ---- The unloader's update ----

def energy_split(+parts: +List<B.Part>, +ms: +List<Mark>, w: B.Work, +i: Nat) ->
    {energy(parts, ms, None{}, w) == Nat.add(mass_at(parts, ms, B.cells_of(w), i), energy(parts, ms, Some{i}, w)) : Nat}:
  match w:
    case B.Work{+cells, done, +todo, +sold, wrong, lost}:
      +a = Nat.mul(40n, sold)
      +b = mass_at(parts, ms, cells, i)
      +c = weight(parts, ms, cells, Some{i})
      +d = tally(todo, parts, ms)
      %Equal.sym(Nat, weight(parts, ms, cells, None{}), Nat.add(b, c), weight_split(parts, ms, cells, i)) :
        {Nat.add(a, Nat.add(_, d)) == Nat.add(b, Nat.add(a, Nat.add(c, d))) : Nat}
      %Equal.sym(Nat, Nat.add(Nat.add(b, c), d), Nat.add(b, Nat.add(c, d)), A.add_assoc(b, c, d)) :
        {Nat.add(a, _) == Nat.add(b, Nat.add(a, Nat.add(c, d))) : Nat}
      A.add_left_comm(a, b, Nat.add(c, d))

# The unloader itself weighs nothing, so its update may be judged by all cells.
def kept_lift(+parts: +List<B.Part>, +ms: +List<Mark>, +i: Nat, +p: B.Part, +m: Mark, +w: B.Work, +c: B.Cell, +v: B.Work,
  +z: {mass_at(parts, ms, B.cells_of(w), i) == 0n : Nat}, +mz: {mass(p, m, c) == 0n : Nat}, hc: M.Yes(hold(parts, ms, i, p, m, c)),
  hv: M.Yes(sane(parts, ms, v)), +le: T.Le(energy(parts, ms, None{}, v), energy(parts, ms, None{}, w)), o: T.Le(owing(parts, ms, v), owing(parts, ms, w))) ->
    Kept(parts, ms, i, p, m, w, 0n, B.Moved{c, v}):
  (hc, (hv, (
    (%Equal.sym(Nat, mass(p, m, c), 0n, mz) : T.Le(Nat.add(energy(parts, ms, Some{i}, v), _), Nat.add(energy(parts, ms, Some{i}, w), 0n))
    T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{1n}, T.K{0n}}}, [T.Claim{T.Plus{T.V{2n}, T.V{0n}}, T.Plus{T.K{0n}, T.V{1n}}}],
      [energy(parts, ms, Some{i}, v), energy(parts, ms, Some{i}, w), mass_at(parts, ms, B.cells_of(v), i)],
      ((%energy_split(parts, ms, v, i) : T.Le(_, Nat.add(0n, energy(parts, ms, Some{i}, w)))
        %z : T.Le(energy(parts, ms, None{}, v), Nat.add(_, energy(parts, ms, Some{i}, w)))
        %energy_split(parts, ms, w, i) : T.Le(energy(parts, ms, None{}, v), _)
        le), Unit{}), {==})), o)))

def lift_idle(+parts: +List<B.Part>, +ms: +List<Mark>, +i: Nat, +p: B.Part, +m: Mark, +w: B.Work, +timer: U32, +last: M.Item, +ps: +List<B.Partner>,
  +hw: M.Yes(sane(parts, ms, w)), +h: M.Yes(partners_ok(ps, parts, ms, i, set_of(p), main_of(m)))) ->
    Kept(parts, ms, i, p, m, w, 0n, B.Moved{B.Lift{timer, last, ps}, w}):
  kept_still(parts, ms, i, p, m, w, 0n, B.Lift{timer, last, ps}, hw, h, {==}, {==})

def pull_get(+parts: +List<B.Part>, +ms: +List<Mark>, +set: Maybe<&2, M.Item>, +k: Kinds, +to: Nat, item: M.Item,
  h: M.Yes(pulls(parts, ms, set, k, to, M.Coal{}) && (pulls(parts, ms, set, k, to, M.Sand{}) && pulls(parts, ms, set, k, to, M.Silicon{})))) ->
    M.Yes(pulls(parts, ms, set, k, to, item)):
  match item:
    case M.Coal{}:
      one3(pulls(parts, ms, set, k, to, M.Coal{}), pulls(parts, ms, set, k, to, M.Sand{}), pulls(parts, ms, set, k, to, M.Silicon{}), h)
    case M.Sand{}:
      two3(pulls(parts, ms, set, k, to, M.Coal{}), pulls(parts, ms, set, k, to, M.Sand{}), pulls(parts, ms, set, k, to, M.Silicon{}), h)
    case M.Silicon{}:
      three3(pulls(parts, ms, set, k, to, M.Coal{}), pulls(parts, ms, set, k, to, M.Sand{}), pulls(parts, ms, set, k, to, M.Silicon{}), h)

def lift_mass(+p: B.Part, +m: Mark, +timer: U32, +item: M.Item, +ps: +List<B.Partner>) -> {mass(p, m, B.Lift{timer, item, ps}) == 0n : Nat}:
  when_zero(useful(p, m) && timed(p))

# Nothing was handed on after all.
def lift_lost(+parts: +List<B.Part>, +ms: +List<Mark>, +i: Nat, +p: B.Part, +m: Mark, +w: B.Work, +timer: U32, +item: M.Item, +ps: +List<B.Partner>,
  +hw: M.Yes(sane(parts, ms, w)), +h: M.Yes(partners_ok(ps, parts, ms, i, set_of(p), main_of(m)))) ->
    Kept(parts, ms, i, p, m, w, 0n, B.Moved{B.Lift{timer, item, ps}, B.lose(w)}):
  +a = lose_ok(parts, ms, Some{i}, w, 0n, hw)
  kept_after(parts, ms, i, p, m, w, B.lose(w), 0n, 0n, B.Moved{B.Lift{timer, item, ps}, B.lose(w)}, a,
    lift_idle(parts, ms, i, p, m, B.lose(w), timer, item, ps, sane_after(parts, ms, Some{i}, w, 0n, B.lose(w), a), h))

def exchanged(+parts: +List<B.Part>, +ms: +List<Mark>, +i: Nat, +p: B.Part, +m: Mark, +w: B.Work, +v: B.Work, +u: B.Work, +timer: U32, +item: M.Item, +ps: +List<B.Partner>, +n: Nat, +y: Nat,
  +z: {mass_at(parts, ms, B.cells_of(w), i) == 0n : Nat}, +h: M.Yes(partners_ok(ps, parts, ms, i, set_of(p), main_of(m))),
  +e1: T.Le(energy(parts, ms, None{}, v), Nat.add(energy(parts, ms, None{}, w), Nat.mul(40n, n))), +o1: T.Le(owing(parts, ms, v), owing(parts, ms, w)), +le: T.Le(n, y),
  d: Drop(parts, ms, v, y, u)) -> Kept(parts, ms, i, p, m, w, 0n, B.Moved{B.Lift{timer, item, ps}, u}):
  (su, d2) = d
  (+e2, o2) = d2
  kept_lift(parts, ms, i, p, m, w, B.Lift{timer, item, ps}, u, z, lift_mass(p, m, timer, item, ps), h, su,
    T.lin(T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{2n}, T.Plus{T.V{1n}, T.Times{40n, T.V{3n}}}} <> T.Claim{T.Plus{T.V{0n}, T.Times{40n, T.V{4n}}}, T.V{2n}} <> forty(T.Claim{T.V{3n}, T.V{4n}}),
      [energy(parts, ms, None{}, u), energy(parts, ms, None{}, w), energy(parts, ms, None{}, v), n, y],
      (e1, (e2, forty_facts(T.Claim{T.V{3n}, T.V{4n}}, [energy(parts, ms, None{}, u), energy(parts, ms, None{}, w), energy(parts, ms, None{}, v), n, y], le))), {==}),
    A.le_trans(owing(parts, ms, u), owing(parts, ms, v), owing(parts, ms, w), o2, o1))

def drawn_go(+p: B.Part, +m: Mark, +k: Kinds, +item: M.Item, +set: Maybe<&2, M.Item>, +ls: M.Yes(lets(set, item)),
  +pl: M.Yes(imp(lets(set, item) && source(Some{p}), drawn(Some{m}, k, item))), g: M.Both(M.Yes(source(Some{p})), M.Yes(allow(main_of(m), item)))) ->
    M.Yes(land(k, item, worth(main_of(m), item))):
  (a, b) = g
  imp_get(allow(main_of(m), item), land(k, item, worth(main_of(m), item)),
    imp_get(lets(set, item) && source(Some{p}), drawn(Some{m}, k, item), pl, M.joined(lets(set, item), source(Some{p}), ls, a)), b)

# What the giver can give may stand in the unloader and is worth no more there.
def drawn_land(pt: Maybe<&2, B.Part>, mk: Maybe<&2, Mark>, cell: Maybe<&2, B.Cell>, +parts: +List<B.Part>, +ms: +List<Mark>, +j: Nat, +set: Maybe<&2, M.Item>, +k: Kinds, +item: M.Item,
  +f: M.Yes(fits(pt, mk, cell, j, parts, ms)), +g: M.Yes(B.gives_at(pt, cell, item)), +ls: M.Yes(lets(set, item)),
  +pl: M.Yes(imp(lets(set, item) && source(pt), drawn(mk, k, item)))) -> M.Yes(land(k, item, worth_at(mk, item))):
  match pt mk cell:
    case Some{+p} Some{+m} Some{+c}:
      drawn_go(p, m, k, item, set, ls, pl, gives_marked(p, m, c, item, parts, ms, j, f, g))
    case None{} +mk None{}:
      no_yes(M.Yes(land(k, item, worth_at(mk, item))), g)
    case None{} None{} Some{+c}:
      no_yes(M.Yes(land(k, item, 0n)), f)
    case None{} Some{+m} Some{+c}:
      no_yes(M.Yes(land(k, item, worth(main_of(m), item))), f)
    case Some{+p} None{} +cell:
      no_yes(M.Yes(land(k, item, 0n)), f)
    case Some{+p} Some{+m} None{}:
      no_yes(M.Yes(land(k, item, worth(main_of(m), item))), f)

def exchange(got: Maybe<&2, B.Work>, +parts: +List<B.Part>, +ms: +List<Mark>, +i: Nat, +p: B.Part, +m: Mark, +w: B.Work, +from: Nat, +to: Nat, +item: M.Item, +sorted: +List<B.Stat>, +now: U32, +full: U32,
  +hw: M.Yes(sane(parts, ms, w)), +z: {mass_at(parts, ms, B.cells_of(w), i) == 0n : Nat},
  +hs: M.Yes(fair(sorted, parts, ms, B.cells_of(w), i, set_of(p), main_of(m), item)), +la: M.Yes(land(main_of(m), item, worth_at(List.get(&2, Mark, ms, from), item))),
  st: Maybe_step(parts, ms, None{}, w, worth(main_of(m), item), got), ab: Maybe_able(got, parts, from, item)) ->
    Kept(parts, ms, i, p, m, w, 0n, B.lifted(got, from, to, item, sorted, now, full, w)):
  match got:
    case None{}:
      lift_lost(parts, ms, i, p, m, w, M.lower(now, full), item, B.ranks(B.kept(sorted, None{}, None{})), hw,
        new_list(sorted, None{}, None{}, parts, ms, B.cells_of(w), i, set_of(p), main_of(m), item, hs))
    case Some{+v}:
      (+sv, r) = st
      (+e1, o1) = r
      exchanged(parts, ms, i, p, m, w, v, B.stored(B.less_one(B.cell_at(B.cells_of(v), Some{from}), item), False{}, Some{from}, v),
        (now - full : U32), item, B.ranks(B.kept(sorted, Some{from}, Some{to})), worth(main_of(m), item), worth_at(List.get(&2, Mark, ms, from), item), z,
        new_list(sorted, Some{from}, Some{to}, parts, ms, B.cells_of(w), i, set_of(p), main_of(m), item, hs), e1, o1, worth_le(main_of(m), item, worth_at(List.get(&2, Mark, ms, from), item), la),
        less_drop(List.get(&2, B.Part, parts, from), List.get(&2, Mark, ms, from), List.get(&2, B.Cell, B.cells_of(v), from), parts, ms, v, from, item, sv, {==}, {==}, {==},
          fine_in(parts, ms, v, from, sv), ab))

def moving_ok(yes: Bool, +parts: +List<B.Part>, +ms: +List<Mark>, +t: B.Tick, +i: Nat, +p: B.Part, +m: Mark, +w: B.Work, +from: Nat, +to: Nat, +dir: Game.Rot, +item: M.Item, +sorted: +List<B.Stat>, +now: U32, +full: U32,
  +hw: M.Yes(sane(parts, ms, w)), +z: {mass_at(parts, ms, B.cells_of(w), i) == 0n : Nat},
  +hs: M.Yes(fair(sorted, parts, ms, B.cells_of(w), i, set_of(p), main_of(m), item)), +la: M.Yes(land(main_of(m), item, worth_at(List.get(&2, Mark, ms, from), item))),
  +fl: M.Yes(flow(parts, ms, main_of(m), Some{to}, dir, B.plain(i))), +ab: M.Yes(able(parts, w, from, item))) ->
    Kept(parts, ms, i, p, m, w, 0n, B.moving(yes, to, dir, from, item, sorted, now, full, parts, t, i, w)):
  match yes:
    case False{}:
      lift_idle(parts, ms, i, p, m, w, M.lower(now, full), item, B.ranks(B.kept(sorted, None{}, None{})), hw,
        new_list(sorted, None{}, None{}, parts, ms, B.cells_of(w), i, set_of(p), main_of(m), item, hs))
    case True{}:
      exchange(B.give(parts, t, Some{to}, dir, B.plain(i), item, w), parts, ms, i, p, m, w, from, to, item, sorted, now, full, hw, z, hs, la,
        give_ok(parts, ms, None{}, t, Some{to}, dir, B.plain(i), item, w, worth(main_of(m), item), hw,
          flow_get(parts, ms, main_of(m), Some{to}, dir, B.plain(i), item, fl, allowed(main_of(m), item, worth_at(List.get(&2, Mark, ms, from), item), la))),
        sent_able(B.accepts(3n, parts, B.cells_of(w), Some{to}, B.part_at(parts, Some{to}), B.cell_at(B.cells_of(w), Some{to}), dir, B.plain(i), item), parts, t, Some{to}, dir, B.plain(i), item, w, from, item, ab))

def move_ok(ts: Maybe<&2, B.Stat>, fs: Maybe<&2, B.Stat>, +parts: +List<B.Part>, +ms: +List<Mark>, +t: B.Tick, +i: Nat, +p: B.Part, +m: Mark, +w: B.Work, +item: M.Item, +sorted: +List<B.Stat>, +now: U32, +full: U32,
  +hw: M.Yes(sane(parts, ms, w)), +z: {mass_at(parts, ms, B.cells_of(w), i) == 0n : Nat}, +ls: M.Yes(lets(set_of(p), item)),
  +hs: M.Yes(fair(sorted, parts, ms, B.cells_of(w), i, set_of(p), main_of(m), item)),
  a: Fair_some(ts, False{}, parts, ms, B.cells_of(w), i, set_of(p), main_of(m), item), b: Fair_some(fs, True{}, parts, ms, B.cells_of(w), i, set_of(p), main_of(m), item)) ->
    Kept(parts, ms, i, p, m, w, 0n, B.move(ts, fs, item, sorted, now, full, parts, t, i, w)):
  match ts fs:
    case Some{B.Stat{+tk, +td, +tu, +tl, +tg, +tt}} Some{B.Stat{+fk, +fd, +fu, +fl, +fg, +ft}}:
      (+a1, a2) = a
      (+b1, +b2) = b
      +k = main_of(m)
      +set = set_of(p)
      +pt = pulls(parts, ms, set, k, tk, M.Coal{}) && (pulls(parts, ms, set, k, tk, M.Sand{}) && pulls(parts, ms, set, k, tk, M.Silicon{}))
      +ft2 = flow(parts, ms, k, Some{tk}, td, B.plain(i))
      +pf = pulls(parts, ms, set, k, fk, M.Coal{}) && (pulls(parts, ms, set, k, fk, M.Sand{}) && pulls(parts, ms, set, k, fk, M.Silicon{}))
      +ff = flow(parts, ms, k, Some{fk}, fd, B.plain(i))
      +gt = imp(tg, B.gives_at(List.get(&2, B.Part, parts, tk), List.get(&2, B.Cell, B.cells_of(w), tk), item))
      +gf = B.gives_at(List.get(&2, B.Part, parts, fk), List.get(&2, B.Cell, B.cells_of(w), fk), item)
      +ab = {imp_get(fg, gf, M.right(pf && ff, imp(fg, gf), b1), b2) : M.Yes(able(parts, w, fk, item))}
      moving_ok(Bool.not(Nat.is_eq(fl, tl)) || Bool.not(ft), parts, ms, t, i, p, m, w, fk, tk, td, item, sorted, now, full, hw, z, hs,
        drawn_land(List.get(&2, B.Part, parts, fk), List.get(&2, Mark, ms, fk), List.get(&2, B.Cell, B.cells_of(w), fk), parts, ms, fk, set, k, item,
          fine_in(parts, ms, w, fk, hw), ab, ls, pull_get(parts, ms, set, k, fk, item, M.left(pf, ff, M.left(pf && ff, imp(fg, gf), b1)))),
        M.right(pt, ft2, M.left(pt && ft2, gt, a1)), ab)
    case None{} fs:
      lift_idle(parts, ms, i, p, m, w, M.lower(now, full), item, B.ranks(B.kept(sorted, None{}, None{})), hw,
        new_list(sorted, None{}, None{}, parts, ms, B.cells_of(w), i, set_of(p), main_of(m), item, hs))
    case Some{B.Stat{+tk, +td, +tu, +tl, +tg, +tt}} None{}:
      lift_idle(parts, ms, i, p, m, w, M.lower(now, full), item, B.ranks(B.kept(sorted, None{}, None{})), hw,
        new_list(sorted, None{}, None{}, parts, ms, B.cells_of(w), i, set_of(p), main_of(m), item, hs))

def Choice_ok(got: Maybe<&2, B.Chosen>, +parts: +List<B.Part>, +ms: +List<Mark>, +cells: +List<B.Cell>, +i: Nat, +set: Maybe<&2, M.Item>, +k: Kinds) -> Data:
  match got:
    case None{}:
      Unit
    case Some{B.Chosen{+item, +ss}}:
      M.Both(M.Yes(lets(set, item)), M.Yes(fair(ss, parts, ms, cells, i, set, k, item)))

def chosen_ok(yes: Bool, +item: M.Item, +ss: +List<B.Stat>, +parts: +List<B.Part>, +ms: +List<Mark>, +cells: +List<B.Cell>, +i: Nat, +set: Maybe<&2, M.Item>, +k: Kinds,
  ls: M.Yes(lets(set, item)), h: M.Yes(fair(ss, parts, ms, cells, i, set, k, item))) -> Choice_ok(B.chosen(yes, item, ss), parts, ms, cells, i, set, k):
  match yes:
    case True{}:
      (ls, h)
    case False{}:
      Unit{}

def try_ok(+ps: +List<B.Partner>, +parts: +List<B.Part>, +ms: +List<Mark>, +cells: +List<B.Cell>, +i: Nat, +item: M.Item, +set: Maybe<&2, M.Item>, +k: Kinds,
  +ls: M.Yes(lets(set, item)), +h: M.Yes(partners_ok(ps, parts, ms, i, set, k))) -> Choice_ok(B.try(ps, parts, cells, i, item), parts, ms, cells, i, set, k):
  chosen_ok(B.distinct(B.stats(ps, parts, cells, i, item), False{}, False{}), item, B.stats(ps, parts, cells, i, item), parts, ms, cells, i, set, k, ls,
    stats_fair(ps, parts, ms, cells, i, set, k, item, h))

def or_try_ok(got: Maybe<&2, B.Chosen>, -more: Unit -> Maybe<&2, B.Chosen>, +parts: +List<B.Part>, +ms: +List<Mark>, +cells: +List<B.Cell>, +i: Nat, +set: Maybe<&2, M.Item>, +k: Kinds,
  a: Choice_ok(got, parts, ms, cells, i, set, k), b: Choice_ok(more(Unit{}), parts, ms, cells, i, set, k)) -> Choice_ok(B.or_try(got, more), parts, ms, cells, i, set, k):
  match got:
    case Some{B.Chosen{+item, +ss}}:
      a
    case None{}:
      b

def item_self(item: M.Item) -> M.Yes(M.same_item(item, item)):
  match item:
    case M.Coal{}:
      {==}
    case M.Sand{}:
      {==}
    case M.Silicon{}:
      {==}

def choose_ok(set: Maybe<&2, M.Item>, +last: M.Item, +ps: +List<B.Partner>, +parts: +List<B.Part>, +ms: +List<Mark>, +cells: +List<B.Cell>, +i: Nat, +k: Kinds,
  +h: M.Yes(partners_ok(ps, parts, ms, i, set, k))) -> Choice_ok(B.choose(set, last, ps, parts, cells, i), parts, ms, cells, i, set, k):
  match set:
    case Some{+item}:
      try_ok(ps, parts, ms, cells, i, item, Some{item}, k, item_self(item), h)
    case None{}:
      or_try_ok(B.try(ps, parts, cells, i, B.after_item(last)), u =>
        B.or_try(B.try(ps, parts, cells, i, B.after_item(B.after_item(last))), v => B.try(ps, parts, cells, i, last)), parts, ms, cells, i, None{}, k,
        try_ok(ps, parts, ms, cells, i, B.after_item(last), None{}, k, {==}, h),
        or_try_ok(B.try(ps, parts, cells, i, B.after_item(B.after_item(last))), v => B.try(ps, parts, cells, i, last), parts, ms, cells, i, None{}, k,
          try_ok(ps, parts, ms, cells, i, B.after_item(B.after_item(last)), None{}, k, {==}, h),
          try_ok(ps, parts, ms, cells, i, last, None{}, k, {==}, h)))

def act_ok(got: Maybe<&2, B.Chosen>, +parts: +List<B.Part>, +ms: +List<Mark>, +t: B.Tick, +i: Nat, +p: B.Part, +m: Mark, +w: B.Work, +now: U32, +full: U32, +last: M.Item, +ps: +List<B.Partner>,
  +hw: M.Yes(sane(parts, ms, w)), +z: {mass_at(parts, ms, B.cells_of(w), i) == 0n : Nat}, +h: M.Yes(partners_ok(ps, parts, ms, i, set_of(p), main_of(m))),
  g: Choice_ok(got, parts, ms, B.cells_of(w), i, set_of(p), main_of(m))) ->
    Kept(parts, ms, i, p, m, w, 0n, B.act(got, now, full, last, ps, parts, t, i, w)):
  match got:
    case None{}:
      lift_idle(parts, ms, i, p, m, w, M.lower(now, full), last, ps, hw, h)
    case Some{B.Chosen{+item, +ss}}:
      (ls, fr) = g
      +so = B.sort(B.bump(ss), Nil{})
      +cs = B.cells_of(w)
      +hs = {sort_fair(B.bump(ss), Nil{}, parts, ms, cs, i, set_of(p), main_of(m), item, bump_fair(ss, parts, ms, cs, i, set_of(p), main_of(m), item, fr), {==}) :
        M.Yes(fair(so, parts, ms, cs, i, set_of(p), main_of(m), item))}
      move_ok(B.first_taker(so), B.last_giver(so), parts, ms, t, i, p, m, w, item, so, now, full, hw, z, ls, hs,
        taker_ok(so, parts, ms, cs, i, set_of(p), main_of(m), item, hs), giver_ok(so, parts, ms, cs, i, set_of(p), main_of(m), item, hs))

def lifter_update(few: Bool, wait: Bool, +parts: +List<B.Part>, +ms: +List<Mark>, +t: B.Tick, +i: Nat, +p: B.Part, +m: Mark, +w: B.Work, +timer: U32, +now: U32, +full: U32, +last: M.Item, +ps: +List<B.Partner>,
  +hw: M.Yes(sane(parts, ms, w)), +z: {mass_at(parts, ms, B.cells_of(w), i) == 0n : Nat}, +h: M.Yes(partners_ok(ps, parts, ms, i, set_of(p), main_of(m)))) ->
    Kept(parts, ms, i, p, m, w, 0n, B.lifting(few, wait, set_of(p), timer, now, full, last, ps, parts, t, i, w)):
  match few wait:
    case True{} x:
      lift_idle(parts, ms, i, p, m, w, timer, last, ps, hw, h)
    case False{} True{}:
      lift_idle(parts, ms, i, p, m, w, now, last, ps, hw, h)
    case False{} False{}:
      act_ok(B.choose(set_of(p), last, ps, parts, B.cells_of(w), i), parts, ms, t, i, p, m, w, now, full, last, ps, hw, z, h,
        choose_ok(set_of(p), last, ps, parts, ms, B.cells_of(w), i, main_of(m), h))

# ---- One update of any block ----

def flat_le(+p: B.Part, +m: Mark, +c: B.Cell) -> T.Le(Nat.mul(40n, silicons(m, c)), Nat.add(mass(p, m, c), pay(p, m))):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}}, [], [Nat.mul(40n, silicons(m, c)), when(useful(p, m) && timed(p), progress_of(c)), pay(p, m)], Unit{}, {==})

def update_ok(p: B.Part, +m: Mark, +c: B.Cell, +parts: +List<B.Part>, +ms: +List<Mark>, +t: B.Tick, +i: Nat, +w: B.Work, +hw: M.Yes(sane(parts, ms, w)),
  +hc: M.Yes(hold(parts, ms, i, p, m, c)), +sd: M.Yes(sends(parts, ms, i, p, m)),
  +z: {mass_at(parts, ms, B.cells_of(w), i) == mass(p, m, c) : Nat}) ->
    Kept(parts, ms, i, p, m, w, Nat.add(mass(p, m, c), pay(p, m)), B.update(Some{p}, c, parts, t, i, w)):
  match p:
    case B.Track{+q0, +q1, +q2, +q3, +q4}:
      match c:
        case B.Belt{+z0, +z1, +z2}:
          kept_more(parts, ms, i, B.Track{q0, q1, q2, q3, q4}, m, w, Nat.mul(40n, silicons(m, B.Belt{z0, z1, z2})), Nat.add(mass(B.Track{q0, q1, q2, q3, q4}, m, B.Belt{z0, z1, z2}), pay(B.Track{q0, q1, q2, q3, q4}, m)), B.update(Some{B.Track{q0, q1, q2, q3, q4}}, B.Belt{z0, z1, z2}, parts, t, i, w), flat_le(B.Track{q0, q1, q2, q3, q4}, m, B.Belt{z0, z1, z2}),
            roll_ok(z0, z2, q0, B.limit(q4, q3, B.cells_of(w)), parts, ms, t, i, q3, q2, B.Track{q0, q1, q2, q3, q4}, m, w, hw, {==}, hc, sd))
        case B.Smelt{+z0, +z1, +z2, +z3, +z4}:
          kept_same(parts, ms, i, B.Track{q0, q1, q2, q3, q4}, m, w, Nat.add(mass(B.Track{q0, q1, q2, q3, q4}, m, B.Smelt{z0, z1, z2, z3, z4}), pay(B.Track{q0, q1, q2, q3, q4}, m)), B.Smelt{z0, z1, z2, z3, z4}, hw, hc, A.le_add_r(mass(B.Track{q0, q1, q2, q3, q4}, m, B.Smelt{z0, z1, z2, z3, z4}), pay(B.Track{q0, q1, q2, q3, q4}, m)))
        case B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}:
          kept_same(parts, ms, i, B.Track{q0, q1, q2, q3, q4}, m, w, Nat.add(mass(B.Track{q0, q1, q2, q3, q4}, m, B.Held{z0, z1, z2, z3, z4, z5, z6}), pay(B.Track{q0, q1, q2, q3, q4}, m)), B.Held{z0, z1, z2, z3, z4, z5, z6}, hw, hc, A.le_add_r(mass(B.Track{q0, q1, q2, q3, q4}, m, B.Held{z0, z1, z2, z3, z4, z5, z6}), pay(B.Track{q0, q1, q2, q3, q4}, m)))
        case B.Lanes{+z0, +z1, +z2, +z3, +z4}:
          kept_same(parts, ms, i, B.Track{q0, q1, q2, q3, q4}, m, w, Nat.add(mass(B.Track{q0, q1, q2, q3, q4}, m, B.Lanes{z0, z1, z2, z3, z4}), pay(B.Track{q0, q1, q2, q3, q4}, m)), B.Lanes{z0, z1, z2, z3, z4}, hw, hc, A.le_add_r(mass(B.Track{q0, q1, q2, q3, q4}, m, B.Lanes{z0, z1, z2, z3, z4}), pay(B.Track{q0, q1, q2, q3, q4}, m)))
        case B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}:
          kept_same(parts, ms, i, B.Track{q0, q1, q2, q3, q4}, m, w, Nat.add(mass(B.Track{q0, q1, q2, q3, q4}, m, B.Stock{z0, z1, z2, z3, z4, z5, z6, z7}), pay(B.Track{q0, q1, q2, q3, q4}, m)), B.Stock{z0, z1, z2, z3, z4, z5, z6, z7}, hw, hc, A.le_add_r(mass(B.Track{q0, q1, q2, q3, q4}, m, B.Stock{z0, z1, z2, z3, z4, z5, z6, z7}), pay(B.Track{q0, q1, q2, q3, q4}, m)))
        case B.Flips{+z0, +z1, +z2, +z3}:
          kept_same(parts, ms, i, B.Track{q0, q1, q2, q3, q4}, m, w, Nat.add(mass(B.Track{q0, q1, q2, q3, q4}, m, B.Flips{z0, z1, z2, z3}), pay(B.Track{q0, q1, q2, q3, q4}, m)), B.Flips{z0, z1, z2, z3}, hw, hc, A.le_add_r(mass(B.Track{q0, q1, q2, q3, q4}, m, B.Flips{z0, z1, z2, z3}), pay(B.Track{q0, q1, q2, q3, q4}, m)))
        case B.Lift{+z0, +z1, +z2}:
          kept_same(parts, ms, i, B.Track{q0, q1, q2, q3, q4}, m, w, Nat.add(mass(B.Track{q0, q1, q2, q3, q4}, m, B.Lift{z0, z1, z2}), pay(B.Track{q0, q1, q2, q3, q4}, m)), B.Lift{z0, z1, z2}, hw, hc, A.le_add_r(mass(B.Track{q0, q1, q2, q3, q4}, m, B.Lift{z0, z1, z2}), pay(B.Track{q0, q1, q2, q3, q4}, m)))
        case B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}:
          kept_same(parts, ms, i, B.Track{q0, q1, q2, q3, q4}, m, w, Nat.add(mass(B.Track{q0, q1, q2, q3, q4}, m, B.Tray{z0, z1, z2, z3, z4, z5}), pay(B.Track{q0, q1, q2, q3, q4}, m)), B.Tray{z0, z1, z2, z3, z4, z5}, hw, hc, A.le_add_r(mass(B.Track{q0, q1, q2, q3, q4}, m, B.Tray{z0, z1, z2, z3, z4, z5}), pay(B.Track{q0, q1, q2, q3, q4}, m)))
        case B.Still{}:
          kept_same(parts, ms, i, B.Track{q0, q1, q2, q3, q4}, m, w, Nat.add(mass(B.Track{q0, q1, q2, q3, q4}, m, B.Still{}), pay(B.Track{q0, q1, q2, q3, q4}, m)), B.Still{}, hw, hc, A.le_add_r(mass(B.Track{q0, q1, q2, q3, q4}, m, B.Still{}), pay(B.Track{q0, q1, q2, q3, q4}, m)))
    case B.Oven{+q0, +q1, +q2, +q3}:
      match c:
        case B.Belt{+z0, +z1, +z2}:
          kept_same(parts, ms, i, B.Oven{q0, q1, q2, q3}, m, w, Nat.add(mass(B.Oven{q0, q1, q2, q3}, m, B.Belt{z0, z1, z2}), pay(B.Oven{q0, q1, q2, q3}, m)), B.Belt{z0, z1, z2}, hw, hc, A.le_add_r(mass(B.Oven{q0, q1, q2, q3}, m, B.Belt{z0, z1, z2}), pay(B.Oven{q0, q1, q2, q3}, m)))
        case B.Smelt{+z0, +z1, +z2, +z3, +z4}:
          oven_update(parts, ms, t, i, q0, q1, q2, q3, m, w, z0, z1, z2, z3, z4, hw, hc, sd)
        case B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}:
          kept_same(parts, ms, i, B.Oven{q0, q1, q2, q3}, m, w, Nat.add(mass(B.Oven{q0, q1, q2, q3}, m, B.Held{z0, z1, z2, z3, z4, z5, z6}), pay(B.Oven{q0, q1, q2, q3}, m)), B.Held{z0, z1, z2, z3, z4, z5, z6}, hw, hc, A.le_add_r(mass(B.Oven{q0, q1, q2, q3}, m, B.Held{z0, z1, z2, z3, z4, z5, z6}), pay(B.Oven{q0, q1, q2, q3}, m)))
        case B.Lanes{+z0, +z1, +z2, +z3, +z4}:
          kept_same(parts, ms, i, B.Oven{q0, q1, q2, q3}, m, w, Nat.add(mass(B.Oven{q0, q1, q2, q3}, m, B.Lanes{z0, z1, z2, z3, z4}), pay(B.Oven{q0, q1, q2, q3}, m)), B.Lanes{z0, z1, z2, z3, z4}, hw, hc, A.le_add_r(mass(B.Oven{q0, q1, q2, q3}, m, B.Lanes{z0, z1, z2, z3, z4}), pay(B.Oven{q0, q1, q2, q3}, m)))
        case B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}:
          kept_same(parts, ms, i, B.Oven{q0, q1, q2, q3}, m, w, Nat.add(mass(B.Oven{q0, q1, q2, q3}, m, B.Stock{z0, z1, z2, z3, z4, z5, z6, z7}), pay(B.Oven{q0, q1, q2, q3}, m)), B.Stock{z0, z1, z2, z3, z4, z5, z6, z7}, hw, hc, A.le_add_r(mass(B.Oven{q0, q1, q2, q3}, m, B.Stock{z0, z1, z2, z3, z4, z5, z6, z7}), pay(B.Oven{q0, q1, q2, q3}, m)))
        case B.Flips{+z0, +z1, +z2, +z3}:
          kept_same(parts, ms, i, B.Oven{q0, q1, q2, q3}, m, w, Nat.add(mass(B.Oven{q0, q1, q2, q3}, m, B.Flips{z0, z1, z2, z3}), pay(B.Oven{q0, q1, q2, q3}, m)), B.Flips{z0, z1, z2, z3}, hw, hc, A.le_add_r(mass(B.Oven{q0, q1, q2, q3}, m, B.Flips{z0, z1, z2, z3}), pay(B.Oven{q0, q1, q2, q3}, m)))
        case B.Lift{+z0, +z1, +z2}:
          kept_same(parts, ms, i, B.Oven{q0, q1, q2, q3}, m, w, Nat.add(mass(B.Oven{q0, q1, q2, q3}, m, B.Lift{z0, z1, z2}), pay(B.Oven{q0, q1, q2, q3}, m)), B.Lift{z0, z1, z2}, hw, hc, A.le_add_r(mass(B.Oven{q0, q1, q2, q3}, m, B.Lift{z0, z1, z2}), pay(B.Oven{q0, q1, q2, q3}, m)))
        case B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}:
          kept_same(parts, ms, i, B.Oven{q0, q1, q2, q3}, m, w, Nat.add(mass(B.Oven{q0, q1, q2, q3}, m, B.Tray{z0, z1, z2, z3, z4, z5}), pay(B.Oven{q0, q1, q2, q3}, m)), B.Tray{z0, z1, z2, z3, z4, z5}, hw, hc, A.le_add_r(mass(B.Oven{q0, q1, q2, q3}, m, B.Tray{z0, z1, z2, z3, z4, z5}), pay(B.Oven{q0, q1, q2, q3}, m)))
        case B.Still{}:
          kept_same(parts, ms, i, B.Oven{q0, q1, q2, q3}, m, w, Nat.add(mass(B.Oven{q0, q1, q2, q3}, m, B.Still{}), pay(B.Oven{q0, q1, q2, q3}, m)), B.Still{}, hw, hc, A.le_add_r(mass(B.Oven{q0, q1, q2, q3}, m, B.Still{}), pay(B.Oven{q0, q1, q2, q3}, m)))
    case B.Hub{+q0}:
      match c:
        case B.Belt{+z0, +z1, +z2}:
          kept_same(parts, ms, i, B.Hub{q0}, m, w, Nat.add(mass(B.Hub{q0}, m, B.Belt{z0, z1, z2}), pay(B.Hub{q0}, m)), B.Belt{z0, z1, z2}, hw, hc, A.le_add_r(mass(B.Hub{q0}, m, B.Belt{z0, z1, z2}), pay(B.Hub{q0}, m)))
        case B.Smelt{+z0, +z1, +z2, +z3, +z4}:
          kept_same(parts, ms, i, B.Hub{q0}, m, w, Nat.add(mass(B.Hub{q0}, m, B.Smelt{z0, z1, z2, z3, z4}), pay(B.Hub{q0}, m)), B.Smelt{z0, z1, z2, z3, z4}, hw, hc, A.le_add_r(mass(B.Hub{q0}, m, B.Smelt{z0, z1, z2, z3, z4}), pay(B.Hub{q0}, m)))
        case B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}:
          kept_more(parts, ms, i, B.Hub{q0}, m, w, Nat.mul(40n, silicons(m, B.Held{z0, z1, z2, z3, z4, z5, z6})), Nat.add(mass(B.Hub{q0}, m, B.Held{z0, z1, z2, z3, z4, z5, z6}), pay(B.Hub{q0}, m)), B.update(Some{B.Hub{q0}}, B.Held{z0, z1, z2, z3, z4, z5, z6}, parts, t, i, w), flat_le(B.Hub{q0}, m, B.Held{z0, z1, z2, z3, z4, z5, z6}),
            hub_update(z0, parts, ms, t, i, B.Hub{q0}, m, z1, z2, z3, z4, z5, z6, q0, w, hw, hc, sd))
        case B.Lanes{+z0, +z1, +z2, +z3, +z4}:
          kept_same(parts, ms, i, B.Hub{q0}, m, w, Nat.add(mass(B.Hub{q0}, m, B.Lanes{z0, z1, z2, z3, z4}), pay(B.Hub{q0}, m)), B.Lanes{z0, z1, z2, z3, z4}, hw, hc, A.le_add_r(mass(B.Hub{q0}, m, B.Lanes{z0, z1, z2, z3, z4}), pay(B.Hub{q0}, m)))
        case B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}:
          kept_same(parts, ms, i, B.Hub{q0}, m, w, Nat.add(mass(B.Hub{q0}, m, B.Stock{z0, z1, z2, z3, z4, z5, z6, z7}), pay(B.Hub{q0}, m)), B.Stock{z0, z1, z2, z3, z4, z5, z6, z7}, hw, hc, A.le_add_r(mass(B.Hub{q0}, m, B.Stock{z0, z1, z2, z3, z4, z5, z6, z7}), pay(B.Hub{q0}, m)))
        case B.Flips{+z0, +z1, +z2, +z3}:
          kept_same(parts, ms, i, B.Hub{q0}, m, w, Nat.add(mass(B.Hub{q0}, m, B.Flips{z0, z1, z2, z3}), pay(B.Hub{q0}, m)), B.Flips{z0, z1, z2, z3}, hw, hc, A.le_add_r(mass(B.Hub{q0}, m, B.Flips{z0, z1, z2, z3}), pay(B.Hub{q0}, m)))
        case B.Lift{+z0, +z1, +z2}:
          kept_same(parts, ms, i, B.Hub{q0}, m, w, Nat.add(mass(B.Hub{q0}, m, B.Lift{z0, z1, z2}), pay(B.Hub{q0}, m)), B.Lift{z0, z1, z2}, hw, hc, A.le_add_r(mass(B.Hub{q0}, m, B.Lift{z0, z1, z2}), pay(B.Hub{q0}, m)))
        case B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}:
          kept_same(parts, ms, i, B.Hub{q0}, m, w, Nat.add(mass(B.Hub{q0}, m, B.Tray{z0, z1, z2, z3, z4, z5}), pay(B.Hub{q0}, m)), B.Tray{z0, z1, z2, z3, z4, z5}, hw, hc, A.le_add_r(mass(B.Hub{q0}, m, B.Tray{z0, z1, z2, z3, z4, z5}), pay(B.Hub{q0}, m)))
        case B.Still{}:
          kept_same(parts, ms, i, B.Hub{q0}, m, w, Nat.add(mass(B.Hub{q0}, m, B.Still{}), pay(B.Hub{q0}, m)), B.Still{}, hw, hc, A.le_add_r(mass(B.Hub{q0}, m, B.Still{}), pay(B.Hub{q0}, m)))
    case B.Cross{+q0}:
      match c:
        case B.Belt{+z0, +z1, +z2}:
          kept_same(parts, ms, i, B.Cross{q0}, m, w, Nat.add(mass(B.Cross{q0}, m, B.Belt{z0, z1, z2}), pay(B.Cross{q0}, m)), B.Belt{z0, z1, z2}, hw, hc, A.le_add_r(mass(B.Cross{q0}, m, B.Belt{z0, z1, z2}), pay(B.Cross{q0}, m)))
        case B.Smelt{+z0, +z1, +z2, +z3, +z4}:
          kept_same(parts, ms, i, B.Cross{q0}, m, w, Nat.add(mass(B.Cross{q0}, m, B.Smelt{z0, z1, z2, z3, z4}), pay(B.Cross{q0}, m)), B.Smelt{z0, z1, z2, z3, z4}, hw, hc, A.le_add_r(mass(B.Cross{q0}, m, B.Smelt{z0, z1, z2, z3, z4}), pay(B.Cross{q0}, m)))
        case B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}:
          kept_same(parts, ms, i, B.Cross{q0}, m, w, Nat.add(mass(B.Cross{q0}, m, B.Held{z0, z1, z2, z3, z4, z5, z6}), pay(B.Cross{q0}, m)), B.Held{z0, z1, z2, z3, z4, z5, z6}, hw, hc, A.le_add_r(mass(B.Cross{q0}, m, B.Held{z0, z1, z2, z3, z4, z5, z6}), pay(B.Cross{q0}, m)))
        case B.Lanes{+z0, +z1, +z2, +z3, +z4}:
          kept_more(parts, ms, i, B.Cross{q0}, m, w, Nat.mul(40n, silicons(m, B.Lanes{z0, z1, z2, z3, z4})), Nat.add(mass(B.Cross{q0}, m, B.Lanes{z0, z1, z2, z3, z4}), pay(B.Cross{q0}, m)), B.update(Some{B.Cross{q0}}, B.Lanes{z0, z1, z2, z3, z4}, parts, t, i, w), flat_le(B.Cross{q0}, m, B.Lanes{z0, z1, z2, z3, z4}),
            cross_update(parts, ms, t, i, B.Cross{q0}, m, q0, w, hw, z1, z2, z3, z4, hc, sd))
        case B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}:
          kept_same(parts, ms, i, B.Cross{q0}, m, w, Nat.add(mass(B.Cross{q0}, m, B.Stock{z0, z1, z2, z3, z4, z5, z6, z7}), pay(B.Cross{q0}, m)), B.Stock{z0, z1, z2, z3, z4, z5, z6, z7}, hw, hc, A.le_add_r(mass(B.Cross{q0}, m, B.Stock{z0, z1, z2, z3, z4, z5, z6, z7}), pay(B.Cross{q0}, m)))
        case B.Flips{+z0, +z1, +z2, +z3}:
          kept_same(parts, ms, i, B.Cross{q0}, m, w, Nat.add(mass(B.Cross{q0}, m, B.Flips{z0, z1, z2, z3}), pay(B.Cross{q0}, m)), B.Flips{z0, z1, z2, z3}, hw, hc, A.le_add_r(mass(B.Cross{q0}, m, B.Flips{z0, z1, z2, z3}), pay(B.Cross{q0}, m)))
        case B.Lift{+z0, +z1, +z2}:
          kept_same(parts, ms, i, B.Cross{q0}, m, w, Nat.add(mass(B.Cross{q0}, m, B.Lift{z0, z1, z2}), pay(B.Cross{q0}, m)), B.Lift{z0, z1, z2}, hw, hc, A.le_add_r(mass(B.Cross{q0}, m, B.Lift{z0, z1, z2}), pay(B.Cross{q0}, m)))
        case B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}:
          kept_same(parts, ms, i, B.Cross{q0}, m, w, Nat.add(mass(B.Cross{q0}, m, B.Tray{z0, z1, z2, z3, z4, z5}), pay(B.Cross{q0}, m)), B.Tray{z0, z1, z2, z3, z4, z5}, hw, hc, A.le_add_r(mass(B.Cross{q0}, m, B.Tray{z0, z1, z2, z3, z4, z5}), pay(B.Cross{q0}, m)))
        case B.Still{}:
          kept_same(parts, ms, i, B.Cross{q0}, m, w, Nat.add(mass(B.Cross{q0}, m, B.Still{}), pay(B.Cross{q0}, m)), B.Still{}, hw, hc, A.le_add_r(mass(B.Cross{q0}, m, B.Still{}), pay(B.Cross{q0}, m)))
    case B.Span{+q0, +q1, +q2, +q3, +q4}:
      match c:
        case B.Belt{+z0, +z1, +z2}:
          kept_same(parts, ms, i, B.Span{q0, q1, q2, q3, q4}, m, w, Nat.add(mass(B.Span{q0, q1, q2, q3, q4}, m, B.Belt{z0, z1, z2}), pay(B.Span{q0, q1, q2, q3, q4}, m)), B.Belt{z0, z1, z2}, hw, hc, A.le_add_r(mass(B.Span{q0, q1, q2, q3, q4}, m, B.Belt{z0, z1, z2}), pay(B.Span{q0, q1, q2, q3, q4}, m)))
        case B.Smelt{+z0, +z1, +z2, +z3, +z4}:
          kept_same(parts, ms, i, B.Span{q0, q1, q2, q3, q4}, m, w, Nat.add(mass(B.Span{q0, q1, q2, q3, q4}, m, B.Smelt{z0, z1, z2, z3, z4}), pay(B.Span{q0, q1, q2, q3, q4}, m)), B.Smelt{z0, z1, z2, z3, z4}, hw, hc, A.le_add_r(mass(B.Span{q0, q1, q2, q3, q4}, m, B.Smelt{z0, z1, z2, z3, z4}), pay(B.Span{q0, q1, q2, q3, q4}, m)))
        case B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}:
          kept_same(parts, ms, i, B.Span{q0, q1, q2, q3, q4}, m, w, Nat.add(mass(B.Span{q0, q1, q2, q3, q4}, m, B.Held{z0, z1, z2, z3, z4, z5, z6}), pay(B.Span{q0, q1, q2, q3, q4}, m)), B.Held{z0, z1, z2, z3, z4, z5, z6}, hw, hc, A.le_add_r(mass(B.Span{q0, q1, q2, q3, q4}, m, B.Held{z0, z1, z2, z3, z4, z5, z6}), pay(B.Span{q0, q1, q2, q3, q4}, m)))
        case B.Lanes{+z0, +z1, +z2, +z3, +z4}:
          kept_same(parts, ms, i, B.Span{q0, q1, q2, q3, q4}, m, w, Nat.add(mass(B.Span{q0, q1, q2, q3, q4}, m, B.Lanes{z0, z1, z2, z3, z4}), pay(B.Span{q0, q1, q2, q3, q4}, m)), B.Lanes{z0, z1, z2, z3, z4}, hw, hc, A.le_add_r(mass(B.Span{q0, q1, q2, q3, q4}, m, B.Lanes{z0, z1, z2, z3, z4}), pay(B.Span{q0, q1, q2, q3, q4}, m)))
        case B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}:
          kept_more(parts, ms, i, B.Span{q0, q1, q2, q3, q4}, m, w, Nat.mul(40n, silicons(m, B.Stock{z0, z1, z2, z3, z4, z5, z6, z7})), Nat.add(mass(B.Span{q0, q1, q2, q3, q4}, m, B.Stock{z0, z1, z2, z3, z4, z5, z6, z7}), pay(B.Span{q0, q1, q2, q3, q4}, m)), B.update(Some{B.Span{q0, q1, q2, q3, q4}}, B.Stock{z0, z1, z2, z3, z4, z5, z6, z7}, parts, t, i, w), flat_le(B.Span{q0, q1, q2, q3, q4}, m, B.Stock{z0, z1, z2, z3, z4, z5, z6, z7}),
            span_update(q2, q0, q1, q3, q4, parts, ms, t, i, B.Span{q0, q1, q2, q3, q4}, m, w, z0, z1, z2, z3, z4, z5, z6, z7, hw, M.left(store_ok(main_of(m), z1, z0, z2), queue_ok(main_of(m), z5), hc), M.right(store_ok(main_of(m), z1, z0, z2), queue_ok(main_of(m), z5), hc), sd))
        case B.Flips{+z0, +z1, +z2, +z3}:
          kept_same(parts, ms, i, B.Span{q0, q1, q2, q3, q4}, m, w, Nat.add(mass(B.Span{q0, q1, q2, q3, q4}, m, B.Flips{z0, z1, z2, z3}), pay(B.Span{q0, q1, q2, q3, q4}, m)), B.Flips{z0, z1, z2, z3}, hw, hc, A.le_add_r(mass(B.Span{q0, q1, q2, q3, q4}, m, B.Flips{z0, z1, z2, z3}), pay(B.Span{q0, q1, q2, q3, q4}, m)))
        case B.Lift{+z0, +z1, +z2}:
          kept_same(parts, ms, i, B.Span{q0, q1, q2, q3, q4}, m, w, Nat.add(mass(B.Span{q0, q1, q2, q3, q4}, m, B.Lift{z0, z1, z2}), pay(B.Span{q0, q1, q2, q3, q4}, m)), B.Lift{z0, z1, z2}, hw, hc, A.le_add_r(mass(B.Span{q0, q1, q2, q3, q4}, m, B.Lift{z0, z1, z2}), pay(B.Span{q0, q1, q2, q3, q4}, m)))
        case B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}:
          kept_same(parts, ms, i, B.Span{q0, q1, q2, q3, q4}, m, w, Nat.add(mass(B.Span{q0, q1, q2, q3, q4}, m, B.Tray{z0, z1, z2, z3, z4, z5}), pay(B.Span{q0, q1, q2, q3, q4}, m)), B.Tray{z0, z1, z2, z3, z4, z5}, hw, hc, A.le_add_r(mass(B.Span{q0, q1, q2, q3, q4}, m, B.Tray{z0, z1, z2, z3, z4, z5}), pay(B.Span{q0, q1, q2, q3, q4}, m)))
        case B.Still{}:
          kept_same(parts, ms, i, B.Span{q0, q1, q2, q3, q4}, m, w, Nat.add(mass(B.Span{q0, q1, q2, q3, q4}, m, B.Still{}), pay(B.Span{q0, q1, q2, q3, q4}, m)), B.Still{}, hw, hc, A.le_add_r(mass(B.Span{q0, q1, q2, q3, q4}, m, B.Still{}), pay(B.Span{q0, q1, q2, q3, q4}, m)))
    case B.Gate{+q0, +q1, +q2}:
      kept_same(parts, ms, i, B.Gate{q0, q1, q2}, m, w, Nat.add(mass(B.Gate{q0, q1, q2}, m, c), pay(B.Gate{q0, q1, q2}, m)), c, hw, hc, A.le_add_r(mass(B.Gate{q0, q1, q2}, m, c), pay(B.Gate{q0, q1, q2}, m)))
    case B.Lifter{+q0, +q1, +q2}:
      match c:
        case B.Belt{+z0, +z1, +z2}:
          kept_same(parts, ms, i, B.Lifter{q0, q1, q2}, m, w, Nat.add(mass(B.Lifter{q0, q1, q2}, m, B.Belt{z0, z1, z2}), pay(B.Lifter{q0, q1, q2}, m)), B.Belt{z0, z1, z2}, hw, hc, A.le_add_r(mass(B.Lifter{q0, q1, q2}, m, B.Belt{z0, z1, z2}), pay(B.Lifter{q0, q1, q2}, m)))
        case B.Smelt{+z0, +z1, +z2, +z3, +z4}:
          kept_same(parts, ms, i, B.Lifter{q0, q1, q2}, m, w, Nat.add(mass(B.Lifter{q0, q1, q2}, m, B.Smelt{z0, z1, z2, z3, z4}), pay(B.Lifter{q0, q1, q2}, m)), B.Smelt{z0, z1, z2, z3, z4}, hw, hc, A.le_add_r(mass(B.Lifter{q0, q1, q2}, m, B.Smelt{z0, z1, z2, z3, z4}), pay(B.Lifter{q0, q1, q2}, m)))
        case B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}:
          kept_same(parts, ms, i, B.Lifter{q0, q1, q2}, m, w, Nat.add(mass(B.Lifter{q0, q1, q2}, m, B.Held{z0, z1, z2, z3, z4, z5, z6}), pay(B.Lifter{q0, q1, q2}, m)), B.Held{z0, z1, z2, z3, z4, z5, z6}, hw, hc, A.le_add_r(mass(B.Lifter{q0, q1, q2}, m, B.Held{z0, z1, z2, z3, z4, z5, z6}), pay(B.Lifter{q0, q1, q2}, m)))
        case B.Lanes{+z0, +z1, +z2, +z3, +z4}:
          kept_same(parts, ms, i, B.Lifter{q0, q1, q2}, m, w, Nat.add(mass(B.Lifter{q0, q1, q2}, m, B.Lanes{z0, z1, z2, z3, z4}), pay(B.Lifter{q0, q1, q2}, m)), B.Lanes{z0, z1, z2, z3, z4}, hw, hc, A.le_add_r(mass(B.Lifter{q0, q1, q2}, m, B.Lanes{z0, z1, z2, z3, z4}), pay(B.Lifter{q0, q1, q2}, m)))
        case B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}:
          kept_same(parts, ms, i, B.Lifter{q0, q1, q2}, m, w, Nat.add(mass(B.Lifter{q0, q1, q2}, m, B.Stock{z0, z1, z2, z3, z4, z5, z6, z7}), pay(B.Lifter{q0, q1, q2}, m)), B.Stock{z0, z1, z2, z3, z4, z5, z6, z7}, hw, hc, A.le_add_r(mass(B.Lifter{q0, q1, q2}, m, B.Stock{z0, z1, z2, z3, z4, z5, z6, z7}), pay(B.Lifter{q0, q1, q2}, m)))
        case B.Flips{+z0, +z1, +z2, +z3}:
          kept_same(parts, ms, i, B.Lifter{q0, q1, q2}, m, w, Nat.add(mass(B.Lifter{q0, q1, q2}, m, B.Flips{z0, z1, z2, z3}), pay(B.Lifter{q0, q1, q2}, m)), B.Flips{z0, z1, z2, z3}, hw, hc, A.le_add_r(mass(B.Lifter{q0, q1, q2}, m, B.Flips{z0, z1, z2, z3}), pay(B.Lifter{q0, q1, q2}, m)))
        case B.Lift{+z0, +z1, +z2}:
          kept_more(parts, ms, i, B.Lifter{q0, q1, q2}, m, w, 0n, Nat.add(mass(B.Lifter{q0, q1, q2}, m, B.Lift{z0, z1, z2}), pay(B.Lifter{q0, q1, q2}, m)), B.update(Some{B.Lifter{q0, q1, q2}}, B.Lift{z0, z1, z2}, parts, t, i, w), A.zero_le(Nat.add(mass(B.Lifter{q0, q1, q2}, m, B.Lift{z0, z1, z2}), pay(B.Lifter{q0, q1, q2}, m))),
            lifter_update(Nat.is_lt(List.length(&2, B.Partner, z2), 2n), U32.is_lt((z0 + q1 : U32), q2), parts, ms, t, i, B.Lifter{q0, q1, q2}, m, w, z0, (z0 + q1 : U32), q2, z1, z2, hw, Equal.trans(Nat, mass_at(parts, ms, B.cells_of(w), i), mass(B.Lifter{q0, q1, q2}, m, B.Lift{z0, z1, z2}), 0n, z, lift_mass(B.Lifter{q0, q1, q2}, m, z0, z1, z2)), hc))
        case B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}:
          kept_same(parts, ms, i, B.Lifter{q0, q1, q2}, m, w, Nat.add(mass(B.Lifter{q0, q1, q2}, m, B.Tray{z0, z1, z2, z3, z4, z5}), pay(B.Lifter{q0, q1, q2}, m)), B.Tray{z0, z1, z2, z3, z4, z5}, hw, hc, A.le_add_r(mass(B.Lifter{q0, q1, q2}, m, B.Tray{z0, z1, z2, z3, z4, z5}), pay(B.Lifter{q0, q1, q2}, m)))
        case B.Still{}:
          kept_same(parts, ms, i, B.Lifter{q0, q1, q2}, m, w, Nat.add(mass(B.Lifter{q0, q1, q2}, m, B.Still{}), pay(B.Lifter{q0, q1, q2}, m)), B.Still{}, hw, hc, A.le_add_r(mass(B.Lifter{q0, q1, q2}, m, B.Still{}), pay(B.Lifter{q0, q1, q2}, m)))
    case B.Stack{+q0, +q1, +q2}:
      match c:
        case B.Belt{+z0, +z1, +z2}:
          kept_same(parts, ms, i, B.Stack{q0, q1, q2}, m, w, Nat.add(mass(B.Stack{q0, q1, q2}, m, B.Belt{z0, z1, z2}), pay(B.Stack{q0, q1, q2}, m)), B.Belt{z0, z1, z2}, hw, hc, A.le_add_r(mass(B.Stack{q0, q1, q2}, m, B.Belt{z0, z1, z2}), pay(B.Stack{q0, q1, q2}, m)))
        case B.Smelt{+z0, +z1, +z2, +z3, +z4}:
          kept_same(parts, ms, i, B.Stack{q0, q1, q2}, m, w, Nat.add(mass(B.Stack{q0, q1, q2}, m, B.Smelt{z0, z1, z2, z3, z4}), pay(B.Stack{q0, q1, q2}, m)), B.Smelt{z0, z1, z2, z3, z4}, hw, hc, A.le_add_r(mass(B.Stack{q0, q1, q2}, m, B.Smelt{z0, z1, z2, z3, z4}), pay(B.Stack{q0, q1, q2}, m)))
        case B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}:
          kept_same(parts, ms, i, B.Stack{q0, q1, q2}, m, w, Nat.add(mass(B.Stack{q0, q1, q2}, m, B.Held{z0, z1, z2, z3, z4, z5, z6}), pay(B.Stack{q0, q1, q2}, m)), B.Held{z0, z1, z2, z3, z4, z5, z6}, hw, hc, A.le_add_r(mass(B.Stack{q0, q1, q2}, m, B.Held{z0, z1, z2, z3, z4, z5, z6}), pay(B.Stack{q0, q1, q2}, m)))
        case B.Lanes{+z0, +z1, +z2, +z3, +z4}:
          kept_same(parts, ms, i, B.Stack{q0, q1, q2}, m, w, Nat.add(mass(B.Stack{q0, q1, q2}, m, B.Lanes{z0, z1, z2, z3, z4}), pay(B.Stack{q0, q1, q2}, m)), B.Lanes{z0, z1, z2, z3, z4}, hw, hc, A.le_add_r(mass(B.Stack{q0, q1, q2}, m, B.Lanes{z0, z1, z2, z3, z4}), pay(B.Stack{q0, q1, q2}, m)))
        case B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}:
          kept_same(parts, ms, i, B.Stack{q0, q1, q2}, m, w, Nat.add(mass(B.Stack{q0, q1, q2}, m, B.Stock{z0, z1, z2, z3, z4, z5, z6, z7}), pay(B.Stack{q0, q1, q2}, m)), B.Stock{z0, z1, z2, z3, z4, z5, z6, z7}, hw, hc, A.le_add_r(mass(B.Stack{q0, q1, q2}, m, B.Stock{z0, z1, z2, z3, z4, z5, z6, z7}), pay(B.Stack{q0, q1, q2}, m)))
        case B.Flips{+z0, +z1, +z2, +z3}:
          kept_same(parts, ms, i, B.Stack{q0, q1, q2}, m, w, Nat.add(mass(B.Stack{q0, q1, q2}, m, B.Flips{z0, z1, z2, z3}), pay(B.Stack{q0, q1, q2}, m)), B.Flips{z0, z1, z2, z3}, hw, hc, A.le_add_r(mass(B.Stack{q0, q1, q2}, m, B.Flips{z0, z1, z2, z3}), pay(B.Stack{q0, q1, q2}, m)))
        case B.Lift{+z0, +z1, +z2}:
          kept_same(parts, ms, i, B.Stack{q0, q1, q2}, m, w, Nat.add(mass(B.Stack{q0, q1, q2}, m, B.Lift{z0, z1, z2}), pay(B.Stack{q0, q1, q2}, m)), B.Lift{z0, z1, z2}, hw, hc, A.le_add_r(mass(B.Stack{q0, q1, q2}, m, B.Lift{z0, z1, z2}), pay(B.Stack{q0, q1, q2}, m)))
        case B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}:
          kept_more(parts, ms, i, B.Stack{q0, q1, q2}, m, w, Nat.mul(40n, silicons(m, B.Tray{z0, z1, z2, z3, z4, z5})), Nat.add(mass(B.Stack{q0, q1, q2}, m, B.Tray{z0, z1, z2, z3, z4, z5}), pay(B.Stack{q0, q1, q2}, m)), B.update(Some{B.Stack{q0, q1, q2}}, B.Tray{z0, z1, z2, z3, z4, z5}, parts, t, i, w), flat_le(B.Stack{q0, q1, q2}, m, B.Tray{z0, z1, z2, z3, z4, z5}),
            stack_update(z2 && Nat.is_eq(Nat.sub(z3, 1n), 0n), q0, q1, q2, parts, ms, t, i, B.Stack{q0, q1, q2}, m, w, z0, z1, z2, Nat.sub(z3, 1n), Nat.sub(z4, 1n), z5, hw, hc, sd))
        case B.Still{}:
          kept_same(parts, ms, i, B.Stack{q0, q1, q2}, m, w, Nat.add(mass(B.Stack{q0, q1, q2}, m, B.Still{}), pay(B.Stack{q0, q1, q2}, m)), B.Still{}, hw, hc, A.le_add_r(mass(B.Stack{q0, q1, q2}, m, B.Still{}), pay(B.Stack{q0, q1, q2}, m)))
    case B.Sink{}:
      kept_same(parts, ms, i, B.Sink{}, m, w, Nat.add(mass(B.Sink{}, m, c), pay(B.Sink{}, m)), c, hw, hc, A.le_add_r(mass(B.Sink{}, m, c), pay(B.Sink{}, m)))
    case B.Fixed{}:
      kept_same(parts, ms, i, B.Fixed{}, m, w, Nat.add(mass(B.Fixed{}, m, c), pay(B.Fixed{}, m)), c, hw, hc, A.le_add_r(mass(B.Fixed{}, m, c), pay(B.Fixed{}, m)))

# ---- One tick ----

def due_at(+parts: +List<B.Part>, +ms: +List<Mark>, +i: Nat) -> Nat:
  due_of(List.get(&2, B.Part, parts, i), List.get(&2, Mark, ms, i))

# From w to u, with one more update of b.
def Turn(+parts: +List<B.Part>, +ms: +List<Mark>, +w: B.Work, +b: Nat, +u: B.Work) -> Data:
  M.Both(M.Yes(sane(parts, ms, u)), M.Both(T.Le(energy(parts, ms, None{}, u), Nat.add(energy(parts, ms, None{}, w), b)),
    T.Le(owing(parts, ms, u), Nat.add(owing(parts, ms, w), b))))

def tally_rev(xs: +List<Nat>, +acc: +List<Nat>, +parts: +List<B.Part>, +ms: +List<Mark>) ->
    {tally(List.reverse.go(&2, Nat, xs, acc), parts, ms) == Nat.add(tally(xs, parts, ms), tally(acc, parts, ms)) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      +a = due_at(parts, ms, x)
      %Equal.sym(Nat, Nat.add(Nat.add(a, tally(r, parts, ms)), tally(acc, parts, ms)), Nat.add(tally(r, parts, ms), Nat.add(a, tally(acc, parts, ms))),
        Equal.trans(Nat, Nat.add(Nat.add(a, tally(r, parts, ms)), tally(acc, parts, ms)), Nat.add(a, Nat.add(tally(r, parts, ms), tally(acc, parts, ms))),
          Nat.add(tally(r, parts, ms), Nat.add(a, tally(acc, parts, ms))),
          A.add_assoc(a, tally(r, parts, ms), tally(acc, parts, ms)), A.add_left_comm(a, tally(r, parts, ms), tally(acc, parts, ms)))) :
        {tally(List.reverse.go(&2, Nat, r, x <> acc), parts, ms) == _ : Nat}
      tally_rev(r, x <> acc, parts, ms)

def swap_go_tally(ts: +List<Nat>, +h: Nat, +acc: +List<Nat>, +parts: +List<B.Part>, +ms: +List<Mark>) ->
    T.Le(tally(M.swap.go(ts, h, acc), parts, ms), Nat.add(due_at(parts, ms, h), Nat.add(tally(ts, parts, ms), tally(acc, parts, ms)))):
  match ts:
    case Nil{}:
      A.add_le_add_l(due_at(parts, ms, h), tally(List.reverse(&2, Nat, acc), parts, ms), tally(acc, parts, ms),
        (%Equal.sym(Nat, tally(List.reverse(&2, Nat, acc), parts, ms), Nat.add(tally(acc, parts, ms), 0n), tally_rev(acc, Nil{}, parts, ms)) : T.Le(_, tally(acc, parts, ms))
        A.le_of_eq(Nat.add(tally(acc, parts, ms), 0n), tally(acc, parts, ms), A.add_zero(tally(acc, parts, ms)))))
    case Con{+x, +r}:
      T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.V{4n}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{1n}, T.V{4n}}}}}],
        [tally(M.swap.go(r, x, h <> acc), parts, ms), due_at(parts, ms, h), due_at(parts, ms, x), tally(r, parts, ms), tally(acc, parts, ms)],
        (swap_go_tally(r, x, h <> acc, parts, ms), Unit{}), {==})

def swap_tally(ts: +List<Nat>, +parts: +List<B.Part>, +ms: +List<Mark>) -> T.Le(tally(M.swap(ts), parts, ms), tally(ts, parts, ms)):
  match ts:
    case Nil{}:
      {==}
    case Con{+h, +r}:
      T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.K{0n}}}}],
        [tally(M.swap.go(r, h, Nil{}), parts, ms), due_at(parts, ms, h), tally(r, parts, ms)], (swap_go_tally(r, h, Nil{}, parts, ms), Unit{}), {==})

def put_weight_at(+parts: +List<B.Part>, +ms: +List<Mark>, +cells: +List<B.Cell>, +i: Nat, +c: B.Cell, +p: B.Part, +m: Mark,
  +ep: {List.get(&2, B.Part, parts, i) == Some{p} : Maybe<&2, B.Part>}, +em: {List.get(&2, Mark, ms, i) == Some{m} : Maybe<&2, Mark>}) ->
    T.Le(weight(parts, ms, List.set(&2, B.Cell, cells, i, c), None{}), Nat.add(mass(p, m, c), weight(parts, ms, cells, Some{i}))):
  %em : T.Le(weight(parts, ms, List.set(&2, B.Cell, cells, i, c), None{}), Nat.add(new_mass(Some{p}, _, c), weight(parts, ms, cells, Some{i})))
  %ep : T.Le(weight(parts, ms, List.set(&2, B.Cell, cells, i, c), None{}), Nat.add(new_mass(_, List.get(&2, Mark, ms, i), c), weight(parts, ms, cells, Some{i})))
  put_weight(parts, ms, cells, i, c)

# The new cell is set and the block is queued for the next tick, unless it sleeps.
def requeue_ok(gone: Bool, v: B.Work, +parts: +List<B.Part>, +ms: +List<Mark>, +i: Nat, +p: B.Part, +m: Mark, +w: B.Work, +c: B.Cell, +c0: Nat,
  +ep: {List.get(&2, B.Part, parts, i) == Some{p} : Maybe<&2, B.Part>}, +em: {List.get(&2, Mark, ms, i) == Some{m} : Maybe<&2, Mark>},
  +z: {mass_at(parts, ms, B.cells_of(w), i) == c0 : Nat}, +hc: M.Yes(hold(parts, ms, i, p, m, c)), +hv: M.Yes(sane(parts, ms, v)),
  +e: T.Le(Nat.add(energy(parts, ms, Some{i}, v), mass(p, m, c)), Nat.add(energy(parts, ms, Some{i}, w), Nat.add(c0, pay(p, m)))),
  +o: T.Le(owing(parts, ms, v), owing(parts, ms, w))) -> Turn(parts, ms, w, pay(p, m), B.requeue(gone, c, i, v)):
  match gone v:
    case True{} B.Work{+cells, +done, +todo, +sold, wrong, lost}:
      +ts = M.swap(todo)
      +sw = {swap_tally(todo, parts, ms) : T.Le(tally(ts, parts, ms), tally(todo, parts, ms))}
      +set = List.set(&2, B.Cell, cells, i, c)
      (put_fine(parts, ms, cells, i, 0n, parts, ms, c, hv,
        (%Equal.sym(Nat, Nat.add(i, 0n), i, A.add_zero(i)) : M.Yes(suits(List.get(&2, B.Part, parts, i), List.get(&2, Mark, ms, i), _, parts, ms, c))
        %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, parts, i), Some{p}, ep) : M.Yes(suits(_, List.get(&2, Mark, ms, i), i, parts, ms, c))
        %Equal.sym(Maybe<&2, Mark>, List.get(&2, Mark, ms, i), Some{m}, em) : M.Yes(suits(Some{p}, _, i, parts, ms, c))
        hc)),
        ((%Equal.sym(Nat, energy(parts, ms, None{}, w), Nat.add(mass_at(parts, ms, B.cells_of(w), i), energy(parts, ms, Some{i}, w)), energy_split(parts, ms, w, i)) :
            T.Le(Nat.add(Nat.mul(40n, sold), Nat.add(weight(parts, ms, set, None{}), tally(ts, parts, ms))), Nat.add(_, pay(p, m)))
          %Equal.sym(Nat, mass_at(parts, ms, B.cells_of(w), i), c0, z) :
            T.Le(Nat.add(Nat.mul(40n, sold), Nat.add(weight(parts, ms, set, None{}), tally(ts, parts, ms))), Nat.add(Nat.add(_, energy(parts, ms, Some{i}, w)), pay(p, m)))
          T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{8n}}}, T.Plus{T.Plus{T.V{6n}, T.V{5n}}, T.V{7n}}},
            [T.Claim{T.V{8n}, T.V{2n}}, T.Claim{T.V{1n}, T.Plus{T.V{4n}, T.V{3n}}},
              T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{3n}, T.V{2n}}}, T.V{4n}}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{7n}}}}],
            [Nat.mul(40n, sold), weight(parts, ms, set, None{}), tally(todo, parts, ms), weight(parts, ms, cells, Some{i}), mass(p, m, c), energy(parts, ms, Some{i}, w), c0, pay(p, m), tally(ts, parts, ms)],
            (sw, (put_weight_at(parts, ms, cells, i, c, p, m, ep, em), (e, Unit{}))), {==})),
        T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{3n}, T.V{4n}}}, [T.Claim{T.V{1n}, T.V{2n}}, T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.V{3n}}],
          [tally(done, parts, ms), tally(ts, parts, ms), tally(todo, parts, ms), owing(parts, ms, w), pay(p, m)], (sw, (o, Unit{})), {==})))
    case False{} B.Work{+cells, +done, +todo, +sold, wrong, lost}:
      +ts = todo
      +sw = {A.le_refl(tally(todo, parts, ms)) : T.Le(tally(ts, parts, ms), tally(todo, parts, ms))}
      +set = List.set(&2, B.Cell, cells, i, c)
      (put_fine(parts, ms, cells, i, 0n, parts, ms, c, hv,
        (%Equal.sym(Nat, Nat.add(i, 0n), i, A.add_zero(i)) : M.Yes(suits(List.get(&2, B.Part, parts, i), List.get(&2, Mark, ms, i), _, parts, ms, c))
        %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, parts, i), Some{p}, ep) : M.Yes(suits(_, List.get(&2, Mark, ms, i), i, parts, ms, c))
        %Equal.sym(Maybe<&2, Mark>, List.get(&2, Mark, ms, i), Some{m}, em) : M.Yes(suits(Some{p}, _, i, parts, ms, c))
        hc)),
        ((%Equal.sym(Nat, energy(parts, ms, None{}, w), Nat.add(mass_at(parts, ms, B.cells_of(w), i), energy(parts, ms, Some{i}, w)), energy_split(parts, ms, w, i)) :
            T.Le(Nat.add(Nat.mul(40n, sold), Nat.add(weight(parts, ms, set, None{}), tally(ts, parts, ms))), Nat.add(_, pay(p, m)))
          %Equal.sym(Nat, mass_at(parts, ms, B.cells_of(w), i), c0, z) :
            T.Le(Nat.add(Nat.mul(40n, sold), Nat.add(weight(parts, ms, set, None{}), tally(ts, parts, ms))), Nat.add(Nat.add(_, energy(parts, ms, Some{i}, w)), pay(p, m)))
          T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{8n}}}, T.Plus{T.Plus{T.V{6n}, T.V{5n}}, T.V{7n}}},
            [T.Claim{T.V{8n}, T.V{2n}}, T.Claim{T.V{1n}, T.Plus{T.V{4n}, T.V{3n}}},
              T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{3n}, T.V{2n}}}, T.V{4n}}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{7n}}}}],
            [Nat.mul(40n, sold), weight(parts, ms, set, None{}), tally(todo, parts, ms), weight(parts, ms, cells, Some{i}), mass(p, m, c), energy(parts, ms, Some{i}, w), c0, pay(p, m), tally(ts, parts, ms)],
            (sw, (put_weight_at(parts, ms, cells, i, c, p, m, ep, em), (e, Unit{}))), {==})),
        (%Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, parts, i), Some{p}, ep) : T.Le(Nat.add(Nat.add(due_of(_, List.get(&2, Mark, ms, i)), tally(done, parts, ms)), tally(todo, parts, ms)), Nat.add(owing(parts, ms, w), pay(p, m)))
        %Equal.sym(Maybe<&2, Mark>, List.get(&2, Mark, ms, i), Some{m}, em) : T.Le(Nat.add(Nat.add(due_of(Some{p}, _), tally(done, parts, ms)), tally(todo, parts, ms)), Nat.add(owing(parts, ms, w), pay(p, m)))
        T.lin(T.Claim{T.Plus{T.Plus{T.V{3n}, T.V{0n}}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}],
          [tally(done, parts, ms), tally(todo, parts, ms), owing(parts, ms, w), pay(p, m)], (o, Unit{}), {==}))))

def settle_ok(r: B.Moved, +parts: +List<B.Part>, +ms: +List<Mark>, +i: Nat, +p: B.Part, +m: Mark, +w: B.Work, +c0: Nat,
  +ep: {List.get(&2, B.Part, parts, i) == Some{p} : Maybe<&2, B.Part>}, +em: {List.get(&2, Mark, ms, i) == Some{m} : Maybe<&2, Mark>},
  +z: {mass_at(parts, ms, B.cells_of(w), i) == c0 : Nat}, k: Kept(parts, ms, i, p, m, w, Nat.add(c0, pay(p, m)), r)) ->
    Turn(parts, ms, w, pay(p, m), B.settle(i, r)):
  match r:
    case B.Moved{+c, +v}:
      (hc, k2) = k
      (hv, k3) = k2
      (e, o) = k3
      requeue_ok(B.cell_asleep(c), v, parts, ms, i, p, m, w, c, c0, ep, em, z, hc, hv, e, o)

def send1(p: Maybe<&2, B.Part>, m: Maybe<&2, Mark>, +i: Nat, +parts: +List<B.Part>, +ms: +List<Mark>) -> Bool:
  match p m:
    case Some{p} Some{+m}:
      sends(parts, ms, i, p, m)
    case _ _:
      True{}

def send_get(ps: +List<B.Part>, ks: +List<Mark>, i: Nat, +j: Nat, +parts: +List<B.Part>, +ms: +List<Mark>, +h: M.Yes(all_send(ps, ks, j, parts, ms))) ->
    M.Yes(send1(List.get(&2, B.Part, ps, i), List.get(&2, Mark, ks, i), Nat.add(i, j), parts, ms)):
  match ps ks i:
    case Nil{} Nil{} i:
      {==}
    case Con{+p, +r} Con{+m, +s} 0n:
      M.left(sends(parts, ms, j, p, m), all_send(r, s, 1n+j, parts, ms), h)
    case Con{+p, +r} Con{+m, +s} 1n++n:
      %A.add_succ(n, j) : M.Yes(send1(List.get(&2, B.Part, r, n), List.get(&2, Mark, s, n), _, parts, ms))
      send_get(r, s, n, 1n+j, parts, ms, M.right(sends(parts, ms, j, p, m), all_send(r, s, 1n+j, parts, ms), h))
    case Nil{} Con{m, s} i:
      Empty.absurd(M.Yes(send1(None{}, List.get(&2, Mark, Con{m, s}, i), Nat.add(i, j), parts, ms)), M.clash(h))
    case Con{p, r} Nil{} i:
      Empty.absurd(M.Yes(send1(List.get(&2, B.Part, Con{p, r}, i), None{}, Nat.add(i, j), parts, ms)), M.clash(h))

def turn_none(+parts: +List<B.Part>, +ms: +List<Mark>, +cells: +List<B.Cell>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +i: Nat,
  +hw: M.Yes(sane(parts, ms, B.Work{cells, done, todo, sold, wrong, lost}))) ->
    Turn(parts, ms, B.Work{cells, done, todo, sold, wrong, lost}, due_at(parts, ms, i), B.Work{cells, i <> done, todo, sold, wrong, True{}}):
  (hw, (A.le_add_r(energy(parts, ms, None{}, B.Work{cells, done, todo, sold, wrong, lost}), due_at(parts, ms, i)),
    T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.V{0n}}}, [], [due_at(parts, ms, i), tally(done, parts, ms), tally(todo, parts, ms)], Unit{}, {==})))

def visit_ok(cell: Maybe<&2, B.Cell>, part: Maybe<&2, B.Part>, mk: Maybe<&2, Mark>, w: B.Work, +parts: +List<B.Part>, +ms: +List<Mark>, +t: B.Tick, +i: Nat,
  +hw: M.Yes(sane(parts, ms, w)), +all: M.Yes(all_send(parts, ms, 0n, parts, ms)),
  +ep: {List.get(&2, B.Part, parts, i) == part : Maybe<&2, B.Part>}, +em: {List.get(&2, Mark, ms, i) == mk : Maybe<&2, Mark>},
  +ec: {List.get(&2, B.Cell, B.cells_of(w), i) == cell : Maybe<&2, B.Cell>}, +f: M.Yes(fits(part, mk, cell, i, parts, ms)), +sd: M.Yes(send1(part, mk, i, parts, ms))) ->
    Turn(parts, ms, w, due_at(parts, ms, i), B.visit(cell, part, parts, t, i, w)):
  match cell part mk w:
    case None{} +part +mk B.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      turn_none(parts, ms, cells, done, todo, sold, wrong, lost, i, hw)
    case Some{+c} Some{+p} Some{+m} +w:
      %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, parts, i), Some{p}, ep) : Turn(parts, ms, w, due_of(_, List.get(&2, Mark, ms, i)), B.visit(Some{c}, Some{p}, parts, t, i, w))
      %Equal.sym(Maybe<&2, Mark>, List.get(&2, Mark, ms, i), Some{m}, em) : Turn(parts, ms, w, due_of(Some{p}, _), B.visit(Some{c}, Some{p}, parts, t, i, w))
      +z = {(%Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, parts, i), Some{p}, ep) : {old_mass(_, List.get(&2, Mark, ms, i), List.get(&2, B.Cell, B.cells_of(w), i)) == mass(p, m, c) : Nat}
        %Equal.sym(Maybe<&2, Mark>, List.get(&2, Mark, ms, i), Some{m}, em) : {old_mass(Some{p}, _, List.get(&2, B.Cell, B.cells_of(w), i)) == mass(p, m, c) : Nat}
        %Equal.sym(Maybe<&2, B.Cell>, List.get(&2, B.Cell, B.cells_of(w), i), Some{c}, ec) : {old_mass(Some{p}, Some{m}, _) == mass(p, m, c) : Nat}
        {==}) : {mass_at(parts, ms, B.cells_of(w), i) == mass(p, m, c) : Nat}}
      settle_ok(B.update(Some{p}, c, parts, t, i, w), parts, ms, i, p, m, w, mass(p, m, c), ep, em, z, update_ok(p, m, c, parts, ms, t, i, w, hw, f, sd, z))
    case Some{+c} None{} None{} +w:
      no_yes(Turn(parts, ms, w, due_at(parts, ms, i), B.visit(Some{c}, None{}, parts, t, i, w)), f)
    case Some{+c} None{} Some{+m} +w:
      no_yes(Turn(parts, ms, w, due_at(parts, ms, i), B.visit(Some{c}, None{}, parts, t, i, w)), f)
    case Some{+c} Some{+p} None{} +w:
      no_yes(Turn(parts, ms, w, due_at(parts, ms, i), B.visit(Some{c}, Some{p}, parts, t, i, w)), f)

# What a whole pass over the blocks does.
def Pass(+parts: +List<B.Part>, +ms: +List<Mark>, +w: B.Work, +u: B.Work) -> Data:
  M.Both(M.Yes(sane(parts, ms, u)), M.Both(T.Le(energy(parts, ms, None{}, u), energy(parts, ms, None{}, w)), T.Le(owing(parts, ms, u), owing(parts, ms, w))))

def pass_none(+parts: +List<B.Part>, +ms: +List<Mark>, +w: B.Work, +hw: M.Yes(sane(parts, ms, w))) -> Pass(parts, ms, w, w):
  (hw, (A.le_refl(energy(parts, ms, None{}, w)), A.le_refl(owing(parts, ms, w))))

def pass_turn(+parts: +List<B.Part>, +ms: +List<Mark>, +cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +i: Nat, +sold: Nat, +wrong: Bool, +lost: Bool, +v: B.Work, +u: B.Work,
  a: Turn(parts, ms, B.Work{cells, done, rest, sold, wrong, lost}, due_at(parts, ms, i), v), b: Pass(parts, ms, v, u)) ->
    Pass(parts, ms, B.Work{cells, done, Con{i, rest}, sold, wrong, lost}, u):
  (sv, a2) = a
  (+e1, o1) = a2
  (su, b2) = b
  (+e2, o2) = b2
  (su, (T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, [T.Claim{T.V{5n}, T.Plus{T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{4n}}}, T.V{3n}}}, T.Claim{T.V{0n}, T.V{5n}}],
      [energy(parts, ms, None{}, u), Nat.mul(40n, sold), weight(parts, ms, cells, None{}), due_at(parts, ms, i), tally(rest, parts, ms), energy(parts, ms, None{}, v)], (e1, (e2, Unit{})), {==}),
    T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, [T.Claim{T.V{4n}, T.Plus{T.Plus{T.V{1n}, T.V{3n}}, T.V{2n}}}, T.Claim{T.V{0n}, T.V{4n}}],
      [owing(parts, ms, u), tally(done, parts, ms), due_at(parts, ms, i), tally(rest, parts, ms), owing(parts, ms, v)], (o1, (o2, Unit{})), {==})))

def turn_sane(+parts: +List<B.Part>, +ms: +List<Mark>, +w: B.Work, +b: Nat, +u: B.Work, a: Turn(parts, ms, w, b, u)) -> M.Yes(sane(parts, ms, u)):
  (s, r) = a
  s

def run_ok(fuel: Nat, w: B.Work, +parts: +List<B.Part>, +ms: +List<Mark>, +t: B.Tick, +hw: M.Yes(sane(parts, ms, w)), +all: M.Yes(all_send(parts, ms, 0n, parts, ms))) ->
    Pass(parts, ms, w, B.run(fuel, parts, t, w)):
  match fuel w:
    case 0n B.Work{+cells, +done, Nil{}, +sold, +wrong, +lost}:
      pass_none(parts, ms, B.Work{cells, done, Nil{}, sold, wrong, lost}, hw)
    case 0n B.Work{+cells, +done, Con{+i, +rest}, +sold, +wrong, +lost}:
      (hw, (A.le_refl(energy(parts, ms, None{}, B.Work{cells, done, Con{i, rest}, sold, wrong, lost})), A.le_refl(owing(parts, ms, B.Work{cells, done, Con{i, rest}, sold, wrong, lost}))))
    case 1n+f B.Work{+cells, +done, Nil{}, +sold, +wrong, +lost}:
      pass_none(parts, ms, B.Work{cells, done, Nil{}, sold, wrong, lost}, hw)
    case 1n++f B.Work{+cells, +done, Con{+i, +rest}, +sold, +wrong, +lost}:
      +w1 = {B.Work{cells, done, rest, sold, wrong, lost} : B.Work}
      +v = B.visit(List.get(&2, B.Cell, cells, i), List.get(&2, B.Part, parts, i), parts, t, i, w1)
      +a = {visit_ok(List.get(&2, B.Cell, cells, i), List.get(&2, B.Part, parts, i), List.get(&2, Mark, ms, i), w1, parts, ms, t, i, hw, all, {==}, {==}, {==}, fine_in(parts, ms, w1, i, hw),
        (%A.add_zero(i) : M.Yes(send1(List.get(&2, B.Part, parts, i), List.get(&2, Mark, ms, i), _, parts, ms))
        send_get(parts, ms, i, 0n, parts, ms, all))) : Turn(parts, ms, w1, due_at(parts, ms, i), v)}
      pass_turn(parts, ms, cells, done, rest, i, sold, wrong, lost, v, B.run(f, parts, t, v), a,
        run_ok(f, v, parts, ms, t, turn_sane(parts, ms, w1, due_at(parts, ms, i), v, a), all))

# ---- Feeding ----

def pass_then(+parts: +List<B.Part>, +ms: +List<Mark>, +w: B.Work, +v: B.Work, +u: B.Work, a: Pass(parts, ms, w, v), b: Pass(parts, ms, v, u)) -> Pass(parts, ms, w, u):
  (sv, a2) = a
  (e1, o1) = a2
  (su, b2) = b
  (e2, o2) = b2
  (su, (A.le_trans(energy(parts, ms, None{}, u), energy(parts, ms, None{}, v), energy(parts, ms, None{}, w), e2, e1),
    A.le_trans(owing(parts, ms, u), owing(parts, ms, v), owing(parts, ms, w), o2, o1)))

def pass_step(+parts: +List<B.Part>, +ms: +List<Mark>, +w: B.Work, +v: B.Work, a: Step(parts, ms, None{}, w, 0n, v)) -> Pass(parts, ms, w, v):
  (s, r) = a
  (e, o) = r
  (s, (T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.K{0n}}}], [energy(parts, ms, None{}, v), energy(parts, ms, None{}, w)], (e, Unit{}), {==}), o))

def pass_sane(+parts: +List<B.Part>, +ms: +List<Mark>, +w: B.Work, +u: B.Work, a: Pass(parts, ms, w, u)) -> M.Yes(sane(parts, ms, u)):
  (s, r) = a
  s

def Filled(+parts: +List<B.Part>, +ms: +List<Mark>, +w: B.Work, f: B.Fill) -> Data:
  match f:
    case B.Fill{level, count, +v}:
      Pass(parts, ms, w, v)

def fed_ok(got: Maybe<&2, B.Work>, +parts: +List<B.Part>, +ms: +List<Mark>, +w0: B.Work, +w: B.Work, +level: Nat, +unit: Nat, +count: Nat,
  +a: Pass(parts, ms, w0, w), g: Maybe_step(parts, ms, None{}, w, 0n, got)) -> Filled(parts, ms, w0, B.fed(got, level, unit, count, w)):
  match got:
    case None{}:
      a
    case Some{+v}:
      pass_then(parts, ms, w0, w, v, a, pass_step(parts, ms, w, v, g))

def fill_go_ok(n: Nat, f: B.Fill, +parts: +List<B.Part>, +ms: +List<Mark>, +t: B.Tick, +entry: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +unit: Nat, +item: M.Item, +w0: B.Work,
  +sp: M.Yes(spill(3n, parts, ms, entry, B.part_at(parts, entry), dir, B.supply(back), item, 0n)), +a: Filled(parts, ms, w0, f)) ->
    Filled(parts, ms, w0, B.fill.go(n, parts, t, entry, dir, back, unit, item, f)):
  match n:
    case 0n:
      a
    case 1n++p:
      match f:
        case B.Fill{+level, +count, +w}:
          +got = B.ripe_give(Nat.is_le(unit, level), parts, t, entry, dir, B.supply(back), item, w)
          fill_go_ok(p, B.fed(got, level, unit, count, w), parts, ms, t, entry, dir, back, unit, item, w0, sp,
            fed_ok(got, parts, ms, w0, w, level, unit, count, a,
              ripe_ok(Nat.is_le(unit, level), parts, ms, None{}, t, entry, dir, B.supply(back), item, w, 0n, pass_sane(parts, ms, w0, w, a), sp)))

def capped_ok(f: B.Fill, +unit: Nat, +parts: +List<B.Part>, +ms: +List<Mark>, +w0: B.Work, a: Filled(parts, ms, w0, f)) -> Filled(parts, ms, w0, B.capped(unit, f)):
  match f:
    case B.Fill{level, count, w}:
      a

def absorb_ok(f: B.Fill, acc: B.Pour, item: M.Item, +parts: +List<B.Part>, +ms: +List<Mark>, +w0: B.Work, a: Filled(parts, ms, w0, f)) ->
    Pass(parts, ms, w0, B.work_of(B.absorb(f, acc, item))):
  match f acc item:
    case B.Fill{level, count, w} B.Pour{levels, coal, sand, old} M.Coal{}:
      a
    case B.Fill{level, count, w} B.Pour{levels, coal, sand, old} M.Sand{}:
      a
    case B.Fill{level, count, w} B.Pour{levels, coal, sand, old} M.Silicon{}:
      a

def pour_ok(fs: +List<B.Feed>, +parts: +List<B.Part>, +ms: +List<Mark>, +t: B.Tick, +levels: +List<Nat>, +acc: B.Pour, +w0: B.Work,
  +fd: M.Yes(feeds_in(fs, parts, ms)), +a: Pass(parts, ms, w0, B.work_of(acc))) -> Pass(parts, ms, w0, B.work_of(B.pour(fs, parts, t, levels, acc))):
  match fs:
    case Nil{}:
      a
    case Con{B.Feed{+entry, +dir, +back, +item, +rate}, +rest}:
      +sp = spill(3n, parts, ms, entry, B.part_at(parts, entry), dir, B.supply(back), item, 0n)
      +f = {B.Feed{entry, dir, back, item, rate} : B.Feed}
      +w = B.work_of(acc)
      +start = {B.Fill{Nat.add(Rate.num(rate), P.head0(levels)), 0n, w} : B.Fill}
      pour_ok(rest, parts, ms, t, P.tail0(levels), B.absorb(B.fill(f, parts, t, P.head0(levels), w), acc, item), w0, M.right(sp, feeds_in(rest, parts, ms), fd),
        absorb_ok(B.fill(f, parts, t, P.head0(levels), w), acc, item, parts, ms, w0,
          capped_ok(B.fill.go(6n, parts, t, entry, dir, back, Rate.den(rate), item, start), Rate.den(rate), parts, ms, w0,
            fill_go_ok(6n, start, parts, ms, t, entry, dir, back, Rate.den(rate), item, w0, M.left(sp, feeds_in(rest, parts, ms), fd), a))))

# ---- Through time ----

# After a tick the cells are marked, and the silicon that left came out of their weight and
# the crafts of the smelters in the order.
def Ticked(+parts: +List<B.Part>, +ms: +List<Mark>, +have: Nat, +makers: Nat, r: B.After) -> Data:
  match r:
    case B.After{B.State{+cells, +order, levels, clock, warm, fault}, M.Report{+silicon, coal, sand}}:
      M.Both(M.Yes(holds(parts, ms, cells, 0n, parts, ms)),
        M.Both(T.Le(Nat.add(Nat.mul(40n, silicon), weight(parts, ms, cells, None{})), Nat.add(have, makers)), T.Le(tally(order, parts, ms), makers)))

def deliver_le(fault: Bool, +sold: Nat) -> T.Le(M.deliver(fault, sold), sold):
  match fault:
    case True{}:
      A.zero_le(sold)
    case False{}:
      A.le_refl(sold)

def close_ok(p: B.Pour, +parts: +List<B.Part>, +ms: +List<Mark>, +cells: +List<B.Cell>, +order: +List<Nat>, +clock: Nat, +fault: Bool,
  a: Pass(parts, ms, B.Work{cells, Nil{}, order, 0n, False{}, False{}}, B.work_of(p))) ->
    Ticked(parts, ms, weight(parts, ms, cells, None{}), tally(order, parts, ms), B.close(p, clock, fault)):
  match p:
    case B.Pour{+levels, +coal, +sand, +w}:
      match w:
        case B.Work{+new, +done, +todo, +sold, +wrong, +lost}:
          (h, a2) = a
          (e, o) = a2
          +bad = fault || (lost || wrong)
          (h, (T.lin(T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}},
              T.Claim{T.Plus{T.Times{40n, T.V{4n}}, T.Plus{T.V{1n}, T.V{5n}}}, T.Plus{T.K{0n}, T.Plus{T.V{2n}, T.V{3n}}}} <> forty(T.Claim{T.V{0n}, T.V{4n}}),
              [M.deliver(bad, sold), weight(parts, ms, new, None{}), weight(parts, ms, cells, None{}), tally(order, parts, ms), sold, tally(todo, parts, ms)],
              (e, forty_facts(T.Claim{T.V{0n}, T.V{4n}},
                [M.deliver(bad, sold), weight(parts, ms, new, None{}), weight(parts, ms, cells, None{}), tally(order, parts, ms), sold, tally(todo, parts, ms)], deliver_le(bad, sold))), {==}),
            (%Equal.sym(Nat, tally(List.reverse.go(&2, Nat, done, todo), parts, ms), Nat.add(tally(done, parts, ms), tally(todo, parts, ms)), tally_rev(done, todo, parts, ms)) :
              T.Le(_, tally(order, parts, ms))
            o)))

def ran_ok(p: B.Pour, +parts: +List<B.Part>, +ms: +List<Mark>, +t: B.Tick, +w0: B.Work, +all: M.Yes(all_send(parts, ms, 0n, parts, ms)), +a: Pass(parts, ms, w0, B.work_of(p))) ->
    Pass(parts, ms, w0, B.work_of(B.ran(parts, t, p))):
  match p:
    case B.Pour{levels, coal, sand, +w}:
      +n = Nat.mul(4n, List.length(&2, B.Part, parts))
      pass_then(parts, ms, w0, w, B.run(n, parts, t, w), a, run_ok(n, w, parts, ms, t, pass_sane(parts, ms, w0, w, a), all))

def cells_in(s: B.State) -> +List<B.Cell>:
  match s:
    case B.State{cells, order, levels, clock, warm, fault}:
      cells

def order_in(s: B.State) -> +List<Nat>:
  match s:
    case B.State{cells, order, levels, clock, warm, fault}:
      order

def tick_ok(s: B.State, +parts: +List<B.Part>, +feeds: +List<B.Feed>, +ms: +List<Mark>, +all: M.Yes(all_send(parts, ms, 0n, parts, ms)), +fd: M.Yes(feeds_in(feeds, parts, ms)),
  +h: M.Yes(holds(parts, ms, cells_in(s), 0n, parts, ms))) ->
    Ticked(parts, ms, weight(parts, ms, cells_in(s), None{}), tally(order_in(s), parts, ms), B.tick(B.Plant{parts, feeds}, s)):
  match s:
    case B.State{+cells, +order, +levels, +clock, +warm, +fault}:
      +now = B.later(clock)
      +t = B.tick_of(now, warm)
      +w0 = {B.Work{cells, Nil{}, order, 0n, False{}, False{}} : B.Work}
      +p0 = {B.Pour{Nil{}, 0n, 0n, w0} : B.Pour}
      close_ok(B.ran(parts, t, B.pour(feeds, parts, t, levels, p0)), parts, ms, cells, order, now, fault,
        ran_ok(B.pour(feeds, parts, t, levels, p0), parts, ms, t, w0, all, pour_ok(feeds, parts, ms, t, levels, p0, w0, fd, pass_none(parts, ms, w0, h))))

def parts_of(m: B.Plant) -> +List<B.Part>:
  match m:
    case B.Plant{parts, feeds}:
      parts

# 40 for each silicon delivered in t ticks, against what the cells weighed and u a tick.
def Paid(+m: B.Plant, +ms: +List<Mark>, +u: Nat, +t: Nat, +s: B.State) -> Data:
  T.Le(Nat.mul(40n, C.made(~B.Live, ~B.step, ~B.silicon, t, B.Live{m, s})), Nat.add(weight(parts_of(m), ms, cells_in(s), None{}), Nat.mul(t, u)))

def next_paid(r: B.After, +m: B.Plant, +ms: +List<Mark>, +u: Nat, +p: Nat, +have: Nat, +makers: Nat, +le: T.Le(makers, u),
  a: Ticked(parts_of(m), ms, have, makers, r),
  ih: @s:B.State -> M.Yes(holds(parts_of(m), ms, cells_in(s), 0n, parts_of(m), ms)) -> T.Le(tally(order_in(s), parts_of(m), ms), u) -> Paid(m, ms, u, p, s)) ->
    T.Le(Nat.mul(40n, Nat.add(M.silicon_in(B.report_of(r)), C.made(~B.Live, ~B.step, ~B.silicon, p, B.after(m, r)))), Nat.add(have, Nat.add(u, Nat.mul(p, u)))):
  match r:
    case B.After{B.State{+cells, +order, +levels, +clock, +warm, +fault}, M.Report{+silicon, coal, sand}}:
      (h, a2) = a
      (+e, o) = a2
      +s = {B.State{cells, order, levels, clock, warm, fault} : B.State}
      +rest = {ih(s, h, A.le_trans(tally(order, parts_of(m), ms), makers, u, o, le)) : Paid(m, ms, u, p, s)}
      T.lin(T.Claim{T.Times{40n, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}},
        [T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.V{5n}}, T.Plus{T.V{2n}, T.V{6n}}}, T.Claim{T.Times{40n, T.V{1n}}, T.Plus{T.V{5n}, T.V{4n}}}, T.Claim{T.V{6n}, T.V{3n}}],
        [silicon, C.made(~B.Live, ~B.step, ~B.silicon, p, B.Live{m, s}), have, u, Nat.mul(p, u), weight(parts_of(m), ms, cells, None{}), makers],
        (e, (rest, (le, Unit{}))), {==})

def paid(t: Nat, +parts: +List<B.Part>, +feeds: +List<B.Feed>, +ms: +List<Mark>, +u: Nat, +all: M.Yes(all_send(parts, ms, 0n, parts, ms)), +fd: M.Yes(feeds_in(feeds, parts, ms))) ->
    @s:B.State -> M.Yes(holds(parts, ms, cells_in(s), 0n, parts, ms)) -> T.Le(tally(order_in(s), parts, ms), u) -> Paid(B.Plant{parts, feeds}, ms, u, t, s):
  match t:
    case 0n:
      s => h => o => A.zero_le(Nat.add(weight(parts, ms, cells_in(s), None{}), 0n))
    case 1n++p:
      +s => +h => +o => next_paid(B.tick(B.Plant{parts, feeds}, s), B.Plant{parts, feeds}, ms, u, p, weight(parts, ms, cells_in(s), None{}), tally(order_in(s), parts, ms), o,
        tick_ok(s, parts, feeds, ms, all, fd, h), paid(p, parts, feeds, ms, u, all, fd))

# ---- Certificates of a job ----

def closed(m: B.Plant, +ms: +List<Mark>) -> Bool:
  match m:
    case B.Plant{+parts, feeds}:
      all_send(parts, ms, 0n, parts, ms) && feeds_in(feeds, parts, ms)

# Every item that stands in a cell of x has its mark.
def Marked(+x: B.Live, +ms: +List<Mark>) -> Data:
  M.Yes(holds(parts_of(B.live_plant(x)), ms, cells_in(B.live_state(x)), 0n, parts_of(B.live_plant(x)), ms))

def certifies(+x: B.Live, +ms: +List<Mark>) -> Bool:
  closed(B.live_plant(x), ms) && holds(parts_of(B.live_plant(x)), ms, cells_in(B.live_state(x)), 0n, parts_of(B.live_plant(x)), ms)

def next_marked(r: B.After, +m: B.Plant, +ms: +List<Mark>, +p: Nat, -have: Nat, -makers: Nat, a: Ticked(parts_of(m), ms, have, makers, r),
  ih: @s:B.State -> M.Yes(holds(parts_of(m), ms, cells_in(s), 0n, parts_of(m), ms)) -> Marked(C.run(~B.Live, ~B.step, p, B.Live{m, s}), ms)) ->
    Marked(C.run(~B.Live, ~B.step, p, B.after(m, r)), ms):
  match r:
    case B.After{B.State{+cells, +order, +levels, +clock, +warm, +fault}, M.Report{silicon, coal, sand}}:
      (h, more) = a
      ih(B.State{cells, order, levels, clock, warm, fault}, h)

def stay(t: Nat, +parts: +List<B.Part>, +feeds: +List<B.Feed>, +ms: +List<Mark>, +all: M.Yes(all_send(parts, ms, 0n, parts, ms)), +fd: M.Yes(feeds_in(feeds, parts, ms))) ->
    @s:B.State -> M.Yes(holds(parts, ms, cells_in(s), 0n, parts, ms)) -> Marked(C.run(~B.Live, ~B.step, t, B.Live{B.Plant{parts, feeds}, s}), ms):
  match t:
    case 0n:
      s => h => h
    case 1n++p:
      +s => +h => next_marked(B.tick(B.Plant{parts, feeds}, s), B.Plant{parts, feeds}, ms, p, weight(parts, ms, cells_in(s), None{}), tally(order_in(s), parts, ms),
        tick_ok(s, parts, feeds, ms, all, fd, h), stay(p, parts, feeds, ms, all, fd))

# In any plant and from any state: what a certificate marks is all that ever stands in a cell.
def marked_for_ever(x: B.Live, +ms: +List<Mark>, +n: Nat, +ok: M.Yes(certifies(x, ms))) -> Marked(C.run(~B.Live, ~B.step, n, x), ms):
  match x:
    case B.Live{B.Plant{+parts, +feeds}, +s}:
      +c = {M.left(all_send(parts, ms, 0n, parts, ms) && feeds_in(feeds, parts, ms), holds(parts, ms, cells_in(s), 0n, parts, ms), ok) : M.Yes(all_send(parts, ms, 0n, parts, ms) && feeds_in(feeds, parts, ms))}
      stay(n, parts, feeds, ms, M.left(all_send(parts, ms, 0n, parts, ms), feeds_in(feeds, parts, ms), c), M.right(all_send(parts, ms, 0n, parts, ms), feeds_in(feeds, parts, ms), c),
        s, M.right(all_send(parts, ms, 0n, parts, ms) && feeds_in(feeds, parts, ms), holds(parts, ms, cells_in(s), 0n, parts, ms), ok))

# Smelters that can craft for ever and whose silicon can leave (40 for one not on nominal time).
def makers_in(x: B.Live, +ms: +List<Mark>) -> Nat:
  match x:
    case B.Live{+m, s}:
      tally(order_in(s), parts_of(m), ms)

def burden(x: B.Live, +ms: +List<Mark>) -> Nat:
  match x:
    case B.Live{+m, s}:
      weight(parts_of(m), ms, cells_in(s), None{})

def yield_ok(x: B.Live, +ms: +List<Mark>, +n: Nat, +ok: M.Yes(certifies(x, ms))) ->
    T.Le(Nat.mul(40n, C.made(~B.Live, ~B.step, ~B.silicon, n, x)), Nat.add(burden(x, ms), Nat.mul(n, makers_in(x, ms)))):
  match x:
    case B.Live{B.Plant{+parts, +feeds}, +s}:
      +c = {M.left(all_send(parts, ms, 0n, parts, ms) && feeds_in(feeds, parts, ms), holds(parts, ms, cells_in(s), 0n, parts, ms), ok) : M.Yes(all_send(parts, ms, 0n, parts, ms) && feeds_in(feeds, parts, ms))}
      paid(n, parts, feeds, ms, tally(order_in(s), parts, ms), M.left(all_send(parts, ms, 0n, parts, ms), feeds_in(feeds, parts, ms), c), M.right(all_send(parts, ms, 0n, parts, ms), feeds_in(feeds, parts, ms), c),
        s, M.right(all_send(parts, ms, 0n, parts, ms) && feeds_in(feeds, parts, ms), holds(parts, ms, cells_in(s), 0n, parts, ms), ok), A.le_refl(tally(order_in(s), parts, ms)))

# ---- Rates ----

def slope(b: Bool, +a: Nat, +c: Nat, +k: Nat, +e: {Nat.is_le(a, c) == b : Bool}, all: @t:Nat -> T.Le(Nat.mul(a, t), Nat.add(Nat.mul(c, t), k))) -> M.Yes(b):
  match b:
    case True{}:
      {==}
    case False{}:
      +t = {1n+k : Nat}
      +more = {A.mul_le_mul(1n+c, a, t, t, A.le_of_covers(1n+c, a, Service.above(a, c, e)), A.le_refl(t)) : T.Le(Nat.add(t, Nat.mul(c, t)), Nat.mul(a, t))}
      no_yes(M.Yes(False{}), (%A.lt_irrefl(k) : M.Yes(_)
        A.lt_of_succ_le(k, k, T.lin(T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{0n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.V{2n}}, T.Claim{T.V{2n}, T.Plus{T.V{1n}, T.V{0n}}}],
          [k, Nat.mul(c, t), Nat.mul(a, t)], (more, (all(t), Unit{})), {==}))))

# From num t <= dn made + c and 40 made <= w + t u.
def rate_at(+num: Nat, +dn: Nat, +t: Nat, +made: Nat, +c: Nat, +w: Nat, +u: Nat, +a: T.Le(Nat.mul(num, t), Nat.add(Nat.mul(dn, made), c)),
  +b: T.Le(Nat.mul(40n, made), Nat.add(w, Nat.mul(t, u)))) -> T.Le(Nat.mul(Nat.mul(num, 40n), t), Nat.add(Nat.mul(Nat.mul(dn, u), t), Nat.add(Nat.mul(dn, w), Nat.mul(40n, c)))):
  %Equal.sym(Nat, Nat.mul(Nat.mul(num, 40n), t), Nat.mul(40n, Nat.mul(num, t)), Equal.trans(Nat, Nat.mul(Nat.mul(num, 40n), t), Nat.mul(num, Nat.mul(40n, t)), Nat.mul(40n, Nat.mul(num, t)),
    A.mul_assoc(num, 40n, t), Rate.mul_left(num, 40n, t))) : T.Le(_, Nat.add(Nat.mul(Nat.mul(dn, u), t), Nat.add(Nat.mul(dn, w), Nat.mul(40n, c))))
  +e = {(%A.mul_comm(u, t) : {Nat.mul(Nat.mul(dn, u), t) == Nat.mul(dn, _) : Nat}
    A.mul_assoc(dn, u, t)) : {Nat.mul(Nat.mul(dn, u), t) == Nat.mul(dn, Nat.mul(t, u)) : Nat}}
  %Equal.sym(Nat, Nat.mul(Nat.mul(dn, u), t), Nat.mul(dn, Nat.mul(t, u)), e) : T.Le(Nat.mul(40n, Nat.mul(num, t)), Nat.add(_, Nat.add(Nat.mul(dn, w), Nat.mul(40n, c))))
  +g = {(%Rate.mul_left(dn, 40n, made) : T.Le(_, Nat.mul(dn, Nat.add(w, Nat.mul(t, u))))
    A.mul_le_mul_l(dn, Nat.mul(40n, made), Nat.add(w, Nat.mul(t, u)), b)) : T.Le(Nat.mul(40n, Nat.mul(dn, made)), Nat.mul(dn, Nat.add(w, Nat.mul(t, u))))}
  +h = {(%A.mul_add(dn, w, Nat.mul(t, u)) : T.Le(Nat.mul(40n, Nat.mul(dn, made)), _)
    g) : T.Le(Nat.mul(40n, Nat.mul(dn, made)), Nat.add(Nat.mul(dn, w), Nat.mul(dn, Nat.mul(t, u))))}
  +xs = {[Nat.mul(num, t), Nat.mul(dn, made), c, Nat.mul(dn, w), Nat.mul(dn, Nat.mul(t, u))] : +List<Nat>}
  T.lin(T.Claim{T.Times{40n, T.V{0n}}, T.Plus{T.V{4n}, T.Plus{T.V{3n}, T.Times{40n, T.V{2n}}}}},
    T.Claim{T.Times{40n, T.V{1n}}, T.Plus{T.V{3n}, T.V{4n}}} <> forty(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}), xs,
    (h, forty_facts(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, xs, a)), {==})

# What n copies with u such smelters each can deliver, against the request: num / den a tick.
def ample(+r: Rate.Rate, +n: Nat, +u: Nat) -> Bool:
  Nat.is_le(Nat.mul(Rate.num(r), 40n), Nat.mul(Nat.mul(Rate.den(r), n), u))

def delivers_ample(+x: B.Live, +ms: +List<Mark>, +r: Rate.Rate, +n: Nat, +ok: M.Yes(certifies(x, ms)), claim: C.sustained(~B.Live, ~B.step, ~B.silicon, Rate.num(r), Nat.mul(Rate.den(r), n), x)) ->
    M.Yes(ample(r, n, makers_in(x, ms))):
  (+c, all) = claim
  +dn = Nat.mul(Rate.den(r), n)
  slope(ample(r, n, makers_in(x, ms)), Nat.mul(Rate.num(r), 40n), Nat.mul(dn, makers_in(x, ms)), Nat.add(Nat.mul(dn, burden(x, ms)), Nat.mul(40n, c)), {==},
    +t => rate_at(Rate.num(r), dn, t, C.made(~B.Live, ~B.step, ~B.silicon, t, x), c, burden(x, ms), makers_in(x, ms),
      T.as_le(Nat.mul(Rate.num(r), t), Nat.add(Nat.mul(dn, C.made(~B.Live, ~B.step, ~B.silicon, t, x)), c), all(t)), yield_ok(x, ms, t, ok)))

# ---- Computing the marks ----
# Nothing is proved of this search: its result is checked by `certifies`.

def set_kind(k: Kinds, item: M.Item) -> Kinds:
  match k:
    case Kinds{coal, sand, silicon, stuck}:
      match item:
        case M.Coal{}:
          Kinds{True{}, sand, silicon, stuck}
        case M.Sand{}:
          Kinds{coal, True{}, silicon, stuck}
        case M.Silicon{}:
          Kinds{coal, sand, True{}, stuck}

def unstick(k: Kinds) -> Kinds:
  match k:
    case Kinds{coal, sand, silicon, stuck}:
      Kinds{coal, sand, silicon, False{}}

def set_slot(m: Mark, d: Game.Rot, x: Kinds) -> Mark:
  match m:
    case Mark{e, n, w, s}:
      match d:
        case Game.East{}:
          Mark{x, n, w, s}
        case Game.North{}:
          Mark{e, x, w, s}
        case Game.West{}:
          Mark{e, n, x, s}
        case Game.South{}:
          Mark{e, n, w, x}

def put_mark(m: Maybe<&2, Mark>, +ms: +List<Mark>, +k: Nat, +lane: Game.Rot, item: M.Item) -> +List<Mark>:
  match m:
    case None{}:
      ms
    case Some{+m}:
      List.set(&2, Mark, ms, k, set_slot(m, lane, set_kind(slot(m, lane), item)))

def add_mark(to: Maybe<&2, Nat>, +ms: +List<Mark>, +lane: Game.Rot, item: M.Item) -> +List<Mark>:
  match to:
    case None{}:
      ms
    case Some{+k}:
      put_mark(List.get(&2, Mark, ms, k), ms, k, lane, item)

def add_if(b: Bool, to: Maybe<&2, Nat>, +ms: +List<Mark>, +lane: Game.Rot, item: M.Item) -> +List<Mark>:
  match b:
    case True{}:
      add_mark(to, ms, lane, item)
    case False{}:
      ms

def soak_gate(kind: B.Valve, straight: Bool, +ms: +List<Mark>, a: @m:+List<Mark> -> +List<Mark>, b: @m:+List<Mark> -> +List<Mark>, c: @m:+List<Mark> -> +List<Mark>) -> +List<Mark>:
  match kind:
    case B.Over{}:
      c(b(a(ms)))
    case B.Under{}:
      c(b(a(ms)))
    case o:
      match straight:
        case True{}:
          a(ms)
        case False{}:
          c(b(ms))

# Marks every place where `spill` asks for a mark.
def soak(fuel: Nat, +parts: +List<B.Part>, +ms: +List<Mark>, +to: Maybe<&2, Nat>, part: Maybe<&2, B.Part>, +dir: Game.Rot, +f: B.From, +item: M.Item) -> +List<Mark>:
  match fuel:
    case 0n:
      ms
    case 1n++p:
      match part:
        case Some{B.Gate{+kind, set, +near}}:
          +on = B.onward(to, kind, f)
          +a = B.pick4(near, dir)
          +b = B.pick4(near, B.right(dir))
          +c = B.pick4(near, B.left(dir))
          soak_gate(kind, B.straight(kind, set, item), ms,
            +m1 => soak(p, parts, m1, a, B.part_at(parts, a), dir, on, item),
            +m2 => soak(p, parts, m2, b, B.part_at(parts, b), B.right(dir), on, item),
            +m3 => soak(p, parts, m3, c, B.part_at(parts, c), B.left(dir), on, item))
        case Some{B.Sink{}}:
          add_mark(to, ms, Game.East{}, item)
        case +o:
          add_if(admits(o, dir, f, item), to, ms, lane_of(o, dir), item)

def soak_if(b: Bool, +parts: +List<B.Part>, +ms: +List<Mark>, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, item: M.Item) -> +List<Mark>:
  match b:
    case True{}:
      soak(3n, parts, ms, to, B.part_at(parts, to), dir, f, item)
    case False{}:
      ms

def soak_all(+k: Kinds, +parts: +List<B.Part>, +ms: +List<Mark>, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From) -> +List<Mark>:
  soak_if(allow(k, M.Silicon{}), parts, soak_if(allow(k, M.Sand{}), parts, soak_if(allow(k, M.Coal{}), parts, ms, to, dir, f, M.Coal{}), to, dir, f, M.Sand{}), to, dir, f, M.Silicon{})

def soak_open(b: Bool, +k: Kinds, +parts: +List<B.Part>, +ms: +List<Mark>, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From) -> +List<Mark>:
  match b:
    case True{}:
      soak_all(k, parts, ms, to, dir, f)
    case False{}:
      ms

def soak_around(ways: +List<B.Way>, +open: B.Sides, +parts: +List<B.Part>, +ms: +List<Mark>, +k: Kinds, +f: B.From) -> +List<Mark>:
  match ways:
    case Nil{}:
      ms
    case Con{B.Way{to, +dir}, rest}:
      soak_around(rest, open, parts, soak_open(B.bit(open, dir), k, parts, ms, Some{to}, dir, f), k, f)

def kinds_at(m: Maybe<&2, Mark>, d: Game.Rot) -> Kinds:
  match m:
    case None{}:
      Kinds{False{}, False{}, False{}, True{}}
    case Some{m}:
      slot(m, d)

def pass_on(+k: Kinds, +to: Maybe<&2, Nat>, +ms: +List<Mark>) -> +List<Mark>:
  +a = add_if(allow(k, M.Coal{}), to, ms, Game.East{}, M.Coal{})
  +b = add_if(allow(k, M.Sand{}), to, a, Game.East{}, M.Sand{})
  add_if(allow(k, M.Silicon{}), to, b, Game.East{}, M.Silicon{})

def soak_dock(pours: Bool, +i: Nat, +front: Maybe<&2, Nat>, near: +List<B.Way>, +parts: +List<B.Part>, +ms: +List<Mark>, +k: Kinds) -> +List<Mark>:
  match pours:
    case True{}:
      soak_around(near, B.all_sides(), parts, ms, k, B.plain(i))
    case False{}:
      pass_on(k, front, ms)

def draw_in(ps: +List<B.Partner>, +i: Nat, +set: Maybe<&2, M.Item>, +parts: +List<B.Part>, +ms: +List<Mark>) -> +List<Mark>:
  match ps:
    case Nil{}:
      ms
    case Con{B.Partner{+to, dir, used}, rest}:
      +from = source(List.get(&2, B.Part, parts, to))
      +k = kinds_at(List.get(&2, Mark, ms, to), Game.East{})
      +a = add_if(from && (lets(set, M.Coal{}) && allow(k, M.Coal{})), Some{i}, ms, Game.East{}, M.Coal{})
      +b = add_if(from && (lets(set, M.Sand{}) && allow(k, M.Sand{})), Some{i}, a, Game.East{}, M.Sand{})
      draw_in(rest, i, set, parts, add_if(from && (lets(set, M.Silicon{}) && allow(k, M.Silicon{})), Some{i}, b, Game.East{}, M.Silicon{}))

def give_out(ps: +List<B.Partner>, +i: Nat, +parts: +List<B.Part>, +ms: +List<Mark>, +k: Kinds) -> +List<Mark>:
  match ps:
    case Nil{}:
      ms
    case Con{B.Partner{to, +dir, used}, rest}:
      give_out(rest, i, parts, soak_all(k, parts, ms, Some{to}, dir, B.plain(i)), k)

def partners_in(c: Maybe<&2, B.Cell>) -> +List<B.Partner>:
  match c:
    case Some{B.Lift{timer, last, partners}}:
      partners
    case o:
      Nil{}

def lane_out(+i: Nat, +near: B.Four, +parts: +List<B.Part>, +ms: +List<Mark>, +d: Game.Rot) -> +List<Mark>:
  soak_all(kinds_at(List.get(&2, Mark, ms, i), d), parts, ms, B.pick4(near, d), d, B.plain(i))

# Marks all that the block at i can hand on.
def spread(p: B.Part, +i: Nat, +c: Maybe<&2, B.Cell>, +parts: +List<B.Part>, +ms: +List<Mark>) -> +List<Mark>:
  match p:
    case B.Track{speed, armored, +rot, +front, aligned}:
      soak_all(kinds_at(List.get(&2, Mark, ms, i), Game.East{}), parts, ms, front, rot, B.From{i, True{}, False{}, False{}, False{}, False{}})
    case B.Oven{powered, gain, full, +near}:
      +more = add_if(fed(powered, kinds_at(List.get(&2, Mark, ms, i), Game.East{})), Some{i}, ms, Game.East{}, M.Silicon{})
      soak_around(near, B.all_sides(), parts, more, output(kinds_at(List.get(&2, Mark, more, i), Game.East{})), B.plain(i))
    case B.Hub{near}:
      soak_around(near, B.all_sides(), parts, ms, kinds_at(List.get(&2, Mark, ms, i), Game.East{}), B.plain(i))
    case B.Cross{+near}:
      lane_out(i, near, parts, lane_out(i, near, parts, lane_out(i, near, parts, lane_out(i, near, parts, ms, Game.East{}), Game.North{}), Game.West{}), Game.South{})
    case B.Span{phase, powered, to, +open, +near}:
      match to:
        case Some{B.Way{k, +d}}:
          soak_all(kinds_at(List.get(&2, Mark, ms, i), Game.East{}), parts, ms, Some{k}, d, B.linked(i))
        case None{}:
          soak_around(near, open, parts, ms, kinds_at(List.get(&2, Mark, ms, i), Game.East{}), B.plain(i))
    case B.Stack{dock, +front, +near}:
      soak_dock(B.unloads(dock), i, front, near, parts, ms, kinds_at(List.get(&2, Mark, ms, i), Game.East{}))
    case B.Lifter{+item, unit, full}:
      +got = draw_in(partners_in(c), i, item, parts, ms)
      give_out(partners_in(c), i, parts, got, kinds_at(List.get(&2, Mark, got, i), Game.East{}))
    case o:
      ms

def spread_all(ps: +List<B.Part>, +i: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>, +ms: +List<Mark>) -> +List<Mark>:
  match ps:
    case Nil{}:
      ms
    case Con{p, rest}:
      spread_all(rest, 1n+i, parts, cells, spread(p, i, List.get(&2, B.Cell, cells, i), parts, ms))

def pour_in(fs: +List<B.Feed>, +parts: +List<B.Part>, +ms: +List<Mark>) -> +List<Mark>:
  match fs:
    case Nil{}:
      ms
    case Con{B.Feed{+entry, +dir, back, +item, rate}, rest}:
      pour_in(rest, parts, soak(3n, parts, ms, entry, B.part_at(parts, entry), dir, B.supply(back), item))

def same_bit(a: Bool, b: Bool) -> Bool:
  match a:
    case True{}:
      b
    case False{}:
      Bool.not(b)

def same_kinds(a: Kinds, b: Kinds) -> Bool:
  match a b:
    case Kinds{c, s, i, t} Kinds{d, r, j, u}:
      same_bit(c, d) && (same_bit(s, r) && (same_bit(i, j) && same_bit(t, u)))

def same_marks(a: +List<Mark>, b: +List<Mark>) -> Bool:
  match a b:
    case Con{Mark{e, n, w, s}, r} Con{Mark{f, o, x, t}, q}:
      same_kinds(e, f) && (same_kinds(n, o) && (same_kinds(w, x) && (same_kinds(s, t) && same_marks(r, q))))
    case _ _:
      True{}

# Rounds of spread_all until nothing changes.
def spread_rounds(fuel: Nat, done: Bool, +parts: +List<B.Part>, +cells: +List<B.Cell>, +ms: +List<Mark>) -> +List<Mark>:
  match fuel done:
    case 0n d:
      ms
    case 1n+p True{}:
      ms
    case 1n+p False{}:
      +new = spread_all(parts, 0n, parts, cells, ms)
      spread_rounds(p, same_marks(ms, new), parts, cells, new)

# Silicon that is stuck, and nothing else.
def lone() -> Kinds:
  Kinds{False{}, False{}, True{}, True{}}

# Whether silicon at the block, or in the lane d of a junction, has no way on to a place
# where it is not stuck.
def ends_beside(ps: +List<B.Partner>, +i: Nat, +parts: +List<B.Part>, +ms: +List<Mark>, +k: Kinds) -> Bool:
  match ps:
    case Nil{}:
      True{}
    case Con{B.Partner{to, dir, used}, rest}:
      flow(parts, ms, k, Some{to}, dir, B.plain(i)) && ends_beside(rest, i, parts, ms, k)

def ends(p: B.Part, +i: Nat, c: Maybe<&2, B.Cell>, +d: Game.Rot, +parts: +List<B.Part>, +ms: +List<Mark>) -> Bool:
  match p:
    case B.Cross{near}:
      flow(parts, ms, lone(), B.pick4(near, d), d, B.plain(i))
    case B.Lifter{item, unit, full}:
      ends_beside(partners_in(c), i, parts, ms, lone())
    case +o:
      sends(parts, ms, i, o, Mark{lone(), lone(), lone(), lone()})

def free_slot(b: Bool, +m: Mark, +d: Game.Rot) -> Mark:
  match b:
    case True{}:
      m
    case False{}:
      set_slot(m, d, unstick(slot(m, d)))

def free_at(+m: Maybe<&2, Mark>, +i: Nat, +d: Game.Rot, b: Bool, +ms: +List<Mark>) -> +List<Mark>:
  match m:
    case None{}:
      ms
    case Some{+m}:
      List.set(&2, Mark, ms, i, free_slot(b, m, d))

# What an unloader may draw from is not stuck if the unloader isn't.
def free_sources(ps: +List<B.Partner>, +k: Kinds, +set: Maybe<&2, M.Item>, +parts: +List<B.Part>, +ms: +List<Mark>) -> +List<Mark>:
  match ps:
    case Nil{}:
      ms
    case Con{B.Partner{+to, dir, used}, rest}:
      free_sources(rest, k, set, parts, free_at(List.get(&2, Mark, ms, to), to, Game.East{},
        Bool.not(Bool.not(stuck_of(k)) && (allow(k, M.Silicon{}) && (lets(set, M.Silicon{}) && source(List.get(&2, B.Part, parts, to))))), ms))

def free_one(+p: B.Part, +i: Nat, +c: Maybe<&2, B.Cell>, +parts: +List<B.Part>, +ms: +List<Mark>, +d: Game.Rot) -> +List<Mark>:
  free_at(List.get(&2, Mark, ms, i), i, d, ends(p, i, c, d, parts, ms), ms)

def free_part(p: B.Part, +i: Nat, +c: Maybe<&2, B.Cell>, +parts: +List<B.Part>, +ms: +List<Mark>) -> +List<Mark>:
  match p:
    case B.Cross{+near}:
      +x = {B.Cross{near} : B.Part}
      free_one(x, i, c, parts, free_one(x, i, c, parts, free_one(x, i, c, parts, free_one(x, i, c, parts, ms, Game.East{}), Game.North{}), Game.West{}), Game.South{})
    case B.Lifter{+item, +unit, +full}:
      +new = free_one(B.Lifter{item, unit, full}, i, c, parts, ms, Game.East{})
      free_sources(partners_in(c), kinds_at(List.get(&2, Mark, new, i), Game.East{}), item, parts, new)
    case +o:
      free_one(o, i, c, parts, ms, Game.East{})

def free_all(ps: +List<B.Part>, +i: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>, +ms: +List<Mark>) -> +List<Mark>:
  match ps:
    case Nil{}:
      ms
    case Con{+p, rest}:
      free_all(rest, 1n+i, parts, cells, free_part(p, i, List.get(&2, B.Cell, cells, i), parts, ms))

def free_rounds(fuel: Nat, done: Bool, +parts: +List<B.Part>, +cells: +List<B.Cell>, +ms: +List<Mark>) -> +List<Mark>:
  match fuel done:
    case 0n d:
      ms
    case 1n+p True{}:
      ms
    case 1n+p False{}:
      +new = free_all(parts, 0n, parts, cells, ms)
      free_rounds(p, same_marks(ms, new), parts, cells, new)

def blank(ps: +List<B.Part>) -> +List<Mark>:
  match ps:
    case Nil{}:
      Nil{}
    case Con{p, rest}:
      +k = {Kinds{False{}, False{}, False{}, True{}} : Kinds}
      Mark{k, k, k, k} <> blank(rest)

# Fuel for every bit of every mark.
def marks_of(+parts: +List<B.Part>, feeds: +List<B.Feed>, +cells: +List<B.Cell>) -> +List<Mark>:
  +n = {1n+Nat.mul(16n, List.length(&2, B.Part, parts)) : Nat}
  free_rounds(n, False{}, parts, cells, spread_rounds(n, False{}, parts, cells, pour_in(feeds, parts, blank(parts))))

def marks(x: B.Live) -> +List<Mark>:
  match x:
    case B.Live{B.Plant{+parts, feeds}, s}:
      marks_of(parts, feeds, cells_in(s))

# ---- The check ----

# How many smelters have power, a way for coal and for sand from an inlet, and a way for
# their silicon to an outlet.
def makers(+d: B.Design) -> Nat:
  +x = B.init(B.job(d))
  makers_in(x, marks(x))

def certified(+d: B.Design) -> Bool:
  +x = B.init(B.job(d))
  certifies(x, marks(x))

# False only for a design in which no such smelter exists.
def reachable(+d: B.Design) -> Bool:
  Bool.not(certified(d)) || Nat.is_lt(0n, makers(d))

# False only if n copies have too few such smelters for q.
def fed_enough(+q: Rate.Request, +d: B.Design, +n: Nat) -> Bool:
  Bool.not(certified(d)) || ample(Rate.per_tick(T.wanted_of(q)), n, makers(d))

def serves_delivers(+x: B.Live, +q: Rate.Request, +n: Nat, s: Service.serves(~B.Live, ~B.step, ~B.silicon, ~B.coal, ~B.sand, q, x, n)) ->
    Service.delivers(~B.Live, ~B.step, ~B.silicon, Rate.per_tick(T.wanted_of(q)), x, n):
  match q:
    case Rate.Request{wanted, coal, sand}:
      (a, b) = s
      a

def nominal(+q: Rate.Request, +d: B.Design, +n: Nat, b: B.serves(B.Job{d, M.Nominal{}, B.no_luck()}, q, n) &
  T.busy_on(~B.Live, ~B.step, ~L.dial, B.init(B.Job{d, M.Float{}, B.no_luck()}), q, n)) ->
    Service.delivers(~B.Live, ~B.step, ~B.silicon, Rate.per_tick(T.wanted_of(q)), B.init(B.job(d)), n):
  (s, busy) = b
  serves_delivers(B.init(B.job(d)), q, n, s)

def works_delivers(+q: Rate.Request, +d: B.Design, +n: Nat, w: L.works1(q, d, n)) ->
    Service.delivers(~B.Live, ~B.step, ~B.silicon, Rate.per_tick(T.wanted_of(q)), B.init(B.job(d)), n):
  (ok, all) = w
  nominal(q, d, n, all(B.no_luck()))

def unless(c: Bool, -b: Bool, h: M.Yes(c) -> M.Yes(b)) -> M.Yes(Bool.not(c) || b):
  match c:
    case True{}:
      h({==})
    case False{}:
      {==}

# Any marks that pass the check bound what a working design can do.
def works_ample(+q: Rate.Request, +d: B.Design, +n: Nat, w: L.works(q, d, n), +ms: +List<Mark>, +ok: M.Yes(certifies(B.init(B.job(d)), ms))) ->
    M.Yes(ample(Rate.per_tick(T.wanted_of(q)), n, makers_in(B.init(B.job(d)), ms))):
  +x = B.init(B.job(d))
  +r = Rate.per_tick(T.wanted_of(q))
  delivers_ample(x, ms, r, n, ok, Service.one_delivers(~B.Live, ~B.step, ~B.silicon, r, x, n, works_delivers(q, d, n, L.works_works1(q, d, n, w))))

def works_fed_enough(+q: Rate.Request, +d: B.Design, +n: Nat, w: L.works(q, d, n)) -> M.Yes(fed_enough(q, d, n)):
  unless(certified(d), ample(Rate.per_tick(T.wanted_of(q)), n, makers(d)), ok => works_ample(q, d, n, w, marks(B.init(B.job(d))), ok))

def Wanted(+q: Rate.Request) -> Data:
  M.Yes(Nat.is_lt(0n, Rate.num(T.wanted_of(q))))

def wanted_tick(r: Rate.Rate, h: M.Yes(Nat.is_lt(0n, Rate.num(r)))) -> M.Yes(Nat.is_lt(0n, Rate.num(Rate.per_tick(r)))):
  match r:
    case Rate.Rate{n, p}:
      h

def some_maker(num: Nat, +dn: Nat, u: Nat, +h: M.Yes(Nat.is_lt(0n, num)), +e: M.Yes(Nat.is_le(Nat.mul(num, 40n), Nat.mul(dn, u)))) -> M.Yes(Nat.is_lt(0n, u)):
  match num u:
    case 0n u:
      no_yes(M.Yes(Nat.is_lt(0n, u)), h)
    case 1n+m 0n:
      no_yes(M.Yes(Nat.is_lt(0n, 0n)), (%A.mul_zero(dn) : M.Yes(Nat.is_le(Nat.mul(1n+m, 40n), _))
        e))
    case 1n+m 1n+v:
      {==}

def works_reachable(+q: Rate.Request, +d: B.Design, +n: Nat, w: L.works(q, d, n), +want: Wanted(q)) -> M.Yes(reachable(d)):
  +r = Rate.per_tick(T.wanted_of(q))
  unless(certified(d), Nat.is_lt(0n, makers(d)), ok => some_maker(Rate.num(r), Nat.mul(Rate.den(r), n), makers(d), wanted_tick(T.wanted_of(q), want),
    works_ample(q, d, n, w, marks(B.init(B.job(d))), ok)))

# For either timing and every luck: what stands in a cell after any number of ticks has its mark.
def job_marked(+j: B.Job, +ms: +List<Mark>, +n: Nat, +ok: M.Yes(certifies(B.init(j), ms))) -> Marked(C.run(~B.Live, ~B.step, n, B.init(j)), ms):
  marked_for_ever(B.init(j), ms, n, ok)

# ---- What a block refuses ----

def Refused(+parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Maybe<&2, Nat>, +p: B.Part, +c: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, +item: M.Item) -> Data:
  {B.accepts(3n, parts, cells, me, Some{p}, c, dir, f, item) == False{} : Bool}

def guard_no(b: Bool, +c: B.Cell, e: {b == False{} : Bool}) -> {B.taken(B.guard(b, c)) == False{} : Bool}:
  match b:
    case True{}:
      e
    case False{}:
      {==}

def and_no(a: Bool, +b: Bool, e: {b == False{} : Bool}) -> {(a && b) == False{} : Bool}:
  match a:
    case True{}:
      e
    case False{}:
      {==}

def belt_no(+free: Bool, b: Bool, +load: M.Load, +item: M.Item, +y: U32, +low: U32, +e: {b == False{} : Bool}) -> {B.taken(B.belt_in(free && b, load, item, y, low)) == False{} : Bool}:
  %Equal.sym(Bool, free && b, False{}, and_no(free, b, e)) : {B.taken(B.belt_in(_, load, item, y, low)) == False{} : Bool}
  {==}

def track_no(x: M.Exit, +armored: Bool, +belt: Bool, +load: M.Load, +item: M.Item, +low: U32, +e: {enters(x, armored, belt) == False{} : Bool}) ->
    {B.taken(B.belt_take(x, armored, belt, load, item, low)) == False{} : Bool}:
  match x:
    case M.Into{k, +side}:
      belt_no(M.open(low, side), Bool.not(armored) || (belt || Bool.not(side)), load, item, M.entry(side), low, e)
    case M.Wall{}:
      {==}
    case M.Sink{}:
      {==}

def lane_no(d: Game.Rot, +near: B.Four, +seen: Bool, +e: +List<B.Parcel>, +n: +List<B.Parcel>, +w: +List<B.Parcel>, +s: +List<B.Parcel>, +item: M.Item, +tock: Bool,
  +h: {B.is_some(B.pick4(near, d)) == False{} : Bool}) -> {B.taken(B.cross_take(near, seen, e, n, w, s, d, item, tock)) == False{} : Bool}:
  match d:
    case Game.East{}:
      guard_no(B.lane_ok(e, B.pick4(near, Game.East{})), B.Lanes{seen, B.add(e, item, B.fresh_age(seen, tock)), n, w, s},
        and_no(Nat.is_lt(B.qlen(e), 6n), B.is_some(B.pick4(near, Game.East{})), h))
    case Game.North{}:
      guard_no(B.lane_ok(n, B.pick4(near, Game.North{})), B.Lanes{seen, e, B.add(n, item, B.fresh_age(seen, tock)), w, s},
        and_no(Nat.is_lt(B.qlen(n), 6n), B.is_some(B.pick4(near, Game.North{})), h))
    case Game.West{}:
      guard_no(B.lane_ok(w, B.pick4(near, Game.West{})), B.Lanes{seen, e, n, B.add(w, item, B.fresh_age(seen, tock)), s},
        and_no(Nat.is_lt(B.qlen(w), 6n), B.is_some(B.pick4(near, Game.West{})), h))
    case Game.South{}:
      guard_no(B.lane_ok(s, B.pick4(near, Game.South{})), B.Lanes{seen, e, n, w, B.add(s, item, B.fresh_age(seen, tock))},
        and_no(Nat.is_lt(B.qlen(s), 6n), B.is_some(B.pick4(near, Game.South{})), h))

def oven_no(item: M.Item, +coal: Nat, +sand: Nat, +made: Nat, +progress: U32, +turn: Nat, +e: {raw(item) == False{} : Bool}) ->
    {B.taken(B.oven_take(coal, sand, made, progress, turn, item)) == False{} : Bool}:
  match item:
    case M.Coal{}:
      Empty.absurd({B.taken(B.oven_take(coal, sand, made, progress, turn, M.Coal{})) == False{} : Bool}, M.clash(Equal.sym(Bool, True{}, False{}, e)))
    case M.Sand{}:
      Empty.absurd({B.taken(B.oven_take(coal, sand, made, progress, turn, M.Sand{})) == False{} : Bool}, M.clash(Equal.sym(Bool, True{}, False{}, e)))
    case M.Silicon{}:
      {==}

def tray_no(a: Bool, w: Bool, +x: Bool, +y: Bool, z: Bool, +item: M.Item, +count: Nat, +cool: Nat, +warm: Nat, +turn: Nat, +e: {(a && z) == False{} : Bool}) ->
    {B.taken(B.tray_in(a && (w && (x && (y && z))), item, count, cool, warm, turn)) == False{} : Bool}:
  match a z:
    case False{} z:
      {==}
    case True{} True{}:
      Empty.absurd({B.taken(B.tray_in(w && (x && (y && True{})), item, count, cool, warm, turn)) == False{} : Bool}, M.clash(Equal.sym(Bool, True{}, False{}, e)))
    case True{} False{}:
      %Equal.sym(Bool, w && (x && (y && False{})), False{}, and_no(w, x && (y && False{}), and_no(x, y && False{}, and_no(y, False{}, {==})))) :
        {B.taken(B.tray_in(_, item, count, cool, warm, turn)) == False{} : Bool}
      {==}

# What `admits` denies, no block that holds items ever accepts: whatever its cell, the other
# cells and the tick.
def take_no(p: B.Part, c: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, +item: M.Item, +tock: Bool, +e: {admits(Some{p}, dir, f, item) == False{} : Bool}) ->
    {B.taken(B.take(Some{p}, c, dir, f, item, tock)) == False{} : Bool}:
  match p:
    case B.Track{+q0, +q1, +q2, +q3, +q4}:
      match c:
        case None{}:
          {==}
        case Some{B.Belt{+z0, +z1, +z2}}:
          track_no(M.meet(0n, dir, q2), q1, B.belt_of(f), z0, item, z1, e)
        case Some{B.Smelt{+z0, +z1, +z2, +z3, +z4}}:
          {==}
        case Some{B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}}:
          {==}
        case Some{B.Lanes{+z0, +z1, +z2, +z3, +z4}}:
          {==}
        case Some{B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}}:
          {==}
        case Some{B.Flips{+z0, +z1, +z2, +z3}}:
          {==}
        case Some{B.Lift{+z0, +z1, +z2}}:
          {==}
        case Some{B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}}:
          {==}
        case Some{B.Still{}}:
          {==}
    case B.Oven{+q0, +q1, +q2, +q3}:
      match c:
        case None{}:
          {==}
        case Some{B.Belt{+z0, +z1, +z2}}:
          {==}
        case Some{B.Smelt{+z0, +z1, +z2, +z3, +z4}}:
          oven_no(item, z0, z1, z2, z3, z4, e)
        case Some{B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}}:
          {==}
        case Some{B.Lanes{+z0, +z1, +z2, +z3, +z4}}:
          {==}
        case Some{B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}}:
          {==}
        case Some{B.Flips{+z0, +z1, +z2, +z3}}:
          {==}
        case Some{B.Lift{+z0, +z1, +z2}}:
          {==}
        case Some{B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}}:
          {==}
        case Some{B.Still{}}:
          {==}
    case B.Hub{+q0}:
      match c:
        case None{}:
          {==}
        case Some{B.Belt{+z0, +z1, +z2}}:
          {==}
        case Some{B.Smelt{+z0, +z1, +z2, +z3, +z4}}:
          {==}
        case Some{B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}}:
          Empty.absurd({B.taken(B.hub_take(z0, f, item, z4, z5, z6)) == False{} : Bool}, M.clash(Equal.sym(Bool, True{}, False{}, e)))
        case Some{B.Lanes{+z0, +z1, +z2, +z3, +z4}}:
          {==}
        case Some{B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}}:
          {==}
        case Some{B.Flips{+z0, +z1, +z2, +z3}}:
          {==}
        case Some{B.Lift{+z0, +z1, +z2}}:
          {==}
        case Some{B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}}:
          {==}
        case Some{B.Still{}}:
          {==}
    case B.Cross{+q0}:
      match c:
        case None{}:
          {==}
        case Some{B.Belt{+z0, +z1, +z2}}:
          {==}
        case Some{B.Smelt{+z0, +z1, +z2, +z3, +z4}}:
          {==}
        case Some{B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}}:
          {==}
        case Some{B.Lanes{+z0, +z1, +z2, +z3, +z4}}:
          lane_no(dir, q0, z0, z1, z2, z3, z4, item, tock, e)
        case Some{B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}}:
          {==}
        case Some{B.Flips{+z0, +z1, +z2, +z3}}:
          {==}
        case Some{B.Lift{+z0, +z1, +z2}}:
          {==}
        case Some{B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}}:
          {==}
        case Some{B.Still{}}:
          {==}
    case B.Span{+q0, +q1, +q2, +q3, +q4}:
      match c:
        case None{}:
          {==}
        case Some{B.Belt{+z0, +z1, +z2}}:
          {==}
        case Some{B.Smelt{+z0, +z1, +z2, +z3, +z4}}:
          {==}
        case Some{B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}}:
          {==}
        case Some{B.Lanes{+z0, +z1, +z2, +z3, +z4}}:
          {==}
        case Some{B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}}:
          guard_no(Nat.is_lt(Nat.add(z0, Nat.add(z1, z2)), 10n) && (B.link_of(f) || B.not_ahead(q2, dir)), B.stock_add(item, z0, z1, z2, z3, z4, z5, z6, z7), and_no(Nat.is_lt(Nat.add(z0, Nat.add(z1, z2)), 10n), B.link_of(f) || B.not_ahead(q2, dir), e))
        case Some{B.Flips{+z0, +z1, +z2, +z3}}:
          {==}
        case Some{B.Lift{+z0, +z1, +z2}}:
          {==}
        case Some{B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}}:
          {==}
        case Some{B.Still{}}:
          {==}
    case B.Gate{+q0, +q1, +q2}:
      {==}
    case B.Lifter{+q0, +q1, +q2}:
      {==}
    case B.Stack{+q0, +q1, +q2}:
      match c:
        case None{}:
          {==}
        case Some{B.Belt{+z0, +z1, +z2}}:
          {==}
        case Some{B.Smelt{+z0, +z1, +z2, +z3, +z4}}:
          {==}
        case Some{B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}}:
          {==}
        case Some{B.Lanes{+z0, +z1, +z2, +z3, +z4}}:
          {==}
        case Some{B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}}:
          {==}
        case Some{B.Flips{+z0, +z1, +z2, +z3}}:
          {==}
        case Some{B.Lift{+z0, +z1, +z2}}:
          {==}
        case Some{B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}}:
          tray_no(B.loads(q0), Nat.is_eq(z4, 0n), Nat.is_eq(z1, 0n) || B.is_item(z0, item), Nat.is_lt(z1, 10n), Bool.not(B.is_place(q1, B.index_of(f))), item, z1, z3, z4, z5, e)
        case Some{B.Still{}}:
          {==}
    case B.Sink{}:
      {==}
    case B.Fixed{}:
      {==}

# The block is not a sorter, a gate or the outside's sink.
def holder(p: B.Part) -> Bool:
  match p:
    case B.Gate{kind, set, near}:
      False{}
    case B.Sink{}:
      False{}
    case o:
      True{}

def refuses(p: B.Part, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Maybe<&2, Nat>, +c: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, +item: M.Item,
  +h: M.Yes(holder(p)), +e: {admits(Some{p}, dir, f, item) == False{} : Bool}) -> Refused(parts, cells, me, p, c, dir, f, item):
  match p:
    case B.Track{+q0, +q1, +q2, +q3, +q4}:
      take_no(B.Track{q0, q1, q2, q3, q4}, c, dir, f, item, False{}, e)
    case B.Oven{+q0, +q1, +q2, +q3}:
      take_no(B.Oven{q0, q1, q2, q3}, c, dir, f, item, False{}, e)
    case B.Hub{+q0}:
      take_no(B.Hub{q0}, c, dir, f, item, False{}, e)
    case B.Cross{+q0}:
      take_no(B.Cross{q0}, c, dir, f, item, False{}, e)
    case B.Span{+q0, +q1, +q2, +q3, +q4}:
      take_no(B.Span{q0, q1, q2, q3, q4}, c, dir, f, item, False{}, e)
    case B.Gate{+q0, +q1, +q2}:
      no_yes(Refused(parts, cells, me, B.Gate{q0, q1, q2}, c, dir, f, item), h)
    case B.Lifter{+q0, +q1, +q2}:
      take_no(B.Lifter{q0, q1, q2}, c, dir, f, item, False{}, e)
    case B.Stack{+q0, +q1, +q2}:
      take_no(B.Stack{q0, q1, q2}, c, dir, f, item, False{}, e)
    case B.Sink{}:
      no_yes(Refused(parts, cells, me, B.Sink{}, c, dir, f, item), h)
    case B.Fixed{}:
      take_no(B.Fixed{}, c, dir, f, item, False{}, e)

# A conveyor of any kind takes nothing from the block it points at.
def head_on(+speed: U32, +armored: Bool, rot: Game.Rot, +front: Maybe<&2, Nat>, +aligned: Bool, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Maybe<&2, Nat>, +c: Maybe<&2, B.Cell>, +f: B.From, +item: M.Item) ->
    Refused(parts, cells, me, B.Track{speed, armored, rot, front, aligned}, c, B.back(rot), f, item):
  match rot:
    case Game.East{}:
      refuses(B.Track{speed, armored, Game.East{}, front, aligned}, parts, cells, me, c, Game.West{}, f, item, {==}, {==})
    case Game.North{}:
      refuses(B.Track{speed, armored, Game.North{}, front, aligned}, parts, cells, me, c, Game.South{}, f, item, {==}, {==})
    case Game.West{}:
      refuses(B.Track{speed, armored, Game.West{}, front, aligned}, parts, cells, me, c, Game.East{}, f, item, {==}, {==})
    case Game.South{}:
      refuses(B.Track{speed, armored, Game.South{}, front, aligned}, parts, cells, me, c, Game.North{}, f, item, {==}, {==})

# An armored conveyor takes from a side only what a conveyor hands it.
def armored_side(+speed: U32, +rot: Game.Rot, +front: Maybe<&2, Nat>, +aligned: Bool, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Maybe<&2, Nat>, +c: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, +item: M.Item,
  +side: {M.meet(0n, dir, rot) == M.Into{0n, True{}} : M.Exit}, +belt: {B.belt_of(f) == False{} : Bool}) ->
    Refused(parts, cells, me, B.Track{speed, True{}, rot, front, aligned}, c, dir, f, item):
  refuses(B.Track{speed, True{}, rot, front, aligned}, parts, cells, me, c, dir, f, item, {==},
    (%Equal.sym(M.Exit, M.meet(0n, dir, rot), M.Into{0n, True{}}, side) : {enters(_, True{}, B.belt_of(f)) == False{} : Bool}
    %Equal.sym(Bool, B.belt_of(f), False{}, belt) : {enters(M.Into{0n, True{}}, True{}, _) == False{} : Bool}
    {==}))

# A bridge or phase conveyor without a link takes only what comes along a link.
def unlinked(+phase: Bool, +powered: Bool, +open: B.Sides, +near: +List<B.Way>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Maybe<&2, Nat>, +c: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, +item: M.Item,
  +e: {B.link_of(f) == False{} : Bool}) -> Refused(parts, cells, me, B.Span{phase, powered, None{}, open, near}, c, dir, f, item):
  refuses(B.Span{phase, powered, None{}, open, near}, parts, cells, me, c, dir, f, item, {==},
    (%Equal.sym(Bool, B.link_of(f), False{}, e) : {(_ || False{}) == False{} : Bool}
    {==}))

# A linked one takes nothing from the side its link points to.
def link_side(+phase: Bool, +powered: Bool, +k: Nat, d: Game.Rot, +open: B.Sides, +near: +List<B.Way>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Maybe<&2, Nat>, +c: Maybe<&2, B.Cell>, +f: B.From, +item: M.Item,
  +e: {B.link_of(f) == False{} : Bool}) -> Refused(parts, cells, me, B.Span{phase, powered, Some{B.Way{k, d}}, open, near}, c, B.back(d), f, item):
  match d:
    case Game.East{}:
      refuses(B.Span{phase, powered, Some{B.Way{k, Game.East{}}}, open, near}, parts, cells, me, c, Game.West{}, f, item, {==},
        (%Equal.sym(Bool, B.link_of(f), False{}, e) : {(_ || False{}) == False{} : Bool}
        {==}))
    case Game.North{}:
      refuses(B.Span{phase, powered, Some{B.Way{k, Game.North{}}}, open, near}, parts, cells, me, c, Game.South{}, f, item, {==},
        (%Equal.sym(Bool, B.link_of(f), False{}, e) : {(_ || False{}) == False{} : Bool}
        {==}))
    case Game.West{}:
      refuses(B.Span{phase, powered, Some{B.Way{k, Game.West{}}}, open, near}, parts, cells, me, c, Game.East{}, f, item, {==},
        (%Equal.sym(Bool, B.link_of(f), False{}, e) : {(_ || False{}) == False{} : Bool}
        {==}))
    case Game.South{}:
      refuses(B.Span{phase, powered, Some{B.Way{k, Game.South{}}}, open, near}, parts, cells, me, c, Game.North{}, f, item, {==},
        (%Equal.sym(Bool, B.link_of(f), False{}, e) : {(_ || False{}) == False{} : Bool}
        {==}))

# A smelter takes no silicon; an unloader, a node and any other block without a cell take nothing.
def no_silicon(+powered: Bool, +gain: U32, +full: U32, +near: +List<B.Way>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Maybe<&2, Nat>, +c: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From) ->
    Refused(parts, cells, me, B.Oven{powered, gain, full, near}, c, dir, f, M.Silicon{}):
  refuses(B.Oven{powered, gain, full, near}, parts, cells, me, c, dir, f, M.Silicon{}, {==}, {==})

def unloader_takes_nothing(+set: Maybe<&2, M.Item>, +unit: U32, +full: U32, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Maybe<&2, Nat>, +c: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, +item: M.Item) ->
    Refused(parts, cells, me, B.Lifter{set, unit, full}, c, dir, f, item):
  {==}

def node_takes_nothing(+rot: Game.Rot, +set: Maybe<&2, M.Item>, +tile: B.Tile, +timing: M.Timing, +places: +List<B.Tile>, +i: Nat, +on: Bool, +ws: +List<B.Way>,
  +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Maybe<&2, Nat>, +c: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, +item: M.Item) ->
    Refused(parts, cells, me, B.part_of(B.Node{}, rot, set, tile, timing, places, i, on, ws), c, dir, f, item):
  {==}

# ---- Neighbours touch ----

def on_side(s: Maybe<&2, Game.Rot>, d: Game.Rot) -> Bool:
  match s:
    case None{}:
      False{}
    case Some{e}:
      P.same_rot(e, d)

def touches(q: Maybe<&2, B.Tile>, +p: B.Tile, +d: Game.Rot) -> Bool:
  match q:
    case None{}:
      False{}
    case Some{q}:
      on_side(B.touching(p, q), d)

# Every way leads to a tile that touches p on that side.
def beside(ws: +List<B.Way>, +places: +List<B.Tile>, +p: B.Tile) -> Bool:
  match ws:
    case Nil{}:
      True{}
    case Con{B.Way{+k, +d}, rest}:
      touches(List.get(&2, B.Tile, places, k), p, d) && beside(rest, places, p)

def skip(k: Nat, xs: +List<B.Tile>) -> +List<B.Tile>:
  match k xs:
    case 0n xs:
      xs
    case 1n+j Nil{}:
      Nil{}
    case 1n+j Con{x, r}:
      skip(j, r)

def tail_of(xs: +List<B.Tile>) -> +List<B.Tile>:
  match xs:
    case Nil{}:
      Nil{}
    case Con{x, r}:
      r

def head_of(xs: +List<B.Tile>) -> Maybe<&2, B.Tile>:
  match xs:
    case Nil{}:
      None{}
    case Con{x, r}:
      Some{x}

def skip_head(k: Nat, xs: +List<B.Tile>) -> {List.get(&2, B.Tile, xs, k) == head_of(skip(k, xs)) : Maybe<&2, B.Tile>}:
  match k xs:
    case 0n Nil{}:
      {==}
    case 0n Con{x, r}:
      {==}
    case 1n+j Nil{}:
      {==}
    case 1n+j Con{x, r}:
      skip_head(j, r)

def skip_tail(k: Nat, xs: +List<B.Tile>) -> {skip(1n+k, xs) == tail_of(skip(k, xs)) : +List<B.Tile>}:
  match k xs:
    case 0n Nil{}:
      {==}
    case 0n Con{x, r}:
      {==}
    case 1n+j Nil{}:
      {==}
    case 1n+j Con{x, r}:
      skip_tail(j, r)

def same_rot_self(d: Game.Rot) -> M.Yes(P.same_rot(d, d)):
  match d:
    case Game.East{}:
      {==}
    case Game.North{}:
      {==}
    case Game.West{}:
      {==}
    case Game.South{}:
      {==}

def way_beside(s: Maybe<&2, Game.Rot>, +k: Nat, +rest: +List<B.Way>, +places: +List<B.Tile>, +p: B.Tile, +q: B.Tile,
  +e: {B.touching(p, q) == s : Maybe<&2, Game.Rot>}, +g: {List.get(&2, B.Tile, places, k) == Some{q} : Maybe<&2, B.Tile>}, +h: M.Yes(beside(rest, places, p))) ->
    M.Yes(beside(B.way_if(s, k, rest), places, p)):
  match s:
    case None{}:
      h
    case Some{+d}:
      M.joined(touches(List.get(&2, B.Tile, places, k), p, d), beside(rest, places, p),
        (%Equal.sym(Maybe<&2, B.Tile>, List.get(&2, B.Tile, places, k), Some{q}, g) : M.Yes(touches(_, p, d))
        %Equal.sym(Maybe<&2, Game.Rot>, B.touching(p, q), Some{d}, e) : M.Yes(on_side(_, d))
        same_rot_self(d)), h)

def near_from(qs: +List<B.Tile>, +k: Nat, +p: B.Tile, +places: +List<B.Tile>, +e: {skip(k, places) == qs : +List<B.Tile>}) -> M.Yes(beside(B.near(qs, k, p), places, p)):
  match qs:
    case Nil{}:
      {==}
    case Con{+q, +rest}:
      way_beside(B.touching(p, q), k, B.near(rest, 1n+k, p), places, p, q, {==},
        (%e : {List.get(&2, B.Tile, places, k) == head_of(_) : Maybe<&2, B.Tile>}
        skip_head(k, places)),
        near_from(rest, 1n+k, p, places, (%e : {skip(1n+k, places) == tail_of(_) : +List<B.Tile>}
          skip_tail(k, places))))

def near_touches(+places: +List<B.Tile>, +p: B.Tile) -> M.Yes(beside(B.near(places, 0n, p), places, p)):
  near_from(places, 0n, p, places, {==})

def way_ok(w: Maybe<&2, B.Way>, +places: +List<B.Tile>, +p: B.Tile) -> Bool:
  match w:
    case None{}:
      True{}
    case Some{B.Way{k, d}}:
      touches(List.get(&2, B.Tile, places, k), p, d)

def nth_beside(ws: +List<B.Way>, n: Nat, +places: +List<B.Tile>, +p: B.Tile, +h: M.Yes(beside(ws, places, p))) -> M.Yes(way_ok(B.nth(ws, n), places, p)):
  match ws n:
    case Nil{} n:
      {==}
    case Con{B.Way{+k, +d}, Nil{}} n:
      M.left(touches(List.get(&2, B.Tile, places, k), p, d), True{}, h)
    case Con{B.Way{+k, +d}, Con{+y, +r}} 0n:
      M.left(touches(List.get(&2, B.Tile, places, k), p, d), beside(Con{y, r}, places, p), h)
    case Con{B.Way{+k, +d}, Con{+y, +r}} 1n+m:
      nth_beside(Con{y, r}, m, places, p, M.right(touches(List.get(&2, B.Tile, places, k), p, d), beside(Con{y, r}, places, p), h))

def drop_beside(ws: +List<B.Way>, n: Nat, +places: +List<B.Tile>, +p: B.Tile, +h: M.Yes(beside(ws, places, p))) -> M.Yes(beside(B.drop(ws, n), places, p)):
  match ws n:
    case Nil{} n:
      {==}
    case Con{+w, Nil{}} n:
      {==}
    case Con{B.Way{+k, +d}, Con{+y, +r}} 0n:
      M.right(touches(List.get(&2, B.Tile, places, k), p, d), beside(Con{y, r}, places, p), h)
    case Con{B.Way{+k, +d}, Con{+y, +r}} 1n++m:
      M.joined(touches(List.get(&2, B.Tile, places, k), p, d), beside(B.drop(Con{y, r}, m), places, p),
        M.left(touches(List.get(&2, B.Tile, places, k), p, d), beside(Con{y, r}, places, p), h),
        drop_beside(Con{y, r}, m, places, p, M.right(touches(List.get(&2, B.Tile, places, k), p, d), beside(Con{y, r}, places, p), h)))

def cons_beside(w: Maybe<&2, B.Way>, +ws: +List<B.Way>, +places: +List<B.Tile>, +p: B.Tile, +a: M.Yes(way_ok(w, places, p)), +b: M.Yes(beside(ws, places, p))) ->
    M.Yes(beside(B.cons_way(w, ws), places, p)):
  match w:
    case None{}:
      b
    case Some{B.Way{+k, +d}}:
      M.joined(touches(List.get(&2, B.Tile, places, k), p, d), beside(ws, places, p), a, b)

# In whatever order luck puts them.
def permute_beside(codes: +List<Nat>, +ws: +List<B.Way>, +places: +List<B.Tile>, +p: B.Tile, +h: M.Yes(beside(ws, places, p))) -> M.Yes(beside(B.permute(codes, ws), places, p)):
  match codes:
    case Nil{}:
      h
    case Con{+c, +cs}:
      cons_beside(B.nth(ws, c), B.permute(cs, B.drop(ws, c)), places, p, nth_beside(ws, c, places, p, h),
        permute_beside(cs, B.drop(ws, c), places, p, drop_beside(ws, c, places, p, h)))

# The block one step in direction d.
def side_ok(k: Maybe<&2, Nat>, +d: Game.Rot, +places: +List<B.Tile>, +p: B.Tile) -> Bool:
  match k:
    case None{}:
      True{}
    case Some{k}:
      touches(List.get(&2, B.Tile, places, k), p, d)

def set4_ok(f: B.Four, d: Game.Rot, +k: Nat, x: Game.Rot, +places: +List<B.Tile>, +p: B.Tile, +a: M.Yes(touches(List.get(&2, B.Tile, places, k), p, d)), +b: M.Yes(side_ok(B.pick4(f, x), x, places, p))) ->
    M.Yes(side_ok(B.pick4(B.set4(f, d, k), x), x, places, p)):
  match f d x:
    case B.Four{e, n, w, s} Game.East{} Game.East{}:
      a
    case B.Four{e, n, w, s} Game.East{} Game.North{}:
      b
    case B.Four{e, n, w, s} Game.East{} Game.West{}:
      b
    case B.Four{e, n, w, s} Game.East{} Game.South{}:
      b
    case B.Four{e, n, w, s} Game.North{} Game.East{}:
      b
    case B.Four{e, n, w, s} Game.North{} Game.North{}:
      a
    case B.Four{e, n, w, s} Game.North{} Game.West{}:
      b
    case B.Four{e, n, w, s} Game.North{} Game.South{}:
      b
    case B.Four{e, n, w, s} Game.West{} Game.East{}:
      b
    case B.Four{e, n, w, s} Game.West{} Game.North{}:
      b
    case B.Four{e, n, w, s} Game.West{} Game.West{}:
      a
    case B.Four{e, n, w, s} Game.West{} Game.South{}:
      b
    case B.Four{e, n, w, s} Game.South{} Game.East{}:
      b
    case B.Four{e, n, w, s} Game.South{} Game.North{}:
      b
    case B.Four{e, n, w, s} Game.South{} Game.West{}:
      b
    case B.Four{e, n, w, s} Game.South{} Game.South{}:
      a

def no_side(x: Game.Rot, +places: +List<B.Tile>, +p: B.Tile) -> M.Yes(side_ok(B.pick4(B.Four{None{}, None{}, None{}, None{}}, x), x, places, p)):
  match x:
    case Game.East{}:
      {==}
    case Game.North{}:
      {==}
    case Game.West{}:
      {==}
    case Game.South{}:
      {==}

def four_ok(ws: +List<B.Way>, +x: Game.Rot, +places: +List<B.Tile>, +p: B.Tile, +h: M.Yes(beside(ws, places, p))) -> M.Yes(side_ok(B.pick4(B.four(ws), x), x, places, p)):
  match ws:
    case Nil{}:
      no_side(x, places, p)
    case Con{B.Way{+k, +d}, +rest}:
      set4_ok(B.four(rest), d, k, x, places, p, M.left(touches(List.get(&2, B.Tile, places, k), p, d), beside(rest, places, p), h),
        four_ok(rest, x, places, p, M.right(touches(List.get(&2, B.Tile, places, k), p, d), beside(rest, places, p), h)))

def four_local(+f: B.Four, +places: +List<B.Tile>, +p: B.Tile) -> Bool:
  side_ok(B.pick4(f, Game.East{}), Game.East{}, places, p) && (side_ok(B.pick4(f, Game.North{}), Game.North{}, places, p) &&
    (side_ok(B.pick4(f, Game.West{}), Game.West{}, places, p) && side_ok(B.pick4(f, Game.South{}), Game.South{}, places, p)))

# What a block of the site hands to, or takes from, without a link: only blocks that touch it.
def local(q: B.Part, +places: +List<B.Tile>, +p: B.Tile) -> Bool:
  match q:
    case B.Track{speed, armored, rot, front, aligned}:
      side_ok(front, rot, places, p)
    case B.Oven{powered, gain, full, near}:
      beside(near, places, p)
    case B.Hub{near}:
      beside(near, places, p)
    case B.Cross{+near}:
      four_local(near, places, p)
    case B.Span{phase, powered, to, open, near}:
      beside(near, places, p)
    case B.Gate{kind, set, near}:
      four_local(near, places, p)
    case B.Stack{dock, front, near}:
      beside(near, places, p)
    case o:
      True{}

def four_all(+ws: +List<B.Way>, +places: +List<B.Tile>, +p: B.Tile, +h: M.Yes(beside(ws, places, p))) -> M.Yes(four_local(B.four(ws), places, p)):
  +s = {side_ok(B.pick4(B.four(ws), Game.South{}), Game.South{}, places, p) : Bool}
  +w = {side_ok(B.pick4(B.four(ws), Game.West{}), Game.West{}, places, p) : Bool}
  +n = {side_ok(B.pick4(B.four(ws), Game.North{}), Game.North{}, places, p) : Bool}
  M.joined(side_ok(B.pick4(B.four(ws), Game.East{}), Game.East{}, places, p), n && (w && s), four_ok(ws, Game.East{}, places, p, h),
    M.joined(n, w && s, four_ok(ws, Game.North{}, places, p, h), M.joined(w, s, four_ok(ws, Game.West{}, places, p, h), four_ok(ws, Game.South{}, places, p, h))))

def part_local(b: B.Block, +rot: Game.Rot, +set: Maybe<&2, M.Item>, +t: B.Tile, timing: M.Timing, +places: +List<B.Tile>, +i: Nat, +on: Bool, +ws: +List<B.Way>, +p: B.Tile,
  +h: M.Yes(beside(ws, places, p))) -> M.Yes(local(B.part_of(b, rot, set, t, timing, places, i, on, ws), places, p)):
  match b:
    case B.Smelter{}:
      match timing:
        case M.Float{}:
          h
        case M.Nominal{}:
          h
    case B.Node{}:
      {==}
    case B.Conveyor{}:
      four_ok(ws, rot, places, p, h)
    case B.Titanium{}:
      four_ok(ws, rot, places, p, h)
    case B.Armored{}:
      four_ok(ws, rot, places, p, h)
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      four_all(ws, places, p, h)
    case B.Bridge{}:
      h
    case B.Phase{}:
      h
    case B.Sorter{}:
      four_all(ws, places, p, h)
    case B.Inverted{}:
      four_all(ws, places, p, h)
    case B.Router{}:
      h
    case B.Distributor{}:
      h
    case B.Overflow{}:
      four_all(ws, places, p, h)
    case B.Underflow{}:
      four_all(ws, places, p, h)
    case B.Unloader{}:
      match timing:
        case M.Float{}:
          {==}
        case M.Nominal{}:
          {==}
    case B.Driver{}:
      {==}
    case B.Void{}:
      {==}

def all_local(qs: +List<B.Part>, ts: +List<B.Tile>, +places: +List<B.Tile>) -> Bool:
  match qs ts:
    case Con{q, r} Con{t, s}:
      local(q, places, t) && all_local(r, s, places)
    case Nil{} Nil{}:
      True{}
    case _ _:
      False{}

# For either timing and every luck, before plastanium conveyors are put in: every block of a
# site is wired only to blocks that touch it. A bridge's link is the only other way on.
def parts_local(ts: +List<B.Tile>, +k: Nat, +places: +List<B.Tile>, +timing: M.Timing, +on: +List<Bool>, +orders: +List<B.Row>) ->
    M.Yes(all_local(B.parts(ts, k, places, timing, on, orders), ts, places)):
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +rest}:
      +ws = B.permute(B.row_at(orders, k), B.near(places, 0n, t))
      +q = B.part_of(B.block_of(t), B.rot_of(t), B.set_of(t), t, timing, places, k, B.bool_at(on, k), ws)
      M.joined(local(q, places, t), all_local(B.parts(rest, 1n+k, places, timing, on, orders), rest, places),
        part_local(B.block_of(t), B.rot_of(t), B.set_of(t), t, timing, places, k, B.bool_at(on, k), ws, t,
          permute_beside(B.row_at(orders, k), B.near(places, 0n, t), places, t, near_touches(places, t))),
        parts_local(rest, 1n+k, places, timing, on, orders))
