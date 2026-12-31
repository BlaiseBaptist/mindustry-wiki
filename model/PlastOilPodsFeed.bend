import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as D
import ./FluidOne.bend as Q0
import ./FluidSums.bend as S
import ./FourRuns.bend as Fo
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Law.bend as L
import ./Machine.bend as M
import ./PlastOilCells.bend as K
import ./PlastOilClock.bend as C
import ./PlastOilTurns.bend as V
import ./PlastOne.bend as P0
import ./Timing.bend as T

# The feed with pods, beside the compressor.
# Written by explore/plastoil/join/join.py from explore/fluids/proof/feed.src.

def load_of(r: Q0.Ride) -> G.Load:
  match r:
    case Q0.R0{}:
      G.Empty{}
    case Q0.R1{p}:
      G.One{2n, p}
    case Q0.R2{p, q}:
      G.Two{2n, p, 2n, q}
    case Q0.R3{p, q, y}:
      G.Three{2n, p, 2n, q, 2n, y}

def more(r: Q0.Ride) -> Q0.Ride:
  match r:
    case Q0.R0{}:
      Q0.R1{0}
    case Q0.R1{p}:
      Q0.R2{p, 0}
    case Q0.R2{p, q}:
      Q0.R3{p, q, 0}
    case Q0.R3{p, q, y}:
      Q0.R3{p, q, y}

def low_at(r: Q0.Ride, +low: U32) -> U32:
  match r:
    case Q0.R0{}:
      M.one()
    case Q0.R1{p}:
      low
    case Q0.R2{p, q}:
      low
    case Q0.R3{p, q, y}:
      low

def Free(r: Q0.Ride) -> Data:
  match r:
    case Q0.R0{}:
      Unit
    case Q0.R1{p}:
      Unit
    case Q0.R2{p, q}:
      Unit
    case Q0.R3{p, q, y}:
      Empty

# The belt takes nothing now.
def Shut(r: Q0.Ride, +low: U32) -> Data:
  match r:
    case Q0.R0{}:
      Empty
    case Q0.R1{p}:
      {U32.is_le(M.gap(), low) == False{} : Bool}
    case Q0.R2{p, q}:
      {U32.is_le(M.gap(), low) == False{} : Bool}
    case Q0.R3{p, q, y}:
      Unit


# What the feed gets done: an item more on the belt, or nothing.
def Fed(+tc: M.Timing, +oc: Fo.Three, +fc: Maybe<&2, Nat>, +ac: Bool, +xc: P0.St, +hc0: Nat, +hc1: Nat, +hc2: Nat, +z: C.Brew, +ws: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +a: Nat, +p: U32, +turn: Nat, +n3: Nat, +r: Q0.Ride, +low: U32, +n1: Nat, +todo: +List<Nat>) -> Type:
  ({G.give(K.parts(tc, z, oc, ws, s, fc, ac, f3, al), B.Tick{fi, be, tt, w}, Some{5n}, Game.South{}, B.supply(7n), 2n, G.Work{K.cellz(xc, z, a, p, turn, r, low, n1, n3), Nil{}, todo, K.sold_of(xc), False{}, False{}}) == Some{G.Work{K.cellz(xc, z, a, p, turn, more(r), low_at(r, low), 0n, n3), Nil{}, M.wake(Nat.is_eq(Q0.nap1(r, n1), 60n), 5n, todo), K.sold_of(xc), False{}, False{}}} : Maybe<&2, G.Work>} & Free(r)) | ({G.give(K.parts(tc, z, oc, ws, s, fc, ac, f3, al), B.Tick{fi, be, tt, w}, Some{5n}, Game.South{}, B.supply(7n), 2n, G.Work{K.cellz(xc, z, a, p, turn, r, low, n1, n3), Nil{}, todo, K.sold_of(xc), False{}, False{}}) == None{} : Maybe<&2, G.Work>} & Shut(r, low))

def feed_r1(c: Bool, +tc: M.Timing, +oc: Fo.Three, +fc: Maybe<&2, Nat>, +ac: Bool, +xc: P0.St, +hc0: Nat, +hc1: Nat, +hc2: Nat, +z: C.Brew, +ws: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +a: Nat, +p: U32, +turn: Nat, +n3: Nat, +x: U32, +low: U32, +n1: Nat, +todo: +List<Nat>, +ec: {U32.is_le(M.gap(), low) == c : Bool}) -> Fed(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, a, p, turn, n3, Q0.R1{x}, low, n1, todo):
  match c:
    case False{}:
      Inr{((%Equal.sym(Bool, U32.is_le(M.gap(), low), False{}, ec) : {G.sent(G.taken(G.belt_in(_ && True{}, load_of(Q0.R1{x}), 2n, 0, low)), K.parts(tc, z, oc, ws, s, fc, ac, f3, al), B.Tick{fi, be, tt, w}, Some{5n}, Game.South{}, B.supply(7n), 2n, G.Work{K.cellz(xc, z, a, p, turn, Q0.R1{x}, low, n1, n3), Nil{}, todo, K.sold_of(xc), False{}, False{}}) == None{} : Maybe<&2, G.Work>}
        {==}), ec)}
    case True{}:
      Inl{((%Equal.sym(Bool, U32.is_le(M.gap(), low), True{}, ec) : {G.sent(G.taken(G.belt_in(_ && True{}, load_of(Q0.R1{x}), 2n, 0, low)), K.parts(tc, z, oc, ws, s, fc, ac, f3, al), B.Tick{fi, be, tt, w}, Some{5n}, Game.South{}, B.supply(7n), 2n, G.Work{K.cellz(xc, z, a, p, turn, Q0.R1{x}, low, n1, n3), Nil{}, todo, K.sold_of(xc), False{}, False{}}) == Some{G.Work{K.cellz(xc, z, a, p, turn, more(Q0.R1{x}), low_at(Q0.R1{x}, low), 0n, n3), Nil{}, M.wake(Nat.is_eq(Q0.nap1(Q0.R1{x}, n1), 60n), 5n, todo), K.sold_of(xc), False{}, False{}}} : Maybe<&2, G.Work>}
        (%Equal.sym(Bool, U32.is_le(M.gap(), low), True{}, ec) : {Some{G.stored(G.belt_in(_ && True{}, load_of(Q0.R1{x}), 2n, 0, low), Nat.is_eq(Q0.nap1(Q0.R1{x}, n1), 60n), Some{5n}, G.Work{K.cellz(xc, z, a, p, turn, Q0.R1{x}, low, n1, n3), Nil{}, todo, K.sold_of(xc), False{}, False{}})} == Some{G.Work{K.cellz(xc, z, a, p, turn, more(Q0.R1{x}), low_at(Q0.R1{x}, low), 0n, n3), Nil{}, M.wake(Nat.is_eq(Q0.nap1(Q0.R1{x}, n1), 60n), 5n, todo), K.sold_of(xc), False{}, False{}}} : Maybe<&2, G.Work>}
        {==})), Unit{})}

def feed_r2(c: Bool, +tc: M.Timing, +oc: Fo.Three, +fc: Maybe<&2, Nat>, +ac: Bool, +xc: P0.St, +hc0: Nat, +hc1: Nat, +hc2: Nat, +z: C.Brew, +ws: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +a: Nat, +p: U32, +turn: Nat, +n3: Nat, +x: U32, +y: U32, +low: U32, +n1: Nat, +todo: +List<Nat>, +ec: {U32.is_le(M.gap(), low) == c : Bool}) -> Fed(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, a, p, turn, n3, Q0.R2{x, y}, low, n1, todo):
  match c:
    case False{}:
      Inr{((%Equal.sym(Bool, U32.is_le(M.gap(), low), False{}, ec) : {G.sent(G.taken(G.belt_in(_ && True{}, load_of(Q0.R2{x, y}), 2n, 0, low)), K.parts(tc, z, oc, ws, s, fc, ac, f3, al), B.Tick{fi, be, tt, w}, Some{5n}, Game.South{}, B.supply(7n), 2n, G.Work{K.cellz(xc, z, a, p, turn, Q0.R2{x, y}, low, n1, n3), Nil{}, todo, K.sold_of(xc), False{}, False{}}) == None{} : Maybe<&2, G.Work>}
        {==}), ec)}
    case True{}:
      Inl{((%Equal.sym(Bool, U32.is_le(M.gap(), low), True{}, ec) : {G.sent(G.taken(G.belt_in(_ && True{}, load_of(Q0.R2{x, y}), 2n, 0, low)), K.parts(tc, z, oc, ws, s, fc, ac, f3, al), B.Tick{fi, be, tt, w}, Some{5n}, Game.South{}, B.supply(7n), 2n, G.Work{K.cellz(xc, z, a, p, turn, Q0.R2{x, y}, low, n1, n3), Nil{}, todo, K.sold_of(xc), False{}, False{}}) == Some{G.Work{K.cellz(xc, z, a, p, turn, more(Q0.R2{x, y}), low_at(Q0.R2{x, y}, low), 0n, n3), Nil{}, M.wake(Nat.is_eq(Q0.nap1(Q0.R2{x, y}, n1), 60n), 5n, todo), K.sold_of(xc), False{}, False{}}} : Maybe<&2, G.Work>}
        (%Equal.sym(Bool, U32.is_le(M.gap(), low), True{}, ec) : {Some{G.stored(G.belt_in(_ && True{}, load_of(Q0.R2{x, y}), 2n, 0, low), Nat.is_eq(Q0.nap1(Q0.R2{x, y}, n1), 60n), Some{5n}, G.Work{K.cellz(xc, z, a, p, turn, Q0.R2{x, y}, low, n1, n3), Nil{}, todo, K.sold_of(xc), False{}, False{}})} == Some{G.Work{K.cellz(xc, z, a, p, turn, more(Q0.R2{x, y}), low_at(Q0.R2{x, y}, low), 0n, n3), Nil{}, M.wake(Nat.is_eq(Q0.nap1(Q0.R2{x, y}, n1), 60n), 5n, todo), K.sold_of(xc), False{}, False{}}} : Maybe<&2, G.Work>}
        {==})), Unit{})}

def feed_r3(c: Bool, +tc: M.Timing, +oc: Fo.Three, +fc: Maybe<&2, Nat>, +ac: Bool, +xc: P0.St, +hc0: Nat, +hc1: Nat, +hc2: Nat, +z: C.Brew, +ws: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +a: Nat, +p: U32, +turn: Nat, +n3: Nat, +x: U32, +y: U32, +b: U32, +low: U32, +n1: Nat, +todo: +List<Nat>, +ec: {U32.is_le(M.gap(), low) == c : Bool}) -> Fed(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, a, p, turn, n3, Q0.R3{x, y, b}, low, n1, todo):
  match c:
    case False{}:
      Inr{((%Equal.sym(Bool, U32.is_le(M.gap(), low), False{}, ec) : {G.sent(G.taken(G.belt_in(_ && True{}, load_of(Q0.R3{x, y, b}), 2n, 0, low)), K.parts(tc, z, oc, ws, s, fc, ac, f3, al), B.Tick{fi, be, tt, w}, Some{5n}, Game.South{}, B.supply(7n), 2n, G.Work{K.cellz(xc, z, a, p, turn, Q0.R3{x, y, b}, low, n1, n3), Nil{}, todo, K.sold_of(xc), False{}, False{}}) == None{} : Maybe<&2, G.Work>}
        {==}), Unit{})}
    case True{}:
      Inr{((%Equal.sym(Bool, U32.is_le(M.gap(), low), True{}, ec) : {G.sent(G.taken(G.belt_in(_ && True{}, load_of(Q0.R3{x, y, b}), 2n, 0, low)), K.parts(tc, z, oc, ws, s, fc, ac, f3, al), B.Tick{fi, be, tt, w}, Some{5n}, Game.South{}, B.supply(7n), 2n, G.Work{K.cellz(xc, z, a, p, turn, Q0.R3{x, y, b}, low, n1, n3), Nil{}, todo, K.sold_of(xc), False{}, False{}}) == None{} : Maybe<&2, G.Work>}
        {==}), Unit{})}

def feeds(r: Q0.Ride, +tc: M.Timing, +oc: Fo.Three, +fc: Maybe<&2, Nat>, +ac: Bool, +xc: P0.St, +hc0: Nat, +hc1: Nat, +hc2: Nat, +z: C.Brew, +ws: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +a: Nat, +p: U32, +turn: Nat, +n3: Nat, +low: U32, +n1: Nat, +todo: +List<Nat>) -> Fed(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, a, p, turn, n3, r, low, n1, todo):
  match r:
    case Q0.R0{}:
      Inl{({==}, Unit{})}
    case Q0.R1{+x}:
      feed_r1(U32.is_le(M.gap(), low), tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, a, p, turn, n3, x, low, n1, todo, {==})
    case Q0.R2{+x, +y}:
      feed_r2(U32.is_le(M.gap(), low), tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, a, p, turn, n3, x, y, low, n1, todo, {==})
    case Q0.R3{+x, +y, +b}:
      feed_r3(U32.is_le(M.gap(), low), tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, a, p, turn, n3, x, y, b, low, n1, todo, {==})

# ---- The new item has all the time it needs ----

def zero_near(+s: U32, +gp: U32, +o1: U32, +v: Nat, +E: Nat, +h: Nat, +y: Nat, +gear: Q0.Gear(s, o1, gp, v, E, h)) -> Q0.Near(o1, v, 0, S.later(E, y)):
  D.longer(o1, 0, v, E, S.later(E, y), Q0.anywhere(s, o1, gp, v, E, h, 0, gear), S.later_l(E, y))

def low_later(+o1: U32, +v: Nat, +E: Nat, +h: Nat, +low: U32, +e: Nat, +o: Q0.Near(o1, v, low, e)) -> Q0.Near(o1, v, low, S.later(E, Nat.add(e, h))):
  D.longer(o1, low, v, e, S.later(E, Nat.add(e, h)), o, A.le_trans(e, Nat.add(e, h), S.later(E, Nat.add(e, h)), A.le_add_r(e, h), S.later_r(E, Nat.add(e, h))))

def rides_first(+x: U32, +s: U32, +gp: U32, +o1: U32, +v: Nat, +E: Nat, +h: Nat, +gear: Q0.Gear(s, o1, gp, v, E, h)) -> Q0.Rides(o1, v, Q0.R1{0}, S.W1{E}, x):
  ((D.k10(), Q0.anywhere(s, o1, gp, v, E, h, 0, gear)), Q0.anywhere(s, o1, gp, v, E, h, x, gear))

def rides_more(r: Q0.Ride, row: S.Row, +s: U32, +gp: U32, +o1: U32, +v: Nat, +E: Nat, +h: Nat, +low: U32, +x: U32, +ex: {low_at(r, low) == x : U32}, +gear: Q0.Gear(s, o1, gp, v, E, h), free: Free(r), rid: Q0.Rides(o1, v, r, row, low)) -> Q0.Rides(o1, v, more(r), S.push(row, E, h), x):
  match r row:
    case Q0.R0{} S.W0{}:
      rides_first(x, s, gp, o1, v, E, h, gear)
    case Q0.R1{+p} S.W1{+e}:
      (c, b) = rid
      (c, ((D.k10(), zero_near(s, gp, o1, v, E, h, Nat.add(e, h), gear)), (%ex : Q0.Near(o1, v, _, S.later(E, Nat.add(e, h))); low_later(o1, v, E, h, low, e, b))))
    case Q0.R2{+p, +q} S.W2{+e, +f}:
      (c, (c2, b)) = rid
      (c, (c2, ((D.k10(), zero_near(s, gp, o1, v, E, h, Nat.add(f, h), gear)), (%ex : Q0.Near(o1, v, _, S.later(E, Nat.add(f, h))); low_later(o1, v, E, h, low, f, b)))))
    case Q0.R3{p, q, y} S.W3{e, f, i}:
      Empty.absurd(Q0.Rides(o1, v, Q0.R3{p, q, y}, S.W3{e, f, i}, x), free)
    case Q0.R0{} S.W1{e}:
      Empty.absurd(Q0.Rides(o1, v, more(Q0.R0{}), S.push(S.W1{e}, E, h), x), rid)
    case Q0.R0{} S.W2{e, i}:
      Empty.absurd(Q0.Rides(o1, v, more(Q0.R0{}), S.push(S.W2{e, i}, E, h), x), rid)
    case Q0.R0{} S.W3{e, i, j}:
      Empty.absurd(Q0.Rides(o1, v, more(Q0.R0{}), S.push(S.W3{e, i, j}, E, h), x), rid)
    case Q0.R1{x9} S.W0{}:
      Empty.absurd(Q0.Rides(o1, v, more(Q0.R1{x9}), S.push(S.W0{}, E, h), x), rid)
    case Q0.R1{x9} S.W2{e, i}:
      Empty.absurd(Q0.Rides(o1, v, more(Q0.R1{x9}), S.push(S.W2{e, i}, E, h), x), rid)
    case Q0.R1{x9} S.W3{e, i, j}:
      Empty.absurd(Q0.Rides(o1, v, more(Q0.R1{x9}), S.push(S.W3{e, i, j}, E, h), x), rid)
    case Q0.R2{x9, y} S.W0{}:
      Empty.absurd(Q0.Rides(o1, v, more(Q0.R2{x9, y}), S.push(S.W0{}, E, h), x), rid)
    case Q0.R2{x9, y} S.W1{e}:
      Empty.absurd(Q0.Rides(o1, v, more(Q0.R2{x9, y}), S.push(S.W1{e}, E, h), x), rid)
    case Q0.R2{x9, y} S.W3{e, i, j}:
      Empty.absurd(Q0.Rides(o1, v, more(Q0.R2{x9, y}), S.push(S.W3{e, i, j}, E, h), x), rid)
    case Q0.R3{x9, y, b} S.W0{}:
      Empty.absurd(Q0.Rides(o1, v, more(Q0.R3{x9, y, b}), S.push(S.W0{}, E, h), x), rid)
    case Q0.R3{x9, y, b} S.W1{e}:
      Empty.absurd(Q0.Rides(o1, v, more(Q0.R3{x9, y, b}), S.push(S.W1{e}, E, h), x), rid)
    case Q0.R3{x9, y, b} S.W2{e, i}:
      Empty.absurd(Q0.Rides(o1, v, more(Q0.R3{x9, y, b}), S.push(S.W2{e, i}, E, h), x), rid)

def room(r: Q0.Ride, row: S.Row, +o1: U32, +v: Nat, +low: U32, free: Free(r), rid: Q0.Rides(o1, v, r, row, low)) -> S.Room(row):
  match r row:
    case Q0.R0{} S.W0{}:
      Unit{}
    case Q0.R1{p} S.W1{e}:
      Unit{}
    case Q0.R2{p, q} S.W2{e, f}:
      Unit{}
    case Q0.R3{p, q, y} S.W3{e, f, i}:
      free
    case Q0.R0{} S.W1{e}:
      Empty.absurd(S.Room(S.W1{e}), rid)
    case Q0.R0{} S.W2{e, i}:
      Empty.absurd(S.Room(S.W2{e, i}), rid)
    case Q0.R0{} S.W3{e, i, j}:
      Empty.absurd(S.Room(S.W3{e, i, j}), rid)
    case Q0.R1{x} S.W0{}:
      Empty.absurd(S.Room(S.W0{}), rid)
    case Q0.R1{x} S.W2{e, i}:
      Empty.absurd(S.Room(S.W2{e, i}), rid)
    case Q0.R1{x} S.W3{e, i, j}:
      Empty.absurd(S.Room(S.W3{e, i, j}), rid)
    case Q0.R2{x, y} S.W0{}:
      Empty.absurd(S.Room(S.W0{}), rid)
    case Q0.R2{x, y} S.W1{e}:
      Empty.absurd(S.Room(S.W1{e}), rid)
    case Q0.R2{x, y} S.W3{e, i, j}:
      Empty.absurd(S.Room(S.W3{e, i, j}), rid)
    case Q0.R3{x, y, b} S.W0{}:
      Empty.absurd(S.Room(S.W0{}), rid)
    case Q0.R3{x, y, b} S.W1{e}:
      Empty.absurd(S.Room(S.W1{e}), rid)
    case Q0.R3{x, y, b} S.W2{e, i}:
      Empty.absurd(S.Room(S.W2{e, i}), rid)

# ---- An item that has to wait ----

def not_more(+x: Nat, +y: Nat, +v: Nat, +o: T.Le(1n+Nat.mul(x, v), Nat.mul(y, v)), b: Bool, +e: {Nat.is_le(y, x) == b : Bool}) -> T.Le(1n+x, y):
  match b:
    case False{}:
      A.succ_le_of_lt(x, y, A.lt_of_le_false(y, x, e))
    case True{}:
      Empty.absurd(T.Le(1n+x, y), T.apart(Nat.mul(y, v), Nat.mul(x, v), o, A.mul_le_mul_r(y, x, v, e)))

def close_sum(+gp: U32, +o1: U32, +low: U32, +E: Nat, +h: Nat, +v: Nat, +e: Nat, +a: T.Le(Nat.add(T.val(gp), Nat.mul(Nat.sub(E, h), v)), T.val(o1)), +b: T.Le(T.val(o1), Nat.add(T.val(low), Nat.mul(e, v))), +c: T.Le(Nat.add(1n, T.val(low)), T.val(gp))) -> T.Le(Nat.add(1n, Nat.mul(Nat.sub(E, h), v)), Nat.mul(e, v)):
  T.lin(T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, [T.Claim{T.Plus{T.V{2n}, T.V{0n}}, T.V{3n}}, T.Claim{T.V{3n}, T.Plus{T.V{4n}, T.V{1n}}}, T.Claim{T.Plus{T.K{1n}, T.V{4n}}, T.V{2n}}], [Nat.mul(Nat.sub(E, h), v), Nat.mul(e, v), T.val(gp), T.val(o1), T.val(low)], (a, (b, (c, Unit{}))), {==})

def wait_sum(+E: Nat, +h: Nat, +e: Nat, +a: T.Le(Nat.add(1n, Nat.sub(E, h)), e), +b: T.Le(E, Nat.add(Nat.sub(E, h), h))) -> T.Le(Nat.add(1n, E), Nat.add(e, h)):
  T.lin(T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.Plus{T.K{1n}, T.V{3n}}, T.V{1n}}, T.Claim{T.V{0n}, T.Plus{T.V{3n}, T.V{2n}}}], [E, e, h, Nat.sub(E, h)], (a, (b, Unit{})), {==})

def gap_low(+s: U32, +o1: U32, +gp: U32, +v: Nat, +E: Nat, +h: Nat, +low: U32, +gear: Q0.Gear(s, o1, gp, v, E, h), +shut: {U32.is_le(M.gap(), low) == False{} : Bool}) -> T.Le(1n+T.val(low), T.val(gp)):
  T.nle_val(gp, low, (%D.speed_apart(o1, gp, s, v, h, Q0.gear_speed(s, o1, gp, v, E, h, gear)) : {U32.is_le(_, low) == False{} : Bool}
    shut))

def gear_close(+s: U32, +o1: U32, +gp: U32, +v: Nat, +E: Nat, +h: Nat, gear: Q0.Gear(s, o1, gp, v, E, h)) -> T.Le(Nat.add(T.val(gp), Nat.mul(Nat.sub(E, h), v)), T.val(o1)):
  (a, (b, (c, (d, e)))) = gear
  c

def gear_most(+s: U32, +o1: U32, +gp: U32, +v: Nat, +E: Nat, +h: Nat, gear: Q0.Gear(s, o1, gp, v, E, h)) -> T.Le(E, Nat.add(Nat.sub(E, h), h)):
  (a, (b, (c, (d, e)))) = gear
  d

def gear_three(+s: U32, +o1: U32, +gp: U32, +v: Nat, +E: Nat, +h: Nat, gear: Q0.Gear(s, o1, gp, v, E, h)) -> T.Le(E, Nat.mul(3n, h)):
  (a, (b, (c, (d, e)))) = gear
  e

# No room behind the last item: it is close to the inlet.
def near_in(+s: U32, +o1: U32, +gp: U32, +v: Nat, +E: Nat, +h: Nat, +low: U32, +e: Nat, +gear: Q0.Gear(s, o1, gp, v, E, h), +shut: {U32.is_le(M.gap(), low) == False{} : Bool}, +o: Q0.Near(o1, v, low, e)) -> T.Le(1n+E, Nat.add(e, h)):
  wait_sum(E, h, e, not_more(Nat.sub(E, h), e, v, close_sum(gp, o1, low, E, h, v, e, gear_close(s, o1, gp, v, E, h, gear), o, gap_low(s, o1, gp, v, E, h, low, gear, shut)), Nat.is_le(e, Nat.sub(E, h)), {==}), gear_most(s, o1, gp, v, E, h, gear))

def three_sum(+E: Nat, +h: Nat, +e: Nat, +f: Nat, +i: Nat, +a: T.Le(1n, e), +b: T.Le(Nat.add(e, h), f), +c: T.Le(Nat.add(f, h), i), +d: T.Le(E, Nat.mul(3n, h))) -> T.Le(Nat.add(1n, E), Nat.add(i, h)):
  T.lin(T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.K{1n}, T.V{3n}}, T.Claim{T.Plus{T.V{3n}, T.V{2n}}, T.V{4n}}, T.Claim{T.Plus{T.V{4n}, T.V{2n}}, T.V{1n}}, T.Claim{T.V{0n}, T.Times{3n, T.V{2n}}}], [E, i, h, e, f], (a, (b, (c, (d, Unit{})))), {==})

def waits_if(l: Nat, +E: Nat, +h: Nat, +row: S.Row, on: S.Some_on(row), o: T.Le(1n+E, Nat.add(S.last_of(row), h))) -> S.Waits(l, E, h, row):
  match l:
    case 0n:
      Unit{}
    case 1n+x:
      (on, o)

def dues_of(+k: Nat, +c: Nat, +E: Nat, +h: Nat, +g: Nat, +l: Nat, +a: Nat, +left: Nat, +d: Nat, +row: S.Row, +f0: Nat, +f1: Nat, +q: Nat, st: S.Stock(k, c, E, h, g, l, a, left, d, row, f0, f1, q)) -> S.Dues(row, a, k, c, E, h, left, f1, d):
  (x, (cap, (dues, queue))) = st
  dues

def waits(r: Q0.Ride, row: S.Row, +l: Nat, +s: U32, +o1: U32, +gp: U32, +v: Nat, +E: Nat, +h: Nat, +low: U32, +k: Nat, +c: Nat, +a: Nat, +left: Nat, +f1: Nat, +d: Nat, +gear: Q0.Gear(s, o1, gp, v, E, h), shut: Shut(r, low), dues: S.Dues(row, a, k, c, E, h, left, f1, d), rid: Q0.Rides(o1, v, r, row, low)) -> S.Waits(l, E, h, row):
  match r row:
    case Q0.R1{+p} S.W1{+e}:
      (x, b) = rid
      waits_if(l, E, h, S.W1{e}, Unit{}, near_in(s, o1, gp, v, E, h, low, e, gear, shut, b))
    case Q0.R2{+p, +q} S.W2{+e, +f}:
      (x, (y, b)) = rid
      waits_if(l, E, h, S.W2{e, f}, Unit{}, near_in(s, o1, gp, v, E, h, low, f, gear, shut, b))
    case Q0.R3{+p, +q, +y} S.W3{+e, +f, +i}:
      ((some, x1), ((x2, ap1), (x3, ap2))) = dues
      waits_if(l, E, h, S.W3{e, f, i}, Unit{}, three_sum(E, h, e, f, i, some, ap1, ap2, gear_three(s, o1, gp, v, E, h, gear)))
    case Q0.R0{} row2:
      Empty.absurd(S.Waits(l, E, h, row2), shut)
    case Q0.R1{x} S.W0{}:
      Empty.absurd(S.Waits(l, E, h, S.W0{}), rid)
    case Q0.R1{x} S.W2{e, i}:
      Empty.absurd(S.Waits(l, E, h, S.W2{e, i}), rid)
    case Q0.R1{x} S.W3{e, i, j}:
      Empty.absurd(S.Waits(l, E, h, S.W3{e, i, j}), rid)
    case Q0.R2{x, y} S.W0{}:
      Empty.absurd(S.Waits(l, E, h, S.W0{}), rid)
    case Q0.R2{x, y} S.W1{e}:
      Empty.absurd(S.Waits(l, E, h, S.W1{e}), rid)
    case Q0.R2{x, y} S.W3{e, i, j}:
      Empty.absurd(S.Waits(l, E, h, S.W3{e, i, j}), rid)
    case Q0.R3{x, y, b} S.W0{}:
      Empty.absurd(S.Waits(l, E, h, S.W0{}), rid)
    case Q0.R3{x, y, b} S.W1{e}:
      Empty.absurd(S.Waits(l, E, h, S.W1{e}), rid)
    case Q0.R3{x, y, b} S.W2{e, i}:
      Empty.absurd(S.Waits(l, E, h, S.W2{e, i}), rid)

def push_sum(+E: Nat, +h: Nat, +x: Nat, +a: T.Le(E, x), +b: T.Le(1n, h)) -> T.Le(Nat.add(1n, E), Nat.add(x, h)):
  T.lin(T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.K{1n}, T.V{2n}}], [E, x, h], (a, (b, Unit{})), {==})

def last_push(+E: Nat, +h: Nat, +e: Nat, +some: T.Le(1n, h)) -> T.Le(1n+E, Nat.add(S.later(E, Nat.add(e, h)), h)):
  push_sum(E, h, S.later(E, Nat.add(e, h)), S.later_l(E, Nat.add(e, h)), some)

# Another item on it: the last is at the inlet then.
def waits_push(row: S.Row, +l: Nat, +E: Nat, +h: Nat, +some: T.Le(1n, h), room: S.Room(row)) -> S.Waits(l, E, h, S.push(row, E, h)):
  match row:
    case S.W0{}:
      waits_if(l, E, h, S.W1{E}, Unit{}, push_sum(E, h, E, A.le_refl(E), some))
    case S.W1{+e}:
      waits_if(l, E, h, S.W2{e, S.later(E, Nat.add(e, h))}, Unit{}, last_push(E, h, e, some))
    case S.W2{+e, +f}:
      waits_if(l, E, h, S.W3{e, f, S.later(E, Nat.add(f, h))}, Unit{}, last_push(E, h, f, some))
    case S.W3{e, f, i}:
      Empty.absurd(S.Waits(l, E, h, S.W3{e, f, i}), room)

# ---- As often as it goes ----

def Poured(+tc: M.Timing, +oc: Fo.Three, +fc: Maybe<&2, Nat>, +ac: Bool, +xc: P0.St, +hc0: Nat, +hc1: Nat, +hc2: Nat, +z: C.Brew, +ws: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +a: Nat, +p: U32, +turn: Nat, +n3: Nat, +left: Nat, +d: Nat, +f0: Nat, +g: Nat, +f: G.Fill) -> Type:
  &lv:Nat -> &ct:Nat -> &r:Q0.Ride -> &row:S.Row -> &low:U32 -> &n1:Nat -> &todo:+List<Nat> -> &f1:Nat -> {f == G.Fill{lv, ct, G.Work{K.cellz(xc, z, a, p, turn, r, low, n1, n3), Nil{}, todo, K.sold_of(xc), False{}, False{}}} : G.Fill} & M.Both(V.Three(xc, hc0, hc1, hc2, todo, Nil{}, Q0.nap1(r, n1), n3, f0, f1), M.Both(S.Stock(k, C.span(z), E, h, g, lv, a, left, d, row, 1n, 1n, 1n), M.Both(Q0.Rides(o1, v, r, row, low), S.Waits(lv, E, h, row))))


def awake_more(r: Q0.Ride) -> {Q0.nap1(more(r), 0n) == 0n : Nat}:
  match r:
    case Q0.R0{}:
      {==}
    case Q0.R1{p}:
      {==}
    case Q0.R2{p, q}:
      {==}
    case Q0.R3{p, q, y}:
      {==}

def sub_zero(b: Nat) -> {Nat.sub(b, 0n) == b : Nat}:
  match b:
    case 0n:
      {==}
    case 1n+c:
      {==}

def round_got(+tc: M.Timing, +oc: Fo.Three, +fc: Maybe<&2, Nat>, +ac: Bool, +xc: P0.St, +hc0: Nat, +hc1: Nat, +hc2: Nat, +z: C.Brew, +ws: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +a: Nat, +p: U32, +turn: Nat, +n3: Nat, +left: Nat, +d: Nat, +f0: Nat, +g: Nat, +r: Q0.Ride, +low: U32, +n1: Nat, +todo: +List<Nat>, +n: Nat, +lv: Nat, +ct: Nat, +row: S.Row, +f1: Nat, +gear: Q0.Gear(s, o1, gp, v, E, h), +sz: S.Sizes(k, C.span(z), E, h), +three: V.Three(xc, hc0, hc1, hc2, todo, Nil{}, Q0.nap1(r, n1), n3, f0, f1), +rid: Q0.Rides(o1, v, r, row, low), +st: S.Stock(k, C.span(z), E, h, g, 1n+lv, a, left, d, row, 1n, 1n, 1n),
  got: Fed(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, a, p, turn, n3, r, low, n1, todo), then: @+lv:Nat -> @+ct:Nat -> @+r:Q0.Ride -> @+row:S.Row -> @+low:U32 -> @+n1:Nat -> @+todo:+List<Nat> -> @+f1:Nat -> @+three:V.Three(xc, hc0, hc1, hc2, todo, Nil{}, Q0.nap1(r, n1), n3, f0, f1) -> @+st:S.Stock(k, C.span(z), E, h, g, lv, a, left, d, row, 1n, 1n, 1n) -> @+rid:Q0.Rides(o1, v, r, row, low) -> @+wt:S.Waits(lv, E, h, row) -> Poured(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, a, p, turn, n3, left, d, f0, g, G.fill.go(n, K.parts(tc, z, oc, ws, s, fc, ac, f3, al), B.Tick{fi, be, tt, w}, Some{5n}, Game.South{}, 7n, 1n, 2n, G.Fill{lv, ct, G.Work{K.cellz(xc, z, a, p, turn, r, low, n1, n3), Nil{}, todo, K.sold_of(xc), False{}, False{}}}))) -> Poured(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, a, p, turn, n3, left, d, f0, g, G.fill.go(n, K.parts(tc, z, oc, ws, s, fc, ac, f3, al), B.Tick{fi, be, tt, w}, Some{5n}, Game.South{}, 7n, 1n, 2n, G.fed(G.give(K.parts(tc, z, oc, ws, s, fc, ac, f3, al), B.Tick{fi, be, tt, w}, Some{5n}, Game.South{}, B.supply(7n), 2n, G.Work{K.cellz(xc, z, a, p, turn, r, low, n1, n3), Nil{}, todo, K.sold_of(xc), False{}, False{}}), 1n+lv, 1n, ct, G.Work{K.cellz(xc, z, a, p, turn, r, low, n1, n3), Nil{}, todo, K.sold_of(xc), False{}, False{}}))):
  match got:
    case Inl{g0}:
      (its, free_) = g0
      +free = {free_ : Free(r)}
      +rm = {room(r, row, o1, v, low, free, rid) : S.Room(row)}
      %Equal.sym(Maybe<&2, G.Work>, G.give(K.parts(tc, z, oc, ws, s, fc, ac, f3, al), B.Tick{fi, be, tt, w}, Some{5n}, Game.South{}, B.supply(7n), 2n, G.Work{K.cellz(xc, z, a, p, turn, r, low, n1, n3), Nil{}, todo, K.sold_of(xc), False{}, False{}}), Some{G.Work{K.cellz(xc, z, a, p, turn, more(r), low_at(r, low), 0n, n3), Nil{}, M.wake(Nat.is_eq(Q0.nap1(r, n1), 60n), 5n, todo), K.sold_of(xc), False{}, False{}}}, its) : Poured(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, a, p, turn, n3, left, d, f0, g, G.fill.go(n, K.parts(tc, z, oc, ws, s, fc, ac, f3, al), B.Tick{fi, be, tt, w}, Some{5n}, Game.South{}, 7n, 1n, 2n, G.fed(_, 1n+lv, 1n, ct, G.Work{K.cellz(xc, z, a, p, turn, r, low, n1, n3), Nil{}, todo, K.sold_of(xc), False{}, False{}})))
      %Equal.sym(Nat, Nat.sub(lv, 0n), lv, sub_zero(lv)) : Poured(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, a, p, turn, n3, left, d, f0, g, G.fill.go(n, K.parts(tc, z, oc, ws, s, fc, ac, f3, al), B.Tick{fi, be, tt, w}, Some{5n}, Game.South{}, 7n, 1n, 2n, G.Fill{_, 1n+ct, G.Work{K.cellz(xc, z, a, p, turn, more(r), low_at(r, low), 0n, n3), Nil{}, M.wake(Nat.is_eq(Q0.nap1(r, n1), 60n), 5n, todo), K.sold_of(xc), False{}, False{}}}))
      then(lv, 1n+ct, more(r), S.push(row, E, h), low_at(r, low), 0n, M.wake(Nat.is_eq(Q0.nap1(r, n1), 60n), 5n, todo), L.count(M.wake(Nat.is_eq(Q0.nap1(r, n1), 60n), 5n, todo), 5n),
        (%Equal.sym(Nat, Q0.nap1(more(r), 0n), 0n, awake_more(r)) : V.Three(xc, hc0, hc1, hc2, M.wake(Nat.is_eq(Q0.nap1(r, n1), 60n), 5n, todo), Nil{}, _, n3, f0, L.count(M.wake(Nat.is_eq(Q0.nap1(r, n1), 60n), 5n, todo), 5n))
          V.three_woke1(xc, hc0, hc1, hc2, todo, Nil{}, Q0.nap1(r, n1), n3, f0, f1, three)),
        S.stock_push(k, C.span(z), E, h, g, lv, a, left, d, row, 1n, sz, rm, st),
        rides_more(r, row, s, gp, o1, v, E, h, low, low_at(r, low), {==}, gear, free, rid), waits_push(row, lv, E, h, S.some_h(k, C.span(z), E, h, sz), rm))
    case Inr{g1}:
      (its, shut) = g1
      %Equal.sym(Maybe<&2, G.Work>, G.give(K.parts(tc, z, oc, ws, s, fc, ac, f3, al), B.Tick{fi, be, tt, w}, Some{5n}, Game.South{}, B.supply(7n), 2n, G.Work{K.cellz(xc, z, a, p, turn, r, low, n1, n3), Nil{}, todo, K.sold_of(xc), False{}, False{}}), None{}, its) : Poured(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, a, p, turn, n3, left, d, f0, g, G.fill.go(n, K.parts(tc, z, oc, ws, s, fc, ac, f3, al), B.Tick{fi, be, tt, w}, Some{5n}, Game.South{}, 7n, 1n, 2n, G.fed(_, 1n+lv, 1n, ct, G.Work{K.cellz(xc, z, a, p, turn, r, low, n1, n3), Nil{}, todo, K.sold_of(xc), False{}, False{}})))
      then(1n+lv, ct, r, row, low, n1, todo, f1, three, st, rid,
        waits(r, row, 1n+lv, s, o1, gp, v, E, h, low, k, C.span(z), a, left, 1n, d, gear, shut, dues_of(k, C.span(z), E, h, g, 1n+lv, a, left, d, row, 1n, 1n, 1n, st), rid))

def one_in(lv: Nat) -> {Nat.is_le(1n, 1n+lv) == True{} : Bool}:
  match lv:
    case 0n:
      {==}
    case 1n+x:
      {==}

def round(lv: Nat, +tc: M.Timing, +oc: Fo.Three, +fc: Maybe<&2, Nat>, +ac: Bool, +xc: P0.St, +hc0: Nat, +hc1: Nat, +hc2: Nat, +z: C.Brew, +ws: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +a: Nat, +p: U32, +turn: Nat, +n3: Nat, +left: Nat, +d: Nat, +f0: Nat, +g: Nat, +r: Q0.Ride, +low: U32, +n1: Nat, +todo: +List<Nat>, +n: Nat, +ct: Nat, +row: S.Row, +f1: Nat, +gear: Q0.Gear(s, o1, gp, v, E, h), +sz: S.Sizes(k, C.span(z), E, h), +three: V.Three(xc, hc0, hc1, hc2, todo, Nil{}, Q0.nap1(r, n1), n3, f0, f1), +rid: Q0.Rides(o1, v, r, row, low), +st: S.Stock(k, C.span(z), E, h, g, lv, a, left, d, row, 1n, 1n, 1n), then: @+lv:Nat -> @+ct:Nat -> @+r:Q0.Ride -> @+row:S.Row -> @+low:U32 -> @+n1:Nat -> @+todo:+List<Nat> -> @+f1:Nat -> @+three:V.Three(xc, hc0, hc1, hc2, todo, Nil{}, Q0.nap1(r, n1), n3, f0, f1) -> @+st:S.Stock(k, C.span(z), E, h, g, lv, a, left, d, row, 1n, 1n, 1n) -> @+rid:Q0.Rides(o1, v, r, row, low) -> @+wt:S.Waits(lv, E, h, row) -> Poured(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, a, p, turn, n3, left, d, f0, g, G.fill.go(n, K.parts(tc, z, oc, ws, s, fc, ac, f3, al), B.Tick{fi, be, tt, w}, Some{5n}, Game.South{}, 7n, 1n, 2n, G.Fill{lv, ct, G.Work{K.cellz(xc, z, a, p, turn, r, low, n1, n3), Nil{}, todo, K.sold_of(xc), False{}, False{}}}))) ->
    Poured(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, a, p, turn, n3, left, d, f0, g, G.fill.go(1n+n, K.parts(tc, z, oc, ws, s, fc, ac, f3, al), B.Tick{fi, be, tt, w}, Some{5n}, Game.South{}, 7n, 1n, 2n, G.Fill{lv, ct, G.Work{K.cellz(xc, z, a, p, turn, r, low, n1, n3), Nil{}, todo, K.sold_of(xc), False{}, False{}}})):
  match lv:
    case 0n:
      then(0n, ct, r, row, low, n1, todo, f1, three, st, rid, Unit{})
    case 1n++x:
      %Equal.sym(Bool, Nat.is_le(1n, 1n+x), True{}, one_in(x)) : Poured(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, a, p, turn, n3, left, d, f0, g, G.fill.go(n, K.parts(tc, z, oc, ws, s, fc, ac, f3, al), B.Tick{fi, be, tt, w}, Some{5n}, Game.South{}, 7n, 1n, 2n, G.fed(G.ripe_give(_, K.parts(tc, z, oc, ws, s, fc, ac, f3, al), B.Tick{fi, be, tt, w}, Some{5n}, Game.South{}, B.supply(7n), 2n, G.Work{K.cellz(xc, z, a, p, turn, r, low, n1, n3), Nil{}, todo, K.sold_of(xc), False{}, False{}}), 1n+x, 1n, ct, G.Work{K.cellz(xc, z, a, p, turn, r, low, n1, n3), Nil{}, todo, K.sold_of(xc), False{}, False{}})))
      round_got(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, a, p, turn, n3, left, d, f0, g, r, low, n1, todo, n, x, ct, row, f1, gear, sz, three, rid, st, feeds(r, tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, a, p, turn, n3, low, n1, todo), then)

def rounds(n: Nat, +tc: M.Timing, +oc: Fo.Three, +fc: Maybe<&2, Nat>, +ac: Bool, +xc: P0.St, +hc0: Nat, +hc1: Nat, +hc2: Nat, +z: C.Brew, +ws: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +a: Nat, +p: U32, +turn: Nat, +n3: Nat, +left: Nat, +d: Nat, +f0: Nat, +g: Nat, +r: Q0.Ride, +low: U32, +n1: Nat, +todo: +List<Nat>, +lv: Nat, +ct: Nat, +row: S.Row, +f1: Nat, +gear: Q0.Gear(s, o1, gp, v, E, h), +sz: S.Sizes(k, C.span(z), E, h), +three: V.Three(xc, hc0, hc1, hc2, todo, Nil{}, Q0.nap1(r, n1), n3, f0, f1), +rid: Q0.Rides(o1, v, r, row, low), +st: S.Stock(k, C.span(z), E, h, g, lv, a, left, d, row, 1n, 1n, 1n), +wt: S.Waits(lv, E, h, row)) -> Poured(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, a, p, turn, n3, left, d, f0, g, G.fill.go(n, K.parts(tc, z, oc, ws, s, fc, ac, f3, al), B.Tick{fi, be, tt, w}, Some{5n}, Game.South{}, 7n, 1n, 2n, G.Fill{lv, ct, G.Work{K.cellz(xc, z, a, p, turn, r, low, n1, n3), Nil{}, todo, K.sold_of(xc), False{}, False{}}})):
  match n:
    case 0n:
      (lv, (ct, (r, (row, (low, (n1, (todo, (f1, ({==}, (three, (st, (rid, wt))))))))))))
    case 1n++m:
      round(lv, tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, a, p, turn, n3, left, d, f0, g, r, low, n1, todo, m, ct, row, f1, gear, sz, three, rid, st,
        +l2 => +c2 => +r2 => +row2 => +w2 => +m2 => +t2 => +k2 => +h1 => +h2 => +h3 => +h4 => rounds(m, tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, a, p, turn, n3, left, d, f0, g, r2, w2, m2, t2, l2, c2, row2, k2, gear, sz, h1, h3, h2, h4))

# All six rounds.
def fills(+tc: M.Timing, +oc: Fo.Three, +fc: Maybe<&2, Nat>, +ac: Bool, +xc: P0.St, +hc0: Nat, +hc1: Nat, +hc2: Nat, +z: C.Brew, +ws: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +a: Nat, +p: U32, +turn: Nat, +n3: Nat, +left: Nat, +d: Nat, +f0: Nat, +g: Nat, +r: Q0.Ride, +low: U32, +n1: Nat, +todo: +List<Nat>, +lv: Nat, +row: S.Row, +f1: Nat, +gear: Q0.Gear(s, o1, gp, v, E, h), +sz: S.Sizes(k, C.span(z), E, h), +three: V.Three(xc, hc0, hc1, hc2, todo, Nil{}, Q0.nap1(r, n1), n3, f0, f1), +rid: Q0.Rides(o1, v, r, row, low), +st: S.Stock(k, C.span(z), E, h, g, lv, a, left, d, row, 1n, 1n, 1n)) -> Poured(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, a, p, turn, n3, left, d, f0, g, G.fill.go(6n, K.parts(tc, z, oc, ws, s, fc, ac, f3, al), B.Tick{fi, be, tt, w}, Some{5n}, Game.South{}, 7n, 1n, 2n, G.Fill{lv, 0n, G.Work{K.cellz(xc, z, a, p, turn, r, low, n1, n3), Nil{}, todo, K.sold_of(xc), False{}, False{}}})):
  round(lv, tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, a, p, turn, n3, left, d, f0, g, r, low, n1, todo, 5n, 0n, row, f1, gear, sz, three, rid, st,
    +l2 => +c2 => +r2 => +row2 => +w2 => +m2 => +t2 => +k2 => +h1 => +h2 => +h3 => +h4 => rounds(5n, tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, a, p, turn, n3, left, d, f0, g, r2, w2, m2, t2, l2, c2, row2, k2, gear, sz, h1, h3, h2, h4))
