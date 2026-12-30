import Base
import ./Arith.bend as A
import ./Drift.bend as D
import ./Enter.bend as En
import ./Machine.bend as M
import ./Stock.bend as St
import ./Timing.bend as T

# As Enter.bend, but the new item may enter further up the belt: from y it is
# 1 + j visits to the end. big: what the deadlines on this belt are measured
# with, no less than j. Then what a belt says that lets nothing in from the
# side. Written by explore/three/gen/enter5.py.

def far_enough(+o: U32, +v: Nat, +j: Nat, +it: M.Item, +y: U32, +f: Nat, +sh: T.Le(T.val(o), Nat.add(T.val(y), Nat.mul(1n+j, v))), +ty: T.Below(y, M.one()), +h: T.Le(1n+j, f)) -> D.Item(o, v, it, it, y, f):
  ({==}, (ty, A.le_trans(T.val(o), Nat.add(T.val(y), Nat.mul(1n+j, v)), Nat.add(T.val(y), Nat.mul(f, v)), sh,
    A.add_le_add_l(T.val(y), Nat.mul(1n+j, v), Nat.mul(f, v), A.mul_le_mul_r(1n+j, f, v, h)))))

# What an entry gives, in one piece.
def Entered(+o: U32, +v: Nat, +c: Nat, +j: Nat, +big: Nat, +it: M.Item, +d: D.Due, +load: M.Load) -> Data:
  M.Both(D.Row(o, v, c, it, En.added(d, c, j), load), M.Both({D.many(En.added(d, c, j)) == 1n+D.many(d) : Nat},
    M.Both(T.Le(D.rear(En.added(d, c, j)), 1n+D.roof(D.many(En.added(d, c, j)), big, c)), En.Grown(c, j, D.rear(d), D.rear(En.added(d, c, j))))))

def tall_one(+e: Nat, +c: Nat, +j: Nat, +big: Nat, +le: T.Le(j, big), +t: T.Le(e, 1n+big), g: En.Grown(c, j, e, En.greater(1n+j, Nat.add(e, c)))) -> T.Le(En.greater(1n+j, Nat.add(e, c)), 1n+Nat.add(big, c)):
  match g:
    case Inl{h}:
      T.lin(T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.Plus{T.V{3n}, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.Claim{T.V{1n}, T.V{3n}}], [En.greater(1n+j, Nat.add(e, c)), j, c, big], (h, (le, Unit{})), {==})
    case Inr{h}:
      T.lin(T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.Plus{T.V{3n}, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Claim{T.V{1n}, T.Plus{T.K{1n}, T.V{3n}}}], [En.greater(1n+j, Nat.add(e, c)), e, c, big], (h, (t, Unit{})), {==})

def tall_two(+f: Nat, +c: Nat, +j: Nat, +big: Nat, +le: T.Le(j, big), +t: T.Le(f, 1n+Nat.add(big, c)), g: En.Grown(c, j, f, En.greater(1n+j, Nat.add(f, c)))) -> T.Le(En.greater(1n+j, Nat.add(f, c)), 1n+Nat.add(Nat.add(big, c), c)):
  match g:
    case Inl{h}:
      T.lin(T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.Plus{T.Plus{T.V{3n}, T.V{2n}}, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.Claim{T.V{1n}, T.V{3n}}], [En.greater(1n+j, Nat.add(f, c)), j, c, big], (h, (le, Unit{})), {==})
    case Inr{h}:
      T.lin(T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.Plus{T.Plus{T.V{3n}, T.V{2n}}, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Claim{T.V{1n}, T.Plus{T.K{1n}, T.Plus{T.V{3n}, T.V{2n}}}}], [En.greater(1n+j, Nat.add(f, c)), f, c, big], (h, (t, Unit{})), {==})

def enter_none(+o: U32, +v: Nat, +c: Nat, +j: Nat, +big: Nat, +le: T.Le(j, big), +it: M.Item, +y: U32, +sh: T.Le(T.val(o), Nat.add(T.val(y), Nat.mul(1n+j, v))), +ty: T.Below(y, M.one())) -> Entered(o, v, c, j, big, it, D.D0{}, M.One{it, y}):
  (far_enough(o, v, j, it, y, 1n+j, sh, ty, A.le_refl(1n+j)), ({==}, (le, Inl{A.le_refl(1n+j)})))

def enter_one(+o: U32, +v: Nat, +c: Nat, +j: Nat, +big: Nat, +le: T.Le(j, big), +it: M.Item, +y: U32, +a: M.Item, +p: U32, +e: Nat, +sh: T.Le(T.val(o), Nat.add(T.val(y), Nat.mul(1n+j, v))), +ty: T.Below(y, M.one()),
  +row: D.Item(o, v, it, a, p, e), +t: T.Le(e, 1n+big)) -> Entered(o, v, c, j, big, it, D.D1{e}, M.Two{a, p, it, y}):
  +g = {En.greater_of(Nat.is_le(1n+j, Nat.add(e, c)), 1n+j, Nat.add(e, c), {==}) : M.Both(M.Both(T.Le(1n+j, En.greater(1n+j, Nat.add(e, c))), T.Le(Nat.add(e, c), En.greater(1n+j, Nat.add(e, c)))),
    Either<&2, &2, {En.greater(1n+j, Nat.add(e, c)) == 1n+j : Nat}, {En.greater(1n+j, Nat.add(e, c)) == Nat.add(e, c) : Nat}>)}
  +gr = {En.grown(c, j, e, En.greater(1n+j, Nat.add(e, c)), g) : En.Grown(c, j, e, En.greater(1n+j, Nat.add(e, c)))}
  ((row, (far_enough(o, v, j, it, y, En.greater(1n+j, Nat.add(e, c)), sh, ty, En.over_a(1n+j, Nat.add(e, c), g)), En.over_b(1n+j, Nat.add(e, c), g))),
    ({==}, (tall_one(e, c, j, big, le, t, gr), gr)))

def enter_two(+o: U32, +v: Nat, +c: Nat, +j: Nat, +big: Nat, +le: T.Le(j, big), +it: M.Item, +y: U32, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +e: Nat, +f: Nat, +sh: T.Le(T.val(o), Nat.add(T.val(y), Nat.mul(1n+j, v))), +ty: T.Below(y, M.one()),
  +row: M.Both(D.Item(o, v, it, a, p, e), M.Both(D.Item(o, v, it, b, q, f), T.Le(Nat.add(e, c), f))), +t: T.Le(f, 1n+Nat.add(big, c))) ->
    Entered(o, v, c, j, big, it, D.D2{e, f}, M.Three{a, p, b, q, it, y}):
  +g = {En.greater_of(Nat.is_le(1n+j, Nat.add(f, c)), 1n+j, Nat.add(f, c), {==}) : M.Both(M.Both(T.Le(1n+j, En.greater(1n+j, Nat.add(f, c))), T.Le(Nat.add(f, c), En.greater(1n+j, Nat.add(f, c)))),
    Either<&2, &2, {En.greater(1n+j, Nat.add(f, c)) == 1n+j : Nat}, {En.greater(1n+j, Nat.add(f, c)) == Nat.add(f, c) : Nat}>)}
  +gr = {En.grown(c, j, f, En.greater(1n+j, Nat.add(f, c)), g) : En.Grown(c, j, f, En.greater(1n+j, Nat.add(f, c)))}
  ((D.item1(o, v, c, it, a, p, b, q, e, f, row), (D.item2(o, v, c, it, a, p, b, q, e, f, row),
      (far_enough(o, v, j, it, y, En.greater(1n+j, Nat.add(f, c)), sh, ty, En.over_a(1n+j, Nat.add(f, c), g)), (D.gap2(o, v, c, it, a, p, b, q, e, f, row), En.over_b(1n+j, Nat.add(f, c), g))))),
    ({==}, (tall_two(f, c, j, big, le, t, gr), gr)))

# The item is on the belt.
law enter_is:
  for load: M.Load
  for d: D.Due
  for +next: M.Load
  for +o: U32
  for +v: Nat
  for +c: Nat
  for +j: Nat
  for +big: Nat
  for +le: T.Le(j, big)
  for +it: M.Item
  for +y: U32
  for +sh: T.Le(T.val(o), Nat.add(T.val(y), Nat.mul(1n+j, v)))
  for +ty: T.Below(y, M.one())
  for +row: D.Row(o, v, c, it, d, load)
  for +tall: T.Le(D.rear(d), 1n+D.roof(D.many(d), big, c))
  for +in: {M.push(load, it, y) == Some{next} : Maybe<&2, M.Load>}
  Entered(o, v, c, j, big, it, d, next)

def enter_is(load, d, next, o, v, c, j, big, le, it, y, sh, ty, row, tall, in):
  match load d:
    case M.Empty{} D.D0{}:
      %En.unsome(M.One{it, y}, next, in) : Entered(o, v, c, j, big, it, D.D0{}, _)
      enter_none(o, v, c, j, big, le, it, y, sh, ty)
    case M.One{+a, +p} D.D1{+e}:
      %En.unsome(M.Two{a, p, it, y}, next, in) : Entered(o, v, c, j, big, it, D.D1{e}, _)
      enter_one(o, v, c, j, big, le, it, y, a, p, e, sh, ty, row, tall)
    case M.Two{+a, +p, +b, +q} D.D2{+e, +f}:
      %En.unsome(M.Three{a, p, b, q, it, y}, next, in) : Entered(o, v, c, j, big, it, D.D2{e, f}, _)
      enter_two(o, v, c, j, big, le, it, y, a, p, b, q, e, f, sh, ty, row, tall)
    case M.Three{+a, +p, +b, +q, +k, +r} +d:
      Empty.absurd(Entered(o, v, c, j, big, it, d, next), En.full_no(next, in))
    case M.Empty{} D.D1{+e}:
      Empty.absurd(Entered(o, v, c, j, big, it, D.D1{e}, next), row)
    case M.Empty{} D.D2{+e, +f}:
      Empty.absurd(Entered(o, v, c, j, big, it, D.D2{e, f}, next), row)
    case M.Empty{} D.D3{+e, +f, +h}:
      Empty.absurd(Entered(o, v, c, j, big, it, D.D3{e, f, h}, next), row)
    case M.One{+a, +p} D.D0{}:
      Empty.absurd(Entered(o, v, c, j, big, it, D.D0{}, next), row)
    case M.One{+a, +p} D.D2{+e, +f}:
      Empty.absurd(Entered(o, v, c, j, big, it, D.D2{e, f}, next), row)
    case M.One{+a, +p} D.D3{+e, +f, +h}:
      Empty.absurd(Entered(o, v, c, j, big, it, D.D3{e, f, h}, next), row)
    case M.Two{+a, +p, +b, +q} D.D0{}:
      Empty.absurd(Entered(o, v, c, j, big, it, D.D0{}, next), row)
    case M.Two{+a, +p, +b, +q} D.D1{+e}:
      Empty.absurd(Entered(o, v, c, j, big, it, D.D1{e}, next), row)
    case M.Two{+a, +p, +b, +q} D.D3{+e, +f, +h}:
      Empty.absurd(Entered(o, v, c, j, big, it, D.D3{e, f, h}, next), row)

# ---- A belt with no room at its side ----

# From the side (Machine.open with a side): it is full, or its last item is not past 0.7.
law shut_side:
  for load: M.Load
  for d: D.Due
  for +o: U32
  for +g: U32
  for +v: Nat
  for +c: Nat
  for +z: Nat
  for +it: M.Item
  for +sg: U32
  for +gap: M.Both({M.side_gap() == sg : U32}, T.Under(sg, g))
  for +short: T.Le(Nat.add(Nat.mul(z, v), T.val(g)), T.val(o))
  for +cc: T.Le(1n+z, Nat.add(c, c))
  for +row: D.Row(o, v, c, it, d, load)
  for no: M.Both({U32.is_lt(M.side_gap(), D.lowest(load)) == False{} : Bool}, Unit) | T.Le(3n, D.many(d))
  T.Le(1n+z, D.rear(d))

def side_low(+g: U32, +p: U32, +sg: U32, +gap: M.Both({M.side_gap() == sg : U32}, T.Under(sg, g)), +no: {U32.is_lt(M.side_gap(), p) == False{} : Bool}) -> T.Le(1n+T.val(p), T.val(g)):
  A.le_trans(1n+T.val(p), 1n+T.val(sg), T.val(g), T.nlt_val(sg, p, (%M.fst({M.side_gap() == sg : U32}, T.Under(sg, g), gap) : {U32.is_lt(_, p) == False{} : Bool}
    no)), T.lt_val(sg, g, M.snd({M.side_gap() == sg : U32}, T.Under(sg, g), gap)))

def shut_side(load, d, o, g, v, c, z, it, sg, gap, short, cc, row, no):
  match load d no:
    case M.Three{+a, +p, +b, +q, +k, +r} D.D3{+e, +f, +h} x:
      En.full_rear(z, c, e, f, h, cc, D.gap3(o, v, c, it, a, p, b, q, k, r, e, f, h, row), D.gap3b(o, v, c, it, a, p, b, q, k, r, e, f, h, row))
    case M.Two{+a, +p, +b, +q} D.D2{+e, +f} Inl{x}:
      (n, u) = x
      En.start_two(o, g, v, z, c, it, a, p, b, q, e, f, short, row, En.lower_one(U32.is_lt(q, p), p, q, T.val(g), side_low(g, M.lower(p, q), sg, gap, n)))
    case M.One{+a, +p} D.D1{+e} Inl{x}:
      (n, u) = x
      En.near_start(o, g, p, v, z, e, short, D.item_near(o, v, it, a, p, e, row), side_low(g, p, sg, gap, n), Nat.is_le(1n+z, e), {==})
    case M.Empty{} D.D0{} Inl{x}:
      (n, u) = x
      Empty.absurd(T.Le(1n+z, 0n), A.true_false(n))
    case M.Empty{} D.D0{} Inr{x}:
      Empty.absurd(T.Le(1n+z, 0n), A.false_true(x))
    case M.One{+a, +p} D.D1{+e} Inr{x}:
      Empty.absurd(T.Le(1n+z, e), A.false_true(x))
    case M.Two{+a, +p, +b, +q} D.D2{+e, +f} Inr{x}:
      Empty.absurd(T.Le(1n+z, f), A.false_true(x))
    case M.Empty{} D.D1{+e} x:
      Empty.absurd(T.Le(1n+z, e), row)
    case M.Empty{} D.D2{+e, +f} x:
      Empty.absurd(T.Le(1n+z, f), row)
    case M.Empty{} D.D3{+e, +f, +h} x:
      Empty.absurd(T.Le(1n+z, h), row)
    case M.One{+a, +p} D.D0{} x:
      Empty.absurd(T.Le(1n+z, 0n), row)
    case M.One{+a, +p} D.D2{+e, +f} x:
      Empty.absurd(T.Le(1n+z, f), row)
    case M.One{+a, +p} D.D3{+e, +f, +h} x:
      Empty.absurd(T.Le(1n+z, h), row)
    case M.Two{+a, +p, +b, +q} D.D0{} x:
      Empty.absurd(T.Le(1n+z, 0n), row)
    case M.Two{+a, +p, +b, +q} D.D1{+e} x:
      Empty.absurd(T.Le(1n+z, e), row)
    case M.Two{+a, +p, +b, +q} D.D3{+e, +f, +h} x:
      Empty.absurd(T.Le(1n+z, h), row)
    case M.Three{+a, +p, +b, +q, +k, +r} D.D0{} x:
      Empty.absurd(T.Le(1n+z, 0n), row)
    case M.Three{+a, +p, +b, +q, +k, +r} D.D1{+e} x:
      Empty.absurd(T.Le(1n+z, e), row)
    case M.Three{+a, +p, +b, +q, +k, +r} D.D2{+e, +f} x:
      Empty.absurd(T.Le(1n+z, f), row)
