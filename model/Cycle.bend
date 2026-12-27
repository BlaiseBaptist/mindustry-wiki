import Base
import ../Inventory.bend as I

# A repeated state of a deterministic machine decides its sustained rates.
#
# Usage: `step` and `out` run many times and a closure runs at most once, so
# the machine is passed as closed templates naming top-level defs, as in
#   Cycle.made(~State, ~tick, ~delivered, n, start)
# Everything else (rates, times, states, proofs) is an ordinary argument.

# State after n ticks.
def run(~S: Data, ~step: S -> S, n: Nat, +s: S) -> S:
  match n:
    case 0n:
      s
    case 1n+p:
      run(~S, ~step, p, step(s))

# Items delivered during the first n ticks.
def made(~S: Data, ~step: S -> S, ~out: S -> Nat, n: Nat, +s: S) -> Nat:
  match n:
    case 0n:
      0n
    case 1n+p:
      Nat.add(out(s), made(~S, ~step, ~out, p, step(s)))

# num / den items per tick, up to one constant slack for every horizon.
def sustained(~S: Data, ~step: S -> S, ~out: S -> Nat, num: Nat, den: Nat, s: S) -> Type:
  &c:Nat -> @n:Nat ->
    I.covers(Nat.mul(num, n), Nat.add(Nat.mul(den, made(~S, ~step, ~out, n, s)), c))

# The same for a budget: here `out` is what the machine consumes.
def bounded(~S: Data, ~step: S -> S, ~out: S -> Nat, num: Nat, den: Nat, s: S) -> Type:
  &c:Nat -> @n:Nat ->
    I.covers(Nat.mul(den, made(~S, ~step, ~out, n, s)), Nat.add(Nat.mul(num, n), c))

# Local Nat lemmas
# ----------------

def nat_add_zero(a: Nat) -> {Nat.add(a, 0n) == a : Nat}:
  match a:
    case 0n:
      {==}
    case 1n+p:
      Equal.cong(Nat, Nat, n => 1n+n, Nat.add(p, 0n), p, nat_add_zero(p))

def nat_add_succ(a: Nat, -b: Nat) -> {Nat.add(a, 1n+b) == 1n+Nat.add(a, b) : Nat}:
  match a:
    case 0n:
      {==}
    case 1n+p:
      Equal.cong(Nat, Nat, n => 1n+n, Nat.add(p, 1n+b), 1n+Nat.add(p, b), nat_add_succ(p, b))

def nat_add_comm(a: Nat, +b: Nat) -> {Nat.add(a, b) == Nat.add(b, a) : Nat}:
  match a:
    case 0n:
      Equal.sym(Nat, Nat.add(b, 0n), b, nat_add_zero(b))
    case 1n+p:
      %Equal.sym(Nat, Nat.add(b, 1n+p), 1n+Nat.add(b, p), nat_add_succ(b, p)) :
        {1n+Nat.add(p, b) == _ : Nat}
      Equal.cong(Nat, Nat, n => 1n+n, Nat.add(p, b), Nat.add(b, p), nat_add_comm(p, b))

def nat_add_assoc(a: Nat, -b: Nat, -c: Nat) ->
    {Nat.add(Nat.add(a, b), c) == Nat.add(a, Nat.add(b, c)) : Nat}:
  match a:
    case 0n:
      {==}
    case 1n+p:
      Equal.cong(Nat, Nat, n => 1n+n, Nat.add(Nat.add(p, b), c),
        Nat.add(p, Nat.add(b, c)), nat_add_assoc(p, b, c))

# a + (b + c) = b + (a + c)
def nat_left(+a: Nat, +b: Nat, -c: Nat) ->
    {Nat.add(a, Nat.add(b, c)) == Nat.add(b, Nat.add(a, c)) : Nat}:
  %nat_add_assoc(b, a, c) : {Nat.add(a, Nat.add(b, c)) == _ : Nat}
  %nat_add_comm(a, b) : {Nat.add(a, Nat.add(b, c)) == Nat.add(_, c) : Nat}
  Equal.sym(Nat, Nat.add(Nat.add(a, b), c), Nat.add(a, Nat.add(b, c)), nat_add_assoc(a, b, c))

# (a + b) + (c + d) = (a + c) + (b + d)
def nat_swap(+a: Nat, +b: Nat, +c: Nat, -d: Nat) ->
    {Nat.add(Nat.add(a, b), Nat.add(c, d)) == Nat.add(Nat.add(a, c), Nat.add(b, d)) : Nat}:
  %Equal.sym(Nat, Nat.add(Nat.add(a, b), Nat.add(c, d)), Nat.add(a, Nat.add(b, Nat.add(c, d))),
    nat_add_assoc(a, b, Nat.add(c, d))) : {_ == Nat.add(Nat.add(a, c), Nat.add(b, d)) : Nat}
  %Equal.sym(Nat, Nat.add(Nat.add(a, c), Nat.add(b, d)), Nat.add(a, Nat.add(c, Nat.add(b, d))),
    nat_add_assoc(a, c, Nat.add(b, d))) : {Nat.add(a, Nat.add(b, Nat.add(c, d))) == _ : Nat}
  Equal.cong(Nat, Nat, n => Nat.add(a, n), Nat.add(b, Nat.add(c, d)), Nat.add(c, Nat.add(b, d)),
    nat_left(b, c, d))

# (a + b) + c = (a + c) + b
def nat_right(+a: Nat, +b: Nat, +c: Nat) ->
    {Nat.add(Nat.add(a, b), c) == Nat.add(Nat.add(a, c), b) : Nat}:
  %Equal.sym(Nat, Nat.add(Nat.add(a, b), c), Nat.add(a, Nat.add(b, c)), nat_add_assoc(a, b, c)) :
    {_ == Nat.add(Nat.add(a, c), b) : Nat}
  %Equal.sym(Nat, Nat.add(Nat.add(a, c), b), Nat.add(a, Nat.add(c, b)), nat_add_assoc(a, c, b)) :
    {Nat.add(a, Nat.add(b, c)) == _ : Nat}
  Equal.cong(Nat, Nat, n => Nat.add(a, n), Nat.add(b, c), Nat.add(c, b), nat_add_comm(b, c))

def nat_mul_zero(a: Nat) -> {Nat.mul(a, 0n) == 0n : Nat}:
  match a:
    case 0n:
      {==}
    case 1n+p:
      nat_mul_zero(p)

def nat_mul_add(a: Nat, +b: Nat, +c: Nat) ->
    {Nat.mul(a, Nat.add(b, c)) == Nat.add(Nat.mul(a, b), Nat.mul(a, c)) : Nat}:
  match a:
    case 0n:
      {==}
    case 1n++p:
      %nat_swap(b, c, Nat.mul(p, b), Nat.mul(p, c)) :
        {Nat.add(Nat.add(b, c), Nat.mul(p, Nat.add(b, c))) == _ : Nat}
      Equal.cong(Nat, Nat, n => Nat.add(Nat.add(b, c), n), Nat.mul(p, Nat.add(b, c)),
        Nat.add(Nat.mul(p, b), Nat.mul(p, c)), nat_mul_add(p, b, c))

def nat_mul_one(a: Nat) -> {Nat.mul(a, 1n) == a : Nat}:
  match a:
    case 0n:
      {==}
    case 1n+p:
      Equal.cong(Nat, Nat, n => 1n+n, Nat.mul(p, 1n), p, nat_mul_one(p))

def nat_mul_succ(+a: Nat, +b: Nat) -> {Nat.mul(a, 1n+b) == Nat.add(a, Nat.mul(a, b)) : Nat}:
  %nat_mul_one(a) : {Nat.mul(a, 1n+b) == Nat.add(_, Nat.mul(a, b)) : Nat}
  nat_mul_add(a, 1n, b)

def le_refl(n: Nat) -> I.covers(n, n):
  match n:
    case 0n:
      Unit{}
    case 1n+p:
      le_refl(p)

def le_trans(a: Nat, b: Nat, c: Nat, x: I.covers(a, b), y: I.covers(b, c)) -> I.covers(a, c):
  match a:
    case 0n:
      Unit{}
    case 1n+p:
      match b:
        case 0n:
          match x:
        case 1n+q:
          match c:
            case 0n:
              match y:
            case 1n+r:
              le_trans(p, q, r, x, y)

def le_down(a: Nat, b: Nat, x: I.covers(1n+a, b)) -> I.covers(a, b):
  match b:
    case 0n:
      match x:
    case 1n+q:
      I.grow(a, q, x)

def le_order(a: Nat, b: Nat) -> I.covers(a, b) | I.covers(1n+b, a):
  match a:
    case 0n:
      Inl{Unit{}}
    case 1n+p:
      match b:
        case 0n:
          Inr{Unit{}}
        case 1n+q:
          le_order(p, q)

def le_clash(n: Nat, x: I.covers(1n+n, n)) -> Empty:
  match n:
    case 0n:
      x
    case 1n+p:
      le_clash(p, x)

def le_scale(k: Nat, +a: Nat, +b: Nat, +x: I.covers(a, b)) -> I.covers(Nat.mul(k, a), Nat.mul(k, b)):
  match k:
    case 0n:
      Unit{}
    case 1n++p:
      I.combine(a, b, Nat.mul(p, a), Nat.mul(p, b), x, le_scale(p, a, b, x))

# Composition
# -----------

law run_add:
  for ~S: Data
  for ~step: S -> S
  for a: Nat
  for -b: Nat
  for +s: S
  {run(~S, ~step, Nat.add(a, b), s) == run(~S, ~step, b, run(~S, ~step, a, s)) : S}

def run_add(S, step, a, b, s):
  match a:
    case 0n:
      {==}
    case 1n+p:
      run_add(~S, ~step, p, b, step(s))

# Both sides of a rate are weighted counters of one machine: num each tick, or
# den for each item. One comparison of counters then serves both directions.
def tally(~S: Data, ~step: S -> S, ~x: Nat -> S -> Nat, n: Nat, +k: Nat, +s: S) -> Nat:
  match n:
    case 0n:
      0n
    case 1n+p:
      Nat.add(x(k, s), tally(~S, ~step, ~x, p, k, step(s)))

def tally_add(~S: Data, ~step: S -> S, ~x: Nat -> S -> Nat, a: Nat, -b: Nat, +k: Nat, +s: S) ->
    {tally(~S, ~step, ~x, Nat.add(a, b), k, s) ==
     Nat.add(tally(~S, ~step, ~x, a, k, s), tally(~S, ~step, ~x, b, k, run(~S, ~step, a, s))) : Nat}:
  match a:
    case 0n:
      {==}
    case 1n+p:
      %Equal.sym(Nat,
        Nat.add(Nat.add(x(k, s), tally(~S, ~step, ~x, p, k, step(s))),
          tally(~S, ~step, ~x, b, k, run(~S, ~step, p, step(s)))),
        Nat.add(x(k, s), Nat.add(tally(~S, ~step, ~x, p, k, step(s)),
          tally(~S, ~step, ~x, b, k, run(~S, ~step, p, step(s))))),
        nat_add_assoc(x(k, s), tally(~S, ~step, ~x, p, k, step(s)),
          tally(~S, ~step, ~x, b, k, run(~S, ~step, p, step(s))))) :
        {Nat.add(x(k, s), tally(~S, ~step, ~x, Nat.add(p, b), k, step(s))) == _ : Nat}
      Equal.cong(Nat, Nat, n => Nat.add(x(k, s), n),
        tally(~S, ~step, ~x, Nat.add(p, b), k, step(s)),
        Nat.add(tally(~S, ~step, ~x, p, k, step(s)),
          tally(~S, ~step, ~x, b, k, run(~S, ~step, p, step(s)))),
        tally_add(~S, ~step, ~x, p, b, k, step(s)))

law made_add:
  for ~S: Data
  for ~step: S -> S
  for ~out: S -> Nat
  for a: Nat
  for -b: Nat
  for +s: S
  {made(~S, ~step, ~out, Nat.add(a, b), s) ==
   Nat.add(made(~S, ~step, ~out, a, s), made(~S, ~step, ~out, b, run(~S, ~step, a, s))) : Nat}

def made_add(S, step, out, a, b, s):
  match a:
    case 0n:
      {==}
    case 1n+p:
      %Equal.sym(Nat,
        Nat.add(Nat.add(out(s), made(~S, ~step, ~out, p, step(s))),
          made(~S, ~step, ~out, b, run(~S, ~step, p, step(s)))),
        Nat.add(out(s), Nat.add(made(~S, ~step, ~out, p, step(s)),
          made(~S, ~step, ~out, b, run(~S, ~step, p, step(s))))),
        nat_add_assoc(out(s), made(~S, ~step, ~out, p, step(s)),
          made(~S, ~step, ~out, b, run(~S, ~step, p, step(s))))) :
        {Nat.add(out(s), made(~S, ~step, ~out, Nat.add(p, b), step(s))) == _ : Nat}
      Equal.cong(Nat, Nat, n => Nat.add(out(s), n),
        made(~S, ~step, ~out, Nat.add(p, b), step(s)),
        Nat.add(made(~S, ~step, ~out, p, step(s)),
          made(~S, ~step, ~out, b, run(~S, ~step, p, step(s)))),
        made_add(~S, ~step, ~out, p, b, step(s)))

# Repetition
# ----------

# The repeated state returns to itself after one period.
def closes(~S: Data, ~step: S -> S, +i: Nat, -p: Nat, +s: S,
  seen: {run(~S, ~step, i, s) == run(~S, ~step, Nat.add(i, p), s) : S}) ->
    {run(~S, ~step, p, run(~S, ~step, i, s)) == run(~S, ~step, i, s) : S}:
  %run_add(~S, ~step, i, p, s) : {_ == run(~S, ~step, i, s) : S}
  Equal.sym(S, run(~S, ~step, i, s), run(~S, ~step, Nat.add(i, p), s), seen)

def run_loop(~S: Data, ~step: S -> S, k: Nat, +p: Nat, +m: S,
  +loop: {run(~S, ~step, p, m) == m : S}) -> {run(~S, ~step, Nat.mul(k, p), m) == m : S}:
  match k:
    case 0n:
      {==}
    case 1n+j:
      %Equal.sym(S, run(~S, ~step, Nat.add(p, Nat.mul(j, p)), m),
        run(~S, ~step, Nat.mul(j, p), run(~S, ~step, p, m)),
        run_add(~S, ~step, p, Nat.mul(j, p), m)) : {_ == m : S}
      %Equal.sym(S, run(~S, ~step, p, m), m, loop) : {run(~S, ~step, Nat.mul(j, p), _) == m : S}
      run_loop(~S, ~step, j, p, m, loop)

def made_loop(~S: Data, ~step: S -> S, ~out: S -> Nat, k: Nat, +p: Nat, +m: S,
  +loop: {run(~S, ~step, p, m) == m : S}) ->
    {made(~S, ~step, ~out, Nat.mul(k, p), m) == Nat.mul(k, made(~S, ~step, ~out, p, m)) : Nat}:
  match k:
    case 0n:
      {==}
    case 1n+j:
      %Equal.sym(Nat, made(~S, ~step, ~out, Nat.add(p, Nat.mul(j, p)), m),
        Nat.add(made(~S, ~step, ~out, p, m),
          made(~S, ~step, ~out, Nat.mul(j, p), run(~S, ~step, p, m))),
        made_add(~S, ~step, ~out, p, Nat.mul(j, p), m)) :
        {_ == Nat.add(made(~S, ~step, ~out, p, m), Nat.mul(j, made(~S, ~step, ~out, p, m))) : Nat}
      %Equal.sym(S, run(~S, ~step, p, m), m, loop) :
        {Nat.add(made(~S, ~step, ~out, p, m), made(~S, ~step, ~out, Nat.mul(j, p), _)) ==
         Nat.add(made(~S, ~step, ~out, p, m), Nat.mul(j, made(~S, ~step, ~out, p, m))) : Nat}
      Equal.cong(Nat, Nat, n => Nat.add(made(~S, ~step, ~out, p, m), n),
        made(~S, ~step, ~out, Nat.mul(j, p), m), Nat.mul(j, made(~S, ~step, ~out, p, m)),
        made_loop(~S, ~step, ~out, j, p, m, loop))

# The state repeats forever. A zero period is harmless here, so p > 0 is
# only required where a rate is concluded.
law run_cycle:
  for ~S: Data
  for ~step: S -> S
  for +i: Nat
  for +p: Nat
  for +s: S
  for seen: {run(~S, ~step, i, s) == run(~S, ~step, Nat.add(i, p), s) : S}
  for k: Nat
  {run(~S, ~step, Nat.add(i, Nat.mul(k, p)), s) == run(~S, ~step, i, s) : S}

def run_cycle(S, step, i, p, s, seen, k):
  Equal.trans(S, run(~S, ~step, Nat.add(i, Nat.mul(k, p)), s),
    run(~S, ~step, Nat.mul(k, p), run(~S, ~step, i, s)), run(~S, ~step, i, s),
    run_add(~S, ~step, i, Nat.mul(k, p), s),
    run_loop(~S, ~step, k, p, run(~S, ~step, i, s), closes(~S, ~step, i, p, s, seen)))

# Every period delivers the same amount.
law made_cycle:
  for ~S: Data
  for ~step: S -> S
  for ~out: S -> Nat
  for +i: Nat
  for +p: Nat
  for +s: S
  for seen: {run(~S, ~step, i, s) == run(~S, ~step, Nat.add(i, p), s) : S}
  for k: Nat
  {made(~S, ~step, ~out, Nat.add(i, Nat.mul(k, p)), s) ==
   Nat.add(made(~S, ~step, ~out, i, s),
     Nat.mul(k, made(~S, ~step, ~out, p, run(~S, ~step, i, s)))) : Nat}

def made_cycle(S, step, out, i, p, s, seen, k):
  %made_loop(~S, ~step, ~out, k, p, run(~S, ~step, i, s), closes(~S, ~step, i, p, s, seen)) :
    {made(~S, ~step, ~out, Nat.add(i, Nat.mul(k, p)), s) == Nat.add(made(~S, ~step, ~out, i, s), _) : Nat}
  made_add(~S, ~step, ~out, i, Nat.mul(k, p), s)

# Comparing two counters
# ----------------------

def tally_period(~S: Data, ~step: S -> S, ~x: Nat -> S -> Nat, +p: Nat, -d: Nat, +k: Nat, +m: S,
  loop: {run(~S, ~step, p, m) == m : S}) ->
    {tally(~S, ~step, ~x, Nat.add(p, d), k, m) ==
     Nat.add(tally(~S, ~step, ~x, p, k, m), tally(~S, ~step, ~x, d, k, m)) : Nat}:
  %loop : {tally(~S, ~step, ~x, Nat.add(p, d), k, m) ==
    Nat.add(tally(~S, ~step, ~x, p, k, m), tally(~S, ~step, ~x, d, k, _)) : Nat}
  tally_add(~S, ~step, ~x, p, d, k, m)

def tally_loop(~S: Data, ~step: S -> S, ~x: Nat -> S -> Nat, t: Nat, +p: Nat, +k: Nat, +m: S,
  +loop: {run(~S, ~step, p, m) == m : S}) ->
    {tally(~S, ~step, ~x, Nat.mul(t, p), k, m) == Nat.mul(t, tally(~S, ~step, ~x, p, k, m)) : Nat}:
  match t:
    case 0n:
      {==}
    case 1n+j:
      Equal.trans(Nat, tally(~S, ~step, ~x, Nat.add(p, Nat.mul(j, p)), k, m),
        Nat.add(tally(~S, ~step, ~x, p, k, m), tally(~S, ~step, ~x, Nat.mul(j, p), k, m)),
        Nat.add(tally(~S, ~step, ~x, p, k, m), Nat.mul(j, tally(~S, ~step, ~x, p, k, m))),
        tally_period(~S, ~step, ~x, p, Nat.mul(j, p), k, m, loop),
        Equal.cong(Nat, Nat, n => Nat.add(tally(~S, ~step, ~x, p, k, m), n),
          tally(~S, ~step, ~x, Nat.mul(j, p), k, m), Nat.mul(j, tally(~S, ~step, ~x, p, k, m)),
          tally_loop(~S, ~step, ~x, j, p, k, m, loop)))

def tally_grows(~S: Data, ~step: S -> S, ~x: Nat -> S -> Nat, +a: Nat, -b: Nat, +k: Nat, +s: S,
  gap: (&d:Nat -> {Nat.add(a, d) == b : Nat})) ->
    I.covers(tally(~S, ~step, ~x, a, k, s), tally(~S, ~step, ~x, b, k, s)):
  (+d, eq) = gap
  %eq : I.covers(tally(~S, ~step, ~x, a, k, s), tally(~S, ~step, ~x, _, k, s))
  %Equal.sym(Nat, tally(~S, ~step, ~x, Nat.add(a, d), k, s),
    Nat.add(tally(~S, ~step, ~x, a, k, s), tally(~S, ~step, ~x, d, k, run(~S, ~step, a, s))),
    tally_add(~S, ~step, ~x, a, d, k, s)) : I.covers(tally(~S, ~step, ~x, a, k, s), _)
  I.base(tally(~S, ~step, ~x, a, k, s), tally(~S, ~step, ~x, d, k, run(~S, ~step, a, s)))

# n is within the prefix a, or a plus some rest.
def split(+n: Nat, +a: Nat, order: I.covers(n, a) | I.covers(1n+a, n)) ->
    (&d:Nat -> {Nat.add(n, d) == a : Nat}) | (&d:Nat -> {Nat.add(a, d) == n : Nat}):
  match order:
    case Inl{x}:
      Inl{I.slack(n, a, x)}
    case Inr{x}:
      Inr{I.slack(a, n, le_down(a, n, x))}

def rest_fits(+q: Nat, +d: Nat, -n: Nat, f: Nat, eq: {Nat.add(1n+q, d) == n : Nat},
  small: I.covers(n, 1n+f)) -> I.covers(d, f):
  le_trans(d, Nat.add(q, d), f, I.prepend(d, q, d, le_refl(d)),
    (%Equal.sym(Nat, Nat.add(1n+q, d), n, eq) : I.covers(_, 1n+f); small))

def ahead_step(~S: Data, ~step: S -> S, ~x: Nat -> S -> Nat, ~y: Nat -> S -> Nat, +n: Nat, +g: Nat,
  small: I.covers(n, 1n+g),
  +q: Nat, +j: Nat, +k: Nat, +m: S, +loop: {run(~S, ~step, 1n+q, m) == m : S},
  fits: I.covers(tally(~S, ~step, ~x, 1n+q, j, m), tally(~S, ~step, ~y, 1n+q, k, m)),
  +d: Nat, +eq: {Nat.add(1n+q, d) == n : Nat},
  later: @d:Nat -> I.covers(d, g) -> I.covers(tally(~S, ~step, ~x, d, j, m),
    Nat.add(tally(~S, ~step, ~y, d, k, m), tally(~S, ~step, ~x, 1n+q, j, m)))) ->
    I.covers(tally(~S, ~step, ~x, n, j, m),
      Nat.add(tally(~S, ~step, ~y, n, k, m), tally(~S, ~step, ~x, 1n+q, j, m))):
  ih = later(d, rest_fits(q, d, n, g, eq, small))
  %eq : I.covers(tally(~S, ~step, ~x, _, j, m),
    Nat.add(tally(~S, ~step, ~y, _, k, m), tally(~S, ~step, ~x, 1n+q, j, m)))
  %Equal.sym(Nat, tally(~S, ~step, ~x, Nat.add(1n+q, d), j, m),
    Nat.add(tally(~S, ~step, ~x, 1n+q, j, m), tally(~S, ~step, ~x, d, j, m)),
    tally_period(~S, ~step, ~x, 1n+q, d, j, m, loop)) :
    I.covers(_, Nat.add(tally(~S, ~step, ~y, Nat.add(1n+q, d), k, m), tally(~S, ~step, ~x, 1n+q, j, m)))
  %Equal.sym(Nat, tally(~S, ~step, ~y, Nat.add(1n+q, d), k, m),
    Nat.add(tally(~S, ~step, ~y, 1n+q, k, m), tally(~S, ~step, ~y, d, k, m)),
    tally_period(~S, ~step, ~y, 1n+q, d, k, m, loop)) :
    I.covers(Nat.add(tally(~S, ~step, ~x, 1n+q, j, m), tally(~S, ~step, ~x, d, j, m)),
      Nat.add(_, tally(~S, ~step, ~x, 1n+q, j, m)))
  %Equal.sym(Nat,
    Nat.add(Nat.add(tally(~S, ~step, ~y, 1n+q, k, m), tally(~S, ~step, ~y, d, k, m)),
      tally(~S, ~step, ~x, 1n+q, j, m)),
    Nat.add(tally(~S, ~step, ~y, 1n+q, k, m),
      Nat.add(tally(~S, ~step, ~y, d, k, m), tally(~S, ~step, ~x, 1n+q, j, m))),
    nat_add_assoc(tally(~S, ~step, ~y, 1n+q, k, m), tally(~S, ~step, ~y, d, k, m),
      tally(~S, ~step, ~x, 1n+q, j, m))) :
    I.covers(Nat.add(tally(~S, ~step, ~x, 1n+q, j, m), tally(~S, ~step, ~x, d, j, m)), _)
  I.combine(tally(~S, ~step, ~x, 1n+q, j, m), tally(~S, ~step, ~y, 1n+q, k, m),
    tally(~S, ~step, ~x, d, j, m),
    Nat.add(tally(~S, ~step, ~y, d, k, m), tally(~S, ~step, ~x, 1n+q, j, m)), fits, ih)

def ahead_by(~S: Data, ~step: S -> S, ~x: Nat -> S -> Nat, ~y: Nat -> S -> Nat, +n: Nat, +g: Nat,
  small: I.covers(n, 1n+g),
  +q: Nat, +j: Nat, +k: Nat, +m: S, +loop: {run(~S, ~step, 1n+q, m) == m : S},
  fits: I.covers(tally(~S, ~step, ~x, 1n+q, j, m), tally(~S, ~step, ~y, 1n+q, k, m)),
  part: (&d:Nat -> {Nat.add(n, d) == 1n+q : Nat}) | (&d:Nat -> {Nat.add(1n+q, d) == n : Nat}),
  later: @d:Nat -> I.covers(d, g) -> I.covers(tally(~S, ~step, ~x, d, j, m),
    Nat.add(tally(~S, ~step, ~y, d, k, m), tally(~S, ~step, ~x, 1n+q, j, m)))) ->
    I.covers(tally(~S, ~step, ~x, n, j, m),
      Nat.add(tally(~S, ~step, ~y, n, k, m), tally(~S, ~step, ~x, 1n+q, j, m))):
  match part:
    case Inl{gap}:
      I.prepend(tally(~S, ~step, ~x, n, j, m), tally(~S, ~step, ~y, n, k, m),
        tally(~S, ~step, ~x, 1n+q, j, m), tally_grows(~S, ~step, ~x, n, 1n+q, j, m, gap))
    case Inr{rest}:
      (d, eq) = rest
      ahead_step(~S, ~step, ~x, ~y, n, g, small, q, j, k, m, loop, fits, d, eq, later)

# From a repeating state with x <= y over one period, x never leads y by more
# than one period of x. The fuel f only bounds n; it always suffices.
def ahead(~S: Data, ~step: S -> S, ~x: Nat -> S -> Nat, ~y: Nat -> S -> Nat, f: Nat, +n: Nat,
  +small: I.covers(n, f), +q: Nat, +j: Nat, +k: Nat, +m: S,
  +loop: {run(~S, ~step, 1n+q, m) == m : S},
  +fits: I.covers(tally(~S, ~step, ~x, 1n+q, j, m), tally(~S, ~step, ~y, 1n+q, k, m))) ->
    I.covers(tally(~S, ~step, ~x, n, j, m),
      Nat.add(tally(~S, ~step, ~y, n, k, m), tally(~S, ~step, ~x, 1n+q, j, m))):
  match f:
    case 0n:
      match n:
        case 0n:
          Unit{}
        case 1n+r:
          match small:
    case 1n++g:
      ahead_by(~S, ~step, ~x, ~y, n, g, small, q, j, k, m, loop, fits,
        split(n, 1n+q, le_order(n, 1n+q)),
        d => fit => ahead(~S, ~step, ~x, ~y, g, d, fit, q, j, k, m, loop, fits))

# x stays within a constant of y from any start that reaches the cycle.
def follows(~S: Data, ~step: S -> S, ~x: Nat -> S -> Nat, ~y: Nat -> S -> Nat, +i: Nat, +q: Nat,
  +j: Nat, +k: Nat, +s: S,
  +loop: {run(~S, ~step, 1n+q, run(~S, ~step, i, s)) == run(~S, ~step, i, s) : S},
  +fits: I.covers(tally(~S, ~step, ~x, 1n+q, j, run(~S, ~step, i, s)),
    tally(~S, ~step, ~y, 1n+q, k, run(~S, ~step, i, s))),
  +n: Nat, part: (&d:Nat -> {Nat.add(n, d) == i : Nat}) | (&d:Nat -> {Nat.add(i, d) == n : Nat})) ->
    I.covers(tally(~S, ~step, ~x, n, j, s), Nat.add(tally(~S, ~step, ~y, n, k, s),
      Nat.add(tally(~S, ~step, ~x, i, j, s), tally(~S, ~step, ~x, 1n+q, j, run(~S, ~step, i, s))))):
  match part:
    case Inl{gap}:
      I.prepend(tally(~S, ~step, ~x, n, j, s), tally(~S, ~step, ~y, n, k, s),
        Nat.add(tally(~S, ~step, ~x, i, j, s), tally(~S, ~step, ~x, 1n+q, j, run(~S, ~step, i, s))),
        le_trans(tally(~S, ~step, ~x, n, j, s), tally(~S, ~step, ~x, i, j, s),
          Nat.add(tally(~S, ~step, ~x, i, j, s), tally(~S, ~step, ~x, 1n+q, j, run(~S, ~step, i, s))),
          tally_grows(~S, ~step, ~x, n, i, j, s, gap),
          I.base(tally(~S, ~step, ~x, i, j, s), tally(~S, ~step, ~x, 1n+q, j, run(~S, ~step, i, s)))))
    case Inr{rest}:
      (+d, eq) = rest
      %eq : I.covers(tally(~S, ~step, ~x, _, j, s), Nat.add(tally(~S, ~step, ~y, _, k, s),
        Nat.add(tally(~S, ~step, ~x, i, j, s), tally(~S, ~step, ~x, 1n+q, j, run(~S, ~step, i, s)))))
      %Equal.sym(Nat, tally(~S, ~step, ~x, Nat.add(i, d), j, s),
        Nat.add(tally(~S, ~step, ~x, i, j, s), tally(~S, ~step, ~x, d, j, run(~S, ~step, i, s))),
        tally_add(~S, ~step, ~x, i, d, j, s)) :
        I.covers(_, Nat.add(tally(~S, ~step, ~y, Nat.add(i, d), k, s),
          Nat.add(tally(~S, ~step, ~x, i, j, s), tally(~S, ~step, ~x, 1n+q, j, run(~S, ~step, i, s)))))
      %Equal.sym(Nat, tally(~S, ~step, ~y, Nat.add(i, d), k, s),
        Nat.add(tally(~S, ~step, ~y, i, k, s), tally(~S, ~step, ~y, d, k, run(~S, ~step, i, s))),
        tally_add(~S, ~step, ~y, i, d, k, s)) :
        I.covers(Nat.add(tally(~S, ~step, ~x, i, j, s), tally(~S, ~step, ~x, d, j, run(~S, ~step, i, s))),
          Nat.add(_, Nat.add(tally(~S, ~step, ~x, i, j, s),
            tally(~S, ~step, ~x, 1n+q, j, run(~S, ~step, i, s)))))
      %nat_swap(tally(~S, ~step, ~y, i, k, s), tally(~S, ~step, ~x, i, j, s),
        tally(~S, ~step, ~y, d, k, run(~S, ~step, i, s)),
        tally(~S, ~step, ~x, 1n+q, j, run(~S, ~step, i, s))) :
        I.covers(Nat.add(tally(~S, ~step, ~x, i, j, s), tally(~S, ~step, ~x, d, j, run(~S, ~step, i, s))), _)
      I.combine(tally(~S, ~step, ~x, i, j, s),
        Nat.add(tally(~S, ~step, ~y, i, k, s), tally(~S, ~step, ~x, i, j, s)),
        tally(~S, ~step, ~x, d, j, run(~S, ~step, i, s)),
        Nat.add(tally(~S, ~step, ~y, d, k, run(~S, ~step, i, s)),
          tally(~S, ~step, ~x, 1n+q, j, run(~S, ~step, i, s))),
        I.prepend(tally(~S, ~step, ~x, i, j, s), tally(~S, ~step, ~y, i, k, s),
          tally(~S, ~step, ~x, i, j, s), le_refl(tally(~S, ~step, ~x, i, j, s))),
        ahead(~S, ~step, ~x, ~y, d, d, le_refl(d), q, j, k, run(~S, ~step, i, s), loop, fits))

# After a + c + 1 periods, each gaining at least one, the lead g beats a head
# start a by more than c.
def outgrows(+a: Nat, +c: Nat, +y: Nat, +x: Nat, +g: Nat, less: I.covers(1n+y, x)) ->
    I.covers(1n+Nat.add(Nat.add(a, Nat.mul(1n+Nat.add(a, c), y)), c),
      Nat.add(g, Nat.mul(1n+Nat.add(a, c), x))):
  I.prepend(1n+Nat.add(Nat.add(a, Nat.mul(1n+Nat.add(a, c), y)), c), g,
    Nat.mul(1n+Nat.add(a, c), x),
    (%Equal.sym(Nat, Nat.add(Nat.add(a, Nat.mul(1n+Nat.add(a, c), y)), c),
       Nat.add(Nat.add(a, c), Nat.mul(1n+Nat.add(a, c), y)),
       nat_right(a, Nat.mul(1n+Nat.add(a, c), y), c)) :
       I.covers(1n+_, Nat.mul(1n+Nat.add(a, c), x))
     %nat_mul_succ(1n+Nat.add(a, c), y) : I.covers(_, Nat.mul(1n+Nat.add(a, c), x))
     le_scale(1n+Nat.add(a, c), 1n+y, x, less)))

# If x gains on y each period, it leads by more than any constant c.
def escapes(~S: Data, ~step: S -> S, ~x: Nat -> S -> Nat, ~y: Nat -> S -> Nat, +i: Nat, +p: Nat,
  +j: Nat, +k: Nat, +s: S,
  +loop: {run(~S, ~step, p, run(~S, ~step, i, s)) == run(~S, ~step, i, s) : S},
  less: I.covers(1n+tally(~S, ~step, ~y, p, k, run(~S, ~step, i, s)),
    tally(~S, ~step, ~x, p, j, run(~S, ~step, i, s))), +c: Nat, +t: Nat,
  +enough: {t == 1n+Nat.add(tally(~S, ~step, ~y, i, k, s), c) : Nat}) ->
    I.covers(1n+Nat.add(tally(~S, ~step, ~y, Nat.add(i, Nat.mul(t, p)), k, s), c),
      tally(~S, ~step, ~x, Nat.add(i, Nat.mul(t, p)), j, s)):
  %Equal.sym(Nat, tally(~S, ~step, ~y, Nat.add(i, Nat.mul(t, p)), k, s),
    Nat.add(tally(~S, ~step, ~y, i, k, s), tally(~S, ~step, ~y, Nat.mul(t, p), k, run(~S, ~step, i, s))),
    tally_add(~S, ~step, ~y, i, Nat.mul(t, p), k, s)) :
    I.covers(1n+Nat.add(_, c), tally(~S, ~step, ~x, Nat.add(i, Nat.mul(t, p)), j, s))
  %Equal.sym(Nat, tally(~S, ~step, ~x, Nat.add(i, Nat.mul(t, p)), j, s),
    Nat.add(tally(~S, ~step, ~x, i, j, s), tally(~S, ~step, ~x, Nat.mul(t, p), j, run(~S, ~step, i, s))),
    tally_add(~S, ~step, ~x, i, Nat.mul(t, p), j, s)) :
    I.covers(1n+Nat.add(Nat.add(tally(~S, ~step, ~y, i, k, s),
      tally(~S, ~step, ~y, Nat.mul(t, p), k, run(~S, ~step, i, s))), c), _)
  %Equal.sym(Nat, tally(~S, ~step, ~y, Nat.mul(t, p), k, run(~S, ~step, i, s)),
    Nat.mul(t, tally(~S, ~step, ~y, p, k, run(~S, ~step, i, s))),
    tally_loop(~S, ~step, ~y, t, p, k, run(~S, ~step, i, s), loop)) :
    I.covers(1n+Nat.add(Nat.add(tally(~S, ~step, ~y, i, k, s), _), c),
      Nat.add(tally(~S, ~step, ~x, i, j, s), tally(~S, ~step, ~x, Nat.mul(t, p), j, run(~S, ~step, i, s))))
  %Equal.sym(Nat, tally(~S, ~step, ~x, Nat.mul(t, p), j, run(~S, ~step, i, s)),
    Nat.mul(t, tally(~S, ~step, ~x, p, j, run(~S, ~step, i, s))),
    tally_loop(~S, ~step, ~x, t, p, j, run(~S, ~step, i, s), loop)) :
    I.covers(1n+Nat.add(Nat.add(tally(~S, ~step, ~y, i, k, s),
      Nat.mul(t, tally(~S, ~step, ~y, p, k, run(~S, ~step, i, s)))), c),
      Nat.add(tally(~S, ~step, ~x, i, j, s), _))
  %Equal.sym(Nat, t, 1n+Nat.add(tally(~S, ~step, ~y, i, k, s), c), enough) :
    I.covers(1n+Nat.add(Nat.add(tally(~S, ~step, ~y, i, k, s),
      Nat.mul(_, tally(~S, ~step, ~y, p, k, run(~S, ~step, i, s)))), c),
      Nat.add(tally(~S, ~step, ~x, i, j, s),
        Nat.mul(_, tally(~S, ~step, ~x, p, j, run(~S, ~step, i, s)))))
  outgrows(tally(~S, ~step, ~y, i, k, s), c, tally(~S, ~step, ~y, p, k, run(~S, ~step, i, s)),
    tally(~S, ~step, ~x, p, j, run(~S, ~step, i, s)), tally(~S, ~step, ~x, i, j, s), less)

# Rates of one machine
# --------------------

def flat_tally(~S: Data, ~step: S -> S, n: Nat, +num: Nat, +s: S) ->
    {tally(~S, ~step, ~(k => t => k), n, num, s) == Nat.mul(num, n) : Nat}:
  match n:
    case 0n:
      Equal.sym(Nat, Nat.mul(num, 0n), 0n, nat_mul_zero(num))
    case 1n++p:
      %Equal.sym(Nat, Nat.mul(num, 1n+p), Nat.add(num, Nat.mul(num, p)), nat_mul_succ(num, p)) :
        {Nat.add(num, tally(~S, ~step, ~(k => t => k), p, num, step(s))) == _ : Nat}
      Equal.cong(Nat, Nat, n => Nat.add(num, n), tally(~S, ~step, ~(k => t => k), p, num, step(s)),
        Nat.mul(num, p), flat_tally(~S, ~step, p, num, step(s)))

def made_tally(~S: Data, ~step: S -> S, ~out: S -> Nat, n: Nat, +den: Nat, +s: S) ->
    {tally(~S, ~step, ~(k => t => Nat.mul(k, out(t))), n, den, s) ==
      Nat.mul(den, made(~S, ~step, ~out, n, s)) : Nat}:
  match n:
    case 0n:
      Equal.sym(Nat, Nat.mul(den, 0n), 0n, nat_mul_zero(den))
    case 1n++p:
      %Equal.sym(Nat, Nat.mul(den, Nat.add(out(s), made(~S, ~step, ~out, p, step(s)))),
        Nat.add(Nat.mul(den, out(s)), Nat.mul(den, made(~S, ~step, ~out, p, step(s)))),
        nat_mul_add(den, out(s), made(~S, ~step, ~out, p, step(s)))) :
        {Nat.add(Nat.mul(den, out(s)), tally(~S, ~step, ~(k => t => Nat.mul(k, out(t))), p, den, step(s))) ==
          _ : Nat}
      Equal.cong(Nat, Nat, n => Nat.add(Nat.mul(den, out(s)), n),
        tally(~S, ~step, ~(k => t => Nat.mul(k, out(t))), p, den, step(s)),
        Nat.mul(den, made(~S, ~step, ~out, p, step(s))), made_tally(~S, ~step, ~out, p, den, step(s)))

def keeps_at(~S: Data, ~step: S -> S, ~out: S -> Nat, +num: Nat, +den: Nat, +i: Nat, +q: Nat, +s: S,
  +loop: {run(~S, ~step, 1n+q, run(~S, ~step, i, s)) == run(~S, ~step, i, s) : S},
  fits: I.covers(Nat.mul(num, 1n+q), Nat.mul(den, made(~S, ~step, ~out, 1n+q, run(~S, ~step, i, s)))),
  +n: Nat) ->
    I.covers(Nat.mul(num, n), Nat.add(Nat.mul(den, made(~S, ~step, ~out, n, s)),
      Nat.add(tally(~S, ~step, ~(k => t => k), i, num, s),
        tally(~S, ~step, ~(k => t => k), 1n+q, num, run(~S, ~step, i, s))))):
  %flat_tally(~S, ~step, n, num, s) : I.covers(_, Nat.add(Nat.mul(den, made(~S, ~step, ~out, n, s)),
    Nat.add(tally(~S, ~step, ~(k => t => k), i, num, s),
      tally(~S, ~step, ~(k => t => k), 1n+q, num, run(~S, ~step, i, s)))))
  %made_tally(~S, ~step, ~out, n, den, s) : I.covers(tally(~S, ~step, ~(k => t => k), n, num, s), Nat.add(_,
    Nat.add(tally(~S, ~step, ~(k => t => k), i, num, s),
      tally(~S, ~step, ~(k => t => k), 1n+q, num, run(~S, ~step, i, s)))))
  follows(~S, ~step, ~(k => t => k), ~(k => t => Nat.mul(k, out(t))), i, q, num, den, s, loop,
    (%Equal.sym(Nat, tally(~S, ~step, ~(k => t => k), 1n+q, num, run(~S, ~step, i, s)), Nat.mul(num, 1n+q),
      flat_tally(~S, ~step, 1n+q, num, run(~S, ~step, i, s))) :
       I.covers(_, tally(~S, ~step, ~(k => t => Nat.mul(k, out(t))), 1n+q, den, run(~S, ~step, i, s)))
     %Equal.sym(Nat, tally(~S, ~step, ~(k => t => Nat.mul(k, out(t))), 1n+q, den, run(~S, ~step, i, s)),
       Nat.mul(den, made(~S, ~step, ~out, 1n+q, run(~S, ~step, i, s))),
       made_tally(~S, ~step, ~out, 1n+q, den, run(~S, ~step, i, s))) : I.covers(Nat.mul(num, 1n+q), _)
     fits), n, split(n, i, le_order(n, i)))

# num * p <= den * g, with g the output of one period, sustains num / den.
law keeps_rate:
  for ~S: Data
  for ~step: S -> S
  for ~out: S -> Nat
  for +num: Nat
  for +den: Nat
  for +i: Nat
  for +p: Nat
  for +s: S
  for pos: I.covers(1n, p)
  for seen: {run(~S, ~step, i, s) == run(~S, ~step, Nat.add(i, p), s) : S}
  for fits: I.covers(Nat.mul(num, p), Nat.mul(den, made(~S, ~step, ~out, p, run(~S, ~step, i, s))))
  sustained(~S, ~step, ~out, num, den, s)

def keeps_rate(S, step, out, num, den, i, p, s, pos, seen, fits):
  match p:
    case 0n:
      match pos:
    case 1n++q:
      +loop = {closes(~S, ~step, i, 1n+q, s, seen) : {run(~S, ~step, 1n+q, run(~S, ~step, i, s)) ==
        run(~S, ~step, i, s) : S}}
      (Nat.add(tally(~S, ~step, ~(k => t => k), i, num, s),
        tally(~S, ~step, ~(k => t => k), 1n+q, num, run(~S, ~step, i, s))),
       n => keeps_at(~S, ~step, ~out, num, den, i, q, s, loop, fits, n))

# den * g < num * p: the deficit exceeds every constant c at some horizon.
law misses_rate_by:
  for ~S: Data
  for ~step: S -> S
  for ~out: S -> Nat
  for +num: Nat
  for +den: Nat
  for +i: Nat
  for +p: Nat
  for +s: S
  for seen: {run(~S, ~step, i, s) == run(~S, ~step, Nat.add(i, p), s) : S}
  for less: I.covers(1n+Nat.mul(den, made(~S, ~step, ~out, p, run(~S, ~step, i, s))), Nat.mul(num, p))
  for +c: Nat
  exs n: Nat
  I.covers(1n+Nat.add(Nat.mul(den, made(~S, ~step, ~out, n, s)), c), Nat.mul(num, n))

def misses_rate_by(S, step, out, num, den, i, p, s, seen, less, c):
  +t = {1n+Nat.add(tally(~S, ~step, ~(k => t => Nat.mul(k, out(t))), i, den, s), c) : Nat}
  +n = {Nat.add(i, Nat.mul(t, p)) : Nat}
  (n,
   (%made_tally(~S, ~step, ~out, n, den, s) : I.covers(1n+Nat.add(_, c), Nat.mul(num, n))
    %flat_tally(~S, ~step, n, num, s) :
      I.covers(1n+Nat.add(tally(~S, ~step, ~(k => t => Nat.mul(k, out(t))), n, den, s), c), _)
    escapes(~S, ~step, ~(k => t => k), ~(k => t => Nat.mul(k, out(t))), i, p, num, den, s,
      closes(~S, ~step, i, p, s, seen),
      (%Equal.sym(Nat, tally(~S, ~step, ~(k => t => Nat.mul(k, out(t))), p, den, run(~S, ~step, i, s)),
        Nat.mul(den, made(~S, ~step, ~out, p, run(~S, ~step, i, s))),
         made_tally(~S, ~step, ~out, p, den, run(~S, ~step, i, s))) : I.covers(1n+_,
           tally(~S, ~step, ~(k => t => k), p, num, run(~S, ~step, i, s)))
       %Equal.sym(Nat, tally(~S, ~step, ~(k => t => k), p, num, run(~S, ~step, i, s)), Nat.mul(num, p),
         flat_tally(~S, ~step, p, num, run(~S, ~step, i, s))) :
         I.covers(1n+Nat.mul(den, made(~S, ~step, ~out, p, run(~S, ~step, i, s))), _)
       less), c, t, {==})))

def misses_rate_clash(~S: Data, ~step: S -> S, ~out: S -> Nat, +num: Nat, +den: Nat, +s: S, +c: Nat,
  holds: @n:Nat -> I.covers(Nat.mul(num, n), Nat.add(Nat.mul(den, made(~S, ~step, ~out, n, s)), c)),
  gap: (&n:Nat -> I.covers(1n+Nat.add(Nat.mul(den, made(~S, ~step, ~out, n, s)), c),
    Nat.mul(num, n)))) -> Empty:
  (+n, more) = gap
  le_clash(Nat.add(Nat.mul(den, made(~S, ~step, ~out, n, s)), c),
    le_trans(1n+Nat.add(Nat.mul(den, made(~S, ~step, ~out, n, s)), c),
    Nat.mul(num, n), Nat.add(Nat.mul(den, made(~S, ~step, ~out, n, s)), c), more, holds(n)))

law misses_rate:
  for ~S: Data
  for ~step: S -> S
  for ~out: S -> Nat
  for +num: Nat
  for +den: Nat
  for +i: Nat
  for +p: Nat
  for +s: S
  for seen: {run(~S, ~step, i, s) == run(~S, ~step, Nat.add(i, p), s) : S}
  for less: I.covers(1n+Nat.mul(den, made(~S, ~step, ~out, p, run(~S, ~step, i, s))), Nat.mul(num, p))
  for claim: sustained(~S, ~step, ~out, num, den, s)
  Empty

def misses_rate(S, step, out, num, den, i, p, s, seen, less, claim):
  (+c, holds) = claim
  misses_rate_clash(~S, ~step, ~out, num, den, s, c, holds,
    misses_rate_by(~S, ~step, ~out, num, den, i, p, s, seen, less, c))

def within_at(~S: Data, ~step: S -> S, ~out: S -> Nat, +num: Nat, +den: Nat, +i: Nat, +q: Nat, +s: S,
  +loop: {run(~S, ~step, 1n+q, run(~S, ~step, i, s)) == run(~S, ~step, i, s) : S},
  fits: I.covers(Nat.mul(den, made(~S, ~step, ~out, 1n+q, run(~S, ~step, i, s))), Nat.mul(num, 1n+q)),
  +n: Nat) ->
    I.covers(Nat.mul(den, made(~S, ~step, ~out, n, s)), Nat.add(Nat.mul(num, n),
      Nat.add(tally(~S, ~step, ~(k => t => Nat.mul(k, out(t))), i, den, s),
        tally(~S, ~step, ~(k => t => Nat.mul(k, out(t))), 1n+q, den, run(~S, ~step, i, s))))):
  %made_tally(~S, ~step, ~out, n, den, s) : I.covers(_, Nat.add(Nat.mul(num, n),
    Nat.add(tally(~S, ~step, ~(k => t => Nat.mul(k, out(t))), i, den, s),
      tally(~S, ~step, ~(k => t => Nat.mul(k, out(t))), 1n+q, den, run(~S, ~step, i, s)))))
  %flat_tally(~S, ~step, n, num, s) :
    I.covers(tally(~S, ~step, ~(k => t => Nat.mul(k, out(t))), n, den, s), Nat.add(_,
    Nat.add(tally(~S, ~step, ~(k => t => Nat.mul(k, out(t))), i, den, s),
      tally(~S, ~step, ~(k => t => Nat.mul(k, out(t))), 1n+q, den, run(~S, ~step, i, s)))))
  follows(~S, ~step, ~(k => t => Nat.mul(k, out(t))), ~(k => t => k), i, q, den, num, s, loop,
    (%Equal.sym(Nat, tally(~S, ~step, ~(k => t => Nat.mul(k, out(t))), 1n+q, den, run(~S, ~step, i, s)),
      Nat.mul(den, made(~S, ~step, ~out, 1n+q, run(~S, ~step, i, s))),
      made_tally(~S, ~step, ~out, 1n+q, den, run(~S, ~step, i, s))) :
       I.covers(_, tally(~S, ~step, ~(k => t => k), 1n+q, num, run(~S, ~step, i, s)))
     %Equal.sym(Nat, tally(~S, ~step, ~(k => t => k), 1n+q, num, run(~S, ~step, i, s)), Nat.mul(num, 1n+q),
       flat_tally(~S, ~step, 1n+q, num, run(~S, ~step, i, s))) : I.covers(Nat.mul(den,
         made(~S, ~step, ~out, 1n+q, run(~S, ~step, i, s))), _)
     fits), n, split(n, i, le_order(n, i)))

# den * g <= num * p keeps consumption within the budget num / den.
law keeps_budget:
  for ~S: Data
  for ~step: S -> S
  for ~out: S -> Nat
  for +num: Nat
  for +den: Nat
  for +i: Nat
  for +p: Nat
  for +s: S
  for pos: I.covers(1n, p)
  for seen: {run(~S, ~step, i, s) == run(~S, ~step, Nat.add(i, p), s) : S}
  for fits: I.covers(Nat.mul(den, made(~S, ~step, ~out, p, run(~S, ~step, i, s))), Nat.mul(num, p))
  bounded(~S, ~step, ~out, num, den, s)

def keeps_budget(S, step, out, num, den, i, p, s, pos, seen, fits):
  match p:
    case 0n:
      match pos:
    case 1n++q:
      +loop = {closes(~S, ~step, i, 1n+q, s, seen) : {run(~S, ~step, 1n+q, run(~S, ~step, i, s)) ==
        run(~S, ~step, i, s) : S}}
      (Nat.add(tally(~S, ~step, ~(k => t => Nat.mul(k, out(t))), i, den, s),
        tally(~S, ~step, ~(k => t => Nat.mul(k, out(t))), 1n+q, den, run(~S, ~step, i, s))),
       n => within_at(~S, ~step, ~out, num, den, i, q, s, loop, fits, n))

# num * p < den * g: consumption exceeds the budget by more than every c.
law breaks_budget_by:
  for ~S: Data
  for ~step: S -> S
  for ~out: S -> Nat
  for +num: Nat
  for +den: Nat
  for +i: Nat
  for +p: Nat
  for +s: S
  for seen: {run(~S, ~step, i, s) == run(~S, ~step, Nat.add(i, p), s) : S}
  for less: I.covers(1n+Nat.mul(num, p), Nat.mul(den, made(~S, ~step, ~out, p, run(~S, ~step, i, s))))
  for +c: Nat
  exs n: Nat
  I.covers(1n+Nat.add(Nat.mul(num, n), c), Nat.mul(den, made(~S, ~step, ~out, n, s)))

def breaks_budget_by(S, step, out, num, den, i, p, s, seen, less, c):
  +t = {1n+Nat.add(tally(~S, ~step, ~(k => t => k), i, num, s), c) : Nat}
  +n = {Nat.add(i, Nat.mul(t, p)) : Nat}
  (n,
   (%flat_tally(~S, ~step, n, num, s) : I.covers(1n+Nat.add(_, c), Nat.mul(den, made(~S, ~step, ~out, n, s)))
    %made_tally(~S, ~step, ~out, n, den, s) :
      I.covers(1n+Nat.add(tally(~S, ~step, ~(k => t => k), n, num, s), c), _)
    escapes(~S, ~step, ~(k => t => Nat.mul(k, out(t))), ~(k => t => k), i, p, den, num, s,
      closes(~S, ~step, i, p, s, seen),
      (%Equal.sym(Nat, tally(~S, ~step, ~(k => t => k), p, num, run(~S, ~step, i, s)), Nat.mul(num, p),
         flat_tally(~S, ~step, p, num, run(~S, ~step, i, s))) : I.covers(1n+_,
           tally(~S, ~step, ~(k => t => Nat.mul(k, out(t))), p, den, run(~S, ~step, i, s)))
       %Equal.sym(Nat, tally(~S, ~step, ~(k => t => Nat.mul(k, out(t))), p, den, run(~S, ~step, i, s)),
         Nat.mul(den, made(~S, ~step, ~out, p, run(~S, ~step, i, s))),
         made_tally(~S, ~step, ~out, p, den, run(~S, ~step, i, s))) :
         I.covers(1n+Nat.mul(num, p), _)
       less), c, t, {==})))

def breaks_budget_clash(~S: Data, ~step: S -> S, ~out: S -> Nat, +num: Nat, +den: Nat, +s: S, +c: Nat,
  holds: @n:Nat -> I.covers(Nat.mul(den, made(~S, ~step, ~out, n, s)), Nat.add(Nat.mul(num, n), c)),
  gap: (&n:Nat -> I.covers(1n+Nat.add(Nat.mul(num, n), c),
    Nat.mul(den, made(~S, ~step, ~out, n, s))))) -> Empty:
  (+n, more) = gap
  le_clash(Nat.add(Nat.mul(num, n), c), le_trans(1n+Nat.add(Nat.mul(num, n), c),
    Nat.mul(den, made(~S, ~step, ~out, n, s)), Nat.add(Nat.mul(num, n), c), more, holds(n)))

law breaks_budget:
  for ~S: Data
  for ~step: S -> S
  for ~out: S -> Nat
  for +num: Nat
  for +den: Nat
  for +i: Nat
  for +p: Nat
  for +s: S
  for seen: {run(~S, ~step, i, s) == run(~S, ~step, Nat.add(i, p), s) : S}
  for less: I.covers(1n+Nat.mul(num, p), Nat.mul(den, made(~S, ~step, ~out, p, run(~S, ~step, i, s))))
  for claim: bounded(~S, ~step, ~out, num, den, s)
  Empty

def breaks_budget(S, step, out, num, den, i, p, s, seen, less, claim):
  (+c, holds) = claim
  breaks_budget_clash(~S, ~step, ~out, num, den, s, c, holds,
    breaks_budget_by(~S, ~step, ~out, num, den, i, p, s, seen, less, c))

def decide_rate_from(~S: Data, ~step: S -> S, ~out: S -> Nat, +num: Nat, +den: Nat, +i: Nat, +p: Nat, +s: S,
  pos: I.covers(1n, p), seen: {run(~S, ~step, i, s) == run(~S, ~step, Nat.add(i, p), s) : S},
  order: I.covers(Nat.mul(num, p),
    Nat.mul(den, made(~S, ~step, ~out, p, run(~S, ~step, i, s)))) | I.covers(1n+Nat.mul(den,
    made(~S, ~step, ~out, p, run(~S, ~step, i, s))), Nat.mul(num, p))) ->
    sustained(~S, ~step, ~out, num, den, s) | (sustained(~S, ~step, ~out, num, den, s) -> Empty):
  match order:
    case Inl{fits}:
      Inl{keeps_rate(~S, ~step, ~out, num, den, i, p, s, pos, seen, fits)}
    case Inr{less}:
      Inr{claim => misses_rate(~S, ~step, ~out, num, den, i, p, s, seen, less, claim)}

# Any supplied cycle settles the rate exactly, whichever cycle it is.
law decide_rate:
  for ~S: Data
  for ~step: S -> S
  for ~out: S -> Nat
  for +num: Nat
  for +den: Nat
  for +i: Nat
  for +p: Nat
  for +s: S
  for pos: I.covers(1n, p)
  for seen: {run(~S, ~step, i, s) == run(~S, ~step, Nat.add(i, p), s) : S}
  sustained(~S, ~step, ~out, num, den, s) | (sustained(~S, ~step, ~out, num, den, s) -> Empty)

def decide_rate(S, step, out, num, den, i, p, s, pos, seen):
  decide_rate_from(~S, ~step, ~out, num, den, i, p, s, pos, seen,
    le_order(Nat.mul(num, p), Nat.mul(den, made(~S, ~step, ~out, p, run(~S, ~step, i, s)))))

def decide_budget_from(~S: Data, ~step: S -> S, ~out: S -> Nat, +num: Nat, +den: Nat, +i: Nat, +p: Nat, +s: S,
  pos: I.covers(1n, p), seen: {run(~S, ~step, i, s) == run(~S, ~step, Nat.add(i, p), s) : S},
  order: I.covers(Nat.mul(den, made(~S, ~step, ~out, p, run(~S, ~step, i, s))),
    Nat.mul(num, p)) | I.covers(1n+Nat.mul(num, p),
    Nat.mul(den, made(~S, ~step, ~out, p, run(~S, ~step, i, s))))) ->
    bounded(~S, ~step, ~out, num, den, s) | (bounded(~S, ~step, ~out, num, den, s) -> Empty):
  match order:
    case Inl{fits}:
      Inl{keeps_budget(~S, ~step, ~out, num, den, i, p, s, pos, seen, fits)}
    case Inr{less}:
      Inr{claim => breaks_budget(~S, ~step, ~out, num, den, i, p, s, seen, less, claim)}

# And the budget.
law decide_budget:
  for ~S: Data
  for ~step: S -> S
  for ~out: S -> Nat
  for +num: Nat
  for +den: Nat
  for +i: Nat
  for +p: Nat
  for +s: S
  for pos: I.covers(1n, p)
  for seen: {run(~S, ~step, i, s) == run(~S, ~step, Nat.add(i, p), s) : S}
  bounded(~S, ~step, ~out, num, den, s) | (bounded(~S, ~step, ~out, num, den, s) -> Empty)

def decide_budget(S, step, out, num, den, i, p, s, pos, seen):
  decide_budget_from(~S, ~step, ~out, num, den, i, p, s, pos, seen,
    le_order(Nat.mul(den, made(~S, ~step, ~out, p, run(~S, ~step, i, s))), Nat.mul(num, p)))
