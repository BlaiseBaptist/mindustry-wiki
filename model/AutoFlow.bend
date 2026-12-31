import Base
import ./Arith.bend as A
import ./AutoBoard.bend as Bo
import ./AutoCount.bend as Co
import ./AutoDrop.bend as De
import ./AutoEnd.bend as Ed
import ./AutoFire.bend as Fi
import ./AutoFull.bend as Fl
import ./AutoGoes.bend as Go
import ./AutoHead.bend as He
import ./AutoLine.bend as Li
import ./AutoPlan.bend as Pl
import ./AutoPut.bend as Pu
import ./AutoSpot.bend as Sp
import ./AutoState.bend as S
import ./AutoStep.bend as Se
import ./AutoTally.bend as Ta
import ./Blocks.bend as B
import ./Drift.bend as Dr
import ./Machine.bend as M
import ./Moves.bend as Mo
import ./Stock.bend as St
import ./Timing.bend as T

# The head's update from start to end.

# ---- What the counts are after it ----

def c_here(a: Co.Five) -> Nat:
  match a:
    case Co.Five{h, o, y, d, w}:
      h

def c_other(a: Co.Five) -> Nat:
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

# Only the line counts: h.
def only(+h: Nat) -> Co.Five:
  Co.Five{h, 0n, 0n, 0n, 0n}

def no_more(+a: Nat, +b: Nat, +e: {Nat.add(a, 0n) == Nat.add(b, 0n) : Nat}) -> {a == b : Nat}:
  Ta.drop_same(a, b, 0n, e)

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

law flow_five:
  for a: Co.Five
  for b: Co.Five
  for c: Co.Five
  for +q: Nat
  for +dn: Nat
  for +dm: Nat
  for +g: Nat
  for +g2: Nat
  for +e: {Co.plus(a, only(Nat.add(Nat.mul(q, dn), g))) == Co.plus(b, only(Nat.add(Nat.mul(q, dm), g2))) : Co.Five}
  for +f: {Co.more_here(Nat.mul(dm, q), b) == Co.more_here(Nat.mul(dn, q), c) : Co.Five}
  {Co.more_here(g, a) == Co.more_here(g2, c) : Co.Five}

def flow_five(a, b, c, q, dn, dm, g, g2, e, f):
  match a b c:
    case Co.Five{+z, +z1, +z2, +z3, +z4} Co.Five{+y, +y1, +y2, +y3, +y4} Co.Five{+x, +x1, +x2, +x3, +x4}:
      +l = {Co.Five{Nat.add(z, Nat.add(Nat.mul(q, dn), g)), Nat.add(z1, 0n), Nat.add(z2, 0n), Nat.add(z3, 0n), Nat.add(z4, 0n)} : Co.Five}
      +r = {Co.Five{Nat.add(y, Nat.add(Nat.mul(q, dm), g2)), Nat.add(y1, 0n), Nat.add(y2, 0n), Nat.add(y3, 0n), Nat.add(y4, 0n)} : Co.Five}
      +l2 = {Co.Five{Nat.add(y, Nat.mul(dm, q)), y1, y2, y3, y4} : Co.Five}
      +r2 = {Co.Five{Nat.add(x, Nat.mul(dn, q)), x1, x2, x3, x4} : Co.Five}
      Co.five_is(Nat.add(z, g), z1, z2, z3, z4, Nat.add(x, g2), x1, x2, x3, x4,
        flow_eq(z, y, x, q, dn, dm, g, g2, Equal.cong(Co.Five, Nat, k => c_here(k), l, r, e), Equal.cong(Co.Five, Nat, k => c_here(k), l2, r2, f)),
        Equal.trans(Nat, z1, y1, x1, no_more(z1, y1, Equal.cong(Co.Five, Nat, k => c_other(k), l, r, e)), Equal.cong(Co.Five, Nat, k => c_other(k), l2, r2, f)),
        Equal.trans(Nat, z2, y2, x2, no_more(z2, y2, Equal.cong(Co.Five, Nat, k => c_yet(k), l, r, e)), Equal.cong(Co.Five, Nat, k => c_yet(k), l2, r2, f)),
        Equal.trans(Nat, z3, y3, x3, no_more(z3, y3, Equal.cong(Co.Five, Nat, k => c_did(k), l, r, e)), Equal.cong(Co.Five, Nat, k => c_did(k), l2, r2, f)),
        Equal.trans(Nat, z4, y4, x4, no_more(z4, y4, Equal.cong(Co.Five, Nat, k => c_worth(k), l, r, e)), Equal.cong(Co.Five, Nat, k => c_worth(k), l2, r2, f)))

def head_ones(+fresh: Bool, item: M.Item, +quick: Bool, +d: Dr.Due, +g: Nat, +m: Nat, +so: M.Yes(Co.solid(item))) -> {Co.ones(Sp.Head{fresh, item, quick, d, g}, item, m) == only(Nat.add(Nat.mul(Nat.mul(m, Sp.worth(item)), Dr.many(d)), g)) : Co.Five}:
  match item:
    case M.Coal{}:
      {==}
    case M.Sand{}:
      {==}
    case M.Silicon{}:
      Empty.absurd({Co.ones(Sp.Head{fresh, M.Silicon{}, quick, d, g}, M.Silicon{}, m) == only(Nat.add(Nat.mul(Nat.mul(m, Sp.worth(M.Silicon{})), Dr.many(d)), g)) : Co.Five}, M.clash(so))

# xs: at the start of the update, ys: at its end with the old spot.
def flow_set(+xs: +List<Sp.Spot>, +ys: +List<Sp.Spot>, +i: Nat, +item: M.Item, +quick: Bool, +fresh: Bool, +due: Dr.Due, +d: Dr.Due, +g: Nat, +g2: Nat, +m: Nat, +so: M.Yes(Co.solid(item)), +get: {List.get(&2, Sp.Spot, ys, i) == Some{Sp.Head{fresh, item, quick, due, g}} : Maybe<&2, Sp.Spot>},
  +f: {Co.more_here(Nat.mul(Dr.many(d), Nat.mul(m, Sp.worth(item))), Co.five(ys, item, m)) == Co.more_here(Nat.mul(Dr.many(due), Nat.mul(m, Sp.worth(item))), Co.five(xs, item, m)) : Co.Five}) ->
    {Co.more_here(g, Co.five(List.set(&2, Sp.Spot, ys, i, Sp.Head{False{}, item, quick, d, g2}), item, m)) == Co.more_here(g2, Co.five(xs, item, m)) : Co.Five}:
  +x = {Sp.Head{fresh, item, quick, due, g} : Sp.Spot}
  +y = {Sp.Head{False{}, item, quick, d, g2} : Sp.Spot}
  +zs = {List.set(&2, Sp.Spot, ys, i, y) : +List<Sp.Spot>}
  +q = {Nat.mul(m, Sp.worth(item)) : Nat}
  flow_five(Co.five(zs, item, m), Co.five(ys, item, m), Co.five(xs, item, m), q, Dr.many(due), Dr.many(d), g, g2,
    (%head_ones(fresh, item, quick, due, g, m, so) : {Co.plus(Co.five(zs, item, m), _) == Co.plus(Co.five(ys, item, m), only(Nat.add(Nat.mul(q, Dr.many(d)), g2))) : Co.Five}
      %head_ones(False{}, item, quick, d, g2, m, so) : {Co.plus(Co.five(zs, item, m), Co.ones(x, item, m)) == Co.plus(Co.five(ys, item, m), _) : Co.Five}
      Co.five_set(ys, i, x, y, item, m, get)), f)
