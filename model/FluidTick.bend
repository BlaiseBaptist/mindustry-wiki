import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as D
import ./FluidClock.bend as C
import ./FluidFeed.bend as Fd
import ./FluidLoop.bend as Lo
import ./FluidOne.bend as P
import ./FluidSums.bend as S
import ./FluidTurns.bend as U
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Law.bend as L
import ./Machine.bend as M
import ./PressOrder.bend as O
import ./Rate.bend as R
import ./Timing.bend as T

# A whole tick of the print of FluidOne.
# Written by explore/fluids/proof/pre.py from tick.src.

# ---- At most five wait ----

def Capped(+lv: Nat) -> Type:
  &lv2:Nat -> {Nat.min(lv, 5n) == lv2 : Nat} & (({lv == lv2 : Nat} & {Nat.is_le(5n, lv2) == False{} : Bool}) | (&q:Nat -> {lv == 5n+q : Nat} & {lv2 == 5n : Nat}))

def cap_five(q: Nat) -> {Nat.min(5n+q, 5n) == 5n : Nat}:
  match q:
    case 0n:
      {==}
    case 1n+x:
      {==}

def cap_at(lv: Nat) -> Capped(lv):
  match lv:
    case 0n:
      (0n, ({==}, Inl{({==}, {==})}))
    case 1n:
      (1n, ({==}, Inl{({==}, {==})}))
    case 2n:
      (2n, ({==}, Inl{({==}, {==})}))
    case 3n:
      (3n, ({==}, Inl{({==}, {==})}))
    case 4n:
      (4n, ({==}, Inl{({==}, {==})}))
    case 5n++q:
      (5n, (cap_five(q), Inr{(q, ({==}, {==}))}))

# What the supply still owes: nothing to a full inlet.
def kept(full: Bool, +g: Nat) -> Nat:
  match full:
    case True{}:
      0n
    case False{}:
      g

def fit_stock(+k: Nat, +c: Nat, +E: Nat, +h: Nat, +g: Nat, +lv: Nat, +lv2: Nat, +a: Nat, +left: Nat, +d: Nat, +row: S.Row, st: S.Stock(k, c, E, h, g, lv, a, left, d, row, 1n, 1n, 0n),
  or: ({lv == lv2 : Nat} & {Nat.is_le(5n, lv2) == False{} : Bool}) | (&q:Nat -> {lv == 5n+q : Nat} & {lv2 == 5n : Nat})) -> S.Stock(k, c, E, h, kept(Nat.is_le(5n, lv2), g), lv2, a, left, d, row, 1n, 1n, 0n):
  match or:
    case Inl{both}:
      (same, no) = both
      %Equal.sym(Bool, Nat.is_le(5n, lv2), False{}, no) : S.Stock(k, c, E, h, kept(_, g), lv2, a, left, d, row, 1n, 1n, 0n)
      (%same : S.Stock(k, c, E, h, g, _, a, left, d, row, 1n, 1n, 0n)
        st)
    case Inr{more}:
      (+q, both) = more
      (big, five) = both
      %Equal.sym(Nat, lv2, 5n, five) : S.Stock(k, c, E, h, kept(Nat.is_le(5n, _), g), _, a, left, d, row, 1n, 1n, 0n)
      S.stock_full(k, c, E, h, g, q, a, left, d, row, 1n, 1n, (%big : S.Stock(k, c, E, h, g, _, a, left, d, row, 1n, 1n, 0n); st))

# ---- Whoever is awake has its turn ----

def awake_one(+i: Nat, +todo: +List<Nat>, +f: Nat, x: U.Turn(i, todo, Nil{}, 0n, f)) -> {f == 1n : Nat}:
  (a, b) = x
  %b : {_ == 1n : Nat}
  %A.add_zero(L.count(todo, i)) : {_ == 1n : Nat}
  a

# The belt in: awake, or empty.
def belt_flag(r: P.Ride, row: S.Row, +k: Nat, +c: Nat, +E: Nat, +h: Nat, +g: Nat, +l: Nat, +a: Nat, +left: Nat, +d: Nat, +n1: Nat, +todo: +List<Nat>, +f0: Nat, +f1: Nat, +o1: U32, +v: Nat, +low: U32, turn: U.Turn(1n, todo, Nil{}, P.nap1(r, n1), f1),
  rid: P.Rides(o1, v, r, row, low), st: S.Stock(k, c, E, h, g, l, a, left, d, row, f0, 1n, 0n)) -> S.Stock(k, c, E, h, g, l, a, left, d, row, f0, f1, 0n):
  match r row:
    case P.R0{} S.W0{}:
      S.stock_bare(k, c, E, h, g, l, a, left, d, f0, 1n, f1, 0n, st)
    case P.R1{x} S.W1{e}:
      (%Equal.sym(Nat, f1, 1n, awake_one(1n, todo, f1, turn)) : S.Stock(k, c, E, h, g, l, a, left, d, S.W1{e}, f0, _, 0n); st)
    case P.R2{x, y} S.W2{e, i}:
      (%Equal.sym(Nat, f1, 1n, awake_one(1n, todo, f1, turn)) : S.Stock(k, c, E, h, g, l, a, left, d, S.W2{e, i}, f0, _, 0n); st)
    case P.R3{x, y, b} S.W3{e, i, j}:
      (%Equal.sym(Nat, f1, 1n, awake_one(1n, todo, f1, turn)) : S.Stock(k, c, E, h, g, l, a, left, d, S.W3{e, i, j}, f0, _, 0n); st)
    case P.R0{} S.W1{e}:
      Empty.absurd(S.Stock(k, c, E, h, g, l, a, left, d, S.W1{e}, f0, f1, 0n), rid)
    case P.R0{} S.W2{e, i}:
      Empty.absurd(S.Stock(k, c, E, h, g, l, a, left, d, S.W2{e, i}, f0, f1, 0n), rid)
    case P.R0{} S.W3{e, i, j}:
      Empty.absurd(S.Stock(k, c, E, h, g, l, a, left, d, S.W3{e, i, j}, f0, f1, 0n), rid)
    case P.R1{x} S.W0{}:
      Empty.absurd(S.Stock(k, c, E, h, g, l, a, left, d, S.W0{}, f0, f1, 0n), rid)
    case P.R1{x} S.W2{e, i}:
      Empty.absurd(S.Stock(k, c, E, h, g, l, a, left, d, S.W2{e, i}, f0, f1, 0n), rid)
    case P.R1{x} S.W3{e, i, j}:
      Empty.absurd(S.Stock(k, c, E, h, g, l, a, left, d, S.W3{e, i, j}, f0, f1, 0n), rid)
    case P.R2{x, y} S.W0{}:
      Empty.absurd(S.Stock(k, c, E, h, g, l, a, left, d, S.W0{}, f0, f1, 0n), rid)
    case P.R2{x, y} S.W1{e}:
      Empty.absurd(S.Stock(k, c, E, h, g, l, a, left, d, S.W1{e}, f0, f1, 0n), rid)
    case P.R2{x, y} S.W3{e, i, j}:
      Empty.absurd(S.Stock(k, c, E, h, g, l, a, left, d, S.W3{e, i, j}, f0, f1, 0n), rid)
    case P.R3{x, y, b} S.W0{}:
      Empty.absurd(S.Stock(k, c, E, h, g, l, a, left, d, S.W0{}, f0, f1, 0n), rid)
    case P.R3{x, y, b} S.W1{e}:
      Empty.absurd(S.Stock(k, c, E, h, g, l, a, left, d, S.W1{e}, f0, f1, 0n), rid)
    case P.R3{x, y, b} S.W2{e, i}:
      Empty.absurd(S.Stock(k, c, E, h, g, l, a, left, d, S.W2{e, i}, f0, f1, 0n), rid)

# ---- From the evening to the next evening ----

def state_of(+z: C.Brew, x: P.St, +done: +List<Nat>, +lv: Nat, +now: Nat) -> G.State:
  match x:
    case P.St{+a, +p, +turn, +r, +low, +n1, +n3}:
      G.State{P.cells(z, a, p, turn, r, low, n1, n3), List.reverse.go(&2, Nat, done, Nil{}), [lv], now, True{}, False{}}

def progress(x: P.St) -> U32:
  match x:
    case P.St{a, p, turn, r, low, n1, n3}:
      p

# What was done by then.
def did(y: P.Gh) -> Nat:
  match y:
    case P.Gh{left, d, row, f0, f1, n}:
      n

# g: what is owed, unless the inlet is full. r: how the tick ended.
def Evening(+z: C.Brew, +w: Bool, +o1: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +g: Nat, +base: Nat, +was: Nat, +p0: U32, +now: Nat, +r: G.After) -> Type:
  &lv:Nat -> &x:P.St -> &y:P.Gh -> &done:+List<Nat> -> {r == G.After{state_of(z, x, done, lv, now), 0n} : G.After} & P.Good(z, w, o1, v, k, E, h, kept(Nat.is_le(5n, lv), g), lv, base, was, p0, x, y, Nil{}, done)

def closed(x: P.St, y: P.Gh, +done: +List<Nat>, +lv: Nat, +z: C.Brew, +w: Bool, +o1: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +g: Nat, +base: Nat, +was: Nat, +p0: U32, +now: Nat, good: P.Good(z, w, o1, v, k, E, h, kept(Nat.is_le(5n, lv), g), lv, base, was, p0, x, y, Nil{}, done)) ->
    Evening(z, w, o1, v, k, E, h, g, base, was, p0, now, G.close(G.Pour{[lv], P.work(z, x, Nil{}, done)}, now, False{})):
  match x y:
    case P.St{+a, +p, +turn, +r, +low, +n1, +n3} P.Gh{+left, +d, +row, +f0, +f1, +n}:
      (lv, (P.St{a, p, turn, r, low, n1, n3}, (P.Gh{left, d, row, f0, f1, n}, (done, ({==}, good)))))

def after_turns(+z: C.Brew, +ws: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +g: Nat, +lv: Nat, +base: Nat, +was: Nat, +p0: U32, +now: Nat, +j: G.Work, ended: Lo.Ended(z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, kept(Nat.is_le(5n, lv), g), lv, base, was, p0, j)) -> Evening(z, w, o1, v, k, E, h, g, base, was, p0, now, G.close(G.Pour{[lv], j}, now, False{})):
  (+x, more1) = ended
  (+y, more2) = more1
  (+done, more3) = more2
  (its, good) = more3
  %Equal.sym(G.Work, j, P.work(z, x, Nil{}, done), its) : Evening(z, w, o1, v, k, E, h, g, base, was, p0, now, G.close(G.Pour{[lv], _}, now, False{}))
  closed(x, y, done, lv, z, w, o1, v, k, E, h, g, base, was, p0, now, good)

def fuel_sum(+x: Nat, +f: Nat, +o: T.Le(x, 3n), +its: {f == 1n : Nat}) -> T.Le(Nat.add(x, f), 16n):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{16n}}, [T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{1n}, T.K{1n}}], [x, f], (o, (A.le_of_eq(f, 1n, its), Unit{})), {==})

def first_turn(+todo: +List<Nat>, +n1: Nat, +n3: Nat, +f0: Nat, +f1: Nat, x: U.Three(todo, Nil{}, n1, n3, f0, f1)) -> {f0 == 1n : Nat}:
  (h0, more) = x
  awake_one(0n, todo, f0, h0)

def second_turn(+todo: +List<Nat>, +n1: Nat, +n3: Nat, +f0: Nat, +f1: Nat, x: U.Three(todo, Nil{}, n1, n3, f0, f1)) -> U.Turn(1n, todo, Nil{}, n1, f1):
  (h0, (h1, more)) = x
  h1


def after_fit(+z: C.Brew, +ws: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +g: Nat, +base: Nat, +was: Nat, +p0: U32, +now: Nat, +a: Nat, +p: U32, +turn: Nat, +n3: Nat, +left: Nat, +d: Nat, +f0: Nat, +n: Nat, +lv2: Nat, +row: S.Row, +r: P.Ride, +low: U32, +n1: Nat, +todo: +List<Nat>, +f1: Nat, +gear: P.Gear(s, o1, gp, v, E, h), +sz: S.Sizes(k, C.span(z), E, h), +three: U.Three(todo, Nil{}, P.nap1(r, n1), n3, f0, f1), +rid: P.Rides(o1, v, r, row, low), st: S.Stock(k, C.span(z), E, h, kept(Nat.is_le(5n, lv2), g), lv2, a, left, d, row, 1n, 1n, 0n), made: M.Both(M.Both(P.Owes(z, k, base, left, d, n), C.Wound(z, left, p)), P.Did(1n, z, p0, p, was, n)), cool: P.Cool(w, k, d)) ->
    Evening(z, w, o1, v, k, E, h, g, base, was, p0, now, G.close(G.Pour{[lv2], G.run(16n, P.parts(z, ws, s, f3, al), B.Tick{fi, be, tt, w}, G.Work{P.cells(z, a, p, turn, r, low, n1, n3), Nil{}, todo, 0n, False{}, False{}})}, now, False{})):
  +is0 = {first_turn(todo, P.nap1(r, n1), n3, f0, f1, three) : {f0 == 1n : Nat}}
  +g2 = {kept(Nat.is_le(5n, lv2), g) : Nat}
  after_turns(z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, lv2, base, was, p0, now, G.run(16n, P.parts(z, ws, s, f3, al), B.Tick{fi, be, tt, w}, G.Work{P.cells(z, a, p, turn, r, low, n1, n3), Nil{}, todo, 0n, False{}, False{}}),
    Lo.loop(16n, todo, P.St{a, p, turn, r, low, n1, n3}, P.Gh{left, d, row, f0, f1, n}, z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g2, lv2, base, was, p0, Nil{}, gear, sz,
      (three, (belt_flag(r, row, k, C.span(z), E, h, g2, lv2, a, left, d, n1, todo, f0, f1, o1, v, low, second_turn(todo, P.nap1(r, n1), n3, f0, f1, three), rid,
          (%Equal.sym(Nat, f0, 1n, is0) : S.Stock(k, C.span(z), E, h, g2, lv2, a, left, d, row, _, 1n, 0n); st)),
        ((%Equal.sym(Nat, f0, 1n, is0) : M.Both(M.Both(P.Owes(z, k, base, left, d, n), C.Wound(z, left, p)), P.Did(_, z, p0, p, was, n)); made), (rid, cool)))),
      fuel_sum(M.len(todo), f0, U.three_len(todo, Nil{}, P.nap1(r, n1), n3, f0, f1, three), is0)))

def after_cap(+z: C.Brew, +ws: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +g: Nat, +base: Nat, +was: Nat, +p0: U32, +now: Nat, +a: Nat, +p: U32, +turn: Nat, +n3: Nat, +left: Nat, +d: Nat, +f0: Nat, +n: Nat, +lv: Nat, +row: S.Row, +r: P.Ride, +low: U32, +n1: Nat, +todo: +List<Nat>, +f1: Nat, +gear: P.Gear(s, o1, gp, v, E, h), +sz: S.Sizes(k, C.span(z), E, h), +three: U.Three(todo, Nil{}, P.nap1(r, n1), n3, f0, f1), +rid: P.Rides(o1, v, r, row, low), st: S.Stock(k, C.span(z), E, h, g, lv, a, left, d, row, 1n, 1n, 0n), made: M.Both(M.Both(P.Owes(z, k, base, left, d, n), C.Wound(z, left, p)), P.Did(1n, z, p0, p, was, n)), cool: P.Cool(w, k, d), fit: Capped(lv)) ->
    Evening(z, w, o1, v, k, E, h, g, base, was, p0, now, G.close(G.Pour{[Nat.min(lv, 5n)], G.run(16n, P.parts(z, ws, s, f3, al), B.Tick{fi, be, tt, w}, G.Work{P.cells(z, a, p, turn, r, low, n1, n3), Nil{}, todo, 0n, False{}, False{}})}, now, False{})):
  (+lv2, both) = fit
  (its, or) = both
  %Equal.sym(Nat, Nat.min(lv, 5n), lv2, its) : Evening(z, w, o1, v, k, E, h, g, base, was, p0, now, G.close(G.Pour{[_], G.run(16n, P.parts(z, ws, s, f3, al), B.Tick{fi, be, tt, w}, G.Work{P.cells(z, a, p, turn, r, low, n1, n3), Nil{}, todo, 0n, False{}, False{}})}, now, False{}))
  after_fit(z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, base, was, p0, now, a, p, turn, n3, left, d, f0, n, lv2, row, r, low, n1, todo, f1, gear, sz, three, rid, fit_stock(k, C.span(z), E, h, g, lv, lv2, a, left, d, row, st, or), made, cool)

def after_feed(+z: C.Brew, +ws: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool, +w: Bool, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +E: Nat, +h: Nat, +g: Nat, +base: Nat, +was: Nat, +p0: U32, +now: Nat, +a: Nat, +p: U32, +turn: Nat, +n3: Nat, +left: Nat, +d: Nat, +f0: Nat, +n: Nat, +r0: P.Ride, +w0: U32, +m0: Nat, +todo0: +List<Nat>, +f: G.Fill, +gear: P.Gear(s, o1, gp, v, E, h), +sz: S.Sizes(k, C.span(z), E, h), made: M.Both(M.Both(P.Owes(z, k, base, left, d, n), C.Wound(z, left, p)), P.Did(1n, z, p0, p, was, n)), cool: P.Cool(w, k, d),
  poured: Fd.Poured(z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, a, p, turn, n3, left, d, f0, g, f)) -> Evening(z, w, o1, v, k, E, h, g, base, was, p0, now, G.close(G.ran(P.parts(z, ws, s, f3, al), B.Tick{fi, be, tt, w}, G.absorb(G.capped(1n, f), G.Pour{Nil{}, G.Work{P.cells(z, a, p, turn, r0, w0, m0, n3), Nil{}, todo0, 0n, False{}, False{}}})), now, False{})):
  (+lv, q1) = poured
  (+ct, q2) = q1
  (+r, q3) = q2
  (+row, q4) = q3
  (+low, q5) = q4
  (+n1, q6) = q5
  (+todo, q7) = q6
  (+f1, q8) = q7
  (its, both) = q8
  (three, (st, (rid, wt))) = both
  %Equal.sym(G.Fill, f, G.Fill{lv, ct, G.Work{P.cells(z, a, p, turn, r, low, n1, n3), Nil{}, todo, 0n, False{}, False{}}}, its) : Evening(z, w, o1, v, k, E, h, g, base, was, p0, now, G.close(G.ran(P.parts(z, ws, s, f3, al), B.Tick{fi, be, tt, w}, G.absorb(G.capped(1n, _), G.Pour{Nil{}, G.Work{P.cells(z, a, p, turn, r0, w0, m0, n3), Nil{}, todo0, 0n, False{}, False{}}})), now, False{}))
  after_cap(z, ws, fi, be, tt, w, s, f3, al, o1, gp, v, k, E, h, g, base, was, p0, now, a, p, turn, n3, left, d, f0, n, lv, row, r, low, n1, todo, f1, gear, sz, three, rid, S.stock_settle(k, C.span(z), E, h, g, lv, a, left, d, row, 1n, sz, wt, st), made, cool, cap_at(lv))

# ---- The tick ----


def none_left(+i: Nat, +done: +List<Nat>, +nap: Nat, +f: Nat, x: U.Turn(i, Nil{}, done, nap, f)) -> {0n == f : Nat}:
  (a, b) = x
  b

def none_three(+done: +List<Nat>, +n1: Nat, +n3: Nat, +f0: Nat, +f1: Nat, x: U.Three(Nil{}, done, n1, n3, f0, f1)) -> M.Both({0n == f0 : Nat}, {0n == f1 : Nat}):
  (h0, (h1, more)) = x
  (none_left(0n, done, 0n, f0, h0), none_left(1n, done, n1, f1, h1))

def idle_stock(+k: Nat, +c: Nat, +E: Nat, +h: Nat, +g: Nat, +l: Nat, +a: Nat, +left: Nat, +d: Nat, +row: S.Row, +f0: Nat, +f1: Nat, zs: M.Both({0n == f0 : Nat}, {0n == f1 : Nat}), st: S.Stock(k, c, E, h, g, l, a, left, d, row, f0, f1, 0n)) -> S.Stock(k, c, E, h, g, l, a, left, d, row, 0n, 0n, 0n):
  (z0, z1) = zs
  %Equal.sym(Nat, 0n, f0, z0) : S.Stock(k, c, E, h, g, l, a, left, d, row, _, 0n, 0n)
  %Equal.sym(Nat, 0n, f1, z1) : S.Stock(k, c, E, h, g, l, a, left, d, row, f0, _, 0n)
  st

def owes_day(t: Bool, +k: Nat, +c: Nat, +base: Nat, +left: Nat, +d: Nat, +x: Nat, +n: Nat, o: P.owes(t, k, c, base, left, d, n)) -> P.owes(t, k, c, Nat.add(base, x), left, Nat.add(d, x), n):
  match t:
    case False{}:
      S.paid_day(k, c, base, left, d, x, n, o)
    case True{}:
      S.spent_day(k, base, d, x, n, o)

# g: what is owed before the tick, new: after it, unless the inlet is full then. x: what the tick asks for.
# The state before the tick knows what was done (n) for base; the state after it counts from n.
law tick_ok:
  for +b: Bool
  for +clock: Nat
  for +warm: Bool
  for +gauge: Nat
  for +z: C.Brew
  for +ws: +List<B.Way>
  for +s: U32
  for +f3: Maybe<&2, Nat>
  for +al: Bool
  for +o1: U32
  for +gp: U32
  for +v: Nat
  for +k: Nat
  for +E: Nat
  for +h: Nat
  for +g: Nat
  for +new: Nat
  for +x: Nat
  for +l: Nat
  for +base: Nat
  for +a: Nat
  for +p: U32
  for +turn: Nat
  for +r: P.Ride
  for +low: U32
  for +n1: Nat
  for +n3: Nat
  for +left: Nat
  for +d: Nat
  for +row: S.Row
  for +f0: Nat
  for +f1: Nat
  for +n: Nat
  for +done: +List<Nat>
  for +gear: P.Gear(s, o1, gp, v, E, h)
  for +sz: S.Sizes(k, C.span(z), E, h)
  for +hx: T.Le(x, Nat.mul(1n, k))
  for +hg: T.Le(g, Nat.mul(1n, Nat.mul(C.span(z), k)))
  for +owe: S.Owing(M.ones(b), k, C.span(z), x, g, new)
  for +three: U.Three(Nil{}, done, P.nap1(r, n1), n3, f0, f1)
  for +st: S.Stock(k, C.span(z), E, h, g, l, a, left, d, row, f0, f1, 0n)
  for +owes: P.Owes(z, k, base, left, d, n)
  for +wound: C.Wound(z, left, p)
  for +rid: P.Rides(o1, v, r, row, low)
  for +cool: P.Cool(warm, k, Nat.add(d, x))
  Evening(z, warm, o1, v, k, E, h, new, Nat.add(base, x), n, p, B.later(clock), G.tick(G.Plant{P.parts(z, ws, s, f3, al), [G.Feed{Some{1n}, Game.East{}, 3n, 0n, R.Rate{M.ones(b), 0n}}], gauge}, G.State{P.cells(z, a, p, turn, r, low, n1, n3), List.reverse.go(&2, Nat, done, Nil{}), [l], clock, warm, False{}}))

def tick_ok(b, clock, warm, gauge, z, ws, s, f3, al, o1, gp, v, k, E, h, g, new, x, l, base, a, p, turn, r, low, n1, n3, left, d, row, f0, f1, n, done, gear, sz, hx, hg, owe, three, st, owes, wound, rid, cool):
  after_feed(z, ws, B.fire_of(B.tick_of(B.later(clock), warm)), B.beat_of(B.tick_of(B.later(clock), warm)), B.tock_of(B.tick_of(B.later(clock), warm)), warm, s, f3, al, o1, gp, v, k, E, h, new, Nat.add(base, x), n, p, B.later(clock), a, p, turn, n3, left, Nat.add(d, x), L.count(List.reverse.go(&2, Nat, done, Nil{}), 0n), n, r, low, n1, List.reverse.go(&2, Nat, done, Nil{}),
    G.fill.go(6n, P.parts(z, ws, s, f3, al), B.tick_of(B.later(clock), warm), Some{1n}, Game.East{}, 3n, 1n, 0n, G.Fill{Nat.add(M.ones(b), l), 0n, G.Work{P.cells(z, a, p, turn, r, low, n1, n3), Nil{}, List.reverse.go(&2, Nat, done, Nil{}), 0n, False{}, False{}}}),
    gear, sz, ((owes_day(C.by_tick(z), k, C.span(z), base, left, d, x, n, owes), wound), ({==}, {==})), cool,
    Fd.fills(z, ws, B.fire_of(B.tick_of(B.later(clock), warm)), B.beat_of(B.tick_of(B.later(clock), warm)), B.tock_of(B.tick_of(B.later(clock), warm)), warm, s, f3, al, o1, gp, v, k, E, h, a, p, turn, n3, left, Nat.add(d, x), L.count(List.reverse.go(&2, Nat, done, Nil{}), 0n), new, r, low, n1, List.reverse.go(&2, Nat, done, Nil{}), Nat.add(M.ones(b), l), row, L.count(List.reverse.go(&2, Nat, done, Nil{}), 1n), gear, sz,
      U.three_again(done, P.nap1(r, n1), n3, f0, f1, three), rid,
      S.stock_day(b, k, C.span(z), E, h, g, l, a, left, d, row, new, x, sz, hx, hg, owe, idle_stock(k, C.span(z), E, h, g, l, a, left, d, row, f0, f1, none_three(done, P.nap1(r, n1), n3, f0, f1, three), st))))
