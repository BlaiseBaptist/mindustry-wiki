import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as D
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Law.bend as L
import ./Machine.bend as M
import ./PressOrder.bend as O
import ./PressSeats.bend as U
import ./PulvClock.bend as C
import ./PulvExit.bend as E
import ./PulvLane.bend as La
import ./PulvOne.bend as P
import ./PulvSplit.bend as X
import ./PulvSums.bend as S
import ./Timing.bend as T
import ./PulvPair.bend as Q
import ./PulvTwin.bend as W
import ./PulvBring.bend as Bi
import ./PulvFeed.bend as Fd
import ./PulvFeed2.bend as F2
import ./PulvLoop2.bend as Lo
import ./PulvTick.bend as Tk
import ./Rate.bend as R
import ./PressTurns.bend as PT

# A whole tick of the print of PulvPair. Written by explore/pulver/proof/pre.py from tick2.src,
# after PressTick2 of claude/bend2-graphite.


# ---- The clock ----

# Ticks until the pulverizers hand out: every fifth tick.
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

# ---- What the supply owes ----

# g before, h after: twice x is owed more, and a scrap that came less.
def Owes(b: Bool, +k: Nat, +x: Nat, +g: Nat, +h: Nat) -> Data:
  match b:
    case True{}:
      T.Le(Nat.add(g, Nat.mul(2n, x)), Nat.add(h, Nat.mul(40n, k)))
    case False{}:
      T.Le(Nat.add(g, Nat.mul(2n, x)), h)

def halves_day(yes: Bool, +k: Nat, +g: Nat, +h: Nat, +x: Nat, +n: Nat, +l: Nat, +b: Bool, +a0: Nat, +a1: Nat, +wait0: Nat, +d0: Nat, +wait1: Nat, +d1: Nat, +e: Nat, +hx: T.Le(x, Nat.mul(1n, k)), +hg: T.Le(g, Nat.mul(40n, k)),
  +owe: Owes(yes, k, x, g, h), st: Bi.Halves(k, g, wait0, d0, 0n, wait1, d1, 0n, Nat.add(n, l), b, a0, a1, e, 0n)) -> Bi.Halves(k, h, wait0, Nat.add(d0, x), 1n, wait1, Nat.add(d1, x), 1n, Nat.add(n, Nat.add(M.ones(yes), l)), b, a0, a1, e, 1n):
  match yes:
    case True{}:
      (s0, s1) = st
      %Equal.sym(Nat, Nat.add(n, 1n+l), 1n+Nat.add(n, l), A.add_succ(n, l)) : Bi.Halves(k, h, wait0, Nat.add(d0, x), 1n, wait1, Nat.add(d1, x), 1n, _, b, a0, a1, e, 1n)
      (X.comes(k, g, h, x, Nat.add(n, l), Bool.not(b), a0, wait0, d0, e, hx, hg, owe, s0), X.comes(k, g, h, x, Nat.add(n, l), b, a1, wait1, d1, e, hx, hg, owe, s1))
    case False{}:
      (s0, s1) = st
      (X.rests(k, g, h, x, Nat.add(n, l), Bool.not(b), a0, wait0, d0, e, hx, hg, owe, s0), X.rests(k, g, h, x, Nat.add(n, l), b, a1, wait1, d1, e, hx, hg, owe, s1))

def Hv(+k: Nat, +wait0: Nat, +d0: Nat, +wait1: Nat, +d1: Nat, +b: Bool, +a0: Nat, +a1: Nat, +e: Nat, +g: Nat, +m: Nat) -> Data:
  Bi.Halves(k, g, wait0, d0, 1n, wait1, d1, 1n, m, b, a0, a1, e, 1n)

def full_both(+k: Nat, +wait0: Nat, +d0: Nat, +wait1: Nat, +d1: Nat, +b: Bool, +a0: Nat, +a1: Nat, +e: Nat, +h: Nat, +q: Nat, +n: Nat, st: Hv(k, wait0, d0, wait1, d1, b, a0, a1, e, h, 6n+q)) -> Hv(k, wait0, d0, wait1, d1, b, a0, a1, e, 0n, 6n+n):
  (s0, s1) = st
  (X.brims(k, h, q, n, Bool.not(b), a0, wait0, d0, e, s0), X.brims(k, h, q, n, b, a1, wait1, d1, e, s1))

def full_stock(r: P.Ride, +k: Nat, +wait0: Nat, +d0: Nat, +wait1: Nat, +d1: Nat, +b: Bool, +a0: Nat, +a1: Nat, +e: Nat, +h: Nat, +q: Nat, wet: Fd.Wet(r, 5n+q), st: Hv(k, wait0, d0, wait1, d1, b, a0, a1, e, h, Nat.add(P.len(r), 5n+q))) -> M.Both(Hv(k, wait0, d0, wait1, d1, b, a0, a1, e, 0n, Nat.add(P.len(r), 5n)), Fd.Wet(r, 5n)):
  match r:
    case P.R0{}:
      Empty.absurd(M.Both(Hv(k, wait0, d0, wait1, d1, b, a0, a1, e, 0n, 5n), {5n == 0n : Nat}), A.succ_zero(4n+q, wet))
    case P.R1{x}:
      (full_both(k, wait0, d0, wait1, d1, b, a0, a1, e, h, q, 0n, st), Unit{})
    case P.R2{x, y}:
      (full_both(k, wait0, d0, wait1, d1, b, a0, a1, e, h, 1n+q, 1n, st), Unit{})
    case P.R3{x, y, z}:
      (full_both(k, wait0, d0, wait1, d1, b, a0, a1, e, h, 2n+q, 2n, st), Unit{})

def fit_stock(+r: P.Ride, +k: Nat, +wait0: Nat, +d0: Nat, +wait1: Nat, +d1: Nat, +b: Bool, +a0: Nat, +a1: Nat, +e: Nat, +h: Nat, +lv: Nat, +lv2: Nat, wet: Fd.Wet(r, lv), st: Hv(k, wait0, d0, wait1, d1, b, a0, a1, e, h, Nat.add(P.len(r), lv)),
  or: ({lv == lv2 : Nat} & {Nat.is_le(5n, lv2) == False{} : Bool}) | (&q:Nat -> {lv == 5n+q : Nat} & {lv2 == 5n : Nat})) -> M.Both(Hv(k, wait0, d0, wait1, d1, b, a0, a1, e, Tk.kept(Nat.is_le(5n, lv2), h), Nat.add(P.len(r), lv2)), Fd.Wet(r, lv2)):
  match or:
    case Inl{both}:
      (+same, no) = both
      %Equal.sym(Bool, Nat.is_le(5n, lv2), False{}, no) : M.Both(Hv(k, wait0, d0, wait1, d1, b, a0, a1, e, Tk.kept(_, h), Nat.add(P.len(r), lv2)), Fd.Wet(r, lv2))
      ((%same : Hv(k, wait0, d0, wait1, d1, b, a0, a1, e, h, Nat.add(P.len(r), _)); st), (%same : Fd.Wet(r, _); wet))
    case Inr{more}:
      (+q, both) = more
      (+big, five) = both
      %Equal.sym(Nat, lv2, 5n, five) : M.Both(Hv(k, wait0, d0, wait1, d1, b, a0, a1, e, Tk.kept(Nat.is_le(5n, _), h), Nat.add(P.len(r), _)), Fd.Wet(r, _))
      full_stock(r, k, wait0, d0, wait1, d1, b, a0, a1, e, h, q, (%big : Fd.Wet(r, _); wet), (%big : Hv(k, wait0, d0, wait1, d1, b, a0, a1, e, h, Nat.add(P.len(r), _)); st))

# ---- Whoever is awake has its turn ----

def turn0(+n0: Nat, +n1: Nat, +n2: Nat, +n3: Nat, +n4: Nat, +n5: Nat, +n6: Nat, +n7: Nat, +f0: Nat, +f1: Nat, +f2: Nat, +f3: Nat, +f4: Nat, +f5: Nat, +f6: Nat, +f7: Nat, +todo: +List<Nat>, +done: +List<Nat>, h: U.All([n0, n1, n2, n3, n4, n5, n6, n7], [f0, f1, f2, f3, f4, f5, f6, f7], todo, done)) -> PT.Turn(0n, todo, done, n0, f0):
  ((h0, more), low) = h
  h0

def turn1(+n0: Nat, +n1: Nat, +n2: Nat, +n3: Nat, +n4: Nat, +n5: Nat, +n6: Nat, +n7: Nat, +f0: Nat, +f1: Nat, +f2: Nat, +f3: Nat, +f4: Nat, +f5: Nat, +f6: Nat, +f7: Nat, +todo: +List<Nat>, +done: +List<Nat>, h: U.All([n0, n1, n2, n3, n4, n5, n6, n7], [f0, f1, f2, f3, f4, f5, f6, f7], todo, done)) -> PT.Turn(1n, todo, done, n1, f1):
  ((h0, (h1, more)), low) = h
  h1

def turn4(+n0: Nat, +n1: Nat, +n2: Nat, +n3: Nat, +n4: Nat, +n5: Nat, +n6: Nat, +n7: Nat, +f0: Nat, +f1: Nat, +f2: Nat, +f3: Nat, +f4: Nat, +f5: Nat, +f6: Nat, +f7: Nat, +todo: +List<Nat>, +done: +List<Nat>, h: U.All([n0, n1, n2, n3, n4, n5, n6, n7], [f0, f1, f2, f3, f4, f5, f6, f7], todo, done)) -> PT.Turn(4n, todo, done, n4, f4):
  ((h0, (h1, (h2, (h3, (h4, more))))), low) = h
  h4

def turn5(+n0: Nat, +n1: Nat, +n2: Nat, +n3: Nat, +n4: Nat, +n5: Nat, +n6: Nat, +n7: Nat, +f0: Nat, +f1: Nat, +f2: Nat, +f3: Nat, +f4: Nat, +f5: Nat, +f6: Nat, +f7: Nat, +todo: +List<Nat>, +done: +List<Nat>, h: U.All([n0, n1, n2, n3, n4, n5, n6, n7], [f0, f1, f2, f3, f4, f5, f6, f7], todo, done)) -> PT.Turn(5n, todo, done, n5, f5):
  ((h0, (h1, (h2, (h3, (h4, (h5, more)))))), low) = h
  h5

def dry_flag(f4: Nat, +k: Nat, +wait0: Nat, +d0: Nat, +wait1: Nat, +d1: Nat, +b: Bool, +a0: Nat, +a1: Nat, +e: Nat, +g: Nat, +l: Nat, +few: T.Le(f4, 1n), +wet: {l == 0n : Nat}, st: Hv(k, wait0, d0, wait1, d1, b, a0, a1, e, g, l)) -> M.Both(Bi.Halves(k, g, wait0, d0, 1n, wait1, d1, 1n, l, b, a0, a1, e, f4), P.Dry(P.R0{}, f4, l)):
  match f4:
    case 0n:
      (Bi.dries(k, g, wait0, d0, 1n, wait1, d1, 1n, l, b, a0, a1, e, wet, st), Unit{})
    case 1n:
      (st, wet)
    case 2n+x:
      Empty.absurd(M.Both(Bi.Halves(k, g, wait0, d0, 1n, wait1, d1, 1n, l, b, a0, a1, e, 2n+x), P.Dry(P.R0{}, 2n+x, l)), M.clash(few))

def belt_flag(r: P.Ride, +k: Nat, +wait0: Nat, +d0: Nat, +wait1: Nat, +d1: Nat, +b: Bool, +a0: Nat, +a1: Nat, +e: Nat, +g: Nat, +l: Nat, +n4: Nat, +todo: +List<Nat>, +f4: Nat, +few: T.Le(f4, 1n), turn: PT.Turn(4n, todo, Nil{}, Q.nap_of(r, n4), f4),
  wet: Fd.Wet(r, l), +st: Hv(k, wait0, d0, wait1, d1, b, a0, a1, e, g, Nat.add(P.len(r), l))) -> M.Both(Bi.Halves(k, g, wait0, d0, 1n, wait1, d1, 1n, Nat.add(P.len(r), l), b, a0, a1, e, f4), P.Dry(r, f4, l)):
  match r:
    case P.R0{}:
      dry_flag(f4, k, wait0, d0, wait1, d1, b, a0, a1, e, g, l, few, wet, st)
    case P.R1{x}:
      ((%Equal.sym(Nat, f4, 1n, Tk.awake_one(4n, todo, f4, turn)) : Bi.Halves(k, g, wait0, d0, 1n, wait1, d1, 1n, Nat.add(1n, l), b, a0, a1, e, _); st), Unit{})
    case P.R2{x, y}:
      ((%Equal.sym(Nat, f4, 1n, Tk.awake_one(4n, todo, f4, turn)) : Bi.Halves(k, g, wait0, d0, 1n, wait1, d1, 1n, Nat.add(2n, l), b, a0, a1, e, _); st), Unit{})
    case P.R3{x, y, z}:
      ((%Equal.sym(Nat, f4, 1n, Tk.awake_one(4n, todo, f4, turn)) : Bi.Halves(k, g, wait0, d0, 1n, wait1, d1, 1n, Nat.add(3n, l), b, a0, a1, e, _); st), Unit{})

# The belt out, if it is empty and asleep, does what it would do in its turn.
def OutTo(+c5: Nat, +m0: Nat, +m1: Nat, +j: Nat, +tag: Nat, +wait0: Nat, +wait1: Nat, +f5: Nat) -> Type:
  &z2:Nat -> E.Room(c5, m0, m1, j, tag, z2, wait0, 1n, 1n, wait1, 1n, 1n, f5)

def none_flag(f5: Nat, +m0: Nat, +m1: Nat, +j: Nat, +tag: Nat, +z: Nat, +wait0: Nat, +wait1: Nat, +few: T.Le(f5, 1n), +j4: T.Le(j, 4n), room: E.Room(0n, m0, m1, j, tag, z, wait0, 1n, 1n, wait1, 1n, 1n, 1n)) -> OutTo(0n, m0, m1, j, tag, wait0, wait1, f5):
  match f5:
    case 0n:
      (A.pred(z), E.on(0n, m0, m1, z, j, tag, wait0, 1n, 1n, wait1, 1n, 1n, j4, room))
    case 1n:
      (z, room)
    case 2n+x:
      Empty.absurd(OutTo(0n, m0, m1, j, tag, wait0, wait1, 2n+x), M.clash(few))

def out_flag(u: P.Ride, +m0: Nat, +m1: Nat, +j: Nat, +tag: Nat, +z: Nat, +wait0: Nat, +wait1: Nat, +c5: Nat, +o1: U32, +v: Nat, +v1: Nat, +v2: Nat, +v4: Nat, +n5: Nat, +todo: +List<Nat>, +f5: Nat, +few: T.Le(f5, 1n), +j4: T.Le(j, 4n), turn: PT.Turn(5n, todo, Nil{}, Q.nap_of(u, n5), f5),
  lane: La.Lane(o1, v, v1, v2, v4, u, c5), +room: E.Room(c5, m0, m1, j, tag, z, wait0, 1n, 1n, wait1, 1n, 1n, 1n)) -> OutTo(c5, m0, m1, j, tag, wait0, wait1, f5):
  match u:
    case P.R0{}:
      +none = {lane : {c5 == 0n : Nat}}
      %Equal.sym(Nat, c5, 0n, none) : OutTo(_, m0, m1, j, tag, wait0, wait1, f5)
      none_flag(f5, m0, m1, j, tag, z, wait0, wait1, few, j4, (%none : E.Room(_, m0, m1, j, tag, z, wait0, 1n, 1n, wait1, 1n, 1n, 1n); room))
    case P.R1{x}:
      (z, (%Equal.sym(Nat, f5, 1n, Tk.awake_one(5n, todo, f5, turn)) : E.Room(c5, m0, m1, j, tag, z, wait0, 1n, 1n, wait1, 1n, 1n, _); room))
    case P.R2{x, y}:
      (z, (%Equal.sym(Nat, f5, 1n, Tk.awake_one(5n, todo, f5, turn)) : E.Room(c5, m0, m1, j, tag, z, wait0, 1n, 1n, wait1, 1n, 1n, _); room))
    case P.R3{x, y, x3}:
      (z, (%Equal.sym(Nat, f5, 1n, Tk.awake_one(5n, todo, f5, turn)) : E.Room(c5, m0, m1, j, tag, z, wait0, 1n, 1n, wait1, 1n, 1n, _); room))

# ---- From the evening to the next evening ----


def state_of(x: W.St, +done: +List<Nat>, +lv: Nat, +now: Nat) -> G.State:
  match x:
    case W.St{+a0, +m0, +p0, +t0, +a1, +m1, +p1, +t1, +b, +r, +low4, +n4, +u, +low5, +n5, +n6, +sold}:
      G.State{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), List.reverse.go(&2, Nat, done, Nil{}), [lv], now, True{}, False{}}

def sold_of(x: W.St) -> Nat:
  match x:
    case W.St{+a0, +m0, +p0, +t0, +a1, +m1, +p1, +t1, +b, +r, +low4, +n4, +u, +low5, +n5, +n6, +sold}:
      sold

# h: what is owed, unless the inlet is full.
def Evening(+t: M.Timing, +ob: Q.Order2, +tk: B.Tick, +s: U32, +sf: U32, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +v1: Nat, +v2: Nat, +v4: Nat, +k: Nat, +j: Nat, +h: Nat, +base: Nat, +was: Nat, +ps0: U32, +had0: Nat, +ps1: U32, +had1: Nat, +now: Nat, +re: G.After) -> Type:
  &lv:Nat -> &x:W.St -> &y:W.Gh -> &done:+List<Nat> -> {re == G.After{state_of(x, done, lv, now), sold_of(x)} : G.After} & W.Good(t, tk, o1, v, vf, v1, v2, v4, k, j, Tk.kept(Nat.is_le(5n, lv), h), lv, base, was, ps0, had0, ps1, had1, x, y, Nil{}, done)

def closed(x: W.St, y: W.Gh, +done: +List<Nat>, +lv: Nat, +t: M.Timing, +ob: Q.Order2, +tk: B.Tick, +s: U32, +sf: U32, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +v1: Nat, +v2: Nat, +v4: Nat, +k: Nat, +j: Nat, +h: Nat, +base: Nat, +was: Nat, +ps0: U32, +had0: Nat, +ps1: U32, +had1: Nat, +now: Nat, good: W.Good(t, tk, o1, v, vf, v1, v2, v4, k, j, Tk.kept(Nat.is_le(5n, lv), h), lv, base, was, ps0, had0, ps1, had1, x, y, Nil{}, done)) -> Evening(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, h, base, was, ps0, had0, ps1, had1, now, G.close(G.Pour{[lv], W.work(x, Nil{}, done)}, now, False{})):
  match x y:
    case W.St{+a0, +m0, +p0, +t0, +a1, +m1, +p1, +t1, +b, +r, +low4, +n4, +u, +low5, +n5, +n6, +sold} W.Gh{+left0, +wait0, +d0, +c0, +y0, +left1, +wait1, +d1, +c1, +y1, +e, +c5, +z, +tag, +f0, +f1, +f4, +f5, +h6, +f7}:
      (lv, (W.St{a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, sold}, (W.Gh{left0, wait0, d0, c0, y0, left1, wait1, d1, c1, y1, e, c5, z, tag, f0, f1, f4, f5, h6, f7}, (done, ({==}, good)))))

def after_turns(+t: M.Timing, +ob: Q.Order2, +tk: B.Tick, +s: U32, +sf: U32, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +v1: Nat, +v2: Nat, +v4: Nat, +k: Nat, +j: Nat, +h: Nat, +base: Nat, +was: Nat, +ps0: U32, +had0: Nat, +ps1: U32, +had1: Nat, +now: Nat, +lv: Nat, +w: G.Work, ended: Lo.Ended(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, Tk.kept(Nat.is_le(5n, lv), h), lv, base, was, ps0, had0, ps1, had1, w)) -> Evening(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, h, base, was, ps0, had0, ps1, had1, now, G.close(G.Pour{[lv], w}, now, False{})):
  (+x, more1) = ended
  (+y, more2) = more1
  (+done, more3) = more2
  (its, good) = more3
  %Equal.sym(G.Work, w, W.work(x, Nil{}, done), its) : Evening(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, h, base, was, ps0, had0, ps1, had1, now, G.close(G.Pour{[lv], _}, now, False{}))
  closed(x, y, done, lv, t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, h, base, was, ps0, had0, ps1, had1, now, good)

def few_wait(+xs: +List<Nat>, +g0: Nat, +g1: Nat, +g2: Nat, +g3: Nat, +g4: Nat, +g5: Nat, +g6: Nat, +g7: Nat, +l0: T.Le(g0, 1n), +l1: T.Le(g1, 1n), +l2: T.Le(g2, 1n), +l3: T.Le(g3, 1n), +l4: T.Le(g4, 1n), +l5: T.Le(g5, 1n), +l6: T.Le(g6, 1n), +l7: T.Le(g7, 1n),
  +h: T.Le(M.len(xs), Nat.add(g7, Nat.add(g6, Nat.add(g5, Nat.add(g4, Nat.add(g3, Nat.add(g2, Nat.add(g1, Nat.add(g0, 0n)))))))))) -> T.Le(Nat.add(M.len(xs), 2n), 32n):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.K{2n}}, T.K{32n}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{7n}, T.Plus{T.V{8n}, T.K{0n}}}}}}}}}}, T.Claim{T.V{8n}, T.K{1n}}, T.Claim{T.V{7n}, T.K{1n}}, T.Claim{T.V{6n}, T.K{1n}}, T.Claim{T.V{5n}, T.K{1n}}, T.Claim{T.V{4n}, T.K{1n}}, T.Claim{T.V{3n}, T.K{1n}}, T.Claim{T.V{2n}, T.K{1n}}, T.Claim{T.V{1n}, T.K{1n}}], [M.len(xs), g7, g6, g5, g4, g3, g2, g1, g0], (h, (l0, (l1, (l2, (l3, (l4, (l5, (l6, (l7, Unit{}))))))))), {==})

# At most once each, and nobody else: eight at most.
def most(+i: Nat, +xs: +List<Nat>, +n: Nat, +f: Nat, h: PT.Turn(i, xs, Nil{}, n, f)) -> T.Le(L.count(xs, i), 1n):
  (a, b) = h
  PT.most(i, xs, Nil{}, n, a)

def few_all(+n0: Nat, +n1: Nat, +n2: Nat, +n3: Nat, +n4: Nat, +n5: Nat, +n6: Nat, +n7: Nat, +f0: Nat, +f1: Nat, +f2: Nat, +f3: Nat, +f4: Nat, +f5: Nat, +f6: Nat, +f7: Nat, +todo: +List<Nat>, h: U.All([n0, n1, n2, n3, n4, n5, n6, n7], [f0, f1, f2, f3, f4, f5, f6, f7], todo, Nil{})) -> T.Le(Nat.add(M.len(todo), 2n), 32n):
  ((h0, (h1, (h2, (h3, (h4, (h5, (h6, (h7, nil)))))))), (low, none)) = h
  few_wait(todo, L.count(todo, 0n), L.count(todo, 1n), L.count(todo, 2n), L.count(todo, 3n), L.count(todo, 4n), L.count(todo, 5n), L.count(todo, 6n), L.count(todo, 7n),
    most(0n, todo, n0, f0, h0), most(1n, todo, n1, f1, h1), most(2n, todo, n2, f2, h2), most(3n, todo, n3, f3, h3), most(4n, todo, n4, f4, h4), most(5n, todo, n5, f5, h5), most(6n, todo, n6, f6, h6), most(7n, todo, n7, f7, h7),
    U.len_total(todo, 8n, low))


def few_f(+i: Nat, +todo: +List<Nat>, +n: Nat, +f: Nat, h: PT.Turn(i, todo, Nil{}, n, f)) -> T.Le(f, 1n):
  (a, b) = h
  %b : T.Le(_, 1n)
  PT.most(i, todo, Nil{}, n, a)

# All flags are known: the turns.
def after_flags(+t: M.Timing, +ob: Q.Order2, +tk: B.Tick, +s: U32, +sf: U32, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +v1: Nat, +v2: Nat, +v4: Nat, +k: Nat, +j: Nat, +h: Nat, +base: Nat, +was: Nat, +ps0: U32, +had0: Nat, +ps1: U32, +had1: Nat, +now: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +e: Nat, +c5: Nat, +z: Nat, +tag: Nat, +f0: Nat, +f1: Nat, +f5: Nat, +h6: Nat, +f7: Nat, +lv2: Nat, +r: P.Ride, +low4: U32, +n4: Nat, +todo: +List<Nat>, +f4: Nat, +fj: {B.fire_of(tk) == Nat.is_eq(j, 0n) : Bool}, +gear: La.Gear(s, o1, gp, v, v1, v2, v4), +fast: W.Fast(sf, o1, gp, vf), +j4: T.Le(j, 4n), +all: U.All([0n, 0n, 60n, 60n, Q.nap_of(r, n4), Q.nap_of(u, n5), n6, 0n], [f0, f1, 0n, 0n, f4, f5, h6, f7], todo, Nil{}), +is0: {f0 == 1n : Nat}, +is1: {f1 == 1n : Nat}, +g2: Nat, +eg: {g2 == Tk.kept(Nat.is_le(5n, lv2), h) : Nat}, halves: Bi.Halves(k, g2, wait0, d0, 1n, wait1, d1, 1n, Nat.add(P.len(r), lv2), b, a0, a1, e, f4), +dry: P.Dry(r, f4, lv2),
  +rid: W.Inward(o1, vf, r, e), kept: M.Both(W.Own(t, tk, k, base, ps0, had0, p0, left0, wait0, d0, c0, 0n, 1n), W.Own(t, tk, k, base, ps1, had1, p1, left1, wait1, d1, c1, 0n, 1n)), +outs: M.Both(La.Lane(o1, v, v1, v2, v4, u, c5), La.Open(c5, Q.low_of(u, low5))), out: OutTo(c5, m0, m1, j, tag, wait0, wait1, f5), +sum: T.Le(Nat.add(c0, c1), Nat.add(P.len(u), Nat.add(Nat.add(m0, m1), was)))) -> Evening(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, h, base, was, ps0, had0, ps1, had1, now, G.close(G.Pour{[lv2], G.run(32n, Q.parts(t, ob, s, sf), tk, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), Nil{}, todo, 0n, False{}, False{}})}, now, False{})):
  (s0, s1) = halves
  (kept0, kept1) = kept
  (+z2, room) = out
  after_turns(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, h, base, was, ps0, had0, ps1, had1, now, lv2, G.run(32n, Q.parts(t, ob, s, sf), tk, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), Nil{}, todo, 0n, False{}, False{}}),
    (%eg : Lo.Ended(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, _, lv2, base, was, ps0, had0, ps1, had1, G.run(32n, Q.parts(t, ob, s, sf), tk, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), Nil{}, todo, 0n, False{}, False{}}))
    Lo.loop(32n, todo, W.St{a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, 0n}, W.Gh{left0, wait0, d0, c0, 0n, left1, wait1, d1, c1, 0n, e, c5, z2, tag, f0, f1, f4, f5, h6, f7}, t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, g2, lv2, base, was, ps0, had0, ps1, had1, Nil{}, fj, gear, fast, j4,
      (all, (((%Equal.sym(Nat, f0, 1n, is0) : M.Both(X.Side(k, g2, Nat.add(P.len(r), lv2), Bool.not(b), a0, wait0, d0, e, _, f4), W.Own(t, tk, k, base, ps0, had0, p0, left0, wait0, d0, c0, 0n, _)); (s0, kept0)), (%Equal.sym(Nat, f1, 1n, is1) : M.Both(X.Side(k, g2, Nat.add(P.len(r), lv2), b, a1, wait1, d1, e, _, f4), W.Own(t, tk, k, base, ps1, had1, p1, left1, wait1, d1, c1, 0n, _)); (s1, kept1))),
        ((rid, dry), (outs, ((%Equal.sym(Nat, f0, 1n, is0) : E.Room(c5, m0, m1, j, tag, z2, wait0, _, _, wait1, f1, f1, f5)
          (%Equal.sym(Nat, f1, 1n, is1) : E.Room(c5, m0, m1, j, tag, z2, wait0, 1n, 1n, wait1, _, _, f5); room)), sum))))),
      (%Equal.sym(Nat, f0, 1n, is0) : T.Le(Nat.add(M.len(todo), Nat.add(_, f1)), 32n)
        (%Equal.sym(Nat, f1, 1n, is1) : T.Le(Nat.add(M.len(todo), Nat.add(1n, _)), 32n); few_all(0n, 0n, 60n, 60n, Q.nap_of(r, n4), Q.nap_of(u, n5), n6, 0n, f0, f1, 0n, 0n, f4, f5, h6, f7, todo, all))))))

def after_fit(+t: M.Timing, +ob: Q.Order2, +tk: B.Tick, +s: U32, +sf: U32, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +v1: Nat, +v2: Nat, +v4: Nat, +k: Nat, +j: Nat, +h: Nat, +base: Nat, +was: Nat, +ps0: U32, +had0: Nat, +ps1: U32, +had1: Nat, +now: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +e: Nat, +c5: Nat, +z: Nat, +tag: Nat, +f0: Nat, +f1: Nat, +f5: Nat, +h6: Nat, +f7: Nat, +lv2: Nat, +r: P.Ride, +low4: U32, +n4: Nat, +todo: +List<Nat>, +f4: Nat, +fj: {B.fire_of(tk) == Nat.is_eq(j, 0n) : Bool}, +gear: La.Gear(s, o1, gp, v, v1, v2, v4), +fast: W.Fast(sf, o1, gp, vf), +j4: T.Le(j, 4n), +all: U.All([0n, 0n, 60n, 60n, Q.nap_of(r, n4), Q.nap_of(u, n5), n6, 0n], [f0, f1, 0n, 0n, f4, f5, h6, f7], todo, Nil{}), +rid: W.Inward(o1, vf, r, e), +stw: M.Both(Hv(k, wait0, d0, wait1, d1, b, a0, a1, e, Tk.kept(Nat.is_le(5n, lv2), h), Nat.add(P.len(r), lv2)), Fd.Wet(r, lv2)), kept: M.Both(W.Own(t, tk, k, base, ps0, had0, p0, left0, wait0, d0, c0, 0n, 1n), W.Own(t, tk, k, base, ps1, had1, p1, left1, wait1, d1, c1, 0n, 1n)), +outs: M.Both(La.Lane(o1, v, v1, v2, v4, u, c5), La.Open(c5, Q.low_of(u, low5))),
  +room: E.Room(c5, m0, m1, j, tag, z, wait0, 1n, 1n, wait1, 1n, 1n, 1n), +sum: T.Le(Nat.add(c0, c1), Nat.add(P.len(u), Nat.add(Nat.add(m0, m1), was)))) -> Evening(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, h, base, was, ps0, had0, ps1, had1, now, G.close(G.Pour{[lv2], G.run(32n, Q.parts(t, ob, s, sf), tk, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), Nil{}, todo, 0n, False{}, False{}})}, now, False{})):
  +g2 = {Tk.kept(Nat.is_le(5n, lv2), h) : Nat}
  +sd = {belt_flag(r, k, wait0, d0, wait1, d1, b, a0, a1, e, g2, lv2, n4, todo, f4, few_f(4n, todo, Q.nap_of(r, n4), f4, turn4(0n, 0n, 60n, 60n, Q.nap_of(r, n4), Q.nap_of(u, n5), n6, 0n, f0, f1, 0n, 0n, f4, f5, h6, f7, todo, Nil{}, all)), turn4(0n, 0n, 60n, 60n, Q.nap_of(r, n4), Q.nap_of(u, n5), n6, 0n, f0, f1, 0n, 0n, f4, f5, h6, f7, todo, Nil{}, all),
    T.second(Hv(k, wait0, d0, wait1, d1, b, a0, a1, e, g2, Nat.add(P.len(r), lv2)), Fd.Wet(r, lv2), stw), T.first(Hv(k, wait0, d0, wait1, d1, b, a0, a1, e, g2, Nat.add(P.len(r), lv2)), Fd.Wet(r, lv2), stw)) : M.Both(Bi.Halves(k, g2, wait0, d0, 1n, wait1, d1, 1n, Nat.add(P.len(r), lv2), b, a0, a1, e, f4), P.Dry(r, f4, lv2))}
  after_flags(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, h, base, was, ps0, had0, ps1, had1, now, a0, m0, p0, t0, a1, m1, p1, t1, b, u, low5, n5, n6, left0, wait0, d0, c0, left1, wait1, d1, c1, e, c5, z, tag, f0, f1, f5, h6, f7, lv2, r, low4, n4, todo, f4, fj, gear, fast, j4, all, Tk.awake_one(0n, todo, f0, turn0(0n, 0n, 60n, 60n, Q.nap_of(r, n4), Q.nap_of(u, n5), n6, 0n, f0, f1, 0n, 0n, f4, f5, h6, f7, todo, Nil{}, all)), Tk.awake_one(1n, todo, f1, turn1(0n, 0n, 60n, 60n, Q.nap_of(r, n4), Q.nap_of(u, n5), n6, 0n, f0, f1, 0n, 0n, f4, f5, h6, f7, todo, Nil{}, all)), g2, {==},
    T.first(Bi.Halves(k, g2, wait0, d0, 1n, wait1, d1, 1n, Nat.add(P.len(r), lv2), b, a0, a1, e, f4), P.Dry(r, f4, lv2), sd), T.second(Bi.Halves(k, g2, wait0, d0, 1n, wait1, d1, 1n, Nat.add(P.len(r), lv2), b, a0, a1, e, f4), P.Dry(r, f4, lv2), sd), rid, kept, outs,
    out_flag(u, m0, m1, j, tag, z, wait0, wait1, c5, o1, v, v1, v2, v4, n5, todo, f5, few_f(5n, todo, Q.nap_of(u, n5), f5, turn5(0n, 0n, 60n, 60n, Q.nap_of(r, n4), Q.nap_of(u, n5), n6, 0n, f0, f1, 0n, 0n, f4, f5, h6, f7, todo, Nil{}, all)), j4, turn5(0n, 0n, 60n, 60n, Q.nap_of(r, n4), Q.nap_of(u, n5), n6, 0n, f0, f1, 0n, 0n, f4, f5, h6, f7, todo, Nil{}, all),
      T.first(La.Lane(o1, v, v1, v2, v4, u, c5), La.Open(c5, Q.low_of(u, low5)), outs), room), sum)

def after_cap(+t: M.Timing, +ob: Q.Order2, +tk: B.Tick, +s: U32, +sf: U32, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +v1: Nat, +v2: Nat, +v4: Nat, +k: Nat, +j: Nat, +h: Nat, +base: Nat, +was: Nat, +ps0: U32, +had0: Nat, +ps1: U32, +had1: Nat, +now: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +e: Nat, +c5: Nat, +z: Nat, +tag: Nat, +f0: Nat, +f1: Nat, +f5: Nat, +h6: Nat, +f7: Nat, +lv: Nat, +r: P.Ride, +low4: U32, +n4: Nat, +todo: +List<Nat>, +f4: Nat, +fj: {B.fire_of(tk) == Nat.is_eq(j, 0n) : Bool}, +gear: La.Gear(s, o1, gp, v, v1, v2, v4), +fast: W.Fast(sf, o1, gp, vf), +j4: T.Le(j, 4n), +all: U.All([0n, 0n, 60n, 60n, Q.nap_of(r, n4), Q.nap_of(u, n5), n6, 0n], [f0, f1, 0n, 0n, f4, f5, h6, f7], todo, Nil{}), +rid: W.Inward(o1, vf, r, e), st: Hv(k, wait0, d0, wait1, d1, b, a0, a1, e, h, Nat.add(P.len(r), lv)), wet: Fd.Wet(r, lv), kept: M.Both(W.Own(t, tk, k, base, ps0, had0, p0, left0, wait0, d0, c0, 0n, 1n), W.Own(t, tk, k, base, ps1, had1, p1, left1, wait1, d1, c1, 0n, 1n)), outs: M.Both(La.Lane(o1, v, v1, v2, v4, u, c5), La.Open(c5, Q.low_of(u, low5))), room: E.Room(c5, m0, m1, j, tag, z, wait0, 1n, 1n, wait1, 1n, 1n, 1n), +sum: T.Le(Nat.add(c0, c1), Nat.add(P.len(u), Nat.add(Nat.add(m0, m1), was))), fit: Tk.Capped(lv)) ->
    Evening(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, h, base, was, ps0, had0, ps1, had1, now, G.close(G.Pour{[Nat.min(lv, 5n)], G.run(32n, Q.parts(t, ob, s, sf), tk, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), Nil{}, todo, 0n, False{}, False{}})}, now, False{})):
  (+lv2, both) = fit
  (its, or) = both
  %Equal.sym(Nat, Nat.min(lv, 5n), lv2, its) : Evening(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, h, base, was, ps0, had0, ps1, had1, now, G.close(G.Pour{[_], G.run(32n, Q.parts(t, ob, s, sf), tk, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), Nil{}, todo, 0n, False{}, False{}})}, now, False{}))
  after_fit(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, h, base, was, ps0, had0, ps1, had1, now, a0, m0, p0, t0, a1, m1, p1, t1, b, u, low5, n5, n6, left0, wait0, d0, c0, left1, wait1, d1, c1, e, c5, z, tag, f0, f1, f5, h6, f7, lv2, r, low4, n4, todo, f4, fj, gear, fast, j4, all, rid, fit_stock(r, k, wait0, d0, wait1, d1, b, a0, a1, e, h, lv, lv2, wet, st, or), kept, outs, room, sum)

def after_feed(+t: M.Timing, +ob: Q.Order2, +tk: B.Tick, +s: U32, +sf: U32, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +v1: Nat, +v2: Nat, +v4: Nat, +k: Nat, +j: Nat, +h: Nat, +base: Nat, +was: Nat, +ps0: U32, +had0: Nat, +ps1: U32, +had1: Nat, +now: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +e: Nat, +c5: Nat, +z: Nat, +tag: Nat, +f0: Nat, +f1: Nat, +f5: Nat, +h6: Nat, +f7: Nat, +rr: P.Ride, +ww: U32, +nn: Nat, +todo0: +List<Nat>, +f: G.Fill, +fj: {B.fire_of(tk) == Nat.is_eq(j, 0n) : Bool}, +gear: La.Gear(s, o1, gp, v, v1, v2, v4), +fast: W.Fast(sf, o1, gp, vf), +j4: T.Le(j, 4n), kept: M.Both(W.Own(t, tk, k, base, ps0, had0, p0, left0, wait0, d0, c0, 0n, 1n), W.Own(t, tk, k, base, ps1, had1, p1, left1, wait1, d1, c1, 0n, 1n)), outs: M.Both(La.Lane(o1, v, v1, v2, v4, u, c5), La.Open(c5, Q.low_of(u, low5))), room: E.Room(c5, m0, m1, j, tag, z, wait0, 1n, 1n, wait1, 1n, 1n, 1n), +sum: T.Le(Nat.add(c0, c1), Nat.add(P.len(u), Nat.add(Nat.add(m0, m1), was))),
  poured: F2.Poured(t, ob, tk, s, sf, o1, gp, vf, k, a0, m0, p0, t0, a1, m1, p1, t1, b, u, low5, n5, n6, wait0, d0, wait1, d1, e, f0, f1, f5, h6, f7, h, f)) -> Evening(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, h, base, was, ps0, had0, ps1, had1, now, G.close(G.ran(Q.parts(t, ob, s, sf), tk, G.absorb(G.capped(1n, f), G.Pour{Nil{}, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, rr, ww, nn, u, low5, n5, n6), Nil{}, todo0, 0n, False{}, False{}}})), now, False{})):
  (+lv, q1) = poured
  (+ct, q2) = q1
  (+r, q3) = q2
  (+low4, q4) = q3
  (+n4, q5) = q4
  (+todo, q6) = q5
  (+f4, q7) = q6
  (its, both) = q7
  (all, (st, (rid, wet))) = both
  %Equal.sym(G.Fill, f, G.Fill{lv, ct, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), Nil{}, todo, 0n, False{}, False{}}}, its) : Evening(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, h, base, was, ps0, had0, ps1, had1, now, G.close(G.ran(Q.parts(t, ob, s, sf), tk, G.absorb(G.capped(1n, _), G.Pour{Nil{}, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, rr, ww, nn, u, low5, n5, n6), Nil{}, todo0, 0n, False{}, False{}}})), now, False{}))
  after_cap(t, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, h, base, was, ps0, had0, ps1, had1, now, a0, m0, p0, t0, a1, m1, p1, t1, b, u, low5, n5, n6, left0, wait0, d0, c0, left1, wait1, d1, c1, e, c5, z, tag, f0, f1, f5, h6, f7, lv, r, low4, n4, todo, f4, fj, gear, fast, j4, all, rid, st, wet, kept, outs, room, sum, Tk.cap_at(lv))

# ---- The tick ----


def zeros_of(+a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +r: P.Ride, +low4: U32, +n4: Nat, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat, +sold: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +y0: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +y1: Nat, +e: Nat, +c5: Nat, +z: Nat, +tag: Nat, +f0: Nat, +f1: Nat, +f4: Nat, +f5: Nat, +h6: Nat, +f7: Nat, o: U.Over([0n, 0n, 60n, 60n, Q.nap_of(r, n4), Q.nap_of(u, n5), n6, 0n], [f0, f1, 0n, 0n, f4, f5, h6, f7])) -> M.Both({0n == f0 : Nat}, M.Both({0n == f1 : Nat}, M.Both({0n == f4 : Nat}, {0n == f5 : Nat}))):
  (z0, (z1, (z2, (z3, (z4, (z5, more)))))) = o
  (z0, (z1, (z4, z5)))

def zeros(+a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +r: P.Ride, +low4: U32, +n4: Nat, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat, +sold: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +y0: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +y1: Nat, +e: Nat, +c5: Nat, +z: Nat, +tag: Nat, +f0: Nat, +f1: Nat, +f4: Nat, +f5: Nat, +h6: Nat, +f7: Nat, +done: +List<Nat>, all: U.All([0n, 0n, 60n, 60n, Q.nap_of(r, n4), Q.nap_of(u, n5), n6, 0n], [f0, f1, 0n, 0n, f4, f5, h6, f7], Nil{}, done)) -> M.Both({0n == f0 : Nat}, M.Both({0n == f1 : Nat}, M.Both({0n == f4 : Nat}, {0n == f5 : Nat}))):
  zeros_of(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, sold, left0, wait0, d0, c0, y0, left1, wait1, d1, c1, y1, e, c5, z, tag, f0, f1, f4, f5, h6, f7, U.over([0n, 0n, 60n, 60n, Q.nap_of(r, n4), Q.nap_of(u, n5), n6, 0n], [f0, f1, 0n, 0n, f4, f5, h6, f7], done, all))

# The sorter's and the node's own numbers are never listed.
def none_two(c: Nat, +e: {Nat.add(c, 1n) == 1n : Nat}) -> {0n == c : Nat}:
  match c:
    case 0n:
      {==}
    case 1n:
      Empty.absurd({0n == 1n : Nat}, A.true_false(Equal.cong(Nat, Bool, w => Bool.not(Nat.is_le(w, 1n)), 2n, 1n, e)))
    case 2n+x:
      Empty.absurd({0n == 2n+x : Nat}, A.true_false(Equal.cong(Nat, Bool, w => Bool.not(Nat.is_le(w, 1n)), 2n+Nat.add(x, 1n), 1n, e)))

def sorter_off_by(+n4: Nat, +n5: Nat, +n6: Nat, +todo: +List<Nat>, +c0: Nat, +c1: Nat, +c2: Nat, +c3: Nat, +c4: Nat, +c5: Nat, +c6: Nat, +c7: Nat, zs: M.Both({0n == c2 : Nat}, {0n == c3 : Nat}), h: U.All([0n, 0n, 60n, 60n, n4, n5, n6, 0n], [c0, c1, c2, c3, c4, c5, c6, c7], todo, Nil{})) -> U.All([0n, 0n, 60n, 60n, n4, n5, n6, 0n], [c0, c1, 0n, 0n, c4, c5, c6, c7], todo, Nil{}):
  (e, f) = zs
  %Equal.sym(Nat, 0n, c2, e) : U.All([0n, 0n, 60n, 60n, n4, n5, n6, 0n], [c0, c1, _, 0n, c4, c5, c6, c7], todo, Nil{})
  %Equal.sym(Nat, 0n, c3, f) : U.All([0n, 0n, 60n, 60n, n4, n5, n6, 0n], [c0, c1, c2, _, c4, c5, c6, c7], todo, Nil{})
  h

def turns23(+n4: Nat, +n5: Nat, +n6: Nat, +todo: +List<Nat>, +c0: Nat, +c1: Nat, +c2: Nat, +c3: Nat, +c4: Nat, +c5: Nat, +c6: Nat, +c7: Nat, h: U.All([0n, 0n, 60n, 60n, n4, n5, n6, 0n], [c0, c1, c2, c3, c4, c5, c6, c7], todo, Nil{})) -> M.Both({0n == c2 : Nat}, {0n == c3 : Nat}):
  ((h0, (h1, ((a, b), ((a3, b3), more)))), low) = h
  ((%b : {0n == _ : Nat}; none_two(L.count(todo, 2n), a)), (%b3 : {0n == _ : Nat}; none_two(L.count(todo, 3n), a3)))

def sorter_off(+n4: Nat, +n5: Nat, +n6: Nat, +todo: +List<Nat>, +c0: Nat, +c1: Nat, +c2: Nat, +c3: Nat, +c4: Nat, +c5: Nat, +c6: Nat, +c7: Nat, +h: U.All([0n, 0n, 60n, 60n, n4, n5, n6, 0n], [c0, c1, c2, c3, c4, c5, c6, c7], todo, Nil{})) -> U.All([0n, 0n, 60n, 60n, n4, n5, n6, 0n], [c0, c1, 0n, 0n, c4, c5, c6, c7], todo, Nil{}):
  sorter_off_by(n4, n5, n6, todo, c0, c1, c2, c3, c4, c5, c6, c7, turns23(n4, n5, n6, todo, c0, c1, c2, c3, c4, c5, c6, c7, h), h)

def idle_halves(+k: Nat, +g: Nat, +wait0: Nat, +d0: Nat, +f0: Nat, +wait1: Nat, +d1: Nat, +f1: Nat, +m: Nat, +b: Bool, +a0: Nat, +a1: Nat, +e: Nat, +f4: Nat, +z0: {0n == f0 : Nat}, +z1: {0n == f1 : Nat}, +z4: {0n == f4 : Nat}, st: Bi.Halves(k, g, wait0, d0, f0, wait1, d1, f1, m, b, a0, a1, e, f4)) ->
    Bi.Halves(k, g, wait0, d0, 0n, wait1, d1, 0n, m, b, a0, a1, e, 0n):
  %Equal.sym(Nat, 0n, f0, z0) : Bi.Halves(k, g, wait0, d0, _, wait1, d1, 0n, m, b, a0, a1, e, 0n)
  %Equal.sym(Nat, 0n, f1, z1) : Bi.Halves(k, g, wait0, d0, f0, wait1, d1, _, m, b, a0, a1, e, 0n)
  %Equal.sym(Nat, 0n, f4, z4) : Bi.Halves(k, g, wait0, d0, f0, wait1, d1, f1, m, b, a0, a1, e, _)
  st

def idle_room(+n: Nat, +m0: Nat, +m1: Nat, +j: Nat, +tag: Nat, +z: Nat, +wait0: Nat, +wait1: Nat, +f0: Nat, +f1: Nat, +f5: Nat, +z0: {0n == f0 : Nat}, +z1: {0n == f1 : Nat}, +z5: {0n == f5 : Nat}, h: E.Room(n, m0, m1, j, tag, z, wait0, f0, f0, wait1, f1, f1, f5)) -> E.Room(n, m0, m1, j, tag, z, wait0, 0n, 0n, wait1, 0n, 0n, 0n):
  %Equal.sym(Nat, 0n, f0, z0) : E.Room(n, m0, m1, j, tag, z, wait0, _, _, wait1, 0n, 0n, 0n)
  %Equal.sym(Nat, 0n, f1, z1) : E.Room(n, m0, m1, j, tag, z, wait0, f0, f0, wait1, _, _, 0n)
  %Equal.sym(Nat, 0n, f5, z5) : E.Room(n, m0, m1, j, tag, z, wait0, f0, f0, wait1, f1, f1, _)
  h

# A new day for what one pulverizer has done.
def own_day(+t: M.Timing, +tk: B.Tick, +clock: Nat, +warm: Bool, +k: Nat, +base: Nat, +x: Nat, +ps: U32, +had: Nat, +p: U32, +left: Nat, +wait: Nat, +d: Nat, +c: Nat, +y: Nat, +f: Nat, +hx: T.Le(x, Nat.mul(1n, k)), +brisk: Tk.Brisk(warm, k, d),
  h: W.Own(t, tk, k, base, ps, had, p, left, wait, d, c, y, f)) -> W.Own(t, B.tick_of(B.later(clock), warm), k, Nat.add(base, x), p, Nat.add(y, had), p, left, wait, Nat.add(d, x), c, 0n, 1n):
  ((dn, tal), (wound, more)) = h
  ((S.done_day(k, base, Nat.add(y, had), d, x, dn), tal), (wound, (({==}, {==}), Tk.brisk_day(warm, k, d, x, hx, brisk))))


# g: what is owed before the tick, h: after it, unless the inlet is full then. x: what the tick asks of each pulverizer.
def tick_ok(+yes: Bool, +clock: Nat, +warm: Bool, +tk: B.Tick, +gauge: Nat, +t: M.Timing, +ob: Q.Order2, +s: U32, +sf: U32, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +v1: Nat, +v2: Nat, +v4: Nat, +k: Nat, +g: Nat, +h: Nat, +x: Nat, +l: Nat, +base: Nat, +was: Nat, +ps0: U32, +had0: Nat, +ps1: U32, +had1: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +r: P.Ride, +low4: U32, +n4: Nat, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat, +sold: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +y0: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +y1: Nat, +e: Nat, +c5: Nat, +z: Nat, +tag: Nat, +f0: Nat, +f1: Nat, +f4: Nat, +f5: Nat, +h6: Nat, +f7: Nat, +done: +List<Nat>, +gear: La.Gear(s, o1, gp, v, v1, v2, v4), +fast: W.Fast(sf, o1, gp, vf),
  +hc: T.Le(clock, 19n), +hx: T.Le(x, Nat.mul(1n, k)), +hg: T.Le(g, Nat.mul(40n, k)), +owe: Owes(yes, k, x, g, h), +brisk0: Tk.Brisk(warm, k, d0), +brisk1: Tk.Brisk(warm, k, d1),
  good: W.Good(t, tk, o1, v, vf, v1, v2, v4, k, left_of(clock), g, l, base, was, ps0, had0, ps1, had1, W.St{a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, sold}, W.Gh{left0, wait0, d0, c0, y0, left1, wait1, d1, c1, y1, e, c5, z, tag, f0, f1, f4, f5, h6, f7}, Nil{}, done)) ->
    Evening(t, ob, B.tick_of(B.later(clock), warm), s, sf, o1, gp, v, vf, v1, v2, v4, k, E.later(left_of(clock)), h, Nat.add(base, x), Nat.add(sold, was), p0, Nat.add(y0, had0), p1, Nat.add(y1, had1), B.later(clock), G.tick(G.Plant{Q.parts(t, ob, s, sf), [G.Feed{Some{4n}, Game.South{}, 6n, 1n, R.Rate{M.ones(yes), 0n}}], gauge}, G.State{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), List.reverse.go(&2, Nat, done, Nil{}), [l], clock, warm, False{}})):
  (all_, (((s0, own0), (s1, own1)), ((rid, dry), (outs, (room, sum))))) = good
  +all = {all_ : U.All([0n, 0n, 60n, 60n, Q.nap_of(r, n4), Q.nap_of(u, n5), n6, 0n], [f0, f1, 0n, 0n, f4, f5, h6, f7], Nil{}, done)}
  +zs = {zeros(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, sold, left0, wait0, d0, c0, y0, left1, wait1, d1, c1, y1, e, c5, z, tag, f0, f1, f4, f5, h6, f7, done, all) : M.Both({0n == f0 : Nat}, M.Both({0n == f1 : Nat}, M.Both({0n == f4 : Nat}, {0n == f5 : Nat})))}
  +ck = {clock_on(clock, warm, hc) : ClockOk(clock, warm)}
  after_feed(t, ob, B.tick_of(B.later(clock), warm), s, sf, o1, gp, v, vf, v1, v2, v4, k, E.later(left_of(clock)), h, Nat.add(base, x), Nat.add(sold, was), p0, Nat.add(y0, had0), p1, Nat.add(y1, had1), B.later(clock), a0, m0, p0, t0, a1, m1, p1, t1, b, u, low5, n5, n6, left0, wait0, Nat.add(d0, x), c0, left1, wait1, Nat.add(d1, x), c1, e, c5, z, tag, L.count(List.reverse.go(&2, Nat, done, Nil{}), 0n), L.count(List.reverse.go(&2, Nat, done, Nil{}), 1n), L.count(List.reverse.go(&2, Nat, done, Nil{}), 5n), L.count(List.reverse.go(&2, Nat, done, Nil{}), 6n), L.count(List.reverse.go(&2, Nat, done, Nil{}), 7n), r, low4, n4, List.reverse.go(&2, Nat, done, Nil{}),
    G.fill.go(6n, Q.parts(t, ob, s, sf), B.tick_of(B.later(clock), warm), Some{4n}, Game.South{}, 6n, 1n, 1n, G.Fill{Nat.add(M.ones(yes), l), 0n, G.Work{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), Nil{}, List.reverse.go(&2, Nat, done, Nil{}), 0n, False{}, False{}}}),
    T.first({B.fire_of(B.tick_of(B.later(clock), warm)) == Nat.is_eq(E.later(left_of(clock)), 0n) : Bool}, {E.later(left_of(clock)) == left_of(B.later(clock)) : Nat}, T.first(M.Both({B.fire_of(B.tick_of(B.later(clock), warm)) == Nat.is_eq(E.later(left_of(clock)), 0n) : Bool}, {E.later(left_of(clock)) == left_of(B.later(clock)) : Nat}), M.Both(T.Le(E.later(left_of(clock)), 4n), T.Le(B.later(clock), 19n)), ck)), gear, fast,
    T.first(T.Le(E.later(left_of(clock)), 4n), T.Le(B.later(clock), 19n), T.second(M.Both({B.fire_of(B.tick_of(B.later(clock), warm)) == Nat.is_eq(E.later(left_of(clock)), 0n) : Bool}, {E.later(left_of(clock)) == left_of(B.later(clock)) : Nat}), M.Both(T.Le(E.later(left_of(clock)), 4n), T.Le(B.later(clock), 19n)), ck)),
    (own_day(t, tk, clock, warm, k, base, x, ps0, had0, p0, left0, wait0, d0, c0, y0, f0, hx, brisk0, own0), own_day(t, tk, clock, warm, k, base, x, ps1, had1, p1, left1, wait1, d1, c1, y1, f1, hx, brisk1, own1)), outs,
    E.dawns(c5, m0, m1, left_of(clock), tag, z, wait0, wait1, idle_room(c5, m0, m1, left_of(clock), tag, z, wait0, wait1, f0, f1, f5, T.first({0n == f0 : Nat}, M.Both({0n == f1 : Nat}, M.Both({0n == f4 : Nat}, {0n == f5 : Nat})), zs), T.first({0n == f1 : Nat}, M.Both({0n == f4 : Nat}, {0n == f5 : Nat}), T.second({0n == f0 : Nat}, M.Both({0n == f1 : Nat}, M.Both({0n == f4 : Nat}, {0n == f5 : Nat})), zs)), T.second({0n == f4 : Nat}, {0n == f5 : Nat}, T.second({0n == f1 : Nat}, M.Both({0n == f4 : Nat}, {0n == f5 : Nat}), T.second({0n == f0 : Nat}, M.Both({0n == f1 : Nat}, M.Both({0n == f4 : Nat}, {0n == f5 : Nat})), zs))), room)), sum,
    F2.fills(t, ob, B.tick_of(B.later(clock), warm), s, sf, o1, gp, vf, k, a0, m0, p0, t0, a1, m1, p1, t1, b, u, low5, n5, n6, wait0, Nat.add(d0, x), wait1, Nat.add(d1, x), e,
      L.count(List.reverse.go(&2, Nat, done, Nil{}), 0n), L.count(List.reverse.go(&2, Nat, done, Nil{}), 1n), L.count(List.reverse.go(&2, Nat, done, Nil{}), 5n), L.count(List.reverse.go(&2, Nat, done, Nil{}), 6n), L.count(List.reverse.go(&2, Nat, done, Nil{}), 7n), h, r, low4, n4, List.reverse.go(&2, Nat, done, Nil{}), Nat.add(M.ones(yes), l), L.count(List.reverse.go(&2, Nat, done, Nil{}), 4n), fast,
      sorter_off(Q.nap_of(r, n4), Q.nap_of(u, n5), n6, List.reverse.go(&2, Nat, done, Nil{}), L.count(List.reverse.go(&2, Nat, done, Nil{}), 0n), L.count(List.reverse.go(&2, Nat, done, Nil{}), 1n), L.count(List.reverse.go(&2, Nat, done, Nil{}), 2n), L.count(List.reverse.go(&2, Nat, done, Nil{}), 3n), L.count(List.reverse.go(&2, Nat, done, Nil{}), 4n), L.count(List.reverse.go(&2, Nat, done, Nil{}), 5n), L.count(List.reverse.go(&2, Nat, done, Nil{}), 6n), L.count(List.reverse.go(&2, Nat, done, Nil{}), 7n), U.again([0n, 0n, 60n, 60n, Q.nap_of(r, n4), Q.nap_of(u, n5), n6, 0n], [f0, f1, 0n, 0n, f4, f5, h6, f7], done, all)),
      halves_day(yes, k, g, h, x, P.len(r), l, b, a0, a1, wait0, d0, wait1, d1, e, hx, hg, owe, idle_halves(k, g, wait0, d0, f0, wait1, d1, f1, Nat.add(P.len(r), l), b, a0, a1, e, f4, T.first({0n == f0 : Nat}, M.Both({0n == f1 : Nat}, M.Both({0n == f4 : Nat}, {0n == f5 : Nat})), zs), T.first({0n == f1 : Nat}, M.Both({0n == f4 : Nat}, {0n == f5 : Nat}), T.second({0n == f0 : Nat}, M.Both({0n == f1 : Nat}, M.Both({0n == f4 : Nat}, {0n == f5 : Nat})), zs)), T.first({0n == f4 : Nat}, {0n == f5 : Nat}, T.second({0n == f1 : Nat}, M.Both({0n == f4 : Nat}, {0n == f5 : Nat}), T.second({0n == f0 : Nat}, M.Both({0n == f1 : Nat}, M.Both({0n == f4 : Nat}, {0n == f5 : Nat})), zs))), (s0, s1))), rid))
