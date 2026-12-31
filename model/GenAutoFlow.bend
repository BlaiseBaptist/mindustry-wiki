import Base
import ./Arith.bend as A
import ./GenBlocks.bend as G
import ./GenAutoCert.bend as C
import ./GenAutoCount.bend as Co
import ./GenAutoSpot.bend as Sp
import ./GenAutoTally.bend as Ta
import ./Drift.bend as Dr
import ./Machine.bend as M
import ./Timing.bend as T

# The head's update from start to end.

# ---- What the counts are after it ----

def c_here(a: Co.Five) -> Nat:
  match a:
    case Co.Five{h, o, y, d, w}:
      h

def c_other(a: Co.Five) -> +List<Nat>:
  match a:
    case Co.Five{h, o, y, d, w}:
      o

def c_yet(a: Co.Five) -> Nat:
  match a:
    case Co.Five{h, o, y, d, w}:
      y

def c_did(a: Co.Five) -> Nat:
  match a:
    case Co.Five{h, o, y, d, w}:
      d

def c_worth(a: Co.Five) -> Nat:
  match a:
    case Co.Five{h, o, y, d, w}:
      w

# q: an item. dn items before the update, dm after it, g and g2 the credit.
def flow_eq(+z: Nat, +y: Nat, +x: Nat, +q: Nat, +dn: Nat, +dm: Nat, +g: Nat, +g2: Nat, +a: {Nat.add(z, Nat.add(Nat.mul(q, dn), g)) == Nat.add(y, Nat.add(Nat.mul(q, dm), g2)) : Nat}, +b: {Nat.add(y, Nat.mul(dm, q)) == Nat.add(x, Nat.mul(dn, q)) : Nat}) -> {Nat.add(z, g) == Nat.add(x, g2) : Nat}:
  +b2 = {(%A.mul_comm(dm, q) : {Nat.add(y, _) == Nat.add(x, Nat.mul(q, dn)) : Nat}
    %A.mul_comm(dn, q) : {Nat.add(y, Nat.mul(dm, q)) == Nat.add(x, _) : Nat}
    b) : {Nat.add(y, Nat.mul(q, dm)) == Nat.add(x, Nat.mul(q, dn)) : Nat}}
  +u = {Nat.mul(q, dn) : Nat}
  +v = {Nat.mul(q, dm) : Nat}
  A.le_antisym(Nat.add(z, g), Nat.add(x, g2),
    T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{4n}, T.V{1n}}}, T.Plus{T.V{6n}, T.Plus{T.V{5n}, T.V{3n}}}}, T.Claim{T.Plus{T.V{6n}, T.V{5n}}, T.Plus{T.V{2n}, T.V{4n}}}], [z, g, x, g2, u, v, y],
      (A.le_of_eq(Nat.add(z, Nat.add(u, g)), Nat.add(y, Nat.add(v, g2)), a), (A.le_of_eq(Nat.add(y, v), Nat.add(x, u), b2), Unit{})), {==}),
    T.lin(T.Claim{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.V{0n}, T.V{1n}}}, [T.Claim{T.Plus{T.V{6n}, T.Plus{T.V{5n}, T.V{3n}}}, T.Plus{T.V{0n}, T.Plus{T.V{4n}, T.V{1n}}}}, T.Claim{T.Plus{T.V{2n}, T.V{4n}}, T.Plus{T.V{6n}, T.V{5n}}}], [z, g, x, g2, u, v, y],
      (A.le_of_eq(Nat.add(y, Nat.add(v, g2)), Nat.add(z, Nat.add(u, g)), Equal.sym(Nat, Nat.add(z, Nat.add(u, g)), Nat.add(y, Nat.add(v, g2)), a)), (A.le_of_eq(Nat.add(x, u), Nat.add(y, v), Equal.sym(Nat, Nat.add(y, v), Nat.add(x, u), b2)), Unit{})), {==}))

# Two heads of the item look the same to the sums of the others.
def other_one(b: Bool, +i: Nat, +item: Nat, +x: Nat, +y: Nat, +is0: {Nat.is_eq(i, item) == b : Bool}) -> {C.when(Bool.not(b), C.when(Nat.is_eq(item, i), x)) == C.when(Bool.not(b), C.when(Nat.is_eq(item, i), y)) : Nat}:
  match b:
    case True{}:
      {==}
    case False{}:
      %Equal.sym(Bool, Nat.is_eq(item, i), False{}, Equal.trans(Bool, Nat.is_eq(item, i), Nat.is_eq(i, item), False{}, Co.eq_turn(item, i), is0)) : {C.when(_, x) == C.when(_, y) : Nat}
      {==}

def ones_head(+mk: G.Maker, +short: Nat, +item: Nat, +m: Nat, n: Nat, +i: Nat, +quick: Bool, +fresh: Bool, +due: Dr.Due, +g: Nat, +fresh2: Bool, +d: Dr.Due, +g2: Nat) ->
    {Co.ones_of(Ta.Of{mk, short}, C.Head{fresh, item, quick, due, g}, item, m, n, i) == Co.ones_of(Ta.Of{mk, short}, C.Head{fresh2, item, quick, d, g2}, item, m, n, i) : +List<Nat>}:
  match n:
    case 0n:
      {==}
    case 1n++k:
      +a = {Nat.add(Nat.mul(Nat.mul(m, G.ticks_of(mk)), Dr.many(due)), g) : Nat}
      +b = {Nat.add(Nat.mul(Nat.mul(m, G.ticks_of(mk)), Dr.many(d)), g2) : Nat}
      Co.cons_is(C.when(Bool.not(Nat.is_eq(i, item)), C.when(Nat.is_eq(item, i), a)), C.when(Bool.not(Nat.is_eq(i, item)), C.when(Nat.is_eq(item, i), b)), Co.ones_of(Ta.Of{mk, short}, C.Head{fresh, item, quick, due, g}, item, m, k, 1n+i), Co.ones_of(Ta.Of{mk, short}, C.Head{fresh2, item, quick, d, g2}, item, m, k, 1n+i),
        other_one(Nat.is_eq(i, item), i, item, a, b, {==}), ones_head(mk, short, item, m, k, 1n+i, quick, fresh, due, g, fresh2, d, g2))

# The sum of the item itself.
def head_here(+mk: G.Maker, +short: Nat, +ys: +List<C.Spot>, +i: Nat, +item: Nat, +quick: Bool, +fresh: Bool, +due: Dr.Due, +d: Dr.Due, +g: Nat, +g2: Nat, +m: Nat, +get: {List.get(&2, C.Spot, ys, i) == Some{C.Head{fresh, item, quick, due, g}} : Maybe<&2, C.Spot>}) ->
    {Nat.add(Ta.sum(Ta.Of{mk, short}, List.set(&2, C.Spot, ys, i, C.Head{False{}, item, quick, d, g2}), Ta.InLine{item, m}), Nat.add(Nat.mul(Nat.mul(m, G.ticks_of(mk)), Dr.many(due)), g)) == Nat.add(Ta.sum(Ta.Of{mk, short}, ys, Ta.InLine{item, m}), Nat.add(Nat.mul(Nat.mul(m, G.ticks_of(mk)), Dr.many(d)), g2)) : Nat}:
  +zs = {List.set(&2, C.Spot, ys, i, C.Head{False{}, item, quick, d, g2}) : +List<C.Spot>}
  %A.is_eq_refl(item) : {Nat.add(Ta.sum(Ta.Of{mk, short}, zs, Ta.InLine{item, m}), C.when(_, Nat.add(Nat.mul(Nat.mul(m, G.ticks_of(mk)), Dr.many(due)), g))) == Nat.add(Ta.sum(Ta.Of{mk, short}, ys, Ta.InLine{item, m}), C.when(_, Nat.add(Nat.mul(Nat.mul(m, G.ticks_of(mk)), Dr.many(d)), g2))) : Nat}
  Ta.sum_set(Ta.Of{mk, short}, ys, i, Ta.InLine{item, m}, C.Head{fresh, item, quick, due, g}, C.Head{False{}, item, quick, d, g2}, get)

# xs: at the start of the update, ys: at its end with the old spot.
def flow_set(+mk: G.Maker, +short: Nat, +xs: +List<C.Spot>, +ys: +List<C.Spot>, +i: Nat, +item: Nat, +quick: Bool, +fresh: Bool, +due: Dr.Due, +d: Dr.Due, +g: Nat, +g2: Nat, +m: Nat, +get: {List.get(&2, C.Spot, ys, i) == Some{C.Head{fresh, item, quick, due, g}} : Maybe<&2, C.Spot>},
  +f: {Co.more_here(Nat.mul(Dr.many(d), Nat.mul(m, G.ticks_of(mk))), Co.five(Ta.Of{mk, short}, ys, item, m)) == Co.more_here(Nat.mul(Dr.many(due), Nat.mul(m, G.ticks_of(mk))), Co.five(Ta.Of{mk, short}, xs, item, m)) : Co.Five}) ->
    {Co.more_here(g, Co.five(Ta.Of{mk, short}, List.set(&2, C.Spot, ys, i, C.Head{False{}, item, quick, d, g2}), item, m)) == Co.more_here(g2, Co.five(Ta.Of{mk, short}, xs, item, m)) : Co.Five}:
  +o = {Ta.Of{mk, short} : Ta.Of}
  +x = {C.Head{fresh, item, quick, due, g} : C.Spot}
  +y = {C.Head{False{}, item, quick, d, g2} : C.Spot}
  +zs = {List.set(&2, C.Spot, ys, i, y) : +List<C.Spot>}
  +q = {Nat.mul(m, G.ticks_of(mk)) : Nat}
  +n = {Co.items_of(o) : Nat}
  +l = {Co.more_here(Nat.mul(Dr.many(d), q), Co.five(o, ys, item, m)) : Co.Five}
  +r = {Co.more_here(Nat.mul(Dr.many(due), q), Co.five(o, xs, item, m)) : Co.Five}
  Co.five_is(Nat.add(Ta.sum(o, zs, Ta.InLine{item, m}), g), Co.others(o, zs, item, m, n, 0n), Ta.sum(o, zs, Ta.Yet{}), Ta.sum(o, zs, Ta.Did{}), Ta.sum(o, zs, Ta.Worth{}),
    Nat.add(Ta.sum(o, xs, Ta.InLine{item, m}), g2), Co.others(o, xs, item, m, n, 0n), Ta.sum(o, xs, Ta.Yet{}), Ta.sum(o, xs, Ta.Did{}), Ta.sum(o, xs, Ta.Worth{}),
    flow_eq(Ta.sum(o, zs, Ta.InLine{item, m}), Ta.sum(o, ys, Ta.InLine{item, m}), Ta.sum(o, xs, Ta.InLine{item, m}), q, Dr.many(due), Dr.many(d), g, g2, head_here(mk, short, ys, i, item, quick, fresh, due, d, g, g2, m, get), Equal.cong(Co.Five, Nat, k => c_here(k), l, r, f)),
    Equal.trans(+List<Nat>, Co.others(o, zs, item, m, n, 0n), Co.others(o, ys, item, m, n, 0n), Co.others(o, xs, item, m, n, 0n), Co.others_same(o, ys, i, x, y, item, m, n, 0n, get, ones_head(mk, short, item, m, n, 0n, quick, fresh, due, g, False{}, d, g2)), Equal.cong(Co.Five, +List<Nat>, k => c_other(k), l, r, f)),
    Equal.trans(Nat, Ta.sum(o, zs, Ta.Yet{}), Ta.sum(o, ys, Ta.Yet{}), Ta.sum(o, xs, Ta.Yet{}), Ta.sum_same(o, ys, i, Ta.Yet{}, x, y, get, {==}), Equal.cong(Co.Five, Nat, k => c_yet(k), l, r, f)),
    Equal.trans(Nat, Ta.sum(o, zs, Ta.Did{}), Ta.sum(o, ys, Ta.Did{}), Ta.sum(o, xs, Ta.Did{}), Ta.sum_same(o, ys, i, Ta.Did{}, x, y, get, {==}), Equal.cong(Co.Five, Nat, k => c_did(k), l, r, f)),
    Equal.trans(Nat, Ta.sum(o, zs, Ta.Worth{}), Ta.sum(o, ys, Ta.Worth{}), Ta.sum(o, xs, Ta.Worth{}), Ta.sum_same(o, ys, i, Ta.Worth{}, x, y, get, {==}), Equal.cong(Co.Five, Nat, k => c_worth(k), l, r, f)))
