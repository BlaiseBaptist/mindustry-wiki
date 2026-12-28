import Base
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate
import ./Service.bend as Service
import ./Timing.bend as T

# What it means that n copies of a print serve a request, for all blocks. Each
# copy gets an equal share of the request and has inlets of its own.
#
# Blocks.runs_always asks for the full silicon rate under Float timing too. The
# game's rounding costs a smelter one tick in 2,796,201, so no print makes 1.5
# silicon per second per smelter under Float, and that law refuses every print
# that runs at exactly its full rate. Here Nominal timing has to deliver the
# request, and under Float the smelters have to do the request's work, with a
# bounded number of ticks lost for ever (Timing.busy_on). Smelters beyond what
# the request needs may pause.
#
# Not covered: every timer starts at the same tick here. In the game a block's
# timer starts when the block is placed.

# ---- The order in which blocks update ----

# Filed: the order of the tiles in the file. Built: any other order in which
# the site's blocks may have been built, by their numbers.
type Order is Data:
  Filed{}
  Built{ks: +List<Nat>}

def count(ks: +List<Nat>, +k: Nat) -> Nat:
  match ks:
    case Nil{}:
      0n
    case Con{j, rest}:
      Nat.add(M.ones(Nat.is_eq(j, k)), count(rest, k))

# Each number of xs is as often in ys.
def within(xs: +List<Nat>, +all: +List<Nat>, +ys: +List<Nat>) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{+x, rest}:
      Nat.is_eq(count(all, x), count(ys, x)) && within(rest, all, ys)

def shuffled(+xs: +List<Nat>, +ys: +List<Nat>) -> Bool:
  within(xs, xs, ys) && within(ys, ys, xs)

def filed_order(x: B.Live) -> +List<Nat>:
  match x:
    case B.Live{m, B.State{cells, order, levels, clock, warm, fault}}:
      order

def is_order(o: Order, +j: B.Job) -> Bool:
  match o:
    case Filed{}:
      True{}
    case Built{ks}:
      shuffled(ks, filed_order(B.init(j)))

def reorder(x: B.Live, ks: +List<Nat>) -> B.Live:
  match x:
    case B.Live{m, B.State{cells, order, levels, clock, warm, fault}}:
      B.Live{m, B.State{cells, ks, levels, clock, warm, fault}}

# In the file's order this is Blocks.init itself.
def start(o: Order, +j: B.Job) -> B.Live:
  match o:
    case Filed{}:
      B.init(j)
    case Built{ks}:
      reorder(B.init(j), ks)

# ---- Running ----

def clocks(cs: +List<B.Cell>) -> +List<U32>:
  match cs:
    case Nil{}:
      Nil{}
    case Con{B.Smelt{coal, sand, made, p, turn}, r}:
      p <> clocks(r)
    case Con{c, r}:
      clocks(r)

def dial(x: B.Live) -> T.Dial:
  match x:
    case B.Live{m, B.State{cells, order, levels, clock, warm, fault}}:
      T.Dial{fault, clocks(cells)}

# The request's silicon and no more coal and sand than its budgets.
def serves(+x: B.Live, +q: Rate.Request, +n: Nat) -> Type:
  Service.serves(~B.Live, ~B.step, ~B.silicon, ~B.coal, ~B.sand, q, x, n)

# The request's silicon alone.
def delivers(+x: B.Live, +q: Rate.Request, +n: Nat) -> Type:
  Service.delivers(~B.Live, ~B.step, ~B.silicon, Rate.per_tick(T.wanted_of(q)), x, n)

def busy(+x: B.Live, +q: Rate.Request, +n: Nat) -> Type:
  T.busy_on(~B.Live, ~B.step, ~dial, x, q, n)

# ---- Inlets ----

# What the smelters of one copy use for q, one copy's share: a coal and two
# sand per silicon.
def use(q: Rate.Request, item: M.Item) -> Rate.Rate:
  match item:
    case M.Coal{}:
      T.wanted_of(q)
    case M.Sand{}:
      Rate.scale(2n, T.wanted_of(q))
    case M.Silicon{}:
      Rate.Rate{0n, 0n}

def full(r: Rate.Rate) -> Bool:
  Rate.is_le(Rate.Rate{30n, 0n}, r)

# How many inlets of the item bring less than 30 a second.
def slack(ins: +List<P.Inlet>, +item: M.Item) -> Nat:
  match ins:
    case Nil{}:
      0n
    case Con{P.Inlet{x, y, from, i, rate}, rest}:
      Nat.add(M.ones(M.same_item(i, item) && Bool.not(full(rate))), slack(rest, item))

# P10 for one item: the inlets bring what is used, there are at most
# ceil(use / 30) of them, and all but one are full. Blocks.legal has the budget.
def enough(+ins: +List<P.Inlet>, +item: M.Item, +u: Rate.Rate) -> Bool:
  Rate.is_le(u, P.total(ins, item)) && (B.minimal(B.inlets_of(ins, item), u) && Nat.is_le(slack(ins, item), 1n))

def inlets(d: B.Design) -> +List<P.Inlet>:
  match d:
    case B.Design{layout, ins, outs, grid}:
      ins

# q: one copy's share.
def legal(+d: B.Design, +q: Rate.Request) -> Bool:
  B.legal(d, q) &&
    (enough(inlets(d), M.Coal{}, use(q, M.Coal{})) && enough(inlets(d), M.Sand{}, use(q, M.Sand{})))

# ---- More supply than is used (P11) ----

# The inlets with other rates, in order. Where rs ends, the design's own stay.
def refit(ins: +List<P.Inlet>, rs: +List<Rate.Rate>) -> +List<P.Inlet>:
  match ins rs:
    case Nil{} _:
      Nil{}
    case Con{i, rest} Nil{}:
      i <> rest
    case Con{P.Inlet{x, y, from, item, old}, rest} Con{r, more}:
      P.Inlet{x, y, from, item, r} <> refit(rest, more)

def supplied(d: B.Design, rs: +List<Rate.Rate>) -> B.Design:
  match d:
    case B.Design{layout, ins, outs, grid}:
      B.Design{layout, refit(ins, rs), outs, grid}

def takes(s: Maybe<&2, B.Spot>, r: Rate.Rate) -> Bool:
  match s:
    case None{}:
      False{}
    case Some{B.Spot{k, B.Tile{b, x, y, rot, item, to, links}}}:
      Rate.is_le(r, B.carries(b))

# before: the design's other inlets that came earlier. An inlet may bring any
# rate its block carries, down to its own rate or to what the smelters use
# beyond the design's other inlets, whichever is less.
def offer(ins: +List<P.Inlet>, rs: +List<Rate.Rate>, +before: +List<P.Inlet>, +tiles: +List<B.Tile>, +q: Rate.Request) ->
    Bool:
  match ins rs:
    case Con{P.Inlet{+x, +y, +from, +item, +old}, +rest} Con{+r, more}:
      takes(B.find(tiles, 0n, x, y), r) && ((Rate.is_le(old, r) ||
        Rate.is_le(use(q, item), P.total(P.Inlet{x, y, from, item, r} <> List.append(&2, P.Inlet, before, rest), item))) &&
        offer(rest, more, P.Inlet{x, y, from, item, old} <> before, tiles, q))
    case _ _:
      True{}

# rs are rates the outside may offer instead of the design's, each inlet on its own.
def offers(+d: B.Design, rs: +List<Rate.Rate>, +q: Rate.Request) -> Bool:
  offer(inlets(d), rs, Nil{}, B.tiles_of(d), q)

# ---- The law ----

# At the design's own rates, for every order of every block's neighbours and
# every start of the unloaders' counters (P12), under both timings (P8).
def runs(+o: Order, +q: Rate.Request, +d: B.Design, +n: Nat) -> Type:
  @l:B.Luck -> serves(start(o, B.Job{d, M.Nominal{}, l}), q, n) & busy(start(o, B.Job{d, M.Float{}, l}), q, n)

# The same at every rate the outside may offer. Coal and sand are not held to
# the budget here: a smelter that isn't needed may run on what is offered.
def keeps(+o: Order, +q: Rate.Request, +d: B.Design, +n: Nat) -> Type:
  @rs:+List<Rate.Rate> -> M.Yes(offers(d, rs, M.split(q, Nat.sub(n, 1n)))) -> @l:B.Luck ->
    delivers(start(o, B.Job{supplied(d, rs), M.Nominal{}, l}), q, n) &
      busy(start(o, B.Job{supplied(d, rs), M.Float{}, l}), q, n)

def works_in(+o: Order, +q: Rate.Request, +d: B.Design, +n: Nat) -> Type:
  M.Yes(legal(d, M.split(q, Nat.sub(n, 1n)))) & (runs(o, q, d, n) & keeps(o, q, d, n))

# The law: the blocks update in the file's order.
# Rule.works is the official law now. It is stricter (uneven supply) and implies this one.
def works(+q: Rate.Request, +d: B.Design, +n: Nat) -> Type:
  works_in(Filed{}, q, d, n)

# Stronger: in every order they may have been built.
def works_built(+q: Rate.Request, +d: B.Design, +n: Nat) -> Type:
  @o:Order -> M.Yes(is_order(o, B.job(d))) -> works_in(o, q, d, n)

def built_works(+q: Rate.Request, +d: B.Design, +n: Nat, w: works_built(q, d, n)) -> works(q, d, n):
  w(Filed{}, {==})

# What the first version of this file called works: legal by the budget only,
# and running at the design's own rates. Everything proved from it holds for works.
def works1(+q: Rate.Request, +d: B.Design, +n: Nat) -> Type:
  M.Yes(B.legal(d, M.split(q, Nat.sub(n, 1n)))) &
    (@l:B.Luck -> B.serves(B.Job{d, M.Nominal{}, l}, q, n) &
      T.busy_on(~B.Live, ~B.step, ~dial, B.init(B.Job{d, M.Float{}, l}), q, n))

def works_works1(+q: Rate.Request, +d: B.Design, +n: Nat, w: works(q, d, n)) -> works1(q, d, n):
  (ok, more) = w
  (own, any) = more
  (M.left(B.legal(d, M.split(q, Nat.sub(n, 1n))),
    enough(inlets(d), M.Coal{}, use(M.split(q, Nat.sub(n, 1n)), M.Coal{})) &&
      enough(inlets(d), M.Sand{}, use(M.split(q, Nat.sub(n, 1n)), M.Sand{})), ok), own)

# ---- Answers ----

# Nothing is built for a request of nothing: no print, no copies, score 0.
type Answer is Data:
  Blank{}
  Print{design: B.Design, copies: Nat}

def answers(+q: Rate.Request, a: Answer) -> Type:
  match a:
    case Blank{}:
      M.Yes(Nat.is_eq(Rate.num(T.wanted_of(q)), 0n))
    case Print{+d, +n}:
      M.Yes(Nat.is_lt(0n, n)) & works(q, d, n)
