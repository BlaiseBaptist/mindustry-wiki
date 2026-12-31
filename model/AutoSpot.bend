import Base
import ./Arith.bend as A
import ./AutoLine.bend as Li
import ./AutoSums.bend as Su
import ./Blocks.bend as B
import ./Craft.bend as Cr
import ./Drift.bend as Dr
import ./Game.bend as Game
import ./Law.bend as L
import ./Machine.bend as M
import ./Moves.bend as Mo
import ./Order.bend as Or
import ./PhaseEnd.bend as En
import ./Stock.bend as St
import ./Timing.bend as T

# What is known about every block of a print during a tick, for any print: a
# list of spots next to the lists of parts and cells.

# ---- Belts ----

# quick: a titanium or armored belt, else a conveyor.
def by(quick: Bool, a: Nat, b: Nat) -> Nat:
  match quick:
    case True{}:
      a
    case False{}:
      b

# Updates between two items.
def apart(quick: Bool) -> Nat:
  by(quick, 5n, 12n)

# An item is through after 1 + this many updates: from the start, from the middle.
def whole(quick: Bool) -> Nat:
  by(quick, 12n, 28n)

def half(quick: Bool) -> Nat:
  by(quick, 6n, 14n)

# With no more updates than this to go an item leaves room behind it, or at the side.
def room(quick: Bool, side: Bool) -> Nat:
  match side:
    case False{}:
      by(quick, 7n, 17n)
    case True{}:
      by(quick, 3n, 8n)

def speed(quick: Bool) -> U32:
  match quick:
    case True{}:
      43003360
    case False{}:
      18790482

# ---- Spots ----

# fresh: still to be updated in this tick. did: it worked in this tick.
# out: the outlet of a smelter, g: how many 5-tick rounds an item of it takes there.
# steps of the craft are done, rest + 1 are to come. h: the credit of a line.
# s: an outlet is open again in s ticks (counted from the last tick's end).
# Link: a linked phase conveyor at an inlet with n items; it sends one when its count,
# odd or not, reaches 2, and counts only once it had an update (had). far: its end.
# Tail: that end. h: the credit of the line. r: how many of the next items the inlet may refuse.
type Spot is Data:
  Melt{fresh: Bool, did: Bool, out: Nat, g: Nat, coal: Nat, sand: Nat, made: Nat, steps: Nat, rest: Nat}
  Head{fresh: Bool, item: M.Item, quick: Bool, due: Dr.Due, h: Nat}
  Drain{fresh: Bool, quick: Bool, side: Bool, due: Dr.Due, s: Nat}
  Link{fresh: Bool, item: M.Item, n: Nat, odd: Bool, had: Bool, far: Nat}
  Tail{fresh: Bool, item: M.Item, n: Nat, r: Nat, h: Nat, from: Nat}
  Idle{fresh: Bool}
  Rest{}

# What doesn't change while the print runs. now: the number of the tick.
# How much credit a head may have: any, or at most c for coal and s for sand.
type Caps is Data:
  Free{}
  Tied{c: Nat, s: Nat}

type Rule is Data:
  Rule{t: M.Timing, o: U32, g: U32, vq: Nat, vs: Nat, m: Nat, owed: Nat, now: Nat, cap: Caps}

def r_t(e: Rule) -> M.Timing:
  match e:
    case Rule{t, o, g, vq, vs, m, owed, now, cap}:
      t

def r_o(e: Rule) -> U32:
  match e:
    case Rule{t, o, g, vq, vs, m, owed, now, cap}:
      o

def r_g(e: Rule) -> U32:
  match e:
    case Rule{t, o, g, vq, vs, m, owed, now, cap}:
      g

def r_v(e: Rule, quick: Bool) -> Nat:
  match e:
    case Rule{t, o, g, vq, vs, m, owed, now, cap}:
      by(quick, vq, vs)

def r_m(e: Rule) -> Nat:
  match e:
    case Rule{t, o, g, vq, vs, m, owed, now, cap}:
      m

def r_owed(e: Rule) -> Nat:
  match e:
    case Rule{t, o, g, vq, vs, m, owed, now, cap}:
      owed

def r_cap(e: Rule) -> Caps:
  match e:
    case Rule{t, o, g, vq, vs, m, owed, now, cap}:
      cap

def Under(a: Caps, item: M.Item, +h: Nat) -> Data:
  match a item:
    case Free{} i:
      Unit
    case Tied{+c, +s} M.Coal{}:
      T.Le(h, c)
    case Tied{+c, +s} M.Sand{}:
      T.Le(h, s)
    case Tied{+c, +s} M.Silicon{}:
      Unit

def under_low(a: Caps, item: M.Item, +h: Nat, +g: Nat, +le: T.Le(g, h), +u: Under(a, item, h)) -> Under(a, item, g):
  match a item:
    case Free{} i:
      Unit{}
    case Tied{+c, +s} M.Coal{}:
      A.le_trans(g, h, c, le, u)
    case Tied{+c, +s} M.Sand{}:
      A.le_trans(g, h, s, le, u)
    case Tied{+c, +s} M.Silicon{}:
      Unit{}

def under_none(+a: Caps, +item: M.Item, +h: Nat, +u: Under(a, item, h)) -> Under(a, item, 0n):
  under_low(a, item, h, 0n, A.zero_le(h), u)

def r_now(e: Rule) -> Nat:
  match e:
    case Rule{t, o, g, vq, vs, m, owed, now, cap}:
      now

# ---- Reading parts and cells ----

def near_of(p: B.Part) -> +List<B.Way>:
  match p:
    case B.Oven{powered, gain, full, near}:
      near
    case B.Span{phase, powered, to, open, near}:
      near
    case o:
      Nil{}

def armored_of(p: B.Part) -> Bool:
  match p:
    case B.Track{speed, armored, rot, front, aligned}:
      armored
    case o:
      False{}

def rot_of(p: B.Part) -> Game.Rot:
  match p:
    case B.Track{speed, armored, rot, front, aligned}:
      rot
    case o:
      Game.East{}

def front_of(p: B.Part) -> Maybe<&2, Nat>:
  match p:
    case B.Track{speed, armored, rot, front, aligned}:
      front
    case o:
      None{}

# The item sinks, and what else does nothing when it is updated.
def is_end(p: B.Part) -> Bool:
  match p:
    case B.Sink{}:
      True{}
    case B.Fixed{}:
      True{}
    case o:
      False{}

def is_track(p: B.Part) -> Bool:
  match p:
    case B.Track{speed, armored, rot, front, aligned}:
      True{}
    case o:
      False{}

def clock_of(c: B.Cell) -> U32:
  match c:
    case B.Smelt{coal, sand, made, p, turn}:
      p
    case o:
      0

def turn_of(c: B.Cell) -> Nat:
  match c:
    case B.Smelt{coal, sand, made, p, turn}:
      turn
    case o:
      0n

def load_of(c: B.Cell) -> M.Load:
  match c:
    case B.Belt{load, low, nap}:
      load
    case o:
      M.Empty{}

def low_of(c: B.Cell) -> U32:
  match c:
    case B.Belt{load, low, nap}:
      low
    case o:
      0

def nap_of(c: B.Cell) -> Nat:
  match c:
    case B.Belt{load, low, nap}:
      nap
    case o:
      0n

# Of a phase conveyor: the way of its link, and its open sides.
def aim_of(p: B.Part) -> Game.Rot:
  match p:
    case B.Span{phase, powered, Some{B.Way{to, dir}}, open, near}:
      dir
    case o:
      Game.North{}

def open_of(p: B.Part) -> B.Sides:
  match p:
    case B.Span{phase, powered, to, open, near}:
      open
    case o:
      En.open3()

def power_of(p: B.Part) -> Bool:
  match p:
    case B.Span{phase, powered, to, open, near}:
      powered
    case o:
      True{}

def take_of(c: B.Cell) -> M.Item:
  match c:
    case B.Stock{sand, coal, silicon, take, turn, buffer, count, had}:
      take
    case o:
      M.Sand{}

def scan_of(c: B.Cell) -> Nat:
  match c:
    case B.Stock{sand, coal, silicon, take, turn, buffer, count, had}:
      turn
    case o:
      0n

def count_of(c: B.Cell) -> Nat:
  match c:
    case B.Stock{sand, coal, silicon, take, turn, buffer, count, had}:
      count
    case o:
      0n

def had_of(c: B.Cell) -> Bool:
  match c:
    case B.Stock{sand, coal, silicon, take, turn, buffer, count, had}:
      had
    case o:
      False{}

def ore(item: M.Item) -> En.Ore:
  match item:
    case M.Coal{}:
      En.Coal{}
    case o:
      En.Sand{}

def span_part(+far: Nat, +p: B.Part) -> B.Part:
  B.Span{True{}, True{}, Some{B.Way{far, aim_of(p)}}, open_of(p), near_of(p)}

# The end: its link comes in from the south, and nothing else is there.
def exit_part(+p: B.Part) -> B.Part:
  B.Span{True{}, power_of(p), None{}, En.open3(), near_of(p)}

def stock_cell(+item: M.Item, +n: Nat, +count: Nat, +had: Bool, +c: B.Cell) -> B.Cell:
  En.stock(ore(item), n, take_of(c), scan_of(c), count, had)

def is_melt(c: B.Cell) -> Bool:
  match c:
    case B.Smelt{coal, sand, made, p, turn}:
      True{}
    case o:
      False{}

def oven_part(+t: M.Timing, +p: B.Part) -> B.Part:
  B.Oven{True{}, Cr.gain(t), Cr.full(t), near_of(p)}

def belt_part(+quick: Bool, +p: B.Part) -> B.Part:
  B.Track{speed(quick), armored_of(p), rot_of(p), front_of(p), False{}}

def belt_cell(+c: B.Cell) -> B.Cell:
  B.Belt{load_of(c), low_of(c), nap_of(c)}

# The clock after a tick in which the smelter worked or not.
def moved(did: Bool, +t: M.Timing, p: U32) -> U32:
  match did:
    case True{}:
      T.pace(t, p)
    case False{}:
      p

# ---- What fits ----

# c0: the cell when the tick began.
def Melts(+e: Rule, +part: B.Part, +cell: B.Cell, +c0: B.Cell, +fresh: Bool, +did: Bool, +coal: Nat, +sand: Nat, +made: Nat, +steps: Nat, +rest: Nat) -> Data:
  M.Both({part == oven_part(r_t(e), part) : B.Part}, M.Both({cell == B.Smelt{coal, sand, made, clock_of(cell), turn_of(cell)} : B.Cell},
    M.Both(M.Both(T.Le(coal, 10n), T.Le(sand, 10n)), M.Both(Cr.Craft(r_t(e), rest, clock_of(cell)), M.Both({Nat.add(steps, rest) == 39n : Nat},
      M.Both(M.Both(M.Yes(is_melt(c0)), {clock_of(cell) == moved(did, r_t(e), clock_of(c0)) : U32}), M.No(fresh && did)))))))

# A belt with items of one kind and their deadlines. low may be old: it is where the rear item was or ahead of it.
def Runs(+e: Rule, +item: M.Item, +quick: Bool, +part: B.Part, +cell: B.Cell, +due: Dr.Due) -> Data:
  M.Both({part == belt_part(quick, part) : B.Part}, M.Both({cell == belt_cell(cell) : B.Cell},
    M.Both(Dr.Row(r_o(e), r_v(e, quick), apart(quick), item, due, load_of(cell)),
      M.Both(T.Le(Dr.rear(due), 1n+Dr.roof(Dr.many(due), whole(quick), apart(quick))),
        M.Both(T.Le(T.val(Dr.lowest(load_of(cell))), T.val(low_of(cell))), St.OneOf({nap_of(cell) == 0n : Nat}, {due == Dr.D0{} : Dr.Due}))))))

# What an item is worth in steps of a craft, and how many of it one takes.
def worth(item: M.Item) -> Nat:
  match item:
    case M.Coal{}:
      40n
    case M.Sand{}:
      20n
    case M.Silicon{}:
      0n

def need(item: M.Item) -> Nat:
  match item:
    case M.Coal{}:
      1n
    case M.Sand{}:
      2n
    case M.Silicon{}:
      0n

# How long the last item has still to go after this tick's update.
def togo(fresh: Bool, r: Nat) -> Nat:
  match fresh:
    case True{}:
      A.pred(r)
    case False{}:
      r

# A belt nobody uses, or a block that does nothing.
def Lazy(+part: B.Part, +cell: B.Cell) -> Data:
  St.OneOf(M.Both(M.Yes(is_track(part)), {cell == B.Belt{M.Empty{}, M.one(), nap_of(cell)} : B.Cell}), M.Both(M.Yes(is_end(part)), {cell == B.Still{} : B.Cell}))

# In the first tick no phase conveyor had an update before.
def Kept(fresh: Bool, +had: Bool, +c0: B.Cell) -> Data:
  match fresh:
    case True{}:
      {had == had_of(c0) : Bool}
    case False{}:
      Unit

def Fit(+e: Rule, +part: B.Part, spot: Spot, +cell: B.Cell, +c0: B.Cell) -> Data:
  match spot:
    case Melt{+fresh, +did, out, g, +coal, +sand, +made, +steps, +rest}:
      Melts(e, part, cell, c0, fresh, did, coal, sand, made, steps, rest)
    case Head{+fresh, +item, +quick, +due, +h}:
      M.Both(M.Both(M.No(is_melt(c0)), Under(r_cap(e), item, h)), M.Both(Runs(e, item, quick, part, cell, due),
        Li.Calm(h, r_owed(e), Nat.mul(r_m(e), worth(item)), room(quick, False{}), 0n, togo(fresh, Dr.rear(due)))))
    case Drain{+fresh, +quick, +side, +due, +s}:
      M.Both(M.No(is_melt(c0)), M.Both(Runs(e, M.Silicon{}, quick, part, cell, due),
        M.Both(T.Le(1n+Dr.rear(due), Nat.add(Nat.add(room(quick, side), s), M.ones(fresh))), {B.rem5(Nat.add(s, r_now(e))) == 0n : Nat})))
    case Link{+fresh, +item, +n, +odd, +had, +far}:
      M.Both(M.No(is_melt(c0)), M.Both(M.Both({part == span_part(far, part) : B.Part}, {cell == stock_cell(item, n, M.ones(odd), had, cell) : B.Cell}), M.Both(T.Le(n, 10n), Kept(fresh, had, c0))))
    case Tail{+fresh, +item, +n, +r, +h, +from}:
      M.Both(M.Both(M.No(is_melt(c0)), Under(r_cap(e), item, h)), M.Both(M.Both({part == exit_part(part) : B.Part}, {cell == stock_cell(item, n, count_of(cell), had_of(cell), cell) : B.Cell}),
        M.Both(T.Le(n, 10n), T.Le(Nat.add(h, Nat.mul(r, r_owed(e))), Nat.mul(5n, Nat.mul(r_m(e), worth(item)))))))
    case Idle{fresh}:
      M.Both(M.No(is_melt(c0)), Lazy(part, cell))
    case Rest{}:
      M.Both(M.No(is_melt(c0)), M.Both(M.No(is_melt(cell)), M.No(B.cell_asleep(cell))))

# ---- Who is still to be updated ----

def fresh_of(x: Spot) -> Bool:
  match x:
    case Melt{fresh, did, out, g, coal, sand, made, steps, rest}:
      fresh
    case Head{fresh, item, quick, due, h}:
      fresh
    case Drain{fresh, quick, side, due, s}:
      fresh
    case Link{fresh, item, n, odd, had, far}:
      fresh
    case Tail{fresh, item, n, r, h, from}:
      fresh
    case Idle{fresh}:
      fresh
    case Rest{}:
      False{}

# It has updates.
def live(x: Spot) -> Bool:
  match x:
    case Rest{}:
      False{}
    case o:
      True{}

# A fresh block is listed once; one that is done is in done, unless it fell asleep.
def Queue(+k: Nat, +x: Spot, +cell: B.Cell, +todo: +List<Nat>, +done: +List<Nat>) -> Data:
  M.Both({L.count(todo, k) == M.ones(fresh_of(x)) : Nat}, M.Both({L.count(done, k) == M.ones(live(x) && (Bool.not(fresh_of(x)) && Bool.not(B.cell_asleep(cell)))) : Nat},
    M.No(fresh_of(x) && B.cell_asleep(cell))))

def Good(parts: +List<B.Part>, spots: +List<Spot>, cells: +List<B.Cell>, olds: +List<B.Cell>, +e: Rule, +todo: +List<Nat>, +done: +List<Nat>, +k: Nat) -> Data:
  match parts spots cells olds:
    case Nil{} Nil{} Nil{} Nil{}:
      Unit
    case Con{+p, ps} Con{+x, xs} Con{+c, cs} Con{+c0, os}:
      M.Both(M.Both(Fit(e, p, x, c, c0), Queue(k, x, c, todo, done)), Good(ps, xs, cs, os, e, todo, done, 1n+k))
    case _ _ _ _:
      Empty

# ---- Reading one entry ----

def step_index(+j: Nat, +k: Nat, +i: Nat, e: {Nat.add(1n+j, k) == i : Nat}) -> {Nat.add(j, 1n+k) == i : Nat}:
  Equal.trans(Nat, Nat.add(j, 1n+k), 1n+Nat.add(j, k), i, A.add_succ(j, k), e)

# Block i, its spot x, and what holds there.
def Found(+e: Rule, +todo: +List<Nat>, +done: +List<Nat>, +i: Nat, +j: Nat, +x: Spot, +parts: +List<B.Part>, +cells: +List<B.Cell>, +olds: +List<B.Cell>) -> Data:
  Sigma<&2, &2, B.Part, +p => Sigma<&2, &2, B.Cell, +c => Sigma<&2, &2, B.Cell, +c0 =>
    M.Both(M.Both({List.get(&2, B.Part, parts, j) == Some{p} : Maybe<&2, B.Part>}, M.Both({List.get(&2, B.Cell, cells, j) == Some{c} : Maybe<&2, B.Cell>}, {List.get(&2, B.Cell, olds, j) == Some{c0} : Maybe<&2, B.Cell>})),
      M.Both(Fit(e, p, x, c, c0), Queue(i, x, c, todo, done)))>>>

law good_get:
  for parts: +List<B.Part>
  for spots: +List<Spot>
  for cells: +List<B.Cell>
  for olds: +List<B.Cell>
  for j: Nat
  for +e: Rule
  for +todo: +List<Nat>
  for +done: +List<Nat>
  for +k: Nat
  for +i: Nat
  for +x: Spot
  for +at: {Nat.add(j, k) == i : Nat}
  for +good: Good(parts, spots, cells, olds, e, todo, done, k)
  for +get: {List.get(&2, Spot, spots, j) == Some{x} : Maybe<&2, Spot>}
  Found(e, todo, done, i, j, x, parts, cells, olds)

def good_get(parts, spots, cells, olds, j, e, todo, done, k, i, x, at, good, get):
  match parts spots cells olds j:
    case Con{+p, +ps} Con{+y, +xs} Con{+c, +cs} Con{+c0, +os} 0n:
      %Su.some_is(~Spot, y, x, get) : Found(e, todo, done, i, 0n, _, p <> ps, c <> cs, c0 <> os)
      %at : Found(e, todo, done, _, 0n, y, p <> ps, c <> cs, c0 <> os)
      (p, (c, (c0, (({==}, ({==}, {==})), M.fst(M.Both(Fit(e, p, y, c, c0), Queue(k, y, c, todo, done)), Good(ps, xs, cs, os, e, todo, done, 1n+k), good)))))
    case Con{+p, +ps} Con{+y, +xs} Con{+c, +cs} Con{+c0, +os} 1n++m:
      good_get(ps, xs, cs, os, m, e, todo, done, 1n+k, i, x, step_index(m, k, i, at), M.snd(M.Both(Fit(e, p, y, c, c0), Queue(k, y, c, todo, done)), Good(ps, xs, cs, os, e, todo, done, 1n+k), good), get)
    case Nil{} Nil{} Nil{} Nil{} +n:
      Empty.absurd(Found(e, todo, done, i, n, x, Nil{}, Nil{}, Nil{}), Su.none_no(~Spot, x, get))
    case Nil{} Nil{} Nil{} Con{+d0, +d1} +n:
      Empty.absurd(Found(e, todo, done, i, n, x, Nil{}, Nil{}, (d0 <> d1)), good)
    case Nil{} Nil{} Con{+c0, +c1} Nil{} +n:
      Empty.absurd(Found(e, todo, done, i, n, x, Nil{}, (c0 <> c1), Nil{}), good)
    case Nil{} Nil{} Con{+c0, +c1} Con{+d0, +d1} +n:
      Empty.absurd(Found(e, todo, done, i, n, x, Nil{}, (c0 <> c1), (d0 <> d1)), good)
    case Nil{} Con{+b0, +b1} Nil{} Nil{} +n:
      Empty.absurd(Found(e, todo, done, i, n, x, Nil{}, Nil{}, Nil{}), good)
    case Nil{} Con{+b0, +b1} Nil{} Con{+d0, +d1} +n:
      Empty.absurd(Found(e, todo, done, i, n, x, Nil{}, Nil{}, (d0 <> d1)), good)
    case Nil{} Con{+b0, +b1} Con{+c0, +c1} Nil{} +n:
      Empty.absurd(Found(e, todo, done, i, n, x, Nil{}, (c0 <> c1), Nil{}), good)
    case Nil{} Con{+b0, +b1} Con{+c0, +c1} Con{+d0, +d1} +n:
      Empty.absurd(Found(e, todo, done, i, n, x, Nil{}, (c0 <> c1), (d0 <> d1)), good)
    case Con{+a0, +a1} Nil{} Nil{} Nil{} +n:
      Empty.absurd(Found(e, todo, done, i, n, x, (a0 <> a1), Nil{}, Nil{}), good)
    case Con{+a0, +a1} Nil{} Nil{} Con{+d0, +d1} +n:
      Empty.absurd(Found(e, todo, done, i, n, x, (a0 <> a1), Nil{}, (d0 <> d1)), good)
    case Con{+a0, +a1} Nil{} Con{+c0, +c1} Nil{} +n:
      Empty.absurd(Found(e, todo, done, i, n, x, (a0 <> a1), (c0 <> c1), Nil{}), good)
    case Con{+a0, +a1} Nil{} Con{+c0, +c1} Con{+d0, +d1} +n:
      Empty.absurd(Found(e, todo, done, i, n, x, (a0 <> a1), (c0 <> c1), (d0 <> d1)), good)
    case Con{+a0, +a1} Con{+b0, +b1} Nil{} Nil{} +n:
      Empty.absurd(Found(e, todo, done, i, n, x, (a0 <> a1), Nil{}, Nil{}), good)
    case Con{+a0, +a1} Con{+b0, +b1} Nil{} Con{+d0, +d1} +n:
      Empty.absurd(Found(e, todo, done, i, n, x, (a0 <> a1), Nil{}, (d0 <> d1)), good)
    case Con{+a0, +a1} Con{+b0, +b1} Con{+c0, +c1} Nil{} +n:
      Empty.absurd(Found(e, todo, done, i, n, x, (a0 <> a1), (c0 <> c1), Nil{}), good)

# ---- Gates may turn ----

def plain_oven(+p: B.Part, +q: B.Part, +e: {p == q : B.Part}, +h: M.Yes(Mo.plain(Some{q}))) -> M.Yes(Mo.plain(Some{p})):
  %Equal.sym(B.Part, p, q, e) : M.Yes(Mo.plain(Some{_}))
  h

def track_plain(p: B.Part, h: M.Yes(is_track(p))) -> M.Yes(Mo.plain(Some{p})):
  match p:
    case B.Gate{kind, set, near}:
      Empty.absurd(M.Yes(Mo.plain(Some{B.Gate{kind, set, near}})), M.clash(h))
    case B.Track{y0, y1, y2, y3, y4}:
      {==}
    case B.Sink{}:
      {==}
    case B.Oven{y0, y1, y2, y3}:
      {==}
    case B.Hub{y0}:
      {==}
    case B.Cross{y0}:
      {==}
    case B.Span{y0, y1, y2, y3, y4}:
      {==}
    case B.Lifter{y0, y1, y2}:
      {==}
    case B.Stack{y0, y1, y2}:
      {==}
    case B.Fixed{}:
      {==}

def end_plain(p: B.Part, h: M.Yes(is_end(p))) -> M.Yes(Mo.plain(Some{p})):
  match p:
    case B.Gate{kind, set, near}:
      Empty.absurd(M.Yes(Mo.plain(Some{B.Gate{kind, set, near}})), M.clash(h))
    case B.Track{y0, y1, y2, y3, y4}:
      {==}
    case B.Sink{}:
      {==}
    case B.Oven{y0, y1, y2, y3}:
      {==}
    case B.Hub{y0}:
      {==}
    case B.Cross{y0}:
      {==}
    case B.Span{y0, y1, y2, y3, y4}:
      {==}
    case B.Lifter{y0, y1, y2}:
      {==}
    case B.Stack{y0, y1, y2}:
      {==}
    case B.Fixed{}:
      {==}

def lazy_plain(+p: B.Part, +c: B.Cell, h: Lazy(p, c)) -> M.Yes(Mo.plain(Some{p})):
  match h:
    case Inl{x}:
      (a, y) = x
      track_plain(p, a)
    case Inr{x}:
      (a, y) = x
      end_plain(p, a)

# A spot that isn't Rest is no gate.
def fit_plain(x: Spot, +e: Rule, +p: B.Part, +c: B.Cell, +c0: B.Cell, +l: M.Yes(live(x)), +h: Fit(e, p, x, c, c0)) -> M.Yes(Mo.plain(Some{p})):
  match x:
    case Melt{+fresh, +did, out, g, +coal, +sand, +made, +steps, +rest}:
      (a, r) = h
      plain_oven(p, oven_part(r_t(e), p), a, {==})
    case Head{fresh, +item, +quick, +due, k}:
      (n, r) = h
      (q, z) = r
      (a, y) = q
      plain_oven(p, belt_part(quick, p), a, {==})
    case Drain{fresh, +quick, side, +due, s}:
      (n, r) = h
      (q, z) = r
      (a, y) = q
      plain_oven(p, belt_part(quick, p), a, {==})
    case Link{fresh, +item, +i, +odd, +had, +far}:
      (n, r) = h
      (q, z) = r
      (a, y) = q
      plain_oven(p, span_part(far, p), a, {==})
    case Tail{fresh, +item, +i, k, g, from}:
      (n, r) = h
      (q, z) = r
      (a, y) = q
      plain_oven(p, exit_part(p), a, {==})
    case Idle{fresh}:
      (n, r) = h
      lazy_plain(p, c, r)
    case Rest{}:
      Empty.absurd(M.Yes(Mo.plain(Some{p})), M.clash(l))

# Two cells with the same place in every count.
def Twin(+c: B.Cell, +d: B.Cell) -> Data:
  M.Both({is_melt(c) == is_melt(d) : Bool}, {B.cell_asleep(c) == B.cell_asleep(d) : Bool})

def flips_twin(+kind: B.Valve, +set: Maybe<&2, M.Item>, +near: B.Four, c: B.Cell, h: Mo.Sound(Some{B.Gate{kind, set, near}}, Some{c})) -> M.Both({is_melt(c) == False{} : Bool}, {B.cell_asleep(c) == False{} : Bool}):
  match c:
    case B.Flips{e, n, w, s}:
      ({==}, {==})
    case B.Belt{+u0, +u1, +u2}:
      Empty.absurd(M.Both({is_melt(B.Belt{u0, u1, u2}) == False{} : Bool}, {B.cell_asleep(B.Belt{u0, u1, u2}) == False{} : Bool}), h)
    case B.Smelt{+u0, +u1, +u2, +u3, +u4}:
      Empty.absurd(M.Both({is_melt(B.Smelt{u0, u1, u2, u3, u4}) == False{} : Bool}, {B.cell_asleep(B.Smelt{u0, u1, u2, u3, u4}) == False{} : Bool}), h)
    case B.Held{+u0, +u1, +u2, +u3, +u4, +u5, +u6}:
      Empty.absurd(M.Both({is_melt(B.Held{u0, u1, u2, u3, u4, u5, u6}) == False{} : Bool}, {B.cell_asleep(B.Held{u0, u1, u2, u3, u4, u5, u6}) == False{} : Bool}), h)
    case B.Lanes{+u0, +u1, +u2, +u3, +u4}:
      Empty.absurd(M.Both({is_melt(B.Lanes{u0, u1, u2, u3, u4}) == False{} : Bool}, {B.cell_asleep(B.Lanes{u0, u1, u2, u3, u4}) == False{} : Bool}), h)
    case B.Stock{+u0, +u1, +u2, +u3, +u4, +u5, +u6, +u7}:
      Empty.absurd(M.Both({is_melt(B.Stock{u0, u1, u2, u3, u4, u5, u6, u7}) == False{} : Bool}, {B.cell_asleep(B.Stock{u0, u1, u2, u3, u4, u5, u6, u7}) == False{} : Bool}), h)
    case B.Lift{+u0, +u1, +u2}:
      Empty.absurd(M.Both({is_melt(B.Lift{u0, u1, u2}) == False{} : Bool}, {B.cell_asleep(B.Lift{u0, u1, u2}) == False{} : Bool}), h)
    case B.Tray{+u0, +u1, +u2, +u3, +u4, +u5}:
      Empty.absurd(M.Both({is_melt(B.Tray{u0, u1, u2, u3, u4, u5}) == False{} : Bool}, {B.cell_asleep(B.Tray{u0, u1, u2, u3, u4, u5}) == False{} : Bool}), h)
    case B.Still{}:
      Empty.absurd(M.Both({is_melt(B.Still{}) == False{} : Bool}, {B.cell_asleep(B.Still{}) == False{} : Bool}), h)

def twin_of(p: B.Part, +c: B.Cell, +d: B.Cell, +h: Mo.Alike(p, c, d)) -> Twin(c, d):
  match p:
    case B.Gate{+kind, +set, +near}:
      (a, b) = h
      +u = {flips_twin(kind, set, near, c, a) : M.Both({is_melt(c) == False{} : Bool}, {B.cell_asleep(c) == False{} : Bool})}
      +v = {flips_twin(kind, set, near, d, b) : M.Both({is_melt(d) == False{} : Bool}, {B.cell_asleep(d) == False{} : Bool})}
      (Equal.trans(Bool, is_melt(c), False{}, is_melt(d), M.fst({is_melt(c) == False{} : Bool}, {B.cell_asleep(c) == False{} : Bool}, u), Equal.sym(Bool, is_melt(d), False{}, M.fst({is_melt(d) == False{} : Bool}, {B.cell_asleep(d) == False{} : Bool}, v))),
        Equal.trans(Bool, B.cell_asleep(c), False{}, B.cell_asleep(d), M.snd({is_melt(c) == False{} : Bool}, {B.cell_asleep(c) == False{} : Bool}, u), Equal.sym(Bool, B.cell_asleep(d), False{}, M.snd({is_melt(d) == False{} : Bool}, {B.cell_asleep(d) == False{} : Bool}, v))))
    case B.Sink{}:
      %h : Twin(c, _)
      ({==}, {==})
    case B.Track{y0, y1, y2, y3, y4}:
      %h : Twin(c, _)
      ({==}, {==})
    case B.Oven{y0, y1, y2, y3}:
      %h : Twin(c, _)
      ({==}, {==})
    case B.Hub{y0}:
      %h : Twin(c, _)
      ({==}, {==})
    case B.Cross{y0}:
      %h : Twin(c, _)
      ({==}, {==})
    case B.Span{y0, y1, y2, y3, y4}:
      %h : Twin(c, _)
      ({==}, {==})
    case B.Lifter{y0, y1, y2}:
      %h : Twin(c, _)
      ({==}, {==})
    case B.Stack{y0, y1, y2}:
      %h : Twin(c, _)
      ({==}, {==})
    case B.Fixed{}:
      %h : Twin(c, _)
      ({==}, {==})

def queue_twin(+k: Nat, +x: Spot, +c: B.Cell, +d: B.Cell, +todo: +List<Nat>, +done: +List<Nat>, +w: Twin(c, d), +h: Queue(k, x, c, todo, done)) -> Queue(k, x, d, todo, done):
  (a, b) = h
  (u, v) = b
  +z = {M.snd({is_melt(c) == is_melt(d) : Bool}, {B.cell_asleep(c) == B.cell_asleep(d) : Bool}, w) : {B.cell_asleep(c) == B.cell_asleep(d) : Bool}}
  (a, ((%z : {L.count(done, k) == M.ones(live(x) && (Bool.not(fresh_of(x)) && Bool.not(_))) : Nat}
      u), (%z : M.No(fresh_of(x) && _)
      v)))

def rest_twin(+e: Rule, +p: B.Part, +c: B.Cell, +d: B.Cell, +c0: B.Cell, +w: Twin(c, d), +h: Fit(e, p, Rest{}, c, c0)) -> Fit(e, p, Rest{}, d, c0):
  (y, z) = w
  (a, b) = h
  (u, v) = b
  (a, ((%y : M.No(_)
      u), (%z : M.No(_)
      v)))

def fit_same(+e: Rule, +p: B.Part, +x: Spot, +c: B.Cell, +d: B.Cell, +c0: B.Cell, +l: M.Yes(live(x)), +a: Mo.Alike(p, c, d), +h: Fit(e, p, x, c, c0)) -> Fit(e, p, x, d, c0):
  %Su.some_is(~B.Cell, c, d, Mo.alike_same(p, c, d, a, fit_plain(x, e, p, c, c0, l, h))) : Fit(e, p, x, _, c0)
  h

def fit_flip(x: Spot, +e: Rule, +p: B.Part, +c: B.Cell, +d: B.Cell, +c0: B.Cell, +a: Mo.Alike(p, c, d), +h: Fit(e, p, x, c, c0)) -> Fit(e, p, x, d, c0):
  match x:
    case Melt{+fresh, +did, +out, +g, +coal, +sand, +made, +steps, +rest}:
      fit_same(e, p, Melt{fresh, did, out, g, coal, sand, made, steps, rest}, c, d, c0, {==}, a, h)
    case Head{+fresh, +item, +quick, +due, +k}:
      fit_same(e, p, Head{fresh, item, quick, due, k}, c, d, c0, {==}, a, h)
    case Drain{+fresh, +quick, +side, +due, +s}:
      fit_same(e, p, Drain{fresh, quick, side, due, s}, c, d, c0, {==}, a, h)
    case Link{+fresh, +item, +n, +odd, +had, +far}:
      fit_same(e, p, Link{fresh, item, n, odd, had, far}, c, d, c0, {==}, a, h)
    case Tail{+fresh, +item, +n, +r, +k, +from}:
      fit_same(e, p, Tail{fresh, item, n, r, k, from}, c, d, c0, {==}, a, h)
    case Idle{+fresh}:
      fit_same(e, p, Idle{fresh}, c, d, c0, {==}, a, h)
    case Rest{}:
      rest_twin(e, p, c, d, c0, twin_of(p, c, d, a), h)

law good_flip:
  for parts: +List<B.Part>
  for spots: +List<Spot>
  for cells: +List<B.Cell>
  for olds: +List<B.Cell>
  for news: +List<B.Cell>
  for +e: Rule
  for +todo: +List<Nat>
  for +done: +List<Nat>
  for +k: Nat
  for +good: Good(parts, spots, cells, olds, e, todo, done, k)
  for +fl: Mo.Flipped(parts, cells, news)
  Good(parts, spots, news, olds, e, todo, done, k)

def good_flip(parts, spots, cells, olds, news, e, todo, done, k, good, fl):
  match parts spots cells olds news:
    case Nil{} Nil{} Nil{} Nil{} Nil{}:
      Unit{}
    case Nil{} Nil{} Nil{} Nil{} Con{+d, +ds}:
      Empty.absurd(Good(Nil{}, Nil{}, d <> ds, Nil{}, e, todo, done, k), A.false_true(Equal.cong(+List<B.Cell>, Bool, z => List.is_empty(&2, B.Cell, z), d <> ds, Nil{}, Equal.sym(+List<B.Cell>, Nil{}, d <> ds, fl))))
    case Con{+p, +ps} Con{+x, +xs} Con{+c, +cs} Con{+c0, +os} Nil{}:
      Empty.absurd(Good(p <> ps, x <> xs, Nil{}, c0 <> os, e, todo, done, k), fl)
    case Con{+p, +ps} Con{+x, +xs} Con{+c, +cs} Con{+c0, +os} Con{+d, +ds}:
      (h, r) = good
      (f, q) = h
      (+a, more) = fl
      ((fit_flip(x, e, p, c, d, c0, a, f), queue_twin(k, x, c, d, todo, done, twin_of(p, c, d, a), q)), good_flip(ps, xs, cs, os, ds, e, todo, done, 1n+k, r, more))
    case Nil{} Nil{} Nil{} Con{+d0, +d1} +n:
      Empty.absurd(Good(Nil{}, Nil{}, n, (d0 <> d1), e, todo, done, k), good)
    case Nil{} Nil{} Con{+c0, +c1} Nil{} +n:
      Empty.absurd(Good(Nil{}, Nil{}, n, Nil{}, e, todo, done, k), good)
    case Nil{} Nil{} Con{+c0, +c1} Con{+d0, +d1} +n:
      Empty.absurd(Good(Nil{}, Nil{}, n, (d0 <> d1), e, todo, done, k), good)
    case Nil{} Con{+b0, +b1} Nil{} Nil{} +n:
      Empty.absurd(Good(Nil{}, (b0 <> b1), n, Nil{}, e, todo, done, k), good)
    case Nil{} Con{+b0, +b1} Nil{} Con{+d0, +d1} +n:
      Empty.absurd(Good(Nil{}, (b0 <> b1), n, (d0 <> d1), e, todo, done, k), good)
    case Nil{} Con{+b0, +b1} Con{+c0, +c1} Nil{} +n:
      Empty.absurd(Good(Nil{}, (b0 <> b1), n, Nil{}, e, todo, done, k), good)
    case Nil{} Con{+b0, +b1} Con{+c0, +c1} Con{+d0, +d1} +n:
      Empty.absurd(Good(Nil{}, (b0 <> b1), n, (d0 <> d1), e, todo, done, k), good)
    case Con{+a0, +a1} Nil{} Nil{} Nil{} +n:
      Empty.absurd(Good((a0 <> a1), Nil{}, n, Nil{}, e, todo, done, k), good)
    case Con{+a0, +a1} Nil{} Nil{} Con{+d0, +d1} +n:
      Empty.absurd(Good((a0 <> a1), Nil{}, n, (d0 <> d1), e, todo, done, k), good)
    case Con{+a0, +a1} Nil{} Con{+c0, +c1} Nil{} +n:
      Empty.absurd(Good((a0 <> a1), Nil{}, n, Nil{}, e, todo, done, k), good)
    case Con{+a0, +a1} Nil{} Con{+c0, +c1} Con{+d0, +d1} +n:
      Empty.absurd(Good((a0 <> a1), Nil{}, n, (d0 <> d1), e, todo, done, k), good)
    case Con{+a0, +a1} Con{+b0, +b1} Nil{} Nil{} +n:
      Empty.absurd(Good((a0 <> a1), (b0 <> b1), n, Nil{}, e, todo, done, k), good)
    case Con{+a0, +a1} Con{+b0, +b1} Nil{} Con{+d0, +d1} +n:
      Empty.absurd(Good((a0 <> a1), (b0 <> b1), n, (d0 <> d1), e, todo, done, k), good)
    case Con{+a0, +a1} Con{+b0, +b1} Con{+c0, +c1} Nil{} +n:
      Empty.absurd(Good((a0 <> a1), (b0 <> b1), n, Nil{}, e, todo, done, k), good)

# ---- The phase conveyor and its end ----

# How many of the next items the inlet may refuse while the conveyor is full. shut: nothing fits its end;
# due: unless the end is updated before it.
def lag(fresh: Bool, had: Bool, odd: Bool, full: Bool, end: Bool) -> Nat:
  match fresh had odd full end:
    case True{} False{} False{} f e:
      2n
    case True{} False{} True{} False{} e:
      1n
    case True{} False{} True{} True{} True{}:
      1n
    case True{} False{} True{} True{} False{}:
      3n
    case False{} False{} o f e:
      3n
    case False{} True{} False{} f e:
      2n
    case False{} True{} True{} False{} e:
      1n
    case False{} True{} True{} True{} True{}:
      1n
    case False{} True{} True{} True{} False{}:
      3n
    case True{} True{} False{} False{} e:
      1n
    case True{} True{} False{} True{} True{}:
      1n
    case True{} True{} False{} True{} False{}:
      3n
    case True{} True{} True{} False{} e:
      0n
    case True{} True{} True{} True{} e:
      2n

def lag_of(room: Bool, n: Nat) -> Nat:
  match room:
    case True{}:
      0n
    case False{}:
      n

def is_full(n: Nat) -> Bool:
  Bool.not(Nat.is_lt(n, 10n))

# What the conveyor at j, whose end is y, asks of it.
def Drawn(+j: Nat, +fresh: Bool, +item: M.Item, +n: Nat, +odd: Bool, +had: Bool, y: Maybe<&2, Spot>) -> Data:
  match y:
    case Some{Tail{+end, +it, +k, +r, +h, +from}}:
      M.Both({it == item : M.Item}, M.Both({from == j : Nat}, T.Le(lag_of(Nat.is_lt(n, 10n), lag(fresh, had, odd, is_full(k), end)), r)))
    case o:
      Empty

# What the end at j asks of the block its link comes from.
def Pulls(+j: Nat, +item: M.Item, y: Maybe<&2, Spot>) -> Data:
  match y:
    case Some{Link{+fresh, +it, +n, +odd, +had, +far}}:
      M.Both({it == item : M.Item}, {far == j : Nat})
    case o:
      Empty

def Tie(+zs: +List<Spot>, +j: Nat, x: Spot) -> Data:
  match x:
    case Link{+fresh, +item, +n, +odd, +had, +far}:
      Drawn(j, fresh, item, n, odd, had, List.get(&2, Spot, zs, far))
    case Tail{+fresh, +item, +n, +r, +h, +from}:
      Pulls(j, item, List.get(&2, Spot, zs, from))
    case o:
      Unit

# Every phase conveyor of xs, whose first block is j, fits its other end among zs.
def Ties(xs: +List<Spot>, +zs: +List<Spot>, +j: Nat) -> Data:
  match xs:
    case Nil{}:
      Unit
    case Con{+x, +r}:
      M.Both(Tie(zs, j, x), Ties(r, zs, 1n+j))
