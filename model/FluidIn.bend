import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as D
import ./FluidClock.bend as C
import ./FluidOne.bend as P
import ./FluidSums.bend as S
import ./FluidTurns.bend as U
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./PressOrder.bend as O
import ./Timing.bend as T

# The belt in of FluidOne: it offers its items to the maker.
# Written by explore/fluids/proof/pre.py from in.src.


# What the belt in doesn't change, after its turn.
def Aside(+z: C.Brew, +w: Bool, +k: Nat, +base: Nat, +was: Nat, +p0: U32, +p: U32, +n3: Nat, +left: Nat, +d: Nat, +f0: Nat, +n: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat) -> Data:
  M.Both(U.Three(rest, 1n <> done, 0n, n3, f0, 0n), M.Both(M.Both(M.Both(P.Owes(z, k, base, left, d, n), C.Wound(z, left, p)), P.Did(f0, z, p0, p, was, n)),
    M.Both(P.Cool(w, k, d), M.Both(T.Le(f0, 1n), T.Le(Nat.add(M.len(rest), f0), m)))))

def gift(yes: Bool, w: G.Work) -> Maybe<&2, G.Work>:
  match yes:
    case True{}:
      Some{w}
    case False{}:
      None{}

# The maker takes an item while it has less than ten.
def give_item(a: Nat, +z: C.Brew, +ws: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +p: U32, +turn: Nat, +n1: Nat, +n3: Nat, +ro: P.Ride, +lowo: U32, +rest: +List<Nat>, +done: +List<Nat>) ->
    {G.exits(True{}, P.parts(z, ws, s, f3, al), B.Tick{fi, be, tt, w}, B.Lane{1n, Some{0n}, Game.East{}}, 0n, G.Work{P.cells(z, a, p, turn, ro, lowo, n1, n3), done, rest, 0n, False{}, False{}}) == gift(Nat.is_lt(a, 10n), G.Work{P.cells(z, 1n+a, p, turn, ro, lowo, n1, n3), done, rest, 0n, False{}, False{}}) : Maybe<&2, G.Work>}:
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
def Gone(+z: C.Brew, +ws: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +p: U32, +turn: Nat, +n1: Nat, +n3: Nat, +ro: P.Ride, +lowo: U32, +rest: +List<Nat>, +done: +List<Nat>, +a: Nat, +x: U32) -> Type:
  {G.leave(x, P.parts(z, ws, s, f3, al), B.Tick{fi, be, tt, w}, B.Lane{1n, Some{0n}, Game.East{}}, 0n, G.Work{P.cells(z, a, p, turn, ro, lowo, n1, n3), done, rest, 0n, False{}, False{}}) == Some{G.Work{P.cells(z, 1n+a, p, turn, ro, lowo, n1, n3), done, rest, 0n, False{}, False{}}} : Maybe<&2, G.Work>} | ({G.leave(x, P.parts(z, ws, s, f3, al), B.Tick{fi, be, tt, w}, B.Lane{1n, Some{0n}, Game.East{}}, 0n, G.Work{P.cells(z, a, p, turn, ro, lowo, n1, n3), done, rest, 0n, False{}, False{}}) == None{} : Maybe<&2, G.Work>} & ({U32.is_le(M.one(), x) == False{} : Bool} | {Nat.is_lt(a, 10n) == False{} : Bool}))

def taken_if(b: Bool, +z: C.Brew, +ws: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +p: U32, +turn: Nat, +n1: Nat, +n3: Nat, +ro: P.Ride, +lowo: U32, +rest: +List<Nat>, +done: +List<Nat>, +a: Nat, +x: U32, +eb: {Nat.is_lt(a, 10n) == b : Bool}, +its: {G.leave(x, P.parts(z, ws, s, f3, al), B.Tick{fi, be, tt, w}, B.Lane{1n, Some{0n}, Game.East{}}, 0n, G.Work{P.cells(z, a, p, turn, ro, lowo, n1, n3), done, rest, 0n, False{}, False{}}) == gift(b, G.Work{P.cells(z, 1n+a, p, turn, ro, lowo, n1, n3), done, rest, 0n, False{}, False{}}) : Maybe<&2, G.Work>}) -> Gone(z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, p, turn, n1, n3, ro, lowo, rest, done, a, x):
  match b:
    case True{}:
      Inl{its}
    case False{}:
      Inr{(its, Inr{eb})}

def gone_if(c: Bool, +z: C.Brew, +ws: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +p: U32, +turn: Nat, +n1: Nat, +n3: Nat, +ro: P.Ride, +lowo: U32, +rest: +List<Nat>, +done: +List<Nat>, +a: Nat, +x: U32, +ec: {U32.is_le(M.one(), x) == c : Bool},
  +its: {G.leave(x, P.parts(z, ws, s, f3, al), B.Tick{fi, be, tt, w}, B.Lane{1n, Some{0n}, Game.East{}}, 0n, G.Work{P.cells(z, a, p, turn, ro, lowo, n1, n3), done, rest, 0n, False{}, False{}}) == G.exits(c, P.parts(z, ws, s, f3, al), B.Tick{fi, be, tt, w}, B.Lane{1n, Some{0n}, Game.East{}}, 0n, G.Work{P.cells(z, a, p, turn, ro, lowo, n1, n3), done, rest, 0n, False{}, False{}}) : Maybe<&2, G.Work>}) -> Gone(z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, p, turn, n1, n3, ro, lowo, rest, done, a, x):
  match c:
    case True{}:
      taken_if(Nat.is_lt(a, 10n), z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, p, turn, n1, n3, ro, lowo, rest, done, a, x, {==},
        Equal.trans(Maybe<&2, G.Work>, G.leave(x, P.parts(z, ws, s, f3, al), B.Tick{fi, be, tt, w}, B.Lane{1n, Some{0n}, Game.East{}}, 0n, G.Work{P.cells(z, a, p, turn, ro, lowo, n1, n3), done, rest, 0n, False{}, False{}}), G.exits(True{}, P.parts(z, ws, s, f3, al), B.Tick{fi, be, tt, w}, B.Lane{1n, Some{0n}, Game.East{}}, 0n, G.Work{P.cells(z, a, p, turn, ro, lowo, n1, n3), done, rest, 0n, False{}, False{}}), gift(Nat.is_lt(a, 10n), G.Work{P.cells(z, 1n+a, p, turn, ro, lowo, n1, n3), done, rest, 0n, False{}, False{}}), its, give_item(a, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, p, turn, n1, n3, ro, lowo, rest, done)))
    case False{}:
      Inr{(its, Inl{ec})}

def gone(+z: C.Brew, +ws: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +p: U32, +turn: Nat, +n1: Nat, +n3: Nat, +ro: P.Ride, +lowo: U32, +rest: +List<Nat>, +done: +List<Nat>, +a: Nat, +x: U32) -> Gone(z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, p, turn, n1, n3, ro, lowo, rest, done, a, x):
  gone_if(U32.is_le(M.one(), x), z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, p, turn, n1, n3, ro, lowo, rest, done, a, x, {==}, {==})

# ---- How the belt moves when the first item stays ----

def next(r: P.Ride, +s: U32) -> P.Ride:
  match r:
    case P.R0{}:
      P.R0{}
    case P.R1{p}:
      P.R1{M.lead(p, s, M.one())}
    case P.R2{p, +q}:
      +x = {M.lead(p, s, M.one()) : U32}
      P.R2{x, M.follow(q, x, s, M.one())}
    case P.R3{p, +q, +y}:
      +x = {M.lead(p, s, M.one()) : U32}
      +x2 = {M.follow(q, x, s, M.one()) : U32}
      P.R3{x, x2, M.follow(y, x2, s, M.one())}

def low_next(r: P.Ride, +low: U32) -> U32:
  match r:
    case P.R0{}:
      low
    case P.R1{p}:
      p
    case P.R2{+p, +q}:
      M.lower(p, q)
    case P.R3{+p, +q, +y}:
      M.lower(M.lower(p, q), y)

def lower_near(+o1: U32, +v: Nat, +p: U32, +q: U32, +e: Nat, +f: Nat, +a: P.Near(o1, v, p, e), +b: P.Near(o1, v, q, f), +le: T.Le(e, f)) -> P.Near(o1, v, M.lower(p, q), f):
  D.pick_near(U32.is_lt(q, p), o1, q, p, Nat.mul(f, v), b, D.longer(o1, p, v, e, f, a, le))

def pred_most(f: Nat) -> T.Le(f, 1n+A.pred(f)):
  match f:
    case 0n:
      {==}
    case 1n+x:
      A.le_refl(x)

# One that follows, with its new deadline.
def comes(+z: C.Brew, +ws: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +q: U32, +x: U32, +f: Nat, +e2: Nat, +gear: P.Gear(s, o1, gp, v, E, h), +inq: P.In(q), +inx: P.In(x), +hq: P.Near(o1, v, q, f), +hx: P.Near(o1, v, x, e2)) -> P.Near(o1, v, M.follow(q, x, s, M.one()), S.moved(f, e2, h)):
  D.follow_due(o1, gp, q, x, s, v, h, f, e2, S.moved(f, e2, h), P.gear_speed(s, o1, gp, v, E, h, gear), inq, inx, hq, hx,
    A.le_trans(f, 1n+A.pred(f), 1n+S.moved(f, e2, h), pred_most(f), S.later_l(A.pred(f), Nat.add(e2, h))), S.later_r(A.pred(f), Nat.add(e2, h)))

def behind(+f: Nat, +e2: Nat, +h: Nat) -> T.Le(e2, S.moved(f, e2, h)):
  A.le_trans(e2, Nat.add(e2, h), S.moved(f, e2, h), A.le_add_r(e2, h), S.later_r(A.pred(f), Nat.add(e2, h)))

def leads(+z: C.Brew, +ws: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +x: U32, +e: Nat, +gear: P.Gear(s, o1, gp, v, E, h), +inx: P.In(x), +hx: P.Near(o1, v, x, e)) -> P.Near(o1, v, M.lead(x, s, M.one()), A.pred(e)):
  D.fall_near(o1, gp, x, s, v, h, e, P.gear_speed(s, o1, gp, v, E, h, gear), inx, hx)

def rides_next(r: P.Ride, row: S.Row, +z: C.Brew, +ws: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +low: U32, +gear: P.Gear(s, o1, gp, v, E, h), rid: P.Rides(o1, v, r, row, low)) -> P.Rides(o1, v, next(r, s), S.slide(row, h), low_next(next(r, s), low)):
  match r row:
    case P.R0{} S.W0{}:
      Unit{}
    case P.R1{+x} S.W1{+e}:
      ((inx_, hx_), b) = rid
      +inx = {inx_ : P.In(x)}
      +hx = {hx_ : P.Near(o1, v, x, e)}
      +n1 = {leads(z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, x, e, gear, inx, hx) : P.Near(o1, v, M.lead(x, s, M.one()), A.pred(e))}
      ((P.in_lead(x, s), n1), n1)
    case P.R2{+x, +q} S.W2{+e, +f}:
      ((inx_, hx_), ((inq_, hq_), b)) = rid
      +inx = {inx_ : P.In(x)}
      +hx = {hx_ : P.Near(o1, v, x, e)}
      +inq = {inq_ : P.In(q)}
      +hq = {hq_ : P.Near(o1, v, q, f)}
      +x1 = {M.lead(x, s, M.one()) : U32}
      +n1 = {leads(z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, x, e, gear, inx, hx) : P.Near(o1, v, x1, A.pred(e))}
      +n2 = {comes(z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, q, x1, f, A.pred(e), gear, inq, P.in_lead(x, s), hq, n1) : P.Near(o1, v, M.follow(q, x1, s, M.one()), S.moved(f, A.pred(e), h))}
      ((P.in_lead(x, s), n1), ((P.in_follow(q, x1, s), n2), lower_near(o1, v, x1, M.follow(q, x1, s, M.one()), A.pred(e), S.moved(f, A.pred(e), h), n1, n2, behind(f, A.pred(e), h))))
    case P.R3{+x, +q, +y} S.W3{+e, +f, +i}:
      ((inx_, hx_), ((inq_, hq_), ((iny_, hy_), b))) = rid
      +inx = {inx_ : P.In(x)}
      +hx = {hx_ : P.Near(o1, v, x, e)}
      +inq = {inq_ : P.In(q)}
      +hq = {hq_ : P.Near(o1, v, q, f)}
      +iny = {iny_ : P.In(y)}
      +hy = {hy_ : P.Near(o1, v, y, i)}
      +x1 = {M.lead(x, s, M.one()) : U32}
      +x2 = {M.follow(q, x1, s, M.one()) : U32}
      +x3 = {M.follow(y, x2, s, M.one()) : U32}
      +e2 = {S.moved(f, A.pred(e), h) : Nat}
      +n1 = {leads(z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, x, e, gear, inx, hx) : P.Near(o1, v, x1, A.pred(e))}
      +n2 = {comes(z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, q, x1, f, A.pred(e), gear, inq, P.in_lead(x, s), hq, n1) : P.Near(o1, v, x2, e2)}
      +n3 = {comes(z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, y, x2, i, e2, gear, iny, P.in_follow(q, x1, s), hy, n2) : P.Near(o1, v, x3, S.moved(i, e2, h))}
      ((P.in_lead(x, s), n1), ((P.in_follow(q, x1, s), n2), ((P.in_follow(y, x2, s), n3),
        lower_near(o1, v, M.lower(x1, x2), x3, e2, S.moved(i, e2, h), lower_near(o1, v, x1, x2, A.pred(e), e2, n1, n2, behind(f, A.pred(e), h)), n3, behind(i, e2, h)))))
    case P.R0{} S.W1{e}:
      Empty.absurd(P.Rides(o1, v, next(P.R0{}, s), S.slide(S.W1{e}, h), low_next(next(P.R0{}, s), low)), rid)
    case P.R0{} S.W2{e, i}:
      Empty.absurd(P.Rides(o1, v, next(P.R0{}, s), S.slide(S.W2{e, i}, h), low_next(next(P.R0{}, s), low)), rid)
    case P.R0{} S.W3{e, i, j}:
      Empty.absurd(P.Rides(o1, v, next(P.R0{}, s), S.slide(S.W3{e, i, j}, h), low_next(next(P.R0{}, s), low)), rid)
    case P.R1{x} S.W0{}:
      Empty.absurd(P.Rides(o1, v, next(P.R1{x}, s), S.slide(S.W0{}, h), low_next(next(P.R1{x}, s), low)), rid)
    case P.R1{x} S.W2{e, i}:
      Empty.absurd(P.Rides(o1, v, next(P.R1{x}, s), S.slide(S.W2{e, i}, h), low_next(next(P.R1{x}, s), low)), rid)
    case P.R1{x} S.W3{e, i, j}:
      Empty.absurd(P.Rides(o1, v, next(P.R1{x}, s), S.slide(S.W3{e, i, j}, h), low_next(next(P.R1{x}, s), low)), rid)
    case P.R2{x, y} S.W0{}:
      Empty.absurd(P.Rides(o1, v, next(P.R2{x, y}, s), S.slide(S.W0{}, h), low_next(next(P.R2{x, y}, s), low)), rid)
    case P.R2{x, y} S.W1{e}:
      Empty.absurd(P.Rides(o1, v, next(P.R2{x, y}, s), S.slide(S.W1{e}, h), low_next(next(P.R2{x, y}, s), low)), rid)
    case P.R2{x, y} S.W3{e, i, j}:
      Empty.absurd(P.Rides(o1, v, next(P.R2{x, y}, s), S.slide(S.W3{e, i, j}, h), low_next(next(P.R2{x, y}, s), low)), rid)
    case P.R3{x, y, b} S.W0{}:
      Empty.absurd(P.Rides(o1, v, next(P.R3{x, y, b}, s), S.slide(S.W0{}, h), low_next(next(P.R3{x, y, b}, s), low)), rid)
    case P.R3{x, y, b} S.W1{e}:
      Empty.absurd(P.Rides(o1, v, next(P.R3{x, y, b}, s), S.slide(S.W1{e}, h), low_next(next(P.R3{x, y, b}, s), low)), rid)
    case P.R3{x, y, b} S.W2{e, i}:
      Empty.absurd(P.Rides(o1, v, next(P.R3{x, y, b}, s), S.slide(S.W2{e, i}, h), low_next(next(P.R3{x, y, b}, s), low)), rid)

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

def stays(+z: C.Brew, +ws: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +p0: U32, +a: Nat, +left: Nat, +d: Nat, +row: S.Row, +f0: Nat, +x: U32, +gear: P.Gear(s, o1, gp, v, E, h), +sz: S.Sizes(k, C.span(z), E, h), +few: T.Le(f0, 1n), +near: P.Near(o1, v, x, A.pred(S.first_of(row))),
  why: {U32.is_le(M.one(), x) == False{} : Bool} | {Nat.is_lt(a, 10n) == False{} : Bool}, st: S.Stock(k, C.span(z), E, h, g, l, a, left, d, row, f0, 1n, 0n)) -> &two:S.Row -> (S.Stock(k, C.span(z), E, h, g, l, a, left, d, two, f0, 0n, 0n) & S.Kept(S.slide(row, h), two, E, h)):
  match why:
    case Inl{e}:
      (S.slide(row, h), (S.stock_slide(k, C.span(z), E, h, g, l, a, left, d, row, f0, sz, D.still_to_go(A.pred(S.first_of(row)), o1, x, v, D.speed_one(o1, gp, s, v, h, P.gear_speed(s, o1, gp, v, E, h, gear)), near, e), st), Inl{{==}}))
    case Inr{full}:
      (S.anew(row, E, h), (hold_any(a, k, C.span(z), E, h, g, l, left, d, row, f0, sz, few, full, st), Inr{anew_slide(row, E, h)}))

# After its turn the belt is awake if anything is on it.
def in_done(+z: C.Brew, +ws: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +p0: U32, +a: Nat, +p: U32, +turn: Nat, +n1: Nat, +n3: Nat, +left: Nat, +d: Nat, +f0: Nat, +n: Nat, +ro: P.Ride, +lowo: U32, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, +r: P.Ride, +low: U32, +row: S.Row, +awake: {P.nap1(r, 0n) == 0n : Nat}, st: S.Stock(k, C.span(z), E, h, g, l, a, left, d, row, f0, 0n, 0n), rid: P.Rides(o1, v, r, row, low), side: Aside(z, w, k, base, was, p0, p, n3, left, d, f0, n, rest, done, m)) -> P.Fine(z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, m, G.Work{P.cells(z, a, p, turn, r, low, 0n, n3), 1n <> done, rest, 0n, False{}, False{}}):
  (three, (made, (cool, (f, few)))) = side
  (P.St{a, p, turn, r, low, 0n, n3}, (P.Gh{left, d, row, f0, 0n, n}, (rest, (1n <> done, ({==},
    (((%Equal.sym(Nat, P.nap1(r, 0n), 0n, awake) : U.Three(rest, 1n <> done, _, n3, f0, 0n)
      three), (st, (made, (rid, cool)))), few))))))

def in_kept(+z: C.Brew, +ws: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +p0: U32, +a: Nat, +p: U32, +turn: Nat, +n1: Nat, +n3: Nat, +left: Nat, +d: Nat, +f0: Nat, +n: Nat, +ro: P.Ride, +lowo: U32, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, +r: P.Ride, +low: U32, +row: S.Row, +gear: P.Gear(s, o1, gp, v, E, h), +awake: {P.nap1(r, 0n) == 0n : Nat}, rid: P.Rides(o1, v, r, S.slide(row, h), low), side: Aside(z, w, k, base, was, p0, p, n3, left, d, f0, n, rest, done, m), kept: &two:S.Row -> (S.Stock(k, C.span(z), E, h, g, l, a, left, d, two, f0, 0n, 0n) & S.Kept(S.slide(row, h), two, E, h))) -> P.Fine(z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, m, G.Work{P.cells(z, a, p, turn, r, low, 0n, n3), 1n <> done, rest, 0n, False{}, False{}}):
  (+two, both) = kept
  (st, how) = both
  in_done(z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, a, p, turn, n1, n3, left, d, f0, n, ro, lowo, rest, done, m, r, low, two, awake, st, P.rides_kept(r, S.slide(row, h), two, s, gp, o1, v, E, h, low, gear, rid, how), side)

def side_few(+z: C.Brew, +w: Bool, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +p0: U32, +p: U32, +n3: Nat, +left: Nat, +d: Nat, +f0: Nat, +n: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, side: Aside(z, w, k, base, was, p0, p, n3, left, d, f0, n, rest, done, m)) -> T.Le(f0, 1n):
  (three, (made, (cool, (f, few)))) = side
  f

# ---- One, two or three items ----

def drop2(+o1: U32, +v: Nat, +x: U32, +y: U32, +e: Nat, +f: Nat, +low: U32, r: P.Rides(o1, v, P.R2{x, y}, S.W2{e, f}, low)) -> P.Rides(o1, v, P.R1{y}, S.W1{f}, low):
  (a, b) = r
  b

def drop3(+o1: U32, +v: Nat, +x: U32, +y: U32, +b: U32, +e: Nat, +f: Nat, +i: Nat, +low: U32, r: P.Rides(o1, v, P.R3{x, y, b}, S.W3{e, f, i}, low)) -> P.Rides(o1, v, P.R2{y, b}, S.W2{f, i}, low):
  (a, c) = r
  c

def first2(+o1: U32, +v: Nat, +x: U32, +y: U32, +e: Nat, +f: Nat, +low: U32, r: P.Rides(o1, v, P.R2{x, y}, S.W2{e, f}, low)) -> P.Near(o1, v, x, e):
  ((i, a), b) = r
  a

def first3(+o1: U32, +v: Nat, +x: U32, +y: U32, +b: U32, +e: Nat, +f: Nat, +i: Nat, +low: U32, r: P.Rides(o1, v, P.R3{x, y, b}, S.W3{e, f, i}, low)) -> P.Near(o1, v, x, e):
  ((j, a), c) = r
  a


def one_ends(+z: C.Brew, +ws: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +p0: U32, +a: Nat, +p: U32, +turn: Nat, +n1: Nat, +n3: Nat, +left: Nat, +d: Nat, +f0: Nat, +n: Nat, +ro: P.Ride, +lowo: U32, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, +q: U32, +low: U32, +e: Nat, +gear: P.Gear(s, o1, gp, v, E, h), +sz: S.Sizes(k, C.span(z), E, h), +side: Aside(z, w, k, base, was, p0, p, n3, left, d, f0, n, rest, done, m), +st: S.Stock(k, C.span(z), E, h, g, l, a, left, d, S.W1{e}, f0, 1n, 0n), +rid: P.Rides(o1, v, P.R1{q}, S.W1{e}, low), +x: U32, +ex: {M.lead(q, s, M.one()) == x : U32}, got: Gone(z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, p, turn, n1, n3, ro, lowo, rest, done, a, x)) -> P.Fine(z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, m, G.settle(1n, G.one.go(G.leave(x, P.parts(z, ws, s, f3, al), B.Tick{fi, be, tt, w}, B.Lane{1n, Some{0n}, Game.East{}}, 0n, G.Work{P.cells(z, a, p, turn, ro, lowo, n1, n3), done, rest, 0n, False{}, False{}}), 0n, x, G.Work{P.cells(z, a, p, turn, ro, lowo, n1, n3), done, rest, 0n, False{}, False{}}))):
  match got:
    case Inl{its}:
      %Equal.sym(Maybe<&2, G.Work>, G.leave(x, P.parts(z, ws, s, f3, al), B.Tick{fi, be, tt, w}, B.Lane{1n, Some{0n}, Game.East{}}, 0n, G.Work{P.cells(z, a, p, turn, ro, lowo, n1, n3), done, rest, 0n, False{}, False{}}), Some{G.Work{P.cells(z, 1n+a, p, turn, ro, lowo, n1, n3), done, rest, 0n, False{}, False{}}}, its) : P.Fine(z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, m, G.settle(1n, G.one.go(_, 0n, x, G.Work{P.cells(z, a, p, turn, ro, lowo, n1, n3), done, rest, 0n, False{}, False{}})))
      in_done(z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, 1n+a, p, turn, n1, n3, left, d, f0, n, ro, lowo, rest, done, m, P.R0{}, M.one(), S.W0{}, {==}, S.stock_bare(k, C.span(z), E, h, g, l, 1n+a, left, d, f0, 1n, 0n, 0n, S.stock_give(k, C.span(z), E, h, g, l, a, left, d, S.W1{e}, f0, 1n, 0n, Unit{}, st)), Unit{}, side)
    case Inr{g1}:
      (its, why) = g1
      %Equal.sym(Maybe<&2, G.Work>, G.leave(x, P.parts(z, ws, s, f3, al), B.Tick{fi, be, tt, w}, B.Lane{1n, Some{0n}, Game.East{}}, 0n, G.Work{P.cells(z, a, p, turn, ro, lowo, n1, n3), done, rest, 0n, False{}, False{}}), None{}, its) : P.Fine(z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, m, G.settle(1n, G.one.go(_, 0n, x, G.Work{P.cells(z, a, p, turn, ro, lowo, n1, n3), done, rest, 0n, False{}, False{}})))
      +moved = {(%ex : P.Rides(o1, v, P.R1{_}, S.slide(S.W1{e}, h), _); rides_next(P.R1{q}, S.W1{e}, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, low, gear, rid)) : P.Rides(o1, v, P.R1{x}, S.slide(S.W1{e}, h), x)}
      in_kept(z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, a, p, turn, n1, n3, left, d, f0, n, ro, lowo, rest, done, m, P.R1{x}, x, S.W1{e}, gear, {==}, moved, side, stays(z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, a, left, d, S.W1{e}, f0, x, gear, sz, side_few(z, w, k, g, l, base, was, p0, p, n3, left, d, f0, n, rest, done, m, side),
        T.second(P.In(x), P.Near(o1, v, x, A.pred(e)), T.first(M.Both(P.In(x), P.Near(o1, v, x, A.pred(e))), P.Near(o1, v, x, A.pred(e)), moved)), why, st))

def one_turn(+z: C.Brew, +ws: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +p0: U32, +a: Nat, +p: U32, +turn: Nat, +n1: Nat, +n3: Nat, +left: Nat, +d: Nat, +f0: Nat, +n: Nat, +ro: P.Ride, +lowo: U32, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, +q: U32, +low: U32, +e: Nat, +gear: P.Gear(s, o1, gp, v, E, h), +sz: S.Sizes(k, C.span(z), E, h), +side: Aside(z, w, k, base, was, p0, p, n3, left, d, f0, n, rest, done, m), +st: S.Stock(k, C.span(z), E, h, g, l, a, left, d, S.W1{e}, f0, 1n, 0n), +rid: P.Rides(o1, v, P.R1{q}, S.W1{e}, low)) -> P.Fine(z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, m, G.settle(1n, G.move1(0n, M.lead(q, s, M.one()), P.parts(z, ws, s, f3, al), B.Tick{fi, be, tt, w}, B.Lane{1n, Some{0n}, Game.East{}}, G.Work{P.cells(z, a, p, turn, ro, lowo, n1, n3), done, rest, 0n, False{}, False{}}))):
  one_ends(z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, a, p, turn, n1, n3, left, d, f0, n, ro, lowo, rest, done, m, q, low, e, gear, sz, side, st, rid, M.lead(q, s, M.one()), {==}, gone(z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, p, turn, n1, n3, ro, lowo, rest, done, a, M.lead(q, s, M.one())))

def two_ends(+z: C.Brew, +ws: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +p0: U32, +a: Nat, +p: U32, +turn: Nat, +n1: Nat, +n3: Nat, +left: Nat, +d: Nat, +f0: Nat, +n: Nat, +ro: P.Ride, +lowo: U32, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, +q: U32, +y: U32, +low: U32, +e: Nat, +f: Nat, +gear: P.Gear(s, o1, gp, v, E, h), +sz: S.Sizes(k, C.span(z), E, h), +side: Aside(z, w, k, base, was, p0, p, n3, left, d, f0, n, rest, done, m), +st: S.Stock(k, C.span(z), E, h, g, l, a, left, d, S.W2{e, f}, f0, 1n, 0n), +rid: P.Rides(o1, v, P.R2{q, y}, S.W2{e, f}, low), +x: U32, +ex: {M.lead(q, s, M.one()) == x : U32}, got: Gone(z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, p, turn, n1, n3, ro, lowo, rest, done, a, x)) -> P.Fine(z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, m, G.settle(1n, G.two.go(G.leave(x, P.parts(z, ws, s, f3, al), B.Tick{fi, be, tt, w}, B.Lane{1n, Some{0n}, Game.East{}}, 0n, G.Work{P.cells(z, a, p, turn, ro, lowo, n1, n3), done, rest, 0n, False{}, False{}}), 0n, x, 0n, y, s, M.one(), P.parts(z, ws, s, f3, al), B.Tick{fi, be, tt, w}, B.Lane{1n, Some{0n}, Game.East{}}, G.Work{P.cells(z, a, p, turn, ro, lowo, n1, n3), done, rest, 0n, False{}, False{}}))):
  match got:
    case Inl{its}:
      %Equal.sym(Maybe<&2, G.Work>, G.leave(x, P.parts(z, ws, s, f3, al), B.Tick{fi, be, tt, w}, B.Lane{1n, Some{0n}, Game.East{}}, 0n, G.Work{P.cells(z, a, p, turn, ro, lowo, n1, n3), done, rest, 0n, False{}, False{}}), Some{G.Work{P.cells(z, 1n+a, p, turn, ro, lowo, n1, n3), done, rest, 0n, False{}, False{}}}, its) : P.Fine(z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, m, G.settle(1n, G.two.go(_, 0n, x, 0n, y, s, M.one(), P.parts(z, ws, s, f3, al), B.Tick{fi, be, tt, w}, B.Lane{1n, Some{0n}, Game.East{}}, G.Work{P.cells(z, a, p, turn, ro, lowo, n1, n3), done, rest, 0n, False{}, False{}})))
      one_turn(z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, 1n+a, p, turn, n1, n3, left, d, f0, n, ro, lowo, rest, done, m, y, low, f, gear, sz, side, S.stock_give(k, C.span(z), E, h, g, l, a, left, d, S.W2{e, f}, f0, 1n, 0n, Unit{}, st), drop2(o1, v, q, y, e, f, low, rid))
    case Inr{g1}:
      (its, why) = g1
      %Equal.sym(Maybe<&2, G.Work>, G.leave(x, P.parts(z, ws, s, f3, al), B.Tick{fi, be, tt, w}, B.Lane{1n, Some{0n}, Game.East{}}, 0n, G.Work{P.cells(z, a, p, turn, ro, lowo, n1, n3), done, rest, 0n, False{}, False{}}), None{}, its) : P.Fine(z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, m, G.settle(1n, G.two.go(_, 0n, x, 0n, y, s, M.one(), P.parts(z, ws, s, f3, al), B.Tick{fi, be, tt, w}, B.Lane{1n, Some{0n}, Game.East{}}, G.Work{P.cells(z, a, p, turn, ro, lowo, n1, n3), done, rest, 0n, False{}, False{}})))
      +y2 = {M.follow(y, x, s, M.one()) : U32}
      +moved = {(%ex : P.Rides(o1, v, P.R2{_, M.follow(y, _, s, M.one())}, S.slide(S.W2{e, f}, h), M.lower(_, M.follow(y, _, s, M.one()))); rides_next(P.R2{q, y}, S.W2{e, f}, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, low, gear, rid)) : P.Rides(o1, v, P.R2{x, y2}, S.slide(S.W2{e, f}, h), M.lower(x, y2))}
      in_kept(z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, a, p, turn, n1, n3, left, d, f0, n, ro, lowo, rest, done, m, P.R2{x, y2}, M.lower(x, y2), S.W2{e, f}, gear, {==}, moved, side, stays(z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, a, left, d, S.W2{e, f}, f0, x, gear, sz, side_few(z, w, k, g, l, base, was, p0, p, n3, left, d, f0, n, rest, done, m, side), first2(o1, v, x, y2, A.pred(e), S.moved(f, A.pred(e), h), M.lower(x, y2), moved), why, st))

def two_turn(+z: C.Brew, +ws: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +p0: U32, +a: Nat, +p: U32, +turn: Nat, +n1: Nat, +n3: Nat, +left: Nat, +d: Nat, +f0: Nat, +n: Nat, +ro: P.Ride, +lowo: U32, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, +q: U32, +y: U32, +low: U32, +e: Nat, +f: Nat, +gear: P.Gear(s, o1, gp, v, E, h), +sz: S.Sizes(k, C.span(z), E, h), +side: Aside(z, w, k, base, was, p0, p, n3, left, d, f0, n, rest, done, m), +st: S.Stock(k, C.span(z), E, h, g, l, a, left, d, S.W2{e, f}, f0, 1n, 0n), +rid: P.Rides(o1, v, P.R2{q, y}, S.W2{e, f}, low)) -> P.Fine(z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, m, G.settle(1n, G.move2(0n, M.lead(q, s, M.one()), 0n, y, s, M.one(), P.parts(z, ws, s, f3, al), B.Tick{fi, be, tt, w}, B.Lane{1n, Some{0n}, Game.East{}}, G.Work{P.cells(z, a, p, turn, ro, lowo, n1, n3), done, rest, 0n, False{}, False{}}))):
  two_ends(z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, a, p, turn, n1, n3, left, d, f0, n, ro, lowo, rest, done, m, q, y, low, e, f, gear, sz, side, st, rid, M.lead(q, s, M.one()), {==}, gone(z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, p, turn, n1, n3, ro, lowo, rest, done, a, M.lead(q, s, M.one())))

def three_ends(+z: C.Brew, +ws: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +p0: U32, +a: Nat, +p: U32, +turn: Nat, +n1: Nat, +n3: Nat, +left: Nat, +d: Nat, +f0: Nat, +n: Nat, +ro: P.Ride, +lowo: U32, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, +q: U32, +y: U32, +b: U32, +low: U32, +e: Nat, +f: Nat, +i: Nat, +gear: P.Gear(s, o1, gp, v, E, h), +sz: S.Sizes(k, C.span(z), E, h), +side: Aside(z, w, k, base, was, p0, p, n3, left, d, f0, n, rest, done, m), +st: S.Stock(k, C.span(z), E, h, g, l, a, left, d, S.W3{e, f, i}, f0, 1n, 0n), +rid: P.Rides(o1, v, P.R3{q, y, b}, S.W3{e, f, i}, low), +x: U32, +ex: {M.lead(q, s, M.one()) == x : U32}, got: Gone(z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, p, turn, n1, n3, ro, lowo, rest, done, a, x)) -> P.Fine(z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, m, G.settle(1n, G.three.go(G.leave(x, P.parts(z, ws, s, f3, al), B.Tick{fi, be, tt, w}, B.Lane{1n, Some{0n}, Game.East{}}, 0n, G.Work{P.cells(z, a, p, turn, ro, lowo, n1, n3), done, rest, 0n, False{}, False{}}), 0n, x, 0n, y, 0n, b, s, M.one(), P.parts(z, ws, s, f3, al), B.Tick{fi, be, tt, w}, B.Lane{1n, Some{0n}, Game.East{}}, G.Work{P.cells(z, a, p, turn, ro, lowo, n1, n3), done, rest, 0n, False{}, False{}}))):
  match got:
    case Inl{its}:
      %Equal.sym(Maybe<&2, G.Work>, G.leave(x, P.parts(z, ws, s, f3, al), B.Tick{fi, be, tt, w}, B.Lane{1n, Some{0n}, Game.East{}}, 0n, G.Work{P.cells(z, a, p, turn, ro, lowo, n1, n3), done, rest, 0n, False{}, False{}}), Some{G.Work{P.cells(z, 1n+a, p, turn, ro, lowo, n1, n3), done, rest, 0n, False{}, False{}}}, its) : P.Fine(z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, m, G.settle(1n, G.three.go(_, 0n, x, 0n, y, 0n, b, s, M.one(), P.parts(z, ws, s, f3, al), B.Tick{fi, be, tt, w}, B.Lane{1n, Some{0n}, Game.East{}}, G.Work{P.cells(z, a, p, turn, ro, lowo, n1, n3), done, rest, 0n, False{}, False{}})))
      two_turn(z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, 1n+a, p, turn, n1, n3, left, d, f0, n, ro, lowo, rest, done, m, y, b, low, f, i, gear, sz, side, S.stock_give(k, C.span(z), E, h, g, l, a, left, d, S.W3{e, f, i}, f0, 1n, 0n, Unit{}, st), drop3(o1, v, q, y, b, e, f, i, low, rid))
    case Inr{g1}:
      (its, why) = g1
      %Equal.sym(Maybe<&2, G.Work>, G.leave(x, P.parts(z, ws, s, f3, al), B.Tick{fi, be, tt, w}, B.Lane{1n, Some{0n}, Game.East{}}, 0n, G.Work{P.cells(z, a, p, turn, ro, lowo, n1, n3), done, rest, 0n, False{}, False{}}), None{}, its) : P.Fine(z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, m, G.settle(1n, G.three.go(_, 0n, x, 0n, y, 0n, b, s, M.one(), P.parts(z, ws, s, f3, al), B.Tick{fi, be, tt, w}, B.Lane{1n, Some{0n}, Game.East{}}, G.Work{P.cells(z, a, p, turn, ro, lowo, n1, n3), done, rest, 0n, False{}, False{}})))
      +y2 = {M.follow(y, x, s, M.one()) : U32}
      +b2 = {M.follow(b, y2, s, M.one()) : U32}
      +moved = {(%ex : P.Rides(o1, v, P.R3{_, M.follow(y, _, s, M.one()), M.follow(b, M.follow(y, _, s, M.one()), s, M.one())}, S.slide(S.W3{e, f, i}, h), M.lower(M.lower(_, M.follow(y, _, s, M.one())), M.follow(b, M.follow(y, _, s, M.one()), s, M.one())));
        rides_next(P.R3{q, y, b}, S.W3{e, f, i}, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, low, gear, rid)) : P.Rides(o1, v, P.R3{x, y2, b2}, S.slide(S.W3{e, f, i}, h), M.lower(M.lower(x, y2), b2))}
      in_kept(z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, a, p, turn, n1, n3, left, d, f0, n, ro, lowo, rest, done, m, P.R3{x, y2, b2}, M.lower(M.lower(x, y2), b2), S.W3{e, f, i}, gear, {==}, moved, side, stays(z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, a, left, d, S.W3{e, f, i}, f0, x, gear, sz, side_few(z, w, k, g, l, base, was, p0, p, n3, left, d, f0, n, rest, done, m, side), first3(o1, v, x, y2, b2, A.pred(e), S.moved(f, A.pred(e), h), S.moved(i, S.moved(f, A.pred(e), h), h), M.lower(M.lower(x, y2), b2), moved), why, st))

def three_turn(+z: C.Brew, +ws: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +p0: U32, +a: Nat, +p: U32, +turn: Nat, +n1: Nat, +n3: Nat, +left: Nat, +d: Nat, +f0: Nat, +n: Nat, +ro: P.Ride, +lowo: U32, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, +q: U32, +y: U32, +b: U32, +low: U32, +e: Nat, +f: Nat, +i: Nat, +gear: P.Gear(s, o1, gp, v, E, h), +sz: S.Sizes(k, C.span(z), E, h), +side: Aside(z, w, k, base, was, p0, p, n3, left, d, f0, n, rest, done, m), +st: S.Stock(k, C.span(z), E, h, g, l, a, left, d, S.W3{e, f, i}, f0, 1n, 0n), +rid: P.Rides(o1, v, P.R3{q, y, b}, S.W3{e, f, i}, low)) -> P.Fine(z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, m, G.settle(1n, G.move3(0n, M.lead(q, s, M.one()), 0n, y, 0n, b, s, M.one(), P.parts(z, ws, s, f3, al), B.Tick{fi, be, tt, w}, B.Lane{1n, Some{0n}, Game.East{}}, G.Work{P.cells(z, a, p, turn, ro, lowo, n1, n3), done, rest, 0n, False{}, False{}}))):
  three_ends(z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, a, p, turn, n1, n3, left, d, f0, n, ro, lowo, rest, done, m, q, y, b, low, e, f, i, gear, sz, side, st, rid, M.lead(q, s, M.one()), {==}, gone(z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, p, turn, n1, n3, ro, lowo, rest, done, a, M.lead(q, s, M.one())))

# ---- The belt's turn ----

def ones_yes(+n: Nat, c: Bool, +e: {Nat.is_eq(n, 60n) == c : Bool}) -> {O.rests(n) == M.ones(c) : Nat}:
  %e : {O.rests(n) == M.ones(_) : Nat}
  {==}

def dozed(+n: Nat) -> Nat:
  M.doze(Nat.is_lt(n, 60n), n)

def dry_nod(c: Bool, +new: Nat, +z: C.Brew, +ws: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +ec: {Nat.is_eq(new, 60n) == c : Bool}, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +p0: U32, +a: Nat, +p: U32, +turn: Nat, +n1: Nat, +n3: Nat, +left: Nat, +d: Nat, +f0: Nat, +n: Nat, +low: U32, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, +three: U.Three(1n <> rest, done, n1, n3, f0, 1n), +st: S.Stock(k, C.span(z), E, h, g, l, a, left, d, S.W0{}, f0, 0n, 0n),
  +made: M.Both(M.Both(P.Owes(z, k, base, left, d, n), C.Wound(z, left, p)), P.Did(f0, z, p0, p, was, n)), +cool: P.Cool(w, k, d), +few: T.Le(Nat.add(M.len(rest), f0), m)) -> P.Fine(z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, m, G.requeue(c, G.Belt{G.Empty{}, M.one(), new}, 1n, G.Work{P.cells(z, a, p, turn, P.R0{}, low, n1, n3), done, rest, 0n, False{}, False{}})):
  match c:
    case True{}:
      (P.St{a, p, turn, P.R0{}, low, new, n3}, (P.Gh{left, d, S.W0{}, f0, 0n, n}, (M.swap(rest), (done, ({==}, ((T.second({1n == 1n : Nat}, U.Three(M.swap(rest), done, new, n3, f0, 0n), U.three_slept1(rest, done, n1, n3, f0, 1n, new, ones_yes(new, True{}, ec), three)),
        (st, (made, (Unit{}, cool)))), P.swap_few(rest, f0, m, few)))))))
    case False{}:
      (P.St{a, p, turn, P.R0{}, low, new, n3}, (P.Gh{left, d, S.W0{}, f0, 0n, n}, (rest, (1n <> done, ({==}, ((T.second({1n == 1n : Nat}, U.Three(rest, 1n <> done, new, n3, f0, 0n), U.three_had1(rest, done, n1, n3, f0, 1n, new, ones_yes(new, False{}, ec), three)),
        (st, (made, (Unit{}, cool)))), few))))))

def belt_turn(r: P.Ride, row: S.Row, +z: C.Brew, +ws: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +p0: U32, +a: Nat, +p: U32, +turn: Nat, +n1: Nat, +n3: Nat, +left: Nat, +d: Nat, +f0: Nat, +n: Nat, +low: U32, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, +gear: P.Gear(s, o1, gp, v, E, h), +sz: S.Sizes(k, C.span(z), E, h), +three: U.Three(1n <> rest, done, P.nap1(r, n1), n3, f0, 1n), +st: S.Stock(k, C.span(z), E, h, g, l, a, left, d, row, f0, 1n, 0n), +made: M.Both(M.Both(P.Owes(z, k, base, left, d, n), C.Wound(z, left, p)), P.Did(f0, z, p0, p, was, n)), +cool: P.Cool(w, k, d), +f: T.Le(f0, 1n), +few: T.Le(Nat.add(M.len(rest), f0), m), +rid: P.Rides(o1, v, r, row, low)) -> P.Fine(z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, m, G.visit(Some{P.belt1(r, low, n1)}, Some{G.Track{s, False{}, Game.East{}, Some{0n}, False{}}}, P.parts(z, ws, s, f3, al), B.Tick{fi, be, tt, w}, 1n, G.Work{P.cells(z, a, p, turn, r, low, n1, n3), done, rest, 0n, False{}, False{}})):
  match r row:
    case P.R0{} S.W0{}:
      dry_nod(Nat.is_eq(dozed(n1), 60n), dozed(n1), z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, {==}, g, l, base, was, p0, a, p, turn, n1, n3, left, d, f0, n, low, rest, done, m, three, S.stock_bare(k, C.span(z), E, h, g, l, a, left, d, f0, 1n, 0n, 0n, st), made, cool, few)
    case P.R1{+x} S.W1{+e}:
      one_turn(z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, a, p, turn, n1, n3, left, d, f0, n, P.R1{x}, low, rest, done, m, x, low, e, gear, sz, (T.second({1n == 1n : Nat}, U.Three(rest, 1n <> done, 0n, n3, f0, 0n), U.three_had1(rest, done, 0n, n3, f0, 1n, 0n, {==}, three)), (made, (cool, (f, few)))), st, rid)
    case P.R2{+x, +y} S.W2{+e, +i}:
      two_turn(z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, a, p, turn, n1, n3, left, d, f0, n, P.R2{x, y}, low, rest, done, m, x, y, low, e, i, gear, sz, (T.second({1n == 1n : Nat}, U.Three(rest, 1n <> done, 0n, n3, f0, 0n), U.three_had1(rest, done, 0n, n3, f0, 1n, 0n, {==}, three)), (made, (cool, (f, few)))), st, rid)
    case P.R3{+x, +y, +b} S.W3{+e, +i, +j}:
      three_turn(z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, a, p, turn, n1, n3, left, d, f0, n, P.R3{x, y, b}, low, rest, done, m, x, y, b, low, e, i, j, gear, sz, (T.second({1n == 1n : Nat}, U.Three(rest, 1n <> done, 0n, n3, f0, 0n), U.three_had1(rest, done, 0n, n3, f0, 1n, 0n, {==}, three)), (made, (cool, (f, few)))), st, rid)
    case P.R0{} S.W1{e}:
      Empty.absurd(P.Fine(z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, m, G.visit(Some{P.belt1(P.R0{}, low, n1)}, Some{G.Track{s, False{}, Game.East{}, Some{0n}, False{}}}, P.parts(z, ws, s, f3, al), B.Tick{fi, be, tt, w}, 1n, G.Work{P.cells(z, a, p, turn, P.R0{}, low, n1, n3), done, rest, 0n, False{}, False{}})), rid)
    case P.R0{} S.W2{e, i}:
      Empty.absurd(P.Fine(z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, m, G.visit(Some{P.belt1(P.R0{}, low, n1)}, Some{G.Track{s, False{}, Game.East{}, Some{0n}, False{}}}, P.parts(z, ws, s, f3, al), B.Tick{fi, be, tt, w}, 1n, G.Work{P.cells(z, a, p, turn, P.R0{}, low, n1, n3), done, rest, 0n, False{}, False{}})), rid)
    case P.R0{} S.W3{e, i, j}:
      Empty.absurd(P.Fine(z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, m, G.visit(Some{P.belt1(P.R0{}, low, n1)}, Some{G.Track{s, False{}, Game.East{}, Some{0n}, False{}}}, P.parts(z, ws, s, f3, al), B.Tick{fi, be, tt, w}, 1n, G.Work{P.cells(z, a, p, turn, P.R0{}, low, n1, n3), done, rest, 0n, False{}, False{}})), rid)
    case P.R1{x} S.W0{}:
      Empty.absurd(P.Fine(z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, m, G.visit(Some{P.belt1(P.R1{x}, low, n1)}, Some{G.Track{s, False{}, Game.East{}, Some{0n}, False{}}}, P.parts(z, ws, s, f3, al), B.Tick{fi, be, tt, w}, 1n, G.Work{P.cells(z, a, p, turn, P.R1{x}, low, n1, n3), done, rest, 0n, False{}, False{}})), rid)
    case P.R1{x} S.W2{e, i}:
      Empty.absurd(P.Fine(z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, m, G.visit(Some{P.belt1(P.R1{x}, low, n1)}, Some{G.Track{s, False{}, Game.East{}, Some{0n}, False{}}}, P.parts(z, ws, s, f3, al), B.Tick{fi, be, tt, w}, 1n, G.Work{P.cells(z, a, p, turn, P.R1{x}, low, n1, n3), done, rest, 0n, False{}, False{}})), rid)
    case P.R1{x} S.W3{e, i, j}:
      Empty.absurd(P.Fine(z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, m, G.visit(Some{P.belt1(P.R1{x}, low, n1)}, Some{G.Track{s, False{}, Game.East{}, Some{0n}, False{}}}, P.parts(z, ws, s, f3, al), B.Tick{fi, be, tt, w}, 1n, G.Work{P.cells(z, a, p, turn, P.R1{x}, low, n1, n3), done, rest, 0n, False{}, False{}})), rid)
    case P.R2{x, y} S.W0{}:
      Empty.absurd(P.Fine(z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, m, G.visit(Some{P.belt1(P.R2{x, y}, low, n1)}, Some{G.Track{s, False{}, Game.East{}, Some{0n}, False{}}}, P.parts(z, ws, s, f3, al), B.Tick{fi, be, tt, w}, 1n, G.Work{P.cells(z, a, p, turn, P.R2{x, y}, low, n1, n3), done, rest, 0n, False{}, False{}})), rid)
    case P.R2{x, y} S.W1{e}:
      Empty.absurd(P.Fine(z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, m, G.visit(Some{P.belt1(P.R2{x, y}, low, n1)}, Some{G.Track{s, False{}, Game.East{}, Some{0n}, False{}}}, P.parts(z, ws, s, f3, al), B.Tick{fi, be, tt, w}, 1n, G.Work{P.cells(z, a, p, turn, P.R2{x, y}, low, n1, n3), done, rest, 0n, False{}, False{}})), rid)
    case P.R2{x, y} S.W3{e, i, j}:
      Empty.absurd(P.Fine(z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, m, G.visit(Some{P.belt1(P.R2{x, y}, low, n1)}, Some{G.Track{s, False{}, Game.East{}, Some{0n}, False{}}}, P.parts(z, ws, s, f3, al), B.Tick{fi, be, tt, w}, 1n, G.Work{P.cells(z, a, p, turn, P.R2{x, y}, low, n1, n3), done, rest, 0n, False{}, False{}})), rid)
    case P.R3{x, y, b} S.W0{}:
      Empty.absurd(P.Fine(z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, m, G.visit(Some{P.belt1(P.R3{x, y, b}, low, n1)}, Some{G.Track{s, False{}, Game.East{}, Some{0n}, False{}}}, P.parts(z, ws, s, f3, al), B.Tick{fi, be, tt, w}, 1n, G.Work{P.cells(z, a, p, turn, P.R3{x, y, b}, low, n1, n3), done, rest, 0n, False{}, False{}})), rid)
    case P.R3{x, y, b} S.W1{e}:
      Empty.absurd(P.Fine(z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, m, G.visit(Some{P.belt1(P.R3{x, y, b}, low, n1)}, Some{G.Track{s, False{}, Game.East{}, Some{0n}, False{}}}, P.parts(z, ws, s, f3, al), B.Tick{fi, be, tt, w}, 1n, G.Work{P.cells(z, a, p, turn, P.R3{x, y, b}, low, n1, n3), done, rest, 0n, False{}, False{}})), rid)
    case P.R3{x, y, b} S.W2{e, i}:
      Empty.absurd(P.Fine(z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, l, base, was, p0, m, G.visit(Some{P.belt1(P.R3{x, y, b}, low, n1)}, Some{G.Track{s, False{}, Game.East{}, Some{0n}, False{}}}, P.parts(z, ws, s, f3, al), B.Tick{fi, be, tt, w}, 1n, G.Work{P.cells(z, a, p, turn, P.R3{x, y, b}, low, n1, n3), done, rest, 0n, False{}, False{}})), rid)
