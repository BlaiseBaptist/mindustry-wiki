import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as D
import ./Machine.bend as M
import ./Stock.bend as St
import ./Timing.bend as T

# Where the items on a plain belt stand after a visit: none falls back by more
# than a rounding (32 of 536870912), and behind another item none gets past
# 0.7 of the belt, so that nothing enters from the side before it is alone.

def speed() -> U32:
  18790482

# An item with q to go on: on the belt, and not further back than mm, but for n.
def Spot(+mm: Nat, +n: Nat, +q: U32) -> Data:
  M.Both(T.Below(q, M.one()), T.Le(mm, Nat.add(T.val(q), n)))

def spot_top(+mm: Nat, +n: Nat, +q: U32, h: Spot(mm, n, q)) -> T.Below(q, M.one()):
  (a, b) = h
  a

def spot_low(+mm: Nat, +n: Nat, +q: U32, h: Spot(mm, n, q)) -> T.Le(mm, Nat.add(T.val(q), n)):
  (a, b) = h
  b

# ---- No item falls back ----

def Keeps(+q: U32, +x: U32) -> Data:
  T.Le(T.val(q), Nat.add(T.val(x), 32n))

def pick_keeps(b: Bool, +q: U32, +x: U32, +y: U32, hx: Keeps(q, x), hy: Keeps(q, y)) -> Keeps(q, M.pick(b, x, y)):
  match b:
    case True{}:
      hx
    case False{}:
      hy

def end_go(+q: U32, +o: U32, +tq: T.Below(q, o)) -> Keeps(q, o):
  A.le_trans(T.val(q), T.val(o), Nat.add(T.val(o), 32n), T.le_val(q, o, tq), A.le_add_r(T.val(o), 32n))

def end_keeps(+q: U32, +tq: T.Below(q, M.one())) -> Keeps(q, M.one()):
  end_go(q, M.one(), tq)

def cut_keeps(+q: U32, +x: U32, +tq: T.Below(q, M.one()), +h: Keeps(q, x)) -> Keeps(q, M.within(M.lower(x, M.one()))):
  pick_keeps(U32.is_lt(M.one(), M.lower(x, M.one())), q, M.one(), M.lower(x, M.one()), end_keeps(q, tq), pick_keeps(U32.is_lt(M.one(), x), q, M.one(), x, end_keeps(q, tq), h))

def step_sum(+q: Nat, +m: Nat, +s: Nat, +r: Nat, +a: T.Le(Nat.add(q, m), s), +b: T.Le(s, Nat.add(r, 32n))) -> T.Le(q, Nat.add(r, 32n)):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{3n}, T.K{32n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Claim{T.V{2n}, T.Plus{T.V{3n}, T.K{32n}}}], [q, m, s, r], (a, (b, Unit{})), {==})

def step_keeps(+q: U32, +m: U32, +tq: T.Below(q, M.one()), +um: T.Under(m, 536870912)) -> Keeps(q, M.rounded((q + m : U32))):
  step_sum(T.val(q), T.val(m), T.val((q + m : U32)), T.val(M.rounded((q + m : U32))),
    T.add_least(q, m, T.small(q, M.one(), tq, D.k1()), T.small(m, 536870912, T.lt_le(m, 536870912, um), D.k2())),
    T.round_loses((q + m : U32), T.push_top(q, m, tq, um)))

# What a follower steps is at most the speed.
def step_most(+x: U32) -> T.Below(M.lower(x, speed()), speed()):
  D.lower_right(x, speed(), U32.is_lt(speed(), x), {==})

def step_short(+x: U32) -> T.Under(M.lower(x, speed()), 536870912):
  T.lt_of(M.lower(x, speed()), speed(), 536870912, step_most(x), {==})

def lead_keeps(+q: U32, +tq: T.Below(q, M.one())) -> Keeps(q, M.lead(q, speed(), M.one())):
  cut_keeps(q, M.rounded((q + speed() : U32)), tq, step_keeps(q, speed(), tq, {==}))

def follow_keeps(+q: U32, +ahead: U32, +tq: T.Below(q, M.one())) -> Keeps(q, M.follow(q, ahead, speed(), M.one())):
  +x = {M.above(M.above(ahead, M.gap()), q) : U32}
  cut_keeps(q, M.rounded((q + M.lower(x, speed()) : U32)), tq, step_keeps(q, M.lower(x, speed()), tq, step_short(x)))

# ---- Behind another item it stays short of 0.7 ----

def top() -> U32:
  375809632

# 0.6 of the belt, rounded up.
def six() -> U32:
  322122560

def cut_top(+x: U32, +h: T.Below(x, top())) -> T.Below(M.within(M.lower(x, M.one())), top()):
  T.below_trans(M.within(M.lower(x, M.one())), M.lower(x, M.one()), top(), T.within_le(M.lower(x, M.one())),
    T.below_trans(M.lower(x, M.one()), x, top(), T.lower_le(x, M.one(), U32.is_lt(M.one(), x), {==}), h))

def sum_low(+q: U32, +m: U32, +h: U32, +k: U32, +t: U32, +th: M.No(T.tall32(h)), +tk: M.No(T.tall32(k)), +x: T.Below(q, h), +y: T.Below(m, k), +e: T.Under((h + k : U32), t),
  +c: T.Under(t, 1073741824), +ok: M.Yes(T.capped((t - 1 : U32), top()))) -> T.Below(M.rounded((q + m : U32)), top()):
  +u = {T.sum_top(q, m, h, k, t, th, tk, x, y, e) : T.Under((q + m : U32), t)}
  T.rounded_under((q + m : U32), (t - 1 : U32), top(), T.lt_down((q + m : U32), t, u), T.lt_of((q + m : U32), t, 1073741824, T.lt_le((q + m : U32), t, u), c), ok)

def twice(+a: Nat, +b: Nat, +x: T.Le(1n+a, b), +y: T.Le(1n+b, a)) -> Empty:
  T.false_le(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{0n}}], [a, b], (x, (y, Unit{})), {==}))

def not_under(+a: U32, +b: U32, c: Bool, +ec: {U32.is_lt(b, a) == c : Bool}, +e: T.Under(a, b)) -> M.No(c):
  match c:
    case True{}:
      Empty.absurd(M.No(True{}), twice(T.val(a), T.val(b), T.lt_val(a, b, e), T.lt_val(b, a, ec)))
    case False{}:
      {==}

def ahead_left(b: Bool, +ahead: U32, +ta: T.Below(ahead, M.one()), +e: {U32.is_lt(M.gap(), ahead) == b : Bool}) -> T.Below(M.pick(b, M.rounded((ahead - M.gap() : U32)), 0), six()):
  match b:
    case True{}:
      +d = {T.drop_le(ahead, M.gap(), 322122544, {==}, {==}, ta, not_under(M.gap(), ahead, U32.is_lt(ahead, M.gap()), {==}, e)) : T.Below((ahead - M.gap() : U32), 322122544)}
      T.rounded_under((ahead - M.gap() : U32), 322122544, six(), d, T.lt_of((ahead - M.gap() : U32), 322122544, 1073741824, d, {==}), {==})
    case False{}:
      {==}

def still_no(+x: U32, +q: U32, +g: U32, +e: T.Under(q, x), +hx: T.Below(x, g), +hq: {U32.is_le(q, g) == False{} : Bool}) -> Empty:
  twice(T.val(q), T.val(g), A.le_trans(1n+T.val(q), T.val(x), T.val(g), T.lt_val(q, x, e), T.le_val(x, g, hx)), T.nle_val(q, g, hq))

# Past 0.6 a follower stands still: the item ahead is not more than 0.4 in front.
def still(+x: U32, +q: U32, b: Bool, +e: {U32.is_lt(q, x) == b : Bool}, +hx: T.Below(x, six()), +hq: {U32.is_le(q, six()) == False{} : Bool}) ->
    {M.pick(b, M.rounded((x - q : U32)), 0) == 0 : U32}:
  match b:
    case True{}:
      Empty.absurd({M.rounded((x - q : U32)) == 0 : U32}, still_no(x, q, six(), e, hx, hq))
    case False{}:
      {==}

def far_go(b: Bool, +q: U32, +ahead: U32, +tq: T.Below(q, top()), +ta: T.Below(ahead, M.one()), +e: {U32.is_le(q, six()) == b : Bool}) ->
    T.Below(M.rounded((q + M.lower(M.above(M.above(ahead, M.gap()), q), speed()) : U32)), top()):
  match b:
    case True{}:
      sum_low(q, M.lower(M.above(M.above(ahead, M.gap()), q), speed()), six(), speed(), 340913043, {==}, {==}, e, step_most(M.above(M.above(ahead, M.gap()), q)), {==}, {==}, {==})
    case False{}:
      %Equal.sym(U32, M.above(M.above(ahead, M.gap()), q), 0, still(M.above(ahead, M.gap()), q, U32.is_lt(q, M.above(ahead, M.gap())), {==}, ahead_left(U32.is_lt(M.gap(), ahead), ahead, ta, {==}), e)) :
        T.Below(M.rounded((q + M.lower(_, speed()) : U32)), top())
      sum_low(q, 0, top(), 0, 375809633, {==}, {==}, tq, {==}, {==}, {==}, {==})

def follow_top(+q: U32, +ahead: U32, +tq: T.Below(q, top()), +ta: T.Below(ahead, M.one())) -> T.Below(M.follow(q, ahead, speed(), M.one()), top()):
  cut_top(M.rounded((q + M.lower(M.above(M.above(ahead, M.gap()), q), speed()) : U32)), far_go(U32.is_le(q, six()), q, ahead, tq, ta, {==}))

# ---- A whole belt ----

def items(load: M.Load) -> Nat:
  match load:
    case M.Empty{}:
      0n
    case M.One{a, p}:
      1n
    case M.Two{a, p, b, q}:
      2n
    case M.Three{a, p, b, q, c, r}:
      3n

# Every item is at a spot, and the last of two or three is short of 0.7.
def Spread(+mm: Nat, +n: Nat, load: M.Load) -> Data:
  match load:
    case M.Empty{}:
      Unit
    case M.One{a, +p}:
      Spot(mm, n, p)
    case M.Two{a, +p, b, +q}:
      M.Both(Spot(mm, n, p), M.Both(Spot(mm, n, q), T.Below(q, top())))
    case M.Three{a, +p, b, +q, c, +r}:
      M.Both(Spot(mm, n, p), M.Both(Spot(mm, n, q), M.Both(Spot(mm, n, r), T.Below(r, top()))))

def After(+mm: Nat, +n: Nat, +most: Nat, r: B.Moved) -> Data:
  match r:
    case B.Moved{B.Belt{+load, low, nap}, w}:
      M.Both(Spread(mm, Nat.add(n, 32n), load), T.Le(items(load), most))
    case o:
      Empty

def spot_on(+mm: Nat, +n: Nat, +q: U32, +x: U32, +tx: T.Below(x, M.one()), +k: Keeps(q, x), +h: Spot(mm, n, q)) -> Spot(mm, Nat.add(n, 32n), x):
  (tx, T.lin(T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.K{32n}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{3n}}}, T.Claim{T.V{1n}, T.Plus{T.V{2n}, T.K{32n}}}], [mm, T.val(q), T.val(x), n], (spot_low(mm, n, q, h), (k, Unit{})), {==}))

def lead_spot(+mm: Nat, +n: Nat, +q: U32, +h: Spot(mm, n, q)) -> Spot(mm, Nat.add(n, 32n), M.lead(q, speed(), M.one())):
  spot_on(mm, n, q, M.lead(q, speed(), M.one()), D.cut_in(M.lower(M.rounded((q + speed() : U32)), M.one())), lead_keeps(q, spot_top(mm, n, q, h)), h)

def follow_spot(+mm: Nat, +n: Nat, +q: U32, +ahead: U32, +h: Spot(mm, n, q)) -> Spot(mm, Nat.add(n, 32n), M.follow(q, ahead, speed(), M.one())):
  spot_on(mm, n, q, M.follow(q, ahead, speed(), M.one()), D.cut_in(M.lower(M.rounded((q + M.lower(M.above(M.above(ahead, M.gap()), q), speed()) : U32)), M.one())), follow_keeps(q, ahead, spot_top(mm, n, q, h)), h)

def one_after(gone: Maybe<&2, B.Work>, +mm: Nat, +n: Nat, +most: Nat, +a: M.Item, +p: U32, +w: B.Work, +h: Spot(mm, Nat.add(n, 32n), p), +m: T.Le(1n, most)) -> After(mm, n, most, B.one.go(gone, a, p, w)):
  match gone:
    case Some{v}:
      (Unit{}, A.zero_le(most))
    case None{}:
      (h, m)

def two_after(gone: Maybe<&2, B.Work>, +mm: Nat, +n: Nat, +most: Nat, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work,
  +hp: Spot(mm, Nat.add(n, 32n), p), +hq: Spot(mm, n, q), +tq: T.Below(q, top()), +m: T.Le(2n, most)) -> After(mm, n, most, B.two.go(gone, a, p, b, q, speed(), M.one(), parts, t, ln, w)):
  match gone:
    case Some{+v}:
      one_after(B.leave(M.lead(q, speed(), M.one()), parts, t, ln, b, v), mm, n, most, b, M.lead(q, speed(), M.one()), v, lead_spot(mm, n, q, hq), A.le_trans(1n, 2n, most, {==}, m))
    case None{}:
      ((hp, (follow_spot(mm, n, q, p, hq), follow_top(q, p, tq, spot_top(mm, Nat.add(n, 32n), p, hp)))), m)

def three_after(gone: Maybe<&2, B.Work>, +mm: Nat, +n: Nat, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +c: M.Item, +r: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work,
  +hp: Spot(mm, Nat.add(n, 32n), p), +hq: Spot(mm, n, q), +hr: Spot(mm, n, r), +tr: T.Below(r, top())) -> After(mm, n, 3n, B.three.go(gone, a, p, b, q, c, r, speed(), M.one(), parts, t, ln, w)):
  match gone:
    case Some{+v}:
      two_after(B.leave(M.lead(q, speed(), M.one()), parts, t, ln, b, v), mm, n, 3n, b, M.lead(q, speed(), M.one()), c, r, parts, t, ln, v, lead_spot(mm, n, q, hq), hr, tr, {==})
    case None{}:
      +hq1 = {follow_spot(mm, n, q, p, hq) : Spot(mm, Nat.add(n, 32n), M.follow(q, p, speed(), M.one()))}
      ((hp, (hq1, (follow_spot(mm, n, r, M.follow(q, p, speed(), M.one()), hr), follow_top(r, M.follow(q, p, speed(), M.one()), tr, spot_top(mm, Nat.add(n, 32n), M.follow(q, p, speed(), M.one()), hq1))))), {==})

def spread_two(+mm: Nat, +n: Nat, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work, h: Spread(mm, n, M.Two{a, p, b, q})) ->
    After(mm, n, 2n, B.move2(a, M.lead(p, speed(), M.one()), b, q, speed(), M.one(), parts, t, ln, w)):
  (hp, y) = h
  (hq, tq) = y
  two_after(B.leave(M.lead(p, speed(), M.one()), parts, t, ln, a, w), mm, n, 2n, a, M.lead(p, speed(), M.one()), b, q, parts, t, ln, w, lead_spot(mm, n, p, hp), hq, tq, {==})

def spread_three(+mm: Nat, +n: Nat, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +c: M.Item, +r: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work, h: Spread(mm, n, M.Three{a, p, b, q, c, r})) ->
    After(mm, n, 3n, B.move3(a, M.lead(p, speed(), M.one()), b, q, c, r, speed(), M.one(), parts, t, ln, w)):
  (hp, y) = h
  (hq, z) = y
  (hr, tr) = z
  three_after(B.leave(M.lead(p, speed(), M.one()), parts, t, ln, a, w), mm, n, a, M.lead(p, speed(), M.one()), b, q, c, r, parts, t, ln, w, lead_spot(mm, n, p, hp), hq, hr, tr)

# A visit of the belt.
law spread_is:
  for load: M.Load
  for +mm: Nat
  for +n: Nat
  for +nap: Nat
  for +parts: +List<B.Part>
  for +t: B.Tick
  for +ln: B.Lane
  for +w: B.Work
  for +h: Spread(mm, n, load)
  After(mm, n, items(load), B.roll(load, nap, speed(), M.one(), parts, t, ln, w))

def spread_is(load, mm, n, nap, parts, t, ln, w, h):
  match load:
    case M.Empty{}:
      (Unit{}, {==})
    case M.One{+a, +p}:
      one_after(B.leave(M.lead(p, speed(), M.one()), parts, t, ln, a, w), mm, n, 1n, a, M.lead(p, speed(), M.one()), w, lead_spot(mm, n, p, h), {==})
    case M.Two{+a, +p, +b, +q}:
      spread_two(mm, n, a, p, b, q, parts, t, ln, w, h)
    case M.Three{+a, +p, +b, +q, +c, +r}:
      spread_three(mm, n, a, p, b, q, c, r, parts, t, ln, w, h)
