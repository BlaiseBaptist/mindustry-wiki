import Base
import ../Inventory.bend as I
import ./Arith.bend as A
import ./Cycle.bend as C
import ./Game.bend as Game
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate
import ./Repeat.bend as Rep
import ./Service.bend as Service

# P8: a print counts only if, under Float timing too, every smelter that has
# to run crafts without waiting, for ever. TIMING.md explains the choice.
#
# Float loses one tick in 2,796,201 to rounding, so no print makes 1.5 silicon
# per second per smelter. What is asked is therefore not silicon but labour:
# a smelter works in a tick when its craft progress moves. One silicon is 40
# ticks of labour, so w silicon per second need 40 w smelter-ticks per second.

# ---- Labour ----

def stirred(a: M.Cell, b: M.Cell) -> Nat:
  match a b:
    case M.Smelt{c, s, m, p, t} M.Smelt{d, u, n, q, v}:
      M.ones(Bool.not(U32.is_eq(p, q)))
    case _ _:
      0n

# How many smelters' progress differs between two states of one machine.
def stir(xs: +List<M.Cell>, ys: +List<M.Cell>) -> Nat:
  match xs ys:
    case Con{x, s} Con{y, t}:
      Nat.add(stirred(x, y), stir(s, t))
    case _ _:
      0n

def cells_of(x: P.Live) -> +List<M.Cell>:
  match x:
    case P.Live{m, P.State{cells, order, levels, clock, fault}}:
      cells

def fault_of(x: P.Live) -> Bool:
  match x:
    case P.Live{m, P.State{cells, order, levels, clock, fault}}:
      fault

# After a fault nothing counts as work, as nothing counts as delivered.
def between(x: P.Live, +y: P.Live) -> Nat:
  M.deliver(fault_of(y), stir(cells_of(x), cells_of(y)))

# The smelters that work in the coming tick.
def work(x: P.Live) -> Nat:
  match x:
    case P.Live{+m, +s}:
      between(P.Live{m, s}, P.step(P.Live{m, s}))

def none(x: P.Live) -> Nat:
  0n

# Labour ticks per second for w silicon per second.
def labour(w: Rate.Rate) -> Rate.Rate:
  Rate.scale(40n, w)

def wanted_of(q: Rate.Request) -> Rate.Rate:
  match q:
    case Rate.Request{wanted, coal, sand}:
      wanted

# n copies' smelters work at least q's labour, up to one constant for ever. If
# q asks 1.5/s per smelter, that is every smelter in every tick, with only a
# bounded number of ticks lost in all (busy_waits).
def busy(+j: P.Job, +q: Rate.Request, +n: Nat) -> Type:
  Service.delivers(~P.Live, ~P.step, ~work, Rate.per_tick(labour(wanted_of(q))), P.init(j), n)

def float(+d: P.Design) -> P.Job:
  P.Job{d, M.Float{}}

# Runs under the nominal timing (Ports.runs), and keeps busy under the game's.
def runs8(+q: Rate.Request, +d: P.Design, +n: Nat) -> Type:
  P.runs(q, d, n) & busy(float(d), q, n)

law runs8_runs:
  for +q: Rate.Request
  for +d: P.Design
  for +n: Nat
  for r: runs8(q, d, n)
  P.runs(q, d, n)

def runs8_runs(q, d, n, r):
  P.fst_of(P.runs(q, d, n), busy(float(d), q, n), r)

# ---- Deciding ----

def shift.of(x: P.Live, +y: P.Live) -> Service.Tally<P.Live>:
  Service.Tally{between(x, y), 0n, 0n, y}

def shift(x: P.Live) -> Service.Tally<P.Live>:
  match x:
    case P.Live{+m, +s}:
      shift.of(P.Live{m, s}, P.step(P.Live{m, s}))

def shifts(x: P.Live) ->
    {shift(x) == Service.Tally{work(x), none(x), none(x), P.step(x)} : Service.Tally<P.Live>}:
  match x:
    case P.Live{+m, +s}:
      {==}

def idle() -> Rate.Rate:
  Rate.Rate{0n, 0n}

def serving(+j: P.Job, +q: Rate.Request, +n: Nat) -> Type:
  Service.serves(~P.Live, ~P.step, ~work, ~none, ~none, Rate.Request{labour(wanted_of(q)), idle(), idle()},
    P.init(j), n)

def none_all(xs: +List<P.Live>) -> {Service.total(~P.Live, ~none, xs) == 0n : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{x, t}:
      none_all(t)

def nothing(t: Nat, +xs: +List<P.Live>) ->
    {Service.fleet_made(~P.Live, ~P.step, ~none, t, xs) == 0n : Nat}:
  match t:
    case 0n:
      {==}
    case 1n+p:
      %Equal.sym(Nat, Service.total(~P.Live, ~none, xs), 0n, none_all(xs)) :
        {Nat.add(_, Service.fleet_made(~P.Live, ~P.step, ~none, p, Service.advance(~P.Live, ~P.step, xs))) == 0n : Nat}
      nothing(p, Service.advance(~P.Live, ~P.step, xs))

def draws_nothing(+r: Rate.Rate, +x: P.Live, +n: Nat) -> Service.draws(~P.Live, ~P.step, ~none, r, x, n):
  (0n, +t => (%Equal.sym(Nat, Service.fleet_made(~P.Live, ~P.step, ~none, t, Service.copies(P.Live, n, x)), 0n,
      nothing(t, Service.copies(P.Live, n, x))) :
      I.covers(Nat.mul(Rate.den(r), _), Nat.add(Nat.mul(Rate.num(r), t), 0n))
    (%Equal.sym(Nat, Nat.mul(Rate.den(r), 0n), 0n, A.mul_zero(Rate.den(r))) :
      I.covers(_, Nat.add(Nat.mul(Rate.num(r), t), 0n))
    Unit{})))

def busy_from(+j: P.Job, +q: Rate.Request, +n: Nat, s: serving(j, q, n) | (serving(j, q, n) -> Empty)) ->
    busy(j, q, n) | (busy(j, q, n) -> Empty):
  match s:
    case Inl{yes}:
      (labours, rest) = yes
      Inl{labours}
    case Inr{no}:
      Inr{b => no((b, (draws_nothing(Rate.per_tick(idle()), P.init(j), n),
        draws_nothing(Rate.per_tick(idle()), P.init(j), n))))}

def busy_decide(+j: P.Job, +q: Rate.Request, +n: Nat) -> busy(j, q, n) | (busy(j, q, n) -> Empty):
  busy_from(j, q, n, Service.decide_from(~P.Live, ~P.step, ~work, ~none, ~none, ~shift, ~shifts,
    Rate.Request{labour(wanted_of(q)), idle(), idle()}, P.init(j), n, P.repeat(j)))

def both(-X: Type, -Y: Type, x: X | (X -> Empty), y: Y | (Y -> Empty)) -> (X & Y) | ((X & Y) -> Empty):
  match x y:
    case Inl{a} Inl{b}:
      Inl{(a, b)}
    case Inr{no} b:
      Inr{p => no(P.fst_of(X, Y, p))}
    case Inl{a} Inr{no}:
      Inr{p => no(P.snd_of(X, Y, p))}

# Always answers: both machines end in a loop (Ports.repeat), whatever the design.
law runs8_decide:
  for +q: Rate.Request
  for +d: P.Design
  for +n: Nat
  runs8(q, d, n) | (runs8(q, d, n) -> Empty)

def runs8_decide(q, d, n):
  both(P.runs(q, d, n), busy(float(d), q, n), P.decide(q, d, n), busy_decide(float(d), q, n))
