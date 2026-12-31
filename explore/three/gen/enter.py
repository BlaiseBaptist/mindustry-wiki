import sys; sys.path.insert(0,'.')
from stock import L
env={'fv':'Nat.mul(f, v)','o':'T.val(o)','p':'T.val(p)','g':'T.val(g)'}
out='''import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as D
import ./Machine.bend as M
import ./Timing.bend as T

# A new item on a belt (Machine.push): the deadlines of Drift.bend after it, and
# what a belt that lets no item in says about them. For any print.

def greater(+x: Nat, +y: Nat) -> Nat:
  D.least(Nat.is_le(x, y), y, x)

def greater_of(b: Bool, +x: Nat, +y: Nat, +e: {Nat.is_le(x, y) == b : Bool}) ->
    M.Both(M.Both(T.Le(x, D.least(b, y, x)), T.Le(y, D.least(b, y, x))), Either<&2, &2, {D.least(b, y, x) == x : Nat}, {D.least(b, y, x) == y : Nat}>):
  match b:
    case True{}:
      ((e, A.le_refl(y)), Inr{{==}})
    case False{}:
      ((A.le_refl(x), A.lt_le(y, x, A.lt_of_le_false(x, y, e))), Inl{{==}})

# The new item is the last: 1 + j visits from anywhere on the belt, c after the one before.
def added(d: D.Due, +c: Nat, +j: Nat) -> D.Due:
  match d:
    case D.D0{}:
      D.D1{1n+j}
    case D.D1{+e}:
      D.D2{e, greater(1n+j, Nat.add(e, c))}
    case D.D2{+e, +f}:
      D.D3{e, f, greater(1n+j, Nat.add(f, c))}
    case o:
      o

# The last deadline is that of a lone item, or c more than before.
def Grown(+c: Nat, +j: Nat, +e: Nat, +f: Nat) -> Data:
  Either<&2, &2, T.Le(f, 1n+j), T.Le(f, Nat.add(e, c))>

def grown(+c: Nat, +j: Nat, +e: Nat, +f: Nat, g: M.Both(M.Both(T.Le(1n+j, f), T.Le(Nat.add(e, c), f)), Either<&2, &2, {f == 1n+j : Nat}, {f == Nat.add(e, c) : Nat}>)) ->
    Grown(c, j, e, f):
  (a, b) = g
  match b:
    case Inl{q}:
      Inl{A.le_of_eq(f, 1n+j, q)}
    case Inr{q}:
      Inr{A.le_of_eq(f, Nat.add(e, c), q)}

def far_enough(+o: U32, +v: Nat, +c: Nat, +j: Nat, +it: M.Item, +y: U32, +f: Nat, +wide: D.Wide(o, v, c, j), +ty: T.Below(y, M.one()), +h: T.Le(1n+j, f)) ->
    D.Item(o, v, it, it, y, f):
  ({==}, (ty, A.le_trans(T.val(o), Nat.add(T.val(y), Nat.mul(1n+j, v)), Nat.add(T.val(y), Nat.mul(f, v)), D.afar(o, y, v, c, j, wide),
    A.add_le_add_l(T.val(y), Nat.mul(1n+j, v), Nat.mul(f, v), A.mul_le_mul_r(1n+j, f, v, h)))))

# What an entry gives, in one piece.
def Entered(+o: U32, +v: Nat, +c: Nat, +j: Nat, +it: M.Item, +d: D.Due, +load: M.Load) -> Data:
  M.Both(D.Row(o, v, c, it, added(d, c, j), load), M.Both({D.many(added(d, c, j)) == 1n+D.many(d) : Nat},
    M.Both(T.Le(D.rear(added(d, c, j)), 1n+D.roof(D.many(added(d, c, j)), j, c)), Grown(c, j, D.rear(d), D.rear(added(d, c, j))))))

def tall_one(+e: Nat, +c: Nat, +j: Nat, +t: T.Le(e, 1n+j), g: Grown(c, j, e, greater(1n+j, Nat.add(e, c)))) -> T.Le(greater(1n+j, Nat.add(e, c)), 1n+Nat.add(j, c)):
  match g:
    case Inl{h}:
      '''+L("m <= 1+j+c",[("m <= 1+j","h")],{'m':'greater(1n+j, Nat.add(e, c))'})+'''
    case Inr{h}:
      '''+L("m <= 1+j+c",[("m <= e+c","h"),("e <= 1+j","t")],{'m':'greater(1n+j, Nat.add(e, c))'})+'''

def tall_two(+f: Nat, +c: Nat, +j: Nat, +t: T.Le(f, 1n+Nat.add(j, c)), g: Grown(c, j, f, greater(1n+j, Nat.add(f, c)))) -> T.Le(greater(1n+j, Nat.add(f, c)), 1n+Nat.add(Nat.add(j, c), c)):
  match g:
    case Inl{h}:
      '''+L("m <= 1+(j+c)+c",[("m <= 1+j","h")],{'m':'greater(1n+j, Nat.add(f, c))'})+'''
    case Inr{h}:
      '''+L("m <= 1+(j+c)+c",[("m <= f+c","h"),("f <= 1+j+c","t")],{'m':'greater(1n+j, Nat.add(f, c))'})+'''

def enter_none(+o: U32, +v: Nat, +c: Nat, +j: Nat, +it: M.Item, +y: U32, +wide: D.Wide(o, v, c, j), +ty: T.Below(y, M.one())) -> Entered(o, v, c, j, it, D.D0{}, M.One{it, y}):
  (far_enough(o, v, c, j, it, y, 1n+j, wide, ty, A.le_refl(1n+j)), ({==}, (A.le_refl(1n+j), Inl{A.le_refl(1n+j)})))

def enter_one(+o: U32, +v: Nat, +c: Nat, +j: Nat, +it: M.Item, +y: U32, +a: M.Item, +p: U32, +e: Nat, +wide: D.Wide(o, v, c, j), +ty: T.Below(y, M.one()),
  +row: D.Item(o, v, it, a, p, e), +t: T.Le(e, 1n+j)) -> Entered(o, v, c, j, it, D.D1{e}, M.Two{a, p, it, y}):
  +g = {greater_of(Nat.is_le(1n+j, Nat.add(e, c)), 1n+j, Nat.add(e, c), {==}) : M.Both(M.Both(T.Le(1n+j, greater(1n+j, Nat.add(e, c))), T.Le(Nat.add(e, c), greater(1n+j, Nat.add(e, c)))),
    Either<&2, &2, {greater(1n+j, Nat.add(e, c)) == 1n+j : Nat}, {greater(1n+j, Nat.add(e, c)) == Nat.add(e, c) : Nat}>)}
  +gr = {grown(c, j, e, greater(1n+j, Nat.add(e, c)), g) : Grown(c, j, e, greater(1n+j, Nat.add(e, c)))}
  ((row, (far_enough(o, v, c, j, it, y, greater(1n+j, Nat.add(e, c)), wide, ty, over_a(1n+j, Nat.add(e, c), g)), over_b(1n+j, Nat.add(e, c), g))),
    ({==}, (tall_one(e, c, j, t, gr), gr)))

def enter_two(+o: U32, +v: Nat, +c: Nat, +j: Nat, +it: M.Item, +y: U32, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +e: Nat, +f: Nat, +wide: D.Wide(o, v, c, j), +ty: T.Below(y, M.one()),
  +row: M.Both(D.Item(o, v, it, a, p, e), M.Both(D.Item(o, v, it, b, q, f), T.Le(Nat.add(e, c), f))), +t: T.Le(f, 1n+Nat.add(j, c))) ->
    Entered(o, v, c, j, it, D.D2{e, f}, M.Three{a, p, b, q, it, y}):
  +g = {greater_of(Nat.is_le(1n+j, Nat.add(f, c)), 1n+j, Nat.add(f, c), {==}) : M.Both(M.Both(T.Le(1n+j, greater(1n+j, Nat.add(f, c))), T.Le(Nat.add(f, c), greater(1n+j, Nat.add(f, c)))),
    Either<&2, &2, {greater(1n+j, Nat.add(f, c)) == 1n+j : Nat}, {greater(1n+j, Nat.add(f, c)) == Nat.add(f, c) : Nat}>)}
  +gr = {grown(c, j, f, greater(1n+j, Nat.add(f, c)), g) : Grown(c, j, f, greater(1n+j, Nat.add(f, c)))}
  ((D.item1(o, v, c, it, a, p, b, q, e, f, row), (D.item2(o, v, c, it, a, p, b, q, e, f, row),
      (far_enough(o, v, c, j, it, y, greater(1n+j, Nat.add(f, c)), wide, ty, over_a(1n+j, Nat.add(f, c), g)), (D.gap2(o, v, c, it, a, p, b, q, e, f, row), over_b(1n+j, Nat.add(f, c), g))))),
    ({==}, (tall_two(f, c, j, t, gr), gr)))

# The item is on the belt.
law enter_is:
  for load: M.Load
  for d: D.Due
  for +next: M.Load
  for +o: U32
  for +v: Nat
  for +c: Nat
  for +j: Nat
  for +it: M.Item
  for +y: U32
  for +wide: D.Wide(o, v, c, j)
  for +ty: T.Below(y, M.one())
  for +row: D.Row(o, v, c, it, d, load)
  for +tall: T.Le(D.rear(d), 1n+D.roof(D.many(d), j, c))
  for +in: {M.push(load, it, y) == Some{next} : Maybe<&2, M.Load>}
  Entered(o, v, c, j, it, d, next)

def unsome(+a: M.Load, +b: M.Load, +e: {Some{a} == Some{b} : Maybe<&2, M.Load>}) -> {a == b : M.Load}:
  Equal.cong(Maybe<&2, M.Load>, M.Load, x => or_load(x), Some{a}, Some{b}, e)

def full_no(+b: M.Load, +e: {None{} == Some{b} : Maybe<&2, M.Load>}) -> Empty:
  A.false_true(Equal.cong(Maybe<&2, M.Load>, Bool, x => is_load(x), None{}, Some{b}, e))

def enter_is(load, d, next, o, v, c, j, it, y, wide, ty, row, tall, in):
  match load d:
    case M.Empty{} D.D0{}:
      %unsome(M.One{it, y}, next, in) : Entered(o, v, c, j, it, D.D0{}, _)
      enter_none(o, v, c, j, it, y, wide, ty)
    case M.One{+a, +p} D.D1{+e}:
      %unsome(M.Two{a, p, it, y}, next, in) : Entered(o, v, c, j, it, D.D1{e}, _)
      enter_one(o, v, c, j, it, y, a, p, e, wide, ty, row, tall)
    case M.Two{+a, +p, +b, +q} D.D2{+e, +f}:
      %unsome(M.Three{a, p, b, q, it, y}, next, in) : Entered(o, v, c, j, it, D.D2{e, f}, _)
      enter_two(o, v, c, j, it, y, a, p, b, q, e, f, wide, ty, row, tall)
    case M.Three{+a, +p, +b, +q, +k, +r} +d:
      Empty.absurd(Entered(o, v, c, j, it, d, next), full_no(next, in))
'''
loads={'M.Empty{}':'D0','M.One{+a, +p}':'D1','M.Two{+a, +p, +b, +q}':'D2'}
ds={'D0':'D.D0{}','D1':'D.D1{+e}','D2':'D.D2{+e, +f}','D3':'D.D3{+e, +f, +h}'}
for l,k in loads.items():
    for kk,pat in ds.items():
        if kk!=k: out+=f"    case {l} {pat}:\n      Empty.absurd(Entered(o, v, c, j, it, {pat.replace('+','')}, next), row)\n"
out=out.replace("# The item is on the belt.\nlaw",'''def or_load(x: Maybe<&2, M.Load>) -> M.Load:
  match x:
    case None{}:
      M.Empty{}
    case Some{l}:
      l

def is_load(x: Maybe<&2, M.Load>) -> Bool:
  match x:
    case None{}:
      False{}
    case Some{l}:
      True{}

# The item is on the belt.
law''')
out=out.replace("# The new item is the last:",'''def over_a(+x: Nat, +y: Nat, g: M.Both(M.Both(T.Le(x, greater(x, y)), T.Le(y, greater(x, y))), Either<&2, &2, {greater(x, y) == x : Nat}, {greater(x, y) == y : Nat}>)) -> T.Le(x, greater(x, y)):
  ((a, b), c) = g
  a

def over_b(+x: Nat, +y: Nat, g: M.Both(M.Both(T.Le(x, greater(x, y)), T.Le(y, greater(x, y))), Either<&2, &2, {greater(x, y) == x : Nat}, {greater(x, y) == y : Nat}>)) -> T.Le(y, greater(x, y)):
  ((a, b), c) = g
  b

# The new item is the last:''',1)
out+='''
# ---- A belt with no room behind ----

# An item in the first gap has 1 + z or more visits to go, if z steps and the gap don't cover the belt.
def near_start(+o: U32, +g: U32, +p: U32, +v: Nat, +z: Nat, +f: Nat, +short: T.Le(Nat.add(Nat.mul(z, v), T.val(g)), T.val(o)),
  +h: D.Near(o, p, Nat.mul(f, v)), +lt: T.Le(1n+T.val(p), T.val(g)), b: Bool, +e: {Nat.is_le(1n+z, f) == b : Bool}) -> T.Le(1n+z, f):
  match b:
    case True{}:
      e
    case False{}:
      +le = {A.succ_le_of_lt(f, 1n+z, A.lt_of_le_false(1n+z, f, e)) : T.Le(f, z)}
      +m = {A.mul_le_mul_r(f, z, v, le) : T.Le(Nat.mul(f, v), Nat.mul(z, v))}
      Empty.absurd(T.Le(1n+z, f), T.false_le('''+L("1 <= 0",[("zv+g <= o","short"),("o <= p+fv","h"),("1+p <= g","lt"),("fv <= zv","m")],{**env,'zv':'Nat.mul(z, v)'})+'''))

def lower_one(b: Bool, +p: U32, +q: U32, +g: Nat, h: T.Le(1n+T.val(M.pick(b, q, p)), g)) -> T.Le(1n+T.val(q), g) | T.Le(1n+T.val(p), g):
  match b:
    case True{}:
      Inl{h}
    case False{}:
      Inr{h}

def start_two(+o: U32, +g: U32, +v: Nat, +z: Nat, +c: Nat, +it: M.Item, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +e: Nat, +f: Nat, +short: T.Le(Nat.add(Nat.mul(z, v), T.val(g)), T.val(o)),
  +row: M.Both(D.Item(o, v, it, a, p, e), M.Both(D.Item(o, v, it, b, q, f), T.Le(Nat.add(e, c), f))), s: T.Le(1n+T.val(q), T.val(g)) | T.Le(1n+T.val(p), T.val(g))) -> T.Le(1n+z, f):
  match s:
    case Inl{+h}:
      near_start(o, g, q, v, z, f, short, D.item_near(o, v, it, b, q, f, D.item2(o, v, c, it, a, p, b, q, e, f, row)), h, Nat.is_le(1n+z, f), {==})
    case Inr{+h}:
      A.le_trans(1n+z, e, f, near_start(o, g, p, v, z, e, short, D.item_near(o, v, it, a, p, e, D.item1(o, v, c, it, a, p, b, q, e, f, row)), h, Nat.is_le(1n+z, e), {==}),
        A.le_trans(e, Nat.add(e, c), f, A.le_add_r(e, c), D.gap2(o, v, c, it, a, p, b, q, e, f, row)))

# From behind (Machine.open without a side): it is full, or its last item is near its start.
law shut_is:
  for load: M.Load
  for d: D.Due
  for +o: U32
  for +g: U32
  for +v: Nat
  for +c: Nat
  for +z: Nat
  for +it: M.Item
  for +gap: {M.gap() == g : U32}
  for +short: T.Le(Nat.add(Nat.mul(z, v), T.val(g)), T.val(o))
  for +cc: T.Le(1n+z, Nat.add(c, c))
  for +row: D.Row(o, v, c, it, d, load)
  for no: M.Both({U32.is_le(M.gap(), D.lowest(load)) == False{} : Bool}, Unit) | T.Le(3n, D.many(d))
  T.Le(1n+z, D.rear(d))

def full_rear(+z: Nat, +c: Nat, +e: Nat, +f: Nat, +h: Nat, +cc: T.Le(1n+z, Nat.add(c, c)), +a: T.Le(Nat.add(e, c), f), +b: T.Le(Nat.add(f, c), h)) -> T.Le(1n+z, h):
  '''+L("1+z <= h",[("1+z <= c+c","cc"),("e+c <= f","a"),("f+c <= h","b")],{})+'''

def shut_low(+g: U32, +p: U32, +gap: {M.gap() == g : U32}, +no: {U32.is_le(M.gap(), p) == False{} : Bool}) -> T.Le(1n+T.val(p), T.val(g)):
  T.nle_val(g, p, (%gap : {U32.is_le(_, p) == False{} : Bool}
    no))

def shut_is(load, d, o, g, v, c, z, it, gap, short, cc, row, no):
  match load d no:
    case M.Three{+a, +p, +b, +q, +k, +r} D.D3{+e, +f, +h} x:
      full_rear(z, c, e, f, h, cc, D.gap3(o, v, c, it, a, p, b, q, k, r, e, f, h, row), D.gap3b(o, v, c, it, a, p, b, q, k, r, e, f, h, row))
    case M.Two{+a, +p, +b, +q} D.D2{+e, +f} Inl{x}:
      (n, u) = x
      start_two(o, g, v, z, c, it, a, p, b, q, e, f, short, row, lower_one(U32.is_lt(q, p), p, q, T.val(g), shut_low(g, M.lower(p, q), gap, n)))
    case M.One{+a, +p} D.D1{+e} Inl{x}:
      (n, u) = x
      near_start(o, g, p, v, z, e, short, D.item_near(o, v, it, a, p, e, row), shut_low(g, p, gap, n), Nat.is_le(1n+z, e), {==})
    case M.Empty{} D.D0{} Inl{x}:
      (n, u) = x
      Empty.absurd(T.Le(1n+z, 0n), A.true_false(n))
    case M.Empty{} D.D0{} Inr{x}:
      Empty.absurd(T.Le(1n+z, 0n), A.false_true(x))
    case M.One{+a, +p} D.D1{+e} Inr{x}:
      Empty.absurd(T.Le(1n+z, e), A.false_true(x))
    case M.Two{+a, +p, +b, +q} D.D2{+e, +f} Inr{x}:
      Empty.absurd(T.Le(1n+z, f), A.false_true(x))
'''
loads['M.Three{+a, +p, +b, +q, +k, +r}']='D3'
rr={'D0':'0n','D1':'e','D2':'f','D3':'h'}
for l,k in loads.items():
    for kk,pat in ds.items():
        if kk!=k: out+=f"    case {l} {pat} x:\n      Empty.absurd(T.Le(1n+z, {rr[kk]}), row)\n"
open('../../../model/Enter.bend','w').write(out)
