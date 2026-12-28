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

# ---- How far a belt moves its items in a tick ----

# s: what every item gains at least in a tick, if nothing is in its way.
# g: the most an item can trail the one ahead when it is held up by it. Both
# leave room for the rounding. gp is the game's gap. The two constants that are
# large (gp, and one below) stay variables, or the checker would unfold them.
def Tempo(+speed: U32, +gp: U32, +s: Nat, +g: Nat) -> Data:
  M.Both(Le(Nat.add(s, 32n), val(speed)), M.Both(Le(Nat.add(val(gp), 96n), g), Under(speed, 536870912)))

def tempo_s(+speed: U32, +gp: U32, +s: Nat, +g: Nat, +ok: Tempo(speed, gp, s, g)) -> Le(Nat.add(s, 32n), val(speed)):
  first(Le(Nat.add(s, 32n), val(speed)), M.Both(Le(Nat.add(val(gp), 96n), g), Under(speed, 536870912)), ok)

def tempo_g(+speed: U32, +gp: U32, +s: Nat, +g: Nat, +ok: Tempo(speed, gp, s, g)) -> Le(Nat.add(val(gp), 96n), g):
  first(Le(Nat.add(val(gp), 96n), g), Under(speed, 536870912),
    second(Le(Nat.add(s, 32n), val(speed)), M.Both(Le(Nat.add(val(gp), 96n), g), Under(speed, 536870912)), ok))

def tempo_v(+speed: U32, +gp: U32, +s: Nat, +g: Nat, +ok: Tempo(speed, gp, s, g)) -> Under(speed, 536870912):
  second(Le(Nat.add(val(gp), 96n), g), Under(speed, 536870912),
    second(Le(Nat.add(s, 32n), val(speed)), M.Both(Le(Nat.add(val(gp), 96n), g), Under(speed, 536870912)), ok))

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

def round_one(+x: U32, +le: Below(x, M.one())) -> Below(M.rounded(x), M.one()):
  rounded_under(x, 536870912, 536870912, le, lt_of(x, 536870912, 1073741824, le, {==}), {==})

# p + q stays below 2^30 for p up to 2^29 and q below it.
def sum_top(+a: U32, +b: U32, +h: U32, +k: U32, +t: U32, +th: M.No(tall32(h)), +tk: M.No(tall32(k)), +x: Below(a, h), +y: Below(b, k),
  +e: Under((h + k : U32), t)) -> Under((a + b : U32), t):
  lt_of((a + b : U32), (h + k : U32), t, val_le((a + b : U32), (h + k : U32),
    lin(Claim{V{0n}, V{1n}}, [Claim{V{0n}, Plus{V{2n}, V{3n}}}, Claim{Plus{V{4n}, V{5n}}, V{1n}}, Claim{V{2n}, V{4n}}, Claim{V{3n}, V{5n}}],
      [val((a + b : U32)), val((h + k : U32)), val(a), val(b), val(h), val(k)],
      (add_most(a, b, small(a, h, x, th), small(b, k, y, tk)), (add_least(h, k, th, tk), (le_val(a, h, x), (le_val(b, k, y), Unit{})))), {==})), e)

def push_top(+a: U32, +b: U32, +x: Below(a, M.one()), +y: Under(b, 536870912)) -> Under((a + b : U32), 1073741824):
  sum_top(a, b, 536870912, 536870911, 1073741824, {==}, {==}, x, lt_down(b, 536870912, y), {==})

# Capping at one keeps any lower bound that one meets too.
def cap_least(+o: U32, +x: U32, +n: Nat, b: Bool, +a: Le(n, val(x)), +c: Le(n, val(o))) -> Le(n, val(M.pick(b, o, x))):
  match b:
    case True{}:
      c
    case False{}:
      a

def capped_least(+x: U32, +n: Nat, +a: Le(n, val(x)), +c: Le(n, val(M.one()))) -> Le(n, val(M.within(M.lower(x, M.one())))):
  cap_least(M.one(), M.lower(x, M.one()), n, U32.is_lt(M.one(), M.lower(x, M.one())),
    cap_least(M.one(), x, n, U32.is_lt(M.one(), x), a, c), c)

# An item that has not reached the end was not capped.
def uncapped(+o: U32, +x: U32, b: Bool, +e: M.No(U32.is_le(o, M.pick(b, o, x)))) -> Le(val(x), val(M.pick(b, o, x))):
  match b:
    case True{}:
      Empty.absurd(Le(val(x), val(o)), apart(val(o), val(o), nle_val(o, o, e), A.le_refl(val(o))))
    case False{}:
      A.le_refl(val(x))

def no_deeper(+y: U32, b: Bool, +e: M.No(U32.is_le(M.one(), M.pick(b, M.one(), y)))) -> M.No(U32.is_le(M.one(), y)):
  match b:
    case True{}:
      Empty.absurd(M.No(U32.is_le(M.one(), y)), A.true_false(e))
    case False{}:
      e

def not_end(+x: U32, +e: M.No(U32.is_le(M.one(), M.within(M.lower(x, M.one()))))) -> Le(val(x), val(M.within(M.lower(x, M.one())))):
  +y = {M.lower(x, M.one()) : U32}
  +a = {uncapped(M.one(), y, U32.is_lt(M.one(), y), e) : Le(val(y), val(M.within(y)))}
  A.le_trans(val(x), val(y), val(M.within(y)), uncapped(M.one(), x, U32.is_lt(M.one(), x), no_deeper(y, U32.is_lt(M.one(), y), e)), a)

# The front item: at the end, or a full step further.
def lead_goes(+p: U32, +speed: U32, +gp: U32, +s: Nat, +g: Nat, +ok: Tempo(speed, gp, s, g), +le: Below(p, M.one()),
  +e: M.No(U32.is_le(M.one(), M.lead(p, speed, M.one())))) -> Le(Nat.add(val(p), s), val(M.lead(p, speed, M.one()))):
  +v = tempo_v(speed, gp, s, g, ok)
  +x = {(p + speed : U32) : U32}
  lin(Claim{Plus{V{0n}, V{1n}}, V{2n}},
    [Claim{Plus{V{0n}, V{3n}}, V{4n}}, Claim{Plus{V{1n}, K{32n}}, V{3n}}, Claim{V{4n}, Plus{V{5n}, K{32n}}}, Claim{V{5n}, V{2n}}],
    [val(p), s, val(M.lead(p, speed, M.one())), val(speed), val(x), val(M.rounded(x))],
    (add_least(p, speed, small(p, 536870912, le, {==}), small(speed, 536870912, lt_le(speed, 536870912, v), {==})),
      (tempo_s(speed, gp, s, g, ok), (round_loses(x, push_top(p, speed, le, v)), (not_end(M.rounded(x), e), Unit{})))), {==})

def diff_one(+a: U32, +b: U32, +o: U32, +h: Le(val(b), val(a)), +le: Below(a, o)) -> Below((a - b : U32), o):
  val_le((a - b : U32), o, lin(Claim{V{0n}, V{1n}}, [Claim{Plus{V{0n}, V{2n}}, V{3n}}, Claim{V{3n}, V{1n}}],
    [val((a - b : U32)), val(o), val(b), val(a)], (sub_val(a, b, h), (le_val(a, o, le), Unit{})), {==}))

def as_true(+a: Nat, +r: U32, +c: Nat, h: Le(a, Nat.add(val(r), c))) -> Le(a, Nat.add(val(M.pick(True{}, r, 0)), c)):
  h

def pad(+a: Nat, +z: Nat, +b: Nat, +h: Le(a, b)) -> Le(a, Nat.add(z, Nat.add(b, 32n))):
  lin(Claim{V{0n}, Plus{V{2n}, Plus{V{1n}, K{32n}}}}, [Claim{V{0n}, V{1n}}], [a, b, z], (h, Unit{}), {==})

def as_false(+a: Nat, +r: U32, +o: U32, +b: Nat, +h: Le(a, b)) -> Le(a, Nat.add(val(M.pick(False{}, r, o)), Nat.add(b, 32n))):
  pad(a, val(o), b, h)

def above_sum(+a: Nat, +r: Nat, +b: Nat, +x: Nat, +h: Le(a, Nat.add(x, b)), +k: Le(x, Nat.add(r, 32n))) -> Le(a, Nat.add(r, Nat.add(b, 32n))):
  lin(Claim{V{0n}, Plus{V{1n}, Plus{V{2n}, K{32n}}}}, [Claim{V{0n}, Plus{V{3n}, V{2n}}}, Claim{V{3n}, Plus{V{1n}, K{32n}}}],
    [a, r, b, x], (h, (k, Unit{})), {==})

# max(a - b, 0), rounded, loses at most 32 and stays at most one.
def above_least(+a: U32, +b: U32, b0: Bool, +e: {U32.is_lt(b, a) == b0 : Bool}, +le: Below(a, M.one())) ->
    Le(val(a), Nat.add(val(M.pick(b0, M.rounded((a - b : U32)), 0)), Nat.add(val(b), 32n))):
  match b0:
    case True{}:
      +x = {(a - b : U32) : U32}
      as_true(val(a), M.rounded(x), Nat.add(val(b), 32n), above_sum(val(a), val(M.rounded(x)), val(b), val(x),
        sub_keeps(a, b), round_loses(x, lt_of(x, M.one(), 1073741824, diff_one(a, b, M.one(), le_val(b, a, lt_le(b, a, e)), le), {==}))))
    case False{}:
      as_false(val(a), M.rounded((a - b : U32)), 0, val(b), nlt_val(b, a, e))

def above_one(+a: U32, +b: U32, b0: Bool, +e: {U32.is_lt(b, a) == b0 : Bool}, +le: Below(a, M.one())) ->
    Below(M.pick(b0, M.rounded((a - b : U32)), 0), M.one()):
  match b0:
    case True{}:
      round_one((a - b : U32), diff_one(a, b, M.one(), le_val(b, a, lt_le(b, a, e)), le))
    case False{}:
      {==}

def lower_l(+x: U32, +y: U32) -> Below(M.lower(x, y), x):
  lower_le(x, y, U32.is_lt(y, x), {==})

def lower_r.if(+x: U32, +y: U32, b: Bool, e: {U32.is_lt(y, x) == b : Bool}) -> Below(M.pick(b, y, x), y):
  match b:
    case True{}:
      val_le(y, y, A.le_refl(val(y)))
    case False{}:
      val_le(x, y, nlt_val(y, x, e))

def lower_r(+x: U32, +y: U32) -> Below(M.lower(x, y), y):
  lower_r.if(x, y, U32.is_lt(y, x), {==})

# n is met by the lower of two if it is met by both.
def lower_least(+x: U32, +y: U32, +n: Nat, b: Bool, +a: Le(n, val(x)), +c: Le(n, val(y))) -> Le(n, val(M.pick(b, y, x))):
  match b:
    case True{}:
      c
    case False{}:
      a

# An item behind `ahead`: any level m that ahead passes with g to spare, and
# that a full step would reach, is reached. (f + n is that level, f the credit.)
def follow_goes.at(+q: U32, +ahead: U32, +speed: U32, +gp: U32, +s: Nat, +g: Nat, +ok: Tempo(speed, gp, s, g), +n: Nat, +f: Nat,
  b: Bool, +dist: U32, +far: Le(val(ahead), Nat.add(val(dist), Nat.add(val(q), Nat.add(val(gp), 64n)))),
  +le: Below(q, M.one()), +small_: Below(M.pick(b, speed, dist), speed),
  +a: Le(Nat.add(n, g), Nat.add(val(ahead), f)), +c: Le(n, Nat.add(Nat.add(val(q), s), f))) ->
    Le(n, Nat.add(val(M.rounded((q + M.pick(b, speed, dist) : U32))), f)):
  match b:
    case True{}:
      +x = {(q + speed : U32) : U32}
      +v = tempo_v(speed, gp, s, g, ok)
      lin(Claim{V{0n}, Plus{V{1n}, V{2n}}},
        [Claim{Plus{V{3n}, V{4n}}, V{5n}}, Claim{Plus{V{6n}, K{32n}}, V{4n}}, Claim{V{5n}, Plus{V{1n}, K{32n}}}, Claim{V{0n}, Plus{Plus{V{3n}, V{6n}}, V{2n}}}],
        [n, val(M.rounded(x)), f, val(q), val(speed), val(x), s],
        (add_least(q, speed, small(q, 536870912, le, {==}), small(speed, 536870912, lt_le(speed, 536870912, v), {==})),
          (tempo_s(speed, gp, s, g, ok), (round_loses(x, push_top(q, speed, le, v)), (c, Unit{})))), {==})
    case False{}:
      +x = {(q + dist : U32) : U32}
      +v = {lt_of(dist, speed, 536870912, small_, tempo_v(speed, gp, s, g, ok)) : Under(dist, 536870912)}
      lin(Claim{V{0n}, Plus{V{1n}, V{2n}}},
        [Claim{Plus{V{3n}, V{4n}}, V{5n}}, Claim{V{5n}, Plus{V{1n}, K{32n}}}, Claim{Plus{V{0n}, V{6n}}, Plus{V{7n}, V{2n}}},
          Claim{V{7n}, Plus{V{4n}, Plus{V{3n}, Plus{V{8n}, K{64n}}}}}, Claim{Plus{V{8n}, K{96n}}, V{6n}}],
        [n, val(M.rounded(x)), f, val(q), val(dist), val(x), g, val(ahead), val(gp)],
        (add_least(q, dist, small(q, 536870912, le, {==}), small(dist, 536870912, lt_le(dist, 536870912, v), {==})),
          (round_loses(x, push_top(q, dist, le, v)), (a, (far, (tempo_g(speed, gp, s, g, ok), Unit{}))))), {==})

def cap_more(+o: U32, +x: U32, +n: Nat, +f: Nat, b: Bool, +a: Le(n, Nat.add(val(x), f)), +c: Le(n, Nat.add(val(o), f))) ->
    Le(n, Nat.add(val(M.pick(b, o, x)), f)):
  match b:
    case True{}:
      c
    case False{}:
      a

def capped_more(+x: U32, +n: Nat, +f: Nat, +a: Le(n, Nat.add(val(x), f)), +c: Le(n, Nat.add(val(M.one()), f))) ->
    Le(n, Nat.add(val(M.within(M.lower(x, M.one()))), f)):
  cap_more(M.one(), M.lower(x, M.one()), n, f, U32.is_lt(M.one(), M.lower(x, M.one())),
    cap_more(M.one(), x, n, f, U32.is_lt(M.one(), x), a, c), c)

def below_one(+n: Nat, +g: Nat, +f: Nat, +x: U32, +o: U32, +a: Le(Nat.add(n, g), Nat.add(val(x), f)), +le: Below(x, o)) ->
    Le(n, Nat.add(val(o), f)):
  lin(Claim{V{0n}, Plus{V{3n}, V{2n}}}, [Claim{Plus{V{0n}, V{1n}}, Plus{V{4n}, V{2n}}}, Claim{V{4n}, V{3n}}],
    [n, g, f, val(o), val(x)], (a, (le_val(x, o, le), Unit{})), {==})

# How far the gap to the item ahead lets q move, with what rounding loses.
def distance(+q: U32, +ahead: U32, +gp: U32, +lo: Below(ahead, M.one())) ->
    Le(val(ahead), Nat.add(val(M.above(M.above(ahead, gp), q)), Nat.add(val(q), Nat.add(val(gp), 64n)))):
  +u = {M.above(ahead, gp) : U32}
  lin(Claim{V{0n}, Plus{V{1n}, Plus{V{2n}, Plus{V{3n}, K{64n}}}}},
    [Claim{V{0n}, Plus{V{4n}, Plus{V{3n}, K{32n}}}}, Claim{V{4n}, Plus{V{1n}, Plus{V{2n}, K{32n}}}}],
    [val(ahead), val(M.above(u, q)), val(q), val(gp), val(u)],
    (above_least(ahead, gp, U32.is_lt(gp, ahead), {==}, lo),
      (above_least(u, q, U32.is_lt(q, u), {==}, above_one(ahead, gp, U32.is_lt(gp, ahead), {==}, lo)), Unit{})), {==})

def follow_goes(+q: U32, +ahead: U32, +speed: U32, +s: Nat, +g: Nat, +ok: Tempo(speed, M.gap(), s, g), +n: Nat, +f: Nat,
  +le: Below(q, M.one()), +lo: Below(ahead, M.one()),
  +a: Le(Nat.add(n, g), Nat.add(val(ahead), f)), +c: Le(n, Nat.add(Nat.add(val(q), s), f))) ->
    Le(n, Nat.add(val(M.follow(q, ahead, speed, M.one())), f)):
  +dist = {M.above(M.above(ahead, M.gap()), q) : U32}
  capped_more(M.rounded((q + M.lower(dist, speed) : U32)), n, f,
    follow_goes.at(q, ahead, speed, M.gap(), s, g, ok, n, f, U32.is_lt(speed, dist), dist, distance(q, ahead, M.gap(), lo), le,
      lower_r(dist, speed), a, c), below_one(n, g, f, ahead, M.one(), a, lo))

# ---- Credit: when every item is far enough from the entrance ----

# With f more progress each, the i-th item from the rear would be at t + i g.
# At f = 0 the entrance is open, for the next item to enter at least g behind.
def Clear(+t: Nat, +g: Nat, +f: Nat, l: M.Load) -> Data:
  match l:
    case M.Empty{}:
      Unit
    case M.One{a, p}:
      Le(t, Nat.add(val(p), f))
    case M.Two{a, p, b, q}:
      M.Both(Le(Nat.add(t, g), Nat.add(val(p), f)), Le(t, Nat.add(val(q), f)))
    case M.Three{a, p, b, q, c, r}:
      M.Both(Le(Nat.add(Nat.add(t, g), g), Nat.add(val(p), f)), M.Both(Le(Nat.add(t, g), Nat.add(val(q), f)), Le(t, Nat.add(val(r), f))))

# The rearmost item, as a belt records it.
def rear(l: M.Load) -> U32:
  match l:
    case M.Empty{}:
      M.one()
    case M.One{a, p}:
      p
    case M.Two{a, +p, b, +q}:
      M.lower(p, q)
    case M.Three{a, +p, b, +q, c, +r}:
      M.lower(M.lower(p, q), r)

def items(l: M.Load) -> +List<M.Item>:
  match l:
    case M.Empty{}:
      Nil{}
    case M.One{a, p}:
      [a]
    case M.Two{a, p, b, q}:
      [a, b]
    case M.Three{a, p, b, q, c, r}:
      [a, b, c]

# ---- One belt, one tick ----

def Pick(b: Bool, A: Data, B: Data) -> Data:
  match b:
    case True{}:
      A
    case False{}:
      B

def OneOf(A: Data, B: Data) -> Data:
  +Sigma<Bool, b => Pick(b, A, B)>

def Unless(b: Bool, A: Data) -> Data:
  match b:
    case True{}:
      Unit
    case False{}:
      A

# What an offer leads to: R of the world with the item gone, or, refused, Stuck.
def Went(~E: Data, ~R: E -> +List<M.Item> -> M.Work -> Data, ~Stuck: E -> Data, +e: E, +rest: +List<M.Item>, o: Maybe<&2, M.Work>) -> Data:
  match o:
    case Some{v}:
      R(e, rest, v)
    case None{}:
      Stuck(e)

def went(~E: Data, ~R: E -> +List<M.Item> -> M.Work -> Data, ~Stuck: E -> Data, o: Maybe<&2, M.Work>, +e: E, +rest: +List<M.Item>,
  yes: @+v:M.Work -> @+q:{o == Some{v} : Maybe<&2, M.Work>} -> R(e, rest, v), no: @+q:{o == None{} : Maybe<&2, M.Work>} -> Stuck(e)) ->
    Went(~E, ~R, ~Stuck, e, rest, o):
  match o:
    case Some{+v}:
      yes(v, {==})
    case None{}:
      no({==})

def Lying(l: M.Load) -> Data:
  match l:
    case M.Empty{}:
      Unit
    case M.One{a, p}:
      Below(p, M.one())
    case M.Two{a, p, b, q}:
      M.Both(Below(p, M.one()), Below(q, M.one()))
    case M.Three{a, p, b, q, c, r}:
      M.Both(Below(p, M.one()), M.Both(Below(q, M.one()), Below(r, M.one())))

# Only an empty belt can be asleep.
def Awake(l: M.Load, nap: Nat) -> Data:
  match l:
    case M.Empty{}:
      Unit
    case o:
      M.No(Nat.is_eq(nap, 60n))

# A belt after its update: its items spread out with a credit of f, or stuck.
def Rolled(~E: Data, ~R: E -> +List<M.Item> -> M.Work -> Data, ~Stuck: E -> Data, +e: E, +t: Nat, +g: Nat, +f: Nat, r: M.Moved) -> Data:
  match r:
    case M.Moved{c, w}:
      match c:
        case M.Belt{+l, low, nap}:
          M.Both({low == rear(l) : U32}, M.Both(Lying(l), M.Both(Awake(l, nap), M.Both(R(e, items(l), w), OneOf(Clear(t, g, f, l), Stuck(e))))))
        case o:
          Empty

def at_most(+x: U32, +e: M.AtMost(x)) -> Below(x, M.one()):
  val_le(x, M.one(), nlt_val(M.one(), x, e))

def lead_one(+p: U32, +speed: U32) -> Below(M.lead(p, speed, M.one()), M.one()):
  at_most(M.lead(p, speed, M.one()), M.lead_ok(p, speed, M.one()))

def follow_one(+q: U32, +ahead: U32, +speed: U32) -> Below(M.follow(q, ahead, speed, M.one()), M.one()):
  at_most(M.follow(q, ahead, speed, M.one()), M.follow_ok(q, ahead, speed, M.one()))

# A leading item reaches any level its full step would, unless it is at the end.
def lead_at.if(b: Bool, +p: U32, +speed: U32, +s: Nat, +g: Nat, +ok: Tempo(speed, M.gap(), s, g), +le: Below(p, M.one()), +n: Nat, +f: Nat,
  +c: Le(n, Nat.add(val(p), Nat.add(s, f))), +e: {U32.is_le(M.one(), M.lead(p, speed, M.one())) == b : Bool}) ->
    Unless(b, Le(n, Nat.add(val(M.lead(p, speed, M.one())), f))):
  match b:
    case True{}:
      Unit{}
    case False{}:
      lin(Claim{V{0n}, Plus{V{1n}, V{2n}}}, [Claim{V{0n}, Plus{V{3n}, Plus{V{4n}, V{2n}}}}, Claim{Plus{V{3n}, V{4n}}, V{1n}}],
        [n, val(M.lead(p, speed, M.one())), f, val(p), s], (c, (lead_goes(p, speed, M.gap(), s, g, ok, le, e), Unit{})), {==})

def lead_at(+p: U32, +speed: U32, +s: Nat, +g: Nat, +ok: Tempo(speed, M.gap(), s, g), +le: Below(p, M.one()), +n: Nat, +f: Nat,
  +c: Le(n, Nat.add(val(p), Nat.add(s, f)))) -> Unless(U32.is_le(M.one(), M.lead(p, speed, M.one())), Le(n, Nat.add(val(M.lead(p, speed, M.one())), f))):
  lead_at.if(U32.is_le(M.one(), M.lead(p, speed, M.one())), p, speed, s, g, ok, le, n, f, c, {==})

def follow_at(+q: U32, +ahead: U32, +speed: U32, +s: Nat, +g: Nat, +ok: Tempo(speed, M.gap(), s, g), +n: Nat, +f: Nat,
  +le: Below(q, M.one()), +lo: Below(ahead, M.one()), +a: Le(Nat.add(n, g), Nat.add(val(ahead), f)), +c: Le(n, Nat.add(val(q), Nat.add(s, f)))) ->
    Le(n, Nat.add(val(M.follow(q, ahead, speed, M.one())), f)):
  follow_goes(q, ahead, speed, s, g, ok, n, f, le, lo, a,
    lin(Claim{V{0n}, Plus{Plus{V{1n}, V{2n}}, V{3n}}}, [Claim{V{0n}, Plus{V{1n}, Plus{V{2n}, V{3n}}}}], [n, val(q), s, f], (c, Unit{}), {==}))

def one_out(~E: Data, ~R: E -> +List<M.Item> -> M.Work -> Data, ~Stuck: E -> Data, o: Maybe<&2, M.Work>, +e: E, +t: Nat, +g: Nat, +f: Nat,
  +a: M.Item, +p: U32, +w: M.Work, +lie: Below(p, M.one()), +h: R(e, [a], w), +ho: Went(~E, ~R, ~Stuck, e, Nil{}, o)) ->
    Rolled(~E, ~R, ~Stuck, e, t, g, f, M.one.go(o, a, p, w)):
  match o:
    case Some{v}:
      ({==}, (Unit{}, (Unit{}, (ho, (True{}, Unit{})))))
    case None{}:
      ({==}, (lie, ({==}, (h, (False{}, ho)))))

def one_rule(~E: Data, ~R: E -> +List<M.Item> -> M.Work -> Data, ~Stuck: E -> Data, ~exit: E -> M.Exit,
  ~leave: @+e:E -> @+x:M.Item -> @+r:+List<M.Item> -> @+w:M.Work -> @+v:M.Work -> @+h:R(e, x <> r, w) -> @+o:{M.offer(exit(e), x, w) == Some{v} : Maybe<&2, M.Work>} -> R(e, r, v),
  ~refuse: @+e:E -> @+x:M.Item -> @+r:+List<M.Item> -> @+w:M.Work -> @+h:R(e, x <> r, w) -> @+o:{M.offer(exit(e), x, w) == None{} : Maybe<&2, M.Work>} -> Stuck(e),
  b: Bool, +e: E, +t: Nat, +g: Nat, +f: Nat, +a: M.Item, +p: U32, +w: M.Work, +lie: Below(p, M.one()), +h: R(e, [a], w),
  +c: Unless(b, Le(t, Nat.add(val(p), f)))) ->
    Rolled(~E, ~R, ~Stuck, e, t, g, f, M.one.go(M.exits(b, exit(e), a, w), a, p, w)):
  match b:
    case True{}:
      one_out(~E, ~R, ~Stuck, M.offer(exit(e), a, w), e, t, g, f, a, p, w, lie, h, went(~E, ~R, ~Stuck, M.offer(exit(e), a, w), e, Nil{}, v => o => leave(e, a, Nil{}, w, v, h, o), o => refuse(e, a, Nil{}, w, h, o)))
    case False{}:
      ({==}, (lie, ({==}, (h, (True{}, c)))))

def two_out(~E: Data, ~R: E -> +List<M.Item> -> M.Work -> Data, ~Stuck: E -> Data, ~exit: E -> M.Exit,
  ~leave: @+e:E -> @+x:M.Item -> @+r:+List<M.Item> -> @+w:M.Work -> @+v:M.Work -> @+h:R(e, x <> r, w) -> @+o:{M.offer(exit(e), x, w) == Some{v} : Maybe<&2, M.Work>} -> R(e, r, v),
  ~refuse: @+e:E -> @+x:M.Item -> @+r:+List<M.Item> -> @+w:M.Work -> @+h:R(e, x <> r, w) -> @+o:{M.offer(exit(e), x, w) == None{} : Maybe<&2, M.Work>} -> Stuck(e),
  o: Maybe<&2, M.Work>, +e: E, +t: Nat, +g: Nat, +f: Nat, +speed: U32, +s: Nat, +ok: Tempo(speed, M.gap(), s, g),
  +a: M.Item, +p: U32, +b: M.Item, +q: U32, +w: M.Work, +lie: Below(p, M.one()), +lq: Below(q, M.one()), +h: R(e, [a, b], w),
  +cq: Le(t, Nat.add(val(q), Nat.add(s, f))), +ho: Went(~E, ~R, ~Stuck, e, [b], o)) ->
    Rolled(~E, ~R, ~Stuck, e, t, g, f, M.two.go(o, a, p, b, q, speed, M.one(), exit(e), w)):
  match o:
    case Some{+v}:
      one_rule(~E, ~R, ~Stuck, ~exit, ~leave, ~refuse, U32.is_le(M.one(), M.lead(q, speed, M.one())), e, t, g, f, b, M.lead(q, speed, M.one()), v,
        lead_one(q, speed), ho, lead_at(q, speed, s, g, ok, lq, t, f, cq))
    case None{}:
      ({==}, ((lie, follow_one(q, p, speed)), ({==}, (h, (False{}, ho)))))

def two_rule(~E: Data, ~R: E -> +List<M.Item> -> M.Work -> Data, ~Stuck: E -> Data, ~exit: E -> M.Exit,
  ~leave: @+e:E -> @+x:M.Item -> @+r:+List<M.Item> -> @+w:M.Work -> @+v:M.Work -> @+h:R(e, x <> r, w) -> @+o:{M.offer(exit(e), x, w) == Some{v} : Maybe<&2, M.Work>} -> R(e, r, v),
  ~refuse: @+e:E -> @+x:M.Item -> @+r:+List<M.Item> -> @+w:M.Work -> @+h:R(e, x <> r, w) -> @+o:{M.offer(exit(e), x, w) == None{} : Maybe<&2, M.Work>} -> Stuck(e),
  end: Bool, +e: E, +t: Nat, +g: Nat, +f: Nat, +speed: U32, +s: Nat, +ok: Tempo(speed, M.gap(), s, g),
  +a: M.Item, +p: U32, +b: M.Item, +q: U32, +w: M.Work, +lie: Below(p, M.one()), +lq: Below(q, M.one()), +h: R(e, [a, b], w),
  +cp: Unless(end, Le(Nat.add(t, g), Nat.add(val(p), f))), +cq: Le(t, Nat.add(val(q), Nat.add(s, f)))) ->
    Rolled(~E, ~R, ~Stuck, e, t, g, f, M.two.go(M.exits(end, exit(e), a, w), a, p, b, q, speed, M.one(), exit(e), w)):
  match end:
    case True{}:
      two_out(~E, ~R, ~Stuck, ~exit, ~leave, ~refuse, M.offer(exit(e), a, w), e, t, g, f, speed, s, ok, a, p, b, q, w, lie, lq, h, cq, went(~E, ~R, ~Stuck, M.offer(exit(e), a, w), e, [b], v => o => leave(e, a, [b], w, v, h, o), o => refuse(e, a, [b], w, h, o)))
    case False{}:
      ({==}, ((lie, follow_one(q, p, speed)), ({==}, (h, (True{}, (cp, follow_at(q, p, speed, s, g, ok, t, f, lq, lie, cp, cq)))))))

def three_out(~E: Data, ~R: E -> +List<M.Item> -> M.Work -> Data, ~Stuck: E -> Data, ~exit: E -> M.Exit,
  ~leave: @+e:E -> @+x:M.Item -> @+r:+List<M.Item> -> @+w:M.Work -> @+v:M.Work -> @+h:R(e, x <> r, w) -> @+o:{M.offer(exit(e), x, w) == Some{v} : Maybe<&2, M.Work>} -> R(e, r, v),
  ~refuse: @+e:E -> @+x:M.Item -> @+r:+List<M.Item> -> @+w:M.Work -> @+h:R(e, x <> r, w) -> @+o:{M.offer(exit(e), x, w) == None{} : Maybe<&2, M.Work>} -> Stuck(e),
  o: Maybe<&2, M.Work>, +e: E, +t: Nat, +g: Nat, +f: Nat, +speed: U32, +s: Nat, +ok: Tempo(speed, M.gap(), s, g),
  +a: M.Item, +p: U32, +b: M.Item, +q: U32, +c: M.Item, +r: U32, +w: M.Work, +lie: Below(p, M.one()), +lq: Below(q, M.one()), +lr: Below(r, M.one()),
  +h: R(e, [a, b, c], w), +cq: Le(Nat.add(t, g), Nat.add(val(q), Nat.add(s, f))), +cr: Le(t, Nat.add(val(r), Nat.add(s, f))),
  +ho: Went(~E, ~R, ~Stuck, e, [b, c], o)) ->
    Rolled(~E, ~R, ~Stuck, e, t, g, f, M.three.go(o, a, p, b, q, c, r, speed, M.one(), exit(e), w)):
  match o:
    case Some{+v}:
      two_rule(~E, ~R, ~Stuck, ~exit, ~leave, ~refuse, U32.is_le(M.one(), M.lead(q, speed, M.one())), e, t, g, f, speed, s, ok, b, M.lead(q, speed, M.one()), c, r, v,
        lead_one(q, speed), lr, ho, lead_at(q, speed, s, g, ok, lq, Nat.add(t, g), f, cq), cr)
    case None{}:
      ({==}, ((lie, (follow_one(q, p, speed), follow_one(r, M.follow(q, p, speed, M.one()), speed))), ({==}, (h, (False{}, ho)))))

def three_rule(~E: Data, ~R: E -> +List<M.Item> -> M.Work -> Data, ~Stuck: E -> Data, ~exit: E -> M.Exit,
  ~leave: @+e:E -> @+x:M.Item -> @+r:+List<M.Item> -> @+w:M.Work -> @+v:M.Work -> @+h:R(e, x <> r, w) -> @+o:{M.offer(exit(e), x, w) == Some{v} : Maybe<&2, M.Work>} -> R(e, r, v),
  ~refuse: @+e:E -> @+x:M.Item -> @+r:+List<M.Item> -> @+w:M.Work -> @+h:R(e, x <> r, w) -> @+o:{M.offer(exit(e), x, w) == None{} : Maybe<&2, M.Work>} -> Stuck(e),
  end: Bool, +e: E, +t: Nat, +g: Nat, +f: Nat, +speed: U32, +s: Nat, +ok: Tempo(speed, M.gap(), s, g),
  +a: M.Item, +p: U32, +b: M.Item, +q: U32, +c: M.Item, +r: U32, +w: M.Work, +lie: Below(p, M.one()), +lq: Below(q, M.one()), +lr: Below(r, M.one()),
  +h: R(e, [a, b, c], w), +cp: Unless(end, Le(Nat.add(Nat.add(t, g), g), Nat.add(val(p), f))),
  +cq: Le(Nat.add(t, g), Nat.add(val(q), Nat.add(s, f))), +cr: Le(t, Nat.add(val(r), Nat.add(s, f)))) ->
    Rolled(~E, ~R, ~Stuck, e, t, g, f, M.three.go(M.exits(end, exit(e), a, w), a, p, b, q, c, r, speed, M.one(), exit(e), w)):
  match end:
    case True{}:
      three_out(~E, ~R, ~Stuck, ~exit, ~leave, ~refuse, M.offer(exit(e), a, w), e, t, g, f, speed, s, ok, a, p, b, q, c, r, w, lie, lq, lr, h, cq, cr,
        went(~E, ~R, ~Stuck, M.offer(exit(e), a, w), e, [b, c], v => o => leave(e, a, [b, c], w, v, h, o), o => refuse(e, a, [b, c], w, h, o)))
    case False{}:
      +q1 = {M.follow(q, p, speed, M.one()) : U32}
      +c1 = {follow_at(q, p, speed, s, g, ok, Nat.add(t, g), f, lq, lie, cp, cq) : Le(Nat.add(t, g), Nat.add(val(q1), f))}
      +l1 = {follow_one(q, p, speed) : Below(q1, M.one())}
      ({==}, ((lie, (l1, follow_one(r, q1, speed))), ({==}, (h, (True{}, (cp, (c1, follow_at(r, q1, speed, s, g, ok, t, f, lr, l1, c1, cr))))))))

# The rule for a whole belt whose exit is not lined up with another belt: with a
# credit of one full step more than f before, it has f after, or it is stuck.
def roll_rule(~E: Data, ~R: E -> +List<M.Item> -> M.Work -> Data, ~Stuck: E -> Data, ~exit: E -> M.Exit,
  ~leave: @+e:E -> @+x:M.Item -> @+r:+List<M.Item> -> @+w:M.Work -> @+v:M.Work -> @+h:R(e, x <> r, w) -> @+o:{M.offer(exit(e), x, w) == Some{v} : Maybe<&2, M.Work>} -> R(e, r, v),
  ~refuse: @+e:E -> @+x:M.Item -> @+r:+List<M.Item> -> @+w:M.Work -> @+h:R(e, x <> r, w) -> @+o:{M.offer(exit(e), x, w) == None{} : Maybe<&2, M.Work>} -> Stuck(e),
  l: M.Load, +nap: Nat, +e: E, +t: Nat, +g: Nat, +f: Nat, +speed: U32, +s: Nat, +ok: Tempo(speed, M.gap(), s, g), +w: M.Work,
  +lie: Lying(l), +h: R(e, items(l), w), +c: Clear(t, g, Nat.add(s, f), l)) ->
    Rolled(~E, ~R, ~Stuck, e, t, g, f, M.roll(l, nap, speed, exit(e), M.one(), w)):
  match l:
    case M.Empty{}:
      ({==}, (Unit{}, (Unit{}, (h, (True{}, Unit{})))))
    case M.One{+a, +p}:
      one_rule(~E, ~R, ~Stuck, ~exit, ~leave, ~refuse, U32.is_le(M.one(), M.lead(p, speed, M.one())), e, t, g, f, a, M.lead(p, speed, M.one()), w,
        lead_one(p, speed), h, lead_at(p, speed, s, g, ok, lie, t, f, c))
    case M.Two{+a, +p, +b, +q}:
      (+lp, +lq) = lie
      (+cp, +cq) = c
      two_rule(~E, ~R, ~Stuck, ~exit, ~leave, ~refuse, U32.is_le(M.one(), M.lead(p, speed, M.one())), e, t, g, f, speed, s, ok, a, M.lead(p, speed, M.one()), b, q, w,
        lead_one(p, speed), lq, h, lead_at(p, speed, s, g, ok, lp, Nat.add(t, g), f, cp), cq)
    case M.Three{+a, +p, +b, +q, +c0, +r}:
      (+lp, +l2) = lie
      (+lq, +lr) = l2
      (+cp, +c2) = c
      (+cq, +cr) = c2
      three_rule(~E, ~R, ~Stuck, ~exit, ~leave, ~refuse, U32.is_le(M.one(), M.lead(p, speed, M.one())), e, t, g, f, speed, s, ok, a, M.lead(p, speed, M.one()), b, q, c0, r, w,
        lead_one(p, speed), lq, lr, h, lead_at(p, speed, s, g, ok, lp, Nat.add(Nat.add(t, g), g), f, cp), cq, cr)

# ---- The update order and the cells ----

# How often i is listed.
def cnt(+i: Nat, xs: +List<Nat>) -> Nat:
  match xs:
    case Nil{}:
      0n
    case Con{x, r}:
      Nat.add(M.ones(Nat.is_eq(i, x)), cnt(i, r))

def cnt_snoc(+i: Nat, xs: +List<Nat>, +x: Nat) -> {cnt(i, List.append(&2, Nat, xs, [x])) == Nat.add(M.ones(Nat.is_eq(i, x)), cnt(i, xs)) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{+y, +r}:
      %Equal.sym(Nat, cnt(i, List.append(&2, Nat, r, [x])), Nat.add(M.ones(Nat.is_eq(i, x)), cnt(i, r)), cnt_snoc(i, r, x)) :
        {Nat.add(M.ones(Nat.is_eq(i, y)), _) == Nat.add(M.ones(Nat.is_eq(i, x)), Nat.add(M.ones(Nat.is_eq(i, y)), cnt(i, r))) : Nat}
      A.add_left_comm(M.ones(Nat.is_eq(i, y)), M.ones(Nat.is_eq(i, x)), cnt(i, r))

def cnt_rev(+i: Nat, xs: +List<Nat>, +acc: +List<Nat>) -> {cnt(i, List.reverse.go(&2, Nat, xs, acc)) == Nat.add(cnt(i, xs), cnt(i, acc)) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      Equal.trans(Nat, cnt(i, List.reverse.go(&2, Nat, r, x <> acc)), Nat.add(cnt(i, r), Nat.add(M.ones(Nat.is_eq(i, x)), cnt(i, acc))),
        Nat.add(Nat.add(M.ones(Nat.is_eq(i, x)), cnt(i, r)), cnt(i, acc)), cnt_rev(i, r, x <> acc),
        Equal.trans(Nat, Nat.add(cnt(i, r), Nat.add(M.ones(Nat.is_eq(i, x)), cnt(i, acc))), Nat.add(M.ones(Nat.is_eq(i, x)), Nat.add(cnt(i, r), cnt(i, acc))),
          Nat.add(Nat.add(M.ones(Nat.is_eq(i, x)), cnt(i, r)), cnt(i, acc)),
          A.add_left_comm(cnt(i, r), M.ones(Nat.is_eq(i, x)), cnt(i, acc)),
          Equal.sym(Nat, Nat.add(Nat.add(M.ones(Nat.is_eq(i, x)), cnt(i, r)), cnt(i, acc)), Nat.add(M.ones(Nat.is_eq(i, x)), Nat.add(cnt(i, r), cnt(i, acc))),
            A.add_assoc(M.ones(Nat.is_eq(i, x)), cnt(i, r), cnt(i, acc)))))

def cnt_swap.go(+i: Nat, t: +List<Nat>, +h: Nat, +acc: +List<Nat>) ->
    {cnt(i, M.swap.go(t, h, acc)) == Nat.add(M.ones(Nat.is_eq(i, h)), Nat.add(cnt(i, t), cnt(i, acc))) : Nat}:
  match t:
    case Nil{}:
      Equal.cong(Nat, Nat, x => Nat.add(M.ones(Nat.is_eq(i, h)), x), cnt(i, List.reverse(&2, Nat, acc)), cnt(i, acc),
        Equal.trans(Nat, cnt(i, List.reverse.go(&2, Nat, acc, Nil{})), Nat.add(cnt(i, acc), 0n), cnt(i, acc), cnt_rev(i, acc, Nil{}), A.add_zero(cnt(i, acc))))
    case Con{+x, +r}:
      +a = M.ones(Nat.is_eq(i, h))
      +b = M.ones(Nat.is_eq(i, x))
      Equal.trans(Nat, cnt(i, M.swap.go(r, x, h <> acc)), Nat.add(b, Nat.add(cnt(i, r), Nat.add(a, cnt(i, acc)))),
        Nat.add(a, Nat.add(Nat.add(b, cnt(i, r)), cnt(i, acc))), cnt_swap.go(i, r, x, h <> acc),
        Equal.trans(Nat, Nat.add(b, Nat.add(cnt(i, r), Nat.add(a, cnt(i, acc)))), Nat.add(b, Nat.add(a, Nat.add(cnt(i, r), cnt(i, acc)))),
          Nat.add(a, Nat.add(Nat.add(b, cnt(i, r)), cnt(i, acc))),
          Equal.cong(Nat, Nat, y => Nat.add(b, y), Nat.add(cnt(i, r), Nat.add(a, cnt(i, acc))), Nat.add(a, Nat.add(cnt(i, r), cnt(i, acc))),
            A.add_left_comm(cnt(i, r), a, cnt(i, acc))),
          Equal.trans(Nat, Nat.add(b, Nat.add(a, Nat.add(cnt(i, r), cnt(i, acc)))), Nat.add(a, Nat.add(b, Nat.add(cnt(i, r), cnt(i, acc)))),
            Nat.add(a, Nat.add(Nat.add(b, cnt(i, r)), cnt(i, acc))),
            A.add_left_comm(b, a, Nat.add(cnt(i, r), cnt(i, acc))),
            Equal.cong(Nat, Nat, y => Nat.add(a, y), Nat.add(b, Nat.add(cnt(i, r), cnt(i, acc))), Nat.add(Nat.add(b, cnt(i, r)), cnt(i, acc)),
              Equal.sym(Nat, Nat.add(Nat.add(b, cnt(i, r)), cnt(i, acc)), Nat.add(b, Nat.add(cnt(i, r), cnt(i, acc))), A.add_assoc(b, cnt(i, r), cnt(i, acc)))))))

def cnt_swap(+i: Nat, todo: +List<Nat>) -> {cnt(i, M.swap(todo)) == cnt(i, todo) : Nat}:
  match todo:
    case Nil{}:
      {==}
    case Con{+h, +t}:
      Equal.trans(Nat, cnt(i, M.swap.go(t, h, Nil{})), Nat.add(M.ones(Nat.is_eq(i, h)), Nat.add(cnt(i, t), 0n)), Nat.add(M.ones(Nat.is_eq(i, h)), cnt(i, t)),
        cnt_swap.go(i, t, h, Nil{}), Equal.cong(Nat, Nat, x => Nat.add(M.ones(Nat.is_eq(i, h)), x), Nat.add(cnt(i, t), 0n), cnt(i, t), A.add_zero(cnt(i, t))))

def Is(cells: +List<M.Cell>, i: Nat, c: M.Cell) -> Data:
  {M.look(cells, i) == Some{c} : Maybe<&2, M.Cell>}

def look_same(cells: +List<M.Cell>, i: Nat, -c: M.Cell, +d: M.Cell, e: Is(cells, i, c)) -> Is(M.put(cells, i, d), i, d):
  match cells i:
    case Nil{} i:
      Empty.absurd(Is(M.put(Nil{}, i, d), i, d), M.not_none(c, e))
    case Con{h, t} 0n:
      {==}
    case Con{h, t} 1n+p:
      look_same(t, p, c, d, e)

def look_other(cells: +List<M.Cell>, i: Nat, j: Nat, +d: M.Cell, ne: M.No(Nat.is_eq(j, i))) -> {M.look(M.put(cells, i, d), j) == M.look(cells, j) : Maybe<&2, M.Cell>}:
  match cells i j:
    case Nil{} i j:
      {==}
    case Con{h, t} 0n 0n:
      Empty.absurd({M.look(M.put(h <> t, 0n, d), 0n) == M.look(h <> t, 0n) : Maybe<&2, M.Cell>}, A.true_false(ne))
    case Con{h, t} 0n 1n+q:
      {==}
    case Con{h, t} 1n+p 0n:
      {==}
    case Con{h, t} 1n+p 1n+q:
      look_other(t, p, q, d, ne)

# Cell i holds c, and i is listed m times among those to come, n among the done.
def Slot(+i: Nat, c: M.Cell, m: Nat, n: Nat, w: M.Work) -> Data:
  match w:
    case M.Work{cells, done, todo, sold, wrong, lost}:
      M.Both(Is(cells, i, c), M.Both({cnt(i, todo) == m : Nat}, {cnt(i, done) == n : Nat}))

# ---- What an update can change ----
#
# A fact Q about the tick in progress that every single offer keeps (keep) is
# kept by a whole update. May says which offers the part can make at all.

def Then(~E: Data, ~Q: E -> M.Work -> Data, +e: E, o: Maybe<&2, M.Work>) -> Data:
  match o:
    case Some{v}:
      Q(e, v)
    case None{}:
      Unit

def then(~E: Data, ~Q: E -> M.Work -> Data, o: Maybe<&2, M.Work>, +e: E, f: @+v:M.Work -> @+q:{o == Some{v} : Maybe<&2, M.Work>} -> Q(e, v)) -> Then(~E, ~Q, e, o):
  match o:
    case Some{+v}:
      f(v, {==})
    case None{}:
      Unit{}

def and_then(~E: Data, ~Q: E -> M.Work -> Data, +e: E, +o: Maybe<&2, M.Work>, +v: M.Work, +q: {o == Some{v} : Maybe<&2, M.Work>}, +h: Then(~E, ~Q, e, o)) -> Q(e, v):
  (%q : Then(~E, ~Q, e, _)
   h)

def ThenSent(~E: Data, ~Q: E -> M.Work -> Data, +e: E, o: Maybe<&2, M.Sent>) -> Data:
  match o:
    case Some{M.Sent{t, v}}:
      Q(e, v)
    case None{}:
      Unit

def MayAll(~E: Data, ~May: E -> M.Exit -> M.Item -> Data, +e: E, +exit: M.Exit, xs: +List<M.Item>) -> Data:
  match xs:
    case Nil{}:
      Unit
    case Con{x, r}:
      M.Both(May(e, exit, x), MayAll(~E, ~May, e, exit, r))

def MayOuts(~E: Data, ~May: E -> M.Exit -> M.Item -> Data, +e: E, outs: +List<M.Exit>) -> Data:
  match outs:
    case Nil{}:
      Unit
    case Con{x, r}:
      M.Both(May(e, x, M.Silicon{}), MayOuts(~E, ~May, e, r))

# The cell is of its part's kind, and holds only what the part may offer.
def MayCell(~E: Data, ~May: E -> M.Exit -> M.Item -> Data, +e: E, part: Maybe<&2, M.Part>, c: M.Cell) -> Data:
  match part c:
    case Some{M.Track{speed, exit, aligned}} M.Belt{l, low, nap}:
      MayAll(~E, ~May, e, exit, items(l))
    case Some{M.Oven{on, gain, full, outs}} M.Smelt{a, b, m, p, t}:
      MayOuts(~E, ~May, e, outs)
    case Some{M.Fixed{}} M.Still{}:
      Unit
    case _ _:
      Empty

def Done(~E: Data, ~Q: E -> M.Work -> Data, ~May: E -> M.Exit -> M.Item -> Data, +e: E, part: Maybe<&2, M.Part>, r: M.Moved) -> Data:
  match r:
    case M.Moved{c, w}:
      M.Both(Q(e, w), MayCell(~E, ~May, e, part, c))

def BeltDone(~E: Data, ~Q: E -> M.Work -> Data, ~May: E -> M.Exit -> M.Item -> Data, +e: E, +exit: M.Exit, r: M.Moved) -> Data:
  Done(~E, ~Q, ~May, e, Some{M.Track{0, exit, False{}}}, r)

def carry1.out(~E: Data, ~Q: E -> M.Work -> Data, ~May: E -> M.Exit -> M.Item -> Data, o: Maybe<&2, M.Work>, +e: E, +exit: M.Exit,
  +a: M.Item, +p: U32, +w: M.Work, +th: Then(~E, ~Q, e, o), +h: Q(e, w), +m: May(e, exit, a)) -> BeltDone(~E, ~Q, ~May, e, exit, M.one.go(o, a, p, w)):
  match o:
    case Some{v}:
      (th, Unit{})
    case None{}:
      (h, (m, Unit{}))

def carry1(~E: Data, ~Q: E -> M.Work -> Data, ~May: E -> M.Exit -> M.Item -> Data,
  ~keep: @+e:E -> @+exit:M.Exit -> @+x:M.Item -> @+w:M.Work -> @+v:M.Work -> @+h:Q(e, w) -> @+m:May(e, exit, x) -> @+o:{M.offer(exit, x, w) == Some{v} : Maybe<&2, M.Work>} -> Q(e, v),
  b: Bool, +e: E, +exit: M.Exit, +a: M.Item, +p: U32, +w: M.Work, +h: Q(e, w), +m: May(e, exit, a)) ->
    BeltDone(~E, ~Q, ~May, e, exit, M.one.go(M.exits(b, exit, a, w), a, p, w)):
  match b:
    case True{}:
      carry1.out(~E, ~Q, ~May, M.offer(exit, a, w), e, exit, a, p, w, then(~E, ~Q, M.offer(exit, a, w), e, v => o => keep(e, exit, a, w, v, h, m, o)), h, m)
    case False{}:
      (h, (m, Unit{}))

def carry2.out(~E: Data, ~Q: E -> M.Work -> Data, ~May: E -> M.Exit -> M.Item -> Data,
  ~keep: @+e:E -> @+exit:M.Exit -> @+x:M.Item -> @+w:M.Work -> @+v:M.Work -> @+h:Q(e, w) -> @+m:May(e, exit, x) -> @+o:{M.offer(exit, x, w) == Some{v} : Maybe<&2, M.Work>} -> Q(e, v),
  o: Maybe<&2, M.Work>, +e: E, +exit: M.Exit, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +speed: U32, +limit: U32, +w: M.Work,
  +th: Then(~E, ~Q, e, o), +h: Q(e, w), +m: May(e, exit, a), +n: May(e, exit, b)) ->
    BeltDone(~E, ~Q, ~May, e, exit, M.two.go(o, a, p, b, q, speed, limit, exit, w)):
  match o:
    case Some{+v}:
      carry1(~E, ~Q, ~May, ~keep, U32.is_le(M.one(), M.lead(q, speed, limit)), e, exit, b, M.lead(q, speed, limit), v, th, n)
    case None{}:
      (h, (m, (n, Unit{})))

def carry2(~E: Data, ~Q: E -> M.Work -> Data, ~May: E -> M.Exit -> M.Item -> Data,
  ~keep: @+e:E -> @+exit:M.Exit -> @+x:M.Item -> @+w:M.Work -> @+v:M.Work -> @+h:Q(e, w) -> @+m:May(e, exit, x) -> @+o:{M.offer(exit, x, w) == Some{v} : Maybe<&2, M.Work>} -> Q(e, v),
  end: Bool, +e: E, +exit: M.Exit, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +speed: U32, +limit: U32, +w: M.Work,
  +h: Q(e, w), +m: May(e, exit, a), +n: May(e, exit, b)) ->
    BeltDone(~E, ~Q, ~May, e, exit, M.two.go(M.exits(end, exit, a, w), a, p, b, q, speed, limit, exit, w)):
  match end:
    case True{}:
      carry2.out(~E, ~Q, ~May, ~keep, M.offer(exit, a, w), e, exit, a, p, b, q, speed, limit, w, then(~E, ~Q, M.offer(exit, a, w), e, v => o => keep(e, exit, a, w, v, h, m, o)), h, m, n)
    case False{}:
      (h, (m, (n, Unit{})))

def carry3.out(~E: Data, ~Q: E -> M.Work -> Data, ~May: E -> M.Exit -> M.Item -> Data,
  ~keep: @+e:E -> @+exit:M.Exit -> @+x:M.Item -> @+w:M.Work -> @+v:M.Work -> @+h:Q(e, w) -> @+m:May(e, exit, x) -> @+o:{M.offer(exit, x, w) == Some{v} : Maybe<&2, M.Work>} -> Q(e, v),
  o: Maybe<&2, M.Work>, +e: E, +exit: M.Exit, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +c: M.Item, +r: U32, +speed: U32, +limit: U32, +w: M.Work,
  +th: Then(~E, ~Q, e, o), +h: Q(e, w), +m: May(e, exit, a), +n: May(e, exit, b), +k: May(e, exit, c)) ->
    BeltDone(~E, ~Q, ~May, e, exit, M.three.go(o, a, p, b, q, c, r, speed, limit, exit, w)):
  match o:
    case Some{+v}:
      carry2(~E, ~Q, ~May, ~keep, U32.is_le(M.one(), M.lead(q, speed, limit)), e, exit, b, M.lead(q, speed, limit), c, r, speed, limit, v, th, n, k)
    case None{}:
      (h, (m, (n, (k, Unit{}))))

def carry3(~E: Data, ~Q: E -> M.Work -> Data, ~May: E -> M.Exit -> M.Item -> Data,
  ~keep: @+e:E -> @+exit:M.Exit -> @+x:M.Item -> @+w:M.Work -> @+v:M.Work -> @+h:Q(e, w) -> @+m:May(e, exit, x) -> @+o:{M.offer(exit, x, w) == Some{v} : Maybe<&2, M.Work>} -> Q(e, v),
  end: Bool, +e: E, +exit: M.Exit, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +c: M.Item, +r: U32, +speed: U32, +limit: U32, +w: M.Work,
  +h: Q(e, w), +m: May(e, exit, a), +n: May(e, exit, b), +k: May(e, exit, c)) ->
    BeltDone(~E, ~Q, ~May, e, exit, M.three.go(M.exits(end, exit, a, w), a, p, b, q, c, r, speed, limit, exit, w)):
  match end:
    case True{}:
      carry3.out(~E, ~Q, ~May, ~keep, M.offer(exit, a, w), e, exit, a, p, b, q, c, r, speed, limit, w, then(~E, ~Q, M.offer(exit, a, w), e, v => o => keep(e, exit, a, w, v, h, m, o)), h, m, n, k)
    case False{}:
      (h, (m, (n, (k, Unit{}))))

def carry_roll(~E: Data, ~Q: E -> M.Work -> Data, ~May: E -> M.Exit -> M.Item -> Data,
  ~keep: @+e:E -> @+exit:M.Exit -> @+x:M.Item -> @+w:M.Work -> @+v:M.Work -> @+h:Q(e, w) -> @+m:May(e, exit, x) -> @+o:{M.offer(exit, x, w) == Some{v} : Maybe<&2, M.Work>} -> Q(e, v),
  l: M.Load, +nap: Nat, +e: E, +exit: M.Exit, +speed: U32, +limit: U32, +w: M.Work, +h: Q(e, w), +m: MayAll(~E, ~May, e, exit, items(l))) ->
    BeltDone(~E, ~Q, ~May, e, exit, M.roll(l, nap, speed, exit, limit, w)):
  match l:
    case M.Empty{}:
      (h, Unit{})
    case M.One{+a, +p}:
      (m1, u) = m
      carry1(~E, ~Q, ~May, ~keep, U32.is_le(M.one(), M.lead(p, speed, limit)), e, exit, a, M.lead(p, speed, limit), w, h, m1)
    case M.Two{+a, +p, +b, +q}:
      (m1, m2) = m
      (n1, u) = m2
      carry2(~E, ~Q, ~May, ~keep, U32.is_le(M.one(), M.lead(p, speed, limit)), e, exit, a, M.lead(p, speed, limit), b, q, speed, limit, w, h, m1, n1)
    case M.Three{+a, +p, +b, +q, +c, +r}:
      (m1, m2) = m
      (n1, m3) = m2
      (k1, u) = m3
      carry3(~E, ~Q, ~May, ~keep, U32.is_le(M.one(), M.lead(p, speed, limit)), e, exit, a, M.lead(p, speed, limit), b, q, c, r, speed, limit, w, h, m1, n1, k1)

# ---- Smelters ----

def carry_due(~E: Data, ~Q: E -> M.Work -> Data, ~May: E -> M.Exit -> M.Item -> Data,
  ~keep: @+e:E -> @+exit:M.Exit -> @+x:M.Item -> @+w:M.Work -> @+v:M.Work -> @+h:Q(e, w) -> @+m:May(e, exit, x) -> @+o:{M.offer(exit, x, w) == Some{v} : Maybe<&2, M.Work>} -> Q(e, v),
  now: Bool, +e: E, +exit: M.Exit, +w: M.Work, +h: Q(e, w), +m: May(e, exit, M.Silicon{})) -> Then(~E, ~Q, e, M.due(now, exit, w)):
  match now:
    case True{}:
      then(~E, ~Q, M.offer(exit, M.Silicon{}, w), e, v => o => keep(e, exit, M.Silicon{}, w, v, h, m, o))
    case False{}:
      Unit{}

def carry_try(~E: Data, ~Q: E -> M.Work -> Data, sent: Maybe<&2, M.Work>, +e: E, +k: Nat, rest: Unit -> Maybe<&2, M.Sent>,
  th: Then(~E, ~Q, e, sent), hr: ThenSent(~E, ~Q, e, rest(Unit{}))) -> ThenSent(~E, ~Q, e, M.try(sent, k, rest)):
  match sent:
    case Some{v}:
      th
    case None{}:
      hr

def carry_seek(~E: Data, ~Q: E -> M.Work -> Data, ~May: E -> M.Exit -> M.Item -> Data,
  ~keep: @+e:E -> @+exit:M.Exit -> @+x:M.Item -> @+w:M.Work -> @+v:M.Work -> @+h:Q(e, w) -> @+m:May(e, exit, x) -> @+o:{M.offer(exit, x, w) == Some{v} : Maybe<&2, M.Work>} -> Q(e, v),
  outs: +List<M.Exit>, +e: E, +k: Nat, +turn: Nat, +late: Bool, +w: M.Work, +h: Q(e, w), +m: MayOuts(~E, ~May, e, outs)) ->
    ThenSent(~E, ~Q, e, M.seek(outs, k, turn, late, w)):
  match outs:
    case Nil{}:
      Unit{}
    case Con{+x, +rest}:
      (+m1, +m2) = m
      carry_try(~E, ~Q, M.due(Bool.not(Bool.xor(Nat.is_le(turn, k), late)), x, w), e, k, u => M.seek(rest, 1n+k, turn, late, w),
        carry_due(~E, ~Q, ~May, ~keep, Bool.not(Bool.xor(Nat.is_le(turn, k), late)), e, x, w, h, m1),
        carry_seek(~E, ~Q, ~May, ~keep, rest, e, 1n+k, turn, late, w, h, m2))

def carry_early(~E: Data, ~Q: E -> M.Work -> Data, ~May: E -> M.Exit -> M.Item -> Data,
  ~keep: @+e:E -> @+exit:M.Exit -> @+x:M.Item -> @+w:M.Work -> @+v:M.Work -> @+h:Q(e, w) -> @+m:May(e, exit, x) -> @+o:{M.offer(exit, x, w) == Some{v} : Maybe<&2, M.Work>} -> Q(e, v),
  found: Maybe<&2, M.Sent>, +e: E, +outs: +List<M.Exit>, +turn: Nat, +w: M.Work, th: ThenSent(~E, ~Q, e, found), +h: Q(e, w), +m: MayOuts(~E, ~May, e, outs)) ->
    ThenSent(~E, ~Q, e, M.or_early(found, outs, turn, w)):
  match found:
    case Some{f}:
      th
    case None{}:
      carry_seek(~E, ~Q, ~May, ~keep, outs, e, 0n, turn, False{}, w, h, m)

def carry_unload(~E: Data, ~Q: E -> M.Work -> Data, ~May: E -> M.Exit -> M.Item -> Data,
  ~keep: @+e:E -> @+exit:M.Exit -> @+x:M.Item -> @+w:M.Work -> @+v:M.Work -> @+h:Q(e, w) -> @+m:May(e, exit, x) -> @+o:{M.offer(exit, x, w) == Some{v} : Maybe<&2, M.Work>} -> Q(e, v),
  +e: E, +outs: +List<M.Exit>, +turn: Nat, +w: M.Work, +h: Q(e, w), +m: MayOuts(~E, ~May, e, outs)) -> ThenSent(~E, ~Q, e, M.unload(outs, turn, w)):
  carry_early(~E, ~Q, ~May, ~keep, M.seek(outs, 0n, turn, True{}, w), e, outs, turn, w,
    carry_seek(~E, ~Q, ~May, ~keep, outs, e, 0n, turn, True{}, w, h, m), h, m)

def OvenDone(~E: Data, ~Q: E -> M.Work -> Data, +e: E, r: M.Moved) -> Data:
  match r:
    case M.Moved{M.Smelt{a, b, m, p, t}, w}:
      Q(e, w)
    case o:
      Empty

def carry_crafted(~E: Data, ~Q: E -> M.Work -> Data, out: Maybe<&2, M.Sent>, +e: E, +a: Nat, +b: Nat, +made: Nat, +p: U32, +turn: Nat, +w: M.Work,
  th: ThenSent(~E, ~Q, e, out), +h: Q(e, w)) -> OvenDone(~E, ~Q, e, M.crafted(out, a, b, made, p, turn, w)):
  match out:
    case Some{M.Sent{t, v}}:
      th
    case None{}:
      h

def carry_dumped(~E: Data, ~Q: E -> M.Work -> Data, out: Maybe<&2, M.Sent>, +e: E, +a: Nat, +b: Nat, +made: Nat, +p: U32, +turn: Nat, +w: M.Work,
  th: ThenSent(~E, ~Q, e, out), +h: Q(e, w)) -> OvenDone(~E, ~Q, e, M.dumped(out, a, b, made, p, turn, w)):
  match out:
    case Some{M.Sent{t, v}}:
      th
    case None{}:
      h

def carry_heat(~E: Data, ~Q: E -> M.Work -> Data, ~May: E -> M.Exit -> M.Item -> Data,
  ~keep: @+e:E -> @+exit:M.Exit -> @+x:M.Item -> @+w:M.Work -> @+v:M.Work -> @+h:Q(e, w) -> @+m:May(e, exit, x) -> @+o:{M.offer(exit, x, w) == Some{v} : Maybe<&2, M.Work>} -> Q(e, v),
  unfinished: Bool, +e: E, +a: Nat, +b: Nat, +made: Nat, +p: U32, +full: U32, +turn: Nat, +outs: +List<M.Exit>, +w: M.Work, +h: Q(e, w), +m: MayOuts(~E, ~May, e, outs)) ->
    OvenDone(~E, ~Q, e, M.heat(unfinished, a, b, made, p, full, turn, outs, w)):
  match unfinished:
    case True{}:
      h
    case False{}:
      carry_crafted(~E, ~Q, M.unload(outs, turn, w), e, a, b, made, M.within((p - full : U32)), turn, w,
        carry_unload(~E, ~Q, ~May, ~keep, e, outs, turn, w, h, m), h)

def carry_cook(~E: Data, ~Q: E -> M.Work -> Data, ~May: E -> M.Exit -> M.Item -> Data,
  ~keep: @+e:E -> @+exit:M.Exit -> @+x:M.Item -> @+w:M.Work -> @+v:M.Work -> @+h:Q(e, w) -> @+m:May(e, exit, x) -> @+o:{M.offer(exit, x, w) == Some{v} : Maybe<&2, M.Work>} -> Q(e, v),
  ready: Bool, a: Nat, b: Nat, +e: E, +made: Nat, +p: U32, +turn: Nat, +g: U32, +full: U32, +outs: +List<M.Exit>, +w: M.Work, +h: Q(e, w), +m: MayOuts(~E, ~May, e, outs)) ->
    OvenDone(~E, ~Q, e, M.cook(ready, a, b, made, p, turn, g, full, outs, w)):
  match ready a b:
    case True{} 1n++c 2n++s:
      carry_heat(~E, ~Q, ~May, ~keep, U32.is_lt(M.rounded((p + g : U32)), full), e, c, s, made, M.rounded((p + g : U32)), full, turn, outs, w, h, m)
    case True{} 0n b:
      h
    case True{} 1n+c 0n:
      h
    case True{} 1n+c 1n:
      h
    case False{} a b:
      h

def carry_dump(~E: Data, ~Q: E -> M.Work -> Data, ~May: E -> M.Exit -> M.Item -> Data,
  ~keep: @+e:E -> @+exit:M.Exit -> @+x:M.Item -> @+w:M.Work -> @+v:M.Work -> @+h:Q(e, w) -> @+m:May(e, exit, x) -> @+o:{M.offer(exit, x, w) == Some{v} : Maybe<&2, M.Work>} -> Q(e, v),
  fire: Bool, r: M.Moved, +e: E, +outs: +List<M.Exit>, +h: OvenDone(~E, ~Q, e, r), +m: MayOuts(~E, ~May, e, outs)) -> OvenDone(~E, ~Q, e, M.dump(fire, outs, r)):
  match fire:
    case False{}:
      h
    case True{}:
      match r:
        case M.Moved{M.Smelt{+a, +b, 1n++made, +p, +turn}, +w}:
          carry_dumped(~E, ~Q, M.unload(outs, turn, w), e, a, b, made, p, turn, w, carry_unload(~E, ~Q, ~May, ~keep, e, outs, turn, w, h, m), h)
        case M.Moved{M.Smelt{a, b, 0n, p, turn}, w}:
          h
        case M.Moved{M.Belt{l, low, nap}, w}:
          h
        case M.Moved{M.Still{}, w}:
          h

def oven_cell(~E: Data, ~Q: E -> M.Work -> Data, ~May: E -> M.Exit -> M.Item -> Data, r: M.Moved, +e: E, +on: Bool, +g: U32, +full: U32, +outs: +List<M.Exit>,
  h: OvenDone(~E, ~Q, e, r), m: MayOuts(~E, ~May, e, outs)) -> Done(~E, ~Q, ~May, e, Some{M.Oven{on, g, full, outs}}, r):
  match r:
    case M.Moved{M.Smelt{a, b, d, p, t}, w}:
      (h, m)
    case M.Moved{M.Belt{l, low, nap}, w}:
      Empty.absurd(Done(~E, ~Q, ~May, e, Some{M.Oven{on, g, full, outs}}, M.Moved{M.Belt{l, low, nap}, w}), h)
    case M.Moved{M.Still{}, w}:
      Empty.absurd(Done(~E, ~Q, ~May, e, Some{M.Oven{on, g, full, outs}}, M.Moved{M.Still{}, w}), h)

def track_cell(~E: Data, ~Q: E -> M.Work -> Data, ~May: E -> M.Exit -> M.Item -> Data, r: M.Moved, +e: E, +speed: U32, +exit: M.Exit, +al: Bool,
  h: BeltDone(~E, ~Q, ~May, e, exit, r)) -> Done(~E, ~Q, ~May, e, Some{M.Track{speed, exit, al}}, r):
  match r:
    case M.Moved{M.Smelt{a, b, d, p, t}, w}:
      h
    case M.Moved{M.Belt{l, low, nap}, w}:
      h
    case M.Moved{M.Still{}, w}:
      h

def update_rule(~E: Data, ~Q: E -> M.Work -> Data, ~May: E -> M.Exit -> M.Item -> Data,
  ~keep: @+e:E -> @+exit:M.Exit -> @+x:M.Item -> @+w:M.Work -> @+v:M.Work -> @+h:Q(e, w) -> @+m:May(e, exit, x) -> @+o:{M.offer(exit, x, w) == Some{v} : Maybe<&2, M.Work>} -> Q(e, v),
  +part: Maybe<&2, M.Part>, c: M.Cell, +fire: Bool, +e: E, w: M.Work, +h: Q(e, w), +m: MayCell(~E, ~May, e, part, c)) ->
    Done(~E, ~Q, ~May, e, part, M.update(part, c, fire, w)):
  match part c w:
    case None{} c w:
      Empty.absurd(Done(~E, ~Q, ~May, e, None{}, M.update(None{}, c, fire, w)), m)
    case Some{M.Track{+speed, +exit, +aligned}} M.Belt{+l, low, +nap} M.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      track_cell(~E, ~Q, ~May, M.roll(l, nap, speed, exit, M.limit(aligned, exit, cells), M.Work{cells, done, todo, sold, wrong, lost}), e, speed, exit, aligned,
        carry_roll(~E, ~Q, ~May, ~keep, l, nap, e, exit, speed, M.limit(aligned, exit, cells), M.Work{cells, done, todo, sold, wrong, lost}, h, m))
    case Some{M.Oven{+on, +g, +full, +outs}} M.Smelt{+a, +b, +made, +p, +t} +w:
      oven_cell(~E, ~Q, ~May, M.dump(fire, outs, M.cook(on && Nat.is_lt(made, 10n), a, b, made, p, t, g, full, outs, w)), e, on, g, full, outs,
        carry_dump(~E, ~Q, ~May, ~keep, fire, M.cook(on && Nat.is_lt(made, 10n), a, b, made, p, t, g, full, outs, w), e, outs,
          carry_cook(~E, ~Q, ~May, ~keep, on && Nat.is_lt(made, 10n), a, b, e, made, p, t, g, full, outs, w, h, m), m), m)
    case Some{M.Fixed{}} M.Still{} w:
      (h, Unit{})
    case Some{M.Track{speed, exit, aligned}} M.Smelt{a, b, d, p, t} w:
      Empty.absurd(Done(~E, ~Q, ~May, e, Some{M.Track{speed, exit, aligned}}, M.update(Some{M.Track{speed, exit, aligned}}, M.Smelt{a, b, d, p, t}, fire, w)), m)
    case Some{M.Track{speed, exit, aligned}} M.Still{} w:
      Empty.absurd(Done(~E, ~Q, ~May, e, Some{M.Track{speed, exit, aligned}}, M.update(Some{M.Track{speed, exit, aligned}}, M.Still{}, fire, w)), m)
    case Some{M.Oven{on, g, full, outs}} M.Belt{l, low, nap} w:
      Empty.absurd(Done(~E, ~Q, ~May, e, Some{M.Oven{on, g, full, outs}}, M.update(Some{M.Oven{on, g, full, outs}}, M.Belt{l, low, nap}, fire, w)), m)
    case Some{M.Oven{on, g, full, outs}} M.Still{} w:
      Empty.absurd(Done(~E, ~Q, ~May, e, Some{M.Oven{on, g, full, outs}}, M.update(Some{M.Oven{on, g, full, outs}}, M.Still{}, fire, w)), m)
    case Some{M.Fixed{}} M.Belt{l, low, nap} w:
      Empty.absurd(Done(~E, ~Q, ~May, e, Some{M.Fixed{}}, M.update(Some{M.Fixed{}}, M.Belt{l, low, nap}, fire, w)), m)
    case Some{M.Fixed{}} M.Smelt{a, b, d, p, t} w:
      Empty.absurd(Done(~E, ~Q, ~May, e, Some{M.Fixed{}}, M.update(Some{M.Fixed{}}, M.Smelt{a, b, d, p, t}, fire, w)), m)

# ---- One cell, while other parts are updated ----

type Place is Data:
  Place{i: Nat, c: M.Cell, m: Nat, n: Nat}

def At(p: Place, w: M.Work) -> Data:
  match p:
    case Place{+i, c, m, n}:
      Slot(i, c, m, n, w)

def hits(exit: M.Exit, i: Nat) -> Bool:
  match exit:
    case M.Into{k, side}:
      Nat.is_eq(i, k)
    case o:
      False{}

def index(p: Place) -> Nat:
  match p:
    case Place{i, c, m, n}:
      i

def Misses(p: Place, exit: M.Exit, x: M.Item) -> Data:
  M.No(hits(exit, index(p)))

def none_ones(b: Bool, e: M.No(b)) -> {M.ones(b) == 0n : Nat}:
  match b:
    case True{}:
      Empty.absurd({1n == 0n : Nat}, A.true_false(e))
    case False{}:
      {==}

def cnt_wake(woke: Bool, +i: Nat, +k: Nat, +todo: +List<Nat>, +ne: M.No(Nat.is_eq(i, k))) -> {cnt(i, M.wake(woke, k, todo)) == cnt(i, todo) : Nat}:
  match woke:
    case True{}:
      Equal.trans(Nat, cnt(i, List.append(&2, Nat, todo, [k])), Nat.add(M.ones(Nat.is_eq(i, k)), cnt(i, todo)), cnt(i, todo), cnt_snoc(i, todo, k),
        (%Equal.sym(Nat, M.ones(Nat.is_eq(i, k)), 0n, none_ones(Nat.is_eq(i, k), ne)) : {Nat.add(_, cnt(i, todo)) == cnt(i, todo) : Nat}
         {==}))
    case False{}:
      {==}

def stored_at(got: Maybe<&2, M.Cell>, woke: Bool, +k: Nat, +i: Nat, +c: M.Cell, +m: Nat, +n: Nat, w: M.Work,
  h: Slot(i, c, m, n, w), +ne: M.No(Nat.is_eq(i, k))) -> Then(~Place, ~At, Place{i, c, m, n}, M.stored(got, woke, k, w)):
  match got:
    case None{}:
      Unit{}
    case Some{+d}:
      match w:
        case M.Work{+cells, done, +todo, sold, wrong, lost}:
          (h1, h2) = h
          (h3, h4) = h2
          (Equal.trans(Maybe<&2, M.Cell>, M.look(M.put(cells, k, d), i), M.look(cells, i), Some{c}, look_other(cells, k, i, d, ne), h1),
            (Equal.trans(Nat, cnt(i, M.wake(woke, k, todo)), cnt(i, todo), m, cnt_wake(woke, i, k, todo, ne), h3), h4))

def hand_at(target: Maybe<&2, M.Cell>, +side: Bool, +x: M.Item, +k: Nat, +i: Nat, +c: M.Cell, +m: Nat, +n: Nat, +w: M.Work,
  h: Slot(i, c, m, n, w), +ne: M.No(Nat.is_eq(i, k))) -> Then(~Place, ~At, Place{i, c, m, n}, M.hand(target, k, side, x, w)):
  match target:
    case None{}:
      Unit{}
    case Some{+d}:
      stored_at(M.receive(d, side, x), M.asleep(d), k, i, c, m, n, w, h, ne)

def ship_at(x: M.Item, w: M.Work, +i: Nat, +c: M.Cell, +m: Nat, +n: Nat, h: Slot(i, c, m, n, w)) -> Slot(i, c, m, n, M.ship(x, w)):
  match x w:
    case M.Silicon{} M.Work{cells, done, todo, sold, wrong, lost}:
      h
    case M.Coal{} M.Work{cells, done, todo, sold, wrong, lost}:
      h
    case M.Sand{} M.Work{cells, done, todo, sold, wrong, lost}:
      h

def keep_at(p: Place, exit: M.Exit, +x: M.Item, w: M.Work, h: At(p, w), ne: Misses(p, exit, x)) -> Then(~Place, ~At, p, M.offer(exit, x, w)):
  match p:
    case Place{+i, +c, +m, +n}:
      match exit:
        case M.Wall{}:
          Unit{}
        case M.Sink{}:
          ship_at(x, w, i, c, m, n, h)
        case M.Into{+k, +side}:
          match w:
            case M.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
              hand_at(List.get(&2, M.Cell, cells, k), side, x, k, i, c, m, n, M.Work{cells, done, todo, sold, wrong, lost}, h, ne)

# ---- A smelter whose stock may change ----

# Same progress and buffer; the coal and sand it holds may differ.
def Loose(c: M.Cell, d: M.Cell) -> Data:
  match c d:
    case M.Smelt{a, b, m, p, t} M.Smelt{a2, b2, m2, p2, t2}:
      M.Both({m == m2 : Nat}, {p == p2 : U32})
    case M.Still{} M.Still{}:
      Unit
    case _ _:
      Empty

def LooseAt(p: Place, w: M.Work) -> Data:
  match p:
    case Place{+i, +c, +m, +n}:
      +Sigma<M.Cell, d => M.Both(Loose(c, d), Slot(i, d, m, n, w))>

def Any(p: Place, exit: M.Exit, x: M.Item) -> Data:
  Unit

# What a smelter or a dead cell makes of an offer keeps it Loose, and awake.
def LooseNew(c: M.Cell, o: Maybe<&2, M.Cell>) -> Data:
  match o:
    case None{}:
      Unit
    case Some{d}:
      Loose(c, d)

def coal_loose(room: Bool, -a0: Nat, -b0: Nat, -t0: Nat, +c: M.Cell, a: Nat, b: Nat, +m: Nat, +p: U32, t: Nat, +l: Loose(c, M.Smelt{a0, b0, m, p, t0})) ->
    LooseNew(c, M.add_coal(room, a, b, m, p, t)):
  match room:
    case True{}:
      match c:
        case M.Smelt{x, y, z, u, v}:
          l
        case M.Belt{x, y, z}:
          Empty.absurd(LooseNew(M.Belt{x, y, z}, M.add_coal(True{}, a, b, m, p, t)), l)
        case M.Still{}:
          Empty.absurd(LooseNew(M.Still{}, M.add_coal(True{}, a, b, m, p, t)), l)
    case False{}:
      Unit{}

def sand_loose(room: Bool, -a0: Nat, -b0: Nat, -t0: Nat, +c: M.Cell, a: Nat, b: Nat, +m: Nat, +p: U32, t: Nat, +l: Loose(c, M.Smelt{a0, b0, m, p, t0})) ->
    LooseNew(c, M.add_sand(room, a, b, m, p, t)):
  match room:
    case True{}:
      match c:
        case M.Smelt{x, y, z, u, v}:
          l
        case M.Belt{x, y, z}:
          Empty.absurd(LooseNew(M.Belt{x, y, z}, M.add_sand(True{}, a, b, m, p, t)), l)
        case M.Still{}:
          Empty.absurd(LooseNew(M.Still{}, M.add_sand(True{}, a, b, m, p, t)), l)
    case False{}:
      Unit{}

def no_belt(c: M.Cell, -l: M.Load, -y: U32, -z: Nat, h: Loose(c, M.Belt{l, y, z})) -> Empty:
  match c:
    case M.Smelt{a, b, m, p, t}:
      h
    case M.Belt{x, u, v}:
      h
    case M.Still{}:
      h

def receive_loose(d: M.Cell, +side: Bool, x: M.Item, +c: M.Cell, +l: Loose(c, d)) -> LooseNew(c, M.receive(d, side, x)):
  match d x:
    case M.Belt{y, z, u} x:
      Empty.absurd(LooseNew(c, M.receive(M.Belt{y, z, u}, side, x)), no_belt(c, y, z, u, l))
    case M.Smelt{+a, +b, +m, +p, +t} M.Coal{}:
      coal_loose(Nat.is_lt(a, 10n), a, b, t, c, a, b, m, p, t, l)
    case M.Smelt{+a, +b, +m, +p, +t} M.Sand{}:
      sand_loose(Nat.is_lt(b, 10n), a, b, t, c, a, b, m, p, t, l)
    case M.Smelt{a, b, m, p, t} M.Silicon{}:
      Unit{}
    case M.Still{} x:
      Unit{}

def awake_loose(d: M.Cell, +c: M.Cell, +l: Loose(c, d)) -> M.No(M.asleep(d)):
  match d:
    case M.Belt{y, z, u}:
      Empty.absurd(M.No(M.asleep(M.Belt{y, z, u})), no_belt(c, y, z, u, l))
    case M.Smelt{a, b, m, p, t}:
      {==}
    case M.Still{}:
      {==}

def stored_loose(got: Maybe<&2, M.Cell>, woke: Bool, +k: Nat, +c: M.Cell, +d: M.Cell, +m: Nat, +n: Nat, w: M.Work, +new: LooseNew(c, got),
  h: Slot(k, d, m, n, w), sl: M.No(woke)) -> Then(~Place, ~LooseAt, Place{k, c, m, n}, M.stored(got, woke, k, w)):
  match got woke w:
    case None{} woke w:
      Unit{}
    case Some{d2} True{} w:
      Empty.absurd(Then(~Place, ~LooseAt, Place{k, c, m, n}, M.stored(Some{d2}, True{}, k, w)), A.true_false(sl))
    case Some{+d2} False{} M.Work{+cells, done, +todo, sold, wrong, lost}:
      (h1, h2) = h
      (d2, (new, (look_same(cells, k, d, d2, h1), h2)))

def lift_loose(o: Maybe<&2, M.Work>, +i: Nat, +c: M.Cell, +d: M.Cell, +m: Nat, +n: Nat, +l: Loose(c, d), th: Then(~Place, ~At, Place{i, d, m, n}, o)) ->
    Then(~Place, ~LooseAt, Place{i, c, m, n}, o):
  match o:
    case None{}:
      Unit{}
    case Some{v}:
      (d, (l, th))

def into_loose(same: Bool, +i: Nat, +k: Nat, +e: {Nat.is_eq(i, k) == same : Bool}, +side: Bool, +x: M.Item, +c: M.Cell, +d: M.Cell, +m: Nat, +n: Nat,
  +cells: +List<M.Cell>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +l: Loose(c, d),
  +h: Slot(i, d, m, n, M.Work{cells, done, todo, sold, wrong, lost})) ->
    Then(~Place, ~LooseAt, Place{i, c, m, n}, M.hand(List.get(&2, M.Cell, cells, k), k, side, x, M.Work{cells, done, todo, sold, wrong, lost})):
  match same:
    case True{}:
      (+h1, +h2) = h
      +w = {M.Work{cells, done, todo, sold, wrong, lost} : M.Work}
      %A.eq_of_is_eq(i, k, e) : Then(~Place, ~LooseAt, Place{i, c, m, n}, M.hand(List.get(&2, M.Cell, cells, _), _, side, x, w))
      %Equal.sym(Maybe<&2, M.Cell>, M.look(cells, i), Some{d}, h1) : Then(~Place, ~LooseAt, Place{i, c, m, n}, M.hand(_, i, side, x, w))
      stored_loose(M.receive(d, side, x), M.asleep(d), i, c, d, m, n, w, receive_loose(d, side, x, c, l), (h1, h2), awake_loose(d, c, l))
    case False{}:
      lift_loose(M.hand(List.get(&2, M.Cell, cells, k), k, side, x, M.Work{cells, done, todo, sold, wrong, lost}), i, c, d, m, n, l,
        hand_at(List.get(&2, M.Cell, cells, k), side, x, k, i, d, m, n, M.Work{cells, done, todo, sold, wrong, lost}, h, e))

def keep_loose(p: Place, exit: M.Exit, +x: M.Item, w: M.Work, +h: LooseAt(p, w), ne: Unit) -> Then(~Place, ~LooseAt, p, M.offer(exit, x, w)):
  match p:
    case Place{+i, +c, +m, +n}:
      match exit:
        case M.Wall{}:
          Unit{}
        case M.Sink{}:
          (+d, h1) = h
          (+l, h2) = h1
          (d, (l, ship_at(x, w, i, d, m, n, h2)))
        case M.Into{+k, +side}:
          match w:
            case M.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
              (+d, h1) = h
              (+l, h2) = h1
              into_loose(Nat.is_eq(i, k), i, k, {==}, side, x, c, d, m, n, cells, done, todo, sold, wrong, lost, l, h2)

# ---- Storing the updated cell ----

def requeue_at(gone: Bool, +d: M.Cell, +j: Nat, w: M.Work, +i: Nat, +c: M.Cell, +m: Nat, +n: Nat, h: Slot(i, c, m, n, w), +ne: M.No(Nat.is_eq(i, j))) ->
    Slot(i, c, m, n, M.requeue(gone, d, j, w)):
  match gone w:
    case True{} M.Work{+cells, done, +todo, sold, wrong, lost}:
      (h1, h2) = h
      (h3, h4) = h2
      (Equal.trans(Maybe<&2, M.Cell>, M.look(M.put(cells, j, d), i), M.look(cells, i), Some{c}, look_other(cells, j, i, d, ne), h1),
        (Equal.trans(Nat, cnt(i, M.swap(todo)), cnt(i, todo), m, cnt_swap(i, todo), h3), h4))
    case False{} M.Work{+cells, +done, todo, sold, wrong, lost}:
      (h1, h2) = h
      (h3, h4) = h2
      (Equal.trans(Maybe<&2, M.Cell>, M.look(M.put(cells, j, d), i), M.look(cells, i), Some{c}, look_other(cells, j, i, d, ne), h1),
        (h3, (%Equal.sym(Nat, M.ones(Nat.is_eq(i, j)), 0n, none_ones(Nat.is_eq(i, j), ne)) : {Nat.add(_, cnt(i, done)) == n : Nat}
          h4)))

def moved_work(r: M.Moved) -> M.Work:
  match r:
    case M.Moved{c, w}:
      w

def moved_cell(r: M.Moved) -> M.Cell:
  match r:
    case M.Moved{c, w}:
      c

def settle_at(r: M.Moved, +j: Nat, p: Place, h: At(p, moved_work(r)), +ne: M.No(Nat.is_eq(index(p), j))) -> At(p, M.settle(j, r)):
  match r p:
    case M.Moved{+d, w} Place{+i, +c, +m, +n}:
      requeue_at(M.asleep(d), d, j, w, i, c, m, n, h, ne)

def settle_loose(r: M.Moved, +j: Nat, p: Place, h: LooseAt(p, moved_work(r)), +ne: M.No(Nat.is_eq(index(p), j))) -> LooseAt(p, M.settle(j, r)):
  match r p:
    case M.Moved{+d, w} Place{+i, +c, +m, +n}:
      (+e, h1) = h
      (l, h2) = h1
      (e, (l, requeue_at(M.asleep(d), d, j, w, i, e, m, n, h2, ne)))

# One more among the done, unless it fell asleep.
def up(c: M.Cell, n: Nat) -> Nat:
  Nat.add(M.ones(Bool.not(M.asleep(c))), n)

def requeue_own(gone: Bool, +d: M.Cell, +i: Nat, w: M.Work, -c: M.Cell, +m: Nat, +n: Nat, h: Slot(i, c, m, n, w)) ->
    Slot(i, d, m, Nat.add(M.ones(Bool.not(gone)), n), M.requeue(gone, d, i, w)):
  match gone w:
    case True{} M.Work{+cells, done, +todo, sold, wrong, lost}:
      (h1, h2) = h
      (h3, h4) = h2
      (look_same(cells, i, c, d, h1), (Equal.trans(Nat, cnt(i, M.swap(todo)), cnt(i, todo), m, cnt_swap(i, todo), h3), h4))
    case False{} M.Work{+cells, +done, todo, sold, wrong, lost}:
      (h1, h2) = h
      (h3, h4) = h2
      (look_same(cells, i, c, d, h1), (h3, (%Equal.sym(Bool, Nat.is_eq(i, i), True{}, A.is_eq_refl(i)) : {Nat.add(M.ones(_), cnt(i, done)) == 1n+n : Nat}
        Equal.cong(Nat, Nat, x => 1n+x, cnt(i, done), n, h4))))

def settle_own(r: M.Moved, +i: Nat, -c: M.Cell, +m: Nat, +n: Nat, h: Slot(i, c, m, n, moved_work(r))) ->
    Slot(i, moved_cell(r), m, up(moved_cell(r), n), M.settle(i, r)):
  match r:
    case M.Moved{+d, w}:
      requeue_own(M.asleep(d), d, i, w, c, m, n, h)

# ---- Colours: no wrong item anywhere ----

# What a cell may hold: one kind of item on a belt.
type Tint is Data:
  OfBelt{item: M.Item}
  OfOven{}
  OfStill{}

def all_of(xs: +List<M.Item>, +it: M.Item) -> Data:
  match xs:
    case Nil{}:
      Unit
    case Con{x, r}:
      M.Both({x == it : M.Item}, all_of(r, it))

def Suits(t: Tint, c: M.Cell) -> Data:
  match t c:
    case OfBelt{+it} M.Belt{l, low, nap}:
      all_of(items(l), it)
    case OfOven{} M.Smelt{a, b, m, p, u}:
      Unit
    case OfStill{} M.Still{}:
      Unit
    case _ _:
      Empty

def SuitAll(ts: +List<Tint>, cells: +List<M.Cell>) -> Data:
  match ts cells:
    case Nil{} Nil{}:
      Unit
    case Con{t, r} Con{c, s}:
      M.Both(Suits(t, c), SuitAll(r, s))
    case _ _:
      Empty

def tint_at(ts: +List<Tint>, i: Nat) -> Maybe<&2, Tint>:
  List.get(&2, Tint, ts, i)

# An item `it` may take this exit: silicon out of the print, or on to a belt of
# its own colour, or into a smelter.
def takes(t: Maybe<&2, Tint>, +it: M.Item) -> Bool:
  match t:
    case Some{OfBelt{x}}:
      M.same_item(it, x)
    case o:
      True{}

def welcome(+ts: +List<Tint>, exit: M.Exit, +it: M.Item) -> Bool:
  match exit:
    case M.Wall{}:
      True{}
    case M.Sink{}:
      M.same_item(it, M.Silicon{})
    case M.Into{k, side}:
      takes(tint_at(ts, k), it)

# The tints, and the colour of the part being updated.
type Hue is Data:
  Hue{tints: +List<Tint>, now: M.Item}

def Coloured(e: Hue, w: M.Work) -> Data:
  match e w:
    case Hue{ts, now} M.Work{cells, done, todo, sold, wrong, lost}:
      M.Both(SuitAll(ts, cells), {wrong == False{} : Bool})

def Fair(e: Hue, exit: M.Exit, x: M.Item) -> Data:
  match e:
    case Hue{+ts, +now}:
      M.Both({x == now : M.Item}, M.Yes(welcome(ts, exit, now)))

def tint_of(o: Maybe<&2, Tint>, +d: Tint) -> Tint:
  match o:
    case None{}:
      d
    case Some{t}:
      t

def some_tint(+x: Tint, -y: Tint, e: {Some{x} == Some{y} : Maybe<&2, Tint>}) -> {x == y : Tint}:
  Equal.cong(Maybe<&2, Tint>, Tint, o => tint_of(o, x), Some{x}, Some{y}, e)

def suit_put(ts: +List<Tint>, cells: +List<M.Cell>, k: Nat, +t: Tint, +d: M.Cell, h: SuitAll(ts, cells),
  a: {tint_at(ts, k) == Some{t} : Maybe<&2, Tint>}, new: Suits(t, d)) -> SuitAll(ts, M.put(cells, k, d)):
  match ts cells k:
    case Nil{} Nil{} k:
      h
    case Nil{} Con{c0, s} k:
      Empty.absurd(SuitAll(Nil{}, M.put(c0 <> s, k, d)), h)
    case Con{t0, r} Nil{} k:
      Empty.absurd(SuitAll(t0 <> r, M.put(Nil{}, k, d)), h)
    case Con{+t0, r} Con{c0, s} 0n:
      (h1, h2) = h
      (%Equal.sym(Tint, t0, t, some_tint(t0, t, a)) : Suits(_, d)
       new, h2)
    case Con{t0, r} Con{c0, s} 1n+p:
      (h1, h2) = h
      (h1, suit_put(r, s, p, t, d, h2, a, new))

# A cell of a coloured list has a tint that suits it.
def SuitAt(t: Maybe<&2, Tint>, c: Maybe<&2, M.Cell>) -> Data:
  match t c:
    case Some{t} Some{c}:
      Suits(t, c)
    case None{} None{}:
      Unit
    case _ _:
      Empty

def suit_get(ts: +List<Tint>, cells: +List<M.Cell>, k: Nat, h: SuitAll(ts, cells)) -> SuitAt(tint_at(ts, k), M.look(cells, k)):
  match ts cells k:
    case Nil{} Nil{} k:
      Unit{}
    case Nil{} Con{c0, s} k:
      Empty.absurd(SuitAt(None{}, M.look(c0 <> s, k)), h)
    case Con{t0, r} Nil{} k:
      Empty.absurd(SuitAt(tint_at(t0 <> r, k), None{}), h)
    case Con{t0, r} Con{c0, s} 0n:
      (h1, h2) = h
      h1
    case Con{t0, r} Con{c0, s} 1n+p:
      (h1, h2) = h
      suit_get(r, s, p, h2)

# ---- Offers keep the colours ----

def SuitNew(t: Maybe<&2, Tint>, o: Maybe<&2, M.Cell>) -> Data:
  match o:
    case None{}:
      Unit
    case Some{d}:
      SuitAt(t, Some{d})

def push_suits(l: M.Load, +x: M.Item, +y: U32, +low: U32, +it: M.Item, h: all_of(items(l), it), +e: {x == it : M.Item}) ->
    SuitNew(Some{OfBelt{it}}, M.woken(low, M.push(l, x, y))):
  match l:
    case M.Empty{}:
      (e, Unit{})
    case M.One{a, p}:
      (h1, u) = h
      (h1, (e, Unit{}))
    case M.Two{a, p, b, q}:
      (h1, h2) = h
      (h3, u) = h2
      (h1, (h3, (e, Unit{})))
    case M.Three{a, p, b, q, c, r}:
      Unit{}

def enter_suits(free: Bool, l: M.Load, +x: M.Item, +y: U32, +low: U32, +it: M.Item, h: all_of(items(l), it), +e: {x == it : M.Item}) ->
    SuitNew(Some{OfBelt{it}}, M.enter(free, l, x, y, low)):
  match free:
    case True{}:
      push_suits(l, x, y, low, it, h, e)
    case False{}:
      Unit{}

def coal_suits(room: Bool, a: Nat, b: Nat, m: Nat, p: U32, t: Nat) -> SuitNew(Some{OfOven{}}, M.add_coal(room, a, b, m, p, t)):
  match room:
    case True{}:
      Unit{}
    case False{}:
      Unit{}

def sand_suits(room: Bool, a: Nat, b: Nat, m: Nat, p: U32, t: Nat) -> SuitNew(Some{OfOven{}}, M.add_sand(room, a, b, m, p, t)):
  match room:
    case True{}:
      Unit{}
    case False{}:
      Unit{}

def receive_suits(t: Tint, c: M.Cell, +side: Bool, x: M.Item, h: Suits(t, c), +ok: M.Yes(takes(Some{t}, x))) -> SuitNew(Some{t}, M.receive(c, side, x)):
  match t c x:
    case OfBelt{+it} M.Belt{l, +low, nap} +x:
      enter_suits(M.open(low, side), l, x, M.entry(side), low, it, h, M.item_sound(x, it, ok))
    case OfBelt{it} M.Smelt{a, b, m, p, u} x:
      Empty.absurd(SuitNew(Some{OfBelt{it}}, M.receive(M.Smelt{a, b, m, p, u}, side, x)), h)
    case OfBelt{it} M.Still{} x:
      Unit{}
    case OfOven{} M.Smelt{+a, +b, m, p, u} M.Coal{}:
      coal_suits(Nat.is_lt(a, 10n), a, b, m, p, u)
    case OfOven{} M.Smelt{+a, +b, m, p, u} M.Sand{}:
      sand_suits(Nat.is_lt(b, 10n), a, b, m, p, u)
    case OfOven{} M.Smelt{a, b, m, p, u} M.Silicon{}:
      Unit{}
    case OfOven{} M.Belt{l, low, nap} x:
      Empty.absurd(SuitNew(Some{OfOven{}}, M.receive(M.Belt{l, low, nap}, side, x)), h)
    case OfOven{} M.Still{} x:
      Unit{}
    case OfStill{} M.Belt{l, low, nap} x:
      Empty.absurd(SuitNew(Some{OfStill{}}, M.receive(M.Belt{l, low, nap}, side, x)), h)
    case OfStill{} M.Smelt{a, b, m, p, u} x:
      Empty.absurd(SuitNew(Some{OfStill{}}, M.receive(M.Smelt{a, b, m, p, u}, side, x)), h)
    case OfStill{} M.Still{} x:
      Unit{}

def suit_store(+ts: +List<Tint>, +cells: +List<M.Cell>, +k: Nat, o: Maybe<&2, Tint>, e: {tint_at(ts, k) == o : Maybe<&2, Tint>}, +d: M.Cell,
  h: SuitAll(ts, cells), new: SuitAt(o, Some{d})) -> SuitAll(ts, M.put(cells, k, d)):
  match o:
    case Some{+t}:
      suit_put(ts, cells, k, t, d, h, e, new)
    case None{}:
      Empty.absurd(SuitAll(ts, M.put(cells, k, d)), new)

def stored_suits(got: Maybe<&2, M.Cell>, +woke: Bool, +ts: +List<Tint>, +now: M.Item, +k: Nat, +cells: +List<M.Cell>, +done: +List<Nat>, +todo: +List<Nat>,
  +sold: Nat, +wrong: Bool, +lost: Bool, h: SuitAll(ts, cells), +r: {wrong == False{} : Bool}, new: SuitNew(tint_at(ts, k), got)) ->
    Then(~Hue, ~Coloured, Hue{ts, now}, M.stored(got, woke, k, M.Work{cells, done, todo, sold, wrong, lost})):
  match got:
    case None{}:
      Unit{}
    case Some{+d}:
      (suit_store(ts, cells, k, tint_at(ts, k), {==}, d, h, new), r)

def hand_suits(target: Maybe<&2, M.Cell>, t: Maybe<&2, Tint>, +side: Bool, +x: M.Item, +ts: +List<Tint>, +k: Nat, e: {tint_at(ts, k) == t : Maybe<&2, Tint>},
  +cells: +List<M.Cell>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +h: SuitAll(ts, cells), +r: {wrong == False{} : Bool},
  +at: SuitAt(t, target), +ok: M.Yes(takes(t, x))) ->
    Then(~Hue, ~Coloured, Hue{ts, x}, M.hand(target, k, side, x, M.Work{cells, done, todo, sold, wrong, lost})):
  match target t:
    case None{} t:
      Unit{}
    case Some{c} None{}:
      Empty.absurd(Then(~Hue, ~Coloured, Hue{ts, x}, M.hand(Some{c}, k, side, x, M.Work{cells, done, todo, sold, wrong, lost})), at)
    case Some{+c} Some{+u}:
      stored_suits(M.receive(c, side, x), M.asleep(c), ts, x, k, cells, done, todo, sold, wrong, lost, h, r,
        (%Equal.sym(Maybe<&2, Tint>, tint_at(ts, k), Some{u}, e) : SuitNew(_, M.receive(c, side, x))
         receive_suits(u, c, side, x, at, ok)))

def ship_suits(x: M.Item, w: M.Work, +ts: +List<Tint>, +now: M.Item, h: Coloured(Hue{ts, now}, w), +ok: M.Yes(M.same_item(x, M.Silicon{}))) ->
    Coloured(Hue{ts, now}, M.ship(x, w)):
  match x w:
    case M.Silicon{} M.Work{cells, done, todo, sold, wrong, lost}:
      h
    case M.Coal{} w:
      Empty.absurd(Coloured(Hue{ts, now}, M.ship(M.Coal{}, w)), M.clash(ok))
    case M.Sand{} w:
      Empty.absurd(Coloured(Hue{ts, now}, M.ship(M.Sand{}, w)), M.clash(ok))

def keep_hue.at(exit: M.Exit, +ts: +List<Tint>, +x: M.Item, w: M.Work, +h: Coloured(Hue{ts, x}, w), +ok: M.Yes(welcome(ts, exit, x))) ->
    Then(~Hue, ~Coloured, Hue{ts, x}, M.offer(exit, x, w)):
  match exit w:
    case M.Wall{} w:
      Unit{}
    case M.Sink{} w:
      ship_suits(x, w, ts, x, h, ok)
    case M.Into{+k, +side} M.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      (+h1, +h2) = h
      hand_suits(List.get(&2, M.Cell, cells, k), tint_at(ts, k), side, x, ts, k, {==}, cells, done, todo, sold, wrong, lost, h1, h2,
        suit_get(ts, cells, k, h1), ok)

def keep_hue(e: Hue, +exit: M.Exit, +x: M.Item, +w: M.Work, +h: Coloured(e, w), m: Fair(e, exit, x)) -> Then(~Hue, ~Coloured, e, M.offer(exit, x, w)):
  match e:
    case Hue{+ts, +now}:
      (+same, +ok) = m
      +back = {Equal.sym(M.Item, x, now, same) : {now == x : M.Item}}
      %same : Then(~Hue, ~Coloured, Hue{ts, _}, M.offer(exit, x, w))
      keep_hue.at(exit, ts, x, w, (%back : Coloured(Hue{ts, _}, w); h), (%back : M.Yes(welcome(ts, exit, _)); ok))

# ---- One visit ----

def outs_fit(+ts: +List<Tint>, outs: +List<M.Exit>) -> Bool:
  match outs:
    case Nil{}:
      True{}
    case Con{x, r}:
      welcome(ts, x, M.Silicon{}) && outs_fit(ts, r)

# A part's kind and exits agree with its tint, whatever it holds.
def part_fits(+ts: +List<Tint>, part: M.Part, t: Tint) -> Bool:
  match part t:
    case M.Track{speed, exit, aligned} OfBelt{+it}:
      welcome(ts, exit, it)
    case M.Oven{on, g, full, outs} OfOven{}:
      outs_fit(ts, outs)
    case M.Fixed{} OfStill{}:
      True{}
    case _ _:
      False{}

def fit_all(+ts: +List<Tint>, parts: +List<M.Part>, us: +List<Tint>) -> Bool:
  match parts us:
    case Nil{} Nil{}:
      True{}
    case Con{p, r} Con{u, s}:
      part_fits(ts, p, u) && fit_all(ts, r, s)
    case _ _:
      False{}

# The part, the tint and the cell with one index.
def Trio(+ts: +List<Tint>, part: Maybe<&2, M.Part>, t: Maybe<&2, Tint>, c: Maybe<&2, M.Cell>) -> Data:
  match part t c:
    case Some{+part} Some{+t} Some{c}:
      M.Both(M.Yes(part_fits(ts, part, t)), Suits(t, c))
    case None{} None{} None{}:
      Unit
    case _ _ _:
      Empty

def trio(+ts: +List<Tint>, parts: +List<M.Part>, us: +List<Tint>, cells: +List<M.Cell>, i: Nat, +ok: M.Yes(fit_all(ts, parts, us)), h: SuitAll(us, cells)) ->
    Trio(ts, List.get(&2, M.Part, parts, i), tint_at(us, i), M.look(cells, i)):
  match parts us cells i:
    case Nil{} Nil{} Nil{} i:
      Unit{}
    case Nil{} Nil{} Con{c, s} i:
      Empty.absurd(Trio(ts, None{}, None{}, M.look(c <> s, i)), h)
    case Nil{} Con{u, r} cells i:
      Empty.absurd(Trio(ts, None{}, tint_at(u <> r, i), M.look(cells, i)), M.clash(ok))
    case Con{p, q} Nil{} cells i:
      Empty.absurd(Trio(ts, List.get(&2, M.Part, p <> q, i), None{}, M.look(cells, i)), M.clash(ok))
    case Con{p, q} Con{u, r} Nil{} i:
      Empty.absurd(Trio(ts, List.get(&2, M.Part, p <> q, i), tint_at(u <> r, i), None{}), h)
    case Con{+p, +q} Con{+u, +r} Con{c, s} 0n:
      (h1, h2) = h
      (M.left(part_fits(ts, p, u), fit_all(ts, q, r), ok), h1)
    case Con{+p, +q} Con{+u, +r} Con{c, s} 1n+j:
      (h1, h2) = h
      trio(ts, q, r, s, j, M.right(part_fits(ts, p, u), fit_all(ts, q, r), ok), h2)

def hue_items(+ts: +List<Tint>, +exit: M.Exit, xs: +List<M.Item>, +it: M.Item, h: all_of(xs, it), +ok: M.Yes(welcome(ts, exit, it))) ->
    MayAll(~Hue, ~Fair, Hue{ts, it}, exit, xs):
  match xs:
    case Nil{}:
      Unit{}
    case Con{x, r}:
      (h1, h2) = h
      ((h1, ok), hue_items(ts, exit, r, it, h2, ok))

def items_hue(+ts: +List<Tint>, +exit: M.Exit, xs: +List<M.Item>, +it: M.Item, h: MayAll(~Hue, ~Fair, Hue{ts, it}, exit, xs)) -> all_of(xs, it):
  match xs:
    case Nil{}:
      Unit{}
    case Con{x, r}:
      (h1, h2) = h
      (h3, h4) = h1
      (h3, items_hue(ts, exit, r, it, h2))

def hue_outs(+ts: +List<Tint>, outs: +List<M.Exit>, +ok: M.Yes(outs_fit(ts, outs))) -> MayOuts(~Hue, ~Fair, Hue{ts, M.Silicon{}}, outs):
  match outs:
    case Nil{}:
      Unit{}
    case Con{+x, +r}:
      (({==}, M.left(welcome(ts, x, M.Silicon{}), outs_fit(ts, r), ok)), hue_outs(ts, r, M.right(welcome(ts, x, M.Silicon{}), outs_fit(ts, r), ok)))

# What a part of this tint offers.
def ware(t: Tint) -> M.Item:
  match t:
    case OfBelt{it}:
      it
    case o:
      M.Silicon{}

def hue_cell(+ts: +List<Tint>, part: M.Part, t: Tint, c: M.Cell, +ok: M.Yes(part_fits(ts, part, t)), h: Suits(t, c)) ->
    MayCell(~Hue, ~Fair, Hue{ts, ware(t)}, Some{part}, c):
  match part t c:
    case M.Track{speed, +exit, aligned} OfBelt{+it} M.Belt{+l, low, nap}:
      hue_items(ts, exit, items(l), it, h, ok)
    case M.Track{speed, exit, aligned} OfBelt{it} M.Smelt{a, b, m, p, u}:
      Empty.absurd(MayCell(~Hue, ~Fair, Hue{ts, it}, Some{M.Track{speed, exit, aligned}}, M.Smelt{a, b, m, p, u}), h)
    case M.Track{speed, exit, aligned} OfBelt{it} M.Still{}:
      Empty.absurd(MayCell(~Hue, ~Fair, Hue{ts, it}, Some{M.Track{speed, exit, aligned}}, M.Still{}), h)
    case M.Track{speed, exit, aligned} OfOven{} c:
      Empty.absurd(MayCell(~Hue, ~Fair, Hue{ts, M.Silicon{}}, Some{M.Track{speed, exit, aligned}}, c), M.clash(ok))
    case M.Track{speed, exit, aligned} OfStill{} c:
      Empty.absurd(MayCell(~Hue, ~Fair, Hue{ts, M.Silicon{}}, Some{M.Track{speed, exit, aligned}}, c), M.clash(ok))
    case M.Oven{on, g, full, outs} OfBelt{it} c:
      Empty.absurd(MayCell(~Hue, ~Fair, Hue{ts, it}, Some{M.Oven{on, g, full, outs}}, c), M.clash(ok))
    case M.Oven{on, g, full, outs} OfOven{} M.Belt{l, low, nap}:
      Empty.absurd(MayCell(~Hue, ~Fair, Hue{ts, M.Silicon{}}, Some{M.Oven{on, g, full, outs}}, M.Belt{l, low, nap}), h)
    case M.Oven{on, g, full, +outs} OfOven{} M.Smelt{a, b, m, p, u}:
      hue_outs(ts, outs, ok)
    case M.Oven{on, g, full, outs} OfOven{} M.Still{}:
      Empty.absurd(MayCell(~Hue, ~Fair, Hue{ts, M.Silicon{}}, Some{M.Oven{on, g, full, outs}}, M.Still{}), h)
    case M.Oven{on, g, full, outs} OfStill{} c:
      Empty.absurd(MayCell(~Hue, ~Fair, Hue{ts, M.Silicon{}}, Some{M.Oven{on, g, full, outs}}, c), M.clash(ok))
    case M.Fixed{} OfBelt{it} c:
      Empty.absurd(MayCell(~Hue, ~Fair, Hue{ts, it}, Some{M.Fixed{}}, c), M.clash(ok))
    case M.Fixed{} OfOven{} c:
      Empty.absurd(MayCell(~Hue, ~Fair, Hue{ts, M.Silicon{}}, Some{M.Fixed{}}, c), M.clash(ok))
    case M.Fixed{} OfStill{} M.Belt{l, low, nap}:
      Empty.absurd(MayCell(~Hue, ~Fair, Hue{ts, M.Silicon{}}, Some{M.Fixed{}}, M.Belt{l, low, nap}), h)
    case M.Fixed{} OfStill{} M.Smelt{a, b, m, p, u}:
      Empty.absurd(MayCell(~Hue, ~Fair, Hue{ts, M.Silicon{}}, Some{M.Fixed{}}, M.Smelt{a, b, m, p, u}), h)
    case M.Fixed{} OfStill{} M.Still{}:
      Unit{}

def suit_done(+ts: +List<Tint>, part: M.Part, t: Tint, r: M.Moved, +ok: M.Yes(part_fits(ts, part, t)), h: MayCell(~Hue, ~Fair, Hue{ts, ware(t)}, Some{part}, moved_cell(r))) ->
    Suits(t, moved_cell(r)):
  match part t r:
    case M.Track{speed, +exit, aligned} OfBelt{+it} M.Moved{M.Belt{+l, low, nap}, w}:
      items_hue(ts, exit, items(l), it, h)
    case M.Track{speed, exit, aligned} OfBelt{it} M.Moved{M.Smelt{a, b, m, p, u}, w}:
      Empty.absurd(Suits(OfBelt{it}, M.Smelt{a, b, m, p, u}), h)
    case M.Track{speed, exit, aligned} OfBelt{it} M.Moved{M.Still{}, w}:
      Empty.absurd(Suits(OfBelt{it}, M.Still{}), h)
    case M.Track{speed, exit, aligned} OfOven{} r:
      Empty.absurd(Suits(OfOven{}, moved_cell(r)), M.clash(ok))
    case M.Track{speed, exit, aligned} OfStill{} r:
      Empty.absurd(Suits(OfStill{}, moved_cell(r)), M.clash(ok))
    case M.Oven{on, g, full, outs} OfBelt{it} r:
      Empty.absurd(Suits(OfBelt{it}, moved_cell(r)), M.clash(ok))
    case M.Oven{on, g, full, outs} OfOven{} M.Moved{M.Belt{l, low, nap}, w}:
      Empty.absurd(Suits(OfOven{}, M.Belt{l, low, nap}), h)
    case M.Oven{on, g, full, +outs} OfOven{} M.Moved{M.Smelt{a, b, m, p, u}, w}:
      Unit{}
    case M.Oven{on, g, full, outs} OfOven{} M.Moved{M.Still{}, w}:
      Empty.absurd(Suits(OfOven{}, M.Still{}), h)
    case M.Oven{on, g, full, outs} OfStill{} r:
      Empty.absurd(Suits(OfStill{}, moved_cell(r)), M.clash(ok))
    case M.Fixed{} OfBelt{it} r:
      Empty.absurd(Suits(OfBelt{it}, moved_cell(r)), M.clash(ok))
    case M.Fixed{} OfOven{} r:
      Empty.absurd(Suits(OfOven{}, moved_cell(r)), M.clash(ok))
    case M.Fixed{} OfStill{} M.Moved{M.Belt{l, low, nap}, w}:
      Empty.absurd(Suits(OfStill{}, M.Belt{l, low, nap}), h)
    case M.Fixed{} OfStill{} M.Moved{M.Smelt{a, b, m, p, u}, w}:
      Empty.absurd(Suits(OfStill{}, M.Smelt{a, b, m, p, u}), h)
    case M.Fixed{} OfStill{} M.Moved{M.Still{}, w}:
      Unit{}

def seat_hue(gone: Bool, +ts: +List<Tint>, +now: M.Item, +i: Nat, +t: Tint, +d: M.Cell, w: M.Work, h: Coloured(Hue{ts, now}, w), a: {tint_at(ts, i) == Some{t} : Maybe<&2, Tint>},
  new: Suits(t, d)) -> Coloured(Hue{ts, now}, M.requeue(gone, d, i, w)):
  match gone w:
    case True{} M.Work{+cells, done, todo, sold, wrong, lost}:
      (h1, h2) = h
      (suit_put(ts, cells, i, t, d, h1, a, new), h2)
    case False{} M.Work{+cells, done, todo, sold, wrong, lost}:
      (h1, h2) = h
      (suit_put(ts, cells, i, t, d, h1, a, new), h2)

def settle_hue(r: M.Moved, +ts: +List<Tint>, +now: M.Item, +i: Nat, +t: Tint, h: Coloured(Hue{ts, now}, moved_work(r)), a: {tint_at(ts, i) == Some{t} : Maybe<&2, Tint>},
  new: Suits(t, moved_cell(r))) -> Coloured(Hue{ts, now}, M.settle(i, r)):
  match r:
    case M.Moved{+d, w}:
      seat_hue(M.asleep(d), ts, now, i, t, d, w, h, a, new)


# ---- A visit to a part outside the view ----

def HeldAll(ps: +List<Place>, +w: M.Work) -> Data:
  match ps:
    case Nil{}:
      Unit
    case Con{p, r}:
      M.Both(At(p, w), HeldAll(r, w))

def MissAll(ps: +List<Place>, +exit: M.Exit) -> Data:
  match ps:
    case Nil{}:
      Unit
    case Con{p, r}:
      M.Both(M.No(hits(exit, index(p))), MissAll(r, exit))

def keep_held(ps: +List<Place>, +exit: M.Exit, +x: M.Item, +w: M.Work, +v: M.Work, h: HeldAll(ps, w), m: MissAll(ps, exit),
  +o: {M.offer(exit, x, w) == Some{v} : Maybe<&2, M.Work>}) -> HeldAll(ps, v):
  match ps:
    case Nil{}:
      Unit{}
    case Con{+p, +r}:
      (h1, h2) = h
      (m1, m2) = m
      (and_then(~Place, ~At, p, M.offer(exit, x, w), v, o, keep_at(p, exit, x, w, h1, m1)), keep_held(r, exit, x, w, v, h2, m2, o))

def SettleMiss(ps: +List<Place>, +j: Nat) -> Data:
  match ps:
    case Nil{}:
      Unit
    case Con{p, r}:
      M.Both(M.No(Nat.is_eq(index(p), j)), SettleMiss(r, j))

def settle_held(ps: +List<Place>, +r: M.Moved, +j: Nat, h: HeldAll(ps, moved_work(r)), m: SettleMiss(ps, j)) -> HeldAll(ps, M.settle(j, r)):
  match ps:
    case Nil{}:
      Unit{}
    case Con{+p, +q}:
      (h1, h2) = h
      (m1, m2) = m
      (settle_at(r, j, p, h1, m1), settle_held(q, r, j, h2, m2))

# Exact places, and one smelter whose stock may change.
type Frame is Data:
  Frame{hue: Hue, held: +List<Place>, soft: Place}

def InFrame(e: Frame, w: M.Work) -> Data:
  match e:
    case Frame{hue, held, soft}:
      +v = w
      M.Both(Coloured(hue, v), M.Both(HeldAll(held, v), LooseAt(soft, v)))

def MayFrame(e: Frame, exit: M.Exit, x: M.Item) -> Data:
  match e:
    case Frame{hue, held, soft}:
      +out = exit
      M.Both(Fair(hue, out, x), MissAll(held, out))

def keep_frame(+e: Frame, +exit: M.Exit, +x: M.Item, +w: M.Work, +v: M.Work, +h: InFrame(e, w), +m: MayFrame(e, exit, x),
  +o: {M.offer(exit, x, w) == Some{v} : Maybe<&2, M.Work>}) -> InFrame(e, v):
  match e:
    case Frame{+hue, +held, +soft}:
      +h2 = second(Coloured(hue, w), M.Both(HeldAll(held, w), LooseAt(soft, w)), h)
      (and_then(~Hue, ~Coloured, hue, M.offer(exit, x, w), v, o, keep_hue(hue, exit, x, w,
          first(Coloured(hue, w), M.Both(HeldAll(held, w), LooseAt(soft, w)), h), first(Fair(hue, exit, x), MissAll(held, exit), m))),
        (keep_held(held, exit, x, w, v, first(HeldAll(held, w), LooseAt(soft, w), h2), second(Fair(hue, exit, x), MissAll(held, exit), m), o),
          and_then(~Place, ~LooseAt, soft, M.offer(exit, x, w), v, o,
            keep_loose(soft, exit, x, w, second(HeldAll(held, w), LooseAt(soft, w), h2), Unit{}))))

# No exit of the part leads to a held place.
def exits_of(p: M.Part) -> +List<M.Exit>:
  match p:
    case M.Track{speed, exit, aligned}:
      [exit]
    case M.Oven{on, g, full, outs}:
      outs
    case M.Fixed{}:
      Nil{}

def misses(ps: +List<Place>, +exit: M.Exit) -> Bool:
  match ps:
    case Nil{}:
      True{}
    case Con{p, r}:
      Bool.not(hits(exit, index(p))) && misses(r, exit)

def miss_all(ps: +List<Place>, +exit: M.Exit, +ok: M.Yes(misses(ps, exit))) -> MissAll(ps, exit):
  match ps:
    case Nil{}:
      Unit{}
    case Con{+p, +r}:
      (not_no(hits(exit, index(p)), M.left(Bool.not(hits(exit, index(p))), misses(r, exit), ok)),
        miss_all(r, exit, M.right(Bool.not(hits(exit, index(p))), misses(r, exit), ok)))

def aside(+ps: +List<Place>, outs: +List<M.Exit>) -> Bool:
  match outs:
    case Nil{}:
      True{}
    case Con{x, r}:
      misses(ps, x) && aside(ps, r)

def frame_items(+hue: Hue, +ps: +List<Place>, +soft: Place, +exit: M.Exit, xs: +List<M.Item>, h: MayAll(~Hue, ~Fair, hue, exit, xs), +m: MissAll(ps, exit)) ->
    MayAll(~Frame, ~MayFrame, Frame{hue, ps, soft}, exit, xs):
  match xs:
    case Nil{}:
      Unit{}
    case Con{x, r}:
      (h1, h2) = h
      ((h1, m), frame_items(hue, ps, soft, exit, r, h2, m))

def frame_outs(+hue: Hue, +ps: +List<Place>, +soft: Place, outs: +List<M.Exit>, h: MayOuts(~Hue, ~Fair, hue, outs), +ok: M.Yes(aside(ps, outs))) ->
    MayOuts(~Frame, ~MayFrame, Frame{hue, ps, soft}, outs):
  match outs:
    case Nil{}:
      Unit{}
    case Con{+x, +r}:
      (h1, h2) = h
      ((h1, miss_all(ps, x, M.left(misses(ps, x), aside(ps, r), ok))), frame_outs(hue, ps, soft, r, h2, M.right(misses(ps, x), aside(ps, r), ok)))

def frame_cell(+hue: Hue, +ps: +List<Place>, +soft: Place, part: M.Part, c: M.Cell, h: MayCell(~Hue, ~Fair, hue, Some{part}, c), +ok: M.Yes(aside(ps, exits_of(part)))) ->
    MayCell(~Frame, ~MayFrame, Frame{hue, ps, soft}, Some{part}, c):
  match part c:
    case M.Track{speed, +exit, aligned} M.Belt{+l, low, nap}:
      frame_items(hue, ps, soft, exit, items(l), h, miss_all(ps, exit, M.left(misses(ps, exit), True{}, ok)))
    case M.Oven{on, g, full, +outs} M.Smelt{a, b, m, p, u}:
      frame_outs(hue, ps, soft, outs, h, ok)
    case M.Fixed{} M.Still{}:
      Unit{}
    case M.Track{speed, exit, aligned} M.Smelt{a, b, m, p, u}:
      Empty.absurd(MayCell(~Frame, ~MayFrame, Frame{hue, ps, soft}, Some{M.Track{speed, exit, aligned}}, M.Smelt{a, b, m, p, u}), h)
    case M.Track{speed, exit, aligned} M.Still{}:
      Empty.absurd(MayCell(~Frame, ~MayFrame, Frame{hue, ps, soft}, Some{M.Track{speed, exit, aligned}}, M.Still{}), h)
    case M.Oven{on, g, full, outs} M.Belt{l, low, nap}:
      Empty.absurd(MayCell(~Frame, ~MayFrame, Frame{hue, ps, soft}, Some{M.Oven{on, g, full, outs}}, M.Belt{l, low, nap}), h)
    case M.Oven{on, g, full, outs} M.Still{}:
      Empty.absurd(MayCell(~Frame, ~MayFrame, Frame{hue, ps, soft}, Some{M.Oven{on, g, full, outs}}, M.Still{}), h)
    case M.Fixed{} M.Belt{l, low, nap}:
      Empty.absurd(MayCell(~Frame, ~MayFrame, Frame{hue, ps, soft}, Some{M.Fixed{}}, M.Belt{l, low, nap}), h)
    case M.Fixed{} M.Smelt{a, b, m, p, u}:
      Empty.absurd(MayCell(~Frame, ~MayFrame, Frame{hue, ps, soft}, Some{M.Fixed{}}, M.Smelt{a, b, m, p, u}), h)

def hue_back(+hue: Hue, +ps: +List<Place>, +soft: Place, +exit: M.Exit, xs: +List<M.Item>, h: MayAll(~Frame, ~MayFrame, Frame{hue, ps, soft}, exit, xs)) ->
    MayAll(~Hue, ~Fair, hue, exit, xs):
  match xs:
    case Nil{}:
      Unit{}
    case Con{x, r}:
      (h1, h2) = h
      (h3, h4) = h1
      (h3, hue_back(hue, ps, soft, exit, r, h2))

def outs_back(+hue: Hue, +ps: +List<Place>, +soft: Place, outs: +List<M.Exit>, h: MayOuts(~Frame, ~MayFrame, Frame{hue, ps, soft}, outs)) ->
    MayOuts(~Hue, ~Fair, hue, outs):
  match outs:
    case Nil{}:
      Unit{}
    case Con{x, r}:
      (h1, h2) = h
      (h3, h4) = h1
      (h3, outs_back(hue, ps, soft, r, h2))

def cell_hue(+hue: Hue, +ps: +List<Place>, +soft: Place, part: M.Part, c: M.Cell, h: MayCell(~Frame, ~MayFrame, Frame{hue, ps, soft}, Some{part}, c)) ->
    MayCell(~Hue, ~Fair, hue, Some{part}, c):
  match part c:
    case M.Track{speed, +exit, aligned} M.Belt{+l, low, nap}:
      hue_back(hue, ps, soft, exit, items(l), h)
    case M.Oven{on, g, full, +outs} M.Smelt{a, b, m, p, u}:
      outs_back(hue, ps, soft, outs, h)
    case M.Fixed{} M.Still{}:
      Unit{}
    case M.Track{speed, exit, aligned} M.Smelt{a, b, m, p, u}:
      Empty.absurd(MayCell(~Hue, ~Fair, hue, Some{M.Track{speed, exit, aligned}}, M.Smelt{a, b, m, p, u}), h)
    case M.Track{speed, exit, aligned} M.Still{}:
      Empty.absurd(MayCell(~Hue, ~Fair, hue, Some{M.Track{speed, exit, aligned}}, M.Still{}), h)
    case M.Oven{on, g, full, outs} M.Belt{l, low, nap}:
      Empty.absurd(MayCell(~Hue, ~Fair, hue, Some{M.Oven{on, g, full, outs}}, M.Belt{l, low, nap}), h)
    case M.Oven{on, g, full, outs} M.Still{}:
      Empty.absurd(MayCell(~Hue, ~Fair, hue, Some{M.Oven{on, g, full, outs}}, M.Still{}), h)
    case M.Fixed{} M.Belt{l, low, nap}:
      Empty.absurd(MayCell(~Hue, ~Fair, hue, Some{M.Fixed{}}, M.Belt{l, low, nap}), h)
    case M.Fixed{} M.Smelt{a, b, m, p, u}:
      Empty.absurd(MayCell(~Hue, ~Fair, hue, Some{M.Fixed{}}, M.Smelt{a, b, m, p, u}), h)

def done_first(+e: Frame, +part: M.Part, r: M.Moved, h: Done(~Frame, ~InFrame, ~MayFrame, e, Some{part}, r)) -> InFrame(e, moved_work(r)):
  match r:
    case M.Moved{c, w}:
      (h1, h2) = h
      h1

def done_second(+e: Frame, +part: M.Part, r: M.Moved, h: Done(~Frame, ~InFrame, ~MayFrame, e, Some{part}, r)) -> MayCell(~Frame, ~MayFrame, e, Some{part}, moved_cell(r)):
  match r:
    case M.Moved{c, w}:
      (h1, h2) = h
      h2

# The colour being offered is no part of the colours.
def rename_hue(w: M.Work, +ts: +List<Tint>, -x: M.Item, +y: M.Item, h: Coloured(Hue{ts, x}, w)) -> Coloured(Hue{ts, y}, w):
  match w:
    case M.Work{cells, done, todo, sold, wrong, lost}:
      h

# The visit's popped work, colours and view, and what they become.
def pop_kept(+ts: +List<Tint>, +now: M.Item, +ps: +List<Place>, +soft: Place, +i: Nat, +part: M.Part, +t: Tint, +c: M.Cell, +fire: Bool, +w: M.Work,
  +fit: M.Yes(part_fits(ts, part, t)), +su: Suits(t, c), +at: {tint_at(ts, i) == Some{t} : Maybe<&2, Tint>},
  +h: Coloured(Hue{ts, ware(t)}, w), +hp: HeldAll(ps, w), +hs: LooseAt(soft, w),
  +ok: M.Yes(aside(ps, exits_of(part))), +ne: SettleMiss(ps, i), +ns: M.No(Nat.is_eq(index(soft), i))) ->
    M.Both(Coloured(Hue{ts, now}, M.settle(i, M.update(Some{part}, c, fire, w))),
      M.Both(HeldAll(ps, M.settle(i, M.update(Some{part}, c, fire, w))), LooseAt(soft, M.settle(i, M.update(Some{part}, c, fire, w))))):
  +hue = {Hue{ts, ware(t)} : Hue}
  +e = {Frame{hue, ps, soft} : Frame}
  +r = {M.update(Some{part}, c, fire, w) : M.Moved}
  +d = {update_rule(~Frame, ~InFrame, ~MayFrame, ~keep_frame, Some{part}, c, fire, e, w, (h, (hp, hs)),
      frame_cell(hue, ps, soft, part, c, hue_cell(ts, part, t, c, fit, su), ok)) : Done(~Frame, ~InFrame, ~MayFrame, e, Some{part}, r)}
  +k = {done_first(e, part, r, d) : InFrame(e, moved_work(r))}
  +k1 = {first(Coloured(hue, moved_work(r)), M.Both(HeldAll(ps, moved_work(r)), LooseAt(soft, moved_work(r))), k) : Coloured(hue, moved_work(r))}
  +k2 = {second(Coloured(hue, moved_work(r)), M.Both(HeldAll(ps, moved_work(r)), LooseAt(soft, moved_work(r))), k) : M.Both(HeldAll(ps, moved_work(r)), LooseAt(soft, moved_work(r)))}
  +new = {suit_done(ts, part, t, r, fit, cell_hue(hue, ps, soft, part, moved_cell(r), done_second(e, part, r, d))) : Suits(t, moved_cell(r))}
  (rename_hue(M.settle(i, r), ts, ware(t), now, settle_hue(r, ts, ware(t), i, t, k1, at, new)),
    (settle_held(ps, r, i, first(HeldAll(ps, moved_work(r)), LooseAt(soft, moved_work(r)), k2), ne),
      settle_loose(r, i, soft, second(HeldAll(ps, moved_work(r)), LooseAt(soft, moved_work(r)), k2), ns)))

# ---- The books of one inlet line ----
#
# A smelter, one belt that feeds it, and the inlet on that belt. need: items of
# this kind per craft; den and gain: the inlet's rate per tick as gain/den;
# level: the inlet's backlog in units of 1/den items. x is what has to be
# covered: 1 for each tick lost so far, and `need` for a tick to come. v is what
# covers it: 40 per item on the belt or in stock, and need for each tick the
# present craft still takes. The first line says the inlet kept its rate; the
# second that the line holds its items unless the belt's rear is still free for
# j ticks at most.
def Books(+need: Nat, +den: Nat, +level: Nat, +x: Nat, +v: Nat, +j: Nat) -> Data:
  M.Both(Le(Nat.mul(den, x), Nat.add(Nat.mul(40n, level), Nat.mul(den, v))),
    M.Both(Le(Nat.add(x, Nat.mul(need, j)), Nat.add(v, 160n)), Le(x, 440n)))

def books_a(+need: Nat, +den: Nat, +level: Nat, +x: Nat, +v: Nat, +j: Nat, +b: Books(need, den, level, x, v, j)) ->
    Le(Nat.mul(den, x), Nat.add(Nat.mul(40n, level), Nat.mul(den, v))):
  first(Le(Nat.mul(den, x), Nat.add(Nat.mul(40n, level), Nat.mul(den, v))),
    M.Both(Le(Nat.add(x, Nat.mul(need, j)), Nat.add(v, 160n)), Le(x, 440n)), b)

def books_b(+need: Nat, +den: Nat, +level: Nat, +x: Nat, +v: Nat, +j: Nat, +b: Books(need, den, level, x, v, j)) ->
    Le(Nat.add(x, Nat.mul(need, j)), Nat.add(v, 160n)):
  first(Le(Nat.add(x, Nat.mul(need, j)), Nat.add(v, 160n)), Le(x, 440n),
    second(Le(Nat.mul(den, x), Nat.add(Nat.mul(40n, level), Nat.mul(den, v))),
      M.Both(Le(Nat.add(x, Nat.mul(need, j)), Nat.add(v, 160n)), Le(x, 440n)), b))

def books_c(+need: Nat, +den: Nat, +level: Nat, +x: Nat, +v: Nat, +j: Nat, +b: Books(need, den, level, x, v, j)) -> Le(x, 440n):
  second(Le(Nat.add(x, Nat.mul(need, j)), Nat.add(v, 160n)), Le(x, 440n),
    second(Le(Nat.mul(den, x), Nat.add(Nat.mul(40n, level), Nat.mul(den, v))),
      M.Both(Le(Nat.add(x, Nat.mul(need, j)), Nat.add(v, 160n)), Le(x, 440n)), b))

# Scaled inequalities.
def scale2(+d: Nat, +a: Nat, +b: Nat, +c: Nat, +e: Nat, +h: Le(Nat.add(a, b), Nat.add(c, e))) ->
    Le(Nat.add(Nat.mul(d, a), Nat.mul(d, b)), Nat.add(Nat.mul(d, c), Nat.mul(d, e))):
  %A.mul_add(d, a, b) : Le(_, Nat.add(Nat.mul(d, c), Nat.mul(d, e)))
  %A.mul_add(d, c, e) : Le(Nat.mul(d, Nat.add(a, b)), _)
  A.mul_le_mul_l(d, Nat.add(a, b), Nat.add(c, e), h)

# x may fall and v change, if x falls by at least as much as v.
def books_move(+need: Nat, +den: Nat, +level: Nat, +x: Nat, +v: Nat, +j: Nat, +y: Nat, +w: Nat, +b: Books(need, den, level, x, v, j),
  +h: Le(Nat.add(y, v), Nat.add(x, w)), +c: Le(y, 440n)) -> Books(need, den, level, y, w, j):
  (lin(Claim{V{0n}, Plus{V{4n}, V{1n}}}, [Claim{Plus{V{0n}, V{2n}}, Plus{V{3n}, V{1n}}}, Claim{V{3n}, Plus{V{4n}, V{2n}}}],
      [Nat.mul(den, y), Nat.mul(den, w), Nat.mul(den, v), Nat.mul(den, x), Nat.mul(40n, level)],
      (scale2(den, y, v, x, w, h), (books_a(need, den, level, x, v, j, b), Unit{})), {==}),
    (lin(Claim{Plus{V{0n}, V{1n}}, Plus{V{2n}, K{160n}}}, [Claim{Plus{V{0n}, V{3n}}, Plus{V{4n}, V{2n}}}, Claim{Plus{V{4n}, V{1n}}, Plus{V{3n}, K{160n}}}],
      [y, Nat.mul(need, j), w, v, x], (h, (books_b(need, den, level, x, v, j, b), Unit{})), {==}), c))

def times_add(+n: Nat, +k: Nat, +j: Nat, +top: Nat, +h: Le(Nat.mul(n, k), top)) -> Le(Nat.mul(n, Nat.add(k, j)), Nat.add(top, Nat.mul(n, j))):
  %Equal.sym(Nat, Nat.mul(n, Nat.add(k, j)), Nat.add(Nat.mul(n, k), Nat.mul(n, j)), A.mul_add(n, k, j)) : Le(_, Nat.add(top, Nat.mul(n, j)))
  A.add_le_add_r(Nat.mul(n, k), top, Nat.mul(n, j), h)

def upto2(+n: Nat, +k: Nat, +le: Le(n, 2n)) -> Le(Nat.mul(n, k), Nat.mul(2n, k)):
  A.mul_le_mul_r(n, 2n, k, le)

# A full line: 11 items or more. The belt may then stay shut for long.
def books_full(+need: Nat, +den: Nat, +level: Nat, +x: Nat, +v: Nat, +j: Nat, +b: Books(need, den, level, x, v, j), +two: Le(need, 2n),
  +full: Le(440n, v)) -> Books(need, den, level, x, v, 44n):
  (books_a(need, den, level, x, v, j, b),
    (lin(Claim{Plus{V{0n}, V{1n}}, Plus{V{2n}, K{160n}}}, [Claim{V{0n}, K{440n}}, Claim{V{1n}, K{88n}}, Claim{K{440n}, V{2n}}],
      [x, Nat.mul(need, 44n), v], (books_c(need, den, level, x, v, j, b), (upto2(need, 44n, two), (full, Unit{}))), {==}),
      books_c(need, den, level, x, v, j, b)))

# An item enters: the backlog falls by one item.
def books_push(+need: Nat, +den: Nat, +less: Nat, +x: Nat, +v: Nat, +j: Nat, +i: Nat, +b: Books(need, den, Nat.add(den, less), x, v, j), +two: Le(need, 2n),
  +le: Le(i, Nat.add(12n, j))) -> Books(need, den, less, x, Nat.add(40n, v), i):
  +a = {books_a(need, den, Nat.add(den, less), x, v, j, b) : Le(Nat.mul(den, x), Nat.add(Nat.mul(40n, Nat.add(den, less)), Nat.mul(den, v)))}
  ((%Equal.sym(Nat, Nat.mul(den, Nat.add(40n, v)), Nat.add(Nat.mul(den, 40n), Nat.mul(den, v)), A.mul_add(den, 40n, v)) :
      Le(Nat.mul(den, x), Nat.add(Nat.mul(40n, less), _))
    %Equal.sym(Nat, Nat.mul(den, 40n), Nat.mul(40n, den), A.mul_comm(den, 40n)) :
      Le(Nat.mul(den, x), Nat.add(Nat.mul(40n, less), Nat.add(_, Nat.mul(den, v))))
    lin(Claim{V{0n}, Plus{Times{40n, V{1n}}, Plus{Times{40n, V{2n}}, V{3n}}}}, [Claim{V{0n}, Plus{Times{40n, Plus{V{2n}, V{1n}}}, V{3n}}}],
      [Nat.mul(den, x), less, den, Nat.mul(den, v)], (a, Unit{}), {==})),
    (lin(Claim{Plus{V{0n}, V{1n}}, Plus{Plus{K{40n}, V{2n}}, K{160n}}},
      [Claim{V{1n}, V{3n}}, Claim{V{3n}, Plus{K{24n}, V{4n}}}, Claim{Plus{V{0n}, V{4n}}, Plus{V{2n}, K{160n}}}],
      [x, Nat.mul(need, i), v, Nat.mul(need, Nat.add(12n, j)), Nat.mul(need, j)],
      (A.mul_le_mul_l(need, i, Nat.add(12n, j), le), (times_add(need, 12n, j, 24n, upto2(need, 12n, two)),
        (books_b(need, den, Nat.add(den, less), x, v, j, b), Unit{}))), {==}),
      books_c(need, den, Nat.add(den, less), x, v, j, b)))

# Before a tick, with nothing entered yet. Y is the coming tick's bill.
def Bill(+need: Nat, +den: Nat, +level: Nat, +x: Nat, +v: Nat, +j: Nat) -> Data:
  M.Both(Le(Nat.mul(den, x), Nat.add(Nat.mul(40n, level), Nat.mul(den, v))),
    M.Both(Le(Nat.add(x, Nat.mul(need, j)), Nat.add(need, Nat.add(v, 160n))), Le(x, 440n)))

def bill_a(+need: Nat, +den: Nat, +level: Nat, +x: Nat, +v: Nat, +j: Nat, +b: Bill(need, den, level, x, v, j)) ->
    Le(Nat.mul(den, x), Nat.add(Nat.mul(40n, level), Nat.mul(den, v))):
  first(Le(Nat.mul(den, x), Nat.add(Nat.mul(40n, level), Nat.mul(den, v))),
    M.Both(Le(Nat.add(x, Nat.mul(need, j)), Nat.add(need, Nat.add(v, 160n))), Le(x, 440n)), b)

def bill_b(+need: Nat, +den: Nat, +level: Nat, +x: Nat, +v: Nat, +j: Nat, +b: Bill(need, den, level, x, v, j)) ->
    Le(Nat.add(x, Nat.mul(need, j)), Nat.add(need, Nat.add(v, 160n))):
  first(Le(Nat.add(x, Nat.mul(need, j)), Nat.add(need, Nat.add(v, 160n))), Le(x, 440n),
    second(Le(Nat.mul(den, x), Nat.add(Nat.mul(40n, level), Nat.mul(den, v))),
      M.Both(Le(Nat.add(x, Nat.mul(need, j)), Nat.add(need, Nat.add(v, 160n))), Le(x, 440n)), b))

def bill_c(+need: Nat, +den: Nat, +level: Nat, +x: Nat, +v: Nat, +j: Nat, +b: Bill(need, den, level, x, v, j)) -> Le(x, 440n):
  second(Le(Nat.add(x, Nat.mul(need, j)), Nat.add(need, Nat.add(v, 160n))), Le(x, 440n),
    second(Le(Nat.mul(den, x), Nat.add(Nat.mul(40n, level), Nat.mul(den, v))),
      M.Both(Le(Nat.add(x, Nat.mul(need, j)), Nat.add(need, Nat.add(v, 160n))), Le(x, 440n)), b))

# The backlog grows by a tick's supply, and the coming tick is billed.
def bill_start(+need: Nat, +den: Nat, +gain: Nat, +level: Nat, +x: Nat, +v: Nat, +j: Nat, +b: Books(need, den, level, x, v, j), +two: Le(need, 2n),
  +rate: Le(Nat.mul(den, need), Nat.mul(40n, gain)), +low: Le(x, 438n)) -> Bill(need, den, Nat.add(gain, level), Nat.add(need, x), v, j):
  ((%Equal.sym(Nat, Nat.mul(den, Nat.add(need, x)), Nat.add(Nat.mul(den, need), Nat.mul(den, x)), A.mul_add(den, need, x)) :
      Le(_, Nat.add(Nat.mul(40n, Nat.add(gain, level)), Nat.mul(den, v)))
    lin(Claim{Plus{V{0n}, V{1n}}, Plus{Times{40n, Plus{V{2n}, V{3n}}}, V{4n}}},
      [Claim{V{0n}, Times{40n, V{2n}}}, Claim{V{1n}, Plus{Times{40n, V{3n}}, V{4n}}}],
      [Nat.mul(den, need), Nat.mul(den, x), gain, level, Nat.mul(den, v)], (rate, (books_a(need, den, level, x, v, j, b), Unit{})), {==})),
    (lin(Claim{Plus{Plus{V{0n}, V{1n}}, V{2n}}, Plus{V{0n}, Plus{V{3n}, K{160n}}}}, [Claim{Plus{V{1n}, V{2n}}, Plus{V{3n}, K{160n}}}],
      [need, x, Nat.mul(need, j), v], (books_b(need, den, level, x, v, j, b), Unit{}), {==}),
      lin(Claim{Plus{V{0n}, V{1n}}, K{440n}}, [Claim{V{0n}, K{2n}}, Claim{V{1n}, K{438n}}], [need, x], (two, (low, Unit{})), {==})))

# An item enters at once: one of the j ticks is already part of the bill.
def bill_push(+need: Nat, +den: Nat, +less: Nat, +x: Nat, +v: Nat, +j: Nat, +b: Bill(need, den, Nat.add(den, less), x, v, j), +two: Le(need, 2n)) ->
    Books(need, den, less, x, Nat.add(40n, v), Nat.add(11n, j)):
  +a = {bill_a(need, den, Nat.add(den, less), x, v, j, b) : Le(Nat.mul(den, x), Nat.add(Nat.mul(40n, Nat.add(den, less)), Nat.mul(den, v)))}
  ((%Equal.sym(Nat, Nat.mul(den, Nat.add(40n, v)), Nat.add(Nat.mul(den, 40n), Nat.mul(den, v)), A.mul_add(den, 40n, v)) :
      Le(Nat.mul(den, x), Nat.add(Nat.mul(40n, less), _))
    %Equal.sym(Nat, Nat.mul(den, 40n), Nat.mul(40n, den), A.mul_comm(den, 40n)) :
      Le(Nat.mul(den, x), Nat.add(Nat.mul(40n, less), Nat.add(_, Nat.mul(den, v))))
    lin(Claim{V{0n}, Plus{Times{40n, V{1n}}, Plus{Times{40n, V{2n}}, V{3n}}}}, [Claim{V{0n}, Plus{Times{40n, Plus{V{2n}, V{1n}}}, V{3n}}}],
      [Nat.mul(den, x), less, den, Nat.mul(den, v)], (a, Unit{}), {==})),
    (lin(Claim{Plus{V{0n}, V{1n}}, Plus{Plus{K{40n}, V{2n}}, K{160n}}},
      [Claim{V{1n}, Plus{K{22n}, V{4n}}}, Claim{Plus{V{0n}, V{4n}}, Plus{V{3n}, Plus{V{2n}, K{160n}}}}, Claim{V{3n}, K{2n}}],
      [x, Nat.mul(need, Nat.add(11n, j)), v, need, Nat.mul(need, j)],
      (times_add(need, 11n, j, 22n, upto2(need, 11n, two)), (bill_b(need, den, Nat.add(den, less), x, v, j, b), (two, Unit{}))), {==}),
      bill_c(need, den, Nat.add(den, less), x, v, j, b)))

# Nothing enters though a tick of credit is left.
def bill_wait(+need: Nat, +den: Nat, +level: Nat, +x: Nat, +v: Nat, +i: Nat, +b: Bill(need, den, level, x, v, 1n+i)) -> Books(need, den, level, x, v, i):
  +b1 = {bill_b(need, den, level, x, v, 1n+i, b) : Le(Nat.add(x, Nat.mul(need, 1n+i)), Nat.add(need, Nat.add(v, 160n)))}
  (bill_a(need, den, level, x, v, 1n+i, b),
    (lin(Claim{Plus{V{0n}, V{1n}}, Plus{V{2n}, K{160n}}}, [Claim{Plus{V{0n}, Plus{V{3n}, V{1n}}}, Plus{V{3n}, Plus{V{2n}, K{160n}}}}],
      [x, Nat.mul(need, i), v, need],
      ((%A.mul_succ(need, i) : Le(Nat.add(x, _), Nat.add(need, Nat.add(v, 160n)))
        b1), Unit{}), {==}),
      bill_c(need, den, level, x, v, 1n+i, b)))

def lt_next(a: Nat, b: Nat, e: {Nat.is_lt(a, b) == True{} : Bool}) -> Le(1n+a, b):
  match a b:
    case 0n 0n:
      Empty.absurd(Le(1n, 0n), M.clash(e))
    case 0n 1n+q:
      A.zero_le(q)
    case 1n+p 0n:
      Empty.absurd(Le(2n+p, 0n), M.clash(e))
    case 1n+p 1n+q:
      lt_next(p, q, e)

# den x < den (40 + v) gives x <= v + 39.
def descale(+d: Nat, +x: Nat, +y: Nat, +e: Le(1n+Nat.mul(1n+d, x), Nat.mul(1n+d, y)), b: Bool, +q: {Nat.is_le(1n+x, y) == b : Bool}) -> Le(1n+x, y):
  match b:
    case True{}:
      q
    case False{}:
      +le = {lt_next(y, 1n+x, A.lt_of_le_false(1n+x, y, q)) : Le(y, x)}
      Empty.absurd(Le(1n+x, y), apart(Nat.mul(1n+d, y), Nat.mul(1n+d, x), e, A.mul_le_mul_l(1n+d, y, x, le)))

def dry_sum(+a: Nat, +l: Nat, +d: Nat, +v: Nat, +h: Le(a, Nat.add(Nat.mul(40n, l), v)), +dry: Le(1n+l, d)) -> Le(1n+a, Nat.add(Nat.mul(40n, d), v)):
  +m = {A.mul_le_mul_l(40n, 1n+l, d, dry) : Le(Nat.mul(40n, 1n+l), Nat.mul(40n, d))}
  lin(Claim{Plus{K{1n}, V{0n}}, Plus{Times{40n, V{2n}}, V{3n}}}, [Claim{V{0n}, Plus{Times{40n, V{1n}}, V{3n}}}, Claim{Times{40n, Plus{K{1n}, V{1n}}}, Times{40n, V{2n}}}],
    [a, l, d, v], (h, (m, Unit{})), {==})

# Nothing enters because less than one item waits: the line holds enough.
def bill_dry(+need: Nat, +d: Nat, +level: Nat, +x: Nat, +v: Nat, +j: Nat, +b: Bill(need, 1n+d, level, x, v, j), +two: Le(need, 2n),
  +dry: Le(1n+level, 1n+d)) -> Books(need, 1n+d, level, x, v, 44n):
  +a = {bill_a(need, 1n+d, level, x, v, j, b) : Le(Nat.mul(1n+d, x), Nat.add(Nat.mul(40n, level), Nat.mul(1n+d, v)))}
  +c = {descale(d, x, Nat.add(40n, v), (%Equal.sym(Nat, Nat.mul(1n+d, Nat.add(40n, v)), Nat.add(Nat.mul(1n+d, 40n), Nat.mul(1n+d, v)), A.mul_add(1n+d, 40n, v)) :
        Le(1n+Nat.mul(1n+d, x), _)
      %Equal.sym(Nat, Nat.mul(1n+d, 40n), Nat.mul(40n, 1n+d), A.mul_comm(1n+d, 40n)) :
        Le(1n+Nat.mul(1n+d, x), Nat.add(_, Nat.mul(1n+d, v)))
      dry_sum(Nat.mul(1n+d, x), level, 1n+d, Nat.mul(1n+d, v), a, dry)), Nat.is_le(1n+x, Nat.add(40n, v)), {==}) : Le(1n+x, Nat.add(40n, v))}
  (a, (lin(Claim{Plus{V{0n}, V{1n}}, Plus{V{2n}, K{160n}}}, [Claim{Plus{K{1n}, V{0n}}, Plus{K{40n}, V{2n}}}, Claim{V{1n}, K{88n}}],
      [x, Nat.mul(need, 44n), v], (c, (upto2(need, 44n, two), Unit{})), {==}), bill_c(need, 1n+d, level, x, v, j, b)))

# At most five items wait.
def books_cap(+need: Nat, +den: Nat, +level: Nat, +x: Nat, +v: Nat, +j: Nat, +b: Books(need, den, level, x, v, j)) -> Books(need, den, Nat.mul(5n, den), x, v, j):
  +c = {lin(Claim{V{0n}, Plus{K{200n}, V{2n}}}, [Claim{Plus{V{0n}, V{1n}}, Plus{V{2n}, K{160n}}}], [x, Nat.mul(need, j), v],
      (books_b(need, den, level, x, v, j, b), Unit{}), {==}) : Le(x, Nat.add(200n, v))}
  +e = {A.mul_le_mul_l(den, x, Nat.add(200n, v), c) : Le(Nat.mul(den, x), Nat.mul(den, Nat.add(200n, v)))}
  (lin(Claim{V{0n}, Plus{Times{40n, Times{5n, V{1n}}}, V{2n}}}, [Claim{V{0n}, Plus{Times{200n, V{1n}}, V{2n}}}],
      [Nat.mul(den, x), den, Nat.mul(den, v)],
      ((%A.mul_comm(den, 200n) : Le(Nat.mul(den, x), Nat.add(_, Nat.mul(den, v)))
        %A.mul_add(den, 200n, v) : Le(Nat.mul(den, x), _)
        e), Unit{}), {==}),
    (books_b(need, den, level, x, v, j, b), books_c(need, den, level, x, v, j, b)))

# ---- The entrance of a belt ----

# The entrance opens once the rearmost item is at q (from the side: past q).
def gate_at(side: Bool) -> U32:
  match side:
    case True{}:
      M.side_gap()
    case False{}:
      M.gap()

def Gate(side: Bool, +q: U32, +t: Nat) -> Data:
  match side:
    case True{}:
      Le(1n+val(q), t)
    case False{}:
      Le(val(q), t)

# How a belt's speed, spacing and entrance fit: 12 ticks clear the entrance for
# one more item, 44 do whatever lies on the belt, and three items shut it.
type Beat is Data:
  Beat{side: Bool, q: U32, t: Nat, g: Nat, s: Nat}

def Rhythm(b: Beat) -> Data:
  match b:
    case Beat{+side, +q, +t, +g, +s}:
      M.Both(Le(g, Nat.mul(12n, s)), M.Both(Le(t, Nat.add(val(M.entry(side)), Nat.mul(12n, s))),
        M.Both(Le(Nat.add(Nat.add(t, g), g), Nat.mul(44n, s)), M.Both(Le(1n+val(M.one()), Nat.add(Nat.add(t, g), g)),
          M.Both(Le(t, val(rear(M.Empty{}))), M.Both({q == gate_at(side) : U32}, Gate(side, q, t)))))))

def Free(b: Beat, +u: Nat, l: M.Load) -> Data:
  match b:
    case Beat{side, q, t, g, s}:
      Clear(t, g, Nat.mul(u, s), l)

def len(l: M.Load) -> Nat:
  match l:
    case M.Empty{}:
      0n
    case M.One{a, p}:
      1n
    case M.Two{a, p, b, q}:
      2n
    case M.Three{a, p, b, q, c, r}:
      3n

def raise(+a: Nat, +p: Nat, +f: Nat, +h: Nat, +c: Le(a, Nat.add(p, f)), +le: Le(f, h)) -> Le(a, Nat.add(p, h)):
  A.le_trans(a, Nat.add(p, f), Nat.add(p, h), c, A.add_le_add_l(p, f, h, le))

def clear_more(l: M.Load, +t: Nat, +g: Nat, +f: Nat, +h: Nat, +le: Le(f, h), c: Clear(t, g, f, l)) -> Clear(t, g, h, l):
  match l:
    case M.Empty{}:
      Unit{}
    case M.One{a, +p}:
      raise(t, val(p), f, h, c, le)
    case M.Two{a, +p, b, +q}:
      (c1, c2) = c
      (raise(Nat.add(t, g), val(p), f, h, c1, le), raise(t, val(q), f, h, c2, le))
    case M.Three{a, +p, b, +q, d, +r}:
      (c1, c2) = c
      (c3, c4) = c2
      (raise(Nat.add(Nat.add(t, g), g), val(p), f, h, c1, le), (raise(Nat.add(t, g), val(q), f, h, c3, le), raise(t, val(r), f, h, c4, le)))

# Any load is clear after 44 ticks.
def far(+a: Nat, +t: Nat, +g: Nat, +p: Nat, +f: Nat, +h: Le(Nat.add(Nat.add(t, g), g), f), +le: Le(a, Nat.add(Nat.add(t, g), g))) -> Le(a, Nat.add(p, f)):
  lin(Claim{V{0n}, Plus{V{1n}, V{2n}}}, [Claim{V{0n}, V{3n}}, Claim{V{3n}, V{2n}}], [a, p, f, Nat.add(Nat.add(t, g), g)], (le, (h, Unit{})), {==})

def clear_far.at(l: M.Load, +t: Nat, +g: Nat, +f: Nat, +h: Le(Nat.add(Nat.add(t, g), g), f), +a: Le(t, Nat.add(Nat.add(t, g), g)),
  +b: Le(Nat.add(t, g), Nat.add(Nat.add(t, g), g))) -> Clear(t, g, f, l):
  match l:
    case M.Empty{}:
      Unit{}
    case M.One{x, +p}:
      far(t, t, g, val(p), f, h, a)
    case M.Two{x, +p, y, +q}:
      (far(Nat.add(t, g), t, g, val(p), f, h, b), far(t, t, g, val(q), f, h, a))
    case M.Three{x, +p, y, +q, z, +r}:
      (far(Nat.add(Nat.add(t, g), g), t, g, val(p), f, h, A.le_refl(Nat.add(Nat.add(t, g), g))),
        (far(Nat.add(t, g), t, g, val(q), f, h, b), far(t, t, g, val(r), f, h, a)))

def clear_far(l: M.Load, +t: Nat, +g: Nat, +f: Nat, +h: Le(Nat.add(Nat.add(t, g), g), f)) -> Clear(t, g, f, l):
  +a = {lin(Claim{V{0n}, Plus{Plus{V{0n}, V{1n}}, V{1n}}}, [], [t, g], Unit{}, {==}) : Le(t, Nat.add(Nat.add(t, g), g))}
  +b = {lin(Claim{Plus{V{0n}, V{1n}}, Plus{Plus{V{0n}, V{1n}}, V{1n}}}, [], [t, g], Unit{}, {==}) : Le(Nat.add(t, g), Nat.add(Nat.add(t, g), g))}
  clear_far.at(l, t, g, f, h, a, b)

# One more item at y, 12 steps later.
def later_by(+a: Nat, +g: Nat, +p: Nat, +f: Nat, +w: Nat, +c: Le(a, Nat.add(p, f)), +le: Le(g, w)) -> Le(Nat.add(a, g), Nat.add(p, Nat.add(w, f))):
  lin(Claim{Plus{V{0n}, V{1n}}, Plus{V{2n}, Plus{V{4n}, V{3n}}}}, [Claim{V{0n}, Plus{V{2n}, V{3n}}}, Claim{V{1n}, V{4n}}], [a, g, p, f, w], (c, (le, Unit{})), {==})

def fresh_at(+t: Nat, +y: Nat, +f: Nat, +w: Nat, +h: Le(t, Nat.add(y, w))) -> Le(t, Nat.add(y, Nat.add(w, f))):
  lin(Claim{V{0n}, Plus{V{1n}, Plus{V{3n}, V{2n}}}}, [Claim{V{0n}, Plus{V{1n}, V{3n}}}], [t, y, f, w], (h, Unit{}), {==})

# A belt after an offer: refused, or one more item with 12 steps more credit.
def Entered(+t: Nat, +g: Nat, +f: Nat, +n: Nat, +low0: U32, o: Maybe<&2, M.Cell>) -> Data:
  match o:
    case None{}:
      Unit
    case Some{M.Belt{+l, low, nap}}:
      M.Both({nap == 0n : Nat}, M.Both({low == low0 : U32}, M.Both(Lying(l), M.Both({len(l) == 1n+n : Nat}, Clear(t, g, f, l)))))
    case Some{c}:
      Empty

def push_entered(l: M.Load, +x: M.Item, +y: U32, +low: U32, +t: Nat, +g: Nat, +f: Nat, +w: Nat, +lie: Lying(l), +c: Clear(t, g, f, l),
  +ly: Below(y, M.one()), +hg: Le(g, w), +ht: Le(t, Nat.add(val(y), w))) -> Entered(t, g, Nat.add(w, f), len(l), low, M.woken(low, M.push(l, x, y))):
  match l:
    case M.Empty{}:
      ({==}, ({==}, (ly, ({==}, fresh_at(t, val(y), f, w, ht)))))
    case M.One{a, +p}:
      ({==}, ({==}, ((lie, ly), ({==}, (later_by(t, g, val(p), f, w, c, hg), fresh_at(t, val(y), f, w, ht))))))
    case M.Two{a, +p, b, +q}:
      (+l1, +l2) = lie
      (+c1, +c2) = c
      ({==}, ({==}, ((l1, (l2, ly)), ({==}, (later_by(Nat.add(t, g), g, val(p), f, w, c1, hg), (later_by(t, g, val(q), f, w, c2, hg), fresh_at(t, val(y), f, w, ht)))))))
    case M.Three{a, p, b, q, d, r}:
      Unit{}

def enter_entered(free: Bool, +l: M.Load, +x: M.Item, +y: U32, +low: U32, +t: Nat, +g: Nat, +f: Nat, +w: Nat, +lie: Lying(l), +c: Clear(t, g, f, l),
  +ly: Below(y, M.one()), +hg: Le(g, w), +ht: Le(t, Nat.add(val(y), w))) -> Entered(t, g, Nat.add(w, f), len(l), low, M.enter(free, l, x, y, low)):
  match free:
    case True{}:
      push_entered(l, x, y, low, t, g, f, w, lie, c, ly, hg, ht)
    case False{}:
      Unit{}

def entry_low(side: Bool) -> Below(M.entry(side), M.one()):
  match side:
    case True{}:
      {==}
    case False{}:
      {==}

# With no credit needed the entrance is open, and a third place is free.
def Taken(o: Maybe<&2, M.Cell>) -> Data:
  match o:
    case Some{c}:
      Unit
    case None{}:
      Empty

def gate_side(+q: U32, +low: U32, +t: Nat, +h: Le(1n+val(q), t), +le: Le(t, val(low))) -> Under(q, low):
  val_lt(q, low, A.le_trans(1n+val(q), t, val(low), h, le))

def gate_back(+q: U32, +low: U32, +t: Nat, +h: Le(val(q), t), +le: Le(t, val(low))) -> Below(q, low):
  val_le(q, low, A.le_trans(val(q), t, val(low), h, le))

def less_g(+t: Nat, +g: Nat, +p: Nat, +h: Le(Nat.add(t, g), p)) -> Le(t, p):
  lin(Claim{V{0n}, V{2n}}, [Claim{Plus{V{0n}, V{1n}}, V{2n}}], [t, g, p], (h, Unit{}), {==})

def shut_out(+p: U32, +o: U32, +w: Nat, +a: Le(w, val(p)), +le: Below(p, o), +b: Le(1n+val(o), w)) -> Empty:
  apart(w, val(o), b, A.le_trans(w, val(p), val(o), a, le_val(p, o, le)))

def gate_open(side: Bool, +q: U32, +t: Nat, +low: U32, +e: {q == gate_at(side) : U32}, +h: Gate(side, q, t), +le: Le(t, val(low))) -> M.Yes(M.open(low, side)):
  match side:
    case True{}:
      %e : M.Yes(U32.is_lt(_, low))
      gate_side(q, low, t, h, le)
    case False{}:
      %e : M.Yes(U32.is_le(_, low))
      gate_back(q, low, t, h, le)

def zeroed(+a: Nat, +p: Nat, +h: Le(a, Nat.add(p, 0n))) -> Le(a, p):
  (%A.add_zero(p) : Le(a, _)
   h)

def rear_least(l: M.Load, +t: Nat, +g: Nat, +top: Le(t, val(rear(M.Empty{}))), +c: Clear(t, g, 0n, l)) -> Le(t, val(rear(l))):
  match l:
    case M.Empty{}:
      top
    case M.One{a, +p}:
      zeroed(t, val(p), c)
    case M.Two{a, +p, b, +q}:
      (+c1, +c2) = c
      lower_least(p, q, t, U32.is_lt(q, p), less_g(t, g, val(p), zeroed(Nat.add(t, g), val(p), c1)), zeroed(t, val(q), c2))
    case M.Three{a, +p, b, +q, d, +r}:
      (+c1, +c2) = c
      (+c3, +c4) = c2
      lower_least(M.lower(p, q), r, t, U32.is_lt(r, M.lower(p, q)),
        lower_least(p, q, t, U32.is_lt(q, p), less_g(t, g, val(p), less_g(Nat.add(t, g), g, val(p), zeroed(Nat.add(Nat.add(t, g), g), val(p), c1))),
          less_g(t, g, val(q), zeroed(Nat.add(t, g), val(q), c3))), zeroed(t, val(r), c4))

def push_taken(l: M.Load, +x: M.Item, +y: U32, +low: U32, +t: Nat, +g: Nat, +lie: Lying(l), +c: Clear(t, g, 0n, l),
  +shut: Le(1n+val(M.one()), Nat.add(Nat.add(t, g), g))) -> Taken(M.woken(low, M.push(l, x, y))):
  match l:
    case M.Empty{}:
      Unit{}
    case M.One{a, p}:
      Unit{}
    case M.Two{a, p, b, q}:
      Unit{}
    case M.Three{a, +p, b, q, d, r}:
      (+l1, l2) = lie
      (+c1, c2) = c
      Empty.absurd(Taken(M.woken(low, M.push(M.Three{a, p, b, q, d, r}, x, y))),
        shut_out(p, M.one(), Nat.add(Nat.add(t, g), g), zeroed(Nat.add(Nat.add(t, g), g), val(p), c1), l1, shut))

def open_taken(b: Bool, e: M.Yes(b), +l: M.Load, +x: M.Item, +y: U32, +low: U32, h: Taken(M.woken(low, M.push(l, x, y)))) -> Taken(M.enter(b, l, x, y, low)):
  match b:
    case True{}:
      h
    case False{}:
      Empty.absurd(Taken(M.enter(False{}, l, x, y, low)), M.clash(e))

def takes_one(+side: Bool, +l: M.Load, +nap: Nat, +x: M.Item, +t: Nat, +g: Nat, +lie: Lying(l), +c: Clear(t, g, 0n, l),
  +shut: Le(1n+val(M.one()), Nat.add(Nat.add(t, g), g)), +top: Le(t, val(rear(M.Empty{}))), +q: U32, +e: {q == gate_at(side) : U32}, +gate: Gate(side, q, t)) ->
    Taken(M.receive(M.Belt{l, rear(l), nap}, side, x)):
  open_taken(M.open(rear(l), side), gate_open(side, q, t, rear(l), e, gate, rear_least(l, t, g, top, c)), l, x, M.entry(side), rear(l),
    push_taken(l, x, M.entry(side), rear(l), t, g, lie, c, shut))

# ---- A visit to an inlet belt ----

# A smelter with x of the line's item in stock and o of the other.
def oven(coal: Bool, x: Nat, o: Nat, m: Nat, p: U32, t: Nat) -> M.Cell:
  match coal:
    case True{}:
      M.Smelt{x, o, m, p, t}
    case False{}:
      M.Smelt{o, x, m, p, t}

def brings(coal: Bool) -> M.Item:
  match coal:
    case True{}:
      M.Coal{}
    case False{}:
      M.Sand{}

def count_of(xs: +List<M.Item>) -> Nat:
  match xs:
    case Nil{}:
      0n
    case Con{x, r}:
      1n+count_of(r)

# The smelter k, at the front of the line; total: items on the belt and in stock.
type Mouth is Data:
  Mouth{k: Nat, side: Bool, coal: Bool, o: Nat, m: Nat, p: U32, t: Nat, mk: Nat, nk: Nat, total: Nat, held: +List<Place>}

def mouth_exit(e: Mouth) -> M.Exit:
  match e:
    case Mouth{k, side, coal, o, m, p, t, mk, nk, total, held}:
      M.Into{k, side}

def Line(e: Mouth, rest: +List<M.Item>, w: M.Work) -> Data:
  match e:
    case Mouth{+k, side, +coal, +o, +m, +p, +t, +mk, +nk, +total, +held}:
      +v = w
      +r = rest
      M.Both(SettleMiss(held, k), M.Both(all_of(r, brings(coal)),
        +Sigma<Nat, x => M.Both({Nat.add(x, count_of(r)) == total : Nat}, M.Both(Slot(k, oven(coal, x, o, m, p, t), mk, nk, v), HeldAll(held, v)))>))

def Jam(e: Mouth) -> Data:
  match e:
    case Mouth{k, side, coal, o, m, p, t, mk, nk, total, held}:
      Le(11n, total)

def held_put(ps: +List<Place>, +cells: +List<M.Cell>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +k: Nat, +d: M.Cell,
  h: HeldAll(ps, M.Work{cells, done, todo, sold, wrong, lost}), m: SettleMiss(ps, k)) -> HeldAll(ps, M.Work{M.put(cells, k, d), done, todo, sold, wrong, lost}):
  match ps:
    case Nil{}:
      Unit{}
    case Con{Place{+i, +c, +a, +b}, +r}:
      (h1, h2) = h
      (h3, h4) = h1
      (m1, m2) = m
      ((Equal.trans(Maybe<&2, M.Cell>, M.look(M.put(cells, k, d), i), M.look(cells, i), Some{c}, look_other(cells, k, i, d, m1), h3), h4),
        held_put(r, cells, done, todo, sold, wrong, lost, k, d, h2, m2))

def LineWent(e: Mouth, rest: +List<M.Item>, o: Maybe<&2, M.Work>) -> Data:
  Went(~Mouth, ~Line, ~Jam, e, rest, o)

def full_line(+x: Nat, +r: Nat, +total: Nat, +le: Le(10n, x), +sum: {Nat.add(1n+x, r) == total : Nat}) -> Le(11n, total):
  %sum : Le(11n, _)
  lin(Claim{K{11n}, Plus{Plus{K{1n}, V{0n}}, V{1n}}}, [Claim{K{10n}, V{0n}}], [x, r], (le, Unit{}), {==})

def stocked(room: Bool, coal: Bool, x: Nat, o: Nat, m: Nat, p: U32, t: Nat) -> Maybe<&2, M.Cell>:
  match room coal:
    case True{} True{}:
      Some{M.Smelt{1n+x, o, m, p, t}}
    case True{} False{}:
      Some{M.Smelt{o, 1n+x, m, p, t}}
    case False{} coal:
      None{}

# What the smelter's stock check decides.
def fits_in(room: Bool, coal: Bool, +x: Nat, +q: {Nat.is_lt(x, 10n) == room : Bool}, +k: Nat, +side: Bool, +o: Nat, +m: Nat, +p: U32, +t: Nat, +mk: Nat, +nk: Nat,
  +total: Nat, +held: +List<Place>, +rest: +List<M.Item>, +cells: +List<M.Cell>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool,
  +fit: SettleMiss(held, k), +all: all_of(rest, brings(coal)), +sum: {Nat.add(1n+x, count_of(rest)) == total : Nat},
  +at: Is(cells, k, oven(coal, x, o, m, p, t)), +ct: M.Both({cnt(k, todo) == mk : Nat}, {cnt(k, done) == nk : Nat}),
  +h: HeldAll(held, M.Work{cells, done, todo, sold, wrong, lost})) ->
    LineWent(Mouth{k, side, coal, o, m, p, t, mk, nk, total, held}, rest,
      M.stored(stocked(room, coal, x, o, m, p, t), False{}, k, M.Work{cells, done, todo, sold, wrong, lost})):
  match room coal:
    case True{} True{}:
      (fit, (all, (1n+x, (sum, ((look_same(cells, k, M.Smelt{x, o, m, p, t}, M.Smelt{1n+x, o, m, p, t}, at), ct),
        held_put(held, cells, done, todo, sold, wrong, lost, k, M.Smelt{1n+x, o, m, p, t}, h, fit))))))
    case True{} False{}:
      (fit, (all, (1n+x, (sum, ((look_same(cells, k, M.Smelt{o, x, m, p, t}, M.Smelt{o, 1n+x, m, p, t}, at), ct),
        held_put(held, cells, done, todo, sold, wrong, lost, k, M.Smelt{o, 1n+x, m, p, t}, h, fit))))))
    case False{} True{}:
      full_line(x, count_of(rest), total, A.le_of_lt_false(x, 10n, q), sum)
    case False{} False{}:
      full_line(x, count_of(rest), total, A.le_of_lt_false(x, 10n, q), sum)

def coal_stock(room: Bool, +x: Nat, +o: Nat, +m: Nat, +p: U32, +t: Nat) -> {M.add_coal(room, x, o, m, p, t) == stocked(room, True{}, x, o, m, p, t) : Maybe<&2, M.Cell>}:
  match room:
    case True{}:
      {==}
    case False{}:
      {==}

def sand_stock(room: Bool, +x: Nat, +o: Nat, +m: Nat, +p: U32, +t: Nat) -> {M.add_sand(room, o, x, m, p, t) == stocked(room, False{}, x, o, m, p, t) : Maybe<&2, M.Cell>}:
  match room:
    case True{}:
      {==}
    case False{}:
      {==}

def mouth_receive(coal: Bool, +x: Nat, +o: Nat, +m: Nat, +p: U32, +t: Nat, +side: Bool) ->
    {M.receive(oven(coal, x, o, m, p, t), side, brings(coal)) == stocked(Nat.is_lt(x, 10n), coal, x, o, m, p, t) : Maybe<&2, M.Cell>}:
  match coal:
    case True{}:
      coal_stock(Nat.is_lt(x, 10n), x, o, m, p, t)
    case False{}:
      sand_stock(Nat.is_lt(x, 10n), x, o, m, p, t)

def mouth_awake(coal: Bool, +x: Nat, +o: Nat, +m: Nat, +p: U32, +t: Nat) -> {M.asleep(oven(coal, x, o, m, p, t)) == False{} : Bool}:
  match coal:
    case True{}:
      {==}
    case False{}:
      {==}

def mouth_went(+e: Mouth, +x: M.Item, +rest: +List<M.Item>, w: M.Work, +h: Line(e, x <> rest, w)) -> LineWent(e, rest, M.offer(mouth_exit(e), x, w)):
  match e w:
    case Mouth{+k, +side, +coal, +o, +m, +p, +t, +mk, +nk, +total, +held} M.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      (+fit, +h1) = h
      (+all, +h2) = h1
      (+same, +more) = all
      (+n, +h3) = h2
      (+sum, +h4) = h3
      (+slot, +hs) = h4
      (+at, +ct) = slot
      +w0 = {M.Work{cells, done, todo, sold, wrong, lost} : M.Work}
      +e0 = {Mouth{k, side, coal, o, m, p, t, mk, nk, total, held} : Mouth}
      +c = {oven(coal, n, o, m, p, t) : M.Cell}
      +sum2 = {Equal.trans(Nat, 1n+Nat.add(n, count_of(rest)), Nat.add(n, 1n+count_of(rest)), total,
          Equal.sym(Nat, Nat.add(n, 1n+count_of(rest)), 1n+Nat.add(n, count_of(rest)), A.add_succ(n, count_of(rest))), sum) :
        {Nat.add(1n+n, count_of(rest)) == total : Nat}}
      %Equal.sym(M.Item, x, brings(coal), same) : LineWent(e0, rest, M.hand(List.get(&2, M.Cell, cells, k), k, side, _, w0))
      %Equal.sym(Maybe<&2, M.Cell>, M.look(cells, k), Some{c}, at) : LineWent(e0, rest, M.hand(_, k, side, brings(coal), w0))
      %Equal.sym(Bool, M.asleep(c), False{}, mouth_awake(coal, n, o, m, p, t)) :
        LineWent(e0, rest, M.stored(M.receive(c, side, brings(coal)), _, k, w0))
      %Equal.sym(Maybe<&2, M.Cell>, M.receive(c, side, brings(coal)), stocked(Nat.is_lt(n, 10n), coal, n, o, m, p, t), mouth_receive(coal, n, o, m, p, t, side)) :
        LineWent(e0, rest, M.stored(_, False{}, k, w0))
      fits_in(Nat.is_lt(n, 10n), coal, n, {==}, k, side, o, m, p, t, mk, nk, total, held, rest, cells, done, todo, sold, wrong, lost, fit, more, sum2, at, ct, hs)

def mouth_leave(+e: Mouth, +x: M.Item, +rest: +List<M.Item>, +w: M.Work, +v: M.Work, +h: Line(e, x <> rest, w),
  +o: {M.offer(mouth_exit(e), x, w) == Some{v} : Maybe<&2, M.Work>}) -> Line(e, rest, v):
  (%o : LineWent(e, rest, _)
   mouth_went(e, x, rest, w, h))

def mouth_refuse(+e: Mouth, +x: M.Item, +rest: +List<M.Item>, +w: M.Work, +h: Line(e, x <> rest, w),
  +o: {M.offer(mouth_exit(e), x, w) == None{} : Maybe<&2, M.Work>}) -> Jam(e):
  (%o : LineWent(e, rest, _)
   mouth_went(e, x, rest, w, h))

def mouth_roll(+e: Mouth, +l: M.Load, +nap: Nat, +t: Nat, +g: Nat, +f: Nat, +speed: U32, +s: Nat, +ok: Tempo(speed, M.gap(), s, g), +w: M.Work,
  +lie: Lying(l), +h: Line(e, items(l), w), +c: Clear(t, g, Nat.add(s, f), l)) ->
    Rolled(~Mouth, ~Line, ~Jam, e, t, g, f, M.roll(l, nap, speed, mouth_exit(e), M.one(), w)):
  roll_rule(~Mouth, ~Line, ~Jam, ~mouth_exit, ~mouth_leave, ~mouth_refuse, l, nap, e, t, g, f, speed, s, ok, w, lie, h, c)

def count_items(l: M.Load) -> {count_of(items(l)) == len(l) : Nat}:
  match l:
    case M.Empty{}:
      {==}
    case M.One{a, p}:
      {==}
    case M.Two{a, p, b, q}:
      {==}
    case M.Three{a, p, b, q, c, r}:
      {==}

# The rhythm's parts.
def beat_far(+side: Bool, +q: U32, +t: Nat, +g: Nat, +s: Nat, h: Rhythm(Beat{side, q, t, g, s})) -> Le(Nat.add(Nat.add(t, g), g), Nat.mul(44n, s)):
  (a, h1) = h
  (b, h2) = h1
  (c, h3) = h2
  c

# A line's belt between visits: load, nap, the smelter's stock, credit.
type Rest is Data:
  Rest{l: M.Load, nap: Nat, n: Nat, j: Nat}

def LaneAt(z: Rest, b: Beat, +need: Nat, +den: Nat, +level: Nat, +x: Nat, +y: Nat, e: Mouth, +i: Nat, +w: M.Work) -> Data:
  match z e:
    case Rest{+l, +nap, +n, +j} Mouth{+k, side, +coal, +o, +m, +p, +t, +mk, +nk, +total, held}:
      M.Both(Slot(i, M.Belt{l, rear(l), nap}, 0n, up(M.Belt{l, rear(l), nap}, 0n), w),
        M.Both(Slot(k, oven(coal, n, o, m, p, t), mk, nk, w), M.Both({Nat.add(n, len(l)) == total : Nat},
          M.Both(Lying(l), M.Both(Awake(l, nap), M.Both(Free(b, j, l), Books(need, den, level, x, Nat.add(Nat.mul(40n, total), y), j)))))))

# What a line's belt is after its visit, and its smelter.
def LaneDone(b: Beat, +need: Nat, +den: Nat, +level: Nat, +x: Nat, +y: Nat, e: Mouth, +i: Nat, +w: M.Work) -> Data:
  +Sigma<Rest, z => LaneAt(z, b, need, den, level, x, y, e, i, w)>

def total_of(e: Mouth) -> Nat:
  match e:
    case Mouth{k, side, coal, o, m, p, t, mk, nk, total, held}:
      total

def forty(+n: Nat, +h: Le(11n, n)) -> Le(440n, Nat.mul(40n, n)):
  A.mul_le_mul_l(40n, 11n, n, h)

# Either one tick of credit is used, or the line is full and gets 44.
def lane_credit(b: Bool, +side: Bool, +q: U32, +t: Nat, +g: Nat, +s: Nat, +hf: Le(Nat.add(Nat.add(t, g), g), Nat.mul(44n, s)), +need: Nat, +den: Nat, +level: Nat, +x: Nat, +y: Nat,
  +j: Nat, +l: M.Load, +e: Mouth, +two: Le(need, 2n), h: Pick(b, Clear(t, g, Nat.mul(j, s), l), Jam(e)),
  +bk: Books(need, den, level, x, Nat.add(Nat.mul(40n, total_of(e)), y), j)) ->
    +Sigma<Nat, i => M.Both(Free(Beat{side, q, t, g, s}, i, l), Books(need, den, level, x, Nat.add(Nat.mul(40n, total_of(e)), y), i))>:
  match b:
    case True{}:
      (j, (h, bk))
    case False{}:
      match e:
        case Mouth{k, sd, coal, o, m, p, u, mk, nk, +total, held}:
          (44n, (clear_far(l, t, g, Nat.mul(44n, s), hf),
            books_full(need, den, level, x, Nat.add(Nat.mul(40n, total), y), j, bk, two,
              lin(Claim{K{440n}, Plus{Times{40n, V{0n}}, V{1n}}}, [Claim{K{440n}, Times{40n, V{0n}}}], [total, y], (forty(total, h), Unit{}), {==}))))

def lane_pack(+b: Beat, +need: Nat, +den: Nat, +level: Nat, +x: Nat, +y: Nat, +l: M.Load, +low: U32, +nap: Nat, +n: Nat, +k: Nat, +sd: Bool, +coal: Bool, +o: Nat, +m: Nat, +p: U32, +u: Nat,
  +mk: Nat, +nk: Nat, +total: Nat, +held: +List<Place>, +i: Nat, +w: M.Work, el: {low == rear(l) : U32},
  sa: Slot(i, M.Belt{l, low, nap}, 0n, up(M.Belt{l, low, nap}, 0n), w), sk: Slot(k, oven(coal, n, o, m, p, u), mk, nk, w),
  sum: {Nat.add(n, len(l)) == total : Nat}, lie: Lying(l), aw: Awake(l, nap),
  c: +Sigma<Nat, z => M.Both(Free(b, z, l), Books(need, den, level, x, Nat.add(Nat.mul(40n, total), y), z))>) ->
    LaneDone(b, need, den, level, x, y, Mouth{k, sd, coal, o, m, p, u, mk, nk, total, held}, i, w):
  (j, c1) = c
  (free, bk) = c1
  (Rest{l, nap, n, j}, ((%el : Slot(i, M.Belt{l, _, nap}, 0n, up(M.Belt{l, _, nap}, 0n), w)
    sa), (sk, (sum, (lie, (aw, (free, bk)))))))

def lane_settle(r: M.Moved, +side: Bool, +q: U32, +t: Nat, +g: Nat, +s: Nat, +hf: Le(Nat.add(Nat.add(t, g), g), Nat.mul(44n, s)), +need: Nat, +den: Nat, +level: Nat, +x: Nat, +y: Nat,
  +j: Nat, +two: Le(need, 2n), +i: Nat, +ca: M.Cell, +k: Nat, +sd: Bool, +coal: Bool, +o: Nat, +m: Nat, +p: U32, +u: Nat, +mk: Nat, +nk: Nat, +total: Nat, +held: +List<Place>,
  +ne: M.No(Nat.is_eq(k, i)),
  +bk: Books(need, den, level, x, Nat.add(Nat.mul(40n, total), y), j),
  +h: Rolled(~Mouth, ~Line, ~Jam, Mouth{k, sd, coal, o, m, p, u, mk, nk, total, Place{i, ca, 0n, 0n} <> held}, t, g, Nat.mul(j, s), r)) ->
    LaneDone(Beat{side, q, t, g, s}, need, den, level, x, y, Mouth{k, sd, coal, o, m, p, u, mk, nk, total, Place{i, ca, 0n, 0n} <> held}, i, M.settle(i, r)):
  match r:
    case M.Moved{M.Smelt{a, b, c, d, e}, w}:
      Empty.absurd(LaneDone(Beat{side, q, t, g, s}, need, den, level, x, y, Mouth{k, sd, coal, o, m, p, u, mk, nk, total, Place{i, ca, 0n, 0n} <> held}, i, M.settle(i, M.Moved{M.Smelt{a, b, c, d, e}, w})), h)
    case M.Moved{M.Still{}, w}:
      Empty.absurd(LaneDone(Beat{side, q, t, g, s}, need, den, level, x, y, Mouth{k, sd, coal, o, m, p, u, mk, nk, total, Place{i, ca, 0n, 0n} <> held}, i, M.settle(i, M.Moved{M.Still{}, w})), h)
    case M.Moved{M.Belt{+l, +low, +nap}, +w}:
      (+el, +h1) = h
      (+lie, +h2) = h1
      (+aw, +h3) = h2
      (+line, +h4) = h3
      (+fit, +l1) = line
      (+all, +l2) = l1
      (+n, +l3) = l2
      (+sum, +l4) = l3
      (+sk, +l5) = l4
      (+sa, +l6) = l5
      (+b, +h5) = h4
      +e = {Mouth{k, sd, coal, o, m, p, u, mk, nk, total, Place{i, ca, 0n, 0n} <> held} : Mouth}
      lane_pack(Beat{side, q, t, g, s}, need, den, level, x, y, l, low, nap, n, k, sd, coal, o, m, p, u, mk, nk, total,
        Place{i, ca, 0n, 0n} <> held, i, M.settle(i, M.Moved{M.Belt{l, low, nap}, w}), el,
        settle_own(M.Moved{M.Belt{l, low, nap}, w}, i, ca, 0n, 0n, sa),
        settle_at(M.Moved{M.Belt{l, low, nap}, w}, i, Place{k, oven(coal, n, o, m, p, u), mk, nk}, sk, ne),
        (%count_items(l) : {Nat.add(n, _) == total : Nat}
         sum), lie, aw, lane_credit(b, side, q, t, g, s, hf, need, den, level, x, y, j, l, e, two, h5, bk))

# ---- The books of an outlet ----
#
# Two smelters may push on to the same belt o. debt: 40 for each silicon still
# in their buffers and 1 for each tick of craft already done. due: the ticks to
# go until a tick in which buffers are emptied (every fifth) finds the entrance
# open. Always debt + 2 due <= 200, so a buffer never fills. In the tick where
# due reaches 0, `now`, whatever a smelter holds goes out.
type Hold is Data:
  Hold{c: M.Cell, m: Nat, n: Nat, j: Nat, due: Nat, fives: Nat}

type Dock is Data:
  Dock{o: Nat, side: Bool, q: U32, t: Nat, g: Nat, s: Nat, clock: Nat, held: +List<Place>}

def dock_exit(e: Dock) -> M.Exit:
  match e:
    case Dock{o, side, q, t, g, s, clock, held}:
      M.Into{o, side}

# 1 for a cell that is in the update order.
def aw(c: M.Cell) -> Nat:
  M.ones(Bool.not(M.asleep(c)))

def Calm(+m: Nat, +due: Nat, +low: U32, +l: M.Load) -> Data:
  match m:
    case 0n:
      OneOf({low == rear(l) : U32}, Le(2n, due))
    case 1n+k:
      Unit

def Docked(now: Bool, +debt: Nat, +clock: Nat, +t: Nat, +g: Nat, +s: Nat, c: M.Cell, +m: Nat, +j: Nat, +due: Nat, +fives: Nat) -> Data:
  match now c:
    case True{} M.Belt{+l, +low, +nap}:
      M.Both({clock == 0n : Nat}, M.Both(Le(debt, 200n), M.Both(Lying(l), M.Both(Awake(l, nap), M.Both({low == rear(l) : U32}, Clear(t, g, 0n, l))))))
    case False{} M.Belt{+l, +low, +nap}:
      M.Both({Nat.add(due, clock) == Nat.mul(5n, fives) : Nat}, M.Both(Le(1n+j, due), M.Both(Le(Nat.add(debt, Nat.mul(2n, due)), 200n),
        M.Both(Lying(l), M.Both(Awake(l, nap), M.Both(Calm(m, due, low, l), Clear(t, g, Nat.mul(Nat.add(m, j), s), l)))))))
    case _ _:
      Empty

def HoldAt(z: Hold, e: Dock, +now: Bool, +debt: Nat, w: M.Work) -> Data:
  match z e:
    case Hold{+c, +m, +n, +j, +due, +fives} Dock{+o, side, q, +t, +g, +s, +clock, +held}:
      +v = w
      M.Both(Slot(o, c, m, n, v), M.Both({Nat.add(m, n) == aw(c) : Nat}, M.Both(HeldAll(held, v), Docked(now, debt, clock, t, g, s, c, m, j, due, fives))))

def Out(e: Dock, +now: Bool, +debt: Nat, w: M.Work) -> Data:
  +v = w
  +Sigma<Hold, z => HoldAt(z, e, now, debt, v)>

# What the outlet needs of its rhythm and of the held places.
def Moor(e: Dock) -> Data:
  match e:
    case Dock{+o, +side, +q, +t, +g, +s, clock, held}:
      M.Both(SettleMiss(held, o), Rhythm(Beat{side, q, t, g, s}))

# After an offer of one silicon, worth 40 of debt.
def OutWent(+e: Dock, now: Bool, +debt: Nat, o: Maybe<&2, M.Work>) -> Data:
  match o:
    case Some{v}:
      Out(e, False{}, debt, v)
    case None{}:
      {now == False{} : Bool}

# Less debt is as good.
def docked_less(now: Bool, +debt: Nat, +less: Nat, +clock: Nat, +t: Nat, +g: Nat, +s: Nat, c: M.Cell, +m: Nat, +j: Nat, +due: Nat, +fives: Nat, +le: Le(less, debt),
  h: Docked(now, debt, clock, t, g, s, c, m, j, due, fives)) -> Docked(now, less, clock, t, g, s, c, m, j, due, fives):
  match now c:
    case True{} M.Belt{l, low, nap}:
      (a, h1) = h
      (b, h2) = h1
      (a, (A.le_trans(less, debt, 200n, le, b), h2))
    case False{} M.Belt{l, low, nap}:
      (a, h1) = h
      (b, h2) = h1
      (c0, h3) = h2
      (a, (b, (lin(Claim{Plus{V{0n}, V{1n}}, K{200n}}, [Claim{V{0n}, V{2n}}, Claim{Plus{V{2n}, V{1n}}, K{200n}}], [less, Nat.mul(2n, due), debt], (le, (c0, Unit{})), {==}), h3)))
    case True{} M.Smelt{a, b, d, p, u}:
      h
    case True{} M.Still{}:
      h
    case False{} M.Smelt{a, b, d, p, u}:
      h
    case False{} M.Still{}:
      h

def hold_less(z: Hold, +o: Nat, +side: Bool, +q: U32, +t: Nat, +g: Nat, +s: Nat, +clock: Nat, +held: +List<Place>, +now: Bool, +debt: Nat, +less: Nat, +w: M.Work, +le: Le(less, debt),
  h: HoldAt(z, Dock{o, side, q, t, g, s, clock, held}, now, debt, w)) -> Out(Dock{o, side, q, t, g, s, clock, held}, now, less, w):
  match z:
    case Hold{+c, +m, +n, +j, +due, +fives}:
      (a, h1) = h
      (b, h2) = h1
      (d, h3) = h2
      (Hold{c, m, n, j, due, fives}, (a, (b, (d, docked_less(now, debt, less, clock, t, g, s, c, m, j, due, fives, le, h3)))))

def out_less(e: Dock, +now: Bool, +debt: Nat, +less: Nat, +w: M.Work, +le: Le(less, debt), h: Out(e, now, debt, w)) -> Out(e, now, less, w):
  match e:
    case Dock{+o, side, q, +t, +g, +s, +clock, +held}:
      (z, h1) = h
      hold_less(z, o, side, q, t, g, s, clock, held, now, debt, less, w, le, h1)

# ---- A silicon goes on to the outlet belt ----

def calm_late(m: Nat, +due: Nat, +low: U32, +l: M.Load, +h: Le(2n, due)) -> Calm(m, due, low, l):
  match m:
    case 0n:
      (False{}, h)
    case 1n+k:
      Unit{}

def steps12(+s: Nat, +b: Nat, +a: Nat, +e: {a == Nat.add(12n, b) : Nat}) -> Le(Nat.add(Nat.mul(12n, s), Nat.mul(b, s)), Nat.mul(a, s)):
  %Equal.sym(Nat, a, Nat.add(12n, b), e) : Le(Nat.add(Nat.mul(12n, s), Nat.mul(b, s)), Nat.mul(_, s))
  lin(Claim{Plus{Times{12n, V{0n}}, V{1n}}, Plus{V{0n}, Plus{V{0n}, Plus{V{0n}, Plus{V{0n}, Plus{V{0n}, Plus{V{0n}, Plus{V{0n}, Plus{V{0n}, Plus{V{0n}, Plus{V{0n}, Plus{V{0n}, Plus{V{0n}, V{1n}}}}}}}}}}}}}},
    [], [s, Nat.mul(b, s)], Unit{}, {==})

# The credit after a push, and how much of it is left once m is counted.
def credit(b: Bool, j: Nat) -> Nat:
  match b:
    case True{}:
      Nat.add(11n, j)
    case False{}:
      Nat.add(12n, j)

def credit_ok(b: Bool, +m: Nat, +j: Nat) -> {Nat.add(Nat.add(M.ones(b), m), credit(b, j)) == Nat.add(12n, Nat.add(m, j)) : Nat}:
  match b:
    case True{}:
      Equal.cong(Nat, Nat, x => 1n+x, Nat.add(m, Nat.add(11n, j)), Nat.add(11n, Nat.add(m, j)), A.add_left_comm(m, 11n, j))
    case False{}:
      A.add_left_comm(m, 12n, j)

def credit_top(b: Bool, +j: Nat) -> Le(credit(b, j), Nat.add(12n, j)):
  match b:
    case True{}:
      lin(Claim{Plus{K{11n}, V{0n}}, Plus{K{12n}, V{0n}}}, [], [j], Unit{}, {==})
    case False{}:
      A.le_refl(Nat.add(12n, j))

# From a tick in which everything goes out: all 12 ticks are new.
def spare(m: Nat) -> Nat:
  match m:
    case 0n:
      12n
    case 1n+k:
      11n

def spare_ok(m: Nat, +le: Le(m, 1n)) -> {Nat.add(m, spare(m)) == 12n : Nat}:
  match m:
    case 0n:
      {==}
    case 1n+k:
      match k:
        case 0n:
          {==}
        case 1n+i:
          Empty.absurd({Nat.add(2n+i, spare(2n+i)) == 12n : Nat}, M.clash(le))

def spare_top(m: Nat) -> Le(1n+spare(m), 15n):
  match m:
    case 0n:
      {==}
    case 1n+k:
      {==}

def wake_cnt(b: Bool, +o: Nat, +todo: +List<Nat>, +m: Nat, +e: {cnt(o, todo) == m : Nat}) -> {cnt(o, M.wake(b, o, todo)) == Nat.add(M.ones(b), m) : Nat}:
  match b:
    case True{}:
      Equal.trans(Nat, cnt(o, List.append(&2, Nat, todo, [o])), Nat.add(M.ones(Nat.is_eq(o, o)), cnt(o, todo)), 1n+m, cnt_snoc(o, todo, o),
        (%Equal.sym(Bool, Nat.is_eq(o, o), True{}, A.is_eq_refl(o)) : {Nat.add(M.ones(_), cnt(o, todo)) == 1n+m : Nat}
         Equal.cong(Nat, Nat, x => 1n+x, cnt(o, todo), m, e)))
    case False{}:
      e

# Counted once after waking.
def one_count(b: Bool, +m: Nat, +n: Nat, +e: {Nat.add(m, n) == M.ones(Bool.not(b)) : Nat}) -> {Nat.add(Nat.add(M.ones(b), m), n) == 1n : Nat}:
  match b:
    case True{}:
      Equal.cong(Nat, Nat, x => 1n+x, Nat.add(m, n), 0n, e)
    case False{}:
      e

def fifth(+due: Nat, +clock: Nat, +fives: Nat, +e: {Nat.add(due, clock) == Nat.mul(5n, fives) : Nat}) ->
    {Nat.add(Nat.add(15n, due), clock) == Nat.mul(5n, Nat.add(3n, fives)) : Nat}:
  Equal.trans(Nat, Nat.add(15n, Nat.add(due, clock)), Nat.add(15n, Nat.mul(5n, fives)), Nat.mul(5n, Nat.add(3n, fives)),
    Equal.cong(Nat, Nat, x => Nat.add(15n, x), Nat.add(due, clock), Nat.mul(5n, fives), e),
    Equal.sym(Nat, Nat.mul(5n, Nat.add(3n, fives)), Nat.add(15n, Nat.mul(5n, fives)), A.mul_add(5n, 3n, fives)))

def counted(+b: Bool, +m: Nat, +n: Nat, +e: {Nat.add(m, n) == M.ones(Bool.not(b)) : Nat}) -> Le(Nat.add(M.ones(b), m), 1n):
  %one_count(b, m, n, e) : Le(Nat.add(M.ones(b), m), _)
  lin(Claim{V{0n}, Plus{V{0n}, V{1n}}}, [], [Nat.add(M.ones(b), m), n], Unit{}, {==})

def before(now: Bool, m: Nat, j: Nat, s: Nat) -> Nat:
  match now:
    case True{}:
      0n
    case False{}:
      Nat.mul(Nat.add(m, j), s)

def Pushed(z: Hold, +debt: Nat, +clock: Nat, +t: Nat, +g: Nat, +s: Nat, +c: M.Cell, +m: Nat, +n: Nat) -> Data:
  match z:
    case Hold{c2, m2, n2, j, due, fives}:
      M.Both(M.Both({c2 == c : M.Cell}, M.Both({m2 == m : Nat}, {n2 == n : Nat})),
        M.Both(Unit, Docked(False{}, debt, clock, t, g, s, c, m, j, due, fives)))

# The belt with one more item, in both cases.
def dock_push(now: Bool, +b: Bool, +debt: Nat, +clock: Nat, +t: Nat, +g: Nat, +s: Nat, +l: M.Load, +low: U32, +nap: Nat, +m: Nat, +n: Nat, +j: Nat, +due: Nat, +fives: Nat, +l2: M.Load,
  +cn: {Nat.add(m, n) == M.ones(Bool.not(b)) : Nat}, +h: Docked(now, Nat.add(40n, debt), clock, t, g, s, M.Belt{l, low, nap}, m, j, due, fives), +lie: Lying(l2), +awk: Awake(l2, 0n),
  +c: Clear(t, g, Nat.add(Nat.mul(12n, s), before(now, m, j, s)), l2)) ->
    +Sigma<Hold, z => Pushed(z, debt, clock, t, g, s, M.Belt{l2, low, 0n}, Nat.add(M.ones(b), m), n)>:
  match now:
    case True{}:
      (+ck, +h1) = h
      (+hd, +h2) = h1
      +m2 = {Nat.add(M.ones(b), m) : Nat}
      +a1 = {(%Equal.sym(Nat, clock, 0n, ck) : {Nat.add(15n, _) == 15n : Nat}
          {==}) : {Nat.add(15n, clock) == 15n : Nat}}
      +a3 = {lin(Claim{Plus{V{0n}, K{30n}}, K{200n}}, [Claim{Plus{K{40n}, V{0n}}, K{200n}}], [debt], (hd, Unit{}), {==}) : Le(Nat.add(debt, 30n), 200n)}
      +a4 = {(%Equal.sym(Nat, Nat.add(m2, spare(m2)), 12n, spare_ok(m2, counted(b, m, n, cn))) : Le(Nat.add(Nat.mul(12n, s), 0n), Nat.mul(_, s))
          lin(Claim{Plus{V{0n}, K{0n}}, V{0n}}, [], [Nat.mul(12n, s)], Unit{}, {==})) : Le(Nat.add(Nat.mul(12n, s), 0n), Nat.mul(Nat.add(m2, spare(m2)), s))}
      (Hold{M.Belt{l2, low, 0n}, m2, n, spare(m2), 15n, 3n}, (({==}, ({==}, {==})), (Unit{},
        (a1, (spare_top(m2), (a3, (lie, (awk, (calm_late(m2, 15n, low, l2, {==}),
          clear_more(l2, t, g, Nat.add(Nat.mul(12n, s), 0n), Nat.mul(Nat.add(m2, spare(m2)), s), a4, c))))))))))
    case False{}:
      (+h5, +h1) = h
      (+hj, +h2) = h1
      (+hd, +h3) = h2
      +m2 = {Nat.add(M.ones(b), m) : Nat}
      +j2 = {credit(b, j) : Nat}
      +a2 = {lin(Claim{Plus{K{1n}, V{0n}}, Plus{K{15n}, V{1n}}}, [Claim{V{0n}, Plus{K{12n}, V{2n}}}, Claim{Plus{K{1n}, V{2n}}, V{1n}}], [j2, due, j],
          (credit_top(b, j), (hj, Unit{})), {==}) : Le(1n+j2, Nat.add(15n, due))}
      +a3 = {lin(Claim{Plus{V{0n}, Times{2n, Plus{K{15n}, V{1n}}}}, K{200n}}, [Claim{Plus{Plus{K{40n}, V{0n}}, Times{2n, V{1n}}}, K{200n}}], [debt, due], (hd, Unit{}), {==}) :
        Le(Nat.add(debt, Nat.mul(2n, Nat.add(15n, due))), 200n)}
      (Hold{M.Belt{l2, low, 0n}, m2, n, j2, Nat.add(15n, due), Nat.add(3n, fives)}, (({==}, ({==}, {==})), (Unit{},
        (fifth(due, clock, fives, h5), (a2, (a3, (lie, (awk, (calm_late(m2, Nat.add(15n, due), low, l2, {==}),
          clear_more(l2, t, g, Nat.add(Nat.mul(12n, s), Nat.mul(Nat.add(m, j), s)), Nat.mul(Nat.add(m2, j2), s), steps12(s, Nat.add(m, j), Nat.add(m2, j2), credit_ok(b, m, j)), c))))))))))

def awake0(l: M.Load) -> Awake(l, 0n):
  match l:
    case M.Empty{}:
      Unit{}
    case M.One{a, p}:
      {==}
    case M.Two{a, p, b, q}:
      {==}
    case M.Three{a, p, b, q, c, r}:
      {==}

# Refused only when the tick allows it.
def Granted(now: Bool, o: Maybe<&2, M.Cell>) -> Data:
  match o:
    case None{}:
      {now == False{} : Bool}
    case Some{c}:
      Unit

def dock_put(z: Hold, +o: Nat, +side: Bool, +q: U32, +t: Nat, +g: Nat, +s: Nat, +clock: Nat, +held: +List<Place>, +debt: Nat, +c: M.Cell, +m: Nat, +n: Nat, +w: M.Work,
  sl: Slot(o, c, m, n, w), ct: {Nat.add(m, n) == aw(c) : Nat}, hs: HeldAll(held, w), h: Pushed(z, debt, clock, t, g, s, c, m, n)) ->
    Out(Dock{o, side, q, t, g, s, clock, held}, False{}, debt, w):
  match z:
    case Hold{c2, m2, n2, +j, +due, +fives}:
      (a, h1) = h
      (u, h2) = h1
      (Hold{c, m, n, j, due, fives}, (sl, (ct, (hs, h2))))

def dock_puts(+o: Nat, +side: Bool, +q: U32, +t: Nat, +g: Nat, +s: Nat, +clock: Nat, +held: +List<Place>, +debt: Nat, +c: M.Cell, +m: Nat, +n: Nat, +w: M.Work,
  sl: Slot(o, c, m, n, w), ct: {Nat.add(m, n) == aw(c) : Nat}, hs: HeldAll(held, w), h: +Sigma<Hold, z => Pushed(z, debt, clock, t, g, s, c, m, n)>) ->
    Out(Dock{o, side, q, t, g, s, clock, held}, False{}, debt, w):
  (z, zh) = h
  dock_put(z, o, side, q, t, g, s, clock, held, debt, c, m, n, w, sl, ct, hs, zh)

def held_wake(ps: +List<Place>, +cells: +List<M.Cell>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +k: Nat, +d: M.Cell, +b: Bool,
  h: HeldAll(ps, M.Work{cells, done, todo, sold, wrong, lost}), m: SettleMiss(ps, k)) -> HeldAll(ps, M.Work{M.put(cells, k, d), done, M.wake(b, k, todo), sold, wrong, lost}):
  match ps:
    case Nil{}:
      Unit{}
    case Con{Place{+i, +c, +u, +v}, +r}:
      (h1, h2) = h
      (h3, h4) = h1
      (h5, h6) = h4
      (+m1, m2) = m
      ((Equal.trans(Maybe<&2, M.Cell>, M.look(M.put(cells, k, d), i), M.look(cells, i), Some{c}, look_other(cells, k, i, d, m1), h3),
          (Equal.trans(Nat, cnt(i, M.wake(b, k, todo)), cnt(i, todo), u, cnt_wake(b, i, k, todo, m1), h5), h6)),
        held_wake(r, cells, done, todo, sold, wrong, lost, k, d, b, h2, m2))

def taken_granted(+now: Bool, o: Maybe<&2, M.Cell>, h: Taken(o)) -> Granted(now, o):
  match o:
    case None{}:
      Empty.absurd(Granted(now, None{}), h)
    case Some{c}:
      Unit{}

def any_granted(o: Maybe<&2, M.Cell>) -> Granted(False{}, o):
  match o:
    case None{}:
      {==}
    case Some{c}:
      Unit{}

def dock_stored(got: Maybe<&2, M.Cell>, +now: Bool, +debt: Nat, +o: Nat, +side: Bool, +q: U32, +t: Nat, +g: Nat, +s: Nat, +clock: Nat, +held: +List<Place>,
  +l: M.Load, +low: U32, +nap: Nat, +m: Nat, +n: Nat, +j: Nat, +due: Nat, +fives: Nat, +cells: +List<M.Cell>, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool,
  +fit: SettleMiss(held, o), +ent: Entered(t, g, Nat.add(Nat.mul(12n, s), before(now, m, j, s)), len(l), low, got), +gr: Granted(now, got),
  +sl: Slot(o, M.Belt{l, low, nap}, m, n, M.Work{cells, done, todo, sold, wrong, lost}), +ct: {Nat.add(m, n) == aw(M.Belt{l, low, nap}) : Nat},
  +hs: HeldAll(held, M.Work{cells, done, todo, sold, wrong, lost}), +h: Docked(now, Nat.add(40n, debt), clock, t, g, s, M.Belt{l, low, nap}, m, j, due, fives)) ->
    OutWent(Dock{o, side, q, t, g, s, clock, held}, now, debt, M.stored(got, M.asleep(M.Belt{l, low, nap}), o, M.Work{cells, done, todo, sold, wrong, lost})):
  match got:
    case None{}:
      gr
    case Some{M.Smelt{a, b, d, p, u}}:
      Empty.absurd(OutWent(Dock{o, side, q, t, g, s, clock, held}, now, debt, M.stored(Some{M.Smelt{a, b, d, p, u}}, M.asleep(M.Belt{l, low, nap}), o, M.Work{cells, done, todo, sold, wrong, lost})), ent)
    case Some{M.Still{}}:
      Empty.absurd(OutWent(Dock{o, side, q, t, g, s, clock, held}, now, debt, M.stored(Some{M.Still{}}, M.asleep(M.Belt{l, low, nap}), o, M.Work{cells, done, todo, sold, wrong, lost})), ent)
    case Some{M.Belt{+l2, +low2, +nap2}}:
      (+en, +e1) = ent
      (+el, +e2) = e1
      (+lie, +e3) = e2
      (+cnt2, +clr) = e3
      (+at, +c1) = sl
      (+ctd, +cdn) = c1
      +b = {M.asleep(M.Belt{l, low, nap}) : Bool}
      %Equal.sym(Nat, nap2, 0n, en) : OutWent(Dock{o, side, q, t, g, s, clock, held}, now, debt, M.stored(Some{M.Belt{l2, low2, _}}, b, o, M.Work{cells, done, todo, sold, wrong, lost}))
      %Equal.sym(U32, low2, low, el) : OutWent(Dock{o, side, q, t, g, s, clock, held}, now, debt, M.stored(Some{M.Belt{l2, _, 0n}}, b, o, M.Work{cells, done, todo, sold, wrong, lost}))
      dock_puts(o, side, q, t, g, s, clock, held, debt, M.Belt{l2, low, 0n}, Nat.add(M.ones(b), m), n, M.Work{M.put(cells, o, M.Belt{l2, low, 0n}), done, M.wake(b, o, todo), sold, wrong, lost},
        (look_same(cells, o, M.Belt{l, low, nap}, M.Belt{l2, low, 0n}, at), (wake_cnt(b, o, todo, m, ctd), cdn)), one_count(b, m, n, ct),
        held_wake(held, cells, done, todo, sold, wrong, lost, o, M.Belt{l2, low, 0n}, b, hs, fit),
        dock_push(now, b, debt, clock, t, g, s, l, low, nap, m, n, j, due, fives, l2, ct, h, lie, awake0(l2), clr))

# The entrance grants what the tick requires.
def dock_grant(now: Bool, +debt: Nat, +clock: Nat, +side: Bool, +q: U32, +t: Nat, +g: Nat, +s: Nat, +l: M.Load, +low: U32, +nap: Nat, +m: Nat, +j: Nat, +due: Nat, +fives: Nat,
  +hr: Rhythm(Beat{side, q, t, g, s}), +h: Docked(now, debt, clock, t, g, s, M.Belt{l, low, nap}, m, j, due, fives)) ->
    M.Both(Entered(t, g, Nat.add(Nat.mul(12n, s), before(now, m, j, s)), len(l), low, M.receive(M.Belt{l, low, nap}, side, M.Silicon{})),
      Granted(now, M.receive(M.Belt{l, low, nap}, side, M.Silicon{}))):
  match now:
    case True{}:
      (+r1, +hr1) = hr
      (+r2, +hr2) = hr1
      (+r3, +hr3) = hr2
      (+r4, +hr4) = hr3
      (+r5, +hr5) = hr4
      (+r6, +r7) = hr5
      (+a, +h1) = h
      (+b, +h2) = h1
      (+lie, +h3) = h2
      (+awk, +h4) = h3
      (+el, +c) = h4
      (enter_entered(M.open(low, side), l, M.Silicon{}, M.entry(side), low, t, g, 0n, Nat.mul(12n, s), lie, c, entry_low(side), r1, r2),
        (%Equal.sym(U32, low, rear(l), el) : Granted(True{}, M.receive(M.Belt{l, _, nap}, side, M.Silicon{}))
         taken_granted(True{}, M.receive(M.Belt{l, rear(l), nap}, side, M.Silicon{}), takes_one(side, l, nap, M.Silicon{}, t, g, lie, c, r4, r5, q, r6, r7))))
    case False{}:
      (+r1, +hr1) = hr
      (+r2, +hr2) = hr1
      (+a, +h1) = h
      (+b, +h2) = h1
      (+d, +h3) = h2
      (+lie, +h4) = h3
      (+awk, +h5) = h4
      (+cm, +c) = h5
      (enter_entered(M.open(low, side), l, M.Silicon{}, M.entry(side), low, t, g, Nat.mul(Nat.add(m, j), s), Nat.mul(12n, s), lie, c, entry_low(side), r1, r2),
        any_granted(M.receive(M.Belt{l, low, nap}, side, M.Silicon{})))

def yes_no(b: Bool, y: M.Yes(b), n: M.No(b)) -> Empty:
  match b:
    case True{}:
      A.true_false(n)
    case False{}:
      M.clash(y)

def is_belt(c: M.Cell) -> Bool:
  match c:
    case M.Belt{l, low, nap}:
      True{}
    case o:
      False{}

def docked_belt(now: Bool, +debt: Nat, +clock: Nat, +t: Nat, +g: Nat, +s: Nat, c: M.Cell, +m: Nat, +j: Nat, +due: Nat, +fives: Nat,
  h: Docked(now, debt, clock, t, g, s, c, m, j, due, fives)) -> M.Yes(is_belt(c)):
  match now c:
    case now M.Belt{l, low, nap}:
      {==}
    case True{} M.Smelt{a, b, d, p, u}:
      Empty.absurd(M.Yes(False{}), h)
    case False{} M.Smelt{a, b, d, p, u}:
      Empty.absurd(M.Yes(False{}), h)
    case True{} M.Still{}:
      Empty.absurd(M.Yes(False{}), h)
    case False{} M.Still{}:
      Empty.absurd(M.Yes(False{}), h)

def dock_not(+c: M.Cell, +m: Nat, +n: Nat, +j: Nat, +due: Nat, +fives: Nat, +o: Nat, +side: Bool, +q: U32, +t: Nat, +g: Nat, +s: Nat, +clock: Nat, +held: +List<Place>, +now: Bool, +debt: Nat, +w: M.Work,
  +no: M.No(is_belt(c)), +h: HoldAt(Hold{c, m, n, j, due, fives}, Dock{o, side, q, t, g, s, clock, held}, now, Nat.add(40n, debt), w)) ->
    OutWent(Dock{o, side, q, t, g, s, clock, held}, now, debt, M.offer(M.Into{o, side}, M.Silicon{}, w)):
  (+sl, +h1) = h
  (+ct, +h2) = h1
  (+hs, +hd) = h2
  Empty.absurd(OutWent(Dock{o, side, q, t, g, s, clock, held}, now, debt, M.offer(M.Into{o, side}, M.Silicon{}, w)),
    yes_no(is_belt(c), docked_belt(now, Nat.add(40n, debt), clock, t, g, s, c, m, j, due, fives, hd), no))

def dock_went(z: Hold, +o: Nat, +side: Bool, +q: U32, +t: Nat, +g: Nat, +s: Nat, +clock: Nat, +held: +List<Place>, +now: Bool, +debt: Nat, w: M.Work,
  +fit: SettleMiss(held, o), +hr: Rhythm(Beat{side, q, t, g, s}), +h: HoldAt(z, Dock{o, side, q, t, g, s, clock, held}, now, Nat.add(40n, debt), w)) ->
    OutWent(Dock{o, side, q, t, g, s, clock, held}, now, debt, M.offer(M.Into{o, side}, M.Silicon{}, w)):
  match z w:
    case Hold{M.Belt{+l, +low, +nap}, +m, +n, +j, +due, +fives} M.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      (+sl, +h1) = h
      (+at, +c1) = sl
      (+ct, +h2) = h1
      (+hs, +hd) = h2
      +w0 = {M.Work{cells, done, todo, sold, wrong, lost} : M.Work}
      +c = {M.Belt{l, low, nap} : M.Cell}
      +gr = dock_grant(now, Nat.add(40n, debt), clock, side, q, t, g, s, l, low, nap, m, j, due, fives, hr, hd)
      %Equal.sym(Maybe<&2, M.Cell>, M.look(cells, o), Some{c}, at) : OutWent(Dock{o, side, q, t, g, s, clock, held}, now, debt, M.hand(_, o, side, M.Silicon{}, w0))
      dock_stored(M.receive(c, side, M.Silicon{}), now, debt, o, side, q, t, g, s, clock, held, l, low, nap, m, n, j, due, fives, cells, done, todo, sold, wrong, lost, fit,
        first(Entered(t, g, Nat.add(Nat.mul(12n, s), before(now, m, j, s)), len(l), low, M.receive(c, side, M.Silicon{})), Granted(now, M.receive(c, side, M.Silicon{})), gr),
        second(Entered(t, g, Nat.add(Nat.mul(12n, s), before(now, m, j, s)), len(l), low, M.receive(c, side, M.Silicon{})), Granted(now, M.receive(c, side, M.Silicon{})), gr),
        (at, c1), ct, hs, hd)
    case Hold{M.Smelt{a, b, d, p, u}, m, n, j, due, fives} w:
      dock_not(M.Smelt{a, b, d, p, u}, m, n, j, due, fives, o, side, q, t, g, s, clock, held, now, debt, w, {==}, h)
    case Hold{M.Still{}, m, n, j, due, fives} w:
      dock_not(M.Still{}, m, n, j, due, fives, o, side, q, t, g, s, clock, held, now, debt, w, {==}, h)

def out_went(+e: Dock, +now: Bool, +debt: Nat, +w: M.Work, +moor: Moor(e), h: Out(e, now, Nat.add(40n, debt), w)) -> OutWent(e, now, debt, M.offer(dock_exit(e), M.Silicon{}, w)):
  match e:
    case Dock{+o, +side, +q, +t, +g, +s, +clock, +held}:
      (+fit, +hr) = moor
      (z, h1) = h
      dock_went(z, o, side, q, t, g, s, clock, held, now, debt, w, fit, hr, h1)

# ---- The smelter's visit ----

# How far a craft is: r more ticks after the coming one before it ends, d done.
type Craft is Data:
  Craft{r: Nat, d: Nat}

def CraftAt(z: Craft, +p: U32) -> Data:
  match z:
    case Craft{+r, d}:
      M.Both(Ahead(r, p), {Nat.add(d, r) == 39n : Nat})

def left(z: Craft) -> Nat:
  match z:
    case Craft{r, d}:
      r

def gone(z: Craft) -> Nat:
  match z:
    case Craft{r, d}:
      d

# A smelter's share of the debt.
def owes(+made: Nat, z: Craft) -> Nat:
  Nat.add(Nat.mul(40n, made), gone(z))

# The outlet is what the visit left: Sent if an item went, else as before.
def Unloaded(+e: Dock, +now: Bool, +debt: Nat, +w: M.Work, o: Maybe<&2, M.Sent>) -> Data:
  match o:
    case Some{M.Sent{t, v}}:
      Out(e, False{}, debt, v)
    case None{}:
      {now == False{} : Bool}

def sent_went(+e: Dock, +now: Bool, +debt: Nat, +w: M.Work, o: Maybe<&2, M.Work>, h: OutWent(e, now, debt, o)) ->
    Unloaded(e, now, debt, w, M.try(o, 0n, u => None{})):
  match o:
    case Some{v}:
      h
    case None{}:
      h

def second_none(+e: Dock, +turn: Nat, +w: M.Work, +q: {Nat.is_le(turn, 0n) == True{} : Bool}) -> {M.seek([dock_exit(e)], 0n, turn, False{}, w) == None{} : Maybe<&2, M.Sent>}:
  %Equal.sym(Bool, Nat.is_le(turn, 0n), True{}, q) : {M.try(M.due(Bool.not(Bool.xor(_, False{})), dock_exit(e), w), 0n, u => None{}) == None{} : Maybe<&2, M.Sent>}
  {==}

def first_pass(+e: Dock, +now: Bool, +debt: Nat, +turn: Nat, +w: M.Work, o: Maybe<&2, M.Work>, +q: {Nat.is_le(turn, 0n) == True{} : Bool}, h: OutWent(e, now, debt, o)) ->
    Unloaded(e, now, debt, w, M.or_early(M.try(o, 0n, u => None{}), [dock_exit(e)], turn, w)):
  match o:
    case Some{v}:
      h
    case None{}:
      %Equal.sym(Maybe<&2, M.Sent>, M.seek([dock_exit(e)], 0n, turn, False{}, w), None{}, second_none(e, turn, w, q)) : Unloaded(e, now, debt, w, _)
      h

# With a single exit, one of the two passes over the exits offers to it once.
def unload_went(b: Bool, +e: Dock, +now: Bool, +debt: Nat, +turn: Nat, +w: M.Work, +q: {Nat.is_le(turn, 0n) == b : Bool},
  h: OutWent(e, now, debt, M.offer(dock_exit(e), M.Silicon{}, w))) -> Unloaded(e, now, debt, w, M.unload([dock_exit(e)], turn, w)):
  match b:
    case True{}:
      %Equal.sym(Bool, Nat.is_le(turn, 0n), True{}, q) : Unloaded(e, now, debt, w, M.or_early(M.try(M.due(Bool.not(Bool.xor(_, True{})), dock_exit(e), w), 0n, u => None{}), [dock_exit(e)], turn, w))
      first_pass(e, now, debt, turn, w, M.offer(dock_exit(e), M.Silicon{}, w), q, h)
    case False{}:
      %Equal.sym(Bool, Nat.is_le(turn, 0n), False{}, q) : Unloaded(e, now, debt, w, M.or_early(M.try(M.due(Bool.not(Bool.xor(_, True{})), dock_exit(e), w), 0n, u => None{}), [dock_exit(e)], turn, w))
      %Equal.sym(Bool, Nat.is_le(turn, 0n), False{}, q) : Unloaded(e, now, debt, w, M.try(M.due(Bool.not(Bool.xor(_, False{})), dock_exit(e), w), 0n, u => None{}))
      sent_went(e, now, debt, w, M.offer(dock_exit(e), M.Silicon{}, w), h)

# What a smelter's visit does to its stock, its clock and the outlet.
type Turn is Data:
  Turn{z: Craft, now: Bool}

def Quiet(q: Bool, now: Bool, +m: Nat) -> Data:
  match q now:
    case True{} True{}:
      {m == 0n : Nat}
    case _ _:
      Unit

# The clock before: progress, coal, sand, ticks left.
type Mark is Data:
  Mark{p: U32, c: Nat, s: Nat, r: Nat}

def Worked(k: Mark, +p: U32, +c: Nat, +s: Nat, +r: Nat) -> Data:
  match k:
    case Mark{+p0, +c0, +s0, +r0}:
      M.Both({p == pace(M.Float{}, p0) : U32}, M.Both(Le(Nat.add(Nat.mul(40n, c0), r0), Nat.add(Nat.mul(40n, c), 1n+r)),
        Le(Nat.add(Nat.mul(40n, s0), Nat.mul(2n, r0)), Nat.add(Nat.mul(40n, s), Nat.mul(2n, 1n+r)))))

def Idled(k: Mark, +p: U32, +c: Nat, +s: Nat, +r: Nat) -> Data:
  match k:
    case Mark{+p0, +c0, +s0, +r0}:
      M.Both({p == p0 : U32}, M.Both({c == c0 : Nat}, M.Both({s == s0 : Nat}, M.Both({r == r0 : Nat}, OneOf({c0 == 0n : Nat}, Le(s0, 1n))))))

def TurnAt(y: Turn, +e: Dock, +rest: Nat, +k: Mark, +q: Bool, +c: Nat, +s: Nat, +m: Nat, +p: U32, +w: M.Work) -> Data:
  match y:
    case Turn{+z, +now}:
      M.Both(CraftAt(z, p), M.Both(Out(e, now, Nat.add(owes(m, z), rest), w), M.Both(Quiet(q, now, m), OneOf(Worked(k, p, c, s, left(z)), Idled(k, p, c, s, left(z))))))

def Baked(+e: Dock, +rest: Nat, +k: Mark, +q: Bool, r: M.Moved) -> Data:
  match r:
    case M.Moved{M.Smelt{+c, +s, +m, +p, t}, +w}:
      +Sigma<Turn, y => TurnAt(y, e, rest, k, q, c, s, m, p, w)>
    case o:
      Empty

def quiet_off(now: Bool, +m: Nat) -> Quiet(False{}, now, m):
  match now:
    case True{}:
      Unit{}
    case False{}:
      Unit{}

def off_quiet(q: Bool, +m: Nat) -> Quiet(q, False{}, m):
  match q:
    case True{}:
      Unit{}
    case False{}:
      Unit{}

# One tick further into the craft.
def onward(z: Craft) -> Craft:
  match z:
    case Craft{0n, d}:
      Craft{0n, d}
    case Craft{1n+r, d}:
      Craft{r, 1n+d}

def onward_at(z: Craft, +p: U32, +h: CraftAt(z, p), +e: M.Yes(U32.is_lt(stepped(p), M.one()))) -> CraftAt(onward(z), M.within(stepped(p))):
  match z:
    case Craft{0n, +d}:
      (+a, +b) = h
      (turn_on(0n, p, a, e), b)
    case Craft{1n+r, +d}:
      (+a, +b) = h
      +r1 = r
      (turn_on(1n+r1, p, a, e), Equal.trans(Nat, 1n+Nat.add(d, r1), Nat.add(d, 1n+r1), 39n, Equal.sym(Nat, Nat.add(d, 1n+r1), 1n+Nat.add(d, r1), A.add_succ(d, r1)), b))

def onward_owes(z: Craft, +m: Nat, +rest: Nat) -> Le(Nat.add(owes(m, onward(z)), rest), 1n+Nat.add(owes(m, z), rest)):
  match z:
    case Craft{0n, +d}:
      lin(Claim{V{0n}, Plus{K{1n}, V{0n}}}, [], [Nat.add(Nat.add(Nat.mul(40n, m), d), rest)], Unit{}, {==})
    case Craft{1n+r, +d}:
      lin(Claim{Plus{Plus{V{0n}, Plus{K{1n}, V{1n}}}, V{2n}}, Plus{K{1n}, Plus{Plus{V{0n}, V{1n}}, V{2n}}}}, [], [Nat.mul(40n, m), d, rest], Unit{}, {==})

def onward_left(z: Craft) -> Le(left(z), 1n+left(onward(z))):
  match z:
    case Craft{0n, d}:
      {==}
    case Craft{1n+r, d}:
      A.le_refl(1n+r)

def worked_on(z: Craft, +p: U32, +c: Nat, +s: Nat, +e: M.Yes(U32.is_lt(stepped(p), M.one()))) ->
    Worked(Mark{p, c, s, left(z)}, M.within(stepped(p)), c, s, left(onward(z))):
  +z0 = z
  +a = {onward_left(z0) : Le(left(z0), 1n+left(onward(z0)))}
  ((%Equal.sym(Bool, U32.is_lt(stepped(p), M.one()), True{}, e) : {M.within(stepped(p)) == M.within(M.pick(_, stepped(p), (stepped(p) - M.one() : U32))) : U32}
    {==}),
    (A.add_le_add_l(Nat.mul(40n, c), left(z0), 1n+left(onward(z0)), a),
      A.add_le_add_l(Nat.mul(40n, s), Nat.mul(2n, left(z0)), Nat.mul(2n, 1n+left(onward(z0))), A.mul_le_mul_l(2n, left(z0), 1n+left(onward(z0)), a))))

def worked_over(+p: U32, +c: Nat, +s: Nat, +r: Nat, +er: {r == 0n : Nat}, +e: M.No(U32.is_lt(stepped(p), M.one()))) ->
    Worked(Mark{p, 1n+c, 2n+s, r}, M.within((stepped(p) - M.one() : U32)), c, s, 39n):
  %Equal.sym(Nat, r, 0n, er) : Worked(Mark{p, 1n+c, 2n+s, _}, M.within((stepped(p) - M.one() : U32)), c, s, 39n)
  ((%Equal.sym(Bool, U32.is_lt(stepped(p), M.one()), False{}, e) :
      {M.within((stepped(p) - M.one() : U32)) == M.within(M.pick(_, stepped(p), (stepped(p) - M.one() : U32))) : U32}
    {==}),
    (lin(Claim{Plus{Times{40n, Plus{K{1n}, V{0n}}}, K{0n}}, Plus{Times{40n, V{0n}}, K{40n}}}, [], [c], Unit{}, {==}),
      lin(Claim{Plus{Times{40n, Plus{K{2n}, V{0n}}}, K{0n}}, Plus{Times{40n, V{0n}}, K{80n}}}, [], [s], Unit{}, {==})))

def fresh_craft() -> Craft:
  Craft{39n, 0n}

def full_gone(z: Craft, +p: U32, +h: CraftAt(z, p), +e: {left(z) == 0n : Nat}) -> {gone(z) == 39n : Nat}:
  match z:
    case Craft{+r, +d}:
      (+a, +b) = h
      Equal.trans(Nat, d, Nat.add(d, 0n), 39n, Equal.sym(Nat, Nat.add(d, 0n), d, A.add_zero(d)),
        (%e : {Nat.add(d, _) == 39n : Nat}
         b))

# The tick that ends a craft: the silicon goes out or into the buffer.
def bake_crafted(o: Maybe<&2, M.Sent>, +e: Dock, +now: Bool, +rest: Nat, +c: Nat, +s: Nat, +m: Nat, +p: U32, +r0: Nat, +t: Nat, +w: M.Work,
  +er: {r0 == 0n : Nat}, +no: M.No(U32.is_lt(stepped(p), M.one())), +ah: Ahead(39n, M.within((stepped(p) - M.one() : U32))),
  +h: Out(e, now, Nat.add(40n, Nat.add(owes(m, fresh_craft()), rest)), w), +u: Unloaded(e, now, Nat.add(owes(m, fresh_craft()), rest), w, o)) ->
    Baked(e, rest, Mark{p, 1n+c, 2n+s, r0}, False{}, M.crafted(o, c, s, m, M.within((stepped(p) - M.one() : U32)), t, w)):
  match o:
    case Some{M.Sent{t2, v}}:
      (Turn{fresh_craft(), False{}}, ((ah, {==}), (u, (Unit{}, (True{}, worked_over(p, c, s, r0, er, no))))))
    case None{}:
      (Turn{fresh_craft(), now}, ((ah, {==}), (out_less(e, now, Nat.add(40n, Nat.add(owes(m, fresh_craft()), rest)), Nat.add(owes(1n+m, fresh_craft()), rest), w,
          lin(Claim{Plus{Plus{Times{40n, Plus{K{1n}, V{0n}}}, K{0n}}, V{1n}}, Plus{K{40n}, Plus{Plus{Times{40n, V{0n}}, K{0n}}, V{1n}}}}, [], [m, rest], Unit{}, {==}), h),
        (quiet_off(now, 1n+m), (True{}, worked_over(p, c, s, r0, er, no))))))

def over_owes(+m: Nat, +d: Nat, +rest: Nat, +e: {d == 39n : Nat}) -> Le(Nat.add(40n, Nat.add(owes(m, fresh_craft()), rest)), 1n+Nat.add(Nat.add(Nat.mul(40n, m), d), rest)):
  %Equal.sym(Nat, d, 39n, e) : Le(Nat.add(40n, Nat.add(owes(m, fresh_craft()), rest)), 1n+Nat.add(Nat.add(Nat.mul(40n, m), _), rest))
  lin(Claim{Plus{K{40n}, Plus{Plus{V{0n}, K{0n}}, V{1n}}}, Plus{K{1n}, Plus{Plus{V{0n}, K{39n}}, V{1n}}}}, [], [Nat.mul(40n, m), rest], Unit{}, {==})

def ahead_of(z: Craft, +p: U32, h: CraftAt(z, p)) -> Ahead(left(z), p):
  match z:
    case Craft{r, d}:
      (a, b) = h
      a

def bake_heat(b: Bool, +p: U32, +q: {U32.is_lt(stepped(p), M.one()) == b : Bool}, +e: Dock, +moor: Moor(e), +now: Bool, +rest: Nat, +c: Nat, +s: Nat, +m: Nat, +z: Craft, +t: Nat, +w: M.Work,
  +cz: CraftAt(z, p), +h: Out(e, now, 1n+Nat.add(owes(m, z), rest), w)) ->
    Baked(e, rest, Mark{p, 1n+c, 2n+s, left(z)}, False{}, M.heat(b, c, s, m, stepped(p), M.one(), t, [dock_exit(e)], w)):
  match b:
    case True{}:
      (Turn{onward(z), now}, (onward_at(z, p, cz, q), (out_less(e, now, 1n+Nat.add(owes(m, z), rest), Nat.add(owes(m, onward(z)), rest), w, onward_owes(z, m, rest), h),
        (quiet_off(now, m), (True{}, worked_on(z, p, 1n+c, 2n+s, q))))))
    case False{}:
      +over = {turn_over(left(z), p, ahead_of(z, p, cz), q) : M.Both({left(z) == 0n : Nat}, Ahead(39n, M.within((stepped(p) - M.one() : U32))))}
      +er = {first({left(z) == 0n : Nat}, Ahead(39n, M.within((stepped(p) - M.one() : U32))), over) : {left(z) == 0n : Nat}}
      +debt = {Nat.add(owes(m, fresh_craft()), rest) : Nat}
      +h2 = {out_less(e, now, 1n+Nat.add(owes(m, z), rest), Nat.add(40n, debt), w, over_owes(m, gone(z), rest, full_gone(z, p, cz, er)), h) : Out(e, now, Nat.add(40n, debt), w)}
      bake_crafted(M.unload([dock_exit(e)], t, w), e, now, rest, c, s, m, p, left(z), t, w, er, q,
        second({left(z) == 0n : Nat}, Ahead(39n, M.within((stepped(p) - M.one() : U32))), over), h2,
        unload_went(Nat.is_le(t, 0n), e, now, debt, t, w, {==}, out_went(e, now, debt, w, moor, h2)))

def idle_bake(+e: Dock, +now: Bool, +rest: Nat, +c: Nat, +s: Nat, +m: Nat, +p: U32, +z: Craft, +t: Nat, +w: M.Work, +cz: CraftAt(z, p),
  +h: Out(e, now, 1n+Nat.add(owes(m, z), rest), w), +why: OneOf({c == 0n : Nat}, Le(s, 1n))) ->
    Baked(e, rest, Mark{p, c, s, left(z)}, False{}, M.Moved{M.Smelt{c, s, m, p, t}, w}):
  (Turn{z, now}, (cz, (out_less(e, now, 1n+Nat.add(owes(m, z), rest), Nat.add(owes(m, z), rest), w, A.le_succ(Nat.add(owes(m, z), rest)), h),
    (quiet_off(now, m), (False{}, ({==}, ({==}, ({==}, ({==}, why)))))))))

# The tick's craft, for a powered smelter whose buffer has room.
def bake_cook(c: Nat, s: Nat, +e: Dock, +moor: Moor(e), +now: Bool, +rest: Nat, +m: Nat, +p: U32, +z: Craft, +t: Nat, +w: M.Work,
  +cz: CraftAt(z, p), +h: Out(e, now, 1n+Nat.add(owes(m, z), rest), w)) ->
    Baked(e, rest, Mark{p, c, s, left(z)}, False{}, M.cook(True{}, c, s, m, p, t, 13421773, M.one(), [dock_exit(e)], w)):
  match c s:
    case 1n++c0 2n++s0:
      bake_heat(U32.is_lt(stepped(p), M.one()), p, {==}, e, moor, now, rest, c0, s0, m, z, t, w, cz, h)
    case 0n +s0:
      idle_bake(e, now, rest, 0n, s0, m, p, z, t, w, cz, h, (True{}, {==}))
    case 1n++c0 0n:
      idle_bake(e, now, rest, 1n+c0, 0n, m, p, z, t, w, cz, h, (False{}, {==}))
    case 1n++c0 1n:
      idle_bake(e, now, rest, 1n+c0, 1n, m, p, z, t, w, cz, h, (False{}, {==}))

# ---- Emptying the buffer, every fifth tick ----

# Only a tick in which buffers empty can be the one with nothing to go.
def now_fires(z: Hold, +o: Nat, +side: Bool, +q: U32, +t: Nat, +g: Nat, +s: Nat, +clock: Nat, +held: +List<Place>, +debt: Nat, +w: M.Work,
  +h: HoldAt(z, Dock{o, side, q, t, g, s, clock, held}, True{}, debt, w)) -> {clock == 0n : Nat}:
  match z:
    case Hold{M.Belt{+l, +low, +nap}, +m, +n, +j, +due, +fives}:
      (+a, +h1) = h
      (+b, +h2) = h1
      (+c, +h3) = h2
      (+d, +h4) = h3
      d
    case Hold{M.Smelt{a, b, d, p, u}, +m, +n, +j, +due, +fives}:
      (+a1, +h1) = h
      (+b1, +h2) = h1
      (+c, +h3) = h2
      Empty.absurd({clock == 0n : Nat}, h3)
    case Hold{M.Still{}, +m, +n, +j, +due, +fives}:
      (+a, +h1) = h
      (+b, +h2) = h1
      (+c, +h3) = h2
      Empty.absurd({clock == 0n : Nat}, h3)

def dock_clock(e: Dock) -> Nat:
  match e:
    case Dock{o, side, q, t, g, s, clock, held}:
      clock

def fires(e: Dock, +debt: Nat, +w: M.Work, h: Out(e, True{}, debt, w)) -> {dock_clock(e) == 0n : Nat}:
  match e:
    case Dock{+o, +side, +q, +t, +g, +s, +clock, +held}:
      (z, h1) = h
      now_fires(z, o, side, q, t, g, s, clock, held, debt, w, h1)

def zero_not(x: Nat, e: {x == 0n : Nat}, f: M.No(Nat.is_eq(x, 0n))) -> Empty:
  match x:
    case 0n:
      A.true_false(f)
    case 1n+y:
      A.succ_zero(y, e)

def no_fire(+e: Dock, +debt: Nat, +w: M.Work, +h: Out(e, True{}, debt, w), +f: M.No(Nat.is_eq(dock_clock(e), 0n))) -> Empty:
  zero_not(dock_clock(e), fires(e, debt, w, h), f)

def quiet_zero(now: Bool) -> Quiet(True{}, now, 0n):
  match now:
    case True{}:
      {==}
    case False{}:
      Unit{}

def dry_quiet(now: Bool, +e: Dock, +debt: Nat, +w: M.Work, +m: Nat, +h: Out(e, now, debt, w), +f: M.No(Nat.is_eq(dock_clock(e), 0n))) -> Quiet(True{}, now, m):
  match now:
    case True{}:
      Empty.absurd({m == 0n : Nat}, no_fire(e, debt, w, h, f))
    case False{}:
      Unit{}

def owes_one(+m: Nat, +d: Nat, +rest: Nat) -> Le(Nat.add(40n, Nat.add(Nat.add(Nat.mul(40n, m), d), rest)), Nat.add(Nat.add(Nat.mul(40n, 1n+m), d), rest)):
  lin(Claim{Plus{K{40n}, Plus{Plus{Times{40n, V{0n}}, V{1n}}, V{2n}}}, Plus{Plus{Times{40n, Plus{K{1n}, V{0n}}}, V{1n}}, V{2n}}}, [], [m, d, rest], Unit{}, {==})

def dump_sent(o: Maybe<&2, M.Sent>, +e: Dock, +rest: Nat, +k: Mark, +z: Craft, +now: Bool, +c: Nat, +s: Nat, +m: Nat, +p: U32, +t: Nat, +w: M.Work,
  +cz: CraftAt(z, p), +h: Out(e, now, Nat.add(owes(1n+m, z), rest), w), +mv: OneOf(Worked(k, p, c, s, left(z)), Idled(k, p, c, s, left(z))),
  +u: Unloaded(e, now, Nat.add(owes(m, z), rest), w, o)) -> Baked(e, rest, k, True{}, M.dumped(o, c, s, m, p, t, w)):
  match o:
    case Some{M.Sent{t2, v}}:
      (Turn{z, False{}}, (cz, (u, (Unit{}, mv))))
    case None{}:
      (Turn{z, now}, (cz, (h, ((%Equal.sym(Bool, now, False{}, u) : Quiet(True{}, _, 1n+m)
        Unit{}), mv))))

def dump_at(y: Turn, +e: Dock, +moor: Moor(e), +rest: Nat, +k: Mark, +c: Nat, +s: Nat, m: Nat, +p: U32, +t: Nat, +w: M.Work, +h: TurnAt(y, e, rest, k, False{}, c, s, m, p, w)) ->
    Baked(e, rest, k, True{}, M.dump(True{}, [dock_exit(e)], M.Moved{M.Smelt{c, s, m, p, t}, w})):
  match y m:
    case Turn{+z, +now} 0n:
      (+cz, +h1) = h
      (+ho, +h2) = h1
      (+qu, +mv) = h2
      (Turn{z, now}, (cz, (ho, (quiet_zero(now), mv))))
    case Turn{+z, +now} 1n++m1:
      (+cz, +h1) = h
      (+ho, +h2) = h1
      (+qu, +mv) = h2
      +debt = {Nat.add(owes(m1, z), rest) : Nat}
      dump_sent(M.unload([dock_exit(e)], t, w), e, rest, k, z, now, c, s, m1, p, t, w, cz, ho, mv,
        unload_went(Nat.is_le(t, 0n), e, now, debt, t, w, {==}, out_went(e, now, debt, w, moor,
          out_less(e, now, Nat.add(owes(1n+m1, z), rest), Nat.add(40n, debt), w, owes_one(m1, gone(z), rest), ho))))

def hold_at(y: Turn, +e: Dock, +rest: Nat, +k: Mark, +c: Nat, +s: Nat, +m: Nat, +p: U32, +w: M.Work, +f: M.No(Nat.is_eq(dock_clock(e), 0n)),
  +h: TurnAt(y, e, rest, k, False{}, c, s, m, p, w)) -> TurnAt(y, e, rest, k, True{}, c, s, m, p, w):
  match y:
    case Turn{+z, +now}:
      (+cz, +h1) = h
      (+ho, +h2) = h1
      (+qu, +mv) = h2
      (cz, (ho, (dry_quiet(now, e, Nat.add(owes(m, z), rest), w, m, ho, f), mv)))

def bake_dump(b: Bool, +e: Dock, +moor: Moor(e), +rest: Nat, +k: Mark, r: M.Moved, +q: {Nat.is_eq(dock_clock(e), 0n) == b : Bool}, h: Baked(e, rest, k, False{}, r)) ->
    Baked(e, rest, k, True{}, M.dump(b, [dock_exit(e)], r)):
  match b r:
    case True{} M.Moved{M.Smelt{+c, +s, m, +p, +t}, +w}:
      (y, h1) = h
      dump_at(y, e, moor, rest, k, c, s, m, p, t, w, h1)
    case False{} M.Moved{M.Smelt{+c, +s, +m, +p, +t}, +w}:
      (+y, h1) = h
      (y, hold_at(y, e, rest, k, c, s, m, p, w, q, h1))
    case b M.Moved{M.Belt{l, low, nap}, w}:
      Empty.absurd(Baked(e, rest, k, True{}, M.dump(b, [dock_exit(e)], M.Moved{M.Belt{l, low, nap}, w})), h)
    case b M.Moved{M.Still{}, w}:
      Empty.absurd(Baked(e, rest, k, True{}, M.dump(b, [dock_exit(e)], M.Moved{M.Still{}, w})), h)

# A buffer never fills: debt is at most 200.
def few(+m: Nat, +d: Nat, +rest: Nat, +h: Le(1n+Nat.add(Nat.add(Nat.mul(40n, m), d), rest), 200n), b: Bool, +q: {Nat.is_lt(m, 10n) == b : Bool}) -> M.Yes(b):
  match b:
    case True{}:
      {==}
    case False{}:
      +ge = {A.le_of_lt_false(m, 10n, q) : Le(10n, m)}
      Empty.absurd(M.Yes(False{}), M.clash({lin(Claim{K{1n}, K{0n}}, [Claim{Plus{K{1n}, Plus{Plus{Times{40n, V{0n}}, V{1n}}, V{2n}}}, K{200n}}, Claim{Times{40n, K{10n}}, Times{40n, V{0n}}}],
        [m, d, rest], (h, (A.mul_le_mul_l(40n, 10n, m, ge), Unit{})), {==}) : Le(1n, 0n)}))

def docked_top(now: Bool, +debt: Nat, +clock: Nat, +t: Nat, +g: Nat, +s: Nat, c: M.Cell, +m: Nat, +j: Nat, +due: Nat, +fives: Nat, +h: Docked(now, debt, clock, t, g, s, c, m, j, due, fives)) -> Le(debt, 200n):
  match now c:
    case True{} M.Belt{l, low, nap}:
      (+a, +h1) = h
      (+b, +h2) = h1
      b
    case False{} M.Belt{l, low, nap}:
      (+a, +h1) = h
      (+b, +h2) = h1
      (+c0, +h3) = h2
      lin(Claim{V{0n}, K{200n}}, [Claim{Plus{V{0n}, V{1n}}, K{200n}}], [debt, Nat.mul(2n, due)], (c0, Unit{}), {==})
    case now M.Smelt{a, b, d, p, u}:
      Empty.absurd(Le(debt, 200n), M.clash(docked_belt(now, debt, clock, t, g, s, M.Smelt{a, b, d, p, u}, m, j, due, fives, h)))
    case now M.Still{}:
      Empty.absurd(Le(debt, 200n), M.clash(docked_belt(now, debt, clock, t, g, s, M.Still{}, m, j, due, fives, h)))

def hold_top(z: Hold, +o: Nat, +side: Bool, +q: U32, +t: Nat, +g: Nat, +s: Nat, +clock: Nat, +held: +List<Place>, +now: Bool, +debt: Nat, +w: M.Work,
  +h: HoldAt(z, Dock{o, side, q, t, g, s, clock, held}, now, debt, w)) -> Le(debt, 200n):
  match z:
    case Hold{+c, +m, +n, +j, +due, +fives}:
      (+a, +h1) = h
      (+b, +h2) = h1
      (+d, +h3) = h2
      docked_top(now, debt, clock, t, g, s, c, m, j, due, fives, h3)

def out_top(e: Dock, +now: Bool, +debt: Nat, +w: M.Work, h: Out(e, now, debt, w)) -> Le(debt, 200n):
  match e:
    case Dock{+o, +side, +q, +t, +g, +s, +clock, +held}:
      (z, h1) = h
      hold_top(z, o, side, q, t, g, s, clock, held, now, debt, w, h1)

# The whole visit.
def oven_visit(+e: Dock, +moor: Moor(e), +now: Bool, +rest: Nat, +c: Nat, +s: Nat, +m: Nat, +p: U32, +z: Craft, +t: Nat, +w: M.Work,
  +cz: CraftAt(z, p), +h: Out(e, now, 1n+Nat.add(owes(m, z), rest), w)) ->
    Baked(e, rest, Mark{p, c, s, left(z)}, True{},
      M.update(Some{M.Oven{True{}, 13421773, M.one(), [dock_exit(e)]}}, M.Smelt{c, s, m, p, t}, Nat.is_eq(dock_clock(e), 0n), w)):
  +ok = {few(m, gone(z), rest, out_top(e, now, 1n+Nat.add(owes(m, z), rest), w, h), Nat.is_lt(m, 10n), {==}) : M.Yes(Nat.is_lt(m, 10n))}
  %Equal.sym(Bool, Nat.is_lt(m, 10n), True{}, ok) : Baked(e, rest, Mark{p, c, s, left(z)}, True{}, M.dump(Nat.is_eq(dock_clock(e), 0n), [dock_exit(e)],
    M.cook(True{} && _, c, s, m, p, t, 13421773, M.one(), [dock_exit(e)], w)))
  bake_dump(Nat.is_eq(dock_clock(e), 0n), e, moor, rest, Mark{p, c, s, left(z)}, M.cook(True{}, c, s, m, p, t, 13421773, M.one(), [dock_exit(e)], w), {==},
    bake_cook(c, s, e, moor, now, rest, m, p, z, t, w, cz, h))
