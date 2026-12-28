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

def silicon_out(k: Kinds, ok: Bool) -> Bool:
  imp(allow(k, M.Silicon{}), ok)

# The block at i hands nothing to where it is not marked.
def sends(+parts: +List<B.Part>, +ms: +List<Mark>, +i: Nat, p: B.Part, +m: Mark) -> Bool:
  match p:
    case B.Track{speed, armored, rot, front, aligned}:
      flow(parts, ms, main_of(m), front, rot, B.From{i, True{}, False{}, False{}, False{}, False{}})
    case B.Oven{powered, gain, full, near}:
      imp(fed(powered, main_of(m)), allow(main_of(m), M.Silicon{})) &&
        around(near, B.all_sides(), parts, ms, main_of(m), B.plain(i))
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
    case B.Stack{dock, front, near}:
      around(near, B.all_sides(), parts, ms, main_of(m), B.plain(i)) && shunt(main_of(m), mark_at(ms, front))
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
      held_ok(main_of(m), last)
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
      (allowed(main_of(m), item, n, l), mass_up(p, m, B.Tray{last, count, full, cool, warm, turn},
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
