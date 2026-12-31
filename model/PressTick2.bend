import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as D
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Law.bend as L
import ./Machine.bend as M
import ./PressClock.bend as C
import ./PressExit.bend as E
import ./PressOne.bend as P
import ./PressOrder.bend as O
import ./PressSeats.bend as U
import ./PressSplit.bend as X
import ./PressSums.bend as S
import ./Timing.bend as T
import ./PressPair.bend as Q
import ./PressSide.bend as Sd
import ./PressTwin.bend as W
import ./PressBring.bend as Bi
import ./PressFeed.bend as Fd
import ./PressFeed2.bend as F2
import ./PressLoop2.bend as Lo
import ./PressTick.bend as Tk
import ./Rate.bend as R
import ./PressTurns.bend as PT

# A whole tick of the print of PressPair. Written by explore/graphite/proof/pre.py from tick2.src.


# ---- The clock ----

# Ticks until the presses hand out: every fifth tick.
def left_of(clock: Nat) -> Nat:
  match clock:
    case 0n:
      0n
    case 1n:
      4n
    case 2n:
      3n
    case 3n:
      2n
    case 4n:
      1n
    case 5n+p:
      left_of(p)

def ClockOk(+clock: Nat, +w: Bool) -> Data:
  M.Both(M.Both({B.fire_of(B.tick_of(B.later(clock), w)) == Nat.is_eq(E.later(left_of(clock)), 0n) : Bool}, {E.later(left_of(clock)) == left_of(B.later(clock)) : Nat}),
    M.Both(T.Le(E.later(left_of(clock)), 4n), T.Le(B.later(clock), 19n)))

def clock_on(clock: Nat, +w: Bool, +h: T.Le(clock, 19n)) -> ClockOk(clock, w):
  match clock:
    case 0n:
      (({==}, {==}), ({==}, {==}))
    case 1n:
      (({==}, {==}), ({==}, {==}))
    case 2n:
      (({==}, {==}), ({==}, {==}))
    case 3n:
      (({==}, {==}), ({==}, {==}))
    case 4n:
      (({==}, {==}), ({==}, {==}))
    case 5n:
      (({==}, {==}), ({==}, {==}))
    case 6n:
      (({==}, {==}), ({==}, {==}))
    case 7n:
      (({==}, {==}), ({==}, {==}))
    case 8n:
      (({==}, {==}), ({==}, {==}))
    case 9n:
      (({==}, {==}), ({==}, {==}))
    case 10n:
      (({==}, {==}), ({==}, {==}))
    case 11n:
      (({==}, {==}), ({==}, {==}))
    case 12n:
      (({==}, {==}), ({==}, {==}))
    case 13n:
      (({==}, {==}), ({==}, {==}))
    case 14n:
      (({==}, {==}), ({==}, {==}))
    case 15n:
      (({==}, {==}), ({==}, {==}))
    case 16n:
      (({==}, {==}), ({==}, {==}))
    case 17n:
      (({==}, {==}), ({==}, {==}))
    case 18n:
      (({==}, {==}), ({==}, {==}))
    case 19n:
      (({==}, {==}), ({==}, {==}))
    case 20n+c:
      Empty.absurd(ClockOk(20n+c, w), M.clash(h))

# ---- The sums of both presses over a feed ----

# x: what one press is asked for in a tick.
def Owes(b: Bool, +k: Nat, +x: Nat, +g: Nat, +h: Nat) -> Data:
  match b:
    case True{}:
      T.Le(Nat.add(g, Nat.mul(2n, x)), Nat.add(h, Nat.mul(45n, k)))
    case False{}:
      T.Le(Nat.add(g, Nat.mul(2n, x)), h)

def halves_day(yes: Bool, +k: Nat, +g: Nat, +h: Nat, +x: Nat, +n: Nat, +l: Nat, +b: Bool, +a0: Nat, +a1: Nat, +left0: Nat, +d0: Nat, +left1: Nat, +d1: Nat, +e: Nat, +hx: T.Le(x, Nat.mul(1n, k)), +hg: T.Le(g, Nat.mul(45n, k)),
  +owe: Owes(yes, k, x, g, h), st: Bi.Halves(k, g, left0, d0, 0n, left1, d1, 0n, Nat.add(n, l), b, a0, a1, e, 0n)) -> Bi.Halves(k, h, left0, Nat.add(d0, x), 1n, left1, Nat.add(d1, x), 1n, Nat.add(n, Nat.add(M.ones(yes), l)), b, a0, a1, e, 1n):
  match yes:
    case True{}:
      (s0, s1) = st
      %Equal.sym(Nat, Nat.add(n, 1n+l), 1n+Nat.add(n, l), A.add_succ(n, l)) : Bi.Halves(k, h, left0, Nat.add(d0, x), 1n, left1, Nat.add(d1, x), 1n, _, b, a0, a1, e, 1n)
      (X.comes(k, g, h, x, Nat.add(n, l), Bool.not(b), a0, left0, d0, e, hx, hg, owe, s0), X.comes(k, g, h, x, Nat.add(n, l), b, a1, left1, d1, e, hx, hg, owe, s1))
    case False{}:
      (s0, s1) = st
      (X.rests(k, g, h, x, Nat.add(n, l), Bool.not(b), a0, left0, d0, e, hx, hg, owe, s0), X.rests(k, g, h, x, Nat.add(n, l), b, a1, left1, d1, e, hx, hg, owe, s1))

def Hv(+k: Nat, +left0: Nat, +d0: Nat, +left1: Nat, +d1: Nat, +b: Bool, +a0: Nat, +a1: Nat, +e: Nat, +g: Nat, +m: Nat) -> Data:
  Bi.Halves(k, g, left0, d0, 1n, left1, d1, 1n, m, b, a0, a1, e, 1n)

def full_both(+k: Nat, +left0: Nat, +d0: Nat, +left1: Nat, +d1: Nat, +b: Bool, +a0: Nat, +a1: Nat, +e: Nat, +h: Nat, +q: Nat, +n: Nat, st: Hv(k, left0, d0, left1, d1, b, a0, a1, e, h, 6n+q)) -> Hv(k, left0, d0, left1, d1, b, a0, a1, e, 0n, 6n+n):
  (s0, s1) = st
  (X.brims(k, h, q, n, Bool.not(b), a0, left0, d0, e, s0), X.brims(k, h, q, n, b, a1, left1, d1, e, s1))

def full_stock(r: P.Ride, +k: Nat, +left0: Nat, +d0: Nat, +left1: Nat, +d1: Nat, +b: Bool, +a0: Nat, +a1: Nat, +e: Nat, +h: Nat, +q: Nat, wet: Fd.Wet(r, 5n+q), st: Hv(k, left0, d0, left1, d1, b, a0, a1, e, h, Nat.add(P.len(r), 5n+q))) -> M.Both(Hv(k, left0, d0, left1, d1, b, a0, a1, e, 0n, Nat.add(P.len(r), 5n)), Fd.Wet(r, 5n)):
  match r:
    case P.R0{}:
      Empty.absurd(M.Both(Hv(k, left0, d0, left1, d1, b, a0, a1, e, 0n, 5n), {5n == 0n : Nat}), A.succ_zero(4n+q, wet))
    case P.R1{x}:
      (full_both(k, left0, d0, left1, d1, b, a0, a1, e, h, q, 0n, st), Unit{})
    case P.R2{x, y}:
      (full_both(k, left0, d0, left1, d1, b, a0, a1, e, h, 1n+q, 1n, st), Unit{})
    case P.R3{x, y, z}:
      (full_both(k, left0, d0, left1, d1, b, a0, a1, e, h, 2n+q, 2n, st), Unit{})

def fit_stock(+r: P.Ride, +k: Nat, +left0: Nat, +d0: Nat, +left1: Nat, +d1: Nat, +b: Bool, +a0: Nat, +a1: Nat, +e: Nat, +h: Nat, +lv: Nat, +lv2: Nat, wet: Fd.Wet(r, lv), st: Hv(k, left0, d0, left1, d1, b, a0, a1, e, h, Nat.add(P.len(r), lv)),
  or: ({lv == lv2 : Nat} & {Nat.is_le(5n, lv2) == False{} : Bool}) | (&q:Nat -> {lv == 5n+q : Nat} & {lv2 == 5n : Nat})) -> M.Both(Hv(k, left0, d0, left1, d1, b, a0, a1, e, Tk.kept(Nat.is_le(5n, lv2), h), Nat.add(P.len(r), lv2)), Fd.Wet(r, lv2)):
  match or:
    case Inl{both}:
      (+same, no) = both
      %Equal.sym(Bool, Nat.is_le(5n, lv2), False{}, no) : M.Both(Hv(k, left0, d0, left1, d1, b, a0, a1, e, Tk.kept(_, h), Nat.add(P.len(r), lv2)), Fd.Wet(r, lv2))
      ((%same : Hv(k, left0, d0, left1, d1, b, a0, a1, e, h, Nat.add(P.len(r), _)); st), (%same : Fd.Wet(r, _); wet))
    case Inr{more}:
      (+q, both) = more
      (+big, five) = both
      %Equal.sym(Nat, lv2, 5n, five) : M.Both(Hv(k, left0, d0, left1, d1, b, a0, a1, e, Tk.kept(Nat.is_le(5n, _), h), Nat.add(P.len(r), _)), Fd.Wet(r, _))
      full_stock(r, k, left0, d0, left1, d1, b, a0, a1, e, h, q, (%big : Fd.Wet(r, _); wet), (%big : Hv(k, left0, d0, left1, d1, b, a0, a1, e, h, Nat.add(P.len(r), _)); st))

# ---- Whoever is awake has its turn ----

def turn0(+n0: Nat, +n1: Nat, +n2: Nat, +n3: Nat, +n4: Nat, +n5: Nat, +n6: Nat, +f0: Nat, +f1: Nat, +f2: Nat, +f3: Nat, +f4: Nat, +f5: Nat, +f6: Nat, +todo: +List<Nat>, +done: +List<Nat>, h: U.All([n0, n1, n2, n3, n4, n5, n6], [f0, f1, f2, f3, f4, f5, f6], todo, done)) -> PT.Turn(0n, todo, done, n0, f0):
  ((h0, more), low) = h
  h0

def turn1(+n0: Nat, +n1: Nat, +n2: Nat, +n3: Nat, +n4: Nat, +n5: Nat, +n6: Nat, +f0: Nat, +f1: Nat, +f2: Nat, +f3: Nat, +f4: Nat, +f5: Nat, +f6: Nat, +todo: +List<Nat>, +done: +List<Nat>, h: U.All([n0, n1, n2, n3, n4, n5, n6], [f0, f1, f2, f3, f4, f5, f6], todo, done)) -> PT.Turn(1n, todo, done, n1, f1):
  ((h0, (h1, more)), low) = h
  h1

def turn3(+n0: Nat, +n1: Nat, +n2: Nat, +n3: Nat, +n4: Nat, +n5: Nat, +n6: Nat, +f0: Nat, +f1: Nat, +f2: Nat, +f3: Nat, +f4: Nat, +f5: Nat, +f6: Nat, +todo: +List<Nat>, +done: +List<Nat>, h: U.All([n0, n1, n2, n3, n4, n5, n6], [f0, f1, f2, f3, f4, f5, f6], todo, done)) -> PT.Turn(3n, todo, done, n3, f3):
  ((h0, (h1, (h2, (h3, more)))), low) = h
  h3

def turn4(+n0: Nat, +n1: Nat, +n2: Nat, +n3: Nat, +n4: Nat, +n5: Nat, +n6: Nat, +f0: Nat, +f1: Nat, +f2: Nat, +f3: Nat, +f4: Nat, +f5: Nat, +f6: Nat, +todo: +List<Nat>, +done: +List<Nat>, h: U.All([n0, n1, n2, n3, n4, n5, n6], [f0, f1, f2, f3, f4, f5, f6], todo, done)) -> PT.Turn(4n, todo, done, n4, f4):
  ((h0, (h1, (h2, (h3, (h4, more))))), low) = h
  h4

def dry_flag(f4: Nat, +k: Nat, +left0: Nat, +d0: Nat, +left1: Nat, +d1: Nat, +b: Bool, +a0: Nat, +a1: Nat, +e: Nat, +g: Nat, +l: Nat, +few: T.Le(f4, 1n), +wet: {l == 0n : Nat}, st: Hv(k, left0, d0, left1, d1, b, a0, a1, e, g, l)) -> M.Both(Bi.Halves(k, g, left0, d0, 1n, left1, d1, 1n, l, b, a0, a1, e, f4), P.Dry(P.R0{}, f4, l)):
  match f4:
    case 0n:
      (Bi.dries(k, g, left0, d0, 1n, left1, d1, 1n, l, b, a0, a1, e, wet, st), Unit{})
    case 1n:
      (st, wet)
    case 2n+x:
      Empty.absurd(M.Both(Bi.Halves(k, g, left0, d0, 1n, left1, d1, 1n, l, b, a0, a1, e, 2n+x), P.Dry(P.R0{}, 2n+x, l)), M.clash(few))

def belt_flag(r: P.Ride, +k: Nat, +left0: Nat, +d0: Nat, +left1: Nat, +d1: Nat, +b: Bool, +a0: Nat, +a1: Nat, +e: Nat, +g: Nat, +l: Nat, +n4: Nat, +todo: +List<Nat>, +f4: Nat, +few: T.Le(f4, 1n), turn: PT.Turn(4n, todo, Nil{}, Q.nap_of(r, n4), f4),
  wet: Fd.Wet(r, l), +st: Hv(k, left0, d0, left1, d1, b, a0, a1, e, g, Nat.add(P.len(r), l))) -> M.Both(Bi.Halves(k, g, left0, d0, 1n, left1, d1, 1n, Nat.add(P.len(r), l), b, a0, a1, e, f4), P.Dry(r, f4, l)):
  match r:
    case P.R0{}:
      dry_flag(f4, k, left0, d0, left1, d1, b, a0, a1, e, g, l, few, wet, st)
    case P.R1{x}:
      ((%Equal.sym(Nat, f4, 1n, Tk.awake_one(4n, todo, f4, turn)) : Bi.Halves(k, g, left0, d0, 1n, left1, d1, 1n, Nat.add(1n, l), b, a0, a1, e, _); st), Unit{})
    case P.R2{x, y}:
      ((%Equal.sym(Nat, f4, 1n, Tk.awake_one(4n, todo, f4, turn)) : Bi.Halves(k, g, left0, d0, 1n, left1, d1, 1n, Nat.add(2n, l), b, a0, a1, e, _); st), Unit{})
    case P.R3{x, y, z}:
      ((%Equal.sym(Nat, f4, 1n, Tk.awake_one(4n, todo, f4, turn)) : Bi.Halves(k, g, left0, d0, 1n, left1, d1, 1n, Nat.add(3n, l), b, a0, a1, e, _); st), Unit{})

# The belt out, if it is empty and asleep, does what it would do in its turn.
def OutTo(+n: Nat, +m0: Nat, +m1: Nat, +j: Nat, +tag: Nat, +eo: Nat, +wait0: Nat, +wait1: Nat, +f3: Nat) -> Type:
  &z2:Nat -> E.Room(n, m0, m1, j, tag, z2, eo, wait0, 1n, 1n, wait1, 1n, 1n, f3)

def none_flag(f3: Nat, +m0: Nat, +m1: Nat, +j: Nat, +tag: Nat, +z: Nat, +eo: Nat, +wait0: Nat, +wait1: Nat, +few: T.Le(f3, 1n), room: E.Room(0n, m0, m1, j, tag, z, eo, wait0, 1n, 1n, wait1, 1n, 1n, 1n)) -> OutTo(0n, m0, m1, j, tag, eo, wait0, wait1, f3):
  match f3:
    case 0n:
      (A.pred(z), E.rests(m0, m1, z, j, tag, eo, wait0, 1n, 1n, wait1, 1n, 1n, room))
    case 1n:
      (z, room)
    case 2n+x:
      Empty.absurd(OutTo(0n, m0, m1, j, tag, eo, wait0, wait1, 2n+x), M.clash(few))

def out_flag(u: P.Ride, +m0: Nat, +m1: Nat, +j: Nat, +tag: Nat, +z: Nat, +eo: Nat, +wait0: Nat, +wait1: Nat, +n3: Nat, +todo: +List<Nat>, +f3: Nat, +few: T.Le(f3, 1n), turn: PT.Turn(3n, todo, Nil{}, Q.nap_of(u, n3), f3),
  room: E.Room(P.len(u), m0, m1, j, tag, z, eo, wait0, 1n, 1n, wait1, 1n, 1n, 1n)) -> OutTo(P.len(u), m0, m1, j, tag, eo, wait0, wait1, f3):
  match u:
    case P.R0{}:
      none_flag(f3, m0, m1, j, tag, z, eo, wait0, wait1, few, room)
    case P.R1{x}:
      (z, (%Equal.sym(Nat, f3, 1n, Tk.awake_one(3n, todo, f3, turn)) : E.Room(1n, m0, m1, j, tag, z, eo, wait0, 1n, 1n, wait1, 1n, 1n, _); room))
    case P.R2{x, y}:
      (z, (%Equal.sym(Nat, f3, 1n, Tk.awake_one(3n, todo, f3, turn)) : E.Room(2n, m0, m1, j, tag, z, eo, wait0, 1n, 1n, wait1, 1n, 1n, _); room))
    case P.R3{x, y, x3}:
      (z, (%Equal.sym(Nat, f3, 1n, Tk.awake_one(3n, todo, f3, turn)) : E.Room(3n, m0, m1, j, tag, z, eo, wait0, 1n, 1n, wait1, 1n, 1n, _); room))

# ---- From the evening to the next evening ----


def state_of(x: W.St, +done: +List<Nat>, +lv: Nat, +now: Nat) -> G.State:
  match x:
    case W.St{+a0, +m0, +p0, +t0, +a1, +m1, +p1, +t1, +b, +u, +low3, +n3, +r, +low4, +n4, +n5, +sold}:
      G.State{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), List.reverse.go(&2, Nat, done, Nil{}), [lv], now, True{}, False{}}

def sold_of(x: W.St) -> Nat:
  match x:
    case W.St{a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5, sold}:
      sold

# h: what is owed, unless the inlet is full.
def Evening(+t: M.Timing, +oa: P.Order2, +ob: P.Order2, +tk: B.Tick, +s: U32, +sf: U32, +f5: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +mid: U32, +k: Nat, +j: Nat, +h: Nat, +base: Nat, +was: Nat, +now: Nat, +re: G.After) -> Type:
  &lv:Nat -> &x:W.St -> &y:W.Gh -> &done:+List<Nat> -> {re == G.After{state_of(x, done, lv, now), sold_of(x)} : G.After} & W.Good(t, o1, v, vf, k, j, Tk.kept(Nat.is_le(5n, lv), h), lv, base, was, x, y, Nil{}, done)

def closed(x: W.St, y: W.Gh, +done: +List<Nat>, +lv: Nat, +t: M.Timing, +oa: P.Order2, +ob: P.Order2, +tk: B.Tick, +s: U32, +sf: U32, +f5: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +mid: U32, +k: Nat, +j: Nat, +h: Nat, +base: Nat, +was: Nat, +now: Nat, good: W.Good(t, o1, v, vf, k, j, Tk.kept(Nat.is_le(5n, lv), h), lv, base, was, x, y, Nil{}, done)) ->
    Evening(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, h, base, was, now, G.close(G.Pour{[lv], W.work(x, Nil{}, done)}, now, False{})):
  match x y:
    case W.St{+a0, +m0, +p0, +t0, +a1, +m1, +p1, +t1, +b, +u, +low3, +n3, +r, +low4, +n4, +n5, +sold} W.Gh{+left0, +wait0, +d0, +c0, +left1, +wait1, +d1, +c1, +e, +eo, +z, +tag, +f0, +f1, +f3, +f4, +h5, +f6}:
      (lv, (W.St{a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5, sold}, (W.Gh{left0, wait0, d0, c0, left1, wait1, d1, c1, e, eo, z, tag, f0, f1, f3, f4, h5, f6}, (done, ({==}, good)))))

def after_turns(+t: M.Timing, +oa: P.Order2, +ob: P.Order2, +tk: B.Tick, +s: U32, +sf: U32, +f5: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +mid: U32, +k: Nat, +j: Nat, +h: Nat, +base: Nat, +was: Nat, +now: Nat, +lv: Nat, +w: G.Work, ended: Lo.Ended(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, Tk.kept(Nat.is_le(5n, lv), h), lv, base, was, w)) -> Evening(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, h, base, was, now, G.close(G.Pour{[lv], w}, now, False{})):
  (+x, more1) = ended
  (+y, more2) = more1
  (+done, more3) = more2
  (its, good) = more3
  %Equal.sym(G.Work, w, W.work(x, Nil{}, done), its) : Evening(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, h, base, was, now, G.close(G.Pour{[lv], _}, now, False{}))
  closed(x, y, done, lv, t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, h, base, was, now, good)

def few_wait(+xs: +List<Nat>, +g0: Nat, +g1: Nat, +g2: Nat, +g3: Nat, +g4: Nat, +g5: Nat, +g6: Nat, +l0: T.Le(g0, 1n), +l1: T.Le(g1, 1n), +l2: T.Le(g2, 1n), +l3: T.Le(g3, 1n), +l4: T.Le(g4, 1n), +l5: T.Le(g5, 1n), +l6: T.Le(g6, 1n),
  +h: T.Le(M.len(xs), Nat.add(g6, Nat.add(g5, Nat.add(g4, Nat.add(g3, Nat.add(g2, Nat.add(g1, Nat.add(g0, 0n))))))))) -> T.Le(Nat.add(M.len(xs), 2n), 28n):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.K{2n}}, T.K{28n}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.K{0n}}}}}}}}}, T.Claim{T.V{7n}, T.K{1n}}, T.Claim{T.V{6n}, T.K{1n}}, T.Claim{T.V{5n}, T.K{1n}}, T.Claim{T.V{4n}, T.K{1n}}, T.Claim{T.V{3n}, T.K{1n}}, T.Claim{T.V{2n}, T.K{1n}}, T.Claim{T.V{1n}, T.K{1n}}], [M.len(xs), g6, g5, g4, g3, g2, g1, g0], (h, (l0, (l1, (l2, (l3, (l4, (l5, (l6, Unit{})))))))), {==})

# At most once each, and nobody else: seven at most.
def most(+i: Nat, +xs: +List<Nat>, +n: Nat, +f: Nat, h: PT.Turn(i, xs, Nil{}, n, f)) -> T.Le(L.count(xs, i), 1n):
  (a, b) = h
  PT.most(i, xs, Nil{}, n, a)

def few_all(+n0: Nat, +n1: Nat, +n2: Nat, +n3: Nat, +n4: Nat, +n5: Nat, +n6: Nat, +f0: Nat, +f1: Nat, +f2: Nat, +f3: Nat, +f4: Nat, +f5: Nat, +f6: Nat, +todo: +List<Nat>, h: U.All([n0, n1, n2, n3, n4, n5, n6], [f0, f1, f2, f3, f4, f5, f6], todo, Nil{})) -> T.Le(Nat.add(M.len(todo), 2n), 28n):
  ((h0, (h1, (h2, (h3, (h4, (h5, (h6, nil))))))), (low, none)) = h
  few_wait(todo, L.count(todo, 0n), L.count(todo, 1n), L.count(todo, 2n), L.count(todo, 3n), L.count(todo, 4n), L.count(todo, 5n), L.count(todo, 6n),
    most(0n, todo, n0, f0, h0), most(1n, todo, n1, f1, h1), most(2n, todo, n2, f2, h2), most(3n, todo, n3, f3, h3), most(4n, todo, n4, f4, h4), most(5n, todo, n5, f5, h5), most(6n, todo, n6, f6, h6),
    U.len_total(todo, 7n, low))


def few_f(+i: Nat, +todo: +List<Nat>, +n: Nat, +f: Nat, h: PT.Turn(i, todo, Nil{}, n, f)) -> T.Le(f, 1n):
  (a, b) = h
  %b : T.Le(_, 1n)
  PT.most(i, todo, Nil{}, n, a)

# All flags are known: the turns.
def after_flags(+t: M.Timing, +oa: P.Order2, +ob: P.Order2, +tk: B.Tick, +s: U32, +sf: U32, +f5: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +mid: U32, +k: Nat, +j: Nat, +h: Nat, +base: Nat, +was: Nat, +now: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +u: P.Ride, +low3: U32, +n3: Nat, +n5: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +e: Nat, +eo: Nat, +z: Nat, +tag: Nat, +f0: Nat, +f1: Nat, +f3: Nat, +h5: Nat, +f6: Nat, +lv2: Nat, +r: P.Ride, +low4: U32, +n4: Nat, +todo: +List<Nat>, +f4: Nat, +fj: {B.fire_of(tk) == Nat.is_eq(j, 0n) : Bool}, +gear: W.Slow(s, o1, gp, v, mid), +fast: W.Fast(sf, o1, gp, vf), +j4: T.Le(j, 4n), +all: U.All([0n, 0n, 60n, Q.nap_of(u, n3), Q.nap_of(r, n4), n5, 0n], [f0, f1, 0n, f3, f4, h5, f6], todo, Nil{}), +is0: {f0 == 1n : Nat}, +is1: {f1 == 1n : Nat}, +g2: Nat, +eg: {g2 == Tk.kept(Nat.is_le(5n, lv2), h) : Nat}, halves: Bi.Halves(k, g2, left0, d0, 1n, left1, d1, 1n, Nat.add(P.len(r), lv2), b, a0, a1, e, f4), +dry: P.Dry(r, f4, lv2),
  +rid: W.Inward(o1, vf, r, e), kept: M.Both(M.Both(S.Paid(k, base, left0, d0, c0), M.Both(C.Wound(t, left0, wait0, p0), T.Le(wait0, 40n))), M.Both(S.Paid(k, base, left1, d1, c1), M.Both(C.Wound(t, left1, wait1, p1), T.Le(wait1, 40n)))), +outs: M.Both(W.Outward(o1, v, u, eo), T.Le(eo, 15n)), out: OutTo(P.len(u), m0, m1, j, tag, eo, wait0, wait1, f3), +sum: T.Le(Nat.add(c0, c1), Nat.add(P.len(u), Nat.add(Nat.add(m0, m1), was)))) -> Evening(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, h, base, was, now, G.close(G.Pour{[lv2], G.run(28n, Q.parts(t, oa, ob, s, sf, f5, al), tk, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), Nil{}, todo, 0n, False{}, False{}})}, now, False{})):
  (s0, s1) = halves
  (kept0, kept1) = kept
  (+z2, room) = out
  after_turns(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, h, base, was, now, lv2, G.run(28n, Q.parts(t, oa, ob, s, sf, f5, al), tk, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), Nil{}, todo, 0n, False{}, False{}}),
    (%eg : Lo.Ended(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, _, lv2, base, was, G.run(28n, Q.parts(t, oa, ob, s, sf, f5, al), tk, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), Nil{}, todo, 0n, False{}, False{}}))
    Lo.loop(28n, todo, W.St{a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5, 0n}, W.Gh{left0, wait0, d0, c0, left1, wait1, d1, c1, e, eo, z2, tag, f0, f1, f3, f4, h5, f6}, t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, g2, lv2, base, was, Nil{}, fj, gear, fast, j4,
      (all, (((%Equal.sym(Nat, f0, 1n, is0) : W.One(t, k, g2, base, Nat.add(P.len(r), lv2), Bool.not(b), a0, p0, left0, wait0, d0, c0, e, _, f4); (s0, kept0)), (%Equal.sym(Nat, f1, 1n, is1) : W.One(t, k, g2, base, Nat.add(P.len(r), lv2), b, a1, p1, left1, wait1, d1, c1, e, _, f4); (s1, kept1))),
        ((rid, dry), (outs, ((%Equal.sym(Nat, f0, 1n, is0) : E.Room(P.len(u), m0, m1, j, tag, z2, eo, wait0, _, _, wait1, f1, f1, f3)
          (%Equal.sym(Nat, f1, 1n, is1) : E.Room(P.len(u), m0, m1, j, tag, z2, eo, wait0, 1n, 1n, wait1, _, _, f3); room)), sum))))),
      (%Equal.sym(Nat, f0, 1n, is0) : T.Le(Nat.add(M.len(todo), Nat.add(_, f1)), 28n)
        (%Equal.sym(Nat, f1, 1n, is1) : T.Le(Nat.add(M.len(todo), Nat.add(1n, _)), 28n); few_all(0n, 0n, 60n, Q.nap_of(u, n3), Q.nap_of(r, n4), n5, 0n, f0, f1, 0n, f3, f4, h5, f6, todo, all))))))

def after_fit(+t: M.Timing, +oa: P.Order2, +ob: P.Order2, +tk: B.Tick, +s: U32, +sf: U32, +f5: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +mid: U32, +k: Nat, +j: Nat, +h: Nat, +base: Nat, +was: Nat, +now: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +u: P.Ride, +low3: U32, +n3: Nat, +n5: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +e: Nat, +eo: Nat, +z: Nat, +tag: Nat, +f0: Nat, +f1: Nat, +f3: Nat, +h5: Nat, +f6: Nat, +lv2: Nat, +r: P.Ride, +low4: U32, +n4: Nat, +todo: +List<Nat>, +f4: Nat, +fj: {B.fire_of(tk) == Nat.is_eq(j, 0n) : Bool}, +gear: W.Slow(s, o1, gp, v, mid), +fast: W.Fast(sf, o1, gp, vf), +j4: T.Le(j, 4n), +all: U.All([0n, 0n, 60n, Q.nap_of(u, n3), Q.nap_of(r, n4), n5, 0n], [f0, f1, 0n, f3, f4, h5, f6], todo, Nil{}), +rid: W.Inward(o1, vf, r, e), +stw: M.Both(Hv(k, left0, d0, left1, d1, b, a0, a1, e, Tk.kept(Nat.is_le(5n, lv2), h), Nat.add(P.len(r), lv2)), Fd.Wet(r, lv2)), kept: M.Both(M.Both(S.Paid(k, base, left0, d0, c0), M.Both(C.Wound(t, left0, wait0, p0), T.Le(wait0, 40n))), M.Both(S.Paid(k, base, left1, d1, c1), M.Both(C.Wound(t, left1, wait1, p1), T.Le(wait1, 40n)))), outs: M.Both(W.Outward(o1, v, u, eo), T.Le(eo, 15n)), room: E.Room(P.len(u), m0, m1, j, tag, z, eo, wait0, 1n, 1n, wait1, 1n, 1n, 1n), +sum: T.Le(Nat.add(c0, c1), Nat.add(P.len(u), Nat.add(Nat.add(m0, m1), was)))) -> Evening(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, h, base, was, now, G.close(G.Pour{[lv2], G.run(28n, Q.parts(t, oa, ob, s, sf, f5, al), tk, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), Nil{}, todo, 0n, False{}, False{}})}, now, False{})):
  +g2 = {Tk.kept(Nat.is_le(5n, lv2), h) : Nat}
  +sd = {belt_flag(r, k, left0, d0, left1, d1, b, a0, a1, e, g2, lv2, n4, todo, f4, few_f(4n, todo, Q.nap_of(r, n4), f4, turn4(0n, 0n, 60n, Q.nap_of(u, n3), Q.nap_of(r, n4), n5, 0n, f0, f1, 0n, f3, f4, h5, f6, todo, Nil{}, all)), turn4(0n, 0n, 60n, Q.nap_of(u, n3), Q.nap_of(r, n4), n5, 0n, f0, f1, 0n, f3, f4, h5, f6, todo, Nil{}, all),
    T.second(Hv(k, left0, d0, left1, d1, b, a0, a1, e, g2, Nat.add(P.len(r), lv2)), Fd.Wet(r, lv2), stw), T.first(Hv(k, left0, d0, left1, d1, b, a0, a1, e, g2, Nat.add(P.len(r), lv2)), Fd.Wet(r, lv2), stw)) : M.Both(Bi.Halves(k, g2, left0, d0, 1n, left1, d1, 1n, Nat.add(P.len(r), lv2), b, a0, a1, e, f4), P.Dry(r, f4, lv2))}
  after_flags(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, h, base, was, now, a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, n5, left0, wait0, d0, c0, left1, wait1, d1, c1, e, eo, z, tag, f0, f1, f3, h5, f6, lv2, r, low4, n4, todo, f4, fj, gear, fast, j4, all, Tk.awake_one(0n, todo, f0, turn0(0n, 0n, 60n, Q.nap_of(u, n3), Q.nap_of(r, n4), n5, 0n, f0, f1, 0n, f3, f4, h5, f6, todo, Nil{}, all)), Tk.awake_one(1n, todo, f1, turn1(0n, 0n, 60n, Q.nap_of(u, n3), Q.nap_of(r, n4), n5, 0n, f0, f1, 0n, f3, f4, h5, f6, todo, Nil{}, all)), g2, {==},
    T.first(Bi.Halves(k, g2, left0, d0, 1n, left1, d1, 1n, Nat.add(P.len(r), lv2), b, a0, a1, e, f4), P.Dry(r, f4, lv2), sd), T.second(Bi.Halves(k, g2, left0, d0, 1n, left1, d1, 1n, Nat.add(P.len(r), lv2), b, a0, a1, e, f4), P.Dry(r, f4, lv2), sd), rid, kept, outs,
    out_flag(u, m0, m1, j, tag, z, eo, wait0, wait1, n3, todo, f3, few_f(3n, todo, Q.nap_of(u, n3), f3, turn3(0n, 0n, 60n, Q.nap_of(u, n3), Q.nap_of(r, n4), n5, 0n, f0, f1, 0n, f3, f4, h5, f6, todo, Nil{}, all)), turn3(0n, 0n, 60n, Q.nap_of(u, n3), Q.nap_of(r, n4), n5, 0n, f0, f1, 0n, f3, f4, h5, f6, todo, Nil{}, all), room), sum)

def after_cap(+t: M.Timing, +oa: P.Order2, +ob: P.Order2, +tk: B.Tick, +s: U32, +sf: U32, +f5: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +mid: U32, +k: Nat, +j: Nat, +h: Nat, +base: Nat, +was: Nat, +now: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +u: P.Ride, +low3: U32, +n3: Nat, +n5: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +e: Nat, +eo: Nat, +z: Nat, +tag: Nat, +f0: Nat, +f1: Nat, +f3: Nat, +h5: Nat, +f6: Nat, +lv: Nat, +r: P.Ride, +low4: U32, +n4: Nat, +todo: +List<Nat>, +f4: Nat, +fj: {B.fire_of(tk) == Nat.is_eq(j, 0n) : Bool}, +gear: W.Slow(s, o1, gp, v, mid), +fast: W.Fast(sf, o1, gp, vf), +j4: T.Le(j, 4n), +all: U.All([0n, 0n, 60n, Q.nap_of(u, n3), Q.nap_of(r, n4), n5, 0n], [f0, f1, 0n, f3, f4, h5, f6], todo, Nil{}), +rid: W.Inward(o1, vf, r, e), st: Hv(k, left0, d0, left1, d1, b, a0, a1, e, h, Nat.add(P.len(r), lv)), wet: Fd.Wet(r, lv), kept: M.Both(M.Both(S.Paid(k, base, left0, d0, c0), M.Both(C.Wound(t, left0, wait0, p0), T.Le(wait0, 40n))), M.Both(S.Paid(k, base, left1, d1, c1), M.Both(C.Wound(t, left1, wait1, p1), T.Le(wait1, 40n)))), outs: M.Both(W.Outward(o1, v, u, eo), T.Le(eo, 15n)), room: E.Room(P.len(u), m0, m1, j, tag, z, eo, wait0, 1n, 1n, wait1, 1n, 1n, 1n), +sum: T.Le(Nat.add(c0, c1), Nat.add(P.len(u), Nat.add(Nat.add(m0, m1), was))), fit: Tk.Capped(lv)) ->
    Evening(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, h, base, was, now, G.close(G.Pour{[Nat.min(lv, 5n)], G.run(28n, Q.parts(t, oa, ob, s, sf, f5, al), tk, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), Nil{}, todo, 0n, False{}, False{}})}, now, False{})):
  (+lv2, both) = fit
  (its, or) = both
  %Equal.sym(Nat, Nat.min(lv, 5n), lv2, its) : Evening(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, h, base, was, now, G.close(G.Pour{[_], G.run(28n, Q.parts(t, oa, ob, s, sf, f5, al), tk, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), Nil{}, todo, 0n, False{}, False{}})}, now, False{}))
  after_fit(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, h, base, was, now, a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, n5, left0, wait0, d0, c0, left1, wait1, d1, c1, e, eo, z, tag, f0, f1, f3, h5, f6, lv2, r, low4, n4, todo, f4, fj, gear, fast, j4, all, rid, fit_stock(r, k, left0, d0, left1, d1, b, a0, a1, e, h, lv, lv2, wet, st, or), kept, outs, room, sum)

def after_feed(+t: M.Timing, +oa: P.Order2, +ob: P.Order2, +tk: B.Tick, +s: U32, +sf: U32, +f5: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +mid: U32, +k: Nat, +j: Nat, +h: Nat, +base: Nat, +was: Nat, +now: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +u: P.Ride, +low3: U32, +n3: Nat, +n5: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +e: Nat, +eo: Nat, +z: Nat, +tag: Nat, +f0: Nat, +f1: Nat, +f3: Nat, +h5: Nat, +f6: Nat, +rr: P.Ride, +ww: U32, +nn: Nat, +todo0: +List<Nat>, +f: G.Fill, +fj: {B.fire_of(tk) == Nat.is_eq(j, 0n) : Bool}, +gear: W.Slow(s, o1, gp, v, mid), +fast: W.Fast(sf, o1, gp, vf), +j4: T.Le(j, 4n), kept: M.Both(M.Both(S.Paid(k, base, left0, d0, c0), M.Both(C.Wound(t, left0, wait0, p0), T.Le(wait0, 40n))), M.Both(S.Paid(k, base, left1, d1, c1), M.Both(C.Wound(t, left1, wait1, p1), T.Le(wait1, 40n)))), outs: M.Both(W.Outward(o1, v, u, eo), T.Le(eo, 15n)), room: E.Room(P.len(u), m0, m1, j, tag, z, eo, wait0, 1n, 1n, wait1, 1n, 1n, 1n), +sum: T.Le(Nat.add(c0, c1), Nat.add(P.len(u), Nat.add(Nat.add(m0, m1), was))),
  poured: F2.Poured(t, oa, ob, tk, s, sf, f5, al, o1, gp, vf, k, a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, n5, left0, d0, left1, d1, e, f0, f1, f3, h5, f6, h, f)) -> Evening(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, h, base, was, now, G.close(G.ran(Q.parts(t, oa, ob, s, sf, f5, al), tk, G.absorb(G.capped(1n, f), G.Pour{Nil{}, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, rr, ww, nn, n5), Nil{}, todo0, 0n, False{}, False{}}})), now, False{})):
  (+lv, q1) = poured
  (+ct, q2) = q1
  (+r, q3) = q2
  (+low4, q4) = q3
  (+n4, q5) = q4
  (+todo, q6) = q5
  (+f4, q7) = q6
  (its, both) = q7
  (all, (st, (rid, wet))) = both
  %Equal.sym(G.Fill, f, G.Fill{lv, ct, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), Nil{}, todo, 0n, False{}, False{}}}, its) : Evening(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, h, base, was, now, G.close(G.ran(Q.parts(t, oa, ob, s, sf, f5, al), tk, G.absorb(G.capped(1n, _), G.Pour{Nil{}, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, rr, ww, nn, n5), Nil{}, todo0, 0n, False{}, False{}}})), now, False{}))
  after_cap(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, h, base, was, now, a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, n5, left0, wait0, d0, c0, left1, wait1, d1, c1, e, eo, z, tag, f0, f1, f3, h5, f6, lv, r, low4, n4, todo, f4, fj, gear, fast, j4, all, rid, st, wet, kept, outs, room, sum, Tk.cap_at(lv))

# ---- The tick ----


def zeros_of(+a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +u: P.Ride, +low3: U32, +n3: Nat, +r: P.Ride, +low4: U32, +n4: Nat, +n5: Nat, +sold: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +e: Nat, +eo: Nat, +z: Nat, +tag: Nat, +f0: Nat, +f1: Nat, +f3: Nat, +f4: Nat, +h5: Nat, +f6: Nat, o: U.Over([0n, 0n, 60n, Q.nap_of(u, n3), Q.nap_of(r, n4), n5, 0n], [f0, f1, 0n, f3, f4, h5, f6])) -> M.Both({0n == f0 : Nat}, M.Both({0n == f1 : Nat}, M.Both({0n == f3 : Nat}, {0n == f4 : Nat}))):
  (z0, (z1, (z2, (z3, (z4, more))))) = o
  (z0, (z1, (z3, z4)))

def zeros(+a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +u: P.Ride, +low3: U32, +n3: Nat, +r: P.Ride, +low4: U32, +n4: Nat, +n5: Nat, +sold: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +e: Nat, +eo: Nat, +z: Nat, +tag: Nat, +f0: Nat, +f1: Nat, +f3: Nat, +f4: Nat, +h5: Nat, +f6: Nat, +done: +List<Nat>, all: U.All([0n, 0n, 60n, Q.nap_of(u, n3), Q.nap_of(r, n4), n5, 0n], [f0, f1, 0n, f3, f4, h5, f6], Nil{}, done)) -> M.Both({0n == f0 : Nat}, M.Both({0n == f1 : Nat}, M.Both({0n == f3 : Nat}, {0n == f4 : Nat}))):
  zeros_of(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5, sold, left0, wait0, d0, c0, left1, wait1, d1, c1, e, eo, z, tag, f0, f1, f3, f4, h5, f6, U.over([0n, 0n, 60n, Q.nap_of(u, n3), Q.nap_of(r, n4), n5, 0n], [f0, f1, 0n, f3, f4, h5, f6], done, all))

# The sorter's own number is never listed.
def none_two(c: Nat, +e: {Nat.add(c, 1n) == 1n : Nat}) -> {0n == c : Nat}:
  match c:
    case 0n:
      {==}
    case 1n:
      Empty.absurd({0n == 1n : Nat}, A.true_false(Equal.cong(Nat, Bool, w => Bool.not(Nat.is_le(w, 1n)), 2n, 1n, e)))
    case 2n+x:
      Empty.absurd({0n == 2n+x : Nat}, A.true_false(Equal.cong(Nat, Bool, w => Bool.not(Nat.is_le(w, 1n)), 2n+Nat.add(x, 1n), 1n, e)))

def sorter_off_by(+n3: Nat, +n4: Nat, +n5: Nat, +todo: +List<Nat>, +c0: Nat, +c1: Nat, +c2: Nat, +c3: Nat, +c4: Nat, +c5: Nat, +c6: Nat, +e: {0n == c2 : Nat}, h: U.All([0n, 0n, 60n, n3, n4, n5, 0n], [c0, c1, c2, c3, c4, c5, c6], todo, Nil{})) -> U.All([0n, 0n, 60n, n3, n4, n5, 0n], [c0, c1, 0n, c3, c4, c5, c6], todo, Nil{}):
  %Equal.sym(Nat, 0n, c2, e) : U.All([0n, 0n, 60n, n3, n4, n5, 0n], [c0, c1, _, c3, c4, c5, c6], todo, Nil{})
  h

def turn2(+n3: Nat, +n4: Nat, +n5: Nat, +todo: +List<Nat>, +c0: Nat, +c1: Nat, +c2: Nat, +c3: Nat, +c4: Nat, +c5: Nat, +c6: Nat, h: U.All([0n, 0n, 60n, n3, n4, n5, 0n], [c0, c1, c2, c3, c4, c5, c6], todo, Nil{})) -> {0n == c2 : Nat}:
  ((h0, (h1, ((a, b), more))), low) = h
  (%b : {0n == _ : Nat}; none_two(L.count(todo, 2n), a))

def sorter_off(+n3: Nat, +n4: Nat, +n5: Nat, +todo: +List<Nat>, +c0: Nat, +c1: Nat, +c2: Nat, +c3: Nat, +c4: Nat, +c5: Nat, +c6: Nat, +h: U.All([0n, 0n, 60n, n3, n4, n5, 0n], [c0, c1, c2, c3, c4, c5, c6], todo, Nil{})) -> U.All([0n, 0n, 60n, n3, n4, n5, 0n], [c0, c1, 0n, c3, c4, c5, c6], todo, Nil{}):
  sorter_off_by(n3, n4, n5, todo, c0, c1, c2, c3, c4, c5, c6, turn2(n3, n4, n5, todo, c0, c1, c2, c3, c4, c5, c6, h), h)


def idle_halves(+k: Nat, +g: Nat, +left0: Nat, +d0: Nat, +f0: Nat, +left1: Nat, +d1: Nat, +f1: Nat, +m: Nat, +b: Bool, +a0: Nat, +a1: Nat, +e: Nat, +f4: Nat, +z0: {0n == f0 : Nat}, +z1: {0n == f1 : Nat}, +z4: {0n == f4 : Nat}, st: Bi.Halves(k, g, left0, d0, f0, left1, d1, f1, m, b, a0, a1, e, f4)) ->
    Bi.Halves(k, g, left0, d0, 0n, left1, d1, 0n, m, b, a0, a1, e, 0n):
  %Equal.sym(Nat, 0n, f0, z0) : Bi.Halves(k, g, left0, d0, _, left1, d1, 0n, m, b, a0, a1, e, 0n)
  %Equal.sym(Nat, 0n, f1, z1) : Bi.Halves(k, g, left0, d0, f0, left1, d1, _, m, b, a0, a1, e, 0n)
  %Equal.sym(Nat, 0n, f4, z4) : Bi.Halves(k, g, left0, d0, f0, left1, d1, f1, m, b, a0, a1, e, _)
  st

def idle_room(+n: Nat, +m0: Nat, +m1: Nat, +j: Nat, +tag: Nat, +z: Nat, +eo: Nat, +wait0: Nat, +wait1: Nat, +f0: Nat, +f1: Nat, +f3: Nat, +z0: {0n == f0 : Nat}, +z1: {0n == f1 : Nat}, +z3: {0n == f3 : Nat}, h: E.Room(n, m0, m1, j, tag, z, eo, wait0, f0, f0, wait1, f1, f1, f3)) -> E.Room(n, m0, m1, j, tag, z, eo, wait0, 0n, 0n, wait1, 0n, 0n, 0n):
  %Equal.sym(Nat, 0n, f0, z0) : E.Room(n, m0, m1, j, tag, z, eo, wait0, _, _, wait1, 0n, 0n, 0n)
  %Equal.sym(Nat, 0n, f1, z1) : E.Room(n, m0, m1, j, tag, z, eo, wait0, f0, f0, wait1, _, _, 0n)
  %Equal.sym(Nat, 0n, f3, z3) : E.Room(n, m0, m1, j, tag, z, eo, wait0, f0, f0, wait1, f1, f1, _)
  h


# g: what is owed before the tick, h: after it, unless the inlet is full then. x: what the tick asks of each press.
def tick_ok(+yes: Bool, +clock: Nat, +warm: Bool, +gauge: Nat, +t: M.Timing, +oa: P.Order2, +ob: P.Order2, +s: U32, +sf: U32, +f5: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +mid: U32, +k: Nat, +g: Nat, +h: Nat, +x: Nat, +l: Nat, +base: Nat, +was: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +u: P.Ride, +low3: U32, +n3: Nat, +r: P.Ride, +low4: U32, +n4: Nat, +n5: Nat, +sold: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +e: Nat, +eo: Nat, +z: Nat, +tag: Nat, +f0: Nat, +f1: Nat, +f3: Nat, +f4: Nat, +h5: Nat, +f6: Nat, +done: +List<Nat>, +gear: W.Slow(s, o1, gp, v, mid), +fast: W.Fast(sf, o1, gp, vf),
  +hc: T.Le(clock, 19n), +hx: T.Le(x, Nat.mul(1n, k)), +hg: T.Le(g, Nat.mul(45n, k)), +owe: Owes(yes, k, x, g, h), good: W.Good(t, o1, v, vf, k, left_of(clock), g, l, base, was, W.St{a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5, sold}, W.Gh{left0, wait0, d0, c0, left1, wait1, d1, c1, e, eo, z, tag, f0, f1, f3, f4, h5, f6}, Nil{}, done)) ->
    Evening(t, oa, ob, B.tick_of(B.later(clock), warm), s, sf, f5, al, o1, gp, v, vf, mid, k, E.later(left_of(clock)), h, Nat.add(base, x), Nat.add(sold, was), B.later(clock), G.tick(G.Plant{Q.parts(t, oa, ob, s, sf, f5, al), [G.Feed{Some{4n}, Game.South{}, 5n, 1n, R.Rate{M.ones(yes), 0n}}], gauge}, G.State{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), List.reverse.go(&2, Nat, done, Nil{}), [l], clock, warm, False{}})):
  (all_, (((s0, (paid0, (wound0, w0))), (s1, (paid1, (wound1, w1)))), ((rid, dry), (outs, (room, sum))))) = good
  +all = {all_ : U.All([0n, 0n, 60n, Q.nap_of(u, n3), Q.nap_of(r, n4), n5, 0n], [f0, f1, 0n, f3, f4, h5, f6], Nil{}, done)}
  +zs = {zeros(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5, sold, left0, wait0, d0, c0, left1, wait1, d1, c1, e, eo, z, tag, f0, f1, f3, f4, h5, f6, done, all) : M.Both({0n == f0 : Nat}, M.Both({0n == f1 : Nat}, M.Both({0n == f3 : Nat}, {0n == f4 : Nat})))}
  +ck = {clock_on(clock, warm, hc) : ClockOk(clock, warm)}
  after_feed(t, oa, ob, B.tick_of(B.later(clock), warm), s, sf, f5, al, o1, gp, v, vf, mid, k, E.later(left_of(clock)), h, Nat.add(base, x), Nat.add(sold, was), B.later(clock), a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, n5, left0, wait0, Nat.add(d0, x), c0, left1, wait1, Nat.add(d1, x), c1, e, eo, z, tag,
    L.count(List.reverse.go(&2, Nat, done, Nil{}), 0n), L.count(List.reverse.go(&2, Nat, done, Nil{}), 1n), L.count(List.reverse.go(&2, Nat, done, Nil{}), 3n), L.count(List.reverse.go(&2, Nat, done, Nil{}), 5n), L.count(List.reverse.go(&2, Nat, done, Nil{}), 6n), r, low4, n4, List.reverse.go(&2, Nat, done, Nil{}),
    G.fill.go(6n, Q.parts(t, oa, ob, s, sf, f5, al), B.tick_of(B.later(clock), warm), Some{4n}, Game.South{}, 5n, 1n, 1n, G.Fill{Nat.add(M.ones(yes), l), 0n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), Nil{}, List.reverse.go(&2, Nat, done, Nil{}), 0n, False{}, False{}}}),
    T.first({B.fire_of(B.tick_of(B.later(clock), warm)) == Nat.is_eq(E.later(left_of(clock)), 0n) : Bool}, {E.later(left_of(clock)) == left_of(B.later(clock)) : Nat}, T.first(M.Both({B.fire_of(B.tick_of(B.later(clock), warm)) == Nat.is_eq(E.later(left_of(clock)), 0n) : Bool}, {E.later(left_of(clock)) == left_of(B.later(clock)) : Nat}), M.Both(T.Le(E.later(left_of(clock)), 4n), T.Le(B.later(clock), 19n)), ck)), gear, fast,
    T.first(T.Le(E.later(left_of(clock)), 4n), T.Le(B.later(clock), 19n), T.second(M.Both({B.fire_of(B.tick_of(B.later(clock), warm)) == Nat.is_eq(E.later(left_of(clock)), 0n) : Bool}, {E.later(left_of(clock)) == left_of(B.later(clock)) : Nat}), M.Both(T.Le(E.later(left_of(clock)), 4n), T.Le(B.later(clock), 19n)), ck)),
    ((S.paid_day(k, base, left0, d0, x, c0, paid0), (wound0, w0)), (S.paid_day(k, base, left1, d1, x, c1, paid1), (wound1, w1))), outs,
    E.dawns(P.len(u), m0, m1, left_of(clock), tag, z, eo, wait0, wait1,
      idle_room(P.len(u), m0, m1, left_of(clock), tag, z, eo, wait0, wait1, f0, f1, f3, T.first({0n == f0 : Nat}, M.Both({0n == f1 : Nat}, M.Both({0n == f3 : Nat}, {0n == f4 : Nat})), zs), T.first({0n == f1 : Nat}, M.Both({0n == f3 : Nat}, {0n == f4 : Nat}), T.second({0n == f0 : Nat}, M.Both({0n == f1 : Nat}, M.Both({0n == f3 : Nat}, {0n == f4 : Nat})), zs)), T.first({0n == f3 : Nat}, {0n == f4 : Nat}, T.second({0n == f1 : Nat}, M.Both({0n == f3 : Nat}, {0n == f4 : Nat}), T.second({0n == f0 : Nat}, M.Both({0n == f1 : Nat}, M.Both({0n == f3 : Nat}, {0n == f4 : Nat})), zs))), room)), sum,
    F2.fills(t, oa, ob, B.tick_of(B.later(clock), warm), s, sf, f5, al, o1, gp, vf, k, a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, n5, left0, Nat.add(d0, x), left1, Nat.add(d1, x), e,
      L.count(List.reverse.go(&2, Nat, done, Nil{}), 0n), L.count(List.reverse.go(&2, Nat, done, Nil{}), 1n), L.count(List.reverse.go(&2, Nat, done, Nil{}), 3n), L.count(List.reverse.go(&2, Nat, done, Nil{}), 5n), L.count(List.reverse.go(&2, Nat, done, Nil{}), 6n), h, r, low4, n4, List.reverse.go(&2, Nat, done, Nil{}), Nat.add(M.ones(yes), l), L.count(List.reverse.go(&2, Nat, done, Nil{}), 4n), fast,
      sorter_off(Q.nap_of(u, n3), Q.nap_of(r, n4), n5, List.reverse.go(&2, Nat, done, Nil{}), L.count(List.reverse.go(&2, Nat, done, Nil{}), 0n), L.count(List.reverse.go(&2, Nat, done, Nil{}), 1n), L.count(List.reverse.go(&2, Nat, done, Nil{}), 2n), L.count(List.reverse.go(&2, Nat, done, Nil{}), 3n), L.count(List.reverse.go(&2, Nat, done, Nil{}), 4n), L.count(List.reverse.go(&2, Nat, done, Nil{}), 5n), L.count(List.reverse.go(&2, Nat, done, Nil{}), 6n), U.again([0n, 0n, 60n, Q.nap_of(u, n3), Q.nap_of(r, n4), n5, 0n], [f0, f1, 0n, f3, f4, h5, f6], done, all)),
      halves_day(yes, k, g, h, x, P.len(r), l, b, a0, a1, left0, d0, left1, d1, e, hx, hg, owe, idle_halves(k, g, left0, d0, f0, left1, d1, f1, Nat.add(P.len(r), l), b, a0, a1, e, f4, T.first({0n == f0 : Nat}, M.Both({0n == f1 : Nat}, M.Both({0n == f3 : Nat}, {0n == f4 : Nat})), zs), T.first({0n == f1 : Nat}, M.Both({0n == f3 : Nat}, {0n == f4 : Nat}), T.second({0n == f0 : Nat}, M.Both({0n == f1 : Nat}, M.Both({0n == f3 : Nat}, {0n == f4 : Nat})), zs)), T.second({0n == f3 : Nat}, {0n == f4 : Nat}, T.second({0n == f1 : Nat}, M.Both({0n == f3 : Nat}, {0n == f4 : Nat}), T.second({0n == f0 : Nat}, M.Both({0n == f1 : Nat}, M.Both({0n == f3 : Nat}, {0n == f4 : Nat})), zs))), (s0, s1))), rid))
