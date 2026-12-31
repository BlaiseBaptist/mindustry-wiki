import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./MultiLoop.bend as Lo
import ./PyraOrder.bend as Or
import ./PyraTurns.bend as Tu
import ./Timing.bend as T

# What is in the order of the 3x4 with one crucible (MultiCruOne.bend): each belt
# once if it is awake, the crucible not again, nothing out of range, room for all.
# ds: visited in this tick; todo: still to come; n4 to n7: idle visits of the belts.
# Written by explore/multi/gen_cru_order.py.

def Ord(+ds: +List<Nat>, +todo: +List<Nat>, +n4: Nat, +n5: Nat, +n6: Nat, +n7: Nat) -> Data:
  M.Both(Or.Cnt(Tu.Of{4n}, ds, todo, Or.awake(n4)), M.Both(Or.Cnt(Tu.Of{5n}, ds, todo, Or.awake(n5)), M.Both(Or.Cnt(Tu.Of{6n}, ds, todo, Or.awake(n6)), M.Both(Or.Cnt(Tu.Of{7n}, ds, todo, Or.awake(n7)), M.Both(Or.Cnt(Tu.Of{0n}, ds, todo, 0n), M.Both(Or.Cnt(Tu.Past{12n}, ds, todo, 0n), Or.Room(ds, todo, Nat.add(Or.slept(n4), Nat.add(Or.slept(n5), Nat.add(Or.slept(n6), Or.slept(n7)))), 8n)))))))

def ord_go(+i: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +n4: Nat, +n5: Nat, +n6: Nat, +n7: Nat, h: Ord(ds, Con{i, rest}, n4, n5, n6, n7)) -> Ord(Con{i, ds}, rest, n4, n5, n6, n7):
  (+c0, r0) = h
  (+c1, r1) = r0
  (+c2, r2) = r1
  (+c3, r3) = r2
  (+c4, r4) = r3
  (+c5, r5) = r4
  (Or.cnt_go(Tu.Of{4n}, i, ds, rest, Or.awake(n4), c0), (Or.cnt_go(Tu.Of{5n}, i, ds, rest, Or.awake(n5), c1), (Or.cnt_go(Tu.Of{6n}, i, ds, rest, Or.awake(n6), c2), (Or.cnt_go(Tu.Of{7n}, i, ds, rest, Or.awake(n7), c3), (Or.cnt_go(Tu.Of{0n}, i, ds, rest, 0n, c4), (Or.cnt_go(Tu.Past{12n}, i, ds, rest, 0n, c5), Or.room_go(i, ds, rest, Nat.add(Or.slept(n4), Nat.add(Or.slept(n5), Nat.add(Or.slept(n6), Or.slept(n7)))), 8n, r5)))))))

# Only whether a belt sleeps counts.
def ord_same(+ds: +List<Nat>, +todo: +List<Nat>, +n4: Nat, +n5: Nat, +n6: Nat, +n7: Nat, +m4: Nat, +m5: Nat, +m6: Nat, +m7: Nat, +e4: {Nat.is_eq(n4, 60n) == Nat.is_eq(m4, 60n) : Bool}, +e5: {Nat.is_eq(n5, 60n) == Nat.is_eq(m5, 60n) : Bool}, +e6: {Nat.is_eq(n6, 60n) == Nat.is_eq(m6, 60n) : Bool}, +e7: {Nat.is_eq(n7, 60n) == Nat.is_eq(m7, 60n) : Bool}, h: Ord(ds, todo, n4, n5, n6, n7)) -> Ord(ds, todo, m4, m5, m6, m7):
  (+c0, r0) = h
  (+c1, r1) = r0
  (+c2, r2) = r1
  (+c3, r3) = r2
  (+c4, r4) = r3
  (+c5, r5) = r4
  ((%e4 : Or.Cnt(Tu.Of{4n}, ds, todo, M.ones(Bool.not(_))); c0), ((%e5 : Or.Cnt(Tu.Of{5n}, ds, todo, M.ones(Bool.not(_))); c1), ((%e6 : Or.Cnt(Tu.Of{6n}, ds, todo, M.ones(Bool.not(_))); c2), ((%e7 : Or.Cnt(Tu.Of{7n}, ds, todo, M.ones(Bool.not(_))); c3), (c4, (c5, (%e4 : Or.Room(ds, todo, Nat.add(M.ones(_), Nat.add(Or.slept(m5), Nat.add(Or.slept(m6), Or.slept(m7)))), 8n); %e5 : Or.Room(ds, todo, Nat.add(Or.slept(n4), Nat.add(M.ones(_), Nat.add(Or.slept(m6), Or.slept(m7)))), 8n); %e6 : Or.Room(ds, todo, Nat.add(Or.slept(n4), Nat.add(Or.slept(n5), Nat.add(M.ones(_), Or.slept(m7)))), 8n); %e7 : Or.Room(ds, todo, Nat.add(Or.slept(n4), Nat.add(Or.slept(n5), Nat.add(Or.slept(n6), M.ones(_)))), 8n); r5)))))))

# A belt that is visited is awake.
def own_4(+ds: +List<Nat>, +rest: +List<Nat>, +n4: Nat, +n5: Nat, +n6: Nat, +n7: Nat, h: Ord(ds, Con{4n, rest}, n4, n5, n6, n7)) -> {Nat.is_eq(n4, 60n) == False{} : Bool}:
  (+c0, r0) = h
  (+c1, r1) = r0
  (+c2, r2) = r1
  (+c3, r3) = r2
  (+c4, r4) = r3
  (+c5, r5) = r4
  M.fst({Nat.is_eq(n4, 60n) == False{} : Bool}, {Nat.add(Tu.tally(ds, Tu.Of{4n}), Tu.tally(rest, Tu.Of{4n})) == 0n : Nat}, Or.once(4n, ds, rest, n4, c0, {==}))

# A belt that is visited is awake.
def own_5(+ds: +List<Nat>, +rest: +List<Nat>, +n4: Nat, +n5: Nat, +n6: Nat, +n7: Nat, h: Ord(ds, Con{5n, rest}, n4, n5, n6, n7)) -> {Nat.is_eq(n5, 60n) == False{} : Bool}:
  (+c0, r0) = h
  (+c1, r1) = r0
  (+c2, r2) = r1
  (+c3, r3) = r2
  (+c4, r4) = r3
  (+c5, r5) = r4
  M.fst({Nat.is_eq(n5, 60n) == False{} : Bool}, {Nat.add(Tu.tally(ds, Tu.Of{5n}), Tu.tally(rest, Tu.Of{5n})) == 0n : Nat}, Or.once(5n, ds, rest, n5, c1, {==}))

# A belt that is visited is awake.
def own_6(+ds: +List<Nat>, +rest: +List<Nat>, +n4: Nat, +n5: Nat, +n6: Nat, +n7: Nat, h: Ord(ds, Con{6n, rest}, n4, n5, n6, n7)) -> {Nat.is_eq(n6, 60n) == False{} : Bool}:
  (+c0, r0) = h
  (+c1, r1) = r0
  (+c2, r2) = r1
  (+c3, r3) = r2
  (+c4, r4) = r3
  (+c5, r5) = r4
  M.fst({Nat.is_eq(n6, 60n) == False{} : Bool}, {Nat.add(Tu.tally(ds, Tu.Of{6n}), Tu.tally(rest, Tu.Of{6n})) == 0n : Nat}, Or.once(6n, ds, rest, n6, c2, {==}))

# A belt that is visited is awake.
def own_7(+ds: +List<Nat>, +rest: +List<Nat>, +n4: Nat, +n5: Nat, +n6: Nat, +n7: Nat, h: Ord(ds, Con{7n, rest}, n4, n5, n6, n7)) -> {Nat.is_eq(n7, 60n) == False{} : Bool}:
  (+c0, r0) = h
  (+c1, r1) = r0
  (+c2, r2) = r1
  (+c3, r3) = r2
  (+c4, r4) = r3
  (+c5, r5) = r4
  M.fst({Nat.is_eq(n7, 60n) == False{} : Bool}, {Nat.add(Tu.tally(ds, Tu.Of{7n}), Tu.tally(rest, Tu.Of{7n})) == 0n : Nat}, Or.once(7n, ds, rest, n7, c3, {==}))

def sum_up(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +x: Nat, +h: T.Le(x, 1n+a)) -> M.Both(T.Le(Nat.add(x, Nat.add(b, Nat.add(c, d))), 1n+Nat.add(a, Nat.add(b, Nat.add(c, d)))), M.Both(T.Le(Nat.add(b, Nat.add(x, Nat.add(c, d))), 1n+Nat.add(b, Nat.add(a, Nat.add(c, d)))), M.Both(T.Le(Nat.add(b, Nat.add(c, Nat.add(x, d))), 1n+Nat.add(b, Nat.add(c, Nat.add(a, d)))), T.Le(Nat.add(b, Nat.add(c, Nat.add(d, x))), 1n+Nat.add(b, Nat.add(c, Nat.add(d, a))))))):
  (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.K{1n}, T.Plus{T.V{4n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}}, [T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.V{4n}}}], [x, b, c, d, a], (h, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{4n}, T.Plus{T.V{2n}, T.V{3n}}}}}}, [T.Claim{T.V{1n}, T.Plus{T.K{1n}, T.V{4n}}}], [b, x, c, d, a], (h, Unit{}), {==}),
    (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{4n}, T.V{3n}}}}}}, [T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{4n}}}], [b, c, x, d, a], (h, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{4n}}}}}}, [T.Claim{T.V{3n}, T.Plus{T.K{1n}, T.V{4n}}}], [b, c, d, x, a], (h, Unit{}), {==}))))

def ones_up(b: Bool, +a: Nat) -> T.Le(M.ones(b), 1n+a):
  match b:
    case True{}:
      A.zero_le(a)
    case False{}:
      A.zero_le(1n+a)

def sum_down(+a: Nat, +b: Nat, +c: Nat, +d: Nat) -> M.Both(T.Le(Nat.add(a, Nat.add(0n, Nat.add(b, Nat.add(c, d)))), Nat.add(a, Nat.add(b, Nat.add(c, d)))), M.Both(T.Le(Nat.add(a, Nat.add(b, Nat.add(0n, Nat.add(c, d)))), Nat.add(b, Nat.add(a, Nat.add(c, d)))),
    M.Both(T.Le(Nat.add(a, Nat.add(b, Nat.add(c, Nat.add(0n, d)))), Nat.add(b, Nat.add(c, Nat.add(a, d)))), T.Le(Nat.add(a, Nat.add(b, Nat.add(c, Nat.add(d, 0n)))), Nat.add(b, Nat.add(c, Nat.add(d, a))))))):
  (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, [], [a, b, c, d], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.K{0n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.Plus{T.V{1n}, T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.V{3n}}}}}, [], [a, b, c, d], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.K{0n}, T.V{3n}}}}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{0n}, T.V{3n}}}}}, [], [a, b, c, d], Unit{}, {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.K{0n}}}}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{0n}}}}}, [], [a, b, c, d], Unit{}, {==}))))

def ups_4(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +x: Nat, q: M.Both(T.Le(Nat.add(x, Nat.add(b, Nat.add(c, d))), 1n+Nat.add(a, Nat.add(b, Nat.add(c, d)))), M.Both(T.Le(Nat.add(b, Nat.add(x, Nat.add(c, d))), 1n+Nat.add(b, Nat.add(a, Nat.add(c, d)))), M.Both(T.Le(Nat.add(b, Nat.add(c, Nat.add(x, d))), 1n+Nat.add(b, Nat.add(c, Nat.add(a, d)))), T.Le(Nat.add(b, Nat.add(c, Nat.add(d, x))), 1n+Nat.add(b, Nat.add(c, Nat.add(d, a)))))))) -> T.Le(Nat.add(x, Nat.add(b, Nat.add(c, d))), 1n+Nat.add(a, Nat.add(b, Nat.add(c, d)))):
  (q0, s0) = q
  (q1, s1) = s0
  (q2, q3) = s1
  q0

def ord_nap_4(+ds: +List<Nat>, +rest: +List<Nat>, +n4: Nat, +n5: Nat, +n6: Nat, +n7: Nat, +m: Nat, +g: {Nat.is_eq(m, 60n) == True{} : Bool}, +o: {Nat.is_eq(n4, 60n) == False{} : Bool}, h: Ord(ds, Con{4n, rest}, n4, n5, n6, n7)) -> Ord(ds, M.swap(rest), m, n5, n6, n7):
  (+c0, r0) = h
  (+c1, r1) = r0
  (+c2, r2) = r1
  (+c3, r3) = r2
  (+c4, r4) = r3
  (+c5, r5) = r4
  (Lo.nap_own(Tu.Of{4n}, 4n, ds, rest, n4, m, {==}, o, g, c0), (Lo.nap_cnt(Tu.Of{5n}, 4n, ds, rest, Or.awake(n5), {==}, c1), (Lo.nap_cnt(Tu.Of{6n}, 4n, ds, rest, Or.awake(n6), {==}, c2), (Lo.nap_cnt(Tu.Of{7n}, 4n, ds, rest, Or.awake(n7), {==}, c3), (Lo.nap_cnt(Tu.Of{0n}, 4n, ds, rest, 0n, {==}, c4), (Lo.nap_cnt(Tu.Past{12n}, 4n, ds, rest, 0n, {==}, c5), Or.room_nap(4n, ds, rest, Nat.add(Or.slept(n4), Nat.add(Or.slept(n5), Nat.add(Or.slept(n6), Or.slept(n7)))), Nat.add(Or.slept(m), Nat.add(Or.slept(n5), Nat.add(Or.slept(n6), Or.slept(n7)))), 8n, r5, ups_4(Or.slept(n4), Or.slept(n5), Or.slept(n6), Or.slept(n7), Or.slept(m), sum_up(Or.slept(n4), Or.slept(n5), Or.slept(n6), Or.slept(n7), Or.slept(m), ones_up(Nat.is_eq(m, 60n), Or.slept(n4)))))))))))

def ups_5(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +x: Nat, q: M.Both(T.Le(Nat.add(x, Nat.add(b, Nat.add(c, d))), 1n+Nat.add(a, Nat.add(b, Nat.add(c, d)))), M.Both(T.Le(Nat.add(b, Nat.add(x, Nat.add(c, d))), 1n+Nat.add(b, Nat.add(a, Nat.add(c, d)))), M.Both(T.Le(Nat.add(b, Nat.add(c, Nat.add(x, d))), 1n+Nat.add(b, Nat.add(c, Nat.add(a, d)))), T.Le(Nat.add(b, Nat.add(c, Nat.add(d, x))), 1n+Nat.add(b, Nat.add(c, Nat.add(d, a)))))))) -> T.Le(Nat.add(b, Nat.add(x, Nat.add(c, d))), 1n+Nat.add(b, Nat.add(a, Nat.add(c, d)))):
  (q0, s0) = q
  (q1, s1) = s0
  (q2, q3) = s1
  q1

def ord_nap_5(+ds: +List<Nat>, +rest: +List<Nat>, +n4: Nat, +n5: Nat, +n6: Nat, +n7: Nat, +m: Nat, +g: {Nat.is_eq(m, 60n) == True{} : Bool}, +o: {Nat.is_eq(n5, 60n) == False{} : Bool}, h: Ord(ds, Con{5n, rest}, n4, n5, n6, n7)) -> Ord(ds, M.swap(rest), n4, m, n6, n7):
  (+c0, r0) = h
  (+c1, r1) = r0
  (+c2, r2) = r1
  (+c3, r3) = r2
  (+c4, r4) = r3
  (+c5, r5) = r4
  (Lo.nap_cnt(Tu.Of{4n}, 5n, ds, rest, Or.awake(n4), {==}, c0), (Lo.nap_own(Tu.Of{5n}, 5n, ds, rest, n5, m, {==}, o, g, c1), (Lo.nap_cnt(Tu.Of{6n}, 5n, ds, rest, Or.awake(n6), {==}, c2), (Lo.nap_cnt(Tu.Of{7n}, 5n, ds, rest, Or.awake(n7), {==}, c3), (Lo.nap_cnt(Tu.Of{0n}, 5n, ds, rest, 0n, {==}, c4), (Lo.nap_cnt(Tu.Past{12n}, 5n, ds, rest, 0n, {==}, c5), Or.room_nap(5n, ds, rest, Nat.add(Or.slept(n4), Nat.add(Or.slept(n5), Nat.add(Or.slept(n6), Or.slept(n7)))), Nat.add(Or.slept(n4), Nat.add(Or.slept(m), Nat.add(Or.slept(n6), Or.slept(n7)))), 8n, r5, ups_5(Or.slept(n5), Or.slept(n4), Or.slept(n6), Or.slept(n7), Or.slept(m), sum_up(Or.slept(n5), Or.slept(n4), Or.slept(n6), Or.slept(n7), Or.slept(m), ones_up(Nat.is_eq(m, 60n), Or.slept(n5)))))))))))

def ups_6(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +x: Nat, q: M.Both(T.Le(Nat.add(x, Nat.add(b, Nat.add(c, d))), 1n+Nat.add(a, Nat.add(b, Nat.add(c, d)))), M.Both(T.Le(Nat.add(b, Nat.add(x, Nat.add(c, d))), 1n+Nat.add(b, Nat.add(a, Nat.add(c, d)))), M.Both(T.Le(Nat.add(b, Nat.add(c, Nat.add(x, d))), 1n+Nat.add(b, Nat.add(c, Nat.add(a, d)))), T.Le(Nat.add(b, Nat.add(c, Nat.add(d, x))), 1n+Nat.add(b, Nat.add(c, Nat.add(d, a)))))))) -> T.Le(Nat.add(b, Nat.add(c, Nat.add(x, d))), 1n+Nat.add(b, Nat.add(c, Nat.add(a, d)))):
  (q0, s0) = q
  (q1, s1) = s0
  (q2, q3) = s1
  q2

def ord_nap_6(+ds: +List<Nat>, +rest: +List<Nat>, +n4: Nat, +n5: Nat, +n6: Nat, +n7: Nat, +m: Nat, +g: {Nat.is_eq(m, 60n) == True{} : Bool}, +o: {Nat.is_eq(n6, 60n) == False{} : Bool}, h: Ord(ds, Con{6n, rest}, n4, n5, n6, n7)) -> Ord(ds, M.swap(rest), n4, n5, m, n7):
  (+c0, r0) = h
  (+c1, r1) = r0
  (+c2, r2) = r1
  (+c3, r3) = r2
  (+c4, r4) = r3
  (+c5, r5) = r4
  (Lo.nap_cnt(Tu.Of{4n}, 6n, ds, rest, Or.awake(n4), {==}, c0), (Lo.nap_cnt(Tu.Of{5n}, 6n, ds, rest, Or.awake(n5), {==}, c1), (Lo.nap_own(Tu.Of{6n}, 6n, ds, rest, n6, m, {==}, o, g, c2), (Lo.nap_cnt(Tu.Of{7n}, 6n, ds, rest, Or.awake(n7), {==}, c3), (Lo.nap_cnt(Tu.Of{0n}, 6n, ds, rest, 0n, {==}, c4), (Lo.nap_cnt(Tu.Past{12n}, 6n, ds, rest, 0n, {==}, c5), Or.room_nap(6n, ds, rest, Nat.add(Or.slept(n4), Nat.add(Or.slept(n5), Nat.add(Or.slept(n6), Or.slept(n7)))), Nat.add(Or.slept(n4), Nat.add(Or.slept(n5), Nat.add(Or.slept(m), Or.slept(n7)))), 8n, r5, ups_6(Or.slept(n6), Or.slept(n4), Or.slept(n5), Or.slept(n7), Or.slept(m), sum_up(Or.slept(n6), Or.slept(n4), Or.slept(n5), Or.slept(n7), Or.slept(m), ones_up(Nat.is_eq(m, 60n), Or.slept(n6)))))))))))

def ups_7(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +x: Nat, q: M.Both(T.Le(Nat.add(x, Nat.add(b, Nat.add(c, d))), 1n+Nat.add(a, Nat.add(b, Nat.add(c, d)))), M.Both(T.Le(Nat.add(b, Nat.add(x, Nat.add(c, d))), 1n+Nat.add(b, Nat.add(a, Nat.add(c, d)))), M.Both(T.Le(Nat.add(b, Nat.add(c, Nat.add(x, d))), 1n+Nat.add(b, Nat.add(c, Nat.add(a, d)))), T.Le(Nat.add(b, Nat.add(c, Nat.add(d, x))), 1n+Nat.add(b, Nat.add(c, Nat.add(d, a)))))))) -> T.Le(Nat.add(b, Nat.add(c, Nat.add(d, x))), 1n+Nat.add(b, Nat.add(c, Nat.add(d, a)))):
  (q0, s0) = q
  (q1, s1) = s0
  (q2, q3) = s1
  q3

def ord_nap_7(+ds: +List<Nat>, +rest: +List<Nat>, +n4: Nat, +n5: Nat, +n6: Nat, +n7: Nat, +m: Nat, +g: {Nat.is_eq(m, 60n) == True{} : Bool}, +o: {Nat.is_eq(n7, 60n) == False{} : Bool}, h: Ord(ds, Con{7n, rest}, n4, n5, n6, n7)) -> Ord(ds, M.swap(rest), n4, n5, n6, m):
  (+c0, r0) = h
  (+c1, r1) = r0
  (+c2, r2) = r1
  (+c3, r3) = r2
  (+c4, r4) = r3
  (+c5, r5) = r4
  (Lo.nap_cnt(Tu.Of{4n}, 7n, ds, rest, Or.awake(n4), {==}, c0), (Lo.nap_cnt(Tu.Of{5n}, 7n, ds, rest, Or.awake(n5), {==}, c1), (Lo.nap_cnt(Tu.Of{6n}, 7n, ds, rest, Or.awake(n6), {==}, c2), (Lo.nap_own(Tu.Of{7n}, 7n, ds, rest, n7, m, {==}, o, g, c3), (Lo.nap_cnt(Tu.Of{0n}, 7n, ds, rest, 0n, {==}, c4), (Lo.nap_cnt(Tu.Past{12n}, 7n, ds, rest, 0n, {==}, c5), Or.room_nap(7n, ds, rest, Nat.add(Or.slept(n4), Nat.add(Or.slept(n5), Nat.add(Or.slept(n6), Or.slept(n7)))), Nat.add(Or.slept(n4), Nat.add(Or.slept(n5), Nat.add(Or.slept(n6), Or.slept(m)))), 8n, r5, ups_7(Or.slept(n7), Or.slept(n4), Or.slept(n5), Or.slept(n6), Or.slept(m), sum_up(Or.slept(n7), Or.slept(n4), Or.slept(n5), Or.slept(n6), Or.slept(m), ones_up(Nat.is_eq(m, 60n), Or.slept(n7)))))))))))

def ord_nap_8(+ds: +List<Nat>, +rest: +List<Nat>, +n4: Nat, +n5: Nat, +n6: Nat, +n7: Nat, h: Ord(ds, Con{8n, rest}, n4, n5, n6, n7)) -> Ord(ds, M.swap(rest), n4, n5, n6, n7):
  (+c0, r0) = h
  (+c1, r1) = r0
  (+c2, r2) = r1
  (+c3, r3) = r2
  (+c4, r4) = r3
  (+c5, r5) = r4
  (Lo.nap_cnt(Tu.Of{4n}, 8n, ds, rest, Or.awake(n4), {==}, c0), (Lo.nap_cnt(Tu.Of{5n}, 8n, ds, rest, Or.awake(n5), {==}, c1), (Lo.nap_cnt(Tu.Of{6n}, 8n, ds, rest, Or.awake(n6), {==}, c2), (Lo.nap_cnt(Tu.Of{7n}, 8n, ds, rest, Or.awake(n7), {==}, c3), (Lo.nap_cnt(Tu.Of{0n}, 8n, ds, rest, 0n, {==}, c4), (Lo.nap_cnt(Tu.Past{12n}, 8n, ds, rest, 0n, {==}, c5), Or.room_nap(8n, ds, rest, Nat.add(Or.slept(n4), Nat.add(Or.slept(n5), Nat.add(Or.slept(n6), Or.slept(n7)))), Nat.add(Or.slept(n4), Nat.add(Or.slept(n5), Nat.add(Or.slept(n6), Or.slept(n7)))), 8n, r5, A.le_succ(Nat.add(Or.slept(n4), Nat.add(Or.slept(n5), Nat.add(Or.slept(n6), Or.slept(n7))))))))))))

def ord_nap_9(+ds: +List<Nat>, +rest: +List<Nat>, +n4: Nat, +n5: Nat, +n6: Nat, +n7: Nat, h: Ord(ds, Con{9n, rest}, n4, n5, n6, n7)) -> Ord(ds, M.swap(rest), n4, n5, n6, n7):
  (+c0, r0) = h
  (+c1, r1) = r0
  (+c2, r2) = r1
  (+c3, r3) = r2
  (+c4, r4) = r3
  (+c5, r5) = r4
  (Lo.nap_cnt(Tu.Of{4n}, 9n, ds, rest, Or.awake(n4), {==}, c0), (Lo.nap_cnt(Tu.Of{5n}, 9n, ds, rest, Or.awake(n5), {==}, c1), (Lo.nap_cnt(Tu.Of{6n}, 9n, ds, rest, Or.awake(n6), {==}, c2), (Lo.nap_cnt(Tu.Of{7n}, 9n, ds, rest, Or.awake(n7), {==}, c3), (Lo.nap_cnt(Tu.Of{0n}, 9n, ds, rest, 0n, {==}, c4), (Lo.nap_cnt(Tu.Past{12n}, 9n, ds, rest, 0n, {==}, c5), Or.room_nap(9n, ds, rest, Nat.add(Or.slept(n4), Nat.add(Or.slept(n5), Nat.add(Or.slept(n6), Or.slept(n7)))), Nat.add(Or.slept(n4), Nat.add(Or.slept(n5), Nat.add(Or.slept(n6), Or.slept(n7)))), 8n, r5, A.le_succ(Nat.add(Or.slept(n4), Nat.add(Or.slept(n5), Nat.add(Or.slept(n6), Or.slept(n7))))))))))))

def ord_nap_10(+ds: +List<Nat>, +rest: +List<Nat>, +n4: Nat, +n5: Nat, +n6: Nat, +n7: Nat, h: Ord(ds, Con{10n, rest}, n4, n5, n6, n7)) -> Ord(ds, M.swap(rest), n4, n5, n6, n7):
  (+c0, r0) = h
  (+c1, r1) = r0
  (+c2, r2) = r1
  (+c3, r3) = r2
  (+c4, r4) = r3
  (+c5, r5) = r4
  (Lo.nap_cnt(Tu.Of{4n}, 10n, ds, rest, Or.awake(n4), {==}, c0), (Lo.nap_cnt(Tu.Of{5n}, 10n, ds, rest, Or.awake(n5), {==}, c1), (Lo.nap_cnt(Tu.Of{6n}, 10n, ds, rest, Or.awake(n6), {==}, c2), (Lo.nap_cnt(Tu.Of{7n}, 10n, ds, rest, Or.awake(n7), {==}, c3), (Lo.nap_cnt(Tu.Of{0n}, 10n, ds, rest, 0n, {==}, c4), (Lo.nap_cnt(Tu.Past{12n}, 10n, ds, rest, 0n, {==}, c5), Or.room_nap(10n, ds, rest, Nat.add(Or.slept(n4), Nat.add(Or.slept(n5), Nat.add(Or.slept(n6), Or.slept(n7)))), Nat.add(Or.slept(n4), Nat.add(Or.slept(n5), Nat.add(Or.slept(n6), Or.slept(n7)))), 8n, r5, A.le_succ(Nat.add(Or.slept(n4), Nat.add(Or.slept(n5), Nat.add(Or.slept(n6), Or.slept(n7))))))))))))

def add_none(+x: Nat, +v: Nat, +c: Bool, +h: {x == Nat.add(v, Nat.mul(M.ones(c), 0n)) : Nat}) -> {x == v : Nat}:
  Equal.trans(Nat, x, Nat.add(v, Nat.mul(M.ones(c), 0n)), v, h, Equal.trans(Nat, Nat.add(v, Nat.mul(M.ones(c), 0n)), Nat.add(v, 0n), v, Equal.cong(Nat, Nat, m => Nat.add(v, m), Nat.mul(M.ones(c), 0n), 0n, A.mul_zero(M.ones(c))), A.add_zero(v)))

def all_one(+x: Nat, c: Bool, +h: {x == Nat.add(M.ones(Bool.not(c)), Nat.mul(M.ones(c), 1n)) : Nat}) -> {x == 1n : Nat}:
  match c:
    case True{}:
      h
    case False{}:
      h

def downs_4(+a: Nat, +b: Nat, +c: Nat, +d: Nat, q: M.Both(T.Le(Nat.add(a, Nat.add(0n, Nat.add(b, Nat.add(c, d)))), Nat.add(a, Nat.add(b, Nat.add(c, d)))), M.Both(T.Le(Nat.add(a, Nat.add(b, Nat.add(0n, Nat.add(c, d)))), Nat.add(b, Nat.add(a, Nat.add(c, d)))), M.Both(T.Le(Nat.add(a, Nat.add(b, Nat.add(c, Nat.add(0n, d)))), Nat.add(b, Nat.add(c, Nat.add(a, d)))), T.Le(Nat.add(a, Nat.add(b, Nat.add(c, Nat.add(d, 0n)))), Nat.add(b, Nat.add(c, Nat.add(d, a)))))))) -> T.Le(Nat.add(a, Nat.add(0n, Nat.add(b, Nat.add(c, d)))), Nat.add(a, Nat.add(b, Nat.add(c, d)))):
  (q0, s0) = q
  (q1, s1) = s0
  (q2, q3) = s1
  q0

# A belt that got something is in the order.
def ord_wake_4(+ds: +List<Nat>, +todo: +List<Nat>, +n4: Nat, +n5: Nat, +n6: Nat, +n7: Nat, h: Ord(ds, todo, n4, n5, n6, n7)) -> Ord(ds, M.wake(Nat.is_eq(n4, 60n), 4n, todo), 0n, n5, n6, n7):
  (+c0, r0) = h
  (+c1, r1) = r0
  (+c2, r2) = r1
  (+c3, r3) = r2
  (+c4, r4) = r3
  (+c5, r5) = r4
  (all_one(Nat.add(Tu.tally(ds, Tu.Of{4n}), Tu.tally(M.wake(Nat.is_eq(n4, 60n), 4n, todo), Tu.Of{4n})), Nat.is_eq(n4, 60n), Or.cnt_wake(Tu.Of{4n}, Nat.is_eq(n4, 60n), 4n, ds, todo, Or.awake(n4), c0)), (add_none(Nat.add(Tu.tally(ds, Tu.Of{5n}), Tu.tally(M.wake(Nat.is_eq(n4, 60n), 4n, todo), Tu.Of{5n})), Or.awake(n5), Nat.is_eq(n4, 60n), Or.cnt_wake(Tu.Of{5n}, Nat.is_eq(n4, 60n), 4n, ds, todo, Or.awake(n5), c1)), (add_none(Nat.add(Tu.tally(ds, Tu.Of{6n}), Tu.tally(M.wake(Nat.is_eq(n4, 60n), 4n, todo), Tu.Of{6n})), Or.awake(n6), Nat.is_eq(n4, 60n), Or.cnt_wake(Tu.Of{6n}, Nat.is_eq(n4, 60n), 4n, ds, todo, Or.awake(n6), c2)), (add_none(Nat.add(Tu.tally(ds, Tu.Of{7n}), Tu.tally(M.wake(Nat.is_eq(n4, 60n), 4n, todo), Tu.Of{7n})), Or.awake(n7), Nat.is_eq(n4, 60n), Or.cnt_wake(Tu.Of{7n}, Nat.is_eq(n4, 60n), 4n, ds, todo, Or.awake(n7), c3)), (add_none(Nat.add(Tu.tally(ds, Tu.Of{0n}), Tu.tally(M.wake(Nat.is_eq(n4, 60n), 4n, todo), Tu.Of{0n})), 0n, Nat.is_eq(n4, 60n), Or.cnt_wake(Tu.Of{0n}, Nat.is_eq(n4, 60n), 4n, ds, todo, 0n, c4)), (add_none(Nat.add(Tu.tally(ds, Tu.Past{12n}), Tu.tally(M.wake(Nat.is_eq(n4, 60n), 4n, todo), Tu.Past{12n})), 0n, Nat.is_eq(n4, 60n), Or.cnt_wake(Tu.Past{12n}, Nat.is_eq(n4, 60n), 4n, ds, todo, 0n, c5)), Or.room_wake(Nat.is_eq(n4, 60n), 4n, ds, todo, Nat.add(Or.slept(n4), Nat.add(Or.slept(n5), Nat.add(Or.slept(n6), Or.slept(n7)))), Nat.add(Or.slept(0n), Nat.add(Or.slept(n5), Nat.add(Or.slept(n6), Or.slept(n7)))), 8n, r5, downs_4(Or.slept(n4), Or.slept(n5), Or.slept(n6), Or.slept(n7), sum_down(Or.slept(n4), Or.slept(n5), Or.slept(n6), Or.slept(n7))))))))))

def downs_5(+a: Nat, +b: Nat, +c: Nat, +d: Nat, q: M.Both(T.Le(Nat.add(a, Nat.add(0n, Nat.add(b, Nat.add(c, d)))), Nat.add(a, Nat.add(b, Nat.add(c, d)))), M.Both(T.Le(Nat.add(a, Nat.add(b, Nat.add(0n, Nat.add(c, d)))), Nat.add(b, Nat.add(a, Nat.add(c, d)))), M.Both(T.Le(Nat.add(a, Nat.add(b, Nat.add(c, Nat.add(0n, d)))), Nat.add(b, Nat.add(c, Nat.add(a, d)))), T.Le(Nat.add(a, Nat.add(b, Nat.add(c, Nat.add(d, 0n)))), Nat.add(b, Nat.add(c, Nat.add(d, a)))))))) -> T.Le(Nat.add(a, Nat.add(b, Nat.add(0n, Nat.add(c, d)))), Nat.add(b, Nat.add(a, Nat.add(c, d)))):
  (q0, s0) = q
  (q1, s1) = s0
  (q2, q3) = s1
  q1

# A belt that got something is in the order.
def ord_wake_5(+ds: +List<Nat>, +todo: +List<Nat>, +n4: Nat, +n5: Nat, +n6: Nat, +n7: Nat, h: Ord(ds, todo, n4, n5, n6, n7)) -> Ord(ds, M.wake(Nat.is_eq(n5, 60n), 5n, todo), n4, 0n, n6, n7):
  (+c0, r0) = h
  (+c1, r1) = r0
  (+c2, r2) = r1
  (+c3, r3) = r2
  (+c4, r4) = r3
  (+c5, r5) = r4
  (add_none(Nat.add(Tu.tally(ds, Tu.Of{4n}), Tu.tally(M.wake(Nat.is_eq(n5, 60n), 5n, todo), Tu.Of{4n})), Or.awake(n4), Nat.is_eq(n5, 60n), Or.cnt_wake(Tu.Of{4n}, Nat.is_eq(n5, 60n), 5n, ds, todo, Or.awake(n4), c0)), (all_one(Nat.add(Tu.tally(ds, Tu.Of{5n}), Tu.tally(M.wake(Nat.is_eq(n5, 60n), 5n, todo), Tu.Of{5n})), Nat.is_eq(n5, 60n), Or.cnt_wake(Tu.Of{5n}, Nat.is_eq(n5, 60n), 5n, ds, todo, Or.awake(n5), c1)), (add_none(Nat.add(Tu.tally(ds, Tu.Of{6n}), Tu.tally(M.wake(Nat.is_eq(n5, 60n), 5n, todo), Tu.Of{6n})), Or.awake(n6), Nat.is_eq(n5, 60n), Or.cnt_wake(Tu.Of{6n}, Nat.is_eq(n5, 60n), 5n, ds, todo, Or.awake(n6), c2)), (add_none(Nat.add(Tu.tally(ds, Tu.Of{7n}), Tu.tally(M.wake(Nat.is_eq(n5, 60n), 5n, todo), Tu.Of{7n})), Or.awake(n7), Nat.is_eq(n5, 60n), Or.cnt_wake(Tu.Of{7n}, Nat.is_eq(n5, 60n), 5n, ds, todo, Or.awake(n7), c3)), (add_none(Nat.add(Tu.tally(ds, Tu.Of{0n}), Tu.tally(M.wake(Nat.is_eq(n5, 60n), 5n, todo), Tu.Of{0n})), 0n, Nat.is_eq(n5, 60n), Or.cnt_wake(Tu.Of{0n}, Nat.is_eq(n5, 60n), 5n, ds, todo, 0n, c4)), (add_none(Nat.add(Tu.tally(ds, Tu.Past{12n}), Tu.tally(M.wake(Nat.is_eq(n5, 60n), 5n, todo), Tu.Past{12n})), 0n, Nat.is_eq(n5, 60n), Or.cnt_wake(Tu.Past{12n}, Nat.is_eq(n5, 60n), 5n, ds, todo, 0n, c5)), Or.room_wake(Nat.is_eq(n5, 60n), 5n, ds, todo, Nat.add(Or.slept(n4), Nat.add(Or.slept(n5), Nat.add(Or.slept(n6), Or.slept(n7)))), Nat.add(Or.slept(n4), Nat.add(Or.slept(0n), Nat.add(Or.slept(n6), Or.slept(n7)))), 8n, r5, downs_5(Or.slept(n5), Or.slept(n4), Or.slept(n6), Or.slept(n7), sum_down(Or.slept(n5), Or.slept(n4), Or.slept(n6), Or.slept(n7))))))))))

def downs_6(+a: Nat, +b: Nat, +c: Nat, +d: Nat, q: M.Both(T.Le(Nat.add(a, Nat.add(0n, Nat.add(b, Nat.add(c, d)))), Nat.add(a, Nat.add(b, Nat.add(c, d)))), M.Both(T.Le(Nat.add(a, Nat.add(b, Nat.add(0n, Nat.add(c, d)))), Nat.add(b, Nat.add(a, Nat.add(c, d)))), M.Both(T.Le(Nat.add(a, Nat.add(b, Nat.add(c, Nat.add(0n, d)))), Nat.add(b, Nat.add(c, Nat.add(a, d)))), T.Le(Nat.add(a, Nat.add(b, Nat.add(c, Nat.add(d, 0n)))), Nat.add(b, Nat.add(c, Nat.add(d, a)))))))) -> T.Le(Nat.add(a, Nat.add(b, Nat.add(c, Nat.add(0n, d)))), Nat.add(b, Nat.add(c, Nat.add(a, d)))):
  (q0, s0) = q
  (q1, s1) = s0
  (q2, q3) = s1
  q2

# A belt that got something is in the order.
def ord_wake_6(+ds: +List<Nat>, +todo: +List<Nat>, +n4: Nat, +n5: Nat, +n6: Nat, +n7: Nat, h: Ord(ds, todo, n4, n5, n6, n7)) -> Ord(ds, M.wake(Nat.is_eq(n6, 60n), 6n, todo), n4, n5, 0n, n7):
  (+c0, r0) = h
  (+c1, r1) = r0
  (+c2, r2) = r1
  (+c3, r3) = r2
  (+c4, r4) = r3
  (+c5, r5) = r4
  (add_none(Nat.add(Tu.tally(ds, Tu.Of{4n}), Tu.tally(M.wake(Nat.is_eq(n6, 60n), 6n, todo), Tu.Of{4n})), Or.awake(n4), Nat.is_eq(n6, 60n), Or.cnt_wake(Tu.Of{4n}, Nat.is_eq(n6, 60n), 6n, ds, todo, Or.awake(n4), c0)), (add_none(Nat.add(Tu.tally(ds, Tu.Of{5n}), Tu.tally(M.wake(Nat.is_eq(n6, 60n), 6n, todo), Tu.Of{5n})), Or.awake(n5), Nat.is_eq(n6, 60n), Or.cnt_wake(Tu.Of{5n}, Nat.is_eq(n6, 60n), 6n, ds, todo, Or.awake(n5), c1)), (all_one(Nat.add(Tu.tally(ds, Tu.Of{6n}), Tu.tally(M.wake(Nat.is_eq(n6, 60n), 6n, todo), Tu.Of{6n})), Nat.is_eq(n6, 60n), Or.cnt_wake(Tu.Of{6n}, Nat.is_eq(n6, 60n), 6n, ds, todo, Or.awake(n6), c2)), (add_none(Nat.add(Tu.tally(ds, Tu.Of{7n}), Tu.tally(M.wake(Nat.is_eq(n6, 60n), 6n, todo), Tu.Of{7n})), Or.awake(n7), Nat.is_eq(n6, 60n), Or.cnt_wake(Tu.Of{7n}, Nat.is_eq(n6, 60n), 6n, ds, todo, Or.awake(n7), c3)), (add_none(Nat.add(Tu.tally(ds, Tu.Of{0n}), Tu.tally(M.wake(Nat.is_eq(n6, 60n), 6n, todo), Tu.Of{0n})), 0n, Nat.is_eq(n6, 60n), Or.cnt_wake(Tu.Of{0n}, Nat.is_eq(n6, 60n), 6n, ds, todo, 0n, c4)), (add_none(Nat.add(Tu.tally(ds, Tu.Past{12n}), Tu.tally(M.wake(Nat.is_eq(n6, 60n), 6n, todo), Tu.Past{12n})), 0n, Nat.is_eq(n6, 60n), Or.cnt_wake(Tu.Past{12n}, Nat.is_eq(n6, 60n), 6n, ds, todo, 0n, c5)), Or.room_wake(Nat.is_eq(n6, 60n), 6n, ds, todo, Nat.add(Or.slept(n4), Nat.add(Or.slept(n5), Nat.add(Or.slept(n6), Or.slept(n7)))), Nat.add(Or.slept(n4), Nat.add(Or.slept(n5), Nat.add(Or.slept(0n), Or.slept(n7)))), 8n, r5, downs_6(Or.slept(n6), Or.slept(n4), Or.slept(n5), Or.slept(n7), sum_down(Or.slept(n6), Or.slept(n4), Or.slept(n5), Or.slept(n7))))))))))

def downs_7(+a: Nat, +b: Nat, +c: Nat, +d: Nat, q: M.Both(T.Le(Nat.add(a, Nat.add(0n, Nat.add(b, Nat.add(c, d)))), Nat.add(a, Nat.add(b, Nat.add(c, d)))), M.Both(T.Le(Nat.add(a, Nat.add(b, Nat.add(0n, Nat.add(c, d)))), Nat.add(b, Nat.add(a, Nat.add(c, d)))), M.Both(T.Le(Nat.add(a, Nat.add(b, Nat.add(c, Nat.add(0n, d)))), Nat.add(b, Nat.add(c, Nat.add(a, d)))), T.Le(Nat.add(a, Nat.add(b, Nat.add(c, Nat.add(d, 0n)))), Nat.add(b, Nat.add(c, Nat.add(d, a)))))))) -> T.Le(Nat.add(a, Nat.add(b, Nat.add(c, Nat.add(d, 0n)))), Nat.add(b, Nat.add(c, Nat.add(d, a)))):
  (q0, s0) = q
  (q1, s1) = s0
  (q2, q3) = s1
  q3

# A belt that got something is in the order.
def ord_wake_7(+ds: +List<Nat>, +todo: +List<Nat>, +n4: Nat, +n5: Nat, +n6: Nat, +n7: Nat, h: Ord(ds, todo, n4, n5, n6, n7)) -> Ord(ds, M.wake(Nat.is_eq(n7, 60n), 7n, todo), n4, n5, n6, 0n):
  (+c0, r0) = h
  (+c1, r1) = r0
  (+c2, r2) = r1
  (+c3, r3) = r2
  (+c4, r4) = r3
  (+c5, r5) = r4
  (add_none(Nat.add(Tu.tally(ds, Tu.Of{4n}), Tu.tally(M.wake(Nat.is_eq(n7, 60n), 7n, todo), Tu.Of{4n})), Or.awake(n4), Nat.is_eq(n7, 60n), Or.cnt_wake(Tu.Of{4n}, Nat.is_eq(n7, 60n), 7n, ds, todo, Or.awake(n4), c0)), (add_none(Nat.add(Tu.tally(ds, Tu.Of{5n}), Tu.tally(M.wake(Nat.is_eq(n7, 60n), 7n, todo), Tu.Of{5n})), Or.awake(n5), Nat.is_eq(n7, 60n), Or.cnt_wake(Tu.Of{5n}, Nat.is_eq(n7, 60n), 7n, ds, todo, Or.awake(n5), c1)), (add_none(Nat.add(Tu.tally(ds, Tu.Of{6n}), Tu.tally(M.wake(Nat.is_eq(n7, 60n), 7n, todo), Tu.Of{6n})), Or.awake(n6), Nat.is_eq(n7, 60n), Or.cnt_wake(Tu.Of{6n}, Nat.is_eq(n7, 60n), 7n, ds, todo, Or.awake(n6), c2)), (all_one(Nat.add(Tu.tally(ds, Tu.Of{7n}), Tu.tally(M.wake(Nat.is_eq(n7, 60n), 7n, todo), Tu.Of{7n})), Nat.is_eq(n7, 60n), Or.cnt_wake(Tu.Of{7n}, Nat.is_eq(n7, 60n), 7n, ds, todo, Or.awake(n7), c3)), (add_none(Nat.add(Tu.tally(ds, Tu.Of{0n}), Tu.tally(M.wake(Nat.is_eq(n7, 60n), 7n, todo), Tu.Of{0n})), 0n, Nat.is_eq(n7, 60n), Or.cnt_wake(Tu.Of{0n}, Nat.is_eq(n7, 60n), 7n, ds, todo, 0n, c4)), (add_none(Nat.add(Tu.tally(ds, Tu.Past{12n}), Tu.tally(M.wake(Nat.is_eq(n7, 60n), 7n, todo), Tu.Past{12n})), 0n, Nat.is_eq(n7, 60n), Or.cnt_wake(Tu.Past{12n}, Nat.is_eq(n7, 60n), 7n, ds, todo, 0n, c5)), Or.room_wake(Nat.is_eq(n7, 60n), 7n, ds, todo, Nat.add(Or.slept(n4), Nat.add(Or.slept(n5), Nat.add(Or.slept(n6), Or.slept(n7)))), Nat.add(Or.slept(n4), Nat.add(Or.slept(n5), Nat.add(Or.slept(n6), Or.slept(0n)))), 8n, r5, downs_7(Or.slept(n7), Or.slept(n4), Or.slept(n5), Or.slept(n6), sum_down(Or.slept(n7), Or.slept(n4), Or.slept(n5), Or.slept(n6))))))))))
