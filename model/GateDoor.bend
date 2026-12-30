import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as D
import ./Enter.bend as En
import ./GateBelt.bend as Gb
import ./Machine.bend as M
import ./Timing.bend as T

# The entrance of a belt: what an item that comes in, and a belt that lets one in or
# doesn't, say about the deadlines. Written by explore/gate/gen/gdoor.py.

# ---- Rows ----

def item_in(+o: U32, +v: Nat, +it: M.Item, +a: M.Item, +p: U32, +e: Nat, h: D.Item(o, v, it, a, p, e)) -> T.Below(p, M.one()):
  (x, y) = h
  (z, w) = y
  z

def three_in(+o: U32, +v: Nat, +c: Nat, +it: M.Item, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +k: M.Item, +r: U32, +e: Nat, +f: Nat, +h: Nat, row: D.Row(o, v, c, it, D.D3{e, f, h}, M.Three{a, p, b, q, k, r})) -> Gb.Inside(M.Three{a, p, b, q, k, r}):
  (x, r1) = row
  (y, r2) = r1
  (z, r3) = r2
  (item_in(o, v, it, a, p, e, x), (item_in(o, v, it, b, q, f, y), item_in(o, v, it, k, r, h, z)))

def inside_of(load: M.Load, d: D.Due, +o: U32, +v: Nat, +c: Nat, +it: M.Item, +row: D.Row(o, v, c, it, d, load)) -> Gb.Inside(load):
  match load d:
    case M.Empty{} D.D0{}:
      Unit{}
    case M.Empty{} D.D1{+e}:
      Empty.absurd(Gb.Inside(M.Empty{}), row)
    case M.Empty{} D.D2{+e, +f}:
      Empty.absurd(Gb.Inside(M.Empty{}), row)
    case M.Empty{} D.D3{+e, +f, +h}:
      Empty.absurd(Gb.Inside(M.Empty{}), row)
    case M.One{+a, +p} D.D0{}:
      Empty.absurd(Gb.Inside(M.One{a, p}), row)
    case M.One{+a, +p} D.D1{+e}:
      item_in(o, v, it, a, p, e, row)
    case M.One{+a, +p} D.D2{+e, +f}:
      Empty.absurd(Gb.Inside(M.One{a, p}), row)
    case M.One{+a, +p} D.D3{+e, +f, +h}:
      Empty.absurd(Gb.Inside(M.One{a, p}), row)
    case M.Two{+a, +p, +b, +q} D.D0{}:
      Empty.absurd(Gb.Inside(M.Two{a, p, b, q}), row)
    case M.Two{+a, +p, +b, +q} D.D1{+e}:
      Empty.absurd(Gb.Inside(M.Two{a, p, b, q}), row)
    case M.Two{+a, +p, +b, +q} D.D2{+e, +f}:
      (item_in(o, v, it, a, p, e, D.item1(o, v, c, it, a, p, b, q, e, f, row)), item_in(o, v, it, b, q, f, D.item2(o, v, c, it, a, p, b, q, e, f, row)))
    case M.Two{+a, +p, +b, +q} D.D3{+e, +f, +h}:
      Empty.absurd(Gb.Inside(M.Two{a, p, b, q}), row)
    case M.Three{+a, +p, +b, +q, +k, +r} D.D0{}:
      Empty.absurd(Gb.Inside(M.Three{a, p, b, q, k, r}), row)
    case M.Three{+a, +p, +b, +q, +k, +r} D.D1{+e}:
      Empty.absurd(Gb.Inside(M.Three{a, p, b, q, k, r}), row)
    case M.Three{+a, +p, +b, +q, +k, +r} D.D2{+e, +f}:
      Empty.absurd(Gb.Inside(M.Three{a, p, b, q, k, r}), row)
    case M.Three{+a, +p, +b, +q, +k, +r} D.D3{+e, +f, +h}:
      three_in(o, v, c, it, a, p, b, q, k, r, e, f, h, row)

# ---- The gaps after an item came in ----

def apart_more(load: M.Load, +next: M.Load, +o: U32, +g: U32, +gg: U32, +qq: U32, +pp: U32, +mk: Gb.Marks(o, g, gg, qq, pp), +it: M.Item, +x: Gb.Apart(gg, qq, pp, load), +in: {M.push(load, it, 0) == Some{next} : Maybe<&2, M.Load>}) -> Gb.Apart(gg, qq, pp, next):
  match load:
    case M.Empty{}:
      %En.unsome(M.One{it, 0}, next, in) : Gb.Apart(gg, qq, pp, _)
      Unit{}
    case M.One{+a, +p}:
      %En.unsome(M.Two{a, p, it, 0}, next, in) : Gb.Apart(gg, qq, pp, _)
      (T.below_trans(0, gg, qq, Gb.marks_zero(o, g, gg, qq, pp, mk), Gb.marks_order(o, g, gg, qq, pp, mk)), Inl{Gb.marks_zero(o, g, gg, qq, pp, mk)})
    case M.Two{+a, +p, +b, +q}:
      %En.unsome(M.Three{a, p, b, q, it, 0}, next, in) : Gb.Apart(gg, qq, pp, _)
      (x, Gb.marks_zero(o, g, gg, qq, pp, mk))
    case M.Three{+a, +p, +b, +q, +k, +r}:
      Empty.absurd(Gb.Apart(gg, qq, pp, next), En.full_no(next, in))

# ---- An open entrance: the items are further than the row says ----

# f visits from the first gap to the end, e from two gaps.
def Room(+o: U32, +g: U32, +pp: U32, +v: Nat, +c: Nat, +e: Nat, +f: Nat) -> Data:
  M.Both(T.Le(T.val(o), Nat.add(T.val(g), Nat.mul(f, v))), M.Both(T.Le(T.val(o), Nat.add(T.val(pp), Nat.mul(e, v))), T.Le(Nat.add(e, c), f)))

def room_last(+o: U32, +g: U32, +pp: U32, +v: Nat, +c: Nat, +e: Nat, +f: Nat, all: Room(o, g, pp, v, c, e, f)) -> T.Le(T.val(o), Nat.add(T.val(g), Nat.mul(f, v))):
  (x0, (x1, x2)) = all
  x0

def room_first(+o: U32, +g: U32, +pp: U32, +v: Nat, +c: Nat, +e: Nat, +f: Nat, all: Room(o, g, pp, v, c, e, f)) -> T.Le(T.val(o), Nat.add(T.val(pp), Nat.mul(e, v))):
  (x0, (x1, x2)) = all
  x1

def room_apart(+o: U32, +g: U32, +pp: U32, +v: Nat, +c: Nat, +e: Nat, +f: Nat, all: Room(o, g, pp, v, c, e, f)) -> T.Le(Nat.add(e, c), f):
  (x0, (x1, x2)) = all
  x2

# One item with f to go, or two with e and f.
def Tight(+o: U32, +v: Nat, +c: Nat, +it: M.Item, +e: Nat, +f: Nat, +load: M.Load, +d: D.Due) -> Data:
  Sigma<&2, &2, D.Due, +d2 => M.Both(D.Row(o, v, c, it, d2, load), M.Both({D.many(d2) == D.many(d) : Nat}, M.Both(T.Le(D.rear(d2), f), T.Le(D.many(d2), 2n))))>

def over(+x: U32, +y: U32, +z: Nat, +a: T.Below(x, y), +b: T.Le(z, T.val(x))) -> T.Le(z, T.val(y)):
  A.le_trans(z, T.val(x), T.val(y), b, T.le_val(x, y, a))

def from_gap(+o: U32, +g: U32, +pp: U32, +v: Nat, +c: Nat, +e: Nat, +f: Nat, +rm: Room(o, g, pp, v, c, e, f), +p: U32, +h: T.Le(T.val(g), T.val(p))) -> D.Near(o, p, Nat.mul(f, v)):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{3n}, T.V{1n}}, T.Claim{T.V{0n}, T.Plus{T.V{3n}, T.V{2n}}}], [T.val(o), T.val(p), Nat.mul(f, v), T.val(g)], (h, (room_last(o, g, pp, v, c, e, f, rm), Unit{})), {==})

def from_two(+o: U32, +g: U32, +pp: U32, +v: Nat, +c: Nat, +e: Nat, +f: Nat, +rm: Room(o, g, pp, v, c, e, f), +p: U32, +h: T.Le(T.val(pp), T.val(p))) -> D.Near(o, p, Nat.mul(e, v)):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{3n}, T.V{1n}}, T.Claim{T.V{0n}, T.Plus{T.V{3n}, T.V{2n}}}], [T.val(o), T.val(p), Nat.mul(e, v), T.val(pp)], (h, (room_first(o, g, pp, v, c, e, f, rm), Unit{})), {==})

def gap_as(+g: U32, +j: {M.gap() == g : U32}, +x: U32, +h: {U32.is_le(M.gap(), x) == True{} : Bool}) -> T.Le(T.val(g), T.val(x)):
  T.le_val(g, x, (%j : T.Below(_, x)
    h))

def not_low(+g: U32, +gg: U32, +q: U32, +z: Nat, +un: T.Le(1n+T.val(gg), T.val(g)), +a: T.Below(q, gg), +b: T.Le(T.val(g), T.val(q)), -R: Data) -> R:
  Empty.absurd(R, A.false_true(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Claim{T.V{2n}, T.V{0n}}, T.Claim{T.V{1n}, T.V{2n}}], [T.val(gg), T.val(g), T.val(q)], (un, (T.le_val(q, gg, a), (b, Unit{}))), {==})))

def item_to(+o: U32, +v: Nat, +it: M.Item, +a: M.Item, +p: U32, +e: Nat, +f: Nat, h: D.Item(o, v, it, a, p, e), +n: D.Near(o, p, Nat.mul(f, v))) -> D.Item(o, v, it, a, p, f):
  (x, y) = h
  (z, w) = y
  (x, (z, n))

def tight_two(+o: U32, +g: U32, +gg: U32, +qq: U32, +pp: U32, +mk: Gb.Marks(o, g, gg, qq, pp), +v: Nat, +c: Nat, +it: M.Item, +e: Nat, +f: Nat, +rm: Room(o, g, pp, v, c, e, f), +a: M.Item, +p: U32, +b: M.Item, +q: U32, +e0: Nat, +f0: Nat,
  +row: D.Row(o, v, c, it, D.D2{e0, f0}, M.Two{a, p, b, q}), +hq: T.Le(T.val(g), T.val(q)), x: Either<&2, &2, T.Below(q, gg), T.Le(T.val(pp), T.val(p))>) -> Tight(o, v, c, it, e, f, M.Two{a, p, b, q}, D.D2{e0, f0}):
  match x:
    case Inl{+h}:
      not_low(g, gg, q, 0n, Gb.marks_under(o, g, gg, qq, pp, mk), h, hq, Tight(o, v, c, it, e, f, M.Two{a, p, b, q}, D.D2{e0, f0}))
    case Inr{+h}:
      (D.D2{e, f}, ((item_to(o, v, it, a, p, e0, e, D.item1(o, v, c, it, a, p, b, q, e0, f0, row), from_two(o, g, pp, v, c, e, f, rm, p, h)), (item_to(o, v, it, b, q, f0, f, D.item2(o, v, c, it, a, p, b, q, e0, f0, row), from_gap(o, g, pp, v, c, e, f, rm, q, hq)), room_apart(o, g, pp, v, c, e, f, rm))),
        ({==}, (A.le_refl(f), {==}))))

def tight(load: M.Load, d: D.Due, +o: U32, +g: U32, +gg: U32, +qq: U32, +pp: U32, +mk: Gb.Marks(o, g, gg, qq, pp), +v: Nat, +c: Nat, +it: M.Item, +e2: Nat, +f2: Nat, +rm: Room(o, g, pp, v, c, e2, f2), +row: D.Row(o, v, c, it, d, load),
  +x: Gb.Apart(gg, qq, pp, load), +up: {U32.is_le(M.gap(), D.lowest(load)) == True{} : Bool}) -> Tight(o, v, c, it, e2, f2, load, d):
  match load d:
    case M.Empty{} D.D0{}:
      (D.D0{}, (Unit{}, ({==}, (A.zero_le(f2), {==}))))
    case M.Empty{} D.D1{+e}:
      Empty.absurd(Tight(o, v, c, it, e2, f2, M.Empty{}, D.D1{e}), row)
    case M.Empty{} D.D2{+e, +f}:
      Empty.absurd(Tight(o, v, c, it, e2, f2, M.Empty{}, D.D2{e, f}), row)
    case M.Empty{} D.D3{+e, +f, +h}:
      Empty.absurd(Tight(o, v, c, it, e2, f2, M.Empty{}, D.D3{e, f, h}), row)
    case M.One{+a, +p} D.D0{}:
      Empty.absurd(Tight(o, v, c, it, e2, f2, M.One{a, p}, D.D0{}), row)
    case M.One{+a, +p} D.D1{+e}:
      (D.D1{f2}, (item_to(o, v, it, a, p, e, f2, row, from_gap(o, g, pp, v, c, e2, f2, rm, p, gap_as(g, Gb.marks_gap(o, g, gg, qq, pp, mk), p, up))), ({==}, (A.le_refl(f2), {==}))))
    case M.One{+a, +p} D.D2{+e, +f}:
      Empty.absurd(Tight(o, v, c, it, e2, f2, M.One{a, p}, D.D2{e, f}), row)
    case M.One{+a, +p} D.D3{+e, +f, +h}:
      Empty.absurd(Tight(o, v, c, it, e2, f2, M.One{a, p}, D.D3{e, f, h}), row)
    case M.Two{+a, +p, +b, +q} D.D0{}:
      Empty.absurd(Tight(o, v, c, it, e2, f2, M.Two{a, p, b, q}, D.D0{}), row)
    case M.Two{+a, +p, +b, +q} D.D1{+e}:
      Empty.absurd(Tight(o, v, c, it, e2, f2, M.Two{a, p, b, q}, D.D1{e}), row)
    case M.Two{+a, +p, +b, +q} D.D2{+e, +f}:
      tight_two(o, g, gg, qq, pp, mk, v, c, it, e2, f2, rm, a, p, b, q, e, f, row, gap_as(g, Gb.marks_gap(o, g, gg, qq, pp, mk), q, T.below_trans(M.gap(), M.lower(p, q), q, up, D.lower_right(p, q, U32.is_lt(q, p), {==}))), D.snd(T.Below(q, qq), Either<&2, &2, T.Below(q, gg), T.Le(T.val(pp), T.val(p))>, x))
    case M.Two{+a, +p, +b, +q} D.D3{+e, +f, +h}:
      Empty.absurd(Tight(o, v, c, it, e2, f2, M.Two{a, p, b, q}, D.D3{e, f, h}), row)
    case M.Three{+a, +p, +b, +q, +k, +r} D.D0{}:
      Empty.absurd(Tight(o, v, c, it, e2, f2, M.Three{a, p, b, q, k, r}, D.D0{}), row)
    case M.Three{+a, +p, +b, +q, +k, +r} D.D1{+e}:
      Empty.absurd(Tight(o, v, c, it, e2, f2, M.Three{a, p, b, q, k, r}, D.D1{e}), row)
    case M.Three{+a, +p, +b, +q, +k, +r} D.D2{+e, +f}:
      Empty.absurd(Tight(o, v, c, it, e2, f2, M.Three{a, p, b, q, k, r}, D.D2{e, f}), row)
    case M.Three{+a, +p, +b, +q, +k, +r} D.D3{+e, +f, +h}:
      not_low(g, gg, r, 0n, Gb.marks_under(o, g, gg, qq, pp, mk), D.snd(Gb.Spaced(gg, qq, pp, p, q), T.Below(r, gg), x), gap_as(g, Gb.marks_gap(o, g, gg, qq, pp, mk), r, T.below_trans(M.gap(), M.lower(M.lower(p, q), r), r, up, D.lower_right(M.lower(p, q), r, U32.is_lt(r, M.lower(p, q)), {==}))), Tight(o, v, c, it, e2, f2, M.Three{a, p, b, q, k, r}, D.D3{e, f, h}))

# ---- An item that comes in at y, 1 + j2 visits from the end ----

def Comes(+o: U32, +v: Nat, +c: Nat, +it: M.Item, +j: Nat, +j2: Nat, +d: D.Due, +load: M.Load) -> Data:
  M.Both(D.Row(o, v, c, it, En.added(d, c, j2), load), M.Both({D.many(En.added(d, c, j2)) == 1n+D.many(d) : Nat},
    M.Both(T.Le(D.rear(En.added(d, c, j2)), 1n+D.roof(D.many(En.added(d, c, j2)), j, c)), En.Grown(c, j2, D.rear(d), D.rear(En.added(d, c, j2))))))

def fits_at(+o: U32, +v: Nat, +c: Nat, +it: M.Item, +y: U32, +j2: Nat, +f: Nat, +ty: T.Below(y, M.one()), +n: D.Near(o, y, Nat.mul(1n+j2, v)), +h: T.Le(1n+j2, f)) -> D.Item(o, v, it, it, y, f):
  ({==}, (ty, A.le_trans(T.val(o), Nat.add(T.val(y), Nat.mul(1n+j2, v)), Nat.add(T.val(y), Nat.mul(f, v)), n,
    A.add_le_add_l(T.val(y), Nat.mul(1n+j2, v), Nat.mul(f, v), A.mul_le_mul_r(1n+j2, f, v, h)))))

def tall_to(+n: Nat, +c: Nat, +j: Nat, +j2: Nat, +e: Nat, +f: Nat, +jj: T.Le(j2, j), +t: T.Le(e, 1n+n), +jn: T.Le(j, n), g: En.Grown(c, j2, e, f)) -> T.Le(f, 1n+Nat.add(n, c)):
  match g:
    case Inl{h}:
      T.lin(T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.Plus{T.V{1n}, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.V{3n}}}, T.Claim{T.V{3n}, T.V{4n}}, T.Claim{T.V{4n}, T.V{1n}}], [f, n, c, j2, j], (h, (jj, (jn, Unit{}))), {==})
    case Inr{h}:
      T.lin(T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.Plus{T.V{1n}, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{3n}, T.V{2n}}}, T.Claim{T.V{3n}, T.Plus{T.K{1n}, T.V{1n}}}], [f, n, c, e], (h, (t, Unit{})), {==})

def comes_one(+o: U32, +v: Nat, +c: Nat, +j: Nat, +j2: Nat, +it: M.Item, +y: U32, +a: M.Item, +p: U32, +e: Nat, +ty: T.Below(y, M.one()), +n: D.Near(o, y, Nat.mul(1n+j2, v)), +jj: T.Le(j2, j), +row: D.Item(o, v, it, a, p, e), +t: T.Le(e, 1n+j)) -> Comes(o, v, c, it, j, j2, D.D1{e}, M.Two{a, p, it, y}):
  +gm = {En.greater_of(Nat.is_le(1n+j2, Nat.add(e, c)), 1n+j2, Nat.add(e, c), {==}) : M.Both(M.Both(T.Le(1n+j2, En.greater(1n+j2, Nat.add(e, c))), T.Le(Nat.add(e, c), En.greater(1n+j2, Nat.add(e, c)))), Either<&2, &2, {En.greater(1n+j2, Nat.add(e, c)) == 1n+j2 : Nat}, {En.greater(1n+j2, Nat.add(e, c)) == Nat.add(e, c) : Nat}>)}
  +gw = {En.grown(c, j2, e, En.greater(1n+j2, Nat.add(e, c)), gm) : En.Grown(c, j2, e, En.greater(1n+j2, Nat.add(e, c)))}
  ((row, (fits_at(o, v, c, it, y, j2, En.greater(1n+j2, Nat.add(e, c)), ty, n, En.over_a(1n+j2, Nat.add(e, c), gm)), En.over_b(1n+j2, Nat.add(e, c), gm))), ({==}, (tall_to(j, c, j, j2, e, En.greater(1n+j2, Nat.add(e, c)), jj, t, A.le_refl(j), gw), gw)))

def comes_two(+o: U32, +v: Nat, +c: Nat, +j: Nat, +j2: Nat, +it: M.Item, +y: U32, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +e: Nat, +f: Nat, +ty: T.Below(y, M.one()), +n: D.Near(o, y, Nat.mul(1n+j2, v)), +jj: T.Le(j2, j), +row: D.Row(o, v, c, it, D.D2{e, f}, M.Two{a, p, b, q}), +t: T.Le(f, 1n+Nat.add(j, c))) ->
    Comes(o, v, c, it, j, j2, D.D2{e, f}, M.Three{a, p, b, q, it, y}):
  +gm = {En.greater_of(Nat.is_le(1n+j2, Nat.add(f, c)), 1n+j2, Nat.add(f, c), {==}) : M.Both(M.Both(T.Le(1n+j2, En.greater(1n+j2, Nat.add(f, c))), T.Le(Nat.add(f, c), En.greater(1n+j2, Nat.add(f, c)))), Either<&2, &2, {En.greater(1n+j2, Nat.add(f, c)) == 1n+j2 : Nat}, {En.greater(1n+j2, Nat.add(f, c)) == Nat.add(f, c) : Nat}>)}
  +gw = {En.grown(c, j2, f, En.greater(1n+j2, Nat.add(f, c)), gm) : En.Grown(c, j2, f, En.greater(1n+j2, Nat.add(f, c)))}
  ((D.item1(o, v, c, it, a, p, b, q, e, f, row), (D.item2(o, v, c, it, a, p, b, q, e, f, row), (fits_at(o, v, c, it, y, j2, En.greater(1n+j2, Nat.add(f, c)), ty, n, En.over_a(1n+j2, Nat.add(f, c), gm)),
      (D.gap2(o, v, c, it, a, p, b, q, e, f, row), En.over_b(1n+j2, Nat.add(f, c), gm))))), ({==}, (tall_to(Nat.add(j, c), c, j, j2, f, En.greater(1n+j2, Nat.add(f, c)), jj, t, A.le_add_r(j, c), gw), gw)))

def comes_none(+o: U32, +v: Nat, +c: Nat, +j: Nat, +j2: Nat, +it: M.Item, +y: U32, +ty: T.Below(y, M.one()), +n: D.Near(o, y, Nat.mul(1n+j2, v)), +jj: T.Le(j2, j)) -> Comes(o, v, c, it, j, j2, D.D0{}, M.One{it, y}):
  (fits_at(o, v, c, it, y, j2, 1n+j2, ty, n, A.le_refl(1n+j2)), ({==}, (jj, Inl{A.le_refl(1n+j2)})))

def comes_is(load: M.Load, d: D.Due, +next: M.Load, +o: U32, +v: Nat, +c: Nat, +j: Nat, +j2: Nat, +it: M.Item, +y: U32, +ty: T.Below(y, M.one()), +n: D.Near(o, y, Nat.mul(1n+j2, v)), +jj: T.Le(j2, j), +row: D.Row(o, v, c, it, d, load), +t: T.Le(D.rear(d), 1n+D.roof(D.many(d), j, c)), +in: {M.push(load, it, y) == Some{next} : Maybe<&2, M.Load>}) ->
    Comes(o, v, c, it, j, j2, d, next):
  match load d:
    case M.Empty{} D.D0{}:
      %En.unsome(M.One{it, y}, next, in) : Comes(o, v, c, it, j, j2, D.D0{}, _)
      comes_none(o, v, c, j, j2, it, y, ty, n, jj)
    case M.Empty{} D.D1{+e}:
      Empty.absurd(Comes(o, v, c, it, j, j2, D.D1{e}, next), row)
    case M.Empty{} D.D2{+e, +f}:
      Empty.absurd(Comes(o, v, c, it, j, j2, D.D2{e, f}, next), row)
    case M.Empty{} D.D3{+e, +f, +h}:
      Empty.absurd(Comes(o, v, c, it, j, j2, D.D3{e, f, h}, next), row)
    case M.One{+a, +p} D.D0{}:
      Empty.absurd(Comes(o, v, c, it, j, j2, D.D0{}, next), row)
    case M.One{+a, +p} D.D1{+e}:
      %En.unsome(M.Two{a, p, it, y}, next, in) : Comes(o, v, c, it, j, j2, D.D1{e}, _)
      comes_one(o, v, c, j, j2, it, y, a, p, e, ty, n, jj, row, t)
    case M.One{+a, +p} D.D2{+e, +f}:
      Empty.absurd(Comes(o, v, c, it, j, j2, D.D2{e, f}, next), row)
    case M.One{+a, +p} D.D3{+e, +f, +h}:
      Empty.absurd(Comes(o, v, c, it, j, j2, D.D3{e, f, h}, next), row)
    case M.Two{+a, +p, +b, +q} D.D0{}:
      Empty.absurd(Comes(o, v, c, it, j, j2, D.D0{}, next), row)
    case M.Two{+a, +p, +b, +q} D.D1{+e}:
      Empty.absurd(Comes(o, v, c, it, j, j2, D.D1{e}, next), row)
    case M.Two{+a, +p, +b, +q} D.D2{+e, +f}:
      %En.unsome(M.Three{a, p, b, q, it, y}, next, in) : Comes(o, v, c, it, j, j2, D.D2{e, f}, _)
      comes_two(o, v, c, j, j2, it, y, a, p, b, q, e, f, ty, n, jj, row, t)
    case M.Two{+a, +p, +b, +q} D.D3{+e, +f, +h}:
      Empty.absurd(Comes(o, v, c, it, j, j2, D.D3{e, f, h}, next), row)
    case M.Three{+a, +p, +b, +q, +k, +r} D.D0{}:
      Empty.absurd(Comes(o, v, c, it, j, j2, D.D0{}, next), row)
    case M.Three{+a, +p, +b, +q, +k, +r} D.D1{+e}:
      Empty.absurd(Comes(o, v, c, it, j, j2, D.D1{e}, next), row)
    case M.Three{+a, +p, +b, +q, +k, +r} D.D2{+e, +f}:
      Empty.absurd(Comes(o, v, c, it, j, j2, D.D2{e, f}, next), row)
    case M.Three{+a, +p, +b, +q, +k, +r} D.D3{+e, +f, +h}:
      Empty.absurd(Comes(o, v, c, it, j, j2, D.D3{e, f, h}, next), En.full_no(next, in))

# ---- What a belt that is seldom full lets in ----

# With z visits left at most, the side is open. sg: the side's gap.
def item_past(+o: U32, +sg: U32, +v: Nat, +z: Nat, +p: U32, +e: Nat, +js: {M.side_gap() == sg : U32}, +far: T.Le(Nat.add(1n+T.val(sg), Nat.mul(z, v)), T.val(o)), +le: T.Le(e, z), +n: D.Near(o, p, Nat.mul(e, v))) -> T.Under(M.side_gap(), p):
  %Equal.sym(U32, M.side_gap(), sg, js) : T.Under(_, p)
  T.val_lt(sg, p, T.lin(T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{2n}}, T.V{3n}}, T.Claim{T.V{3n}, T.Plus{T.V{1n}, T.V{4n}}}, T.Claim{T.V{4n}, T.V{2n}}], [T.val(sg), T.val(p), Nat.mul(z, v), T.val(o), Nat.mul(e, v)], (far, (n, (A.mul_le_mul_r(e, z, v, le), Unit{}))), {==}))

def under_pick(b: Bool, +s: U32, +x: U32, +y: U32, a: T.Under(s, x), c: T.Under(s, y)) -> T.Under(s, M.pick(b, y, x)):
  match b:
    case True{}:
      c
    case False{}:
      a

def three_past(+o: U32, +v: Nat, +c: Nat, +it: M.Item, +sg: U32, +z: Nat, +js: {M.side_gap() == sg : U32}, +far: T.Le(Nat.add(1n+T.val(sg), Nat.mul(z, v)), T.val(o)), +a: M.Item, +p: U32, +b: M.Item, +q: U32, +k: M.Item, +r: U32, +e: Nat, +f: Nat, +h: Nat,
  +row: D.Row(o, v, c, it, D.D3{e, f, h}, M.Three{a, p, b, q, k, r}), +le: T.Le(h, z)) -> {M.open(D.lowest(M.Three{a, p, b, q, k, r}), True{}) == True{} : Bool}:
  +i1 = {D.fst(D.Item(o, v, it, a, p, e), M.Both(D.Item(o, v, it, b, q, f), M.Both(D.Item(o, v, it, k, r, h), M.Both(T.Le(Nat.add(e, c), f), T.Le(Nat.add(f, c), h)))), row) : D.Item(o, v, it, a, p, e)}
  +t1 = {D.snd(D.Item(o, v, it, a, p, e), M.Both(D.Item(o, v, it, b, q, f), M.Both(D.Item(o, v, it, k, r, h), M.Both(T.Le(Nat.add(e, c), f), T.Le(Nat.add(f, c), h)))), row) : M.Both(D.Item(o, v, it, b, q, f), M.Both(D.Item(o, v, it, k, r, h), M.Both(T.Le(Nat.add(e, c), f), T.Le(Nat.add(f, c), h))))}
  +i2 = {D.fst(D.Item(o, v, it, b, q, f), M.Both(D.Item(o, v, it, k, r, h), M.Both(T.Le(Nat.add(e, c), f), T.Le(Nat.add(f, c), h))), t1) : D.Item(o, v, it, b, q, f)}
  +t2 = {D.snd(D.Item(o, v, it, b, q, f), M.Both(D.Item(o, v, it, k, r, h), M.Both(T.Le(Nat.add(e, c), f), T.Le(Nat.add(f, c), h))), t1) : M.Both(D.Item(o, v, it, k, r, h), M.Both(T.Le(Nat.add(e, c), f), T.Le(Nat.add(f, c), h)))}
  +i3 = {D.fst(D.Item(o, v, it, k, r, h), M.Both(T.Le(Nat.add(e, c), f), T.Le(Nat.add(f, c), h)), t2) : D.Item(o, v, it, k, r, h)}
  under_pick(U32.is_lt(r, M.lower(p, q)), M.side_gap(), M.lower(p, q), r, under_pick(U32.is_lt(q, p), M.side_gap(), p, q, item_past(o, sg, v, z, p, e, js, far, T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.V{3n}}, T.Claim{T.Plus{T.V{3n}, T.V{2n}}, T.V{4n}}, T.Claim{T.V{4n}, T.V{1n}}], [e, z, c, f, h], (D.gap3(o, v, c, it, a, p, b, q, k, r, e, f, h, row), (D.gap3b(o, v, c, it, a, p, b, q, k, r, e, f, h, row), (le, Unit{}))), {==}), D.item_near(o, v, it, a, p, e, i1)), item_past(o, sg, v, z, q, f, js, far, T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.V{3n}}, T.Claim{T.V{3n}, T.V{1n}}], [f, z, c, h], (D.gap3b(o, v, c, it, a, p, b, q, k, r, e, f, h, row), (le, Unit{})), {==}), D.item_near(o, v, it, b, q, f, i2))), item_past(o, sg, v, z, r, h, js, far, le, D.item_near(o, v, it, k, r, h, i3)))

def side_open(load: M.Load, d: D.Due, +o: U32, +v: Nat, +c: Nat, +it: M.Item, +sg: U32, +z: Nat, +js: {M.side_gap() == sg : U32}, +far: T.Le(Nat.add(1n+T.val(sg), Nat.mul(z, v)), T.val(o)), +row: D.Row(o, v, c, it, d, load), +le: T.Le(D.rear(d), z)) ->
    {M.open(D.lowest(load), True{}) == True{} : Bool}:
  match load d:
    case M.Empty{} D.D0{}:
      {==}
    case M.Empty{} D.D1{+e}:
      Empty.absurd({M.open(D.lowest(M.Empty{}), True{}) == True{} : Bool}, row)
    case M.Empty{} D.D2{+e, +f}:
      Empty.absurd({M.open(D.lowest(M.Empty{}), True{}) == True{} : Bool}, row)
    case M.Empty{} D.D3{+e, +f, +h}:
      Empty.absurd({M.open(D.lowest(M.Empty{}), True{}) == True{} : Bool}, row)
    case M.One{+a, +p} D.D0{}:
      Empty.absurd({M.open(D.lowest(M.One{a, p}), True{}) == True{} : Bool}, row)
    case M.One{+a, +p} D.D1{+e}:
      item_past(o, sg, v, z, p, e, js, far, le, D.item_near(o, v, it, a, p, e, row))
    case M.One{+a, +p} D.D2{+e, +f}:
      Empty.absurd({M.open(D.lowest(M.One{a, p}), True{}) == True{} : Bool}, row)
    case M.One{+a, +p} D.D3{+e, +f, +h}:
      Empty.absurd({M.open(D.lowest(M.One{a, p}), True{}) == True{} : Bool}, row)
    case M.Two{+a, +p, +b, +q} D.D0{}:
      Empty.absurd({M.open(D.lowest(M.Two{a, p, b, q}), True{}) == True{} : Bool}, row)
    case M.Two{+a, +p, +b, +q} D.D1{+e}:
      Empty.absurd({M.open(D.lowest(M.Two{a, p, b, q}), True{}) == True{} : Bool}, row)
    case M.Two{+a, +p, +b, +q} D.D2{+e, +f}:
      under_pick(U32.is_lt(q, p), M.side_gap(), p, q, item_past(o, sg, v, z, p, e, js, far, T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.V{3n}}, T.Claim{T.V{3n}, T.V{1n}}], [e, z, c, f], (D.gap2(o, v, c, it, a, p, b, q, e, f, row), (le, Unit{})), {==}), D.item_near(o, v, it, a, p, e, D.item1(o, v, c, it, a, p, b, q, e, f, row))), item_past(o, sg, v, z, q, f, js, far, le, D.item_near(o, v, it, b, q, f, D.item2(o, v, c, it, a, p, b, q, e, f, row))))
    case M.Two{+a, +p, +b, +q} D.D3{+e, +f, +h}:
      Empty.absurd({M.open(D.lowest(M.Two{a, p, b, q}), True{}) == True{} : Bool}, row)
    case M.Three{+a, +p, +b, +q, +k, +r} D.D0{}:
      Empty.absurd({M.open(D.lowest(M.Three{a, p, b, q, k, r}), True{}) == True{} : Bool}, row)
    case M.Three{+a, +p, +b, +q, +k, +r} D.D1{+e}:
      Empty.absurd({M.open(D.lowest(M.Three{a, p, b, q, k, r}), True{}) == True{} : Bool}, row)
    case M.Three{+a, +p, +b, +q, +k, +r} D.D2{+e, +f}:
      Empty.absurd({M.open(D.lowest(M.Three{a, p, b, q, k, r}), True{}) == True{} : Bool}, row)
    case M.Three{+a, +p, +b, +q, +k, +r} D.D3{+e, +f, +h}:
      three_past(o, v, c, it, sg, z, js, far, a, p, b, q, k, r, e, f, h, row, le)

# An open side is an open end.
def gaps() -> T.Below(M.gap(), M.side_gap()):
  {==}

def end_open(+low: U32, +h: {M.open(low, True{}) == True{} : Bool}) -> {M.open(low, False{}) == True{} : Bool}:
  T.below_trans(M.gap(), M.side_gap(), low, gaps(), T.lt_le(M.side_gap(), low, h))

def refused_low(b: Bool, +load: M.Load, +it: M.Item, +y: U32, +low: U32, +h: {b == True{} : Bool}, +no: {B.taken(B.belt_in(Bool.and(b, True{}), load, it, y, low)) == False{} : Bool}) -> {B.taken(B.belted(M.push(load, it, y), low)) == False{} : Bool}:
  match b:
    case True{}:
      no
    case False{}:
      Empty.absurd({B.taken(B.belted(M.push(load, it, y), low)) == False{} : Bool}, A.false_true(h))

# No room for a fourth: the last has 2c or more to go.
def full_far(load: M.Load, d: D.Due, +o: U32, +v: Nat, +c: Nat, +it: M.Item, +y: U32, +low: U32, +row: D.Row(o, v, c, it, d, load), +no: {B.taken(B.belted(M.push(load, it, y), low)) == False{} : Bool}) -> T.Le(Nat.add(c, c), D.rear(d)):
  match load d:
    case M.Empty{} D.D0{}:
      Empty.absurd(T.Le(Nat.add(c, c), 0n), A.true_false(no))
    case M.Empty{} D.D1{+e}:
      Empty.absurd(T.Le(Nat.add(c, c), D.rear(D.D1{e})), row)
    case M.Empty{} D.D2{+e, +f}:
      Empty.absurd(T.Le(Nat.add(c, c), D.rear(D.D2{e, f})), row)
    case M.Empty{} D.D3{+e, +f, +h}:
      Empty.absurd(T.Le(Nat.add(c, c), D.rear(D.D3{e, f, h})), row)
    case M.One{+a, +p} D.D0{}:
      Empty.absurd(T.Le(Nat.add(c, c), D.rear(D.D0{})), row)
    case M.One{+a, +p} D.D1{+e}:
      Empty.absurd(T.Le(Nat.add(c, c), e), A.true_false(no))
    case M.One{+a, +p} D.D2{+e, +f}:
      Empty.absurd(T.Le(Nat.add(c, c), D.rear(D.D2{e, f})), row)
    case M.One{+a, +p} D.D3{+e, +f, +h}:
      Empty.absurd(T.Le(Nat.add(c, c), D.rear(D.D3{e, f, h})), row)
    case M.Two{+a, +p, +b, +q} D.D0{}:
      Empty.absurd(T.Le(Nat.add(c, c), D.rear(D.D0{})), row)
    case M.Two{+a, +p, +b, +q} D.D1{+e}:
      Empty.absurd(T.Le(Nat.add(c, c), D.rear(D.D1{e})), row)
    case M.Two{+a, +p, +b, +q} D.D2{+e, +f}:
      Empty.absurd(T.Le(Nat.add(c, c), f), A.true_false(no))
    case M.Two{+a, +p, +b, +q} D.D3{+e, +f, +h}:
      Empty.absurd(T.Le(Nat.add(c, c), D.rear(D.D3{e, f, h})), row)
    case M.Three{+a, +p, +b, +q, +k, +r} D.D0{}:
      Empty.absurd(T.Le(Nat.add(c, c), D.rear(D.D0{})), row)
    case M.Three{+a, +p, +b, +q, +k, +r} D.D1{+e}:
      Empty.absurd(T.Le(Nat.add(c, c), D.rear(D.D1{e})), row)
    case M.Three{+a, +p, +b, +q, +k, +r} D.D2{+e, +f}:
      Empty.absurd(T.Le(Nat.add(c, c), D.rear(D.D2{e, f})), row)
    case M.Three{+a, +p, +b, +q, +k, +r} D.D3{+e, +f, +h}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{0n}}, T.V{1n}}, [T.Claim{T.Plus{T.V{2n}, T.V{0n}}, T.V{3n}}, T.Claim{T.Plus{T.V{3n}, T.V{0n}}, T.V{1n}}], [c, h, e, f], (D.gap3(o, v, c, it, a, p, b, q, k, r, e, f, h, row), (D.gap3b(o, v, c, it, a, p, b, q, k, r, e, f, h, row), Unit{})), {==})

