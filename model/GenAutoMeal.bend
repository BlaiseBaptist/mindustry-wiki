import Base
import ./Arith.bend as A
import ./AutoSums.bend as Su
import ./GenAutoCert.bend as C
import ./GenAutoCount.bend as Co
import ./GenAutoFlow.bend as Fw
import ./GenAutoGoes.bend as Go
import ./GenAutoOven.bend as Ov
import ./GenAutoSpot.bend as Sp
import ./GenAutoTally.bend as Ta
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./Stock.bend as St
import ./Timing.bend as T

# What the update of a maker does to the counts, for any recipe: AutoMeal with lists. w: the steps of work that count
# for it. A craft that ends a tick early (short) counts for two, one that takes a tick more (late) never for more than
# the tick.

# ---- What it holds ----

def nothing(j: Nat, +h: M.Yes(Nat.is_lt(j, 0n))) -> Empty:
  match j:
    case 0n:
      M.clash(h)
    case 1n+k:
      M.clash(h)

def none_less(n: Nat) -> {Nat.sub(0n, n) == 0n : Nat}:
  match n:
    case 0n:
      {==}
    case 1n+k:
      {==}

def off_zero(a: Nat) -> {Nat.sub(a, 0n) == a : Nat}:
  match a:
    case 0n:
      {==}
    case 1n+k:
      {==}

# Its list has an entry for the item j.
def room_has(held: +List<Nat>, ns: +List<Nat>, j: Nat, +i: Nat, +goal: Nat, +cap: Nat, +h: Sp.Room(held, ns, i, goal, cap), +in: M.Yes(Nat.is_lt(j, M.len(ns)))) -> Ov.Has(held, j):
  match held ns j:
    case Nil{} Nil{} +j:
      Empty.absurd(Ov.Has(Nil{}, j), nothing(j, in))
    case Nil{} Con{+n, +s} +j:
      Empty.absurd(Ov.Has(Nil{}, j), h)
    case Con{+x, +r} Nil{} +j:
      Empty.absurd(Ov.Has(x <> r, j), h)
    case Con{+x, +r} Con{+n, +s} 0n:
      Unit{}
    case Con{+x, +r} Con{+n, +s} 1n++k:
      (a, b) = h
      room_has(r, s, k, 1n+i, goal, cap, b, in)

# The goal's own entry may change.
def room_same(held: +List<Nat>, ks: +List<Nat>, ns: +List<Nat>, j: Nat, +i: Nat, +goal: Nat, +cap: Nat, +e: {Nat.add(j, i) == goal : Nat}, sm: Ov.Same(held, ks, j), h: Sp.Room(held, ns, i, goal, cap)) -> Sp.Room(ks, ns, i, goal, cap):
  match held ks ns j:
    case Con{+x, +r} Con{+y, +s} Con{+n, +t} 0n:
      (a, b) = h
      ((%e : M.Yes(Nat.is_eq(i, _) || Nat.is_le(y, Nat.mul(cap, M.ones(Nat.is_le(1n, n)))))
        %Equal.sym(Bool, Nat.is_eq(i, i), True{}, A.is_eq_refl(i)) : M.Yes(_ || Nat.is_le(y, Nat.mul(cap, M.ones(Nat.is_le(1n, n)))))
        {==}), (%sm : Sp.Room(_, t, 1n+i, goal, cap)
        b))
    case Con{+x, +r} Con{+y, +s} Con{+n, +t} 1n++k:
      (c, d) = sm
      (a, b) = h
      ((%c : M.Yes(Nat.is_eq(i, goal) || Nat.is_le(_, Nat.mul(cap, M.ones(Nat.is_le(1n, n)))))
        a), room_same(r, s, t, k, 1n+i, goal, cap, Equal.trans(Nat, Nat.add(k, 1n+i), 1n+Nat.add(k, i), goal, A.add_succ(k, i), e), d, b))
    case Nil{} +ks +ns +j:
      Empty.absurd(Sp.Room(ks, ns, i, goal, cap), sm)
    case Con{+x, +r} Nil{} +ns 0n:
      Empty.absurd(Sp.Room(Nil{}, ns, i, goal, cap), sm)
    case Con{+x, +r} Nil{} +ns 1n++k:
      Empty.absurd(Sp.Room(Nil{}, ns, i, goal, cap), sm)
    case Con{+x, +r} Con{+y, +s} Nil{} 0n:
      Empty.absurd(Empty, h)
    case Con{+x, +r} Con{+y, +s} Nil{} 1n++k:
      Empty.absurd(Empty, h)

def sub_low(x: Nat, n: Nat) -> T.Le(Nat.sub(x, n), x):
  match x n:
    case 0n +n:
      %Equal.sym(Nat, Nat.sub(0n, n), 0n, none_less(n)) : T.Le(_, 0n)
      {==}
    case 1n++k 0n:
      A.le_refl(1n+k)
    case 1n++k 1n++j:
      A.le_trans(Nat.sub(k, j), k, 1n+k, sub_low(k, j), A.le_succ(k))

def less_low(q: Bool, +x: Nat, +n: Nat, +c: Nat, +h: M.Yes(q || Nat.is_le(x, c))) -> M.Yes(q || Nat.is_le(Nat.sub(x, n), c)):
  match q:
    case True{}:
      {==}
    case False{}:
      A.le_trans(Nat.sub(x, n), x, c, sub_low(x, n), h)

# A craft takes of each.
def room_paid(held: +List<Nat>, ms: +List<Nat>, ns: +List<Nat>, +i: Nat, +goal: Nat, +cap: Nat, h: Sp.Room(held, ns, i, goal, cap)) -> Sp.Room(G.paid(held, ms), ns, i, goal, cap):
  match held ms ns:
    case Nil{} +ms +ns:
      h
    case Con{+x, +r} Nil{} +ns:
      h
    case Con{+x, +r} Con{+n, +s} Con{+n2, +t}:
      (a, b) = h
      (less_low(Nat.is_eq(i, goal), x, n, Nat.mul(cap, M.ones(Nat.is_le(1n, n2))), a), room_paid(r, s, t, 1n+i, goal, cap, b))
    case Con{+x, +r} Con{+n, +s} Nil{}:
      Empty.absurd(Empty, h)

def paid_nth(held: +List<Nat>, ns: +List<Nat>, j: Nat) -> {G.nth0(G.paid(held, ns), j) == Nat.sub(G.nth0(held, j), G.nth0(ns, j)) : Nat}:
  match held ns j:
    case Nil{} +ns +j:
      Equal.sym(Nat, Nat.sub(0n, G.nth0(ns, j)), 0n, none_less(G.nth0(ns, j)))
    case Con{+x, +r} Nil{} +j:
      Equal.sym(Nat, Nat.sub(G.nth0(x <> r, j), 0n), G.nth0(x <> r, j), off_zero(G.nth0(x <> r, j)))
    case Con{+x, +r} Con{+n, +s} 0n:
      {==}
    case Con{+x, +r} Con{+n, +s} 1n++k:
      paid_nth(r, s, k)

def afford_nth(held: +List<Nat>, ns: +List<Nat>, j: Nat, +h: M.Yes(G.affords(held, ns)), hs: Ov.Has(held, j)) -> T.Le(G.nth0(ns, j), G.nth0(held, j)):
  match held ns j:
    case Nil{} +ns +j:
      Empty.absurd(T.Le(G.nth0(ns, j), G.nth0(Nil{}, j)), hs)
    case Con{+x, +r} Nil{} +j:
      A.zero_le(G.nth0(x <> r, j))
    case Con{+x, +r} Con{+n, +s} 0n:
      M.left(Nat.is_le(n, x), G.affords(r, s), h)
    case Con{+x, +r} Con{+n, +s} 1n++k:
      afford_nth(r, s, k, M.right(Nat.is_le(n, x), G.affords(r, s), h), hs)

# ---- One item's stock ----

# What a turn does to the list, the goal aside. base: the list after it, before anything is handed over.
def Fare(+mk: G.Maker, +held: +List<Nat>, +base: +List<Nat>, +rest: Nat, +rest2: Nat, +w: Nat) -> Data:
  St.OneOf(M.Both({base == held : +List<Nat>}, {rest == Nat.add(rest2, w) : Nat}),
    M.Both(M.Both({base == G.paid(held, G.needs_of(mk)) : +List<Nat>}, M.Yes(G.affords(held, G.needs_of(mk)))), M.Both({rest2 == G.ticks_of(mk) : Nat}, T.Le(rest, w))))

def Falls(+a: Nat, +b: Nat, +u: Nat) -> Data:
  M.Both(T.Le(a, Nat.add(b, u)), T.Le(b, a))

def same_num(+a: Nat, +n: Nat, +rest: Nat, +rest2: Nat, +w: Nat, +e: {rest == Nat.add(rest2, w) : Nat}) -> Falls(Nat.add(a, Nat.mul(n, rest)), Nat.add(a, Nat.mul(n, rest2)), Nat.mul(n, w)):
  %Equal.sym(Nat, rest, Nat.add(rest2, w), e) : Falls(Nat.add(a, Nat.mul(n, _)), Nat.add(a, Nat.mul(n, rest2)), Nat.mul(n, w))
  %Equal.sym(Nat, Nat.mul(n, Nat.add(rest2, w)), Nat.add(Nat.mul(n, rest2), Nat.mul(n, w)), A.mul_add(n, rest2, w)) : Falls(Nat.add(a, _), Nat.add(a, Nat.mul(n, rest2)), Nat.mul(n, w))
  +x = {Nat.mul(n, rest2) : Nat}
  +y = {Nat.mul(n, w) : Nat}
  (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}}, [], [a, x, y], Unit{}, {==}),
    T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}, [], [a, x, y], Unit{}, {==}))

def paid_num(+t: Nat, +h: Nat, +n: Nat, +rest: Nat, +w: Nat, +le: T.Le(n, h), +lw: T.Le(rest, w)) -> Falls(Nat.add(Nat.mul(t, h), Nat.mul(n, rest)), Nat.add(Nat.mul(t, Nat.sub(h, n)), Nat.mul(n, t)), Nat.mul(n, w)):
  +k = {Nat.sub(h, n) : Nat}
  +e = {Equal.trans(Nat, Nat.mul(t, h), Nat.mul(t, Nat.add(n, k)), Nat.add(Nat.mul(t, n), Nat.mul(t, k)), Equal.cong(Nat, Nat, z => Nat.mul(t, z), h, Nat.add(n, k), Equal.sym(Nat, Nat.add(n, k), h, A.add_sub_of_le(n, h, le))), A.mul_add(t, n, k)) : {Nat.mul(t, h) == Nat.add(Nat.mul(t, n), Nat.mul(t, k)) : Nat}}
  %Equal.sym(Nat, Nat.mul(t, h), Nat.add(Nat.mul(t, n), Nat.mul(t, k)), e) : Falls(Nat.add(_, Nat.mul(n, rest)), Nat.add(Nat.mul(t, k), Nat.mul(n, t)), Nat.mul(n, w))
  %A.mul_comm(t, n) : Falls(Nat.add(Nat.add(Nat.mul(t, n), Nat.mul(t, k)), Nat.mul(n, rest)), Nat.add(Nat.mul(t, k), _), Nat.mul(n, w))
  +vs = {[Nat.mul(t, n), Nat.mul(t, k), Nat.mul(n, rest), Nat.mul(n, w)] : +List<Nat>}
  (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Plus{T.V{1n}, T.V{0n}}, T.V{3n}}}, [T.Claim{T.V{2n}, T.V{3n}}], [Nat.mul(t, n), Nat.mul(t, k), Nat.mul(n, rest), Nat.mul(n, w)], (A.mul_le_mul_l(n, rest, w, lw), Unit{}), {==}),
    T.lin(T.Claim{T.Plus{T.V{1n}, T.V{0n}}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}}, [], [Nat.mul(t, n), Nat.mul(t, k), Nat.mul(n, rest)], Unit{}, {==}))

def base_falls(+mk: G.Maker, +item: Nat, +held: +List<Nat>, +base: +List<Nat>, +rest: Nat, +rest2: Nat, +w: Nat, +hs: Ov.Has(held, item), f: Fare(mk, held, base, rest, rest2, w)) -> Falls(Ta.stock(mk, item, held, rest), Ta.stock(mk, item, base, rest2), Nat.mul(C.need(mk, item), w)):
  match f:
    case Inl{x}:
      (+a, b) = x
      %Equal.sym(+List<Nat>, base, held, a) : Falls(Ta.stock(mk, item, held, rest), Ta.stock(mk, item, _, rest2), Nat.mul(C.need(mk, item), w))
      same_num(Nat.mul(G.ticks_of(mk), G.nth0(held, item)), C.need(mk, item), rest, rest2, w, b)
    case Inr{x}:
      (a, b) = x
      (+a1, a2) = a
      (+b1, b2) = b
      +t = {G.ticks_of(mk) : Nat}
      +n = {C.need(mk, item) : Nat}
      %Equal.sym(+List<Nat>, base, G.paid(held, G.needs_of(mk)), a1) : Falls(Ta.stock(mk, item, held, rest), Nat.add(Nat.mul(t, G.nth0(_, item)), Nat.mul(n, rest2)), Nat.mul(n, w))
      %Equal.sym(Nat, G.nth0(G.paid(held, G.needs_of(mk)), item), Nat.sub(G.nth0(held, item), n), paid_nth(held, G.needs_of(mk), item)) : Falls(Ta.stock(mk, item, held, rest), Nat.add(Nat.mul(t, _), Nat.mul(n, rest2)), Nat.mul(n, w))
      %Equal.sym(Nat, rest2, t, b1) : Falls(Ta.stock(mk, item, held, rest), Nat.add(Nat.mul(t, Nat.sub(G.nth0(held, item), n)), Nat.mul(n, _)), Nat.mul(n, w))
      paid_num(t, G.nth0(held, item), n, rest, w, afford_nth(held, G.needs_of(mk), item, a2, hs), b2)

# held2: the list at the end, that has less of the goal.
law stock_falls:
  for +mk: G.Maker
  for +item: Nat
  for +held: +List<Nat>
  for +base: +List<Nat>
  for +held2: +List<Nat>
  for +rest: Nat
  for +rest2: Nat
  for +w: Nat
  for +ne: M.No(Nat.is_eq(item, G.makes_of(mk)))
  for +hs: Ov.Has(held, item)
  for +sm: Ov.Same(base, held2, G.makes_of(mk))
  for f: Fare(mk, held, base, rest, rest2, w)
  Falls(Ta.stock(mk, item, held, rest), Ta.stock(mk, item, held2, rest2), Nat.mul(C.need(mk, item), w))

def stock_falls(mk, item, held, base, held2, rest, rest2, w, ne, hs, sm, f):
  %Equal.sym(Nat, G.nth0(held2, item), G.nth0(base, item), Ov.same_nth(base, held2, G.makes_of(mk), item, sm, ne)) : Falls(Ta.stock(mk, item, held, rest), Nat.add(Nat.mul(G.ticks_of(mk), _), Nat.mul(C.need(mk, item), rest2)), Nat.mul(C.need(mk, item), w))
  base_falls(mk, item, held, base, rest, rest2, w, hs, f)

# ---- The lines of all items ----

# How much of each item is gone, the goal aside. n: how many items there are from i on.
def Lines(+q: Ta.Of, +xs: +List<C.Spot>, +zs: +List<C.Spot>, +goal: Nat, +m: Nat, +w: Nat, n: Nat, +i: Nat) -> Data:
  match n:
    case 0n:
      Unit
    case 1n+r:
      M.Both(St.OneOf({Nat.is_eq(i, goal) == True{} : Bool}, Falls(Ta.sum(q, xs, Ta.InLine{i, m}), Ta.sum(q, zs, Ta.InLine{i, m}), Nat.mul(m, Nat.mul(C.need(Ta.mk_of(q), i), w)))), Lines(q, xs, zs, goal, m, w, r, 1n+i))

def line_num(+a: Nat, +b: Nat, +c: Nat, +m: Nat, +v: Nat, +v2: Nat, +u: Nat, +e: {b == a : Nat}, +f: {Nat.add(c, Nat.mul(m, v)) == Nat.add(b, Nat.mul(m, v2)) : Nat}, h: Falls(v, v2, u)) -> Falls(a, c, Nat.mul(m, u)):
  (+up, +dn) = h
  +x = {(%A.mul_add(m, v2, u) : T.Le(Nat.mul(m, v), _)
    A.mul_le_mul_l(m, v, Nat.add(v2, u), up)) : T.Le(Nat.mul(m, v), Nat.add(Nat.mul(m, v2), Nat.mul(m, u)))}
  +l = {A.mul_le_mul_l(m, v2, v, dn) : T.Le(Nat.mul(m, v2), Nat.mul(m, v))}
  +g1 = {A.le_of_eq(Nat.add(c, Nat.mul(m, v)), Nat.add(b, Nat.mul(m, v2)), f) : T.Le(Nat.add(c, Nat.mul(m, v)), Nat.add(b, Nat.mul(m, v2)))}
  +g2 = {A.le_of_eq(Nat.add(b, Nat.mul(m, v2)), Nat.add(c, Nat.mul(m, v)), Equal.sym(Nat, Nat.add(c, Nat.mul(m, v)), Nat.add(b, Nat.mul(m, v2)), f)) : T.Le(Nat.add(b, Nat.mul(m, v2)), Nat.add(c, Nat.mul(m, v)))}
  +ea = {A.le_of_eq(b, a, e) : T.Le(b, a)}
  +eb = {A.le_of_eq(a, b, Equal.sym(Nat, b, a, e)) : T.Le(a, b)}
  (T.lin(T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{5n}}}, [T.Claim{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}, T.Claim{T.Plus{T.V{1n}, T.V{4n}}, T.Plus{T.V{2n}, T.V{3n}}}, T.Claim{T.V{0n}, T.V{1n}}], [a, b, c, Nat.mul(m, v), Nat.mul(m, v2), Nat.mul(m, u)], (x, (g2, (eb, Unit{}))), {==}),
    T.lin(T.Claim{T.V{2n}, T.V{0n}}, [T.Claim{T.V{4n}, T.V{3n}}, T.Claim{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.V{1n}, T.V{4n}}}, T.Claim{T.V{1n}, T.V{0n}}], [a, b, c, Nat.mul(m, v), Nat.mul(m, v2)], (l, (g1, (ea, Unit{}))), {==}))

def when_same(b: Bool, +x: Nat, +y: Nat, +no: {b == False{} : Bool}, +e: {C.when(Bool.not(b), x) == C.when(Bool.not(b), y) : Nat}) -> {x == y : Nat}:
  match b:
    case False{}:
      e
    case True{}:
      Empty.absurd({x == y : Nat}, A.true_false(no))

def first(xs: +List<Nat>) -> Nat:
  match xs:
    case Nil{}:
      0n
    case Con{x, r}:
      x

def rest_of(xs: +List<Nat>) -> +List<Nat>:
  match xs:
    case Nil{}:
      Nil{}
    case Con{x, r}:
      r

def either(b: Bool, -R: Data, +e: {b == b : Bool}, no: @+x:{b == False{} : Bool} -> R) -> St.OneOf({b == True{} : Bool}, R):
  match b:
    case True{}:
      Inl{{==}}
    case False{}:
      Inr{no({==})}

# x: the maker's spot before, y: after it. ys: the spots before y is put in, in which only outlets have changed.
def lines_are(n: Nat, +i: Nat, +mk: G.Maker, +short: Nat, +xs: +List<C.Spot>, +ys: +List<C.Spot>, +j: Nat, +m: Nat, +did0: Bool, +d: Bool, +o: Nat, +g: Nat, +held: +List<Nat>, +steps: Nat, +rest: Nat, +base: +List<Nat>, +held2: +List<Nat>, +steps2: Nat, +rest2: Nat, +w: Nat,
  +get: {List.get(&2, C.Spot, ys, j) == Some{C.Make{True{}, did0, o, g, held, steps, rest}} : Maybe<&2, C.Spot>}, +room: Sp.Room(held, G.needs_of(mk), 0n, G.makes_of(mk), G.cap_of(mk)), +sm: Ov.Same(base, held2, G.makes_of(mk)), +f: Fare(mk, held, base, rest, rest2, w),
  +le: T.Le(Nat.add(n, i), M.len(G.needs_of(mk))), +e: {Co.others(Ta.Of{mk, short}, ys, G.makes_of(mk), m, n, i) == Co.others(Ta.Of{mk, short}, xs, G.makes_of(mk), m, n, i) : +List<Nat>}) ->
    Lines(Ta.Of{mk, short}, xs, List.set(&2, C.Spot, ys, j, C.Make{False{}, d, o, g, held2, steps2, rest2}), G.makes_of(mk), m, w, n, i):
  match n:
    case 0n:
      Unit{}
    case 1n++r:
      +q = {Ta.Of{mk, short} : Ta.Of}
      +x = {C.Make{True{}, did0, o, g, held, steps, rest} : C.Spot}
      +y = {C.Make{False{}, d, o, g, held2, steps2, rest2} : C.Spot}
      +zs = {List.set(&2, C.Spot, ys, j, y) : +List<C.Spot>}
      +b = {Nat.is_eq(i, G.makes_of(mk)) : Bool}
      +ea = {Equal.cong(+List<Nat>, Nat, z => first(z), Co.others(q, ys, G.makes_of(mk), m, 1n+r, i), Co.others(q, xs, G.makes_of(mk), m, 1n+r, i), e) : {C.when(Bool.not(b), Ta.sum(q, ys, Ta.InLine{i, m})) == C.when(Bool.not(b), Ta.sum(q, xs, Ta.InLine{i, m})) : Nat}}
      +lt = {A.lt_of_succ_le(i, M.len(G.needs_of(mk)), A.le_trans(1n+i, 1n+Nat.add(r, i), M.len(G.needs_of(mk)), A.le_add_l(r, i), le)) : M.Yes(Nat.is_lt(i, M.len(G.needs_of(mk))))}
      (either(b, Falls(Ta.sum(q, xs, Ta.InLine{i, m}), Ta.sum(q, zs, Ta.InLine{i, m}), Nat.mul(m, Nat.mul(C.need(mk, i), w))), {==}, +no =>
          line_num(Ta.sum(q, xs, Ta.InLine{i, m}), Ta.sum(q, ys, Ta.InLine{i, m}), Ta.sum(q, zs, Ta.InLine{i, m}), m, Ta.stock(mk, i, held, rest), Ta.stock(mk, i, held2, rest2), Nat.mul(C.need(mk, i), w), when_same(b, Ta.sum(q, ys, Ta.InLine{i, m}), Ta.sum(q, xs, Ta.InLine{i, m}), no, ea),
            Ta.sum_set(q, ys, j, Ta.InLine{i, m}, x, y, get), stock_falls(mk, i, held, base, held2, rest, rest2, w, no, room_has(held, G.needs_of(mk), i, 0n, G.makes_of(mk), G.cap_of(mk), room, lt), sm, f))),
        lines_are(r, 1n+i, mk, short, xs, ys, j, m, did0, d, o, g, held, steps, rest, base, held2, steps2, rest2, w, get, room, sm, f,
          (%Equal.sym(Nat, Nat.add(r, 1n+i), 1n+Nat.add(r, i), A.add_succ(r, i)) : T.Le(_, M.len(G.needs_of(mk)))
            le), Equal.cong(+List<Nat>, +List<Nat>, z => rest_of(z), Co.others(q, ys, G.makes_of(mk), m, 1n+r, i), Co.others(q, xs, G.makes_of(mk), m, 1n+r, i), e)))

def pick_r(-P: Data, -R: Data, h: St.OneOf(P, R), no: P -> Empty) -> R:
  match h:
    case Inl{x}:
      Empty.absurd(R, no(x))
    case Inr{y}:
      y

# What Lines says of one item.
def line_at(n: Nat, k: Nat, +i: Nat, +q: Ta.Of, +xs: +List<C.Spot>, +zs: +List<C.Spot>, +goal: Nat, +m: Nat, +w: Nat, +lt: M.Yes(Nat.is_lt(k, n)), +ne: M.No(Nat.is_eq(Nat.add(k, i), goal)), h: Lines(q, xs, zs, goal, m, w, n, i)) ->
    Falls(Ta.sum(q, xs, Ta.InLine{Nat.add(k, i), m}), Ta.sum(q, zs, Ta.InLine{Nat.add(k, i), m}), Nat.mul(m, Nat.mul(C.need(Ta.mk_of(q), Nat.add(k, i)), w))):
  match n k:
    case 0n +k:
      Empty.absurd(Falls(Ta.sum(q, xs, Ta.InLine{Nat.add(k, i), m}), Ta.sum(q, zs, Ta.InLine{Nat.add(k, i), m}), Nat.mul(m, Nat.mul(C.need(Ta.mk_of(q), Nat.add(k, i)), w))), nothing(k, lt))
    case 1n++r 0n:
      (a, b) = h
      pick_r({Nat.is_eq(i, goal) == True{} : Bool}, Falls(Ta.sum(q, xs, Ta.InLine{i, m}), Ta.sum(q, zs, Ta.InLine{i, m}), Nat.mul(m, Nat.mul(C.need(Ta.mk_of(q), i), w))), a, x => A.true_false(Equal.trans(Bool, True{}, Nat.is_eq(i, goal), False{}, Equal.sym(Bool, Nat.is_eq(i, goal), True{}, x), ne)))
    case 1n++r 1n++j:
      (a, b) = h
      %A.add_succ(j, i) : Falls(Ta.sum(q, xs, Ta.InLine{_, m}), Ta.sum(q, zs, Ta.InLine{_, m}), Nat.mul(m, Nat.mul(C.need(Ta.mk_of(q), _), w)))
      line_at(r, j, 1n+i, q, xs, zs, goal, m, w, lt, (%Equal.sym(Nat, Nat.add(j, 1n+i), 1n+Nat.add(j, i), A.add_succ(j, i)) : M.No(Nat.is_eq(_, goal))
        ne), b)

# ---- All counts ----

# late: 0 where the goal counts. Then the work is at least what was done; else it is just that.
def Works(late: Nat, +did: Nat, +work: Nat) -> Data:
  match late:
    case 0n:
      T.Le(did, work)
    case 1n+k:
      {work == did : Nat}

def Honest(late: Nat, +x: Nat, +y: Nat) -> Data:
  match late:
    case 0n:
      T.Le(x, y)
    case 1n+k:
      Unit

# xs: the spots before the turn, zs: after it. d: the maker did something, w: how much.
def Eaten(+r: Sp.Rule, +ready: Bool, +xs: +List<C.Spot>, +zs: +List<C.Spot>, +d: Bool, +w: Nat) -> Data:
  +mk = {Sp.r_mk(r) : G.Maker}
  +q = {Ta.Of{Sp.r_mk(r), Sp.r_short(r)} : Ta.Of}
  M.Both(Lines(q, xs, zs, G.makes_of(mk), Sp.r_m(r), w, M.len(G.needs_of(mk)), 0n), M.Both(M.Both({Ta.sum(q, xs, Ta.Yet{}) == 1n+Ta.sum(q, zs, Ta.Yet{}) : Nat}, {Ta.sum(q, zs, Ta.Did{}) == Nat.add(Ta.sum(q, xs, Ta.Did{}), M.ones(d)) : Nat}),
    M.Both(M.Both(Works(Sp.r_late(r), M.ones(d), w), T.Le(w, 1n+Sp.r_short(r))), M.Both(Honest(Sp.r_late(r), Nat.add(Ta.sum(q, xs, Ta.Worth{}), Nat.mul(G.count_of(mk), w)), Ta.sum(q, zs, Ta.Worth{})), St.OneOf({d == True{} : Bool}, {ready == False{} : Bool})))))

def yet_num(+a: Nat, +b: Nat, +c: Nat, +e: {b == a : Nat}, +f: {Nat.add(c, 1n) == Nat.add(b, 0n) : Nat}) -> {a == 1n+c : Nat}:
  Equal.trans(Nat, a, b, 1n+c, Equal.sym(Nat, b, a, e), Equal.trans(Nat, b, Nat.add(b, 0n), 1n+c, Equal.sym(Nat, Nat.add(b, 0n), b, A.add_zero(b)),
    Equal.trans(Nat, Nat.add(b, 0n), Nat.add(c, 1n), 1n+c, Equal.sym(Nat, Nat.add(c, 1n), Nat.add(b, 0n), f), A.add_comm(c, 1n))))

def did_num(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +e: {b == a : Nat}, +f: {Nat.add(c, 0n) == Nat.add(b, d) : Nat}) -> {c == Nat.add(a, d) : Nat}:
  %e : {c == Nat.add(_, d) : Nat}
  Equal.trans(Nat, c, Nat.add(c, 0n), Nat.add(b, d), Equal.sym(Nat, Nat.add(c, 0n), c, A.add_zero(c)), f)

# v, v2: what the maker's spot is worth before and after. k: what it handed over.
def worth_num(late: Nat, +a: Nat, +b: Nat, +c: Nat, +k: Nat, +v: Nat, +v2: Nat, +u: Nat, +e: {b == Nat.add(a, k) : Nat}, +f: {Nat.add(c, v) == Nat.add(b, v2) : Nat}, +h: Honest(late, Nat.add(v, u), Nat.add(v2, k))) -> Honest(late, Nat.add(a, u), c):
  match late:
    case 1n++l:
      Unit{}
    case 0n:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{6n}}, T.V{2n}}, [T.Claim{T.Plus{T.V{0n}, T.V{3n}}, T.V{1n}}, T.Claim{T.Plus{T.V{1n}, T.V{5n}}, T.Plus{T.V{2n}, T.V{4n}}}, T.Claim{T.Plus{T.V{4n}, T.V{6n}}, T.Plus{T.V{5n}, T.V{3n}}}], [a, b, c, k, v, v2, u],
        (A.le_of_eq(Nat.add(a, k), b, Equal.sym(Nat, b, Nat.add(a, k), e)), (A.le_of_eq(Nat.add(b, v2), Nat.add(c, v), Equal.sym(Nat, Nat.add(c, v), Nat.add(b, v2), f)), (h, Unit{}))), {==})

def value(+mk: G.Maker, +held: +List<Nat>, +steps: Nat) -> Nat:
  Nat.add(Nat.mul(G.ticks_of(mk), Ta.made(mk, held)), Nat.mul(G.count_of(mk), steps))

# n: how many items it handed over.
law eaten_is:
  for +r: Sp.Rule
  for +ready: Bool
  for +xs: +List<C.Spot>
  for +ys: +List<C.Spot>
  for +j: Nat
  for +did0: Bool
  for +d: Bool
  for +o: Nat
  for +g: Nat
  for +held: +List<Nat>
  for +steps: Nat
  for +rest: Nat
  for +base: +List<Nat>
  for +held2: +List<Nat>
  for +steps2: Nat
  for +rest2: Nat
  for +w: Nat
  for +n: Nat
  for +get: {List.get(&2, C.Spot, ys, j) == Some{C.Make{True{}, did0, o, g, held, steps, rest}} : Maybe<&2, C.Spot>}
  for +old: {did0 == False{} : Bool}
  for +room: Sp.Room(held, G.needs_of(Sp.r_mk(r)), 0n, G.makes_of(Sp.r_mk(r)), G.cap_of(Sp.r_mk(r)))
  for +sm: Ov.Same(base, held2, G.makes_of(Sp.r_mk(r)))
  for +f: Fare(Sp.r_mk(r), held, base, rest, rest2, w)
  for +sum: {Co.five(Ta.Of{Sp.r_mk(r), Sp.r_short(r)}, ys, G.makes_of(Sp.r_mk(r)), Sp.r_m(r)) == Co.more_worth(Nat.mul(G.ticks_of(Sp.r_mk(r)), n), Co.five(Ta.Of{Sp.r_mk(r), Sp.r_short(r)}, xs, G.makes_of(Sp.r_mk(r)), Sp.r_m(r))) : Co.Five}
  for +ho: Honest(Sp.r_late(r), Nat.add(value(Sp.r_mk(r), held, steps), Nat.mul(G.count_of(Sp.r_mk(r)), w)), Nat.add(value(Sp.r_mk(r), held2, steps2), Nat.mul(G.ticks_of(Sp.r_mk(r)), n)))
  for +dw: M.Both(Works(Sp.r_late(r), M.ones(d), w), T.Le(w, 1n+Sp.r_short(r)))
  for +stall: St.OneOf({d == True{} : Bool}, {ready == False{} : Bool})
  Eaten(r, ready, xs, List.set(&2, C.Spot, ys, j, C.Make{False{}, d, o, g, held2, steps2, rest2}), d, w)

def eaten_is(r, ready, xs, ys, j, did0, d, o, g, held, steps, rest, base, held2, steps2, rest2, w, n, get, old, room, sm, f, sum, ho, dw, stall):
  +mk = {Sp.r_mk(r) : G.Maker}
  +q = {Ta.Of{Sp.r_mk(r), Sp.r_short(r)} : Ta.Of}
  +x = {C.Make{True{}, did0, o, g, held, steps, rest} : C.Spot}
  +y = {C.Make{False{}, d, o, g, held2, steps2, rest2} : C.Spot}
  +zs = {List.set(&2, C.Spot, ys, j, y) : +List<C.Spot>}
  +a = {Co.five(q, ys, G.makes_of(mk), Sp.r_m(r)) : Co.Five}
  +b = {Co.more_worth(Nat.mul(G.ticks_of(mk), n), Co.five(q, xs, G.makes_of(mk), Sp.r_m(r))) : Co.Five}
  (lines_are(M.len(G.needs_of(mk)), 0n, mk, Sp.r_short(r), xs, ys, j, Sp.r_m(r), did0, d, o, g, held, steps, rest, base, held2, steps2, rest2, w, get, room, sm, f, A.le_of_eq(Nat.add(M.len(G.needs_of(mk)), 0n), M.len(G.needs_of(mk)), A.add_zero(M.len(G.needs_of(mk)))), Equal.cong(Co.Five, +List<Nat>, k => Fw.c_other(k), a, b, sum)),
    ((yet_num(Ta.sum(q, xs, Ta.Yet{}), Ta.sum(q, ys, Ta.Yet{}), Ta.sum(q, zs, Ta.Yet{}), Equal.cong(Co.Five, Nat, k => Fw.c_yet(k), a, b, sum), Ta.sum_set(q, ys, j, Ta.Yet{}, x, y, get)),
        did_num(Ta.sum(q, xs, Ta.Did{}), Ta.sum(q, ys, Ta.Did{}), Ta.sum(q, zs, Ta.Did{}), M.ones(d), Equal.cong(Co.Five, Nat, k => Fw.c_did(k), a, b, sum),
          (%old : {Nat.add(Ta.sum(q, zs, Ta.Did{}), M.ones(_)) == Nat.add(Ta.sum(q, ys, Ta.Did{}), M.ones(d)) : Nat}
            Ta.sum_set(q, ys, j, Ta.Did{}, x, y, get)))),
      (dw, (worth_num(Sp.r_late(r), Ta.sum(q, xs, Ta.Worth{}), Ta.sum(q, ys, Ta.Worth{}), Ta.sum(q, zs, Ta.Worth{}), Nat.mul(G.ticks_of(mk), n), value(mk, held, steps), value(mk, held2, steps2), Nat.mul(G.count_of(mk), w), Equal.cong(Co.Five, Nat, k => Fw.c_worth(k), a, b, sum), Ta.sum_set(q, ys, j, Ta.Worth{}, x, y, get), ho), stall))))
