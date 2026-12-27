import Base
import ./Machine.bend as M
import ./Rate.bend as R
import ./Service.bend as Service

# The machine of Machine.bend driven by an arbitrary arrival schedule.
#
# Machine.tick feeds each inlet at a fixed rate and drops what waits past five
# items. Here each tick names how many items arrive at the coal and the sand
# inlet; they wait outside, without a cap, until the belt takes them. Every
# other rule is Machine.bend's own: the same fill rounds, update loop and close.

def fill_in(f: M.Feed, item: M.Item, level: Nat, w: M.Work) -> M.Fill:
  match f:
    case M.Feed{None{}, rate}:
      M.Fill{level, 0n, w}
    case M.Feed{Some{i}, rate}:
      M.fill.go(3n, i, 1n, item, M.Fill{level, 0n, w})

def in_coal(+m: M.Machine, f: M.Fill, sa: Nat, sand: Nat, +clock: Nat, fault: Bool) -> M.After:
  match m:
    case M.Machine{parts, coal_feed, +sand_feed}:
      match f:
        case M.Fill{coal, coal_in, w}:
          M.with_sand(M.Machine{parts, coal_feed, sand_feed}, fill_in(sand_feed, M.Sand{}, Nat.add(sa, sand), w),
            coal, coal_in, clock, fault)

# One tick in which ca coal and sa sand arrive. State.coal and State.sand are
# the items waiting outside, in whole items.
def tick_in(+m: M.Machine, ca: Nat, sa: Nat, s: M.State) -> M.After:
  match m:
    case M.Machine{parts, +coal_feed, sand_feed}:
      match s:
        case M.State{cells, order, coal, sand, clock, fault}:
          in_coal(M.Machine{parts, coal_feed, sand_feed},
            fill_in(coal_feed, M.Coal{}, Nat.add(ca, coal), M.Work{cells, Nil{}, order, 0n, False{}, False{}}),
            sa, sand, M.later(clock), fault)

def step_in(x: M.Live, ca: Nat, sa: Nat) -> Service.Tally<M.Live>:
  match x:
    case M.Live{+m, s}:
      M.tally(m, tick_in(m, ca, sa, s))

# ---- Rows ----
#
# A row: one smelter, belts that carry items into it, belts that carry its
# silicon to the sink, and any number of inlets. An inlet is a belt the
# outside feeds one item type into, from behind or from the side.

type Inlet is Data:
  Inlet{port: Nat, side: Bool, item: M.Item}

type Row is Data:
  Row{parts: +List<M.Part>, inlets: +List<Inlet>}

# queue: the items waiting outside each inlet, in inlet order.
type Run is Data:
  Run{cells: +List<M.Cell>, order: +List<Nat>, queue: +List<Nat>, clock: Nat, fault: Bool}

type Out is Data:
  Out{silicon: Nat, run: Run}

# Machine.fill.go with whole items and a choice of side.
def feed.go(n: Nat, +port: Nat, +side: Bool, +item: M.Item, f: M.Fill) -> M.Fill:
  match n:
    case 0n:
      f
    case 1n+p:
      match f:
        case M.Fill{+level, count, +w}:
          feed.go(p, port, side, item, M.fed(M.exits(Nat.is_le(1n, level), M.Into{port, side}, item, w),
            level, 1n, count, w))

def head0(xs: +List<Nat>) -> Nat:
  match xs:
    case Nil{}:
      0n
    case Con{x, r}:
      x

def tail0(xs: +List<Nat>) -> +List<Nat>:
  match xs:
    case Nil{}:
      Nil{}
    case Con{x, r}:
      r

type Fed is Data:
  Fed{queue: +List<Nat>, work: M.Work}

def fed_then(f: M.Fill, k: Nat -> M.Work -> Fed) -> Fed:
  match f:
    case M.Fill{level, count, w}:
      k(level, w)

# The inlets in turn, each with its arrivals added to its queue.
def feed_all(ins: +List<Inlet>, +arr: +List<Nat>, +q: +List<Nat>, acc: +List<Nat>, w: M.Work) -> Fed:
  match ins:
    case Nil{}:
      Fed{List.reverse(&2, Nat, acc), w}
    case Con{Inlet{+port, side, item}, rest}:
      fed_then(feed.go(3n, port, side, item, M.Fill{Nat.add(head0(arr), head0(q)), 0n, w}),
        l => v => feed_all(rest, tail0(arr), tail0(q), l <> acc, v))

def pure_all(ins: +List<Inlet>, +cells: +List<M.Cell>) -> Bool:
  match ins:
    case Nil{}:
      True{}
    case Con{Inlet{port, side, item}, rest}:
      M.pure(List.get(&2, M.Cell, cells, port), item) && pure_all(rest, cells)

def close_row(+ins: +List<Inlet>, q: +List<Nat>, w: M.Work, clock: Nat, fault: Bool) -> Out:
  match w:
    case M.Work{+cells, done, todo, sold, wrong, lost}:
      +bad = fault || (lost || (wrong || Bool.not(pure_all(ins, cells))))
      Out{M.deliver(bad, sold), Run{cells, List.reverse.go(&2, Nat, done, todo), q, clock, bad}}

def run_row(+r: Row, f: Fed, +clock: Nat, fault: Bool) -> Out:
  match r f:
    case Row{+parts, +ins} Fed{q, w}:
      close_row(ins, q, M.run(Nat.mul(4n, List.length(&2, M.Part, parts)), parts, Nat.is_eq(clock, 0n), w),
        clock, fault)

# One tick of a row; arr[i] items arrive at inlet i.
def tick_row(+r: Row, arr: +List<Nat>, s: Run) -> Out:
  match r s:
    case Row{parts, +ins} Run{cells, order, q, clock, fault}:
      run_row(Row{parts, ins}, feed_all(ins, arr, q, Nil{}, M.Work{cells, Nil{}, order, 0n, False{}, False{}}),
        M.later(clock), fault)

# Every cell fresh, updated in part order (nodes do not update).
def order_of(ps: +List<M.Part>, +k: Nat) -> +List<Nat>:
  match ps:
    case Nil{}:
      Nil{}
    case Con{M.Fixed{}, rest}:
      order_of(rest, 1n+k)
    case Con{p, rest}:
      k <> order_of(rest, 1n+k)

def zeros(ins: +List<Inlet>) -> +List<Nat>:
  match ins:
    case Nil{}:
      Nil{}
    case Con{i, rest}:
      0n <> zeros(rest)

def start_row(+r: Row) -> Run:
  match r:
    case Row{+parts, ins}:
      Run{M.fresh_all(parts), order_of(parts, 0n), zeros(ins), 0n, False{}}

# ---- Schedules ----
#
# A schedule gives, for each inlet in order, the ticks its items arrive on,
# earliest first. A Pace is a run with its tick and the silicon so far.

def one_if(b: Bool) -> Nat:
  match b:
    case True{}:
      1n
    case False{}:
      0n

def count_at(xs: +List<Nat>, +t: Nat) -> Nat:
  match xs:
    case Nil{}:
      0n
    case Con{+x, rest}:
      Nat.add(one_if(Nat.is_eq(x, t)), count_at(rest, t))

def due_all(xss: +List<+List<Nat>>, +t: Nat) -> +List<Nat>:
  match xss:
    case Nil{}:
      Nil{}
    case Con{xs, rest}:
      count_at(xs, t) <> due_all(rest, t)

type Pace is Data:
  Pace{tick: Nat, made: Nat, run: Run}

def paced(+t: Nat, +made: Nat, o: Out) -> Pace:
  match o:
    case Out{k, s}:
      Pace{1n+t, Nat.add(made, k), s}

def pace(+r: Row, +xss: +List<+List<Nat>>, p: Pace) -> Pace:
  match p:
    case Pace{+t, made, s}:
      paced(t, made, tick_row(r, due_all(xss, t), s))

# n ticks.
def go(n: Nat, +r: Row, +xss: +List<+List<Nat>>, p: Pace) -> Pace:
  match n:
    case 0n:
      p
    case 1n+m:
      go(m, r, xss, pace(r, xss, p))

law go_add:
  for a: Nat
  for -b: Nat
  for +r: Row
  for +xss: +List<+List<Nat>>
  for p: Pace
  {go(Nat.add(a, b), r, xss, p) == go(b, r, xss, go(a, r, xss, p)) : Pace}

def go_add(a, b, r, xss, p):
  match a:
    case 0n:
      {==}
    case 1n+m:
      go_add(m, b, r, xss, pace(r, xss, p))

def made_of(p: Pace) -> Nat:
  match p:
    case Pace{t, m, s}:
      m

def begin(+r: Row) -> Pace:
  Pace{0n, 0n, start_row(r)}

# Silicon delivered in the first n ticks.
def made_by(n: Nat, +r: Row, +xss: +List<+List<Nat>>) -> Nat:
  made_of(go(n, r, xss, begin(r)))

def sorted(xs: +List<Nat>, +last: Nat) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{+x, rest}:
      Nat.is_le(last, x) && sorted(rest, x)

# The k-th item of a comes no later than the k-th of b, for every item of b.
def earlier.go(a: +List<Nat>, b: +List<Nat>) -> Bool:
  match a b:
    case a Nil{}:
      True{}
    case Nil{} Con{y, rb}:
      False{}
    case Con{x, ra} Con{y, rb}:
      Nat.is_le(x, y) && earlier.go(ra, rb)

def earlier(+a: +List<Nat>, +b: +List<Nat>) -> Bool:
  sorted(a, 0n) && (sorted(b, 0n) && earlier.go(a, b))

# Inlet by inlet; a and b name the same inlets.
def ahead(a: +List<+List<Nat>>, b: +List<+List<Nat>>) -> Bool:
  match a b:
    case Nil{} Nil{}:
      True{}
    case Con{x, ra} Con{y, rb}:
      earlier(x, y) && ahead(ra, rb)
    case _ _:
      False{}


# ---- Earlier items can deliver later ----
#
# A row the port rules allow, found by random search and shrunk: coal goes
# 1 -> 2 (from the side) -> smelter, sand 3 -> 4 -> 5 -> smelter, silicon
# 6 -> 7 -> 8 -> sink. Schedule a feeds every item no later than schedule b,
# yet after 197 ticks a has delivered 1 silicon and b 2.
#
# Why: a's last sand comes at tick 102, b's at 117, so belt 3 empties earlier
# and falls asleep at tick 175 instead of 190. Removing it moves the last
# entry of the update order, belt 8, into its place, ahead of belts 6 and 7.
# a's second silicon then crosses from 7 to 8 after 8 has moved this tick
# and loses one tick; b's had crossed before its order changed.
# A smelter listed first never moves in the order, and in the 4x2 print no
# belt hands an item to another belt, so this cannot happen there.

def cx_row() -> Row:
  Row{[M.Oven{True{}, 1, 40, [M.Into{6n, False{}}]}, M.Track{43003360, M.Into{2n, True{}}, False{}},
    M.Track{43003360, M.Into{0n, False{}}, False{}}, M.Track{43003360, M.Into{4n, False{}}, True{}},
    M.Track{18790482, M.Into{5n, False{}}, True{}}, M.Track{43003360, M.Into{0n, False{}}, False{}},
    M.Track{43003360, M.Into{7n, False{}}, True{}}, M.Track{18790482, M.Into{8n, False{}}, True{}},
    M.Track{43003360, M.Sink{}, False{}}],
    [Inlet{1n, False{}, M.Coal{}}, Inlet{3n, False{}, M.Sand{}}]}

def cx_a() -> +List<+List<Nat>>:
  [[7n, 7n], [0n, 5n, 24n, 40n, 102n]]

def cx_b() -> +List<+List<Nat>>:
  [[12n, 12n], [0n, 8n, 31n, 51n, 117n]]

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def cx_ahead() -> Yes(ahead(cx_a(), cx_b())):
  {==}

# go(c) from go(a) and go(b), c = a + b.
def chain(a: Nat, -b: Nat, -c: Nat, +r: Row, +x: +List<+List<Nat>>, +p: Pace, -u: Pace, -v: Pace,
  sum: {Nat.add(a, b) == c : Nat}, first: {go(a, r, x, p) == u : Pace}, then: {go(b, r, x, u) == v : Pace}) ->
    {go(c, r, x, p) == v : Pace}:
  %sum : {go(_, r, x, p) == v : Pace}
  Equal.trans(Pace, go(Nat.add(a, b), r, x, p), go(b, r, x, go(a, r, x, p)), v, go_add(a, b, r, x, p),
    (%Equal.sym(Pace, go(a, r, x, p), u, first) : {go(b, r, x, _) == v : Pace}; then))

# The states every 8 ticks were printed by a compiled run; the kernel checks
# each step of 8 ticks.

def a0() -> Pace:
  Pace{0n, 0n, Run{[M.Smelt{0n, 0n, 0n, 0, 0n}, M.Belt{M.Empty{}, 536870912, 0n}, M.Belt{M.Empty{}, 536870912, 0n}, M.Belt{M.Empty{}, 536870912, 0n}, M.Belt{M.Empty{}, 536870912, 0n}, M.Belt{M.Empty{}, 536870912, 0n}, M.Belt{M.Empty{}, 536870912, 0n}, M.Belt{M.Empty{}, 536870912, 0n}, M.Belt{M.Empty{}, 536870912, 0n}], [0n, 1n, 2n, 3n, 4n, 5n, 6n, 7n, 8n], [0n, 0n], 0n, False{}}}

def a8() -> Pace:
  Pace{8n, 0n, Run{[M.Smelt{0n, 0n, 0n, 0, 0n}, M.Belt{M.Two{M.Coal{}, 43003360, M.Coal{}, 0}, 0, 0n}, M.Belt{M.Empty{}, 536870912, 8n}, M.Belt{M.Two{M.Sand{}, 344026880, M.Sand{}, 129010080}, 129010080, 0n}, M.Belt{M.Empty{}, 536870912, 8n}, M.Belt{M.Empty{}, 536870912, 8n}, M.Belt{M.Empty{}, 536870912, 8n}, M.Belt{M.Empty{}, 536870912, 8n}, M.Belt{M.Empty{}, 536870912, 8n}], [0n, 1n, 2n, 3n, 4n, 5n, 6n, 7n, 8n], [0n, 0n], 3n, False{}}}

def a16() -> Pace:
  Pace{16n, 0n, Run{[M.Smelt{0n, 0n, 0n, 0, 0n}, M.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 172281872}, 172281872, 0n}, M.Belt{M.Empty{}, 536870912, 16n}, M.Belt{M.One{M.Sand{}, 378493984}, 378493984, 0n}, M.Belt{M.One{M.Sand{}, 75161928}, 75161928, 0n}, M.Belt{M.Empty{}, 536870912, 16n}, M.Belt{M.Empty{}, 536870912, 16n}, M.Belt{M.Empty{}, 536870912, 16n}, M.Belt{M.Empty{}, 536870912, 16n}], [0n, 1n, 2n, 3n, 4n, 5n, 6n, 7n, 8n], [0n, 0n], 1n, False{}}}

def a24() -> Pace:
  Pace{24n, 0n, Run{[M.Smelt{0n, 0n, 0n, 0, 0n}, M.Belt{M.One{M.Coal{}, 516308768}, 516308768, 0n}, M.Belt{M.One{M.Coal{}, 483452256}, 483452256, 0n}, M.Belt{M.One{M.Sand{}, 528817856}, 528817856, 0n}, M.Belt{M.One{M.Sand{}, 225485776}, 225485776, 0n}, M.Belt{M.Empty{}, 536870912, 24n}, M.Belt{M.Empty{}, 536870912, 24n}, M.Belt{M.Empty{}, 536870912, 24n}, M.Belt{M.Empty{}, 536870912, 24n}], [0n, 1n, 2n, 3n, 4n, 5n, 6n, 7n, 8n], [0n, 0n], 4n, False{}}}

def a32() -> Pace:
  Pace{32n, 0n, Run{[M.Smelt{2n, 0n, 0n, 0, 0n}, M.Belt{M.Empty{}, 536870912, 7n}, M.Belt{M.Empty{}, 536870912, 1n}, M.Belt{M.One{M.Sand{}, 344026880}, 344026880, 0n}, M.Belt{M.Two{M.Sand{}, 375809696, M.Sand{}, 150323856}, 150323856, 0n}, M.Belt{M.Empty{}, 536870912, 32n}, M.Belt{M.Empty{}, 536870912, 32n}, M.Belt{M.Empty{}, 536870912, 32n}, M.Belt{M.Empty{}, 536870912, 32n}], [0n, 1n, 2n, 3n, 4n, 5n, 6n, 7n, 8n], [0n, 0n], 2n, False{}}}

def a40() -> Pace:
  Pace{40n, 0n, Run{[M.Smelt{2n, 0n, 0n, 0, 0n}, M.Belt{M.Empty{}, 536870912, 15n}, M.Belt{M.Empty{}, 536870912, 9n}, M.Belt{M.Empty{}, 536870912, 3n}, M.Belt{M.Three{M.Sand{}, 526133664, M.Sand{}, 300647712, M.Sand{}, 75161928}, 75161928, 0n}, M.Belt{M.Empty{}, 536870912, 40n}, M.Belt{M.Empty{}, 536870912, 40n}, M.Belt{M.Empty{}, 536870912, 40n}, M.Belt{M.Empty{}, 536870912, 40n}], [0n, 1n, 2n, 3n, 4n, 5n, 6n, 7n, 8n], [0n, 0n], 0n, False{}}}

def a48() -> Pace:
  Pace{48n, 0n, Run{[M.Smelt{2n, 0n, 0n, 0, 0n}, M.Belt{M.Empty{}, 536870912, 23n}, M.Belt{M.Empty{}, 536870912, 17n}, M.Belt{M.One{M.Sand{}, 344026880}, 344026880, 0n}, M.Belt{M.Two{M.Sand{}, 450971680, M.Sand{}, 225485776}, 225485776, 0n}, M.Belt{M.One{M.Sand{}, 344026880}, 344026880, 0n}, M.Belt{M.Empty{}, 536870912, 48n}, M.Belt{M.Empty{}, 536870912, 48n}, M.Belt{M.Empty{}, 536870912, 48n}], [0n, 1n, 2n, 3n, 4n, 5n, 6n, 7n, 8n], [0n, 0n], 3n, False{}}}

def a56() -> Pace:
  Pace{56n, 0n, Run{[M.Smelt{2n, 1n, 0n, 0, 0n}, M.Belt{M.Empty{}, 536870912, 31n}, M.Belt{M.Empty{}, 536870912, 25n}, M.Belt{M.Empty{}, 536870912, 3n}, M.Belt{M.Two{M.Sand{}, 375809696, M.Sand{}, 75161928}, 75161928, 0n}, M.Belt{M.One{M.Sand{}, 172013440}, 172013440, 0n}, M.Belt{M.Empty{}, 536870912, 56n}, M.Belt{M.Empty{}, 536870912, 56n}, M.Belt{M.Empty{}, 536870912, 56n}], [0n, 1n, 2n, 3n, 4n, 5n, 6n, 7n, 8n], [0n, 0n], 1n, False{}}}

def a64() -> Pace:
  Pace{64n, 0n, Run{[M.Smelt{2n, 1n, 0n, 0, 0n}, M.Belt{M.Empty{}, 536870912, 39n}, M.Belt{M.Empty{}, 536870912, 33n}, M.Belt{M.Empty{}, 536870912, 11n}, M.Belt{M.Two{M.Sand{}, 526133664, M.Sand{}, 225485776}, 225485776, 0n}, M.Belt{M.One{M.Sand{}, 516040320}, 516040320, 0n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 60n}], [0n, 1n, 2n, 3n, 4n, 5n], [0n, 0n], 4n, False{}}}

def a72() -> Pace:
  Pace{72n, 0n, Run{[M.Smelt{2n, 2n, 0n, 7, 0n}, M.Belt{M.Empty{}, 536870912, 47n}, M.Belt{M.Empty{}, 536870912, 41n}, M.Belt{M.Empty{}, 536870912, 19n}, M.Belt{M.One{M.Sand{}, 375809696}, 375809696, 0n}, M.Belt{M.One{M.Sand{}, 344026880}, 344026880, 0n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 60n}], [0n, 1n, 2n, 3n, 4n, 5n], [0n, 0n], 2n, False{}}}

def a80() -> Pace:
  Pace{80n, 0n, Run{[M.Smelt{2n, 3n, 0n, 15, 0n}, M.Belt{M.Empty{}, 536870912, 55n}, M.Belt{M.Empty{}, 536870912, 49n}, M.Belt{M.Empty{}, 536870912, 27n}, M.Belt{M.One{M.Sand{}, 526133664}, 526133664, 0n}, M.Belt{M.Empty{}, 536870912, 3n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 60n}], [0n, 1n, 2n, 3n, 4n, 5n], [0n, 0n], 0n, False{}}}

def a88() -> Pace:
  Pace{88n, 0n, Run{[M.Smelt{2n, 3n, 0n, 23, 0n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 57n}, M.Belt{M.Empty{}, 536870912, 35n}, M.Belt{M.Empty{}, 536870912, 7n}, M.Belt{M.One{M.Sand{}, 344026880}, 344026880, 0n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 60n}], [0n, 5n, 2n, 3n, 4n], [0n, 0n], 3n, False{}}}

def a96() -> Pace:
  Pace{96n, 0n, Run{[M.Smelt{2n, 4n, 0n, 31, 0n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 43n}, M.Belt{M.Empty{}, 536870912, 15n}, M.Belt{M.Empty{}, 536870912, 3n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 60n}], [0n, 5n, 4n, 3n], [0n, 0n], 1n, False{}}}

def a104() -> Pace:
  Pace{104n, 0n, Run{[M.Smelt{2n, 4n, 0n, 39, 0n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.One{M.Sand{}, 86006720}, 86006720, 0n}, M.Belt{M.Empty{}, 536870912, 23n}, M.Belt{M.Empty{}, 536870912, 11n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 60n}], [0n, 5n, 4n, 3n], [0n, 0n], 4n, False{}}}

def a112() -> Pace:
  Pace{112n, 0n, Run{[M.Smelt{1n, 2n, 0n, 7, 1n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.One{M.Sand{}, 430033600}, 430033600, 0n}, M.Belt{M.Empty{}, 536870912, 31n}, M.Belt{M.Empty{}, 536870912, 19n}, M.Belt{M.One{M.Silicon{}, 344026880}, 344026880, 0n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 60n}], [0n, 5n, 4n, 3n, 6n], [0n, 0n], 2n, False{}}}

def a120() -> Pace:
  Pace{120n, 0n, Run{[M.Smelt{1n, 2n, 0n, 15, 1n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 5n}, M.Belt{M.One{M.Sand{}, 93952408}, 93952408, 0n}, M.Belt{M.Empty{}, 536870912, 27n}, M.Belt{M.Empty{}, 536870912, 3n}, M.Belt{M.One{M.Silicon{}, 75161928}, 75161928, 0n}, M.Belt{M.Empty{}, 536870912, 60n}], [0n, 5n, 4n, 3n, 6n, 7n], [0n, 0n], 0n, False{}}}

def a128() -> Pace:
  Pace{128n, 0n, Run{[M.Smelt{1n, 2n, 0n, 23, 1n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 13n}, M.Belt{M.One{M.Sand{}, 244276256}, 244276256, 0n}, M.Belt{M.Empty{}, 536870912, 35n}, M.Belt{M.Empty{}, 536870912, 11n}, M.Belt{M.One{M.Silicon{}, 225485776}, 225485776, 0n}, M.Belt{M.Empty{}, 536870912, 60n}], [0n, 5n, 4n, 3n, 6n, 7n], [0n, 0n], 3n, False{}}}

def a136() -> Pace:
  Pace{136n, 0n, Run{[M.Smelt{1n, 2n, 0n, 31, 1n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 21n}, M.Belt{M.One{M.Sand{}, 394600192}, 394600192, 0n}, M.Belt{M.Empty{}, 536870912, 43n}, M.Belt{M.Empty{}, 536870912, 19n}, M.Belt{M.One{M.Silicon{}, 375809696}, 375809696, 0n}, M.Belt{M.Empty{}, 536870912, 60n}], [0n, 5n, 4n, 3n, 6n, 7n], [0n, 0n], 1n, False{}}}

def a144() -> Pace:
  Pace{144n, 0n, Run{[M.Smelt{1n, 2n, 0n, 39, 1n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 29n}, M.Belt{M.Empty{}, 536870912, 0n}, M.Belt{M.One{M.Sand{}, 0}, 536870912, 0n}, M.Belt{M.Empty{}, 536870912, 27n}, M.Belt{M.One{M.Silicon{}, 526133664}, 526133664, 0n}, M.Belt{M.Empty{}, 536870912, 60n}], [0n, 5n, 4n, 3n, 6n, 7n], [0n, 0n], 4n, False{}}}

def a152() -> Pace:
  Pace{152n, 0n, Run{[M.Smelt{0n, 0n, 0n, 0, 1n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 37n}, M.Belt{M.Empty{}, 536870912, 8n}, M.Belt{M.One{M.Sand{}, 344026880}, 344026880, 0n}, M.Belt{M.One{M.Silicon{}, 344026880}, 344026880, 0n}, M.Belt{M.Empty{}, 536870912, 7n}, M.Belt{M.One{M.Silicon{}, 344026880}, 344026880, 0n}], [0n, 5n, 4n, 3n, 6n, 7n, 8n], [0n, 0n], 2n, False{}}}

def a160() -> Pace:
  Pace{160n, 1n, Run{[M.Smelt{0n, 1n, 0n, 0, 1n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 45n}, M.Belt{M.Empty{}, 536870912, 16n}, M.Belt{M.Empty{}, 536870912, 3n}, M.Belt{M.Empty{}, 536870912, 3n}, M.Belt{M.One{M.Silicon{}, 75161928}, 75161928, 0n}, M.Belt{M.Empty{}, 536870912, 3n}], [0n, 5n, 4n, 3n, 6n, 7n, 8n], [0n, 0n], 0n, False{}}}

def a168() -> Pace:
  Pace{168n, 1n, Run{[M.Smelt{0n, 1n, 0n, 0, 1n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 53n}, M.Belt{M.Empty{}, 536870912, 24n}, M.Belt{M.Empty{}, 536870912, 11n}, M.Belt{M.Empty{}, 536870912, 11n}, M.Belt{M.One{M.Silicon{}, 225485776}, 225485776, 0n}, M.Belt{M.Empty{}, 536870912, 11n}], [0n, 5n, 4n, 3n, 6n, 7n, 8n], [0n, 0n], 3n, False{}}}

def a176() -> Pace:
  Pace{176n, 1n, Run{[M.Smelt{0n, 1n, 0n, 0, 1n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 32n}, M.Belt{M.Empty{}, 536870912, 19n}, M.Belt{M.Empty{}, 536870912, 19n}, M.Belt{M.One{M.Silicon{}, 375809696}, 375809696, 0n}, M.Belt{M.Empty{}, 536870912, 19n}], [0n, 5n, 4n, 8n, 6n, 7n], [0n, 0n], 1n, False{}}}

def a184() -> Pace:
  Pace{184n, 1n, Run{[M.Smelt{0n, 1n, 0n, 0, 1n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 40n}, M.Belt{M.Empty{}, 536870912, 27n}, M.Belt{M.Empty{}, 536870912, 27n}, M.Belt{M.One{M.Silicon{}, 526133664}, 526133664, 0n}, M.Belt{M.Empty{}, 536870912, 27n}], [0n, 5n, 4n, 8n, 6n, 7n], [0n, 0n], 4n, False{}}}

def a192() -> Pace:
  Pace{192n, 1n, Run{[M.Smelt{0n, 1n, 0n, 0, 1n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 48n}, M.Belt{M.Empty{}, 536870912, 35n}, M.Belt{M.Empty{}, 536870912, 35n}, M.Belt{M.Empty{}, 536870912, 7n}, M.Belt{M.One{M.Silicon{}, 301023520}, 301023520, 0n}], [0n, 5n, 4n, 8n, 6n, 7n], [0n, 0n], 2n, False{}}}

def a197() -> Pace:
  Pace{197n, 1n, Run{[M.Smelt{0n, 1n, 0n, 0, 1n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 53n}, M.Belt{M.Empty{}, 536870912, 40n}, M.Belt{M.Empty{}, 536870912, 40n}, M.Belt{M.Empty{}, 536870912, 12n}, M.Belt{M.One{M.Silicon{}, 516040320}, 516040320, 0n}], [0n, 5n, 4n, 8n, 6n, 7n], [0n, 0n], 2n, False{}}}

def a_go0() -> {begin(cx_row()) == a0() : Pace}:
  {==}

def a_go8() -> {go(8n, cx_row(), cx_a(), a0()) == a8() : Pace}:
  {==}

def a_go16() -> {go(8n, cx_row(), cx_a(), a8()) == a16() : Pace}:
  {==}

def a_go24() -> {go(8n, cx_row(), cx_a(), a16()) == a24() : Pace}:
  {==}

def a_go32() -> {go(8n, cx_row(), cx_a(), a24()) == a32() : Pace}:
  {==}

def a_go40() -> {go(8n, cx_row(), cx_a(), a32()) == a40() : Pace}:
  {==}

def a_go48() -> {go(8n, cx_row(), cx_a(), a40()) == a48() : Pace}:
  {==}

def a_go56() -> {go(8n, cx_row(), cx_a(), a48()) == a56() : Pace}:
  {==}

def a_go64() -> {go(8n, cx_row(), cx_a(), a56()) == a64() : Pace}:
  {==}

def a_go72() -> {go(8n, cx_row(), cx_a(), a64()) == a72() : Pace}:
  {==}

def a_go80() -> {go(8n, cx_row(), cx_a(), a72()) == a80() : Pace}:
  {==}

def a_go88() -> {go(8n, cx_row(), cx_a(), a80()) == a88() : Pace}:
  {==}

def a_go96() -> {go(8n, cx_row(), cx_a(), a88()) == a96() : Pace}:
  {==}

def a_go104() -> {go(8n, cx_row(), cx_a(), a96()) == a104() : Pace}:
  {==}

def a_go112() -> {go(8n, cx_row(), cx_a(), a104()) == a112() : Pace}:
  {==}

def a_go120() -> {go(8n, cx_row(), cx_a(), a112()) == a120() : Pace}:
  {==}

def a_go128() -> {go(8n, cx_row(), cx_a(), a120()) == a128() : Pace}:
  {==}

def a_go136() -> {go(8n, cx_row(), cx_a(), a128()) == a136() : Pace}:
  {==}

def a_go144() -> {go(8n, cx_row(), cx_a(), a136()) == a144() : Pace}:
  {==}

def a_go152() -> {go(8n, cx_row(), cx_a(), a144()) == a152() : Pace}:
  {==}

def a_go160() -> {go(8n, cx_row(), cx_a(), a152()) == a160() : Pace}:
  {==}

def a_go168() -> {go(8n, cx_row(), cx_a(), a160()) == a168() : Pace}:
  {==}

def a_go176() -> {go(8n, cx_row(), cx_a(), a168()) == a176() : Pace}:
  {==}

def a_go184() -> {go(8n, cx_row(), cx_a(), a176()) == a184() : Pace}:
  {==}

def a_go192() -> {go(8n, cx_row(), cx_a(), a184()) == a192() : Pace}:
  {==}

def a_go197() -> {go(5n, cx_row(), cx_a(), a192()) == a197() : Pace}:
  {==}

def a_at8() -> {go(8n, cx_row(), cx_a(), begin(cx_row())) == a8() : Pace}:
  a_go8()

def a_at16() -> {go(16n, cx_row(), cx_a(), begin(cx_row())) == a16() : Pace}:
  chain(8n, 8n, 16n, cx_row(), cx_a(), begin(cx_row()), a8(), a16(), {==}, a_at8(), a_go16())

def a_at24() -> {go(24n, cx_row(), cx_a(), begin(cx_row())) == a24() : Pace}:
  chain(16n, 8n, 24n, cx_row(), cx_a(), begin(cx_row()), a16(), a24(), {==}, a_at16(), a_go24())

def a_at32() -> {go(32n, cx_row(), cx_a(), begin(cx_row())) == a32() : Pace}:
  chain(24n, 8n, 32n, cx_row(), cx_a(), begin(cx_row()), a24(), a32(), {==}, a_at24(), a_go32())

def a_at40() -> {go(40n, cx_row(), cx_a(), begin(cx_row())) == a40() : Pace}:
  chain(32n, 8n, 40n, cx_row(), cx_a(), begin(cx_row()), a32(), a40(), {==}, a_at32(), a_go40())

def a_at48() -> {go(48n, cx_row(), cx_a(), begin(cx_row())) == a48() : Pace}:
  chain(40n, 8n, 48n, cx_row(), cx_a(), begin(cx_row()), a40(), a48(), {==}, a_at40(), a_go48())

def a_at56() -> {go(56n, cx_row(), cx_a(), begin(cx_row())) == a56() : Pace}:
  chain(48n, 8n, 56n, cx_row(), cx_a(), begin(cx_row()), a48(), a56(), {==}, a_at48(), a_go56())

def a_at64() -> {go(64n, cx_row(), cx_a(), begin(cx_row())) == a64() : Pace}:
  chain(56n, 8n, 64n, cx_row(), cx_a(), begin(cx_row()), a56(), a64(), {==}, a_at56(), a_go64())

def a_at72() -> {go(72n, cx_row(), cx_a(), begin(cx_row())) == a72() : Pace}:
  chain(64n, 8n, 72n, cx_row(), cx_a(), begin(cx_row()), a64(), a72(), {==}, a_at64(), a_go72())

def a_at80() -> {go(80n, cx_row(), cx_a(), begin(cx_row())) == a80() : Pace}:
  chain(72n, 8n, 80n, cx_row(), cx_a(), begin(cx_row()), a72(), a80(), {==}, a_at72(), a_go80())

def a_at88() -> {go(88n, cx_row(), cx_a(), begin(cx_row())) == a88() : Pace}:
  chain(80n, 8n, 88n, cx_row(), cx_a(), begin(cx_row()), a80(), a88(), {==}, a_at80(), a_go88())

def a_at96() -> {go(96n, cx_row(), cx_a(), begin(cx_row())) == a96() : Pace}:
  chain(88n, 8n, 96n, cx_row(), cx_a(), begin(cx_row()), a88(), a96(), {==}, a_at88(), a_go96())

def a_at104() -> {go(104n, cx_row(), cx_a(), begin(cx_row())) == a104() : Pace}:
  chain(96n, 8n, 104n, cx_row(), cx_a(), begin(cx_row()), a96(), a104(), {==}, a_at96(), a_go104())

def a_at112() -> {go(112n, cx_row(), cx_a(), begin(cx_row())) == a112() : Pace}:
  chain(104n, 8n, 112n, cx_row(), cx_a(), begin(cx_row()), a104(), a112(), {==}, a_at104(), a_go112())

def a_at120() -> {go(120n, cx_row(), cx_a(), begin(cx_row())) == a120() : Pace}:
  chain(112n, 8n, 120n, cx_row(), cx_a(), begin(cx_row()), a112(), a120(), {==}, a_at112(), a_go120())

def a_at128() -> {go(128n, cx_row(), cx_a(), begin(cx_row())) == a128() : Pace}:
  chain(120n, 8n, 128n, cx_row(), cx_a(), begin(cx_row()), a120(), a128(), {==}, a_at120(), a_go128())

def a_at136() -> {go(136n, cx_row(), cx_a(), begin(cx_row())) == a136() : Pace}:
  chain(128n, 8n, 136n, cx_row(), cx_a(), begin(cx_row()), a128(), a136(), {==}, a_at128(), a_go136())

def a_at144() -> {go(144n, cx_row(), cx_a(), begin(cx_row())) == a144() : Pace}:
  chain(136n, 8n, 144n, cx_row(), cx_a(), begin(cx_row()), a136(), a144(), {==}, a_at136(), a_go144())

def a_at152() -> {go(152n, cx_row(), cx_a(), begin(cx_row())) == a152() : Pace}:
  chain(144n, 8n, 152n, cx_row(), cx_a(), begin(cx_row()), a144(), a152(), {==}, a_at144(), a_go152())

def a_at160() -> {go(160n, cx_row(), cx_a(), begin(cx_row())) == a160() : Pace}:
  chain(152n, 8n, 160n, cx_row(), cx_a(), begin(cx_row()), a152(), a160(), {==}, a_at152(), a_go160())

def a_at168() -> {go(168n, cx_row(), cx_a(), begin(cx_row())) == a168() : Pace}:
  chain(160n, 8n, 168n, cx_row(), cx_a(), begin(cx_row()), a160(), a168(), {==}, a_at160(), a_go168())

def a_at176() -> {go(176n, cx_row(), cx_a(), begin(cx_row())) == a176() : Pace}:
  chain(168n, 8n, 176n, cx_row(), cx_a(), begin(cx_row()), a168(), a176(), {==}, a_at168(), a_go176())

def a_at184() -> {go(184n, cx_row(), cx_a(), begin(cx_row())) == a184() : Pace}:
  chain(176n, 8n, 184n, cx_row(), cx_a(), begin(cx_row()), a176(), a184(), {==}, a_at176(), a_go184())

def a_at192() -> {go(192n, cx_row(), cx_a(), begin(cx_row())) == a192() : Pace}:
  chain(184n, 8n, 192n, cx_row(), cx_a(), begin(cx_row()), a184(), a192(), {==}, a_at184(), a_go192())

def a_at197() -> {go(197n, cx_row(), cx_a(), begin(cx_row())) == a197() : Pace}:
  chain(192n, 5n, 197n, cx_row(), cx_a(), begin(cx_row()), a192(), a197(), {==}, a_at192(), a_go197())

def b0() -> Pace:
  Pace{0n, 0n, Run{[M.Smelt{0n, 0n, 0n, 0, 0n}, M.Belt{M.Empty{}, 536870912, 0n}, M.Belt{M.Empty{}, 536870912, 0n}, M.Belt{M.Empty{}, 536870912, 0n}, M.Belt{M.Empty{}, 536870912, 0n}, M.Belt{M.Empty{}, 536870912, 0n}, M.Belt{M.Empty{}, 536870912, 0n}, M.Belt{M.Empty{}, 536870912, 0n}, M.Belt{M.Empty{}, 536870912, 0n}], [0n, 1n, 2n, 3n, 4n, 5n, 6n, 7n, 8n], [0n, 0n], 0n, False{}}}

def b8() -> Pace:
  Pace{8n, 0n, Run{[M.Smelt{0n, 0n, 0n, 0, 0n}, M.Belt{M.Empty{}, 536870912, 8n}, M.Belt{M.Empty{}, 536870912, 8n}, M.Belt{M.One{M.Sand{}, 344026880}, 344026880, 0n}, M.Belt{M.Empty{}, 536870912, 8n}, M.Belt{M.Empty{}, 536870912, 8n}, M.Belt{M.Empty{}, 536870912, 8n}, M.Belt{M.Empty{}, 536870912, 8n}, M.Belt{M.Empty{}, 536870912, 8n}], [0n, 1n, 2n, 3n, 4n, 5n, 6n, 7n, 8n], [0n, 0n], 3n, False{}}}

def b16() -> Pace:
  Pace{16n, 0n, Run{[M.Smelt{0n, 0n, 0n, 0, 0n}, M.Belt{M.Two{M.Coal{}, 172013440, M.Coal{}, 0}, 0, 0n}, M.Belt{M.Empty{}, 536870912, 16n}, M.Belt{M.One{M.Sand{}, 344026880}, 344026880, 0n}, M.Belt{M.One{M.Sand{}, 75161928}, 75161928, 0n}, M.Belt{M.Empty{}, 536870912, 16n}, M.Belt{M.Empty{}, 536870912, 16n}, M.Belt{M.Empty{}, 536870912, 16n}, M.Belt{M.Empty{}, 536870912, 16n}], [0n, 1n, 2n, 3n, 4n, 5n, 6n, 7n, 8n], [0n, 0n], 1n, False{}}}

def b24() -> Pace:
  Pace{24n, 0n, Run{[M.Smelt{0n, 0n, 0n, 0, 0n}, M.Belt{M.Two{M.Coal{}, 516040320, M.Coal{}, 301291968}, 301291968, 0n}, M.Belt{M.Empty{}, 536870912, 24n}, M.Belt{M.One{M.Sand{}, 528817856}, 528817856, 0n}, M.Belt{M.One{M.Sand{}, 225485776}, 225485776, 0n}, M.Belt{M.Empty{}, 536870912, 24n}, M.Belt{M.Empty{}, 536870912, 24n}, M.Belt{M.Empty{}, 536870912, 24n}, M.Belt{M.Empty{}, 536870912, 24n}], [0n, 1n, 2n, 3n, 4n, 5n, 6n, 7n, 8n], [0n, 0n], 4n, False{}}}

def b32() -> Pace:
  Pace{32n, 0n, Run{[M.Smelt{1n, 0n, 0n, 0, 0n}, M.Belt{M.Empty{}, 536870912, 2n}, M.Belt{M.One{M.Coal{}, 397445536}, 397445536, 0n}, M.Belt{M.One{M.Sand{}, 43003360}, 43003360, 0n}, M.Belt{M.Two{M.Sand{}, 375809696, M.Sand{}, 150323856}, 150323856, 0n}, M.Belt{M.Empty{}, 536870912, 32n}, M.Belt{M.Empty{}, 536870912, 32n}, M.Belt{M.Empty{}, 536870912, 32n}, M.Belt{M.Empty{}, 536870912, 32n}], [0n, 1n, 2n, 3n, 4n, 5n, 6n, 7n, 8n], [0n, 0n], 2n, False{}}}

def b40() -> Pace:
  Pace{40n, 0n, Run{[M.Smelt{2n, 0n, 0n, 0, 0n}, M.Belt{M.Empty{}, 536870912, 10n}, M.Belt{M.Empty{}, 536870912, 4n}, M.Belt{M.One{M.Sand{}, 387030240}, 387030240, 0n}, M.Belt{M.Two{M.Sand{}, 526133664, M.Sand{}, 300647712}, 300647712, 0n}, M.Belt{M.Empty{}, 536870912, 40n}, M.Belt{M.Empty{}, 536870912, 40n}, M.Belt{M.Empty{}, 536870912, 40n}, M.Belt{M.Empty{}, 536870912, 40n}], [0n, 1n, 2n, 3n, 4n, 5n, 6n, 7n, 8n], [0n, 0n], 0n, False{}}}

def b48() -> Pace:
  Pace{48n, 0n, Run{[M.Smelt{2n, 0n, 0n, 0, 0n}, M.Belt{M.Empty{}, 536870912, 18n}, M.Belt{M.Empty{}, 536870912, 12n}, M.Belt{M.Empty{}, 536870912, 4n}, M.Belt{M.Two{M.Sand{}, 450971680, M.Sand{}, 93952408}, 93952408, 0n}, M.Belt{M.One{M.Sand{}, 344026880}, 344026880, 0n}, M.Belt{M.Empty{}, 536870912, 48n}, M.Belt{M.Empty{}, 536870912, 48n}, M.Belt{M.Empty{}, 536870912, 48n}], [0n, 1n, 2n, 3n, 4n, 5n, 6n, 7n, 8n], [0n, 0n], 3n, False{}}}

def b56() -> Pace:
  Pace{56n, 0n, Run{[M.Smelt{2n, 1n, 0n, 0, 0n}, M.Belt{M.Empty{}, 536870912, 26n}, M.Belt{M.Empty{}, 536870912, 20n}, M.Belt{M.One{M.Sand{}, 215016800}, 215016800, 0n}, M.Belt{M.One{M.Sand{}, 244276256}, 244276256, 0n}, M.Belt{M.One{M.Sand{}, 172013440}, 172013440, 0n}, M.Belt{M.Empty{}, 536870912, 56n}, M.Belt{M.Empty{}, 536870912, 56n}, M.Belt{M.Empty{}, 536870912, 56n}], [0n, 1n, 2n, 3n, 4n, 5n, 6n, 7n, 8n], [0n, 0n], 1n, False{}}}

def b64() -> Pace:
  Pace{64n, 0n, Run{[M.Smelt{2n, 1n, 0n, 0, 0n}, M.Belt{M.Empty{}, 536870912, 34n}, M.Belt{M.Empty{}, 536870912, 28n}, M.Belt{M.Empty{}, 536870912, 0n}, M.Belt{M.Two{M.Sand{}, 394600192, M.Sand{}, 18790482}, 18790482, 0n}, M.Belt{M.One{M.Sand{}, 516040320}, 516040320, 0n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 60n}], [0n, 1n, 2n, 3n, 4n, 5n], [0n, 0n], 4n, False{}}}

def b72() -> Pace:
  Pace{72n, 0n, Run{[M.Smelt{2n, 2n, 0n, 7, 0n}, M.Belt{M.Empty{}, 536870912, 42n}, M.Belt{M.Empty{}, 536870912, 36n}, M.Belt{M.Empty{}, 536870912, 8n}, M.Belt{M.One{M.Sand{}, 169114336}, 169114336, 0n}, M.Belt{M.One{M.Sand{}, 43003360}, 43003360, 0n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 60n}], [0n, 1n, 2n, 3n, 4n, 5n], [0n, 0n], 2n, False{}}}

def b80() -> Pace:
  Pace{80n, 0n, Run{[M.Smelt{2n, 2n, 0n, 15, 0n}, M.Belt{M.Empty{}, 536870912, 50n}, M.Belt{M.Empty{}, 536870912, 44n}, M.Belt{M.Empty{}, 536870912, 16n}, M.Belt{M.One{M.Sand{}, 319438208}, 319438208, 0n}, M.Belt{M.One{M.Sand{}, 387030240}, 387030240, 0n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 60n}], [0n, 1n, 2n, 3n, 4n, 5n], [0n, 0n], 0n, False{}}}

def b88() -> Pace:
  Pace{88n, 0n, Run{[M.Smelt{2n, 3n, 0n, 23, 0n}, M.Belt{M.Empty{}, 536870912, 58n}, M.Belt{M.Empty{}, 536870912, 52n}, M.Belt{M.Empty{}, 536870912, 24n}, M.Belt{M.One{M.Sand{}, 469762176}, 469762176, 0n}, M.Belt{M.Empty{}, 536870912, 4n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 60n}], [0n, 1n, 2n, 3n, 4n, 5n], [0n, 0n], 3n, False{}}}

def b96() -> Pace:
  Pace{96n, 0n, Run{[M.Smelt{2n, 3n, 0n, 31, 0n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 32n}, M.Belt{M.Empty{}, 536870912, 4n}, M.Belt{M.One{M.Sand{}, 172013440}, 172013440, 0n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 60n}], [0n, 5n, 4n, 3n], [0n, 0n], 1n, False{}}}

def b104() -> Pace:
  Pace{104n, 0n, Run{[M.Smelt{2n, 3n, 0n, 39, 0n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 40n}, M.Belt{M.Empty{}, 536870912, 12n}, M.Belt{M.One{M.Sand{}, 516040320}, 516040320, 0n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 60n}], [0n, 5n, 4n, 3n], [0n, 0n], 4n, False{}}}

def b112() -> Pace:
  Pace{112n, 0n, Run{[M.Smelt{1n, 2n, 0n, 7, 1n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 48n}, M.Belt{M.Empty{}, 536870912, 20n}, M.Belt{M.Empty{}, 536870912, 7n}, M.Belt{M.One{M.Silicon{}, 344026880}, 344026880, 0n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 60n}], [0n, 5n, 4n, 3n, 6n], [0n, 0n], 2n, False{}}}

def b120() -> Pace:
  Pace{120n, 0n, Run{[M.Smelt{1n, 2n, 0n, 15, 1n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.One{M.Sand{}, 129010080}, 129010080, 0n}, M.Belt{M.Empty{}, 536870912, 28n}, M.Belt{M.Empty{}, 536870912, 15n}, M.Belt{M.Empty{}, 536870912, 3n}, M.Belt{M.One{M.Silicon{}, 75161928}, 75161928, 0n}, M.Belt{M.Empty{}, 536870912, 60n}], [0n, 5n, 4n, 3n, 6n, 7n], [0n, 0n], 0n, False{}}}

def b128() -> Pace:
  Pace{128n, 0n, Run{[M.Smelt{1n, 2n, 0n, 23, 1n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.One{M.Sand{}, 473036960}, 473036960, 0n}, M.Belt{M.Empty{}, 536870912, 36n}, M.Belt{M.Empty{}, 536870912, 23n}, M.Belt{M.Empty{}, 536870912, 11n}, M.Belt{M.One{M.Silicon{}, 225485776}, 225485776, 0n}, M.Belt{M.Empty{}, 536870912, 60n}], [0n, 5n, 4n, 3n, 6n, 7n], [0n, 0n], 3n, False{}}}

def b136() -> Pace:
  Pace{136n, 0n, Run{[M.Smelt{1n, 2n, 0n, 31, 1n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 6n}, M.Belt{M.One{M.Sand{}, 112742888}, 112742888, 0n}, M.Belt{M.Empty{}, 536870912, 31n}, M.Belt{M.Empty{}, 536870912, 19n}, M.Belt{M.One{M.Silicon{}, 375809696}, 375809696, 0n}, M.Belt{M.Empty{}, 536870912, 60n}], [0n, 5n, 4n, 3n, 6n, 7n], [0n, 0n], 1n, False{}}}

def b144() -> Pace:
  Pace{144n, 0n, Run{[M.Smelt{1n, 2n, 0n, 39, 1n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 14n}, M.Belt{M.One{M.Sand{}, 263066736}, 263066736, 0n}, M.Belt{M.Empty{}, 536870912, 39n}, M.Belt{M.Empty{}, 536870912, 27n}, M.Belt{M.One{M.Silicon{}, 526133664}, 526133664, 0n}, M.Belt{M.Empty{}, 536870912, 60n}], [0n, 5n, 4n, 3n, 6n, 7n], [0n, 0n], 4n, False{}}}

def b152() -> Pace:
  Pace{152n, 0n, Run{[M.Smelt{0n, 0n, 0n, 0, 1n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 22n}, M.Belt{M.One{M.Sand{}, 413390688}, 413390688, 0n}, M.Belt{M.Empty{}, 536870912, 47n}, M.Belt{M.One{M.Silicon{}, 344026880}, 344026880, 0n}, M.Belt{M.Empty{}, 536870912, 7n}, M.Belt{M.One{M.Silicon{}, 344026880}, 344026880, 0n}], [0n, 5n, 4n, 3n, 6n, 7n, 8n], [0n, 0n], 2n, False{}}}

def b160() -> Pace:
  Pace{160n, 1n, Run{[M.Smelt{0n, 0n, 0n, 0, 1n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 30n}, M.Belt{M.Empty{}, 536870912, 1n}, M.Belt{M.One{M.Sand{}, 43003360}, 43003360, 0n}, M.Belt{M.Empty{}, 536870912, 3n}, M.Belt{M.One{M.Silicon{}, 75161928}, 75161928, 0n}, M.Belt{M.Empty{}, 536870912, 3n}], [0n, 5n, 4n, 3n, 6n, 7n, 8n], [0n, 0n], 0n, False{}}}

def b168() -> Pace:
  Pace{168n, 1n, Run{[M.Smelt{0n, 0n, 0n, 0, 1n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 38n}, M.Belt{M.Empty{}, 536870912, 9n}, M.Belt{M.One{M.Sand{}, 387030240}, 387030240, 0n}, M.Belt{M.Empty{}, 536870912, 11n}, M.Belt{M.One{M.Silicon{}, 225485776}, 225485776, 0n}, M.Belt{M.Empty{}, 536870912, 11n}], [0n, 5n, 4n, 3n, 6n, 7n, 8n], [0n, 0n], 3n, False{}}}

def b176() -> Pace:
  Pace{176n, 1n, Run{[M.Smelt{0n, 1n, 0n, 0, 1n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 46n}, M.Belt{M.Empty{}, 536870912, 17n}, M.Belt{M.Empty{}, 536870912, 4n}, M.Belt{M.Empty{}, 536870912, 19n}, M.Belt{M.One{M.Silicon{}, 375809696}, 375809696, 0n}, M.Belt{M.Empty{}, 536870912, 19n}], [0n, 5n, 4n, 3n, 6n, 7n, 8n], [0n, 0n], 1n, False{}}}

def b184() -> Pace:
  Pace{184n, 1n, Run{[M.Smelt{0n, 1n, 0n, 0, 1n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 54n}, M.Belt{M.Empty{}, 536870912, 25n}, M.Belt{M.Empty{}, 536870912, 12n}, M.Belt{M.Empty{}, 536870912, 27n}, M.Belt{M.One{M.Silicon{}, 526133664}, 526133664, 0n}, M.Belt{M.Empty{}, 536870912, 27n}], [0n, 5n, 4n, 3n, 6n, 7n, 8n], [0n, 0n], 4n, False{}}}

def b192() -> Pace:
  Pace{192n, 1n, Run{[M.Smelt{0n, 1n, 0n, 0, 1n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 33n}, M.Belt{M.Empty{}, 536870912, 20n}, M.Belt{M.Empty{}, 536870912, 35n}, M.Belt{M.Empty{}, 536870912, 7n}, M.Belt{M.One{M.Silicon{}, 344026880}, 344026880, 0n}], [0n, 5n, 4n, 8n, 6n, 7n], [0n, 0n], 2n, False{}}}

def b197() -> Pace:
  Pace{197n, 2n, Run{[M.Smelt{0n, 1n, 0n, 0, 1n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 60n}, M.Belt{M.Empty{}, 536870912, 38n}, M.Belt{M.Empty{}, 536870912, 25n}, M.Belt{M.Empty{}, 536870912, 40n}, M.Belt{M.Empty{}, 536870912, 12n}, M.Belt{M.Empty{}, 536870912, 0n}], [0n, 5n, 4n, 8n, 6n, 7n], [0n, 0n], 2n, False{}}}

def b_go0() -> {begin(cx_row()) == b0() : Pace}:
  {==}

def b_go8() -> {go(8n, cx_row(), cx_b(), b0()) == b8() : Pace}:
  {==}

def b_go16() -> {go(8n, cx_row(), cx_b(), b8()) == b16() : Pace}:
  {==}

def b_go24() -> {go(8n, cx_row(), cx_b(), b16()) == b24() : Pace}:
  {==}

def b_go32() -> {go(8n, cx_row(), cx_b(), b24()) == b32() : Pace}:
  {==}

def b_go40() -> {go(8n, cx_row(), cx_b(), b32()) == b40() : Pace}:
  {==}

def b_go48() -> {go(8n, cx_row(), cx_b(), b40()) == b48() : Pace}:
  {==}

def b_go56() -> {go(8n, cx_row(), cx_b(), b48()) == b56() : Pace}:
  {==}

def b_go64() -> {go(8n, cx_row(), cx_b(), b56()) == b64() : Pace}:
  {==}

def b_go72() -> {go(8n, cx_row(), cx_b(), b64()) == b72() : Pace}:
  {==}

def b_go80() -> {go(8n, cx_row(), cx_b(), b72()) == b80() : Pace}:
  {==}

def b_go88() -> {go(8n, cx_row(), cx_b(), b80()) == b88() : Pace}:
  {==}

def b_go96() -> {go(8n, cx_row(), cx_b(), b88()) == b96() : Pace}:
  {==}

def b_go104() -> {go(8n, cx_row(), cx_b(), b96()) == b104() : Pace}:
  {==}

def b_go112() -> {go(8n, cx_row(), cx_b(), b104()) == b112() : Pace}:
  {==}

def b_go120() -> {go(8n, cx_row(), cx_b(), b112()) == b120() : Pace}:
  {==}

def b_go128() -> {go(8n, cx_row(), cx_b(), b120()) == b128() : Pace}:
  {==}

def b_go136() -> {go(8n, cx_row(), cx_b(), b128()) == b136() : Pace}:
  {==}

def b_go144() -> {go(8n, cx_row(), cx_b(), b136()) == b144() : Pace}:
  {==}

def b_go152() -> {go(8n, cx_row(), cx_b(), b144()) == b152() : Pace}:
  {==}

def b_go160() -> {go(8n, cx_row(), cx_b(), b152()) == b160() : Pace}:
  {==}

def b_go168() -> {go(8n, cx_row(), cx_b(), b160()) == b168() : Pace}:
  {==}

def b_go176() -> {go(8n, cx_row(), cx_b(), b168()) == b176() : Pace}:
  {==}

def b_go184() -> {go(8n, cx_row(), cx_b(), b176()) == b184() : Pace}:
  {==}

def b_go192() -> {go(8n, cx_row(), cx_b(), b184()) == b192() : Pace}:
  {==}

def b_go197() -> {go(5n, cx_row(), cx_b(), b192()) == b197() : Pace}:
  {==}

def b_at8() -> {go(8n, cx_row(), cx_b(), begin(cx_row())) == b8() : Pace}:
  b_go8()

def b_at16() -> {go(16n, cx_row(), cx_b(), begin(cx_row())) == b16() : Pace}:
  chain(8n, 8n, 16n, cx_row(), cx_b(), begin(cx_row()), b8(), b16(), {==}, b_at8(), b_go16())

def b_at24() -> {go(24n, cx_row(), cx_b(), begin(cx_row())) == b24() : Pace}:
  chain(16n, 8n, 24n, cx_row(), cx_b(), begin(cx_row()), b16(), b24(), {==}, b_at16(), b_go24())

def b_at32() -> {go(32n, cx_row(), cx_b(), begin(cx_row())) == b32() : Pace}:
  chain(24n, 8n, 32n, cx_row(), cx_b(), begin(cx_row()), b24(), b32(), {==}, b_at24(), b_go32())

def b_at40() -> {go(40n, cx_row(), cx_b(), begin(cx_row())) == b40() : Pace}:
  chain(32n, 8n, 40n, cx_row(), cx_b(), begin(cx_row()), b32(), b40(), {==}, b_at32(), b_go40())

def b_at48() -> {go(48n, cx_row(), cx_b(), begin(cx_row())) == b48() : Pace}:
  chain(40n, 8n, 48n, cx_row(), cx_b(), begin(cx_row()), b40(), b48(), {==}, b_at40(), b_go48())

def b_at56() -> {go(56n, cx_row(), cx_b(), begin(cx_row())) == b56() : Pace}:
  chain(48n, 8n, 56n, cx_row(), cx_b(), begin(cx_row()), b48(), b56(), {==}, b_at48(), b_go56())

def b_at64() -> {go(64n, cx_row(), cx_b(), begin(cx_row())) == b64() : Pace}:
  chain(56n, 8n, 64n, cx_row(), cx_b(), begin(cx_row()), b56(), b64(), {==}, b_at56(), b_go64())

def b_at72() -> {go(72n, cx_row(), cx_b(), begin(cx_row())) == b72() : Pace}:
  chain(64n, 8n, 72n, cx_row(), cx_b(), begin(cx_row()), b64(), b72(), {==}, b_at64(), b_go72())

def b_at80() -> {go(80n, cx_row(), cx_b(), begin(cx_row())) == b80() : Pace}:
  chain(72n, 8n, 80n, cx_row(), cx_b(), begin(cx_row()), b72(), b80(), {==}, b_at72(), b_go80())

def b_at88() -> {go(88n, cx_row(), cx_b(), begin(cx_row())) == b88() : Pace}:
  chain(80n, 8n, 88n, cx_row(), cx_b(), begin(cx_row()), b80(), b88(), {==}, b_at80(), b_go88())

def b_at96() -> {go(96n, cx_row(), cx_b(), begin(cx_row())) == b96() : Pace}:
  chain(88n, 8n, 96n, cx_row(), cx_b(), begin(cx_row()), b88(), b96(), {==}, b_at88(), b_go96())

def b_at104() -> {go(104n, cx_row(), cx_b(), begin(cx_row())) == b104() : Pace}:
  chain(96n, 8n, 104n, cx_row(), cx_b(), begin(cx_row()), b96(), b104(), {==}, b_at96(), b_go104())

def b_at112() -> {go(112n, cx_row(), cx_b(), begin(cx_row())) == b112() : Pace}:
  chain(104n, 8n, 112n, cx_row(), cx_b(), begin(cx_row()), b104(), b112(), {==}, b_at104(), b_go112())

def b_at120() -> {go(120n, cx_row(), cx_b(), begin(cx_row())) == b120() : Pace}:
  chain(112n, 8n, 120n, cx_row(), cx_b(), begin(cx_row()), b112(), b120(), {==}, b_at112(), b_go120())

def b_at128() -> {go(128n, cx_row(), cx_b(), begin(cx_row())) == b128() : Pace}:
  chain(120n, 8n, 128n, cx_row(), cx_b(), begin(cx_row()), b120(), b128(), {==}, b_at120(), b_go128())

def b_at136() -> {go(136n, cx_row(), cx_b(), begin(cx_row())) == b136() : Pace}:
  chain(128n, 8n, 136n, cx_row(), cx_b(), begin(cx_row()), b128(), b136(), {==}, b_at128(), b_go136())

def b_at144() -> {go(144n, cx_row(), cx_b(), begin(cx_row())) == b144() : Pace}:
  chain(136n, 8n, 144n, cx_row(), cx_b(), begin(cx_row()), b136(), b144(), {==}, b_at136(), b_go144())

def b_at152() -> {go(152n, cx_row(), cx_b(), begin(cx_row())) == b152() : Pace}:
  chain(144n, 8n, 152n, cx_row(), cx_b(), begin(cx_row()), b144(), b152(), {==}, b_at144(), b_go152())

def b_at160() -> {go(160n, cx_row(), cx_b(), begin(cx_row())) == b160() : Pace}:
  chain(152n, 8n, 160n, cx_row(), cx_b(), begin(cx_row()), b152(), b160(), {==}, b_at152(), b_go160())

def b_at168() -> {go(168n, cx_row(), cx_b(), begin(cx_row())) == b168() : Pace}:
  chain(160n, 8n, 168n, cx_row(), cx_b(), begin(cx_row()), b160(), b168(), {==}, b_at160(), b_go168())

def b_at176() -> {go(176n, cx_row(), cx_b(), begin(cx_row())) == b176() : Pace}:
  chain(168n, 8n, 176n, cx_row(), cx_b(), begin(cx_row()), b168(), b176(), {==}, b_at168(), b_go176())

def b_at184() -> {go(184n, cx_row(), cx_b(), begin(cx_row())) == b184() : Pace}:
  chain(176n, 8n, 184n, cx_row(), cx_b(), begin(cx_row()), b176(), b184(), {==}, b_at176(), b_go184())

def b_at192() -> {go(192n, cx_row(), cx_b(), begin(cx_row())) == b192() : Pace}:
  chain(184n, 8n, 192n, cx_row(), cx_b(), begin(cx_row()), b184(), b192(), {==}, b_at184(), b_go192())

def b_at197() -> {go(197n, cx_row(), cx_b(), begin(cx_row())) == b197() : Pace}:
  chain(192n, 5n, 197n, cx_row(), cx_b(), begin(cx_row()), b192(), b197(), {==}, b_at192(), b_go197())

# made_by(n) from a state reached after n ticks.
def made_at(-n: Nat, +r: Row, +x: +List<+List<Nat>>, -p: Pace, -m: Nat,
  reach: {go(n, r, x, begin(r)) == p : Pace}, mk: {made_of(p) == m : Nat}) -> {made_by(n, r, x) == m : Nat}:
  %Equal.sym(Pace, go(n, r, x, begin(r)), p, reach) : {made_of(_) == m : Nat}
  mk

def a_made() -> {made_of(a197()) == 1n : Nat}:
  {==}

def b_made() -> {made_of(b197()) == 2n : Nat}:
  {==}

# The counterexample: a is ahead of b at every inlet, and behind at the exit.
law not_monotone:
  Yes(ahead(cx_a(), cx_b())) & ({made_by(197n, cx_row(), cx_a()) == 1n : Nat} &
    {made_by(197n, cx_row(), cx_b()) == 2n : Nat})

def not_monotone():
  (cx_ahead(), (made_at(197n, cx_row(), cx_a(), a197(), 1n, a_at197(), a_made()),
    made_at(197n, cx_row(), cx_b(), b197(), 2n, b_at197(), b_made())))
