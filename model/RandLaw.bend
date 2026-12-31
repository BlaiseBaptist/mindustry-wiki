import Base
import ../Inventory.bend as I
import ./AnySupply.bend as S
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./GenLiquids.bend as W
import ./Machine.bend as M
import ./Ports.bend as P
import ./RandBlocks.bend as X
import ./Rate.bend as R

# The proposed law for prints whose makers draw their items at random (separator,
# disassembler). explore/random/LAW.md says why it is this one.
#
# A print keeps up if, for every pattern in which its inputs arrive and for every
# sequence of draws, up to one constant for all of them:
# 1. its makers do the work that is asked for (so the luck of the draws never costs a craft),
# 2. each item that is drawn comes out,
# 3. no outlet ever gives anything but what it is there for.
# What it makes of the wanted item is then its share of the draws; `RandMean.bend` turns that
# into a rate for draws that keep near their average.

# ---- What is asked for ----

# What an outlet is there for: one item, anything but that item, or anything.
type Sort is Data:
  Only{item: Nat}
  Rest{item: Nat}
  Any{}

# recipe:  its goal and uses count crafts, not items (RandRecipes)
# goal:    Some{i}: every outlet gives only i or never i. None: outlets may mix.
# want:    crafts a second
# budget:  how much of each item from outside there is
# there:   how much of each liquid there is, units a second
type Ask is Data:
  Ask{recipe: G.Recipe, mixes: +List<X.Mix>, drinks: +List<W.Drink>, goal: Maybe<&2, Nat>, want: R.Rate, budget: +List<R.Rate>,
    there: +List<R.Rate>}

# A print with its pipes, and what each of its outlets is there for.
type Plan is Data:
  Plan{wet: W.Wet, sorts: +List<Sort>}

def dry(p: Plan) -> G.Design:
  match p:
    case Plan{w, sorts}:
      W.dry_of(w)

def sorts_of(p: Plan) -> +List<Sort>:
  match p:
    case Plan{w, sorts}:
      sorts

def recipe_of(a: Ask) -> G.Recipe:
  match a:
    case Ask{r, ms, ds, goal, want, budget, there}:
      r

def mixes_of(a: Ask) -> +List<X.Mix>:
  match a:
    case Ask{r, ms, ds, goal, want, budget, there}:
      ms

def goal_of(a: Ask) -> Maybe<&2, Nat>:
  match a:
    case Ask{r, ms, ds, goal, want, budget, there}:
      goal

def want_of(a: Ask) -> R.Rate:
  match a:
    case Ask{r, ms, ds, goal, want, budget, there}:
      want

def request(a: Ask) -> L.Request:
  match a:
    case Ask{r, ms, ds, goal, want, budget, there}:
      L.Request{r, want, budget}

def order(a: Ask) -> W.Order:
  match a:
    case Ask{r, ms, ds, goal, want, budget, there}:
      W.Order{L.Request{r, want, budget}, ds, there}

# ---- Legality ----

# The ports, the box and the items are as GenLaw says, the pipes as GenLiquids; every outlet has its
# sort, and that is one the request allows.
def allowed(goal: Maybe<&2, Nat>, s: Sort) -> Bool:
  match goal:
    case None{}:
      True{}
    case Some{g}:
      match s:
        case Only{i}:
          Nat.is_eq(i, g)
        case Rest{i}:
          Nat.is_eq(i, g)
        case Any{}:
          False{}

def all_allowed(ss: +List<Sort>, +goal: Maybe<&2, Nat>) -> Bool:
  match ss:
    case Nil{}:
      True{}
    case Con{s, r}:
      allowed(goal, s) && all_allowed(r, goal)

def outlets(d: G.Design) -> +List<P.Outlet>:
  match d:
    case G.Design{layout, ins, outs, grid}:
      outs

def as_many(outs: +List<P.Outlet>, ss: +List<Sort>) -> Bool:
  match outs ss:
    case Nil{} Nil{}:
      True{}
    case Con{o, r} Con{s, t}:
      as_many(r, t)
    case _ _:
      False{}

def marked(+a: Ask, +p: Plan) -> Bool:
  as_many(outlets(dry(p)), sorts_of(p)) && all_allowed(sorts_of(p), goal_of(a))

def wet_of(p: Plan) -> W.Wet:
  match p:
    case Plan{w, sorts}:
      w

def legal(+a: Ask, +p: Plan, +n: Nat) -> Bool:
  marked(a, p) && (W.plumbed(order(a), wet_of(p), n) && L.legal(dry(p), L.split(request(a), Nat.sub(n, 1n))))

# ---- A run ----

# What the outside does in a tick: which inlets get an item (as AnySupply), and what is drawn
# (as RandBlocks.step).
type Day is Data:
  Day{haul: S.Haul, rolls: +List<Nat>}

def loaded(m: G.Plant, h: S.Haul) -> G.Plant:
  match m:
    case G.Plant{parts, feeds, gauge}:
      G.Plant{parts, L.loaded(feeds, S.brings_of(h)), gauge}

def fed(h: S.Haul, x: X.Live) -> X.Live:
  match x:
    case X.Live{ds, m, s, got}:
      X.Live{ds, loaded(m, h), s, got}

def haul_of(d: Day) -> S.Haul:
  match d:
    case Day{h, rolls}:
      h

def rolls_of(d: Day) -> +List<Nat>:
  match d:
    case Day{h, rolls}:
      rolls

def next(+d: Day, x: X.Live) -> X.Live:
  X.step(rolls_of(d), fed(haul_of(d), x))

# work:  ticks in which a maker went on with its craft, over all makers that draw
# made:  how many of each item were drawn
# gave:  how many of each item the outlets gave
# clean: no fault, and no outlet gave what it isn't there for
type Tally is Data:
  Tally{work: Nat, made: +List<Nat>, gave: +List<Nat>, clean: Bool}

def work_of(t: Tally) -> Nat:
  match t:
    case Tally{w, m, g, c}:
      w

def made_of(t: Tally) -> +List<Nat>:
  match t:
    case Tally{w, m, g, c}:
      m

def gave_of(t: Tally) -> +List<Nat>:
  match t:
    case Tally{w, m, g, c}:
      g

def clean_of(t: Tally) -> Bool:
  match t:
    case Tally{w, m, g, c}:
      c

def plus(xs: +List<Nat>, ys: +List<Nat>) -> +List<Nat>:
  match xs ys:
    case Nil{} ys:
      ys
    case Con{x, r} Nil{}:
      x <> r
    case Con{x, r} Con{y, s}:
      Nat.add(x, y) <> plus(r, s)

def add(a: Tally, b: Tally) -> Tally:
  match a b:
    case Tally{w, m, g, c} Tally{v, n, h, d}:
      Tally{Nat.add(w, v), plus(m, n), plus(g, h), c && d}

# How many makers that draw got on with their craft between these cells. A maker that works
# adds a full tick to its progress, one that stands still leaves it.
def busy(items: +List<Maybe<&2, Nat>>, xs: +List<G.Cell>, ys: +List<G.Cell>) -> Nat:
  match items xs ys:
    case Con{Some{i}, r} Con{G.Craft{k, h, p, t}, s} Con{G.Craft{k2, h2, q, t2}, u}:
      Nat.add(M.ones(Bool.not(U32.is_eq(p, q))), busy(r, s, u))
    case Con{i, r} Con{x, s} Con{y, u}:
      busy(r, s, u)
    case _ _ _:
      0n

def unit(n: Nat) -> +List<Nat>:
  match n:
    case 0n:
      [1n]
    case 1n+k:
      0n <> unit(k)

def made_if(yes: Bool, i: Nat, rest: +List<Nat>) -> +List<Nat>:
  match yes:
    case True{}:
      plus(unit(i), rest)
    case False{}:
      rest

# The items of the crafts that ended: there the progress went back.
def ended(items: +List<Maybe<&2, Nat>>, xs: +List<G.Cell>, ys: +List<G.Cell>) -> +List<Nat>:
  match items xs ys:
    case Con{Some{i}, r} Con{G.Craft{k, h, p, t}, s} Con{G.Craft{k2, h2, q, t2}, u}:
      made_if(U32.is_lt(q, p), i, ended(r, s, u))
    case Con{i, r} Con{x, s} Con{y, u}:
      ended(r, s, u)
    case _ _ _:
      Nil{}

def all_of(gs: +List<+List<Nat>>) -> +List<Nat>:
  match gs:
    case Nil{}:
      Nil{}
    case Con{g, r}:
      plus(g, all_of(r))

def none(xs: +List<Nat>) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{x, r}:
      Nat.is_eq(x, 0n) && none(r)

def fits(s: Sort, +got: +List<Nat>) -> Bool:
  match s:
    case Only{i}:
      none(G.set_at(got, i, 0n))
    case Rest{i}:
      Nat.is_eq(G.nth0(got, i), 0n)
    case Any{}:
      True{}

def all_fit(ss: +List<Sort>, gs: +List<+List<Nat>>) -> Bool:
  match ss gs:
    case Con{s, r} Con{g, t}:
      fits(s, g) && all_fit(r, t)
    case _ _:
      True{}

def cells_of(x: X.Live) -> +List<G.Cell>:
  match x:
    case X.Live{ds, m, G.State{cells, o, l, c, w, f}, got}:
      cells

def tallied(items: +List<Maybe<&2, Nat>>, xs: +List<G.Cell>, y: X.Live, ss: +List<Sort>) -> Tally:
  match y:
    case X.Live{ds, m, G.State{+ys, o, l, c, w, fault}, +got}:
      +its = items
      +old = xs
      Tally{busy(its, old, ys), ended(its, old, ys), all_of(got), Bool.not(fault) && all_fit(ss, got)}

# What happens in a tick.
def day(+d: Day, +x: X.Live, ss: +List<Sort>) -> Tally:
  tallied(X.dealt(X.draws_in(x), rolls_of(d)), cells_of(x), next(d, x), ss)

def zero() -> Tally:
  Tally{0n, Nil{}, Nil{}, True{}}

# What a print does in the days of w, the first one first.
def total(w: +List<Day>, +x: X.Live, +ss: +List<Sort>) -> Tally:
  match w:
    case Nil{}:
      zero()
    case Con{+d, rest}:
      add(day(d, x, ss), total(rest, next(d, x), ss))

# ---- Arrivals ----

def levels_of(x: X.Live) -> +List<Nat>:
  match x:
    case X.Live{ds, m, G.State{cells, o, levels, c, w, f}, got}:
      levels

def look(+i: Nat, d: Day, x: X.Live) -> S.Seen:
  S.Seen{S.nth_bool(S.brings_of(haul_of(d)), i), Nat.is_le(5n, S.nth_nat(levels_of(x), i))}

def seen(w: +List<Day>, +i: Nat, +x: X.Live) -> +List<S.Seen>:
  match w:
    case Nil{}:
      Nil{}
    case Con{+d, rest}:
      look(i, d, next(d, x)) <> seen(rest, i, next(d, x))

# Every inlet brings what gs guarantees, in items a tick (GenLaw.Fair).
def Fair(+gs: +List<R.Rate>, +w: +List<Day>, +x: X.Live) -> Type:
  @+i:Nat -> S.Enough(S.nth_rate(gs, i), seen(w, i, x))

# ---- The law ----

def days(w: +List<Day>) -> Nat:
  List.length(&2, Day, w)

# With t: what happens in the days of a run. r: the work a tick, over all makers of all
# n copies. c: how far it may be behind.
def Behind(+r: R.Rate, +n: Nat, +c: Nat, +w: +List<Day>, +t: Tally) -> Type:
  I.covers(Nat.mul(R.num(r), days(w)), Nat.add(Nat.mul(R.den(r), Nat.mul(n, work_of(t))), c)) &
    ((@+i:Nat -> I.covers(G.nth0(made_of(t), i), Nat.add(G.nth0(gave_of(t), i), c))) & M.Yes(clean_of(t)))

# n copies of a print in the state x do work at the rate r and give all they draw.
def Steady(+r: R.Rate, +n: Nat, +gs: +List<R.Rate>, +x: X.Live, +ss: +List<Sort>) -> Type:
  &c:Nat -> @+w:+List<Day> -> Fair(gs, w, x) -> Behind(r, n, c, w, total(w, x, ss))

# craftTime of the recipe's maker.
def craft_ticks(r: G.Recipe) -> Nat:
  match r:
    case G.Recipe{items, goal, first, grain, Con{k, more}, uses, toils}:
      G.ticks_of(k)
    case G.Recipe{items, goal, first, grain, Nil{}, uses, toils}:
      0n

# The ticks of work a tick that this many crafts a second take.
def work_rate(+r: G.Recipe, want: R.Rate) -> R.Rate:
  R.per_tick(L.times(R.Rate{craft_ticks(r), 0n}, want))

def begin(+a: Ask, +d: G.Design, t: M.Timing, l: B.Luck) -> X.Live:
  X.init(mixes_of(a), G.Job{recipe_of(a), d, t, l})

# As GenLaw.keeps_any. rs: the rates the print is connected for. gs: what the inlets guarantee.
def keeps(+a: Ask, +p: Plan, +n: Nat) -> Type:
  @+rs:+List<R.Rate> -> @+gs:+List<R.Rate> ->
    M.Yes(L.offers(dry(p), rs, L.split(request(a), Nat.sub(n, 1n)))) -> M.Yes(L.offers(dry(p), gs, L.split(request(a), Nat.sub(n, 1n)))) ->
    M.Yes(L.suits(L.inlets(L.supplied(dry(p), rs)), L.inlets(L.supplied(dry(p), gs)))) -> @+l:B.Luck -> @+t:M.Timing ->
      Steady(work_rate(recipe_of(a), want_of(a)), n, L.asked(L.supplied(dry(p), gs)), begin(a, L.supplied(dry(p), rs), t, l), sorts_of(p))

# The law: n copies of p, each with an equal share of what a asks for and allows.
def works(+a: Ask, +p: Plan, +n: Nat) -> Type:
  M.Yes(legal(a, p, n)) & keeps(a, p, n)
