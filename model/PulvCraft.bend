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
import ./PulvClock.bend as C
import ./PulvSums.bend as S
import ./PulvOne.bend as P
import ./PulvTurns.bend as U
import ./Timing.bend as T

# The pulverizer of PulvOne: idle, at work, and at the end of a craft.
# Written by explore/pulver/proof/pre.py from craft.src, after PressCraft of claude/bend2-graphite.


# The store for sand is empty, so the timer for it does nothing.
def dump_same(f: Bool, +t: M.Timing, +tk: B.Tick, +s: U32, +s2: U32, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +a: Nat, +p: U32, +turn: Nat, +w: G.Work) ->
    {G.dump(f, P.parts(t, s, s2), tk, 0n, P.sides(), G.Moved{G.Craft{P.oven(), [0n, a], p, turn}, w}) == G.Moved{G.Craft{P.oven(), [0n, a], p, turn}, w} : G.Moved}:
  match f:
    case True{}:
      {==}
    case False{}:
      {==}

def chill_off(b: Bool, +k: Nat, +d: Nat) -> P.Chill(b, 0n, k, d):
  match b:
    case True{}:
      Unit{}
    case False{}:
      Unit{}

# After its turn the pulverizer is a new state.
def oven_ends(+t: M.Timing, +tk: B.Tick, +s: U32, +s2: U32, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +a0: Nat, +p1: U32, +t0: Nat, +a: Nat, +u: P.Out, +y: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +p0: U32, +had: Nat, +p: U32, +turn: Nat, +r: P.Ride, +low1: U32, +n1: Nat, +low2: U32, +n2: Nat, +n3: Nat, +sold: Nat, +left: Nat, +w: Nat, +d: Nat, +e: Nat, +eo: Nat, +f1: Nat, +f2: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat,
  five: U.Five(rest, 0n <> done, P.nap1(r, n1), P.nap2(u, n2), n3, 0n, f1, f2), made: P.Made(t, k, g, l, base, had, a, p, left, w, d, P.len(r), e, y, 0n, f1, Nat.add(P.out(u), Nat.add(sold, was))), pace: P.Pace(t, 0n, y, p0, p),
  rid: M.Both(P.Riding(o1, v, r, e), P.Dry(r, f1, l)), lv: P.Leaving(o1, v, u, eo, w, 0n, f2), few: T.Le(Nat.add(M.len(rest), 0n), m)) ->
    P.Fine(t, tk, s, s2, o1, gp, v, k, g, l, base, was, p0, had, m, G.settle(0n, G.dump(B.fire_of(tk), P.parts(t, s, s2), tk, 0n, P.sides(), G.Moved{G.Craft{P.oven(), [0n, a], p, turn}, G.Work{P.cells(a0, p1, t0, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}}))):
  %Equal.sym(G.Moved, G.dump(B.fire_of(tk), P.parts(t, s, s2), tk, 0n, P.sides(), G.Moved{G.Craft{P.oven(), [0n, a], p, turn}, G.Work{P.cells(a0, p1, t0, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}}), G.Moved{G.Craft{P.oven(), [0n, a], p, turn}, G.Work{P.cells(a0, p1, t0, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}}, dump_same(B.fire_of(tk), t, tk, s, s2, o1, gp, v, k, a, p, turn, G.Work{P.cells(a0, p1, t0, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}})) :
    P.Fine(t, tk, s, s2, o1, gp, v, k, g, l, base, was, p0, had, m, G.settle(0n, _))
  (P.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}, (P.Gh{left, w, d, e, eo, y, 0n, f1, f2}, (rest, (0n <> done, ({==}, ((five, (made, ((pace, chill_off(B.warm_of(tk), k, d)), (rid, lv)))), few))))))

# ---- Where the sand goes ----

# Through the sorter onto the belt out, whoever's turn it is: the node takes nothing, and the belt in faces the sorter.
def goes_out(+t: M.Timing, +tk: B.Tick, +s: U32, +s2: U32, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +a: Nat, +p: U32, turn: Nat, r: P.Ride, +low1: U32, +n1: Nat, +low2: U32, +n2: Nat, +n3: Nat, +sold: Nat, +rest: +List<Nat>, +done: +List<Nat>, +at: Nat) ->
    {G.unload(P.parts(t, s, s2), tk, 0n, P.sides(), turn, G.only(0n, None{}), G.Work{P.cells(a, p, at, r, low1, n1, P.O0{}, low2, n2, n3), done, rest, sold, False{}, False{}}) ==
      Some{G.Sent{1n, 0n, G.Work{P.cells(a, p, at, r, low1, n1, P.O1{0}, M.one(), 0n, n3), done, M.wake(Nat.is_eq(n2, 60n), 4n, rest), sold, False{}, False{}}}} : Maybe<&2, G.Sent>}:
  match turn r:
    case 0n P.R0{}:
      {==}
    case 0n P.R1{p1}:
      {==}
    case 0n P.R2{p1, p2}:
      {==}
    case 0n P.R3{p1, p2, p3}:
      {==}
    case 1n+x P.R0{}:
      {==}
    case 1n+x P.R1{p1}:
      {==}
    case 1n+x P.R2{p1, p2}:
      {==}
    case 1n+x P.R3{p1, p2, p3}:
      {==}

# ---- Small sums ----

def and_true(b: Bool) -> {(b && True{}) == b : Bool}:
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def and_false(b: Bool) -> {(b && False{}) == False{} : Bool}:
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def sub_zero(b: Nat) -> {Nat.sub(b, 0n) == b : Nat}:
  match b:
    case 0n:
      {==}
    case 1n+c:
      {==}

def still_room(w: Nat, +eo: Nat, +f2: Nat, h: T.Le(Nat.add(eo, 1n), Nat.add(w, f2))) -> T.Le(Nat.add(eo, 0n), Nat.add(A.pred(w), f2)):
  match w:
    case 0n:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.K{0n}, T.V{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.K{0n}, T.V{1n}}}], [eo, f2], (h, Unit{}), {==})
    case 1n++c:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}}], [eo, c, f2], (h, Unit{}), {==})

def leaving_on(u: P.Out, +o1: U32, +v: Nat, +eo: Nat, +w: Nat, +f2: Nat, h: P.Leaving(o1, v, u, eo, w, 1n, f2)) -> P.Leaving(o1, v, u, eo, A.pred(w), 0n, f2):
  match u:
    case P.O0{}:
      Unit{}
    case P.O1{+x}:
      (a, (b, c)) = h
      (a, (b, still_room(w, eo, f2, c)))

def leaving_idle(u: P.Out, +o1: U32, +v: Nat, +eo: Nat, +w: Nat, +f2: Nat, h: P.Leaving(o1, v, u, eo, w, 1n, f2)) -> P.Leaving(o1, v, u, eo, w, 0n, f2):
  match u:
    case P.O0{}:
      Unit{}
    case P.O1{+x}:
      (a, (b, c)) = h
      (a, (b, T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.V{1n}, T.V{2n}}}], [eo, w, f2], (c, Unit{}), {==})))

def fewer(+x: Nat, +m: Nat, +h: T.Le(Nat.add(x, 1n), m)) -> T.Le(Nat.add(x, 0n), m):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.V{1n}}, [T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.V{1n}}], [x, m], (h, Unit{}), {==})

def woken_sum(+x: Nat, +y: Nat, +m: Nat, +h: T.Le(x, Nat.add(1n, y)), +g: T.Le(Nat.add(y, 1n), m)) -> T.Le(Nat.add(x, 0n), m):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.V{1n}}, [T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.V{2n}}}, T.Claim{T.Plus{T.V{2n}, T.K{1n}}, T.V{1n}}], [x, m, y], (h, (g, Unit{})), {==})

def out_time(+f: Nat) -> T.Le(Nat.add(29n, 0n), Nat.add(39n, f)):
  T.lin(T.Claim{T.Plus{T.K{29n}, T.K{0n}}, T.Plus{T.K{39n}, T.V{0n}}}, [], [f], Unit{}, {==})

def woken_few(b: Bool, +rest: +List<Nat>, +m: Nat, +h: T.Le(Nat.add(M.len(rest), 1n), m)) -> T.Le(Nat.add(M.len(M.wake(b, 4n, rest)), 0n), m):
  +c = b
  woken_sum(M.len(M.wake(c, 4n, rest)), M.len(rest), m, O.len_woke(c, 4n, rest), h)

# The craft can't end in this tick while ticks are left that surely don't end it.
def no_calm(+t: M.Timing, +left: Nat, +j: Nat, +p: U32, w: C.Wound(t, left, 1n+j, p), +ends: M.No(U32.is_lt(C.stepped(t, p), C.full(t)))) -> Empty:
  A.true_false(Equal.trans(Bool, True{}, U32.is_lt(C.stepped(t, p), C.full(t)), False{}, Equal.sym(Bool, U32.is_lt(C.stepped(t, p), C.full(t)), True{}, C.calm_on(t, left, j, p, w)), ends))

# So it can't end while sand is on the belt out.
def no_wait(+eo: Nat, +f2: Nat, +some: T.Le(1n, eo), +most: T.Le(f2, 1n), +h: T.Le(Nat.add(eo, 1n), Nat.add(0n, f2))) -> T.Le(1n, 0n):
  T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.K{1n}, T.V{0n}}, T.Claim{T.V{1n}, T.K{1n}}, T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.K{0n}, T.V{1n}}}], [eo, f2], (some, (most, (h, Unit{}))), {==})

# ---- The progress, as the law counts it ----

def paced_at(+t: M.Timing, +p0: U32, +p: U32, +c: Bool, +same: {p == p0 : U32}, +ec: {U32.is_lt(C.stepped(t, p), C.full(t)) == c : Bool}) -> {C.cut(M.pick(c, C.stepped(t, p), (C.stepped(t, p) - C.full(t) : U32))) == P.turned(t, p0) : U32}:
  %same : {C.cut(M.pick(c, C.stepped(t, p), (C.stepped(t, p) - C.full(t) : U32))) == P.turned(t, _) : U32}
  %ec : {C.cut(M.pick(_, C.stepped(t, p), (C.stepped(t, p) - C.full(t) : U32))) == P.turned(t, p) : U32}
  {==}

# ---- A craft in work ----


def goes_on_by(+t: M.Timing, +tk: B.Tick, +s: U32, +s2: U32, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +b: Nat, +u: P.Out, +c: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +p0: U32, +had: Nat, +p: U32, +turn: Nat, +r: P.Ride, +low1: U32, +n1: Nat, +low2: U32, +n2: Nat, +n3: Nat, +sold: Nat, +left: Nat, +w: Nat, +d: Nat, +e: Nat, +eo: Nat, +f1: Nat, +f2: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, +pace: {C.cut(C.stepped(t, p)) == P.turned(t, p0) : U32}, five: U.Five(rest, 0n <> done, P.nap1(r, n1), P.nap2(u, n2), n3, 0n, f1, f2), +dn: S.Done(k, base, had, d), +tal: S.Tally(t, had, 1n+c, Nat.add(P.out(u), Nat.add(sold, was))),
  rid: M.Both(P.Riding(o1, v, r, e), P.Dry(r, f1, l)), lv: P.Leaving(o1, v, u, eo, w, 1n, f2), +few: T.Le(Nat.add(M.len(rest), 1n), m), wound: C.Wound(t, c, A.pred(w), C.cut(C.stepped(t, p))), did: S.Worked(k, g, l, 1n+b, A.pred(w), d, P.len(r), e, f1)) -> P.Fine(t, tk, s, s2, o1, gp, v, k, g, l, base, was, p0, had, m, G.settle(0n, G.dump(B.fire_of(tk), P.parts(t, s, s2), tk, 0n, P.sides(), G.Moved{G.Craft{P.oven(), [0n, 1n+b], C.cut(C.stepped(t, p)), turn}, G.Work{P.cells(1n+b, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}}))):
  (+y, both) = did
  (less, st) = both
  oven_ends(t, tk, s, s2, o1, gp, v, k, 1n+b, p, turn, 1n+b, u, 1n, g, l, base, was, p0, had, C.cut(C.stepped(t, p)), turn, r, low1, n1, low2, n2, n3, sold, c, A.pred(w), y, e, eo, f1, f2, rest, done, m,
    five, (st, ((S.done_work(k, base, had, d, y, less, dn), S.tally_work(t, had, c, Nat.add(P.out(u), Nat.add(sold, was)), tal)), wound)), pace, rid, leaving_on(u, o1, v, eo, w, f2, lv), fewer(M.len(rest), m, few))

# A craft that isn't done has a tick to go.
def some_left(left: Nat, +t: M.Timing, +w: Nat, +p: U32, +h: C.Wound(t, left, w, p)) -> T.Le(1n, left):
  match left:
    case 0n:
      Empty.absurd(T.Le(1n, 0n), M.clash(Equal.trans(Bool, False{}, U32.is_lt(p, C.full(t)), True{},
        Equal.sym(Bool, U32.is_lt(p, C.full(t)), False{}, C.not_under(p, C.full(t), T.below_trans(C.full(t), C.mark(t, 0n), p, C.marks_end(t), C.mark_of(t, 0n, w, p, h)), U32.is_lt(p, C.full(t)), {==})),
        C.low_of(t, 0n, w, p, h))))
    case 1n+c:
      A.zero_le(c)

# A tick of it.
def goes_on(left: Nat, +t: M.Timing, +tk: B.Tick, +s: U32, +s2: U32, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +b: Nat, +u: P.Out, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +p0: U32, +had: Nat, +p: U32, +turn: Nat, +r: P.Ride, +low1: U32, +n1: Nat, +low2: U32, +n2: Nat, +n3: Nat, +sold: Nat, +w: Nat, +d: Nat, +e: Nat, +eo: Nat, +f1: Nat, +f2: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, +on: M.Yes(U32.is_lt(C.stepped(t, p), C.full(t))), +five: U.Five(rest, 0n <> done, P.nap1(r, n1), P.nap2(u, n2), n3, 0n, f1, f2), +st: S.Stock(k, g, l, 1n+b, w, d, P.len(r), e, 1n, f1), +dn: S.Done(k, base, had, d), +tal: S.Tally(t, had, left, Nat.add(P.out(u), Nat.add(sold, was))), +wound: C.Wound(t, left, w, p), +same: {p == p0 : U32}, +rid: M.Both(P.Riding(o1, v, r, e), P.Dry(r, f1, l)), +lv: P.Leaving(o1, v, u, eo, w, 1n, f2), +few: T.Le(Nat.add(M.len(rest), 1n), m)) -> P.Fine(t, tk, s, s2, o1, gp, v, k, g, l, base, was, p0, had, m, G.settle(0n, G.dump(B.fire_of(tk), P.parts(t, s, s2), tk, 0n, P.sides(), G.Moved{G.Craft{P.oven(), [0n, 1n+b], C.cut(C.stepped(t, p)), turn}, G.Work{P.cells(1n+b, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}}))):
  match left:
    case 0n:
      Empty.absurd(P.Fine(t, tk, s, s2, o1, gp, v, k, g, l, base, was, p0, had, m, G.settle(0n, G.dump(B.fire_of(tk), P.parts(t, s, s2), tk, 0n, P.sides(), G.Moved{G.Craft{P.oven(), [0n, 1n+b], C.cut(C.stepped(t, p)), turn}, G.Work{P.cells(1n+b, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}}))), M.clash(some_left(0n, t, w, p, wound)))
    case 1n++c:
      goes_on_by(t, tk, s, s2, o1, gp, v, k, b, u, c, g, l, base, was, p0, had, p, turn, r, low1, n1, low2, n2, n3, sold, 1n+c, w, d, e, eo, f1, f2, rest, done, m, paced_at(t, p0, p, True{}, same, on), five, dn, tal, rid, lv, few,
        T.second(T.Le(1n, c), C.Wound(t, c, A.pred(w), C.cut(C.stepped(t, p))), C.wound_on(t, c, w, p, wound, on)), S.stock_work(k, g, l, b, w, d, P.len(r), e, f1, st))

# Its end: the sand goes on the empty belt out.

def over_by(+t: M.Timing, +tk: B.Tick, +s: U32, +s2: U32, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +b: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +p0: U32, +had: Nat, +p: U32, +turn: Nat, +r: P.Ride, +low1: U32, +n1: Nat, +low2: U32, +n2: Nat, +n3: Nat, +sold: Nat, +left: Nat, +w: Nat, +d: Nat, +e: Nat, +eo: Nat, +f1: Nat, +f2: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, +gear: P.Gear(s2, o1, gp, v), +some: T.Le(1n, left), +pace: {C.cut((C.stepped(t, p) - C.full(t) : U32)) == P.turned(t, p0) : U32},
  +five: U.Five(rest, 0n <> done, P.nap1(r, n1), n2, n3, 0n, f1, f2), +dn: S.Done(k, base, had, d), +tal: S.Tally(t, had, left, Nat.add(sold, was)), +wound: C.Wound(t, C.ticks(t), 39n, C.cut((C.stepped(t, p) - C.full(t) : U32))), rid: M.Both(P.Riding(o1, v, r, e), P.Dry(r, f1, l)), +few: T.Le(Nat.add(M.len(rest), 1n), m),
  did: S.Worked(k, g, l, b, 39n, d, P.len(r), e, f1)) -> P.Fine(t, tk, s, s2, o1, gp, v, k, g, l, base, was, p0, had, m, G.settle(0n, G.dump(B.fire_of(tk), P.parts(t, s, s2), tk, 0n, P.sides(), G.Moved{G.Craft{P.oven(), [0n, b], C.cut((C.stepped(t, p) - C.full(t) : U32)), 1n}, G.Work{P.cells(1n+b, p, turn, r, low1, n1, P.O1{0}, M.one(), 0n, n3), done, M.wake(Nat.is_eq(n2, 60n), 4n, rest), sold, False{}, False{}}}))):
  (+y, both) = did
  (less, st) = both
  +todo = {M.wake(Nat.is_eq(n2, 60n), 4n, rest) : +List<Nat>}
  oven_ends(t, tk, s, s2, o1, gp, v, k, 1n+b, p, turn, b, P.O1{0}, 1n, g, l, base, was, p0, had, C.cut((C.stepped(t, p) - C.full(t) : U32)), 1n, r, low1, n1, M.one(), 0n, n3, sold, C.ticks(t), 39n, y, e, 29n, f1, L.count(todo, 4n), todo, done, m,
    U.five_woke2(rest, 0n <> done, P.nap1(r, n1), n2, n3, 0n, f1, f2, five), (st, ((S.done_work(k, base, had, d, y, less, dn), S.tally_over(t, had, left, Nat.add(sold, was), some, tal)), wound)), pace, rid,
    ((D.k10(), P.anywhere(s2, o1, gp, v, 0, gear)), ({==}, out_time(L.count(todo, 4n)))), woken_few(Nat.is_eq(n2, 60n), rest, m, few))

def craft_over(u: P.Out, w: Nat, +t: M.Timing, +tk: B.Tick, +s: U32, +s2: U32, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +b: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +p0: U32, +had: Nat, +p: U32, +turn: Nat, +r: P.Ride, +low1: U32, +n1: Nat, +low2: U32, +n2: Nat, +n3: Nat, +sold: Nat, +left: Nat, +d: Nat, +e: Nat, +eo: Nat, +f1: Nat, +f2: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat,
  +gear: P.Gear(s2, o1, gp, v), +ends: M.No(U32.is_lt(C.stepped(t, p), C.full(t))), +most: T.Le(f2, 1n), +five: U.Five(rest, 0n <> done, P.nap1(r, n1), P.nap2(u, n2), n3, 0n, f1, f2), +st: S.Stock(k, g, l, 1n+b, w, d, P.len(r), e, 1n, f1), +dn: S.Done(k, base, had, d), +tal: S.Tally(t, had, left, Nat.add(P.out(u), Nat.add(sold, was))), +wound: C.Wound(t, left, w, p), +same: {p == p0 : U32}, +rid: M.Both(P.Riding(o1, v, r, e), P.Dry(r, f1, l)), +lv: P.Leaving(o1, v, u, eo, w, 1n, f2), +few: T.Le(Nat.add(M.len(rest), 1n), m)) -> P.Fine(t, tk, s, s2, o1, gp, v, k, g, l, base, was, p0, had, m, G.settle(0n, G.dump(B.fire_of(tk), P.parts(t, s, s2), tk, 0n, P.sides(), G.crafted(G.unload(P.parts(t, s, s2), tk, 0n, P.sides(), turn, G.only(0n, None{}), G.Work{P.cells(1n+b, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}), P.oven(), [0n, b], C.cut((C.stepped(t, p) - C.full(t) : U32)), turn, G.Work{P.cells(1n+b, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}})))):
  match u w:
    case +u 1n++j:
      Empty.absurd(P.Fine(t, tk, s, s2, o1, gp, v, k, g, l, base, was, p0, had, m, G.settle(0n, G.dump(B.fire_of(tk), P.parts(t, s, s2), tk, 0n, P.sides(), G.crafted(G.unload(P.parts(t, s, s2), tk, 0n, P.sides(), turn, G.only(0n, None{}), G.Work{P.cells(1n+b, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}), P.oven(), [0n, b], C.cut((C.stepped(t, p) - C.full(t) : U32)), turn, G.Work{P.cells(1n+b, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}})))), no_calm(t, left, j, p, wound, ends))
    case P.O0{} 0n:
      %Equal.sym(Maybe<&2, G.Sent>, G.unload(P.parts(t, s, s2), tk, 0n, P.sides(), turn, G.only(0n, None{}), G.Work{P.cells(1n+b, p, turn, r, low1, n1, P.O0{}, low2, n2, n3), done, rest, sold, False{}, False{}}), Some{G.Sent{1n, 0n, G.Work{P.cells(1n+b, p, turn, r, low1, n1, P.O1{0}, M.one(), 0n, n3), done, M.wake(Nat.is_eq(n2, 60n), 4n, rest), sold, False{}, False{}}}}, goes_out(t, tk, s, s2, o1, gp, v, k, 1n+b, p, turn, r, low1, n1, low2, n2, n3, sold, rest, done, turn)) :
        P.Fine(t, tk, s, s2, o1, gp, v, k, g, l, base, was, p0, had, m, G.settle(0n, G.dump(B.fire_of(tk), P.parts(t, s, s2), tk, 0n, P.sides(), G.crafted(_, P.oven(), [0n, b], C.cut((C.stepped(t, p) - C.full(t) : U32)), turn, G.Work{P.cells(1n+b, p, turn, r, low1, n1, P.O0{}, low2, n2, n3), done, rest, sold, False{}, False{}}))))
      over_by(t, tk, s, s2, o1, gp, v, k, b, g, l, base, was, p0, had, p, turn, r, low1, n1, low2, n2, n3, sold, left, 0n, d, e, eo, f1, f2, rest, done, m, gear, some_left(left, t, 0n, p, wound), paced_at(t, p0, p, False{}, same, ends),
        five, dn, tal, C.wound_over(t, left, 0n, p, wound, ends), rid, few, S.stock_over(k, g, l, b, d, P.len(r), e, f1, st))
    case P.O1{+x} 0n:
      (near, (go, room)) = lv
      Empty.absurd(P.Fine(t, tk, s, s2, o1, gp, v, k, g, l, base, was, p0, had, m, G.settle(0n, G.dump(B.fire_of(tk), P.parts(t, s, s2), tk, 0n, P.sides(), G.crafted(G.unload(P.parts(t, s, s2), tk, 0n, P.sides(), turn, G.only(0n, None{}), G.Work{P.cells(1n+b, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}), P.oven(), [0n, b], C.cut((C.stepped(t, p) - C.full(t) : U32)), turn, G.Work{P.cells(1n+b, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}})))), M.clash(no_wait(eo, f2, go, most, room)))

# ---- The pulverizer's turn ----

def heats(c: Bool, +t: M.Timing, +tk: B.Tick, +s: U32, +s2: U32, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +b: Nat, +u: P.Out, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +p0: U32, +had: Nat, +p: U32, +turn: Nat, +r: P.Ride, +low1: U32, +n1: Nat, +low2: U32, +n2: Nat, +n3: Nat, +sold: Nat, +left: Nat, +w: Nat, +d: Nat, +e: Nat, +eo: Nat, +f1: Nat, +f2: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, +ec: {U32.is_lt(C.stepped(t, p), C.full(t)) == c : Bool}, +gear: P.Gear(s2, o1, gp, v), +most: T.Le(f2, 1n), +five: U.Five(rest, 0n <> done, P.nap1(r, n1), P.nap2(u, n2), n3, 0n, f1, f2), +st: S.Stock(k, g, l, 1n+b, w, d, P.len(r), e, 1n, f1), +dn: S.Done(k, base, had, d), +tal: S.Tally(t, had, left, Nat.add(P.out(u), Nat.add(sold, was))), +wound: C.Wound(t, left, w, p), +same: {p == p0 : U32}, +rid: M.Both(P.Riding(o1, v, r, e), P.Dry(r, f1, l)), +lv: P.Leaving(o1, v, u, eo, w, 1n, f2), +few: T.Le(Nat.add(M.len(rest), 1n), m)) ->
    P.Fine(t, tk, s, s2, o1, gp, v, k, g, l, base, was, p0, had, m, G.settle(0n, G.dump(B.fire_of(tk), P.parts(t, s, s2), tk, 0n, P.sides(), G.heat(c, P.oven(), [0n, 1n+b], C.stepped(t, p), C.full(t), turn, P.parts(t, s, s2), tk, 0n, P.sides(), G.Work{P.cells(1n+b, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}})))):
  match c:
    case True{}:
      goes_on(left, t, tk, s, s2, o1, gp, v, k, b, u, g, l, base, was, p0, had, p, turn, r, low1, n1, low2, n2, n3, sold, w, d, e, eo, f1, f2, rest, done, m, ec, five, st, dn, tal, wound, same, rid, lv, few)
    case False{}:
      %Equal.sym(Nat, Nat.sub(b, 0n), b, sub_zero(b)) : P.Fine(t, tk, s, s2, o1, gp, v, k, g, l, base, was, p0, had, m, G.settle(0n, G.dump(B.fire_of(tk), P.parts(t, s, s2), tk, 0n, P.sides(), G.crafted(G.unload(P.parts(t, s, s2), tk, 0n, P.sides(), turn, G.only(0n, None{}), G.Work{P.cells(1n+b, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}), P.oven(), [0n, _], C.cut((C.stepped(t, p) - C.full(t) : U32)), turn, G.Work{P.cells(1n+b, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}))))
      craft_over(u, w, t, tk, s, s2, o1, gp, v, k, b, g, l, base, was, p0, had, p, turn, r, low1, n1, low2, n2, n3, sold, left, d, e, eo, f1, f2, rest, done, m, gear, ec, most, five, st, dn, tal, wound, same, rid, lv, few)

# With scrap there it works, but for the very first tick, when there is no power yet.
def ready_is(warm: Bool, b: Nat) -> {((warm && True{}) && (Nat.is_le(1n, 1n+b) && True{})) == warm : Bool}:
  match warm b:
    case True{} 0n:
      {==}
    case True{} 1n+c:
      {==}
    case False{} +c:
      {==}

def cooks(c: Bool, +t: M.Timing, +tk: B.Tick, +s: U32, +s2: U32, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +b: Nat, +u: P.Out, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +p0: U32, +had: Nat, +p: U32, +turn: Nat, +r: P.Ride, +low1: U32, +n1: Nat, +low2: U32, +n2: Nat, +n3: Nat, +sold: Nat, +left: Nat, +w: Nat, +d: Nat, +e: Nat, +eo: Nat, +f1: Nat, +f2: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, +gear: P.Gear(s2, o1, gp, v), +most: T.Le(f2, 1n), +cold: P.Chill(c, 1n, k, d), +five: U.Five(rest, 0n <> done, P.nap1(r, n1), P.nap2(u, n2), n3, 0n, f1, f2), +st: S.Stock(k, g, l, 1n+b, w, d, P.len(r), e, 1n, f1), +dn: S.Done(k, base, had, d), +tal: S.Tally(t, had, left, Nat.add(P.out(u), Nat.add(sold, was))), +wound: C.Wound(t, left, w, p), +same: {p == p0 : U32}, +rid: M.Both(P.Riding(o1, v, r, e), P.Dry(r, f1, l)), +lv: P.Leaving(o1, v, u, eo, w, 1n, f2), +few: T.Le(Nat.add(M.len(rest), 1n), m)) ->
    P.Fine(t, tk, s, s2, o1, gp, v, k, g, l, base, was, p0, had, m, G.settle(0n, G.dump(B.fire_of(tk), P.parts(t, s, s2), tk, 0n, P.sides(), G.cook(c, P.oven(), [0n, 1n+b], p, turn, C.gain(t), C.full(t), P.parts(t, s, s2), tk, 0n, P.sides(), G.Work{P.cells(1n+b, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}})))):
  match c:
    case True{}:
      heats(U32.is_lt(C.stepped(t, p), C.full(t)), t, tk, s, s2, o1, gp, v, k, b, u, g, l, base, was, p0, had, p, turn, r, low1, n1, low2, n2, n3, sold, left, w, d, e, eo, f1, f2, rest, done, m, {==}, gear, most, five, st, dn, tal, wound, same, rid, lv, few)
    case False{}:
      oven_ends(t, tk, s, s2, o1, gp, v, k, 1n+b, p, turn, 1n+b, u, 0n, g, l, base, was, p0, had, p, turn, r, low1, n1, low2, n2, n3, sold, left, w, d, e, eo, f1, f2, rest, done, m,
        five, (S.stock_wait(k, g, l, 1n+b, w, d, P.len(r), e, 1n, f1, cold, st), ((dn, tal), wound)), Unit{}, rid, leaving_idle(u, o1, v, eo, w, f2, lv), fewer(M.len(rest), m, few))

def never(+warm: Bool) -> {((warm && True{}) && False{}) == False{} : Bool}:
  and_false((warm && True{}))


def idle_low(+k: Nat, +g: Nat, +l: Nat, +w: Nat, +d: Nat, +n: Nat, +e: Nat, +f1: Nat, h: S.Stock(k, g, l, 0n, w, d, n, e, 1n, f1)) -> T.Le(d, Nat.mul(80n, k)):
  (one, ((line, cap), more)) = h
  cap

law oven_turn:
  for a: Nat
  for +t: M.Timing
  for +tk: B.Tick
  for +s: U32
  for +s2: U32
  for +o1: U32
  for +gp: U32
  for +v: Nat
  for +k: Nat
  for +u: P.Out
  for +g: Nat
  for +l: Nat
  for +base: Nat
  for +was: Nat
  for +p0: U32
  for +had: Nat
  for +p: U32
  for +turn: Nat
  for +r: P.Ride
  for +low1: U32
  for +n1: Nat
  for +low2: U32
  for +n2: Nat
  for +n3: Nat
  for +sold: Nat
  for +left: Nat
  for +w: Nat
  for +d: Nat
  for +e: Nat
  for +eo: Nat
  for +f1: Nat
  for +f2: Nat
  for +rest: +List<Nat>
  for +done: +List<Nat>
  for +m: Nat
  for +gear: P.Gear(s2, o1, gp, v)
  for +most: T.Le(f2, 1n)
  for +cold: P.Chill(B.warm_of(tk), 1n, k, d)
  for +five: U.Five(rest, 0n <> done, P.nap1(r, n1), P.nap2(u, n2), n3, 0n, f1, f2)
  for +st: S.Stock(k, g, l, a, w, d, P.len(r), e, 1n, f1)
  for +dn: S.Done(k, base, had, d)
  for +tal: S.Tally(t, had, left, Nat.add(P.out(u), Nat.add(sold, was)))
  for +wound: C.Wound(t, left, w, p)
  for +same: {p == p0 : U32}
  for +rid: M.Both(P.Riding(o1, v, r, e), P.Dry(r, f1, l))
  for +lv: P.Leaving(o1, v, u, eo, w, 1n, f2)
  for +few: T.Le(Nat.add(M.len(rest), 1n), m)
  P.Fine(t, tk, s, s2, o1, gp, v, k, g, l, base, was, p0, had, m, G.visit(Some{G.Craft{P.oven(), [0n, a], p, turn}}, Some{G.Oven{True{}, True{}, C.gain(t), C.full(t), P.sides()}}, P.parts(t, s, s2), tk, 0n, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}))

def oven_turn(a, t, tk, s, s2, o1, gp, v, k, u, g, l, base, was, p0, had, p, turn, r, low1, n1, low2, n2, n3, sold, left, w, d, e, eo, f1, f2, rest, done, m, gear, most, cold, five, st, dn, tal, wound, same, rid, lv, few):
  match a:
    case 0n:
      %Equal.sym(Bool, ((B.warm_of(tk) && True{}) && False{}), False{}, never(B.warm_of(tk))) : P.Fine(t, tk, s, s2, o1, gp, v, k, g, l, base, was, p0, had, m, G.settle(0n, G.dump(B.fire_of(tk), P.parts(t, s, s2), tk, 0n, P.sides(), G.cook(_, P.oven(), [0n, 0n], p, turn, C.gain(t), C.full(t), P.parts(t, s, s2), tk, 0n, P.sides(), G.Work{P.cells(0n, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}))))
      oven_ends(t, tk, s, s2, o1, gp, v, k, 0n, p, turn, 0n, u, 0n, g, l, base, was, p0, had, p, turn, r, low1, n1, low2, n2, n3, sold, left, w, d, e, eo, f1, f2, rest, done, m,
        five, (S.stock_wait(k, g, l, 0n, w, d, P.len(r), e, 1n, f1, idle_low(k, g, l, w, d, P.len(r), e, f1, st), st), ((dn, tal), wound)), Unit{}, rid, leaving_idle(u, o1, v, eo, w, f2, lv), fewer(M.len(rest), m, few))
    case 1n++b:
      %Equal.sym(Bool, ((B.warm_of(tk) && True{}) && (Nat.is_le(1n, 1n+b) && True{})), B.warm_of(tk), ready_is(B.warm_of(tk), b)) : P.Fine(t, tk, s, s2, o1, gp, v, k, g, l, base, was, p0, had, m, G.settle(0n, G.dump(B.fire_of(tk), P.parts(t, s, s2), tk, 0n, P.sides(), G.cook(_, P.oven(), [0n, 1n+b], p, turn, C.gain(t), C.full(t), P.parts(t, s, s2), tk, 0n, P.sides(), G.Work{P.cells(1n+b, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}))))
      cooks(B.warm_of(tk), t, tk, s, s2, o1, gp, v, k, b, u, g, l, base, was, p0, had, p, turn, r, low1, n1, low2, n2, n3, sold, left, w, d, e, eo, f1, f2, rest, done, m, gear, most, cold, five, st, dn, tal, wound, same, rid, lv, few)
