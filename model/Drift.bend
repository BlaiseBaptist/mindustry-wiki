import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Machine.bend as M
import ./Moves.bend as Mo
import ./Timing.bend as T

# How items move on a belt, for every speed and whoever takes them at its end
# (B.roll), and what a feed puts in (B.fill).
#
# An item with deadline e is at most e steps short of the end. The deadlines of
# the items behind keep the gap of the ones ahead. A visit takes one off every
# deadline, unless the lead item is refused.
#
# The rounding lemmas up to above_in are from session fable-whole
# (model/FourRuns.bend on claude/bend-fable-whole).

def k1() -> M.No(T.tall32(M.one())):
  {==}

def k2() -> M.No(T.tall32(536870912)):
  {==}

def k3() -> M.No(T.tall32(1073741824)):
  {==}

def k8() -> T.Under(M.one(), 1073741824):
  {==}

def k9() -> M.Yes(T.capped(M.one(), M.one())):
  {==}

def k10() -> T.Below(0, M.one()):
  {==}

def below_refl(+x: U32) -> T.Below(x, x):
  T.val_le(x, x, A.le_refl(T.val(x)))

def nlt_below(+a: U32, +b: U32, e: M.No(U32.is_lt(a, b))) -> T.Below(b, a):
  T.val_le(b, a, T.nlt_val(a, b, e))

def add_le(+a: U32, +b: U32, +h: U32, +k: U32, +th: M.No(T.tall32(h)), +tk: M.No(T.tall32(k)), +x: T.Below(a, h), +y: T.Below(b, k)) ->
    T.Below((a + b : U32), (h + k : U32)):
  T.val_le((a + b : U32), (h + k : U32), T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.Plus{T.V{1n}, T.V{3n}}}, T.Claim{T.V{3n}, T.V{2n}}], [T.val((a + b : U32)), T.val((h + k : U32)), T.val(k), T.val(b)], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{4n}, T.V{3n}}}, T.Claim{T.Plus{T.V{5n}, T.V{1n}}, T.V{2n}}, T.Claim{T.V{4n}, T.V{5n}}], [T.val((a + b : U32)), T.val(k), T.val((h + k : U32)), T.val(b), T.val(a), T.val(h)], (T.add_most(a, b, T.small(a, h, x, th), T.small(b, k, y, tk)), (T.add_least(h, k, th, tk), (T.le_val(a, h, x), Unit{}))), {==}) : T.Le(Nat.add(T.val((a + b : U32)), T.val(k)), Nat.add(T.val((h + k : U32)), T.val(b)))}, (T.le_val(b, k, y), Unit{})), {==}))

def round_sum(+p: U32, +x: U32, +s: U32, +tp: T.Below(p, M.one()), +xs: T.Below(x, s), +ys: T.Under(s, 536870912),
  +cap: M.Yes(T.capped((M.one() + s : U32), 1073741824))) ->
    M.Both(T.Le(T.val((p + x : U32)), Nat.add(T.val(M.rounded((p + x : U32))), 32n)), M.No(T.tall32(M.rounded((p + x : U32))))):
  +ts = {T.small(s, 536870912, T.lt_le(s, 536870912, ys), k2()) : M.No(T.tall32(s))}
  +top = {T.push_top(p, x, tp, T.lt_of(x, s, 536870912, xs, ys)) : T.Under((p + x : U32), 1073741824)}
  +le = {add_le(p, x, M.one(), s, k1(), ts, tp, xs) : T.Below((p + x : U32), (M.one() + s : U32))}
  (T.round_loses((p + x : U32), top),
    T.small(M.rounded((p + x : U32)), 1073741824, T.rounded_under((p + x : U32), (M.one() + s : U32), 1073741824, le, top, cap), k3()))

def round_lo(+p: U32, +x: U32, +s: U32, +tp: T.Below(p, M.one()), +xs: T.Below(x, s), +ys: T.Under(s, 536870912),
  +cap: M.Yes(T.capped((M.one() + s : U32), 1073741824))) -> T.Le(T.val((p + x : U32)), Nat.add(T.val(M.rounded((p + x : U32))), 32n)):
  T.first(T.Le(T.val((p + x : U32)), Nat.add(T.val(M.rounded((p + x : U32))), 32n)), M.No(T.tall32(M.rounded((p + x : U32)))), round_sum(p, x, s, tp, xs, ys, cap))

def round_nt(+p: U32, +x: U32, +s: U32, +tp: T.Below(p, M.one()), +xs: T.Below(x, s), +ys: T.Under(s, 536870912),
  +cap: M.Yes(T.capped((M.one() + s : U32), 1073741824))) -> M.No(T.tall32(M.rounded((p + x : U32)))):
  T.second(T.Le(T.val((p + x : U32)), Nat.add(T.val(M.rounded((p + x : U32))), 32n)), M.No(T.tall32(M.rounded((p + x : U32)))), round_sum(p, x, s, tp, xs, ys, cap))

def above_if(c: Bool, +a: U32, +b: U32, +z: U32, +ta: T.Below(a, M.one()), +hz: T.Below(z, M.one()), +e: {U32.is_lt(b, a) == c : Bool}) ->
    M.Both(T.Le(T.val(a), Nat.add(Nat.add(T.val(M.pick(c, M.rounded((a - b : U32)), z)), T.val(b)), 32n)),
      T.Below(M.pick(c, M.rounded((a - b : U32)), z), M.one())):
  match c:
    case True{}:
      +hb = {T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}], [T.val(b), T.val(a)], (T.lt_val(b, a, e), Unit{}), {==}) : T.Le(T.val(b), T.val(a))}
      +in = {T.below_trans((a - b : U32), a, M.one(), T.val_le((a - b : U32), a,
          T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.V{1n}}], [T.val((a - b : U32)), T.val(a), T.val(b)], (T.sub_val(a, b, hb), Unit{}), {==})), ta) : T.Below((a - b : U32), M.one())}
      +top = {T.lt_of((a - b : U32), M.one(), 1073741824, in, k8()) : T.Under((a - b : U32), 1073741824)}
      (T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.K{32n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{3n}, T.V{2n}}}, T.Claim{T.V{3n}, T.Plus{T.V{1n}, T.K{32n}}}], [T.val(a), T.val(M.rounded((a - b : U32))), T.val(b), T.val((a - b : U32))], (T.sub_keeps(a, b), (T.round_loses((a - b : U32), top), Unit{})), {==}),
        T.rounded_under((a - b : U32), M.one(), M.one(), in, top, k9()))
    case False{}:
      (T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.K{32n}}}, [T.Claim{T.V{0n}, T.V{2n}}], [T.val(a), T.val(z), T.val(b)], (T.nlt_val(b, a, e), Unit{}), {==}), hz)

def above_val(+a: U32, +b: U32, +ta: T.Below(a, M.one())) ->
    M.Both(T.Le(T.val(a), Nat.add(Nat.add(T.val(M.above(a, b)), T.val(b)), 32n)), T.Below(M.above(a, b), M.one())):
  above_if(U32.is_lt(b, a), a, b, 0, ta, k10(), {==})

def above_lo(+a: U32, +b: U32, +ta: T.Below(a, M.one())) -> T.Le(T.val(a), Nat.add(Nat.add(T.val(M.above(a, b)), T.val(b)), 32n)):
  T.first(T.Le(T.val(a), Nat.add(Nat.add(T.val(M.above(a, b)), T.val(b)), 32n)), T.Below(M.above(a, b), M.one()), above_val(a, b, ta))

def above_in(+a: U32, +b: U32, +ta: T.Below(a, M.one())) -> T.Below(M.above(a, b), M.one()):
  T.second(T.Le(T.val(a), Nat.add(Nat.add(T.val(M.above(a, b)), T.val(b)), 32n)), T.Below(M.above(a, b), M.one()), above_val(a, b, ta))


# ---- Positions ----

# An item at p is at most far short of the end, o. The end and the gap g between
# two items are variables: the checker would unfold a literal's value bit by bit.
def Near(+o: U32, +p: U32, +far: Nat) -> Data:
  T.Le(T.val(o), Nat.add(T.val(p), far))

# What a belt speed s has to satisfy: a step is v or more after rounding, c
# steps cover the gap between two items, and s is short.
def Speed(+o: U32, +g: U32, +s: U32, +v: Nat, +c: Nat) -> Data:
  M.Both(M.Both({M.one() == o : U32}, {M.gap() == g : U32}), M.Both(M.Both(T.Under(s, 536870912), M.Yes(T.capped((M.one() + s : U32), 1073741824))),
    M.Both(T.Le(Nat.add(v, 32n), T.val(s)), T.Le(Nat.add(T.val(g), 96n), Nat.mul(c, v)))))

def fst(-A: Data, -B: Data, p: M.Both(A, B)) -> A:
  (a, b) = p
  a

def snd(-A: Data, -B: Data, p: M.Both(A, B)) -> B:
  (a, b) = p
  b

def speed_short(+o: U32, +g: U32, +s: U32, +v: Nat, +c: Nat, ok: Speed(o, g, s, v, c)) -> T.Under(s, 536870912):
  ((i, j), ((a, b), (d, e))) = ok
  a

def speed_one(+o: U32, +g: U32, +s: U32, +v: Nat, +c: Nat, ok: Speed(o, g, s, v, c)) -> {M.one() == o : U32}:
  ((i, j), ((a, b), (d, e))) = ok
  i

def speed_apart(+o: U32, +g: U32, +s: U32, +v: Nat, +c: Nat, ok: Speed(o, g, s, v, c)) -> {M.gap() == g : U32}:
  ((i, j), ((a, b), (d, e))) = ok
  j

def speed_cap(+o: U32, +g: U32, +s: U32, +v: Nat, +c: Nat, ok: Speed(o, g, s, v, c)) -> M.Yes(T.capped((M.one() + s : U32), 1073741824)):
  ((i, j), ((a, b), (d, e))) = ok
  b

def speed_step(+o: U32, +g: U32, +s: U32, +v: Nat, +c: Nat, ok: Speed(o, g, s, v, c)) -> T.Le(Nat.add(v, 32n), T.val(s)):
  ((i, j), ((a, b), (d, e))) = ok
  d

def speed_gap(+o: U32, +g: U32, +s: U32, +v: Nat, +c: Nat, ok: Speed(o, g, s, v, c)) -> T.Le(Nat.add(T.val(g), 96n), Nat.mul(c, v)):
  ((i, j), ((a, b), (d, e))) = ok
  e

def pick_near(b: Bool, +o: U32, +x: U32, +y: U32, +far: Nat, hx: Near(o, x, far), hy: Near(o, y, far)) -> Near(o, M.pick(b, x, y), far):
  match b:
    case True{}:
      hx
    case False{}:
      hy

def end_near(+o: U32, +far: Nat, +i: {M.one() == o : U32}) -> Near(o, M.one(), far):
  %Equal.sym(U32, M.one(), o, i) : Near(o, _, far)
  A.le_add_r(T.val(o), far)

# within(lower(r, one)) is near if r is.
def cut_near(+o: U32, +i: {M.one() == o : U32}, +r: U32, +far: Nat, +h: Near(o, r, far)) -> Near(o, M.within(M.lower(r, M.one())), far):
  +l = {pick_near(U32.is_lt(M.one(), r), o, M.one(), r, far, end_near(o, far, i), h) : Near(o, M.lower(r, M.one()), far)}
  pick_near(U32.is_lt(M.one(), M.lower(r, M.one())), o, M.one(), M.lower(r, M.one()), far, end_near(o, far, i), l)

def lower_right(+x: U32, +y: U32, b: Bool, e: {U32.is_lt(y, x) == b : Bool}) -> T.Below(M.pick(b, y, x), y):
  match b:
    case True{}:
      below_refl(y)
    case False{}:
      T.val_le(x, y, T.nlt_val(y, x, e))

# Nothing on a belt is past its end.
def cut_in(+x: U32) -> T.Below(M.within(x), M.one()):
  lower_right(x, M.one(), U32.is_lt(M.one(), x), {==})

# Sums as the lemmas below need them. o: the end.
def lead_sum(+o: Nat, +p: Nat, +s: Nat, +ps: Nat, +r: Nat, +v: Nat, +far: Nat,
  +h: T.Le(o, Nat.add(p, Nat.add(v, far))), +a: T.Le(Nat.add(p, s), ps), +b: T.Le(ps, Nat.add(r, 32n)), +c: T.Le(Nat.add(v, 32n), s)) ->
    T.Le(o, Nat.add(r, far)):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{4n}, T.V{6n}}},
    [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{5n}, T.V{6n}}}}, T.Claim{T.Plus{T.V{1n}, T.V{2n}}, T.V{3n}},
      T.Claim{T.V{3n}, T.Plus{T.V{4n}, T.K{32n}}}, T.Claim{T.Plus{T.V{5n}, T.K{32n}}, T.V{2n}}],
    [o, p, s, ps, r, v, far], (h, (a, (b, (c, Unit{})))), {==})

# A free step, before the cut at the end.
def step_near(+o: U32, +g: U32, +q: U32, +s: U32, +v: Nat, +c: Nat, +far: Nat, +ok: Speed(o, g, s, v, c), +tq: T.Below(q, M.one()), +h: Near(o, q, Nat.add(v, far))) ->
    Near(o, M.rounded((q + s : U32)), far):
  +ys = {speed_short(o, g, s, v, c, ok) : T.Under(s, 536870912)}
  lead_sum(T.val(o), T.val(q), T.val(s), T.val((q + s : U32)), T.val(M.rounded((q + s : U32))), v, far, h,
    T.add_least(q, s, T.small(q, M.one(), tq, k1()), T.small(s, 536870912, T.lt_le(s, 536870912, ys), k2())),
    round_lo(q, s, s, tq, below_refl(s), ys, speed_cap(o, g, s, v, c, ok)), speed_step(o, g, s, v, c, ok))

law lead_near:
  for +o: U32
  for +g: U32
  for +p: U32
  for +s: U32
  for +v: Nat
  for +c: Nat
  for +far: Nat
  for +ok: Speed(o, g, s, v, c)
  for +tp: T.Below(p, M.one())
  for +h: Near(o, p, Nat.add(v, far))
  Near(o, M.lead(p, s, M.one()), far)

def lead_near(o, g, p, s, v, c, far, ok, tp, h):
  cut_near(o, speed_one(o, g, s, v, c, ok), M.rounded((p + s : U32)), far, step_near(o, g, p, s, v, c, far, ok, tp, h))

# An item held up by the one ahead.
def jam_sum(+o: Nat, +q: Nat, +ahead: Nat, +g: Nat, +a1: Nat, +a2: Nat, +qa: Nat, +r: Nat, +fa: Nat, +cv: Nat, +far: Nat,
  +h: T.Le(o, Nat.add(ahead, fa)), +x: T.Le(ahead, Nat.add(Nat.add(a1, g), 32n)), +y: T.Le(a1, Nat.add(Nat.add(a2, q), 32n)),
  +z: T.Le(Nat.add(q, a2), qa), +w: T.Le(qa, Nat.add(r, 32n)), +gc: T.Le(Nat.add(g, 96n), cv), +d: T.Le(Nat.add(fa, cv), far)) ->
    T.Le(o, Nat.add(r, far)):
  +one = {T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.Plus{T.V{3n}, T.K{64n}}}},
      [T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{4n}, T.V{2n}}, T.K{32n}}}, T.Claim{T.V{4n}, T.Plus{T.Plus{T.V{1n}, T.V{3n}}, T.K{32n}}}],
      [ahead, a2, g, q, a1], (x, (y, Unit{})), {==}) : T.Le(ahead, Nat.add(Nat.add(a2, g), Nat.add(q, 64n)))}
  +two = {T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.K{32n}}},
      [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{3n}}, T.Claim{T.V{3n}, T.Plus{T.V{2n}, T.K{32n}}}],
      [q, a2, r, qa], (z, (w, Unit{})), {==}) : T.Le(Nat.add(q, a2), Nat.add(r, 32n))}
  +three = {T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.K{96n}}, T.Plus{T.V{2n}, T.V{3n}}}},
      [T.Claim{T.V{0n}, T.Plus{T.V{4n}, T.V{3n}}}, T.Claim{T.V{4n}, T.Plus{T.Plus{T.V{5n}, T.V{2n}}, T.Plus{T.V{6n}, T.K{64n}}}},
        T.Claim{T.Plus{T.V{6n}, T.V{5n}}, T.Plus{T.V{1n}, T.K{32n}}}],
      [o, r, g, fa, ahead, a2, q], (h, (one, (two, Unit{}))), {==}) : T.Le(o, Nat.add(Nat.add(r, 96n), Nat.add(g, fa)))}
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}},
    [T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.K{96n}}, T.Plus{T.V{3n}, T.V{4n}}}}, T.Claim{T.Plus{T.V{3n}, T.K{96n}}, T.V{5n}},
      T.Claim{T.Plus{T.V{4n}, T.V{5n}}, T.V{2n}}],
    [o, r, far, g, fa, cv], (three, (gc, (d, Unit{}))), {==})

def gap_as(+ahead: U32, +a1: U32, +g: U32, i: {M.gap() == g : U32}, h: T.Le(T.val(ahead), Nat.add(Nat.add(T.val(a1), T.val(M.gap())), 32n))) ->
    T.Le(T.val(ahead), Nat.add(Nat.add(T.val(a1), T.val(g)), 32n)):
  %i : T.Le(T.val(ahead), Nat.add(Nat.add(T.val(a1), T.val(_)), 32n))
  h

# x is the step of a follower, a2 what is left behind the item ahead.
def follow_step(b: Bool, +o: U32, +g: U32, +q: U32, +ahead: U32, +s: U32, +v: Nat, +c: Nat, +fa: Nat, +far: Nat, +ok: Speed(o, g, s, v, c),
  +tq: T.Below(q, M.one()), +ta: T.Below(ahead, M.one()), +hq: Near(o, q, Nat.add(v, far)), +ha: Near(o, ahead, fa),
  +d: T.Le(Nat.add(fa, Nat.mul(c, v)), far), +e: {U32.is_lt(s, M.above(M.above(ahead, M.gap()), q)) == b : Bool}) ->
    Near(o, M.rounded((q + M.pick(b, s, M.above(M.above(ahead, M.gap()), q)) : U32)), far):
  match b:
    case True{}:
      step_near(o, g, q, s, v, c, far, ok, tq, hq)
    case False{}:
      +a1 = {M.above(ahead, M.gap()) : U32}
      +a2 = {M.above(a1, q) : U32}
      +ys = {speed_short(o, g, s, v, c, ok) : T.Under(s, 536870912)}
      +xs = {nlt_below(s, a2, e) : T.Below(a2, s)}
      +i1 = {above_in(ahead, M.gap(), ta) : T.Below(a1, M.one())}
      jam_sum(T.val(o), T.val(q), T.val(ahead), T.val(g), T.val(a1), T.val(a2), T.val((q + a2 : U32)),
        T.val(M.rounded((q + a2 : U32))), fa, Nat.mul(c, v), far, ha, gap_as(ahead, a1, g, speed_apart(o, g, s, v, c, ok), above_lo(ahead, M.gap(), ta)), above_lo(a1, q, i1),
        T.add_least(q, a2, T.small(q, M.one(), tq, k1()), T.small(a2, M.one(), above_in(a1, q, i1), k1())),
        round_lo(q, a2, s, tq, xs, ys, speed_cap(o, g, s, v, c, ok)), speed_gap(o, g, s, v, c, ok), d)

law follow_near:
  for +o: U32
  for +g: U32
  for +q: U32
  for +ahead: U32
  for +s: U32
  for +v: Nat
  for +c: Nat
  for +fa: Nat
  for +far: Nat
  for +ok: Speed(o, g, s, v, c)
  for +tq: T.Below(q, M.one())
  for +ta: T.Below(ahead, M.one())
  for +hq: Near(o, q, Nat.add(v, far))
  for +ha: Near(o, ahead, fa)
  for +d: T.Le(Nat.add(fa, Nat.mul(c, v)), far)
  Near(o, M.follow(q, ahead, s, M.one()), far)

def follow_near(o, g, q, ahead, s, v, c, fa, far, ok, tq, ta, hq, ha, d):
  +a2 = {M.above(M.above(ahead, M.gap()), q) : U32}
  cut_near(o, speed_one(o, g, s, v, c, ok), M.rounded((q + M.lower(a2, s) : U32)), far,
    follow_step(U32.is_lt(s, a2), o, g, q, ahead, s, v, c, fa, far, ok, tq, ta, hq, ha, d, {==}))

# ---- A visit ----

# The deadlines of the items on a belt, in steps, the lead's first.
type Due is Data:
  D0{}
  D1{e: Nat}
  D2{e: Nat, f: Nat}
  D3{e: Nat, f: Nat, h: Nat}

def rear(d: Due) -> Nat:
  match d:
    case D0{}:
      0n
    case D1{e}:
      e
    case D2{e, f}:
      f
    case D3{e, f, h}:
      h

def many(d: Due) -> Nat:
  match d:
    case D0{}:
      0n
    case D1{e}:
      1n
    case D2{e, f}:
      2n
    case D3{e, f, h}:
      3n

# An item of kind it at p, at most e steps short of the end.
def Item(+o: U32, +v: Nat, +it: M.Item, +a: M.Item, +p: U32, +e: Nat) -> Data:
  M.Both({a == it : M.Item}, M.Both(T.Below(p, M.one()), Near(o, p, Nat.mul(e, v))))

# The items on a belt have these deadlines, c apart.
def Row(+o: U32, +v: Nat, +c: Nat, +it: M.Item, d: Due, load: M.Load) -> Data:
  match d load:
    case D0{} M.Empty{}:
      Unit
    case D1{+e} M.One{+a, +p}:
      Item(o, v, it, a, p, e)
    case D2{+e, +f} M.Two{+a, +p, +b, +q}:
      M.Both(Item(o, v, it, a, p, e), M.Both(Item(o, v, it, b, q, f), T.Le(Nat.add(e, c), f)))
    case D3{+e, +f, +h} M.Three{+a, +p, +b, +q, +k, +r}:
      M.Both(Item(o, v, it, a, p, e), M.Both(Item(o, v, it, b, q, f), M.Both(Item(o, v, it, k, r, h),
        M.Both(T.Le(Nat.add(e, c), f), T.Le(Nat.add(f, c), h)))))
    case _ _:
      Empty

# What B.roll stores as the rearmost position.
def lowest(load: M.Load) -> U32:
  match load:
    case M.Empty{}:
      M.one()
    case M.One{a, p}:
      p
    case M.Two{a, p, b, q}:
      M.lower(p, q)
    case M.Three{a, p, b, q, k, r}:
      M.lower(M.lower(p, q), r)

# The belt: its plant, the tick, its index, the block it faces and its item.
type Site is Data:
  Site{parts: +List<B.Part>, t: B.Tick, me: Nat, front: Maybe<&2, Nat>, rot: Game.Rot, item: M.Item}

def parts_of(x: Site) -> +List<B.Part>:
  match x:
    case Site{parts, t, me, front, rot, item}:
      parts

def tick_of(x: Site) -> B.Tick:
  match x:
    case Site{parts, t, me, front, rot, item}:
      t

def item_of(x: Site) -> M.Item:
  match x:
    case Site{parts, t, me, front, rot, item}:
      item

def front_of(x: Site) -> Maybe<&2, Nat>:
  match x:
    case Site{parts, t, me, front, rot, item}:
      front

def rot_of(x: Site) -> Game.Rot:
  match x:
    case Site{parts, t, me, front, rot, item}:
      rot

def me_of(x: Site) -> Nat:
  match x:
    case Site{parts, t, me, front, rot, item}:
      me

def lane_of(+x: Site) -> B.Lane:
  B.Lane{me_of(x), front_of(x), rot_of(x)}

def giver(+x: Site) -> B.From:
  B.From{me_of(x), True{}, False{}, False{}, False{}, False{}}

# Where an item can end that leaves the belt.
def doors(+x: Site) -> +List<Mo.Door>:
  Mo.outs(3n, parts_of(x), front_of(x), B.part_at(parts_of(x), front_of(x)), rot_of(x), giver(x), item_of(x))

# v is w with one item of the belt handed on.
def Passes(+x: Site, +w: B.Work, +v: B.Work) -> Type:
  Mo.Landing(parts_of(x), tick_of(x), item_of(x), doors(x), w, v)

# Nobody takes the lead item. The deadlines start again: j for the second.
def jam(d: Due, +c: Nat, +j: Nat) -> Due:
  match d:
    case D0{}:
      D0{}
    case D1{e}:
      D1{0n}
    case D2{e, f}:
      D2{0n, j}
    case D3{e, f, h}:
      D3{0n, j, Nat.add(j, c)}

def Held(+x: Site, +c: Nat, +j: Nat, +d: Due, +w: B.Work) -> Data:
  M.Both({d == jam(d, c, j) : Due}, M.Both(T.Le(1n, many(d)), {Mo.any(doors(x), B.cells_of(w), item_of(x)) == False{} : Bool}))

# The most a last deadline can be after a visit, by the number of items.
def roof(n: Nat, +j: Nat, +c: Nat) -> Nat:
  match n:
    case 0n:
      0n
    case 1n:
      j
    case 2n+m:
      Nat.add(roof(1n+m, j, c), c)

# A lone item that stays on a belt that isn't stuck has a step to go. (With more
# items the row says so for the last.)
def Alive(d: Due) -> Data:
  match d:
    case D1{e}:
      T.Le(1n, e)
    case o:
      Unit

# What a visit leaves: a row whose last deadline is at most last, or a jam.
# P(e, n, w): what the print keeps while n items are on the belt.
def Left(~E: Data, ~P: E -> Nat -> B.Work -> Data, ~at: E -> Site, +e: E, +o: U32, +v: Nat, +c: Nat, +j: Nat, +last: Nat, r: B.Moved) -> Type:
  match r:
    case B.Moved{B.Belt{+load, +low, +nap}, +w}:
      &d:Due -> (Row(o, v, c, item_of(at(e)), d, load) & ({low == lowest(load) : U32} & ({nap == 0n : Nat} &
        (P(e, many(d), w) & (T.Le(rear(d), roof(many(d), j, c)) & (M.Both(T.Le(rear(d), last), Alive(d)) | Held(at(e), c, j, d, w)))))))
    case o2:
      Empty

def fall_near(+o: U32, +g: U32, +p: U32, +s: U32, +v: Nat, +c: Nat, e: Nat, +ok: Speed(o, g, s, v, c), +tp: T.Below(p, M.one()),
  h: Near(o, p, Nat.mul(e, v))) -> Near(o, M.lead(p, s, M.one()), Nat.mul(A.pred(e), v)):
  match e:
    case 0n:
      +k = h
      lead_near(o, g, p, s, v, c, 0n, ok, tp, T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.K{0n}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.K{0n}}}],
        [T.val(o), T.val(p), v], (k, Unit{}), {==}))
    case 1n++k:
      +i = h
      lead_near(o, g, p, s, v, c, Nat.mul(k, v), ok, tp, i)

def times_add(+a: Nat, +b: Nat, +v: Nat) -> {Nat.mul(Nat.add(a, b), v) == Nat.add(Nat.mul(a, v), Nat.mul(b, v)) : Nat}:
  Equal.trans(Nat, Nat.mul(Nat.add(a, b), v), Nat.mul(v, Nat.add(a, b)), Nat.add(Nat.mul(a, v), Nat.mul(b, v)), A.mul_comm(Nat.add(a, b), v),
    Equal.trans(Nat, Nat.mul(v, Nat.add(a, b)), Nat.add(Nat.mul(v, a), Nat.mul(v, b)), Nat.add(Nat.mul(a, v), Nat.mul(b, v)), A.mul_add(v, a, b),
      (%A.mul_comm(v, a) : {Nat.add(Nat.mul(v, a), Nat.mul(v, b)) == Nat.add(_, Nat.mul(b, v)) : Nat}
       %A.mul_comm(v, b) : {Nat.add(Nat.mul(v, a), Nat.mul(v, b)) == Nat.add(Nat.mul(v, a), _) : Nat}
       {==})))

# A follower may take any deadline that is no more than one step better and
# keeps the gap.
def follow_due(+o: U32, +g: U32, +q: U32, +ahead: U32, +s: U32, +v: Nat, +c: Nat, +f: Nat, +ea: Nat, +n: Nat, +ok: Speed(o, g, s, v, c),
  +tq: T.Below(q, M.one()), +ta: T.Below(ahead, M.one()), +hq: Near(o, q, Nat.mul(f, v)), +ha: Near(o, ahead, Nat.mul(ea, v)),
  +fit: T.Le(f, 1n+n), +apart: T.Le(Nat.add(ea, c), n)) -> Near(o, M.follow(q, ahead, s, M.one()), Nat.mul(n, v)):
  follow_near(o, g, q, ahead, s, v, c, Nat.mul(ea, v), Nat.mul(n, v), ok, tq, ta,
    A.le_trans(T.val(o), Nat.add(T.val(q), Nat.mul(f, v)), Nat.add(T.val(q), Nat.mul(1n+n, v)), hq,
      A.add_le_add_l(T.val(q), Nat.mul(f, v), Nat.mul(1n+n, v), A.mul_le_mul_r(f, 1n+n, v, fit))),
    ha,
    (%times_add(ea, c, v) : T.Le(_, Nat.mul(n, v))
      A.mul_le_mul_r(Nat.add(ea, c), n, v, apart)))

# j steps cover the belt but for the last step, and the gap.
def Wide(+o: U32, +v: Nat, +c: Nat, +j: Nat) -> Data:
  M.Both(T.Le(T.val(o), Nat.mul(1n+j, v)), T.Le(c, j))

def at_end(+o: U32, +p: U32, +i: {M.one() == o : U32}, +h: Near(o, p, 0n), +e: {U32.is_le(M.one(), p) == False{} : Bool}) -> Empty:
  A.false_true(Equal.trans(Bool, False{}, U32.is_le(M.one(), p), True{}, Equal.sym(Bool, U32.is_le(M.one(), p), False{}, e),
    (%Equal.sym(U32, M.one(), o, i) : T.Below(_, p)
      T.val_le(o, p, T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.K{0n}}}], [T.val(o), T.val(p)], (h, Unit{}), {==})))))

def still_to_go(f: Nat, +o: U32, +p: U32, +v: Nat, +i: {M.one() == o : U32}, +h: Near(o, p, Nat.mul(f, v)), +e: {U32.is_le(M.one(), p) == False{} : Bool}) -> T.Le(1n, f):
  match f:
    case 0n:
      Empty.absurd(T.Le(1n, 0n), at_end(o, p, i, h, e))
    case 1n+x:
      A.zero_le(x)

# An item at its end has deadline 0.
def ended(+o: U32, +p: U32, +v: Nat, +i: {M.one() == o : U32}, +e: {U32.is_le(M.one(), p) == True{} : Bool}) -> Near(o, p, Nat.mul(0n, v)):
  A.le_trans(T.val(o), T.val(p), Nat.add(T.val(p), 0n),
    (%i : T.Le(T.val(_), T.val(p))
      T.le_val(M.one(), p, e)), A.le_add_r(T.val(p), 0n))

def afar(+o: U32, +p: U32, +v: Nat, +c: Nat, +j: Nat, +w: Wide(o, v, c, j)) -> Near(o, p, Nat.mul(1n+j, v)):
  A.le_trans(T.val(o), Nat.mul(1n+j, v), Nat.add(T.val(p), Nat.mul(1n+j, v)), fst(T.Le(T.val(o), Nat.mul(1n+j, v)), T.Le(c, j), w),
    A.le_add_l(T.val(p), Nat.mul(1n+j, v)))

def least(b: Bool, x: Nat, y: Nat) -> Nat:
  match b:
    case True{}:
      x
    case False{}:
      y

def lesser(+x: Nat, +y: Nat) -> Nat:
  least(Nat.is_le(x, y), x, y)

def item_kind(+o: U32, +v: Nat, +it: M.Item, +a: M.Item, +p: U32, +e: Nat, x: Item(o, v, it, a, p, e)) -> {a == it : M.Item}:
  (i, (t, n)) = x
  i

def item_in(+o: U32, +v: Nat, +it: M.Item, +a: M.Item, +p: U32, +e: Nat, x: Item(o, v, it, a, p, e)) -> T.Below(p, M.one()):
  (i, (t, n)) = x
  t

def item_near(+o: U32, +v: Nat, +it: M.Item, +a: M.Item, +p: U32, +e: Nat, x: Item(o, v, it, a, p, e)) -> Near(o, p, Nat.mul(e, v)):
  (i, (t, n)) = x
  n

def min_le(b: Bool, +x: Nat, +y: Nat, +e: {Nat.is_le(x, y) == b : Bool}) -> M.Both(T.Le(least(b, x, y), x), T.Le(least(b, x, y), y)):
  match b:
    case True{}:
      (A.le_refl(x), e)
    case False{}:
      (A.lt_le(y, x, A.lt_of_le_false(x, y, e)), A.le_refl(y))

def low_x(+x: Nat, +y: Nat) -> T.Le(lesser(x, y), x):
  fst(T.Le(lesser(x, y), x), T.Le(lesser(x, y), y), min_le(Nat.is_le(x, y), x, y, {==}))

def low_y(+x: Nat, +y: Nat) -> T.Le(lesser(x, y), y):
  snd(T.Le(lesser(x, y), x), T.Le(lesser(x, y), y), min_le(Nat.is_le(x, y), x, y, {==}))

def least_near(b: Bool, +o: U32, +p: U32, +v: Nat, +x: Nat, +y: Nat, +h: Near(o, p, Nat.mul(x, v)), +k: Near(o, p, Nat.mul(y, v))) ->
    Near(o, p, Nat.mul(least(b, x, y), v)):
  match b:
    case True{}:
      h
    case False{}:
      k

def longer(+o: U32, +p: U32, +v: Nat, +x: Nat, +y: Nat, +h: Near(o, p, Nat.mul(x, v)), +le: T.Le(x, y)) -> Near(o, p, Nat.mul(y, v)):
  A.le_trans(T.val(o), Nat.add(T.val(p), Nat.mul(x, v)), Nat.add(T.val(p), Nat.mul(y, v)), h,
    A.add_le_add_l(T.val(p), Nat.mul(x, v), Nat.mul(y, v), A.mul_le_mul_r(x, y, v, le)))

# Any deadline of 1n+j or more is right for an item anywhere on the belt.
def tidy(+o: U32, +g: U32, +s: U32, +v: Nat, +c: Nat, +j: Nat, +ok: Speed(o, g, s, v, c), +wide: Wide(o, v, c, j), +it: M.Item, +b: M.Item, +q: U32, +f: Nat, +top: Nat, +ib: Item(o, v, it, b, q, f), +far: T.Le(1n+j, top)) ->
    Item(o, v, it, b, q, lesser(f, top)):
  (item_kind(o, v, it, b, q, f, ib), (item_in(o, v, it, b, q, f, ib),
    least_near(Nat.is_le(f, top), o, q, v, f, top, item_near(o, v, it, b, q, f, ib), longer(o, q, v, 1n+j, top, afar(o, q, v, c, j, wide), far))))

def lesser_apart(b: Bool, +f: Nat, +n: Nat, +x: Nat, +c: Nat, +h: T.Le(Nat.add(f, c), n)) -> T.Le(Nat.add(lesser(f, x), c), least(b, n, Nat.add(x, c))):
  match b:
    case True{}:
      A.le_trans(Nat.add(lesser(f, x), c), Nat.add(f, c), n, A.add_le_add_r(lesser(f, x), f, c, low_x(f, x)), h)
    case False{}:
      A.add_le_add_r(lesser(f, x), x, c, low_y(f, x))

def pred_le(+a: Nat, b: Nat, h: T.Le(a, 1n+b)) -> T.Le(A.pred(a), b):
  match a:
    case 0n:
      A.zero_le(b)
    case 1n+x:
      h

def pred_mono(a: Nat, b: Nat, h: T.Le(a, b)) -> T.Le(A.pred(a), A.pred(b)):
  match a b:
    case 0n +b:
      A.zero_le(A.pred(b))
    case 1n++x 0n:
      Empty.absurd(T.Le(x, 0n), A.false_true(h))
    case 1n+x 1n+y:
      h

# ---- One item left ----

def one_go(~E: Data, ~P: E -> Nat -> B.Work -> Data, ~at: E -> Site,
  ~valves: @+e:E -> @+n:Nat -> @+w:B.Work -> @+h:P(e, n, w) -> Mo.Valves(parts_of(at(e)), B.cells_of(w)),
  ~pass: @+e:E -> @+n:Nat -> @+w:B.Work -> @+v:B.Work -> @+h:P(e, 1n+n, w) -> @l:Passes(at(e), w, v) -> P(e, n, v),
  +o: U32, +g: U32, +s: U32, +v: Nat, +c: Nat, +j: Nat, +ok: Speed(o, g, s, v, c), +wide: Wide(o, v, c, j), +e: E, +a: M.Item, +p: U32, +f: Nat, +last: Nat, +w: B.Work,
  +it: {a == item_of(at(e)) : M.Item}, +tp: T.Below(p, M.one()), +h: Near(o, p, Nat.mul(f, v)), +fit: T.Le(f, last), +under: T.Le(f, j), +i: P(e, 1n, w),
  +en: {U32.is_le(M.one(), p) == True{} : Bool}, +got: Maybe<&2, B.Work>, gv: Mo.Given(parts_of(at(e)), tick_of(at(e)), item_of(at(e)), doors(at(e)), w, got)) -> Left(~E, ~P, ~at, e, o, v, c, j, last, B.one.go(got, a, p, w)):
  match gv:
    case Inl{x}:
      (none, dry) = x
      %Equal.sym(Maybe<&2, B.Work>, got, None{}, none) : Left(~E, ~P, ~at, e, o, v, c, j, last, B.one.go(_, a, p, w))
      (D1{0n}, ((it, (tp, ended(o, p, v, speed_one(o, g, s, v, c, ok), en))), ({==}, ({==}, (i, (A.zero_le(j), Inr{({==}, ({==}, dry))}))))))
    case Inr{x}:
      (+u, y) = x
      (some, l) = y
      %Equal.sym(Maybe<&2, B.Work>, got, Some{u}, some) : Left(~E, ~P, ~at, e, o, v, c, j, last, B.one.go(_, a, p, w))
      (D0{}, (Unit{}, ({==}, ({==}, (pass(e, 0n, w, u, i, l), ({==}, Inl{(A.zero_le(last), Unit{})}))))))

def one_end(~E: Data, ~P: E -> Nat -> B.Work -> Data, ~at: E -> Site,
  ~valves: @+e:E -> @+n:Nat -> @+w:B.Work -> @+h:P(e, n, w) -> Mo.Valves(parts_of(at(e)), B.cells_of(w)),
  ~pass: @+e:E -> @+n:Nat -> @+w:B.Work -> @+v:B.Work -> @+h:P(e, 1n+n, w) -> @l:Passes(at(e), w, v) -> P(e, n, v),
  +o: U32, +g: U32, +s: U32, +v: Nat, +c: Nat, +j: Nat, +ok: Speed(o, g, s, v, c), +wide: Wide(o, v, c, j), +e: E, +a: M.Item, +p: U32, +f: Nat, +last: Nat, +w: B.Work,
  +it: {a == item_of(at(e)) : M.Item}, +tp: T.Below(p, M.one()), +h: Near(o, p, Nat.mul(f, v)), +fit: T.Le(f, last), +under: T.Le(f, j), +i: P(e, 1n, w),
  b: Bool, +en: {U32.is_le(M.one(), p) == b : Bool}) -> Left(~E, ~P, ~at, e, o, v, c, j, last, B.one.go(B.exits(b, parts_of(at(e)), tick_of(at(e)), lane_of(at(e)), a, w), a, p, w)):
  match b:
    case False{}:
      (D1{f}, ((it, (tp, h)), ({==}, ({==}, (i, (under, Inl{(fit, still_to_go(f, o, p, v, speed_one(o, g, s, v, c, ok), h, en))}))))))
    case True{}:
      %Equal.sym(M.Item, a, item_of(at(e)), it) : Left(~E, ~P, ~at, e, o, v, c, j, last, B.one.go(B.exits(True{}, parts_of(at(e)), tick_of(at(e)), lane_of(at(e)), _, w), a, p, w))
      one_go(~E, ~P, ~at, ~valves, ~pass, o, g, s, v, c, j, ok, wide, e, a, p, f, last, w, it, tp, h, fit, under, i, en, B.give(parts_of(at(e)), tick_of(at(e)), front_of(at(e)), rot_of(at(e)), giver(at(e)), item_of(at(e)), w),
        Mo.give_is(parts_of(at(e)), tick_of(at(e)), front_of(at(e)), rot_of(at(e)), giver(at(e)), item_of(at(e)), w, valves(e, 1n, w, i)))

def one_is(~E: Data, ~P: E -> Nat -> B.Work -> Data, ~at: E -> Site,
  ~valves: @+e:E -> @+n:Nat -> @+w:B.Work -> @+h:P(e, n, w) -> Mo.Valves(parts_of(at(e)), B.cells_of(w)),
  ~pass: @+e:E -> @+n:Nat -> @+w:B.Work -> @+v:B.Work -> @+h:P(e, 1n+n, w) -> @l:Passes(at(e), w, v) -> P(e, n, v),
  +o: U32, +g: U32, +s: U32, +v: Nat, +c: Nat, +j: Nat, +ok: Speed(o, g, s, v, c), +wide: Wide(o, v, c, j), +e: E, +a: M.Item, +p: U32, +f: Nat, +last: Nat, +w: B.Work,
  +it: {a == item_of(at(e)) : M.Item}, +tp: T.Below(p, M.one()), +h: Near(o, p, Nat.mul(f, v)), +fit: T.Le(f, last), +under: T.Le(f, j), +i: P(e, 1n, w)) ->
    Left(~E, ~P, ~at, e, o, v, c, j, last, B.move1(a, p, parts_of(at(e)), tick_of(at(e)), lane_of(at(e)), w)):
  one_end(~E, ~P, ~at, ~valves, ~pass, o, g, s, v, c, j, ok, wide, e, a, p, f, last, w, it, tp, h, fit, under, i, U32.is_le(M.one(), p), {==})

# A follower behind a lead that is stuck at the end.
def behind_jam(+o: U32, +g: U32, +s: U32, +v: Nat, +c: Nat, +j: Nat, +ok: Speed(o, g, s, v, c), +wide: Wide(o, v, c, j), +it: M.Item, +b: M.Item, +q: U32, +p: U32, +f: Nat, +n: Nat, +ea: Nat, +ib: Item(o, v, it, b, q, f),
  +tp: T.Below(p, M.one()), +hp: Near(o, p, Nat.mul(ea, v)), +low: T.Le(j, n), +apart: T.Le(Nat.add(ea, c), n)) ->
    Item(o, v, it, b, M.follow(q, p, s, M.one()), n):
  +tq = {item_in(o, v, it, b, q, f, ib) : T.Below(q, M.one())}
  (item_kind(o, v, it, b, q, f, ib), (cut_in(M.lower(M.rounded((q + M.lower(M.above(M.above(p, M.gap()), q), s) : U32)), M.one())),
    follow_due(o, g, q, p, s, v, c, 1n+j, ea, n, ok, tq, tp, afar(o, q, v, c, j, wide), hp, low, apart)))

# The same behind one that moves on.
def behind_free(+o: U32, +g: U32, +s: U32, +v: Nat, +c: Nat, +j: Nat, +ok: Speed(o, g, s, v, c), +wide: Wide(o, v, c, j), +it: M.Item, +b: M.Item, +q: U32, +p: U32, +f: Nat, +ea: Nat, +ib: Item(o, v, it, b, q, 1n+f),
  +tp: T.Below(p, M.one()), +hp: Near(o, p, Nat.mul(ea, v)), +apart: T.Le(Nat.add(ea, c), f)) ->
    Item(o, v, it, b, M.follow(q, p, s, M.one()), f):
  +tq = {item_in(o, v, it, b, q, 1n+f, ib) : T.Below(q, M.one())}
  (item_kind(o, v, it, b, q, 1n+f, ib), (cut_in(M.lower(M.rounded((q + M.lower(M.above(M.above(p, M.gap()), q), s) : U32)), M.one())),
    follow_due(o, g, q, p, s, v, c, 1n+f, ea, f, ok, tq, tp, item_near(o, v, it, b, q, 1n+f, ib), hp, A.le_refl(1n+f), apart)))

# ---- Two items left ----

def two_go(~E: Data, ~P: E -> Nat -> B.Work -> Data, ~at: E -> Site,
  ~valves: @+e:E -> @+n:Nat -> @+w:B.Work -> @+h:P(e, n, w) -> Mo.Valves(parts_of(at(e)), B.cells_of(w)),
  ~pass: @+e:E -> @+n:Nat -> @+w:B.Work -> @+v:B.Work -> @+h:P(e, 1n+n, w) -> @l:Passes(at(e), w, v) -> P(e, n, v),
  +o: U32, +g: U32, +s: U32, +v: Nat, +c: Nat, +j: Nat, +ok: Speed(o, g, s, v, c), +wide: Wide(o, v, c, j), +e: E, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +ea: Nat, +f: Nat, +last: Nat, +w: B.Work,
  +it: {a == item_of(at(e)) : M.Item}, +tp: T.Below(p, M.one()), +h: Near(o, p, Nat.mul(A.pred(ea), v)),
  +ib: Item(o, v, item_of(at(e)), b, q, f), +apart: T.Le(Nat.add(ea, c), f), +fit: T.Le(A.pred(f), last), +under: T.Le(A.pred(f), Nat.add(j, c)), +i: P(e, 2n, w),
  +en: {U32.is_le(M.one(), p) == True{} : Bool}, +got: Maybe<&2, B.Work>, gv: Mo.Given(parts_of(at(e)), tick_of(at(e)), item_of(at(e)), doors(at(e)), w, got)) ->
    Left(~E, ~P, ~at, e, o, v, c, j, last, B.two.go(got, a, p, b, q, s, M.one(), parts_of(at(e)), tick_of(at(e)), lane_of(at(e)), w)):
  match gv:
    case Inl{x}:
      (none, dry) = x
      +hz = {ended(o, p, v, speed_one(o, g, s, v, c, ok), en) : Near(o, p, Nat.mul(0n, v))}
      %Equal.sym(Maybe<&2, B.Work>, got, None{}, none) : Left(~E, ~P, ~at, e, o, v, c, j, last, B.two.go(_, a, p, b, q, s, M.one(), parts_of(at(e)), tick_of(at(e)), lane_of(at(e)), w))
      (D2{0n, j}, (((it, (tp, hz)),
          (behind_jam(o, g, s, v, c, j, ok, wide, item_of(at(e)), b, q, p, f, j, 0n, ib, tp, hz, A.le_refl(j), snd(T.Le(T.val(o), Nat.mul(1n+j, v)), T.Le(c, j), wide)),
            snd(T.Le(T.val(o), Nat.mul(1n+j, v)), T.Le(c, j), wide))),
        ({==}, ({==}, (i, (A.le_add_r(j, c), Inr{({==}, ({==}, dry))}))))))
    case Inr{x}:
      (+u, y) = x
      (some, l) = y
      +tq = {item_in(o, v, item_of(at(e)), b, q, f, ib) : T.Below(q, M.one())}
      +f2 = {lesser(f, 1n+j) : Nat}
      +ib2 = {tidy(o, g, s, v, c, j, ok, wide, item_of(at(e)), b, q, f, 1n+j, ib, A.le_refl(1n+j)) : Item(o, v, item_of(at(e)), b, q, f2)}
      %Equal.sym(Maybe<&2, B.Work>, got, Some{u}, some) : Left(~E, ~P, ~at, e, o, v, c, j, last, B.two.go(_, a, p, b, q, s, M.one(), parts_of(at(e)), tick_of(at(e)), lane_of(at(e)), w))
      one_is(~E, ~P, ~at, ~valves, ~pass, o, g, s, v, c, j, ok, wide, e, b, M.lead(q, s, M.one()), A.pred(f2), last, u, item_kind(o, v, item_of(at(e)), b, q, f, ib),
        cut_in(M.lower(M.rounded((q + s : U32)), M.one())), fall_near(o, g, q, s, v, c, f2, ok, tq, item_near(o, v, item_of(at(e)), b, q, f2, ib2)),
        A.le_trans(A.pred(f2), A.pred(f), last, pred_mono(f2, f, low_x(f, 1n+j)), fit), pred_le(f2, j, low_y(f, 1n+j)),
        pass(e, 1n, w, u, i, l))

def two_free(~E: Data, ~P: E -> Nat -> B.Work -> Data, ~at: E -> Site,
  ~valves: @+e:E -> @+n:Nat -> @+w:B.Work -> @+h:P(e, n, w) -> Mo.Valves(parts_of(at(e)), B.cells_of(w)),
  ~pass: @+e:E -> @+n:Nat -> @+w:B.Work -> @+v:B.Work -> @+h:P(e, 1n+n, w) -> @l:Passes(at(e), w, v) -> P(e, n, v),
  +o: U32, +g: U32, +s: U32, +v: Nat, +c: Nat, +j: Nat, +ok: Speed(o, g, s, v, c), +wide: Wide(o, v, c, j), +e: E, +a: M.Item, +p: U32, +b: M.Item, +q: U32, ea: Nat, f: Nat, +last: Nat, +w: B.Work,
  +it: {a == item_of(at(e)) : M.Item}, +tp: T.Below(p, M.one()), +h: Near(o, p, Nat.mul(A.pred(ea), v)),
  +ib: Item(o, v, item_of(at(e)), b, q, f), +apart: T.Le(Nat.add(ea, c), f), +fit: T.Le(A.pred(f), last), +under: T.Le(A.pred(f), Nat.add(j, c)), +i: P(e, 2n, w),
  +en: {U32.is_le(M.one(), p) == False{} : Bool}) -> Left(~E, ~P, ~at, e, o, v, c, j, last, B.two.go(None{}, a, p, b, q, s, M.one(), parts_of(at(e)), tick_of(at(e)), lane_of(at(e)), w)):
  match ea f:
    case 0n +f:
      Empty.absurd(Left(~E, ~P, ~at, e, o, v, c, j, last, B.two.go(None{}, a, p, b, q, s, M.one(), parts_of(at(e)), tick_of(at(e)), lane_of(at(e)), w)), at_end(o, p, speed_one(o, g, s, v, c, ok), h, en))
    case 1n+k 0n:
      Empty.absurd(Left(~E, ~P, ~at, e, o, v, c, j, last, B.two.go(None{}, a, p, b, q, s, M.one(), parts_of(at(e)), tick_of(at(e)), lane_of(at(e)), w)), A.false_true(apart))
    case 1n++k 1n++m:
      (D2{k, m}, (((it, (tp, h)), (behind_free(o, g, s, v, c, j, ok, wide, item_of(at(e)), b, q, p, m, k, ib, tp, h, apart), apart)), ({==}, ({==}, (i, (under, Inl{(fit, Unit{})}))))))

def two_end(~E: Data, ~P: E -> Nat -> B.Work -> Data, ~at: E -> Site,
  ~valves: @+e:E -> @+n:Nat -> @+w:B.Work -> @+h:P(e, n, w) -> Mo.Valves(parts_of(at(e)), B.cells_of(w)),
  ~pass: @+e:E -> @+n:Nat -> @+w:B.Work -> @+v:B.Work -> @+h:P(e, 1n+n, w) -> @l:Passes(at(e), w, v) -> P(e, n, v),
  +o: U32, +g: U32, +s: U32, +v: Nat, +c: Nat, +j: Nat, +ok: Speed(o, g, s, v, c), +wide: Wide(o, v, c, j), +e: E, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +ea: Nat, +f: Nat, +last: Nat, +w: B.Work,
  +it: {a == item_of(at(e)) : M.Item}, +tp: T.Below(p, M.one()), +h: Near(o, p, Nat.mul(A.pred(ea), v)),
  +ib: Item(o, v, item_of(at(e)), b, q, f), +apart: T.Le(Nat.add(ea, c), f), +fit: T.Le(A.pred(f), last), +under: T.Le(A.pred(f), Nat.add(j, c)), +i: P(e, 2n, w),
  b2: Bool, +en: {U32.is_le(M.one(), p) == b2 : Bool}) ->
    Left(~E, ~P, ~at, e, o, v, c, j, last, B.two.go(B.exits(b2, parts_of(at(e)), tick_of(at(e)), lane_of(at(e)), a, w), a, p, b, q, s, M.one(), parts_of(at(e)), tick_of(at(e)), lane_of(at(e)), w)):
  match b2:
    case False{}:
      two_free(~E, ~P, ~at, ~valves, ~pass, o, g, s, v, c, j, ok, wide, e, a, p, b, q, ea, f, last, w, it, tp, h, ib, apart, fit, under, i, en)
    case True{}:
      %Equal.sym(M.Item, a, item_of(at(e)), it) : Left(~E, ~P, ~at, e, o, v, c, j, last, B.two.go(B.exits(True{}, parts_of(at(e)), tick_of(at(e)), lane_of(at(e)), _, w), a, p, b, q, s, M.one(), parts_of(at(e)), tick_of(at(e)), lane_of(at(e)), w))
      two_go(~E, ~P, ~at, ~valves, ~pass, o, g, s, v, c, j, ok, wide, e, a, p, b, q, ea, f, last, w, it, tp, h, ib, apart, fit, under, i, en, B.give(parts_of(at(e)), tick_of(at(e)), front_of(at(e)), rot_of(at(e)), giver(at(e)), item_of(at(e)), w),
        Mo.give_is(parts_of(at(e)), tick_of(at(e)), front_of(at(e)), rot_of(at(e)), giver(at(e)), item_of(at(e)), w, valves(e, 2n, w, i)))

def two_is(~E: Data, ~P: E -> Nat -> B.Work -> Data, ~at: E -> Site,
  ~valves: @+e:E -> @+n:Nat -> @+w:B.Work -> @+h:P(e, n, w) -> Mo.Valves(parts_of(at(e)), B.cells_of(w)),
  ~pass: @+e:E -> @+n:Nat -> @+w:B.Work -> @+v:B.Work -> @+h:P(e, 1n+n, w) -> @l:Passes(at(e), w, v) -> P(e, n, v),
  +o: U32, +g: U32, +s: U32, +v: Nat, +c: Nat, +j: Nat, +ok: Speed(o, g, s, v, c), +wide: Wide(o, v, c, j), +e: E, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +ea: Nat, +f: Nat, +last: Nat, +w: B.Work,
  +it: {a == item_of(at(e)) : M.Item}, +tp: T.Below(p, M.one()), +h: Near(o, p, Nat.mul(A.pred(ea), v)),
  +ib: Item(o, v, item_of(at(e)), b, q, f), +apart: T.Le(Nat.add(ea, c), f), +fit: T.Le(A.pred(f), last), +under: T.Le(A.pred(f), Nat.add(j, c)), +i: P(e, 2n, w)) -> Left(~E, ~P, ~at, e, o, v, c, j, last, B.move2(a, p, b, q, s, M.one(), parts_of(at(e)), tick_of(at(e)), lane_of(at(e)), w)):
  two_end(~E, ~P, ~at, ~valves, ~pass, o, g, s, v, c, j, ok, wide, e, a, p, b, q, ea, f, last, w, it, tp, h, ib, apart, fit, under, i, U32.is_le(M.one(), p), {==})

# ---- Three items ----

def three_go(~E: Data, ~P: E -> Nat -> B.Work -> Data, ~at: E -> Site,
  ~valves: @+e:E -> @+n:Nat -> @+w:B.Work -> @+h:P(e, n, w) -> Mo.Valves(parts_of(at(e)), B.cells_of(w)),
  ~pass: @+e:E -> @+n:Nat -> @+w:B.Work -> @+v:B.Work -> @+h:P(e, 1n+n, w) -> @l:Passes(at(e), w, v) -> P(e, n, v),
  +o: U32, +g: U32, +s: U32, +v: Nat, +c: Nat, +j: Nat, +ok: Speed(o, g, s, v, c), +wide: Wide(o, v, c, j), +e: E, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +k: M.Item, +r: U32, +ea: Nat, +f: Nat, +n: Nat, +last: Nat, +w: B.Work,
  +it: {a == item_of(at(e)) : M.Item}, +tp: T.Below(p, M.one()), +h: Near(o, p, Nat.mul(A.pred(ea), v)),
  +ib: Item(o, v, item_of(at(e)), b, q, f), +ik: Item(o, v, item_of(at(e)), k, r, n), +apart: T.Le(Nat.add(ea, c), f), +apart2: T.Le(Nat.add(f, c), n),
  +fit: T.Le(A.pred(n), last), +under: T.Le(A.pred(n), Nat.add(Nat.add(j, c), c)), +i: P(e, 3n, w),
  +en: {U32.is_le(M.one(), p) == True{} : Bool}, +got: Maybe<&2, B.Work>, gv: Mo.Given(parts_of(at(e)), tick_of(at(e)), item_of(at(e)), doors(at(e)), w, got)) ->
    Left(~E, ~P, ~at, e, o, v, c, j, last, B.three.go(got, a, p, b, q, k, r, s, M.one(), parts_of(at(e)), tick_of(at(e)), lane_of(at(e)), w)):
  match gv:
    case Inl{x}:
      (none, dry) = x
      +cj = {snd(T.Le(T.val(o), Nat.mul(1n+j, v)), T.Le(c, j), wide) : T.Le(c, j)}
      +hz = {ended(o, p, v, speed_one(o, g, s, v, c, ok), en) : Near(o, p, Nat.mul(0n, v))}
      +q2 = {M.follow(q, p, s, M.one()) : U32}
      +second = {behind_jam(o, g, s, v, c, j, ok, wide, item_of(at(e)), b, q, p, f, j, 0n, ib, tp, hz, A.le_refl(j), cj) : Item(o, v, item_of(at(e)), b, q2, j)}
      %Equal.sym(Maybe<&2, B.Work>, got, None{}, none) : Left(~E, ~P, ~at, e, o, v, c, j, last, B.three.go(_, a, p, b, q, k, r, s, M.one(), parts_of(at(e)), tick_of(at(e)), lane_of(at(e)), w))
      (D3{0n, j, Nat.add(j, c)}, (((it, (tp, hz)), (second,
          (behind_jam(o, g, s, v, c, j, ok, wide, item_of(at(e)), k, r, q2, n, Nat.add(j, c), j, ik, item_in(o, v, item_of(at(e)), b, q2, j, second), item_near(o, v, item_of(at(e)), b, q2, j, second),
            A.le_add_r(j, c), A.le_refl(Nat.add(j, c))), (cj, A.le_refl(Nat.add(j, c)))))),
        ({==}, ({==}, (i, (A.le_add_r(Nat.add(j, c), c), Inr{({==}, ({==}, dry))}))))))
    case Inr{x}:
      (+u, y) = x
      (some, l) = y
      +tq = {item_in(o, v, item_of(at(e)), b, q, f, ib) : T.Below(q, M.one())}
      +f2 = {lesser(f, 1n+j) : Nat}
      +n2 = {lesser(n, 1n+Nat.add(j, c)) : Nat}
      +ib2 = {tidy(o, g, s, v, c, j, ok, wide, item_of(at(e)), b, q, f, 1n+j, ib, A.le_refl(1n+j)) : Item(o, v, item_of(at(e)), b, q, f2)}
      +ik2 = {tidy(o, g, s, v, c, j, ok, wide, item_of(at(e)), k, r, n, 1n+Nat.add(j, c), ik, A.le_add_r(j, c)) : Item(o, v, item_of(at(e)), k, r, n2)}
      %Equal.sym(Maybe<&2, B.Work>, got, Some{u}, some) : Left(~E, ~P, ~at, e, o, v, c, j, last, B.three.go(_, a, p, b, q, k, r, s, M.one(), parts_of(at(e)), tick_of(at(e)), lane_of(at(e)), w))
      two_is(~E, ~P, ~at, ~valves, ~pass, o, g, s, v, c, j, ok, wide, e, b, M.lead(q, s, M.one()), k, r, f2, n2, last, u, item_kind(o, v, item_of(at(e)), b, q, f, ib),
        cut_in(M.lower(M.rounded((q + s : U32)), M.one())), fall_near(o, g, q, s, v, c, f2, ok, tq, item_near(o, v, item_of(at(e)), b, q, f2, ib2)), ik2,
        lesser_apart(Nat.is_le(n, 1n+Nat.add(j, c)), f, n, 1n+j, c, apart2),
        A.le_trans(A.pred(n2), A.pred(n), last, pred_mono(n2, n, low_x(n, 1n+Nat.add(j, c))), fit), pred_le(n2, Nat.add(j, c), low_y(n, 1n+Nat.add(j, c))),
        pass(e, 2n, w, u, i, l))

def three_free(~E: Data, ~P: E -> Nat -> B.Work -> Data, ~at: E -> Site,
  ~valves: @+e:E -> @+n:Nat -> @+w:B.Work -> @+h:P(e, n, w) -> Mo.Valves(parts_of(at(e)), B.cells_of(w)),
  ~pass: @+e:E -> @+n:Nat -> @+w:B.Work -> @+v:B.Work -> @+h:P(e, 1n+n, w) -> @l:Passes(at(e), w, v) -> P(e, n, v),
  +o: U32, +g: U32, +s: U32, +v: Nat, +c: Nat, +j: Nat, +ok: Speed(o, g, s, v, c), +wide: Wide(o, v, c, j), +e: E, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +k: M.Item, +r: U32, ea: Nat, f: Nat, n: Nat, +last: Nat, +w: B.Work,
  +it: {a == item_of(at(e)) : M.Item}, +tp: T.Below(p, M.one()), +h: Near(o, p, Nat.mul(A.pred(ea), v)),
  +ib: Item(o, v, item_of(at(e)), b, q, f), +ik: Item(o, v, item_of(at(e)), k, r, n), +apart: T.Le(Nat.add(ea, c), f), +apart2: T.Le(Nat.add(f, c), n),
  +fit: T.Le(A.pred(n), last), +under: T.Le(A.pred(n), Nat.add(Nat.add(j, c), c)), +i: P(e, 3n, w),
  +en: {U32.is_le(M.one(), p) == False{} : Bool}) -> Left(~E, ~P, ~at, e, o, v, c, j, last, B.three.go(None{}, a, p, b, q, k, r, s, M.one(), parts_of(at(e)), tick_of(at(e)), lane_of(at(e)), w)):
  match ea f n:
    case 0n +f +n:
      Empty.absurd(Left(~E, ~P, ~at, e, o, v, c, j, last, B.three.go(None{}, a, p, b, q, k, r, s, M.one(), parts_of(at(e)), tick_of(at(e)), lane_of(at(e)), w)), at_end(o, p, speed_one(o, g, s, v, c, ok), h, en))
    case 1n+z 0n +n:
      Empty.absurd(Left(~E, ~P, ~at, e, o, v, c, j, last, B.three.go(None{}, a, p, b, q, k, r, s, M.one(), parts_of(at(e)), tick_of(at(e)), lane_of(at(e)), w)), A.false_true(apart))
    case 1n+z 1n+m 0n:
      Empty.absurd(Left(~E, ~P, ~at, e, o, v, c, j, last, B.three.go(None{}, a, p, b, q, k, r, s, M.one(), parts_of(at(e)), tick_of(at(e)), lane_of(at(e)), w)), A.false_true(apart2))
    case 1n++z 1n++m 1n++x:
      +q2 = {M.follow(q, p, s, M.one()) : U32}
      +second = {behind_free(o, g, s, v, c, j, ok, wide, item_of(at(e)), b, q, p, m, z, ib, tp, h, apart) : Item(o, v, item_of(at(e)), b, q2, m)}
      (D3{z, m, x}, (((it, (tp, h)), (second,
          (behind_free(o, g, s, v, c, j, ok, wide, item_of(at(e)), k, r, q2, x, m, ik, item_in(o, v, item_of(at(e)), b, q2, m, second), item_near(o, v, item_of(at(e)), b, q2, m, second), apart2),
            (apart, apart2)))), ({==}, ({==}, (i, (under, Inl{(fit, Unit{})}))))))

def three_end(~E: Data, ~P: E -> Nat -> B.Work -> Data, ~at: E -> Site,
  ~valves: @+e:E -> @+n:Nat -> @+w:B.Work -> @+h:P(e, n, w) -> Mo.Valves(parts_of(at(e)), B.cells_of(w)),
  ~pass: @+e:E -> @+n:Nat -> @+w:B.Work -> @+v:B.Work -> @+h:P(e, 1n+n, w) -> @l:Passes(at(e), w, v) -> P(e, n, v),
  +o: U32, +g: U32, +s: U32, +v: Nat, +c: Nat, +j: Nat, +ok: Speed(o, g, s, v, c), +wide: Wide(o, v, c, j), +e: E, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +k: M.Item, +r: U32, +ea: Nat, +f: Nat, +n: Nat, +last: Nat, +w: B.Work,
  +it: {a == item_of(at(e)) : M.Item}, +tp: T.Below(p, M.one()), +h: Near(o, p, Nat.mul(A.pred(ea), v)),
  +ib: Item(o, v, item_of(at(e)), b, q, f), +ik: Item(o, v, item_of(at(e)), k, r, n), +apart: T.Le(Nat.add(ea, c), f), +apart2: T.Le(Nat.add(f, c), n),
  +fit: T.Le(A.pred(n), last), +under: T.Le(A.pred(n), Nat.add(Nat.add(j, c), c)), +i: P(e, 3n, w),
  b2: Bool, +en: {U32.is_le(M.one(), p) == b2 : Bool}) ->
    Left(~E, ~P, ~at, e, o, v, c, j, last, B.three.go(B.exits(b2, parts_of(at(e)), tick_of(at(e)), lane_of(at(e)), a, w), a, p, b, q, k, r, s, M.one(), parts_of(at(e)), tick_of(at(e)), lane_of(at(e)), w)):
  match b2:
    case False{}:
      three_free(~E, ~P, ~at, ~valves, ~pass, o, g, s, v, c, j, ok, wide, e, a, p, b, q, k, r, ea, f, n, last, w, it, tp, h, ib, ik, apart, apart2, fit, under, i, en)
    case True{}:
      %Equal.sym(M.Item, a, item_of(at(e)), it) : Left(~E, ~P, ~at, e, o, v, c, j, last, B.three.go(B.exits(True{}, parts_of(at(e)), tick_of(at(e)), lane_of(at(e)), _, w), a, p, b, q, k, r, s, M.one(), parts_of(at(e)), tick_of(at(e)), lane_of(at(e)), w))
      three_go(~E, ~P, ~at, ~valves, ~pass, o, g, s, v, c, j, ok, wide, e, a, p, b, q, k, r, ea, f, n, last, w, it, tp, h, ib, ik, apart, apart2, fit, under, i, en, B.give(parts_of(at(e)), tick_of(at(e)), front_of(at(e)), rot_of(at(e)), giver(at(e)), item_of(at(e)), w),
        Mo.give_is(parts_of(at(e)), tick_of(at(e)), front_of(at(e)), rot_of(at(e)), giver(at(e)), item_of(at(e)), w, valves(e, 3n, w, i)))

def three_is(~E: Data, ~P: E -> Nat -> B.Work -> Data, ~at: E -> Site,
  ~valves: @+e:E -> @+n:Nat -> @+w:B.Work -> @+h:P(e, n, w) -> Mo.Valves(parts_of(at(e)), B.cells_of(w)),
  ~pass: @+e:E -> @+n:Nat -> @+w:B.Work -> @+v:B.Work -> @+h:P(e, 1n+n, w) -> @l:Passes(at(e), w, v) -> P(e, n, v),
  +o: U32, +g: U32, +s: U32, +v: Nat, +c: Nat, +j: Nat, +ok: Speed(o, g, s, v, c), +wide: Wide(o, v, c, j), +e: E, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +k: M.Item, +r: U32, +ea: Nat, +f: Nat, +n: Nat, +last: Nat, +w: B.Work,
  +it: {a == item_of(at(e)) : M.Item}, +tp: T.Below(p, M.one()), +h: Near(o, p, Nat.mul(A.pred(ea), v)),
  +ib: Item(o, v, item_of(at(e)), b, q, f), +ik: Item(o, v, item_of(at(e)), k, r, n), +apart: T.Le(Nat.add(ea, c), f), +apart2: T.Le(Nat.add(f, c), n),
  +fit: T.Le(A.pred(n), last), +under: T.Le(A.pred(n), Nat.add(Nat.add(j, c), c)), +i: P(e, 3n, w)) -> Left(~E, ~P, ~at, e, o, v, c, j, last, B.move3(a, p, b, q, k, r, s, M.one(), parts_of(at(e)), tick_of(at(e)), lane_of(at(e)), w)):
  three_end(~E, ~P, ~at, ~valves, ~pass, o, g, s, v, c, j, ok, wide, e, a, p, b, q, k, r, ea, f, n, last, w, it, tp, h, ib, ik, apart, apart2, fit, under, i, U32.is_le(M.one(), p), {==})

# ---- B.roll ----

# A visit of a belt with items on it. Every deadline falls by one, or the lead is
# stuck: then nobody took the item at the end of the visit, w.
law roll_is:
  for ~E: Data
  for ~P: E -> Nat -> B.Work -> Data
  for ~at: E -> Site
  for ~valves: @+e:E -> @+n:Nat -> @+w:B.Work -> @+h:P(e, n, w) -> Mo.Valves(parts_of(at(e)), B.cells_of(w))
  for ~pass: @+e:E -> @+n:Nat -> @+w:B.Work -> @+v:B.Work -> @+h:P(e, 1n+n, w) -> @l:Passes(at(e), w, v) -> P(e, n, v)
  for load: M.Load
  for d: Due
  for +o: U32
  for +g: U32
  for +s: U32
  for +v: Nat
  for +c: Nat
  for +j: Nat
  for +ok: Speed(o, g, s, v, c)
  for +wide: Wide(o, v, c, j)
  for +e: E
  for +nap: Nat
  for +w: B.Work
  for +some: T.Le(1n, many(d))
  for +row: Row(o, v, c, item_of(at(e)), d, load)
  for +tall: T.Le(rear(d), 1n+roof(many(d), j, c))
  for +i: P(e, many(d), w)
  Left(~E, ~P, ~at, e, o, v, c, j, A.pred(rear(d)), B.roll(load, nap, s, M.one(), parts_of(at(e)), tick_of(at(e)), lane_of(at(e)), w))

def item1(+o: U32, +v: Nat, +c: Nat, +it: M.Item, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +e: Nat, +f: Nat,
  x: M.Both(Item(o, v, it, a, p, e), M.Both(Item(o, v, it, b, q, f), T.Le(Nat.add(e, c), f)))) -> Item(o, v, it, a, p, e):
  (i, (k, n)) = x
  i

def item2(+o: U32, +v: Nat, +c: Nat, +it: M.Item, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +e: Nat, +f: Nat,
  x: M.Both(Item(o, v, it, a, p, e), M.Both(Item(o, v, it, b, q, f), T.Le(Nat.add(e, c), f)))) -> Item(o, v, it, b, q, f):
  (i, (k, n)) = x
  k

def gap2(+o: U32, +v: Nat, +c: Nat, +it: M.Item, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +e: Nat, +f: Nat,
  x: M.Both(Item(o, v, it, a, p, e), M.Both(Item(o, v, it, b, q, f), T.Le(Nat.add(e, c), f)))) -> T.Le(Nat.add(e, c), f):
  (i, (k, n)) = x
  n

def first3(+o: U32, +v: Nat, +c: Nat, +it: M.Item, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +k: M.Item, +r: U32, +e: Nat, +f: Nat, +h: Nat,
  x: M.Both(Item(o, v, it, a, p, e), M.Both(Item(o, v, it, b, q, f), M.Both(Item(o, v, it, k, r, h), M.Both(T.Le(Nat.add(e, c), f), T.Le(Nat.add(f, c), h)))))) -> Item(o, v, it, a, p, e):
  (i, (y, (z, (m, n)))) = x
  i

def second3(+o: U32, +v: Nat, +c: Nat, +it: M.Item, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +k: M.Item, +r: U32, +e: Nat, +f: Nat, +h: Nat,
  x: M.Both(Item(o, v, it, a, p, e), M.Both(Item(o, v, it, b, q, f), M.Both(Item(o, v, it, k, r, h), M.Both(T.Le(Nat.add(e, c), f), T.Le(Nat.add(f, c), h)))))) -> Item(o, v, it, b, q, f):
  (i, (y, (z, (m, n)))) = x
  y

def third3(+o: U32, +v: Nat, +c: Nat, +it: M.Item, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +k: M.Item, +r: U32, +e: Nat, +f: Nat, +h: Nat,
  x: M.Both(Item(o, v, it, a, p, e), M.Both(Item(o, v, it, b, q, f), M.Both(Item(o, v, it, k, r, h), M.Both(T.Le(Nat.add(e, c), f), T.Le(Nat.add(f, c), h)))))) -> Item(o, v, it, k, r, h):
  (i, (y, (z, (m, n)))) = x
  z

def gap3(+o: U32, +v: Nat, +c: Nat, +it: M.Item, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +k: M.Item, +r: U32, +e: Nat, +f: Nat, +h: Nat,
  x: M.Both(Item(o, v, it, a, p, e), M.Both(Item(o, v, it, b, q, f), M.Both(Item(o, v, it, k, r, h), M.Both(T.Le(Nat.add(e, c), f), T.Le(Nat.add(f, c), h)))))) -> T.Le(Nat.add(e, c), f):
  (i, (y, (z, (m, n)))) = x
  m

def gap3b(+o: U32, +v: Nat, +c: Nat, +it: M.Item, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +k: M.Item, +r: U32, +e: Nat, +f: Nat, +h: Nat,
  x: M.Both(Item(o, v, it, a, p, e), M.Both(Item(o, v, it, b, q, f), M.Both(Item(o, v, it, k, r, h), M.Both(T.Le(Nat.add(e, c), f), T.Le(Nat.add(f, c), h)))))) -> T.Le(Nat.add(f, c), h):
  (i, (y, (z, (m, n)))) = x
  n

def roll_is(E, P, at, valves, pass, load, d, o, g, s, v, c, j, ok, wide, e, nap, w, some, row, tall, i):
  match load d:
    case M.Empty{} D0{}:
      Empty.absurd(Left(~E, ~P, ~at, e, o, v, c, j, 0n, B.roll(M.Empty{}, nap, s, M.one(), parts_of(at(e)), tick_of(at(e)), lane_of(at(e)), w)), A.false_true(some))
    case M.One{+a, +p} D1{+ea}:
      +tp = {item_in(o, v, item_of(at(e)), a, p, ea, row) : T.Below(p, M.one())}
      one_is(~E, ~P, ~at, ~valves, ~pass, o, g, s, v, c, j, ok, wide, e, a, M.lead(p, s, M.one()), A.pred(ea), A.pred(ea), w, item_kind(o, v, item_of(at(e)), a, p, ea, row),
        cut_in(M.lower(M.rounded((p + s : U32)), M.one())), fall_near(o, g, p, s, v, c, ea, ok, tp, item_near(o, v, item_of(at(e)), a, p, ea, row)), A.le_refl(A.pred(ea)), pred_le(ea, j, tall), i)
    case M.Two{+a, +p, +b, +q} D2{+ea, +f}:
      +ia = {item1(o, v, c, item_of(at(e)), a, p, b, q, ea, f, row) : Item(o, v, item_of(at(e)), a, p, ea)}
      two_is(~E, ~P, ~at, ~valves, ~pass, o, g, s, v, c, j, ok, wide, e, a, M.lead(p, s, M.one()), b, q, ea, f, A.pred(f), w, item_kind(o, v, item_of(at(e)), a, p, ea, ia),
        cut_in(M.lower(M.rounded((p + s : U32)), M.one())), fall_near(o, g, p, s, v, c, ea, ok, item_in(o, v, item_of(at(e)), a, p, ea, ia), item_near(o, v, item_of(at(e)), a, p, ea, ia)),
        item2(o, v, c, item_of(at(e)), a, p, b, q, ea, f, row), gap2(o, v, c, item_of(at(e)), a, p, b, q, ea, f, row), A.le_refl(A.pred(f)), pred_le(f, Nat.add(j, c), tall), i)
    case M.Three{+a, +p, +b, +q, +k, +r} D3{+ea, +f, +n}:
      +ia = {first3(o, v, c, item_of(at(e)), a, p, b, q, k, r, ea, f, n, row) : Item(o, v, item_of(at(e)), a, p, ea)}
      three_is(~E, ~P, ~at, ~valves, ~pass, o, g, s, v, c, j, ok, wide, e, a, M.lead(p, s, M.one()), b, q, k, r, ea, f, n, A.pred(n), w, item_kind(o, v, item_of(at(e)), a, p, ea, ia),
        cut_in(M.lower(M.rounded((p + s : U32)), M.one())), fall_near(o, g, p, s, v, c, ea, ok, item_in(o, v, item_of(at(e)), a, p, ea, ia), item_near(o, v, item_of(at(e)), a, p, ea, ia)),
        second3(o, v, c, item_of(at(e)), a, p, b, q, k, r, ea, f, n, row), third3(o, v, c, item_of(at(e)), a, p, b, q, k, r, ea, f, n, row),
        gap3(o, v, c, item_of(at(e)), a, p, b, q, k, r, ea, f, n, row), gap3b(o, v, c, item_of(at(e)), a, p, b, q, k, r, ea, f, n, row), A.le_refl(A.pred(n)), pred_le(n, Nat.add(Nat.add(j, c), c), tall), i)
    case M.Empty{} D1{+ea}:
      Empty.absurd(Left(~E, ~P, ~at, e, o, v, c, j, A.pred(rear(D1{ea})), B.roll(M.Empty{}, nap, s, M.one(), parts_of(at(e)), tick_of(at(e)), lane_of(at(e)), w)), row)
    case M.Empty{} D2{+ea, +f}:
      Empty.absurd(Left(~E, ~P, ~at, e, o, v, c, j, A.pred(rear(D2{ea, f})), B.roll(M.Empty{}, nap, s, M.one(), parts_of(at(e)), tick_of(at(e)), lane_of(at(e)), w)), row)
    case M.Empty{} D3{+ea, +f, +n}:
      Empty.absurd(Left(~E, ~P, ~at, e, o, v, c, j, A.pred(rear(D3{ea, f, n})), B.roll(M.Empty{}, nap, s, M.one(), parts_of(at(e)), tick_of(at(e)), lane_of(at(e)), w)), row)
    case M.One{+a, +p} D0{}:
      Empty.absurd(Left(~E, ~P, ~at, e, o, v, c, j, A.pred(rear(D0{})), B.roll(M.One{a, p}, nap, s, M.one(), parts_of(at(e)), tick_of(at(e)), lane_of(at(e)), w)), row)
    case M.One{+a, +p} D2{+ea, +f}:
      Empty.absurd(Left(~E, ~P, ~at, e, o, v, c, j, A.pred(rear(D2{ea, f})), B.roll(M.One{a, p}, nap, s, M.one(), parts_of(at(e)), tick_of(at(e)), lane_of(at(e)), w)), row)
    case M.One{+a, +p} D3{+ea, +f, +n}:
      Empty.absurd(Left(~E, ~P, ~at, e, o, v, c, j, A.pred(rear(D3{ea, f, n})), B.roll(M.One{a, p}, nap, s, M.one(), parts_of(at(e)), tick_of(at(e)), lane_of(at(e)), w)), row)
    case M.Two{+a, +p, +b, +q} D0{}:
      Empty.absurd(Left(~E, ~P, ~at, e, o, v, c, j, A.pred(rear(D0{})), B.roll(M.Two{a, p, b, q}, nap, s, M.one(), parts_of(at(e)), tick_of(at(e)), lane_of(at(e)), w)), row)
    case M.Two{+a, +p, +b, +q} D1{+ea}:
      Empty.absurd(Left(~E, ~P, ~at, e, o, v, c, j, A.pred(rear(D1{ea})), B.roll(M.Two{a, p, b, q}, nap, s, M.one(), parts_of(at(e)), tick_of(at(e)), lane_of(at(e)), w)), row)
    case M.Two{+a, +p, +b, +q} D3{+ea, +f, +n}:
      Empty.absurd(Left(~E, ~P, ~at, e, o, v, c, j, A.pred(rear(D3{ea, f, n})), B.roll(M.Two{a, p, b, q}, nap, s, M.one(), parts_of(at(e)), tick_of(at(e)), lane_of(at(e)), w)), row)
    case M.Three{+a, +p, +b, +q, +k, +r} D0{}:
      Empty.absurd(Left(~E, ~P, ~at, e, o, v, c, j, A.pred(rear(D0{})), B.roll(M.Three{a, p, b, q, k, r}, nap, s, M.one(), parts_of(at(e)), tick_of(at(e)), lane_of(at(e)), w)), row)
    case M.Three{+a, +p, +b, +q, +k, +r} D1{+ea}:
      Empty.absurd(Left(~E, ~P, ~at, e, o, v, c, j, A.pred(rear(D1{ea})), B.roll(M.Three{a, p, b, q, k, r}, nap, s, M.one(), parts_of(at(e)), tick_of(at(e)), lane_of(at(e)), w)), row)
    case M.Three{+a, +p, +b, +q, +k, +r} D2{+ea, +f}:
      Empty.absurd(Left(~E, ~P, ~at, e, o, v, c, j, A.pred(rear(D2{ea, f})), B.roll(M.Three{a, p, b, q, k, r}, nap, s, M.one(), parts_of(at(e)), tick_of(at(e)), lane_of(at(e)), w)), row)
