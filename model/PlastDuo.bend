import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as D
import ./FourRuns.bend as Fo
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Law.bend as L
import ./Machine.bend as M
import ./PlastBalance.bend as Bl
import ./PlastCash.bend as Ca
import ./PlastClock.bend as C
import ./PlastHeld.bend as H
import ./PlastOne.bend as P
import ./PlastPair.bend as Q
import ./PlastRow.bend as R
import ./PlastSums.bend as S
import ./PressOrder.bend as O
import ./PressSeats.bend as U
import ./Timing.bend as T

# What is true all the time in the 4x3 for two plastanium compressors (PlastPair).
# Written by explore/plast/proof/pre.py from duo.src.

type St is Data:
  St{a0: Nat, m0: Nat, p0: U32, t0: Nat, a1: Nat, m1: Nat, p1: U32, t1: Nat, r: P.Ride, low5: U32, n5: Nat, u: P.Ride, low6: U32, n6: Nat, n7: Nat, sold: Nat}

# What is only counted: see PlastBalance and PlastHeld. e5, e6: the deadlines on the two
# belts. The last ones: 1 for each block that still has its turn.
type Gh is Data:
  Gh{la: Nat, wa: Nat, lb: Nat, wb: Nat, d: Nat, i: Nat, e5: D.Due, c: Nat, z: Nat, ready: Bool, e6: D.Due, f0: Nat, f1: Nat, f5: Nat, f6: Nat, h7: Nat, f8: Nat}

def work(x: St, +todo: +List<Nat>, +done: +List<Nat>) -> G.Work:
  match x:
    case St{+a0, +m0, +p0, +t0, +a1, +m1, +p1, +t1, +r, +low5, +n5, +u, +low6, +n6, +n7, +sold}:
      G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), done, todo, sold, False{}, False{}}

# The belts: 13 steps for the fast one, 29 for the slow one; after 7 and 17 there is room.
def Fast(+s: U32, +o1: U32, +gp: U32, +v: Nat) -> Data:
  M.Both(D.Speed(o1, gp, s, v, 5n), M.Both(T.Le(T.val(o1), Nat.mul(13n, v)), T.Le(Nat.add(T.val(gp), Nat.mul(7n, v)), T.val(o1))))

def Slow(+s: U32, +o1: U32, +gp: U32, +v: Nat) -> Data:
  M.Both(D.Speed(o1, gp, s, v, 12n), M.Both(T.Le(T.val(o1), Nat.mul(29n, v)), T.Le(Nat.add(T.val(gp), Nat.mul(17n, v)), T.val(o1))))

# How far the rearmost item is, as the belt keeps it: an item that comes doesn't change it.
def BackAt(top: Bool, +low: U32, +x: U32) -> Data:
  match top:
    case True{}:
      {low == M.one() : U32}
    case False{}:
      {low == x : U32}

# x: a place of its own, so that no number of the belt's start is ever counted out.
def Back(+o1: U32, +v: Nat, +low: U32, +y: Nat) -> Data:
  Sigma<&2, &2, Bool, top => Sigma<&2, &2, U32, x => M.Both(BackAt(top, low, x), R.Laid(o1, v, x, y))>>

def Flat(+o1: U32, +v: Nat, r: P.Ride, +low: U32, +y: Nat) -> Data:
  match r:
    case P.R0{}:
      Unit
    case P.R1{p}:
      Back(o1, v, low, y)
    case P.R2{p, q}:
      Back(o1, v, low, y)
    case P.R3{p, q, z}:
      Back(o1, v, low, y)

# Cold: no power yet, and next to nothing was asked for.
def Chill(warm: Bool, +k: Nat, +d: Nat) -> Data:
  match warm:
    case True{}:
      Unit
    case False{}:
      T.Le(d, Nat.mul(2n, k))

def Core(+t: M.Timing, +warm: Bool, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ws: Nat, +q0: U32, +q1: U32, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +n: Nat, +made: Nat, +la: Nat, +wa: Nat, +lb: Nat, +wb: Nat, +d: Nat, +i: Nat, +f0: Nat, +f1: Nat) -> Data:
  M.Both(Bl.Bal(k, g, l, a0, a1, la, lb, n, d, i, f0, f1), M.Both(M.Both(C.Wound(t, la, wa, p0), C.Wound(t, lb, wb, p1)), M.Both(Chill(warm, k, d), Ca.Pay(t, k, base, la, lb, d, made, ws, q0, p0, f0, q1, p1, f1))))

def Inward(+o1: U32, +v5: Nat, +r: P.Ride, +low5: U32, +i: Nat, +e5: D.Due, +f5: Nat) -> Data:
  M.Both(R.Row(o1, v5, 5n, r, e5), M.Both(Flat(o1, v5, r, low5, D.rear(e5)), T.Le(D.rear(e5), Nat.add(7n, Nat.add(i, f5)))))

def Belt6(+o1: U32, +v6: Nat, +u: P.Ride, +low6: U32, +c: Nat, +ready: Bool, +e6: D.Due, +f6: Nat) -> Data:
  M.Both(R.Row(o1, v6, 12n, u, e6), M.Both(Flat(o1, v6, u, low6, D.rear(e6)), H.Behind(ready, c, f6, D.rear(e6))))

def Outward(+o1: U32, +v6: Nat, +j: Nat, +u: P.Ride, +low6: U32, +m0: Nat, +m1: Nat, +wa: Nat, +wb: Nat, +c: Nat, +z: Nat, +ready: Bool, +e6: D.Due, +f0: Nat, +f1: Nat, +f6: Nat) -> Data:
  M.Both(M.Both(H.Held(Nat.add(m0, m1), ready, c, z, j, m0, f0, m1, f1), H.Slack(z, wa, wb, f0, f1)), Belt6(o1, v6, u, low6, c, ready, e6, f6))

def Good(+t: M.Timing, +warm: Bool, +o1: U32, +v5: Nat, +v6: Nat, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ws: Nat, +q0: U32, +q1: U32, x: St, y: Gh, +todo: +List<Nat>, +done: +List<Nat>) -> Data:
  match x y:
    case St{+a0, +m0, +p0, +t0, +a1, +m1, +p1, +t1, +r, +low5, +n5, +u, +low6, +n6, +n7, +sold} Gh{+la, +wa, +lb, +wb, +d, +i, +e5, +c, +z, +ready, +e6, +f0, +f1, +f5, +f6, +h7, +f8}:
      M.Both(U.All([0n, 0n, 60n, 60n, 60n, R.nap_of(r, n5), R.nap_of(u, n6), n7, 0n], [f0, f1, 0n, 0n, 0n, f5, f6, h7, f8], todo, done), M.Both(Core(t, warm, k, g, l, base, was, ws, q0, q1, a0, m0, p0, t0, a1, m1, p1, t1, P.len(r), Nat.add(P.len(u), Nat.add(Nat.add(m0, m1), Nat.add(sold, was))), la, wa, lb, wb, d, i, f0, f1),
        M.Both(Inward(o1, v5, r, low5, i, e5, f5), Outward(o1, v6, j, u, low6, m0, m1, wa, wb, c, z, ready, e6, f0, f1, f6))))

# mm: at most this many more turns. A compressor can wake the belt.
def Fuel(+n: Nat, +x: Nat, +f1: Nat, +mm: Nat) -> Data:
  T.Le(Nat.add(Nat.add(n, x), Nat.mul(2n, f1)), mm)

def Few(+mm: Nat, y: Gh, +todo: +List<Nat>) -> Data:
  match y:
    case Gh{la, wa, lb, wb, d, i, e5, c, z, ready, e6, +f0, +f1, f5, f6, h7, f8}:
      Fuel(M.len(todo), Nat.mul(2n, f0), f1, mm)

# w is such a state.
def Fine(+t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +tk: B.Tick, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v5: Nat, +v6: Nat, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ws: Nat, +q0: U32, +q1: U32, +mm: Nat, +w: G.Work) -> Type:
  &x:St -> &y:Gh -> &todo:+List<Nat> -> &done:+List<Nat> -> {w == work(x, todo, done) : G.Work} & M.Both(Good(t, B.warm_of(tk), o1, v5, v6, k, j, g, l, base, was, ws, q0, q1, x, y, todo, done), Few(mm, y, todo))

# ---- Room on a belt ----

def fast_speed(+s: U32, +o1: U32, +gp: U32, +v: Nat, h: Fast(s, o1, gp, v)) -> D.Speed(o1, gp, s, v, 5n):
  (a, b) = h
  a

def slow_speed(+s: U32, +o1: U32, +gp: U32, +v: Nat, h: Slow(s, o1, gp, v)) -> D.Speed(o1, gp, s, v, 12n):
  (a, b) = h
  a

def gap_kept(+gp: U32, +g: U32, +low: U32, +e: {g == gp : U32}, +h: T.Le(T.val(gp), T.val(low))) -> M.Yes(U32.is_le(g, low)):
  %Equal.sym(U32, g, gp, e) : M.Yes(U32.is_le(_, low))
  T.val_le(gp, low, h)

# No more than n steps from the end there is room behind it.
def open_by(top: Bool, +o1: U32, +gp: U32, +v: Nat, +n: Nat, +low: U32, +x: U32, +y: Nat, +same: {M.gap() == gp : U32}, +far: T.Le(Nat.add(T.val(gp), Nat.mul(n, v)), T.val(o1)), +yn: T.Le(y, n), b: BackAt(top, low, x), +h: R.Laid(o1, v, x, y)) -> {U32.is_le(M.gap(), low) == True{} : Bool}:
  match top:
    case True{}:
      %Equal.sym(U32, low, M.one(), b) : {U32.is_le(M.gap(), _) == True{} : Bool}
      {==}
    case False{}:
      %Equal.sym(U32, low, x, b) : {U32.is_le(M.gap(), _) == True{} : Bool}
      gap_kept(gp, M.gap(), x, same, T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.V{3n}}, T.Claim{T.V{3n}, T.Plus{T.V{1n}, T.V{4n}}}, T.Claim{T.V{4n}, T.V{2n}}], [T.val(gp), T.val(x), Nat.mul(n, v), T.val(o1), Nat.mul(y, v)], (far, (h, (A.mul_le_mul_r(y, n, v, yn), Unit{}))), {==}))

def open_at(+o1: U32, +gp: U32, +v: Nat, +n: Nat, +low: U32, +y: Nat, +same: {M.gap() == gp : U32}, +far: T.Le(Nat.add(T.val(gp), Nat.mul(n, v)), T.val(o1)), +yn: T.Le(y, n), back: Back(o1, v, low, y)) -> {U32.is_le(M.gap(), low) == True{} : Bool}:
  (top, (+x, (b, h))) = back
  open_by(top, o1, gp, v, n, low, x, y, same, far, yn, b, h)

def three_apart(+e: Nat, +f: Nat, +y: Nat, +c: Nat, +n: Nat, +one: T.Le(1n, e), +ef: T.Le(Nat.add(e, c), f), +fy: T.Le(Nat.add(f, c), y), +yn: T.Le(y, n), +big: T.Le(n, Nat.mul(2n, c))) -> T.Le(1n, 0n):
  T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.K{1n}, T.V{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Claim{T.Plus{T.V{2n}, T.V{1n}}, T.V{3n}}, T.Claim{T.V{3n}, T.V{4n}}, T.Claim{T.V{4n}, T.Times{2n, T.V{1n}}}], [e, c, f, y, n], (one, (ef, (fy, (yn, (big, Unit{}))))), {==})

def room_in(r: P.Ride, q: D.Due, +o1: U32, +gp: U32, +v: Nat, +c: Nat, +n: Nat, +low: U32, +same: {M.gap() == gp : U32}, +far: T.Le(Nat.add(T.val(gp), Nat.mul(n, v)), T.val(o1)), +big: T.Le(n, Nat.mul(2n, c)), row: R.Row(o1, v, c, r, q), flat: Flat(o1, v, r, low, D.rear(q)), +yn: T.Le(D.rear(q), n)) -> {Q.lets_in(r, U32.is_le(M.gap(), low)) == True{} : Bool}:
  match r q:
    case P.R0{} q:
      {==}
    case P.R1{+p} +q:
      open_at(o1, gp, v, n, low, D.rear(q), same, far, yn, flat)
    case P.R2{+p, +p2} +q:
      open_at(o1, gp, v, n, low, D.rear(q), same, far, yn, flat)
    case P.R3{+p, +p2, +p3} D.D3{+e, +f, +h}:
      ((sp, one), ((sq, ef), (sz, fh))) = row
      Empty.absurd({False{} == True{} : Bool}, M.clash(three_apart(e, f, h, c, n, one, ef, fh, yn, big)))
    case P.R3{+p, +p2, +p3} D.D0{}:
      Empty.absurd({Q.lets_in( P.R3{p, p2, p3}, U32.is_le(M.gap(), low)) == True{} : Bool}, M.clash(row))
    case P.R3{+p, +p2, +p3} D.D1{+e}:
      Empty.absurd({Q.lets_in( P.R3{p, p2, p3}, U32.is_le(M.gap(), low)) == True{} : Bool}, M.clash(row))
    case P.R3{+p, +p2, +p3} D.D2{+e, +f}:
      Empty.absurd({Q.lets_in( P.R3{p, p2, p3}, U32.is_le(M.gap(), low)) == True{} : Bool}, M.clash(row))

# ---- One more on it ----

def add_due(q: D.Due, +y: Nat) -> D.Due:
  match q:
    case D.D0{}:
      D.D1{y}
    case D.D1{e}:
      D.D2{e, y}
    case D.D2{e, f}:
      D.D3{e, f, y}
    case D.D3{e, f, h}:
      D.D3{e, f, h}

# The deadline of the new one: from the start of the belt, or behind the last.
def new_due(+c: Nat, +far: Nat, +y: Nat) -> Nat:
  R.larger(Nat.add(y, c), far)

def zero_in() -> P.In(0):
  {==}

def fresh(+o1: U32, +v: Nat, +far: Nat, +w: Nat, +wide: T.Le(T.val(o1), Nat.mul(far, v)), +le: T.Le(far, w)) -> R.Spot(o1, v, 0, w):
  (zero_in(), A.le_trans(T.val(o1), Nat.mul(w, v), Nat.add(T.val(0), Nat.mul(w, v)), A.le_trans(T.val(o1), Nat.mul(far, v), Nat.mul(w, v), wide, A.mul_le_mul_r(far, w, v, le)), A.le_add_l(T.val(0), Nat.mul(w, v))))

def flat_more(+o1: U32, +v: Nat, +low: U32, +y: Nat, +c: Nat, +far: Nat, h: Back(o1, v, low, y)) -> Back(o1, v, low, new_due(c, far, y)):
  (top, (+x, (b, near))) = h
  (top, (x, (b, D.longer(o1, x, v, y, new_due(c, far, y), near, A.le_trans(y, Nat.add(y, c), new_due(c, far, y), A.le_add_r(y, c), R.larger_x(Nat.add(y, c), far))))))

def itself(+x: U32) -> {x == x : U32}:
  {==}

# The very start of the belt.
def back_top(+o1: U32, +v: Nat, +y: Nat) -> Back(o1, v, M.one(), y):
  (True{}, (o1, (itself(M.one()), A.le_add_r(T.val(o1), Nat.mul(y, v)))))

def itself_n(+x: Nat) -> {x == x : Nat}:
  {==}

def row_one(+o1: U32, +v: Nat, +c: Nat, +far: Nat, +w: Nat, +wide: T.Le(T.val(o1), Nat.mul(far, v)), +fw: T.Le(far, w), +w1: T.Le(1n, w)) -> R.Row(o1, v, c, P.R1{0}, D.D1{w}):
  (fresh(o1, v, far, w, wide, fw), w1)

# The new one's deadline: 'far' at least, and so one step at least.
def far_least(+c: Nat, +far: Nat, +y: Nat) -> T.Le(far, new_due(c, far, y)):
  R.larger_y(Nat.add(y, c), far)

def due_least(+c: Nat, +far: Nat, +y: Nat, +one: T.Le(1n, far)) -> T.Le(1n, new_due(c, far, y)):
  A.le_trans(1n, far, new_due(c, far, y), one, far_least(c, far, y))

def due_after(+c: Nat, +far: Nat, +y: Nat) -> T.Le(Nat.add(y, c), new_due(c, far, y)):
  R.larger_x(Nat.add(y, c), far)

def first_row(+o1: U32, +v: Nat, +c: Nat, +y: Nat, +row: R.Row(o1, v, c, P.R1{0}, D.D1{y})) -> M.Both(R.Row(o1, v, c, P.R1{0}, D.D1{y}), M.Both(Back(o1, v, M.one(), y), {y == y : Nat})):
  (row, (back_top(o1, v, y), itself_n(y)))

# What is so after one more came: r2 lies on it, with the deadlines q2, the last at y.
def Laid2(+o1: U32, +v: Nat, +c: Nat, +r2: P.Ride, +q2: D.Due, +low2: U32, +y: Nat) -> Data:
  M.Both(R.Row(o1, v, c, r2, q2), M.Both(Flat(o1, v, r2, low2, y), {D.rear(q2) == y : Nat}))

def first_lay(+o1: U32, +v: Nat, +c: Nat, +low: U32, +y: Nat, h: M.Both(R.Row(o1, v, c, P.R1{0}, D.D1{y}), M.Both(Back(o1, v, M.one(), y), {y == y : Nat}))) -> Laid2(o1, v, c, R.more(P.R0{}, 0), add_due(D.D0{}, y), R.low_of(P.R0{}, low), y):
  h

def Landed(+r: P.Ride, +q: D.Due, +o1: U32, +v: Nat, +c: Nat, +far: Nat, +low: U32) -> Data:
  Laid2(o1, v, c, R.more(r, 0), add_due(q, new_due(c, far, D.rear(q))), R.low_of(r, low), new_due(c, far, D.rear(q)))

# As many deadlines as items.
def due_none(q: D.Due, +o1: U32, +v: Nat, +c: Nat, row: R.Row(o1, v, c, P.R0{}, q)) -> {q == D.D0{} : D.Due}:
  match q:
    case D.D0{}:
      {==}
    case D.D1{+e}:
      Empty.absurd({D.D1{e} == D.D0{} : D.Due}, M.clash(row))
    case D.D2{+f, +e}:
      Empty.absurd({D.D2{f, e} == D.D0{} : D.Due}, M.clash(row))
    case D.D3{+f, +h, +e}:
      Empty.absurd({D.D3{f, h, e} == D.D0{} : D.Due}, M.clash(row))

def due_one(q: D.Due, +o1: U32, +v: Nat, +c: Nat, +p: U32, row: R.Row(o1, v, c, P.R1{p}, q)) -> &e:Nat -> {q == D.D1{e} : D.Due}:
  match q:
    case D.D0{}:
      Empty.absurd(&e:Nat -> {D.D0{} == D.D1{e} : D.Due}, M.clash(row))
    case D.D1{+e}:
      (e, {==})
    case D.D2{+f, +e}:
      Empty.absurd(&x:Nat -> {D.D2{f, e} == D.D1{x} : D.Due}, M.clash(row))
    case D.D3{+f, +h, +e}:
      Empty.absurd(&x:Nat -> {D.D3{f, h, e} == D.D1{x} : D.Due}, M.clash(row))

def due_two(q: D.Due, +o1: U32, +v: Nat, +c: Nat, +p: U32, +p2: U32, row: R.Row(o1, v, c, P.R2{p, p2}, q)) -> &f:Nat -> &e:Nat -> {q == D.D2{f, e} : D.Due}:
  match q:
    case D.D0{}:
      Empty.absurd(&f:Nat -> &e:Nat -> {D.D0{} == D.D2{f, e} : D.Due}, M.clash(row))
    case D.D1{+e}:
      Empty.absurd(&f:Nat -> &x:Nat -> {D.D1{e} == D.D2{f, x} : D.Due}, M.clash(row))
    case D.D2{+f, +e}:
      (f, (e, {==}))
    case D.D3{+f, +h, +e}:
      Empty.absurd(&y:Nat -> &x:Nat -> {D.D3{f, h, e} == D.D2{y, x} : D.Due}, M.clash(row))

def lands0(+q: D.Due, +o1: U32, +v: Nat, +c: Nat, +far: Nat, +low: U32, +wide: T.Le(T.val(o1), Nat.mul(far, v)), +one: T.Le(1n, far), +its: {q == D.D0{} : D.Due}) -> Landed(P.R0{}, q, o1, v, c, far, low):
  %Equal.sym(D.Due, q, D.D0{}, its) : Landed(P.R0{}, _, o1, v, c, far, low)
  first_lay(o1, v, c, low, new_due(c, far, D.rear(D.D0{})), first_row(o1, v, c, new_due(c, far, D.rear(D.D0{})), row_one(o1, v, c, far, new_due(c, far, D.rear(D.D0{})), wide, far_least(c, far, D.rear(D.D0{})), due_least(c, far, D.rear(D.D0{}), one))))

def one_row(+o1: U32, +v: Nat, +c: Nat, +far: Nat, +p: U32, +e: Nat, +w: Nat, +wide: T.Le(T.val(o1), Nat.mul(far, v)), +fw: T.Le(far, w), +ew: T.Le(Nat.add(e, c), w), row: R.Row(o1, v, c, P.R1{p}, D.D1{e})) -> R.Row(o1, v, c, P.R2{p, 0}, D.D2{e, w}):
  (row, (fresh(o1, v, far, w, wide, fw), ew))

def one_lay(+o1: U32, +v: Nat, +c: Nat, +low: U32, +p: U32, +e: Nat, +w: Nat, row: R.Row(o1, v, c, P.R2{p, 0}, D.D2{e, w}), flat: Back(o1, v, low, w)) -> Laid2(o1, v, c, R.more(P.R1{p}, 0), add_due(D.D1{e}, w), R.low_of(P.R1{p}, low), w):
  (row, (flat, itself_n(w)))

def lands1_at(+e: Nat, +p: U32, +o1: U32, +v: Nat, +c: Nat, +far: Nat, +low: U32, +wide: T.Le(T.val(o1), Nat.mul(far, v)), +one: T.Le(1n, far), row: R.Row(o1, v, c, P.R1{p}, D.D1{e}), flat: Flat(o1, v, P.R1{p}, low, D.rear(D.D1{e}))) -> Landed(P.R1{p}, D.D1{e}, o1, v, c, far, low):
  one_lay(o1, v, c, low, p, e, new_due(c, far, D.rear(D.D1{e})), one_row(o1, v, c, far, p, e, new_due(c, far, D.rear(D.D1{e})), wide, far_least(c, far, D.rear(D.D1{e})), due_after(c, far, D.rear(D.D1{e})), row), flat_more(o1, v, low, D.rear(D.D1{e}), c, far, flat))

def lands1(+q: D.Due, +p: U32, +o1: U32, +v: Nat, +c: Nat, +far: Nat, +low: U32, +wide: T.Le(T.val(o1), Nat.mul(far, v)), +one: T.Le(1n, far), +row: R.Row(o1, v, c, P.R1{p}, q), +flat: Flat(o1, v, P.R1{p}, low, D.rear(q)), its: &e:Nat -> {q == D.D1{e} : D.Due}) -> Landed(P.R1{p}, q, o1, v, c, far, low):
  (+e, same_) = its
  +same = {same_ : {q == D.D1{e} : D.Due}}
  %Equal.sym(D.Due, q, D.D1{e}, same) : Landed(P.R1{p}, _, o1, v, c, far, low)
  lands1_at(e, p, o1, v, c, far, low, wide, one, (%same : R.Row(o1, v, c, P.R1{p}, _); row), (%same : Flat(o1, v, P.R1{p}, low, D.rear(_)); flat))

def two_row(+o1: U32, +v: Nat, +c: Nat, +far: Nat, +p: U32, +p2: U32, +f: Nat, +e: Nat, +w: Nat, +wide: T.Le(T.val(o1), Nat.mul(far, v)), +fw: T.Le(far, w), +ew: T.Le(Nat.add(e, c), w), row: R.Row(o1, v, c, P.R2{p, p2}, D.D2{f, e})) -> R.Row(o1, v, c, P.R3{p, p2, 0}, D.D3{f, e, w}):
  (a, b) = row
  (a, (b, (fresh(o1, v, far, w, wide, fw), ew)))

def two_lay(+o1: U32, +v: Nat, +c: Nat, +low: U32, +p: U32, +p2: U32, +f: Nat, +e: Nat, +w: Nat, row: R.Row(o1, v, c, P.R3{p, p2, 0}, D.D3{f, e, w}), flat: Back(o1, v, low, w)) -> Laid2(o1, v, c, R.more(P.R2{p, p2}, 0), add_due(D.D2{f, e}, w), R.low_of(P.R2{p, p2}, low), w):
  (row, (flat, itself_n(w)))

def lands2_at(+f: Nat, +e: Nat, +p: U32, +p2: U32, +o1: U32, +v: Nat, +c: Nat, +far: Nat, +low: U32, +wide: T.Le(T.val(o1), Nat.mul(far, v)), +one: T.Le(1n, far), row: R.Row(o1, v, c, P.R2{p, p2}, D.D2{f, e}), flat: Flat(o1, v, P.R2{p, p2}, low, D.rear(D.D2{f, e}))) -> Landed(P.R2{p, p2}, D.D2{f, e}, o1, v, c, far, low):
  two_lay(o1, v, c, low, p, p2, f, e, new_due(c, far, D.rear(D.D2{f, e})), two_row(o1, v, c, far, p, p2, f, e, new_due(c, far, D.rear(D.D2{f, e})), wide, far_least(c, far, D.rear(D.D2{f, e})), due_after(c, far, D.rear(D.D2{f, e})), row), flat_more(o1, v, low, D.rear(D.D2{f, e}), c, far, flat))

def lands2(+q: D.Due, +p: U32, +p2: U32, +o1: U32, +v: Nat, +c: Nat, +far: Nat, +low: U32, +wide: T.Le(T.val(o1), Nat.mul(far, v)), +one: T.Le(1n, far), +row: R.Row(o1, v, c, P.R2{p, p2}, q), +flat: Flat(o1, v, P.R2{p, p2}, low, D.rear(q)), its: &f:Nat -> &e:Nat -> {q == D.D2{f, e} : D.Due}) -> Landed(P.R2{p, p2}, q, o1, v, c, far, low):
  (+f, more) = its
  (+e, same_) = more
  +same = {same_ : {q == D.D2{f, e} : D.Due}}
  %Equal.sym(D.Due, q, D.D2{f, e}, same) : Landed(P.R2{p, p2}, _, o1, v, c, far, low)
  lands2_at(f, e, p, p2, o1, v, c, far, low, wide, one, (%same : R.Row(o1, v, c, P.R2{p, p2}, _); row), (%same : Flat(o1, v, P.R2{p, p2}, low, D.rear(_)); flat))

def lands(r: P.Ride, +q: D.Due, +o1: U32, +v: Nat, +c: Nat, +far: Nat, +low: U32, +wide: T.Le(T.val(o1), Nat.mul(far, v)), +one: T.Le(1n, far), +in: {Q.lets_in(r, U32.is_le(M.gap(), low)) == True{} : Bool}, +row: R.Row(o1, v, c, r, q), +flat: Flat(o1, v, r, low, D.rear(q))) -> Landed(r, q, o1, v, c, far, low):
  match r:
    case P.R0{}:
      lands0(q, o1, v, c, far, low, wide, one, due_none(q, o1, v, c, row))
    case P.R1{+p}:
      lands1(q, p, o1, v, c, far, low, wide, one, row, flat, due_one(q, o1, v, c, p, row))
    case P.R2{+p, +p2}:
      lands2(q, p, p2, o1, v, c, far, low, wide, one, row, flat, due_two(q, o1, v, c, p, p2, row))
    case P.R3{+p, +p2, +p3}:
      Empty.absurd(Landed(P.R3{p, p2, p3}, q, o1, v, c, far, low), A.false_true(in))
