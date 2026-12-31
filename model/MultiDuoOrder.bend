import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./MultiCruOrder.bend as Co
import ./MultiLoop.bend as Lo
import ./PyraOrder.bend as Or
import ./PyraTurns.bend as Tu
import ./Timing.bend as T

# What is in the order of the 6x4 with two crucibles (MultiDuoOne.bend): each belt
# once if it is awake, the crucibles not again, nothing out of range, room for all.
# ds: visited in this tick; todo: still to come; n6 to n10: idle visits of the belts.
# Written by explore/multi/gen_duo_order.py.

def Ord(+ds: +List<Nat>, +todo: +List<Nat>, +n6: Nat, +n7: Nat, +n8: Nat, +n9: Nat, +n10: Nat) -> Data:
  M.Both(Or.Cnt(Tu.Of{6n}, ds, todo, Or.awake(n6)), M.Both(Or.Cnt(Tu.Of{7n}, ds, todo, Or.awake(n7)), M.Both(Or.Cnt(Tu.Of{8n}, ds, todo, Or.awake(n8)), M.Both(Or.Cnt(Tu.Of{9n}, ds, todo, Or.awake(n9)), M.Both(Or.Cnt(Tu.Of{10n}, ds, todo, Or.awake(n10)), M.Both(Or.Cnt(Tu.Of{0n}, ds, todo, 0n), M.Both(Or.Cnt(Tu.Of{1n}, ds, todo, 0n), M.Both(Or.Cnt(Tu.Past{16n}, ds, todo, 0n), Or.Room(ds, todo, Nat.add(Or.slept(n6), Nat.add(Or.slept(n7), Nat.add(Or.slept(n8), Nat.add(Or.slept(n9), Or.slept(n10))))), 10n)))))))))

def ord_go(+i: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +n6: Nat, +n7: Nat, +n8: Nat, +n9: Nat, +n10: Nat, h: Ord(ds, Con{i, rest}, n6, n7, n8, n9, n10)) -> Ord(Con{i, ds}, rest, n6, n7, n8, n9, n10):
  (+c0, r0) = h
  (+c1, r1) = r0
  (+c2, r2) = r1
  (+c3, r3) = r2
  (+c4, r4) = r3
  (+c5, r5) = r4
  (+c6, r6) = r5
  (+c7, r7) = r6
  (Or.cnt_go(Tu.Of{6n}, i, ds, rest, Or.awake(n6), c0), (Or.cnt_go(Tu.Of{7n}, i, ds, rest, Or.awake(n7), c1), (Or.cnt_go(Tu.Of{8n}, i, ds, rest, Or.awake(n8), c2), (Or.cnt_go(Tu.Of{9n}, i, ds, rest, Or.awake(n9), c3), (Or.cnt_go(Tu.Of{10n}, i, ds, rest, Or.awake(n10), c4), (Or.cnt_go(Tu.Of{0n}, i, ds, rest, 0n, c5), (Or.cnt_go(Tu.Of{1n}, i, ds, rest, 0n, c6), (Or.cnt_go(Tu.Past{16n}, i, ds, rest, 0n, c7), Or.room_go(i, ds, rest, Nat.add(Or.slept(n6), Nat.add(Or.slept(n7), Nat.add(Or.slept(n8), Nat.add(Or.slept(n9), Or.slept(n10))))), 10n, r7)))))))))

# Only whether a belt sleeps counts.
def ord_same(+ds: +List<Nat>, +todo: +List<Nat>, +n6: Nat, +n7: Nat, +n8: Nat, +n9: Nat, +n10: Nat, +m6: Nat, +m7: Nat, +m8: Nat, +m9: Nat, +m10: Nat, +e6: {Nat.is_eq(n6, 60n) == Nat.is_eq(m6, 60n) : Bool}, +e7: {Nat.is_eq(n7, 60n) == Nat.is_eq(m7, 60n) : Bool}, +e8: {Nat.is_eq(n8, 60n) == Nat.is_eq(m8, 60n) : Bool}, +e9: {Nat.is_eq(n9, 60n) == Nat.is_eq(m9, 60n) : Bool}, +e10: {Nat.is_eq(n10, 60n) == Nat.is_eq(m10, 60n) : Bool}, h: Ord(ds, todo, n6, n7, n8, n9, n10)) -> Ord(ds, todo, m6, m7, m8, m9, m10):
  (+c0, r0) = h
  (+c1, r1) = r0
  (+c2, r2) = r1
  (+c3, r3) = r2
  (+c4, r4) = r3
  (+c5, r5) = r4
  (+c6, r6) = r5
  (+c7, r7) = r6
  ((%e6 : Or.Cnt(Tu.Of{6n}, ds, todo, M.ones(Bool.not(_))); c0), ((%e7 : Or.Cnt(Tu.Of{7n}, ds, todo, M.ones(Bool.not(_))); c1), ((%e8 : Or.Cnt(Tu.Of{8n}, ds, todo, M.ones(Bool.not(_))); c2), ((%e9 : Or.Cnt(Tu.Of{9n}, ds, todo, M.ones(Bool.not(_))); c3), ((%e10 : Or.Cnt(Tu.Of{10n}, ds, todo, M.ones(Bool.not(_))); c4), (c5, (c6, (c7, (%e6 : Or.Room(ds, todo, Nat.add(M.ones(_), Nat.add(Or.slept(m7), Nat.add(Or.slept(m8), Nat.add(Or.slept(m9), Or.slept(m10))))), 10n); %e7 : Or.Room(ds, todo, Nat.add(Or.slept(n6), Nat.add(M.ones(_), Nat.add(Or.slept(m8), Nat.add(Or.slept(m9), Or.slept(m10))))), 10n); %e8 : Or.Room(ds, todo, Nat.add(Or.slept(n6), Nat.add(Or.slept(n7), Nat.add(M.ones(_), Nat.add(Or.slept(m9), Or.slept(m10))))), 10n); %e9 : Or.Room(ds, todo, Nat.add(Or.slept(n6), Nat.add(Or.slept(n7), Nat.add(Or.slept(n8), Nat.add(M.ones(_), Or.slept(m10))))), 10n); %e10 : Or.Room(ds, todo, Nat.add(Or.slept(n6), Nat.add(Or.slept(n7), Nat.add(Or.slept(n8), Nat.add(Or.slept(n9), M.ones(_))))), 10n); r7)))))))))

# A belt that is visited is awake.
def own_6(+ds: +List<Nat>, +rest: +List<Nat>, +n6: Nat, +n7: Nat, +n8: Nat, +n9: Nat, +n10: Nat, h: Ord(ds, Con{6n, rest}, n6, n7, n8, n9, n10)) -> {Nat.is_eq(n6, 60n) == False{} : Bool}:
  (+c0, r0) = h
  (+c1, r1) = r0
  (+c2, r2) = r1
  (+c3, r3) = r2
  (+c4, r4) = r3
  (+c5, r5) = r4
  (+c6, r6) = r5
  (+c7, r7) = r6
  M.fst({Nat.is_eq(n6, 60n) == False{} : Bool}, {Nat.add(Tu.tally(ds, Tu.Of{6n}), Tu.tally(rest, Tu.Of{6n})) == 0n : Nat}, Or.once(6n, ds, rest, n6, c0, {==}))

def ups_6(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +e: Nat, +x: Nat, +h: T.Le(x, 1n+a)) -> T.Le(Nat.add(x, Nat.add(b, Nat.add(c, Nat.add(d, e)))), 1n+Nat.add(a, Nat.add(b, Nat.add(c, Nat.add(d, e))))):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Plus{T.K{1n}, T.Plus{T.V{5n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}}, [T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.V{5n}}}], [x, b, c, d, e, a], (h, Unit{}), {==})

def ord_nap_6(+ds: +List<Nat>, +rest: +List<Nat>, +n6: Nat, +n7: Nat, +n8: Nat, +n9: Nat, +n10: Nat, +m: Nat, +g: {Nat.is_eq(m, 60n) == True{} : Bool}, +o: {Nat.is_eq(n6, 60n) == False{} : Bool}, h: Ord(ds, Con{6n, rest}, n6, n7, n8, n9, n10)) -> Ord(ds, M.swap(rest), m, n7, n8, n9, n10):
  (+c0, r0) = h
  (+c1, r1) = r0
  (+c2, r2) = r1
  (+c3, r3) = r2
  (+c4, r4) = r3
  (+c5, r5) = r4
  (+c6, r6) = r5
  (+c7, r7) = r6
  (Lo.nap_own(Tu.Of{6n}, 6n, ds, rest, n6, m, {==}, o, g, c0), (Lo.nap_cnt(Tu.Of{7n}, 6n, ds, rest, Or.awake(n7), {==}, c1), (Lo.nap_cnt(Tu.Of{8n}, 6n, ds, rest, Or.awake(n8), {==}, c2), (Lo.nap_cnt(Tu.Of{9n}, 6n, ds, rest, Or.awake(n9), {==}, c3), (Lo.nap_cnt(Tu.Of{10n}, 6n, ds, rest, Or.awake(n10), {==}, c4), (Lo.nap_cnt(Tu.Of{0n}, 6n, ds, rest, 0n, {==}, c5), (Lo.nap_cnt(Tu.Of{1n}, 6n, ds, rest, 0n, {==}, c6), (Lo.nap_cnt(Tu.Past{16n}, 6n, ds, rest, 0n, {==}, c7), Or.room_nap(6n, ds, rest, Nat.add(Or.slept(n6), Nat.add(Or.slept(n7), Nat.add(Or.slept(n8), Nat.add(Or.slept(n9), Or.slept(n10))))), Nat.add(Or.slept(m), Nat.add(Or.slept(n7), Nat.add(Or.slept(n8), Nat.add(Or.slept(n9), Or.slept(n10))))), 10n, r7, ups_6(Or.slept(n6), Or.slept(n7), Or.slept(n8), Or.slept(n9), Or.slept(n10), Or.slept(m), Co.ones_up(Nat.is_eq(m, 60n), Or.slept(n6))))))))))))

def downs_6(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +e: Nat) -> T.Le(Nat.add(a, Nat.add(0n, Nat.add(b, Nat.add(c, Nat.add(d, e))))), Nat.add(a, Nat.add(b, Nat.add(c, Nat.add(d, e))))):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, [], [a, b, c, d, e], Unit{}, {==})

# A belt that got something is in the order.
def ord_wake_6(+ds: +List<Nat>, +todo: +List<Nat>, +n6: Nat, +n7: Nat, +n8: Nat, +n9: Nat, +n10: Nat, h: Ord(ds, todo, n6, n7, n8, n9, n10)) -> Ord(ds, M.wake(Nat.is_eq(n6, 60n), 6n, todo), 0n, n7, n8, n9, n10):
  (+c0, r0) = h
  (+c1, r1) = r0
  (+c2, r2) = r1
  (+c3, r3) = r2
  (+c4, r4) = r3
  (+c5, r5) = r4
  (+c6, r6) = r5
  (+c7, r7) = r6
  (Co.all_one(Nat.add(Tu.tally(ds, Tu.Of{6n}), Tu.tally(M.wake(Nat.is_eq(n6, 60n), 6n, todo), Tu.Of{6n})), Nat.is_eq(n6, 60n), Or.cnt_wake(Tu.Of{6n}, Nat.is_eq(n6, 60n), 6n, ds, todo, Or.awake(n6), c0)), (Co.add_none(Nat.add(Tu.tally(ds, Tu.Of{7n}), Tu.tally(M.wake(Nat.is_eq(n6, 60n), 6n, todo), Tu.Of{7n})), Or.awake(n7), Nat.is_eq(n6, 60n), Or.cnt_wake(Tu.Of{7n}, Nat.is_eq(n6, 60n), 6n, ds, todo, Or.awake(n7), c1)), (Co.add_none(Nat.add(Tu.tally(ds, Tu.Of{8n}), Tu.tally(M.wake(Nat.is_eq(n6, 60n), 6n, todo), Tu.Of{8n})), Or.awake(n8), Nat.is_eq(n6, 60n), Or.cnt_wake(Tu.Of{8n}, Nat.is_eq(n6, 60n), 6n, ds, todo, Or.awake(n8), c2)), (Co.add_none(Nat.add(Tu.tally(ds, Tu.Of{9n}), Tu.tally(M.wake(Nat.is_eq(n6, 60n), 6n, todo), Tu.Of{9n})), Or.awake(n9), Nat.is_eq(n6, 60n), Or.cnt_wake(Tu.Of{9n}, Nat.is_eq(n6, 60n), 6n, ds, todo, Or.awake(n9), c3)), (Co.add_none(Nat.add(Tu.tally(ds, Tu.Of{10n}), Tu.tally(M.wake(Nat.is_eq(n6, 60n), 6n, todo), Tu.Of{10n})), Or.awake(n10), Nat.is_eq(n6, 60n), Or.cnt_wake(Tu.Of{10n}, Nat.is_eq(n6, 60n), 6n, ds, todo, Or.awake(n10), c4)), (Co.add_none(Nat.add(Tu.tally(ds, Tu.Of{0n}), Tu.tally(M.wake(Nat.is_eq(n6, 60n), 6n, todo), Tu.Of{0n})), 0n, Nat.is_eq(n6, 60n), Or.cnt_wake(Tu.Of{0n}, Nat.is_eq(n6, 60n), 6n, ds, todo, 0n, c5)), (Co.add_none(Nat.add(Tu.tally(ds, Tu.Of{1n}), Tu.tally(M.wake(Nat.is_eq(n6, 60n), 6n, todo), Tu.Of{1n})), 0n, Nat.is_eq(n6, 60n), Or.cnt_wake(Tu.Of{1n}, Nat.is_eq(n6, 60n), 6n, ds, todo, 0n, c6)), (Co.add_none(Nat.add(Tu.tally(ds, Tu.Past{16n}), Tu.tally(M.wake(Nat.is_eq(n6, 60n), 6n, todo), Tu.Past{16n})), 0n, Nat.is_eq(n6, 60n), Or.cnt_wake(Tu.Past{16n}, Nat.is_eq(n6, 60n), 6n, ds, todo, 0n, c7)), Or.room_wake(Nat.is_eq(n6, 60n), 6n, ds, todo, Nat.add(Or.slept(n6), Nat.add(Or.slept(n7), Nat.add(Or.slept(n8), Nat.add(Or.slept(n9), Or.slept(n10))))), Nat.add(Or.slept(0n), Nat.add(Or.slept(n7), Nat.add(Or.slept(n8), Nat.add(Or.slept(n9), Or.slept(n10))))), 10n, r7, downs_6(Or.slept(n6), Or.slept(n7), Or.slept(n8), Or.slept(n9), Or.slept(n10)))))))))))

# A belt that is visited is awake.
def own_7(+ds: +List<Nat>, +rest: +List<Nat>, +n6: Nat, +n7: Nat, +n8: Nat, +n9: Nat, +n10: Nat, h: Ord(ds, Con{7n, rest}, n6, n7, n8, n9, n10)) -> {Nat.is_eq(n7, 60n) == False{} : Bool}:
  (+c0, r0) = h
  (+c1, r1) = r0
  (+c2, r2) = r1
  (+c3, r3) = r2
  (+c4, r4) = r3
  (+c5, r5) = r4
  (+c6, r6) = r5
  (+c7, r7) = r6
  M.fst({Nat.is_eq(n7, 60n) == False{} : Bool}, {Nat.add(Tu.tally(ds, Tu.Of{7n}), Tu.tally(rest, Tu.Of{7n})) == 0n : Nat}, Or.once(7n, ds, rest, n7, c1, {==}))

def ups_7(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +e: Nat, +x: Nat, +h: T.Le(x, 1n+b)) -> T.Le(Nat.add(a, Nat.add(x, Nat.add(c, Nat.add(d, e)))), 1n+Nat.add(a, Nat.add(b, Nat.add(c, Nat.add(d, e))))):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{5n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}}, [T.Claim{T.V{1n}, T.Plus{T.K{1n}, T.V{5n}}}], [a, x, c, d, e, b], (h, Unit{}), {==})

def ord_nap_7(+ds: +List<Nat>, +rest: +List<Nat>, +n6: Nat, +n7: Nat, +n8: Nat, +n9: Nat, +n10: Nat, +m: Nat, +g: {Nat.is_eq(m, 60n) == True{} : Bool}, +o: {Nat.is_eq(n7, 60n) == False{} : Bool}, h: Ord(ds, Con{7n, rest}, n6, n7, n8, n9, n10)) -> Ord(ds, M.swap(rest), n6, m, n8, n9, n10):
  (+c0, r0) = h
  (+c1, r1) = r0
  (+c2, r2) = r1
  (+c3, r3) = r2
  (+c4, r4) = r3
  (+c5, r5) = r4
  (+c6, r6) = r5
  (+c7, r7) = r6
  (Lo.nap_cnt(Tu.Of{6n}, 7n, ds, rest, Or.awake(n6), {==}, c0), (Lo.nap_own(Tu.Of{7n}, 7n, ds, rest, n7, m, {==}, o, g, c1), (Lo.nap_cnt(Tu.Of{8n}, 7n, ds, rest, Or.awake(n8), {==}, c2), (Lo.nap_cnt(Tu.Of{9n}, 7n, ds, rest, Or.awake(n9), {==}, c3), (Lo.nap_cnt(Tu.Of{10n}, 7n, ds, rest, Or.awake(n10), {==}, c4), (Lo.nap_cnt(Tu.Of{0n}, 7n, ds, rest, 0n, {==}, c5), (Lo.nap_cnt(Tu.Of{1n}, 7n, ds, rest, 0n, {==}, c6), (Lo.nap_cnt(Tu.Past{16n}, 7n, ds, rest, 0n, {==}, c7), Or.room_nap(7n, ds, rest, Nat.add(Or.slept(n6), Nat.add(Or.slept(n7), Nat.add(Or.slept(n8), Nat.add(Or.slept(n9), Or.slept(n10))))), Nat.add(Or.slept(n6), Nat.add(Or.slept(m), Nat.add(Or.slept(n8), Nat.add(Or.slept(n9), Or.slept(n10))))), 10n, r7, ups_7(Or.slept(n6), Or.slept(n7), Or.slept(n8), Or.slept(n9), Or.slept(n10), Or.slept(m), Co.ones_up(Nat.is_eq(m, 60n), Or.slept(n7))))))))))))

def downs_7(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +e: Nat) -> T.Le(Nat.add(b, Nat.add(a, Nat.add(0n, Nat.add(c, Nat.add(d, e))))), Nat.add(a, Nat.add(b, Nat.add(c, Nat.add(d, e))))):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.K{0n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, T.Plus{T.V{1n}, T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, [], [b, a, c, d, e], Unit{}, {==})

# A belt that got something is in the order.
def ord_wake_7(+ds: +List<Nat>, +todo: +List<Nat>, +n6: Nat, +n7: Nat, +n8: Nat, +n9: Nat, +n10: Nat, h: Ord(ds, todo, n6, n7, n8, n9, n10)) -> Ord(ds, M.wake(Nat.is_eq(n7, 60n), 7n, todo), n6, 0n, n8, n9, n10):
  (+c0, r0) = h
  (+c1, r1) = r0
  (+c2, r2) = r1
  (+c3, r3) = r2
  (+c4, r4) = r3
  (+c5, r5) = r4
  (+c6, r6) = r5
  (+c7, r7) = r6
  (Co.add_none(Nat.add(Tu.tally(ds, Tu.Of{6n}), Tu.tally(M.wake(Nat.is_eq(n7, 60n), 7n, todo), Tu.Of{6n})), Or.awake(n6), Nat.is_eq(n7, 60n), Or.cnt_wake(Tu.Of{6n}, Nat.is_eq(n7, 60n), 7n, ds, todo, Or.awake(n6), c0)), (Co.all_one(Nat.add(Tu.tally(ds, Tu.Of{7n}), Tu.tally(M.wake(Nat.is_eq(n7, 60n), 7n, todo), Tu.Of{7n})), Nat.is_eq(n7, 60n), Or.cnt_wake(Tu.Of{7n}, Nat.is_eq(n7, 60n), 7n, ds, todo, Or.awake(n7), c1)), (Co.add_none(Nat.add(Tu.tally(ds, Tu.Of{8n}), Tu.tally(M.wake(Nat.is_eq(n7, 60n), 7n, todo), Tu.Of{8n})), Or.awake(n8), Nat.is_eq(n7, 60n), Or.cnt_wake(Tu.Of{8n}, Nat.is_eq(n7, 60n), 7n, ds, todo, Or.awake(n8), c2)), (Co.add_none(Nat.add(Tu.tally(ds, Tu.Of{9n}), Tu.tally(M.wake(Nat.is_eq(n7, 60n), 7n, todo), Tu.Of{9n})), Or.awake(n9), Nat.is_eq(n7, 60n), Or.cnt_wake(Tu.Of{9n}, Nat.is_eq(n7, 60n), 7n, ds, todo, Or.awake(n9), c3)), (Co.add_none(Nat.add(Tu.tally(ds, Tu.Of{10n}), Tu.tally(M.wake(Nat.is_eq(n7, 60n), 7n, todo), Tu.Of{10n})), Or.awake(n10), Nat.is_eq(n7, 60n), Or.cnt_wake(Tu.Of{10n}, Nat.is_eq(n7, 60n), 7n, ds, todo, Or.awake(n10), c4)), (Co.add_none(Nat.add(Tu.tally(ds, Tu.Of{0n}), Tu.tally(M.wake(Nat.is_eq(n7, 60n), 7n, todo), Tu.Of{0n})), 0n, Nat.is_eq(n7, 60n), Or.cnt_wake(Tu.Of{0n}, Nat.is_eq(n7, 60n), 7n, ds, todo, 0n, c5)), (Co.add_none(Nat.add(Tu.tally(ds, Tu.Of{1n}), Tu.tally(M.wake(Nat.is_eq(n7, 60n), 7n, todo), Tu.Of{1n})), 0n, Nat.is_eq(n7, 60n), Or.cnt_wake(Tu.Of{1n}, Nat.is_eq(n7, 60n), 7n, ds, todo, 0n, c6)), (Co.add_none(Nat.add(Tu.tally(ds, Tu.Past{16n}), Tu.tally(M.wake(Nat.is_eq(n7, 60n), 7n, todo), Tu.Past{16n})), 0n, Nat.is_eq(n7, 60n), Or.cnt_wake(Tu.Past{16n}, Nat.is_eq(n7, 60n), 7n, ds, todo, 0n, c7)), Or.room_wake(Nat.is_eq(n7, 60n), 7n, ds, todo, Nat.add(Or.slept(n6), Nat.add(Or.slept(n7), Nat.add(Or.slept(n8), Nat.add(Or.slept(n9), Or.slept(n10))))), Nat.add(Or.slept(n6), Nat.add(Or.slept(0n), Nat.add(Or.slept(n8), Nat.add(Or.slept(n9), Or.slept(n10))))), 10n, r7, downs_7(Or.slept(n6), Or.slept(n7), Or.slept(n8), Or.slept(n9), Or.slept(n10)))))))))))

# A belt that is visited is awake.
def own_8(+ds: +List<Nat>, +rest: +List<Nat>, +n6: Nat, +n7: Nat, +n8: Nat, +n9: Nat, +n10: Nat, h: Ord(ds, Con{8n, rest}, n6, n7, n8, n9, n10)) -> {Nat.is_eq(n8, 60n) == False{} : Bool}:
  (+c0, r0) = h
  (+c1, r1) = r0
  (+c2, r2) = r1
  (+c3, r3) = r2
  (+c4, r4) = r3
  (+c5, r5) = r4
  (+c6, r6) = r5
  (+c7, r7) = r6
  M.fst({Nat.is_eq(n8, 60n) == False{} : Bool}, {Nat.add(Tu.tally(ds, Tu.Of{8n}), Tu.tally(rest, Tu.Of{8n})) == 0n : Nat}, Or.once(8n, ds, rest, n8, c2, {==}))

def ups_8(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +e: Nat, +x: Nat, +h: T.Le(x, 1n+c)) -> T.Le(Nat.add(a, Nat.add(b, Nat.add(x, Nat.add(d, e)))), 1n+Nat.add(a, Nat.add(b, Nat.add(c, Nat.add(d, e))))):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{5n}, T.Plus{T.V{3n}, T.V{4n}}}}}}}, [T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{5n}}}], [a, b, x, d, e, c], (h, Unit{}), {==})

def ord_nap_8(+ds: +List<Nat>, +rest: +List<Nat>, +n6: Nat, +n7: Nat, +n8: Nat, +n9: Nat, +n10: Nat, +m: Nat, +g: {Nat.is_eq(m, 60n) == True{} : Bool}, +o: {Nat.is_eq(n8, 60n) == False{} : Bool}, h: Ord(ds, Con{8n, rest}, n6, n7, n8, n9, n10)) -> Ord(ds, M.swap(rest), n6, n7, m, n9, n10):
  (+c0, r0) = h
  (+c1, r1) = r0
  (+c2, r2) = r1
  (+c3, r3) = r2
  (+c4, r4) = r3
  (+c5, r5) = r4
  (+c6, r6) = r5
  (+c7, r7) = r6
  (Lo.nap_cnt(Tu.Of{6n}, 8n, ds, rest, Or.awake(n6), {==}, c0), (Lo.nap_cnt(Tu.Of{7n}, 8n, ds, rest, Or.awake(n7), {==}, c1), (Lo.nap_own(Tu.Of{8n}, 8n, ds, rest, n8, m, {==}, o, g, c2), (Lo.nap_cnt(Tu.Of{9n}, 8n, ds, rest, Or.awake(n9), {==}, c3), (Lo.nap_cnt(Tu.Of{10n}, 8n, ds, rest, Or.awake(n10), {==}, c4), (Lo.nap_cnt(Tu.Of{0n}, 8n, ds, rest, 0n, {==}, c5), (Lo.nap_cnt(Tu.Of{1n}, 8n, ds, rest, 0n, {==}, c6), (Lo.nap_cnt(Tu.Past{16n}, 8n, ds, rest, 0n, {==}, c7), Or.room_nap(8n, ds, rest, Nat.add(Or.slept(n6), Nat.add(Or.slept(n7), Nat.add(Or.slept(n8), Nat.add(Or.slept(n9), Or.slept(n10))))), Nat.add(Or.slept(n6), Nat.add(Or.slept(n7), Nat.add(Or.slept(m), Nat.add(Or.slept(n9), Or.slept(n10))))), 10n, r7, ups_8(Or.slept(n6), Or.slept(n7), Or.slept(n8), Or.slept(n9), Or.slept(n10), Or.slept(m), Co.ones_up(Nat.is_eq(m, 60n), Or.slept(n8))))))))))))

def downs_8(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +e: Nat) -> T.Le(Nat.add(c, Nat.add(a, Nat.add(b, Nat.add(0n, Nat.add(d, e))))), Nat.add(a, Nat.add(b, Nat.add(c, Nat.add(d, e))))):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.K{0n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{0n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, [], [c, a, b, d, e], Unit{}, {==})

# A belt that got something is in the order.
def ord_wake_8(+ds: +List<Nat>, +todo: +List<Nat>, +n6: Nat, +n7: Nat, +n8: Nat, +n9: Nat, +n10: Nat, h: Ord(ds, todo, n6, n7, n8, n9, n10)) -> Ord(ds, M.wake(Nat.is_eq(n8, 60n), 8n, todo), n6, n7, 0n, n9, n10):
  (+c0, r0) = h
  (+c1, r1) = r0
  (+c2, r2) = r1
  (+c3, r3) = r2
  (+c4, r4) = r3
  (+c5, r5) = r4
  (+c6, r6) = r5
  (+c7, r7) = r6
  (Co.add_none(Nat.add(Tu.tally(ds, Tu.Of{6n}), Tu.tally(M.wake(Nat.is_eq(n8, 60n), 8n, todo), Tu.Of{6n})), Or.awake(n6), Nat.is_eq(n8, 60n), Or.cnt_wake(Tu.Of{6n}, Nat.is_eq(n8, 60n), 8n, ds, todo, Or.awake(n6), c0)), (Co.add_none(Nat.add(Tu.tally(ds, Tu.Of{7n}), Tu.tally(M.wake(Nat.is_eq(n8, 60n), 8n, todo), Tu.Of{7n})), Or.awake(n7), Nat.is_eq(n8, 60n), Or.cnt_wake(Tu.Of{7n}, Nat.is_eq(n8, 60n), 8n, ds, todo, Or.awake(n7), c1)), (Co.all_one(Nat.add(Tu.tally(ds, Tu.Of{8n}), Tu.tally(M.wake(Nat.is_eq(n8, 60n), 8n, todo), Tu.Of{8n})), Nat.is_eq(n8, 60n), Or.cnt_wake(Tu.Of{8n}, Nat.is_eq(n8, 60n), 8n, ds, todo, Or.awake(n8), c2)), (Co.add_none(Nat.add(Tu.tally(ds, Tu.Of{9n}), Tu.tally(M.wake(Nat.is_eq(n8, 60n), 8n, todo), Tu.Of{9n})), Or.awake(n9), Nat.is_eq(n8, 60n), Or.cnt_wake(Tu.Of{9n}, Nat.is_eq(n8, 60n), 8n, ds, todo, Or.awake(n9), c3)), (Co.add_none(Nat.add(Tu.tally(ds, Tu.Of{10n}), Tu.tally(M.wake(Nat.is_eq(n8, 60n), 8n, todo), Tu.Of{10n})), Or.awake(n10), Nat.is_eq(n8, 60n), Or.cnt_wake(Tu.Of{10n}, Nat.is_eq(n8, 60n), 8n, ds, todo, Or.awake(n10), c4)), (Co.add_none(Nat.add(Tu.tally(ds, Tu.Of{0n}), Tu.tally(M.wake(Nat.is_eq(n8, 60n), 8n, todo), Tu.Of{0n})), 0n, Nat.is_eq(n8, 60n), Or.cnt_wake(Tu.Of{0n}, Nat.is_eq(n8, 60n), 8n, ds, todo, 0n, c5)), (Co.add_none(Nat.add(Tu.tally(ds, Tu.Of{1n}), Tu.tally(M.wake(Nat.is_eq(n8, 60n), 8n, todo), Tu.Of{1n})), 0n, Nat.is_eq(n8, 60n), Or.cnt_wake(Tu.Of{1n}, Nat.is_eq(n8, 60n), 8n, ds, todo, 0n, c6)), (Co.add_none(Nat.add(Tu.tally(ds, Tu.Past{16n}), Tu.tally(M.wake(Nat.is_eq(n8, 60n), 8n, todo), Tu.Past{16n})), 0n, Nat.is_eq(n8, 60n), Or.cnt_wake(Tu.Past{16n}, Nat.is_eq(n8, 60n), 8n, ds, todo, 0n, c7)), Or.room_wake(Nat.is_eq(n8, 60n), 8n, ds, todo, Nat.add(Or.slept(n6), Nat.add(Or.slept(n7), Nat.add(Or.slept(n8), Nat.add(Or.slept(n9), Or.slept(n10))))), Nat.add(Or.slept(n6), Nat.add(Or.slept(n7), Nat.add(Or.slept(0n), Nat.add(Or.slept(n9), Or.slept(n10))))), 10n, r7, downs_8(Or.slept(n6), Or.slept(n7), Or.slept(n8), Or.slept(n9), Or.slept(n10)))))))))))

# A belt that is visited is awake.
def own_9(+ds: +List<Nat>, +rest: +List<Nat>, +n6: Nat, +n7: Nat, +n8: Nat, +n9: Nat, +n10: Nat, h: Ord(ds, Con{9n, rest}, n6, n7, n8, n9, n10)) -> {Nat.is_eq(n9, 60n) == False{} : Bool}:
  (+c0, r0) = h
  (+c1, r1) = r0
  (+c2, r2) = r1
  (+c3, r3) = r2
  (+c4, r4) = r3
  (+c5, r5) = r4
  (+c6, r6) = r5
  (+c7, r7) = r6
  M.fst({Nat.is_eq(n9, 60n) == False{} : Bool}, {Nat.add(Tu.tally(ds, Tu.Of{9n}), Tu.tally(rest, Tu.Of{9n})) == 0n : Nat}, Or.once(9n, ds, rest, n9, c3, {==}))

def ups_9(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +e: Nat, +x: Nat, +h: T.Le(x, 1n+d)) -> T.Le(Nat.add(a, Nat.add(b, Nat.add(c, Nat.add(x, e)))), 1n+Nat.add(a, Nat.add(b, Nat.add(c, Nat.add(d, e))))):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{5n}, T.V{4n}}}}}}}, [T.Claim{T.V{3n}, T.Plus{T.K{1n}, T.V{5n}}}], [a, b, c, x, e, d], (h, Unit{}), {==})

def ord_nap_9(+ds: +List<Nat>, +rest: +List<Nat>, +n6: Nat, +n7: Nat, +n8: Nat, +n9: Nat, +n10: Nat, +m: Nat, +g: {Nat.is_eq(m, 60n) == True{} : Bool}, +o: {Nat.is_eq(n9, 60n) == False{} : Bool}, h: Ord(ds, Con{9n, rest}, n6, n7, n8, n9, n10)) -> Ord(ds, M.swap(rest), n6, n7, n8, m, n10):
  (+c0, r0) = h
  (+c1, r1) = r0
  (+c2, r2) = r1
  (+c3, r3) = r2
  (+c4, r4) = r3
  (+c5, r5) = r4
  (+c6, r6) = r5
  (+c7, r7) = r6
  (Lo.nap_cnt(Tu.Of{6n}, 9n, ds, rest, Or.awake(n6), {==}, c0), (Lo.nap_cnt(Tu.Of{7n}, 9n, ds, rest, Or.awake(n7), {==}, c1), (Lo.nap_cnt(Tu.Of{8n}, 9n, ds, rest, Or.awake(n8), {==}, c2), (Lo.nap_own(Tu.Of{9n}, 9n, ds, rest, n9, m, {==}, o, g, c3), (Lo.nap_cnt(Tu.Of{10n}, 9n, ds, rest, Or.awake(n10), {==}, c4), (Lo.nap_cnt(Tu.Of{0n}, 9n, ds, rest, 0n, {==}, c5), (Lo.nap_cnt(Tu.Of{1n}, 9n, ds, rest, 0n, {==}, c6), (Lo.nap_cnt(Tu.Past{16n}, 9n, ds, rest, 0n, {==}, c7), Or.room_nap(9n, ds, rest, Nat.add(Or.slept(n6), Nat.add(Or.slept(n7), Nat.add(Or.slept(n8), Nat.add(Or.slept(n9), Or.slept(n10))))), Nat.add(Or.slept(n6), Nat.add(Or.slept(n7), Nat.add(Or.slept(n8), Nat.add(Or.slept(m), Or.slept(n10))))), 10n, r7, ups_9(Or.slept(n6), Or.slept(n7), Or.slept(n8), Or.slept(n9), Or.slept(n10), Or.slept(m), Co.ones_up(Nat.is_eq(m, 60n), Or.slept(n9))))))))))))

def downs_9(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +e: Nat) -> T.Le(Nat.add(d, Nat.add(a, Nat.add(b, Nat.add(c, Nat.add(0n, e))))), Nat.add(a, Nat.add(b, Nat.add(c, Nat.add(d, e))))):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.K{0n}, T.V{4n}}}}}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{0n}, T.V{4n}}}}}}, [], [d, a, b, c, e], Unit{}, {==})

# A belt that got something is in the order.
def ord_wake_9(+ds: +List<Nat>, +todo: +List<Nat>, +n6: Nat, +n7: Nat, +n8: Nat, +n9: Nat, +n10: Nat, h: Ord(ds, todo, n6, n7, n8, n9, n10)) -> Ord(ds, M.wake(Nat.is_eq(n9, 60n), 9n, todo), n6, n7, n8, 0n, n10):
  (+c0, r0) = h
  (+c1, r1) = r0
  (+c2, r2) = r1
  (+c3, r3) = r2
  (+c4, r4) = r3
  (+c5, r5) = r4
  (+c6, r6) = r5
  (+c7, r7) = r6
  (Co.add_none(Nat.add(Tu.tally(ds, Tu.Of{6n}), Tu.tally(M.wake(Nat.is_eq(n9, 60n), 9n, todo), Tu.Of{6n})), Or.awake(n6), Nat.is_eq(n9, 60n), Or.cnt_wake(Tu.Of{6n}, Nat.is_eq(n9, 60n), 9n, ds, todo, Or.awake(n6), c0)), (Co.add_none(Nat.add(Tu.tally(ds, Tu.Of{7n}), Tu.tally(M.wake(Nat.is_eq(n9, 60n), 9n, todo), Tu.Of{7n})), Or.awake(n7), Nat.is_eq(n9, 60n), Or.cnt_wake(Tu.Of{7n}, Nat.is_eq(n9, 60n), 9n, ds, todo, Or.awake(n7), c1)), (Co.add_none(Nat.add(Tu.tally(ds, Tu.Of{8n}), Tu.tally(M.wake(Nat.is_eq(n9, 60n), 9n, todo), Tu.Of{8n})), Or.awake(n8), Nat.is_eq(n9, 60n), Or.cnt_wake(Tu.Of{8n}, Nat.is_eq(n9, 60n), 9n, ds, todo, Or.awake(n8), c2)), (Co.all_one(Nat.add(Tu.tally(ds, Tu.Of{9n}), Tu.tally(M.wake(Nat.is_eq(n9, 60n), 9n, todo), Tu.Of{9n})), Nat.is_eq(n9, 60n), Or.cnt_wake(Tu.Of{9n}, Nat.is_eq(n9, 60n), 9n, ds, todo, Or.awake(n9), c3)), (Co.add_none(Nat.add(Tu.tally(ds, Tu.Of{10n}), Tu.tally(M.wake(Nat.is_eq(n9, 60n), 9n, todo), Tu.Of{10n})), Or.awake(n10), Nat.is_eq(n9, 60n), Or.cnt_wake(Tu.Of{10n}, Nat.is_eq(n9, 60n), 9n, ds, todo, Or.awake(n10), c4)), (Co.add_none(Nat.add(Tu.tally(ds, Tu.Of{0n}), Tu.tally(M.wake(Nat.is_eq(n9, 60n), 9n, todo), Tu.Of{0n})), 0n, Nat.is_eq(n9, 60n), Or.cnt_wake(Tu.Of{0n}, Nat.is_eq(n9, 60n), 9n, ds, todo, 0n, c5)), (Co.add_none(Nat.add(Tu.tally(ds, Tu.Of{1n}), Tu.tally(M.wake(Nat.is_eq(n9, 60n), 9n, todo), Tu.Of{1n})), 0n, Nat.is_eq(n9, 60n), Or.cnt_wake(Tu.Of{1n}, Nat.is_eq(n9, 60n), 9n, ds, todo, 0n, c6)), (Co.add_none(Nat.add(Tu.tally(ds, Tu.Past{16n}), Tu.tally(M.wake(Nat.is_eq(n9, 60n), 9n, todo), Tu.Past{16n})), 0n, Nat.is_eq(n9, 60n), Or.cnt_wake(Tu.Past{16n}, Nat.is_eq(n9, 60n), 9n, ds, todo, 0n, c7)), Or.room_wake(Nat.is_eq(n9, 60n), 9n, ds, todo, Nat.add(Or.slept(n6), Nat.add(Or.slept(n7), Nat.add(Or.slept(n8), Nat.add(Or.slept(n9), Or.slept(n10))))), Nat.add(Or.slept(n6), Nat.add(Or.slept(n7), Nat.add(Or.slept(n8), Nat.add(Or.slept(0n), Or.slept(n10))))), 10n, r7, downs_9(Or.slept(n6), Or.slept(n7), Or.slept(n8), Or.slept(n9), Or.slept(n10)))))))))))

# A belt that is visited is awake.
def own_10(+ds: +List<Nat>, +rest: +List<Nat>, +n6: Nat, +n7: Nat, +n8: Nat, +n9: Nat, +n10: Nat, h: Ord(ds, Con{10n, rest}, n6, n7, n8, n9, n10)) -> {Nat.is_eq(n10, 60n) == False{} : Bool}:
  (+c0, r0) = h
  (+c1, r1) = r0
  (+c2, r2) = r1
  (+c3, r3) = r2
  (+c4, r4) = r3
  (+c5, r5) = r4
  (+c6, r6) = r5
  (+c7, r7) = r6
  M.fst({Nat.is_eq(n10, 60n) == False{} : Bool}, {Nat.add(Tu.tally(ds, Tu.Of{10n}), Tu.tally(rest, Tu.Of{10n})) == 0n : Nat}, Or.once(10n, ds, rest, n10, c4, {==}))

def ups_10(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +e: Nat, +x: Nat, +h: T.Le(x, 1n+e)) -> T.Le(Nat.add(a, Nat.add(b, Nat.add(c, Nat.add(d, x)))), 1n+Nat.add(a, Nat.add(b, Nat.add(c, Nat.add(d, e))))):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{5n}}}}}}}, [T.Claim{T.V{4n}, T.Plus{T.K{1n}, T.V{5n}}}], [a, b, c, d, x, e], (h, Unit{}), {==})

def ord_nap_10(+ds: +List<Nat>, +rest: +List<Nat>, +n6: Nat, +n7: Nat, +n8: Nat, +n9: Nat, +n10: Nat, +m: Nat, +g: {Nat.is_eq(m, 60n) == True{} : Bool}, +o: {Nat.is_eq(n10, 60n) == False{} : Bool}, h: Ord(ds, Con{10n, rest}, n6, n7, n8, n9, n10)) -> Ord(ds, M.swap(rest), n6, n7, n8, n9, m):
  (+c0, r0) = h
  (+c1, r1) = r0
  (+c2, r2) = r1
  (+c3, r3) = r2
  (+c4, r4) = r3
  (+c5, r5) = r4
  (+c6, r6) = r5
  (+c7, r7) = r6
  (Lo.nap_cnt(Tu.Of{6n}, 10n, ds, rest, Or.awake(n6), {==}, c0), (Lo.nap_cnt(Tu.Of{7n}, 10n, ds, rest, Or.awake(n7), {==}, c1), (Lo.nap_cnt(Tu.Of{8n}, 10n, ds, rest, Or.awake(n8), {==}, c2), (Lo.nap_cnt(Tu.Of{9n}, 10n, ds, rest, Or.awake(n9), {==}, c3), (Lo.nap_own(Tu.Of{10n}, 10n, ds, rest, n10, m, {==}, o, g, c4), (Lo.nap_cnt(Tu.Of{0n}, 10n, ds, rest, 0n, {==}, c5), (Lo.nap_cnt(Tu.Of{1n}, 10n, ds, rest, 0n, {==}, c6), (Lo.nap_cnt(Tu.Past{16n}, 10n, ds, rest, 0n, {==}, c7), Or.room_nap(10n, ds, rest, Nat.add(Or.slept(n6), Nat.add(Or.slept(n7), Nat.add(Or.slept(n8), Nat.add(Or.slept(n9), Or.slept(n10))))), Nat.add(Or.slept(n6), Nat.add(Or.slept(n7), Nat.add(Or.slept(n8), Nat.add(Or.slept(n9), Or.slept(m))))), 10n, r7, ups_10(Or.slept(n6), Or.slept(n7), Or.slept(n8), Or.slept(n9), Or.slept(n10), Or.slept(m), Co.ones_up(Nat.is_eq(m, 60n), Or.slept(n10))))))))))))

def downs_10(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +e: Nat) -> T.Le(Nat.add(e, Nat.add(a, Nat.add(b, Nat.add(c, Nat.add(d, 0n))))), Nat.add(a, Nat.add(b, Nat.add(c, Nat.add(d, e))))):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.K{0n}}}}}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{0n}}}}}}, [], [e, a, b, c, d], Unit{}, {==})

# A belt that got something is in the order.
def ord_wake_10(+ds: +List<Nat>, +todo: +List<Nat>, +n6: Nat, +n7: Nat, +n8: Nat, +n9: Nat, +n10: Nat, h: Ord(ds, todo, n6, n7, n8, n9, n10)) -> Ord(ds, M.wake(Nat.is_eq(n10, 60n), 10n, todo), n6, n7, n8, n9, 0n):
  (+c0, r0) = h
  (+c1, r1) = r0
  (+c2, r2) = r1
  (+c3, r3) = r2
  (+c4, r4) = r3
  (+c5, r5) = r4
  (+c6, r6) = r5
  (+c7, r7) = r6
  (Co.add_none(Nat.add(Tu.tally(ds, Tu.Of{6n}), Tu.tally(M.wake(Nat.is_eq(n10, 60n), 10n, todo), Tu.Of{6n})), Or.awake(n6), Nat.is_eq(n10, 60n), Or.cnt_wake(Tu.Of{6n}, Nat.is_eq(n10, 60n), 10n, ds, todo, Or.awake(n6), c0)), (Co.add_none(Nat.add(Tu.tally(ds, Tu.Of{7n}), Tu.tally(M.wake(Nat.is_eq(n10, 60n), 10n, todo), Tu.Of{7n})), Or.awake(n7), Nat.is_eq(n10, 60n), Or.cnt_wake(Tu.Of{7n}, Nat.is_eq(n10, 60n), 10n, ds, todo, Or.awake(n7), c1)), (Co.add_none(Nat.add(Tu.tally(ds, Tu.Of{8n}), Tu.tally(M.wake(Nat.is_eq(n10, 60n), 10n, todo), Tu.Of{8n})), Or.awake(n8), Nat.is_eq(n10, 60n), Or.cnt_wake(Tu.Of{8n}, Nat.is_eq(n10, 60n), 10n, ds, todo, Or.awake(n8), c2)), (Co.add_none(Nat.add(Tu.tally(ds, Tu.Of{9n}), Tu.tally(M.wake(Nat.is_eq(n10, 60n), 10n, todo), Tu.Of{9n})), Or.awake(n9), Nat.is_eq(n10, 60n), Or.cnt_wake(Tu.Of{9n}, Nat.is_eq(n10, 60n), 10n, ds, todo, Or.awake(n9), c3)), (Co.all_one(Nat.add(Tu.tally(ds, Tu.Of{10n}), Tu.tally(M.wake(Nat.is_eq(n10, 60n), 10n, todo), Tu.Of{10n})), Nat.is_eq(n10, 60n), Or.cnt_wake(Tu.Of{10n}, Nat.is_eq(n10, 60n), 10n, ds, todo, Or.awake(n10), c4)), (Co.add_none(Nat.add(Tu.tally(ds, Tu.Of{0n}), Tu.tally(M.wake(Nat.is_eq(n10, 60n), 10n, todo), Tu.Of{0n})), 0n, Nat.is_eq(n10, 60n), Or.cnt_wake(Tu.Of{0n}, Nat.is_eq(n10, 60n), 10n, ds, todo, 0n, c5)), (Co.add_none(Nat.add(Tu.tally(ds, Tu.Of{1n}), Tu.tally(M.wake(Nat.is_eq(n10, 60n), 10n, todo), Tu.Of{1n})), 0n, Nat.is_eq(n10, 60n), Or.cnt_wake(Tu.Of{1n}, Nat.is_eq(n10, 60n), 10n, ds, todo, 0n, c6)), (Co.add_none(Nat.add(Tu.tally(ds, Tu.Past{16n}), Tu.tally(M.wake(Nat.is_eq(n10, 60n), 10n, todo), Tu.Past{16n})), 0n, Nat.is_eq(n10, 60n), Or.cnt_wake(Tu.Past{16n}, Nat.is_eq(n10, 60n), 10n, ds, todo, 0n, c7)), Or.room_wake(Nat.is_eq(n10, 60n), 10n, ds, todo, Nat.add(Or.slept(n6), Nat.add(Or.slept(n7), Nat.add(Or.slept(n8), Nat.add(Or.slept(n9), Or.slept(n10))))), Nat.add(Or.slept(n6), Nat.add(Or.slept(n7), Nat.add(Or.slept(n8), Nat.add(Or.slept(n9), Or.slept(0n))))), 10n, r7, downs_10(Or.slept(n6), Or.slept(n7), Or.slept(n8), Or.slept(n9), Or.slept(n10)))))))))))

def ord_nap_11(+ds: +List<Nat>, +rest: +List<Nat>, +n6: Nat, +n7: Nat, +n8: Nat, +n9: Nat, +n10: Nat, h: Ord(ds, Con{11n, rest}, n6, n7, n8, n9, n10)) -> Ord(ds, M.swap(rest), n6, n7, n8, n9, n10):
  (+c0, r0) = h
  (+c1, r1) = r0
  (+c2, r2) = r1
  (+c3, r3) = r2
  (+c4, r4) = r3
  (+c5, r5) = r4
  (+c6, r6) = r5
  (+c7, r7) = r6
  (Lo.nap_cnt(Tu.Of{6n}, 11n, ds, rest, Or.awake(n6), {==}, c0), (Lo.nap_cnt(Tu.Of{7n}, 11n, ds, rest, Or.awake(n7), {==}, c1), (Lo.nap_cnt(Tu.Of{8n}, 11n, ds, rest, Or.awake(n8), {==}, c2), (Lo.nap_cnt(Tu.Of{9n}, 11n, ds, rest, Or.awake(n9), {==}, c3), (Lo.nap_cnt(Tu.Of{10n}, 11n, ds, rest, Or.awake(n10), {==}, c4), (Lo.nap_cnt(Tu.Of{0n}, 11n, ds, rest, 0n, {==}, c5), (Lo.nap_cnt(Tu.Of{1n}, 11n, ds, rest, 0n, {==}, c6), (Lo.nap_cnt(Tu.Past{16n}, 11n, ds, rest, 0n, {==}, c7), Or.room_nap(11n, ds, rest, Nat.add(Or.slept(n6), Nat.add(Or.slept(n7), Nat.add(Or.slept(n8), Nat.add(Or.slept(n9), Or.slept(n10))))), Nat.add(Or.slept(n6), Nat.add(Or.slept(n7), Nat.add(Or.slept(n8), Nat.add(Or.slept(n9), Or.slept(n10))))), 10n, r7, A.le_succ(Nat.add(Or.slept(n6), Nat.add(Or.slept(n7), Nat.add(Or.slept(n8), Nat.add(Or.slept(n9), Or.slept(n10)))))))))))))))

def ord_nap_12(+ds: +List<Nat>, +rest: +List<Nat>, +n6: Nat, +n7: Nat, +n8: Nat, +n9: Nat, +n10: Nat, h: Ord(ds, Con{12n, rest}, n6, n7, n8, n9, n10)) -> Ord(ds, M.swap(rest), n6, n7, n8, n9, n10):
  (+c0, r0) = h
  (+c1, r1) = r0
  (+c2, r2) = r1
  (+c3, r3) = r2
  (+c4, r4) = r3
  (+c5, r5) = r4
  (+c6, r6) = r5
  (+c7, r7) = r6
  (Lo.nap_cnt(Tu.Of{6n}, 12n, ds, rest, Or.awake(n6), {==}, c0), (Lo.nap_cnt(Tu.Of{7n}, 12n, ds, rest, Or.awake(n7), {==}, c1), (Lo.nap_cnt(Tu.Of{8n}, 12n, ds, rest, Or.awake(n8), {==}, c2), (Lo.nap_cnt(Tu.Of{9n}, 12n, ds, rest, Or.awake(n9), {==}, c3), (Lo.nap_cnt(Tu.Of{10n}, 12n, ds, rest, Or.awake(n10), {==}, c4), (Lo.nap_cnt(Tu.Of{0n}, 12n, ds, rest, 0n, {==}, c5), (Lo.nap_cnt(Tu.Of{1n}, 12n, ds, rest, 0n, {==}, c6), (Lo.nap_cnt(Tu.Past{16n}, 12n, ds, rest, 0n, {==}, c7), Or.room_nap(12n, ds, rest, Nat.add(Or.slept(n6), Nat.add(Or.slept(n7), Nat.add(Or.slept(n8), Nat.add(Or.slept(n9), Or.slept(n10))))), Nat.add(Or.slept(n6), Nat.add(Or.slept(n7), Nat.add(Or.slept(n8), Nat.add(Or.slept(n9), Or.slept(n10))))), 10n, r7, A.le_succ(Nat.add(Or.slept(n6), Nat.add(Or.slept(n7), Nat.add(Or.slept(n8), Nat.add(Or.slept(n9), Or.slept(n10)))))))))))))))

def ord_nap_13(+ds: +List<Nat>, +rest: +List<Nat>, +n6: Nat, +n7: Nat, +n8: Nat, +n9: Nat, +n10: Nat, h: Ord(ds, Con{13n, rest}, n6, n7, n8, n9, n10)) -> Ord(ds, M.swap(rest), n6, n7, n8, n9, n10):
  (+c0, r0) = h
  (+c1, r1) = r0
  (+c2, r2) = r1
  (+c3, r3) = r2
  (+c4, r4) = r3
  (+c5, r5) = r4
  (+c6, r6) = r5
  (+c7, r7) = r6
  (Lo.nap_cnt(Tu.Of{6n}, 13n, ds, rest, Or.awake(n6), {==}, c0), (Lo.nap_cnt(Tu.Of{7n}, 13n, ds, rest, Or.awake(n7), {==}, c1), (Lo.nap_cnt(Tu.Of{8n}, 13n, ds, rest, Or.awake(n8), {==}, c2), (Lo.nap_cnt(Tu.Of{9n}, 13n, ds, rest, Or.awake(n9), {==}, c3), (Lo.nap_cnt(Tu.Of{10n}, 13n, ds, rest, Or.awake(n10), {==}, c4), (Lo.nap_cnt(Tu.Of{0n}, 13n, ds, rest, 0n, {==}, c5), (Lo.nap_cnt(Tu.Of{1n}, 13n, ds, rest, 0n, {==}, c6), (Lo.nap_cnt(Tu.Past{16n}, 13n, ds, rest, 0n, {==}, c7), Or.room_nap(13n, ds, rest, Nat.add(Or.slept(n6), Nat.add(Or.slept(n7), Nat.add(Or.slept(n8), Nat.add(Or.slept(n9), Or.slept(n10))))), Nat.add(Or.slept(n6), Nat.add(Or.slept(n7), Nat.add(Or.slept(n8), Nat.add(Or.slept(n9), Or.slept(n10))))), 10n, r7, A.le_succ(Nat.add(Or.slept(n6), Nat.add(Or.slept(n7), Nat.add(Or.slept(n8), Nat.add(Or.slept(n9), Or.slept(n10)))))))))))))))

# How often a belt comes when nothing was visited yet.
def of_6(+done: +List<Nat>, +rest: +List<Nat>, +n6: Nat, +n7: Nat, +n8: Nat, +n9: Nat, +n10: Nat, +e: {Tu.tally(done, Tu.Of{6n}) == 0n : Nat}, h: Ord(done, rest, n6, n7, n8, n9, n10)) -> {Tu.tally(rest, Tu.Of{6n}) == Or.awake(n6) : Nat}:
  (+c0, r0) = h
  (+c1, r1) = r0
  (+c2, r2) = r1
  (+c3, r3) = r2
  (+c4, r4) = r3
  (+c5, r5) = r4
  (+c6, r6) = r5
  (+c7, r7) = r6
  (%e : {Nat.add(_, Tu.tally(rest, Tu.Of{6n})) == Or.awake(n6) : Nat}; c0)

# How often a belt comes when nothing was visited yet.
def of_7(+done: +List<Nat>, +rest: +List<Nat>, +n6: Nat, +n7: Nat, +n8: Nat, +n9: Nat, +n10: Nat, +e: {Tu.tally(done, Tu.Of{7n}) == 0n : Nat}, h: Ord(done, rest, n6, n7, n8, n9, n10)) -> {Tu.tally(rest, Tu.Of{7n}) == Or.awake(n7) : Nat}:
  (+c0, r0) = h
  (+c1, r1) = r0
  (+c2, r2) = r1
  (+c3, r3) = r2
  (+c4, r4) = r3
  (+c5, r5) = r4
  (+c6, r6) = r5
  (+c7, r7) = r6
  (%e : {Nat.add(_, Tu.tally(rest, Tu.Of{7n})) == Or.awake(n7) : Nat}; c1)

# How often a belt comes when nothing was visited yet.
def of_8(+done: +List<Nat>, +rest: +List<Nat>, +n6: Nat, +n7: Nat, +n8: Nat, +n9: Nat, +n10: Nat, +e: {Tu.tally(done, Tu.Of{8n}) == 0n : Nat}, h: Ord(done, rest, n6, n7, n8, n9, n10)) -> {Tu.tally(rest, Tu.Of{8n}) == Or.awake(n8) : Nat}:
  (+c0, r0) = h
  (+c1, r1) = r0
  (+c2, r2) = r1
  (+c3, r3) = r2
  (+c4, r4) = r3
  (+c5, r5) = r4
  (+c6, r6) = r5
  (+c7, r7) = r6
  (%e : {Nat.add(_, Tu.tally(rest, Tu.Of{8n})) == Or.awake(n8) : Nat}; c2)

# How often a belt comes when nothing was visited yet.
def of_9(+done: +List<Nat>, +rest: +List<Nat>, +n6: Nat, +n7: Nat, +n8: Nat, +n9: Nat, +n10: Nat, +e: {Tu.tally(done, Tu.Of{9n}) == 0n : Nat}, h: Ord(done, rest, n6, n7, n8, n9, n10)) -> {Tu.tally(rest, Tu.Of{9n}) == Or.awake(n9) : Nat}:
  (+c0, r0) = h
  (+c1, r1) = r0
  (+c2, r2) = r1
  (+c3, r3) = r2
  (+c4, r4) = r3
  (+c5, r5) = r4
  (+c6, r6) = r5
  (+c7, r7) = r6
  (%e : {Nat.add(_, Tu.tally(rest, Tu.Of{9n})) == Or.awake(n9) : Nat}; c3)

# How often a belt comes when nothing was visited yet.
def of_10(+done: +List<Nat>, +rest: +List<Nat>, +n6: Nat, +n7: Nat, +n8: Nat, +n9: Nat, +n10: Nat, +e: {Tu.tally(done, Tu.Of{10n}) == 0n : Nat}, h: Ord(done, rest, n6, n7, n8, n9, n10)) -> {Tu.tally(rest, Tu.Of{10n}) == Or.awake(n10) : Nat}:
  (+c0, r0) = h
  (+c1, r1) = r0
  (+c2, r2) = r1
  (+c3, r3) = r2
  (+c4, r4) = r3
  (+c5, r5) = r4
  (+c6, r6) = r5
  (+c7, r7) = r6
  (%e : {Nat.add(_, Tu.tally(rest, Tu.Of{10n})) == Or.awake(n10) : Nat}; c4)
