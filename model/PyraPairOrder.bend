import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./PyraOrder.bend as Or
import ./PyraTurns.bend as Tu
import ./Timing.bend as T

# The counts of the update order of the 4x3 with two mixers (PyraPair.bend).
# ua, ub: visits to come of the mixers. ul, us, uc, uo: of the belts 6 to 9.
# vl to vo: 1 if that belt is in the order. s: how many belts sleep. o: steps to spare.
# Written by explore/pyratite/gen_pairorder.py and fill.py.

def Ord(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uc: Nat, +uo: Nat, +vl: Nat, +vs: Nat, +vc: Nat, +vo: Nat, +s: Nat, +o: Nat) -> Data:
  M.Both(Or.Seat(Tu.Of{0n}, done, todo, 1n, ua), M.Both(Or.Seat(Tu.Of{1n}, done, todo, 1n, ub), M.Both(Or.Seat(Tu.Of{6n}, done, todo, vl, ul), M.Both(Or.Seat(Tu.Of{7n}, done, todo, vs, us), M.Both(Or.Seat(Tu.Of{8n}, done, todo, vc, uc), M.Both(Or.Seat(Tu.Of{9n}, done, todo, vo, uo), M.Both(Or.Seat(Tu.Past{14n}, done, todo, 0n, 0n), M.Both(Or.Room(done, todo, s, 14n), Or.Fuel(todo, o, f)))))))))

# A block is visited and stays in the order.
def ord_go(+i: Nat, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uc: Nat, +uo: Nat, +wa: Nat, +wb: Nat, +wl: Nat, +ws: Nat, +wc: Nat, +wo: Nat, +vl: Nat, +vs: Nat, +vc: Nat, +vo: Nat, +s: Nat, +o: Nat, +o2: Nat, h: Ord(1n+f, done, Con{i, rest}, ua, ub, ul, us, uc, uo, vl, vs, vc, vo, s, o),
  +ga: {ua == Nat.add(Tu.one(Tu.Of{0n}, i), wa) : Nat}, +gb: {ub == Nat.add(Tu.one(Tu.Of{1n}, i), wb) : Nat}, +gl: {ul == Nat.add(Tu.one(Tu.Of{6n}, i), wl) : Nat}, +gs: {us == Nat.add(Tu.one(Tu.Of{7n}, i), ws) : Nat}, +gc: {uc == Nat.add(Tu.one(Tu.Of{8n}, i), wc) : Nat}, +go: {uo == Nat.add(Tu.one(Tu.Of{9n}, i), wo) : Nat}, +gp: {0n == Tu.one(Tu.Past{14n}, i) : Nat}, +gz: T.Le(o2, 1n+o)) -> Ord(f, Con{i, done}, rest, wa, wb, wl, ws, wc, wo, vl, vs, vc, vo, s, o2):
  (ha, r0) = h
  (hb, r1) = r0
  (hl, r2) = r1
  (hs, r3) = r2
  (hc, r4) = r3
  (ho, r5) = r4
  (hp, r6) = r5
  (hr, hf) = r6
  (Or.seat_go(Tu.Of{0n}, i, done, rest, 1n, ua, wa, ha, ga), (Or.seat_go(Tu.Of{1n}, i, done, rest, 1n, ub, wb, hb, gb), (Or.seat_go(Tu.Of{6n}, i, done, rest, vl, ul, wl, hl, gl), (Or.seat_go(Tu.Of{7n}, i, done, rest, vs, us, ws, hs, gs), (Or.seat_go(Tu.Of{8n}, i, done, rest, vc, uc, wc, hc, gc), (Or.seat_go(Tu.Of{9n}, i, done, rest, vo, uo, wo, ho, go), (Or.seat_go(Tu.Past{14n}, i, done, rest, 0n, 0n, 0n, hp, (%gp : {0n == Nat.add(_, 0n) : Nat}; {==})), (Or.room_go(i, done, rest, s, 14n, hr), Or.fuel_go(i, rest, o, o2, f, hf, gz)))))))))

# A belt is visited and falls asleep.
def ord_nap(+i: Nat, +f: Nat, +done: +List<Nat>, +rest: +List<Nat>, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uc: Nat, +uo: Nat, +wa: Nat, +wb: Nat, +wl: Nat, +ws: Nat, +wc: Nat, +wo: Nat, +vl: Nat, +vs: Nat, +vc: Nat, +vo: Nat, +zl: Nat, +zs: Nat, +zc: Nat, +zo: Nat, +s: Nat, +o: Nat, +s2: Nat, +o2: Nat, h: Ord(1n+f, done, Con{i, rest}, ua, ub, ul, us, uc, uo, vl, vs, vc, vo, s, o),
  +ga: {ua == Nat.add(Tu.one(Tu.Of{0n}, i), wa) : Nat}, +gb: {ub == Nat.add(Tu.one(Tu.Of{1n}, i), wb) : Nat}, +gl: {ul == Nat.add(Tu.one(Tu.Of{6n}, i), wl) : Nat}, +gs: {us == Nat.add(Tu.one(Tu.Of{7n}, i), ws) : Nat}, +gc: {uc == Nat.add(Tu.one(Tu.Of{8n}, i), wc) : Nat}, +go: {uo == Nat.add(Tu.one(Tu.Of{9n}, i), wo) : Nat}, +gp: {0n == Tu.one(Tu.Past{14n}, i) : Nat}, +ea: {1n == Nat.add(Tu.one(Tu.Of{0n}, i), 1n) : Nat}, +eb: {1n == Nat.add(Tu.one(Tu.Of{1n}, i), 1n) : Nat}, +el: {vl == Nat.add(Tu.one(Tu.Of{6n}, i), zl) : Nat}, +es: {vs == Nat.add(Tu.one(Tu.Of{7n}, i), zs) : Nat}, +ec: {vc == Nat.add(Tu.one(Tu.Of{8n}, i), zc) : Nat}, +eo: {vo == Nat.add(Tu.one(Tu.Of{9n}, i), zo) : Nat}, +gy: T.Le(s2, 1n+s), +gz: T.Le(o2, 1n+o)) -> Ord(f, done, M.swap(rest), wa, wb, wl, ws, wc, wo, zl, zs, zc, zo, s2, o2):
  (ha, r0) = h
  (hb, r1) = r0
  (hl, r2) = r1
  (hs, r3) = r2
  (hc, r4) = r3
  (ho, r5) = r4
  (hp, r6) = r5
  (hr, hf) = r6
  +p = {(%gp : {0n == Nat.add(_, 0n) : Nat}; {==}) : {0n == Nat.add(Tu.one(Tu.Past{14n}, i), 0n) : Nat}}
  (Or.seat_nap(Tu.Of{0n}, i, done, rest, 1n, ua, wa, 1n, ha, ga, ea), (Or.seat_nap(Tu.Of{1n}, i, done, rest, 1n, ub, wb, 1n, hb, gb, eb), (Or.seat_nap(Tu.Of{6n}, i, done, rest, vl, ul, wl, zl, hl, gl, el), (Or.seat_nap(Tu.Of{7n}, i, done, rest, vs, us, ws, zs, hs, gs, es), (Or.seat_nap(Tu.Of{8n}, i, done, rest, vc, uc, wc, zc, hc, gc, ec), (Or.seat_nap(Tu.Of{9n}, i, done, rest, vo, uo, wo, zo, ho, go, eo), (Or.seat_nap(Tu.Past{14n}, i, done, rest, 0n, 0n, 0n, 0n, hp, p, p), (Or.room_nap(i, done, rest, s, s2, 14n, hr, gy), Or.fuel_nap(i, rest, o, o2, f, hf, gz)))))))))

def fuel_wake(+woke: Bool, +j: Nat, +rest: +List<Nat>, +o: Nat, +o2: Nat, +f: Nat, +h: Or.Fuel(rest, o, f), +g: T.Le(Nat.add(Nat.mul(2n, M.ones(woke)), o2), o)) -> Or.Fuel(M.wake(woke, j, rest), o2, f):
  %Equal.sym(Nat, Tu.tally(M.wake(woke, j, rest), Tu.Each{}), Nat.add(Tu.tally(rest, Tu.Each{}), Nat.mul(M.ones(woke), 1n)), Tu.tally_wake(woke, j, rest, Tu.Each{})) : T.Le(Nat.add(Nat.mul(2n, _), o2), f)
  %Equal.sym(Nat, Nat.mul(M.ones(woke), 1n), M.ones(woke), A.mul_one(M.ones(woke))) : T.Le(Nat.add(Nat.mul(2n, Nat.add(Tu.tally(rest, Tu.Each{}), _)), o2), f)
  T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}}, T.V{2n}}, T.V{3n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{0n}, T.K{0n}}}, T.V{4n}}, T.V{3n}}, T.Claim{T.Plus{T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.K{0n}}}, T.V{2n}}, T.V{4n}}], [Tu.tally(rest, Tu.Each{}), M.ones(woke), o2, f, o], (h, (g, Unit{})), {==})

# Belt 6 gets an item, and wakes if it slept.
def ord_wake_6(+woke: Bool, +f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uc: Nat, +uo: Nat, +vl: Nat, +vs: Nat, +vc: Nat, +vo: Nat, +s: Nat, +o: Nat, +s2: Nat, +o2: Nat, h: Ord(f, done, todo, ua, ub, ul, us, uc, uo, vl, vs, vc, vo, s, o), +gy: T.Le(Nat.add(M.ones(woke), s2), s), +gz: T.Le(Nat.add(Nat.mul(2n, M.ones(woke)), o2), o)) ->
    Ord(f, done, M.wake(woke, 6n, todo), ua, ub, Nat.add(ul, M.ones(woke)), us, uc, uo, Nat.add(vl, M.ones(woke)), vs, vc, vo, s2, o2):
  (ha, r0) = h
  (hb, r1) = r0
  (hl, r2) = r1
  (hs, r3) = r2
  (hc, r4) = r3
  (ho, r5) = r4
  (hp, r6) = r5
  (hr, hf) = r6
  (Or.none_more(Tu.Of{0n}, woke, 6n, done, todo, 1n, ua, {==}, ha), (Or.none_more(Tu.Of{1n}, woke, 6n, done, todo, 1n, ub, {==}, hb), (Or.one_more(woke, 6n, done, todo, vl, ul, {==}, hl), (Or.none_more(Tu.Of{7n}, woke, 6n, done, todo, vs, us, {==}, hs), (Or.none_more(Tu.Of{8n}, woke, 6n, done, todo, vc, uc, {==}, hc), (Or.none_more(Tu.Of{9n}, woke, 6n, done, todo, vo, uo, {==}, ho), (Or.none_more(Tu.Past{14n}, woke, 6n, done, todo, 0n, 0n, {==}, hp), (Or.room_wake(woke, 6n, done, todo, s, s2, 14n, hr, gy), fuel_wake(woke, 6n, todo, o, o2, f, hf, gz)))))))))

# Belt 7 gets an item, and wakes if it slept.
def ord_wake_7(+woke: Bool, +f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uc: Nat, +uo: Nat, +vl: Nat, +vs: Nat, +vc: Nat, +vo: Nat, +s: Nat, +o: Nat, +s2: Nat, +o2: Nat, h: Ord(f, done, todo, ua, ub, ul, us, uc, uo, vl, vs, vc, vo, s, o), +gy: T.Le(Nat.add(M.ones(woke), s2), s), +gz: T.Le(Nat.add(Nat.mul(2n, M.ones(woke)), o2), o)) ->
    Ord(f, done, M.wake(woke, 7n, todo), ua, ub, ul, Nat.add(us, M.ones(woke)), uc, uo, vl, Nat.add(vs, M.ones(woke)), vc, vo, s2, o2):
  (ha, r0) = h
  (hb, r1) = r0
  (hl, r2) = r1
  (hs, r3) = r2
  (hc, r4) = r3
  (ho, r5) = r4
  (hp, r6) = r5
  (hr, hf) = r6
  (Or.none_more(Tu.Of{0n}, woke, 7n, done, todo, 1n, ua, {==}, ha), (Or.none_more(Tu.Of{1n}, woke, 7n, done, todo, 1n, ub, {==}, hb), (Or.none_more(Tu.Of{6n}, woke, 7n, done, todo, vl, ul, {==}, hl), (Or.one_more(woke, 7n, done, todo, vs, us, {==}, hs), (Or.none_more(Tu.Of{8n}, woke, 7n, done, todo, vc, uc, {==}, hc), (Or.none_more(Tu.Of{9n}, woke, 7n, done, todo, vo, uo, {==}, ho), (Or.none_more(Tu.Past{14n}, woke, 7n, done, todo, 0n, 0n, {==}, hp), (Or.room_wake(woke, 7n, done, todo, s, s2, 14n, hr, gy), fuel_wake(woke, 7n, todo, o, o2, f, hf, gz)))))))))

# Belt 8 gets an item, and wakes if it slept.
def ord_wake_8(+woke: Bool, +f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uc: Nat, +uo: Nat, +vl: Nat, +vs: Nat, +vc: Nat, +vo: Nat, +s: Nat, +o: Nat, +s2: Nat, +o2: Nat, h: Ord(f, done, todo, ua, ub, ul, us, uc, uo, vl, vs, vc, vo, s, o), +gy: T.Le(Nat.add(M.ones(woke), s2), s), +gz: T.Le(Nat.add(Nat.mul(2n, M.ones(woke)), o2), o)) ->
    Ord(f, done, M.wake(woke, 8n, todo), ua, ub, ul, us, Nat.add(uc, M.ones(woke)), uo, vl, vs, Nat.add(vc, M.ones(woke)), vo, s2, o2):
  (ha, r0) = h
  (hb, r1) = r0
  (hl, r2) = r1
  (hs, r3) = r2
  (hc, r4) = r3
  (ho, r5) = r4
  (hp, r6) = r5
  (hr, hf) = r6
  (Or.none_more(Tu.Of{0n}, woke, 8n, done, todo, 1n, ua, {==}, ha), (Or.none_more(Tu.Of{1n}, woke, 8n, done, todo, 1n, ub, {==}, hb), (Or.none_more(Tu.Of{6n}, woke, 8n, done, todo, vl, ul, {==}, hl), (Or.none_more(Tu.Of{7n}, woke, 8n, done, todo, vs, us, {==}, hs), (Or.one_more(woke, 8n, done, todo, vc, uc, {==}, hc), (Or.none_more(Tu.Of{9n}, woke, 8n, done, todo, vo, uo, {==}, ho), (Or.none_more(Tu.Past{14n}, woke, 8n, done, todo, 0n, 0n, {==}, hp), (Or.room_wake(woke, 8n, done, todo, s, s2, 14n, hr, gy), fuel_wake(woke, 8n, todo, o, o2, f, hf, gz)))))))))

# Belt 9 gets an item, and wakes if it slept.
def ord_wake_9(+woke: Bool, +f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uc: Nat, +uo: Nat, +vl: Nat, +vs: Nat, +vc: Nat, +vo: Nat, +s: Nat, +o: Nat, +s2: Nat, +o2: Nat, h: Ord(f, done, todo, ua, ub, ul, us, uc, uo, vl, vs, vc, vo, s, o), +gy: T.Le(Nat.add(M.ones(woke), s2), s), +gz: T.Le(Nat.add(Nat.mul(2n, M.ones(woke)), o2), o)) ->
    Ord(f, done, M.wake(woke, 9n, todo), ua, ub, ul, us, uc, Nat.add(uo, M.ones(woke)), vl, vs, vc, Nat.add(vo, M.ones(woke)), s2, o2):
  (ha, r0) = h
  (hb, r1) = r0
  (hl, r2) = r1
  (hs, r3) = r2
  (hc, r4) = r3
  (ho, r5) = r4
  (hp, r6) = r5
  (hr, hf) = r6
  (Or.none_more(Tu.Of{0n}, woke, 9n, done, todo, 1n, ua, {==}, ha), (Or.none_more(Tu.Of{1n}, woke, 9n, done, todo, 1n, ub, {==}, hb), (Or.none_more(Tu.Of{6n}, woke, 9n, done, todo, vl, ul, {==}, hl), (Or.none_more(Tu.Of{7n}, woke, 9n, done, todo, vs, us, {==}, hs), (Or.none_more(Tu.Of{8n}, woke, 9n, done, todo, vc, uc, {==}, hc), (Or.one_more(woke, 9n, done, todo, vo, uo, {==}, ho), (Or.none_more(Tu.Past{14n}, woke, 9n, done, todo, 0n, 0n, {==}, hp), (Or.room_wake(woke, 9n, done, todo, s, s2, 14n, hr, gy), fuel_wake(woke, 9n, todo, o, o2, f, hf, gz)))))))))

def seat_0(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uc: Nat, +uo: Nat, +vl: Nat, +vs: Nat, +vc: Nat, +vo: Nat, +s: Nat, +o: Nat, h: Ord(f, done, todo, ua, ub, ul, us, uc, uo, vl, vs, vc, vo, s, o)) -> Or.Seat(Tu.Of{0n}, done, todo, 1n, ua):
  (ha, r0) = h
  (hb, r1) = r0
  (hl, r2) = r1
  (hs, r3) = r2
  (hc, r4) = r3
  (ho, r5) = r4
  (hp, r6) = r5
  (hr, hf) = r6
  ha

def seat_1(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uc: Nat, +uo: Nat, +vl: Nat, +vs: Nat, +vc: Nat, +vo: Nat, +s: Nat, +o: Nat, h: Ord(f, done, todo, ua, ub, ul, us, uc, uo, vl, vs, vc, vo, s, o)) -> Or.Seat(Tu.Of{1n}, done, todo, 1n, ub):
  (ha, r0) = h
  (hb, r1) = r0
  (hl, r2) = r1
  (hs, r3) = r2
  (hc, r4) = r3
  (ho, r5) = r4
  (hp, r6) = r5
  (hr, hf) = r6
  hb

def seat_6(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uc: Nat, +uo: Nat, +vl: Nat, +vs: Nat, +vc: Nat, +vo: Nat, +s: Nat, +o: Nat, h: Ord(f, done, todo, ua, ub, ul, us, uc, uo, vl, vs, vc, vo, s, o)) -> Or.Seat(Tu.Of{6n}, done, todo, vl, ul):
  (ha, r0) = h
  (hb, r1) = r0
  (hl, r2) = r1
  (hs, r3) = r2
  (hc, r4) = r3
  (ho, r5) = r4
  (hp, r6) = r5
  (hr, hf) = r6
  hl

def seat_7(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uc: Nat, +uo: Nat, +vl: Nat, +vs: Nat, +vc: Nat, +vo: Nat, +s: Nat, +o: Nat, h: Ord(f, done, todo, ua, ub, ul, us, uc, uo, vl, vs, vc, vo, s, o)) -> Or.Seat(Tu.Of{7n}, done, todo, vs, us):
  (ha, r0) = h
  (hb, r1) = r0
  (hl, r2) = r1
  (hs, r3) = r2
  (hc, r4) = r3
  (ho, r5) = r4
  (hp, r6) = r5
  (hr, hf) = r6
  hs

def seat_8(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uc: Nat, +uo: Nat, +vl: Nat, +vs: Nat, +vc: Nat, +vo: Nat, +s: Nat, +o: Nat, h: Ord(f, done, todo, ua, ub, ul, us, uc, uo, vl, vs, vc, vo, s, o)) -> Or.Seat(Tu.Of{8n}, done, todo, vc, uc):
  (ha, r0) = h
  (hb, r1) = r0
  (hl, r2) = r1
  (hs, r3) = r2
  (hc, r4) = r3
  (ho, r5) = r4
  (hp, r6) = r5
  (hr, hf) = r6
  hc

def seat_9(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uc: Nat, +uo: Nat, +vl: Nat, +vs: Nat, +vc: Nat, +vo: Nat, +s: Nat, +o: Nat, h: Ord(f, done, todo, ua, ub, ul, us, uc, uo, vl, vs, vc, vo, s, o)) -> Or.Seat(Tu.Of{9n}, done, todo, vo, uo):
  (ha, r0) = h
  (hb, r1) = r0
  (hl, r2) = r1
  (hs, r3) = r2
  (hc, r4) = r3
  (ho, r5) = r4
  (hp, r6) = r5
  (hr, hf) = r6
  ho

def ord_past(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uc: Nat, +uo: Nat, +vl: Nat, +vs: Nat, +vc: Nat, +vo: Nat, +s: Nat, +o: Nat, h: Ord(f, done, todo, ua, ub, ul, us, uc, uo, vl, vs, vc, vo, s, o)) -> Or.Cnt(Tu.Past{14n}, done, todo, 0n):
  (ha, r0) = h
  (hb, r1) = r0
  (hl, r2) = r1
  (hs, r3) = r2
  (hc, r4) = r3
  (ho, r5) = r4
  (hp, rr) = r5
  (g1, g2) = hp
  g1

def ord_fuel(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uc: Nat, +uo: Nat, +vl: Nat, +vs: Nat, +vc: Nat, +vo: Nat, +s: Nat, +o: Nat, h: Ord(f, done, todo, ua, ub, ul, us, uc, uo, vl, vs, vc, vo, s, o)) -> Or.Fuel(todo, o, f):
  (ha, r0) = h
  (hb, r1) = r0
  (hl, r2) = r1
  (hs, r3) = r2
  (hc, r4) = r3
  (ho, r5) = r4
  (hp, r6) = r5
  (hr, hf) = r6
  hf

# Fewer sleepers, or fewer steps to spare.
def ord_less(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +ua: Nat, +ub: Nat, +ul: Nat, +us: Nat, +uc: Nat, +uo: Nat, +vl: Nat, +vs: Nat, +vc: Nat, +vo: Nat, +s: Nat, +o: Nat, +s2: Nat, +o2: Nat, h: Ord(f, done, todo, ua, ub, ul, us, uc, uo, vl, vs, vc, vo, s, o), +g: T.Le(s2, s), +k: T.Le(o2, o)) -> Ord(f, done, todo, ua, ub, ul, us, uc, uo, vl, vs, vc, vo, s2, o2):
  (ha, r0) = h
  (hb, r1) = r0
  (hl, r2) = r1
  (hs, r3) = r2
  (hc, r4) = r3
  (ho, r5) = r4
  (hp, r6) = r5
  (hr, hf) = r6
  (ha, (hb, (hl, (hs, (hc, (ho, (hp, (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.K{14n}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{3n}}}, T.K{14n}}, T.Claim{T.V{2n}, T.V{3n}}], [Tu.tally(done, Tu.Each{}), Tu.tally(todo, Tu.Each{}), s2, s], (hr, (g, Unit{})), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{0n}, T.K{0n}}}, T.V{1n}}, T.V{2n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{0n}, T.K{0n}}}, T.V{3n}}, T.V{2n}}, T.Claim{T.V{1n}, T.V{3n}}], [Tu.tally(todo, Tu.Each{}), o2, f, o], (hf, (k, Unit{})), {==})))))))))
