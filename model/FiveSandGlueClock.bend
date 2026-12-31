import Base
import ./Arith.bend as A
import ./FiveBoard.bend as P
import ./FiveTurns.bend as Tn
import ./Machine.bend as M
import ./Timing.bend as T

# The clocks of the unloaders 6 and 8 for sand, over one visit of theirs. FiveTurns has the
# steps on numbers; here x is what FiveSand calls x6 or x8, and u what it calls u6 or u8.
# v: how often the unloader was visited in this tick, 0 or 1.

def unseen(v: Nat) -> Nat:
  match v:
    case 0n:
      1n
    case 1n+w:
      0n

def rest_of(v: Nat, u: Nat) -> Nat:
  match v:
    case 0n:
      u
    case 1n+w:
      A.pred(u)

# The visits of rest after a visit without a move.
def run_on(u: Nat) -> Nat:
  match u:
    case 0n:
      1n
    case 1n+p:
      1n+p

# What the speeds of both timings meet.
def Speed(+unit: U32, +full: U32) -> Data:
  M.Both(M.No(T.tall32(full)), M.Both(T.Le(T.val(unit), T.val(full)), M.Both(T.Le(Nat.mul(1n+Tn.top(True{}), T.val(full)), Nat.mul(17n, T.val(unit))),
    M.Both(T.Le(Nat.mul(1n+Tn.top(False{}), T.val(full)), Nat.mul(11n, T.val(unit))), T.Le(1n+Nat.mul(5n, T.val(unit)), T.val(full))))))

def exact_three() -> T.Le(Nat.mul(1n+Tn.top(True{}), T.val(60)), Nat.mul(17n, T.val(11))):
  Tn.round_three(11, 60, ({==}, ({==}, ({==}, {==}))), {==}, {==}, {==}, {==})

def exact_two() -> T.Le(Nat.mul(1n+Tn.top(False{}), T.val(60)), Nat.mul(11n, T.val(11))):
  Tn.round_two(11, 60, ({==}, ({==}, ({==}, {==}))), {==}, {==}, {==})

def exact_rest() -> T.Le(1n+Nat.mul(5n, T.val(11)), T.val(60)):
  Tn.round_rest(11, 60, ({==}, ({==}, ({==}, {==}))), {==})

def float_three() -> T.Le(Nat.mul(1n+Tn.top(True{}), T.val(11439011)), Nat.mul(17n, T.val(2097152))):
  Tn.round_three(2097152, 11439011, ({==}, ({==}, ({==}, {==}))), {==}, {==}, {==}, {==})

def float_two() -> T.Le(Nat.mul(1n+Tn.top(False{}), T.val(11439011)), Nat.mul(11n, T.val(2097152))):
  Tn.round_two(2097152, 11439011, ({==}, ({==}, ({==}, {==}))), {==}, {==}, {==})

def float_rest() -> T.Le(1n+Nat.mul(5n, T.val(2097152)), T.val(11439011)):
  Tn.round_rest(2097152, 11439011, ({==}, ({==}, ({==}, {==}))), {==})

def float_unit() -> T.Le(T.val(2097152), T.val(11439011)):
  T.le_val(2097152, 11439011, {==})

def speed_of(+unit: U32, +full: U32, +a: M.No(T.tall32(full)), +b: T.Le(T.val(unit), T.val(full)), +c: T.Le(Nat.mul(1n+Tn.top(True{}), T.val(full)), Nat.mul(17n, T.val(unit))),
    +d: T.Le(Nat.mul(1n+Tn.top(False{}), T.val(full)), Nat.mul(11n, T.val(unit))), +e: T.Le(1n+Nat.mul(5n, T.val(unit)), T.val(full))) -> Speed(unit, full):
  (a, (b, (c, (d, e))))

def exact_speed() -> Speed(11, 60):
  speed_of(11, 60, {==}, {==}, exact_three(), exact_two(), exact_rest())

def float_speed() -> Speed(2097152, 11439011):
  speed_of(2097152, 11439011, {==}, float_unit(), float_three(), float_two(), float_rest())

# Large numbers: they are put in by an equation, so that nobody counts them.
def speed_is(+unit: U32, +full: U32, +u: U32, +f: U32, +eu: {unit == u : U32}, +ef: {full == f : U32}, +s: Speed(unit, full)) -> Speed(u, f):
  %eu : Speed(_, f)
  %ef : Speed(unit, _)
  s

def speed(t: M.Timing) -> Speed(P.unit(t), P.full(t)):
  match t:
    case M.Nominal{}:
      speed_is(11, 60, P.unit(M.Nominal{}), P.full(M.Nominal{}), {==}, {==}, exact_speed())
    case M.Float{}:
      speed_is(2097152, 11439011, P.unit(M.Float{}), P.full(M.Float{}), {==}, {==}, float_speed())

# three: silicon goes round too, as with 6. n: the visits after which sand surely had its turn.
def turns(three: Bool) -> Nat:
  match three:
    case True{}:
      17n
    case False{}:
      11n

def round_in(three: Bool, +unit: U32, +full: U32, +c: T.Le(Nat.mul(1n+Tn.top(True{}), T.val(full)), Nat.mul(17n, T.val(unit))), +d: T.Le(Nat.mul(1n+Tn.top(False{}), T.val(full)), Nat.mul(11n, T.val(unit)))) ->
    T.Le(Nat.mul(1n+Tn.top(three), T.val(full)), Nat.mul(turns(three), T.val(unit))):
  match three:
    case True{}:
      c
    case False{}:
      d

def round(+three: Bool, +unit: U32, +full: U32, s: Speed(unit, full)) -> T.Le(Nat.mul(1n+Tn.top(three), T.val(full)), Nat.mul(turns(three), T.val(unit))):
  (a, s1) = s
  (b, s2) = s1
  (c, s3) = s2
  (d, e) = s3
  round_in(three, unit, full, c, d)

def small(+time: U32, +unit: U32, +full: U32, s: Speed(unit, full), +h: T.Le(T.val(time), T.val(full))) -> Tn.Small(time, unit, full):
  (a, s1) = s
  (b, s2) = s1
  (a, (h, b))

def low_rest(+unit: U32, +full: U32, s: Speed(unit, full)) -> T.Le(1n+Nat.mul(5n, T.val(unit)), T.val(full)):
  (a, s1) = s
  (b, s2) = s1
  (c, s3) = s2
  (d, e) = s3
  e

# x more visits, after this tick's one, until sand has had its turn, and u visits of rest.
def Clock(+three: Bool, +unit: U32, +full: U32, +time: U32, +last: M.Item, +v: Nat, +x: Nat, +u: Nat) -> Data:
  M.Both(T.Le(T.val(time), T.val(full)), M.Both(Tn.Due(T.val(time), Tn.away(three, last, M.Sand{}), Nat.add(unseen(v), x), T.val(unit), T.val(full)),
    M.Both(T.Le(1n, Nat.add(unseen(v), x)), Tn.Rest(T.val(time), rest_of(v, u), T.val(unit), T.val(full)))))

# ---- The timer isn't full ----

def rest_wait(u: Nat, +time: U32, +unit: U32, +full: U32, +s: Speed(unit, full), +h: T.Le(T.val(time), T.val(full)), +r: Tn.Rest(T.val(time), u, T.val(unit), T.val(full)),
    +w: M.Yes(U32.is_lt((time + unit : U32), full))) -> Tn.Rest(T.val((time + unit : U32)), A.pred(run_on(u)), T.val(unit), T.val(full)):
  match u:
    case 0n:
      A.le_trans(T.val((time + unit : U32)), 1n+T.val((time + unit : U32)), T.val(full), A.le_succ(T.val((time + unit : U32))), T.lt_val((time + unit : U32), full, w))
    case 1n+p:
      Tn.rest_on(T.val(time), p, T.val(unit), T.val(full), T.val((time + unit : U32)), low_rest(unit, full, s), r, Tn.sum_most(time, unit, full, small(time, unit, full, s, h)))

law waits:
  for +three: Bool
  for +unit: U32
  for +full: U32
  for +time: U32
  for +last: M.Item
  for +x: Nat
  for +u: Nat
  for +v: Nat
  for +s: Speed(unit, full)
  for +c: Clock(three, unit, full, time, last, 0n, x, u)
  for +w: M.Yes(U32.is_lt((time + unit : U32), full))
  Clock(three, unit, full, (time + unit : U32), last, 1n+v, x, run_on(u))

def waits(three, unit, full, time, last, x, u, v, s, c, w):
  (+h, +c1) = c
  (+d, +c2) = c1
  (+o, +r) = c2
  +lt = {T.lt_val((time + unit : U32), full, w) : T.Le(1n+T.val((time + unit : U32)), T.val(full))}
  +d2 = {Tn.due_on(T.val(time), Tn.away(three, last, M.Sand{}), x, T.val(unit), T.val(full), T.val((time + unit : U32)), d, Tn.sum_least(time, unit, full, small(time, unit, full, s, h))) :
    Tn.Due(T.val((time + unit : U32)), Tn.away(three, last, M.Sand{}), x, T.val(unit), T.val(full))}
  (A.le_trans(T.val((time + unit : U32)), 1n+T.val((time + unit : U32)), T.val(full), A.le_succ(T.val((time + unit : U32))), lt),
    (d2, (Tn.due_left(T.val((time + unit : U32)), Tn.away(three, last, M.Sand{}), x, T.val(unit), T.val(full), d2, lt), rest_wait(u, time, unit, full, s, h, r, w))))

# ---- The timer is full: a step ----

# Then its rest is over.
def rested_or(u: Nat, +time: U32, +unit: U32, +full: U32, +s: Speed(unit, full), +h: T.Le(T.val(time), T.val(full)), +r: Tn.Rest(T.val(time), u, T.val(unit), T.val(full)),
    +g: M.No(U32.is_lt((time + unit : U32), full))) -> T.Le(u, 0n):
  match u:
    case 0n:
      {==}
    case 1n+p:
      Empty.absurd(T.Le(1n+p, 0n), M.clash(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Claim{T.V{1n}, T.V{0n}}],
        [T.val((time + unit : U32)), T.val(full)], (Tn.rested(T.val(time), p, T.val(unit), T.val(full), T.val((time + unit : U32)), low_rest(unit, full, s), r,
          Tn.sum_most(time, unit, full, small(time, unit, full, s, h))), (T.nlt_val((time + unit : U32), full, g), Unit{})), {==})))

law rested:
  for +three: Bool
  for +unit: U32
  for +full: U32
  for +time: U32
  for +last: M.Item
  for +x: Nat
  for +u: Nat
  for +s: Speed(unit, full)
  for +c: Clock(three, unit, full, time, last, 0n, x, u)
  for +g: M.No(U32.is_lt((time + unit : U32), full))
  T.Le(u, 0n)

def rested(three, unit, full, time, last, x, u, s, c, g):
  (+h, +c1) = c
  (+d, +c2) = c1
  (+o, +r) = c2
  rested_or(u, time, unit, full, s, h, r, g)

# What a step leaves on the timer: moved says if an item went.
def left_on(moved: Bool, now: U32, full: U32) -> U32:
  match moved:
    case False{}:
      M.lower(now, full)
    case True{}:
      (now - full : U32)

def rest_after(moved: Bool) -> Nat:
  match moved:
    case False{}:
      1n
    case True{}:
      5n

def low(moved: Bool, +time: U32, +unit: U32, +full: U32, +h: Tn.Small(time, unit, full), +g: M.No(U32.is_lt((time + unit : U32), full))) ->
    Tn.Low(left_on(moved, (time + unit : U32), full), time, unit, full):
  match moved:
    case False{}:
      Tn.low_full(time, unit, full, h, g)
    case True{}:
      Tn.low_over(time, unit, full, h, g)

def low_top(+S: U32, +time: U32, +unit: U32, +full: U32, h: Tn.Low(S, time, unit, full)) -> T.Le(T.val(S), T.val(full)):
  (a, b) = h
  a

def low_sum(+S: U32, +time: U32, +unit: U32, +full: U32, h: Tn.Low(S, time, unit, full)) -> T.Le(Nat.add(T.val(time), T.val(unit)), Nat.add(T.val(S), T.val(full))):
  (a, b) = h
  b

def rest_new(moved: Bool, +time: U32, +unit: U32, +full: U32, +h: Tn.Small(time, unit, full), +g: M.No(U32.is_lt((time + unit : U32), full))) ->
    Tn.Rest(T.val(left_on(moved, (time + unit : U32), full)), A.pred(rest_after(moved)), T.val(unit), T.val(full)):
  match moved:
    case False{}:
      low_top(M.lower((time + unit : U32), full), time, unit, full, Tn.low_full(time, unit, full, h, g))
    case True{}:
      Tn.rest_after(unit, full, time, h, g)

def turns_one(three: Bool) -> T.Le(1n, turns(three)):
  match three:
    case True{}:
      {==}
    case False{}:
      {==}

# Sand had its turn: it was taken, or passed over since it can't be moved.
law again:
  for +three: Bool
  for +moved: Bool
  for +unit: U32
  for +full: U32
  for +time: U32
  for +last: M.Item
  for +next: M.Item
  for +x: Nat
  for +u: Nat
  for +v: Nat
  for +s: Speed(unit, full)
  for +c: Clock(three, unit, full, time, last, 0n, x, u)
  for +g: M.No(U32.is_lt((time + unit : U32), full))
  Clock(three, unit, full, left_on(moved, (time + unit : U32), full), next, 1n+v, turns(three), rest_after(moved))

def again(three, moved, unit, full, time, last, next, x, u, v, s, c, g):
  (+h, +c1) = c
  (+d, +c2) = c1
  +sm = {small(time, unit, full, s, h) : Tn.Small(time, unit, full)}
  +S = {left_on(moved, (time + unit : U32), full) : U32}
  (low_top(S, time, unit, full, low(moved, time, unit, full, sm, g)),
    (Tn.due_new(T.val(S), Tn.away(three, next, M.Sand{}), Tn.top(three), turns(three), T.val(unit), T.val(full), Tn.away_top(three, next, M.Sand{}), round(three, unit, full, s)),
      (turns_one(three), rest_new(moved, time, unit, full, sm, g))))

# With two steps to go some visits are left after this one.
def some_left(x: Nat, +ti: Nat, +w: Nat, +u: Nat, +f: Nat, +d: Tn.Due(ti, w, 1n+x, u, f), +h: T.Le(ti, f), +b: T.Le(1n+Nat.mul(5n, u), f), +o: T.Le(1n, w)) -> T.Le(1n, x):
  match x:
    case 0n:
      Empty.absurd(T.Le(1n, 0n), M.clash(T.lin(T.Claim{T.K{1n}, T.K{0n}},
        [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Times{1n, T.V{2n}}}}, T.Claim{T.V{1n}, T.V{3n}}, T.Claim{T.Plus{T.K{1n}, T.Times{5n, T.V{2n}}}, T.V{3n}}, T.Claim{T.Times{2n, T.V{3n}}, T.V{0n}}],
        [Nat.mul(1n+w, f), ti, u, f], (d, (h, (b, (A.mul_le_mul_r(2n, 1n+w, f, o), Unit{})))), {==})))
    case 1n+p:
      A.zero_le(p)

# Something else went, and sand is nearer now.
law nearer:
  for +three: Bool
  for +moved: Bool
  for +unit: U32
  for +full: U32
  for +time: U32
  for +last: M.Item
  for +next: M.Item
  for +x: Nat
  for +u: Nat
  for +v: Nat
  for +s: Speed(unit, full)
  for +c: Clock(three, unit, full, time, last, 0n, x, u)
  for +g: M.No(U32.is_lt((time + unit : U32), full))
  for +n: T.Le(1n+Tn.away(three, next, M.Sand{}), Tn.away(three, last, M.Sand{}))
  Clock(three, unit, full, left_on(moved, (time + unit : U32), full), next, 1n+v, x, rest_after(moved))

def nearer(three, moved, unit, full, time, last, next, x, u, v, s, c, g, n):
  (+h, +c1) = c
  (+d, +c2) = c1
  +sm = {small(time, unit, full, s, h) : Tn.Small(time, unit, full)}
  +S = {left_on(moved, (time + unit : U32), full) : U32}
  +lo = {low(moved, time, unit, full, sm, g) : Tn.Low(S, time, unit, full)}
  (low_top(S, time, unit, full, lo),
    (Tn.due_step(T.val(time), Tn.away(three, last, M.Sand{}), Tn.away(three, next, M.Sand{}), x, T.val(unit), T.val(full), T.val(S), d, n, low_sum(S, time, unit, full, lo)),
      (some_left(x, T.val(time), Tn.away(three, last, M.Sand{}), T.val(unit), T.val(full), d, h, low_rest(unit, full, s),
        A.le_trans(1n, 1n+Tn.away(three, next, M.Sand{}), Tn.away(three, last, M.Sand{}), A.zero_le(Tn.away(three, next, M.Sand{})), n)),
        rest_new(moved, time, unit, full, sm, g))))

# ---- The next tick ----

def night_x(x: Nat, +o: T.Le(1n, x)) -> {1n+A.pred(x) == x : Nat}:
  match x:
    case 0n:
      Empty.absurd({1n+0n == 0n : Nat}, M.clash(o))
    case 1n+p:
      {==}

# It waits for a visit again: one visit less is left after that one.
law night:
  for +three: Bool
  for +unit: U32
  for +full: U32
  for +time: U32
  for +last: M.Item
  for +v: Nat
  for +x: Nat
  for +u: Nat
  for +c: Clock(three, unit, full, time, last, 1n+v, x, u)
  Clock(three, unit, full, time, last, 0n, A.pred(x), A.pred(u))

def night(three, unit, full, time, last, v, x, u, c):
  (+h, +c1) = c
  (+d, +c2) = c1
  (+o, +r) = c2
  (h, ((%Equal.sym(Nat, 1n+A.pred(x), x, night_x(x, o)) : Tn.Due(T.val(time), Tn.away(three, last, M.Sand{}), _, T.val(unit), T.val(full))
    d), (A.zero_le(A.pred(x)), r)))
