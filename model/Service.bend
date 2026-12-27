import Base
import ../Inventory.bend as I
import ./Arith.bend as A
import ./Rate.bend as R
import ./Cycle.bend as C
import ./Repeat.bend as Rep

# Whether n copies of a finite deterministic machine serve a request: silicon
# at the wanted rate, coal and sand within budget, decided exactly.

# Copies
# ------

# n machines in the same state, stepped side by side without interacting.
def copies(-S: Data, n: Nat, +s: S) -> +List<S>:
  match n:
    case 0n:
      Nil{}
    case 1n+p:
      s <> copies(S, p, s)

def advance(~S: Data, ~step: S -> S, xs: +List<S>) -> +List<S>:
  match xs:
    case Nil{}:
      Nil{}
    case Con{x, t}:
      step(x) <> advance(~S, ~step, t)

# One tick's count, summed over the machines.
def total(~S: Data, ~out: S -> Nat, xs: +List<S>) -> Nat:
  match xs:
    case Nil{}:
      0n
    case Con{x, t}:
      Nat.add(out(x), total(~S, ~out, t))

def fleet_made(~S: Data, ~step: S -> S, ~out: S -> Nat, t: Nat, xs: +List<S>) -> Nat:
  C.made(~+List<S>, ~(xs => advance(~S, ~step, xs)), ~(xs => total(~S, ~out, xs)), t, xs)

# The specification
# -----------------

# The n copies together deliver at least r items per tick, up to one constant
# for all horizons.
def delivers(~S: Data, ~step: S -> S, ~out: S -> Nat, +r: R.Rate, s: S, n: Nat) -> Type:
  C.sustained(~+List<S>, ~(xs => advance(~S, ~step, xs)), ~(xs => total(~S, ~out, xs)),
    R.num(r), R.den(r), copies(S, n, s))

# The n copies together take at most r items per tick, up to a constant.
def draws(~S: Data, ~step: S -> S, ~out: S -> Nat, +r: R.Rate, s: S, n: Nat) -> Type:
  C.bounded(~+List<S>, ~(xs => advance(~S, ~step, xs)), ~(xs => total(~S, ~out, xs)),
    R.num(r), R.den(r), copies(S, n, s))

# What the constant means. A finite machine ends in a loop, so it only forgives
# the time before the loop and the unevenness within it: serves holds exactly
# when the loop's average meets the rate, and no shortfall per loop, however
# small, is forgiven.
# - It can pass what a player would call failing: nothing limits how long the
#   warm-up is or how bursty the loop is. Both are finite and known (Repeat
#   returns them), so a caller that cares should bound them separately.
# - It can fail what a player would call working: a rate short by less than
#   the game's display rounds away. That is intended.
# - For a budget, the constant is stock taken early, which stays in the machine.
#   This is the right reading only if the machine's own step already limits
#   its feed to the supply. A machine that may pull freely could pass by
#   relying on bursts that a real 1.5 coal/s belt can't give it. Likewise,
#   copies are fed independently here: how a shared belt splits is not modeled.
def serves(~S: Data, ~step: S -> S, ~silicon: S -> Nat, ~coal: S -> Nat, ~sand: S -> Nat,
  q: R.Request, +s: S, +n: Nat) -> Type:
  match q:
    case R.Request{wanted, coal_in, sand_in}:
      delivers(~S, ~step, ~silicon, R.per_tick(wanted), s, n) &
      (draws(~S, ~step, ~coal, R.per_tick(coal_in), s, n) &
       draws(~S, ~step, ~sand, R.per_tick(sand_in), s, n))

# One copy stands for all
# -----------------------

def advance_copies(~S: Data, ~step: S -> S, n: Nat, +s: S) ->
    {advance(~S, ~step, copies(S, n, s)) == copies(S, n, step(s)) : +List<S>}:
  match n:
    case 0n:
      {==}
    case 1n+p:
      Equal.cong(+List<S>, +List<S>, t => Con{step(s), t}, advance(~S, ~step, copies(S, p, s)),
        copies(S, p, step(s)), advance_copies(~S, ~step, p, s))

def total_copies(~S: Data, ~out: S -> Nat, n: Nat, +s: S) ->
    {total(~S, ~out, copies(S, n, s)) == Nat.mul(n, out(s)) : Nat}:
  match n:
    case 0n:
      {==}
    case 1n+p:
      Equal.cong(Nat, Nat, t => Nat.add(out(s), t), total(~S, ~out, copies(S, p, s)),
        Nat.mul(p, out(s)), total_copies(~S, ~out, p, s))

# n copies make exactly n times what one makes, at every horizon.
law copies_made:
  for ~S: Data
  for ~step: S -> S
  for ~out: S -> Nat
  for t: Nat
  for +n: Nat
  for +s: S
  {fleet_made(~S, ~step, ~out, t, copies(S, n, s)) == Nat.mul(n, C.made(~S, ~step, ~out, t, s)) : Nat}

def copies_made(S, step, out, t, n, s):
  match t:
    case 0n:
      Equal.sym(Nat, Nat.mul(n, 0n), 0n, A.mul_zero(n))
    case 1n++p:
      %Equal.sym(Nat, Nat.mul(n, Nat.add(out(s), C.made(~S, ~step, ~out, p, step(s)))),
        Nat.add(Nat.mul(n, out(s)), Nat.mul(n, C.made(~S, ~step, ~out, p, step(s)))),
        A.mul_add(n, out(s), C.made(~S, ~step, ~out, p, step(s)))) :
        {Nat.add(total(~S, ~out, copies(S, n, s)),
          fleet_made(~S, ~step, ~out, p, advance(~S, ~step, copies(S, n, s)))) == _ : Nat}
      %Equal.sym(Nat, total(~S, ~out, copies(S, n, s)), Nat.mul(n, out(s)), total_copies(~S, ~out, n, s)) :
        {Nat.add(_, fleet_made(~S, ~step, ~out, p, advance(~S, ~step, copies(S, n, s)))) ==
          Nat.add(Nat.mul(n, out(s)), Nat.mul(n, C.made(~S, ~step, ~out, p, step(s)))) : Nat}
      %Equal.sym(+List<S>, advance(~S, ~step, copies(S, n, s)), copies(S, n, step(s)),
        advance_copies(~S, ~step, n, s)) :
        {Nat.add(Nat.mul(n, out(s)), fleet_made(~S, ~step, ~out, p, _)) ==
          Nat.add(Nat.mul(n, out(s)), Nat.mul(n, C.made(~S, ~step, ~out, p, step(s)))) : Nat}
      Equal.cong(Nat, Nat, x => Nat.add(Nat.mul(n, out(s)), x),
        fleet_made(~S, ~step, ~out, p, copies(S, n, step(s))),
        Nat.mul(n, C.made(~S, ~step, ~out, p, step(s))), copies_made(~S, ~step, ~out, p, n, step(s)))

# So a rate for n copies is a rate for one, with n in the denominator.
def weigh(~S: Data, ~step: S -> S, ~out: S -> Nat, +den: Nat, +n: Nat, +t: Nat, +s: S) ->
    {Nat.mul(Nat.mul(den, n), C.made(~S, ~step, ~out, t, s)) ==
     Nat.mul(den, fleet_made(~S, ~step, ~out, t, copies(S, n, s))) : Nat}:
  %Equal.sym(Nat, fleet_made(~S, ~step, ~out, t, copies(S, n, s)),
    Nat.mul(n, C.made(~S, ~step, ~out, t, s)), copies_made(~S, ~step, ~out, t, n, s)) :
    {Nat.mul(Nat.mul(den, n), C.made(~S, ~step, ~out, t, s)) == Nat.mul(den, _) : Nat}
  A.mul_assoc(den, n, C.made(~S, ~step, ~out, t, s))

def one_delivers(~S: Data, ~step: S -> S, ~out: S -> Nat, +r: R.Rate, +s: S, +n: Nat,
  claim: delivers(~S, ~step, ~out, r, s, n)) ->
    C.sustained(~S, ~step, ~out, R.num(r), Nat.mul(R.den(r), n), s):
  (+c, all) = claim
  (c, +t => (%Equal.sym(Nat, Nat.mul(Nat.mul(R.den(r), n), C.made(~S, ~step, ~out, t, s)),
      Nat.mul(R.den(r), fleet_made(~S, ~step, ~out, t, copies(S, n, s))),
      weigh(~S, ~step, ~out, R.den(r), n, t, s)) :
      I.covers(Nat.mul(R.num(r), t), Nat.add(_, c))
    all(t)))

def one_draws(~S: Data, ~step: S -> S, ~out: S -> Nat, +r: R.Rate, +s: S, +n: Nat,
  claim: draws(~S, ~step, ~out, r, s, n)) ->
    C.bounded(~S, ~step, ~out, R.num(r), Nat.mul(R.den(r), n), s):
  (+c, all) = claim
  (c, +t => (%Equal.sym(Nat, Nat.mul(Nat.mul(R.den(r), n), C.made(~S, ~step, ~out, t, s)),
      Nat.mul(R.den(r), fleet_made(~S, ~step, ~out, t, copies(S, n, s))),
      weigh(~S, ~step, ~out, R.den(r), n, t, s)) :
      I.covers(_, Nat.add(Nat.mul(R.num(r), t), c))
    all(t)))

# Requests
# --------

# d x <= d y + z gives x <= y + z, for d = 1 + e.
def shrink(+e: Nat, +x: Nat, +y: Nat, +z: Nat,
  h: R.NatLe(Nat.mul(1n+e, x), Nat.add(Nat.mul(1n+e, y), z))) -> R.NatLe(x, Nat.add(y, z)):
  R.le_mul_cancel(x, Nat.add(y, z), e,
    R.le_cast(Nat.mul(1n+e, x), Nat.mul(x, 1n+e), Nat.mul(1n+e, Nat.add(y, z)),
      Nat.mul(Nat.add(y, z), 1n+e), A.mul_comm(1n+e, x), A.mul_comm(1n+e, Nat.add(y, z)),
      R.le_trans(Nat.mul(1n+e, x), Nat.add(Nat.mul(1n+e, y), z), Nat.mul(1n+e, Nat.add(y, z)), h,
        (%Equal.sym(Nat, Nat.mul(1n+e, Nat.add(y, z)), Nat.add(Nat.mul(1n+e, y), Nat.mul(1n+e, z)),
          A.mul_add(1n+e, y, z)) : R.NatLe(Nat.add(Nat.mul(1n+e, y), z), _)
         R.le_add_left(Nat.mul(1n+e, y), z, Nat.mul(1n+e, z), A.le_add_r(z, Nat.mul(e, z)))))))

# k a <= k (b + c), regrouped.
def widen(+k: Nat, +a: Nat, +b: Nat, +c: Nat, h: I.covers(a, Nat.add(b, c))) ->
    R.NatLe(Nat.mul(k, a), Nat.add(Nat.mul(k, b), Nat.mul(k, c))):
  %A.mul_add(k, b, c) : R.NatLe(Nat.mul(k, a), _)
  R.le_mul_left(k, a, Nat.add(b, c), A.le_of_covers(a, Nat.add(b, c), h))

# From m/f <= n/d (d = 1 + e): n t <= d x + c gives m t <= f x + f c.
def lower_rate(+n: Nat, +e: Nat, +m: Nat, +f: Nat, +t: Nat, +x: Nat, +c: Nat,
  +le: R.NatLe(Nat.mul(m, 1n+e), Nat.mul(n, f)),
  h: I.covers(Nat.mul(n, t), Nat.add(Nat.mul(1n+e, x), c))) ->
    I.covers(Nat.mul(m, t), Nat.add(Nat.mul(f, x), Nat.mul(f, c))):
  A.covers_of_le(Nat.mul(m, t), Nat.add(Nat.mul(f, x), Nat.mul(f, c)),
    shrink(e, Nat.mul(m, t), Nat.mul(f, x), Nat.mul(f, c),
      (%R.mul_left(f, 1n+e, x) : R.NatLe(Nat.mul(1n+e, Nat.mul(m, t)), Nat.add(_, Nat.mul(f, c)))
       R.le_trans(Nat.mul(1n+e, Nat.mul(m, t)), Nat.mul(f, Nat.mul(n, t)),
         Nat.add(Nat.mul(f, Nat.mul(1n+e, x)), Nat.mul(f, c)),
         R.le_cast(Nat.mul(Nat.mul(m, 1n+e), t), Nat.mul(1n+e, Nat.mul(m, t)),
           Nat.mul(Nat.mul(n, f), t), Nat.mul(f, Nat.mul(n, t)),
           Equal.trans(Nat, Nat.mul(Nat.mul(m, 1n+e), t), Nat.mul(m, Nat.mul(1n+e, t)),
             Nat.mul(1n+e, Nat.mul(m, t)), A.mul_assoc(m, 1n+e, t), R.mul_left(m, 1n+e, t)),
           Equal.trans(Nat, Nat.mul(Nat.mul(n, f), t), Nat.mul(n, Nat.mul(f, t)),
             Nat.mul(f, Nat.mul(n, t)), A.mul_assoc(n, f, t), R.mul_left(n, f, t)),
           R.le_mul_right(t, Nat.mul(m, 1n+e), Nat.mul(n, f), le)),
         widen(f, Nat.mul(n, t), Nat.mul(1n+e, x), c, h)))))

# From n/d <= m/f (d = 1 + e): d x <= n t + c gives f x <= m t + f c.
def higher_rate(+n: Nat, +e: Nat, +m: Nat, +f: Nat, +t: Nat, +x: Nat, +c: Nat,
  +le: R.NatLe(Nat.mul(n, f), Nat.mul(m, 1n+e)),
  h: I.covers(Nat.mul(1n+e, x), Nat.add(Nat.mul(n, t), c))) ->
    I.covers(Nat.mul(f, x), Nat.add(Nat.mul(m, t), Nat.mul(f, c))):
  A.covers_of_le(Nat.mul(f, x), Nat.add(Nat.mul(m, t), Nat.mul(f, c)),
    shrink(e, Nat.mul(f, x), Nat.mul(m, t), Nat.mul(f, c),
      (%R.mul_left(f, 1n+e, x) : R.NatLe(_, Nat.add(Nat.mul(1n+e, Nat.mul(m, t)), Nat.mul(f, c)))
       R.le_trans(Nat.mul(f, Nat.mul(1n+e, x)), Nat.add(Nat.mul(f, Nat.mul(n, t)), Nat.mul(f, c)),
         Nat.add(Nat.mul(1n+e, Nat.mul(m, t)), Nat.mul(f, c)),
         widen(f, Nat.mul(1n+e, x), Nat.mul(n, t), c, h),
         R.le_add_right(Nat.mul(f, c), Nat.mul(f, Nat.mul(n, t)), Nat.mul(1n+e, Nat.mul(m, t)),
           R.le_cast(Nat.mul(Nat.mul(n, f), t), Nat.mul(f, Nat.mul(n, t)),
             Nat.mul(Nat.mul(m, 1n+e), t), Nat.mul(1n+e, Nat.mul(m, t)),
             Equal.trans(Nat, Nat.mul(Nat.mul(n, f), t), Nat.mul(n, Nat.mul(f, t)),
               Nat.mul(f, Nat.mul(n, t)), A.mul_assoc(n, f, t), R.mul_left(n, f, t)),
             Equal.trans(Nat, Nat.mul(Nat.mul(m, 1n+e), t), Nat.mul(m, Nat.mul(1n+e, t)),
               Nat.mul(1n+e, Nat.mul(m, t)), A.mul_assoc(m, 1n+e, t), R.mul_left(m, 1n+e, t)),
             R.le_mul_right(t, Nat.mul(n, f), Nat.mul(m, 1n+e), le)))))))

def delivers_less(~S: Data, ~step: S -> S, ~out: S -> Nat, r: R.Rate, r2: R.Rate, +s: S, +n: Nat,
  +le: R.Le(r2, r), claim: delivers(~S, ~step, ~out, r, s, n)) -> delivers(~S, ~step, ~out, r2, s, n):
  match r r2:
    case R.Rate{+a, +e} R.Rate{+b, +f}:
      (+c, all) = claim
      (Nat.mul(1n+f, c), +t => lower_rate(a, e, b, 1n+f, t,
        fleet_made(~S, ~step, ~out, t, copies(S, n, s)), c, le, all(t)))

def draws_more(~S: Data, ~step: S -> S, ~out: S -> Nat, r: R.Rate, r2: R.Rate, +s: S, +n: Nat,
  +le: R.Le(r, r2), claim: draws(~S, ~step, ~out, r, s, n)) -> draws(~S, ~step, ~out, r2, s, n):
  match r r2:
    case R.Rate{+a, +e} R.Rate{+b, +f}:
      (+c, all) = claim
      (Nat.mul(1n+f, c), +t => higher_rate(a, e, b, 1n+f, t,
        fleet_made(~S, ~step, ~out, t, copies(S, n, s)), c, le, all(t)))

# Both sides scale by 60.
def per_tick_mono(a: R.Rate, b: R.Rate, le: R.Le(a, b)) -> R.Le(R.per_tick(a), R.per_tick(b)):
  match a b:
    case R.Rate{+n, +p} R.Rate{+m, +q}:
      R.le_cast(Nat.mul(60n, Nat.mul(n, 1n+q)), Nat.mul(n, Nat.mul(60n, 1n+q)),
        Nat.mul(60n, Nat.mul(m, 1n+p)), Nat.mul(m, Nat.mul(60n, 1n+p)),
        R.mul_left(60n, n, 1n+q), R.mul_left(60n, m, 1n+p),
        R.le_mul_left(60n, Nat.mul(n, 1n+q), Nat.mul(m, 1n+p), le))

# b wants no more than a and has at least a's budgets.
def Easier(a: R.Request, b: R.Request) -> Type:
  match a b:
    case R.Request{w, c, d} R.Request{w2, c2, d2}:
      R.Le(w2, w) & (R.Le(c, c2) & R.Le(d, d2))

# A pair of equalities, spelled so that it can be copied.
def Same(a: R.Request, b: R.Request) -> Data:
  match a b:
    case R.Request{w, c, d} R.Request{w2, c2, d2}:
      +Sigma<R.Eq(w, w2), _ => +Sigma<R.Eq(c, c2), _ => R.Eq(d, d2)>>

law serves_easier:
  for ~S: Data
  for ~step: S -> S
  for ~silicon: S -> Nat
  for ~coal: S -> Nat
  for ~sand: S -> Nat
  for a: R.Request
  for b: R.Request
  for +s: S
  for +n: Nat
  for easier: Easier(a, b)
  for claim: serves(~S, ~step, ~silicon, ~coal, ~sand, a, s, n)
  serves(~S, ~step, ~silicon, ~coal, ~sand, b, s, n)

def serves_easier(S, step, silicon, coal, sand, a, b, s, n, easier, claim):
  match a b:
    case R.Request{+w, +c, +d} R.Request{+w2, +c2, +d2}:
      (lw, rest) = easier
      (lc, ld) = rest
      (made, taken) = claim
      (coal_ok, sand_ok) = taken
      (delivers_less(~S, ~step, ~silicon, R.per_tick(w), R.per_tick(w2), s, n,
         per_tick_mono(w2, w, lw), made),
       (draws_more(~S, ~step, ~coal, R.per_tick(c), R.per_tick(c2), s, n,
          per_tick_mono(c, c2, lc), coal_ok),
        draws_more(~S, ~step, ~sand, R.per_tick(d), R.per_tick(d2), s, n,
          per_tick_mono(d, d2, ld), sand_ok)))

def same_easier(a: R.Request, b: R.Request, same: Same(a, b)) -> Easier(a, b):
  match a b:
    case R.Request{+w, +c, +d} R.Request{+w2, +c2, +d2}:
      (ew, rest) = same
      (ec, ed) = rest
      (R.eq_le(w2, w, R.eq_sym(w, w2, ew)), (R.eq_le(c, c2, ec), R.eq_le(d, d2, ed)))

def same_sym(a: R.Request, b: R.Request, same: Same(a, b)) -> Same(b, a):
  match a b:
    case R.Request{+w, +c, +d} R.Request{+w2, +c2, +d2}:
      (ew, rest) = same
      (ec, ed) = rest
      (R.eq_sym(w, w2, ew), (R.eq_sym(c, c2, ec), R.eq_sym(d, d2, ed)))

# Equal rates, however written, are the same request.
law serves_same:
  for ~S: Data
  for ~step: S -> S
  for ~silicon: S -> Nat
  for ~coal: S -> Nat
  for ~sand: S -> Nat
  for +a: R.Request
  for +b: R.Request
  for +s: S
  for +n: Nat
  for same: Same(a, b)
  for claim: serves(~S, ~step, ~silicon, ~coal, ~sand, a, s, n)
  serves(~S, ~step, ~silicon, ~coal, ~sand, b, s, n)

def serves_same(S, step, silicon, coal, sand, a, b, s, n, same, claim):
  serves_easier(~S, ~step, ~silicon, ~coal, ~sand, a, b, s, n, same_easier(a, b, same), claim)

def verdict(-P: Type, d: P | (P -> Empty)) -> Bool:
  match d:
    case Inl{yes}:
      True{}
    case Inr{no}:
      False{}

def agree(-P: Type, -Q: Type, d: P | (P -> Empty), e: Q | (Q -> Empty), to: P -> Q, from: Q -> P) ->
    {verdict(P, d) == verdict(Q, e) : Bool}:
  match d e:
    case Inl{p} Inl{q}:
      {==}
    case Inl{p} Inr{no}:
      Empty.absurd({True{} == False{} : Bool}, no(to(p)))
    case Inr{no} Inl{q}:
      Empty.absurd({False{} == True{} : Bool}, no(from(q)))
    case Inr{x} Inr{y}:
      {==}

# Any two decisions of equal requests agree, whoever made them.
law same_verdict:
  for ~S: Data
  for ~step: S -> S
  for ~silicon: S -> Nat
  for ~coal: S -> Nat
  for ~sand: S -> Nat
  for +a: R.Request
  for +b: R.Request
  for +s: S
  for +n: Nat
  for +same: Same(a, b)
  for d: serves(~S, ~step, ~silicon, ~coal, ~sand, a, s, n) |
    (serves(~S, ~step, ~silicon, ~coal, ~sand, a, s, n) -> Empty)
  for e: serves(~S, ~step, ~silicon, ~coal, ~sand, b, s, n) |
    (serves(~S, ~step, ~silicon, ~coal, ~sand, b, s, n) -> Empty)
  {verdict(serves(~S, ~step, ~silicon, ~coal, ~sand, a, s, n), d) ==
   verdict(serves(~S, ~step, ~silicon, ~coal, ~sand, b, s, n), e) : Bool}

def same_verdict(S, step, silicon, coal, sand, a, b, s, n, same, d, e):
  agree(serves(~S, ~step, ~silicon, ~coal, ~sand, a, s, n),
    serves(~S, ~step, ~silicon, ~coal, ~sand, b, s, n), d, e,
    x => serves_same(~S, ~step, ~silicon, ~coal, ~sand, a, b, s, n, same, x),
    x => serves_same(~S, ~step, ~silicon, ~coal, ~sand, b, a, s, n,
      same_sym(a, b, same), x))

# Counting
# --------

# Counts so far and the state reached. A machine's `beat` gives one tick's
# counts and the next state together, so a tick is simulated only once.
type Tally<-S: Data> is Data:
  Tally{silicon: Nat, coal: Nat, sand: Nat, state: S}

def silicon_of(-S: Data, t: Tally<S>) -> Nat:
  match t:
    case Tally{a, b, c, s}:
      a

def coal_of(-S: Data, t: Tally<S>) -> Nat:
  match t:
    case Tally{a, b, c, s}:
      b

def sand_of(-S: Data, t: Tally<S>) -> Nat:
  match t:
    case Tally{a, b, c, s}:
      c

def state_of(-S: Data, t: Tally<S>) -> S:
  match t:
    case Tally{a, b, c, s}:
      s

def fresh(-S: Data, s: S) -> Tally<S>:
  Tally{0n, 0n, 0n, s}

def plus(-S: Data, a: Nat, b: Nat, c: Nat, t: Tally<S>) -> Tally<S>:
  match t:
    case Tally{x, y, z, s}:
      Tally{Nat.add(a, x), Nat.add(b, y), Nat.add(c, z), s}

def tock(~S: Data, ~beat: S -> Tally<S>, t: Tally<S>) -> Tally<S>:
  match t:
    case Tally{a, b, c, s}:
      plus(S, a, b, c, beat(s))

def count(~S: Data, ~beat: S -> Tally<S>, n: Nat, t: Tally<S>) -> Tally<S>:
  match n:
    case 0n:
      t
    case 1n+p:
      count(~S, ~beat, p, tock(~S, ~beat, t))

# What count must return, by the specification's own counters.
def ledger(~S: Data, ~step: S -> S, ~silicon: S -> Nat, ~coal: S -> Nat, ~sand: S -> Nat,
  +n: Nat, a: Nat, b: Nat, c: Nat, +s: S) -> Tally<S>:
  Tally{Nat.add(a, C.made(~S, ~step, ~silicon, n, s)), Nat.add(b, C.made(~S, ~step, ~coal, n, s)),
    Nat.add(c, C.made(~S, ~step, ~sand, n, s)), C.run(~S, ~step, n, s)}

def ledger_step(~S: Data, ~step: S -> S, ~silicon: S -> Nat, ~coal: S -> Nat, ~sand: S -> Nat,
  +p: Nat, +a: Nat, +b: Nat, +c: Nat, +s: S) ->
    {ledger(~S, ~step, ~silicon, ~coal, ~sand, p, Nat.add(a, silicon(s)), Nat.add(b, coal(s)),
       Nat.add(c, sand(s)), step(s)) ==
     ledger(~S, ~step, ~silicon, ~coal, ~sand, 1n+p, a, b, c, s) : Tally<S>}:
  %A.add_assoc(a, silicon(s), C.made(~S, ~step, ~silicon, p, step(s))) :
    {ledger(~S, ~step, ~silicon, ~coal, ~sand, p, Nat.add(a, silicon(s)), Nat.add(b, coal(s)),
       Nat.add(c, sand(s)), step(s)) ==
     Tally{_, Nat.add(b, Nat.add(coal(s), C.made(~S, ~step, ~coal, p, step(s)))),
       Nat.add(c, Nat.add(sand(s), C.made(~S, ~step, ~sand, p, step(s)))),
       C.run(~S, ~step, p, step(s))} : Tally<S>}
  %A.add_assoc(b, coal(s), C.made(~S, ~step, ~coal, p, step(s))) :
    {ledger(~S, ~step, ~silicon, ~coal, ~sand, p, Nat.add(a, silicon(s)), Nat.add(b, coal(s)),
       Nat.add(c, sand(s)), step(s)) ==
     Tally{Nat.add(Nat.add(a, silicon(s)), C.made(~S, ~step, ~silicon, p, step(s))), _,
       Nat.add(c, Nat.add(sand(s), C.made(~S, ~step, ~sand, p, step(s)))),
       C.run(~S, ~step, p, step(s))} : Tally<S>}
  %A.add_assoc(c, sand(s), C.made(~S, ~step, ~sand, p, step(s))) :
    {ledger(~S, ~step, ~silicon, ~coal, ~sand, p, Nat.add(a, silicon(s)), Nat.add(b, coal(s)),
       Nat.add(c, sand(s)), step(s)) ==
     Tally{Nat.add(Nat.add(a, silicon(s)), C.made(~S, ~step, ~silicon, p, step(s))),
       Nat.add(Nat.add(b, coal(s)), C.made(~S, ~step, ~coal, p, step(s))), _,
       C.run(~S, ~step, p, step(s))} : Tally<S>}
  {==}

def count_ok(~S: Data, ~step: S -> S, ~silicon: S -> Nat, ~coal: S -> Nat, ~sand: S -> Nat,
  ~beat: S -> Tally<S>,
  ~beats: @s:S -> {beat(s) == Tally{silicon(s), coal(s), sand(s), step(s)} : Tally<S>},
  n: Nat, +a: Nat, +b: Nat, +c: Nat, +s: S) ->
    {count(~S, ~beat, n, Tally{a, b, c, s}) ==
     ledger(~S, ~step, ~silicon, ~coal, ~sand, n, a, b, c, s) : Tally<S>}:
  match n:
    case 0n:
      %Equal.sym(Nat, Nat.add(a, 0n), a, A.add_zero(a)) :
        {Tally{a, b, c, s} == Tally{_, Nat.add(b, 0n), Nat.add(c, 0n), s} : Tally<S>}
      %Equal.sym(Nat, Nat.add(b, 0n), b, A.add_zero(b)) :
        {Tally{a, b, c, s} == Tally{a, _, Nat.add(c, 0n), s} : Tally<S>}
      %Equal.sym(Nat, Nat.add(c, 0n), c, A.add_zero(c)) :
        {Tally{a, b, c, s} == Tally{a, b, _, s} : Tally<S>}
      {==}
    case 1n++p:
      %Equal.sym(Tally<S>, beat(s), Tally{silicon(s), coal(s), sand(s), step(s)}, beats(s)) :
        {count(~S, ~beat, p, plus(S, a, b, c, _)) ==
         ledger(~S, ~step, ~silicon, ~coal, ~sand, 1n+p, a, b, c, s) : Tally<S>}
      %ledger_step(~S, ~step, ~silicon, ~coal, ~sand, p, a, b, c, s) :
        {count(~S, ~beat, p, Tally{Nat.add(a, silicon(s)), Nat.add(b, coal(s)), Nat.add(c, sand(s)),
          step(s)}) == _ : Tally<S>}
      count_ok(~S, ~step, ~silicon, ~coal, ~sand, ~beat, ~beats, p, Nat.add(a, silicon(s)),
        Nat.add(b, coal(s)), Nat.add(c, sand(s)), step(s))

# Deciding one rate
# -----------------
# g is one loop's count and h the count before it. The facts about them take a
# pass over the loop to prove, so they arrive as thunks and are only forced
# if someone applies the finished evidence.

def same_run(~S: Data, ~step: S -> S, n: Nat, +s: S) ->
    {Rep.run(~S, ~step, n, s) == C.run(~S, ~step, n, s) : S}:
  match n:
    case 0n:
      {==}
    case 1n+p:
      same_run(~S, ~step, p, step(s))

def seen(~S: Data, ~step: S -> S, +s: S, +i: Nat, +p: Nat, e: Rep.repeat_at(~S, ~step, s, i, p)) ->
    {C.run(~S, ~step, i, s) == C.run(~S, ~step, Nat.add(i, p), s) : S}:
  %same_run(~S, ~step, i, s) : {_ == C.run(~S, ~step, Nat.add(i, p), s) : S}
  %same_run(~S, ~step, Nat.add(i, p), s) : {Rep.run(~S, ~step, i, s) == _ : S}
  e

# num / den is met by n copies that each make g in p ticks.
def enough(num: Nat, den: Nat, n: Nat, +p: Nat, +g: Nat) -> Bool:
  Nat.is_le(Nat.mul(num, p), Nat.mul(Nat.mul(den, n), g))

def within(num: Nat, den: Nat, n: Nat, +p: Nat, +g: Nat) -> Bool:
  Nat.is_le(Nat.mul(Nat.mul(den, n), g), Nat.mul(num, p))

def made_in(~S: Data, ~step: S -> S, ~out: S -> Nat, +s: S, +i: Nat, p: Nat, h: Nat, g: Nat) -> Type:
  {h == C.made(~S, ~step, ~out, i, s) : Nat} &
  {g == C.made(~S, ~step, ~out, p, C.run(~S, ~step, i, s)) : Nat}

def deliver_at(~S: Data, ~step: S -> S, ~out: S -> Nat, +num: Nat, +den: Nat, +n: Nat, +s: S,
  +i: Nat, +q: Nat, e: Rep.repeat_at(~S, ~step, s, i, 1n+q), -h: Nat, +g: Nat,
  facts: made_in(~S, ~step, ~out, s, i, 1n+q, h, g),
  ok: {enough(num, den, n, 1n+q, g) == True{} : Bool}, +t: Nat) ->
    I.covers(Nat.mul(num, t), Nat.add(Nat.mul(den, fleet_made(~S, ~step, ~out, t, copies(S, n, s))),
      Nat.add(Nat.mul(num, i), Nat.mul(num, 1n+q)))):
  (_h, eg) = facts
  %weigh(~S, ~step, ~out, den, n, t, s) :
    I.covers(Nat.mul(num, t), Nat.add(_, Nat.add(Nat.mul(num, i), Nat.mul(num, 1n+q))))
  %C.flat_tally(~S, ~step, i, num, s) :
    I.covers(Nat.mul(num, t), Nat.add(Nat.mul(Nat.mul(den, n), C.made(~S, ~step, ~out, t, s)),
      Nat.add(_, Nat.mul(num, 1n+q))))
  %C.flat_tally(~S, ~step, 1n+q, num, C.run(~S, ~step, i, s)) :
    I.covers(Nat.mul(num, t), Nat.add(Nat.mul(Nat.mul(den, n), C.made(~S, ~step, ~out, t, s)),
      Nat.add(C.tally(~S, ~step, ~(k => t => k), i, num, s), _)))
  C.keeps_at(~S, ~step, ~out, num, Nat.mul(den, n), i, q, s,
    C.closes(~S, ~step, i, 1n+q, s, seen(~S, ~step, s, i, 1n+q, e)),
    (%eg : I.covers(Nat.mul(num, 1n+q), Nat.mul(Nat.mul(den, n), _))
     A.covers_of_le(Nat.mul(num, 1n+q), Nat.mul(Nat.mul(den, n), g), ok)), t)

def draw_at(~S: Data, ~step: S -> S, ~out: S -> Nat, +num: Nat, +den: Nat, +n: Nat, +s: S,
  +i: Nat, +q: Nat, e: Rep.repeat_at(~S, ~step, s, i, 1n+q), +h: Nat, +g: Nat,
  facts: made_in(~S, ~step, ~out, s, i, 1n+q, h, g),
  ok: {within(num, den, n, 1n+q, g) == True{} : Bool}, +t: Nat) ->
    I.covers(Nat.mul(den, fleet_made(~S, ~step, ~out, t, copies(S, n, s))), Nat.add(Nat.mul(num, t),
      Nat.add(Nat.mul(Nat.mul(den, n), h), Nat.mul(Nat.mul(den, n), g)))):
  (eh, +eg) = facts
  %weigh(~S, ~step, ~out, den, n, t, s) : I.covers(_, Nat.add(Nat.mul(num, t),
    Nat.add(Nat.mul(Nat.mul(den, n), h), Nat.mul(Nat.mul(den, n), g))))
  %Equal.sym(Nat, h, C.made(~S, ~step, ~out, i, s), eh) :
    I.covers(Nat.mul(Nat.mul(den, n), C.made(~S, ~step, ~out, t, s)), Nat.add(Nat.mul(num, t),
      Nat.add(Nat.mul(Nat.mul(den, n), _), Nat.mul(Nat.mul(den, n), g))))
  %Equal.sym(Nat, g, C.made(~S, ~step, ~out, 1n+q, C.run(~S, ~step, i, s)), eg) :
    I.covers(Nat.mul(Nat.mul(den, n), C.made(~S, ~step, ~out, t, s)), Nat.add(Nat.mul(num, t),
      Nat.add(Nat.mul(Nat.mul(den, n), C.made(~S, ~step, ~out, i, s)), Nat.mul(Nat.mul(den, n), _))))
  %C.made_tally(~S, ~step, ~out, i, Nat.mul(den, n), s) :
    I.covers(Nat.mul(Nat.mul(den, n), C.made(~S, ~step, ~out, t, s)), Nat.add(Nat.mul(num, t),
      Nat.add(_, Nat.mul(Nat.mul(den, n), C.made(~S, ~step, ~out, 1n+q, C.run(~S, ~step, i, s))))))
  %C.made_tally(~S, ~step, ~out, 1n+q, Nat.mul(den, n), C.run(~S, ~step, i, s)) :
    I.covers(Nat.mul(Nat.mul(den, n), C.made(~S, ~step, ~out, t, s)), Nat.add(Nat.mul(num, t),
      Nat.add(C.tally(~S, ~step, ~(k => t => Nat.mul(k, out(t))), i, Nat.mul(den, n), s), _)))
  C.within_at(~S, ~step, ~out, num, Nat.mul(den, n), i, q, s,
    C.closes(~S, ~step, i, 1n+q, s, seen(~S, ~step, s, i, 1n+q, e)),
    (%eg : I.covers(Nat.mul(Nat.mul(den, n), _), Nat.mul(num, 1n+q))
     A.covers_of_le(Nat.mul(Nat.mul(den, n), g), Nat.mul(num, 1n+q), ok)), t)

def does_deliver(~S: Data, ~step: S -> S, ~out: S -> Nat, +r: R.Rate, +n: Nat, +s: S,
  +i: Nat, +q: Nat, +e: Rep.repeat_at(~S, ~step, s, i, 1n+q), -h: Nat, +g: Nat,
  facts: Unit -> made_in(~S, ~step, ~out, s, i, 1n+q, h, g),
  ok: {enough(R.num(r), R.den(r), n, 1n+q, g) == True{} : Bool}) ->
    delivers(~S, ~step, ~out, r, s, n):
  (Nat.add(Nat.mul(R.num(r), i), Nat.mul(R.num(r), 1n+q)),
   t => deliver_at(~S, ~step, ~out, R.num(r), R.den(r), n, s, i, q, e, h, g, facts(Unit{}), ok, t))

def does_draw(~S: Data, ~step: S -> S, ~out: S -> Nat, +r: R.Rate, +n: Nat, +s: S,
  +i: Nat, +q: Nat, +e: Rep.repeat_at(~S, ~step, s, i, 1n+q), +h: Nat, +g: Nat,
  facts: Unit -> made_in(~S, ~step, ~out, s, i, 1n+q, h, g),
  ok: {within(R.num(r), R.den(r), n, 1n+q, g) == True{} : Bool}) ->
    draws(~S, ~step, ~out, r, s, n):
  (Nat.add(Nat.mul(Nat.mul(R.den(r), n), h), Nat.mul(Nat.mul(R.den(r), n), g)),
   t => draw_at(~S, ~step, ~out, R.num(r), R.den(r), n, s, i, q, e, h, g, facts(Unit{}), ok, t))

def above(+a: Nat, +b: Nat, e: {Nat.is_le(a, b) == False{} : Bool}) -> I.covers(1n+b, a):
  A.covers_of_le(1n+b, a, A.succ_le_of_lt(b, a, A.lt_of_le_false(a, b, e)))

def not_deliver(~S: Data, ~step: S -> S, ~out: S -> Nat, +r: R.Rate, +n: Nat, +s: S,
  +i: Nat, +p: Nat, e: Rep.repeat_at(~S, ~step, s, i, p), -h: Nat, +g: Nat,
  facts: made_in(~S, ~step, ~out, s, i, p, h, g),
  no: {enough(R.num(r), R.den(r), n, p, g) == False{} : Bool},
  claim: delivers(~S, ~step, ~out, r, s, n)) -> Empty:
  (_h, eg) = facts
  C.misses_rate(~S, ~step, ~out, R.num(r), Nat.mul(R.den(r), n), i, p, s,
    seen(~S, ~step, s, i, p, e),
    (%eg : I.covers(1n+Nat.mul(Nat.mul(R.den(r), n), _), Nat.mul(R.num(r), p))
     above(Nat.mul(R.num(r), p), Nat.mul(Nat.mul(R.den(r), n), g), no)),
    one_delivers(~S, ~step, ~out, r, s, n, claim))

def not_draw(~S: Data, ~step: S -> S, ~out: S -> Nat, +r: R.Rate, +n: Nat, +s: S,
  +i: Nat, +p: Nat, e: Rep.repeat_at(~S, ~step, s, i, p), -h: Nat, +g: Nat,
  facts: made_in(~S, ~step, ~out, s, i, p, h, g),
  no: {within(R.num(r), R.den(r), n, p, g) == False{} : Bool},
  claim: draws(~S, ~step, ~out, r, s, n)) -> Empty:
  (_h, eg) = facts
  C.breaks_budget(~S, ~step, ~out, R.num(r), Nat.mul(R.den(r), n), i, p, s,
    seen(~S, ~step, s, i, p, e),
    (%eg : I.covers(1n+Nat.mul(R.num(r), p), Nat.mul(Nat.mul(R.den(r), n), _))
     above(Nat.mul(Nat.mul(R.den(r), n), g), Nat.mul(R.num(r), p), no)),
    one_draws(~S, ~step, ~out, r, s, n, claim))

# Deciding the request
# --------------------

# The counts before and during the loop, in one walk of i + p ticks.
def head(~S: Data, ~beat: S -> Tally<S>, i: Nat, s: S) -> Tally<S>:
  count(~S, ~beat, i, fresh(S, s))

def lap(~S: Data, ~beat: S -> Tally<S>, p: Nat, h: Tally<S>) -> Tally<S>:
  count(~S, ~beat, p, fresh(S, state_of(S, h)))

def walk_ok(~S: Data, ~step: S -> S, ~silicon: S -> Nat, ~coal: S -> Nat, ~sand: S -> Nat,
  ~beat: S -> Tally<S>,
  ~beats: @s:S -> {beat(s) == Tally{silicon(s), coal(s), sand(s), step(s)} : Tally<S>},
  +i: Nat, +p: Nat, +s: S) ->
    {head(~S, ~beat, i, s) == ledger(~S, ~step, ~silicon, ~coal, ~sand, i, 0n, 0n, 0n, s) : Tally<S>} &
    {lap(~S, ~beat, p, head(~S, ~beat, i, s)) ==
     ledger(~S, ~step, ~silicon, ~coal, ~sand, p, 0n, 0n, 0n, C.run(~S, ~step, i, s)) : Tally<S>}:
  +top = {count_ok(~S, ~step, ~silicon, ~coal, ~sand, ~beat, ~beats, i, 0n, 0n, 0n, s) :
    {head(~S, ~beat, i, s) == ledger(~S, ~step, ~silicon, ~coal, ~sand, i, 0n, 0n, 0n, s) : Tally<S>}}
  (top,
   (%Equal.sym(Tally<S>, head(~S, ~beat, i, s),
      ledger(~S, ~step, ~silicon, ~coal, ~sand, i, 0n, 0n, 0n, s), top) :
      {lap(~S, ~beat, p, _) ==
       ledger(~S, ~step, ~silicon, ~coal, ~sand, p, 0n, 0n, 0n, C.run(~S, ~step, i, s)) : Tally<S>}
    count_ok(~S, ~step, ~silicon, ~coal, ~sand, ~beat, ~beats, p, 0n, 0n, 0n, C.run(~S, ~step, i, s))))

def both(-T: Data, -f: T -> Nat, -a: T, -b: T, -c: T, -d: T,
  pair: {a == b : T} & {c == d : T}) -> {f(a) == f(b) : Nat} & {f(c) == f(d) : Nat}:
  (x, y) = pair
  (Equal.cong(T, Nat, f, a, b, x), Equal.cong(T, Nat, f, c, d, y))

def silicon_ok(~S: Data, ~step: S -> S, ~silicon: S -> Nat, ~coal: S -> Nat, ~sand: S -> Nat,
  ~beat: S -> Tally<S>,
  ~beats: @s:S -> {beat(s) == Tally{silicon(s), coal(s), sand(s), step(s)} : Tally<S>},
  +i: Nat, +p: Nat, +s: S) ->
    made_in(~S, ~step, ~silicon, s, i, p, silicon_of(S, head(~S, ~beat, i, s)),
      silicon_of(S, lap(~S, ~beat, p, head(~S, ~beat, i, s)))):
  both(Tally<S>, t => silicon_of(S, t), head(~S, ~beat, i, s),
    ledger(~S, ~step, ~silicon, ~coal, ~sand, i, 0n, 0n, 0n, s), lap(~S, ~beat, p, head(~S, ~beat, i, s)),
    ledger(~S, ~step, ~silicon, ~coal, ~sand, p, 0n, 0n, 0n, C.run(~S, ~step, i, s)),
    walk_ok(~S, ~step, ~silicon, ~coal, ~sand, ~beat, ~beats, i, p, s))

def coal_ok(~S: Data, ~step: S -> S, ~silicon: S -> Nat, ~coal: S -> Nat, ~sand: S -> Nat,
  ~beat: S -> Tally<S>,
  ~beats: @s:S -> {beat(s) == Tally{silicon(s), coal(s), sand(s), step(s)} : Tally<S>},
  +i: Nat, +p: Nat, +s: S) ->
    made_in(~S, ~step, ~coal, s, i, p, coal_of(S, head(~S, ~beat, i, s)),
      coal_of(S, lap(~S, ~beat, p, head(~S, ~beat, i, s)))):
  both(Tally<S>, t => coal_of(S, t), head(~S, ~beat, i, s),
    ledger(~S, ~step, ~silicon, ~coal, ~sand, i, 0n, 0n, 0n, s), lap(~S, ~beat, p, head(~S, ~beat, i, s)),
    ledger(~S, ~step, ~silicon, ~coal, ~sand, p, 0n, 0n, 0n, C.run(~S, ~step, i, s)),
    walk_ok(~S, ~step, ~silicon, ~coal, ~sand, ~beat, ~beats, i, p, s))

def sand_ok(~S: Data, ~step: S -> S, ~silicon: S -> Nat, ~coal: S -> Nat, ~sand: S -> Nat,
  ~beat: S -> Tally<S>,
  ~beats: @s:S -> {beat(s) == Tally{silicon(s), coal(s), sand(s), step(s)} : Tally<S>},
  +i: Nat, +p: Nat, +s: S) ->
    made_in(~S, ~step, ~sand, s, i, p, sand_of(S, head(~S, ~beat, i, s)),
      sand_of(S, lap(~S, ~beat, p, head(~S, ~beat, i, s)))):
  both(Tally<S>, t => sand_of(S, t), head(~S, ~beat, i, s),
    ledger(~S, ~step, ~silicon, ~coal, ~sand, i, 0n, 0n, 0n, s), lap(~S, ~beat, p, head(~S, ~beat, i, s)),
    ledger(~S, ~step, ~silicon, ~coal, ~sand, p, 0n, 0n, 0n, C.run(~S, ~step, i, s)),
    walk_ok(~S, ~step, ~silicon, ~coal, ~sand, ~beat, ~beats, i, p, s))

def not_first(-P: Type, -Q: Type, no: P -> Empty, both: P & Q) -> Empty:
  (p, q) = both
  no(p)

def not_second(-P: Type, -Q: Type, no: Q -> Empty, both: P & Q) -> Empty:
  (p, q) = both
  no(q)

def judge(~S: Data, ~step: S -> S, ~silicon: S -> Nat, ~coal: S -> Nat, ~sand: S -> Nat,
  +w: R.Rate, +c: R.Rate, +d: R.Rate, +s: S, +n: Nat,
  +i: Nat, +q: Nat, +e: Rep.repeat_at(~S, ~step, s, i, 1n+q),
  +h: Tally<S>, +g: Tally<S>,
  f1: Unit -> made_in(~S, ~step, ~silicon, s, i, 1n+q, silicon_of(S, h), silicon_of(S, g)),
  f2: Unit -> made_in(~S, ~step, ~coal, s, i, 1n+q, coal_of(S, h), coal_of(S, g)),
  f3: Unit -> made_in(~S, ~step, ~sand, s, i, 1n+q, sand_of(S, h), sand_of(S, g)),
  b1: Bool, b2: Bool, b3: Bool,
  e1: {enough(R.num(w), R.den(w), n, 1n+q, silicon_of(S, g)) == b1 : Bool},
  e2: {within(R.num(c), R.den(c), n, 1n+q, coal_of(S, g)) == b2 : Bool},
  e3: {within(R.num(d), R.den(d), n, 1n+q, sand_of(S, g)) == b3 : Bool}) ->
    (delivers(~S, ~step, ~silicon, w, s, n) &
      (draws(~S, ~step, ~coal, c, s, n) & draws(~S, ~step, ~sand, d, s, n))) |
    ((delivers(~S, ~step, ~silicon, w, s, n) &
      (draws(~S, ~step, ~coal, c, s, n) & draws(~S, ~step, ~sand, d, s, n))) -> Empty):
  match b1:
    case False{}:
      Inr{claim => not_first(delivers(~S, ~step, ~silicon, w, s, n),
        draws(~S, ~step, ~coal, c, s, n) & draws(~S, ~step, ~sand, d, s, n),
        made => not_deliver(~S, ~step, ~silicon, w, n, s, i, 1n+q, e, silicon_of(S, h),
          silicon_of(S, g), f1(Unit{}), e1, made), claim)}
    case True{}:
      match b2:
        case False{}:
          Inr{claim => not_second(delivers(~S, ~step, ~silicon, w, s, n),
            draws(~S, ~step, ~coal, c, s, n) & draws(~S, ~step, ~sand, d, s, n),
            taken => not_first(draws(~S, ~step, ~coal, c, s, n), draws(~S, ~step, ~sand, d, s, n),
              coal_ok => not_draw(~S, ~step, ~coal, c, n, s, i, 1n+q, e, coal_of(S, h),
                coal_of(S, g), f2(Unit{}), e2, coal_ok), taken), claim)}
        case True{}:
          match b3:
            case False{}:
              Inr{claim => not_second(delivers(~S, ~step, ~silicon, w, s, n),
                draws(~S, ~step, ~coal, c, s, n) & draws(~S, ~step, ~sand, d, s, n),
                taken => not_second(draws(~S, ~step, ~coal, c, s, n), draws(~S, ~step, ~sand, d, s, n),
                  sand_ok => not_draw(~S, ~step, ~sand, d, n, s, i, 1n+q, e, sand_of(S, h),
                    sand_of(S, g), f3(Unit{}), e3, sand_ok), taken), claim)}
            case True{}:
              Inl{(does_deliver(~S, ~step, ~silicon, w, n, s, i, q, e, silicon_of(S, h),
                     silicon_of(S, g), f1, e1),
                   (does_draw(~S, ~step, ~coal, c, n, s, i, q, e, coal_of(S, h), coal_of(S, g), f2, e2),
                    does_draw(~S, ~step, ~sand, d, n, s, i, q, e, sand_of(S, h), sand_of(S, g), f3, e3)))}

# Any repeat settles the request; which one does not matter.
law decide_from:
  for ~S: Data
  for ~step: S -> S
  for ~silicon: S -> Nat
  for ~coal: S -> Nat
  for ~sand: S -> Nat
  for ~beat: S -> Tally<S>
  for ~beats: @s:S -> {beat(s) == Tally{silicon(s), coal(s), sand(s), step(s)} : Tally<S>}
  for r: R.Request
  for +s: S
  for +n: Nat
  for loop: Rep.cycle(~S, ~step, s)
  serves(~S, ~step, ~silicon, ~coal, ~sand, r, s, n) |
    (serves(~S, ~step, ~silicon, ~coal, ~sand, r, s, n) -> Empty)

def decide_at(~S: Data, ~step: S -> S, ~silicon: S -> Nat, ~coal: S -> Nat, ~sand: S -> Nat,
  ~beat: S -> Tally<S>,
  ~beats: @s:S -> {beat(s) == Tally{silicon(s), coal(s), sand(s), step(s)} : Tally<S>},
  +w: R.Rate, +c: R.Rate, +d: R.Rate, +s: S, +n: Nat, +i: Nat, p: Nat, pos: I.covers(1n, p),
  +e: Rep.repeat_at(~S, ~step, s, i, p)) ->
    (delivers(~S, ~step, ~silicon, w, s, n) &
      (draws(~S, ~step, ~coal, c, s, n) & draws(~S, ~step, ~sand, d, s, n))) |
    ((delivers(~S, ~step, ~silicon, w, s, n) &
      (draws(~S, ~step, ~coal, c, s, n) & draws(~S, ~step, ~sand, d, s, n))) -> Empty):
  match p:
    case 0n:
      match pos:
    case 1n++q:
      +h = {head(~S, ~beat, i, s) : Tally<S>}
      +g = {lap(~S, ~beat, 1n+q, h) : Tally<S>}
      judge(~S, ~step, ~silicon, ~coal, ~sand, w, c, d, s, n, i, q, e, h, g,
        u => silicon_ok(~S, ~step, ~silicon, ~coal, ~sand, ~beat, ~beats, i, 1n+q, s),
        u => coal_ok(~S, ~step, ~silicon, ~coal, ~sand, ~beat, ~beats, i, 1n+q, s),
        u => sand_ok(~S, ~step, ~silicon, ~coal, ~sand, ~beat, ~beats, i, 1n+q, s),
        enough(R.num(w), R.den(w), n, 1n+q, silicon_of(S, g)),
        within(R.num(c), R.den(c), n, 1n+q, coal_of(S, g)),
        within(R.num(d), R.den(d), n, 1n+q, sand_of(S, g)), {==}, {==}, {==})

def decide_from(S, step, silicon, coal, sand, beat, beats, r, s, n, loop):
  match r:
    case R.Request{w, c, d}:
      (i, rest) = loop
      (p, facts) = rest
      (pos, e) = facts
      decide_at(~S, ~step, ~silicon, ~coal, ~sand, ~beat, ~beats, R.per_tick(w), R.per_tick(c),
        R.per_tick(d), s, n, i, p, pos, e)

# Total: a machine numbered as Repeat.first_repeat asks always gets an answer.
law decide:
  for ~S: Data
  for ~step: S -> S
  for ~silicon: S -> Nat
  for ~coal: S -> Nat
  for ~sand: S -> Nat
  for ~beat: S -> Tally<S>
  for ~beats: @s:S -> {beat(s) == Tally{silicon(s), coal(s), sand(s), step(s)} : Tally<S>}
  for ~eq: S -> S -> Bool
  for ~sound: @x:S -> @y:S -> {eq(x, y) == True{} : Bool} -> {x == y : S}
  for ~complete: @x:S -> @y:S -> {x == y : S} -> {eq(x, y) == True{} : Bool}
  for ~E: Data
  for ~code: E -> S -> Nat
  for ~Safe: E -> S -> Data
  for ~bound: E -> Nat
  for ~closed: @e:E -> @s:S -> Safe(e, s) -> Safe(e, step(s))
  for ~coded: @e:E -> @s:S -> Safe(e, s) -> I.covers(1n+code(e, s), bound(e))
  for ~inj: @e:E -> @x:S -> @y:S -> Safe(e, x) -> Safe(e, y) -> {code(e, x) == code(e, y) : Nat} ->
    {x == y : S}
  for ~bits: E -> Nat
  for ~room: @e:E -> I.covers(bound(e), Rep.pow2(bits(e)))
  for +e: E
  for r: R.Request
  for +s: S
  for +n: Nat
  for +ok: Safe(e, s)
  serves(~S, ~step, ~silicon, ~coal, ~sand, r, s, n) |
    (serves(~S, ~step, ~silicon, ~coal, ~sand, r, s, n) -> Empty)

def decide(S, step, silicon, coal, sand, beat, beats, eq, sound, complete, E, code, Safe, bound,
  closed, coded, inj, bits, room, e, r, s, n, ok):
  decide_from(~S, ~step, ~silicon, ~coal, ~sand, ~beat, ~beats, r, s, n,
    Rep.first_repeat(~S, ~step, ~eq, ~sound, ~complete, ~E, ~code, ~Safe, ~bound, ~closed, ~coded,
      ~inj, ~bits, ~room, e, s, ok))

# A two-state instance. The BendTT kernel checks a template only through an
# instance, so --verdict needs one here (see Repeat).

def lit(s: Bool) -> Nat:
  match s:
    case False{}:
      0n
    case True{}:
      1n

def blink(+s: Bool) -> Tally<Bool>:
  Tally{lit(s), lit(s), lit(s), Bool.not(s)}

def Blinks(r: R.Request, s: Bool, n: Nat) -> Type:
  serves(~Bool, ~Bool.not, ~lit, ~lit, ~lit, r, s, n)

def blink_decide(r: R.Request, +s: Bool, +n: Nat) -> Blinks(r, s, n) | (Blinks(r, s, n) -> Empty):
  decide(~Bool, ~Bool.not, ~lit, ~lit, ~lit, ~(+s => blink(s)), ~(s => {==}),
    ~Rep.blink_eq, ~Rep.blink_sound, ~(+x => y => e => Rep.blink_complete(x, y, e)), ~Unit,
    ~Rep.blink_code, ~(e => s => Unit), ~(e => 2n), ~(e => s => ok => Unit{}), ~Rep.blink_coded,
    ~Rep.blink_inj, ~(e => 1n), ~(e => Unit{}), Unit{}, r, s, n, Unit{})

def blink_easier(a: R.Request, b: R.Request, +s: Bool, +n: Nat, easier: Easier(a, b),
  claim: Blinks(a, s, n)) -> Blinks(b, s, n):
  serves_easier(~Bool, ~Bool.not, ~lit, ~lit, ~lit, a, b, s, n, easier, claim)

def blink_verdict(+a: R.Request, +b: R.Request, +s: Bool, +n: Nat, +same: Same(a, b)) ->
    {verdict(Blinks(a, s, n), blink_decide(a, s, n)) == verdict(Blinks(b, s, n), blink_decide(b, s, n)) :
      Bool}:
  same_verdict(~Bool, ~Bool.not, ~lit, ~lit, ~lit, a, b, s, n, same, blink_decide(a, s, n),
    blink_decide(b, s, n))
