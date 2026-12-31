import Base
import ./Arith.bend as A
import ./GenBlocks.bend as G
import ./GenAutoSpot.bend as Sp
import ./GenDrift.bend as Gd
import ./Blocks.bend as B
import ./Drift.bend as D
import ./Machine.bend as M
import ./Timing.bend as T
import ./Enter.bend as En

def far_enough(+o: U32, +v: Nat, +c: Nat, +j: Nat, +it: Nat, +y: U32, +f: Nat, +wide: D.Wide(o, v, c, j), +ty: T.Below(y, M.one()), +h: T.Le(1n+j, f)) ->
    Sp.Item(o, v, it, it, y, f):
  ({==}, (ty, A.le_trans(T.val(o), Nat.add(T.val(y), Nat.mul(1n+j, v)), Nat.add(T.val(y), Nat.mul(f, v)), D.afar(o, y, v, c, j, wide),
    A.add_le_add_l(T.val(y), Nat.mul(1n+j, v), Nat.mul(f, v), A.mul_le_mul_r(1n+j, f, v, h)))))

# What an entry gives, in one piece.
def Entered(+o: U32, +v: Nat, +c: Nat, +j: Nat, +it: Nat, +d: D.Due, +load: G.Load) -> Data:
  M.Both(Sp.Row(o, v, c, it, En.added(d, c, j), load), M.Both({D.many(En.added(d, c, j)) == 1n+D.many(d) : Nat},
    M.Both(T.Le(D.rear(En.added(d, c, j)), 1n+D.roof(D.many(En.added(d, c, j)), j, c)), En.Grown(c, j, D.rear(d), D.rear(En.added(d, c, j))))))

def enter_none(+o: U32, +v: Nat, +c: Nat, +j: Nat, +it: Nat, +y: U32, +wide: D.Wide(o, v, c, j), +ty: T.Below(y, M.one())) -> Entered(o, v, c, j, it, D.D0{}, G.One{it, y}):
  (far_enough(o, v, c, j, it, y, 1n+j, wide, ty, A.le_refl(1n+j)), ({==}, (A.le_refl(1n+j), Inl{A.le_refl(1n+j)})))

def enter_one(+o: U32, +v: Nat, +c: Nat, +j: Nat, +it: Nat, +y: U32, +a: Nat, +p: U32, +e: Nat, +wide: D.Wide(o, v, c, j), +ty: T.Below(y, M.one()),
  +row: Sp.Item(o, v, it, a, p, e), +t: T.Le(e, 1n+j)) -> Entered(o, v, c, j, it, D.D1{e}, G.Two{a, p, it, y}):
  +g = {En.greater_of(Nat.is_le(1n+j, Nat.add(e, c)), 1n+j, Nat.add(e, c), {==}) : M.Both(M.Both(T.Le(1n+j, En.greater(1n+j, Nat.add(e, c))), T.Le(Nat.add(e, c), En.greater(1n+j, Nat.add(e, c)))),
    Either<&2, &2, {En.greater(1n+j, Nat.add(e, c)) == 1n+j : Nat}, {En.greater(1n+j, Nat.add(e, c)) == Nat.add(e, c) : Nat}>)}
  +gr = {En.grown(c, j, e, En.greater(1n+j, Nat.add(e, c)), g) : En.Grown(c, j, e, En.greater(1n+j, Nat.add(e, c)))}
  ((row, (far_enough(o, v, c, j, it, y, En.greater(1n+j, Nat.add(e, c)), wide, ty, En.over_a(1n+j, Nat.add(e, c), g)), En.over_b(1n+j, Nat.add(e, c), g))),
    ({==}, (En.tall_one(e, c, j, t, gr), gr)))

def enter_two(+o: U32, +v: Nat, +c: Nat, +j: Nat, +it: Nat, +y: U32, +a: Nat, +p: U32, +b: Nat, +q: U32, +e: Nat, +f: Nat, +wide: D.Wide(o, v, c, j), +ty: T.Below(y, M.one()),
  +row: M.Both(Sp.Item(o, v, it, a, p, e), M.Both(Sp.Item(o, v, it, b, q, f), T.Le(Nat.add(e, c), f))), +t: T.Le(f, 1n+Nat.add(j, c))) ->
    Entered(o, v, c, j, it, D.D2{e, f}, G.Three{a, p, b, q, it, y}):
  +g = {En.greater_of(Nat.is_le(1n+j, Nat.add(f, c)), 1n+j, Nat.add(f, c), {==}) : M.Both(M.Both(T.Le(1n+j, En.greater(1n+j, Nat.add(f, c))), T.Le(Nat.add(f, c), En.greater(1n+j, Nat.add(f, c)))),
    Either<&2, &2, {En.greater(1n+j, Nat.add(f, c)) == 1n+j : Nat}, {En.greater(1n+j, Nat.add(f, c)) == Nat.add(f, c) : Nat}>)}
  +gr = {En.grown(c, j, f, En.greater(1n+j, Nat.add(f, c)), g) : En.Grown(c, j, f, En.greater(1n+j, Nat.add(f, c)))}
  ((Gd.item1(o, v, c, it, a, p, b, q, e, f, row), (Gd.item2(o, v, c, it, a, p, b, q, e, f, row),
      (far_enough(o, v, c, j, it, y, En.greater(1n+j, Nat.add(f, c)), wide, ty, En.over_a(1n+j, Nat.add(f, c), g)), (Gd.gap2(o, v, c, it, a, p, b, q, e, f, row), En.over_b(1n+j, Nat.add(f, c), g))))),
    ({==}, (En.tall_two(f, c, j, t, gr), gr)))

def or_load(x: Maybe<&2, G.Load>) -> G.Load:
  match x:
    case None{}:
      G.Empty{}
    case Some{l}:
      l

def is_load(x: Maybe<&2, G.Load>) -> Bool:
  match x:
    case None{}:
      False{}
    case Some{l}:
      True{}

# The item is on the belt.
law enter_is:
  for load: G.Load
  for d: D.Due
  for +next: G.Load
  for +o: U32
  for +v: Nat
  for +c: Nat
  for +j: Nat
  for +it: Nat
  for +y: U32
  for +wide: D.Wide(o, v, c, j)
  for +ty: T.Below(y, M.one())
  for +row: Sp.Row(o, v, c, it, d, load)
  for +tall: T.Le(D.rear(d), 1n+D.roof(D.many(d), j, c))
  for +in: {G.push(load, it, y) == Some{next} : Maybe<&2, G.Load>}
  Entered(o, v, c, j, it, d, next)

def unsome(+a: G.Load, +b: G.Load, +e: {Some{a} == Some{b} : Maybe<&2, G.Load>}) -> {a == b : G.Load}:
  Equal.cong(Maybe<&2, G.Load>, G.Load, x => or_load(x), Some{a}, Some{b}, e)

def full_no(+b: G.Load, +e: {None{} == Some{b} : Maybe<&2, G.Load>}) -> Empty:
  A.false_true(Equal.cong(Maybe<&2, G.Load>, Bool, x => is_load(x), None{}, Some{b}, e))

def enter_is(load, d, next, o, v, c, j, it, y, wide, ty, row, tall, in):
  match load d:
    case G.Empty{} D.D0{}:
      %unsome(G.One{it, y}, next, in) : Entered(o, v, c, j, it, D.D0{}, _)
      enter_none(o, v, c, j, it, y, wide, ty)
    case G.One{+a, +p} D.D1{+e}:
      %unsome(G.Two{a, p, it, y}, next, in) : Entered(o, v, c, j, it, D.D1{e}, _)
      enter_one(o, v, c, j, it, y, a, p, e, wide, ty, row, tall)
    case G.Two{+a, +p, +b, +q} D.D2{+e, +f}:
      %unsome(G.Three{a, p, b, q, it, y}, next, in) : Entered(o, v, c, j, it, D.D2{e, f}, _)
      enter_two(o, v, c, j, it, y, a, p, b, q, e, f, wide, ty, row, tall)
    case G.Three{+a, +p, +b, +q, +k, +r} +d:
      Empty.absurd(Entered(o, v, c, j, it, d, next), full_no(next, in))
    case G.Empty{} D.D1{+e}:
      Empty.absurd(Entered(o, v, c, j, it, D.D1{e}, next), row)
    case G.Empty{} D.D2{+e, +f}:
      Empty.absurd(Entered(o, v, c, j, it, D.D2{e, f}, next), row)
    case G.Empty{} D.D3{+e, +f, +h}:
      Empty.absurd(Entered(o, v, c, j, it, D.D3{e, f, h}, next), row)
    case G.One{+a, +p} D.D0{}:
      Empty.absurd(Entered(o, v, c, j, it, D.D0{}, next), row)
    case G.One{+a, +p} D.D2{+e, +f}:
      Empty.absurd(Entered(o, v, c, j, it, D.D2{e, f}, next), row)
    case G.One{+a, +p} D.D3{+e, +f, +h}:
      Empty.absurd(Entered(o, v, c, j, it, D.D3{e, f, h}, next), row)
    case G.Two{+a, +p, +b, +q} D.D0{}:
      Empty.absurd(Entered(o, v, c, j, it, D.D0{}, next), row)
    case G.Two{+a, +p, +b, +q} D.D1{+e}:
      Empty.absurd(Entered(o, v, c, j, it, D.D1{e}, next), row)
    case G.Two{+a, +p, +b, +q} D.D3{+e, +f, +h}:
      Empty.absurd(Entered(o, v, c, j, it, D.D3{e, f, h}, next), row)

def start_two(+o: U32, +g: U32, +v: Nat, +z: Nat, +c: Nat, +it: Nat, +a: Nat, +p: U32, +b: Nat, +q: U32, +e: Nat, +f: Nat, +short: T.Le(Nat.add(Nat.mul(z, v), T.val(g)), T.val(o)),
  +row: M.Both(Sp.Item(o, v, it, a, p, e), M.Both(Sp.Item(o, v, it, b, q, f), T.Le(Nat.add(e, c), f))), s: T.Le(1n+T.val(q), T.val(g)) | T.Le(1n+T.val(p), T.val(g))) -> T.Le(1n+z, f):
  match s:
    case Inl{+h}:
      En.near_start(o, g, q, v, z, f, short, Gd.item_near(o, v, it, b, q, f, Gd.item2(o, v, c, it, a, p, b, q, e, f, row)), h, Nat.is_le(1n+z, f), {==})
    case Inr{+h}:
      A.le_trans(1n+z, e, f, En.near_start(o, g, p, v, z, e, short, Gd.item_near(o, v, it, a, p, e, Gd.item1(o, v, c, it, a, p, b, q, e, f, row)), h, Nat.is_le(1n+z, e), {==}),
        A.le_trans(e, Nat.add(e, c), f, A.le_add_r(e, c), Gd.gap2(o, v, c, it, a, p, b, q, e, f, row)))

# From behind (Machine.open without a side): it is full, or its last item is near its start.
law shut_is:
  for load: G.Load
  for d: D.Due
  for +o: U32
  for +g: U32
  for +v: Nat
  for +c: Nat
  for +z: Nat
  for +it: Nat
  for +gap: {M.gap() == g : U32}
  for +short: T.Le(Nat.add(Nat.mul(z, v), T.val(g)), T.val(o))
  for +cc: T.Le(1n+z, Nat.add(c, c))
  for +row: Sp.Row(o, v, c, it, d, load)
  for no: M.Both({U32.is_le(M.gap(), Sp.lowest(load)) == False{} : Bool}, Unit) | T.Le(3n, D.many(d))
  T.Le(1n+z, D.rear(d))

def shut_is(load, d, o, g, v, c, z, it, gap, short, cc, row, no):
  match load d no:
    case G.Three{+a, +p, +b, +q, +k, +r} D.D3{+e, +f, +h} x:
      En.full_rear(z, c, e, f, h, cc, Gd.gap3(o, v, c, it, a, p, b, q, k, r, e, f, h, row), Gd.gap3b(o, v, c, it, a, p, b, q, k, r, e, f, h, row))
    case G.Two{+a, +p, +b, +q} D.D2{+e, +f} Inl{x}:
      (n, u) = x
      start_two(o, g, v, z, c, it, a, p, b, q, e, f, short, row, En.lower_one(U32.is_lt(q, p), p, q, T.val(g), En.shut_low(g, M.lower(p, q), gap, n)))
    case G.One{+a, +p} D.D1{+e} Inl{x}:
      (n, u) = x
      En.near_start(o, g, p, v, z, e, short, Gd.item_near(o, v, it, a, p, e, row), En.shut_low(g, p, gap, n), Nat.is_le(1n+z, e), {==})
    case G.Empty{} D.D0{} Inl{x}:
      (n, u) = x
      Empty.absurd(T.Le(1n+z, 0n), A.true_false(n))
    case G.Empty{} D.D0{} Inr{x}:
      Empty.absurd(T.Le(1n+z, 0n), A.false_true(x))
    case G.One{+a, +p} D.D1{+e} Inr{x}:
      Empty.absurd(T.Le(1n+z, e), A.false_true(x))
    case G.Two{+a, +p, +b, +q} D.D2{+e, +f} Inr{x}:
      Empty.absurd(T.Le(1n+z, f), A.false_true(x))
    case G.Empty{} D.D1{+e} x:
      Empty.absurd(T.Le(1n+z, e), row)
    case G.Empty{} D.D2{+e, +f} x:
      Empty.absurd(T.Le(1n+z, f), row)
    case G.Empty{} D.D3{+e, +f, +h} x:
      Empty.absurd(T.Le(1n+z, h), row)
    case G.One{+a, +p} D.D0{} x:
      Empty.absurd(T.Le(1n+z, 0n), row)
    case G.One{+a, +p} D.D2{+e, +f} x:
      Empty.absurd(T.Le(1n+z, f), row)
    case G.One{+a, +p} D.D3{+e, +f, +h} x:
      Empty.absurd(T.Le(1n+z, h), row)
    case G.Two{+a, +p, +b, +q} D.D0{} x:
      Empty.absurd(T.Le(1n+z, 0n), row)
    case G.Two{+a, +p, +b, +q} D.D1{+e} x:
      Empty.absurd(T.Le(1n+z, e), row)
    case G.Two{+a, +p, +b, +q} D.D3{+e, +f, +h} x:
      Empty.absurd(T.Le(1n+z, h), row)
    case G.Three{+a, +p, +b, +q, +k, +r} D.D0{} x:
      Empty.absurd(T.Le(1n+z, 0n), row)
    case G.Three{+a, +p, +b, +q, +k, +r} D.D1{+e} x:
      Empty.absurd(T.Le(1n+z, e), row)
    case G.Three{+a, +p, +b, +q, +k, +r} D.D2{+e, +f} x:
      Empty.absurd(T.Le(1n+z, f), row)
