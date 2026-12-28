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
