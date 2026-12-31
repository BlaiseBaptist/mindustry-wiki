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
import ./PlastDuo.bend as W

# Either compressor of PlastDuo, seen from itself: its own numbers first, then the other's.
# Written by explore/plast/proof/pre.py from seat.src.
#
# b: False for A, True for B.

def duo(b: Bool, +a: Nat, +m: Nat, +p: U32, +tn: Nat, +ae: Nat, +me: Nat, +pe: U32, +te: Nat, +r: P.Ride, +low5: U32, +n5: Nat, +u: P.Ride, +low6: U32, +n6: Nat, +n7: Nat) -> +List<G.Cell>:
  match b:
    case False{}:
      Q.cells(a, m, p, tn, ae, me, pe, te, r, low5, n5, u, low6, n6, n7)
    case True{}:
      Q.cells(ae, me, pe, te, a, m, p, tn, r, low5, n5, u, low6, n6, n7)

def sel(b: Bool, +x: Nat, +y: Nat) -> Nat:
  match b:
    case False{}:
      x
    case True{}:
      y

def ways(b: Bool, +oa: Fo.Three, +ob: Fo.Three) -> +List<B.Way>:
  match b:
    case False{}:
      Q.ways_a(oa)
    case True{}:
      Q.ways_b(ob)

def order(b: Bool, +oa: Fo.Three, +ob: Fo.Three) -> Fo.Three:
  match b:
    case False{}:
      oa
    case True{}:
      ob

# ---- Plastanium onto the belt ----

def unloads(b: Bool, +t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +tk: B.Tick, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool, +ao: Nat, +mo: Nat, +po: U32, +to: Nat, +ae: Nat, +me: Nat, +pe: U32, +te: Nat, +r: P.Ride, +low5: U32, +n5: Nat, +u: P.Ride, +low6: U32, +n6: Nat, +n7: Nat, +sold: Nat, +turn: Nat, +rest: +List<Nat>, +done: +List<Nat>) -> {G.unload(Q.parts(t, oa, ob, s5, s6, f7, al), tk, Q.who(b), ways(b, oa, ob), turn, G.only(1n, None{}), G.Work{duo(b, ao, mo, po, to, ae, me, pe, te, r, low5, n5, u, low6, n6, n7), done, rest, sold, False{}, False{}}) == Q.sent_if(Q.lets_in(u, U32.is_le(M.gap(), low6)), order(b, oa, ob), G.Work{duo(b, ao, mo, po, to, ae, me, pe, te, r, low5, n5, R.more(u, 0), R.low_of(u, low6), 0n, n7), done, M.wake(Nat.is_eq(R.nap_of(u, n6), 60n), 6n, rest), sold, False{}, False{}}) : Maybe<&2, G.Sent>}:
  match b:
    case False{}:
      Q.laysA(t, oa, ob, tk, s5, s6, f7, al, ao, mo, po, to, ae, me, pe, te, r, low5, n5, u, low6, n6, n7, turn, rest, done, sold)
    case True{}:
      Q.laysB(t, oa, ob, tk, s5, s6, f7, al, ae, me, pe, te, ao, mo, po, to, r, low5, n5, u, low6, n6, n7, turn, rest, done, sold)

# ---- The belt's turn in the list ----

def nap_more(u: P.Ride) -> {R.nap_of(R.more(u, 0), 0n) == 0n : Nat}:
  match u:
    case P.R0{}:
      {==}
    case P.R1{p}:
      {==}
    case P.R2{p, q}:
      {==}
    case P.R3{p, q, z}:
      {==}

def len_more(u: P.Ride, +c: Bool, +in: {Q.lets_in(u, c) == True{} : Bool}) -> T.Le(1n+P.len(u), P.len(R.more(u, 0))):
  match u:
    case P.R0{}:
      {==}
    case P.R1{p}:
      {==}
    case P.R2{p, q}:
      {==}
    case P.R3{p, q, z}:
      Empty.absurd(T.Le(4n, 3n), A.false_true(in))

# How often the belt out is still to come.
def flag6(+x0: Nat, +x1: Nat, +x2: Nat, +x3: Nat, +x4: Nat, +x5: Nat, +x6: Nat, +x7: Nat, +x8: Nat, +y0: Nat, +y1: Nat, +y2: Nat, +y3: Nat, +y4: Nat, +y5: Nat, +y6: Nat, +y7: Nat, +y8: Nat, +todo: +List<Nat>, +done: +List<Nat>, h: U.All([x0, x1, x2, x3, x4, x5, x6, x7, x8], [y0, y1, y2, y3, y4, y5, y6, y7, y8], todo, done)) -> {L.count(todo, 6n) == y6 : Nat}:
  ((s0, (s1, (s2, (s3, (s4, (s5, ((once_, count), s7))))))), low) = h
  count

def wakes(+u: P.Ride, +x5: Nat, +x6: Nat, +x7: Nat, +y0: Nat, +y1: Nat, +y5: Nat, +y6: Nat, +y7: Nat, +y8: Nat, +todo: +List<Nat>, +done: +List<Nat>, +h: U.All([0n, 0n, 60n, 60n, 60n, x5, x6, x7, 0n], [y0, y1, 0n, 0n, 0n, y5, y6, y7, y8], todo, done)) ->
    M.Both(U.All([0n, 0n, 60n, 60n, 60n, x5, R.nap_of(R.more(u, 0), 0n), x7, 0n], [y0, y1, 0n, 0n, 0n, y5, L.count(M.wake(Nat.is_eq(x6, 60n), 6n, todo), 6n), y7, y8], M.wake(Nat.is_eq(x6, 60n), 6n, todo), done), T.Le(y6, L.count(M.wake(Nat.is_eq(x6, 60n), 6n, todo), 6n))):
  ((%Equal.sym(Nat, R.nap_of(R.more(u, 0), 0n), 0n, nap_more(u)) : U.All([0n, 0n, 60n, 60n, 60n, x5, _, x7, 0n], [y0, y1, 0n, 0n, 0n, y5, L.count(M.wake(Nat.is_eq(x6, 60n), 6n, todo), 6n), y7, y8], M.wake(Nat.is_eq(x6, 60n), 6n, todo), done)
      U.woke(6n, Nat.is_eq(x6, 60n), [0n, 0n, 60n, 60n, 60n, x5, x6, x7, 0n], [y0, y1, 0n, 0n, 0n, y5, y6, y7, y8], todo, done, {==}, {==}, h)),
    (%flag6(0n, 0n, 60n, 60n, 60n, x5, x6, x7, 0n, y0, y1, 0n, 0n, 0n, y5, y6, y7, y8, todo, done, h) : T.Le(_, L.count(M.wake(Nat.is_eq(x6, 60n), 6n, todo), 6n))
      U.count_woke(Nat.is_eq(x6, 60n), 6n, todo)))

def fuel_wake(+n: Nat, +n2: Nat, +x: Nat, +f1: Nat, +mm: Nat, +le: T.Le(n2, Nat.add(1n, n)), +h: W.Fuel(n, 1n+x, f1, mm)) -> W.Fuel(n2, x, f1, mm):
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{2n, T.V{2n}}}, T.V{3n}}, [T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.V{4n}}}, T.Claim{T.Plus{T.Plus{T.V{4n}, T.Plus{T.K{1n}, T.V{1n}}}, T.Times{2n, T.V{2n}}}, T.V{3n}}], [n2, x, f1, mm, n], (le, (h, Unit{})), {==})

def fuel_less(+n: Nat, +x: Nat, +f1: Nat, +mm: Nat, +h: W.Fuel(n, 1n+x, f1, mm)) -> W.Fuel(n, x, f1, mm):
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{2n, T.V{2n}}}, T.V{3n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.Times{2n, T.V{2n}}}, T.V{3n}}], [n, x, f1, mm], (h, Unit{}), {==})

# ---- One more on the belt ----

def larger_or(+x: Nat, +y: Nat, b: Bool) -> T.Le(R.most(b, x, y), x) | T.Le(R.most(b, x, y), y):
  match b:
    case True{}:
      Inr{A.le_refl(y)}
    case False{}:
      Inl{A.le_refl(x)}

def swap_or(+w: Nat, +y: Nat, or: T.Le(w, Nat.add(y, 12n)) | T.Le(w, 29n)) -> T.Le(w, Nat.add(12n, y)) | T.Le(w, 29n):
  match or:
    case Inl{h}:
      Inl{(%A.add_comm(y, 12n) : T.Le(w, _); h)}
    case Inr{h}:
      Inr{h}

def slow_far(+s6: U32, +o1: U32, +gp: U32, +v6: Nat, h: W.Slow(s6, o1, gp, v6)) -> T.Le(T.val(o1), Nat.mul(29n, v6)):
  (a, (b, c)) = h
  b

def belt_landed(+o1: U32, +v6: Nat, +u: P.Ride, +low6: U32, +c: Nat, +ready: Bool, +e6: D.Due, +f6: Nat, +f2: Nat, +more: T.Le(f6, f2), behind: H.Behind(ready, c, f6, D.rear(e6)), x: M.Both(R.Row(o1, v6, 12n, R.more(u, 0), W.add_due(e6, W.new_due(12n, 29n, D.rear(e6)))), M.Both(W.Flat(o1, v6, R.more(u, 0), R.low_of(u, low6), W.new_due(12n, 29n, D.rear(e6))), {D.rear(W.add_due(e6, W.new_due(12n, 29n, D.rear(e6)))) == W.new_due(12n, 29n, D.rear(e6)) : Nat}))) -> W.Belt6(o1, v6, R.more(u, 0), R.low_of(u, low6), Nat.add(12n, c), False{}, W.add_due(e6, W.new_due(12n, 29n, D.rear(e6))), f2):
  (row2, (flat2, same_)) = x
  +same = {same_ : {D.rear(W.add_due(e6, W.new_due(12n, 29n, D.rear(e6)))) == W.new_due(12n, 29n, D.rear(e6)) : Nat}}
  (row2, ((%Equal.sym(Nat, D.rear(W.add_due(e6, W.new_due(12n, 29n, D.rear(e6)))), W.new_due(12n, 29n, D.rear(e6)), same) : W.Flat(o1, v6, R.more(u, 0), R.low_of(u, low6), _); flat2),
    (%Equal.sym(Nat, D.rear(W.add_due(e6, W.new_due(12n, 29n, D.rear(e6)))), W.new_due(12n, 29n, D.rear(e6)), same) : H.Behind(False{}, Nat.add(12n, c), f2, _)
      H.behind_lay(ready, c, f6, f2, D.rear(e6), W.new_due(12n, 29n, D.rear(e6)), more, swap_or(W.new_due(12n, 29n, D.rear(e6)), D.rear(e6), larger_or(Nat.add(D.rear(e6), 12n), 29n, Nat.is_le(Nat.add(D.rear(e6), 12n), 29n))), behind))))

def belt_lays(+o1: U32, +gp: U32, +v6: Nat, +s6: U32, +u: P.Ride, +low6: U32, +c: Nat, +ready: Bool, +e6: D.Due, +f6: Nat, +f2: Nat, +slow: W.Slow(s6, o1, gp, v6), +more: T.Le(f6, f2), +in: {Q.lets_in(u, U32.is_le(M.gap(), low6)) == True{} : Bool}, h: W.Belt6(o1, v6, u, low6, c, ready, e6, f6)) -> W.Belt6(o1, v6, R.more(u, 0), R.low_of(u, low6), Nat.add(12n, c), False{}, W.add_due(e6, W.new_due(12n, 29n, D.rear(e6))), f2):
  (row, (flat, behind)) = h
  belt_landed(o1, v6, u, low6, c, ready, e6, f6, f2, more, behind, W.lands(u, e6, o1, v6, 12n, 29n, low6, slow_far(s6, o1, gp, v6, slow), {==}, in, row, flat))

# ---- The belt has no room ----

def slow_same(+s6: U32, +o1: U32, +gp: U32, +v6: Nat, h: W.Slow(s6, o1, gp, v6)) -> {M.gap() == gp : U32}:
  (a, b) = h
  D.speed_apart(o1, gp, s6, v6, 12n, a)

def slow_near(+s6: U32, +o1: U32, +gp: U32, +v6: Nat, h: W.Slow(s6, o1, gp, v6)) -> T.Le(Nat.add(T.val(gp), Nat.mul(17n, v6)), T.val(o1)):
  (a, (b, c)) = h
  c

def never_ready(+o1: U32, +gp: U32, +v6: Nat, +s6: U32, +u: P.Ride, +low6: U32, +c: Nat, +e6: D.Due, +f6: Nat, +slow: W.Slow(s6, o1, gp, v6), +none: {Q.lets_in(u, U32.is_le(M.gap(), low6)) == False{} : Bool}, +z: {c == 0n : Nat}, h: W.Belt6(o1, v6, u, low6, c, True{}, e6, f6)) -> Empty:
  (row, (flat, behind)) = h
  A.true_false(Equal.trans(Bool, True{}, Q.lets_in(u, U32.is_le(M.gap(), low6)), False{}, Equal.sym(Bool, Q.lets_in(u, U32.is_le(M.gap(), low6)), True{},
    W.room_in(u, e6, o1, gp, v6, 12n, 17n, low6, slow_same(s6, o1, gp, v6, slow), slow_near(s6, o1, gp, v6, slow), {==}, row, flat, (%z : T.Le(D.rear(e6), Nat.add(17n, Nat.add(_, 0n))); behind))), none))

def looser(+y: Nat, +c: Nat, +f: Nat, +h: T.Le(y, Nat.add(17n, Nat.add(c, 0n)))) -> T.Le(y, Nat.add(17n, Nat.add(c, f))):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.K{17n}, T.Plus{T.V{1n}, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.K{17n}, T.Plus{T.V{1n}, T.K{0n}}}}], [y, c, f], (h, Unit{}), {==})

def loosen(+u: P.Ride, +o1: U32, +v6: Nat, +low6: U32, +c: Nat, +e6: D.Due, +f6: Nat, h: W.Belt6(o1, v6, u, low6, c, True{}, e6, f6)) -> W.Belt6(o1, v6, u, low6, c, False{}, e6, f6):
  (row, (flat, behind)) = h
  (row, (flat, looser(D.rear(e6), c, f6, behind)))

# Then it isn't a tick in which all that is held can go.
def refused(h: Nat, ready: Bool, +o1: U32, +gp: U32, +v6: Nat, +s6: U32, +u: P.Ride, +low6: U32, +c: Nat, +e6: D.Due, +f6: Nat, +z: Nat, +j: Nat, +m: Nat, +f0: Nat, +me: Nat, +f1: Nat, +slow: W.Slow(s6, o1, gp, v6), +none: {Q.lets_in(u, U32.is_le(M.gap(), low6)) == False{} : Bool},
  held: H.Held(h, ready, c, z, j, m, f0, me, f1), +belt: W.Belt6(o1, v6, u, low6, c, ready, e6, f6)) -> M.Both(H.Held(h, False{}, c, z, j, m, f0, me, f1), W.Belt6(o1, v6, u, low6, c, False{}, e6, f6)):
  match h ready:
    case +h False{}:
      (held, belt)
    case 0n True{}:
      (held, loosen(u, o1, v6, low6, c, e6, f6, belt))
    case 1n++g True{}:
      (c0, more) = held
      Empty.absurd(M.Both(H.Held(1n+g, False{}, c, z, j, m, f0, me, f1), W.Belt6(o1, v6, u, low6, c, False{}, e6, f6)), never_ready(o1, gp, v6, s6, u, low6, c, e6, f6, slow, none, c0, belt))
