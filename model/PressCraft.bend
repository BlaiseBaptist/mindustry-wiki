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
import ./PressOrder.bend as O
import ./PressSums.bend as S
import ./PressOne.bend as P
import ./PressTurns.bend as U
import ./Timing.bend as T

# The press of PressOne: idle, at work, and at the end of a craft.
# Written by explore/graphite/proof/pre.py from craft.src.



# The store for graphite is empty, so the press's timer for it does nothing.
def dump_same(f: Bool, +t: M.Timing, +o: P.Order2, +tk: B.Tick, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +a: Nat, +p: U32, +turn: Nat, +w: G.Work) ->
    {G.dump(f, P.parts(t, o, s, f3, al), tk, 0n, P.sides(o), G.Moved{G.Craft{P.press(), [0n, a], p, turn}, w}) == G.Moved{G.Craft{P.press(), [0n, a], p, turn}, w} : G.Moved}:
  match f:
    case True{}:
      {==}
    case False{}:
      {==}


# After its turn the press is a new state.
def press_ends(+t: M.Timing, +o: P.Order2, +tk: B.Tick, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +a0: Nat, +p0: U32, +t0: Nat, +a: Nat, +p: U32, +turn: Nat, +u: P.Out, +low2: U32, +n2: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +r: P.Ride, +low1: U32, +n1: Nat, +n3: Nat, +sold: Nat, +left: Nat, +wait: Nat, +d: Nat, +e: Nat, +eo: Nat, +f1: Nat, +f2: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat,
  five: U.Five(rest, 0n <> done, P.nap1(r, n1), P.nap2(u, n2), n3, 0n, f1, f2), made: P.Made(t, k, g, l, base, was, a, p, left, wait, d, P.len(r), e, 0n, f1, Nat.add(P.out(u), Nat.add(sold, was))),
  rid: M.Both(P.Riding(o1, v, r, e), P.Dry(r, f1, l)), lv: P.Leaving(o1, v, u, eo, wait, 0n, f2), few: T.Le(Nat.add(M.len(rest), 0n), m)) ->
    P.Fine(t, o, tk, s, f3, al, o1, gp, v, k, g, l, base, was, m, G.settle(0n, G.dump(B.fire_of(tk), P.parts(t, o, s, f3, al), tk, 0n, P.sides(o), G.Moved{G.Craft{P.press(), [0n, a], p, turn}, G.Work{P.cells(a0, p0, t0, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}}))):
  %Equal.sym(G.Moved, G.dump(B.fire_of(tk), P.parts(t, o, s, f3, al), tk, 0n, P.sides(o), G.Moved{G.Craft{P.press(), [0n, a], p, turn}, G.Work{P.cells(a0, p0, t0, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}}), G.Moved{G.Craft{P.press(), [0n, a], p, turn}, G.Work{P.cells(a0, p0, t0, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}}, dump_same(B.fire_of(tk), t, o, tk, s, f3, al, o1, gp, v, k, a, p, turn, G.Work{P.cells(a0, p0, t0, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}})) :
    P.Fine(t, o, tk, s, f3, al, o1, gp, v, k, g, l, base, was, m, G.settle(0n, _))
  (P.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}, (P.Gh{left, wait, d, e, eo, 0n, f1, f2}, (rest, (0n <> done, ({==}, ((five, (made, (rid, lv))), few))))))

# ---- Where the graphite goes ----

def next_turn(o: P.Order2) -> Nat:
  match o:
    case P.T12{}:
      2n
    case P.T21{}:
      1n


# Onto the belt out, whatever the order of the neighbours and whoever's turn it is: the belt in faces the press.
def goes_out(+t: M.Timing, o: P.Order2, +tk: B.Tick, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +a: Nat, +p: U32, turn: Nat, r: P.Ride, +low1: U32, +n1: Nat, +low2: U32, +n2: Nat, +n3: Nat, +sold: Nat, +rest: +List<Nat>, +done: +List<Nat>, +at: Nat) ->
    {G.unload(P.parts(t, o, s, f3, al), tk, 0n, P.sides(o), turn, G.only(0n, None{}), G.Work{P.cells(a, p, at, r, low1, n1, P.O0{}, low2, n2, n3), done, rest, sold, False{}, False{}}) ==
      Some{G.Sent{next_turn(o), 0n, G.Work{P.cells(a, p, at, r, low1, n1, P.O1{0}, M.one(), 0n, n3), done, M.wake(Nat.is_eq(n2, 60n), 2n, rest), sold, False{}, False{}}}} : Maybe<&2, G.Sent>}:
  match o turn r:
    case P.T12{} 0n P.R0{}:
      {==}
    case P.T12{} 0n P.R1{p1}:
      {==}
    case P.T12{} 0n P.R2{p1, p2}:
      {==}
    case P.T12{} 0n P.R3{p1, p2, p3}:
      {==}
    case P.T12{} 1n P.R0{}:
      {==}
    case P.T12{} 1n P.R1{p1}:
      {==}
    case P.T12{} 1n P.R2{p1, p2}:
      {==}
    case P.T12{} 1n P.R3{p1, p2, p3}:
      {==}
    case P.T12{} 2n+x P.R0{}:
      {==}
    case P.T12{} 2n+x P.R1{p1}:
      {==}
    case P.T12{} 2n+x P.R2{p1, p2}:
      {==}
    case P.T12{} 2n+x P.R3{p1, p2, p3}:
      {==}
    case P.T21{} 0n P.R0{}:
      {==}
    case P.T21{} 0n P.R1{p1}:
      {==}
    case P.T21{} 0n P.R2{p1, p2}:
      {==}
    case P.T21{} 0n P.R3{p1, p2, p3}:
      {==}
    case P.T21{} 1n P.R0{}:
      {==}
    case P.T21{} 1n P.R1{p1}:
      {==}
    case P.T21{} 1n P.R2{p1, p2}:
      {==}
    case P.T21{} 1n P.R3{p1, p2, p3}:
      {==}
    case P.T21{} 2n+x P.R0{}:
      {==}
    case P.T21{} 2n+x P.R1{p1}:
      {==}
    case P.T21{} 2n+x P.R2{p1, p2}:
      {==}
    case P.T21{} 2n+x P.R3{p1, p2, p3}:
      {==}

# ---- Small sums ----

def sub_zero(b: Nat) -> {Nat.sub(b, 0n) == b : Nat}:
  match b:
    case 0n:
      {==}
    case 1n+c:
      {==}

def still_room(wait: Nat, +eo: Nat, +f2: Nat, h: T.Le(Nat.add(eo, 1n), Nat.add(wait, f2))) -> T.Le(Nat.add(eo, 0n), Nat.add(A.pred(wait), f2)):
  match wait:
    case 0n:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.K{0n}, T.V{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.K{0n}, T.V{1n}}}], [eo, f2], (h, Unit{}), {==})
    case 1n++w:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}}], [eo, w, f2], (h, Unit{}), {==})

def leaving_on(u: P.Out, +o1: U32, +v: Nat, +eo: Nat, +wait: Nat, +f2: Nat, h: P.Leaving(o1, v, u, eo, wait, 1n, f2)) -> P.Leaving(o1, v, u, eo, A.pred(wait), 0n, f2):
  match u:
    case P.O0{}:
      Unit{}
    case P.O1{+x}:
      (a, (b, c)) = h
      (a, (b, still_room(wait, eo, f2, c)))

def leaving_idle(u: P.Out, +o1: U32, +v: Nat, +eo: Nat, +wait: Nat, +f2: Nat, h: P.Leaving(o1, v, u, eo, wait, 1n, f2)) -> P.Leaving(o1, v, u, eo, wait, 0n, f2):
  match u:
    case P.O0{}:
      Unit{}
    case P.O1{+x}:
      (a, (b, c)) = h
      (a, (b, T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.V{1n}, T.V{2n}}}], [eo, wait, f2], (c, Unit{}), {==})))

def fewer(+x: Nat, +m: Nat, +h: T.Le(Nat.add(x, 1n), m)) -> T.Le(Nat.add(x, 0n), m):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.V{1n}}, [T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.V{1n}}], [x, m], (h, Unit{}), {==})

def woken_sum(+x: Nat, +y: Nat, +m: Nat, +h: T.Le(x, Nat.add(1n, y)), +g: T.Le(Nat.add(y, 1n), m)) -> T.Le(Nat.add(x, 0n), m):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.V{1n}}, [T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.V{2n}}}, T.Claim{T.Plus{T.V{2n}, T.K{1n}}, T.V{1n}}], [x, m, y], (h, (g, Unit{})), {==})

def out_time(+f: Nat) -> T.Le(Nat.add(29n, 0n), Nat.add(40n, f)):
  T.lin(T.Claim{T.Plus{T.K{29n}, T.K{0n}}, T.Plus{T.K{40n}, T.V{0n}}}, [], [f], Unit{}, {==})

def woken_few(b: Bool, +rest: +List<Nat>, +m: Nat, +h: T.Le(Nat.add(M.len(rest), 1n), m)) -> T.Le(Nat.add(M.len(M.wake(b, 2n, rest)), 0n), m):
  +c = b
  woken_sum(M.len(M.wake(c, 2n, rest)), M.len(rest), m, O.len_woke(c, 2n, rest), h)

# A craft can't end while graphite is on the belt out.
def no_wait(+eo: Nat, +f2: Nat, +some: T.Le(1n, eo), +most: T.Le(f2, 1n), +h: T.Le(Nat.add(eo, 1n), Nat.add(0n, f2))) -> T.Le(1n, 0n):
  T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.K{1n}, T.V{0n}}, T.Claim{T.V{1n}, T.K{1n}}, T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.K{0n}, T.V{1n}}}], [eo, f2], (some, (most, (h, Unit{}))), {==})

def blocked(wait: Nat, +t: M.Timing, +left: Nat, +p: U32, +eo: Nat, +f2: Nat, +some: T.Le(1n, eo), +most: T.Le(f2, 1n), +h: T.Le(Nat.add(eo, 1n), Nat.add(wait, f2)), w: C.Wound(t, left, wait, p), +ends: M.No(U32.is_lt(C.stepped(t, p), C.full(t)))) -> Empty:
  match wait:
    case 0n:
      M.clash(no_wait(eo, f2, some, most, h))
    case 1n++j:
      A.true_false(Equal.trans(Bool, True{}, U32.is_lt(C.stepped(t, p), C.full(t)), False{}, Equal.sym(Bool, U32.is_lt(C.stepped(t, p), C.full(t)), True{}, C.calm_on(t, left, j, p, w)), ends))

# ---- A craft in work ----


def no_left(+k: Nat, +g: Nat, +l: Nat, +a: Nat, +d: Nat, +n: Nat, +e: Nat, +f0: Nat, +f1: Nat, st: S.Stock(k, g, l, a, 0n, d, n, e, f0, f1)) -> Empty:
  ((x, y), z) = st
  M.clash(y)

def goes_on_by(+t: M.Timing, +o: P.Order2, +tk: B.Tick, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +b: Nat, +p: U32, +turn: Nat, +u: P.Out, +low2: U32, +n2: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +r: P.Ride, +low1: U32, +n1: Nat, +n3: Nat, +sold: Nat, +c: Nat, +wait: Nat, +d: Nat, +e: Nat, +eo: Nat, +f1: Nat, +f2: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat,
  five: U.Five(rest, 0n <> done, P.nap1(r, n1), P.nap2(u, n2), n3, 0n, f1, f2), paid: S.Paid(k, base, 1n+c, d, Nat.add(P.out(u), Nat.add(sold, was))), rid: M.Both(P.Riding(o1, v, r, e), P.Dry(r, f1, l)), lv: P.Leaving(o1, v, u, eo, wait, 1n, f2), few: T.Le(Nat.add(M.len(rest), 1n), m),
  wound: C.Wound(t, c, A.pred(wait), C.cut(C.stepped(t, p))), did: S.Worked(k, g, l, 2n+b, c, d, P.len(r), e, f1, Nat.mul(1n, k))) ->
    P.Fine(t, o, tk, s, f3, al, o1, gp, v, k, g, l, base, was, m, G.settle(0n, G.dump(B.fire_of(tk), P.parts(t, o, s, f3, al), tk, 0n, P.sides(o), G.Moved{G.Craft{P.press(), [0n, 2n+b], C.cut(C.stepped(t, p)), turn}, G.Work{P.cells(2n+b, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}}))):
  (+y, both) = did
  (less, st) = both
  press_ends(t, o, tk, s, f3, al, o1, gp, v, k, 2n+b, p, turn, 2n+b, C.cut(C.stepped(t, p)), turn, u, low2, n2, g, l, base, was, r, low1, n1, n3, sold, c, A.pred(wait), y, e, eo, f1, f2, rest, done, m,
    five, (st, (S.paid_work(k, base, c, d, y, Nat.add(P.out(u), Nat.add(sold, was)), less, paid), wound)), rid, leaving_on(u, o1, v, eo, wait, f2, lv), fewer(M.len(rest), m, few))

# A tick of it.
def goes_on(left: Nat, +t: M.Timing, +o: P.Order2, +tk: B.Tick, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +b: Nat, +p: U32, +turn: Nat, +u: P.Out, +low2: U32, +n2: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +r: P.Ride, +low1: U32, +n1: Nat, +n3: Nat, +sold: Nat, +wait: Nat, +d: Nat, +e: Nat, +eo: Nat, +f1: Nat, +f2: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat,
  +on: M.Yes(U32.is_lt(C.stepped(t, p), C.full(t))), +five: U.Five(rest, 0n <> done, P.nap1(r, n1), P.nap2(u, n2), n3, 0n, f1, f2), +st: S.Stock(k, g, l, 2n+b, left, d, P.len(r), e, 1n, f1), +paid: S.Paid(k, base, left, d, Nat.add(P.out(u), Nat.add(sold, was))), +wound: C.Wound(t, left, wait, p), +rid: M.Both(P.Riding(o1, v, r, e), P.Dry(r, f1, l)), +lv: P.Leaving(o1, v, u, eo, wait, 1n, f2), +few: T.Le(Nat.add(M.len(rest), 1n), m)) ->
    P.Fine(t, o, tk, s, f3, al, o1, gp, v, k, g, l, base, was, m, G.settle(0n, G.dump(B.fire_of(tk), P.parts(t, o, s, f3, al), tk, 0n, P.sides(o), G.Moved{G.Craft{P.press(), [0n, 2n+b], C.cut(C.stepped(t, p)), turn}, G.Work{P.cells(2n+b, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}}))):
  match left:
    case 0n:
      Empty.absurd(P.Fine(t, o, tk, s, f3, al, o1, gp, v, k, g, l, base, was, m, G.settle(0n, G.dump(B.fire_of(tk), P.parts(t, o, s, f3, al), tk, 0n, P.sides(o), G.Moved{G.Craft{P.press(), [0n, 2n+b], C.cut(C.stepped(t, p)), turn}, G.Work{P.cells(2n+b, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}}))), no_left(k, g, l, 2n+b, d, P.len(r), e, 1n, f1, st))
    case 1n++c:
      +both = {C.wound_on(t, c, wait, p, wound, on) : M.Both(T.Le(1n, c), C.Wound(t, c, A.pred(wait), C.cut(C.stepped(t, p))))}
      goes_on_by(t, o, tk, s, f3, al, o1, gp, v, k, b, p, turn, u, low2, n2, g, l, base, was, r, low1, n1, n3, sold, c, wait, d, e, eo, f1, f2, rest, done, m, five, paid, rid, lv, few,
        T.second(T.Le(1n, c), C.Wound(t, c, A.pred(wait), C.cut(C.stepped(t, p))), both),
        S.stock_work(k, g, l, b, c, d, P.len(r), e, f1, T.first(T.Le(1n, c), C.Wound(t, c, A.pred(wait), C.cut(C.stepped(t, p))), both), st))

# Its end: the graphite goes on the empty belt out.

def over_by(+t: M.Timing, +o: P.Order2, +tk: B.Tick, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +b: Nat, +p: U32, +turn: Nat, +low2: U32, +n2: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +r: P.Ride, +low1: U32, +n1: Nat, +n3: Nat, +sold: Nat, +left: Nat, +wait: Nat, +d: Nat, +e: Nat, +eo: Nat, +f1: Nat, +f2: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, +gear: P.Gear(s, o1, gp, v),
  +five: U.Five(rest, 0n <> done, P.nap1(r, n1), n2, n3, 0n, f1, f2), paid: S.Paid(k, base, left, d, Nat.add(sold, was)), +wound: C.Wound(t, 90n, 40n, C.cut((C.stepped(t, p) - C.full(t) : U32))), rid: M.Both(P.Riding(o1, v, r, e), P.Dry(r, f1, l)), +few: T.Le(Nat.add(M.len(rest), 1n), m),
  did: S.Worked(k, g, l, b, 90n, d, P.len(r), e, f1, Nat.mul(left, k))) ->
    P.Fine(t, o, tk, s, f3, al, o1, gp, v, k, g, l, base, was, m, G.settle(0n, G.dump(B.fire_of(tk), P.parts(t, o, s, f3, al), tk, 0n, P.sides(o), G.Moved{G.Craft{P.press(), [0n, b], C.cut((C.stepped(t, p) - C.full(t) : U32)), next_turn(o)}, G.Work{P.cells(2n+b, p, turn, r, low1, n1, P.O1{0}, M.one(), 0n, n3), done, M.wake(Nat.is_eq(n2, 60n), 2n, rest), sold, False{}, False{}}}))):
  (+y, both) = did
  (less, st) = both
  +todo = {M.wake(Nat.is_eq(n2, 60n), 2n, rest) : +List<Nat>}
  press_ends(t, o, tk, s, f3, al, o1, gp, v, k, 2n+b, p, turn, b, C.cut((C.stepped(t, p) - C.full(t) : U32)), next_turn(o), P.O1{0}, M.one(), 0n, g, l, base, was, r, low1, n1, n3, sold, 90n, 40n, y, e, 29n, f1, L.count(todo, 2n), todo, done, m,
    U.five_woke2(rest, 0n <> done, P.nap1(r, n1), n2, n3, 0n, f1, f2, five), (st, (S.paid_over(k, base, left, d, y, Nat.add(sold, was), less, paid), wound)), rid,
    ((D.k10(), P.anywhere(s, o1, gp, v, 0, gear)), ({==}, out_time(L.count(todo, 2n)))), woken_few(Nat.is_eq(n2, 60n), rest, m, few))

def craft_over(u: P.Out, +t: M.Timing, +o: P.Order2, +tk: B.Tick, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +b: Nat, +p: U32, +turn: Nat, +low2: U32, +n2: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +r: P.Ride, +low1: U32, +n1: Nat, +n3: Nat, +sold: Nat, +left: Nat, +wait: Nat, +d: Nat, +e: Nat, +eo: Nat, +f1: Nat, +f2: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, +gear: P.Gear(s, o1, gp, v), +ends: M.No(U32.is_lt(C.stepped(t, p), C.full(t))), +most: T.Le(f2, 1n), +five: U.Five(rest, 0n <> done, P.nap1(r, n1), P.nap2(u, n2), n3, 0n, f1, f2), +st: S.Stock(k, g, l, 2n+b, left, d, P.len(r), e, 1n, f1), +paid: S.Paid(k, base, left, d, Nat.add(P.out(u), Nat.add(sold, was))), +wound: C.Wound(t, left, wait, p), +rid: M.Both(P.Riding(o1, v, r, e), P.Dry(r, f1, l)), +lv: P.Leaving(o1, v, u, eo, wait, 1n, f2), +few: T.Le(Nat.add(M.len(rest), 1n), m)) ->
    P.Fine(t, o, tk, s, f3, al, o1, gp, v, k, g, l, base, was, m, G.settle(0n, G.dump(B.fire_of(tk), P.parts(t, o, s, f3, al), tk, 0n, P.sides(o), G.crafted(G.unload(P.parts(t, o, s, f3, al), tk, 0n, P.sides(o), turn, G.only(0n, None{}), G.Work{P.cells(2n+b, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}), P.press(), [0n, b], C.cut((C.stepped(t, p) - C.full(t) : U32)), turn, G.Work{P.cells(2n+b, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}})))):
  match u:
    case P.O0{}:
      %Equal.sym(Maybe<&2, G.Sent>, G.unload(P.parts(t, o, s, f3, al), tk, 0n, P.sides(o), turn, G.only(0n, None{}), G.Work{P.cells(2n+b, p, turn, r, low1, n1, P.O0{}, low2, n2, n3), done, rest, sold, False{}, False{}}), Some{G.Sent{next_turn(o), 0n, G.Work{P.cells(2n+b, p, turn, r, low1, n1, P.O1{0}, M.one(), 0n, n3), done, M.wake(Nat.is_eq(n2, 60n), 2n, rest), sold, False{}, False{}}}}, goes_out(t, o, tk, s, f3, al, 2n+b, p, turn, r, low1, n1, low2, n2, n3, sold, rest, done, turn)) :
        P.Fine(t, o, tk, s, f3, al, o1, gp, v, k, g, l, base, was, m, G.settle(0n, G.dump(B.fire_of(tk), P.parts(t, o, s, f3, al), tk, 0n, P.sides(o), G.crafted(_, P.press(), [0n, b], C.cut((C.stepped(t, p) - C.full(t) : U32)), turn, G.Work{P.cells(2n+b, p, turn, r, low1, n1, P.O0{}, low2, n2, n3), done, rest, sold, False{}, False{}}))))
      over_by(t, o, tk, s, f3, al, o1, gp, v, k, b, p, turn, low2, n2, g, l, base, was, r, low1, n1, n3, sold, left, wait, d, e, eo, f1, f2, rest, done, m, gear, five, paid, C.wound_over(t, left, wait, p, wound, ends), rid, few, S.stock_over(k, g, l, b, left, d, P.len(r), e, f1, st))
    case P.O1{+x}:
      (near, (some, room)) = lv
      Empty.absurd(P.Fine(t, o, tk, s, f3, al, o1, gp, v, k, g, l, base, was, m, G.settle(0n, G.dump(B.fire_of(tk), P.parts(t, o, s, f3, al), tk, 0n, P.sides(o), G.crafted(G.unload(P.parts(t, o, s, f3, al), tk, 0n, P.sides(o), turn, G.only(0n, None{}), G.Work{P.cells(2n+b, p, turn, r, low1, n1, P.O1{x}, low2, n2, n3), done, rest, sold, False{}, False{}}), P.press(), [0n, b], C.cut((C.stepped(t, p) - C.full(t) : U32)), turn, G.Work{P.cells(2n+b, p, turn, r, low1, n1, P.O1{x}, low2, n2, n3), done, rest, sold, False{}, False{}})))), blocked(wait, t, left, p, eo, f2, some, most, room, wound, ends))

# ---- The press's turn ----

def heats(c: Bool, +t: M.Timing, +o: P.Order2, +tk: B.Tick, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +b: Nat, +p: U32, +turn: Nat, +u: P.Out, +low2: U32, +n2: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +r: P.Ride, +low1: U32, +n1: Nat, +n3: Nat, +sold: Nat, +left: Nat, +wait: Nat, +d: Nat, +e: Nat, +eo: Nat, +f1: Nat, +f2: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, +ec: {U32.is_lt(C.stepped(t, p), C.full(t)) == c : Bool}, +gear: P.Gear(s, o1, gp, v), +most: T.Le(f2, 1n), +five: U.Five(rest, 0n <> done, P.nap1(r, n1), P.nap2(u, n2), n3, 0n, f1, f2), +st: S.Stock(k, g, l, 2n+b, left, d, P.len(r), e, 1n, f1), +paid: S.Paid(k, base, left, d, Nat.add(P.out(u), Nat.add(sold, was))), +wound: C.Wound(t, left, wait, p), +rid: M.Both(P.Riding(o1, v, r, e), P.Dry(r, f1, l)), +lv: P.Leaving(o1, v, u, eo, wait, 1n, f2), +few: T.Le(Nat.add(M.len(rest), 1n), m)) ->
    P.Fine(t, o, tk, s, f3, al, o1, gp, v, k, g, l, base, was, m, G.settle(0n, G.dump(B.fire_of(tk), P.parts(t, o, s, f3, al), tk, 0n, P.sides(o), G.heat(c, P.press(), [0n, 2n+b], C.stepped(t, p), C.full(t), turn, P.parts(t, o, s, f3, al), tk, 0n, P.sides(o), G.Work{P.cells(2n+b, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}})))):
  match c:
    case True{}:
      goes_on(left, t, o, tk, s, f3, al, o1, gp, v, k, b, p, turn, u, low2, n2, g, l, base, was, r, low1, n1, n3, sold, wait, d, e, eo, f1, f2, rest, done, m, ec, five, st, paid, wound, rid, lv, few)
    case False{}:
      %Equal.sym(Nat, Nat.sub(b, 0n), b, sub_zero(b)) : P.Fine(t, o, tk, s, f3, al, o1, gp, v, k, g, l, base, was, m, G.settle(0n, G.dump(B.fire_of(tk), P.parts(t, o, s, f3, al), tk, 0n, P.sides(o), G.crafted(G.unload(P.parts(t, o, s, f3, al), tk, 0n, P.sides(o), turn, G.only(0n, None{}), G.Work{P.cells(2n+b, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}), P.press(), [0n, _], C.cut((C.stepped(t, p) - C.full(t) : U32)), turn, G.Work{P.cells(2n+b, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}))))
      craft_over(u, t, o, tk, s, f3, al, o1, gp, v, k, b, p, turn, low2, n2, g, l, base, was, r, low1, n1, n3, sold, left, wait, d, e, eo, f1, f2, rest, done, m, gear, ec, most, five, st, paid, wound, rid, lv, few)

def cooks(c: Bool, +t: M.Timing, +o: P.Order2, +tk: B.Tick, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +ec: {c == True{} : Bool}, +b: Nat, +p: U32, +turn: Nat, +u: P.Out, +low2: U32, +n2: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +r: P.Ride, +low1: U32, +n1: Nat, +n3: Nat, +sold: Nat, +left: Nat, +wait: Nat, +d: Nat, +e: Nat, +eo: Nat, +f1: Nat, +f2: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, +gear: P.Gear(s, o1, gp, v), +most: T.Le(f2, 1n), +five: U.Five(rest, 0n <> done, P.nap1(r, n1), P.nap2(u, n2), n3, 0n, f1, f2), +st: S.Stock(k, g, l, 2n+b, left, d, P.len(r), e, 1n, f1), +paid: S.Paid(k, base, left, d, Nat.add(P.out(u), Nat.add(sold, was))), +wound: C.Wound(t, left, wait, p), +rid: M.Both(P.Riding(o1, v, r, e), P.Dry(r, f1, l)), +lv: P.Leaving(o1, v, u, eo, wait, 1n, f2), +few: T.Le(Nat.add(M.len(rest), 1n), m)) ->
    P.Fine(t, o, tk, s, f3, al, o1, gp, v, k, g, l, base, was, m, G.settle(0n, G.dump(B.fire_of(tk), P.parts(t, o, s, f3, al), tk, 0n, P.sides(o), G.cook(c, P.press(), [0n, 2n+b], p, turn, C.gain(t), C.full(t), P.parts(t, o, s, f3, al), tk, 0n, P.sides(o), G.Work{P.cells(2n+b, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}})))):
  match c:
    case True{}:
      heats(U32.is_lt(C.stepped(t, p), C.full(t)), t, o, tk, s, f3, al, o1, gp, v, k, b, p, turn, u, low2, n2, g, l, base, was, r, low1, n1, n3, sold, left, wait, d, e, eo, f1, f2, rest, done, m, {==}, gear, most, five, st, paid, wound, rid, lv, few)
    case False{}:
      Empty.absurd(P.Fine(t, o, tk, s, f3, al, o1, gp, v, k, g, l, base, was, m, G.settle(0n, G.dump(B.fire_of(tk), P.parts(t, o, s, f3, al), tk, 0n, P.sides(o), G.cook(False{}, P.press(), [0n, 2n+b], p, turn, C.gain(t), C.full(t), P.parts(t, o, s, f3, al), tk, 0n, P.sides(o), G.Work{P.cells(2n+b, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}})))), A.false_true(ec))

def two_there(b: Nat) -> {(Nat.is_le(2n, 2n+b) && True{}) == True{} : Bool}:
  match b:
    case 0n:
      {==}
    case 1n+c:
      {==}

def press_turn(a: Nat, +t: M.Timing, +o: P.Order2, +tk: B.Tick, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +p: U32, +turn: Nat, +u: P.Out, +low2: U32, +n2: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +r: P.Ride, +low1: U32, +n1: Nat, +n3: Nat, +sold: Nat, +left: Nat, +wait: Nat, +d: Nat, +e: Nat, +eo: Nat, +f1: Nat, +f2: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, +gear: P.Gear(s, o1, gp, v), +most: T.Le(f2, 1n), +five: U.Five(rest, 0n <> done, P.nap1(r, n1), P.nap2(u, n2), n3, 0n, f1, f2), +st: S.Stock(k, g, l, a, left, d, P.len(r), e, 1n, f1), +paid: S.Paid(k, base, left, d, Nat.add(P.out(u), Nat.add(sold, was))), +wound: C.Wound(t, left, wait, p), +rid: M.Both(P.Riding(o1, v, r, e), P.Dry(r, f1, l)), +lv: P.Leaving(o1, v, u, eo, wait, 1n, f2), +few: T.Le(Nat.add(M.len(rest), 1n), m)) ->
    P.Fine(t, o, tk, s, f3, al, o1, gp, v, k, g, l, base, was, m, G.visit(Some{G.Craft{P.press(), [0n, a], p, turn}}, Some{G.Oven{True{}, False{}, C.gain(t), C.full(t), P.sides(o)}}, P.parts(t, o, s, f3, al), tk, 0n, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}})):
  match a:
    case 0n:
      press_ends(t, o, tk, s, f3, al, o1, gp, v, k, 0n, p, turn, 0n, p, turn, u, low2, n2, g, l, base, was, r, low1, n1, n3, sold, left, wait, d, e, eo, f1, f2, rest, done, m, five, (S.stock_wait(k, g, l, 0n, left, d, P.len(r), e, 1n, f1, {==}, st), (paid, wound)), rid, leaving_idle(u, o1, v, eo, wait, f2, lv), fewer(M.len(rest), m, few))
    case 1n:
      press_ends(t, o, tk, s, f3, al, o1, gp, v, k, 1n, p, turn, 1n, p, turn, u, low2, n2, g, l, base, was, r, low1, n1, n3, sold, left, wait, d, e, eo, f1, f2, rest, done, m, five, (S.stock_wait(k, g, l, 1n, left, d, P.len(r), e, 1n, f1, {==}, st), (paid, wound)), rid, leaving_idle(u, o1, v, eo, wait, f2, lv), fewer(M.len(rest), m, few))
    case 2n++b:
      cooks((Nat.is_le(2n, 2n+b) && True{}), t, o, tk, s, f3, al, o1, gp, v, k, two_there(b), b, p, turn, u, low2, n2, g, l, base, was, r, low1, n1, n3, sold, left, wait, d, e, eo, f1, f2, rest, done, m, gear, most, five, st, paid, wound, rid, lv, few)
