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
# a smelter works in a tick when its craft progress takes one full step. One
# silicon is 40 such ticks, so w silicon per second need 40 w smelter-ticks per
# second.
#
# The first half knows no block at all. It sees a machine as a state type S, a
# step, and a `dial` that reads off each state whether the print has failed and
# the craft progress of its smelters, always in the same order. A tick model
# with more blocks only has to supply these three.

# ---- Labour, for any machine ----

# clocks: the craft progress of every smelter, in units of 2^-29.
type Dial is Data:
  Dial{fault: Bool, clocks: +List<U32>}

# A clock one full-speed tick later: gain more, or past `full` what is left over.
def wound(+p: U32, +full: U32) -> U32:
  M.within(M.pick(U32.is_lt(p, full), p, (p - full : U32)))

def pace(t: M.Timing, p: U32) -> U32:
  match t:
    case M.Float{}:
      wound(M.rounded((p + 13421773 : U32)), M.one())
    case M.Nominal{}:
      wound(M.rounded((p + 1 : U32)), 40)

# How many clocks made a full step. Waiting, slowed and missing smelters count 0.
def paced(+t: M.Timing, xs: +List<U32>, ys: +List<U32>) -> Nat:
  match xs ys:
    case Con{x, r} Con{y, s}:
      Nat.add(M.ones(U32.is_eq(y, pace(t, x))), paced(t, r, s))
    case _ _:
      0n

# After a fault nothing counts as work, as nothing counts as delivered.
def between(+t: M.Timing, a: Dial, b: Dial) -> Nat:
  match a b:
    case Dial{f, xs} Dial{g, ys}:
      M.deliver(g, paced(t, xs, ys))

# The smelters that work at full speed in the coming tick.
def work_on(~S: Data, ~step: S -> S, ~dial: S -> Dial, x: S) -> Nat:
  +y = x
  between(M.Float{}, dial(y), dial(step(y)))

# Labour ticks per second for w silicon per second.
def labour(w: Rate.Rate) -> Rate.Rate:
  Rate.scale(40n, w)

def wanted_of(q: Rate.Request) -> Rate.Rate:
  match q:
    case Rate.Request{wanted, coal, sand}:
      wanted

# P8. n copies' smelters work at least q's labour, up to one constant for ever.
# If q asks 1.5/s per smelter, that is every smelter in every tick, with only a
# bounded number of ticks lost in all (busy_tireless).
def busy_on(~S: Data, ~step: S -> S, ~dial: S -> Dial, +s: S, +q: Rate.Request, +n: Nat) -> Type:
  Service.delivers(~S, ~step, ~(x => work_on(~S, ~step, ~dial, x)), Rate.per_tick(labour(wanted_of(q))), s, n)

# One machine's smelters work k smelter-ticks a tick, all but a bounded number.
def tireless(~S: Data, ~step: S -> S, ~dial: S -> Dial, +s: S, +k: Nat) -> Type:
  C.sustained(~S, ~step, ~(x => work_on(~S, ~step, ~dial, x)), k, 1n, s)

# ---- Deciding, for any machine that repeats ----

def nought(~S: Data, x: S) -> Nat:
  0n

def shift_on(~S: Data, ~step: S -> S, ~dial: S -> Dial, x: S) -> Service.Tally<S>:
  +y = x
  +z = step(y)
  Service.Tally{between(M.Float{}, dial(y), dial(z)), 0n, 0n, z}

def shifts_on(~S: Data, ~step: S -> S, ~dial: S -> Dial, +x: S) ->
    {shift_on(~S, ~step, ~dial, x) ==
     Service.Tally{work_on(~S, ~step, ~dial, x), nought(~S, x), nought(~S, x), step(x)} : Service.Tally<S>}:
  {==}

def idle() -> Rate.Rate:
  Rate.Rate{0n, 0n}

def serving(~S: Data, ~step: S -> S, ~dial: S -> Dial, +s: S, +q: Rate.Request, +n: Nat) -> Type:
  Service.serves(~S, ~step, ~(x => work_on(~S, ~step, ~dial, x)), ~(x => nought(~S, x)), ~(x => nought(~S, x)),
    Rate.Request{labour(wanted_of(q)), idle(), idle()}, s, n)

def none_all(~S: Data, xs: +List<S>) -> {Service.total(~S, ~(x => nought(~S, x)), xs) == 0n : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{x, t}:
      none_all(~S, t)

def nothing(~S: Data, ~step: S -> S, t: Nat, +xs: +List<S>) ->
    {Service.fleet_made(~S, ~step, ~(x => nought(~S, x)), t, xs) == 0n : Nat}:
  match t:
    case 0n:
      {==}
    case 1n+p:
      %Equal.sym(Nat, Service.total(~S, ~(x => nought(~S, x)), xs), 0n, none_all(~S, xs)) :
        {Nat.add(_, Service.fleet_made(~S, ~step, ~(x => nought(~S, x)), p, Service.advance(~S, ~step, xs))) == 0n : Nat}
      nothing(~S, ~step, p, Service.advance(~S, ~step, xs))

def draws_nothing(~S: Data, ~step: S -> S, +r: Rate.Rate, +x: S, +n: Nat) ->
    Service.draws(~S, ~step, ~(x => nought(~S, x)), r, x, n):
  (0n, +t => (%Equal.sym(Nat, Service.fleet_made(~S, ~step, ~(x => nought(~S, x)), t, Service.copies(S, n, x)), 0n,
      nothing(~S, ~step, t, Service.copies(S, n, x))) :
      I.covers(Nat.mul(Rate.den(r), _), Nat.add(Nat.mul(Rate.num(r), t), 0n))
    (%Equal.sym(Nat, Nat.mul(Rate.den(r), 0n), 0n, A.mul_zero(Rate.den(r))) :
      I.covers(_, Nat.add(Nat.mul(Rate.num(r), t), 0n))
    Unit{})))

def busy_from(~S: Data, ~step: S -> S, ~dial: S -> Dial, +s: S, +q: Rate.Request, +n: Nat,
  v: serving(~S, ~step, ~dial, s, q, n) | (serving(~S, ~step, ~dial, s, q, n) -> Empty)) ->
    busy_on(~S, ~step, ~dial, s, q, n) | (busy_on(~S, ~step, ~dial, s, q, n) -> Empty):
  match v:
    case Inl{yes}:
      (labours, rest) = yes
      Inl{labours}
    case Inr{no}:
      Inr{b => no((b, (draws_nothing(~S, ~step, Rate.per_tick(idle()), s, n),
        draws_nothing(~S, ~step, Rate.per_tick(idle()), s, n))))}

# Always answers, for any machine that comes with a repeated state (loop), as
# every machine with finitely many states does (Repeat.first_repeat).
law busy_on_decide:
  for ~S: Data
  for ~step: S -> S
  for ~dial: S -> Dial
  for +s: S
  for +q: Rate.Request
  for +n: Nat
  for loop: Rep.cycle(~S, ~step, s)
  busy_on(~S, ~step, ~dial, s, q, n) | (busy_on(~S, ~step, ~dial, s, q, n) -> Empty)

def busy_on_decide(S, step, dial, s, q, n, loop):
  busy_from(~S, ~step, ~dial, s, q, n, Service.decide_from(~S, ~step, ~(x => work_on(~S, ~step, ~dial, x)),
    ~(x => nought(~S, x)), ~(x => nought(~S, x)), ~(x => shift_on(~S, ~step, ~dial, x)),
    ~(+x => shifts_on(~S, ~step, ~dial, x)), Rate.Request{labour(wanted_of(q)), idle(), idle()}, s, n, loop))

# ---- Linear arithmetic ----
#
# lin proves an inequality between sums from others, by comparing coefficients:
# the goal follows if goal + the hypotheses' right sides is at most the hypotheses'
# left sides + the goal's right side, term by term. Exprs name the atoms by index.

def Le(a: Nat, b: Nat) -> Data:
  {Nat.is_le(a, b) == True{} : Bool}

type Expr is Data:
  K{value: Nat}
  V{index: Nat}
  Plus{left: Expr, right: Expr}
  Times{by: Nat, term: Expr}

type Claim is Data:
  Claim{less: Expr, more: Expr}

def atom(xs: +List<Nat>, i: Nat) -> Nat:
  match xs i:
    case Nil{} j:
      0n
    case Con{x, t} 0n:
      x
    case Con{x, t} 1n+j:
      atom(t, j)

def value(e: Expr, +xs: +List<Nat>) -> Nat:
  match e:
    case K{n}:
      n
    case V{i}:
      atom(xs, i)
    case Plus{a, b}:
      Nat.add(value(a, xs), value(b, xs))
    case Times{k, a}:
      Nat.mul(k, value(a, xs))

def dot(cs: +List<Nat>, xs: +List<Nat>) -> Nat:
  match cs xs:
    case Con{c, s} Con{+x, t}:
      Nat.add(Nat.mul(c, x), dot(s, t))
    case _ _:
      0n

def join(cs: +List<Nat>, ds: +List<Nat>) -> +List<Nat>:
  match cs ds:
    case Nil{} e:
      e
    case Con{c, s} Nil{}:
      Con{c, s}
    case Con{c, s} Con{d, t}:
      Nat.add(c, d) <> join(s, t)

def grow(+k: Nat, cs: +List<Nat>) -> +List<Nat>:
  match cs:
    case Nil{}:
      Nil{}
    case Con{c, s}:
      Nat.mul(k, c) <> grow(k, s)

def unit(i: Nat) -> +List<Nat>:
  match i:
    case 0n:
      [1n]
    case 1n+p:
      0n <> unit(p)

# The constant first, then one coefficient per atom.
def coefs(e: Expr) -> +List<Nat>:
  match e:
    case K{n}:
      [n]
    case V{i}:
      0n <> unit(i)
    case Plus{a, b}:
      join(coefs(a), coefs(b))
    case Times{+k, a}:
      grow(k, coefs(a))

def under(cs: +List<Nat>, ds: +List<Nat>) -> Bool:
  match cs ds:
    case Nil{} e:
      True{}
    case Con{c, s} Nil{}:
      Nat.is_le(c, 0n) && under(s, Nil{})
    case Con{c, s} Con{d, t}:
      Nat.is_le(c, d) && under(s, t)

def swap4(+a: Nat, +b: Nat, +c: Nat, +d: Nat) ->
    {Nat.add(Nat.add(a, b), Nat.add(c, d)) == Nat.add(Nat.add(a, c), Nat.add(b, d)) : Nat}:
  %Equal.sym(Nat, Nat.add(Nat.add(a, b), Nat.add(c, d)), Nat.add(a, Nat.add(b, Nat.add(c, d))),
    A.add_assoc(a, b, Nat.add(c, d))) : {_ == Nat.add(Nat.add(a, c), Nat.add(b, d)) : Nat}
  %Equal.sym(Nat, Nat.add(Nat.add(a, c), Nat.add(b, d)), Nat.add(a, Nat.add(c, Nat.add(b, d))),
    A.add_assoc(a, c, Nat.add(b, d))) : {Nat.add(a, Nat.add(b, Nat.add(c, d))) == _ : Nat}
  Equal.cong(Nat, Nat, x => Nat.add(a, x), Nat.add(b, Nat.add(c, d)), Nat.add(c, Nat.add(b, d)),
    A.add_left_comm(b, c, d))

def dot_nil(cs: +List<Nat>) -> {dot(cs, Nil{}) == 0n : Nat}:
  match cs:
    case Nil{}:
      {==}
    case Con{c, s}:
      {==}

def dot_join(cs: +List<Nat>, ds: +List<Nat>, xs: +List<Nat>) ->
    {dot(join(cs, ds), xs) == Nat.add(dot(cs, xs), dot(ds, xs)) : Nat}:
  match cs ds xs:
    case Nil{} e ys:
      {==}
    case Con{+c, +s} Nil{} +ys:
      Equal.sym(Nat, Nat.add(dot(Con{c, s}, ys), 0n), dot(Con{c, s}, ys), A.add_zero(dot(Con{c, s}, ys)))
    case Con{+c, +s} Con{+d, +t} Nil{}:
      {==}
    case Con{+c, +s} Con{+d, +t} Con{+x, +ys}:
      %Equal.sym(Nat, Nat.mul(Nat.add(c, d), x), Nat.add(Nat.mul(c, x), Nat.mul(d, x)), A.add_mul(c, d, x)) :
        {Nat.add(_, dot(join(s, t), ys)) ==
          Nat.add(Nat.add(Nat.mul(c, x), dot(s, ys)), Nat.add(Nat.mul(d, x), dot(t, ys))) : Nat}
      %Equal.sym(Nat, dot(join(s, t), ys), Nat.add(dot(s, ys), dot(t, ys)), dot_join(s, t, ys)) :
        {Nat.add(Nat.add(Nat.mul(c, x), Nat.mul(d, x)), _) ==
          Nat.add(Nat.add(Nat.mul(c, x), dot(s, ys)), Nat.add(Nat.mul(d, x), dot(t, ys))) : Nat}
      swap4(Nat.mul(c, x), Nat.mul(d, x), dot(s, ys), dot(t, ys))

def dot_grow(cs: +List<Nat>, +k: Nat, xs: +List<Nat>) -> {dot(grow(k, cs), xs) == Nat.mul(k, dot(cs, xs)) : Nat}:
  match cs xs:
    case Nil{} ys:
      Equal.sym(Nat, Nat.mul(k, 0n), 0n, A.mul_zero(k))
    case Con{+c, +s} Nil{}:
      Equal.sym(Nat, Nat.mul(k, 0n), 0n, A.mul_zero(k))
    case Con{+c, +s} Con{+x, +ys}:
      %Equal.sym(Nat, Nat.mul(Nat.mul(k, c), x), Nat.mul(k, Nat.mul(c, x)), A.mul_assoc(k, c, x)) :
        {Nat.add(_, dot(grow(k, s), ys)) == Nat.mul(k, Nat.add(Nat.mul(c, x), dot(s, ys))) : Nat}
      %Equal.sym(Nat, dot(grow(k, s), ys), Nat.mul(k, dot(s, ys)), dot_grow(s, k, ys)) :
        {Nat.add(Nat.mul(k, Nat.mul(c, x)), _) == Nat.mul(k, Nat.add(Nat.mul(c, x), dot(s, ys))) : Nat}
      Equal.sym(Nat, Nat.mul(k, Nat.add(Nat.mul(c, x), dot(s, ys))),
        Nat.add(Nat.mul(k, Nat.mul(c, x)), Nat.mul(k, dot(s, ys))), A.mul_add(k, Nat.mul(c, x), dot(s, ys)))

def dot_unit(i: Nat, xs: +List<Nat>) -> {dot(unit(i), xs) == atom(xs, i) : Nat}:
  match i xs:
    case 0n Nil{}:
      {==}
    case 0n Con{+x, t}:
      %Equal.sym(Nat, Nat.add(Nat.mul(1n, x), 0n), Nat.mul(1n, x), A.add_zero(Nat.mul(1n, x))) : {_ == x : Nat}
      A.one_mul(x)
    case 1n+p Nil{}:
      {==}
    case 1n+p Con{x, t}:
      dot_unit(p, t)

def dot_const(+n: Nat) -> {Nat.add(Nat.mul(n, 1n), 0n) == n : Nat}:
  %Equal.sym(Nat, Nat.add(Nat.mul(n, 1n), 0n), Nat.mul(n, 1n), A.add_zero(Nat.mul(n, 1n))) : {_ == n : Nat}
  A.mul_one(n)

def value_dot(e: Expr, +xs: +List<Nat>) -> {dot(coefs(e), 1n <> xs) == value(e, xs) : Nat}:
  match e:
    case K{+n}:
      dot_const(n)
    case V{i}:
      dot_unit(i, xs)
    case Plus{+a, +b}:
      %Equal.sym(Nat, dot(join(coefs(a), coefs(b)), 1n <> xs), Nat.add(dot(coefs(a), 1n <> xs), dot(coefs(b), 1n <> xs)),
        dot_join(coefs(a), coefs(b), 1n <> xs)) : {_ == Nat.add(value(a, xs), value(b, xs)) : Nat}
      %value_dot(a, xs) : {Nat.add(dot(coefs(a), 1n <> xs), dot(coefs(b), 1n <> xs)) == Nat.add(_, value(b, xs)) : Nat}
      %value_dot(b, xs) : {Nat.add(dot(coefs(a), 1n <> xs), dot(coefs(b), 1n <> xs)) ==
        Nat.add(dot(coefs(a), 1n <> xs), _) : Nat}
      {==}
    case Times{+k, +a}:
      %value_dot(a, xs) : {dot(grow(k, coefs(a)), 1n <> xs) == Nat.mul(k, _) : Nat}
      dot_grow(coefs(a), k, 1n <> xs)

def dot_under(cs: +List<Nat>, ds: +List<Nat>, xs: +List<Nat>, +ok: M.Yes(under(cs, ds))) -> Le(dot(cs, xs), dot(ds, xs)):
  match cs ds xs:
    case Nil{} e +ys:
      A.zero_le(dot(e, ys))
    case Con{c, s} Nil{} Nil{}:
      {==}
    case Con{+c, +s} Nil{} Con{+x, +ys}:
      %Equal.sym(Nat, c, 0n, A.le_zero(c, M.left(Nat.is_le(c, 0n), under(s, Nil{}), ok))) :
        Le(Nat.add(Nat.mul(_, x), dot(s, ys)), 0n)
      dot_under(s, Nil{}, ys, M.right(Nat.is_le(c, 0n), under(s, Nil{}), ok))
    case Con{c, s} Con{d, t} Nil{}:
      {==}
    case Con{+c, +s} Con{+d, +t} Con{+x, +ys}:
      A.add_le_add(Nat.mul(c, x), Nat.mul(d, x), dot(s, ys), dot(t, ys),
        A.mul_le_mul_r(c, d, x, M.left(Nat.is_le(c, d), under(s, t), ok)),
        dot_under(s, t, ys, M.right(Nat.is_le(c, d), under(s, t), ok)))

def Holds(h: Claim, +xs: +List<Nat>) -> Data:
  match h:
    case Claim{a, b}:
      Le(value(a, xs), value(b, xs))

def Facts(hs: +List<Claim>, +xs: +List<Nat>) -> Data:
  match hs:
    case Nil{}:
      Unit
    case Con{h, t}:
      M.Both(Holds(h, xs), Facts(t, xs))

def lefts(hs: +List<Claim>) -> Expr:
  match hs:
    case Nil{}:
      K{0n}
    case Con{Claim{a, b}, t}:
      Plus{a, lefts(t)}

def rights(hs: +List<Claim>) -> Expr:
  match hs:
    case Nil{}:
      K{0n}
    case Con{Claim{a, b}, t}:
      Plus{b, rights(t)}

def summed(hs: +List<Claim>, +xs: +List<Nat>, fs: Facts(hs, xs)) -> Le(value(lefts(hs), xs), value(rights(hs), xs)):
  match hs:
    case Nil{}:
      {==}
    case Con{Claim{+a, +b}, +t}:
      (f, rest) = fs
      A.add_le_add(value(a, xs), value(b, xs), value(lefts(t), xs), value(rights(t), xs), f, summed(t, xs, rest))

def le_cancel(+c: Nat, -a: Nat, -b: Nat, h: Le(Nat.add(c, a), Nat.add(c, b))) -> Le(a, b):
  Rate.le_add_cancel(c, a, b, h)

def follows(g: Claim, +hs: +List<Claim>) -> Bool:
  match g:
    case Claim{a, b}:
      under(join(coefs(rights(hs)), coefs(a)), join(coefs(lefts(hs)), coefs(b)))

def exact(+a: Expr, +b: Expr, +xs: +List<Nat>, +ok: M.Yes(under(coefs(a), coefs(b)))) -> Le(value(a, xs), value(b, xs)):
  %value_dot(a, xs) : Le(_, value(b, xs))
  %value_dot(b, xs) : Le(dot(coefs(a), 1n <> xs), _)
  dot_under(coefs(a), coefs(b), 1n <> xs, ok)

law lin:
  for g: Claim
  for +hs: +List<Claim>
  for +xs: +List<Nat>
  for fs: Facts(hs, xs)
  for +ok: M.Yes(follows(g, hs))
  Holds(g, xs)

def lin(g, hs, xs, fs, ok):
  match g:
    case Claim{+a, +b}:
      +l = lefts(hs)
      +r = rights(hs)
      le_cancel(value(r, xs), value(a, xs), value(b, xs),
        A.le_trans(Nat.add(value(r, xs), value(a, xs)), Nat.add(value(l, xs), value(b, xs)), Nat.add(value(r, xs), value(b, xs)),
          exact(Plus{r, a}, Plus{l, b}, xs, ok),
          A.add_le_add_r(value(l, xs), value(r, xs), value(b, xs), summed(hs, xs, fs))))

# ---- Labour and lost ticks, for any machine ----

def as_le(+a: Nat, +b: Nat, h: I.covers(a, b)) -> Le(a, b):
  A.le_of_covers(a, b, h)

def as_covers(+a: Nat, +b: Nat, h: Le(a, b)) -> I.covers(a, b):
  A.covers_of_le(a, b, h)

# n machines each keep k t <= m + c, so together n k t <= n m + n c.
def many(+n: Nat, +k: Nat, +t: Nat, +m: Nat, +c: Nat, +h: Le(Nat.mul(k, t), Nat.add(Nat.mul(1n, m), c))) ->
    Le(Nat.mul(Nat.mul(n, k), t), Nat.add(Nat.mul(1n, Nat.mul(n, m)), Nat.mul(n, c))):
  %Equal.sym(Nat, Nat.mul(Nat.mul(n, k), t), Nat.mul(n, Nat.mul(k, t)), A.mul_assoc(n, k, t)) :
    Le(_, Nat.add(Nat.mul(1n, Nat.mul(n, m)), Nat.mul(n, c)))
  +g = lin(Claim{V{0n}, Plus{V{1n}, V{2n}}}, [Claim{V{0n}, Plus{Times{1n, V{1n}}, V{2n}}}],
    [Nat.mul(k, t), m, c], (h, Unit{}), {==})
  +w = {A.mul_le_mul_l(n, Nat.mul(k, t), Nat.add(m, c), g) : Le(Nat.mul(n, Nat.mul(k, t)), Nat.mul(n, Nat.add(m, c)))}
  +v = {(%A.mul_add(n, m, c) : Le(Nat.mul(n, Nat.mul(k, t)), _)
      w) : Le(Nat.mul(n, Nat.mul(k, t)), Nat.add(Nat.mul(n, m), Nat.mul(n, c)))}
  lin(Claim{V{0n}, Plus{Times{1n, V{1n}}, V{2n}}}, [Claim{V{0n}, Plus{V{1n}, V{2n}}}],
    [Nat.mul(n, Nat.mul(k, t)), Nat.mul(n, m), Nat.mul(n, c)], (v, Unit{}), {==})

# q asks no more than n copies of k smelters can work: 40 w <= 60 n k.
def within_reach(q: Rate.Request, k: Nat, n: Nat) -> Bool:
  Rate.is_le(Rate.per_tick(labour(wanted_of(q))), Rate.Rate{Nat.mul(n, k), 0n})

# If only a bounded number of smelter-ticks is lost, every request within the
# smelters' reach is kept busy.
law tireless_busy:
  for ~S: Data
  for ~step: S -> S
  for ~dial: S -> Dial
  for +s: S
  for +q: Rate.Request
  for +k: Nat
  for +n: Nat
  for +ok: M.Yes(within_reach(q, k, n))
  for claim: tireless(~S, ~step, ~dial, s, k)
  busy_on(~S, ~step, ~dial, s, q, n)

def tireless_busy(S, step, dial, s, q, k, n, ok, claim):
  (+c, all) = claim
  Service.delivers_less(~S, ~step, ~(x => work_on(~S, ~step, ~dial, x)), Rate.Rate{Nat.mul(n, k), 0n},
    Rate.per_tick(labour(wanted_of(q))), s, n, ok,
    (Nat.mul(n, c), +t =>
      (%Equal.sym(Nat, Service.fleet_made(~S, ~step, ~(x => work_on(~S, ~step, ~dial, x)), t, Service.copies(S, n, s)),
         Nat.mul(n, C.made(~S, ~step, ~(x => work_on(~S, ~step, ~dial, x)), t, s)),
         Service.copies_made(~S, ~step, ~(x => work_on(~S, ~step, ~dial, x)), t, n, s)) :
         I.covers(Nat.mul(Nat.mul(n, k), t), Nat.add(Nat.mul(1n, _), Nat.mul(n, c)))
       as_covers(Nat.mul(Nat.mul(n, k), t),
         Nat.add(Nat.mul(1n, Nat.mul(n, C.made(~S, ~step, ~(x => work_on(~S, ~step, ~dial, x)), t, s))), Nat.mul(n, c)),
         many(n, k, t, C.made(~S, ~step, ~(x => work_on(~S, ~step, ~dial, x)), t, s), c,
           as_le(Nat.mul(k, t), Nat.add(Nat.mul(1n, C.made(~S, ~step, ~(x => work_on(~S, ~step, ~dial, x)), t, s)), c),
             all(t)))))))

# Back from n copies to one: (n k) t <= (1 n) m + c gives k t <= m + c.
def single(+p: Nat, +k: Nat, +t: Nat, +m: Nat, +c: Nat,
  +h: Le(Nat.mul(Nat.mul(1n+p, k), t), Nat.add(Nat.mul(Nat.mul(1n, 1n+p), m), c))) ->
    Le(Nat.mul(k, t), Nat.add(Nat.mul(1n, m), c)):
  +e = {A.mul_assoc(1n+p, k, t) : {Nat.mul(Nat.mul(1n+p, k), t) == Nat.mul(1n+p, Nat.mul(k, t)) : Nat}}
  +g = {(%e : Le(_, Nat.add(Nat.mul(Nat.mul(1n, 1n+p), m), c))
      h) : Le(Nat.mul(1n+p, Nat.mul(k, t)), Nat.add(Nat.mul(Nat.mul(1n, 1n+p), m), c))}
  +f = {(%A.add_zero(1n+p) : Le(Nat.mul(1n+p, Nat.mul(k, t)), Nat.add(Nat.mul(_, m), c))
      g) : Le(Nat.mul(1n+p, Nat.mul(k, t)), Nat.add(Nat.mul(1n+p, m), c))}
  +r = Service.shrink(p, Nat.mul(k, t), m, c, f)
  lin(Claim{V{0n}, Plus{Times{1n, V{1n}}, V{2n}}}, [Claim{V{0n}, Plus{V{1n}, V{2n}}}],
    [Nat.mul(k, t), m, c], (r, Unit{}), {==})

def tireless_from(~S: Data, ~step: S -> S, ~dial: S -> Dial, +s: S, +k: Nat, +p: Nat,
  each: C.sustained(~S, ~step, ~(x => work_on(~S, ~step, ~dial, x)), Nat.mul(1n+p, k), Nat.mul(1n, 1n+p), s)) ->
    tireless(~S, ~step, ~dial, s, k):
  (+c, all) = each
  (c, +t => as_covers(Nat.mul(k, t), Nat.add(Nat.mul(1n, C.made(~S, ~step, ~(x => work_on(~S, ~step, ~dial, x)), t, s)), c),
    single(p, k, t, C.made(~S, ~step, ~(x => work_on(~S, ~step, ~dial, x)), t, s), c,
      as_le(Nat.mul(Nat.mul(1n+p, k), t),
        Nat.add(Nat.mul(Nat.mul(1n, 1n+p), C.made(~S, ~step, ~(x => work_on(~S, ~step, ~dial, x)), t, s)), c), all(t)))))

# And back: a request for all that k smelters can do is kept busy only if a
# bounded number of smelter-ticks is lost. So at 1.5/s per smelter `busy_on`
# says exactly that every smelter works without waiting, for ever.
law busy_tireless:
  for ~S: Data
  for ~step: S -> S
  for ~dial: S -> Dial
  for +s: S
  for +q: Rate.Request
  for +k: Nat
  for +p: Nat
  for +ok: Rate.Le(Rate.Rate{Nat.mul(1n+p, k), 0n}, Rate.per_tick(labour(wanted_of(q))))
  for claim: busy_on(~S, ~step, ~dial, s, q, 1n+p)
  tireless(~S, ~step, ~dial, s, k)

def busy_tireless(S, step, dial, s, q, k, p, ok, claim):
  tireless_from(~S, ~step, ~dial, s, k, p,
    Service.one_delivers(~S, ~step, ~(x => work_on(~S, ~step, ~dial, x)), Rate.Rate{Nat.mul(1n+p, k), 0n}, s,
      1n+p, Service.delivers_less(~S, ~step, ~(x => work_on(~S, ~step, ~dial, x)), Rate.per_tick(labour(wanted_of(q))),
        Rate.Rate{Nat.mul(1n+p, k), 0n}, s, 1n+p, ok, claim)))

# ---- A certificate, for any machine ----
#
# The Float state repeats only after 13,981,005 ticks or more, but a proof need
# not follow it. Give each state a level (`potential`) such that a tick in which
# w smelters work raises it by at least k - w: a lost tick is paid for by the
# level. If the level never passes `top`, at most `top` smelter-ticks are lost.
# Inv says which states count: the start, and then every state a tick leads to.
# E holds what stays fixed, such as the design.

def ledger(+k: Nat, +p: Nat, +a: Nat, +b: Nat, +w: Nat, +r: Nat, +top: Nat,
  +gain: Le(Nat.add(k, a), Nat.add(w, b)), +more: Le(Nat.add(Nat.mul(k, p), b), Nat.add(r, top))) ->
    Le(Nat.add(Nat.mul(k, 1n+p), a), Nat.add(Nat.add(w, r), top)):
  %Equal.sym(Nat, Nat.mul(k, 1n+p), Nat.add(k, Nat.mul(k, p)), C.nat_mul_succ(k, p)) :
    Le(Nat.add(_, a), Nat.add(Nat.add(w, r), top))
  lin(Claim{Plus{Plus{V{0n}, V{1n}}, V{2n}}, Plus{Plus{V{4n}, V{5n}}, V{6n}}},
    [Claim{Plus{V{0n}, V{2n}}, Plus{V{4n}, V{3n}}}, Claim{Plus{V{1n}, V{3n}}, Plus{V{5n}, V{6n}}}],
    [k, Nat.mul(k, p), a, b, w, r, top], (gain, (more, Unit{})), {==})

def climb(~S: Data, ~step: S -> S, ~dial: S -> Dial, ~E: Data, ~Inv: E -> S -> Data, ~potential: E -> S -> Nat,
  ~size: E -> Nat, ~top: E -> Nat,
  ~keep: @+e:E -> @+x:S -> @+i:Inv(e, x) -> Inv(e, step(x)),
  ~gain: @+e:E -> @+x:S -> @+i:Inv(e, x) ->
    Le(Nat.add(size(e), potential(e, x)), Nat.add(work_on(~S, ~step, ~dial, x), potential(e, step(x)))),
  ~cap: @+e:E -> @+x:S -> @+i:Inv(e, x) -> Le(potential(e, x), top(e)),
  t: Nat, +e: E, +x: S, +i: Inv(e, x)) ->
    Le(Nat.add(Nat.mul(size(e), t), potential(e, x)), Nat.add(C.made(~S, ~step, ~(x => work_on(~S, ~step, ~dial, x)), t, x), top(e))):
  match t:
    case 0n:
      %Equal.sym(Nat, Nat.mul(size(e), 0n), 0n, A.mul_zero(size(e))) : Le(Nat.add(_, potential(e, x)), top(e))
      cap(e, x, i)
    case 1n++p:
      ledger(size(e), p, potential(e, x), potential(e, step(x)), work_on(~S, ~step, ~dial, x),
        C.made(~S, ~step, ~(x => work_on(~S, ~step, ~dial, x)), p, step(x)), top(e), gain(e, x, i),
        climb(~S, ~step, ~dial, ~E, ~Inv, ~potential, ~size, ~top, ~keep, ~gain, ~cap, p, e, step(x), keep(e, x, i)))

law steady_tireless:
  for ~S: Data
  for ~step: S -> S
  for ~dial: S -> Dial
  for ~E: Data
  for ~Inv: E -> S -> Data
  for ~potential: E -> S -> Nat
  for ~size: E -> Nat
  for ~top: E -> Nat
  for ~keep: @+e:E -> @+x:S -> @+i:Inv(e, x) -> Inv(e, step(x))
  for ~gain: @+e:E -> @+x:S -> @+i:Inv(e, x) ->
    Le(Nat.add(size(e), potential(e, x)), Nat.add(work_on(~S, ~step, ~dial, x), potential(e, step(x))))
  for ~cap: @+e:E -> @+x:S -> @+i:Inv(e, x) -> Le(potential(e, x), top(e))
  for +e: E
  for +s: S
  for +i: Inv(e, s)
  tireless(~S, ~step, ~dial, s, size(e))

def steady_tireless(S, step, dial, E, Inv, potential, size, top, keep, gain, cap, e, s, i):
  (top(e), +t => as_covers(Nat.mul(size(e), t),
    Nat.add(Nat.mul(1n, C.made(~S, ~step, ~(x => work_on(~S, ~step, ~dial, x)), t, s)), top(e)),
    lin(Claim{V{0n}, Plus{Times{1n, V{2n}}, V{3n}}}, [Claim{Plus{V{0n}, V{1n}}, Plus{V{2n}, V{3n}}}],
      [Nat.mul(size(e), t), potential(e, s), C.made(~S, ~step, ~(x => work_on(~S, ~step, ~dial, x)), t, s), top(e)],
      (climb(~S, ~step, ~dial, ~E, ~Inv, ~potential, ~size, ~top, ~keep, ~gain, ~cap, t, e, s, i), Unit{}), {==})))

# ---- Prints of smelters, belts and nodes (Ports) ----

def clocks_of(cells: +List<M.Cell>) -> +List<U32>:
  match cells:
    case Nil{}:
      Nil{}
    case Con{M.Smelt{c, s, m, p, t}, r}:
      p <> clocks_of(r)
    case Con{M.Belt{l, w, n}, r}:
      clocks_of(r)
    case Con{M.Still{}, r}:
      clocks_of(r)

def dial(x: P.Live) -> Dial:
  match x:
    case P.Live{m, P.State{cells, order, levels, clock, fault}}:
      Dial{fault, clocks_of(cells)}

def busy(+j: P.Job, +q: Rate.Request, +n: Nat) -> Type:
  busy_on(~P.Live, ~P.step, ~dial, P.init(j), q, n)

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

def both(-X: Type, -Y: Type, x: X | (X -> Empty), y: Y | (Y -> Empty)) -> (X & Y) | ((X & Y) -> Empty):
  match x y:
    case Inl{a} Inl{b}:
      Inl{(a, b)}
    case Inr{no} b:
      Inr{p => no(P.fst_of(X, Y, p))}
    case Inl{a} Inr{no}:
      Inr{p => no(P.snd_of(X, Y, p))}

def busy_decide(+j: P.Job, +q: Rate.Request, +n: Nat) -> busy(j, q, n) | (busy(j, q, n) -> Empty):
  busy_on_decide(~P.Live, ~P.step, ~dial, P.init(j), q, n, P.repeat(j))

# Always answers: both machines end in a loop (Ports.repeat), whatever the design.
law runs8_decide:
  for +q: Rate.Request
  for +d: P.Design
  for +n: Nat
  runs8(q, d, n) | (runs8(q, d, n) -> Empty)

def runs8_decide(q, d, n):
  both(P.runs(q, d, n), busy(float(d), q, n), P.decide(q, d, n), busy_decide(float(d), q, n))

# ---- Words as numbers ----

def Twin(+a: Nat, +b: Nat) -> Data:
  M.Both(Le(a, b), Le(b, a))

def num(n: Nat, w: Word(n)) -> Nat:
  match n:
    case 0n:
      0n
    case 1n+p:
      match w:
        case WCon{b, t}:
          Nat.add(M.ones(b), Nat.mul(2n, num(p, t)))

def val(x: U32) -> Nat:
  match x:
    case U32{w}:
      num(32n, w)

def Ord(c: Cmp, +x: Nat, +y: Nat) -> Data:
  match c:
    case LT{}:
      Le(1n+x, y)
    case EQ{}:
      Twin(x, y)
    case GT{}:
      Le(1n+y, x)

def false_le(e: Le(1n, 0n)) -> Empty:
  M.clash(e)

def bit_le(a: Bool) -> Le(M.ones(a), 1n):
  match a:
    case True{}:
      {==}
    case False{}:
      {==}

# 2 x + a < 2 y + b if x < y and a, b are bits.
def over(+a: Bool, +b: Bool, +x: Nat, +y: Nat, +h: Le(1n+x, y)) ->
    Le(1n+Nat.add(M.ones(a), Nat.mul(2n, x)), Nat.add(M.ones(b), Nat.mul(2n, y))):
  lin(Claim{Plus{K{1n}, Plus{V{2n}, Times{2n, V{0n}}}}, Plus{V{3n}, Times{2n, V{1n}}}},
    [Claim{Plus{K{1n}, V{0n}}, V{1n}}, Claim{Plus{K{1n}, V{0n}}, V{1n}}, Claim{V{2n}, K{1n}}],
    [x, y, M.ones(a), M.ones(b)], (h, (h, (bit_le(a), Unit{}))), {==})

def cmp_fin(c: Cmp, a: Bool, b: Bool, +x: Nat, +y: Nat, +h: Ord(c, x, y)) ->
    Ord(Word.cmp.fin(a, b, c), Nat.add(M.ones(a), Nat.mul(2n, x)), Nat.add(M.ones(b), Nat.mul(2n, y))):
  match c a b:
    case LT{} a b:
      over(a, b, x, y, h)
    case GT{} a b:
      over(b, a, y, x, h)
    case EQ{} False{} False{}:
      (p, q) = h
      (A.mul_le_mul_l(2n, x, y, p), A.mul_le_mul_l(2n, y, x, q))
    case EQ{} True{} True{}:
      (p, q) = h
      (A.mul_le_mul_l(2n, x, y, p), A.mul_le_mul_l(2n, y, x, q))
    case EQ{} False{} True{}:
      (p, q) = h
      A.mul_le_mul_l(2n, x, y, p)
    case EQ{} True{} False{}:
      (p, q) = h
      A.mul_le_mul_l(2n, y, x, q)

def cmp_ord(n: Nat, a: Word(n), b: Word(n)) -> Ord(Word.cmp(n, a, b), num(n, a), num(n, b)):
  match n:
    case 0n:
      ({==}, {==})
    case 1n++p:
      match a b:
        case WCon{+x, +s} WCon{+y, +t}:
          cmp_fin(Word.cmp(p, s, t), x, y, num(p, s), num(p, t), cmp_ord(p, s, t))

def Below(a: U32, b: U32) -> Data:
  M.Yes(U32.is_le(a, b))

def Under(a: U32, b: U32) -> Data:
  M.Yes(U32.is_lt(a, b))

def ord_le(c: Cmp, +x: Nat, +y: Nat, h: Ord(c, x, y), e: M.Yes(Cmp.is_le(c))) -> Le(x, y):
  match c:
    case LT{}:
      A.le_trans(x, 1n+x, y, A.le_succ(x), h)
    case EQ{}:
      (p, q) = h
      p
    case GT{}:
      Empty.absurd(Le(x, y), M.clash(e))

def ord_lt(c: Cmp, +x: Nat, +y: Nat, h: Ord(c, x, y), e: M.Yes(Cmp.is_lt(c))) -> Le(1n+x, y):
  match c:
    case LT{}:
      h
    case EQ{}:
      Empty.absurd(Le(1n+x, y), M.clash(e))
    case GT{}:
      Empty.absurd(Le(1n+x, y), M.clash(e))

def apart(+x: Nat, +y: Nat, a: Le(1n+y, x), b: Le(x, y)) -> Empty:
  false_le(lin(Claim{K{1n}, K{0n}}, [Claim{Plus{K{1n}, V{1n}}, V{0n}}, Claim{V{0n}, V{1n}}], [x, y], (a, (b, Unit{})), {==}))

def le_ord(c: Cmp, +x: Nat, +y: Nat, h: Ord(c, x, y), e: Le(x, y)) -> M.Yes(Cmp.is_le(c)):
  match c:
    case LT{}:
      {==}
    case EQ{}:
      {==}
    case GT{}:
      Empty.absurd(M.Yes(False{}), apart(x, y, h, e))

def not_le(c: Cmp, +x: Nat, +y: Nat, h: Ord(c, x, y), e: {Cmp.is_le(c) == False{} : Bool}) -> Le(1n+y, x):
  match c:
    case LT{}:
      Empty.absurd(Le(1n+y, x), A.true_false(e))
    case EQ{}:
      Empty.absurd(Le(1n+y, x), A.true_false(e))
    case GT{}:
      h

def not_lt(c: Cmp, +x: Nat, +y: Nat, h: Ord(c, x, y), e: {Cmp.is_lt(c) == False{} : Bool}) -> Le(y, x):
  match c:
    case LT{}:
      Empty.absurd(Le(y, x), A.true_false(e))
    case EQ{}:
      (p, q) = h
      q
    case GT{}:
      A.le_trans(y, 1n+y, x, A.le_succ(y), h)

def u32_ord(a: U32, b: U32) -> Ord(U32.cmp(a, b), val(a), val(b)):
  match a b:
    case U32{x} U32{y}:
      cmp_ord(32n, x, y)

def le_val(+a: U32, +b: U32, e: Below(a, b)) -> Le(val(a), val(b)):
  ord_le(U32.cmp(a, b), val(a), val(b), u32_ord(a, b), e)

def lt_val(+a: U32, +b: U32, e: Under(a, b)) -> Le(1n+val(a), val(b)):
  ord_lt(U32.cmp(a, b), val(a), val(b), u32_ord(a, b), e)

def val_le(+a: U32, +b: U32, e: Le(val(a), val(b))) -> Below(a, b):
  le_ord(U32.cmp(a, b), val(a), val(b), u32_ord(a, b), e)

def nle_val(+a: U32, +b: U32, e: {U32.is_le(a, b) == False{} : Bool}) -> Le(1n+val(b), val(a)):
  not_le(U32.cmp(a, b), val(a), val(b), u32_ord(a, b), e)

def nlt_val(+a: U32, +b: U32, e: {U32.is_lt(a, b) == False{} : Bool}) -> Le(val(b), val(a)):
  not_lt(U32.cmp(a, b), val(a), val(b), u32_ord(a, b), e)

def lt_le(+a: U32, +b: U32, e: Under(a, b)) -> Below(a, b):
  val_le(a, b, A.le_trans(val(a), 1n+val(a), val(b), A.le_succ(val(a)), lt_val(a, b, e)))

def below_trans(+a: U32, +b: U32, +c: U32, x: Below(a, b), y: Below(b, c)) -> Below(a, c):
  val_le(a, c, A.le_trans(val(a), val(b), val(c), le_val(a, b, x), le_val(b, c, y)))

# ---- Adding ----

# The top bit. Two words without it add without overflow.
def tall(n: Nat, w: Word(1n+n)) -> Bool:
  match n:
    case 0n:
      match w:
        case WCon{b, t}:
          b
    case 1n+p:
      match w:
        case WCon{b, t}:
          tall(p, t)

def fin_le(a: Bool, b: Bool, c: Cmp, e: M.Yes(Cmp.is_le(Word.cmp.fin(a, b, c)))) -> M.Yes(Cmp.is_le(c)):
  match c:
    case LT{}:
      {==}
    case EQ{}:
      {==}
    case GT{}:
      e

def short(n: Nat, a: Word(1n+n), b: Word(1n+n), e: M.Yes(Cmp.is_le(Word.cmp(1n+n, a, b))), +t: M.No(tall(n, b))) ->
    M.No(tall(n, a)):
  match n:
    case 0n:
      match a b:
        case WCon{False{}, s} WCon{y, u}:
          {==}
        case WCon{True{}, s} WCon{False{}, u}:
          Empty.absurd(M.No(True{}), M.clash(e))
        case WCon{True{}, s} WCon{True{}, u}:
          t
    case 1n++p:
      match a b:
        case WCon{+x, +s} WCon{+y, +u}:
          short(p, s, u, fin_le(x, y, Word.cmp(1n+p, s, u), e), t)

def Sum(+n: Nat, r: Word(n), a: Word(n), b: Word(n), c: Bool) -> Data:
  Twin(num(n, r), Nat.add(num(n, a), Nat.add(num(n, b), M.ones(c))))

# One more bit: r, a, b and the carries k (in) and c (out of the bit).
def carry(+s: Bool, +x: Bool, +y: Bool, +c: Bool, +k: Bool, +r: Nat, +a: Nat, +b: Nat,
  +bits: Twin(Nat.add(M.ones(s), Nat.mul(2n, M.ones(k))), Nat.add(M.ones(x), Nat.add(M.ones(y), M.ones(c)))),
  +h: Twin(r, Nat.add(a, Nat.add(b, M.ones(k))))) ->
    Twin(Nat.add(M.ones(s), Nat.mul(2n, r)), Nat.add(Nat.add(M.ones(x), Nat.mul(2n, a)),
      Nat.add(Nat.add(M.ones(y), Nat.mul(2n, b)), M.ones(c)))):
  (+u, +v) = bits
  (+p, +q) = h
  +xs = {[M.ones(s), M.ones(x), M.ones(y), M.ones(c), M.ones(k), r, a, b] : +List<Nat>}
  +sum = {Plus{V{6n}, Plus{V{7n}, V{4n}}} : Expr}
  +left = {Plus{V{0n}, Times{2n, V{4n}}} : Expr}
  +right = {Plus{V{1n}, Plus{V{2n}, V{3n}}} : Expr}
  +out = {Plus{V{0n}, Times{2n, V{5n}}} : Expr}
  +in = {Plus{Plus{V{1n}, Times{2n, V{6n}}}, Plus{Plus{V{2n}, Times{2n, V{7n}}}, V{3n}}} : Expr}
  (lin(Claim{out, in}, [Claim{left, right}, Claim{V{5n}, sum}, Claim{V{5n}, sum}], xs, (u, (p, (p, Unit{}))), {==}),
   lin(Claim{in, out}, [Claim{right, left}, Claim{sum, V{5n}}, Claim{sum, V{5n}}], xs, (v, (q, (q, Unit{}))), {==}))

def twin(+a: Nat) -> Twin(a, a):
  (A.le_refl(a), A.le_refl(a))

def adc_num(n: Nat, a: Word(1n+n), b: Word(1n+n), c: Bool, +ta: M.No(tall(n, a)), +tb: M.No(tall(n, b))) ->
    Sum(1n+n, Word.adc(1n+n, a, b, False{}, c), a, b, c):
  match n:
    case 0n:
      match a b c:
        case WCon{False{}, WNil{}} WCon{False{}, WNil{}} False{}:
          ({==}, {==})
        case WCon{False{}, WNil{}} WCon{False{}, WNil{}} True{}:
          ({==}, {==})
        case WCon{True{}, s} y z:
          Empty.absurd(Sum(1n, Word.adc(1n, WCon{True{}, s}, y, False{}, z), WCon{True{}, s}, y, z), A.true_false(ta))
        case WCon{False{}, s} WCon{True{}, u} z:
          Empty.absurd(Sum(1n, Word.adc(1n, WCon{False{}, s}, WCon{True{}, u}, False{}, z), WCon{False{}, s}, WCon{True{}, u}, z), A.true_false(tb))
    case 1n++p:
      match a b c:
        case WCon{False{}, +s} WCon{False{}, +u} False{}:
          carry(False{}, False{}, False{}, False{}, False{}, num(1n+p, Word.adc(1n+p, s, u, False{}, False{})),
            num(1n+p, s), num(1n+p, u), ({==}, {==}), adc_num(p, s, u, False{}, ta, tb))
        case WCon{False{}, +s} WCon{False{}, +u} True{}:
          carry(True{}, False{}, False{}, True{}, False{}, num(1n+p, Word.adc(1n+p, s, u, False{}, False{})),
            num(1n+p, s), num(1n+p, u), ({==}, {==}), adc_num(p, s, u, False{}, ta, tb))
        case WCon{False{}, +s} WCon{True{}, +u} False{}:
          carry(True{}, False{}, True{}, False{}, False{}, num(1n+p, Word.adc(1n+p, s, u, False{}, False{})),
            num(1n+p, s), num(1n+p, u), ({==}, {==}), adc_num(p, s, u, False{}, ta, tb))
        case WCon{False{}, +s} WCon{True{}, +u} True{}:
          carry(False{}, False{}, True{}, True{}, True{}, num(1n+p, Word.adc(1n+p, s, u, False{}, True{})),
            num(1n+p, s), num(1n+p, u), ({==}, {==}), adc_num(p, s, u, True{}, ta, tb))
        case WCon{True{}, +s} WCon{False{}, +u} False{}:
          carry(True{}, True{}, False{}, False{}, False{}, num(1n+p, Word.adc(1n+p, s, u, False{}, False{})),
            num(1n+p, s), num(1n+p, u), ({==}, {==}), adc_num(p, s, u, False{}, ta, tb))
        case WCon{True{}, +s} WCon{False{}, +u} True{}:
          carry(False{}, True{}, False{}, True{}, True{}, num(1n+p, Word.adc(1n+p, s, u, False{}, True{})),
            num(1n+p, s), num(1n+p, u), ({==}, {==}), adc_num(p, s, u, True{}, ta, tb))
        case WCon{True{}, +s} WCon{True{}, +u} False{}:
          carry(False{}, True{}, True{}, False{}, True{}, num(1n+p, Word.adc(1n+p, s, u, False{}, True{})),
            num(1n+p, s), num(1n+p, u), ({==}, {==}), adc_num(p, s, u, True{}, ta, tb))
        case WCon{True{}, +s} WCon{True{}, +u} True{}:
          carry(True{}, True{}, True{}, True{}, True{}, num(1n+p, Word.adc(1n+p, s, u, False{}, True{})),
            num(1n+p, s), num(1n+p, u), ({==}, {==}), adc_num(p, s, u, True{}, ta, tb))

# ---- 32-bit arithmetic ----

def tall32(x: U32) -> Bool:
  match x:
    case U32{w}:
      tall(31n, w)

def small(a: U32, b: U32, e: Below(a, b), +t: M.No(tall32(b))) -> M.No(tall32(a)):
  match a b:
    case U32{x} U32{y}:
      short(31n, x, y, e, t)

def tidy(+r: Nat, +a: Nat, +b: Nat, +h: Twin(r, Nat.add(a, Nat.add(b, 0n)))) -> Twin(r, Nat.add(a, b)):
  %A.add_zero(b) : Twin(r, Nat.add(a, _))
  h

def add_val(a: U32, b: U32, +ta: M.No(tall32(a)), +tb: M.No(tall32(b))) ->
    Twin(val((a + b : U32)), Nat.add(val(a), val(b))):
  match a b:
    case U32{+x} U32{+y}:
      tidy(num(32n, Word.add(32n, x, y)), num(32n, x), num(32n, y), adc_num(31n, x, y, False{}, ta, tb))

# Subtraction never loses: a <= (a - b) + b, whether or not it wraps.
def Kept(+n: Nat, r: Word(n), a: Word(n), b: Word(n), c: Bool) -> Data:
  Le(Nat.add(num(n, a), M.ones(c)), Nat.add(num(n, r), Nat.add(num(n, b), 1n)))

def kept_bit(+s: Bool, +x: Bool, +y: Bool, +c: Bool, +k: Bool, +r: Nat, +a: Nat, +b: Nat,
  +bits: Le(Nat.add(M.ones(x), Nat.add(1n, M.ones(c))), Nat.add(Nat.add(M.ones(s), Nat.mul(2n, M.ones(k))), M.ones(y))),
  +h: Le(Nat.add(a, M.ones(k)), Nat.add(r, Nat.add(b, 1n)))) ->
    Le(Nat.add(Nat.add(M.ones(x), Nat.mul(2n, a)), M.ones(c)),
      Nat.add(Nat.add(M.ones(s), Nat.mul(2n, r)), Nat.add(Nat.add(M.ones(y), Nat.mul(2n, b)), 1n))):
  lin(Claim{Plus{Plus{V{1n}, Times{2n, V{6n}}}, V{3n}}, Plus{Plus{V{0n}, Times{2n, V{5n}}}, Plus{Plus{V{2n}, Times{2n, V{7n}}}, K{1n}}}},
    [Claim{Plus{V{1n}, Plus{K{1n}, V{3n}}}, Plus{Plus{V{0n}, Times{2n, V{4n}}}, V{2n}}},
      Claim{Plus{V{6n}, V{4n}}, Plus{V{5n}, Plus{V{7n}, K{1n}}}}, Claim{Plus{V{6n}, V{4n}}, Plus{V{5n}, Plus{V{7n}, K{1n}}}}],
    [M.ones(s), M.ones(x), M.ones(y), M.ones(c), M.ones(k), r, a, b], (bits, (h, (h, Unit{}))), {==})

def kept(n: Nat, a: Word(n), b: Word(n), c: Bool) -> Kept(n, Word.adc(n, a, b, True{}, c), a, b, c):
  match n:
    case 0n:
      match c:
        case True{}:
          {==}
        case False{}:
          {==}
    case 1n++p:
      match a b c:
        case WCon{False{}, +s} WCon{False{}, +u} False{}:
          kept_bit(True{}, False{}, False{}, False{}, False{}, num(p, Word.adc(p, s, u, True{}, False{})), num(p, s), num(p, u),
            {==}, kept(p, s, u, False{}))
        case WCon{False{}, +s} WCon{False{}, +u} True{}:
          kept_bit(False{}, False{}, False{}, True{}, True{}, num(p, Word.adc(p, s, u, True{}, True{})), num(p, s), num(p, u),
            {==}, kept(p, s, u, True{}))
        case WCon{False{}, +s} WCon{True{}, +u} False{}:
          kept_bit(False{}, False{}, True{}, False{}, False{}, num(p, Word.adc(p, s, u, True{}, False{})), num(p, s), num(p, u),
            {==}, kept(p, s, u, False{}))
        case WCon{False{}, +s} WCon{True{}, +u} True{}:
          kept_bit(True{}, False{}, True{}, True{}, False{}, num(p, Word.adc(p, s, u, True{}, False{})), num(p, s), num(p, u),
            {==}, kept(p, s, u, False{}))
        case WCon{True{}, +s} WCon{False{}, +u} False{}:
          kept_bit(False{}, True{}, False{}, False{}, True{}, num(p, Word.adc(p, s, u, True{}, True{})), num(p, s), num(p, u),
            {==}, kept(p, s, u, True{}))
        case WCon{True{}, +s} WCon{False{}, +u} True{}:
          kept_bit(True{}, True{}, False{}, True{}, True{}, num(p, Word.adc(p, s, u, True{}, True{})), num(p, s), num(p, u),
            {==}, kept(p, s, u, True{}))
        case WCon{True{}, +s} WCon{True{}, +u} False{}:
          kept_bit(True{}, True{}, True{}, False{}, False{}, num(p, Word.adc(p, s, u, True{}, False{})), num(p, s), num(p, u),
            {==}, kept(p, s, u, False{}))
        case WCon{True{}, +s} WCon{True{}, +u} True{}:
          kept_bit(False{}, True{}, True{}, True{}, True{}, num(p, Word.adc(p, s, u, True{}, True{})), num(p, s), num(p, u),
            {==}, kept(p, s, u, True{}))

def odd_one(+q: Nat, h: Le(Nat.mul(2n, 1n+q), 1n)) -> Empty:
  false_le(lin(Claim{K{1n}, K{0n}}, [Claim{Times{2n, Plus{K{1n}, V{0n}}}, K{1n}}], [q], (h, Unit{}), {==}))

def evened(+q: Nat, +p: Nat, h: Le(Nat.mul(2n, 1n+q), 1n+Nat.mul(2n, 1n+p))) -> Le(Nat.mul(2n, q), 1n+Nat.mul(2n, p)):
  lin(Claim{Times{2n, V{0n}}, Plus{K{1n}, Times{2n, V{1n}}}},
    [Claim{Times{2n, Plus{K{1n}, V{0n}}}, Plus{K{1n}, Times{2n, Plus{K{1n}, V{1n}}}}}], [q, p], (h, Unit{}), {==})

# 2 b <= 2 a + 1 gives b <= a.
def halve(b: Nat, a: Nat, h: Le(Nat.mul(2n, b), 1n+Nat.mul(2n, a))) -> Le(b, a):
  match b:
    case 0n:
      A.zero_le(a)
    case 1n++q:
      match a:
        case 0n:
          Empty.absurd(Le(1n+q, 0n), odd_one(q, h))
        case 1n++p:
          halve(q, p, evened(q, p, h))

# No final borrow: b + 1 <= a + c gives (a - b) + b + 1 <= a + c.
def Fits(+n: Nat, r: Word(n), a: Word(n), b: Word(n), c: Bool) -> Data:
  Le(Nat.add(num(n, r), Nat.add(num(n, b), 1n)), Nat.add(num(n, a), M.ones(c)))

def fits_bit(+s: Bool, +x: Bool, +y: Bool, +c: Bool, +k: Bool, +r: Nat, +a: Nat, +b: Nat,
  +bits: Le(Nat.add(Nat.add(M.ones(s), Nat.mul(2n, M.ones(k))), M.ones(y)), Nat.add(M.ones(x), Nat.add(1n, M.ones(c)))),
  +h: Le(Nat.add(r, Nat.add(b, 1n)), Nat.add(a, M.ones(k)))) ->
    Le(Nat.add(Nat.add(M.ones(s), Nat.mul(2n, r)), Nat.add(Nat.add(M.ones(y), Nat.mul(2n, b)), 1n)),
      Nat.add(Nat.add(M.ones(x), Nat.mul(2n, a)), M.ones(c))):
  lin(Claim{Plus{Plus{V{0n}, Times{2n, V{5n}}}, Plus{Plus{V{2n}, Times{2n, V{7n}}}, K{1n}}}, Plus{Plus{V{1n}, Times{2n, V{6n}}}, V{3n}}},
    [Claim{Plus{Plus{V{0n}, Times{2n, V{4n}}}, V{2n}}, Plus{V{1n}, Plus{K{1n}, V{3n}}}},
      Claim{Plus{V{5n}, Plus{V{7n}, K{1n}}}, Plus{V{6n}, V{4n}}}, Claim{Plus{V{5n}, Plus{V{7n}, K{1n}}}, Plus{V{6n}, V{4n}}}],
    [M.ones(s), M.ones(x), M.ones(y), M.ones(c), M.ones(k), r, a, b], (bits, (h, (h, Unit{}))), {==})

def room_bit(+x: Bool, +y: Bool, +c: Bool, +k: Bool, +a: Nat, +b: Nat,
  +bits: Le(Nat.add(M.ones(x), M.ones(c)), Nat.add(Nat.mul(2n, M.ones(k)), M.ones(y))),
  +h: Le(Nat.add(Nat.add(M.ones(y), Nat.mul(2n, b)), 1n), Nat.add(Nat.add(M.ones(x), Nat.mul(2n, a)), M.ones(c)))) ->
    Le(Nat.add(b, 1n), Nat.add(a, M.ones(k))):
  halve(Nat.add(b, 1n), Nat.add(a, M.ones(k)),
    lin(Claim{Times{2n, Plus{V{5n}, K{1n}}}, Plus{K{1n}, Times{2n, Plus{V{4n}, V{3n}}}}},
      [Claim{Plus{V{0n}, V{2n}}, Plus{Times{2n, V{3n}}, V{1n}}},
        Claim{Plus{Plus{V{1n}, Times{2n, V{5n}}}, K{1n}}, Plus{Plus{V{0n}, Times{2n, V{4n}}}, V{2n}}}],
      [M.ones(x), M.ones(y), M.ones(c), M.ones(k), a, b], (bits, (h, Unit{})), {==}))

def fits(n: Nat, a: Word(n), b: Word(n), c: Bool, +h: Le(Nat.add(num(n, b), 1n), Nat.add(num(n, a), M.ones(c)))) ->
    Fits(n, Word.adc(n, a, b, True{}, c), a, b, c):
  match n:
    case 0n:
      match c:
        case True{}:
          {==}
        case False{}:
          h
    case 1n++p:
      match a b c:
        case WCon{False{}, +s} WCon{False{}, +u} False{}:
          fits_bit(True{}, False{}, False{}, False{}, False{}, num(p, Word.adc(p, s, u, True{}, False{})), num(p, s), num(p, u),
            {==}, fits(p, s, u, False{}, room_bit(False{}, False{}, False{}, False{}, num(p, s), num(p, u), {==}, h)))
        case WCon{False{}, +s} WCon{False{}, +u} True{}:
          fits_bit(False{}, False{}, False{}, True{}, True{}, num(p, Word.adc(p, s, u, True{}, True{})), num(p, s), num(p, u),
            {==}, fits(p, s, u, True{}, room_bit(False{}, False{}, True{}, True{}, num(p, s), num(p, u), {==}, h)))
        case WCon{False{}, +s} WCon{True{}, +u} False{}:
          fits_bit(False{}, False{}, True{}, False{}, False{}, num(p, Word.adc(p, s, u, True{}, False{})), num(p, s), num(p, u),
            {==}, fits(p, s, u, False{}, room_bit(False{}, True{}, False{}, False{}, num(p, s), num(p, u), {==}, h)))
        case WCon{False{}, +s} WCon{True{}, +u} True{}:
          fits_bit(True{}, False{}, True{}, True{}, False{}, num(p, Word.adc(p, s, u, True{}, False{})), num(p, s), num(p, u),
            {==}, fits(p, s, u, False{}, room_bit(False{}, True{}, True{}, False{}, num(p, s), num(p, u), {==}, h)))
        case WCon{True{}, +s} WCon{False{}, +u} False{}:
          fits_bit(False{}, True{}, False{}, False{}, True{}, num(p, Word.adc(p, s, u, True{}, True{})), num(p, s), num(p, u),
            {==}, fits(p, s, u, True{}, room_bit(True{}, False{}, False{}, True{}, num(p, s), num(p, u), {==}, h)))
        case WCon{True{}, +s} WCon{False{}, +u} True{}:
          fits_bit(True{}, True{}, False{}, True{}, True{}, num(p, Word.adc(p, s, u, True{}, True{})), num(p, s), num(p, u),
            {==}, fits(p, s, u, True{}, room_bit(True{}, False{}, True{}, True{}, num(p, s), num(p, u), {==}, h)))
        case WCon{True{}, +s} WCon{True{}, +u} False{}:
          fits_bit(True{}, True{}, True{}, False{}, False{}, num(p, Word.adc(p, s, u, True{}, False{})), num(p, s), num(p, u),
            {==}, fits(p, s, u, False{}, room_bit(True{}, True{}, False{}, False{}, num(p, s), num(p, u), {==}, h)))
        case WCon{True{}, +s} WCon{True{}, +u} True{}:
          fits_bit(False{}, True{}, True{}, True{}, True{}, num(p, Word.adc(p, s, u, True{}, True{})), num(p, s), num(p, u),
            {==}, fits(p, s, u, True{}, room_bit(True{}, True{}, True{}, True{}, num(p, s), num(p, u), {==}, h)))

# With b <= a, a - b is exact.
def sub_val(a: U32, b: U32, +h: Le(val(b), val(a))) -> Le(Nat.add(val((a - b : U32)), val(b)), val(a)):
  match a b:
    case U32{+x} U32{+y}:
      lin(Claim{Plus{V{0n}, V{1n}}, V{2n}}, [Claim{Plus{V{0n}, Plus{V{1n}, K{1n}}}, Plus{V{2n}, K{1n}}}],
        [num(32n, Word.sub(32n, x, y)), num(32n, y), num(32n, x)],
        (fits(32n, x, y, True{}, lin(Claim{Plus{V{0n}, K{1n}}, Plus{V{1n}, K{1n}}}, [Claim{V{0n}, V{1n}}],
          [num(32n, y), num(32n, x)], (h, Unit{}), {==})), Unit{}), {==})

def sub_keeps(a: U32, b: U32) -> Le(val(a), Nat.add(val((a - b : U32)), val(b))):
  match a b:
    case U32{+x} U32{+y}:
      lin(Claim{V{2n}, Plus{V{0n}, V{1n}}}, [Claim{Plus{V{2n}, K{1n}}, Plus{V{0n}, Plus{V{1n}, K{1n}}}}],
        [num(32n, Word.sub(32n, x, y)), num(32n, y), num(32n, x)], (kept(32n, x, y, True{}), Unit{}), {==})

# ---- Rounding ----

def drop_bit(a: Bool, b: Bool) -> Le(M.ones(a), Nat.add(M.ones(Bool.and(a, Bool.not(b))), M.ones(b))):
  match a b:
    case True{} True{}:
      {==}
    case True{} False{}:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      {==}

def mask_bit(+a: Bool, +b: Bool, +c: Bool, +x: Nat, +m: Nat, +r: Nat, +bits: Le(M.ones(a), Nat.add(M.ones(c), M.ones(b))),
  +h: Le(x, Nat.add(r, m))) ->
    Le(Nat.add(M.ones(a), Nat.mul(2n, x)), Nat.add(Nat.add(M.ones(c), Nat.mul(2n, r)), Nat.add(M.ones(b), Nat.mul(2n, m)))):
  lin(Claim{Plus{V{0n}, Times{2n, V{3n}}}, Plus{Plus{V{2n}, Times{2n, V{5n}}}, Plus{V{1n}, Times{2n, V{4n}}}}},
    [Claim{V{0n}, Plus{V{2n}, V{1n}}}, Claim{V{3n}, Plus{V{5n}, V{4n}}}, Claim{V{3n}, Plus{V{5n}, V{4n}}}],
    [M.ones(a), M.ones(b), M.ones(c), x, m, r], (bits, (h, (h, Unit{}))), {==})

def unbit(+a: Bool, +b: Bool, +x: Nat, +y: Nat, +h: Le(Nat.add(M.ones(a), Nat.mul(2n, x)), Nat.add(M.ones(b), Nat.mul(2n, y)))) ->
    Le(Nat.mul(2n, x), 1n+Nat.mul(2n, y)):
  lin(Claim{Times{2n, V{2n}}, Plus{K{1n}, Times{2n, V{3n}}}},
    [Claim{Plus{V{0n}, Times{2n, V{2n}}}, Plus{V{1n}, Times{2n, V{3n}}}}, Claim{V{1n}, K{1n}}],
    [M.ones(a), M.ones(b), x, y], (h, (bit_le(b), Unit{})), {==})

# What a mask drops: x <= (x & ~m) + m, and m + (~m & x) covers x bit by bit.
def and_not(n: Nat, x: Word(n), m: Word(n)) -> Le(num(n, x), Nat.add(num(n, Word.and(n, x, Word.not(n, m))), num(n, m))):
  match n:
    case 0n:
      {==}
    case 1n++p:
      match x m:
        case WCon{+a, +s} WCon{+b, +t}:
          mask_bit(a, b, Bool.and(a, Bool.not(b)), num(p, s), num(p, t), num(p, Word.and(p, s, Word.not(p, t))),
            drop_bit(a, b), and_not(p, s, t))

def and_not_val(x: U32, m: U32) -> Le(val(x), Nat.add(val((x .&. U32.not(m) : U32)), val(m))):
  match x m:
    case U32{w} U32{v}:
      and_not(32n, w, v)

# k zeros, then ones: the mask that keeps multiples of 2^k.
def high(n: Nat, k: Nat) -> Word(n):
  match n:
    case 0n:
      WNil{}
    case 1n+p:
      match k:
        case 0n:
          WCon{True{}, high(p, 0n)}
        case 1n+j:
          WCon{False{}, high(p, j)}

def and_true(a: Bool) -> {Bool.and(a, True{}) == a : Bool}:
  match a:
    case True{}:
      {==}
    case False{}:
      {==}

def and_false(a: Bool) -> {Bool.and(a, False{}) == False{} : Bool}:
  match a:
    case True{}:
      {==}
    case False{}:
      {==}

def high_all(n: Nat, +x: Word(n)) -> {Word.and(n, x, high(n, 0n)) == x : Word(n)}:
  match n:
    case 0n:
      match x:
        case WNil{}:
          {==}
    case 1n+p:
      match x:
        case WCon{+a, +s}:
          %Equal.sym(Bool, Bool.and(a, True{}), a, and_true(a)) : {WCon{_, Word.and(p, s, high(p, 0n))} == WCon{a, s} : Word(1n+p)}
          %Equal.sym(Word(p), Word.and(p, s, high(p, 0n)), s, high_all(p, s)) : {WCon{a, _} == WCon{a, s} : Word(1n+p)}
          {==}

# Keeping multiples of 2^k respects the order.
def mask_mono(n: Nat, k: Nat, +x: Word(n), +y: Word(n), +h: Le(num(n, x), num(n, y))) ->
    Le(num(n, Word.and(n, x, high(n, k))), num(n, Word.and(n, y, high(n, k)))):
  match n:
    case 0n:
      {==}
    case 1n++p:
      match k:
        case 0n:
          %Equal.sym(Word(1n+p), Word.and(1n+p, x, high(1n+p, 0n)), x, high_all(1n+p, x)) :
            Le(num(1n+p, _), num(1n+p, Word.and(1n+p, y, high(1n+p, 0n))))
          %Equal.sym(Word(1n+p), Word.and(1n+p, y, high(1n+p, 0n)), y, high_all(1n+p, y)) :
            Le(num(1n+p, x), num(1n+p, _))
          h
        case 1n++j:
          match x y:
            case WCon{+a, +s} WCon{+b, +t}:
              %Equal.sym(Bool, Bool.and(a, False{}), False{}, and_false(a)) :
                Le(Nat.add(M.ones(_), Nat.mul(2n, num(p, Word.and(p, s, high(p, j))))),
                  Nat.add(M.ones(Bool.and(b, False{})), Nat.mul(2n, num(p, Word.and(p, t, high(p, j))))))
              %Equal.sym(Bool, Bool.and(b, False{}), False{}, and_false(b)) :
                Le(Nat.mul(2n, num(p, Word.and(p, s, high(p, j)))),
                  Nat.add(M.ones(_), Nat.mul(2n, num(p, Word.and(p, t, high(p, j))))))
              A.mul_le_mul_l(2n, num(p, Word.and(p, s, high(p, j))), num(p, Word.and(p, t, high(p, j))),
                mask_mono(p, j, s, t, halve(num(p, s), num(p, t), unbit(a, b, num(p, s), num(p, t), h))))

def mask_mono_val(+k: Nat, x: U32, y: U32, +h: Le(val(x), val(y))) ->
    Le(val((x .&. U32{high(32n, k)} : U32)), val((y .&. U32{high(32n, k)} : U32))):
  match x y:
    case U32{+w} U32{+v}:
      mask_mono(32n, k, w, v, h)

def first(-A: Data, -B: Data, p: M.Both(A, B)) -> A:
  (a, b) = p
  a

def second(-A: Data, -B: Data, p: M.Both(A, B)) -> B:
  (a, b) = p
  b

def add_most(+a: U32, +b: U32, +ta: M.No(tall32(a)), +tb: M.No(tall32(b))) -> Le(val((a + b : U32)), Nat.add(val(a), val(b))):
  first(Le(val((a + b : U32)), Nat.add(val(a), val(b))), Le(Nat.add(val(a), val(b)), val((a + b : U32))), add_val(a, b, ta, tb))

def add_least(+a: U32, +b: U32, +ta: M.No(tall32(a)), +tb: M.No(tall32(b))) -> Le(Nat.add(val(a), val(b)), val((a + b : U32))):
  second(Le(val((a + b : U32)), Nat.add(val(a), val(b))), Le(Nat.add(val(a), val(b)), val((a + b : U32))), add_val(a, b, ta, tb))

def tie_big(even: Bool, +half: U32, +le: Below((half - 1 : U32), half)) -> Below((half - 1 : U32), M.tie(half, even)):
  match even:
    case True{}:
      val_le((half - 1 : U32), (half - 1 : U32), A.le_refl(val((half - 1 : U32))))
    case False{}:
      le

def tie_small(even: Bool, +half: U32, +le: Below((half - 1 : U32), half)) -> Below(M.tie(half, even), half):
  match even:
    case True{}:
      le
    case False{}:
      val_le(half, half, A.le_refl(val(half)))

def tie_short(even: Bool, +half: U32, +a: M.No(tall32((half - 1 : U32))), +b: M.No(tall32(half))) -> M.No(tall32(M.tie(half, even))):
  match even:
    case True{}:
      a
    case False{}:
      b

# The facts about one power of two, all closed computations.
type Rung is Data:
  Rung{half: U32, k: Nat, lo: U32, hi: U32}

def sturdy(r: Rung) -> Bool:
  match r:
    case Rung{+half, k, lo, +hi}:
      U32.is_eq(((half - 1 : U32) + half : U32), ((half + half : U32) - 1 : U32)) &&
        (U32.is_eq(U32.not(((half + half : U32) - 1 : U32)), U32{high(32n, k)}) &&
          (Bool.not(tall32(half)) && (Bool.not(tall32((half - 1 : U32))) && (U32.is_le((half - 1 : U32), half) &&
            (Bool.not(tall32(hi)) && U32.is_le(half, 32))))))

def not_no(b: Bool, e: M.Yes(Bool.not(b))) -> M.No(b):
  match b:
    case True{}:
      Empty.absurd(M.No(True{}), M.clash(e))
    case False{}:
      {==}

# Rounding down loses at most half a step.
def near_lo(+s: U32, +half: U32, +even: Bool, +ts: M.No(tall32(s)),
  +e1: {((half - 1 : U32) + half : U32) == ((half + half : U32) - 1 : U32) : U32},
  +th: M.No(tall32(half)), +tp: M.No(tall32((half - 1 : U32))), +le: Below((half - 1 : U32), half)) ->
    Le(val(s), Nat.add(val((((s + M.tie(half, even) : U32)) .&. U32.not(((half + half : U32) - 1 : U32)) : U32)), val(half))):
  +t = {M.tie(half, even) : U32}
  +m = {((half + half : U32) - 1 : U32) : U32}
  +r = {((s + t : U32) .&. U32.not(m) : U32) : U32}
  +a = add_least(s, t, ts, tie_short(even, half, tp, th))
  +b = add_most((half - 1 : U32), half, tp, th)
  +c = {(%e1 : Le(val(_), Nat.add(val((half - 1 : U32)), val(half)))
      b) : Le(val(m), Nat.add(val((half - 1 : U32)), val(half)))}
  +d = {and_not_val((s + t : U32), m) : Le(val((s + t : U32)), Nat.add(val(r), val(m)))}
  +f = {le_val((half - 1 : U32), t, tie_big(even, half, le)) : Le(val((half - 1 : U32)), val(t))}
  lin(Claim{V{0n}, Plus{V{1n}, V{2n}}},
    [Claim{Plus{V{0n}, V{3n}}, V{4n}}, Claim{V{5n}, Plus{V{6n}, V{2n}}}, Claim{V{4n}, Plus{V{1n}, V{5n}}}, Claim{V{6n}, V{3n}}],
    [val(s), val(r), val(half), val(t), val((s + t : U32)), val(m), val((half - 1 : U32))],
    (a, (c, (d, (f, Unit{})))), {==})

# Up to m, rounding stays below what m + half is cut to.
def near_hi(+s: U32, +half: U32, +k: Nat, +even: Bool, +m: U32, +ts: M.No(tall32(s)), +tm: M.No(tall32(m)),
  +e2: {U32.not(((half + half : U32) - 1 : U32)) == U32{high(32n, k)} : U32},
  +th: M.No(tall32(half)), +tp: M.No(tall32((half - 1 : U32))), +le: Below((half - 1 : U32), half), +h: Below(s, m)) ->
    Le(val((((s + M.tie(half, even) : U32)) .&. U32.not(((half + half : U32) - 1 : U32)) : U32)),
      val(((m + half : U32) .&. U32{high(32n, k)} : U32))):
  +t = {M.tie(half, even) : U32}
  %Equal.sym(U32, U32.not(((half + half : U32) - 1 : U32)), U32{high(32n, k)}, e2) :
    Le(val(((s + t : U32) .&. _ : U32)), val(((m + half : U32) .&. U32{high(32n, k)} : U32)))
  +u = add_most(s, t, ts, tie_short(even, half, tp, th))
  +v = add_least(m, half, tm, th)
  mask_mono_val(k, (s + t : U32), (m + half : U32),
    lin(Claim{V{0n}, V{1n}}, [Claim{V{0n}, Plus{V{2n}, V{3n}}}, Claim{Plus{V{4n}, V{5n}}, V{1n}}, Claim{V{2n}, V{4n}}, Claim{V{3n}, V{5n}}],
      [val((s + t : U32)), val((m + half : U32)), val(s), val(t), val(m), val(half)],
      (u, (v, (le_val(s, m, h), (le_val(t, half, tie_small(even, half, le)), Unit{})))), {==}))

# The largest value on a rung that is at most t.
def crest(+t: U32, +hi: U32) -> U32:
  M.pick(U32.is_le(t, (hi - 1 : U32)), t, (hi - 1 : U32))

def pred_le(+x: Nat, +h: Nat, +m: Nat, +o: Nat, +a: Le(1n+x, h), +b: Le(h, Nat.add(m, o)), +c: Le(o, 1n)) -> Le(x, m):
  lin(Claim{V{0n}, V{2n}}, [Claim{Plus{K{1n}, V{0n}}, V{1n}}, Claim{V{1n}, Plus{V{2n}, V{3n}}}, Claim{V{3n}, K{1n}}],
    [x, h, m, o], (a, (b, (c, Unit{}))), {==})

def pick_le(b: Bool, +s: U32, +t: U32, +u: U32, a: Below(s, t), c: Below(s, u)) -> Below(s, M.pick(b, t, u)):
  match b:
    case True{}:
      a
    case False{}:
      c

def sub_one(+x: U32) -> Le(val(x), Nat.add(val((x - 1 : U32)), val(1))):
  sub_keeps(x, 1)

def one_least() -> Le(val(1), 1n):
  {==}

def under_crest.if(+b: Bool, +s: U32, +t: U32, +hi: U32, +a: Below(s, t), +c: Under(s, hi)) -> Below(s, M.pick(b, t, (hi - 1 : U32))):
  pick_le(b, s, t, (hi - 1 : U32), a,
    val_le(s, (hi - 1 : U32), pred_le(val(s), val(hi), val((hi - 1 : U32)), val(1), lt_val(s, hi, c), sub_one(hi), one_least())))

# What rounding does to values up to t on this rung stays within T.
def holds_cap(r: Rung, +t: U32, +T: U32) -> Bool:
  match r:
    case Rung{+half, k, lo, +hi}:
      U32.is_lt(t, lo) || (Bool.not(tall32(crest(t, hi))) &&
        U32.is_le(((crest(t, hi) + half : U32) .&. U32{high(32n, k)} : U32), T))

# r is s rounded: at most 32 lost, and at most T.
def Rounds(+s: U32, r: U32, +T: U32) -> Data:
  +x = val(r)
  M.Both(Le(val(s), Nat.add(x, val(32))), Le(x, val(T)))

def or_right(a: Bool, -b: Bool, e: M.Yes(a || b), +no: M.No(a)) -> M.Yes(b):
  match a:
    case True{}:
      Empty.absurd(M.Yes(b), A.true_false(no))
    case False{}:
      e

def lo_out(+s: U32, +t: U32, +lo: U32, +no: M.No(U32.is_lt(s, lo)), +le: Below(s, t), b: Bool, e: {U32.is_lt(t, lo) == b : Bool}) -> M.No(b):
  match b:
    case False{}:
      {==}
    case True{}:
      Empty.absurd(M.No(True{}), apart(val(lo), val(t),
        A.le_trans(1n+val(t), val(lo), val(lo), lt_val(t, lo, e), A.le_refl(val(lo))),
        A.le_trans(val(lo), val(s), val(t), nlt_val(s, lo, no), le_val(s, t, le))))

def near_in(+half: U32, +k: Nat, +lo: U32, +hi: U32, +s: U32, +t: U32, +T: U32, +ok: M.Yes(sturdy(Rung{half, k, lo, hi})),
  +cap: M.Yes(holds_cap(Rung{half, k, lo, hi}, t, T)), +le: Below(s, t), +up: Under(s, hi), +no: M.No(U32.is_lt(s, lo))) ->
    Rounds(s, M.nearest(s, half), T):
  +c1 = {U32.is_eq(((half - 1 : U32) + half : U32), ((half + half : U32) - 1 : U32)) : Bool}
  +c2 = {U32.is_eq(U32.not(((half + half : U32) - 1 : U32)), U32{high(32n, k)}) : Bool}
  +c3 = {Bool.not(tall32(half)) : Bool}
  +c4 = {Bool.not(tall32((half - 1 : U32))) : Bool}
  +c5 = {U32.is_le((half - 1 : U32), half) : Bool}
  +c6 = {Bool.not(tall32(hi)) : Bool}
  +c7 = {U32.is_le(half, 32) : Bool}
  +r1 = {M.right(c1, c2 && (c3 && (c4 && (c5 && (c6 && c7)))), ok) : M.Yes(c2 && (c3 && (c4 && (c5 && (c6 && c7)))))}
  +r2 = {M.right(c2, c3 && (c4 && (c5 && (c6 && c7))), r1) : M.Yes(c3 && (c4 && (c5 && (c6 && c7))))}
  +r3 = {M.right(c3, c4 && (c5 && (c6 && c7)), r2) : M.Yes(c4 && (c5 && (c6 && c7)))}
  +r4 = {M.right(c4, c5 && (c6 && c7), r3) : M.Yes(c5 && (c6 && c7))}
  +r5 = {M.right(c5, c6 && c7, r4) : M.Yes(c6 && c7)}
  +th = not_no(tall32(half), M.left(c3, c4 && (c5 && (c6 && c7)), r2))
  +tp = not_no(tall32((half - 1 : U32)), M.left(c4, c5 && (c6 && c7), r3))
  +lh = {M.left(c5, c6 && c7, r4) : Below((half - 1 : U32), half)}
  +ti = not_no(tall32(hi), M.left(c6, c7, r5))
  +ts = small(s, hi, lt_le(s, hi, up), ti)
  +cp = {or_right(U32.is_lt(t, lo), Bool.not(tall32(crest(t, hi))) &&
      U32.is_le(((crest(t, hi) + half : U32) .&. U32{high(32n, k)} : U32), T), cap, lo_out(s, t, lo, no, le, U32.is_lt(t, lo), {==})) :
    M.Yes(Bool.not(tall32(crest(t, hi))) && U32.is_le(((crest(t, hi) + half : U32) .&. U32{high(32n, k)} : U32), T))}
  +tc = not_no(tall32(crest(t, hi)), M.left(Bool.not(tall32(crest(t, hi))),
    U32.is_le(((crest(t, hi) + half : U32) .&. U32{high(32n, k)} : U32), T), cp))
  +cT = {M.right(Bool.not(tall32(crest(t, hi))), U32.is_le(((crest(t, hi) + half : U32) .&. U32{high(32n, k)} : U32), T), cp) :
    Below(((crest(t, hi) + half : U32) .&. U32{high(32n, k)} : U32), T)}
  +even = {U32.is_zero((s .&. (half + half : U32) : U32)) : Bool}
  +lo_ = near_lo(s, half, even, ts, M.u32_sound(((half - 1 : U32) + half : U32), ((half + half : U32) - 1 : U32),
    M.left(c1, c2 && (c3 && (c4 && (c5 && (c6 && c7)))), ok)), th, tp, lh)
  +hi_ = near_hi(s, half, k, even, crest(t, hi), ts, tc, M.u32_sound(U32.not(((half + half : U32) - 1 : U32)), U32{high(32n, k)},
    M.left(c2, c3 && (c4 && (c5 && (c6 && c7))), r1)), th, tp, lh, under_crest.if(U32.is_le(t, (hi - 1 : U32)), s, t, hi, le, up))
  (A.le_trans(val(s), Nat.add(val(M.nearest(s, half)), val(half)), Nat.add(val(M.nearest(s, half)), val(32)), lo_,
      A.add_le_add_l(val(M.nearest(s, half)), val(half), val(32), le_val(half, 32, M.right(c6, c7, r5)))),
    A.le_trans(val(M.nearest(s, half)), val(((crest(t, hi) + half : U32) .&. U32{high(32n, k)} : U32)), val(T), hi_,
      le_val(((crest(t, hi) + half : U32) .&. U32{high(32n, k)} : U32), T, cT)))

# ---- rounded, whole ----

def rungs() -> +List<Rung>:
  [Rung{1, 1n, 16777216, 33554432}, Rung{2, 2n, 33554432, 67108864}, Rung{4, 3n, 67108864, 134217728}, Rung{8, 4n, 134217728, 268435456}, Rung{16, 5n, 268435456, 536870912}, Rung{32, 6n, 536870912, 1073741824}]

def all_cap(rs: +List<Rung>, +t: U32, +T: U32) -> Bool:
  match rs:
    case Nil{}:
      True{}
    case Con{r, rest}:
      holds_cap(r, t, T) && all_cap(rest, t, T)

# Rounding takes everything up to t to T at most: a finite check, no search.
def capped(+t: U32, +T: U32) -> Bool:
  U32.is_le(crest(t, 16777216), T) && all_cap(rungs(), t, T)

def rung_past(+s: U32, +t: U32, +T: U32, +top: Under(s, 1073741824), no: M.No(U32.is_lt(s, 1073741824)), -r: U32) -> Rounds(s, r, T):
  Empty.absurd(Rounds(s, r, T), M.clash(Equal.trans(Bool, False{}, U32.is_lt(s, 1073741824), True{},
    Equal.sym(Bool, U32.is_lt(s, 1073741824), False{}, no), top)))

def rung6(b: Bool, +s: U32, +t: U32, +T: U32, +e: {U32.is_lt(s, 1073741824) == b : Bool}, +no: M.No(U32.is_lt(s, 536870912)), +le: Below(s, t),
  +top: Under(s, 1073741824), +ok: M.Yes(all_cap([Rung{32, 6n, 536870912, 1073741824}], t, T))) -> Rounds(s, M.rounded.go(2n, s, 32, b), T):
  match b:
    case True{}:
      near_in(32, 6n, 536870912, 1073741824, s, t, T, {==},
        M.left(holds_cap(Rung{32, 6n, 536870912, 1073741824}, t, T), all_cap([], t, T), ok), le, e, no)
    case False{}:
      rung_past(s, t, T, top, e, M.rounded.go(1n, s, 64, U32.is_lt(s, 2147483648)))

def rung5(b: Bool, +s: U32, +t: U32, +T: U32, +e: {U32.is_lt(s, 536870912) == b : Bool}, +no: M.No(U32.is_lt(s, 268435456)), +le: Below(s, t),
  +top: Under(s, 1073741824), +ok: M.Yes(all_cap([Rung{16, 5n, 268435456, 536870912}, Rung{32, 6n, 536870912, 1073741824}], t, T))) -> Rounds(s, M.rounded.go(3n, s, 16, b), T):
  match b:
    case True{}:
      near_in(16, 5n, 268435456, 536870912, s, t, T, {==},
        M.left(holds_cap(Rung{16, 5n, 268435456, 536870912}, t, T), all_cap([Rung{32, 6n, 536870912, 1073741824}], t, T), ok), le, e, no)
    case False{}:
      rung6(U32.is_lt(s, 1073741824), s, t, T, {==}, e, le, top,
        M.right(holds_cap(Rung{16, 5n, 268435456, 536870912}, t, T), all_cap([Rung{32, 6n, 536870912, 1073741824}], t, T), ok))

def rung4(b: Bool, +s: U32, +t: U32, +T: U32, +e: {U32.is_lt(s, 268435456) == b : Bool}, +no: M.No(U32.is_lt(s, 134217728)), +le: Below(s, t),
  +top: Under(s, 1073741824), +ok: M.Yes(all_cap([Rung{8, 4n, 134217728, 268435456}, Rung{16, 5n, 268435456, 536870912}, Rung{32, 6n, 536870912, 1073741824}], t, T))) -> Rounds(s, M.rounded.go(4n, s, 8, b), T):
  match b:
    case True{}:
      near_in(8, 4n, 134217728, 268435456, s, t, T, {==},
        M.left(holds_cap(Rung{8, 4n, 134217728, 268435456}, t, T), all_cap([Rung{16, 5n, 268435456, 536870912}, Rung{32, 6n, 536870912, 1073741824}], t, T), ok), le, e, no)
    case False{}:
      rung5(U32.is_lt(s, 536870912), s, t, T, {==}, e, le, top,
        M.right(holds_cap(Rung{8, 4n, 134217728, 268435456}, t, T), all_cap([Rung{16, 5n, 268435456, 536870912}, Rung{32, 6n, 536870912, 1073741824}], t, T), ok))

def rung3(b: Bool, +s: U32, +t: U32, +T: U32, +e: {U32.is_lt(s, 134217728) == b : Bool}, +no: M.No(U32.is_lt(s, 67108864)), +le: Below(s, t),
  +top: Under(s, 1073741824), +ok: M.Yes(all_cap([Rung{4, 3n, 67108864, 134217728}, Rung{8, 4n, 134217728, 268435456}, Rung{16, 5n, 268435456, 536870912}, Rung{32, 6n, 536870912, 1073741824}], t, T))) -> Rounds(s, M.rounded.go(5n, s, 4, b), T):
  match b:
    case True{}:
      near_in(4, 3n, 67108864, 134217728, s, t, T, {==},
        M.left(holds_cap(Rung{4, 3n, 67108864, 134217728}, t, T), all_cap([Rung{8, 4n, 134217728, 268435456}, Rung{16, 5n, 268435456, 536870912}, Rung{32, 6n, 536870912, 1073741824}], t, T), ok), le, e, no)
    case False{}:
      rung4(U32.is_lt(s, 268435456), s, t, T, {==}, e, le, top,
        M.right(holds_cap(Rung{4, 3n, 67108864, 134217728}, t, T), all_cap([Rung{8, 4n, 134217728, 268435456}, Rung{16, 5n, 268435456, 536870912}, Rung{32, 6n, 536870912, 1073741824}], t, T), ok))

def rung2(b: Bool, +s: U32, +t: U32, +T: U32, +e: {U32.is_lt(s, 67108864) == b : Bool}, +no: M.No(U32.is_lt(s, 33554432)), +le: Below(s, t),
  +top: Under(s, 1073741824), +ok: M.Yes(all_cap([Rung{2, 2n, 33554432, 67108864}, Rung{4, 3n, 67108864, 134217728}, Rung{8, 4n, 134217728, 268435456}, Rung{16, 5n, 268435456, 536870912}, Rung{32, 6n, 536870912, 1073741824}], t, T))) -> Rounds(s, M.rounded.go(6n, s, 2, b), T):
  match b:
    case True{}:
      near_in(2, 2n, 33554432, 67108864, s, t, T, {==},
        M.left(holds_cap(Rung{2, 2n, 33554432, 67108864}, t, T), all_cap([Rung{4, 3n, 67108864, 134217728}, Rung{8, 4n, 134217728, 268435456}, Rung{16, 5n, 268435456, 536870912}, Rung{32, 6n, 536870912, 1073741824}], t, T), ok), le, e, no)
    case False{}:
      rung3(U32.is_lt(s, 134217728), s, t, T, {==}, e, le, top,
        M.right(holds_cap(Rung{2, 2n, 33554432, 67108864}, t, T), all_cap([Rung{4, 3n, 67108864, 134217728}, Rung{8, 4n, 134217728, 268435456}, Rung{16, 5n, 268435456, 536870912}, Rung{32, 6n, 536870912, 1073741824}], t, T), ok))

def rung1(b: Bool, +s: U32, +t: U32, +T: U32, +e: {U32.is_lt(s, 33554432) == b : Bool}, +no: M.No(U32.is_lt(s, 16777216)), +le: Below(s, t),
  +top: Under(s, 1073741824), +ok: M.Yes(all_cap([Rung{1, 1n, 16777216, 33554432}, Rung{2, 2n, 33554432, 67108864}, Rung{4, 3n, 67108864, 134217728}, Rung{8, 4n, 134217728, 268435456}, Rung{16, 5n, 268435456, 536870912}, Rung{32, 6n, 536870912, 1073741824}], t, T))) -> Rounds(s, M.rounded.go(7n, s, 1, b), T):
  match b:
    case True{}:
      near_in(1, 1n, 16777216, 33554432, s, t, T, {==},
        M.left(holds_cap(Rung{1, 1n, 16777216, 33554432}, t, T), all_cap([Rung{2, 2n, 33554432, 67108864}, Rung{4, 3n, 67108864, 134217728}, Rung{8, 4n, 134217728, 268435456}, Rung{16, 5n, 268435456, 536870912}, Rung{32, 6n, 536870912, 1073741824}], t, T), ok), le, e, no)
    case False{}:
      rung2(U32.is_lt(s, 67108864), s, t, T, {==}, e, le, top,
        M.right(holds_cap(Rung{1, 1n, 16777216, 33554432}, t, T), all_cap([Rung{2, 2n, 33554432, 67108864}, Rung{4, 3n, 67108864, 134217728}, Rung{8, 4n, 134217728, 268435456}, Rung{16, 5n, 268435456, 536870912}, Rung{32, 6n, 536870912, 1073741824}], t, T), ok))

def rung0(b: Bool, +s: U32, +t: U32, +T: U32, +e: {U32.is_lt(s, 16777216) == b : Bool}, +le: Below(s, t),
  +top: Under(s, 1073741824), +ok: M.Yes(capped(t, T))) -> Rounds(s, M.rounded.if(s, b), T):
  match b:
    case True{}:
      (A.le_add_r(val(s), val(32)), A.le_trans(val(s), val(crest(t, 16777216)), val(T),
        le_val(s, crest(t, 16777216), under_crest.if(U32.is_le(t, (16777216 - 1 : U32)), s, t, 16777216, le, e)),
        le_val(crest(t, 16777216), T, M.left(U32.is_le(crest(t, 16777216), T), all_cap(rungs(), t, T), ok))))
    case False{}:
      rung1(U32.is_lt(s, 33554432), s, t, T, {==}, e, le, top, M.right(U32.is_le(crest(t, 16777216), T), all_cap(rungs(), t, T), ok))

def rounds(+s: U32, +t: U32, +T: U32, +le: Below(s, t), +top: Under(s, 1073741824), +ok: M.Yes(capped(t, T))) ->
    Rounds(s, M.rounded(s), T):
  rung0(U32.is_lt(s, 16777216), s, t, T, {==}, le, top, ok)

# One craft tick takes everything up to lim(1 + r) to lim(r) at most.
def climb_ok(xs: +List<U32>, +low: U32) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{+x, rest}:
      capped((x + 13421773 : U32), low) && climb_ok(rest, x)

# lim(r) for r = 1, .. 39: the most progress a smelter can have if it still
# needs r full ticks before the tick that finishes its craft. lim(0) is
# 536870911, just short of a whole craft.
def lims() -> +List<U32>:
  [523448928, 510027168, 496605408, 483183648, 469761888, 456340128, 442918368,
    429496608, 416074848, 402653088, 389231328, 375809568, 362387808, 348966048, 335544288,
    322122528, 308700768, 295279008, 281857248, 268435488, 255013712, 241591936, 228170160,
    214748384, 201326608, 187904832, 174483056, 161061280, 147639504, 134217728, 120795952,
    107374176, 93952400, 80530624, 67108852, 53687080, 40265308, 26843534, 13421760]

def wrap_step() -> {capped((536870911 + 13421773 : U32), 550292672) == True{} : Bool}:
  {==}

# ---- The craft clock ----

def lt_ord(c: Cmp, +x: Nat, +y: Nat, h: Ord(c, x, y), e: Le(1n+x, y)) -> M.Yes(Cmp.is_lt(c)):
  match c:
    case LT{}:
      {==}
    case EQ{}:
      (p, +q) = h
      Empty.absurd(M.Yes(False{}), apart(y, x, e, q))
    case GT{}:
      Empty.absurd(M.Yes(False{}), apart(y, x, e, A.le_trans(y, 1n+y, x, A.le_succ(y), h)))

def val_lt(+a: U32, +b: U32, e: Le(1n+val(a), val(b))) -> Under(a, b):
  lt_ord(U32.cmp(a, b), val(a), val(b), u32_ord(a, b), e)

# The entry r places in, counting low as place 0.
def lim_at(r: Nat, +low: U32, xs: +List<U32>) -> U32:
  match r:
    case 0n:
      low
    case 1n+p:
      match xs:
        case Nil{}:
          low
        case Con{x, rest}:
          lim_at(p, x, rest)

def gain() -> U32:
  13421773

def sane(+x: U32) -> Bool:
  Bool.not(tall32(x)) && (U32.is_lt(x, M.one()) && U32.is_lt((x + 13421773 : U32), 1073741824))

# Every entry, one full tick later, is at most the entry before it.
def climbs(xs: +List<U32>, +low: U32) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{+x, rest}:
      sane(x) && (capped((x + 13421773 : U32), low) && climbs(rest, x))

def size_of(xs: +List<U32>) -> Nat:
  match xs:
    case Nil{}:
      0n
    case Con{x, rest}:
      1n+size_of(rest)

def lim(r: Nat) -> U32:
  lim_at(r, 536870911, lims())

def lims_climb() -> {climbs(lims(), 536870911) == True{} : Bool}:
  {==}

def Sane(x: U32) -> Data:
  M.Yes(sane(x))

def lim_sane(r: Nat, +low: U32, xs: +List<U32>, +l: Sane(low), +ok: M.Yes(climbs(xs, low))) -> Sane(lim_at(r, low, xs)):
  match r:
    case 0n:
      l
    case 1n+p:
      match xs:
        case Nil{}:
          l
        case Con{+x, +rest}:
          lim_sane(p, x, rest, M.left(sane(x), capped((x + 13421773 : U32), low) && climbs(rest, x), ok),
            M.right(capped((x + 13421773 : U32), low), climbs(rest, x),
              M.right(sane(x), capped((x + 13421773 : U32), low) && climbs(rest, x), ok)))

def lim_climb(r: Nat, +low: U32, xs: +List<U32>, +ok: M.Yes(climbs(xs, low)), +fit: Le(1n+r, size_of(xs))) ->
    M.Yes(capped((lim_at(1n+r, low, xs) + 13421773 : U32), lim_at(r, low, xs))):
  match r:
    case 0n:
      match xs:
        case Nil{}:
          Empty.absurd(M.Yes(capped((low + 13421773 : U32), low)), M.clash(fit))
        case Con{+x, +rest}:
          M.left(capped((x + 13421773 : U32), low), climbs(rest, x),
            M.right(sane(x), capped((x + 13421773 : U32), low) && climbs(rest, x), ok))
    case 1n++p:
      match xs:
        case Nil{}:
          Empty.absurd(M.Yes(capped((low + 13421773 : U32), low)), M.clash(fit))
        case Con{+x, +rest}:
          lim_climb(p, x, rest, M.right(capped((x + 13421773 : U32), low), climbs(rest, x),
            M.right(sane(x), capped((x + 13421773 : U32), low) && climbs(rest, x), ok)), fit)

# r more full ticks are needed before the one that finishes the craft.
def Ahead(+r: Nat, p: U32) -> Data:
  M.Both(Le(r, 39n), Below(p, lim(r)))

def stepped(p: U32) -> U32:
  M.rounded((p + 13421773 : U32))

def lower_le(+x: U32, +y: U32, b: Bool, e: {U32.is_lt(y, x) == b : Bool}) -> Below(M.pick(b, y, x), x):
  match b:
    case True{}:
      lt_le(y, x, e)
    case False{}:
      val_le(x, x, A.le_refl(val(x)))

def within_le(+x: U32) -> Below(M.within(x), x):
  lower_le(x, M.one(), U32.is_lt(M.one(), x), {==})

def sane_lim(+r: Nat) -> Sane(lim(r)):
  lim_sane(r, 536870911, lims(), {==}, lims_climb())

def sane1(+x: U32, +s: Sane(x)) -> M.No(tall32(x)):
  not_no(tall32(x), M.left(Bool.not(tall32(x)), U32.is_lt(x, M.one()) && U32.is_lt((x + 13421773 : U32), 1073741824), s))

def sane2(+x: U32, +s: Sane(x)) -> Under(x, M.one()):
  M.left(U32.is_lt(x, M.one()), U32.is_lt((x + 13421773 : U32), 1073741824),
    M.right(Bool.not(tall32(x)), U32.is_lt(x, M.one()) && U32.is_lt((x + 13421773 : U32), 1073741824), s))

def sane3(+x: U32, +s: Sane(x)) -> Under((x + 13421773 : U32), 1073741824):
  M.right(U32.is_lt(x, M.one()), U32.is_lt((x + 13421773 : U32), 1073741824),
    M.right(Bool.not(tall32(x)), U32.is_lt(x, M.one()) && U32.is_lt((x + 13421773 : U32), 1073741824), s))

def lt_of(+a: U32, +b: U32, +c: U32, +x: Below(a, b), +y: Under(b, c)) -> Under(a, c):
  val_lt(a, c, A.le_trans(1n+val(a), 1n+val(b), val(c), le_val(a, b, x), lt_val(b, c, y)))

def lt_down(+x: U32, +y: U32, +e: Under(x, y)) -> Below(x, (y - 1 : U32)):
  under_crest.if(False{}, x, x, y, val_le(x, x, A.le_refl(val(x))), e)

def rounded_under(+q: U32, +y: U32, +T: U32, +qy: Below(q, y), +top: Under(q, 1073741824), +ok: M.Yes(capped(y, T))) -> Below(M.rounded(q), T):
  val_le(M.rounded(q), T, second(Le(val(q), Nat.add(val(M.rounded(q)), val(32))), Le(val(M.rounded(q)), val(T)),
    rounds(q, y, T, qy, top, ok)))

# The checker would unfold the value of a literal bit by bit, so constants enter
# these lemmas as variables.
def shift_le(+p: U32, +x: U32, +g: U32, +tx: M.No(tall32(x)), +tg: M.No(tall32(g)), +le: Below(p, x)) ->
    Below((p + g : U32), (x + g : U32)):
  val_le((p + g : U32), (x + g : U32),
    lin(Claim{V{0n}, V{1n}}, [Claim{V{0n}, Plus{V{2n}, V{4n}}}, Claim{Plus{V{3n}, V{4n}}, V{1n}}, Claim{V{2n}, V{3n}}],
      [val((p + g : U32)), val((x + g : U32)), val(p), val(x), val(g)],
      (add_most(p, g, small(p, x, le, tx), tg), (add_least(x, g, tx, tg), (le_val(p, x, le), Unit{}))), {==}))

def drop_le(+x: U32, +o: U32, +r: U32, +tr: M.No(tall32(r)), +to: M.No(tall32(o)), +big: Below(x, (r + o : U32)),
  +ge: M.No(U32.is_lt(x, o))) -> Below((x - o : U32), r):
  val_le((x - o : U32), r, lin(Claim{V{0n}, V{1n}},
    [Claim{Plus{V{0n}, V{2n}}, V{3n}}, Claim{V{3n}, V{4n}}, Claim{V{4n}, Plus{V{1n}, V{2n}}}],
    [val((x - o : U32)), val(r), val(o), val(x), val((r + o : U32))],
    (sub_val(x, o, nlt_val(x, o, ge)), (le_val(x, (r + o : U32), big), (add_most(r, o, tr, to), Unit{}))), {==}))

# Under a sane bound x, one full tick takes progress to at most T.
def tick_to(+p: U32, +x: U32, +T: U32, +s: Sane(x), +le: Below(p, x), +ok: M.Yes(capped((x + 13421773 : U32), T))) ->
    Below(stepped(p), T):
  +qy = shift_le(p, x, 13421773, sane1(x, s), {==}, le)
  +top = lt_of((p + 13421773 : U32), (x + 13421773 : U32), 1073741824, qy, sane3(x, s))
  rounded_under((p + 13421773 : U32), (x + 13421773 : U32), T, qy, top, ok)

def lt_false(+x: U32, +y: U32, +T: U32, +a: Below(x, T), +b: Under(T, y), e: M.No(U32.is_lt(x, y))) -> Empty:
  apart(val(y), val(T), lt_val(T, y, b),
    A.le_trans(val(y), val(x), val(T), nlt_val(x, y, e), le_val(x, T, a)))

# A tick that does not finish the craft.
def turn_on(r: Nat, +p: U32, +a: Ahead(r, p), +e: M.Yes(U32.is_lt(stepped(p), M.one()))) -> Ahead(A.pred(r), M.within(stepped(p))):
  match r:
    case 0n:
      ({==}, below_trans(M.within(stepped(p)), stepped(p), 536870911, within_le(stepped(p)),
        lt_down(stepped(p), M.one(), e)))
    case 1n++q:
      +le = second(Le(1n+q, 39n), Below(p, lim(1n+q)), a)
      +n = first(Le(1n+q, 39n), Below(p, lim(1n+q)), a)
      (A.le_trans(q, 1n+q, 39n, A.le_succ(q), n),
        below_trans(M.within(stepped(p)), stepped(p), lim(q), within_le(stepped(p)),
          tick_to(p, lim(1n+q), lim(q), sane_lim(1n+q), le, lim_climb(q, 536870911, lims(), lims_climb(), n))))

# The tick that finishes it: only at r = 0, and the next craft needs 39 first.
def turn_over(r: Nat, +p: U32, +a: Ahead(r, p), +e: M.No(U32.is_lt(stepped(p), M.one()))) ->
    M.Both({r == 0n : Nat}, Ahead(39n, M.within((stepped(p) - M.one() : U32)))):
  match r:
    case 0n:
      +le = second(Le(0n, 39n), Below(p, 536870911), a)
      +x = {stepped(p) : U32}
      +big = {tick_to(p, 536870911, 550292672, {==}, le, wrap_step()) : Below(x, 550292672)}
      ({==}, ({==}, below_trans(M.within((x - M.one() : U32)), (x - M.one() : U32), 13421760, within_le((x - M.one() : U32)),
        drop_le(x, M.one(), 13421760, {==}, {==}, big, e))))
    case 1n++q:
      +le = second(Le(1n+q, 39n), Below(p, lim(1n+q)), a)
      +n = first(Le(1n+q, 39n), Below(p, lim(1n+q)), a)
      Empty.absurd(M.Both({1n+q == 0n : Nat}, Ahead(39n, M.within((stepped(p) - M.one() : U32)))),
        lt_false(stepped(p), M.one(), lim(q),
          tick_to(p, lim(1n+q), lim(q), sane_lim(1n+q), le, lim_climb(q, 536870911, lims(), lims_climb(), n)),
          sane2(lim(q), sane_lim(q)), e))
# ---- When a craft ends ----

def to_32(+a: Nat, +b: Nat, +o: Nat, +h: Le(a, Nat.add(b, o)), +e: Le(o, 32n)) -> Le(a, Nat.add(b, 32n)):
  A.le_trans(a, Nat.add(b, o), Nat.add(b, 32n), h, A.add_le_add_l(b, o, 32n, e))

def least_32() -> Le(val(32), 32n):
  {==}

def round_least(+x: U32, +t: U32, +T: U32, +le: Below(x, t), +top: Under(x, 1073741824), +ok: M.Yes(capped(t, T))) ->
    Le(val(x), Nat.add(val(M.rounded(x)), 32n)):
  to_32(val(x), val(M.rounded(x)), val(32),
    first(Le(val(x), Nat.add(val(M.rounded(x)), val(32))), Le(val(M.rounded(x)), val(T)), rounds(x, t, T, le, top, ok)), least_32())

def round_loses(+x: U32, +top: Under(x, 1073741824)) -> Le(val(x), Nat.add(val(M.rounded(x)), 32n)):
  round_least(x, 1073741823, 1073741824, lt_down(x, 1073741824, top), top, {==})

# p + q stays below 2^30 for p up to 2^29 and q below it.
def sum_top(+a: U32, +b: U32, +h: U32, +k: U32, +t: U32, +th: M.No(tall32(h)), +tk: M.No(tall32(k)), +x: Below(a, h), +y: Below(b, k),
  +e: Under((h + k : U32), t)) -> Under((a + b : U32), t):
  lt_of((a + b : U32), (h + k : U32), t, val_le((a + b : U32), (h + k : U32),
    lin(Claim{V{0n}, V{1n}}, [Claim{V{0n}, Plus{V{2n}, V{3n}}}, Claim{Plus{V{4n}, V{5n}}, V{1n}}, Claim{V{2n}, V{4n}}, Claim{V{3n}, V{5n}}],
      [val((a + b : U32)), val((h + k : U32)), val(a), val(b), val(h), val(k)],
      (add_most(a, b, small(a, h, x, th), small(b, k, y, tk)), (add_least(h, k, th, tk), (le_val(a, h, x), (le_val(b, k, y), Unit{})))), {==})), e)

def push_top(+a: U32, +b: U32, +x: Below(a, M.one()), +y: Under(b, 536870912)) -> Under((a + b : U32), 1073741824):
  sum_top(a, b, 536870912, 536870911, 1073741824, {==}, {==}, x, lt_down(b, 536870912, y), {==})

# The craft ends in the coming tick.
def ends(+p: U32) -> Bool:
  Bool.not(U32.is_lt(stepped(p), M.one()))

# The clock n full-speed ticks later.
def wind(n: Nat, p: U32) -> U32:
  match n:
    case 0n:
      p
    case 1n+k:
      wind(k, pace(M.Float{}, p))

# xs says for each of the coming ticks whether a craft ends in it.
def Tape(xs: +List<Bool>, +p: U32) -> Data:
  match xs:
    case Nil{}:
      Unit
    case Con{b, r}:
      M.Both({ends(p) == b : Bool}, Tape(r, pace(M.Float{}, p)))

def waits(n: Nat, rest: +List<Bool>) -> +List<Bool>:
  match n:
    case 0n:
      rest
    case 1n+k:
      False{} <> waits(k, rest)

# k crafts of 40 ticks.
def crafts(k: Nat, rest: +List<Bool>) -> +List<Bool>:
  match k:
    case 0n:
      rest
    case 1n+j:
      waits(39n, True{} <> crafts(j, rest))

# A craft that takes 41 ticks, then k of 40.
def late(k: Nat) -> +List<Bool>:
  waits(40n, True{} <> crafts(k, Nil{}))

def is_not(b: Bool, c: Bool, e: {b == c : Bool}) -> {Bool.not(b) == Bool.not(c) : Bool}:
  Equal.cong(Bool, Bool, x => Bool.not(x), b, c, e)

def within_same(+x: U32, b: Bool, +e: {U32.is_lt(M.one(), x) == b : Bool}, +le: Below(x, M.one())) -> {M.pick(b, M.one(), x) == x : U32}:
  match b:
    case True{}:
      Empty.absurd({M.one() == x : U32}, apart(val(x), val(M.one()), lt_val(M.one(), x, e), le_val(x, M.one(), le)))
    case False{}:
      {==}

# What a tick that ends no craft, and one that ends one, make of the clock.
def pace_on(+p: U32, +e: M.Yes(U32.is_lt(stepped(p), M.one()))) -> {pace(M.Float{}, p) == M.within(stepped(p)) : U32}:
  Equal.cong(Bool, U32, b => M.within(M.pick(b, stepped(p), (stepped(p) - M.one() : U32))), U32.is_lt(stepped(p), M.one()), True{}, e)

def pace_over(+p: U32, +e: M.No(U32.is_lt(stepped(p), M.one()))) -> {pace(M.Float{}, p) == M.within((stepped(p) - M.one() : U32)) : U32}:
  Equal.cong(Bool, U32, b => M.within(M.pick(b, stepped(p), (stepped(p) - M.one() : U32))), U32.is_lt(stepped(p), M.one()), False{}, e)

# A tick gains at least step(), 32 less than the game's 13421773.
def full_step() -> U32:
  13421773

def least_step() -> U32:
  13421741

def gain_less(+g: U32, +w: U32, +h: U32, +e: {(g + w : U32) == h : U32}, +tg: M.No(tall32(g)), +tw: M.No(tall32(w))) -> Le(Nat.add(val(g), val(w)), val(h)):
  %e : Le(Nat.add(val(g), val(w)), val(_))
  add_least(g, w, tg, tw)

def most_32() -> Le(32n, val(32)):
  {==}

def rises(+p: U32, +g: Nat, +w: Nat, +h: U32, +le: Below(p, M.one()), +hs: Under(h, 536870912), +tp: M.No(tall32(p)), +th: M.No(tall32(h)),
  +a: Le(Nat.add(g, w), val(h)), +c: Le(32n, w)) -> Le(Nat.add(val(p), g), val(M.rounded((p + h : U32)))):
  lin(Claim{Plus{V{0n}, V{1n}}, V{5n}},
    [Claim{Plus{V{1n}, V{2n}}, V{3n}}, Claim{K{32n}, V{2n}}, Claim{Plus{V{0n}, V{3n}}, V{4n}}, Claim{V{4n}, Plus{V{5n}, K{32n}}}],
    [val(p), g, w, val(h), val((p + h : U32)), val(M.rounded((p + h : U32)))],
    (a, (c, (add_least(p, h, tp, th), (round_loses((p + h : U32), push_top(p, h, le, hs)), Unit{})))), {==})

def step_room() -> Le(Nat.add(val(least_step()), val(32)), val(full_step())):
  gain_less(least_step(), 32, full_step(), {==}, {==}, {==})

def stepped_full(+p: U32) -> {M.rounded((p + full_step() : U32)) == stepped(p) : U32}:
  {==}

def climbs_by(+p: U32, +g: Nat, +w: Nat, +le: Below(p, M.one()), +a: Le(Nat.add(g, w), val(full_step())), +c: Le(32n, w)) ->
    Le(Nat.add(val(p), g), val(stepped(p))):
  %stepped_full(p) : Le(Nat.add(val(p), g), val(_))
  rises(p, g, w, full_step(), le, {==}, small(p, M.one(), le, {==}), {==}, a, c)

# The clock starts a craft once the ticks of xs are over.
def Lands(xs: +List<Bool>, +p: U32) -> Data:
  match xs:
    case Nil{}:
      Ahead(39n, p)
    case Con{b, r}:
      M.Both({ends(p) == b : Bool}, Lands(r, pace(M.Float{}, p)))

# o: a whole craft, f: a tick's step. g: what a tick gains at least. z: what 40 ticks may miss of a whole craft.
# The craft ends in 1 + r ticks at the latest, with c - z to spare.
def Due(+o: Nat, +g: Nat, +z: Nat, +r: Nat, +c: Nat, +p: U32) -> Data:
  Le(Nat.add(o, c), Nat.add(z, Nat.add(val(p), Nat.mul(1n+r, g))))

def Links(+o: Nat, +f: Nat) -> Data:
  M.Both({o == val(M.one()) : Nat}, {f == val(full_step()) : Nat})

# What is used of the two numbers g and z.
def Gauge(+o: Nat, +f: Nat, +g: Nat, +z: Nat, +w: Nat, +m: Nat) -> Data:
  M.Both(Links(o, f), M.Both(Le(Nat.add(g, w), f), M.Both(Le(32n, w), M.Both(Le(o, Nat.add(z, Nat.mul(40n, g))),
    M.Both(Le(g, o), Le(Nat.mul(1n+m, z), g))))))

def sane_below(+x: U32, +s: Sane(x)) -> Below(x, M.one()):
  lt_le(x, M.one(), M.left(U32.is_lt(x, M.one()), U32.is_lt((x + 13421773 : U32), 1073741824),
    M.right(Bool.not(tall32(x)), U32.is_lt(x, M.one()) && U32.is_lt((x + 13421773 : U32), 1073741824), s)))

def rises_by(+p: U32, +o: Nat, +f: Nat, +g: Nat, +w: Nat, +le: Below(p, M.one()), k: Links(o, f), +a: Le(Nat.add(g, w), f), +c: Le(32n, w)) ->
    Le(Nat.add(val(p), g), val(stepped(p))):
  (k1, k2) = k
  climbs_by(p, g, w, le, (%k2 : Le(Nat.add(g, w), _)
    a), c)

def one_under(+o: Nat, +f: Nat, +x: Nat, k: Links(o, f), h: Le(o, x)) -> Le(val(M.one()), x):
  (k1, k2) = k
  %k1 : Le(_, x)
  h

def sum_under(+o: Nat, +f: Nat, +d: Nat, +x: Nat, k: Links(o, f), h: Le(Nat.add(o, d), x)) -> Le(Nat.add(val(M.one()), d), x):
  (k1, k2) = k
  %k1 : Le(Nat.add(_, d), x)
  h

def top_one(+o: Nat, +f: Nat, +d: Nat, k: Links(o, f), h: Le(d, o)) -> Le(d, val(M.one())):
  (k1, k2) = k
  %k1 : Le(d, _)
  h

def low_one(+r: Nat, +p: U32, a: Ahead(r, p)) -> Below(p, M.one()):
  (n, b) = a
  below_trans(p, lim(r), M.one(), b, sane_below(lim(r), sane_lim(r)))

def on_ends(+r: Nat, +p: U32, +a: Ahead(1n+r, p), b: Bool, e: {U32.is_lt(stepped(p), M.one()) == b : Bool}) -> M.Yes(b):
  match b:
    case True{}:
      {==}
    case False{}:
      Empty.absurd(M.Yes(False{}), A.succ_zero(r, first({1n+r == 0n : Nat}, Ahead(39n, M.within((stepped(p) - M.one() : U32))), turn_over(1n+r, p, a, e))))

def steady_value(+p: U32, +e: M.Yes(U32.is_lt(stepped(p), M.one()))) -> {pace(M.Float{}, p) == stepped(p) : U32}:
  Equal.trans(U32, pace(M.Float{}, p), M.within(stepped(p)), stepped(p), pace_on(p, e),
    within_same(stepped(p), U32.is_lt(M.one(), stepped(p)), {==}, lt_le(stepped(p), M.one(), e)))

def due_less(+o: Nat, +c: Nat, +z: Nat, +p: Nat, +x: Nat, +k: Nat, +g: Nat, +d: Le(Nat.add(o, c), Nat.add(z, Nat.add(p, Nat.add(g, k)))), +up: Le(Nat.add(p, g), x)) ->
    Le(Nat.add(o, c), Nat.add(z, Nat.add(x, k))):
  lin(Claim{Plus{V{0n}, V{1n}}, Plus{V{2n}, Plus{V{4n}, V{5n}}}}, [Claim{Plus{V{0n}, V{1n}}, Plus{V{2n}, Plus{V{3n}, Plus{V{6n}, V{5n}}}}}, Claim{Plus{V{3n}, V{6n}}, V{4n}}],
    [o, c, z, p, x, k, g], (d, (up, Unit{})), {==})

def on_ahead(+r: Nat, +p: U32, +a: Ahead(1n+r, p), +e: M.Yes(U32.is_lt(stepped(p), M.one()))) -> Ahead(r, pace(M.Float{}, p)):
  %Equal.sym(U32, pace(M.Float{}, p), M.within(stepped(p)), pace_on(p, e)) : Ahead(r, _)
  turn_on(1n+r, p, a, e)

def due_as(+o: Nat, +g: Nat, +z: Nat, +r: Nat, +c: Nat, +x: U32, +y: U32, +e: {y == x : U32}, +d: Due(o, g, z, r, c, x)) -> Due(o, g, z, r, c, y):
  %Equal.sym(U32, y, x, e) : Due(o, g, z, r, c, _)
  d

def on_due(+o: Nat, +g: Nat, +z: Nat, +r: Nat, +c: Nat, +p: U32, +d: Due(o, g, z, 1n+r, c, p), +up: Le(Nat.add(val(p), g), val(stepped(p)))) ->
    Due(o, g, z, r, c, stepped(p)):
  due_less(o, c, z, val(p), val(stepped(p)), Nat.mul(1n+r, g), g, d, up)

# One tick on, no craft ends.
def goes_on(+o: Nat, +f: Nat, +g: Nat, +z: Nat, +w: Nat, +m: Nat, +r: Nat, +c: Nat, +p: U32, +u: Gauge(o, f, g, z, w, m), +a: Ahead(1n+r, p), +d: Due(o, g, z, 1n+r, c, p)) ->
    M.Both({ends(p) == False{} : Bool}, M.Both(Ahead(r, pace(M.Float{}, p)), Due(o, g, z, r, c, pace(M.Float{}, p)))):
  (+u0, +v1) = u
  (+u1, +u2) = v1
  (+u3, +u4) = u2
  +e = {on_ends(r, p, a, U32.is_lt(stepped(p), M.one()), {==}) : M.Yes(U32.is_lt(stepped(p), M.one()))}
  (is_not(U32.is_lt(stepped(p), M.one()), True{}, e), (on_ahead(r, p, a, e),
    due_as(o, g, z, r, c, stepped(p), pace(M.Float{}, p), steady_value(p, e),
      on_due(o, g, z, r, c, p, d, rises_by(p, o, f, g, w, low_one(1n+r, p, a), u0, u1, u3)))))

def must_end(+o: Nat, +g: Nat, +z: Nat, +d: Nat, +p: Nat, +x: Nat, +up: Le(Nat.add(p, g), x), +du: Le(Nat.add(o, Nat.add(z, d)), Nat.add(z, Nat.add(p, Nat.add(g, 0n))))) ->
    Le(Nat.add(o, d), x):
  lin(Claim{Plus{V{0n}, V{1n}}, V{5n}}, [Claim{Plus{V{0n}, Plus{V{2n}, V{1n}}}, Plus{V{2n}, Plus{V{3n}, Plus{V{4n}, K{0n}}}}}, Claim{Plus{V{3n}, V{4n}}, V{5n}}],
    [o, d, z, p, g, x], (du, (up, Unit{})), {==})

def drop_d(+o: Nat, +d: Nat, +x: Nat, +h: Le(Nat.add(o, d), x)) -> Le(o, x):
  lin(Claim{V{0n}, V{2n}}, [Claim{Plus{V{0n}, V{1n}}, V{2n}}], [o, d, x], (h, Unit{}), {==})

def past_one(+x: U32, +i: U32, +h: Le(val(i), val(x)), b: Bool, +e: {U32.is_lt(x, i) == b : Bool}) -> M.No(b):
  match b:
    case True{}:
      Empty.absurd(M.No(True{}), apart(val(i), val(x), lt_val(x, i, e), h))
    case False{}:
      {==}

def spare_of(+x: U32, +i: U32, +d: Nat, +h: Le(Nat.add(val(i), d), val(x))) -> Le(d, val((x - i : U32))):
  lin(Claim{V{1n}, V{3n}}, [Claim{Plus{V{0n}, V{1n}}, V{2n}}, Claim{V{2n}, Plus{V{3n}, V{0n}}}], [val(i), d, val(x), val((x - i : U32))],
    (h, (sub_keeps(x, i), Unit{})), {==})

def cap_least(+o: U32, +x: U32, +n: Nat, b: Bool, +a: Le(n, val(x)), +c: Le(n, val(o))) -> Le(n, val(M.pick(b, o, x))):
  match b:
    case True{}:
      c
    case False{}:
      a

def due_next(+o: Nat, +d: Nat, +z: Nat, +x: Nat, +k: Nat, +a: Le(o, Nat.add(z, k)), +v: Le(d, x)) -> Le(Nat.add(o, d), Nat.add(z, Nat.add(x, k))):
  lin(Claim{Plus{V{0n}, V{1n}}, Plus{V{2n}, Plus{V{3n}, V{4n}}}}, [Claim{V{0n}, Plus{V{2n}, V{4n}}}, Claim{V{1n}, V{3n}}], [o, d, z, x, k], (a, (v, Unit{})), {==})

# The tick that ends a craft, and what it leaves for the next one.
def comes_round(+o: Nat, +f: Nat, +g: Nat, +z: Nat, +w: Nat, +m: Nat, +d: Nat, +p: U32, +u: Gauge(o, f, g, z, w, m), +a: Ahead(0n, p), +du: Due(o, g, z, 0n, Nat.add(z, d), p), +top: Le(d, o)) ->
    M.Both({ends(p) == True{} : Bool}, M.Both(Ahead(39n, pace(M.Float{}, p)), Due(o, g, z, 39n, d, pace(M.Float{}, p)))):
  (+u0, +v1) = u
  (+u1, +u2) = v1
  (+u3, +u4) = u2
  (+u5, +u6) = u4
  +h = {must_end(o, g, z, d, val(p), val(stepped(p)), rises_by(p, o, f, g, w, low_one(0n, p, a), u0, u1, u3), du) : Le(Nat.add(o, d), val(stepped(p)))}
  +e = {past_one(stepped(p), M.one(), one_under(o, f, val(stepped(p)), u0, drop_d(o, d, val(stepped(p)), h)), U32.is_lt(stepped(p), M.one()), {==}) : M.No(U32.is_lt(stepped(p), M.one()))}
  +y = {(stepped(p) - M.one() : U32) : U32}
  +v = {cap_least(M.one(), y, d, U32.is_lt(M.one(), y), spare_of(stepped(p), M.one(), d, sum_under(o, f, d, val(stepped(p)), u0, h)), top_one(o, f, d, u0, top)) : Le(d, val(M.within(y)))}
  (is_not(U32.is_lt(stepped(p), M.one()), False{}, e),
    ((%Equal.sym(U32, pace(M.Float{}, p), M.within(y), pace_over(p, e)) : Ahead(39n, _)
      second({0n == 0n : Nat}, Ahead(39n, M.within(y)), turn_over(0n, p, a, e))),
     (%Equal.sym(U32, pace(M.Float{}, p), M.within(y), pace_over(p, e)) : Due(o, g, z, 39n, d, _)
      due_next(o, d, z, val(M.within(y)), Nat.mul(40n, g), u5, v))))

def Pick(b: Bool, A: Data, B: Data) -> Data:
  match b:
    case True{}:
      A
    case False{}:
      B

def OneOf(A: Data, B: Data) -> Data:
  +Sigma<Bool, b => Pick(b, A, B)>

# r ticks of waiting, whatever comes after.
def land_waits(r: Nat, +o: Nat, +f: Nat, +g: Nat, +z: Nat, +w: Nat, +m: Nat, +c: Nat, +p: U32, +rest: +List<Bool>, +u: Gauge(o, f, g, z, w, m), +a: Ahead(r, p), +d: Due(o, g, z, r, c, p),
  then: @+y:U32 -> @+b:Ahead(0n, y) -> @+e:Due(o, g, z, 0n, c, y) -> Lands(rest, y)) -> Lands(waits(r, rest), p):
  match r:
    case 0n:
      then(p, a, d)
    case 1n++q:
      +k = {goes_on(o, f, g, z, w, m, q, c, p, u, a, d) : M.Both({ends(p) == False{} : Bool}, M.Both(Ahead(q, pace(M.Float{}, p)), Due(o, g, z, q, c, pace(M.Float{}, p))))}
      +k2 = {second({ends(p) == False{} : Bool}, M.Both(Ahead(q, pace(M.Float{}, p)), Due(o, g, z, q, c, pace(M.Float{}, p))), k) : M.Both(Ahead(q, pace(M.Float{}, p)), Due(o, g, z, q, c, pace(M.Float{}, p)))}
      (first({ends(p) == False{} : Bool}, M.Both(Ahead(q, pace(M.Float{}, p)), Due(o, g, z, q, c, pace(M.Float{}, p))), k), land_waits(q, o, f, g, z, w, m, c, pace(M.Float{}, p), rest, u, first(Ahead(q, pace(M.Float{}, p)), Due(o, g, z, q, c, pace(M.Float{}, p)), k2), second(Ahead(q, pace(M.Float{}, p)), Due(o, g, z, q, c, pace(M.Float{}, p)), k2), then))

def OneOfTwo(xs: +List<Bool>, ys: +List<Bool>, +p: U32) -> Data:
  OneOf(Lands(xs, p), Lands(ys, p))

def one_later(+xs: +List<Bool>, +ys: +List<Bool>, +p: U32, +e: {ends(p) == False{} : Bool}, h: OneOfTwo(xs, ys, pace(M.Float{}, p))) -> OneOfTwo(False{} <> xs, False{} <> ys, p):
  (b, l) = h
  match b:
    case True{}:
      (True{}, (e, l))
    case False{}:
      (False{}, (e, l))

def land_either(r: Nat, +o: Nat, +f: Nat, +g: Nat, +z: Nat, +w: Nat, +m: Nat, +c: Nat, +p: U32, +xs: +List<Bool>, +ys: +List<Bool>, +u: Gauge(o, f, g, z, w, m), +a: Ahead(r, p), +d: Due(o, g, z, r, c, p),
  then: @+y:U32 -> @+b:Ahead(0n, y) -> @+e:Due(o, g, z, 0n, c, y) -> OneOfTwo(xs, ys, y)) -> OneOfTwo(waits(r, xs), waits(r, ys), p):
  match r:
    case 0n:
      then(p, a, d)
    case 1n++q:
      +k = {goes_on(o, f, g, z, w, m, q, c, p, u, a, d) : M.Both({ends(p) == False{} : Bool}, M.Both(Ahead(q, pace(M.Float{}, p)), Due(o, g, z, q, c, pace(M.Float{}, p))))}
      +k2 = {second({ends(p) == False{} : Bool}, M.Both(Ahead(q, pace(M.Float{}, p)), Due(o, g, z, q, c, pace(M.Float{}, p))), k) : M.Both(Ahead(q, pace(M.Float{}, p)), Due(o, g, z, q, c, pace(M.Float{}, p)))}
      one_later(waits(q, xs), waits(q, ys), p, first({ends(p) == False{} : Bool}, M.Both(Ahead(q, pace(M.Float{}, p)), Due(o, g, z, q, c, pace(M.Float{}, p))), k),
        land_either(q, o, f, g, z, w, m, c, pace(M.Float{}, p), xs, ys, u, first(Ahead(q, pace(M.Float{}, p)), Due(o, g, z, q, c, pace(M.Float{}, p)), k2), second(Ahead(q, pace(M.Float{}, p)), Due(o, g, z, q, c, pace(M.Float{}, p)), k2), then))

# ---- Crafts of 40 ticks, and one of 41 ----

def smaller(+z: Nat, +r: Nat, +g: Nat, +o: Nat, +h: Le(Nat.add(z, r), g), +k: Le(g, o)) -> Le(r, o):
  lin(Claim{V{1n}, V{3n}}, [Claim{Plus{V{0n}, V{1n}}, V{2n}}, Claim{V{2n}, V{3n}}], [z, r, g, o], (h, (k, Unit{})), {==})

def smaller_g(+z: Nat, +r: Nat, +g: Nat, +h: Le(Nat.add(z, r), g)) -> Le(r, g):
  lin(Claim{V{1n}, V{2n}}, [Claim{Plus{V{0n}, V{1n}}, V{2n}}], [z, r, g], (h, Unit{}), {==})

def gauge_top(+o: Nat, +f: Nat, +g: Nat, +z: Nat, +w: Nat, +m: Nat, +u: Gauge(o, f, g, z, w, m)) -> Le(g, o):
  (+u0, +v1) = u
  (+u1, +u2) = v1
  (+u3, +u4) = u2
  (+u5, +u6) = u4
  (+u7, +u8) = u6
  u7

def gauge_many(+o: Nat, +f: Nat, +g: Nat, +z: Nat, +w: Nat, +m: Nat, +u: Gauge(o, f, g, z, w, m)) -> Le(Nat.mul(1n+m, z), g):
  (+u0, +v1) = u
  (+u1, +u2) = v1
  (+u3, +u4) = u2
  (+u5, +u6) = u4
  (+u7, +u8) = u6
  u8

def gauge_whole(+o: Nat, +f: Nat, +g: Nat, +z: Nat, +w: Nat, +m: Nat, +u: Gauge(o, f, g, z, w, m)) -> Le(o, Nat.add(z, Nat.mul(40n, g))):
  (+u0, +v1) = u
  (+u1, +u2) = v1
  (+u3, +u4) = u2
  (+u5, +u6) = u4
  u5

# The end of a craft with j more to come, if the rest lands.
def craft_over(+o: Nat, +f: Nat, +g: Nat, +z: Nat, +w: Nat, +m: Nat, +i: Nat, +q: U32, +u: Gauge(o, f, g, z, w, m), +a: Ahead(0n, q), +d: Due(o, g, z, 0n, Nat.add(z, Nat.mul(i, z)), q), +le: Le(Nat.add(z, Nat.mul(i, z)), g),
  then: @+y:U32 -> @+b:Ahead(39n, y) -> @+e:Due(o, g, z, 39n, Nat.mul(i, z), y) -> Lands(crafts(i, Nil{}), y)) -> Lands(True{} <> crafts(i, Nil{}), q):
  +n = {pace(M.Float{}, q) : U32}
  +r = {comes_round(o, f, g, z, w, m, Nat.mul(i, z), q, u, a, d, smaller(z, Nat.mul(i, z), g, o, le, gauge_top(o, f, g, z, w, m, u))) : M.Both({ends(q) == True{} : Bool}, M.Both(Ahead(39n, n), Due(o, g, z, 39n, Nat.mul(i, z), n)))}
  +r2 = {second({ends(q) == True{} : Bool}, M.Both(Ahead(39n, n), Due(o, g, z, 39n, Nat.mul(i, z), n)), r) : M.Both(Ahead(39n, n), Due(o, g, z, 39n, Nat.mul(i, z), n))}
  (first({ends(q) == True{} : Bool}, M.Both(Ahead(39n, n), Due(o, g, z, 39n, Nat.mul(i, z), n)), r), then(n, first(Ahead(39n, n), Due(o, g, z, 39n, Nat.mul(i, z), n), r2), second(Ahead(39n, n), Due(o, g, z, 39n, Nat.mul(i, z), n), r2)))

# j crafts of 40 ticks while the clock is far enough ahead.
def land_crafts(j: Nat, +o: Nat, +f: Nat, +g: Nat, +z: Nat, +w: Nat, +m: Nat, +p: U32, +u: Gauge(o, f, g, z, w, m), +a: Ahead(39n, p), +d: Due(o, g, z, 39n, Nat.mul(j, z), p),
  +le: Le(Nat.mul(j, z), g)) -> Lands(crafts(j, Nil{}), p):
  match j:
    case 0n:
      a
    case 1n++i:
      land_waits(39n, o, f, g, z, w, m, Nat.add(z, Nat.mul(i, z)), p, True{} <> crafts(i, Nil{}), u, a, d,
        +q => +b => +e => craft_over(o, f, g, z, w, m, i, q, u, b, e, le,
          +y => +b2 => +e2 => land_crafts(i, o, f, g, z, w, m, y, u, b2, e2, smaller_g(z, Nat.mul(i, z), g, le))))

def start_due(+o: Nat, +z: Nat, +p: Nat, +k: Nat, +h: Le(o, Nat.add(z, k))) -> Le(Nat.add(o, 0n), Nat.add(z, Nat.add(p, k))):
  lin(Claim{Plus{V{0n}, K{0n}}, Plus{V{1n}, Plus{V{2n}, V{3n}}}}, [Claim{V{0n}, Plus{V{1n}, V{3n}}}], [o, z, p, k], (h, Unit{}), {==})

# After the extra tick of a late craft the clock is far ahead.
def late_due(+o: Nat, +z: Nat, +p: Nat, +g: Nat, +x: Nat, +c: Nat, +d: Le(Nat.add(o, 0n), Nat.add(z, Nat.add(p, Nat.add(g, 0n)))), +up: Le(Nat.add(p, g), x), +h: Le(c, g)) ->
    Le(Nat.add(o, c), Nat.add(z, Nat.add(x, Nat.add(g, 0n)))):
  lin(Claim{Plus{V{0n}, V{5n}}, Plus{V{1n}, Plus{V{4n}, Plus{V{3n}, K{0n}}}}},
    [Claim{Plus{V{0n}, K{0n}}, Plus{V{1n}, Plus{V{2n}, Plus{V{3n}, K{0n}}}}}, Claim{Plus{V{2n}, V{3n}}, V{4n}}, Claim{V{5n}, V{3n}}],
    [o, z, p, g, x, c], (d, (up, (h, Unit{}))), {==})

def slip(+o: Nat, +f: Nat, +g: Nat, +z: Nat, +w: Nat, +m: Nat, +q: U32, +u: Gauge(o, f, g, z, w, m), +a: Ahead(0n, q), +d: Due(o, g, z, 0n, 0n, q), +e: M.Yes(U32.is_lt(stepped(q), M.one()))) ->
    Lands(False{} <> (True{} <> crafts(m, Nil{})), q):
  (+u0, +v1) = u
  (+u1, +u2) = v1
  (+u3, +u4) = u2
  +c = {Nat.mul(m, z) : Nat}
  +s = {pace(M.Float{}, q) : U32}
  +n = {pace(M.Float{}, s) : U32}
  +many = {gauge_many(o, f, g, z, w, m, u) : Le(Nat.add(z, c), g)}
  +as = {(%Equal.sym(U32, s, M.within(stepped(q)), pace_on(q, e)) : Ahead(0n, _)
      turn_on(0n, q, a, e)) : Ahead(0n, s)}
  +ds = {(%Equal.sym(U32, s, stepped(q), steady_value(q, e)) : Due(o, g, z, 0n, Nat.add(z, c), _)
      late_due(o, z, val(q), g, val(stepped(q)), Nat.add(z, c), d, rises_by(q, o, f, g, w, low_one(0n, q, a), u0, u1, u3), many)) : Due(o, g, z, 0n, Nat.add(z, c), s)}
  +r = {comes_round(o, f, g, z, w, m, c, s, u, as, ds, smaller(z, c, g, o, many, gauge_top(o, f, g, z, w, m, u))) :
    M.Both({ends(s) == True{} : Bool}, M.Both(Ahead(39n, n), Due(o, g, z, 39n, c, n)))}
  +r2 = {second({ends(s) == True{} : Bool}, M.Both(Ahead(39n, n), Due(o, g, z, 39n, c, n)), r) : M.Both(Ahead(39n, n), Due(o, g, z, 39n, c, n))}
  (is_not(U32.is_lt(stepped(q), M.one()), True{}, e), (first({ends(s) == True{} : Bool}, M.Both(Ahead(39n, n), Due(o, g, z, 39n, c, n)), r),
    land_crafts(m, o, f, g, z, w, m, n, u, first(Ahead(39n, n), Due(o, g, z, 39n, c, n), r2), second(Ahead(39n, n), Due(o, g, z, 39n, c, n), r2), smaller_g(z, c, g, many))))

def on_time(+q: U32, +a: Ahead(0n, q), +e: M.No(U32.is_lt(stepped(q), M.one()))) -> Lands([True{}], q):
  (is_not(U32.is_lt(stepped(q), M.one()), False{}, e),
    (%Equal.sym(U32, pace(M.Float{}, q), M.within((stepped(q) - M.one() : U32)), pace_over(q, e)) : Ahead(39n, _)
      second({0n == 0n : Nat}, Ahead(39n, M.within((stepped(q) - M.one() : U32))), turn_over(0n, q, a, e))))

def last_tick(b: Bool, +o: Nat, +f: Nat, +g: Nat, +z: Nat, +w: Nat, +m: Nat, +q: U32, +u: Gauge(o, f, g, z, w, m), +a: Ahead(0n, q), +d: Due(o, g, z, 0n, 0n, q), +e: {U32.is_lt(stepped(q), M.one()) == b : Bool}) ->
    OneOfTwo([True{}], False{} <> (True{} <> crafts(m, Nil{})), q):
  match b:
    case True{}:
      (False{}, slip(o, f, g, z, w, m, q, u, a, d, e))
    case False{}:
      (True{}, on_time(q, a, e))

# A clock at the start of a craft of 1 + r ticks: it ends on time, or a tick late
# and then m crafts of 40 follow. After either the clock is at a start again.
def next_craft(+r: Nat, +o: Nat, +f: Nat, +g: Nat, +z: Nat, +w: Nat, +m: Nat, +p: U32, +u: Gauge(o, f, g, z, w, m), +a: Ahead(r, p), +d: Due(o, g, z, r, 0n, p)) ->
    OneOfTwo(waits(r, [True{}]), waits(r, False{} <> (True{} <> crafts(m, Nil{}))), p):
  land_either(r, o, f, g, z, w, m, 0n, p, [True{}], False{} <> (True{} <> crafts(m, Nil{})), u, a, d,
    +q => +b => +e => last_tick(U32.is_lt(stepped(q), M.one()), o, f, g, z, w, m, q, u, b, e, {==}))

def first_craft(+o: Nat, +f: Nat, +g: Nat, +z: Nat, +w: Nat, +m: Nat, +p: U32, +u: Gauge(o, f, g, z, w, m), +a: Ahead(39n, p)) ->
    OneOfTwo(waits(39n, [True{}]), waits(39n, False{} <> (True{} <> crafts(m, Nil{}))), p):
  next_craft(39n, o, f, g, z, w, m, p, u, a, start_due(o, z, val(p), Nat.mul(40n, g), gauge_whole(o, f, g, z, w, m, u)))

# ---- The numbers of the game's clock ----

def doubled(k: Nat, +a: U32) -> U32:
  match k:
    case 0n:
      a
    case 1n+j:
      doubled(j, (a + a : U32))

# No doubling on the way leaves 31 bits.
def roomy(k: Nat, +a: U32) -> Bool:
  match k:
    case 0n:
      True{}
    case 1n+j:
      Bool.not(tall32(a)) && roomy(j, (a + a : U32))

def pow2(k: Nat) -> Nat:
  match k:
    case 0n:
      1n
    case 1n+j:
      Nat.mul(2n, pow2(j))

def twice(+k: Nat, +n: Nat, +m: Nat, +x: Nat, +h: Le(Nat.mul(k, m), x), +t: Le(Nat.add(n, n), m)) -> Le(Nat.mul(Nat.mul(2n, k), n), x):
  +e = {Equal.trans(Nat, Nat.mul(Nat.mul(2n, k), n), Nat.mul(Nat.mul(k, 2n), n), Nat.mul(k, Nat.mul(2n, n)),
      Equal.cong(Nat, Nat, y => Nat.mul(y, n), Nat.mul(2n, k), Nat.mul(k, 2n), A.mul_comm(2n, k)), A.mul_assoc(k, 2n, n)) :
    {Nat.mul(Nat.mul(2n, k), n) == Nat.mul(k, Nat.mul(2n, n)) : Nat}}
  %Equal.sym(Nat, Nat.mul(Nat.mul(2n, k), n), Nat.mul(k, Nat.mul(2n, n)), e) : Le(_, x)
  A.le_trans(Nat.mul(k, Nat.mul(2n, n)), Nat.mul(k, m), x,
    A.mul_le_mul_l(k, Nat.mul(2n, n), m, lin(Claim{Times{2n, V{0n}}, V{1n}}, [Claim{Plus{V{0n}, V{0n}}, V{1n}}], [n, m], (t, Unit{}), {==})), h)

# 2^k times a, counted in words, is no more than the word a doubled k times.
def doubles_least(k: Nat, +a: U32, +ok: M.Yes(roomy(k, a))) -> Le(Nat.mul(pow2(k), val(a)), val(doubled(k, a))):
  match k:
    case 0n:
      lin(Claim{Plus{V{0n}, K{0n}}, V{0n}}, [], [val(a)], Unit{}, {==})
    case 1n++j:
      +t = {not_no(tall32(a), M.left(Bool.not(tall32(a)), roomy(j, (a + a : U32)), ok)) : M.No(tall32(a))}
      twice(pow2(j), val(a), val((a + a : U32)), val(doubled(j, (a + a : U32))),
        doubles_least(j, (a + a : U32), M.right(Bool.not(tall32(a)), roomy(j, (a + a : U32)), ok)), add_least(a, a, t, t))

def twice_most(+k: Nat, +n: Nat, +m: Nat, +x: Nat, +h: Le(x, Nat.mul(k, m)), +t: Le(m, Nat.add(n, n))) -> Le(x, Nat.mul(Nat.mul(2n, k), n)):
  +e = {Equal.trans(Nat, Nat.mul(Nat.mul(2n, k), n), Nat.mul(Nat.mul(k, 2n), n), Nat.mul(k, Nat.mul(2n, n)),
      Equal.cong(Nat, Nat, y => Nat.mul(y, n), Nat.mul(2n, k), Nat.mul(k, 2n), A.mul_comm(2n, k)), A.mul_assoc(k, 2n, n)) :
    {Nat.mul(Nat.mul(2n, k), n) == Nat.mul(k, Nat.mul(2n, n)) : Nat}}
  %Equal.sym(Nat, Nat.mul(Nat.mul(2n, k), n), Nat.mul(k, Nat.mul(2n, n)), e) : Le(x, _)
  A.le_trans(x, Nat.mul(k, m), Nat.mul(k, Nat.mul(2n, n)), h,
    A.mul_le_mul_l(k, m, Nat.mul(2n, n), lin(Claim{V{1n}, Times{2n, V{0n}}}, [Claim{V{1n}, Plus{V{0n}, V{0n}}}], [n, m], (t, Unit{}), {==})))

def doubles_most(k: Nat, +a: U32, +ok: M.Yes(roomy(k, a))) -> Le(val(doubled(k, a)), Nat.mul(pow2(k), val(a))):
  match k:
    case 0n:
      lin(Claim{V{0n}, Plus{V{0n}, K{0n}}}, [], [val(a)], Unit{}, {==})
    case 1n++j:
      +t = {not_no(tall32(a), M.left(Bool.not(tall32(a)), roomy(j, (a + a : U32)), ok)) : M.No(tall32(a))}
      twice_most(pow2(j), val(a), val((a + a : U32)), val(doubled(j, (a + a : U32))),
        doubles_most(j, (a + a : U32), M.right(Bool.not(tall32(a)), roomy(j, (a + a : U32)), ok)), add_most(a, a, t, t))

# 40 steps of g and z more are a whole craft: 40 = 8 + 32.
def whole_craft(+o: U32, +g: U32, +z: U32, +g8: U32, +g32: U32, +g40: U32, +e8: {doubled(3n, g) == g8 : U32}, +e32: {doubled(5n, g) == g32 : U32}, +e40: {(g8 + g32 : U32) == g40 : U32},
  +eo: {(z + g40 : U32) == o : U32}, +r3: M.Yes(roomy(3n, g)), +r5: M.Yes(roomy(5n, g)), +t8: M.No(tall32(g8)), +t32: M.No(tall32(g32)), +tz: M.No(tall32(z)), +t40: M.No(tall32(g40))) ->
    Le(val(o), Nat.add(val(z), Nat.mul(40n, val(g)))):
  +a8 = {(%e8 : Le(val(_), Nat.mul(8n, val(g)))
      doubles_most(3n, g, r3)) : Le(val(g8), Nat.mul(8n, val(g)))}
  +a32 = {(%e32 : Le(val(_), Nat.mul(32n, val(g)))
      doubles_most(5n, g, r5)) : Le(val(g32), Nat.mul(32n, val(g)))}
  +a40 = {(%e40 : Le(val(_), Nat.add(val(g8), val(g32)))
      add_most(g8, g32, t8, t32)) : Le(val(g40), Nat.add(val(g8), val(g32)))}
  +ao = {(%eo : Le(val(_), Nat.add(val(z), val(g40)))
      add_most(z, g40, tz, t40)) : Le(val(o), Nat.add(val(z), val(g40)))}
  lin(Claim{V{0n}, Plus{V{1n}, Times{40n, V{2n}}}}, [Claim{V{0n}, Plus{V{1n}, V{5n}}}, Claim{V{5n}, Plus{V{3n}, V{4n}}}, Claim{V{3n}, Times{8n, V{2n}}}, Claim{V{4n}, Times{32n, V{2n}}}],
    [val(o), val(z), val(g), val(g8), val(g32), val(g40)], (ao, (a40, (a8, (a32, Unit{})))), {==})

# 1024 crafts can run on time after a late one.
def many_crafts(+m: Nat, +z: U32, +g: U32, +zk: U32, +le: Le(1n+m, pow2(10n)), +e: {doubled(10n, z) == zk : U32}, +r: M.Yes(roomy(10n, z)), +b: Below(zk, g)) ->
    Le(Nat.mul(1n+m, val(z)), val(g)):
  A.le_trans(Nat.mul(1n+m, val(z)), Nat.mul(pow2(10n), val(z)), val(g), A.mul_le_mul(1n+m, pow2(10n), val(z), val(z), le, A.le_refl(val(z))),
    A.le_trans(Nat.mul(pow2(10n), val(z)), val(zk), val(g), (%e : Le(Nat.mul(pow2(10n), val(z)), val(_))
      doubles_least(10n, z, r)), le_val(zk, g, b)))

def gauge(+m: Nat, +le: Le(1n+m, pow2(10n))) -> Gauge(val(M.one()), val(full_step()), val(least_step()), val(1272), val(32), m):
  (({==}, {==}), (step_room(), (most_32(), (whole_craft(M.one(), least_step(), 1272, 107373928, 429495712, 536869640, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}),
    (le_val(least_step(), M.one(), {==}), many_crafts(m, 1272, least_step(), 1302528, le, {==}, {==}, {==}))))))

def waits_late(n: Nat, +rest: +List<Bool>) -> {waits(n, False{} <> rest) == waits(1n+n, rest) : +List<Bool>}:
  match n:
    case 0n:
      {==}
    case 1n+k:
      Equal.cong(+List<Bool>, +List<Bool>, x => False{} <> x, waits(k, False{} <> rest), waits(1n+k, rest), waits_late(k, rest))

# A clock at the start of a craft: the craft takes 40 ticks, or it takes 41 and
# then m crafts of 40 follow (m < 1024). After either it is at a start again.
law on_time_or_late:
  for +m: Nat
  for +le: Le(1n+m, pow2(10n))
  for +p: U32
  for +a: Ahead(39n, p)
  OneOfTwo(crafts(1n, Nil{}), late(m), p)

def on_time_or_late(m, le, p, a):
  %waits_late(39n, True{} <> crafts(m, Nil{})) : OneOfTwo(crafts(1n, Nil{}), _, p)
  first_craft(val(M.one()), val(full_step()), val(least_step()), val(1272), val(32), m, p, gauge(m, le), a)

# ---- A quick condition, for any machine ----
#
# A tick reads a craft clock for one thing only: does the craft end now? So a
# late craft is all that Float adds to a print, and it comes with more than a
# thousand crafts on time after it. The check below follows a print through one
# craft on time and through one late craft, from each of a list of states. If
# every tick is full work and both lead back into the list, no smelter ever
# waits (cover_tireless).
#
# Smelters start at different ticks, so the late craft reaches them one after
# the other. lags: how many ticks each one is behind the first.

# The flags of all smelters in one tick, or of one smelter in many.
type Row is Data:
  Row{bits: +List<Bool>}

type Cover<S: Data> is Data:
  Cover{lags: +List<Nat>, calm: Nat, states: +List<S>}

# A clock p that is q once the ticks of xs are over.
def Goes(xs: +List<Bool>, +p: U32, +q: U32) -> Data:
  match xs:
    case Nil{}:
      {p == q : U32}
    case Con{b, r}:
      M.Both({ends(p) == b : Bool}, Goes(r, pace(M.Float{}, p), q))

def joined_to(xs: +List<Bool>, +ys: +List<Bool>) -> +List<Bool>:
  match xs:
    case Nil{}:
      ys
    case Con{b, r}:
      b <> joined_to(r, ys)

def goes_as(ys: +List<Bool>, +p: U32, +q: U32, +r: U32, +e: {p == q : U32}, h: Goes(ys, q, r)) -> Goes(ys, p, r):
  %Equal.sym(U32, p, q, e) : Goes(ys, _, r)
  h

def goes_both(xs: +List<Bool>, +ys: +List<Bool>, +p: U32, +q: U32, +r: U32, h: Goes(xs, p, q), k: Goes(ys, q, r)) -> Goes(joined_to(xs, ys), p, r):
  match xs:
    case Nil{}:
      goes_as(ys, p, q, r, h, k)
    case Con{b, t}:
      (e, h1) = h
      (e, goes_both(t, ys, pace(M.Float{}, p), q, r, h1, k))

def through(xs: +List<Bool>, p: U32) -> U32:
  match xs:
    case Nil{}:
      p
    case Con{b, r}:
      through(r, pace(M.Float{}, p))

def lands_goes(xs: +List<Bool>, +p: U32, h: Lands(xs, p)) -> Goes(xs, p, through(xs, p)):
  match xs:
    case Nil{}:
      {==}
    case Con{b, r}:
      (e, h1) = h
      (e, lands_goes(r, pace(M.Float{}, p), h1))

def lands_ahead(xs: +List<Bool>, +p: U32, h: Lands(xs, p)) -> Ahead(39n, through(xs, p)):
  match xs:
    case Nil{}:
      h
    case Con{b, r}:
      (e, h1) = h
      lands_ahead(r, pace(M.Float{}, p), h1)

# The last e ticks before a craft starts, if the crafts before it took 40.
def past.go(e: Nat, c: Nat, acc: +List<Bool>) -> +List<Bool>:
  match e:
    case 0n:
      acc
    case 1n+f:
      match c:
        case 0n:
          past.go(f, 39n, True{} <> acc)
        case 1n+d:
          past.go(f, d, False{} <> acc)

def past(e: Nat) -> +List<Bool>:
  past.go(e, 0n, Nil{})

# What each smelter's clock does in the next ticks if the first one's does xs.
def rows(lags: +List<Nat>, +xs: +List<Bool>) -> +List<Row>:
  match lags:
    case Nil{}:
      Nil{}
    case Con{e, r}:
      Row{joined_to(past(e), xs)} <> rows(r, xs)

def RowsGo(rs: +List<Row>, vs: +List<U32>, +q: U32) -> Data:
  match rs vs:
    case Nil{} Nil{}:
      Unit
    case Con{Row{xs}, r} Con{v, s}:
      M.Both(Goes(xs, v, q), RowsGo(r, s, q))
    case _ _:
      Empty

def join_nil(xs: +List<Bool>) -> {joined_to(xs, Nil{}) == xs : +List<Bool>}:
  match xs:
    case Nil{}:
      {==}
    case Con{b, r}:
      Equal.cong(+List<Bool>, +List<Bool>, t => b <> t, joined_to(r, Nil{}), r, join_nil(r))

def goes_nil(+xs: +List<Bool>, +p: U32, +q: U32, h: Goes(joined_to(xs, Nil{}), p, q)) -> Goes(xs, p, q):
  %join_nil(xs) : Goes(_, p, q)
  h

def rows_on(lags: +List<Nat>, +xs: +List<Bool>, vs: +List<U32>, +p: U32, +q: U32, h: RowsGo(rows(lags, Nil{}), vs, p), +g: Goes(xs, p, q)) ->
    RowsGo(rows(lags, xs), vs, q):
  match lags vs:
    case Nil{} Nil{}:
      Unit{}
    case Nil{} Con{v, s}:
      Empty.absurd(RowsGo(Nil{}, v <> s, q), h)
    case Con{+e, r} Con{+v, s}:
      (h1, h2) = h
      (goes_both(past(e), xs, v, p, q, goes_nil(past(e), v, p, h1), g), rows_on(r, xs, s, p, q, h2, g))
    case Con{e, r} Nil{}:
      Empty.absurd(RowsGo(rows(e <> r, xs), Nil{}, q), h)

def paces(vs: +List<U32>) -> +List<U32>:
  match vs:
    case Nil{}:
      Nil{}
    case Con{v, r}:
      pace(M.Float{}, v) <> paces(r)

# Which crafts end in this tick.
def Flags(c: +List<Bool>, vs: +List<U32>) -> Data:
  match c vs:
    case Nil{} Nil{}:
      Unit
    case Con{b, r} Con{v, s}:
      M.Both({ends(v) == b : Bool}, Flags(r, s))
    case _ _:
      Empty

# One tick's flags off every row; None if they differ.
def cons_row(ok: Bool, xs: +List<Bool>, rest: Maybe<&2, +List<Row>>) -> Maybe<&2, +List<Row>>:
  match ok rest:
    case True{} Some{rs}:
      Some{Row{xs} <> rs}
    case _ _:
      None{}

def peel(c: +List<Bool>, rs: +List<Row>) -> Maybe<&2, +List<Row>>:
  match c rs:
    case Nil{} Nil{}:
      Some{Nil{}}
    case Con{b, r} Con{Row{Con{x, xs}}, s}:
      cons_row(M.same_bool(b, x), xs, peel(r, s))
    case _ _:
      None{}

def same_bits(xs: +List<Bool>, ys: +List<Bool>) -> Bool:
  match xs ys:
    case Nil{} Nil{}:
      True{}
    case Con{x, r} Con{y, s}:
      M.same_bool(x, y) && same_bits(r, s)
    case _ _:
      False{}

def same_rows(xs: +List<Row>, ys: +List<Row>) -> Bool:
  match xs ys:
    case Nil{} Nil{}:
      True{}
    case Con{Row{x}, r} Con{Row{y}, s}:
      same_bits(x, y) && same_rows(r, s)
    case _ _:
      False{}

# The columns cs are what the rows say tick by tick, and `rest` is left over.
def fits_to(cs: +List<Row>, rs: Maybe<&2, +List<Row>>, +rest: +List<Row>) -> Bool:
  match cs rs:
    case Nil{} Some{r}:
      same_rows(r, rest)
    case Con{Row{c}, s} Some{r}:
      fits_to(s, peel(c, r), rest)
    case _ None{}:
      False{}

def bits_sound(xs: +List<Bool>, ys: +List<Bool>, +ok: M.Yes(same_bits(xs, ys))) -> {xs == ys : +List<Bool>}:
  match xs ys:
    case Nil{} Nil{}:
      {==}
    case Nil{} Con{y, s}:
      Empty.absurd({Nil{} == y <> s : +List<Bool>}, M.clash(ok))
    case Con{x, r} Nil{}:
      Empty.absurd({x <> r == Nil{} : +List<Bool>}, M.clash(ok))
    case Con{+x, +r} Con{+y, +s}:
      %M.bool_sound(x, y, M.left(M.same_bool(x, y), same_bits(r, s), ok)) : {x <> r == _ <> s : +List<Bool>}
      %bits_sound(r, s, M.right(M.same_bool(x, y), same_bits(r, s), ok)) : {x <> r == x <> _ : +List<Bool>}
      {==}

def rows_sound(xs: +List<Row>, ys: +List<Row>, +ok: M.Yes(same_rows(xs, ys))) -> {xs == ys : +List<Row>}:
  match xs ys:
    case Nil{} Nil{}:
      {==}
    case Nil{} Con{y, s}:
      Empty.absurd({Nil{} == y <> s : +List<Row>}, M.clash(ok))
    case Con{x, r} Nil{}:
      Empty.absurd({x <> r == Nil{} : +List<Row>}, M.clash(ok))
    case Con{Row{+x}, +r} Con{Row{+y}, +s}:
      %bits_sound(x, y, M.left(same_bits(x, y), same_rows(r, s), ok)) : {Row{x} <> r == Row{_} <> s : +List<Row>}
      %rows_sound(r, s, M.right(same_bits(x, y), same_rows(r, s), ok)) : {Row{x} <> r == Row{x} <> _ : +List<Row>}
      {==}

# What is left of the rows after one tick, if its flags are right.
def Peeled(c: +List<Bool>, o: Maybe<&2, +List<Row>>, +vs: +List<U32>, +q: U32) -> Data:
  match o:
    case Some{rs}:
      M.Both(Flags(c, vs), RowsGo(rs, paces(vs), q))
    case None{}:
      Unit

def peel_cons(ok: Bool, +b: Bool, +x: Bool, +xs: +List<Bool>, +c: +List<Bool>, o: Maybe<&2, +List<Row>>, +v: U32, +vs: +List<U32>, +q: U32,
  +e: {M.same_bool(b, x) == ok : Bool}, g: Goes(x <> xs, v, q), h: Peeled(c, o, vs, q)) -> Peeled(b <> c, cons_row(ok, xs, o), v <> vs, q):
  match ok o:
    case True{} Some{rs}:
      (e1, g1) = g
      (f, h1) = h
      (((%Equal.sym(Bool, b, x, M.bool_sound(b, x, e)) : {ends(v) == _ : Bool}
        e1), f), (g1, h1))
    case True{} None{}:
      Unit{}
    case False{} o:
      Unit{}

def peeled(c: +List<Bool>, rs: +List<Row>, vs: +List<U32>, +q: U32, h: RowsGo(rs, vs, q)) -> Peeled(c, peel(c, rs), vs, q):
  match c rs vs:
    case Nil{} Nil{} Nil{}:
      (Unit{}, Unit{})
    case Nil{} Nil{} Con{v, s}:
      Empty.absurd(Peeled(Nil{}, Some{Nil{}}, v <> s, q), h)
    case Nil{} Con{x, r} vs:
      Unit{}
    case Con{b, r} Nil{} vs:
      Unit{}
    case Con{b, r} Con{Row{Nil{}}, s} vs:
      Unit{}
    case Con{b, r} Con{Row{Con{x, xs}}, s} Nil{}:
      Empty.absurd(Peeled(b <> r, cons_row(M.same_bool(b, x), xs, peel(r, s)), Nil{}, q), h)
    case Con{+b, +r} Con{Row{Con{+x, +xs}}, +s} Con{+v, +vr}:
      (h1, h2) = h
      peel_cons(M.same_bool(b, x), b, x, xs, r, peel(r, s), v, vr, q, {==}, h1, peeled(r, s, vr, q, h2))

# ---- Replaying a craft ----

# A clock whose craft ends in the next tick, or does not.
def mark(b: Bool) -> U32:
  match b:
    case True{}:
      536870911
    case False{}:
      0

def marks(c: +List<Bool>) -> +List<U32>:
  match c:
    case Nil{}:
      Nil{}
    case Con{b, r}:
      mark(b) <> marks(r)

def same_words(xs: +List<U32>, ys: +List<U32>) -> Bool:
  match xs ys:
    case Nil{} Nil{}:
      True{}
    case Con{x, r} Con{y, s}:
      U32.is_eq(x, y) && same_words(r, s)
    case _ _:
      False{}

def words_sound(xs: +List<U32>, ys: +List<U32>, +ok: M.Yes(same_words(xs, ys))) -> {xs == ys : +List<U32>}:
  match xs ys:
    case Nil{} Nil{}:
      {==}
    case Nil{} Con{y, s}:
      Empty.absurd({Nil{} == y <> s : +List<U32>}, M.clash(ok))
    case Con{x, r} Nil{}:
      Empty.absurd({x <> r == Nil{} : +List<U32>}, M.clash(ok))
    case Con{+x, +r} Con{+y, +s}:
      %M.u32_sound(x, y, M.left(U32.is_eq(x, y), same_words(r, s), ok)) : {x <> r == _ <> s : +List<U32>}
      %words_sound(r, s, M.right(U32.is_eq(x, y), same_words(r, s), ok)) : {x <> r == x <> _ : +List<U32>}
      {==}

# Every smelter made a full step, and the print has not failed.
def full_work(d: Dial, +c: +List<Bool>) -> Bool:
  match d:
    case Dial{fault, clocks}:
      Bool.not(fault) && same_words(clocks, paces(marks(c)))

# The ticks of cs, each with the clocks set to its flags. None if a smelter
# waits, the print fails, or a state is not tidy.
def replay(~S: Data, ~step: S -> S, ~dial: S -> Dial, ~paint: +List<U32> -> S -> S, ~tidy: S -> Bool, cs: +List<Row>, ok: Bool, +x: S) -> Maybe<&2, S>:
  match cs ok:
    case Nil{} True{}:
      Some{x}
    case Con{Row{+c}, r} True{}:
      +y = step(paint(marks(c), x))
      replay(~S, ~step, ~dial, ~paint, ~tidy, r, tidy(paint(marks(c), x)) && full_work(dial(y), c), y)
    case _ False{}:
      None{}

# The first n ticks are all full work of k smelters.
def Steady(~S: Data, ~step: S -> S, ~dial: S -> Dial, n: Nat, +k: Nat, +s: S) -> Data:
  match n:
    case 0n:
      Unit
    case 1n+m:
      M.Both({work_on(~S, ~step, ~dial, s) == k : Nat}, Steady(~S, ~step, ~dial, m, k, step(s)))

def steady_less(~S: Data, ~step: S -> S, ~dial: S -> Dial, m: Nat, +n: Nat, +k: Nat, +s: S, h: Steady(~S, ~step, ~dial, Nat.add(m, n), k, s)) -> Steady(~S, ~step, ~dial, m, k, s):
  match m:
    case 0n:
      Unit{}
    case 1n+p:
      (h1, h2) = h
      (h1, steady_less(~S, ~step, ~dial, p, n, k, step(s), h2))

def made_sum(+k: Nat, +n: Nat, +a: Nat, +b: Nat, +h: {a == k : Nat}, +i: {b == Nat.mul(k, n) : Nat}) -> {Nat.add(a, b) == Nat.mul(k, 1n+n) : Nat}:
  %Equal.sym(Nat, a, k, h) : {Nat.add(_, b) == Nat.mul(k, 1n+n) : Nat}
  %Equal.sym(Nat, b, Nat.mul(k, n), i) : {Nat.add(k, _) == Nat.mul(k, 1n+n) : Nat}
  Equal.sym(Nat, Nat.mul(k, 1n+n), Nat.add(k, Nat.mul(k, n)), C.nat_mul_succ(k, n))

def steady_made(~S: Data, ~step: S -> S, ~dial: S -> Dial, n: Nat, +k: Nat, +s: S, h: Steady(~S, ~step, ~dial, n, k, s)) ->
    {C.made(~S, ~step, ~(x => work_on(~S, ~step, ~dial, x)), n, s) == Nat.mul(k, n) : Nat}:
  match n:
    case 0n:
      Equal.sym(Nat, Nat.mul(k, 0n), 0n, A.mul_zero(k))
    case 1n++m:
      (h1, h2) = h
      made_sum(k, m, work_on(~S, ~step, ~dial, s), C.made(~S, ~step, ~(x => work_on(~S, ~step, ~dial, x)), m, step(s)), h1, steady_made(~S, ~step, ~dial, m, k, step(s), h2))

def size_of_words(vs: +List<U32>) -> Nat:
  match vs:
    case Nil{}:
      0n
    case Con{v, r}:
      1n+size_of_words(r)

def paced_all(vs: +List<U32>) -> {paced(M.Float{}, vs, paces(vs)) == size_of_words(vs) : Nat}:
  match vs:
    case Nil{}:
      {==}
    case Con{+v, +r}:
      %Equal.sym(Bool, U32.is_eq(pace(M.Float{}, v), pace(M.Float{}, v)), True{}, M.u32_same(pace(M.Float{}, v))) :
        {Nat.add(M.ones(_), paced(M.Float{}, r, paces(r))) == 1n+size_of_words(r) : Nat}
      Equal.cong(Nat, Nat, x => 1n+x, paced(M.Float{}, r, paces(r)), size_of_words(r), paced_all(r))

def size_paces(vs: +List<U32>) -> {size_of_words(paces(vs)) == size_of_words(vs) : Nat}:
  match vs:
    case Nil{}:
      {==}
    case Con{v, r}:
      Equal.cong(Nat, Nat, x => 1n+x, size_of_words(paces(r)), size_of_words(r), size_paces(r))

def size_flags(c: +List<Bool>, vs: +List<U32>, h: Flags(c, vs)) -> {size_of_words(paces(marks(c))) == size_of_words(vs) : Nat}:
  match c vs:
    case Nil{} Nil{}:
      {==}
    case Nil{} Con{v, s}:
      Empty.absurd({0n == 1n+size_of_words(s) : Nat}, h)
    case Con{b, r} Nil{}:
      Empty.absurd({1n+size_of_words(paces(marks(r))) == 0n : Nat}, h)
    case Con{b, r} Con{v, s}:
      (h1, h2) = h
      Equal.cong(Nat, Nat, x => 1n+x, size_of_words(paces(marks(r))), size_of_words(s), size_flags(r, s, h2))

# ---- What the machine must be like ----

def fault_in(d: Dial) -> Bool:
  match d:
    case Dial{fault, clocks}:
      fault

def clocks_in(d: Dial) -> +List<U32>:
  match d:
    case Dial{fault, clocks}:
      clocks

def no_of(b: Bool, e: M.Yes(Bool.not(b))) -> {b == False{} : Bool}:
  match b:
    case True{}:
      Empty.absurd({True{} == False{} : Bool}, M.clash(e))
    case False{}:
      {==}

def full_fault(d: Dial, +c: +List<Bool>, +ok: M.Yes(full_work(d, c))) -> {fault_in(d) == False{} : Bool}:
  match d:
    case Dial{+fault, +clocks}:
      no_of(fault, M.left(Bool.not(fault), same_words(clocks, paces(marks(c))), ok))

def full_clocks(d: Dial, +c: +List<Bool>, +ok: M.Yes(full_work(d, c))) -> {clocks_in(d) == paces(marks(c)) : +List<U32>}:
  match d:
    case Dial{+fault, +clocks}:
      words_sound(clocks, paces(marks(c)), M.right(Bool.not(fault), same_words(clocks, paces(marks(c))), ok))

def worked_all(+a: Dial, +b: Dial, +f: Bool, +vs: +List<U32>, +ea: {a == Dial{f, vs} : Dial}, +eb: {b == Dial{False{}, paces(vs)} : Dial}) ->
    {between(M.Float{}, a, b) == size_of_words(vs) : Nat}:
  %Equal.sym(Dial, a, Dial{f, vs}, ea) : {between(M.Float{}, _, b) == size_of_words(vs) : Nat}
  %Equal.sym(Dial, b, Dial{False{}, paces(vs)}, eb) : {between(M.Float{}, Dial{f, vs}, _) == size_of_words(vs) : Nat}
  paced_all(vs)

def size_clocks(+c: +List<Bool>, +vs: +List<U32>, +f: Flags(c, vs), +xs: +List<U32>, +e: {xs == paces(marks(c)) : +List<U32>}) ->
    {size_of_words(paces(vs)) == size_of_words(xs) : Nat}:
  %Equal.sym(+List<U32>, xs, paces(marks(c)), e) : {size_of_words(paces(vs)) == size_of_words(_) : Nat}
  Equal.trans(Nat, size_of_words(paces(vs)), size_of_words(vs), size_of_words(paces(marks(c))), size_paces(vs),
    Equal.sym(Nat, size_of_words(paces(marks(c))), size_of_words(vs), size_flags(c, vs, f)))

# One replayed tick stands for the real one.
def real_tick(~S: Data, ~step: S -> S, ~dial: S -> Dial, ~paint: +List<U32> -> S -> S, ~tidy: S -> Bool,
  ~swap: @+x:S -> @+c:+List<Bool> -> @+vs:+List<U32> -> @+f:Flags(c, vs) -> @+t:M.Yes(tidy(paint(marks(c), x))) ->
    @+e:{clocks_in(dial(step(paint(marks(c), x)))) == paces(marks(c)) : +List<U32>} -> {step(paint(vs, x)) == paint(paces(vs), step(paint(marks(c), x))) : S},
  ~read: @+y:S -> @+vs:+List<U32> -> @+e:{size_of_words(vs) == size_of_words(clocks_in(dial(y))) : Nat} -> {dial(paint(vs, y)) == Dial{fault_in(dial(y)), vs} : Dial},
  +x: S, +c: +List<Bool>, +vs: +List<U32>, +f: Flags(c, vs), +sz: {size_of_words(vs) == size_of_words(clocks_in(dial(x))) : Nat},
  +ok: M.Yes(tidy(paint(marks(c), x)) && full_work(dial(step(paint(marks(c), x))), c))) ->
    M.Both({work_on(~S, ~step, ~dial, paint(vs, x)) == size_of_words(vs) : Nat},
      M.Both({step(paint(vs, x)) == paint(paces(vs), step(paint(marks(c), x))) : S},
        {size_of_words(paces(vs)) == size_of_words(clocks_in(dial(step(paint(marks(c), x))))) : Nat})):
  +y = {step(paint(marks(c), x)) : S}
  +t = {M.left(tidy(paint(marks(c), x)), full_work(dial(y), c), ok) : M.Yes(tidy(paint(marks(c), x)))}
  +w = {M.right(tidy(paint(marks(c), x)), full_work(dial(y), c), ok) : M.Yes(full_work(dial(y), c))}
  +e = {full_clocks(dial(y), c, w) : {clocks_in(dial(y)) == paces(marks(c)) : +List<U32>}}
  +n = {size_clocks(c, vs, f, clocks_in(dial(y)), e) : {size_of_words(paces(vs)) == size_of_words(clocks_in(dial(y))) : Nat}}
  +sw = {swap(x, c, vs, f, t, e) : {step(paint(vs, x)) == paint(paces(vs), y) : S}}
  +dy = {(%full_fault(dial(y), c, w) : {dial(paint(paces(vs), y)) == Dial{_, paces(vs)} : Dial}
      read(y, paces(vs), n)) : {dial(paint(paces(vs), y)) == Dial{False{}, paces(vs)} : Dial}}
  (worked_all(dial(paint(vs, x)), dial(step(paint(vs, x))), fault_in(dial(x)), vs, read(x, vs, sz),
      (%Equal.sym(S, step(paint(vs, x)), paint(paces(vs), y), sw) : {dial(_) == Dial{False{}, paces(vs)} : Dial}
       dy)), (sw, n))

def OnRows(o: Maybe<&2, +List<Row>>, +vs: +List<U32>, +q: U32) -> Data:
  match o:
    case Some{rs}:
      RowsGo(rs, vs, q)
    case None{}:
      Unit

def is_some(-A: Data, o: Maybe<&2, A>) -> Bool:
  match o:
    case Some{x}:
      True{}
    case None{}:
      False{}

def none_some(-A: Data, +z: A, e: {None{} == Some{z} : Maybe<&2, A>}) -> Empty:
  M.clash(Equal.cong(Maybe<&2, A>, Bool, o => is_some(A, o), None{}, Some{z}, e))

def replay_ok(~S: Data, ~step: S -> S, ~dial: S -> Dial, ~paint: +List<U32> -> S -> S, ~tidy: S -> Bool, cs: +List<Row>, ok: Bool, +x: S, +z: S,
  +e: {replay(~S, ~step, ~dial, ~paint, ~tidy, cs, ok, x) == Some{z} : Maybe<&2, S>}) -> M.Yes(ok):
  match cs ok:
    case cs True{}:
      {==}
    case Nil{} False{}:
      Empty.absurd(M.Yes(False{}), none_some(S, z, e))
    case Con{Row{c}, r} False{}:
      Empty.absurd(M.Yes(False{}), none_some(S, z, e))

def ticks_of(cs: +List<Row>) -> Nat:
  match cs:
    case Nil{}:
      0n
    case Con{c, r}:
      1n+ticks_of(r)

def fits_none(cs: +List<Row>, +rest: +List<Row>, ok: M.Yes(fits_to(cs, None{}, rest))) -> Empty:
  match cs:
    case Nil{}:
      M.clash(ok)
    case Con{Row{c}, r}:
      M.clash(ok)

def peeled_flags(+c: +List<Bool>, o: Maybe<&2, +List<Row>>, +vs: +List<U32>, +q: U32, +cs: +List<Row>, +rest: +List<Row>, h: Peeled(c, o, vs, q),
  ok: M.Yes(fits_to(cs, o, rest))) -> Flags(c, vs):
  match o:
    case Some{rs}:
      (a, b) = h
      a
    case None{}:
      Empty.absurd(Flags(c, vs), fits_none(cs, rest, ok))

def peeled_rows(+c: +List<Bool>, o: Maybe<&2, +List<Row>>, +vs: +List<U32>, +q: U32, h: Peeled(c, o, vs, q)) -> OnRows(o, paces(vs), q):
  match o:
    case Some{rs}:
      (a, b) = h
      b
    case None{}:
      Unit{}

def rows_as(+rs: +List<Row>, +rest: +List<Row>, +vs: +List<U32>, +q: U32, +ok: M.Yes(same_rows(rs, rest)), h: RowsGo(rs, vs, q)) -> RowsGo(rest, vs, q):
  %rows_sound(rs, rest, ok) : RowsGo(_, vs, q)
  h

def some_or(-A: Data, +d: A, o: Maybe<&2, A>) -> A:
  match o:
    case Some{x}:
      x
    case None{}:
      d

def some_same(-A: Data, +x: A, +z: A, e: {Some{x} == Some{z} : Maybe<&2, A>}) -> {x == z : A}:
  Equal.cong(Maybe<&2, A>, A, o => some_or(A, x, o), Some{x}, Some{z}, e)

def steady_as(~S: Data, ~step: S -> S, ~dial: S -> Dial, +n: Nat, +k: Nat, +a: S, +b: S, +e: {a == b : S}, h: Steady(~S, ~step, ~dial, n, k, b)) -> Steady(~S, ~step, ~dial, n, k, a):
  %Equal.sym(S, a, b, e) : Steady(~S, ~step, ~dial, n, k, _)
  h

# If the replay runs through from x to z, then whatever holds after it from z on
# makes the ticks from x on full work too. rs: what the clocks are going to do.
def replayed(~S: Data, ~step: S -> S, ~dial: S -> Dial, ~paint: +List<U32> -> S -> S, ~tidy: S -> Bool,
  ~swap: @+x:S -> @+c:+List<Bool> -> @+vs:+List<U32> -> @+f:Flags(c, vs) -> @+t:M.Yes(tidy(paint(marks(c), x))) ->
    @+e:{clocks_in(dial(step(paint(marks(c), x)))) == paces(marks(c)) : +List<U32>} -> {step(paint(vs, x)) == paint(paces(vs), step(paint(marks(c), x))) : S},
  ~read: @+y:S -> @+vs:+List<U32> -> @+e:{size_of_words(vs) == size_of_words(clocks_in(dial(y))) : Nat} -> {dial(paint(vs, y)) == Dial{fault_in(dial(y)), vs} : Dial},
  cs: +List<Row>, o: Maybe<&2, +List<Row>>, ok: Bool, +x: S, +vs: +List<U32>, +q: U32, +rest: +List<Row>, +n: Nat, +k: Nat, +z: S,
  +fit: M.Yes(fits_to(cs, o, rest)), +g: OnRows(o, vs, q), +e: {replay(~S, ~step, ~dial, ~paint, ~tidy, cs, ok, x) == Some{z} : Maybe<&2, S>},
  +sz: {size_of_words(vs) == size_of_words(clocks_in(dial(x))) : Nat}, +kk: {size_of_words(vs) == k : Nat},
  then: @+us:+List<U32> -> @+g:RowsGo(rest, us, q) -> @+sz:{size_of_words(us) == size_of_words(clocks_in(dial(z))) : Nat} -> @+kk:{size_of_words(us) == k : Nat} ->
    Steady(~S, ~step, ~dial, n, k, paint(us, z))) ->
      Steady(~S, ~step, ~dial, Nat.add(ticks_of(cs), n), k, paint(vs, x)):
  match cs o ok:
    case cs +o False{}:
      Empty.absurd(Steady(~S, ~step, ~dial, Nat.add(ticks_of(cs), n), k, paint(vs, x)), A.true_false(Equal.sym(Bool, False{}, True{}, replay_ok(~S, ~step, ~dial, ~paint, ~tidy, cs, False{}, x, z, e))))
    case +cs None{} True{}:
      Empty.absurd(Steady(~S, ~step, ~dial, Nat.add(ticks_of(cs), n), k, paint(vs, x)), fits_none(cs, rest, fit))
    case Nil{} Some{+rs} True{}:
      +xz = {some_same(S, x, z, e) : {x == z : S}}
      steady_as(~S, ~step, ~dial, n, k, paint(vs, x), paint(vs, z), Equal.cong(S, S, y => paint(vs, y), x, z, xz),
        then(vs, rows_as(rs, rest, vs, q, fit, g), (%xz : {size_of_words(vs) == size_of_words(clocks_in(dial(_))) : Nat}
          sz), kk))
    case Con{Row{+c}, +r} Some{+rs} True{}:
      +y = {step(paint(marks(c), x)) : S}
      +b = {tidy(paint(marks(c), x)) && full_work(dial(y), c) : Bool}
      +p = {peeled(c, rs, vs, q, g) : Peeled(c, peel(c, rs), vs, q)}
      +f = {peeled_flags(c, peel(c, rs), vs, q, r, rest, p, fit) : Flags(c, vs)}
      +t = {real_tick(~S, ~step, ~dial, ~paint, ~tidy, ~swap, ~read, x, c, vs, f, sz, replay_ok(~S, ~step, ~dial, ~paint, ~tidy, r, b, y, z, e)) :
        M.Both({work_on(~S, ~step, ~dial, paint(vs, x)) == size_of_words(vs) : Nat}, M.Both({step(paint(vs, x)) == paint(paces(vs), y) : S},
          {size_of_words(paces(vs)) == size_of_words(clocks_in(dial(y))) : Nat}))}
      +t2 = {second({work_on(~S, ~step, ~dial, paint(vs, x)) == size_of_words(vs) : Nat}, M.Both({step(paint(vs, x)) == paint(paces(vs), y) : S},
          {size_of_words(paces(vs)) == size_of_words(clocks_in(dial(y))) : Nat}), t) : M.Both({step(paint(vs, x)) == paint(paces(vs), y) : S},
          {size_of_words(paces(vs)) == size_of_words(clocks_in(dial(y))) : Nat})}
      (Equal.trans(Nat, work_on(~S, ~step, ~dial, paint(vs, x)), size_of_words(vs), k,
        first({work_on(~S, ~step, ~dial, paint(vs, x)) == size_of_words(vs) : Nat}, M.Both({step(paint(vs, x)) == paint(paces(vs), y) : S},
          {size_of_words(paces(vs)) == size_of_words(clocks_in(dial(y))) : Nat}), t), kk),
        steady_as(~S, ~step, ~dial, Nat.add(ticks_of(r), n), k, step(paint(vs, x)), paint(paces(vs), y),
          first({step(paint(vs, x)) == paint(paces(vs), y) : S}, {size_of_words(paces(vs)) == size_of_words(clocks_in(dial(y))) : Nat}, t2),
          replayed(~S, ~step, ~dial, ~paint, ~tidy, ~swap, ~read, r, peel(c, rs), b, y, paces(vs), q, rest, n, k, z, fit,
            peeled_rows(c, peel(c, rs), vs, q, p), e,
            second({step(paint(vs, x)) == paint(paces(vs), y) : S}, {size_of_words(paces(vs)) == size_of_words(clocks_in(dial(y))) : Nat}, t2),
            Equal.trans(Nat, size_of_words(paces(vs)), size_of_words(vs), k, size_paces(vs), kk), then)))

# ---- The check ----

def len_bits(xs: +List<Bool>) -> Nat:
  match xs:
    case Nil{}:
      0n
    case Con{x, r}:
      1n+len_bits(r)

def head_bit(r: Row) -> Bool:
  match r:
    case Row{Nil{}}:
      False{}
    case Row{Con{b, s}}:
      b

def tail_bits(r: Row) -> Row:
  match r:
    case Row{Nil{}}:
      Row{Nil{}}
    case Row{Con{b, s}}:
      Row{s}

def heads(rs: +List<Row>) -> +List<Bool>:
  match rs:
    case Nil{}:
      Nil{}
    case Con{r, s}:
      head_bit(r) <> heads(s)

def tails(rs: +List<Row>) -> +List<Row>:
  match rs:
    case Nil{}:
      Nil{}
    case Con{r, s}:
      tail_bits(r) <> tails(s)

def columns(n: Nat, +rs: +List<Row>) -> +List<Row>:
  match n:
    case 0n:
      Nil{}
    case 1n+m:
      Row{heads(rs)} <> columns(m, tails(rs))

# Tick by tick, which crafts end while the first smelter's clock does xs.
def plan(+lags: +List<Nat>, +xs: +List<Bool>) -> +List<Row>:
  columns(len_bits(xs), rows(lags, xs))

def zeros(k: Nat) -> +List<U32>:
  match k:
    case 0n:
      Nil{}
    case 1n+j:
      0 <> zeros(j)

def among(~S: Data, ~same: S -> S -> Bool, +x: S, xs: +List<S>) -> Bool:
  match xs:
    case Nil{}:
      False{}
    case Con{y, r}:
      same(x, y) || among(~S, ~same, x, r)

# The replay ends, up to the clocks, in one of the states.
def returns(~S: Data, ~paint: +List<U32> -> S -> S, ~same: S -> S -> Bool, o: Maybe<&2, S>, +k: Nat, +states: +List<S>) -> Bool:
  match o:
    case Some{z}:
      among(~S, ~same, paint(zeros(k), z), states)
    case None{}:
      False{}

# From every state of xs the ticks of cs are full work and lead back.
def loops(~S: Data, ~step: S -> S, ~dial: S -> Dial, ~paint: +List<U32> -> S -> S, ~tidy: S -> Bool, ~same: S -> S -> Bool,
  xs: +List<S>, +cs: +List<Row>, +k: Nat, +states: +List<S>) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{x, r}:
      returns(~S, ~paint, ~same, replay(~S, ~step, ~dial, ~paint, ~tidy, cs, True{}, x), k, states) &&
        loops(~S, ~step, ~dial, ~paint, ~tidy, ~same, r, cs, k, states)

def goes_to(xs: +List<Bool>, +p: U32, +q: U32) -> Bool:
  match xs:
    case Nil{}:
      U32.is_eq(p, q)
    case Con{b, r}:
      M.same_bool(ends(p), b) && goes_to(r, pace(M.Float{}, p), q)

def all_go(rs: +List<Row>, vs: +List<U32>, +q: U32) -> Bool:
  match rs vs:
    case Nil{} Nil{}:
      True{}
    case Con{Row{xs}, r} Con{v, s}:
      goes_to(xs, v, q) && all_go(r, s, q)
    case _ _:
      False{}

# The clocks are as the lags say, and the first one starts a craft with p.
def begins(lags: +List<Nat>, +vs: +List<U32>, +p: U32) -> Bool:
  U32.is_le(p, 13421760) && all_go(rows(lags, Nil{}), vs, p)

# ---- What the check proves ----

def In(-S: Data, x: S, xs: +List<S>) -> Data:
  match xs:
    case Nil{}:
      Empty
    case Con{y, r}:
      +z = x
      OneOf({z == y : S}, In(S, z, r))

def among_or(~S: Data, ~same: S -> S -> Bool, ~sound: @x:S -> @y:S -> @+e:M.Yes(same(x, y)) -> {x == y : S}, b: Bool, +x: S, +y: S, +r: +List<S>,
  +q: {same(x, y) == b : Bool}, +ok: M.Yes(b || among(~S, ~same, x, r)), then: @+e:M.Yes(among(~S, ~same, x, r)) -> In(S, x, r)) -> In(S, x, y <> r):
  match b:
    case True{}:
      (True{}, sound(x, y, q))
    case False{}:
      (False{}, then(ok))

def among_in(~S: Data, ~same: S -> S -> Bool, ~sound: @x:S -> @y:S -> @+e:M.Yes(same(x, y)) -> {x == y : S}, +x: S, xs: +List<S>, +ok: M.Yes(among(~S, ~same, x, xs))) -> In(S, x, xs):
  match xs:
    case Nil{}:
      M.clash(ok)
    case Con{+y, +r}:
      among_or(~S, ~same, ~sound, same(x, y), x, y, r, {==}, ok, +e => among_in(~S, ~same, ~sound, x, r, e))

def goes_sound(xs: +List<Bool>, +p: U32, +q: U32, +ok: M.Yes(goes_to(xs, p, q))) -> Goes(xs, p, q):
  match xs:
    case Nil{}:
      M.u32_sound(p, q, ok)
    case Con{+b, +r}:
      (M.bool_sound(ends(p), b, M.left(M.same_bool(ends(p), b), goes_to(r, pace(M.Float{}, p), q), ok)),
        goes_sound(r, pace(M.Float{}, p), q, M.right(M.same_bool(ends(p), b), goes_to(r, pace(M.Float{}, p), q), ok)))

def all_go_sound(rs: +List<Row>, vs: +List<U32>, +q: U32, +ok: M.Yes(all_go(rs, vs, q))) -> RowsGo(rs, vs, q):
  match rs vs:
    case Nil{} Nil{}:
      Unit{}
    case Nil{} Con{v, s}:
      M.clash(ok)
    case Con{Row{x}, r} Nil{}:
      M.clash(ok)
    case Con{Row{+x}, +r} Con{+v, +s}:
      (goes_sound(x, v, q, M.left(goes_to(x, v, q), all_go(r, s, q), ok)), all_go_sound(r, s, q, M.right(goes_to(x, v, q), all_go(r, s, q), ok)))

def begins_ahead(+p: U32, +e: Below(p, 13421760)) -> Ahead(39n, p):
  ({==}, e)

def size_zeros(k: Nat) -> {size_of_words(zeros(k)) == k : Nat}:
  match k:
    case 0n:
      {==}
    case 1n+j:
      Equal.cong(Nat, Nat, x => 1n+x, size_of_words(zeros(j)), j, size_zeros(j))

def loops_at(~S: Data, ~step: S -> S, ~dial: S -> Dial, ~paint: +List<U32> -> S -> S, ~tidy: S -> Bool, ~same: S -> S -> Bool,
  xs: +List<S>, +cs: +List<Row>, +k: Nat, +states: +List<S>, +x: S, i: In(S, x, xs), +ok: M.Yes(loops(~S, ~step, ~dial, ~paint, ~tidy, ~same, xs, cs, k, states))) ->
    M.Yes(returns(~S, ~paint, ~same, replay(~S, ~step, ~dial, ~paint, ~tidy, cs, True{}, x), k, states)):
  match xs:
    case Nil{}:
      Empty.absurd(M.Yes(returns(~S, ~paint, ~same, replay(~S, ~step, ~dial, ~paint, ~tidy, cs, True{}, x), k, states)), i)
    case Con{+y, +r}:
      (b, h) = i
      match b:
        case True{}:
          %Equal.sym(S, x, y, h) : M.Yes(returns(~S, ~paint, ~same, replay(~S, ~step, ~dial, ~paint, ~tidy, cs, True{}, _), k, states))
          M.left(returns(~S, ~paint, ~same, replay(~S, ~step, ~dial, ~paint, ~tidy, cs, True{}, y), k, states), loops(~S, ~step, ~dial, ~paint, ~tidy, ~same, r, cs, k, states), ok)
        case False{}:
          loops_at(~S, ~step, ~dial, ~paint, ~tidy, ~same, r, cs, k, states, x, h,
            M.right(returns(~S, ~paint, ~same, replay(~S, ~step, ~dial, ~paint, ~tidy, cs, True{}, y), k, states), loops(~S, ~step, ~dial, ~paint, ~tidy, ~same, r, cs, k, states), ok))

def back_size(~S: Data, ~dial: S -> Dial, ~paint: +List<U32> -> S -> S,
  ~read: @+y:S -> @+vs:+List<U32> -> @+e:{size_of_words(vs) == size_of_words(clocks_in(dial(y))) : Nat} -> {dial(paint(vs, y)) == Dial{fault_in(dial(y)), vs} : Dial},
  +z: S, +k: Nat, +us: +List<U32>, +sz: {size_of_words(us) == size_of_words(clocks_in(dial(z))) : Nat}, +kk: {size_of_words(us) == k : Nat}) ->
    {size_of_words(us) == size_of_words(clocks_in(dial(paint(zeros(k), z)))) : Nat}:
  +e = {read(z, zeros(k), Equal.trans(Nat, size_of_words(zeros(k)), k, size_of_words(clocks_in(dial(z))), size_zeros(k),
      Equal.trans(Nat, k, size_of_words(us), size_of_words(clocks_in(dial(z))), Equal.sym(Nat, size_of_words(us), k, kk), sz))) :
    {dial(paint(zeros(k), z)) == Dial{fault_in(dial(z)), zeros(k)} : Dial}}
  %Equal.sym(Dial, dial(paint(zeros(k), z)), Dial{fault_in(dial(z)), zeros(k)}, e) : {size_of_words(us) == size_of_words(clocks_in(_)) : Nat}
  Equal.trans(Nat, size_of_words(us), k, size_of_words(zeros(k)), kk, Equal.sym(Nat, size_of_words(zeros(k)), k, size_zeros(k)))

# One craft of all smelters, on time or late, and n ticks more.
def chunk(~S: Data, ~step: S -> S, ~dial: S -> Dial, ~paint: +List<U32> -> S -> S, ~tidy: S -> Bool, ~same: S -> S -> Bool,
  ~swap: @+x:S -> @+c:+List<Bool> -> @+vs:+List<U32> -> @+f:Flags(c, vs) -> @+t:M.Yes(tidy(paint(marks(c), x))) ->
    @+e:{clocks_in(dial(step(paint(marks(c), x)))) == paces(marks(c)) : +List<U32>} -> {step(paint(vs, x)) == paint(paces(vs), step(paint(marks(c), x))) : S},
  ~read: @+y:S -> @+vs:+List<U32> -> @+e:{size_of_words(vs) == size_of_words(clocks_in(dial(y))) : Nat} -> {dial(paint(vs, y)) == Dial{fault_in(dial(y)), vs} : Dial},
  ~again: @+y:S -> @+zs:+List<U32> -> @+us:+List<U32> -> @+e:{size_of_words(zs) == size_of_words(us) : Nat} -> {paint(us, paint(zs, y)) == paint(us, y) : S},
  ~sound: @x:S -> @y:S -> @+e:M.Yes(same(x, y)) -> {x == y : S},
  o: Maybe<&2, S>, +cs: +List<Row>, +rs: +List<Row>, +rest: +List<Row>, +states: +List<S>, +x: S, +vs: +List<U32>, +q: U32, +n: Nat, +k: Nat,
  +fit: M.Yes(fits_to(cs, Some{rs}, rest)), +g: RowsGo(rs, vs, q), +a: Ahead(39n, q), +e: {replay(~S, ~step, ~dial, ~paint, ~tidy, cs, True{}, x) == o : Maybe<&2, S>},
  +r: M.Yes(returns(~S, ~paint, ~same, o, k, states)),
  +sz: {size_of_words(vs) == size_of_words(clocks_in(dial(x))) : Nat}, +kk: {size_of_words(vs) == k : Nat},
  rec: @+x:S -> @+us:+List<U32> -> @+q:U32 -> @+i:In(S, x, states) -> @+g:RowsGo(rest, us, q) -> @+a:Ahead(39n, q) ->
    @+sz:{size_of_words(us) == size_of_words(clocks_in(dial(x))) : Nat} -> @+kk:{size_of_words(us) == k : Nat} -> Steady(~S, ~step, ~dial, n, k, paint(us, x))) -> Steady(~S, ~step, ~dial, Nat.add(ticks_of(cs), n), k, paint(vs, x)):
  match o:
    case None{}:
      Empty.absurd(Steady(~S, ~step, ~dial, Nat.add(ticks_of(cs), n), k, paint(vs, x)), M.clash(r))
    case Some{+z}:
      +x0 = {paint(zeros(k), z) : S}
      replayed(~S, ~step, ~dial, ~paint, ~tidy, ~swap, ~read, cs, Some{rs}, True{}, x, vs, q, rest, n, k, z, fit, g, e, sz, kk,
        +us => +g2 => +s2 => +k2 =>
          steady_as(~S, ~step, ~dial, n, k, paint(us, z), paint(us, x0),
            Equal.sym(S, paint(us, x0), paint(us, z), again(z, zeros(k), us,
              Equal.trans(Nat, size_of_words(zeros(k)), k, size_of_words(us), size_zeros(k), Equal.sym(Nat, size_of_words(us), k, k2)))),
            rec(x0, us, q, among_in(~S, ~same, ~sound, x0, states, r), g2, a, back_size(~S, ~dial, ~paint, ~read, z, k, us, s2, k2), k2)))

def some_tick(cs: +List<Row>) -> Bool:
  match cs:
    case Nil{}:
      False{}
    case Con{c, r}:
      True{}

def shorter(~S: Data, ~step: S -> S, ~dial: S -> Dial, cs: +List<Row>, +n: Nat, +k: Nat, +s: S, +ne: M.Yes(some_tick(cs)),
  h: Steady(~S, ~step, ~dial, Nat.add(ticks_of(cs), n), k, s)) -> Steady(~S, ~step, ~dial, 1n+n, k, s):
  match cs:
    case Nil{}:
      Empty.absurd(Steady(~S, ~step, ~dial, 1n+n, k, s), M.clash(ne))
    case Con{c, +r}:
      steady_less(~S, ~step, ~dial, 1n+n, ticks_of(r), k, s,
        (%A.add_comm(ticks_of(r), n) : Steady(~S, ~step, ~dial, 1n+_, k, s)
         h))

# What the check says about one craft whose first clock does xs.
def Around(~S: Data, ~step: S -> S, ~dial: S -> Dial, ~paint: +List<U32> -> S -> S, ~tidy: S -> Bool, ~same: S -> S -> Bool, +lags: +List<Nat>, +xs: +List<Bool>, +cs: +List<Row>, +k: Nat, +states: +List<S>) -> Data:
  M.Both(M.Yes(fits_to(cs, Some{rows(lags, xs)}, rows(lags, Nil{}))), M.Both(M.Yes(some_tick(cs)),
    M.Yes(loops(~S, ~step, ~dial, ~paint, ~tidy, ~same, states, cs, k, states))))

def turn_once(~S: Data, ~step: S -> S, ~dial: S -> Dial, ~paint: +List<U32> -> S -> S, ~tidy: S -> Bool, ~same: S -> S -> Bool,
  ~swap: @+x:S -> @+c:+List<Bool> -> @+vs:+List<U32> -> @+f:Flags(c, vs) -> @+t:M.Yes(tidy(paint(marks(c), x))) ->
    @+e:{clocks_in(dial(step(paint(marks(c), x)))) == paces(marks(c)) : +List<U32>} -> {step(paint(vs, x)) == paint(paces(vs), step(paint(marks(c), x))) : S},
  ~read: @+y:S -> @+vs:+List<U32> -> @+e:{size_of_words(vs) == size_of_words(clocks_in(dial(y))) : Nat} -> {dial(paint(vs, y)) == Dial{fault_in(dial(y)), vs} : Dial},
  ~again: @+y:S -> @+zs:+List<U32> -> @+us:+List<U32> -> @+e:{size_of_words(zs) == size_of_words(us) : Nat} -> {paint(us, paint(zs, y)) == paint(us, y) : S},
  ~sound: @x:S -> @y:S -> @+e:M.Yes(same(x, y)) -> {x == y : S},
  +lags: +List<Nat>, +xs: +List<Bool>, +cs: +List<Row>, +states: +List<S>, +x: S, +vs: +List<U32>, +p: U32, +n: Nat, +k: Nat,
  +ar: Around(~S, ~step, ~dial, ~paint, ~tidy, ~same, lags, xs, cs, k, states), l: Lands(xs, p),
  +i: In(S, x, states), +g: RowsGo(rows(lags, Nil{}), vs, p), +sz: {size_of_words(vs) == size_of_words(clocks_in(dial(x))) : Nat}, +kk: {size_of_words(vs) == k : Nat},
  rec: @+x:S -> @+us:+List<U32> -> @+q:U32 -> @+i:In(S, x, states) -> @+g:RowsGo(rows(lags, Nil{}), us, q) -> @+a:Ahead(39n, q) ->
    @+sz:{size_of_words(us) == size_of_words(clocks_in(dial(x))) : Nat} -> @+kk:{size_of_words(us) == k : Nat} -> Steady(~S, ~step, ~dial, n, k, paint(us, x))) -> Steady(~S, ~step, ~dial, 1n+n, k, paint(vs, x)):
  (+fit, +a1) = ar
  (+ne, +lo) = a1
  +l1 = l
  +q = {through(xs, p) : U32}
  shorter(~S, ~step, ~dial, cs, n, k, paint(vs, x), ne,
    chunk(~S, ~step, ~dial, ~paint, ~tidy, ~same, ~swap, ~read, ~again, ~sound, replay(~S, ~step, ~dial, ~paint, ~tidy, cs, True{}, x), cs, rows(lags, xs), rows(lags, Nil{}), states, x, vs, q, n, k, fit,
      rows_on(lags, xs, vs, p, q, g, lands_goes(xs, p, l1)), lands_ahead(xs, p, l1), {==},
      loops_at(~S, ~step, ~dial, ~paint, ~tidy, ~same, states, cs, k, states, x, i, lo), sz, kk, rec))

def turn_either(~S: Data, ~step: S -> S, ~dial: S -> Dial, ~paint: +List<U32> -> S -> S, ~tidy: S -> Bool, ~same: S -> S -> Bool,
  ~swap: @+x:S -> @+c:+List<Bool> -> @+vs:+List<U32> -> @+f:Flags(c, vs) -> @+t:M.Yes(tidy(paint(marks(c), x))) ->
    @+e:{clocks_in(dial(step(paint(marks(c), x)))) == paces(marks(c)) : +List<U32>} -> {step(paint(vs, x)) == paint(paces(vs), step(paint(marks(c), x))) : S},
  ~read: @+y:S -> @+vs:+List<U32> -> @+e:{size_of_words(vs) == size_of_words(clocks_in(dial(y))) : Nat} -> {dial(paint(vs, y)) == Dial{fault_in(dial(y)), vs} : Dial},
  ~again: @+y:S -> @+zs:+List<U32> -> @+us:+List<U32> -> @+e:{size_of_words(zs) == size_of_words(us) : Nat} -> {paint(us, paint(zs, y)) == paint(us, y) : S},
  ~sound: @x:S -> @y:S -> @+e:M.Yes(same(x, y)) -> {x == y : S},
  +lags: +List<Nat>, +xs: +List<Bool>, +ys: +List<Bool>, +cs: +List<Row>, +ds: +List<Row>, +states: +List<S>, +x: S, +vs: +List<U32>, +p: U32, +n: Nat, +k: Nat,
  +ar: Around(~S, ~step, ~dial, ~paint, ~tidy, ~same, lags, xs, cs, k, states), +br: Around(~S, ~step, ~dial, ~paint, ~tidy, ~same, lags, ys, ds, k, states), l: OneOfTwo(xs, ys, p),
  +i: In(S, x, states), +g: RowsGo(rows(lags, Nil{}), vs, p), +sz: {size_of_words(vs) == size_of_words(clocks_in(dial(x))) : Nat}, +kk: {size_of_words(vs) == k : Nat},
  rec: @+x:S -> @+us:+List<U32> -> @+q:U32 -> @+i:In(S, x, states) -> @+g:RowsGo(rows(lags, Nil{}), us, q) -> @+a:Ahead(39n, q) ->
    @+sz:{size_of_words(us) == size_of_words(clocks_in(dial(x))) : Nat} -> @+kk:{size_of_words(us) == k : Nat} -> Steady(~S, ~step, ~dial, n, k, paint(us, x))) -> Steady(~S, ~step, ~dial, 1n+n, k, paint(vs, x)):
  (b, l1) = l
  match b:
    case True{}:
      turn_once(~S, ~step, ~dial, ~paint, ~tidy, ~same, ~swap, ~read, ~again, ~sound, lags, xs, cs, states, x, vs, p, n, k, ar, l1, i, g, sz, kk, rec)
    case False{}:
      turn_once(~S, ~step, ~dial, ~paint, ~tidy, ~same, ~swap, ~read, ~again, ~sound, lags, ys, ds, states, x, vs, p, n, k, br, l1, i, g, sz, kk, rec)

# Every tick from a state of the list on is full work.
def for_ever(~S: Data, ~step: S -> S, ~dial: S -> Dial, ~paint: +List<U32> -> S -> S, ~tidy: S -> Bool, ~same: S -> S -> Bool,
  ~swap: @+x:S -> @+c:+List<Bool> -> @+vs:+List<U32> -> @+f:Flags(c, vs) -> @+t:M.Yes(tidy(paint(marks(c), x))) ->
    @+e:{clocks_in(dial(step(paint(marks(c), x)))) == paces(marks(c)) : +List<U32>} -> {step(paint(vs, x)) == paint(paces(vs), step(paint(marks(c), x))) : S},
  ~read: @+y:S -> @+vs:+List<U32> -> @+e:{size_of_words(vs) == size_of_words(clocks_in(dial(y))) : Nat} -> {dial(paint(vs, y)) == Dial{fault_in(dial(y)), vs} : Dial},
  ~again: @+y:S -> @+zs:+List<U32> -> @+us:+List<U32> -> @+e:{size_of_words(zs) == size_of_words(us) : Nat} -> {paint(us, paint(zs, y)) == paint(us, y) : S},
  ~sound: @x:S -> @y:S -> @+e:M.Yes(same(x, y)) -> {x == y : S},
  n: Nat, +lags: +List<Nat>, +m: Nat, +le: Le(1n+m, pow2(10n)), +cs: +List<Row>, +ds: +List<Row>, +states: +List<S>, +k: Nat,
  +ar: Around(~S, ~step, ~dial, ~paint, ~tidy, ~same, lags, crafts(1n, Nil{}), cs, k, states), +br: Around(~S, ~step, ~dial, ~paint, ~tidy, ~same, lags, late(m), ds, k, states),
  +x: S, +vs: +List<U32>, +p: U32, +i: In(S, x, states), +g: RowsGo(rows(lags, Nil{}), vs, p), +a: Ahead(39n, p),
  +sz: {size_of_words(vs) == size_of_words(clocks_in(dial(x))) : Nat}, +kk: {size_of_words(vs) == k : Nat}) ->
    Steady(~S, ~step, ~dial, n, k, paint(vs, x)):
  match n:
    case 0n:
      Unit{}
    case 1n++j:
      turn_either(~S, ~step, ~dial, ~paint, ~tidy, ~same, ~swap, ~read, ~again, ~sound, lags, crafts(1n, Nil{}), late(m), cs, ds, states, x, vs, p, j, k, ar, br, on_time_or_late(m, le, p, a),
        i, g, sz, kk,
        +x2 => +us => +q => +i2 => +g2 => +a2 => +s2 => +k2 =>
          for_ever(~S, ~step, ~dial, ~paint, ~tidy, ~same, ~swap, ~read, ~again, ~sound, j, lags, m, le, cs, ds, states, k, ar, br, x2, us, q, i2, g2, a2, s2, k2))

# ---- The quick condition and what it gives ----

def craft_ok(~S: Data, ~step: S -> S, ~dial: S -> Dial, ~paint: +List<U32> -> S -> S, ~tidy: S -> Bool, ~same: S -> S -> Bool, +lags: +List<Nat>, +xs: +List<Bool>, +cs: +List<Row>, +k: Nat, +states: +List<S>) -> Bool:
  fits_to(cs, Some{rows(lags, xs)}, rows(lags, Nil{})) && (some_tick(cs) && loops(~S, ~step, ~dial, ~paint, ~tidy, ~same, states, cs, k, states))

def around(~S: Data, ~step: S -> S, ~dial: S -> Dial, ~paint: +List<U32> -> S -> S, ~tidy: S -> Bool, ~same: S -> S -> Bool, +lags: +List<Nat>, +xs: +List<Bool>, +cs: +List<Row>, +k: Nat, +states: +List<S>,
  +ok: M.Yes(craft_ok(~S, ~step, ~dial, ~paint, ~tidy, ~same, lags, xs, cs, k, states))) -> Around(~S, ~step, ~dial, ~paint, ~tidy, ~same, lags, xs, cs, k, states):
  +a = {fits_to(cs, Some{rows(lags, xs)}, rows(lags, Nil{})) : Bool}
  +c = {loops(~S, ~step, ~dial, ~paint, ~tidy, ~same, states, cs, k, states) : Bool}
  +r = {M.right(a, some_tick(cs) && c, ok) : M.Yes(some_tick(cs) && c)}
  (M.left(a, some_tick(cs) && c, ok), (M.left(some_tick(cs), c, r), M.right(some_tick(cs), c, r)))

# The word with which the first smelter's clock starts its next craft.
def first_word(lags: +List<Nat>, vs: +List<U32>) -> U32:
  match lags vs:
    case Con{e, r} Con{v, s}:
      through(past(e), v)
    case _ _:
      0

def size_lags(lags: +List<Nat>) -> Nat:
  match lags:
    case Nil{}:
      0n
    case Con{e, r}:
      1n+size_lags(r)

# The start is one of the states, with its clocks as the lags say.
def enters(~S: Data, ~dial: S -> Dial, ~paint: +List<U32> -> S -> S, ~same: S -> S -> Bool, +lags: +List<Nat>, +states: +List<S>, +s: S) -> Bool:
  +vs = clocks_in(dial(s))
  +k = size_lags(lags)
  among(~S, ~same, paint(zeros(k), s), states) && (Nat.is_eq(size_of_words(vs), k) && begins(lags, vs, first_word(lags, vs)))

# The quick condition. It can be computed: 40 ticks and 41 + 40 calm ticks from
# every state of the cover.
def covered(~S: Data, ~step: S -> S, ~dial: S -> Dial, ~paint: +List<U32> -> S -> S, ~tidy: S -> Bool, ~same: S -> S -> Bool, c: Cover<S>, +s: S) -> Bool:
  match c:
    case Cover{+lags, +calm, +states}:
      +k = size_lags(lags)
      Nat.is_le(1n+calm, 1024n) && (enters(~S, ~dial, ~paint, ~same, lags, states, s) &&
        (craft_ok(~S, ~step, ~dial, ~paint, ~tidy, ~same, lags, crafts(1n, Nil{}), plan(lags, crafts(1n, Nil{})), k, states) &&
          craft_ok(~S, ~step, ~dial, ~paint, ~tidy, ~same, lags, late(calm), plan(lags, late(calm)), k, states)))

def smelters_of(-S: Data, c: Cover<S>) -> Nat:
  match c:
    case Cover{lags, calm, states}:
      size_lags(lags)

def steady_start(~S: Data, ~step: S -> S, ~dial: S -> Dial, ~paint: +List<U32> -> S -> S, ~tidy: S -> Bool, ~same: S -> S -> Bool,
  ~swap: @+x:S -> @+c:+List<Bool> -> @+vs:+List<U32> -> @+f:Flags(c, vs) -> @+t:M.Yes(tidy(paint(marks(c), x))) ->
    @+e:{clocks_in(dial(step(paint(marks(c), x)))) == paces(marks(c)) : +List<U32>} -> {step(paint(vs, x)) == paint(paces(vs), step(paint(marks(c), x))) : S},
  ~read: @+y:S -> @+vs:+List<U32> -> @+e:{size_of_words(vs) == size_of_words(clocks_in(dial(y))) : Nat} -> {dial(paint(vs, y)) == Dial{fault_in(dial(y)), vs} : Dial},
  ~again: @+y:S -> @+zs:+List<U32> -> @+us:+List<U32> -> @+e:{size_of_words(zs) == size_of_words(us) : Nat} -> {paint(us, paint(zs, y)) == paint(us, y) : S},
  ~whole: @+y:S -> {paint(clocks_in(dial(y)), y) == y : S},
  ~sound: @x:S -> @y:S -> @+e:M.Yes(same(x, y)) -> {x == y : S},
  +n: Nat, +lags: +List<Nat>, +m: Nat, +le: Le(1n+m, pow2(10n)), +cs: +List<Row>, +ds: +List<Row>, +states: +List<S>, +k: Nat,
  +ar: Around(~S, ~step, ~dial, ~paint, ~tidy, ~same, lags, crafts(1n, Nil{}), cs, k, states), +br: Around(~S, ~step, ~dial, ~paint, ~tidy, ~same, lags, late(m), ds, k, states), +s: S, +p: U32,
  +i: M.Yes(among(~S, ~same, paint(zeros(k), s), states)), +e: {size_of_words(clocks_in(dial(s))) == k : Nat}, +b: M.Yes(begins(lags, clocks_in(dial(s)), p))) -> Steady(~S, ~step, ~dial, n, k, s):
  +vs = {clocks_in(dial(s)) : +List<U32>}
  +x = {paint(zeros(k), s) : S}
  steady_as(~S, ~step, ~dial, n, k, s, paint(vs, x),
    Equal.sym(S, paint(vs, x), s, Equal.trans(S, paint(vs, x), paint(vs, s), s,
      again(s, zeros(k), vs, Equal.trans(Nat, size_of_words(zeros(k)), k, size_of_words(vs), size_zeros(k), Equal.sym(Nat, size_of_words(vs), k, e))), whole(s))),
    for_ever(~S, ~step, ~dial, ~paint, ~tidy, ~same, ~swap, ~read, ~again, ~sound, n, lags, m, le, cs, ds, states, k, ar, br, x, vs, p,
      among_in(~S, ~same, ~sound, x, states, i), all_go_sound(rows(lags, Nil{}), vs, p, M.right(U32.is_le(p, 13421760), all_go(rows(lags, Nil{}), vs, p), b)),
      begins_ahead(p, M.left(U32.is_le(p, 13421760), all_go(rows(lags, Nil{}), vs, p), b)),
      back_size(~S, ~dial, ~paint, ~read, s, k, vs, {==}, e), e))

def count_all(+k: Nat, +t: Nat, +m: Nat, +e: {m == Nat.mul(k, t) : Nat}) -> Le(Nat.mul(k, t), Nat.add(Nat.mul(1n, m), 0n)):
  %e : Le(_, Nat.add(Nat.mul(1n, m), 0n))
  lin(Claim{V{0n}, Plus{Times{1n, V{0n}}, K{0n}}}, [], [m], Unit{}, {==})

# If the check says yes, every smelter works in every tick, for ever.
law cover_tireless:
  for ~S: Data
  for ~step: S -> S
  for ~dial: S -> Dial
  for ~paint: +List<U32> -> S -> S
  for ~tidy: S -> Bool
  for ~same: S -> S -> Bool
  for ~swap: @+x:S -> @+c:+List<Bool> -> @+vs:+List<U32> -> @+f:Flags(c, vs) -> @+t:M.Yes(tidy(paint(marks(c), x))) ->
    @+e:{clocks_in(dial(step(paint(marks(c), x)))) == paces(marks(c)) : +List<U32>} -> {step(paint(vs, x)) == paint(paces(vs), step(paint(marks(c), x))) : S}
  for ~read: @+y:S -> @+vs:+List<U32> -> @+e:{size_of_words(vs) == size_of_words(clocks_in(dial(y))) : Nat} -> {dial(paint(vs, y)) == Dial{fault_in(dial(y)), vs} : Dial}
  for ~again: @+y:S -> @+zs:+List<U32> -> @+us:+List<U32> -> @+e:{size_of_words(zs) == size_of_words(us) : Nat} -> {paint(us, paint(zs, y)) == paint(us, y) : S}
  for ~whole: @+y:S -> {paint(clocks_in(dial(y)), y) == y : S}
  for ~sound: @x:S -> @y:S -> @+e:M.Yes(same(x, y)) -> {x == y : S}
  for +c: Cover<S>
  for +s: S
  for +ok: M.Yes(covered(~S, ~step, ~dial, ~paint, ~tidy, ~same, c, s))
  tireless(~S, ~step, ~dial, s, smelters_of(S, c))

def cover_tireless(S, step, dial, paint, tidy, same, swap, read, again, whole, sound, c, s, ok):
  match c:
    case Cover{+lags, +calm, +states}:
      +k = {size_lags(lags) : Nat}
      +vs = {clocks_in(dial(s)) : +List<U32>}
      +b1 = {Nat.is_le(1n+calm, 1024n) : Bool}
      +b2 = {enters(~S, ~dial, ~paint, ~same, lags, states, s) : Bool}
      +b3 = {craft_ok(~S, ~step, ~dial, ~paint, ~tidy, ~same, lags, crafts(1n, Nil{}), plan(lags, crafts(1n, Nil{})), k, states) : Bool}
      +b4 = {craft_ok(~S, ~step, ~dial, ~paint, ~tidy, ~same, lags, late(calm), plan(lags, late(calm)), k, states) : Bool}
      +c1 = {among(~S, ~same, paint(zeros(k), s), states) : Bool}
      +c2 = {Nat.is_eq(size_of_words(vs), k) : Bool}
      +c3 = {begins(lags, vs, first_word(lags, vs)) : Bool}
      +r1 = {M.right(b1, b2 && (b3 && b4), ok) : M.Yes(b2 && (b3 && b4))}
      +r2 = {M.right(b2, b3 && b4, r1) : M.Yes(b3 && b4)}
      +e = {M.left(b2, b3 && b4, r1) : M.Yes(c1 && (c2 && c3))}
      +e2 = {M.right(c1, c2 && c3, e) : M.Yes(c2 && c3)}
      (0n, +t => as_covers(Nat.mul(k, t), Nat.add(Nat.mul(1n, C.made(~S, ~step, ~(x => work_on(~S, ~step, ~dial, x)), t, s)), 0n),
        count_all(k, t, C.made(~S, ~step, ~(x => work_on(~S, ~step, ~dial, x)), t, s),
          steady_made(~S, ~step, ~dial, t, k, s,
            steady_start(~S, ~step, ~dial, ~paint, ~tidy, ~same, ~swap, ~read, ~again, ~whole, ~sound, t, lags, calm, M.left(b1, b2 && (b3 && b4), ok), plan(lags, crafts(1n, Nil{})),
              plan(lags, late(calm)), states, k, around(~S, ~step, ~dial, ~paint, ~tidy, ~same, lags, crafts(1n, Nil{}), plan(lags, crafts(1n, Nil{})), k, states, M.left(b3, b4, r2)),
              around(~S, ~step, ~dial, ~paint, ~tidy, ~same, lags, late(calm), plan(lags, late(calm)), k, states, M.right(b3, b4, r2)), s, first_word(lags, vs),
              M.left(c1, c2 && c3, e), M.nat_sound(size_of_words(vs), k, M.left(c2, c3, e2)), M.right(c2, c3, e2))))))

# ---- The condition for Ports ----
#
# Below, the machine of Ports is shown to be one the check can be used on:
# nothing but a craft that ends looks at a craft clock. For each step of a tick:
# doing it with other clocks, and doing it and then changing the clocks, is the
# same.

# A smelter with another craft clock.
def tone(c: M.Cell, o: Maybe<&2, U32>) -> M.Cell:
  match c o:
    case M.Smelt{coal, sand, made, p, turn} Some{v}:
      M.Smelt{coal, sand, made, v, turn}
    case M.Smelt{coal, sand, made, p, turn} None{}:
      M.Smelt{coal, sand, made, p, turn}
    case M.Belt{load, low, nap} o:
      M.Belt{load, low, nap}
    case M.Still{} o:
      M.Still{}

def word_or(p: U32, o: Maybe<&2, U32>) -> U32:
  match o:
    case Some{v}:
      v
    case None{}:
      p

def toned(o: Maybe<&2, M.Cell>, v: Maybe<&2, U32>) -> Maybe<&2, M.Cell>:
  match o:
    case Some{c}:
      Some{tone(c, v)}
    case None{}:
      None{}

def nth(vs: +List<U32>, i: Nat) -> Maybe<&2, U32>:
  List.get(&2, U32, vs, i)

# Word i for cell i. Words for belts are ignored.
def dye(cells: +List<M.Cell>, vs: +List<U32>) -> +List<M.Cell>:
  match cells vs:
    case Con{c, r} Con{v, s}:
      tone(c, Some{v}) <> dye(r, s)
    case Nil{} vs:
      Nil{}
    case Con{c, r} Nil{}:
      c <> r

def tone_none(c: M.Cell) -> {tone(c, None{}) == c : M.Cell}:
  match c:
    case M.Smelt{a, b, m, p, t}:
      {==}
    case M.Belt{l, w, n}:
      {==}
    case M.Still{}:
      {==}

def toned_none(o: Maybe<&2, M.Cell>) -> {o == toned(o, None{}) : Maybe<&2, M.Cell>}:
  match o:
    case Some{+c}:
      Equal.cong(M.Cell, Maybe<&2, M.Cell>, x => Some{x}, c, tone(c, None{}), Equal.sym(M.Cell, tone(c, None{}), c, tone_none(c)))
    case None{}:
      {==}

def dye_look(cells: +List<M.Cell>, vs: +List<U32>, i: Nat) -> {M.look(dye(cells, vs), i) == toned(M.look(cells, i), nth(vs, i)) : Maybe<&2, M.Cell>}:
  match cells vs i:
    case Nil{} vs i:
      {==}
    case Con{c, r} Con{v, s} 0n:
      {==}
    case Con{c, r} Con{v, s} 1n+j:
      dye_look(r, s, j)
    case Con{M.Smelt{a, b, m, p, t}, r} Nil{} 0n:
      {==}
    case Con{M.Belt{l, w, n}, r} Nil{} 0n:
      {==}
    case Con{M.Still{}, r} Nil{} 0n:
      {==}
    case Con{+c, +r} Nil{} 1n++j:
      toned_none(M.look(r, j))

def dye_put(cells: +List<M.Cell>, vs: +List<U32>, i: Nat, +c: M.Cell) -> {M.put(dye(cells, vs), i, tone(c, nth(vs, i))) == dye(M.put(cells, i, c), vs) : +List<M.Cell>}:
  match cells vs i:
    case Nil{} vs i:
      {==}
    case Con{d, r} Con{v, s} 0n:
      {==}
    case Con{d, r} Con{v, s} 1n+j:
      Equal.cong(+List<M.Cell>, +List<M.Cell>, t => tone(d, Some{v}) <> t, M.put(dye(r, s), j, tone(c, nth(s, j))), dye(M.put(r, j, c), s), dye_put(r, s, j, c))
    case Con{d, +r} Nil{} 0n:
      %Equal.sym(M.Cell, tone(c, None{}), c, tone_none(c)) : {_ <> r == c <> r : +List<M.Cell>}
      {==}
    case Con{+d, +r} Nil{} 1n++j:
      %Equal.sym(M.Cell, tone(c, None{}), c, tone_none(c)) : {d <> M.put(r, j, _) == d <> M.put(r, j, c) : +List<M.Cell>}
      {==}

def set_word(vs: +List<U32>, i: Nat, u: U32) -> +List<U32>:
  List.set(&2, U32, vs, i, u)

def dye_new(cells: +List<M.Cell>, vs: +List<U32>, i: Nat, +c: M.Cell, +u: U32, +v: U32, +e: {nth(vs, i) == Some{v} : Maybe<&2, U32>}) ->
    {M.put(dye(cells, vs), i, tone(c, Some{u})) == dye(M.put(cells, i, c), set_word(vs, i, u)) : +List<M.Cell>}:
  match cells vs i:
    case Nil{} vs i:
      {==}
    case Con{d, r} Con{w, s} 0n:
      {==}
    case Con{d, r} Con{w, s} 1n+j:
      Equal.cong(+List<M.Cell>, +List<M.Cell>, t => tone(d, Some{w}) <> t, M.put(dye(r, s), j, tone(c, Some{u})), dye(M.put(r, j, c), set_word(s, j, u)), dye_new(r, s, j, c, u, v, e))
    case Con{+d, +r} Nil{} +i:
      Empty.absurd({M.put(d <> r, i, tone(c, Some{u})) == dye(M.put(d <> r, i, c), set_word(Nil{}, i, u)) : +List<M.Cell>}, none_some(U32, v, e))

def dyed(w: M.Work, vs: +List<U32>) -> M.Work:
  match w:
    case M.Work{cells, done, todo, sold, wrong, lost}:
      M.Work{dye(cells, vs), done, todo, sold, wrong, lost}

def dyed_if(o: Maybe<&2, M.Work>, vs: +List<U32>) -> Maybe<&2, M.Work>:
  match o:
    case Some{w}:
      Some{dyed(w, vs)}
    case None{}:
      None{}

def coal_tone(room: Bool, a: Nat, b: Nat, m: Nat, p: U32, t: Nat, v: Maybe<&2, U32>) ->
    {M.add_coal(room, a, b, m, word_or(p, v), t) == toned(M.add_coal(room, a, b, m, p, t), v) : Maybe<&2, M.Cell>}:
  match room v:
    case True{} Some{x}:
      {==}
    case True{} None{}:
      {==}
    case False{} v:
      {==}

def sand_tone(room: Bool, a: Nat, b: Nat, m: Nat, p: U32, t: Nat, v: Maybe<&2, U32>) ->
    {M.add_sand(room, a, b, m, word_or(p, v), t) == toned(M.add_sand(room, a, b, m, p, t), v) : Maybe<&2, M.Cell>}:
  match room v:
    case True{} Some{x}:
      {==}
    case True{} None{}:
      {==}
    case False{} v:
      {==}

def woken_tone(low: U32, l: Maybe<&2, M.Load>, v: Maybe<&2, U32>) -> {M.woken(low, l) == toned(M.woken(low, l), v) : Maybe<&2, M.Cell>}:
  match l:
    case Some{x}:
      {==}
    case None{}:
      {==}

def enter_tone(free: Bool, l: M.Load, x: M.Item, y: U32, low: U32, v: Maybe<&2, U32>) -> {M.enter(free, l, x, y, low) == toned(M.enter(free, l, x, y, low), v) : Maybe<&2, M.Cell>}:
  match free:
    case True{}:
      woken_tone(low, M.push(l, x, y), v)
    case False{}:
      {==}

def receive_tone(c: M.Cell, v: Maybe<&2, U32>, +side: Bool, x: M.Item) -> {M.receive(tone(c, v), side, x) == toned(M.receive(c, side, x), v) : Maybe<&2, M.Cell>}:
  match c v x:
    case M.Smelt{+a, b, m, p, t} Some{y} M.Coal{}:
      coal_tone(Nat.is_lt(a, 10n), a, b, m, p, t, Some{y})
    case M.Smelt{+a, b, m, p, t} None{} M.Coal{}:
      coal_tone(Nat.is_lt(a, 10n), a, b, m, p, t, None{})
    case M.Smelt{a, +b, m, p, t} Some{y} M.Sand{}:
      sand_tone(Nat.is_lt(b, 10n), a, b, m, p, t, Some{y})
    case M.Smelt{a, +b, m, p, t} None{} M.Sand{}:
      sand_tone(Nat.is_lt(b, 10n), a, b, m, p, t, None{})
    case M.Smelt{a, b, m, p, t} Some{y} M.Silicon{}:
      {==}
    case M.Smelt{a, b, m, p, t} None{} M.Silicon{}:
      {==}
    case M.Belt{l, +w, n} v x:
      enter_tone(M.open(w, side), l, x, M.entry(side), w, v)
    case M.Still{} v x:
      {==}

def work_cells(+a: +List<M.Cell>, +b: +List<M.Cell>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +e: {a == b : +List<M.Cell>}) ->
    {M.Work{a, done, todo, sold, wrong, lost} == M.Work{b, done, todo, sold, wrong, lost} : M.Work}:
  Equal.cong(+List<M.Cell>, M.Work, x => M.Work{x, done, todo, sold, wrong, lost}, a, b, e)

def asleep_tone(c: M.Cell, v: Maybe<&2, U32>) -> {M.asleep(tone(c, v)) == M.asleep(c) : Bool}:
  match c v:
    case M.Smelt{a, b, m, p, t} Some{x}:
      {==}
    case M.Smelt{a, b, m, p, t} None{}:
      {==}
    case M.Belt{l, w, n} v:
      {==}
    case M.Still{} v:
      {==}

def stored_dye(got: Maybe<&2, M.Cell>, +woke: Bool, +i: Nat, w: M.Work, +vs: +List<U32>) ->
    {M.stored(toned(got, nth(vs, i)), woke, i, dyed(w, vs)) == dyed_if(M.stored(got, woke, i, w), vs) : Maybe<&2, M.Work>}:
  match got w:
    case None{} w:
      {==}
    case Some{+c} M.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      Equal.cong(+List<M.Cell>, Maybe<&2, M.Work>, x => Some{M.Work{x, done, M.wake(woke, i, todo), sold, wrong, lost}},
        M.put(dye(cells, vs), i, tone(c, nth(vs, i))), dye(M.put(cells, i, c), vs), dye_put(cells, vs, i, c))

def hand_dye(target: Maybe<&2, M.Cell>, +i: Nat, +side: Bool, +x: M.Item, +w: M.Work, +vs: +List<U32>) ->
    {M.hand(toned(target, nth(vs, i)), i, side, x, dyed(w, vs)) == dyed_if(M.hand(target, i, side, x, w), vs) : Maybe<&2, M.Work>}:
  match target:
    case None{}:
      {==}
    case Some{+c}:
      +v = {nth(vs, i) : Maybe<&2, U32>}
      %Equal.sym(Maybe<&2, M.Cell>, M.receive(tone(c, v), side, x), toned(M.receive(c, side, x), v), receive_tone(c, v, side, x)) :
        {M.stored(_, M.asleep(tone(c, v)), i, dyed(w, vs)) == dyed_if(M.stored(M.receive(c, side, x), M.asleep(c), i, w), vs) : Maybe<&2, M.Work>}
      %Equal.sym(Bool, M.asleep(tone(c, v)), M.asleep(c), asleep_tone(c, v)) :
        {M.stored(toned(M.receive(c, side, x), v), _, i, dyed(w, vs)) == dyed_if(M.stored(M.receive(c, side, x), M.asleep(c), i, w), vs) : Maybe<&2, M.Work>}
      stored_dye(M.receive(c, side, x), M.asleep(c), i, w, vs)

def ship_dye(x: M.Item, w: M.Work, +vs: +List<U32>) -> {M.ship(x, dyed(w, vs)) == dyed(M.ship(x, w), vs) : M.Work}:
  match x w:
    case M.Silicon{} M.Work{cells, done, todo, sold, wrong, lost}:
      {==}
    case M.Coal{} M.Work{cells, done, todo, sold, wrong, lost}:
      {==}
    case M.Sand{} M.Work{cells, done, todo, sold, wrong, lost}:
      {==}

def offer_dye(exit: M.Exit, +x: M.Item, w: M.Work, +vs: +List<U32>) -> {M.offer(exit, x, dyed(w, vs)) == dyed_if(M.offer(exit, x, w), vs) : Maybe<&2, M.Work>}:
  match exit w:
    case M.Wall{} w:
      {==}
    case M.Sink{} +w:
      Equal.cong(M.Work, Maybe<&2, M.Work>, y => Some{y}, M.ship(x, dyed(w, vs)), dyed(M.ship(x, w), vs), ship_dye(x, w, vs))
    case M.Into{+i, +side} M.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      %Equal.sym(Maybe<&2, M.Cell>, M.look(dye(cells, vs), i), toned(M.look(cells, i), nth(vs, i)), dye_look(cells, vs, i)) :
        {M.hand(_, i, side, x, M.Work{dye(cells, vs), done, todo, sold, wrong, lost}) ==
          dyed_if(M.hand(M.look(cells, i), i, side, x, M.Work{cells, done, todo, sold, wrong, lost}), vs) : Maybe<&2, M.Work>}
      hand_dye(M.look(cells, i), i, side, x, M.Work{cells, done, todo, sold, wrong, lost}, vs)

def low_tone(c: Maybe<&2, M.Cell>, v: Maybe<&2, U32>) -> {M.low_of(toned(c, v)) == M.low_of(c) : U32}:
  match c v:
    case None{} v:
      {==}
    case Some{M.Belt{l, w, n}} v:
      {==}
    case Some{M.Smelt{a, b, m, p, t}} Some{x}:
      {==}
    case Some{M.Smelt{a, b, m, p, t}} None{}:
      {==}
    case Some{M.Still{}} v:
      {==}

def next_low_dye(exit: M.Exit, +cells: +List<M.Cell>, +vs: +List<U32>) -> {M.next_low(exit, dye(cells, vs)) == M.next_low(exit, cells) : U32}:
  match exit:
    case M.Wall{}:
      {==}
    case M.Sink{}:
      {==}
    case M.Into{+i, side}:
      %Equal.sym(Maybe<&2, M.Cell>, M.look(dye(cells, vs), i), toned(M.look(cells, i), nth(vs, i)), dye_look(cells, vs, i)) :
        {M.low_of(_) == M.low_of(M.look(cells, i)) : U32}
      low_tone(M.look(cells, i), nth(vs, i))

def limit_dye(aligned: Bool, +exit: M.Exit, +cells: +List<M.Cell>, +vs: +List<U32>) -> {M.limit(aligned, exit, dye(cells, vs)) == M.limit(aligned, exit, cells) : U32}:
  match aligned:
    case True{}:
      Equal.cong(U32, U32, y => M.rounded((M.one() - M.above(M.gap(), y) : U32)), M.next_low(exit, dye(cells, vs)), M.next_low(exit, cells), next_low_dye(exit, cells, vs))
    case False{}:
      {==}

def exits_dye(end: Bool, +exit: M.Exit, +x: M.Item, +w: M.Work, +vs: +List<U32>) -> {M.exits(end, exit, x, dyed(w, vs)) == dyed_if(M.exits(end, exit, x, w), vs) : Maybe<&2, M.Work>}:
  match end:
    case True{}:
      offer_dye(exit, x, w, vs)
    case False{}:
      {==}

# A cell that was just updated, and the work with it.
def shaded(r: M.Moved, v: Maybe<&2, U32>, vs: +List<U32>) -> M.Moved:
  match r:
    case M.Moved{c, w}:
      M.Moved{tone(c, v), dyed(w, vs)}

def one_dye(left: Maybe<&2, M.Work>, a: M.Item, +p: U32, w: M.Work, +vs: +List<U32>, v: Maybe<&2, U32>) ->
    {M.one.go(dyed_if(left, vs), a, p, dyed(w, vs)) == shaded(M.one.go(left, a, p, w), v, vs) : M.Moved}:
  match left:
    case Some{x}:
      {==}
    case None{}:
      {==}

def move1_dye(+a: M.Item, +p: U32, +exit: M.Exit, +w: M.Work, +vs: +List<U32>, +v: Maybe<&2, U32>) -> {M.move1(a, p, exit, dyed(w, vs)) == shaded(M.move1(a, p, exit, w), v, vs) : M.Moved}:
  %Equal.sym(Maybe<&2, M.Work>, M.leave(p, exit, a, dyed(w, vs)), dyed_if(M.leave(p, exit, a, w), vs), exits_dye(U32.is_le(M.one(), p), exit, a, w, vs)) :
    {M.one.go(_, a, p, dyed(w, vs)) == shaded(M.one.go(M.leave(p, exit, a, w), a, p, w), v, vs) : M.Moved}
  one_dye(M.leave(p, exit, a, w), a, p, w, vs, v)

def two_dye(left: Maybe<&2, M.Work>, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +speed: U32, +limit: U32, +exit: M.Exit, w: M.Work, +vs: +List<U32>, +v: Maybe<&2, U32>) ->
    {M.two.go(dyed_if(left, vs), a, p, b, q, speed, limit, exit, dyed(w, vs)) == shaded(M.two.go(left, a, p, b, q, speed, limit, exit, w), v, vs) : M.Moved}:
  match left:
    case Some{+x}:
      move1_dye(b, M.lead(q, speed, limit), exit, x, vs, v)
    case None{}:
      {==}

def move2_dye(+a: M.Item, +p: U32, +b: M.Item, +q: U32, +speed: U32, +limit: U32, +exit: M.Exit, +w: M.Work, +vs: +List<U32>, +v: Maybe<&2, U32>) ->
    {M.move2(a, p, b, q, speed, limit, exit, dyed(w, vs)) == shaded(M.move2(a, p, b, q, speed, limit, exit, w), v, vs) : M.Moved}:
  %Equal.sym(Maybe<&2, M.Work>, M.leave(p, exit, a, dyed(w, vs)), dyed_if(M.leave(p, exit, a, w), vs), exits_dye(U32.is_le(M.one(), p), exit, a, w, vs)) :
    {M.two.go(_, a, p, b, q, speed, limit, exit, dyed(w, vs)) == shaded(M.two.go(M.leave(p, exit, a, w), a, p, b, q, speed, limit, exit, w), v, vs) : M.Moved}
  two_dye(M.leave(p, exit, a, w), a, p, b, q, speed, limit, exit, w, vs, v)

def three_dye(left: Maybe<&2, M.Work>, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +c: M.Item, +r: U32, +speed: U32, +limit: U32, +exit: M.Exit, w: M.Work, +vs: +List<U32>, +v: Maybe<&2, U32>) ->
    {M.three.go(dyed_if(left, vs), a, p, b, q, c, r, speed, limit, exit, dyed(w, vs)) == shaded(M.three.go(left, a, p, b, q, c, r, speed, limit, exit, w), v, vs) : M.Moved}:
  match left:
    case Some{+x}:
      move2_dye(b, M.lead(q, speed, limit), c, r, speed, limit, exit, x, vs, v)
    case None{}:
      {==}

def move3_dye(+a: M.Item, +p: U32, +b: M.Item, +q: U32, +c: M.Item, +r: U32, +speed: U32, +limit: U32, +exit: M.Exit, +w: M.Work, +vs: +List<U32>, +v: Maybe<&2, U32>) ->
    {M.move3(a, p, b, q, c, r, speed, limit, exit, dyed(w, vs)) == shaded(M.move3(a, p, b, q, c, r, speed, limit, exit, w), v, vs) : M.Moved}:
  %Equal.sym(Maybe<&2, M.Work>, M.leave(p, exit, a, dyed(w, vs)), dyed_if(M.leave(p, exit, a, w), vs), exits_dye(U32.is_le(M.one(), p), exit, a, w, vs)) :
    {M.three.go(_, a, p, b, q, c, r, speed, limit, exit, dyed(w, vs)) == shaded(M.three.go(M.leave(p, exit, a, w), a, p, b, q, c, r, speed, limit, exit, w), v, vs) : M.Moved}
  three_dye(M.leave(p, exit, a, w), a, p, b, q, c, r, speed, limit, exit, w, vs, v)

def roll_dye(load: M.Load, +nap: Nat, +speed: U32, +exit: M.Exit, +limit: U32, +w: M.Work, +vs: +List<U32>, +v: Maybe<&2, U32>) ->
    {M.roll(load, nap, speed, exit, limit, dyed(w, vs)) == shaded(M.roll(load, nap, speed, exit, limit, w), v, vs) : M.Moved}:
  match load:
    case M.Empty{}:
      {==}
    case M.One{+a, +p}:
      move1_dye(a, M.lead(p, speed, limit), exit, w, vs, v)
    case M.Two{+a, +p, +b, +q}:
      move2_dye(a, M.lead(p, speed, limit), b, q, speed, limit, exit, w, vs, v)
    case M.Three{+a, +p, +b, +q, +c, +r}:
      move3_dye(a, M.lead(p, speed, limit), b, q, c, r, speed, limit, exit, w, vs, v)

# ---- Smelters under other clocks ----

def dyed_sent(o: Maybe<&2, M.Sent>, vs: +List<U32>) -> Maybe<&2, M.Sent>:
  match o:
    case Some{M.Sent{t, w}}:
      Some{M.Sent{t, dyed(w, vs)}}
    case None{}:
      None{}

def due_dye(now: Bool, +exit: M.Exit, +w: M.Work, +vs: +List<U32>) -> {M.due(now, exit, dyed(w, vs)) == dyed_if(M.due(now, exit, w), vs) : Maybe<&2, M.Work>}:
  match now:
    case True{}:
      offer_dye(exit, M.Silicon{}, w, vs)
    case False{}:
      {==}

def try_dye(sent: Maybe<&2, M.Work>, +k: Nat, +rest: +List<M.Exit>, +turn: Nat, +late: Bool, +w: M.Work, +vs: +List<U32>,
  +e: {M.seek(rest, 1n+k, turn, late, dyed(w, vs)) == dyed_sent(M.seek(rest, 1n+k, turn, late, w), vs) : Maybe<&2, M.Sent>}) ->
    {M.try(dyed_if(sent, vs), k, u => M.seek(rest, 1n+k, turn, late, dyed(w, vs))) ==
      dyed_sent(M.try(sent, k, u => M.seek(rest, 1n+k, turn, late, w)), vs) : Maybe<&2, M.Sent>}:
  match sent:
    case Some{x}:
      {==}
    case None{}:
      e

def seek_dye(outs: +List<M.Exit>, +k: Nat, +turn: Nat, +late: Bool, +w: M.Work, +vs: +List<U32>) ->
    {M.seek(outs, k, turn, late, dyed(w, vs)) == dyed_sent(M.seek(outs, k, turn, late, w), vs) : Maybe<&2, M.Sent>}:
  match outs:
    case Nil{}:
      {==}
    case Con{+e, +rest}:
      +now = {Bool.not(Bool.xor(Nat.is_le(turn, k), late)) : Bool}
      %Equal.sym(Maybe<&2, M.Work>, M.due(now, e, dyed(w, vs)), dyed_if(M.due(now, e, w), vs), due_dye(now, e, w, vs)) :
        {M.try(_, k, u => M.seek(rest, 1n+k, turn, late, dyed(w, vs))) ==
          dyed_sent(M.try(M.due(now, e, w), k, u => M.seek(rest, 1n+k, turn, late, w)), vs) : Maybe<&2, M.Sent>}
      try_dye(M.due(now, e, w), k, rest, turn, late, w, vs, seek_dye(rest, 1n+k, turn, late, w, vs))

def early_dye(found: Maybe<&2, M.Sent>, +outs: +List<M.Exit>, +turn: Nat, +w: M.Work, +vs: +List<U32>) ->
    {M.or_early(dyed_sent(found, vs), outs, turn, dyed(w, vs)) == dyed_sent(M.or_early(found, outs, turn, w), vs) : Maybe<&2, M.Sent>}:
  match found:
    case Some{M.Sent{t, x}}:
      {==}
    case None{}:
      seek_dye(outs, 0n, turn, False{}, w, vs)

def unload_dye(+outs: +List<M.Exit>, +turn: Nat, +w: M.Work, +vs: +List<U32>) -> {M.unload(outs, turn, dyed(w, vs)) == dyed_sent(M.unload(outs, turn, w), vs) : Maybe<&2, M.Sent>}:
  %Equal.sym(Maybe<&2, M.Sent>, M.seek(outs, 0n, turn, True{}, dyed(w, vs)), dyed_sent(M.seek(outs, 0n, turn, True{}, w), vs), seek_dye(outs, 0n, turn, True{}, w, vs)) :
    {M.or_early(_, outs, turn, dyed(w, vs)) == dyed_sent(M.or_early(M.seek(outs, 0n, turn, True{}, w), outs, turn, w), vs) : Maybe<&2, M.Sent>}
  early_dye(M.seek(outs, 0n, turn, True{}, w), outs, turn, w, vs)

def crafted_dye(out: Maybe<&2, M.Sent>, a: Nat, b: Nat, m: Nat, p: U32, q: U32, t: Nat, w: M.Work, +vs: +List<U32>) ->
    {M.crafted(dyed_sent(out, vs), a, b, m, q, t, dyed(w, vs)) == shaded(M.crafted(out, a, b, m, p, t, w), Some{q}, vs) : M.Moved}:
  match out:
    case Some{M.Sent{u, x}}:
      {==}
    case None{}:
      {==}

def dumped_dye(out: Maybe<&2, M.Sent>, a: Nat, b: Nat, m: Nat, p: U32, q: U32, t: Nat, w: M.Work, +vs: +List<U32>) ->
    {M.dumped(dyed_sent(out, vs), a, b, m, q, t, dyed(w, vs)) == shaded(M.dumped(out, a, b, m, p, t, w), Some{q}, vs) : M.Moved}:
  match out:
    case Some{M.Sent{u, x}}:
      {==}
    case None{}:
      {==}

def dump_dye(fire: Bool, +outs: +List<M.Exit>, r: M.Moved, +q: U32, +vs: +List<U32>) -> {M.dump(fire, outs, shaded(r, Some{q}, vs)) == shaded(M.dump(fire, outs, r), Some{q}, vs) : M.Moved}:
  match fire r:
    case False{} r:
      {==}
    case True{} M.Moved{M.Smelt{+a, +b, 1n++m, +p, +t}, +w}:
      %Equal.sym(Maybe<&2, M.Sent>, M.unload(outs, t, dyed(w, vs)), dyed_sent(M.unload(outs, t, w), vs), unload_dye(outs, t, w, vs)) :
        {M.dumped(_, a, b, m, q, t, dyed(w, vs)) == shaded(M.dumped(M.unload(outs, t, w), a, b, m, p, t, w), Some{q}, vs) : M.Moved}
      dumped_dye(M.unload(outs, t, w), a, b, m, p, q, t, w, vs)
    case True{} M.Moved{M.Smelt{a, b, 0n, p, t}, w}:
      {==}
    case True{} M.Moved{M.Belt{l, y, n}, w}:
      {==}
    case True{} M.Moved{M.Still{}, w}:
      {==}

# A craft goes on or ends alike for p and q, if it does so for both.
def heat_dye(b: Bool, +a: Nat, +s: Nat, +m: Nat, +p: U32, +q: U32, +t: Nat, +outs: +List<M.Exit>, +w: M.Work, +vs: +List<U32>) ->
    {M.heat(b, a, s, m, q, M.one(), t, outs, dyed(w, vs)) == shaded(M.heat(b, a, s, m, p, M.one(), t, outs, w), Some{M.within(M.pick(b, q, (q - M.one() : U32)))}, vs) : M.Moved}:
  match b:
    case True{}:
      {==}
    case False{}:
      %Equal.sym(Maybe<&2, M.Sent>, M.unload(outs, t, dyed(w, vs)), dyed_sent(M.unload(outs, t, w), vs), unload_dye(outs, t, w, vs)) :
        {M.crafted(_, a, s, m, M.within((q - M.one() : U32)), t, dyed(w, vs)) ==
          shaded(M.crafted(M.unload(outs, t, w), a, s, m, M.within((p - M.one() : U32)), t, w), Some{M.within((q - M.one() : U32))}, vs) : M.Moved}
      crafted_dye(M.unload(outs, t, w), a, s, m, M.within((p - M.one() : U32)), M.within((q - M.one() : U32)), t, w, vs)

def not_same(+a: Bool, b: Bool, e: {Bool.not(a) == Bool.not(b) : Bool}) -> {a == b : Bool}:
  match a b:
    case True{} True{}:
      {==}
    case False{} False{}:
      {==}
    case True{} False{}:
      Equal.sym(Bool, False{}, True{}, e)
    case False{} True{}:
      Equal.sym(Bool, True{}, False{}, e)

def full_heat(+a: Nat, +s: Nat, +m: Nat, +p: U32, +q: U32, +t: Nat, +outs: +List<M.Exit>, +w: M.Work, +vs: +List<U32>, +e: {ends(q) == ends(p) : Bool}) ->
    {M.heat(U32.is_lt(stepped(q), M.one()), a, s, m, stepped(q), M.one(), t, outs, dyed(w, vs)) ==
      shaded(M.heat(U32.is_lt(stepped(p), M.one()), a, s, m, stepped(p), M.one(), t, outs, w), Some{pace(M.Float{}, q)}, vs) : M.Moved}:
  %not_same(U32.is_lt(stepped(q), M.one()), U32.is_lt(stepped(p), M.one()), e) :
    {M.heat(U32.is_lt(stepped(q), M.one()), a, s, m, stepped(q), M.one(), t, outs, dyed(w, vs)) ==
      shaded(M.heat(_, a, s, m, stepped(p), M.one(), t, outs, w), Some{pace(M.Float{}, q)}, vs) : M.Moved}
  heat_dye(U32.is_lt(stepped(q), M.one()), a, s, m, stepped(p), stepped(q), t, outs, w, vs)

# ---- One update under other clocks ----

# A clock as `mark` sets it: not updated yet in this tick.
def marked(+p: U32) -> Bool:
  U32.is_eq(p, 0) || U32.is_eq(p, 536870911)

# An update the check can follow: a belt, a dead block, or a smelter that crafts
# at full speed and was not updated before in this tick.
def at_work(on: Bool, coal: Nat, sand: Nat, +made: Nat, +p: U32, +gain: U32, +full: U32) -> Bool:
  match coal sand:
    case 1n+c 2n+s:
      (on && Nat.is_lt(made, 10n)) && (U32.is_eq(gain, 13421773) && (U32.is_eq(full, M.one()) && marked(p)))
    case _ _:
      False{}

def in_order(part: Maybe<&2, M.Part>, cell: Maybe<&2, M.Cell>) -> Bool:
  match part cell:
    case Some{M.Track{speed, exit, aligned}} Some{M.Belt{load, low, nap}}:
      True{}
    case Some{M.Fixed{}} Some{M.Still{}}:
      True{}
    case Some{M.Oven{on, gain, full, outs}} Some{M.Smelt{coal, sand, made, p, turn}}:
      at_work(on, coal, sand, made, p, gain, full)
    case _ _:
      False{}

def set_next(o: Maybe<&2, U32>, vs: +List<U32>, i: Nat) -> +List<U32>:
  match o:
    case Some{v}:
      set_word(vs, i, pace(M.Float{}, v))
    case None{}:
      vs

# The words after cell i was updated.
def hues(part: Maybe<&2, M.Part>, +vs: +List<U32>, +i: Nat) -> +List<U32>:
  match part:
    case Some{M.Oven{on, gain, full, outs}}:
      set_next(nth(vs, i), vs, i)
    case o:
      vs

# The cell's clock and the word for it end their crafts together.
def InStep(cell: Maybe<&2, M.Cell>, o: Maybe<&2, U32>) -> Data:
  match cell o:
    case Some{M.Smelt{a, b, m, p, t}} Some{q}:
      {ends(q) == ends(p) : Bool}
    case Some{M.Smelt{a, b, m, p, t}} None{}:
      Empty
    case _ _:
      Unit

def requeue_dye(gone: Bool, +c: M.Cell, +i: Nat, w: M.Work, +vs: +List<U32>, +us: +List<U32>, +v: Maybe<&2, U32>,
  e: @+cells:+List<M.Cell> -> {M.put(dye(cells, vs), i, tone(c, v)) == dye(M.put(cells, i, c), us) : +List<M.Cell>}) ->
    {M.requeue(gone, tone(c, v), i, dyed(w, vs)) == dyed(M.requeue(gone, c, i, w), us) : M.Work}:
  match gone w:
    case True{} M.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      work_cells(M.put(dye(cells, vs), i, tone(c, v)), dye(M.put(cells, i, c), us), done, M.swap(todo), sold, wrong, lost, e(cells))
    case False{} M.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      work_cells(M.put(dye(cells, vs), i, tone(c, v)), dye(M.put(cells, i, c), us), i <> done, todo, sold, wrong, lost, e(cells))

def settle_dye(r: M.Moved, +i: Nat, +vs: +List<U32>, +us: +List<U32>, +v: Maybe<&2, U32>,
  e: @+c:M.Cell -> @+cells:+List<M.Cell> -> {M.put(dye(cells, vs), i, tone(c, v)) == dye(M.put(cells, i, c), us) : +List<M.Cell>}) ->
    {M.settle(i, shaded(r, v, vs)) == dyed(M.settle(i, r), us) : M.Work}:
  match r:
    case M.Moved{+c, +w}:
      %Equal.sym(Bool, M.asleep(tone(c, v)), M.asleep(c), asleep_tone(c, v)) :
        {M.requeue(_, tone(c, v), i, dyed(w, vs)) == dyed(M.requeue(M.asleep(c), c, i, w), us) : M.Work}
      requeue_dye(M.asleep(c), c, i, w, vs, us, v, e(c))

def track_dye(+load: M.Load, +low: U32, +nap: Nat, +speed: U32, +exit: M.Exit, +aligned: Bool, +fire: Bool, w: M.Work, +vs: +List<U32>, +v: Maybe<&2, U32>) ->
    {M.update(Some{M.Track{speed, exit, aligned}}, M.Belt{load, low, nap}, fire, dyed(w, vs)) ==
      shaded(M.update(Some{M.Track{speed, exit, aligned}}, M.Belt{load, low, nap}, fire, w), v, vs) : M.Moved}:
  match w:
    case M.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      %Equal.sym(U32, M.limit(aligned, exit, dye(cells, vs)), M.limit(aligned, exit, cells), limit_dye(aligned, exit, cells, vs)) :
        {M.roll(load, nap, speed, exit, _, M.Work{dye(cells, vs), done, todo, sold, wrong, lost}) ==
          shaded(M.roll(load, nap, speed, exit, M.limit(aligned, exit, cells), M.Work{cells, done, todo, sold, wrong, lost}), v, vs) : M.Moved}
      roll_dye(load, nap, speed, exit, M.limit(aligned, exit, cells), M.Work{cells, done, todo, sold, wrong, lost}, vs, v)

def cook_dye(+ready: Bool, +a: Nat, +s: Nat, +m: Nat, +p: U32, +q: U32, +t: Nat, +gain: U32, +full: U32, +outs: +List<M.Exit>, +w: M.Work, +vs: +List<U32>,
  +r: M.Yes(ready), +g: {gain == 13421773 : U32}, +f: {full == M.one() : U32}, +e: {ends(q) == ends(p) : Bool}) ->
    {M.cook(ready, 1n+a, 2n+s, m, q, t, gain, full, outs, dyed(w, vs)) == shaded(M.cook(ready, 1n+a, 2n+s, m, p, t, gain, full, outs, w), Some{pace(M.Float{}, q)}, vs) : M.Moved}:
  %Equal.sym(Bool, ready, True{}, r) : {M.cook(_, 1n+a, 2n+s, m, q, t, gain, full, outs, dyed(w, vs)) == shaded(M.cook(_, 1n+a, 2n+s, m, p, t, gain, full, outs, w), Some{pace(M.Float{}, q)}, vs) : M.Moved}
  %Equal.sym(U32, gain, 13421773, g) : {M.cook(True{}, 1n+a, 2n+s, m, q, t, _, full, outs, dyed(w, vs)) == shaded(M.cook(True{}, 1n+a, 2n+s, m, p, t, _, full, outs, w), Some{pace(M.Float{}, q)}, vs) : M.Moved}
  %Equal.sym(U32, full, M.one(), f) : {M.cook(True{}, 1n+a, 2n+s, m, q, t, 13421773, _, outs, dyed(w, vs)) == shaded(M.cook(True{}, 1n+a, 2n+s, m, p, t, 13421773, _, outs, w), Some{pace(M.Float{}, q)}, vs) : M.Moved}
  full_heat(a, s, m, p, q, t, outs, w, vs, e)

def oven_dye(+on: Bool, coal: Nat, sand: Nat, +m: Nat, +p: U32, +q: U32, +t: Nat, +gain: U32, +full: U32, +outs: +List<M.Exit>, +fire: Bool, +w: M.Work, +vs: +List<U32>,
  +ok: M.Yes(at_work(on, coal, sand, m, p, gain, full)), +e: {ends(q) == ends(p) : Bool}) ->
    {M.update(Some{M.Oven{on, gain, full, outs}}, M.Smelt{coal, sand, m, q, t}, fire, dyed(w, vs)) ==
      shaded(M.update(Some{M.Oven{on, gain, full, outs}}, M.Smelt{coal, sand, m, p, t}, fire, w), Some{pace(M.Float{}, q)}, vs) : M.Moved}:
  match coal sand:
    case 1n++a 2n++s:
      +u = {on && Nat.is_lt(m, 10n) : Bool}
      +g = {U32.is_eq(gain, 13421773) : Bool}
      +f = {U32.is_eq(full, M.one()) : Bool}
      +o2 = {M.right(u, g && (f && marked(p)), ok) : M.Yes(g && (f && marked(p)))}
      +c = {cook_dye(u, a, s, m, p, q, t, gain, full, outs, w, vs, M.left(u, g && (f && marked(p)), ok),
        M.u32_sound(gain, 13421773, M.left(g, f && marked(p), o2)), M.u32_sound(full, M.one(), M.left(f, marked(p), M.right(g, f && marked(p), o2))), e) :
        {M.cook(u, 1n+a, 2n+s, m, q, t, gain, full, outs, dyed(w, vs)) == shaded(M.cook(u, 1n+a, 2n+s, m, p, t, gain, full, outs, w), Some{pace(M.Float{}, q)}, vs) : M.Moved}}
      %Equal.sym(M.Moved, M.cook(u, 1n+a, 2n+s, m, q, t, gain, full, outs, dyed(w, vs)), shaded(M.cook(u, 1n+a, 2n+s, m, p, t, gain, full, outs, w), Some{pace(M.Float{}, q)}, vs), c) :
        {M.dump(fire, outs, _) == shaded(M.dump(fire, outs, M.cook(u, 1n+a, 2n+s, m, p, t, gain, full, outs, w)), Some{pace(M.Float{}, q)}, vs) : M.Moved}
      dump_dye(fire, outs, M.cook(u, 1n+a, 2n+s, m, p, t, gain, full, outs, w), pace(M.Float{}, q), vs)
    case 0n s:
      Empty.absurd({M.update(Some{M.Oven{on, gain, full, outs}}, M.Smelt{0n, s, m, q, t}, fire, dyed(w, vs)) ==
        shaded(M.update(Some{M.Oven{on, gain, full, outs}}, M.Smelt{0n, s, m, p, t}, fire, w), Some{pace(M.Float{}, q)}, vs) : M.Moved}, M.clash(ok))
    case 1n+a 0n:
      Empty.absurd({M.update(Some{M.Oven{on, gain, full, outs}}, M.Smelt{1n+a, 0n, m, q, t}, fire, dyed(w, vs)) ==
        shaded(M.update(Some{M.Oven{on, gain, full, outs}}, M.Smelt{1n+a, 0n, m, p, t}, fire, w), Some{pace(M.Float{}, q)}, vs) : M.Moved}, M.clash(ok))
    case 1n+a 1n:
      Empty.absurd({M.update(Some{M.Oven{on, gain, full, outs}}, M.Smelt{1n+a, 1n, m, q, t}, fire, dyed(w, vs)) ==
        shaded(M.update(Some{M.Oven{on, gain, full, outs}}, M.Smelt{1n+a, 1n, m, p, t}, fire, w), Some{pace(M.Float{}, q)}, vs) : M.Moved}, M.clash(ok))

def set_at(+o: Maybe<&2, U32>, +vs: +List<U32>, +i: Nat, +q: U32, +n: {o == Some{q} : Maybe<&2, U32>}) -> {set_word(vs, i, pace(M.Float{}, q)) == set_next(o, vs, i) : +List<U32>}:
  %Equal.sym(Maybe<&2, U32>, o, Some{q}, n) : {set_word(vs, i, pace(M.Float{}, q)) == set_next(_, vs, i) : +List<U32>}
  {==}

def Changed(+part: Maybe<&2, M.Part>, +cell: Maybe<&2, M.Cell>, +i: Nat, +fire: Bool, +w: M.Work, +vs: +List<U32>, +o: Maybe<&2, U32>) -> Data:
  {M.visit(toned(cell, o), part, i, fire, dyed(w, vs)) == dyed(M.visit(cell, part, i, fire, w), hues(part, vs, i)) : M.Work}

# An update in order comes out the same under other clocks, the words having
# moved on if it was a smelter's.
def visit_dye(part: Maybe<&2, M.Part>, cell: Maybe<&2, M.Cell>, +i: Nat, +fire: Bool, +w: M.Work, +vs: +List<U32>, +o: Maybe<&2, U32>, +n: {nth(vs, i) == o : Maybe<&2, U32>},
  +ok: M.Yes(in_order(part, cell)), +h: InStep(cell, o)) ->
    {M.visit(toned(cell, o), part, i, fire, dyed(w, vs)) == dyed(M.visit(cell, part, i, fire, w), hues(part, vs, i)) : M.Work}:
  match part cell o:
    case Some{M.Track{+speed, +exit, +aligned}} Some{M.Belt{+load, +low, +nap}} +o:
      +r = {M.update(Some{M.Track{speed, exit, aligned}}, M.Belt{load, low, nap}, fire, w) : M.Moved}
      %Equal.sym(M.Moved, M.update(Some{M.Track{speed, exit, aligned}}, M.Belt{load, low, nap}, fire, dyed(w, vs)), shaded(r, o, vs), track_dye(load, low, nap, speed, exit, aligned, fire, w, vs, o)) :
        {M.settle(i, _) == dyed(M.settle(i, r), vs) : M.Work}
      settle_dye(r, i, vs, vs, o, +c => +cells => (%n : {M.put(dye(cells, vs), i, tone(c, _)) == dye(M.put(cells, i, c), vs) : +List<M.Cell>}
        dye_put(cells, vs, i, c)))
    case Some{M.Fixed{}} Some{M.Still{}} +o:
      settle_dye(M.Moved{M.Still{}, w}, i, vs, vs, o, +c => +cells => (%n : {M.put(dye(cells, vs), i, tone(c, _)) == dye(M.put(cells, i, c), vs) : +List<M.Cell>}
        dye_put(cells, vs, i, c)))
    case Some{M.Oven{+on, +gain, +full, +outs}} Some{M.Smelt{+a, +b, +m, +p, +t}} Some{+q}:
      +r = {M.update(Some{M.Oven{on, gain, full, outs}}, M.Smelt{a, b, m, p, t}, fire, w) : M.Moved}
      %set_at(nth(vs, i), vs, i, q, n) : {M.visit(Some{M.Smelt{a, b, m, q, t}}, Some{M.Oven{on, gain, full, outs}}, i, fire, dyed(w, vs)) == dyed(M.settle(i, r), _) : M.Work}
      %Equal.sym(M.Moved, M.update(Some{M.Oven{on, gain, full, outs}}, M.Smelt{a, b, m, q, t}, fire, dyed(w, vs)), shaded(r, Some{pace(M.Float{}, q)}, vs), oven_dye(on, a, b, m, p, q, t, gain, full, outs, fire, w, vs, ok, h)) :
        {M.settle(i, _) == dyed(M.settle(i, r), set_word(vs, i, pace(M.Float{}, q))) : M.Work}
      settle_dye(r, i, vs, set_word(vs, i, pace(M.Float{}, q)), Some{pace(M.Float{}, q)}, +c => +cells => dye_new(cells, vs, i, c, pace(M.Float{}, q), q, n))
    case Some{M.Oven{+on, +gain, +full, +outs}} Some{M.Smelt{+a, +b, +m, +p, +t}} None{}:
      Empty.absurd(Changed(Some{M.Oven{on, gain, full, outs}}, Some{M.Smelt{a, b, m, p, t}}, i, fire, w, vs, None{}), h)
    case None{} None{} +o:
      Empty.absurd(Changed(None{}, None{}, i, fire, w, vs, o), M.clash(ok))
    case None{} Some{M.Belt{+load, +low, +nap}} +o:
      Empty.absurd(Changed(None{}, Some{M.Belt{load, low, nap}}, i, fire, w, vs, o), M.clash(ok))
    case None{} Some{M.Smelt{+a, +b, +m, +p, +t}} +o:
      Empty.absurd(Changed(None{}, Some{M.Smelt{a, b, m, p, t}}, i, fire, w, vs, o), M.clash(ok))
    case None{} Some{M.Still{}} +o:
      Empty.absurd(Changed(None{}, Some{M.Still{}}, i, fire, w, vs, o), M.clash(ok))
    case Some{M.Track{+speed, +exit, +aligned}} None{} +o:
      Empty.absurd(Changed(Some{M.Track{speed, exit, aligned}}, None{}, i, fire, w, vs, o), M.clash(ok))
    case Some{M.Track{+speed, +exit, +aligned}} Some{M.Smelt{+a, +b, +m, +p, +t}} +o:
      Empty.absurd(Changed(Some{M.Track{speed, exit, aligned}}, Some{M.Smelt{a, b, m, p, t}}, i, fire, w, vs, o), M.clash(ok))
    case Some{M.Track{+speed, +exit, +aligned}} Some{M.Still{}} +o:
      Empty.absurd(Changed(Some{M.Track{speed, exit, aligned}}, Some{M.Still{}}, i, fire, w, vs, o), M.clash(ok))
    case Some{M.Fixed{}} None{} +o:
      Empty.absurd(Changed(Some{M.Fixed{}}, None{}, i, fire, w, vs, o), M.clash(ok))
    case Some{M.Fixed{}} Some{M.Belt{+load, +low, +nap}} +o:
      Empty.absurd(Changed(Some{M.Fixed{}}, Some{M.Belt{load, low, nap}}, i, fire, w, vs, o), M.clash(ok))
    case Some{M.Fixed{}} Some{M.Smelt{+a, +b, +m, +p, +t}} +o:
      Empty.absurd(Changed(Some{M.Fixed{}}, Some{M.Smelt{a, b, m, p, t}}, i, fire, w, vs, o), M.clash(ok))
    case Some{M.Oven{+on, +gain, +full, +outs}} None{} +o:
      Empty.absurd(Changed(Some{M.Oven{on, gain, full, outs}}, None{}, i, fire, w, vs, o), M.clash(ok))
    case Some{M.Oven{+on, +gain, +full, +outs}} Some{M.Belt{+load, +low, +nap}} +o:
      Empty.absurd(Changed(Some{M.Oven{on, gain, full, outs}}, Some{M.Belt{load, low, nap}}, i, fire, w, vs, o), M.clash(ok))
    case Some{M.Oven{+on, +gain, +full, +outs}} Some{M.Still{}} +o:
      Empty.absurd(Changed(Some{M.Oven{on, gain, full, outs}}, Some{M.Still{}}, i, fire, w, vs, o), M.clash(ok))

# ---- A whole update loop under other clocks ----

# a: the word of a check. b: the real clock now. v: the real clock before the tick.
def Tie(a: U32, b: U32, v: U32) -> Data:
  +x = a
  +y = b
  +z = v
  OneOf(M.Both({marked(x) == True{} : Bool}, M.Both({ends(z) == ends(x) : Bool}, {y == z : U32})), M.Both({marked(x) == False{} : Bool}, {y == pace(M.Float{}, z) : U32}))

def Ties(ks: +List<Bool>, as: +List<U32>, bs: +List<U32>, vs: +List<U32>) -> Data:
  match ks as bs vs:
    case Nil{} Nil{} Nil{} Nil{}:
      Unit
    case Con{k, u} Con{a, r} Con{b, s} Con{v, t}:
      M.Both(Tie(a, b, v), Ties(u, r, s, t))
    case _ _ _ _:
      Empty

def ties_apart(-A: Type, ks: +List<Bool>, as: +List<U32>, bs: +List<U32>, vs: +List<U32>, i: Nat, h: Ties(ks, as, bs, vs), k: Maybe<&2, Bool>,
  +e: {List.get(&2, Bool, ks, i) == k : Maybe<&2, Bool>}, +y: M.Yes(is_some(Bool, k)),
  then: @+a:U32 -> @+b:U32 -> @+v:U32 -> @+x:{nth(as, i) == Some{a} : Maybe<&2, U32>} -> @+y:{nth(bs, i) == Some{b} : Maybe<&2, U32>} -> @+t:Tie(a, b, v) -> A) -> A:
  match ks as bs vs i:
    case Nil{} as bs vs i:
      Empty.absurd(A, M.clash(Equal.trans(Bool, False{}, is_some(Bool, k), True{}, Equal.cong(Maybe<&2, Bool>, Bool, x => is_some(Bool, x), None{}, k, e), y)))
    case Con{q, u} Nil{} bs vs i:
      Empty.absurd(A, h)
    case Con{q, u} Con{a, r} Nil{} vs i:
      Empty.absurd(A, h)
    case Con{q, u} Con{a, r} Con{b, s} Nil{} i:
      Empty.absurd(A, h)
    case Con{q, u} Con{+a, r} Con{+b, s} Con{+v, t} 0n:
      (h1, h2) = h
      then(a, b, v, {==}, {==}, h1)
    case Con{q, u} Con{a, r} Con{b, s} Con{v, t} 1n+j:
      (h1, h2) = h
      ties_apart(A, u, r, s, t, j, h2, k, e, y, then)

def unmark(+a: U32, l: Bool, r: Bool, +el: {U32.is_eq(a, 0) == l : Bool}, +er: {U32.is_eq(a, 536870911) == r : Bool}, +m: M.Yes(l || r)) -> {marked(pace(M.Float{}, a)) == False{} : Bool}:
  match l r:
    case True{} r:
      %Equal.sym(U32, a, 0, M.u32_sound(a, 0, el)) : {marked(pace(M.Float{}, _)) == False{} : Bool}
      {==}
    case False{} True{}:
      %Equal.sym(U32, a, 536870911, M.u32_sound(a, 536870911, er)) : {marked(pace(M.Float{}, _)) == False{} : Bool}
      {==}
    case False{} False{}:
      Empty.absurd({marked(pace(M.Float{}, a)) == False{} : Bool}, M.clash(m))

def pace_unmarked(+a: U32, +m: M.Yes(marked(a))) -> {marked(pace(M.Float{}, a)) == False{} : Bool}:
  unmark(a, U32.is_eq(a, 0), U32.is_eq(a, 536870911), {==}, {==}, m)

def tie_as(+a: U32, +b: U32, +c: U32, +d: U32, +v: U32, +x: {c == a : U32}, +y: {d == b : U32}, t: Tie(c, d, v)) -> Tie(a, b, v):
  %x : Tie(_, b, v)
  %y : Tie(c, _, v)
  t

def tie_next(+a: U32, +b: U32, +v: U32, +m: M.Yes(marked(a)), t: Tie(a, b, v)) -> Tie(pace(M.Float{}, a), pace(M.Float{}, b), v):
  (l, h) = t
  match l:
    case True{}:
      (h1, h2) = h
      (h3, h4) = h2
      (False{}, (pace_unmarked(a, m), Equal.cong(U32, U32, x => pace(M.Float{}, x), b, v, h4)))
    case False{}:
      (h1, h2) = h
      Empty.absurd(Tie(pace(M.Float{}, a), pace(M.Float{}, b), v), A.true_false(Equal.trans(Bool, True{}, marked(a), False{}, Equal.sym(Bool, marked(a), True{}, m), h1)))

def ties_next(ks: +List<Bool>, as: +List<U32>, bs: +List<U32>, vs: +List<U32>, i: Nat, h: Ties(ks, as, bs, vs), +a: U32, +b: U32,
  +x: {nth(as, i) == Some{a} : Maybe<&2, U32>}, +y: {nth(bs, i) == Some{b} : Maybe<&2, U32>}, +m: M.Yes(marked(a))) ->
    Ties(ks, set_word(as, i, pace(M.Float{}, a)), set_word(bs, i, pace(M.Float{}, b)), vs):
  match ks as bs vs i:
    case Nil{} Nil{} Nil{} Nil{} i:
      Unit{}
    case Con{q, u} Con{+c, r} Con{+d, s} Con{+v, t} 0n:
      (h1, h2) = h
      (tie_next(a, b, v, m, tie_as(a, b, c, d, v, some_same(U32, c, a, x), some_same(U32, d, b, y), h1)), h2)
    case Con{q, u} Con{c, r} Con{d, s} Con{v, t} 1n+j:
      (h1, h2) = h
      (h1, ties_next(u, r, s, t, j, h2, a, b, x, y, m))
    case Nil{} Nil{} Nil{} Con{v, t} +i:
      Empty.absurd(Ties(Nil{}, set_word(Nil{}, i, pace(M.Float{}, a)), set_word(Nil{}, i, pace(M.Float{}, b)), v <> t), h)
    case Nil{} Nil{} Con{d, s} Nil{} +i:
      Empty.absurd(Ties(Nil{}, set_word(Nil{}, i, pace(M.Float{}, a)), set_word(d <> s, i, pace(M.Float{}, b)), Nil{}), h)
    case Nil{} Nil{} Con{d, s} Con{v, t} +i:
      Empty.absurd(Ties(Nil{}, set_word(Nil{}, i, pace(M.Float{}, a)), set_word(d <> s, i, pace(M.Float{}, b)), v <> t), h)
    case Nil{} Con{c, r} Nil{} Nil{} +i:
      Empty.absurd(Ties(Nil{}, set_word(c <> r, i, pace(M.Float{}, a)), set_word(Nil{}, i, pace(M.Float{}, b)), Nil{}), h)
    case Nil{} Con{c, r} Nil{} Con{v, t} +i:
      Empty.absurd(Ties(Nil{}, set_word(c <> r, i, pace(M.Float{}, a)), set_word(Nil{}, i, pace(M.Float{}, b)), v <> t), h)
    case Nil{} Con{c, r} Con{d, s} Nil{} +i:
      Empty.absurd(Ties(Nil{}, set_word(c <> r, i, pace(M.Float{}, a)), set_word(d <> s, i, pace(M.Float{}, b)), Nil{}), h)
    case Nil{} Con{c, r} Con{d, s} Con{v, t} +i:
      Empty.absurd(Ties(Nil{}, set_word(c <> r, i, pace(M.Float{}, a)), set_word(d <> s, i, pace(M.Float{}, b)), v <> t), h)
    case Con{q, u} Nil{} Nil{} Nil{} +i:
      Empty.absurd(Ties(q <> u, set_word(Nil{}, i, pace(M.Float{}, a)), set_word(Nil{}, i, pace(M.Float{}, b)), Nil{}), h)
    case Con{q, u} Nil{} Nil{} Con{v, t} +i:
      Empty.absurd(Ties(q <> u, set_word(Nil{}, i, pace(M.Float{}, a)), set_word(Nil{}, i, pace(M.Float{}, b)), v <> t), h)
    case Con{q, u} Nil{} Con{d, s} Nil{} +i:
      Empty.absurd(Ties(q <> u, set_word(Nil{}, i, pace(M.Float{}, a)), set_word(d <> s, i, pace(M.Float{}, b)), Nil{}), h)
    case Con{q, u} Nil{} Con{d, s} Con{v, t} +i:
      Empty.absurd(Ties(q <> u, set_word(Nil{}, i, pace(M.Float{}, a)), set_word(d <> s, i, pace(M.Float{}, b)), v <> t), h)
    case Con{q, u} Con{c, r} Nil{} Nil{} +i:
      Empty.absurd(Ties(q <> u, set_word(c <> r, i, pace(M.Float{}, a)), set_word(Nil{}, i, pace(M.Float{}, b)), Nil{}), h)
    case Con{q, u} Con{c, r} Nil{} Con{v, t} +i:
      Empty.absurd(Ties(q <> u, set_word(c <> r, i, pace(M.Float{}, a)), set_word(Nil{}, i, pace(M.Float{}, b)), v <> t), h)
    case Con{q, u} Con{c, r} Con{d, s} Nil{} +i:
      Empty.absurd(Ties(q <> u, set_word(c <> r, i, pace(M.Float{}, a)), set_word(d <> s, i, pace(M.Float{}, b)), Nil{}), h)

def at_work_marked(+on: Bool, coal: Nat, sand: Nat, +m: Nat, +p: U32, +gain: U32, +full: U32, +ok: M.Yes(at_work(on, coal, sand, m, p, gain, full))) -> M.Yes(marked(p)):
  match coal sand:
    case 1n+a 2n+s:
      +u = {on && Nat.is_lt(m, 10n) : Bool}
      +g = {U32.is_eq(gain, 13421773) : Bool}
      +f = {U32.is_eq(full, M.one()) : Bool}
      M.right(f, marked(p), M.right(g, f && marked(p), M.right(u, g && (f && marked(p)), ok)))
    case 0n s:
      Empty.absurd(M.Yes(marked(p)), M.clash(ok))
    case 1n+a 0n:
      Empty.absurd(M.Yes(marked(p)), M.clash(ok))
    case 1n+a 1n:
      Empty.absurd(M.Yes(marked(p)), M.clash(ok))

def progress_of(c: Maybe<&2, M.Cell>) -> U32:
  match c:
    case Some{M.Smelt{a, b, m, p, t}}:
      p
    case o:
      0

def progress_same(+a: Nat, +b: Nat, +m: Nat, +p: U32, +t: Nat, +a2: Nat, +b2: Nat, +m2: Nat, +q: U32, +t2: Nat,
  e: {Some{M.Smelt{a, b, m, p, t}} == Some{M.Smelt{a2, b2, m2, q, t2}} : Maybe<&2, M.Cell>}) -> {p == q : U32}:
  Equal.cong(Maybe<&2, M.Cell>, U32, x => progress_of(x), Some{M.Smelt{a, b, m, p, t}}, Some{M.Smelt{a2, b2, m2, q, t2}}, e)

def in_step_ends(+a: U32, +b: U32, +v: U32, +p: U32, t: Tie(a, b, v), +m: M.Yes(marked(p)), +e: {a == p : U32}) -> {ends(b) == ends(p) : Bool}:
  (l, h) = t
  match l:
    case True{}:
      (h1, h2) = h
      (h3, h4) = h2
      %e : {ends(b) == ends(_) : Bool}
      %Equal.sym(U32, b, v, h4) : {ends(_) == ends(a) : Bool}
      h3
    case False{}:
      (h1, h2) = h
      Empty.absurd({ends(b) == ends(p) : Bool}, A.true_false(Equal.trans(Bool, True{}, marked(p), False{}, Equal.sym(Bool, marked(p), True{}, m),
        (%e : {marked(_) == False{} : Bool}
         h1))))

def oven_marked(+on: Bool, +gain: U32, +full: U32, +outs: +List<M.Exit>, cell: Maybe<&2, M.Cell>, +a: U32, +ok: M.Yes(in_order(Some{M.Oven{on, gain, full, outs}}, cell)),
  e: {toned(cell, Some{a}) == cell : Maybe<&2, M.Cell>}) -> M.Yes(marked(a)):
  match cell:
    case Some{M.Smelt{+x, +y, +m, +p, +u}}:
      %Equal.sym(U32, a, p, progress_same(x, y, m, a, u, x, y, m, p, u, e)) : M.Yes(marked(_))
      at_work_marked(on, x, y, m, p, gain, full, ok)
    case None{}:
      Empty.absurd(M.Yes(marked(a)), M.clash(ok))
    case Some{M.Belt{l, w, n}}:
      Empty.absurd(M.Yes(marked(a)), M.clash(ok))
    case Some{M.Still{}}:
      Empty.absurd(M.Yes(marked(a)), M.clash(ok))

# What two words do to one cell: a leaves it as it is, and b ends crafts with it.
def in_step(part: Maybe<&2, M.Part>, cell: Maybe<&2, M.Cell>, +a: U32, +b: U32, +v: U32, +t: Tie(a, b, v), +ok: M.Yes(in_order(part, cell)),
  e: {toned(cell, Some{a}) == cell : Maybe<&2, M.Cell>}) -> InStep(cell, Some{b}):
  match part cell:
    case Some{M.Oven{on, +gain, +full, outs}} Some{M.Smelt{+x, +y, +m, +p, +u}}:
      in_step_ends(a, b, v, p, t, at_work_marked(on, x, y, m, p, gain, full, ok), progress_same(x, y, m, a, u, x, y, m, p, u, e))
    case part None{}:
      Unit{}
    case part Some{M.Belt{l, w, n}}:
      Unit{}
    case part Some{M.Still{}}:
      Unit{}
    case None{} Some{M.Smelt{x, y, m, p, u}}:
      Empty.absurd(InStep(Some{M.Smelt{x, y, m, p, u}}, Some{b}), M.clash(ok))
    case Some{M.Track{x1, x2, x3}} Some{M.Smelt{x, y, m, p, u}}:
      Empty.absurd(InStep(Some{M.Smelt{x, y, m, p, u}}, Some{b}), M.clash(ok))
    case Some{M.Fixed{}} Some{M.Smelt{x, y, m, p, u}}:
      Empty.absurd(InStep(Some{M.Smelt{x, y, m, p, u}}, Some{b}), M.clash(ok))

def kinds(cells: +List<M.Cell>) -> +List<Bool>:
  match cells:
    case Nil{}:
      Nil{}
    case Con{M.Smelt{a, b, m, p, t}, r}:
      True{} <> kinds(r)
    case Con{c, r}:
      False{} <> kinds(r)

def cells_in(w: M.Work) -> +List<M.Cell>:
  match w:
    case M.Work{cells, done, todo, sold, wrong, lost}:
      cells

# The update loop, with every update in order, and the smelters where ks says.
def clean(fuel: Nat, +parts: +List<M.Part>, +fire: Bool, +ks: +List<Bool>, w: M.Work) -> Bool:
  match fuel w:
    case fuel M.Work{cells, done, Nil{}, sold, wrong, lost}:
      same_bits(kinds(cells), ks)
    case 0n M.Work{cells, done, Con{i, rest}, sold, wrong, lost}:
      False{}
    case 1n+f M.Work{+cells, done, Con{+i, rest}, sold, wrong, lost}:
      +part = List.get(&2, M.Part, parts, i)
      +cell = M.look(cells, i)
      (is_some(Bool, List.get(&2, Bool, ks, i)) && in_order(part, cell)) &&
        clean(f, parts, fire, ks, M.visit(cell, part, i, fire, M.Work{cells, done, rest, sold, wrong, lost}))

def hued(fuel: Nat, +parts: +List<M.Part>, +fire: Bool, w: M.Work, vs: +List<U32>) -> +List<U32>:
  match fuel w:
    case 1n+f M.Work{+cells, done, Con{+i, rest}, sold, wrong, lost}:
      +part = List.get(&2, M.Part, parts, i)
      hued(f, parts, fire, M.visit(M.look(cells, i), part, i, fire, M.Work{cells, done, rest, sold, wrong, lost}), hues(part, vs, i))
    case _ _:
      vs

# w is what a loop ended with; as and bs are the words it ended with.
def RanIn(+ks: +List<Bool>, +w: M.Work, +w2: M.Work, +as: +List<U32>, +bs: +List<U32>, +vs: +List<U32>) -> Data:
  M.Both({w2 == dyed(w, bs) : M.Work}, M.Both({dye(cells_in(w), as) == cells_in(w) : +List<M.Cell>}, M.Both(Ties(ks, as, bs, vs), M.Yes(same_bits(kinds(cells_in(w)), ks)))))

def ties_hues(part: Maybe<&2, M.Part>, +cell: Maybe<&2, M.Cell>, +ks: +List<Bool>, +as: +List<U32>, +bs: +List<U32>, +vs: +List<U32>, +i: Nat, +a: U32, +b: U32,
  +ok: M.Yes(in_order(part, cell)), +e: {toned(cell, Some{a}) == cell : Maybe<&2, M.Cell>},
  +x: {nth(as, i) == Some{a} : Maybe<&2, U32>}, +y: {nth(bs, i) == Some{b} : Maybe<&2, U32>}, h: Ties(ks, as, bs, vs)) -> Ties(ks, hues(part, as, i), hues(part, bs, i), vs):
  match part:
    case None{}:
      h
    case Some{M.Track{q, r, s}}:
      h
    case Some{M.Fixed{}}:
      h
    case Some{M.Oven{+on, +gain, +full, +outs}}:
      %set_at(nth(as, i), as, i, a, x) : Ties(ks, _, set_next(nth(bs, i), bs, i), vs)
      %set_at(nth(bs, i), bs, i, b, y) : Ties(ks, set_word(as, i, pace(M.Float{}, a)), _, vs)
      ties_next(ks, as, bs, vs, i, h, a, b, x, y, oven_marked(on, gain, full, outs, cell, a, ok, e))

def own_step(cell: Maybe<&2, M.Cell>, +a: U32, e: {toned(cell, Some{a}) == cell : Maybe<&2, M.Cell>}) -> InStep(cell, Some{a}):
  match cell:
    case Some{M.Smelt{+x, +y, +m, +p, +u}}:
      Equal.cong(U32, Bool, z => ends(z), a, p, progress_same(x, y, m, a, u, x, y, m, p, u, e))
    case None{}:
      Unit{}
    case Some{M.Belt{l, w, n}}:
      Unit{}
    case Some{M.Still{}}:
      Unit{}

def own_look(+cells: +List<M.Cell>, +as: +List<U32>, +i: Nat, +a: U32, +e: {dye(cells, as) == cells : +List<M.Cell>}, +x: {nth(as, i) == Some{a} : Maybe<&2, U32>}) ->
    {toned(M.look(cells, i), Some{a}) == M.look(cells, i) : Maybe<&2, M.Cell>}:
  %x : {toned(M.look(cells, i), _) == M.look(cells, i) : Maybe<&2, M.Cell>}
  %dye_look(cells, as, i) : {_ == M.look(cells, i) : Maybe<&2, M.Cell>}
  Equal.cong(+List<M.Cell>, Maybe<&2, M.Cell>, y => M.look(y, i), dye(cells, as), cells, e)

def work_dyed(w: M.Work, +as: +List<U32>, +e: {dye(cells_in(w), as) == cells_in(w) : +List<M.Cell>}) -> {dyed(w, as) == w : M.Work}:
  match w:
    case M.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      work_cells(dye(cells, as), cells, done, todo, sold, wrong, lost, e)

def cells_dyed(w: M.Work, +as: +List<U32>) -> {dye(cells_in(w), as) == cells_in(dyed(w, as)) : +List<M.Cell>}:
  match w:
    case M.Work{cells, done, todo, sold, wrong, lost}:
      {==}

# After one update in order: the same with b's words, and a's words still fit.
def own_visit(+part: Maybe<&2, M.Part>, +cell: Maybe<&2, M.Cell>, +i: Nat, +fire: Bool, +w: M.Work, +as: +List<U32>, +a: U32, +x: {nth(as, i) == Some{a} : Maybe<&2, U32>},
  +ok: M.Yes(in_order(part, cell)), +e: {toned(cell, Some{a}) == cell : Maybe<&2, M.Cell>}, +inv: {dye(cells_in(w), as) == cells_in(w) : +List<M.Cell>}) ->
    {dye(cells_in(M.visit(cell, part, i, fire, w)), hues(part, as, i)) == cells_in(M.visit(cell, part, i, fire, w)) : +List<M.Cell>}:
  +r = {M.visit(cell, part, i, fire, w) : M.Work}
  +us = {hues(part, as, i) : +List<U32>}
  +v = {visit_dye(part, cell, i, fire, w, as, Some{a}, x, ok, own_step(cell, a, e)) :
    {M.visit(toned(cell, Some{a}), part, i, fire, dyed(w, as)) == dyed(r, us) : M.Work}}
  +v2 = {(%e : {M.visit(_, part, i, fire, w) == dyed(r, us) : M.Work}
    (%work_dyed(w, as, inv) : {M.visit(toned(cell, Some{a}), part, i, fire, _) == dyed(r, us) : M.Work}
      v)) : {r == dyed(r, us) : M.Work}}
  Equal.trans(+List<M.Cell>, dye(cells_in(r), us), cells_in(dyed(r, us)), cells_in(r), cells_dyed(r, us),
    Equal.cong(M.Work, +List<M.Cell>, y => cells_in(y), dyed(r, us), r, Equal.sym(M.Work, r, dyed(r, us), v2)))

def ran_step(+f: Nat, +parts: +List<M.Part>, +fire: Bool, +ks: +List<Bool>, +r: M.Work, +r2: M.Work, +as: +List<U32>, +bs: +List<U32>, +vs: +List<U32>, +e: {r2 == dyed(r, bs) : M.Work},
  h: RanIn(ks, M.run(f, parts, fire, r), M.run(f, parts, fire, dyed(r, bs)), hued(f, parts, fire, r, as), hued(f, parts, fire, r, bs), vs)) ->
    RanIn(ks, M.run(f, parts, fire, r), M.run(f, parts, fire, r2), hued(f, parts, fire, r, as), hued(f, parts, fire, r, bs), vs):
  %Equal.sym(M.Work, r2, dyed(r, bs), e) :
    RanIn(ks, M.run(f, parts, fire, r), M.run(f, parts, fire, _), hued(f, parts, fire, r, as), hued(f, parts, fire, r, bs), vs)
  h

def run_two(fuel: Nat, +parts: +List<M.Part>, +fire: Bool, +ks: +List<Bool>, w: M.Work, +as: +List<U32>, +bs: +List<U32>, +vs: +List<U32>,
  +inv: {dye(cells_in(w), as) == cells_in(w) : +List<M.Cell>}, +t: Ties(ks, as, bs, vs), +ok: M.Yes(clean(fuel, parts, fire, ks, w))) ->
    RanIn(ks, M.run(fuel, parts, fire, w), M.run(fuel, parts, fire, dyed(w, bs)), hued(fuel, parts, fire, w, as), hued(fuel, parts, fire, w, bs), vs):
  match fuel w:
    case 0n M.Work{cells, done, Nil{}, sold, wrong, lost}:
      ({==}, (inv, (t, ok)))
    case 1n+f M.Work{cells, done, Nil{}, sold, wrong, lost}:
      ({==}, (inv, (t, ok)))
    case 0n M.Work{cells, done, Con{i, rest}, sold, wrong, lost}:
      Empty.absurd(RanIn(ks, M.run(0n, parts, fire, M.Work{cells, done, i <> rest, sold, wrong, lost}), M.run(0n, parts, fire, dyed(M.Work{cells, done, i <> rest, sold, wrong, lost}, bs)),
        hued(0n, parts, fire, M.Work{cells, done, i <> rest, sold, wrong, lost}, as), hued(0n, parts, fire, M.Work{cells, done, i <> rest, sold, wrong, lost}, bs), vs), M.clash(ok))
    case 1n++f M.Work{+cells, +done, Con{+i, +rest}, +sold, +wrong, +lost}:
      +part = {List.get(&2, M.Part, parts, i) : Maybe<&2, M.Part>}
      +cell = {M.look(cells, i) : Maybe<&2, M.Cell>}
      +w0 = {M.Work{cells, done, rest, sold, wrong, lost} : M.Work}
      +k = {List.get(&2, Bool, ks, i) : Maybe<&2, Bool>}
      +r = {M.visit(cell, part, i, fire, w0) : M.Work}
      +c1 = {is_some(Bool, k) : Bool}
      +c2 = {in_order(part, cell) : Bool}
      +c3 = {clean(f, parts, fire, ks, r) : Bool}
      +o1 = {M.left(c1 && c2, c3, ok) : M.Yes(c1 && c2)}
      +o3 = {M.right(c1 && c2, c3, ok) : M.Yes(c3)}
      +o2 = {M.right(c1, c2, o1) : M.Yes(c2)}
      ties_apart(RanIn(ks, M.run(1n+f, parts, fire, M.Work{cells, done, i <> rest, sold, wrong, lost}), M.run(1n+f, parts, fire, dyed(M.Work{cells, done, i <> rest, sold, wrong, lost}, bs)),
          hued(1n+f, parts, fire, M.Work{cells, done, i <> rest, sold, wrong, lost}, as), hued(1n+f, parts, fire, M.Work{cells, done, i <> rest, sold, wrong, lost}, bs), vs),
        ks, as, bs, vs, i, t, k, {==}, M.left(c1, c2, o1),
        +a => +b => +v => +x => +y => +tie =>
          +e = {own_look(cells, as, i, a, inv, x) : {toned(cell, Some{a}) == cell : Maybe<&2, M.Cell>}}
          ran_step(f, parts, fire, ks, r, M.visit(M.look(dye(cells, bs), i), part, i, fire, dyed(w0, bs)), hues(part, as, i), hues(part, bs, i), vs,
            (%Equal.sym(Maybe<&2, M.Cell>, M.look(dye(cells, bs), i), toned(cell, nth(bs, i)), dye_look(cells, bs, i)) :
              {M.visit(_, part, i, fire, dyed(w0, bs)) == dyed(r, hues(part, bs, i)) : M.Work}
             (%Equal.sym(Maybe<&2, U32>, nth(bs, i), Some{b}, y) : {M.visit(toned(cell, _), part, i, fire, dyed(w0, bs)) == dyed(r, hues(part, bs, i)) : M.Work}
              visit_dye(part, cell, i, fire, w0, bs, Some{b}, y, o2, in_step(part, cell, a, b, v, tie, o2, e)))),
            run_two(f, parts, fire, ks, r, hues(part, as, i), hues(part, bs, i), vs, own_visit(part, cell, i, fire, w0, as, a, x, o2, e, inv),
              ties_hues(part, cell, ks, as, bs, vs, i, a, b, o2, e, x, y, t), o3)))

# ---- A whole tick under other clocks ----

def fill_dyed(f: M.Fill, vs: +List<U32>) -> M.Fill:
  match f:
    case M.Fill{level, count, w}:
      M.Fill{level, count, dyed(w, vs)}

def pour_dyed(p: P.Pour, vs: +List<U32>) -> P.Pour:
  match p:
    case P.Pour{levels, coal, sand, w}:
      P.Pour{levels, coal, sand, dyed(w, vs)}

def fed_dye(took: Maybe<&2, M.Work>, level: Nat, unit: Nat, count: Nat, w: M.Work, vs: +List<U32>) ->
    {M.fed(dyed_if(took, vs), level, unit, count, dyed(w, vs)) == fill_dyed(M.fed(took, level, unit, count, w), vs) : M.Fill}:
  match took:
    case Some{x}:
      {==}
    case None{}:
      {==}

def fill_go_dye(n: Nat, +port: Nat, +side: Bool, +unit: Nat, +x: M.Item, f: M.Fill, +vs: +List<U32>) ->
    {P.fill.go(n, port, side, unit, x, fill_dyed(f, vs)) == fill_dyed(P.fill.go(n, port, side, unit, x, f), vs) : M.Fill}:
  match n f:
    case 0n f:
      {==}
    case 1n++p M.Fill{+level, +count, +w}:
      +end = {Nat.is_le(unit, level) : Bool}
      %Equal.sym(Maybe<&2, M.Work>, M.exits(end, M.Into{port, side}, x, dyed(w, vs)), dyed_if(M.exits(end, M.Into{port, side}, x, w), vs), exits_dye(end, M.Into{port, side}, x, w, vs)) :
        {P.fill.go(p, port, side, unit, x, M.fed(_, level, unit, count, dyed(w, vs))) ==
          fill_dyed(P.fill.go(p, port, side, unit, x, M.fed(M.exits(end, M.Into{port, side}, x, w), level, unit, count, w)), vs) : M.Fill}
      %Equal.sym(M.Fill, M.fed(dyed_if(M.exits(end, M.Into{port, side}, x, w), vs), level, unit, count, dyed(w, vs)),
          fill_dyed(M.fed(M.exits(end, M.Into{port, side}, x, w), level, unit, count, w), vs), fed_dye(M.exits(end, M.Into{port, side}, x, w), level, unit, count, w, vs)) :
        {P.fill.go(p, port, side, unit, x, _) == fill_dyed(P.fill.go(p, port, side, unit, x, M.fed(M.exits(end, M.Into{port, side}, x, w), level, unit, count, w)), vs) : M.Fill}
      fill_go_dye(p, port, side, unit, x, M.fed(M.exits(end, M.Into{port, side}, x, w), level, unit, count, w), vs)

def capped_dye(unit: Nat, f: M.Fill, vs: +List<U32>) -> {M.capped(unit, fill_dyed(f, vs)) == fill_dyed(M.capped(unit, f), vs) : M.Fill}:
  match f:
    case M.Fill{level, count, w}:
      {==}

def fill_dye(f: P.Feed, +level: Nat, +w: M.Work, +vs: +List<U32>) -> {P.fill(f, level, dyed(w, vs)) == fill_dyed(P.fill(f, level, w), vs) : M.Fill}:
  match f:
    case P.Feed{None{}, side, x, rate}:
      {==}
    case P.Feed{Some{+i}, +side, +x, +rate}:
      +f0 = {M.Fill{Nat.add(Rate.num(rate), level), 0n, w} : M.Fill}
      %Equal.sym(M.Fill, P.fill.go(3n, i, side, Rate.den(rate), x, fill_dyed(f0, vs)), fill_dyed(P.fill.go(3n, i, side, Rate.den(rate), x, f0), vs), fill_go_dye(3n, i, side, Rate.den(rate), x, f0, vs)) :
        {M.capped(Rate.den(rate), _) == fill_dyed(M.capped(Rate.den(rate), P.fill.go(3n, i, side, Rate.den(rate), x, f0)), vs) : M.Fill}
      capped_dye(Rate.den(rate), P.fill.go(3n, i, side, Rate.den(rate), x, f0), vs)

def absorb_dye(f: M.Fill, acc: P.Pour, x: M.Item, vs: +List<U32>) -> {P.absorb(fill_dyed(f, vs), pour_dyed(acc, vs), x) == pour_dyed(P.absorb(f, acc, x), vs) : P.Pour}:
  match f acc x:
    case M.Fill{level, count, w} P.Pour{levels, coal, sand, old} M.Coal{}:
      {==}
    case M.Fill{level, count, w} P.Pour{levels, coal, sand, old} M.Sand{}:
      {==}
    case M.Fill{level, count, w} P.Pour{levels, coal, sand, old} M.Silicon{}:
      {==}

def work_of_dye(p: P.Pour, vs: +List<U32>) -> {P.work_of(pour_dyed(p, vs)) == dyed(P.work_of(p), vs) : M.Work}:
  match p:
    case P.Pour{levels, coal, sand, w}:
      {==}

def pour_dye(feeds: +List<P.Feed>, +levels: +List<Nat>, +acc: P.Pour, +vs: +List<U32>) -> {P.pour(feeds, levels, pour_dyed(acc, vs)) == pour_dyed(P.pour(feeds, levels, acc), vs) : P.Pour}:
  match feeds:
    case Nil{}:
      {==}
    case Con{+f, +rest}:
      +w = {P.work_of(acc) : M.Work}
      +l = {P.head0(levels) : Nat}
      %Equal.sym(M.Work, P.work_of(pour_dyed(acc, vs)), dyed(w, vs), work_of_dye(acc, vs)) :
        {P.pour(rest, P.tail0(levels), P.absorb(P.fill(f, l, _), pour_dyed(acc, vs), P.item_of(f))) == pour_dyed(P.pour(rest, P.tail0(levels), P.absorb(P.fill(f, l, w), acc, P.item_of(f))), vs) : P.Pour}
      %Equal.sym(M.Fill, P.fill(f, l, dyed(w, vs)), fill_dyed(P.fill(f, l, w), vs), fill_dye(f, l, w, vs)) :
        {P.pour(rest, P.tail0(levels), P.absorb(_, pour_dyed(acc, vs), P.item_of(f))) == pour_dyed(P.pour(rest, P.tail0(levels), P.absorb(P.fill(f, l, w), acc, P.item_of(f))), vs) : P.Pour}
      %Equal.sym(P.Pour, P.absorb(fill_dyed(P.fill(f, l, w), vs), pour_dyed(acc, vs), P.item_of(f)), pour_dyed(P.absorb(P.fill(f, l, w), acc, P.item_of(f)), vs), absorb_dye(P.fill(f, l, w), acc, P.item_of(f), vs)) :
        {P.pour(rest, P.tail0(levels), _) == pour_dyed(P.pour(rest, P.tail0(levels), P.absorb(P.fill(f, l, w), acc, P.item_of(f))), vs) : P.Pour}
      pour_dye(rest, P.tail0(levels), P.absorb(P.fill(f, l, w), acc, P.item_of(f)), vs)

def pure_tone(c: Maybe<&2, M.Cell>, v: Maybe<&2, U32>, x: M.Item) -> {M.pure(toned(c, v), x) == M.pure(c, x) : Bool}:
  match c v:
    case None{} v:
      {==}
    case Some{M.Belt{l, w, n}} v:
      {==}
    case Some{M.Still{}} v:
      {==}
    case Some{M.Smelt{a, b, m, p, t}} Some{y}:
      {==}
    case Some{M.Smelt{a, b, m, p, t}} None{}:
      {==}

def port_pure_dye(port: Maybe<&2, Nat>, +rate: Rate.Rate, +x: M.Item, +cells: +List<M.Cell>, +vs: +List<U32>) -> {M.port_pure(M.Feed{port, rate}, x, dye(cells, vs)) == M.port_pure(M.Feed{port, rate}, x, cells) : Bool}:
  match port:
    case None{}:
      {==}
    case Some{+i}:
      %Equal.sym(Maybe<&2, M.Cell>, M.look(dye(cells, vs), i), toned(M.look(cells, i), nth(vs, i)), dye_look(cells, vs, i)) : {M.pure(_, x) == M.pure(M.look(cells, i), x) : Bool}
      pure_tone(M.look(cells, i), nth(vs, i), x)

def pure_all_dye(feeds: +List<P.Feed>, +cells: +List<M.Cell>, +vs: +List<U32>) -> {P.pure_all(feeds, dye(cells, vs)) == P.pure_all(feeds, cells) : Bool}:
  match feeds:
    case Nil{}:
      {==}
    case Con{P.Feed{+port, side, +x, +rate}, Nil{}}:
      port_pure_dye(port, rate, x, cells, vs)
    case Con{P.Feed{+port, side, +x, +rate}, Con{+g, +rest}}:
      %Equal.sym(Bool, M.port_pure(M.Feed{port, rate}, x, dye(cells, vs)), M.port_pure(M.Feed{port, rate}, x, cells), port_pure_dye(port, rate, x, cells, vs)) :
        {(_ && P.pure_all(g <> rest, dye(cells, vs))) == (M.port_pure(M.Feed{port, rate}, x, cells) && P.pure_all(g <> rest, cells)) : Bool}
      Equal.cong(Bool, Bool, y => M.port_pure(M.Feed{port, rate}, x, cells) && y, P.pure_all(g <> rest, dye(cells, vs)), P.pure_all(g <> rest, cells), pure_all_dye(g <> rest, cells, vs))

# A word for every cell: the clocks in turn where a smelter is, else 0.
def spread(ks: +List<Bool>, vs: +List<U32>) -> +List<U32>:
  match ks vs:
    case Nil{} vs:
      Nil{}
    case Con{True{}, r} Con{v, s}:
      v <> spread(r, s)
    case Con{True{}, r} Nil{}:
      0 <> spread(r, Nil{})
    case Con{False{}, r} vs:
      0 <> spread(r, vs)

def coat(vs: +List<U32>, +cells: +List<M.Cell>) -> +List<M.Cell>:
  dye(cells, spread(kinds(cells), vs))

# A print with other craft clocks.
def paint(vs: +List<U32>, x: P.Live) -> P.Live:
  match x:
    case P.Live{m, P.State{cells, order, levels, clock, fault}}:
      P.Live{m, P.State{coat(vs, cells), order, levels, clock, fault}}

def start_pour(cells: +List<M.Cell>, order: +List<Nat>) -> P.Pour:
  P.Pour{Nil{}, 0n, 0n, M.Work{cells, Nil{}, order, 0n, False{}, False{}}}

# The coming tick updates every smelter once at most, crafting at full speed.
def in_line(x: P.Live) -> Bool:
  match x:
    case P.Live{P.Plant{+parts, feeds}, P.State{+cells, order, levels, clock, fault}}:
      clean(Nat.mul(4n, List.length(&2, M.Part, parts)), parts, Nat.is_eq(M.later(clock), 0n), kinds(cells), P.work_of(P.pour(feeds, levels, start_pour(cells, order))))

def coat_twice(cells: +List<M.Cell>, us: +List<U32>, vs: +List<U32>) ->
    {dye(dye(cells, spread(kinds(cells), us)), spread(kinds(cells), vs)) == dye(cells, spread(kinds(cells), vs)) : +List<M.Cell>}:
  match cells us vs:
    case Nil{} us vs:
      {==}
    case Con{M.Smelt{+a, +b, +m, p, +t}, r} Con{u, us} Con{+v, vs}:
      Equal.cong(+List<M.Cell>, +List<M.Cell>, y => M.Smelt{a, b, m, v, t} <> y, dye(dye(r, spread(kinds(r), us)), spread(kinds(r), vs)), dye(r, spread(kinds(r), vs)), coat_twice(r, us, vs))
    case Con{M.Smelt{+a, +b, +m, p, +t}, r} Nil{} Con{+v, vs}:
      Equal.cong(+List<M.Cell>, +List<M.Cell>, y => M.Smelt{a, b, m, v, t} <> y, dye(dye(r, spread(kinds(r), Nil{})), spread(kinds(r), vs)), dye(r, spread(kinds(r), vs)), coat_twice(r, Nil{}, vs))
    case Con{M.Smelt{+a, +b, +m, p, +t}, r} Con{u, us} Nil{}:
      Equal.cong(+List<M.Cell>, +List<M.Cell>, y => M.Smelt{a, b, m, 0, t} <> y, dye(dye(r, spread(kinds(r), us)), spread(kinds(r), Nil{})), dye(r, spread(kinds(r), Nil{})), coat_twice(r, us, Nil{}))
    case Con{M.Smelt{+a, +b, +m, p, +t}, r} Nil{} Nil{}:
      Equal.cong(+List<M.Cell>, +List<M.Cell>, y => M.Smelt{a, b, m, 0, t} <> y, dye(dye(r, spread(kinds(r), Nil{})), spread(kinds(r), Nil{})), dye(r, spread(kinds(r), Nil{})), coat_twice(r, Nil{}, Nil{}))
    case Con{M.Belt{+l, +w, +n}, r} us vs:
      Equal.cong(+List<M.Cell>, +List<M.Cell>, y => M.Belt{l, w, n} <> y, dye(dye(r, spread(kinds(r), us)), spread(kinds(r), vs)), dye(r, spread(kinds(r), vs)), coat_twice(r, us, vs))
    case Con{M.Still{}, r} us vs:
      Equal.cong(+List<M.Cell>, +List<M.Cell>, y => M.Still{} <> y, dye(dye(r, spread(kinds(r), us)), spread(kinds(r), vs)), dye(r, spread(kinds(r), vs)), coat_twice(r, us, vs))

def kinds_dye(cells: +List<M.Cell>, vs: +List<U32>) -> {kinds(dye(cells, vs)) == kinds(cells) : +List<Bool>}:
  match cells vs:
    case Nil{} vs:
      {==}
    case Con{c, r} Nil{}:
      {==}
    case Con{M.Smelt{a, b, m, p, t}, r} Con{v, s}:
      Equal.cong(+List<Bool>, +List<Bool>, y => True{} <> y, kinds(dye(r, s)), kinds(r), kinds_dye(r, s))
    case Con{M.Belt{l, w, n}, r} Con{v, s}:
      Equal.cong(+List<Bool>, +List<Bool>, y => False{} <> y, kinds(dye(r, s)), kinds(r), kinds_dye(r, s))
    case Con{M.Still{}, r} Con{v, s}:
      Equal.cong(+List<Bool>, +List<Bool>, y => False{} <> y, kinds(dye(r, s)), kinds(r), kinds_dye(r, s))

def succ_zero(-n: Nat, e: {1n+n == 0n : Nat}) -> Empty:
  A.true_false(Equal.cong(Nat, Bool, x => Nat.is_lt(0n, x), 1n+n, 0n, e))

def less_one(n: Nat) -> Nat:
  match n:
    case 0n:
      0n
    case 1n+m:
      m

# Every smelter has a clock.
def coat_read(cells: +List<M.Cell>, vs: +List<U32>, e: {size_of_words(vs) == size_of_words(clocks_of(cells)) : Nat}) -> {clocks_of(dye(cells, spread(kinds(cells), vs))) == vs : +List<U32>}:
  match cells vs:
    case Nil{} Nil{}:
      {==}
    case Nil{} Con{v, s}:
      Empty.absurd({Nil{} == v <> s : +List<U32>}, succ_zero(size_of_words(s), e))
    case Con{M.Smelt{a, b, m, p, t}, +r} Nil{}:
      Empty.absurd({0 <> clocks_of(dye(r, spread(kinds(r), Nil{}))) == Nil{} : +List<U32>}, succ_zero(size_of_words(clocks_of(r)), Equal.sym(Nat, 0n, 1n+size_of_words(clocks_of(r)), e)))
    case Con{M.Smelt{a, b, m, p, t}, +r} Con{+v, +s}:
      Equal.cong(+List<U32>, +List<U32>, y => v <> y, clocks_of(dye(r, spread(kinds(r), s))), s, coat_read(r, s, Equal.cong(Nat, Nat, n => less_one(n), 1n+size_of_words(s), 1n+size_of_words(clocks_of(r)), e)))
    case Con{M.Belt{l, w, n}, r} vs:
      coat_read(r, vs, e)
    case Con{M.Still{}, r} vs:
      coat_read(r, vs, e)

def coat_whole(cells: +List<M.Cell>) -> {dye(cells, spread(kinds(cells), clocks_of(cells))) == cells : +List<M.Cell>}:
  match cells:
    case Nil{}:
      {==}
    case Con{M.Smelt{+a, +b, +m, +p, +t}, +r}:
      Equal.cong(+List<M.Cell>, +List<M.Cell>, y => M.Smelt{a, b, m, p, t} <> y, dye(r, spread(kinds(r), clocks_of(r))), r, coat_whole(r))
    case Con{M.Belt{+l, +w, +n}, +r}:
      Equal.cong(+List<M.Cell>, +List<M.Cell>, y => M.Belt{l, w, n} <> y, dye(r, spread(kinds(r), clocks_of(r))), r, coat_whole(r))
    case Con{M.Still{}, +r}:
      Equal.cong(+List<M.Cell>, +List<M.Cell>, y => M.Still{} <> y, dye(r, spread(kinds(r), clocks_of(r))), r, coat_whole(r))

def mark_marked(b: Bool) -> {marked(mark(b)) == True{} : Bool}:
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def mark_ends(b: Bool) -> {b == ends(mark(b)) : Bool}:
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

# The words of a check and the real clocks agree before the tick.
def ties_start(ks: +List<Bool>, c: +List<Bool>, vs: +List<U32>, f: Flags(c, vs)) -> Ties(ks, spread(ks, marks(c)), spread(ks, vs), spread(ks, vs)):
  match ks c vs:
    case Nil{} c vs:
      Unit{}
    case Con{True{}, r} Nil{} Nil{}:
      ((True{}, ({==}, ({==}, {==}))), ties_start(r, Nil{}, Nil{}, f))
    case Con{True{}, r} Con{+b, s} Con{+v, t}:
      (f1, f2) = f
      ((True{}, (mark_marked(b), (Equal.trans(Bool, ends(v), b, ends(mark(b)), f1, mark_ends(b)), {==}))), ties_start(r, s, t, f2))
    case Con{True{}, r} Nil{} Con{v, t}:
      Empty.absurd(Ties(True{} <> r, spread(True{} <> r, Nil{}), spread(True{} <> r, v <> t), spread(True{} <> r, v <> t)), f)
    case Con{True{}, r} Con{b, s} Nil{}:
      Empty.absurd(Ties(True{} <> r, spread(True{} <> r, marks(b <> s)), spread(True{} <> r, Nil{}), spread(True{} <> r, Nil{})), f)
    case Con{False{}, r} c vs:
      ((True{}, ({==}, ({==}, {==}))), ties_start(r, c, vs, f))

def head_word(xs: +List<U32>, d: U32) -> U32:
  match xs:
    case Nil{}:
      d
    case Con{x, r}:
      x

def tail_words(xs: +List<U32>) -> +List<U32>:
  match xs:
    case Nil{}:
      Nil{}
    case Con{x, r}:
      r

def head_clock(+p: U32, +r: +List<U32>, +q: U32, +s: +List<U32>, e: {p <> r == q <> s : +List<U32>}) -> {p == q : U32}:
  Equal.cong(+List<U32>, U32, x => head_word(x, p), p <> r, q <> s, e)

def tail_clocks(+p: U32, +r: +List<U32>, +q: U32, +s: +List<U32>, e: {p <> r == q <> s : +List<U32>}) -> {r == s : +List<U32>}:
  Equal.cong(+List<U32>, +List<U32>, x => tail_words(x), p <> r, q <> s, e)

def cons_nil(-p: U32, +r: +List<U32>, e: {p <> r == Nil{} : +List<U32>}) -> Empty:
  succ_zero(size_of_words(r), Equal.cong(+List<U32>, Nat, x => size_of_words(x), p <> r, Nil{}, e))

def head_cell(xs: +List<M.Cell>) -> Maybe<&2, M.Cell>:
  M.look(xs, 0n)

def rest_cells(xs: +List<M.Cell>) -> +List<M.Cell>:
  match xs:
    case Nil{}:
      Nil{}
    case Con{x, r}:
      r

def tail_cells(+c: M.Cell, +r: +List<M.Cell>, +d: M.Cell, +s: +List<M.Cell>, e: {c <> r == d <> s : +List<M.Cell>}) -> {r == s : +List<M.Cell>}:
  Equal.cong(+List<M.Cell>, +List<M.Cell>, x => rest_cells(x), c <> r, d <> s, e)

def head_progress(+a: Nat, +b: Nat, +m: Nat, +w: U32, +t: Nat, +p: U32, +r: +List<M.Cell>, +s: +List<M.Cell>, e: {M.Smelt{a, b, m, w, t} <> r == M.Smelt{a, b, m, p, t} <> s : +List<M.Cell>}) -> {w == p : U32}:
  Equal.cong(+List<M.Cell>, U32, x => progress_of(head_cell(x)), M.Smelt{a, b, m, w, t} <> r, M.Smelt{a, b, m, p, t} <> s, e)

def tie_end(+a: U32, +b: U32, +v: U32, +x: Bool, t: Tie(a, b, v), +e: {a == pace(M.Float{}, mark(x)) : U32}) -> {b == pace(M.Float{}, v) : U32}:
  (l, h) = t
  match l:
    case True{}:
      (h1, h2) = h
      Empty.absurd({b == pace(M.Float{}, v) : U32}, A.true_false(Equal.trans(Bool, True{}, marked(a), False{}, Equal.sym(Bool, marked(a), True{}, h1),
        (%Equal.sym(U32, a, pace(M.Float{}, mark(x)), e) : {marked(_) == False{} : Bool}
         pace_unmarked(mark(x), mark_marked(x))))))
    case False{}:
      (h1, h2) = h
      h2

# After the tick b's words are the real clocks one full step later.
def coat_end(cells: +List<M.Cell>, c: +List<Bool>, vs: +List<U32>, as: +List<U32>, bs: +List<U32>, f: Flags(c, vs),
  +e: {clocks_of(cells) == paces(marks(c)) : +List<U32>}, +inv: {dye(cells, as) == cells : +List<M.Cell>}, t: Ties(kinds(cells), as, bs, spread(kinds(cells), vs))) ->
    {dye(cells, bs) == dye(cells, spread(kinds(cells), paces(vs))) : +List<M.Cell>}:
  match cells c vs as bs:
    case Nil{} c vs as bs:
      {==}
    case Con{M.Smelt{+a, +b, +m, +p, +u}, +r} Con{+x, +c2} Con{+v, +vr} Con{+w, +ar} Con{+z, +br}:
      (f1, f2) = f
      (t1, t2) = t
      +pw = {head_clock(p, clocks_of(r), pace(M.Float{}, mark(x)), paces(marks(c2)), e) : {p == pace(M.Float{}, mark(x)) : U32}}
      +wp = {head_progress(a, b, m, w, u, p, dye(r, ar), r, inv) : {w == p : U32}}
      +zv = {tie_end(w, z, v, x, t1, Equal.trans(U32, w, p, pace(M.Float{}, mark(x)), wp, pw)) : {z == pace(M.Float{}, v) : U32}}
      %Equal.sym(U32, z, pace(M.Float{}, v), zv) : {M.Smelt{a, b, m, _, u} <> dye(r, br) == M.Smelt{a, b, m, pace(M.Float{}, v), u} <> dye(r, spread(kinds(r), paces(vr))) : +List<M.Cell>}
      Equal.cong(+List<M.Cell>, +List<M.Cell>, y => M.Smelt{a, b, m, pace(M.Float{}, v), u} <> y, dye(r, br), dye(r, spread(kinds(r), paces(vr))),
        coat_end(r, c2, vr, ar, br, f2, tail_clocks(p, clocks_of(r), pace(M.Float{}, mark(x)), paces(marks(c2)), e), tail_cells(M.Smelt{a, b, m, w, u}, dye(r, ar), M.Smelt{a, b, m, p, u}, r, inv), t2))
    case Con{M.Belt{+l, +y, +n}, +r} +c +vs Con{w, +ar} Con{z, +br}:
      (t1, t2) = t
      Equal.cong(+List<M.Cell>, +List<M.Cell>, q => M.Belt{l, y, n} <> q, dye(r, br), dye(r, spread(kinds(r), paces(vs))),
        coat_end(r, c, vs, ar, br, f, e, tail_cells(M.Belt{l, y, n}, dye(r, ar), M.Belt{l, y, n}, r, inv), t2))
    case Con{M.Still{}, +r} +c +vs Con{w, +ar} Con{z, +br}:
      (t1, t2) = t
      Equal.cong(+List<M.Cell>, +List<M.Cell>, q => M.Still{} <> q, dye(r, br), dye(r, spread(kinds(r), paces(vs))),
        coat_end(r, c, vs, ar, br, f, e, tail_cells(M.Still{}, dye(r, ar), M.Still{}, r, inv), t2))
    case Con{M.Smelt{a, b, m, p, u}, +r} Nil{} Nil{} Nil{} Nil{}:
      Empty.absurd({dye(M.Smelt{a, b, m, p, u} <> r, Nil{}) == dye(M.Smelt{a, b, m, p, u} <> r, spread(kinds(M.Smelt{a, b, m, p, u} <> r), paces(Nil{}))) : +List<M.Cell>}, t)
    case Con{M.Smelt{a, b, m, p, u}, +r} Nil{} Nil{} Nil{} Con{z, br}:
      Empty.absurd({dye(M.Smelt{a, b, m, p, u} <> r, z <> br) == dye(M.Smelt{a, b, m, p, u} <> r, spread(kinds(M.Smelt{a, b, m, p, u} <> r), paces(Nil{}))) : +List<M.Cell>}, t)
    case Con{M.Smelt{a, b, m, p, u}, +r} Nil{} Nil{} Con{w, ar} Nil{}:
      Empty.absurd({dye(M.Smelt{a, b, m, p, u} <> r, Nil{}) == dye(M.Smelt{a, b, m, p, u} <> r, spread(kinds(M.Smelt{a, b, m, p, u} <> r), paces(Nil{}))) : +List<M.Cell>}, t)
    case Con{M.Smelt{a, b, m, p, u}, +r} Nil{} Nil{} Con{w, ar} Con{z, br}:
      Empty.absurd({dye(M.Smelt{a, b, m, p, u} <> r, z <> br) == dye(M.Smelt{a, b, m, p, u} <> r, spread(kinds(M.Smelt{a, b, m, p, u} <> r), paces(Nil{}))) : +List<M.Cell>}, cons_nil(p, clocks_of(r), e))
    case Con{M.Smelt{a, b, m, p, u}, +r} Nil{} Con{v, vr} Nil{} Nil{}:
      Empty.absurd({dye(M.Smelt{a, b, m, p, u} <> r, Nil{}) == dye(M.Smelt{a, b, m, p, u} <> r, spread(kinds(M.Smelt{a, b, m, p, u} <> r), paces(v <> vr))) : +List<M.Cell>}, f)
    case Con{M.Smelt{a, b, m, p, u}, +r} Nil{} Con{v, vr} Nil{} Con{z, br}:
      Empty.absurd({dye(M.Smelt{a, b, m, p, u} <> r, z <> br) == dye(M.Smelt{a, b, m, p, u} <> r, spread(kinds(M.Smelt{a, b, m, p, u} <> r), paces(v <> vr))) : +List<M.Cell>}, f)
    case Con{M.Smelt{a, b, m, p, u}, +r} Nil{} Con{v, vr} Con{w, ar} Nil{}:
      Empty.absurd({dye(M.Smelt{a, b, m, p, u} <> r, Nil{}) == dye(M.Smelt{a, b, m, p, u} <> r, spread(kinds(M.Smelt{a, b, m, p, u} <> r), paces(v <> vr))) : +List<M.Cell>}, f)
    case Con{M.Smelt{a, b, m, p, u}, +r} Nil{} Con{v, vr} Con{w, ar} Con{z, br}:
      Empty.absurd({dye(M.Smelt{a, b, m, p, u} <> r, z <> br) == dye(M.Smelt{a, b, m, p, u} <> r, spread(kinds(M.Smelt{a, b, m, p, u} <> r), paces(v <> vr))) : +List<M.Cell>}, f)
    case Con{M.Smelt{a, b, m, p, u}, +r} Con{x, c2} Nil{} Nil{} Nil{}:
      Empty.absurd({dye(M.Smelt{a, b, m, p, u} <> r, Nil{}) == dye(M.Smelt{a, b, m, p, u} <> r, spread(kinds(M.Smelt{a, b, m, p, u} <> r), paces(Nil{}))) : +List<M.Cell>}, f)
    case Con{M.Smelt{a, b, m, p, u}, +r} Con{x, c2} Nil{} Nil{} Con{z, br}:
      Empty.absurd({dye(M.Smelt{a, b, m, p, u} <> r, z <> br) == dye(M.Smelt{a, b, m, p, u} <> r, spread(kinds(M.Smelt{a, b, m, p, u} <> r), paces(Nil{}))) : +List<M.Cell>}, f)
    case Con{M.Smelt{a, b, m, p, u}, +r} Con{x, c2} Nil{} Con{w, ar} Nil{}:
      Empty.absurd({dye(M.Smelt{a, b, m, p, u} <> r, Nil{}) == dye(M.Smelt{a, b, m, p, u} <> r, spread(kinds(M.Smelt{a, b, m, p, u} <> r), paces(Nil{}))) : +List<M.Cell>}, f)
    case Con{M.Smelt{a, b, m, p, u}, +r} Con{x, c2} Nil{} Con{w, ar} Con{z, br}:
      Empty.absurd({dye(M.Smelt{a, b, m, p, u} <> r, z <> br) == dye(M.Smelt{a, b, m, p, u} <> r, spread(kinds(M.Smelt{a, b, m, p, u} <> r), paces(Nil{}))) : +List<M.Cell>}, f)
    case Con{M.Smelt{a, b, m, p, u}, +r} Con{x, c2} Con{v, vr} Nil{} Nil{}:
      Empty.absurd({dye(M.Smelt{a, b, m, p, u} <> r, Nil{}) == dye(M.Smelt{a, b, m, p, u} <> r, spread(kinds(M.Smelt{a, b, m, p, u} <> r), paces(v <> vr))) : +List<M.Cell>}, t)
    case Con{M.Smelt{a, b, m, p, u}, +r} Con{x, c2} Con{v, vr} Nil{} Con{z, br}:
      Empty.absurd({dye(M.Smelt{a, b, m, p, u} <> r, z <> br) == dye(M.Smelt{a, b, m, p, u} <> r, spread(kinds(M.Smelt{a, b, m, p, u} <> r), paces(v <> vr))) : +List<M.Cell>}, t)
    case Con{M.Smelt{a, b, m, p, u}, +r} Con{x, c2} Con{v, vr} Con{w, ar} Nil{}:
      Empty.absurd({dye(M.Smelt{a, b, m, p, u} <> r, Nil{}) == dye(M.Smelt{a, b, m, p, u} <> r, spread(kinds(M.Smelt{a, b, m, p, u} <> r), paces(v <> vr))) : +List<M.Cell>}, t)
    case Con{M.Belt{l, y, n}, +r} c +vs Nil{} +bs:
      Empty.absurd({dye(M.Belt{l, y, n} <> r, bs) == dye(M.Belt{l, y, n} <> r, spread(kinds(M.Belt{l, y, n} <> r), paces(vs))) : +List<M.Cell>}, t)
    case Con{M.Belt{l, y, n}, +r} c +vs Con{w, ar} Nil{}:
      Empty.absurd({dye(M.Belt{l, y, n} <> r, Nil{}) == dye(M.Belt{l, y, n} <> r, spread(kinds(M.Belt{l, y, n} <> r), paces(vs))) : +List<M.Cell>}, t)
    case Con{M.Still{}, +r} c +vs Nil{} +bs:
      Empty.absurd({dye(M.Still{} <> r, bs) == dye(M.Still{} <> r, spread(kinds(M.Still{} <> r), paces(vs))) : +List<M.Cell>}, t)
    case Con{M.Still{}, +r} c +vs Con{w, ar} Nil{}:
      Empty.absurd({dye(M.Still{} <> r, Nil{}) == dye(M.Still{} <> r, spread(kinds(M.Still{} <> r), paces(vs))) : +List<M.Cell>}, t)

def end_of(+m: P.Plant, +feeds: +List<P.Feed>, p: P.Pour, clock: Nat, fault: Bool) -> P.Live:
  P.after(m, P.close(feeds, p, clock, fault))

# The end of a tick, after both loops.
def end_two(+m: P.Plant, +feeds: +List<P.Feed>, +levels: +List<Nat>, +coal: Nat, +sand: Nat, w: M.Work, +w2: M.Work, +now: Nat, +fault: Bool, +ks: +List<Bool>, +c: +List<Bool>,
  +vs: +List<U32>, +as: +List<U32>, +bs: +List<U32>, +f: Flags(c, vs), +r: RanIn(ks, w, w2, as, bs, spread(ks, vs)),
  +e: {clocks_in(dial(end_of(m, feeds, P.Pour{levels, coal, sand, w}, now, fault))) == paces(marks(c)) : +List<U32>}) ->
    {end_of(m, feeds, P.Pour{levels, coal, sand, w2}, now, fault) == paint(paces(vs), end_of(m, feeds, P.Pour{levels, coal, sand, w}, now, fault)) : P.Live}:
  match w:
    case M.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      +w1 = {M.Work{cells, done, todo, sold, wrong, lost} : M.Work}
      +R1 = {first({w2 == dyed(w1, bs) : M.Work}, M.Both({dye(cells, as) == cells : +List<M.Cell>}, M.Both(Ties(ks, as, bs, spread(ks, vs)), M.Yes(same_bits(kinds(cells), ks)))), r) : {w2 == dyed(w1, bs) : M.Work}}
      +q2 = {second({w2 == dyed(w1, bs) : M.Work}, M.Both({dye(cells, as) == cells : +List<M.Cell>}, M.Both(Ties(ks, as, bs, spread(ks, vs)), M.Yes(same_bits(kinds(cells), ks)))), r) :
        M.Both({dye(cells, as) == cells : +List<M.Cell>}, M.Both(Ties(ks, as, bs, spread(ks, vs)), M.Yes(same_bits(kinds(cells), ks))))}
      +inv = {first({dye(cells, as) == cells : +List<M.Cell>}, M.Both(Ties(ks, as, bs, spread(ks, vs)), M.Yes(same_bits(kinds(cells), ks))), q2) : {dye(cells, as) == cells : +List<M.Cell>}}
      +q3 = {second({dye(cells, as) == cells : +List<M.Cell>}, M.Both(Ties(ks, as, bs, spread(ks, vs)), M.Yes(same_bits(kinds(cells), ks))), q2) : M.Both(Ties(ks, as, bs, spread(ks, vs)), M.Yes(same_bits(kinds(cells), ks)))}
      +k = {bits_sound(kinds(cells), ks, second(Ties(ks, as, bs, spread(ks, vs)), M.Yes(same_bits(kinds(cells), ks)), q3)) : {kinds(cells) == ks : +List<Bool>}}
      +t = {(%Equal.sym(+List<Bool>, kinds(cells), ks, k) : Ties(_, as, bs, spread(_, vs))
        first(Ties(ks, as, bs, spread(ks, vs)), M.Yes(same_bits(kinds(cells), ks)), q3)) : Ties(kinds(cells), as, bs, spread(kinds(cells), vs))}
      +p = {P.pure_all(feeds, cells) : Bool}
      +rest = {List.reverse.go(&2, Nat, done, todo) : +List<Nat>}
      %Equal.sym(M.Work, w2, dyed(w1, bs), R1) :
        {end_of(m, feeds, P.Pour{levels, coal, sand, _}, now, fault) == paint(paces(vs), end_of(m, feeds, P.Pour{levels, coal, sand, w1}, now, fault)) : P.Live}
      %Equal.sym(Bool, P.pure_all(feeds, dye(cells, bs)), p, pure_all_dye(feeds, cells, bs)) :
        {P.Live{m, P.State{dye(cells, bs), rest, levels, now, fault || (lost || (wrong || Bool.not(_)))}} ==
          P.Live{m, P.State{coat(paces(vs), cells), rest, levels, now, fault || (lost || (wrong || Bool.not(p)))}} : P.Live}
      Equal.cong(+List<M.Cell>, P.Live, y => P.Live{m, P.State{y, rest, levels, now, fault || (lost || (wrong || Bool.not(p)))}}, dye(cells, bs), dye(cells, spread(kinds(cells), paces(vs))),
        coat_end(cells, c, vs, as, bs, f, e, inv, t))

def fuel_of(+parts: +List<M.Part>) -> Nat:
  Nat.mul(4n, List.length(&2, M.Part, parts))

# From the pour on. p2: the same pour under the real clocks.
def ran_two(+m: P.Plant, +parts: +List<M.Part>, +feeds: +List<P.Feed>, p: P.Pour, +now: Nat, +fault: Bool, +ks: +List<Bool>, +c: +List<Bool>, +vs: +List<U32>, +as: +List<U32>,
  +t: Ties(ks, as, spread(ks, vs), spread(ks, vs)), +f: Flags(c, vs), inv: {pour_dyed(p, as) == p : P.Pour}, +ok: M.Yes(clean(fuel_of(parts), parts, Nat.is_eq(now, 0n), ks, P.work_of(p))),
  +e: {clocks_in(dial(end_of(m, feeds, P.ran(parts, now, p), now, fault))) == paces(marks(c)) : +List<U32>}) ->
    {end_of(m, feeds, P.ran(parts, now, pour_dyed(p, spread(ks, vs))), now, fault) == paint(paces(vs), end_of(m, feeds, P.ran(parts, now, p), now, fault)) : P.Live}:
  match p:
    case P.Pour{+levels, +coal, +sand, +w}:
      +bs = {spread(ks, vs) : +List<U32>}
      +fire = {Nat.is_eq(now, 0n) : Bool}
      end_two(m, feeds, levels, coal, sand, M.run(fuel_of(parts), parts, fire, w), M.run(fuel_of(parts), parts, fire, dyed(w, bs)), now, fault, ks, c, vs,
        hued(fuel_of(parts), parts, fire, w, as), hued(fuel_of(parts), parts, fire, w, bs), f,
        run_two(fuel_of(parts), parts, fire, ks, w, as, bs, bs, Equal.trans(+List<M.Cell>, dye(cells_in(w), as), cells_in(dyed(w, as)), cells_in(w), cells_dyed(w, as),
          Equal.cong(P.Pour, +List<M.Cell>, y => cells_in(P.work_of(y)), P.Pour{levels, coal, sand, dyed(w, as)}, P.Pour{levels, coal, sand, w}, inv)), t, ok), e)

def pour_twice(+feeds: +List<P.Feed>, +levels: +List<Nat>, +cells: +List<M.Cell>, +order: +List<Nat>, +us: +List<U32>, +vs: +List<U32>) ->
    {P.pour(feeds, levels, start_pour(coat(vs, cells), order)) == pour_dyed(P.pour(feeds, levels, start_pour(coat(us, cells), order)), spread(kinds(cells), vs)) : P.Pour}:
  +bs = {spread(kinds(cells), vs) : +List<U32>}
  %pour_dye(feeds, levels, start_pour(coat(us, cells), order), bs) : {P.pour(feeds, levels, start_pour(coat(vs, cells), order)) == _ : P.Pour}
  Equal.cong(+List<M.Cell>, P.Pour, y => P.pour(feeds, levels, start_pour(y, order)), coat(vs, cells), dye(coat(us, cells), bs), Equal.sym(+List<M.Cell>, dye(coat(us, cells), bs), coat(vs, cells), coat_twice(cells, us, vs)))

law ports_swap:
  for +x: P.Live
  for +c: +List<Bool>
  for +vs: +List<U32>
  for +f: Flags(c, vs)
  for +t: M.Yes(in_line(paint(marks(c), x)))
  for +e: {clocks_in(dial(P.step(paint(marks(c), x)))) == paces(marks(c)) : +List<U32>}
  {P.step(paint(vs, x)) == paint(paces(vs), P.step(paint(marks(c), x))) : P.Live}

def ports_swap(x, c, vs, f, t, e):
  match x:
    case P.Live{P.Plant{+parts, +feeds}, P.State{+cells, +order, +levels, +clock, +fault}}:
      +ks = {kinds(cells) : +List<Bool>}
      +as = {spread(ks, marks(c)) : +List<U32>}
      +bs = {spread(ks, vs) : +List<U32>}
      +now = {M.later(clock) : Nat}
      +m = {P.Plant{parts, feeds} : P.Plant}
      +p = {P.pour(feeds, levels, start_pour(coat(marks(c), cells), order)) : P.Pour}
      %Equal.sym(P.Pour, P.pour(feeds, levels, start_pour(coat(vs, cells), order)), pour_dyed(p, bs), pour_twice(feeds, levels, cells, order, marks(c), vs)) :
        {end_of(m, feeds, P.ran(parts, now, _), now, fault) == paint(paces(vs), end_of(m, feeds, P.ran(parts, now, p), now, fault)) : P.Live}
      ran_two(m, parts, feeds, p, now, fault, ks, c, vs, as, ties_start(ks, c, vs, f), f,
        Equal.sym(P.Pour, p, pour_dyed(p, as), pour_twice(feeds, levels, cells, order, marks(c), marks(c))),
        (%kinds_dye(cells, as) : M.Yes(clean(fuel_of(parts), parts, Nat.is_eq(now, 0n), _, P.work_of(p)))
         t), e)

law ports_read:
  for +y: P.Live
  for +vs: +List<U32>
  for +e: {size_of_words(vs) == size_of_words(clocks_in(dial(y))) : Nat}
  {dial(paint(vs, y)) == Dial{fault_in(dial(y)), vs} : Dial}

def ports_read(y, vs, e):
  match y:
    case P.Live{m, P.State{+cells, order, levels, clock, +fault}}:
      Equal.cong(+List<U32>, Dial, x => Dial{fault, x}, clocks_of(coat(vs, cells)), vs, coat_read(cells, vs, e))

law ports_again:
  for +y: P.Live
  for +us: +List<U32>
  for +vs: +List<U32>
  for +e: {size_of_words(us) == size_of_words(vs) : Nat}
  {paint(vs, paint(us, y)) == paint(vs, y) : P.Live}

def ports_again(y, us, vs, e):
  match y:
    case P.Live{+m, P.State{+cells, +order, +levels, +clock, +fault}}:
      Equal.cong(+List<M.Cell>, P.Live, x => P.Live{m, P.State{x, order, levels, clock, fault}}, coat(vs, coat(us, cells)), coat(vs, cells),
        (%Equal.sym(+List<Bool>, kinds(coat(us, cells)), kinds(cells), kinds_dye(cells, spread(kinds(cells), us))) : {dye(coat(us, cells), spread(_, vs)) == coat(vs, cells) : +List<M.Cell>}
         coat_twice(cells, us, vs)))

law ports_whole:
  for +y: P.Live
  {paint(clocks_in(dial(y)), y) == y : P.Live}

def ports_whole(y):
  match y:
    case P.Live{+m, P.State{+cells, +order, +levels, +clock, +fault}}:
      Equal.cong(+List<M.Cell>, P.Live, x => P.Live{m, P.State{x, order, levels, clock, fault}}, coat(clocks_of(cells), cells), cells, coat_whole(cells))

# ---- The condition for prints ----

def warm_none(+k: Nat, +t: Nat, +m: Nat, +c: Nat, +h: Le(Nat.mul(k, t), Nat.add(Nat.mul(1n, m), c))) -> Le(Nat.mul(k, t), Nat.add(Nat.mul(1n, m), Nat.add(c, Nat.mul(k, 0n)))):
  lin(Claim{V{0n}, Plus{Times{1n, V{1n}}, Plus{V{2n}, V{3n}}}}, [Claim{V{0n}, Plus{Times{1n, V{1n}}, V{2n}}}], [Nat.mul(k, t), m, c, Nat.mul(k, 0n)], (h, Unit{}), {==})

# What happens in the first w ticks costs at most k w smelter-ticks.
def warmed(~S: Data, ~step: S -> S, ~out: S -> Nat, w: Nat, t: Nat, +s: S, +k: Nat, +c: Nat,
  rest: @+u:Nat -> Le(Nat.mul(k, u), Nat.add(Nat.mul(1n, C.made(~S, ~step, ~out, u, C.run(~S, ~step, w, s))), c))) ->
    Le(Nat.mul(k, t), Nat.add(Nat.mul(1n, C.made(~S, ~step, ~out, t, s)), Nat.add(c, Nat.mul(k, w)))):
  match w t:
    case 0n +t:
      warm_none(k, t, C.made(~S, ~step, ~out, t, s), c, rest(t))
    case 1n++v 0n:
      %Equal.sym(Nat, Nat.mul(k, 0n), 0n, A.mul_zero(k)) : Le(_, Nat.add(Nat.mul(1n, 0n), Nat.add(c, Nat.mul(k, 1n+v))))
      lin(Claim{K{0n}, Plus{Times{1n, K{0n}}, Plus{V{0n}, V{1n}}}}, [], [c, Nat.mul(k, 1n+v)], Unit{}, {==})
    case 1n++v 1n++u:
      %Equal.sym(Nat, Nat.mul(k, 1n+u), Nat.add(k, Nat.mul(k, u)), C.nat_mul_succ(k, u)) :
        Le(_, Nat.add(Nat.mul(1n, Nat.add(out(s), C.made(~S, ~step, ~out, u, step(s)))), Nat.add(c, Nat.mul(k, 1n+v))))
      %Equal.sym(Nat, Nat.mul(k, 1n+v), Nat.add(k, Nat.mul(k, v)), C.nat_mul_succ(k, v)) :
        Le(Nat.add(k, Nat.mul(k, u)), Nat.add(Nat.mul(1n, Nat.add(out(s), C.made(~S, ~step, ~out, u, step(s)))), Nat.add(c, _)))
      lin(Claim{Plus{V{0n}, V{1n}}, Plus{Times{1n, Plus{V{2n}, V{3n}}}, Plus{V{4n}, Plus{V{0n}, V{5n}}}}},
        [Claim{V{1n}, Plus{Times{1n, V{3n}}, Plus{V{4n}, V{5n}}}}],
        [k, Nat.mul(k, u), out(s), C.made(~S, ~step, ~out, u, step(s)), c, Nat.mul(k, v)],
        (warmed(~S, ~step, ~out, v, u, step(s), k, c, rest), Unit{}), {==})

# If no smelter waits for ever from tick w on, only a bounded number of ticks
# is lost in all.
law tireless_later:
  for ~S: Data
  for ~step: S -> S
  for ~dial: S -> Dial
  for +w: Nat
  for +s: S
  for +k: Nat
  for claim: tireless(~S, ~step, ~dial, C.run(~S, ~step, w, s), k)
  tireless(~S, ~step, ~dial, s, k)

def tireless_later(S, step, dial, w, s, k, claim):
  (+c, all) = claim
  (Nat.add(c, Nat.mul(k, w)), +t => as_covers(Nat.mul(k, t),
    Nat.add(Nat.mul(1n, C.made(~S, ~step, ~(x => work_on(~S, ~step, ~dial, x)), t, s)), Nat.add(c, Nat.mul(k, w))),
    warmed(~S, ~step, ~(x => work_on(~S, ~step, ~dial, x)), w, t, s, k, c,
      +u => as_le(Nat.mul(k, u), Nat.add(Nat.mul(1n, C.made(~S, ~step, ~(x => work_on(~S, ~step, ~dial, x)), u, C.run(~S, ~step, w, s))), c), all(u)))))

# The quick condition for a design: after w ticks it is in a state of c, and
# the check of `covered` says yes.
def ready(c: Cover<P.Live>, +x: P.Live) -> Bool:
  covered(~P.Live, ~P.step, ~dial, ~paint, ~in_line, ~P.same_live, c, x)

def quick(+d: P.Design, +w: Nat, +c: Cover<P.Live>) -> Bool:
  ready(c, C.run(~P.Live, ~P.step, w, P.init(float(d))))

law quick_tireless:
  for +d: P.Design
  for +w: Nat
  for +c: Cover<P.Live>
  for +ok: M.Yes(quick(d, w, c))
  tireless(~P.Live, ~P.step, ~dial, P.init(float(d)), smelters_of(P.Live, c))

def quick_tireless(d, w, c, ok):
  tireless_later(~P.Live, ~P.step, ~dial, w, P.init(float(d)), smelters_of(P.Live, c),
    cover_tireless(~P.Live, ~P.step, ~dial, ~paint, ~in_line, ~P.same_live, ~ports_swap, ~ports_read, ~ports_again, ~ports_whole, ~P.live_sound,
      c, C.run(~P.Live, ~P.step, w, P.init(float(d))), ok))

law quick_busy:
  for +q: Rate.Request
  for +d: P.Design
  for +n: Nat
  for +w: Nat
  for +c: Cover<P.Live>
  for +reach: M.Yes(within_reach(q, smelters_of(P.Live, c), n))
  for +ok: M.Yes(quick(d, w, c))
  busy(float(d), q, n)

def quick_busy(q, d, n, w, c, reach, ok):
  tireless_busy(~P.Live, ~P.step, ~dial, P.init(float(d)), q, smelters_of(P.Live, c), n, reach, quick_tireless(d, w, c, ok))

# With the Nominal claim of Ports this is P8.
law quick_runs8:
  for +q: Rate.Request
  for +d: P.Design
  for +n: Nat
  for +w: Nat
  for +c: Cover<P.Live>
  for r: P.runs(q, d, n)
  for +reach: M.Yes(within_reach(q, smelters_of(P.Live, c), n))
  for +ok: M.Yes(quick(d, w, c))
  runs8(q, d, n)

def quick_runs8(q, d, n, w, c, r, reach, ok):
  (r, quick_busy(q, d, n, w, c, reach, ok))

# ---- Checking the condition in pieces ----
#
# The formal kernel can only follow a few ticks at a time. These put pieces
# together to a proof of `quick`.

def taken(n: Nat, cs: +List<Row>) -> +List<Row>:
  match n cs:
    case 1n+m Con{c, r}:
      c <> taken(m, r)
    case _ _:
      Nil{}

def dropped(n: Nat, cs: +List<Row>) -> +List<Row>:
  match n cs:
    case 0n cs:
      cs
    case 1n+m Nil{}:
      Nil{}
    case 1n+m Con{c, r}:
      dropped(m, r)

def followed(cs: +List<Row>, ok: Bool, +x: P.Live) -> Maybe<&2, P.Live>:
  replay(~P.Live, ~P.step, ~dial, ~paint, ~in_line, cs, ok, x)

# A craft of a print, on time or late, as a check follows it.
def follow(cs: +List<Row>, +x: P.Live) -> Maybe<&2, P.Live>:
  followed(cs, True{}, x)

def follow_cut(n: Nat, cs: +List<Row>, ok: Bool, +x: P.Live, +y: P.Live, +e: {followed(taken(n, cs), ok, x) == Some{y} : Maybe<&2, P.Live>}) ->
    {followed(cs, ok, x) == follow(dropped(n, cs), y) : Maybe<&2, P.Live>}:
  match n cs ok:
    case 0n +cs True{}:
      Equal.cong(P.Live, Maybe<&2, P.Live>, z => follow(cs, z), x, y, some_same(P.Live, x, y, e))
    case 0n cs False{}:
      Empty.absurd({followed(cs, False{}, x) == follow(cs, y) : Maybe<&2, P.Live>}, none_some(P.Live, y, e))
    case 1n+m Nil{} True{}:
      e
    case 1n+m Nil{} False{}:
      Empty.absurd({followed(Nil{}, False{}, x) == follow(Nil{}, y) : Maybe<&2, P.Live>}, none_some(P.Live, y, e))
    case 1n++m Con{Row{+c}, +r} True{}:
      +p = {paint(marks(c), x) : P.Live}
      follow_cut(m, r, in_line(p) && full_work(dial(P.step(p)), c), P.step(p), y, e)
    case 1n++m Con{Row{+c}, +r} False{}:
      Empty.absurd({followed(Row{c} <> r, False{}, x) == follow(dropped(m, r), y) : Maybe<&2, P.Live>}, none_some(P.Live, y, e))

# n ticks to y, and the others to z.
law follow_on:
  for +n: Nat
  for +cs: +List<Row>
  for +x: P.Live
  for +y: P.Live
  for +z: P.Live
  for +first: {follow(taken(n, cs), x) == Some{y} : Maybe<&2, P.Live>}
  for +then: {follow(dropped(n, cs), y) == Some{z} : Maybe<&2, P.Live>}
  {follow(cs, x) == Some{z} : Maybe<&2, P.Live>}

def follow_on(n, cs, x, y, z, first, then):
  Equal.trans(Maybe<&2, P.Live>, follow(cs, x), follow(dropped(n, cs), y), Some{z}, follow_cut(n, cs, True{}, x, y, first), then)

# The ticks of cs lead from x to a state of the list.
def Leads(cs: +List<Row>, +x: P.Live, +k: Nat, states: +List<P.Live>) -> Type:
  M.Yes(returns(~P.Live, ~paint, ~P.same_live, follow(cs, x), k, states))

law leads:
  for +cs: +List<Row>
  for +x: P.Live
  for +k: Nat
  for +states: +List<P.Live>
  for +z: P.Live
  for +e: {follow(cs, x) == Some{z} : Maybe<&2, P.Live>}
  for +i: M.Yes(among(~P.Live, ~P.same_live, paint(zeros(k), z), states))
  Leads(cs, x, k, states)

def leads(cs, x, k, states, z, e, i):
  %Equal.sym(Maybe<&2, P.Live>, follow(cs, x), Some{z}, e) : M.Yes(returns(~P.Live, ~paint, ~P.same_live, _, k, states))
  i

def All_lead(xs: +List<P.Live>, +cs: +List<Row>, +k: Nat, +states: +List<P.Live>) -> Type:
  match xs:
    case Nil{}:
      Unit
    case Con{x, r}:
      Leads(cs, x, k, states) & All_lead(r, cs, k, states)

def all_loop(xs: +List<P.Live>, +cs: +List<Row>, +k: Nat, +states: +List<P.Live>, h: All_lead(xs, cs, k, states)) ->
    M.Yes(loops(~P.Live, ~P.step, ~dial, ~paint, ~in_line, ~P.same_live, xs, cs, k, states)):
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      (a, b) = h
      M.joined(returns(~P.Live, ~paint, ~P.same_live, follow(cs, x), k, states),
        loops(~P.Live, ~P.step, ~dial, ~paint, ~in_line, ~P.same_live, r, cs, k, states), a, all_loop(r, cs, k, states, b))

def fits_plan(+lags: +List<Nat>, +xs: +List<Bool>) -> Bool:
  fits_to(plan(lags, xs), Some{rows(lags, xs)}, rows(lags, Nil{})) && some_tick(plan(lags, xs))

def craft_from(+lags: +List<Nat>, +xs: +List<Bool>, +k: Nat, +states: +List<P.Live>, +f: M.Yes(fits_plan(lags, xs)), h: All_lead(states, plan(lags, xs), k, states)) ->
    M.Yes(craft_ok(~P.Live, ~P.step, ~dial, ~paint, ~in_line, ~P.same_live, lags, xs, plan(lags, xs), k, states)):
  +cs = {plan(lags, xs) : +List<Row>}
  +a = {fits_to(cs, Some{rows(lags, xs)}, rows(lags, Nil{})) : Bool}
  +l = {loops(~P.Live, ~P.step, ~dial, ~paint, ~in_line, ~P.same_live, states, cs, k, states) : Bool}
  M.joined(a, some_tick(cs) && l, M.left(a, some_tick(cs), f), M.joined(some_tick(cs), l, M.right(a, some_tick(cs), f), all_loop(states, cs, k, states, h)))

# x: the state after w ticks.
law quick_from:
  for +d: P.Design
  for +w: Nat
  for +lags: +List<Nat>
  for +calm: Nat
  for +states: +List<P.Live>
  for +x: P.Live
  for +reach: {C.run(~P.Live, ~P.step, w, P.init(float(d))) == x : P.Live}
  for +small: M.Yes(Nat.is_le(1n+calm, 1024n))
  for +start: M.Yes(enters(~P.Live, ~dial, ~paint, ~P.same_live, lags, states, x))
  for +f: M.Yes(fits_plan(lags, crafts(1n, Nil{})))
  for +g: M.Yes(fits_plan(lags, late(calm)))
  for on_time: All_lead(states, plan(lags, crafts(1n, Nil{})), size_lags(lags), states)
  for a_tick_late: All_lead(states, plan(lags, late(calm)), size_lags(lags), states)
  M.Yes(quick(d, w, Cover{lags, calm, states}))

def quick_from(d, w, lags, calm, states, x, reach, small, start, f, g, on_time, a_tick_late):
  +k = {size_lags(lags) : Nat}
  +b1 = {Nat.is_le(1n+calm, 1024n) : Bool}
  +b2 = {enters(~P.Live, ~dial, ~paint, ~P.same_live, lags, states, x) : Bool}
  +b3 = {craft_ok(~P.Live, ~P.step, ~dial, ~paint, ~in_line, ~P.same_live, lags, crafts(1n, Nil{}), plan(lags, crafts(1n, Nil{})), k, states) : Bool}
  +b4 = {craft_ok(~P.Live, ~P.step, ~dial, ~paint, ~in_line, ~P.same_live, lags, late(calm), plan(lags, late(calm)), k, states) : Bool}
  %Equal.sym(P.Live, C.run(~P.Live, ~P.step, w, P.init(float(d))), x, reach) : M.Yes(ready(Cover{lags, calm, states}, _))
  M.joined(b1, b2 && (b3 && b4), small, M.joined(b2, b3 && b4, start, M.joined(b3, b4, craft_from(lags, crafts(1n, Nil{}), k, states, f, on_time), craft_from(lags, late(calm), k, states, g, a_tick_late))))

# The same with the two stretches named, so that no check follows ticks twice.
law follow_next:
  for +n: Nat
  for +cs: +List<Row>
  for +ds: +List<Row>
  for +es: +List<Row>
  for +x: P.Live
  for +y: P.Live
  for +z: P.Live
  for t: {taken(n, cs) == ds : +List<Row>}
  for r: {dropped(n, cs) == es : +List<Row>}
  for +first: {follow(ds, x) == Some{y} : Maybe<&2, P.Live>}
  for +then: {follow(es, y) == Some{z} : Maybe<&2, P.Live>}
  {follow(cs, x) == Some{z} : Maybe<&2, P.Live>}

def follow_next(n, cs, ds, es, x, y, z, t, r, first, then):
  follow_on(n, cs, x, y, z,
    (%Equal.sym(+List<Row>, taken(n, cs), ds, t) : {follow(_, x) == Some{y} : Maybe<&2, P.Live>}
     first),
    (%Equal.sym(+List<Row>, dropped(n, cs), es, r) : {follow(_, y) == Some{z} : Maybe<&2, P.Live>}
     then))

# a ticks to y, b more to z: c in all.
law run_on:
  for +a: Nat
  for +b: Nat
  for -c: Nat
  for +x: P.Live
  for +y: P.Live
  for -z: P.Live
  for sum: {Nat.add(a, b) == c : Nat}
  for first: {C.run(~P.Live, ~P.step, a, x) == y : P.Live}
  for then: {C.run(~P.Live, ~P.step, b, y) == z : P.Live}
  {C.run(~P.Live, ~P.step, c, x) == z : P.Live}

def run_on(a, b, c, x, y, z, sum, first, then):
  %sum : {C.run(~P.Live, ~P.step, _, x) == z : P.Live}
  Equal.trans(P.Live, C.run(~P.Live, ~P.step, Nat.add(a, b), x), C.run(~P.Live, ~P.step, b, C.run(~P.Live, ~P.step, a, x)), z, C.run_add(~P.Live, ~P.step, a, b, x),
    (%Equal.sym(P.Live, C.run(~P.Live, ~P.step, a, x), y, first) : {C.run(~P.Live, ~P.step, b, _) == z : P.Live}
     then))

def joined_rows(xs: +List<Row>, +ys: +List<Row>) -> +List<Row>:
  match xs:
    case Nil{}:
      ys
    case Con{x, r}:
      x <> joined_rows(r, ys)

# ---- The Nominal claim from two counted stretches ----

def tally_to(+x: P.Live, +i: Nat) -> Service.Tally<P.Live>:
  Service.count(~P.Live, ~P.beat, i, Service.fresh(P.Live, x))

# i ticks to a, then 1 + m ticks that end where they began. All rates are met
# in that loop. (The same as Ports.decide finds, but checked in pieces.)
def Loop(+x: P.Live, +i: Nat, +m: Nat, +a: Service.Tally<P.Live>, +b: Service.Tally<P.Live>) -> Data:
  M.Both({tally_to(x, i) == a : Service.Tally<P.Live>}, M.Both({tally_to(Service.state_of(P.Live, a), 1n+m) == b : Service.Tally<P.Live>},
    {Service.state_of(P.Live, b) == Service.state_of(P.Live, a) : P.Live}))

def run_state(+x: P.Live, +i: Nat, +a: Service.Tally<P.Live>, +e: {tally_to(x, i) == a : Service.Tally<P.Live>}) -> {C.run(~P.Live, ~P.step, i, x) == Service.state_of(P.Live, a) : P.Live}:
  %e : {C.run(~P.Live, ~P.step, i, x) == Service.state_of(P.Live, _) : P.Live}
  Equal.cong(Service.Tally<P.Live>, P.Live, t => Service.state_of(P.Live, t), Service.ledger(~P.Live, ~P.step, ~P.silicon, ~P.coal, ~P.sand, i, 0n, 0n, 0n, x), tally_to(x, i),
    Equal.sym(Service.Tally<P.Live>, tally_to(x, i), Service.ledger(~P.Live, ~P.step, ~P.silicon, ~P.coal, ~P.sand, i, 0n, 0n, 0n, x),
      Service.count_ok(~P.Live, ~P.step, ~P.silicon, ~P.coal, ~P.sand, ~P.beat, ~P.beats, i, 0n, 0n, 0n, x)))

def loop_closes(+x: P.Live, +i: Nat, +m: Nat, +a: Service.Tally<P.Live>, +b: Service.Tally<P.Live>, +e1: {tally_to(x, i) == a : Service.Tally<P.Live>},
  +e2: {tally_to(Service.state_of(P.Live, a), 1n+m) == b : Service.Tally<P.Live>}, +e3: {Service.state_of(P.Live, b) == Service.state_of(P.Live, a) : P.Live}) ->
    Rep.repeat_at(~P.Live, ~P.step, x, i, 1n+m):
  +sa = {Service.state_of(P.Live, a) : P.Live}
  +u = {run_state(x, i, a, e1) : {C.run(~P.Live, ~P.step, i, x) == sa : P.Live}}
  +v = {Equal.trans(P.Live, C.run(~P.Live, ~P.step, 1n+m, sa), Service.state_of(P.Live, b), sa, run_state(sa, 1n+m, b, e2), e3) : {C.run(~P.Live, ~P.step, 1n+m, sa) == sa : P.Live}}
  %Equal.sym(P.Live, Rep.run(~P.Live, ~P.step, i, x), C.run(~P.Live, ~P.step, i, x), Service.same_run(~P.Live, ~P.step, i, x)) : {_ == Rep.run(~P.Live, ~P.step, Nat.add(i, 1n+m), x) : P.Live}
  %Equal.sym(P.Live, Rep.run(~P.Live, ~P.step, Nat.add(i, 1n+m), x), C.run(~P.Live, ~P.step, Nat.add(i, 1n+m), x), Service.same_run(~P.Live, ~P.step, Nat.add(i, 1n+m), x)) : {C.run(~P.Live, ~P.step, i, x) == _ : P.Live}
  %Equal.sym(P.Live, C.run(~P.Live, ~P.step, Nat.add(i, 1n+m), x), C.run(~P.Live, ~P.step, 1n+m, C.run(~P.Live, ~P.step, i, x)), C.run_add(~P.Live, ~P.step, i, 1n+m, x)) : {C.run(~P.Live, ~P.step, i, x) == _ : P.Live}
  %Equal.sym(P.Live, C.run(~P.Live, ~P.step, i, x), sa, u) : {_ == C.run(~P.Live, ~P.step, 1n+m, _) : P.Live}
  Equal.sym(P.Live, C.run(~P.Live, ~P.step, 1n+m, sa), sa, v)

def loop_repeats(+x: P.Live, +i: Nat, +m: Nat, +a: Service.Tally<P.Live>, +b: Service.Tally<P.Live>, l: Loop(x, i, m, a, b)) -> Rep.repeat_at(~P.Live, ~P.step, x, i, 1n+m):
  (e1, r) = l
  (e2, e3) = r
  loop_closes(x, i, m, a, b, e1, e2, e3)

def loop_laps(+x: P.Live, +i: Nat, +m: Nat, +a: Service.Tally<P.Live>, +b: Service.Tally<P.Live>, l: Loop(x, i, m, a, b)) ->
    {Service.lap(~P.Live, ~P.beat, 1n+m, Service.head(~P.Live, ~P.beat, i, x)) == b : Service.Tally<P.Live>}:
  (+e1, r) = l
  (+e2, e3) = r
  %Equal.sym(Service.Tally<P.Live>, tally_to(x, i), a, e1) : {Service.lap(~P.Live, ~P.beat, 1n+m, _) == b : Service.Tally<P.Live>}
  e2

law runs_from:
  for +w: Rate.Rate
  for +c: Rate.Rate
  for +s: Rate.Rate
  for +d: P.Design
  for +n: Nat
  for +i: Nat
  for +m: Nat
  for +a: Service.Tally<P.Live>
  for +b: Service.Tally<P.Live>
  for ok: M.Yes(P.legal(d, M.split(Rate.Request{w, c, s}, Nat.sub(n, 1n))))
  for +l: Loop(P.init(P.job(d)), i, m, a, b)
  for +e1: M.Yes(Service.enough(Rate.num(Rate.per_tick(w)), Rate.den(Rate.per_tick(w)), n, 1n+m, Service.silicon_of(P.Live, b)))
  for +e2: M.Yes(Service.within(Rate.num(Rate.per_tick(c)), Rate.den(Rate.per_tick(c)), n, 1n+m, Service.coal_of(P.Live, b)))
  for +e3: M.Yes(Service.within(Rate.num(Rate.per_tick(s)), Rate.den(Rate.per_tick(s)), n, 1n+m, Service.sand_of(P.Live, b)))
  P.runs(Rate.Request{w, c, s}, d, n)

def runs_from(w, c, s, d, n, i, m, a, b, ok, l, e1, e2, e3):
  +x = {P.init(P.job(d)) : P.Live}
  +h = {Service.head(~P.Live, ~P.beat, i, x) : Service.Tally<P.Live>}
  +g = {Service.lap(~P.Live, ~P.beat, 1n+m, h) : Service.Tally<P.Live>}
  +rep = {loop_repeats(x, i, m, a, b, l) : Rep.repeat_at(~P.Live, ~P.step, x, i, 1n+m)}
  +gb = {Equal.sym(Service.Tally<P.Live>, g, b, loop_laps(x, i, m, a, b, l)) : {b == g : Service.Tally<P.Live>}}
  (ok, (Service.does_deliver(~P.Live, ~P.step, ~P.silicon, Rate.per_tick(w), n, x, i, m, rep, Service.silicon_of(P.Live, h), Service.silicon_of(P.Live, g),
      u => Service.silicon_ok(~P.Live, ~P.step, ~P.silicon, ~P.coal, ~P.sand, ~P.beat, ~P.beats, i, 1n+m, x),
      (%gb : M.Yes(Service.enough(Rate.num(Rate.per_tick(w)), Rate.den(Rate.per_tick(w)), n, 1n+m, Service.silicon_of(P.Live, _)))
       e1)),
    (Service.does_draw(~P.Live, ~P.step, ~P.coal, Rate.per_tick(c), n, x, i, m, rep, Service.coal_of(P.Live, h), Service.coal_of(P.Live, g),
      u => Service.coal_ok(~P.Live, ~P.step, ~P.silicon, ~P.coal, ~P.sand, ~P.beat, ~P.beats, i, 1n+m, x),
      (%gb : M.Yes(Service.within(Rate.num(Rate.per_tick(c)), Rate.den(Rate.per_tick(c)), n, 1n+m, Service.coal_of(P.Live, _)))
       e2)),
    Service.does_draw(~P.Live, ~P.step, ~P.sand, Rate.per_tick(s), n, x, i, m, rep, Service.sand_of(P.Live, h), Service.sand_of(P.Live, g),
      u => Service.sand_ok(~P.Live, ~P.step, ~P.silicon, ~P.coal, ~P.sand, ~P.beat, ~P.beats, i, 1n+m, x),
      (%gb : M.Yes(Service.within(Rate.num(Rate.per_tick(s)), Rate.den(Rate.per_tick(s)), n, 1n+m, Service.sand_of(P.Live, _)))
       e3)))))

def tallied(n: Nat, t: Service.Tally<P.Live>) -> Service.Tally<P.Live>:
  Service.count(~P.Live, ~P.beat, n, t)

def tallied_add(a: Nat, +b: Nat, +t: Service.Tally<P.Live>) -> {tallied(Nat.add(a, b), t) == tallied(b, tallied(a, t)) : Service.Tally<P.Live>}:
  match a:
    case 0n:
      {==}
    case 1n+p:
      tallied_add(p, b, Service.tock(~P.Live, ~P.beat, t))

law tally_on:
  for +a: Nat
  for +b: Nat
  for -c: Nat
  for +t: Service.Tally<P.Live>
  for +u: Service.Tally<P.Live>
  for -v: Service.Tally<P.Live>
  for sum: {Nat.add(a, b) == c : Nat}
  for first: {tallied(a, t) == u : Service.Tally<P.Live>}
  for then: {tallied(b, u) == v : Service.Tally<P.Live>}
  {tallied(c, t) == v : Service.Tally<P.Live>}

def tally_on(a, b, c, t, u, v, sum, first, then):
  %sum : {tallied(_, t) == v : Service.Tally<P.Live>}
  Equal.trans(Service.Tally<P.Live>, tallied(Nat.add(a, b), t), tallied(b, tallied(a, t)), v, tallied_add(a, b, t),
    (%Equal.sym(Service.Tally<P.Live>, tallied(a, t), u, first) : {tallied(b, _) == v : Service.Tally<P.Live>}
     then))

# A loop from tallies that are written out.
law loop_from:
  for +x: P.Live
  for +i: Nat
  for +m: Nat
  for -s: Service.Tally<P.Live>
  for -t: Service.Tally<P.Live>
  for -a: Service.Tally<P.Live>
  for -b: Service.Tally<P.Live>
  for start: {s == Service.fresh(P.Live, x) : Service.Tally<P.Live>}
  for reach: {tallied(i, s) == a : Service.Tally<P.Live>}
  for again: {t == Service.fresh(P.Live, Service.state_of(P.Live, a)) : Service.Tally<P.Live>}
  for around: {tallied(1n+m, t) == b : Service.Tally<P.Live>}
  for back: {Service.state_of(P.Live, b) == Service.state_of(P.Live, a) : P.Live}
  Loop(x, i, m, a, b)

def loop_from(x, i, m, s, t, a, b, start, reach, again, around, back):
  ((%start : {tallied(i, _) == a : Service.Tally<P.Live>}
    reach), ((%again : {tallied(1n+m, _) == b : Service.Tally<P.Live>}
    around), back))

# The formal kernel follows a print's ticks again whenever it has to unfold a
# type that mentions them, so the pieces are put together under equations, one
# state of the cover at a time.

def loops_none(+xs: +List<P.Live>, +cs: +List<Row>, +k: Nat, +states: +List<P.Live>, +e: {xs == Nil{} : +List<P.Live>}) ->
    M.Yes(loops(~P.Live, ~P.step, ~dial, ~paint, ~in_line, ~P.same_live, xs, cs, k, states)):
  %Equal.sym(+List<P.Live>, xs, Nil{}, e) : M.Yes(loops(~P.Live, ~P.step, ~dial, ~paint, ~in_line, ~P.same_live, _, cs, k, states))
  {==}

def loops_next(+xs: +List<P.Live>, +x: P.Live, +r: +List<P.Live>, +cs: +List<Row>, +k: Nat, +states: +List<P.Live>, +e: {xs == x <> r : +List<P.Live>},
  lead: Leads(cs, x, k, states), +rest: M.Yes(loops(~P.Live, ~P.step, ~dial, ~paint, ~in_line, ~P.same_live, r, cs, k, states))) ->
    M.Yes(loops(~P.Live, ~P.step, ~dial, ~paint, ~in_line, ~P.same_live, xs, cs, k, states)):
  %Equal.sym(+List<P.Live>, xs, x <> r, e) : M.Yes(loops(~P.Live, ~P.step, ~dial, ~paint, ~in_line, ~P.same_live, _, cs, k, states))
  M.joined(returns(~P.Live, ~paint, ~P.same_live, follow(cs, x), k, states), loops(~P.Live, ~P.step, ~dial, ~paint, ~in_line, ~P.same_live, r, cs, k, states), lead, rest)

def loops_go(+xs: +List<P.Live>, +x: P.Live, +r: +List<P.Live>, +cs: +List<Row>, +k: Nat, +states: +List<P.Live>, +z: P.Live, +e: {xs == x <> r : +List<P.Live>},
  +f: {follow(cs, x) == Some{z} : Maybe<&2, P.Live>}, +i: M.Yes(among(~P.Live, ~P.same_live, paint(zeros(k), z), states)), +rest: M.Yes(loops(~P.Live, ~P.step, ~dial, ~paint, ~in_line, ~P.same_live, r, cs, k, states))) -> M.Yes(loops(~P.Live, ~P.step, ~dial, ~paint, ~in_line, ~P.same_live, xs, cs, k, states)):
  loops_next(xs, x, r, cs, k, states, e, leads(cs, x, k, states, z, f, i), rest)

def craft_named(+lags: +List<Nat>, +xs: +List<Bool>, +k: Nat, +states: +List<P.Live>, +f: M.Yes(fits_plan(lags, xs)), +h: M.Yes(loops(~P.Live, ~P.step, ~dial, ~paint, ~in_line, ~P.same_live, states, plan(lags, xs), k, states))) ->
    M.Yes(craft_ok(~P.Live, ~P.step, ~dial, ~paint, ~in_line, ~P.same_live, lags, xs, plan(lags, xs), k, states)):
  +cs = {plan(lags, xs) : +List<Row>}
  +a = {fits_to(cs, Some{rows(lags, xs)}, rows(lags, Nil{})) : Bool}
  +l = {loops(~P.Live, ~P.step, ~dial, ~paint, ~in_line, ~P.same_live, states, cs, k, states) : Bool}
  M.joined(a, some_tick(cs) && l, M.left(a, some_tick(cs), f), M.joined(some_tick(cs), l, M.right(a, some_tick(cs), f), h))

def quick_named(+d: P.Design, +w: Nat, +lags: +List<Nat>, +calm: Nat, +states: +List<P.Live>, +x: P.Live, +k: Nat, +ck: {size_lags(lags) == k : Nat},
  +reach: {C.run(~P.Live, ~P.step, w, P.init(float(d))) == x : P.Live},
  +small: M.Yes(Nat.is_le(1n+calm, 1024n)),
  +start: M.Yes(enters(~P.Live, ~dial, ~paint, ~P.same_live, lags, states, x)),
  +f: M.Yes(fits_plan(lags, crafts(1n, Nil{}))), +g: M.Yes(fits_plan(lags, late(calm))),
  +a: M.Yes(loops(~P.Live, ~P.step, ~dial, ~paint, ~in_line, ~P.same_live, states, plan(lags, crafts(1n, Nil{})), k, states)),
  +b: M.Yes(loops(~P.Live, ~P.step, ~dial, ~paint, ~in_line, ~P.same_live, states, plan(lags, late(calm)), k, states))) -> M.Yes(quick(d, w, Cover{lags, calm, states})):
  +xs = {crafts(1n, Nil{}) : +List<Bool>}
  +ys = {late(calm) : +List<Bool>}
  +c1 = {plan(lags, xs) : +List<Row>}
  +c2 = {plan(lags, ys) : +List<Row>}
  +n = {size_lags(lags) : Nat}
  +b1 = {Nat.is_le(1n+calm, 1024n) : Bool}
  +b2 = {enters(~P.Live, ~dial, ~paint, ~P.same_live, lags, states, x) : Bool}
  +b3 = {craft_ok(~P.Live, ~P.step, ~dial, ~paint, ~in_line, ~P.same_live, lags, xs, c1, n, states) : Bool}
  +b4 = {craft_ok(~P.Live, ~P.step, ~dial, ~paint, ~in_line, ~P.same_live, lags, ys, c2, n, states) : Bool}
  %Equal.sym(P.Live, C.run(~P.Live, ~P.step, w, P.init(float(d))), x, reach) : M.Yes(ready(Cover{lags, calm, states}, _))
  M.joined(b1, b2 && (b3 && b4), small, M.joined(b2, b3 && b4, start, M.joined(b3, b4,
    craft_named(lags, xs, n, states, f, (%Equal.sym(Nat, n, k, ck) : M.Yes(loops(~P.Live, ~P.step, ~dial, ~paint, ~in_line, ~P.same_live, states, c1, _, states)) a)),
    craft_named(lags, ys, n, states, g, (%Equal.sym(Nat, n, k, ck) : M.Yes(loops(~P.Live, ~P.step, ~dial, ~paint, ~in_line, ~P.same_live, states, c2, _, states)) b)))))
