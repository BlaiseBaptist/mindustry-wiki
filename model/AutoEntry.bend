import Base
import ./Arith.bend as A
import ./Drift.bend as D
import ./Enter.bend as En
import ./Machine.bend as M
import ./Timing.bend as T

# An item goes on a belt at y, from behind or at the middle, and what a belt
# that lets none in says of its last item. The new item is through after 1 + a
# updates, or c after the one before it. j is the same from the very start.

# What an entry gives.
def Came(+o: U32, +v: Nat, +c: Nat, +j: Nat, +a: Nat, +it: M.Item, +d: D.Due, +load: M.Load) -> Data:
  M.Both(D.Row(o, v, c, it, En.added(d, c, a), load), M.Both({D.many(En.added(d, c, a)) == 1n+D.many(d) : Nat},
    M.Both(T.Le(D.rear(En.added(d, c, a)), 1n+D.roof(D.many(En.added(d, c, a)), j, c)), En.Grown(c, a, D.rear(d), D.rear(En.added(d, c, a))))))

def far(+o: U32, +v: Nat, +a: Nat, +it: M.Item, +y: U32, +f: Nat, +near: D.Near(o, y, Nat.mul(1n+a, v)), +ty: T.Below(y, M.one()), +h: T.Le(1n+a, f)) -> D.Item(o, v, it, it, y, f):
  ({==}, (ty, D.longer(o, y, v, 1n+a, f, near, h)))

def tall_one(+e: Nat, +c: Nat, +j: Nat, +a: Nat, +f: Nat, +aj: T.Le(a, j), +t: T.Le(e, 1n+j), g: En.Grown(c, a, e, f)) -> T.Le(f, 1n+Nat.add(j, c)):
  match g:
    case Inl{h}:
      T.lin(T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.Plus{T.V{1n}, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.V{3n}}}, T.Claim{T.V{3n}, T.V{1n}}], [f, j, c, a], (h, (aj, Unit{})), {==})
    case Inr{h}:
      T.lin(T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.Plus{T.V{1n}, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{3n}, T.V{2n}}}, T.Claim{T.V{3n}, T.Plus{T.K{1n}, T.V{1n}}}], [f, j, c, e], (h, (t, Unit{})), {==})

def tall_two(+e: Nat, +c: Nat, +j: Nat, +a: Nat, +f: Nat, +aj: T.Le(a, j), +t: T.Le(e, 1n+Nat.add(j, c)), g: En.Grown(c, a, e, f)) -> T.Le(f, 1n+Nat.add(Nat.add(j, c), c)):
  match g:
    case Inl{h}:
      T.lin(T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.V{3n}}}, T.Claim{T.V{3n}, T.V{1n}}], [f, j, c, a], (h, (aj, Unit{})), {==})
    case Inr{h}:
      T.lin(T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{3n}, T.V{2n}}}, T.Claim{T.V{3n}, T.Plus{T.K{1n}, T.Plus{T.V{1n}, T.V{2n}}}}], [f, j, c, e], (h, (t, Unit{})), {==})

def Bigger(+x: Nat, +y: Nat) -> Data:
  M.Both(M.Both(T.Le(x, En.greater(x, y)), T.Le(y, En.greater(x, y))), Either<&2, &2, {En.greater(x, y) == x : Nat}, {En.greater(x, y) == y : Nat}>)

def bigger(+x: Nat, +y: Nat) -> Bigger(x, y):
  En.greater_of(Nat.is_le(x, y), x, y, {==})

def one(+o: U32, +v: Nat, +c: Nat, +j: Nat, +a: Nat, +it: M.Item, +y: U32, +k: M.Item, +p: U32, +e: Nat, +near: D.Near(o, y, Nat.mul(1n+a, v)), +aj: T.Le(a, j), +ty: T.Below(y, M.one()),
  +row: D.Item(o, v, it, k, p, e), +t: T.Le(e, 1n+j)) -> Came(o, v, c, j, a, it, D.D1{e}, M.Two{k, p, it, y}):
  +g = {bigger(1n+a, Nat.add(e, c)) : Bigger(1n+a, Nat.add(e, c))}
  +f = {En.greater(1n+a, Nat.add(e, c)) : Nat}
  +gr = {En.grown(c, a, e, f, g) : En.Grown(c, a, e, f)}
  ((row, (far(o, v, a, it, y, f, near, ty, En.over_a(1n+a, Nat.add(e, c), g)), En.over_b(1n+a, Nat.add(e, c), g))),
    ({==}, (tall_one(e, c, j, a, f, aj, t, gr), gr)))

def two(+o: U32, +v: Nat, +c: Nat, +j: Nat, +a: Nat, +it: M.Item, +y: U32, +k: M.Item, +p: U32, +b: M.Item, +q: U32, +d: Nat, +e: Nat, +near: D.Near(o, y, Nat.mul(1n+a, v)), +aj: T.Le(a, j), +ty: T.Below(y, M.one()),
  +row: M.Both(D.Item(o, v, it, k, p, d), M.Both(D.Item(o, v, it, b, q, e), T.Le(Nat.add(d, c), e))), +t: T.Le(e, 1n+Nat.add(j, c))) -> Came(o, v, c, j, a, it, D.D2{d, e}, M.Three{k, p, b, q, it, y}):
  +g = {bigger(1n+a, Nat.add(e, c)) : Bigger(1n+a, Nat.add(e, c))}
  +f = {En.greater(1n+a, Nat.add(e, c)) : Nat}
  +gr = {En.grown(c, a, e, f, g) : En.Grown(c, a, e, f)}
  ((D.item1(o, v, c, it, k, p, b, q, d, e, row), (D.item2(o, v, c, it, k, p, b, q, d, e, row),
      (far(o, v, a, it, y, f, near, ty, En.over_a(1n+a, Nat.add(e, c), g)), (D.gap2(o, v, c, it, k, p, b, q, d, e, row), En.over_b(1n+a, Nat.add(e, c), g))))),
    ({==}, (tall_two(e, c, j, a, f, aj, t, gr), gr)))

law came_is:
  for load: M.Load
  for d: D.Due
  for +next: M.Load
  for +o: U32
  for +v: Nat
  for +c: Nat
  for +j: Nat
  for +a: Nat
  for +it: M.Item
  for +y: U32
  for +near: D.Near(o, y, Nat.mul(1n+a, v))
  for +aj: T.Le(a, j)
  for +ty: T.Below(y, M.one())
  for +row: D.Row(o, v, c, it, d, load)
  for +tall: T.Le(D.rear(d), 1n+D.roof(D.many(d), j, c))
  for +in: {M.push(load, it, y) == Some{next} : Maybe<&2, M.Load>}
  Came(o, v, c, j, a, it, d, next)

def came_is(load, d, next, o, v, c, j, a, it, y, near, aj, ty, row, tall, in):
  match load d:
    case M.Empty{} D.D0{}:
      %En.unsome(M.One{it, y}, next, in) : Came(o, v, c, j, a, it, D.D0{}, _)
      (far(o, v, a, it, y, 1n+a, near, ty, A.le_refl(1n+a)), ({==}, (aj, Inl{A.le_refl(1n+a)})))
    case M.One{+k, +p} D.D1{+e}:
      %En.unsome(M.Two{k, p, it, y}, next, in) : Came(o, v, c, j, a, it, D.D1{e}, _)
      one(o, v, c, j, a, it, y, k, p, e, near, aj, ty, row, tall)
    case M.Two{+k, +p, +b, +q} D.D2{+e, +f}:
      %En.unsome(M.Three{k, p, b, q, it, y}, next, in) : Came(o, v, c, j, a, it, D.D2{e, f}, _)
      two(o, v, c, j, a, it, y, k, p, b, q, e, f, near, aj, ty, row, tall)
    case M.Three{+a1, +p, +b, +q, +k, +r} +d:
      Empty.absurd(Came(o, v, c, j, a, it, d, next), En.full_no(next, in))
    case M.Empty{} D.D1{+e0}:
      Empty.absurd(Came(o, v, c, j, a, it, D.D1{e0}, next), row)
    case M.Empty{} D.D2{+e0, +e1}:
      Empty.absurd(Came(o, v, c, j, a, it, D.D2{e0, e1}, next), row)
    case M.Empty{} D.D3{+e0, +e1, +e2}:
      Empty.absurd(Came(o, v, c, j, a, it, D.D3{e0, e1, e2}, next), row)
    case M.One{+m0, +m1} D.D0{}:
      Empty.absurd(Came(o, v, c, j, a, it, D.D0{}, next), row)
    case M.One{+m0, +m1} D.D2{+e0, +e1}:
      Empty.absurd(Came(o, v, c, j, a, it, D.D2{e0, e1}, next), row)
    case M.One{+m0, +m1} D.D3{+e0, +e1, +e2}:
      Empty.absurd(Came(o, v, c, j, a, it, D.D3{e0, e1, e2}, next), row)
    case M.Two{+m0, +m1, +m2, +m3} D.D0{}:
      Empty.absurd(Came(o, v, c, j, a, it, D.D0{}, next), row)
    case M.Two{+m0, +m1, +m2, +m3} D.D1{+e0}:
      Empty.absurd(Came(o, v, c, j, a, it, D.D1{e0}, next), row)
    case M.Two{+m0, +m1, +m2, +m3} D.D3{+e0, +e1, +e2}:
      Empty.absurd(Came(o, v, c, j, a, it, D.D3{e0, e1, e2}, next), row)

# An entry at y never finds room when the last item is near its start: z more
# updates with g to go cover the belt.
law shut_near:
  for load: M.Load
  for d: D.Due
  for +o: U32
  for +g: U32
  for +v: Nat
  for +c: Nat
  for +z: Nat
  for +it: M.Item
  for +short: T.Le(Nat.add(Nat.mul(z, v), T.val(g)), T.val(o))
  for +cc: T.Le(1n+z, Nat.add(c, c))
  for +row: D.Row(o, v, c, it, d, load)
  for +some: T.Le(1n, D.many(d))
  for no: T.Le(1n+T.val(D.lowest(load)), T.val(g)) | T.Le(3n, D.many(d))
  T.Le(1n+z, D.rear(d))

def shut_near(load, d, o, g, v, c, z, it, short, cc, row, some, no):
  match load d no:
    case M.Three{+a, +p, +b, +q, +k, +r} D.D3{+e, +f, +h} x:
      En.full_rear(z, c, e, f, h, cc, D.gap3(o, v, c, it, a, p, b, q, k, r, e, f, h, row), D.gap3b(o, v, c, it, a, p, b, q, k, r, e, f, h, row))
    case M.Two{+a, +p, +b, +q} D.D2{+e, +f} Inl{x}:
      En.start_two(o, g, v, z, c, it, a, p, b, q, e, f, short, row, En.lower_one(U32.is_lt(q, p), p, q, T.val(g), x))
    case M.One{+a, +p} D.D1{+e} Inl{+x}:
      En.near_start(o, g, p, v, z, e, short, D.item_near(o, v, it, a, p, e, row), x, Nat.is_le(1n+z, e), {==})
    case M.Empty{} D.D0{} x:
      Empty.absurd(T.Le(1n+z, 0n), A.false_true(some))
    case M.One{+a, +p} D.D1{+e} Inr{x}:
      Empty.absurd(T.Le(1n+z, e), A.false_true(x))
    case M.Two{+a, +p, +b, +q} D.D2{+e, +f} Inr{x}:
      Empty.absurd(T.Le(1n+z, f), A.false_true(x))
    case M.Empty{} D.D1{+e0} x:
      Empty.absurd(T.Le(1n+z, D.rear(D.D1{e0})), row)
    case M.Empty{} D.D2{+e0, +e1} x:
      Empty.absurd(T.Le(1n+z, D.rear(D.D2{e0, e1})), row)
    case M.Empty{} D.D3{+e0, +e1, +e2} x:
      Empty.absurd(T.Le(1n+z, D.rear(D.D3{e0, e1, e2})), row)
    case M.One{+m0, +m1} D.D0{} x:
      Empty.absurd(T.Le(1n+z, D.rear(D.D0{})), row)
    case M.One{+m0, +m1} D.D2{+e0, +e1} x:
      Empty.absurd(T.Le(1n+z, D.rear(D.D2{e0, e1})), row)
    case M.One{+m0, +m1} D.D3{+e0, +e1, +e2} x:
      Empty.absurd(T.Le(1n+z, D.rear(D.D3{e0, e1, e2})), row)
    case M.Two{+m0, +m1, +m2, +m3} D.D0{} x:
      Empty.absurd(T.Le(1n+z, D.rear(D.D0{})), row)
    case M.Two{+m0, +m1, +m2, +m3} D.D1{+e0} x:
      Empty.absurd(T.Le(1n+z, D.rear(D.D1{e0})), row)
    case M.Two{+m0, +m1, +m2, +m3} D.D3{+e0, +e1, +e2} x:
      Empty.absurd(T.Le(1n+z, D.rear(D.D3{e0, e1, e2})), row)
    case M.Three{+m0, +m1, +m2, +m3, +m4, +m5} D.D0{} x:
      Empty.absurd(T.Le(1n+z, D.rear(D.D0{})), row)
    case M.Three{+m0, +m1, +m2, +m3, +m4, +m5} D.D1{+e0} x:
      Empty.absurd(T.Le(1n+z, D.rear(D.D1{e0})), row)
    case M.Three{+m0, +m1, +m2, +m3, +m4, +m5} D.D2{+e0, +e1} x:
      Empty.absurd(T.Le(1n+z, D.rear(D.D2{e0, e1})), row)
