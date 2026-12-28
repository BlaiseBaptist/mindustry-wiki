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
