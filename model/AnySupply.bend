import Base
import ../Inventory.bend as I
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Calm.bend as Calm
import ./Cycle.bend as C
import ./Every.bend as E
import ./Game.bend as Game
import ./Law.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate
import ./Repeat.bend as Rep
import ./Service.bend as Service
import ./Timing.bend as T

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
