import Base
import ../Inventory.bend as I
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Calm.bend as Calm
import ./Cycle.bend as C
import ./Every.bend as E
import ./Finite.bend as Fin
import ./Game.bend as Game
import ./Law.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate
import ./Repeat.bend as Rep
import ./Service.bend as Service
import ./Timing.bend as T
import ./TimingBlocks.bend as TB

# A second law next to Law.keeps: a print keeps its request whatever the
# arrivals. Law.keeps lets the outside choose any rate it may offer, but each
# rate arrives as evenly as it can. Here the outside chooses the ticks too.
#
# Bring. Blocks.Feed adds its rate to its backlog (State.levels) at the start
# of a tick, before anything moves. Here an inlet brings one item or none in a
# tick: its backlog grows by 1 or by 0, counted in whole items. Everything else
# in the tick is Blocks.step.
#
# Full. Blocks keeps at most five items in a backlog and drops the rest
# (Blocks.capped). An inlet is full in a tick if five items wait after it, when
# the print has taken what it takes and the rest is dropped.
#
# The guarantee. At r items a tick an inlet brings at least floor(r t) in every
# stretch of t ticks in none of which it is full. Nothing is asked of a tick in
# which it is full, and the count starts again after it.
#
# Each inlet has arrivals of its own; no rule ties two of them together.
#
# Proved here:
# - any_keeps, any_runs: a legal print that keeps this law keeps Law.keeps and
#   Law.runs.
# - any_or_fails, fails_not: every design keeps the law, or it has a loop that a
#   permitted choice of rates, luck and arrivals reaches and that makes too
#   little, and never both. any_decided is the same as a decision. It goes
#   through all states and all arrivals up to a bound, so it is of no use to run.

# ---- The statement ----

# What the inlets bring in one tick, in the order of the plant's feeds. An
# inlet past the end brings nothing.
type Haul is Data:
  Haul{brings: +List<Bool>}

def brings_of(h: Haul) -> +List<Bool>:
  match h:
    case Haul{bs}:
      bs

def head_bool(bs: +List<Bool>) -> Bool:
  match bs:
    case Nil{}:
      False{}
    case Con{b, r}:
      b

def tail_bool(bs: +List<Bool>) -> +List<Bool>:
  match bs:
    case Nil{}:
      Nil{}
    case Con{b, r}:
      r

# The feeds with one item or none this tick in place of their rates.
def loaded(fs: +List<B.Feed>, +bs: +List<Bool>) -> +List<B.Feed>:
  match fs:
    case Nil{}:
      Nil{}
    case Con{B.Feed{entry, dir, back, item, rate}, rest}:
      B.Feed{entry, dir, back, item, Rate.Rate{M.ones(head_bool(bs)), 0n}} <> loaded(rest, tail_bool(bs))

def fed(m: B.Plant, h: Haul, s: B.State) -> B.Live:
  match m:
    case B.Plant{parts, feeds}:
      B.Live{B.Plant{parts, loaded(feeds, brings_of(h))}, s}

def after(m: B.Plant, h: Haul, s: B.State) -> B.State:
  B.live_state(B.step(fed(m, h, s)))

# What a print makes of the arrivals w, the first tick first.
def gained(~out: B.Live -> Nat, w: +List<Haul>, +m: B.Plant, +s: B.State) -> Nat:
  match w:
    case Nil{}:
      0n
    case Con{+h, rest}:
      Nat.add(out(fed(m, h, s)), gained(~out, rest, m, after(m, h, s)))

def ticks(w: +List<Haul>) -> Nat:
  List.length(&2, Haul, w)

# One inlet's tick: did an item come, and was the inlet full after it?
type Seen is Data:
  Seen{came: Bool, full: Bool}

def nth_bool(bs: +List<Bool>, i: Nat) -> Bool:
  match bs i:
    case Nil{} _:
      False{}
    case Con{b, r} 0n:
      b
    case Con{b, r} 1n+k:
      nth_bool(r, k)

def nth_nat(xs: +List<Nat>, i: Nat) -> Nat:
  match xs i:
    case Nil{} _:
      0n
    case Con{x, r} 0n:
      x
    case Con{x, r} 1n+k:
      nth_nat(r, k)

def nth_rate(rs: +List<Rate.Rate>, i: Nat) -> Rate.Rate:
  match rs i:
    case Nil{} _:
      Rate.Rate{0n, 0n}
    case Con{r, rest} 0n:
      r
    case Con{r, rest} 1n+k:
      nth_rate(rest, k)

def levels_of(s: B.State) -> +List<Nat>:
  match s:
    case B.State{cells, order, levels, clock, warm, fault}:
      levels

def look(+i: Nat, h: Haul, s: B.State) -> Seen:
  Seen{nth_bool(brings_of(h), i), Nat.is_le(5n, nth_nat(levels_of(s), i))}

# What inlet i sees of the arrivals.
def seen(w: +List<Haul>, +i: Nat, +m: B.Plant, +s: B.State) -> +List<Seen>:
  match w:
    case Nil{}:
      Nil{}
    case Con{+h, rest}:
      look(i, h, after(m, h, s)) <> seen(rest, i, m, after(m, h, s))

def never_full(v: +List<Seen>) -> Bool:
  match v:
    case Nil{}:
      True{}
    case Con{Seen{came, full}, rest}:
      Bool.not(full) && never_full(rest)

def brought(v: +List<Seen>) -> Nat:
  match v:
    case Nil{}:
      0n
    case Con{Seen{came, full}, rest}:
      Nat.add(M.ones(came), brought(rest))

def long(v: +List<Seen>) -> Nat:
  List.length(&2, Seen, v)

def app(a: +List<Seen>, b: +List<Seen>) -> +List<Seen>:
  List.append(&2, Seen, a, b)

# floor(num t / den) <= k says num t <= den k + (den - 1).
def Floor(r: Rate.Rate, t: Nat, k: Nat) -> Type:
  match r:
    case Rate.Rate{n, +p}:
      I.covers(Nat.mul(n, t), Nat.add(Nat.mul(k, 1n+p), p))

# v: any stretch of what was seen.
def Enough(+r: Rate.Rate, +log: +List<Seen>) -> Type:
  @+a:+List<Seen> -> @+v:+List<Seen> -> @+b:+List<Seen> -> {log == app(a, app(v, b)) : +List<Seen>} ->
    M.Yes(never_full(v)) -> Floor(r, long(v), brought(v))

# Every inlet brings what gs guarantees, in items a tick.
def Fair(+gs: +List<Rate.Rate>, +w: +List<Haul>, +m: B.Plant, +s: B.State) -> Type:
  @+i:Nat -> Enough(nth_rate(gs, i), seen(w, i, m, s))

# n copies make at least r a tick, up to one constant for all arrivals.
def sure(~out: B.Live -> Nat, +r: Rate.Rate, +n: Nat, +gs: +List<Rate.Rate>, +m: B.Plant, +s: B.State) -> Type:
  &c:Nat -> @+w:+List<Haul> -> Fair(gs, w, m, s) ->
    I.covers(Nat.mul(Rate.num(r), ticks(w)), Nat.add(Nat.mul(Rate.den(r), Nat.mul(n, gained(~out, w, m, s))), c))

def feed_rates(fs: +List<B.Feed>) -> +List<Rate.Rate>:
  match fs:
    case Nil{}:
      Nil{}
    case Con{B.Feed{entry, dir, back, item, rate}, rest}:
      rate <> feed_rates(rest)

def site_feeds(s: B.Site) -> +List<B.Feed>:
  match s:
    case B.Site{places, feeds, nodes, own}:
      feeds

# What the inlets of e bring a tick, in the order of the feeds.
def asked(e: B.Design) -> +List<Rate.Rate>:
  feed_rates(site_feeds(B.site(e)))

def work(x: B.Live) -> Nat:
  T.work_on(~B.Live, ~B.step, ~L.dial, x)

def sure_from(~out: B.Live -> Nat, +r: Rate.Rate, +n: Nat, +gs: +List<Rate.Rate>, x: B.Live) -> Type:
  match x:
    case B.Live{+m, +s}:
      sure(~out, r, n, gs, m, s)

# The silicon under Nominal timing and the smelters' work under Float.
def holds(+o: L.Order, +q: Rate.Request, +n: Nat, +d: B.Design, +gs: +List<Rate.Rate>, +l: B.Luck) -> Type:
  sure_from(~B.silicon, Rate.per_tick(T.wanted_of(q)), n, gs, L.start(o, B.Job{d, M.Nominal{}, l})) &
    sure_from(~(x => T.work_on(~B.Live, ~B.step, ~L.dial, x)), Rate.per_tick(T.labour(T.wanted_of(q))), n, gs, L.start(o, B.Job{d, M.Float{}, l}))

def eleven() -> Rate.Rate:
  Rate.Rate{11n, 0n}

# The block outside an inlet depends on its rate in one case: a phase conveyor
# with a link gets another phase conveyor above 11 items a second. Then at
# least 11 a second are guaranteed.
def suits(xs: +List<P.Inlet>, ys: +List<P.Inlet>) -> Bool:
  match xs ys:
    case Con{P.Inlet{x, y, from, item, r}, rest} Con{P.Inlet{x2, y2, from2, item2, g}, more}:
      (Bool.not(B.fast(r)) || Rate.is_le(eleven(), g)) && suits(rest, more)
    case _ _:
      True{}

# rs: the rates the print is connected for. gs: what the inlets guarantee. Both
# are rates the outside may offer (Law.offers), each inlet on its own.
def keeps_any(+o: L.Order, +q: Rate.Request, +d: B.Design, +n: Nat) -> Type:
  @rs:+List<Rate.Rate> -> @gs:+List<Rate.Rate> ->
    M.Yes(L.offers(d, rs, M.split(q, Nat.sub(n, 1n)))) -> M.Yes(L.offers(d, gs, M.split(q, Nat.sub(n, 1n)))) ->
    M.Yes(suits(L.inlets(L.supplied(d, rs)), L.inlets(L.supplied(d, gs)))) -> @l:B.Luck ->
      holds(o, q, n, L.supplied(d, rs), asked(L.supplied(d, gs)), l)

# ---- The same guarantee as a running count ----
# What an inlet owes: the most by which it is behind in any stretch that ends
# now, in units of 1/den. It never owes a whole item.

def owed(full: Bool, r: Rate.Rate, came: Bool, g: Nat) -> Nat:
  match full:
    case True{}:
      0n
    case False{}:
      match r:
        case Rate.Rate{n, p}:
          match came:
            case True{}:
              Nat.sub(Nat.add(n, g), 1n+p)
            case False{}:
              Nat.add(n, g)

def part_max(r: Rate.Rate) -> Nat:
  match r:
    case Rate.Rate{n, p}:
      p

def settles(log: +List<Seen>, +r: Rate.Rate, +g: Nat) -> Bool:
  match log:
    case Nil{}:
      True{}
    case Con{Seen{+came, +full}, rest}:
      Nat.is_le(owed(full, r, came, g), part_max(r)) && settles(rest, r, owed(full, r, came, g))

# ---- A running count that never owes an item meets the guarantee ----

def sub_covers(+a: Nat, +b: Nat) -> I.covers(a, Nat.add(b, Nat.sub(a, b))):
  match a b:
    case 0n b:
      Unit{}
    case 1n++x 0n:
      Rep.le_refl(1n+x)
    case 1n+x 1n+y:
      sub_covers(x, y)

def sub_zero(b: Nat) -> {Nat.sub(0n, b) == 0n : Nat}:
  match b:
    case 0n:
      {==}
    case 1n+p:
      {==}

def sub_none(+a: Nat, +b: Nat, e: {Nat.is_le(b, a) == False{} : Bool}) -> {Nat.sub(a, b) == 0n : Nat}:
  match a b:
    case 0n b:
      sub_zero(b)
    case 1n+x 0n:
      Empty.absurd({Nat.sub(1n+x, 0n) == 0n : Nat}, M.clash(Equal.sym(Bool, True{}, False{}, e)))
    case 1n+x 1n+y:
      sub_none(x, y, e)

def open_step(+n: Nat, +p: Nat, came: Bool, +g: Nat, +t: Nat, +k: Nat,
  h: I.covers(Nat.add(owed(False{}, Rate.Rate{n, p}, came, g), Nat.mul(n, t)), Nat.add(Nat.mul(k, 1n+p), p))) ->
    I.covers(Nat.add(g, Nat.mul(n, 1n+t)), Nat.add(Nat.mul(Nat.add(M.ones(came), k), 1n+p), p)):
  match came:
    case True{}:
      +u = Nat.sub(Nat.add(n, g), 1n+p)
      %Equal.sym(Nat, Nat.mul(n, 1n+t), Nat.add(n, Nat.mul(n, t)), A.mul_succ(n, t)) :
        I.covers(Nat.add(g, _), Nat.add(Nat.mul(1n+k, 1n+p), p))
      Calm.lin1([g, n, Nat.mul(n, t), p, u, Nat.mul(k, 1n+p)],
        Calm.P{Calm.P{Calm.V{1n}, Calm.V{0n}}, Calm.P{Calm.V{4n}, Calm.V{2n}}},
        Calm.P{Calm.P{Calm.P{Calm.K{1n}, Calm.V{3n}}, Calm.V{4n}}, Calm.P{Calm.V{5n}, Calm.V{3n}}},
        Calm.P{Calm.V{0n}, Calm.P{Calm.V{1n}, Calm.V{2n}}},
        Calm.P{Calm.P{Calm.P{Calm.K{1n}, Calm.V{3n}}, Calm.V{5n}}, Calm.V{3n}}, {==},
        I.combine(Nat.add(n, g), Nat.add(1n+p, u), Nat.add(u, Nat.mul(n, t)), Nat.add(Nat.mul(k, 1n+p), p),
          sub_covers(Nat.add(n, g), 1n+p), h))
    case False{}:
      %Equal.sym(Nat, Nat.mul(n, 1n+t), Nat.add(n, Nat.mul(n, t)), A.mul_succ(n, t)) :
        I.covers(Nat.add(g, _), Nat.add(Nat.mul(k, 1n+p), p))
      Calm.lin1([g, n, Nat.mul(n, t), Nat.mul(k, 1n+p), p],
        Calm.P{Calm.P{Calm.V{1n}, Calm.V{0n}}, Calm.V{2n}}, Calm.P{Calm.V{3n}, Calm.V{4n}},
        Calm.P{Calm.V{0n}, Calm.P{Calm.V{1n}, Calm.V{2n}}}, Calm.P{Calm.V{3n}, Calm.V{4n}}, {==}, h)

# A stretch that starts now, with g owed.
def settled_head(v: +List<Seen>, +b: +List<Seen>, +n: Nat, +p: Nat, +g: Nat, +low: I.covers(g, p), +o: M.Yes(never_full(v)),
  +e: M.Yes(settles(app(v, b), Rate.Rate{n, p}, g))) ->
    I.covers(Nat.add(g, Nat.mul(n, long(v))), Nat.add(Nat.mul(brought(v), 1n+p), p)):
  match v:
    case Nil{}:
      %Equal.sym(Nat, Nat.mul(n, 0n), 0n, A.mul_zero(n)) : I.covers(Nat.add(g, _), p)
      %Equal.sym(Nat, Nat.add(g, 0n), g, A.add_zero(g)) : I.covers(_, p)
      low
    case Con{Seen{+came, True{}}, +rest}:
      Empty.absurd(I.covers(Nat.add(g, Nat.mul(n, long(Seen{came, True{}} <> rest))), Nat.add(Nat.mul(brought(Seen{came, True{}} <> rest), 1n+p), p)),
        M.clash(o))
    case Con{Seen{+came, False{}}, +rest}:
      +r = {Rate.Rate{n, p} : Rate.Rate}
      +g2 = owed(False{}, r, came, g)
      open_step(n, p, came, g, long(rest), brought(rest),
        settled_head(rest, b, n, p, g2, A.covers_of_le(g2, p, M.left(Nat.is_le(g2, p), settles(app(rest, b), r, g2), e)), o,
          M.right(Nat.is_le(g2, p), settles(app(rest, b), r, g2), e)))

def settled_any(a: +List<Seen>, +v: +List<Seen>, +b: +List<Seen>, +n: Nat, +p: Nat, +g: Nat, +low: I.covers(g, p), +o: M.Yes(never_full(v)),
  +e: M.Yes(settles(app(a, app(v, b)), Rate.Rate{n, p}, g))) -> Floor(Rate.Rate{n, p}, long(v), brought(v)):
  match a:
    case Nil{}:
      Rep.le_trans(Nat.mul(n, long(v)), Nat.add(g, Nat.mul(n, long(v))), Nat.add(Nat.mul(brought(v), 1n+p), p),
        A.covers_of_le(Nat.mul(n, long(v)), Nat.add(g, Nat.mul(n, long(v))), A.le_add_l(g, Nat.mul(n, long(v)))),
        settled_head(v, b, n, p, g, low, o, e))
    case Con{Seen{+came, +full}, +rest}:
      +r = {Rate.Rate{n, p} : Rate.Rate}
      +g2 = owed(full, r, came, g)
      settled_any(rest, v, b, n, p, g2, A.covers_of_le(g2, p, M.left(Nat.is_le(g2, p), settles(app(rest, app(v, b)), r, g2), e)), o,
        M.right(Nat.is_le(g2, p), settles(app(rest, app(v, b)), r, g2), e))

def settled_enough(r: Rate.Rate, +log: +List<Seen>, +e: M.Yes(settles(log, r, 0n))) -> Enough(r, log):
  match r:
    case Rate.Rate{+n, +p}:
      a => v => b => +same => o => settled_any(a, v, b, n, p, 0n, Unit{}, o,
        (%same : M.Yes(settles(_, Rate.Rate{n, p}, 0n)); e))

# ---- And the other way round ----

# Every stretch that starts now brings enough, with g owed.
def Heads(+n: Nat, +p: Nat, +g: Nat, +log: +List<Seen>) -> Type:
  @+v:+List<Seen> -> @+b:+List<Seen> -> {log == app(v, b) : +List<Seen>} -> M.Yes(never_full(v)) ->
    I.covers(Nat.add(g, Nat.mul(n, long(v))), Nat.add(Nat.mul(brought(v), 1n+p), p))

def heads_low(+n: Nat, +g: Nat, +t: Nat, +k: Nat, +p: Nat, h: I.covers(Nat.mul(n, t), Nat.add(Nat.mul(k, 1n+p), p))) ->
    I.covers(Nat.add(0n, Nat.mul(n, t)), Nat.add(Nat.mul(k, 1n+p), p)):
  h

# The count owed after a tick, for the stretches that start before it.
def owes_back(+n: Nat, +p: Nat, came: Bool, +g: Nat, +t: Nat, +k: Nat, c: Bool, +ce: {Nat.is_le(1n+p, Nat.add(n, g)) == c : Bool},
  h: I.covers(Nat.add(g, Nat.mul(n, 1n+t)), Nat.add(Nat.mul(Nat.add(M.ones(came), k), 1n+p), p)),
  later: I.covers(Nat.mul(n, t), Nat.add(Nat.mul(k, 1n+p), p))) ->
    I.covers(Nat.add(owed(False{}, Rate.Rate{n, p}, came, g), Nat.mul(n, t)), Nat.add(Nat.mul(k, 1n+p), p)):
  match came:
    case False{}:
      Calm.lin1([g, n, Nat.mul(n, t), Nat.mul(k, 1n+p), p],
        Calm.P{Calm.V{0n}, Calm.P{Calm.V{1n}, Calm.V{2n}}}, Calm.P{Calm.V{3n}, Calm.V{4n}},
        Calm.P{Calm.P{Calm.V{1n}, Calm.V{0n}}, Calm.V{2n}}, Calm.P{Calm.V{3n}, Calm.V{4n}}, {==},
        (%A.mul_succ(n, t) : I.covers(Nat.add(g, _), Nat.add(Nat.mul(k, 1n+p), p)); h))
    case True{}:
      match c:
        case True{}:
          +u = Nat.sub(Nat.add(n, g), 1n+p)
          +eq = {A.add_sub_of_le(1n+p, Nat.add(n, g), ce) : {Nat.add(1n+p, u) == Nat.add(n, g) : Nat}}
          Calm.lin1([g, n, Nat.mul(n, t), Nat.mul(k, 1n+p), p, u],
            Calm.P{Calm.P{Calm.P{Calm.K{1n}, Calm.V{4n}}, Calm.V{5n}}, Calm.P{Calm.V{0n}, Calm.P{Calm.V{1n}, Calm.V{2n}}}},
            Calm.P{Calm.P{Calm.V{1n}, Calm.V{0n}}, Calm.P{Calm.P{Calm.P{Calm.K{1n}, Calm.V{4n}}, Calm.V{3n}}, Calm.V{4n}}},
            Calm.P{Calm.V{5n}, Calm.V{2n}}, Calm.P{Calm.V{3n}, Calm.V{4n}}, {==},
            I.combine(Nat.add(1n+p, u), Nat.add(n, g), Nat.add(g, Nat.add(n, Nat.mul(n, t))), Nat.add(Nat.mul(1n+k, 1n+p), p),
              A.covers_of_le(Nat.add(1n+p, u), Nat.add(n, g), A.le_of_eq(Nat.add(1n+p, u), Nat.add(n, g), eq)),
              (%A.mul_succ(n, t) : I.covers(Nat.add(g, _), Nat.add(Nat.mul(1n+k, 1n+p), p)); h)))
        case False{}:
          %Equal.sym(Nat, Nat.sub(Nat.add(n, g), 1n+p), 0n, sub_none(Nat.add(n, g), 1n+p, ce)) :
            I.covers(Nat.add(_, Nat.mul(n, t)), Nat.add(Nat.mul(k, 1n+p), p))
          later

# ---- If the count ever owes an item, some stretch brought too little ----
# Said this way round because a proof of Enough can be used only once.

def LateBy(+n: Nat, +p: Nat, +g: Nat, +log: +List<Seen>, +v: +List<Seen>, +b: +List<Seen>) -> Data:
  M.Both({log == app(v, b) : +List<Seen>}, M.Both(M.Yes(never_full(v)),
    M.Yes(Nat.is_le(1n+Nat.add(Nat.mul(brought(v), 1n+p), p), Nat.add(g, Nat.mul(n, long(v)))))))

def Late(+n: Nat, +p: Nat, +g: Nat, +log: +List<Seen>) -> Type:
  &v:+List<Seen> -> &b:+List<Seen> -> LateBy(n, p, g, log, v, b)

def BrokenBy(+n: Nat, +p: Nat, +log: +List<Seen>, +a: +List<Seen>, +v: +List<Seen>, +b: +List<Seen>) -> Data:
  M.Both({log == app(a, app(v, b)) : +List<Seen>}, M.Both(M.Yes(never_full(v)),
    M.Yes(Nat.is_le(1n+Nat.add(Nat.mul(brought(v), 1n+p), p), Nat.mul(n, long(v))))))

def Broken(+n: Nat, +p: Nat, +log: +List<Seen>) -> Type:
  &a:+List<Seen> -> &v:+List<Seen> -> &b:+List<Seen> -> BrokenBy(n, p, log, a, v, b)

def late_broken(+n: Nat, +p: Nat, +log: +List<Seen>, x: Late(n, p, 0n, log)) -> Broken(n, p, log):
  (v, b, all) = x
  (Nil{}, v, b, all)

def seen_cons(+x: Seen, -l: +List<Seen>, -r: +List<Seen>, e: {l == r : +List<Seen>}) -> {x <> l == x <> r : +List<Seen>}:
  Equal.cong(+List<Seen>, +List<Seen>, y => x <> y, l, r, e)

def broken_later(+x: Seen, +n: Nat, +p: Nat, +log: +List<Seen>, y: Broken(n, p, log)) -> Broken(n, p, x <> log):
  (+a, +v, +b, all) = y
  (e, more) = all
  (x <> a, v, b, (seen_cons(x, log, app(a, app(v, b)), e), more))

def sub_big(+n: Nat, +g: Nat, +p: Nat, +u: Nat, +e: {Nat.add(1n+p, u) == Nat.add(n, g) : Nat}, +le: M.Yes(Nat.is_le(1n+p, u))) ->
    I.covers(1n+Nat.add(Nat.mul(1n, 1n+p), p), Nat.add(g, n)):
  Calm.lin1([n, g, p, u],
    Calm.P{Calm.P{Calm.K{1n}, Calm.V{2n}}, Calm.P{Calm.P{Calm.K{1n}, Calm.V{2n}}, Calm.V{3n}}},
    Calm.P{Calm.V{3n}, Calm.P{Calm.V{0n}, Calm.V{1n}}},
    Calm.P{Calm.K{1n}, Calm.P{Calm.T{1n, Calm.P{Calm.K{1n}, Calm.V{2n}}}, Calm.V{2n}}}, Calm.P{Calm.V{1n}, Calm.V{0n}}, {==},
    I.combine(1n+p, u, Nat.add(1n+p, u), Nat.add(n, g), A.covers_of_le(1n+p, u, le),
      A.covers_of_le(Nat.add(1n+p, u), Nat.add(n, g), A.le_of_eq(Nat.add(1n+p, u), Nat.add(n, g), e))))

# A difference that isn't 0 was no cut.
def sub_whole(+a: Nat, +b: Nat, +p: Nat, e: M.Yes(Nat.is_lt(p, Nat.sub(a, b)))) -> {Nat.add(b, Nat.sub(a, b)) == a : Nat}:
  match a b:
    case 0n +b:
      Empty.absurd({Nat.add(b, Nat.sub(0n, b)) == 0n : Nat}, A.not_lt_zero(p, (%sub_zero(b) : M.Yes(Nat.is_lt(p, _)); e)))
    case 1n+x 0n:
      {==}
    case 1n+x 1n+y:
      Equal.cong(Nat, Nat, z => 1n+z, Nat.add(y, Nat.sub(x, y)), x, sub_whole(x, y, p, e))

def late_first(+n: Nat, +p: Nat, came: Bool, +g: Nat, +rest: +List<Seen>, +no: {Nat.is_le(owed(False{}, Rate.Rate{n, p}, came, g), p) == False{} : Bool}) ->
    Late(n, p, g, Seen{came, False{}} <> rest):
  match came:
    case True{}:
      +u = Nat.sub(Nat.add(n, g), 1n+p)
      ([Seen{True{}, False{}}], rest, ({==}, ({==},
        A.le_of_covers(1n+Nat.add(Nat.mul(1n, 1n+p), p), Nat.add(g, Nat.mul(n, 1n)),
          %Equal.sym(Nat, Nat.mul(n, 1n), n, A.mul_one(n)) : I.covers(1n+Nat.add(Nat.mul(1n, 1n+p), p), Nat.add(g, _))
          sub_big(n, g, p, u, sub_whole(Nat.add(n, g), 1n+p, p, {A.lt_of_le_false(u, p, no) : M.Yes(Nat.is_lt(p, u))}), A.succ_le_of_lt(p, u, A.lt_of_le_false(u, p, no)))))))
    case False{}:
      ([Seen{False{}, False{}}], rest, ({==}, ({==},
        A.le_of_covers(1n+Nat.add(Nat.mul(0n, 1n+p), p), Nat.add(g, Nat.mul(n, 1n)),
          %Equal.sym(Nat, Nat.mul(n, 1n), n, A.mul_one(n)) : I.covers(1n+p, Nat.add(g, _))
          %A.add_comm(n, g) : I.covers(1n+p, _)
          A.covers_of_le(1n+p, Nat.add(n, g), A.succ_le_of_lt(p, Nat.add(n, g), A.lt_of_le_false(Nat.add(n, g), p, no)))))))

# One tick further back: what was late after a tick was late before it, unless
# the count was cut at 0, and then the stretch itself brought too little.
def late_before(+n: Nat, +p: Nat, came: Bool, +g: Nat, +t: Nat, +k: Nat, c: Bool, +ce: {Nat.is_le(1n+p, Nat.add(n, g)) == c : Bool},
  +h: M.Yes(Nat.is_le(1n+Nat.add(Nat.mul(k, 1n+p), p), Nat.add(owed(False{}, Rate.Rate{n, p}, came, g), Nat.mul(n, t))))) ->
    M.Yes(Nat.is_le(1n+Nat.add(Nat.mul(Nat.add(M.ones(came), k), 1n+p), p), Nat.add(g, Nat.mul(n, 1n+t)))) |
      M.Yes(Nat.is_le(1n+Nat.add(Nat.mul(k, 1n+p), p), Nat.mul(n, t))):
  match came:
    case False{}:
      Inl{(%Equal.sym(Nat, Nat.mul(n, 1n+t), Nat.add(n, Nat.mul(n, t)), A.mul_succ(n, t)) : M.Yes(Nat.is_le(1n+Nat.add(Nat.mul(k, 1n+p), p), Nat.add(g, _)));
        A.le_of_covers(1n+Nat.add(Nat.mul(k, 1n+p), p), Nat.add(g, Nat.add(n, Nat.mul(n, t))),
          Calm.lin1([g, n, Nat.mul(n, t), Nat.mul(k, 1n+p), p],
            Calm.P{Calm.K{1n}, Calm.P{Calm.V{3n}, Calm.V{4n}}}, Calm.P{Calm.P{Calm.V{1n}, Calm.V{0n}}, Calm.V{2n}},
            Calm.P{Calm.K{1n}, Calm.P{Calm.V{3n}, Calm.V{4n}}}, Calm.P{Calm.V{0n}, Calm.P{Calm.V{1n}, Calm.V{2n}}}, {==},
            A.covers_of_le(1n+Nat.add(Nat.mul(k, 1n+p), p), Nat.add(Nat.add(n, g), Nat.mul(n, t)), h))))}
    case True{}:
      match c:
        case True{}:
          +u = Nat.sub(Nat.add(n, g), 1n+p)
          +eq = {A.add_sub_of_le(1n+p, Nat.add(n, g), ce) : {Nat.add(1n+p, u) == Nat.add(n, g) : Nat}}
          Inl{(%Equal.sym(Nat, Nat.mul(n, 1n+t), Nat.add(n, Nat.mul(n, t)), A.mul_succ(n, t)) : M.Yes(Nat.is_le(1n+Nat.add(Nat.mul(1n+k, 1n+p), p), Nat.add(g, _)));
            A.le_of_covers(1n+Nat.add(Nat.mul(1n+k, 1n+p), p), Nat.add(g, Nat.add(n, Nat.mul(n, t))),
              Calm.lin1([g, n, Nat.mul(n, t), Nat.mul(k, 1n+p), p, u],
                Calm.P{Calm.P{Calm.P{Calm.K{1n}, Calm.V{4n}}, Calm.V{5n}}, Calm.P{Calm.K{1n}, Calm.P{Calm.V{3n}, Calm.V{4n}}}},
                Calm.P{Calm.P{Calm.V{1n}, Calm.V{0n}}, Calm.P{Calm.V{5n}, Calm.V{2n}}},
                Calm.P{Calm.K{1n}, Calm.P{Calm.P{Calm.P{Calm.K{1n}, Calm.V{4n}}, Calm.V{3n}}, Calm.V{4n}}},
                Calm.P{Calm.V{0n}, Calm.P{Calm.V{1n}, Calm.V{2n}}}, {==},
                I.combine(Nat.add(1n+p, u), Nat.add(n, g), 1n+Nat.add(Nat.mul(k, 1n+p), p), Nat.add(u, Nat.mul(n, t)),
                  A.covers_of_le(Nat.add(1n+p, u), Nat.add(n, g), A.le_of_eq(Nat.add(1n+p, u), Nat.add(n, g), eq)),
                  A.covers_of_le(1n+Nat.add(Nat.mul(k, 1n+p), p), Nat.add(u, Nat.mul(n, t)), h)))))}
        case False{}:
          Inr{(%sub_none(Nat.add(n, g), 1n+p, ce) : M.Yes(Nat.is_le(1n+Nat.add(Nat.mul(k, 1n+p), p), Nat.add(_, Nat.mul(n, t)))); h)}

def late_placed(+n: Nat, +p: Nat, +came: Bool, +g: Nat, +rest: +List<Seen>, +v: +List<Seen>, +b: +List<Seen>,
  +e: {rest == app(v, b) : +List<Seen>}, +o: M.Yes(never_full(v)),
  y: M.Yes(Nat.is_le(1n+Nat.add(Nat.mul(Nat.add(M.ones(came), brought(v)), 1n+p), p), Nat.add(g, Nat.mul(n, 1n+long(v))))) |
    M.Yes(Nat.is_le(1n+Nat.add(Nat.mul(brought(v), 1n+p), p), Nat.mul(n, long(v))))) ->
    Late(n, p, g, Seen{came, False{}} <> rest) | Broken(n, p, Seen{came, False{}} <> rest):
  match y:
    case Inl{h}:
      Inl{(Seen{came, False{}} <> v, b, (seen_cons(Seen{came, False{}}, rest, app(v, b), e), (o, h)))}
    case Inr{h}:
      Inr{([Seen{came, False{}}], v, b, (seen_cons(Seen{came, False{}}, rest, app(v, b), e), (o, h)))}

def late_at(+n: Nat, +p: Nat, +came: Bool, +g: Nat, +rest: +List<Seen>, +v: +List<Seen>, +b: +List<Seen>,
  +all: LateBy(n, p, owed(False{}, Rate.Rate{n, p}, came, g), rest, v, b)) ->
    Late(n, p, g, Seen{came, False{}} <> rest) | Broken(n, p, Seen{came, False{}} <> rest):
  (e, more) = all
  (o, h) = more
  late_placed(n, p, came, g, rest, v, b, e, o,
    late_before(n, p, came, g, long(v), brought(v), Nat.is_le(1n+p, Nat.add(n, g)), {==}, h))

def late_back(+n: Nat, +p: Nat, +came: Bool, +g: Nat, +rest: +List<Seen>, x: Late(n, p, owed(False{}, Rate.Rate{n, p}, came, g), rest)) ->
    Late(n, p, g, Seen{came, False{}} <> rest) | Broken(n, p, Seen{came, False{}} <> rest):
  (v, b, all) = x
  late_at(n, p, came, g, rest, v, b, all)

def broken_step(+n: Nat, +p: Nat, +came: Bool, full: Bool, +g: Nat, +rest: +List<Seen>,
  x: Late(n, p, owed(full, Rate.Rate{n, p}, came, g), rest) | Broken(n, p, rest)) ->
    Late(n, p, g, Seen{came, full} <> rest) | Broken(n, p, Seen{came, full} <> rest):
  match full:
    case True{}:
      match x:
        case Inr{y}:
          Inr{broken_later(Seen{came, True{}}, n, p, rest, y)}
        case Inl{y}:
          Inr{broken_later(Seen{came, True{}}, n, p, rest, late_broken(n, p, rest, y))}
    case False{}:
      match x:
        case Inr{y}:
          Inr{broken_later(Seen{came, False{}}, n, p, rest, y)}
        case Inl{y}:
          late_back(n, p, came, g, rest, y)

def unsettled_now(+n: Nat, +p: Nat, +came: Bool, full: Bool, +g: Nat, +rest: +List<Seen>, c: Bool,
  +ce: {Nat.is_le(owed(full, Rate.Rate{n, p}, came, g), p) == c : Bool},
  +no: {c && settles(rest, Rate.Rate{n, p}, owed(full, Rate.Rate{n, p}, came, g)) == False{} : Bool},
  next: {settles(rest, Rate.Rate{n, p}, owed(full, Rate.Rate{n, p}, came, g)) == False{} : Bool} ->
    Late(n, p, owed(full, Rate.Rate{n, p}, came, g), rest) | Broken(n, p, rest)) ->
    Late(n, p, g, Seen{came, full} <> rest) | Broken(n, p, Seen{came, full} <> rest):
  match full:
    case True{}:
      match c:
        case True{}:
          broken_step(n, p, came, True{}, g, rest, next(no))
        case False{}:
          Empty.absurd(Late(n, p, g, Seen{came, True{}} <> rest) | Broken(n, p, Seen{came, True{}} <> rest),
            M.clash(Equal.trans(Bool, False{}, Nat.is_le(0n, p), True{}, Equal.sym(Bool, Nat.is_le(0n, p), False{}, ce), A.zero_le(p))))
    case False{}:
      match c:
        case True{}:
          broken_step(n, p, came, False{}, g, rest, next(no))
        case False{}:
          Inl{late_first(n, p, came, g, rest, ce)}

def unsettled(log: +List<Seen>, +n: Nat, +p: Nat, +g: Nat, +no: {settles(log, Rate.Rate{n, p}, g) == False{} : Bool}) ->
    Late(n, p, g, log) | Broken(n, p, log):
  match log:
    case Nil{}:
      Empty.absurd(Late(n, p, g, Nil{}) | Broken(n, p, Nil{}), M.clash(Equal.sym(Bool, True{}, False{}, no)))
    case Con{Seen{+came, +full}, +rest}:
      unsettled_now(n, p, came, full, g, rest, Nat.is_le(owed(full, Rate.Rate{n, p}, came, g), p), {==}, no,
        e => unsettled(rest, n, p, owed(full, Rate.Rate{n, p}, came, g), e))

def too_far(+a: Nat, +b: Nat, x: I.covers(1n+a, b), y: I.covers(b, a)) -> Empty:
  A.lt_not_le(a, 1n+a, A.lt_succ(a), A.le_of_covers(1n+a, a, Rep.le_trans(1n+a, b, a, x, y)))

def broken_at(+n: Nat, +p: Nat, +log: +List<Seen>, +a: +List<Seen>, +v: +List<Seen>, +b: +List<Seen>, +all: BrokenBy(n, p, log, a, v, b),
  h: Enough(Rate.Rate{n, p}, log)) -> Empty:
  (e, more) = all
  (o, bad) = more
  too_far(Nat.add(Nat.mul(brought(v), 1n+p), p), Nat.mul(n, long(v)),
    A.covers_of_le(1n+Nat.add(Nat.mul(brought(v), 1n+p), p), Nat.mul(n, long(v)), bad), h(a, v, b, e, o))

def broken_never(+n: Nat, +p: Nat, +log: +List<Seen>, x: Broken(n, p, log), h: Enough(Rate.Rate{n, p}, log)) -> Empty:
  (a, v, b, all) = x
  broken_at(n, p, log, a, v, b, all, h)

def broken_not(+n: Nat, +p: Nat, +log: +List<Seen>, x: Late(n, p, 0n, log) | Broken(n, p, log), h: Enough(Rate.Rate{n, p}, log)) -> Empty:
  match x:
    case Inl{y}:
      broken_never(n, p, log, late_broken(n, p, log, y), h)
    case Inr{y}:
      broken_never(n, p, log, y, h)

def enough_settled(r: Rate.Rate, +log: +List<Seen>, c: Bool, +ce: {settles(log, r, 0n) == c : Bool}, h: Enough(r, log)) -> M.Yes(c):
  match r:
    case Rate.Rate{+n, +p}:
      match c:
        case True{}:
          {==}
        case False{}:
          Empty.absurd(M.Yes(False{}), broken_not(n, p, log, unsettled(log, n, p, 0n, ce), h))

# ---- A constant rate is one such pattern ----
# A backlog of w den + part units, den being the rate's, holds w whole items
# and a part. An item comes whenever the part would fill up.

type Mark is Data:
  Mark{whole: Nat, part: Nat}

def rate_of(f: B.Feed) -> Rate.Rate:
  match f:
    case B.Feed{entry, dir, back, item, rate}:
      rate

def height(r: Rate.Rate, k: Mark) -> Nat:
  match r k:
    case Rate.Rate{n, +p} Mark{w, g}:
      Nat.add(Nat.mul(w, 1n+p), g)

def carry(r: Rate.Rate, k: Mark) -> Bool:
  match r k:
    case Rate.Rate{n, p} Mark{w, g}:
      Nat.is_le(1n+p, Nat.add(n, g))

def whole_of(k: Mark) -> Nat:
  match k:
    case Mark{w, g}:
      w

def part_of(k: Mark) -> Nat:
  match k:
    case Mark{w, g}:
      g

# The backlogs of the feeds at their rates, and with whole items alone.
def up(fs: +List<B.Feed>, ks: +List<Mark>) -> +List<Nat>:
  match fs ks:
    case Con{f, rest} Con{k, more}:
      height(rate_of(f), k) <> up(rest, more)
    case _ _:
      Nil{}

def low(ks: +List<Mark>) -> +List<Nat>:
  match ks:
    case Nil{}:
      Nil{}
    case Con{k, more}:
      whole_of(k) <> low(more)

def carries(fs: +List<B.Feed>, ks: +List<Mark>) -> +List<Bool>:
  match fs ks:
    case Con{f, rest} Con{k, more}:
      carry(rate_of(f), k) <> carries(rest, more)
    case _ _:
      Nil{}

# At most one item a tick, and a part less than an item.
def Sized(r: Rate.Rate, g: Nat) -> Data:
  match r:
    case Rate.Rate{n, +p}:
      M.Both(I.covers(n, 1n+p), I.covers(g, p))

def Marked(fs: +List<B.Feed>, ks: +List<Mark>) -> Data:
  match fs ks:
    case Nil{} Nil{}:
      Unit
    case Con{f, rest} Con{k, more}:
      M.Both(Sized(rate_of(f), part_of(k)), Marked(rest, more))
    case _ _:
      Empty

def is_five(w: Nat) -> Bool:
  Nat.is_le(5n, w)

def turned(+r: Rate.Rate, +k: Mark, w: Nat) -> Nat:
  owed(is_five(w), r, carry(r, k), part_of(k))

# js: the marks a tick after ks.
def Turned(fs: +List<B.Feed>, ks: +List<Mark>, js: +List<Mark>) -> Data:
  match fs ks js:
    case Nil{} Nil{} Nil{}:
      Unit
    case Con{f, rest} Con{k, more} Con{+j, others}:
      M.Both({part_of(j) == turned(rate_of(f), k, whole_of(j)) : Nat}, Turned(rest, more, others))
    case _ _ _:
      Empty

# ---- One feed ----

def lifted(+p: Nat, +g: Nat, q: B.Fill) -> B.Fill:
  match q:
    case B.Fill{w, c, v}:
      B.Fill{Nat.add(Nat.mul(w, 1n+p), g), c, v}

def level_in(q: B.Fill) -> Nat:
  match q:
    case B.Fill{w, c, v}:
      w

def not_ripe(p: Nat, g: Nat, x: I.covers(g, p)) -> {Nat.is_le(1n+p, g) == False{} : Bool}:
  match p g:
    case 0n 0n:
      {==}
    case 0n 1n+y:
      Empty.absurd({Nat.is_le(1n, 1n+y) == False{} : Bool}, x)
    case 1n+z 0n:
      {==}
    case 1n+z 1n+y:
      not_ripe(z, y, x)

def zero_off(a: Nat) -> {Nat.sub(a, 0n) == a : Nat}:
  match a:
    case 0n:
      {==}
    case 1n+x:
      {==}

def off_front(a: Nat, +b: Nat) -> {Nat.sub(Nat.add(a, b), a) == b : Nat}:
  match a:
    case 0n:
      zero_off(b)
    case 1n+x:
      off_front(x, b)

# An item less.
def item_off(+w: Nat, +p: Nat, +g: Nat) -> {Nat.sub(Nat.add(Nat.mul(1n+w, 1n+p), g), 1n+p) == Nat.add(Nat.mul(Nat.sub(1n+w, 1n), 1n+p), g) : Nat}:
  %Equal.sym(Nat, Nat.sub(w, 0n), w, zero_off(w)) : {Nat.sub(Nat.add(Nat.mul(1n+w, 1n+p), g), 1n+p) == Nat.add(Nat.mul(_, 1n+p), g) : Nat}
  %Equal.sym(Nat, Nat.add(Nat.add(1n+p, Nat.mul(w, 1n+p)), g), Nat.add(1n+p, Nat.add(Nat.mul(w, 1n+p), g)), A.add_assoc(1n+p, Nat.mul(w, 1n+p), g)) :
    {Nat.sub(_, 1n+p) == Nat.add(Nat.mul(w, 1n+p), g) : Nat}
  off_front(1n+p, Nat.add(Nat.mul(w, 1n+p), g))

def fed_same(took: Maybe<&2, B.Work>, +w: Nat, +p: Nat, +g: Nat, +c: Nat, +v: B.Work) ->
    {B.fed(took, Nat.add(Nat.mul(1n+w, 1n+p), g), 1n+p, c, v) == lifted(p, g, B.fed(took, 1n+w, 1n, c, v)) : B.Fill}:
  match took:
    case Some{+u}:
      Equal.cong(Nat, B.Fill, z => B.Fill{z, 1n+c, u}, Nat.sub(Nat.add(Nat.mul(1n+w, 1n+p), g), 1n+p), Nat.add(Nat.mul(Nat.sub(1n+w, 1n), 1n+p), g),
        item_off(w, p, g))
    case None{}:
      {==}

def ripe_yes(+w: Nat, +p: Nat, +g: Nat) -> {Nat.is_le(1n+p, Nat.add(Nat.mul(1n+w, 1n+p), g)) == True{} : Bool}:
  A.le_of_covers(1n+p, Nat.add(Nat.mul(1n+w, 1n+p), g),
    Calm.lin([p, Nat.mul(w, 1n+p), g], Calm.P{Calm.K{1n}, Calm.V{0n}}, Calm.P{Calm.P{Calm.P{Calm.K{1n}, Calm.V{0n}}, Calm.V{1n}}, Calm.V{2n}}, {==}))

# A round of Blocks.fill.
def round_same(w: Nat, +p: Nat, +g: Nat, +lo: I.covers(g, p), +parts: +List<B.Part>, +t: B.Tick, +entry: Maybe<&2, Nat>, +dir: Game.Rot, +from: B.From,
  +item: M.Item, +c: Nat, +v: B.Work) ->
    {B.fed(B.ripe_give(Nat.is_le(1n+p, Nat.add(Nat.mul(w, 1n+p), g)), parts, t, entry, dir, from, item, v), Nat.add(Nat.mul(w, 1n+p), g), 1n+p, c, v) ==
      lifted(p, g, B.fed(B.ripe_give(Nat.is_le(1n, w), parts, t, entry, dir, from, item, v), w, 1n, c, v)) : B.Fill}:
  match w:
    case 0n:
      %Equal.sym(Bool, Nat.is_le(1n+p, g), False{}, not_ripe(p, g, lo)) :
        {B.fed(B.ripe_give(_, parts, t, entry, dir, from, item, v), g, 1n+p, c, v) == B.Fill{g, c, v} : B.Fill}
      {==}
    case 1n++x:
      %Equal.sym(Bool, Nat.is_le(1n+p, Nat.add(Nat.mul(1n+x, 1n+p), g)), True{}, ripe_yes(x, p, g)) :
        {B.fed(B.ripe_give(_, parts, t, entry, dir, from, item, v), Nat.add(Nat.mul(1n+x, 1n+p), g), 1n+p, c, v) ==
          lifted(p, g, B.fed(B.ripe_give(Nat.is_le(0n, x), parts, t, entry, dir, from, item, v), 1n+x, 1n, c, v)) : B.Fill}
      %Equal.sym(Bool, Nat.is_le(0n, x), True{}, A.zero_le(x)) :
        {B.fed(B.give(parts, t, entry, dir, from, item, v), Nat.add(Nat.mul(1n+x, 1n+p), g), 1n+p, c, v) ==
          lifted(p, g, B.fed(B.ripe_give(_, parts, t, entry, dir, from, item, v), 1n+x, 1n, c, v)) : B.Fill}
      fed_same(B.give(parts, t, entry, dir, from, item, v), x, p, g, c, v)

def rounds_same(k: Nat, q: B.Fill, +p: Nat, +g: Nat, +lo: I.covers(g, p), +parts: +List<B.Part>, +t: B.Tick, +entry: Maybe<&2, Nat>, +dir: Game.Rot,
  +back: Nat, +item: M.Item) ->
    {B.fill.go(k, parts, t, entry, dir, back, 1n+p, item, lifted(p, g, q)) == lifted(p, g, B.fill.go(k, parts, t, entry, dir, back, 1n, item, q)) : B.Fill}:
  match k:
    case 0n:
      {==}
    case 1n++j:
      match q:
        case B.Fill{+w, +c, +v}:
          +next = {B.fed(B.ripe_give(Nat.is_le(1n, w), parts, t, entry, dir, B.supply(back), item, v), w, 1n, c, v) : B.Fill}
          %Equal.sym(B.Fill,
            B.fed(B.ripe_give(Nat.is_le(1n+p, Nat.add(Nat.mul(w, 1n+p), g)), parts, t, entry, dir, B.supply(back), item, v), Nat.add(Nat.mul(w, 1n+p), g), 1n+p, c, v),
            lifted(p, g, next), round_same(w, p, g, lo, parts, t, entry, dir, B.supply(back), item, c, v)) :
            {B.fill.go(j, parts, t, entry, dir, back, 1n+p, item, _) == lifted(p, g, B.fill.go(j, parts, t, entry, dir, back, 1n, item, next)) : B.Fill}
          rounds_same(j, next, p, g, lo, parts, t, entry, dir, back, item)

# What the cap leaves of the part.
def left_part(full: Bool, g: Nat) -> Nat:
  match full:
    case True{}:
      0n
    case False{}:
      g

def min_of_le(a: Nat, b: Nat, e: I.covers(a, b)) -> {Nat.min(a, b) == a : Nat}:
  match a b:
    case 0n _:
      {==}
    case 1n+x 0n:
      Empty.absurd({Nat.min(1n+x, 0n) == 1n+x : Nat}, e)
    case 1n+x 1n+y:
      Equal.cong(Nat, Nat, z => 1n+z, Nat.min(x, y), x, min_of_le(x, y, e))

def min_of_ge(a: Nat, b: Nat, e: I.covers(b, a)) -> {Nat.min(a, b) == b : Nat}:
  match a b:
    case 0n 0n:
      {==}
    case 0n 1n+y:
      Empty.absurd({Nat.min(0n, 1n+y) == 1n+y : Nat}, e)
    case 1n+x 0n:
      {==}
    case 1n+x 1n+y:
      Equal.cong(Nat, Nat, z => 1n+z, Nat.min(x, y), y, min_of_ge(x, y, e))

def cap_small(+w: Nat, +p: Nat, +g: Nat, +lo: I.covers(g, p), ok: M.Yes(Calm.leq(Calm.cf(Calm.P{Calm.P{Calm.T{w, Calm.P{Calm.K{1n}, Calm.V{0n}}}, Calm.V{1n}}, Calm.V{0n}}),
  Calm.cf(Calm.P{Calm.T{5n, Calm.P{Calm.K{1n}, Calm.V{0n}}}, Calm.V{1n}})))) ->
    {Nat.min(Nat.add(Nat.mul(w, 1n+p), g), Nat.mul(5n, 1n+p)) == Nat.add(Nat.mul(w, 1n+p), g) : Nat}:
  min_of_le(Nat.add(Nat.mul(w, 1n+p), g), Nat.mul(5n, 1n+p),
    Calm.lin1([p, g], Calm.V{1n}, Calm.V{0n}, Calm.P{Calm.T{w, Calm.P{Calm.K{1n}, Calm.V{0n}}}, Calm.V{1n}}, Calm.T{5n, Calm.P{Calm.K{1n}, Calm.V{0n}}}, ok, lo))

def cap_same(w: Nat, +p: Nat, +g: Nat, +lo: I.covers(g, p)) ->
    {Nat.min(Nat.add(Nat.mul(w, 1n+p), g), Nat.mul(5n, 1n+p)) == Nat.add(Nat.mul(Nat.min(w, 5n), 1n+p), left_part(is_five(Nat.min(w, 5n)), g)) : Nat}:
  match w:
    case 0n:
      cap_small(0n, p, g, lo, {==})
    case 1n:
      cap_small(1n, p, g, lo, {==})
    case 2n:
      cap_small(2n, p, g, lo, {==})
    case 3n:
      cap_small(3n, p, g, lo, {==})
    case 4n:
      cap_small(4n, p, g, lo, {==})
    case 5n++x:
      %Equal.sym(Nat, Nat.min(x, 0n), 0n, min_of_ge(x, 0n, Unit{})) :
        {Nat.min(Nat.add(Nat.mul(5n+x, 1n+p), g), Nat.mul(5n, 1n+p)) == Nat.add(Nat.mul(5n+_, 1n+p), left_part(is_five(5n+_), g)) : Nat}
      %Equal.sym(Nat, Nat.add(Nat.mul(5n, 1n+p), 0n), Nat.mul(5n, 1n+p), A.add_zero(Nat.mul(5n, 1n+p))) :
        {Nat.min(Nat.add(Nat.mul(5n+x, 1n+p), g), Nat.mul(5n, 1n+p)) == _ : Nat}
      min_of_ge(Nat.add(Nat.mul(5n+x, 1n+p), g), Nat.mul(5n, 1n+p),
        (%Equal.sym(Nat, Nat.mul(Nat.add(5n, x), 1n+p), Nat.add(Nat.mul(5n, 1n+p), Nat.mul(x, 1n+p)), A.add_mul(5n, x, 1n+p)) :
            I.covers(Nat.mul(5n, 1n+p), Nat.add(_, g))
          Calm.lin([p, Nat.mul(x, 1n+p), g], Calm.T{5n, Calm.P{Calm.K{1n}, Calm.V{0n}}},
            Calm.P{Calm.P{Calm.T{5n, Calm.P{Calm.K{1n}, Calm.V{0n}}}, Calm.V{1n}}, Calm.V{2n}}, {==})))

def capped_same(q: B.Fill, +p: Nat, +g: Nat, +lo: I.covers(g, p)) ->
    {B.capped(1n+p, lifted(p, g, q)) == lifted(p, left_part(is_five(level_in(B.capped(1n, q))), g), B.capped(1n, q)) : B.Fill}:
  match q:
    case B.Fill{+w, +c, +v}:
      Equal.cong(Nat, B.Fill, z => B.Fill{z, c, v}, Nat.min(Nat.add(Nat.mul(w, 1n+p), g), Nat.mul(5n, 1n+p)),
        Nat.add(Nat.mul(Nat.min(w, 5n), 1n+p), left_part(is_five(Nat.min(w, 5n)), g)), cap_same(w, p, g, lo))

# The rate is added: an item more, or a larger part.
def add_same(+n: Nat, +p: Nat, +w: Nat, +g: Nat, c: Bool, +ce: {Nat.is_le(1n+p, Nat.add(n, g)) == c : Bool}) ->
    {Nat.add(n, Nat.add(Nat.mul(w, 1n+p), g)) == Nat.add(Nat.mul(Nat.add(M.ones(c), w), 1n+p), owed(False{}, Rate.Rate{n, p}, c, g)) : Nat}:
  match c:
    case False{}:
      A.add_left_comm(n, Nat.mul(w, 1n+p), g)
    case True{}:
      +u = Nat.sub(Nat.add(n, g), 1n+p)
      +m = Nat.mul(w, 1n+p)
      Equal.trans(Nat, Nat.add(n, Nat.add(m, g)), Nat.add(m, Nat.add(n, g)), Nat.add(Nat.add(1n+p, m), u), A.add_left_comm(n, m, g),
        (%A.add_sub_of_le(1n+p, Nat.add(n, g), ce) : {Nat.add(m, _) == Nat.add(Nat.add(1n+p, m), u) : Nat}
         %Equal.sym(Nat, Nat.add(Nat.add(1n+p, m), u), Nat.add(1n+p, Nat.add(m, u)), A.add_assoc(1n+p, m, u)) : {Nat.add(m, Nat.add(1n+p, u)) == _ : Nat}
         A.add_left_comm(m, 1n+p, u)))

def part_low(+n: Nat, +p: Nat, +g: Nat, c: Bool, +ce: {Nat.is_le(1n+p, Nat.add(n, g)) == c : Bool}, +hi: I.covers(n, 1n+p), +lo: I.covers(g, p)) ->
    I.covers(owed(False{}, Rate.Rate{n, p}, c, g), p):
  match c:
    case False{}:
      A.covers_of_le(1n+Nat.add(n, g), 1n+p, A.succ_le_of_lt(Nat.add(n, g), 1n+p, A.lt_of_le_false(1n+p, Nat.add(n, g), ce)))
    case True{}:
      +u = Nat.sub(Nat.add(n, g), 1n+p)
      Calm.lin1([n, g, p, u],
        Calm.P{Calm.P{Calm.P{Calm.K{1n}, Calm.V{2n}}, Calm.V{3n}}, Calm.P{Calm.V{0n}, Calm.V{1n}}},
        Calm.P{Calm.P{Calm.V{0n}, Calm.V{1n}}, Calm.P{Calm.P{Calm.K{1n}, Calm.V{2n}}, Calm.V{2n}}}, Calm.V{3n}, Calm.V{2n}, {==},
        I.combine(Nat.add(1n+p, u), Nat.add(n, g), Nat.add(n, g), Nat.add(1n+p, p),
          A.covers_of_le(Nat.add(1n+p, u), Nat.add(n, g), A.le_of_eq(Nat.add(1n+p, u), Nat.add(n, g), A.add_sub_of_le(1n+p, Nat.add(n, g), ce))),
          I.combine(n, 1n+p, g, p, hi, lo)))

def left_owed(full: Bool, +r: Rate.Rate, +came: Bool, +g: Nat) -> {left_part(full, owed(False{}, r, came, g)) == owed(full, r, came, g) : Nat}:
  match full:
    case True{}:
      {==}
    case False{}:
      {==}

# The feed with one item or none in place of its rate.
def loaded_one(f: B.Feed, came: Bool) -> B.Feed:
  match f:
    case B.Feed{entry, dir, back, item, rate}:
      B.Feed{entry, dir, back, item, Rate.Rate{M.ones(came), 0n}}

def fill_same(+n: Nat, +p: Nat, +w: Nat, +g: Nat, +hi: I.covers(n, 1n+p), +lo: I.covers(g, p), +entry: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +item: M.Item,
  +parts: +List<B.Part>, +t: B.Tick, +v: B.Work) ->
    {B.fill(B.Feed{entry, dir, back, item, Rate.Rate{n, p}}, parts, t, Nat.add(Nat.mul(w, 1n+p), g), v) ==
      lifted(p, turned(Rate.Rate{n, p}, Mark{w, g}, level_in(B.fill(B.Feed{entry, dir, back, item, Rate.Rate{M.ones(Nat.is_le(1n+p, Nat.add(n, g))), 0n}}, parts, t, w, v))),
        B.fill(B.Feed{entry, dir, back, item, Rate.Rate{M.ones(Nat.is_le(1n+p, Nat.add(n, g))), 0n}}, parts, t, w, v)) : B.Fill}:
  +r = {Rate.Rate{n, p} : Rate.Rate}
  +c = {Nat.is_le(1n+p, Nat.add(n, g)) : Bool}
  +h = owed(False{}, r, c, g)
  +q0 = {B.Fill{Nat.add(M.ones(c), w), 0n, v} : B.Fill}
  +q = {B.fill.go(6n, parts, t, entry, dir, back, 1n, item, q0) : B.Fill}
  +z = B.capped(1n, q)
  +lh = {part_low(n, p, g, c, {==}, hi, lo) : I.covers(h, p)}
  %Equal.sym(Nat, Nat.add(n, Nat.add(Nat.mul(w, 1n+p), g)), Nat.add(Nat.mul(Nat.add(M.ones(c), w), 1n+p), h), add_same(n, p, w, g, c, {==})) :
    {B.capped(1n+p, B.fill.go(6n, parts, t, entry, dir, back, 1n+p, item, B.Fill{_, 0n, v})) == lifted(p, owed(is_five(level_in(z)), r, c, g), z) : B.Fill}
  %Equal.sym(B.Fill, B.fill.go(6n, parts, t, entry, dir, back, 1n+p, item, lifted(p, h, q0)), lifted(p, h, q), rounds_same(6n, q0, p, h, lh, parts, t, entry, dir, back, item)) :
    {B.capped(1n+p, _) == lifted(p, owed(is_five(level_in(z)), r, c, g), z) : B.Fill}
  %left_owed(is_five(level_in(z)), r, c, g) : {B.capped(1n+p, lifted(p, h, q)) == lifted(p, _, z) : B.Fill}
  capped_same(q, p, h, lh)

# ---- All feeds ----

def relevel(p: B.Pour, us: +List<Nat>) -> B.Pour:
  match p:
    case B.Pour{levels, coal, sand, v}:
      B.Pour{us, coal, sand, v}

def levels_in(p: B.Pour) -> +List<Nat>:
  match p:
    case B.Pour{levels, coal, sand, v}:
      levels

def nats(a: +List<Nat>, b: +List<Nat>) -> +List<Nat>:
  List.append(&2, Nat, a, b)

def snoc_app(a: +List<Nat>, +x: Nat, +b: +List<Nat>) -> {nats(nats(a, [x]), b) == nats(a, x <> b) : +List<Nat>}:
  match a:
    case Nil{}:
      {==}
    case Con{+y, +r}:
      Equal.cong(+List<Nat>, +List<Nat>, z => y <> z, nats(nats(r, [x]), b), nats(r, x <> b), snoc_app(r, x, b))

def absorb_same(q: B.Fill, acc: B.Pour, item: M.Item, +p: Nat, +g: Nat, +us: +List<Nat>) ->
    {B.absorb(lifted(p, g, q), relevel(acc, us), item) == relevel(B.absorb(q, acc, item), nats(us, [Nat.add(Nat.mul(level_in(q), 1n+p), g)])) : B.Pour}:
  match q acc item:
    case B.Fill{w, c, v} B.Pour{levels, coal, sand, old} M.Coal{}:
      {==}
    case B.Fill{w, c, v} B.Pour{levels, coal, sand, old} M.Sand{}:
      {==}
    case B.Fill{w, c, v} B.Pour{levels, coal, sand, old} M.Silicon{}:
      {==}

def absorb_levels(q: B.Fill, acc: B.Pour, item: M.Item) -> {levels_in(B.absorb(q, acc, item)) == nats(levels_in(acc), [level_in(q)]) : +List<Nat>}:
  match q acc item:
    case B.Fill{w, c, v} B.Pour{levels, coal, sand, old} M.Coal{}:
      {==}
    case B.Fill{w, c, v} B.Pour{levels, coal, sand, old} M.Sand{}:
      {==}
    case B.Fill{w, c, v} B.Pour{levels, coal, sand, old} M.Silicon{}:
      {==}

def relevel_work(acc: B.Pour, us: +List<Nat>) -> {B.work_of(relevel(acc, us)) == B.work_of(acc) : B.Work}:
  match acc:
    case B.Pour{levels, coal, sand, v}:
      {==}

def turned_low(+n: Nat, +p: Nat, +g: Nat, +w: Nat, full: Bool, +hi: I.covers(n, 1n+p), +lo: I.covers(g, p)) ->
    I.covers(owed(full, Rate.Rate{n, p}, Nat.is_le(1n+p, Nat.add(n, g)), g), p):
  match full:
    case True{}:
      Unit{}
    case False{}:
      part_low(n, p, g, Nat.is_le(1n+p, Nat.add(n, g)), {==}, hi, lo)

# What pouring at the rates comes to, by the marks after it.
def PouredBy(+fs: +List<B.Feed>, +ks: +List<Mark>, +parts: +List<B.Part>, +t: B.Tick, +us: +List<Nat>, +acc: B.Pour, +js: +List<Mark>) -> Data:
  M.Both(Marked(fs, js), M.Both(Turned(fs, ks, js), M.Both(
    {B.pour(fs, parts, t, up(fs, ks), relevel(acc, us)) == relevel(B.pour(loaded(fs, carries(fs, ks)), parts, t, low(ks), acc), nats(us, up(fs, js))) : B.Pour},
    {levels_in(B.pour(loaded(fs, carries(fs, ks)), parts, t, low(ks), acc)) == nats(levels_in(acc), low(js)) : +List<Nat>})))

def Poured(+fs: +List<B.Feed>, +ks: +List<Mark>, +parts: +List<B.Part>, +t: B.Tick, +us: +List<Nat>, +acc: B.Pour) -> Type:
  &js:+List<Mark> -> PouredBy(fs, ks, parts, t, us, acc, js)

def first_same(+n: Nat, +p: Nat, +w: Nat, +g: Nat, +hi: I.covers(n, 1n+p), +lo: I.covers(g, p), +entry: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +item: M.Item,
  +parts: +List<B.Part>, +t: B.Tick, +v: B.Work, +z: B.Fill,
  +ze: {B.fill(B.Feed{entry, dir, back, item, Rate.Rate{M.ones(Nat.is_le(1n+p, Nat.add(n, g))), 0n}}, parts, t, w, v) == z : B.Fill}) ->
    {B.fill(B.Feed{entry, dir, back, item, Rate.Rate{n, p}}, parts, t, Nat.add(Nat.mul(w, 1n+p), g), v) ==
      lifted(p, turned(Rate.Rate{n, p}, Mark{w, g}, level_in(z)), z) : B.Fill}:
  %ze : {B.fill(B.Feed{entry, dir, back, item, Rate.Rate{n, p}}, parts, t, Nat.add(Nat.mul(w, 1n+p), g), v) ==
    lifted(p, turned(Rate.Rate{n, p}, Mark{w, g}, level_in(_)), _) : B.Fill}
  fill_same(n, p, w, g, hi, lo, entry, dir, back, item, parts, t, v)

def poured_con(+entry: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +item: M.Item, +n: Nat, +p: Nat, +w: Nat, +g: Nat, +rest: +List<B.Feed>, +more: +List<Mark>,
  +hi: I.covers(n, 1n+p), +lo: I.covers(g, p), +parts: +List<B.Part>, +t: B.Tick, +us: +List<Nat>, +acc: B.Pour, +z: B.Fill,
  +ze: {B.fill(B.Feed{entry, dir, back, item, Rate.Rate{M.ones(Nat.is_le(1n+p, Nat.add(n, g))), 0n}}, parts, t, w, B.work_of(acc)) == z : B.Fill},
  +js: +List<Mark>,
  +h: PouredBy(rest, more, parts, t, nats(us, [Nat.add(Nat.mul(level_in(z), 1n+p), turned(Rate.Rate{n, p}, Mark{w, g}, level_in(z)))]), B.absorb(z, acc, item), js)) ->
    PouredBy(B.Feed{entry, dir, back, item, Rate.Rate{n, p}} <> rest, Mark{w, g} <> more, parts, t, us, acc,
      Mark{level_in(z), turned(Rate.Rate{n, p}, Mark{w, g}, level_in(z))} <> js):
  (a, h1) = h
  (b, h2) = h1
  (c, d) = h2
  +r = {Rate.Rate{n, p} : Rate.Rate}
  +g2 = turned(r, Mark{w, g}, level_in(z))
  +x = {Nat.add(Nat.mul(level_in(z), 1n+p), g2) : Nat}
  +f = {B.Feed{entry, dir, back, item, r} : B.Feed}
  +came = {Nat.is_le(1n+p, Nat.add(n, g)) : Bool}
  +f1 = {B.Feed{entry, dir, back, item, Rate.Rate{M.ones(came), 0n}} : B.Feed}
  +small = {B.pour(loaded(rest, carries(rest, more)), parts, t, low(more), B.absorb(z, acc, item)) : B.Pour}
  +old = {Nat.add(Nat.mul(w, 1n+p), g) : Nat}
  (((hi, turned_low(n, p, g, level_in(z), is_five(level_in(z)), hi, lo)), a), (({==}, b),
    ((%Equal.sym(B.Fill, B.fill(f1, parts, t, w, B.work_of(acc)), z, ze) : {B.pour(rest, parts, t, up(rest, more), B.absorb(B.fill(f, parts, t, old, B.work_of(relevel(acc, us))), relevel(acc, us), item)) ==
          relevel(B.pour(loaded(rest, carries(rest, more)), parts, t, low(more), B.absorb(_, acc, item)), nats(us, x <> up(rest, js))) : B.Pour};
      %Equal.sym(B.Work, B.work_of(relevel(acc, us)), B.work_of(acc), relevel_work(acc, us)) :
        {B.pour(rest, parts, t, up(rest, more), B.absorb(B.fill(f, parts, t, old, _), relevel(acc, us), item)) ==
          relevel(small, nats(us, x <> up(rest, js))) : B.Pour};
      %Equal.sym(B.Fill, B.fill(f, parts, t, old, B.work_of(acc)), lifted(p, g2, z), first_same(n, p, w, g, hi, lo, entry, dir, back, item, parts, t, B.work_of(acc), z, ze)) :
        {B.pour(rest, parts, t, up(rest, more), B.absorb(_, relevel(acc, us), item)) == relevel(small, nats(us, x <> up(rest, js))) : B.Pour};
      %Equal.sym(B.Pour, B.absorb(lifted(p, g2, z), relevel(acc, us), item), relevel(B.absorb(z, acc, item), nats(us, [x])), absorb_same(z, acc, item, p, g2, us)) :
        {B.pour(rest, parts, t, up(rest, more), _) == relevel(small, nats(us, x <> up(rest, js))) : B.Pour};
      %snoc_app(us, x, up(rest, js)) :
        {B.pour(rest, parts, t, up(rest, more), relevel(B.absorb(z, acc, item), nats(us, [x]))) == relevel(small, _) : B.Pour};
      c),
     (%Equal.sym(B.Fill, B.fill(f1, parts, t, w, B.work_of(acc)), z, ze) :
        {levels_in(B.pour(loaded(rest, carries(rest, more)), parts, t, low(more), B.absorb(_, acc, item))) == nats(levels_in(acc), level_in(z) <> low(js)) : +List<Nat>};
      %snoc_app(levels_in(acc), level_in(z), low(js)) : {levels_in(small) == _ : +List<Nat>};
      %absorb_levels(z, acc, item) : {levels_in(small) == nats(_, low(js)) : +List<Nat>};
      d))))

def poured_next(+entry: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +item: M.Item, +n: Nat, +p: Nat, +w: Nat, +g: Nat, +rest: +List<B.Feed>, +more: +List<Mark>,
  +hi: I.covers(n, 1n+p), +lo: I.covers(g, p), +parts: +List<B.Part>, +t: B.Tick, +us: +List<Nat>, +acc: B.Pour, +z: B.Fill,
  +ze: {B.fill(B.Feed{entry, dir, back, item, Rate.Rate{M.ones(Nat.is_le(1n+p, Nat.add(n, g))), 0n}}, parts, t, w, B.work_of(acc)) == z : B.Fill},
  h: Poured(rest, more, parts, t, nats(us, [Nat.add(Nat.mul(level_in(z), 1n+p), turned(Rate.Rate{n, p}, Mark{w, g}, level_in(z)))]), B.absorb(z, acc, item))) ->
    Poured(B.Feed{entry, dir, back, item, Rate.Rate{n, p}} <> rest, Mark{w, g} <> more, parts, t, us, acc):
  (+js, all) = h
  (Mark{level_in(z), turned(Rate.Rate{n, p}, Mark{w, g}, level_in(z))} <> js,
    poured_con(entry, dir, back, item, n, p, w, g, rest, more, hi, lo, parts, t, us, acc, z, ze, js, all))

def no_more(us: +List<Nat>) -> {nats(us, Nil{}) == us : +List<Nat>}:
  match us:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      Equal.cong(+List<Nat>, +List<Nat>, z => x <> z, nats(r, Nil{}), r, no_more(r))

def pour_same(fs: +List<B.Feed>, ks: +List<Mark>, +ok: Marked(fs, ks), +parts: +List<B.Part>, +t: B.Tick, +us: +List<Nat>, +acc: B.Pour) ->
    Poured(fs, ks, parts, t, us, acc):
  match fs ks:
    case Nil{} Nil{}:
      (Nil{}, (Unit{}, (Unit{}, ((%Equal.sym(+List<Nat>, nats(us, Nil{}), us, no_more(us)) : {relevel(acc, us) == relevel(acc, _) : B.Pour}; {==}),
        Equal.sym(+List<Nat>, nats(levels_in(acc), Nil{}), levels_in(acc), no_more(levels_in(acc)))))))
    case Nil{} Con{k, more}:
      Empty.absurd(Poured(Nil{}, k <> more, parts, t, us, acc), ok)
    case Con{f, rest} Nil{}:
      Empty.absurd(Poured(f <> rest, Nil{}, parts, t, us, acc), ok)
    case Con{B.Feed{+entry, +dir, +back, +item, Rate.Rate{+n, +p}}, +rest} Con{Mark{+w, +g}, +more}:
      (one, all) = ok
      (hi, lo) = one
      +z = {B.fill(B.Feed{entry, dir, back, item, Rate.Rate{M.ones(Nat.is_le(1n+p, Nat.add(n, g))), 0n}}, parts, t, w, B.work_of(acc)) : B.Fill}
      poured_next(entry, dir, back, item, n, p, w, g, rest, more, hi, lo, parts, t, us, acc, z, {==},
        pour_same(rest, more, all, parts, t, nats(us, [Nat.add(Nat.mul(level_in(z), 1n+p), turned(Rate.Rate{n, p}, Mark{w, g}, level_in(z)))]), B.absorb(z, acc, item)))

# ---- A tick ----

# Two machines that differ in the feeds and their backlogs alone.
def bare(x: B.Live) -> B.State:
  match x:
    case B.Live{m, B.State{cells, order, levels, clock, warm, fault}}:
      B.State{cells, order, Nil{}, clock, warm, fault}

def Alike(+x: B.Live, +y: B.Live) -> Data:
  M.Both({bare(x) == bare(y) : B.State}, M.Both({B.report(x) == B.report(y) : M.Report}, {bare(B.step(x)) == bare(B.step(y)) : B.State}))

def leveled(s: B.State, us: +List<Nat>) -> B.State:
  match s:
    case B.State{cells, order, levels, clock, warm, fault}:
      B.State{cells, order, us, clock, warm, fault}

def after_leveled(a: B.After, us: +List<Nat>) -> B.After:
  match a:
    case B.After{s, report}:
      B.After{leveled(s, us), report}

def state_of(a: B.After) -> B.State:
  match a:
    case B.After{s, report}:
      s

def close_same(+us: +List<Nat>, +levels: +List<Nat>, +coal: Nat, +sand: Nat, v: B.Work, +clock: Nat, +fault: Bool) ->
    {B.close(B.Pour{us, coal, sand, v}, clock, fault) == after_leveled(B.close(B.Pour{levels, coal, sand, v}, clock, fault), us) : B.After}:
  match v:
    case B.Work{cells, done, todo, sold, wrong, lost}:
      {==}

def ran_same(+parts: +List<B.Part>, +t: B.Tick, p: B.Pour, +us: +List<Nat>, +clock: Nat, +fault: Bool) ->
    {B.close(B.ran(parts, t, relevel(p, us)), clock, fault) == after_leveled(B.close(B.ran(parts, t, p), clock, fault), us) : B.After}:
  match p:
    case B.Pour{levels, +coal, +sand, +v}:
      close_same(us, levels, coal, sand, B.run(Nat.mul(4n, List.length(&2, B.Part, parts)), parts, t, v), clock, fault)

def work_levels(+levels: +List<Nat>, +coal: Nat, +sand: Nat, v: B.Work, +clock: Nat, +fault: Bool) ->
    {levels_of(state_of(B.close(B.Pour{levels, coal, sand, v}, clock, fault))) == levels : +List<Nat>}:
  match v:
    case B.Work{cells, done, todo, sold, wrong, lost}:
      {==}

def close_levels(+parts: +List<B.Part>, +t: B.Tick, p: B.Pour, +clock: Nat, +fault: Bool) ->
    {levels_of(state_of(B.close(B.ran(parts, t, p), clock, fault))) == levels_in(p) : +List<Nat>}:
  match p:
    case B.Pour{+levels, +coal, +sand, +v}:
      work_levels(levels, coal, sand, B.run(Nat.mul(4n, List.length(&2, B.Part, parts)), parts, t, v), clock, fault)

# The tick at the rates, against the tick with one item or none.
def TickedBy(+parts: +List<B.Part>, +fs: +List<B.Feed>, +ks: +List<Mark>, +s: B.State, +js: +List<Mark>) -> Data:
  M.Both(Marked(fs, js), M.Both(Turned(fs, ks, js), M.Both(
    {B.tick(B.Plant{parts, fs}, leveled(s, up(fs, ks))) == after_leveled(B.tick(B.Plant{parts, loaded(fs, carries(fs, ks))}, leveled(s, low(ks))), up(fs, js)) : B.After},
    {levels_of(state_of(B.tick(B.Plant{parts, loaded(fs, carries(fs, ks))}, leveled(s, low(ks))))) == low(js) : +List<Nat>})))

def Ticked(+parts: +List<B.Part>, +fs: +List<B.Feed>, +ks: +List<Mark>, +s: B.State) -> Type:
  &js:+List<Mark> -> TickedBy(parts, fs, ks, s, js)

def ticked_from(+parts: +List<B.Part>, +fs: +List<B.Feed>, +ks: +List<Mark>, +t: B.Tick, +acc: B.Pour, +now: Nat, +fault: Bool, +js: +List<Mark>,
  +z: B.Pour, +ez: {B.pour(loaded(fs, carries(fs, ks)), parts, t, low(ks), acc) == z : B.Pour},
  +e: {B.pour(fs, parts, t, up(fs, ks), relevel(acc, Nil{})) == relevel(B.pour(loaded(fs, carries(fs, ks)), parts, t, low(ks), acc), up(fs, js)) : B.Pour},
  +l: {levels_in(B.pour(loaded(fs, carries(fs, ks)), parts, t, low(ks), acc)) == nats(levels_in(acc), low(js)) : +List<Nat>}) ->
    M.Both(
      {B.close(B.ran(parts, t, B.pour(fs, parts, t, up(fs, ks), relevel(acc, Nil{}))), now, fault) == after_leveled(B.close(B.ran(parts, t, z), now, fault), up(fs, js)) : B.After},
      {levels_of(state_of(B.close(B.ran(parts, t, z), now, fault))) == nats(levels_in(acc), low(js)) : +List<Nat>}):
  %ez : M.Both(
      {B.close(B.ran(parts, t, B.pour(fs, parts, t, up(fs, ks), relevel(acc, Nil{}))), now, fault) == after_leveled(B.close(B.ran(parts, t, _), now, fault), up(fs, js)) : B.After},
      {levels_of(state_of(B.close(B.ran(parts, t, _), now, fault))) == nats(levels_in(acc), low(js)) : +List<Nat>})
  +y = {B.pour(loaded(fs, carries(fs, ks)), parts, t, low(ks), acc) : B.Pour}
  ((%Equal.sym(B.Pour, B.pour(fs, parts, t, up(fs, ks), relevel(acc, Nil{})), relevel(y, up(fs, js)), e) :
      {B.close(B.ran(parts, t, _), now, fault) == after_leveled(B.close(B.ran(parts, t, y), now, fault), up(fs, js)) : B.After};
    ran_same(parts, t, y, up(fs, js), now, fault)),
   Equal.trans(+List<Nat>, levels_of(state_of(B.close(B.ran(parts, t, y), now, fault))), levels_in(y), nats(levels_in(acc), low(js)),
     close_levels(parts, t, y, now, fault), l))

def ticked_by(+parts: +List<B.Part>, +fs: +List<B.Feed>, +ks: +List<Mark>, +cells: +List<B.Cell>, +order: +List<Nat>, +levels: +List<Nat>, +clock: Nat, +warm: Bool, +fault: Bool, +js: +List<Mark>,
  +h: PouredBy(fs, ks, parts, B.tick_of(B.later(clock), warm), Nil{}, B.Pour{Nil{}, 0n, 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}}, js)) ->
    TickedBy(parts, fs, ks, B.State{cells, order, levels, clock, warm, fault}, js):
  (a, h1) = h
  (b, h2) = h1
  (c, d) = h2
  +acc = {B.Pour{Nil{}, 0n, 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}} : B.Pour}
  +t = {B.tick_of(B.later(clock), warm) : B.Tick}
  (a, (b, ticked_from(parts, fs, ks, t, acc, B.later(clock), fault, js, B.pour(loaded(fs, carries(fs, ks)), parts, t, low(ks), acc), {==}, c, d)))

def ticked_of(+parts: +List<B.Part>, +fs: +List<B.Feed>, +ks: +List<Mark>, +cells: +List<B.Cell>, +order: +List<Nat>, +levels: +List<Nat>, +clock: Nat, +warm: Bool, +fault: Bool,
  h: Poured(fs, ks, parts, B.tick_of(B.later(clock), warm), Nil{}, B.Pour{Nil{}, 0n, 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}})) ->
    Ticked(parts, fs, ks, B.State{cells, order, levels, clock, warm, fault}):
  (+js, all) = h
  (js, ticked_by(parts, fs, ks, cells, order, levels, clock, warm, fault, js, all))

def tick_same(+parts: +List<B.Part>, +fs: +List<B.Feed>, +ks: +List<Mark>, +ok: Marked(fs, ks), s: B.State) -> Ticked(parts, fs, ks, s):
  match s:
    case B.State{+cells, +order, +levels, +clock, +warm, +fault}:
      ticked_of(parts, fs, ks, cells, order, levels, clock, warm, fault,
        pour_same(fs, ks, ok, parts, B.tick_of(B.later(clock), warm), Nil{}, B.Pour{Nil{}, 0n, 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}}))

def leveled_self(s: B.State, -us: +List<Nat>, e: {levels_of(s) == us : +List<Nat>}) -> {leveled(s, us) == s : B.State}:
  match s:
    case B.State{+cells, +order, +levels, +clock, +warm, +fault}:
      %e : {B.State{cells, order, _, clock, warm, fault} == B.State{cells, order, levels, clock, warm, fault} : B.State}
      {==}

def leveled_twice(s: B.State, +us: +List<Nat>, +vs: +List<Nat>) -> {leveled(leveled(s, us), vs) == leveled(s, vs) : B.State}:
  match s:
    case B.State{cells, order, levels, clock, warm, fault}:
      {==}

def bare_leveled(+m: B.Plant, +k: B.Plant, s: B.State, +us: +List<Nat>) -> {bare(B.Live{m, leveled(s, us)}) == bare(B.Live{k, s}) : B.State}:
  match s:
    case B.State{cells, order, levels, clock, warm, fault}:
      {==}

def after_same(+m: B.Plant, +k: B.Plant, a: B.After, +us: +List<Nat>) ->
    {B.after(m, after_leveled(a, us)) == B.Live{m, leveled(B.live_state(B.after(k, a)), us)} : B.Live}:
  match a:
    case B.After{s, report}:
      {==}

def after_state(+k: B.Plant, a: B.After) -> {state_of(a) == B.live_state(B.after(k, a)) : B.State}:
  match a:
    case B.After{s, report}:
      {==}

def after_plant(+k: B.Plant, a: B.After) -> {B.after(k, a) == B.Live{k, B.live_state(B.after(k, a))} : B.Live}:
  match a:
    case B.After{s, report}:
      {==}

def after_report(a: B.After, +us: +List<Nat>) -> {B.report_of(after_leveled(a, us)) == B.report_of(a) : M.Report}:
  match a:
    case B.After{s, report}:
      {==}

# What one tick of the two machines comes to. s: the state with whole items.
def NextBy(+parts: +List<B.Part>, +fs: +List<B.Feed>, +ks: +List<Mark>, +s: B.State, +js: +List<Mark>) -> Data:
  M.Both(Marked(fs, js), M.Both(Turned(fs, ks, js), M.Both(
    {B.step(B.Live{B.Plant{parts, fs}, leveled(s, up(fs, ks))}) == B.Live{B.Plant{parts, fs}, leveled(after(B.Plant{parts, fs}, Haul{carries(fs, ks)}, s), up(fs, js))} : B.Live},
    M.Both({levels_of(after(B.Plant{parts, fs}, Haul{carries(fs, ks)}, s)) == low(js) : +List<Nat>},
      Alike(B.Live{B.Plant{parts, fs}, leveled(s, up(fs, ks))}, fed(B.Plant{parts, fs}, Haul{carries(fs, ks)}, s))))))

def Next(+parts: +List<B.Part>, +fs: +List<B.Feed>, +ks: +List<Mark>, +s: B.State) -> Type:
  &js:+List<Mark> -> NextBy(parts, fs, ks, s, js)

def next_at(+parts: +List<B.Part>, +fs: +List<B.Feed>, +ks: +List<Mark>, +s: B.State, +js: +List<Mark>,
  +a: Marked(fs, js), +b: Turned(fs, ks, js),
  +c: {B.tick(B.Plant{parts, fs}, leveled(s, up(fs, ks))) == after_leveled(B.tick(B.Plant{parts, loaded(fs, carries(fs, ks))}, s), up(fs, js)) : B.After},
  +d: {levels_of(state_of(B.tick(B.Plant{parts, loaded(fs, carries(fs, ks))}, s))) == low(js) : +List<Nat>}) -> NextBy(parts, fs, ks, s, js):
  +m = {B.Plant{parts, fs} : B.Plant}
  +k = {B.Plant{parts, loaded(fs, carries(fs, ks))} : B.Plant}
  +r = {B.tick(k, s) : B.After}
  +us = up(fs, js)
  +x = {B.Live{m, leveled(s, up(fs, ks))} : B.Live}
  +n = {B.live_state(B.after(k, r)) : B.State}
  +e = {(%Equal.sym(B.After, B.tick(m, leveled(s, up(fs, ks))), after_leveled(r, us), c) : {B.after(m, _) == B.Live{m, leveled(n, us)} : B.Live};
    after_same(m, k, r, us)) : {B.step(x) == B.Live{m, leveled(n, us)} : B.Live}}
  (a, (b, (e, ((%after_state(k, r) : {levels_of(_) == low(js) : +List<Nat>}; d),
    (bare_leveled(m, k, s, up(fs, ks)),
     ((%Equal.sym(B.After, B.tick(m, leveled(s, up(fs, ks))), after_leveled(r, us), c) : {B.report_of(_) == B.report_of(r) : M.Report};
       after_report(r, us)),
      (%Equal.sym(B.Live, B.step(x), B.Live{m, leveled(n, us)}, e) : {bare(_) == bare(B.after(k, r)) : B.State};
       %Equal.sym(B.Live, B.after(k, r), B.Live{k, n}, after_plant(k, r)) : {bare(B.Live{m, leveled(n, us)}) == bare(_) : B.State};
       bare_leveled(m, k, n, us))))))))

def next_by(+parts: +List<B.Part>, +fs: +List<B.Feed>, +ks: +List<Mark>, +s: B.State, +e: {levels_of(s) == low(ks) : +List<Nat>}, +js: +List<Mark>,
  +h: TickedBy(parts, fs, ks, s, js)) -> NextBy(parts, fs, ks, s, js):
  (a, h1) = h
  (b, h2) = h1
  (c, d) = h2
  +self = {leveled_self(s, low(ks), e) : {leveled(s, low(ks)) == s : B.State}}
  next_at(parts, fs, ks, s, js, a, b,
    (%self : {B.tick(B.Plant{parts, fs}, leveled(s, up(fs, ks))) == after_leveled(B.tick(B.Plant{parts, loaded(fs, carries(fs, ks))}, _), up(fs, js)) : B.After}; c),
    (%self : {levels_of(state_of(B.tick(B.Plant{parts, loaded(fs, carries(fs, ks))}, _))) == low(js) : +List<Nat>}; d))

# ---- One inlet of the two machines ----

def nth_mark(ks: +List<Mark>, i: Nat) -> Mark:
  match ks i:
    case Nil{} _:
      Mark{0n, 0n}
    case Con{k, r} 0n:
      k
    case Con{k, r} 1n+j:
      nth_mark(r, j)

def nth_carry(fs: +List<B.Feed>, ks: +List<Mark>, i: Nat, ok: Marked(fs, ks)) ->
    {nth_bool(carries(fs, ks), i) == carry(nth_rate(feed_rates(fs), i), nth_mark(ks, i)) : Bool}:
  match fs ks i:
    case Nil{} Nil{} _:
      {==}
    case Nil{} Con{k, more} i:
      Empty.absurd({nth_bool(carries(Nil{}, k <> more), i) == carry(nth_rate(feed_rates(Nil{}), i), nth_mark(k <> more, i)) : Bool}, ok)
    case Con{f, rest} Nil{} i:
      Empty.absurd({nth_bool(carries(f <> rest, Nil{}), i) == carry(nth_rate(feed_rates(f <> rest), i), nth_mark(Nil{}, i)) : Bool}, ok)
    case Con{B.Feed{entry, dir, back, item, rate}, rest} Con{k, more} 0n:
      {==}
    case Con{B.Feed{entry, dir, back, item, rate}, rest} Con{k, more} 1n+j:
      (a, b) = ok
      nth_carry(rest, more, j, b)

def nth_sized(fs: +List<B.Feed>, ks: +List<Mark>, i: Nat, ok: Marked(fs, ks)) -> Sized(nth_rate(feed_rates(fs), i), part_of(nth_mark(ks, i))):
  match fs ks i:
    case Nil{} Nil{} _:
      (Unit{}, Unit{})
    case Nil{} Con{k, more} i:
      Empty.absurd(Sized(nth_rate(feed_rates(Nil{}), i), part_of(nth_mark(k <> more, i))), ok)
    case Con{f, rest} Nil{} i:
      Empty.absurd(Sized(nth_rate(feed_rates(f <> rest), i), part_of(nth_mark(Nil{}, i))), ok)
    case Con{B.Feed{entry, dir, back, item, rate}, rest} Con{k, more} 0n:
      (a, b) = ok
      a
    case Con{B.Feed{entry, dir, back, item, rate}, rest} Con{k, more} 1n+j:
      (a, b) = ok
      nth_sized(rest, more, j, b)

def nth_turned(fs: +List<B.Feed>, ks: +List<Mark>, js: +List<Mark>, i: Nat, ok: Turned(fs, ks, js)) ->
    {part_of(nth_mark(js, i)) == turned(nth_rate(feed_rates(fs), i), nth_mark(ks, i), nth_nat(low(js), i)) : Nat}:
  match fs ks js i:
    case Nil{} Nil{} Nil{} _:
      {==}
    case Con{B.Feed{entry, dir, back, item, rate}, rest} Con{k, more} Con{j, others} 0n:
      (a, b) = ok
      a
    case Con{B.Feed{entry, dir, back, item, rate}, rest} Con{k, more} Con{j, others} 1n+h:
      (a, b) = ok
      nth_turned(rest, more, others, h, b)
    case Nil{} Nil{} Con{j, others} i:
      Empty.absurd({part_of(nth_mark(j <> others, i)) == turned(nth_rate(feed_rates(Nil{}), i), nth_mark(Nil{}, i), nth_nat(low(j <> others), i)) : Nat}, ok)
    case Nil{} Con{k, more} js i:
      Empty.absurd({part_of(nth_mark(js, i)) == turned(nth_rate(feed_rates(Nil{}), i), nth_mark(k <> more, i), nth_nat(low(js), i)) : Nat}, ok)
    case Con{f, rest} Nil{} js i:
      Empty.absurd({part_of(nth_mark(js, i)) == turned(nth_rate(feed_rates(f <> rest), i), nth_mark(Nil{}, i), nth_nat(low(js), i)) : Nat}, ok)
    case Con{f, rest} Con{k, more} Nil{} i:
      Empty.absurd({part_of(nth_mark(Nil{}, i)) == turned(nth_rate(feed_rates(f <> rest), i), nth_mark(k <> more, i), nth_nat(low(Nil{}), i)) : Nat}, ok)

def sized_le(r: Rate.Rate, +g: Nat, ok: Sized(r, g)) -> M.Yes(Nat.is_le(g, part_max(r))):
  match r:
    case Rate.Rate{n, +p}:
      (a, b) = ok
      A.le_of_covers(g, p, b)

# ---- All ticks ----

def Follows(~out: B.Live -> Nat, +m: B.Plant, +ks: +List<Mark>, +s: B.State, +t: Nat, +x: B.Live, +w: +List<Haul>) -> Data:
  M.Both({ticks(w) == t : Nat}, {gained(~out, w, m, s) == C.made(~B.Live, ~B.step, ~out, t, x) : Nat})

def Settled(+rs: +List<Rate.Rate>, +ks: +List<Mark>, +m: B.Plant, +s: B.State, +w: +List<Haul>) -> Type:
  @+i:Nat -> M.Yes(settles(seen(w, i, m, s), nth_rate(rs, i), part_of(nth_mark(ks, i))))

# t ticks at the rates of the feeds, as arrivals of one item or none.
def Arrivals(~out: B.Live -> Nat, +parts: +List<B.Part>, +fs: +List<B.Feed>, +ks: +List<Mark>, +s: B.State, +t: Nat) -> Type:
  &w:+List<Haul> -> Follows(~out, B.Plant{parts, fs}, ks, s, t, B.Live{B.Plant{parts, fs}, leveled(s, up(fs, ks))}, w) &
    Settled(feed_rates(fs), ks, B.Plant{parts, fs}, s, w)

def settled_more(+parts: +List<B.Part>, +fs: +List<B.Feed>, +ks: +List<Mark>, +s: B.State, +js: +List<Mark>, +w: +List<Haul>,
  +ok: Marked(fs, ks), +a: Marked(fs, js), +b: Turned(fs, ks, js),
  +l: {levels_of(after(B.Plant{parts, fs}, Haul{carries(fs, ks)}, s)) == low(js) : +List<Nat>},
  +i: Nat, +h: M.Yes(settles(seen(w, i, B.Plant{parts, fs}, after(B.Plant{parts, fs}, Haul{carries(fs, ks)}, s)), nth_rate(feed_rates(fs), i), part_of(nth_mark(js, i))))) ->
    M.Yes(settles(seen(Haul{carries(fs, ks)} <> w, i, B.Plant{parts, fs}, s), nth_rate(feed_rates(fs), i), part_of(nth_mark(ks, i)))):
  +m = {B.Plant{parts, fs} : B.Plant}
  +n = {after(m, Haul{carries(fs, ks)}, s) : B.State}
  +r = {nth_rate(feed_rates(fs), i) : Rate.Rate}
  +g = {part_of(nth_mark(ks, i)) : Nat}
  +log = {seen(w, i, m, n) : +List<Seen>}
  %Equal.sym(Bool, nth_bool(carries(fs, ks), i), carry(r, nth_mark(ks, i)), nth_carry(fs, ks, i, ok)) :
    M.Yes(Nat.is_le(owed(Nat.is_le(5n, nth_nat(levels_of(n), i)), r, _, g), part_max(r)) && settles(log, r, owed(Nat.is_le(5n, nth_nat(levels_of(n), i)), r, _, g)))
  %Equal.sym(+List<Nat>, levels_of(n), low(js), l) :
    M.Yes(Nat.is_le(owed(Nat.is_le(5n, nth_nat(_, i)), r, carry(r, nth_mark(ks, i)), g), part_max(r)) &&
      settles(log, r, owed(Nat.is_le(5n, nth_nat(_, i)), r, carry(r, nth_mark(ks, i)), g)))
  %nth_turned(fs, ks, js, i, b) : M.Yes(Nat.is_le(_, part_max(r)) && settles(log, r, _))
  M.joined(Nat.is_le(part_of(nth_mark(js, i)), part_max(r)), settles(log, r, part_of(nth_mark(js, i))), sized_le(r, part_of(nth_mark(js, i)), nth_sized(fs, js, i, a)), h)

def follows_more(~out: B.Live -> Nat, ~same: @+x:B.Live -> @+y:B.Live -> Alike(x, y) -> {out(x) == out(y) : Nat},
  +parts: +List<B.Part>, +fs: +List<B.Feed>, +ks: +List<Mark>, +s: B.State, +t: Nat, +js: +List<Mark>, +w: +List<Haul>,
  +e: {B.step(B.Live{B.Plant{parts, fs}, leveled(s, up(fs, ks))}) == B.Live{B.Plant{parts, fs}, leveled(after(B.Plant{parts, fs}, Haul{carries(fs, ks)}, s), up(fs, js))} : B.Live},
  +al: Alike(B.Live{B.Plant{parts, fs}, leveled(s, up(fs, ks))}, fed(B.Plant{parts, fs}, Haul{carries(fs, ks)}, s)),
  +h: Follows(~out, B.Plant{parts, fs}, js, after(B.Plant{parts, fs}, Haul{carries(fs, ks)}, s), t,
    B.Live{B.Plant{parts, fs}, leveled(after(B.Plant{parts, fs}, Haul{carries(fs, ks)}, s), up(fs, js))}, w)) ->
    Follows(~out, B.Plant{parts, fs}, ks, s, 1n+t, B.Live{B.Plant{parts, fs}, leveled(s, up(fs, ks))}, Haul{carries(fs, ks)} <> w):
  (a, b) = h
  +m = {B.Plant{parts, fs} : B.Plant}
  +y = {Haul{carries(fs, ks)} : Haul}
  +n = {after(m, y, s) : B.State}
  +x = {B.Live{m, leveled(s, up(fs, ks))} : B.Live}
  (Equal.cong(Nat, Nat, z => 1n+z, ticks(w), t, a),
   (%Equal.sym(B.Live, B.step(x), B.Live{m, leveled(n, up(fs, js))}, e) :
        {Nat.add(out(fed(m, y, s)), gained(~out, w, m, n)) == Nat.add(out(x), C.made(~B.Live, ~B.step, ~out, t, _)) : Nat};
    %same(x, fed(m, y, s), al) : {Nat.add(_, gained(~out, w, m, n)) == Nat.add(out(x), C.made(~B.Live, ~B.step, ~out, t, B.Live{m, leveled(n, up(fs, js))})) : Nat};
    Equal.cong(Nat, Nat, z => Nat.add(out(x), z), gained(~out, w, m, n), C.made(~B.Live, ~B.step, ~out, t, B.Live{m, leveled(n, up(fs, js))}), b)))

def arrivals_put(~out: B.Live -> Nat, ~same: @+x:B.Live -> @+y:B.Live -> Alike(x, y) -> {out(x) == out(y) : Nat},
  +parts: +List<B.Part>, +fs: +List<B.Feed>, +ks: +List<Mark>, +s: B.State, +t: Nat, +js: +List<Mark>, +ok: Marked(fs, ks),
  +n: NextBy(parts, fs, ks, s, js), +w: +List<Haul>,
  +f: Follows(~out, B.Plant{parts, fs}, js, after(B.Plant{parts, fs}, Haul{carries(fs, ks)}, s), t,
    B.Live{B.Plant{parts, fs}, leveled(after(B.Plant{parts, fs}, Haul{carries(fs, ks)}, s), up(fs, js))}, w),
  set: Settled(feed_rates(fs), js, B.Plant{parts, fs}, after(B.Plant{parts, fs}, Haul{carries(fs, ks)}, s), w)) ->
    Arrivals(~out, parts, fs, ks, s, 1n+t):
  (a, n1) = n
  (b, n2) = n1
  (e, n3) = n2
  (l, al) = n3
  (Haul{carries(fs, ks)} <> w, (follows_more(~out, ~same, parts, fs, ks, s, t, js, w, e, al, f),
    +i => settled_more(parts, fs, ks, s, js, w, ok, a, b, l, i, set(i))))

def arrivals_more(~out: B.Live -> Nat, ~same: @+x:B.Live -> @+y:B.Live -> Alike(x, y) -> {out(x) == out(y) : Nat},
  +parts: +List<B.Part>, +fs: +List<B.Feed>, +ks: +List<Mark>, +s: B.State, +t: Nat, +js: +List<Mark>, +ok: Marked(fs, ks),
  +n: NextBy(parts, fs, ks, s, js), h: Arrivals(~out, parts, fs, js, after(B.Plant{parts, fs}, Haul{carries(fs, ks)}, s), t)) ->
    Arrivals(~out, parts, fs, ks, s, 1n+t):
  (+w, both) = h
  (f, set) = both
  arrivals_put(~out, ~same, parts, fs, ks, s, t, js, ok, n, w, f, set)

def next_levels(+parts: +List<B.Part>, +fs: +List<B.Feed>, +ks: +List<Mark>, +s: B.State, +js: +List<Mark>, +n: NextBy(parts, fs, ks, s, js)) ->
    {levels_of(after(B.Plant{parts, fs}, Haul{carries(fs, ks)}, s)) == low(js) : +List<Nat>}:
  (a, n1) = n
  (b, n2) = n1
  (e, n3) = n2
  (l, al) = n3
  l

def next_marked(+parts: +List<B.Part>, +fs: +List<B.Feed>, +ks: +List<Mark>, +s: B.State, +js: +List<Mark>, +n: NextBy(parts, fs, ks, s, js)) -> Marked(fs, js):
  (a, n1) = n
  a

def More(~out: B.Live -> Nat, +parts: +List<B.Part>, +fs: +List<B.Feed>, +t: Nat) -> Type:
  @+js:+List<Mark> -> @+s2:B.State -> {levels_of(s2) == low(js) : +List<Nat>} -> Marked(fs, js) -> Arrivals(~out, parts, fs, js, s2, t)

def arrivals_at(~out: B.Live -> Nat, ~same: @+x:B.Live -> @+y:B.Live -> Alike(x, y) -> {out(x) == out(y) : Nat},
  +parts: +List<B.Part>, +fs: +List<B.Feed>, +ks: +List<Mark>, +s: B.State, +t: Nat, +ok: Marked(fs, ks), +js: +List<Mark>,
  +by: NextBy(parts, fs, ks, s, js), more: More(~out, parts, fs, t)) -> Arrivals(~out, parts, fs, ks, s, 1n+t):
  arrivals_more(~out, ~same, parts, fs, ks, s, t, js, ok, by,
    more(js, after(B.Plant{parts, fs}, Haul{carries(fs, ks)}, s), next_levels(parts, fs, ks, s, js, by), next_marked(parts, fs, ks, s, js, by)))

def arrivals_go(~out: B.Live -> Nat, ~same: @+x:B.Live -> @+y:B.Live -> Alike(x, y) -> {out(x) == out(y) : Nat},
  +parts: +List<B.Part>, +fs: +List<B.Feed>, +ks: +List<Mark>, +s: B.State, +t: Nat, +ok: Marked(fs, ks),
  n: Next(parts, fs, ks, s), more: More(~out, parts, fs, t)) -> Arrivals(~out, parts, fs, ks, s, 1n+t):
  (js, by) = n
  arrivals_at(~out, ~same, parts, fs, ks, s, t, ok, js, by, more)

def next_same(+parts: +List<B.Part>, +fs: +List<B.Feed>, +ks: +List<Mark>, +s: B.State, +e: {levels_of(s) == low(ks) : +List<Nat>}, h: Ticked(parts, fs, ks, s)) ->
    Next(parts, fs, ks, s):
  (+js, all) = h
  (js, next_by(parts, fs, ks, s, e, js, all))

def arrivals(~out: B.Live -> Nat, ~same: @+x:B.Live -> @+y:B.Live -> Alike(x, y) -> {out(x) == out(y) : Nat},
  t: Nat, +parts: +List<B.Part>, +fs: +List<B.Feed>, +ks: +List<Mark>, +s: B.State, +e: {levels_of(s) == low(ks) : +List<Nat>}, +ok: Marked(fs, ks)) ->
    Arrivals(~out, parts, fs, ks, s, t):
  match t:
    case 0n:
      (Nil{}, (({==}, {==}), +i => {==}))
    case 1n++p:
      arrivals_go(~out, ~same, parts, fs, ks, s, p, ok, next_same(parts, fs, ks, s, e, tick_same(parts, fs, ks, ok, s)),
        +js => +s2 => +e2 => +ok2 => arrivals(~out, ~same, p, parts, fs, js, s2, e2, ok2))

# ---- From arrivals to rates ----

def nones(fs: +List<B.Feed>) -> +List<Mark>:
  match fs:
    case Nil{}:
      Nil{}
    case Con{f, rest}:
      Mark{0n, 0n} <> nones(rest)

# No feed brings more than an item a tick.
def singly(fs: +List<B.Feed>) -> Bool:
  match fs:
    case Nil{}:
      True{}
    case Con{B.Feed{entry, dir, back, item, +rate}, rest}:
      Nat.is_le(Rate.num(rate), Rate.den(rate)) && singly(rest)

def sized_none(r: Rate.Rate, +ok: M.Yes(Nat.is_le(Rate.num(r), Rate.den(r)))) -> Sized(r, 0n):
  match r:
    case Rate.Rate{+n, +p}:
      (A.covers_of_le(n, 1n+p, ok), Unit{})

def nones_marked(fs: +List<B.Feed>, +ok: M.Yes(singly(fs))) -> Marked(fs, nones(fs)):
  match fs:
    case Nil{}:
      Unit{}
    case Con{B.Feed{entry, dir, back, item, +rate}, +rest}:
      (sized_none(rate, M.left(Nat.is_le(Rate.num(rate), Rate.den(rate)), singly(rest), ok)),
        nones_marked(rest, M.right(Nat.is_le(Rate.num(rate), Rate.den(rate)), singly(rest), ok)))

def height_none(r: Rate.Rate) -> {height(r, Mark{0n, 0n}) == 0n : Nat}:
  match r:
    case Rate.Rate{n, p}:
      {==}

def nones_up(fs: +List<B.Feed>) -> {up(fs, nones(fs)) == B.zeros(fs) : +List<Nat>}:
  match fs:
    case Nil{}:
      {==}
    case Con{B.Feed{entry, dir, back, item, +rate}, +rest}:
      %Equal.sym(Nat, height(rate, Mark{0n, 0n}), 0n, height_none(rate)) : {_ <> up(rest, nones(rest)) == 0n <> B.zeros(rest) : +List<Nat>}
      Equal.cong(+List<Nat>, +List<Nat>, z => 0n <> z, up(rest, nones(rest)), B.zeros(rest), nones_up(rest))

def nones_low(fs: +List<B.Feed>) -> {low(nones(fs)) == B.zeros(fs) : +List<Nat>}:
  match fs:
    case Nil{}:
      {==}
    case Con{+f, +rest}:
      Equal.cong(+List<Nat>, +List<Nat>, z => 0n <> z, low(nones(rest)), B.zeros(rest), nones_low(rest))

def nones_part(fs: +List<B.Feed>, i: Nat) -> {part_of(nth_mark(nones(fs), i)) == 0n : Nat}:
  match fs i:
    case Nil{} _:
      {==}
    case Con{f, rest} 0n:
      {==}
    case Con{f, rest} 1n+j:
      nones_part(rest, j)

def fair_of(+parts: +List<B.Part>, +fs: +List<B.Feed>, +s: B.State, +w: +List<Haul>, set: Settled(feed_rates(fs), nones(fs), B.Plant{parts, fs}, s, w)) ->
    Fair(feed_rates(fs), w, B.Plant{parts, fs}, s):
  +i => settled_enough(nth_rate(feed_rates(fs), i), seen(w, i, B.Plant{parts, fs}, s),
    (%nones_part(fs, i) : M.Yes(settles(seen(w, i, B.Plant{parts, fs}, s), nth_rate(feed_rates(fs), i), _)); set(i)))

def Kept(~out: B.Live -> Nat, +r: Rate.Rate, +n: Nat, +parts: +List<B.Part>, +fs: +List<B.Feed>, +s: B.State, +c: Nat) -> Type:
  @+w:+List<Haul> -> Fair(feed_rates(fs), w, B.Plant{parts, fs}, s) ->
    I.covers(Nat.mul(Rate.num(r), ticks(w)), Nat.add(Nat.mul(Rate.den(r), Nat.mul(n, gained(~out, w, B.Plant{parts, fs}, s))), c))

def tick_at(~out: B.Live -> Nat, +r: Rate.Rate, +n: Nat, +parts: +List<B.Part>, +fs: +List<B.Feed>, +s: B.State, +x: B.Live, +c: Nat, +t: Nat, +w: +List<Haul>,
  +f: Follows(~out, B.Plant{parts, fs}, nones(fs), s, t, x, w), set: I.covers(Nat.mul(Rate.num(r), ticks(w)), Nat.add(Nat.mul(Rate.den(r), Nat.mul(n, gained(~out, w, B.Plant{parts, fs}, s))), c))) ->
    I.covers(Nat.mul(Rate.num(r), t), Nat.add(Nat.mul(Rate.den(r), Nat.mul(n, C.made(~B.Live, ~B.step, ~out, t, x))), c)):
  (a, b) = f
  %a : I.covers(Nat.mul(Rate.num(r), _), Nat.add(Nat.mul(Rate.den(r), Nat.mul(n, C.made(~B.Live, ~B.step, ~out, t, x))), c))
  %b : I.covers(Nat.mul(Rate.num(r), ticks(w)), Nat.add(Nat.mul(Rate.den(r), Nat.mul(n, _)), c))
  set

def sure_tick(~out: B.Live -> Nat, +r: Rate.Rate, +n: Nat, +parts: +List<B.Part>, +fs: +List<B.Feed>, +s: B.State, +c: Nat, +t: Nat,
  h: Arrivals(~out, parts, fs, nones(fs), s, t), k: Kept(~out, r, n, parts, fs, s, c)) ->
    I.covers(Nat.mul(Rate.num(r), t), Nat.add(Nat.mul(Rate.den(r), Nat.mul(n, C.made(~B.Live, ~B.step, ~out, t, B.Live{B.Plant{parts, fs}, leveled(s, up(fs, nones(fs)))}))), c)):
  (+w, both) = h
  (f, set) = both
  tick_at(~out, r, n, parts, fs, s, B.Live{B.Plant{parts, fs}, leveled(s, up(fs, nones(fs)))}, c, t, w, f, k(w, fair_of(parts, fs, s, w, set)))

# For a plant and a start with nothing in the backlogs.
def sure_delivers(~out: B.Live -> Nat, ~same: @+x:B.Live -> @+y:B.Live -> Alike(x, y) -> {out(x) == out(y) : Nat},
  +r: Rate.Rate, +n: Nat, +parts: +List<B.Part>, +fs: +List<B.Feed>, +s: B.State, +e: {levels_of(s) == B.zeros(fs) : +List<Nat>}, +ok: M.Yes(singly(fs)),
  h: sure(~out, r, n, feed_rates(fs), B.Plant{parts, fs}, s)) -> Service.delivers(~B.Live, ~B.step, ~out, r, B.Live{B.Plant{parts, fs}, s}, n):
  (+c, k) = h
  (c, +t => (%Equal.sym(Nat, Service.fleet_made(~B.Live, ~B.step, ~out, t, Service.copies(B.Live, n, B.Live{B.Plant{parts, fs}, s})),
        Nat.mul(n, C.made(~B.Live, ~B.step, ~out, t, B.Live{B.Plant{parts, fs}, s})), Service.copies_made(~B.Live, ~B.step, ~out, t, n, B.Live{B.Plant{parts, fs}, s})) :
      I.covers(Nat.mul(Rate.num(r), t), Nat.add(Nat.mul(Rate.den(r), _), c))
    (%leveled_self(s, up(fs, nones(fs)), Equal.trans(+List<Nat>, levels_of(s), B.zeros(fs), up(fs, nones(fs)), e, Equal.sym(+List<Nat>, up(fs, nones(fs)), B.zeros(fs), nones_up(fs)))) :
        I.covers(Nat.mul(Rate.num(r), t), Nat.add(Nat.mul(Rate.den(r), Nat.mul(n, C.made(~B.Live, ~B.step, ~out, t, B.Live{B.Plant{parts, fs}, _}))), c))
      sure_tick(~out, r, n, parts, fs, s, c, t,
        arrivals(~out, ~same, t, parts, fs, nones(fs), s,
          Equal.trans(+List<Nat>, levels_of(s), B.zeros(fs), low(nones(fs)), e, Equal.sym(+List<Nat>, low(nones(fs)), B.zeros(fs), nones_low(fs))), nones_marked(fs, ok)), k))))

# ---- The two counts see no backlog ----

def silicon_same(+x: B.Live, +y: B.Live, h: Alike(x, y)) -> {B.silicon(x) == B.silicon(y) : Nat}:
  (a, b) = h
  (r, c) = b
  Equal.cong(M.Report, Nat, z => M.silicon_in(z), B.report(x), B.report(y), r)

def dial_of(s: B.State) -> T.Dial:
  match s:
    case B.State{cells, order, levels, clock, warm, fault}:
      T.Dial{fault, L.clocks(cells)}

def dial_bare(x: B.Live) -> {dial_of(bare(x)) == L.dial(x) : T.Dial}:
  match x:
    case B.Live{m, B.State{cells, order, levels, clock, warm, fault}}:
      {==}

def dial_same(+x: B.Live, +y: B.Live, e: {bare(x) == bare(y) : B.State}) -> {L.dial(x) == L.dial(y) : T.Dial}:
  Equal.trans(T.Dial, L.dial(x), dial_of(bare(x)), L.dial(y), Equal.sym(T.Dial, dial_of(bare(x)), L.dial(x), dial_bare(x)),
    Equal.trans(T.Dial, dial_of(bare(x)), dial_of(bare(y)), L.dial(y), Equal.cong(B.State, T.Dial, z => dial_of(z), bare(x), bare(y), e), dial_bare(y)))

def work_same(+x: B.Live, +y: B.Live, h: Alike(x, y)) -> {work(x) == work(y) : Nat}:
  (a, b) = h
  (r, c) = b
  %dial_same(x, y, a) : {work(x) == T.between(M.Float{}, _, L.dial(B.step(y))) : Nat}
  %dial_same(B.step(x), B.step(y), c) : {work(x) == T.between(M.Float{}, L.dial(x), _) : Nat}
  {==}

# ---- The start of a run ----

def begin(o: L.Order, x: B.Live) -> B.Live:
  match o:
    case L.Filed{}:
      x
    case L.Built{ks}:
      L.reorder(x, ks)

def begin_start(o: L.Order, +j: B.Job) -> {begin(o, B.init(j)) == L.start(o, j) : B.Live}:
  match o:
    case L.Filed{}:
      {==}
    case L.Built{ks}:
      {==}

def begun(~out: B.Live -> Nat, ~same: @+x:B.Live -> @+y:B.Live -> Alike(x, y) -> {out(x) == out(y) : Nat},
  o: L.Order, s: B.Site, +t: M.Timing, l: B.Luck, +fault: Bool, +r: Rate.Rate, +n: Nat, +ok: M.Yes(singly(site_feeds(s))),
  h: sure_from(~out, r, n, feed_rates(site_feeds(s)), begin(o, B.Live{B.plant_of(s, t, l), B.start(s, l, fault)}))) ->
    Service.delivers(~B.Live, ~B.step, ~out, r, begin(o, B.Live{B.plant_of(s, t, l), B.start(s, l, fault)}), n):
  match o s l:
    case L.Filed{} B.Site{+places, +feeds, +nodes, +own} B.Luck{+orders, +used}:
      sure_delivers(~out, ~same, r, n,
        B.trays(B.has_tray(places), B.parts(places, 0n, places, t, B.power(places, nodes, own), orders), places, orders), feeds,
        B.State{B.cells(places, 0n, places, orders, used), B.order(places, 0n), B.zeros(feeds), 0n, False{}, fault}, {==}, ok, h)
    case L.Built{+ks} B.Site{+places, +feeds, +nodes, +own} B.Luck{+orders, +used}:
      sure_delivers(~out, ~same, r, n,
        B.trays(B.has_tray(places), B.parts(places, 0n, places, t, B.power(places, nodes, own), orders), places, orders), feeds,
        B.State{B.cells(places, 0n, places, orders, used), ks, B.zeros(feeds), 0n, False{}, fault}, {==}, ok, h)

def started(~out: B.Live -> Nat, ~same: @+x:B.Live -> @+y:B.Live -> Alike(x, y) -> {out(x) == out(y) : Nat},
  +o: L.Order, +d: B.Design, +t: M.Timing, +l: B.Luck, +r: Rate.Rate, +n: Nat, +ok: M.Yes(singly(site_feeds(B.site(d)))),
  h: sure_from(~out, r, n, asked(d), L.start(o, B.Job{d, t, l}))) ->
    Service.delivers(~B.Live, ~B.step, ~out, r, L.start(o, B.Job{d, t, l}), n):
  +j = {B.Job{d, t, l} : B.Job}
  %begin_start(o, j) : Service.delivers(~B.Live, ~B.step, ~out, r, _, n)
  begun(~out, ~same, o, B.site(d), t, l, Bool.not(B.placed(d)) || B.dock_short(B.site(d), l), r, n, ok,
    (%Equal.sym(B.Live, begin(o, B.init(j)), L.start(o, j), begin_start(o, j)) : sure_from(~out, r, n, asked(d), _); h))

# ---- No inlet block carries more than an item a tick ----

def modest(ins: +List<P.Inlet>) -> Bool:
  match ins:
    case Nil{}:
      True{}
    case Con{P.Inlet{x, y, from, item, rate}, rest}:
      Rate.is_le(rate, E.thirty()) && modest(rest)

def calm_leads(ls: +List<B.Lead>) -> Bool:
  match ls:
    case Nil{}:
      True{}
    case Con{l, rest}:
      Rate.is_le(E.lead_rate(l), E.thirty()) && calm_leads(rest)

def calm_append(xs: +List<B.Lead>, +ys: +List<B.Lead>, +a: M.Yes(calm_leads(xs)), +b: M.Yes(calm_leads(ys))) -> M.Yes(calm_leads(List.append(&2, B.Lead, xs, ys))):
  match xs:
    case Nil{}:
      b
    case Con{+l, +rest}:
      +c = Rate.is_le(E.lead_rate(l), E.thirty())
      M.joined(c, calm_leads(List.append(&2, B.Lead, rest, ys)), M.left(c, calm_leads(rest), a), calm_append(rest, ys, M.right(c, calm_leads(rest), a), b))

def calm_keep(yes: Bool, +l: B.Lead, +rest: +List<B.Lead>, +a: M.Yes(Rate.is_le(E.lead_rate(l), E.thirty())), +b: M.Yes(calm_leads(rest))) ->
    M.Yes(calm_leads(B.keep(yes, l, rest))):
  match yes:
    case True{}:
      M.joined(Rate.is_le(E.lead_rate(l), E.thirty()), calm_leads(rest), a, b)
    case False{}:
      b

def calm_group(ls: +List<B.Lead>, +j: M.Item, +want: Bool, +ok: M.Yes(calm_leads(ls))) -> M.Yes(calm_leads(B.group(ls, j, want))):
  match ls:
    case Nil{}:
      {==}
    case Con{+l, +rest}:
      +c = Rate.is_le(E.lead_rate(l), E.thirty())
      calm_keep(Bool.not(Bool.xor(M.same_item(B.lead_item(l), j), want)), l, B.group(rest, j, want), M.left(c, calm_leads(rest), ok),
        calm_group(rest, j, want, M.right(c, calm_leads(rest), ok)))

def calm_grouped(+ls: +List<B.Lead>, +ok: M.Yes(calm_leads(ls))) -> M.Yes(calm_leads(B.grouped(ls))):
  +j = B.first_item(ls)
  calm_append(B.group(ls, j, True{}), B.group(ls, j, False{}), calm_group(ls, j, True{}, ok), calm_group(ls, j, False{}, ok))

def calm_join(+l: B.Led, +k: Nat, +rest: B.Leads, +h: M.Yes(calm_leads(E.lead_in(l) <> B.leads_of(rest)))) -> M.Yes(calm_leads(B.leads_of(B.join(l, k, rest)))):
  %Equal.sym(+List<B.Lead>, B.leads_of(B.join(l, k, rest)), E.lead_in(l) <> B.leads_of(rest), E.join_leads(l, k, rest)) : M.Yes(calm_leads(_))
  h

def calm_inlets(ins: +List<P.Inlet>, +ts: +List<B.Tile>, +k: Nat, +ok: M.Yes(modest(ins))) -> M.Yes(calm_leads(B.leads_of(B.leads(ins, ts, k)))):
  match ins:
    case Nil{}:
      {==}
    case Con{P.Inlet{+x, +y, +from, +item, +r}, +rest}:
      +s = B.find(ts, 0n, 4n+x, 4n+y)
      +en = B.entry_kind(s, from, r)
      +l = B.led(en, s, k, 4n+x, 4n+y, from, item, r)
      +c = Rate.is_le(r, E.thirty())
      calm_join(l, k, B.leads(rest, ts, B.next(l, k)),
        M.joined(Rate.is_le(E.lead_rate(E.lead_in(l)), E.thirty()), calm_leads(B.leads_of(B.leads(rest, ts, B.next(l, k)))),
          (%M.snd({item == B.lead_item(E.lead_in(l)) : M.Item}, {r == E.lead_rate(E.lead_in(l)) : Rate.Rate}, E.led_brings(en, s, k, 4n+x, 4n+y, from, item, r)) :
              M.Yes(Rate.is_le(_, E.thirty()));
            M.left(c, modest(rest), ok)),
          calm_inlets(rest, ts, B.next(l, k), M.right(c, modest(rest), ok))))

def rate_single(r: Rate.Rate, +ok: M.Yes(Rate.is_le(r, E.thirty()))) -> M.Yes(Nat.is_le(Rate.num(Rate.per_tick(r)), Rate.den(Rate.per_tick(r)))):
  match r:
    case Rate.Rate{+n, +p}:
      A.le_of_covers(n, 1n+Nat.add(p, Nat.mul(59n, 1n+p)),
        Calm.lin1([n, p], Calm.T{1n, Calm.V{0n}}, Calm.T{30n, Calm.P{Calm.K{1n}, Calm.V{1n}}}, Calm.V{0n},
          Calm.P{Calm.K{1n}, Calm.P{Calm.V{1n}, Calm.T{59n, Calm.P{Calm.K{1n}, Calm.V{1n}}}}}, {==},
          (%A.mul_comm(n, 1n) : I.covers(_, Nat.mul(30n, 1n+p)); A.covers_of_le(Nat.mul(n, 1n), Nat.mul(30n, 1n+p), ok))))

def calm_feeds(ls: +List<B.Lead>, +k: Nat, +ok: M.Yes(calm_leads(ls))) -> M.Yes(singly(B.feeds_of(ls, k))):
  match ls:
    case Nil{}:
      {==}
    case Con{B.Lead{+item, +entry, +at, +dir, +rate}, +rest}:
      +c = Rate.is_le(rate, E.thirty())
      M.joined(Nat.is_le(Rate.num(Rate.per_tick(rate)), Rate.den(Rate.per_tick(rate))), singly(B.feeds_of(rest, 1n+k)),
        rate_single(rate, M.left(c, calm_leads(rest), ok)), calm_feeds(rest, 1n+k, M.right(c, calm_leads(rest), ok)))

def modest_site(d: B.Design, +ok: M.Yes(modest(L.inlets(d)))) -> M.Yes(singly(site_feeds(B.site(d)))):
  match d:
    case B.Design{B.Layout{+w, +h, +tiles}, +ins, +outs, +grid}:
      +ts = B.shift(tiles)
      +ld = B.leads(ins, ts, B.tlen(ts))
      calm_feeds(B.grouped(B.leads_of(ld)), Nat.add(B.tlen(ts), Nat.add(B.tlen(B.extra_of(ld)), B.tlen(B.drain_extra(B.drains(outs, ts))))),
        calm_grouped(B.leads_of(ld), calm_inlets(ins, ts, B.tlen(ts), ok)))

def takes_modest(s: Maybe<&2, B.Spot>, +r: Rate.Rate, +ok: M.Yes(L.takes(s, r))) -> M.Yes(Rate.is_le(r, E.thirty())):
  match s:
    case None{}:
      Empty.absurd(M.Yes(Rate.is_le(r, E.thirty())), M.clash(ok))
    case Some{B.Spot{k, B.Tile{+b, x, y, rot, item, to, links}}}:
      Rate.trans(r, B.carries(b), E.thirty(), ok, E.carries_least(b))

def inlet_modest(s: Maybe<&2, B.Spot>, +b: B.Bounds, +x: Nat, +y: Nat, +from: Game.Rot, +item: M.Item, +r: Rate.Rate, +ok: M.Yes(B.inlet_at(s, b, x, y, from, item, r))) ->
    M.Yes(Rate.is_le(r, E.thirty())):
  match s:
    case None{}:
      Empty.absurd(M.Yes(Rate.is_le(r, E.thirty())), M.clash(ok))
    case Some{B.Spot{k, B.Tile{+blk, tx, ty, rot, set, to, links}}}:
      Rate.trans(r, B.carries(blk), E.thirty(),
        M.right(B.is_input(item), Rate.is_le(r, B.carries(blk)), M.right(B.looks_out(b, x, y, from), B.is_input(item) && Rate.is_le(r, B.carries(blk)),
          M.right(B.is_port(blk), B.looks_out(b, x, y, from) && (B.is_input(item) && Rate.is_le(r, B.carries(blk))), ok))), E.carries_least(blk))

def inlets_modest(ins: +List<P.Inlet>, +tiles: +List<B.Tile>, +b: B.Bounds, +ok: M.Yes(B.inlets_ok(ins, tiles, b))) -> M.Yes(modest(ins)):
  match ins:
    case Nil{}:
      {==}
    case Con{P.Inlet{+x, +y, +from, +item, +r}, +rest}:
      +c = B.inlet_at(B.find(tiles, 0n, x, y), b, x, y, from, item, r)
      M.joined(Rate.is_le(r, E.thirty()), modest(rest), inlet_modest(B.find(tiles, 0n, x, y), b, x, y, from, item, r, M.left(c, B.inlets_ok(rest, tiles, b), ok)),
        inlets_modest(rest, tiles, b, M.right(c, B.inlets_ok(rest, tiles, b), ok)))

def refit_modest(ins: +List<P.Inlet>, rs: +List<Rate.Rate>, +before: +List<P.Inlet>, +tiles: +List<B.Tile>, +q: Rate.Request,
  +own: M.Yes(modest(ins)), +ok: M.Yes(L.offer(ins, rs, before, tiles, q))) -> M.Yes(modest(L.refit(ins, rs))):
  match ins rs:
    case Nil{} _:
      {==}
    case Con{P.Inlet{+x, +y, +from, +item, +old}, +rest} Nil{}:
      own
    case Con{P.Inlet{+x, +y, +from, +item, +old}, +rest} Con{+r, +more}:
      +a = L.takes(B.find(tiles, 0n, x, y), r)
      +b = Rate.is_le(old, r) || Rate.is_le(L.use(q, item), P.total(P.Inlet{x, y, from, item, r} <> List.append(&2, P.Inlet, before, rest), item))
      +c = L.offer(rest, more, P.Inlet{x, y, from, item, old} <> before, tiles, q)
      M.joined(Rate.is_le(r, E.thirty()), modest(L.refit(rest, more)), takes_modest(B.find(tiles, 0n, x, y), r, M.left(a, b && c, ok)),
        refit_modest(rest, more, P.Inlet{x, y, from, item, old} <> before, tiles, q, M.right(Rate.is_le(old, E.thirty()), modest(rest), own),
          M.right(b, c, M.right(a, b && c, ok))))

def supplied_modest(d: B.Design, +rs: +List<Rate.Rate>, +q: Rate.Request, +own: M.Yes(modest(L.inlets(d))), +ok: M.Yes(L.offers(d, rs, q))) ->
    M.Yes(modest(L.inlets(L.supplied(d, rs)))):
  match d:
    case B.Design{+layout, +ins, +outs, +grid}:
      refit_modest(ins, rs, Nil{}, B.tiles_of(B.Design{layout, ins, outs, grid}), q, own, ok)

def legal_modest(d: B.Design, q: Rate.Request, +ok: M.Yes(B.legal(d, q))) -> M.Yes(modest(L.inlets(d))):
  match d q:
    case B.Design{B.Layout{+w, +h, +tiles}, +ins, +outs, +grid} Rate.Request{+wanted, +coal, +sand}:
      +b = B.bounds(tiles)
      +o4 = Rate.is_le(P.total(ins, M.Coal{}), coal) && (Rate.is_le(P.total(ins, M.Sand{}), sand) &&
        (B.minimal(B.inlets_of(ins, M.Coal{}), coal) && (B.minimal(B.inlets_of(ins, M.Sand{}), sand) &&
        (B.some_link(grid) && (P.distinct(grid) && B.all_nodes(grid, tiles))))))
      +o3 = B.outlets_ok(outs, tiles, b) && o4
      +o2 = B.inlets_ok(ins, tiles, b) && o3
      +o1 = B.some_outlet(outs) && o2
      +o0 = Nat.is_lt(0n, B.smelters(tiles)) && o1
      inlets_modest(ins, tiles, b, M.left(B.inlets_ok(ins, tiles, b), o3, M.right(B.some_outlet(outs), o2, M.right(Nat.is_lt(0n, B.smelters(tiles)), o1,
        M.right(B.box_ok(b), o0, M.right(B.placed(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}), B.box_ok(b) && o0, ok))))))

# ---- keeps_any gives keeps ----

def fast_eleven(r: Rate.Rate, b: Bool, +e: {B.fast(r) == b : Bool}) -> M.Yes(Bool.not(b) || Rate.is_le(eleven(), r)):
  match r b:
    case r False{}:
      {==}
    case Rate.Rate{+n, +p} True{}:
      %Equal.sym(Nat, Nat.mul(n, 1n), n, A.mul_one(n)) : M.Yes(Nat.is_le(Nat.mul(11n, 1n+p), _))
      A.lt_le(Nat.mul(11n, 1n+p), n, e)

# A supply may guarantee the rate it is connected for.
def suits_self(ins: +List<P.Inlet>) -> M.Yes(suits(ins, ins)):
  match ins:
    case Nil{}:
      {==}
    case Con{P.Inlet{x, y, from, item, +r}, +rest}:
      M.joined(Bool.not(B.fast(r)) || Rate.is_le(eleven(), r), suits(rest, rest), fast_eleven(r, B.fast(r), {==}), suits_self(rest))

def holds_keeps(+o: L.Order, +q: Rate.Request, +n: Nat, +d: B.Design, +l: B.Luck, +ok: M.Yes(modest(L.inlets(d))), h: holds(o, q, n, d, asked(d), l)) ->
    L.delivers(L.start(o, B.Job{d, M.Nominal{}, l}), q, n) & L.busy(L.start(o, B.Job{d, M.Float{}, l}), q, n):
  (a, b) = h
  (started(~B.silicon, ~(+x => +y => e => silicon_same(x, y, e)), o, d, M.Nominal{}, l, Rate.per_tick(T.wanted_of(q)), n, modest_site(d, ok), a),
    started(~(x => T.work_on(~B.Live, ~B.step, ~L.dial, x)), ~(+x => +y => e => work_same(x, y, e)), o, d, M.Float{}, l, Rate.per_tick(T.labour(T.wanted_of(q))), n, modest_site(d, ok), b))

# legal is used for one thing: no inlet of the design is written with a rate
# above what its block carries, which one item a tick could not bring.
law any_keeps:
  for +o: L.Order
  for +q: Rate.Request
  for +d: B.Design
  for +n: Nat
  for +ok: M.Yes(B.legal(d, M.split(q, Nat.sub(n, 1n))))
  for h: keeps_any(o, q, d, n)
  L.keeps(o, q, d, n)

def any_keeps(o, q, d, n, ok, h):
  +rs => +on => +l => holds_keeps(o, q, n, L.supplied(d, rs), l,
    supplied_modest(d, rs, M.split(q, Nat.sub(n, 1n)), legal_modest(d, M.split(q, Nat.sub(n, 1n)), ok), on),
    h(rs, rs, on, on, suits_self(L.inlets(L.supplied(d, rs))), l))

# ---- What the feeds bring at most ----

# The rates of the feeds of an item together, per tick.
def sum_of(fs: +List<B.Feed>, +i: M.Item) -> Rate.Rate:
  match fs:
    case Nil{}:
      E.none()
    case Con{+f, rest}:
      P.counted(E.is_for(f, i), E.rate_of_feed(f), sum_of(rest, i))

def part_in(same: Bool, +r: Rate.Rate, +g: Nat, +t: Rate.Rate, +more: Nat) -> Nat:
  match same:
    case True{}:
      Nat.add(Nat.mul(g, Rate.den(t)), Nat.mul(more, Rate.den(r)))
    case False{}:
      more

# The parts of items on their way, in units of the sum's denominator.
def parts_in(fs: +List<B.Feed>, ks: +List<Mark>, +i: M.Item) -> Nat:
  match fs ks:
    case Con{+f, +rest} Con{k, more}:
      part_in(E.is_for(f, i), E.rate_of_feed(f), part_of(k), sum_of(rest, i), parts_in(rest, more, i))
    case _ _:
      0n

def owed_most(full: Bool, +n: Nat, +p: Nat, +g: Nat, c: Bool, +e: {Nat.is_le(1n+p, Nat.add(n, g)) == c : Bool}) ->
    M.Yes(Nat.is_le(Nat.add(owed(full, Rate.Rate{n, p}, c, g), Nat.mul(M.ones(c), 1n+p)), Nat.add(g, n))):
  match full c:
    case True{} True{}:
      %A.add_comm(n, g) : M.Yes(Nat.is_le(1n+Nat.add(p, 0n), _))
      %Equal.sym(Nat, Nat.add(p, 0n), p, A.add_zero(p)) : M.Yes(Nat.is_le(1n+_, Nat.add(n, g)))
      e
    case True{} False{}:
      A.zero_le(Nat.add(g, n))
    case False{} True{}:
      %A.add_comm(n, g) : M.Yes(Nat.is_le(Nat.add(Nat.sub(Nat.add(n, g), 1n+p), 1n+Nat.add(p, 0n)), _))
      %Equal.sym(Nat, Nat.add(p, 0n), p, A.add_zero(p)) : M.Yes(Nat.is_le(Nat.add(Nat.sub(Nat.add(n, g), 1n+p), 1n+_), Nat.add(n, g)))
      %A.add_comm(1n+p, Nat.sub(Nat.add(n, g), 1n+p)) : M.Yes(Nat.is_le(_, Nat.add(n, g)))
      A.le_of_eq(Nat.add(1n+p, Nat.sub(Nat.add(n, g), 1n+p)), Nat.add(n, g), A.add_sub_of_le(1n+p, Nat.add(n, g), e))
    case False{} False{}:
      %A.add_comm(n, g) : M.Yes(Nat.is_le(Nat.add(Nat.add(n, g), 0n), _))
      A.le_of_eq(Nat.add(Nat.add(n, g), 0n), Nat.add(n, g), A.add_zero(Nat.add(n, g)))

# What an inlet brings in a tick and what is left on its way is no more than was on its way and its rate.
def turned_most(r: Rate.Rate, k: Mark, +w: Nat) ->
    M.Yes(Nat.is_le(Nat.add(turned(r, k, w), Nat.mul(M.ones(carry(r, k)), Rate.den(r))), Nat.add(part_of(k), Rate.num(r)))):
  match r k:
    case Rate.Rate{+n, +p} Mark{v, +g}:
      owed_most(is_five(w), n, p, g, Nat.is_le(1n+p, Nat.add(n, g)), {==})

# d, w: the denominators of a feed and of the rest. a, b: the parts after and before.
def weigh_two(+d: Nat, +w: Nat, +a: Nat, +c: Nat, +b: Nat, +n: Nat, +x: Nat, +j: Nat, +y: Nat, +m: Nat,
  +one: M.Yes(Nat.is_le(Nat.add(a, Nat.mul(c, d)), Nat.add(b, n))), +rest: M.Yes(Nat.is_le(Nat.add(x, Nat.mul(w, j)), Nat.add(y, m)))) ->
    I.covers(Nat.add(Nat.add(Nat.mul(a, w), Nat.mul(x, d)), Nat.mul(Nat.mul(d, w), Nat.add(c, j))),
      Nat.add(Nat.add(Nat.mul(b, w), Nat.mul(y, d)), Nat.add(Nat.mul(n, w), Nat.mul(m, d)))):
  +dw = Nat.mul(d, w)
  +h1 = {A.covers_of_le(Nat.mul(Nat.add(a, Nat.mul(c, d)), w), Nat.mul(Nat.add(b, n), w), A.mul_le_mul_r(Nat.add(a, Nat.mul(c, d)), Nat.add(b, n), w, one)) :
    I.covers(Nat.mul(Nat.add(a, Nat.mul(c, d)), w), Nat.mul(Nat.add(b, n), w))}
  +h2 = {A.covers_of_le(Nat.mul(Nat.add(x, Nat.mul(w, j)), d), Nat.mul(Nat.add(y, m), d), A.mul_le_mul_r(Nat.add(x, Nat.mul(w, j)), Nat.add(y, m), d, rest)) :
    I.covers(Nat.mul(Nat.add(x, Nat.mul(w, j)), d), Nat.mul(Nat.add(y, m), d))}
  +e1 = {(%A.mul_comm(c, dw) : {Nat.mul(Nat.mul(c, d), w) == _ : Nat}; A.mul_assoc(c, d, w)) : {Nat.mul(Nat.mul(c, d), w) == Nat.mul(dw, c) : Nat}}
  +e2 = {(%A.mul_comm(d, Nat.mul(w, j)) : {_ == Nat.mul(dw, j) : Nat}; Equal.sym(Nat, Nat.mul(dw, j), Nat.mul(d, Nat.mul(w, j)), A.mul_assoc(d, w, j))) :
    {Nat.mul(Nat.mul(w, j), d) == Nat.mul(dw, j) : Nat}}
  +k1 = {(%e1 : I.covers(Nat.add(Nat.mul(a, w), _), Nat.add(Nat.mul(b, w), Nat.mul(n, w)));
    %A.add_mul(a, Nat.mul(c, d), w) : I.covers(_, Nat.add(Nat.mul(b, w), Nat.mul(n, w)));
    %A.add_mul(b, n, w) : I.covers(Nat.mul(Nat.add(a, Nat.mul(c, d)), w), _); h1) :
      I.covers(Nat.add(Nat.mul(a, w), Nat.mul(dw, c)), Nat.add(Nat.mul(b, w), Nat.mul(n, w)))}
  +k2 = {(%e2 : I.covers(Nat.add(Nat.mul(x, d), _), Nat.add(Nat.mul(y, d), Nat.mul(m, d)));
    %A.add_mul(x, Nat.mul(w, j), d) : I.covers(_, Nat.add(Nat.mul(y, d), Nat.mul(m, d)));
    %A.add_mul(y, m, d) : I.covers(Nat.mul(Nat.add(x, Nat.mul(w, j)), d), _); h2) :
      I.covers(Nat.add(Nat.mul(x, d), Nat.mul(dw, j)), Nat.add(Nat.mul(y, d), Nat.mul(m, d)))}
  %Equal.sym(Nat, Nat.mul(dw, Nat.add(c, j)), Nat.add(Nat.mul(dw, c), Nat.mul(dw, j)), A.mul_add(dw, c, j)) :
    I.covers(Nat.add(Nat.add(Nat.mul(a, w), Nat.mul(x, d)), _), Nat.add(Nat.add(Nat.mul(b, w), Nat.mul(y, d)), Nat.add(Nat.mul(n, w), Nat.mul(m, d))))
  Calm.lin1([Nat.mul(a, w), Nat.mul(dw, c), Nat.mul(b, w), Nat.mul(n, w), Nat.mul(x, d), Nat.mul(dw, j), Nat.mul(y, d), Nat.mul(m, d)],
    Calm.P{Calm.P{Calm.V{0n}, Calm.V{1n}}, Calm.P{Calm.V{4n}, Calm.V{5n}}}, Calm.P{Calm.P{Calm.V{2n}, Calm.V{3n}}, Calm.P{Calm.V{6n}, Calm.V{7n}}},
    Calm.P{Calm.P{Calm.V{0n}, Calm.V{4n}}, Calm.P{Calm.V{1n}, Calm.V{5n}}}, Calm.P{Calm.P{Calm.V{2n}, Calm.V{6n}}, Calm.P{Calm.V{3n}, Calm.V{7n}}}, {==},
    I.combine(Nat.add(Nat.mul(a, w), Nat.mul(dw, c)), Nat.add(Nat.mul(b, w), Nat.mul(n, w)), Nat.add(Nat.mul(x, d), Nat.mul(dw, j)), Nat.add(Nat.mul(y, d), Nat.mul(m, d)), k1, k2))

def turn_step(same: Bool, r: Rate.Rate, t: Rate.Rate, +a: Nat, +c: Nat, +b: Nat, +x: Nat, +j: Nat, +y: Nat,
  +one: M.Yes(Nat.is_le(Nat.add(a, Nat.mul(c, Rate.den(r))), Nat.add(b, Rate.num(r)))),
  +rest: M.Yes(Nat.is_le(Nat.add(x, Nat.mul(Rate.den(t), j)), Nat.add(y, Rate.num(t))))) ->
    M.Yes(Nat.is_le(Nat.add(part_in(same, r, a, t, x), Nat.mul(Rate.den(P.counted(same, r, t)), Nat.add(E.when(same, c), j))),
      Nat.add(part_in(same, r, b, t, y), Rate.num(P.counted(same, r, t))))):
  match same r t:
    case False{} r t:
      rest
    case True{} Rate.Rate{+n, +p} Rate.Rate{+m, +q}:
      A.le_of_covers(Nat.add(Nat.add(Nat.mul(a, 1n+q), Nat.mul(x, 1n+p)), Nat.mul(Nat.mul(1n+p, 1n+q), Nat.add(c, j))),
        Nat.add(Nat.add(Nat.mul(b, 1n+q), Nat.mul(y, 1n+p)), Nat.add(Nat.mul(n, 1n+q), Nat.mul(m, 1n+p))),
        weigh_two(1n+p, 1n+q, a, c, b, n, x, j, y, m, one, rest))

def turn_all(fs: +List<B.Feed>, ks: +List<Mark>, js: +List<Mark>, +i: M.Item, +ok: Turned(fs, ks, js)) ->
    M.Yes(Nat.is_le(Nat.add(parts_in(fs, js, i), Nat.mul(Rate.den(sum_of(fs, i)), E.income(loaded(fs, carries(fs, ks)), i))),
      Nat.add(parts_in(fs, ks, i), Rate.num(sum_of(fs, i))))):
  match fs ks js:
    case Nil{} Nil{} Nil{}:
      {==}
    case Con{B.Feed{+entry, +dir, +back, +item, +rate}, +rest} Con{+k, +more} Con{+j, +others}:
      (+e, +next) = ok
      +c = M.ones(carry(rate, k))
      turn_step(M.same_item(item, i), rate, sum_of(rest, i), part_of(j), c, part_of(k), parts_in(rest, others, i),
        E.income(loaded(rest, carries(rest, more)), i), parts_in(rest, more, i),
        (%Equal.sym(Nat, part_of(j), turned(rate, k, whole_of(j)), e) : M.Yes(Nat.is_le(Nat.add(_, Nat.mul(c, Rate.den(rate))), Nat.add(part_of(k), Rate.num(rate))));
         turned_most(rate, k, whole_of(j))),
        turn_all(rest, more, others, i, next))
    case Nil{} Nil{} Con{j, others}:
      Empty.absurd(M.Yes(Nat.is_le(Nat.add(0n, 0n), 0n)), ok)
    case Nil{} Con{k, more} js2:
      Empty.absurd(M.Yes(Nat.is_le(Nat.add(parts_in(Nil{}, js2, i), 0n), 0n)), ok)
    case Con{+f, +rest} Nil{} js2:
      Empty.absurd(M.Yes(Nat.is_le(Nat.add(parts_in(f <> rest, js2, i), Nat.mul(Rate.den(sum_of(f <> rest, i)), E.income(loaded(f <> rest, Nil{}), i))),
        Nat.add(0n, Rate.num(sum_of(f <> rest, i))))), ok)
    case Con{+f, +rest} Con{+k, +more} Nil{}:
      Empty.absurd(M.Yes(Nat.is_le(Nat.add(0n, Nat.mul(Rate.den(sum_of(f <> rest, i)), E.income(loaded(f <> rest, carries(f <> rest, k <> more)), i))),
        Nat.add(parts_in(f <> rest, k <> more, i), Rate.num(sum_of(f <> rest, i))))), ok)

def loaded_units(fs: +List<B.Feed>, bs: +List<Bool>, +i: M.Item) -> M.Yes(E.in_units(loaded(fs, bs), i, 1n)):
  match fs:
    case Nil{}:
      {==}
    case Con{B.Feed{entry, dir, back, +item, rate}, +rest}:
      +b = tail_bool(bs)
      M.joined(Bool.not(M.same_item(item, i)) || True{}, E.in_units(loaded(rest, b), i, 1n), E.or_right(Bool.not(M.same_item(item, i)), True{}, {==}),
        loaded_units(rest, b, i))

def loaded_saves(fs: +List<B.Feed>, +bs: +List<Bool>, +ls: +List<Nat>, +i: M.Item) -> {E.savings(loaded(fs, bs), ls, i) == E.savings(fs, ls, i) : Nat}:
  match fs:
    case Nil{}:
      {==}
    case Con{B.Feed{entry, dir, back, +item, rate}, +rest}:
      Equal.cong(Nat, Nat, z => Nat.add(E.when(M.same_item(item, i), P.head0(ls)), z), E.savings(loaded(rest, tail_bool(bs)), P.tail0(ls), i),
        E.savings(rest, P.tail0(ls), i), loaded_saves(rest, tail_bool(bs), P.tail0(ls), i))

def levels_alike(s: B.State) -> {E.levels_of(s) == levels_of(s) : +List<Nat>}:
  match s:
    case B.State{cells, order, levels, clock, warm, fault}:
      {==}

def levels_ticked(m: B.Plant, r: B.After) -> {E.levels_after(r) == levels_of(B.live_state(B.after(m, r))) : +List<Nat>}:
  match r:
    case B.After{B.State{cells, order, levels, clock, warm, fault}, report}:
      {==}

def intake_same(~item: M.Item, +x: B.Live, +y: B.Live, h: Alike(x, y)) -> {E.intake(x, item) == E.intake(y, item) : Nat}:
  (a, b) = h
  (r, c) = b
  Equal.cong(M.Report, Nat, z => E.takes_of(z, item), B.report(x), B.report(y), r)

# One tick of arrivals: what is taken and what then waits.
def haul_draws(+parts: +List<B.Part>, +fs: +List<B.Feed>, +bs: +List<Bool>, +s: B.State, +item: M.Item, +real: M.Yes(E.is_coal_or_sand(item)),
  +ls: +List<Nat>, +l: {levels_of(after(B.Plant{parts, fs}, Haul{bs}, s)) == ls : +List<Nat>}, +us: +List<Nat>, +e: {levels_of(s) == us : +List<Nat>}) ->
    M.Yes(Nat.is_le(Nat.add(E.intake(fed(B.Plant{parts, fs}, Haul{bs}, s), item), E.savings(fs, ls, item)),
      Nat.add(E.income(loaded(fs, bs), item), E.savings(fs, us, item)))):
  +gs = loaded(fs, bs)
  +m = {B.Plant{parts, gs} : B.Plant}
  +r = B.tick(m, s)
  +x = E.takes_of(B.report_of(r), item)
  %e : M.Yes(Nat.is_le(Nat.add(x, E.savings(fs, ls, item)), Nat.add(E.income(gs, item), E.savings(fs, _, item))))
  %levels_alike(s) : M.Yes(Nat.is_le(Nat.add(x, E.savings(fs, ls, item)), Nat.add(E.income(gs, item), E.savings(fs, _, item))))
  %loaded_saves(fs, bs, E.levels_of(s), item) : M.Yes(Nat.is_le(Nat.add(x, E.savings(fs, ls, item)), Nat.add(E.income(gs, item), _)))
  %l : M.Yes(Nat.is_le(Nat.add(x, E.savings(fs, _, item)), Nat.add(E.income(gs, item), E.savings(gs, E.levels_of(s), item))))
  %levels_ticked(m, r) : M.Yes(Nat.is_le(Nat.add(x, E.savings(fs, _, item)), Nat.add(E.income(gs, item), E.savings(gs, E.levels_of(s), item))))
  %loaded_saves(fs, bs, E.levels_after(r), item) : M.Yes(Nat.is_le(Nat.add(x, _), Nat.add(E.income(gs, item), E.savings(gs, E.levels_of(s), item))))
  %A.add_zero(x) : M.Yes(Nat.is_le(Nat.add(_, E.savings(gs, E.levels_after(r), item)), Nat.add(E.income(gs, item), E.savings(gs, E.levels_of(s), item))))
  E.ticked(parts, gs, s, item, 1n, real, loaded_units(fs, bs, item))

# What waits and what is on its way, in the units of the sum.
def stock(+fs: +List<B.Feed>, +ks: +List<Mark>, +i: M.Item) -> Nat:
  Nat.add(parts_in(fs, ks, i), Nat.mul(Rate.den(sum_of(fs, i)), E.savings(fs, low(ks), i)))

def Draws(~out: B.Live -> Nat, +r: Rate.Rate, +x: B.Live, +t: Nat, +c: Nat) -> Data:
  I.covers(Nat.mul(Rate.den(r), C.made(~B.Live, ~B.step, ~out, t, x)), Nat.add(Nat.mul(Rate.num(r), t), c))

# d: units, x: taken now, y: later, a: arrived, u, v: waiting before and after, p, q: on the way before and after.
def draw_sum(+d: Nat, +x: Nat, +y: Nat, +a: Nat, +u: Nat, +v: Nat, +p: Nat, +q: Nat, +n: Nat, +t: Nat,
  +now: M.Yes(Nat.is_le(Nat.add(x, v), Nat.add(a, u))), +way: M.Yes(Nat.is_le(Nat.add(q, Nat.mul(d, a)), Nat.add(p, n))),
  +more: I.covers(Nat.mul(d, y), Nat.add(Nat.mul(n, t), Nat.add(q, Nat.mul(d, v))))) ->
    I.covers(Nat.mul(d, Nat.add(x, y)), Nat.add(Nat.mul(n, 1n+t), Nat.add(p, Nat.mul(d, u)))):
  +h = {(%A.mul_add(d, x, v) : I.covers(_, Nat.add(Nat.mul(d, a), Nat.mul(d, u)));
    %A.mul_add(d, a, u) : I.covers(Nat.mul(d, Nat.add(x, v)), _);
    A.covers_of_le(Nat.mul(d, Nat.add(x, v)), Nat.mul(d, Nat.add(a, u)), A.mul_le_mul_l(d, Nat.add(x, v), Nat.add(a, u), now))) :
      I.covers(Nat.add(Nat.mul(d, x), Nat.mul(d, v)), Nat.add(Nat.mul(d, a), Nat.mul(d, u)))}
  +g = {A.covers_of_le(Nat.add(q, Nat.mul(d, a)), Nat.add(p, n), way) : I.covers(Nat.add(q, Nat.mul(d, a)), Nat.add(p, n))}
  +hg = {I.combine(Nat.add(Nat.mul(d, x), Nat.mul(d, v)), Nat.add(Nat.mul(d, a), Nat.mul(d, u)), Nat.add(q, Nat.mul(d, a)), Nat.add(p, n), h, g) :
    I.covers(Nat.add(Nat.add(Nat.mul(d, x), Nat.mul(d, v)), Nat.add(q, Nat.mul(d, a))), Nat.add(Nat.add(Nat.mul(d, a), Nat.mul(d, u)), Nat.add(p, n)))}
  +all = I.combine(Nat.add(Nat.add(Nat.mul(d, x), Nat.mul(d, v)), Nat.add(q, Nat.mul(d, a))), Nat.add(Nat.add(Nat.mul(d, a), Nat.mul(d, u)), Nat.add(p, n)),
    Nat.mul(d, y), Nat.add(Nat.mul(n, t), Nat.add(q, Nat.mul(d, v))), hg, more)
  %Equal.sym(Nat, Nat.mul(d, Nat.add(x, y)), Nat.add(Nat.mul(d, x), Nat.mul(d, y)), A.mul_add(d, x, y)) :
    I.covers(_, Nat.add(Nat.mul(n, 1n+t), Nat.add(p, Nat.mul(d, u))))
  %Equal.sym(Nat, Nat.mul(n, 1n+t), Nat.add(n, Nat.mul(n, t)), A.mul_succ(n, t)) :
    I.covers(Nat.add(Nat.mul(d, x), Nat.mul(d, y)), Nat.add(_, Nat.add(p, Nat.mul(d, u))))
  Calm.lin1([Nat.mul(d, x), Nat.mul(d, v), q, Nat.mul(d, a), Nat.mul(d, u), p, n, Nat.mul(d, y), Nat.mul(n, t)],
    Calm.P{Calm.P{Calm.P{Calm.V{0n}, Calm.V{1n}}, Calm.P{Calm.V{2n}, Calm.V{3n}}}, Calm.V{7n}},
    Calm.P{Calm.P{Calm.P{Calm.V{3n}, Calm.V{4n}}, Calm.P{Calm.V{5n}, Calm.V{6n}}}, Calm.P{Calm.V{8n}, Calm.P{Calm.V{2n}, Calm.V{1n}}}},
    Calm.P{Calm.V{0n}, Calm.V{7n}}, Calm.P{Calm.P{Calm.V{6n}, Calm.V{8n}}, Calm.P{Calm.V{5n}, Calm.V{4n}}}, {==}, all)

def Later(~item: M.Item, +parts: +List<B.Part>, +fs: +List<B.Feed>, +t: Nat) -> Type:
  @+js:+List<Mark> -> @+s2:B.State -> {levels_of(s2) == low(js) : +List<Nat>} -> Marked(fs, js) ->
    Draws(~(x => E.intake(x, item)), sum_of(fs, item), B.Live{B.Plant{parts, fs}, leveled(s2, up(fs, js))}, t, stock(fs, js, item))

def draws_at(~item: M.Item, +parts: +List<B.Part>, +fs: +List<B.Feed>, +ks: +List<Mark>, +s: B.State, +t: Nat, +real: M.Yes(E.is_coal_or_sand(item)),
  +e: {levels_of(s) == low(ks) : +List<Nat>}, +js: +List<Mark>, +by: NextBy(parts, fs, ks, s, js), more: Later(~item, parts, fs, t)) ->
    Draws(~(x => E.intake(x, item)), sum_of(fs, item), B.Live{B.Plant{parts, fs}, leveled(s, up(fs, ks))}, 1n+t, stock(fs, ks, item)):
  (+mk, n1) = by
  (+tn, n2) = n1
  (+st, n3) = n2
  (+l, +al) = n3
  +m = {B.Plant{parts, fs} : B.Plant}
  +x = {B.Live{m, leveled(s, up(fs, ks))} : B.Live}
  +h = {Haul{carries(fs, ks)} : Haul}
  +r = sum_of(fs, item)
  +n = after(m, h, s)
  +y = C.made(~B.Live, ~B.step, ~(x => E.intake(x, item)), t, B.Live{m, leveled(n, up(fs, js))})
  %Equal.sym(B.Live, B.step(x), B.Live{m, leveled(n, up(fs, js))}, st) :
    I.covers(Nat.mul(Rate.den(r), Nat.add(E.intake(x, item), C.made(~B.Live, ~B.step, ~(x => E.intake(x, item)), t, _))), Nat.add(Nat.mul(Rate.num(r), 1n+t), stock(fs, ks, item)))
  %Equal.sym(Nat, E.intake(x, item), E.intake(fed(m, h, s), item), intake_same(~item, x, fed(m, h, s), al)) :
    I.covers(Nat.mul(Rate.den(r), Nat.add(_, y)), Nat.add(Nat.mul(Rate.num(r), 1n+t), stock(fs, ks, item)))
  draw_sum(Rate.den(r), E.intake(fed(m, h, s), item), y, E.income(loaded(fs, carries(fs, ks)), item), E.savings(fs, low(ks), item), E.savings(fs, low(js), item),
    parts_in(fs, ks, item), parts_in(fs, js, item), Rate.num(r), t,
    haul_draws(parts, fs, carries(fs, ks), s, item, real, low(js), l, low(ks), e), turn_all(fs, ks, js, item, tn), more(js, n, l, mk))

def draws_go(~item: M.Item, +parts: +List<B.Part>, +fs: +List<B.Feed>, +ks: +List<Mark>, +s: B.State, +t: Nat, +real: M.Yes(E.is_coal_or_sand(item)),
  +e: {levels_of(s) == low(ks) : +List<Nat>}, n: Next(parts, fs, ks, s), more: Later(~item, parts, fs, t)) ->
    Draws(~(x => E.intake(x, item)), sum_of(fs, item), B.Live{B.Plant{parts, fs}, leveled(s, up(fs, ks))}, 1n+t, stock(fs, ks, item)):
  (+js, by) = n
  draws_at(~item, parts, fs, ks, s, t, real, e, js, by, more)

def draws_all(~item: M.Item, t: Nat, +parts: +List<B.Part>, +fs: +List<B.Feed>, +ks: +List<Mark>, +s: B.State, +real: M.Yes(E.is_coal_or_sand(item)),
  +e: {levels_of(s) == low(ks) : +List<Nat>}, +ok: Marked(fs, ks)) ->
    Draws(~(x => E.intake(x, item)), sum_of(fs, item), B.Live{B.Plant{parts, fs}, leveled(s, up(fs, ks))}, t, stock(fs, ks, item)):
  match t:
    case 0n:
      %Equal.sym(Nat, Nat.mul(Rate.den(sum_of(fs, item)), 0n), 0n, A.mul_zero(Rate.den(sum_of(fs, item)))) :
        I.covers(_, Nat.add(Nat.mul(Rate.num(sum_of(fs, item)), 0n), stock(fs, ks, item)))
      Unit{}
    case 1n++p:
      draws_go(~item, parts, fs, ks, s, p, real, e, next_same(parts, fs, ks, s, e, tick_same(parts, fs, ks, ok, s)), +js => +s2 => +e2 => +ok2 => draws_all(~item, p, parts, fs, js, s2, real, e2, ok2))

# ---- The sum is the inlets' total ----

def add_swap(r: Rate.Rate, t: Rate.Rate) -> {Rate.add(r, t) == Rate.add(t, r) : Rate.Rate}:
  match r t:
    case Rate.Rate{+n, +p} Rate.Rate{+m, +q}:
      %A.add_comm(Nat.mul(n, 1n+q), Nat.mul(m, 1n+p)) : {Rate.Rate{Nat.add(Nat.mul(n, 1n+q), Nat.mul(m, 1n+p)), Nat.add(q, Nat.mul(p, 1n+q))} ==
        Rate.Rate{_, Nat.add(p, Nat.mul(q, 1n+p))} : Rate.Rate}
      %A.succ_inj(Nat.add(q, Nat.mul(p, 1n+q)), Nat.add(p, Nat.mul(q, 1n+p)), A.mul_comm(1n+p, 1n+q)) :
        {Rate.Rate{Nat.add(Nat.mul(n, 1n+q), Nat.mul(m, 1n+p)), Nat.add(q, Nat.mul(p, 1n+q))} == Rate.Rate{Nat.add(Nat.mul(n, 1n+q), Nat.mul(m, 1n+p)), _} : Rate.Rate}
      {==}

def mul_swap(+a: Nat, +b: Nat, +c: Nat) -> {Nat.mul(Nat.mul(a, b), c) == Nat.mul(Nat.mul(a, c), b) : Nat}:
  %Equal.sym(Nat, Nat.mul(Nat.mul(a, b), c), Nat.mul(a, Nat.mul(b, c)), A.mul_assoc(a, b, c)) : {_ == Nat.mul(Nat.mul(a, c), b) : Nat}
  %A.mul_comm(c, b) : {Nat.mul(a, _) == Nat.mul(Nat.mul(a, c), b) : Nat}
  Equal.sym(Nat, Nat.mul(Nat.mul(a, c), b), Nat.mul(a, Nat.mul(c, b)), A.mul_assoc(a, c, b))

# x / d + y / e + z / f, added from either side.
def three_tops(+x: Nat, +y: Nat, +z: Nat, +d: Nat, +e: Nat, +f: Nat) ->
    {Nat.add(Nat.mul(Nat.add(Nat.mul(x, e), Nat.mul(y, d)), f), Nat.mul(z, Nat.mul(d, e))) ==
      Nat.add(Nat.mul(x, Nat.mul(e, f)), Nat.mul(Nat.add(Nat.mul(y, f), Nat.mul(z, e)), d)) : Nat}:
  +a = Nat.mul(x, Nat.mul(e, f))
  +b = Nat.mul(Nat.mul(y, f), d)
  +c = Nat.mul(Nat.mul(z, e), d)
  %Equal.sym(Nat, Nat.mul(Nat.add(Nat.mul(y, f), Nat.mul(z, e)), d), Nat.add(b, c), A.add_mul(Nat.mul(y, f), Nat.mul(z, e), d)) :
    {Nat.add(Nat.mul(Nat.add(Nat.mul(x, e), Nat.mul(y, d)), f), Nat.mul(z, Nat.mul(d, e))) == Nat.add(a, _) : Nat}
  %Equal.sym(Nat, Nat.mul(Nat.add(Nat.mul(x, e), Nat.mul(y, d)), f), Nat.add(Nat.mul(Nat.mul(x, e), f), Nat.mul(Nat.mul(y, d), f)), A.add_mul(Nat.mul(x, e), Nat.mul(y, d), f)) :
    {Nat.add(_, Nat.mul(z, Nat.mul(d, e))) == Nat.add(a, Nat.add(b, c)) : Nat}
  %Equal.sym(Nat, Nat.mul(Nat.mul(x, e), f), a, A.mul_assoc(x, e, f)) : {Nat.add(Nat.add(_, Nat.mul(Nat.mul(y, d), f)), Nat.mul(z, Nat.mul(d, e))) == Nat.add(a, Nat.add(b, c)) : Nat}
  %mul_swap(y, f, d) : {Nat.add(Nat.add(a, _), Nat.mul(z, Nat.mul(d, e))) == Nat.add(a, Nat.add(b, c)) : Nat}
  %A.mul_comm(e, d) : {Nat.add(Nat.add(a, b), Nat.mul(z, _)) == Nat.add(a, Nat.add(b, c)) : Nat}
  %A.mul_assoc(z, e, d) : {Nat.add(Nat.add(a, b), _) == Nat.add(a, Nat.add(b, c)) : Nat}
  A.add_assoc(a, b, c)

def add_group(r: Rate.Rate, s: Rate.Rate, t: Rate.Rate) -> {Rate.add(Rate.add(r, s), t) == Rate.add(r, Rate.add(s, t)) : Rate.Rate}:
  match r s t:
    case Rate.Rate{+n, +p} Rate.Rate{+m, +q} Rate.Rate{+k, +o}:
      +top = Nat.add(Nat.mul(n, 1n+Nat.add(o, Nat.mul(q, 1n+o))), Nat.mul(Nat.add(Nat.mul(m, 1n+o), Nat.mul(k, 1n+q)), 1n+p))
      +pq = Nat.add(q, Nat.mul(p, 1n+q))
      +qo = Nat.add(o, Nat.mul(q, 1n+o))
      %Equal.sym(Nat, Nat.add(Nat.mul(Nat.add(Nat.mul(n, 1n+q), Nat.mul(m, 1n+p)), 1n+o), Nat.mul(k, 1n+pq)), top, three_tops(n, m, k, 1n+p, 1n+q, 1n+o)) :
        {Rate.Rate{_, Nat.add(o, Nat.mul(pq, 1n+o))} == Rate.Rate{top, Nat.add(qo, Nat.mul(p, 1n+qo))} : Rate.Rate}
      %A.succ_inj(Nat.add(o, Nat.mul(pq, 1n+o)), Nat.add(qo, Nat.mul(p, 1n+qo)), A.mul_assoc(1n+p, 1n+q, 1n+o)) :
        {Rate.Rate{top, Nat.add(o, Nat.mul(pq, 1n+o))} == Rate.Rate{top, _} : Rate.Rate}
      {==}

def lead_sum(ls: +List<B.Lead>, +i: M.Item) -> Rate.Rate:
  match ls:
    case Nil{}:
      E.none()
    case Con{+l, rest}:
      P.counted(M.same_item(B.lead_item(l), i), Rate.per_tick(E.lead_rate(l)), lead_sum(rest, i))

def feeds_sum(ls: +List<B.Lead>, +k: Nat, +i: M.Item) -> {sum_of(B.feeds_of(ls, k), i) == lead_sum(ls, i) : Rate.Rate}:
  match ls:
    case Nil{}:
      {==}
    case Con{B.Lead{+item, entry, at, dir, +rate}, +rest}:
      Equal.cong(Rate.Rate, Rate.Rate, z => P.counted(M.same_item(item, i), Rate.per_tick(rate), z), sum_of(B.feeds_of(rest, 1n+k), i), lead_sum(rest, i), feeds_sum(rest, 1n+k, i))

def counted_group(same: Bool, +r: Rate.Rate, +s: Rate.Rate, +t: Rate.Rate) -> {P.counted(same, r, Rate.add(s, t)) == Rate.add(P.counted(same, r, s), t) : Rate.Rate}:
  match same:
    case True{}:
      Equal.sym(Rate.Rate, Rate.add(Rate.add(r, s), t), Rate.add(r, Rate.add(s, t)), add_group(r, s, t))
    case False{}:
      {==}

def counted_later(same: Bool, +r: Rate.Rate, +s: Rate.Rate, +t: Rate.Rate) -> {P.counted(same, r, Rate.add(s, t)) == Rate.add(s, P.counted(same, r, t)) : Rate.Rate}:
  match same:
    case True{}:
      %add_group(s, r, t) : {Rate.add(r, Rate.add(s, t)) == _ : Rate.Rate}
      %add_swap(r, s) : {Rate.add(r, Rate.add(s, t)) == Rate.add(_, t) : Rate.Rate}
      Equal.sym(Rate.Rate, Rate.add(Rate.add(r, s), t), Rate.add(r, Rate.add(s, t)), add_group(r, s, t))
    case False{}:
      {==}

def sum_append(xs: +List<B.Lead>, +ys: +List<B.Lead>, +i: M.Item) -> {lead_sum(List.append(&2, B.Lead, xs, ys), i) == Rate.add(lead_sum(xs, i), lead_sum(ys, i)) : Rate.Rate}:
  match xs:
    case Nil{}:
      Equal.sym(Rate.Rate, Rate.add(E.none(), lead_sum(ys, i)), lead_sum(ys, i), E.none_add(lead_sum(ys, i)))
    case Con{+l, +rest}:
      +b = M.same_item(B.lead_item(l), i)
      +r = Rate.per_tick(E.lead_rate(l))
      %counted_group(b, r, lead_sum(rest, i), lead_sum(ys, i)) : {P.counted(b, r, lead_sum(List.append(&2, B.Lead, rest, ys), i)) == _ : Rate.Rate}
      Equal.cong(Rate.Rate, Rate.Rate, z => P.counted(b, r, z), lead_sum(List.append(&2, B.Lead, rest, ys), i), Rate.add(lead_sum(rest, i), lead_sum(ys, i)), sum_append(rest, ys, i))

def sum_split(same: Bool, +a: +List<B.Lead>, +b: +List<B.Lead>, +l: B.Lead, +i: M.Item, +n: Rate.Rate, +e: {Rate.add(lead_sum(a, i), lead_sum(b, i)) == n : Rate.Rate}) ->
    {Rate.add(lead_sum(B.keep(Bool.not(Bool.xor(same, True{})), l, a), i), lead_sum(B.keep(Bool.not(Bool.xor(same, False{})), l, b), i)) ==
      P.counted(M.same_item(B.lead_item(l), i), Rate.per_tick(E.lead_rate(l)), n) : Rate.Rate}:
  match same:
    case True{}:
      %e : {Rate.add(P.counted(M.same_item(B.lead_item(l), i), Rate.per_tick(E.lead_rate(l)), lead_sum(a, i)), lead_sum(b, i)) == P.counted(M.same_item(B.lead_item(l), i), Rate.per_tick(E.lead_rate(l)), _) : Rate.Rate}
      Equal.sym(Rate.Rate, P.counted(M.same_item(B.lead_item(l), i), Rate.per_tick(E.lead_rate(l)), Rate.add(lead_sum(a, i), lead_sum(b, i))),
        Rate.add(P.counted(M.same_item(B.lead_item(l), i), Rate.per_tick(E.lead_rate(l)), lead_sum(a, i)), lead_sum(b, i)),
        counted_group(M.same_item(B.lead_item(l), i), Rate.per_tick(E.lead_rate(l)), lead_sum(a, i), lead_sum(b, i)))
    case False{}:
      %e : {Rate.add(lead_sum(a, i), P.counted(M.same_item(B.lead_item(l), i), Rate.per_tick(E.lead_rate(l)), lead_sum(b, i))) == P.counted(M.same_item(B.lead_item(l), i), Rate.per_tick(E.lead_rate(l)), _) : Rate.Rate}
      Equal.sym(Rate.Rate, P.counted(M.same_item(B.lead_item(l), i), Rate.per_tick(E.lead_rate(l)), Rate.add(lead_sum(a, i), lead_sum(b, i))),
        Rate.add(lead_sum(a, i), P.counted(M.same_item(B.lead_item(l), i), Rate.per_tick(E.lead_rate(l)), lead_sum(b, i))),
        counted_later(M.same_item(B.lead_item(l), i), Rate.per_tick(E.lead_rate(l)), lead_sum(a, i), lead_sum(b, i)))

def groups_sum(ls: +List<B.Lead>, +j: M.Item, +i: M.Item) -> {Rate.add(lead_sum(B.group(ls, j, True{}), i), lead_sum(B.group(ls, j, False{}), i)) == lead_sum(ls, i) : Rate.Rate}:
  match ls:
    case Nil{}:
      {==}
    case Con{+l, +rest}:
      sum_split(M.same_item(B.lead_item(l), j), B.group(rest, j, True{}), B.group(rest, j, False{}), l, i, lead_sum(rest, i), groups_sum(rest, j, i))

def grouped_sum(+ls: +List<B.Lead>, +i: M.Item) -> {lead_sum(B.grouped(ls), i) == lead_sum(ls, i) : Rate.Rate}:
  +j = B.first_item(ls)
  Equal.trans(Rate.Rate, lead_sum(B.grouped(ls), i), Rate.add(lead_sum(B.group(ls, j, True{}), i), lead_sum(B.group(ls, j, False{}), i)), lead_sum(ls, i),
    sum_append(B.group(ls, j, True{}), B.group(ls, j, False{}), i), groups_sum(ls, j, i))

def tick_total(ins: +List<P.Inlet>, +i: M.Item) -> Rate.Rate:
  match ins:
    case Nil{}:
      E.none()
    case Con{P.Inlet{x, y, from, item, rate}, rest}:
      P.counted(M.same_item(item, i), Rate.per_tick(rate), tick_total(rest, i))

def inlets_sum(ins: +List<P.Inlet>, +ts: +List<B.Tile>, +k: Nat, +i: M.Item) -> {lead_sum(B.leads_of(B.leads(ins, ts, k)), i) == tick_total(ins, i) : Rate.Rate}:
  match ins:
    case Nil{}:
      {==}
    case Con{P.Inlet{+x, +y, +from, +item, +r}, +rest}:
      +s = B.find(ts, 0n, 4n+x, 4n+y)
      +en = B.entry_kind(s, from, r)
      +l = B.led(en, s, k, 4n+x, 4n+y, from, item, r)
      +more = B.leads(rest, ts, B.next(l, k))
      +g = {E.led_brings(en, s, k, 4n+x, 4n+y, from, item, r) : E.Brings(E.lead_in(l), item, r)}
      %Equal.sym(+List<B.Lead>, B.leads_of(B.join(l, k, more)), E.lead_in(l) <> B.leads_of(more), E.join_leads(l, k, more)) :
        {lead_sum(_, i) == P.counted(M.same_item(item, i), Rate.per_tick(r), tick_total(rest, i)) : Rate.Rate}
      %M.fst({item == B.lead_item(E.lead_in(l)) : M.Item}, {r == E.lead_rate(E.lead_in(l)) : Rate.Rate}, g) :
        {P.counted(M.same_item(_, i), Rate.per_tick(E.lead_rate(E.lead_in(l))), lead_sum(B.leads_of(more), i)) == P.counted(M.same_item(item, i), Rate.per_tick(r), tick_total(rest, i)) : Rate.Rate}
      %M.snd({item == B.lead_item(E.lead_in(l)) : M.Item}, {r == E.lead_rate(E.lead_in(l)) : Rate.Rate}, g) :
        {P.counted(M.same_item(item, i), Rate.per_tick(_), lead_sum(B.leads_of(more), i)) == P.counted(M.same_item(item, i), Rate.per_tick(r), tick_total(rest, i)) : Rate.Rate}
      Equal.cong(Rate.Rate, Rate.Rate, z => P.counted(M.same_item(item, i), Rate.per_tick(r), z), lead_sum(B.leads_of(more), i), tick_total(rest, i), inlets_sum(rest, ts, B.next(l, k), i))

# The site's feeds bring what the inlets are written with.
def site_sum(d: B.Design, +i: M.Item) -> {sum_of(site_feeds(B.site(d)), i) == tick_total(L.inlets(d), i) : Rate.Rate}:
  match d:
    case B.Design{B.Layout{+w, +h, +tiles}, +ins, +outs, +grid}:
      +ts = B.shift(tiles)
      +ld = B.leads(ins, ts, B.tlen(ts))
      +j = Nat.add(B.tlen(ts), Nat.add(B.tlen(B.extra_of(ld)), B.tlen(B.drain_extra(B.drains(outs, ts)))))
      Equal.trans(Rate.Rate, sum_of(B.feeds_of(B.grouped(B.leads_of(ld)), j), i), lead_sum(B.grouped(B.leads_of(ld)), i), tick_total(ins, i),
        feeds_sum(B.grouped(B.leads_of(ld)), j, i),
        Equal.trans(Rate.Rate, lead_sum(B.grouped(B.leads_of(ld)), i), lead_sum(B.leads_of(ld), i), tick_total(ins, i),
          grouped_sum(B.leads_of(ld), i), inlets_sum(ins, ts, B.tlen(ts), i)))

# ---- Within the budget ----

def scale_add(+k: Nat, r: Rate.Rate, t: Rate.Rate) -> {Rate.scale(k, Rate.add(r, t)) == Rate.add(Rate.scale(k, r), Rate.scale(k, t)) : Rate.Rate}:
  match r t:
    case Rate.Rate{+n, +p} Rate.Rate{+m, +q}:
      +o = Nat.add(q, Nat.mul(p, 1n+q))
      %Equal.sym(Nat, Nat.mul(Nat.mul(k, n), 1n+q), Nat.mul(k, Nat.mul(n, 1n+q)), A.mul_assoc(k, n, 1n+q)) :
        {Rate.Rate{Nat.mul(k, Nat.add(Nat.mul(n, 1n+q), Nat.mul(m, 1n+p))), o} == Rate.Rate{Nat.add(_, Nat.mul(Nat.mul(k, m), 1n+p)), o} : Rate.Rate}
      %Equal.sym(Nat, Nat.mul(Nat.mul(k, m), 1n+p), Nat.mul(k, Nat.mul(m, 1n+p)), A.mul_assoc(k, m, 1n+p)) :
        {Rate.Rate{Nat.mul(k, Nat.add(Nat.mul(n, 1n+q), Nat.mul(m, 1n+p))), o} == Rate.Rate{Nat.add(Nat.mul(k, Nat.mul(n, 1n+q)), _), o} : Rate.Rate}
      Equal.cong(Nat, Rate.Rate, z => Rate.Rate{z, o}, Nat.mul(k, Nat.add(Nat.mul(n, 1n+q), Nat.mul(m, 1n+p))), Nat.add(Nat.mul(k, Nat.mul(n, 1n+q)), Nat.mul(k, Nat.mul(m, 1n+p))),
        A.mul_add(k, Nat.mul(n, 1n+q), Nat.mul(m, 1n+p)))

def sixty_step(same: Bool, +r: Rate.Rate, +s: Rate.Rate, +t: Rate.Rate, +h: Rate.Le(Rate.scale(60n, s), t)) ->
    Rate.Le(Rate.scale(60n, P.counted(same, Rate.per_tick(r), s)), P.counted(same, r, t)):
  match same:
    case True{}:
      %Equal.sym(Rate.Rate, Rate.scale(60n, Rate.add(Rate.per_tick(r), s)), Rate.add(Rate.scale(60n, Rate.per_tick(r)), Rate.scale(60n, s)), scale_add(60n, Rate.per_tick(r), s)) :
        Rate.Le(_, Rate.add(r, t))
      Rate.add_mono(Rate.scale(60n, Rate.per_tick(r)), r, Rate.scale(60n, s), t, Rate.eq_le(Rate.scale(60n, Rate.per_tick(r)), r, Rate.per_tick_sixty(r)), h)
    case False{}:
      h

def sixty_total(ins: +List<P.Inlet>, +i: M.Item) -> Rate.Le(Rate.scale(60n, tick_total(ins, i)), P.total(ins, i)):
  match ins:
    case Nil{}:
      {==}
    case Con{P.Inlet{x, y, from, +item, +rate}, +rest}:
      sixty_step(M.same_item(item, i), rate, tick_total(rest, i), P.total(rest, i), sixty_total(rest, i))

def sixty_back(r: Rate.Rate, t: Rate.Rate, +h: Rate.Le(Rate.scale(60n, r), t)) -> Rate.Le(r, Rate.per_tick(t)):
  match r t:
    case Rate.Rate{+n, +p} Rate.Rate{+m, +q}:
      Rate.le_cast(Nat.mul(Nat.mul(60n, n), 1n+q), Nat.mul(n, Nat.mul(60n, 1n+q)), Nat.mul(m, 1n+p), Nat.mul(m, 1n+p),
        Equal.trans(Nat, Nat.mul(Nat.mul(60n, n), 1n+q), Nat.mul(60n, Nat.mul(n, 1n+q)), Nat.mul(n, Nat.mul(60n, 1n+q)), A.mul_assoc(60n, n, 1n+q), Rate.mul_left(60n, n, 1n+q)), {==}, h)

def scale_tick(+n: Nat, r: Rate.Rate) -> {Rate.scale(n, Rate.per_tick(r)) == Rate.per_tick(Rate.scale(n, r)) : Rate.Rate}:
  match r:
    case Rate.Rate{a, b}:
      {==}

def none_below(r: Rate.Rate, b: Rate.Rate) -> Rate.Le(Rate.scale(0n, r), b):
  match r b:
    case Rate.Rate{n, p} Rate.Rate{+m, +q}:
      A.zero_le(Nat.mul(m, 1n+p))

def shares(n: Nat, +k: Rate.Rate, +b: Rate.Rate, +le: Rate.Le(k, M.share(b, Nat.sub(n, 1n)))) -> Rate.Le(Rate.scale(n, k), b):
  match n:
    case 0n:
      none_below(k, b)
    case 1n++m:
      E.all_copies(1n+m, {==}, k, b, le)

def copies_total(+ins: +List<P.Inlet>, +i: M.Item, +n: Nat, +b: Rate.Rate, +le: Rate.Le(P.total(ins, i), M.share(b, Nat.sub(n, 1n)))) ->
    Rate.Le(Rate.scale(n, tick_total(ins, i)), Rate.per_tick(b)):
  +t = P.total(ins, i)
  Rate.trans(Rate.scale(n, tick_total(ins, i)), Rate.scale(n, Rate.per_tick(t)), Rate.per_tick(b),
    Rate.scale_mono(n, tick_total(ins, i), Rate.per_tick(t), sixty_back(tick_total(ins, i), t, sixty_total(ins, i))),
    (%Equal.sym(Rate.Rate, Rate.scale(n, Rate.per_tick(t)), Rate.per_tick(Rate.scale(n, t)), scale_tick(n, t)) : Rate.Le(_, Rate.per_tick(b));
     Service.per_tick_mono(Rate.scale(n, t), b, shares(n, t, b, le))))

# ---- keeps_any gives runs ----

def coal_of(q: Rate.Request) -> Rate.Rate:
  match q:
    case Rate.Request{w, c, s}:
      c

def sand_of(q: Rate.Request) -> Rate.Rate:
  match q:
    case Rate.Request{w, c, s}:
      s

def offer_nothing(ins: +List<P.Inlet>, +tiles: +List<B.Tile>, +q: Rate.Request) -> M.Yes(L.offer(ins, Nil{}, Nil{}, tiles, q)):
  match ins:
    case Nil{}:
      {==}
    case Con{P.Inlet{x, y, from, item, rate}, rest}:
      {==}

def few_draws(~out: B.Live -> Nat, r: Rate.Rate, +b: Rate.Rate, +x: B.Live, +n: Nat, +c: Nat, +le: Rate.Le(Rate.scale(n, r), b), all: @+t:Nat -> Draws(~out, r, x, t, c)) ->
    Service.draws(~B.Live, ~B.step, ~out, b, x, n):
  match r:
    case Rate.Rate{+a, +p}:
      Service.draws_more(~B.Live, ~B.step, ~out, Rate.Rate{Nat.mul(n, a), p}, b, x, n, le,
        (Nat.mul(n, c), +t =>
          (%Equal.sym(Nat, Service.fleet_made(~B.Live, ~B.step, ~out, t, Service.copies(B.Live, n, x)),
              Nat.mul(n, C.made(~B.Live, ~B.step, ~out, t, x)), Service.copies_made(~B.Live, ~B.step, ~out, t, n, x)) :
              I.covers(Nat.mul(1n+p, _), Nat.add(Nat.mul(Nat.mul(n, a), t), Nat.mul(n, c)));
           A.covers_of_le(Nat.mul(1n+p, Nat.mul(n, C.made(~B.Live, ~B.step, ~out, t, x))), Nat.add(Nat.mul(Nat.mul(n, a), t), Nat.mul(n, c)),
             E.fleet_sum(n, 1n+p, C.made(~B.Live, ~B.step, ~out, t, x), a, t, c,
               A.le_of_covers(Nat.mul(1n+p, C.made(~B.Live, ~B.step, ~out, t, x)), Nat.add(Nat.mul(a, t), c), all(t)))))))

def intake_draws(~item: M.Item, +parts: +List<B.Part>, +fs: +List<B.Feed>, +s: B.State, +t: Nat, +real: M.Yes(E.is_coal_or_sand(item)),
  +e: {levels_of(s) == B.zeros(fs) : +List<Nat>}, +ok: M.Yes(singly(fs))) ->
    Draws(~(x => E.intake(x, item)), sum_of(fs, item), B.Live{B.Plant{parts, fs}, s}, t, stock(fs, nones(fs), item)):
  %leveled_self(s, up(fs, nones(fs)), Equal.trans(+List<Nat>, levels_of(s), B.zeros(fs), up(fs, nones(fs)), e, Equal.sym(+List<Nat>, up(fs, nones(fs)), B.zeros(fs), nones_up(fs)))) :
    Draws(~(x => E.intake(x, item)), sum_of(fs, item), B.Live{B.Plant{parts, fs}, _}, t, stock(fs, nones(fs), item))
  draws_all(~item, t, parts, fs, nones(fs), s, real,
    Equal.trans(+List<Nat>, levels_of(s), B.zeros(fs), low(nones(fs)), e, Equal.sym(+List<Nat>, low(nones(fs)), B.zeros(fs), nones_low(fs))), nones_marked(fs, ok))

def Draws_two(+x: B.Live, +n: Nat, +q: Rate.Request) -> Type:
  Service.draws(~B.Live, ~B.step, ~B.coal, Rate.per_tick(coal_of(q)), x, n) & Service.draws(~B.Live, ~B.step, ~B.sand, Rate.per_tick(sand_of(q)), x, n)

def Within(+fs: +List<B.Feed>, +n: Nat, +q: Rate.Request) -> Data:
  M.Both(Rate.Le(Rate.scale(n, sum_of(fs, M.Coal{})), Rate.per_tick(coal_of(q))), Rate.Le(Rate.scale(n, sum_of(fs, M.Sand{})), Rate.per_tick(sand_of(q))))

def two_draws(+parts: +List<B.Part>, +fs: +List<B.Feed>, +s: B.State, +n: Nat, +q: Rate.Request,
  +e: {levels_of(s) == B.zeros(fs) : +List<Nat>}, +ok: M.Yes(singly(fs)), +both: Within(fs, n, q)) -> Draws_two(B.Live{B.Plant{parts, fs}, s}, n, q):
  (+a, +b) = both
  +x = {B.Live{B.Plant{parts, fs}, s} : B.Live}
  (few_draws(~B.coal, sum_of(fs, M.Coal{}), Rate.per_tick(coal_of(q)), x, n, stock(fs, nones(fs), M.Coal{}), a,
     +t => (%E.coal_made(t, x) : I.covers(Nat.mul(Rate.den(sum_of(fs, M.Coal{})), _), Nat.add(Nat.mul(Rate.num(sum_of(fs, M.Coal{})), t), stock(fs, nones(fs), M.Coal{})));
       intake_draws(~M.Coal{}, parts, fs, s, t, {==}, e, ok))),
   few_draws(~B.sand, sum_of(fs, M.Sand{}), Rate.per_tick(sand_of(q)), x, n, stock(fs, nones(fs), M.Sand{}), b,
     +t => (%E.sand_made(t, x) : I.covers(Nat.mul(Rate.den(sum_of(fs, M.Sand{})), _), Nat.add(Nat.mul(Rate.num(sum_of(fs, M.Sand{})), t), stock(fs, nones(fs), M.Sand{})));
       intake_draws(~M.Sand{}, parts, fs, s, t, {==}, e, ok))))

def begun_draws(o: L.Order, s: B.Site, +t: M.Timing, l: B.Luck, +fault: Bool, +n: Nat, +q: Rate.Request, +ok: M.Yes(singly(site_feeds(s))), +both: Within(site_feeds(s), n, q)) ->
    Draws_two(begin(o, B.Live{B.plant_of(s, t, l), B.start(s, l, fault)}), n, q):
  match o s l:
    case L.Filed{} B.Site{+places, +feeds, +nodes, +own} B.Luck{+orders, +used}:
      two_draws(B.trays(B.has_tray(places), B.parts(places, 0n, places, t, B.power(places, nodes, own), orders), places, orders), feeds,
        B.State{B.cells(places, 0n, places, orders, used), B.order(places, 0n), B.zeros(feeds), 0n, False{}, fault}, n, q, {==}, ok, both)
    case L.Built{+ks} B.Site{+places, +feeds, +nodes, +own} B.Luck{+orders, +used}:
      two_draws(B.trays(B.has_tray(places), B.parts(places, 0n, places, t, B.power(places, nodes, own), orders), places, orders), feeds,
        B.State{B.cells(places, 0n, places, orders, used), ks, B.zeros(feeds), 0n, False{}, fault}, n, q, {==}, ok, both)

def started_draws(+o: L.Order, +d: B.Design, +t: M.Timing, +l: B.Luck, +n: Nat, +q: Rate.Request, +ok: M.Yes(singly(site_feeds(B.site(d)))),
  +both: Within(site_feeds(B.site(d)), n, q)) -> Draws_two(L.start(o, B.Job{d, t, l}), n, q):
  %begin_start(o, B.Job{d, t, l}) : Draws_two(_, n, q)
  begun_draws(o, B.site(d), t, l, Bool.not(B.placed(d)) || B.dock_short(B.site(d), l), n, q, ok, both)

def Totals(+ins: +List<P.Inlet>, +n: Nat, +q: Rate.Request) -> Data:
  M.Both(Rate.Le(P.total(ins, M.Coal{}), M.share(coal_of(q), Nat.sub(n, 1n))), Rate.Le(P.total(ins, M.Sand{}), M.share(sand_of(q), Nat.sub(n, 1n))))

def legal_totals(d: B.Design, q: Rate.Request, +n: Nat, +ok: M.Yes(B.legal(d, M.split(q, Nat.sub(n, 1n))))) -> Totals(L.inlets(d), n, q):
  match d q:
    case B.Design{B.Layout{+w, +h, +tiles}, +ins, +outs, +grid} Rate.Request{+wanted, +c, +s}:
      +b = B.bounds(tiles)
      +coal = M.share(c, Nat.sub(n, 1n))
      +sand = M.share(s, Nat.sub(n, 1n))
      +a5 = Rate.is_le(P.total(ins, M.Coal{}), coal)
      +a6 = Rate.is_le(P.total(ins, M.Sand{}), sand)
      +o6 = B.minimal(B.inlets_of(ins, M.Coal{}), coal) && (B.minimal(B.inlets_of(ins, M.Sand{}), sand) &&
        (B.some_link(grid) && (P.distinct(grid) && B.all_nodes(grid, tiles))))
      +o5 = a6 && o6
      +o4 = a5 && o5
      +o3 = B.outlets_ok(outs, tiles, b) && o4
      +o2 = B.inlets_ok(ins, tiles, b) && o3
      +o1 = B.some_outlet(outs) && o2
      +o0 = Nat.is_lt(0n, B.smelters(tiles)) && o1
      +h4 = {M.right(B.outlets_ok(outs, tiles, b), o4, M.right(B.inlets_ok(ins, tiles, b), o3, M.right(B.some_outlet(outs), o2, M.right(Nat.is_lt(0n, B.smelters(tiles)), o1,
        M.right(B.box_ok(b), o0, M.right(B.placed(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}), B.box_ok(b) && o0, ok)))))) : M.Yes(o4)}
      (M.left(a5, o5, h4), M.left(a6, o6, M.right(a5, o5, h4)))

def site_within(+d: B.Design, +n: Nat, +q: Rate.Request, +both: Totals(L.inlets(d), n, q)) -> Within(site_feeds(B.site(d)), n, q):
  (+a, +b) = both
  ((%Equal.sym(Rate.Rate, sum_of(site_feeds(B.site(d)), M.Coal{}), tick_total(L.inlets(d), M.Coal{}), site_sum(d, M.Coal{})) : Rate.Le(Rate.scale(n, _), Rate.per_tick(coal_of(q)));
     copies_total(L.inlets(d), M.Coal{}, n, coal_of(q), a)),
   (%Equal.sym(Rate.Rate, sum_of(site_feeds(B.site(d)), M.Sand{}), tick_total(L.inlets(d), M.Sand{}), site_sum(d, M.Sand{})) : Rate.Le(Rate.scale(n, _), Rate.per_tick(sand_of(q)));
     copies_total(L.inlets(d), M.Sand{}, n, sand_of(q), b)))

def serves_both(+x: B.Live, q: Rate.Request, +n: Nat, d: L.delivers(x, q, n), two: Draws_two(x, n, q)) -> L.serves(x, q, n):
  match q:
    case Rate.Request{w, c, s}:
      (d, two)

def none_supplied(d: B.Design) -> {L.supplied(d, Nil{}) == d : B.Design}:
  match d:
    case B.Design{+layout, +ins, +outs, +grid}:
      Equal.cong(+List<P.Inlet>, B.Design, z => B.Design{layout, z, outs, grid}, L.refit(ins, Nil{}), ins, E.refit_none(ins))

def none_offered(d: B.Design, +q: Rate.Request) -> M.Yes(L.offers(d, Nil{}, q)):
  match d:
    case B.Design{+layout, +ins, +outs, +grid}:
      offer_nothing(ins, B.tiles_of(B.Design{layout, ins, outs, grid}), q)

def goes_runs(+o: L.Order, +q: Rate.Request, +d: B.Design, +n: Nat, +l: B.Luck, +ok: M.Yes(B.legal(d, M.split(q, Nat.sub(n, 1n)))),
  h: L.delivers(L.start(o, B.Job{d, M.Nominal{}, l}), q, n) & L.busy(L.start(o, B.Job{d, M.Float{}, l}), q, n)) ->
    L.serves(L.start(o, B.Job{d, M.Nominal{}, l}), q, n) & L.busy(L.start(o, B.Job{d, M.Float{}, l}), q, n):
  (a, b) = h
  (serves_both(L.start(o, B.Job{d, M.Nominal{}, l}), q, n, a,
     started_draws(o, d, M.Nominal{}, l, n, q, modest_site(d, legal_modest(d, M.split(q, Nat.sub(n, 1n)), ok)), site_within(d, n, q, legal_totals(d, q, n, ok)))), b)

# The design's own rates are among the guarantees; the budgets hold because
# the inlets bring no more than their rates.
law any_runs:
  for +o: L.Order
  for +q: Rate.Request
  for +d: B.Design
  for +n: Nat
  for +ok: M.Yes(B.legal(d, M.split(q, Nat.sub(n, 1n))))
  for h: keeps_any(o, q, d, n)
  L.runs(o, q, d, n)

def any_runs(o, q, d, n, ok, h):
  +l => goes_runs(o, q, d, n, l, ok,
    (%none_supplied(d) : L.delivers(L.start(o, B.Job{_, M.Nominal{}, l}), q, n) & L.busy(L.start(o, B.Job{_, M.Float{}, l}), q, n);
      any_keeps(o, q, d, n, ok, h, Nil{}, none_offered(d, M.split(q, Nat.sub(n, 1n))), l)))

# ==== Deciding it ====
#
# A machine that reads letters: in state x the letter a leads to step(q, a, x)
# and makes gain(q, a, x); q is what doesn't change. A word may be read if every
# letter is okay with the state it leads to. The machine keeps num a letter, up to one constant
# for all words, unless some loop it can reach makes too little: that is
# loop_fails and sure_or_loop below, for any machine with finitely many states.

def over(~Q: Data, ~S: Data, ~A: Data, ~step: Q -> A -> S -> S, +q: Q, w: +List<A>, +x: S) -> S:
  match w:
    case Nil{}:
      x
    case Con{a, r}:
      over(~Q, ~S, ~A, ~step, q, r, step(q, a, x))

def valid(~Q: Data, ~S: Data, ~A: Data, ~step: Q -> A -> S -> S, ~okay: Q -> A -> S -> Bool, +q: Q, w: +List<A>, +x: S) -> Bool:
  match w:
    case Nil{}:
      True{}
    case Con{+a, r}:
      okay(q, a, step(q, a, x)) && valid(~Q, ~S, ~A, ~step, ~okay, q, r, step(q, a, x))

def yields(~Q: Data, ~S: Data, ~A: Data, ~step: Q -> A -> S -> S, ~gain: Q -> A -> S -> Nat, +q: Q, w: +List<A>, +x: S) -> Nat:
  match w:
    case Nil{}:
      0n
    case Con{+a, r}:
      Nat.add(gain(q, a, x), yields(~Q, ~S, ~A, ~step, ~gain, q, r, step(q, a, x)))

def size(~A: Data, w: +List<A>) -> Nat:
  match w:
    case Nil{}:
      0n
    case Con{a, r}:
      1n+size(~A, r)

def join(~A: Data, u: +List<A>, +v: +List<A>) -> +List<A>:
  match u:
    case Nil{}:
      v
    case Con{a, r}:
      a <> join(~A, r, v)

# num a letter is made, d for each thing made, up to one constant.
def Keeps(~Q: Data, ~S: Data, ~A: Data, ~step: Q -> A -> S -> S, ~okay: Q -> A -> S -> Bool, ~gain: Q -> A -> S -> Nat,
  +q: Q, +x: S, +num: Nat, +d: Nat) -> Type:
  &c:Nat -> @+w:+List<A> -> M.Yes(valid(~Q, ~S, ~A, ~step, ~okay, q, w, x)) ->
    I.covers(Nat.mul(num, size(~A, w)), Nat.add(Nat.mul(d, yields(~Q, ~S, ~A, ~step, ~gain, q, w, x)), c))

# u leads to a state that v leads back to, and v makes too little.
def LoopBy(~Q: Data, ~S: Data, ~A: Data, ~step: Q -> A -> S -> S, ~okay: Q -> A -> S -> Bool, ~gain: Q -> A -> S -> Nat,
  +q: Q, +x: S, +num: Nat, +d: Nat, +u: +List<A>, +v: +List<A>) -> Data:
  M.Both(M.Yes(valid(~Q, ~S, ~A, ~step, ~okay, q, join(~A, u, v), x)), M.Both(
    {over(~Q, ~S, ~A, ~step, q, v, over(~Q, ~S, ~A, ~step, q, u, x)) == over(~Q, ~S, ~A, ~step, q, u, x) : S},
    M.Yes(Nat.is_lt(Nat.mul(d, yields(~Q, ~S, ~A, ~step, ~gain, q, v, over(~Q, ~S, ~A, ~step, q, u, x))), Nat.mul(num, size(~A, v))))))

def Loop(~Q: Data, ~S: Data, ~A: Data, ~step: Q -> A -> S -> S, ~okay: Q -> A -> S -> Bool, ~gain: Q -> A -> S -> Nat,
  +q: Q, +x: S, +num: Nat, +d: Nat) -> Type:
  &u:+List<A> -> &v:+List<A> -> LoopBy(~Q, ~S, ~A, ~step, ~okay, ~gain, q, x, num, d, u, v)

# ---- Words in two parts ----

def size_join(~A: Data, u: +List<A>, +v: +List<A>) -> {size(~A, join(~A, u, v)) == Nat.add(size(~A, u), size(~A, v)) : Nat}:
  match u:
    case Nil{}:
      {==}
    case Con{a, r}:
      Equal.cong(Nat, Nat, z => 1n+z, size(~A, join(~A, r, v)), Nat.add(size(~A, r), size(~A, v)), size_join(~A, r, v))

def over_join(~Q: Data, ~S: Data, ~A: Data, ~step: Q -> A -> S -> S, +q: Q, u: +List<A>, +v: +List<A>, +x: S) ->
    {over(~Q, ~S, ~A, ~step, q, join(~A, u, v), x) == over(~Q, ~S, ~A, ~step, q, v, over(~Q, ~S, ~A, ~step, q, u, x)) : S}:
  match u:
    case Nil{}:
      {==}
    case Con{a, r}:
      over_join(~Q, ~S, ~A, ~step, q, r, v, step(q, a, x))

def yields_join(~Q: Data, ~S: Data, ~A: Data, ~step: Q -> A -> S -> S, ~gain: Q -> A -> S -> Nat, +q: Q, u: +List<A>, +v: +List<A>, +x: S) ->
    {yields(~Q, ~S, ~A, ~step, ~gain, q, join(~A, u, v), x) ==
      Nat.add(yields(~Q, ~S, ~A, ~step, ~gain, q, u, x), yields(~Q, ~S, ~A, ~step, ~gain, q, v, over(~Q, ~S, ~A, ~step, q, u, x))) : Nat}:
  match u:
    case Nil{}:
      {==}
    case Con{+a, +r}:
      +g = gain(q, a, x)
      +b = yields(~Q, ~S, ~A, ~step, ~gain, q, r, step(q, a, x))
      +c = yields(~Q, ~S, ~A, ~step, ~gain, q, v, over(~Q, ~S, ~A, ~step, q, r, step(q, a, x)))
      %Equal.sym(Nat, Nat.add(Nat.add(g, b), c), Nat.add(g, Nat.add(b, c)), A.add_assoc(g, b, c)) :
        {Nat.add(g, yields(~Q, ~S, ~A, ~step, ~gain, q, join(~A, r, v), step(q, a, x))) == _ : Nat}
      Equal.cong(Nat, Nat, z => Nat.add(g, z), yields(~Q, ~S, ~A, ~step, ~gain, q, join(~A, r, v), step(q, a, x)), Nat.add(b, c),
        yields_join(~Q, ~S, ~A, ~step, ~gain, q, r, v, step(q, a, x)))

def valid_join(~Q: Data, ~S: Data, ~A: Data, ~step: Q -> A -> S -> S, ~okay: Q -> A -> S -> Bool, +q: Q, u: +List<A>, +v: +List<A>, +x: S,
  +a: M.Yes(valid(~Q, ~S, ~A, ~step, ~okay, q, u, x)), +b: M.Yes(valid(~Q, ~S, ~A, ~step, ~okay, q, v, over(~Q, ~S, ~A, ~step, q, u, x)))) ->
    M.Yes(valid(~Q, ~S, ~A, ~step, ~okay, q, join(~A, u, v), x)):
  match u:
    case Nil{}:
      b
    case Con{+l, +r}:
      +y = step(q, l, x)
      +o = okay(q, l, y)
      +more = valid(~Q, ~S, ~A, ~step, ~okay, q, r, y)
      M.joined(o, valid(~Q, ~S, ~A, ~step, ~okay, q, join(~A, r, v), y), M.left(o, more, a),
        valid_join(~Q, ~S, ~A, ~step, ~okay, q, r, v, y, M.right(o, more, a), b))

def valid_first(~Q: Data, ~S: Data, ~A: Data, ~step: Q -> A -> S -> S, ~okay: Q -> A -> S -> Bool, +q: Q, u: +List<A>, +v: +List<A>, +x: S,
  +a: M.Yes(valid(~Q, ~S, ~A, ~step, ~okay, q, join(~A, u, v), x))) -> M.Yes(valid(~Q, ~S, ~A, ~step, ~okay, q, u, x)):
  match u:
    case Nil{}:
      {==}
    case Con{+l, +r}:
      +y = step(q, l, x)
      +o = okay(q, l, y)
      +more = valid(~Q, ~S, ~A, ~step, ~okay, q, join(~A, r, v), y)
      M.joined(o, valid(~Q, ~S, ~A, ~step, ~okay, q, r, y), M.left(o, more, a), valid_first(~Q, ~S, ~A, ~step, ~okay, q, r, v, y, M.right(o, more, a)))

def valid_last(~Q: Data, ~S: Data, ~A: Data, ~step: Q -> A -> S -> S, ~okay: Q -> A -> S -> Bool, +q: Q, u: +List<A>, +v: +List<A>, +x: S,
  +a: M.Yes(valid(~Q, ~S, ~A, ~step, ~okay, q, join(~A, u, v), x))) -> M.Yes(valid(~Q, ~S, ~A, ~step, ~okay, q, v, over(~Q, ~S, ~A, ~step, q, u, x))):
  match u:
    case Nil{}:
      a
    case Con{+l, +r}:
      +y = step(q, l, x)
      valid_last(~Q, ~S, ~A, ~step, ~okay, q, r, v, y, M.right(okay(q, l, y), valid(~Q, ~S, ~A, ~step, ~okay, q, join(~A, r, v), y), a))

# ---- A loop that makes too little ----

def again(~A: Data, k: Nat, +v: +List<A>) -> +List<A>:
  match k:
    case 0n:
      Nil{}
    case 1n+j:
      join(~A, v, again(~A, j, v))

def again_size(~A: Data, k: Nat, +v: +List<A>) -> {size(~A, again(~A, k, v)) == Nat.mul(k, size(~A, v)) : Nat}:
  match k:
    case 0n:
      {==}
    case 1n++j:
      Equal.trans(Nat, size(~A, join(~A, v, again(~A, j, v))), Nat.add(size(~A, v), size(~A, again(~A, j, v))), Nat.add(size(~A, v), Nat.mul(j, size(~A, v))),
        size_join(~A, v, again(~A, j, v)),
        Equal.cong(Nat, Nat, z => Nat.add(size(~A, v), z), size(~A, again(~A, j, v)), Nat.mul(j, size(~A, v)), again_size(~A, j, v)))

def again_over(~Q: Data, ~S: Data, ~A: Data, ~step: Q -> A -> S -> S, +q: Q, k: Nat, +v: +List<A>, +y: S, +e: {over(~Q, ~S, ~A, ~step, q, v, y) == y : S}) ->
    {over(~Q, ~S, ~A, ~step, q, again(~A, k, v), y) == y : S}:
  match k:
    case 0n:
      {==}
    case 1n++j:
      %Equal.sym(S, over(~Q, ~S, ~A, ~step, q, join(~A, v, again(~A, j, v)), y), over(~Q, ~S, ~A, ~step, q, again(~A, j, v), over(~Q, ~S, ~A, ~step, q, v, y)),
          over_join(~Q, ~S, ~A, ~step, q, v, again(~A, j, v), y)) : {_ == y : S}
      %Equal.sym(S, over(~Q, ~S, ~A, ~step, q, v, y), y, e) : {over(~Q, ~S, ~A, ~step, q, again(~A, j, v), _) == y : S}
      again_over(~Q, ~S, ~A, ~step, q, j, v, y, e)

def again_valid(~Q: Data, ~S: Data, ~A: Data, ~step: Q -> A -> S -> S, ~okay: Q -> A -> S -> Bool, +q: Q, k: Nat, +v: +List<A>, +y: S,
  +e: {over(~Q, ~S, ~A, ~step, q, v, y) == y : S}, +o: M.Yes(valid(~Q, ~S, ~A, ~step, ~okay, q, v, y))) ->
    M.Yes(valid(~Q, ~S, ~A, ~step, ~okay, q, again(~A, k, v), y)):
  match k:
    case 0n:
      {==}
    case 1n++j:
      valid_join(~Q, ~S, ~A, ~step, ~okay, q, v, again(~A, j, v), y, o,
        (%Equal.sym(S, over(~Q, ~S, ~A, ~step, q, v, y), y, e) : M.Yes(valid(~Q, ~S, ~A, ~step, ~okay, q, again(~A, j, v), _));
          again_valid(~Q, ~S, ~A, ~step, ~okay, q, j, v, y, e, o)))

def again_yields(~Q: Data, ~S: Data, ~A: Data, ~step: Q -> A -> S -> S, ~gain: Q -> A -> S -> Nat, +q: Q, k: Nat, +v: +List<A>, +y: S,
  +e: {over(~Q, ~S, ~A, ~step, q, v, y) == y : S}) ->
    {yields(~Q, ~S, ~A, ~step, ~gain, q, again(~A, k, v), y) == Nat.mul(k, yields(~Q, ~S, ~A, ~step, ~gain, q, v, y)) : Nat}:
  match k:
    case 0n:
      {==}
    case 1n++j:
      +g = yields(~Q, ~S, ~A, ~step, ~gain, q, v, y)
      %Equal.sym(Nat, yields(~Q, ~S, ~A, ~step, ~gain, q, join(~A, v, again(~A, j, v)), y),
          Nat.add(g, yields(~Q, ~S, ~A, ~step, ~gain, q, again(~A, j, v), over(~Q, ~S, ~A, ~step, q, v, y))),
          yields_join(~Q, ~S, ~A, ~step, ~gain, q, v, again(~A, j, v), y)) : {_ == Nat.add(g, Nat.mul(j, g)) : Nat}
      %Equal.sym(S, over(~Q, ~S, ~A, ~step, q, v, y), y, e) :
        {Nat.add(g, yields(~Q, ~S, ~A, ~step, ~gain, q, again(~A, j, v), _)) == Nat.add(g, Nat.mul(j, g)) : Nat}
      Equal.cong(Nat, Nat, z => Nat.add(g, z), yields(~Q, ~S, ~A, ~step, ~gain, q, again(~A, j, v), y), Nat.mul(j, g), again_yields(~Q, ~S, ~A, ~step, ~gain, q, j, v, y, e))

# k rounds of a loop that is short by one each, after a start: a letters and
# b made in the start, l and g in a round.
def outrun(+num: Nat, +d: Nat, +a: Nat, +b: Nat, +l: Nat, +g: Nat, +c: Nat, +short: M.Yes(Nat.is_lt(Nat.mul(d, g), Nat.mul(num, l))),
  h: I.covers(Nat.mul(num, Nat.add(a, Nat.mul(1n+Nat.add(Nat.mul(d, b), c), l))), Nat.add(Nat.mul(d, Nat.add(b, Nat.mul(1n+Nat.add(Nat.mul(d, b), c), g))), c))) -> Empty:
  +k = {1n+Nat.add(Nat.mul(d, b), c) : Nat}
  +dg = Nat.mul(d, g)
  +nl = Nat.mul(num, l)
  +low = {A.covers_of_le(Nat.mul(k, 1n+dg), Nat.mul(k, nl), A.mul_le_mul_l(k, 1n+dg, nl, A.succ_le_of_lt(dg, nl, short))) : I.covers(Nat.mul(k, 1n+dg), Nat.mul(k, nl))}
  +low2 = {(%A.mul_succ(k, dg) : I.covers(_, Nat.mul(k, nl)); low) : I.covers(Nat.add(k, Nat.mul(k, dg)), Nat.mul(k, nl))}
  +e1 = {Equal.trans(Nat, Nat.mul(num, Nat.add(a, Nat.mul(k, l))), Nat.add(Nat.mul(num, a), Nat.mul(num, Nat.mul(k, l))), Nat.add(Nat.mul(num, a), Nat.mul(k, nl)),
    A.mul_add(num, a, Nat.mul(k, l)), Equal.cong(Nat, Nat, z => Nat.add(Nat.mul(num, a), z), Nat.mul(num, Nat.mul(k, l)), Nat.mul(k, nl), Rate.mul_left(num, k, l))) :
      {Nat.mul(num, Nat.add(a, Nat.mul(k, l))) == Nat.add(Nat.mul(num, a), Nat.mul(k, nl)) : Nat}}
  +e2 = {Equal.trans(Nat, Nat.mul(d, Nat.add(b, Nat.mul(k, g))), Nat.add(Nat.mul(d, b), Nat.mul(d, Nat.mul(k, g))), Nat.add(Nat.mul(d, b), Nat.mul(k, dg)),
    A.mul_add(d, b, Nat.mul(k, g)), Equal.cong(Nat, Nat, z => Nat.add(Nat.mul(d, b), z), Nat.mul(d, Nat.mul(k, g)), Nat.mul(k, dg), Rate.mul_left(d, k, g))) :
      {Nat.mul(d, Nat.add(b, Nat.mul(k, g))) == Nat.add(Nat.mul(d, b), Nat.mul(k, dg)) : Nat}}
  too_far(Nat.add(Nat.add(Nat.mul(d, b), Nat.mul(k, dg)), c), Nat.add(Nat.mul(num, a), Nat.mul(k, nl)),
    Calm.lin1([Nat.mul(d, b), c, Nat.mul(k, dg), Nat.mul(k, nl), Nat.mul(num, a)],
      Calm.P{Calm.P{Calm.K{1n}, Calm.P{Calm.V{0n}, Calm.V{1n}}}, Calm.V{2n}}, Calm.V{3n},
      Calm.P{Calm.K{1n}, Calm.P{Calm.P{Calm.V{0n}, Calm.V{2n}}, Calm.V{1n}}}, Calm.P{Calm.V{4n}, Calm.V{3n}}, {==}, low2),
    (%e1 : I.covers(_, Nat.add(Nat.add(Nat.mul(d, b), Nat.mul(k, dg)), c));
      %e2 : I.covers(Nat.mul(num, Nat.add(a, Nat.mul(k, l))), Nat.add(_, c)); h))

# The start and then k rounds.
def rounds_say(~Q: Data, ~S: Data, ~A: Data, ~step: Q -> A -> S -> S, ~gain: Q -> A -> S -> Nat, +q: Q, +x: S, +num: Nat, +d: Nat, +u: +List<A>, +v: +List<A>, +c: Nat, +k: Nat,
  +e: {over(~Q, ~S, ~A, ~step, q, v, over(~Q, ~S, ~A, ~step, q, u, x)) == over(~Q, ~S, ~A, ~step, q, u, x) : S},
  h: I.covers(Nat.mul(num, size(~A, join(~A, u, again(~A, k, v)))), Nat.add(Nat.mul(d, yields(~Q, ~S, ~A, ~step, ~gain, q, join(~A, u, again(~A, k, v)), x)), c))) ->
    I.covers(Nat.mul(num, Nat.add(size(~A, u), Nat.mul(k, size(~A, v)))),
      Nat.add(Nat.mul(d, Nat.add(yields(~Q, ~S, ~A, ~step, ~gain, q, u, x), Nat.mul(k, yields(~Q, ~S, ~A, ~step, ~gain, q, v, over(~Q, ~S, ~A, ~step, q, u, x))))), c)):
  +y = over(~Q, ~S, ~A, ~step, q, u, x)
  +w = again(~A, k, v)
  +b = yields(~Q, ~S, ~A, ~step, ~gain, q, u, x)
  +g = yields(~Q, ~S, ~A, ~step, ~gain, q, v, y)
  %again_size(~A, k, v) : I.covers(Nat.mul(num, Nat.add(size(~A, u), _)), Nat.add(Nat.mul(d, Nat.add(b, Nat.mul(k, g))), c))
  %size_join(~A, u, w) : I.covers(Nat.mul(num, _), Nat.add(Nat.mul(d, Nat.add(b, Nat.mul(k, g))), c))
  %again_yields(~Q, ~S, ~A, ~step, ~gain, q, k, v, y, e) : I.covers(Nat.mul(num, size(~A, join(~A, u, w))), Nat.add(Nat.mul(d, Nat.add(b, _)), c))
  %yields_join(~Q, ~S, ~A, ~step, ~gain, q, u, w, x) : I.covers(Nat.mul(num, size(~A, join(~A, u, w))), Nat.add(Nat.mul(d, _), c))
  h

def loop_against(~Q: Data, ~S: Data, ~A: Data, ~step: Q -> A -> S -> S, ~okay: Q -> A -> S -> Bool, ~gain: Q -> A -> S -> Nat,
  +q: Q, +x: S, +num: Nat, +d: Nat, +u: +List<A>, +v: +List<A>, +by: LoopBy(~Q, ~S, ~A, ~step, ~okay, ~gain, q, x, num, d, u, v),
  h: Keeps(~Q, ~S, ~A, ~step, ~okay, ~gain, q, x, num, d)) -> Empty:
  (+a, more) = by
  (+e, +short) = more
  (+c, all) = h
  +y = over(~Q, ~S, ~A, ~step, q, u, x)
  +b = yields(~Q, ~S, ~A, ~step, ~gain, q, u, x)
  +k = {1n+Nat.add(Nat.mul(d, b), c) : Nat}
  outrun(num, d, size(~A, u), b, size(~A, v), yields(~Q, ~S, ~A, ~step, ~gain, q, v, y), c, short,
    rounds_say(~Q, ~S, ~A, ~step, ~gain, q, x, num, d, u, v, c, k, e, all(join(~A, u, again(~A, k, v)),
      valid_join(~Q, ~S, ~A, ~step, ~okay, q, u, again(~A, k, v), x, valid_first(~Q, ~S, ~A, ~step, ~okay, q, u, v, x, a),
        again_valid(~Q, ~S, ~A, ~step, ~okay, q, k, v, y, e, valid_last(~Q, ~S, ~A, ~step, ~okay, q, u, v, x, a))))))

# A loop that makes too little refutes every constant.
def loop_fails(~Q: Data, ~S: Data, ~A: Data, ~step: Q -> A -> S -> S, ~okay: Q -> A -> S -> Bool, ~gain: Q -> A -> S -> Nat,
  +q: Q, +x: S, +num: Nat, +d: Nat, loop: Loop(~Q, ~S, ~A, ~step, ~okay, ~gain, q, x, num, d),
  h: Keeps(~Q, ~S, ~A, ~step, ~okay, ~gain, q, x, num, d)) -> Empty:
  (u, v, by) = loop
  loop_against(~Q, ~S, ~A, ~step, ~okay, ~gain, q, x, num, d, u, v, by, h)

# ---- A long word goes round a loop ----

def CutBy(~Q: Data, ~S: Data, ~A: Data, ~step: Q -> A -> S -> S, +q: Q, +x: S, +w: +List<A>, +u: +List<A>, +v: +List<A>, +t: +List<A>) -> Data:
  M.Both({w == join(~A, u, join(~A, v, t)) : +List<A>}, M.Both(M.Yes(Nat.is_lt(0n, size(~A, v))),
    {over(~Q, ~S, ~A, ~step, q, v, over(~Q, ~S, ~A, ~step, q, u, x)) == over(~Q, ~S, ~A, ~step, q, u, x) : S}))

def Cut(~Q: Data, ~S: Data, ~A: Data, ~step: Q -> A -> S -> S, +q: Q, +x: S, +w: +List<A>) -> Type:
  &u:+List<A> -> &v:+List<A> -> &t:+List<A> -> CutBy(~Q, ~S, ~A, ~step, q, x, w, u, v, t)

def BackBy(~Q: Data, ~S: Data, ~A: Data, ~step: Q -> A -> S -> S, +q: Q, +x: S, +y: S, +w: +List<A>, +v: +List<A>, +t: +List<A>) -> Data:
  M.Both({w == join(~A, v, t) : +List<A>}, {over(~Q, ~S, ~A, ~step, q, v, y) == x : S})

# Some start of w leads from y to x.
def Back(~Q: Data, ~S: Data, ~A: Data, ~step: Q -> A -> S -> S, +q: Q, +x: S, +y: S, +w: +List<A>) -> Type:
  &v:+List<A> -> &t:+List<A> -> BackBy(~Q, ~S, ~A, ~step, q, x, y, w, v, t)

def cons_same(~A: Data, +a: A, -v: +List<A>, -w: +List<A>, e: {v == w : +List<A>}) -> {a <> v == a <> w : +List<A>}:
  Equal.cong(+List<A>, +List<A>, z => a <> z, v, w, e)

# The numbers of the states a word passes, the first and the last too.
def codes(~Q: Data, ~S: Data, ~A: Data, ~step: Q -> A -> S -> S, ~code: Q -> S -> Nat, +q: Q, w: +List<A>, +x: S) -> +List<Nat>:
  match w:
    case Nil{}:
      [code(q, x)]
    case Con{a, r}:
      code(q, x) <> codes(~Q, ~S, ~A, ~step, ~code, q, r, step(q, a, x))

def codes_len(~Q: Data, ~S: Data, ~A: Data, ~step: Q -> A -> S -> S, ~code: Q -> S -> Nat, +q: Q, w: +List<A>, +x: S) ->
    I.covers(1n+size(~A, w), Rep.len(codes(~Q, ~S, ~A, ~step, ~code, q, w, x))):
  match w:
    case Nil{}:
      Unit{}
    case Con{a, r}:
      codes_len(~Q, ~S, ~A, ~step, ~code, q, r, step(q, a, x))

def codes_below(~Q: Data, ~S: Data, ~A: Data, ~step: Q -> A -> S -> S, ~okay: Q -> A -> S -> Bool, ~code: Q -> S -> Nat, ~bound: Q -> Nat, ~Safe: Q -> S -> Data,
  ~keep: @+q:Q -> @+a:A -> @+x:S -> Safe(q, x) -> M.Yes(okay(q, a, step(q, a, x))) -> Safe(q, step(q, a, x)),
  ~coded: @+q:Q -> @+x:S -> Safe(q, x) -> I.covers(1n+code(q, x), bound(q)),
  +q: Q, w: +List<A>, +x: S, +ok: Safe(q, x), +o: M.Yes(valid(~Q, ~S, ~A, ~step, ~okay, q, w, x))) ->
    Rep.all_below(bound(q), codes(~Q, ~S, ~A, ~step, ~code, q, w, x)):
  match w:
    case Nil{}:
      (coded(q, x, ok), Unit{})
    case Con{+a, +r}:
      +y = step(q, a, x)
      +b = okay(q, a, y)
      +more = valid(~Q, ~S, ~A, ~step, ~okay, q, r, y)
      (coded(q, x, ok), codes_below(~Q, ~S, ~A, ~step, ~okay, ~code, ~bound, ~Safe, ~keep, ~coded, q, r, y, keep(q, a, x, ok, M.left(b, more, o)), M.right(b, more, o)))

def back_later(~Q: Data, ~S: Data, ~A: Data, ~step: Q -> A -> S -> S, +q: Q, +x: S, +y: S, +a: A, +r: +List<A>, h: Back(~Q, ~S, ~A, ~step, q, x, step(q, a, y), r)) ->
    Back(~Q, ~S, ~A, ~step, q, x, y, a <> r):
  (+v, +t, by) = h
  (e, f) = by
  (a <> v, t, (cons_same(~A, a, r, join(~A, v, t), e), f))

def back_to(~Q: Data, ~S: Data, ~A: Data, ~step: Q -> A -> S -> S, ~okay: Q -> A -> S -> Bool, ~code: Q -> S -> Nat, ~Safe: Q -> S -> Data,
  ~keep: @+q:Q -> @+a:A -> @+x:S -> Safe(q, x) -> M.Yes(okay(q, a, step(q, a, x))) -> Safe(q, step(q, a, x)),
  ~inj: @+q:Q -> @+x:S -> @+y:S -> Safe(q, x) -> Safe(q, y) -> {code(q, x) == code(q, y) : Nat} -> {x == y : S},
  +q: Q, w: +List<A>, +x: S, +y: S, +okx: Safe(q, x), +oky: Safe(q, y), +o: M.Yes(valid(~Q, ~S, ~A, ~step, ~okay, q, w, y)),
  found: Rep.member(code(q, x), codes(~Q, ~S, ~A, ~step, ~code, q, w, y))) -> Back(~Q, ~S, ~A, ~step, q, x, y, w):
  match w:
    case Nil{}:
      match found:
        case Inl{e}:
          (Nil{}, Nil{}, ({==}, Equal.sym(S, x, y, inj(q, x, y, okx, oky, e))))
        case Inr{no}:
          Empty.absurd(Back(~Q, ~S, ~A, ~step, q, x, y, Nil{}), no)
    case Con{+a, +r}:
      match found:
        case Inl{e}:
          (Nil{}, a <> r, ({==}, Equal.sym(S, x, y, inj(q, x, y, okx, oky, e))))
        case Inr{later}:
          +z = step(q, a, y)
          +b = okay(q, a, z)
          +more = valid(~Q, ~S, ~A, ~step, ~okay, q, r, z)
          back_later(~Q, ~S, ~A, ~step, q, x, y, a, r,
            back_to(~Q, ~S, ~A, ~step, ~okay, ~code, ~Safe, ~keep, ~inj, q, r, x, z, okx, keep(q, a, y, oky, M.left(b, more, o)), M.right(b, more, o), later))

def cut_here(~Q: Data, ~S: Data, ~A: Data, ~step: Q -> A -> S -> S, +q: Q, +x: S, +a: A, +r: +List<A>, h: Back(~Q, ~S, ~A, ~step, q, x, step(q, a, x), r)) ->
    Cut(~Q, ~S, ~A, ~step, q, x, a <> r):
  (+v, +t, by) = h
  (e, f) = by
  (Nil{}, a <> v, t, (cons_same(~A, a, r, join(~A, v, t), e), ({==}, f)))

def cut_later(~Q: Data, ~S: Data, ~A: Data, ~step: Q -> A -> S -> S, +q: Q, +x: S, +a: A, +r: +List<A>, h: Cut(~Q, ~S, ~A, ~step, q, step(q, a, x), r)) ->
    Cut(~Q, ~S, ~A, ~step, q, x, a <> r):
  (+u, +v, +t, by) = h
  (e, f) = by
  (a <> u, v, t, (cons_same(~A, a, r, join(~A, u, join(~A, v, t)), e), f))

def cut_from(~Q: Data, ~S: Data, ~A: Data, ~step: Q -> A -> S -> S, ~okay: Q -> A -> S -> Bool, ~code: Q -> S -> Nat, ~Safe: Q -> S -> Data,
  ~keep: @+q:Q -> @+a:A -> @+x:S -> Safe(q, x) -> M.Yes(okay(q, a, step(q, a, x))) -> Safe(q, step(q, a, x)),
  ~inj: @+q:Q -> @+x:S -> @+y:S -> Safe(q, x) -> Safe(q, y) -> {code(q, x) == code(q, y) : Nat} -> {x == y : S},
  +q: Q, w: +List<A>, +x: S, +ok: Safe(q, x), +o: M.Yes(valid(~Q, ~S, ~A, ~step, ~okay, q, w, x)),
  found: Rep.repeats(codes(~Q, ~S, ~A, ~step, ~code, q, w, x))) -> Cut(~Q, ~S, ~A, ~step, q, x, w):
  match w:
    case Nil{}:
      match found:
        case Inl{no}:
          Empty.absurd(Cut(~Q, ~S, ~A, ~step, q, x, Nil{}), no)
        case Inr{no}:
          Empty.absurd(Cut(~Q, ~S, ~A, ~step, q, x, Nil{}), no)
    case Con{+a, +r}:
      match found:
        case Inl{here}:
          cut_here(~Q, ~S, ~A, ~step, q, x, a, r,
            back_to(~Q, ~S, ~A, ~step, ~okay, ~code, ~Safe, ~keep, ~inj, q, r, x, step(q, a, x), ok, keep(q, a, x, ok, M.left(okay(q, a, step(q, a, x)), valid(~Q, ~S, ~A, ~step, ~okay, q, r, step(q, a, x)), o)),
              M.right(okay(q, a, step(q, a, x)), valid(~Q, ~S, ~A, ~step, ~okay, q, r, step(q, a, x)), o), here))
        case Inr{later}:
          cut_later(~Q, ~S, ~A, ~step, q, x, a, r,
            cut_from(~Q, ~S, ~A, ~step, ~okay, ~code, ~Safe, ~keep, ~inj, q, r, step(q, a, x), keep(q, a, x, ok, M.left(okay(q, a, step(q, a, x)), valid(~Q, ~S, ~A, ~step, ~okay, q, r, step(q, a, x)), o)),
              M.right(okay(q, a, step(q, a, x)), valid(~Q, ~S, ~A, ~step, ~okay, q, r, step(q, a, x)), o), later))

def cut_long(~Q: Data, ~S: Data, ~A: Data, ~step: Q -> A -> S -> S, ~okay: Q -> A -> S -> Bool, ~code: Q -> S -> Nat, ~bound: Q -> Nat, ~Safe: Q -> S -> Data,
  ~keep: @+q:Q -> @+a:A -> @+x:S -> Safe(q, x) -> M.Yes(okay(q, a, step(q, a, x))) -> Safe(q, step(q, a, x)),
  ~coded: @+q:Q -> @+x:S -> Safe(q, x) -> I.covers(1n+code(q, x), bound(q)),
  ~inj: @+q:Q -> @+x:S -> @+y:S -> Safe(q, x) -> Safe(q, y) -> {code(q, x) == code(q, y) : Nat} -> {x == y : S},
  +q: Q, +w: +List<A>, +x: S, +ok: Safe(q, x), +o: M.Yes(valid(~Q, ~S, ~A, ~step, ~okay, q, w, x)), +long: I.covers(bound(q), size(~A, w))) ->
    Cut(~Q, ~S, ~A, ~step, q, x, w):
  +cs = codes(~Q, ~S, ~A, ~step, ~code, q, w, x)
  cut_from(~Q, ~S, ~A, ~step, ~okay, ~code, ~Safe, ~keep, ~inj, q, w, x, ok, o,
    Rep.pigeonhole(bound(q), cs, codes_below(~Q, ~S, ~A, ~step, ~okay, ~code, ~bound, ~Safe, ~keep, ~coded, q, w, x, ok, o),
      Rep.le_trans(1n+bound(q), 1n+size(~A, w), Rep.len(cs), long, codes_len(~Q, ~S, ~A, ~step, ~code, q, w, x))))

# ---- The search ----

type Ask<-Q: Data, -S: Data> is Data:
  Ask{env: Q, from: S, num: Nat, den: Nat}

def bad_words(~Q: Data, ~S: Data, ~A: Data, ~step: Q -> A -> S -> S, ~okay: Q -> A -> S -> Bool, ~gain: Q -> A -> S -> Nat, ~same: S -> S -> Bool,
  +q: Q, +x: S, +num: Nat, +d: Nat, +u: +List<A>, +v: +List<A>) -> Bool:
  +y = over(~Q, ~S, ~A, ~step, q, u, x)
  valid(~Q, ~S, ~A, ~step, ~okay, q, join(~A, u, v), x) && (same(over(~Q, ~S, ~A, ~step, q, v, y), y) &&
    Nat.is_lt(Nat.mul(d, yields(~Q, ~S, ~A, ~step, ~gain, q, v, y)), Nat.mul(num, size(~A, v))))

def bad_pair(~Q: Data, ~S: Data, ~A: Data, ~step: Q -> A -> S -> S, ~okay: Q -> A -> S -> Bool, ~gain: Q -> A -> S -> Nat, ~same: S -> S -> Bool,
  k: Ask<Q, S>, p: Fin.Both(+List<A>, +List<A>)) -> Bool:
  match k:
    case Ask{+q, +x, +num, +d}:
      (+u, +v) = p
      bad_words(~Q, ~S, ~A, ~step, ~okay, ~gain, ~same, q, x, num, d, u, v)

def none_of(~K: Data, ~P: Data, ~f: K -> P -> Bool, +k: K, ps: +List<P>) -> Bool:
  match ps:
    case Nil{}:
      True{}
    case Con{+p, r}:
      Bool.not(f(k, p)) && none_of(~K, ~P, ~f, k, r)

def none_in(~K: Data, ~P: Data, ~f: K -> P -> Bool, +k: K, ps: +List<P>, +p: P, m: Fin.In(P, p, ps), +no: M.Yes(none_of(~K, ~P, ~f, k, ps))) ->
    M.Yes(Bool.not(f(k, p))):
  match ps:
    case Nil{}:
      Empty.absurd(M.Yes(Bool.not(f(k, p))), m)
    case Con{+h, +r}:
      match m:
        case Inl{e}:
          %e : M.Yes(Bool.not(f(k, _)))
          M.left(Bool.not(f(k, h)), none_of(~K, ~P, ~f, k, r), no)
        case Inr{later}:
          none_in(~K, ~P, ~f, k, r, p, later, M.right(Bool.not(f(k, h)), none_of(~K, ~P, ~f, k, r), no))

def Hit(~K: Data, ~P: Data, ~f: K -> P -> Bool, +k: K) -> Type:
  &p:P -> M.Yes(f(k, p))

def hit_at(~K: Data, ~P: Data, ~f: K -> P -> Bool, +k: K, +p: P, b: Bool, +e: {f(k, p) == b : Bool}, +rest: Bool, +no: M.No(Bool.not(b) && rest),
  more: M.No(rest) -> Hit(~K, ~P, ~f, k)) -> Hit(~K, ~P, ~f, k):
  match b:
    case True{}:
      (p, e)
    case False{}:
      more(no)

def some_of(~K: Data, ~P: Data, ~f: K -> P -> Bool, +k: K, ps: +List<P>, +no: M.No(none_of(~K, ~P, ~f, k, ps))) -> Hit(~K, ~P, ~f, k):
  match ps:
    case Nil{}:
      Empty.absurd(Hit(~K, ~P, ~f, k), A.true_false(no))
    case Con{+p, +r}:
      hit_at(~K, ~P, ~f, k, p, f(k, p), {==}, none_of(~K, ~P, ~f, k, r), no, e => some_of(~K, ~P, ~f, k, r, e))

# ---- No short loop makes too little, so no word falls behind ----

def join_group(~A: Data, u: +List<A>, +v: +List<A>, +w: +List<A>) -> {join(~A, join(~A, u, v), w) == join(~A, u, join(~A, v, w)) : +List<A>}:
  match u:
    case Nil{}:
      {==}
    case Con{+a, +r}:
      cons_same(~A, a, join(~A, join(~A, r, v), w), join(~A, r, join(~A, v, w)), join_group(~A, r, v, w))

def front(~A: Data, n: Nat, w: +List<A>) -> +List<A>:
  match n w:
    case 1n+k Con{a, r}:
      a <> front(~A, k, r)
    case _ _:
      Nil{}

def back_of(~A: Data, n: Nat, w: +List<A>) -> +List<A>:
  match n w:
    case 0n w:
      w
    case 1n+k Nil{}:
      Nil{}
    case 1n+k Con{a, r}:
      back_of(~A, k, r)

def front_back(~A: Data, n: Nat, w: +List<A>) -> {w == join(~A, front(~A, n, w), back_of(~A, n, w)) : +List<A>}:
  match n w:
    case 0n w:
      {==}
    case 1n+k Nil{}:
      {==}
    case 1n++k Con{+a, +r}:
      cons_same(~A, a, r, join(~A, front(~A, k, r), back_of(~A, k, r)), front_back(~A, k, r))

def front_size(~A: Data, n: Nat, w: +List<A>, e: I.covers(n, size(~A, w))) -> {size(~A, front(~A, n, w)) == n : Nat}:
  match n w:
    case 0n w:
      {==}
    case 1n++k Nil{}:
      Empty.absurd({0n == 1n+k : Nat}, e)
    case 1n++k Con{+a, +r}:
      Equal.cong(Nat, Nat, z => 1n+z, size(~A, front(~A, k, r)), k, front_size(~A, k, r, e))

def letters_in(~Q: Data, ~S: Data, ~A: Data, ~step: Q -> A -> S -> S, ~okay: Q -> A -> S -> Bool, ~letters: Q -> +List<A>,
  ~listed: @+q:Q -> @+a:A -> @+y:S -> M.Yes(okay(q, a, y)) -> Fin.In(A, a, letters(q)),
  +q: Q, w: +List<A>, +x: S, n: Nat, +o: M.Yes(valid(~Q, ~S, ~A, ~step, ~okay, q, w, x)), e: I.covers(size(~A, w), n)) -> Fin.Within(A, w, n, letters(q)):
  match w n:
    case Nil{} n:
      Unit{}
    case Con{+a, +r} 0n:
      e
    case Con{+a, +r} 1n++k:
      +y = step(q, a, x)
      +b = okay(q, a, y)
      +more = valid(~Q, ~S, ~A, ~step, ~okay, q, r, y)
      (listed(q, a, y, M.left(b, more, o)), letters_in(~Q, ~S, ~A, ~step, ~okay, ~letters, ~listed, q, r, y, k, M.right(b, more, o), e))

# The pairs of words that need a look.
def pairs_of(~A: Data, +n: Nat, +us: +List<A>) -> +List<Fin.Both(+List<A>, +List<A>)>:
  Fin.pairs(+List<A>, +List<A>, Fin.lists(~A, n, us), Fin.lists(~A, n, us))

def left_out(a: Bool, b: Bool, c: Bool, no: M.Yes(Bool.not(a && (b && c))), x: M.Yes(a), y: M.Yes(b)) -> {c == False{} : Bool}:
  match a b c:
    case True{} True{} True{}:
      Empty.absurd({True{} == False{} : Bool}, M.clash(no))
    case True{} True{} False{}:
      {==}
    case False{} b c:
      Empty.absurd({c == False{} : Bool}, M.clash(x))
    case True{} False{} c:
      Empty.absurd({c == False{} : Bool}, M.clash(y))

def Fits(~Q: Data, ~S: Data, ~A: Data, ~step: Q -> A -> S -> S, ~gain: Q -> A -> S -> Nat, +q: Q, +x: S, +num: Nat, +d: Nat, +c: Nat, +w: +List<A>) -> Data:
  I.covers(Nat.mul(num, size(~A, w)), Nat.add(Nat.mul(d, yields(~Q, ~S, ~A, ~step, ~gain, q, w, x)), c))

# Without the loop v the word is shorter; with it as well as before.
def with_loop(~Q: Data, ~S: Data, ~A: Data, ~step: Q -> A -> S -> S, ~gain: Q -> A -> S -> Nat, +q: Q, +x: S, +num: Nat, +d: Nat, +c: Nat,
  +w: +List<A>, +u: +List<A>, +v: +List<A>, +t: +List<A>, +e: {w == join(~A, u, join(~A, v, t)) : +List<A>},
  +f: {over(~Q, ~S, ~A, ~step, q, v, over(~Q, ~S, ~A, ~step, q, u, x)) == over(~Q, ~S, ~A, ~step, q, u, x) : S},
  +loop: I.covers(Nat.mul(num, size(~A, v)), Nat.mul(d, yields(~Q, ~S, ~A, ~step, ~gain, q, v, over(~Q, ~S, ~A, ~step, q, u, x)))),
  +rest: Fits(~Q, ~S, ~A, ~step, ~gain, q, x, num, d, c, join(~A, u, t))) -> Fits(~Q, ~S, ~A, ~step, ~gain, q, x, num, d, c, w):
  +y = over(~Q, ~S, ~A, ~step, q, u, x)
  +a = size(~A, u)
  +b = size(~A, v)
  +m = size(~A, t)
  +ga = yields(~Q, ~S, ~A, ~step, ~gain, q, u, x)
  +gb = yields(~Q, ~S, ~A, ~step, ~gain, q, v, y)
  +gm = yields(~Q, ~S, ~A, ~step, ~gain, q, t, y)
  +es = {Equal.trans(Nat, size(~A, join(~A, u, join(~A, v, t))), Nat.add(a, size(~A, join(~A, v, t))), Nat.add(a, Nat.add(b, m)), size_join(~A, u, join(~A, v, t)),
    Equal.cong(Nat, Nat, z => Nat.add(a, z), size(~A, join(~A, v, t)), Nat.add(b, m), size_join(~A, v, t))) :
      {size(~A, join(~A, u, join(~A, v, t))) == Nat.add(a, Nat.add(b, m)) : Nat}}
  +ey = {(%Equal.sym(Nat, yields(~Q, ~S, ~A, ~step, ~gain, q, join(~A, u, join(~A, v, t)), x), Nat.add(ga, yields(~Q, ~S, ~A, ~step, ~gain, q, join(~A, v, t), y)),
        yields_join(~Q, ~S, ~A, ~step, ~gain, q, u, join(~A, v, t), x)) : {_ == Nat.add(ga, Nat.add(gb, gm)) : Nat};
      %Equal.sym(Nat, yields(~Q, ~S, ~A, ~step, ~gain, q, join(~A, v, t), y), Nat.add(gb, yields(~Q, ~S, ~A, ~step, ~gain, q, t, over(~Q, ~S, ~A, ~step, q, v, y))),
        yields_join(~Q, ~S, ~A, ~step, ~gain, q, v, t, y)) : {Nat.add(ga, _) == Nat.add(ga, Nat.add(gb, gm)) : Nat};
      %Equal.sym(S, over(~Q, ~S, ~A, ~step, q, v, y), y, f) : {Nat.add(ga, Nat.add(gb, yields(~Q, ~S, ~A, ~step, ~gain, q, t, _))) == Nat.add(ga, Nat.add(gb, gm)) : Nat};
      {==}) : {yields(~Q, ~S, ~A, ~step, ~gain, q, join(~A, u, join(~A, v, t)), x) == Nat.add(ga, Nat.add(gb, gm)) : Nat}}
  +r = {(%size_join(~A, u, t) : I.covers(Nat.mul(num, _), Nat.add(Nat.mul(d, Nat.add(ga, gm)), c));
      %yields_join(~Q, ~S, ~A, ~step, ~gain, q, u, t, x) : I.covers(Nat.mul(num, size(~A, join(~A, u, t))), Nat.add(Nat.mul(d, _), c));
      rest) : I.covers(Nat.mul(num, Nat.add(a, m)), Nat.add(Nat.mul(d, Nat.add(ga, gm)), c))}
  +r2 = {(%A.mul_add(num, a, m) : I.covers(_, Nat.add(Nat.add(Nat.mul(d, ga), Nat.mul(d, gm)), c));
      %A.mul_add(d, ga, gm) : I.covers(Nat.mul(num, Nat.add(a, m)), Nat.add(_, c));
      r) : I.covers(Nat.add(Nat.mul(num, a), Nat.mul(num, m)), Nat.add(Nat.add(Nat.mul(d, ga), Nat.mul(d, gm)), c))}
  %Equal.sym(+List<A>, w, join(~A, u, join(~A, v, t)), e) : Fits(~Q, ~S, ~A, ~step, ~gain, q, x, num, d, c, _)
  %Equal.sym(Nat, size(~A, join(~A, u, join(~A, v, t))), Nat.add(a, Nat.add(b, m)), es) :
    I.covers(Nat.mul(num, _), Nat.add(Nat.mul(d, yields(~Q, ~S, ~A, ~step, ~gain, q, join(~A, u, join(~A, v, t)), x)), c))
  %Equal.sym(Nat, yields(~Q, ~S, ~A, ~step, ~gain, q, join(~A, u, join(~A, v, t)), x), Nat.add(ga, Nat.add(gb, gm)), ey) :
    I.covers(Nat.mul(num, Nat.add(a, Nat.add(b, m))), Nat.add(Nat.mul(d, _), c))
  %Equal.sym(Nat, Nat.mul(num, Nat.add(a, Nat.add(b, m))), Nat.add(Nat.mul(num, a), Nat.mul(num, Nat.add(b, m))), A.mul_add(num, a, Nat.add(b, m))) :
    I.covers(_, Nat.add(Nat.mul(d, Nat.add(ga, Nat.add(gb, gm))), c))
  %Equal.sym(Nat, Nat.mul(num, Nat.add(b, m)), Nat.add(Nat.mul(num, b), Nat.mul(num, m)), A.mul_add(num, b, m)) :
    I.covers(Nat.add(Nat.mul(num, a), _), Nat.add(Nat.mul(d, Nat.add(ga, Nat.add(gb, gm))), c))
  %Equal.sym(Nat, Nat.mul(d, Nat.add(ga, Nat.add(gb, gm))), Nat.add(Nat.mul(d, ga), Nat.mul(d, Nat.add(gb, gm))), A.mul_add(d, ga, Nat.add(gb, gm))) :
    I.covers(Nat.add(Nat.mul(num, a), Nat.add(Nat.mul(num, b), Nat.mul(num, m))), Nat.add(_, c))
  %Equal.sym(Nat, Nat.mul(d, Nat.add(gb, gm)), Nat.add(Nat.mul(d, gb), Nat.mul(d, gm)), A.mul_add(d, gb, gm)) :
    I.covers(Nat.add(Nat.mul(num, a), Nat.add(Nat.mul(num, b), Nat.mul(num, m))), Nat.add(Nat.add(Nat.mul(d, ga), _), c))
  Calm.lin1([Nat.mul(num, a), Nat.mul(num, m), Nat.mul(d, ga), Nat.mul(d, gm), c, Nat.mul(num, b), Nat.mul(d, gb)],
    Calm.P{Calm.P{Calm.V{0n}, Calm.V{1n}}, Calm.V{5n}}, Calm.P{Calm.P{Calm.P{Calm.V{2n}, Calm.V{3n}}, Calm.V{4n}}, Calm.V{6n}},
    Calm.P{Calm.V{0n}, Calm.P{Calm.V{5n}, Calm.V{1n}}}, Calm.P{Calm.P{Calm.V{2n}, Calm.P{Calm.V{6n}, Calm.V{3n}}}, Calm.V{4n}}, {==},
    I.combine(Nat.add(Nat.mul(num, a), Nat.mul(num, m)), Nat.add(Nat.add(Nat.mul(d, ga), Nat.mul(d, gm)), c), Nat.mul(num, b), Nat.mul(d, gb), r2, loop))

# What the front of w is made of, for all of w.
def front_parts(~A: Data, +n: Nat, +w: +List<A>, +u: +List<A>, +v: +List<A>, +t: +List<A>, +e: {front(~A, n, w) == join(~A, u, join(~A, v, t)) : +List<A>}) ->
    {w == join(~A, u, join(~A, v, join(~A, t, back_of(~A, n, w)))) : +List<A>}:
  +b = back_of(~A, n, w)
  Equal.trans(+List<A>, w, join(~A, front(~A, n, w), b), join(~A, u, join(~A, v, join(~A, t, b))), front_back(~A, n, w),
    (%Equal.sym(+List<A>, front(~A, n, w), join(~A, u, join(~A, v, t)), e) : {join(~A, _, b) == join(~A, u, join(~A, v, join(~A, t, b))) : +List<A>};
      %join_group(~A, v, t, b) : {join(~A, join(~A, u, join(~A, v, t)), b) == join(~A, u, _) : +List<A>};
      join_group(~A, u, join(~A, v, t), b)))

def two_fit(~A: Data, +n: Nat, +w: +List<A>, +u: +List<A>, +v: +List<A>, +t: +List<A>, +e: {front(~A, n, w) == join(~A, u, join(~A, v, t)) : +List<A>},
  +long: I.covers(n, size(~A, w))) -> M.Both(I.covers(size(~A, u), n), I.covers(size(~A, v), n)):
  +s = {(%front_size(~A, n, w, long) : {Nat.add(size(~A, u), Nat.add(size(~A, v), size(~A, t))) == _ : Nat};
    %Equal.sym(+List<A>, front(~A, n, w), join(~A, u, join(~A, v, t)), e) : {Nat.add(size(~A, u), Nat.add(size(~A, v), size(~A, t))) == size(~A, _) : Nat};
    %size_join(~A, v, t) : {Nat.add(size(~A, u), _) == size(~A, join(~A, u, join(~A, v, t))) : Nat};
    Equal.sym(Nat, size(~A, join(~A, u, join(~A, v, t))), Nat.add(size(~A, u), size(~A, join(~A, v, t))), size_join(~A, u, join(~A, v, t)))) :
      {Nat.add(size(~A, u), Nat.add(size(~A, v), size(~A, t))) == n : Nat}}
  +env = {[size(~A, u), size(~A, v), size(~A, t)] : +List<Nat>}
  ((%s : I.covers(size(~A, u), _); Calm.lin(env, Calm.V{0n}, Calm.P{Calm.V{0n}, Calm.P{Calm.V{1n}, Calm.V{2n}}}, {==})),
   (%s : I.covers(size(~A, v), _); Calm.lin(env, Calm.V{1n}, Calm.P{Calm.V{0n}, Calm.P{Calm.V{1n}, Calm.V{2n}}}, {==})))

def shorter(~A: Data, +w: +List<A>, +u: +List<A>, +v: +List<A>, +t: +List<A>, +f: Nat, +e: {w == join(~A, u, join(~A, v, t)) : +List<A>}, +some: M.Yes(Nat.is_lt(0n, size(~A, v))),
  +le: I.covers(size(~A, w), 1n+f)) -> I.covers(size(~A, join(~A, u, t)), f):
  %Equal.sym(Nat, size(~A, join(~A, u, t)), Nat.add(size(~A, u), size(~A, t)), size_join(~A, u, t)) : I.covers(_, f)
  +le2 = {(%size_join(~A, v, t) : I.covers(Nat.add(size(~A, u), _), 1n+f);
    %size_join(~A, u, join(~A, v, t)) : I.covers(_, 1n+f);
    %e : I.covers(size(~A, _), 1n+f); le) : I.covers(Nat.add(size(~A, u), Nat.add(size(~A, v), size(~A, t))), 1n+f)}
  Calm.lin1([size(~A, u), size(~A, v), size(~A, t), f],
    Calm.P{Calm.P{Calm.V{0n}, Calm.P{Calm.V{1n}, Calm.V{2n}}}, Calm.K{1n}}, Calm.P{Calm.P{Calm.K{1n}, Calm.V{3n}}, Calm.V{1n}},
    Calm.P{Calm.V{0n}, Calm.V{2n}}, Calm.V{3n}, {==},
    I.combine(Nat.add(size(~A, u), Nat.add(size(~A, v), size(~A, t))), 1n+f, 1n, size(~A, v), le2, A.covers_of_le(1n, size(~A, v), A.succ_le_of_lt(0n, size(~A, v), some))))

def valid_apart(~Q: Data, ~S: Data, ~A: Data, ~step: Q -> A -> S -> S, ~okay: Q -> A -> S -> Bool, +q: Q, +x: S, +w: +List<A>, +u: +List<A>, +v: +List<A>, +t: +List<A>,
  +e: {w == join(~A, u, join(~A, v, t)) : +List<A>}, +f: {over(~Q, ~S, ~A, ~step, q, v, over(~Q, ~S, ~A, ~step, q, u, x)) == over(~Q, ~S, ~A, ~step, q, u, x) : S},
  +o: M.Yes(valid(~Q, ~S, ~A, ~step, ~okay, q, w, x))) ->
    M.Both(M.Yes(valid(~Q, ~S, ~A, ~step, ~okay, q, join(~A, u, v), x)), M.Yes(valid(~Q, ~S, ~A, ~step, ~okay, q, join(~A, u, t), x))):
  +y = over(~Q, ~S, ~A, ~step, q, u, x)
  +o2 = {(%e : M.Yes(valid(~Q, ~S, ~A, ~step, ~okay, q, _, x)); o) : M.Yes(valid(~Q, ~S, ~A, ~step, ~okay, q, join(~A, u, join(~A, v, t)), x))}
  +ou = valid_first(~Q, ~S, ~A, ~step, ~okay, q, u, join(~A, v, t), x, o2)
  +ol = valid_last(~Q, ~S, ~A, ~step, ~okay, q, u, join(~A, v, t), x, o2)
  (valid_join(~Q, ~S, ~A, ~step, ~okay, q, u, v, x, ou, valid_first(~Q, ~S, ~A, ~step, ~okay, q, v, t, y, ol)),
   valid_join(~Q, ~S, ~A, ~step, ~okay, q, u, t, x, ou,
     (%f : M.Yes(valid(~Q, ~S, ~A, ~step, ~okay, q, t, _)); valid_last(~Q, ~S, ~A, ~step, ~okay, q, v, t, y, ol))))

def short_fits(~Q: Data, ~S: Data, ~A: Data, ~step: Q -> A -> S -> S, ~gain: Q -> A -> S -> Nat, +q: Q, +x: S, +num: Nat, +d: Nat, +n: Nat, +w: +List<A>,
  +le: M.Yes(Nat.is_le(size(~A, w), n))) -> Fits(~Q, ~S, ~A, ~step, ~gain, q, x, num, d, Nat.mul(num, n), w):
  +g = Nat.mul(d, yields(~Q, ~S, ~A, ~step, ~gain, q, w, x))
  Rep.le_trans(Nat.mul(num, size(~A, w)), Nat.mul(num, n), Nat.add(g, Nat.mul(num, n)),
    A.covers_of_le(Nat.mul(num, size(~A, w)), Nat.mul(num, n), A.mul_le_mul_l(num, size(~A, w), n, le)),
    A.covers_of_le(Nat.mul(num, n), Nat.add(g, Nat.mul(num, n)), A.le_add_l(g, Nat.mul(num, n))))

def loop_enough(~Q: Data, ~S: Data, ~A: Data, ~step: Q -> A -> S -> S, ~okay: Q -> A -> S -> Bool, ~gain: Q -> A -> S -> Nat, ~same: S -> S -> Bool,
  ~refl: @+x:S -> M.Yes(same(x, x)), ~letters: Q -> +List<A>, ~listed: @+q:Q -> @+a:A -> @+y:S -> M.Yes(okay(q, a, y)) -> Fin.In(A, a, letters(q)),
  +q: Q, +x: S, +num: Nat, +d: Nat, +n: Nat, +u: +List<A>, +v: +List<A>,
  +no: M.Yes(none_of(~Ask<Q, S>, ~(Fin.Both(+List<A>, +List<A>)), ~(k => p => bad_pair(~Q, ~S, ~A, ~step, ~okay, ~gain, ~same, k, p)), Ask{q, x, num, d}, pairs_of(~A, n, letters(q)))),
  +o: M.Yes(valid(~Q, ~S, ~A, ~step, ~okay, q, join(~A, u, v), x)),
  +f: {over(~Q, ~S, ~A, ~step, q, v, over(~Q, ~S, ~A, ~step, q, u, x)) == over(~Q, ~S, ~A, ~step, q, u, x) : S}, +fit: M.Both(I.covers(size(~A, u), n), I.covers(size(~A, v), n))) ->
    I.covers(Nat.mul(num, size(~A, v)), Nat.mul(d, yields(~Q, ~S, ~A, ~step, ~gain, q, v, over(~Q, ~S, ~A, ~step, q, u, x)))):
  (+fu, +fv) = fit
  +y = over(~Q, ~S, ~A, ~step, q, u, x)
  +ls = Fin.lists(~A, n, letters(q))
  +g = Nat.mul(d, yields(~Q, ~S, ~A, ~step, ~gain, q, v, y))
  +quiet = {none_in(~Ask<Q, S>, ~(Fin.Both(+List<A>, +List<A>)), ~(k => p => bad_pair(~Q, ~S, ~A, ~step, ~okay, ~gain, ~same, k, p)), Ask{q, x, num, d}, pairs_of(~A, n, letters(q)), (u, v),
    Fin.in_pairs(+List<A>, +List<A>, u, v, ls, ls,
      Fin.in_lists(~A, u, n, letters(q), letters_in(~Q, ~S, ~A, ~step, ~okay, ~letters, ~listed, q, u, x, n, valid_first(~Q, ~S, ~A, ~step, ~okay, q, u, v, x, o), fu)),
      Fin.in_lists(~A, v, n, letters(q), letters_in(~Q, ~S, ~A, ~step, ~okay, ~letters, ~listed, q, v, y, n, valid_last(~Q, ~S, ~A, ~step, ~okay, q, u, v, x, o), fv))), no) :
        M.Yes(Bool.not(bad_words(~Q, ~S, ~A, ~step, ~okay, ~gain, ~same, q, x, num, d, u, v)))}
  A.covers_of_le(Nat.mul(num, size(~A, v)), g, A.le_of_lt_false(g, Nat.mul(num, size(~A, v)),
    left_out(valid(~Q, ~S, ~A, ~step, ~okay, q, join(~A, u, v), x), same(over(~Q, ~S, ~A, ~step, q, v, y), y), Nat.is_lt(g, Nat.mul(num, size(~A, v))), quiet, o,
      (%Equal.sym(S, over(~Q, ~S, ~A, ~step, q, v, y), y, f) : M.Yes(same(_, y)); refl(y)))))

def Shorts(~Q: Data, ~S: Data, ~A: Data, ~step: Q -> A -> S -> S, ~okay: Q -> A -> S -> Bool, ~gain: Q -> A -> S -> Nat, +q: Q, +x: S, +num: Nat, +d: Nat, +c: Nat, +f: Nat) -> Type:
  @+w:+List<A> -> M.Yes(valid(~Q, ~S, ~A, ~step, ~okay, q, w, x)) -> I.covers(size(~A, w), f) -> Fits(~Q, ~S, ~A, ~step, ~gain, q, x, num, d, c, w)

def cut_fits(~Q: Data, ~S: Data, ~A: Data, ~step: Q -> A -> S -> S, ~okay: Q -> A -> S -> Bool, ~gain: Q -> A -> S -> Nat, ~same: S -> S -> Bool,
  ~refl: @+x:S -> M.Yes(same(x, x)), ~letters: Q -> +List<A>, ~listed: @+q:Q -> @+a:A -> @+y:S -> M.Yes(okay(q, a, y)) -> Fin.In(A, a, letters(q)),
  +q: Q, +x: S, +num: Nat, +d: Nat, +n: Nat, +f: Nat, +w: +List<A>,
  +no: M.Yes(none_of(~Ask<Q, S>, ~(Fin.Both(+List<A>, +List<A>)), ~(k => p => bad_pair(~Q, ~S, ~A, ~step, ~okay, ~gain, ~same, k, p)), Ask{q, x, num, d}, pairs_of(~A, n, letters(q)))),
  +o: M.Yes(valid(~Q, ~S, ~A, ~step, ~okay, q, w, x)), +long: I.covers(n, size(~A, w)), +le: I.covers(size(~A, w), 1n+f),
  +u: +List<A>, +v: +List<A>, +t: +List<A>, +by: CutBy(~Q, ~S, ~A, ~step, q, x, front(~A, n, w), u, v, t),
  next: Shorts(~Q, ~S, ~A, ~step, ~okay, ~gain, q, x, num, d, Nat.mul(num, n), f)) -> Fits(~Q, ~S, ~A, ~step, ~gain, q, x, num, d, Nat.mul(num, n), w):
  (+e, +more) = by
  (+some, +g) = more
  +b = join(~A, t, back_of(~A, n, w))
  +ew = front_parts(~A, n, w, u, v, t, e)
  +va = valid_apart(~Q, ~S, ~A, ~step, ~okay, q, x, w, u, v, b, ew, g, o)
  with_loop(~Q, ~S, ~A, ~step, ~gain, q, x, num, d, Nat.mul(num, n), w, u, v, b, ew, g,
    loop_enough(~Q, ~S, ~A, ~step, ~okay, ~gain, ~same, ~refl, ~letters, ~listed, q, x, num, d, n, u, v, no, M.fst(M.Yes(valid(~Q, ~S, ~A, ~step, ~okay, q, join(~A, u, v), x)), M.Yes(valid(~Q, ~S, ~A, ~step, ~okay, q, join(~A, u, b), x)), va), g, two_fit(~A, n, w, u, v, t, e, long)),
    next(join(~A, u, b), M.snd(M.Yes(valid(~Q, ~S, ~A, ~step, ~okay, q, join(~A, u, v), x)), M.Yes(valid(~Q, ~S, ~A, ~step, ~okay, q, join(~A, u, b), x)), va), shorter(~A, w, u, v, b, f, ew, some, le)))

def cut_all(~Q: Data, ~S: Data, ~A: Data, ~step: Q -> A -> S -> S, ~okay: Q -> A -> S -> Bool, ~gain: Q -> A -> S -> Nat, ~same: S -> S -> Bool,
  ~refl: @+x:S -> M.Yes(same(x, x)), ~letters: Q -> +List<A>, ~listed: @+q:Q -> @+a:A -> @+y:S -> M.Yes(okay(q, a, y)) -> Fin.In(A, a, letters(q)),
  +q: Q, +x: S, +num: Nat, +d: Nat, +n: Nat, +f: Nat, +w: +List<A>,
  +no: M.Yes(none_of(~Ask<Q, S>, ~(Fin.Both(+List<A>, +List<A>)), ~(k => p => bad_pair(~Q, ~S, ~A, ~step, ~okay, ~gain, ~same, k, p)), Ask{q, x, num, d}, pairs_of(~A, n, letters(q)))),
  +o: M.Yes(valid(~Q, ~S, ~A, ~step, ~okay, q, w, x)), +long: I.covers(n, size(~A, w)), +le: I.covers(size(~A, w), 1n+f),
  cut: Cut(~Q, ~S, ~A, ~step, q, x, front(~A, n, w)),
  next: Shorts(~Q, ~S, ~A, ~step, ~okay, ~gain, q, x, num, d, Nat.mul(num, n), f)) -> Fits(~Q, ~S, ~A, ~step, ~gain, q, x, num, d, Nat.mul(num, n), w):
  (+u, +v, +t, by) = cut
  cut_fits(~Q, ~S, ~A, ~step, ~okay, ~gain, ~same, ~refl, ~letters, ~listed, q, x, num, d, n, f, w, no, o, long, le, u, v, t, by, next)

def fits_at(~Q: Data, ~S: Data, ~A: Data, ~step: Q -> A -> S -> S, ~okay: Q -> A -> S -> Bool, ~gain: Q -> A -> S -> Nat, ~same: S -> S -> Bool,
  ~refl: @+x:S -> M.Yes(same(x, x)), ~letters: Q -> +List<A>, ~listed: @+q:Q -> @+a:A -> @+y:S -> M.Yes(okay(q, a, y)) -> Fin.In(A, a, letters(q)),
  ~code: Q -> S -> Nat, ~bound: Q -> Nat, ~Safe: Q -> S -> Data,
  ~keep: @+q:Q -> @+a:A -> @+x:S -> Safe(q, x) -> M.Yes(okay(q, a, step(q, a, x))) -> Safe(q, step(q, a, x)),
  ~coded: @+q:Q -> @+x:S -> Safe(q, x) -> I.covers(1n+code(q, x), bound(q)),
  ~inj: @+q:Q -> @+x:S -> @+y:S -> Safe(q, x) -> Safe(q, y) -> {code(q, x) == code(q, y) : Nat} -> {x == y : S},
  +q: Q, +x: S, +num: Nat, +d: Nat, +f: Nat, +w: +List<A>,
  +no: M.Yes(none_of(~Ask<Q, S>, ~(Fin.Both(+List<A>, +List<A>)), ~(k => p => bad_pair(~Q, ~S, ~A, ~step, ~okay, ~gain, ~same, k, p)), Ask{q, x, num, d}, pairs_of(~A, bound(q), letters(q)))),
  +ok: Safe(q, x), +o: M.Yes(valid(~Q, ~S, ~A, ~step, ~okay, q, w, x)), +le: I.covers(size(~A, w), 1n+f), b: Bool, +eb: {Nat.is_le(bound(q), size(~A, w)) == b : Bool},
  next: Shorts(~Q, ~S, ~A, ~step, ~okay, ~gain, q, x, num, d, Nat.mul(num, bound(q)), f)) -> Fits(~Q, ~S, ~A, ~step, ~gain, q, x, num, d, Nat.mul(num, bound(q)), w):
  match b:
    case False{}:
      short_fits(~Q, ~S, ~A, ~step, ~gain, q, x, num, d, bound(q), w, A.lt_le(size(~A, w), bound(q), A.lt_of_le_false(bound(q), size(~A, w), eb)))
    case True{}:
      +n = bound(q)
      +long = A.covers_of_le(n, size(~A, w), eb)
      cut_all(~Q, ~S, ~A, ~step, ~okay, ~gain, ~same, ~refl, ~letters, ~listed, q, x, num, d, n, f, w, no, o, long, le,
        cut_long(~Q, ~S, ~A, ~step, ~okay, ~code, ~bound, ~Safe, ~keep, ~coded, ~inj, q, front(~A, n, w), x, ok,
          valid_first(~Q, ~S, ~A, ~step, ~okay, q, front(~A, n, w), back_of(~A, n, w), x, (%front_back(~A, n, w) : M.Yes(valid(~Q, ~S, ~A, ~step, ~okay, q, _, x)); o)),
          (%Equal.sym(Nat, size(~A, front(~A, n, w)), n, front_size(~A, n, w, long)) : I.covers(n, _); Rep.le_refl(n))), next)

def all_fit(~Q: Data, ~S: Data, ~A: Data, ~step: Q -> A -> S -> S, ~okay: Q -> A -> S -> Bool, ~gain: Q -> A -> S -> Nat, ~same: S -> S -> Bool,
  ~refl: @+x:S -> M.Yes(same(x, x)), ~letters: Q -> +List<A>, ~listed: @+q:Q -> @+a:A -> @+y:S -> M.Yes(okay(q, a, y)) -> Fin.In(A, a, letters(q)),
  ~code: Q -> S -> Nat, ~bound: Q -> Nat, ~Safe: Q -> S -> Data,
  ~keep: @+q:Q -> @+a:A -> @+x:S -> Safe(q, x) -> M.Yes(okay(q, a, step(q, a, x))) -> Safe(q, step(q, a, x)),
  ~coded: @+q:Q -> @+x:S -> Safe(q, x) -> I.covers(1n+code(q, x), bound(q)),
  ~inj: @+q:Q -> @+x:S -> @+y:S -> Safe(q, x) -> Safe(q, y) -> {code(q, x) == code(q, y) : Nat} -> {x == y : S},
  f: Nat, +q: Q, +x: S, +num: Nat, +d: Nat,
  +no: M.Yes(none_of(~Ask<Q, S>, ~(Fin.Both(+List<A>, +List<A>)), ~(k => p => bad_pair(~Q, ~S, ~A, ~step, ~okay, ~gain, ~same, k, p)), Ask{q, x, num, d}, pairs_of(~A, bound(q), letters(q)))),
  +ok: Safe(q, x), +w: +List<A>, +o: M.Yes(valid(~Q, ~S, ~A, ~step, ~okay, q, w, x)), +le: I.covers(size(~A, w), f)) -> Fits(~Q, ~S, ~A, ~step, ~gain, q, x, num, d, Nat.mul(num, bound(q)), w):
  match f:
    case 0n:
      short_fits(~Q, ~S, ~A, ~step, ~gain, q, x, num, d, bound(q), w, A.le_trans(size(~A, w), 0n, bound(q), A.le_of_covers(size(~A, w), 0n, le), A.zero_le(bound(q))))
    case 1n++g:
      fits_at(~Q, ~S, ~A, ~step, ~okay, ~gain, ~same, ~refl, ~letters, ~listed, ~code, ~bound, ~Safe, ~keep, ~coded, ~inj, q, x, num, d, g, w, no, ok, o, le,
        Nat.is_le(bound(q), size(~A, w)), {==},
        +w2 => +o2 => +le2 => all_fit(~Q, ~S, ~A, ~step, ~okay, ~gain, ~same, ~refl, ~letters, ~listed, ~code, ~bound, ~Safe, ~keep, ~coded, ~inj, g, q, x, num, d, no, ok, w2, o2, le2))

def loop_pair(~Q: Data, ~S: Data, ~A: Data, ~step: Q -> A -> S -> S, ~okay: Q -> A -> S -> Bool, ~gain: Q -> A -> S -> Nat, ~same: S -> S -> Bool,
  ~exact: @+x:S -> @+y:S -> M.Yes(same(x, y)) -> {x == y : S}, +q: Q, +x: S, +num: Nat, +d: Nat, p: Fin.Both(+List<A>, +List<A>),
  +e: M.Yes(bad_pair(~Q, ~S, ~A, ~step, ~okay, ~gain, ~same, Ask{q, x, num, d}, p))) -> Loop(~Q, ~S, ~A, ~step, ~okay, ~gain, q, x, num, d):
  (+u, +v) = p
  +y = over(~Q, ~S, ~A, ~step, q, u, x)
  +a = valid(~Q, ~S, ~A, ~step, ~okay, q, join(~A, u, v), x)
  +b = same(over(~Q, ~S, ~A, ~step, q, v, y), y)
  +c = Nat.is_lt(Nat.mul(d, yields(~Q, ~S, ~A, ~step, ~gain, q, v, y)), Nat.mul(num, size(~A, v)))
  (u, v, (M.left(a, b && c, e), (exact(over(~Q, ~S, ~A, ~step, q, v, y), y, M.left(b, c, M.right(a, b && c, e))), M.right(b, c, M.right(a, b && c, e)))))

def loop_of(~Q: Data, ~S: Data, ~A: Data, ~step: Q -> A -> S -> S, ~okay: Q -> A -> S -> Bool, ~gain: Q -> A -> S -> Nat, ~same: S -> S -> Bool,
  ~exact: @+x:S -> @+y:S -> M.Yes(same(x, y)) -> {x == y : S}, +q: Q, +x: S, +num: Nat, +d: Nat,
  h: Hit(~Ask<Q, S>, ~(Fin.Both(+List<A>, +List<A>)), ~(k => p => bad_pair(~Q, ~S, ~A, ~step, ~okay, ~gain, ~same, k, p)), Ask{q, x, num, d})) ->
    Loop(~Q, ~S, ~A, ~step, ~okay, ~gain, q, x, num, d):
  (p, e) = h
  loop_pair(~Q, ~S, ~A, ~step, ~okay, ~gain, ~same, ~exact, q, x, num, d, p, e)

# It keeps its rate or some loop it can reach makes too little.
def keeps_or_loop(~Q: Data, ~S: Data, ~A: Data, ~step: Q -> A -> S -> S, ~okay: Q -> A -> S -> Bool, ~gain: Q -> A -> S -> Nat, ~same: S -> S -> Bool,
  ~exact: @+x:S -> @+y:S -> M.Yes(same(x, y)) -> {x == y : S},
  ~refl: @+x:S -> M.Yes(same(x, x)), ~letters: Q -> +List<A>, ~listed: @+q:Q -> @+a:A -> @+y:S -> M.Yes(okay(q, a, y)) -> Fin.In(A, a, letters(q)),
  ~code: Q -> S -> Nat, ~bound: Q -> Nat, ~Safe: Q -> S -> Data,
  ~keep: @+q:Q -> @+a:A -> @+x:S -> Safe(q, x) -> M.Yes(okay(q, a, step(q, a, x))) -> Safe(q, step(q, a, x)),
  ~coded: @+q:Q -> @+x:S -> Safe(q, x) -> I.covers(1n+code(q, x), bound(q)),
  ~inj: @+q:Q -> @+x:S -> @+y:S -> Safe(q, x) -> Safe(q, y) -> {code(q, x) == code(q, y) : Nat} -> {x == y : S},
  +q: Q, +x: S, +num: Nat, +d: Nat, +ok: Safe(q, x), b: Bool,
  +eb: {none_of(~Ask<Q, S>, ~(Fin.Both(+List<A>, +List<A>)), ~(k => p => bad_pair(~Q, ~S, ~A, ~step, ~okay, ~gain, ~same, k, p)), Ask{q, x, num, d}, pairs_of(~A, bound(q), letters(q))) == b : Bool}) ->
    Keeps(~Q, ~S, ~A, ~step, ~okay, ~gain, q, x, num, d) | Loop(~Q, ~S, ~A, ~step, ~okay, ~gain, q, x, num, d):
  match b:
    case True{}:
      Inl{(Nat.mul(num, bound(q)), +w => +o =>
        all_fit(~Q, ~S, ~A, ~step, ~okay, ~gain, ~same, ~refl, ~letters, ~listed, ~code, ~bound, ~Safe, ~keep, ~coded, ~inj, size(~A, w), q, x, num, d, eb, ok, w, o, Rep.le_refl(size(~A, w))))}
    case False{}:
      Inr{loop_of(~Q, ~S, ~A, ~step, ~okay, ~gain, ~same, ~exact, q, x, num, d,
        some_of(~Ask<Q, S>, ~(Fin.Both(+List<A>, +List<A>)), ~(k => p => bad_pair(~Q, ~S, ~A, ~step, ~okay, ~gain, ~same, k, p)), Ask{q, x, num, d}, pairs_of(~A, bound(q), letters(q)), eb))}

# ---- The blocks and what the inlets owe ----
# The machine's letters are the hauls of a tick. A state is the plant's state
# and what each inlet owes; it is okay while no inlet owes an item.

# width: at least as many as there are feeds and rates. size: Calm's bound on neighbours.
type Run is Data:
  Run{plant: B.Plant, rates: +List<Rate.Rate>, width: Nat, size: Nat}

type Track is Data:
  Track{state: B.State, owes: +List<Nat>}

def owing(gs: +List<Rate.Rate>, +bs: +List<Bool>, +ls: +List<Nat>, +ds: +List<Nat>) -> +List<Nat>:
  match gs:
    case Nil{}:
      Nil{}
    case Con{g, rest}:
      owed(is_five(P.head0(ls)), g, head_bool(bs), P.head0(ds)) <> owing(rest, tail_bool(bs), P.tail0(ls), P.tail0(ds))

def none_late(gs: +List<Rate.Rate>, +ds: +List<Nat>) -> Bool:
  match gs:
    case Nil{}:
      True{}
    case Con{g, rest}:
      Nat.is_le(P.head0(ds), part_max(g)) && none_late(rest, P.tail0(ds))

def moved(q: Run, h: Haul, x: Track) -> Track:
  match q x:
    case Run{+m, +gs, k, l} Track{+s, +ds}:
      +g = h
      +n = after(m, g, s)
      Track{n, owing(gs, brings_of(g), levels_of(n), ds)}

def bool_len(bs: +List<Bool>) -> Nat:
  match bs:
    case Nil{}:
      0n
    case Con{b, r}:
      1n+bool_len(r)

def on_time(q: Run, h: Haul, x: Track) -> Bool:
  match q h x:
    case Run{m, gs, k, l} Haul{bs} Track{s, ds}:
      Nat.is_eq(bool_len(bs), k) && none_late(gs, ds)

def makes(~out: B.Live -> Nat, q: Run, h: Haul, x: Track) -> Nat:
  match q x:
    case Run{m, gs, k, l} Track{s, ds}:
      out(fed(m, h, s))

def same_track(x: Track, y: Track) -> Bool:
  match x y:
    case Track{s, ds} Track{t, es}:
      B.same_state(s, t) && M.same_nats(ds, es)

def track_exact(+x: Track, +y: Track, +e: M.Yes(same_track(x, y))) -> {x == y : Track}:
  match x y:
    case Track{+s, +ds} Track{+t, +es}:
      %B.state_sound(s, t, M.left(B.same_state(s, t), M.same_nats(ds, es), e)) : {Track{s, ds} == Track{_, es} : Track}
      %M.nats_sound(ds, es, M.right(B.same_state(s, t), M.same_nats(ds, es), e)) : {Track{s, ds} == Track{s, _} : Track}
      {==}

def track_same(+x: Track) -> M.Yes(same_track(x, x)):
  match x:
    case Track{+s, +ds}:
      M.joined(B.same_state(s, s), M.same_nats(ds, ds), B.state_same(s), M.nats_same(ds))

# ---- The letters ----

def wrap(u: Unit, bs: +List<Bool>) -> Haul:
  Haul{bs}

def hauls(q: Run) -> +List<Haul>:
  match q:
    case Run{m, gs, k, l}:
      Fin.map(~Unit, ~(+List<Bool>), ~Haul, ~wrap, Unit{}, Fin.lists(~Bool, k, [True{}, False{}]))

def bool_in(b: Bool) -> Fin.In(Bool, b, [True{}, False{}]):
  match b:
    case True{}:
      Inl{{==}}
    case False{}:
      Inr{Inl{{==}}}

def bools_in(bs: +List<Bool>, k: Nat, e: {Nat.is_eq(bool_len(bs), k) == True{} : Bool}) -> Fin.Within(Bool, bs, k, [True{}, False{}]):
  match bs k:
    case Nil{} k:
      Unit{}
    case Con{b, r} 0n:
      M.clash(e)
    case Con{+b, r} 1n+j:
      (bool_in(b), bools_in(r, j, e))

def hauls_listed(+q: Run, +h: Haul, +y: Track, +e: M.Yes(on_time(q, h, y))) -> Fin.In(Haul, h, hauls(q)):
  match q h y:
    case Run{+m, +gs, +k, +l} Haul{+bs} Track{+s, +ds}:
      Fin.in_map(~Unit, ~(+List<Bool>), ~Haul, ~wrap, Unit{}, bs, Fin.lists(~Bool, k, [True{}, False{}]),
        Fin.in_lists(~Bool, bs, k, [True{}, False{}], bools_in(bs, k, M.left(Nat.is_eq(bool_len(bs), k), none_late(gs, ds), e))))

# ---- Finitely many states ----

# What an inlet may owe takes this much room.
def debt_room(gs: +List<Rate.Rate>) -> Nat:
  match gs:
    case Nil{}:
      0n
    case Con{g, rest}:
      Nat.add(2n+part_max(g), debt_room(rest))

def Small(gs: +List<Rate.Rate>, ds: +List<Nat>) -> Data:
  match gs ds:
    case Nil{} Nil{}:
      Unit
    case Con{g, rest} Con{d, more}:
      M.Both(I.covers(d, part_max(g)), Small(rest, more))
    case _ _:
      Empty

def small_cost(gs: +List<Rate.Rate>, ds: +List<Nat>, ok: Small(gs, ds)) -> I.covers(Calm.cost(ds), debt_room(gs)):
  match gs ds:
    case Nil{} Nil{}:
      Unit{}
    case Con{+g, +rest} Con{+d, +more}:
      (a, b) = ok
      I.combine(d, part_max(g), Calm.cost(more), debt_room(rest), a, small_cost(rest, more, b))
    case Nil{} Con{d, more}:
      ok
    case Con{g, rest} Nil{}:
      Unit{}

def owing_small(gs: +List<Rate.Rate>, +bs: +List<Bool>, +ls: +List<Nat>, +ds: +List<Nat>, +e: M.Yes(none_late(gs, owing(gs, bs, ls, ds)))) ->
    Small(gs, owing(gs, bs, ls, ds)):
  match gs:
    case Nil{}:
      Unit{}
    case Con{+g, +rest}:
      +d = owed(is_five(P.head0(ls)), g, head_bool(bs), P.head0(ds))
      +a = Nat.is_le(d, part_max(g))
      +b = none_late(rest, owing(rest, tail_bool(bs), P.tail0(ls), P.tail0(ds)))
      (A.covers_of_le(d, part_max(g), M.left(a, b, e)), owing_small(rest, tail_bool(bs), P.tail0(ls), P.tail0(ds), M.right(a, b, e)))

def track_code(q: Run, x: Track) -> Nat:
  match x:
    case Track{s, ds}:
      M.number(M.put_nats(ds, B.state_bits(s)))

# The plant with nothing in the hands of its feeds.
def idle(m: B.Plant, s: B.State) -> B.Live:
  fed(m, Haul{Nil{}}, s)

def track_room(q: Run) -> Nat:
  match q:
    case Run{+m, gs, k, l}:
      1n+Nat.add(debt_room(gs), Calm.plant_need(B.live_plant(idle(m, B.State{Nil{}, Nil{}, Nil{}, 0n, False{}, False{}})), l))

def track_bound(q: Run) -> Nat:
  Rep.pow2(1n+track_room(q))

def Tracked(q: Run, x: Track) -> Data:
  match q x:
    case Run{m, gs, k, +l} Track{s, ds}:
      M.Both(Calm.Kept(l, idle(m, s)), Small(gs, ds))

def room_same(fs: +List<B.Feed>, bs: +List<Bool>, cs: +List<Bool>) -> {B.feed_room(loaded(fs, bs)) == B.feed_room(loaded(fs, cs)) : Nat}:
  match fs:
    case Nil{}:
      {==}
    case Con{B.Feed{entry, dir, back, item, rate}, +rest}:
      +b = tail_bool(bs)
      +c = tail_bool(cs)
      Equal.cong(Nat, Nat, z => 7n+z, B.feed_room(loaded(rest, b)), B.feed_room(loaded(rest, c)), room_same(rest, b, c))

def feeds_same(fs: +List<B.Feed>, bs: +List<Bool>, cs: +List<Bool>, -n: Nat, ok: Calm.Feeds(n, loaded(fs, bs))) -> Calm.Feeds(n, loaded(fs, cs)):
  match fs:
    case Nil{}:
      Unit{}
    case Con{B.Feed{entry, dir, back, item, rate}, rest}:
      (a, b) = ok
      (a, feeds_same(rest, tail_bool(bs), tail_bool(cs), n, b))

# Calm's bounds don't see what the feeds bring.
def kept_fed(m: B.Plant, +bs: +List<Bool>, +cs: +List<Bool>, +s: B.State, +l: Nat, k: Calm.Kept(l, fed(m, Haul{bs}, s))) -> Calm.Kept(l, fed(m, Haul{cs}, s)):
  match m:
    case B.Plant{+parts, +fs}:
      (p, o) = k
      (a, b) = p
      ((a, feeds_same(fs, bs, cs, List.length(&2, B.Part, parts), b)),
        (%room_same(fs, bs, cs) : Calm.StateOk(List.length(&2, B.Part, parts), l, _, s); o))

def kept_after(+k: B.Plant, r: B.After, +l: Nat, h: Calm.Kept(l, B.after(k, r))) -> Calm.Kept(l, B.Live{k, B.live_state(B.after(k, r))}):
  match r:
    case B.After{s, report}:
      h

def kept_next(m: B.Plant, h: Haul, +s: B.State, +l: Nat, k: Calm.Kept(l, idle(m, s))) -> Calm.Kept(l, idle(m, after(m, h, s))):
  match m h:
    case B.Plant{+parts, +fs} Haul{+bs}:
      +n = {B.Plant{parts, loaded(fs, bs)} : B.Plant}
      kept_fed(B.Plant{parts, fs}, bs, Nil{}, after(B.Plant{parts, fs}, Haul{bs}, s), l,
        kept_after(n, B.tick(n, s), l, Calm.step_ok(B.Live{n, s}, l, kept_fed(B.Plant{parts, fs}, Nil{}, bs, s, l, k))))

def track_keep(+q: Run, +h: Haul, +x: Track, ok: Tracked(q, x), +e: M.Yes(on_time(q, h, moved(q, h, x)))) -> Tracked(q, moved(q, h, x)):
  match q h x:
    case Run{+m, +gs, +k, +l} Haul{+bs} Track{+s, +ds}:
      (a, b) = ok
      +n = after(m, Haul{bs}, s)
      (kept_next(m, Haul{bs}, s, l, a), owing_small(gs, bs, levels_of(n), ds, M.right(Nat.is_eq(bool_len(bs), k), none_late(gs, owing(gs, bs, levels_of(n), ds)), e)))

def idle_need(m: B.Plant, s: B.State, t: B.State, +l: Nat) -> {Calm.plant_need(B.live_plant(idle(m, s)), l) == Calm.plant_need(B.live_plant(idle(m, t)), l) : Nat}:
  match m:
    case B.Plant{parts, fs}:
      {==}

def idle_state(m: B.Plant, s: B.State) -> {B.live_state(idle(m, s)) == s : B.State}:
  match m:
    case B.Plant{parts, fs}:
      {==}

def track_coded(+q: Run, +x: Track, ok: Tracked(q, x)) -> I.covers(1n+track_code(q, x), track_bound(q)):
  match q x:
    case Run{+m, +gs, +k, +l} Track{+s, +ds}:
      (a, b) = ok
      +t = {B.State{Nil{}, Nil{}, Nil{}, 0n, False{}, False{}} : B.State}
      +need = Calm.plant_need(B.live_plant(idle(m, t)), l)
      +bits = M.put_nats(ds, B.state_bits(s))
      +fit = {(%idle_state(m, s) : I.covers(M.blen(B.state_bits(_)), need);
          %idle_need(m, s, t, l) : I.covers(M.blen(B.state_bits(B.live_state(idle(m, s)))), _); Calm.kept_fits(idle(m, s), l, a)) :
        I.covers(M.blen(B.state_bits(s)), need)}
      +all = {Rep.le_trans(M.blen(bits), 1n+Nat.add(Calm.cost(ds), need), 1n+Nat.add(debt_room(gs), need), Calm.fit_nats(ds, B.state_bits(s), need, fit),
        I.combine(Calm.cost(ds), debt_room(gs), need, need, small_cost(gs, ds, b), Rep.le_refl(need))) : I.covers(M.blen(bits), 1n+Nat.add(debt_room(gs), need))}
      Rep.le_trans(1n+M.number(bits), Rep.pow2(1n+M.blen(bits)), Rep.pow2(2n+Nat.add(debt_room(gs), need)), M.number_below(bits),
        M.pow2_mono(1n+M.blen(bits), 2n+Nat.add(debt_room(gs), need), all))

def track_inj(+q: Run, +x: Track, +y: Track, a: Tracked(q, x), b: Tracked(q, y), +e: {track_code(q, x) == track_code(q, y) : Nat}) -> {x == y : Track}:
  match x y:
    case Track{+s, +ds} Track{+t, +es}:
      +n = {M.nats_inj(ds, es, B.state_bits(s), B.state_bits(t), M.number_inj(M.put_nats(ds, B.state_bits(s)), M.put_nats(es, B.state_bits(t)), e)) :
        M.Same(+List<Nat>, ds, es, B.state_bits(s), B.state_bits(t))}
      %M.fst({ds == es : +List<Nat>}, {B.state_bits(s) == B.state_bits(t) : M.Bits()}, n) : {Track{s, ds} == Track{t, _} : Track}
      %M.fst({s == t : B.State}, {Nil{} == Nil{} : M.Bits()}, B.state_bits_inj(s, t, Nil{}, Nil{}, M.snd({ds == es : +List<Nat>}, {B.state_bits(s) == B.state_bits(t) : M.Bits()}, n))) :
        {Track{s, ds} == Track{_, ds} : Track}
      {==}

# The rate num / d kept by all words, or a loop that makes too little.
def TrackKeeps(~out: B.Live -> Nat, +q: Run, +x: Track, +num: Nat, +d: Nat) -> Type:
  Keeps(~Run, ~Track, ~Haul, ~moved, ~on_time, ~(k => h => y => makes(~out, k, h, y)), q, x, num, d)

def TrackLoop(~out: B.Live -> Nat, +q: Run, +x: Track, +num: Nat, +d: Nat) -> Type:
  Loop(~Run, ~Track, ~Haul, ~moved, ~on_time, ~(k => h => y => makes(~out, k, h, y)), q, x, num, d)

def track_either(~out: B.Live -> Nat, +q: Run, +x: Track, +num: Nat, +d: Nat, +ok: Tracked(q, x)) -> TrackKeeps(~out, q, x, num, d) | TrackLoop(~out, q, x, num, d):
  keeps_or_loop(~Run, ~Track, ~Haul, ~moved, ~on_time, ~(k => h => y => makes(~out, k, h, y)), ~same_track, ~(+a => +b => +e => track_exact(a, b, e)), ~(+a => track_same(a)),
    ~hauls, ~(+k => +a => +y => e => hauls_listed(k, a, y, e)), ~track_code, ~track_bound, ~Tracked,
    ~(+k => +a => +y => o => e => track_keep(k, a, y, o, e)), ~(+k => +y => o => track_coded(k, y, o)), ~(+k => +a => +b => o => p => e => track_inj(k, a, b, o, p, e)),
    q, x, num, d, ok,
    none_of(~Ask<Run, Track>, ~(Fin.Both(+List<Haul>, +List<Haul>)), ~(k => p => bad_pair(~Run, ~Track, ~Haul, ~moved, ~on_time, ~(k => h => y => makes(~out, k, h, y)), ~same_track, k, p)),
      Ask{q, x, num, d}, pairs_of(~Haul, track_bound(q), hauls(q))), {==})

# ---- The machine says what the statement says ----

def feed_count(fs: +List<B.Feed>) -> Nat:
  match fs:
    case Nil{}:
      0n
    case Con{f, rest}:
      1n+feed_count(rest)

def rate_count(gs: +List<Rate.Rate>) -> Nat:
  match gs:
    case Nil{}:
      0n
    case Con{g, rest}:
      1n+rate_count(rest)

# The first k of bs, filled up with False.
def fitted(k: Nat, +bs: +List<Bool>) -> +List<Bool>:
  match k:
    case 0n:
      Nil{}
    case 1n+j:
      head_bool(bs) <> fitted(j, tail_bool(bs))

def fitted_len(k: Nat, +bs: +List<Bool>) -> M.Yes(Nat.is_eq(bool_len(fitted(k, bs)), k)):
  match k:
    case 0n:
      {==}
    case 1n+j:
      fitted_len(j, tail_bool(bs))

def loaded_fitted(fs: +List<B.Feed>, k: Nat, +bs: +List<Bool>, e: I.covers(feed_count(fs), k)) -> {loaded(fs, fitted(k, bs)) == loaded(fs, bs) : +List<B.Feed>}:
  match fs k:
    case Nil{} k:
      {==}
    case Con{f, rest} 0n:
      Empty.absurd({loaded(f <> rest, fitted(0n, bs)) == loaded(f <> rest, bs) : +List<B.Feed>}, e)
    case Con{B.Feed{+entry, +dir, +back, +item, rate}, +rest} 1n++j:
      Equal.cong(+List<B.Feed>, +List<B.Feed>, z => B.Feed{entry, dir, back, item, Rate.Rate{M.ones(head_bool(bs)), 0n}} <> z,
        loaded(rest, fitted(j, tail_bool(bs))), loaded(rest, tail_bool(bs)), loaded_fitted(rest, j, tail_bool(bs), e))

def owing_fitted(gs: +List<Rate.Rate>, k: Nat, +bs: +List<Bool>, +ls: +List<Nat>, +ds: +List<Nat>, e: I.covers(rate_count(gs), k)) ->
    {owing(gs, fitted(k, bs), ls, ds) == owing(gs, bs, ls, ds) : +List<Nat>}:
  match gs k:
    case Nil{} k:
      {==}
    case Con{g, rest} 0n:
      Empty.absurd({owing(g <> rest, fitted(0n, bs), ls, ds) == owing(g <> rest, bs, ls, ds) : +List<Nat>}, e)
    case Con{+g, +rest} 1n++j:
      Equal.cong(+List<Nat>, +List<Nat>, z => owed(is_five(P.head0(ls)), g, head_bool(bs), P.head0(ds)) <> z,
        owing(rest, fitted(j, tail_bool(bs)), P.tail0(ls), P.tail0(ds)), owing(rest, tail_bool(bs), P.tail0(ls), P.tail0(ds)),
        owing_fitted(rest, j, tail_bool(bs), P.tail0(ls), P.tail0(ds), e))

def Wide(m: B.Plant, +gs: +List<Rate.Rate>, +k: Nat) -> Data:
  match m:
    case B.Plant{parts, fs}:
      M.Both(I.covers(feed_count(fs), k), I.covers(rate_count(gs), k))

def wide_rates(m: B.Plant, +gs: +List<Rate.Rate>, +k: Nat, ok: Wide(m, gs, k)) -> I.covers(rate_count(gs), k):
  match m:
    case B.Plant{parts, fs}:
      (a, b) = ok
      b

def fed_fitted(m: B.Plant, +gs: +List<Rate.Rate>, +k: Nat, +bs: +List<Bool>, +s: B.State, ok: Wide(m, gs, k)) ->
    {fed(m, Haul{fitted(k, bs)}, s) == fed(m, Haul{bs}, s) : B.Live}:
  match m:
    case B.Plant{+parts, +fs}:
      (a, b) = ok
      Equal.cong(+List<B.Feed>, B.Live, z => B.Live{B.Plant{parts, z}, s}, loaded(fs, fitted(k, bs)), loaded(fs, bs), loaded_fitted(fs, k, bs, a))

def fitted_haul(+k: Nat, h: Haul) -> Haul:
  match h:
    case Haul{bs}:
      Haul{fitted(k, bs)}

def fitted_word(+k: Nat, w: +List<Haul>) -> +List<Haul>:
  match w:
    case Nil{}:
      Nil{}
    case Con{h, r}:
      fitted_haul(k, h) <> fitted_word(k, r)

def fitted_size(+k: Nat, w: +List<Haul>) -> {size(~Haul, fitted_word(k, w)) == ticks(w) : Nat}:
  match w:
    case Nil{}:
      {==}
    case Con{h, r}:
      Equal.cong(Nat, Nat, z => 1n+z, size(~Haul, fitted_word(k, r)), ticks(r), fitted_size(k, r))

def word_size(w: +List<Haul>) -> {size(~Haul, w) == ticks(w) : Nat}:
  match w:
    case Nil{}:
      {==}
    case Con{h, r}:
      Equal.cong(Nat, Nat, z => 1n+z, size(~Haul, r), ticks(r), word_size(r))

def moved_fitted(+m: B.Plant, +gs: +List<Rate.Rate>, +k: Nat, +l: Nat, +bs: +List<Bool>, +s: B.State, +ds: +List<Nat>, +ok: Wide(m, gs, k)) ->
    {moved(Run{m, gs, k, l}, Haul{fitted(k, bs)}, Track{s, ds}) == moved(Run{m, gs, k, l}, Haul{bs}, Track{s, ds}) : Track}:
  +n = after(m, Haul{bs}, s)
  %Equal.sym(B.Live, fed(m, Haul{fitted(k, bs)}, s), fed(m, Haul{bs}, s), fed_fitted(m, gs, k, bs, s, ok)) :
    {Track{B.live_state(B.step(_)), owing(gs, fitted(k, bs), levels_of(B.live_state(B.step(_))), ds)} == Track{n, owing(gs, bs, levels_of(n), ds)} : Track}
  Equal.cong(+List<Nat>, Track, z => Track{n, z}, owing(gs, fitted(k, bs), levels_of(n), ds), owing(gs, bs, levels_of(n), ds),
    owing_fitted(gs, k, bs, levels_of(n), ds, wide_rates(m, gs, k, ok)))

# ---- What a word makes ----

def yields_fitted(~out: B.Live -> Nat, w: +List<Haul>, +m: B.Plant, +gs: +List<Rate.Rate>, +k: Nat, +l: Nat, +s: B.State, +ds: +List<Nat>, +ok: Wide(m, gs, k)) ->
    {yields(~Run, ~Track, ~Haul, ~moved, ~(k => h => y => makes(~out, k, h, y)), Run{m, gs, k, l}, fitted_word(k, w), Track{s, ds}) == gained(~out, w, m, s) : Nat}:
  match w:
    case Nil{}:
      {==}
    case Con{Haul{+bs}, +r}:
      +q = {Run{m, gs, k, l} : Run}
      +h = {Haul{bs} : Haul}
      +n = after(m, h, s)
      +es = owing(gs, bs, levels_of(n), ds)
      %Equal.sym(Track, moved(q, Haul{fitted(k, bs)}, Track{s, ds}), Track{n, es}, moved_fitted(m, gs, k, l, bs, s, ds, ok)) :
        {Nat.add(out(fed(m, Haul{fitted(k, bs)}, s)), yields(~Run, ~Track, ~Haul, ~moved, ~(k => h => y => makes(~out, k, h, y)), q, fitted_word(k, r), _)) ==
          Nat.add(out(fed(m, h, s)), gained(~out, r, m, n)) : Nat}
      %Equal.sym(B.Live, fed(m, Haul{fitted(k, bs)}, s), fed(m, h, s), fed_fitted(m, gs, k, bs, s, ok)) :
        {Nat.add(out(_), yields(~Run, ~Track, ~Haul, ~moved, ~(k => h => y => makes(~out, k, h, y)), q, fitted_word(k, r), Track{n, es})) ==
          Nat.add(out(fed(m, h, s)), gained(~out, r, m, n)) : Nat}
      Equal.cong(Nat, Nat, z => Nat.add(out(fed(m, h, s)), z), yields(~Run, ~Track, ~Haul, ~moved, ~(k => h => y => makes(~out, k, h, y)), q, fitted_word(k, r), Track{n, es}),
        gained(~out, r, m, n), yields_fitted(~out, r, m, gs, k, l, n, es, ok))

def yields_gained(~out: B.Live -> Nat, w: +List<Haul>, +m: B.Plant, +gs: +List<Rate.Rate>, +k: Nat, +l: Nat, +s: B.State, +ds: +List<Nat>) ->
    {yields(~Run, ~Track, ~Haul, ~moved, ~(k => h => y => makes(~out, k, h, y)), Run{m, gs, k, l}, w, Track{s, ds}) == gained(~out, w, m, s) : Nat}:
  match w:
    case Nil{}:
      {==}
    case Con{+h, +r}:
      +n = after(m, h, s)
      +es = owing(gs, brings_of(h), levels_of(n), ds)
      Equal.cong(Nat, Nat, z => Nat.add(out(fed(m, h, s)), z), yields(~Run, ~Track, ~Haul, ~moved, ~(k => h => y => makes(~out, k, h, y)), Run{m, gs, k, l}, r, Track{n, es}),
        gained(~out, r, m, n), yields_gained(~out, r, m, gs, k, l, n, es))

# ---- One inlet of all ----

def head_nth(ls: +List<Nat>) -> {P.head0(ls) == nth_nat(ls, 0n) : Nat}:
  match ls:
    case Nil{}:
      {==}
    case Con{h, t}:
      {==}

def tail_nth(ls: +List<Nat>, k: Nat) -> {nth_nat(P.tail0(ls), k) == nth_nat(ls, 1n+k) : Nat}:
  match ls:
    case Nil{}:
      {==}
    case Con{h, t}:
      {==}

def head_bool_nth(bs: +List<Bool>) -> {head_bool(bs) == nth_bool(bs, 0n) : Bool}:
  match bs:
    case Nil{}:
      {==}
    case Con{h, t}:
      {==}

def tail_bool_nth(bs: +List<Bool>, k: Nat) -> {nth_bool(tail_bool(bs), k) == nth_bool(bs, 1n+k) : Bool}:
  match bs:
    case Nil{}:
      {==}
    case Con{h, t}:
      {==}

# What inlet i owes after the tick.
def due_at(+gs: +List<Rate.Rate>, +bs: +List<Bool>, +ls: +List<Nat>, +ds: +List<Nat>, +i: Nat) -> Nat:
  owed(is_five(nth_nat(ls, i)), nth_rate(gs, i), nth_bool(bs, i), nth_nat(ds, i))

def due_tail(+g: Rate.Rate, +rest: +List<Rate.Rate>, +bs: +List<Bool>, +ls: +List<Nat>, +ds: +List<Nat>, +k: Nat) ->
    {due_at(rest, tail_bool(bs), P.tail0(ls), P.tail0(ds), k) == due_at(g <> rest, bs, ls, ds, 1n+k) : Nat}:
  +r = nth_rate(rest, k)
  %tail_nth(ls, k) : {due_at(rest, tail_bool(bs), P.tail0(ls), P.tail0(ds), k) == owed(is_five(_), r, nth_bool(bs, 1n+k), nth_nat(ds, 1n+k)) : Nat}
  %tail_nth(ds, k) : {due_at(rest, tail_bool(bs), P.tail0(ls), P.tail0(ds), k) == owed(is_five(nth_nat(P.tail0(ls), k)), r, nth_bool(bs, 1n+k), _) : Nat}
  %tail_bool_nth(bs, k) : {due_at(rest, tail_bool(bs), P.tail0(ls), P.tail0(ds), k) == owed(is_five(nth_nat(P.tail0(ls), k)), r, _, nth_nat(P.tail0(ds), k)) : Nat}
  {==}

def due_head(+g: Rate.Rate, +rest: +List<Rate.Rate>, +bs: +List<Bool>, +ls: +List<Nat>, +ds: +List<Nat>) ->
    {owed(is_five(P.head0(ls)), g, head_bool(bs), P.head0(ds)) == due_at(g <> rest, bs, ls, ds, 0n) : Nat}:
  +x = owed(is_five(P.head0(ls)), g, head_bool(bs), P.head0(ds))
  %head_nth(ls) : {x == owed(is_five(_), g, nth_bool(bs, 0n), nth_nat(ds, 0n)) : Nat}
  %head_nth(ds) : {x == owed(is_five(P.head0(ls)), g, nth_bool(bs, 0n), _) : Nat}
  %head_bool_nth(bs) : {x == owed(is_five(P.head0(ls)), g, _, P.head0(ds)) : Nat}
  {==}

def owing_at(gs: +List<Rate.Rate>, +bs: +List<Bool>, +ls: +List<Nat>, +ds: +List<Nat>, i: Nat, e: M.Yes(Nat.is_lt(i, rate_count(gs)))) ->
    {nth_nat(owing(gs, bs, ls, ds), i) == due_at(gs, bs, ls, ds, i) : Nat}:
  match gs i:
    case Nil{} +i:
      Empty.absurd({0n == due_at(Nil{}, bs, ls, ds, i) : Nat}, A.not_lt_zero(i, e))
    case Con{+g, +rest} 0n:
      due_head(g, rest, bs, ls, ds)
    case Con{+g, +rest} 1n++k:
      Equal.trans(Nat, nth_nat(owing(rest, tail_bool(bs), P.tail0(ls), P.tail0(ds)), k), due_at(rest, tail_bool(bs), P.tail0(ls), P.tail0(ds), k), due_at(g <> rest, bs, ls, ds, 1n+k),
        owing_at(rest, tail_bool(bs), P.tail0(ls), P.tail0(ds), k, e), due_tail(g, rest, bs, ls, ds, k))

def late_at_all(gs: +List<Rate.Rate>, +ds: +List<Nat>, i: Nat, e: M.Yes(Nat.is_lt(i, rate_count(gs))), +ok: M.Yes(none_late(gs, ds))) ->
    M.Yes(Nat.is_le(nth_nat(ds, i), part_max(nth_rate(gs, i)))):
  match gs i:
    case Nil{} +i:
      Empty.absurd(M.Yes(Nat.is_le(nth_nat(ds, i), 0n)), A.not_lt_zero(i, e))
    case Con{+g, +rest} 0n:
      %head_nth(ds) : M.Yes(Nat.is_le(_, part_max(g)))
      M.left(Nat.is_le(P.head0(ds), part_max(g)), none_late(rest, P.tail0(ds)), ok)
    case Con{+g, +rest} 1n++k:
      %tail_nth(ds, k) : M.Yes(Nat.is_le(_, part_max(nth_rate(rest, k))))
      late_at_all(rest, P.tail0(ds), k, e, M.right(Nat.is_le(P.head0(ds), part_max(g)), none_late(rest, P.tail0(ds)), ok))

def LateOne(+gs: +List<Rate.Rate>, +ds: +List<Nat>, +i: Nat) -> Data:
  M.Both(M.Yes(Nat.is_lt(i, rate_count(gs))), {Nat.is_le(nth_nat(ds, i), part_max(nth_rate(gs, i))) == False{} : Bool})

def late_next(+g: Rate.Rate, +rest: +List<Rate.Rate>, +ds: +List<Nat>, h: &i:Nat -> LateOne(rest, P.tail0(ds), i)) -> &i:Nat -> LateOne(g <> rest, ds, i):
  (+k, by) = h
  (a, b) = by
  (1n+k, (a, (%tail_nth(ds, k) : {Nat.is_le(_, part_max(nth_rate(rest, k))) == False{} : Bool}; b)))

def late_pick(b: Bool, +g: Rate.Rate, +rest: +List<Rate.Rate>, +ds: +List<Nat>, +e: {Nat.is_le(P.head0(ds), part_max(g)) == b : Bool}, +no: {b && none_late(rest, P.tail0(ds)) == False{} : Bool},
  next: {none_late(rest, P.tail0(ds)) == False{} : Bool} -> &i:Nat -> LateOne(rest, P.tail0(ds), i)) -> &i:Nat -> LateOne(g <> rest, ds, i):
  match b:
    case True{}:
      late_next(g, rest, ds, next(no))
    case False{}:
      (0n, ({==}, (%head_nth(ds) : {Nat.is_le(_, part_max(g)) == False{} : Bool}; e)))

# If some inlet owes an item, here is one.
def late_one(gs: +List<Rate.Rate>, +ds: +List<Nat>, +no: {none_late(gs, ds) == False{} : Bool}) -> &i:Nat -> LateOne(gs, ds, i):
  match gs:
    case Nil{}:
      Empty.absurd(&i:Nat -> LateOne(Nil{}, ds, i), A.true_false(no))
    case Con{+g, +rest}:
      late_pick(Nat.is_le(P.head0(ds), part_max(g)), g, rest, ds, {==}, no, e => late_one(rest, P.tail0(ds), e))

# ---- A word is okay as long as every inlet keeps its guarantee ----

def Broke(+gs: +List<Rate.Rate>, +w: +List<Haul>, +m: B.Plant, +s: B.State, +ds: +List<Nat>, +i: Nat) -> Data:
  M.Both(M.Yes(Nat.is_lt(i, rate_count(gs))), {settles(seen(w, i, m, s), nth_rate(gs, i), nth_nat(ds, i)) == False{} : Bool})

def and_no(a: Bool, -b: Bool, e: {b == False{} : Bool}) -> {a && b == False{} : Bool}:
  match a:
    case True{}:
      e
    case False{}:
      {==}

def no_and(a: Bool, -b: Bool, e: {a == False{} : Bool}) -> {a && b == False{} : Bool}:
  match a:
    case True{}:
      Empty.absurd({b == False{} : Bool}, A.true_false(e))
    case False{}:
      {==}

def broke_now(+gs: +List<Rate.Rate>, +h: Haul, +r: +List<Haul>, +m: B.Plant, +s: B.State, +ds: +List<Nat>,
  x: &i:Nat -> LateOne(gs, owing(gs, brings_of(h), levels_of(after(m, h, s)), ds), i)) -> &i:Nat -> Broke(gs, h <> r, m, s, ds, i):
  (+i, by) = x
  (+a, b) = by
  +n = after(m, h, s)
  +g = nth_rate(gs, i)
  +d = due_at(gs, brings_of(h), levels_of(n), ds, i)
  (i, (a, no_and(Nat.is_le(d, part_max(g)), settles(seen(r, i, m, n), g, d),
    (%owing_at(gs, brings_of(h), levels_of(n), ds, i, a) : {Nat.is_le(_, part_max(g)) == False{} : Bool}; b))))

def broke_later(+gs: +List<Rate.Rate>, +h: Haul, +r: +List<Haul>, +m: B.Plant, +s: B.State, +ds: +List<Nat>,
  x: &i:Nat -> Broke(gs, r, m, after(m, h, s), owing(gs, brings_of(h), levels_of(after(m, h, s)), ds), i)) -> &i:Nat -> Broke(gs, h <> r, m, s, ds, i):
  (+i, by) = x
  (+a, b) = by
  +n = after(m, h, s)
  +g = nth_rate(gs, i)
  +d = due_at(gs, brings_of(h), levels_of(n), ds, i)
  (i, (a, and_no(Nat.is_le(d, part_max(g)), settles(seen(r, i, m, n), g, d),
    (%owing_at(gs, brings_of(h), levels_of(n), ds, i, a) : {settles(seen(r, i, m, n), g, _) == False{} : Bool}; b))))

def broke_at(b: Bool, +gs: +List<Rate.Rate>, +h: Haul, +r: +List<Haul>, +m: B.Plant, +s: B.State, +ds: +List<Nat>, +v: Bool,
  +e: {none_late(gs, owing(gs, brings_of(h), levels_of(after(m, h, s)), ds)) == b : Bool}, +no: {b && v == False{} : Bool},
  next: {v == False{} : Bool} -> &i:Nat -> Broke(gs, r, m, after(m, h, s), owing(gs, brings_of(h), levels_of(after(m, h, s)), ds), i)) ->
    &i:Nat -> Broke(gs, h <> r, m, s, ds, i):
  match b:
    case True{}:
      broke_later(gs, h, r, m, s, ds, next(no))
    case False{}:
      broke_now(gs, h, r, m, s, ds, late_one(gs, owing(gs, brings_of(h), levels_of(after(m, h, s)), ds), e))

def drop_true(a: Bool, -b: Bool, +t: M.Yes(a), e: {a && b == False{} : Bool}) -> {b == False{} : Bool}:
  match a:
    case True{}:
      e
    case False{}:
      Empty.absurd({b == False{} : Bool}, M.clash(t))

def group_and(a: Bool, b: Bool, -c: Bool, e: {(a && b) && c == False{} : Bool}) -> {a && (b && c) == False{} : Bool}:
  match a b:
    case True{} True{}:
      e
    case True{} False{}:
      e
    case False{} b:
      e

def not_valid(w: +List<Haul>, +m: B.Plant, +gs: +List<Rate.Rate>, +k: Nat, +l: Nat, +s: B.State, +ds: +List<Nat>, +ok: Wide(m, gs, k),
  +no: {valid(~Run, ~Track, ~Haul, ~moved, ~on_time, Run{m, gs, k, l}, fitted_word(k, w), Track{s, ds}) == False{} : Bool}) -> &i:Nat -> Broke(gs, w, m, s, ds, i):
  match w:
    case Nil{}:
      Empty.absurd(&i:Nat -> Broke(gs, Nil{}, m, s, ds, i), A.true_false(no))
    case Con{Haul{+bs}, +r}:
      +q = {Run{m, gs, k, l} : Run}
      +h = {Haul{bs} : Haul}
      +n = after(m, h, s)
      +es = owing(gs, bs, levels_of(n), ds)
      +fine = none_late(gs, es)
      +v = valid(~Run, ~Track, ~Haul, ~moved, ~on_time, q, fitted_word(k, r), Track{n, es})
      +c = Nat.is_eq(bool_len(fitted(k, bs)), k)
      +no2 = {(%moved_fitted(m, gs, k, l, bs, s, ds, ok) :
          {on_time(q, Haul{fitted(k, bs)}, _) && valid(~Run, ~Track, ~Haul, ~moved, ~on_time, q, fitted_word(k, r), _) == False{} : Bool}; no) : {(c && fine) && v == False{} : Bool}}
      broke_at(fine, gs, h, r, m, s, ds, v, {==}, drop_true(c, fine && v, fitted_len(k, bs), group_and(c, fine, v, no2)),
        e => not_valid(r, m, gs, k, l, n, es, ok, e))

def valid_at(w: +List<Haul>, +m: B.Plant, +gs: +List<Rate.Rate>, +k: Nat, +l: Nat, +s: B.State, +ds: +List<Nat>, +i: Nat, +lt: M.Yes(Nat.is_lt(i, rate_count(gs))),
  +o: M.Yes(valid(~Run, ~Track, ~Haul, ~moved, ~on_time, Run{m, gs, k, l}, w, Track{s, ds}))) -> M.Yes(settles(seen(w, i, m, s), nth_rate(gs, i), nth_nat(ds, i))):
  match w:
    case Nil{}:
      {==}
    case Con{Haul{+bs}, +r}:
      +h = {Haul{bs} : Haul}
      +n = after(m, h, s)
      +es = owing(gs, bs, levels_of(n), ds)
      +fine = none_late(gs, es)
      +c = Nat.is_eq(bool_len(bs), k)
      +v = valid(~Run, ~Track, ~Haul, ~moved, ~on_time, Run{m, gs, k, l}, r, Track{n, es})
      +g = nth_rate(gs, i)
      +d = due_at(gs, bs, levels_of(n), ds, i)
      +e = {owing_at(gs, bs, levels_of(n), ds, i, lt) : {nth_nat(es, i) == d : Nat}}
      M.joined(Nat.is_le(d, part_max(g)), settles(seen(r, i, m, n), g, d),
        (%e : M.Yes(Nat.is_le(_, part_max(g))); late_at_all(gs, es, i, lt, M.right(c, fine, M.left(c && fine, v, o)))),
        (%e : M.Yes(settles(seen(r, i, m, n), g, _)); valid_at(r, m, gs, k, l, n, es, i, lt, M.right(c && fine, v, o))))

def nothing(gs: +List<Rate.Rate>) -> +List<Nat>:
  match gs:
    case Nil{}:
      Nil{}
    case Con{g, rest}:
      0n <> nothing(rest)

def nothing_at(gs: +List<Rate.Rate>, i: Nat) -> {nth_nat(nothing(gs), i) == 0n : Nat}:
  match gs i:
    case Nil{} i:
      {==}
    case Con{g, rest} 0n:
      {==}
    case Con{g, rest} 1n+k:
      nothing_at(rest, k)

def nothing_small(gs: +List<Rate.Rate>) -> Small(gs, nothing(gs)):
  match gs:
    case Nil{}:
      Unit{}
    case Con{g, rest}:
      (Unit{}, nothing_small(rest))

# Past the last inlet nothing is guaranteed.
def free_settles(log: +List<Seen>) -> M.Yes(settles(log, Rate.Rate{0n, 0n}, 0n)):
  match log:
    case Nil{}:
      {==}
    case Con{Seen{True{}, True{}}, r}:
      free_settles(r)
    case Con{Seen{True{}, False{}}, r}:
      free_settles(r)
    case Con{Seen{False{}, True{}}, r}:
      free_settles(r)
    case Con{Seen{False{}, False{}}, r}:
      free_settles(r)

def past_rate(gs: +List<Rate.Rate>, i: Nat, e: {Nat.is_lt(i, rate_count(gs)) == False{} : Bool}) -> {nth_rate(gs, i) == Rate.Rate{0n, 0n} : Rate.Rate}:
  match gs i:
    case Nil{} i:
      {==}
    case Con{g, rest} 0n:
      Empty.absurd({g == Rate.Rate{0n, 0n} : Rate.Rate}, A.true_false(e))
    case Con{g, rest} 1n+k:
      past_rate(rest, k, e)

def valid_settles(b: Bool, +w: +List<Haul>, +m: B.Plant, +gs: +List<Rate.Rate>, +k: Nat, +l: Nat, +s: B.State, +i: Nat, +lt: {Nat.is_lt(i, rate_count(gs)) == b : Bool},
  +o: M.Yes(valid(~Run, ~Track, ~Haul, ~moved, ~on_time, Run{m, gs, k, l}, w, Track{s, nothing(gs)}))) -> M.Yes(settles(seen(w, i, m, s), nth_rate(gs, i), 0n)):
  match b:
    case True{}:
      %nothing_at(gs, i) : M.Yes(settles(seen(w, i, m, s), nth_rate(gs, i), _))
      valid_at(w, m, gs, k, l, s, nothing(gs), i, lt, o)
    case False{}:
      %Equal.sym(Rate.Rate, nth_rate(gs, i), Rate.Rate{0n, 0n}, past_rate(gs, i, lt)) : M.Yes(settles(seen(w, i, m, s), _, 0n))
      free_settles(seen(w, i, m, s))

def valid_fair(+w: +List<Haul>, +m: B.Plant, +gs: +List<Rate.Rate>, +k: Nat, +l: Nat, +s: B.State,
  +o: M.Yes(valid(~Run, ~Track, ~Haul, ~moved, ~on_time, Run{m, gs, k, l}, w, Track{s, nothing(gs)}))) -> Fair(gs, w, m, s):
  +i => settled_enough(nth_rate(gs, i), seen(w, i, m, s), valid_settles(Nat.is_lt(i, rate_count(gs)), w, m, gs, k, l, s, i, {==}, o))

def broke_never(r: Rate.Rate, +log: +List<Seen>, +no: {settles(log, r, 0n) == False{} : Bool}, h: Enough(r, log)) -> Empty:
  match r:
    case Rate.Rate{+n, +p}:
      A.true_false(Equal.trans(Bool, True{}, settles(log, Rate.Rate{n, p}, 0n), False{},
        Equal.sym(Bool, settles(log, Rate.Rate{n, p}, 0n), True{}, enough_settled(Rate.Rate{n, p}, log, settles(log, Rate.Rate{n, p}, 0n), {==}, h)), no))

def fair_broke(+gs: +List<Rate.Rate>, +w: +List<Haul>, +m: B.Plant, +s: B.State, x: &i:Nat -> Broke(gs, w, m, s, nothing(gs), i), h: Fair(gs, w, m, s)) -> Empty:
  (+i, by) = x
  (a, b) = by
  broke_never(nth_rate(gs, i), seen(w, i, m, s), (%nothing_at(gs, i) : {settles(seen(w, i, m, s), nth_rate(gs, i), _) == False{} : Bool}; b), h(i))

# ---- Both ways ----

def runs_say(~out: B.Live -> Nat, b: Bool, +num: Nat, +d: Nat, +n: Nat, +gs: +List<Rate.Rate>, +m: B.Plant, +s: B.State, +k: Nat, +l: Nat, +ok: Wide(m, gs, k), +c: Nat, +w: +List<Haul>,
  +e: {valid(~Run, ~Track, ~Haul, ~moved, ~on_time, Run{m, gs, k, l}, fitted_word(k, w), Track{s, nothing(gs)}) == b : Bool},
  all: M.Yes(valid(~Run, ~Track, ~Haul, ~moved, ~on_time, Run{m, gs, k, l}, fitted_word(k, w), Track{s, nothing(gs)})) ->
    I.covers(Nat.mul(num, size(~Haul, fitted_word(k, w))),
      Nat.add(Nat.mul(Nat.mul(d, n), yields(~Run, ~Track, ~Haul, ~moved, ~(k => h => y => makes(~out, k, h, y)), Run{m, gs, k, l}, fitted_word(k, w), Track{s, nothing(gs)})), c)),
  h: Fair(gs, w, m, s)) -> I.covers(Nat.mul(num, ticks(w)), Nat.add(Nat.mul(d, Nat.mul(n, gained(~out, w, m, s))), c)):
  match b:
    case True{}:
      %A.mul_assoc(d, n, gained(~out, w, m, s)) : I.covers(Nat.mul(num, ticks(w)), Nat.add(_, c))
      %fitted_size(k, w) : I.covers(Nat.mul(num, _), Nat.add(Nat.mul(Nat.mul(d, n), gained(~out, w, m, s)), c))
      %yields_fitted(~out, w, m, gs, k, l, s, nothing(gs), ok) : I.covers(Nat.mul(num, size(~Haul, fitted_word(k, w))), Nat.add(Nat.mul(Nat.mul(d, n), _), c))
      all(e)
    case False{}:
      Empty.absurd(I.covers(Nat.mul(num, ticks(w)), Nat.add(Nat.mul(d, Nat.mul(n, gained(~out, w, m, s))), c)),
        fair_broke(gs, w, m, s, not_valid(w, m, gs, k, l, s, nothing(gs), ok, e), h))

def track_sure(~out: B.Live -> Nat, +r: Rate.Rate, +n: Nat, +gs: +List<Rate.Rate>, +m: B.Plant, +s: B.State, +k: Nat, +l: Nat, +ok: Wide(m, gs, k),
  h: TrackKeeps(~out, Run{m, gs, k, l}, Track{s, nothing(gs)}, Rate.num(r), Nat.mul(Rate.den(r), n))) -> sure(~out, r, n, gs, m, s):
  (+c, all) = h
  (c, +w => f => runs_say(~out, valid(~Run, ~Track, ~Haul, ~moved, ~on_time, Run{m, gs, k, l}, fitted_word(k, w), Track{s, nothing(gs)}), Rate.num(r), Rate.den(r), n, gs, m, s, k, l, ok, c, w,
    {==}, all(fitted_word(k, w)), f))

def sure_track(~out: B.Live -> Nat, +r: Rate.Rate, +n: Nat, +gs: +List<Rate.Rate>, +m: B.Plant, +s: B.State, +k: Nat, +l: Nat,
  h: sure(~out, r, n, gs, m, s)) -> TrackKeeps(~out, Run{m, gs, k, l}, Track{s, nothing(gs)}, Rate.num(r), Nat.mul(Rate.den(r), n)):
  (+c, all) = h
  (c, +w => +o =>
    (%Equal.sym(Nat, Nat.mul(Nat.mul(Rate.den(r), n), yields(~Run, ~Track, ~Haul, ~moved, ~(k => h => y => makes(~out, k, h, y)), Run{m, gs, k, l}, w, Track{s, nothing(gs)})),
        Nat.mul(Rate.den(r), Nat.mul(n, yields(~Run, ~Track, ~Haul, ~moved, ~(k => h => y => makes(~out, k, h, y)), Run{m, gs, k, l}, w, Track{s, nothing(gs)}))),
        A.mul_assoc(Rate.den(r), n, yields(~Run, ~Track, ~Haul, ~moved, ~(k => h => y => makes(~out, k, h, y)), Run{m, gs, k, l}, w, Track{s, nothing(gs)}))) :
        I.covers(Nat.mul(Rate.num(r), size(~Haul, w)), Nat.add(_, c));
     %Equal.sym(Nat, size(~Haul, w), ticks(w), word_size(w)) : I.covers(Nat.mul(Rate.num(r), _),
        Nat.add(Nat.mul(Rate.den(r), Nat.mul(n, yields(~Run, ~Track, ~Haul, ~moved, ~(k => h => y => makes(~out, k, h, y)), Run{m, gs, k, l}, w, Track{s, nothing(gs)}))), c));
     %Equal.sym(Nat, yields(~Run, ~Track, ~Haul, ~moved, ~(k => h => y => makes(~out, k, h, y)), Run{m, gs, k, l}, w, Track{s, nothing(gs)}), gained(~out, w, m, s),
        yields_gained(~out, w, m, gs, k, l, s, nothing(gs))) : I.covers(Nat.mul(Rate.num(r), ticks(w)), Nat.add(Nat.mul(Rate.den(r), Nat.mul(n, _)), c));
     all(w, valid_fair(w, m, gs, k, l, s, o))))

# ---- One connection, one guarantee, one luck: decided ----

# A loop that makes less than r / n a tick while every inlet brings what gs guarantees.
def slow_loop(~out: B.Live -> Nat, +r: Rate.Rate, +n: Nat, +gs: +List<Rate.Rate>, +l: Nat, x: B.Live) -> Type:
  match x:
    case B.Live{B.Plant{+parts, +fs}, +s}:
      TrackLoop(~out, Run{B.Plant{parts, fs}, gs, Nat.add(feed_count(fs), rate_count(gs)), l}, Track{s, nothing(gs)}, Rate.num(r), Nat.mul(Rate.den(r), n))

def Ready(+l: Nat, x: B.Live) -> Data:
  match x:
    case B.Live{m, s}:
      Calm.Kept(l, idle(m, s))

def wide_run(+parts: +List<B.Part>, +fs: +List<B.Feed>, +gs: +List<Rate.Rate>) -> Wide(B.Plant{parts, fs}, gs, Nat.add(feed_count(fs), rate_count(gs))):
  (Calm.lin([feed_count(fs), rate_count(gs)], Calm.V{0n}, Calm.P{Calm.V{0n}, Calm.V{1n}}, {==}),
    Calm.lin([feed_count(fs), rate_count(gs)], Calm.V{1n}, Calm.P{Calm.V{0n}, Calm.V{1n}}, {==}))

def from_either(~out: B.Live -> Nat, +r: Rate.Rate, +n: Nat, +gs: +List<Rate.Rate>, +m: B.Plant, +s: B.State, +k: Nat, +l: Nat, +ok: Wide(m, gs, k),
  h: TrackKeeps(~out, Run{m, gs, k, l}, Track{s, nothing(gs)}, Rate.num(r), Nat.mul(Rate.den(r), n)) |
    TrackLoop(~out, Run{m, gs, k, l}, Track{s, nothing(gs)}, Rate.num(r), Nat.mul(Rate.den(r), n))) ->
      sure(~out, r, n, gs, m, s) | TrackLoop(~out, Run{m, gs, k, l}, Track{s, nothing(gs)}, Rate.num(r), Nat.mul(Rate.den(r), n)):
  match h:
    case Inl{a}:
      Inl{track_sure(~out, r, n, gs, m, s, k, l, ok, a)}
    case Inr{b}:
      Inr{b}

def sure_or_slow(~out: B.Live -> Nat, +r: Rate.Rate, +n: Nat, +gs: +List<Rate.Rate>, +l: Nat, x: B.Live, ok: Ready(l, x)) ->
    sure_from(~out, r, n, gs, x) | slow_loop(~out, r, n, gs, l, x):
  match x:
    case B.Live{B.Plant{+parts, +fs}, +s}:
      +k = Nat.add(feed_count(fs), rate_count(gs))
      from_either(~out, r, n, gs, B.Plant{parts, fs}, s, k, l, wide_run(parts, fs, gs),
        track_either(~out, Run{B.Plant{parts, fs}, gs, k, l}, Track{s, nothing(gs)}, Rate.num(r), Nat.mul(Rate.den(r), n), (ok, nothing_small(gs))))

def slow_not_sure(~out: B.Live -> Nat, +r: Rate.Rate, +n: Nat, +gs: +List<Rate.Rate>, +l: Nat, x: B.Live, w: slow_loop(~out, r, n, gs, l, x), h: sure_from(~out, r, n, gs, x)) -> Empty:
  match x:
    case B.Live{B.Plant{+parts, +fs}, +s}:
      +k = Nat.add(feed_count(fs), rate_count(gs))
      loop_fails(~Run, ~Track, ~Haul, ~moved, ~on_time, ~(k => h => y => makes(~out, k, h, y)), Run{B.Plant{parts, fs}, gs, k, l}, Track{s, nothing(gs)}, Rate.num(r), Nat.mul(Rate.den(r), n),
        w, sure_track(~out, r, n, gs, B.Plant{parts, fs}, s, k, l, h))

# ---- A design's start fits ----

def feeds_loaded(fs: +List<B.Feed>, +bs: +List<Bool>, -n: Nat, ok: Calm.Feeds(n, fs)) -> Calm.Feeds(n, loaded(fs, bs)):
  match fs:
    case Nil{}:
      Unit{}
    case Con{B.Feed{entry, dir, back, item, rate}, rest}:
      (a, b) = ok
      (a, feeds_loaded(rest, tail_bool(bs), n, b))

def zeros_loaded(fs: +List<B.Feed>, +bs: +List<Bool>) -> {B.zeros(loaded(fs, bs)) == B.zeros(fs) : +List<Nat>}:
  match fs:
    case Nil{}:
      {==}
    case Con{B.Feed{entry, dir, back, item, rate}, rest}:
      Equal.cong(+List<Nat>, +List<Nat>, z => 0n <> z, B.zeros(loaded(rest, tail_bool(bs))), B.zeros(rest), zeros_loaded(rest, tail_bool(bs)))

def site_ready(s: B.Site, l: B.Luck, +tm: M.Timing, +fault: Bool, +w: Nat, ok: Calm.SiteOk(s), t: Calm.TightSite(w, s)) ->
    Ready(w, B.Live{B.plant_of(s, tm, l), B.start(s, l, fault)}):
  match s l:
    case B.Site{+places, +feeds, +nodes, +own} B.Luck{+orders, +used}:
      +fs = {loaded(feeds, Nil{}) : +List<B.Feed>}
      %zeros_loaded(feeds, Nil{}) :
        Calm.Kept(w, B.Live{B.Plant{B.trays(B.has_tray(places), B.parts(places, 0n, places, tm, B.power(places, nodes, own), orders), places, orders), fs},
          B.State{B.cells(places, 0n, places, orders, used), B.order(places, 0n), _, 0n, False{}, fault}})
      Calm.start_ok(B.Site{places, fs, nodes, own}, B.Luck{orders, used}, tm, fault, w, feeds_loaded(feeds, Nil{}, B.tlen(places), ok), t)

def init_ready(+j: B.Job) -> Ready(Calm.wide(j), B.init(j)):
  match j:
    case B.Job{+d, +tm, +l}:
      site_ready(B.site(d), l, tm, Bool.not(B.placed(d)) || B.dock_short(B.site(d), l), Calm.size_of(B.site(d)), Calm.site_ok(d), Calm.tight_site(B.site(d)))

# ---- The two halves of the law ----

# d in the connection it has: a loop with too little silicon under Nominal
# timing, or with too little work under Float.
def Slow(+q: Rate.Request, +n: Nat, +d: B.Design, +gs: +List<Rate.Rate>, +l: B.Luck) -> Type:
  slow_loop(~B.silicon, Rate.per_tick(T.wanted_of(q)), n, gs, Calm.wide(B.Job{d, M.Nominal{}, l}), B.init(B.Job{d, M.Nominal{}, l})) |
    slow_loop(~(x => T.work_on(~B.Live, ~B.step, ~L.dial, x)), Rate.per_tick(T.labour(T.wanted_of(q))), n, gs, Calm.wide(B.Job{d, M.Float{}, l}), B.init(B.Job{d, M.Float{}, l}))

def both_or(-A: Type, -B: Type, -X: Type, -Y: Type, a: A | X, b: B | Y) -> (A & B) | (X | Y):
  match a:
    case Inr{x}:
      Inr{Inl{x}}
    case Inl{u}:
      match b:
        case Inr{y}:
          Inr{Inr{y}}
        case Inl{v}:
          Inl{(u, v)}

def holds_or_slow(+q: Rate.Request, +n: Nat, +d: B.Design, +gs: +List<Rate.Rate>, +l: B.Luck) -> holds(L.Filed{}, q, n, d, gs, l) | Slow(q, n, d, gs, l):
  +j = {B.Job{d, M.Nominal{}, l} : B.Job}
  +k = {B.Job{d, M.Float{}, l} : B.Job}
  +r = Rate.per_tick(T.wanted_of(q))
  +t = Rate.per_tick(T.labour(T.wanted_of(q)))
  both_or(sure_from(~B.silicon, r, n, gs, B.init(j)), sure_from(~(x => T.work_on(~B.Live, ~B.step, ~L.dial, x)), t, n, gs, B.init(k)),
    slow_loop(~B.silicon, r, n, gs, Calm.wide(j), B.init(j)), slow_loop(~(x => T.work_on(~B.Live, ~B.step, ~L.dial, x)), t, n, gs, Calm.wide(k), B.init(k)),
    sure_or_slow(~B.silicon, r, n, gs, Calm.wide(j), B.init(j), init_ready(j)),
    sure_or_slow(~(x => T.work_on(~B.Live, ~B.step, ~L.dial, x)), t, n, gs, Calm.wide(k), B.init(k), init_ready(k)))

def slow_not_holds(+q: Rate.Request, +n: Nat, +d: B.Design, +gs: +List<Rate.Rate>, +l: B.Luck, w: Slow(q, n, d, gs, l), h: holds(L.Filed{}, q, n, d, gs, l)) -> Empty:
  match w:
    case Inl{x}:
      (a, b) = h
      slow_not_sure(~B.silicon, Rate.per_tick(T.wanted_of(q)), n, gs, Calm.wide(B.Job{d, M.Nominal{}, l}), B.init(B.Job{d, M.Nominal{}, l}), x, a)
    case Inr{y}:
      (a, b) = h
      slow_not_sure(~(x => T.work_on(~B.Live, ~B.step, ~L.dial, x)), Rate.per_tick(T.labour(T.wanted_of(q))), n, gs, Calm.wide(B.Job{d, M.Float{}, l}), B.init(B.Job{d, M.Float{}, l}), y, b)

# ---- Finitely many lucks ----
# TimingBlocks compares two lucks block by block. Here every order and every
# start of every block stands for itself, so the list below misses no luck.

def starts_with(+cs: +List<Nat>, rows: +List<B.Row>, +tail: +List<TB.Choice>) -> +List<TB.Choice>:
  match rows:
    case Nil{}:
      tail
    case Con{B.Row{us}, r}:
      TB.Choice{cs, us} <> starts_with(cs, r, tail)

def choices(+t: B.Tile, +places: +List<B.Tile>, rows: +List<B.Row>) -> +List<TB.Choice>:
  match rows:
    case Nil{}:
      Nil{}
    case Con{B.Row{+cs}, r}:
      starts_with(cs, TB.starts_if(TB.counts(B.block_of(t)), TB.len_ways(B.permute(cs, TB.near_of(t, places)))), choices(t, places, r))

def if_self(tray: Bool, +ws: +List<B.Way>) -> M.Yes(TB.same_if(tray, ws, ws)):
  match tray:
    case True{}:
      B.ways_same(ws)
    case False{}:
      {==}

def alike_self(+t: B.Tile, +k: Nat, +places: +List<B.Tile>, +on: +List<Bool>, +tray: Bool, +ws: +List<B.Way>, +us: +List<Nat>) -> M.Yes(TB.alike(t, k, places, on, tray, ws, us, ws, us)):
  +a = TB.tile_part(t, k, places, on, tray, M.Nominal{}, ws)
  +b = TB.tile_part(t, k, places, on, tray, M.Float{}, ws)
  +c = TB.tile_cell(t, ws, us)
  +d = TB.same_if(tray, ws, ws)
  M.joined(B.same_part(a, a), B.same_part(b, b) && (B.same_cell(c, c) && d), B.part_same(a),
    M.joined(B.same_part(b, b), B.same_cell(c, c) && d, B.part_same(b), M.joined(B.same_cell(c, c), d, B.cell_same(c), if_self(tray, ws))))

def or_left(a: Bool, -b: Bool, e: M.Yes(a)) -> M.Yes(a || b):
  match a:
    case True{}:
      {==}
    case False{}:
      Empty.absurd(M.Yes(b), M.clash(e))

def or_right(a: Bool, -b: Bool, e: M.Yes(b)) -> M.Yes(a || b):
  match a:
    case True{}:
      {==}
    case False{}:
      e

# One more choice at the front, or many, hide nothing.
def hit_after(+t: B.Tile, +k: Nat, +places: +List<B.Tile>, +on: +List<Bool>, +tray: Bool, +ws: +List<B.Way>, +us: +List<Nat>, +cs: +List<Nat>, rows: +List<B.Row>, +tail: +List<TB.Choice>,
  ok: M.Yes(TB.hit(t, k, places, on, tray, ws, us, tail))) -> M.Yes(TB.hit(t, k, places, on, tray, ws, us, starts_with(cs, rows, tail))):
  match rows:
    case Nil{}:
      ok
    case Con{B.Row{+vs}, +r}:
      or_right(TB.like(t, k, places, on, tray, ws, us, TB.Choice{cs, vs}), TB.hit(t, k, places, on, tray, ws, us, starts_with(cs, r, tail)),
        hit_after(t, k, places, on, tray, ws, us, cs, r, tail, ok))

def starts_after(+t: B.Tile, +k: Nat, +places: +List<B.Tile>, +on: +List<Bool>, +tray: Bool, +ws: +List<B.Way>, all: +List<B.Row>, +cs: +List<Nat>, +rows: +List<B.Row>, +tail: +List<TB.Choice>,
  +ok: M.Yes(TB.starts_hit(t, k, places, on, tray, ws, all, tail))) -> M.Yes(TB.starts_hit(t, k, places, on, tray, ws, all, starts_with(cs, rows, tail))):
  match all:
    case Nil{}:
      {==}
    case Con{B.Row{+us}, +r}:
      +a = TB.hit(t, k, places, on, tray, ws, us, tail)
      +b = TB.starts_hit(t, k, places, on, tray, ws, r, tail)
      M.joined(TB.hit(t, k, places, on, tray, ws, us, starts_with(cs, rows, tail)), TB.starts_hit(t, k, places, on, tray, ws, r, starts_with(cs, rows, tail)),
        hit_after(t, k, places, on, tray, ws, us, cs, rows, tail, M.left(a, b, ok)), starts_after(t, k, places, on, tray, ws, r, cs, rows, tail, M.right(a, b, ok)))

def orders_after(+t: B.Tile, +k: Nat, +places: +List<B.Tile>, +on: +List<Bool>, +tray: Bool, all: +List<B.Row>, +cs: +List<Nat>, +rows: +List<B.Row>, +tail: +List<TB.Choice>,
  +ok: M.Yes(TB.orders_hit(t, k, places, on, tray, all, tail))) -> M.Yes(TB.orders_hit(t, k, places, on, tray, all, starts_with(cs, rows, tail))):
  match all:
    case Nil{}:
      {==}
    case Con{B.Row{+ds}, +r}:
      +ws = B.permute(ds, TB.near_of(t, places))
      +ss = TB.starts_if(TB.counts(B.block_of(t)), TB.len_ways(ws))
      +a = TB.starts_hit(t, k, places, on, tray, ws, ss, tail)
      +b = TB.orders_hit(t, k, places, on, tray, r, tail)
      M.joined(TB.starts_hit(t, k, places, on, tray, ws, ss, starts_with(cs, rows, tail)), TB.orders_hit(t, k, places, on, tray, r, starts_with(cs, rows, tail)),
        starts_after(t, k, places, on, tray, ws, ss, cs, rows, tail, M.left(a, b, ok)), orders_after(t, k, places, on, tray, r, cs, rows, tail, M.right(a, b, ok)))

def one_more(+t: B.Tile, +k: Nat, +places: +List<B.Tile>, +on: +List<Bool>, +tray: Bool, +ws: +List<B.Way>, all: +List<B.Row>, +c: TB.Choice, +tail: +List<TB.Choice>,
  +ok: M.Yes(TB.starts_hit(t, k, places, on, tray, ws, all, tail))) -> M.Yes(TB.starts_hit(t, k, places, on, tray, ws, all, c <> tail)):
  match all:
    case Nil{}:
      {==}
    case Con{B.Row{+us}, +r}:
      +a = TB.hit(t, k, places, on, tray, ws, us, tail)
      +b = TB.starts_hit(t, k, places, on, tray, ws, r, tail)
      M.joined(TB.like(t, k, places, on, tray, ws, us, c) || a, TB.starts_hit(t, k, places, on, tray, ws, r, c <> tail),
        or_right(TB.like(t, k, places, on, tray, ws, us, c), a, M.left(a, b, ok)), one_more(t, k, places, on, tray, ws, r, c, tail, M.right(a, b, ok)))

# Every start of rows is there.
def starts_self(+t: B.Tile, +k: Nat, +places: +List<B.Tile>, +on: +List<Bool>, +tray: Bool, +cs: +List<Nat>, rows: +List<B.Row>, +tail: +List<TB.Choice>) ->
    M.Yes(TB.starts_hit(t, k, places, on, tray, B.permute(cs, TB.near_of(t, places)), rows, starts_with(cs, rows, tail))):
  match rows:
    case Nil{}:
      {==}
    case Con{B.Row{+us}, +r}:
      +ws = B.permute(cs, TB.near_of(t, places))
      +c = {TB.Choice{cs, us} : TB.Choice}
      +more = starts_with(cs, r, tail)
      M.joined(TB.like(t, k, places, on, tray, ws, us, c) || TB.hit(t, k, places, on, tray, ws, us, more), TB.starts_hit(t, k, places, on, tray, ws, r, c <> more),
        or_left(TB.like(t, k, places, on, tray, ws, us, c), TB.hit(t, k, places, on, tray, ws, us, more), alike_self(t, k, places, on, tray, ws, us)),
        one_more(t, k, places, on, tray, ws, r, c, more, starts_self(t, k, places, on, tray, cs, r, tail)))

def choices_hit(+t: B.Tile, +k: Nat, +places: +List<B.Tile>, +on: +List<Bool>, +tray: Bool, rows: +List<B.Row>) -> M.Yes(TB.orders_hit(t, k, places, on, tray, rows, choices(t, places, rows))):
  match rows:
    case Nil{}:
      {==}
    case Con{B.Row{+cs}, +r}:
      +ws = B.permute(cs, TB.near_of(t, places))
      +ss = TB.starts_if(TB.counts(B.block_of(t)), TB.len_ways(ws))
      +tail = choices(t, places, r)
      M.joined(TB.starts_hit(t, k, places, on, tray, ws, ss, starts_with(cs, ss, tail)), TB.orders_hit(t, k, places, on, tray, r, starts_with(cs, ss, tail)),
        starts_self(t, k, places, on, tray, cs, ss, tail), orders_after(t, k, places, on, tray, r, cs, ss, tail, choices_hit(t, k, places, on, tray, r)))

def all_reps(ps: +List<B.Tile>, +places: +List<B.Tile>) -> +List<TB.Reps>:
  match ps:
    case Nil{}:
      Nil{}
    case Con{+t, rest}:
      TB.Reps{choices(t, places, TB.codes_of(TB.len_ways(TB.near_of(t, places))))} <> all_reps(rest, places)

def all_reps_ok(ps: +List<B.Tile>, +k: Nat, +places: +List<B.Tile>, +on: +List<Bool>, +tray: Bool) -> M.Yes(TB.tiles_ok(ps, k, places, on, tray, all_reps(ps, places))):
  match ps:
    case Nil{}:
      {==}
    case Con{+t, +rest}:
      +rows = TB.codes_of(TB.len_ways(TB.near_of(t, places)))
      M.joined(TB.orders_hit(t, k, places, on, tray, rows, choices(t, places, rows)), TB.tiles_ok(rest, 1n+k, places, on, tray, all_reps(rest, places)),
        choices_hit(t, k, places, on, tray, rows), all_reps_ok(rest, 1n+k, places, on, tray))

def site_reps(s: B.Site) -> +List<TB.Reps>:
  match s:
    case B.Site{+places, feeds, nodes, own}:
      all_reps(places, places)

def site_reps_ok(s: B.Site) -> M.Yes(TB.site_ok(s, site_reps(s))):
  match s:
    case B.Site{+places, feeds, nodes, own}:
      all_reps_ok(places, 0n, places, B.power(places, nodes, own), B.has_tray(places))

def reps_luck(r: TB.Reps) -> B.Luck:
  match r:
    case TB.Reps{cs}:
      TB.luck_from(cs)

def holds_as(+q: Rate.Request, +n: Nat, +d: B.Design, +gs: +List<Rate.Rate>, +l: B.Luck, +m: B.Luck,
  +a: {B.init(B.Job{d, M.Nominal{}, l}) == B.init(B.Job{d, M.Nominal{}, m}) : B.Live}, +b: {B.init(B.Job{d, M.Float{}, l}) == B.init(B.Job{d, M.Float{}, m}) : B.Live},
  h: holds(L.Filed{}, q, n, d, gs, m)) -> holds(L.Filed{}, q, n, d, gs, l):
  (x, y) = h
  ((%Equal.sym(B.Live, B.init(B.Job{d, M.Nominal{}, l}), B.init(B.Job{d, M.Nominal{}, m}), a) : sure_from(~B.silicon, Rate.per_tick(T.wanted_of(q)), n, gs, _); x),
   (%Equal.sym(B.Live, B.init(B.Job{d, M.Float{}, l}), B.init(B.Job{d, M.Float{}, m}), b) :
      sure_from(~(x => T.work_on(~B.Live, ~B.step, ~L.dial, x)), Rate.per_tick(T.labour(T.wanted_of(q))), n, gs, _); y))

# A slow loop at one of the lucks of this list.
def SlowBy(+q: Rate.Request, +n: Nat, +d: B.Design, +gs: +List<Rate.Rate>) -> Type:
  &l:B.Luck -> Slow(q, n, d, gs, l)

def luck_pick(+q: Rate.Request, +n: Nat, +d: B.Design, +gs: +List<Rate.Rate>, +r: TB.Reps, +rest: +List<TB.Reps>, +z: TB.Reps, i: T.In(TB.Reps, z, r <> rest),
  h: holds(L.Filed{}, q, n, d, gs, reps_luck(r)), f: @+z:TB.Reps -> T.In(TB.Reps, z, rest) -> holds(L.Filed{}, q, n, d, gs, reps_luck(z))) -> holds(L.Filed{}, q, n, d, gs, reps_luck(z)):
  (b, g) = i
  match b:
    case True{}:
      %Equal.sym(TB.Reps, z, r, g) : holds(L.Filed{}, q, n, d, gs, reps_luck(_))
      h
    case False{}:
      f(z, g)

def luck_step(+q: Rate.Request, +n: Nat, +d: B.Design, +gs: +List<Rate.Rate>, +r: TB.Reps, +rest: +List<TB.Reps>, a: holds(L.Filed{}, q, n, d, gs, reps_luck(r)) | Slow(q, n, d, gs, reps_luck(r)),
  b: (@+z:TB.Reps -> T.In(TB.Reps, z, rest) -> holds(L.Filed{}, q, n, d, gs, reps_luck(z))) | SlowBy(q, n, d, gs)) ->
    (@+z:TB.Reps -> T.In(TB.Reps, z, r <> rest) -> holds(L.Filed{}, q, n, d, gs, reps_luck(z))) | SlowBy(q, n, d, gs):
  match a:
    case Inr{x}:
      Inr{(reps_luck(r), x)}
    case Inl{h}:
      match b:
        case Inr{y}:
          Inr{y}
        case Inl{f}:
          Inl{+z => i => luck_pick(q, n, d, gs, r, rest, z, i, h, f)}

def lucks(+q: Rate.Request, +n: Nat, +d: B.Design, +gs: +List<Rate.Rate>, rows: +List<TB.Reps>) ->
    (@+z:TB.Reps -> T.In(TB.Reps, z, rows) -> holds(L.Filed{}, q, n, d, gs, reps_luck(z))) | SlowBy(q, n, d, gs):
  match rows:
    case Nil{}:
      Inl{+z => i => Empty.absurd(holds(L.Filed{}, q, n, d, gs, reps_luck(z)), i)}
    case Con{+r, +rest}:
      luck_step(q, n, d, gs, r, rest, holds_or_slow(q, n, d, gs, reps_luck(r)), lucks(q, n, d, gs, rest))

def any_luck(+q: Rate.Request, +n: Nat, +d: B.Design, +gs: +List<Rate.Rate>,
  f: @+z:TB.Reps -> T.In(TB.Reps, z, TB.combos(site_reps(B.site(d)))) -> holds(L.Filed{}, q, n, d, gs, reps_luck(z)), +l: B.Luck) -> holds(L.Filed{}, q, n, d, gs, l):
  +s = B.site(d)
  +reps = site_reps(s)
  +ok = {site_reps_ok(s) : M.Yes(TB.site_ok(s, reps))}
  +cs = TB.site_stands(s, l, reps)
  +bad = Bool.not(B.placed(d))
  holds_as(q, n, d, gs, l, TB.luck_from(cs), TB.start_same(s, bad, M.Nominal{}, l, reps, ok), TB.start_same(s, bad, M.Float{}, l, reps, ok),
    f(TB.Reps{cs}, TB.site_in(s, l, reps, ok)))

def lucks_done(+q: Rate.Request, +n: Nat, +d: B.Design, +gs: +List<Rate.Rate>,
  h: (@+z:TB.Reps -> T.In(TB.Reps, z, TB.combos(site_reps(B.site(d)))) -> holds(L.Filed{}, q, n, d, gs, reps_luck(z))) | SlowBy(q, n, d, gs)) ->
    (@+l:B.Luck -> holds(L.Filed{}, q, n, d, gs, l)) | SlowBy(q, n, d, gs):
  match h:
    case Inl{f}:
      Inl{+l => any_luck(q, n, d, gs, f, l)}
    case Inr{x}:
      Inr{x}

# One connection and one guarantee, every luck.
def all_lucks(+q: Rate.Request, +n: Nat, +d: B.Design, +gs: +List<Rate.Rate>) -> (@+l:B.Luck -> holds(L.Filed{}, q, n, d, gs, l)) | SlowBy(q, n, d, gs):
  lucks_done(q, n, d, gs, lucks(q, n, d, gs, TB.combos(site_reps(B.site(d)))))

# ---- Rates ----

def sub_mul(x: Nat, y: Nat, +r: Nat, +z: Nat, +h: I.covers(Nat.mul(x, r), Nat.add(z, Nat.mul(y, r)))) -> I.covers(Nat.mul(Nat.sub(x, y), r), z):
  match x y:
    case 0n +y:
      %Equal.sym(Nat, Nat.sub(0n, y), 0n, sub_zero(y)) : I.covers(Nat.mul(_, r), z)
      Unit{}
    case 1n++a 0n:
      Calm.lin1([Nat.mul(1n+a, r), z], Calm.V{0n}, Calm.P{Calm.V{1n}, Calm.K{0n}}, Calm.V{0n}, Calm.V{1n}, {==}, h)
    case 1n++a 1n++b:
      sub_mul(a, b, r, z, Calm.lin1([Nat.mul(a, r), r, z, Nat.mul(b, r)], Calm.P{Calm.V{1n}, Calm.V{0n}}, Calm.P{Calm.V{2n}, Calm.P{Calm.V{1n}, Calm.V{3n}}},
        Calm.V{0n}, Calm.P{Calm.V{2n}, Calm.V{3n}}, {==}, h))

# u - t, or 0.
def minus(u: Rate.Rate, t: Rate.Rate) -> Rate.Rate:
  match u t:
    case Rate.Rate{+a, +p} Rate.Rate{+b, +q}:
      Rate.Rate{Nat.sub(Nat.mul(a, 1n+q), Nat.mul(b, 1n+p)), Nat.add(q, Nat.mul(p, 1n+q))}

def low_left(+a: Nat, +q: Nat, +r: Nat) -> {Nat.mul(a, Nat.mul(r, q)) == Nat.mul(Nat.mul(a, q), r) : Nat}:
  %Equal.sym(Nat, Nat.mul(Nat.mul(a, q), r), Nat.mul(a, Nat.mul(q, r)), A.mul_assoc(a, q, r)) : {Nat.mul(a, Nat.mul(r, q)) == _ : Nat}
  %A.mul_comm(r, q) : {Nat.mul(a, Nat.mul(r, q)) == Nat.mul(a, _) : Nat}
  {==}

def low_right(+n: Nat, +b: Nat, +p: Nat, +q: Nat, +r: Nat) ->
    {Nat.mul(Nat.add(Nat.mul(n, q), Nat.mul(b, r)), p) == Nat.add(Nat.mul(n, Nat.mul(p, q)), Nat.mul(Nat.mul(b, p), r)) : Nat}:
  %Equal.sym(Nat, Nat.mul(Nat.add(Nat.mul(n, q), Nat.mul(b, r)), p), Nat.add(Nat.mul(Nat.mul(n, q), p), Nat.mul(Nat.mul(b, r), p)), A.add_mul(Nat.mul(n, q), Nat.mul(b, r), p)) :
    {_ == Nat.add(Nat.mul(n, Nat.mul(p, q)), Nat.mul(Nat.mul(b, p), r)) : Nat}
  %Rate.mul_right(b, r, p) : {Nat.add(Nat.mul(Nat.mul(n, q), p), Nat.mul(Nat.mul(b, r), p)) == Nat.add(Nat.mul(n, Nat.mul(p, q)), _) : Nat}
  %Equal.sym(Nat, Nat.mul(n, Nat.mul(p, q)), Nat.mul(Nat.mul(n, q), p), low_left(n, q, p)) :
    {Nat.add(Nat.mul(Nat.mul(n, q), p), Nat.mul(Nat.mul(b, r), p)) == Nat.add(_, Nat.mul(Nat.mul(b, r), p)) : Nat}
  {==}

# (a / P) - (b / Q) <= n / R if a / P <= n / R + b / Q.
def minus_low(u: Rate.Rate, t: Rate.Rate, r: Rate.Rate, +h: Rate.Le(u, Rate.add(r, t))) -> Rate.Le(minus(u, t), r):
  match u t r:
    case Rate.Rate{+a, +p} Rate.Rate{+b, +q} Rate.Rate{+n, +s}:
      +pp = {1n+p : Nat}
      +qq = {1n+q : Nat}
      +rr = {1n+s : Nat}
      +z = Nat.mul(n, Nat.mul(pp, qq))
      A.le_of_covers(Nat.mul(Nat.sub(Nat.mul(a, qq), Nat.mul(b, pp)), rr), z,
        sub_mul(Nat.mul(a, qq), Nat.mul(b, pp), rr, z,
          (%low_left(a, qq, rr) : I.covers(_, Nat.add(z, Nat.mul(Nat.mul(b, pp), rr)));
           %low_right(n, b, pp, qq, rr) : I.covers(Nat.mul(a, Nat.mul(rr, qq)), _);
           A.covers_of_le(Nat.mul(a, Nat.mul(rr, qq)), Nat.mul(Nat.add(Nat.mul(n, qq), Nat.mul(b, rr)), pp), h))))

def times_r(+a: Nat, +b: Nat, +c: Nat, h: I.covers(a, b)) -> I.covers(Nat.mul(a, c), Nat.mul(b, c)):
  A.covers_of_le(Nat.mul(a, c), Nat.mul(b, c), A.mul_le_mul_r(a, b, c, A.le_of_covers(a, b, h)))

def back_left(+a: Nat, +d: Nat, +q: Nat) -> {Nat.mul(Nat.mul(a, q), d) == Nat.mul(a, Nat.mul(d, q)) : Nat}:
  Equal.sym(Nat, Nat.mul(a, Nat.mul(d, q)), Nat.mul(Nat.mul(a, q), d), low_left(a, q, d))

def back_right(+m: Nat, +b: Nat, +p: Nat, +q: Nat) ->
    {Nat.mul(Nat.add(Nat.mul(b, p), m), Nat.mul(p, q)) == Nat.mul(Nat.add(Nat.mul(m, q), Nat.mul(b, Nat.mul(p, q))), p) : Nat}:
  +d = Nat.mul(p, q)
  %Equal.sym(Nat, Nat.mul(Nat.add(Nat.mul(b, p), m), d), Nat.add(Nat.mul(Nat.mul(b, p), d), Nat.mul(m, d)), A.add_mul(Nat.mul(b, p), m, d)) :
    {_ == Nat.mul(Nat.add(Nat.mul(m, q), Nat.mul(b, d)), p) : Nat}
  %Equal.sym(Nat, Nat.mul(Nat.add(Nat.mul(m, q), Nat.mul(b, d)), p), Nat.add(Nat.mul(Nat.mul(m, q), p), Nat.mul(Nat.mul(b, d), p)), A.add_mul(Nat.mul(m, q), Nat.mul(b, d), p)) :
    {Nat.add(Nat.mul(Nat.mul(b, p), d), Nat.mul(m, d)) == _ : Nat}
  %Rate.mul_right(b, p, d) : {Nat.add(Nat.mul(Nat.mul(b, p), d), Nat.mul(m, d)) == Nat.add(Nat.mul(Nat.mul(m, q), p), _) : Nat}
  %low_left(m, q, p) : {Nat.add(Nat.mul(Nat.mul(b, p), d), Nat.mul(m, d)) == Nat.add(_, Nat.mul(Nat.mul(b, p), d)) : Nat}
  A.add_comm(Nat.mul(Nat.mul(b, p), d), Nat.mul(m, d))

# u <= (u - t) + t.
def minus_back(u: Rate.Rate, t: Rate.Rate) -> Rate.Le(u, Rate.add(minus(u, t), t)):
  match u t:
    case Rate.Rate{+a, +p} Rate.Rate{+b, +q}:
      +pp = {1n+p : Nat}
      +qq = {1n+q : Nat}
      +d = Nat.mul(pp, qq)
      +x = Nat.mul(a, qq)
      +y = Nat.mul(b, pp)
      A.le_of_covers(Nat.mul(a, Nat.mul(d, qq)), Nat.mul(Nat.add(Nat.mul(Nat.sub(x, y), qq), Nat.mul(b, d)), pp),
        (%back_left(a, d, qq) : I.covers(_, Nat.mul(Nat.add(Nat.mul(Nat.sub(x, y), qq), Nat.mul(b, d)), pp));
         %back_right(Nat.sub(x, y), b, pp, qq) : I.covers(Nat.mul(x, d), _);
         times_r(x, Nat.add(y, Nat.sub(x, y)), d, sub_covers(x, y))))

# ---- A smaller guarantee asks for more ----

def floor_a(+k: Nat, +p: Nat, +q: Nat) -> {Nat.mul(1n+Nat.add(Nat.mul(k, 1n+q), q), 1n+p) == Nat.add(1n+p, Nat.add(Nat.mul(Nat.mul(k, 1n+q), 1n+p), Nat.add(q, Nat.mul(q, p)))) : Nat}:
  %A.mul_succ(q, p) : {Nat.mul(1n+Nat.add(Nat.mul(k, 1n+q), q), 1n+p) == Nat.add(1n+p, Nat.add(Nat.mul(Nat.mul(k, 1n+q), 1n+p), _)) : Nat}
  Equal.cong(Nat, Nat, z => Nat.add(1n+p, z), Nat.mul(Nat.add(Nat.mul(k, 1n+q), q), 1n+p), Nat.add(Nat.mul(Nat.mul(k, 1n+q), 1n+p), Nat.mul(q, 1n+p)), A.add_mul(Nat.mul(k, 1n+q), q, 1n+p))

def floor_b(+k: Nat, +p: Nat, +q: Nat) -> {Nat.mul(Nat.add(Nat.mul(k, 1n+p), p), 1n+q) == Nat.add(Nat.mul(Nat.mul(k, 1n+q), 1n+p), Nat.add(p, Nat.mul(q, p))) : Nat}:
  %A.mul_comm(p, q) : {Nat.mul(Nat.add(Nat.mul(k, 1n+p), p), 1n+q) == Nat.add(Nat.mul(Nat.mul(k, 1n+q), 1n+p), Nat.add(p, _)) : Nat}
  %A.mul_succ(p, q) : {Nat.mul(Nat.add(Nat.mul(k, 1n+p), p), 1n+q) == Nat.add(Nat.mul(Nat.mul(k, 1n+q), 1n+p), _) : Nat}
  %Rate.mul_right(k, 1n+p, 1n+q) : {Nat.mul(Nat.add(Nat.mul(k, 1n+p), p), 1n+q) == Nat.add(_, Nat.mul(p, 1n+q)) : Nat}
  A.add_mul(Nat.mul(k, 1n+p), p, 1n+q)

def floor_gap(+a: Nat, +p: Nat, +q: Nat, +w: Nat, h: I.covers(Nat.add(1n+p, Nat.add(a, Nat.add(q, w))), Nat.add(a, Nat.add(p, w)))) -> Empty:
  Calm.lin1([a, p, q, w], Calm.P{Calm.P{Calm.K{1n}, Calm.V{1n}}, Calm.P{Calm.V{0n}, Calm.P{Calm.V{2n}, Calm.V{3n}}}}, Calm.P{Calm.V{0n}, Calm.P{Calm.V{1n}, Calm.V{3n}}},
    Calm.K{1n}, Calm.K{0n}, {==}, h)

# (k + 1)(q + 1)(p + 1) <= x <= y <= (k (p + 1) + p)(q + 1) cannot be.
def floor_clash(+k: Nat, +p: Nat, +q: Nat, +x: Nat, +y: Nat, a: I.covers(Nat.mul(1n+Nat.add(Nat.mul(k, 1n+q), q), 1n+p), x), b: I.covers(x, y), c: I.covers(y, Nat.mul(Nat.add(Nat.mul(k, 1n+p), p), 1n+q))) -> Empty:
  +pp = {1n+p : Nat}
  +qq = {1n+q : Nat}
  +l = Nat.mul(1n+Nat.add(Nat.mul(k, qq), q), pp)
  +r = Nat.mul(Nat.add(Nat.mul(k, pp), p), qq)
  +s = {Rep.le_trans(l, y, r, Rep.le_trans(l, x, y, a, b), c) : I.covers(l, r)}
  floor_gap(Nat.mul(Nat.mul(k, qq), pp), p, q, Nat.mul(q, p),
    (%floor_a(k, p, q) : I.covers(_, Nat.add(Nat.mul(Nat.mul(k, qq), pp), Nat.add(p, Nat.mul(q, p)))); %floor_b(k, p, q) : I.covers(l, _); s))

def floor_less(+n: Nat, +p: Nat, +m: Nat, +q: Nat, +t: Nat, +k: Nat, +le: I.covers(Nat.mul(m, 1n+p), Nat.mul(n, 1n+q)), h: I.covers(Nat.mul(n, t), Nat.add(Nat.mul(k, 1n+p), p)),
  b: Bool, +e: {Nat.is_le(Nat.mul(m, t), Nat.add(Nat.mul(k, 1n+q), q)) == b : Bool}) -> I.covers(Nat.mul(m, t), Nat.add(Nat.mul(k, 1n+q), q)):
  match b:
    case True{}:
      A.covers_of_le(Nat.mul(m, t), Nat.add(Nat.mul(k, 1n+q), q), e)
    case False{}:
      +pp = {1n+p : Nat}
      +qq = {1n+q : Nat}
      +low = {A.covers_of_le(1n+Nat.add(Nat.mul(k, qq), q), Nat.mul(m, t), A.succ_le_of_lt(Nat.add(Nat.mul(k, qq), q), Nat.mul(m, t), A.lt_of_le_false(Nat.mul(m, t), Nat.add(Nat.mul(k, qq), q), e))) :
        I.covers(1n+Nat.add(Nat.mul(k, qq), q), Nat.mul(m, t))}
      +x = {times_r(1n+Nat.add(Nat.mul(k, qq), q), Nat.mul(m, t), pp, low) : I.covers(Nat.mul(1n+Nat.add(Nat.mul(k, qq), q), pp), Nat.mul(Nat.mul(m, t), pp))}
      +y = {times_r(Nat.mul(m, pp), Nat.mul(n, qq), t, le) : I.covers(Nat.mul(Nat.mul(m, pp), t), Nat.mul(Nat.mul(n, qq), t))}
      +z = {times_r(Nat.mul(n, t), Nat.add(Nat.mul(k, pp), p), qq, h) : I.covers(Nat.mul(Nat.mul(n, t), qq), Nat.mul(Nat.add(Nat.mul(k, pp), p), qq))}
      Empty.absurd(I.covers(Nat.mul(m, t), Nat.add(Nat.mul(k, qq), q)), floor_clash(k, p, q, Nat.mul(Nat.mul(m, t), pp), Nat.mul(Nat.mul(n, t), qq), x,
        (%Rate.mul_right(m, pp, t) : I.covers(_, Nat.mul(Nat.mul(n, t), qq)); %Rate.mul_right(n, qq, t) : I.covers(Nat.mul(Nat.mul(m, pp), t), _); y), z))

def enough_less(+r: Rate.Rate, +g: Rate.Rate, +le: Rate.Le(g, r), +log: +List<Seen>, h: Enough(r, log)) -> Enough(g, log):
  match r g:
    case Rate.Rate{+n, +p} Rate.Rate{+m, +q}:
      +a => +v => +b => +e => +f => floor_less(n, p, m, q, long(v), brought(v), A.covers_of_le(Nat.mul(m, 1n+p), Nat.mul(n, 1n+q), le), h(a, v, b, e, f),
        Nat.is_le(Nat.mul(m, long(v)), Nat.add(Nat.mul(brought(v), 1n+q), q)), {==})

# as: rate by rate at most bs.
def Under(as: +List<Rate.Rate>, bs: +List<Rate.Rate>) -> Data:
  match as bs:
    case Nil{} Nil{}:
      Unit
    case Con{a, r} Con{b, s}:
      M.Both(Rate.Le(a, b), Under(r, s))
    case _ _:
      Empty

def under_at(as: +List<Rate.Rate>, bs: +List<Rate.Rate>, i: Nat, h: Under(as, bs)) -> Rate.Le(nth_rate(as, i), nth_rate(bs, i)):
  match as bs i:
    case Nil{} Nil{} i:
      {==}
    case Con{a, r} Con{b, s} 0n:
      (x, y) = h
      x
    case Con{a, r} Con{b, s} 1n+k:
      (x, y) = h
      under_at(r, s, k, y)
    case Nil{} Con{b, s} +i:
      Empty.absurd(Rate.Le(Rate.Rate{0n, 0n}, nth_rate(b <> s, i)), h)
    case Con{+a, +r} Nil{} +i:
      Empty.absurd(Rate.Le(nth_rate(a <> r, i), Rate.Rate{0n, 0n}), h)

def sure_more(~out: B.Live -> Nat, +r: Rate.Rate, +n: Nat, +as: +List<Rate.Rate>, +bs: +List<Rate.Rate>, +u: Under(as, bs), +m: B.Plant, +s: B.State, h: sure(~out, r, n, as, m, s)) -> sure(~out, r, n, bs, m, s):
  (+c, f) = h
  (c, +w => g => f(w, +i => enough_less(nth_rate(bs, i), nth_rate(as, i), under_at(as, bs, i, u), seen(w, i, m, s), g(i))))

def from_more(~out: B.Live -> Nat, +r: Rate.Rate, +n: Nat, +as: +List<Rate.Rate>, +bs: +List<Rate.Rate>, +u: Under(as, bs), x: B.Live, h: sure_from(~out, r, n, as, x)) -> sure_from(~out, r, n, bs, x):
  match x:
    case B.Live{+m, +s}:
      sure_more(~out, r, n, as, bs, u, m, s, h)

def holds_more(+q: Rate.Request, +n: Nat, +d: B.Design, +as: +List<Rate.Rate>, +bs: +List<Rate.Rate>, +u: Under(as, bs), +l: B.Luck, h: holds(L.Filed{}, q, n, d, as, l)) -> holds(L.Filed{}, q, n, d, bs, l):
  (x, y) = h
  (from_more(~B.silicon, Rate.per_tick(T.wanted_of(q)), n, as, bs, u, B.init(B.Job{d, M.Nominal{}, l}), x),
    from_more(~(x => T.work_on(~B.Live, ~B.step, ~L.dial, x)), Rate.per_tick(T.labour(T.wanted_of(q))), n, as, bs, u, B.init(B.Job{d, M.Float{}, l}), y))

# ---- The rates of the feeds don't matter beside the arrivals ----

def bare_plant(m: B.Plant) -> B.Plant:
  match m:
    case B.Plant{parts, fs}:
      B.Plant{parts, loaded(fs, Nil{})}

def loaded_twice(fs: +List<B.Feed>, +as: +List<Bool>, +bs: +List<Bool>) -> {loaded(loaded(fs, as), bs) == loaded(fs, bs) : +List<B.Feed>}:
  match fs:
    case Nil{}:
      {==}
    case Con{B.Feed{+entry, +dir, +back, +item, rate}, +rest}:
      Equal.cong(+List<B.Feed>, +List<B.Feed>, z => B.Feed{entry, dir, back, item, Rate.Rate{M.ones(head_bool(bs)), 0n}} <> z,
        loaded(loaded(rest, tail_bool(as)), tail_bool(bs)), loaded(rest, tail_bool(bs)), loaded_twice(rest, tail_bool(as), tail_bool(bs)))

def fed_plain(m: B.Plant, +h: Haul, +s: B.State) -> {fed(bare_plant(m), h, s) == fed(m, h, s) : B.Live}:
  match m:
    case B.Plant{+parts, +fs}:
      Equal.cong(+List<B.Feed>, B.Live, z => B.Live{B.Plant{parts, z}, s}, loaded(loaded(fs, Nil{}), brings_of(h)), loaded(fs, brings_of(h)), loaded_twice(fs, Nil{}, brings_of(h)))

def fed_alike(+m: B.Plant, +k: B.Plant, +e: {bare_plant(m) == bare_plant(k) : B.Plant}, +h: Haul, +s: B.State) -> {fed(m, h, s) == fed(k, h, s) : B.Live}:
  %fed_plain(m, h, s) : {_ == fed(k, h, s) : B.Live}
  %fed_plain(k, h, s) : {fed(bare_plant(m), h, s) == _ : B.Live}
  %e : {fed(bare_plant(m), h, s) == fed(_, h, s) : B.Live}
  {==}

def seen_alike(w: +List<Haul>, +i: Nat, +m: B.Plant, +k: B.Plant, +e: {bare_plant(m) == bare_plant(k) : B.Plant}, +s: B.State) -> {seen(w, i, m, s) == seen(w, i, k, s) : +List<Seen>}:
  match w:
    case Nil{}:
      {==}
    case Con{+h, +r}:
      +n = after(m, h, s)
      %fed_alike(m, k, e, h, s) : {seen(h <> r, i, m, s) == look(i, h, B.live_state(B.step(_))) <> seen(r, i, k, B.live_state(B.step(_))) : +List<Seen>}
      Equal.cong(+List<Seen>, +List<Seen>, z => look(i, h, n) <> z, seen(r, i, m, n), seen(r, i, k, n), seen_alike(r, i, m, k, e, n))

def gained_alike(~out: B.Live -> Nat, w: +List<Haul>, +m: B.Plant, +k: B.Plant, +e: {bare_plant(m) == bare_plant(k) : B.Plant}, +s: B.State) -> {gained(~out, w, m, s) == gained(~out, w, k, s) : Nat}:
  match w:
    case Nil{}:
      {==}
    case Con{+h, +r}:
      +n = after(m, h, s)
      %fed_alike(m, k, e, h, s) : {gained(~out, h <> r, m, s) == Nat.add(out(_), gained(~out, r, k, B.live_state(B.step(_)))) : Nat}
      Equal.cong(Nat, Nat, z => Nat.add(out(fed(m, h, s)), z), gained(~out, r, m, n), gained(~out, r, k, n), gained_alike(~out, r, m, k, e, n))

def fair_same(+gs: +List<Rate.Rate>, +w: +List<Haul>, +m: B.Plant, +k: B.Plant, +e: {bare_plant(m) == bare_plant(k) : B.Plant}, +s: B.State, h: Fair(gs, w, k, s)) -> Fair(gs, w, m, s):
  +i => (%Equal.sym(+List<Seen>, seen(w, i, m, s), seen(w, i, k, s), seen_alike(w, i, m, k, e, s)) : Enough(nth_rate(gs, i), _); h(i))

def sure_same(~out: B.Live -> Nat, +r: Rate.Rate, +n: Nat, +gs: +List<Rate.Rate>, +m: B.Plant, +k: B.Plant, +e: {bare_plant(m) == bare_plant(k) : B.Plant}, +s: B.State, h: sure(~out, r, n, gs, m, s)) -> sure(~out, r, n, gs, k, s):
  (+c, f) = h
  (c, +w => g => (%gained_alike(~out, w, m, k, e, s) : I.covers(Nat.mul(Rate.num(r), ticks(w)), Nat.add(Nat.mul(Rate.den(r), Nat.mul(n, _)), c)); f(w, fair_same(gs, w, m, k, e, s, g))))

def bare_live(x: B.Live) -> B.Live:
  match x:
    case B.Live{m, s}:
      B.Live{bare_plant(m), s}

def from_same(~out: B.Live -> Nat, +r: Rate.Rate, +n: Nat, +gs: +List<Rate.Rate>, x: B.Live, y: B.Live, +e: {bare_live(x) == bare_live(y) : B.Live}, h: sure_from(~out, r, n, gs, x)) -> sure_from(~out, r, n, gs, y):
  match x y:
    case B.Live{+m, +s} B.Live{+k, +t}:
      %Equal.cong(B.Live, B.State, z => B.live_state(z), B.Live{bare_plant(m), s}, B.Live{bare_plant(k), t}, e) : sure(~out, r, n, gs, k, _)
      sure_same(~out, r, n, gs, m, k, Equal.cong(B.Live, B.Plant, z => B.live_plant(z), B.Live{bare_plant(m), s}, B.Live{bare_plant(k), t}, e), s, h)

def bare_site(s: B.Site) -> B.Site:
  match s:
    case B.Site{places, feeds, nodes, own}:
      B.Site{places, loaded(feeds, Nil{}), nodes, own}

def set_up(+s: B.Site, +known: Bool, +tm: M.Timing, +l: B.Luck) -> B.Live:
  B.Live{B.plant_of(s, tm, l), B.start(s, l, Bool.not(known && B.apart(B.places_of(s))) || B.dock_short(s, l))}

def set_up_bare(s: B.Site, +known: Bool, +tm: M.Timing, l: B.Luck) -> {set_up(bare_site(s), known, tm, l) == bare_live(set_up(s, known, tm, l)) : B.Live}:
  match s l:
    case B.Site{+places, +feeds, +nodes, +own} B.Luck{+orders, +used}:
      +fs = {loaded(feeds, Nil{}) : +List<B.Feed>}
      +ps = B.trays(B.has_tray(places), B.parts(places, 0n, places, tm, B.power(places, nodes, own), orders), places, orders)
      +bad = Bool.not(known && B.apart(places)) || B.short_of(B.docks(places, orders))
      Equal.cong(+List<Nat>, B.Live, z => B.Live{B.Plant{ps, fs}, B.State{B.cells(places, 0n, places, orders, used), B.order(places, 0n), z, 0n, False{}, bad}},
        B.zeros(fs), B.zeros(feeds), zeros_loaded(feeds, Nil{}))

def set_up_same(+a: B.Site, +b: B.Site, +e: {bare_site(a) == bare_site(b) : B.Site}, +known: Bool, +tm: M.Timing, +l: B.Luck) -> {bare_live(set_up(a, known, tm, l)) == bare_live(set_up(b, known, tm, l)) : B.Live}:
  %set_up_bare(a, known, tm, l) : {_ == bare_live(set_up(b, known, tm, l)) : B.Live}
  %set_up_bare(b, known, tm, l) : {set_up(bare_site(a), known, tm, l) == _ : B.Live}
  %e : {set_up(bare_site(a), known, tm, l) == set_up(_, known, tm, l) : B.Live}
  {==}

# ---- Two supplies with the same blocks outside ----

# The same inlets at rates that get the same block outside.
def Paced(xs: +List<P.Inlet>, ys: +List<P.Inlet>) -> Data:
  match xs ys:
    case Nil{} Nil{}:
      Unit
    case Con{P.Inlet{x, y, from, item, r}, rest} Con{P.Inlet{x2, y2, from2, item2, t}, more}:
      M.Both({P.Inlet{x, y, from, item, Rate.Rate{0n, 0n}} == P.Inlet{x2, y2, from2, item2, Rate.Rate{0n, 0n}} : P.Inlet}, M.Both({B.fast(r) == B.fast(t) : Bool}, Paced(rest, more)))
    case _ _:
      Empty

def at_x(i: P.Inlet) -> Nat:
  match i:
    case P.Inlet{x, y, from, item, r}:
      x

def at_y(i: P.Inlet) -> Nat:
  match i:
    case P.Inlet{x, y, from, item, r}:
      y

def at_from(i: P.Inlet) -> Game.Rot:
  match i:
    case P.Inlet{x, y, from, item, r}:
      from

def at_item(i: P.Inlet) -> M.Item:
  match i:
    case P.Inlet{x, y, from, item, r}:
      item

def leads_paced(xs: +List<P.Inlet>, ys: +List<P.Inlet>, +ts: +List<B.Tile>, +k: Nat, h: Paced(xs, ys)) -> {E.bare_joined(B.leads(xs, ts, k)) == E.bare_joined(B.leads(ys, ts, k)) : B.Leads}:
  match xs ys:
    case Nil{} Nil{}:
      {==}
    case Nil{} Con{+i, +more}:
      Empty.absurd({E.bare_joined(B.leads(Nil{}, ts, k)) == E.bare_joined(B.leads(i <> more, ts, k)) : B.Leads}, h)
    case Con{P.Inlet{+x, +y, +from, +item, +r}, +rest} Nil{}:
      Empty.absurd({E.bare_joined(B.leads(P.Inlet{x, y, from, item, r} <> rest, ts, k)) == E.bare_joined(B.leads(Nil{}, ts, k)) : B.Leads}, h)
    case Con{P.Inlet{+x, +y, +from, +item, +r}, +rest} Con{P.Inlet{+x2, +y2, +from2, +item2, +t}, +more}:
      (+e, g) = h
      (+f, w) = g
      +z = {Rate.Rate{0n, 0n} : Rate.Rate}
      +i = {P.Inlet{x, y, from, item, z} : P.Inlet}
      +j = {P.Inlet{x2, y2, from2, item2, z} : P.Inlet}
      +s = B.find(ts, 0n, 4n+x, 4n+y)
      +a = B.led(B.entry_kind(s, from, r), s, k, 4n+x, 4n+y, from, item, r)
      +b = B.led(B.entry_kind(s, from, t), s, k, 4n+x, 4n+y, from, item, t)
      %Equal.cong(P.Inlet, Nat, v => at_x(v), i, j, e) :
        {E.bare_joined(B.join(a, k, B.leads(rest, ts, B.next(a, k)))) == E.bare_joined(B.leads(P.Inlet{_, y2, from2, item2, t} <> more, ts, k)) : B.Leads}
      %Equal.cong(P.Inlet, Nat, v => at_y(v), i, j, e) :
        {E.bare_joined(B.join(a, k, B.leads(rest, ts, B.next(a, k)))) == E.bare_joined(B.leads(P.Inlet{x, _, from2, item2, t} <> more, ts, k)) : B.Leads}
      %Equal.cong(P.Inlet, Game.Rot, v => at_from(v), i, j, e) :
        {E.bare_joined(B.join(a, k, B.leads(rest, ts, B.next(a, k)))) == E.bare_joined(B.leads(P.Inlet{x, y, _, item2, t} <> more, ts, k)) : B.Leads}
      %Equal.cong(P.Inlet, M.Item, v => at_item(v), i, j, e) :
        {E.bare_joined(B.join(a, k, B.leads(rest, ts, B.next(a, k)))) == E.bare_joined(B.leads(P.Inlet{x, y, from, _, t} <> more, ts, k)) : B.Leads}
      E.leads_step(a, b, k, rest, more, ts, E.led_same(s, k, 4n+x, 4n+y, from, item, r, t, f), leads_paced(rest, more, ts, B.next(a, k), w))

def feeds_bare(ls: +List<B.Lead>, +k: Nat) -> {loaded(B.feeds_of(E.bare_leads(ls), k), Nil{}) == loaded(B.feeds_of(ls, k), Nil{}) : +List<B.Feed>}:
  match ls:
    case Nil{}:
      {==}
    case Con{B.Lead{+item, +entry, at, +dir, rate}, +rest}:
      Equal.cong(+List<B.Feed>, +List<B.Feed>, z => B.Feed{entry, dir, k, item, Rate.Rate{0n, 0n}} <> z, loaded(B.feeds_of(E.bare_leads(rest), 1n+k), Nil{}), loaded(B.feeds_of(rest, 1n+k), Nil{}), feeds_bare(rest, 1n+k))

# What of a site depends on its leads, up to their rates.
def site_plain(+ts: +List<B.Tile>, ld: B.Leads, +dr: B.Drains, +grid: +List<Game.Link>) ->
    {bare_site(B.site_of(ts, E.bare_joined(ld), dr, grid)) == bare_site(B.site_of(ts, ld, dr, grid)) : B.Site}:
  match ld:
    case B.Leads{+es, +ls, +gs}:
      +g = B.grouped(ls)
      +k = Nat.add(B.tlen(ts), Nat.add(B.tlen(es), B.tlen(B.drain_extra(dr))))
      +nodes = B.grid_nodes(grid, ts)
      %E.grouped_bare(ls) : {B.Site{List.append(&2, B.Tile, ts, List.append(&2, B.Tile, es, List.append(&2, B.Tile, B.drain_extra(dr), List.append(&2, B.Tile, B.backs(_), B.voids_of(dr))))),
        loaded(B.feeds_of(_, k), Nil{}), nodes, gs} == bare_site(B.site_of(ts, B.Leads{es, ls, gs}, dr, grid)) : B.Site}
      %Equal.sym(+List<B.Tile>, B.backs(E.bare_leads(g)), B.backs(g), E.backs_bare(g)) :
        {B.Site{List.append(&2, B.Tile, ts, List.append(&2, B.Tile, es, List.append(&2, B.Tile, B.drain_extra(dr), List.append(&2, B.Tile, _, B.voids_of(dr))))),
          loaded(B.feeds_of(E.bare_leads(g), k), Nil{}), nodes, gs} == bare_site(B.site_of(ts, B.Leads{es, ls, gs}, dr, grid)) : B.Site}
      Equal.cong(+List<B.Feed>, B.Site, z => B.Site{List.append(&2, B.Tile, ts, List.append(&2, B.Tile, es, List.append(&2, B.Tile, B.drain_extra(dr), List.append(&2, B.Tile, B.backs(g), B.voids_of(dr))))), z, nodes, gs},
        loaded(B.feeds_of(E.bare_leads(g), k), Nil{}), loaded(B.feeds_of(g, k), Nil{}), feeds_bare(g, k))

def site_alike(+ts: +List<B.Tile>, +a: B.Leads, +b: B.Leads, +e: {E.bare_joined(a) == E.bare_joined(b) : B.Leads}, +dr: B.Drains, +grid: +List<Game.Link>) ->
    {bare_site(B.site_of(ts, a, dr, grid)) == bare_site(B.site_of(ts, b, dr, grid)) : B.Site}:
  %site_plain(ts, a, dr, grid) : {_ == bare_site(B.site_of(ts, b, dr, grid)) : B.Site}
  %site_plain(ts, b, dr, grid) : {bare_site(B.site_of(ts, E.bare_joined(a), dr, grid)) == _ : B.Site}
  %e : {bare_site(B.site_of(ts, E.bare_joined(a), dr, grid)) == bare_site(B.site_of(ts, _, dr, grid)) : B.Site}
  {==}

def init_paced(d: B.Design, +rs: +List<Rate.Rate>, +ss: +List<Rate.Rate>, +tm: M.Timing, +l: B.Luck, h: Paced(L.inlets(L.supplied(d, rs)), L.inlets(L.supplied(d, ss)))) ->
    {bare_live(B.init(B.Job{L.supplied(d, rs), tm, l})) == bare_live(B.init(B.Job{L.supplied(d, ss), tm, l})) : B.Live}:
  match d:
    case B.Design{B.Layout{+w, +hh, +tiles}, +ins, +outs, +grid}:
      +ts = B.shift(tiles)
      +a = B.leads(L.refit(ins, rs), ts, B.tlen(ts))
      +b = B.leads(L.refit(ins, ss), ts, B.tlen(ts))
      +dr = B.drains(outs, ts)
      set_up_same(B.site_of(ts, a, dr, grid), B.site_of(ts, b, dr, grid), site_alike(ts, a, b, leads_paced(L.refit(ins, rs), L.refit(ins, ss), ts, B.tlen(ts), h), dr, grid),
        B.all_modelled(B.tiles_of(B.Design{B.Layout{w, hh, tiles}, ins, outs, grid})), tm, l)

def holds_paced(+q: Rate.Request, +n: Nat, +d: B.Design, +rs: +List<Rate.Rate>, +ss: +List<Rate.Rate>, +gs: +List<Rate.Rate>, +l: B.Luck, +p: Paced(L.inlets(L.supplied(d, rs)), L.inlets(L.supplied(d, ss))),
  h: holds(L.Filed{}, q, n, L.supplied(d, rs), gs, l)) -> holds(L.Filed{}, q, n, L.supplied(d, ss), gs, l):
  (x, y) = h
  (from_same(~B.silicon, Rate.per_tick(T.wanted_of(q)), n, gs, B.init(B.Job{L.supplied(d, rs), M.Nominal{}, l}), B.init(B.Job{L.supplied(d, ss), M.Nominal{}, l}), init_paced(d, rs, ss, M.Nominal{}, l, p), x),
    from_same(~(x => T.work_on(~B.Live, ~B.step, ~L.dial, x)), Rate.per_tick(T.labour(T.wanted_of(q))), n, gs, B.init(B.Job{L.supplied(d, rs), M.Float{}, l}), B.init(B.Job{L.supplied(d, ss), M.Float{}, l}),
      init_paced(d, rs, ss, M.Float{}, l, p), y))

# ---- Lower rates inlet by inlet are lower rates feed by feed ----

def Lower(xs: +List<P.Inlet>, ys: +List<P.Inlet>) -> Data:
  match xs ys:
    case Nil{} Nil{}:
      Unit
    case Con{P.Inlet{x, y, from, item, r}, rest} Con{P.Inlet{x2, y2, from2, item2, t}, more}:
      M.Both({item == item2 : M.Item}, M.Both(Rate.Le(r, t), Lower(rest, more)))
    case _ _:
      Empty

def LeadsLow(xs: +List<B.Lead>, ys: +List<B.Lead>) -> Data:
  match xs ys:
    case Nil{} Nil{}:
      Unit
    case Con{a, rest} Con{b, more}:
      M.Both({B.lead_item(a) == B.lead_item(b) : M.Item}, M.Both(Rate.Le(E.lead_rate(a), E.lead_rate(b)), LeadsLow(rest, more)))
    case _ _:
      Empty

def lead_low(+a: B.Lead, +b: B.Lead, +i: M.Item, +j: M.Item, +r: Rate.Rate, +t: Rate.Rate, h: E.Brings(a, i, r), g: E.Brings(b, j, t), +e: {i == j : M.Item}, +le: Rate.Le(r, t), +xs: +List<B.Lead>, +ys: +List<B.Lead>, w: LeadsLow(xs, ys)) -> LeadsLow(a <> xs, b <> ys):
  (ia, ra) = h
  (ib, rb) = g
  (Equal.trans(M.Item, B.lead_item(a), i, B.lead_item(b), Equal.sym(M.Item, i, B.lead_item(a), ia), Equal.trans(M.Item, i, j, B.lead_item(b), e, ib)),
    ((%ra : Rate.Le(_, E.lead_rate(b)); %rb : Rate.Le(r, _); le), w))

def leads_low(xs: +List<P.Inlet>, ys: +List<P.Inlet>, +ts: +List<B.Tile>, +k: Nat, +j: Nat, h: Lower(xs, ys)) -> LeadsLow(B.leads_of(B.leads(xs, ts, k)), B.leads_of(B.leads(ys, ts, j))):
  match xs ys:
    case Nil{} Nil{}:
      Unit{}
    case Nil{} Con{+i, +more}:
      Empty.absurd(LeadsLow(B.leads_of(B.leads(Nil{}, ts, k)), B.leads_of(B.leads(i <> more, ts, j))), h)
    case Con{P.Inlet{+x, +y, +from, +item, +r}, +rest} Nil{}:
      Empty.absurd(LeadsLow(B.leads_of(B.leads(P.Inlet{x, y, from, item, r} <> rest, ts, k)), B.leads_of(B.leads(Nil{}, ts, j))), h)
    case Con{P.Inlet{+x, +y, +from, +item, +r}, +rest} Con{P.Inlet{+x2, +y2, +from2, +item2, +t}, +more}:
      (+e, g) = h
      (+le, w) = g
      +s = B.find(ts, 0n, 4n+x, 4n+y)
      +s2 = B.find(ts, 0n, 4n+x2, 4n+y2)
      +a = B.led(B.entry_kind(s, from, r), s, k, 4n+x, 4n+y, from, item, r)
      +b = B.led(B.entry_kind(s2, from2, t), s2, j, 4n+x2, 4n+y2, from2, item2, t)
      +la = B.leads(rest, ts, B.next(a, k))
      +lb = B.leads(more, ts, B.next(b, j))
      %Equal.sym(+List<B.Lead>, B.leads_of(B.join(a, k, la)), E.lead_in(a) <> B.leads_of(la), E.join_leads(a, k, la)) : LeadsLow(_, B.leads_of(B.join(b, j, lb)))
      %Equal.sym(+List<B.Lead>, B.leads_of(B.join(b, j, lb)), E.lead_in(b) <> B.leads_of(lb), E.join_leads(b, j, lb)) : LeadsLow(E.lead_in(a) <> B.leads_of(la), _)
      lead_low(E.lead_in(a), E.lead_in(b), item, item2, r, t, E.led_brings(B.entry_kind(s, from, r), s, k, 4n+x, 4n+y, from, item, r), E.led_brings(B.entry_kind(s2, from2, t), s2, j, 4n+x2, 4n+y2, from2, item2, t),
        e, le, B.leads_of(la), B.leads_of(lb), leads_low(rest, more, ts, B.next(a, k), B.next(b, j), w))

def keep_low(yes: Bool, +a: B.Lead, +b: B.Lead, +e: {B.lead_item(a) == B.lead_item(b) : M.Item}, +le: Rate.Le(E.lead_rate(a), E.lead_rate(b)), +xs: +List<B.Lead>, +ys: +List<B.Lead>, h: LeadsLow(xs, ys)) -> LeadsLow(B.keep(yes, a, xs), B.keep(yes, b, ys)):
  match yes:
    case True{}:
      (e, (le, h))
    case False{}:
      h

def group_low(xs: +List<B.Lead>, ys: +List<B.Lead>, +i: M.Item, +want: Bool, h: LeadsLow(xs, ys)) -> LeadsLow(B.group(xs, i, want), B.group(ys, i, want)):
  match xs ys:
    case Nil{} Nil{}:
      Unit{}
    case Nil{} Con{+b, +more}:
      Empty.absurd(LeadsLow(Nil{}, B.group(b <> more, i, want)), h)
    case Con{+a, +rest} Nil{}:
      Empty.absurd(LeadsLow(B.group(a <> rest, i, want), Nil{}), h)
    case Con{+a, +rest} Con{+b, +more}:
      (+e, g) = h
      (+le, w) = g
      %e : LeadsLow(B.group(a <> rest, i, want), B.keep(Bool.not(Bool.xor(M.same_item(_, i), want)), b, B.group(more, i, want)))
      keep_low(Bool.not(Bool.xor(M.same_item(B.lead_item(a), i), want)), a, b, e, le, B.group(rest, i, want), B.group(more, i, want), group_low(rest, more, i, want, w))

def append_low(xs: +List<B.Lead>, ys: +List<B.Lead>, +us: +List<B.Lead>, +vs: +List<B.Lead>, h: LeadsLow(xs, ys), g: LeadsLow(us, vs)) -> LeadsLow(List.append(&2, B.Lead, xs, us), List.append(&2, B.Lead, ys, vs)):
  match xs ys:
    case Nil{} Nil{}:
      g
    case Nil{} Con{+b, +more}:
      Empty.absurd(LeadsLow(us, List.append(&2, B.Lead, b <> more, vs)), h)
    case Con{+a, +rest} Nil{}:
      Empty.absurd(LeadsLow(List.append(&2, B.Lead, a <> rest, us), vs), h)
    case Con{+a, +rest} Con{+b, +more}:
      (e, f) = h
      (le, w) = f
      (e, (le, append_low(rest, more, us, vs, w, g)))

def first_low(xs: +List<B.Lead>, ys: +List<B.Lead>, h: LeadsLow(xs, ys)) -> {B.first_item(xs) == B.first_item(ys) : M.Item}:
  match xs ys:
    case Nil{} Nil{}:
      {==}
    case Nil{} Con{+b, +more}:
      Empty.absurd({B.first_item(Nil{}) == B.first_item(b <> more) : M.Item}, h)
    case Con{+a, +rest} Nil{}:
      Empty.absurd({B.first_item(a <> rest) == B.first_item(Nil{}) : M.Item}, h)
    case Con{+a, +rest} Con{+b, +more}:
      (e, f) = h
      e

def grouped_low(+xs: +List<B.Lead>, +ys: +List<B.Lead>, +h: LeadsLow(xs, ys)) -> LeadsLow(B.grouped(xs), B.grouped(ys)):
  +i = B.first_item(xs)
  %first_low(xs, ys, h) : LeadsLow(B.grouped(xs), List.append(&2, B.Lead, B.group(ys, _, True{}), B.group(ys, _, False{})))
  append_low(B.group(xs, i, True{}), B.group(ys, i, True{}), B.group(xs, i, False{}), B.group(ys, i, False{}), group_low(xs, ys, i, True{}, h), group_low(xs, ys, i, False{}, h))

def feeds_low(xs: +List<B.Lead>, ys: +List<B.Lead>, +k: Nat, +j: Nat, h: LeadsLow(xs, ys)) -> Under(feed_rates(B.feeds_of(xs, k)), feed_rates(B.feeds_of(ys, j))):
  match xs ys:
    case Nil{} Nil{}:
      Unit{}
    case Nil{} Con{+b, +more}:
      Empty.absurd(Under(Nil{}, feed_rates(B.feeds_of(b <> more, j))), h)
    case Con{+a, +rest} Nil{}:
      Empty.absurd(Under(feed_rates(B.feeds_of(a <> rest, k)), Nil{}), h)
    case Con{B.Lead{ia, ea, aa, da, +ra}, +rest} Con{B.Lead{ib, eb, ab, db, +rb}, +more}:
      (e, f) = h
      (le, w) = f
      (Service.per_tick_mono(ra, rb, le), feeds_low(rest, more, 1n+k, 1n+j, w))

def asked_low(d: B.Design, +as: +List<Rate.Rate>, +bs: +List<Rate.Rate>, h: Lower(L.inlets(L.supplied(d, as)), L.inlets(L.supplied(d, bs)))) -> Under(asked(L.supplied(d, as)), asked(L.supplied(d, bs))):
  match d:
    case B.Design{B.Layout{+w, +hh, +tiles}, +ins, +outs, +grid}:
      +ts = B.shift(tiles)
      +dr = B.drains(outs, ts)
      +a = B.leads(L.refit(ins, as), ts, B.tlen(ts))
      +b = B.leads(L.refit(ins, bs), ts, B.tlen(ts))
      feeds_low(B.grouped(B.leads_of(a)), B.grouped(B.leads_of(b)), Nat.add(B.tlen(ts), Nat.add(B.tlen(B.extra_of(a)), B.tlen(B.drain_extra(dr)))),
        Nat.add(B.tlen(ts), Nat.add(B.tlen(B.extra_of(b)), B.tlen(B.drain_extra(dr)))),
        grouped_low(B.leads_of(a), B.leads_of(b), leads_low(L.refit(ins, as), L.refit(ins, bs), ts, B.tlen(ts), B.tlen(ts), h)))

# ---- Finitely many supplies ----
# A print's inlets see an offered rate in two ways only: whether it is above 11
# a second, which decides the block outside, and as a guarantee, where a lower
# rate asks for more. So a few rates for each inlet stand for all.

# An inlet may bring r: old is its own rate, u what is used, t what the others bring.
def wants(+old: Rate.Rate, +u: Rate.Rate, +t: Rate.Rate, +r: Rate.Rate) -> Bool:
  Rate.is_le(old, r) || Rate.is_le(u, Rate.add(r, t))

# The lowest such rate below r. own: the inlet's own rate is one.
def lowest(own: Bool, old: Rate.Rate, u: Rate.Rate, t: Rate.Rate) -> Rate.Rate:
  match own:
    case True{}:
      old
    case False{}:
      minus(u, t)

def lowest_ok(b: Bool, +old: Rate.Rate, +u: Rate.Rate, +t: Rate.Rate, +r: Rate.Rate, +e: {Rate.is_le(old, r) == b : Bool}, +h: M.Yes(b || Rate.is_le(u, Rate.add(r, t)))) ->
    M.Both(M.Yes(wants(old, u, t, lowest(b, old, u, t))), Rate.Le(lowest(b, old, u, t), r)):
  match b:
    case True{}:
      (or_left(Rate.is_le(old, old), Rate.is_le(u, Rate.add(old, t)), Rate.refl(old)), e)
    case False{}:
      (or_right(Rate.is_le(old, minus(u, t)), Rate.is_le(u, Rate.add(minus(u, t), t)), minus_back(u, t)), minus_low(u, t, r, h))

def wants_go(b: Bool, +old: Rate.Rate, +u: Rate.Rate, +t: Rate.Rate, +r: Rate.Rate, +s: Rate.Rate, +le: Rate.Le(r, s), +e: {Rate.is_le(old, r) == b : Bool}, +h: M.Yes(b || Rate.is_le(u, Rate.add(r, t)))) -> M.Yes(wants(old, u, t, s)):
  match b:
    case True{}:
      or_left(Rate.is_le(old, s), Rate.is_le(u, Rate.add(s, t)), Rate.trans(old, r, s, e, le))
    case False{}:
      or_right(Rate.is_le(old, s), Rate.is_le(u, Rate.add(s, t)), Rate.trans(u, Rate.add(r, t), Rate.add(s, t), h, Rate.add_mono(r, s, t, t, le, Rate.refl(t))))

def wants_up(+old: Rate.Rate, +u: Rate.Rate, +t: Rate.Rate, +r: Rate.Rate, +s: Rate.Rate, +le: Rate.Le(r, s), +h: M.Yes(wants(old, u, t, r))) -> M.Yes(wants(old, u, t, s)):
  wants_go(Rate.is_le(old, r), old, u, t, r, s, le, {==}, h)

def takes_down(s: Maybe<&2, B.Spot>, +x: Rate.Rate, +r: Rate.Rate, +le: Rate.Le(x, r), +h: M.Yes(L.takes(s, r))) -> M.Yes(L.takes(s, x)):
  match s:
    case None{}:
      h
    case Some{B.Spot{k, B.Tile{+b, x0, y0, rot, item, to, links}}}:
      Rate.trans(x, r, B.carries(b), le, h)

def top(s: Maybe<&2, B.Spot>) -> Rate.Rate:
  match s:
    case None{}:
      Rate.Rate{0n, 0n}
    case Some{B.Spot{k, B.Tile{b, x0, y0, rot, item, to, links}}}:
      B.carries(b)

def top_ok(s: Maybe<&2, B.Spot>, +r: Rate.Rate, +h: M.Yes(L.takes(s, r))) -> M.Both(M.Yes(L.takes(s, top(s))), Rate.Le(r, top(s))):
  match s:
    case None{}:
      Empty.absurd(M.Both(M.Yes(False{}), Rate.Le(r, Rate.Rate{0n, 0n})), M.clash(h))
    case Some{B.Spot{k, B.Tile{+b, x0, y0, rot, item, to, links}}}:
      (Rate.refl(B.carries(b)), h)

def fast_clash(+p: Nat, +q: Nat, +n: Nat, +m: Nat, a: I.covers(1n+Nat.mul(11n, 1n+p), n), b: I.covers(Nat.mul(n, 1n+q), Nat.mul(m, 1n+p)), c: I.covers(m, Nat.mul(11n, 1n+q))) -> Empty:
  +pp = {1n+p : Nat}
  +qq = {1n+q : Nat}
  +w = Nat.mul(Nat.mul(11n, pp), qq)
  +x = {times_r(1n+Nat.mul(11n, pp), n, qq, a) : I.covers(Nat.add(qq, w), Nat.mul(n, qq))}
  +y = {(%Rate.mul_right(11n, qq, pp) : I.covers(Nat.mul(m, pp), _); times_r(m, Nat.mul(11n, qq), pp, c)) : I.covers(Nat.mul(m, pp), w)}
  Calm.lin1([q, w], Calm.P{Calm.P{Calm.K{1n}, Calm.V{0n}}, Calm.V{1n}}, Calm.V{1n}, Calm.K{1n}, Calm.K{0n}, {==},
    Rep.le_trans(Nat.add(qq, w), Nat.mul(m, pp), w, Rep.le_trans(Nat.add(qq, w), Nat.mul(n, qq), Nat.mul(m, pp), x, b), y))

def fast_go(b: Bool, +n: Nat, +p: Nat, +m: Nat, +q: Nat, +f: M.Yes(Nat.is_lt(Nat.mul(11n, 1n+p), n)), +le: M.Yes(Nat.is_le(Nat.mul(n, 1n+q), Nat.mul(m, 1n+p))),
  +e: {Nat.is_lt(Nat.mul(11n, 1n+q), m) == b : Bool}) -> M.Yes(b):
  match b:
    case True{}:
      {==}
    case False{}:
      Empty.absurd(M.Yes(False{}), fast_clash(p, q, n, m, A.covers_of_le(1n+Nat.mul(11n, 1n+p), n, A.succ_le_of_lt(Nat.mul(11n, 1n+p), n, f)),
        A.covers_of_le(Nat.mul(n, 1n+q), Nat.mul(m, 1n+p), le), A.covers_of_le(m, Nat.mul(11n, 1n+q), A.le_of_lt_false(Nat.mul(11n, 1n+q), m, e))))

def fast_up(r: Rate.Rate, t: Rate.Rate, +le: Rate.Le(r, t), +f: M.Yes(B.fast(r))) -> M.Yes(B.fast(t)):
  match r t:
    case Rate.Rate{+n, +p} Rate.Rate{+m, +q}:
      fast_go(Nat.is_lt(Nat.mul(11n, 1n+q), m), n, p, m, q, f, le, {==})

def slow_down(b: Bool, +r: Rate.Rate, +t: Rate.Rate, +le: Rate.Le(r, t), +e: {B.fast(r) == b : Bool}, +f: {B.fast(t) == False{} : Bool}) -> {b == False{} : Bool}:
  match b:
    case False{}:
      {==}
    case True{}:
      Empty.absurd({True{} == False{} : Bool}, A.true_false(Equal.trans(Bool, True{}, B.fast(t), False{}, Equal.sym(Bool, B.fast(t), True{}, fast_up(r, t, le, e)), f)))

# ---- The rates that stand for the offered ones ----

def total_more(+x: Nat, +y: Nat, +from: Game.Rot, +item: M.Item, +r: Rate.Rate, +rest: +List<P.Inlet>) ->
    {P.total(P.Inlet{x, y, from, item, r} <> rest, item) == Rate.add(r, P.total(rest, item)) : Rate.Rate}:
  %Equal.sym(Bool, M.same_item(item, item), True{}, M.item_same(item)) : {P.counted(_, r, P.total(rest, item)) == Rate.add(r, P.total(rest, item)) : Rate.Rate}
  {==}

# With the same block outside: the most the inlet's block carries, or the lowest.
def paced_rate(f: Bool, own: Bool, old: Rate.Rate, u: Rate.Rate, t: Rate.Rate, s: Maybe<&2, B.Spot>) -> Rate.Rate:
  match f:
    case True{}:
      top(s)
    case False{}:
      lowest(own, old, u, t)

def RateFine(+old: Rate.Rate, +u: Rate.Rate, +t: Rate.Rate, +s: Maybe<&2, B.Spot>, +r: Rate.Rate, +p: Rate.Rate) -> Data:
  M.Both(M.Yes(L.takes(s, p)), M.Both(M.Yes(wants(old, u, t, p)), {B.fast(p) == B.fast(r) : Bool}))

def top_fine(+old: Rate.Rate, +u: Rate.Rate, +t: Rate.Rate, +s: Maybe<&2, B.Spot>, +r: Rate.Rate, +e: {B.fast(r) == True{} : Bool}, +h: M.Yes(wants(old, u, t, r)), k: M.Both(M.Yes(L.takes(s, top(s))), Rate.Le(r, top(s)))) -> RateFine(old, u, t, s, r, top(s)):
  (a, +b) = k
  (a, (wants_up(old, u, t, r, top(s), b, h), Equal.trans(Bool, B.fast(top(s)), True{}, B.fast(r), fast_up(r, top(s), b, e), Equal.sym(Bool, B.fast(r), True{}, e))))

def low_fine(+old: Rate.Rate, +u: Rate.Rate, +t: Rate.Rate, +s: Maybe<&2, B.Spot>, +r: Rate.Rate, +p: Rate.Rate, +e: {B.fast(r) == False{} : Bool}, +g: M.Yes(L.takes(s, r)), k: M.Both(M.Yes(wants(old, u, t, p)), Rate.Le(p, r))) -> RateFine(old, u, t, s, r, p):
  (a, +b) = k
  (takes_down(s, p, r, b, g), (a, Equal.trans(Bool, B.fast(p), False{}, B.fast(r), slow_down(B.fast(p), p, r, b, {==}, e), Equal.sym(Bool, B.fast(r), False{}, e))))

def paced_fine(f: Bool, +old: Rate.Rate, +u: Rate.Rate, +t: Rate.Rate, +s: Maybe<&2, B.Spot>, +r: Rate.Rate, +e: {B.fast(r) == f : Bool}, +g: M.Yes(L.takes(s, r)), +h: M.Yes(wants(old, u, t, r))) ->
    RateFine(old, u, t, s, r, paced_rate(f, Rate.is_le(old, r), old, u, t, s)):
  match f:
    case True{}:
      top_fine(old, u, t, s, r, e, h, top_ok(s, r, g))
    case False{}:
      low_fine(old, u, t, s, r, lowest(Rate.is_le(old, r), old, u, t), e, g, lowest_ok(Rate.is_le(old, r), old, u, t, r, {==}, h))

def stand_rates(ins: +List<P.Inlet>, rs: +List<Rate.Rate>, +before: +List<P.Inlet>, +tiles: +List<B.Tile>, +q: Rate.Request) -> +List<Rate.Rate>:
  match ins rs:
    case Con{P.Inlet{+x, +y, +from, +item, +old}, +rest} Con{+r, more}:
      paced_rate(B.fast(r), Rate.is_le(old, r), old, L.use(q, item), P.total(List.append(&2, P.Inlet, before, rest), item), B.find(tiles, 0n, x, y)) <>
        stand_rates(rest, more, P.Inlet{x, y, from, item, old} <> before, tiles, q)
    case _ _:
      Nil{}

def paced_self(xs: +List<P.Inlet>) -> Paced(xs, xs):
  match xs:
    case Nil{}:
      Unit{}
    case Con{P.Inlet{x, y, from, item, r}, rest}:
      ({==}, ({==}, paced_self(rest)))

def offer_step(+x: Nat, +y: Nat, +from: Game.Rot, +item: M.Item, +old: Rate.Rate, +rest: +List<P.Inlet>, +before: +List<P.Inlet>, +tiles: +List<B.Tile>, +q: Rate.Request, +p: Rate.Rate, +more: +List<Rate.Rate>,
  +a: M.Yes(L.takes(B.find(tiles, 0n, x, y), p)), +b: M.Yes(wants(old, L.use(q, item), P.total(List.append(&2, P.Inlet, before, rest), item), p)), +c: M.Yes(L.offer(rest, more, P.Inlet{x, y, from, item, old} <> before, tiles, q))) ->
    M.Yes(L.offer(P.Inlet{x, y, from, item, old} <> rest, p <> more, before, tiles, q)):
  +others = List.append(&2, P.Inlet, before, rest)
  +w = Rate.is_le(old, p) || Rate.is_le(L.use(q, item), P.total(P.Inlet{x, y, from, item, p} <> others, item))
  +z = L.offer(rest, more, P.Inlet{x, y, from, item, old} <> before, tiles, q)
  M.joined(L.takes(B.find(tiles, 0n, x, y), p), w && z, a, M.joined(w, z,
    (%Equal.sym(Rate.Rate, P.total(P.Inlet{x, y, from, item, p} <> others, item), Rate.add(p, P.total(others, item)), total_more(x, y, from, item, p, others)) :
      M.Yes(Rate.is_le(old, p) || Rate.is_le(L.use(q, item), _)); b), c))

# What an offer says of its first inlet, and the rest of it.
def Offered(+x: Nat, +y: Nat, +from: Game.Rot, +item: M.Item, +old: Rate.Rate, +rest: +List<P.Inlet>, +before: +List<P.Inlet>, +tiles: +List<B.Tile>, +q: Rate.Request, +p: Rate.Rate, +more: +List<Rate.Rate>) -> Data:
  M.Both(M.Yes(L.takes(B.find(tiles, 0n, x, y), p)), M.Both(M.Yes(wants(old, L.use(q, item), P.total(List.append(&2, P.Inlet, before, rest), item), p)), M.Yes(L.offer(rest, more, P.Inlet{x, y, from, item, old} <> before, tiles, q))))

def offer_back(+x: Nat, +y: Nat, +from: Game.Rot, +item: M.Item, +old: Rate.Rate, +rest: +List<P.Inlet>, +before: +List<P.Inlet>, +tiles: +List<B.Tile>, +q: Rate.Request, +p: Rate.Rate, +more: +List<Rate.Rate>,
  +h: M.Yes(L.offer(P.Inlet{x, y, from, item, old} <> rest, p <> more, before, tiles, q))) -> Offered(x, y, from, item, old, rest, before, tiles, q, p, more):
  +others = List.append(&2, P.Inlet, before, rest)
  +w = Rate.is_le(old, p) || Rate.is_le(L.use(q, item), P.total(P.Inlet{x, y, from, item, p} <> others, item))
  +z = L.offer(rest, more, P.Inlet{x, y, from, item, old} <> before, tiles, q)
  +k = L.takes(B.find(tiles, 0n, x, y), p)
  (M.left(k, w && z, h), ((%total_more(x, y, from, item, p, others) : M.Yes(Rate.is_le(old, p) || Rate.is_le(L.use(q, item), _)); M.left(w, z, M.right(k, w && z, h))), M.right(w, z, M.right(k, w && z, h))))

def StandRs(+ins: +List<P.Inlet>, +rs: +List<Rate.Rate>, +before: +List<P.Inlet>, +tiles: +List<B.Tile>, +q: Rate.Request, +ps: +List<Rate.Rate>) -> Data:
  M.Both(M.Yes(L.offer(ins, ps, before, tiles, q)), Paced(L.refit(ins, ps), L.refit(ins, rs)))

def stand_rs_step(+x: Nat, +y: Nat, +from: Game.Rot, +item: M.Item, +old: Rate.Rate, +rest: +List<P.Inlet>, +before: +List<P.Inlet>, +tiles: +List<B.Tile>, +q: Rate.Request, +r: Rate.Rate, +more: +List<Rate.Rate>, +p: Rate.Rate, +ps: +List<Rate.Rate>,
  h: RateFine(old, L.use(q, item), P.total(List.append(&2, P.Inlet, before, rest), item), B.find(tiles, 0n, x, y), r, p), g: StandRs(rest, more, P.Inlet{x, y, from, item, old} <> before, tiles, q, ps)) ->
    StandRs(P.Inlet{x, y, from, item, old} <> rest, r <> more, before, tiles, q, p <> ps):
  (a, k) = h
  (b, c) = k
  (u, v) = g
  (offer_step(x, y, from, item, old, rest, before, tiles, q, p, ps, a, b, u), ({==}, (c, v)))

def stand_rs_go(+x: Nat, +y: Nat, +from: Game.Rot, +item: M.Item, +old: Rate.Rate, +rest: +List<P.Inlet>, +before: +List<P.Inlet>, +tiles: +List<B.Tile>, +q: Rate.Request, +r: Rate.Rate, +more: +List<Rate.Rate>, +ps: +List<Rate.Rate>,
  h: Offered(x, y, from, item, old, rest, before, tiles, q, r, more), next: @o:M.Yes(L.offer(rest, more, P.Inlet{x, y, from, item, old} <> before, tiles, q)) -> StandRs(rest, more, P.Inlet{x, y, from, item, old} <> before, tiles, q, ps)) ->
    StandRs(P.Inlet{x, y, from, item, old} <> rest, r <> more, before, tiles, q,
      paced_rate(B.fast(r), Rate.is_le(old, r), old, L.use(q, item), P.total(List.append(&2, P.Inlet, before, rest), item), B.find(tiles, 0n, x, y)) <> ps):
  (+a, k) = h
  (+b, c) = k
  +u = L.use(q, item)
  +t = P.total(List.append(&2, P.Inlet, before, rest), item)
  +s = B.find(tiles, 0n, x, y)
  stand_rs_step(x, y, from, item, old, rest, before, tiles, q, r, more, paced_rate(B.fast(r), Rate.is_le(old, r), old, u, t, s), ps, paced_fine(B.fast(r), old, u, t, s, r, {==}, a, b), next(c))

def stand_rs(ins: +List<P.Inlet>, rs: +List<Rate.Rate>, +before: +List<P.Inlet>, +tiles: +List<B.Tile>, +q: Rate.Request, +h: M.Yes(L.offer(ins, rs, before, tiles, q))) -> StandRs(ins, rs, before, tiles, q, stand_rates(ins, rs, before, tiles, q)):
  match ins rs:
    case Nil{} Nil{}:
      ({==}, Unit{})
    case Nil{} Con{+r, +more}:
      ({==}, Unit{})
    case Con{P.Inlet{+x, +y, +from, +item, +old}, +rest} Nil{}:
      ({==}, paced_self(P.Inlet{x, y, from, item, old} <> rest))
    case Con{P.Inlet{+x, +y, +from, +item, +old}, +rest} Con{+r, +more}:
      +b2 = {P.Inlet{x, y, from, item, old} <> before : +List<P.Inlet>}
      stand_rs_go(x, y, from, item, old, rest, before, tiles, q, r, more, stand_rates(rest, more, b2, tiles, q), offer_back(x, y, from, item, old, rest, before, tiles, q, r, more, h),
        o => stand_rs(rest, more, b2, tiles, q, o))

# ---- The guarantees that stand for the offered ones ----

# With a fast connection at least 11 a second.
def low_rate(f: Bool, high: Bool, p: Rate.Rate) -> Rate.Rate:
  match f high:
    case False{} high:
      p
    case True{} True{}:
      p
    case True{} False{}:
      eleven()

def LowFine(+old: Rate.Rate, +u: Rate.Rate, +t: Rate.Rate, +s: Maybe<&2, B.Spot>, +f: Bool, +g: Rate.Rate, +p: Rate.Rate) -> Data:
  M.Both(M.Yes(L.takes(s, p)), M.Both(M.Yes(wants(old, u, t, p)), M.Both(Rate.Le(p, g), M.Yes(Bool.not(f) || Rate.is_le(eleven(), p)))))

def le_flip(+a: Rate.Rate, +b: Rate.Rate, +e: {Rate.is_le(a, b) == False{} : Bool}) -> Rate.Le(b, a):
  +x = Nat.mul(Rate.num(a), Rate.den(b))
  +y = Nat.mul(Rate.num(b), Rate.den(a))
  A.le_of_covers(y, x, Rep.le_trans(y, 1n+y, x, Calm.lin([y], Calm.V{0n}, Calm.P{Calm.K{1n}, Calm.V{0n}}, {==}), A.covers_of_le(1n+y, x, A.succ_le_of_lt(y, x, A.lt_of_le_false(x, y, e)))))

def low_rate_fine(f: Bool, high: Bool, +old: Rate.Rate, +u: Rate.Rate, +t: Rate.Rate, +s: Maybe<&2, B.Spot>, +g: Rate.Rate, +p: Rate.Rate, +e: {Rate.is_le(eleven(), p) == high : Bool}, +k: M.Yes(L.takes(s, g)),
  +suit: M.Yes(Bool.not(f) || Rate.is_le(eleven(), g)), h: M.Both(M.Yes(wants(old, u, t, p)), Rate.Le(p, g))) -> LowFine(old, u, t, s, f, g, low_rate(f, high, p)):
  match f high:
    case False{} high:
      (a, +b) = h
      (takes_down(s, p, g, b, k), (a, (b, {==})))
    case True{} True{}:
      (a, +b) = h
      (takes_down(s, p, g, b, k), (a, (b, e)))
    case True{} False{}:
      (+a, b) = h
      (takes_down(s, eleven(), g, suit, k), (wants_up(old, u, t, p, eleven(), le_flip(eleven(), p, e), a), (suit, {==})))

def first_fast(xs: +List<P.Inlet>) -> Bool:
  match xs:
    case Nil{}:
      False{}
    case Con{P.Inlet{x, y, from, item, r}, rest}:
      B.fast(r)

def later(xs: +List<P.Inlet>) -> +List<P.Inlet>:
  match xs:
    case Nil{}:
      Nil{}
    case Con{i, rest}:
      rest

def stand_low(ins: +List<P.Inlet>, gs: +List<Rate.Rate>, +xs: +List<P.Inlet>, +before: +List<P.Inlet>, +tiles: +List<B.Tile>, +q: Rate.Request) -> +List<Rate.Rate>:
  match ins gs:
    case Con{P.Inlet{+x, +y, +from, +item, +old}, +rest} Con{+g, more}:
      +p = lowest(Rate.is_le(old, g), old, L.use(q, item), P.total(List.append(&2, P.Inlet, before, rest), item))
      low_rate(first_fast(xs), Rate.is_le(eleven(), p), p) <> stand_low(rest, more, later(xs), P.Inlet{x, y, from, item, old} <> before, tiles, q)
    case _ _:
      Nil{}

def lower_self(xs: +List<P.Inlet>) -> Lower(xs, xs):
  match xs:
    case Nil{}:
      Unit{}
    case Con{P.Inlet{x, y, from, item, +r}, rest}:
      ({==}, (Rate.refl(r), lower_self(rest)))

def StandGs(+ins: +List<P.Inlet>, +gs: +List<Rate.Rate>, +xs: +List<P.Inlet>, +before: +List<P.Inlet>, +tiles: +List<B.Tile>, +q: Rate.Request, +ps: +List<Rate.Rate>) -> Data:
  M.Both(M.Yes(L.offer(ins, ps, before, tiles, q)), M.Both(Lower(L.refit(ins, ps), L.refit(ins, gs)), M.Yes(suits(xs, L.refit(ins, ps)))))

def suits_step(xs: +List<P.Inlet>, +x: Nat, +y: Nat, +from: Game.Rot, +item: M.Item, +p: Rate.Rate, +ys: +List<P.Inlet>, +a: M.Yes(Bool.not(first_fast(xs)) || Rate.is_le(eleven(), p)), +b: M.Yes(suits(later(xs), ys))) ->
    M.Yes(suits(xs, P.Inlet{x, y, from, item, p} <> ys)):
  match xs:
    case Nil{}:
      {==}
    case Con{P.Inlet{x2, y2, from2, item2, +r}, +rest}:
      M.joined(Bool.not(B.fast(r)) || Rate.is_le(eleven(), p), suits(rest, ys), a, b)

def suits_first(xs: +List<P.Inlet>, +x: Nat, +y: Nat, +from: Game.Rot, +item: M.Item, +p: Rate.Rate, +ys: +List<P.Inlet>, +h: M.Yes(suits(xs, P.Inlet{x, y, from, item, p} <> ys))) ->
    M.Yes(Bool.not(first_fast(xs)) || Rate.is_le(eleven(), p)):
  match xs:
    case Nil{}:
      {==}
    case Con{P.Inlet{x2, y2, from2, item2, +r}, +rest}:
      M.left(Bool.not(B.fast(r)) || Rate.is_le(eleven(), p), suits(rest, ys), h)

def suits_later(xs: +List<P.Inlet>, +x: Nat, +y: Nat, +from: Game.Rot, +item: M.Item, +p: Rate.Rate, +ys: +List<P.Inlet>, +h: M.Yes(suits(xs, P.Inlet{x, y, from, item, p} <> ys))) -> M.Yes(suits(later(xs), ys)):
  match xs:
    case Nil{}:
      {==}
    case Con{P.Inlet{x2, y2, from2, item2, +r}, +rest}:
      M.right(Bool.not(B.fast(r)) || Rate.is_le(eleven(), p), suits(rest, ys), h)

def stand_gs_step(+x: Nat, +y: Nat, +from: Game.Rot, +item: M.Item, +old: Rate.Rate, +rest: +List<P.Inlet>, +xs: +List<P.Inlet>, +before: +List<P.Inlet>, +tiles: +List<B.Tile>, +q: Rate.Request, +r: Rate.Rate, +more: +List<Rate.Rate>, +p: Rate.Rate, +ps: +List<Rate.Rate>,
  h: LowFine(old, L.use(q, item), P.total(List.append(&2, P.Inlet, before, rest), item), B.find(tiles, 0n, x, y), first_fast(xs), r, p), g: StandGs(rest, more, later(xs), P.Inlet{x, y, from, item, old} <> before, tiles, q, ps)) ->
    StandGs(P.Inlet{x, y, from, item, old} <> rest, r <> more, xs, before, tiles, q, p <> ps):
  (a, k) = h
  (b, k2) = k
  (c, d) = k2
  (u, v) = g
  (v1, v2) = v
  (offer_step(x, y, from, item, old, rest, before, tiles, q, p, ps, a, b, u), (({==}, (c, v1)), suits_step(xs, x, y, from, item, p, L.refit(rest, ps), d, v2)))

def stand_gs_go(+x: Nat, +y: Nat, +from: Game.Rot, +item: M.Item, +old: Rate.Rate, +rest: +List<P.Inlet>, +xs: +List<P.Inlet>, +before: +List<P.Inlet>, +tiles: +List<B.Tile>, +q: Rate.Request, +g: Rate.Rate, +more: +List<Rate.Rate>, +p: Rate.Rate, +ps: +List<Rate.Rate>,
  +e: {p == lowest(Rate.is_le(old, g), old, L.use(q, item), P.total(List.append(&2, P.Inlet, before, rest), item)) : Rate.Rate},
  h: Offered(x, y, from, item, old, rest, before, tiles, q, g, more), +suit: M.Yes(suits(xs, P.Inlet{x, y, from, item, g} <> L.refit(rest, more))),
  next: @o:M.Yes(L.offer(rest, more, P.Inlet{x, y, from, item, old} <> before, tiles, q)) -> StandGs(rest, more, later(xs), P.Inlet{x, y, from, item, old} <> before, tiles, q, ps)) ->
    StandGs(P.Inlet{x, y, from, item, old} <> rest, g <> more, xs, before, tiles, q, low_rate(first_fast(xs), Rate.is_le(eleven(), p), p) <> ps):
  (+a, k) = h
  (+b, c) = k
  +u = L.use(q, item)
  +t = P.total(List.append(&2, P.Inlet, before, rest), item)
  +s = B.find(tiles, 0n, x, y)
  stand_gs_step(x, y, from, item, old, rest, xs, before, tiles, q, g, more, low_rate(first_fast(xs), Rate.is_le(eleven(), p), p), ps,
    low_rate_fine(first_fast(xs), Rate.is_le(eleven(), p), old, u, t, s, g, p, {==}, a, suits_first(xs, x, y, from, item, g, L.refit(rest, more), suit),
      (%Equal.sym(Rate.Rate, p, lowest(Rate.is_le(old, g), old, u, t), e) : M.Both(M.Yes(wants(old, u, t, _)), Rate.Le(_, g)); lowest_ok(Rate.is_le(old, g), old, u, t, g, {==}, b))), next(c))

def stand_gs(ins: +List<P.Inlet>, gs: +List<Rate.Rate>, +xs: +List<P.Inlet>, +before: +List<P.Inlet>, +tiles: +List<B.Tile>, +q: Rate.Request, +h: M.Yes(L.offer(ins, gs, before, tiles, q)), +suit: M.Yes(suits(xs, L.refit(ins, gs)))) ->
    StandGs(ins, gs, xs, before, tiles, q, stand_low(ins, gs, xs, before, tiles, q)):
  match ins gs:
    case Nil{} Nil{}:
      ({==}, (Unit{}, suit))
    case Nil{} Con{+r, +more}:
      ({==}, (Unit{}, suit))
    case Con{P.Inlet{+x, +y, +from, +item, +old}, +rest} Nil{}:
      ({==}, (lower_self(P.Inlet{x, y, from, item, old} <> rest), suit))
    case Con{P.Inlet{+x, +y, +from, +item, +old}, +rest} Con{+g, +more}:
      +b2 = {P.Inlet{x, y, from, item, old} <> before : +List<P.Inlet>}
      stand_gs_go(x, y, from, item, old, rest, xs, before, tiles, q, g, more, lowest(Rate.is_le(old, g), old, L.use(q, item), P.total(List.append(&2, P.Inlet, before, rest), item)), stand_low(rest, more, later(xs), b2, tiles, q), {==},
        offer_back(x, y, from, item, old, rest, before, tiles, q, g, more, h), suit,
        o => stand_gs(rest, more, later(xs), b2, tiles, q, o, suits_later(xs, x, y, from, item, g, L.refit(rest, more), suit)))

# ---- The list of cases ----

def standing(+old: Rate.Rate, +u: Rate.Rate, +t: Rate.Rate, +s: Maybe<&2, B.Spot>) -> +List<Rate.Rate>:
  [top(s), old, minus(u, t), eleven()]

def supplies(ins: +List<P.Inlet>, +before: +List<P.Inlet>, +tiles: +List<B.Tile>, +q: Rate.Request) -> +List<+List<Rate.Rate>>:
  match ins:
    case Nil{}:
      [Nil{}]
    case Con{P.Inlet{+x, +y, +from, +item, +old}, +rest}:
      Nil{} <> Fin.map(~Unit, ~(Fin.Both(Rate.Rate, +List<Rate.Rate>)), ~(+List<Rate.Rate>), ~(Fin.cons(~Rate.Rate)), Unit{},
        Fin.pairs(Rate.Rate, +List<Rate.Rate>, standing(old, L.use(q, item), P.total(List.append(&2, P.Inlet, before, rest), item), B.find(tiles, 0n, x, y)),
          supplies(rest, P.Inlet{x, y, from, item, old} <> before, tiles, q)))

def lowest_in(b: Bool, +old: Rate.Rate, +u: Rate.Rate, +t: Rate.Rate, +s: Maybe<&2, B.Spot>) -> Fin.In(Rate.Rate, lowest(b, old, u, t), standing(old, u, t, s)):
  match b:
    case True{}:
      Inr{Inl{{==}}}
    case False{}:
      Inr{Inr{Inl{{==}}}}

def paced_in(f: Bool, +b: Bool, +old: Rate.Rate, +u: Rate.Rate, +t: Rate.Rate, +s: Maybe<&2, B.Spot>) -> Fin.In(Rate.Rate, paced_rate(f, b, old, u, t, s), standing(old, u, t, s)):
  match f:
    case True{}:
      Inl{{==}}
    case False{}:
      lowest_in(b, old, u, t, s)

def low_in(f: Bool, high: Bool, +b: Bool, +old: Rate.Rate, +u: Rate.Rate, +t: Rate.Rate, +s: Maybe<&2, B.Spot>) -> Fin.In(Rate.Rate, low_rate(f, high, lowest(b, old, u, t)), standing(old, u, t, s)):
  match f high:
    case False{} high:
      lowest_in(b, old, u, t, s)
    case True{} True{}:
      lowest_in(b, old, u, t, s)
    case True{} False{}:
      Inr{Inr{Inr{Inl{{==}}}}}

def supply_in(+x: Nat, +y: Nat, +from: Game.Rot, +item: M.Item, +old: Rate.Rate, +rest: +List<P.Inlet>, +before: +List<P.Inlet>, +tiles: +List<B.Tile>, +q: Rate.Request, +p: Rate.Rate, +ps: +List<Rate.Rate>,
  a: Fin.In(Rate.Rate, p, standing(old, L.use(q, item), P.total(List.append(&2, P.Inlet, before, rest), item), B.find(tiles, 0n, x, y))),
  b: Fin.In(+List<Rate.Rate>, ps, supplies(rest, P.Inlet{x, y, from, item, old} <> before, tiles, q))) -> Fin.In(+List<Rate.Rate>, p <> ps, supplies(P.Inlet{x, y, from, item, old} <> rest, before, tiles, q)):
  +us = standing(old, L.use(q, item), P.total(List.append(&2, P.Inlet, before, rest), item), B.find(tiles, 0n, x, y))
  +more = supplies(rest, P.Inlet{x, y, from, item, old} <> before, tiles, q)
  Inr{Fin.in_map(~Unit, ~(Fin.Both(Rate.Rate, +List<Rate.Rate>)), ~(+List<Rate.Rate>), ~(Fin.cons(~Rate.Rate)), Unit{}, (p, ps), Fin.pairs(Rate.Rate, +List<Rate.Rate>, us, more),
    Fin.in_pairs(Rate.Rate, +List<Rate.Rate>, p, ps, us, more, a, b))}

def stand_rs_in(ins: +List<P.Inlet>, rs: +List<Rate.Rate>, +before: +List<P.Inlet>, +tiles: +List<B.Tile>, +q: Rate.Request) -> Fin.In(+List<Rate.Rate>, stand_rates(ins, rs, before, tiles, q), supplies(ins, before, tiles, q)):
  match ins rs:
    case Nil{} Nil{}:
      Inl{{==}}
    case Nil{} Con{+r, +more}:
      Inl{{==}}
    case Con{P.Inlet{+x, +y, +from, +item, +old}, +rest} Nil{}:
      Inl{{==}}
    case Con{P.Inlet{+x, +y, +from, +item, +old}, +rest} Con{+r, +more}:
      +b2 = {P.Inlet{x, y, from, item, old} <> before : +List<P.Inlet>}
      +u = L.use(q, item)
      +t = P.total(List.append(&2, P.Inlet, before, rest), item)
      +s = B.find(tiles, 0n, x, y)
      supply_in(x, y, from, item, old, rest, before, tiles, q, paced_rate(B.fast(r), Rate.is_le(old, r), old, u, t, s), stand_rates(rest, more, b2, tiles, q),
        paced_in(B.fast(r), Rate.is_le(old, r), old, u, t, s), stand_rs_in(rest, more, b2, tiles, q))

def stand_gs_in(ins: +List<P.Inlet>, gs: +List<Rate.Rate>, +xs: +List<P.Inlet>, +before: +List<P.Inlet>, +tiles: +List<B.Tile>, +q: Rate.Request) -> Fin.In(+List<Rate.Rate>, stand_low(ins, gs, xs, before, tiles, q), supplies(ins, before, tiles, q)):
  match ins gs:
    case Nil{} Nil{}:
      Inl{{==}}
    case Nil{} Con{+r, +more}:
      Inl{{==}}
    case Con{P.Inlet{+x, +y, +from, +item, +old}, +rest} Nil{}:
      Inl{{==}}
    case Con{P.Inlet{+x, +y, +from, +item, +old}, +rest} Con{+g, +more}:
      +b2 = {P.Inlet{x, y, from, item, old} <> before : +List<P.Inlet>}
      +u = L.use(q, item)
      +t = P.total(List.append(&2, P.Inlet, before, rest), item)
      +p = lowest(Rate.is_le(old, g), old, u, t)
      supply_in(x, y, from, item, old, rest, before, tiles, q, low_rate(first_fast(xs), Rate.is_le(eleven(), p), p), stand_low(rest, more, later(xs), b2, tiles, q),
        low_in(first_fast(xs), Rate.is_le(eleven(), p), Rate.is_le(old, g), old, u, t, B.find(tiles, 0n, x, y)), stand_gs_in(rest, more, later(xs), b2, tiles, q))

# ---- The decision ----

def share_of(+q: Rate.Request, +n: Nat) -> Rate.Request:
  M.split(q, Nat.sub(n, 1n))

# rs and gs as keeps_any has them.
def allowed(+d: B.Design, +q: Rate.Request, +n: Nat, +rs: +List<Rate.Rate>, +gs: +List<Rate.Rate>) -> Bool:
  L.offers(d, rs, share_of(q, n)) && (L.offers(d, gs, share_of(q, n)) && suits(L.inlets(L.supplied(d, rs)), L.inlets(L.supplied(d, gs))))

# The print fails: at rates the outside may offer and at one luck, a loop the
# plant can reach under arrivals that keep the guarantee makes too little.
def Fails(+q: Rate.Request, +d: B.Design, +n: Nat) -> Type:
  &rs:+List<Rate.Rate> -> &gs:+List<Rate.Rate> -> &ok:M.Yes(allowed(d, q, n, rs, gs)) -> SlowBy(q, n, L.supplied(d, rs), asked(L.supplied(d, gs)))

def slowby_not(+q: Rate.Request, +n: Nat, +d: B.Design, +gs: +List<Rate.Rate>, w: SlowBy(q, n, d, gs), h: @l:B.Luck -> holds(L.Filed{}, q, n, d, gs, l)) -> Empty:
  (+l, x) = w
  slow_not_holds(q, n, d, gs, l, x, h(l))

law fails_not:
  for +q: Rate.Request
  for +d: B.Design
  for +n: Nat
  for w: Fails(q, d, n)
  for h: keeps_any(L.Filed{}, q, d, n)
  Empty

def fails_not(q, d, n, w, h):
  (+rs, +gs, +ok, x) = w
  +a = L.offers(d, rs, share_of(q, n))
  +b = L.offers(d, gs, share_of(q, n))
  +c = suits(L.inlets(L.supplied(d, rs)), L.inlets(L.supplied(d, gs)))
  +r = {M.right(a, b && c, ok) : M.Yes(b && c)}
  slowby_not(q, n, L.supplied(d, rs), asked(L.supplied(d, gs)), x, h(rs, gs, M.left(a, b && c, ok), M.left(b, c, r), M.right(b, c, r)))

# What a pair of rate lists of the list below gives.
def Good(+q: Rate.Request, +d: B.Design, +n: Nat, p: Fin.Both(+List<Rate.Rate>, +List<Rate.Rate>)) -> Type:
  (+rs, +gs) = p
  M.Yes(allowed(d, q, n, rs, gs)) -> @+l:B.Luck -> holds(L.Filed{}, q, n, L.supplied(d, rs), asked(L.supplied(d, gs)), l)

def good_lucks(+q: Rate.Request, +d: B.Design, +n: Nat, +rs: +List<Rate.Rate>, +gs: +List<Rate.Rate>, +ok: M.Yes(allowed(d, q, n, rs, gs)),
  h: (@+l:B.Luck -> holds(L.Filed{}, q, n, L.supplied(d, rs), asked(L.supplied(d, gs)), l)) | SlowBy(q, n, L.supplied(d, rs), asked(L.supplied(d, gs)))) -> Good(q, d, n, (rs, gs)) | Fails(q, d, n):
  match h:
    case Inl{f}:
      Inl{o => f}
    case Inr{x}:
      Inr{(rs, gs, ok, x)}

def good_if(b: Bool, +q: Rate.Request, +d: B.Design, +n: Nat, +rs: +List<Rate.Rate>, +gs: +List<Rate.Rate>, +e: {allowed(d, q, n, rs, gs) == b : Bool}) -> Good(q, d, n, (rs, gs)) | Fails(q, d, n):
  match b:
    case True{}:
      good_lucks(q, d, n, rs, gs, e, all_lucks(q, n, L.supplied(d, rs), asked(L.supplied(d, gs))))
    case False{}:
      Inl{o => +l => Empty.absurd(holds(L.Filed{}, q, n, L.supplied(d, rs), asked(L.supplied(d, gs)), l),
        A.true_false(Equal.trans(Bool, True{}, allowed(d, q, n, rs, gs), False{}, Equal.sym(Bool, allowed(d, q, n, rs, gs), True{}, o), e)))}

def good_or(+q: Rate.Request, +d: B.Design, +n: Nat, p: Fin.Both(+List<Rate.Rate>, +List<Rate.Rate>)) -> Good(q, d, n, p) | Fails(q, d, n):
  (+rs, +gs) = p
  good_if(allowed(d, q, n, rs, gs), q, d, n, rs, gs, {==})

def good_pick(+q: Rate.Request, +d: B.Design, +n: Nat, +p: Fin.Both(+List<Rate.Rate>, +List<Rate.Rate>), +r: +List<Fin.Both(+List<Rate.Rate>, +List<Rate.Rate>)>, +z: Fin.Both(+List<Rate.Rate>, +List<Rate.Rate>),
  i: Fin.In(Fin.Both(+List<Rate.Rate>, +List<Rate.Rate>), z, p <> r), h: Good(q, d, n, p), f: @+z:Fin.Both(+List<Rate.Rate>, +List<Rate.Rate>) -> Fin.In(Fin.Both(+List<Rate.Rate>, +List<Rate.Rate>), z, r) -> Good(q, d, n, z)) -> Good(q, d, n, z):
  match i:
    case Inl{e}:
      %e : Good(q, d, n, _)
      h
    case Inr{m}:
      f(z, m)

def good_step(+q: Rate.Request, +d: B.Design, +n: Nat, +p: Fin.Both(+List<Rate.Rate>, +List<Rate.Rate>), +r: +List<Fin.Both(+List<Rate.Rate>, +List<Rate.Rate>)>, a: Good(q, d, n, p) | Fails(q, d, n),
  b: (@+z:Fin.Both(+List<Rate.Rate>, +List<Rate.Rate>) -> Fin.In(Fin.Both(+List<Rate.Rate>, +List<Rate.Rate>), z, r) -> Good(q, d, n, z)) | Fails(q, d, n)) ->
    (@+z:Fin.Both(+List<Rate.Rate>, +List<Rate.Rate>) -> Fin.In(Fin.Both(+List<Rate.Rate>, +List<Rate.Rate>), z, p <> r) -> Good(q, d, n, z)) | Fails(q, d, n):
  match a:
    case Inr{x}:
      Inr{x}
    case Inl{h}:
      match b:
        case Inr{x}:
          Inr{x}
        case Inl{f}:
          Inl{+z => i => good_pick(q, d, n, p, r, z, i, h, f)}

def all_good(+q: Rate.Request, +d: B.Design, +n: Nat, ps: +List<Fin.Both(+List<Rate.Rate>, +List<Rate.Rate>)>) ->
    (@+z:Fin.Both(+List<Rate.Rate>, +List<Rate.Rate>) -> Fin.In(Fin.Both(+List<Rate.Rate>, +List<Rate.Rate>), z, ps) -> Good(q, d, n, z)) | Fails(q, d, n):
  match ps:
    case Nil{}:
      Inl{+z => i => Empty.absurd(Good(q, d, n, z), i)}
    case Con{+p, +r}:
      good_step(q, d, n, p, r, good_or(q, d, n, p), all_good(q, d, n, r))

def design_supplies(+d: B.Design, +q: Rate.Request, +n: Nat) -> +List<+List<Rate.Rate>>:
  supplies(L.inlets(d), Nil{}, B.tiles_of(d), share_of(q, n))

def inlets_refit(d: B.Design, +rs: +List<Rate.Rate>) -> {L.inlets(L.supplied(d, rs)) == L.refit(L.inlets(d), rs) : +List<P.Inlet>}:
  match d:
    case B.Design{layout, ins, outs, grid}:
      {==}

def from_stand(+q: Rate.Request, +d: B.Design, +n: Nat, +rs: +List<Rate.Rate>, +gs: +List<Rate.Rate>, +ps: +List<Rate.Rate>, +hs: +List<Rate.Rate>, +l: B.Luck,
  a: StandRs(L.inlets(d), rs, Nil{}, B.tiles_of(d), share_of(q, n), ps), b: StandGs(L.inlets(d), gs, L.refit(L.inlets(d), ps), Nil{}, B.tiles_of(d), share_of(q, n), hs),
  h: Good(q, d, n, (ps, hs))) -> holds(L.Filed{}, q, n, L.supplied(d, rs), asked(L.supplied(d, gs)), l):
  (+oa, +pa) = a
  (+ob, k) = b
  (+low, su) = k
  +ins = L.inlets(d)
  +z = {(%Equal.sym(+List<P.Inlet>, L.inlets(L.supplied(d, ps)), L.refit(ins, ps), inlets_refit(d, ps)) : M.Yes(suits(_, L.inlets(L.supplied(d, hs))));
     %Equal.sym(+List<P.Inlet>, L.inlets(L.supplied(d, hs)), L.refit(ins, hs), inlets_refit(d, hs)) : M.Yes(suits(L.refit(ins, ps), _)); su) :
       M.Yes(suits(L.inlets(L.supplied(d, ps)), L.inlets(L.supplied(d, hs))))}
  +c = suits(L.inlets(L.supplied(d, ps)), L.inlets(L.supplied(d, hs)))
  +u = {asked_low(d, hs, gs, (%Equal.sym(+List<P.Inlet>, L.inlets(L.supplied(d, hs)), L.refit(ins, hs), inlets_refit(d, hs)) : Lower(_, L.inlets(L.supplied(d, gs)));
     %Equal.sym(+List<P.Inlet>, L.inlets(L.supplied(d, gs)), L.refit(ins, gs), inlets_refit(d, gs)) : Lower(L.refit(ins, hs), _); low)) :
       Under(asked(L.supplied(d, hs)), asked(L.supplied(d, gs)))}
  +w = {(%Equal.sym(+List<P.Inlet>, L.inlets(L.supplied(d, ps)), L.refit(ins, ps), inlets_refit(d, ps)) : Paced(_, L.inlets(L.supplied(d, rs)));
     %Equal.sym(+List<P.Inlet>, L.inlets(L.supplied(d, rs)), L.refit(ins, rs), inlets_refit(d, rs)) : Paced(L.refit(ins, ps), _); pa) :
       Paced(L.inlets(L.supplied(d, ps)), L.inlets(L.supplied(d, rs)))}
  holds_paced(q, n, d, ps, rs, asked(L.supplied(d, gs)), l, w,
    holds_more(q, n, L.supplied(d, ps), asked(L.supplied(d, hs)), asked(L.supplied(d, gs)), u, l,
      h(M.joined(L.offers(d, ps, share_of(q, n)), L.offers(d, hs, share_of(q, n)) && c, oa, M.joined(L.offers(d, hs, share_of(q, n)), c, ob, z)), l)))

def suits_paced(xs: +List<P.Inlet>, zs: +List<P.Inlet>, ys: +List<P.Inlet>, p: Paced(xs, zs), +h: M.Yes(suits(zs, ys))) -> M.Yes(suits(xs, ys)):
  match xs zs ys:
    case Nil{} zs ys:
      {==}
    case Con{P.Inlet{+x, +y, +from, +item, +r}, +rest} Nil{} +ys:
      Empty.absurd(M.Yes(suits(P.Inlet{x, y, from, item, r} <> rest, ys)), p)
    case Con{P.Inlet{+x, +y, +from, +item, +r}, +rest} Con{P.Inlet{+x2, +y2, +from2, +item2, +t}, +more} Nil{}:
      {==}
    case Con{P.Inlet{+x, +y, +from, +item, +r}, +rest} Con{P.Inlet{+x2, +y2, +from2, +item2, +t}, +more} Con{P.Inlet{+x3, +y3, +from3, +item3, +g}, +others}:
      (e, k) = p
      (+f, w) = k
      M.joined(Bool.not(B.fast(r)) || Rate.is_le(eleven(), g), suits(rest, others),
        (%Equal.sym(Bool, B.fast(r), B.fast(t), f) : M.Yes(Bool.not(_) || Rate.is_le(eleven(), g)); M.left(Bool.not(B.fast(t)) || Rate.is_le(eleven(), g), suits(more, others), h)),
        suits_paced(rest, more, others, w, M.right(Bool.not(B.fast(t)) || Rate.is_le(eleven(), g), suits(more, others), h)))

def stand_paced(+ins: +List<P.Inlet>, +rs: +List<Rate.Rate>, +tiles: +List<B.Tile>, +q: Rate.Request, +ps: +List<Rate.Rate>, a: StandRs(ins, rs, Nil{}, tiles, q, ps)) -> Paced(L.refit(ins, ps), L.refit(ins, rs)):
  (o, p) = a
  p

def good_at(+q: Rate.Request, +d: B.Design, +n: Nat, +rs: +List<Rate.Rate>, +gs: +List<Rate.Rate>, +oa: M.Yes(L.offers(d, rs, share_of(q, n))), +ob: M.Yes(L.offers(d, gs, share_of(q, n))),
  +su: M.Yes(suits(L.inlets(L.supplied(d, rs)), L.inlets(L.supplied(d, gs)))), +l: B.Luck, f: @+z:Fin.Both(+List<Rate.Rate>, +List<Rate.Rate>) ->
  Fin.In(Fin.Both(+List<Rate.Rate>, +List<Rate.Rate>), z, Fin.pairs(+List<Rate.Rate>, +List<Rate.Rate>, design_supplies(d, q, n), design_supplies(d, q, n))) -> Good(q, d, n, z)) ->
    holds(L.Filed{}, q, n, L.supplied(d, rs), asked(L.supplied(d, gs)), l):
  +ins = L.inlets(d)
  +ts = B.tiles_of(d)
  +qq = share_of(q, n)
  +ps = stand_rates(ins, rs, Nil{}, ts, qq)
  +xs = L.refit(ins, ps)
  +hs = stand_low(ins, gs, xs, Nil{}, ts, qq)
  +s1 = {(%inlets_refit(d, rs) : M.Yes(suits(_, L.inlets(L.supplied(d, gs)))); su) : M.Yes(suits(L.refit(ins, rs), L.inlets(L.supplied(d, gs))))}
  +s2 = {(%inlets_refit(d, gs) : M.Yes(suits(L.refit(ins, rs), _)); s1) : M.Yes(suits(L.refit(ins, rs), L.refit(ins, gs)))}
  +all = design_supplies(d, q, n)
  from_stand(q, d, n, rs, gs, ps, hs, l, stand_rs(ins, rs, Nil{}, ts, qq, oa),
    stand_gs(ins, gs, xs, Nil{}, ts, qq, ob, suits_paced(xs, L.refit(ins, rs), L.refit(ins, gs), stand_paced(ins, rs, ts, qq, ps, stand_rs(ins, rs, Nil{}, ts, qq, oa)), s2)),
    f((ps, hs), Fin.in_pairs(+List<Rate.Rate>, +List<Rate.Rate>, ps, hs, all, all, stand_rs_in(ins, rs, Nil{}, ts, qq), stand_gs_in(ins, gs, xs, Nil{}, ts, qq))))

def good_keeps(+q: Rate.Request, +d: B.Design, +n: Nat, f: @+z:Fin.Both(+List<Rate.Rate>, +List<Rate.Rate>) ->
  Fin.In(Fin.Both(+List<Rate.Rate>, +List<Rate.Rate>), z, Fin.pairs(+List<Rate.Rate>, +List<Rate.Rate>, design_supplies(d, q, n), design_supplies(d, q, n))) -> Good(q, d, n, z)) -> keeps_any(L.Filed{}, q, d, n):
  +rs => +gs => +oa => +ob => +su => +l =>
    good_at(q, d, n, rs, gs, oa, ob, su, l, f)

def keeps_from(+q: Rate.Request, +d: B.Design, +n: Nat, h: (@+z:Fin.Both(+List<Rate.Rate>, +List<Rate.Rate>) ->
  Fin.In(Fin.Both(+List<Rate.Rate>, +List<Rate.Rate>), z, Fin.pairs(+List<Rate.Rate>, +List<Rate.Rate>, design_supplies(d, q, n), design_supplies(d, q, n))) -> Good(q, d, n, z)) | Fails(q, d, n)) ->
    keeps_any(L.Filed{}, q, d, n) | Fails(q, d, n):
  match h:
    case Inl{f}:
      Inl{good_keeps(q, d, n, f)}
    case Inr{x}:
      Inr{x}

# Every print keeps its request whatever the arrivals, or a loop shows that it doesn't.
law any_or_fails:
  for +q: Rate.Request
  for +d: B.Design
  for +n: Nat
  keeps_any(L.Filed{}, q, d, n) | Fails(q, d, n)

def any_or_fails(q, d, n):
  keeps_from(q, d, n, all_good(q, d, n, Fin.pairs(+List<Rate.Rate>, +List<Rate.Rate>, design_supplies(d, q, n), design_supplies(d, q, n))))

def fails_empty(+q: Rate.Request, +d: B.Design, +n: Nat, h: keeps_any(L.Filed{}, q, d, n) | Fails(q, d, n)) -> keeps_any(L.Filed{}, q, d, n) | (keeps_any(L.Filed{}, q, d, n) -> Empty):
  match h:
    case Inl{a}:
      Inl{a}
    case Inr{x}:
      Inr{k => fails_not(q, d, n, x, k)}

law any_decided:
  for +q: Rate.Request
  for +d: B.Design
  for +n: Nat
  keeps_any(L.Filed{}, q, d, n) | (keeps_any(L.Filed{}, q, d, n) -> Empty)

def any_decided(q, d, n):
  fails_empty(q, d, n, any_or_fails(q, d, n))

# ---- A loop shown in pieces ----
# The kernel can't run hundreds of ticks in one go, so a run is cut into
# stretches between states that are written out.

# The arrivals w lead from x to y, and every inlet keeps its guarantee.
def gets(+q: Run, w: +List<Haul>, +x: Track, +y: Track) -> Bool:
  match w:
    case Nil{}:
      same_track(x, y)
    case Con{+h, r}:
      +z = moved(q, h, x)
      on_time(q, h, z) && gets(q, r, z, y)

# Nothing is made in the ticks w from x on.
def quiet(~out: B.Live -> Nat, +q: Run, w: +List<Haul>, +x: Track) -> Bool:
  match w:
    case Nil{}:
      True{}
    case Con{+h, r}:
      Nat.is_eq(makes(~out, q, h, x), 0n) && quiet(~out, q, r, moved(q, h, x))

def gets_valid(+q: Run, w: +List<Haul>, +x: Track, +y: Track, +ok: M.Yes(gets(q, w, x, y))) -> M.Yes(valid(~Run, ~Track, ~Haul, ~moved, ~on_time, q, w, x)):
  match w:
    case Nil{}:
      {==}
    case Con{+h, +r}:
      +z = moved(q, h, x)
      +a = on_time(q, h, z)
      +b = gets(q, r, z, y)
      M.joined(a, valid(~Run, ~Track, ~Haul, ~moved, ~on_time, q, r, z), M.left(a, b, ok), gets_valid(q, r, z, y, M.right(a, b, ok)))

def gets_over(+q: Run, w: +List<Haul>, +x: Track, +y: Track, +ok: M.Yes(gets(q, w, x, y))) -> {over(~Run, ~Track, ~Haul, ~moved, q, w, x) == y : Track}:
  match w:
    case Nil{}:
      track_exact(x, y, ok)
    case Con{+h, +r}:
      +z = moved(q, h, x)
      gets_over(q, r, z, y, M.right(on_time(q, h, z), gets(q, r, z, y), ok))

def quiet_none(~out: B.Live -> Nat, +q: Run, w: +List<Haul>, +x: Track, +ok: M.Yes(quiet(~out, q, w, x))) ->
    {yields(~Run, ~Track, ~Haul, ~moved, ~(k => h => y => makes(~out, k, h, y)), q, w, x) == 0n : Nat}:
  match w:
    case Nil{}:
      {==}
    case Con{+h, +r}:
      +z = moved(q, h, x)
      +g = makes(~out, q, h, x)
      +a = Nat.is_eq(g, 0n)
      +b = quiet(~out, q, r, z)
      +more = yields(~Run, ~Track, ~Haul, ~moved, ~(k => h => y => makes(~out, k, h, y)), q, r, z)
      %Equal.sym(Nat, g, 0n, A.eq_of_is_eq(g, 0n, M.left(a, b, ok))) : {Nat.add(_, more) == 0n : Nat}
      quiet_none(~out, q, r, z, M.right(a, b, ok))

# After the arrivals u, v leads round such a loop.
def LoopAt(~out: B.Live -> Nat, +q: Run, +x: Track, +num: Nat, +d: Nat, +u: +List<Haul>, +v: +List<Haul>) -> Data:
  LoopBy(~Run, ~Track, ~Haul, ~moved, ~on_time, ~(k => h => y => makes(~out, k, h, y)), q, x, num, d, u, v)

def loop_closed(~out: B.Live -> Nat, +q: Run, +x: Track, +num: Nat, +d: Nat, +v: +List<Haul>, +ok: M.Yes(gets(q, v, x, x)), +no: M.Yes(quiet(~out, q, v, x)),
  +some: M.Yes(Nat.is_lt(Nat.mul(d, 0n), Nat.mul(num, size(~Haul, v))))) -> LoopAt(~out, q, x, num, d, Nil{}, v):
  +g = yields(~Run, ~Track, ~Haul, ~moved, ~(k => h => y => makes(~out, k, h, y)), q, v, x)
  (gets_valid(q, v, x, x, ok), (gets_over(q, v, x, x, ok),
    (%Equal.sym(Nat, g, 0n, quiet_none(~out, q, v, x, no)) : M.Yes(Nat.is_lt(Nat.mul(d, _), Nat.mul(num, size(~Haul, v)))); some)))

def loop_more(~out: B.Live -> Nat, +q: Run, +x: Track, +num: Nat, +d: Nat, +h: Haul, +r: +List<Haul>, +v: +List<Haul>, +o: M.Yes(on_time(q, h, moved(q, h, x))),
  w: LoopAt(~out, q, moved(q, h, x), num, d, r, v)) -> LoopAt(~out, q, x, num, d, h <> r, v):
  (a, b) = w
  (M.joined(on_time(q, h, moved(q, h, x)), valid(~Run, ~Track, ~Haul, ~moved, ~on_time, q, join(~Haul, r, v), moved(q, h, x)), o, a), b)

def loop_from(~out: B.Live -> Nat, +q: Run, w: +List<Haul>, +x: Track, +y: Track, +num: Nat, +d: Nat, +u: +List<Haul>, +v: +List<Haul>, +ok: M.Yes(gets(q, w, x, y)), h: LoopAt(~out, q, y, num, d, u, v)) ->
    LoopAt(~out, q, x, num, d, join(~Haul, w, u), v):
  match w:
    case Nil{}:
      %Equal.sym(Track, x, y, track_exact(x, y, ok)) : LoopAt(~out, q, _, num, d, u, v)
      h
    case Con{+l, +r}:
      +z = moved(q, l, x)
      +a = on_time(q, l, z)
      +b = gets(q, r, z, y)
      loop_more(~out, q, x, num, d, l, join(~Haul, r, u), v, M.left(a, b, ok), loop_from(~out, q, r, z, y, num, d, u, v, M.right(a, b, ok), h))

# The same for silicon, without naming the arrivals: comparing two types that
# name them would run them again.
def Starves(+q: Run, +x: Track, +num: Nat, +d: Nat) -> Type:
  TrackLoop(~B.silicon, q, x, num, d)

def starves(+q: Run, +x: Track, +num: Nat, +d: Nat, +v: +List<Haul>, +ok: M.Yes(gets(q, v, x, x)), +no: M.Yes(quiet(~B.silicon, q, v, x)),
  +some: M.Yes(Nat.is_lt(Nat.mul(d, 0n), Nat.mul(num, size(~Haul, v))))) -> Starves(q, x, num, d):
  (Nil{}, v, loop_closed(~B.silicon, q, x, num, d, v, ok, no, some))

def starves_from(+q: Run, +w: +List<Haul>, +x: Track, +y: Track, +num: Nat, +d: Nat, +ok: M.Yes(gets(q, w, x, y)), h: Starves(q, y, num, d)) -> Starves(q, x, num, d):
  (+u, +v, by) = h
  (join(~Haul, w, u), v, loop_from(~B.silicon, q, w, x, y, num, d, u, v, ok, by))
