import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as D
import ./FluidOne.bend as Q0
import ./FluidSums.bend as S
import ./FourRuns.bend as Fo
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./PlastOilCells.bend as K
import ./PlastOilClock.bend as C
import ./PlastOilPods.bend as P
import ./PlastOilTurns.bend as V
import ./PlastOne.bend as P0
import ./PressOrder.bend as O
import ./Timing.bend as T

# The turn of the belt with pods, beside the compressor.
# Written by explore/plastoil/join/join.py from explore/fluids/proof/in.src.

def Aside(+xc: P0.St, +hc0: Nat, +hc1: Nat, +hc2: Nat, +z: C.Brew, +w: Bool, +k: Nat, +base: Nat, +was: Nat, +p0: U32, +p: U32, +n3: Nat, +left: Nat, +d: Nat, +f0: Nat, +n: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat) -> Data:
  M.Both(V.Three(xc, hc0, hc1, hc2, rest, 5n <> done, 0n, n3, f0, 0n), M.Both(M.Both(M.Both(P.Owes(z, k, base, left, d, n), C.Wound(z, left, p)), P.Did(f0, z, p0, p, was, n)),
    M.Both(Q0.Cool(w, k, d), M.Both(T.Le(f0, 1n), T.Le(Nat.add(M.len(rest), f0), m)))))

def gift(yes: Bool, w: G.Work) -> Maybe<&2, G.Work>:
  match yes:
    case True{}:
      Some{w}
    case False{}:
      None{}

# The maker takes an item while it has less than ten.
def give_item(a: Nat, +tc: M.Timing, +oc: Fo.Three, +fc: Maybe<&2, Nat>, +ac: Bool, +xc: P0.St, +hc0: Nat, +hc1: Nat, +hc2: Nat, +z: C.Brew, +ws: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +p: U32, +turn: Nat, +n1: Nat, +n3: Nat, +ro: Q0.Ride, +lowo: U32, +rest: +List<Nat>, +done: +List<Nat>) ->
    {G.exits(True{}, K.parts(tc, z, oc, ws, s, fc, ac, f3, al), B.Tick{fi, be, tt, w}, B.Lane{5n, Some{4n}, Game.South{}}, 2n, G.Work{K.cellz(xc, z, a, p, turn, ro, lowo, n1, n3), done, rest, K.sold_of(xc), False{}, False{}}) == gift(Nat.is_lt(a, 10n), G.Work{K.cellz(xc, z, 1n+a, p, turn, ro, lowo, n1, n3), done, rest, K.sold_of(xc), False{}, False{}}) : Maybe<&2, G.Work>}:
  match a:
    case 0n:
      {==}
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n:
      {==}
    case 4n:
      {==}
    case 5n:
      {==}
    case 6n:
      {==}
    case 7n:
      {==}
    case 8n:
      {==}
    case 9n:
      {==}
    case 10n:
      {==}
    case 11n+b:
      {==}

# The first item at x: it gets in, or it isn't at the end, or the maker is full.
def Gone(+tc: M.Timing, +oc: Fo.Three, +fc: Maybe<&2, Nat>, +ac: Bool, +xc: P0.St, +hc0: Nat, +hc1: Nat, +hc2: Nat, +z: C.Brew, +ws: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +p: U32, +turn: Nat, +n1: Nat, +n3: Nat, +ro: Q0.Ride, +lowo: U32, +rest: +List<Nat>, +done: +List<Nat>, +a: Nat, +x: U32) -> Type:
  {G.leave(x, K.parts(tc, z, oc, ws, s, fc, ac, f3, al), B.Tick{fi, be, tt, w}, B.Lane{5n, Some{4n}, Game.South{}}, 2n, G.Work{K.cellz(xc, z, a, p, turn, ro, lowo, n1, n3), done, rest, K.sold_of(xc), False{}, False{}}) == Some{G.Work{K.cellz(xc, z, 1n+a, p, turn, ro, lowo, n1, n3), done, rest, K.sold_of(xc), False{}, False{}}} : Maybe<&2, G.Work>} | ({G.leave(x, K.parts(tc, z, oc, ws, s, fc, ac, f3, al), B.Tick{fi, be, tt, w}, B.Lane{5n, Some{4n}, Game.South{}}, 2n, G.Work{K.cellz(xc, z, a, p, turn, ro, lowo, n1, n3), done, rest, K.sold_of(xc), False{}, False{}}) == None{} : Maybe<&2, G.Work>} & ({U32.is_le(M.one(), x) == False{} : Bool} | {Nat.is_lt(a, 10n) == False{} : Bool}))

def taken_if(b: Bool, +tc: M.Timing, +oc: Fo.Three, +fc: Maybe<&2, Nat>, +ac: Bool, +xc: P0.St, +hc0: Nat, +hc1: Nat, +hc2: Nat, +z: C.Brew, +ws: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +p: U32, +turn: Nat, +n1: Nat, +n3: Nat, +ro: Q0.Ride, +lowo: U32, +rest: +List<Nat>, +done: +List<Nat>, +a: Nat, +x: U32, +eb: {Nat.is_lt(a, 10n) == b : Bool}, +its: {G.leave(x, K.parts(tc, z, oc, ws, s, fc, ac, f3, al), B.Tick{fi, be, tt, w}, B.Lane{5n, Some{4n}, Game.South{}}, 2n, G.Work{K.cellz(xc, z, a, p, turn, ro, lowo, n1, n3), done, rest, K.sold_of(xc), False{}, False{}}) == gift(b, G.Work{K.cellz(xc, z, 1n+a, p, turn, ro, lowo, n1, n3), done, rest, K.sold_of(xc), False{}, False{}}) : Maybe<&2, G.Work>}) -> Gone(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, p, turn, n1, n3, ro, lowo, rest, done, a, x):
  match b:
    case True{}:
      Inl{its}
    case False{}:
      Inr{(its, Inr{eb})}

def gone_if(c: Bool, +tc: M.Timing, +oc: Fo.Three, +fc: Maybe<&2, Nat>, +ac: Bool, +xc: P0.St, +hc0: Nat, +hc1: Nat, +hc2: Nat, +z: C.Brew, +ws: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +p: U32, +turn: Nat, +n1: Nat, +n3: Nat, +ro: Q0.Ride, +lowo: U32, +rest: +List<Nat>, +done: +List<Nat>, +a: Nat, +x: U32, +ec: {U32.is_le(M.one(), x) == c : Bool},
  +its: {G.leave(x, K.parts(tc, z, oc, ws, s, fc, ac, f3, al), B.Tick{fi, be, tt, w}, B.Lane{5n, Some{4n}, Game.South{}}, 2n, G.Work{K.cellz(xc, z, a, p, turn, ro, lowo, n1, n3), done, rest, K.sold_of(xc), False{}, False{}}) == G.exits(c, K.parts(tc, z, oc, ws, s, fc, ac, f3, al), B.Tick{fi, be, tt, w}, B.Lane{5n, Some{4n}, Game.South{}}, 2n, G.Work{K.cellz(xc, z, a, p, turn, ro, lowo, n1, n3), done, rest, K.sold_of(xc), False{}, False{}}) : Maybe<&2, G.Work>}) -> Gone(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, p, turn, n1, n3, ro, lowo, rest, done, a, x):
  match c:
    case True{}:
      taken_if(Nat.is_lt(a, 10n), tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, p, turn, n1, n3, ro, lowo, rest, done, a, x, {==},
        Equal.trans(Maybe<&2, G.Work>, G.leave(x, K.parts(tc, z, oc, ws, s, fc, ac, f3, al), B.Tick{fi, be, tt, w}, B.Lane{5n, Some{4n}, Game.South{}}, 2n, G.Work{K.cellz(xc, z, a, p, turn, ro, lowo, n1, n3), done, rest, K.sold_of(xc), False{}, False{}}), G.exits(True{}, K.parts(tc, z, oc, ws, s, fc, ac, f3, al), B.Tick{fi, be, tt, w}, B.Lane{5n, Some{4n}, Game.South{}}, 2n, G.Work{K.cellz(xc, z, a, p, turn, ro, lowo, n1, n3), done, rest, K.sold_of(xc), False{}, False{}}), gift(Nat.is_lt(a, 10n), G.Work{K.cellz(xc, z, 1n+a, p, turn, ro, lowo, n1, n3), done, rest, K.sold_of(xc), False{}, False{}}), its, give_item(a, tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, p, turn, n1, n3, ro, lowo, rest, done)))
    case False{}:
      Inr{(its, Inl{ec})}

def gone(+tc: M.Timing, +oc: Fo.Three, +fc: Maybe<&2, Nat>, +ac: Bool, +xc: P0.St, +hc0: Nat, +hc1: Nat, +hc2: Nat, +z: C.Brew, +ws: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +p: U32, +turn: Nat, +n1: Nat, +n3: Nat, +ro: Q0.Ride, +lowo: U32, +rest: +List<Nat>, +done: +List<Nat>, +a: Nat, +x: U32) -> Gone(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, p, turn, n1, n3, ro, lowo, rest, done, a, x):
  gone_if(U32.is_le(M.one(), x), tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, p, turn, n1, n3, ro, lowo, rest, done, a, x, {==}, {==})

# ---- How the belt moves when the first item stays ----

def next(r: Q0.Ride, +s: U32) -> Q0.Ride:
  match r:
    case Q0.R0{}:
      Q0.R0{}
    case Q0.R1{p}:
      Q0.R1{M.lead(p, s, M.one())}
    case Q0.R2{p, +q}:
      +x = {M.lead(p, s, M.one()) : U32}
      Q0.R2{x, M.follow(q, x, s, M.one())}
    case Q0.R3{p, +q, +y}:
      +x = {M.lead(p, s, M.one()) : U32}
      +x2 = {M.follow(q, x, s, M.one()) : U32}
      Q0.R3{x, x2, M.follow(y, x2, s, M.one())}

def low_next(r: Q0.Ride, +low: U32) -> U32:
  match r:
    case Q0.R0{}:
      low
    case Q0.R1{p}:
      p
    case Q0.R2{+p, +q}:
      M.lower(p, q)
    case Q0.R3{+p, +q, +y}:
      M.lower(M.lower(p, q), y)

def lower_near(+o1: U32, +v: Nat, +p: U32, +q: U32, +e: Nat, +f: Nat, +a: Q0.Near(o1, v, p, e), +b: Q0.Near(o1, v, q, f), +le: T.Le(e, f)) -> Q0.Near(o1, v, M.lower(p, q), f):
  D.pick_near(U32.is_lt(q, p), o1, q, p, Nat.mul(f, v), b, D.longer(o1, p, v, e, f, a, le))

def pred_most(f: Nat) -> T.Le(f, 1n+A.pred(f)):
  match f:
    case 0n:
      {==}
    case 1n+x:
      A.le_refl(x)

# One that follows, with its new deadline.
def comes(+tc: M.Timing, +oc: Fo.Three, +fc: Maybe<&2, Nat>, +ac: Bool, +xc: P0.St, +hc0: Nat, +hc1: Nat, +hc2: Nat, +z: C.Brew, +ws: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +q: U32, +x: U32, +f: Nat, +e2: Nat, +gear: Q0.Gear(s, o1, gp, v, E, h), +inq: Q0.In(q), +inx: Q0.In(x), +hq: Q0.Near(o1, v, q, f), +hx: Q0.Near(o1, v, x, e2)) -> Q0.Near(o1, v, M.follow(q, x, s, M.one()), S.moved(f, e2, h)):
  D.follow_due(o1, gp, q, x, s, v, h, f, e2, S.moved(f, e2, h), Q0.gear_speed(s, o1, gp, v, E, h, gear), inq, inx, hq, hx,
    A.le_trans(f, 1n+A.pred(f), 1n+S.moved(f, e2, h), pred_most(f), S.later_l(A.pred(f), Nat.add(e2, h))), S.later_r(A.pred(f), Nat.add(e2, h)))

def behind(+f: Nat, +e2: Nat, +h: Nat) -> T.Le(e2, S.moved(f, e2, h)):
  A.le_trans(e2, Nat.add(e2, h), S.moved(f, e2, h), A.le_add_r(e2, h), S.later_r(A.pred(f), Nat.add(e2, h)))

def leads(+tc: M.Timing, +oc: Fo.Three, +fc: Maybe<&2, Nat>, +ac: Bool, +xc: P0.St, +hc0: Nat, +hc1: Nat, +hc2: Nat, +z: C.Brew, +ws: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +x: U32, +e: Nat, +gear: Q0.Gear(s, o1, gp, v, E, h), +inx: Q0.In(x), +hx: Q0.Near(o1, v, x, e)) -> Q0.Near(o1, v, M.lead(x, s, M.one()), A.pred(e)):
  D.fall_near(o1, gp, x, s, v, h, e, Q0.gear_speed(s, o1, gp, v, E, h, gear), inx, hx)

def rides_next(r: Q0.Ride, row: S.Row, +tc: M.Timing, +oc: Fo.Three, +fc: Maybe<&2, Nat>, +ac: Bool, +xc: P0.St, +hc0: Nat, +hc1: Nat, +hc2: Nat, +z: C.Brew, +ws: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +low: U32, +gear: Q0.Gear(s, o1, gp, v, E, h), rid: Q0.Rides(o1, v, r, row, low)) -> Q0.Rides(o1, v, next(r, s), S.slide(row, h), low_next(next(r, s), low)):
  match r row:
    case Q0.R0{} S.W0{}:
      Unit{}
    case Q0.R1{+x} S.W1{+e}:
      ((inx_, hx_), b) = rid
      +inx = {inx_ : Q0.In(x)}
      +hx = {hx_ : Q0.Near(o1, v, x, e)}
      +n1 = {leads(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, x, e, gear, inx, hx) : Q0.Near(o1, v, M.lead(x, s, M.one()), A.pred(e))}
      ((Q0.in_lead(x, s), n1), n1)
    case Q0.R2{+x, +q} S.W2{+e, +f}:
      ((inx_, hx_), ((inq_, hq_), b)) = rid
      +inx = {inx_ : Q0.In(x)}
      +hx = {hx_ : Q0.Near(o1, v, x, e)}
      +inq = {inq_ : Q0.In(q)}
      +hq = {hq_ : Q0.Near(o1, v, q, f)}
      +x1 = {M.lead(x, s, M.one()) : U32}
      +n1 = {leads(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, x, e, gear, inx, hx) : Q0.Near(o1, v, x1, A.pred(e))}
      +n2 = {comes(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, q, x1, f, A.pred(e), gear, inq, Q0.in_lead(x, s), hq, n1) : Q0.Near(o1, v, M.follow(q, x1, s, M.one()), S.moved(f, A.pred(e), h))}
      ((Q0.in_lead(x, s), n1), ((Q0.in_follow(q, x1, s), n2), lower_near(o1, v, x1, M.follow(q, x1, s, M.one()), A.pred(e), S.moved(f, A.pred(e), h), n1, n2, behind(f, A.pred(e), h))))
    case Q0.R3{+x, +q, +y} S.W3{+e, +f, +i}:
      ((inx_, hx_), ((inq_, hq_), ((iny_, hy_), b))) = rid
      +inx = {inx_ : Q0.In(x)}
      +hx = {hx_ : Q0.Near(o1, v, x, e)}
      +inq = {inq_ : Q0.In(q)}
      +hq = {hq_ : Q0.Near(o1, v, q, f)}
      +iny = {iny_ : Q0.In(y)}
      +hy = {hy_ : Q0.Near(o1, v, y, i)}
      +x1 = {M.lead(x, s, M.one()) : U32}
      +x2 = {M.follow(q, x1, s, M.one()) : U32}
      +x3 = {M.follow(y, x2, s, M.one()) : U32}
      +e2 = {S.moved(f, A.pred(e), h) : Nat}
      +n1 = {leads(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, x, e, gear, inx, hx) : Q0.Near(o1, v, x1, A.pred(e))}
      +n2 = {comes(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, q, x1, f, A.pred(e), gear, inq, Q0.in_lead(x, s), hq, n1) : Q0.Near(o1, v, x2, e2)}
      +n3 = {comes(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, y, x2, i, e2, gear, iny, Q0.in_follow(q, x1, s), hy, n2) : Q0.Near(o1, v, x3, S.moved(i, e2, h))}
      ((Q0.in_lead(x, s), n1), ((Q0.in_follow(q, x1, s), n2), ((Q0.in_follow(y, x2, s), n3),
        lower_near(o1, v, M.lower(x1, x2), x3, e2, S.moved(i, e2, h), lower_near(o1, v, x1, x2, A.pred(e), e2, n1, n2, behind(f, A.pred(e), h)), n3, behind(i, e2, h)))))
    case Q0.R0{} S.W1{e}:
      Empty.absurd(Q0.Rides(o1, v, next(Q0.R0{}, s), S.slide(S.W1{e}, h), low_next(next(Q0.R0{}, s), low)), rid)
    case Q0.R0{} S.W2{e, i}:
      Empty.absurd(Q0.Rides(o1, v, next(Q0.R0{}, s), S.slide(S.W2{e, i}, h), low_next(next(Q0.R0{}, s), low)), rid)
    case Q0.R0{} S.W3{e, i, j}:
      Empty.absurd(Q0.Rides(o1, v, next(Q0.R0{}, s), S.slide(S.W3{e, i, j}, h), low_next(next(Q0.R0{}, s), low)), rid)
    case Q0.R1{x} S.W0{}:
      Empty.absurd(Q0.Rides(o1, v, next(Q0.R1{x}, s), S.slide(S.W0{}, h), low_next(next(Q0.R1{x}, s), low)), rid)
    case Q0.R1{x} S.W2{e, i}:
      Empty.absurd(Q0.Rides(o1, v, next(Q0.R1{x}, s), S.slide(S.W2{e, i}, h), low_next(next(Q0.R1{x}, s), low)), rid)
    case Q0.R1{x} S.W3{e, i, j}:
      Empty.absurd(Q0.Rides(o1, v, next(Q0.R1{x}, s), S.slide(S.W3{e, i, j}, h), low_next(next(Q0.R1{x}, s), low)), rid)
    case Q0.R2{x, y} S.W0{}:
      Empty.absurd(Q0.Rides(o1, v, next(Q0.R2{x, y}, s), S.slide(S.W0{}, h), low_next(next(Q0.R2{x, y}, s), low)), rid)
    case Q0.R2{x, y} S.W1{e}:
      Empty.absurd(Q0.Rides(o1, v, next(Q0.R2{x, y}, s), S.slide(S.W1{e}, h), low_next(next(Q0.R2{x, y}, s), low)), rid)
    case Q0.R2{x, y} S.W3{e, i, j}:
      Empty.absurd(Q0.Rides(o1, v, next(Q0.R2{x, y}, s), S.slide(S.W3{e, i, j}, h), low_next(next(Q0.R2{x, y}, s), low)), rid)
    case Q0.R3{x, y, b} S.W0{}:
      Empty.absurd(Q0.Rides(o1, v, next(Q0.R3{x, y, b}, s), S.slide(S.W0{}, h), low_next(next(Q0.R3{x, y, b}, s), low)), rid)
    case Q0.R3{x, y, b} S.W1{e}:
      Empty.absurd(Q0.Rides(o1, v, next(Q0.R3{x, y, b}, s), S.slide(S.W1{e}, h), low_next(next(Q0.R3{x, y, b}, s), low)), rid)
    case Q0.R3{x, y, b} S.W2{e, i}:
      Empty.absurd(Q0.Rides(o1, v, next(Q0.R3{x, y, b}, s), S.slide(S.W2{e, i}, h), low_next(next(Q0.R3{x, y, b}, s), low)), rid)

def anew_slide(row: S.Row, +E: Nat, +h: Nat) -> {S.anew(S.slide(row, h), E, h) == S.anew(row, E, h) : S.Row}:
  match row:
    case S.W0{}:
      {==}
    case S.W1{e}:
      {==}
    case S.W2{e, f}:
      {==}
    case S.W3{e, f, i}:
      {==}

# ---- The first item stays ----

def hold_any(a: Nat, +k: Nat, +c: Nat, +E: Nat, +h: Nat, +g: Nat, +l: Nat, +left: Nat, +d: Nat, +row: S.Row, +f0: Nat, +sz: S.Sizes(k, c, E, h), +few: T.Le(f0, 1n), +full: {Nat.is_lt(a, 10n) == False{} : Bool}, st: S.Stock(k, c, E, h, g, l, a, left, d, row, f0, 1n, 0n)) ->
    S.Stock(k, c, E, h, g, l, a, left, d, S.anew(row, E, h), f0, 0n, 0n):
  match a:
    case 0n:
      Empty.absurd(S.Stock(k, c, E, h, g, l, 0n, left, d, S.anew(row, E, h), f0, 0n, 0n), A.true_false(full))
    case 1n:
      Empty.absurd(S.Stock(k, c, E, h, g, l, 1n, left, d, S.anew(row, E, h), f0, 0n, 0n), A.true_false(full))
    case 2n:
      Empty.absurd(S.Stock(k, c, E, h, g, l, 2n, left, d, S.anew(row, E, h), f0, 0n, 0n), A.true_false(full))
    case 3n:
      Empty.absurd(S.Stock(k, c, E, h, g, l, 3n, left, d, S.anew(row, E, h), f0, 0n, 0n), A.true_false(full))
    case 4n:
      Empty.absurd(S.Stock(k, c, E, h, g, l, 4n, left, d, S.anew(row, E, h), f0, 0n, 0n), A.true_false(full))
    case 5n:
      Empty.absurd(S.Stock(k, c, E, h, g, l, 5n, left, d, S.anew(row, E, h), f0, 0n, 0n), A.true_false(full))
    case 6n:
      Empty.absurd(S.Stock(k, c, E, h, g, l, 6n, left, d, S.anew(row, E, h), f0, 0n, 0n), A.true_false(full))
    case 7n:
      Empty.absurd(S.Stock(k, c, E, h, g, l, 7n, left, d, S.anew(row, E, h), f0, 0n, 0n), A.true_false(full))
    case 8n:
      Empty.absurd(S.Stock(k, c, E, h, g, l, 8n, left, d, S.anew(row, E, h), f0, 0n, 0n), A.true_false(full))
    case 9n:
      Empty.absurd(S.Stock(k, c, E, h, g, l, 9n, left, d, S.anew(row, E, h), f0, 0n, 0n), A.true_false(full))
    case 10n++b:
      S.stock_hold(k, c, E, h, g, l, b, left, d, row, f0, sz, few, st)

def stays(+tc: M.Timing, +oc: Fo.Three, +fc: Maybe<&2, Nat>, +ac: Bool, +xc: P0.St, +hc0: Nat, +hc1: Nat, +hc2: Nat, +z: C.Brew, +ws: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +p0: U32, +a: Nat, +left: Nat, +d: Nat, +row: S.Row, +f0: Nat, +x: U32, +gear: Q0.Gear(s, o1, gp, v, E, h), +sz: S.Sizes(k, C.span(z), E, h), +few: T.Le(f0, 1n), +near: Q0.Near(o1, v, x, A.pred(S.first_of(row))),
  why: {U32.is_le(M.one(), x) == False{} : Bool} | {Nat.is_lt(a, 10n) == False{} : Bool}, st: S.Stock(k, C.span(z), E, h, g, l, a, left, d, row, f0, 1n, 0n)) -> &two:S.Row -> (S.Stock(k, C.span(z), E, h, g, l, a, left, d, two, f0, 0n, 0n) & S.Kept(S.slide(row, h), two, E, h)):
  match why:
    case Inl{e}:
      (S.slide(row, h), (S.stock_slide(k, C.span(z), E, h, g, l, a, left, d, row, f0, sz, D.still_to_go(A.pred(S.first_of(row)), o1, x, v, D.speed_one(o1, gp, s, v, h, Q0.gear_speed(s, o1, gp, v, E, h, gear)), near, e), st), Inl{{==}}))
    case Inr{full}:
      (S.anew(row, E, h), (hold_any(a, k, C.span(z), E, h, g, l, left, d, row, f0, sz, few, full, st), Inr{anew_slide(row, E, h)}))

# After its turn the belt is awake if anything is on it.
def in_done(+tc: M.Timing, +oc: Fo.Three, +fc: Maybe<&2, Nat>, +ac: Bool, +xc: P0.St, +hc0: Nat, +hc1: Nat, +hc2: Nat, +z: C.Brew, +ws: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +p0: U32, +a: Nat, +p: U32, +turn: Nat, +n1: Nat, +n3: Nat, +left: Nat, +d: Nat, +f0: Nat, +n: Nat, +ro: Q0.Ride, +lowo: U32, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, +r: Q0.Ride, +low: U32, +row: S.Row, +awake: {Q0.nap1(r, 0n) == 0n : Nat}, st: S.Stock(k, C.span(z), E, h, g, l, a, left, d, row, f0, 0n, 0n), rid: Q0.Rides(o1, v, r, row, low), side: Aside(xc, hc0, hc1, hc2, z, w, k, base, was, p0, p, n3, left, d, f0, n, rest, done, m)) -> P.Fine(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, m, G.Work{K.cellz(xc, z, a, p, turn, r, low, 0n, n3), 5n <> done, rest, K.sold_of(xc), False{}, False{}}):
  (three, (made, (cool, (f, few)))) = side
  (Q0.St{a, p, turn, r, low, 0n, n3}, (Q0.Gh{left, d, row, f0, 0n, n}, (rest, (5n <> done, ({==},
    (((%Equal.sym(Nat, Q0.nap1(r, 0n), 0n, awake) : V.Three(xc, hc0, hc1, hc2, rest, 5n <> done, _, n3, f0, 0n)
      three), (st, (made, (rid, cool)))), few))))))

def in_kept(+tc: M.Timing, +oc: Fo.Three, +fc: Maybe<&2, Nat>, +ac: Bool, +xc: P0.St, +hc0: Nat, +hc1: Nat, +hc2: Nat, +z: C.Brew, +ws: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +p0: U32, +a: Nat, +p: U32, +turn: Nat, +n1: Nat, +n3: Nat, +left: Nat, +d: Nat, +f0: Nat, +n: Nat, +ro: Q0.Ride, +lowo: U32, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, +r: Q0.Ride, +low: U32, +row: S.Row, +gear: Q0.Gear(s, o1, gp, v, E, h), +awake: {Q0.nap1(r, 0n) == 0n : Nat}, rid: Q0.Rides(o1, v, r, S.slide(row, h), low), side: Aside(xc, hc0, hc1, hc2, z, w, k, base, was, p0, p, n3, left, d, f0, n, rest, done, m), kept: &two:S.Row -> (S.Stock(k, C.span(z), E, h, g, l, a, left, d, two, f0, 0n, 0n) & S.Kept(S.slide(row, h), two, E, h))) -> P.Fine(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, m, G.Work{K.cellz(xc, z, a, p, turn, r, low, 0n, n3), 5n <> done, rest, K.sold_of(xc), False{}, False{}}):
  (+two, both) = kept
  (st, how) = both
  in_done(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, a, p, turn, n1, n3, left, d, f0, n, ro, lowo, rest, done, m, r, low, two, awake, st, Q0.rides_kept(r, S.slide(row, h), two, s, gp, o1, v, E, h, low, gear, rid, how), side)

def side_few(+xc: P0.St, +hc0: Nat, +hc1: Nat, +hc2: Nat, +z: C.Brew, +w: Bool, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +p0: U32, +p: U32, +n3: Nat, +left: Nat, +d: Nat, +f0: Nat, +n: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, side: Aside(xc, hc0, hc1, hc2, z, w, k, base, was, p0, p, n3, left, d, f0, n, rest, done, m)) -> T.Le(f0, 1n):
  (three, (made, (cool, (f, few)))) = side
  f

# ---- One, two or three items ----

def drop2(+o1: U32, +v: Nat, +x: U32, +y: U32, +e: Nat, +f: Nat, +low: U32, r: Q0.Rides(o1, v, Q0.R2{x, y}, S.W2{e, f}, low)) -> Q0.Rides(o1, v, Q0.R1{y}, S.W1{f}, low):
  (a, b) = r
  b

def drop3(+o1: U32, +v: Nat, +x: U32, +y: U32, +b: U32, +e: Nat, +f: Nat, +i: Nat, +low: U32, r: Q0.Rides(o1, v, Q0.R3{x, y, b}, S.W3{e, f, i}, low)) -> Q0.Rides(o1, v, Q0.R2{y, b}, S.W2{f, i}, low):
  (a, c) = r
  c

def first2(+o1: U32, +v: Nat, +x: U32, +y: U32, +e: Nat, +f: Nat, +low: U32, r: Q0.Rides(o1, v, Q0.R2{x, y}, S.W2{e, f}, low)) -> Q0.Near(o1, v, x, e):
  ((i, a), b) = r
  a

def first3(+o1: U32, +v: Nat, +x: U32, +y: U32, +b: U32, +e: Nat, +f: Nat, +i: Nat, +low: U32, r: Q0.Rides(o1, v, Q0.R3{x, y, b}, S.W3{e, f, i}, low)) -> Q0.Near(o1, v, x, e):
  ((j, a), c) = r
  a


def one_ends(+tc: M.Timing, +oc: Fo.Three, +fc: Maybe<&2, Nat>, +ac: Bool, +xc: P0.St, +hc0: Nat, +hc1: Nat, +hc2: Nat, +z: C.Brew, +ws: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +p0: U32, +a: Nat, +p: U32, +turn: Nat, +n1: Nat, +n3: Nat, +left: Nat, +d: Nat, +f0: Nat, +n: Nat, +ro: Q0.Ride, +lowo: U32, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, +q: U32, +low: U32, +e: Nat, +gear: Q0.Gear(s, o1, gp, v, E, h), +sz: S.Sizes(k, C.span(z), E, h), +side: Aside(xc, hc0, hc1, hc2, z, w, k, base, was, p0, p, n3, left, d, f0, n, rest, done, m), +st: S.Stock(k, C.span(z), E, h, g, l, a, left, d, S.W1{e}, f0, 1n, 0n), +rid: Q0.Rides(o1, v, Q0.R1{q}, S.W1{e}, low), +x: U32, +ex: {M.lead(q, s, M.one()) == x : U32}, got: Gone(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, p, turn, n1, n3, ro, lowo, rest, done, a, x)) -> P.Fine(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, m, G.settle(5n, G.one.go(G.leave(x, K.parts(tc, z, oc, ws, s, fc, ac, f3, al), B.Tick{fi, be, tt, w}, B.Lane{5n, Some{4n}, Game.South{}}, 2n, G.Work{K.cellz(xc, z, a, p, turn, ro, lowo, n1, n3), done, rest, K.sold_of(xc), False{}, False{}}), 2n, x, G.Work{K.cellz(xc, z, a, p, turn, ro, lowo, n1, n3), done, rest, K.sold_of(xc), False{}, False{}}))):
  match got:
    case Inl{its}:
      %Equal.sym(Maybe<&2, G.Work>, G.leave(x, K.parts(tc, z, oc, ws, s, fc, ac, f3, al), B.Tick{fi, be, tt, w}, B.Lane{5n, Some{4n}, Game.South{}}, 2n, G.Work{K.cellz(xc, z, a, p, turn, ro, lowo, n1, n3), done, rest, K.sold_of(xc), False{}, False{}}), Some{G.Work{K.cellz(xc, z, 1n+a, p, turn, ro, lowo, n1, n3), done, rest, K.sold_of(xc), False{}, False{}}}, its) : P.Fine(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, m, G.settle(5n, G.one.go(_, 2n, x, G.Work{K.cellz(xc, z, a, p, turn, ro, lowo, n1, n3), done, rest, K.sold_of(xc), False{}, False{}})))
      in_done(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, 1n+a, p, turn, n1, n3, left, d, f0, n, ro, lowo, rest, done, m, Q0.R0{}, M.one(), S.W0{}, {==}, S.stock_bare(k, C.span(z), E, h, g, l, 1n+a, left, d, f0, 1n, 0n, 0n, S.stock_give(k, C.span(z), E, h, g, l, a, left, d, S.W1{e}, f0, 1n, 0n, Unit{}, st)), Unit{}, side)
    case Inr{g1}:
      (its, why) = g1
      %Equal.sym(Maybe<&2, G.Work>, G.leave(x, K.parts(tc, z, oc, ws, s, fc, ac, f3, al), B.Tick{fi, be, tt, w}, B.Lane{5n, Some{4n}, Game.South{}}, 2n, G.Work{K.cellz(xc, z, a, p, turn, ro, lowo, n1, n3), done, rest, K.sold_of(xc), False{}, False{}}), None{}, its) : P.Fine(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, m, G.settle(5n, G.one.go(_, 2n, x, G.Work{K.cellz(xc, z, a, p, turn, ro, lowo, n1, n3), done, rest, K.sold_of(xc), False{}, False{}})))
      +moved = {(%ex : Q0.Rides(o1, v, Q0.R1{_}, S.slide(S.W1{e}, h), _); rides_next(Q0.R1{q}, S.W1{e}, tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, low, gear, rid)) : Q0.Rides(o1, v, Q0.R1{x}, S.slide(S.W1{e}, h), x)}
      in_kept(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, a, p, turn, n1, n3, left, d, f0, n, ro, lowo, rest, done, m, Q0.R1{x}, x, S.W1{e}, gear, {==}, moved, side, stays(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, a, left, d, S.W1{e}, f0, x, gear, sz, side_few(xc, hc0, hc1, hc2, z, w, k, g, l, base, was, p0, p, n3, left, d, f0, n, rest, done, m, side),
        T.second(Q0.In(x), Q0.Near(o1, v, x, A.pred(e)), T.first(M.Both(Q0.In(x), Q0.Near(o1, v, x, A.pred(e))), Q0.Near(o1, v, x, A.pred(e)), moved)), why, st))

def one_turn(+tc: M.Timing, +oc: Fo.Three, +fc: Maybe<&2, Nat>, +ac: Bool, +xc: P0.St, +hc0: Nat, +hc1: Nat, +hc2: Nat, +z: C.Brew, +ws: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +p0: U32, +a: Nat, +p: U32, +turn: Nat, +n1: Nat, +n3: Nat, +left: Nat, +d: Nat, +f0: Nat, +n: Nat, +ro: Q0.Ride, +lowo: U32, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, +q: U32, +low: U32, +e: Nat, +gear: Q0.Gear(s, o1, gp, v, E, h), +sz: S.Sizes(k, C.span(z), E, h), +side: Aside(xc, hc0, hc1, hc2, z, w, k, base, was, p0, p, n3, left, d, f0, n, rest, done, m), +st: S.Stock(k, C.span(z), E, h, g, l, a, left, d, S.W1{e}, f0, 1n, 0n), +rid: Q0.Rides(o1, v, Q0.R1{q}, S.W1{e}, low)) -> P.Fine(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, m, G.settle(5n, G.move1(2n, M.lead(q, s, M.one()), K.parts(tc, z, oc, ws, s, fc, ac, f3, al), B.Tick{fi, be, tt, w}, B.Lane{5n, Some{4n}, Game.South{}}, G.Work{K.cellz(xc, z, a, p, turn, ro, lowo, n1, n3), done, rest, K.sold_of(xc), False{}, False{}}))):
  one_ends(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, a, p, turn, n1, n3, left, d, f0, n, ro, lowo, rest, done, m, q, low, e, gear, sz, side, st, rid, M.lead(q, s, M.one()), {==}, gone(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, p, turn, n1, n3, ro, lowo, rest, done, a, M.lead(q, s, M.one())))

def two_ends(+tc: M.Timing, +oc: Fo.Three, +fc: Maybe<&2, Nat>, +ac: Bool, +xc: P0.St, +hc0: Nat, +hc1: Nat, +hc2: Nat, +z: C.Brew, +ws: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +p0: U32, +a: Nat, +p: U32, +turn: Nat, +n1: Nat, +n3: Nat, +left: Nat, +d: Nat, +f0: Nat, +n: Nat, +ro: Q0.Ride, +lowo: U32, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, +q: U32, +y: U32, +low: U32, +e: Nat, +f: Nat, +gear: Q0.Gear(s, o1, gp, v, E, h), +sz: S.Sizes(k, C.span(z), E, h), +side: Aside(xc, hc0, hc1, hc2, z, w, k, base, was, p0, p, n3, left, d, f0, n, rest, done, m), +st: S.Stock(k, C.span(z), E, h, g, l, a, left, d, S.W2{e, f}, f0, 1n, 0n), +rid: Q0.Rides(o1, v, Q0.R2{q, y}, S.W2{e, f}, low), +x: U32, +ex: {M.lead(q, s, M.one()) == x : U32}, got: Gone(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, p, turn, n1, n3, ro, lowo, rest, done, a, x)) -> P.Fine(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, m, G.settle(5n, G.two.go(G.leave(x, K.parts(tc, z, oc, ws, s, fc, ac, f3, al), B.Tick{fi, be, tt, w}, B.Lane{5n, Some{4n}, Game.South{}}, 2n, G.Work{K.cellz(xc, z, a, p, turn, ro, lowo, n1, n3), done, rest, K.sold_of(xc), False{}, False{}}), 2n, x, 2n, y, s, M.one(), K.parts(tc, z, oc, ws, s, fc, ac, f3, al), B.Tick{fi, be, tt, w}, B.Lane{5n, Some{4n}, Game.South{}}, G.Work{K.cellz(xc, z, a, p, turn, ro, lowo, n1, n3), done, rest, K.sold_of(xc), False{}, False{}}))):
  match got:
    case Inl{its}:
      %Equal.sym(Maybe<&2, G.Work>, G.leave(x, K.parts(tc, z, oc, ws, s, fc, ac, f3, al), B.Tick{fi, be, tt, w}, B.Lane{5n, Some{4n}, Game.South{}}, 2n, G.Work{K.cellz(xc, z, a, p, turn, ro, lowo, n1, n3), done, rest, K.sold_of(xc), False{}, False{}}), Some{G.Work{K.cellz(xc, z, 1n+a, p, turn, ro, lowo, n1, n3), done, rest, K.sold_of(xc), False{}, False{}}}, its) : P.Fine(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, m, G.settle(5n, G.two.go(_, 2n, x, 2n, y, s, M.one(), K.parts(tc, z, oc, ws, s, fc, ac, f3, al), B.Tick{fi, be, tt, w}, B.Lane{5n, Some{4n}, Game.South{}}, G.Work{K.cellz(xc, z, a, p, turn, ro, lowo, n1, n3), done, rest, K.sold_of(xc), False{}, False{}})))
      one_turn(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, 1n+a, p, turn, n1, n3, left, d, f0, n, ro, lowo, rest, done, m, y, low, f, gear, sz, side, S.stock_give(k, C.span(z), E, h, g, l, a, left, d, S.W2{e, f}, f0, 1n, 0n, Unit{}, st), drop2(o1, v, q, y, e, f, low, rid))
    case Inr{g1}:
      (its, why) = g1
      %Equal.sym(Maybe<&2, G.Work>, G.leave(x, K.parts(tc, z, oc, ws, s, fc, ac, f3, al), B.Tick{fi, be, tt, w}, B.Lane{5n, Some{4n}, Game.South{}}, 2n, G.Work{K.cellz(xc, z, a, p, turn, ro, lowo, n1, n3), done, rest, K.sold_of(xc), False{}, False{}}), None{}, its) : P.Fine(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, m, G.settle(5n, G.two.go(_, 2n, x, 2n, y, s, M.one(), K.parts(tc, z, oc, ws, s, fc, ac, f3, al), B.Tick{fi, be, tt, w}, B.Lane{5n, Some{4n}, Game.South{}}, G.Work{K.cellz(xc, z, a, p, turn, ro, lowo, n1, n3), done, rest, K.sold_of(xc), False{}, False{}})))
      +y2 = {M.follow(y, x, s, M.one()) : U32}
      +moved = {(%ex : Q0.Rides(o1, v, Q0.R2{_, M.follow(y, _, s, M.one())}, S.slide(S.W2{e, f}, h), M.lower(_, M.follow(y, _, s, M.one()))); rides_next(Q0.R2{q, y}, S.W2{e, f}, tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, low, gear, rid)) : Q0.Rides(o1, v, Q0.R2{x, y2}, S.slide(S.W2{e, f}, h), M.lower(x, y2))}
      in_kept(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, a, p, turn, n1, n3, left, d, f0, n, ro, lowo, rest, done, m, Q0.R2{x, y2}, M.lower(x, y2), S.W2{e, f}, gear, {==}, moved, side, stays(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, a, left, d, S.W2{e, f}, f0, x, gear, sz, side_few(xc, hc0, hc1, hc2, z, w, k, g, l, base, was, p0, p, n3, left, d, f0, n, rest, done, m, side), first2(o1, v, x, y2, A.pred(e), S.moved(f, A.pred(e), h), M.lower(x, y2), moved), why, st))

def two_turn(+tc: M.Timing, +oc: Fo.Three, +fc: Maybe<&2, Nat>, +ac: Bool, +xc: P0.St, +hc0: Nat, +hc1: Nat, +hc2: Nat, +z: C.Brew, +ws: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +p0: U32, +a: Nat, +p: U32, +turn: Nat, +n1: Nat, +n3: Nat, +left: Nat, +d: Nat, +f0: Nat, +n: Nat, +ro: Q0.Ride, +lowo: U32, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, +q: U32, +y: U32, +low: U32, +e: Nat, +f: Nat, +gear: Q0.Gear(s, o1, gp, v, E, h), +sz: S.Sizes(k, C.span(z), E, h), +side: Aside(xc, hc0, hc1, hc2, z, w, k, base, was, p0, p, n3, left, d, f0, n, rest, done, m), +st: S.Stock(k, C.span(z), E, h, g, l, a, left, d, S.W2{e, f}, f0, 1n, 0n), +rid: Q0.Rides(o1, v, Q0.R2{q, y}, S.W2{e, f}, low)) -> P.Fine(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, m, G.settle(5n, G.move2(2n, M.lead(q, s, M.one()), 2n, y, s, M.one(), K.parts(tc, z, oc, ws, s, fc, ac, f3, al), B.Tick{fi, be, tt, w}, B.Lane{5n, Some{4n}, Game.South{}}, G.Work{K.cellz(xc, z, a, p, turn, ro, lowo, n1, n3), done, rest, K.sold_of(xc), False{}, False{}}))):
  two_ends(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, a, p, turn, n1, n3, left, d, f0, n, ro, lowo, rest, done, m, q, y, low, e, f, gear, sz, side, st, rid, M.lead(q, s, M.one()), {==}, gone(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, p, turn, n1, n3, ro, lowo, rest, done, a, M.lead(q, s, M.one())))

def three_ends(+tc: M.Timing, +oc: Fo.Three, +fc: Maybe<&2, Nat>, +ac: Bool, +xc: P0.St, +hc0: Nat, +hc1: Nat, +hc2: Nat, +z: C.Brew, +ws: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +p0: U32, +a: Nat, +p: U32, +turn: Nat, +n1: Nat, +n3: Nat, +left: Nat, +d: Nat, +f0: Nat, +n: Nat, +ro: Q0.Ride, +lowo: U32, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, +q: U32, +y: U32, +b: U32, +low: U32, +e: Nat, +f: Nat, +i: Nat, +gear: Q0.Gear(s, o1, gp, v, E, h), +sz: S.Sizes(k, C.span(z), E, h), +side: Aside(xc, hc0, hc1, hc2, z, w, k, base, was, p0, p, n3, left, d, f0, n, rest, done, m), +st: S.Stock(k, C.span(z), E, h, g, l, a, left, d, S.W3{e, f, i}, f0, 1n, 0n), +rid: Q0.Rides(o1, v, Q0.R3{q, y, b}, S.W3{e, f, i}, low), +x: U32, +ex: {M.lead(q, s, M.one()) == x : U32}, got: Gone(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, p, turn, n1, n3, ro, lowo, rest, done, a, x)) -> P.Fine(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, m, G.settle(5n, G.three.go(G.leave(x, K.parts(tc, z, oc, ws, s, fc, ac, f3, al), B.Tick{fi, be, tt, w}, B.Lane{5n, Some{4n}, Game.South{}}, 2n, G.Work{K.cellz(xc, z, a, p, turn, ro, lowo, n1, n3), done, rest, K.sold_of(xc), False{}, False{}}), 2n, x, 2n, y, 2n, b, s, M.one(), K.parts(tc, z, oc, ws, s, fc, ac, f3, al), B.Tick{fi, be, tt, w}, B.Lane{5n, Some{4n}, Game.South{}}, G.Work{K.cellz(xc, z, a, p, turn, ro, lowo, n1, n3), done, rest, K.sold_of(xc), False{}, False{}}))):
  match got:
    case Inl{its}:
      %Equal.sym(Maybe<&2, G.Work>, G.leave(x, K.parts(tc, z, oc, ws, s, fc, ac, f3, al), B.Tick{fi, be, tt, w}, B.Lane{5n, Some{4n}, Game.South{}}, 2n, G.Work{K.cellz(xc, z, a, p, turn, ro, lowo, n1, n3), done, rest, K.sold_of(xc), False{}, False{}}), Some{G.Work{K.cellz(xc, z, 1n+a, p, turn, ro, lowo, n1, n3), done, rest, K.sold_of(xc), False{}, False{}}}, its) : P.Fine(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, m, G.settle(5n, G.three.go(_, 2n, x, 2n, y, 2n, b, s, M.one(), K.parts(tc, z, oc, ws, s, fc, ac, f3, al), B.Tick{fi, be, tt, w}, B.Lane{5n, Some{4n}, Game.South{}}, G.Work{K.cellz(xc, z, a, p, turn, ro, lowo, n1, n3), done, rest, K.sold_of(xc), False{}, False{}})))
      two_turn(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, 1n+a, p, turn, n1, n3, left, d, f0, n, ro, lowo, rest, done, m, y, b, low, f, i, gear, sz, side, S.stock_give(k, C.span(z), E, h, g, l, a, left, d, S.W3{e, f, i}, f0, 1n, 0n, Unit{}, st), drop3(o1, v, q, y, b, e, f, i, low, rid))
    case Inr{g1}:
      (its, why) = g1
      %Equal.sym(Maybe<&2, G.Work>, G.leave(x, K.parts(tc, z, oc, ws, s, fc, ac, f3, al), B.Tick{fi, be, tt, w}, B.Lane{5n, Some{4n}, Game.South{}}, 2n, G.Work{K.cellz(xc, z, a, p, turn, ro, lowo, n1, n3), done, rest, K.sold_of(xc), False{}, False{}}), None{}, its) : P.Fine(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, m, G.settle(5n, G.three.go(_, 2n, x, 2n, y, 2n, b, s, M.one(), K.parts(tc, z, oc, ws, s, fc, ac, f3, al), B.Tick{fi, be, tt, w}, B.Lane{5n, Some{4n}, Game.South{}}, G.Work{K.cellz(xc, z, a, p, turn, ro, lowo, n1, n3), done, rest, K.sold_of(xc), False{}, False{}})))
      +y2 = {M.follow(y, x, s, M.one()) : U32}
      +b2 = {M.follow(b, y2, s, M.one()) : U32}
      +moved = {(%ex : Q0.Rides(o1, v, Q0.R3{_, M.follow(y, _, s, M.one()), M.follow(b, M.follow(y, _, s, M.one()), s, M.one())}, S.slide(S.W3{e, f, i}, h), M.lower(M.lower(_, M.follow(y, _, s, M.one())), M.follow(b, M.follow(y, _, s, M.one()), s, M.one())));
        rides_next(Q0.R3{q, y, b}, S.W3{e, f, i}, tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, low, gear, rid)) : Q0.Rides(o1, v, Q0.R3{x, y2, b2}, S.slide(S.W3{e, f, i}, h), M.lower(M.lower(x, y2), b2))}
      in_kept(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, a, p, turn, n1, n3, left, d, f0, n, ro, lowo, rest, done, m, Q0.R3{x, y2, b2}, M.lower(M.lower(x, y2), b2), S.W3{e, f, i}, gear, {==}, moved, side, stays(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, a, left, d, S.W3{e, f, i}, f0, x, gear, sz, side_few(xc, hc0, hc1, hc2, z, w, k, g, l, base, was, p0, p, n3, left, d, f0, n, rest, done, m, side), first3(o1, v, x, y2, b2, A.pred(e), S.moved(f, A.pred(e), h), S.moved(i, S.moved(f, A.pred(e), h), h), M.lower(M.lower(x, y2), b2), moved), why, st))

def three_turn(+tc: M.Timing, +oc: Fo.Three, +fc: Maybe<&2, Nat>, +ac: Bool, +xc: P0.St, +hc0: Nat, +hc1: Nat, +hc2: Nat, +z: C.Brew, +ws: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +p0: U32, +a: Nat, +p: U32, +turn: Nat, +n1: Nat, +n3: Nat, +left: Nat, +d: Nat, +f0: Nat, +n: Nat, +ro: Q0.Ride, +lowo: U32, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, +q: U32, +y: U32, +b: U32, +low: U32, +e: Nat, +f: Nat, +i: Nat, +gear: Q0.Gear(s, o1, gp, v, E, h), +sz: S.Sizes(k, C.span(z), E, h), +side: Aside(xc, hc0, hc1, hc2, z, w, k, base, was, p0, p, n3, left, d, f0, n, rest, done, m), +st: S.Stock(k, C.span(z), E, h, g, l, a, left, d, S.W3{e, f, i}, f0, 1n, 0n), +rid: Q0.Rides(o1, v, Q0.R3{q, y, b}, S.W3{e, f, i}, low)) -> P.Fine(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, m, G.settle(5n, G.move3(2n, M.lead(q, s, M.one()), 2n, y, 2n, b, s, M.one(), K.parts(tc, z, oc, ws, s, fc, ac, f3, al), B.Tick{fi, be, tt, w}, B.Lane{5n, Some{4n}, Game.South{}}, G.Work{K.cellz(xc, z, a, p, turn, ro, lowo, n1, n3), done, rest, K.sold_of(xc), False{}, False{}}))):
  three_ends(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, a, p, turn, n1, n3, left, d, f0, n, ro, lowo, rest, done, m, q, y, b, low, e, f, i, gear, sz, side, st, rid, M.lead(q, s, M.one()), {==}, gone(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, p, turn, n1, n3, ro, lowo, rest, done, a, M.lead(q, s, M.one())))

# ---- The belt's turn ----

def ones_yes(+n: Nat, c: Bool, +e: {Nat.is_eq(n, 60n) == c : Bool}) -> {O.rests(n) == M.ones(c) : Nat}:
  %e : {O.rests(n) == M.ones(_) : Nat}
  {==}

def dozed(+n: Nat) -> Nat:
  M.doze(Nat.is_lt(n, 60n), n)

def dry_nod(c: Bool, +new: Nat, +tc: M.Timing, +oc: Fo.Three, +fc: Maybe<&2, Nat>, +ac: Bool, +xc: P0.St, +hc0: Nat, +hc1: Nat, +hc2: Nat, +z: C.Brew, +ws: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +ec: {Nat.is_eq(new, 60n) == c : Bool}, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +p0: U32, +a: Nat, +p: U32, +turn: Nat, +n1: Nat, +n3: Nat, +left: Nat, +d: Nat, +f0: Nat, +n: Nat, +low: U32, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, +three: V.Three(xc, hc0, hc1, hc2, 5n <> rest, done, n1, n3, f0, 1n), +st: S.Stock(k, C.span(z), E, h, g, l, a, left, d, S.W0{}, f0, 0n, 0n),
  +made: M.Both(M.Both(P.Owes(z, k, base, left, d, n), C.Wound(z, left, p)), P.Did(f0, z, p0, p, was, n)), +cool: Q0.Cool(w, k, d), +few: T.Le(Nat.add(M.len(rest), f0), m)) -> P.Fine(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, m, G.requeue(c, G.Belt{G.Empty{}, M.one(), new}, 5n, G.Work{K.cellz(xc, z, a, p, turn, Q0.R0{}, low, n1, n3), done, rest, K.sold_of(xc), False{}, False{}})):
  match c:
    case True{}:
      (Q0.St{a, p, turn, Q0.R0{}, low, new, n3}, (Q0.Gh{left, d, S.W0{}, f0, 0n, n}, (M.swap(rest), (done, ({==}, ((T.second({1n == 1n : Nat}, V.Three(xc, hc0, hc1, hc2, M.swap(rest), done, new, n3, f0, 0n), V.three_slept1(xc, hc0, hc1, hc2, rest, done, n1, n3, f0, 1n, new, ones_yes(new, True{}, ec), three)),
        (st, (made, (Unit{}, cool)))), Q0.swap_few(rest, f0, m, few)))))))
    case False{}:
      (Q0.St{a, p, turn, Q0.R0{}, low, new, n3}, (Q0.Gh{left, d, S.W0{}, f0, 0n, n}, (rest, (5n <> done, ({==}, ((T.second({1n == 1n : Nat}, V.Three(xc, hc0, hc1, hc2, rest, 5n <> done, new, n3, f0, 0n), V.three_had1(xc, hc0, hc1, hc2, rest, done, n1, n3, f0, 1n, new, ones_yes(new, False{}, ec), three)),
        (st, (made, (Unit{}, cool)))), few))))))

def belt_turn(r: Q0.Ride, row: S.Row, +tc: M.Timing, +oc: Fo.Three, +fc: Maybe<&2, Nat>, +ac: Bool, +xc: P0.St, +hc0: Nat, +hc1: Nat, +hc2: Nat, +z: C.Brew, +ws: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +p0: U32, +a: Nat, +p: U32, +turn: Nat, +n1: Nat, +n3: Nat, +left: Nat, +d: Nat, +f0: Nat, +n: Nat, +low: U32, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, +gear: Q0.Gear(s, o1, gp, v, E, h), +sz: S.Sizes(k, C.span(z), E, h), +three: V.Three(xc, hc0, hc1, hc2, 5n <> rest, done, Q0.nap1(r, n1), n3, f0, 1n), +st: S.Stock(k, C.span(z), E, h, g, l, a, left, d, row, f0, 1n, 0n), +made: M.Both(M.Both(P.Owes(z, k, base, left, d, n), C.Wound(z, left, p)), P.Did(f0, z, p0, p, was, n)), +cool: Q0.Cool(w, k, d), +f: T.Le(f0, 1n), +few: T.Le(Nat.add(M.len(rest), f0), m), +rid: Q0.Rides(o1, v, r, row, low)) -> P.Fine(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, m, G.visit(Some{K.pods(r, low, n1)}, Some{G.Track{s, False{}, Game.South{}, Some{4n}, False{}}}, K.parts(tc, z, oc, ws, s, fc, ac, f3, al), B.Tick{fi, be, tt, w}, 5n, G.Work{K.cellz(xc, z, a, p, turn, r, low, n1, n3), done, rest, K.sold_of(xc), False{}, False{}})):
  match r row:
    case Q0.R0{} S.W0{}:
      dry_nod(Nat.is_eq(dozed(n1), 60n), dozed(n1), tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, {==}, g, l, base, was, p0, a, p, turn, n1, n3, left, d, f0, n, low, rest, done, m, three, S.stock_bare(k, C.span(z), E, h, g, l, a, left, d, f0, 1n, 0n, 0n, st), made, cool, few)
    case Q0.R1{+x} S.W1{+e}:
      one_turn(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, a, p, turn, n1, n3, left, d, f0, n, Q0.R1{x}, low, rest, done, m, x, low, e, gear, sz, (T.second({1n == 1n : Nat}, V.Three(xc, hc0, hc1, hc2, rest, 5n <> done, 0n, n3, f0, 0n), V.three_had1(xc, hc0, hc1, hc2, rest, done, 0n, n3, f0, 1n, 0n, {==}, three)), (made, (cool, (f, few)))), st, rid)
    case Q0.R2{+x, +y} S.W2{+e, +i}:
      two_turn(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, a, p, turn, n1, n3, left, d, f0, n, Q0.R2{x, y}, low, rest, done, m, x, y, low, e, i, gear, sz, (T.second({1n == 1n : Nat}, V.Three(xc, hc0, hc1, hc2, rest, 5n <> done, 0n, n3, f0, 0n), V.three_had1(xc, hc0, hc1, hc2, rest, done, 0n, n3, f0, 1n, 0n, {==}, three)), (made, (cool, (f, few)))), st, rid)
    case Q0.R3{+x, +y, +b} S.W3{+e, +i, +j}:
      three_turn(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, a, p, turn, n1, n3, left, d, f0, n, Q0.R3{x, y, b}, low, rest, done, m, x, y, b, low, e, i, j, gear, sz, (T.second({1n == 1n : Nat}, V.Three(xc, hc0, hc1, hc2, rest, 5n <> done, 0n, n3, f0, 0n), V.three_had1(xc, hc0, hc1, hc2, rest, done, 0n, n3, f0, 1n, 0n, {==}, three)), (made, (cool, (f, few)))), st, rid)
    case Q0.R0{} S.W1{e}:
      Empty.absurd(P.Fine(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, m, G.visit(Some{K.pods(Q0.R0{}, low, n1)}, Some{G.Track{s, False{}, Game.South{}, Some{4n}, False{}}}, K.parts(tc, z, oc, ws, s, fc, ac, f3, al), B.Tick{fi, be, tt, w}, 5n, G.Work{K.cellz(xc, z, a, p, turn, Q0.R0{}, low, n1, n3), done, rest, K.sold_of(xc), False{}, False{}})), rid)
    case Q0.R0{} S.W2{e, i}:
      Empty.absurd(P.Fine(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, m, G.visit(Some{K.pods(Q0.R0{}, low, n1)}, Some{G.Track{s, False{}, Game.South{}, Some{4n}, False{}}}, K.parts(tc, z, oc, ws, s, fc, ac, f3, al), B.Tick{fi, be, tt, w}, 5n, G.Work{K.cellz(xc, z, a, p, turn, Q0.R0{}, low, n1, n3), done, rest, K.sold_of(xc), False{}, False{}})), rid)
    case Q0.R0{} S.W3{e, i, j}:
      Empty.absurd(P.Fine(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, m, G.visit(Some{K.pods(Q0.R0{}, low, n1)}, Some{G.Track{s, False{}, Game.South{}, Some{4n}, False{}}}, K.parts(tc, z, oc, ws, s, fc, ac, f3, al), B.Tick{fi, be, tt, w}, 5n, G.Work{K.cellz(xc, z, a, p, turn, Q0.R0{}, low, n1, n3), done, rest, K.sold_of(xc), False{}, False{}})), rid)
    case Q0.R1{x} S.W0{}:
      Empty.absurd(P.Fine(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, m, G.visit(Some{K.pods(Q0.R1{x}, low, n1)}, Some{G.Track{s, False{}, Game.South{}, Some{4n}, False{}}}, K.parts(tc, z, oc, ws, s, fc, ac, f3, al), B.Tick{fi, be, tt, w}, 5n, G.Work{K.cellz(xc, z, a, p, turn, Q0.R1{x}, low, n1, n3), done, rest, K.sold_of(xc), False{}, False{}})), rid)
    case Q0.R1{x} S.W2{e, i}:
      Empty.absurd(P.Fine(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, m, G.visit(Some{K.pods(Q0.R1{x}, low, n1)}, Some{G.Track{s, False{}, Game.South{}, Some{4n}, False{}}}, K.parts(tc, z, oc, ws, s, fc, ac, f3, al), B.Tick{fi, be, tt, w}, 5n, G.Work{K.cellz(xc, z, a, p, turn, Q0.R1{x}, low, n1, n3), done, rest, K.sold_of(xc), False{}, False{}})), rid)
    case Q0.R1{x} S.W3{e, i, j}:
      Empty.absurd(P.Fine(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, m, G.visit(Some{K.pods(Q0.R1{x}, low, n1)}, Some{G.Track{s, False{}, Game.South{}, Some{4n}, False{}}}, K.parts(tc, z, oc, ws, s, fc, ac, f3, al), B.Tick{fi, be, tt, w}, 5n, G.Work{K.cellz(xc, z, a, p, turn, Q0.R1{x}, low, n1, n3), done, rest, K.sold_of(xc), False{}, False{}})), rid)
    case Q0.R2{x, y} S.W0{}:
      Empty.absurd(P.Fine(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, m, G.visit(Some{K.pods(Q0.R2{x, y}, low, n1)}, Some{G.Track{s, False{}, Game.South{}, Some{4n}, False{}}}, K.parts(tc, z, oc, ws, s, fc, ac, f3, al), B.Tick{fi, be, tt, w}, 5n, G.Work{K.cellz(xc, z, a, p, turn, Q0.R2{x, y}, low, n1, n3), done, rest, K.sold_of(xc), False{}, False{}})), rid)
    case Q0.R2{x, y} S.W1{e}:
      Empty.absurd(P.Fine(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, m, G.visit(Some{K.pods(Q0.R2{x, y}, low, n1)}, Some{G.Track{s, False{}, Game.South{}, Some{4n}, False{}}}, K.parts(tc, z, oc, ws, s, fc, ac, f3, al), B.Tick{fi, be, tt, w}, 5n, G.Work{K.cellz(xc, z, a, p, turn, Q0.R2{x, y}, low, n1, n3), done, rest, K.sold_of(xc), False{}, False{}})), rid)
    case Q0.R2{x, y} S.W3{e, i, j}:
      Empty.absurd(P.Fine(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, m, G.visit(Some{K.pods(Q0.R2{x, y}, low, n1)}, Some{G.Track{s, False{}, Game.South{}, Some{4n}, False{}}}, K.parts(tc, z, oc, ws, s, fc, ac, f3, al), B.Tick{fi, be, tt, w}, 5n, G.Work{K.cellz(xc, z, a, p, turn, Q0.R2{x, y}, low, n1, n3), done, rest, K.sold_of(xc), False{}, False{}})), rid)
    case Q0.R3{x, y, b} S.W0{}:
      Empty.absurd(P.Fine(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, m, G.visit(Some{K.pods(Q0.R3{x, y, b}, low, n1)}, Some{G.Track{s, False{}, Game.South{}, Some{4n}, False{}}}, K.parts(tc, z, oc, ws, s, fc, ac, f3, al), B.Tick{fi, be, tt, w}, 5n, G.Work{K.cellz(xc, z, a, p, turn, Q0.R3{x, y, b}, low, n1, n3), done, rest, K.sold_of(xc), False{}, False{}})), rid)
    case Q0.R3{x, y, b} S.W1{e}:
      Empty.absurd(P.Fine(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, m, G.visit(Some{K.pods(Q0.R3{x, y, b}, low, n1)}, Some{G.Track{s, False{}, Game.South{}, Some{4n}, False{}}}, K.parts(tc, z, oc, ws, s, fc, ac, f3, al), B.Tick{fi, be, tt, w}, 5n, G.Work{K.cellz(xc, z, a, p, turn, Q0.R3{x, y, b}, low, n1, n3), done, rest, K.sold_of(xc), False{}, False{}})), rid)
    case Q0.R3{x, y, b} S.W2{e, i}:
      Empty.absurd(P.Fine(tc, oc, fc, ac, xc, hc0, hc1, hc2, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, m, G.visit(Some{K.pods(Q0.R3{x, y, b}, low, n1)}, Some{G.Track{s, False{}, Game.South{}, Some{4n}, False{}}}, K.parts(tc, z, oc, ws, s, fc, ac, f3, al), B.Tick{fi, be, tt, w}, 5n, G.Work{K.cellz(xc, z, a, p, turn, Q0.R3{x, y, b}, low, n1, n3), done, rest, K.sold_of(xc), False{}, False{}})), rid)
