import Base
import ../Inventory.bend as I

# A deterministic machine whose reachable states are numbered below a bound
# must repeat a state, and `find` returns the first repeat, always.
#
# Compiled Nats are eager and stop at 2^48-1, so a real bound cannot even be
# constructed. Nothing here evaluates it: the search is Brent's (constant
# memory), its measure is the number of doublings, and every use of the bound
# sits behind a thunk that is forced only in branches proved impossible.

# Local Nat facts. covers(a, b) is a <= b.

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

def le_antisym(a: Nat, b: Nat, x: I.covers(a, b), y: I.covers(b, a)) -> {a == b : Nat}:
  match a:
    case 0n:
      match b:
        case 0n:
          {==}
        case 1n+q:
          match y:
    case 1n+p:
      match b:
        case 0n:
          match x:
        case 1n+q:
          Equal.cong(Nat, Nat, n => 1n+n, p, q, le_antisym(p, q, x, y))

def split(a: Nat, b: Nat) -> I.covers(1n+a, b) | I.covers(b, a):
  match a:
    case 0n:
      match b:
        case 0n:
          Inr{Unit{}}
        case 1n+q:
          Inl{Unit{}}
    case 1n+p:
      match b:
        case 0n:
          Inr{Unit{}}
        case 1n+q:
          split(p, q)

# Drop a common left summand.
def cancel(p: Nat, -d: Nat, -n: Nat, x: I.covers(1n+Nat.add(p, d), Nat.add(p, n))) ->
    I.covers(1n+d, n):
  match p:
    case 0n:
      x
    case 1n+q:
      cancel(q, d, n, x)

def below_sum(a: Nat, -b: Nat) -> I.covers(1n+a, Nat.add(a, 1n+b)):
  match a:
    case 0n:
      Unit{}
    case 1n+p:
      below_sum(p, b)

def add_succ(a: Nat, -b: Nat) -> {Nat.add(a, 1n+b) == 1n+Nat.add(a, b) : Nat}:
  match a:
    case 0n:
      {==}
    case 1n+p:
      Equal.cong(Nat, Nat, n => 1n+n, Nat.add(p, 1n+b), 1n+Nat.add(p, b), add_succ(p, b))

def add_zero(a: Nat) -> {Nat.add(a, 0n) == a : Nat}:
  match a:
    case 0n:
      {==}
    case 1n+p:
      Equal.cong(Nat, Nat, n => 1n+n, Nat.add(p, 0n), p, add_zero(p))

def twice(+n: Nat) -> Nat:
  Nat.add(n, n)

def pow2(k: Nat) -> Nat:
  match k:
    case 0n:
      1n
    case 1n+p:
      twice(pow2(p))

def is_true(b: Bool) -> Type:
  match b:
    case False{}:
      Empty
    case True{}:
      Unit

def clash(e: {False{} == True{} : Bool}) -> Empty:
  %Equal.sym(Bool, False{}, True{}, e) : is_true(_)
  Unit{}

# Pigeonhole on lists.

def len(xs: +List<Nat>) -> Nat:
  match xs:
    case Nil{}:
      0n
    case Con{h, t}:
      1n+len(t)

def all_below(n: Nat, xs: +List<Nat>) -> Type:
  match xs:
    case Nil{}:
      Unit
    case Con{h, t}:
      I.covers(1n+h, n) & all_below(n, t)

def member(x: Nat, xs: +List<Nat>) -> Type:
  match xs:
    case Nil{}:
      Empty
    case Con{h, t}:
      {x == h : Nat} | member(x, t)

def repeats(xs: +List<Nat>) -> Type:
  match xs:
    case Nil{}:
      Empty
    case Con{h, t}:
      member(h, t) | repeats(t)

# Remove the first element >= m.
def cut(-A: Type, -B: Type, side: A | B, h: Nat, t: +List<Nat>, rest: +List<Nat>) -> +List<Nat>:
  match side:
    case Inl{lt}:
      h <> rest
    case Inr{ge}:
      t

def remove(xs: +List<Nat>, +m: Nat) -> +List<Nat>:
  match xs:
    case Nil{}:
      Nil{}
    case Con{+h, +t}:
      cut(I.covers(1n+h, m), I.covers(m, h), split(h, m), h, t, remove(t, m))

def cut_len(-A: Type, -B: Type, side: A | B, -h: Nat, +t: +List<Nat>, -rest: +List<Nat>,
  ih: I.covers(len(t), 1n+len(rest))) ->
    I.covers(1n+len(t), 1n+len(cut(A, B, side, h, t, rest))):
  match side:
    case Inl{lt}:
      ih
    case Inr{ge}:
      le_refl(len(t))

def remove_len(xs: +List<Nat>, +m: Nat) -> I.covers(len(xs), 1n+len(remove(xs, m))):
  match xs:
    case Nil{}:
      Unit{}
    case Con{+h, +t}:
      cut_len(I.covers(1n+h, m), I.covers(m, h), split(h, m), h, t, remove(t, m),
        remove_len(t, m))

def cut_member(-A: Type, -B: Type, side: A | B, -x: Nat, -h: Nat, -t: +List<Nat>,
  -rest: +List<Nat>, ih: member(x, rest) -> member(x, t),
  found: member(x, cut(A, B, side, h, t, rest))) -> {x == h : Nat} | member(x, t):
  match side:
    case Inl{lt}:
      match found:
        case Inl{e}:
          Inl{e}
        case Inr{later}:
          Inr{ih(later)}
    case Inr{ge}:
      Inr{found}

def remove_member(xs: +List<Nat>, +m: Nat, -x: Nat, found: member(x, remove(xs, m))) ->
    member(x, xs):
  match xs:
    case Nil{}:
      match found:
    case Con{+h, +t}:
      cut_member(I.covers(1n+h, m), I.covers(m, h), split(h, m), x, h, t, remove(t, m),
        later => remove_member(t, m, x, later), found)

def cut_repeats(-A: Type, -B: Type, side: A | B, -h: Nat, -t: +List<Nat>, -rest: +List<Nat>,
  one: member(h, rest) -> member(h, t), ih: repeats(rest) -> repeats(t),
  found: repeats(cut(A, B, side, h, t, rest))) -> member(h, t) | repeats(t):
  match side:
    case Inl{lt}:
      match found:
        case Inl{here}:
          Inl{one(here)}
        case Inr{later}:
          Inr{ih(later)}
    case Inr{ge}:
      Inr{found}

def remove_repeats(xs: +List<Nat>, +m: Nat, found: repeats(remove(xs, m))) -> repeats(xs):
  match xs:
    case Nil{}:
      match found:
    case Con{+h, +t}:
      cut_repeats(I.covers(1n+h, m), I.covers(m, h), split(h, m), h, t, remove(t, m),
        here => remove_member(t, m, h, here), later => remove_repeats(t, m, later), found)

def seek_step(+h: Nat, +m: Nat, -t: +List<Nat>, side: I.covers(1n+h, m) | I.covers(m, h),
  le: I.covers(h, m), rest: member(m, t) | all_below(m, t)) ->
    ({m == h : Nat} | member(m, t)) | (I.covers(1n+h, m) & all_below(m, t)):
  match side:
    case Inl{lt}:
      match rest:
        case Inl{found}:
          Inl{Inr{found}}
        case Inr{all}:
          Inr{(lt, all)}
    case Inr{ge}:
      Inl{Inl{le_antisym(m, h, ge, le)}}

def seek(xs: +List<Nat>, +m: Nat, all: all_below(1n+m, xs)) -> member(m, xs) | all_below(m, xs):
  match xs:
    case Nil{}:
      Inr{Unit{}}
    case Con{+h, +t}:
      (le, rest) = all
      seek_step(h, m, t, split(h, m), le, seek(t, m, rest))

def top_twice(+h: Nat, +m: Nat, -t: +List<Nat>, e: {h == m : Nat},
  r: member(m, t) | all_below(m, t)) -> (member(h, t) | repeats(t)) | all_below(m, t):
  match r:
    case Inl{found}:
      Inl{Inl{%Equal.sym(Nat, h, m, e) : member(_, t); found}}
    case Inr{all}:
      Inr{all}

def drop_keep(-h: Nat, -m: Nat, -t: +List<Nat>, -rm: +List<Nat>, lt: I.covers(1n+h, m),
  r: repeats(t) | all_below(m, rm)) ->
    (member(h, t) | repeats(t)) | (I.covers(1n+h, m) & all_below(m, rm)):
  match r:
    case Inl{found}:
      Inl{Inr{found}}
    case Inr{all}:
      Inr{(lt, all)}

def drop_step(+h: Nat, +m: Nat, +t: +List<Nat>, -rm: +List<Nat>,
  side: I.covers(1n+h, m) | I.covers(m, h), le: I.covers(h, m), all: all_below(1n+m, t),
  ih: all_below(1n+m, t) -> repeats(t) | all_below(m, rm)) ->
    (member(h, t) | repeats(t)) |
      all_below(m, cut(I.covers(1n+h, m), I.covers(m, h), side, h, t, rm)):
  match side:
    case Inl{lt}:
      drop_keep(h, m, t, rm, lt, ih(all))
    case Inr{ge}:
      top_twice(h, m, t, le_antisym(h, m, le, ge), seek(t, m, all))

def drop(xs: +List<Nat>, +m: Nat, all: all_below(1n+m, xs)) ->
    repeats(xs) | all_below(m, remove(xs, m)):
  match xs:
    case Nil{}:
      Inr{Unit{}}
    case Con{+h, +t}:
      (le, rest) = all
      drop_step(h, m, t, remove(t, m), split(h, m), le, rest, a => drop(t, m, a))

def pigeon_step(+m: Nat, +xs: +List<Nat>, size: I.covers(2n+m, len(xs)),
  r: repeats(xs) | all_below(m, remove(xs, m)),
  ih: all_below(m, remove(xs, m)) -> I.covers(1n+m, len(remove(xs, m))) ->
    repeats(remove(xs, m))) -> repeats(xs):
  match r:
    case Inl{found}:
      found
    case Inr{all}:
      remove_repeats(xs, m, ih(all,
        le_trans(2n+m, len(xs), 1n+len(remove(xs, m)), size, remove_len(xs, m))))

# More than n numbers below n contain a repeat.
law pigeonhole:
  for n: Nat
  for +xs: +List<Nat>
  for all: all_below(n, xs)
  for size: I.covers(1n+n, len(xs))
  repeats(xs)

def pigeonhole(n, xs, all, size):
  match n:
    case 0n:
      match xs:
        case Nil{}:
          match size:
        case Con{h, t}:
          (bad, rest) = all
          Empty.absurd(repeats(h <> t), bad)
    case 1n++m:
      pigeon_step(m, xs, size, drop(xs, m, all), a => s => pigeonhole(m, remove(xs, m), a, s))

# Iteration.

def run(~S: Data, ~step: S -> S, n: Nat, s: S) -> S:
  match n:
    case 0n:
      s
    case 1n+p:
      run(~S, ~step, p, step(s))

def run_add(~S: Data, ~step: S -> S, a: Nat, -b: Nat, +s: S) ->
    {run(~S, ~step, Nat.add(a, b), s) == run(~S, ~step, b, run(~S, ~step, a, s)) : S}:
  match a:
    case 0n:
      {==}
    case 1n+p:
      run_add(~S, ~step, p, b, step(s))

def step_run(~S: Data, ~step: S -> S, n: Nat, +s: S) ->
    {run(~S, ~step, n, step(s)) == step(run(~S, ~step, n, s)) : S}:
  match n:
    case 0n:
      {==}
    case 1n+p:
      step_run(~S, ~step, p, step(s))

def swap(~S: Data, ~step: S -> S, a: Nat, +b: Nat, +s: S) ->
    {run(~S, ~step, a, run(~S, ~step, b, s)) == run(~S, ~step, b, run(~S, ~step, a, s)) : S}:
  match a:
    case 0n:
      {==}
    case 1n++p:
      %step_run(~S, ~step, b, s) :
        {run(~S, ~step, p, _) == run(~S, ~step, b, run(~S, ~step, p, step(s))) : S}
      swap(~S, ~step, p, b, step(s))

# x returns to itself after p steps.
def loops(~S: Data, ~step: S -> S, p: Nat, x: S) -> Data:
  {run(~S, ~step, p, x) == x : S}

def forward(~S: Data, ~step: S -> S, +d: Nat, +p: Nat, +x: S, e: loops(~S, ~step, p, x)) ->
    loops(~S, ~step, p, run(~S, ~step, d, x)):
  %e : {run(~S, ~step, p, run(~S, ~step, d, x)) == run(~S, ~step, d, _) : S}
  swap(~S, ~step, p, d, x)

def back_case(~S: Data, ~step: S -> S, r: Nat, +q: Nat, +t: S, e: loops(~S, ~step, 1n+q, t),
  +y: S, same: {run(~S, ~step, r, y) == t : S}) ->
    (&r:Nat -> {run(~S, ~step, r, step(y)) == t : S}):
  match r:
    case 0n:
      (q, %Equal.sym(S, y, t, same) : {run(~S, ~step, q, step(_)) == t : S}; e)
    case 1n+p:
      (p, same)

def back_step(~S: Data, ~step: S -> S, -n: Nat, +q: Nat, +t: S, e: loops(~S, ~step, 1n+q, t),
  +y: S, r: (&r:Nat -> {run(~S, ~step, r, y) == t : S})) ->
    (&r:Nat -> {run(~S, ~step, r, step(y)) == t : S}):
  (r, same) = r
  back_case(~S, ~step, r, q, t, e, y, same)

# From a looping state every later state leads back to it.
def back(~S: Data, ~step: S -> S, n: Nat, +q: Nat, +t: S, +e: loops(~S, ~step, 1n+q, t)) ->
    (&r:Nat -> {run(~S, ~step, r, run(~S, ~step, n, t)) == t : S}):
  match n:
    case 0n:
      (0n, {==})
    case 1n++p:
      %Equal.sym(S, run(~S, ~step, p, step(t)), step(run(~S, ~step, p, t)),
        step_run(~S, ~step, p, t)) :
        (&r:Nat -> {run(~S, ~step, r, _) == t : S})
      back_step(~S, ~step, p, q, t, e, run(~S, ~step, p, t), back(~S, ~step, p, q, t, e))

def cross_home(~S: Data, ~step: S -> S, +s: S, +i: Nat, +j: Nat, +p: Nat,
  ej: loops(~S, ~step, p, run(~S, ~step, j, s)),
  way: (&r:Nat -> {run(~S, ~step, r, run(~S, ~step, j, run(~S, ~step, i, s))) ==
    run(~S, ~step, i, s) : S})) -> loops(~S, ~step, p, run(~S, ~step, i, s)):
  (+r, home) = way
  %home : loops(~S, ~step, p, _)
  %swap(~S, ~step, i, j, s) : loops(~S, ~step, p, run(~S, ~step, r, _))
  forward(~S, ~step, r, p, run(~S, ~step, i, run(~S, ~step, j, s)),
    forward(~S, ~step, i, p, run(~S, ~step, j, s), ej))

# Two repeats of one orbit: each period also works at the other's start.
def cross(~S: Data, ~step: S -> S, +s: S, +i: Nat, +q: Nat, +j: Nat, +p: Nat,
  ei: loops(~S, ~step, 1n+q, run(~S, ~step, i, s)),
  ej: loops(~S, ~step, p, run(~S, ~step, j, s))) ->
    loops(~S, ~step, p, run(~S, ~step, i, s)):
  cross_home(~S, ~step, s, i, j, p, ej, back(~S, ~step, j, q, run(~S, ~step, i, s), ei))

# The states after i and i + p steps agree.
def repeat_at(~S: Data, ~step: S -> S, s: S, i: Nat, p: Nat) -> Data:
  {run(~S, ~step, i, s) == run(~S, ~step, Nat.add(i, p), s) : S}

def to_loop(~S: Data, ~step: S -> S, +s: S, +i: Nat, -p: Nat, e: repeat_at(~S, ~step, s, i, p)) ->
    loops(~S, ~step, p, run(~S, ~step, i, s)):
  %run_add(~S, ~step, i, p, s) : {_ == run(~S, ~step, i, s) : S}
  Equal.sym(S, run(~S, ~step, i, s), run(~S, ~step, Nat.add(i, p), s), e)

def from_loop(~S: Data, ~step: S -> S, +s: S, +i: Nat, -p: Nat,
  e: loops(~S, ~step, p, run(~S, ~step, i, s))) -> repeat_at(~S, ~step, s, i, p):
  %Equal.sym(S, run(~S, ~step, Nat.add(i, p), s), run(~S, ~step, p, run(~S, ~step, i, s)),
    run_add(~S, ~step, i, p, s)) : {run(~S, ~step, i, s) == _ : S}
  Equal.sym(S, run(~S, ~step, p, run(~S, ~step, i, s)), run(~S, ~step, i, s), e)

def cycle(~S: Data, ~step: S -> S, s: S) -> Type:
  &i:Nat -> &p:Nat -> I.covers(1n, p) & repeat_at(~S, ~step, s, i, p)

def cycle_within(~S: Data, ~step: S -> S, s: S, n: Nat) -> Type:
  &i:Nat -> &p:Nat -> I.covers(1n, p) & (repeat_at(~S, ~step, s, i, p) & I.covers(Nat.add(i, p), n))

# The search, without proofs.

# Does t occur among the first 2^j states from h? Its index, or state 2^j.
def look(~S: Data, ~step: S -> S, same: Bool, h: S) -> Nat | S:
  match same:
    case True{}:
      Inl{0n}
    case False{}:
      Inr{step(h)}

def shift(-S: Data, by: Nat, r: Nat | S) -> Nat | S:
  match r:
    case Inl{q}:
      Inl{Nat.add(by, q)}
    case Inr{l}:
      Inr{l}

def chain(-S: Data, first: Nat | S, more: S -> (Nat | S)) -> Nat | S:
  match first:
    case Inl{q}:
      Inl{q}
    case Inr{l}:
      more(l)

def scan(~S: Data, ~step: S -> S, ~eq: S -> S -> Bool, j: Nat, +h: S, +t: S) -> Nat | S:
  match j:
    case 0n:
      look(~S, ~step, eq(h, t), h)
    case 1n++p:
      chain(S, scan(~S, ~step, ~eq, p, h, t),
        l => shift(S, pow2(p), scan(~S, ~step, ~eq, p, l, t)))

# Steps taken before level j.
def start(j: Nat) -> Nat:
  match j:
    case 0n:
      0n
    case 1n++p:
      Nat.add(start(p), 1n+pow2(p))

def level(-S: Data, +j: Nat, r: Nat | S, more: S -> Maybe<(Nat & Nat)>) -> Maybe<(Nat & Nat)>:
  match r:
    case Inl{q}:
      Some{(start(j), q)}
    case Inr{l}:
      more(l)

# Brent: hold t for 2^j steps, then move it up and double.
def brent(~S: Data, ~step: S -> S, ~eq: S -> S -> Bool, fuel: Nat, +j: Nat, +t: S) ->
    Maybe<(Nat & Nat)>:
  match fuel:
    case 0n:
      level(S, j, scan(~S, ~step, ~eq, j, step(t), t), l => None{})
    case 1n+f:
      level(S, j, scan(~S, ~step, ~eq, j, step(t), t), l => brent(~S, ~step, ~eq, f, 1n+j, l))

def stop(same: Bool, more: Unit -> Nat) -> Nat:
  match same:
    case True{}:
      0n
    case False{}:
      1n+more(Unit{})

def meet(~S: Data, ~step: S -> S, ~eq: S -> S -> Bool, i: Nat, +u: S, +v: S) -> Nat:
  match i:
    case 0n:
      0n
    case 1n+p:
      stop(eq(u, v), x => meet(~S, ~step, ~eq, p, step(u), step(v)))

def finish(~S: Data, ~step: S -> S, ~eq: S -> S -> Bool, +s: S, r: Maybe<(Nat & Nat)>) ->
    Maybe<(Nat & Nat)>:
  match r:
    case None{}:
      None{}
    case Some{(i, +q)}:
      Some{(meet(~S, ~step, ~eq, i, s, run(~S, ~step, 1n+q, s)), q)}

def search(~S: Data, ~step: S -> S, ~eq: S -> S -> Bool, k: Nat, +s: S) -> Maybe<(Nat & Nat)>:
  finish(~S, ~step, ~eq, s, brent(~S, ~step, ~eq, k, 0n, s))

# Correctness of scan.

def jump(~S: Data, ~step: S -> S, j: Nat, s: S) -> S:
  match j:
    case 0n:
      step(s)
    case 1n++p:
      jump(~S, ~step, p, jump(~S, ~step, p, s))

def jump_run(~S: Data, ~step: S -> S, j: Nat, +s: S) ->
    {jump(~S, ~step, j, s) == run(~S, ~step, pow2(j), s) : S}:
  match j:
    case 0n:
      {==}
    case 1n++p:
      %Equal.sym(S, run(~S, ~step, twice(pow2(p)), s),
        run(~S, ~step, pow2(p), run(~S, ~step, pow2(p), s)),
        run_add(~S, ~step, pow2(p), pow2(p), s)) :
        {jump(~S, ~step, p, jump(~S, ~step, p, s)) == _ : S}
      %jump_run(~S, ~step, p, s) :
        {jump(~S, ~step, p, jump(~S, ~step, p, s)) == run(~S, ~step, pow2(p), _) : S}
      jump_run(~S, ~step, p, jump(~S, ~step, p, s))

def misses(~S: Data, ~step: S -> S, n: Nat, h: S, t: S) -> Type:
  @q:Nat -> I.covers(1n+q, n) -> {run(~S, ~step, q, h) == t : S} -> Empty

def scanned(~S: Data, ~step: S -> S, j: Nat, h: S, t: S, r: Nat | S) -> Type:
  match r:
    case Inl{q}:
      {run(~S, ~step, q, h) == t : S} & misses(~S, ~step, q, h, t)
    case Inr{l}:
      {l == jump(~S, ~step, j, h) : S} & misses(~S, ~step, pow2(j), h, t)

def differs(~S: Data, ~eq: S -> S -> Bool,
  ~complete: @x:S -> @y:S -> {x == y : S} -> {eq(x, y) == True{} : Bool},
  +x: S, +y: S, no: {eq(x, y) == False{} : Bool}, e: {x == y : S}) -> Empty:
  clash(%no : {_ == True{} : Bool}; complete(x, y, e))

def miss_one(~S: Data, ~step: S -> S, -h: S, -t: S, no: {h == t : S} -> Empty, q: Nat,
  lt: I.covers(1n+q, 1n), e: {run(~S, ~step, q, h) == t : S}) -> Empty:
  match q:
    case 0n:
      no(e)
    case 1n+p:
      lt

def look_ok(~S: Data, ~step: S -> S, ~eq: S -> S -> Bool,
  ~sound: @x:S -> @y:S -> {eq(x, y) == True{} : Bool} -> {x == y : S},
  ~complete: @x:S -> @y:S -> {x == y : S} -> {eq(x, y) == True{} : Bool},
  +h: S, +t: S, b: Bool, e: {eq(h, t) == b : Bool}) ->
    scanned(~S, ~step, 0n, h, t, look(~S, ~step, b, h)):
  match b:
    case True{}:
      (sound(h, t, e), q => lt => x => lt)
    case False{}:
      ({==}, q => lt => x => miss_one(~S, ~step, h, t,
        y => differs(~S, ~eq, ~complete, h, t, e, y), q, lt, x))

def late_at(~S: Data, ~step: S -> S, +p: Nat, -n: Nat, +h: S, -t: S, -l: S,
  el: {l == run(~S, ~step, p, h) : S}, no: misses(~S, ~step, n, l, t), -q: Nat,
  d: Nat, +sum: {Nat.add(p, d) == q : Nat}, lt: I.covers(1n+q, Nat.add(p, n)),
  e: {run(~S, ~step, q, h) == t : S}) -> Empty:
  no(d,
    cancel(p, d, n, (%Equal.sym(Nat, Nat.add(p, d), q, sum) : I.covers(1n+_, Nat.add(p, n)); lt)),
    (%Equal.sym(S, l, run(~S, ~step, p, h), el) : {run(~S, ~step, d, _) == t : S};
     %run_add(~S, ~step, p, d, h) : {_ == t : S};
     %Equal.sym(Nat, Nat.add(p, d), q, sum) : {run(~S, ~step, _, h) == t : S};
     e))

def late_miss(~S: Data, ~step: S -> S, +p: Nat, -n: Nat, +h: S, -t: S, -l: S,
  el: {l == run(~S, ~step, p, h) : S}, no: misses(~S, ~step, n, l, t), -q: Nat,
  far: (&d:Nat -> {Nat.add(p, d) == q : Nat}), lt: I.covers(1n+q, Nat.add(p, n)),
  e: {run(~S, ~step, q, h) == t : S}) -> Empty:
  (d, sum) = far
  late_at(~S, ~step, p, n, h, t, l, el, no, q, d, sum, lt, e)

def join_side(~S: Data, ~step: S -> S, +p: Nat, -n: Nat, +h: S, -t: S, -l: S,
  el: {l == run(~S, ~step, p, h) : S}, no1: misses(~S, ~step, p, h, t),
  no2: misses(~S, ~step, n, l, t), +q: Nat, side: I.covers(1n+q, p) | I.covers(p, q),
  lt: I.covers(1n+q, Nat.add(p, n)), e: {run(~S, ~step, q, h) == t : S}) -> Empty:
  match side:
    case Inl{early}:
      no1(q, early, e)
    case Inr{ge}:
      late_miss(~S, ~step, p, n, h, t, l, el, no2, q, I.slack(p, q, ge), lt, e)

def join(~S: Data, ~step: S -> S, +p: Nat, -n: Nat, +h: S, -t: S, -l: S,
  el: {l == run(~S, ~step, p, h) : S}, no1: misses(~S, ~step, p, h, t),
  no2: misses(~S, ~step, n, l, t)) -> misses(~S, ~step, Nat.add(p, n), h, t):
  +q => lt => e => join_side(~S, ~step, p, n, h, t, l, el, no1, no2, q, split(q, p), lt, e)

def shift_case(~S: Data, ~step: S -> S, +j: Nat, +h: S, -t: S, +l: S,
  el: {l == jump(~S, ~step, j, h) : S}, +el2: {l == run(~S, ~step, pow2(j), h) : S},
  no: misses(~S, ~step, pow2(j), h, t), r: Nat | S, ok: scanned(~S, ~step, j, l, t, r)) ->
    scanned(~S, ~step, 1n+j, h, t, shift(S, pow2(j), r)):
  match r:
    case Inl{+q}:
      (same, no2) = ok
      (%Equal.sym(S, run(~S, ~step, Nat.add(pow2(j), q), h),
         run(~S, ~step, q, run(~S, ~step, pow2(j), h)),
         run_add(~S, ~step, pow2(j), q, h)) : {_ == t : S};
       %el2 : {run(~S, ~step, q, _) == t : S};
       same,
       join(~S, ~step, pow2(j), q, h, t, l, el2, no, no2))
    case Inr{l2}:
      (same, no2) = ok
      (%el : {l2 == jump(~S, ~step, j, _) : S}; same,
       join(~S, ~step, pow2(j), pow2(j), h, t, l, el2, no, no2))

def shift_ok(~S: Data, ~step: S -> S, +j: Nat, +h: S, -t: S, +l: S,
  +el: {l == jump(~S, ~step, j, h) : S}, no: misses(~S, ~step, pow2(j), h, t),
  r: Nat | S, ok: scanned(~S, ~step, j, l, t, r)) ->
    scanned(~S, ~step, 1n+j, h, t, shift(S, pow2(j), r)):
  +el2 = Equal.trans(S, l, jump(~S, ~step, j, h), run(~S, ~step, pow2(j), h), el,
    jump_run(~S, ~step, j, h))
  shift_case(~S, ~step, j, h, t, l, el, el2, no, r, ok)

def chain_ok(~S: Data, ~step: S -> S, +j: Nat, +h: S, -t: S, first: Nat | S,
  ok: scanned(~S, ~step, j, h, t, first), -more: S -> (Nat | S),
  rest: @l:S -> {l == jump(~S, ~step, j, h) : S} -> misses(~S, ~step, pow2(j), h, t) ->
    scanned(~S, ~step, 1n+j, h, t, shift(S, pow2(j), more(l)))) ->
    scanned(~S, ~step, 1n+j, h, t, chain(S, first, l => shift(S, pow2(j), more(l)))):
  match first:
    case Inl{q}:
      ok
    case Inr{+l}:
      (el, no) = ok
      rest(l, el, no)

def scan_ok(~S: Data, ~step: S -> S, ~eq: S -> S -> Bool,
  ~sound: @x:S -> @y:S -> {eq(x, y) == True{} : Bool} -> {x == y : S},
  ~complete: @x:S -> @y:S -> {x == y : S} -> {eq(x, y) == True{} : Bool},
  j: Nat, +h: S, +t: S) -> scanned(~S, ~step, j, h, t, scan(~S, ~step, ~eq, j, h, t)):
  match j:
    case 0n:
      look_ok(~S, ~step, ~eq, ~sound, ~complete, h, t, eq(h, t), {==})
    case 1n++p:
      chain_ok(~S, ~step, p, h, t, scan(~S, ~step, ~eq, p, h, t),
        scan_ok(~S, ~step, ~eq, ~sound, ~complete, p, h, t),
        l => scan(~S, ~step, ~eq, p, l, t),
        +l => el => no => shift_ok(~S, ~step, p, h, t, l, el, no, scan(~S, ~step, ~eq, p, l, t),
          scan_ok(~S, ~step, ~eq, ~sound, ~complete, p, l, t)))

# Correctness of brent.

# t loops after 1+q steps and no sooner.
def ring(~S: Data, ~step: S -> S, q: Nat, t: S) -> Type:
  loops(~S, ~step, 1n+q, t) & misses(~S, ~step, q, step(t), t)

def held(~S: Data, ~step: S -> S, s: S, r: Maybe<(Nat & Nat)>) -> Type:
  match r:
    case None{}:
      Empty
    case Some{(i, q)}:
      ring(~S, ~step, q, run(~S, ~step, i, s))

def level_ok(~S: Data, ~step: S -> S, +j: Nat, +s: S, -t: S,
  +at: {t == run(~S, ~step, start(j), s) : S}, r: Nat | S,
  ok: scanned(~S, ~step, j, step(t), t, r), -more: S -> Maybe<(Nat & Nat)>,
  rest: @l:S -> {l == jump(~S, ~step, j, step(t)) : S} -> misses(~S, ~step, pow2(j), step(t), t) ->
    held(~S, ~step, s, more(l))) -> held(~S, ~step, s, level(S, j, r, more)):
  match r:
    case Inl{q}:
      %at : ring(~S, ~step, q, _)
      ok
    case Inr{l}:
      (el, no) = ok
      rest(l, el, no)

def start_big(j: Nat) -> I.covers(pow2(j), 1n+start(j)):
  match j:
    case 0n:
      Unit{}
    case 1n++p:
      I.combine(pow2(p), 1n+start(p), pow2(p), 1n+pow2(p), start_big(p),
        I.grow(pow2(p), pow2(p), le_refl(pow2(p))))

# Moving up: the next level starts 1 + 2^j steps later.
def advance(~S: Data, ~step: S -> S, +j: Nat, +s: S, -t: S, -l: S,
  at: {t == run(~S, ~step, start(j), s) : S}, el: {l == jump(~S, ~step, j, step(t)) : S}) ->
    {l == run(~S, ~step, start(1n+j), s) : S}:
  %Equal.sym(S, run(~S, ~step, Nat.add(start(j), 1n+pow2(j)), s),
    run(~S, ~step, 1n+pow2(j), run(~S, ~step, start(j), s)),
    run_add(~S, ~step, start(j), 1n+pow2(j), s)) : {l == _ : S}
  %jump_run(~S, ~step, j, step(run(~S, ~step, start(j), s))) : {l == _ : S}
  %at : {l == jump(~S, ~step, j, step(_)) : S}
  el

# After start(j) steps the machine is inside the loop, and 2^j covers it.
def caught(~S: Data, ~step: S -> S, +s: S, +i: Nat, +q: Nat, +n: Nat, -t: S, -size: Nat,
  at: {t == run(~S, ~step, n, s) : S}, e: loops(~S, ~step, 1n+q, run(~S, ~step, i, s)),
  far: (&d:Nat -> {Nat.add(i, d) == n : Nat}), lt: I.covers(1n+q, size),
  no: misses(~S, ~step, size, step(t), t)) -> Empty:
  (+d, sum) = far
  no(q, lt,
    (%Equal.sym(S, t, run(~S, ~step, n, s), at) : loops(~S, ~step, 1n+q, _);
     %sum : loops(~S, ~step, 1n+q, run(~S, ~step, _, s));
     %Equal.sym(S, run(~S, ~step, Nat.add(i, d), s), run(~S, ~step, d, run(~S, ~step, i, s)),
       run_add(~S, ~step, i, d, s)) : loops(~S, ~step, 1n+q, _);
     forward(~S, ~step, d, 1n+q, run(~S, ~step, i, s), e)))

def stuck(~S: Data, ~step: S -> S, +s: S, +i: Nat, +q: Nat, +j: Nat, -t: S,
  at: {t == run(~S, ~step, start(j), s) : S}, e: loops(~S, ~step, 1n+q, run(~S, ~step, i, s)),
  +fit: I.covers(Nat.add(i, 1n+q), pow2(j)),
  no: misses(~S, ~step, pow2(j), step(t), t)) -> Empty:
  caught(~S, ~step, s, i, q, start(j), t, pow2(j), at, e,
    I.slack(i, start(j), le_trans(1n+i, pow2(j), 1n+start(j),
      le_trans(1n+i, Nat.add(i, 1n+q), pow2(j), below_sum(i, q), fit), start_big(j))),
    le_trans(1n+q, Nat.add(i, 1n+q), pow2(j),
      I.prepend(1n+q, i, 1n+q, le_refl(1n+q)), fit), no)

def brent_ok(~S: Data, ~step: S -> S, ~eq: S -> S -> Bool,
  ~sound: @x:S -> @y:S -> {eq(x, y) == True{} : Bool} -> {x == y : S},
  ~complete: @x:S -> @y:S -> {x == y : S} -> {eq(x, y) == True{} : Bool},
  fuel: Nat, +j: Nat, +t: S, +s: S, +at: {t == run(~S, ~step, start(j), s) : S},
  +i: Nat, +q: Nat, +e: loops(~S, ~step, 1n+q, run(~S, ~step, i, s)),
  +fit: I.covers(Nat.add(i, 1n+q), pow2(Nat.add(fuel, j)))) ->
    held(~S, ~step, s, brent(~S, ~step, ~eq, fuel, j, t)):
  match fuel:
    case 0n:
      level_ok(~S, ~step, j, s, t, at, scan(~S, ~step, ~eq, j, step(t), t),
        scan_ok(~S, ~step, ~eq, ~sound, ~complete, j, step(t), t), l => None{},
        l => el => no => stuck(~S, ~step, s, i, q, j, t, at, e, fit, no))
    case 1n++f:
      level_ok(~S, ~step, j, s, t, at, scan(~S, ~step, ~eq, j, step(t), t),
        scan_ok(~S, ~step, ~eq, ~sound, ~complete, j, step(t), t),
        l => brent(~S, ~step, ~eq, f, 1n+j, l),
        +l => el => no => brent_ok(~S, ~step, ~eq, ~sound, ~complete, f, 1n+j, l, s,
          advance(~S, ~step, j, s, t, l, at, el), i, q, e,
          (%Equal.sym(Nat, Nat.add(f, 1n+j), 1n+Nat.add(f, j), add_succ(f, j)) :
             I.covers(Nat.add(i, 1n+q), pow2(_)); fit)))

# Correctness of meet.

def met(~S: Data, ~step: S -> S, u: S, v: S, m: Nat) -> Type:
  {run(~S, ~step, m, u) == run(~S, ~step, m, v) : S} &
    (@n:Nat -> I.covers(1n+n, m) -> {run(~S, ~step, n, u) == run(~S, ~step, n, v) : S} -> Empty)

def met_later(~S: Data, ~step: S -> S, -u: S, -v: S, -m: Nat, no: {u == v : S} -> Empty,
  least: @n:Nat -> I.covers(1n+n, m) ->
    {run(~S, ~step, n, step(u)) == run(~S, ~step, n, step(v)) : S} -> Empty,
  n: Nat, lt: I.covers(1n+n, 1n+m), e: {run(~S, ~step, n, u) == run(~S, ~step, n, v) : S}) -> Empty:
  match n:
    case 0n:
      no(e)
    case 1n+p:
      least(p, lt, e)

def met_next(~S: Data, ~step: S -> S, -u: S, -v: S, -m: Nat, no: {u == v : S} -> Empty,
  ok: met(~S, ~step, step(u), step(v), m)) -> met(~S, ~step, u, v, 1n+m):
  (e, least) = ok
  (e, n => lt => x => met_later(~S, ~step, u, v, m, no, least, n, lt, x))

def stop_ok(~S: Data, ~step: S -> S, ~eq: S -> S -> Bool,
  ~sound: @x:S -> @y:S -> {eq(x, y) == True{} : Bool} -> {x == y : S},
  ~complete: @x:S -> @y:S -> {x == y : S} -> {eq(x, y) == True{} : Bool},
  +u: S, +v: S, b: Bool, e: {eq(u, v) == b : Bool}, -m: Nat,
  ok: met(~S, ~step, step(u), step(v), m)) -> met(~S, ~step, u, v, stop(b, x => m)):
  match b:
    case True{}:
      (sound(u, v, e), n => lt => x => lt)
    case False{}:
      met_next(~S, ~step, u, v, m, x => differs(~S, ~eq, ~complete, u, v, e, x), ok)

def meet_ok(~S: Data, ~step: S -> S, ~eq: S -> S -> Bool,
  ~sound: @x:S -> @y:S -> {eq(x, y) == True{} : Bool} -> {x == y : S},
  ~complete: @x:S -> @y:S -> {x == y : S} -> {eq(x, y) == True{} : Bool},
  i: Nat, +u: S, +v: S, e: {run(~S, ~step, i, u) == run(~S, ~step, i, v) : S}) ->
    met(~S, ~step, u, v, meet(~S, ~step, ~eq, i, u, v)):
  match i:
    case 0n:
      (e, n => lt => x => lt)
    case 1n++p:
      stop_ok(~S, ~step, ~eq, ~sound, ~complete, u, v, eq(u, v), {==},
        meet(~S, ~step, ~eq, p, step(u), step(v)),
        meet_ok(~S, ~step, ~eq, ~sound, ~complete, p, step(u), step(v), e))

# Correctness of search.

# No repeat starts before i, and none has a shorter period than p.
def least(~S: Data, ~step: S -> S, s: S, i: Nat, p: Nat) -> Type:
  @j:Nat -> @r:Nat -> I.covers(1n, r) -> repeat_at(~S, ~step, s, j, r) ->
    I.covers(i, j) & I.covers(p, r)

def solved(~S: Data, ~step: S -> S, s: S, r: Maybe<(Nat & Nat)>) -> Type:
  match r:
    case None{}:
      Empty
    case Some{(m, q)}:
      repeat_at(~S, ~step, s, m, 1n+q) & least(~S, ~step, s, m, 1n+q)

def no_less(+a: Nat, +b: Nat, side: I.covers(1n+a, b) | I.covers(b, a),
  no: I.covers(1n+a, b) -> Empty) -> I.covers(b, a):
  match side:
    case Inl{lt}:
      Empty.absurd(I.covers(b, a), no(lt))
    case Inr{ge}:
      ge

# {run(i, s) == run(i, run(p, s))}, the form meet uses.
def paired(~S: Data, ~step: S -> S, +s: S, +i: Nat, +p: Nat,
  e: loops(~S, ~step, p, run(~S, ~step, i, s))) ->
    {run(~S, ~step, i, s) == run(~S, ~step, i, run(~S, ~step, p, s)) : S}:
  %Equal.sym(S, run(~S, ~step, i, run(~S, ~step, p, s)), run(~S, ~step, p, run(~S, ~step, i, s)),
    swap(~S, ~step, i, p, s)) : {run(~S, ~step, i, s) == _ : S}
  Equal.sym(S, run(~S, ~step, p, run(~S, ~step, i, s)), run(~S, ~step, i, s), e)

def unpaired(~S: Data, ~step: S -> S, +s: S, +i: Nat, +p: Nat,
  e: {run(~S, ~step, i, s) == run(~S, ~step, i, run(~S, ~step, p, s)) : S}) ->
    loops(~S, ~step, p, run(~S, ~step, i, s)):
  %swap(~S, ~step, i, p, s) : {_ == run(~S, ~step, i, s) : S}
  Equal.sym(S, run(~S, ~step, i, s), run(~S, ~step, i, run(~S, ~step, p, s)), e)

def least_at(~S: Data, ~step: S -> S, +s: S, +i: Nat, +q: Nat, +m: Nat,
  +loop: loops(~S, ~step, 1n+q, run(~S, ~step, i, s)),
  short: misses(~S, ~step, q, step(run(~S, ~step, i, s)), run(~S, ~step, i, s)),
  early: @n:Nat -> I.covers(1n+n, m) ->
    {run(~S, ~step, n, s) == run(~S, ~step, n, run(~S, ~step, 1n+q, s)) : S} -> Empty,
  +j: Nat, r: Nat, pos: I.covers(1n, r), e: repeat_at(~S, ~step, s, j, r)) ->
    I.covers(m, j) & I.covers(1n+q, r):
  match r:
    case 0n:
      match pos:
    case 1n++o:
      +ej = to_loop(~S, ~step, s, j, 1n+o, e)
      (no_less(j, m, split(j, m), lt => early(j, lt,
         paired(~S, ~step, s, j, 1n+q, cross(~S, ~step, s, j, o, i, 1n+q, ej, loop)))),
       no_less(o, q, split(o, q), lt => short(o, lt,
         cross(~S, ~step, s, i, q, j, 1n+o, loop, ej))))

def solve_met(~S: Data, ~step: S -> S, +s: S, +i: Nat, +q: Nat, +m: Nat,
  +loop: loops(~S, ~step, 1n+q, run(~S, ~step, i, s)),
  short: misses(~S, ~step, q, step(run(~S, ~step, i, s)), run(~S, ~step, i, s)),
  ok: met(~S, ~step, s, run(~S, ~step, 1n+q, s), m)) ->
    repeat_at(~S, ~step, s, m, 1n+q) & least(~S, ~step, s, m, 1n+q):
  (e, early) = ok
  (from_loop(~S, ~step, s, m, 1n+q, unpaired(~S, ~step, s, m, 1n+q, e)),
   +j => r => pos => x => least_at(~S, ~step, s, i, q, m, loop, short, early, j, r, pos, x))

def solve_ring(~S: Data, ~step: S -> S, ~eq: S -> S -> Bool,
  ~sound: @x:S -> @y:S -> {eq(x, y) == True{} : Bool} -> {x == y : S},
  ~complete: @x:S -> @y:S -> {x == y : S} -> {eq(x, y) == True{} : Bool},
  +s: S, +i: Nat, +q: Nat, +loop: loops(~S, ~step, 1n+q, run(~S, ~step, i, s)),
  short: misses(~S, ~step, q, step(run(~S, ~step, i, s)), run(~S, ~step, i, s))) ->
    solved(~S, ~step, s, Some{(meet(~S, ~step, ~eq, i, s, run(~S, ~step, 1n+q, s)), q)}):
  solve_met(~S, ~step, s, i, q, meet(~S, ~step, ~eq, i, s, run(~S, ~step, 1n+q, s)), loop, short,
    meet_ok(~S, ~step, ~eq, ~sound, ~complete, i, s, run(~S, ~step, 1n+q, s),
      paired(~S, ~step, s, i, 1n+q, loop)))

def finish_ok(~S: Data, ~step: S -> S, ~eq: S -> S -> Bool,
  ~sound: @x:S -> @y:S -> {eq(x, y) == True{} : Bool} -> {x == y : S},
  ~complete: @x:S -> @y:S -> {x == y : S} -> {eq(x, y) == True{} : Bool},
  +s: S, r: Maybe<(Nat & Nat)>, ok: held(~S, ~step, s, r)) ->
    solved(~S, ~step, s, finish(~S, ~step, ~eq, s, r)):
  match r:
    case None{}:
      match ok:
    case Some{(+i, +q)}:
      (loop, short) = ok
      solve_ring(~S, ~step, ~eq, ~sound, ~complete, s, i, q, loop, short)

def search_from(~S: Data, ~step: S -> S, ~eq: S -> S -> Bool,
  ~sound: @x:S -> @y:S -> {eq(x, y) == True{} : Bool} -> {x == y : S},
  ~complete: @x:S -> @y:S -> {x == y : S} -> {eq(x, y) == True{} : Bool},
  +k: Nat, +s: S, +i: Nat, p: Nat, pos: I.covers(1n, p), e: repeat_at(~S, ~step, s, i, p),
  fit: I.covers(Nat.add(i, p), pow2(k))) -> solved(~S, ~step, s, search(~S, ~step, ~eq, k, s)):
  match p:
    case 0n:
      match pos:
    case 1n++q:
      finish_ok(~S, ~step, ~eq, ~sound, ~complete, s, brent(~S, ~step, ~eq, k, 0n, s),
        brent_ok(~S, ~step, ~eq, ~sound, ~complete, k, 0n, s, s, {==}, i, q,
          to_loop(~S, ~step, s, i, 1n+q, e),
          (%Equal.sym(Nat, Nat.add(k, 0n), k, add_zero(k)) :
             I.covers(Nat.add(i, 1n+q), pow2(_)); fit)))

def search_ok(~S: Data, ~step: S -> S, ~eq: S -> S -> Bool,
  ~sound: @x:S -> @y:S -> {eq(x, y) == True{} : Bool} -> {x == y : S},
  ~complete: @x:S -> @y:S -> {x == y : S} -> {eq(x, y) == True{} : Bool},
  +k: Nat, +s: S, some: cycle_within(~S, ~step, s, pow2(k))) ->
    solved(~S, ~step, s, search(~S, ~step, ~eq, k, s)):
  (+i, p, pos, e, fit) = some
  search_from(~S, ~step, ~eq, ~sound, ~complete, k, s, i, p, pos, e, fit)

# The finder.

# Recompute both states and compare: linear in the answer. The slow proof
# `why` is only forced if they differ, which it refutes.
def certify(~S: Data, ~eq: S -> S -> Bool,
  ~sound: @x:S -> @y:S -> {eq(x, y) == True{} : Bool} -> {x == y : S},
  ~complete: @x:S -> @y:S -> {x == y : S} -> {eq(x, y) == True{} : Bool},
  +x: S, +y: S, b: Bool, e: {eq(x, y) == b : Bool}, why: Unit -> {x == y : S}) -> {x == y : S}:
  match b:
    case True{}:
      sound(x, y, e)
    case False{}:
      Empty.absurd({x == y : S}, differs(~S, ~eq, ~complete, x, y, e, why(Unit{})))

def same_state(~S: Data, ~eq: S -> S -> Bool,
  ~sound: @x:S -> @y:S -> {eq(x, y) == True{} : Bool} -> {x == y : S},
  ~complete: @x:S -> @y:S -> {x == y : S} -> {eq(x, y) == True{} : Bool},
  +x: S, +y: S, why: Unit -> {x == y : S}) -> {x == y : S}:
  certify(~S, ~eq, ~sound, ~complete, x, y, eq(x, y), {==}, why)

def answer(~S: Data, ~step: S -> S, ~eq: S -> S -> Bool,
  ~sound: @x:S -> @y:S -> {eq(x, y) == True{} : Bool} -> {x == y : S},
  ~complete: @x:S -> @y:S -> {x == y : S} -> {eq(x, y) == True{} : Bool},
  +s: S, r: Maybe<(Nat & Nat)>, why: Unit -> solved(~S, ~step, s, r)) -> cycle(~S, ~step, s):
  match r:
    case None{}:
      Empty.absurd(cycle(~S, ~step, s), why(Unit{}))
    case Some{(+m, +q)}:
      (m, 1n+q, Unit{}, same_state(~S, ~eq, ~sound, ~complete,
        run(~S, ~step, m, s), run(~S, ~step, Nat.add(m, 1n+q), s),
        u => Pair.fst(repeat_at(~S, ~step, s, m, 1n+q), least(~S, ~step, s, m, 1n+q), why(Unit{}))))

# The first repeat of the orbit of s, given that one ends within 2^k steps.
# `some` is never forced: k alone is evaluated.
law find:
  for ~S: Data
  for ~step: S -> S
  for ~eq: S -> S -> Bool
  for ~sound: @x:S -> @y:S -> {eq(x, y) == True{} : Bool} -> {x == y : S}
  for ~complete: @x:S -> @y:S -> {x == y : S} -> {eq(x, y) == True{} : Bool}
  for +k: Nat
  for +s: S
  for some: Unit -> cycle_within(~S, ~step, s, pow2(k))
  cycle(~S, ~step, s)

def find(S, step, eq, sound, complete, k, s, some):
  answer(~S, ~step, ~eq, ~sound, ~complete, s, search(~S, ~step, ~eq, k, s),
    u => search_ok(~S, ~step, ~eq, ~sound, ~complete, k, s, some(Unit{})))

def minimal(~S: Data, ~step: S -> S, s: S, c: cycle(~S, ~step, s)) -> Type:
  (i, p, pos, e) = c
  least(~S, ~step, s, i, p)

def answer_least(~S: Data, ~step: S -> S, ~eq: S -> S -> Bool,
  ~sound: @x:S -> @y:S -> {eq(x, y) == True{} : Bool} -> {x == y : S},
  ~complete: @x:S -> @y:S -> {x == y : S} -> {eq(x, y) == True{} : Bool},
  +s: S, r: Maybe<(Nat & Nat)>, -why: Unit -> solved(~S, ~step, s, r),
  ok: solved(~S, ~step, s, r)) ->
    minimal(~S, ~step, s, answer(~S, ~step, ~eq, ~sound, ~complete, s, r, why)):
  match r:
    case None{}:
      match ok:
    case Some{(m, q)}:
      (e, small) = ok
      small

# Both the start and the period found are the smallest possible.
law find_least:
  for ~S: Data
  for ~step: S -> S
  for ~eq: S -> S -> Bool
  for ~sound: @x:S -> @y:S -> {eq(x, y) == True{} : Bool} -> {x == y : S}
  for ~complete: @x:S -> @y:S -> {x == y : S} -> {eq(x, y) == True{} : Bool}
  for +k: Nat
  for +s: S
  for -some: Unit -> cycle_within(~S, ~step, s, pow2(k))
  for proof: cycle_within(~S, ~step, s, pow2(k))
  minimal(~S, ~step, s, find(~S, ~step, ~eq, ~sound, ~complete, k, s, some))

def find_least(S, step, eq, sound, complete, k, s, some, proof):
  answer_least(~S, ~step, ~eq, ~sound, ~complete, s, search(~S, ~step, ~eq, k, s),
    u => search_ok(~S, ~step, ~eq, ~sound, ~complete, k, s, some(Unit{})),
    search_ok(~S, ~step, ~eq, ~sound, ~complete, k, s, proof))

# Numbered machines. `e` is a runtime context (say, the layout) that the
# numbering, the invariant and the bound may depend on: templates are closed.

def trace(~S: Data, ~step: S -> S, ~E: Data, ~code: E -> S -> Nat, n: Nat, +e: E, +s: S) ->
    +List<Nat>:
  match n:
    case 0n:
      Nil{}
    case 1n+p:
      code(e, s) <> trace(~S, ~step, ~E, ~code, p, e, step(s))

def trace_len(~S: Data, ~step: S -> S, ~E: Data, ~code: E -> S -> Nat, n: Nat, +e: E, +s: S) ->
    I.covers(n, len(trace(~S, ~step, ~E, ~code, n, e, s))):
  match n:
    case 0n:
      Unit{}
    case 1n+p:
      trace_len(~S, ~step, ~E, ~code, p, e, step(s))

def trace_below(~S: Data, ~step: S -> S, ~E: Data, ~code: E -> S -> Nat, ~Safe: E -> S -> Data,
  ~bound: E -> Nat, ~closed: @e:E -> @s:S -> Safe(e, s) -> Safe(e, step(s)),
  ~coded: @e:E -> @s:S -> Safe(e, s) -> I.covers(1n+code(e, s), bound(e)),
  n: Nat, +e: E, +s: S, +ok: Safe(e, s)) ->
    all_below(bound(e), trace(~S, ~step, ~E, ~code, n, e, s)):
  match n:
    case 0n:
      Unit{}
    case 1n+p:
      (coded(e, s, ok), trace_below(~S, ~step, ~E, ~code, ~Safe, ~bound, ~closed, ~coded,
        p, e, step(s), closed(e, s, ok)))

def later_member(~S: Data, ~step: S -> S, -x: S, -y: S, -n: Nat,
  r: (&q:Nat -> {x == run(~S, ~step, q, step(y)) : S} & I.covers(1n+q, n))) ->
    (&q:Nat -> {x == run(~S, ~step, q, y) : S} & I.covers(1n+q, 1n+n)):
  (q, same, lt) = r
  (1n+q, same, lt)

def member_state(~S: Data, ~step: S -> S, ~E: Data, ~code: E -> S -> Nat, ~Safe: E -> S -> Data,
  ~closed: @e:E -> @s:S -> Safe(e, s) -> Safe(e, step(s)),
  ~inj: @e:E -> @x:S -> @y:S -> Safe(e, x) -> Safe(e, y) -> {code(e, x) == code(e, y) : Nat} ->
    {x == y : S},
  n: Nat, +e: E, +x: S, +y: S, +okx: Safe(e, x), +oky: Safe(e, y),
  found: member(code(e, x), trace(~S, ~step, ~E, ~code, n, e, y))) ->
    (&q:Nat -> {x == run(~S, ~step, q, y) : S} & I.covers(1n+q, n)):
  match n:
    case 0n:
      match found:
    case 1n+p:
      match found:
        case Inl{same}:
          (0n, inj(e, x, y, okx, oky, same), Unit{})
        case Inr{later}:
          later_member(~S, ~step, x, y, p, member_state(~S, ~step, ~E, ~code, ~Safe, ~closed, ~inj,
            p, e, x, step(y), okx, closed(e, y, oky), later))

# A loop closing strictly before n steps.
def closes(~S: Data, ~step: S -> S, s: S, n: Nat) -> Type:
  &i:Nat -> &q:Nat -> loops(~S, ~step, 1n+q, run(~S, ~step, i, s)) &
    I.covers(1n+Nat.add(i, 1n+q), n)

def closes_now(~S: Data, ~step: S -> S, -s: S, -n: Nat,
  r: (&q:Nat -> {s == run(~S, ~step, q, step(s)) : S} & I.covers(1n+q, n))) ->
    closes(~S, ~step, s, 1n+n):
  (+q, same, lt) = r
  (0n, q, Equal.sym(S, s, run(~S, ~step, q, step(s)), same), lt)

def closes_later(~S: Data, ~step: S -> S, -s: S, -n: Nat, r: closes(~S, ~step, step(s), n)) ->
    closes(~S, ~step, s, 1n+n):
  (i, q, e, lt) = r
  (1n+i, q, e, lt)

def repeats_state(~S: Data, ~step: S -> S, ~E: Data, ~code: E -> S -> Nat, ~Safe: E -> S -> Data,
  ~closed: @e:E -> @s:S -> Safe(e, s) -> Safe(e, step(s)),
  ~inj: @e:E -> @x:S -> @y:S -> Safe(e, x) -> Safe(e, y) -> {code(e, x) == code(e, y) : Nat} ->
    {x == y : S},
  n: Nat, +e: E, +s: S, +ok: Safe(e, s),
  found: repeats(trace(~S, ~step, ~E, ~code, n, e, s))) -> closes(~S, ~step, s, n):
  match n:
    case 0n:
      match found:
    case 1n+p:
      match found:
        case Inl{here}:
          closes_now(~S, ~step, s, p, member_state(~S, ~step, ~E, ~code, ~Safe, ~closed, ~inj,
            p, e, s, step(s), ok, closed(e, s, ok), here))
        case Inr{later}:
          closes_later(~S, ~step, s, p, repeats_state(~S, ~step, ~E, ~code, ~Safe, ~closed, ~inj,
            p, e, step(s), closed(e, s, ok), later))

def closes_within(~S: Data, ~step: S -> S, +s: S, -n: Nat, r: closes(~S, ~step, s, 1n+n)) ->
    cycle_within(~S, ~step, s, n):
  (+i, +q, e, lt) = r
  (i, 1n+q, Unit{}, from_loop(~S, ~step, s, i, 1n+q, e), lt)

# From any safe state there are i and p > 0 with i + p <= bound and
# run(i) == run(i + p). A theorem, not a program: it lists bound states.
law revisits:
  for ~S: Data
  for ~step: S -> S
  for ~E: Data
  for ~code: E -> S -> Nat
  for ~Safe: E -> S -> Data
  for ~bound: E -> Nat
  for ~closed: @e:E -> @s:S -> Safe(e, s) -> Safe(e, step(s))
  for ~coded: @e:E -> @s:S -> Safe(e, s) -> I.covers(1n+code(e, s), bound(e))
  for ~inj: @e:E -> @x:S -> @y:S -> Safe(e, x) -> Safe(e, y) -> {code(e, x) == code(e, y) : Nat} ->
    {x == y : S}
  for +e: E
  for +s: S
  for +ok: Safe(e, s)
  cycle_within(~S, ~step, s, bound(e))

def revisits(S, step, E, code, Safe, bound, closed, coded, inj, e, s, ok):
  closes_within(~S, ~step, s, bound(e),
    repeats_state(~S, ~step, ~E, ~code, ~Safe, ~closed, ~inj, 1n+bound(e), e, s, ok,
      pigeonhole(bound(e), trace(~S, ~step, ~E, ~code, 1n+bound(e), e, s),
        trace_below(~S, ~step, ~E, ~code, ~Safe, ~bound, ~closed, ~coded, 1n+bound(e), e, s, ok),
        trace_len(~S, ~step, ~E, ~code, 1n+bound(e), e, s))))

def widen(~S: Data, ~step: S -> S, -s: S, +n: Nat, +m: Nat, le: I.covers(n, m),
  r: cycle_within(~S, ~step, s, n)) -> cycle_within(~S, ~step, s, m):
  (+i, +p, pos, e, fit) = r
  (i, p, pos, e, le_trans(Nat.add(i, p), n, m, fit, le))

# `find` for a numbered machine: total, and evaluates bits(e) but never
# bound(e). bits(e) is any k with bound(e) <= 2^k; `room` proves it.
law first_repeat:
  for ~S: Data
  for ~step: S -> S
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
  for ~room: @e:E -> I.covers(bound(e), pow2(bits(e)))
  for +e: E
  for +s: S
  for +ok: Safe(e, s)
  cycle(~S, ~step, s)

def first_repeat(S, step, eq, sound, complete, E, code, Safe, bound, closed, coded, inj, bits,
  room, e, s, ok):
  find(~S, ~step, ~eq, ~sound, ~complete, bits(e), s,
    u => widen(~S, ~step, s, bound(e), pow2(bits(e)), room(e),
      revisits(~S, ~step, ~E, ~code, ~Safe, ~bound, ~closed, ~coded, ~inj, e, s, ok)))

law first_repeat_least:
  for ~S: Data
  for ~step: S -> S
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
  for ~room: @e:E -> I.covers(bound(e), pow2(bits(e)))
  for +e: E
  for +s: S
  for +ok: Safe(e, s)
  minimal(~S, ~step, s, first_repeat(~S, ~step, ~eq, ~sound, ~complete, ~E, ~code, ~Safe,
    ~bound, ~closed, ~coded, ~inj, ~bits, ~room, e, s, ok))

def first_repeat_least(S, step, eq, sound, complete, E, code, Safe, bound, closed, coded, inj,
  bits, room, e, s, ok):
  find_least(~S, ~step, ~eq, ~sound, ~complete, bits(e), s,
    u => widen(~S, ~step, s, bound(e), pow2(bits(e)), room(e),
      revisits(~S, ~step, ~E, ~code, ~Safe, ~bound, ~closed, ~coded, ~inj, e, s, ok)),
    widen(~S, ~step, s, bound(e), pow2(bits(e)), room(e),
      revisits(~S, ~step, ~E, ~code, ~Safe, ~bound, ~closed, ~coded, ~inj, e, s, ok)))

def within(~S: Data, ~step: S -> S, s: S, n: Nat, c: cycle(~S, ~step, s)) -> Type:
  (i, p, pos, e) = c
  I.covers(Nat.add(i, p), n)

def add_least(+j: Nat, +r: Nat, +n: Nat, fit: I.covers(Nat.add(j, r), n),
  +a: Nat, +b: Nat, small: I.covers(a, j) & I.covers(b, r)) -> I.covers(Nat.add(a, b), n):
  (x, y) = small
  le_trans(Nat.add(a, b), Nat.add(j, r), n, I.combine(a, j, b, r, x, y), fit)

def least_fit(~S: Data, ~step: S -> S, -s: S, +n: Nat, +i: Nat, +p: Nat,
  small: least(~S, ~step, s, i, p), some: cycle_within(~S, ~step, s, n)) ->
    I.covers(Nat.add(i, p), n):
  (+j, +r, pos, e, fit) = some
  add_least(j, r, n, fit, i, p, small(j, r, pos, e))

def least_within(~S: Data, ~step: S -> S, -s: S, +n: Nat, c: cycle(~S, ~step, s),
  small: minimal(~S, ~step, s, c), some: cycle_within(~S, ~step, s, n)) ->
    within(~S, ~step, s, n, c):
  (+i, +p, pos, e) = c
  least_fit(~S, ~step, s, n, i, p, small, some)

# The repeat found ends within the bound.
law first_repeat_within:
  for ~S: Data
  for ~step: S -> S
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
  for ~room: @e:E -> I.covers(bound(e), pow2(bits(e)))
  for +e: E
  for +s: S
  for +ok: Safe(e, s)
  within(~S, ~step, s, bound(e), first_repeat(~S, ~step, ~eq, ~sound, ~complete, ~E, ~code,
    ~Safe, ~bound, ~closed, ~coded, ~inj, ~bits, ~room, e, s, ok))

def first_repeat_within(S, step, eq, sound, complete, E, code, Safe, bound, closed, coded, inj,
  bits, room, e, s, ok):
  least_within(~S, ~step, s, bound(e),
    first_repeat(~S, ~step, ~eq, ~sound, ~complete, ~E, ~code, ~Safe, ~bound, ~closed, ~coded,
      ~inj, ~bits, ~room, e, s, ok),
    first_repeat_least(~S, ~step, ~eq, ~sound, ~complete, ~E, ~code, ~Safe, ~bound, ~closed,
      ~coded, ~inj, ~bits, ~room, e, s, ok),
    revisits(~S, ~step, ~E, ~code, ~Safe, ~bound, ~closed, ~coded, ~inj, e, s, ok))

# A two-state instance. The BendTT kernel checks a template only through an
# instance, so without one --verdict calls the templates above out of scope.

def blink_eq(a: Bool, b: Bool) -> Bool:
  Bool.not(Bool.xor(a, b))

def blink_sound(a: Bool, b: Bool, e: {blink_eq(a, b) == True{} : Bool}) -> {a == b : Bool}:
  match a b:
    case False{} False{}:
      {==}
    case False{} True{}:
      Empty.absurd({False{} == True{} : Bool}, clash(e))
    case True{} False{}:
      Empty.absurd({True{} == False{} : Bool}, clash(e))
    case True{} True{}:
      {==}

def blink_same(a: Bool) -> {blink_eq(a, a) == True{} : Bool}:
  match a:
    case False{}:
      {==}
    case True{}:
      {==}

def blink_complete(+a: Bool, b: Bool, e: {a == b : Bool}) -> {blink_eq(a, b) == True{} : Bool}:
  %e : {blink_eq(a, _) == True{} : Bool}
  blink_same(a)

def blink_code(e: Unit, s: Bool) -> Nat:
  match s:
    case False{}:
      0n
    case True{}:
      1n

def blink_coded(e: Unit, s: Bool, ok: Unit) -> I.covers(1n+blink_code(e, s), 2n):
  match s:
    case False{}:
      Unit{}
    case True{}:
      Unit{}

def blink_inj(e: Unit, a: Bool, b: Bool, x: Unit, y: Unit,
  same: {blink_code(e, a) == blink_code(e, b) : Nat}) -> {a == b : Bool}:
  match a b:
    case False{} False{}:
      {==}
    case False{} True{}:
      %same : {False{} == Nat.is_gt(_, 0n) : Bool}
      {==}
    case True{} False{}:
      %same : {True{} == Nat.is_gt(_, 0n) : Bool}
      {==}
    case True{} True{}:
      {==}

def blink_within(s: Bool) -> within(~Bool, ~Bool.not, s, 2n, first_repeat(~Bool, ~Bool.not,
    ~blink_eq, ~blink_sound, ~(+x => y => e => blink_complete(x, y, e)), ~Unit, ~blink_code,
    ~(e => s => Unit), ~(e => 2n),
    ~(e => s => ok => Unit{}), ~blink_coded, ~blink_inj, ~(e => 1n), ~(e => Unit{}),
    Unit{}, s, Unit{})):
  first_repeat_within(~Bool, ~Bool.not,
    ~blink_eq, ~blink_sound, ~(+x => y => e => blink_complete(x, y, e)), ~Unit, ~blink_code,
    ~(e => s => Unit), ~(e => 2n),
    ~(e => s => ok => Unit{}), ~blink_coded, ~blink_inj, ~(e => 1n), ~(e => Unit{}),
    Unit{}, s, Unit{})
