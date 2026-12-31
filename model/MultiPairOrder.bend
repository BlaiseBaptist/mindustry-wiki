import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./MultiCruOrder.bend as Co
import ./MultiLoop.bend as Lo
import ./PyraOrder.bend as Or
import ./PyraTurns.bend as Tu
import ./Timing.bend as T

# What is in the order of the 6x4 with two multi-presses (MultiPairOne.bend): each belt
# once if it is awake, the presses not again, nothing out of range, room for all.
# ds: visited in this tick; todo: still to come; n4 to n6: idle visits of the belts.
# Written by explore/multi/gen_pair_order.py.

def Ord(+ds: +List<Nat>, +todo: +List<Nat>, +n4: Nat, +n5: Nat, +n6: Nat) -> Data:
  M.Both(Or.Cnt(Tu.Of{4n}, ds, todo, Or.awake(n4)), M.Both(Or.Cnt(Tu.Of{5n}, ds, todo, Or.awake(n5)), M.Both(Or.Cnt(Tu.Of{6n}, ds, todo, Or.awake(n6)), M.Both(Or.Cnt(Tu.Of{0n}, ds, todo, 0n), M.Both(Or.Cnt(Tu.Of{1n}, ds, todo, 0n), M.Both(Or.Cnt(Tu.Past{10n}, ds, todo, 0n), Or.Room(ds, todo, Nat.add(Or.slept(n4), Nat.add(Or.slept(n5), Or.slept(n6))), 6n)))))))

def ord_go(+i: Nat, +ds: +List<Nat>, +rest: +List<Nat>, +n4: Nat, +n5: Nat, +n6: Nat, h: Ord(ds, Con{i, rest}, n4, n5, n6)) -> Ord(Con{i, ds}, rest, n4, n5, n6):
  (+c0, r0) = h
  (+c1, r1) = r0
  (+c2, r2) = r1
  (+c3, r3) = r2
  (+c4, r4) = r3
  (+c5, r5) = r4
  (Or.cnt_go(Tu.Of{4n}, i, ds, rest, Or.awake(n4), c0), (Or.cnt_go(Tu.Of{5n}, i, ds, rest, Or.awake(n5), c1), (Or.cnt_go(Tu.Of{6n}, i, ds, rest, Or.awake(n6), c2), (Or.cnt_go(Tu.Of{0n}, i, ds, rest, 0n, c3), (Or.cnt_go(Tu.Of{1n}, i, ds, rest, 0n, c4), (Or.cnt_go(Tu.Past{10n}, i, ds, rest, 0n, c5), Or.room_go(i, ds, rest, Nat.add(Or.slept(n4), Nat.add(Or.slept(n5), Or.slept(n6))), 6n, r5)))))))

# Only whether a belt sleeps counts.
def ord_same(+ds: +List<Nat>, +todo: +List<Nat>, +n4: Nat, +n5: Nat, +n6: Nat, +m4: Nat, +m5: Nat, +m6: Nat, +e4: {Nat.is_eq(n4, 60n) == Nat.is_eq(m4, 60n) : Bool}, +e5: {Nat.is_eq(n5, 60n) == Nat.is_eq(m5, 60n) : Bool}, +e6: {Nat.is_eq(n6, 60n) == Nat.is_eq(m6, 60n) : Bool}, h: Ord(ds, todo, n4, n5, n6)) -> Ord(ds, todo, m4, m5, m6):
  (+c0, r0) = h
  (+c1, r1) = r0
  (+c2, r2) = r1
  (+c3, r3) = r2
  (+c4, r4) = r3
  (+c5, r5) = r4
  ((%e4 : Or.Cnt(Tu.Of{4n}, ds, todo, M.ones(Bool.not(_))); c0), ((%e5 : Or.Cnt(Tu.Of{5n}, ds, todo, M.ones(Bool.not(_))); c1), ((%e6 : Or.Cnt(Tu.Of{6n}, ds, todo, M.ones(Bool.not(_))); c2), (c3, (c4, (c5, (%e4 : Or.Room(ds, todo, Nat.add(M.ones(_), Nat.add(Or.slept(m5), Or.slept(m6))), 6n); %e5 : Or.Room(ds, todo, Nat.add(Or.slept(n4), Nat.add(M.ones(_), Or.slept(m6))), 6n); %e6 : Or.Room(ds, todo, Nat.add(Or.slept(n4), Nat.add(Or.slept(n5), M.ones(_))), 6n); r5)))))))

# A belt that is visited is awake.
def own_4(+ds: +List<Nat>, +rest: +List<Nat>, +n4: Nat, +n5: Nat, +n6: Nat, h: Ord(ds, Con{4n, rest}, n4, n5, n6)) -> {Nat.is_eq(n4, 60n) == False{} : Bool}:
  (+c0, r0) = h
  (+c1, r1) = r0
  (+c2, r2) = r1
  (+c3, r3) = r2
  (+c4, r4) = r3
  (+c5, r5) = r4
  M.fst({Nat.is_eq(n4, 60n) == False{} : Bool}, {Nat.add(Tu.tally(ds, Tu.Of{4n}), Tu.tally(rest, Tu.Of{4n})) == 0n : Nat}, Or.once(4n, ds, rest, n4, c0, {==}))

def ups_4(+a: Nat, +b: Nat, +c: Nat, +x: Nat, +h: T.Le(x, 1n+a)) -> T.Le(Nat.add(x, Nat.add(b, c)), 1n+Nat.add(a, Nat.add(b, c))):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.K{1n}, T.Plus{T.V{3n}, T.Plus{T.V{1n}, T.V{2n}}}}}, [T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.V{3n}}}], [x, b, c, a], (h, Unit{}), {==})

def ord_nap_4(+ds: +List<Nat>, +rest: +List<Nat>, +n4: Nat, +n5: Nat, +n6: Nat, +m: Nat, +g: {Nat.is_eq(m, 60n) == True{} : Bool}, +o: {Nat.is_eq(n4, 60n) == False{} : Bool}, h: Ord(ds, Con{4n, rest}, n4, n5, n6)) -> Ord(ds, M.swap(rest), m, n5, n6):
  (+c0, r0) = h
  (+c1, r1) = r0
  (+c2, r2) = r1
  (+c3, r3) = r2
  (+c4, r4) = r3
  (+c5, r5) = r4
  (Lo.nap_own(Tu.Of{4n}, 4n, ds, rest, n4, m, {==}, o, g, c0), (Lo.nap_cnt(Tu.Of{5n}, 4n, ds, rest, Or.awake(n5), {==}, c1), (Lo.nap_cnt(Tu.Of{6n}, 4n, ds, rest, Or.awake(n6), {==}, c2), (Lo.nap_cnt(Tu.Of{0n}, 4n, ds, rest, 0n, {==}, c3), (Lo.nap_cnt(Tu.Of{1n}, 4n, ds, rest, 0n, {==}, c4), (Lo.nap_cnt(Tu.Past{10n}, 4n, ds, rest, 0n, {==}, c5), Or.room_nap(4n, ds, rest, Nat.add(Or.slept(n4), Nat.add(Or.slept(n5), Or.slept(n6))), Nat.add(Or.slept(m), Nat.add(Or.slept(n5), Or.slept(n6))), 6n, r5, ups_4(Or.slept(n4), Or.slept(n5), Or.slept(n6), Or.slept(m), Co.ones_up(Nat.is_eq(m, 60n), Or.slept(n4))))))))))

def downs_4(+a: Nat, +b: Nat, +c: Nat) -> T.Le(Nat.add(a, Nat.add(0n, Nat.add(b, c))), Nat.add(a, Nat.add(b, c))):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{0n}, T.Plus{T.V{1n}, T.V{2n}}}}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}, [], [a, b, c], Unit{}, {==})

# A belt that got something is in the order.
def ord_wake_4(+ds: +List<Nat>, +todo: +List<Nat>, +n4: Nat, +n5: Nat, +n6: Nat, h: Ord(ds, todo, n4, n5, n6)) -> Ord(ds, M.wake(Nat.is_eq(n4, 60n), 4n, todo), 0n, n5, n6):
  (+c0, r0) = h
  (+c1, r1) = r0
  (+c2, r2) = r1
  (+c3, r3) = r2
  (+c4, r4) = r3
  (+c5, r5) = r4
  (Co.all_one(Nat.add(Tu.tally(ds, Tu.Of{4n}), Tu.tally(M.wake(Nat.is_eq(n4, 60n), 4n, todo), Tu.Of{4n})), Nat.is_eq(n4, 60n), Or.cnt_wake(Tu.Of{4n}, Nat.is_eq(n4, 60n), 4n, ds, todo, Or.awake(n4), c0)), (Co.add_none(Nat.add(Tu.tally(ds, Tu.Of{5n}), Tu.tally(M.wake(Nat.is_eq(n4, 60n), 4n, todo), Tu.Of{5n})), Or.awake(n5), Nat.is_eq(n4, 60n), Or.cnt_wake(Tu.Of{5n}, Nat.is_eq(n4, 60n), 4n, ds, todo, Or.awake(n5), c1)), (Co.add_none(Nat.add(Tu.tally(ds, Tu.Of{6n}), Tu.tally(M.wake(Nat.is_eq(n4, 60n), 4n, todo), Tu.Of{6n})), Or.awake(n6), Nat.is_eq(n4, 60n), Or.cnt_wake(Tu.Of{6n}, Nat.is_eq(n4, 60n), 4n, ds, todo, Or.awake(n6), c2)), (Co.add_none(Nat.add(Tu.tally(ds, Tu.Of{0n}), Tu.tally(M.wake(Nat.is_eq(n4, 60n), 4n, todo), Tu.Of{0n})), 0n, Nat.is_eq(n4, 60n), Or.cnt_wake(Tu.Of{0n}, Nat.is_eq(n4, 60n), 4n, ds, todo, 0n, c3)), (Co.add_none(Nat.add(Tu.tally(ds, Tu.Of{1n}), Tu.tally(M.wake(Nat.is_eq(n4, 60n), 4n, todo), Tu.Of{1n})), 0n, Nat.is_eq(n4, 60n), Or.cnt_wake(Tu.Of{1n}, Nat.is_eq(n4, 60n), 4n, ds, todo, 0n, c4)), (Co.add_none(Nat.add(Tu.tally(ds, Tu.Past{10n}), Tu.tally(M.wake(Nat.is_eq(n4, 60n), 4n, todo), Tu.Past{10n})), 0n, Nat.is_eq(n4, 60n), Or.cnt_wake(Tu.Past{10n}, Nat.is_eq(n4, 60n), 4n, ds, todo, 0n, c5)), Or.room_wake(Nat.is_eq(n4, 60n), 4n, ds, todo, Nat.add(Or.slept(n4), Nat.add(Or.slept(n5), Or.slept(n6))), Nat.add(Or.slept(0n), Nat.add(Or.slept(n5), Or.slept(n6))), 6n, r5, downs_4(Or.slept(n4), Or.slept(n5), Or.slept(n6)))))))))

# A belt that is visited is awake.
def own_5(+ds: +List<Nat>, +rest: +List<Nat>, +n4: Nat, +n5: Nat, +n6: Nat, h: Ord(ds, Con{5n, rest}, n4, n5, n6)) -> {Nat.is_eq(n5, 60n) == False{} : Bool}:
  (+c0, r0) = h
  (+c1, r1) = r0
  (+c2, r2) = r1
  (+c3, r3) = r2
  (+c4, r4) = r3
  (+c5, r5) = r4
  M.fst({Nat.is_eq(n5, 60n) == False{} : Bool}, {Nat.add(Tu.tally(ds, Tu.Of{5n}), Tu.tally(rest, Tu.Of{5n})) == 0n : Nat}, Or.once(5n, ds, rest, n5, c1, {==}))

def ups_5(+a: Nat, +b: Nat, +c: Nat, +x: Nat, +h: T.Le(x, 1n+b)) -> T.Le(Nat.add(a, Nat.add(x, c)), 1n+Nat.add(a, Nat.add(b, c))):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{3n}, T.V{2n}}}}}, [T.Claim{T.V{1n}, T.Plus{T.K{1n}, T.V{3n}}}], [a, x, c, b], (h, Unit{}), {==})

def ord_nap_5(+ds: +List<Nat>, +rest: +List<Nat>, +n4: Nat, +n5: Nat, +n6: Nat, +m: Nat, +g: {Nat.is_eq(m, 60n) == True{} : Bool}, +o: {Nat.is_eq(n5, 60n) == False{} : Bool}, h: Ord(ds, Con{5n, rest}, n4, n5, n6)) -> Ord(ds, M.swap(rest), n4, m, n6):
  (+c0, r0) = h
  (+c1, r1) = r0
  (+c2, r2) = r1
  (+c3, r3) = r2
  (+c4, r4) = r3
  (+c5, r5) = r4
  (Lo.nap_cnt(Tu.Of{4n}, 5n, ds, rest, Or.awake(n4), {==}, c0), (Lo.nap_own(Tu.Of{5n}, 5n, ds, rest, n5, m, {==}, o, g, c1), (Lo.nap_cnt(Tu.Of{6n}, 5n, ds, rest, Or.awake(n6), {==}, c2), (Lo.nap_cnt(Tu.Of{0n}, 5n, ds, rest, 0n, {==}, c3), (Lo.nap_cnt(Tu.Of{1n}, 5n, ds, rest, 0n, {==}, c4), (Lo.nap_cnt(Tu.Past{10n}, 5n, ds, rest, 0n, {==}, c5), Or.room_nap(5n, ds, rest, Nat.add(Or.slept(n4), Nat.add(Or.slept(n5), Or.slept(n6))), Nat.add(Or.slept(n4), Nat.add(Or.slept(m), Or.slept(n6))), 6n, r5, ups_5(Or.slept(n4), Or.slept(n5), Or.slept(n6), Or.slept(m), Co.ones_up(Nat.is_eq(m, 60n), Or.slept(n5))))))))))

def downs_5(+a: Nat, +b: Nat, +c: Nat) -> T.Le(Nat.add(b, Nat.add(a, Nat.add(0n, c))), Nat.add(a, Nat.add(b, c))):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.K{0n}, T.V{2n}}}}, T.Plus{T.V{1n}, T.Plus{T.V{0n}, T.V{2n}}}}, [], [b, a, c], Unit{}, {==})

# A belt that got something is in the order.
def ord_wake_5(+ds: +List<Nat>, +todo: +List<Nat>, +n4: Nat, +n5: Nat, +n6: Nat, h: Ord(ds, todo, n4, n5, n6)) -> Ord(ds, M.wake(Nat.is_eq(n5, 60n), 5n, todo), n4, 0n, n6):
  (+c0, r0) = h
  (+c1, r1) = r0
  (+c2, r2) = r1
  (+c3, r3) = r2
  (+c4, r4) = r3
  (+c5, r5) = r4
  (Co.add_none(Nat.add(Tu.tally(ds, Tu.Of{4n}), Tu.tally(M.wake(Nat.is_eq(n5, 60n), 5n, todo), Tu.Of{4n})), Or.awake(n4), Nat.is_eq(n5, 60n), Or.cnt_wake(Tu.Of{4n}, Nat.is_eq(n5, 60n), 5n, ds, todo, Or.awake(n4), c0)), (Co.all_one(Nat.add(Tu.tally(ds, Tu.Of{5n}), Tu.tally(M.wake(Nat.is_eq(n5, 60n), 5n, todo), Tu.Of{5n})), Nat.is_eq(n5, 60n), Or.cnt_wake(Tu.Of{5n}, Nat.is_eq(n5, 60n), 5n, ds, todo, Or.awake(n5), c1)), (Co.add_none(Nat.add(Tu.tally(ds, Tu.Of{6n}), Tu.tally(M.wake(Nat.is_eq(n5, 60n), 5n, todo), Tu.Of{6n})), Or.awake(n6), Nat.is_eq(n5, 60n), Or.cnt_wake(Tu.Of{6n}, Nat.is_eq(n5, 60n), 5n, ds, todo, Or.awake(n6), c2)), (Co.add_none(Nat.add(Tu.tally(ds, Tu.Of{0n}), Tu.tally(M.wake(Nat.is_eq(n5, 60n), 5n, todo), Tu.Of{0n})), 0n, Nat.is_eq(n5, 60n), Or.cnt_wake(Tu.Of{0n}, Nat.is_eq(n5, 60n), 5n, ds, todo, 0n, c3)), (Co.add_none(Nat.add(Tu.tally(ds, Tu.Of{1n}), Tu.tally(M.wake(Nat.is_eq(n5, 60n), 5n, todo), Tu.Of{1n})), 0n, Nat.is_eq(n5, 60n), Or.cnt_wake(Tu.Of{1n}, Nat.is_eq(n5, 60n), 5n, ds, todo, 0n, c4)), (Co.add_none(Nat.add(Tu.tally(ds, Tu.Past{10n}), Tu.tally(M.wake(Nat.is_eq(n5, 60n), 5n, todo), Tu.Past{10n})), 0n, Nat.is_eq(n5, 60n), Or.cnt_wake(Tu.Past{10n}, Nat.is_eq(n5, 60n), 5n, ds, todo, 0n, c5)), Or.room_wake(Nat.is_eq(n5, 60n), 5n, ds, todo, Nat.add(Or.slept(n4), Nat.add(Or.slept(n5), Or.slept(n6))), Nat.add(Or.slept(n4), Nat.add(Or.slept(0n), Or.slept(n6))), 6n, r5, downs_5(Or.slept(n4), Or.slept(n5), Or.slept(n6)))))))))

# A belt that is visited is awake.
def own_6(+ds: +List<Nat>, +rest: +List<Nat>, +n4: Nat, +n5: Nat, +n6: Nat, h: Ord(ds, Con{6n, rest}, n4, n5, n6)) -> {Nat.is_eq(n6, 60n) == False{} : Bool}:
  (+c0, r0) = h
  (+c1, r1) = r0
  (+c2, r2) = r1
  (+c3, r3) = r2
  (+c4, r4) = r3
  (+c5, r5) = r4
  M.fst({Nat.is_eq(n6, 60n) == False{} : Bool}, {Nat.add(Tu.tally(ds, Tu.Of{6n}), Tu.tally(rest, Tu.Of{6n})) == 0n : Nat}, Or.once(6n, ds, rest, n6, c2, {==}))

def ups_6(+a: Nat, +b: Nat, +c: Nat, +x: Nat, +h: T.Le(x, 1n+c)) -> T.Le(Nat.add(a, Nat.add(b, x)), 1n+Nat.add(a, Nat.add(b, c))):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{3n}}}}}, [T.Claim{T.V{2n}, T.Plus{T.K{1n}, T.V{3n}}}], [a, b, x, c], (h, Unit{}), {==})

def ord_nap_6(+ds: +List<Nat>, +rest: +List<Nat>, +n4: Nat, +n5: Nat, +n6: Nat, +m: Nat, +g: {Nat.is_eq(m, 60n) == True{} : Bool}, +o: {Nat.is_eq(n6, 60n) == False{} : Bool}, h: Ord(ds, Con{6n, rest}, n4, n5, n6)) -> Ord(ds, M.swap(rest), n4, n5, m):
  (+c0, r0) = h
  (+c1, r1) = r0
  (+c2, r2) = r1
  (+c3, r3) = r2
  (+c4, r4) = r3
  (+c5, r5) = r4
  (Lo.nap_cnt(Tu.Of{4n}, 6n, ds, rest, Or.awake(n4), {==}, c0), (Lo.nap_cnt(Tu.Of{5n}, 6n, ds, rest, Or.awake(n5), {==}, c1), (Lo.nap_own(Tu.Of{6n}, 6n, ds, rest, n6, m, {==}, o, g, c2), (Lo.nap_cnt(Tu.Of{0n}, 6n, ds, rest, 0n, {==}, c3), (Lo.nap_cnt(Tu.Of{1n}, 6n, ds, rest, 0n, {==}, c4), (Lo.nap_cnt(Tu.Past{10n}, 6n, ds, rest, 0n, {==}, c5), Or.room_nap(6n, ds, rest, Nat.add(Or.slept(n4), Nat.add(Or.slept(n5), Or.slept(n6))), Nat.add(Or.slept(n4), Nat.add(Or.slept(n5), Or.slept(m))), 6n, r5, ups_6(Or.slept(n4), Or.slept(n5), Or.slept(n6), Or.slept(m), Co.ones_up(Nat.is_eq(m, 60n), Or.slept(n6))))))))))

def downs_6(+a: Nat, +b: Nat, +c: Nat) -> T.Le(Nat.add(c, Nat.add(a, Nat.add(b, 0n))), Nat.add(a, Nat.add(b, c))):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.K{0n}}}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{0n}}}}, [], [c, a, b], Unit{}, {==})

# A belt that got something is in the order.
def ord_wake_6(+ds: +List<Nat>, +todo: +List<Nat>, +n4: Nat, +n5: Nat, +n6: Nat, h: Ord(ds, todo, n4, n5, n6)) -> Ord(ds, M.wake(Nat.is_eq(n6, 60n), 6n, todo), n4, n5, 0n):
  (+c0, r0) = h
  (+c1, r1) = r0
  (+c2, r2) = r1
  (+c3, r3) = r2
  (+c4, r4) = r3
  (+c5, r5) = r4
  (Co.add_none(Nat.add(Tu.tally(ds, Tu.Of{4n}), Tu.tally(M.wake(Nat.is_eq(n6, 60n), 6n, todo), Tu.Of{4n})), Or.awake(n4), Nat.is_eq(n6, 60n), Or.cnt_wake(Tu.Of{4n}, Nat.is_eq(n6, 60n), 6n, ds, todo, Or.awake(n4), c0)), (Co.add_none(Nat.add(Tu.tally(ds, Tu.Of{5n}), Tu.tally(M.wake(Nat.is_eq(n6, 60n), 6n, todo), Tu.Of{5n})), Or.awake(n5), Nat.is_eq(n6, 60n), Or.cnt_wake(Tu.Of{5n}, Nat.is_eq(n6, 60n), 6n, ds, todo, Or.awake(n5), c1)), (Co.all_one(Nat.add(Tu.tally(ds, Tu.Of{6n}), Tu.tally(M.wake(Nat.is_eq(n6, 60n), 6n, todo), Tu.Of{6n})), Nat.is_eq(n6, 60n), Or.cnt_wake(Tu.Of{6n}, Nat.is_eq(n6, 60n), 6n, ds, todo, Or.awake(n6), c2)), (Co.add_none(Nat.add(Tu.tally(ds, Tu.Of{0n}), Tu.tally(M.wake(Nat.is_eq(n6, 60n), 6n, todo), Tu.Of{0n})), 0n, Nat.is_eq(n6, 60n), Or.cnt_wake(Tu.Of{0n}, Nat.is_eq(n6, 60n), 6n, ds, todo, 0n, c3)), (Co.add_none(Nat.add(Tu.tally(ds, Tu.Of{1n}), Tu.tally(M.wake(Nat.is_eq(n6, 60n), 6n, todo), Tu.Of{1n})), 0n, Nat.is_eq(n6, 60n), Or.cnt_wake(Tu.Of{1n}, Nat.is_eq(n6, 60n), 6n, ds, todo, 0n, c4)), (Co.add_none(Nat.add(Tu.tally(ds, Tu.Past{10n}), Tu.tally(M.wake(Nat.is_eq(n6, 60n), 6n, todo), Tu.Past{10n})), 0n, Nat.is_eq(n6, 60n), Or.cnt_wake(Tu.Past{10n}, Nat.is_eq(n6, 60n), 6n, ds, todo, 0n, c5)), Or.room_wake(Nat.is_eq(n6, 60n), 6n, ds, todo, Nat.add(Or.slept(n4), Nat.add(Or.slept(n5), Or.slept(n6))), Nat.add(Or.slept(n4), Nat.add(Or.slept(n5), Or.slept(0n))), 6n, r5, downs_6(Or.slept(n4), Or.slept(n5), Or.slept(n6)))))))))

def ord_nap_7(+ds: +List<Nat>, +rest: +List<Nat>, +n4: Nat, +n5: Nat, +n6: Nat, h: Ord(ds, Con{7n, rest}, n4, n5, n6)) -> Ord(ds, M.swap(rest), n4, n5, n6):
  (+c0, r0) = h
  (+c1, r1) = r0
  (+c2, r2) = r1
  (+c3, r3) = r2
  (+c4, r4) = r3
  (+c5, r5) = r4
  (Lo.nap_cnt(Tu.Of{4n}, 7n, ds, rest, Or.awake(n4), {==}, c0), (Lo.nap_cnt(Tu.Of{5n}, 7n, ds, rest, Or.awake(n5), {==}, c1), (Lo.nap_cnt(Tu.Of{6n}, 7n, ds, rest, Or.awake(n6), {==}, c2), (Lo.nap_cnt(Tu.Of{0n}, 7n, ds, rest, 0n, {==}, c3), (Lo.nap_cnt(Tu.Of{1n}, 7n, ds, rest, 0n, {==}, c4), (Lo.nap_cnt(Tu.Past{10n}, 7n, ds, rest, 0n, {==}, c5), Or.room_nap(7n, ds, rest, Nat.add(Or.slept(n4), Nat.add(Or.slept(n5), Or.slept(n6))), Nat.add(Or.slept(n4), Nat.add(Or.slept(n5), Or.slept(n6))), 6n, r5, A.le_succ(Nat.add(Or.slept(n4), Nat.add(Or.slept(n5), Or.slept(n6)))))))))))

# How often a belt comes when nothing was visited yet.
def of_4(+done: +List<Nat>, +rest: +List<Nat>, +n4: Nat, +n5: Nat, +n6: Nat, +e: {Tu.tally(done, Tu.Of{4n}) == 0n : Nat}, h: Ord(done, rest, n4, n5, n6)) -> {Tu.tally(rest, Tu.Of{4n}) == Or.awake(n4) : Nat}:
  (+c0, r0) = h
  (+c1, r1) = r0
  (+c2, r2) = r1
  (+c3, r3) = r2
  (+c4, r4) = r3
  (+c5, r5) = r4
  (%e : {Nat.add(_, Tu.tally(rest, Tu.Of{4n})) == Or.awake(n4) : Nat}; c0)

# How often a belt comes when nothing was visited yet.
def of_5(+done: +List<Nat>, +rest: +List<Nat>, +n4: Nat, +n5: Nat, +n6: Nat, +e: {Tu.tally(done, Tu.Of{5n}) == 0n : Nat}, h: Ord(done, rest, n4, n5, n6)) -> {Tu.tally(rest, Tu.Of{5n}) == Or.awake(n5) : Nat}:
  (+c0, r0) = h
  (+c1, r1) = r0
  (+c2, r2) = r1
  (+c3, r3) = r2
  (+c4, r4) = r3
  (+c5, r5) = r4
  (%e : {Nat.add(_, Tu.tally(rest, Tu.Of{5n})) == Or.awake(n5) : Nat}; c1)

# How often a belt comes when nothing was visited yet.
def of_6(+done: +List<Nat>, +rest: +List<Nat>, +n4: Nat, +n5: Nat, +n6: Nat, +e: {Tu.tally(done, Tu.Of{6n}) == 0n : Nat}, h: Ord(done, rest, n4, n5, n6)) -> {Tu.tally(rest, Tu.Of{6n}) == Or.awake(n6) : Nat}:
  (+c0, r0) = h
  (+c1, r1) = r0
  (+c2, r2) = r1
  (+c3, r3) = r2
  (+c4, r4) = r3
  (+c5, r5) = r4
  (%e : {Nat.add(_, Tu.tally(rest, Tu.Of{6n})) == Or.awake(n6) : Nat}; c2)
